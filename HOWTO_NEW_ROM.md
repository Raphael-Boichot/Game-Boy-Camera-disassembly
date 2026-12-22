# How to disassemble the next Game Boy ROM (playbook written from the Pocket Camera (Japan) Rev A work)

For whoever gets a new ROM; section 11 adds the lessons of the later work (Hello Kitty, the prototype, the sensor model, the final clean-up). Everything here was done at least once on `fdcfe686cf4df461e870b6e53b2b5a8b`
(docs §1-§18); what was left out is marked **left out here**. Read `CLAUDE.md` first (standing rules, gotchas), then this file.
The ROM is never in the repository: ask for it, and for every sibling ROM (other region, revision, edition).
A condensed copy of this playbook, in skill format, is `skills/gb-rom-disassembly/SKILL.md`.

## 0. What "done" means: seven levels, L0 to L6

Say which level a claim is about. The Pocket Camera status is in docs §1.3.

| Level | Definition | Test |
|---|---|---|
| L0 | The listing reassembles to the same md5 | `make` prints the md5 |
| L1 | Every byte typed (code / data with row width / text / padding) | the `.sym` covers 100 % of the ROM, builder reports no hole |
| L2 | Code *proven* (recursive descent, 0 unresolved indirect jumps) and **observed** (emulator coverage, forced runs) | `rom_trace.py` + coverage report |
| L3 | Every routine and asset has a name with an evidence tag; the doubts are listed | `sym_names_*.csv`, `sym_unconclusive_*.csv` |
| L4 | RAM variables and constants applied in the source (`wMode`, `hOamOffset`, `MODE_*`), no raw `[$D5CE]` | `grep` for raw RAM operands is empty |
| L5 | A source tree a person can build and edit: split files, assets as `INCBIN` / PNG / text sources, a `make` that checks the md5 | tree in git, CI check |
| L6 | Understanding: a comment layer over the source, the texts decoded with the ROM's own table (docs §16.27), the names reviewed by a human | `comments_<tag>.csv`, `tools/text_check.py`, answers file |

Do L0-L2 first (a few passes), but **start L4 and L5 as soon as L2 exists**: this project left them to the end (the RAM names and constants of L4 came last, L5 last of all).

**How a status is written** (every ROM, every README): each level is `done`, `partial: <what is left, with a count>` or `not started`, with the file that proves it. A level is `done` only when its test above holds in full for that ROM:

