#!/bin/bash
# Read only the Dock badge, never messages. Click opens the corresponding app.
source "$HOME/.config/sketchybar/colors.sh"
case "$NAME" in discord) app=Discord ;; messages) app=Messages ;; *) hide ;; esac
badge=$(lsappinfo info -only StatusLabel "$app" 2>/dev/null | sed -nE 's/.*"label"[[:space:]]*=[[:space:]]*"([^"]*)".*/\1/p' | head -1)
case "$badge" in
  ""|0) hide ;;
  [0-9]*) sketchybar --set "$NAME" drawing=on label.drawing=on label="$badge" label.color="$ACCENT" ;;
  *) sketchybar --set "$NAME" drawing=on label.drawing=off icon.color="$DIM" ;;
esac
