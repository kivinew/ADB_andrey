# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with this repository.

## Что это

Менеджер Android TV-приставок через ADB: установщик (PyInstaller) + Tkinter-приложение. Только stdlib и tkinter — внешних зависимостей для запуска из исходников нет (PyInstaller нужен только на шаге сборки exe). Интерфейс на русском, докстринги и комментарии короткие, на русском.

## Команды (нестандартные / неочевидные)

```bash
python -m android_manager             # запуск приложения (entry point)
python devtools/smoke_gui.py          # дымовой тест окна (нужен дисплей)
python devtools/build_installer.py    # -> dist/Android_manager.pyw (один файл для раздачи)
python devtools/verify_extraction.py  # сверить перенос из .pyw в пакеты по AST
```

C#-версия (папка `dotnet/`):

```bash
"/c/Program Files/dotnet/dotnet.exe" run   dotnet/AndroidManager.SelfCheck        # 41 тест, текстовая сводка
```

`dotnet test` на этой машине не работает (testhost падает на `OpenProcess` Access Denied) — тесты гоняет `AndroidManager.SelfCheck`.

## Архитектура — ключевые отличия от стандартных паттернов

**Два независимых пакета** в одном репо: `installer/` (сборка exe) и `android_manager/` (приложение). `android_manager` — 11 миксинов-вкладок + `tk.Tk`; порядок миксинов = порядок вкладок. Слои строго вниз: `ui` → `widgets` → `storage`/`scriptapi`/`proc` → `config`/`paths`/`parsing`/`util`. Циклов нет. Миксины не импортируют друг друга.

**`parsing.py` — чистые функции над выводом `adb`** (`parse_card`, `build_state_batch`, `parse_state_batch`, `parse_proc_stat`, `parse_proc_output`, `mem_from_meminfo`, `parse_df_mb`, `parse_pkgs`, `split_target`). Новую логику разбора кладите туда и покрывайте тестом.

**Все вызовы ADB** через `proc.run([ADB, "-s", serial, ...])` → `(rc, out, err)`, не бросает исключений, не открывает консоль. Тяжёлые вызовы — в `App.bg(job, done)`: поток делает `job`, результат в `self.jobs`, `_poll` (80 мс) вызывает `done` в главном потоке. Прямые `run` в обработчиках блокируют UI.

**Пользовательские скрипты** исполняют `.py` из `scripts/` с объектом `adb` (`ScriptAPI`) и подменой `sys.modules['adb']` — иначе `import adb` даёт только `shell`. `scripts/adb.py` (шаблон `script_shim.py`) для запуска вне приложения.

`android_checkup.py` — диагностика любых Android: одна `adb shell` команда с маркерами `@@key=value`. Каскадный fallback с молчаливым пропуском: GPU (`mpgpu` → `kgsl` → `devfreq`), HDMI (`/sys/class/drm/*/status`), CPU policy, термические зоны, батарея. На ТВ без батареи — фиктивная температура (порог `> 150` = десятые доли), `rssi == -127` = «не подключено».

## Настройки и экспорт

`settings.json` (в git не входит) мержится с `DEFAULT_SETTINGS`, затем `migrate_settings`. `make_bundle`/`apply_bundle` — формат `android-tv-bundle`, скрипты внутри бандла, конфликты имён → `unique_path`, чужие панели/пульты добавляются, не заменяют.

## Данные программ

`paths.BASE` — папка рядом с exe (сборка) или корень репо (исходники). Там: `settings.json`, `scripts/`, `apk/`, `programs/`, `screenshots/`, `files/`. `adb`/`scrcpy` ищутся в `tools/<name>/`, потом в PATH (`paths.find_tool`). `bootstrap()` из `__main__.py` создаёт папки и пишет `scripts/adb.py`; при импорте побочных эффектов нет.

`dist/Android_manager.pyw` — генерируемый артефакт, не редактировать руками.

## Экономия контекста

- Не читай файлы целиком — grep/glob → `offset`/`limit`.
- >300 строк — всегда `offset`/`limit`.
- Не перечитывай неизменённые файлы.
- Не читай `dist/`, `__pycache__/`, `apk/`, `files/`, `programs/`, `screenshots/`, логи.
- Контекст заполнен — `/compact` или `/clear`.

## Правила (критические)

- **Не коммитить** данные пользователя: `settings.json`, `apk/`, `programs/`, `screenshots/`, `files/`, `scripts/*.py` (кроме `scripts/adb.py`), `dist/`.
- **Не читать** `dist/`, `__pycache__/`, `apk/`, `files/`, `programs/`, `screenshots/`.
- Докстринги/комментарии — короткие, на русском.
- `PROGRAM_SRC` нет: установщик собирает из пакета (`PyInstaller --paths`).

## C#-порт (dotnet/) — ловушки переноса

`dotnet/` — отдельный репозиторий (`kivinew/AndroidManager-CSharp`, ветка `main`), корень — `kivinew/ADB_andrey` (`master`). Файлы `dotnet/` отслеживаются в **обоих** — коммитить в обоих.

**Ловушки Python → C#:**
- `//` — flooring, не усечение (`Num.FloorDiv`).
- Новый процесс в `parse_proc_output`: `dp = 0`, не «тики минус ноль».
- `f"{x:.0f}"` ≠ `"{x}"` — в русской локали «2,5» вместо «2».
- Вкладка «Скрипты» — внешние процессы (`python -c`, `powershell -File`, `bash`/`cmd`), `ANDROID_SERIAL` через env. Встроенный ADB клиент недоступен.

**Сборка:** перед `dotnet build` — `taskkill //f //im AndroidManager.exe` (MSB3021/3027). Битый XAML-кэш — `dotnet build --no-incremental`.

**Avalonia 11 quirks:**
- `OpacityMask` = `ImageBrush`, не путь.
- `DropShadowEffect` нет `Direction`/`ShadowDepth`.
- `Path` нет `StrokeLineJoin`/`StrokeStartLineCap`.
- `PathIcon` размыт — векторный `Path` в `Viewbox`.
- Сеттер стиля на `/template/ ContentPresenter` перекрывает локальный `Foreground` — цвета состояний через классы (`connect-on`/`connect-off`).
- После смены `ItemsSource` `ScrollViewer.Extent` старое — прокрутку через `Dispatcher.UIThread.Post(..., DispatcherPriority.Background)`.
- **Открывать папку из GUI:** `Process.Start(path, UseShellExecute=true)` — `explorer.exe` с аргументами падает `0xc0000142`. Исправление: `WorkingDirectory = Environment.GetFolderPath(Environment.SpecialFolder.System)`.

## Настройка C#-версии

`settings.json` рядом с exe — своя папка, не пересекается с Python. Ключи snake_case для совместимости глазами.