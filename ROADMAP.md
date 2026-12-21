# Roadmap: what is left, every ROM

**Where it stands.** Every ROM is at L5 done; L6 is partial everywhere: it is declared done when every open item of this file is closed (the commenting pass outside the sensor code, item 16, and the checks of items 25-28; item 29 is a hardware study outside the levels); the names still tagged I were reviewed group by group and keep I where the proof is an absence of evidence (keys `names_g*` of each build's `disasm/owner_answers_<tag>.csv`); the decoded texts were checked against each ROM's own character table (docs §16.27, `tools/text_check.py`). Every open point of the documents is settled (`roms/jp_rev_a/disasm/owner_answers_jp.csv`), the real-hardware captures were checked against the findings (docs §14.10, §17.11, §18.16), and what the ROMs cannot tell is listed at the end. The levels and the status words are those of `HOWTO_NEW_ROM.md` section 0: `done` only when the level's test holds in full for that ROM, `partial` with what is left, `not started`. The **Status** column of each table must equal the Levels table of the ROM's README; `tools/check_repo_consistency.py` compares them, and the summary at the top of `README.md` too.


## Pocket Camera (Japan) (Rev A): the reference

| Level | Status | Left to do |
|---|---|---|
| L0 | done | - |
| L1 | done | - |
| L2 | done | - |
| L3 | done | - |
| L4 | done | - |
| L5 | done | - |
| L6 | partial | the open items of this file (16, 25-28) |

## Game Boy Camera (USA, Europe)

| Level | Status | Left to do |
|---|---|---|
| L0 | done | - |
| L1 | done | - |
| L2 | done | - |
| L3 | done | - |
| L4 | done | - |
| L5 | done | - |
| L6 | partial | the open items of this file (16, 25-28) |

## Game Boy Camera Gold (USA)

| Level | Status | Left to do |
|---|---|---|
| L0 | done | - |
| L1 | done | - |
| L2 | done | - |
| L3 | done | - |
| L4 | done | - |
| L5 | done | - |
| L6 | partial | the open items of this file (16, 25-28) |

## Pocket Camera (Hello Kitty)

| Level | Status | Left to do |
|---|---|---|
| L0 | done | - |
| L1 | done | - |
| L2 | done | - |
| L3 | done | - |
| L4 | done | - |
| L5 | done | - |
| L6 | partial | the open items of this file (16, 25-28) |

## Pocket Camera Prototype (Japan) ("DEBAGAME")

| Level | Status | Left to do |
|---|---|---|
| L0 | done | - |
| L1 | done | - |
| L2 | done | - |
| L3 | done | - |
| L4 | done | - |
| L5 | done | - |
| L6 | partial | the open items of this file (16, 25-28) |

## Open work

**16. Commenting pass, to the level of the developers' own source** (open).

* *Target:* the level of the developers' source that the prototype carries (bank `0x26`, measured only). That is a block comment before every routine and before every logical step inside it (about one block per 13 instructions), a trailing comment where a line is not obvious, and a header on every map, tile set, table, sound and text (what it is, its format, who loads it, where it shows).
* *Method:* the comments are a layer per build, `roms/<folder>/disasm/comments_<tag>.csv` (label or address, place = header / step / trailing, text, tag). `tools/make_source.py` merges them into the generated source through `tools/source_comments.py`. Every row must land on an instruction of its routine, every backquoted name must exist, and the rebuild stays byte-identical. Cross-references (callers, callees, RAM read and written; for data its format, size, loaders, the tables that list it and the screens that show it) are generated at each regeneration. `tools/comments_port.py` carries the Japanese rows to the international and Gold trees through the instruction map, and to Hello Kitty where its routine is an exact or near copy (`disasm/jp_counterparts_kitty.csv`). Each build's own code has its rows in `comments_<tag>_own.csv` (the prototype: `comments_proto.csv`).
* *Done:* a header on every code routine of the five trees and on every data block that a generated description did not already explain; step comments on every routine of 40 instructions or more, except the unrolled copy bodies. Counts: Japanese <!--f:jp.comments-->4,124 rows (<!--f:jp.comments.header-->2,509 headers, <!--f:jp.comments.step-->1,481 step blocks, <!--f:jp.comments.trailing-->134 trailing comments); international <!--f:us.comments.header-->2,432 and Gold <!--f:gold.comments.header-->2,431 headers; Hello Kitty <!--f:kitty.comments.header-->1,545 headers and <!--f:kitty.comments.step-->925 step blocks; prototype <!--f:proto.comments.header-->189 headers.
* *Item 24 (done):* the pass was cut in two jobs, the sensor, capture, metering and calibration code (item 24) and the rest (this item). Every routine of the sensor code in the five builds has its step comments, and trailing comments on the lines that are not obvious: the register-set switches, the dither matrix, the calibration record, the offset search and the pixel test, the gain probe, the boot and the live-view captures, the two hidden calibration screens; for the prototype, its register settings by image mode, its offset search and its black test. They are worded as docs §18 and §19. Corrections found while writing are in the docs they concern, and renames in `disasm/renamed_<tag>.csv`.
* *Left:* step comments on the routines under 40 instructions outside the sensor code (optional).

**25. The real-camera counters against the logic-analyser captures** (open).

* *Question:* do the transfer, print and receive counters `DA9A-DA9F` (SRAM `10BF-10C4`) move on a real camera as the code and the two-core run of §14.6 say?
* *Method:* the captures of `link_protocol/real_datalogs/` hold seven real photo exchanges and real print sessions (`report.txt`, docs §14.10, §17.11). Replay the same sequence (the same initiator, photo counts and requests, then the same prints) in two linked BGB instances and in the core, from saves in the same state. Compare, exchange by exchange, the bytes on the wire (hello, info, command, the sender's byte `0xCFFF`) and the counter increments that each step makes.

**26. The forced-only screens reached by keys in BGB** (open).

* *The third Space Fever II boss with a Game Face.* Store a Game Face with the game's own editor (§16.19), then play Space Fever II to the third boss in BGB from a key log (§16.18). The run `sf2_gameface` of §16.21 reached it only by poking `0xD581` and `0xD88F`.
* *The COMPOSE result screen* (`Mode17_State0F_Fusion_Result`, §16.19). Walk SPLIT and FUSION to the end in BGB on a save with free photo slots, so that no album-full test has to be switched off.
* *The international credits gate and race times* (§16.18): play them in BGB on the international ROM.

**27. Wild-frame blanking and Totaka's Song in BGB** (open).

* *Wild frames 01 and 04* (§16.13): run the print blanking test in BGB as for the other frames, and check that the print changes exactly on their strip tiles.
* *Totaka's Song* (§16.20): record song `0x29` from BGB as WAV, measure the pitch of each note, and compare them with a published score of Totaka's Song. The decoded notes are C already; the comparison with the real tune is not.

**28. Prose stays current** (open).

* *Tool:* `tools/prose_lint.py`, checker line `prose`. It scans every tracked Markdown file except `source/` and `CLAUDE.md`. It flags history words ("Not done", "Not checked", "so far", "at the time", "(was N)", "withdrawn", "previous README", "was renamed", "turned out", "I found"), sentences over 80 words and paragraphs over 250 words.
* *Rule:* every hit is fixed, or listed in `docs/prose_allow.csv` with a reason. A real limit is allowed only if it points to an item of this file or to a line of the list below. The checker fails on any other hit.

**29. The calibration vector against temperature** (open; a hardware study, outside the levels).

* *Question:* how do the 12 vector bytes of the factory calibration (docs §19.5, §19.6) move with the temperature of the sensor, and does the boot re-calibration (§19.7) absorb the difference in the live view?
* *Data:* four saves calibrated at −11.5, +7.0, +16.9 and +37.2 °C, in `sensor/calibration_saves/` (its README gives the vectors).
* *Method:* tabulate the vectors and the boot references per band with `tools/jp/calib_vector_bands.py`; compare the temperature effect with the light effect of the three `CE10245109` saves (§18.13); boot each save in the core with its sensor model at several dark-current levels, and say which bytes would change the live view.

## What the ROMs cannot tell (kept as unknowns, not open work)

* The order of the prototype's own build and the build of the bank-`0x11` records (`roms/prototype_debagame/README.md`, The older builds).
* The developers' design intent where the code does not say it (for example the odd starts of the metering loop, §10).
