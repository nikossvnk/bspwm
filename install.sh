#!/usr/bin/env bash

# JustAGuy Linux - bspwm
# https://justaguy.dev/butter/bspwm

set -e

# Command line options
ONLY_CONFIG=false

# Parse arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --only-config)
            ONLY_CONFIG=true
            shift
            ;;
        --help)
            echo "Usage: $0 [OPTIONS]"
            echo "  --only-config      Only copy config files (skip packages and external tools)"
            echo "  --help            Show this help message"
            exit 0
            ;;
        *)
            echo "Unknown option: $1"
            echo "Use --help for usage information"
            exit 1
            ;;
    esac
done

# Paths
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="$HOME/.config/bspwm"
TEMP_DIR="/tmp/bspwm_$$"
LOG_FILE="$HOME/bspwm-install.log"
BUTTER_RAW="https://justaguy.dev/drew/butterscripts/raw/branch/main"
DEFAULT_WALLPAPER=pat-bspwm-desk.png

# Logging and cleanup
exec > >(tee -a "$LOG_FILE") 2>&1
trap 'rm -rf "$TEMP_DIR"' EXIT
mkdir -p "$TEMP_DIR"

# Colors
RED='\033[0;31m'
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
CYAN='\033[0;36m'
NC='\033[0m'

die() { echo -e "${RED}ERROR: $*${NC}" >&2; exit 1; }
warn() { echo -e "${YELLOW}WARNING: $*${NC}" >&2; }
msg() { echo -e "${CYAN}$*${NC}"; }

# Fetch a butterscript into TEMP_DIR and run it.
# Runs from a file (not a pipe) so scripts can prompt the user.
run_script() {
    local path="$1"; shift
    local file="$TEMP_DIR/${path##*/}"
    wget -qO "$file" "$BUTTER_RAW/$path" && bash "$file" "$@"
}

# Package names target Debian 13 (trixie); newer releases (forky/sid) and Ubuntu differ
if [ "$ONLY_CONFIG" = false ]; then
    . /etc/os-release 2>/dev/null || die "Cannot read /etc/os-release to verify OS"
    case " $ID ${ID_LIKE:-} " in
        *" ubuntu "*) die "Unsupported OS: ${PRETTY_NAME:-unknown}. Ubuntu-based systems are not supported." ;;
    esac
    DEBIAN_BASE=$(cat /etc/debian_version 2>/dev/null || true)
    case "$DEBIAN_BASE" in
        13|13.*) ;;
        *) die "Unsupported OS: ${PRETTY_NAME:-unknown}. This installer requires a Debian 13 (trixie) base (found: ${DEBIAN_BASE:-no /etc/debian_version})." ;;
    esac
fi

# an update keeps what was printed above it
[ "$ONLY_CONFIG" = true ] || clear 2>/dev/null || true
printf '\033[1mbspwm\033[0m\n\033[2mfor Debian, colored by your wallpaper · justaguy.dev/butter/bspwm\033[0m\n\n'

# A machine with no login screen yet (a minimal Debian) needs a reboot at
# the end, not a logout: remembered now, before one gets installed
DM_AT_START=$(systemctl is-active display-manager 2>/dev/null || true)

PACKAGES=(
    # core: X, bspwm and its keys (x11-utils has the xev randr-watch listens with)
    xorg dbus-x11 x11-xserver-utils x11-utils xdotool
    bspwm sxhkd

    # desktop: bar, compositor, menus, notifications, wallpaper, GTK settings,
    # network applet, polkit, brightness, screenshots, the clock's calendar
    polybar picom rofi dunst feh xsettingsd nwg-look network-manager-gnome lxpolkit
    brightnessctl flameshot gsimplecal

    # the wallpaper picker: butterpal (butterrepo) makes the palette, the
    # thumbnailer the grid's pictures
    butterpal libgdk-pixbuf2.0-bin

    # monitors: arandr arranges them (randr-watch switches new ones on)
    arandr

    # gtk + icon themes (butterrepo): Orchis is the template the wallpaper
    # recolors, Colloid's folder colors are picked by the palette's hue
    orchis-gtk-theme-butter colloid-icon-theme-butter

    # file manager + network shares
    thunar thunar-archive-plugin thunar-volman
    gvfs-backends gvfs-fuse dialog mtools smbclient cifs-utils fd-find unzip

    # audio
    pavucontrol pulsemixer pamixer pipewire-audio

    # utilities
    avahi-daemon acpi acpid upower power-profiles-daemon
    xdg-user-dirs-gtk butterview buttertools firefox-esr
    libnotify-bin libnotify-dev

    # build and fetch tools (tabbed and bspwm-tabs are built here)
    build-essential libx11-dev libxft-dev libxinerama-dev curl wget

    # fonts
    fonts-recommended fonts-font-awesome fonts-noto-color-emoji fonts-inter
)

