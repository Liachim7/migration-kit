#!/usr/bin/env bash
# Собирает ВИЗУАЛЬНЫЙ набор (v2, дек 2026): тема, шрифты, иконки, курсор, обои,
# конфиги оболочки, greetd/noctalia-greeter, Nemo/file-roller. Без KDE, без секретов.
# Запускать на исходной машине: ./collect.sh
set -euo pipefail

BASE="$(cd "$(dirname "$0")" && pwd)"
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

copy_root() {  # копия из-под root (greetd, стейт гритера)
    sudo cp -a "$1" "$FILES/root/$(basename "$1")" && echo "copy(root): $1"
}

# --- конфиги окружения ---
copy "$HOME/.config/niri"
copy "$HOME/.config/noctalia"
copy "$HOME/.config/fish"
copy "$HOME/.config/gtk-3.0"
copy "$HOME/.config/gtk-4.0"
copy "$HOME/.config/environment.d"
copy "$HOME/.config/kitty"
copy "$HOME/.config/mimeapps.list"
copy "$HOME/.config/opencode/cli.json"
copy "$HOME/.config/opencode/plugins"

# --- темы, шрифты, обои, иконки, курсор ---
copy "$HOME/.themes"
copy "$HOME/.local/share/icons/pixora"
copy "$HOME/.local/share/icons/Pixel-Theme"
copy "$HOME/.local/share/icons/JuxCursor"
copy "$HOME/.local/share/fonts"
copy "$HOME/.local/share/backgrounds/craft-rice"
copy "$HOME/.local/share/craft-rice"
copy "$HOME/craft-rice"

# --- скрипты/бин ---
for b in oniri craft-rice-oniri craft-rice-polkit; do
    copy "$HOME/.local/bin/$b"
done

# --- системное (root) ---
copy_root /etc/greetd/config.toml
mkdir -p "$FILES/root/var/lib/noctalia-greeter"
sudo cp -a /var/lib/noctalia-greeter/. "$FILES/root/var/lib/noctalia-greeter/" && echo "copy(root): /var/lib/noctalia-greeter"

# --- минимальный набор пакетов: визуал + сессия niri (без KDE) ---
cat > "$LISTS/packages-visual.txt" <<'PKGS'
niri
noctalia
greetd
noctalia-greeter
xwayland-satellite
fish
kitty
xdg-terminal-exec
starship
fastfetch
noto-fonts
noto-fonts-emoji
ttf-jetbrains-mono-nerd
qt6-base
qt6-svg
gtk3
gtk4
adw-gtk-theme
hicolor-icon-theme
adwaita-icon-theme
nemo
nemo-fileroller
nemo-terminal
nemo-python
file-roller
fprintd
lxqt-policykit
xdg-desktop-portal
xdg-desktop-portal-gtk
pipewire
pipewire-pulse
wireplumber
polkit
libnotify
wl-clipboard
grim
slurp
ydotool
zip
unzip
7zip
unrar
mpv
imv
zathura
zathura-pdf-mupdf
qalculate-gtk
PKGS

echo
echo "Готово: $BASE"
du -sh "$BASE"
