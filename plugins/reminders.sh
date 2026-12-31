#!/bin/bash
# Count incomplete reminders due today or overdue, deduplicating shared IDs.
source "$HOME/.config/sketchybar/colors.sh"
command -v remindctl >/dev/null || hide
ids() { (set -o pipefail; remindctl "$1" --json 2>/dev/null | jq -c '[.[] | select(.isCompleted != true) | .id // .identifier // empty]'); }
today=$(ids today) || hide
late=$(ids overdue) || hide
count=$(printf '%s\n' "$today" "$late" | jq -s 'add | unique | length') || hide
(( count )) || hide
color=$FG; [[ "$late" != '[]' ]] && color=$ACCENT
sketchybar --set "$NAME" drawing=on label="$count" label.color="$color"
