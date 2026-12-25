#!/usr/bin/env bash
# Ставит визуальную часть окружения: тема, шрифты, иконки, курсор, обои, конфиги.
#
# Режимы:
#   ./install.sh            полная установка (пакеты + конфиги)
#   ./install.sh upgrade    обновление на уже настроенной системе:
#                           бэкап старых конфигов в ~/migration-backup-<дата>/
#                           и наложение новых; пакеты НЕ переустанавливаются
#                           (только недостающие), тег/версия kit в REPORT
set -euo pipefail
cd "$(dirname "$0")"
KIT_VERSION="2.65-visual"

MODE="install"
[ "${1:-}" = "upgrade" ] && MODE="upgrade"

if [ "$(id -un)" != "liachim" ] && [ "$MODE" = "install" ]; then
    echo "ВНИМАНИЕ: конфиги содержат пути /home/liachim, а вы '$USER'."
    echo "Замените пути перед продолжением:"
    echo "  grep -rl /home/liachim files/.config | xargs sed -i \"s|/home/liachim|$HOME|g\""
    read -rp 'Продолжить? [y/N] ' ans
    [ "$ans" = "y" ] || exit 1
fi

backup() {  # backup <путь> — копия в $BACKUP_DIR с сохранением структуры
    local src="$1"
    [ -e "$src" ] || return 0
    local rel="${src#"$HOME"/}"
    mkdir -p "$BACKUP_DIR/$(dirname "$rel")"
    cp -a "$src" "$BACKUP_DIR/$rel"
}

if [ "$MODE" = "upgrade" ]; then
    BACKUP_DIR="$HOME/migration-backup-$(date +%Y%m%d-%H%M%S)"
    mkdir -p "$BACKUP_DIR"
    echo "== upgrade: бэкап старых конфигов → $BACKUP_DIR"
    for p in .config/niri .config/noctalia .config/fish .config/gtk-3.0 \
             .config/gtk-4.0 .config/kitty .config/environment.d \
             .config/mimeapps.list .themes \
             .local/share/icons/pixora .local/share/icons/Pixel-Theme \
             .local/share/icons/JuxCursor; do
        backup "$HOME/$p"
    done
    echo "$KIT_VERSION" > "$BACKUP_DIR/KIT_VERSION"
fi

if [ "$MODE" = "install" ]; then
    echo '== 1/3 пакеты визуального стека =='
    sudo pacman -S --needed --noconfirm - < lists/packages-visual.txt
else
    echo '== upgrade: пакеты НЕ переустанавливаются (проверка недостающих) =='
    missing=()
    while read -r pkg; do
        [ -z "$pkg" ] && continue
        pacman -Qi "$pkg" >/dev/null 2>&1 || missing+=("$pkg")
    done < lists/packages-visual.txt
    if [ ${#missing[@]} -gt 0 ]; then
        echo "Отсутствуют: ${missing[*]}"
        read -rp 'Доустановить недостающие? [Y/n] ' ans
        if [ "${ans:-y}" != "n" ]; then
            sudo pacman -S --needed --noconfirm "${missing[@]}"
        fi
    else
        echo 'Все пакеты на месте.'
    fi
fi

echo '== 2/3 конфиги и ресурсы =='
# Замена путей /home/liachim → $HOME в конфигах (для другого имени пользователя)
if [ "$HOME" != "/home/liachim" ]; then
    grep -rl '/home/liachim' files/.config | xargs -r sed -i "s|/home/liachim|$HOME|g"
fi
cp -a files/.config/. "$HOME/.config/"
mkdir -p "$HOME/.local/share/icons" "$HOME/.local/share/backgrounds" \
         "$HOME/.local/share/fonts" "$HOME/.local/bin"
cp -a files/.local/share/icons/. "$HOME/.local/share/icons/"
cp -a files/.local/share/fonts/. "$HOME/.local/share/fonts/"
cp -a files/.local/share/backgrounds/. "$HOME/.local/share/backgrounds/"
[ -d files/.local/share/craft-rice ] && cp -a files/.local/share/craft-rice "$HOME/.local/share/"
[ -d files/craft-rice ] && cp -a files/craft-rice "$HOME/craft-rice"
[ -d files/.themes ] && cp -a files/.themes "$HOME/"
[ -d files/.local/bin ] && cp -a files/.local/bin/. "$HOME/.local/bin/"
ln -sfn "$HOME/.local/share/craft-rice/bin/craft-rice" "$HOME/.local/bin/craft-rice"

# системное: greetd/noctalia-greeter (только при полной установке; upgrade — вручную)
if [ -d files/root/etc/greetd ]; then
    echo '== greetd: конфиг гритера (root) =='
    sudo mkdir -p /etc/greetd
    sudo cp -a files/root/etc/greetd/. /etc/greetd/
    if [ -d files/root/var/lib/noctalia-greeter ]; then
        sudo mkdir -p /var/lib/noctalia-greeter
        sudo cp -a files/root/var/lib/noctalia-greeter/. /var/lib/noctalia-greeter/
        sudo chown -R greeter:greeter /var/lib/noctalia-greeter
    fi
    sudo systemctl enable greetd.service
fi

echo '== 3/3 кэши и курсор =='
fc-cache -f
gtk-update-icon-cache -f -t "$HOME/.local/share/icons/pixora"
gtk-update-icon-cache -f -t "$HOME/.local/share/icons/Pixel-Theme"
mkdir -p "$HOME/.icons" && ln -sfn "$HOME/.local/share/icons/JuxCursor" "$HOME/.icons/JuxCursor"

cat <<EOF

Готово (режим: $MODE, kit $KIT_VERSION).
[ "$MODE" = "upgrade" ] && echo "Бэкап старых конфигов: $BACKUP_DIR"
Осталось:
1. chsh -s /usr/bin/fish (если ещё не fish) и перелогин в сессию niri
2. Проверить биндинги: Super+V, Super+Space и остальные из ~/.config/niri/config.kdl
3. Обои/виджеты noctalia подтянутся из files/.config/noctalia/settings.toml
EOF
