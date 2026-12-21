[README](../README.md) · [Section index](index.md)

## 1. Toolchain, reassembly procedure and disassembly status

### 1.1 Toolchain and reassembly procedure

```
rgbds v1.0.4  (rgbasm/rgblink/rgbfix)  — installed, matches what mgbdis's Makefile expects
mgbdis master — github.com/mattcurrie/mgbdis, commit 95d951a (after the v3.0 tag: the `.data:LEN:WIDTH` row width and `.padding` blocks are not in v3.0), used for the static disassembly pass
```

Procedure (byte-exact, verified working). mgbdis v3.0 has no `--sym` option: it reads `<rom basename>.sym` from the folder of the ROM, so the symbol file must sit beside `pocketcamera_jp.gb` under that name:

```bash
cp roms/jp_rev_a/pocketcamera_jp.sym /path/to/rom/folder/            # beside pocketcamera_jp.gb
python3 mgbdis.py --output-dir disasm_labeled pocketcamera_jp.gb
cd disasm_labeled
make            # runs rgbasm -> rgblink -> rgbfix -> md5sum
# md5sum must print fdcfe686cf4df461e870b6e53b2b5a8b
```

Optional readability pass (does not change a byte, checked by the same md5): `python3 mgbdis.py --print-hex --output-dir out pocketcamera_jp.gb && python3 tools/sym_fix.py out --tables --const && (cd out && make)`.

* *Why it is needed.* mgbdis v3.0 prints a label for *any* 16-bit operand equal to the address of a label of the current bank (or of bank 0 below `0x4000`), whatever the operand means: `ld bc, Label` for a byte count, `ld [Label], a` for an MBC register write, a far pointer read in the wrong bank, a word table as `db $lo, $hi`.
* *What it fixes.* `tools/sym_fix.py` rewrites the cases that the code itself decides: 74 MBC writes, 28 byte counts and 3 sprite positions in `bc`, 39 far-pointer loads, 1,762 + 246 word-table rows as `dw`, 259 `{lo,hi,bank}` rows as `dw Label` + `db BANK(Label)`. What is left of the artefact is cosmetic (a number printed as the label that happens to share its value).
* *The L4 steps.* `--ram` writes every WRAM / HRAM operand with its name from `roms/jp_rev_a/disasm/ram_names_jp.csv` and adds `roms/jp_rev_a/disasm/ram_jp.inc` to the listing (§2.13). `--const` (it implies `--ram`) writes the modes, key masks and hardware flags as constants from `roms/jp_rev_a/disasm/const_names_jp.csv` (§2.14). Without them the listing keeps the raw `[0xD5CE]` and `ld a, $19`.

#### 1.1.1 The complete symbol file (`pocketcamera_jp.sym`, `disasm/sym_*_jp.csv`)

`pocketcamera_jp.sym` now covers **every byte of the 1 MiB ROM**: 5,351 labels and 7,566 lines in mgbdis v3.0 syntax (`BB:AAAA Name`, plus the block types `.code:LEN`, `.data:LEN[:WIDTH]`, `.text:LEN`, `.padding:LEN`).
Bytes by type:

* code 117,627: the 60,449 instructions of the trace, so every `.code` block starts on a proven instruction and the disassembler agrees with the trace on every boundary;
* data 861,440, with a row width per structure: 2 for word tables, 3 for `{lo,hi,bank}` far pointers, 32 for tile maps, 16 for tiles;
* padding 69,494 (2,187 B less than before the L3 pass): fill that sat inside tile tables and maps is typed with its table, and only runs of 0x00 are padding (runs of 0xFF are data);
* text 15: `MAIN PASS` at `00:2E88` and the SRAM check string `Magic` at `02:4000`.
It is **generated, not hand-edited**: `tools/sym_build.py` builds it from two layered tables,
`roms/jp_rev_a/disasm/sym_names_jp.csv` (`bank,addr,name,conf,note,source`: later layers win: assets < auto < hand < fixes) and `roms/jp_rev_a/disasm/sym_types_jp.csv` (the block rows), and the trace `roms/jp_rev_a/trace/trace_jp.json`:

```bash
python3 tools/sym_build.py pocketcamera_jp.gb --names roms/jp_rev_a/disasm/sym_names_jp.csv --types roms/jp_rev_a/disasm/sym_types_jp.csv --trace roms/jp_rev_a/trace/trace_jp.json --out pocketcamera_jp.sym --report
```

To rename or retype something, edit a row of the two CSV files and rebuild; the builder refuses duplicate names, a label inside an instruction, a hole or overlap between blocks, and a `.padding` block that is not one repeated byte.

*Naming.* `Module_Verb` in PascalCase (`Album_DrawPhotoNumber`, `Cam_Calib_ValidityCheck`, `Sfx1_Init_3B_EraseAnim`); a data asset carries its type, bank, address and consumer: `Gfx_17_5500_Unused_MainMenuTiles` (2bpp tiles), `Map_24_4B20_PenMenuSizePanel0` (tile-map rows), `Src_BB_AAAA_Owner` (loaded through a far pointer, destination class unknown), `Sheet_<Name>_BB_AAAA` (a Spriters Resource sheet), `*_Part<addr>` (a continuation of the same asset). Each name has a confidence tag in the CSV: **C** confirmed (code read, README, emulator), **I** inferred (consumer or neighbour evidence), **?** doubtful: 5,271 / 80 / 0 (3,499 / 1,666 / 169 before the L3 pass ).
*Where the names come from:*

* the 134 trace roots and the hand names of the earlier passes (README sections);
* the WRAM map (§2), for variable-driven names;
* the table-driven extents: message strips 15 x `0x280` bytes, heads 24 x `0x380`, the credits rows 234 x 32 bytes, the Album B slots, the stamp tables of `04:5337`, the pen-menu panel tables of `04:67A5`/`67EF`/`6839`;
* the TCRF and Spriters Resource sheets (`roms/jp_rev_a/assets/spriter_sheet_map_jp.csv`, `roms/jp_rev_a/assets/catalog_jp.csv`), for graphics;
* for 22 ranges, the picture of the bytes (`roms/jp_rev_a/disasm/sym_unconclusive_banks/`).
A load site only counts as a far pointer when the immediate really reaches the banked helper unchanged: `ld hl,TABLE` + `add hl,bc` + `ld a,[hl+]` (a pointer table of the current bank, as in the pen-menu builders) is not one, while `ld hl,BASE` + `add hl,de` (a digit-indexed tile table) is.

*The L3 pass (the 1,239 `I` names; `roms/jp_rev_a/experiments/l3_names/`).*

* *Method.* Every name tagged `I` got a BGB watchpoint: execute on the first byte of a label inside a `.code` block, read over the bytes of any other label (`tools/jp/l3_targets.py` -> `targets.csv`). The hits were logged with the reader's program counter, mode and state over the 206 organic replays: one per mode / state signature (`bgb_span_read_probe.py --targets`, three runs of 420 watchpoints per replay, each with the control `Mode_Table`; `l3_hits.csv`). Then they were logged over the 22 scenarios that a replay cannot reach: printing, D.J. print and performance, link exchange between two BGB instances, SHOW menu, Run races (`wram_probe_scen.py --wp-file`, `scen_hits*.csv`). `tools/jp/l3_verdict.py` compares the hits with the modes a name gives (`verdict_bgb.csv`).
* *Results*, all C:
  * 808 names seen at work in BGB (726 in the replays, 82 in the scenarios);
  * 13 more seen in other screens than the one their name gives: shared assets and tables, where the name gives one consumer and the note lists the others;
  * 265 executed or read in the organic runs of the core emulator only (`coverage/results/merged_state/cov.npz`, flags of runs with no state poke in their lineage; reads also give the mode);
  * 72 on paths no run reached, whose role the code fixes: the font glyphs, the routines that pack a D.J. tune for SRAM, the hot-spot tile helpers, the D.J. field markers, the link result screens `Link_ShowScreenA` / `B` and their tiles, the podium tiles copied as `0x1B0`-byte blocks when the chick or the mole wins.
* *Renamed:* 20, from what the code reads there. The `Kana_2A_*` and three `Sheet_..._2A_*` parts are glyphs of the name / comment font (`Font_2A_xxxx_GlyphCC`: code c at `2A:4000 + (c-1) x 32`). Six `TileGap_10_*` are glyph slots of the D.J. printer font (`DjPrintFont_10_*`); four are read by the D.J. score print in BGB, although the display study of §16.24 filed them as scrap because its runs never printed. Four `TileGap_19_*` lie inside the podium copies (`Gfx_19_7160 / 7310_Run_PodiumSetup_Part*`).
* *Proven unused:* 52 have no reference and were neither executed nor read in any organic run, so they joined the rows proven unused. No label, pointer, table word or banked copy range (`ld a,BANK ... ld hl,ADDR ... ld bc,LEN`) covers them, and no code falls into them. The six TCRF graphics among those rows are copied to VRAM with their tile blocks but never displayed, as TCRF says; they keep their final `I`.
* `tools/make_doubts.py` lists any `I` name that is neither confirmed nor proven unused (group `inferred`): 0.

*What is not settled* is listed in `roms/jp_rev_a/disasm/sym_unconclusive_jp.md` / `.csv` (0 rows: every `?` name plus the `I` names of the groups below, with their best guess, evidence and what would settle each). The list is empty.

* *Its last 14 rows* were 13 spans classified by content only (map rows vs tiles, `_Aux` / `_Unref`) and the lone `ret` byte `Sfx1_Data_4362`. They had no pointer anywhere in the ROM. They were watched in BGB with read watchpoints over the 206 organic replays, one per mode / state signature (`tools/jp/bgb_span_read_probe.py`, `roms/jp_rev_a/experiments/span_reads/span_reads.csv`; control `Mode_Table`, read in every replay): 0 reads and 0 executions, so they joined the rows proven unused.
* *Sound handlers.* The 94 effect handlers of bank 1F carry the name of the id they play and are C: sounds are tagged by function / caller, never by ear (§2.14, *Sound ids*).
* *Run mini-game.* The last name, `Run_FlagUpConfettiDone` (`09:66A5`), is C. It returns Z when the flag is hoisted to the top (`wRunFlagY` = 2: a y coordinate, `0x74` = the foot) and all confetti has fallen off. A BGB race run saw it return 0 2,316 times with the crown and the celebration (`roms/jp_rev_a/experiments/run_race/flag_up_confetti_bgb.txt`).
* *Rows proven unused.* 95 rows proven unused are listed apart (`roms/jp_rev_a/disasm/sym_settled_unused_jp.csv` and the last section of the md, with the proof of each; not counted as doubtful):
  * 23 pieces of code and data that nothing reaches (the trace has 0 unresolved indirect jumps; three were also watched in BGB with 0 hits);
  * the second set of ball-head frames `16:7380-7980` and the two slide tables that list them, which no code loads;
  * 7 TCRF graphics never on screen in organic runs, whose TCRF match is confirmed.

  Which rows are set apart, and the per-row "why" and "to settle" texts that replace the group texts, are in `roms/jp_rev_a/disasm/doubts_overrides_jp.csv` (status `final` or `open`), read by `tools/make_doubts.py`.
* *The 70 mode-state handlers* were placed in the screen flow by one BGB watchpoint pass of 115 runs: corpus replays, guide paths, printer, D.J. editor, link runs, and receiver-initiated link exchanges between two BGB instances, Japanese-Japanese and Japanese-international in both directions (`tools/jp/mode_state_wp.py`, `bgb_link_rx.py`, results in `roms/jp_rev_a/experiments/mode_state_wp/`). All 70 ran, each only in the mode its name gives, and the 25 of them named after a state only in that state; no name is contradicted. A handler seen running in the screen its name says is confirmed: the 70 are tagged C (the evidence is in each label note); the role in the rest of each name is still read from the code.
  * `Mode1D_InterleaveTileRows` runs only for descriptors whose flag byte has bit 4 (`00:31B4`), which only `Print_Layout3_FourPhotosRotated` has. It ran in the panorama print of the row pick (`wOpt3ToggleB` = 0; a corpus entry ending in `18:01`, then A presses with the printer helper: 4 pages).
  * Four of them were reached only in a **forced** run. In every BGB-to-BGB receiver-initiated exchange (also at real speed with `-headless`, and across the two ROMs), the first 2,048-byte thumbnail page arrives after the game's 180-frame deadline (`wLnkHalfDone` = 1 at the end, message `0x0C` already shown). The project's own core sends it in about 130 frames (`link_protocol/sniff_logs/flow2_*`). So the deadline was disabled (one byte of a ROM copy, `07:4ACE` `dec [hl]` -> `nop` in `Link_TimeoutTick`). The exchange then completes, and `Mode0E_State07_ExchangeBarsA` (initiator), `State0D_PickSecond`, `State0E_ResponderConfirmSend` and `State0F_Ready` (responder) each run in their own state.
  * `State0E` is the sending responder's confirmation dialog (A sends, B refuses with `0xEF`, §14.3). Its counterpart on an initiator that sends, `Mode0E_State05_InitiatorConfirmSend`, is the same dialog: A -> state 06 and the photo is sent, as in the sender-initiated runs; B -> state 02, choose another photo. The byte timing of the BGB link stays the open point of §16.10.
