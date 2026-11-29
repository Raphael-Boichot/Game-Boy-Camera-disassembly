[README](../README.md) · [Section index](index.md)

## 19. How the camera drives its sensor: a guide to the registers, the offset search, the calibration vector and the auto-exposure

> **What this section is.** A reading guide to one mechanism, from power-on to a photo, written for someone who knows the Game Boy but not the M64282FP. It adds no new measurement: every statement comes from §18 (registers, bus recordings, BGB), §6 (the vector in SRAM), §10 (the metering) or §18.13 (the second camera and the other recordings), where the evidence, the addresses and the checks are. Tags as everywhere: **C** = traced in the ROM and reproduced on the bus and/or in BGB, **I** = inferred, **?** = not established. Addresses are Japanese Rev A.

### 19.1 The chain: CPU, MAC-GBD, sensor

```mermaid
flowchart LR
  CPU["Game Boy CPU<br/>(ROM bank $0A driver)"] -- "writes $A000-$A035<br/>(RAM bank $10)" --> MAC["MAC-GBD<br/>(camera chip in the cartridge)"]
  MAC -- "8 sensor registers,<br/>serial, at each capture" --> SEN["M64282FP sensor<br/>128 x 128 analog pixels"]
  SEN -- "analog pixel voltages" --> MAC
  MAC -- "each pixel compared with<br/>3 thresholds of the 4x4 matrix<br/>= 2-bit pixels in SRAM bank 0" --> CPU
```

* The ROM never talks to the sensor. It writes five registers and a 48-byte **matrix** into the MAC-GBD, sets bit 0 of `$A000`, and waits until the MAC-GBD clears it (C, §18.2).
* The MAC-GBD sends the eight sensor registers (the ROM supplies five of them; P, M, X are sent as `01 / 00 / 01` every time), lets the sensor expose, reads the analog pixels and **turns each one into 2 bits by comparing it with three thresholds** taken from the matrix (16 cells x 3 thresholds, repeated over the picture). The result lands as Game Boy tiles in SRAM bank 0 (C, §18.2-18.3).
* So the camera sees through a comparator. Every "measurement" the ROM makes is a question of the form *is this pixel's voltage above or below this threshold?*, and every adjustment is a register change that moves the voltages.

### 19.2 The registers that matter

| sensor register | written at | what it sets | values the ROM uses |
|---|---|---|---|
| reg 1 `N VH G` | `$A001` | edge mode (N, VH) and analog gain G | `$20` H-edge 14 dB, `$E0-$E5` 2-D edge 14-21.5 dB, `$E8` 2-D 26 dB, `$0A` plain positive image 32 dB; `$00-$03` in the gain probe |
| reg 2-3 `C` | `$A002-$A003` | exposure time = C x 15.26 µs (16 cartridge clocks per step, Pan Docs; datasheet: 16 µs) (big-endian) | `$0010` (0.244 ms; datasheet: 0.256 ms) … `$FFFF` (1.00 s; datasheet: 1.05 s) |
| reg 7 `E I V` | `$A004` | edge ratio E, invert I, reference voltage V (x 0.5 V) | E = 0 (50 %) live, E = 2 (100 %) in some boot points; I = 0; V = 3 (1.5 V), 5 in the gain probe |
| reg 0 `Z O` | `$A005` | zero-point mode Z and **offset O** (6-bit sign + magnitude, 32 mV per step) | `$80 \| O`: Z = 10; `$A0` = 0 V, `$BF` = +0.99 V, `$9F` = −0.99 V |
| matrix | `$A006-$A035` | the 48 thresholds of the 2-bit quantiser | a flat value (all 48 equal) for measurements; the dither ramp for pictures |

A **register set** below means one combination of reg 1 (mode and gain), reg 7 (E, V) and reg 0 (O) used together. The datasheet names and the conversions are in §18.2; the points where the datasheet is wrong or unclear are in §18.8.

**The offset O in one sentence (I, from the datasheet and the data):** O shifts the analog output of every pixel up or down before the comparator; it is how the camera decides where "black" sits relative to the matrix thresholds. The right O depends on the sensor unit (camera 1 runs around `$A2-$A9`, camera 2 around `$A7-$AF`, §18.13), on the gain and on the edge mode.

### 19.3 The measuring trick: 12 pixels and a flat matrix (C)

To measure, the ROM fills the whole matrix with one value `t` (a *flat matrix*): all three thresholds of every cell are equal, so every pixel comes out either **black** (2-bit value 3: both plane bits set) or **white** (0). `Cam_PixelTestHelper` (`0A:4C30`) then counts the black pixels of a small fixed block and answers **pass** when there are at least `H` of them (`H` = 9; 8 in the second stage of the threshold scan).

**The exact probing area (C, from the code).** The routine reads the four bytes `[DE]`, `[DE+2]`, `[DE+4]`, `[DE+6]` (plane 0 of four consecutive pixel rows of one tile; with a flat matrix plane 1 is the same) and counts bits 6, 5 and 4 of each (pixel columns 1, 2, 3; the test of bit 3, column 4, is jumped over at `0A:4C51`): **12 pixels, a 3 x 4 block**.

