#!/usr/bin/env bash
# Save a still frame without opening a window.
# Usage: shot.sh <picture> <output.png without extension> [key=value ...]
cd -- "$(dirname -- "$(readlink -f -- "$0")")"
export QT_FORCE_STDERR_LOGGING=1 QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=rhi QSG_RHI_BACKEND="${QSG_RHI_BACKEND:-opengl}"
exec timeout 40 /usr/lib/qt6/bin/qml shot.qml -- "$@"
