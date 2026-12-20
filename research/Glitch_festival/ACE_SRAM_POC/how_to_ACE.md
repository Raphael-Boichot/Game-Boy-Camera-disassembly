# How to test the Game Boy Camera SRAM-execution / ACE hypothesis

**Status: confirmed in BGB (2026-12-19); not yet tested on real hardware.** The package contains reproducible battery-save test cases for the Japanese Rev A Game Boy Camera ROM, which show that the out-of-range hot-spot EFFECT dispatch executes bytes stored in the camera's external SRAM. Playing the `$DD` and `$5D` probes by the normal hot-spot path, both `$AF09` and `$B000` executed and the payload wrote `$42` to WRAM `$D4A0`; the control (legal effect `$00`, no trampoline) did neither. The result and the merged finding are in the folder's `03_hotspot_jump_and_effect.md`. This is a code-execution primitive, not yet a full exploit, and it has not been run on hardware.

## 1. What the test is trying to prove

The proposed chain is:

1. A hot spot in photo 1 has EFFECT `$DD` (or `$5D`) and JUMP index `4`.
2. The photo vector is an identity vector (`00 01 ... 1D`), so JUMP index `4` resolves to photo number `4` (the fifth photo / physical slot 5).
3. `HotSpot_LoadTargetPhoto` (`03:$652B`) calls `Photo_LoadImage_Far` (`02:$4C80`). The latter finds the physical slot, selects its SRAM bank using `rRAMB` at `02:$4C97`, then copies `$0FB8` bytes from `$A000` into `wPhotoImage`.
4. `Far_Call_Return` (`00:$08D0-$08DE`) restores the caller's **ROM bank**; it does not restore `rRAMB`. The intended state at the next effect dispatch is therefore SRAM bank 3.
5. `HotSpot_RunEffect` (`03:$6543`) computes `(EFFECT + 1) * 2` in an 8-bit register and uses the result as an offset into `HotSpot_EffectTbl` (`03:$655D`). For `$5D` and `$DD`, the offset is `$BC`, so the word is read from `03:$6619`.
6. `$6619` is not a table entry: it is the instruction bytes `09 AF` (`ADD HL,BC` followed by `XOR A`). Read as a little-endian word, these bytes yield `$AF09`. The subsequent `JP HL` at `03:$655A` therefore jumps to `$AF09`.
7. SRAM bank 3 maps `$AF09` to the tag area of physical photo slot 5. The probe places `C3 00 B0` there, which is `JP $B000`.
8. `$B000` is the beginning of physical photo slot 6, in the same SRAM bank. The probe places this payload there:

```asm
B000: LD A,$42
B002: LD ($D4A0),A
B005: JR $B005
```

The expected result is a PC sequence `$AF09` → `$B000` → `$B005`, with WRAM `$D4A0` changed to `$42`.

### Why these bytes and locations

The SRAM map in `docs/03_sram_map.md` gives physical photo slot `N` the flat save offset `$02000 + (N-1)*$1000`. Slot 5 is the first 4 KiB half of SRAM bank 3 (`$A000-$AFFF`); slot 6 is the second half (`$B000-$BFFF`). Thus the tag field in slot 5 is executable at `$AF09`, and slot 6's start is executable at `$B000`, if the mapper exposes SRAM reads during this code path.

The marker address `$D4A0` is labelled `wUnusedD4A0` in `roms/jp_rev_a/disasm/ram_names_jp.csv` and `docs/02_wram_hram_map.md` (96 bytes `$D4A0-$D4FF`, after the OAM shadow). It is used here as a diagnostic write target, not as a claim that the rest of WRAM is generally safe for arbitrary use.

## 2. Important evidence and caveats

### Code-traced parts

