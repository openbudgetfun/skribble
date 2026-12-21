---
title: SkribbleMono Nerd Font for terminals
description: Install and configure SkribbleMono Nerd Font — skribble's hand-drawn monospace typeface patched with Powerline, Font Awesome, Devicons, Octicons, Codicons, Material Design, Weather, and Seti icons.
---

# SkribbleMono Nerd Font for terminals

`SkribbleMono` is skribble's hand-drawn monospace typeface, roughened from Recursive Mono Linear at Gentle, Playful, and Expressive roughness. Every main-group release ships official Nerd Fonts builds of `SkribbleMono` so you can use skribble's lettering in your terminal, shell prompt, file tree, and editor alongside crisp Powerline, Font Awesome, Devicons, Octicons, Codicons, Material Design, Weather, Seti-UI, Pomicons, Font Logos, and IEC Power symbols.

The glyphs are patched with the official Nerd Fonts `font-patcher` (`--complete`), keeping the icons crisp so Powerline separators tile cleanly while your code stays hand-drawn.

## Choose a roughness level and variant

Pick a roughness level first:

- **Gentle** — subtle wobble; the easiest to read for long terminal and coding sessions.
- **Playful** — skribble's default hand-drawn character.
- **Expressive** — the boldest wobble.

Each release archive includes **both** Nerd Fonts variants in four styles (`Regular`, `Bold`, `Italic`, `Bold Italic`):

- **Nerd Font** (recommended for most terminals) — icons can expand up to two cells when followed by whitespace, making small symbols easier to read. Works well in Ghostty, kitty, WezTerm, Alacritty, iTerm2, Windows Terminal, VS Code, and Cursor.
- **Nerd Font Mono** — every glyph is strictly one cell wide (`spacing=mono`). Pick this for strict single-cell emulators (macOS Terminal, older terminals, or any setup where icons look clipped or overlap the next character).

Patched families use distinct names so they install cleanly beside the plain `SkribbleMono` faces:

| Level      | Standard family                    | Mono family                             | Short GDI names (`NF` / `NFM`)                             | Release archive                            |
| ---------- | ---------------------------------- | --------------------------------------- | ---------------------------------------------------------- | ------------------------------------------ |
| Gentle     | `SkribbleMonoGentle Nerd Font`     | `SkribbleMonoGentle Nerd Font Mono`     | `SkribbleMonoGentle NF` / `SkribbleMonoGentle NFM`         | `SkribbleMonoGentleNerdFont-<tag>.zip`     |
| Playful    | `SkribbleMonoPlayful Nerd Font`    | `SkribbleMonoPlayful Nerd Font Mono`    | `SkribbleMonoPlayful NF` / `SkribbleMonoPlayful NFM`       | `SkribbleMonoPlayfulNerdFont-<tag>.zip`    |
| Expressive | `SkribbleMonoExpressive Nerd Font` | `SkribbleMonoExpressive Nerd Font Mono` | `SkribbleMonoExpressive NF` / `SkribbleMonoExpressive NFM` | `SkribbleMonoExpressiveNerdFont-<tag>.zip` |

## Download

