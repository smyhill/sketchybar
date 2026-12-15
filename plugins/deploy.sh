#!/bin/bash
# Prod deploys: how many of your commits that landed on main in the last 7 days aren't in prod yet.
# Works from commits on main ("... (#123)"), not PRs, so merge queues that close PRs are fine.
# Each commit's deployable services come from the top-level folders it touches (api/ -> api;
# SB_DEPLOY_FOLDER_MAP renames, e.g. datacore=dagster), and it counts as in prod once a
# <prefix>-prod/<service>/* tag contains it (prefix = SB_DEPLOY_TAG_PREFIX). Commits that touch no
# deployable service are skipped. Hidden unless SB_REPO and SB_DEPLOY_TAG_PREFIX are set.
# Uses a history-only clone in ~/Library/Caches/sketchybar (never your working checkout).
# Celebrates when one of your PRs reaches dev (party poppers) and prod (fireworks and confetti); see
# helpers/confetti.swift. A commit celebrates only after being seen at an earlier stage, so old ones stay quiet.
# Try the effects: deploy.sh test dev | deploy.sh test prod
# Runs every 5 minutes. Click opens the oldest waiting PR.
source "$HOME/.config/sketchybar/colors.sh"

REPO=$SB_REPO
P=$SB_DEPLOY_TAG_PREFIX
CACHE=$SB_CACHE
GIT_DIR="$CACHE/${REPO##*/}.git"
[ -d "$CACHE/backend.git" ] && [ ! -e "$GIT_DIR" ] && mv "$CACHE/backend.git" "$GIT_DIR"
cred=(-c "credential.helper=!gh auth git-credential")
mkdir -p "$CACHE/commit-services"

