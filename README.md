# mpv Windows Config

Personal [mpv](https://mpv.io/) configuration for Windows featuring Caps-Lock-safe shortcuts, clipboard URL streaming (with gitignored cookie auth for Gofile direct links), a native Windows subtitle picker, smart `Esc` fullscreen/minimize behavior, and the ModernZ interface.

See [`keybinds.md`](./keybinds.md) for the complete shortcut reference.

## Highlights

- **Caps-Lock-safe bindings** — Pairs lowercase and uppercase keys (`f`/`F`, `c`/`C`, `Alt+v`/`Alt+V`, `Alt+b`/`Alt+B`, `Ctrl+v`/`Ctrl+V`) so shortcuts behave consistently regardless of Caps Lock state.
- **Separated URL streaming shortcuts** — Routes cookie-authenticated Gofile direct links (`Alt+v` via `scripts/gofile-paste.lua`), unauthenticated direct media links (`Alt+b`), and regular `yt-dlp` links (`Ctrl+v`) without leaking session cookies across hosts.
- **Local secret storage** — Keeps `GOFILE_TOKEN` in a gitignored `~~/secrets.conf` file alongside a committed `secrets.example.conf` template.
- **Native Windows subtitle dialog** — `scripts/sub-picker.lua` opens a topmost Windows Forms `OpenFileDialog` via PowerShell (`-STA`) filtered for `.srt`, `.ass`, `.ssa`, `.vtt`, and `.sub` files.
- **Smart `Esc` handling** — `scripts/esc-quit.lua` exits fullscreen on the first `Esc` press and minimizes the window on the second press (`q` quits mpv).
- **ModernZ UI & utilities** — Includes `modernz`, `thumbfast`, `playlistmanager`, `pause_indicator_lite`, `pip_lite`, `open-file`, `smart-arrows`, and `short-screenshot`.

## Repository Layout

```text
mpv/
├── fonts/
│   └── modernz-icons.ttf
├── script-opts/
│   ├── modernz-locale.json
│   ├── modernz.conf
│   ├── pause_indicator_lite.conf
│   ├── pip_lite.conf
│   ├── playlistmanager.conf
│   └── thumbfast.conf
├── scripts/
│   ├── esc-quit.lua
│   ├── gofile-paste.lua
│   ├── modernz.lua
│   ├── open-file.lua
│   ├── pause_indicator_lite.lua
│   ├── pip_lite.lua
│   ├── playlistmanager.lua
│   ├── short-screenshot.lua
│   ├── smart-arrows.lua
│   ├── sub-picker.lua
│   └── thumbfast.lua
├── .gitignore
├── input.conf
├── keybinds.md
├── mpv.conf
├── README.md
└── secrets.example.conf
```

## Setup (Windows)

1. Copy the repository contents into `%APPDATA%\mpv\` (or into `portable_config\` next to `mpv.exe` if using a portable install).
2. Duplicate `secrets.example.conf` as `secrets.conf` in the same folder and set `GOFILE_TOKEN` to your browser session token from `gofile.io` (`DevTools > Application/Storage > Cookies > accountToken`).
3. Launch or restart mpv.