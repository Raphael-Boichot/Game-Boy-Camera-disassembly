# 05 — Animation border out of range (settings `$1060`, echo `$1139`)

Work in progress (2026-11-29). Evidence tags as in `CONTRIBUTING.md`. The animation (flip-book) has its own border number in the settings
block, read by the same unchecked loader as the photo border of entry 01.

## The byte and its readers (C, code, Japanese Rev A)

* Settings `$105F` = animation speed, `$1060` = animation border (`docs/03_sram_map.md` §3.2), loaded into `wAnimSpeed` / `wAnimBorder` by
  `02:4EDA` (`ld hl, $b05f`); the settings block (`$1000`, length `$D7`) and its echo (`$10D9`) carry `Magic` + checksum; written here with
  `glitch_save.set_settings_byte` (both copies re-signed, the boot accepts them: C, BGB).
* Players of the border: the animation player (`03:4DA2`) and the animation editor (`03:61B0`) copy `wAnimBorder` to `wBorderNumber` and
  call `Border_LoadMap_LcdOff` (`08:5037`): the same `6·n mod 256` offset into the 19-record `Border_SrcTbl` as in entry 01, no range check.
* The editor draws the number with its own routine, `AnimEd_ShowBorderDigits` (`03:5C87`) → `AnimEd_SplitDecimal` (`03:5F41`:
  `inc a; res 7, a`, then tens by repeated subtraction) → `AnimEd_CopyDigitTile` (`03:5F2B`: 32-byte glyph at `0C:5E60 + 32·digit`, no limit).
  So the shown number is `(n + 1) mod 128`, and a tens digit ≥ 10 fetches a glyph past the ten digits.
* The editor's border picker writes the value back (`Mode12_State22_BorderPickerReturn`, `03:528D`) and marks the settings dirty, so a
  value picked or kept there is saved again (I: picker keys not run).

## BGB (C; numbered synthetic save, animation list = photos 1-4, `tools/run_anim_border.py`)

Values `$11-$7F` and `$80 $92 $C7 $E3 $FE $FF` on two screens: the player (VIEW, SHOW, ANIMATION, A: `V A R A D A A`, ends in `13:04`) and
the editor (STUDIO, EDIT, ANIMATION: `D s D A D A A`, `12:01`). **234 runs, no crash, no hang**: every run ends on its screen, CPU in the
V-Blank wait.

| Value | Player (`sweep_jp_player.png`) | Editor FRAME No. (`sweep_jp_editor.png`, `editor_frame_number_digits.png`) |
|---|---|---|
| `$00-$11` | the 18 borders | 01-18 |
| `$12`, `$92` | the **アルバム B frame** around the animation (`$92`: offset `6·146 mod 256` = record 18) | 19 / 19 |
| `$13-$7F` | garbage frames (ROM / RAM bytes as tiles). Measured on the 16-pixel ring around the picture: nearly empty (< 5 % non-light pixels) for `$13 $15 $1F $25 $28 $29 $2A $2B $32 $34 $3B $41 $45 $50 $65 $66 $6D $6E $72 $7D`; more than 25 % black for `$16 $21 $2C $2E $33 $35 $37 $3C $3F $4E $52 $54 $55 $68 $6F $70 $7A $7C`; stripes by eye for `$42 $7B` | 20-99 for `$13-$62`; from `$63` (100) the tens digit is **a stray glyph** (pieces of icons, "▶ st", "ET / UD"); `$7F` → **00** |
| `$80` | the real Pocket Camera border (offset 0) | **01** (7-bit wrap) |
| `$C7`, `$E3`, `$FE`, `$FF` | garbage frames | 72, a stray glyph + 0, a stray glyph + 7, 00 |

The garbage frames are the same family as entry 01 (same records, `results/border_number/pointers_jp.csv`), but not the same pictures: the
animation screens have other tiles in VRAM around the copied `$600` bytes (I).

## Outside this study

* The editor's border picker keys (Left / Right walk past 18, as in entry 01?), and saving from it.
* The international and Gold ROMs.