* *Groups of the list before the L3 pass.* The 75 small unread data blocks, the 17 far-pointer assets of unknown extent, and the 41 Run, 19 keyboard / glyph and 12 arrow names are settled or reduced to the rows above (see *The L3 pass* below).
* *Pictures.* All the graphic ones are on one sheet: `roms/jp_rev_a/experiments/unidentified/open_assets.png` (§16.23; a snapshot, 154 rows in the csv, most of which the L3 pass settled: the list above is the current one). The really unused ones are on `really_unused.png` (§16.24 and the section under the map at the top). Bank pictures of the unresolved data are in `roms/jp_rev_a/disasm/sym_unconclusive_banks/` (`tools/bank_pics.py`; orange = span in the list, blue = other `?` asset).
Limits: names are inferred from code, README, WRAM map, TCRF, Spriters Resource and the pictures; they are not hardware-verified. the stamp banks are relabelled exactly from the code tables (`2D:7000` included, §16.24); the 96 effect slots of bank `0x0A` and the 14 hot-spot helpers of bank `0x03` are settled (§16.28).

*The L3 pass and the effect-slot pass (§16.28).*

* The names C / I / ? 3,499 / 1,666 / 169 -> 5,271 / 80 / 0. The two passes gave 3,793 / 1,444 / 0; then came the 110 `Jump_` names and the 8 stamp / thumbnail table names, the 30 mode-state tables and the 70 mode-state handlers seen in BGB, the 94 sound handlers named after the caller of their id, and the L3 pass below.
* The doubtful rows 610 -> 0 (36 rows proven unused set apart, 14 more); distinct doubtful bytes 50,221 -> 0.
* The md5 round trip is unchanged, also after `sym_fix.py --tables`. `08:54DE-723D` is typed as `Print_ProgressPackets` and the five `Print_Layout0` to `4` scripts (§17).
* Every change of a label is in `roms/jp_rev_a/disasm/renamed_jp.csv` (2061 rows against the start of the pass: 561 renames with old / new tag and the reason, 1353 names kept with a better evidence tag, 122 labels removed, 25 new).

What settled the rows (all C from the code unless a row says otherwise):
* **Loaders the copy-site scan does not see.**
  * `Parlor_LoadPage` (`04:73EF`) walks lists of 7-byte records `{src, bank, dst, len}` (`Parlor_PageTbl`, `04:7436`: 7 records, `1D:6B00` / `7300`, `1C:4000` / `4800`, `21:5A00` / `6200` +`0x800` each, `21:6560` +`0x10`). They load eight spans of the SHOOT-parlor tile pages that were `?` (`_Aux` / `_Unref`).
  * `SpaceFever_CopyTextRows` (`07:68D6`).
  * The numeral tables indexed by value (`swap a`, x16 or x32): Album page numbers, D.J. title and tempo digits, hot-spot editor numbers, COMPOSE photo number, interval digits.
  * The **glyph font `2A:4000`**: 256 slots of 32 B, read by `Kb_LoadGlyphList` (slot lists A / B / C at `09:53D3` / `53F5` / `5417`: `n, slot` = n glyphs, `0x80+n, slot` = n copies) and by `Glyph_LoadFromCharCode` (`09:4802`, slot = char code - 1; base `0x6000` for the small kana). The 17 "unread gaps" of the Spriters stamp sheet in bank `0x2A` and the block `2A:59FF` are bytes of glyph slots that the coverage log shows read in full.
* **Fill-run splits hide extents.** A run of 16+ equal bytes becomes `.padding`, which cut tables and maps in two and left `Data_BB_AAAA` placeholders (75 of them) whose owner was the table around them; maps carry their `0xFF` / `0xFD` fill rows (columns 20-31 and rows after the copied span), counted with the map.
* **Names that embed a caller go stale** when function labels are refined: 115 asset names carried an owner from an earlier label set (`renamed_jp.csv`, reason "stale owner label").
* **False labels.**
  * `09:6000` (`OwnerCard_LoadNameGlyphs_Gfx6000`) was made by `ld hl,$6000` with `C = 0x2A` (a pointer into bank `0x2A`). It cut the last three entries off `Mode21_StateTable` (15 states = `09:5FE7-6005`) and was removed.
  * A scan for the same shape (a bank put in a register, then `ld hl,imm` equal to an auto label of the current bank) found 23 sites. Of the eight read by hand, seven (`06:5000`, `07:5340`, `09:5790` and four more) are real local tables that share their address with a far target, and `06:4008` is a sprite position (below).
  * The auto labeller turns any executed 16-bit immediate that equals a ROM address into a data label, and `ld bc,$xxxx` is also how the code sets a **sprite position** for `Oam_AddMeta_*` (B = x offset, C = y offset). Reading the keyboard, slide, arrow and Run code found 19 false labels of that kind: `00:3780`, `00:3818`, `00:3878`, `00:3910`, `00:3D81`, `00:3E54`, `00:3F78`, `04:5018`, `05:5048`, `06:4008`, `06:7034`, `06:706C`, `08:5033`, `08:5833`, `08:5A59`, `08:6244`, `08:6259`, `08:6A44`, `09:6874`. Six of them cut `Blit_ShiftTbl`, which is the whole of `00:3800-3FFF` (8 pages of 256 bytes).
  * They are removed (list in `renamed_jp.csv`, reason "sprite position of an Oam_AddMeta call"), and the tables they cut are whole again. `tools/sym_fix.py` knows the pattern (`COORD_CALLEES`, `bc_coords()`): the operand is printed as `$XXYY` in the listing's coordinate form, not as a label.
* **Four groups read from the code (C unless a row says otherwise).**
  * *Run mini game* (41 rows to 1): the player, rival and confetti sprite animations are lists of `{meta id, duration}` pairs run by `Run_DrawMeta` (`0xFF, n` jumps to entry n); then the line-up logic, the landing states, the finish-line x formula and the podium banner. `Run_OffscreenTest` tests whether a scaled position is off screen.
  * *Keyboard and glyph* (19 to 0): the name-entry key pages; the cursor index to key position tables (`Kb_Page1..3_NavIndexToPosTbl`, read by `Kb_NavigateGeneric`); the voiced / semi-voiced mark maps `Kb_DakutenMapTbl` (key `0x30`) and `Kb_HandakutenMapTbl` (key `0x31`). The maps are records `{first code, count, new first code}` that move the character before the cursor to its dakuten or handakuten form.
  * *Main-menu slide* (18 to 2): the strips are 10 frames A (`16:6980-7D7F`, 32 tiles each) and 7 frames B (4 in bank `0x16`, 3 in `0x11`, 80 tiles each). Frames A are the **camera ball head animation** in the centre of the main menu (`Gfx_16_*_MainMenu_BallHeadAnim_F0-F9`). `MainMenu_SlideA_Tbl2` / `Tbl3` (`07:7C33` / `07:7C3F`) have **no caller in the Japanese or the international ROM**, so frames 5-8 of strip A (`16:7380-7B7F`) are listed only by dead tables; they are in the really-unused list (§16.24).
    * **These four frames are assets of the camera ball head animation played when Up / Down is pressed on the main camera menu (SHOOT, VIEW, PLAY).** Checked in BGB: a replay from the title (Start, then Down / Up / Left / Right on the upper page, and the same on the lower page after Select), with read watchpoints on all ten frames and on the four tables. Only frames 0-4 are read (Tbl0 forward 6B80 / 6D80 / 6F80 / 7180, Tbl1 backward), never 5-8 and not 9. The head that animates on Up / Down is made of frames 0-4, and 5-8 are its second set: the same 8 x 4 tile block with 10 or 11 of the 32 tiles changed against frames 0-3, all among the last 16 (the lower rows: the collar, redrawn for the body of the lower page, §16.24). Frame 9 is the resting frame of the lower page (`MainMenu_LoadIconTilesA`, `07:7827`).
    * Evidence C for what they are and that nothing loads them in this ROM; the four names are C.
  * *Arrows* (12 to 0): the arrow and cursor drawing routines (D.J. title arrows, hot-spot editor arrows, ...), each with its `Oam_AddMeta` meta list.
* **Loader hunt and read checks.**
  * Two more loader kinds: **indexed font and record-list loaders**. Examples: the printer text font `10:7600-7FFF` (slot k = `0x7600` + 16 k, read by `Gfx_Copy16FromBank10` with character codes from the row tables); `10:7A80` / `10:7B80`, the TCRF SOUND icon, printed by `DjPrintRow_S2WaveTitle` when `0xD985` = 1; the Shoot timer and digit tables `17:4000` / `4200` / `4820`; the comment-card digits `21:4D00` / `4E00`, `1E:6590`, `21:7BC0`, `23:7DC0` / `7E20`; the Parlor maps `23:7280` / `24:60A0` / `24:6140` / `24:62E0`.
  * Two stray blocks were checked on the real BGB with **logging watchpoints**: a `-wp` read / execute watchpoint writes a line per hit and emulation goes on, and a control watchpoint on bytes that certainly are read proves that a count of 0 means "not read".
    * `02:46E6` (3 bytes `00 C0 00` after the `jp` at `02:46E3` of `Photo_SaveReceived_Far`), on two linked BGB instances during a photo exchange (`tools/jp/bgb_link_wp.py`): the receiver executes the `jp` and never reads the 3 bytes.
    * `04:4D09` (18 bytes after the `ret` of `Mode0F_State09_EraseOne`, which read like 9 `{frame, duration}` pairs), on the replay of the corpus entry that erases one photo (`tools/jp/bgb_wp_probe.py`): the state ran twice and the 18 bytes were never read.

    Both are `Unused_*` labels (evidence I for the verdict, C for the BGB check).
* **The 30 auto-named mode-state tables.** Each has a name taken from the code of its reader and tagged C, with the decoded bytes in the label note.
  * The SHOOT parlor (mode `0x01`) keeps, per page, a table of `{y; x}` cursor positions (`Parlor_PageA_CursorPosTbl`, read by `Parlor_DrawCursor`) and a table of `{mode; state}` targets (`Parlor_PageA_TargetTbl`: the five items SHOOT / ITEMS / MAGIC / CHECK / RUN). It also has a cursor graph read by `Parlor_MenuInput`: one offset byte per item, then `{new-key mask; next item}` pairs ended by 0 (`Parlor_PageAB_NavTbl`, 34 B, once typed as a tile map).
  * The MAGIC menu (mode `0x16`) has its item -> state tables, cursor positions, icon-pair tables, the far-pointer tables of its icons, strips and option maps, and the 4-frame cursor animation `Mode16_CursorAnimTbl`.
  * `Mode15_IntervalValueTbl` holds the 30 numbers shown for the interval choice (numbers, not tiles).
  * Mode `0x18` has the slot positions and looping cursor animations of its two picks.
  * `Mode0E_AbortReasonMsgTbl` maps the link abort reason to the message id.
  * `Mode0F_CopiedMarkerPosTbl` and `Mode1C_ToggleArrowAnimTbl` are a sprite position table and a sprite animation.
  * `06:46EF` is one table of 9 `{lo, hi, bank}` records (27 B, the icons `0D:6000-6800`). The types table had split it into 5 + 1 + 3 records, the middle one typed as 16-wide data, so `sym_fix.py --tables` printed eight of its records as `dw Label` + `db BANK(Label)` and not the ninth. `06:4B17` is typed the same way (4 records).
  * The byte-pair tables keep their row width: width 2 means a word table to `sym_fix.py`, which would print `{y; x}` pairs as `dw`.
