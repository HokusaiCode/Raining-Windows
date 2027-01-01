#!/usr/bin/env bash
[ -z "${RW_TRACE:-}" ] || set -x
# Load the wallpaper in a real but invisible Plasma desktop with its own
# settings, take a screenshot and measure GPU and CPU use of plasmashell and
# KWin together. Your own desktop is not touched.
# Takes about 20 seconds. Run one at a time, or the numbers disturb each other.
# PICTURE=/path/to/file puts your own picture behind the glass.
# WINDOW=european uses a built-in window; SCENERY=/path/to/file puts another view behind it.
# SETTINGS="rainAmount=1 streaks=1" changes settings; DIALOG=1200x760 opens the settings page in that size.
# Usage: measure-desktop.sh [screens] [seconds] [screenshot.png] [rain|image|covered|tiled]
set -euo pipefail
here="$(cd -- "$(dirname -- "$(readlink -f -- "$0")")/.." && pwd)"
if [ -z "${RW_INNER:-}" ]; then
  box="$(mktemp -d)"; trap 'pkill -9 --env "RW_INNER=$box" 2>/dev/null || true; rm -rf -- "$box"' EXIT
  mkdir -p "$box"/{config,cache,state,run} "$box/data/plasma/wallpapers"; chmod 700 "$box/run"
  ln -s "$here/package" "$box/data/plasma/wallpapers/io.github.hokusaicode.rainingwindows"
  # No welcome window on top of the rain.
  printf '[Module-kded_plasma_welcome]\nautoload=false\n' >"$box/config/kded6rc"
  printf '[General]\nLastSeenVersion=99.0.0\nShouldShow=false\n' >"$box/config/plasma-welcomerc"
  env -u WAYLAND_DISPLAY -u DISPLAY -u SESSION_MANAGER RW_INNER="$box" \
    XDG_CONFIG_HOME="$box/config" XDG_CACHE_HOME="$box/cache" XDG_DATA_HOME="$box/data" \
    XDG_STATE_HOME="$box/state" XDG_RUNTIME_DIR="$box/run" \
    QT_NO_XDG_DESKTOP_PORTAL=1 dbus-run-session -- "$0" "$@" >"$box/result" 2>"$box/log.dbus" || { tail -n 15 "$box"/log.* >&2; exit 1; }
  cat "$box/result"
  exit
fi

