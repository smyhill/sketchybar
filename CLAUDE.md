# CLAUDE.md

Notes for Claude Code (or any coding agent) working on this SketchyBar setup. README.md covers setup and the items from a user's side; this covers how to change the bar safely.

## How it fits together

- `sketchybarrc` adds every item: its side, script, `update_freq`, click action and event subscriptions. It's bash, run once on start and on `sketchybar --reload`.
- Each item's script is in `plugins/`. SketchyBar runs it with `$NAME` (the item), `$SENDER` (the event, e.g. `routine`, `mouse.entered`, `front_app_switched`) and sometimes `$INFO`. The script draws with `sketchybar --set "$NAME" ...`.
- Every plugin starts with `source "$HOME/.config/sketchybar/colors.sh"`. That loads the colors and fonts, then `config.sh` (settings, defaults, helpers), which loads the user's `local.sh`.
- Use the single built-in display. Call `hide` from `config.sh` when an item has no data.
- Caches and state live in `~/Library/Caches/sketchybar` (`$SB_CACHE`). Don't write into the repo folder.

## Rules

- This repo is public and shared. Never commit personal or company details: repo names, paths, hostnames, emails, tokens. They belong in `local.sh`, which is gitignored. Don't edit or commit `local.sh` unless the user asks; it's theirs.
- A new setting goes in `config.sh` with a default that works for anyone (or empty, which hides the item), plus a commented example in `local.example.sh`, plus a line in the README's settings block.
- Every item hides itself (`drawing=off`) when its tool, app or setting is missing. Never leave an error or a broken label in the bar.
- Scripts run every few seconds. Keep them fast. Poll GitHub every 300 seconds and weather every 900 seconds.
- Each plugin starts with a short comment: what it shows, what the click does, what it needs.
- Plain bash with macOS (BSD) tools: `date -j`, `sed -i ''`, `stat -f`. No GNU-only flags. `jq` is available; Python may not be.
- Keep README.md in step when an item's behavior, click or requirements change (the Items table and settings block).

## Testing a change

1. `bash -n plugins/<name>.sh` for syntax.
2. `sketchybar --reload`, or run one script directly. It draws into the live bar: `NAME=<item> ~/.config/sketchybar/plugins/<name>.sh`.
3. Read what an item now shows: `sketchybar --query <item> | jq '{drawing: .geometry.drawing, label: .label.value, color: .label.color}'`. List items with `sketchybar --query bar | jq '.items'`.
4. Check the bottom edge of the built-in display. Save any screenshots in `~/Screenshots`.
5. To test without touching the live bar, copy the folder to a temporary `HOME`, put a stub `sketchybar` that echoes its arguments first on `PATH`, and run plugins with `HOME` pointing there. `colors.sh` sets `PATH`, so prepend the stub there in the copy. Leave out `local.sh` to see what a new user gets.
6. Check long media titles and a full set of occupied workspaces for overlap.
7. Logs: `/opt/homebrew/var/log/sketchybar/sketchybar.err.log`.

## SketchyBar quirks found the hard way

- SketchyBar kills background children of a plugin when the script exits. For a process that must outlive the script (like `caffeinate` in `awake.sh`), run it as a launchd job: `launchctl submit -l <label> -- <command>`, stop it with `launchctl remove <label>`, check it with `launchctl list <label>`.
- A `click_script` runs with `$SENDER` still set to the last hover event, so `$SENDER` can't tell a click from a hover. Pass an argument in the click script (`plugins/x.sh click`) and branch on `$1`.
- Items on the right are added from the right edge inwards: a later `--add item ... right` sits further left.
- One item has one label color. To color parts differently, use several items side by side with zero padding between them.
- `label.max_chars=0` means no limit.
- `sketchybar --query displays` lists displays with `arrangement-id`, which is what `--bar display=` takes. It doesn't say which one is built in; `aerospace list-monitors` or `system_profiler SPDisplaysDataType` do.
- Custom events: `sketchybar --add event <name>` in `sketchybarrc`, `--subscribe <item> <name>`, fire with `sketchybar --trigger <name>`. AeroSpace fires `aerospace_workspace_change` through `exec-on-workspace-change` in the user's AeroSpace config.
- Synthetic keypresses (`CGEventPost`) don't trigger global hotkeys, so they can't test click or shortcut behavior. Run the script directly instead.
- After font installs, icons show as boxes until SketchyBar restarts: `brew services restart sketchybar`.

## Committing

- Commit messages say what changed for the person looking at the bar.
- If this folder is a git submodule inside someone's dotfiles, commit and push here first, then commit the updated submodule in the dotfiles repo.
