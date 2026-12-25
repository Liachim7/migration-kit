#!/usr/bin/env bash
# Собирает ВИЗУАЛЬНЫЙ набор: тема, шрифты, иконки, курсор, обои, конфиги оболочки.
# Запускать на исходной машине: ./collect.sh
set -euo pipefail

BASE="$HOME/sysdossier/migration"
FILES="$BASE/files"
LISTS="$BASE/lists"

rm -rf "$FILES" "$LISTS"
mkdir -p "$FILES" "$LISTS"

copy() {
    local src="$1"
    [ -e "$src" ] || { echo "skip (нет): $src"; return 0; }
    local rel="${src#"$HOME"/}"
    mkdir -p "$FILES/$(dirname "$rel")"
    cp -a "$src" "$FILES/$rel"
    echo "copy: $rel"
}

# --- визуальные конфиги ---
copy "$HOME/.config/niri"
copy "$HOME/.config/noctalia"
copy "$HOME/.config/fish"
copy "$HOME/.config/gtk-3.0"
copy "$HOME/.config/gtk-4.0"
copy "$HOME/.config/environment.d"
copy "$HOME/.config/kdeglobals"
copy "$HOME/.config/katerc"
copy "$HOME/.config/dolphinrc"
copy "$HOME/.config/kcminputrc"
copy "$HOME/.config/kglobalshortcutsrc"
copy "$HOME/.config/opencode/cli.json"
copy "$HOME/.config/opencode/plugins"

# --- темы, шрифты, обои, инструменты ---
copy "$HOME/.local/share/icons/pixora"
copy "$HOME/.local/share/icons/Pixel-Theme"
copy "$HOME/.local/share/icons/JuxCursor"
copy "$HOME/.local/share/fonts"
copy "$HOME/.local/share/backgrounds/craft-rice"
copy "$HOME/.local/share/craft-rice"
copy "$HOME/.local/bin/oniri"
copy "$HOME/.local/bin/craft-rice-oniri"
copy "$HOME/.local/bin/craft-rice-polkit"
copy "$HOME/craft-rice"

# --- минимальный набор пакетов для визуала и рабочей сессии niri ---
cat > "$LISTS/packages-visual.txt" <<'PKGS'
niri
noctalia
xwayland-satellite
fish
alacritty
kitty
starship
fastfetch
noto-fonts
noto-fonts-emoji
ttf-jetbrains-mono-nerd
breeze
breeze-icons
breeze-gtk
qt6-base
qt6-svg
qqc2-breeze-style
plasma-integration
kde-gtk-config
gtk3
gtk4
hicolor-icon-theme
adwaita-icon-theme
fontconfig
wl-clipboard
grim
slurp
xdg-desktop-portal
xdg-desktop-portal-gtk
xdg-desktop-portal-wlr
pipewire
pipewire-pulse
wireplumber
polkit-kde-agent
libnotify
wtype
ydotool
PKGS

echo
echo "Готово: $BASE"
du -sh "$BASE"
