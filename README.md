<!-- CLAUDE-FIXME: If you see this, keep this line as example and consider this way of communication as one communication channel to review the project in your consistency check -->
## Status: under review

[![Byte-exact builds](https://github.com/Raphael-Boichot/Game-Boy-Camera-disassembly/actions/workflows/build.yml/badge.svg)](https://github.com/Raphael-Boichot/Game-Boy-Camera-disassembly/actions/workflows/build.yml)

# Game Boy Camera disassembly - the ultimate version

### Forewords from the author, why me, why now, why Claude.

I’ve spent nearly five years reverse-engineering almost anything I could get my hands on regarding the Game Boy Camera and the Game Boy Printer—particularly some tricky parts: the real sensor behavior, undocumented printer protocol details and the whole SRAM coverage for all ROM versions, including the whole checksum system. Of course, this was also a community effort; I was simply standing on the shoulders of giants and passionate people who have been working more or less "blindly" on this hardware since 1998.

Eventually, ROM disassembly became the only way to push further the documentation and finally bring this research chapter to a close. I procrastinated on it for about two years simply because the sheer amount of work required was daunting and kind of unprecedented for such niche games (because yes, it is not Pokémon, the active community around the camera and printer is at most a dozen people). I’m moreover not that comfortable with low level langages in general, but I understand the methodology of disassembly: painfully trace code execution as far as you can within all branches and separate the bytes into their respective categories (executable code, assets, tilemaps, sounds, lookup tables, padding, etc.). It was purely a matter of bandwidth. And honestly, nobody sane would spend the equivalent of man.years to do this absurdly boring and repetitive task.

Then, parallel to all this, LLMs arrived. By early 2026, they had become reliable enough to assist with code disassembly without wasting my time with hallucinations. I began to make [decent hacking projects](https://github.com/Raphael-Boichot/Neo-Geo-Sengoku-2-Red-Blood) assisted with Claude, Gemini and Chatgpt and Claude was by far the most performing regarding my needs. Because my knowledge of how the camera sensor (and the camera ROMs in general) works allowed me to validate or reject any guess or output the A.I. produced, I realized I had no excuse left: just fucking do it. It suddenly felt realistically feasible as hobby without completely hijacking my personal life.

So, here is the project. Like all my previous work, it will be improved step by step—and as always, take it for what it is: free, passionate, and built for the love of documenting cryptic things. Not satisfied by the project because you consider it as a fake hacking because of A.I.? Just move on. I have no interest in turning this into a pissing contest.

### Project summary
**The ROMs and their levels** (levels: `HOWTO_NEW_ROM.md` section 0; what is left for each level, and in which order: [`ROADMAP.md`](ROADMAP.md)). The ROMs are not in the repository (they are supplied outside it); each is rebuilt byte-exact from its source tree (Building, below). What each ROM holds is on four pages: [ROM layout](docs/rom_layout.md), [ROM coverage](docs/rom_coverage.md), [Unused content and trivia](docs/unused_and_trivia.md), [Screens reached in BGB](docs/screens_bgb.md).

*Levels* (each one needs the ones before it; full definitions and tests in `HOWTO_NEW_ROM.md` section 0): **L0** the disassembly reassembles to the original ROM, byte for byte; **L1** every byte is typed (code, data, text, padding); **L2** all code is proven by a static trace (no unresolved jump) and the ROM is run in emulators to observe it (the share of instructions that ran is measured, not required to be 100 %); **L3** every routine and asset has a name with its evidence; **L4** RAM variables and constants are named in the source; **L5** a source tree that can be built and edited; **L6** full understanding: comments, texts decoded, names validated.

| ROM | Folder | L0 | L1 | L2 | L3 | L4 | L5 | L6 |
|---|---|---|---|---|---|---|---|---|
| Pocket Camera (Japan) (Rev A) (SGB Enhanced) | [`roms/jp_rev_a/`](roms/jp_rev_a/) | done | done | done | done | done | done | done |
| Game Boy Camera (USA, Europe) (SGB Enhanced) | [`roms/us_eu/`](roms/us_eu/) | done | done | done | done | done | done | done |
| Game Boy Camera Gold (USA) (SGB Enhanced) | [`roms/gold/`](roms/gold/) | done | done | done | done | done | done | done |
| Pocket Camera (Hello Kitty) (prototype) | [`roms/hello_kitty/`](roms/hello_kitty/) | done | done | done | done | done | done | done |
| Pocket Camera Prototype (Japan) ("DEBAGAME") | [`roms/prototype_debagame/`](roms/prototype_debagame/) | done | done | done | done | done | done | done |

**The ROMs' hashes** (the files the trees rebuild byte-exact):

Pocket Camera (Japan) (Rev A) (SGB Enhanced):
- SHA-256 `b179a1db02e540547f0ac78b09ebc4085a84f806a97857bc863d5ac41f07a9a2`
- md5 `fdcfe686cf4df461e870b6e53b2b5a8b`

Game Boy Camera (USA, Europe) (SGB Enhanced):
- SHA-256 `d4d4338bed6938a7aa3c1788bd8a870a954c3676fdc4829b8fb410f4e39ac900`
- md5 `42d2f65e2549be9d1d126a6828b5d1c1`

Game Boy Camera Gold (USA) (SGB Enhanced):
- SHA-256 `b772951adf58dff025e05722c2aa179e0c874b7cb0b844c5cda44f6194df6299`
- md5 `b2999cfb6dacb439f501a71f30f91762`

Pocket Camera (Hello Kitty) (prototype):
- SHA-256 `fa4253a45037bcf5d09fb9f99c432fd70dee6db9f9cb024dcd5bd36fcf3d1df3`
- md5 `0a323bddc4f0159cea76cf44ed0c1a3c`

Pocket Camera Prototype (Japan) ("DEBAGAME"), as dumped:
- SHA-256 `e65d758628f46109cafb579295c4baefc5c8377ee138879fe7a7d73a17f7aa68`
- md5 `19b50a5f67ef4f0d015e7d813370756e`

Pocket Camera Prototype (Japan) ("DEBAGAME"), the header-patched copy for BGB:
- SHA-256 `d2eee064c439f9dd4df10ae0c8b28e7e24e1313ed7a4eea518d1e590f3726516`
- md5 `1d8097de3497db8b182bcd2a984b6063`

**The purpose of this project is not to make alternative Game Boy Camera roms as best open source alternatives yet exist, but to understand finely a piece of video game history and reveal definitively all the possible secrets buried into the code.**

This project so proposes a disassembly of the Game Boy Camera / Pocket Camera ROMs. The Japanese Rev A ROM is disassembled first; the international, Gold, Hello Kitty and prototype ROMs follow with the same tools. Work in progress, stay tuned.

The work is produced by AI (Claude). It comes from reading the code and running it in emulators (BGB and the project's own core), and it is checked on real hardware.

* **Addresses.** `BB:AAAA` (as `07:4A8B`) is the ROM bank `BB` and the CPU address `AAAA` at which that bank is seen: `0x4000-0x7FFF` for banks 1 and up, `0x0000-0x3FFF` for bank 0. The file offset is `BB × 0x4000 + AAAA − 0x4000` (bank 0: `AAAA`).
* **Evidence tags.** **C** = confirmed in code, in BGB or on real hardware; a C names its source (code, core, BGB or hardware, and "forced" when a run was forced). **I** = inferred. **?** = open.
* **Contributing.** The rules are in [CONTRIBUTING.md](CONTRIBUTING.md).


## Contents

| Path | What it is |
|---|---|
| [`docs/`](docs/) | the project notes: the four pages of what each ROM holds (linked above), then one file per section (memory maps, SRAM, boot, sensor, link cable, printing, coverage, TCRF, menus and the international ROM), mapped by [`docs/index.md`](docs/index.md) |
| [`docs/unused_and_trivia.md`](docs/unused_and_trivia.md) | **Unused content and trivia**, ROM by ROM: the sheet of the assets the build never shows, the highlights among them, and the hidden screens, button combinations and codes, each checked in the code or in BGB |
| [`docs/19_sensor_guide.md`](docs/19_sensor_guide.md) | **The sensor guide**: what the camera does with its M64282FP sensor (factory calibration, sanity check, boot re-calibration, auto-exposure, dither matrix) and how to do the same in GBDK-2020, with C code for every step |
| [`docs/22_link_guide.md`](docs/22_link_guide.md) | **The image exchange guide**: how two cameras exchange a photo over the Game Link Cable, and how to give a photo to a camera or take one from it in GBDK-2020, with C code for every step, tested against the ROM |
| [`docs/23_sram_checksums.md`](docs/23_sram_checksums.md) | **The save checksums in a nutshell**: what each checksum of the SRAM covers, how to compute it, where its echo is, and what the camera does and loses when it is wrong |
| [`docs/ram_tables_retail.md`](docs/ram_tables_retail.md) | **The memory tables**: every byte of the save and of the work memory by increasing address, in plain words, with the list of the areas never touched. One page for the Japanese, International and Gold ROMs, one for [Hello Kitty](docs/ram_tables_hello_kitty.md), one for [DEBAGAME](docs/ram_tables_debagame.md) |
| [`docs/21_pandocs_crosscheck.md`](docs/21_pandocs_crosscheck.md) | **Crosschecking with Pan Docs (gbdev)**: every claim of the project checked against [Pan Docs](https://gbdev.io/pandocs/) (camera, printer, link): where they agree, what the project corrected, and where the project's evidence differs from Pan Docs |
| [`tools/`](tools/) | the pipeline: static tracer, symbol-file builder, source generator, RAM / constant / state / charmap generators, comment layers, doubts list, consistency checker |
| [`sensor/`](sensor/) | the sensor: calibration saves, BGB sensor recordings, bus recordings of two real cameras with their raw logic-analyser captures (`recordings/`, docs §18.16) |
| [`link_protocol/`](link_protocol/) | the Game Link Cable: logic-analyser captures of real Game Boys (`real_datalogs/`: two cameras, a camera and a printer; docs §14.10, §17.11) and byte logs between two emulated cameras (`sniff_logs/`) |
| [`coverage/`](coverage/) | the project's own emulator core, fuzzer and coverage results |
| [`tcrf_check/`](tcrf_check/) | the checklist of what the TCRF pages document, the pictures that answer its rows, the picture-matching tools |
| [`source/`](source/) | source material: source pack, Spriters Resource sheets, the cameras' SRAM summary |
| [`research/`](research/) | side research beside the disassembly: [`Glitch_festival/`](research/Glitch_festival/) (glitches and crashes triggered by a save) and [`ROM_Chip_decapping/`](research/ROM_Chip_decapping/) (die photos of an MX23C8004 mask ROM, and the prototype ROM drawn on its cell layout) |
| [`ROADMAP.md`](ROADMAP.md) | what is left for each ROM |
| [`HOWTO_NEW_ROM.md`](HOWTO_NEW_ROM.md), [`skills/`](skills/) | the method (levels L0-L6) for the next ROM |
| [`CLAUDE.md`](CLAUDE.md) | working rules for the AI sessions |

## Building

The international ROM: `make TREE=us_eu check` builds `build/us_eu/gbcam_us.gb` from `roms/us_eu/src/` (md5 `42d2f65e2549be9d1d126a6828b5d1c1`; docs §1.5).
The prototype: `make TREE=prototype_debagame check` builds `build/prototype_debagame/pocketcamera_proto.gb` from `roms/prototype_debagame/src/` (md5 `19b50a5f67ef4f0d015e7d813370756e`, the image as dumped: the build skips rgbfix).

Hello Kitty: `make TREE=hello_kitty check` builds `build/hello_kitty/pocketcamera_kitty.gb` from `roms/hello_kitty/src/` (md5 `0a323bddc4f0159cea76cf44ed0c1a3c`).

### Japanese Rev A

From the source tree (rgbds 1.0.4 in `PATH`, or `RGBDS=/path/to/rgbds/`):

```bash
make check                       # build/jp_rev_a/pocketcamera_jp.gb, md5 fdcfe686cf4df461e870b6e53b2b5a8b
```

`roms/jp_rev_a/src/` holds 64 bank files, 897 `INCBIN` files (674,996 bytes; 494 tile blocks as PNG), 4,923 label notes, 837 far pointers written as labels (13 left as numbers) (docs §1.4), and uses the macros of `macros.inc` (far copies and calls, far pointer rows, states, sound requests, screen on / off, `REPT`). Its ROM addresses are labels, so code and data can move: `tools/relocation_test.py` moved 29 banks, rebuilt and replayed 2,835 corpus entries with no difference but one read the original program makes past its font (docs §1.4). It is generated: `make source ROM=pocketcamera_jp.gb` rewrites it from the tables of `roms/jp_rev_a/disasm/` (and overwrites hand edits).

The listing the tree comes from, by hand. Tools: [mgbdis](https://github.com/mattcurrie/mgbdis) master (commit 95d951a) and rgbds 1.0.4. mgbdis reads `<rom basename>.sym` beside the ROM.

```bash
mkdir build && cp pocketcamera_jp.gb roms/jp_rev_a/pocketcamera_jp.sym build/
python3 mgbdis.py build/pocketcamera_jp.gb --output-dir build/disasm --print-hex
python3 tools/sym_fix.py build/disasm --tables --const --rom build/pocketcamera_jp.gb
cd build/disasm && make          # rgbasm -> rgblink -> rgbfix
md5sum game.gb                   # fdcfe686cf4df461e870b6e53b2b5a8b
```

`sym_fix.py --const` writes the RAM names, the hardware, mode, state and sound constants and the character map into the listing (docs §1.1, §2.13, §2.14). After editing a table of `roms/jp_rev_a/disasm/`, rebuild the symbol file with `python3 tools/sym_build.py ROM` and run the full command of `CONTRIBUTING.md`, "Before every commit" (0 failures; it includes four byte-exact rebuilds plus the source tree), then `make source ROM=ROM`.

## Details

Details and counts: [`docs/01_toolchain_and_status.md`](docs/01_toolchain_and_status.md) and [`roms/jp_rev_a/`](roms/jp_rev_a/). The overview of the findings (the ROM maps, what was settled): [`docs/00_overview.md`](docs/00_overview.md).

## Sources

Every public source the project used since the start, in one place, grouped by author; what was taken from each, in a few words. Nothing here outranks the ROM: what a source says and the ROM cannot confirm is tagged **I** or **?**, never **C**.

**Raphaël Boichot (the owner)**
- [Play-with-the-Game-Boy-Camera-Mitsubishi-M64282FP-sensor](https://github.com/Raphael-Boichot/Play-with-the-Game-Boy-Camera-Mitsubishi-M64282FP-sensor): bus-analyser recordings of two real cameras and calibration saves (§18.4-18.6, §18.13); the raw captures of camera 1's sensor bus and the logic-analyser captures of the link port, a photo exchange between two real cameras and print jobs on a real printer, added to this repository  (§14.10, §17.11, §18.16).
- [Mitsubishi-M64282FP-dashcam](https://github.com/Raphael-Boichot/Mitsubishi-M64282FP-dashcam), its bibliography: the [M64282FP datasheet](https://github.com/Raphael-Boichot/Mitsubishi-M64282FP-dashcam/blob/main/Docs%20and%20research/Bibliography/Mitsubishi%20Integrated%20Circuit%20M64282FP%20Image%20Sensor.pdf) (register names and bits, §18) and the Japanese M64283FP datasheet (the light-response curves of the sensor model, §19.12).
- [Game-Boy-Printer-disassembly](https://github.com/Raphael-Boichot/Game-Boy-Printer-disassembly): the printer firmware's protocol, limits and timing (§17.10, §21.3).
- [Inject-pictures-in-your-Game-Boy-Camera-saves](https://github.com/Raphael-Boichot/Inject-pictures-in-your-Game-Boy-Camera-saves): the SRAM map that was the starting point of docs §3 (its facts not traced in the code are the rows tagged **B**), the image-tag checksum scheme (§6), the structure of the Hello Kitty save ([`roms/hello_kitty/`](roms/hello_kitty/README.md)), and `Data_injector.m` / `checksum.m`, ported for the unlocking saves (`tools/make_unlocked_saves.py`).

**The Cutting Room Floor** (community wiki)
- [Game Boy Camera](https://tcrf.net/Game_Boy_Camera), revision [1968673](https://tcrf.net/index.php?title=Game_Boy_Camera&oldid=1968673): the list of unused and hidden content behind the TCRF checklist (§15, §16.24, §16.29).
- [Game Boy Camera/Regional Differences](https://tcrf.net/Game_Boy_Camera/Regional_Differences), revision [1846909](https://tcrf.net/index.php?title=Game_Boy_Camera/Regional_Differences&oldid=1846909): the differences between the Japanese and international builds (§15).

**gbdev community**
- [Pan Docs](https://gbdev.io/pandocs/) ([Camera](https://gbdev.io/pandocs/Gameboy_Camera.html), [Printer](https://gbdev.io/pandocs/Gameboy_Printer.html), [SGB borders](https://gbdev.io/pandocs/SGB_Command_Border.html)): the `0xA000` register and the SGB border layout; the whole of it cross-checked (§21).
- rgbds 1.0.4 (`rgbasm`, `rgblink`, `rgbfix`): the assembler of every byte-exact rebuild (§1.1).

**Other authors**
- AntonioND, [gbcam-rev-engineer](https://github.com/AntonioND/gbcam-rev-engineer): measurements of the sensor registers, the P/M bits of `0xA000` (§18.9).
- [Andreas Hahne](https://github.com/HerrZatacke) (HerrZatacke): the sensor sniffing and the explanation of the dither matrix; [dither-pattern-gen](https://github.com/HerrZatacke/dither-pattern-gen) (`master` b153952): the dither-matrix cell order (§18.12).
- [Cristofer Cruz](https://github.com/cristofercruz): the saves of Japanese cameras from a seller's box, so new and out of the factory (undisclosed at his request, but very precious for the disassembly and heavily analysed: §3, §11); [gb-camera-frames](https://github.com/cristofercruz/gb-camera-frames): the frame and wild-frame layout constants (§16.23).
- Jonathan Traynor, "Secrets of the Pocket Camera" (jofamo.com, [Wayback copy of 2025-09-27](https://web.archive.org/web/20250927101352/https://www.jofamo.com/blog/secrets-of-the-pocket-camera)): claims on the Album B pictures, BGM 04, the P.VOICE and the character table (§16.27).
- FunkyLizard, [Game Boy Camera - Menu Guide](https://gamefaqs.gamespot.com/gameboy/564359-game-boy-camera/map/63-menu-guide) (GameFAQs): a second reading of the menu tree (§16.11).
- Vas Crabb, MAME `src/devices/bus/gameboy/camera.cpp`: the MAC-GBD window and a simple sensor model (§9, §18.12).
- Matt Currie, [mgbdis](https://github.com/mattcurrie/mgbdis) (commit 95d951a): the disassembler (§1.1).
- beware, [BGB](https://bgb.bircd.org/) 1.5.x: the emulator behind every "BGB" check (§16.6, §17).
- Yuko Sasaki for help in Japanese cryptic pun translations

**Nintendo and community references**
- The Funtography guide ([Internet Archive](https://archive.org/details/nintendofuntographyguide), 1998, Nintendo Power): menu names and the five flowcharts (§16).
- [GameFAQs cheats](https://gamefaqs.gamespot.com/gameboy/564359-game-boy-camera/cheats) and [FAQs](https://gamefaqs.gamespot.com/gameboy/564359-game-boy-camera/faqs): the cheat and secret list, each line tried in BGB (§16.18).
- [The Spriters Resource, Game Boy Camera](https://www.spriters-resource.com/game_boy_gbc/gameboycamera/): 16 sheets matched tile by tile against the ROM (§1.1.1, §16.13).
- [Nintendo Wiki (Fandom), Totaka's Song](https://nintendo.fandom.com/wiki/Totaka%27s_Song): the tune of the "no blank frames" screen (§16.20).
- [Nookipedia, Totaka's Song](https://nookipedia.com/wiki/Totaka%27s_Song): the sheet music the ROM's tune is compared with (§16.20).
- [みんなで決めるゲーム音楽ベスト100まとめwiki, ポケットカメラ](https://w.atwiki.jp/gamemusicbest100/pages/6150.html): composers and a track list, matched against the song table (§16.37).

## Acknowledgements

- Everyone in the Game Boy community who made this project possible: every author of the Sources above (listed there once, with what the project owes them) and, among others, Jeff Frohwein (the starting point) and Rabidrodent (a full set of the assets, used for validation). List to be continued.

![](/Datalogging_sensor_protocol.jpg)

Datalogging the sensor protocol, yet in 2022 (Credit: Raphaël BOICHOT)
