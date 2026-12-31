#!/bin/bash
# Count interactive Codex CLI sessions. ChatGPT already has its own workspace icon.
source "$HOME/.config/sketchybar/colors.sh"
count=$(ps -U "$USER" -o tty=,comm= | awk '$1 != "??" && $NF ~ /(^|\/)codex$/ {seen[$1]=1} END {print length(seen)}')
[[ "$count" -gt 0 ]] || idle "Codex 0"
sketchybar --set "$NAME" drawing=on label="Codex $count" icon.color="$ACCENT" label.color="$FG"