screens="${1:-1}"; secs="${2:-8}"; shot="${3:-}"; mode="${4:-rain}"; log="$RW_INNER/log"
# The installed KWin has a capability that hides its GPU counters; a copy does not.
cp /usr/bin/kwin_wayland "$RW_INNER/kwin_wayland"
"$RW_INNER/kwin_wayland" --virtual --width 1920 --height 1200 --output-count "$screens" --socket rw-test >"$log.kwin" 2>&1 & kwin=$!
pids=("$kwin"); trap 'kill "${pids[@]}" 2>/dev/null || true; sleep 1; kill -9 "${pids[@]}" 2>/dev/null || true' EXIT
# Wait up to 15 s for a command to succeed.
await() { for _ in $(seq 75); do "$@" >/dev/null 2>&1 && return; sleep 0.2; done; echo "timed out: $*" >&2; return 1; }
await test -S "$XDG_RUNTIME_DIR/rw-test"
export WAYLAND_DISPLAY=rw-test QT_QPA_PLATFORM=wayland QT_FORCE_STDERR_LOGGING=1
dbus-update-activation-environment WAYLAND_DISPLAY QT_QPA_PLATFORM XDG_CONFIG_HOME XDG_CACHE_HOME XDG_DATA_HOME XDG_STATE_HOME XDG_RUNTIME_DIR
DIALOG="${DIALOG:-}"
script() { gdbus call --session --dest org.kde.plasmashell --object-path /PlasmaShell --method org.kde.PlasmaShell.evaluateScript "$1"; }
desktops_ready() { script 'print(desktops().length)' | grep -q "'$screens"; }
plasmashell --no-respawn >"$log.shell" 2>&1 & shell=$!; pids+=("$shell")
await desktops_ready
if [ "$mode" != image ]; then
  script 'desktops().forEach(d => { d.wallpaperPlugin = "io.github.hokusaicode.rainingwindows"
    d.currentConfigGroup = ["Wallpaper", "io.github.hokusaicode.rainingwindows", "General"]
    d.writeConfig("Image", "'"${PICTURE:+file://$PICTURE}"'")
    d.writeConfig("Window", "'"${WINDOW:-}"'")
    d.writeConfig("Scenery", "'"${SCENERY:+file://$SCENERY}"'")
    d.currentConfigGroup = ["ConfigDialog"]
    "'"$DIALOG"'".split("x").forEach((v, i, all) => { if (all.length === 2) d.writeConfig(["DialogWidth", "DialogHeight"][i], Number(v)) })
    d.currentConfigGroup = ["Wallpaper", "io.github.hokusaicode.rainingwindows", "General"]
    "'"${SETTINGS:-}"'".split(" ").filter(s => s).forEach(s => d.writeConfig(s.split("=")[0], Number(s.split("=")[1]))) })' >/dev/null
fi
if [ "$mode" = covered ] || [ "$mode" = tiled ]; then
  /usr/lib/qt6/bin/qml "$here/preview/cover.qml" -- "$mode" >/dev/null 2>&1 & pids+=("$!")
  sleep 2
  cat > "$RW_INNER/arrange.js" <<J
const tiled = "$mode" === "tiled", per = tiled ? 2 : 1
workspace.windowList().filter(w => w.caption === "cover").forEach((w, i) => {
    const out = workspace.screens[Math.floor(i / per)]
    const area = workspace.clientArea(KWin.MaximizeArea, out, workspace.currentDesktop)
    if (tiled)
        w.frameGeometry = { x: area.x + 8 + (i % 2) * (area.width / 2 - 4), y: area.y + 8, width: area.width / 2 - 12, height: area.height - 16 }
    else {
        w.frameGeometry = { x: area.x + 50, y: area.y + 50, width: 600, height: 400 }
        w.setMaximize(true, true)
    }
})
J
  gdbus call --session --dest org.kde.KWin --object-path /Scripting --method org.kde.kwin.Scripting.loadScript "$RW_INNER/arrange.js" >/dev/null
  gdbus call --session --dest org.kde.KWin --object-path /Scripting --method org.kde.kwin.Scripting.start >/dev/null
fi
[ -z "$DIALOG" ] || script "desktops()[0].showConfigurationInterface()" >/dev/null
sleep 4
gpu() { { cat /proc/"$1"/fdinfo/* 2>/dev/null || true; } | awk '/^drm-client-id/{id=$2} /^drm-engine-render/{if(!(id in s)||$2>s[id])s[id]=$2} END{for(i in s)t+=s[i]; printf "%.0f", t}'; }
cpu() { awk '{print $14+$15}' /proc/"$1"/stat; }
gs0=$(gpu $shell); gk0=$(gpu $kwin); cs0=$(cpu $shell); ck0=$(cpu $kwin); t0=$(date +%s%N); f=0; n=0
end=$((SECONDS + secs))
while [ $SECONDS -lt $end ]; do
  v=$(cat /sys/class/drm/card*/gt_act_freq_mhz 2>/dev/null | head -1); f=$((f + ${v:-0})); n=$((n + 1)); sleep 0.25
done
gs1=$(gpu $shell); gk1=$(gpu $kwin); cs1=$(cpu $shell); ck1=$(cpu $kwin); t1=$(date +%s%N)
awk -v gs=$((gs1-gs0)) -v gk=$((gk1-gk0)) -v cs=$((cs1-cs0)) -v ck=$((ck1-ck0)) -v t=$((t1-t0)) -v hz="$(getconf CLK_TCK)" \
  -v f=$f -v n=$n -v m="$mode" -v s="$screens" \
  'BEGIN{printf "%-8s %d screen(s)  GPU plasmashell %.1f%% + kwin %.1f%% at ~%d MHz  CPU %.1f%% + %.1f%% of one core\n", m, s, 100*gs/t, 100*gk/t, f/n, 100*cs/hz/(t/1e9), 100*ck/hz/(t/1e9)}'
if [ -n "$shot" ]; then timeout 15 spectacle -b -n -f -o "$shot" >/dev/null 2>&1 || echo "no screenshot"; sleep 2; fi
grep -iE 'raining|RainGlass|Coverage' "$log.shell" | sort | uniq -c | head -20 || true
