# mpv Keybinds & Setup Reference

Config directory: `%APPDATA%\mpv\` (resolved inside mpv configs and scripts as `~~/`)

## Streaming & URL Pasting (`scripts/gofile-paste.lua` & `input.conf`)

Both lowercase and uppercase keys are bound so shortcuts work whether Caps Lock is off or on.

| Keybind | Link Type | Action |
| :--- | :--- | :--- |
| `Alt+v` / `Alt+V` | Gofile direct file links (`store-*.gofile.io/download/...`, not `gofile.io/d/...` folder pages) | Reads `GOFILE_TOKEN` from `~~/secrets.conf`, sets `ytdl` to `no`, attaches the Gofile `accountToken` cookie header, and replaces the current stream (`scripts/gofile-paste.lua`) |
| `Alt+b` / `Alt+B` | Other direct media links (`.mp4`, `.mkv`, `.m3u8`) that need no cookie or get blocked by `yt-dlp` | Sets `ytdl` to `no`, clears `http-header-fields`, and replaces the current stream |
| `Ctrl+v` / `Ctrl+V` | YouTube and normal webpage links | Re-enables `ytdl` (`yes`), clears `http-header-fields` so the Gofile cookie is never sent to other hosts, and appends the URL to the playlist |

> **Tip:** Copy only the raw URL before pressing `Alt+v`, `Alt+b`, or `Ctrl+v`, and make sure the mpv console (`> `) is closed (`Esc`). Whenever Gofile expires your guest session token, update `GOFILE_TOKEN` in your local `~~/secrets.conf` file.

## Window & Playback (`input.conf` & `scripts/esc-quit.lua`)

| Keybind | Action |
| :--- | :--- |
| `f` / `F` | Toggle fullscreen (overrides default uppercase `F` subtitle scale decrease) |
| `Esc` | First press exits fullscreen; second press (when windowed) minimizes the window (`scripts/esc-quit.lua`) |
| `q` | Quit mpv |
| `Shift+Esc` / `Ctrl+q` / `Ctrl+Q` | Quit mpv and save playback position (`quit-watch-later`, Caps-Lock-safe) |
| `[` | Decrease playback speed by `0.10` |
| `]` | Increase playback speed by `0.10` |
| `Backspace` | Reset playback speed to `1.0` |

## Subtitles / Captions (`scripts/sub-picker.lua` & defaults)

| Keybind | Action |
| :--- | :--- |
| `c` / `C` | Open the Windows subtitle file picker dialog (`.srt`, `.ass`, `.ssa`, `.vtt`, `.sub`) |
| `j` / `Shift+j` | Cycle through loaded or embedded subtitle tracks |
| `v` | Toggle subtitle visibility on or off |
| `z` | Delay subtitles by `0.1` seconds |
| `x` | Speed up subtitles by `0.1` seconds |
| `Shift+Backspace` | Reset subtitle scale and timing adjustments |

## Screenshots (`scripts/short-screenshot.lua` & defaults)

| Keybind | Action |
| :--- | :--- |
| `s` | Take a screenshot with subtitles included |
| `S` (`Shift+S`) | Take a screenshot without subtitles (video frame only) |
| `Ctrl+s` | Take a screenshot of the window including OSD and menus |

## Console & Logs

| Keybind | Action |
| :--- | :--- |
| `` ` `` or `~` | Open the built-in mpv console and log viewer |
| `Esc` | Close the console |
| Right-click or `Shift+Insert` | Paste text directly into the active `> ` console line |

## Active Config & Script Files

- `input.conf` — Custom keybinds for direct/normal URLs, fullscreen (`f`/`F`), and playback speed
- `mpv.conf` — Core mpv player options
- `secrets.conf` — Local, gitignored file holding `GOFILE_TOKEN` (created from `secrets.example.conf`)
- `scripts/gofile-paste.lua` — Reads `GOFILE_TOKEN` from `~~/secrets.conf` and binds `Alt+v`/`Alt+V` for Gofile direct streams
- `scripts/esc-quit.lua` — Exits fullscreen on first `Esc` and minimizes the window on second `Esc`
- `scripts/sub-picker.lua` — Windows PowerShell (`-STA`) file dialog bound to `c` and `C`
- `scripts/short-screenshot.lua` — Custom screenshot filename formatting
- `scripts/modernz.lua` & `script-opts/modernz.conf` — ModernZ OSC interface
- `scripts/pause_indicator_lite.lua` & `script-opts/pause_indicator_lite.conf` — Pause indicator overlay
- `scripts/open-file.lua`, `scripts/playlistmanager.lua`, `scripts/smart-arrows.lua`, `scripts/pip_lite.lua`, `scripts/thumbfast.lua` — Helper scripts