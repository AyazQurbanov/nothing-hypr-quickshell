# Master Prompt — Hyprland + Quickshell (Nothing OS) для Gemini 4 Neon (Extra High)

> **Как запускать:** открой эту папку (`Quickshell nothing`) в Antigravity, выбери модель **Gemini 4 Neon** с уровнем рассуждения **Extra High (`xhigh`)**, при желании начни с `/plan` (или просто вставь блок ниже как первое сообщение — workspace rules в `AGENTS.md` и 5 скиллов в `.agents/skills/` подхватятся автоматически!).

---

## 1. Основной промпт (Copy & Paste)

```markdown
Ты — главный архитектор Linux-десктопа, Wayland/Hyprland-инженер, QML/Quickshell-разработчик и product-дизайнер уровня Nothing Industrial Design.

### Цель
Спроектируй и создай **production-ready репозиторий dotfiles** для **EndeavourOS (Arch Linux, Wayland)** со связкой **Hyprland (0.55+/0.56+ Lua API `hyprland.lua`) + Quickshell (Qt6 / QML)** в аутентичном стиле **Nothing OS 3/4 (Nothing Phone)**.

### Контекст среды (КРИТИЧНО)
- Сейчас я нахожусь на **Windows 11 / PowerShell 5.1** — это **пристрелка (dry-run)** перед переездом на EndeavourOS.
- На хосте есть `git`, `gh` (авторизован как `AyazQurbanov`), `python` 3.13 и `node`, но **нет** `hyprctl`, `quickshell`, `qmllint`, `qml6`, `shellcheck`, `pwsh`.
- Поэтому **вся визуальная проверка на Windows** должна работать через интерактивный оффлайн-прототип `preview/index.html`, синхронизированный с единым источником дизайн-токенов `theme/tokens.json`.
- Рабочий язык интерфейса — **двуязычный RU/EN (`us,ru`)**.

### Обязательные правила и скиллы
Перед началом прочитай и строго следуй `AGENTS.md` и активируй все 5 workspace-скиллов в `.agents/skills/`:
1. `nothing-os-design` — дизайн-система Nothing OS 3/4, OLED-монохром, точечная матрица, Glyph-индикаторы, строгая дисциплина Nothing Red (`#D71921`), правила кириллицы (`Doto` НЕ поддерживает кириллицу — только латиница/цифры; `Inter` + `JetBrains Mono` для RU/EN).
2. `hyprland-endeavouros` — актуальный Lua API `hyprland.lua` (`hl.config`, `hl.bind`, `hl.dsp`, `hl.window_rule`, `hl.layer_rule`, `hl.monitor`, `hl.env`, `hl.on("hyprland.start", ...)`, `hl.gesture`, `hl.animation`), никакого legacy `windowrulev2`/`workspace_swipe`/`hyprland.conf`. Если не уверен в точном имени поля Hyprland 0.55+/0.56+ — проверь официальную документацию (`wiki.hypr.land` / `hypr.land`) вместо угадывания!
3. `quickshell-qml-architect` — `ShellRoot`, `Variants(Quickshell.screens)`, `PanelWindow`, `WlrLayershell`, нативные сервисы (`Pipewire` + `PwObjectTracker`, `Mpris`, `Notifications` одним инстансом, `SystemTray`, `UPower`), `IpcHandler`, `MockState.qml`, `DotMatrixText.qml` с авто-фоллбеком для кириллицы, null-safety и отсутствие binding loops. Если не уверен в API Quickshell (особенно `WlSessionLock`, `HyprlandFocusGrab`, `DesktopEntries`) — проверь `quickshell.org/docs`.
4. `windows-dryrun-and-validate` — генератор токенов `scripts/sync_tokens.py`, интерактивный `preview/index.html`, прогон `.agents/skills/windows-dryrun-and-validate/scripts/validate_dotfiles.py --strict`, безопасный `install.sh` с `--dry-run` и бэкапами.
5. `github-dotfiles-publish` — финализация, LF, `chmod +x` в git-индексе, проверка секретов, настройка `user.name`/`user.email`, публикация через `gh` под `AyazQurbanov` (ТОЛЬКО после моего подтверждения имени репозитория и `public`/`private`).

### Архитектура, которую нужно реализовать

1. **Единый источник истины для темы:**
   - `theme/tokens.json` (на базе `.agents/skills/nothing-os-design/references/tokens.example.json` — OLED Dark + Crisp Light).
   - `scripts/sync_tokens.py` (stdlib Python 3, флаг `--check`) — генерирует из `theme/tokens.json`:
     - `hypr/colors.lua`
     - `quickshell/nothing/theme/Tokens.json` (или синхронизируемый файл для `Theme.qml`)
     - `kitty/nothing.conf`
     - `preview/tokens.css`

