#!/usr/bin/env bash
# Prints the babashka.artifact manifest for the archives in a directory.
#
#   tinycc/manifest.sh <release tag> <directory>
set -euo pipefail

echo "{:artifacts"
sep=" ["
for file in "$2"/tinycc-*.tar.gz; do
  name=$(basename "$file" .tar.gz)
  arch=${name##*-}
  rest=${name%-*}
  os=${rest##*-}
  case $os in macos) ext=dylib ;; linux) ext=so ;; windows) ext=dll ;; esac
  if command -v sha256sum > /dev/null; then sha=$(sha256sum "$file"); else sha=$(shasum -a 256 "$file"); fi
  printf '%s{:os :%s\n   :arch :%s\n' "$sep" "$os" "$arch"
  if [ "$os" = linux ]; then printf '   :libc :glibc\n'; fi
  printf '   :url "https://github.com/babashka/native-artifacts/releases/download/%s/%s.tar.gz"\n' "$1" "$name"
  printf '   :sha256 "%s"\n   :file "%s/lib/libtcc.%s"}' "${sha%% *}" "$name" "$ext"
  sep=$'\n  '
done
echo "]}"
