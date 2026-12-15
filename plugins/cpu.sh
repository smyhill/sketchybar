#!/bin/bash
# CPU use across all cores, in percent.
source "$HOME/.config/sketchybar/colors.sh"

cores=$(sysctl -n hw.ncpu)
pct=$(ps -A -o %cpu= | awk -v c="$cores" '{ s += $1 } END { printf "%d", s / c }')
color=$FG
[ "$pct" -ge 50 ] && color=$YELLOW
[ "$pct" -ge 80 ] && color=$RED
sketchybar --set "$NAME" label="${pct}%" label.color=$color icon.color=$color