No name is tagged `?`. The last five:

* The two handlers of effect 24 are named by what they do, `Sfx1_Init_24_LoopTone` and `Sfx1_Step_24_LoopTone` (C: one falling tone of about 910 Hz that retriggers every 21 frames and never stops; code and BGB over 45 s). By ear it may be a Space Fever II sound; that is uncertain, and the note keeps it. No request of id `0x24` exists in either ROM: the 334 call sites of `Snd_Sfx1` load 40 other ids, the one computed request `05:7B11` is `0x20` + `[0xD9E5]`, and the six (id, channel) tables of `00:2A4B` hold no (24, channel 1).
* The graphic span `14:4554` stays I: the second half of the tile set of the unused image-exchange stand-by screen. Its only reader is the thumbnail reducer, through a stray pointer, so only the picture can name it.
* `1A:7C90` is `Gfx_1A_7C90_Album_ShowPageScreenB_ArrowGlyph` (C): the two tiles that the TCRF "photo option icon" shows are drawn on the Right page of the photo-option menu, so they are used (§16.24).
* `13:5CA0` keeps its TCRF label, with tag C: the TCRF picture rebuilt from the tiles of the album sheet differs by 0 pixels. The six tiles are loaded with the album sheet, but no sprite or map cell uses them in BGB, and no replayed node keeps them on screen for more than 4 frames (§16.24).

Other names:

* `11:5800` (the hand flipping a newspaper) is C on the same grounds: every non-blank cell of the TCRF picture is an exact tile of the span, and the match is confirmed.
* The graphic spans `0C:5800` (23 of its 36 tiles are exact copies of tiles of the Animation-editor menu labels `0C:4D50`; no loader, no organic read) and `0D:7000` (fill and dither tiles; no loader in either ROM) stay `I`.
* The seven TCRF graphics `0D:7660`, `15:4480` / `4500` / `4580`, `18:5A50`, `18:5F90` and `1C:5920` are C: TCRF and the BGB display check agree that they are never shown, as for the other TCRF labels.
* The other 80 `I` names are listed with the review of their group in `roms/jp_rev_a/disasm/owner_answers_jp.csv` (keys `names_g*`).

*The 110 `Jump_` labels (C for the control flow, the role read from the code; `roms/jp_rev_a/disasm/sym_names_jp.csv`, source `hand`).* mgbdis names every `jp` target `Jump_BB_AAAA`. The 110 of this ROM were branch targets inside routines, none of them an entry, and they carry what they are:

* loop tops and re-entries of the image reducers and the effect loops (`Img_ReduceTo64x56_RowLoop`, `Fx07_Zoom2x_PassTop` / `_GroupTop` and the nine other pairs of bank `0x0A`);
* the case targets of dispatch cascades: the eight scripts `DjPerf_PerformerScript_Id1` to `Id8`; the keys of the owner form `Kb_Page0_Press_*` to `Kb_Page3_PressBloodType_*`; the five register sets `Cam_MainDispatch_Band1` to `_Band4`, `_EnterBand0` and `_EnterBand1`, which are the register sets of the pseudo-code in §10;
* shared tails (`Prn_SendData_QueueAndStart`, `Cam_MainDispatch_WriteExposure`, `DjPrint_RenderTextRow`);
* the repair copies of the SRAM checks (`Sram_RepairTag_EchoToMain` / `_MainToEcho` and the same four pairs for the settings, vector and owner blocks; main = first copy, echo = second).

Two of them are whole jobs reached by a jump: the print job of the TRIPY-H editor (`DjPrint_Job`, `05:5959`) and the comment-card branch of the print job (`Mode1C_State08_PrintJob_CommentCard`, `08:46A3`). Eleven of the 110 shared an address with a `jr_` label, so the `jr_` count fell from 3,178 to 3,167. The listing has no `Jump_` label left, and the md5 round trip is unchanged in the four variants (the checker counts mgbdis' own labels in the plain listing, `auto labels`). These names replace labels that were never in the sym, so `renamed_jp.csv` does not list them.

One thing found on the way: mgbdis prints the name of a label of the *current* bank for a far-call operand with the same address. So `ld hl, CommentEditor_DrawTextCursor` at `09:5FDA` is a call to `02:4466` (`Photo_RenumberVector`): the name in the source is bank 9's, the callee is in bank 2. The listing is right; the label is only the nearest one by address.

### 1.2 Disassembly status: what is proven, and what is lacking for a confident disassembly

**Byte identity is not the problem.** `mgbdis` + `rgbasm` already reassemble the whole ROM to the exact md5 above, because every byte it cannot type is emitted as `db`.
The open work is *confidence in the classification*: which bytes are code, which are tables / strings / tiles / song streams, and what to call them. That is measured with a
recursive-descent tracer, `tools/rom_trace.py` (v2: `--roots roms/jp_rev_a/trace/extra_roots_jp.json`; without `--roots` it reproduces the first version bit for bit; its symbol input is `roms/jp_rev_a/trace/rom_trace_labels_jp.sym`, the 183 labels of the first pass, because the tracer takes every non-`.data` name as a code root; `python3 -I tools/rom_trace.py pocketcamera_jp.gb roms/jp_rev_a/trace/rom_trace_labels_jp.sym OUT.json --roots roms/jp_rev_a/trace/extra_roots_jp.json` writes `roms/jp_rev_a/trace/trace_jp.json` exactly). A byte is *proven code* only if it lies on a decoded path.

| Trace | Proven instructions | Proven code bytes (banks 00, 02-0A, 1F) | Unresolved indirect jumps |
|---|---:|---:|---:|
| first tracer (vectors, `.sym` labels, mode and state tables) | 56,799 | 111,808 | 14 |
| + 89 live roots and four rules (`jp hl` tables, callbacks, cooperative tasks, soft reset, OAM-DMA stub) | 59,866 | 116,613 | 0 |
| + 45 unreferenced "dead-code" roots (all 134 roots) | 60,449 | 117,627 | 0 |

The 11 code banks hold 180,224 bytes: **117,627 proven code (65 %)**, 1,256 inline jump / mode tables, 2,164 padding, 2,400 unreferenced (2,251 of them `0A:6BDD-74A7`: 1,827 zero bytes plus the popcount table `0x7300` and the bit-reverse table `0x7400`, both verified), and 56,777 bytes of data of unknown type.
The biggest single gain was the bank `0x0A` jump table at `0A:541A` (96 entries, reached through `06:781D → 0A:7CFE`, the first tracer capped it at 32): +2,444 instructions of image-effect code. Indirect flow after the work: 31 `jp hl` (8 by table idiom, 23 by hand or rule), 46 inline `rst $18` tables, 276 far calls (72 distinct targets), 0 unresolved.
All consistency checks pass (no overlapping instructions, every callback ends in `ret`/`jp`, no invalid opcode on a proven path). The 45 dead-code roots decode cleanly but nothing calls them: they are *reachable by decoding*, not proven live.

**What is lacking, by importance** (the list ; where each point stands):

| Point | |
|---|---|
| 1. data banks unstructured | **settled**: every byte is typed and of a settled kind (0 uncertain bytes on the layout map; the last 32, `19:7FE0`, are the large-pen masks); the 14 banks with no static reference are read and catalogued by the emulator runs (§13.5) |
| 2. 57 KB of untyped data in the code banks | **settled** (the last 1,713 bytes on the default typing are typed too, 31 rows at the end of `disasm/sym_types_jp.csv`; they were runs of one value at the end of their blocks: black tile rows and tile-number-255 map entries for the `0xFF` ones, white tiles, table entries, the cartridge header and the zeros after the jumps of the vectors; `tools/sym_build.py --report` now counts 0) |
| 3. reachable is not live | **unchanged, final**: the 45 dead roots are named `Unused_*` and stay I (no input executes them, §13.3, §16.26) |
| 4. heuristic completeness | **unchanged**: the cooperative-task entries and the 23 hand-resolved callbacks come from pattern scans, not a proof; the coverage runs (238 M frames, §13) executed 0 instructions outside the trace |
| 5. text table | **done** (§16.27) |


**What needs the emulator or the hardware.**

* *Done:* the coverage run (§13). With the unlocking and link runs of §15.1, 57,582 of the 60,449 traced instructions (95.3 %) executed, 50,008 (82.7 %) from joypad input and an SRAM image alone; **0 executed instructions outside the trace**; none of the 45 dead roots executed from joypad input. Also done: the ROM-read log for the 14 unreferenced banks (§13.5), the link partner (§14), Super Game Boy (§16.13), the BGB re-trace of the covered paths (§17.7) and the never-run code (§16.14-§16.21, §16.26: 1,192 B left, all classified).
* *Settled since:* the link timing, by a real exchange (§14.9); the sensor-dependent decisions, by the sensor model (§19.10, §19.12). No real-camera test is left.

**Choices for a rebuilt source:** the 45 dead roots are assembled as code tagged unused (§13.6): each carries the `Unused_` prefix. The character table is done (§16.27). Quirks that a rebuilt source must keep bit-exact are real ROM behaviour, e.g. `0A:4C51` is an unconditional `jr` that skips an `inc b` (it looks like a `jr z` that was meant, but the bytes are what they are).

Full report with the per-bank table, the resolved indirect sites and the verdict on the 15 unreferenced regions: `roms/jp_rev_a/disasm/code_gaps.md` and `roms/jp_rev_a/trace/coverage_jp.csv`. The runtime counterpart (what executes, what never does) is §13 and the package folder `coverage/`.

### 1.3 How far from a "full disassembly"? (measured; the how-to for the next ROM is `HOWTO_NEW_ROM.md`)

"Full disassembly" means six different things (levels L0-L6 of the how-to). Measured from `pocketcamera_jp.sym` and from a listing regenerated with mgbdis (master after the v3.0 tag, commit 95d951a) + rgbasm 1.0.4 (md5 `fdcfe686...` again, plain listing):

| Level | State | Measure |
|---|---|---|
| L0 byte-exact reassembly | **done** | md5 OK, also after `tools/sym_fix.py --tables` |
| L1 every byte typed | **done** | 2,215 blocks cover the 1 MiB: code 117,627 B, data 861,440 B, padding 69,494 B, text 15 B |
| L2 code proven and observed | **done** (dead-code verdicts are evidence I) | 60,449 instructions, 0 unresolved indirect jumps, 95.3 % executed, 1,192 B never run and classified (§16.21, §16.26) |
| L3 every routine / asset named | **done**: 0 `Call_` and 0 `Jump_` labels left, 0 doubtful rows, 0 `?` names (none of them the placeholder `Data_BB_AAAA` any more) and 80 `I` names | 5,351 names: C 5,271, I 80, ? 0 (with the four large-pen masks of `19:7FE0`; start of the pass : 5,334 names, C 3,499, I 1,666, ? 169); the 0 rows of `roms/jp_rev_a/disasm/sym_unconclusive_jp.csv` sit on 0 distinct ROM bytes; the 80 `I` names are all in the list of rows proven unused (`roms/jp_rev_a/disasm/sym_settled_unused_jp.csv`, verdict final); every rename is in `roms/jp_rev_a/disasm/renamed_jp.csv` |
| L4 RAM names and constants in the source | **done** | 798 RAM names (C 743 / I 0 / U 55 / ? 0; `roms/jp_rev_a/disasm/ram_names_jp.csv`, §2.13) are applied by `tools/sym_fix.py --ram`: 10,239 instructions use a RAM name (5,632 absolute loads and stores, 2,583 `ldh`, 1,926 address loads, 98 `ld hl, rIE`), the listing keeps no raw WRAM / HRAM operand except the 11 excluded numbers (`roms/jp_rev_a/disasm/ram_exclude_jp.csv`); `--const` writes the modes, key masks, hardware flags and sound ids as constants (`MODE_*`, `PADF_*` / `PADB_*`, `LCDCF_*`, `IEF_*`, `SCF_*`, `P1F_*`, `MUSIC_*` / `SFX1_*` / `SFX3_*` / `SFX4_*`; §2.14): 1,069 operands read as constants (90 mode, 345 key mask, 78 LCDC, 19 serial control, 8 joypad select, 2 interrupt enable, 81 song id, 422 channel-1 effect id, 10 channel-3 effect id, 14 channel-4 effect id), 62 bytes of mode tables and 230 bytes of sound lists; md5 `fdcfe686...` again; the states: 372 `STATE_*` constants of 34 modes, written at all 406 constant stores of `wState` and 39 table bytes (§2.14); the 8 loads of a RAM page into a high byte read `HIGH(wVramQueue)`, `HIGH(wOamShadow)`, `HIGH(wThumbnail)` (§2.13) |
| L5 buildable, editable source tree | **done** | `roms/jp_rev_a/src/` (written by `tools/make_source.py`, built by the top-level `Makefile`: `make`, `make check` compares the md5, §1.4): 64 bank files, 897 `INCBIN` files (674,996 bytes; 494 tile blocks as PNG), 4,923 label notes, 837 far pointers written as labels (13 left as numbers); the RAM, constant, state and charmap includes; 3,167 `jr_` local labels are mgbdis' own (normal for a disassembly), 0 `Jump_` labels left and 0 `Call_` (the 110 `Jump_` targets  are named, §1.1); the macros of `roms/jp_rev_a/src/macros.inc` (§1.4); every ROM address in the code classified and the pointers written as labels, checked by moving 29 banks and replaying the corpus (the only difference left is the ROM's own read past the font of bank 2A, §1.4) |
| L6 understanding | **done** | the text table is done: the name / comment charset (`roms/jp_rev_a/disasm/charset_jp.csv`, §16.27) is the rgbasm character map `kana` of the listing, the ROM tables in it (the three keyboard pages and the two voiced-mark maps of the keyboard) are written as text, and the ROM holds no other strings (all other text is tile maps). The international / Gold set is extracted too (`charset_us.csv`, map `intl`, its five text tables), the 1,713 data bytes once on the default typing are typed (§1.2), the 45 dead roots and the purple code stay evidence I (the international and Gold ROMs have their own symbol files §1.5). Every routine of the source tree has its comment (§1.4), the decoded texts are checked against the ROM's own table (§16.27), and no item of `ROADMAP.md` is open |