CONFETTI="$CACHE/confetti"
CONFETTI_SRC="$HOME/.config/sketchybar/helpers/confetti.swift"
celebrate() {
  if [ ! -x "$CONFETTI" ] || [ "$CONFETTI_SRC" -nt "$CONFETTI" ]; then
    swiftc -O "$CONFETTI_SRC" -o "$CONFETTI" >/dev/null 2>&1 || return 0
  fi
  "$CONFETTI" "$@" >/dev/null 2>&1
}
# Banner text for a list of "PR|subject" lines: one PR names itself, several are counted.
announce() {
  local mode=$1 list=$2 n pr subject
  n=$(printf '%s\n' "$list" | grep -c .)
  if [ "$n" -eq 1 ]; then
    pr=${list%%|*}; subject=${list#*|}
    if [ -n "$pr" ]; then celebrate "$mode" "#$pr is live on $mode" "$subject"; else celebrate "$mode" "Your change is live on $mode" "$subject"; fi
  else
    celebrate "$mode" "$n PRs are live on $mode" "$(printf '%s\n' "$list" | cut -d'|' -f1 | grep . | sed 's/^/#/' | paste -sd' ' - | sed 's/ /, /g')"
  fi
}

if [ "${1:-}" = "test" ]; then
  announce "${2:-dev}" "12345|SA-0000: test celebration"
  exit 0
fi

if [ "${1:-}" = "click" ]; then
  pr=$(cat "$CACHE/deploy-oldest-pr" 2>/dev/null)
  if [ -n "$pr" ]; then open "$(pr_url "$pr")"; else open "https://github.com/$REPO/pulls/@me"; fi
  exit 0
fi

[ -n "$REPO" ] && [ -n "$P" ] || { sketchybar --set "$NAME" drawing=off; exit 0; }

if [ ! -d "$GIT_DIR" ]; then
  git "${cred[@]}" clone -q --bare --filter=tree:0 --no-tags --single-branch --branch main \
    "https://github.com/$REPO.git" "$GIT_DIR" 2>/dev/null || exit 0
fi
# Explicit +main:main: a bare clone has no fetch refspec, so a plain "fetch origin main" only updates
# FETCH_HEAD and main would stay frozen at the day of the clone.
git -C "$GIT_DIR" "${cred[@]}" fetch -q origin '+refs/heads/main:refs/heads/main' "refs/tags/$P-prod/*:refs/tags/$P-prod/*" \
  "refs/tags/$P-dev/*:refs/tags/$P-dev/*" 2>/dev/null

email=$( { [ -n "$SB_REPO_DIR" ] && git -C "$SB_REPO_DIR" config user.email; } 2>/dev/null || git config --global user.email)
[ -n "$email" ] || exit 0
services=" $(git -C "$GIT_DIR" tag -l "$P-prod/*" | cut -d/ -f2 | sort -u | tr '\n' ' ') "
dev_services=" $(git -C "$GIT_DIR" tag -l "$P-dev/*" | cut -d/ -f2 | sort -u | tr '\n' ' ') "
dev_tip() { git -C "$GIT_DIR" for-each-ref --sort=-committerdate --count=1 --format='%(objectname)' "refs/tags/$P-dev/$1/"; }
service_for() { local m; for m in $SB_DEPLOY_FOLDER_MAP; do [ "${m%%=*}" = "$1" ] && { echo "${m#*=}"; return; }; done; echo "$1"; }
rank() { case "$1" in prod) echo 2 ;; dev) echo 1 ;; *) echo 0 ;; esac; }
went_dev=""
went_prod=""

waiting=0
waiting_services=""
oldest_pr=""
while IFS='|' read -r sha subject; do
  [ -n "$sha" ] || continue
  [ -f "$CACHE/commit-services/$sha.prod" ] && continue
  dirs_file="$CACHE/commit-services/$sha"
  if [ ! -f "$dirs_file" ]; then
    gh api "repos/$REPO/commits/$sha" --jq '[.files[].filename | split("/")[0]] | unique | join(" ")' >"$dirs_file.tmp" 2>/dev/null &&
      mv "$dirs_file.tmp" "$dirs_file" || { rm -f "$dirs_file.tmp"; continue; }
  fi
  pending=""
  dev_pending=""
  has_prod=""
  for d in $(cat "$dirs_file"); do
    s=$(service_for "$d")
    case "$dev_services" in
      *" $s "*) tip=$(dev_tip "$s"); [ -n "$tip" ] && git -C "$GIT_DIR" merge-base --is-ancestor "$sha" "$tip" 2>/dev/null || dev_pending="$dev_pending $s" ;;
    esac
    case "$services" in *" $s "*) ;; *) continue ;; esac
    has_prod=yes
    [ -n "$(git -C "$GIT_DIR" tag --contains "$sha" -l "$P-prod/$s/*" | head -n1)" ] || pending="$pending $s"
  done

  stage=merged
  [ -z "$dev_pending" ] && stage=dev
  [ -n "$has_prod" ] && [ -z "$pending" ] && stage=prod
  pr=$(printf '%s' "$subject" | sed -n 's/.*(#\([0-9]*\))$/\1/p')
  stage_file="$CACHE/commit-services/$sha.stage"
  prev=$(cat "$stage_file" 2>/dev/null)
  if [ -n "$prev" ] && [ "$(rank "$stage")" -gt "$(rank "$prev")" ]; then
    entry="$pr|${subject% (#*)}"
    if [ "$stage" = prod ]; then went_prod="$went_prod$entry"$'\n'; else went_dev="$went_dev$entry"$'\n'; fi
  fi
  printf '%s' "$stage" >"$stage_file"

  if [ -z "$pending" ]; then
    touch "$CACHE/commit-services/$sha.prod"
  else
    waiting=$((waiting + 1))
    waiting_services="$waiting_services$pending"
    [ -n "$pr" ] && oldest_pr=$pr
  fi
done < <(git -C "$GIT_DIR" log main --since='7 days ago' --author="$email" --format='%H|%s')

printf '%s' "$oldest_pr" >"$CACHE/deploy-oldest-pr"
went_dev=$(printf '%s' "$went_dev" | grep .)
went_prod=$(printf '%s' "$went_prod" | grep .)
if [ -n "$went_dev$went_prod" ]; then
  (
    [ -n "$went_dev" ] && announce dev "$went_dev"
    [ -n "$went_prod" ] && announce prod "$went_prod"
  ) >/dev/null 2>&1 &
fi
if [ "$waiting" -gt 0 ]; then
  names=$(printf '%s\n' $waiting_services | sort -u | tr '\n' ' ' | sed 's/ $//; s/ /, /g')
  if compact; then label="$waiting"; else label="$waiting → prod · $names"; fi
  sketchybar --set "$NAME" drawing=on icon=󰒍 icon.color=$YELLOW label="$label" label.color=$YELLOW
else
  sketchybar --set "$NAME" drawing=on icon=󰒍 icon.color=$DIM label="in prod" label.color=$DIM
fi
