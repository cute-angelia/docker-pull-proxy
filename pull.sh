#!/bin/sh
set -eu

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

    tmpdir=$(mktemp -d)
    echo "1/2 Pulling $src (linux/$ARCH)..."
    skopeo copy \
      --retry-times 3 \
      --override-os linux \
      --override-arch "$ARCH" \
      "docker://${src}" \
      "dir:${tmpdir}" </dev/null

    echo "2/2 Pushing $dst (v2s2)..."
    skopeo copy \
      --retry-times 3 \
      --format v2s2 \
      --dest-creds "${ALIYUN_REGISTRY_USER}:${ALIYUN_REGISTRY_PASSWORD}" \
      "dir:${tmpdir}" \
      "docker://${dst}" </dev/null

    rm -rf "$tmpdir"
    synced=$((synced + 1))
  done

  if [ "$synced" -eq 0 ]; then
    echo "Error: trigger.txt 中没有匹配到可同步的镜像" >&2
    exit 1
  fi
}