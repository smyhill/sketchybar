#!/bin/bash
# Installs this SketchyBar setup. Safe to re-run.
#   git clone https://github.com/smyhill/sketchybar ~/.config/sketchybar && ~/.config/sketchybar/install.sh
# Cloned somewhere else? It links ~/.config/sketchybar to that folder (an existing config is moved aside first).
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd -P)
target="$HOME/.config/sketchybar"
command -v brew >/dev/null 2>&1 || { echo "Install Homebrew first: https://brew.sh"; exit 1; }

echo "== Homebrew packages"
brew bundle --file "$here/Brewfile"

echo "== Linking ~/.config/sketchybar"
if [ "$(cd "$target" 2>/dev/null && pwd -P)" != "$here" ]; then
  if [ -e "$target" ] || [ -L "$target" ]; then
    backup="$target.backup-$(date +%Y%m%d-%H%M%S)"
    mv "$target" "$backup"
    echo "  moved your old config to $backup"
  fi
  mkdir -p "$(dirname "$target")"
  ln -s "$here" "$target"
fi

if [ ! -f "$here/local.sh" ]; then
  cp "$here/local.example.sh" "$here/local.sh"
  echo "  created local.sh for your settings"
fi

echo "== Starting SketchyBar"
brew services restart sketchybar >/dev/null

aero="$HOME/.aerospace.toml"
[ -f "$aero" ] || aero="$HOME/.config/aerospace/aerospace.toml"
hook=0
[ -f "$aero" ] && grep -q 'aerospace_workspace_change' "$aero" && hook=1

echo
echo "Done. Left to do:"
echo "  - Edit $here/local.sh (weather, GitHub owner, dev ports), then: sketchybar --reload"
if command -v aerospace >/dev/null 2>&1 && [ "$hook" = 0 ]; then
  echo "  - AeroSpace: so workspaces update instantly, add this line near the top of your aerospace.toml:"
  echo "      exec-on-workspace-change = ['/bin/bash', '-c', '$(brew --prefix)/bin/sketchybar --trigger aerospace_workspace_change']"
  echo "    then run: aerospace reload-config"
fi
echo "  - For current-location weather, run $here/helpers/install-weather.py and follow README.md"
echo "  - Run remindctl authorize for the reminders count"
echo "  - gh auth login (personal PR counts), if you haven't"
