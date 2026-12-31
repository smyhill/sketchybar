#!/bin/bash
# Display configured local TCP listeners only. No container queries.
source "$HOME/.config/sketchybar/colors.sh"
[[ -n "$SB_DEV_PORTS" ]] || idle "Ports —"
ports=$(lsof -nP -iTCP -sTCP:LISTEN -Fn 2>/dev/null | sed -nE 's/^n.*:([0-9]+)$/\1/p')
servers=()
for pair in $SB_DEV_PORTS; do
  grep -Fxq "${pair#*:}" <<<"$ports" && servers+=("${pair%%:*}")
done
(( ${#servers[@]} )) || idle "Ports 0"
sketchybar --set "$NAME" drawing=on label="${servers[*]}" icon.color="$FG" label.color="$FG"
