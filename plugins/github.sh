#!/bin/bash
# Personal PRs: review requests, open PRs and failing checks. Click opens scoped results.
source "$HOME/.config/sketchybar/colors.sh"
[[ "$SB_OWNER" =~ ^[a-zA-Z0-9-]+$ ]] || idle
if [[ "$1" == click ]]; then open "https://github.com/pulls?q=is%3Apr+is%3Aopen+user%3A$SB_OWNER"; exit; fi
command -v gh >/dev/null || idle
q() { gh api -X GET search/issues -f q="user:$SB_OWNER is:pr is:open archived:false $1" -f per_page=1 --jq .total_count 2>/dev/null; }
gh auth status --hostname github.com --active >/dev/null 2>&1 || idle "Sign in"
reviews=$(q 'user-review-requested:@me -is:draft') || idle
mine=$(q 'author:@me') || idle
failed=$(q 'author:@me status:failure') || idle
(( reviews + mine )) || idle "0·0"
label="${reviews}·${mine}"; color=$FG
if (( failed )); then label="$label ✕$failed"; color=$RED; fi
sketchybar --set "$NAME" drawing=on label="$label" label.color="$color" icon.color="$FG"
