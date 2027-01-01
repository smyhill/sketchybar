# Personal SketchyBar

A 32-pixel navy bar along the bottom of a single Mac display. The orange highlight matches the window borders. The native macOS menu bar remains at the top. Reserve 39 pixels at the bottom in AeroSpace for 7 pixels of clearance.

## Setup

Use the personal dotfiles installer after reviewing its app list, or run `./install.sh` from this checkout for SketchyBar alone. The standalone installer uses Homebrew, links the configuration and starts the service. Install AeroSpace separately for workspace indicators.

Run `gh auth login` to enable pull request counts and `remindctl authorize` to request Apple Reminders access. Check that the bar can see the reminder count after granting access. Run `sketchybar --reload` after changing settings.

## Apple Weather at your current location

1. Run `~/.config/sketchybar/helpers/install-weather.py` and choose Add Shortcut. Skip import if **SketchyBar Weather** already synced from another device. Only the unsigned generator source is tracked.
2. Run `shortcuts run "SketchyBar Weather"` once and allow location for the shortcut if prompted. Expect a temperature with F or C on the first line and a condition on the second. The two actions are Get Current Weather at Current Location and Text containing Temperature and Condition on separate lines.
3. Set `SB_WEATHER_SHORTCUT="SketchyBar Weather"` in local.sh and run `sketchybar --trigger wifi_change`. Remove legacy SB_LAT and SB_LON settings. An empty shortcut name disables lookups.

Apple Weather handles location. The bar receives no coordinates and keeps no location history. It refreshes every 15 minutes, on wake and on Wi-Fi changes. A dash indicates an unavailable reading. If it persists, run the shortcut directly and check Location Services. Condition icons use English weather descriptions. Unrecognized conditions show a thermometer.

## Local settings

Keep personal values in the ignored `local.sh`. When using the dotfiles link, edit its private target. See `local.example.sh` for examples.

| Variable | Purpose |
| --- | --- |
| SB_WEATHER_SHORTCUT | Name of the Apple Weather shortcut. Blank disables weather. |
| SB_UNIT | fahrenheit or celsius |
| SB_OWNER | GitHub user whose owned repositories are included in searches. Blank disables GitHub. |
| SB_DEV_PORTS | Space-separated name and TCP port pairs such as `web:3000 api:8000`. Blank disables server checks. |

## Reading the bar

Widgets stay visible when idle. Zero means a known empty count. A dash means no reading is available. Sign in means GitHub CLI authorization is missing. Only occupied workspaces appear.

| Item | Behavior |
| --- | --- |
| AeroSpace | Only occupied workspaces appear. Orange marks the focused one. Click a letter to switch. ChatGPT uses the OpenAI icon. |
| Codex | Number of terminal sessions running the Codex CLI. Click for ChatGPT. This does not measure task progress. |
| Discord and Messages | Show available Dock badges. A dot or an icon may represent unnumbered activity. Click to open the app. No message database access. |
| Reminders | Unique incomplete items due today or overdue. Orange indicates overdue items. Click to open Reminders. |
| GitHub | Review requests · my open pull requests, plus a red failure count when needed. Click to see the owner's open PRs. |
| Servers | Ports — until configured, Ports 0 when idle, then the names of listening services. |
| Now Playing | Beside Reminders on the left. System media via [media-control](https://github.com/ungive/media-control). Click the title for supplied artwork, metadata and transport controls. Right-click to toggle playback. |
| Weather | Current local conditions and temperature from Apple Weather. Click to open Weather. |
| AirPods | Lower reported earbud charge, or main device charge when available. Shows AirPods — without a battery reading. |
| Network | Download and upload on the default interface. K and M mean decimal KB/s and MB/s. |
| CPU and memory | Current usage percentages. |
| Coffee cup | Click to toggle the display and system sleep inhibitor. Orange means active. |
| Battery | Charge percentage and charging status. |