| used by | `DE` | pixels of the 128 x 128 frame | where |
|---|---|---|---|
| the gain probe and the five boot searches, factory part 2 | `$A002` (tile 0) | x 1-3, y 1-4 | top-left corner, in the 8 lines above the photo (the photo is lines 8-119): never visible in a picture |
| factory part 1 | `$A082` (tile 8) | x 65-67, y 1-4 | top centre, same hidden band |

**The criterion in pixel values (C).** "Pass" = at least 9 of the 12 pixels are black at threshold `t`. Lowering the offset O darkens the output (after a pass the search raises O, after a fail it lowers it, 19.4; the prototype source says it in words, 19.9), so the offset search ends on **the highest O at which 9 of the 12 pixels still read black**: the fourth-lightest of the 12 pixels sits at threshold `t`. A few bright or noisy pixels (up to 3) do not change the result. These are scene pixels, not shielded reference pixels (C for one frame, §18.9); the very short exposures of the measuring captures (0.244 ms; datasheet: 0.256 ms) stand in for darkness (I), except under a strong light (19.6).

Three procedures are built from that one test:

| procedure | routine | moves | until | gives |
|---|---|---|---|---|
| offset search | `Cam_ORegister_SAR_Search` `0A:4B6A` | O (and V if O runs out) | the test flips | the O at which these pixels sit at threshold `t` |
| threshold scan | `Cam_ThresholdConverge` `0A:4E44` | the flat matrix value `t`, one step per capture | the test flips both ways | the `t` between the 8th and 9th of the 12 pixels |
| gain probe | `Cam_ExposureBandSelect` `0A:4859` | the gain G = 0, 1, 2 (3 by default) | a test capture at Z = 00 passes | the lowest gain step this unit needs |

### 19.4 The offset search, step by step (C)

The search is a **successive approximation** on O: 8 captures when V does not move.

1. `reg 0 = $BF` (O = +0.99 V). If the test still passes (the pixels read dark even with the maximum lift), raise V and repeat; else go on.
2. `reg 0 = $9F` (O = −0.99 V). If the test still fails, lower V and repeat; else go on.
3. Six captures that start at `$A0` (O = 0) and follow two 64-byte tables, `Above` (`0A:7BA0`, after a pass) and `Below` (`0A:7BE0`, after a fail): steps of 16, 8, 4, 2, 1 steps of 32 mV. The value the tables give after the sixth capture is the result.

**Worked example: camera 1, boot search 1** (real bus recording, H-edge 14 dB, matrix = vector byte 0). The captures are `$BF $9F $A0 $B0 $A8 $A4 $A2 $A3`:

| capture | reg 0 | O (volts) | test | next = table lookup |
|---|---|---|---|---|
| 1 | `$BF` | +0.99 V | fail (no V change) | go to `$9F` |
| 2 | `$9F` | −0.99 V | pass | start at `$A0` |
| 3 | `$A0` | 0 V | pass | `Above[$20]` = `$B0` |
| 4 | `$B0` | +0.512 V | fail | `Below[$30]` = `$A8` |
| 5 | `$A8` | +0.256 V | fail | `Below[$28]` = `$A4` |
| 6 | `$A4` | +0.128 V | fail | `Below[$24]` = `$A2` |
| 7 | `$A2` | +0.064 V | pass | `Above[$22]` = `$A3` (after a fail it would have been `Below[$22]` = `$A1`) |
| 8 | `$A3` | +0.096 V | ? | result `Above[$23]` = `$A3` or `Below[$23]` = `$A2` |

The pass / fail of each capture is not on the bus; it is read back from which table entry the next capture took (35 of 35 boot steps and 60 of 60 calibration steps are table steps, C, §18.3). The last decision is invisible, so the result is one of two values: here `$A2` or `$A3`, and the live view of that camera indeed runs band 0 at `$A2` (C, §18.4). In words: about +0.06 to +0.1 V of offset puts this camera's dark pixels exactly at the reference threshold for this register set.

