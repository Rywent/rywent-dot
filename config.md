# Rywent dotfiles — справочник

Это рабочая карта конфигурации окружения Rywent: где лежат файлы, что именно
они меняют и куда заглядывать при обычной кастомизации.

## Где находится репозиторий

Основной путь:

    ~/data/github/repositories/rywent-dot

Для коротких команд создана ссылка:

    ~/rywent-dot -> ~/data/github/repositories/rywent-dot

Репозиторий содержит конфигурацию, скрипты и пользовательские настройки. В
системе приложения читают активные файлы из ~/.config, а скрипты — из
~/.local/bin. Скрипт install.sh умеет связать их с репозиторием и перед этим
сохранить существующие файлы в резервную копию.

## Структура репозитория

    rywent-dot/
    ├── config.md                  # этот справочник
    ├── README.md                  # краткое описание и установка
    ├── install.sh                 # безопасная установка через symlink
    ├── setting.sh                 # пользовательские пути и общие параметры
    ├── general-menu.sh            # пункты общего меню
    ├── config/
    │   ├── hypr/                  # Hyprland и Hyprlock
    │   ├── rofi/                  # темы и конфигурация Rofi
    │   ├── swaync/                # уведомления и control center
    │   ├── waybar/                # профили Waybar и общие модули
    │   ├── kitty/                 # терминал
    │   ├── cava/                  # визуализатор
    │   ├── btop/                  # мониторинг системы
    │   ├── fish/                  # shell, aliases и abbreviations
    │   ├── starship.toml          # prompt Starship
    │   ├── hypridle.conf          # пользовательские idle-таймауты
    │   ├── kitty.conf             # дополнительные настройки Kitty
    │   └── dockbar_pin_apps       # закреплённые приложения Dockbar
    ├── bin/                       # скрипты ~/.local/bin
    └── wm/
        ├── hyprland-custom.lua   # главная точка пользовательских изменений Hyprland
        ├── niri-custom.kdl        # пользовательский Niri
        └── mango-custom.conf      # пользовательский Mango

Не нужно добавлять в git ~/.local/state, browser profiles, cookies, пароли и
базы приложений. Это состояние компьютера, а не dotfiles.

## Hyprland

Основной загрузчик — config/hypr/hyprland.lua. Он подключает стандартные
части из config/hypr/config/, а пользовательский слой — из:

    ~/rywent-dot/wm/hyprland-custom.lua

Для своих правил лучше добавлять код именно в wm/hyprland-custom.lua. Так
пользовательские изменения не смешиваются с базовой конфигурацией.

Главные файлы:

| Файл | Назначение |
|---|---|
| config/hypr/config/config.lua | мониторы, gaps, borders, rounding, opacity и blur |
| config/hypr/config/layout.lua | раскладка окон |
| config/hypr/config/animation.lua | анимации |
| config/hypr/config/rule.lua | window/layer rules для Rofi, Waybar, SwayNC и приложений |
| config/hypr/config/keybinding.lua | стандартные бинды |
| config/hypr/config/environment.lua | Wayland, GTK, Qt, Firefox, Fcitx и Java environment |
| config/hypr/config/autostart.lua | запуск SwayNC, Waybar, hypridle, applet-ов и wallpaper daemon |
| config/hypr/hypridle.conf | базовый idle-конфиг, подключает ~/rywent-dot/config/hypridle.conf |
| config/hypr/hyprlock.conf | основной экран блокировки |
| config/hypr/hyprlock_tiny.conf | компактный вариант lockscreen |
| wm/hyprland-custom.lua | пользовательские overrides и собственные правила |

После изменения Hyprland:

    hyprctl reload
    hyprland --verify-config

## Язык клавиатуры

Раскладки находятся в config/hypr/config/config.lua:

    kb_layout  = "us,ru"
    kb_options = "grp:alt_shift_toggle"

Например, для английского и русского с переключением Super+Space:

    kb_layout  = "us,ru"
    kb_options = "grp:win_space_toggle"

После изменения выполни hyprctl reload. В Waybar текущий язык показывает
модуль hyprland/language; клик по нему переключает раскладку.

