# Sourced only for a Release install, restart or snapshot.
select_release() {
  tag=$(git rev-parse --verify 'refs/tags/v1.0.3^{commit}')
  head=$(git rev-parse HEAD)
  [ -n "$tag" ] && [ "$head" = "$tag" ] && git diff --quiet HEAD -- . ../scripts ||
    fail '请使用已核对、未改动的 v1.0.3 检出。'
  image=yuji-server:1.0.3
  case "$arch" in
    amd64)
      size=78293283
      sha=828e41a58e784c67daed37c019b6ad395ae2c69dfeabfb669047ffdf1efb43ca
      release_id=sha256:5002eacbd20f908979910f6ee1c440a23c9fd61743d5eac651154a92a63c718c
      manifest_id=sha256:b53fb913e665f128c9d12af376a5ac7d195fe2809c736899b82a54fb58fff1b4
      ;;
    arm64)
      size=77846980
      sha=6e1a607464c1f7a22bd2e116fef5a33fa3d40580ed36d5a91465f109ad87ee14
      release_id=sha256:1c8d6b2bb759b75c474cbf2231f3e6adedb254a6d77a37a2515cc5852d066df2
      manifest_id=sha256:9e2d6fadf7fa5dc7be78cf9b1cbafc327dab085a7b4894d8809a2fc01456bf10
      ;;
    *) fail '不支持的架构。' ;;
  esac
}

# Classic and containerd stores may expose different IDs for the same archive.
# Check both inspect results independently against this platform's two pins.
check_release_id() {
  case "$1" in
    "$release_id"|"$manifest_id") ;;
    *) fail '应用镜像 ID 与发行版不符。' ;;
  esac
}

require_fresh() {
  if [ "$1" = install ]; then
    for file in .env .env.*; do
      [ "$file" = .env.example ] && continue
      [ ! -e "$file" ] && [ ! -L "$file" ] || fail '已有配置，禁止覆盖或升级。'
    done
  fi
  require_empty_project
  existing=$(docker image ls -q --no-trunc "$image")
  [ -z "$existing" ] || fail '已有同名镜像，禁止覆盖。'
}

download_and_load() (
  for tool in curl sha256sum; do
    command -v "$tool" >/dev/null || fail "需要 $tool。"
  done
  require_fresh "$1"
  work=$(mktemp -d ./release.XXXXXXXX)
  trap 'rm -f "$work/app.tar.gz"; rmdir "$work"' EXIT
  trap 'exit 1' HUP INT TERM
  curl -q --fail --silent --show-error --location --proto '=https' --proto-redir '=https' \
    --max-filesize "$size" --output "$work/app.tar.gz" \
    "https://github.com/YUJI-EV/YUJI/releases/download/v1.0.3/yuji-server-$arch.tar.gz"
  bytes=$(wc -c < "$work/app.tar.gz")
  [ "$bytes" -eq "$size" ] || fail '下载文件大小不符。'
  actual=$(sha256sum < "$work/app.tar.gz")
  [ "${actual%% *}" = "$sha" ] || fail '下载文件 SHA-256 不符。'
  current=$(platform)
  [ "$current" = "$arch" ] || fail 'Docker 架构已改变。'
  require_fresh "$1"
  docker image load -i "$work/app.tar.gz"
)
