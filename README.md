# TRKPLAY v1.9.2

MOD, S3M, and XM music player for the **MSX turboR** (R800) with an **OPL4** (MoonSound / Shockwave, up to 2 MB sample RAM), running under MSX-DOS2 / Nextor.

> Formerly `xmplay-msx`. Previous releases, including **TRKPLAY v1.9.1**, **TRKPLAY v1.9**, **TRKPLAY v1.8**, **TRKPLAY v1.7**, and the legacy **XMPLAY v2.0** (and v1.0), remain available under [Releases](https://github.com/latokkart/trkplay-msx/releases).

*Vibecoded by Latok in 2026 using Grok Agent*

## Features
- **Multi-format playback:**
  - **ProTracker MOD** (4–8+ channels), including H0ffman ProTracker upgrades: up to 122 static `9xx` wave headers (118 on 8-ch) with frequency sorting, `Bxx`+`Dxx` and `(pos, row)` visited-row loop detection, `F00` song stop, Sample Swap on Loop with click-free voice handoff, and ProTracker zero-parameter no-memory (`100`/`200`/`500`/`600`/`A00`)
  - **Scream Tracker 3 S3M**, including PCM samples, AdLib/FM instruments, and mixed PCM+FM songs
  - **FastTracker II XM** (up to 32 channels on the 24 OPL4 voices with dynamic voice allocation, volume/panning envelopes, fadeout, auto-vibrato, and long >64 KB samples)
- **S3M AdLib/FM via the OPL4's OPL3 core:** up to 18 two-operator FM channels alongside the PCM wave channels
  - AdLib melody channels 16–24 and drum channels 25–29, and instrument types 2–7
  - OPL3 stereo panning
  - FM pitch calculated using each instrument's C2SPD, with the FM output level matched to the libopenmpt reference
  - Zero runtime `mem_mode = 1` writes during playback; FM output is silenced on exit
- **Click-free real-hardware OPL4 playback:** zero runtime `mem_mode = 1` writes during playback and clean voice rotation
- **Multi-slot / expanded-subslot mapper RAM:** automatically uses all available MSX-DOS2 / Nextor internal and external cartridge mapper RAM (e.g. 512 KB internal + 1 MB Carnivore2). Snapshot/backup segments are allocated from any mapper slot, so external RAM (e.g. PicoVerse, MFR, Carnivore2) is used
- **Interactive file selector:** browse drives and directories, toggle loop mode, play songs, and replay or return to the file list when finished
- **Real-time display:** single-row adaptive full-width per-channel visualizer (as in v1.7/v1.8, requiring no extra mapper segment; `[T]` to toggle), and a progress bar with `mm:ss / mm:ss` timer. In loop mode (**Loop: on** / `/L`), the elapsed timer restarts at 00:00 when the song jumps back to a previously played section
- **Network mode:** browse, download, and play MOD, S3M, and XM files from The Mod Archive through any UNAPI TCP/IP implementation (e.g. BadCat WiFi, GR8NET, Obsonet)
- **Shuffle autoplay:** play local modules in random order, with no repeats within a cycle
- **Z80-safe startup check:** immediately returns cleanly to DOS with `MSX turboR and OPL4 required!` if run on a non-turboR MSX or without an OPL4

## Requirements
- MSX turboR (R800 CPU)
- OPL4 sound cartridge (MoonSound / Shockwave) with sample RAM (up to 2 MB)
- MSX-DOS2 or Nextor (52,224 bytes free TPA minimum)
- Optional, for network mode: a UNAPI TCP/IP implementation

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
- **Z** — Start shuffle autoplay of local modules
- **N** — Open network mode (shown only when a UNAPI TCP/IP implementation is present)
- **ESC** — Quit to DOS

After a song finishes (when started from the file selector):
- **SPACE** — Replay
- **RET** — Return to file selector

### Network Mode
Network mode connects to a proxy, a Cloudflare Worker at `trkplay-proxy.latokkart.workers.dev` by default. Press **[H]** to change the proxy; the address is saved in `TRKPLAY.CFG`.

- **1** — A–Z of the whole archive
- **2** — Featured
- **3** — Most downloaded
- **4** — Top rated
- **5** — New
- **6** — Random
- **7** — Genre
- **S** — Search (prefix)
- **A** — Artist
- **F** — Filter by format (ALL, MOD, S3M, XM)
- **M** — Filter by maximum size (off, 256, 512, 1024 KB)
- **J** — Jump to a letter (filter the A–Z list by first character)
- **R** — Reset
- **L** — Toggle loop mode
- **K** — Keep the downloaded track under its real name (as a DOS 8.3 filename; existing files are not overwritten)
- **H** — Change the proxy
- **Up / Down** — Move selection; **Left / Right** — previous / next page
- **SPACE / RET** — Download and play the selected track
- **ESC** — Return to the local file selector

The list shows file sizes, and the **File:** field shows the real name of the downloaded track. Temporary `TRKNET.*` files are deleted when TRKPLAY exits. A failed download shows `Download failed (HTTP nnn)` or `Download incomplete`; partial downloads are deleted and not played.

### Command-Line Mode
```
TRKPLAY song.xm       play once, return to DOS at the end
TRKPLAY song.mod /l   loop the song
```

### Playback Controls
- **T** — Toggle per-channel visualizer (on at startup)
- **Right / SPACE / Z** — Skip to the next track during shuffle autoplay
- **ESC** — Stop and quit (or return to file selector); also stops shuffle autoplay

The cursor is hidden during playback. On exit, TRKPLAY restores the screen, palette, and cursor.

## Building from Source
Requires **SDCC** (with `-mr800` and `sdasz80`) and **Python 3**:
```bash
cd src
./build.sh
```
This builds `src/TRKPLAY.COM`.

Since v1.9.1, the build uses `src/trkplay_orig.asm`, which contains the mapper memory fix that is not present in `src/trkplay.c`. Regenerating this assembly from `trkplay.c` would discard that fix, so the build stops if `REBUILD=1` is set.

## Changelog

### v1.9.2
- Restored the single-row v1.7/v1.8 visualizer. The v1.9 three-row visualizer was removed because it needed an extra mapper segment in the internal (primary) mapper.
- Memory use is now no higher than v1.8. Snapshot/backup segments still come from any mapper slot, so external RAM is used. This makes TRKPLAY more robust than v1.8 on an FS-A1ST with external RAM when a UNAPI network driver or other TSR has taken internal mapper segments.
- Made the version string consistent between the startup banner and the info screen.

### v1.9.1
- Fixed `Out of mapper memory!` on the FS-A1ST, which occurred even with external RAM (PicoVerse, MFR). The A1ST's 256 KB internal mapper leaves only 5 free segments under DOS2/Nextor, and v1.9 asked for a 6th one there for the visualizer.
- Snapshot/backup segments now come from any mapper slot (so external RAM is used), and the visualizer segment is released when memory is really tight. Thanks to ToriHino for the report.

### v1.9
- Added network mode (**N**) for browsing, downloading, and playing Mod Archive modules through any UNAPI TCP/IP implementation, with lists, search, filters, and **K** to keep a downloaded track.
- Added download error reporting and automatic removal of temporary `TRKNET.*` files on exit.
- Added shuffle autoplay (**Z**) for local modules, with no repeats within a cycle.
- Improved the text visualizer: three-row fixed green bars with falling peak caps, adapting to up to 32 channels.
- Fixed the play screen not showing for fast S3M files at speed 1–2 (e.g. `aryx.s3m`).
- Hide the cursor during playback and restore the screen, palette, and cursor cleanly on exit.
- Compressed the player sections in the binary using LZSS, keeping all features in a single `TRKPLAY.COM`.

### v1.8
- Added S3M AdLib/FM support through the OPL4's OPL3 core (up to 18 two-operator FM channels), including mixed PCM+FM songs. FM patches are stored in mapper RAM and use no OPL4 sample RAM.
- Adjusted the FM pitch according to C2SPD and matched the FM output level to the libopenmpt reference.
- With looping enabled, the elapsed timer now restarts at 00:00 when the song jumps back.
- Memory layout adjustments keep all three formats in a single `TRKPLAY.COM` binary.

### v1.7
- Multi-format MOD, S3M (PCM), and XM playback, interactive file selector, visualizer, ProTracker compatibility improvements, and Z80-safe startup check. [TRKPLAY v1.7 remains available](https://github.com/latokkart/trkplay-msx/releases/tag/trkplay-v1.7).

## Example Songs
- `AQUABABE.XM` (18 channels)
- `ADAY.XM` ("A day without her", 28 channels)

The example songs are the work of their original authors and are included for testing only.
