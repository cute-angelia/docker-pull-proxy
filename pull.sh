#!/bin/sh
set -eu

# 默认同步 amd64；如需 arm64 可改为 arm64
ARCH="${ARCH:-amd64}"

tr -d '\r' < trigger.txt | {
  synced=0
  while read -r src dst _ || [ -n "${src:-}" ]; do
    case "${src:-}" in
      ""|\#*) continue ;;
    esac
    if [ -z "${dst:-}" ]; then
      echo "Skipping invalid line (missing target): $src" >&2
      continue
    fi

    echo "Syncing $src -> $dst (linux/$ARCH)"
    skopeo copy \
      --override-os linux \
      --override-arch "$ARCH" \
      --format v2s2 \
      --dest-creds "${ALIYUN_REGISTRY_USER}:${ALIYUN_REGISTRY_PASSWORD}" \
      "docker://${src}" \
      "docker://${dst}" </dev/null
    synced=$((synced + 1))
  done

  if [ "$synced" -eq 0 ]; then
    echo "Error: trigger.txt 中没有匹配到可同步的镜像" >&2
    exit 1
  fi
}