#!/bin/bash
# Spotify: current track in the bar (hidden when Spotify isn't running; shorter in compact mode).
# Left click opens a popup: cover art, track, artist and album, progress, and previous / play / next / like.
# Right click plays/pauses. Moving the mouse away closes the popup.
# Updates instantly on track changes (Spotify's PlaybackStateChanged notification) and every 5 seconds.
# Checks the process first, because asking Spotify anything would launch it.
source "$HOME/.config/sketchybar/colors.sh"

CACHE="$HOME/Library/Caches/sketchybar"
ITEM=spotify
mkdir -p "$CACHE"

spotify() { osascript -e "tell application \"Spotify\" to $1" 2>/dev/null; }
popup_open() { [ "$(sketchybar --query $ITEM | jq -r '.popup.drawing')" = on ]; }

# Hover events. Clicks pass an argument (click, prev, play, ...) and skip this: SketchyBar runs a
# click_script with SENDER still set to the last hover event, so SENDER alone can't tell them apart.
if [ -z "${1:-}" ]; then
  case "$SENDER" in
    mouse.entered) sketchybar --set "$NAME" background.color=$ITEM_BG; exit 0 ;;
    mouse.exited) sketchybar --set "$NAME" background.color=0x00000000; exit 0 ;;
    mouse.exited.global) sketchybar --set $ITEM popup.drawing=off; exit 0 ;;
  esac
fi

pgrep -xq Spotify || { sketchybar --set $ITEM drawing=off popup.drawing=off; exit 0; }

mmss() { printf '%d:%02d' $(($1 / 60)) $(($1 % 60)); }

render_popup() {
  local info state name artist album id art pos dur filled bar i
  info=$(spotify '(player state as string) & "|" & (name of current track) & "|" & (artist of current track) & "|" & (album of current track) & "|" & (id of current track) & "|" & (artwork url of current track) & "|" & (player position as string) & "|" & (duration of current track as string)')
  IFS='|' read -r state name artist album id art pos dur <<<"$info"
  [ -n "$id" ] || return

  local file="$CACHE/spotify-art-${id##*:}.jpg"
  if [ ! -f "$file" ] && [ -n "$art" ]; then
    rm -f "$CACHE"/spotify-art-*.jpg
    curl -fsSL "$art" -o "$file.tmp" && sips -Z 400 "$file.tmp" --out "$file" >/dev/null 2>&1
    rm -f "$file.tmp"
  fi

  pos=${pos%%.*}; pos=${pos%%,*}; dur=$((${dur:-0} / 1000))
  filled=0; [ "$dur" -gt 0 ] && filled=$((pos * 18 / dur))
  bar=""; for ((i = 0; i < 18; i++)); do if [ $i -lt $filled ]; then bar="${bar}━"; else bar="${bar}─"; fi; done

  local play_icon=󰐊 play_label=Play
  [ "$state" = playing ] && { play_icon=󰏤; play_label=Pause; }

  local liked_icon=󰋕 liked_label=Like liked_color=$FG
  if [ "$(cat "$CACHE/spotify-liked" 2>/dev/null)" = "$id" ]; then liked_icon=󰋑; liked_label=Liked; liked_color=$RED; fi

  sketchybar --set $ITEM.art background.image="$file" \
             --set $ITEM.title label="$name" \
             --set $ITEM.artist label="$artist" \
             --set $ITEM.album label="$album" \
             --set $ITEM.time label="$(mmss "$pos") $bar $(mmss "$dur")" \
             --set $ITEM.play icon=$play_icon label=$play_label \
             --set $ITEM.like icon=$liked_icon icon.color=$liked_color label=$liked_label
}

case "${1:-}" in
  click)
    if [ "${BUTTON:-left}" = right ]; then
      spotify playpause
    elif popup_open; then
      sketchybar --set $ITEM popup.drawing=off; exit 0
    else
      render_popup; sketchybar --set $ITEM popup.drawing=on; exit 0
    fi ;;
  prev) spotify 'previous track'; sleep 0.3 ;;
  next) spotify 'next track'; sleep 0.3 ;;
  play) spotify playpause ;;
  like)
    # Spotify's AppleScript can't like a track, so this goes through spotify_player (slow: up to ~20s without it open).
    id=$(spotify 'id of current track')
    sketchybar --set $ITEM.like icon=󰋑 icon.color=$DIM label="Liking…"
    if spotify_player like >/dev/null 2>&1; then printf '%s' "$id" >"$CACHE/spotify-liked"; fi
    render_popup; exit 0 ;;
esac

max=24
compact && max=14
info=$(spotify '(player state as string) & "|" & (artist of current track) & " · " & (name of current track)')
state=${info%%|*}
track=${info#*|}
case "$state" in
  playing) sketchybar --set $ITEM drawing=on label.max_chars=$max label="$track" label.color=$FG icon.color=$GREEN ;;
  paused)  sketchybar --set $ITEM drawing=on label.max_chars=$max label="$track" label.color=$DIM icon.color=$DIM ;;
  *)       sketchybar --set $ITEM drawing=off popup.drawing=off ;;
esac
popup_open && render_popup
exit 0
