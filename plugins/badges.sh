#!/bin/bash
# Read only the Dock badge, never messages. Click opens the corresponding app.
source "$HOME/.config/sketchybar/colors.sh"
case "$NAME" in discord) app=Discord ;; messages) app=Messages ;; *) exit 1 ;; esac
badge=$(lsappinfo info -only StatusLabel "$app" 2>/dev/null | sed -nE 's/.*"label"[[:space:]]*=[[:space:]]*"([^"]*)".*/\1/p' | head -1)
case "$badge" in
  "") idle ;;
  0) idle 0 ;;
  [0-9]*) sketchybar --set "$NAME" drawing=on label.drawing=on label="$badge" label.color="$ACCENT" icon.color="$FG" ;;
  *) sketchybar --set "$NAME" drawing=on label.drawing=on label="•" label.color="$ACCENT" icon.color="$FG" ;;
esac
