# Glitch festival — glitches and crashes triggered by a save

Work in progress (started 2026-11-29). Glitches of the Game Boy Camera / Pocket Camera ROMs that a save file alone can trigger: a value
that the ROM writes or accepts in SRAM but that it never range-checks when it reads it back. Crashes count as well as visual glitches.
Nothing here is linked from the top-level `README.md` yet.

Rules: a glitch save must pass the ROM's own checks (`Magic` + checksums), otherwise the boot reformats the block and nothing happens;
every save is built from a synthetic camera (no real photo, no owner picture); BGB is the judge for screens, the core is used only where
BGB cannot run (said in the entry). Saves, BMPs and per-run files stay out of git: every result is rebuilt by the commands below.

## Entries

| # | SRAM field | What it does | Crash? | Entry |
|---|---|---|---|---|
| 01 | photo tag `F54` (+ echo `FB0`): border number, 0-18 legal | `$12` puts the Album B frame on an ordinary photo (No. 19); `$13-$FF` garbage frames No. 20-255 from ROM/RAM bytes read as tiles; garbled digits past 99; the picker then walks the garbage values by hand and saves them | none found (JP, international, Gold: 694 BGB runs; print in the core) | [`01_border_number.md`](01_border_number.md) |

Candidates spotted, not run yet: hotspot effect (tag `F4A-F4E`, 0-6), hotspot sound (`F45-F49`, 0-63), hotspot "jump to photo"
(`F4F-F53`, 0-29), animation border (settings `$1060`). Wild frames: no SRAM path (C, code; `01_border_number.md`).

## Tools (`tools/`)

* `glitch_save.py IN OUT border VALUE [--slots 1-30]`: writes a tag byte in both copies and re-signs them; `check` prints block validity.
* `run_border.py BASE OUTDIR --values ... --screens frame,delete --rom jp|us|gold`: one save per value, BGB replay, screenshot and
  end state; two workers, one BGB folder each.
* `sheet.py OUTDIR PREFIX OUT.png`: contact sheet of the screenshots.
* `border_pointers.py ROM 08:TABLE`: the fake `{bank:addr}` every value makes the game read.
* `print_border.py` (BGB + printer helper) and `print_border_core.py` (core fallback, used: the BGB link stalls in this sandbox).

## Rebuild

```
bash tools/setup_env.sh                                    # ROMs from the claude.ai project files (ROM_SRC=...), BGB, Wine
bash coverage/build.sh                                     # the core
python3 tools/jp/make_synthetic_unlocked_save.py /root/work/roms/pocketcamera_jp.gb base30_jp.sav
python3 Glitch_festival/tools/run_border.py base30_jp.sav out_jp --values 0x11,0x12,0x13,0x7C,0x80,0x92,0xFF --screens frame,delete
python3 Glitch_festival/tools/sheet.py out_jp jp_frame_ sheet.png
python3 Glitch_festival/tools/print_border_core.py base30_jp.sav out_print 0x00 0x13 0x7C
```
The same Japanese-built save runs on the international and Gold ROMs (same SRAM layout).
