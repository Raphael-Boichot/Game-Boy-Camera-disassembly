# 03 — Hot spot JUMP to a ghost, and the hot-spot EFFECT byte out of range (photo tag `F4F-F53`, `F4A-F4E`)

Work in progress (2026-11-29). Evidence tags as in `CONTRIBUTING.md`: **C** = code-traced or run in BGB (the sentence says which),
**I** = inferred. Setup for every run: the numbered synthetic save (`tools/numbered_save.py`: slot number stamped in each photo), hot spot 0 of
**slot 1 = photo 1** at (8, 7), sound off, both tag copies re-signed (`glitch_save.set_hotspot`); BGB path VIEW, SHOW, HOT-SPOT, photo 1
(`V A R A D D A A`, viewer **PICTRIP** `0C:03`, the pointer starts on (8, 7)), then A. Runner: `tools/run_hotspot.py`.

## The JUMP byte (C, code, Japanese Rev A)

* `F4F+k` holds a **raw slot index**, not a photo number. `Photo_LoadHotspotsTranslated_Far` (`02:4DD7`) translates it on load through
  `Vec_GetPhotoVectorByte` (`00:15ED`): **byte < `$80` → `wPhotoVectorRam[byte]`, no limit at 30**; byte ≥ `$80` → kept raw (`$FF` = off).
* `HotSpot_LoadTargetPhoto` (`03:652B`) passes the photo number to `Photo_LoadImage_Far` (`02:4C80`); a photo number ≥ `$1E` is an
  **Album B** picture, looked up in `AlbumB_SlotTbl` (30 entries of 3 bytes) at `(p − $1E)·3 mod 256`, unchecked.

So a jump reaches a ghost three ways: a slot whose vector entry is junk, a byte `$1E-$7F` (WRAM after the vector), or a raw byte ≥ `$80`.

## Jump results (C, BGB, 24 runs + 10 with extra A presses: no crash, every run ends in `0C:03`)

| Jump byte | Translated target | What happens (`jump_targets.png`) |
|---|---|---|
| `$01` (control), `$1D` | photo 1, photo 29 | transition to S02, S30 |
| `$01`, vector entry of slot 2 = `$FF` | `$FF` = off | nothing happens, S01 stays |
| `$01`, entry = `$25` | Album B photo 8 | **album A jumps into an Album B stock picture** (the night town, しばらくお待ち下さい) |
| `$01`, entry = `$3C` (B index 30, one past the end) or `$40` | past the B table | a **garbage "photo"**: whatever the stray pointer reads, drawn as an image |
| `$1E` | WRAM `$D581` `wGamefacePresent` = 0 | photo 0 = S01 (jumps onto itself) |
| `$1F` | `$D582` `wCoroFlag` = 1 (unlocked save) | S02 |
| `$6B` | `$D5CE` `wMode` = `$0C` | photo 12 = **S13** |
| `$6C` | `$D5CF` `wState` (2 when read, I) | S03 |
| raw `$80`, `$FE` | Album B far outside the table | garbage pictures |

Pressing A again (1 or 3 times) on a garbage target does nothing: its garbage hot-spot block arms nothing under the pointer
(`garbage_targets_press_again.png`).

## The EFFECT byte: the crash (C, code + BGB sweep)

`HotSpot_RunEffect` (`03:6543`) takes the effect byte from the hot-spot block (= SRAM `F4A+k`), computes `(effect + 1)·2` **on 8 bits** and
jumps through `HotSpot_EffectTbl` (`03:655D`, 17 words: `$FF`, `$00-$0F`) with `jp hl`. The picker offers OFF and 0-6, but the byte is
never checked: **effects `$10-$7E` take the two bytes after the table as a code address and jump there**; `$7F-$8F` wrap onto the real
entries; `n` and `n + $80` are the same. `results/hotspot/effect_handlers_jp.csv` decodes the address of every value (for `$10-$7E`:
49 into the middle of ROM0, 25 WRAM, 18 I/O-HRAM, 10 VRAM, 8 ROMX, 1 SRAM).

Sweep `$07-$FF` (jump = slot 2, screenshot 300 frames after A; `effect_sweep_07_86.png`, `effect_sweep_87_FF.png`, `results.json`), the two
halves are identical picture for picture:

| Outcome (end of run, 300 frames after A) | Values (low half; + `$80` gives the same) |
|---|---|
| normal transition to S02 | `$07-$0F` (the unused effects 7-15), `$7F` (wraps to `$FF`, plain swap) |
| viewer alive, no transition (the wild handler returns; S01 stays) | `$1F $22 $27 $2A $2E $32 $34 $3B $3D $42 $45 $4F $50 $55 $59 $5B $5C $5F $63 $69 $6A $70 $72 $75 $76 $78 $7B` |
| viewer alive, **screen garbled** | `$16 $33 $46` |
| **soft reset**: back to the title (mode `$19`, state 3) or the copyright screens (state 0) | `$10 $14 $15 $18 $1A $26 $2D $35 $36 $3C $41 $44 $48 $4A $54 $5D $61 $64-$68 $6B $6D-$6F $71 $74`; copyright: `$5E $73` |
| **crash, CPU running RAM** (frozen in `0C:04`, white or frozen screen) | WRAM `$D405`: `$11 $12 $24 $28 $3F $43 $51 $5A`; `$DFC0`: `$7C`; echo / OAM area `$F405`: `$1D $1E $39 $3A $4D $4E`, `$F539`: `$1C $38 $4C`; VRAM `$8049`: `$30 $57`, `$8752`: `$60`, `$9A00`: `$2B`, `$9A01`: `$52` |
| **crash, CPU stuck in ROM** (frozen in `0C:04`, PC in the middle of a routine, I: a loop entered mid-way) | `$0012`: `$23 $3E`; `$031A`: `$19 $49`; `$1004`: `$25 $40`; `$11C8`: `$6C`; `$21EC`: `$21`; `$3812`: `$31 $58`; `$5F26`: `$7D` |
| **hang**: `0C:04` with the CPU in its V-Blank wait, the effect never ends | `$13 $1B $29 $37 $4B $62 $77 $7A` |
| back to the PICTRIP photo chooser `0C:01` | `$17 $47` |
| **game mode corrupted** (the game has 30 modes, `$00-$1D`) | **mode `$20`** (no such mode) state 9, PC `$FF89`, screen garbled: `$2C $53`; mode `00:00`, PC `$FF9C`: `$2F $56`; `0C:00`, PC `$FFC7`, garbled: `$79 $7E`; **mode `$3D`** (no such mode), PC `$5693`: `$20` |

So one SRAM byte gives the whole range from a harmless no-op to a reset, a hard crash in RAM, and a corrupted game mode: **this is the
first real crash of the festival**. All the saves are valid (every block re-signed); the camera reaches them by normal play
(VIEW → SHOW → HOT-SPOT → A on the hot spot).

## Not done

* The other ROMs (international, Gold, Hello Kitty): same dispatch expected (I).
* What each wild handler does in detail (only the end state is recorded); a sound byte `F45` out of range (0-63 legal).
