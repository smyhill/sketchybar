#!/bin/bash
# Lowest connected AirPods earbud charge. Exclude the case from the reading.
source "$HOME/.config/sketchybar/colors.sh"
pct=$(system_profiler SPBluetoothDataType -json 2>/dev/null | jq -er '
 [.SPBluetoothDataType[]?.device_connected[]? | to_entries[] |
 select((.key | test("airpods";"i")) or .value.device_batteryLevelLeft or .value.device_batteryLevelRight) |
 .value | (.device_batteryLevelLeft,.device_batteryLevelRight,.device_batteryLevelMain,.device_batteryLevel) |
 select(.!=null) | tostring | capture("(?<n>[0-9]+)").n | tonumber | select(.<=100)] | min // empty' 2>/dev/null) || idle "AirPods —"
sketchybar --set "$NAME" drawing=on label="$pct%" label.color="$FG" icon.color="$FG"
