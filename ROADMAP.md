# Roadmap: what is left, every ROM

**Where it stands (2026-12-05).** Every ROM is at L5 done; L6 is partial everywhere: what is left of it is done with the commenting pass (item 16 below, a pilot first), which also checks the decoded texts and puts the names still tagged `?` or I to the owner. Nothing else is open: the open points of the documents were all settled or closed by the owner from 2026-11-23 to 2026-11-30 (the last verdicts: song `$32`, sfx4 `$05`), the real-hardware captures of 2026-12-04 were checked against the findings on 2026-12-05 (docs §14.10, §17.11, §18.16), and what the ROMs cannot tell is listed at the end. The levels and the status words are those of `HOWTO_NEW_ROM.md` section 0: `done` only when the level's test holds in full for that ROM, `partial` with what is left, `not started`. The **Status** column of each table must equal the Levels table of the ROM's README; `tools/check_repo_consistency.py` compares them, and the summary at the top of `README.md` too. Update the three together.

The history of the work (what was done at each level, when, with which tools) is in the ROM READMEs, `docs/01_toolchain_and_status.md` and the git log.

## Pocket Camera (Japan) (Rev A): the reference

| Level | Status | Left to do |
|---|---|---|
| L0 | done | - |
| L1 | done | - |
| L2 | done | - |
| L3 | done | - |
| L4 | done | - |
| L5 | done | - |
| L6 | partial | the commenting pass (item 16) |

## Game Boy Camera (USA, Europe)

| Level | Status | Left to do |
|---|---|---|
| L0 | done | - |
| L1 | done | - |
| L2 | done | - |
| L3 | done | - |
| L4 | done | - |
| L5 | done | - |
| L6 | partial | the commenting pass (item 16) |

## Game Boy Camera Gold (USA)

| Level | Status | Left to do |
|---|---|---|
| L0 | done | - |
| L1 | done | - |
| L2 | done | - |
| L3 | done | - |
| L4 | done | - |
| L5 | done | - |
| L6 | partial | the commenting pass (item 16) |

## Pocket Camera (Hello Kitty)

| Level | Status | Left to do |
|---|---|---|
| L0 | done | - |
| L1 | done | - |
| L2 | done | - |
| L3 | done | - |
| L4 | done | - |
| L5 | done | - |
| L6 | partial | the commenting pass (item 16) |

## Pocket Camera Prototype (Japan) ("DEBAGAME")

| Level | Status | Left to do |
|---|---|---|
| L0 | done | - |
| L1 | done | - |
| L2 | done | - |
| L3 | done | - |
| L4 | done | - |
| L5 | done | - |
| L6 | partial | the commenting pass (item 16) |

## Open work

