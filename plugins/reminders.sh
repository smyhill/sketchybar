#!/bin/bash
# Count incomplete reminders due today or overdue, deduplicating shared IDs.
source "$HOME/.config/sketchybar/colors.sh"
command -v remindctl >/dev/null || idle
ids() { (set -o pipefail; remindctl "$1" --json 2>/dev/null | jq -c '[.[] | select(.isCompleted != true) | .id // .identifier // empty]'); }
today=$(ids today) || idle
late=$(ids overdue) || idle
count=$(printf '%s\n' "$today" "$late" | jq -s 'add | unique | length') || idle
(( count )) || idle 0
color=$FG; [[ "$late" != '[]' ]] && color=$ACCENT
sketchybar --set "$NAME" drawing=on label="$count" label.color="$color" icon.color="$FG"
