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
halves are identical picture for picture, except the pair `$5D` / `$DD`:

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
| **game mode corrupted** (the mode table has 34 entries, `$00-$21`) | **mode `$20`** (a real mode) state 9, PC `$FF89`, screen garbled: `$2C $53`; mode `00:00`, PC `$FF9C`: `$2F $56`; `0C:00`, PC `$FFC7`, garbled: `$79 $7E`; **mode `$3D`** (no such mode), PC `$5693`: `$20` |

So one SRAM byte gives the whole range from a harmless no-op to a reset, a hard crash in RAM, and a corrupted game mode: **this is the
first real crash of the festival**. All the saves are valid (every block re-signed); the camera reaches them by normal play
(VIEW → SHOW → HOT-SPOT → A on the hot spot).

## The EFFECT byte runs SRAM bytes: arbitrary code execution (C, BGB + code)

The sweep above records only the *end state* reached from ordinary photo data. Two of its values make the dispatch jump into the
camera's own **battery SRAM**, and a crafted save can put chosen instructions there. This turns the crash into controlled arbitrary
code execution (ACE). The proof-of-concept package is `ACE_SRAM_POC/` (`how_to_ACE.md`, `build_probe.py`, three test saves).

**The chain (C, code):**

* Effects `$5D` and `$DD` (and the whole range `$10-$7E`, `+$80` identical) compute `(effect + 1)·2` on 8 bits; for `$5D`/`$DD` that
  is offset `$BC` into `HotSpot_EffectTbl` (`03:655D`), so the word is read from `03:6619` — not a table entry but the instruction
  bytes `09 AF` (`add hl,bc`, `xor a`). Read little-endian they are `$AF09`, and `jp hl` jumps there (`effect_handlers_jp.csv`).
* `$AF09` is in SRAM. Just before `HotSpot_RunEffect`, `HotSpot_LoadTargetPhoto` (`03:652B`) calls `Photo_LoadImage_Far` (`02:4C80`),
  which selects the target slot's SRAM bank with `rRAMB` at `02:4C97` and copies `$0FB8` bytes from `$A000`. `Far_Call_Return`
  (`00:08D0`) restores only the caller's ROM bank, **not** `rRAMB`. With the identity vector a JUMP index of `4` loads photo 4
  (physical slot 5), which leaves **SRAM bank 3** mapped at `$A000-$BFFF` at the moment of the dispatch. Slot 5's tag area is
  readable at `$AF09` and slot 6 begins at `$B000`; both are attacker-controlled save bytes. `Photo_LoadImage_Far` reads `$A000`
  with no `rRAMG` enable of its own, so SRAM is readable (and, here, fetchable) on this path.

**Confirmed in BGB (C, BGB, `ACE_SRAM_POC/build_probe.py`):** the probe save places the trampoline `C3 00 B0` (`jp $B000`) at the
slot-5 tag offset `$F09` (CPU `$AF09`) and the payload `3E 42 EA A0 D4 18 FE` (`ld a,$42`; `ld [$D4A0],a`; `jr $B005`) at the start
of slot 6 (CPU `$B000`). Played by the normal hot-spot path (`V A R A D D A A`, then A), both `$AF09` and `$B000` executed and WRAM
`$D4A0` (`wUnusedD4A0`) became `$42`; the CPU then spun in SRAM at `$B005` (the run ends with the PC trapped in the V-Blank handler
`$0040`, viewer frozen in `0C:04`). The `$5D` and `$DD` probes behaved identically. The control save (legal effect `$00`, same vector
and payload bytes, no trampoline) left `$D4A0` at `$00` and executed neither address — so the execution is the invalid jump, not the
save bytes being read some other way.

So entry 03 is not only a crash: a crafted but fully valid save, reached by normal play, gives **controlled code execution from SRAM**
— the first ACE of the festival. What stays unproven: a run on real hardware (only BGB and the core's mapper model were used; the
core's `rd()` returns SRAM without testing `ramen`, its `wr()` gates writes on `ramen == $0A`, `coverage/src/gbcov.c`).
The probe is a minimal diagnostic; [`ACE_SRAM_DEMO/`](ACE_SRAM_DEMO/README.md) runs a larger program, a graphic demo of about 6 KB, by the
same jump on the Japanese, international and Gold ROMs.

## Outside this study

* The other ROMs (international, Gold, Hello Kitty): same dispatch expected (I).
* What each wild handler does in detail (only the end state is recorded); a sound byte `F45` out of range (0-63 legal).
