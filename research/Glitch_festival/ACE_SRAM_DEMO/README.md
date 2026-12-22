# A demo that runs from the save

`GameBoyCamera_ACE_demo.sav` is a normal, valid camera save. Its album holds three photos. Press A on the first one and the camera
starts a small demo whose code is hidden in the other two.

It shows the "who are you running from?" faces with waves, water ripples, light bars and a spin, over a scrolling text and the song of
the staff roll. Nothing in the ROM is changed.

![The demo in BGB, international ROM](demo_sheet.png)

**Status:** runs in BGB on three ROMs (see "What was checked"). Not run on real hardware.

## How to play it

| ROM | Works | Message on the faces |
|---|---|---|
| Pocket Camera (Japan) Rev A | yes | にげてどうする |
| Game Boy Camera (USA, Europe) | yes | who are you running from? |
| Game Boy Camera Gold (USA) | yes | who are you running from? |
| Hello Kitty, DEBAGAME prototype | not made for them | |

1. Load the save with one of the three ROMs. On a real camera, back up your own save first: this one replaces it.
2. Title screen: **A**.
3. Main menu: **VIEW**, then **A**. VIEW is **Left** on the Japanese ROM and **Right** on the two others.
4. **Right**, **A** (SHOW), **Down**, **Down** (HOT-SPOT), **A**.
5. **A** on photo 1, the "ACE DEMO" picture. The hand is already on the hot spot: **A** again.

In the demo: **A** = next face, **B** = next effect, **Start** = restart the camera. Left alone, it plays the four faces in a loop,
about 25 seconds each.

## How the code gets to run

The jump is the one of entry 03 ([`03_hotspot_jump_and_effect.md`](../03_hotspot_jump_and_effect.md)):

1. The hot spot of photo 1 has the effect number `0xDD`. The legal numbers are 0 to 6, and the ROM does not check.
2. The ROM first loads the photo the hot spot jumps to (slot 5). This leaves SRAM bank 3 mapped.
3. It then reads the address of the effect past the end of its table. It finds the bytes `09 AF`, which are two instructions of the next
   routine, and jumps to `0xAF09`.
4. `0xAF09` is in the tag of slot 5. The save holds `jp $B000` there.
5. `0xB000` is the first byte of photo slot 6: the demo starts.

The table is at `03:655D` in the Japanese ROM and at `03:6552` in the international and Gold ROMs. The two bytes that follow it are the
same at the same distance, so one save works for the three.

## How the save is built

`build_wave_demo.py` assembles `wave_demo.asm` and writes it into a base save that has valid blocks and no photo.

| Save offset | SRAM (bank 3 when it runs) | What is written |
|---|---|---|
| `0x2000` (slot 1) | | the "ACE DEMO" picture, its thumbnail, and the hot spot in the tag: position (8, 7), effect `0xDD`, jump 4 |
| `0x6000` (slot 5) | `0xA000-0xAEFF` | 15 tables of 256 bytes: 12 sines of growing height, 2 palette tables, the height of the spin |
| `0x6F09` and `0x6F65` | `0xAF09`, `0xAF65` | `C3 00 B0` = `jp $B000`, in both copies of the tag of slot 5 |
| `0x7000` (slot 6) | `0xB000-0xBEFF` | the program, letters and text, then a 130-byte table at `0xBE00` |
| `0x11B2` and `0x11D7` | | the photo list: slots 1, 5 and 6 are photos 1, 2 and 3; the rest is free |

The script then writes the checksums of both copies of each changed block again. Without this the camera would reset them at power-on.

The jump value 4 is a slot index. It means slot 5, whatever photo number that slot has.

The code and data of slot 6 take 1,759 of the 3,584 bytes before the last table. Slots 5 and 6 are therefore ordinary photos for the
camera: the album shows the program as noise.

```
python3 research/Glitch_festival/ACE_SRAM_DEMO/build_wave_demo.py sensor/recordings/camera1_2024/00_save.sav OUT.sav --rgbds /home/claude/tc/rgbds
```

`--text "..."` changes the scroll text (at most 35 different characters, capitals and small letters).

## How the demo works

**One still picture.** The background map is written once. Every effect only changes the order in which its lines are shown. In the
H-Blank of each line the program writes four registers:

| Register | Use |
|---|---|
| SCX | moves the line left or right |
| SCY | chooses which row of the picture the line shows |
| LCDC | selects the tile set: the lower part of the picture uses the other one, as on the ROM's own screen |
| BGP | shades of the line, for the light bars |

| Effect | How |
|---|---|
| flag | SCX follows a sine |
| water | SCY follows a sine: rows are repeated and skipped |
| comb | SCX follows a sine half a turn apart from one line to the next: odd lines left, even lines right |
| melting | both sines at once |
| light bars | BGP read from a table that slides by a few lines per frame |
| opening, spin | the row advances by 64 / *h* per line, *h* = 64 × sine of the angle; backwards for half of the turn |

**No interrupts.** The program polls STAT, because the interrupt handlers belong to the ROM. The CPU is busy for the 128 lines of the
picture. The sound, the keys and the animation run during the 16 lines of text and the V-Blank.

**What comes from the ROM.** The pictures and messages are copied from banks `0x1D`, `0x1E` and `0x28`, where the shared result screen
takes them (`09:7290`). The change of face happens when the spinning picture is edge-on and nothing is visible. The copy takes a few
frames with the screen on, only when VRAM is open.

**The music** is song `0x02`, the staff roll ("Livin' in your town", Hirokazu Tanaka). A written source makes it an arrangement of the
school music of MOTHER, "Twinkle Elementary School" (I, docs §16.37). The program asks for the song and calls the ROM's sound tick
once per frame: `00:2A37` (Japanese) or `00:2B39` (the two others). The header byte `0x014A` tells which.

**The way out.** Start jumps to `0x0000`, the ROM's own restart. The demo never enables SRAM writes.

## What was checked (C, BGB)

* Launch by the key path above and a full loop of the four faces on the three ROMs.
* The tiles and message in VRAM are equal to the ROM's bytes, for the four faces on the three ROMs.
* With no effect active, the 128 picture lines are pixel for pixel the ROM's picture (international ROM, first face).
* 12,000 frames (200 seconds) on each ROM: the song plays without a gap, and the work of a frame ends at line 151 at the latest. The limit
  is line 153.
* A, B and Start do what is said above (international ROM). Start leads back to the title screen.
* The SRAM after 6,200 frames of the demo is equal to the SRAM just before the launch.

A real cartridge and the Super Game Boy remain to be tried.

## Files

| File | What it is |
|---|---|
| `GameBoyCamera_ACE_demo.sav` | the save, ready to play (no photo of anyone in it) |
| `wave_demo.asm` | the program, commented |
| `build_wave_demo.py` | builds the save; holds the letters and the title picture |
| `demo_sheet.png` | BGB screenshots |
