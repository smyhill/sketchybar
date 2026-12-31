#!/bin/bash
# System Now Playing. Click for artwork and transport controls, right-click to pause/resume.
source "$HOME/.config/sketchybar/colors.sh"
umask 077
case "$1" in
  play) exec media-control toggle-play-pause ;;
  prev) exec media-control previous-track ;;
  next) exec media-control next-track ;;
  click)
    if [[ "$BUTTON" == right ]]; then exec media-control toggle-play-pause; fi
    sketchybar --set media popup.drawing=toggle ;;
  '') if [[ "$SENDER" == mouse.exited.global ]]; then sketchybar --set media popup.drawing=off; exit; fi ;;
esac
closed() { sketchybar --set media drawing=on popup.drawing=off icon= label="Not playing" icon.color="$DIM" label.color="$DIM"; exit 0; }
data=$(media-control get --no-artwork 2>/dev/null) || closed
title=$(jq -er '.title // empty' <<<"$data") || closed
[[ -n "$title" ]] || closed
icon=󰐊
if jq -e '.playing' <<<"$data" >/dev/null; then icon=; fi
sketchybar --set media drawing=on icon="$icon" label="$title" icon.color="$GREEN" label.color="$FG"
sketchybar --query media | jq -e '.popup.drawing == "on" or .popup.drawing == true' >/dev/null || exit 0
artist=$(jq -r '.artist // .applicationName // ""' <<<"$data")
album=$(jq -r '.album // ""' <<<"$data")
sketchybar --set media.title label="$title" --set media.artist label="$artist" --set media.album label="$album"
tmp=$(mktemp -d "$SB_CACHE/media.XXXXXX") || exit 1
trap 'rm -f "$tmp/raw" "$tmp/art.png"; rmdir "$tmp"' EXIT
if media-control get 2>/dev/null | jq -r --arg title "$title" 'select(.title==$title) | .artworkData // empty' |
    base64 -D > "$tmp/raw" && [[ -s "$tmp/raw" ]] &&
    sips -s format png -Z 400 "$tmp/raw" --out "$tmp/art.png" >/dev/null 2>&1; then
  mv "$tmp/art.png" "$SB_CACHE/cover.png"
  sketchybar --set media.art drawing=on background.image="$SB_CACHE/cover.png"
else
  sketchybar --set media.art drawing=off
fi
