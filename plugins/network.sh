#!/bin/bash
# Live download and upload rates on the default interface, in bytes per second.
source "$HOME/.config/sketchybar/colors.sh"
iface=$(route -n get default 2>/dev/null | awk '/interface:/ {print $2;exit}')
[[ -n "$iface" ]] || idle "↓— ↑—"
read -r rx tx < <(netstat -ibn | awk -v i="$iface" '$1==i && $3~/^<Link/ {print $7,$10;exit}')
[[ "$rx" =~ ^[0-9]+$ && "$tx" =~ ^[0-9]+$ ]] || idle "↓— ↑—"
now=$(date +%s)
file="$SB_CACHE/ifbytes"
if [[ -r "$file" ]]; then read -r prev t a b < "$file"; fi
printf '%s\n' "$iface $now $rx $tx" > "$file"
[[ "$prev" == "$iface" ]] && (( now>t && now-t<=30 && rx>=a && tx>=b )) || idle "↓— ↑—"
label=$(awk -v down="$(( (rx-a)/(now-t) ))" -v up="$(( (tx-b)/(now-t) ))" '
function fmt(n){return n>=1000000?sprintf("%.1fM",n/1000000):sprintf("%.0fK",n/1000)}
BEGIN{print "↓" fmt(down) " ↑" fmt(up)}')
sketchybar --set "$NAME" drawing=on label="$label" label.color="$FG"