* L2 `done` needs both halves, proven (0 unresolved) and observed (a coverage file of runs of this ROM); a trace alone is `partial: static only`.
* L3 `done` needs every routine **and** every data block named, with no placeholder (`Data_BB_AAAA`, `Code_BB_AAAA`), and the doubts list. Routines named but data left at placeholders is `partial: N placeholder names`.
  * *Leftovers.* A run of bytes that nothing in the build reads, runs or explains (no type row, no traced instruction, no reader, and the L2 runs neither read nor execute it) is not a placeholder. It is named `Leftover_BB_AAAA`, tag I (C when its content is identified exactly, such as a sine table), final, and listed in `sym_settled_unused_<tag>.csv`.
  * *Known content.* When its content is known, the name says it and the layout map colours it. An exact copy of an identified block is `Leftover_BB_AAAA_<name of the block>` and inherits the block's type row and map kind. A copy of a part of it, found at any offset and alignment, is `_PartAAAA`; an edited version (60 % or more of its bytes equal at one shift) is `_Variant`. A copy of a routine is typed data, drawn as *code copies*.
  * *Text and PC memory.* Text in clear left by the build tools is `Leftover_BB_AAAA_AsmSource` / `_SrcListing`. Memory of the development PC (proven by its strings, x86 code or the linker's in-memory symbol records) is `Leftover_BB_AAAA_PcRam`. Their map kinds are *source text* and *PC memory* (`rom_layout_map.py --leftover-kinds`). Every text in clear goes to `assets/text_sections_<tag>.csv`.
  * *TCRF assets.* Unused assets that TCRF shows are named as the Japanese ROM names them (`Unused_TCRF_<What>_Gfx` / `_Map`) and listed in `assets/never_reached_<tag>.csv`

## 0.1 One layout for every ROM folder (target)

The Japanese Rev A folder is the reference for **what** a ROM folder holds; this section fixes **where** each file goes and **how** it is named, the same for every ROM. A ROM below a level simply has fewer files; it never has the same file under another name or in another place. The migration of the existing folders is listed at the end of the section.

**Tags.** One tag per ROM, the suffix of every file of that ROM; the folder names do not change.

| ROM | folder | tag | ROM file and symbol file (mgbdis reads `<ROM basename>.sym`) |
|---|---|---|---|
| Pocket Camera (Japan) (Rev A) | `roms/jp_rev_a/` | `jp` | `pocketcamera_jp.gb`, `pocketcamera_jp.sym` |
| Game Boy Camera (USA, Europe) | `roms/us_eu/` | `us` | `gbcam_us.gb`, `gbcam_us.sym` |
| Game Boy Camera Gold (USA) | `roms/gold/` | `gold` | `gbcam_gold.gb`, `gbcam_gold.sym` |
| Pocket Camera (Hello Kitty) | `roms/hello_kitty/` | `kitty` | `pocketcamera_kitty.gb`, `pocketcamera_kitty.sym` |
| Pocket Camera Prototype (Japan) ("DEBAGAME") | `roms/prototype_debagame/` | `proto` | `pocketcamera_proto.gb` (as dumped), `pocketcamera_proto_bgb.gb` (BGB copy), `pocketcamera_proto.sym` |

The international ROM is `us` in every file name, tool option and evidence folder (not `intl`, `usa`, `usa_eu` or `international`; "international" stays the word in prose). The ROM files have no other names (no `jp.gb`, `intl.gb` links).

**The folder.**

```
roms/<folder>/
  README.md                         fixed sections, see below
  <rom>.sym                         generated by tools/sym_build.py, never edited
  <rom>_ram.sym                     RAM names for the debugger (from L4)
  <tag>_rom_layout_map.png          what each byte is
  <tag>_rom_reachability_map.png    what the runs reached (from L2)
  <tag>_screen_tree.png             screens reached in BGB (from L2)
  intake/                           L0: intake_header.csv, intake_banks.csv, intake_roundtrip.txt (tools/rom_intake.py)
  disasm/                           names, types and the L4 tables
    sym_names_<tag>.csv             THE names of the ROM: the input of sym_build, what a reader opens
    sym_types_<tag>.csv             THE types of the ROM
    layers/                         layers merged into the two files above (none for jp)
      sym_names_<tag>_<layer>.csv, sym_types_<tag>_<layer>.csv
    sym_unconclusive_<tag>.csv/.md  the doubts list (every ROM from L3; no doubt = a file with its header only)
    sym_settled_unused_<tag>.csv    the names whose I tag is final (proven unused); renamed_<tag>.csv, owner_answers_<tag>.csv when they exist
    ram_names_<tag>.csv, ram_exclude_<tag>.csv, ram_highbyte_<tag>.csv          L4
    const_names_<tag>.csv, const_types_<tag>.csv, const_tables_<tag>.csv, sound_names_<tag>.csv,
    state_names_<tag>.csv, state_helpers_<tag>.csv, state_shared_<tag>.csv      L4
    charset_<tag>.csv, charmap_<tag>.inc, text_tables_<tag>.csv                  L6 text
    rom_operands_<tag>.csv, rom_operands_manual_<tag>.csv                        L5
    match_<ref>_<tag>.csv, similar_<ref>_<tag>.csv                               names found in another ROM
  trace/                            L2: what the code is and what ran
    trace_<tag>.json                the current static trace (older traces leave the tree unless notes still cite them: then trace_<tag>_v1.json)
    trace_<tag>_unresolved.md       the indirect sites left (0 when L2 is proven)
    extra_roots_<tag>.json          hand-resolved roots (+ extra_roots_<tag>_hand.json when a tool writes the first)
    trace_config_<tag>.json, rom_trace_labels_<tag>.sym                          tracer inputs, when the tracer needs them
    cov_<tag>_runs.npz              organic runs of THIS ROM, merged (core)
    cov_<tag>_bgb.npz, cov_<tag>_forced.npz, cov_<tag>_witness.npz               BGB-observed, forced, witness runs
    rom_map_<tag>.csv               every byte: code / data, executed / read / never
    cov_<tag>_*.npz                 the coverage arrays of the runs, one key convention for every ROM: ex (executed),
                                    dr (read as data), rdr (the first reader, 0x80000000 | bank << 16 | pc), as the Japanese files
  port/                             ported builds only (us, gold): the machinery of tools/port_build.py
    code_map_<tag>.csv, map_segments_<tag>.csv, map_inserted_<tag>.csv, diff_<tag>.npz,
    port_report_<tag>.csv, port_l4_report_<tag>.csv, hand_queue_<tag>.csv, never_run_<tag>.csv,
    cov_jp_in_<tag>.npz             the Japanese coverage carried through the map (not runs of this ROM)
  wram/                             L4: WRAM / HRAM
    INDEX.md
    wram_access_<tag>.csv           every proven access (tools/wram_db.py)
    wram_summary_<tag>.csv          per address
    wram_<region>_<tag>.md/.csv     region notes (jp: all regions; other ROMs: where they differ from jp)
  sram/                             SRAM
    INDEX.md                        what the folder holds, the access counts, and what differs from jp
    sram_map_<tag>.csv              flat range, RAM bank, block, field, tag C/I/?, the routines that write / read it (jp: the hand table, with
                                    docs §3 as its readable text; a ported build: carried from jp by tools/sram_map.py)
    sram_access_<tag>.csv           every proven SRAM access site (tools/sram_db.py)
  assets/
    layout_by_bank_<tag>.csv, layout_kind_overrides_<tag>.csv, copy_sites_<tag>.csv
    never_reached_<tag>.csv         assets that no organic run put on screen (one format for every ROM)
    other asset tables of the ROM, always <name>_<tag>.<ext>
  screens/                          explore.csv, extra.csv, cancel.csv, screen_MM_SS.png, extra_MM_SS.png, boot_*.png
  src/                              L5 source tree; its includes are <name>_<tag>.inc (charmap_jp.inc only for Japanese leftovers)
```

Rules:

1. **Every file of a ROM carries its tag** (`wram_access_jp.csv`, not `wram_access.csv`), except the fixed names `README.md`, `INDEX.md` and the `screens/` files.
2. **`disasm/sym_names_<tag>.csv` is always the final table.** In the Japanese folder it is the edited file. In every other folder it is written by the ROM's merge tool from `disasm/layers/`, and the hand layer is the one to edit. Layer names come from one list, applied in this order (later wins): `port` (carried from the Japanese tables), `auto` (written by a tool from this ROM's trace and types), `loaders`, `reads`, `checked`, `hand` (always last). The `source` column of the final table names the layer.
3. **`trace/` holds the trace and the coverage of the ROM itself, `port/` only the port machinery.** A ROM that is not a port (`kitty`, `proto`) has no `port/`. The coverage pipeline stays in the top-level `coverage/` (the core, its tools and the run archive serve every ROM), but the merged result of each ROM is copied into its own `trace/`.
4. **Every ROM gets the same three maps**, drawn by the same tools with the same legend: a layout map, a reachability map as soon as runs exist, a screen tree as soon as BGB screens exist.
5. **SRAM and WRAM use the same files for every ROM.** The Japanese tables are the reference; another ROM's notes say only where it differs, with the routine that proves it.
6. **References**: a section of the notes is `docs §N.M`; a file is its path from the repository root.

**The ROM's README**, in this order: title and md5, with one line on what the ROM is; the Levels table (`Level | Status | Evidence`, status words as in section 0); the maps (layout, reachability, screen tree); the files (one table, paths as above); differences from the Japanese ROM; notes by level. The top-level README keeps the ROM table (levels, hashes) and links four pages of `docs/` that give each ROM a section, in the same order: `rom_layout.md` (a paragraph on what was done, the layout map), `rom_coverage.md` (the reachability map), `unused_and_trivia.md` (unused assets, highlights, trivia), `screens_bgb.md` (the screen tree).

The existing folders were moved onto this layout  (steps 2-3 of the consistency audit; the commits of that day list each move). In a ported build every name tagged I is final (a claim that something is unused, dead or never loaded) and goes to `disasm/sym_settled_unused_<tag>.csv`, as in the Japanese folder; the doubts list keeps the `?` names (`tools/port_settled.py`).

## 1. Intake (before any tool)

1. `md5sum`, header `0x0100-0x014F` (title, CGB / SGB flags, cartridge type = MBC, ROM and RAM size, header and global checksum), file size = 2^n x 32 KiB.
2. Collect every sibling ROM and diff them byte-wise per bank. The Pocket Camera pair differs in 44 % of its bytes (§16.1): static traces and coverage numbers **do not transfer** between builds, only the structure (mode numbers, flow) does. Do not assume a diff of two regions is small.
3. Toolchain, pin the versions: `rgbds v1.0.4` (the 1.0 syntax wants `ldh a, [$FFxx]`, not `ldh a, [$xx]`), `mgbdis` master after the v3.0 tag (`github.com/mattcurrie/mgbdis`, commit 95d951a here): the v3.0 tag ignores the row width of `.data:LEN:WIDTH` and has no `.padding`, so its listing puts each table on one `db` line, `sym_fix.py` finds no word or far-pointer row, and the md5 still matches (nothing warns). `pip` and `npm` work in the sandbox, other hosts do not (the shell is allow-listed).
4. Round trip with **no** symbols first: `python3 mgbdis.py --output-dir out rom.gb && cd out && make`. If the md5 differs here, fix this before anything else (header, global checksum, bank size).
5. Emulators: write a small SM83 core you own (this project: `coverage/src/gbcov.c`, 532 lines + a `ctypes` wrapper; `gbcov_display.c` adds ROM-to-screen tracking and the forcing interface) for speed and instrumentation, **and keep BGB (Windows exe under `xvfb-run wine`) as the reference** for every screenshot, VRAM comparison and sound clip. The core draws some screens wrongly (docs §15.8); BGB is not cycle-exact either but it is the judge.

