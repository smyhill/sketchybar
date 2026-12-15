#!/bin/bash
# Keep awake: the coffee cup next to the battery. Click to toggle (or run `awake.sh toggle` from a hotkey).
# On: the Mac and the display stay awake until you turn it off, log out or restart. Closing the lid still sleeps.
# Off: normal sleep.
# The caffeinate runs as a launchd job, so it keeps going if SketchyBar restarts.
#   awake.sh toggle | on | off     awake.sh (no argument) just redraws the cup
source "$HOME/.config/sketchybar/colors.sh"
JOB=local.keepawake

is_on() { launchctl list "$JOB" >/dev/null 2>&1; }

case "${1:-}" in
  toggle) if is_on; then "$0" off; else "$0" on; fi; exit 0 ;;
  on)  is_on || launchctl submit -l "$JOB" -- /usr/bin/caffeinate -di
       sketchybar --trigger awake_change; echo "Keeping the Mac awake"; exit 0 ;;
  off) launchctl remove "$JOB" 2>/dev/null
       sketchybar --trigger awake_change; echo "Sleeping normally again"; exit 0 ;;
esac

if is_on; then
  sketchybar --set awake icon=󰅶 icon.color=$ACCENT label=awake label.drawing=on label.color=$ACCENT
else
  sketchybar --set awake icon=󰛊 icon.color=$DIM label.drawing=off
fi
