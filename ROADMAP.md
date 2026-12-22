# Roadmap: what is left, every ROM

**Where it stands.** The five ROMs are at L5 done. The international, Gold and prototype ROMs are at L6 done; the Japanese and Hello Kitty ROMs are at L6 partial, until the six items of "Open work" are closed. The names still tagged I were reviewed group by group and keep I where the proof is an absence of evidence (keys `names_g*` of each build's `disasm/owner_answers_<tag>.csv`); the decoded texts were checked against each ROM's own character table (docs §16.27, `tools/text_check.py`). The open questions of the documents are answered (`roms/jp_rev_a/disasm/owner_answers_jp.csv`) or listed at the end, the real-hardware captures were checked against the findings (docs §14.10, §17.11, §18.16), and what the ROMs cannot tell is listed at the end. The levels and the status words are those of `HOWTO_NEW_ROM.md` section 0: `done` only when the level's test holds in full for that ROM, `partial` with what is left, `not started`. The **Status** column of each table must equal the Levels table of the ROM's README; `tools/check_repo_consistency.py` compares them, and the summary at the top of `README.md` too.


## Pocket Camera (Japan) (Rev A): the reference

| Level | Status | Left to do |
|---|---|---|
| L0 | done | - |
| L1 | done | - |
| L2 | done | - |
| L3 | done | - |
| L4 | done | - |
| L5 | done | - |
| L6 | partial | items 34 and 35 |

## Game Boy Camera (USA, Europe)

| Level | Status | Left to do |
|---|---|---|
| L0 | done | - |
| L1 | done | - |
| L2 | done | - |
| L3 | done | - |
| L4 | done | - |
| L5 | done | - |
| L6 | done | - |

## Game Boy Camera Gold (USA)

| Level | Status | Left to do |
|---|---|---|
| L0 | done | - |
| L1 | done | - |
| L2 | done | - |
| L3 | done | - |
| L4 | done | - |
| L5 | done | - |
| L6 | done | - |

## Pocket Camera (Hello Kitty)

| Level | Status | Left to do |
|---|---|---|
| L0 | done | - |
| L1 | done | - |
| L2 | done | - |
| L3 | done | - |
| L4 | done | - |
| L5 | done | - |
| L6 | partial | items 30 to 33 |

## Pocket Camera Prototype (Japan) ("DEBAGAME")

| Level | Status | Left to do |
|---|---|---|
| L0 | done | - |
| L1 | done | - |
| L2 | done | - |
| L3 | done | - |
| L4 | done | - |
| L5 | done | - |
| L6 | done | - |

## Open work

Six items are open: four for Hello Kitty, two for the Japanese ROM. The next new item takes the number 36: numbers are never used twice.

**Hello Kitty** (`roms/hello_kitty/README.md`, "Open points")

* **30. The music data.** Compare the songs of bank `0x0F` with the Japanese songs of bank `0x1F`: which are the same, which are edited, which are new. *Closed when* every song has one of the three verdicts, from a byte comparison of the decoded tracks.
* **31. The sounds and songs that no screen plays.** Their ids are only in data: the sound commands of the object scripts and the key-prompt tables `06:5DFA-06:5F7F`. *Closed when* every id of the driver has a role with its evidence, or is listed as requested by nothing.
* **32. The never-read object scripts and sprite layouts** (banks `0x02` and `0x03`). 154 layouts (8,364 bytes) are never read in the runs, and 94 of them are named only by object scripts that no run started. *Closed when* every script and every layout is tied to the screen that uses it, or proven to have no caller.
* **33. The record book with exactly 100 photos taken.** BGB showed no flower 600 frames after opening. *Closed when* the slot script `01:56C7` is followed for that count and BGB confirms the explanation.

**Japanese ROM**

* **34. The RAM points of docs §2.12, "Unknown".** Eleven small points, such as the largest size used of three buffers or the border numbers that the print screens accept. *Closed when* each point is settled by the code or by BGB watchpoints, or moved to the list below with the reason.
* **35. The printer code not seen in BGB.** 161 code pieces (923 instructions) run in the core with a printer, but not in the three BGB printer jobs (docs §17.7). *Closed when* each piece is hit in BGB, by other jobs or by printer errors that the helper returns, or has the reason why it cannot be.

## What the ROMs cannot tell (kept as unknowns, not open work)

* The order of the prototype's own build and the build of the bank-`0x11` records (`roms/prototype_debagame/README.md`, The older builds).
* The developers' design intent where the code does not say it (for example the odd starts of the metering loop, §10; the two squares of 12 pixels, §19.3).
* What the two arrays of the prototype held (`roms/prototype_debagame/README.md`, Unknown).
* What wrote the shifted calibration record of one real camera (docs §3.8).
