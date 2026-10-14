#!/usr/bin/env bash

# JustAGuy Linux - BSPWM Setup
# https://justaguy.dev/drew/bspwm-setup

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

# Banner
clear
echo -e "${CYAN}"
echo " +-+-+-+-+-+-+-+-+-+-+-+-+-+ "
echo " |j|u|s|t|a|g|u|y|l|i|n|u|x| "
echo " +-+-+-+-+-+-+-+-+-+-+-+-+-+ "
echo " |b|s|p|w|m| |s|e|t|u|p|    | "
echo " +-+-+-+-+-+-+-+-+-+-+-+-+-+ "
echo -e "${NC}\n"

read -p "Install BSPWM? (y/n) " -n 1 -r
echo
[[ ! $REPLY =~ ^[Yy]$ ]] && exit 1

PACKAGES=(
    # core
    xorg xorg-dev xbacklight xbindkeys xvkbd xinput
    build-essential bspwm sxhkd xdotool dbus-x11
    libnotify-bin libnotify-dev

    # ui
    picom rofi polybar dunst feh
    nwg-look xsettingsd network-manager-gnome lxpolkit

    # file manager
    thunar thunar-archive-plugin thunar-volman
    gvfs-backends gvfs-fuse dialog mtools smbclient cifs-utils fd-find unzip

    # audio (pulseaudio-utils: pactl/paplay for the bar's mic pill + chime)
    pavucontrol pulsemixer pamixer pipewire-audio pulseaudio-utils

    # utilities (redshift: night light · brightnessctl: panel slider on
    # laptops · sound-theme-freedesktop: pomodoro alarm sound)
    avahi-daemon acpi acpid xfce4-power-manager power-profiles-daemon
    flameshot qimgv xdg-user-dirs-gtk gsimplecal
    redshift brightnessctl sound-theme-freedesktop

    # terminal tools
    suckless-tools eza firefox-esr

    # fonts
    fonts-recommended fonts-font-awesome fonts-terminus


    # gtk + icon themes (butterrepo: prebuilt vinceliuice selections, see deb-builders)

    orchis-gtk-theme-butter colloid-icon-theme-butter

    # build deps
    cmake meson ninja-build curl pkg-config wget
)

# quickshell: skip the package when qs is already on PATH (e.g. built from
# source) — the deb pins exact qt6 private ABIs and refuses to coexist with
# a different Qt stack.
if command -v qs >/dev/null 2>&1; then
    msg "quickshell already installed ($(qs --version 2>/dev/null | awk '{print $2; exit}')) - skipping package"
else
    PACKAGES+=(quickshell)
fi

# bluetooth stack only where hardware exists (kernel exposes the adapter
# in sysfs without bluez): the network app's bluetooth section appears on
# its own once bluetoothctl works; libspa carries the audio routing.
# Added a dongle later? apt install bluez libspa-0.2-bluetooth
if [ -d /sys/class/bluetooth ] && [ -n "$(ls -A /sys/class/bluetooth 2>/dev/null)" ]; then
    PACKAGES+=(bluez libspa-0.2-bluetooth)
fi

if [ "$ONLY_CONFIG" = false ]; then
    msg "Updating system..."
    sudo apt-get update && sudo apt-get upgrade -y

    # Add butterrepo (provides picom, rofi, quickshell and other packages)
    msg "Checking butterrepo..."
    run_script "setup/add_butterrepo.sh"

    msg "Installing packages..."
    sudo apt-get install -y "${PACKAGES[@]}" || die "Package installation failed"

    # Enable services
    sudo systemctl enable avahi-daemon acpid

    # Daily apt list refresh (download only, never installs) so the bar's
    # pending-updates pill can discover upgrades on its own. Guarded:
    # don't clobber existing periodic config (e.g. unattended-upgrades).
    if [ ! -f /etc/apt/apt.conf.d/02periodic ]; then
        echo 'APT::Periodic::Update-Package-Lists "1";' \
            | sudo tee /etc/apt/apt.conf.d/02periodic >/dev/null
        msg "Enabled daily apt list refresh (02periodic)"
    fi
else
    msg "Skipping package installation (--only-config mode)"
fi

# Handle existing config
if [ -d "$CONFIG_DIR" ]; then
    read -p "Found existing bspwm config. Backup? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        mv "$CONFIG_DIR" "$CONFIG_DIR.bak.$(date +%s)"
        msg "Backed up existing config"
    else
        read -p "Overwrite without backup? (y/n) " -n 1 -r
        echo
        [[ $REPLY =~ ^[Yy]$ ]] || die "Installation cancelled"
        rm -rf "$CONFIG_DIR"
    fi
fi

