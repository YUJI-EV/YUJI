#!/bin/sh
# Fresh installation only. The reviewed tag is the sole source of these pins.
set -eu
umask 077
cd "$(dirname "$0")/../deploy"
. ../scripts/common.sh

# Populate both platforms together after the release archives are approved.
sha_amd64=''
id_amd64=''
sha_arm64=''
id_arm64=''
for pin in "$sha_amd64" "$id_amd64" "$sha_arm64" "$id_arm64"; do
  case "$pin" in *[!0-9a-f]*) fail '无效的 Release 固定值。' ;; esac
  [ "${#pin}" = 64 ] || fail 'v1.0.3 尚未完成双架构复核，安装已禁用。'
done

case "$#:${1-}" in
  0:) action=install ;;
  1:start) action=start ;;
  1:prepare-restore) action=prepare-restore ;; # snapshot.sh only, never starts services
  *) fail 'Usage: sh scripts/install-release.sh [start]' ;;
esac
tag=$(git rev-parse --verify 'refs/tags/v1.0.3^{commit}')
[ "$(git rev-parse HEAD)" = "$tag" ] && git diff --quiet HEAD -- . ../scripts ||
  fail '请使用已核对、未改动的 v1.0.3 检出。'
[ -z "${DOCKER_HOST-}${DOCKER_CONTEXT-}" ] || fail '请使用本机默认 Docker。'
case "$(docker context inspect --format '{{.Endpoints.docker.Host}}')" in
  unix://*) ;;
  *) fail '只支持本机 Docker。' ;;
esac
[ -z "${COMPOSE_PROFILES-}${DOCKER_DEFAULT_PLATFORM-}" ] || fail '请清除外部平台和服务选择。'
check_environment
image=yuji-server:1.0.3
pg='postgres:16-alpine@sha256:e7642ac3e515e24afb33f63eb6a21f3326e4c0ae6110129f5ef206ee48502c93'

platform() {
  engine=$(docker info --format '{{.OSType}}/{{.Architecture}}')
  case "$(uname -s)/$(uname -m):$engine" in
    Linux/x86_64:linux/x86_64|Linux/x86_64:linux/amd64) echo amd64 ;;
    Linux/aarch64:linux/aarch64|Linux/aarch64:linux/arm64|Linux/arm64:linux/arm64|Linux/arm64:linux/aarch64) echo arm64 ;;
    *) fail '需要架构相符的 Linux amd64 或 arm64 主机和 Docker。' ;;
  esac
}
arch=$(platform)
case "$arch" in
  amd64) sha=$sha_amd64; id=sha256:$id_amd64 ;;
  arm64) sha=$sha_arm64; id=sha256:$id_arm64 ;;
esac
check_resources() {
  require_empty_project
  names=$(docker ps -a --format '{{.Names}}')
  volumes=$(docker volume ls -q)
  networks=$(docker network ls --format '{{.Name}}')
  if printf '%s\n' "$names" "$volumes" "$networks" | grep -Eq '^yuji-home([_-]|$)'; then
    fail '发现同名 Docker 资源，请保留现场，另行处理。'
  fi
}

require_fresh() {
  if [ "$action" = install ]; then
    for file in .env .env.*; do
      [ "$file" = .env.example ] && continue
      [ ! -e "$file" ] && [ ! -L "$file" ] || fail '已有配置，禁止覆盖或升级。'
    done
  fi
  check_resources
  existing=$(docker image ls -q --no-trunc "$image")
  [ -z "$existing" ] || fail '已有同名镜像，禁止覆盖。'
}

download_and_load() (
  for tool in curl sha256sum openssl; do
    command -v "$tool" >/dev/null || fail "需要 $tool。"
  done
  require_fresh
  work=$(mktemp -d ./release.XXXXXXXX)
  trap 'rm -f "$work/app.tar.gz"; rmdir "$work"' EXIT
  trap 'exit 1' HUP INT TERM
  curl -q --fail --silent --show-error --location --proto '=https' --proto-redir '=https' \
    --output "$work/app.tar.gz" \
    "https://github.com/YUJI-EV/YUJI/releases/download/v1.0.3/yuji-server-$arch.tar.gz"
  actual=$(sha256sum < "$work/app.tar.gz")
  [ "${actual%% *}" = "$sha" ] || fail '下载文件 SHA-256 不符。'
  [ "$(platform)" = "$arch" ] || fail 'Docker 架构已改变。'
  require_fresh
  docker image load -i "$work/app.tar.gz"
)

check_image() {
  [ "$(platform)" = "$arch" ] || fail 'Docker 架构已改变。'
  actual=$(docker image inspect --format '{{.Os}}/{{.Architecture}} {{.Id}}' "$image")
  [ "$actual" = "linux/$arch $id" ] || fail '本地应用架构或镜像 ID 不符。'
}

check_config() {
  require_release_env
  check_env_file
  docker compose config -q
  images=$(docker compose config --images)
  [ "$(printf '%s\n' "$images" | LC_ALL=C sort)" = "$(printf '%s\n' "$pg" "$image")" ] ||
    fail '实际 Compose 镜像与 Release 不符。'
}

if [ "$action" != install ]; then
  check_config
fi
if [ "$action" != start ]; then
  download_and_load
  check_image
  if [ "$action" = install ]; then
    new_env release
    check_config
  fi
  docker compose pull postgres
  check_image
  check_resources
  docker compose create --no-recreate --pull never
fi

# Verify the actual stopped container before letting the engine run its code.
app=$(docker compose ps -aq yuji)
db=$(docker compose ps -aq postgres)
[ -n "$app" ] && [ -n "$db" ] || fail '缺少配套容器。'
[ "$(docker inspect -f '{{.Image}}' "$app")" = "$id" ] || fail '应用容器 ID 不符。'
pg_id=$(docker image inspect --format '{{.Id}}' "$pg")
[ -n "$pg_id" ] && [ "$(docker inspect -f '{{.Image}}' "$db")" = "$pg_id" ] ||
  fail '数据库容器与固定镜像不符。'
check_image
[ "$action" = prepare-restore ] && exit 0
docker compose up -d --no-recreate --pull never --wait --wait-timeout 180
docker compose ps