## 2. Stage A: symbol file, the one source of truth for L1-L3

mgbdis v3.0 has **no `--sym` option**: it reads `<rom basename>.sym` from the ROM's folder. Syntax: `BB:AAAA Name` (hex), and block lines `BB:AAAA .code:LEN`, `.data:LEN[:WIDTH]`, `.text:LEN`, `.padding:LEN` (LEN in hex).

Never edit the `.sym` by hand. Keep two layered tables and a builder (`tools/sym_build.py`, copy it):

* `disasm/sym_names_<rom>.csv`: `bank,addr,name,conf,note,source`. For the reference ROM this is the edited table; for any other ROM it is merged from `disasm/layers/` in the fixed layer order of section 0.1 (`port` < `auto` < `loaders` < `reads` < `checked` < `hand`). Name `-` deletes a label.
* `disasm/sym_types_<rom>.csv`: `bank,start,end,type,width,note`.
* the trace file (`trace/trace_<tag>.json`, instruction starts and lengths).
* The builder makes every contiguous run of proven instructions a `.code` block, every other byte data (fill runs of 16+ bytes = padding), then the types table carves its ranges out. It **aborts** on a duplicate name, a label inside an instruction, a hole or overlap, a non-uniform padding block. These checks caught real mistakes, keep them.

Naming: `Module_Verb` PascalCase (`Album_DrawPage`); assets carry type, bank, address, consumer (`Gfx_17_5500_...` 2bpp tiles, `Map_24_4B20_...` tile map rows, `Src_BB_AAAA_...` far-pointer source of unknown class, `Sheet_..._BB_AAAA`, `*_Part<addr>` continuation). Every name has a tag **C** (code read, emulator or BGB confirmed) / **I** (inferred from caller, neighbour, table) / **?** (doubt). `tools/make_doubts.py` regenerates the doubts list after every rename.

**mgbdis artefact to fix right away**: it prints a label for *any* operand equal to a label of the current bank (or of bank 0 below `0x4000`): `ld bc, Label` for a byte count, `ld [Label], a` for an MBC register write, far-pointer loads in the wrong bank, word tables as `db`. `tools/sym_fix.py --tables` repairs what the instruction bytes decide (bytes unchanged, md5 unchanged). Expect to extend its rules for every ROM.

## 3. Stage B: the static tracer (`tools/rom_trace.py`)

Recursive descent from: the vectors and the entry point, every code label, the mode / state tables, then **hand roots** (`roms/jp_rev_a/trace/extra_roots_jp.json`, each with a reason). Order of work that paid off:

1. Find the engine's *helpers* before anything else: banked call (`call $08C1`, A = bank, HL = target), one-way far jump, banked copy to RAM / VRAM (`0x0450`, `0x0586`...), the `rst` tables (`rst $18` = jump table, words inline), wait loops (`rst $08`, `rst $10`). Teach the tracer each helper once: that resolved 276 far calls.
2. Run it, list the **unresolved indirect jumps** (`jp hl`, computed `call`), resolve each by hand (table idiom, split immediates `ld a,lo; ld [var],a; ...`, cooperative task entries, callbacks stored in RAM), add roots, repeat until **0**. Do not stop at "few".
3. Consistency checks: no overlapping instructions, every callback ends in `ret`/`jp`, no invalid opcode on a proven path.
4. Known trap: an inline `rst` table read one word too long swallows the first instruction of the next handler (`05:48C4`): bytes were right, labelling wrong. Cap table length by the lowest target seen.
5. Separate **reachable** from **live**: 45 roots decode cleanly but nothing calls them. Keep them as "dead roots", never as code that runs.
6. Give the tracer only the first-pass labels (`roms/jp_rev_a/trace/rom_trace_labels_jp.sym`, 183 names), not the finished symbol file: it takes every name that does not start with `.data` as a code root, so a file that also names tables and tiles gives a different (wrong) trace.

`tools/rom_coverage.py` then says per bank: proven code, inline tables, referenced data, padding, unreferenced. The "unreferenced" bytes inside code banks are the hand-work list; a bank-0 `ld hl,nn` with nn >= `0x4000` is credited to every bank, so treat that number as an upper bound.

## 4. Stage C: data and assets

1. **Copy-site catalogue**: every call of the banked copy helper with constant bank / source / destination / length (`tools/asset_catalog.py`, `tools/jp/copy_sites.py`). A far pointer counts only if the immediate reaches the helper unchanged; `ld hl,TABLE; add hl,bc; ld a,[hl+]` is a local pointer table, not a far pointer.
2. Render everything: 2bpp tile sheets 16 tiles wide (`tools/render_tiles.py`, `tools/jp/bank_sheet.py`), tile maps 32 bytes wide. Typing by picture is allowed but tagged (`visually identified range`).
3. Match against outside sources (TCRF, Spriters Resource) with care: pictures can be **2x enlargements**, palettes fold, tiles flip; a 1-2 tile exact match is weak evidence.
4. Data banks nobody references are found by the **emulator ROM-read log** (which routine reads which range), not by static analysis.
5. Table-driven extents (message strips, head tables, credits rows) give the exact size of an asset: read the loop count.
6. **Look for the `26:7080` fingerprint in every other ROM** (another regional build, a later revision, another title of the same tool chain). `26:7080` of the Pocket Camera (Japan) Rev A (`Map_26_7080_Unused_Picture`, docs §16.25.2) is a full-screen tile map with no tile set, no loader and no look-alike in the two ROMs of this game, and it is not a printing layout. Fingerprint: 18 rows of 32 bytes (576 B), the picture in columns 0-19 and `0xA5` in the hidden columns 20-31, 245 distinct ids numbered by first use in a descending raster (a de-duplicated picture), a 4-column strip on the right (ids `00-23`), a 16-column picture (`24-DA`), two small blocks (`DB-F5`), one background id repeated 63 times, read only by the printer sender in forced runs. When another ROM shows a map like this, run `tools/jp/map_pattern_match2.py pocketcamera_jp.gb 26:7080 NEWROM.gb --strides 32,24,22,20` (a copy or a variant scores close to 1.000, unrelated windows 0.13-0.16; about 2 minutes per stride) and, at the match, `tools/jp/tile_seam_offsets.py NEWROM BANK:ADDR --ids 00-F5` with `--desc`, `--rot` and `--bpp 1` (any byte offset, per block, shuffled controls; judge the best offsets by drawing them with `--render`, a font region scores low without being a picture). A hit gives the missing tile set, i.e. what the map shows: write it into docs §16.25.2.

## 5. Stage D: RAM map (do this early, and wire it into the source)

