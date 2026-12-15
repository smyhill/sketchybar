#!/bin/bash
# Invisible helper: docked (an external display) puts the bar on the external display only;
# laptop puts it on the built-in screen. On a change, every item re-renders so it can switch
# between full and compact labels. Set SB_PROFILE_CMD in local.sh to decide docked/laptop yourself.
source "$HOME/.config/sketchybar/colors.sh"

mkdir -p "$SB_CACHE"
if [ -n "$SB_PROFILE_CMD" ]; then profile=$(bar_profile); else profile=$(detect_profile); printf '%s' "$profile" >"$SB_CACHE/profile"; fi
display=all
if [ "$profile" = docked ]; then
  ext=$(aerospace list-monitors --format '%{monitor-appkit-nsscreen-screens-id}|%{monitor-name}' 2>/dev/null |
        grep -vi '|built-in' | head -n1 | cut -d'|' -f1)
  [ -n "$ext" ] && display=$ext
fi

state="${TMPDIR:-/tmp}/sketchybar-layout"
if [ "$(cat "$state" 2>/dev/null)" != "$profile|$display" ]; then
  printf '%s' "$profile|$display" >"$state"
  sketchybar --bar display="$display"
  sketchybar --update
fi
