# Rywent dotfiles — справочник

Это рабочая карта конфигурации окружения Rywent: где лежат файлы, что именно
они меняют и куда заглядывать при обычной кастомизации.

## Как читать пути

`<user_name>` обозначает имя пользователя Linux. В примерах `~` означает
`/home/<user_name>` при стандартном расположении домашней папки.

`~/rywent-dot` - ссылка на папку, куда клонирован репозиторий. Файлы в
`~/rywent-dot/config/` - общие настройки проекта.

Для личных настроек используйте `/home/<user_name>/.config/rywent/`.
В этом пути `rywent` - буквальное имя папки приложения. Активные файлы
Waybar, Hyprland и других приложений в `~/.config/` могут быть ссылками
на репозиторий. Проверить путь можно командой
`readlink -f ~/.config/waybar/config`.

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
    │   ├── swaync/                # defaults уведомлений и control center
    │   ├── waybar/                # профили Waybar и общие модули
    │   ├── kitty/                 # терминал
    │   ├── cava/                  # визуализатор
    │   ├── btop/                  # мониторинг системы
    │   ├── fish/                  # shell, aliases и abbreviations
    │   ├── starship.toml          # prompt Starship
    │   ├── rywent/                 # шаблоны пользовательских настроек
    │   ├── hypridle.conf          # пользовательские idle-таймауты
    │   ├── kitty.conf             # дополнительные настройки Kitty
    │   └── dockbar_pin_apps       # закреплённые приложения Dockbar
    ├── bin/                       # скрипты ~/.local/bin
    ├── systemd/user/              # user-service overrides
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
| config/hypr/config/autostart.lua | запуск Waybar, hypridle, applet-ов и wallpaper daemon |
| systemd/user/swaync.service.d/override.conf | запуск SwayNC с локальным Rywent-конфигом |
| config/hypr/hypridle.conf | базовый idle-конфиг, подключает ~/rywent-dot/config/hypridle.conf |
| config/rywent/settings.conf.example | шаблон персональных таймаутов и power-настроек |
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
| Shift+Tab | выбор обоев |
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

Внутри Settings появился раздел Power & Idle. Он позволяет менять задержки
затемнения экрана, блокировки, выключения дисплея и автоматического suspend.
Автоматический suspend переключается отдельно и может быть полностью отключён.

Персональные значения хранятся вне git:

    ~/.config/rywent/settings.conf

Например:

    RYWENT_IDLE_DIM_TIMEOUT=300
    RYWENT_IDLE_LOCK_TIMEOUT=600
    RYWENT_IDLE_DPMS_TIMEOUT=900
    RYWENT_SUSPEND_ENABLED=0
    RYWENT_SUSPEND_TIMEOUT=1800

После изменения через меню автоматически пересобирается файл
`~/.local/state/rywent-dot/hypridle.conf`, а `hypridle` перезапускается.
Сгенерированный файл редактировать вручную не нужно.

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

- config/swaync/config.json — defaults для размеров, widgets и команд;
- config/swaync/style.css — default-внешний вид уведомлений и control center;
- ~/.config/rywent/swaync/config.json — активный локальный конфиг пользователя;
- ~/.config/rywent/swaync/style.css — активный локальный стиль пользователя;
- Super+N — swaync-client -t -sw.

SwayNC запускается через user-systemd override и `bin/rywent-swaync.sh` с
локальными файлами из `~/.config/rywent/swaync`, поэтому обновление репозитория
не перезаписывает изменённый пользователем layout или стиль. Старый
`~/.config/swaync` больше не используется.

В Control Center сверху показываются `Today's <день недели>`, дата и время до
секунды. Затем идут календарь и задачи. Клик по дню выбирает дату, кнопка
`Add task` создаёт задачу, а клик по задаче переключает её выполнение.
Задачи хранятся в `~/.local/state/rywent-dot/tasks.json` и не попадают в git.

Внизу находится `Check for updates`: он проверяет `origin` и сообщает, есть
ли новые коммиты. Само обновление выполняется вручную через:

    ./install.sh --update

Перезагрузка после изменений:

    ~/.local/bin/rywent-swaync.sh --reload

Control center использует overlay layer и верхний отступ 0, поэтому он
перекрывает Waybar.

## Hardware profiles

Профили находятся в profiles/:

- `profiles/laptop/` показывает батарею, яркость, доступные режимы питания
  и настройки автозатемнения.
- `profiles/desktop/` показывает занятое место на системном разделе вместо
  батареи в Waybar. Пункты яркости и режимов питания скрываются. В `Super+N`
  кнопку `Auto dim` заменяет `System monitor`.

Текущий профиль хранится в `~/.local/state/rywent_theme/profile` и меняется
через `Super+R → Settings → Hardware Profile` или командой:

    ~/.local/bin/rywent-profile.sh --select

Переключение сохраняет пользовательскую разметку и таймауты. Автоматический
сон и отключение экрана доступны в обоих профилях.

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
- rywent-menu-power.sh — таймауты простоя и автоматический suspend;
- rywent-settings.sh — хранение, проверка и применение пользовательских значений;
- rywent-swaync.sh — запуск SwayNC с локальным пользовательским конфигом;
- rywent-dashboard.sh — календарь, задачи и динамическая часть Control Center;
- rywent-tasks.sh — локальное хранилище задач;
- rywent-update-check.sh — проверка обновлений GitHub;
- rywent-player-select.sh — выбор отображаемого MPRIS-плеера;
- clipboard_menu.sh — clipboard history;
- record.sh и screenshot.sh — запись и скриншоты;
- lock.sh и exit.sh — блокировка и выход;
- dockbar_manager.sh — Dockbar;
- desktop_icons_manager.sh — desktop icons;
- cava_manager.sh — Cava layer.

Если скрипт вызывает отсутствующее приложение, сначала проверь зависимость:

    command -v имя-команды

## Установка и резервная копия

Запускай `./install.sh` от своего обычного пользователя. Установщик берёт
домашнюю папку из `$HOME`. `rywent` в пути `~/.config/rywent/` — имя папки проекта.

Из корня репозитория:

    cd ~/rywent-dot
    ./install.sh

**Сохрани клон после установки.** Конфиги и скрипты ссылаются на файлы в нём.
Если перенесёшь клон, запусти `./install.sh` из нового места, чтобы обновить
ссылки, включая `~/rywent-dot`. Для обновления из GitHub:

    ./install.sh --update

Установщик связывает repository-managed конфиги с ~/.config и скрипты с
~/.local/bin. Конфиг и стиль SwayNC копируются в ~/.config/rywent/swaync и
создаются только один раз. Перед заменой управляемого файла установщик делает
резервную копию в:

    ~/.local/state/rywent-dot/backups/<timestamp>/

После установки:

    hyprctl reload
    ~/.local/bin/waybar_manager.sh --reload
    ~/.local/bin/rywent-swaync.sh --reload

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

