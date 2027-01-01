#!/usr/bin/env bash
# Compile shaders/*.frag into the .qsb files that Qt loads.
set -euo pipefail
cd -- "$(dirname -- "$(readlink -f -- "$0")")"
tmp="$(mktemp -d)"; trap 'rm -rf -- "$tmp"' EXIT
for f in shaders/*.frag; do
  name="$(basename -- "$f")"
  # qsb has no #include, so the shared helpers are pasted in here.
  sed -e '/#include "common.glsl"/{r shaders/common.glsl' -e 'd}' "$f" > "$tmp/$name"
  /usr/lib/qt6/bin/qsb --glsl "300 es,330" -o "package/contents/shaders/$name.qsb" "$tmp/$name"
done
