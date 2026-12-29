# Sourced by both installers from deploy/. Never evaluate .env as shell code.
fail() { echo "$1" >&2; exit 1; }

check_environment() {
  [ -z "${YUJI_IMAGE-}${YUJI_HTTP_MIRROR-}${YUJI_REGISTRY-}${POSTGRES_IMAGE-}" ] ||
    fail '检测到旧镜像配置，请在干净的终端中运行。'
  [ -z "${COMPOSE_PROJECT_NAME-}${COMPOSE_FILE-}${COMPOSE_ENV_FILES-}${COMPOSE_DISABLE_ENV_FILE-}${COMPOSE_PATH_SEPARATOR-}" ] ||
    fail '请清除外部 Compose 覆盖。'
  [ -z "${POSTGRES_PASSWORD-}${YUJI_MASTER_KEY-}${YUJI_HOST-}${YUJI_PORT-}${YUJI_SECURE_COOKIE-}${YUJI_PUBLIC_BASE_URL-}${YUJI_ANDROID_CERT_SHA256-}" ] ||
    fail '请清除同名环境变量，配置只写入 deploy/.env。'
  docker compose version >/dev/null
  docker info >/dev/null
}

reject_release_project() {
  apps=$(docker ps -aq --filter label=io.yuji.release)
  data=$(docker volume ls -q --filter label=io.yuji.release)
  [ -z "$apps$data" ] || fail '已有 GitHub Release 容器或卷，禁止切换到 GHCR。'
}

require_empty_project() {
  volumes=$(docker volume ls -q --filter label=com.docker.compose.project=yuji-home)
  containers=$(docker ps -aq --filter label=com.docker.compose.project=yuji-home)
  [ -z "$volumes$containers" ] || fail '已有实例，请恢复配套的 .env，不能重新生成。'
}

new_env() {
  password=$(openssl rand -hex 32)
  master=$(openssl rand -base64 32)
  [ "${#password}" = 64 ] && [ "${#master}" = 44 ] || fail '随机值生成失败。'
  tmp=$(mktemp .env.new.XXXXXX)
  trap 'rm -f "$tmp"' EXIT
  trap 'exit 1' HUP INT TERM
  {
    printf 'POSTGRES_PASSWORD=%s\nYUJI_MASTER_KEY=%s\n' "$password" "$master"
    if [ "$1" = release ]; then
      echo 'COMPOSE_FILE=docker-compose.yml:release.yml'
    fi
    grep -vE '^(POSTGRES_PASSWORD|YUJI_MASTER_KEY|#)' .env.example
  } > "$tmp"
  [ ! -e .env ] && [ ! -L .env ] || fail '配置已存在，拒绝覆盖。'
  ln -n "$tmp" .env
  rm -f "$tmp"
  trap - EXIT HUP INT TERM
  echo '已生成 deploy/.env，请分开加密保管配置与数据备份。'
}

check_env_file() {
  [ -f .env ] || fail '请检查 deploy/.env。'
  chmod 600 .env
  grep -Eq '^POSTGRES_PASSWORD=[0-9a-fA-F]{64}$' .env || fail '请检查数据库密码格式。'
  grep -Eq '^YUJI_MASTER_KEY=[A-Za-z0-9+/]{43}=$' .env || fail '请检查主密钥格式。'
}

require_release_env() {
  [ -f .env ] && [ ! -L .env ] &&
    [ "$(grep -E 'COMPOSE_|DOCKER_|YUJI_IMAGE|POSTGRES_IMAGE' .env)" = 'COMPOSE_FILE=docker-compose.yml:release.yml' ] ||
    fail '需要配套的 Release 配置。'
}
