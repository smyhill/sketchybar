#!/bin/bash
# Slack's Dock badge: a number = mentions/DMs (red), • = unread channels (dim). Hidden when clear.
# Reads the badge macOS already has, so no Slack login or permission is needed. Click opens Slack.
source "$HOME/.config/sketchybar/colors.sh"

badge=$(lsappinfo info -only StatusLabel "Slack" 2>/dev/null | sed -n 's/.*"label"="\([^"]*\)".*/\1/p')
case "$badge" in
  "") sketchybar --set "$NAME" drawing=off ;;
  *[0-9]*) sketchybar --set "$NAME" drawing=on label="$badge" label.drawing=on label.color=$RED icon.color=$RED ;;
  *) sketchybar --set "$NAME" drawing=on label.drawing=off icon.color=$DIM ;;
esac
