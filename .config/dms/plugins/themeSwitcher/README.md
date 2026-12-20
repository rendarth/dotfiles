# Theme Switcher (DMS Plugin)

A native Dux Modular Shell (DMS) bar widget and filterable visual theme switcher for DMS built-in, dynamic, and custom themes (`~/.config/dms/themes/`).

## Features

- Scans `~/.config/dms/themes/*/theme.json` and displays SVG/image previews (`preview-dark.*` / `preview-light.*` / `preview.*`) or live color-palette swatches.
- Includes DMS built-in stock themes (`blue`, `purple`, `green`, `orange`, `red`, `cyan`, `pink`, `amber`, `coral`) and `dynamic` (wallpaper) mode.
- Instant search filter, category chips (`All`, `Custom`, `Built-in`), and one-click Light/Dark mode toggle.
- IPC target for keybindings:
  - `dms ipc call themeSwitcher toggle`
  - `dms ipc call themeSwitcher refresh`

## Installation

Place this directory at `~/.config/dms/plugins/themeSwitcher/`, restart DMS (`dms restart`), and enable **Theme Switcher** in DMS Settings -> Plugins.
