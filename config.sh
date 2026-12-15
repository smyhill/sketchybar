#!/bin/bash
# Settings, with defaults that work for anyone. Override any of them in local.sh next to this file
# (not committed; install.sh creates it from local.example.sh). Every plugin loads this through colors.sh.

# The repo you work in. Empty hides the branch and deploy items.
SB_REPO=""        # owner/name on GitHub, e.g. octocat/hello-world
SB_REPO_DIR=""    # your local checkout of it, e.g. $HOME/code/hello-world

# Where clicks open pull requests. {repo} and {pr} are filled in.
# Graphite: https://app.graphite.dev/github/pr/{repo}/{pr}
SB_PR_URL="https://github.com/{repo}/pull/{pr}"
SB_PRS_URL="https://github.com/pulls"   # the GitHub item's click (Graphite: https://app.graphite.dev/)

# Deploy item: follows your merged commits to dev and prod using deploy tags named
# <prefix>-dev/<service>/<anything> and <prefix>-prod/<service>/<anything> on the repo above.
# A commit's services are the top-level folders it touches. Empty prefix hides the item.
SB_DEPLOY_TAG_PREFIX=""
SB_DEPLOY_FOLDER_MAP=""   # folders whose service has another name, e.g. "datacore=dagster web=frontend"

# Local dev servers the stack item looks for, as name:port.
SB_DEV_PORTS="api:3000 web:3001"
SB_CONTAINER_APP="OrbStack"   # opened when you click the stack item (Docker for Docker Desktop)

# Calendar the meeting item reads. Empty uses the first calendar named like an email address
# (a Google account's own calendar, synced into macOS Calendar).
SB_CALENDAR=""

# Command printing "docked" or "laptop". Empty: docked whenever an external display is connected.
# Docked shows the bar on the external display only, with full labels; laptop uses compact labels.
SB_PROFILE_CMD=""

CONFIG_DIR="$HOME/.config/sketchybar"
SB_CACHE="$HOME/Library/Caches/sketchybar"
[ -f "$CONFIG_DIR/local.sh" ] && source "$CONFIG_DIR/local.sh"

# Fill {repo} and {pr} into SB_PR_URL.
pr_url() { local u=${SB_PR_URL//\{repo\}/$SB_REPO}; printf '%s' "${u//\{pr\}/$1}"; }

# Works out docked/laptop from the displays. profile.sh caches the answer, so plugins read a file.
detect_profile() {
  local monitors n builtin
  if monitors=$(aerospace list-monitors --format '%{monitor-name}' 2>/dev/null) && [ -n "$monitors" ]; then
    if printf '%s\n' "$monitors" | grep -qvi 'built-in'; then echo docked; else echo laptop; fi
    return
  fi
  n=$(sketchybar --query displays 2>/dev/null | jq length 2>/dev/null)
  builtin=$(system_profiler SPDisplaysDataType 2>/dev/null | grep -c 'Built-in')
  if [ "${n:-1}" -gt "${builtin:-1}" ]; then echo docked; else echo laptop; fi
}
bar_profile() {
  if [ -n "$SB_PROFILE_CMD" ]; then eval "$SB_PROFILE_CMD"; return; fi
  cat "$SB_CACHE/profile" 2>/dev/null || detect_profile
}
# Compact labels when the bar is on the laptop screen.
compact() { [ "$(bar_profile)" != docked ]; }
