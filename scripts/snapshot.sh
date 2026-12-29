#!/bin/sh
# Offline snapshot of both volumes. Use a separate encrypted copy of .env.
set -eu
umask 077
fail() { echo "$1" >&2; exit 1; }
[ "$#" = 2 ] || fail 'Usage: sh scripts/snapshot.sh backup|restore /absolute/new-directory'
dir=$2
case "$dir" in /*) ;; *) fail '请使用绝对路径。' ;; esac
cd "$(dirname "$0")/../deploy"
[ -f .env ] || fail '请先准备配套的 deploy/.env。'
[ -z "${COMPOSE_PROJECT_NAME-}${COMPOSE_FILE-}" ] || fail '请清除外部 Compose 覆盖。'
docker compose config -q

# Use Docker mounts, so no host access to Docker internals is needed.
with_volumes() {
  pg=$(docker compose ps -aq postgres)
  app=$(docker compose ps -aq yuji)
  image=$(docker compose images -q postgres)
  [ -n "$pg" ] && [ -n "$app" ] && [ -n "$image" ] || fail '缺少容器或镜像。'
  for id in "$pg" "$app"; do
    [ "$(docker inspect -f '{{.State.Running}}' "$id")" = false ] || fail '请先停服。'
  done
  docker run --rm -i --network none --volumes-from "$pg:$1" --volumes-from "$app:$1" \
    --entrypoint sh "$image" -ec "$2"
}

case "$1" in
  backup)
    revision=$(git rev-parse HEAD)
    mkdir -m 700 "$dir"
    printf '%s\n' "$revision" > "$dir/revision"
    docker compose stop
    with_volumes ro '
      cd /
      test "$(cat var/lib/postgresql/data/PG_VERSION)" = 16
      test ! -e var/lib/postgresql/data/postmaster.pid
      tar czf - var/lib/postgresql/data data
    ' > "$dir/partial"
    gzip -t "$dir/partial"
    mv "$dir/partial" "$dir/volumes.tar.gz"
    echo '快照完成，服务仍处于停止状态。请另存 .env。'
    ;;
  restore)
    [ "$(cat "$dir/revision")" = "$(git rev-parse HEAD)" ] || fail '请检出备份对应的提交。'
    gzip -t "$dir/volumes.tar.gz"
    existing=$(docker ps -aq --filter label=com.docker.compose.project=yuji-home)
    volumes=$(docker volume ls -q --filter label=com.docker.compose.project=yuji-home)
    [ -z "$existing$volumes" ] || fail '仅允许恢复到空白环境。'
    docker compose create
    with_volumes rw '
      cd /
      test -z "$(ls -A var/lib/postgresql/data)"
      test -z "$(ls -A data)"
      tar xzf -
      test "$(cat var/lib/postgresql/data/PG_VERSION)" = 16
    ' < "$dir/volumes.tar.gz"
    echo '恢复完成，请确认配置后启动。'
    ;;
  *) fail '仅支持 backup 或 restore。' ;;
esac
