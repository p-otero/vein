<p align="center">
  <img src="assets/vein.png" alt="Vein" width="112" />
</p>

<h1 align="center">Vein</h1>

<p align="center">
  A tiny, keyboard-first launcher for Windows written in pure <a href="https://github.com/anomalyco/blood">Blood</a> — no C, no Electron, no WebView, no GPU UI runtime.
</p>

---

**Vein** is the pure-Blood evolution of [EskaisRun](https://github.com/p-otero/eskaisrun) (Rust + Rune). It keeps the same interface, keyboard workflow and local-first philosophy, while talking directly to Windows APIs (`user32`, `gdi32`, `dwmapi`, `imm32`, `shell32`, `uiautomationcore`, `winhttp`, WinRT OCR and `winsqlite3.dll`) and drawing to a lightweight CPU canvas that is freed as soon as the window hides.

## Numbers (1-to-1 vs EskaisRun)

Measured on Windows 11 (Ryzen 7 9800X3D) with the exact same dataset (600 clipboard items: 500 texts + 100 images up to 1920×1080, 6 pinned, 52 indexed apps with icons), median of 5 alternating rounds (7 for startup/reopen, 20 keystrokes for visual latency):

| Metric | EskaisRun (Rust + Rune) | Vein (Blood) |
|---|---|---|
| Private memory, hidden at startup | 7.8 MB | **3.9 MB** |
| Private memory, window open | 19.4 MB | **6.0 MB** |
| Private memory, 1920×1080 image preview | 25.0 MB | **7.0 MB** |
| Private memory, hidden after use | 11.5 MB | **4.6 MB** |
| Startup to first painted content | 45.1 ms | **27.2 ms** |
| Reopen to first painted content | 14.2 ms | **5.6 ms** |
| Keystroke to updated list pixels | 10.7 ms | **4.9 ms** |
| Child processes | 0 | **0** |
| Executable size | 27.7 MiB | **3.1 MiB** |
| Clean release build | ~220 s | **6.8 s** |

## Features

- **Global hotkey** (`Alt+Space` by default, configurable in Settings).
- **Application launcher** with icons, frecency ranking, aliases, per-app hotkeys and run-as-administrator.
- **Clipboard history** for text, links, code, colors and images, with live previews, pins, labels, type filters and password-manager exclusion (`ExcludeClipboardContentFromMonitorProcessing` / `CanIncludeInClipboardHistory`).
- **OCR in images** via Windows' built-in `Windows.Media.Ocr` (WinRT), making screenshots searchable by their text and allowing direct text copy.
- **Screen capture & annotations** (area or window, HDR-aware) with arrows, boxes, freehand pen, text, redaction and notes.
- **File search** via Windows Search Index, **snippets** with inline editor, **web search**, **action menu** (`Ctrl+K`) and **Settings** (`Ctrl+,`).
- **Accessibility** via native Windows UI Automation (`uiautomationcore`).
- **Local-first**: all data stays in `%LOCALAPPDATA%\Vein\vein.db`. The only network request checks GitHub Releases for new versions and can be disabled in Settings.

## Architecture

Everything is written in pure Blood (~8,300 lines, 0 lines of C):

- **Window & platform**: direct Win32 (`window.blood`, `win.blood`, `run.blood`, `keys.blood`, `clipboard.blood`, `com.blood`, `apps.blood`, `files.blood`, `texts.blood`, `hdr.blood`).
- **Renderer & typography**: custom CPU 2D canvas (`canvas.blood`) presented with `SetDIBitsToDevice` and freed on hide, custom Geist TrueType outline rasterizer (`font.blood`, `typeface.blood`) with ligatures and contrast tuning, and Lucide vector icons (`icons.blood`).
- **Search**: Nucleo-compatible fuzzy matcher (`finder.blood`).
- **Storage**: Windows' built-in `winsqlite3.dll` (`db.blood`, `store.blood`).
- **Accessibility**: native COM UI Automation provider (`speech.blood`).

## Build

Requires a Windows x86-64 build of [Blood](https://github.com/anomalyco/blood) (`0.0.19+`), Clang/LLVM with `lld-link`, Visual Studio Build Tools (C++), and Python 3 (for the PE post-processing step that sets the GUI subsystem, icon and `VS_VERSION_INFO` until Blood supports them natively).

```powershell
# Run unit tests
blood test

# Build dist\vein.exe
.\scripts\build.ps1
```

## Status

Vein is built on pre-alpha Blood (`0.0.19`) with experimental Windows support. Expect rough edges as Blood evolves.

## License

[MIT](LICENSE). Geist is licensed under the [SIL Open Font License 1.1](OFL.txt) and Lucide icons under the [ISC License](LUCIDE-LICENSE.txt).