1. `tools/wram_db.py ROM trace SYM OUT`: every instruction touching `0xC000-0xDFFF`, `0xFF80-0xFFFE`, `0xFF00-0xFF7F`, with R / W / P (pointer load) kinds and written constants. `tools/ram_census.py` does the same on a listing. Read-modify-write through HL is invisible: read the code.
2. Write one table per region (`wram/wram_<region>.csv`, address, name, type, writers, readers, evidence tag C/I/U) and the narrative beside it. Real saves of the cartridge RAM (SRAM) are worth more than any guess for the SRAM layout: use as many as you can get, and look for checksums, mirrors, magic strings.
3. The modes and states variables (`0xD5CE` / `0xD5CF`) tell you the screen flow: record it first.
4. **Apply the names (L4).**
   * *Why not the `.sym`.* mgbdis accepts RAM labels in the `.sym` (`00:d5ce wMode`, bank 00 so they apply to every bank) and substitutes them everywhere, but by address equality only. It has no bank scope and no `name + offset`, and it names numbers that are not addresses (`ld bc, $D5CE` as a length, `ld de, $ffdf` as -0x21). That is wrong as soon as one address holds several buffers (an overlay area) or a name covers a range.
   * **Done here instead:** a names table with a scope per row (`roms/jp_rev_a/disasm/ram_names_jp.csv`: `*`, bank, routine, one instruction), an exclusion list for the numbers that look like addresses, and a per-site pass in `sym_fix.py --ram`. The pass takes the address from the instruction bytes and the routine from the access database: R / W operands are always addresses; a 16-bit immediate only where the database holds a pointer load. The include (`DEF wMode EQU $D5CE`) is generated and `INCLUDE`d by `game.asm`. The `.sym` for the debugger is a separate file that mgbdis never reads.
   * *Check:* a grep for raw `[$Dxxx]` / `ldh [$FFxx]` is empty except the documented exclusions, and the md5 is unchanged.
   * **Constants** are the second half of L4 and use the same machinery: a names table per group, a table of typed operands (`wMode`, the key bytes, the LCDC shadow), and a rewrite that fires only on a straight line. Here the 34 modes are named after the entry labels of the mode table, so the table is derived from facts the code already carries. The straight line means no label between a `ld a, imm` and the store, or between a load of a typed operand and the `cp` / `bit` / `and` that follows it while A is untouched. Flag groups reuse the names of `hardware.inc` (`PADF_*`, `PADB_*`, `LCDCF_*`, `IEF_*`, `SCF_*`, `P1F_*`). The md5 proves the numbers; only the typing and the straight line prove the meaning. Byte tables that hold modes are listed by hand with a layout (`M` mode, `S` state) and take precedence over any word-table pass.
   * *Sound ids* were named afterwards, from the code that requests them: one id space per channel, the request routine typed as a call target, the lists of (id, channel) pairs as byte tables.
   * *States* were named last, one group per mode, from the state tables and the handler labels (`ModeNN_StateSS_Name` -> `STATE_NN_NAME`, generated by `tools/state_names.py`). A store `ld a, imm / ld [wState], a` takes the mode set by a constant `ld [wMode], a` just before it (a handler leaving its mode), or else the mode of the routine `ModeNN_...` that holds it. The state byte of a {mode, state} table takes the mode of the byte before it. Stores in helper routines named after something else keep their number.

## 6. Stage E: dynamic evidence

Order: own core with instrumentation first (fast, millions of frames), BGB second (truth).

