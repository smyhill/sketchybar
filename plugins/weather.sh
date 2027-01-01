#!/bin/bash
# Apple Weather via Shortcuts. Only the temperature and condition leave the shortcut.
source "$HOME/.config/sketchybar/colors.sh"

unavailable() {
  sketchybar --set "$NAME" drawing=on icon=󰖐 label="—" icon.color="$DIM" label.color="$DIM"
  exit 0
}

[[ -n "$SB_WEATHER_SHORTCUT" ]] || unavailable
runner=(/usr/bin/shortcuts run "$SB_WEATHER_SHORTCUT")
if [[ -x /usr/bin/timeout ]]; then runner=(/usr/bin/timeout 30 "${runner[@]}"); fi
data=$("${runner[@]}" </dev/null 2>/dev/null) || unavailable
[[ "$data" == *$'\n'* ]] || unavailable
temperature=${data%%$'\n'*}
condition=${data#*$'\n'}
# Accept decimal commas, the Unicode minus and narrow spaces before the unit.
label=$(jq -ner --arg t "$temperature" --arg unit "$SB_UNIT" '
  ($t | gsub("[[:space:]  ]"; "") | gsub("−"; "-") | sub(","; ".")
      | capture("^(?<num>[+-]?[0-9]+([.][0-9]+)?)°?(?<scale>[FC])$")) as $v
  | ($v.num | tonumber) as $n
  | if $unit == "fahrenheit" then
      (if $v.scale == "C" then $n * 1.8 + 32 else $n end | round | tostring) + "°F"
    elif $unit == "celsius" then
      (if $v.scale == "F" then ($n - 32) / 1.8 else $n end | round | tostring) + "°C"
    else empty end') || unavailable

shopt -s nocasematch
case "$condition" in
  *thunder*|*storm*|*lightning*) icon=󰖓 ;;
  *snow*|*blizzard*|*sleet*|*flurr*|*ice*|*hail*|*wintry*) icon=󰖘 ;;
  *rain*|*drizzle*|*shower*) icon=󰖗 ;;
  *fog*|*mist*|*haz*|*smoke*) icon=󰖑 ;;
  *partly*|*mostly\ sunny*|*mostly\ clear*) icon=󰖕 ;;
  *cloud*|*overcast*) icon=󰖐 ;;
  *clear*|*sunny*) icon=󰖙 ;;
  *wind*|*breez*) icon=󰖝 ;;
  *) icon=󰔏 ;;
esac
sketchybar --set "$NAME" drawing=on icon="$icon" label="$label" icon.color="$FG" label.color="$FG"
