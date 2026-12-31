#!/bin/bash
# Battery percent; the icon shows the level, or a plug while charging.
source "$HOME/.config/sketchybar/colors.sh"

batt=$(pmset -g batt)
pct=$(printf '%s' "$batt" | grep -Eo '[0-9]+%' | head -n1 | tr -d '%')
[ -n "$pct" ] || { sketchybar --set "$NAME" drawing=off; exit 0; }

if printf '%s' "$batt" | grep -q "AC Power"; then
  icon=󰂄
elif [ "$pct" -ge 80 ]; then icon=󰁹
elif [ "$pct" -ge 60 ]; then icon=󰂀
elif [ "$pct" -ge 40 ]; then icon=󰁾
elif [ "$pct" -ge 20 ]; then icon=󰁼
else icon=󰁺; fi

color=$FG
[ "$pct" -le 20 ] && color=$RED
sketchybar --set "$NAME" drawing=on icon="$icon" icon.color=$color label="${pct}%" label.color=$color
