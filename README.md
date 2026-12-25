# Migration kit (visual-only)

Переносит **визуальную часть** окружения: тема, шрифты, иконки, курсор, обои,
конфиги niri/noctalia/fish/kitty, greetd + noctalia-greeter, биндинги.
Без приложений, служб, аккаунтов и секретов.
Актуально на дек 2026 (система v2.65, KDE удалена).

## Режимы install.sh

```bash
./install.sh            # полная установка: пакеты + конфиги (свежая система)
./install.sh upgrade    # обновление уже настроенной системы:
                        #   - бэкап старых конфигов в ~/migration-backup-<дата>/
                        #   - наложение новых конфигов/тем/иконок/шрифтов
                        #   - пакеты НЕ переустанавливаются (только недостающие, с подтверждением)
                        #   - /etc/greetd и /var/lib/noctalia-greeter не трогаются — см. ниже
```

## Состав

| Путь | Что это |
| --- | --- |
| `files/craft-rice` | исходник проекта rice-настройки; при upgrade приоритетнее уже установленная копия ниже — её перезаписывает `install.sh` |
| `files/.local/share/craft-rice` | установленная копия (bin/lib) — именно она линкуется в `~/.local/bin/craft-rice` |
| `files/.config/...` | конфиги: niri, noctalia, fish, kitty, GTK3/4, environment.d, mimeapps, OpenCode (cli.json + плагины) |
| `files/.themes` | GTK3-тема `adw-gtk3-dark-flat` (все углы 0) |
| `files/.local/share/icons/...` | `pixora` (actions пиксельные), `Pixel-Theme`, `JuxCursor` |
| `files/.local/share/fonts` | шрифты (Monocraft и др.) |
| `files/.local/share/backgrounds/craft-rice` | пиксельные обои |
| `files/root/etc/greetd/` | конфиг greetd (`config.toml`, сессия niri через noctalia-greeter) |
| `files/root/var/lib/noctalia-greeter/` | стейт гритера: `greeter.toml`, `sync.toml`, обои |
| `lists/packages-visual.txt` | минимальный набор пакетов (без KDE: lxqt-policykit вместо polkit-kde-agent, nemo вместо nautilus/dolphin) |
| `install.sh` | установщик (install / upgrade) |
| `collect.sh` | пересобрать набор на исходной машине |

## Установка с нуля (свежий CachyOS/Arch, Wayland)

```bash
git clone https://github.com/Liachim7/migration-kit.git ~/migration
cd ~/migration
./install.sh            # ставит и пакеты, и конфиги (включая greetd-стейт, см. ниже)
# если пропустил пакеты:
sudo pacman -S --needed --noconfirm - < lists/packages-visual.txt
sudo systemctl enable greetd.service
chsh -s /usr/bin/fish
# перелогин → сессия niri (гритер noctalia-greeter)
```

`install.sh` сам копирует `files/root/etc/greetd/` → `/etc/greetd/` и
`files/root/var/lib/noctalia-greeter/` → `/var/lib/noctalia-greeter/`
(с `chown greeter:greeter`), так что ручной sudo-копирование не нужен.

## Обновление на рабочей системе

```bash
cd ~/migration && git pull
./install.sh upgrade
```

Старые конфиги сохраняются в `~/migration-backup-<дата>/` (структура как в $HOME,
файл `KIT_VERSION` внутри). Откат — вручную, `cp -a` обратно.

Что upgrade **не** делает (вручную при необходимости):

```bash
sudo cp -a files/root/etc/greetd/. /etc/greetd/                    # если менялся конфиг гритера
sudo cp -a files/root/var/lib/noctalia-greeter/. /var/lib/noctalia-greeter/
sudo chown -R greeter:greeter /var/lib/noctalia-greeter
sudo systemctl restart greetd.service
```

## Требования / примечания

- CachyOS/Arch x86_64, Wayland; пользователь `liachim`.
- Конфиги содержат `/home/liachim` — для другого имени `install.sh` сам заменит
  пути при копировании; для ручной замены:
  `grep -rl /home/liachim files/.config | xargs sed -i "s|/home/liachim|$HOME|g"`.
- GPU-драйверы ставятся отдельно (`lspci | grep -iE 'vga|3d'`).
- `fprintd` — отпечатки в `/var/lib/fprint` НЕ переносятся (биометрия), надо
  перерегистрировать: `fprintd-enroll`.

## Что НЕ переносится

Приложения и их данные, службы, аккаунты, секреты (`.ssh`, профили браузеров,
`~/.local/state/noctalia/plugins/data/**/keys.json` — API-ключи). Из OpenCode —
только `cli.json` и плагины уведомлений; провайдеры/MCP/сессии настраиваются отдельно.

## Проверка

```bash
niri --version && fish --version
gsettings get org.gnome.desktop.interface icon-theme   # 'pixora'
cat ~/.config/gtk-3.0/settings.ini | grep theme        # adw-gtk3-dark-flat
systemctl is-active greetd.service                     # активен, гритер noctalia-greeter
```
