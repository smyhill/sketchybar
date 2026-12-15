#!/bin/bash
# Focused app's icon and name (icon only in compact mode).
source "$HOME/.config/sketchybar/colors.sh"
source "$HOME/.config/sketchybar/helpers/icon_map.sh"

app="$INFO"
[ -n "$app" ] && [ "$SENDER" = "front_app_switched" ] || app=$(aerospace list-windows --focused --format '%{app-name}' 2>/dev/null)
[ -n "$app" ] || exit 0
__icon_map "$app"
label_on=on
compact && label_on=off
sketchybar --set "$NAME" icon="$icon_result" label="$app" label.drawing=$label_on
