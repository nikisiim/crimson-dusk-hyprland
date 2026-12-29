#!/bin/bash
# Installs these settings on Arch Linux. Run as your user, not root.
#   ./install.sh          packages (asks for your password) and settings
#   ./install.sh files    settings only
# Files that would be replaced are first kept in ~/dots-backup-<date>.
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
[ "$(id -u)" -ne 0 ] || { echo "Do not run as root."; exit 1; }
case ${1:-all} in all|files) ;; *) echo "Usage: ./install.sh [files]"; exit 1 ;; esac
backup="$HOME/dots-backup-$(date +%F_%H-%M-%S)"
echo "This replaces your Hyprland, terminal, fish and GTK settings."
echo "The files it replaces are kept in $backup"
read -rp "Continue? [y/N] " answer
[[ $answer = [yY] ]] || exit 0

if [ "${1:-all}" = all ]; then
    command -v pacman >/dev/null || { echo "This needs Arch Linux. For settings only: ./install.sh files"; exit 1; }
    sudo pacman -S --needed - < packages.txt
fi

while IFS= read -r -d '' f; do
    if [ -e "$HOME/$f" ] || [ -L "$HOME/$f" ]; then
        mkdir -p "$backup/$(dirname "$f")"
        cp -a "$HOME/$f" "$backup/$f"
    fi
    mkdir -p "$HOME/$(dirname "$f")"
    cp -a --remove-destination "home/$f" "$HOME/$f"
done < <(cd home && find . \( -type f -o -type l \) -print0)

sed -i "s|@HOME@|$HOME|" "$HOME/.config/qt6ct/qt6ct.conf"
# your keyboard layout instead of "us"
layout=$(localectl status 2>/dev/null | sed -n 's/^ *X11 Layout: *//p')
[[ $layout =~ ^[a-z,]+$ ]] && sed -i "s/kb_layout  = \"us\"/kb_layout  = \"$layout\"/" "$HOME/.config/hypr/hyprland.lua"

for s in "color-scheme prefer-dark" "gtk-theme adw-gtk3-dark" "icon-theme CrimsonDusk" "cursor-theme Bibata-CrimsonDusk"; do
    gsettings set org.gnome.desktop.interface $s || echo "Not set: $s"
done

echo
echo "Done. Log out and choose Hyprland. First keys: Super+Q terminal, Super+R apps, Super+M log out."
[ ! -d "$backup" ] || echo "Your old files: $backup"
for s in NetworkManager bluetooth power-profiles-daemon; do
    systemctl is-enabled -q $s 2>/dev/null || echo "The bar needs this service: sudo systemctl enable --now $s"
done
