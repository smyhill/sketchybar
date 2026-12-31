#!/bin/bash
# Only local.sh supplies personal settings.
CONFIG_DIR="$HOME/.config/sketchybar"
SB_CACHE="$HOME/Library/Caches/sketchybar"
SB_LAT=""
SB_LON=""
SB_UNIT=fahrenheit
SB_OWNER=""
SB_DEV_PORTS=""
[ ! -f "$CONFIG_DIR/local.sh" ] || source "$CONFIG_DIR/local.sh"
hide() { sketchybar --set "$NAME" drawing=off; exit 0; }
