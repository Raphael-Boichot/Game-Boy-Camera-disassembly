# Roadmap: what is left, every ROM

**Where it stands.** Every ROM is at L5 done; L6 is partial everywhere, and what is left of it is the commenting pass (item 16), which also checks the decoded texts and puts the names still tagged `?` or I to the owner. Item 17 (relocatable trees) is left for the prototype. Every open point of the documents is settled (owner's verdicts in `roms/jp_rev_a/disasm/owner_answers_jp.csv`), the real-hardware captures were checked against the findings (docs §14.10, §17.11, §18.16), and what the ROMs cannot tell is listed at the end. The levels and the status words are those of `HOWTO_NEW_ROM.md` section 0: `done` only when the level's test holds in full for that ROM, `partial` with what is left, `not started`. The **Status** column of each table must equal the Levels table of the ROM's README; `tools/check_repo_consistency.py` compares them, and the summary at the top of `README.md` too.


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

**16. Commenting pass, to the level of the developers' own source** (open). *Target:* the level of the developers' source that the prototype carries (bank `$26`, measured only): a block comment before every routine and before every logical step inside it, about one block per 13 instructions, a trailing comment where a line is not obvious, and a header on every map, tile set, table, sound and text (what it is, its format, who loads it, where it shows). *Method:* the comments are a layer per build, `roms/<folder>/disasm/comments_<tag>.csv` (label or address, place = header / step / trailing, text, tag), merged into the generated source by `tools/make_source.py` through `tools/source_comments.py`; every row must land on an instruction of its routine and every backquoted name must exist, and the rebuild stays byte-identical. Cross-references (callers, callees, RAM read and written; for data its format, size, loaders, the tables that list it and the screens that show it) are generated at each regeneration. `tools/comments_port.py` carries the Japanese rows to the international and Gold trees through the instruction map and to Hello Kitty where its routine is an exact or near copy (`disasm/jp_counterparts_kitty.csv`); each build's own code has its rows in `comments_<tag>_own.csv` (the prototype: `comments_proto.csv`). *Done:* a header on every code routine of the five trees and on every data block that a generated description did not already explain; step comments on every routine of 40 instructions or more, except the unrolled copy bodies. Japanese: <!--f:jp.comments-->4,015 rows (<!--f:jp.comments.header-->2,509 headers, <!--f:jp.comments.step-->1,411 step blocks, <!--f:jp.comments.trailing-->95 trailing comments); international <!--f:us.comments.header-->2,432 and Gold <!--f:gold.comments.header-->2,431 headers; Hello Kitty <!--f:kitty.comments.header-->1,545 headers and <!--f:kitty.comments.step-->847 step blocks; prototype <!--f:proto.comments.header-->189 headers. Corrections found while writing are in the docs they concern, and renames in `disasm/renamed_<tag>.csv`. *Left:* step comments on the routines under 40 instructions (optional); each ROM's decoded texts checked against its character table; the names still tagged `?` or I put to the owner group by group.

**17. Relocatable source trees** (open). A tree is relocatable when the content of a bank can change size without breaking the game: every address the code or the data holds must be written as a label (or `LOW` / `HIGH` / `BANK` of one), not as a number. The test moves a bank's content by 16 bytes, rebuilds and replays recorded play in the core, comparing the end screens and states. *Japanese, international and Gold trees:* tested with `tools/relocation_test.py` (results `relocation_test_jp.csv`, `relocation_test_us.csv`, `relocation_test_gold.csv`): every bank that has 16 bytes of end padding passes (the Japanese bank `$2A` differs only by the game's own read past its font, docs §1.4); the full banks (about 40 of 64, no padding) cannot be moved by the test and stay untested. *Hello Kitty tree (`tools/kitty_relocation_check.py`, 72 organic paths):* done: the 22 banks that have 16 bytes of end padding pass, each alone and all moved at once (the object scripts of bank `$02`, `tools/kitty_objscript_walk.py`; the slot scripts of bank `$01`, `tools/kitty_slotscript_walk.py`; the inline sources of `Copy_FarInline`, the far records of the lens pieces, the Strawberry Channel, the frame table, the card backgrounds and the message pictures; pointers built byte by byte; the six page-aligned effect tables of bank `$04`; README, L5); the other 42 banks are full and cannot be moved by the test. *Prototype tree:* never tested; its code is bank 0 (not moved by the test) and data, so a test would check the data tables' pointers; it needs recorded key paths first; about one hour. Left: the prototype, if wanted.

**19. The ACE guide** (open). Review `research/Glitch_festival/ACE_SRAM_POC/how_to_ACE.md` (the proof of concept: can the out-of-range hot-spot EFFECT dispatch run bytes stored in the save's SRAM, with its test saves and `build_probe.py`): check its claims against the code and in BGB, and merge what holds into the main text of `research/Glitch_festival/` (the hot-spot jump and effect, `03_hotspot_jump_and_effect.md`) if it is relevant there. Add the threat model to the folder's README in one or two sentences: a local, single-player device with no network, so a crash or a code-execution path matters only to someone who loads a foreign save, in particular in an emulator (owner's go, external audit of 2026-12-17).

**20. A readable sensor guide** (open). Turn the owner's draft `docs/XX_Sensor_management_guide.md` into one clear page about driving the sensor, following the three notes in the draft: written for a programmer with basic GBDK-2020 knowledge (for example one modifying a homebrew camera program) who must be able to reproduce every step the Game Boy Camera takes (registers, calibration, exposure, dithering, the masked lines, the boot and factory checks), and readable by anyone who wants to understand the sensor: plain language, no listing excerpts, the addresses and tables left to the sections they come from. Its material is in §6 (calibration), §7 (dithering), §8 (boot and factory calibration), §9 (masked pixel lines), §10 (auto-exposure), §18 and §19 (registers, sensor guide) and `sensor/`; give the page its number and title and remove what it makes redundant. Include one table of the parameters of the core's sensor model (§19.12), each marked as measured on the owner's cameras, taken from the datasheet, fitted or inferred, with the section that holds its evidence (owner's go, external audit of 2026-12-17).

**21. The Hello Kitty and prototype READMEs** (open). Both are long and mix the findings with how each level was reached. Rewrite each as a short technical summary in the form of the Japanese and international READMEs (what the ROM is, its levels, what it holds, what is unused, what is left), keep every finding and every confirmation by the owner, move the method to `HOWTO_NEW_ROM.md` and the skill when it is general, and remove the rest; about one session each.

## What the ROMs cannot tell (kept as unknowns, not open work)

* What the unused maps `25:75E0` and `26:7080` show, and the icon tiles of the earlier shooting option panels `25:4B00` / `26:4500` (docs §16.25.5).
* The order of the prototype's own build and the build of the bank-`$11` records (`roms/prototype_debagame/README.md`, the build history).
* The developers' design intent where the code does not say it (for example the odd starts of the metering loop, §10).
