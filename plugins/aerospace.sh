#!/bin/bash
# Show only workspaces with windows. Click a letter to switch.
source "$HOME/.config/sketchybar/colors.sh"
source "$CONFIG_DIR/helpers/icon_map.sh"
focused=$(aerospace list-workspaces --focused 2>/dev/null) || exit 0
windows=$(aerospace list-windows --all --format '%{workspace}|%{app-name}' 2>/dev/null) || exit 0
existing=$(sketchybar --query bar | jq -r '.items[] | select(startswith("space."))')
order=()
args=()
while IFS= read -r ws; do
  [[ "$ws" =~ ^[A-Za-z0-9]+$ ]] || continue
  name="space.$ws"
  order+=("$name")
  if ! grep -Fxq "$name" <<<"$existing"; then
    args+=(--add item "$name" left --set "$name" icon.font="$TEXT_FONT" label.font="$APP_FONT"
      label.y_offset=-1 click_script="aerospace workspace $ws")
  fi
  icons=""
  while IFS= read -r app; do
    [[ -n "$app" ]] || continue
    __icon_map "$app"
    icons="$icons$icon_result"
  done < <(awk -F'|' -v w="$ws" '$1==w {print $2}' <<<"$windows" | sort -u)
  bg=off; fg=$DIM
  if [[ "$focused" == "$ws" ]]; then bg=on; fg=$ON_ACCENT; fi
  args+=(--set "$name" drawing=on icon="$ws" label="$icons" icon.color="$fg" label.color="$fg"
    background.drawing="$bg" background.color="$ACCENT")
done < <(cut -d'|' -f1 <<<"$windows" | sort -u)
for name in $existing; do
  printf '%s\n' "${order[@]}" | grep -Fxq "$name" || args+=(--set "$name" drawing=off)
done
if (( ${#args[@]} )); then sketchybar "${args[@]}"; fi
if (( ${#order[@]} )); then sketchybar --reorder "${order[@]}" codex discord messages reminders github stack; fi