*Honest summary:* the ROM is **fully mapped and byte-exact**, and every instruction in it is proven and mostly observed; it is also a **buildable, editable source tree** (`roms/jp_rev_a/src/`, §1.4), and relocatable: the banks that have room were moved and the corpus replayed with no difference except one read the original program itself makes (§1.4). The RAM names and the mode / key / hardware constants are in the listing (§2.13, §2.14). The text table is done (no ROM strings besides two ASCII tags) and the doubtful list holds 0 `?` names and 0 rows. The international ROM is a separate job of the same size as L1-L3.

---

### 1.4 The source tree (L5)

`roms/jp_rev_a/src/` is the editable source of the Japanese Rev A ROM: 64 bank files, 897 `INCBIN` files (674,996 bytes; 494 tile blocks as PNG), 4,923 label notes, 837 far pointers written as labels (13 left as numbers). `make` builds `build/jp_rev_a/pocketcamera_jp.gb` and `make check` compares its md5 with `fdcfe686cf4df461e870b6e53b2b5a8b` (rgbds 1.0.4 in `PATH`, or `RGBDS=/path/`).

* `game.asm` includes `hardware.inc`, `ram_jp.inc` (RAM names, §2.13), `const_jp.inc` (modes, states, keys, hardware flags, sound ids, §2.14), `charmap_jp.inc` (the `kana` charmap, §16.27), then `bank_000.asm` ... `bank_03f.asm`, one `SECTION` per bank.
* Every label of `roms/jp_rev_a/disasm/sym_names_jp.csv` carries its tag (C / I / ?) and its note as a comment (notes cut at 300 characters; the CSV has the full text); every instruction keeps its ROM address as `; $XXXX`.
* **Comments.** They are a layer of their own, `roms/<rom>/disasm/comments_<tag>.csv` (address, place, label, tag, text), that `tools/make_source.py` merges into the bank files.
  * *What has one:* a header on every routine and on every data block that no generated description explains; a comment before each step of every routine of 13 instructions or more. A shorter routine is a single step, which its header describes. Trailing comments mark the lines that are not obvious, mostly in the sensor code.
  * *Generated headers:* who calls a routine, what it calls, the RAM it reads and writes; for data its format, its size, its loaders and the screens that show it.
  * *Checks:* every comment lands on an instruction of its routine, every name between backquotes exists, and the rebuild stays byte-identical.
  * *Other builds:* `tools/comments_port.py` carries the Japanese comments to the routines that are the same; each build's own code has its rows in `comments_<tag>_own.csv` (the prototype: `comments_proto.csv`).
* `data/bank_BB/`: every block named as tiles, a map or a font, and every other block of plain bytes of 256 bytes or more, is a file: `.png` for tile blocks (16 tiles wide, 4 grays; `gfx.mk` converts them with `rgbgfx`, and `-x` drops the blank tiles that complete the last row), `.tilemap` for tile maps, `.bin` for the rest. `tools/make_source.py` checks that each PNG gives the ROM bytes back.
* A bank number and address handed to a far routine (`Mem_CopyFromBank`, `Vram_CopyFromBank*`, `Far_Call`, `Sgb_Send*`, `SpaceFever_CopyTextRows`) is written `ld a, BANK(Label)` / `ld hl, Label`, so the target can move.
* `macros.inc` holds the macros, each assembling to the bytes it replaces, written on adjacent lines only (no label can sit inside one): `farcopy` (658), `farcall` (276), `dwb` (259), `set_state` (406), `next_state` (185), `play_sfx1` / `play_sfx3` / `play_sfx4` / `play_music` (434), `ui_sfx` (80), `screen_off` (130), `stat_irq_off` (59) and `screen_on` (65); 10 unrolled copies are `REPT` blocks (1,161 lines). `farcopy ROUTINE, SOURCE, DEST, LENGTH` is the bank / source / destination / length set-up and the call of `Mem_CopyFromBank`, `Vram_CopyFromBank`, `Vram_CopyFromBankAuto` or `Vram_CopyFromBank_4`; `farcall TARGET` calls through `Far_Call`; `dwb LABEL` is a `{lo, hi, bank}` pointer row; `set_state STATE` stores a `STATE_*` constant in `wState` (A keeps it); `next_state` is `ld hl, wState` / `inc [hl]` (HL keeps `wState`); `play_sfx1 ID` (and the other channels) is `push af` / `ld a, ID` / `call Snd_Sfx1` / `pop af`; `ui_sfx V` is the same around a store to `wUiSfxRequest`; `screen_off` is `call Pal_FadeOut` / `call Lcd_Off`; `stat_irq_off` clears bit 6 (LY=LYC source) of `hStatShadow` and bit 1 (STAT) of `rIE` (HL ends on `rIE`); `screen_on` is `call Oam_ClearShadow` / `call Pal_AllWhite` / `call Lcd_On`; a `REPT N` block is N copies of `ld a, [hl+]` / `ld [de], a` / `inc e`. Not made macros: the palette set-up and the `bc`-from-table lookup (they would hide which registers end up loaded) and anything used fewer than about 40 times.
* **ROM addresses.** `tools/rom_operands.py` (run by `make_source.py`) classifies every 16-bit operand and table word that looks like a ROM address (`0x0100-0x7FFF`), every ROM byte read by its address, every table page loaded into a high-byte register and the pointers stored inside data records. It writes the pointers as labels (`Label` or `Label + $off`, with `BANK(Label)` for the bank that goes with it).
  * *Counts:* 362 pointers written as labels (111 of them table words), 854 numbers and 108 undecided; 205 pointer words inside data records (169 of them with their bank byte), 7 labels added at code targets and 10 page-aligned tables.
  * *Files:* every decision, with its evidence, is a row of `roms/jp_rev_a/disasm/rom_operands_jp.csv` (generated); the cases read by hand are `roms/jp_rev_a/disasm/rom_operands_manual_jp.csv` (two rows).
  * *How a value is decided.* A short static walk follows the register (copies, push / pop, calls two deep, both sides of a branch, jump tables) to one of four ends:
    * a dereference: a pointer of the mapped bank (the code's bank, the bank written to the MBC on the way, or for bank-0 code the bank the core's runs saw that instruction read);
    * a routine that takes a bank and an address (`Mem_CopyFromBank`, `Vram_CopyFromBank*`, `Far_Call`, `Far_Call_Return`, `Vq_Push`, `Glyph_LoadFromCharCode`, `Sgb_Send*`, `SpaceFever_CopyTextRows`);
    * a store through it: a RAM / VRAM address, not a ROM pointer (`ld hl, $7700` + tile x 16 at 04:50C4);
    * arithmetic on its bytes: a number (sprite positions, lengths).
  * *Pointers inside data records* come from the runs: the bytes that each two-read idiom (`ld a, [hl+]` / `ld h, [hl]`, `ld c, [hl]` / `inc hl` / `ld b, [hl]`, ...) read in `cov.npz`, when the pair is then used as an address. Then come the other records of the same table at its stride, the blit descriptors (5 or 8 bytes), the parlor page lists, and the tables whose label note documents `{... lo; hi; bank ...}` records.
  * *Page-aligned tables.* The 256-byte tables of the camera effects (`0A:7300-7AFF`) and of the blitter (`00:3700`, `00:3800`) are read with the page in H / B / D. They are written `HIGH(Table)` and carry `ASSERT LOW(Table) == 0`.
  * *Undecided.* The 115 undecided are lengths and counts (`0x0E00`, `0x0140`, `0x01C0` ...) and 48 byte pairs typed as words (tile ids, glyph codes); none is read as an address.
* **Relocation test** (`tools/relocation_test.py`, result in `roms/jp_rev_a/disasm/relocation_test_jp.csv`). It moves the content of the banks by 16 bytes (256 for bank 0A, whose tables are page-aligned; bank 0 from `0x0150` to the zero fill at `0x356C`) taking the bytes from the end padding, rebuilds, replays the 2,835 entries of the organic corpus in the project's core and compares at the end of every entry VRAM, OAM, the LCD registers and the mode / state. With the 29 banks that have room moved at once, 2,800 entries are identical and 35 differ; all 35 come from bank 2A alone, and with `Glyph_LoadFromCharCode` patched to return on code 0 in both builds bank 2A passes all 35: the difference is the original program's own read (below), not a pointer left as a number. Not covered: the 35 full banks (`01 02 0C-0F 11 13 15 16 17 19 1A 1C-25 28 31-33 36-3D`, no 16 bytes of end padding), code that no run of the corpus reaches, and the sound (the screen is compared; the frequency table was fixed by reading).
* **What the ROM itself does with addresses** (found by the test; the source keeps it as it is): `Glyph_LoadFromCharCode` reads 32 bytes at font + (code - 1) x 32, so a code 0 reads `2A:7FE0-7FFF`, the last bytes of the bank (zeros): moved up, that read crosses `0x7FFF`. `Parlor_AnimateB` indexes the 2-entry `Parlor_AnimateB_PtrTbl7372` past its end on parlor page 2 and reads bytes of `Parlor_PageTbl` as a map pointer. `Main_Entry` copies 20 bytes from the 17-byte `Main_Entry_Tbl5573` to `wCategoryPosA`: the start positions of categories 17-19 are the first bytes of `Stamp_PaletteInput_Tbl5584` (its first pointer). Sprite ids past the end of `OamPtrTbl_B01_4000` read the list data that follows as pointers. A move that changes those neighbouring bytes changes what the game does there.
* **Listing errors found on the way** (the bytes were right, the names were not):
  * the printer sync bytes `Prn_SyncBytes` (`0x88 0x33`) and four sound frequencies of `Snd_FreqTbl` were written as the bank-0 labels that sit at those values;
  * ten labels of the wrong bank (`ScrollEngine_Step` at 09:4000 for the font at 2A:4000, ...);
  * the VRAM base `0x7700` written as a ROM label;
  * seven absolute reads `ld a, [$5B8A]` ...;
  * the 20 far pointers of the pen blit descriptors, left as numbers.
* `make source ROM=pocketcamera_jp.gb [MGBDIS=...]` regenerates the whole tree from the tables of `roms/jp_rev_a/disasm/` and **overwrites hand edits**. The project keeps the tables as the master copy and regenerates; the checker (`--roundtrip`) fails when `src/` is not what `make_source.py` writes or does not build byte-exact. Someone who edits `src/` by hand stops regenerating.

### 1.5 The international ROM: symbol file ported from the Japanese one

