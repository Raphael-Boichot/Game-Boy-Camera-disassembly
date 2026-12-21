# 02 — Photo state vector with duplicates and junk (`$11B2`, echo `$11D7`)

Work in progress (2026-11-29). Evidence tags as in `CONTRIBUTING.md`: **C** = code-traced or run in BGB (the sentence says which),
**I** = inferred, **?** = unknown. Not the calibration record (`FF0-FFF` of slots 3 and 16): only the photo vector is touched here.

## The block

30 bytes, byte *i* = slot *i+1*: the photo number − 1 (`$00-$1D`), or `$FF` = free; then `Magic` and a checksum (length `$23`); echo
right after (`docs/03_sram_map.md` §3.2). `tools/glitch_save.py IN OUT vector HEX30` writes both copies and re-signs them; the boot
accepts them (C, BGB: every run below starts with the written vector, both copies still valid at the end).

## How the ROM reads it (C, code, Japanese Rev A)

* **Boot renumbering**, `Photo_RenumberVector` (`02:4466`): copies the 30 bytes to `wPhotoVectorRam` (`$D563`); then, for e = 0 … 29, the
  **first** entry equal to e becomes d (d = 0, 1, 2 …). Duplicates after the first, and every value `$1E-$FE`, keep their raw byte.
* **Photo count** (`wPhotoCount`) = the number of entries other than `$FF`: junk counts as photos.
* **Photo k → slot**, `Photo_FindSlot_Far` (`02:444D`): the first entry equal to k. None → carry set and **A = 0**. The album screens
  ignore the carry and draw **slot 1** for it.

`tools/run_vector.py` replays the first two in Python for every case (`results.json`: `renumbered`, `count`), and the prediction matches
every screenshot below.

## What VIEW shows (C, BGB; synthetic 30-photo save, slot number stamped in every photo and thumbnail by `tools/numbered_save.py`)

76 runs (baseline + 17 cases × album grid page 1, page 2, many Rights, photo 1 opened): **no crash, no hang**; grids end in `0A:01`,
the opened photo in `0A:03`, CPU in the V-Blank wait (`PC = $0040`).

| Vector | What the album shows |
|---|---|
| `00 01 … 1D` reversed (legal) | photo 1 = slot 30 … photo 30 = slot 1 (`baseline_identity_vs_reversed.png`) |
| all `$00`, all `$40`, all `$FE` | **30 ghost photos**: the album is "full" and every photo is slot 1's picture (photo 1 opened = S01) |
| all `$05` | photo 1 = slot 1 (renumbered), photo 6 = slot 2 (the leftover raw `05`), the other 28 = ghosts of slot 1 |
| `00 … 0E` twice; `00 … 0E` + 15 × `$80` | 15 real photos, then 15 ghosts of slot 1 |
| `00 … 1C` + `$1E` | 29 real photos + 1 ghost |
| one entry (`$00` in slot 30, or `$1D` in slot 1) | one photo, the right slot (`$1D` is renumbered to 0) |
| random bytes (4 seeds) | the few values 0-29 that appear give a scrambled order (`rand_byte_1`: photos 1-6 = slots 15, 24, 22, 23, 12, 21), a raw leftover can land later (slot 28 as photo 15), everything else = ghosts |
| random 0-29 + `$FF` (4 seeds) | the real photos in scrambled order, then ghosts up to the count |

Sheets: `view_cases_hand_made.png`, `view_cases_random.png` (the "many Rights" column wraps into album B: stock pictures, not more A pages).

## Acting on it (C, BGB, SRAM read back from the end-of-run savestate)

| Action | Result |
|---|---|
| **delete a ghost** (all-`$40` photos 1 and 2, all-`$00` photo 2) | **nothing is written**: the vector is unchanged. The delete needs the lookup to succeed |
| **delete a real photo** | `$FF` in its entry, and the vector is written back **from the renumbered RAM copy**: the junk gets partly cleaned (`rand_byte_1`: `0E 01 0F 0B 0D 04` → `04 FF 05 02 03 01`) |
| delete photo 1 of `00 … 0E` twice, then reboot | the hidden duplicate in **slot 16 comes back as photo 1** (resurrection); with all `$00`, slot 2 takes over |
| shutter with a junk vector (no `$FF` left) | "フィルムに空きが必要です" (the film needs free space), のこり 00: the same as a real full album |
| 29 × `$40` + one `$FF` (slot 13), shoot and save | the shot goes to slot 13 with number **`$1D`** (photo 30 = count − 1); after a reboot it is renumbered to **photo 1**, followed by 29 ghosts of slot 1 |

Sheets: `actions_delete_shoot.png`, `after_reboot.png`. Every block stays valid in every run (`tags_bad` empty, vector OK).

## Outside this study

* Edit, copy, print, link transfer and the hotspot "jump to photo" on a ghost.
* The international and Gold ROMs (same code at the same addresses in `02`, I).
* A vector whose echo differs from the primary (both valid): which copy wins.