1. **Coverage run**: fuzz joypad sequences (taps, 8 single keys, **chords** of 34 keys), seed with real saves, keep a replayable corpus (`coverage/tools/coverage_run.py`, `replay_corpus.py`). 95.3 % of the proven instructions executed this way (82.7 % by joypad + save only).
2. What is left is gated by **data or chords**, not single keys: a direction pressed while A is held, counter wraps, filled tables, out-of-range cursors, save contents, race state. Poke WRAM / SRAM between frames to force them (`tools/jp/force_open.py`). Two limits: a poke lands between frames (a value the main loop recomputes every frame cannot be forced), and a value known only inside the frame needs a two-pass snapshot / restore.
3. **Table overruns** (a state number past the end of its word table) run garbage words: count them as `state_overrun`, never as designed paths.
4. **Forcing** (docs §16.26): a core with `gb_jump`, `gb_set_stop`, `gb_force_flip`, register get / set and a write log. Enter an unreferenced function by a jump at a **safe idle point** (the main thread's `halt` / wait call; 30 base modes here, 4 modes had none), flip a gating branch to enter an unreachable block. Replay in BGB through a hook assembled into free bank-0 bytes and called from the main loop. Forced code that is proven dead stays **evidence I**: a patched PC or branch is not a way the game can run.
5. Display tracking: a core that follows every ROM byte to the screen says which assets are *really* never shown (docs §16.24).
6. BGB harness (`tools/jp/bgb_run.py`): a demo file = one joypad byte per frame (A=1 B=2 Select=4 Start=8 Right=0x10 Left=0x20 Up=0x40 Down=0x80), 250-frame boot hold, run headless (`BGB_HF=-headless` if a linked run stalls), `-stateonexit` for RAM / VRAM / OAM, `-screenonexit` (160 x 144 only), breakpoints with `-br`. About 250 runs in 4 minutes on two CPUs. Long jobs: `setsid nohup`, a foreground call over 120 s is killed.

   **Logging watchpoints are the efficient question** (`tools/jp/bgb_wp_probe.py`): `-wp ADDR[-ADDR]/VALUE/FLAGS/MESSAGE` (flags `drwxj`; banked ROM `BB:AAAA`; WRAM / HRAM too) writes the message to `debugmsg.txt` at every hit and keeps running. Expressions between `%` are expanded: `%pc%` (the accessing instruction), `%rombank%`, `%a%`, `%(d5ce)%` / `%(d5cf)%` (mode / state), `%(ADDR)%` (value read; for a write the value before it). So one replay per mode / state signature (the cheapest corpus entry), 2 workers with one BGB folder each (`BGB_DIR`), 120 watchpoints per command line, gives for every variable which instruction touches it, in which screen and with which values.

   Add a control watchpoint (a byte the replay certainly touches), test a new command line once, treat the cold-boot clear as the baseline, and classify every hit against the access table.

   Screens that a corpus replay cannot reach (the link exchange between two BGB instances, the printer, the D.J. editor, menus the organic corpus skips) need a driver: `tools/jp/wram_probe_scen.py` runs the same list through `bgb_link_wp.py`, `bgb_print_run.py`, `bgb_print_wild.py`, `bgb_dj_print.py` and `bgb_run_race.py` (the environment variable `BGB_WP` hands the list to every BGB script; `PRN_ERR=` makes the printer answer an error status); a corpus root `_zero` / `_ff` needs a pseudo-save of 128 KB `0x00` / `0xFF` in `saves_pseudo/`; a long path recorded in the core can end on another screen in BGB (timing), so read the `end` line before a verdict.

## 7. BGB pitfalls (all hit once)

* BGB refuses VRAM writes in PPU mode 3 (161 of 256 bytes landed in one test); write when the LCD is off or in mode 0 / 1.
* BGB logs numbers in hex. Its WAV runs on the emulated clock (`%TOTALCLKS%`, 2,097,152 per second) plus an offset that is constant within a run and can change by about a second between runs (-0.47 s in all four runs of the Pocket Camera sound-clip recorder, 98 requests over up to 267 s: 89 audible onsets within 10 ms of the logged NRx4 trigger, the other 9 early by 35-72 ms, no slope): find the offset once per run by content, do not count frames.
* BGB needs 3 more boot frames than the core.
* Read register writes at the right pc (`1F:525F`), not the last write of the register: later engine writes overwrite what you wanted.
* A sym parser that expects upper-case hex silently found nothing: the claim "no open asset is displayed" was wrong for that reason. Parse hex case-insensitively and test the parser on a known label.
* `pkill -f PATTERN` kills your own shell if PATTERN is in its command line: kill by PID.
* In a novelty-search runner, store the exact key history that first reached a screen value, not the index of the corpus entry the step would get: a step that adds nothing new to the corpus leaves that index to a later, unrelated entry, and the replay then shows another screen (`tools/proto_coverage.py`; `tools/kitty_coverage.py` still records the index).
* An engine without a banked-call helper (every switch written inline, the early prototype) needs a bank context per path in the tracer: the bank of the last constant written to 0x2000-0x3FFF, walked once per (instruction, context) so that shared bank-0 routines are followed under every bank, and checked: a bank-0 callee that selects a bank must restore one (`tools/proto_trace.py`).
* A dump can come with a header-patched copy that an emulator accepts (the early prototype: MBC1 / 256 KB / no RAM as dumped, six header bytes patched for BGB). Byte-compare the two first, disassemble the image as dumped, and give the patched copy to the emulator only. An image whose header was never fixed rebuilds byte-exact only when linked without rgbfix: `rgbfix -v -p 255` (the mgbdis Makefile) rewrites the checksums and the ROM-size byte (`tools/rom_intake.py --no-rgbfix`).
* Pictures from the core are not evidence of a screen (VIEW band, one stamp slot wrong): take BGB screenshots.

## 8. Evidence discipline (what kept the README honest)

* Tag every claim **C / I / ?**; "never guess" means write `?` and say what is unknown.
* Recompute any number before quoting it; regenerate derived tables with the tool, not by hand. Real corrections made in this project: `0xD92E` "never written" (the D.J. editor writes 1-8; only the *reader* is dead), flips that "keep a menu on screen" described backwards, a gate-hit range quoted from the wrong column, the "TAILS" set over-claimed.
* L3 lessons. The Pocket Camera L3 pass: 169 `?` -> 0, 610 doubtful rows -> 0, log in `roms/jp_rev_a/disasm/renamed_jp.csv`. The effect-slot pass took 88 of them off the list by measuring the effects, and the reader pass 30 more. 36 rows proven unused were set apart in a list of their own. 70 state handlers were confirmed by one BGB watchpoint pass that logs the mode and state at every execution. The 94 sound handlers took the caller name of their id: sounds are tagged by function / caller, not by ear.
  1. Asset names that embed a caller (`Gfx_BB_AAAA_Caller`) go stale when function labels are refined: refresh them in one batch and keep an old -> new CSV.
  2. A run of 16+ equal bytes becomes `.padding` and hides the extent of the table or map around it. Read the loader before trusting a split, and give maps their fill rows.
  3. Before calling a block unreferenced, check the copy-site ranges **and** the custom loaders: lists of `{src,bank,dst,len}` records (here `Parlor_PageTbl`), tables indexed by a value (`swap a` = x16, plus `sla c; rl b` = x32), glyph fonts indexed by char code (`Glyph_LoadFromCharCode`, list loaders).
  4. A far pointer whose bank is loaded into `C` or sits in a record is invisible to a scan for `ld a,BANK`.
  5. An auto label made by `ld hl,imm` for a far bank can cut a real table in two (`09:6000`). The same address can be a real local table in the current bank and a far target elsewhere: read both.
  6. A "really unused" verdict is evidence I and can fall when a loader is found (`10:74A3`). Regenerate the derived pictures or say they are snapshots.
  7. Compare hex addresses in Python, not awk (`6E80` is a number to awk).
  8. **Sprite positions create false labels.** `ld bc,$xxxx` before an OAM meta-sprite call is a position (B = x, C = y), and the auto labeller turns any executed 16-bit immediate that equals a ROM address into a data label (19 here, six of them cutting one 2 KB shift table). Teach the labeller the callee list, and re-read every table that was cut at an odd place.
  9. **Indexed font and record-list loaders** hide whole banks from a copy-site scan: a font addressed by character code (`7600 + 16 k`), lists of `{meta id, duration}` or `{src, bank, dst, len}` records. Find the routine that walks the list before calling a span unused, and withdraw the verdict in the derived lists.
  10. **A read check on the real emulator** is cheap. Replay one corpus entry with logging watchpoints (a write per hit, emulation goes on) and a control watchpoint on bytes that certainly are read; a count of 0 then means "not read" (`tools/jp/bgb_wp_probe.py`).
  11. **A bank of image or data transforms is named by measuring it, not by reading pointers.** Patch one call in the main loop to a stub in the padding that loads test inputs and calls the routine. Run it once per routine on random data and on coordinate-coded pictures (two bits of x or y per pixel, four pictures per axis), and decode the source of every output pixel. The sampling rules give the name and the check against random data proves it; a pointwise rule that fails on a few pixels points at a table error (`0A:774D`; `tools/jp/bgb_effect_slots.py`).
  12. **A 3-byte table is a far-pointer table only if its reader hands the three bytes to a banked copy.** The podium records `09:65CA` / `09:65FB` hold `{x; y; animation entry}` and read as `{lo,hi,bank}` = `13:5C80` / `14:5C78`; the six labels made from them cut a 2 KB credits tile set, two more 2 KB tile sets and an icon entry. Read the table's reader (the 19 other `{lo,hi,bank}` tables of the ROM all end in `Vram_CopyFromBank` / `Mem_CopyFromBank`) and compare each target with the copy lengths of the block it falls into: a target inside a block that a copy site loads whole is not an asset start.
  13. **An auto-named table carries the kind the labeller guessed** (`_Gfx`, `_Map`, `_PtrTbl`). Of 30 such tables here, the "tile data" and "tile map" ones were cursor positions, `{mode; state}` targets, cursor graphs, sprite animations, far-pointer tables and a list of numbers, and the types table had split one 9-record pointer table in three. Name each from the code of its reader. In the types table, width 2 means a word table and width 3 a `{lo,hi,bank}` table to `sym_fix.py`: type far-pointer tables 3 and leave byte pairs at another width.
* **Audit lessons** (Pocket Camera: re-check of the `?` labels and consistency audit; no count here, the numbers live in the README):
  1. **The same figure was quoted in 5-8 places** (docs §1.1.1 / §1.3 / the L-table, CLAUDE.md, the skill, this file) and drifted. Write `tools/check_repo_consistency.py` as soon as a second copy of a number exists:
     * one regex per quoted figure, compared with the file it comes from (`need=` makes a reworded sentence a failure, not a silent pass);
     * regenerate-and-diff every generated file (`.sym`, doubts list and bank pictures, layout map and per-bank CSV, reachability map);
     * check that quoted `§` numbers and asset labels exist, that a name carries its own address, and the md5 round trip.

     Validate a new pattern on the OLD file and the OLD sentence first: it must reproduce the figure the doc already states (this caught a wrong regex that matched another table's total).
  2. **A `?`, `_Aux` or `_Unref` label, or a "by eye" note, is a hypothesis.** Three of the eight `?` labels changed when re-derived: `0C:6AB0` "kana strips" was 336 B of `0x00` and 3 tiles, `0C:5800` is 23 exact tile copies of a loaded block, and the loader of `0D:7000` is absent from both ROMs. Re-derive with an exact match of every tile over the whole ROM and the sibling ROM, a loader scan (immediates with the bank, pointer tables, the copy-site CSV), then the display tracker. The tracker is value-matched, so look for duplicates of the tiles first.
  3. **Tile maps** are blocks of fixed-width rows (here 18 rows of 32 bytes = 0x240 B, 20 visible columns and 12 hidden) laid out in chains 0x240 apart. Check both neighbours and the hidden columns before fixing a start, and type the rows as a map (`data,32,Map`; five head rows were typed as tile sets). In the types CSV the rows are applied in order and the last row wins.
  4. A name that carries an address must carry its own (`Gfx_BB_AAAA_...`); a continuation of a parent asset is `_Part<addr>` with its own address.
  5. A generator that overwrites a hand-kept paragraph (`display_report.py` and the tail of `really_unused.md`), or an input list that is a frozen snapshot (`open_assets.csv`), must say so in its docstring and in the README. Otherwise it gets regenerated and loses information.
  6. A seam search with a shuffled-neighbour control is evidence only for whole maps and lower halves; an upper half does not recover true blocks.
* Keep the answers to review questions in a CSV (`roms/jp_rev_a/disasm/owner_answers_jp.csv`); names confirmed there move from I to C.
* README and checklist CSV / MD are updated **together**; the README says what was done and what was not.
* Deliver one commit per batch; `git fetch origin`, `git merge-base --is-ancestor origin/main HEAD`, `git push origin <branch>:main`.

## 9. Recommended order for the next ROM (with this project's lessons applied)

1. Intake, no-symbol round trip (section 1). Header, sibling diff.
2. Copy the builder (`sym_build.py`), `sym_fix.py`, `rom_trace.py`, `make_doubts.py`; adapt the helper list of the tracer to the new engine (banked call, copy, rst tables).
3. Trace to 0 unresolved, build the first complete `.sym` (L1), md5 check in a script that you run after **every** CSV change. Add the consistency checker (section 8) as soon as the docs quote a number twice.
4. WRAM / HRAM access database, then **apply the RAM names at once** with a per-site pass (names table with scopes + exclusion list, step 4 of section 3), not through the `.sym`. Then do the constants of modes, keys and hardware flags the same way, and the sound ids once their roles are known: the request routines take the id in A, so type the call targets, with one id space per channel; name an id from the routine that requests it and cite its sites. Commit the tables and the generated includes.
5. Name the engine, then the mode / state handlers, then assets by consumer. Tag as you go; run `make_doubts.py`.
6. Write the core, run coverage, build the reach map (code / data / never touched) and a ledger of what each run proved.
7. BGB confirmation of the mode list and of every asset class; screenshots in BGB only.
8. Text: find the font tile bank early, build the charmap from the glyph sheets and confirm it on BGB screenshots (the name and comment fields have a charset, `roms/jp_rev_a/disasm/charset_jp.csv`; the other texts are tile pictures placed by maps, read by eye; docs §16.27). Then decode every text again from the ROM with that build's own table, never a sibling's, and keep the check in the consistency run (`tools/text_check.py`, checker line `texts`): a sibling's leftover table is written with the other table only after its bytes are shown equal.
9. Split the tree (L5): per-bank `.asm` files committed, assets as `INCBIN`, a constants file, and a `make check` that rebuilds and compares the md5.
   * *Done here* by `tools/make_source.py` and the top-level `Makefile`. The tool runs mgbdis + `sym_fix.py`, then turns tile blocks into PNG (with an `rgbgfx` round trip checked per block), other big byte blocks into `.bin`, far-routine bank / address pairs into `BANK(Label)` / `Label`, label notes into comments, and finally applies macros on adjacent lines only (far copy, far call, far pointer row, set state, next state, sound request keeping A, screen on / off, `REPT` for unrolled copies).
   * `rgbgfx -r` refuses a tile count that does not fill the last row: pass the same `-x` (blank tiles to drop) to the reverse and the forward conversion.
   * A label prefix is not a type: `Img_` here named image-processing tables, not tiles.
   * *Make the tree relocatable and prove it.* Classify every operand and table word that looks like a ROM address (`tools/rom_operands.py`, each decision with its evidence in a CSV, the hand-read ones in a small manual CSV). Then move whole banks, rebuild and replay a corpus (`tools/relocation_test.py`): one build with every bank moved at once costs one replay; then bisect by bank with `--entries`.
   * *Pitfalls met here:*
     * the listing's labeller writes a data word equal to a label address as that label (the printer sync bytes `0x88 0x33`, four sound frequencies equal to bank-0 routines): the bytes stay identical, only a move shows it, and the screen comparison does not hear the sound;
     * pointers inside data records (read the bytes the runs read with each two-read idiom, then the stride of the table);
     * bank and address handed in A / C and HL / BC to copy, glyph, VRAM-queue and far-return routines;
     * ROM bytes read by absolute address (`ld a, [$5B8A]`);
     * 256-byte tables read with the page in a high register (`ld h, $73`: write `HIGH(Table)` and `ASSERT LOW(Table) == 0`, and move such banks by 256);
     * a VRAM base below `0x8000` reached by addition (`ld hl, $7700` + tile x 16: written through, so not a ROM pointer);
     * a pointer table that points into its own block (its words end where the first target begins).
   * The original program also reads past some tables (an index out of range, a glyph of code 0 that reads the last bytes of its bank). That is the ROM's behaviour: document it, do not "fix" it.
10. Second ROM (other region): trace it separately, but port the tables. The Pocket Camera pair differs in 44 % of its bytes (§1 step 2), yet mostly by blocks moved by a fixed offset: with the 16-bit address operands masked, the routines are found again by their bytes. Done for the international ROM (docs §1.5, `tools/port_build.py`): a byte map (Viterbi over candidate shifts, order kept), the tracer's addresses and roots carried through it (`rom_trace.py --config`), the trace of the new ROM (0 unresolved), an instruction-level alignment of the two traces (difflib, operands masked: 99.0 % of the instructions pair), then names and type rows carried with their tag only where the routine or the bytes are the same, I otherwise; the rest is a hand queue. A table keyed by instruction address (RAM access sites, constant sites) must go through the instruction map, not the byte map.

## 10. Files to copy from this repository

`tools/sym_build.py`, `tools/sym_fix.py`, `tools/rom_trace.py` (+ `roms/jp_rev_a/trace/extra_roots_jp.json` as a template), `tools/rom_coverage.py`, `tools/wram_db.py`, `tools/ram_census.py`, `tools/ram_names.py` (+ the two CSVs it reads), `tools/const_names.py` (+ its four CSVs), `tools/asset_catalog.py`, `tools/make_doubts.py`, `tools/check_repo_consistency.py` (adapt its patterns to the new docs), `tools/bank_pics.py`, `tools/render_tiles.py`, `tools/jp/bank_sheet.py`; `coverage/src/gbcov.c` + `gbcov.py` (core), `coverage/tools/coverage_run.py`, `replay_corpus.py`; `tools/jp/bgb_run.py`, `bgbgrab.py`, `bgb_dead_hook.py`, `gbcov_display.c`, `dead_jump.py`, `dead_flip.py`. For the later stages (section 11): `coverage/tools/rerun_rom.py`, `tools/coverage_publish.py`, `tools/make_synthetic_seed_saves.py` with `coverage/save_conditions.md`, `tools/core_link_retail.py`, `coverage/src/cam_model.h` with `sensor/lens_model.csv`, `tools/proto_leftover_streams.py`, `tools/regen.py`. Paths and constants inside them are specific to the Japanese Pocket Camera (the far-call helper addresses, the bank list, `GBCAM_*` environment variables): read each header before use.

## 11. Lessons of the later stages

1. **A sensor model replaces the hardware tests.** The core's camera (`coverage/src/cam_model.h`: the M64282FP pixel response, the MAC-GBD registers, a scene in lux; the lens in `sensor/lens_model.csv`, every value with its tag and source, edited there) was validated against bus recordings of two real cameras; after that every real-camera test was settled from the model (docs §19.10, §19.12). A recording that disagrees with the model is a model bug: the negative-image rule of the P/M bit had to be restricted to N = 0 when the prototype's own loop did not settle as the recording did.
2. **One coverage recipe for every ROM** (`coverage/tools/rerun_rom.py TAG STAGE`, docs §13.9).
   * Synthetic saves only, made by `tools/make_synthetic_seed_saves.py`. `coverage/save_conditions.md` lists each SRAM condition that a part of the code tests, the code that tests it and the save that holds it, so no real save is requested again.
   * Light changes from the lens covered to direct sun; the same seed; budgets in **frames**, not wall time (two jobs sharing a CPU did unequal work); the key paths of the reference ROM replayed on the siblings.
   * `tools/coverage_publish.py` writes the organic part (joypad, save, light) apart from the forced part (pokes, jumps): forced reads once made published classifications wrong.
   * The exec arrays keep 1 = opcode byte and 2 = operand byte, and a merge keeps the opcode (`np.where((a==1)|(b==1),1,np.where((a!=0)|(b!=0),2,0))`). Losing that distinction left 23,419 trace sites unresolved.
   * A new run is published as a union with the old runs, which are kept as `cov_<tag>_runs_v1.npz`.
3. **Linking two cores** (`tools/core_link_retail.py`, `tools/kitty_core_link.py`): run the two cores in turn, 16 cycles at a time, and join each transfer on the same cycle; with 96-cycle slices the added latency made the receive flow miss its 180-tick deadline, which looked like a game bug and was the host. Real hardware met the same deadline with 2 to 6 frames to spare (a logic-analyser capture), BGB missed it. A logic-analyser capture of the real port, when one can be made, settles timing questions that no emulator can: read it with `tools/sal_read.py` (Saleae `.sal`, no Saleae software needed).
4. **Leftovers of a development build** (the DEBAGAME prototype): a run of "garbage" can be the download stream an older build was sent in. Two record formats were found (`tools/proto_leftover_streams.py`): type 1, `01 BB LL LH NL NH` + N data bytes, chained in 1 KB packets that load consecutive addresses; type A0, `A0 NL NH D0 BB LL LH` + data + a checksum byte that makes the whole record sum to `0x00`, with `9C` command records beside them. Verify a record by its checksum, and compare two streams that load the same addresses. Older builds also leave symbol tables, in-memory symbol records, title maps with their version, and PC memory (x86 prologues `55 8B EC`, DOS paths): each gives names, addresses and an order of builds. A run nothing explains is named by what it is seen to be and closed.
5. **Unused screens, a method that worked:** (a) a BGB capture through a patched copy that copies the map and the tiles to VRAM and freezes; (b) a sibling search: a shipped map of the same size and layout (the unused `25:4B00` has the `0x2C0` bytes, 22 rows and photo place of the shipped option panel `24:6E60` loaded by `Shoot_DrawOptionPanel`, and its dead loader copies the same `0x2C0`); (c) the unused map drawn with the VRAM tile set of every state replayed from the organic corpus; (d) a ROM-wide seam search, distrusted when its best blocks are tile maps (smooth bytes read as 2bpp score low). Then settle the use from the pictures (docs §16.25).
6. **Settle uses and names with pictures.** Work step by step, one push per step; requests arrive as `<!-- CLAUDE-FIXME: ... -->` comments in tracked files (fetch before work: they arrive by push; the checker warns about each open one). Write the settled point as a fact and close it there.
7. **Clean before the commenting pass**: (a) files no tracked text names by basename, stem or folder (outputs of a tool that names them by pattern count as named); (b) dead paths quoted in backticks and broken `file.md#anchor` links, the section index rebuilt from the headings; (c) Python imports that resolve to nothing; (d) closed open points rewritten as settled statements and "what is still open" headings renamed: live docs carry no strike-through history, git keeps it; (e) the roadmap reduced to the status tables, the open work and the unknowns. The consistency checker passing says the figures agree, not that the material is still needed.
8. **The comment layer (L6):** a CSV per build (label or ROM address, place = header / step / trailing, text, tag) that each source generator merges, carried to the sibling builds through the byte map where the bytes are equal; the generated `.asm` is never edited by hand. Pilot on one well-documented group first to measure the rate.

## 12. Relocation lessons (the Hello Kitty and prototype trees)

1. **A byte-exact rebuild proves nothing about relocation.** Every address held as a number rebuilds to the same bytes; only a moved bank shows it. Move each bank with end padding by 16 bytes (256 when the bank has page-aligned tables), rebuild, replay recorded play and compare the end; then move all of them at once, because a bank that was not on the list can fail too (bank `0x04` of Hello Kitty did, only in the all-banks run).
2. **Find the culprit by comparing reads, frame by frame** (`tools/kitty_reloc_trace.py BANK PATH`): replay the path on both builds, keep for every frame the set of ROM bytes read or run, take the moved bank's offsets back by the shift, and print the first frame whose sets differ, with each byte's reader. Compare the whole set of each frame, not the first read of each byte (a byte already read once hides a later wrong read), and keep only a hash per frame on the first pass, then rerun to dump the one frame (the full sets of every frame exhaust the memory). When RAM stays the same while the end screen differs, compare the read ranges of the bank over the whole path: a copy from a wrong source can bring equal bytes into RAM and still differ on screen.
3. **Where numbers hide, in the order met:**
   * the data of script interpreters (object scripts, slot scripts): walk them from the code's entry points plus the positions the slots hold in the core's runs, with each command's argument count read from its code, and take the bank of a map from the last command that sets it;
   * the inline arguments after a call to a routine that reads the bytes after its call (`Copy_FarInline`: source, bank, destination, length);
   * addresses built byte by byte (`ld a, $lo` / `ld a, $hi` / `ld a, bank` stored to RAM): write `Label & 0xFF`, `(Label >> 8) & 0xFF`, `BANK(Label)`;
   * far-record tables {address, bank} and records of two far pointers;
   * two-level tables (a table of rows, each row a table of words);
   * `ld de, $xxxx` handed to a callee, which the operand classifier leaves undecided (its list of undecided operands is the to-do list);
   * page-aligned tables read with `ld h, $41`-style constants, which need a label at each page (one 2 KB block with one label hid six tables).
4. **Take a pointer from its reader, never from its value.** Five rows that had labelled a data word because it equalled the address of an object record were all wrong (a slot-script command, a WRAM address, a cursor table of another bank, text). A generated label in the listing at a pointer's value (`ObjScript_02_5691` for a bank-0x01 command `0x5691`) is the same trap.
5. **The source tree's typing decides what can be rewritten.** A table typed as words (`data,2`) is printed as `dw $xxxx` and the record rewriter, which works on byte blocks, skipped it: type such tables as byte rows and let the hand rows write the words.
6. **Keep the bytes the ROM reads at fixed addresses, and take the room from any padding block** (the prototype tree, `tools/proto_relocation_check.py`). Every bank of the prototype holds its own number at `0x4000` and `0x7FFF`, read there by its bank self-test: the check inserts after the first and takes the bytes from the last padding block of the bank, wherever it lies, so banks whose padding is not at their end can be moved too; bank 0 moves from `0x0150` to its padding block. A ROM with no recorded play needs its key paths first (`tools/proto_paths.py`: the menu paths, the first key history to each game state, and the coverage-run entries that add bytes read or run). The numbers found were the same kinds as above: five page-aligned tables read with `ld b, $43`-style constants (71 sites, some in code the runs never reach, so read the code, not only the runs) and a copy whose source bank is mapped by the caller (`TITL_GAMEN`), which the classifier left undecided. Check that the emulator's reset clears everything: the project's core kept one value across `gb_reset` (the frame-phase accumulator of `tick_hw` while the LCD is off, a static of `coverage/src/gbcov.c`, now in the state since 2026-12-20), so the same path replayed three times in one process ended three ways; and when a path still differs, find what the ROM itself does with addresses before calling it a pointer (the prototype saves its stack with every picture).

## 13. Methods of the Hello Kitty and prototype work (moved from their READMEs)

1. **A ROM with its own engine gets its own tracer** (`tools/kitty_trace.py`, `tools/proto_trace.py`). Write the engine conventions in the tracer's docstring as you read them: bank register and shadow, far call and return, jump-table helpers, routines with inline arguments, object creation. Cut a word table at the lowest target seen. Read every other table length by hand into the roots file, with its reason (a word that lands inside an instruction, a next table that starts there, a bound such as `cp $0B` in the reader).
2. **Data names: kind from evidence, consumer from the code, screen from the first read.**
   * Drop the auto labels that sit on the inline arguments of a call: the bytes belong to the call.
   * Cut a block where its kind changes.
   * Name each block by its kind (display tracker, loader tables, constant copies, readers) and by the routine that names its address. Failing that, name it by the screen it is first read on: a core replay records the (mode, state) of the first read of every ROM byte (`tools/kitty_read_screens.py`).
   * A block with fewer than 3 changes of value is not matched against the reference ROM (blank tiles match anything).
   * Make a table of the reference ROM's counterpart of every name (`tools/kitty_jp_counterparts.py`) to validate both ROMs at once.
3. **The screen tree:** a breadth-first search over single key taps in the core, each (mode, state) replayed once in BGB, which must end on the same pair; B arrows from a second replay of each path plus B (`tools/kitty_bgb_explore.py`, `tools/screen_cancel.py`, `tools/make_screen_trees.py`). Mark forced screens apart.
4. **BGB is deterministic: compute, then replay.** For a puzzle or any state-dependent input, replay the path once, read the state (board, cursor, page) from the state file, compute the keys offline and replay the same path plus the computed keys (`tools/kitty_puzzle.py`); a sweep that must reach every item of a menu drives the cursor from the game's WRAM (element, row, page) as a player reads the screen, with key presses only (`tools/kitty_stamp_sweep.py`).
5. **Cross-check the never-run code with the reference ROM** before forcing anything: place each never-run piece by its offset in the reference routine with the same code (exact or near copy), read the reference's fate of those bytes, and first try the route the reference ROM used (`tools/kitty_jp_crosscheck.py`); what is left has no twin, or a twin whose route does not exist in this build.
6. **Development leftovers, in this order.**
   1. *Chained load records.* Follow them first and place each payload at the address its header gives. A periodic payload (white rows, `0xFF 0x00`) matches anywhere; only the header places it.
   2. *Copies of identified bytes.* Search with a seed that votes for one shift. Accept a shift only when a piece of 16+ bytes does not match as well 1 to 64 bytes away and equals its source better than itself shifted: periodic bytes prove no shift. Cut a copy where the source's labels change.
   3. *PC memory.* One sign marks the whole leftover run: a string of the PC, a DOS 8.3 file name, an x86 prologue `55 8B EC`, a 512-byte block whose linear 16-bit decode finds 8+ near calls and 4+ returns or whose 32-bit decode finds 8+ `E8` rel32 calls, an in-memory symbol record. The mark then spreads by a shared 16-byte piece of 5+ distinct values until nothing changes. Measure each sign on the retail ROMs first (none of their 512-byte blocks passed).
   4. *Structured arrays.* Find the row width from the most common distance between two changes of value. Check whether the grid runs straight through the bank boundaries (a bank of 43 x 381 + 1 bytes shifts the grid by one byte a bank), and look for fields of fixed width that stretch a stream. Then rule out pictures, image headers, time-indexed logs, signal captures and run-length data with a short test each, and type what stays unknown as an array of its own kind instead of leaving it uncertain.
7. **Order the older builds from their own bytes:** title maps found next to each build's code give the versions; routines found in every build in the same order whose size changes give a sequence; in-memory symbol records of a build whose code is gone give its addresses. Say which order is inferred.
8. **Bytes written over the leftovers date them:** a test program's bank self-test (every bank starts and ends with its own number) writes deliberate bytes over whatever the banks held, so a leftover line cut by them was there first; type those bytes with the self-test as their reason.
