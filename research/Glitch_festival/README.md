# Glitch festival — glitches and crashes triggered by a save

The goal: find conditions to make the Game Boy Camera crash from inputs or particular SRAM files or both.

Result: crashes of every kind from a crafted save (entry 03), and — confirmed in BGB — **arbitrary code execution from SRAM**:
the out-of-range hot-spot EFFECT dispatch can be made to jump into the camera's own battery SRAM and run chosen instructions
(entry 03, `ACE_SRAM_POC/`). [`ACE_SRAM_DEMO/`](ACE_SRAM_DEMO/README.md) uses it to run a small graphic demo from a save. Every glitch is reached by a fully valid save and normal play.

## Threat model

The Game Boy Camera is a local, single-player device with no network: it takes outside data only from its sensor, the link cable
and its battery-backed SRAM. A crash or even the code-execution path of entry 03 therefore matters only to someone who deliberately
loads a **foreign (crafted) save**, above all in an emulator; a camera played normally cannot write or reach these values. The
interest is in understanding the ROM, not in a remotely reachable vulnerability.

-----------------------------------------------------------------

Work in progress (started 2026-11-29). Glitches of the Game Boy Camera / Pocket Camera ROMs that a save file alone can trigger: a value
that the ROM writes or accepts in SRAM but that it never range-checks when it reads it back. Crashes count as well as visual glitches.

Rules: a glitch save must pass the ROM's own checks (`Magic` + checksums), otherwise the boot reformats the block and nothing happens;
every save is built from a synthetic camera (no real photo, no real picture); BGB is the judge for screens, the core is used only where
BGB cannot run (said in the entry). The saves of the runs, BMPs and per-run files stay out of git (the photo-free saves of `ACE_SRAM_POC/` and `ACE_SRAM_DEMO/` are kept): every result is rebuilt by the commands below.

**Start here: [`HOW_TO_TRIGGER.md`](HOW_TO_TRIGGER.md)** — every glitch with the bytes to change, the buttons to press and what you see,
plus `tools/make_glitch_saves.py`, which builds one ready-to-play save per glitch from any save.

## Entries

| # | SRAM field | What it does | Crash? | Entry |
|---|---|---|---|---|
| 01 | photo tag `F54` (+ echo `FB0`): border number, 0-18 legal | `0x12` puts the Album B frame on an ordinary photo (No. 19); `0x13-0xFF` garbage frames No. 20-255 from ROM/RAM bytes read as tiles; garbled digits past 99; the picker then walks the garbage values by hand and saves them | none found (JP, international, Gold: 694 BGB runs; print in the core) | [`01_border_number.md`](01_border_number.md) |
| 02 | photo state vector `0x11B2` (+ echo `0x11D7`): photo number per slot | duplicates and junk count as photos; every photo number with no entry shows **slot 1** (ghosts, up to 30 copies); junk fills the album ("film full"); deleting a real photo brings back a hidden duplicate; a shot saved as photo 30 becomes photo 1 after a reboot | none found (JP, 109 BGB runs) | [`02_photo_vector.md`](02_photo_vector.md) |
| 03 | photo tag `F4F-F53` (hot-spot JUMP, raw slot index) and `F4A-F4E` (hot-spot EFFECT, 0-6 legal) | a jump to a junk entry, to WRAM past the vector (`wMode`, `wCoroFlag`…) or to a raw byte ≥ `0x80` lands on Album B stock pictures or garbage "photos"; an effect byte `0x10-0x7E` (or `+0x80`) is dispatched through the bytes after a 17-word jump table | **yes, + ACE**: effect bytes give soft resets, CPU running RAM/VRAM, hangs and a corrupted game mode (`0x3D`); effects `0x5D`/`0xDD` jump into SRAM — a crafted save runs chosen code there (confirmed in BGB, `ACE_SRAM_POC/`); jumps never crash (JP, 283 BGB runs) | [`03_hotspot_jump_and_effect.md`](03_hotspot_jump_and_effect.md) |
| 04 | photo tag `F45-F49` (hot-spot SOUND, 0-63 legal) | the list lookup is unchecked (`0x40-0x7F` read code as {id, channel}), but the sound engine drops every stray id: silence | no (JP, 161 BGB runs, watchpoints) | [`04_hotspot_sound.md`](04_hotspot_sound.md) |
| 05 | settings `0x1060` (+ echo `0x1139`): animation border, 0-18 legal | same unchecked loader as 01 on the animation player: Album B frame (`0x12`), garbage frames; the editor's FRAME No. wraps to 7 bits and draws stray glyphs as tens digits from 100 | none found (JP, 234 BGB runs) | [`05_animation_border.md`](05_animation_border.md) |

Wild frames: no SRAM path (C, code; `01_border_number.md`).

## Tools (`tools/`)

* `glitch_save.py IN OUT border VALUE [--slots 1-30]`: writes a tag byte in both copies and re-signs them; `vector HEX30` writes the
  photo vector and its echo; `check` prints block validity.
* `run_hotspot.py BASE OUTDIR --cases CASES.json [--after 50,300] [--again N]`: hot spot 0 of a slot with a given JUMP / EFFECT
  (and optionally a vector), played in the PICTRIP viewer; `glitch_save.set_hotspot` writes the tag fields.
* `run_anim_border.py BASE OUTDIR --values ... --screens play,edit`: the animation border with a 4-photo animation list;
  `glitch_save.set_settings_byte` writes a settings byte in both copies.
* `make_glitch_saves.py IN OUTDIR`: 17 ready-to-play glitch saves from any save (at least 2 photos); `verify_ready_saves.py READY OUT`
  replays them in BGB with the key paths of the guide.
* `numbered_save.py IN OUT`: stamps the physical slot number into every photo and thumbnail.
* `run_vector.py BASE OUTDIR --cases CASES.json --paths "label=KEYS,..."`: one save per vector, BGB replay, end state and the SRAM read
  back from the savestate (vector after, changed slots, block validity); `grid_sheet.py` draws cases × paths.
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
python3 research/Glitch_festival/tools/run_border.py base30_jp.sav out_jp --values 0x11,0x12,0x13,0x7C,0x80,0x92,0xFF --screens frame,delete
python3 research/Glitch_festival/tools/sheet.py out_jp jp_frame_ sheet.png
python3 research/Glitch_festival/tools/print_border_core.py base30_jp.sav out_print 0x00 0x13 0x7C
```
The same Japanese-built save runs on the international and Gold ROMs (same SRAM layout).
