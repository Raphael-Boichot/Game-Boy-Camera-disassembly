# Roadmap: what is left, every ROM

**Where it stands.** Every ROM is at L5 done; L6 is partial everywhere, and what is left of it is the commenting pass outside the sensor code (item 16); the names still tagged I were reviewed group by group and keep I where the proof is an absence of evidence (keys `names_g*` of each build's `disasm/owner_answers_<tag>.csv`); the decoded texts were checked against each ROM's own character table (docs §16.27, `tools/text_check.py`). Every open point of the documents is settled (`roms/jp_rev_a/disasm/owner_answers_jp.csv`), the real-hardware captures were checked against the findings (docs §14.10, §17.11, §18.16), and what the ROMs cannot tell is listed at the end. The levels and the status words are those of `HOWTO_NEW_ROM.md` section 0: `done` only when the level's test holds in full for that ROM, `partial` with what is left, `not started`. The **Status** column of each table must equal the Levels table of the ROM's README; `tools/check_repo_consistency.py` compares them, and the summary at the top of `README.md` too.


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

**16. Commenting pass, to the level of the developers' own source** (open). *Target:* the level of the developers' source that the prototype carries (bank `0x26`, measured only): a block comment before every routine and before every logical step inside it, about one block per 13 instructions, a trailing comment where a line is not obvious, and a header on every map, tile set, table, sound and text (what it is, its format, who loads it, where it shows). *Method:* the comments are a layer per build, `roms/<folder>/disasm/comments_<tag>.csv` (label or address, place = header / step / trailing, text, tag), merged into the generated source by `tools/make_source.py` through `tools/source_comments.py`; every row must land on an instruction of its routine and every backquoted name must exist, and the rebuild stays byte-identical. Cross-references (callers, callees, RAM read and written; for data its format, size, loaders, the tables that list it and the screens that show it) are generated at each regeneration. `tools/comments_port.py` carries the Japanese rows to the international and Gold trees through the instruction map and to Hello Kitty where its routine is an exact or near copy (`disasm/jp_counterparts_kitty.csv`); each build's own code has its rows in `comments_<tag>_own.csv` (the prototype: `comments_proto.csv`). *Done:* a header on every code routine of the five trees and on every data block that a generated description did not already explain; step comments on every routine of 40 instructions or more, except the unrolled copy bodies. Japanese: <!--f:jp.comments-->4,124 rows (<!--f:jp.comments.header-->2,509 headers, <!--f:jp.comments.step-->1,481 step blocks, <!--f:jp.comments.trailing-->134 trailing comments); international <!--f:us.comments.header-->2,432 and Gold <!--f:gold.comments.header-->2,431 headers; Hello Kitty <!--f:kitty.comments.header-->1,545 headers and <!--f:kitty.comments.step-->925 step blocks; prototype <!--f:proto.comments.header-->189 headers. The pass is cut in two jobs: the sensor, capture, metering and calibration code (item 24) and the rest (this item). Item 24 is done: every routine of that code in the five builds has its step comments and trailing comments on the lines that are not obvious (the register-set switches, the dither matrix, the calibration record, the offset search and the pixel test, the gain probe, the boot and the live-view captures, the two hidden calibration screens; the prototype's register settings by image mode, its offset search and its black test), worded as docs §18 and §19. Corrections found while writing are in the docs they concern, and renames in `disasm/renamed_<tag>.csv`. *Left:* step comments on the routines under 40 instructions outside the sensor code (optional).

## What the ROMs cannot tell (kept as unknowns, not open work)

* What the unused maps `25:75E0` and `26:7080` show, and the icon tiles of the earlier shooting option panels `25:4B00` / `26:4500` (docs §16.25.5).
* The order of the prototype's own build and the build of the bank-`0x11` records (`roms/prototype_debagame/README.md`, The older builds).
* The developers' design intent where the code does not say it (for example the odd starts of the metering loop, §10).
