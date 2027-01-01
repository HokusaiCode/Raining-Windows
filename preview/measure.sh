#!/usr/bin/env bash
# GPU and CPU time used by one 1920x1200 pane, read from the kernel's
# per-process counters. No window is shown.
# Usage: measure.sh <picture> [fps] [rain|still] [seconds]
set -euo pipefail
picture="$(readlink -f -- "$1")"; fps="${2:-30}"; mode="${3:-rain}"; secs="${4:-10}"
cd -- "$(dirname -- "$(readlink -f -- "$0")")"
export QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=rhi QSG_RHI_BACKEND=opengl
/usr/lib/qt6/bin/qml measure.qml -- "$picture" "$fps" "$mode" & pid=$!
trap 'kill $pid 2>/dev/null' EXIT
gpu() { cat /proc/$pid/fdinfo/* 2>/dev/null | awk '/^drm-client-id/{id=$2} /^drm-engine-render/{if(!(id in s)||$2>s[id])s[id]=$2} END{for(i in s)t+=s[i]; printf "%.0f", t}'; }
cpu() { awk '{print $14+$15}' /proc/$pid/stat; }
sleep 4
g0=$(gpu); c0=$(cpu); t0=$(date +%s%N); f=0; n=0
end=$((SECONDS + secs))
while [ $SECONDS -lt $end ]; do
  v=$(cat /sys/class/drm/card*/gt_act_freq_mhz 2>/dev/null | head -1); f=$((f + ${v:-0})); n=$((n + 1)); sleep 0.25
done
g1=$(gpu); c1=$(cpu); t1=$(date +%s%N)
awk -v g=$((g1-g0)) -v c=$((c1-c0)) -v t=$((t1-t0)) -v hz="$(getconf CLK_TCK)" -v f=$f -v n=$n -v m="$mode" -v fps="$fps" \
  'BEGIN{printf "%-5s %3d fps  GPU %5.1f%% (%.2f ms/frame) at ~%d MHz  CPU %4.1f%% of one core\n", m, fps, 100*g/t, g/1e6/(t/1e9*fps), f/n, 100*c/hz/(t/1e9)}'