if [ "$ONLY_CONFIG" = false ]; then
    # lists only: a full upgrade is the user's to run
    msg "Refreshing package lists..."
    sudo apt-get update || die "apt-get update failed - fix the source it names above, then run the installer again"

    # Add butterrepo (provides picom, rofi, butterpal, butterview and the themes)
    msg "Checking butterrepo..."
    run_script "setup/add_butterrepo.sh"

    msg "Installing packages..."
    sudo apt-get install -y "${PACKAGES[@]}" || die "Package installation failed"

    # Enable services
    sudo systemctl enable avahi-daemon acpid
else
    msg "Skipping package installation (--only-config mode)"
fi

# Setup directories
xdg-user-dirs-update
mkdir -p ~/Screenshots

# Drop quickstart cheatsheet in $HOME (user can delete once read)
if [ -f "$SCRIPT_DIR/QUICKSTART.md" ]; then
    cp "$SCRIPT_DIR/QUICKSTART.md" "$HOME/QUICKSTART-bspwm.md"
fi

# Handle existing config
if [ -d "$CONFIG_DIR" ]; then
    clear 2>/dev/null || true
    read -rp "Found existing bspwm config. Backup? (y/n) " REPLY
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        BACKUP_DIR="$CONFIG_DIR.bak.$(date +%s)"
        mv "$CONFIG_DIR" "$BACKUP_DIR"
        msg "Backed up existing config to $BACKUP_DIR"
    else
        clear 2>/dev/null || true
        read -rp "Overwrite without backup? (y/n) " REPLY
        [[ $REPLY =~ ^[Yy]$ ]] || die "Installation cancelled"
        # the wallpapers stay: only a full install fetches them
        find "$CONFIG_DIR" -mindepth 1 -maxdepth 1 ! -name wallpaper -exec rm -rf {} +
    fi
fi

# Copy configs
msg "Setting up configuration..."
[ -d "$SCRIPT_DIR/bspwm" ] || die "bspwm directory not found"
mkdir -p "$CONFIG_DIR"
cp -r "$SCRIPT_DIR"/bspwm/. "$CONFIG_DIR"/ || die "Failed to copy configs"

# the wallpapers and the last one picked come back from the backup: they
# are not config
if [ -n "${BACKUP_DIR:-}" ]; then
    [ -d "$BACKUP_DIR/wallpaper" ] && mv "$BACKUP_DIR/wallpaper" "$CONFIG_DIR/wallpaper"
    if [ -f "$BACKUP_DIR/current-wallpaper" ]; then
        # a pick inside the old folder now lives in the new one
        sed "s|^$BACKUP_DIR/|$CONFIG_DIR/|" "$BACKUP_DIR/current-wallpaper" > "$CONFIG_DIR/current-wallpaper"
    fi
fi

# Make scripts executable
chmod +x "$CONFIG_DIR"/bspwmrc "$CONFIG_DIR"/polybar/polybar-bspwm
find "$CONFIG_DIR"/scripts -type f -exec chmod +x {} \; 2>/dev/null || true

# The wallpapers: one folder all the setups share (~/.local/share/wallpapers),
# linked here as wallpaper/. An earlier install's own folder is moved into
# it; a full install downloads the collection when there is none yet.
if [ "$ONLY_CONFIG" = false ]; then
    msg "Setting up the wallpapers..."
    run_script "theming/install_wallpapers.sh" --clone "$CONFIG_DIR/wallpaper" || die "Failed to set up the wallpapers"
else
    run_script "theming/install_wallpapers.sh" "$CONFIG_DIR/wallpaper" || warn "Could not link the wallpapers to the shared folder - this setup keeps its own"
fi

# The themes the wallpaper picker offers beside "From wallpaper" (Nord,
# Everforest...): one file all the setups share, in ~/.local/share/butter-themes
run_script "theming/install_themes.sh" || warn "Could not fetch the picker's themes - it offers the wallpaper's own colors only"

