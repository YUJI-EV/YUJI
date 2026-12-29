# Sourced by both installers from deploy/. Never evaluate .env as shell code.
# Keep credentials out of shell traces and child environments.
set +x +a
unset password master
fail() { echo "$1" >&2; exit 1; }

ghcr='ghcr.io/edisonluc/yuji-server:v1.0.1@sha256:217177cbab7f38f786e2c89dbbac8a53ea12d656c154e9265d993c84fa866c4f'
pg='postgres:16-alpine@sha256:e7642ac3e515e24afb33f63eb6a21f3326e4c0ae6110129f5ef206ee48502c93'
project=com.docker.compose.project=yuji-home
release_file=docker-compose.yml:release.yml

platform() {
  engine=$(docker info --format '{{.OSType}}/{{.Architecture}}') || fail 'Docker 平台读取失败。'
  system=$(uname -s) || fail '系统读取失败。'
  cpu=$(uname -m) || fail '架构读取失败。'
  case "$system/$cpu:$engine" in
    Linux/x86_64:linux/x86_64|Linux/x86_64:linux/amd64) echo amd64 ;;
    Linux/aarch64:linux/aarch64|Linux/aarch64:linux/arm64|Linux/arm64:linux/arm64|Linux/arm64:linux/aarch64) echo arm64 ;;
    *) fail '需要架构相符的 Linux amd64 或 arm64 主机和 Docker。' ;;
  esac
}

check_environment() {
  [ -z "${YUJI_IMAGE-}${YUJI_HTTP_MIRROR-}${YUJI_REGISTRY-}${POSTGRES_IMAGE-}" ] ||
    fail '检测到旧镜像配置，请在干净的终端中运行。'
  [ -z "${COMPOSE_PROJECT_NAME-}${COMPOSE_FILE-}${COMPOSE_ENV_FILES-}${COMPOSE_DISABLE_ENV_FILE-}${COMPOSE_PATH_SEPARATOR-}" ] ||
    fail '请清除外部 Compose 覆盖。'
  [ -z "${POSTGRES_PASSWORD-}${YUJI_MASTER_KEY-}${YUJI_HOST-}${YUJI_PORT-}${YUJI_SECURE_COOKIE-}${YUJI_PUBLIC_BASE_URL-}${YUJI_ANDROID_CERT_SHA256-}" ] ||
    fail '请清除同名环境变量，配置只写入 deploy/.env。'
  [ -z "${DOCKER_HOST-}${DOCKER_CONTEXT-}${COMPOSE_PROFILES-}${DOCKER_DEFAULT_PLATFORM-}" ] ||
    fail '请使用本机 Docker，清除平台和服务覆盖。'
  endpoint=$(docker context inspect --format '{{.Endpoints.docker.Host}}')
  case "$endpoint" in unix:///*) ;; *) fail '只支持本机 Docker。' ;; esac
  docker compose version >/dev/null
  arch=$(platform)
}

# Do not use grep -q here. Read errors must never select the default channel.
read_channel() {
  config_file=${2:-.env}
  [ -f "$config_file" ] && [ ! -L "$config_file" ] || fail '需要配套的 deploy/.env，不能使用链接。'
  mode=$(LC_ALL=C ls -ld "$config_file") || fail '无法检查配置权限。'
  case "$mode" in -rw-------\ *|-rw-------[.@]\ *) ;; *) fail '请将 deploy/.env 权限设为 600。' ;; esac

  # Only the plain assignments in the template. Reject exports, quotes and interpolation.
  allowed='^[[:blank:]]*(#.*)?$|^POSTGRES_PASSWORD=[0-9a-fA-F]{64}$|^YUJI_MASTER_KEY=[A-Za-z0-9+/]{43}=$'
  allowed="$allowed"'|^COMPOSE_FILE=docker-compose[.]yml:release[.]yml$|^YUJI_(HOST|PORT|SECURE_COOKIE|PUBLIC_BASE_URL|ANDROID_CERT_SHA256)=[-a-zA-Z0-9._:/]*$'
  if LC_ALL=C grep -Ev "$allowed" "$config_file" >/dev/null; then
    fail '请按 deploy/.env.example 使用单行配置。'
  else
    [ "$?" = 1 ] || fail '配置读取失败。'
  fi
  channel=ghcr
  for key in POSTGRES_PASSWORD YUJI_MASTER_KEY COMPOSE_FILE YUJI_HOST YUJI_PORT YUJI_SECURE_COOKIE YUJI_PUBLIC_BASE_URL YUJI_ANDROID_CERT_SHA256; do
    if count=$(grep -c "^$key=" "$config_file"); then
      [ "$count" = 1 ] || fail '配置键重复。'
      if [ "$key" = COMPOSE_FILE ]; then channel=release; fi
    else
      [ "$?" = 1 ] || fail '配置读取失败。'
      case "$key" in POSTGRES_PASSWORD|YUJI_MASTER_KEY) fail '缺少配套凭据。' ;; esac
    fi
  done
  [ -z "${1-}" ] || [ "$channel" = "$1" ] || fail '请使用配套的部署渠道。'
}

select_images() {
  if [ "$channel" = release ]; then
    . ../scripts/release.sh
    select_release
    COMPOSE_FILE=$release_file
  else
    image=$ghcr
    COMPOSE_FILE=docker-compose.yml
  fi
  export COMPOSE_FILE
}