## Клавиатурные бинды

Стандартные бинды находятся в config/hypr/config/keybinding.lua. Сейчас
главная модифицирующая клавиша — SUPER:

| Комбинация | Действие |
|---|---|
| Super+Enter | Kitty |
| Super+Q | закрыть окно |
| Super+E | Thunar |
| Super+D | Rofi launcher |
| Super+R | Rywent Control Center |
| Super+N | SwayNC control center |
| Super+K | lock screen |
| Super+V | clipboard menu |
| Super+Tab | общее меню |
| Super+Y | выбор wallpaper |
| Super+Shift+Y | выбор video wallpaper |
| Super+T | Cava manager |
| Super+S | Flameshot screenshot |
| Super+Shift+W | следующий профиль Waybar |
| Super+W | показать/скрыть Dockbar |
| Super+1..0 | workspace 1..10 |
| Super+Shift+1..0 | переместить окно на workspace |
| Super+стрелки | перемещение фокуса |
| Super+Space | floating для окна |
| Super+Shift+Space | fullscreen |

Для изменения существующего бинда можно править keybinding.lua. Для
добавления личного бинда лучше использовать wm/hyprland-custom.lua:

    hl.bind("SUPER + F", hl.dsp.exec_cmd("firefox"))

Чтобы переопределить стандартный бинд, сначала отключи его:

    hl.unbind("SUPER + D")
    hl.bind("SUPER + D", hl.dsp.exec_cmd("rofi -show drun"))

Super+R открывает Rywent Control Center с разделами General, Theme и Settings.
В Settings можно переключить hardware profile, синхронизировать время,
настроить Dockbar, открыть папку конфигурации и системные приложения.

## Rofi

Файлы находятся в config/rofi/:

- config.rasi — режимы, иконки, терминал и активная тема;
- vertical.rasi — текущая вертикальная тема;
- horizontal.rasi — горизонтальная тема;
- less-rounded.rasi — тема с меньшим rounding.

Размер главного окна меняется в блоке window выбранной темы. Текущий
компактный вариант — 40% × 60%. Blur отключён отдельным layer rule в
config/hypr/config/rule.lua; не нужно включать его обратно, если нужен
чёткий launcher.

Accent color и шрифт подставляются в сгенерированный файл:

    ~/.local/state/rywent_theme/rofi-style.rasi

Его не стоит редактировать вручную: он создаётся bin/gen_style.sh.

## Waybar

Профили Waybar находятся в config/waybar/:

    top/ neon/ island/ coredge/ full/ minimal/ left/

В каждом профиле есть config и style.css. Общие модули лежат в:

    config/waybar/module/

Текущий профиль хранится в:

    ~/.local/state/rywent_theme/waybar_current_mode

Переключение и перезапуск:

    ~/.local/bin/waybar_manager.sh --select
    ~/.local/bin/waybar_manager.sh --cycle
    ~/.local/bin/waybar_manager.sh --reload

Чтобы создать свой профиль, скопируй существующую папку, например top, в
config/waybar/my-profile/, измени config и style.css, затем добавь имя
в WAYBAR_MODE_USER в setting.sh.

## Уведомления SwayNC

- config/swaync/config.json — размеры, позиция, widgets, quick toggles и команды;
- config/swaync/style.css — внешний вид уведомлений и control center;
- Super+N — swaync-client -t -sw.

Перезагрузка после изменений:

    swaync-client --reload-config --reload-css

Control center использует overlay layer и верхний отступ 0, поэтому он
перекрывает Waybar.

## Hardware profiles

Профили находятся в profiles/:

- profiles/laptop/ — батарея, touchpad, power management и laptop-specific rules;
- profiles/desktop/ — профиль для стационарного компьютера без предположений о батарее.

Текущий профиль хранится в ~/.local/state/rywent_theme/profile и меняется из
Rywent Control Center или командой:

    ~/.local/bin/rywent-profile.sh --select

Общие настройки остаются в config/, а аппаратные overrides добавляются только
в соответствующий профиль.

