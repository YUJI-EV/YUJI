#!/bin/sh
# Cold snapshot of both volumes. Keep the matching .env encrypted separately.
set -eu
umask 077
. "$(dirname "$0")/common.sh"
[ "$#" = 2 ] || fail 'Usage: sh scripts/snapshot.sh backup|restore /absolute/new-directory'
dir=$2
case "$dir" in /*) ;; *) fail '请使用绝对路径。' ;; esac
cd "$(dirname "$0")/../deploy"
check_environment
read_channel
select_images
check_config
revision=$(git rev-parse HEAD)
[ -n "$revision" ] || fail '无法读取当前提交。'

# Use only the two verified containers and the exact local PG image.
with_volumes() {
  for container in "$db" "$app"; do
    running=$(docker container inspect --format '{{.State.Running}}' "$container")
    [ "$running" = false ] || fail '请先停服。'
  done
  docker run --rm --pull never -i --network none --volumes-from "$db:$1" --volumes-from "$app:$1" \
    --entrypoint sh "$pg_id" -ec "$2"
}

case "$1" in
  backup)
    check_instance
    mkdir -m 700 "$dir"
    printf '%s\n' "$revision" > "$dir/revision"
    printf '%s\n' "$channel" > "$dir/channel"
    printf '%s\n' "$arch" > "$dir/architecture"
    docker compose stop
    with_volumes ro '
      cd /
      version=$(cat var/lib/postgresql/data/PG_VERSION)
      test "$version" = 16
      test ! -e var/lib/postgresql/data/postmaster.pid
      tar czf - var/lib/postgresql/data data
    ' > "$dir/partial"
    gzip -t "$dir/partial"
    mv "$dir/partial" "$dir/volumes.tar.gz"
    echo '快照完成，服务仍处于停止状态。请另存 .env。'
    ;;
  restore)
    saved_revision=$(cat "$dir/revision")
    saved_channel=$(cat "$dir/channel")
    saved_arch=$(cat "$dir/architecture")
    [ "$saved_revision" = "$revision" ] || fail '请检出备份对应的提交。'
    [ "$saved_channel" = "$channel" ] || fail '快照与安装渠道不符。'
    [ "$saved_arch" = "$arch" ] || fail '快照与主机架构不符。'
    gzip -t "$dir/volumes.tar.gz"
    prepare_project restore
    check_instance
    with_volumes rw '
      cd /
      # Preserve even a filename composed entirely of newlines.
      db_files=$(ls -A var/lib/postgresql/data && printf .) || exit 1
      app_files=$(ls -A data && printf .) || exit 1
      test "$db_files" = .
      test "$app_files" = .
      tar xzf -
      version=$(cat var/lib/postgresql/data/PG_VERSION)
      test "$version" = 16
    ' < "$dir/volumes.tar.gz"
    echo '恢复完成，请确认配置后启动。'
    ;;
  *) fail '仅支持 backup 或 restore。' ;;
esac
