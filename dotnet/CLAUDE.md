# CLAUDE.md — C#/Avalonia port (dotnet/)

This file loads only when working under `dotnet/`.

## Структура

- `AndroidManager.Core` — логика без UI: `Parsing/` (чистые функции над выводом adb), `Adb/` (`AdbRunner`, `AdbClient`, `AdbStream`, `ProcessKill`, `AdbServer`), `Devices/`, `Settings/`.
- `AndroidManager` — Avalonia shell: `MainWindow` (выбор устройства в шапке), `Views/` (вкладки), `Controls/Sparkline` (GPU графики), `Services/` (`AppState`, `UiDialogs`, `CustomBars`).
- `AndroidManager.Core.Tests` — 41 `[Fact]` в 8 файлах. `dotnet test` не работает — запуск через `AndroidManager.SelfCheck`.
- `AndroidManager.SelfCheck` — раннер тестов: находит `[Fact]` рефлексией и вызывает сам.

## Команды (специфичные для dotnet/)

```bash
"/c/Program Files/dotnet/dotnet.exe" build dotnet/AndroidManager --no-incremental
"/c/Program Files/dotnet/dotnet.exe" run --project dotnet/AndroidManager
"/c/Program Files/dotnet/dotnet.exe" run --project dotnet/AndroidManager.SelfCheck
```

Перед `build` — `taskkill //f //im AndroidManager.exe` (иначе MSB3021/3027).

## Avalonia 11 quirks (опытные)

- `OpacityMask` = `ImageBrush`, не путь
- `DropShadowEffect` нет `Direction`/`ShadowDepth`
- `Path` нет `StrokeLineJoin`/`StrokeStartLineCap`
- `PathIcon` размыт — векторный `Path` в `Viewbox`
- Сеттер стиля на `/template/ ContentPresenter` перекрывает локальный `Foreground` — цвета через классы (`connect-on`/`connect-off`)
- После смены `ItemsSource` `ScrollViewer.Extent` старое — прокрутка через `Dispatcher.UIThread.Post(..., DispatcherPriority.Background)`
- **Открыть папку из WinExe:** `Process.Start(path, UseShellExecute=true)` падает `0xc0000142`. Fix: `WorkingDirectory = Environment.GetFolderPath(Environment.SpecialFolder.System)`

## Настройки

`settings.json` рядом с exe — своя папка, snake_case ключи для совместимости с Python-версией глазами.

## UI проверка

Проект-навык `.claude/skills/avalonia-ui-check/`: сборка, запуск exe фоном, снимок через `PrintWindow` (виден под игрой), клик через UIA `AutomationId`. `dotnet run` в сессии агента блокирует — запускать exe напрямую.