# bspwm Quick Start

Welcome to the JustAGuy Linux bspwm setup. This file is yours to delete once you're comfortable.

## The one keybind to remember

**`Super + /`** — opens a searchable menu of every keybind. When in doubt, press it.

## Essentials

| Key | Action |
|---|---|
| `Super + Return` | Terminal (kitty) |
| `Super + Shift + Return` | Scratchpad terminal (toggleable kitty) |
| `Super + space` | App launcher (rofi) |
| `Super + b` | Browser |
| `Super + f` | File manager |
| `Super + q` | Close focused window |
| `Super + 1-0`, `minus`, `equal` | Switch to workspace 1-12 |
| `Super + shift + 1-0`, `minus`, `equal` | Move window to workspace 1-12 |
| `Super + Arrow` / `Super + h/j/k/l` | Focus window in that direction |
| `Super + shift + Arrow` / `Super + shift + h/j/k/l` | Swap window in that direction |
| `Super + shift + space` | Toggle floating |
| `Super + shift + f` | Fullscreen |
| `Super + t` | Cycle desktop layout |
| `Super + w` / `Super + shift + w` | Tab attach / detach |
| `Super + s` / `Super + shift + s` | Fullscreen / region screenshot |
| `Super + shift + r` | Restart bspwm |
| `Super + x` | Power menu |

## Scratchpads

Two systems:
- `Super + Shift + Return` — toggleable kitty terminal
- `Super + Alt + {1,2,3,a,n}` — promote *any* focused window into a slot (toggle to summon/dismiss). Try it on a long-running terminal or a docs window.

## Layout

- **Config:** `~/.config/bspwm/`
- **Keybinds:** `~/.config/bspwm/sxhkd/sxhkdrc`
- **Scripts:** `~/.config/bspwm/scripts/`
- **Theming:** wallpaper-driven — `Super+Shift+T` picks a wallpaper; bar, borders, kitty, rofi, dunst, GTK, and icons follow

## Getting help

- Press `Super + /` — searchable keybind reference
- Wiki: <https://justaguy.dev/drew/bspwm-setup/wiki>
- Repo: <https://justaguy.dev/drew/bspwm-setup>

Delete this file (`rm ~/QUICKSTART-bspwm.md`) whenever you're done with it.