2. **Модульный Hyprland (Lua API):**
   - `hypr/hyprland.lua` + `env.lua`, `monitors.lua`, `options.lua`, `animations.lua`, `rules.lua`, `keybinds.lua`, `gestures.lua`, `autostart.lua`, `colors.lua`.
   - Безопасный fallback для мониторов, авто-проверка NVIDIA (`/proc/driver/nvidia/version` или флаг `enable_nvidia = false`), раскладка `us,ru` с удобным переключателем и хоткеями, работающими независимо от активной раскладки.
   - `start-hyprland`, `hyprpolkitagent`, `cliphist`, `grim`/`slurp`/`satty`, `wpctl`/`brightnessctl` с вызовами Quickshell IPC (`qs ipc call ...`).

3. **Полноценный Quickshell Shell (`quickshell/nothing/`):**
   - `shell.qml`, `theme/Theme.qml`, `services/*` (`Config`, `SystemState`, `MockState`, `HyprService`, `AudioService`, `NetworkService`, `BluetoothService`, `SysStatsService`), `components/*` (`NothingCard`, `PillButton`, `GlyphBar`, `DotMatrixText`, `DotGridBg`, `IconGlyph`).
   - Модули:
     - **Top Bar:** модульные плавающие OLED-капсулы с hairline 1px бордером; воркспейсы (`01`–`09`, активная вытянутая белая капсула, срочный red dot); центр (`Doto` часы + дата + мини-MPRIS пульс); справа (трей, сеть, BT, звук, раскладка `EN`/`RU`, батарея скрыта если нет аккумулятора, кнопка Control Center).
     - **Control Center:** 2×2 круглых/пилюльных переключателя (`Wi-Fi`, `BT`, `DND`, `Dark/Light` + `Caffeine`), сегментированные Glyph-слайдеры громкости и яркости, dot-matrix карточка медиаплеера, компактные системные тайлы (CPU/RAM/TEMP), быстрые действия (Скриншот, Блокировка, Питание).
     - **App Launcher:** модальная OLED-карточка (`SUPER+Space`), поиск по `DesktopEntries` + быстрые калькулятор/команды, полная навигация с клавиатуры и футер с подсказками (`ESC`, `TAB`, `ENTER`).
     - **Notifications:** единственный `NotificationServer` в корне + стек карточек с Glyph-таймером, кнопками действий и единственной красной точкой для `critical`.
     - **OSD:** компактная нижняя капсула (громкость, яркость, mic mute с красной точкой, смена раскладки `EN`/`RU`).
     - **Lockscreen:** `WlSessionLock` (с проверенным API и описанным fallback на `hyprlock`), крупный вертикальный `Doto`-таймер (`23` / `46`), дата, Glyph-кольцо заряда, минималистичный ввод пароля точками.
     - **Wallpaper:** процедурный минималистичный Nothing dot-matrix / concentric-ring wallpaper (dark + light), без сторонних копирайтных картинок.
     - **Keybind Cheat Sheet:** минималистичный оверлей по `SUPER+/`.

4. **Интерактивная Windows-пристрелка (`preview/index.html`):**
   - Самодостаточный оффлайн-прототип десктопа в браузере на базе `preview/tokens.css`, позволяющий покликать **все** поверхности: Top Bar, воркспейсы, Control Center (включая живой переключатель Dark/Light и Glyph-слайдеры), Launcher (с RU/EN фильтром), Notifications (normal + critical + RU стресс-тест), OSD и Lockscreen.
   - Без фейковой стеклянной мишуры — максимум близости к реальной верстке Quickshell.

5. **Пакеты, установка и документация для EndeavourOS:**
   - `packages/pacman.txt` и `packages/aur.txt` (без проприетарных шрифтов NDot/NType!).
   - `kitty/kitty.conf` + `kitty/nothing.conf` (единый стиль терминала + кириллица).
   - `install.sh` (`--dry-run`, `--symlink`, `--backup`, `--install-packages`, `--no-dm`), `uninstall.sh` и `scripts/sync_tokens.py`.
   - `README.md` (архитектура, скриншот/инструкция по `preview/index.html`, карта хоткеев, быстрый старт на EndeavourOS, предупреждение про `hyprctl version`).
   - `docs/ENDEAVOUROS_BRINGUP.md` (пошаговый чеклист первого запуска на реальном Linux: `qmllint`, `luac -p`, `shellcheck`, проверка мониторов, шрифтов `fc-list`, NVIDIA, откат).

