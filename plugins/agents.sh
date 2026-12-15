#!/bin/bash
# Claude agents in herdr (hidden without herdr). Names the ones that need you (blocked) or finished unseen (done),
# e.g. "initiatives needs you · proto refactor done · 1 working".
# Click: jump to the agent that needs you (or the first finished one) in kitty.
# When an agent changes to "needs you" the item bounces twice with a red glow; changing to "done" gives one green bounce.
source "$HOME/.config/sketchybar/colors.sh"

json=$(herdr agent list 2>/dev/null) || { sketchybar --set "$NAME" drawing=off; exit 0; }
names() { printf '%s' "$json" | jq -r "[.result.agents[] | select(.agent_status == \"$1\") | (.terminal_title_stripped // .agent)] | join(\", \")"; }
count() { printf '%s' "$json" | jq "[.result.agents[] | select(.agent_status == \"$1\")] | length"; }
total=$(printf '%s' "$json" | jq '.result.agents | length')

if [ "${1:-}" = "click" ]; then
  target=$(printf '%s' "$json" | jq -r '[.result.agents[] | select(.agent_status == "blocked")] + [.result.agents[] | select(.agent_status == "done")] | .[0].pane_id // empty')
  [ -n "$target" ] && herdr agent focus "$target" >/dev/null 2>&1
  kitty=$(aerospace list-windows --monitor all --app-bundle-id net.kovidgoyal.kitty --format '%{window-id}' 2>/dev/null | head -n1)
  [ -n "$kitty" ] && aerospace focus --window-id "$kitty"
  exit 0
fi

[ "${total:-0}" -gt 0 ] || { sketchybar --set "$NAME" drawing=off; exit 0; }
blocked=$(count blocked)
done_n=$(count done)
working=$(count working)

first() { printf '%s' "$json" | jq -r "[.result.agents[] | select(.agent_status == \"$1\") | (.terminal_title_stripped // .agent)] | .[0]"; }

parts=()
if compact; then
  # Laptop: just the first agent that needs you (or finished), plus how many more.
  if [ "$blocked" -gt 0 ]; then parts+=("$(first blocked) waiting"); [ "$blocked" -gt 1 ] && parts+=("+$((blocked - 1))")
  elif [ "$done_n" -gt 0 ]; then parts+=("$(first done) done"); [ "$done_n" -gt 1 ] && parts+=("+$((done_n - 1))")
  elif [ "$working" -gt 0 ]; then parts+=("$working working")
  fi
else
  if [ "$blocked" -gt 0 ]; then
    verb="needs you"; [ "$blocked" -gt 1 ] && verb="need you"
    parts+=("$(names blocked) $verb")
  fi
  [ "$done_n" -gt 0 ] && parts+=("$(names done) done")
  [ "$working" -gt 0 ] && parts+=("$working working")
fi
[ "${#parts[@]}" -gt 0 ] || parts+=("$total idle")
label=$(printf '%s · ' "${parts[@]}")
label=${label% · }

if [ "$blocked" -gt 0 ]; then color=$RED
elif [ "$done_n" -gt 0 ]; then color=$GREEN
elif [ "$working" -gt 0 ]; then color=$FG
else color=$DIM; fi

max=44
compact && max=22
sketchybar --set "$NAME" drawing=on icon=󰚩 icon.color=$color label="$label" label.color=$color label.max_chars=$max

STATE="$HOME/Library/Caches/sketchybar/agents-state"
now=$(printf '%s' "$json" | jq -r '.result.agents[] | "\(.pane_id) \(.agent_status)"')
pulse=""
if [ -f "$STATE" ]; then
  while read -r pane st; do
    old=$(awk -v p="$pane" '$1 == p { print $2 }' "$STATE")
    [ -n "$old" ] && [ "$old" != "$st" ] || continue
    if [ "$st" = blocked ]; then pulse=blocked
    elif [ "$st" = done ] && [ "$pulse" != blocked ]; then pulse=done; fi
  done <<<"$now"
fi
mkdir -p "${STATE%/*}"
printf '%s\n' "$now" >"$STATE"

glow() { printf '0x%s%s' "$1" "${2#0x??}"; }
case "$pulse" in
  blocked)
    sketchybar --animate sin 9 --set "$NAME" y_offset=4 y_offset=0 y_offset=4 y_offset=0 \
               --animate tanh 18 --set "$NAME" background.color="$(glow 80 "$RED")" background.color="$(glow 00 "$RED")" \
                                               background.color="$(glow 80 "$RED")" background.color="$(glow 00 "$RED")" ;;
  done)
    sketchybar --animate sin 10 --set "$NAME" y_offset=4 y_offset=0 \
               --animate tanh 22 --set "$NAME" background.color="$(glow 70 "$GREEN")" background.color="$(glow 00 "$GREEN")" ;;
esac
