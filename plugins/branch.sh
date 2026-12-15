#!/bin/bash
# Branch checked out in SB_REPO_DIR (hidden in compact mode, or when SB_REPO_DIR isn't set).
# Click opens that branch's PR (SB_PR_URL), or the repo's PR list if it has none.
source "$HOME/.config/sketchybar/colors.sh"

branch=""
[ -n "$SB_REPO_DIR" ] && branch=$(git -C "$SB_REPO_DIR" branch --show-current 2>/dev/null)

if [ "${1:-}" = "click" ]; then
  pr=""
  [ -n "$SB_REPO" ] && pr=$(gh pr list --repo "$SB_REPO" --head "$branch" --state all --json number --jq '.[0].number // empty' 2>/dev/null)
  if [ -n "$pr" ]; then open "$(pr_url "$pr")"; elif [ -n "$SB_REPO" ]; then open "https://github.com/$SB_REPO/pulls"; fi
  exit 0
fi

if [ -z "$branch" ] || compact; then
  sketchybar --set "$NAME" drawing=off
else
  # Drop an MM-DD- date prefix from the branch name to save room
  sketchybar --set "$NAME" drawing=on label="$(printf '%s' "$branch" | sed -E 's/^[0-9]{2}-[0-9]{2}-//')"
fi
