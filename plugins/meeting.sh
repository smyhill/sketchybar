#!/bin/bash
# Next meeting today from your work Google calendar (synced into macOS Calendar), via icalBuddy:
# "in 25m · Title" (yellow within 15m, red within 5m), "now · Title · ends 16:00", or "at 15:30 · Title".
# Hidden when nothing is left today. Click joins the Meet/Zoom link in the event, or opens Calendar.
# The calendar is SB_CALENDAR, or else the first one named like an email address (the Google account's own calendar).
# Hidden without icalBuddy (brew install ical-buddy).
source "$HOME/.config/sketchybar/colors.sh"

cal=${SB_CALENDAR:-$(icalBuddy -nc calendars 2>/dev/null | sed -n 's/^• \(.*@.*\)$/\1/p' | head -n1)}
[ -n "$cal" ] || { sketchybar --set "$NAME" drawing=off; exit 0; }
query=(icalBuddy -ic "$cal" -n -nc -nrd -ea -df '%Y-%m-%d' -tf '%H:%M')
state="${TMPDIR:-/tmp}/sketchybar-meeting"

if [ "${1:-}" = "click" ]; then
  title=$(cat "$state" 2>/dev/null)
  link=$("${query[@]}" -b '§' -iep 'title,location,url,notes' eventsToday 2>/dev/null | awk -v RS='§' -v t="$title" 'index($0, t) == 1' |
         grep -oE 'https://(meet\.google\.com/[a-z-]+|[a-z0-9.-]*zoom\.us/j/[0-9]+(\?pwd=[A-Za-z0-9.]+)?)' | head -n1)
  if [ -n "$link" ]; then open "$link"; else open -a Calendar; fi
  exit 0
fi

# icalBuddy's own "exclude ended events" flag drops the end time, so skip ended events here.
now=$(date +%s)
found=no
while IFS= read -r line; do
  [ -n "$line" ] || continue
  dt=${line%%¦*}; title=${line#*¦}; title=${title%"${title##*[! ]}"}
  # Today's events print only "15:30 - 16:00"; other days print "2026-12-04 at 15:30 - 16:00".
  case "$dt" in
    *" at "*) day=${dt%% at *}; times=${dt#* at } ;;
    *) day=$(date +%Y-%m-%d); times=$dt ;;
  esac
  start=${times%% - *}; end=${times##* - }
  end_s=$(date -j -f '%Y-%m-%d %H:%M' "$day $end" +%s 2>/dev/null) || continue
  [ "$end_s" -gt "$now" ] || continue
  start_s=$(date -j -f '%Y-%m-%d %H:%M' "$day $start" +%s 2>/dev/null) || continue
  found=yes
  break
done < <("${query[@]}" -b '' -ps '|¦|' -iep 'datetime,title' -po 'datetime,title' eventsToday 2>/dev/null)

if [ "$found" = no ]; then
  rm -f "$state"
  sketchybar --set "$NAME" drawing=off
  exit 0
fi
printf '%s' "$title" >"$state"
mins=$(( (start_s - now + 59) / 60 ))

if [ "$mins" -le 0 ]; then
  label="now · $title · ends $end"; color=$FG
elif [ "$mins" -le 60 ]; then
  label="in ${mins}m · $title"
  color=$FG
  [ "$mins" -le 15 ] && color=$YELLOW
  [ "$mins" -le 5 ] && color=$RED
else
  label="at $start · $title"; color=$DIM
fi

# Docked (wide monitor): the whole title. Laptop: cut to fit.
max=0
compact && max=16
sketchybar --set "$NAME" drawing=on icon=󰃰 icon.color=$color label="$label" label.color=$color label.max_chars=$max
