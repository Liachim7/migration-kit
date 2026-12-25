#!/usr/bin/env bash
# Ставит ТОЛЬКО визуальную часть: тема, шрифты, иконки, курсор, обои, конфиги оболочки.
# Остальное (приложения, службы, аккаунты) пользователь настраивает сам.
set -euo pipefail
cd "$(dirname "$0")"

if [ "$(id -un)" != "liachim" ]; then
    echo "ВНИМАНИЕ: конфиги содержат пути /home/liachim, а вы '$USER'."
    echo "Замените пути перед продолжением:"
    echo "  grep -rl /home/liachim files/.config | xargs sed -i \"s|/home/liachim|$HOME|g\""
    read -rp 'Продолжить? [y/N] ' ans
    [ "$ans" = "y" ] || exit 1
fi

echo '== 1/3 пакеты визуального стека =='
sudo pacman -S --needed --noconfirm - < lists/packages-visual.txt

echo '== 2/3 конфиги и ресурсы =='
cp -a files/.config/. "$HOME/.config/"
mkdir -p "$HOME/.local/share/icons" "$HOME/.local/share/backgrounds" \
         "$HOME/.local/share/fonts" "$HOME/.local/bin"
cp -a files/.local/share/icons/. "$HOME/.local/share/icons/"
cp -a files/.local/share/fonts/. "$HOME/.local/share/fonts/"
cp -a files/.local/share/backgrounds/. "$HOME/.local/share/backgrounds/"
[ -d files/.local/share/craft-rice ] && cp -a files/.local/share/craft-rice "$HOME/.local/share/"
[ -d files/craft-rice ] && cp -a files/craft-rice "$HOME/craft-rice"
[ -d files/.local/bin ] && cp -a files/.local/bin/. "$HOME/.local/bin/"
ln -sfn "$HOME/.local/share/craft-rice/bin/craft-rice" "$HOME/.local/bin/craft-rice"

echo '== 3/3 кэши и курсор =='
fc-cache -f
gtk-update-icon-cache -f -t "$HOME/.local/share/icons/pixora"
gtk-update-icon-cache -f -t "$HOME/.local/share/icons/Pixel-Theme"
kbuildsycoca6 --noincremental 2>/dev/null || true
mkdir -p "$HOME/.icons" && ln -sfn "$HOME/.local/share/icons/JuxCursor" "$HOME/.icons/JuxCursor"
# управление UI (ydotool) и кастомные уведомления OpenCode
systemctl --user enable ydotool.service 2>/dev/null || true
printf 'YDOTOOL_SOCKET=/run/user/%s/.ydotool_socket\n' "$(id -u)" > "$HOME/.config/environment.d/20-ydotool.conf"

cat <<'EOF'

Готово. Осталось:
1. chsh -s /usr/bin/fish   (и перелогин)
2. Войти в систему через niri (сессия входа) и проверить биндинги:
   Super+V, Super+Space и остальные из ~/.config/niri/config.kdl
3. Обои и виджеты noctalia настраиваются при первом запуске.
EOF
