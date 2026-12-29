#!/bin/sh
# Run from a reviewed checkout. Never evaluate .env as shell code.
set -eu
umask 077
cd "$(dirname "$0")/../deploy"
. ../scripts/common.sh
usage() { fail 'Usage: sh scripts/install.sh [init|up] [--registry ghcr] [--image IMAGE@sha256:DIGEST]'; }
action=up
case ${1-} in init|up) action=$1; shift ;; esac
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
check_environment
[ ! -L .env ] || fail '拒绝使用链接形式的 .env。'
reject_release_project
if [ ! -e .env ]; then
  require_empty_project
  new_env ghcr
fi
[ -f .env ] && ! grep -Eq 'COMPOSE_FILE|release[.]yml' .env ||
  fail '请勿用 GHCR 入口管理 Release 实例。'
check_env_file
docker compose config -q
images=$(docker compose config --images)
printf '%s\n' "$images" | grep -Fxq "$pinned" || fail '实际 Compose 镜像与锁定值不符。'
[ "$action" = init ] && exit 0
docker compose up -d --wait --wait-timeout 180
docker compose ps
