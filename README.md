# bspwm-setup(1)

![Made for Debian](https://img.shields.io/badge/Made%20for-Debian-A81D33?style=flat-square&logo=debian&logoColor=white)
![Last Commit](https://img.shields.io/gitea/last-commit/drew/bspwm-setup?gitea_url=https://justaguy.dev&style=flat-square&logo=forgejo&logoColor=white&color=green&label=Last%20Commit)

A minimal but functional BSPWM rice script for Debian-based systems.  
Installs all core packages, window manager configs, and themes — ready to go out of the box.

The bar is [quickshell](https://quickshell.org/): tags, media, weather, tray, a command menu, and wallpaper-driven live theming — the same shell that ships with [dwm-setup](https://justaguy.dev/drew/dwm-setup) and [openbox-setup](https://justaguy.dev/drew/openbox-setup).

Starting from a bare machine? [butterknife](https://justaguy.dev/drew/butterknife) installs Debian 13 with this setup picked from a menu. Part of the [JustAGuy Linux](https://justaguy.dev/drew) window manager collection and the [Butterbian](https://butterbian.org) family.

> **📖 Deep dive: [the wiki](https://justaguy.dev/drew/bspwm-setup/wiki).** New to bspwm? Start with [Bspwm Concepts](https://justaguy.dev/drew/bspwm-setup/wiki/Bspwm-Concepts). Want to understand the pieces, the tab tool, the scratchpad system, the wallpaper theming? Pages exist for each.

![BSPWM Desktop](screenshots/bspwm-desktop.png)

---

## INSTALLATION

### Quick install
```bash
git clone https://justaguy.dev/drew/bspwm-setup.git
cd bspwm-setup
chmod +x install.sh
./install.sh
```

> ⚠️ **XLibre users:** This script installs `xorg` as part of its core packages, which will replace [XLibre](https://x11libre.net/) if you've installed it. Remove `xorg` from `PACKAGES_CORE` in `install.sh` before running, or use `--only-config` to skip package installation entirely.

### Options

The installer supports the following options:

```bash
./install.sh [OPTIONS]

Options:
  --only-config      Only copy config files (skip packages and external tools)
  --help             Show help message
```

**Features:**
- **Streamlined installation**: Simpler, more reliable installation process
- **Better error handling**: Installation fails fast on errors to prevent partial setups

**Package Installation:** Packages are installed in logical groups (core, UI, file manager, audio, utilities, terminal, fonts) for better organization.

### Other distributions

<details>
<summary><strong>⚠️ UNSUPPORTED: Instructions for other distributions (click to expand)</strong></summary>

**IMPORTANT:** These instructions are provided as-is for advanced users. Non-Debian distributions are **NOT officially supported**. Package names and availability may vary. Use at your own risk.

**Arch Linux:**
```bash
# Install dependencies (package names may differ)
sudo pacman -S bspwm sxhkd polybar rofi dunst picom thunar \
  xorg-xbacklight pamixer pavucontrol feh flameshot firefox \
  network-manager-applet xfce4-power-manager ttf-font-awesome

# Copy configuration files
./install.sh --only-config
```

**Fedora:**
```bash
# Install dependencies (package names may differ)
sudo dnf install bspwm sxhkd polybar rofi dunst picom thunar \
  xbacklight pamixer pavucontrol feh flameshot firefox \
  network-manager-applet xfce4-power-manager fontawesome-fonts

# Copy configuration files
./install.sh --only-config
```

**openSUSE:**
```bash
# Install dependencies (package names may differ)
sudo zypper install bspwm sxhkd polybar rofi dunst picom thunar \
  xbacklight pamixer pavucontrol feh flameshot firefox \
  NetworkManager-applet xfce4-power-manager fontawesome-fonts

# Copy configuration files
./install.sh --only-config
```

</details>

### Examples

```bash
# Update only configuration files (useful for non-Debian systems)
./install.sh --only-config
```

**Note:** The script can be run from any location - it automatically detects its directory.

---

## PACKAGES

| Component             | Purpose                          |
|------------------------|----------------------------------|
| `bspwm`               | Tiling window manager            |
| `sxhkd`               | Hotkey daemon                    |
| `picom` `(yshui)`     | Compositor for transparency      |
| `quickshell`          | Bar + popups (wallpaper-themed)  |
| `rofi`                | Application launcher             |
| `dunst`               | Notifications                    |
| `kitty`               | Terminal emulator (main)         |
| `tabbed`              | Embedded tabbing for X apps      |
| `firefox-esr`         | Default web browser              |
| `thunar` + plugins    | File manager                     |
| `pipewire`            | Audio handling                   |
| `flameshot`           | Screenshot tool                  |
| `qimgv`               | Lightweight image viewer         |
| `eza`, `fd-find`, etc.| Utilities & enhancements         |

kitty, Nerd Fonts, LightDM, and the optional-tools menu are installed by [butterscripts](https://justaguy.dev/drew/butterscripts), the install scripts shared by every setup in the collection. picom, rofi, quickshell, and the GTK and icon themes (`orchis-gtk-theme-butter`, `colloid-icon-theme-butter`) come from [butterrepo](https://justaguy.dev/drew/butterrepo), the collection's apt repository.

---

## WHY THESE PIECES

The full rationale for each component (and why this stack over alternatives like mako/i3blocks/dmenu-only) lives in the wiki's **[Architecture page](https://justaguy.dev/drew/bspwm-setup/wiki/Architecture)**.

---

## APPEARANCE

**The wallpaper is the theme.** Right-click the launcher icon (or press
`Super + Shift + T`), pick a wallpaper, and everything re-themes to match —
live, no logout:

- the quickshell bar and its popups
- bspwm border colors
- kitty, rofi, and dunst
- GTK applications — a recolored [Orchis](https://github.com/vinceliuice/Orchis-theme) theme
- icons — the closest-matching [Colloid](https://github.com/vinceliuice/Colloid-icon-theme) variant

Flat, designed wallpapers (logo art) reproduce their exact colors; photos get
a muted, hand-tuned treatment. Middle-click the launcher for a random pick.
Drop your own images into `~/.config/bspwm/wallpaper/` and they appear in the
picker — no theme files to edit, ever.

> 💡 _Special thanks to [vinceliuice](https://github.com/vinceliuice) for the excellent GTK and icon themes._

---

## KEYBINDINGS

| Key Combo              | Action                                |
|------------------------|----------------------------------------|
| `Super + Enter`        | Launch terminal (kitty)                |
| `Super + Shift + Enter`| Toggle scratchpad terminal             |
| `Super + Space`        | Launch rofi                            |
| `Super + Q`            | Close focused window                   |
| `Super + /`            | Help via keybind viewer                |
| `Super + T`            | Cycle desktop layout                   |
| `Super + B`            | Launch Firefox                         |
| `Super + Shift + B`    | Launch Firefox (private window)        |
| `Super + F`            | Launch file manager (Thunar)           |
| `Super + E`            | Launch text editor (Geany)             |
| `Super + G`            | Launch GIMP                            |
| `Super + D`            | Launch Discord                         |
| `Super + O`            | Launch OBS                             |
| `Super + Shift + R`    | Restart bspwm                          |
| `Super + Shift + T`    | Wallpaper picker (re-themes everything) |
| `Super + N`            | Network app (wifi / VPN)               |
| `Super + Shift + M`    | Command menu (bar quick-settings popup) |
| `Super + 1-0, -, =`    | Switch to workspace 1-12               |
| `Super + Shift + 1-0, -, =` | Move window to workspace 1-12     |
| `Super + Alt + 1-3`    | Toggle scratchpad slot 1-3 (see below) |
| `Super + Alt + A`      | Toggle "audio" named scratchpad        |
| `Super + Alt + N`      | Toggle "notes" named scratchpad        |

Keybindings are configured via:

- `~/.config/bspwm/sxhkd/sxhkdrc`
- `~/.config/bspwm/scripts/help` (run manually or with `Super + /`)

On first login, a welcome notification points to `~/QUICKSTART-bspwm.md` — a short cheat sheet you can delete when you're comfortable.

> **Note:** sxhkd only reliably binds keys in the `a-z` / standard ASCII range. If you use a non-US keyboard layout (German, French, Russian, Japanese, etc.), bindings that involve characters outside that range may not fire. You'll need to rework the relevant `sxhkdrc` entries to use keysyms that exist on your layout, or remove them.

---

## TABS

`Super + W` puts the focused window into a tab container; `Super + Shift + W` detaches. Inside a container, `Alt + Tab` cycles tabs, `Alt + 1..0` jumps to a specific tab.

Built on the suckless `tabbed` tool with a small C reparenting helper (`bspwm-tabs`). Deep dive — including the libX11 internals, theming, and troubleshooting — on **[the Tabs wiki page](https://justaguy.dev/drew/bspwm-setup/wiki/Tabs)**.

---

## SCRATCHPAD PROMOTION

Promote any focused window into a numbered or named "scratchpad slot" you can summon and dismiss with a keybinding — inspired by dwm's `scratchtagwins` patch and i3's `move scratchpad`.

| Key Combo                       | Action                                            |
|---------------------------------|---------------------------------------------------|
| `Super + Alt + {1,2,3}`         | Slot 1/2/3: add focused window if empty, else toggle |
| `Super + Alt + Shift + {1,2,3}` | Release slot 1/2/3                                |
| `Super + Alt + A`               | Named slot "audio"                                |
| `Super + Alt + N`               | Named slot "notes"                                |

---

## THEMING AND LAYOUTS

`Super + Shift + T` opens the wallpaper picker (arrows or `hjkl` move, Enter
applies, `o` opens the wallpaper folder, Escape closes) — picking one generates the
whole desktop palette (see Appearance & Theming above). The old curated
theme switcher is retired; every wallpaper is now a theme.

The bar’s layout button opens a panel of nine tilings shown as
mini-diagrams (tall, wide, grid, monocle, …) plus live sliders for window
gap, border width, and split ratio — drag and watch windows re-tile.
`Super + T` cycles layouts; `Super + N` opens the network app.

---

## CONFIGURATION

```
~/.config/bspwm/
├── bspwmrc                # Main bspwm config
├── sxhkd/
│   └── sxhkdrc            # Keybinding configuration
├── colors.sh              # Active bspwm border colors (sourced by bspwmrc; theme-managed)
├── polybar/
│   ├── config.ini
│   └── colors.ini         # Active polybar palette (theme-managed)
├── dunst/
│   └── dunstrc            # Color values theme-managed via sed
├── rofi/
│   ├── config.rasi
│   ├── power.rasi
│   ├── keybinds.rasi
│   └── colors.rasi        # Active rofi palette (@imported by the above; theme-managed)
├── scripts/
│   ├── changevolume
│   ├── help
│   ├── power
│   ├── scratchpad
│   ├── scratchpad-promote
│   └── wallpaper-theme    # The theme engine (palette → everything)
├── themes/
│   └── <name>/            # Per-theme colors.{sh,ini,rasi} + theme.conf manifest
├── bspwm-tabs/
│   └── (tab manager source, built during install)
├── tabbed/
│   └── (tabbed source and config)
├── wallpaper/
│   └── (wallpaper images)
```

### Terminal

Both roles use kitty:
- **Main terminal** (`Super + Enter`): kitty
- **Scratchpad terminal** (`Super + Shift + Enter`): a class-tagged kitty window

---

## HIDPI

Tiny type on a 4K screen? There's no single scaling knob — each toolkit (X fonts, GTK, Qt, the cursor) has to be told separately. `bspwmrc` ships a commented **HiDPI block** at the top; uncomment it and restart bspwm (`Super + Shift + R`). Full walkthrough — 200% vs 150%, GTK/Qt/cursor, the bar — on the **[Troubleshooting wiki page](https://justaguy.dev/drew/bspwm-setup/wiki/Troubleshooting)** under *HiDPI / 4K displays*.

---

## CUSTOMIZATION

Colors are handled by the wallpaper picker (`Super + Shift + T`). For layout, fonts, gaps, keybindings, and other non-color tweaks, see the **[Customization wiki page](https://justaguy.dev/drew/bspwm-setup/wiki/Customization)** — it walks through each config file with examples.

---

## CREDITS

This project is a *config* on top of other people's software. The window manager and keybinding daemon are the work of **[baskerville](https://github.com/baskerville)** — [bspwm](https://github.com/baskerville/bspwm) and [sxhkd](https://github.com/baskerville/sxhkd). Both have been stable and minimal for years; this setup adds nothing to them, only composes them with other pieces.

Other upstream projects this setup relies on: `tabbed` from [suckless](https://suckless.org); `picom` (yshui fork); `polybar`; `rofi`; `dunst`; `feh`; `kitty`. GTK + icon themes by [vinceliuice](https://github.com/vinceliuice) — [Orchis](https://github.com/vinceliuice/Orchis-theme) and [Colloid](https://github.com/vinceliuice/Colloid-icon-theme).

---

## LICENSE

GPL-2.0 - See [LICENSE](LICENSE) for details.

## SUPPORT

<a href="https://www.buymeacoffee.com/justaguylinux" target="_blank"><img src="https://www.buymeacoffee.com/assets/img/custom_images/orange_img.png" alt="Buy me a coffee" /></a>

## CONNECT

- [YouTube](https://youtube.com/@justaguylinux) — tutorials and guides
- [Butterforge](https://justaguy.dev/drew) — source code and projects
- [The Butter Lab](https://lab.justaguylinux.com) — Discourse forum
- [The Churn](https://justaguylinux.chat) — community chat (Fluxer)
- [Wiki](https://justaguy.wiki) — documentation and guides
- [Mastodon](https://fosstodon.org/@justaguylinux) — @justaguylinux@fosstodon.org
- [Butterbian](https://butterbian.org) — a Debian-based distro

---

Made with butter by JustAGuyLinux

