#!/bin/bash
# Only local.sh supplies personal settings.
CONFIG_DIR="$HOME/.config/sketchybar"
SB_CACHE="$HOME/Library/Caches/sketchybar"
SB_WEATHER_SHORTCUT=""
SB_UNIT=fahrenheit
SB_OWNER=""
SB_DEV_PORTS=""
[ ! -f "$CONFIG_DIR/local.sh" ] || source "$CONFIG_DIR/local.sh"
# Preserve widget positions when a tool has no current reading.
idle() {
  sketchybar --set "$NAME" drawing=on label.drawing=on label="${1:-—}" label.color="$DIM" icon.color="$DIM"
  exit 0
}