- `HotSpot_LoadTargetPhoto` loads the target photo before calling `HotSpot_RunEffect` (`roms/jp_rev_a/src/bank_003.asm`, around `$652B-$655A`; activation sequence around `$6450-$6465`).
- `Photo_LoadImage_Far` selects the RAM bank at `$4C97` and reads the photo slot from `$A000` (`roms/jp_rev_a/src/bank_002.asm`, `$4C80-$4CB3`).
- `Far_Call_Return` restores the ROM-bank shadow and `rROMB0`, not `rRAMB` (`roms/jp_rev_a/src/bank_000.asm`, `$08D0-$08DE`).
- `effect_handlers_jp.csv` maps both `$5D` and `$DD` to table offset `$BC`, source `$03:$6619`, target `$AF09`.
- The coverage emulator's `rd()` path returns data from the selected SRAM bank without testing `ramen`; its `wr()` path gates SRAM writes on `ramen == $0A` (`coverage/src/gbcov.c`). This supports the read-versus-write distinction in the project's model, but is not by itself a real-hardware test.

### Confirmed and what remains unproven

- **Confirmed in BGB (2026-12-19).** Running the `$DD` and `$5D` probes by the key path below, `$AF09` and `$B000` both executed and WRAM `$D4A0` became `$42`; the CPU then spun in SRAM (the run ends with the PC trapped in the V-Blank handler `$0040`, viewer frozen in `0C:04`). The control save executed neither address and left `$D4A0` at `$00`.
- Still **not run on real hardware**: BGB and the project's core model both expose SRAM reads on this path (`Photo_LoadImage_Far` reads `$A000` with no `rRAMG` enable of its own), but a hardware test would confirm the mapper really makes the SRAM window fetchable.
- The earlier sweep results are inconsistent for `$5D` and `$DD`: `results/hotspot/results.json` records `$5D` ending at PC `$0040` (mode `$19`) and `$DD` ending at PC `$AF4A`. The dispatch calculation gives both the same `$AF09` destination, but the EFFECT values leave different carry-flag states after `SLA A` (`$5D` has carry clear; `$DD` has carry set). The bytes at `$AF09` may therefore behave differently if they depend on flags. The POC trampoline `JP $B000` is unconditional, so it should ignore that difference once reached. Test both variants rather than assuming they are equivalent.
- An SRAM bank change by an interrupt or other code between the target-photo load and the indirect jump should be checked in BGB. The normal call path does not restore `rRAMB`, but a live trace should still verify the selected bank at the moment of instruction fetch.
- Execution from SRAM, if demonstrated, establishes a code-execution primitive. It does not by itself establish a useful unrestricted payload, persistence, or a full-featured exploit.

## 3. Files included

All three saves are 128 KiB:

| File | Purpose |
|---|---|
| `research/Glitch_festival/ACE_SRAM_POC/GameBoyCamera_ACE_SRAM_probe.sav` | Main test, EFFECT `$DD`, trampoline and payload installed. |
| `research/Glitch_festival/ACE_SRAM_POC/GameBoyCamera_ACE_SRAM_probe_5D.sav` | Same payload, EFFECT `$5D`. |
| `research/Glitch_festival/ACE_SRAM_POC/GameBoyCamera_ACE_SRAM_control.sav` | Control: same vector and payload bytes, legal EFFECT `$00`, no SRAM trampoline. |
| `research/Glitch_festival/ACE_SRAM_POC/build_probe.py` | Rebuilds the three saves from the repository's valid base save. |

The builder checks the settings, vector, owner block, and both copies of all 30 photo tags, and verifies the injected trampoline and payload bytes. The base save is `sensor/recordings/camera1_2024/00_save.sav`.

## 4. Run the test in BGB

