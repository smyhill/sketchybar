#!/bin/bash
# Personal PRs: review requests, open PRs and failing checks. Click opens scoped results.
source "$HOME/.config/sketchybar/colors.sh"
[[ "$SB_OWNER" =~ ^[a-zA-Z0-9-]+$ ]] || hide
if [[ "$1" == click ]]; then open "https://github.com/pulls?q=is%3Apr+is%3Aopen+user%3A$SB_OWNER"; exit; fi
command -v gh >/dev/null || hide
q() { gh api -X GET search/issues -f q="user:$SB_OWNER is:pr is:open archived:false $1" -f per_page=1 --jq .total_count 2>/dev/null; }
reviews=$(q 'user-review-requested:@me -is:draft') || hide
mine=$(q 'author:@me') || hide
failed=$(q 'author:@me status:failure') || hide
(( reviews + mine )) || hide
label="${reviews}·${mine}"; color=$FG
if (( failed )); then label="$label ✕$failed"; color=$RED; fi
sketchybar --set "$NAME" drawing=on label="$label" label.color="$color"
