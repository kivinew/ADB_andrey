---
name: run-tests
description: Run test suites (Python and C#)
---

## Python tests

```bash
python -m unittest discover -s tests -v                  # все тесты (72)
python -m unittest discover -s tests -p test_parsing.py  # один файл
python -m unittest discover -s tests -k parse_card       # один тест по имени
python -m compileall -q android_manager installer        # проверка синтаксиса
```

## C# tests (dotnet/)

```bash
"/c/Program Files/dotnet/dotnet.exe" run --project dotnet/AndroidManager.SelfCheck   # 41 тест, сводка
# dotnet test dotnet/AndroidManager.Core.Tests  # не работает на этой машине (testhost Access Denied)
```