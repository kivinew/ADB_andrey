---
name: build-installer
description: Build the single-file PyInstaller executable (dist/Android_manager.pyw)
---

## Build installer executable

```bash
python devtools/build_installer.py
```

Output: `dist/Android_manager.pyw` — standalone exe for distribution.

The builder uses `PyInstaller --paths` to bundle the `android_manager` and `installer` packages directly (no `PROGRAM_SRC` env var anymore). It includes `scripts/adb.py` shim and creates desktop shortcuts via `shortcuts.py`.

## Verify extraction

```bash
python devtools/verify_extraction.py          # compare current packages vs extracted from .pyw
python devtools/verify_extraction.py --baseline <git-ref>  # compare against a commit
python devtools/verify_extraction.py --baseline old.pyw    # compare against a saved .pyw
```

## Smoke test GUI

```bash
python devtools/smoke_gui.py                  # build, walk tabs, close
python devtools/smoke_gui.py --scripts        # + run a script via Scripts tab
```

Requires display (Windows: works headless with desktop).