The international ROM (`42d2f65e2549be9d1d126a6828b5d1c1`, folder `roms/us_eu/`) differs from the Japanese one in 44.5 % of its bytes, but mostly by whole blocks moved by a fixed offset (relocated addresses, see §16.1), not by rewritten code: masked for their 16-bit address operands, 1,465 of the 2,323 Japanese code labels occur exactly once in the same bank of the international ROM, in only 74 (bank, shift) blocks. So the international symbol file is **carried over from the Japanese tables** instead of being rebuilt from nothing. `tools/port_build.py JP.gb gbcam_us.gb --mgbdis mgbdis.py` reruns every step (under a minute):

1. `tools/port_map.py`: a byte map Japanese -> international, bank by bank. The address operands of the traced instructions and the word tables are wildcards; the candidate shifts come from unique matches of the labels and of 24-byte windows; a Viterbi pass chooses for every byte a shift or a deletion (a lower shift only through a deletion at least as long as the drop, so the order of both ROMs is kept); a deletion facing an insertion of the same length is a replaced block, mapped 1:1.
2. `tools/port_trace_config.py` carries the tracer's Japanese addresses (far call `0x08C1` -> `0x0956`, one-way far jump `0x08BB` -> `0x0950`, mode table `0x2F3F` -> `0x3041`, the dispatch tables, the 23 hand-resolved `jp hl` sites), its roots and its first-pass labels through the map, each code address only where the opcode is the same. `tools/rom_trace.py --config` then traces the international ROM itself: 60,754 instructions (118,153 code bytes), 279 far calls resolved, **0 unresolved** indirect jumps (L2 static; no coverage run on this ROM yet). With no `--config` the tracer still writes `trace_jp.json` bit for bit.
3. `tools/port_code_map.py` aligns the two instruction lists of each bank (difflib, address operands masked): 60,028 of the 60,449 Japanese instructions pair with an international one (53,213 identical, 6,702 with another address operand, 113 with another 8-bit operand). This, not the byte map, places the code names: inside rewritten routines the byte map can be off by a few bytes.
4. `tools/port_syms.py` writes the port layer, `roms/us_eu/disasm/layers/sym_names_us_port.csv` and `sym_types_us_port.csv` (for the later layers and the final tables `disasm/sym_names_us.csv` / `sym_types_us.csv`, see `HOWTO_NEW_ROM.md` section 0.1).
   * *Tags.* A name keeps its Japanese tag only when its routine is the same code (every instruction up to the next label paired as identical or address-only) or its bytes are identical. Otherwise it is tagged I, with the reason in `source`.
   * *Addresses in names.* An address written in a name (`Gfx_BB_AAAA_...`, `_Tbl2FB5`, `_B02_6E4B`) is rewritten to the new address of that label.
   * *Code evidence corrects the byte map for data:*
     * a data name goes where the paired instructions that load its Japanese address point here, when they all agree (16 names, e.g. `Stamp_PageStrideJmpTbl` at `04:55C7`, 4 bytes from where the bytes put it);
     * a handler name of a Japanese `rst $18` state table goes to the same entry of the international table when both have the same length (1 name: `Mode13_State01_MusicSelect` starts 259 bytes earlier here, with an extra sprite call);
     * the target names of a Japanese word table whose words all point at labels go to the targets of the international table when it was carried whole (70 tables, 126 names moved, 21 lost names found again: mostly the OAM lists, which the bytes alone put on look-alike lists);
     * a Japanese type row follows its moved name, cut at the first traced instruction (18 rows).
   * *One name per address:* a name placed by code evidence wins, and the other is listed as lost. A name placed by code evidence keeps its tag where its bytes are the same here. A name the maps cannot place is searched by its own bytes in its bank (4 found, moved blocks). Every `rst $18` table is typed with the length the international trace gives it.
   * *Result.* The port layer carries 5,305 names (C 4,041 / I 1,264) and 2,068 type rows; 44 Japanese names were not carried. Hand corrections live in `roms/us_eu/disasm/layers/sym_names_us_hand.csv` (484 rows, applied last, kept when the port is rerun).
   * *Loader layer.* `tools/port_assets.py` adds the blocks that the international copy calls load: bank, source, length and destination constant on the straight line before a call of `Mem_CopyFromBank`, `Vram_CopyFromBank` and their variants, the last writer of each register being an immediate load. 392 of them start on a carried name, which checks the port independently; the loader layer names the other 28 (`Gfx_` / `Map_` / `Src_` + consumer, tag C) with their type rows, in `layers/sym_names_us_loaders.csv` / `layers/sym_types_us_loaders.csv` (layers: carried < loaders < hand).
5. `tools/sym_build.py` writes `roms/us_eu/gbcam_us.sym` (7,705 lines); mgbdis + rgbasm rebuild the ROM byte for byte, plain and after `sym_fix.py --tables --far-helpers 0473,049C,061B,068D,0734,0950,0956` (the banked helpers at their international addresses).
6. L4. The RAM layout is the same in both builds: of the paired instructions with a WRAM / HRAM operand, 7,580 + 2,919 use the same address and 22 another one (local code changes). So the 798 RAM names keep their addresses.
   * *Carried by instruction.* `tools/port_l4.py` carries what is keyed by instruction through the instruction map: the 44 scope tokens of the overlay names, the access table (10,395 rows carried where the international instruction holds the same operand, plus 126 rows of `tools/wram_db.py` run on the international trace for the new code), the 12 exclusions, the 8 page loads and 18 of the 19 constant tables.
   * *The 19th constant table,* the hot-spot sound list (`03:7643` here, `03:7615` in the Japanese ROM), is typed by hand in `roms/us_eu/disasm/const_tables_us_hand.csv`. It differs in one entry, `0x2E`, which requests song `0x2D` (`MUSIC_BALL_BGM_2`) here and song `0x1E` (`MUSIC_TITLE_ALIAS_1E`) in the Japanese ROM, past the 34 entries the hot-spot picker offers (code read). It is the one row of `port_l4_report_<s>.csv` ('bytes differ: type again').
   * *States.* `tools/state_names.py` writes the state constants from the international tables and handler labels (373: the credits mode has one state more).
   * *Result.* `sym_fix.py --tables --const` with these tables names every RAM operand of the listing and leaves no mode or state store as a number (the 12 `ld a,n` / `ld [wState],a` pairs and every `ld [wMode],a` use the `STATE_*` / `MODE_*` constants); the ROM rebuilds byte for byte. *Check:* the listing has no raw RAM operand left in either build (`port_build.py`: 0 raw WRAM and 0 raw HRAM operands, international and Gold).
   * *Exclusions.* The 12 rows of `ram_exclude_<s>.csv` are constants that only look like RAM addresses, for example `ld de,$c0c0` (`03:6637`, `04:504B`: two tile-number bytes 0xC0) and `ld de,$d800` (`0A:41F9`: -0x2800 added to HL for a range test); the Japanese tree keeps the same three. `tools/sym_fix.py` marks each of the 12 in the listing comment ("a number, not a RAM address: ram_exclude"), in the Japanese and international trees too, and the count leaves them out.
7. `tools/port_queue.py` writes `roms/us_eu/port/hand_queue_us.csv`, the hand work the Japanese tables cannot do: 98 runs of new code (726 instructions, the localisation: around the credits, the keyboard pages, the owner card's blood-type field, the save dialogs, the main menu and the stamp categories), 44 lost names, 1,200 names whose routine or content differs, and 0 data blocks (0 bytes) on the default typing. The last data blocks, the zeros after the `jp` of the restart and interrupt vectors and the stamp cursor table `04:5537`, are typed by hand. So are the redrawn pictures of banks `0x25-0x39` (stamps, Album B photos, title and link screens, read through tables, not by constant copies).

Two differences of behaviour found on the way (code read):

* *Credits.* The credits mode `0x08` has 26 states here and 25 in the Japanese build. The new state `0x14` (`Mode08_State14_CreditsSheriffHelp`, `09:4E9F`) is a second page of the same shape as page A, shown between pages A and B. In BGB (`tools/jp/bgb_credits_intl.py`, picture `roms/jp_rev_a/experiments/credits_intl/credits_intro_jp_vs_intl.png`) it is the "HELP!" scene of Nintendo's arcade game Sheriff. State `0x15` (`Mode08_State15_CreditsSheriffBonus`, the Japanese page B routine) shows the hearts and "BONUS !!" scene from new tiles at `20:4000` / `20:4800`, where the Japanese ROM has the "Dub up to the Future / One Love" tiles; those tiles are not in this ROM (TCRF's Regional Differences page notes the Sheriff scenes).
* *Owner card.* The key test after the birth date (`09:5E5F`) jumps to `Kb_Page2_PressBirthDate_ToSave`, which goes straight to state `0x0B` (save the owner card), where the Japanese build loads the blood-type page.

8. L5. `tools/make_source.py --tree us_eu --rom gbcam_us.gb --check` writes `roms/us_eu/src/` the same way as the Japanese tree (§1.4), from the international symbol file, the final name table `disasm/sym_names_us.csv` and the L4 tables. `make TREE=us_eu check` at the top builds it (md5 `42d2f65e2549be9d1d126a6828b5d1c1`).
   * *Size.* International tree: 64 bank files and 975 `INCBIN` files (798,381 bytes; 533 tile blocks as PNG), 5,032 label notes, 845 far pointers written as labels (15 left as numbers).
   * *ROM addresses.* `tools/rom_operands.py` classifies them with the Japanese core's runs carried through the maps (`tools/port_cov.py` -> `roms/us_eu/port/cov_jp_in_us.npz`: the byte positions through the byte map, the reading instructions through the instruction map; they are the Japanese runs, not runs of this ROM). Result: 383 pointers as labels (105 table words), 840 numbers, 109 undecided, and 176 far pointers inside data records (as `dwb`, or `dw LABEL + n` / `db BANK(LABEL)`). The decisions are in `roms/us_eu/disasm/rom_operands_us.csv`, the hand ones in `rom_operands_manual_us.csv` (the `HIGH(Blit_ShiftTbl)` page load, carried).
   * *Far records.* The `{lo, hi, bank}` records of the Japanese listing are carried to their place here through the byte map (`jp_far_records` in `tools/make_source.py`). A record is kept when its three bytes form a far pointer whose target is the Japanese target moved, or lies in the bank of the Japanese target, or lands exactly on a label; so is the rest of a table whose other records were kept at the same stride. This is what writes the stamp tables `Stamp_IconSrcGfxTbl` / `Stamp_CatMapSrcTbl` and `Mode16_OptionMapSrcTbl` as in the Japanese tree.
   * *Macros,* those of the Japanese tree (§1.4, the same `macros.inc`): farcopy 662, farcall 277, dwb 250, set_state 408, next_state 185, play_* 443, ui_sfx 80, screen_off 129, stat_irq_off 57, screen_on 65, REPT 10 (the Gold tree has the same counts). A bank set-up `ld a, $NN` left as a number becomes `farcopy` / `farcall` when the label loaded into HL next lies in bank NN (this also added 30 `farcopy` and 82 `farcall` to the Japanese tree).
   * *Sites where the Japanese tree has a macro and this tree does not* (through the instruction map): 3, from real differences. 09:4E29 calls `Credits_PageA_FadeOut` instead of the two calls of `screen_off`. 09:5166 copies from 0x70 bytes into the block that starts at 28:7790 here (`ld hl, LABEL + $70`, which `BANK()` does not take). The third (03:72FD) is the macro four bytes on from where the instruction map puts it (the same in the Gold tree; the other 23 Japanese sites have no counterpart in the map).
   * *Texts.* The text tables are those of `roms/us_eu/disasm/text_tables_us.csv`, written with the maps `intl` (`charmap_us.inc`) and `kana` (`charmap_jp.inc`, for the Japanese leftovers) (L6, §1.2 item 5). The Gold tree has the same files with the suffix `gold`.
   * *Relocation:* tested with this build's own corpus (`tools/relocation_test.py --tree us_eu --banks all`; see the levels paragraph at the end of this section).