## Package groups

Списки пакетов Arch Linux разделены по назначению:

    packages/arch/base.txt
    packages/arch/laptop.txt
    packages/arch/desktop.txt
    packages/arch/media.txt
    packages/arch/optional.txt

Установщик пакетов ничего не запускает автоматически вместе с dotfiles:

    ./apps/install-arch.sh base laptop media
    ./apps/install-arch.sh all

Перед запуском проверь список. Скрипт использует только pacman; AUR-пакеты
будут добавлены отдельным, осознанным шагом.

## System time

Время Waybar берётся из системных часов. Для включения синхронизации NTP:

    sudo timedatectl set-ntp true
    timedatectl status

То же действие доступно в Settings через Sync System Time.

## Обои, accent и темы

Общие пути и параметры — в setting.sh:

    WALL_DIR="$HOME/Pictures/Wallpapers"
    WALL_MPV_DIR="$HOME/Videos/Wallpapers"
    ACCENT_COLOR_BASED_ON_WALLPAPER=true
    ACCENT_COLOR_MODE="vivid"

Основные команды:

| Скрипт | Назначение |
|---|---|
| bin/wallpaper_select.sh | выбрать статичную картинку |
| bin/wallpaper_video_select.sh | выбрать video wallpaper |
| bin/wallpaper_set.sh | применить wallpaper напрямую |
| bin/random_wallpaper.sh | автоматическая смена обоев |
| bin/change_theme.sh | изменить font, размер и accent |
| bin/gen_style.sh | сгенерировать стили для всех приложений |
| bin/apply_style.sh | применить и перезагрузить стили |

Генерируемые файлы находятся в ~/.local/state/rywent_theme/ и не должны
попадать в git.

## Kitty, Fish и shell

Kitty:

- основной файл — config/kitty/kitty.conf;
- дополнительные параметры — config/kitty.conf;
- шрифт и accent подключаются из ~/.local/state/rywent_theme/kitty-style.conf.

Fish:

- config/fish/config.fish — PATH, environment variables, aliases и abbreviations;
- приветствие Fish отключено через пустой fish_greeting;
- config/starship.toml — внешний вид prompt Starship.

После изменения Fish достаточно открыть новый терминал или выполнить:

    source ~/.config/fish/config.fish

## Скрипты bin/

Скрипты из bin/ устанавливаются в ~/.local/bin. Самые часто используемые:

- rywent-menu.sh — меню общего управления;
- rywent-menu-theme.sh — темы, обои, Waybar и Dockbar;
- rywent-menu-settings.sh — системные настройки;
- clipboard_menu.sh — clipboard history;
- record.sh и screenshot.sh — запись и скриншоты;
- lock.sh и exit.sh — блокировка и выход;
- dockbar_manager.sh — Dockbar;
- desktop_icons_manager.sh — desktop icons;
- cava_manager.sh — Cava layer.

Если скрипт вызывает отсутствующее приложение, сначала проверь зависимость:

    command -v имя-команды

## Установка и резервная копия

Из корня репозитория:

    cd ~/rywent-dot
    ./install.sh

Если репозиторий был клонирован в другое место, запускай install.sh из этого
клона. Он сам создаст или обновит ссылку ~/rywent-dot на фактическую папку
репозитория. Для обновления из GitHub:

    ./install.sh --update

Установщик связывает конфиги с ~/.config и скрипты с ~/.local/bin. Перед
заменой существующего файла он делает резервную копию в:

    ~/.local/state/rywent-dot/backups/<timestamp>/

После установки:

    hyprctl reload
    ~/.local/bin/waybar_manager.sh --reload
    swaync-client --reload-config --reload-css

## Как сохранять изменения

Перед экспериментами:

    cd ~/rywent-dot
    git status

После удачной настройки:

    git add -A
    git commit -m "Describe the change"

Если что-то сломалось, сначала посмотри:

    git diff
    hyprland --verify-config

Никогда не добавляй в репозиторий cookies, SSH keys, tokens, browser profiles
или содержимое ~/.local/state.

