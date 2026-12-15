#!/bin/bash
# Local dev stack: running containers (Docker or OrbStack), then the dev servers that are up,
# e.g. "8 · api web". Servers come from SB_DEV_PORTS. Hidden with no docker and no servers.
source "$HOME/.config/sketchybar/colors.sh"

if [ "${1:-}" = "click" ]; then open -a "$SB_CONTAINER_APP"; exit 0; fi

n=""
color=$DIM
if command -v docker >/dev/null 2>&1; then
  if containers=$(docker ps -q 2>/dev/null); then
    n=$(printf '%s\n' "$containers" | grep -c . || true)
    [ "$n" -gt 0 ] && color=$FG
  else
    n="off"
  fi
fi

servers=""
for pair in $SB_DEV_PORTS; do
  lsof -nP -iTCP:"${pair#*:}" -sTCP:LISTEN >/dev/null 2>&1 && servers="$servers ${pair%%:*}"
done

if [ -z "$n" ] && [ -z "$servers" ]; then sketchybar --set "$NAME" drawing=off; exit 0; fi
label="$n"
[ -n "$servers" ] && label="${n:+$n ·}$servers"
label=${label# }
sketchybar --set "$NAME" drawing=on icon.color=$color label.color=$color label="$label"