The picture `roms/us_eu/us_rom_layout_map.png` (shown in the README after the Japanese one) draws this ROM as tiles with the colours of `jp_rom_layout_map.png`: the kind of every byte, from the international names and the static trace (`tools/port_diff_bytes.py --rommap`: no emulator run of this ROM exists, so code is what the trace proves), the Src_/Data_ kinds carried by label (`tools/port_layout_kinds.py`). It has no outline (the tiles that differ from the Japanese ROM made it hard to read; `tools/port_diff_bytes.py` still writes the differences, for a text summary). The counts per bank are in `roms/us_eu/assets/layout_by_bank_us.csv`.

*Leftovers of the Japanese build (C for the bytes, I for the reason; `~/work/port/leftovers.py`-style scan, kept as `roms/us_eu/trace/extra_roots_us_hand.json`).* Every Japanese routine that the international trace does not pair was searched again, address operands masked, among the bytes of the international ROM that no code reaches. Five were found, each the Japanese routine reassembled at its international address (the address operands moved, every other byte equal) and called by nothing:
* `Unused_Kb_Page0_Press_Dakuten` / `Unused_Kb_Page0_Press_Handakuten` / `Unused_Kb_ApplyMarkTable` (`09:5D21-5D89`, with `Kb_DakutenMapTbl` and `Kb_HandakutenMapTbl`): the voiced-mark keys of the Japanese keyboard (゛ ゜), which the English keyboard does not have;
* `Unused_OwnerCard_DrawBloodType` (`09:568D`): the blood-type field of the Japanese owner card; the English card has none (the keyboard goes from the birth date to saving);
* `Unused_Link_DrawLamps` / `Unused_Link_FlickerLamp3` (`07:48CB`, `07:490D`): the lamps of the Japanese link-cable exchange screen; the international screen draws progress bars instead (`Link_DrawProgressBars`);
* `Unused_Mode16_LoadPageTiles` (`06:4AE7`): a page loader of the SHUTTERBUG menu.

