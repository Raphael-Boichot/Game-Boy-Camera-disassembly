[README](../README.md) · [Section index](index.md)

## 17. Printing in BGB (printer helper), the print features, and the BGB coverage re-trace

Evidence tags are those of [CONTRIBUTING.md](../CONTRIBUTING.md#evidence-rules) ("Evidence rules"): **C** = confirmed, here mostly reproduced in BGB, or code-traced and reproduced in the core, or seen on real printers (hardware); **I** = inferred; **?** = not established. Everything in 17.1-17.6 was produced with BGB 1.5.x under Wine, headless, with the **Game Boy Printer helper** of 17.1 attached through BGB's link; the printed pages are the helper's output (`roms/jp_rev_a/experiments/bgb_printer/`).

### 17.1 A printer for BGB: `tools/jp/bgb_printer.py` (C)

BGB has no printer that can be switched on from the command line; the printer is a **link partner**: BGB is started with `-connect 127.0.0.1:PORT` and a program on that port speaks the BGB link protocol (TCP, 8-byte packets `b1 b2 b3 b4 i1` with `i1` little-endian: 1 version, 101 joypad, 104 sync1 = master byte, 105 sync2 = slave reply, 106 sync3 = timestamp sync, 108 status, 109 want-disconnect). `bgb_printer.py` is such a partner (library class `PrinterServer`, TCP, one thread) plus the usual printer state machine (magic `88 33`, command, compression flag, 16-bit length, data, 16-bit checksum, replies `81` and status). What the helper has to do to keep BGB running (found by **sniffing a BGB-to-BGB link**: `tools/jp/bgb_link_sniff.py` is a TCP relay between a listening and a connecting BGB that logs every packet): answer BGB's version packet with *status 4* (support reconnect), the undocumented **packet 158** (`i1` = 19060) and *status 5* (running); answer every sync1 with a sync2 (`b3 = 0x80`) carrying the printer reply; **echo every sync3** (BGB sends one every 2048 cycles, so about 2,000 per emulated second, and waits for the echo). A linked BGB runs at about 50-60 frames per second; the same lineage without the helper takes a few seconds (C, wall-clock).

Reply model: copied from the **real printer traces** supplied with the project (Arduino captures of the Camera printing, `Game_Boy_Camera*.txt`): INIT → `00`; first DATA `00`, DATA after DATA `08`; INQUIRY `00` (clears the flag); **PRINT → `08`**; then INQUIRY `06` while "printing", `04` twice, then `00`. The helper answers 20 busy polls instead of the real printer's ≈140 (`PRN_POLLS`). Two lessons (C): a PRINT reply of `06` made the Camera send PRINT again and again (completion routine `00:196F`, §2 `0xDC3B`; seen in the core and in BGB), the real `08` does not; and a **killed run leaves X servers and BGB processes behind that make the next linked run stall right after the handshake** (only version + one status packet ever arrive): kill them (`pkill -x Xvfb`, then the `bgb.exe` Wine processes) before starting again. (In the session of §16.16 the stall also came from the BGB option `-hf`: a linked run with `-hf` stalled at the handshake with no stale process, and `-headless` fixed it; `bgb_run.py` takes the option from the environment variable `BGB_HF`, default `-hf`.) **Sandbox :** a linked run stalled after the handshake (version + one status packet) also with `-headless` and no stale process; it runs when the helper sends sync3 packets itself (`PRN_SYNC3_PERIOD=0.002`, every 2 ms, a timestamp far ahead of BGB's), which `bgb_print_options.py` sets by default. Since §16.16 the helper can answer any status byte: `PRN_ERR=CMD:N:HEX[,...]` (below).

Pages are collected tile by tile (2 tile rows = `0x280` bytes per DATA packet, 20 tiles per row) and written as PNG when PRINT arrives, with the palette byte of PRINT (`0xE4` in every capture here); every packet is logged (`printer_log.json`: command, length, checksum check, reply, PRINT parameters).

`tools/jp/bgb_print_run.py CORPUS ENTRY ROM OUTDIR [--sav NAME] [--cut N] [--ins N:KEYS:h:w,…] [--seq KEYS:h:w,…] [--tail FRAMES] [--port N]` replays a corpus lineage in BGB with the helper attached and appends / inserts keys (`--ins 13:Right:4:40` = after the first 13 actions of the lineage; `--cut` truncates it); `tools/jp/print_explore.py` and `tools/jp/album_nav.py` are the core-side explorers that find the keys first (all keys from a state, and the cursor path in the album grid).

### 17.2 Where the print screens are and how a photo number reaches its slot (C)

* Album (mode `0x0A`): grid `0A:01` ("どの写真を見ますか?", 3 × 3 cells with the first one a label; the cursor value is `0xD5D8`, Right at the end of a page turns the page), photo view `0A:03`, menu `0A:04`, then `0A:07` → **`1C:03`**. Second way in: the main menu's link / print entry (`00:05` → A → `06:01` 「プリント / こうかん」, A → **`1B`** 「GAME BOY Printer: プリント / オプション」, §16.2). On `1B:01` **A** (first item プリント) opens `1C:01` 「どの写真をプリントしますか?」, **Right then A** (second item **オプション**) opens **`1E:01`**, the several-photos screen of 17.5 (BGB, `bgb_print_run.py … --cut 14 --seq Right:8:40,A:8:200` ends in `1E:01`, `A:8:200` alone in `1C:01`; from `1C:01` to `1C:03`: §18.7). The route through the album's own photo menu (`0A:04` → `0A:07` → `1C:03`) is the one used for 17.3-17.4.
* **The album works on photo numbers, not slots.** `0xD5F3` = photo number − 1 on screen ("R-NN" on the printed card is `0xD5F3` + 1, 17.4). `bank 2:0x444D` searches the 30-byte vector copied from SRAM `0x11B2` to `0xD563` (§3) for that number and returns **its position = the physical slot − 1**; `bank 2:0x4E5F` then copies the 54 tag bytes `F00-F35` of that slot to `0xDA5B-0xDA90`. In the test save `unl_CE10238211` the vector is `00 01 02 03 17 16 04 18 05 06 07 0B 0C 08 19 1A 09 0A 0D 0E 0F 1B 10 11 12 13 1C 14 15 1D`: photo number 23 (cursor `0x17`) is the tag of **slot 5**, photo number 17 is **slot 24**, photo number 5 is slot 9. (Editing slot 24 changes nothing on the card when the card shows photo number 23 = slot 5: the album-order vector explains it.)