### Рабочий процесс (выполняй поэтапно)
1. **Фаза 1 — Архитектура и проверка API:** кратко спроектируй дерево файлов, проверь спорные поля Hyprland Lua API и Quickshell API по официальным докам, задай мне короткие уточнения только если есть реальные развилки (монитор/ноутбук vs ПК, предпочитаемый терминал, имя и приватность GitHub-репозитория). Если можно двигаться разумными дефолтами — продолжай сразу и пометь дефолты.
2. **Фаза 2 — Токены и генератор:** создай `theme/tokens.json` и `scripts/sync_tokens.py`, сгенерируй производные файлы.
3. **Фаза 3 — Hyprland + EndeavourOS пакеты + терминал:** собери весь `hypr/*.lua`, `kitty/*`, `packages/*`, `install.sh`, `uninstall.sh`.
4. **Фаза 4 — Quickshell QML:** собери полный модульный shell с `MockState.qml`, `DotMatrixText.qml` и null-safety.
5. **Фаза 5 — Интерактивный Preview + Самокритика:** создай `preview/index.html`, проверь дизайн по Anti-Slop чеклисту из `nothing-os-design` (особенно кириллицу, контраст, лимит красных акцентов ≤ 3 на экран, Dark/Light режимы).
6. **Фаза 6 — Валидация:** прогони `python scripts/sync_tokens.py --check` и `python .agents/skills/windows-dryrun-and-validate/scripts/validate_dotfiles.py --strict`, исправь ВСЕ ошибки и предупреждения.
7. **Фаза 7 — Git & GitHub:** остановись перед `gh repo create` / `git push`, покажи краткий отчёт валидации и спроси у меня подтверждение имени репозитория, `public`/`private` и `git config user.name`/`user.email`. После подтверждения закоммить и запушь под `AyazQurbanov` (с `chmod +x` на `.sh`).

Начни с Фазы 1: покажи компактный план, дерево файлов и ключевые решения.
```

---

## 2. Бонусные follow-up промпты (максимальный импакт)

### A. Короткая калибровка перед генерацией (`/grill-me`)
```markdown
Проведи со мной быстрое интервью (5–7 коротких вопросов с вариантами):
1. Ноутбук или десктоп (батарея, тачпад, яркость, NVIDIA/AMD/Intel)?
2. Один или несколько мониторов (разрешение, Hz, масштаб)?
3. Терминал (`kitty` / `ghostty` / `foot`) и файл-менеджер (`thunar` / `yazi`)?
4. Переключатель раскладки `us,ru` (`Alt+Shift` / `CapsLock` / `Super+Space`)?
5. Предпочтение панели: плавающие модульные пилюли или единая верхняя hairline-панель?
6. Нужен ли авто-переключатель Dark/Light Nothing темы и Lockscreen через Quickshell (`WlSessionLock`) или `hyprlock`?
7. Имя и видимость будущего GitHub-репозитория под `AyazQurbanov` (`public` / `private`)?
```

### B. Жёсткий дизайн-ревью после сборки `preview/index.html`
```markdown
Сделай жёсткое визуальное ревью `preview/index.html` и Quickshell-компонентов глазами дизайн-директора Nothing:
- Проверь лимит Nothing Red (`#D71921`) ≤ 3 элементов на экран.
- Проверь, что ни одна русская строка не рендерится в `Doto`.
- Проверь концентрические радиусы (`outer = inner + padding`), контрастность WCAG 4.5:1 на интерактивных элементах и чистоту воздуха в Top Bar.
- Убери всё, что похоже на шаблонный Linux rice / glassmorphism.
- Внеси правки в `theme/tokens.json` -> перезапусти `scripts/sync_tokens.py` -> перепроверь `validate_dotfiles.py --strict`.
```

### C. После переезда на EndeavourOS (боевой bring-up)
```markdown
Я перешёл с Windows на EndeavourOS и клонировал репозиторий. Проведи меня по `docs/ENDEAVOUROS_BRINGUP.md`:
1. Проверь `hyprctl version`, `quickshell --version`, GPU и мониторы (`hyprctl monitors`).
2. Прогони нативные линтеры: `qmllint`, `luac -p hypr/*.lua`, `shellcheck *.sh`.
3. Сначала запусти `install.sh --dry-run`, затем безопасную установку с бэкапом.
4. Зафиксируй любые отличия реального API Hyprland/Quickshell, обнови файлы, прогони тесты и подготовь чистый PR/коммит в GitHub.
```

---

## 3. Что ещё повысит импакт (советы)

- **Режим `/goal`** при длинной автономной сборке Фаз 2–6 — модель не остановится на полпути и доведёт все модули до зелёного `validate_dotfiles.py --strict`.
- **Никаких проприетарных шрифтов в Git:** не добавляй файлы `NDot` / `NType` в репозиторий (риск лицензии при `public` репо). Вместо этого `Doto` (OFL) + `Inter` (OFL) + `JetBrains Mono` (OFL).
- **Единый источник `theme/tokens.json`:** на Windows ты правишь визуал один раз в `tokens.json`, обновляешь `preview/index.html` через `sync_tokens.py`, доводишь эстетику до идеала — и тот же дизайн 1:1 приезжает на EndeavourOS в Hyprland + Quickshell + Kitty.
- **Проверка `git config user.name` / `user.email`:** глобальный git-профиль на этой машине сейчас пустой, но `gh` уже авторизован под **`AyazQurbanov`** (`repo`, `workflow`, `read:org`, `gist`). Скилл `github-dotfiles-publish` поймает это автоматически до первого коммита.
