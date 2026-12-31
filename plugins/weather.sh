#!/bin/bash
# Open-Meteo current conditions for configured city coordinates. Click opens Weather.
source "$HOME/.config/sketchybar/colors.sh"
[[ -n "$SB_LAT" && -n "$SB_LON" ]] || idle
data=$(curl -fsS --max-time 8 "https://api.open-meteo.com/v1/forecast?latitude=$SB_LAT&longitude=$SB_LON&current=temperature_2m,weather_code,is_day&temperature_unit=$SB_UNIT" 2>/dev/null) || idle
temp=$(jq -er '.current.temperature_2m | numbers | round' <<<"$data") || idle
case "$(jq -r '.current.weather_code' <<<"$data")" in
  0|1) icon=󰖙; [[ "$(jq -r .current.is_day <<<"$data")" == 0 ]] && icon=󰖔 ;;
  2) icon=󰖕 ;; 3) icon=󰖐 ;; 45|48) icon=󰖑 ;;
  7?|85|86) icon=󰖘 ;; 9?) icon=󰖓 ;; *) icon=󰖗 ;;
esac
unit=F; [[ "$SB_UNIT" == celsius ]] && unit=C
sketchybar --set "$NAME" drawing=on icon="$icon" label="${temp}°${unit}" icon.color="$FG" label.color="$FG"
