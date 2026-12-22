[README](../README.md) · [Section index](index.md)

## 6. Calibration procedure (the `0x04FF2`/`0x11FF2` question)

> **For an overview** of the whole mechanism (what the vector holds, how the boot and the live view use it, why it exists) read §19 first; this section is the SRAM side in detail.

> **Note (SRAM rewrite, see §3.3 and §11.3)**: `0x04FF2` and `0x11FF2` are not a separate reserved "calibration area" — they are the
> unused tail bytes of photo slots 3 and 16. The complete record is `1B 13` + the 12-byte vector + the 2 checksum bytes at
> `0x04FF0-0x04FFF`, echoed (without `1B 13`) at `0x11FF2-0x11FFF`. `1B 13` (27 and 19) are fast calibration sanity check tolerances that only the hidden
> fast calibration sanity check reads (§3.3). Everything below about the checksum algorithm, validation logic and repair paths is unaffected.

Fully traced, bank 0x0A, JP addresses (labels are in the shipped `.sym`):

**`Cam_Calib_ValidityCheck` → `Cam_Calib_ReadPrimaryCopy`** computes a checksum over the 12-byte vector at
SRAM flat `0x04FF2-0x04FFD`:
```
b = sum(bytes) ; c = xor(bytes)      (12 bytes)
b += 0x0D ; c += 0x23                   (fixed seed constants)
valid = (b == byte[12]) and (c == byte[13])     ; i.e. bytes 0x04FFE/0x04FFF
```
Result flag → `0xff8a`. Then **`Cam_Calib_EchoCompare`** does the *identical* computation on the
echo copy at `0x11FF2-0x11FFD` (checksum at `0x11FFE/0x11FFF`), result → `0xff8d`.

Decision logic (re-read from the code, `0a:0x45C9-0x46B6`; `0xFF8A` = primary valid, `0xFF8B/0xFF8C` and `0xFF8D/0xFF8E` = the stored checksum bytes of primary and echo):

| Primary | Echo | What the code does | Result in `A` |
|---|---|---|---|
| valid | valid, same checksum bytes | loads the primary into WRAM `0xD5B5`; **no write** | `0` |
| valid | invalid | `Cam_Calib_RepairPaths`: loads the primary, writes it **and its checksum bytes** to the echo (`0xBFF2`, RAM bank 8) | `0` |
| invalid | valid | `jr_00a_46b7`: loads the echo, writes it to the primary (`0xAFF2`, RAM bank 2) | `0` |
| valid | valid, checksum bytes **differ** (so the data differ) | **no repair**: falls to the default-vector path | `0xFF` |
| invalid | invalid | **no repair**: falls to the default-vector path | `0xFF` |

(The only caller of `Cam_Calib_RepairPaths` is the "primary valid, echo invalid" branch at `0x467D`; "both invalid" and "both valid but different" do not trigger it. This differs from the primary-wins rule of the settings/tag blocks, §3.5: the calibration pair is never "resolved" when the two copies disagree.)

