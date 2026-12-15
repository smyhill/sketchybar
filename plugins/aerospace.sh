#!/bin/bash
# AeroSpace workspaces (works with any AeroSpace config): one item per workspace that has windows or is on screen, with an icon per
# app; the focused workspace is orange. Docked, the bar is only on the monitor, so it lists every
# workspace: the monitor's after 󰍹, then the laptop screen's after 󰌢.
# Runs on aerospace_workspace_change (from AeroSpace), app/window changes, and every 5s.
source "$HOME/.config/sketchybar/colors.sh"
source "$HOME/.config/sketchybar/helpers/icon_map.sh"

focused=$(aerospace list-workspaces --focused 2>/dev/null) || exit 0
visible=$(aerospace list-workspaces --monitor all --visible 2>/dev/null)
spaces=$(aerospace list-workspaces --all --format '%{workspace}|%{monitor-name}' 2>/dev/null)
windows=$(aerospace list-windows --all --format '%{workspace}|%{app-name}' 2>/dev/null)
existing=$(sketchybar --query bar | jq -r '.items[]' | grep '^space\.' || true)
docked=yes
compact && docked=no

args=()
mon_order=()
lap_order=()
while IFS='|' read -r ws monitor; do
  [ -n "$ws" ] || continue
  name="space.$ws"
  if ! printf '%s\n' "$existing" | grep -qxF "$name"; then
    sketchybar --add item "$name" left \
               --set "$name" icon.font="$TEXT_FONT" label.font="$APP_FONT" \
                     label.y_offset=-1 icon.padding_left=7 label.padding_right=7 \
                     click_script="aerospace workspace '$ws'"
  fi

  apps=$(printf '%s\n' "$windows" | awk -F'|' -v w="$ws" '$1 == w { print $2 }' | sort -u)
  on_screen=no
  printf '%s\n' "$visible" | grep -qxF "$ws" && on_screen=yes
  if [ -z "$apps" ] && [ "$on_screen" = no ]; then
    args+=(--set "$name" drawing=off)
    continue
  fi

  icons=""
  while IFS= read -r app; do
    [ -n "$app" ] || continue
    __icon_map "$app"
    icons="$icons$icon_result"
  done <<<"$apps"

  if [ "$ws" = "$focused" ]; then
    fg=$ON_ACCENT; bg=$ACCENT; bg_on=on
  elif [ "$on_screen" = yes ]; then
    fg=$FG; bg=$ITEM_BG; bg_on=on
  else
    fg=$DIM; bg=0x00000000; bg_on=off
  fi
  label_on=off
  [ -n "$icons" ] && label_on=on
  args+=(--set "$name" drawing=on icon="$ws" icon.color=$fg
         label="$icons" label.color=$fg label.drawing=$label_on
         background.drawing=$bg_on background.color=$bg)

  case "$monitor" in
    [Bb]uilt-in*) lap_order+=("$name") ;;
    *) mon_order+=("$name") ;;
  esac
done <<<"$spaces"

# Workspaces from the other profile (e.g. C/M/S on the laptop vs HUB when docked) stay hidden.
for name in $existing; do
  printf '%s\n' "$spaces" | cut -d'|' -f1 | sed 's/^/space./' | grep -qxF "$name" || args+=(--set "$name" drawing=off)
done

if [ "$docked" = yes ] && [ "${#mon_order[@]}" -gt 0 ] && [ "${#lap_order[@]}" -gt 0 ]; then
  args+=(--set space_mon drawing=on --set space_lap drawing=on)
  order=(space_mon "${mon_order[@]}" space_lap ${lap_order[@]+"${lap_order[@]}"})
else
  args+=(--set space_mon drawing=off --set space_lap drawing=off)
  order=(${mon_order[@]+"${mon_order[@]}"} ${lap_order[@]+"${lap_order[@]}"})
fi

[ "${#args[@]}" -gt 0 ] && sketchybar "${args[@]}"
[ "${#order[@]}" -gt 0 ] && sketchybar --reorder "${order[@]}" front_app agents slack meeting
exit 0