### 17.3 Single-photo print: mode `0x1C` (C)

Screen `1C:03` (`screens_single_print_1C.png`): the photo in its frame with **「A プリント / B やめる」** (A print / B quit).

| Key at `1C:03` | Result | Tag |
|---|---|---|
| **A** | `1D:04` (「データ転送中」 = "transferring data", TV with a progress bar) → the job (below) | C (BGB with printer) |
| **B** | back to the photo view `0A:03` | C (core) |
| **Start** | toggles `0xD806` bit 0 and shows a **speech-bubble marker** (sprite `0xCA`) on the screen: the **comment card option** (17.4) | C (marker in the core; the card printed in BGB) |
| **Select** | `1C:04`; then **Up** `1C:05` = density slider 「うすい / こい」 (light / dark: `wPrintIntensity` `0xDAAB`, one step per frame while Left / Right is held, clamped to `0x00`-`0x7F`, default `0x40`; `Mode1C_ReadDensityKeys` `08:4441`; it is the exposure byte of the PRINT packet, 17.10), **Down** `1C:06` = 「フレーム」 with the two buttons 「セレクト」 and 「オマケ」 (cursor `0xD674`, Left / Right; A on セレクト → `1C:09-0A`, the border picker `BorderPicker_Far` `08:4DF2`, whose choice `Photo_StoreBorder_Far` writes into the photo's `F54` (`1C:0B`); A on オマケ → `1C:0C-0D`, the wild-frame picker `WildFramePicker_Far` `08:5191`, which sets `wPrintLayoutFlag` (`1C:0E`) so that the print uses layout 1 of 17.8) | C (BGB with the helper, 17.5a): density `0x00` / `0x7F` arrive as the exposure byte of PRINT; the picked border is printed; オマケ prints the three-page framed layout |

The job in BGB (`pc_289_start/printer_log.json`, a run with the comment card on, 17.4): `INIT`, 9 DATA packets of `0x280` bytes (18 tile rows = 144 px) plus the empty DATA packet, `PRINT [1 sheet, margins 0x10, palette 0xE4, exposure 0x40]`, INQUIRY polls, then the card. One page of 160 × 144 pixels: the photo **inside the frame stored with the photo** (`F54`: the Greek-key border for photo 0, the flower / cat border for photo 1, the 「Pocket Camera / 1998 Nintendo / GAME BOY pocket / Pocket Printer」 border for photos 17 and 23). The margin byte `0x10` = 1 line feed before the picture, none after (§2: `D802`), because the card follows. **Without the card the single print sends margins `0x13`** (1 before, 3 after; BGB, `print_options/`, jobs `dens00`, `dens7F`, `border2`, 17.5a): all four earlier single-print runs (`pc_289_*`) had the card on, so the `0x10` page was always followed by the card's `0x13`.

### 17.4 The comment card (Start option): a second page "Camera コメント" (C)

With **Start** pressed before A the job is **two PRINT commands** (`8:45E0` runs pass 1, then `8:46A3` the second job when `0xD806` bit 0 is set, §2 `D806`): page 1 as above with margins `0x10`, then page 2 with margins **`0x13`** (1 line before, 3 after: the card follows the photo almost directly). Page 2 is **not** a photo: `8:46A3` loads graphics from bank `0x1B`, calls nine layout routines of bank 9 (`9:45B0 … 9:4775`) which draw a card from the tag buffer, reads the page back from VRAM into `0xC000-0xCEFF` and sends it (`0xDB6D` = 4 for this page). That is the "picture plus the picture comment section" print.

The card (`single_photo_and_card_pages.png`, `card_tagtest_vs_original.png`). To tie every element to its tag byte, the card of photo number 17 (slot 24) of `unl_CE10238211` was printed **twice**: with the save as it is, and with the tag of slot 24 rewritten to distinct values (ID `23 45 67 89`, name cells `56…5E`, gender/blood `05`, birth `20 30 40 50`, counters `12 34 56`, comment cells `56…70`, checksum `F5A-F5B` recomputed and the echo `F5C-FB7` copied; the edited save is `print_features/unl_CE10238211_tagtest.sav`):

| Element of the card | Source | What was printed | Tag |
|---|---|---|---|
| Big badge 「?-NN」 (a large letter, the number in white on black) | `0xD5F3` + 1 (`0xDA95`) | 01, 06, 18, 24 for photo numbers 0, 5, 17, 23 | C |
| Thumbnail (32 × 32) | `E00-EFF` of the slot | the photo, reduced | C |
| **Birthdate**, two rows of four italic digits | `F0E-F11`, one digit per nibble (digit + 1) | `2A 99 29 17` → **1988 / 1806**; `20 30 40 50` → **1020 / 3040**; `00 00 00 00` → **????/????** (the printed digit is the nibble − 1; a zero nibble inside a non-empty field prints 0, an all-zero field prints "?") | C |
| Letter under the digits | `F0D` bits 2-4 (blood type) | `05` → **A**; `00` / `02` → "?"; `09` → **B**, `0E` → **O**, `10` → **AB** (synthetic save, 17.5a) | C |
| Symbol at the bottom right | `F0D` bits 0-1 | `00` → large **?**, `01` → **♂**, `02` → **♀**; `05` → ♂ | C |
| Name, bottom line | `F04-F0C` (9 cells, `00` = blank) | `61 78 56 73 73 73` → シモアホホホ; `56…5E` → アイウエオカキクケ | C |
| **Comment**, three lines of nine cells in the white area | `F15-F2F` (27 cells) | `64 63 00 5E 62 65 67 5E 62 5A 86` → 「ソセ」, 「ケスタツケスオヴ」 (the second line starts at cell 9; `86` = ウ with the voiced mark); `56…70` → アイウエオカキクケ / コサシスセソタチツ / テトナニヌネノハヒ | C |
| 「B·G」 and four digits | `F12`, `F13` as two 2-digit numbers | `12 34` → **1234**, `00 00` → 0000 | C |
| Box at the top right | `F14` | `56` → **56**; `00` → two black cells | C |
| Barcode, eye logo, title 「Camera コメント」 | fixed graphics | identical on all four cards | C |
| Owner ID `F00-F03` | — | **not printed** (`12345678` appears nowhere on the edited card) | C |

(The character codes this gives: `0x56 … 0x70` = ア イ ウ エ オ カ キ ク ケ コ サ シ ス セ ソ タ チ ツ テ ト ナ ニ ヌ ネ ノ ハ ヒ; `0x61` シ, `0x63` セ, `0x64` ソ, `0x73` ホ, `0x78` モ, `0x86` ヴ. The tag fields `F0D-F2F` of §3.3 are C for the printed form.)

### 17.5 Printing several photos: mode `0x1E` (C)

The **オプション** item of the print menu `0x1B` opens screen 「OPTION」 (`screens_multi_print_1E.png`): 「FEED かんかく」 with a number of lines (`0xD807`, Left / Right, default 3, values 1-5 seen, `1E:01`), the film strip with a pointer on 30 frames (`1E:02`: **A** marks or unmarks the photo under the pointer (bit set in `0xD808-0xD80F`, bit 7 of `0xD808` = photo 0), Left / Right move the pointer `0xD810`; the counter 「ごうけい n PHOTOS」 and the 「FILM NO. nn」 label follow), the button 「プリント」 (**Down** from the strip, `1E:03`), 「B…やめる」. **A** on the button starts the job (`1D:04`).

BGB with the helper, photos 0, 1, 2 marked (`pc_927_multi3`): **three PRINT commands, one page of 160 × 144 each**, each with the border stored with its photo (Greek key, flower / cat, Pocket-Printer frame): margins **`0x13`, `0x03`, `0x03`**, i.e. the first photo gets 1 line before and the feed after, the next ones only the feed (3 lines = `0xD807`), the last one the feed too (the code of `8:4B32` forces 3 on the last photo, §2 `D802`). No card and no index sheet are printed in this mode. (Marking further photos and unmarking were checked in the core only, not on paper; the feed values 0 and 9 were printed in 17.5a.)

### 17.5a The print options run on paper: density, border, wild frame, feed 0 and 9, blood types B / O / AB (C)

`tools/jp/bgb_print_options.py JP.gb roms/jp_rev_a/experiments/bgb_printer/print_options`. No real save is needed: the save is made in the core from the SRAM of a new camera (all `0xAA` + a valid calibration record, §11.9 point 6), first boot, SHOOT, five photos of the core's synthetic sensor; three copies have the slot-1 tag rewritten (`F0D` = `0x09`, `0x0E`, `0x10`, birth `22 33 44 55`, checksums and echo recomputed). The demos are stepped in the core (one byte per V-Blank start, §16.6) and played in BGB with the printer helper; the saves are re-made by every run and not kept. Results (`print_options.csv`, one row per PRINT; pages `<job>/page_NN.png`, all of them on one sheet `print_options_pages.png`):

| Job | Keys after the print screen | PRINT packets: margins, exposure, page height | What is printed |
|---|---|---|---|
| `dens00` / `dens7F` | Select, Up, Left / Right held 150 frames, A, A | `0x13`, **`0x00`** / **`0x7F`**, 144 | the same page: the density travels only in the exposure byte (the helper does not model the head) |
| `border2` | Select, Down, A (セレクト), Right × 2, A, A | `0x13`, `0x40`, 144 | the photo inside border 2 (a grey textured frame) instead of its stored Pocket-Printer frame |
| `wild1` | Select, Down, Right (オマケ), A, Right, A, A | **three** packets `0x10`, `0x00`, `0x03`, heights **48, 112, 80** | one framed print of 240 lines: a Pokémon wild frame (title ポケットモンスター over a large ball, a figure in a cap at the lower right) around the photo, the photo on the 112-line middle page: layout 1 of 17.8 (3, 7, 5 bands) |
| `feed0` | OPTION `1E:01`: Left × 4 (feed 0), photos 1-3 marked, print | `0x10`, `0x00`, `0x03` | three photos; feed 0 = no line between the photos, the last one still gets 3 |
| `feed9` | Right × 7 (feed 9, the cap of `Mode1E_ReadMarginKeys` `08:4958`) | `0x19`, `0x09`, `0x03` | same three photos, 9 after each but the last |
| `bloodB` / `bloodO` / `bloodAB` | Start (card), A | photo `0x10`, card `0x13` | card letter **B** with ♂, **O** with ♀, **AB** with "?"; birth `22 33 44 55` → **1122 / 3344** |

The feed values are therefore 0-9 on paper as in the code; with the printer firmware each unit is one cam revolution, about 1 s of paper feed (the printer doc's emulator measurements, 17.10), so 9 is about 9 s between two photos (I: not timed). In every job BGB returned to the screen it printed from (`1C:03`, `1E:01`) at the end of the demo, while the core was still in the job (`1D:05`): its printer model answers busy for longer than the helper's 20 polls, so this is a timing difference of the two printers, not of the game. Rerun with the demos of §16.6 (one lead byte: BGB applies the first demo byte at power-on): the same 18 pages pixel for pixel, the same packets, the same end screens (C).

### 17.6 The TRIPY-H music score print (C)

The editor of the hidden D.J. mini-game prints the score. It is **TRIPY-H** on the screen, mode `0x1F`, `05:4000` table (`roms/jp_rev_a/experiments/bgb_printer/dj_score/music_mode_states_core.png`): the 「TO COOL YOU DOWN, STIR YOU UP, AND DRIVE YOU CRAZY.」 title screen with 「COOL DATA」 SAMPLE / NEW / SAVE DATA, then the SOUND I / SOUND II / NOISE pages.

* **Route, without any RAM poke.** Space Fever II (mode `0x07`) with the first wave: Right held at least 24 frames and A pulsed from frame 6 shoots the D.J. ship (`07:5AFA`: `0xD502` / `0xD503` / `0xD504` reaching `0x0A` selects mode `0x20` / `0x1F` / `0x21`; `0xD503` is the D.J. target). Then Select → `1F:09` (SOUND I page). **Start held, then A** starts `05:5959`.
* **What prints.** In BGB with the helper this printed **five pages**: margins `0x30` for the first page, `0x00`, `0x00`, `0x00`, `0x03` for the last one; PRINT palette `0xE4`; four pages of 160 × 144 and a last one of 160 × 48 px. The score comes as bands of 160 × 16 px (`0xD8C6` counts 0..`0x27`; 39 bands = 624 px came out: 4 × 144 + 48).
* Tools: `tools/jp/bgb_dj_print.py`, `dj_route.py`, `dj_print_probe.py`, `dj_screens.py`; pages and log in `roms/jp_rev_a/experiments/bgb_printer/dj_score/`.
* **There is no separate print of the SOUND II and NOISE pages, and none is needed (C).**
  * `DjPrint_Job` has one caller, `05:4758` in the SOUND I page handler (Start held + A new).
  * The SOUND II handler (`Mode1F_State0A_PageSound2` `05:4777`) and the NOISE handler (`Mode1F_State0B_PageNoise` `05:481A`) read only Select (next page) and B (restart).
  * In the core with the printer attached, the same keys on `1F:09` run the job: the row counter `wPerfPrintRow` `0xD8C6` climbs, 9 rows within 600 frames, while the state stays `1F:09`. On `1F:0A` and `1F:0B` nothing happens (state unchanged, `0xD8C6` stays 0).
  * The one score print already holds the three channels. Its 39 rows (`DjPrint_RowTbl` `05:5A67`) are the title, tempo, SOUND I (notes, duty, envelope, modulation, loop), **SOUND II (notes, the wave graph and pattern, modulation, loop)** and **NOISE (notes, envelope, loop)**. All of them are on the five BGB pages above (`score_printout_2col.png`).
* The [GameFAQs cheats page](https://gamefaqs.gamespot.com/gameboy/564359-game-boy-camera/cheats) (its music-printing entry: Sound 1 screen, hold Start and A) describes the same route (§16.18).

### 17.7 Coverage re-trace in BGB: how much of what the core saw does BGB reproduce?

**Method (C).**

* **Phase 1, `tools/jp/bgb_trace_core.py`.** Every entry of a replayable corpus (root save + joypad actions, §13) is replayed depth-first in the core. The **basic-block heads** that it executes for the first time are recorded, so each head has **one witness entry**.
  * `tools/jp/blocks.py` finds 15,673 heads covering the 60,449 traced instructions. A head is a jump / call target or the instruction after a branch.
  * A corpus entry with a RAM poke, or flagged `tainted`, is *forced*: it is skipped, with its descendants.
  * `tools/jp/bgb_trace_plan.py` keeps one witness per head over the nine corpora: the organic corpus `f1_organic` and the eight fuzz corpora of `coverage/results/corpus/`, which replay to about the same coverage as when they were recorded.
  * `tools/jp/dj_corpus.py` adds a tenth corpus aimed at the music editor (below).
* **Phase 2, `tools/jp/bgb_trace_run.py`.** The witness lineage is replayed in BGB as a demo, in plain **Game Boy mode** (`-setting SystemMode=0`, 3 boot frames more than the core, §16.6).
  * One **logging breakpoint** per witness head (`-br ADDR///ADDR`: BGB writes the address to its debug-message file and goes on).
  * A second set on the 814-877 heads that no core run executed.
  * Thinning of hot heads (`..N`), resumable JSONL results, two workers.
* A head counts as **confirmed** when BGB logs it.

**Result (1,078 witness lineages replayed in BGB):**

| Category (basic-block heads of the static trace; instructions in brackets) | Heads | Instructions | Share of the core union (heads / instructions) |
|---|---:|---:|---:|
| Executed by the core (union of all corpora and runs, §13, plus the D.J. corpus of 17.7) | 14859 | 57812 | 100 % |
| **Confirmed in BGB**: the head was hit when BGB replayed its witness lineage (joypad input only, DMG mode) | **12054** | **46399** | **81.1 % / 80.3 %** |
| Replayable witness, **not reproduced** in BGB (the lineage ends elsewhere or the block is not reached) | 625 | 2490 | 4.2 % / 4.3 % |
| No joypad-only witness at all, the heads are only seen in lineages that need the **printer** (run separately in 17.1-17.6, not coverage-traced) | 308 | 1468 | 2.1 % / 2.5 % |
| Witness only in lineages that **cannot be replayed with the joypad alone** (forced RAM pokes, two-core link exchange, long runs) | 1872 | 7455 | 12.6 % / 12.9 % |

Per bank (heads / instructions): confirmed in BGB, not reproduced, printer-only, not replayable, and the heads that no core run executed ("never"):

| Bank | All heads | Executed by core | Confirmed | Not reproduced | Printer-only | Not replayable | Never executed (core) |
|---|---:|---:|---:|---:|---:|---:|---:|
| `00` | 1421 / 6800 | 1278 / 6306 | 892 / 4756 | 8 / 41 | 188 / 725 | 190 / 784 | 143 / 494 |
| `02` | 612 / 2467 | 603 / 2456 | 521 / 2157 | 10 / 13 | 0 / 0 | 72 / 286 | 9 / 11 |
| `03` | 2161 / 7324 | 1989 / 6788 | 1933 / 6558 | 1 / 1 | 0 / 0 | 55 / 229 | 172 / 536 |
| `04` | 1879 / 6615 | 1790 / 6256 | 1499 / 5278 | 179 / 680 | 1 / 7 | 111 / 291 | 89 / 359 |
| `05` | 2215 / 7233 | 2070 / 6864 | 1834 / 6077 | 17 / 53 | 0 / 0 | 219 / 734 | 145 / 369 |
| `06` | 1729 / 6466 | 1690 / 6391 | 1635 / 6025 | 6 / 18 | 32 / 305 | 17 / 43 | 39 / 75 |
| `07` | 1866 / 6509 | 1827 / 6372 | 1192 / 4279 | 39 / 142 | 45 / 177 | 551 / 1774 | 39 / 137 |
| `08` | 741 / 2758 | 722 / 2663 | 706 / 2635 | 2 / 4 | 0 / 0 | 14 / 24 | 19 / 95 |
| `09` | 1520 / 5367 | 1457 / 5177 | 951 / 3358 | 310 / 1188 | 0 / 0 | 196 / 631 | 63 / 190 |
| `0A` | 901 / 6778 | 831 / 6512 | 356 / 3443 | 39 / 321 | 42 / 254 | 394 / 2494 | 70 / 266 |
| `1F` | 628 / 2132 | 602 / 2027 | 535 / 1833 | 14 / 29 | 0 / 0 | 53 / 165 | 26 / 105 |

Reading the table:

* **81.1 % of the heads (80.3 % of the instructions) that the core executed were hit again by BGB**, each on a lineage made of joypad input only.
* Bank `05` (the music editor TRIPY-H and the D.J. menu) went from 312 of 2,009 heads confirmed with the first nine corpora to **1,834 of 2,070** after the music-editor corpus.
  * That corpus (`dj_corpus.py`) takes the Space Fever II route of 17.6 as root, then runs 31,500 random macros of 1-3 key presses with Start+A / Select+A / B+A combinations in the core.
  * It kept 342 entries, each because it executed a head not yet confirmed or reached a new (mode, state); 195 of them are the witnesses of heads that no other corpus had.
* That corpus also executed **63 of the 877 heads that no earlier core run had executed**. So the core's union is **14,859 heads / 57,812 instructions (94.8 % / 95.6 % of the traced code)**, and 814 heads (2,637 instructions) were never executed by the core.

* **Contradictions (a head the core never executed but BGB did, DMG mode):** none in the 883 lineages of the first nine corpora. In the music-editor corpus there are **six**: `05:517D, 5183, 518A, 5190, 519B, 5249`. They are the branch `ldh a,[$FF26] / bit 0,a / jr z` of `05:5177`, `05:5243` followed by `ldh a,[$FF12] / and $F0`: **NR52 bit 0 (sound channel 1 is on) and the initial volume of NR12** choose between two cursor tables of the editor (`0xD8A3`, `05:51B5` / `05:51BF`, `wram_hram_jp.md` row `0xFF12`). The core does not emulate the sound registers, NR52 bit 0 never reads 1, the branch never ran there; BGB's APU reports channel 1 as on while the game's sound driver plays it. So this is a **limit of the core that BGB closes** (C: code and BGB hit).
* **Super Game Boy.** BGB's default `SystemMode` is "automatic", which switches to a Super Game Boy for this ROM and runs **50 more heads (144 instructions)**, all in `00:1D38-1EA0`: the SGB command-packet sender and the border / mask transfers (`0xFFC3` `sgb_present`, `0xFFC4` `sgb_mask_active`, bank `0B` data, §2). The never-executed list of the core (DMG path) contains them; with `SystemMode=2` BGB executes them already during the boot. This is why every number above was measured in DMG mode. The border it draws is rebuilt from bank `0B` and compared with BGB in §16.13 (5).
* **Not reproduced: 625 heads (4.2 %), in banks `09` (310 heads, 1,188 instructions), `04` (179) and `07` (39).** The one transition examined (the print menu of 17.2) differs by timing: the screen load `1B:00 → 1B:01` lasts 44 frames in the core and 40-41 in BGB, so a key press timed on one is ignored by the other (C). These heads are covered by the coverage runs of §13.9.
* **Not replayable with the joypad alone: 1,872 heads (12.6 %).** Their only witnesses are forced runs (RAM pokes), the two-core link exchange or long unattended runs: bank `07` 551 heads (mostly the link-cable exchange `07:4000-51B6`, **I**: BGB did run the exchange in §16.6 row 7 but without a head trace), bank `0A` 394 heads / 2,494 instructions (the sensor driver bank; what keeps them off the joypad-only runs was not looked for), bank `05` 219, bank `09` 196, bank `00` 190, and 53-111 each in banks `02`-`04`, `1F`.
* **Printer-only: 308 heads (2.1 %)** have no witness without a printer (a head that has a joypad witness which BGB did not reproduce stays in the "not reproduced" row, even if a printer lineage also executes it: six heads of bank `06`, `06:605A 6373 6376 63A7 63AA 724E`). Three BGB runs with the printer helper attached (a single photo with the comment card, three photos, the TRIPY-H score) with logging breakpoints on these heads (`bgb_print_run.py --heads`, `bgb_dj_print.py --br`) hit **147 of them (545 instructions)**. The other 161 (923 instructions) are treated below. With these printer runs BGB has re-hit **12,201 heads (82.1 %) and 46,944 instructions (81.2 %)** of the core union.
* **The other 161 heads: 156 hit in BGB, 5 explained (C, `tools/jp/bgb_left_heads.py`).** This brings BGB to 12,357 heads, 83.2 % of the core union. Most are not printer code: their first run in the core only happened to start from a printer session. Keys alone reach them, and [`left_heads.csv`](../roms/jp_rev_a/experiments/bgb_retrace/left_heads.csv) gives the scene of each.
  * *Without a printer (133 heads):* the calibration at power-on with a blank calibration record; the four shots of a panorama; interval shooting with 29 photos in the album; the eighth MONTAGE layout with each palette of the options; Space Fever II up to its third boss; RUN in the parlor.
  * *With the printer helper (23 heads):* a print cancelled with B; the three printer errors (status `0x80`, `0x40`, `0x20`); a refused data packet (`0x10`); a printer that answers "printing" at once (`0x06`); the horizontal panorama with a stock picture in a slot, and with four empty slots.
  * *Not reachable in BGB (5 heads, `0A:40A2`, `40A9`, `40B2`, `40BA`, `4138`):* the live view enters or leaves register set 0 only when the light changes, and BGB's sensor always gives the same picture (§18.9).
    * *The core's sensor model runs all five (C, core; `tools/jp/sensor_set0_run.py`, [`set0_light.csv`](../roms/jp_rev_a/experiments/bgb_retrace/set0_light.csv)).* Only the light is changed in the live view, no RAM is poked. From a room to direct sun, set 1 gives way to set 0 at C = `0x001F`; back at a window, set 0 gives way to set 1 at C = `0x0048`. The floor C = `0x0010` is applied with a white object in direct sun.
    * *Real cameras do the same (C, hardware).* The recordings `cam2_Normal_use.csv` and `cam2_Violent_exposure_change.csv` (`sensor/more_recordings/`) show five switches from set 0 to set 1 and five back, at the same two values of C, and C held at its floor.

The coverage claims of §13 therefore stand with these refinements: what the core executed is, to 81 % by heads, independently reproduced by BGB; BGB found nothing that contradicts the "never executed" list except the six APU-gated heads, and the SGB packet sender; the remaining 19 % of the core union is not refuted, it is **untested in BGB** (a categories list, not a claim of error).

### 17.8 The page layouts of the print job: the scripts at `08:552E-723D` and the progress packets at `08:54DE` (C)

The printer is fed band by band (one band = 2 tile rows × 20 tiles = 40 tiles = 640 bytes, 9 bands = the 144 lines of a screen). What goes into a band is not built by a screen routine: it is described by a **layout script** in bank `0x08`, a list of two-byte descriptors {byte 0, flags}, one per tile.

* **How it is read (C).**
  * `00:3118` (print state 3) takes the word `Mode1D_LayoutScriptPtrs[0xDB6D]` (`00:32E8`: `552E 57FE 5CAE 656E 6F6E`), adds the byte offset `0xDBC0` (+0x50 per band), and copies 40 descriptors from bank 8 to `0xDB70` (`00:3214`).
  * `00:3161` then renders them into the band buffer `0xCF00`, and `00:32F2` sends it.
  * For each descriptor:
    * flags bits 0-1 choose an entry of the source table `0xDB4D` ({lo, hi, bank}): the photo in SRAM, the info page at `0xC000`, or one of the three 2 KiB chunks of a wild-frame page (§16.13);
    * byte 0 × 16 is the offset of the 8 × 8 tile in that source (an absent photo, bank `0xFF`, gives a blank tile);
    * bit 6 = blank tile;
    * bit 4 = the tile is turned by 90° clockwise (`00:3249`: the 8 × 8 bit matrix is transposed, out(x,y) = in(y,7-x), simulated);
    * bit 5 = double indirection: byte 0 is a plain byte offset, the byte found there in source k is the tile number, and the graphics come from source k of the second table `0xDB5D` (layout 0 uses it for its border);
    * bit 7 = last band of the printer page (`0xDBC6`);
    * bit 3 = last page of the job (`0xDBC5`, bottom margin).
* **The five scripts (C for the bytes and the flags; the page pictures are I except layout 1, printed in BGB with a wild frame in 17.5a: three printer pages of 3, 7 and 5 bands, the photo on page 2, C).** Each photo page uses every photo tile `0x00-0xDF` exactly once, each frame tile exactly once, and the page lengths agree with the per-page progress words of `Mode1D_ProgressTbl` (`00:30F9`: step × bands = 819, 819, 819, 816, 819).

| `0xDB6D` | script | size | printer pages × bands | content |
|---|---|---|---|---|
| 0 | `Print_Layout0_Plain` `08:552E` | 720 B | 1 × 9 | 20 × 18 tiles: 16 × 14 photo tiles in rows 2-15, the 136 border tiles (flags `0x21`, indirect) around them |
| 1 | `Print_Layout1_Framed` `08:57FE` | 1,200 B | 3 × (3, 7, 5) | the framed print of 30 tile rows: page 1 = a blank row and 100 tiles of chunk 1; page 2 = the photo between 56 tiles of chunk 3; page 3 = 28 tiles of chunk 1, 128 of chunk 2, 24 of chunk 3 and a blank row (336 distinct frame tiles = the wild-frame page) |
| 2 | `Print_Layout2_FourPhotos` `08:5CAE` | 2,240 B | 4 × 7 | one photo per printer page (sources 0-3), 2 blank tiles each side |
| 3 | `Print_Layout3_FourPhotosRotated` `08:656E` | 2,560 B | 4 × 8 | one photo per page (flags `0x10` + k), every tile rotated and the tile order transposed: 14 columns × 16 rows between blank tiles |
| 4 | `Print_Layout4_InfoPage` `08:6F6E` | 720 B | 1 × 9 | the info page built at `0xC000` (source 0, tiles `0x00-0xBB`, white tiles `0xC0` / `0xC1`) |

`0xDB6D` is 0 for the plain print (`08:462D`), 1 for the framed one (`08:467A`), 4 for the info page (`08:475F`) and `($D5EA xor 1) + 2` for the 4-photo job (`06:5B22`); which of layouts 2 and 3 is the sideways one is I. `08:54DE-552D` (80 B) are the 16 progress-bar packets: VRAM-queue streams {`0x9A`, `0x22 + k`, `0x01`, tile, `0x00`} (`0xA9` for k = 0, `0xAA` for k = 1-14, `0xAB` for k = 15) pushed by `Mode1D_AdvanceProgress` (`00:3515`) with `BC = 0x54DE + 5 × min(acc_hi >> 3, 15)`. The whole 7,520-byte span `08:54DE-723D` is printer data (the progress packets and the five scripts, reached through `Mode1D_AdvanceProgress` and the pointer table `00:32E8`); every byte of it is decoded above, none of it is screen tile data or an SRAM test pattern.

### 17.9 Tools of this section

* `tools/jp/bgb_printer.py` (printer helper), `bgb_print_run.py`, `bgb_dj_print.py`, `dj_route.py`, `dj_print_probe.py`, `dj_screens.py`, `print_explore.py`, `album_nav.py`, `bgb_link_sniff.py` (17.1-17.6); `printer_status.py` (status injection in the core, §16.16); `blocks.py`, `bgb_trace_core.py`, `bgb_trace_plan.py`, `bgb_trace_run.py`, `bgb_never_probe.py`, `bgb_trace_report.py` (writes `trace_report.json`, `confirmed_heads.json`, kept in `roms/jp_rev_a/experiments/bgb_retrace/`), `dj_corpus.py` (17.7). They expect the working-directory layout of the earlier tools (`saves/`, `saves_unl/`, `merged_v8/cov.npz`, `package/…`, `BGB_DIR` pointing to a BGB directory); the results (`trace_report.json`, `confirmed_heads.json`, `printer_only_result.json`, the per-run JSONL files in `results/`, the music-editor corpus `dj_corpus.jsonl`, the printer runs' head hits in `printer_heads/`, which `bgb_trace_report.py` reads as `bgbtrace/ph_*/heads_hit.json`, and the printer logs) are in `roms/jp_rev_a/experiments/bgb_retrace/` and `roms/jp_rev_a/experiments/bgb_printer/`.
* Closed (the five points treated): the BGB retrace is closed, its open rows are covered by the coverage runs of §13.9. The density and frame options and the feed values 0 and 9 were printed in 17.5a. The SOUND II and NOISE pages have no print of their own, their content is on the one score print, 17.6. The meaning of どみーる is closed with a translator's three readings of the coined word (§16.2) and the 15 hot-spot effect icons keep their numbers 0-14 (§16.8). The 20 Pokémon stamps are named (§16.9).

### 17.10 What the printer's own firmware says (cross-check with the Game Boy Printer disassembly)

The [Game-Boy-Printer-disassembly](https://github.com/Raphael-Boichot/Game-Boy-Printer-disassembly) (commit `facfd6d`; read again at `941bc53`, `b425499` and `b8fb26c`) reads the printer's mask ROM (Toshiba TMP87C840, md5 `aa393ec87ccb4220200255ab5adf8ac9`) and runs it in a TLCS-870 emulator. Its `Printer_protocol.md` is the other side of the camera's print code.

Its findings are **C** for the printer: code read and reproduced in its emulator, many confirmed on a real printer. Among them: only multiples of 640 bytes print correctly; 25 tests of an Arduino tester; the mechanism measured on its motor connector (288 encoder pulses per cam turn at 3.92 ms per pulse, about 1.13 s a turn); and, on a second printer, the head strobe on-times of a camera picture (Furrtek's scope measurements). What they imply for the camera is tagged here.

* **The reply bytes.** The printer answers `0x81` then the status in the two exchanges after the checksum, and `0x00` to every other byte. The camera stores the first in `wPrnDevId` (`0xDC28`) and goes on only with `0x81` (17.8, `00:30AB`). Until its mechanism has homed (about 1.58 s after power-on in the printer doc's emulator and about 1.75 s on a real printer, §9, §12 and §14 there), and for ever when the battery or the head temperature is out of range at power-on, the printer answers **`0xFF` to every byte** and never reports `0x80` / `0x40` (printer doc §9): the camera then reads `0xFF`, not `0x81`, i.e. no printer (**I**: the camera side of that path was not run).
* **Status bits the camera tests after a DATA packet** (`Prn_SendData` `00:1A51-1ABD`, **C** for the camera code): `0x10` packet error -> abort (`Prn_SendData_Abort`, `wPrnAbort`); `0x02` busy -> the same band is queued again from the same pointer, without counting it: right, since the firmware discards any data that arrives while it prints (rollback, printer doc §7); `0x01` checksum error -> the band is not counted and the pointer still moves on by `0x0280`.
* **The checksum-error path is not a typo (the open question of §12).** The firmware builds the status byte *before* it compares the checksum, so bit `0x01` arrives **one packet late**, and it rolls back the bad packet at once (printer doc §4, §7; reproduced: `00 01 00`). When the camera sees `0x01` in the reply to band N+1, band N is already gone and band N+1 is stored: not counting the packet and moving on sends one band more at the end; resending the same pointer would have resent band N+1, not N. With this printer no retry can recover band N; the camera's choice keeps the number of bands sent equal to the page height (the lag and the rollback are confirmed on a real printer, tests 1-3 of the printer doc's tester; **I**: the effect on a real camera print is untested).
* **The empty DATA packet is required.** The firmware refuses PRINT (packet error `0x10`, nothing printed) unless an empty DATA packet came first, and refuses a second one. The camera sends exactly one, flagged by `0xDC3D` (`prn_last_chunk`, the end-of-data packet at `00:1C49`).
* **PRINT arguments.** Byte 0 sheets (the camera sends 1; 0 = feed only). Byte 1 margins: high nibble = feed before, low nibble = feed after, in revolutions of the mechanism's cam (288 encoder pulses of 3.92 ms, about 1.13 s each, measured on a real printer, printer doc §12 and §14): the camera's `0x10`, `0x13`, `0x03` (17.3-17.5) are 1 before / 0 after, 1 before / 3 after, 0 before / 3 after (17.5a adds `0x00`, `0x19`, `0x09`: the feed of `1E` from 0 to 9). Byte 2 palette: the camera sends `0xE4`, the identity (`0x00` means the same). Byte 3 exposure: the firmware accepts `0x00-0x7F` (above, it uses `0x40`) and maps it through the table at `CFF6` to a head on-time offset of **−16 at `0x00`, −7 at `0x40`, 0 at `0x74-0x7B`, +1 at `0x7C-0x7F`**; the camera's density slider covers exactly that range with the same default `0x40` (17.3), so "うすい / こい" spans the printer's whole range.
* **Timing the camera must keep.**
  * Inter-byte gap inside a packet: 5.12 ms at most from the end of one byte to the end of the next, or the packet is dropped; that leaves about 4.1 ms of silence at the Game Boy's normal link speed (a real printer accepted a 4 ms pause and refused a 7 ms one, tester test 13; printer doc §3).
  * Silence while not printing: after 123-133 ms the printer clears everything, as an Init would. So the camera must not pause between the last DATA and PRINT.
  * **These are real-time values, not emulator figures** (printer doc §3). Both come from the firmware's timer settings and the board's 8 MHz crystal (X1, on the board photos). The inter-byte limit is timer TC4 reloaded with 20 at fc/2¹¹: 20 × 256 µs = 5.12 ms, counted from the end of one byte to the end of the next. The idle reset is 13 main-loop ticks of TREG2 10 × fc/2¹³ = 10.24 ms, so 123-133 ms after the last byte (124-134 ms in the printer doc's emulator, 124-125 ms on a real printer).
* **The camera keeps both, with margin** (C for the core; `tools/printer_timing_check.py`, [`roms/hello_kitty/trace/printer_timing_kitty.txt`](../roms/hello_kitty/trace/printer_timing_kitty.txt)).
  * The test: three album print jobs of the Hello Kitty ROM, timed byte by byte in the core. Its printer driver is the Japanese one (every `Prn_` routine the same, `disasm/jp_counterparts_kitty.csv`).
  * The longest gap between two bytes of a packet is 1.34 ms (a byte takes 0.98 ms on the link).
  * While the printer holds the data and waits for PRINT, the camera polls it with INQUIRY, leaving 90.2 ms of silence between two packets (the longest silence before PRINT; the last INQUIRY to PRINT: 62 ms). Each byte restarts the printer's idle count, so the job is never cleared.
  * One silence of 190 ms follows a job that the stand-in reports finished (status `00`). A real printer would idle-reset there, which loses nothing, since the job is printed.
  * Busy (`0x02`) appears 26 ms after PRINT and lasts the whole job: about 10.2 s for nine bands and no margin, nine cam turns of 288 pulses at 3.92 ms. After it, `0x04` stays until the next Init or the idle reset (printer doc §3, §6, §9).
* **What this means for the BGB helper (17.1).** `tools/jp/bgb_printer.py` models the replies from Arduino captures of a real printer. It differs from the firmware in four points:
  * it reports `0x01` in the same reply (the firmware one packet late) and keeps the flagged band;
  * it answers `0x06` at once after PRINT (the firmware sets busy 26 ms later);
  * it drops to `0x00` after the job (the firmware keeps `0x04` until Init or 125 ms of silence);
  * it does not check for the empty DATA packet.

  None of these changes the runs of this section, which never flagged a checksum. The `PRN_ERR` runs of §16.16 inject the status byte directly.

### 17.11 A real camera and a real printer: a logic-analyser capture

`link_protocol/real_datalogs/Game_Boy_Camera_print_sessions.sal`: the link port between a camera and a Pocket Printer recorded at 24 MHz for 181 s, six print jobs (eight PRINT packets); decoded by `tools/sal_read.py` and `tools/real_link_logs.py` (`print_sessions_packets.csv`, one row per packet; `report.txt`). What it shows against 17.1 and 17.10:

* **The packets of the camera's driver, byte for byte.** 1,005 packets, every checksum good: 6 INIT, 68 DATA (60 of 640 bytes, uncompressed, and 8 empty, one before each PRINT), 8 PRINT, 923 INQUIRY. Every reply starts with `0x81` (`wPrnDevId`). PRINT arguments: `01 13 E4 40` (two jobs), `01 03 E4 40` (two jobs), and a long job sent in three PRINTs, `01 10 E4 40` after 3 bands, `01 00 E4 40` after 7, `01 00 E4 40` after 5, followed by a 9-band photo `01 13 E4 40` (17.5a: 1 revolution before / 0 after, then none, as the multi-photo job of 17.5 does).
* **The print counter `0xDA9C` counts photos, not PRINT packets (C, code and BGB; `tools/jp/bgb_print_options.py`).** Three photos printed as one job add 3, and a single photo adds 1. A framed print sent in three PRINTs adds 1. A photo with its comment card adds 2. By this rule the eight PRINTs above add 6, as the long job is one print sent in three (I: the camera's own counter was not read).
* **The reply model of 17.1 holds.** DATA after INIT or INQUIRY → `0x00`, DATA after DATA → `0x08`, empty DATA and PRINT → `0x08`, then INQUIRY → `0x06` (busy and full) for the whole job: 134 to 146 polls per 9-band job (17.1's "≈140"); after it `0x04` once and the camera goes on (the long job: `0x04` twice, `0x00` twice). In the last job an INQUIRY came between the empty DATA and PRINT (20 ms before PRINT) and PRINT answered `0x04`; the job printed.
* **Timing (real).** Bytes inside a packet 1.10 to 1.34 ms apart (median 1.16; the core: at most 1.34 ms, 17.10; the firmware drops a packet after about 4.1 ms of silence, 5.12 ms from the end of one byte to the end of the next). A 640-byte DATA packet lasts 0.753 s and the next one starts 50 ms after it ends; PRINT comes 31 ms after the empty DATA: no silence approaches the printer's 125 ms idle reset. While the printer works the camera sends INQUIRY every 100.5 ms: 89.2 ms of silence (the core: 90.2 ms, 17.10) and an INQUIRY packet of 11.35 ms (10 bytes about 1.16 ms apart).
* **Busy time (real).** Busy is already set at the first INQUIRY, 113 ms after PRINT (17.10: the firmware sets it 26 ms after PRINT), and lasts 13.4 to 14.6 s for a 9-band photo: 13.4 s with margins `0x03` (3 revolutions of feed), 14.5 s with `0x13` (4), so a revolution is about 1.1 s and the nine bands about 10.1 s (17.10: 1.13 s and 10.2 s). Replayed through the printer firmware in its emulator (the eight PRINTs of the capture, their bands and margins), the busy times match with a cam revolution of 282 encoder pulses (±1) at 4 ms per pulse, about 1.13 s: the same time as the 288 pulses of 3.92 ms measured on a real printer (printer doc §12; C, real and the printer's emulator). The printer doc (§9 there) uses this capture's 100.5 ms poll period.

