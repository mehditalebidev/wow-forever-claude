#!/usr/bin/env bash
# Take a screenshot of the WoW Forever window on Hyprland (Omarchy).
# The game is usually on workspace 3. A hidden workspace cannot be captured,
# so this script switches to it, captures the window and ALWAYS switches back.
# Usage: wow-screenshot.sh [output.png]   (default: ${TMPDIR:-/tmp}/wow-forever-<time>.png)
# Env: WOW_SHOT_DELAY=seconds to wait after the switch (default 2.5)
set -uo pipefail
OUT="${1:-${TMPDIR:-/tmp}/wow-forever-$(date +%Y%m%d-%H%M%S).png}"

ws_go() {  # Hyprland on this machine uses the Lua dispatcher syntax. Fall back to the old syntax.
  hyprctl dispatch "hl.dsp.focus({ workspace = $1 })" 2>/dev/null | grep -q '^ok' \
    || hyprctl dispatch workspace "$1" >/dev/null 2>&1
}

WIN=$(hyprctl clients -j | jq -c 'map(select(.title=="World of Warcraft")) | .[0]')
if [ "$WIN" = "null" ] || [ -z "$WIN" ]; then echo "ERROR: WoW window not found (is the game running?)" >&2; exit 1; fi
WS=$(jq -r '.workspace.id' <<<"$WIN")
GEOM=$(jq -r '"\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])"' <<<"$WIN")
CUR=$(hyprctl activeworkspace -j | jq -r '.id')
PREV=$(hyprctl activewindow -j | jq -r '.address // empty')
go_back() {  # Refocus the user's window. The full-screen game can grab focus back, so check and retry.
  # The game asks for focus again about 1 s after it loses it, so watch for 5 s and undo that.
  local ok=0
  for _ in $(seq 1 20); do
    if [ "$(hyprctl activeworkspace -j | jq -r .id)" != "$CUR" ]; then
      ok=0
      if [ -n "$PREV" ]; then
        hyprctl dispatch "hl.dsp.focus({ window = \"address:$PREV\" })" >/dev/null 2>&1
      else
        ws_go "$CUR"
      fi
    else
      ok=$((ok+1))
    fi
    sleep 0.25
  done
  [ "$(hyprctl activeworkspace -j | jq -r .id)" = "$CUR" ] || echo "WARNING: could not switch back to workspace $CUR" >&2
}

if [ "$CUR" != "$WS" ]; then
  trap go_back EXIT
  # Focus the game window itself. A plain workspace switch can leave the old frame on screen.
  hyprctl dispatch 'hl.dsp.focus({ window = "class:steam_app_battlenet" })' 2>/dev/null | grep -q '^ok' || ws_go "$WS"
  sleep "${WOW_SHOT_DELAY:-2.5}"
fi
mkdir -p "$(dirname "$OUT")"
grim -g "$GEOM" "$OUT" || { echo "ERROR: grim failed" >&2; exit 1; }
echo "$OUT"
