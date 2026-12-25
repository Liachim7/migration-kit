# Migration kit: только визуал

Переносит **визуальную часть** окружения (тема, шрифты, иконки, курсор, обои,
конфиги оболочки и биндинги). Приложения, службы, аккаунты и секреты НЕ переносятся.

**Важно:** большая часть визуала уже есть в самом `craft-rice` (niri, noctalia, kitty,
fastfetch, starship, иконки, курсоры, шрифты, обои). Этот набор = `craft-rice` +
личные оверрайды поверх него + минимальный список пакетов.

## Состав

| Путь | Что это |
| --- | --- |
| `files/craft-rice` | проект rice-настройки (ставится его `install.sh`) |
| `files/.local/share/craft-rice` | установленная копия (bin/lib) |
| `files/.config/...` | личные конфиги: niri, noctalia, fish, GTK/KDE (цвета, шрифты, курсор, шорткаты), environment.d, OpenCode (cli.json + плагин уведомлений) |
| `files/.local/share/icons/...` | `pixora`, `Pixel-Theme`, `JuxCursor` |
| `files/.local/share/fonts` | пользовательские шрифты (Monocraft и др.) |
| `files/.local/share/backgrounds/craft-rice` | пиксельные обои |
| `lists/packages-visual.txt` | минимальный набор пакетов для визуала и сессии niri |
| `install.sh` | установщик |
| `collect.sh` | пересобрать набор на исходной машине |

## Требования

- Свежая установка **CachyOS/Arch** (x86_64), Wayland, `sudo`.
- Пользователь по умолчанию `liachim` (в конфигах пути `/home/liachim`).
  Если имя другое: `grep -rl /home/liachim files/.config | xargs sed -i "s|/home/liachim|$HOME|g"`
- GPU может отличаться: проверь `lspci | grep -iE 'vga|3d'` и поставь драйверы.

## Порядок

```bash
cd ~/migration
./install.sh            # пакеты + конфиги + кэши + курсор
chsh -s /usr/bin/fish
# перелогин в сессию niri
```

Если хочется чистую установку craft-rice, а потом оверрайды:
```bash
cd ~/craft-rice && ./install.sh     # ставит rice (с бэкапами)
cd ~/migration && ./install.sh      # накладывает личные настройки поверх
```

## Что НЕ переносится

Приложения и их данные, службы, аккаунты, секреты (`.ssh`, профили браузеров).
Из OpenCode переносятся только визуальные настройки (`cli.json` и плагин уведомлений);
провайдеры, MCP, сессии и история чатов — нет. Это пользователь настроит сам.

## Проверка

```bash
niri --version && fish --version
kreadconfig6 --file kdeglobals --group Icons --key Theme   # pixora
gsettings get org.gnome.desktop.interface icon-theme       # 'pixora'
```
