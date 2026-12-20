# Spotlight for DMS

A Raycast-style command palette for [Dux Modular Shell (DMS)](https://github.com/duxlabs-dev/dux-shell) — launch apps, switch windows, search files and clipboard history, calculate, convert units and currencies, search the web, and optionally ask AI.

![Spotlight Screenshot](screenshot.png)

## Requirements

- DMS `>= 2.1.0`
- `python3` (for the local search helper)
- Optional: `curl` (for AI gallery image previews) and an AI CLI (`claude`, `codex`, or `gemini`) for the opt-in Ask AI panel
- Works across Wayland compositors supported by DMS (Niri, Hyprland, MangoWM, Sway, labwc, Miracle WM)

## Installation & Removal

Install via the DMS Plugin Registry / Settings → Plugins, or manually:

```bash
git clone https://github.com/rendarth/dms-spotlight ~/.config/dms/plugins/dmsSpotlight
dms restart
```

To remove:

```bash
rm -rf ~/.config/dms/plugins/dmsSpotlight ~/.local/state/dms/plugins/dmsSpotlight ~/.cache/dms/plugins/dmsSpotlight
dms restart
```

## Network & Storage

- **Config:** `~/.config/dms/plugins/dmsSpotlight/spotlight.json`
- **State & usage frecency:** `~/.local/state/dms/plugins/dmsSpotlight/`
- **Cache:** `~/.cache/dms/plugins/dmsSpotlight/`
- **Optional network calls (triggered only on user query):**
  - Currency conversion rates via `api.frankfurter.dev`
  - Web search autosuggestions via Google or Kagi (configurable)
  - Static map previews via `mapmap.ai` and image fetches via `curl` when using the opt-in AI panel artifacts

## Usage

Toggle Spotlight via DMS IPC (bind this to your preferred compositor hotkey):

```bash
dms ipc call dmsSpotlight toggle
```

You can also add the **Spotlight** widget to your DankBar to open it with a click.

### Highlights

- **Apps & windows:** Fuzzy app launcher, window switcher, and frecency-based ranking.
- **Files & clipboard:** Search files (`f:` or path) and clipboard history (`cb:` / `clip`).
- **Utilities:** Inline calculator, unit & currency conversions, and natural-language timers/reminders.
- **Web search:** Bang prefixes (`g`, `ddg`, `kagi`, `yt`, `gh`, `w`, `aw`, `aur`, `pkg`, `so`, `mdn`, `npm`, `crates`, `docker`, `maps`, `tr`, `img`, `hn`).
- **Preview pane & Ask AI:** Optional side preview pane and opt-in AI panel with structured artifacts.

## Credits & License

Ported to Dux Modular Shell from [maajix/omarchy-spotlight](https://github.com/maajix/omarchy-spotlight) by **Max Randhahn**.  
Licensed under the terms of the original [LICENSE](LICENSE).