**16. Commenting pass, to the level of the developers' own source** (open, pilot done 2026-12-06; owner, 2026-11-23: "at the same level as the prototype raw assembly. Not all lines but every functions, maps, assets, etc."). *The target, measured on the developers' source the prototype carries (bank `$26`, 605 instructions; measured only, its text not copied: TCRF rule):* a framed block comment before every routine and before every logical step inside it, about one block per 13 instructions; a trailing comment on the lines that matter, about 10 % of the instructions; none on local jump labels. *Today (measured 2026-11-23):* the headers are the label notes `tools/make_source.py` writes above each label (tag and note of `sym_names_*.csv`, cut at 300 characters): 81 % of the Japanese named routines (1,848 of 2,280), 97 % in Hello Kitty, 95 % in the prototype, but mostly what the label is and why the name holds, not what the code does; inside the routines, a written comment on under 2 % of the instruction lines (the `; $4E0C` on every line is the address); the explanations are in docs §06-§19. *Folded in (item 13, owner 2026-11-29):* while commenting, each ROM's texts checked as decoded with its character table, and every name still tagged `?` or I shown to the owner group by group for a verdict. Renames decided before the pass, applied in its first regeneration (done 2026-12-06): `Mode14_State07_OptionPalette` / `Mode14_State08_OptionFlipEffect` and their `STATE_14_*` constants swapped to the screen's labels (docs §18, 2026-11-29); song `$32`: `Song32_SpaceFeverBossEnd` and its track labels become `Song32_SpaceFeverMainAfterBoss` (owner, 2026-11-30: the main theme with its own opening, §16.24); sfx4 `$05` keeps `EraseAnim` (owner, 2026-11-30). *The pass:* (a) every named routine: what it does, its inputs and outputs (registers, WRAM / HRAM / SRAM), what it changes, who calls it, the doc section; inside, a block per logical step (the developers' level); trailing comments where a line is not obvious (a register's meaning, a magic number, a table index); (b) every map, tile set, font, OAM list, palette, table, sound pattern and text: what it is, its format (size, tile base, bit depth, record layout), who loads it, where it shows (screen, mode / state); (c) the comments kept in a layer each source generator merges (for example `disasm/comments_<rom>.csv`: label or ROM address, place = header / step / trailing, text, tag), so a regen keeps them, the notes staying as the evidence; (d) written from the docs, the hand notes and the runs only, with their tags (C / I): no new interpretation without its tag; (e) checks: the rebuild stays byte-identical; every label quoted in a comment exists; figures (routines / data blocks with a header, comment blocks per instruction) tagged and checked like the others. *Order:* the Japanese master first, routine group by routine group (camera and sensor, calibration, auto-exposure, dithering, printer, link, menus and modes, effects, games, sound, SRAM / album); the international and Gold trees take the comments of their matched routines and data (their ported tables); Hello Kitty takes them through `disasm/jp_counterparts_kitty.csv` (same / near copies), then its own code; the prototype last. *Effort (estimate, 2026-11-23; sessions like the working sessions of this project):* tooling (the comment layer, its merge into each source generator, the label check, the figures) 1; the Japanese code (2,280 named routines, about 54,000 instructions, about 4,000 step blocks at the developers' rate; about 1,500-3,000 instructions commented a session at that quality) 20-35; the Japanese data (about 3,000 maps, tile sets, tables, sounds, texts: first drafts generated from the existing tables of kind, size, loader and first screen, then reviewed) 3-5; the international and Gold trees (the Japanese comments inherited, their own only for the about 1,700 bytes of new or changed code) 1-2 each; Hello Kitty (1,434 routines, about 31,000 instructions, about 300 taking the Japanese comments through `disasm/jp_counterparts_kitty.csv`) 12-20 for the code, 2-3 for the data; the prototype (160 routines, about 7,200 instructions; its data mostly leftovers already described) 3-5; **total about 45-75 sessions**. *Cheaper or safer:* a lighter level first, a full header on every routine and every data block (purpose, inputs and outputs, callers, format, screen) without the step blocks, about a third of the effort (about 15-25 sessions for all the ROMs), the step blocks later group by group; and a **pilot first** (recommended): one group of the Japanese master, camera and sensor (the best documented), to measure the real rate and correct this estimate before choosing the full or the lighter level. *Pilot (2026-12-06, owner's go):* the layer is `roms/<folder>/disasm/comments_<tag>.csv`, merged by `tools/make_source.py` through `tools/source_comments.py` (a framed header above each label and its note, step blocks, trailing comments after the address; every row must land on an instruction of its routine and every backquoted name must exist, or the generator stops; the rebuild stays byte-identical). The camera and sensor group of the Japanese master is done: bank `$0A` from `Cam_MainDispatch` to `Cam_LiveInit`, the boot and calibration screens and the far stubs, about 2,200 instructions in 52 routines, <!--f:jp.comments-->2774 rows (<!--f:jp.comments.header-->2472 headers, <!--f:jp.comments.step-->213 step blocks, <!--f:jp.comments.trailing-->89 trailing comments), written from docs §6, §7, §8, §10 and §18 and the code. *Measured rate:* one step block per about 25 instructions and trailing comments on 2.5 % of them, half the developers' density: the group is mostly repetitive (the dither stores, twelve measurement points written out), where more blocks would repeat each other; about one session for the group, inside the 1,500-3,000 instructions a session of the estimate. *Found on the way:* the operand `$4000` at `0A:4201` was written as the label `Cam_MainDispatch` (a number: fixed through `rom_operands_manual_jp.csv`); the band switches 0↔1 and 3↔4 do not rebuild the dither matrix, the switches whose matrix would not change (§10's pseudocode said every switch did; corrected); three names renamed by the owner (2026-12-06): `Unused_Cam_FactoryMeasure2_Tail` → `Unused_Cam_PixelTest_Bit3Count` (the never-run bit-3 count of `Cam_PixelTestHelper`), `Cam_CalibSanityCheck_NibbleToTile_hi` / `_lo` → `…_NibbleToTileLcdOff` / `…_NibbleToTileSafe` (the suffixes told the writers apart, not the nibbles), `Gfx_24_57E0_Unused_Link_LoadTiles` → `Gfx_24_57E0_Cam_CalibScreenTiles` (the tile set both hidden calibration screens load). *Level (owner, 2026-12-06): the lighter level now*, a header on every routine and data block, the step blocks later. Two parts: (1) **generated cross-references on every global label of the five trees** (`tools/source_comments.py`, `xref`, at each regeneration, so they never go stale): for code, who calls it or jumps to it, what it calls, the RAM it reads, writes or takes the address of; for data, its format and size, who copies it (`farcopy`, with the destination and length), who takes its address, the tables that list it (C, from the source); (2) **a hand-written header** (purpose, inputs and outputs, doc section) group by group in `comments_<tag>.csv`. Done (2026-12-06): **a header on every code routine of the Japanese tree** (<!--f:jp.comments.header-->2472 headers). How they were written: the camera and sensor group and the 96 effect slots from the docs and the code; the printer, link, modes, menus, shooting, main menu and core routines one by one from their notes, the cross-references and the docs; the sound-effect handlers from the sound-id table (the owner's descriptions); the games and editors (Space Fever II, BALL, RUN!, D.J., the animation and hot-spot editors, the keyboard, SRAM, pickers) from each label's note with the group's context in front, and by hand where the note was empty. The data blocks have the generated part (format, size, loaders, tables) under their label notes; their hand headers come with the draft step. Carried to the other builds by `tools/comments_port.py` (the checker regenerates and compares): the international and Gold trees take every Japanese row whose address their instruction map carries (<!--f:us.comments.header-->2432 and <!--f:gold.comments.header-->2431 headers), Hello Kitty the headers of its routines that are exact copies of a Japanese one (<!--f:kitty.comments.header-->1538; `jp_counterparts_kitty.csv`, relation `same`). Data blocks (2026-12-06): the generated part now also says where each block shows (`Shown on:` the mode states among its loaders or their callers, named from `screen_names_<tag>.csv`; 1,802 of the 2,915 Japanese blocks), with the label note under it saying what the block is. Own code (2026-12-06), from each label's note with the build named in front, in `comments_<tag>_own.csv` (appended by `comments_port.py`) or, for the prototype, `comments_proto.csv`: Hello Kitty's own routines (all its code routines now have a header: <!--f:kitty.comments.header-->1538), the international and Gold ROMs' code that the instruction map does not carry (<!--f:us.comments.header-->2432 and <!--f:gold.comments.header-->2431 headers in all), the prototype's 188 routines (<!--f:proto.comments.header-->188). The lighter level is done for the code of the five ROMs; left: hand headers for the data blocks no screen reaches, and the step blocks group by group (the full level). *Full level, group by group (owner, 2026-12-06: "I agree, go !"; order: bank 0 core, printer and link, SRAM / album, menus and modes, games, sound; each group's headers reviewed on the way):* the bank 0 core is done (2026-12-06): the restart and interrupt code, the VRAM, OAM and memory services, the VRAM queue and its stream format, the STAT split handlers, the joypad and its sticky copies, the random generator, the fades and wipes, the multiply, BCD, sine, the Super Game Boy sender and probe, the software blitter of PAINT and STAMP, the sprite-list adders, the cold start, the soft reset and the main loop (<!--f:jp.comments.step-->213 step blocks and <!--f:jp.comments.trailing-->89 trailing comments in the Japanese layer, the camera group's included). Headers corrected on the way (C, the code): the tile-offset sprite adders add the caller's D, not B (the old notes said B; fixed in the name tables of the four builds); `Sgb_Probe_Found` only sends MLT_REQ back to one player; `Rng_Refill`'s header now gives its flaw (§16.24). Hello Kitty now also takes the step and trailing rows of its `same` routines whose instructions are the same (basis code exact, or code masked without the rows quoting a 16-bit address): <!--f:kitty.comments.step-->41 step blocks. Printer and link (2026-12-06): the printer packet engine of bank 0 (packet types, states, the status handling, docs §17.10), the print job mode `$1D` (band rendering from the layout scripts, margins by page, the error messages), the link interrupt code and mode `$0E` (docs §14). Found on the way (C, the code): `Mode1D_Abort` tests the device byte `$81` but both of its branches give message 1, so the test has no effect; `Link_ShowScreenA` is the sender's end screen and `Link_ShowScreenB` the receiver's (both were described as showing the received picture); `Unused_Link_SumSlotBuffer` computes an 8-bit sum and an 8-bit XOR, not a 16-bit sum (the note fixed in the four builds).

## What the ROMs cannot tell (kept as unknowns, not open work)

* What the unused maps `25:75E0` and `26:7080` show, and the icon tiles of the earlier shooting option panels `25:4B00` / `26:4500` (docs §16.25.5).
* The order of the prototype's own build and the build of the bank-`$11` records (`roms/prototype_debagame/README.md`, the build history).
* The developers' design intent where the code does not say it (for example the odd starts of the metering loop, §10).