When `A != 0` (`Cam_Calib_ValidityCheck`'s first branch), the code writes a **fixed default vector** `7E 7F 7F 7F 7E 7D 7E 7E 7D 7E 7D 6A` directly into `0xD5B5-0xD5C0` (the WRAM working copy) before calling the loader. It is a hard-coded fallback, computed from nothing, and **it is never written back to SRAM**: the `00`-filled calibration record of the battery-loss save `2021-05-19_2` (two boots after the battery change, §3.8) is still `00` today, which is exactly what this path predicts. These 12 bytes are what a "pretend nothing was ever calibrated" SRAM produces.

### The write-back side — now fully traced

`Cam_Calib_CopyFromSram` (`0A:46CF`) / `Cam_Calib_CopyToSram` (`0A:46E1`) are a generic pair, not calibration-specific:

```
Cam_Calib_CopyFromSram (LOAD 12+2 bytes FROM [hl] INTO WRAM):
    de = 0xd5b5 ; repeat 12×: [de++] = [hl++]        ; the 12 data bytes
    0xff8b = [hl++] ; 0xff8c = [hl++]                  ; the 2 checksum bytes

Cam_Calib_CopyToSram (STORE WRAM back TO [hl], SRAM-write-enabled):
    [0x0000] = 0x0A                                    ; enable SRAM writes (the MBC "RAM enable" register)
    de = 0xd5b5 ; repeat 12×: [hl++] = [de++]
    [hl++] = 0xff8b ; [hl] = 0xff8c                     ; re-use the SAME checksum bytes, not recomputed
    [0x0000] = 0x00                                     ; disable SRAM writes again
```

`Cam_Calib_RepairPaths` = "primary good → overwrite echo": select bank 2, `Cam_Calib_CopyFromSram` from
`0xAFF2` (loads primary into WRAM); select bank 8, `Cam_Calib_CopyToSram` to `0xBFF2` (writes WRAM to echo).
The mirror-image routine (`jr_00a_46b7`, "echo good → overwrite primary") does the same thing with
the two banks swapped. Either way the **surviving copy's checksum bytes get copied verbatim**,
which is correct — the checksum only depends on the 12 data bytes, and those didn't change.

### The factory calibration / re-measure gate

`Cam_Calib_Loader` (`0A:46FD-4723`), called after validation/repair succeeds, tests the 12 bytes of the **primary** copy (bank 2, `0xAFF2-0xAFFD`) against `0xAA`: if any byte differs it jumps at once to `Cam_Calib_BootMeasureSeq` (`0A:4724`); only if the primary is blank is the echo (bank 8, `0xBFF2`) tested, and only if **both** copies are twelve `0xAA` does the loader return `A = 0xFF`. The caller (`Cam_BootSelfTest_Entry`, `0A:6A52`) then goes to `0A:6B73`: **STORE PLEASE WAIT** and the factory calibration (`Cam_FullCalibration`, `0A:4947`: 12 offset searches and 12 threshold scans, then the commit of the 12-byte vector to both SRAM copies, §18.5), after which the camera stays on that screen (`jr` loop at `0A:6BDB`) until the power is cycled. In every other case (a valid record, a record repaired from its echo, an invalid record replaced by the default vector in WRAM only) the boot **re-measures**: gain probe and five offset searches against the stored reference bytes (§18.4). Checked in BGB: both copies `0xAA` → the factory calibration (STORE PLEASE WAIT) and 537 captures, an SRAM of `0xFF` bytes → 111 captures, i.e. the normal boot (C).


So twelve `0xAA` in both copies is the "this camera has never been calibrated" sentinel (`0xAA` is also the general "blank slot" marker elsewhere in SRAM). Every other cold boot re-trims the sensor **offsets** against the stored reference bytes: the reference levels themselves change only when the vector is rewritten by a calibration. So the camera adapts its offsets at every start but is not re-calibrated at every start (the 5 offset searches and the gain probe are what the bus recording of a normal boot shows, §18.4).

### The calibration vector — complete byte-by-byte mapping

Traced by reading all three branches of `Cam_ExposureBandSelect`. The coarse gain search tries REG1 = 0, 1, 2 in sequence (stopping at the first
that produces a usable test capture); whichever wins picks **three** bytes out of the vector as
the reference bytes of the first three boot offset searches (`0xd5cb`,`0xd5cc`,`0xd5cd`, §18.4):

| Winning gain | `0xd5cb` ← | `0xd5cc` ← | `0xd5cd` ← |
|---|---|---|---|
| 0 | `0xd5b5` (byte 0) | `0xd5b9` (byte 4) | `0xd5bd` (byte 8) |
| 1 | `0xd5b6` (byte 1) | `0xd5ba` (byte 5) | `0xd5bd` (byte 8) |
| 2 | `0xd5b7` (byte 2) | `0xd5bb` (byte 6) | `0xd5be` (byte 9) |
| (fallback/"3") | `0xd5b8` (byte 3) | `0xd5bc` (byte 7) | `0xd5be` (byte 9) |

So the 12-byte vector is really a **3×4 grid** (one row of 4 per "target slot", read down columns
by gain index), with gains 0↔1 sharing their third-slot target and gains 2↔3 sharing theirs:

```
       gain=0   gain=1   gain=2   gain=3(fallback)
slot A: 0x04FF2   0x04FF3   0x04FF4   0x04FF5      <- 0xd5cb, "primary" target
slot B: 0x04FF6   0x04FF7   0x04FF8   0x04FF9      <- 0xd5cc, "secondary" target
slot C: 0x04FFA (shared 0&1)   0x04FFB (shared 2&3)    <- 0xd5cd, "tertiary" target
```

These three chosen bytes (`0xd5cb/cc/cd`) are **not** targets of the auto-exposure loop (the live loop never reads the vector, §10 and §18.6). They are the **flat matrix bytes of boot offset searches 1-3**: `Cam_Calib_BootMeasureSeq` fills the sensor matrix `0xA006-0xA035` with `0xD5CB`, `0xD5CC`, `0xD5CD`, then `0xD5BF` and `0xD5C0`, and for each runs the offset search `0A:4B6A`, which finds the sensor offset O (register 0) at which the pixel test flips at that level; the five (V, O) pairs go to `0xD5C1-0xD5CA` and become the registers of the five live register sets (§18.4). So **none of the 12 bytes is a register value**: each is (I) the **black-level reference of one sensor mode**, measured at the factory with the threshold scan `Cam_ThresholdConverge` at the offset found for that mode. The slot map (§18.5): slots 0-3 = horizontal-edge mode, E = 0, gain index 0-3; slots 4-10 = horizontal-edge mode, E = 2, gain index 0, 1, 2, 3, 4, 5, 8; slot 11 = positive image, gain index 10. For a winning gain G the table above picks slot G, slot 4+G and slot 8 (G = 0, 1) or 9 (G = 2, 3), which are the slots measured in the very mode (reg 1, reg 7) that boot searches 1-3 run in.

`0x04FFC`/`0x04FFD` (GAIN8 and GAINA on the sanity-check screen, `0xd5bf`/`0xd5c0` = slots 10 and 11, gain index 8 and 10) are consumed twice: by the fast calibration sanity check (`0a:0x455A-0x45C8`), which re-measures the whole vector and compares these two with `0xAFFC`/`0xAFFD`, accepting a difference up to `0xAFF0` (= `0x1B`) and `0xAFF1` (= `0x13`) respectively (§3.3; `0xFF91` = 0 → "OK"), and as the matrix bytes of boot searches 4 and 5.

The factory calibration has **twelve** points (§18.5): `Cam_FullCalibration` (`0a:4947`) runs `Cam_FactoryMeasure1` (12 offset searches at reg 1 = `0x20 0x21 0x22 0x23`, `0xE0 0xE1 0xE2 0xE3`, `0xE4`, `0xE5`, `0xE8`, `0x0A`, exposure `0x0030 / 0x0900 / 0x2000 / 0x3200 / 0x8000`, flat matrix `0x80`; V goes to `0xd59d-0xd5a8`, O to `0xd5a9-0xd5b4`), then `Cam_FactoryMeasure2` (12 threshold scans at C = `0x0010`; **their 12 results are the 12 bytes of the vector**: that is how the sweep becomes the vector), then `Cam_CommitVectorToSRAM` (`0a:0x4F58`), which copies the 12 bytes at WRAM `0xD5B5` to `0xAFF2` (RAM bank 2, slot 3) and `0xBFF2` (RAM bank 8, slot 16), each followed by `Σ+0x0D` and `XOR+0x23` (§3.3). A bus-analyser recording of this routine on a real unit (172 register loads) is decoded in §18.5.

### Where exactly is the checksum — unambiguous diagram

```
SRAM flat address:  04FF2 04FF3 04FF4 04FF5 04FF6 04FF7 04FF8 04FF9 04FFA 04FFB 04FFC 04FFD | 04FFE 04FFF
                    └──────────────────────── 12 data bytes ─────────────────────────────┘   └ checksum ┘
                                                                                                 (sum+13, xor+35)

SRAM flat address:  11FF2 ................................................................ 11FFD | 11FFE 11FFF
                    └──────────────────────── echo of the same 12 bytes ─────────────────┘   └ checksum ┘
```
Checksum algorithm (identical for both copies):
```
sum = 0 ; xor = 0
for each of the 12 data bytes b:
    sum = (sum + b) & 0xFF
    xor = (xor ^ b) & 0xFF
expected_byte1 = (sum + 0x0D) & 0xFF      # compared against 04FFE / 11FFE
expected_byte2 = (xor + 0x23) & 0xFF      # compared against 04FFF / 11FFF
```
This is a different, simpler algorithm than the image-tag checksum documented in the
Inject-pictures README — two independent checksum schemes coexist in this SRAM, one for photo
slots and this one specifically for the calibration vector.

---
