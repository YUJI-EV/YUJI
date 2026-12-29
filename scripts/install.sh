#!/bin/sh
# Run from a reviewed checkout. Never evaluate .env as shell code.
set -eu
umask 077
cd "$(dirname "$0")/../deploy"
fail() { echo "$1" >&2; exit 1; }
usage() { fail 'Usage: sh scripts/install.sh [init|up] [--registry ghcr] [--image IMAGE@sha256:DIGEST]'; }
action=up
case ${1-} in init|up) action=$1; shift ;; esac
[ -z "${YUJI_IMAGE-}${YUJI_HTTP_MIRROR-}${YUJI_REGISTRY-}${POSTGRES_IMAGE-}" ] ||
  fail '检测到旧镜像配置，请在干净的终端中运行。'
# Flags assert the reviewed Compose pin. They never select a fallback.
pinned=$(sed -n 's/^    image: \(ghcr[.]io\/edisonluc\/yuji-server:.*\)$/\1/p' docker-compose.yml)
printf '%s\n' "$pinned" | grep -Eq '^ghcr\.io/edisonluc/yuji-server:v[0-9.]+@sha256:[0-9a-f]{64}$' ||
  fail 'Compose 缺少正式 GHCR 摘要。'
while [ "$#" -gt 0 ]; do
  [ "$#" -ge 2 ] || usage
  case "$1" in
    --registry) [ "$2" = ghcr ] || fail '仅支持 ghcr。' ;;
    --image) [ "$2" = "$pinned" ] || fail '与本版本锁定镜像不符。' ;;
    *) usage ;;
  esac
  shift 2
done
[ -z "${COMPOSE_PROJECT_NAME-}${COMPOSE_FILE-}${POSTGRES_PASSWORD-}${YUJI_MASTER_KEY-}${YUJI_HOST-}${YUJI_PORT-}${YUJI_SECURE_COOKIE-}${YUJI_PUBLIC_BASE_URL-}${YUJI_ANDROID_CERT_SHA256-}" ] ||
  fail '请清除同名环境变量，配置只写入 deploy/.env。'
docker compose version >/dev/null
docker info >/dev/null
[ ! -L .env ] || fail '拒绝使用链接形式的 .env。'
if [ ! -e .env ]; then
  volumes=$(docker volume ls -q --filter label=com.docker.compose.project=yuji-home)
  containers=$(docker ps -aq --filter label=com.docker.compose.project=yuji-home)
  [ -z "$volumes$containers" ] || fail '已有实例，请恢复配套的 .env，不能重新生成。'
  password=$(openssl rand -hex 32)
  master=$(openssl rand -base64 32)
  [ "${#password}" = 64 ] && [ "${#master}" = 44 ] || fail '随机值生成失败。'
  tmp=$(mktemp .env.new.XXXXXX)
  trap 'rm -f "$tmp"' EXIT
  trap 'exit 1' HUP INT TERM
  {
    printf 'POSTGRES_PASSWORD=%s\nYUJI_MASTER_KEY=%s\n' "$password" "$master"
    grep -vE '^(POSTGRES_PASSWORD|YUJI_MASTER_KEY|#)' .env.example
  } > "$tmp"
  ln "$tmp" .env
  rm -f "$tmp"
  echo '已生成 deploy/.env，请分开加密保管配置与数据备份。'
fi
[ -f .env ] || fail '请检查 deploy/.env。'
chmod 600 .env
grep -Eq '^POSTGRES_PASSWORD=[0-9a-fA-F]{64}$' .env || fail '请检查数据库密码格式。'
grep -Eq '^YUJI_MASTER_KEY=[A-Za-z0-9+/]{43}=$' .env || fail '请检查主密钥格式。'
docker compose config -q
images=$(docker compose config --images)
printf '%s\n' "$images" | grep -Fxq "$pinned" || fail '实际 Compose 镜像与锁定值不符。'
[ "$action" = init ] && exit 0
docker compose up -d --wait --wait-timeout 180
docker compose ps