# Copy configs
msg "Setting up configuration..."
mkdir -p "$CONFIG_DIR"
cp -r "$SCRIPT_DIR"/bspwm/* "$CONFIG_DIR"/ || die "Failed to copy configs"

# Make scripts executable
chmod +x "$CONFIG_DIR"/bspwmrc
find "$CONFIG_DIR"/scripts -type f -exec chmod +x {} \; 2>/dev/null || true

# Notification daemon: D-Bus can auto-spawn dunst with no -config; the
# default path must resolve to this setup's themed dunstrc.
mkdir -p ~/.config/dunst
ln -sfn "$CONFIG_DIR/dunst/dunstrc" ~/.config/dunst/dunstrc

# Setup directories
xdg-user-dirs-update
# thunar handles folders: the bar's wallpaper picker opens one via xdg-open,
# and with no default set it falls to whichever .desktop sorts first
command -v xdg-mime >/dev/null && xdg-mime default thunar.desktop inode/directory
mkdir -p ~/Screenshots

# Drop quickstart cheatsheet in $HOME (user can delete once read)
if [ -f "$SCRIPT_DIR/QUICKSTART.md" ]; then
    cp "$SCRIPT_DIR/QUICKSTART.md" "$HOME/QUICKSTART-bspwm.md"
fi

# Thunar "Open Terminal Here" goes through exo's TerminalEmulator helper.
# Register kitty as that helper so it doesn't fall back to a chooser dialog.
mkdir -p ~/.config/xfce4 ~/.local/share/xfce4/helpers
cat > ~/.local/share/xfce4/helpers/kitty.desktop <<EOF
[Desktop Entry]
NoDisplay=true
Version=1.0
Encoding=UTF-8
Type=X-XFCE-Helper
X-XFCE-Category=TerminalEmulator
X-XFCE-Commands=kitty
X-XFCE-CommandsWithParameter=kitty -e %s
Icon=kitty
Name=kitty
EOF
if grep -q '^TerminalEmulator=' ~/.config/xfce4/helpers.rc 2>/dev/null; then
    sed -i 's/^TerminalEmulator=.*/TerminalEmulator=kitty/' ~/.config/xfce4/helpers.rc
else
    echo 'TerminalEmulator=kitty' >> ~/.config/xfce4/helpers.rc
fi

# Thunar custom action (right-click menu) — only seeded if the user has none,
# so existing custom actions are never clobbered.
if [ ! -f ~/.config/Thunar/uca.xml ]; then
    mkdir -p ~/.config/Thunar
    cat > ~/.config/Thunar/uca.xml <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<actions>
<action>
	<icon>utilities-terminal</icon>
	<name>Open Terminal Here</name>
	<submenu></submenu>
	<unique-id>$(date +%s%N)-1</unique-id>
	<command>kitty --directory %f</command>
	<description>Open kitty in this folder</description>
	<range></range>
	<patterns>*</patterns>
	<startup-notify/>
	<directories/>
</action>
</actions>
EOF
fi

# Install essential components
if [ "$ONLY_CONFIG" = false ]; then
    cd "$TEMP_DIR"

    msg "Installing kitty..."
    run_script "kitty/install_kitty.sh" --no-config || warn "Kitty installation failed - you can install it manually later"

    msg "Building and installing tabbed..."
    cd "$CONFIG_DIR/tabbed" || die "Cannot find tabbed directory"
    make && sudo make install || die "Failed to build tabbed"
    cd "$TEMP_DIR"

    msg "Building bspwm-tabs (C tab manager)..."
    cd "$CONFIG_DIR/bspwm-tabs" || die "Cannot find bspwm-tabs directory"
    make || die "Failed to build bspwm-tabs"
    cd "$TEMP_DIR"

    msg "Installing fonts..."
    run_script "theming/install_nerdfonts.sh" || warn "Font installation failed - you can install fonts manually later"

    msg "Installing themes..."
    run_script "theming/install_wallpaper_theme.sh" || warn "Theme installation failed - you can install themes manually later"

    # GTK recolor template — scripts/wallpaper-theme recolors this exact
    # variant (hex substitution), so it must exist unmodified in ~/.themes.
    # All other theming (bar, kitty, rofi, dunst, borders) is generated.
    msg "Installing GTK recolor template (Orchis-Dark-Nord)..."
    mkdir -p ~/.themes
    if [ -d "$SCRIPT_DIR/themes/Orchis-Dark-Nord" ]; then
        cp -r "$SCRIPT_DIR/themes/Orchis-Dark-Nord" ~/.themes/
    fi

    msg "Downloading wallpaper directory..."
    if [ ! -d "$CONFIG_DIR/wallpaper" ]; then
        git clone --depth 1 --progress https://github.com/drewgrif/wallpapers.git "$CONFIG_DIR/wallpaper" || die "Failed to clone wallpapers"
        rm -rf "$CONFIG_DIR/wallpaper/.git"
    else
        msg "Wallpaper directory already exists, skipping..."
    fi

    msg "Installing display manager..."
    run_script "system/install_lightdm.sh"

    # Optional tools
    read -p "Install optional tools (browsers, editors, etc)? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        run_script "setup/optional_tools.sh" || msg "Optional tools exited (this is normal if cancelled by user)"
    fi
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

# Done
echo -e "\n${GREEN}Installation complete!${NC}"
echo "1. Log out and select 'bspwm' from your display manager"
echo "2. Press Super + / for keybindings"
echo "3. See ~/QUICKSTART-bspwm.md for a quick reference"