# Install essential components
if [ "$ONLY_CONFIG" = false ]; then
    cd "$TEMP_DIR"

    # --no-config: kitty.conf ships in bspwm/kitty (session-local, exported by
    # bspwmrc), so ~/.config/kitty is left alone for other WMs on this machine.
    msg "Installing kitty..."
    run_script "kitty/install_kitty.sh" --no-config || warn "Kitty installation failed - you can install it manually later"

    msg "Building and installing tabbed..."
    (cd "$CONFIG_DIR/tabbed" && make && sudo make install) || die "Failed to build tabbed"

    msg "Building bspwm-tabs (C tab manager)..."
    (cd "$CONFIG_DIR/bspwm-tabs" && make) || die "Failed to build bspwm-tabs"

    msg "Installing fonts..."
    run_script "theming/install_nerdfonts.sh" || warn "Font installation failed - you can install fonts manually later"

    # the editor Super+E opens: Geany 2.1 from butterrepo with the
    # butterscripts config (after the fonts, so its own font step is skipped)
    msg "Installing geany..."
    run_script "geany/install_geany.sh" || warn "Geany installation failed - Super+E needs an editor called geany"

    msg "Installing themes..."
    run_script "theming/install_theme.sh" || warn "Theme installation failed - you can install themes manually later"

    msg "Installing display manager..."
    run_script "system/install_lightdm.sh" || warn "The display manager installer stopped - run it later: bash <(wget -qO- $BUTTER_RAW/system/install_lightdm.sh)"
else
    msg "Skipping external tool installation (--only-config mode)"
fi

# Ensure ~/.local/bin is on PATH for display-manager logins.
# DM sessions source ~/.xsessionrc but never ~/.profile, so user-built tools
# in ~/.local/bin would otherwise be unfindable when launched from the WM.
if ! grep -qs '.local/bin' "$HOME/.xsessionrc" 2>/dev/null; then
    msg "Ensuring ~/.local/bin is on PATH via ~/.xsessionrc..."
    cat >> "$HOME/.xsessionrc" <<'XSESSIONRC_EOF'

# Added by justaguylinux setup: ensure ~/.local/bin is on PATH
case ":$PATH:" in
    *":$HOME/.local/bin:"*) ;;
    *) PATH="$HOME/.local/bin:$PATH"; export PATH ;;
esac
XSESSIONRC_EOF
fi

# The colors: from the wallpaper picked last (the default the first time),
# written into the fresh files - polybar, the borders, rofi, dunst, kitty,
# GTK and icons. The default has to exist: the folder is cloned once, on
# the first install, so a default it lacks is fetched alone.
WALLPAPER=$(cat "$CONFIG_DIR/current-wallpaper" 2>/dev/null || true)
if [ ! -f "$WALLPAPER" ]; then
    WALLPAPER="$CONFIG_DIR/wallpaper/$DEFAULT_WALLPAPER"
    if [ ! -f "$WALLPAPER" ]; then
        mkdir -p "$CONFIG_DIR/wallpaper"
        wget -qO "$WALLPAPER" "https://raw.githubusercontent.com/drewgrif/wallpapers/main/$DEFAULT_WALLPAPER" \
            || { rm -f "$WALLPAPER"; warn "could not fetch the default wallpaper ($DEFAULT_WALLPAPER)"; }
    fi
    # without it, the first wallpaper in the folder: the desktop still
    # gets its colors
    [ -f "$WALLPAPER" ] || WALLPAPER=$(find -H "$CONFIG_DIR/wallpaper" -maxdepth 1 -type f \
        \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' \) 2>/dev/null | sort | head -n 1)
fi
if [ -f "$WALLPAPER" ]; then
    "$CONFIG_DIR/scripts/wallpaper-theme" "$WALLPAPER" \
        || warn "The colors were not applied - pick a wallpaper with Super + Shift + p"
fi

# Optional tools come last: their menu can reboot, and everything above is
# done by then. A whole line read, so the Enter after y doesn't land in the
# next menu; no answer (no terminal) is a no
if [ "$ONLY_CONFIG" = false ]; then
    clear 2>/dev/null || true
    read -r -p "Install optional tools (browsers, editors, etc)? (y/n) " REPLY || REPLY=n
    if [[ $REPLY =~ ^[Yy] ]]; then
        run_script "setup/optional_tools.sh" || msg "Optional tools exited (this is normal if canceled by user)"
    fi
fi

# Done
echo -e "\n${GREEN}Installation complete!${NC}"
if [ "$DM_AT_START" = active ] || [ "$ONLY_CONFIG" = true ]; then
    echo "1. Log out and select 'bspwm' from your display manager"
else
    echo "1. Reboot, then select 'bspwm' at the login screen"
    echo "   (a reboot, not a logout: the login screen and the session services start with it)"
fi
echo "2. Press Super + / for keybindings"
echo "3. Super + Return for terminal, Super + Space for rofi"
echo "4. Super + Shift + p to pick a wallpaper: the desktop takes its colors"
echo "5. See ~/QUICKSTART-bspwm.md for a quick reference"
echo "Installation log: $LOG_FILE"

# a connection NetworkManager leaves alone (Debian's netinst writes the wired
# one into /etc/network/interfaces): a DHCP one is offered over, a static one
# gets the fix (butterscripts' check_network_manager)
run_script "system/check_network_manager.sh" || true
