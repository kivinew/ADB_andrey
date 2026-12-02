# CLAUDE.md — Python app (android_manager/)

This file loads only when working under `android_manager/`.

## Структура

- `ui/app.py` — `App` = 11 миксинов-вкладок + `tk.Tk`; порядок миксинов = порядок вкладок.
- `ui/` — вкладки: `DialogsTab`, `ConnectionTab`, `BarsTab`, `AppsTab`, `ToolsTab`, `CardsTab`, `ProcsTab`, `ActionsTab`, `ConsoleTab`, `ScriptsTab`, `SettingsTab`.
- `widgets/` — переиспользуемые виджеты (фреймы, таблицы, пульт, лог).
- `scriptapi.py` — `ScriptAPI` (объект `adb` для пользовательских скриптов) + `AdbModule` (подмена `sys.modules['adb']`).
- `parsing.py` — **чистые функции над выводом adb** (нет побочных эффектов): `parse_card`, `build_state_batch`, `parse_state_batch`, `parse_proc_stat`, `parse_proc_output`, `mem_from_meminfo`, `parse_df_mb`, `parse_pkgs`, `split_target`.
- `proc.py` — `run(cmd)` → `(rc, out, err)`, без исключений, без консоли. `App.bg(job, done)` — фон + callback в главном потоке.
- `storage.py` — загрузка JSON папок (`programs/`, настройки), `unique_path`, бандлы.
- `config.py` / `paths.py` — дефолты и пути (`paths.BASE`).

## Пользовательские скрипты

Исполняют `.py` из `scripts/` с `adb` (`ScriptAPI`) и `sys.modules['adb'] = AdbModule(...)`. `scripts/adb.py` (из `script_shim.py`) для запуска вне приложения — берёт API из `__adb_api__` в globals.

`android_checkup.py` — диагностика Android: одна `adb shell` команда с `@@key=value`. Каскадный fallback: GPU (`mpgpu` → `kgsl` → `devfreq`), HDMI (`/sys/class/drm/*/status`), CPU policy, термические зоны, батарея.

## Команды (специфичные для android_manager/)

```bash
python -m android_manager             # запуск приложения
python devtools/smoke_gui.py          # дымовой тест (нужен дисплей)
python devtools/build_installer.py    # -> dist/Android_manager.pyw
python devtools/verify_extraction.py  # сверить перенос .pyw → пакеты по AST
```

## Правила (критические)

- Не коммитить: `settings.json`, `apk/`, `programs/`, `screenshots/`, `files/`, `scripts/*.py` (кроме `scripts/adb.py`), `dist/`.
- Не читать: `dist/`, `__pycache__/`, `apk/`, `files/`, `programs/`, `screenshots/`.
- Докстринги/комментарии — короткие, на русском.