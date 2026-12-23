# TRKPLAY v1.7

MOD, S3M, and XM music player for the **MSX turboR** (R800) with an **OPL4** (MoonSound / Shockwave, up to 2 MB sample RAM), running under MSX-DOS2 / Nextor.

> Formerly `xmplay-msx`. The legacy **XMPLAY v2.0** (and v1.0) releases remain available under [Releases](https://github.com/latokkart/trkplay-msx/releases).

*Vibecoded by Latok in 2026 using Grok Agent*

## Features
- **Multi-format playback:**
  - **ProTracker MOD** (4–8+ channels), including H0ffman ProTracker upgrades: up to 122 static `9xx` wave headers (118 on 8-ch) with frequency sorting, `Bxx`+`Dxx` and `(pos, row)` visited-row loop detection, `F00` song stop, Sample Swap on Loop with click-free voice handoff, and ProTracker zero-parameter no-memory (`100`/`200`/`500`/`600`/`A00`)
  - **Scream Tracker 3 S3M**
  - **FastTracker II XM** (up to 32 channels on the 24 OPL4 voices with dynamic voice allocation, volume/panning envelopes, fadeout, auto-vibrato, and long >64 KB samples)
- **Click-free real-hardware OPL4 playback:** zero runtime `mem_mode = 1` writes during playback and clean voice rotation
- **Multi-slot / expanded-subslot mapper RAM:** automatically uses all available MSX-DOS2 / Nextor internal and external cartridge mapper RAM (e.g. 512 KB internal + 1 MB Carnivore2)
- **Interactive file selector:** browse drives and directories, toggle loop mode, play songs, and replay or return to the file list when finished
- **Real-time display:** adaptive full-width per-channel visualizer (`[T]` to toggle) and progress bar with `mm:ss / mm:ss` timer
- **Z80-safe startup check:** immediately returns cleanly to DOS with `MSX turboR and OPL4 required!` if run on a non-turboR MSX or without an OPL4

## Requirements
- MSX turboR (R800 CPU)
- OPL4 sound cartridge (MoonSound / Shockwave) with sample RAM (up to 2 MB)
- MSX-DOS2 or Nextor (52,224 bytes free TPA minimum)

## Usage

### Interactive File Selector
Run without arguments to open the file selector:
```
TRKPLAY
```
- **Arrow keys** — Move selection
- **SPACE** — Play selected song / enter directory
- **Backspace** — Parent directory
- **L** — Toggle loop mode
- **ESC** — Quit to DOS

After a song finishes (when started from the file selector):
- **SPACE** — Replay
- **RET** — Return to file selector

### Command-Line Mode
```
TRKPLAY song.xm       play once, return to DOS at the end
TRKPLAY song.mod /l   loop the song
```

### Playback Controls
- **T** — Toggle per-channel visualizer
- **ESC** — Stop and quit (or return to file selector)

## Building from Source
Requires **SDCC** (with `-mr800` and `sdasz80`) and **Python 3**:
```bash
cd src
./build.sh
```
This builds `src/TRKPLAY.COM`.

## Example Songs
- `AQUABABE.XM` (18 channels)
- `ADAY.XM` ("A day without her", 28 channels)

The example songs are the work of their original authors and are included for testing only.
