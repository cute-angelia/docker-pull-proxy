#!/bin/sh
set -eu

# 默认同步 amd64；如需 arm64 可改为 arm64
ARCH="${ARCH:-amd64}"

tr -d '\r' < trigger.txt | while read -r src dst _; do
  case "$src" in
    ""|\#*) continue ;;
  esac
  [ -n "$dst" ] || continue

  echo "Syncing $src -> $dst (linux/$ARCH)"
  skopeo copy \
    --override-os linux \
    --override-arch "$ARCH" \
    --format v2s2 \
    --dest-creds "${ALIYUN_REGISTRY_USER}:${ALIYUN_REGISTRY_PASSWORD}" \
    "docker://${src}" \
    "docker://${dst}"
done