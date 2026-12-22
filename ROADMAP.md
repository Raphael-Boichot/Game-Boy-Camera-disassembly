# Roadmap: what is left, every ROM

**Where it stands.** Every ROM is at L6 done, and no item of this file is open. The names still tagged I were reviewed group by group and keep I where the proof is an absence of evidence (keys `names_g*` of each build's `disasm/owner_answers_<tag>.csv`); the decoded texts were checked against each ROM's own character table (docs §16.27, `tools/text_check.py`). The open questions of the documents are answered (`roms/jp_rev_a/disasm/owner_answers_jp.csv`) or listed at the end, the real-hardware captures were checked against the findings (docs §14.10, §17.11, §18.16), and what the ROMs cannot tell is listed at the end. The levels and the status words are those of `HOWTO_NEW_ROM.md` section 0: `done` only when the level's test holds in full for that ROM, `partial` with what is left, `not started`. The **Status** column of each table must equal the Levels table of the ROM's README; `tools/check_repo_consistency.py` compares them, and the summary at the top of `README.md` too.


## Pocket Camera (Japan) (Rev A): the reference

| Level | Status | Left to do |
|---|---|---|
| L0 | done | - |
| L1 | done | - |
| L2 | done | - |
| L3 | done | - |
| L4 | done | - |
| L5 | done | - |
| L6 | done | - |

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
| L6 | done | - |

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

None. A new item takes the number 30: numbers are never used twice.

## Outside the levels

* Hello Kitty: the music data is not compared with the Japanese songs; the sounds and songs that no screen plays, the never-read object scripts and the never-read sprite layouts are not sorted (`roms/hello_kitty/README.md`, "Not sorted").
* Japanese ROM: small RAM points, such as the largest size used of three buffers (docs §2.12, "Unknown").
* Japanese ROM: 161 code pieces run by the core with a printer were not seen in the three BGB printer jobs (docs §17.7).

## What the ROMs cannot tell (kept as unknowns, not open work)

* The order of the prototype's own build and the build of the bank-`0x11` records (`roms/prototype_debagame/README.md`, The older builds).
* The developers' design intent where the code does not say it (for example the odd starts of the metering loop, §10; the two squares of 12 pixels, §19.3).
* What the two arrays of the prototype held (`roms/prototype_debagame/README.md`, Unknown).
* What wrote the shifted calibration record of one real camera (docs §3.8).
* Why the Hello Kitty record book showed no flower with exactly 100 photos taken.
