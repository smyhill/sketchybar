#!/bin/bash
# Dev access: time left on the AWS SSO session, Tailscale, and Cloudflare WARP. Each part shows only
# when it's set up on this Mac (AWS SSO logged in once, the Tailscale or WARP app installed).
# Click runs `aws sso login`.
# Compact mode only names what's wrong (or shows the SSO time left when all is fine).
# Refreshes every 30 seconds, on wake and on Wi-Fi changes.
source "$HOME/.config/sketchybar/colors.sh"

if [ "${1:-}" = "click" ]; then
  ( aws sso login >/dev/null 2>&1; NAME=aws "$0" ) &
  exit 0
fi

exp=$(for f in "$HOME"/.aws/sso/cache/*.json; do
  jq -r 'select(has("accessToken")) | .expiresAt // empty' "$f" 2>/dev/null
done | sort | tail -n1)
left=0
if [ -n "$exp" ]; then
  end=$(date -j -u -f '%Y-%m-%dT%H:%M:%SZ' "${exp%%.*}" +%s 2>/dev/null || date -j -u -f '%Y-%m-%dT%H:%M:%S' "${exp%%Z*}" +%s 2>/dev/null || echo 0)
  left=$((end - $(date -u +%s)))
fi
if [ "$left" -gt 3600 ]; then aws="$((left / 3600))h"; aws_state=ok
elif [ "$left" -gt 0 ]; then aws="$((left / 60))m"; aws_state=soon
else aws="expired"; aws_state=bad; fi

TS=/Applications/Tailscale.app/Contents/MacOS/Tailscale
WARP="/Applications/Cloudflare WARP.app/Contents/Resources/warp-cli"
has_aws=no; ls "$HOME"/.aws/sso/cache/*.json >/dev/null 2>&1 && has_aws=yes
has_ts=no; [ -x "$TS" ] && has_ts=yes
has_warp=no; [ -x "$WARP" ] && has_warp=yes
if [ "$has_aws$has_ts$has_warp" = nonono ]; then
  sketchybar --set "$NAME" drawing=off --set aws.ts drawing=off --set aws.warp drawing=off
  exit 0
fi

ts_state=bad
[ "$("$TS" status --json 2>/dev/null | jq -r '.BackendState // empty')" = "Running" ] && ts_state=ok
warp_state=bad
"$WARP" status 2>/dev/null | grep -q "Connected" && warp_state=ok
[ "$has_aws" = yes ] || aws_state=ok
[ "$has_ts" = yes ] || ts_state=ok
[ "$has_warp" = yes ] || warp_state=ok

# Three items so each part has its own color: AWS can be expired while Tailscale and WARP are fine.
color_of() { case "$1" in ok) echo "$GREEN" ;; soon) echo "$YELLOW" ;; *) echo "$RED" ;; esac; }
ts_label="· TS"; [ "$ts_state" = bad ] && ts_label="· TS off"
warp_label="· WARP"; [ "$warp_state" = bad ] && warp_label="· WARP off"
aws_label="AWS $aws"
ts_draw=$has_ts; warp_draw=$has_warp
ts_draw=${ts_draw/yes/on}; ts_draw=${ts_draw/no/off}; warp_draw=${warp_draw/yes/on}; warp_draw=${warp_draw/no/off}
if compact; then
  # Laptop: only what's wrong, or just the SSO time left when everything is fine
  [ "$aws_state" = bad ] && aws_label="AWS exp"
  [ "$ts_state" = ok ] && ts_draw=off
  [ "$warp_state" = ok ] && warp_draw=off
fi
[ "$aws_state" = ok ] && aws_icon=$GREEN || aws_icon=$(color_of "$aws_state")
[ "$ts_state" = bad ] || [ "$warp_state" = bad ] && aws_icon=$RED

aws_draw=on
if [ "$has_aws" = no ]; then
  # No AWS: the shield icon leads with whichever of TS / WARP is shown
  aws_label=""; ts_label=${ts_label#· }; [ "$ts_draw" = off ] && warp_label=${warp_label#· }
fi
sketchybar --set aws drawing=$aws_draw label.drawing=$([ -n "$aws_label" ] && echo on || echo off) icon=󰒃 icon.color=$aws_icon label="$aws_label" label.color=$(color_of "$aws_state") \
           --set aws.ts drawing=$ts_draw label="$ts_label" label.color=$(color_of "$ts_state") \
           --set aws.warp drawing=$warp_draw label="$warp_label" label.color=$(color_of "$warp_state")
