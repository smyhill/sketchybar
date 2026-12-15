#!/bin/bash
# Colors are 0xAARRGGBB (f2 = 95% opacity for all text). Solid dark navy (kitty theme), near-white text; orange matches JankyBorders.
export BAR_COLOR=0xff16153a
export FG=0xf2fff7ee
export DIM=0xf2dcd6f5
export ACCENT=0xffff9500
export ON_ACCENT=0xff1e1c44
export RED=0xf2ff6e6e
export GREEN=0xf25af78e
export YELLOW=0xf2f4f99d
export ITEM_BG=0x40ffffff

export TEXT_FONT="JetBrains Mono:ExtraBold:12.0"
export ICON_FONT="JetBrainsMono Nerd Font:Regular:14.0"
export APP_FONT="sketchybar-app-font:Regular:14.0"

export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"

# Settings (repo, deploy tags, ports, ...) and the docked/laptop helpers: config.sh, overridden by local.sh
source "$HOME/.config/sketchybar/config.sh"
