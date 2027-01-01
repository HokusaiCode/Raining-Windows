#!/usr/bin/env bash
# Usage: preview.sh [picture]
picture="$(readlink -f -- "${1:-$(dirname -- "$(readlink -f -- "$0")")/../package/contents/images/default.jpg}")"
cd -- "$(dirname -- "$(readlink -f -- "$0")")"
exec /usr/lib/qt6/bin/qml main.qml -- "$picture"
