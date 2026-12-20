# Roadmap: what is left, every ROM

**Where it stands.** Every ROM is at L5 done; L6 is partial everywhere, and what is left of it is the commenting pass (item 16) and the names still tagged `?` or I, to be put to the owner (item 23); the decoded texts were checked against each ROM's own character table (docs §16.27, `tools/text_check.py`). Every open point of the documents is settled (owner's verdicts in `roms/jp_rev_a/disasm/owner_answers_jp.csv`), the real-hardware captures were checked against the findings (docs §14.10, §17.11, §18.16), and what the ROMs cannot tell is listed at the end. The levels and the status words are those of `HOWTO_NEW_ROM.md` section 0: `done` only when the level's test holds in full for that ROM, `partial` with what is left, `not started`. The **Status** column of each table must equal the Levels table of the ROM's README; `tools/check_repo_consistency.py` compares them, and the summary at the top of `README.md` too.


## Pocket Camera (Japan) (Rev A): the reference

| Level | Status | Left to do |
|---|---|---|
| L0 | done | - |
| L1 | done | - |
| L2 | done | - |
| L3 | done | - |
| L4 | done | - |
| L5 | done | - |
| L6 | partial | the commenting pass, the names review (items 16, 23) |

## Game Boy Camera (USA, Europe)

| Level | Status | Left to do |
|---|---|---|
| L0 | done | - |
| L1 | done | - |
| L2 | done | - |
| L3 | done | - |
| L4 | done | - |
| L5 | done | - |
| L6 | partial | the commenting pass, the names review (items 16, 23) |

## Game Boy Camera Gold (USA)

| Level | Status | Left to do |
|---|---|---|
| L0 | done | - |
| L1 | done | - |
| L2 | done | - |
| L3 | done | - |
| L4 | done | - |
| L5 | done | - |
| L6 | partial | the commenting pass, the names review (items 16, 23) |

## Pocket Camera (Hello Kitty)

| Level | Status | Left to do |
|---|---|---|
| L0 | done | - |
| L1 | done | - |
| L2 | done | - |
| L3 | done | - |
| L4 | done | - |
| L5 | done | - |
| L6 | partial | the commenting pass, the names review (items 16, 23) |

## Pocket Camera Prototype (Japan) ("DEBAGAME")

| Level | Status | Left to do |
|---|---|---|
| L0 | done | - |
| L1 | done | - |
| L2 | done | - |
| L3 | done | - |
| L4 | done | - |
| L5 | done | - |
| L6 | partial | the commenting pass, the names review (items 16, 23) |

## Open work

**16. Commenting pass, to the level of the developers' own source** (open). *Target:* the level of the developers' source that the prototype carries (bank `0x26`, measured only): a block comment before every routine and before every logical step inside it, about one block per 13 instructions, a trailing comment where a line is not obvious, and a header on every map, tile set, table, sound and text (what it is, its format, who loads it, where it shows). *Method:* the comments are a layer per build, `roms/<folder>/disasm/comments_<tag>.csv` (label or address, place = header / step / trailing, text, tag), merged into the generated source by `tools/make_source.py` through `tools/source_comments.py`; every row must land on an instruction of its routine and every backquoted name must exist, and the rebuild stays byte-identical. Cross-references (callers, callees, RAM read and written; for data its format, size, loaders, the tables that list it and the screens that show it) are generated at each regeneration. `tools/comments_port.py` carries the Japanese rows to the international and Gold trees through the instruction map and to Hello Kitty where its routine is an exact or near copy (`disasm/jp_counterparts_kitty.csv`); each build's own code has its rows in `comments_<tag>_own.csv` (the prototype: `comments_proto.csv`). *Done:* a header on every code routine of the five trees and on every data block that a generated description did not already explain; step comments on every routine of 40 instructions or more, except the unrolled copy bodies. Japanese: <!--f:jp.comments-->4,015 rows (<!--f:jp.comments.header-->2,509 headers, <!--f:jp.comments.step-->1,411 step blocks, <!--f:jp.comments.trailing-->95 trailing comments); international <!--f:us.comments.header-->2,432 and Gold <!--f:gold.comments.header-->2,431 headers; Hello Kitty <!--f:kitty.comments.header-->1,545 headers and <!--f:kitty.comments.step-->847 step blocks; prototype <!--f:proto.comments.header-->189 headers. Corrections found while writing are in the docs they concern, and renames in `disasm/renamed_<tag>.csv`. *Left:* step comments on the routines under 40 instructions (optional).

**23. The names still tagged `?` or I put to the owner, group by group** (open). The labels, RAM names and constants of the five builds whose tag is still `?` or I (the doubts lists `disasm/sym_unconclusive_<tag>.md` and the I rows of the name tables), sorted into groups that one answer can settle (for Hello Kitty, the data names whose only context is their reading engine), each group put to the owner with its evidence; the verdicts recorded in `roms/jp_rev_a/disasm/owner_answers_jp.csv` (a file of the same form in the other builds' `disasm/`) and the tags changed accordingly. *Done:* every I label of the five builds was checked again against the organic coverage of the recipe runs and a pointer scan (each one is in `disasm/sym_settled_unused_<tag>.csv` with its proof); only Hello Kitty had names the runs contradict, now C: the photo-train page maps `16:7000` / `7400` / `7800` / `7C00` and the tiles `2F:61E0` of frame record 0x28, both read in the linked exchange (`roms/hello_kitty/README.md`). The owner answered on 2026-12-20 (keys `names_g*` of each build's `disasm/owner_answers_<tag>.csv`): the never-run code, unread data, map rows, prototype leftovers and the RAM names keep I (or U); the seven TCRF graphics are C in the three retail builds; three Hello Kitty sound ids (`0x1E`, `0x34`, `0x36`) are C after a BGB replay of normal play. *Left:* the owner's look at the pictures of `0D:7000` and `0C:5800`, and the Hello Kitty ids `0x17` and `0x01`, requested only in the linked exchange (not reached in BGB).

## What the ROMs cannot tell (kept as unknowns, not open work)

* What the unused maps `25:75E0` and `26:7080` show, and the icon tiles of the earlier shooting option panels `25:4B00` / `26:4500` (docs §16.25.5).
* The order of the prototype's own build and the build of the bank-`0x11` records (`roms/prototype_debagame/README.md`, The older builds).
* The developers' design intent where the code does not say it (for example the odd starts of the metering loop, §10).
