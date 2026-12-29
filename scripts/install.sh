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
while [ "$#" -gt 0 ]; do
  [ "$#" -ge 2 ] || usage
  case "$1" in
    --registry) [ "$2" = ghcr ] || fail '仅支持 ghcr。' ;;
    --image) [ "$2" = "$ghcr" ] || fail '与本版本锁定镜像不符。' ;;
    *) usage ;;
  esac
  shift 2
done
check_environment
channel=ghcr
select_images
stage=install
if [ -e .env ] || [ -L .env ]; then
  read_channel ghcr
  check_config
  containers=$(project_containers)
  if [ -n "$containers" ]; then
    if [ "$action" = init ]; then check_instance; else start_project; fi
    exit 0
  fi
  stage=configured
fi
if [ "$action" = init ]; then
  require_empty_project
  if [ "$stage" = install ]; then new_env ghcr; fi
  exit 0
fi
prepare_project "$stage"
start_project
