# sketchybar

A [SketchyBar](https://github.com/FelixKratz/SketchyBar) setup for a developer's Mac: a thin bar along the bottom of the screen with AeroSpace workspaces, your branch and PRs, when your merges reach dev and prod, the next meeting, Claude agents, and the usual system stats. The macOS menu bar stays as it is.

Every item hides itself when the tool behind it isn't installed or set up, so it works out of the box and fills in as you add settings.

## Setup

Everything a new Mac needs, in order. Steps 1 to 4 get the bar running; the rest fill in the items you want.

### 1. Before you start

- [Homebrew](https://brew.sh).
- Xcode Command Line Tools, for `git` and for the deploy notification: `xcode-select --install`.

### 2. Clone and install

```sh
git clone https://github.com/smyhill/sketchybar ~/.config/sketchybar
~/.config/sketchybar/install.sh
```

The installer:

- Installs SketchyBar, its three fonts, `jq`, `gh` and `icalBuddy` with Homebrew (see `Brewfile`).
- Moves any existing `~/.config/sketchybar` aside first, to `~/.config/sketchybar.backup-<date>`.
- Creates `local.sh` for your settings.
- Starts SketchyBar as a login service (`brew services`), so it comes back after a restart.

It's safe to run again. If you'd rather clone somewhere else, do that and run its `install.sh`; it links `~/.config/sketchybar` to your clone.

The bar should now be at the bottom of your screen. If the icons show as boxes, the fonts weren't picked up yet: run `brew services restart sketchybar`.

### 3. Connect AeroSpace (skip if you don't use it)

The workspaces item works with any AeroSpace config, but by default it only refreshes every 5 seconds. To update the moment you switch, add this line near the top of your `aerospace.toml` (`~/.aerospace.toml` or `~/.config/aerospace/aerospace.toml`), then run `aerospace reload-config`:

```toml
exec-on-workspace-change = ['/bin/bash', '-c', '/opt/homebrew/bin/sketchybar --trigger aerospace_workspace_change']
```

On an Intel Mac use `/usr/local/bin/sketchybar`. The installer prints the line with the right path if it's missing.

### 4. Sign in to GitHub

```sh
gh auth login
```

The GitHub item (PRs to review, your PRs, failing CI) and the deploy item use this. Without it the GitHub item says "offline".

### 5. Your settings

Open `~/.config/sketchybar/local.sh` and uncomment what applies to you. It isn't committed, so `git pull` never touches it. `config.sh` lists every setting with its default.

```sh
SB_REPO="owner/name"                 # the repo you work in, as on GitHub
SB_REPO_DIR="$HOME/code/name"        # your checkout of it (branch item)
SB_PR_URL="https://app.graphite.dev/github/pr/{repo}/{pr}"   # open PRs in Graphite (default: GitHub)
SB_PRS_URL="https://app.graphite.dev/"                         # where the GitHub item's click goes
SB_DEPLOY_TAG_PREFIX="deploy"        # deploy tags like deploy-dev/api/123 and deploy-prod/api/123
SB_DEPLOY_FOLDER_MAP="datacore=dagster"   # top-level folders whose service has another name
SB_DEV_PORTS="api:3000 web:3001"     # local dev servers to look for, as name:port
SB_CONTAINER_APP="OrbStack"          # opened by the stack item's click (or "Docker")
SB_CALENDAR="you@company.com"        # default: the first calendar named like an email address
SB_PROFILE_CMD=""                    # command printing docked/laptop (default: from your displays)
```

Then run `sketchybar --reload`.

The deploy item needs your team to tag deploys in git as `<prefix>-dev/<service>/<anything>` and `<prefix>-prod/<service>/<anything>`, where `<service>` matches a top-level folder in the repo. The first run downloads the repo's history (no files) into `~/Library/Caches/sketchybar`, which takes a minute.

### 6. Calendar (meeting item)

The meeting item reads macOS Calendar, not Google directly:

1. Add your work Google account in System Settings > Internet Accounts, with Calendars turned on.
2. Wait for the calendar to show up in the Calendar app.
3. Allow SketchyBar to read Calendar when macOS asks. If it never asks, turn it on yourself: System Settings > Privacy & Security > Calendars > sketchybar.

If your meetings are on a calendar that isn't named like an email address, set `SB_CALENDAR` to the name the Calendar app shows.

### 7. Optional tools

Each of these turns on an item, or part of one, once it's installed. Nothing breaks without them.

| For | Install |
|---|---|
| Stack item (containers) | [OrbStack](https://orbstack.dev) or Docker Desktop |
| Dev access: AWS | AWS CLI with SSO, signed in once: `brew install awscli`, then `aws configure sso` and `aws sso login` |
| Dev access: Tailscale | The Tailscale app, in /Applications |
| Dev access: WARP | The Cloudflare WARP app, in /Applications |
| Agents item | [herdr](https://herdr.dev) (`brew install herdr`); the click jumps to kitty |
| Spotify item | Spotify. Allow SketchyBar to control it when macOS asks. The Like button also needs [spotify_player](https://github.com/aome510/spotify-player) (`brew install spotify_player`), signed in once |
| Slack item | Slack. It reads the badge on Slack's Dock icon, so no sign-in is needed |

### 8. Check it

- Run `~/.config/sketchybar/plugins/deploy.sh test prod` to see the deploy notification.
- Click the coffee cup: it turns orange. Click again to turn it off.
- Something missing? Each item hides when its tool or setting is missing. Look up the item's row under [Items](#items) to see what it needs.

### Updating

```sh
cd ~/.config/sketchybar && git pull && sketchybar --reload
```

Fork the repo if you want to keep your own changes and still pull updates from this one.

### Uninstalling

```sh
brew services stop sketchybar
rm ~/.config/sketchybar     # or rm -rf it, if you cloned it there
```

The installer's backup of any earlier config is in `~/.config/sketchybar.backup-<date>`.

### Troubleshooting

- Nothing shows: `brew services restart sketchybar`, then check `brew services list` says it's started.
- Watch an item's script run: `NAME=github ~/.config/sketchybar/plugins/github.sh`.
- SketchyBar's own log: `tail -f /opt/homebrew/var/log/sketchybar/sketchybar.err.log`.

## Items

Left to right:

| Item | Shows | Click | Needs |
|---|---|---|---|
| Workspaces | AeroSpace workspaces with an icon per app; the focused one is orange. With an external display, the monitor's workspaces come first, then the laptop's | Switches to it | AeroSpace (any config) |
| Focused app | Icon and name | | |
| Agents | Claude agents that need you, finished ones, how many are working. Bounces when one needs you | Jumps to that agent in kitty | [herdr](https://herdr.dev) |
| Slack | Mentions and DMs (red number) or unread channels (dot), from the Dock badge | Opens Slack | Slack |
| Meeting | Next meeting today: "in 25m · Standup", yellow within 15 minutes, red within 5 | Joins the Meet or Zoom link | Your calendar in macOS Calendar |
| Branch | Branch checked out in `SB_REPO_DIR` | Opens its PR | `SB_REPO`, `SB_REPO_DIR` |
| GitHub | PRs waiting for your review, your open PRs, and a red count of yours with failing CI | Opens `SB_PRS_URL` | `gh auth login` |
| Deploy | How many of your merged commits from the last 7 days aren't in prod yet, and for which services. A notification with confetti when your PR reaches dev, fireworks when it reaches prod | Opens the oldest waiting PR | `SB_REPO`, `SB_DEPLOY_TAG_PREFIX` |
| Dev access | Time left on your AWS SSO session, then Tailscale and Cloudflare WARP, each green or red on its own | Runs `aws sso login` | Whichever of the three you use |
| Stack | Running containers, then which dev servers are up: "8 · api web" | Opens `SB_CONTAINER_APP` | Docker or OrbStack, `SB_DEV_PORTS` |
| Spotify | Current track. Click for cover art and controls; right click plays or pauses | | Spotify (Like needs [spotify_player](https://github.com/aome510/spotify-player)) |
| CPU, memory | Percent in use, yellow then red when high | | |
| Keep awake | Coffee cup. Click and it turns orange: the Mac and display stay awake until you click again. Closing the lid still sleeps | Toggles it | |
| Battery | Percent, and a plug while charging | | |

## Laptop and docked

With an external display connected, the bar sits on that display only, with full labels. On the laptop screen alone it uses compact labels: the branch hides and the rest get shorter. Set `SB_PROFILE_CMD` to decide this yourself.

## Try the deploy notifications

```sh
~/.config/sketchybar/plugins/deploy.sh test dev
~/.config/sketchybar/plugins/deploy.sh test prod
```

The notification is a small Swift program, compiled the first time it's needed (needs Xcode Command Line Tools: `xcode-select --install`).

## Files

- `sketchybarrc`: the items and their layout
- `colors.sh`: colors and fonts
- `config.sh`: settings and their defaults; `local.sh` overrides them
- `plugins/`: one script per item
- `helpers/icon_map.sh`: app name to icon, from [sketchybar-app-font](https://github.com/kvndrsslr/sketchybar-app-font)
- `helpers/confetti.swift`: the deploy notification
