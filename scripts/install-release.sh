#!/bin/sh
# Install from the reviewed tag, or restart its verified containers.
set -eu
umask 077
cd "$(dirname "$0")/../deploy"
. ../scripts/common.sh
check_environment
case "$#:${1-}" in
  0:)
    channel=release
    select_images
    prepare_project install
    ;;
  1:start)
    read_channel release
    select_images
    check_config
    ;;
  *) fail 'Usage: sh scripts/install-release.sh [start]' ;;
esac
start_project