1. Make a backup of any camera save you care about. Use only these synthetic test saves for the experiment.
2. Open the **Japanese Rev A** Game Boy Camera ROM in BGB. The ROM is not included in this archive; use your own lawful ROM dump.
3. Load `GameBoyCamera_ACE_SRAM_probe.sav` as the cartridge battery save. Ensure BGB is treating it as the Camera's 128 KiB SRAM, not as a save-state.
4. Boot to the title screen and use the exact Japanese-ROM key path documented in `research/Glitch_festival/HOW_TO_TRIGGER.md`: **A** (leave title) → **VIEW + A** → **Right** → **A** (open SHOW) → **Down**, **Down** (select HOT-SPOT) → **A** → **A** (select photo 1 in PICTRIP).
5. The pointer starts at `(8,7)`, exactly where hot spot 0 is placed. Press **A** once more to activate it.
6. In the debugger, add breakpoints or watches for:
   - execution at `$AF09`;
   - execution at `$B000`;
   - execution at `$B005`;
   - write to WRAM `$D4A0`;
   - the selected external RAM bank (`rRAMB`, written through `$4000`).
7. Record the PC, selected RAM bank, bytes read at `$AF09-$AF0B` and `$B000-$B006`, and `$D4A0` before and after the activation.
8. Repeat using the `$5D` save and then the control save.

### Expected observations if the hypothesis is correct

- Immediately before / at the indirect jump, SRAM bank 3 should be selected.
- `$AF09-$AF0B` should read `C3 00 B0`.
- `$B000-$B006` should read `3E 42 EA A0 D4 18 FE`.
- The PC should visit `$AF09`, then `$B000`, then remain at `$B005`.
- `$D4A0` should become `$42`.
- The control save should not follow the injected trampoline or write the marker.

The decisive evidence is the PC trace **and** the marker write. A final PC somewhere in SRAM, a frozen screen, or a changed picture is not enough.

## 5. Interpretation matrix

| Observation | Interpretation / next check |
|---|---|
| PC `$AF09` → `$B000` → `$B005`, `$D4A0=$42` | **Proof of controlled SRAM instruction execution** for this payload. Next, test a slightly longer payload and explicitly record all required CPU/mapping state. |
| PC reaches `$AF09`, but bytes are not `C3 00 B0` | Wrong RAM bank, wrong save loaded, or SRAM read/fetch mapping differs from the intended model. Inspect `$4000` bank writes and BGB's battery RAM view. |
| PC reaches `$AF09`, reads trampoline, but does not reach `$B000` | Check whether instruction fetch at the SRAM window is blocked or whether an interrupt / mapper change occurs between fetches. Step at instruction granularity. |
| PC never reaches `$AF09` | Hot spot did not execute as intended, EFFECT byte was not loaded, or the selected ROM / save / input path differs. Check the source tag's `F4A` and `F4F` bytes and their echoes. |
| `$DD` and `$5D` differ before `$AF09` | Re-examine how the EFFECT byte is read into `wHotspotBlock`, and record A/F flags immediately before `JP HL`. The previous sweep already shows different eventual states. |
| Control save writes `$42` | The control is not isolating the invalid jump as expected; inspect whether the save was loaded correctly or the target bytes are being executed through another route. |

## 6. Rebuild the test saves

From the repository root, using Python 3:

```bash
python3 research/Glitch_festival/ACE_SRAM_POC/build_probe.py \
  sensor/recordings/camera1_2024/00_save.sav \
  /tmp/gbcam_ace_sram_poc
```

The output directory will contain the `$DD` probe, `$5D` probe, and control save. The source save is read but never modified.

## 7. After the first successful trace

If the diagnostic works, the next task is to replace the marker payload with a deliberately chosen minimal routine and test the limits of SRAM execution. Keep the first tests side-effect-light: write diagnostic bytes to known-unused WRAM, then loop. Before attempting larger code, establish whether execution remains in bank 3 across interrupts, whether the CPU can read across `$AFFF/$B000`, and how the camera's normal viewer code or interrupts behave while the SRAM payload is running.

A successful `$AF09` → `$B000` → `$B005` trace would be a significant ACE primitive. It is not yet a demonstrated exploit in the current package.