They are traced from hand roots and assembled as code tagged unused (the Japanese tree's rule for dead roots). In the Japanese ROM all five are live code. The new routines of this build are named in the hand layer too (16 entries the listing called `Call_*`: the credit-page fades, a 4-bytes-per-HBlank copy with padding delays used by the animation editor, `Vram_WaitHBlankInBand`, the D.J. step advance, ...).

*Slide show (C for the bytes; key scan `~/work/port/combos.py`).* The 123 key checks of the Japanese build are all in the international one, and one of them has changed: in `Mode0D_State07_Play` only B ends the slide show (`and PADF_B` at `07:70E9`), where the Japanese build ends it on A or B (`and PADF_A | PADF_B` at JP `07:70EE`). The init state `Mode0D_State06_PlayInit` has new code at `07:70C1-70D6`: with the P.VOICE option on (`wPlayOptA`), it loads the tag fields of the first picture (far call `02:4EAE`) and plays its P.VOICE (`Snd_PlayTagDigits`). The Japanese init only stops the music when P.VOICE is on, so its first picture is silent and only the next ones, through `SlidePlay_ShowNext`, play their voice. Not yet heard in BGB.

*Reads layer (C for the reads; `tools/port_reads.py`, SETUP.md).* The untyped data blocks of the port queue were matched against a replay of the international coverage corpus in which the core keeps the call site and the {mode, state} of every ROM read, forced runs included (`GBCAM_SITE_ALL=1`). A block at least half read, with one call site (or, for the copies queued to the VBlank handler, one {mode, state}) behind 60 % of its reads, is typed as data and named after that reader: 42 blocks, 3,056 bytes now (`roms/us_eu/disasm/layers/sym_names_us_reads.csv`, `layers/sym_types_us_reads.csv`). The name says who reads the bytes, not what they are. Blocks that a hand row explains are left to the hand layer (`--skip-types`): the first pass had 66 blocks, of which the English staff roll (`Credits_ScrollRowTbl`, `29:4000`, 214 rows; the carried name sat on zeros at `29:5C00`) and the stock faces moved to it.

*Stock faces (C; bank 0x29 holds the default Ball heads).*

* *The table.* `StockFace_GfxTbl` (`04:7D00`), read by `StockFace_GetGfxPart_Far` (`04:7CE3`) for the Ball and Run! graphics loaders, lists 8 face sets in ROM, plus set 8 = the Game Face in WRAM (`0xC000`). Each set has four expressions of 56 tiles (64 x 56 pixels: 8 tiles across, 7 rows, row by row). The fourth is the face Ball shows on a miss (`Ball_LoadGfx8D80` with C = 3 in `Mode20_State06_GameOver`).
* *Which game uses which* (C from the two tables below; D.J. from TCRF's Regional Differences): Ball offers sets 0 and 7 (`Ball_PickGfxBank_Tbl7F4E` = 0, 7, 8); Run! Run! Run! sets 6 and 3 (`Run_CharacterToGfxIndex_Tbl72C6` = 6, 3, 8); D.J. set 1 first; set 5 is the first Space Fever II boss (TCRF).
* *Where they are.* Sets 2 and 4 are Japanese faces at the same addresses (`0E:6300`, `10:4000`). The other six are faces of this build: sets 0, 1 (`0F:5F00`, `0F:6D00`), 3 (`0E:7100`), 5 (`10:4E00`), and, in the second half of bank 0x29, set 6 (`29:6000`, a photographed face) and set 7 (`29:6E00`, a drawn head with a crown).
* *Ball's choice.* The Ball table `05:7F4E` holds 0, 7, 8: `wPickCharacter` picks set 0, set 7 or the Game Face. When the Game Face is picked but none is saved (`wGamefacePresent` bit 0 clear), `Ball_PickGfxBank` takes the toggle `wPickGfxToggle` instead (set 0 or set 7). TCRF's pictures of the international Ball face options match sets 0 and 7, and its Run! options sets 6 and 3.
* *Behind the faces,* `29:7C00`-`7DBD` holds the five 89-byte D.J. preset tunes (`Dj_PresetTuneTbl`, `05:6257`, copied to `wSettingsPreset` and played by `Dj_LoadTune_FromDE_Far`), which the Japanese build keeps at `29:6000`. The carried Japanese names of those records had landed inside face set 6 and are removed.
* *A last check* compares every name added after the port with the Japanese block before it. When the Japanese block is longer and the bytes up to the added name are equal, the added name is inside it and is removed: 8 names, for example `0A:7B34` inside `Cam_ExposureShiftTable` (160 bytes in both builds), which leaves bank `0x0A` with the Japanese tables only.

*Stamps (C from the tables `Stamp_IconSrcGfxTbl` `04:5418` and `Stamp_IconSrcMaskTbl` `04:5463`, 15 categories here against 17 in the Japanese build).* The carried stamp names followed the Japanese layout, which this build rearranged, so most of the untyped bytes of banks `0x2B`-`0x30` were pieces of stamp sets cut up by misplaced Japanese names (`StampCat03_Mask` sat on the Pokémon masks at `2B:5800`). The hand layer now names every set at the address the tables give (tiles and 1bpp masks: small face parts `2C:4000` / `2D:7000`, big stamps `2D:4000` / `2F:4000`, Pokémon `2C:6000` / `2B:5800`, Mario `2B:4000` / `2B:6800`, symbols `2F:5800` / `2B:7400`, four letter sets and the kanji), types each set up to the next set or carried name (an upper bound on its stamp count), and removes the misplaced names inside. None of these blocks is a Japanese stamp left over: the 64-byte pieces that also occur in the Japanese ROM are the stamps both builds share (TCRF's Regional Differences lists the removed and added ones). Drawn from the ROM, the Pokémon set holds 6 stamps and the Mario set 6; in the Gold ROM (same tables) those two sets are Zelda: Ocarina of Time stamps (items, then characters).

*The last untyped blocks.* The port queue's untyped data is down to the 24 bytes after the `jp` of the interrupt vectors. The rest was typed by hand: the cartridge header (`HeaderLogo`, `HeaderTitle`), two 18-row maps new in this build (`25:7DC0` for the option pages, `26:7DC0` for the main menu and the USER map), the sprite lists at `02:6125`, and 36 short tails after named blocks, typed as data with a note saying that what they are is not known. The Gold ROM got the same rows where its bytes are equal.

*Album B (C; the slot table `AlbumB_SlotTbl`, `02:5263`, 30 entries, same addresses as the Japanese table `02:5218`).* The byte map had carried the Japanese picture names by content, so the slots whose picture moved or changed were unnamed or misnamed (`39:5000` was called `AlbumB_Photo14_Tiles`). The hand layer now names all 30 slots by their table entry (tiles, thumbnail, footer; type rows in `layers/sym_types_us_hand.csv`). Compared by the 3,584 picture bytes, the international album B keeps 5 Japanese pictures in place (slots 01, 02, 18, 20, 21), reuses 8 in a new order (slots 04-07 and 09-12 hold the Japanese pictures 03, 04, 10, 09, 13, 15, 16, 14), and the other 17 slots hold pictures that are in no Japanese slot (for example slot 14, `39:7000`, a "KABOOM" picture).

*Checked layer (C; `tools/port_check_names.py`).* Of the carried names the port left at I, those whose Japanese name is C are confirmed by one of three rules:

* `table`: the name is placed by an entry of the same word table;
* `pointers`: the block is the Japanese one with relocated pointers only, every differing byte lying in a word that maps through the byte map;
* `ran`: the routine is executed in this build's coverage run, with at most a quarter of its Japanese instructions unpaired.

563 names are confirmed so (`roms/us_eu/disasm/layers/sym_names_us_checked.csv`, applied before the hand layer): 136 by table, 332 by pointers, 95 by run. The others stay I: mostly redrawn pictures and data whose bytes really changed, where the Japanese name may describe the Japanese content. The Gold ROM gets the same pass (`layers/sym_names_gold_checked.csv`; its run rule uses the international coverage outside bank 02).

* *A second pass* (same file) adds two rules for data: `loader`, a block named after the routine that loads it, when that routine is seen reading it in this build (coverage call site or loader layer), 133 names; and `entry`, a block named as entry N of a `{lo,hi,bank}` table, when entry N of this build's table points to it, 47 names. It also adds 5 blocks whose Japanese type row is byte-equal here.
* *The review of the names that describe content* found the face sets' fourth expression (the Ball miss face) and five Japanese content names on blocks whose Japanese bytes are not in this ROM, renamed by hand (`Font_2A_6000_GlyphBase`, the stamp category icons at `1D:78E0`, two Latin font blocks, the animation editor's English label strips).
* *A third pass* (`tools/port_check_names3.py`) confirms 137 names from the role of the equivalent Japanese function or table: the routine is called from an instruction the port pairs with the Japanese call (`call`). It is entry N of a state table whose Japanese entry N is the Japanese routine (`state`). An operand pointing to it is paired with the Japanese operand (`ref`). Or it is entry N of the structure tables (album B slots, wild-frame pages, borders, OAM pointer tables) as in the Japanese build, whatever its bytes now are.

The international names stand at C 5095 / I 328, the Gold ones at C 5091 / I 331, after the one-hour coverage runs of both ROMs (run in parallel with `GBCAM_SITE_ALL=1`; Gold has its own coverage state, so its passes do not borrow the international one).

*L3 pass 4 (`tools/port_check_names4.py`, Gold `tools/port_check_names4_copy.py`; rows in `sym_names_<s>_checked.csv`, source `checked4`).* The names left at I are checked against how this build's own code uses them. A "reader" is the routine whose listing names the label (an instruction or a pointer-table entry), or, for blocks reached through a computed address, the routine that reads it in the coverage runs (read-site arrays of the `GBCAM_SITE_ALL=1` states). 202 international names became C:

| Rule | Names | Holds when |
|---|---|---|
| `same` | 88 | the readers here are the readers of the same name in the Japanese listing |
| `unref` | 65 | an `Unused_*` / `*_Dead` / unreferenced name that no routine of this build names, except other unused routines |
| `owner` | 26 | an auto-named table `<Routine>_TblNNNN` read here by `<Routine>` |
| `relabel` | 14 | a picture block named after its Japanese loader that only another routine loads here: renamed after this build's loader, e.g. the link-menu tiles `12:48B0-4B30` (now named after `Mode06_State00_Init`), the RUN! screen map `27:5070` (after `Mode21_State00_Init`; in Japan `Mode0D_State06_PlayInit` loads it); the Japanese name stays in the note |
| `loader` | 9 | the routine in the block's name loads it here |
| `dispatch` | 7 | `Mode_Table` and the state tables, by their `ld a,[wState]` / `rst $18` heads |
| `module` | 3 | the SGB border tiles and palettes, read by `Sgb_SendInitSequence` |

The Gold ROM takes the same decisions where the block's bytes are equal in the two ROMs: 181 names. Gold has no generated listing yet, so the rules cannot run on it directly.

The names now stand at **C 5,274 / I 137 (international)** and **C 5,249 / I 161 (Gold)**. The 127 international names the rules leave open are listed with their readers in `port/l3_open_us.csv` (every international I name is in `roms/us_eu/disasm/sym_settled_unused_us.csv`, written by `tools/port_settled.py`):
* 40 names that describe the picture itself (fonts, glyph slots, sprite sheets, tile gaps, wild frames), to be checked by eye;
* 29 blocks that only the VBlank copy queue reads, so the routine that queued them is not recorded;
* 27 other picture blocks with several readers;
* 9 table entries still numbered after a Japanese table;
* 22 code and table names. Among them `MainMenu_DrawUpperItem0` / `1`: here the SHOOT state calls item 1 and the VIEW state item 0, the reverse of Japan, as SHOOT and VIEW swapped places on the international main menu.

*L3 by eye (`tools/l3_by_eye_sheets.py`, pictures in `roms/jp_rev_a/experiments/l3_by_eye/`).* The 40 names that describe a picture were drawn beside the Japanese bytes.

* **Glyph font: 23 blocks renamed after what they hold (C).** In this build the Japanese katakana area of the glyph font (`2A:4A60-5909`, 8 × 16 glyphs) holds the Latin set:
  * A-Z, _ ' , .;
  * the accented capitals Á Â À Ä É Ê È Ë Í Ï Ó Ö Ú Ü Ñ, then - & ! ?;
  * a-z, a middle dot, ~, a telephone icon;
  * the accented small letters á â à ä é ê è ë í ï ó ö ú ü ñ ç ß;
  * three small faces, 0-9, / : ~ " @.

  The Japanese slot names (`FontSlotA0`, `Glyphs8Dto94`, …) became names of the glyphs, e.g. `Font_2A_5180_Glyphs_f_to_m`. The block boundaries stay where the port put them, so some names say `_Part` or name two glyphs.
* **Sprite sheets and wild frames: 8 names confirmed (C), one renamed.**
  * the shoot-parlor art blocks are the Japanese art; two of them end with English text tiles ("Welcome to");
  * `17:7940` holds tick-rule tiles instead of the Japanese animation-title letters, renamed after its tick tiles;
  * the wild frame page 5 tiles are a new picture (TCRF: Wario Land) and its lateral strips are real tiles, all `0xFF` in Japan.
* **Left I (9):**
  * the eight `TileGap_*` blocks, byte-equal to Japan. Their Japanese note says no copy reads them, and this build's coverage recorded reads (through the VBlank copy queue and the parlor page loader); **checked (C):** in the recipe runs with the sensor model, which keep the organic and the forced reads apart (`trace/cov_us_recipe.npz`), the five blocks that keep the name (`1A:5160`, `1C:5620`, `1C:5BC0`, `1C:5CC0`, `1C:5D20`) are read only by the forced part (6 to 32 bytes each) and by no organic run, so the Japanese note holds for play: the reads are those of forced states;
  * the 6-byte `1D:7C3A`.

The Gold ROM takes the same 31 names (same bytes at the same addresses).

The names stand at **C 5,305 / I 106 (international)** and **C 5,280 / I 130 (Gold)**.

*L3 pass 5 and the code names (`tools/port_check_names5.py`, hand rows "L3 code / tables").*

Pass 5 places picture, map and source blocks from this build's own copies, with no coverage involved. Each traced call to a copy routine whose bank, source and length are loaded with constants just before it gives the range that routine copies. Each `dwb` line of a pointer table gives its entry number. 26 names became C:

| Rule | Names | What it does |
|---|---|---|
| `copy-loader` | 7 | the name's routine copies the block |
| `copy-relabel` | 6 | renamed after the only routine that copies it, e.g. `25:7CA0` after `Mode08_State16_CreditsScroll` |
| `copy-descr` | 5 | descriptive names kept, such as the credits ending-plate tiles, with the copying routine in the note |
| `entry` | 8 | names numbered after a Japanese table renamed after this build's table and entry number, e.g. the eight VIEW-menu background frames `ViewMenu_AnimateBackground_0`-`7` and the stamp icon `1D:7C40` (entry 12 of `Stamp_CatIconSrcTbl1`) |

Code and table names, read one by one:
* **Confirmed (C):**
  * the two OAM lists (read by the routines they are named after);
  * the two animation-editor entry tables (their words are the three named routines);
  * `Shoot_DrawContrastMark` (18 of 19 instructions the Japanese ones);
  * `Credits_PageB_RowValue` (code read: computes a row offset and copies one row of `27:55D0`);
  * the SGB border map;
  * the seven Japanese leftover routines (every instruction pairs with the Japanese routine and no routine names them).
* **Renamed (C):**
  * three sound data blocks, after the sound effects that read them;
  * the character-pick animation table, after its reader `Run_DrawPickedCharacter`.
* **Still I:**
  * `MainMenu_DrawUpperItem0` / `1` (twins; the VIEW state calls item 0 and the SHOOT state item 1, the reverse of Japan): whether the name follows the position or the item is to decide;
  * `Stamp_PaletteCursorFnTbl`, whose bytes here are not the code pointers its note describes.

Gold takes the same decisions where the bytes are equal.

The names stand at **C 5,343 / I 68 (international)** and **C 5,317 / I 93 (Gold)**. The open international names are in `port/l3_open_us.csv` (every international I name is in `roms/us_eu/disasm/sym_settled_unused_us.csv`, written by `tools/port_settled.py`):
* 48 picture and map blocks, mostly loaded through the VBlank copy queue or by several routines, so neither the listing nor the coverage names one loader;
* 11 code and table names;
* 9 byte-equal tile gaps.

*L3, read sites and the last tables.*

**The core's read sites were wrong after interrupts** (`coverage/src/gbcov.c`). A read's site is the call that selected its bank. When the VBlank interrupt switched banks in the middle of a far copy and switched back, every later read of the copy was credited to `Irq_VBlank`; reads made after the selecting routine had returned kept its site too. Two fixes:
* the site is saved at each interrupt and restored at `reti`;
* a read with a stack pointer above the one of the bank switch records no site.

The core can also record the routine that queued a VBlank copy (`GBCAM_QPC`) and the reader's call chain (`GBCAM_RCHAIN`). `tools/port_queue_origin.py` replays a corpus with them. The VBlank queue copies none of the open blocks.

Passes 4 and 5 now decide from the same base layers (pass 5 keeps pass 4's decisions) and key the listing's references by address, so a rerun after a rebuild gives the same names. They were rerun on these sites: the replay of the two international corpora, `q3_us_*.npz`, 18,294 entries. The SGB border blocks have no `module` rule, since a DMG run never reads them.

What changed:
* **SGB border blocks: C by code read.** `Sgb_SendVramTransfer` copies the 0x1000 bytes that follow each transfer packet to `0x8800`, so the border tiles, map and palettes are the data after their CHR_TRN / PCT_TRN packets.
* **Twins swapped (the name follows the item).** The routine called by the SHOOT state (`07:7984`) is now `MainMenu_DrawUpperItem0`, the one called by VIEW (`07:794E`) `MainMenu_DrawUpperItem1`; their animation tables follow.
* **Glyph loaders renamed.** The routine at `09:54BD` loads list A, so it is `Kb_LoadGlyphSetA`; `09:54D5` loads list B, so it is `Kb_LoadGlyphSetB`. The port had shifted them by one (this build has two loaders; list C is reached only through the key table).
* **`Stamp_PaletteCursorFnTbl` and `Stamp_PageCountTbl` removed.** `Stamp_MoveCursor` reads `Stamp_PaletteCursorTbl` with the category × 4, so the 60 bytes `04:5600-563B` are one table of cursor limits (15 categories). The two Japanese labels sat inside it. The same holds in the Japanese ROM (17 × 4 bytes, `04:5648-568B`): the two labels were removed from `sym_names_jp.csv` too, the block typed as one table of 4-byte rows, and `renamed_jp.csv` records the removal.
* **`Main_Entry_Tbl5531` removed.** Its 6 bytes are the end of `Stamp_DrawPaletteCursor_Tbl5528`, one cursor sprite id per category.
* **Tile gaps.**
  * Three are read in this build and renamed: `1C:5160` after `Mode1A_State02_Setup` (hot-spot editor tiles), `1C:570E` after `HotSpotEd_ShowJump`, `1C:5720` after `HotSpotEd_CopyNumberTile` (the sound-number tiles).
  * The other five and `1D:7C3A` are read only in the VBlank interrupt and by the printer packet sender in forced states, so they keep their names (I).
* **Confirmed (C):** `MainMenu_SlideA_Tbl2` / `3` (no `ld de` loads them here either) and the song `0x0E` pattern.

The names stand at **C 5,351 / I 57 (international)** and **C 5,325 / I 82 (Gold)**. The open international names are in `port/l3_open_us.csv` (every international I name is in `roms/us_eu/disasm/sym_settled_unused_us.csv`, written by `tools/port_settled.py`):
* 48 picture and map blocks with several readers;
* 6 tile gaps and blocks without a loader;
* 3 others: `Bank00_ZeroFill`, the zero tail of bank 01, the one-byte `Sfx1_Data_4362`.

*L3 pass 7 and the shared blocks (`tools/port_check_names7.py`, hand rows "L3 shared blocks").* Blocks that several routines read follow the Japanese policy for shared assets: the name gives one consumer and the note lists the others. Readers come from the interrupt-safe read sites (copy helpers replaced by their callers; interrupt, main-loop and boot sites left out). Pass 7 made 18 names C:

| Rule | Names | Holds when |
|---|---|---|
| `shared` | 5 | the name's routine is one of the readers |
| `module` | 8 | a descriptive name whose module is the module of the main reader: the parlor pages read by `Parlor_LoadPage`, the `Mode16` option maps read by `Mode16_BuildOptionList` |
| `relabel-top` | 5 | renamed after a reader that holds at least 60 % of the read bytes when the named routine does not read the block here |

15 more were named by hand from the same data, each with its readers in the note:
* the main-menu tiles of bank 11, after `MainMenu_LoadBaseTiles` / `MainMenu_SlideB_Step` (the twins do not read them);
* the parlor tiles of `1C:4F00` and `21:6521`, and the page-1 record `1C:4000`;
* the animation-editor labels, read by mode 0x12;
* the album screen tiles `20:7500`, after `Album_ShowPageScreen`, which with four other album routines copies them;
* the stamp icon tiles `1D:7B41`;
* `27:5490`, a part of `27:50B2` that the credits read;
* the parlor page-2 map, from its `Parlor_PageTbl` record.

Five pass decisions now win over older hand rows that had kept them at I.

**The tiles of `0D:7000-78FF` (C).** They are byte-equal to the Japanese block (`roms/jp_rev_a/experiments/l3_by_eye/fill_0D_7000_jp_vs_intl.png`): the TCRF Magic-bank tile 96 times (`0D:7000-74FF`, `0D:7800-78FF`), a cross tile 30 times (`0D:7500-765F` and between the rows of the kanji strip), the kanji strip and two corner tiles at `0D:77E0`. They have no loader here either. `Shoot_LoadTimerScreen`, which the coverage replay records as their reader, copies only from bank 0x17 in all 82 records of its table `06:6E36`, so those reads come from forced states.

**Names: C 5,281 / I 130 (international), C 5,280 / I 130 (Gold).** The last 22 shared names were settled from their bytes, the code and the neighbouring copies, and 25 Gold names that still carried an older name were given the international name of the same block. Then the tags follow the evidence, as in the Japanese listing (`tools/port_evidence_tags.py`): every name whose claim is that something is unused, dead, unreferenced or never loaded, or whose Japanese counterpart is I, is I, because that claim rests on the absence of evidence. The international I names are listed in `roms/us_eu/disasm/sym_settled_unused_us.csv`.

The 22 international names left (each I name today is in `roms/us_eu/disasm/sym_settled_unused_us.csv`, written by `tools/port_settled.py`):
* 12 maps and tiles whose only reads come from routines unrelated to their content (`Parlor_AnimQueenTiles` reading pen-menu map rows, `Link_DrawPressAText` reading keyboard rows), which look like reads through computed addresses rather than loads;
* the alternate exchange stand-by tiles `14:4000` (no loader in either ROM, §16.24);
* the six tile gaps;
* `Bank00_ZeroFill`, the zero tail of bank 01, `Sfx1_Data_4362`.

*L2, observed (`tools/port_never_run.py --rom`, `roms/us_eu/port/never_run_us.csv`, `roms/gold/port/never_run_gold.csv`).* The code of the static trace (118,153 bytes) is executed at **97.1 %** (114,681 bytes; Gold 96.0 %, 113,427 of 118,176), the union of two coverage files. (1) `roms/us_eu/trace/cov_us_runs.npz` (Gold `cov_gold_runs.npz`): the coverage runs of this build (`GBCAM_SITE_ALL=1`), one hour with the unlocking saves (`tools/jp/make_unlock_saves.py`, counters at 99, CoroCoro tag), the ten Japanese corpora of `coverage/results/corpus/` replayed on this ROM (`coverage/tools/replay_corpus.py`, with the hot-spot saves of `make_hotspot_saves.py`), 300 damaged saves (`damaged_saves.py`), the effect-slot sweep in SHOOT (`sweep_vars.py`, D7EB / D7E3 / D7E4; `SWEEP_TAINTED=1` lets it start from forced entries) and the automatic single-variable sweep (`sweep_auto.py`). (2) `roms/us_eu/trace/cov_us_witness.npz` (Gold `cov_gold_witness.npz`): the targeted scenarios, listed below.

*The targeted scenarios (printing, picture exchange, every printer error).* BGB scenarios run by `tools/port_bgb_witness.py`. Every never-run block head of the trace gets a logging breakpoint, plus a control breakpoint on the entry point that proves the log is written. Scenarios and results: `roms/jp_rev_a/experiments/port_witness/bgb_scenarios.json`, `bgb_results.jsonl`. The international routes were found in the project's core and are written in the tools.
* **Printing** (printer helper `tools/jp/bgb_printer.py`), from VIEW → photo → PRINT: one photo with each wild frame 0-7 (3 pages each), the comment card (Start; 2 pages, 69 packets, `Mode1C_State08_PrintJob_CommentCard` runs), the card with a wild frame, both exposure settings, the multi-photo print of mode `0x1E` (3 photos; feed changed both ways), the print menu's own photo picker, and a print with no printer.
* **Printer status bytes**, on the comment-card print, injected by the helper (`PRN_ERR`):
  * each of the 8 status bits at the first INIT, the first PRINT, the third DATA and the second INQUIRY (60 packets in a row).
  * Results (end state, packets; baseline `1C:03`, 69 packets, 2 pages):
    * bit `0x10` stops the job on the error screen `1D:0A` at every command (INIT: 1 packet, DATA: 5, INQUIRY: 6, PRINT: 16, after the first page);
    * `0x20`, `0x40`, `0x80` held at INQUIRY: `1D:0A` after the first page (19 packets);
    * `0x01`, `0x04`, `0x08` held at INQUIRY: both pages, 43 packets (fewer polls);
    * `0x02` held at INQUIRY: both pages, 108 packets (more polls);
    * `0x01` / `0x02` at DATA: one packet more (71);
    * `0x01` / `0x02` at PRINT: the PRINT is sent again, 70 / 90 packets;
    * every other case is ignored (69 packets, both pages);
    * no printer: `1D:0A`.
* **D.J. score print** and every field of the three editor pages: `tools/port_core_scen.py` in the core, joypad only. Route: Space Fever II, shoot the D.J. ship, A ×3, Select. The print is Start, Start+A, from each page.
* **Picture exchange:** two BGB instances on the link cable, sender with the unlocking save, receiver with a clean BGB-made save. International → international, Gold → Gold, international → Gold and Gold → international all end normally (`0E:00`); `Photo_SaveReceived_Far` runs on every receiver. With a full album on the receiving side both screens show "data transfer error".
* **Hot-spot effects 0-15 and sounds 0-0x1F:** `tools/port_hotspot_forced.py`, a **forced** witness as in Japan (`tools/jp/hotspot_effects.py`). One WRAM poke arms hot spot 0, then a real A press.

Core-side runs that were not finished (they are not in the coverage): an exhaustive core injection (`tools/port_printer_status.py`, every status `0x01-0xFF` at each command, every bit at every packet) was stopped. The Japanese grid (§16.16) already covers the same code. Its tool stays for reruns.

*Credit by equivalence (`JP_EQUIV`).* The code here is mostly the Japanese code, so rerunning every Japanese scenario would mostly re-prove the same thing. A never-run instruction is credited when all of these hold:
* the port pairs it with a Japanese instruction that ran in Japan (the v8 union or `roms/jp_rev_a/assets/witness_jp.csv`);
* the pair is byte-identical, or differs only in relocated address operands (`code_map` kind `same` / `operand`, never `imm`);
* every static way into it (jump, call or jr source, or the instruction falling through into it) is paired the same way.

The Japanese run is then its witness. It is a separate class, never counted as executed in this build.

The never-run bytes are classed through the port's instruction map:

| Class | International | Gold | What it is |
|---|---|---|---|
| total never run | 3,472 B | 4,749 B | |
| `JP_DEAD` | 482 B | 470 B | proven dead in Japan too |
| `UNUSED` | 958 B | 1,011 B | the leftovers and dead roots named `Unused_*` (with `Unused_Kb_LoadGlyphSetC`, `09:54ED`, 9 B, traced since; the table was regenerated) |
| `JP_EQUIV` | 1,987 B | 3,223 B | credited by equivalence: SGB init sequence, stamp mirror buffers, fast calibration sanity check and diagnostics, image-effect half copies, the RUN! celebration, sound steps, Space Fever II boss, D.J. fields, link interrupt stages |
| `UNREACHABLE` | 45 B | 45 B | no Japanese pair, proven unreachable from every shipped caller (`port/unreachable_<s>.csv`, hand table): see below |
| `NEW` | 0 B | 0 B | |
| `JP_RAN` | 0 B | 0 B | the last byte, `07:516D`, was reached on a patched copy (forced, below) |

*The last differing code (`tools/port_l2_rest.py`, in the core, merged into `cov_<s>_witness.npz`).* Four pieces of code differ from the Japanese code by an immediate operand or are new in this build, so they cannot be credited by equivalence and were run here:
* `AlbumB_CheckGate` (`02:4D72`; Gold `02:4D89`), the Space Fever II band of 5,000 points and more. Input: a save whose best score is 5,000 or 7,000 (SRAM `10C5-10C8`, checksum and echo recomputed). Route: VIEW, A, then Right ×12 in the album grid until an album B picture loads.
* `Run_DrawCrown` (`09:708B`) and `Run_Celebration`: RUN! RUN! RUN! won (place 1) and the flag hoisted. Route: Space Fever II, A pulsed without moving shoots the RUN! ship, then A every 2nd frame in the race and on the result screen.
* `HotSpotEd_ShowSoundTile`, sound `0x1F` (`03:7479`, new code): STUDIO → SPECIAL → HOT-SPOT, photo, slot, SOUND; Up until the slot's sound is `0x1F`, then A ×6. The exit dialog `1A:09` reopens the picker and shows the sound tile.
* `Mode0A_State03_SliderBrowse`'s border reload (`04:7571`), **forced**. In this build the only instruction that writes 1 to `wSliderRedraw` (`0xD67E`) is in `Unused_Mode0A_PhotoStepWrap` (`04:7C7C`), which nothing references. The redraw branch therefore cannot be entered in normal play (C, code read). The variant pokes `0xD67E` = 1 and an album B photo number into `wCopyPhotoIdxA`, and the border map is reloaded.

The first three are joypad only.

**Reached on a patched copy (forced):** the final `ret` of `LinkPick_RequestRemotePage` (`07:516D`, 1 B). It runs when a receiving unit that browses the partner's album gets its thumbnail page before the 180-frame deadline (`wLnkHalfDone`).

* *In BGB the page is always late*, on the Japanese ROM as well: eleven exchanges and four receiver-initiated ones on the plain ROM end on message `0x0C` (`0E:14`). Timed in BGB (breakpoints at the request `07:5146` and at `07:516D`, frames counted at the VBlank vector): the first page arrives 201 frames after the request, and a second page (asked for by paging with the receiver's D-pad) after 207, against a deadline of 180. On the plain ROM the time-out fires at frame 179. A page is 2,055 exchanges of about 5,980 cycles (§14.2), about 175 frames on the wire alone, so the margin is a few frames at most.
* *On two real Game Boys the page arrives in time:* six pages, 2.2 to 5.8 frames before the deadline, measured in a logic-analyser capture (docs §14.10). The project's core, two units joined cycle by cycle, agrees: 1 tick of the 180 left (docs §13.9). So the branch is reached on hardware, and BGB is the one that is late (README: the Game Genie codes `00A-8BB-3AE`, Japanese `00A-CEB-3AE`, remove the deadline).
* *The forced run.* As for the Japanese ROM, the deadline is switched off in a copy of the ROM: one byte, `07:4A8B` `dec [hl]` -> `nop` in `Link_TimeoutTick`. The copy is not committed; make it by changing file offset `0x1CA8B` from `0x35` to `0x00`. In the receiver-initiated exchange, the initiator on a clean save presses Right (receive), A, waits, A; the responder on the unlocking save presses A every 90 frames from frame 1700 or 2900 (the route of `tools/jp/bgb_link_rx.py`). Both patched runs complete (`0E:00`) and hit `07:516D`, with 58 never-run block heads (82 bytes) on the two units, merged into `cov_us_witness.npz` as a forced witness (scenarios `intl_rx_patched_*` in `roms/jp_rev_a/experiments/port_witness/`).

**The 45 `UNREACHABLE` bytes, in both ROMs** (class `NEW` ; purple on the reachability maps): the ROM-bank branch and the 2-byte remainder of `Vram_CopyFromBank4_Padded` (`00:05AD-05BB`, `05FC-0619`). Its nine callers (the hot-spot effects in bank 03) all pass a source at `0x8000` or above (SRAM `wPhotoImage`, VRAM `0x9000`) and a count of `0x10`, `0x600` or `0x800`, a multiple of 4. So these bytes cannot run from any shipped caller (C, code read): they are the general-purpose part of a routine that this build only calls one way.

Levels for this ROM:

* L0 and L1 done: every byte typed and of a settled kind (0 untyped bytes in the port queue, 0 uncertain bytes on the map; the same for the Gold ROM).
* L2 done (static): observed 97.1 %, 1,987 B credited by equivalence, every JP_RAN byte executed (the last one on a patched copy, forced), 45 B unreachable from the shipped callers (above).
* L3 done: C 5,281 / I 130 by evidence; the I names are the unused, dead or never-loaded ones, listed in `roms/us_eu/disasm/sym_settled_unused_us.csv`.
* L4 done as for the Japanese ROM: names and constants applied in the listing by `sym_fix.py --const`.
* L5 done: a buildable, generated tree. The Gold edition has its own tree `roms/gold/src/` (`make TREE=gold check`).
* Relocation tested (`tools/relocation_test.py --tree us_eu | gold --banks all`, `roms/us_eu/disasm/relocation_test_us.csv`, `roms/gold/disasm/relocation_test_gold.csv`). The 22 (international) and 21 (Gold) banks with 16 bytes of end padding were moved at once, and the 2,864 entries of the organic corpus were replayed in the core: all identical, after three fixes that the test found:
  * bank 7: the three callback words of `MainMenu_UpperItem1_AnimTbl`, a table no run of these builds reads, given by hand in `rom_operands_manual_<tag>.csv` and written as labels by a new rule of `tools/rom_operands.py`;
  * bank 4: the first two words of `Stamp_DrawPaletteCursor_PtrTbl54CC`, left as bytes by a hand type row that gave `Stamp_BuildGraphicsLayer_Tbl54AE` its Japanese length, 34 B, where this build has 30 for its 15 categories;
  * record 12 of `Stamp_CatIconSrcTbl1`, whose target `1D:7B20` had no label.

Of the data names whose bytes differ, few blocks occur unchanged elsewhere in the international ROM. The rest are new pictures (English text in graphics), to be typed from the international loaders and tables, not from the Japanese layout.