Download the archives from the latest [GitHub release](https://github.com/openbudgetfun/skribble/releases/latest), or fetch all three levels with the GitHub CLI:

```bash
gh release download -R openbudgetfun/skribble --pattern 'SkribbleMono*NerdFont-*.zip'
```

To grab only one level (for example Gentle):

```bash
gh release download -R openbudgetfun/skribble --pattern 'SkribbleMonoGentleNerdFont-*.zip'
```

Each zip contains eight TTF files (four styles for `Nerd Font` and four for `Nerd Font Mono`), `OFL.txt` for Recursive / `SkribbleMono`, and `LICENSE-NERD-FONTS.txt` for the Nerd Fonts patcher and bundled icon sets.

## Install

### macOS

Unzip the archive and either double-click the `.ttf` files to install them with **Font Book**, or copy them directly into your user fonts directory:

```bash
unzip SkribbleMonoGentleNerdFont-*.zip -d ~/Library/Fonts/SkribbleMonoGentleNerdFont
```

### Linux

Extract the `.ttf` files into `~/.local/share/fonts/` and rebuild the fontconfig cache:

```bash
mkdir -p ~/.local/share/fonts/skribble-mono-nerd-font
unzip SkribbleMonoGentleNerdFont-*.zip '*.ttf' -d ~/.local/share/fonts/skribble-mono-nerd-font
fc-cache -fv
```

Confirm fontconfig sees the families:

```bash
fc-list | grep -i SkribbleMono
fc-list :spacing=mono | grep -i SkribbleMono
```

### Windows

1. Extract the `.zip` archive in File Explorer.
2. Select the `.ttf` files you want (either the `NerdFont` or `NerdFontMono` set, or both).
3. Right-click and choose **Install** (or **Install for all users**).

## Configure your terminal

The examples below use `SkribbleMonoGentle Nerd Font`. Swap in `Playful` or `Expressive` for stronger wobble, or append `Mono` (`SkribbleMonoGentle Nerd Font Mono`) for strict single-cell icons.

### Ghostty

In `~/.config/ghostty/config`:

```ini
font-family = SkribbleMonoGentle Nerd Font
font-size = 14
```

### kitty

In `~/.config/kitty/kitty.conf`:

```conf
font_family      SkribbleMonoGentle Nerd Font
bold_font        auto
italic_font      auto
bold_italic_font auto
font_size        14.0
```

### WezTerm

In `~/.wezterm.lua`:

```lua
local wezterm = require 'wezterm'
local config = wezterm.config_builder()

config.font = wezterm.font('SkribbleMonoGentle Nerd Font')
config.font_size = 14.0

return config
```

### Alacritty

In `~/.config/alacritty/alacritty.toml`:

```toml
[font]
size = 14.0

[font.normal]
family = "SkribbleMonoGentle Nerd Font"
style = "Regular"
```

### iTerm2

Open **Settings → Profiles → Text → Font**, click the font picker, and select **SkribbleMonoGentle Nerd Font** (or **SkribbleMonoGentle Nerd Font Mono**).

### macOS Terminal

Open **Settings → Profiles → Text → Font → Change…** and select **SkribbleMonoGentle Nerd Font Mono**. macOS Terminal enforces strict single-cell glyph widths, so the `Mono` variant keeps icons aligned.

### Windows Terminal

In `settings.json`, under `profiles.defaults`:

```json
{
  "profiles": {
    "defaults": {
      "font": {
        "face": "SkribbleMonoGentle Nerd Font",
        "size": 12
      }
    }
  }
}
```

### GNOME Terminal and Konsole

- **GNOME Terminal**: open **Preferences → [your profile] → Text**, enable **Custom font**, and choose **SkribbleMonoGentle Nerd Font Mono** (GNOME Terminal filters its picker to `spacing=mono` fonts).
- **Konsole**: open **Settings → Edit Current Profile → Appearance → Font → Choose…** and pick **SkribbleMonoGentle Nerd Font** (or **SkribbleMonoGentle Nerd Font Mono** if you prefer single-cell icons).

### VS Code and Cursor integrated terminals

In `settings.json`:

```json
{
  "terminal.integrated.fontFamily": "SkribbleMonoGentle Nerd Font",
  "terminal.integrated.fontSize": 14
}
```

### Neovim GUIs

In Neovide, Goneovim, or VimR, set `guifont` in your `init.lua`:

```lua
vim.o.guifont = 'SkribbleMonoGentle Nerd Font:h14'
```

Or in Vimscript (`init.vim`):

```vim
set guifont=SkribbleMonoGentle\ Nerd\ Font:h14
```

Switch to `SkribbleMonoGentle Nerd Font Mono:h14` if your GUI clips double-width icons in statuslines or file trees.

## Verify your setup

Run this snippet in your terminal (zsh or bash 4.2+) to render one glyph from every major Nerd Fonts set (Powerline divider & branch, Font Awesome, Devicons, Octicons, Codicons, supplementary-plane Material Design, Weather, and Seti-UI):

```bash
printf '\ue0b0 \ue0a0 \uf015 \ue7a8 \uf408 \uea60 \U000f0001 \ue30d \ue5fa\n'
```

You should see crisp icons — a filled right triangle, git branch, house, Rust gear, GitHub octocat, plus sign, vector square, sun, and npm folder icon — with no missing-glyph tofu boxes.

If you use [Starship](https://starship.rs) or [Oh My Posh](https://ohmyposh.dev), open a Git repository directory and check that branch icons, language badges, and Powerline prompt segments align without gaps or fallback boxes.

## Troubleshooting

- **Wrong family name**: check the exact installed family name rather than the filename.
  - Linux (and macOS with fontconfig): `fc-list : family | grep -i skribble`
  - Ghostty: `ghostty +list-fonts | grep -i skribble`
  - kitty: `kitty +list-fonts | grep -i skribble`
  - Legacy Windows GDI apps that cap family names at 31 characters use the short alias (`SkribbleMonoGentle NF` / `SkribbleMonoGentle NFM`).
- **Icons cut off or overlapping neighbouring characters**: switch from `Nerd Font` to `Nerd Font Mono` (`SkribbleMonoGentle Nerd Font Mono`).
- **Font does not appear on Linux**: run `fc-cache -fv` after copying the `.ttf` files into `~/.local/share/fonts/`, then fully restart your terminal emulator.
- **Plain `SkribbleMono` is already installed**: no action is needed — the Nerd Font families use separate names (`SkribbleMonoGentle Nerd Font` vs `SkribbleMonoGentle`) and do not collide.

## Build from source

Contributors can generate and verify the three Nerd Font archives locally inside the pinned `devenv` shell (which provides FontForge and fonttools):

```bash
devenv shell -- dart run packages/skribble_font_roughen/bin/nerd_fonts.dart --tag dev
```

The tool downloads and SHA-256-verifies the `FontPatcher.zip` pinned in `tool/asset_sources.txt` into a temporary directory, patches all 12 `SkribbleMono` faces into both variants (24 TTFs), checks all required codepoints, advance widths, and `post.isFixedPitch`, and writes the zips into `build/nerd-fonts/`.
