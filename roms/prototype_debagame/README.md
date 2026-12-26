# Pocket Camera Prototype (Japan)

MD5 `19b50a5f67ef4f0d015e7d813370756e` as dumped (`1d8097de3497db8b182bcd2a984b6063`: the header-patched copy for BGB, see "Two images" below). An early leaked development ROM: a test program for the camera cartridge hardware rather than an early camera program (I, from its screens). Its header title is blank; its title screen reads デバガメテスター ("Debagame Tester"), SECOND IMPACT, Ver10.24, 1997 Nintendo R&E Dept. (C, BGB), and its menu offers SRAM, bank and protect tests, a movie test, a gallery and a link (COM) entry. The development paths `C:\DEBAGAME\TOOL` and `C:\DEBAGAME\ISD` left in the ROM (file offsets `0x6B382`, `0xF50FF`, `0xF6322`) carry the same name, and SECOND IMPACT matches the name of the dump, `GBD-IMPACT8M`. The code is bank `0x00` alone, with its data in banks `0x01`-`0x04`; the other 59 banks are what the development PC left in the image: older builds, their symbol tables and download streams, source text, PC memory and unused pictures. TCRF documents it ([Proto:Game Boy Camera](https://tcrf.net/index.php?title=Proto:Game_Boy_Camera&oldid=1982808), with two of the source listings). The ROM is not in the repository (supplied outside it).

![What each byte of the early prototype ROM is](proto_rom_layout_map.png)

## Levels

| Level | Status | Evidence |
|---|---|---|
| L0 | done | `intake/intake_roundtrip.txt`: mgbdis `95d951a` with no symbol file + rgbasm / rgblink 1.0.4 rebuild md5 `19b50a5f67ef4f0d015e7d813370756e`, **without rgbfix** |
| L1 | done | `pocketcamera_proto.sym` types every byte (`tools/sym_build.py` finds no hole or overlap); the mgbdis rebuild with it is byte-exact, without rgbfix (the checker's `proto` lines) |
| L2 | done | 0 indirect sites unresolved; `trace/observed_proto.md` (core runs), every `GAME_SEQ` reached in the core reached again in BGB (`trace/bgb_game_seq_proto.csv`); every never-run piece with a verdict (`trace/red_verdicts_proto.csv`) |
| L3 | done | `disasm/sym_names_proto.csv`: every routine entry (131 of 131) and every block the code loads or reads named, the leftovers named by what they are (tag I, final: `disasm/sym_settled_unused_proto.csv`), <!--f:proto.doubts-->0 doubts (`disasm/sym_unconclusive_proto.md`) |
| L4 | done | `disasm/ram_names_proto.csv` (163 addresses, WRAM 143, HRAM 20; C 126, I 37), `wram/` (982 access sites on 180 addresses), `sram/` (83 sites), the 14 `SEQ_*` constants of `wGAME_SEQ` (`disasm/const_names_proto.csv`); 0 raw `ld` / `ldh` RAM operand in `src/` |
| L5 | done | `src/` (`tools/make_source.py --tree prototype_debagame`: 64 banks, 324 INCBIN files, 39 tile blocks as PNG); `make TREE=prototype_debagame check` builds the image as dumped, without rgbfix; relocation tested on the 24 banks that can move |
| L6 | done | the menu font's character set and every screen text (`disasm/charset_proto.csv`, `assets/screen_text_proto.csv`); the order of the older builds (`disasm/build_history_proto.csv`); its decoded texts checked against its own table (`tools/text_check.py`, docs §16.27); every routine of the source tree has its comment (<!--f:proto.comments.header-->189 headers), and the steps of every longer routine are commented (<!--f:proto.comments.step-->394 step comments; docs §1.4) |

| Path | What it is |
|---|---|
| `pocketcamera_proto.sym`, `pocketcamera_proto_ram.sym` | the symbol file (generated; never edit it) and the RAM names as a symbol file |
| `src/` | the buildable source (L5) |
| `disasm/` | names (merged by `tools/proto_names.py` from `layers/`: hand names only in `layers/sym_names_proto_hand.csv`, each with its reason), types, the two old symbol tables (`leftover_symtab_proto.csv`, `leftover_symtab_mem_proto.csv`), the old-build matches (`match_old_proto.csv`, `oldbuilds_proto.csv`, `printer_lib_proto.csv`, `build_history_proto.csv`), the doubts and settled lists, RAM names, constants, the charset |
| `trace/` | the trace and its hand input `extra_roots_proto.json` (jump tables, resolved sites, each with a reason), the runs (`cov_proto_runs.npz`, the key histories in `runs/`), the BGB results (`bgb_game_seq_proto.csv`, `menu_paths_proto.csv`, `aging_bgb_proto.csv`, `aging_patterns_bgb_proto.csv`, `bgb_tiles_proto.csv`, `red_bgb_hits_proto.csv`), the never-run tables |
| `assets/` | copy sites, the unused tables (`unused_proto.csv`, `never_reached_proto.csv`), the text sections, PC-memory strings, the download streams, the two arrays, the TCRF source ranges, the reconstructed pictures |
| `screens/` | BGB captures of the screens, the forced maps, the old title screens, the arrays drawn |
| `wram/`, `sram/`, `intake/` | RAM access tables; L0 header, per-bank comparison, round trip |
| [memory tables](../../docs/ram_tables_debagame.md) | every byte of the save and of the work memory, by address, in plain words |

Pipelines and commands: [`SETUP.md`](../../SETUP.md) (the prototype items); `tools/regen.py --proto` reruns them. Engine notes: the docstring of `tools/proto_trace.py`.

## Two images: as dumped, and patched for BGB

The rule: **the patched copy for BGB, the image as dumped for everything else** (the disassembly, the round trip, the trace, the core, every script). `tools/setup_env.sh` installs both.

| Installed as | Supplied file | md5 | Use |
|---|---|---|---|
| `pocketcamera_proto.gb` | `GBD-IMPACT8M.gb` | `19b50a5f67ef4f0d015e7d813370756e` | as dumped from the cartridge: the disassembly target |
| `pocketcamera_proto_bgb.gb` (`proto_bgb.gb`) | `GBD-IMPACT8M_FIX.gb` (= `Pocket Camera Prototype Japan.gb`) | `1d8097de3497db8b182bcd2a984b6063` | BGB runs only (BGB refuses the header as dumped) |

The two differ in six header bytes (C): `0x0147` cartridge type `0x01` (MBC1) / `0xFC` (Pocket Camera), `0x0148` ROM size `0x03` (256 KB) / `0x05` (1 MB), `0x0149` RAM size `0x00` / `0x04` (128 KB), `0x014D` header checksum `0x4C` / `0x4B`, `0x014E-0x014F` global checksum `0x0000` / `0x6245`. Both header checksums are right for their header; the global checksum is not filled in the image as dumped (its bytes sum to `0x6145`). The header as dumped describes a plain 256 KB MBC1 cartridge without RAM, which this image is not: probably values never updated during development (I). The test functions also write `0x01` to `0x6000` before using SRAM, which the camera mapper does not need and which selects the RAM banking mode on an MBC1 board (I: the tester was written for an MBC1-style development board). **Round trip:** the standard mgbdis Makefile ends with `rgbfix -v -p 255`, which changes four header bytes (`0x0148` and the three checksum bytes); linking without rgbfix rebuilds the image as dumped (`tools/rom_intake.py --no-rgbfix`), and every build of this ROM skips rgbfix. The BGB copy rebuilds with the standard Makefile.

## The program

* **The running program is bank `0x00` alone (C, static trace).** From the entry and the four interrupt vectors: 7,915 instructions, 12,893 bytes of proven code, all in bank `0x00`, 0 indirect sites left unresolved (`trace/trace_proto_unresolved.md`); no traced instruction calls or jumps into `0x4000-0x7FFF`. The eight hand entries of `trace/extra_roots_proto.json` are one jump table, the two bank writes of the self-test, the OAM DMA stub in HRAM and four call sites of two callees that select a bank without restoring it.
* **Engine (C).** No banked-call helper: every switch is inline (`ldh a,[$FFFD]; push af`, `ld a,N; ldh [$FFFD],a; ld [$2100],a`, the work, then the bank back). `rst $00` / `rst $08` restart at `0x0150` (`RESET`); `rst $28` is a jump table of words after the `rst` (unused); `rst $38` is the fill byte. The main loop (`00:01C8-01DD`) calls `00:01FE`, which dispatches on `GAME_SEQ` (`0xC0A0`) with a chain of `cp n` tests (14 cases, `0x00`-`0x0D`); `ImageCopy_Dispatch` (`00:380C`) masks A to 0-31 and jumps through `JumpTable_00_3822`. Two copy routines: `00:02B9` (HL, DE, BC; 50 calls in `assets/copy_sites_proto.csv`: 6 KB tile sets from `0x4001` of banks `0x01`-`0x03` (and `03:5A41`) and 576-byte screen maps after them) and `00:2EF5` (B pages of 256 bytes, unrolled: SRAM photo buffers to WRAM).
* **ROM self-test (C).** `BANK_TEST` (`00:06F5`) selects banks `0x01`-`0x3F` and compares the bytes at `0x4000` and `0x7FFF` with the bank number, so every bank starts and ends with its own number (126 bytes typed as data for this reason).
* **What the bytes are (L1).** Of the 1,048,576 bytes:
  * 12,893 bytes of proven code;
  * 101,786 bytes of leftover text in 49 blocks (the last byte of banks `0x24`-`0x27` is not counted: it is the number of the bank; `.text`: printable ASCII and Shift-JIS lines, half-width katakana included, ending in CR LF, outside the code and the copy sources);
  * 154,832 bytes of padding (runs of 16+ `0x00`, cut where a label falls inside, not counted inside the two arrays);
  * 686,489 bytes of data typed by a reason: copy sources, the symbol tables, the self-test bytes, the jump table, the DMA stub, the TCRF unused assets, the leftover copies and variants, and the two 381-column arrays (274,424 bytes);
  * 92,576 bytes of data on the default typing (the rest of the leftover banks, tables of bank `0x00`, tile sets nothing copies).

  Runs of printable bytes without a line end stay data on purpose: bank `0x00` has byte tables in the printable range (`00:17A1`, `00:1904`).
* **SRAM (C, code; BGB).** Bank 0 `0xA000-0xAFFF` the image buffer (`0xB000-0xBFFF` holds no picture); banks `0x01`-`0x0F` the picture store, picture n in bank n / 2 + 1 at `0xA000` or `0xB000` (confirmed in BGB, `tools/proto_bgb_picture_store.py`), and the test area of the SRAM tests.
* **Variables confirmed by the code (C).** `FLMCNT` (`0xFFAA`, the frame counter), `MAIN_AFURE` (`0xFFA9`, set by the main loop, read by the VBlank handler), `VBFLG` (`0xFF85`, set by the VBlank handler, awaited by the main loop), `BANK_BUF` (`0xFFFD`, the bank shadow), at the addresses the old symbol tables give.

## What the tester does

C, code, and BGB on the BGB copy from a blank SRAM (`tools/proto_bgb_scenarios.py`, `tools/proto_bgb_link.py`) unless said. Each TCRF item is a row of group D of `tcrf_check/TCRF_CHECKLIST.md`.

* **Screens (C, BGB; the runs reached `GAME_SEQ` `0x01` to `0x0D`).**
  * `0x01` title;
  * `0x02` MENU (SRAM TEST, BANK TEST, PROTECT TEST, MOVIE TEST, GALLERY, COM);
  * `0x03` BANK (`8M OK`, `4M NG`; bank `0x20` mapped at the end: the self-test ran);
  * `0x04` SRAM (VERIFY, WRITE, AGING, DUMP);
  * `0x05` DATA SELECT (fill patterns);
  * `0x06` MOVIE TEST (a live sensor picture with counters);
  * `0x07` AGING (with an ERROR box);
  * `0x08` DUMP (hex dump of SRAM bank 00);
  * `0x09` the sensor settings (dither, mode, edge, VREF, zero point, gain, offset, exposure, palette);
  * `0x0A` PROTECT;
  * `0x0B` COM (the exchanged number);
  * `0x0C` the picture save after A on MOVIE TEST (セーブする? "save?" Yes / No);
  * `0x0D` GALLERY (the photo number).

  The menu path to each: `trace/menu_paths_proto.csv`. The picture is the blank-SRAM run (a real save can show its photos). The screen tree is [`proto_screen_tree.png`](proto_screen_tree.png) ([Screens reached in BGB](../../docs/screens_bgb.md)).

  ![The screens of GAME_SEQ 0x01-0x0D, BGB](proto_game_seq_screens.png)

* **At power-on.** No key is read before the title (the only joypad reader is `INKEY`, `00:02E6`: held keys in `CNT1` `0xFF80`, new in `TRG1` `0xFF81`; A, B, Select, Start in bits 0-3, Right, Left, Up, Down in bits 4-7); 41 power-on holds in the core end as a plain boot, so there is no boot menu reached by keys. A + B + Select + Start restarts the program at any time (`00:01C7`, `jp $0150`). The title leaves on A, B, Select or Start, not on a direction.
* **Every key the program tests (C, code; 21 reads of `CNT1` / `TRG1`).** Beyond the menus (Up / Down / A / B):

| screen | key | effect | in TCRF |
|---|---|---|---|
| MOVIE TEST | Select | next image-copy ("trick lens") mode, `BUNKATU_MODE` `0xC167`, `0x00`-`0x1F` | yes |
| MOVIE TEST | Left / Right held | `CONTRAST` (`0xC165`, `0x01`-`0x83`): `SET_DITH_MATRIX` rebuilds the 48 thresholds, `CONTRAST_HYOUJI` shows it | as "offset" |
| MOVIE TEST | Up / Down held | `AKARUSA` (`0xC164`, brightness target of the exposure loop, `0x00`-`0xA8` by 2), shown by `AKARUSA_HYOUJI` | no |
| MOVIE TEST | A held | take a picture: the save screen (`GAME_SEQ` `0x0C`, slot 00-29) | yes |
| MOVIE TEST | B | when the copy mode has bit 0 set, clears that bit (I: back to the moving picture); otherwise back to the menu | partly |
| MOVIE TEST | Start | settings (`GAME_SEQ` `0x09`) | yes |
| settings | Left / Right, Up / Down held | repeat every 4 frames after a first delay (Left / Right on three rows only); B or Start leaves; no Select on this screen | partly |
| GALLERY | Up / Down held | next / previous photo, 00-29, every frame while held | yes |
| GALLERY | B held | back to the menu (the photo number moves on by one first) | no |
| COM | A | start the exchange (this unit becomes the master) | yes |

* **The settings rows.** The cursor goes `0x15`, `0x25`, `0x35`, then jumps to `0x95` (PALETTE) and back (`00:14F0`, `00:150C`): the rows GAIN, OFFSET and CHG are shown for reference and never selected, so their Right / Left code never runs (unreachable, below).
* **BANK TEST: 8M OK, 4M NG is the right answer (C, code).** `TEST4M` (`00:0737`) repeats the self-test expecting the bank number AND `0x1F` (banks `0x20`-`0x3F` repeating `0x00`-`0x1F`, as on a 4-Mbit ROM): on this 8-Mbit cartridge the first test passes and the second fails, as TCRF's screenshot and BGB show.
* **PROTECT is the SRAM write protection (C, code and BGB).** Only two places write the SRAM enable register: `OFF_TEST` writes `0x0A` (writes on), `ON_TEST` `0x00` (writes off), and `PICT_SAVE_GO` brackets each picture save with the same two writes; `PROT_TEST` inverts the first and last byte of each of the 16 banks and checks whether the write took. This answers TCRF's question "what is this protecting?": the whole SRAM, through the mapper's RAM enable.
* **The aging test can be prepared on the cartridge itself (C, BGB, `trace/aging_bgb_proto.csv`).** AGING (`SRAM_AGING`, once a pass of the main loop) writes the pattern chosen on DATA SELECT to all 16 banks of `0xA000-0xBFFF`, reads it back, adds 1 to COUNT (`0xC0DA`), fills the SRAM with `0x5A` and starts again; the first wrong byte stops it and shows its bank, address, expected and read values (`AGING_ERROR`, `0xC0DC-0xC0E1`). Neither AGING nor WRITE enables the SRAM: on a protected cartridge AGING stops at once (BGB: ERROR `00:A000 55->00`, COUNT 0000). So no external flasher is needed (the Inject-pictures notes ask how the patterns could be made on board): **PROTECT TEST > OFF, then SRAM TEST > AGING** (BGB: COUNT 0007 after about 10 s).
* **Choosing and switching the aging pattern (C, code and BGB, `trace/aging_patterns_bgb_proto.csv`).** (1) Once per power-on: MENU > PROTECT TEST > OFF, then B. (2) MENU > SRAM TEST > AGING opens DATA SELECT. (3) Up / Down move the cursor over the five rows, wrapping. (4) A starts AGING with that row: the cursor's height goes to `R0` (`0xFF88`) and AGING picks its pattern from it at every cycle; entering AGING (`MK_SRAM_AGING`, `00:0AF4-0B00`) clears COUNT and the error flag. (5) To change pattern, **hold** B on the AGING screen until DATA SELECT comes back (the keys are read once a pass of the main loop, `INKEY` has one caller, `00:01C4`, and a whole aging cycle runs inside one pass, so a short press is not seen); DATA SELECT keeps the cursor.

| row | `R0` | written at every cycle | in BGB after about 10 s: bank 0 begins with | COUNT |
|---|---|---|---|---|
| DECREMENT | `0x35` | a 16-bit counter from `0x55AA` down, high byte first, through all 16 banks (`AGE_DEC`) | `55 AA 55 A9 55 A8 55 A7` | 4 |
| 00,00,FF,FF | `0x45` | `00 00 FF FF` repeated (`Aging_FillSram`, B = `0x00`, C = `0xFF`) | `00 00 FF FF 00 00 FF FF` | 7 |
| 55,55,AA,AA | `0x55` | `55 55 AA AA` repeated | `55 55 AA AA 55 55 AA AA` | 7 |
| ALL 00 | `0x65` | `0x00` everywhere | `00 00 00 00 00 00 00 00` | 7 |
| ALL FF | `0x75` | `0xFF` everywhere | `FF FF FF FF FF FF FF FF` | 7 |

  The patterns are the data `PAT_DEC`, `PAT_0F`, `PAT_5A`, `PAT_00`, `PAT_FF`; the aging code reads no other ROM table.
* **COM, the link test (C, code and two linked BGB instances).** On entering COM (`MAKE_EMI`) a unit loads `0xFE` in the serial data register and waits on the partner's clock; A (`N_KEY_INPUT`) sends `0x00` on its own clock. The serial interrupt (`SIO_INT`, `00:034B`; IE = `0x09` from boot, `0x01` at `00:0F5C`, `00:12EA`, `00:1DC9`, `00:1EB9`) settles the roles from the first byte received: `0xFE` makes the unit the master (`0xC0D7` = 2), `0x00` the follower (1). Then each unit shows the byte received (`0xC0DD`, two hex digits in sprites) and sends it back plus one, the master starting one transfer a frame: both screens count 00-FF in a loop (as TCRF says); no data, no checksum, no end. Both units must already be on COM: a partner left on the menu leaves the other unit a follower waiting for a master that never comes.
* **Dither matrices (C, code; names from the old symbol table `0x2A`).** `SET_DITH_MATRIX` (`00:3447`) builds the 48 thresholds from two inputs:
  * a contrast row (`CONTRAST_ROWS`, `00:3862`: 131 rows of three bases and three widths, chosen by `CONTRAST` 1-131);
  * a 4 x 4 order pattern (`00:3C9A`, 16 bytes each, chosen by the ディザ setting, `0xC0E9`). There are 12 patterns, TCRF's 1-11 and OFF: 0 `NO_DITHER_PAT` (all 8), 1 `BAYER_PAT` (the retail Bayer order, transposed, docs §18.14), 2 `HARF_PAT`, 3 `SCREW_PAT`, 4 `SCREW2_PAT`, 5 `TYUUKAN_PAT`, 6 `CONCENT_PAT`, then five test shapes (7-11).

  The retail camera has three order variants (docs §18.12).
* **The copy modes are the retail lens effects (C, code).** `GET_A_IMMAGE` hands `BUNKATU_MODE` to `ImageCopy_Dispatch` (`ImageCopy_ModeTable`, 14 entries used). Modes 0-12 set up the same source, destination and tables as the retail effect slot of the same number (docs §16.28):
  * 0 plain;
  * 1-4 the mirrors (bit-reverse table, page `0x42`);
  * 5 and 6 the double-height and double-width stretches, from a band one tile earlier than retail (`0xA300` / `0xA040` for `0xA400` / `0xA140`);
  * 7 the zoom;
  * 8 the half-size picture 2 x 2;
  * 9-12 the half-size picture in one quarter.

  The prototype's routines are unrolled where the retail ones loop: the retail lens effects were written for this tester first. Their tables are bank `0x04`'s five 256-byte tables (`BitCount_Table` `04:4100`, `BitReverse_Table`, `BitDoubleHigh_Table`, `BitDouble_Table`, `HalfBits_Table`), each formula checked on all 256 bytes.
* **The sensor code.** A linear offset search until a whole 8 x 8 tile in the middle of the picture is black, one register set, an exposure floor of `0x21` (docs §18.14, §19.9); the running copy is compiled in bank 0 (`CHECK_BLACK` at `00:37B8`, `BIT_COUNT` at `00:342E`: popcount(byte) + 2 x popcount(next byte), as the source text describes).

## Text (L6)

The menu screens load `Gfx_01_4001_FNTOOE1` (title, menu) or `Gfx_02_4001_FNTOOE2` (test screens) to `0x8000`, and a 20 x 18 map, LCDC in `0x8800` mode. Codes `0x80-0xFF` are a font shared by both sets; codes `0x00-0x7F` are a picture of each screen.

* **The charset.** [`disasm/charset_proto.csv`](disasm/charset_proto.csv) (`tools/proto_text.py`, 77 codes, each glyph read by eye, I):
  * `0`-`F` at `0x80-0x8F`, capitals at `0xC1-0xDA` (ASCII + `0x80`);
  * `V`, `er` and 14 signs at `0x90-0x9F`, space `0xA0`, arrow `0xA1`, window frame `0xA2-0xA9`, grey `0xAA`, comma `0xAB`;
  * (`FNTOOE2` only) `○ × →` at `0xAC-0xAE`, and a large `○` / `×` at `0xB0-0xB3`.
* **Every map this build copies decodes into the text of its BGB screenshot** ([`assets/screen_text_proto.csv`](assets/screen_text_proto.csv), 42 rows; C, BGB):
  * the title: `Ver10.24`, `PUSH ANY BUTTON`, the logo, and a picture strip `1997 Nintendo R&E Dept.` whose `E` reads R&E. R&E is Nintendo Research & Engineering, the handheld hardware department founded in 1996 ([Wikipedia](https://en.wikipedia.org/wiki/Nintendo_Research_%26_Engineering); I for the meaning);
  * the menus and test screens;
  * the one text table read by code: the five aging pattern names at `PAT_DEC` (`00:0B0A`, copied by `PAT_SET`).
* **Words as pictures.** The settings screen (`Gfx_03_5A41_CONF2`: `MODE`, `ゼロ点`, `オフセット`, `二次元エッジ強調` ...) and the save dialog (sprites of word tiles of `FNTOOE3`: `セーブする?`, `Yes`, `No`, `何ばんに?`, `セーブしました!`) draw words as pictures.
* **The three bank-`0x03` maps this build never copies**, drawn in BGB by its own loader with one operand patched ([`screens/forced_bg_maps_proto.png`](screens/forced_bg_maps_proto.png); C, forced): `BG_F_SCR` lays out every tile of the settings set, `BG_EDIT` three framed boxes of 11 x 7 cells, `BG_EDITW` a block of 36 tiles.

## Names (L3)

<!--f:proto.names-->1921 names (C <!--f:proto.names.C-->846 / I <!--f:proto.names.I-->1075 / ? <!--f:proto.names.Q-->0), merged by `tools/proto_names.py`; <!--f:proto.leftovers.I-->1074 of the I are leftovers, and <!--f:proto.leftovers.C-->468 more leftovers are tagged C (the older builds' routines and data placed by a symbol table). The naming follows the Japanese ROM: routines keep the developers' names, an asset carries the Japanese kind prefix, its own address and the developers' name (`Gfx_01_4001_FNTOOE1`, `Map_01_5801_TITLE1`). All 131 routine entries of the trace are named.

* **The developers' names (C).** The ROM holds two binary symbol tables of older builds (bank `0x2A`, file `0xA8B7F`, 674 records; bank `0x35`, `0xD4A91`, 705 records; sorted by name from `ABORTFLAG` to `ZERO0`; a record is a length byte, the name, a kind byte (`0x10` label, `0x18` EQU, `0x00` `REM`), a byte 0-6 and a little-endian value: [`disasm/leftover_symtab_proto.csv`](disasm/leftover_symtab_proto.csv)). Their code addresses differ from each other and from this build (under 2 % are a call target here); their HRAM, I/O, constants and banked labels agree, and 98 of 283 WRAM names. `tools/proto_match_old.py` finds each old routine in this build's code with its 16-bit operands masked (216 of 470 labels at exactly one place, `disasm/match_old_proto.csv`; C from 16 bytes, the 23 shorter ones read in the code); the data labels found by their bytes name the aging patterns, the dither patterns, `CHG_TIME_TBL_U` / `_D`, the settings texts, the save texts `SAVE_SURU` (セーブする), `NANBANNI` (何番に), `SAVESIMASITA` and `DMADATA`. `BIT_COUNT`, `NO_DITHER_PAT` and `MODE0` are placed by position in table `0x2A`; `00:177E` keeps `PUT_DITH_PAT`, the name both tables give. The names are romanised Japanese: `GAME_TITL`, `KAO_ANIME` (顔, face), `WANKO` (the dog on the title), `AKARUSA_HYOUJI` (明るさ表示, brightness display), `BUNKATU_HYOUJI` (分割表示, split display), `N_TU_SIN` (通信, link).
* **Assets.** 14 banked labels of the tables fall on blocks this build copies (the tile sets `FNTOOE1`-`3`, `CONF2`, the maps `TITLE1`, `MENU1`, `BG_BANK`, `BGSRAM1` ... `BG_CONF`; C). `BG_F_SCR`, `BG_EDIT`, `BG_EDITW` (bank `0x03`) are `Map_BB_AAAA_<name>` (I, shown forced above), `PROGRAM` (`02:6581`) `Unused_PROGRAM_Gfx` (128 tiles, 4 drawn: an outline). `HOI_0` and `KAO_1`-`3`, which the tables place at `04:4001` ... `6A01`, are the face photos 6 and 1-3 now in bank `0x30`: the download records left in the ROM load them to those bank `0x04` addresses in the older builds.
* **Hand names (143, `disasm/layers/sym_names_proto_hand.csv`).** The vectors, `RESET` (`00:0150`, the old tables' name), the three `GAME_SEQ` handlers no old routine matched (`Seq06_MovieMain`, `Seq09_ConfigMain`, `Seq0D_GalleryMain`), `ImageCopy_Dispatch` with `ImageCopy_Mode00`-`23` and the lone-`ret` entries `ImageCopy_Mode24_None`-`31`, 15 helpers, `CONTRAST_ROWS`, the bank `0x04` tables, the TCRF assets. The RAM names (L4) take the old tables' name when a routine touches the address in both builds (C), else the routine's (I); the in-memory records of bank `0x11` show a third build (`MABIKI2` at `0xC0D6` there, `0xC0D0` in the tables).

## The never-run code

* **Coverage (C, core).** The core (`tools/proto_coverage.py`, novelty search over key presses, from blank SRAM and from a real prototype save, not in git) ran: 7,751 of the 7,915 traced instructions ran, 12,574 of the 12,893 bytes of proven code; 0 executed bytes lie outside the trace, and nothing ran outside bank `0x00`. BGB replays the key history that first reached each `GAME_SEQ` (`tools/proto_bgb_replay.py`): 26 of 26 replays end on the same `GAME_SEQ`, from both start saves.

  ![What the runs of the prototype reached](proto_rom_reachability_map.png)

  `tools/reach_map.py --tag proto`, the legend of the Japanese map: blue executed or read, red traced code no run executed and no verdict explains, purple never run and unreachable or run only on a faulty cartridge, orange data no run read but explained by a type row, grey-blue data nothing explains.
* **The tester's BGB runs (C, `tools/proto_red_bgb.py`).** Every instruction no core run had executed, as an execution watchpoint in 88 BGB runs of the tester's own scenarios (every menu path, AGING on each row and protected, WRITE then VERIFY, MOVIE TEST with every key and its settings row by row, GALLERY, COM with two linked instances, a cartridge of `0xFF`): 98 points hit (the COM link: `SIO_INT`, `EMI_MAIN`, `N_OBJ_HYOUJI2`, `N_TU_SIN`; `AGE_DEC`'s check; the VERIFY OK path; palette 3; `CHECK_BLACK`'s black picture), 183 bytes with their straight lines (`trace/wp_exec_proto.npz`, `trace/red_bgb_hits_proto.csv`).
* **Classified (`tools/red_classify.py`).** 220 bytes in 22 pieces, all in bank `0x00`, each with its way in, gate and verdict in [`trace/red_proto.csv`](trace/red_proto.csv).
* **Verdicts** (`trace/red_verdicts_proto.csv`):
  * <!--f:proto.verdict.UNREACHABLE-->145 B UNREACHABLE: `GAME_SEQ` `0x0E`, never stored; the 4M OK branch; a palette above 5; `SAVE_FLAG` above 2; the timer interrupt (I: the constants written to IE are `0x09`, `0x01`, `0x02`, never the timer bit); the settings rows GAIN, OFFSET and CHG, `Seq09_ConfigMain` 90 B, and their `Config_PutItem` cases;
  * <!--f:proto.verdict.FAULT-->68 B FAULT, only on a faulty cartridge: the NG branches of BANK TEST, AGING, OFF / ON TEST, and the self-test's error branches `00:0713`, `00:076A`;
  * <!--f:proto.verdict.DATA-->6 B DATA (red): another sensor value, the offset's sign or a brightness step of `0xA6` / `0xFD` or more, which a fake light in the core does not reach;
  * <!--f:proto.verdict.RUN-->1 B RUN (a `ret` after a loop BGB ran).
* The Japanese ROM gives no route here: the prototype shares only 122 of the 1,024 16-byte windows of its bank `0x00` with it.

## Leftovers

Rule: bytes that nothing in this build reads, runs or explains are leftovers, `Leftover_BB_AAAA`, tag I, final ([`disasm/sym_settled_unused_proto.csv`](disasm/sym_settled_unused_proto.csv), <!--f:proto.settled-->1075 rows), never in the doubts list; when the content is known the label says it and the layout map gives it a colour (`tools/proto_names.py`). The layout map has <!--f:proto.layout.UNC-->0 uncertain bytes.

| kind | label | blocks | bytes | layout map |
|---|---|---|---|---|
| copy of an identified block, whole or a part | `Leftover_BB_AAAA_<block>[_PartAAAA]` | <!--f:proto.settled.leftover_copy-->375 | <!--f:proto.settled_bytes.leftover_copy-->261,047 | the kind of the block; code: *code copies* |
| the two listings TCRF shows | `Unused_TCRF_AsmSource1`, `Unused_TCRF_AsmSource2` (+ `_Part2`-`_Part4`), tag C | <!--f:proto.text.tcrf-->5 | <!--f:proto.text_bytes.tcrf-->32,758 | *raw assembly code (TCRF)* |
| other assembler source | `Leftover_BB_AAAA_AsmSource` | <!--f:proto.text.asm-->39 | <!--f:proto.text_bytes.asm-->67,769 | *raw assembly code* |
| listings of the source (`file.dmg(line) : text`) | `Leftover_BB_AAAA_SrcListing` | <!--f:proto.text.listing-->5 | <!--f:proto.text_bytes.listing-->1,263 | *raw assembly code* |
| variant of an identified block (60 %+ equal at one shift, or edited between two pieces of one copy) | `Leftover_BB_AAAA_<block>_Variant[PartAAAA]` | <!--f:proto.settled.leftover_variant-->32 | <!--f:proto.settled_bytes.leftover_variant-->4,094 | the kind of the block |
| PC memory | `Leftover_BB_AAAA_PcRam` | <!--f:proto.settled.leftover_PC_memory-->61 | <!--f:proto.settled_bytes.leftover_PC_memory-->146,279 (<!--f:proto.layout.PCRAM-->28,620 drawn, the rest padding or copies inside) | *PC memory* |
| bank-0 code and data of the older builds | `Leftover_BB_AAAA_<developers' name>` | 710 | 46,869 | *code copies* (data: tables) |
| download-stream records and pieces | `Leftover_BB_AAAA_LoadRecord`, `_Stream1`, `_StreamA0` | <!--f:proto.settled.leftover_load_record-->284 | <!--f:proto.settled_bytes.leftover_load_record-->2901 | *PC memory* |
| the two arrays | `Leftover_BB_AAAA_Grid381Binary` / `_Grid381Digits` | 19 | 274,424 | *ARRAY* (structured, kind unknown) |
| not identified | `Leftover_06_7A00_RepeatingPattern` | <!--f:proto.settled.leftover-->1 | <!--f:proto.settled_bytes.leftover-->1,535 | tables (use not known) |

* **Copies and variants (C for the bytes).** Mostly the older builds' banks: their bank-0 code in banks `0x1D`, `0x20`, `0x2C`, `0x37`, this build's menu maps in banks `0x21`-`0x23`, `0x2D`-`0x2F`, `0x39`, `0x3A` (`BG_F_SCR`, `BG_EDIT`, `BG_EDITW` at their bank-`0x03` addresses in `0x2F` / `0x3A`, shifted in `0x23`), the TCRF pictures, `VB_GALLERY` of the older builds at `00:1EFA` (right after this build's `OamDma_Run`) and a variant of `MOVIE_MODE` at `00:0FF2`. The variants are older versions of identified blocks: the `反転` glyph of the settings font in bank `0x3A` where bank `0x03` has `パレット`, the `Ver.` and µs / ms glyphs of the font copies in banks `0x02`, `0x22`, `0x2E`, `0x39`. In bank `0x29` all 18 load records are copies of the face pictures of banks `0x05` / `0x06`, placed by their headers.
* **Source text (C; [`assets/text_sections_proto.csv`](assets/text_sections_proto.csv): <!--f:proto.text.tcrf-->5 TCRF blocks, <!--f:proto.text.asm-->39 other source, <!--f:proto.text.listing-->5 listings, <!--f:proto.text.pcstring-->70 PC-memory strings).** About 100 KB of the developers' build files in Shift-JIS: assembly source with Japanese comments in banks `0x1E`, `0x1F`, `0x24`-`0x27` (the sensor driver, the exposure loop, the dither tables; several copies at different stages), symbol listings of `siowork.dmg`, `f_screen.dmg`, `gallery.dmg`, `def.dmg`, `equ.dmg`, `bk7.dmg` in banks `0x12`-`0x15`, `DEFB` tables. The two listings TCRF shows are found line by line in order (`tools/proto_tcrf_source.py`, byte ranges in `assets/tcrf_source_proto.csv`; the text copies are kept out of the repository): listing 1 (the exposure loop: `LD (AKARUSA),A`, the black-dot count, `LINE_CHECK`, `BIT_COUNT` ...) is `26:4200-7FFE`, 818 lines; listing 2 (`DEFB` tile data, then `DB` records and more source) runs from `27:4001` over the bank boundary to `28:41FF`, 657 lines. Copies at other stages: listing 1 in banks `0x24` (817 lines) and `0x1F` (815), its second part in `0x1E` (565), the end of listing 2 in `0x25` (618). This build's own screen text is tile numbers in the maps, not text.
* **PC memory (C for each proof, I for its reach over the run; one sign of PC memory makes the whole leftover run PC memory).** The signs: a string of the development PC (the DOS environment of a Windows 95 machine: `COMSPEC=C:\WINDOWS\COMMAND.COM`, `PATH=...;C:\DEBAGAME\TOOL;C:\DEBAGAME\ISD;...`, `TZ=JST-9`, `ORCADEXE=...`; `C:\Program Files\TAC95\TAC32.EXE`, `KERNEL32.DLL`, `PIFMGR.DLL`, `WINDOWS VMM 4.0`, the MS-IME keys; DOS 8.3 file names), an x86 prologue `55 8B EC`, 16-bit x86 code (a 512-byte block whose linear decode finds 8+ near calls and 4+ returns: 0 of the 8,192 blocks of the four retail ROMs do; `3C:4001`: 14 calls, 8 returns, `mov ax,4D02h` / `int 2Fh`), 32-bit x86 code (8+ near calls `E8` rel32 under 256 KB; no retail block has more than 3), an in-memory symbol record, an old table name as a length-prefixed string (`35:6D1C`), and a run that shares a 16-byte piece (5+ distinct values) with PC memory elsewhere, repeated until nothing changes. Every string: [`assets/pcram_strings_proto.csv`](assets/pcram_strings_proto.csv). Every bank from `0x07` to `0x3F` holds a 4 KB-aligned dword `0xC1BE0000`-`0xC2650000` at offset `0x100` (the Windows 9x system arena: one page a bank, probably where the banks were staged), and banks `0x1B` / `0x1C` `0x008E2008` / `0x008E6008` at `0x1000`. The in-memory symbol records (kinds `0xD0` / `0xD8`: 34 in bank `0x11`, `LOOP_COUNT` ... `MIRROR_MODE`, a third build; 34 in bank `0x1E`, `B_GAIN` ... `B_TH220`, agreeing with table `0x2A`) are in [`disasm/leftover_symtab_mem_proto.csv`](disasm/leftover_symtab_mem_proto.csv).
* **The download streams (C for the formats and checksums, I for each byte; `tools/proto_leftover_streams.py`, [`assets/download_streams_proto.csv`](assets/download_streams_proto.csv)).** An older build was sent to the development hardware in two record formats:
  * type 1: `01 BB LL LH NL NH` + data (1 KB packets, chained; 92 headers);
  * **A0**: `A0 NL NH D0 BB LL LH` + data + a checksum byte that makes the record sum to `0x00`, with **9C** command records (`9C 09 00 88 14 05 xx 88 20 05 yy` + checksum) between them. 32 A0 and 4 9C records are verified in banks `0x0F`, `0x1D`-`0x1E`.
  * The A0 chain of banks `0x1D`-`0x1E` and the type-1 chain of bank `0x20` load the same image: the bank 0 of the build of table `0x2A` (`0x197F`-`0x3FFF`, then its bank 1), with the same bytes wherever both load an address. Their records also put the face photos 1-3 at `04:4E01` ... `6A01`.
  * In bank `0x10` the record boundaries date the bytes (`10:40BB` = old `0x081D`): `10:4029` is that build's `BGP_CHG`.
  * Two routines nothing calls in this build are named from table `0x2A` by place and size: `BGP_CHG` (`00:0427`) and `LINE_CHECK` (`00:33A6`). `00:0420` is `BGP_DEF_SET`.
* **Left by memory, not by intent (I, from C observations).** The source is cut at arbitrary places and sits in several banks at different stages; it is mixed with PC memory, x86 code and symbol tables; the bank dwords point into the Windows 9x arena; the download streams interleave with copies. The only deliberate bytes in these banks are the bank numbers at `BB:4000` and `BB:7FFF`, written over whatever was there: listing 2 has a line running from bank `0x27` into `0x28` whose bytes `27:7FFF` / `28:4000` read `'` and `(`, the numbers `0x27` and `0x28` (`;****'(,0x5C,0x5C`, in TCRF's transcription too).
* **The two arrays (C, measured; what they hold stays open).** Banks `0x08`-`0x10` hold one array of binary cells, and banks `0x11`-`0x19` one of digit cells (`0x30` + 0-15) ([`assets/grids_proto.csv`](assets/grids_proto.csv), `tools/proto_grids.py`, [`screens/grids_381_proto.png`](screens/grids_381_proto.png), [`screens/grids_381_continuous_proto.png`](screens/grids_381_continuous_proto.png)).
  * **Layout.** Each is 381 columns by 386 rows, laid through the image regardless of banks. A bank is 43 x 381 + 1 bytes, so each bank's grid is the previous one shifted by one byte, and every feature runs straight through the boundaries. The bank numbers and the 512-byte heads were written over them afterwards.
  * **The digit array** is a hex stream stretched over 13 fixed-width fields (widths 96, 14, 3, 3, 3, 2, 1, 3, 2, 9, 17, 1, 227). Each row adds 10 new digits, field 0 repeating the previous row's field 10. Read two digits a byte, it gives 1,930 bytes, 1,720 known ([`assets/grid_digits_stream_proto.txt`](assets/grid_digits_stream_proto.txt), `tools/proto_grid_fields.py`, [`assets/grid_digits_fields_proto.csv`](assets/grid_digits_fields_proto.csv)): binary data, about 60 four-byte records `00 xx yy 4B`, 16-bit bit patterns, a rising byte sequence `B4 FF B5 B6 FF B7 ... E2 E3`, small nibbles.
  * **The binary array** shares the field boundaries of columns 96-135 and holds flags (`0x00`, `0x01`, `0x03`, `0x07`, `0x80`, `0x81`).
  * Both are buffers of the development PC on one column grid (I).
  * **Tested and excluded:**
    * a picture (drawn at their row width: fields, not images);
    * an image file (no TIFF, GIF, BMP, PNG, JPEG, PCX, IFF, MAG or PI header in the ROM; the `P1`-`P6` hits are source labels);
    * a time-indexed log (no column or pair of columns increases from row to row; runs of +1 steps no longer than chance);
    * a signal capture (no clock-like bit, no graticule; digit changes jump by any amount);
    * run-length data (the printer's RLE format, whose decoder is in the printer firmware, decodes them to the same few values; no ROM of the five has an encoder or decoder of it);
    * aging patterns (the aging code computes its patterns).
* **`Leftover_06_7A00_RepeatingPattern`.** 1,535 bytes of `FF FF FF FF F1 00 00 00` repeated to the end of bank `0x06`, after its four face drawings, found nowhere else in the five ROMs: an unidentified repeating pattern. `0xFF` runs of 16+ bytes that no run read and no type row covers are fill (the largest, inside `Leftover_2B_4200_PcRam`, `2B:4400-7FFE`).

## The older builds

* **Their bank 0 (`tools/proto_oldbuilds.py`, [`disasm/oldbuilds_proto.csv`](disasm/oldbuilds_proto.csv)).** Table `0x2A` fits bank `0x2C` and table `0x35` bank `0x37` (57 % / 51 % of their bank-0 code labels are a call / jump target there, C): every bank-0 label is named at its value + `0x4000` (C), and the routines of bank `0x2C` found again with masked operands in banks `0x1D` and `0x20` (I): 708 labels, 46,855 bytes with the printer library.
* **Their order (L6; `tools/proto_build_history.py`, [`disasm/build_history_proto.csv`](disasm/build_history_proto.csv), [`screens/old_titles_proto.png`](screens/old_titles_proto.png); C for the bytes, I for the order).** The title map of this build is found again next to the code of three older builds: *デバガメテスター SECOND IMPACT Ver2.00* (banks `0x2D` and `0x21`, the builds of table `0x2A` and of bank `0x20`) and *デバガメテスター NEO Ver1.00* (bank `0x38`, the build of table `0x35`, a new logo: TCRF's NEO logo); this build is SECOND IMPACT Ver10.24. Three routines change size across the five code builds (`VB_PROTECT` `0x91`, `0x83`, `0x7D`, `0x7D`, `0x7D`; `PUT_BYTE_OBJ2` `0x9D`, `0x9B`, `0x95` ...; `MAKE_GALLERY` `0xFF` everywhere but here, `0xFC`). The bank-`0x11` records name a fifth build, whose code is in no bank (`MAIN_MENU` at `0x0919`: `0x64` bytes after table `0x35`), sharing this build's 6-byte boot change and adding `MAKE_EDIT_DITH`. The order: bank `0x1D` (the smallest bank 0), bank `0x20` (Ver2.00), table `0x2A` (Ver2.00, larger); then two lines, *SECOND IMPACT* ending in this build (the layout of table `0x2A` less 6 bytes) and *NEO* (Ver1.00, table `0x35`), then the bank-`0x11` build. The mirror and decimation routines (`MIRROR_MODE`, `MABIKI_MODE` ...) are in all four older builds and named in the bank-`0x11` records but absent here (only `wMABIKI2` stays): this build dropped them late, or is a stripped branch (I). No version string, date or time stamp is in the ROM beyond the title maps.
* **The printer library (C for the tables, I for the bank `0x1D` / `0x20` copies; [`disasm/printer_lib_proto.csv`](disasm/printer_lib_proto.csv), `tools/proto_printer_lib.py`).** This build has no printer code. The older builds' bank 0 keeps the whole library four times (banks `0x2C`, `0x37`, `0x1D`, `0x20`): 39 pieces, 156 labels, paired with the Japanese routines (21 exact, 10 near, 4 without a counterpart, 4 too short). The pairing gives the developers' names of the Japanese printer routines (I for the Japanese ROM; its names stay):

| developers' name | Japanese name | | developers' name | Japanese name |
|---|---|---|---|---|
| `SIOINT` | `Prn_SerialIrq` | | `CONNECTPRN` | `Prn_SendInit` |
| `SIOWATCHDOG` | `Prn_VBlankPoll` (near) | | `CHECKENDOFTRANS` | `Prn_CheckTxDone` (near) |
| `SIOPROC` | `Prn_SerialStep` | | `INSTRUCTPRN` | `Prn_SendPrint` (near) |
| `PREAMBLETRANS` | `Prn_SendSyncByte` | | `DATATRANSPRN` | - (254 bytes; the Japanese `Prn_SendData` family is split in five) |
| `TRANSMIT` | `Prn_SendPacketByte` (near) | | `BREAKPRN` | `Prn_SendBreak_Dead` |
| `SETENDOFTRANS`, `SETENDOFTRANS_DATA` | - | | `NULTRANSPRN` | `Prn_SendInquiry` |
| `FORRETRY_DATATRANS` | `Prn_RestoreHeaderPtr` | | `INITDATATRANS` | `Prn_QueuePacket` |
| `TRANSCHECKSUM` | `Prn_SendChecksumByte` | | `PREAMBLEDATA` | `Prn_SyncBytes` |
| `TRANSDUMMY` | `Prn_SendTrailerByte` | | `PACKET1`, `PACKET2`, `PACKET6`, `PACKET4`, `PACKET5` | `Prn_PktInit`, `Prn_PktPrintHdr`, `Prn_PktDataEnd`, `Prn_PktBreak`, `Prn_PktInquiry` |
| `GETPRINTERSTATUS` | `Prn_ReceiveStatus` (near) | | `PREPAREPACKET1` | `Prn_QueueInit` |
| `PRINT_PICTURE_MAKE` | - (62 bytes) | | `PREPAREPACKET2` | `Prn_QueuePrint` (near) |
| `SIOINITIALIZE` | `Prn_EngineStop` (near) | | `PREPAREPACKET3` | `Prn_QueueData` |
| `SIOFLAGINIT` | `Prn_ClearTxFlags` | | `PREPAREPACKET4`, `PREPAREPACKET5`, `PREPAREPACKET6` | `Prn_QueueInit` (near), `Prn_QueueInquiry`, `Prn_QueueDataEnd` (near) |
| `CLEARFLAGS` | `Prn_ResetPacketState` (near) | | `STARTSTRINGTRANS` | `Prn_StartTransmit` |

## Unused assets

Every unused block is in [`assets/unused_proto.csv`](assets/unused_proto.csv) (`tools/unused_table.py`), outlined on the layout map as **documented by TCRF** (orange: the pictures, editor UI, NEO logo, arrow cursor and the two source listings the TCRF page shows, with their exact copies) or **not documented by TCRF** (cyan: everything else this project found). TCRF is credited only for what its page shows (`tcrf_check/tcrf_documented.csv`, `tcrf_check/TCRF_SOURCES.md`); the repository keeps no TCRF content. [`assets/never_reached_proto.csv`](assets/never_reached_proto.csv) lists the TCRF pictures, found byte-exact as 2bpp tiles and named as the Japanese ROM names its TCRF items (C); [`assets/never_reached_proto.png`](assets/never_reached_proto.png) draws the logo, the editor UI and the cursor (the photos are of a real person: not drawn in the repository).

| TCRF item | address | label | old name |
|---|---|---|---|
| photos 1-3 | `30:4E01`, `5C01`, `6A01` | `Unused_TCRF_FacePhoto1_KAO_1_Gfx` ... `3` | `KAO_1`-`3` |
| photos 4 and 5 | `01:5C81` | `Unused_TCRF_FacePhoto5_SIMO_Gfx` | `SIMO`; TCRF's photo 4 is the same data with the palette inverted |
| photo 6 | `30:4201` (tile rows 2-13), rows 0-1 at `23:60E1-62E0` | `Unused_TCRF_FacePhoto6_HOI_0_Rows2To13_Gfx` | `HOI_0` |
| photos 7-10 | `05:4001`, `4E01`, `5C01`, `6A01` | `Unused_TCRF_FacePhoto7_HOI_U_Gfx` ... `10_HOI_R` | `HOI_U`, `HOI_D`, `HOI_L`, `HOI_R` |
| drawings 1-4 | `06:4001`, `4E01`, `5C01`, `6A01` | `Unused_TCRF_FaceDrawing1_FACE5_Gfx` ... `4_FACE8` | `FACE5`-`FACE8` |
| editor UI | `02:7581` (128 tiles) | `Unused_TCRF_EditorUI_Gfx` | - |
| "デバガメ テスター NEO" logo | tiles `38:5001` (96), map `38:5801` | `Unused_TCRF_TitleLogoNEO_Gfx`, `_Map` | - |
| arrow cursor | `02:42E1` and `02:43E1` (2 x 2 tiles) | `Unused_TCRF_ArrowCursor_TopRow_Gfx`, `_BottomRow_Gfx` | inside the live sheet `FNTOOE2` |

* **The logo's map (C).** `38:5801` is laid out as this build's title map `TITLE1`; drawn with `38:5001` as tiles `0x00`-`0x5F` it gives TCRF's logo, the title of the NEO build ("Ver1.00").
* **The cursor (C, BGB).** Tiles `0x2E`-`0x2F` / `0x3E`-`0x3F` of `FNTOOE2`, a sheet this build copies to `0x8000`: in BGB (`tools/proto_bgb_tiles.py`, `trace/bgb_tiles_proto.csv`) it sits at `0x82E0`-`0x83F0` on 8 of the 14 screens, every screen keeps LCDC bit 4 at 0 and no sprite uses those tiles: copied, never drawn. The sheet resumes as `Gfx_02_4301_FNTOOE2_Tiles30to3D` and `Gfx_02_4401_FNTOOE2_Tiles40to17F`.
* **The drawings are the retail View menu (C).** `FACE5`-`FACE8` are frames 4-7 of the eight-frame animation of the retail View menu (tile set `13:4000-57FF` of the Japanese, international and Gold ROMs), retouched: `FACE5`-`7` on the same grid with 1.5-7.0 % of the pixels changed, `FACE8` moved off the grid (`tools/proto_face_frames.py`, [`assets/face_frames_vs_retail.png`](assets/face_frames_vs_retail.png)).
* **Pictures put back together (`tools/proto_reconstruct.py`, [`assets/reconstructed/`](assets/reconstructed/); not documented by TCRF).** Face photo 6 whole: its rows 0-1 are at `23:60E1-62E0`, followed by rows 2-3 equal to `30:4201-43FF`. An edited face photo 8 in bank `0x1D` (`1D:4001-4200`: rows 2-3, the hair, 75 % of the non-blank bytes equal, marks drawn over the rest). An edited face photo 10 in bank `0x1C` (`1C:4001-4200`: rows 6-7, the eye and the glasses, placed 3 tiles to the left, 82 % of the pixels equal, every tile retouched, a hand-drawn mark in the last 3 columns).

  ![Photo 8 and the bank 0x1D rows](assets/reconstructed/FacePhoto8_variant_1D.png) ![Photo 10 and the bank 0x1C rows](assets/reconstructed/FacePhoto10_variant_1C.png)
* **Copies (I, leftovers).** SIMO again at `2D:5C81` and `38:5C81`; `HOI_D`-`_R` at `31:4E01`-`6A01`; `FACE6`-`8` at `32`, `33` and `34:4E01`-`6A01`; the editor UI at `2E:7581` and `39:7581`; the cursor rows at `2E` and `39:42E1` / `43E1`.

## Source tree (L5)

`make TREE=prototype_debagame check` assembles `src/` and compares the md5 with the image as dumped (no rgbfix: its header was never fixed); `tools/make_source.py --tree prototype_debagame --rom pocketcamera_proto.gb` writes it from the symbol file and the L4 tables.

**Relocation (C, core).** `tools/proto_relocation_check.py --banks every` (result `disasm/relocation_check_proto.csv`).

* **Method.** It keeps every bank's number at `0x4000` and `0x7FFF` (read there by `BANK_TEST`), and moves the content after it by 16 bytes, taken from the bank's last padding block (256 in bank `0x04`, whose bit tables are page-aligned; bank `0x00` from `0x0150`). It rebuilds and replays the 62 key paths of `trace/paths_proto.csv` in the core, one process per path, comparing `GAME_SEQ` and an md5 of VRAM, OAM, the LCD registers and SRAM.
* **The paths** (`tools/proto_paths.py`): the 13 menu paths; the first path to each `GAME_SEQ` value in the two committed runs (`trace/runs/`; the 13 of `run_save` start from the prototype save, `--save`); and 23 entries of two new coverage runs, each adding the most ROM bytes read or run.
* **Result.** The 24 banks with room pass, each alone and all at once, but for one thing the ROM does itself. `PICT_SAVE_GO` copies `0xD000-0xDFFF` to a picture slot while the stack (SP `0xDFFF`) is in use. So every saved picture ends with return addresses, 16 higher when bank `0x00` moves (10 paths). With the last 16 bytes of each 4 KB slot left out, they end the same.
* **A quirk.** `GAME_INIT` builds the dither matrix at `00:03B5` without loading the contrast into C (still 0). `SET_DITH_MATRIX` then reads row 256 of `CONTRAST_ROWS`, 1,530 bytes on, inside `CHG_TIME_TBL_D`; the bytes it reads there are the same in both builds.
* **Labels.** The addresses the check found left as numbers are labels (`disasm/rom_operands_manual_proto.csv`): the five page-aligned bit tables of bank `0x04` (`BitCount_Table` ... `HalfBits_Table`: 71 `ld b` / `ld h` sites in bank `0x00`, written `HIGH(Label)` with `ASSERT LOW(Label) == 0`), and the title's tiles and map in `TITL_GAMEN` (`0x4001` / `0x5801` of bank `0x01`).
* Banks `0x00`-`0x04` hold every byte the code reads but the bank numbers. `0x01`-`0x03` are full, and the 40 banks without room are not moved.

## Unknown

What the two arrays held; whether this build came before or after the build of the bank-`0x11` records (`ROADMAP.md`, what the ROMs cannot tell).
