# bspwm Quick Start

Welcome to the JustAGuy Linux bspwm setup. This file is yours to delete once you're comfortable.

## The one keybind to remember

**`Super + /`** — opens a searchable menu of every keybind. When in doubt, press it.

## Essentials

| Key | Action |
|---|---|
| `Super + Return` | Terminal (kitty) |
| `Super + Shift + Return` | Scratchpad terminal (toggleable kitty) |
| `Super + Space` | App launcher (rofi) |
| `Super + Shift + p` | Wallpaper picker: the desktop takes its colors |
| `Super + Shift + t` | Layout menu |
| `Super + b` | Browser |
| `Super + f` | File manager |
| `Super + e` | Editor (Geany) |
| `Super + q` | Close focused window |
| `Super + 1-0`, `minus`, `equal` | Workspace 1-12 (of the monitor you're on) |
| `Super + Shift + 1-0`, `minus`, `equal` | Move window to workspace 1-12, and follow it |
| `Super + ,` / `Super + .` | Focus the previous / next monitor |
| `Super + Shift + ,` / `Super + Shift + .` | Send window to the previous / next monitor, and follow it |
| `Super + Arrow` / `Super + h/j/k/l` | Focus window in that direction |
| `Super + Shift + Arrow` / `Super + Shift + h/j/k/l` | Swap window in that direction |
| `Super + Shift + Space` | Toggle floating |
| `Super + Shift + f` | Fullscreen |
| `Super + t` | Next layout |
| `Super + w` / `Super + Shift + w` | Tab attach / detach |
| `Super + s` / `Super + Shift + s` | Fullscreen / region screenshot |
| `Super + Shift + r` | Restart bspwm |
| `Super + x` | Power menu |

## Scratchpads

Two systems:
- `Super + Shift + Return` — toggleable kitty terminal
- `Super + Alt + {1,2,3,a,n}` — promote *any* focused window into a slot (toggle to summon/dismiss). Try it on a long-running terminal or a docs window.

## Layout

- **Config:** `~/.config/bspwm/`
- **Keybinds:** `~/.config/bspwm/sxhkd/sxhkdrc`
- **Window rules and startup:** `~/.config/bspwm/bspwmrc`
- **Scripts:** `~/.config/bspwm/scripts/`
- **The bar:** `~/.config/bspwm/polybar/config.ini`

## Getting help

- Press `Super + /` — searchable keybind reference
- Wiki: <https://justaguy.dev/butter/bspwm/wiki>
- Repo: <https://justaguy.dev/butter/bspwm>

Delete this file (`rm ~/QUICKSTART-bspwm.md`) whenever you're done with it.
