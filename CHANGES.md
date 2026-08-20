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
- **The layout system** — `scripts/layout` is a self-contained engine
  (no external bsp-layout dependency): nine tilings built with
  desktop-scoped preselections and `bspc node -B` balancing, so there is
  no float math in the shell and nothing monitor-specific. A single
  flock-guarded daemon rebuilds a desktop only when its visible window
  set changes — manual swaps survive, and desktop focus never reshuffles
  windows. It exists only while a custom layout is active (~1 MB PSS,
  event-driven, no polling): it is spawned on demand by `set`, retires
  itself when the last custom layout is cleared, and the bspwmrc launch
  exits instantly unless a `bspc wm -r` happens mid-use. The bar's layout button shows
  the tilings as mini-diagrams and the panel adds live gap / border /
  split sliders that apply through `bspc config` while dragging and
  persist into `bspwmrc` on release. `Super+T` cycles. Choosing "tiled"
  rebuilds the canonical spiral deterministically (custom layouts
  physically restructure bspwm's split tree; a plain `-l tiled` would
  leave the old shape).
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

- `scripts/layout` keeps its state (per-desktop layout + window-set
  signature) in `$XDG_RUNTIME_DIR`, which resets per login — desktops
  fall back to native tiled until a layout is set. Builds freeze
  `removal_adjustment` (restored via trap; rebuilds are already
  serialized by the build lock) because bspwm otherwise re-picks
  collapsing splits by monitor aspect mid-build — this is what makes
  the shapes orientation-independent (portrait monitors included).
  The tiled reset starts its spiral along the monitor's long side.
- bspwmrc distributes the 12 desktops evenly across monitors (2 → 1-6 /
  7-12); the split logic is verified against mocked monitor lists but
  untested on real multi-head hardware. Monitor hotplug needs a bspwm
  restart (Super+Shift+R) to rebalance. The bar spawns per screen; its
  12 pills stay global (each monitor's current desktop shows selected).
- Scratchpads summon to the focused desktop (hidden → show here,
  visible elsewhere → bring here, visible here → hide) instead of
  jumping the view to wherever the window was hidden.

## Acceptance test

1. Bar up at login, butterbian-branded, 12 desktop pills
2. Layout button → nine tiles; drag the gap slider → windows re-tile live
3. Pick a wallpaper → bar, borders, kitty, rofi, dunst, GTK, icons follow
4. `Super+Shift+T`, `Super+N`, `Super+T` respond
5. `notify-send test` → themed notification
6. Log out/in — wallpaper, palette, and layout keybinds persist
