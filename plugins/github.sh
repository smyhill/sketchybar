#!/bin/bash
# GitHub: PRs asking for your review (by name), your open PRs, and your open PRs with failing CI.
# Three search API calls every 5 minutes (needs `gh auth login`; hidden without gh). Click opens SB_PRS_URL.
source "$HOME/.config/sketchybar/colors.sh"

if [ "${1:-}" = "click" ]; then open "$SB_PRS_URL"; exit 0; fi
command -v gh >/dev/null 2>&1 || { sketchybar --set "$NAME" drawing=off --set github.ci drawing=off; exit 0; }

q() { gh api -X GET search/issues -f q="$1" -f per_page=1 --jq .total_count 2>/dev/null; }
reviews=$(q "is:pr is:open user-review-requested:@me -is:draft archived:false")
mine=$(q "is:pr is:open author:@me archived:false")
failing=$(q "is:pr is:open author:@me archived:false status:failure")

if [ -z "$reviews" ] || [ -z "$mine" ]; then
  sketchybar --set "$NAME" drawing=on label="offline" label.color=$DIM --set github.ci drawing=off
  exit 0
fi

if compact; then
  label="$reviews · $mine"
  ci_label="${failing:-0}"
else
  label="$reviews review · $mine mine"
  ci_label="${failing:-0} failing"
fi
ci_on=off
[ "${failing:-0}" -gt 0 ] && ci_on=on
sketchybar --set "$NAME" drawing=on label="$label" label.color=$FG \
           --set github.ci drawing=$ci_on label="$ci_label"
