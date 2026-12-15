#!/bin/bash
# Memory in use, in percent (from macOS's own memory-pressure figure).
source "$HOME/.config/sketchybar/colors.sh"

free=$(memory_pressure 2>/dev/null | awk -F': ' '/free percentage/ { print $2 + 0 }')
[ -n "$free" ] || exit 0
used=$((100 - free))
color=$FG
[ "$used" -ge 75 ] && color=$YELLOW
[ "$used" -ge 90 ] && color=$RED
sketchybar --set "$NAME" label="${used}%" label.color=$color icon.color=$color
