# Changes: the wallpaper-driven shell (bspwm)

Polybar and the curated theme switcher are replaced by a quickshell-based
shell where **the wallpaper is the theme** — the same system shipped in
[openbox-setup](https://justaguy.dev/drew/openbox-setup), vendored here per
the cross-WM model. This was actually the reference implementation: built on
bspwm first, then ported to openbox. The architecture contract lives in
`bspwm/quickshell/README.md`; the openbox repo's CHANGES.md covers the
shared design in depth. This file covers what's bspwm-specific.

## Shared with openbox-setup (identical files)

Bar modules and popups, the wallpaper picker with two-mode palette
extraction, the network app, weather, notification history, the theming
pipeline (kitty / rofi / dunst / GTK recolor / icon hue-match), and the
self-locating design. Cohesion is by contract: `diff -r` between the two
repos' quickshell trees shows only the intended WM-specific files.

## bspwm-specific

- **`Wm.qml`** — state from `bspc subscribe report` (event-driven, no
  polling); actions through `bspc`. No EWMH/xdotool needed here.
- **The layout system** — bsp-layout (installed user-local by the setup)
  gives nine tilings; the bar's layout button shows them as mini-diagrams
  and the panel adds live gap / border / split sliders that apply through
  `bspc config` while dragging and persist into `bspwmrc` on release.
  `Super+T` cycles. Choosing "tiled" rebuilds the default tree (custom
  layouts physically restructure bspwm's split tree; a plain `-l tiled`
  would leave the old shape).
- **`wallpaper-theme` tail** — writes `colors.sh` (border colors sourced
  by bspwmrc) and reloads via `bspc wm -r`; openbox's tail generates a
  window theme instead. bspwm has no titlebars, so the openbox repo is
  the more visually complete showcase of the generated window theming.
- **Keybinds** — sxhkd (`Super+Shift+T` picker, `Super+N` network,
  `Super+T` layouts), not rc.xml.
- **tabbed / bspwm-tabs** — unchanged from before; sources ship in-tree
  and build at install.

## Removed

- polybar as the bar (config kept as fallback), the `themes/` collection,
  `scripts/thememenu`, `scripts/wallpaper-shuffle` (the picker's random
  replaces it)

## Installer changes

- Packages: + `quickshell` (ButterRepo)
- Creates the `~/.config/dunst/dunstrc` symlink (D-Bus activation fix —
  see openbox CHANGES.md for the full story)
- Vendored `themes/Orchis-Dark-Nord` (GTK recolor template — exact-hex
  coupled, don't swap versions independently)
- Theme step fetches `theming/install_wallpaper_theme.sh` (template +
  eight Colloid Dark icon variants)
- Seed state generated from `tuxanaut.png` (butterbian brand default)

## Review focus

Same caveats as openbox-setup (hot-reload rule, Orchis hex coupling,
dunst symlink, single-monitor popups, untested wifi-password path) plus:

- `scripts/layout` assumes bsp-layout at `~/.local` (installed by this
  setup); its state lives in `/tmp` and resets per boot — desktops fall
  back to native tiled until a layout is set.

## Acceptance test

1. Bar up at login, butterbian-branded, 12 desktop pills
2. Layout button → nine tiles; drag the gap slider → windows re-tile live
3. Pick a wallpaper → bar, borders, kitty, rofi, dunst, GTK, icons follow
4. `Super+Shift+T`, `Super+N`, `Super+T` respond
5. `notify-send test` → themed notification
6. Log out/in — wallpaper, palette, and layout keybinds persist