# The two allowed entries may be listed in either order.
require_pair() {
  [ "$1" = "$2
$3" ] || [ "$1" = "$3
$2" ] || fail "$4"
}

check_config() {
  images=$(docker compose --env-file "${1:-.env}" config --images 2>/dev/null) || fail 'Compose 配置检查失败。'
  require_pair "$images" "$pg" "$image" '实际 Compose 镜像与固定版本不符。'
}

project_containers() {
  docker ps -aq --no-trunc --filter "label=$project" "$@"
}

require_empty_project() {
  containers=$(project_containers)
  volumes=$(docker volume ls -q --filter "label=$project")
  [ -z "$containers$volumes" ] || fail '已有项目，请保留原配置和数据。'
  names=$(docker ps -a --format '{{.Names}}')
  volumes=$(docker volume ls -q)
  networks=$(docker network ls --format '{{.Name}}')
  if printf '%s\n' "$names" "$volumes" "$networks" | grep -E '^yuji-home([_-]|$)' >/dev/null; then
    fail '发现同名 Docker 资源，请保留现场，另行处理。'
  else
    [ "$?" = 1 ] || fail 'Docker 资源扫描失败。'
  fi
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
      echo "COMPOSE_FILE=$release_file"
    fi
    grep -vE '^(POSTGRES_PASSWORD|YUJI_MASTER_KEY|#)' .env.example
  } > "$tmp"
  read_channel "$1" "$tmp"
  check_config "$tmp"
  [ ! -e .env ] && [ ! -L .env ] || fail '配置已存在，拒绝覆盖。'
  ln "$tmp" .env
  rm -f "$tmp"
  trap - EXIT HUP INT TERM
  echo '已生成 deploy/.env，请分开加密保管配置与数据备份。'
}

image_id() {
  info=$(docker image inspect --format '{{.Os}}/{{.Architecture}} {{.Id}}' "$1") || fail '镜像读取失败。'
  case "$info" in
    "linux/$arch sha256:"*) digest=${info#*sha256:} ;;
    *) fail '镜像架构与本机不符。' ;;
  esac
  case "$digest" in *[!0-9a-f]*) fail '镜像 ID 格式错误。' ;; esac
  [ "${#digest}" = 64 ] || fail '镜像 ID 不完整。'
  printf 'sha256:%s\n' "$digest"
}

check_application() {
  app_id=$(image_id "$image")
  if [ "$channel" = release ]; then
    check_release_id "$app_id"
  fi
}

check_images() {
  current=$(platform)
  [ "$current" = "$arch" ] || fail 'Docker 架构已改变。'
  check_application
  pg_id=$(image_id "$pg")
}

# Verify mounted volumes and channel labels, not just the requested Compose file.
check_service() {
  container=$(project_containers --filter "label=com.docker.compose.service=$1")
  [ -n "$container" ] || fail '缺少配套容器。'
  marker=
  if [ "$channel" = release ]; then marker=1.0.3; fi
  volume=$(docker volume inspect --format '{{index .Labels "com.docker.compose.project"}}|{{with index .Labels "io.yuji.release"}}{{.}}{{end}}' "yuji-home_$3")
  [ "$volume" = "yuji-home|$marker" ] || fail '卷归属或渠道不符。'
  if [ "$1" = postgres ]; then marker=; fi
  actual=$(docker container inspect --format '{{.Image}}|{{with index .Config.Labels "io.yuji.release"}}{{.}}{{end}}|{{range .Mounts}}{{if eq .Destination "'"$4"'"}}{{.Name}}{{end}}{{end}}' "$container")
  expected_id=$2
  if [ "$channel" = release ] && [ "$1" = yuji ]; then
    expected_id=${actual%%|*}
    check_release_id "$expected_id"
  fi
  [ "$actual" = "$expected_id|$marker|yuji-home_$3" ] || fail '容器镜像、渠道或挂载不符。'
}

# Select only the requested entry. Go quoting preserves duplicates and embedded newlines.
check_credentials() (
  unset password master expected entry
  password=$(grep '^POSTGRES_PASSWORD=' .env) || fail '配置读取失败。'
  master=$(grep '^YUJI_MASTER_KEY=' .env) || fail '配置读取失败。'
  for key in POSTGRES_PASSWORD YUJI_MASTER_KEY DATABASE_URL; do
    case "$key" in
      POSTGRES_PASSWORD) target=$db; expected=$password ;;
      YUJI_MASTER_KEY) target=$app; expected=$master ;;
      DATABASE_URL) target=$app; expected="DATABASE_URL=postgres://yuji:${password#*=}@postgres:5432/yuji" ;;
    esac
    entry=$(docker container inspect --format '{{range .Config.Env}}{{if eq (index (split . "=") 0) "'"$key"'"}}{{printf "%q\n" .}}{{end}}{{end}}' "$target" 2>/dev/null) ||
      fail '容器配置读取失败。'
    case "$entry" in '"'"$expected"'"') ;; *) fail '凭据与原容器不符，请找回配套的 .env。' ;; esac
  done
)

check_instance() {
  check_images
  check_service yuji "$app_id" application /data
  app=$container
  check_service postgres "$pg_id" database /var/lib/postgresql/data
  db=$container
  containers=$(project_containers)
  require_pair "$containers" "$app" "$db" '项目中存在其他容器。'
  check_credentials
}

# New installs and restores use the same stopped containers. Never pull the Release tag.
prepare_project() {
  if [ "$1" = install ]; then
    command -v openssl >/dev/null || fail '新装需要 OpenSSL。'
  fi
  if [ "$channel" = release ]; then
    download_and_load "$1"
    check_application
  else
    require_empty_project
    docker pull "$image"
  fi
  docker pull "$pg"
  check_images
  require_empty_project
  if [ "$1" = install ]; then new_env "$channel"; fi
  docker compose up --no-start --no-recreate --pull never
}

start_project() {
  check_instance
  # Preserve GHCR's configuration updates. Release only resumes existing containers.
  if [ "$channel" = release ]; then set -- --no-recreate; fi
  docker compose up -d "$@" --pull never --wait --wait-timeout 180
  docker compose ps
}