**When V changes (C for the code and the recordings, I where marked; owner's question 2026-11-02).** V (the three reference-voltage bits of reg 7, 0.5 V steps) moves only in steps 1-2 above, as a coarse step when the offset alone cannot bring the black level to the flat threshold: up by 1 (at most 7) when the test still passes at the highest offset, down by 1 (at least 1) when it still fails at the lowest. The code is in `Cam_ORegister_SAR_Search` (`0A:4B6A`): `0A:4B95-4BAB` takes `V & 7` of the shadow `wCamA004Shadow` (`$D598`), adds 1, merges it back with `and $F8 / or c` (E and I kept), writes `$A004` and the shadow, and captures again at `$BF` until V = 7 or the test fails; `0A:4BD4-4BEA` does the same with `dec a` at `$9F` until V = 1. The `+1` on `V & 7` is also why a stale V of 7 becomes 8, i.e. bit 3 (I) set and V = 0, so the "stop at 7" test misses (the BGB quirk below). So it can change in the five searches of every boot, in the 12 of the factory calibration and in the 12 of the fast calibration sanity check, and nowhere else. Each boot search keeps its V per band (`$D5C1-$D5C5`, next to the offsets `$D5C6-$D5CA`); the live loop loads that V into reg 7 at each band switch and never changes it (§10, §18.6), so V is fixed per band until the next power-on.
* **Observed.** On the real cameras in ordinary conditions V never moved: reg 7 is constant inside every search of the boot, calibration and live recordings of both units (§18.3). The one real recording where it moves is camera 2's factory calibration under a strong light: 3 → 2 → 1 from the first 2-D point on (§18.13). In BGB it moves because the fake picture is out of range, helped by a ROM quirk: the gain probe writes `$05` to `$A004` but not to its shadow `$D598`, so the next search starts from a stale V, and from a stale 7 the +1 carries into bit 3, the invert bit I (§18.4).
* **A prediction for a vector made in the light (I, not recorded).** The vector stores thresholds, not V. But a band reference far from the normal ones may push that band's boot search to the end of the offset range: the intense-light record of `CE10245109` (band references `$27 $27 $80 $BD $B3`, §18.13) could make the boot move V down for bands 0-1 and up for bands 3-4. Those bands would then run at another reference voltage than on a normal camera, which would add to the jumps at the band switches. A boot bus recording with that save would show it (not planned, §19.10).

### 19.5 The calibration vector (C for the layout, I for the meaning)

**Where.** 16 bytes at SRAM `$04FF0-$04FFF` (bank 2, `$AFF0`): two fast calibration sanity check tolerances (`1B 13`), the **12 vector bytes**, and two checksums (`Σ + $0D`, `XOR + $23`); a copy of the last 14 bytes at `$11FF2-$11FFF` (bank 8). A valid copy repairs an invalid one; if both are invalid (or both valid but different) the ROM uses a **built-in default vector** `7E 7F 7F 7F 7E 7D 7E 7E 7D 7E 7D 6A` in WRAM and never writes it back; only **twelve `$AA` in both copies** (a never-calibrated camera) starts the factory calibration (§6, §18.4).

**What each byte is.** Byte *k* is the flat threshold at which a dark frame flips, measured at the factory in one register set (§18.5):

| bytes | register set measured (all at 0.244 ms (datasheet: 0.256 ms)) | used at boot by | for live band |
|---|---|---|---|
| 0-3 | H-edge 50 %, G = 0 / 1 / 2 / 3 | search 1 (byte *g*, *g* = gain probe result) | band 0 |
| 4-7 | H-edge 100 %, G = 0 / 1 / 2 / 3 | search 2 (byte 4 + *g*) | band 1 |
| 8-9 | H-edge 100 %, G = 4 / 5 | search 3 (byte 8 if *g* ≤ 1, else 9) | band 2 |
| 10 | H-edge 100 %, G = 8 | search 4 | band 3 |
| 11 | plain positive image, G = 10 | search 5 | band 4 |

Camera 1's vector after its calibration: `7E 7D 7D 80 | 7D 7C 7D 7B 7C 7B 79 | 6A` (C, §18.13). The bytes differ by register set because each register set has its own dark level.

**How the boot uses it (C).** At every cold boot the gain probe picks *g*; five offset searches then run, each with the matrix filled with "its" vector byte and the sensor in "its" register set. Each search finds the O that puts the dark pixels at the stored reference; the five (V, O) pairs go to `wCamBootV` / `wCamBootO` (`$D5C1-$D5CA`), one per live band. The live loop never reads the vector itself, only these five pairs (C, §18.6).

```mermaid
flowchart TB
  V["SRAM vector<br/>(12 references, measured once)"] --> P["gain probe<br/>picks g = 0..3"]
  P --> S1["search 1: byte g<br/>H-edge 14 dB"] --> B0["O of band 0"]
  P --> S2["search 2: byte 4+g<br/>proxy for 2-D 14-18.5 dB"] --> B1["O of band 1"]
  P --> S3["search 3: byte 8/9<br/>proxy for 2-D 20 dB"] --> B2["O of band 2"]
  V --> S4["search 4: byte 10<br/>proxy for 2-D 26 dB"] --> B3["O of band 3"]
  V --> S5["search 5: byte 11<br/>positive 32 dB"] --> B4["O of band 4"]
```

Bands 1-3 run in 2-D edge mode, but the boot measures them in H-edge mode with E = 2: the measuring exposure (0.244 ms; datasheet: 0.256 ms) is below the datasheet's 0.768 ms minimum for the 2-D modes, so the nearest allowed mode stands in (I, §18.4).

**So the vector changes slowly, the offsets at every boot (I):** the references are fixed at the factory; the offsets follow the sensor's drift (temperature, supply, ageing) because they are re-found each time against those references.

### 19.6 The factory calibration (C)

It runs on the first boot of a camera whose vector is twelve `$AA` (the factory calibration: `STORE PLEASE WAIT`, `Cam_FullCalibration` `0A:4947`), or as a measurement only in the fast calibration sanity check (hold every key but B at power-on, §18.5):

1. **12 offset searches** at the 12 register sets (part 1, `Cam_FactoryMeasure1`), with a flat matrix `$80` and long exposures: 0.732 ms (datasheet: 0.768 ms) (H-edge), 35.2 ms (datasheet: 36.9 ms), 125 ms (datasheet: 131 ms), 195 ms (datasheet: 205 ms) and 500 ms (datasheet: 524 ms) (2-D and positive modes). They find a (V, O) per register set.
2. **12 threshold scans** (part 2, `Cam_FactoryMeasure2` + `Cam_ThresholdConverge`) at 0.244 ms (datasheet: 0.256 ms) with those (V, O): each scan's result is one vector byte. A scan lasts about `$81 − byte` captures, which is how the vector was predicted from the bus recording (11 of 12 bytes within ±1, §18.13).
3. `Cam_CommitVectorToSRAM` writes the 12 bytes and their checksums to both copies (not the two tolerance bytes), and the camera stays on that screen until power is cycled.

The **fast calibration sanity check** runs parts 1 and 2 without storing, then compares bytes 10 and 11 with the stored ones: |difference| ≤ `$AFF0` and ≤ `$AFF1` (the tolerance bytes of the save: `1B 13` = 27 and 19 in retail saves, `AA AA` = 170 after a factory calibration from a blank save, which does not write them) shows "OK", else "NG" (§8).

**What the two parts achieve (I, consistent with every C fact above).** Part 1 is a real dark-level calibration: in the dark, at each band's own exposure, it finds the offset that puts that register set's dark level, dark current at that exposure included, at the threshold `$80`. Part 2 then records, with those offsets but at 0.244 ms (datasheet: 0.256 ms), at which threshold the same dark pixels sit: the vector byte is the short-exposure image of "true black for that register set". At every boot the camera can then re-find each band's dark-room offset in a fast 0.244 ms (datasheet: 0.256 ms) capture, in whatever light, by searching for the offset that puts the pixels back at the stored byte; only the sensor's drift since the factory is corrected. Camera 1's vector fits this: the bytes fall as the band's exposure x gain (and so its dark current) grows:

| bytes | 0-3 | 4-7 | 8-9 | 10 | 11 |
|---|---|---|---|---|---|
| band exposure in part 1 | 0.732 ms (datasheet: 0.768 ms) | 35.2 ms (datasheet: 36.9 ms) | 125 ms (datasheet: 131 ms) | 195 ms (datasheet: 205 ms) | 500 ms (datasheet: 524 ms) (32 dB) |
| camera 1 | `7E 7D 7D 80` | `7D 7C 7D 7B` | `7C 7B` | `79` | `6A` |

If the prototype's "`$55` = 1 V" (19.9) gives the scale of the thresholds, `$80` is 1.5 V, the reference voltage V = 3 of every retail measuring and live capture, and the bytes `7E`-`79` sit 20-80 mV below it, `6A` about 0.25 V below (I).

**The estimated threshold scale of the MAC-GBD (I, owner's question 2026-11-02).** Taking the same comment as the one fixed point and assuming a linear scale with `$00` = 0 V, one step is 1 V / 85 ≈ 11.8 mV and the 8-bit thresholds span **0 to 3.0 V**:

| value | `$00` | `$55` | `$67`-`$68` | `$7E` | `$80` | `$BD` | `$FF` |
|---|---|---|---|---|---|---|---|
| estimated threshold | 0 V | 1.00 V (the prototype's comment) | 1.21-1.22 V (slots 10-11, dark calibration of `CE10245109`) | 1.48 V (slot 0 of most vectors) | 1.51 V | 2.22 V (slot 10, intense-light record, §18.13) | 3.00 V |

What supports it: the retail captures run with the sensor reference at V = 3 = 1.5 V (the datasheet's 0.5 V steps), a covered sensor's output should sit close to that reference, and every normal vector does sit just below `$80` (`$7E`-`$79`); a 0-3 V window centred on 1.5 V also suits a converter reading a signal that swings around the reference. What it rests on: a single comment and the assumption that `$00` is 0 V; if the zero is elsewhere, both the step and the 3.0 V top change. A second fixed point would settle it (a datasheet value for the MAC-GBD's comparator range, or a voltage measured on its reference pins). The matrix bytes are comparator thresholds, three per 2-bit output cell: the MAC-GBD works as a 2-bit flash converter whose three levels can be set separately for each cell, which is how the dithering is done (§7).

**It must run in the dark, the lens covered (C, §18.13; owner, 2026-11-23).** Camera 2 recorded the factory calibration twice. In ordinary room light: 164 captures, offsets `$A9-$B1`, scans of 3-8 captures. Under a strong light source: 540 captures; from the 35.2 ms (datasheet: 36.9 ms) points on the searches must lower V (3 → 1) and end on offsets `$93-$9F`, and the scans take 15-94 captures. The long exposures of part 1 are meant for darkness; under light they measure the light, and the references stored would be wrong for good (I).

### 19.7 The auto-exposure in live view (C)

Each frame (bank 6 loop, `Cam_MainDispatch` `0A:4000`):

1. **Meter.** Sum the 2-bit values of 168 sparse tile-row reads in the middle of the picture, the first 120 counted twice (centre-weighted): Σ, up to 6,912 (§10).
2. **Level.** `L = Σ / BRIGHTNESS` (the setpoint `$D59A`, default 84; Up/Down change it by 12), capped at 159.
3. **Correct.** `s = ShiftTable[L]` (160 bytes at `0A:7B00`); `e ± (e >> s)`: a too-dark picture (L ≥ 38) lengthens the exposure, a too-bright one (L ≤ 34) shortens it, L = 35-37 leaves it alone. The largest steps are 25 % per frame (very bright) and 12.5 % (very dark).
4. **Change band** when the exposure leaves the current band's range: load that band's register set (reg 1, and V and O from the boot) and a new exposure, and rebuild the dither matrix.

| band | register set | exposure range | up when → reload | down when → reload |
|---|---|---|---|---|
| 0 | H-edge, 14-18.5 dB (gain from the probe) | 0.24-0.67 ms (datasheet: 0.26-0.70 ms) | e ≥ 0.732 ms (datasheet: 0.768 ms) → 1.10 ms (datasheet: 1.15 ms) | (floor 0.244 ms; datasheet: 0.256 ms) |
| 1 | 2-D edge, 14-18.5 dB (gain from the probe) | 1.10-63 ms (datasheet: 1.15-66 ms) | ≥ 70.3 ms (datasheet: 73.7 ms) → 52.7 ms (datasheet: 55.3 ms) | < 0.75 ms (datasheet: 0.78 ms) → 0.47 ms (datasheet: 0.50 ms) |
| 2 | 2-D edge, 20 / 21.5 dB | 53-347 ms (datasheet: 55-364 ms) | ≥ 375 ms (datasheet: 393 ms) → 207 ms (datasheet: 217 ms) | < 31.3 ms (datasheet: 32.8 ms) → 43.0 ms (datasheet: 45.1 ms) |
| 3 | 2-D edge, 26 dB | 207-672 ms (datasheet: 217-705 ms) | ≥ 750 ms (datasheet: 786 ms) → 520 ms (datasheet: 545 ms) | < 156 ms (datasheet: 164 ms) → 270 ms (datasheet: 283 ms) |
| 4 | positive image, 32 dB | 520-1,000 ms (datasheet: 545-1,049 ms) | (saturates) | < 375 ms (datasheet: 393 ms) → 547 ms (datasheet: 573 ms) |

The switch 0 → 1 keeps the gain, changes the mode and lengthens the exposure x 1.5; the switches 1 → 2, 2 → 3 and 3 → 4 add 6 dB of gain (x 2; for a probe winner g = 0, the case of every real camera recorded so far: with g = 1-3 the step 1 → 2 is 4.5 or 3 dB, §18.15) and cut the exposure to 55-75 %, so exposure x gain rises by 10-50 %; every downward switch lowers it by 14-31 %. The overlap is a hysteresis: after a switch the picture lands inside the new band's range, so the loop has no reason to switch straight back (I, §18.6), as long as the bands' black levels agree; a vector made in the light breaks that and the loop flips between two bands (§18.13). 207 of 207 recorded steps and 2,377 of 2,377 BGB steps follow this rule (C). CONTRAST and the option cross change only the dither matrix, never a sensor register; a photo is a live frame (C, §18.7).

### 19.8 What the calibration is for: register sets that join without a jump (I, with real-camera evidence)

The dark level of the sensor's output depends on the register set: gain and edge mode change where "no light" sits. If every band used the same offset, the black point would move each time the auto-exposure changes band. The camera therefore keeps **one offset per register set**, trimmed at every boot against **one stored black reference per register set**, so that black stays where the matrix expects it on both sides of a band switch. Together with the exposure reload and the hysteresis (19.7), the picture passes from one register set to the next without a visible jump (the owner's reading, 2026-10-26; consistent with every C fact below).

What the recordings show (§18.13):

* **Both cameras run each band at its own offset, found by its boot search** (camera 1: `$A2 $A3 $A5 $A9 $A5`; camera 2: `$A9 $A9 $AB $AF $A7`). The values differ per unit, the pattern does not: higher gain, higher offset; the positive mode lower (C).
* **A changed reference moves its band's offset** (C/I). With camera 1's vector zeroed, the ROM falls back to the default vector, which differs mainly in byte 10 (band 3: `$7D` against `$79`): band 3 then ran at `$AB` instead of `$A9`, the four other bands unchanged.
* **A spoiled vector makes the band switches jitter** (owner's observation, 2026-10-26: a camera whose vector was corrupted but had valid checksums; its SRAM was lost). This is what the mechanism predicts (I): a wrong reference gives one band a wrong offset, so the picture jumps at that band's boundary; if the jump is larger than the hysteresis margin, the next metering puts the exposure back across the boundary, and the loop flips between the two register sets near that light level.
* **The prototype has none of it** (C): the `DEBAGAME` prototype uses one register set only (2-D edge 20 dB, offset `$8B` = −0.35 V), never changes band and steps the exposure coarsely (x 0.5 to x 2). The Hello Kitty ROM uses the retail mechanism unchanged.

### 19.9 Before the retail code: the prototype's own sensor source (C for the code, I for the order of the versions)

The prototype ROM (`roms/prototype_debagame/`) carries plain-text leftovers of the developers' source, with Japanese comments, in banks `$1E-$27` (§18.14). Its sensor driver measured the dark level differently:

* **`GET_OFFSET`**: fill the matrix with `$55` (commented "threshold `$55` (1 V)"; `$80` for mode 6 in the version the prototype runs, `$70` in older copies), set the exposure ("charge time") to `$0021` (0.50 ms (datasheet: 0.53 ms); `$0000`, the datasheet's optical black, in one older version), start the offset at `$3F` (+0.99 V) and **lower it one step per capture** (+31 … 0, −1 … −31): a linear search of up to 63 captures, where the retail successive approximation needs 8.
* **`CHECK_BLACK`**: "black level reached" when **every pixel of the probe area is black** (all bytes `$FF`): one whole tile at `$A770` (64 pixels, x 56-63, y 56-63: the middle of the picture) in the version the prototype runs, one full line of 128 pixels at y = 109 (`$AD0A`) in an older one. The retail criterion is 9 of 12 pixels in a hidden corner.
* **The auto-exposure** counts the black pixels of the middle 8 x 7 tiles (a checkerboard of 448 bytes), compares the count with a target (`AKARUSA`, "brightness"), changes the exposure by `e >> s` from tables (the retail scheme, 19.7) and refuses exposures below `$21` ("below `$21` is unusable"): the prototype recording of camera 1 never goes below `$0022` (§18.13).
* **One register set**: the modes are set by name (negative image, horizontal / vertical / 2-D edge enhancement, edge extraction) with no gain or offset per band; the prototype recording runs one register set only.

So the retail design kept the idea (an offset search against a flat threshold on dark pixels) and changed everything around it: a 12-pixel probe outside the picture, a tolerant 9-of-12 criterion, an 8-capture search, and one factory reference per register set, re-found at each boot.

### 19.10 The former open points (all settled, 2026-11-29)

* **The vector a calibration under strong light stores, and what the photos of a camera calibrated that way look like.** Answered (2026-11-02, §18.13): camera `CE10245109` calibrated in the dark, under intense light and in varying light; the light records are valid and used, their band references step by 61-89 units instead of 1-12, and the camera jitters violently in changing light.
* Not planned (owner, 2026-11-02: too complicated; the jitter is observed and its vectors are known, §18.13): a recording of the jitter itself (a test: write a vector with byte 10 moved far off, point the camera at a scene that keeps the exposure around 200-400 ms, record the bus: the band should flip between 2 and 3 with the shifted offset).
* **The verdict of the fast calibration sanity check on a real camera** settled by the sensor model (owner, 2026-11-29: "Your sensor emulation works perfectly, no need for manual tests"): with the tolerance `1B 13` at flat `$04FF0-$04FF1`, the intense-light vector of `CE10245109` gives NG and a dark vector OK, lens covered (§8, `tools/jp/calib_screens_core.py`: differences `+41` / `+49` against `-04` / `+00`); as they are, with `AA AA`, all three records give OK.
* **Whether any real camera takes a gain-probe winner g > 0** settled by the sensor model (owner, 2026-11-29: "Your sensor emulation works perfectly, no need for manual tests"): with camera 1's vector the probe takes g = 0 at every light of the ladder, lens covered to direct sun (`$D588` = 0, `$D589` = 4 after power-on; the recorded boots too, §18.4); g > 0 would need a vector that the probe's first captures fail, which no recorded or synthetic camera holds.
* **Whether light on the 12 top-edge test pixels shifts the boot offsets** settled by the sensor model (owner, 2026-11-29: "Your sensor emulation works perfectly, no need for manual tests") (19.12; `sensor/model_check.txt`): no change up to 22 lx at the sensor face (a room at 300 lx), one offset one step off at 26 lx (daylight by a window), all five moved at 260 lx (overcast outdoors).
* **Bit 1 of `$A000` and the `$D5` matrix of the gain probe's first capture** settled (§18.9): bit 1 is a P/M selector, `$D5` is 2.5 V, the probe's Vref (2026-11-15).

### 19.12 A realistic sensor in the core (2026-11-22; the model I, its checks C)

The owner's request: *"do a realistic sensor faker; all information regarding the sensor, use it top priority"*, with the M64283FP datasheets of his sensor repository ([Mitsubishi-M64282FP-dashcam](https://github.com/Raphael-Boichot/Mitsubishi-M64282FP-dashcam), *Docs and research/Bibliography*): the M64283FP "has a very similar light behaviour as the M64282FP" and its datasheet gives the output against illuminance. The core's old camera filled `$A100-$AEFF` with one synthetic picture whatever the registers, so every boot search took the same path (the reason Hello Kitty's copy of `Cam_ORegSAR_Table_Above`, one of its last two doubts, was never read in a run). `coverage/src/gbcov.c` now has a sensor model, **off by default** (every existing run is unchanged: the stamp sweep reproduces its committed file bit for bit), switched on with `gb_cam_model(1)` (`gbcov.py`: `cam_model`, `cam_scene`, `cam_unit`, `cam_log`).

**The light response (C, read from the datasheet).** The Japanese M64283FP datasheet (Ver. 2.2.3, page 20, 特性曲線: 感度特性, clamp off, 25 °C, infrared-cut filter; Vdd 5 V, 500 kHz, Vref 1.5 V, gain `04h` = 20 dB) plots the output above the black level (mV) against the illuminance at the sensor face (lx) for six exposures. The graph is vector drawing, so `tools/sensor_curve_extract.py` reads every marker exactly (55 points, [`sensor/m64283fp_sensitivity_curve.csv`](../sensor/m64283fp_sensitivity_curve.csv); the Japanese labels come from the PDF text). Examples: 1 ms at 77 lx gives 51 mV, at 741 lx 1,707 mV, and saturates at 2,273 mV; 10 ms at 8.4 lx gives 82 mV; 100 ms at 1.4 lx 138 mV; 1 s is saturated from 1.4 lx. The response depends mostly on illuminance × exposure (within a factor of 2 between the series) and grows slightly faster than linear (log-log slope about 1.1 at low signal, 1.4-1.6 near saturation). The M64282FP datasheet itself gives only the detectable range (1-10,000 lx, halogen) and a 2.0 V peak-to-peak output; its gain table (14-57.5 dB) and edge formulas (P + α(2P − W − E), P + α(4P − N − S − E − W) ...) are used as written.

**The model (per pixel; I where fitted).** `s` = the curve at the pixel's illuminance and the exposure (`C` × 16 / 1,048,576 s), two neighbouring series mixed in log exposure at the same illuminance × exposure, divided by 10 (input-referred, the curve being at 20 dB), plus a dark current `kd t`; the edge kernel of reg 1 / reg 7 on that field; then `V = Vref + O + G q − 28 mV − G w` (`G` linear gain, `w` a dark level below Vref per unit of gain: 9.3 mV in positive mode, 12 + 4α mV H / V edge, 15 + 4α mV 2-D edge), `−0.25 G` more when Z = 00 (no zero-point clamp), noise 2 mV; the MAC-GBD then gives 3 / 2 / 1 / 0 by the three thresholds of the pixel's cell (scale `$55` = 1 V, 19.6). **Fitted on camera 1** (the five boot searches and the twelve factory searches of its bus recordings): `w`, the 28 mV and `kd` = 0.011 V/s; the Z = 00 shift so that the gain probe passes at G = 0 as on every real camera (19.4 table, 18.4). The scene is the illuminance **at the sensor face**. **The lens** (owner, 2026-11-23): focal length 3.5 mm (35 mm equivalent, crop factor about 10), aperture opening **1.78 mm, measured by the owner** (2026-11-23, with a metric ruler on the lens), so f/1.97 and `face = scene x reflectance x transmission / (4 N^2) = scene x reflectance x transmission / 15.46`; **No infrared filter** (owner, 2026-11-23: the camera has none and the sensor is very sensitive to infrared), while the datasheet curve was measured with an infrared-cut filter. The datasheet itself gives the factor under halogen light: its electrical table has S = 10 mV/(lx·ms) without a filter (condition 1: halogen, no infrared filter, gain `04h`), the curve a median 1.4 mV/(lx·ms) with the filter (1.0-1.9 between 100 and 1,000 mV): about **7** (C, both from the datasheet; the curve's light source is not named on page 20 and is taken as halogen, I). Black-body spectra through a typical silicon response and an infrared-cut edge at 650-700 nm give 4.5-9 for halogen (2,856-3,200 K), **2-3 for daylight** (5,500-6,500 K), and white LED or fluorescent light carries almost none (**1**) (I, computed). So the model's scene is the lux the datasheet curve would see: `face = scene x reflectance x 0.9 x infrared factor / 15.46`, `gbcov.face_lux(scene, reflectance=0.18, light='daylight' | 'halogen' | 'incandescent' | 'led' | 'fluorescent')` (18 % grey, the photographic mid-grey; the lens's 90 % is I; objects reflect infrared differently, foliage much more: not modelled). In daylight: a cloudy day at 10,000 lx gives about 260 lx at the face, sunlight at 100,000 lx about 2,600; a room at 300 lx gives about 3 lx under LED light and about 22 under incandescent bulbs.

**Checked against the real camera (C: `tools/sensor_model_check.py`, [`sensor/model_check.txt`](../sensor/model_check.txt)).**

| check | result |
|---|---|
| Boot of the Japanese ROM, camera 1's recorded vector, 0 lx | 58 captures (the real bus: 58); the gain probe passes at G = 0; **all five searches capture for capture the real ones** (`BF 9F A0 B0 A8 A4 A2 A3`, `… A2 A3`, `… A6 A5`, `… AC AA A9`, `… A6 A5`) |
| the same in the player's light (the boot runs in it, owner 2026-11-23; through the lens, 18 % grey) | room at 300 lx, LED (3.1 lx at the face) and incandescent (22 lx): **5 of 5** the same; by a window in daylight, 1,000 lx (26 lx): 4 of 5, the 32 dB search one step lower (`A3` for `A4`); outdoors, overcast, 10,000 lx (262 lx): 0 of 5, offsets one to four steps lower, the 32 dB search far down (`04`); in the sun, 100,000 lx (2,620 lx): three searches lower V (as camera 2's strong-light calibration, 18.13) |
| Factory calibration from the blank save, 0 lx | 163 captures (camera 2 in room light: 164); 8 of 12 offset searches end on camera 1's last capture, 12 of 12 within one step; vector `7E 7D 7E 7C 7D 7E 7D 7E 7C 7C 7C 6A` against camera 1's `7E 7D 7D 80 7D 7C 7D 7B 7C 7B 79 6A` (byte 11 exact; byte 3 is 4 off, byte 10 3) |
| Hello Kitty cold boot | its `Cam_ORegSAR_Table_Above` (`04:48A0`) is read at every boot (5 bytes in the dark, 9 at 1,000 lx), as the real camera does (the step `A0 -> B0` of every real search is an Above step) |

**Where each measurement is made** (C, owner, 2026-11-23). The factory calibration and its sanity check (docs §8) are made in the dark, the lens covered ("the factory calibration MUST be made with lens covered, nothing else"; settled by the experiments of 18.13, camera `CE10245109` calibrated in the dark, in intense light and in varying light); the boot's offset search runs at every power-on in the player's normal light ("no other choice for casual users"). The model agrees: with the lens above it spoils a factory calibration from about 2 lx at the face (about 190 lx in a room at 18 % grey under LED light, about 27 lx under incandescent bulbs: 443 captures, nothing stored), and already lowers its last bytes at 0.5-1 lx (vector bytes 8-11 `76 76 6B 00` / `71 71 53 00`): its 125-500 ms measurements at 20-32 dB saturate in any room light. Its boot, at 0.244 ms, gives the dark results in room light and moves only by a window or outdoors (table above).

**What it settles and what it predicts.** The doubt "an organic read of the Above table needs another light" was the old fake picture's: with the model every boot reads it. Prediction for 19.10 (I, the model): light on the hidden test pixels moves the boot offsets from about 100 lx at the sensor face (about 3,800 lx in daylight with the lens above, 18 % grey), and a few lux at the face already spoil a factory calibration (its 125-500 ms measurements saturate): it must be made with the lens covered (owner). Since 2026-11-29 the model is the core's default (`GBCAM_SENSOR=old` gives the old picture back) and every ROM was run again with it, one recipe for all, the light given as a scene in lux (ROADMAP item 14, docs §13.9); on the way, its negative-image rule for `$A000` bits 2-1 = 00 was restricted to N = 0 (§13.9). The lens and light values (focal length, aperture, transmission, reflectance, infrared factors) are in `sensor/lens_model.csv`, each with its tag and source, and `gbcov.face_lux` reads them from there: the hypotheses (transmission 90 %, the infrared factors) are accepted as working values and edited in that file (owner, 2026-11-23).

### 19.11 Glossary

| term | meaning here |
|---|---|
| MAC-GBD | the camera chip of the cartridge: mapper, SRAM, sensor interface and 2-bit quantiser |
| matrix | the 48 thresholds (16 cells x 3) the MAC-GBD compares each pixel with; flat = all equal |
| pixel test | 12 pixels of the hidden top lines (x 1-3, y 1-4) compared with a flat matrix; pass = at least 9 read black |
| O (offset), Z | reg 0: a voltage added to the pixel output (32 mV steps); Z = 10 in all live and search captures |
| V (Vref) | reg 7: the output node bias, 0.5 V steps; 3 = 1.5 V in normal use |
| G, N, VH, E | reg 1 / reg 7: gain, edge mode and edge ratio |
| register set | one combination of reg 1, reg 7 and reg 0 used together; a live band is one register set plus its exposure range |
| offset search (SAR) | the 8-capture successive approximation that finds O for one register set and one threshold |
| threshold scan | the matrix sweep that finds the threshold between the 8th and 9th pixel: one vector byte |
| calibration vector | 12 stored thresholds, one black reference per register set measured at the factory |
| band | one of the five live register sets, chosen by the exposure |
