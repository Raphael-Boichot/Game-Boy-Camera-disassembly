[README](../README.md) · [Section index](index.md)

## 18. The sensor registers: what the ROM sends, and what the camera does at boot, in calibration and in normal use

> **A readable walk-through of this section** (registers, offset search, calibration vector, auto-exposure, what the calibration is for) is §19; this section holds the evidence.

> **Where this comes from.** Four sources. Tags as everywhere: **C** = traced in the ROM and reproduced (bus recording and/or BGB), **I** = inferred, **?** = not established. Tools and data: 18.10.
>
> 1. **Three register-load recordings**, made with a bus analyser hooked on the M64282FP wires of a real camera: `Search_for_sensor_at_boot.xlsx` ("at boot"), `Calibration_procedure.xlsx` ("during sensor calibration") and `Exposure_strategy_regular_camera_volts.xlsx` ("normal use").
>    * The first two also carry an identical extra sheet `print` (859 more register loads, see 18.9).
>    * One row = one capture = the eight sensor registers as the sensor received them.
>    * The workbooks are copied from the sensor repository into `sensor/recordings/camera1_2024/`, with the other recordings of §18.13 (`sensor/recordings/README.md`). Their decoded rows are `sensor/{boot,calibration,live}_rows.csv`, rebuilt byte for byte by `tools/jp/sensor_decode.py`.
> 2. **The Mitsubishi M64282FP datasheet** (ver. 1.1E, §11), read against the recordings (18.8).
> 3. **The Japanese ROM:** bank `0x0A` (sensor driver) and the two capture starts in bank 6.
> 4. **BGB**, which emulates the MAC-GBD with a **fake sensor**: a made-up picture that does not behave like a sensor.
>    * At fixed registers and matrix the pixel sum drifts from frame to frame: 3,168, 3,087, 2,967, 2,823 at the same exposure and register set.
>    * With gain index 3 the sum rose from 3,478 to 4,311 while the exposure grew from `0x066F` to `0x0954`. A real sensor gives a smaller sum for a longer exposure.
>    * So the code path, the order of the registers and every constant can be compared with the real bus. The pixel-dependent decisions (which gain wins, where the search stops, how long a scan lasts) cannot, and they differ.

### 18.1 The three phases in a few lines

* **Boot (C).** `Cam_BootSelfTest_Entry` (`0A:6A52`) reads the held keys, then calls two far stubs: `0A:7D04` (= `Cam_Calib_ValidityCheck`, §6: SRAM calibration vector → WRAM, no sensor traffic, then `Cam_Calib_Loader` → `Cam_Calib_BootMeasureSeq`) and `0A:7D10` (= `Cam_LiveInit`). On the bus this is **58 register loads**: one *gain probe* (9 captures), five *offset searches* (8 captures each: the five modes the live view will use), and a second gain probe (9). Nothing is taken from the image except 12 pixels per capture.
* **Calibration (C), first start of a camera whose SRAM vector is blank (twelve `0xAA` in both copies).** The factory calibration starts (`STORE PLEASE WAIT` on screen) and `Cam_FullCalibration` (`0A:4947`) runs in two phases:
  1. 12 offset/bias searches at 12 gain/mode points, with long exposures (`Cam_FactoryMeasure1`, 96 captures).
  2. 12 *threshold scans* at one short exposure (`Cam_FactoryMeasure2` + `Cam_ThresholdConverge`, 76 captures on the real unit). Their 12 results are the 12 bytes of the calibration vector, written with their two checksums to the two SRAM copies (`Cam_CommitVectorToSRAM`).

  The camera then stays on that screen (an endless `jr` at `0A:6BDB`) until the power is cycled. The fast calibration sanity check (hold everything except B at power-on) runs **the same two measurement routines but does not store anything**: it compares two of the 12 results with the stored ones (18.5).
* **Normal use (C).** `Cam_LiveInit` loads the first live registers (2-D edge enhancement at 50 %, gain index 4 or 5, exposure `0x1000` = 62.5 ms (datasheet: 65.5 ms), offset found at boot). After that, each live frame: the CPU sums the 2-bit pixel values of a sparse, centre-weighted sample of the frame (168 tile-row reads, §10-B), divides by the BRIGHTNESS setpoint (`0xD59A`, default 84) to get a level 0-159, and nudges the 16-bit exposure by `e >> s` up or down (`s` from a 160-byte table). When the exposure leaves its range the camera changes **register set** (a coherent set of N, VH, G, V, O): five register sets from G = 0 H-edge at 0.24 ms (datasheet: 0.26 ms) to G = 10 positive image at 1.00 s (datasheet: 1.05 s). 207 of 207 register loads of the real live recording and 2,377 of 2,377 live steps in BGB (11 scenarios) obey this rule.

The user-visible menus change none of the sensor registers directly: BRIGHTNESS moves the setpoint `0xD59A`, CONTRAST selects the dither-table row `0xD59B`, the option cross selects the dither variant `0xD59C` (18.7).

### 18.2 What the ROM writes, and the datasheet names

The ROM never talks to the sensor directly. It writes the **MAC-GBD** registers at `0xA000-0xA035` (RAM bank `0x10`), and the MAC-GBD sends the eight sensor registers itself. Of the eight, the ROM supplies five; **P, M and X (sensor registers 4-6) are sent by the MAC-GBD, not written by the ROM**; they have the same value on every row of the three recordings (58 + 172 + 208 rows): `P = 0x01, M = 0x00, X = 0x01` (the datasheet's typical "1-D filtering kernel" row, §11.6.10). The ROM does influence P and M through bits 2-1 of `0xA000`, which it sets to 01 at every capture start (see "`0xA000` bits" below). Column "workbook column(s)" is the heading in the left columns of the workbooks.

| ROM address | sensor register (bus address) | datasheet symbols | workbook column(s) | WRAM shadow | ROM usage |
|---|---|---|---|---|---|
| `0xA001` | reg 1 (`001`) | `N VH1 VH0 G4-G0` | Edge Exclusive / Edge Operation / Analog output gain | `0xD595` | register set id: `0x20 \| G` (H-edge), `0xE0 \| G` (2-D edge), `0x0A` (positive); G = gain index |
| `0xA002` | reg 2 (`010`) | `C17-C10` ("C1") | Exposure Time A | `0xD596` | exposure, high byte |
| `0xA003` | reg 3 (`011`) | `C07-C00` ("C0") | Exposure Time B | `0xD597` | exposure, low byte |
| `0xA004` | reg 7 (`111`) | `E3-E0 I V2-V0` | Edge Enhancement Ratio / Invert / Output node bias voltage | `0xD598` | E (0 or 2), I = 0, V = Vref index |
| `0xA005` | reg 0 (`000`) | `Z1 Z0 O5-O0` | Zero Point Calibration / Output Ref Voltage | `0xD599` | `0x80 \| O` = Z = 10 (calibration for a positive signal) and offset O; `O` alone (Z = 00) in the last capture of each gain trial of the gain probe |
| not written | reg 4, 5, 6 | `P7-0`, `M7-0`, `X7-0` | (not in the left columns) | - | `01 / 00 / 01` on every row: sent by the MAC-GBD; P and M follow bits 2-1 of `0xA000` (= 01, set by the ROM), X = 01 in all 21 rows of both datasheet tables (§11.6.10, §11.6.11), so a fixed value; P = X = 01 on all 438 recorded rows. The M64283FP datasheet (another sensor) says that only X0 = 1, X1 = X2 = X3 = 0 is effective (§18.8) (I) |
| `0xA000` | (MAC-GBD control) | - | - | `0xD594` (= 2) | start: `0xD594 \| 1` = `0x03` written, then **bit 0** (busy) is polled until it clears (the capture is done); bit 1 = 1 is never tested; bits 2-1 select P and M (below) |
| `0xA006-0xA035` | (MAC-GBD matrix, not on the sensor bus) | - | - | `0xD583-0xD586` anchors | 16 cells × 3 thresholds: the 2-bit quantiser of the pixels |

Bus order of the eight registers in the workbooks: `001, 010, 011, 100, 101, 110, 111, 000`. The README's older "REGn" names (§2, §6, §10) are **cartridge indices** (`0xA00n`), not sensor register numbers: REG1 = `0xA001` = sensor reg 1, REG2/REG3 = `0xA002/0xA003` = C1/C0, REG4 = `0xA004` = sensor reg **7**, REG5 = `0xA005` = sensor reg **0**. 
**`0xA000` bits (C for what the ROM does, I for what the hardware does).**

* **Writes.** The ROM writes `0xD594 | 1` = `0x03` at every capture start. `0xD594` = `0x02` is stored once (`0A:4745` and `0A:4864`), and **4,374 of 4,374** writes of `0xA000` in the 14 BGB logs are `0x03`.
* **Reads.** The ROM polls **bit 0** (`bit 0,a` / `bit 0,[hl]` at all 12 poll sites, `sensor/register_sites.csv`). Bit 0 = the capture is running (busy); the MAC-GBD clears it when the sensor data have been read out. **Bit 1 is never tested by the ROM.**
* **BGB.** The value read back is `0x03` while busy and `0x02` afterwards (409,590 + 111 reads in one boot): only bit 0 changes, bit 1 stays as written.
* **Pan Docs** (Game Boy Camera, `A000`) says bits 2-1 are readable and writable and "affect the value written to registers 4, 5 and 6". Its emulator code maps `(A000 >> 1) & 3` = 01 to `P = 01, M = 00`, which is what every recorded row shows (it does not describe X).
* **The datasheet.** The three cases are the three simple rows of the table §11.6.11:
  * bits 2-1 = 00 → *Neg.* P = 00, M = 01;
  * 01 → *Posi.* P = 01, M = 00;
  * 1x → *V (PM)* P = 01, M = 02.

  X = 01 in all of them, so X looks hard-wired and only P and M are selected; the M64283FP datasheet states that X is fixed this way (§18.8) (I).
* So the data are consistent with bit 1 being a **configuration bit set by the ROM** (a P/M selector), not a status flag. The prototype's source clears it exactly for the modes where N = 1 makes the sensor ignore P and M (18.14).
* **A reading** says that bit 1 tells whether the sensor is sending data or busy, and that the MAC-GBD writes it. That fits bit **0** and what the ROM polls. The ROM does not support it for bit 1, but cannot exclude that the real MAC-GBD also changes bit 1, because it never reads it.
* **Settled by AntonioND's hardware reverse-engineering** (C, an outside hardware measurement): `gb_camera_doc_v1_1_1.pdf` of github.com/AntonioND/gbcam-rev-engineer, section 2.2.1 and the register 4-6 table of section 3.1.3, measured on a real cartridge with an Arduino reader.
  * Only the low 3 bits of `0xA000` are readable. Bit 0 starts the capture and reads 1 while the hardware works.
  * **Bits 1 and 2 only select the values the MAC-GBD writes to sensor registers 4, 5 and 6** (P, M, X): `[A000]` = 1 (`001`) gives P = 00, M = 01, X = 01 (negative); 3 (`011`) gives P = 01, M = 00, X = 01 (positive, "the value the GB Camera ROM uses"); 5 and 7 give P = 01, M = 02 (edge detection).
  * So bit 1 is a configuration bit written by the ROM, not a status bit. No bus test is needed.
* **Write sites.** Every static write site of the Japanese ROM is listed in `sensor/register_sites.csv`: 164 sites, that is 39 `0xA001`, 17 `0xA002`, 17 `0xA003`, 41 `0xA004`, 27 `0xA005`, 11 `0xA000` writes and 12 busy-bit reads.
  * The 12 reads: 9 in bank `0x0A`, and `06:5F82`, `06:5FEB`, `09:5F54` through `ld hl,$A000 ; bit 0,[hl]`.
  * The only `0xA000` writes outside bank `0x0A` are the two capture starts `06:5F7C` and `06:5FAB`.
  * The wait at `09:5F4B` selects RAM bank `0x10` and polls bit 0; no direct caller was found by byte pattern (?).

**Conversions** (datasheet §11.6, checked against the recordings; all `Z = 10`, `I = 0`, `P/M/X = 01/00/01` on every row):

| field | rule | ROM values seen |
|---|---|---|
| exposure | `(C1·256 + C0) × 15.26 µs`: one step = 16 PHI clocks of the cartridge (1,048,576 Hz; Pan Docs, Game Boy Camera), so C1 step 3.906 ms and C0 step 15.26 µs. The datasheet's nominal step is 16 µs (C1 4.096 ms, C0 16 µs); both values are given below and elsewhere, the camera's first | `0x0010` = 0.244 ms (datasheet: 0.256 ms) (boot, calibration, register set 0 floor); `0x0030` = 0.732 ms (datasheet: 0.768 ms); `0x1000` = 62.5 ms (datasheet: 65.5 ms) (first live value); `0xFFFF` = 1,000.0 ms (datasheet: 1,048.6 ms) |
| O (offset) | 6-bit sign-magnitude, 32 mV per step: `0x20` = 0 V, `0x3F` = +0.99 V; `0x00` = 0 V, `0x1F` = −0.99 V | `0x3F` / `0x1F` (search ends), `0x20` (search start), `0x22`-`0x29` (live) |
| V (Vref) | `V × 0.5 V` (0.0 … 3.5 V) | 5 (2.5 V) in the gain probe, 3 (1.5 V) in everything else on the real unit |
| G | 14.0 dB (G = 0), 15.5, 17.0, 18.5, 20.0 (G = 4), 21.5 (G = 5), 23.0, 24.5, 26.0 (G = 8), 29.0, 32.0 (G = `0x0A`); +6 dB with G4 | G = 0-3 (index chosen at boot), 4 or 5, 8, `0x0A`; G4 never set |
| E | α = 50 % (E = 0), 75, 100 % (E = 2), 125, 200, 300, 400, 500 %; E3 = 1 would be edge *extraction* | E = 0 in live view, E = 2 in some boot/calibration points; E3 never set |
| N, VH | N = 1 forces P and M to the vertical kernel and ignores them; VH = 01 horizontal, 10 vertical, 11 2-D edge mode | register set 0: N = 0, VH = 01; register sets 1-3: N = 1, VH = 11; register set 4 and the gain probe: N = 0, VH = 00 |

### 18.3 The primitives (C)

**One capture.** The ROM writes the five registers, optionally refills the 48-byte matrix (`0xA006-0xA035`) with one flat value, writes `0x03` to `0xA000` and polls bit 0. The MAC-GBD then sends the 8 × 8 bits to the sensor (bus recordings: one row per capture).

**The pixel test `Cam_PixelTestHelper` (`0A:4C30`).** Looks at 12 pixels of the capture just taken, in the first tile row of the 128 × 128 frame (RAM bank 0 `0xA000-0xAFFF`; the 112-line photo is `0xA100-0xAEFF`, so these are among the 8 lines above it that the photo does not use; BGB confirms the frame location): the four bytes at `[DE], [DE+2], [DE+4], [DE+6]` with `DE = 0xA002` (tile 0, rows 1-4, plane 0), columns 1, 2, 3 (bits 6, 5, 4) of each byte; `DE = 0xA082` (tile 8) in `Cam_FactoryMeasure1`. It counts the set bits and returns **A = 1 when the count ≥ H** (H = 9 in the searches, 8 in the second scan of `Cam_ThresholdConverge`) else 0. Two details: it is **12 pixels, not 4 × 4** (the test of bit 3 is jumped over at `0A:4C51`, so only bits 6-4 count), and the pixel data it reads are the **MAC-GBD's 2-bit result for the flat matrix** (all cells equal), so the test asks "does this pixel's analog value sit below the flat threshold": a one-bit comparator read-out of the sensor signal.

![The 128 x 128 raw frame by increasing SRAM address: the calibration pixels (A, B), the exposure metering reads, the shown area and the saturated lines 123-128](../sensor/pixel_map_128x128.png)

*Figure (C for the positions; `tools/jp/sensor_pixel_map.py`, the metering addresses come from the ROM bytes).* The 12 + 12 test pixels sit in lines 1-4 of tiles 0 and 8 (`0xA002-0xA008`, `0xA082-0xA088`), the 168 metering reads between lines 24 and 103, the photo is lines 8-119 (`0xA100-0xAEFF`). The saturated lines 123-128 (counted from 1, y 122-127 from 0, bytes +4 to +15 of the 16 tiles of tile row 15) are measured on one frame of a real camera (§9, C for that frame): neither the pixel test nor the metering reads them.

**Offset/bias search `Cam_ORegister_SAR_Search` (`0A:4B6A`).** Finds, for the current N, VH, G, E, C, V and matrix, the offset O at which the pixel test flips (successive approximation, plus a coarse Vref step if O alone cannot reach):
1. `reg0 = 0xBF` (Z = 10, O = **+1 V**); capture; pixel test. **Pass** (≥ 9 pixels still below the threshold even with the maximum lift): V += 1 (reg 7 low bits, up to 7) and repeat, then go to 3. **Fail:** go to 2.
2. `reg0 = 0x9F` (O = **−1 V**); capture; test. **Fail** (still above the threshold with the lowest offset): V −= 1 (down to 1) and repeat. **Pass:** go to 3.
3. Six captures that follow the two tables at `0A:7BA0` ("Above", used when the test passed) and `0A:7BE0` ("Below"): start at `reg0 = 0xA0` (O = 0), next `reg0` = `Above[reg0 & 0x3F]` after a pass, `Below[reg0 & 0x3F]` after a fail; the table lookup after the sixth capture is the result. They are a sign-magnitude binary search: steps of 16, 8, 4, 2, 1 LSB (0.51 V … 32 mV) around zero. The result is written to reg 0 and `0xD599`; `V` stays in `0xD598 & 7`.

So each search is 8 captures when V does not move (`0xBF, 0x9F, 0xA0, 0xB0/0x90, …`). **On the real unit V never moved** in the recordings of 18.4-18.6 (it does move when the factory calibration runs under a strong light, 18.13) (reg 7 is constant inside every search of all three recordings), so what is visible on the bus is the offset search only. **Check (C):** every table-driven step of the real recordings is one of `Above[O]` / `Below[O]`: **35 / 35** at boot, **60 / 60** in calibration; BGB 55 / 55 (boot), 60 / 60 (blank record: calibration), 60 / 60 (fast calibration sanity check), 55 / 55 (boot with `0xFF` keys) (`sensor_sar_check.py`; `sensor/sar_check_real.txt`). The pass/fail decisions themselves are not on the bus, so the result of a search is only known to be one of two table entries (see the boot / live cross-check in 18.5).

**Threshold scan `Cam_ThresholdConverge` (`0A:4E44`).** Registers fixed; the flat matrix value `t` runs from `0x80`: if the test (H = 9) fails at `0x80`, `t` goes up one per capture until it passes, then down until the test with H = 8 fails; if it passes at `0x80`, `t` goes down until the H = 9 test fails, then further down until the H = 8 test fails. The result `(t₁ + t₂) / 2` is the flat threshold between the 8th and 9th of the 12 pixels (the "8.5th order statistic" of the 12 analog values). The bus shows it as **N identical register rows** (the matrix is not on the sensor bus). **Check (C):** in BGB, for a result below `0x80`, `N = 0x81 − result` to within 1 on 11 of 11 runs (`sensor_tc_check.py --bgb`).

### 18.4 Phase 1: boot (C), on the real unit and in BGB

Sequence on the bus (real recording, 58 rows, `sensor/boot_rows.csv`; P/M/X = 01/00/01, C = `0x0010` on every row):

| rows | ROM routine | reg 1 | reg 7 | what it is in datasheet terms |
|---|---|---|---|---|
| 0-8 | `Cam_ExposureBandSelect` (`0A:4859`), gain index G = 0 | `0x00` (N = 0, VH = 00, G = 0) | `0x05` (E = 0, I = 0, **V = 5 = 2.5 V**) | positive image, no edge operation, G = 0, 0.244 ms (datasheet: 0.256 ms). Eight search captures (`0xBF 0x9F 0xA0 0xB0 0xA8 0xA4 0xA2 0xA3`), then a ninth with **Z = 00** and the found O (`0x23`) and a flat matrix `0x80`: the pixel test (H = 9) decides whether this gain is usable. It passed at the first gain here. |
| 9-16 | `Cam_Calib_BootMeasureSeq` (`0A:4724`), search 1 | `0x20` (N = 0, **VH = 01**, G = D588 = 0) | `0x03` (E = 0, V = 3) | **H-edge enhancement 50 %** (register set 0 mode), matrix = reference byte `0xD5CB` |
| 17-24 | search 2 | `0x20` | `0x23` (**E = 2 = 100 %**) | H-edge enhancement 100 %, matrix `0xD5CC` |
| 25-32 | search 3 | `0x24` (G = D589 = 4) | `0x23` | H-edge 100 %, G = 4, matrix `0xD5CD` |
| 33-40 | search 4 | `0x28` (G = 8) | `0x23` | H-edge 100 %, G = 8, matrix `0xD5BF` |
| 41-48 | search 5 | `0x0A` (N = 0, VH = 00, **G = 10**) | `0x03` | positive image, no edge operation, matrix `0xD5C0` |
| 49-57 | `Cam_LiveInit` → `Cam_ExposureBandSelect` again | `0x00` | `0x05` | same 9 captures as rows 0-8 |

What each step does:
* The **gain probe** tries G = 0, 1, 2 (`0xD587`) and keeps the first for which the test passes at Z = 00 with the O just found. If none passes, G = 3 is kept (`0xD588` = winner).
  * It then sets `0xD589` = 4 when the winner is 0 or 1, and 5 when it is 2 or 3 (the gain index of the second register set). It copies three bytes of the calibration vector into `0xD5CB-0xD5CD` (table in §6).
  * **I:** it compensates the unit-to-unit spread of the sensor's dark level/gain by choosing among the four lowest gain steps (G = 0, 1, 2, 3).
  * The real unit passed at G = 0 (both probes), so its group is `reg1 = 0x00`.
  * BGB's fake picture never passes, so BGB walks G = 0, 1, 2 (with Vref moving, see the quirk below) and ends on G = 3 (`0xD588` = 3, `0xD589` = 5). Its later groups are `0x23, 0x23, 0x25, 0x28, 0x0A` instead of `0x20, 0x20, 0x24, 0x28, 0x0A`: same constants, different decisions.
* **The matrix bytes `0xD5` and `0x80` are voltages (settled).**
  * The developers' own source, left in the prototype ROM, gives the scale of the matrix: `GET_OFFSET`, `1E:7147`: `LD B,0x55 ;閾値を55H(1V)に設定する`, "set the threshold to 0x55 (1 V)". So `0x55` = 1 V, one unit is 1/85 V and `0xFF` is 3 V (C, the comment).
  * Then `0xD5` (213) is 2.5 V, the Vref the probe sets (`reg 7` = `0x05`: V = 5 × 0.5 V), and `0x80` (128) is 1.5 V, the Vref of every other capture (V = 3).
  * The stored references fit the same scale: `0x7D`-`0x7E` ≈ 1.47-1.48 V, the dark level held at Vref = 1.5 V by Z = 10 (C, arithmetic).
  * So the first search of each gain trial puts the dark output on the threshold at Vref itself (Z = 10, threshold 2.5 V = Vref).
  * The test capture (Z = 00, threshold `0x80`) then asks whether, without the zero-point clamp, at least 9 of the 12 test pixels fall below 1.5 V, i.e. more than `0xD5 − 0x80 = 0x55` = 1 V under Vref: the same 1 V as the prototype's comment.
  * The probe keeps the lowest gain whose output passes that 1 V test (I for the purpose; C for the values).
* The **five searches** are run with the matrix filled with one of the five reference bytes of the calibration vector (the *threshold at which a black frame flips* for that mode, see 18.5) so each search finds the **offset O that puts the black level at the stored reference** for that mode. Their results are kept in `0xD5C1-0xD5C5` (V = `0xD598 & 7`) and `0xD5C6-0xD5CA` (O = `0xD599 & 0x7F`), one pair per live **register set**: search 1 → register set 0, 2 → register set 1, 3 → register set 2, 4 → register set 3, 5 → register set 4 (the register-set switch code reads exactly these pairs: `0A:4155/415E`, `40D7/40E0`, `4254/425D`, `4199/41A2`, `4222/422B`). Searches 2-4 use the **H-edge mode with E = 2** although register sets 1-3 will run in 2-D edge mode with E = 0: **I:** the search exposure (0.244 ms; datasheet: 0.256 ms) is below the datasheet's 0.768 ms minimum for vertical / 2-D edge modes (§11.6.6), so the nearest allowed mode is used as a proxy.
* `Cam_LiveInit` (`0A:50AA`) runs the gain probe once more, then loads the first live registers (18.6).
* **What can happen at boot (all traced; "B" = also run in BGB):** keys held `0xFD` (all but B) → the fast calibration sanity check (`0A:6A7B`: `Cam_CalibSanityCheck_Measure` `0A:455A` via the stub `0A:7CE0`; it measures and compares, 18.5; B: 537 captures, no SRAM write); both SRAM copies = twelve `0xAA` → `Cam_Calib_Loader` returns `0xFF` → `0A:6B73` = the factory calibration (`STORE PLEASE WAIT`), with commit (18.5; B: 537 captures); anything else (valid record, one valid copy repaired from the other, an invalid record replaced by the default vector `7E 7F 7F 7F 7E 7D 7E 7E 7D 7E 7D 6A` in WRAM only) → the boot measurement above (B: 111 captures; an SRAM of `0xFF` bytes gives the same 111: **only the all-`0xAA` pattern triggers calibration, not every invalid record**). The path `cp $FF` at `0A:6A59` (also `0A:6B73`) is not reachable with BGB's demo input `0xFF`: the ROM reads `0xFFA1 = 0` at `0A:6A54` for that input (and `0xFD` / `0xFB` are read correctly), so BGB cannot force it from the keys; the core can (C: all keys held at power-on run `Cam_FactoryCalibration`, §8).
* **A ROM quirk, reproduced in BGB:** `Cam_ExposureBandSelect` writes `0x05` to `0xA004` but not to its shadow `0xD598`, so if the `0xBF` test *passes* (BGB's fake picture does) the V step of the search starts from the stale shadow: reg 7 goes `0x05 → 0x01 → 0x02 …`; and when the stale V is 7 the `+1` carries into bit 3 = **I (inverted output)**: BGB's third trial runs with reg 7 = `0x08 … 0x0F`. The real unit never passed at `0xBF`, so its reg 7 stays `0x05` in both gain probes.

**Check (C): boot offsets → live offsets.** The five live register sets of the real live recording use O = `0xA2`, `0xA3`, `0xA5`, `0xA9`, `0xA5` (Z = 10, 0.064 / 0.096 / 0.160 / 0.288 / 0.160 V): each is one of the two candidates (`Above` / `Below` of the last captured O) of the matching boot search of the real boot recording (`{A3,A2}`, `{A3,A2}`, `{A5,A4}`, `{A9,A8}`, `{A5,A4}`): **5 / 5** (two different sessions of the same unit).

### 18.5 Phase 2: calibration (C), what the factory routine measures

`Cam_FullCalibration` (`0A:4947`) = `Cam_FactoryMeasure1` (pointer `DE = 0xA082`), then `Cam_FactoryMeasure2` (`DE = 0xA002`), then `Cam_CommitVectorToSRAM`. Real recording: 172 rows (`sensor/calibration_rows.csv`).

**Part 1: 12 offset searches at the 12 operating points (rows 0-95, 8 captures each, flat matrix `0x80`).** C is the typical exposure of the register set the point belongs to; V and O of every point are kept in `0xD59D-0xD5A8` (V) and `0xD5A9-0xD5B4` (O):

| points | reg 1 | reg 7 | C | datasheet mode |
|---|---|---|---|---|
| 1-4 | `0x20 0x21 0x22 0x23` (G = 0-3) | `0x03` | `0x0030` = 0.732 ms (datasheet: 0.768 ms) | H-edge enhancement 50 %, G = 0 / 1 / 2 / 3 |
| 5-8 | `0xE0 0xE1 0xE2 0xE3` | `0x03` | `0x0900` = 35.2 ms (datasheet: 36.9 ms) | 2-D edge enhancement 50 %, same gains |
| 9-10 | `0xE4 0xE5` (G = 4, 5) | `0x03` | `0x2000` = 125 ms (datasheet: 131 ms) | 2-D edge enhancement, G = 4 / 5 |
| 11 | `0xE8` (G = 8) | `0x03` | `0x3200` = 195 ms (datasheet: 205 ms) | 2-D edge enhancement, G = 8 |
| 12 | `0x0A` (G = 10) | `0x03` | `0x8000` = 500 ms (datasheet: 524 ms) | positive image, no edge, G = 10 |

`0x0030` = 0.732 ms (datasheet: 0.768 ms) is exactly the datasheet's minimum exposure for the vertical edge / 2-D modes; the long exposures (125-500 ms; datasheet: 131-524 ms) show that part 1 is made in the dark or under a fixed light, not in a lit room: the factory calibration and its sanity check are made in the dark, lens covered (the boot's offset search, by contrast, runs in the player's light).

**Part 2: 12 threshold scans at one short exposure (rows 96-171 on the real unit).** All 12 with `C = 0x0010`, V and O from part 1 (`reg 0 = 0x80 | O`, reg 7 = V, or `V | 0x20` = E = 2 for the second group); matrix scanned by `Cam_ThresholdConverge`:

| scan (= vector byte) | reg 1 | reg 7 | mode |
|---|---|---|---|
| 1-4 (bytes 0-3 `0xD5B5-0xD5B8`) | `0x20 0x21 0x22 0x23` | V | H-edge, E = 0, G = 0-3 |
| 5-11 (bytes 4-10 `0xD5B9-0xD5BF`) | `0x20 0x21 0x22 0x23 0x24 0x25 0x28` | V `\| 0x20` | H-edge, **E = 2**, G = 0, 1, 2, 3, 4, 5, 8 (V, O taken from points 5-11 = the 2-D modes) |
| 12 (byte 11 `0xD5C0`) | `0x0A` | V | positive, G = 10 |

This is the **slot map of the 12-byte vector** (§6): slot 0-3 = H-edge E = 0, slots 4-10 = H-edge E = 2, slot 11 = positive G = 10; the boot picks slot `G`, slot `4 + G` and slot 8 or 9 (`0xD5CB-0xD5CD`) for its first three searches and slots 10 and 11 (`0xD5BF`, `0xD5C0`) for searches 4 and 5. The two checksums (`Σ + 0x0D`, `XOR + 0x23`) and the two SRAM copies are §6.

**I:** a vector byte is the flat comparator threshold at which 8.5 of 12 pixels flip when the sensor is run in that exact mode (G, VH, E) at the offset found in part 1 with the short exposure `0x0010`: **a reference level per mode**. The boot searches then use, for each of their five modes, the byte measured at the factory in the *same* mode (slot `g` for search 1, `4 + g` for 2, 8 or 9 for 3, 10 for 4, 11 for 5: each boot search's reg 1 / reg 7 / C equals its slot's scan) and re-find the offset O at which the pixel test flips at that reference. So the offset follows the sensor's drift (temperature, supply, ageing; and the light on the 12 test pixels, §18.9) while the reference stays the factory one: the camera re-trims its offsets at every cold boot (18.4) but its reference level changes only if the SRAM vector is rewritten.

**Check (C/I): the recorded unit's vector.** Each scan lasts about `0x81 − byte` captures (18.3), so the run lengths of the real recording, `3 4 4 3 | 4 5 4 6 5 6 9 | 23`, imply the bytes `7E 7D 7D 7E | 7D 7C 7D 7B 7C 7B 78 | 6A` (±1 each) — the same pattern as the vectors in the real saves (§11.3, e.g. `7D 7E 7C 7D 7D 7C 7D 7C 7A 7A 78 6A`). **Result:** the save of that camera after the calibration (`Calibrated_Camera.sav` of the sensor repository, before it `Calibration_procedure.sav` = all `0xAA`) holds `7E 7D 7D 80 7D 7C 7D 7B 7C 7B 79 6A` with both checksums valid: 11 of the 12 predicted bytes within ±1, byte 3 off by 2 (18.13).

**The fast calibration sanity check (`Cam_CalibSanityCheck_Measure`, `0A:455A`; C, BGB: 537 captures).** It calls `Cam_FactoryMeasure1` and `Cam_FactoryMeasure2` exactly as above (so the bus traffic of a fast calibration sanity check and of a factory calibration is the same 172-row pattern) but **does not call `Cam_CommitVectorToSRAM`**. It then compares only the last two scans, slot 10 (`0xD5BF`, G = 8) and slot 11 (`0xD5C0`, G = 10), with the stored `0xAFFC` and `0xAFFD`: the absolute differences must not exceed `0xAFF0` (= `0x1B`, 27) and `0xAFF1` (= `0x13`, 19) respectively (§3.3); `0xFF91 = 0` → "OK" (sound `0x16`), else "NG" (sound `0x29`), then an endless loop (`0A:6B54`). The screen shows the four stored bytes before the test and the re-measured ones, the sign (`0x24` / `0x25`) and the differences after it. So production testing re-measures the two highest-gain reference levels of a camera against its own stored vector: a drift check, not a re-calibration. The recording of the calibration cannot say which entry was used (the same 96 + 76 register loads); the commit writes SRAM, not the sensor.

**BGB:** with a blank record (`boot_aa`): 537 captures = 100 (part 1: 96 plus 4 extra captures where V moves because the fake picture is out of range) + 437 (part 2); `STORE PLEASE WAIT`, the 12 `Cam_FactoryMeasure1` searches, the 12 scans and `Cam_CommitVectorToSRAM` all run in the order and with the constants of the real recording (C `0x0030 0x0900 0x2000 0x3200 0x8000` then `0x0010`; reg 1 `0x20-0x23`, `0xE0-0xE5 0xE8`, `0x0A`; reg 7 `0x03` and, in part 2, `V \| 0x20`, with the V of BGB's moved searches). `Cam_CommitVectorToSRAM` (`0A:4F58`) copies the 12 bytes with `Σ + 0x0D` and `XOR + 0x23` to `0xAFF2` (bank 2) and `0xBFF2` (bank 8) (checked in the BGB state file, §6). The scans of BGB last 3 to 118 captures and the same cost law holds there (18.3).

### 18.6 Phase 3: normal use (C)

**Start (`Cam_LiveInit`, `0A:50AA`).** After the gain probe: `reg 1 = D589 | 0xE0` (`0xE4`: N = 1, VH = 11, G = 4; or `0xE5`), `C = 0x1000` (62.5 ms; datasheet: 65.5 ms), `reg 7 = 0xD5C3` (E = 0, I = 0, V from boot search 3), `reg 0 = 0xD5C8 | 0x80`; setpoint `0xD59A = 0x54` (84), contrast `0xD59B = 8`, dither variant `0xD59C = 1`; the dither matrix is built (18.7). The same defaults are written again every time the SHOOT live view is entered (`06:5F65-5F6C`), so BRIGHTNESS and CONTRAST do not survive leaving the live view.

**The frame loop (bank 6, `06:5FAB-6019`).** Start a capture (`0xA000 \| 1`, `06:5FAB`); while the sensor works, run the per-frame code of the SHOOT variant (`06:738F`) and copy the WRAM tile buffer to VRAM; wait for the busy bit (`06:5FE8`); handle the keys (`06:6133` BRIGHTNESS, `06:615E` CONTRAST, then `6254`, `6296`, `6317`); then run the auto-exposure step `Cam_MainDispatch` (`0A:4000`, via the stub `0A:7CF8`, A = `0xD59A`) on the frame just captured; its registers are used by the next start (`06:600F-6019`). The step is skipped (exposure frozen) when `0xD7E3 ≥ 0x13`, `0xD7E3 ≠ 0x15` and `0xD7ED ≠ 0` (`06:5FFE-600D`). **These are the two PANORAMA variants** (`0x13` / `0x14`, the toggle of the MAGIC > PANORAMA page; `0xD7E3` runs `0x03-0x15`, `0x15` being the Game Face, §16.28) **after their first part**: `0xD7ED` (`wBurstCount`) counts the parts of the 1-2-3-4 panorama (`Shoot_SavePanoramaShotA` / `2`, `06:63BC` / `06:63FA`, store the photo number in `wBurstPhotos` and step it modulo 4), so the exposure found for part 1 is kept for parts 2-4 and the four photos join without a jump in brightness; it runs again once part 4 is taken (count back to 0). The same code in the international ROM (`06:5FDE-5FF3`) (C, code read). Once per frame:

```
Σ    = 2·S1 + S2, S = sum of popcount(plane 0) + 2·popcount(plane 1) over 120 (S1) and 48 (S2) tile-row reads   # Cam_PopcountSampleLoop 0A:4FBD, §10-B; Σ ≤ 6,912
L    = floor(Σ / D59A), at most 159                                                    # L >= 36 lengthens the exposure, so a large Σ means a dark picture
s    = ShiftTable[L]                                                                   # 160 bytes at 0A:7B00 (§10)
C'   = C + (C >> s) if L >= 36 (too dark: lengthen),  C - (C >> s) if L < 36, saturating at 0xFFFF; s = 16 means no change (L = 35, 36, 37)
```

* The setpoint is `L = 36`: with the default `D59A = 84` the loop is at rest when Σ is between 2,940 and 3,191. **BRIGHTNESS** is `D59A` itself (Up: −12 down to 12, Down: +12 up to 192); a smaller divisor means a larger L for the same picture, so Up makes the loop settle at a longer exposure (BGB: `D59A` 12 … 192 seen, every step of every dispatch reproduced by the formula).
* **The correction table** (§10): the shifts run 2, 3, 3, 3, 4, … up to 9 at L = 34, then **16 (= no correction) for L = 35, 36, 37**, then 9 at L = 38, falling to 5-6 around L = 44-49, 4-5 for L = 50-79 and 3 from L = 80 on. The largest steps are therefore 25 % per frame (`e >> 2`, L = 0: a very bright picture) and 12.5 % (`e >> 3`, L ≥ 80: a very dark picture).
* The calibration vector does not enter the loop at all (`L` is not compared with "target popcount values", `Cam_MainDispatch` does not count "dark pixels"); the only inputs are the sampled tile rows, `D59A`, the 16-bit exposure and the register set. The WRAM copy of the vector (`0xD5B5-0xD5C0`) is read only by `Cam_Calib_BootMeasureSeq`, the gain probe and the fast calibration sanity check, and their far stubs are called from the boot code only (`0A:7D04` from the `ld hl` at `0A:6A63`, `0A:7D10` from `0A:6A72`, `0A:7CE0` from `0A:6AF1`, all in the boot self-test `0A:6A52`; no caller of the stub `0A:7CE6`; C, scan of the ROM for the far-call pattern): the live loop reads only `0xD5C1-0xD5CA`, the offsets and Vref the boot found.

**Register sets.** The register set is `(N, VH, G)` of reg 1: register set 0 = (0, 01, 0), register set 1 = (1, 11, G < 4), register set 2 = (1, 11, 4 or 5), register set 3 = (1, 11, 8), register set 4 = (0, 00, 10). After the exposure update, only the thresholds of the current register set are tested (all constants are in `sensor_exposure_check.py`); the register set's V and O come from `0xD5C1-0xD5CA`, and on a switch the dither matrix is rebuilt:

| register set | reg 1 | mode (datasheet) | exposure range seen on the real unit | leaves upward when | leaves downward when |
|---|---|---|---|---|---|
| 0 | `0x20`-`0x23` | H-edge enh. 50 %, G = 0-3 (`0xD588 \| 0x20`; `0x20` (G = 0) on the real unit, 18.15) | `0x0010` (floor) … `0x002C` = 0.24-0.67 ms (datasheet: 0.26-0.70 ms) | `C ≥ 0x30` (0.732 ms; datasheet: 0.768 ms) → register set 1 at `0x0048` (1.10 ms; datasheet: 1.15 ms) | `C < 0x10` is floored to `0x10` |
| 1 | `0xE0`-`0xE3` | 2-D edge enh. 50 %, G = 0-3 | `0x0048`-`0x1014` = 1.10-62.8 ms (datasheet: 1.15-65.9 ms) | `C ≥ 0x1200` (70.3 ms; datasheet: 73.7 ms) → register set 2 at `0x0D80` (52.7 ms; datasheet: 55.3 ms) | `C < 0x31` → register set 0 at `0x1F` (0.47 ms; datasheet: 0.50 ms) |
| 2 | `0xE4`/`0xE5` | 2-D edge enh. 50 %, G = 4/5 | `0x0D80`-`0x58D0` = 53-347 ms (datasheet: 55-364 ms) | `C ≥ 0x6000` (375 ms; datasheet: 393 ms) → register set 3 at `0x3500` (207 ms; datasheet: 217 ms) | `C < 0x0800` (31.3 ms; datasheet: 32.8 ms) → register set 1 at `0x0B00` (43.0 ms; datasheet: 45.1 ms) |
| 3 | `0xE8` | 2-D edge enh. 50 %, G = 8 | `0x3500`-`0xAC17` = 207-672 ms (datasheet: 217-705 ms) | `C ≥ 0xC000` (750 ms; datasheet: 786 ms) → register set 4 at `0x8500` (520 ms; datasheet: 545 ms) | `C < 0x2800` (156.3 ms; datasheet: 163.8 ms) → register set 2 at `0x4500` (269.5 ms; datasheet: 282.6 ms) |
| 4 | `0x0A` | positive image, no edge op., G = 10 | `0x8500`-`0xFFFF` = 520-1,000 ms (datasheet: 545-1,049 ms) | saturates at `0xFFFF` | `C < 0x6000` → register set 3 at `0x8C00` (547 ms; datasheet: 573 ms) |

Reading the table with the datasheet:

* **(a) The register set 0 / register set 1 boundary is the datasheet's 0.768 ms limit** (`0x0030` steps; 0.732 ms at the camera's clock). The vertical / 2-D edge modes need an exposure *greater than* 0.768 ms in the datasheet's units. The camera enters register set 1 at `C ≥ 0x30` (0.732 ms; datasheet: 0.768 ms) with a first value of `0x48`, and leaves it for the H-edge mode below `0x31`.
* **(b) Each upward switch from register set 1 on is a gain step:** G = 0 → 4 → 8 → 10 on the recorded unit, whose probe gave G = 0. From G = 1-3 the step 1 → 2 is smaller (18.15).
  * The exposure is reloaded to 55-75 % of the value that triggered it: `0x1200→0x0D80` 0.75, `0x6000→0x3500` 0.55, `0xC000→0x8500` 0.69.
  * Each of these gain steps doubles or halves the gain. So the product exposure × gain rises by 10-50 % at an upward switch, and falls by 14-31 % at a downward one (`0x0B00 / 0x0800` = 1.4, `0x4500 / 0x2800` = 1.7, `0x8C00 / 0x6000` = 1.5 for ½ the gain).
  * **I:** a hysteresis, so the loop cannot flip straight back.
* **(c) Register set 4 drops the edge operation** (positive image, N = 0, VH = 00) and tops out at the datasheet's maximum, 1,044.5 ms + 4.08 ms (`0xFFFF`: 1,000.0 ms at the camera's clock).
* In the real data the datasheet's plain **positive image (VH = 00) is only used in register set 4 and in the gain probe**. Register sets 0-3 all apply edge *enhancement* at the lowest ratio (E = 0, 50 %): register set 0 in the horizontal mode, register sets 1-3 in the 2-D mode.

**Check (C): 207 of 207 steps.** `sensor_exposure_check.py` replays the rule on the real live recording: every one of the 207 frame-to-frame steps is `C ± (C >> s)` for a shift in the table (or a register-set switch with the exact reload above); the four switches 0→1, 1→2, 2→3, 3→4 occur once each (`sensor/exposure_check_real.txt`, `live_exposure_bands.png`). The same holds for the `print` sheet (859 of 859, with 12 switches in both directions). The level `L` is not on the bus, so for an ordinary step the check says "some `L` produces it"; the exact reload values and thresholds are what a register-set switch tests. **In BGB** `sensor_bgb_law.py` replays Level, ShiftLoaded and ExposureNew of the ROM: `shift == table[L]` and `e'` equals the formula on **2,377 of 2,377** dispatches of 11 scenarios (`live` 236, `live_bc` 388, `live_dark` 270, `live_bright` 678, `live_opt` 21, `shutter` 21, `shutter_save` 180, `trick_go` 136, `montage_go` 156, `gameface_go` 135, `panorama_a` 156; L runs from 0 to 152: 1,423 dispatches shorten the exposure (L ≤ 34), 397 leave it unchanged (L = 35-37) and 557 lengthen it).

### 18.7 What the menus and the other modes do to the sensor (C)

* **BRIGHTNESS** (Up/Down, `06:6133`) → `D59A`.
* **CONTRAST** (Left/Right, `06:615E`) → `D59B` (1-16, default 8). It rebuilds the dither matrix (`Cam_BuildDitherMatrix`, `0A:42BA`), from rows of 4 anchor bytes at `0A:7C20`, or at `0A:7C60` only while `D587 = D589`, i.e. in register set 2.
  * Row 1 = `80 8F D0 E6`, row 8 (the default) = `89 92 A2 D2`, row 16 = `92 92 92 92`. The ramp step `(b − a)` shrinks from `0x0F` to 0 as CONTRAST rises.
  * **I:** row 1 is the softest picture (thresholds spread over `0x80`-`0xE6`), and row 16 a single flat threshold (a pure two-level picture).
  * All rows of the three tables are in `sensor/dither_tables.csv`.
* **No sensor register is written by either key.** BGB: `live_bc`, 500 captures, `D59A` 36…144 and `D59B` 5…12, with every register row still of the five register-set types. The matrix is on the MAC-GBD.
* **Dither variant `D59C`** (0, 1, 2): 0 = the same three thresholds in all 16 cells (`0A:440C`), 1 = a 16-level ramp in 4x4 Bayer order (`0A:4427`), 2 = four levels in 2x2 blocks of cells (`0A:4307`; both decoded in 18.12). It is set to 1 (2 for SHOOT variants with `0xD7E3` = `0x0A`, `0x0B`, `0x15`) when the live view is entered (`06:5E3E-5E47`) and by the option cross (`06:6753`, from `0xD674`). **On screen (C, BGB, `sensor/dither_variants/option_cross_betanuri_menu_up_down.png`):** it is the first option of the option cross (Left key), labelled ベタぬり in the Japanese ROM, with an OFF / ON selector; Down = ON = `0` (flat fill), Up = OFF = `1`, or `2` in the variants `0xD7E3` = `0x0A`, `0x0B`, `0x15` (`06:6776-678E`), so those three variants offer flat or ramp B and never ramp A. `0xD59C` is read only by `Cam_BuildDitherMatrix` (`0A:42F9`), which builds the picture's matrix; its 6 calls in bank `0x0A` sit in `Cam_LiveInit`, the bank-6 far stub and four request entries of `Cam_MainDispatch`, none in the boot or calibration routines, which use their own flat fills (18.3) (C, static). Images of the three variants: 18.12.
* **The other SHOOT features** (self-timer, time-lapse, trick lenses, magic montage, panorama, game face, shutter and save).
  * Every static register write site is in bank `0x0A`, and the two capture starts are the same two.
  * In BGB the live view, trick lenses, montage, game face, panorama (A) and the shutter-and-save path (`shutter_save`, 293 captures) produce only the register values of the five register sets above (same capture site `06:5FAB`). The shutter does not switch to a different mode: a photo is a live frame.
  * The self-timer and time-lapse runs stopped on their countdown screens within the wait (111 captures = boot only), so for those two the only evidence is the static site list.
* **Printing.** The two printing paths driven in BGB from a capture mode (panorama → PRINT, `panorama_print`) stopped on their print screen with no capture beyond the boot (111); the printer helper (§17) was not attached in these runs. So the print menus add no sensor traffic that could be seen (?, not conclusive). **Settled (C):** `tools/jp/print_capture_check.py` prints with the helper attached, from a save with two photos shot in the core, by the three ways in: the album's photo menu (`0A:04` → `0A:07` → `1C:03`, A), the main menu's print entry (`00:05` → `06:01` → `1B:01` → `1C:01` → `1C:03`, A) and its OPTION screen (`1E`, two photos marked, PRINT). The helper receives 1, 1 and 2 pages and each route returns to its print screen; BGB logs every write to `A000-A005` with the mode and state of that moment, and all of them, 111 capture starts each time, are at `00:00`, the boot's own calibration check: the print menus and the printing itself do not touch the camera registers at all (`roms/jp_rev_a/experiments/print_captures/print_captures.csv`). The workbooks' extra sheet `print` is only a page layout for a PDF export (18.9).

### 18.8 Reading the datasheet against the recordings

The datasheet (ver. 1.1E, "preliminary") is a poor translation; these are the points where the recordings and the ROM settle what it leaves unclear or contradicts:

| datasheet | what the data say |
|---|---|
| C0 and C1: "the sum of the value of C0 register and that of C1 register determines the actual exposure time" | the *times* add: `C1 × 4.096 ms + C0 × 16 µs`, i.e. `(C1·256 + C0) × 16 µs` in the datasheet's units (at the camera's clock the step is 15.26 µs, 18.2); C1 is the high byte (reg 2), C0 the low byte (reg 3). The ROM's 16-bit exposure `0xD596:0xD597` is big-endian C1:C0 (live recording, 207/207) |
| "set C0 and C1 to 00: optical black" | the ROM **never** sets C = 0: the floor is `0x0010` (0.244 ms; datasheet: 0.256 ms), also used for the gain probes and every threshold scan; the datasheet's offset-level mode is not used |
| "exposure time should be greater than 0.768 msec" (vertical edge modes) | `0x30` (0.732 ms; datasheet: 0.768 ms) is the exact register set 0 / register set 1 switch (18.6): the camera uses H-edge below it |
| N: "if set, P and M are exclusively set to a specific vertical edge mode… In the case of H, P is 02 and M is 05" | the text mixes H and V; the typical-mode table of §11.6.10 gives *V Enh.* as N = 1, VH = 10 with P/M = 01/00, while §11.6.11 gives *V Enh.* as N = 0 (!), VH = 10 with P/M = 02/05. The ROM uses N = 1 with VH = 11 (2-D) for register sets 1-3 and N = 0 with VH = 01 (H) for register set 0; P/M are `01/00` on every row (`0xA000` bits 2-1 = 01), so with N = 1 they are ignored by the sensor, with N = 0 they are the plain pass-through |
| Z: "calibrates the zero value by setting the dark level output signal to Vref"; the table lists 10 = positive, 01 = negative | the ROM uses only Z = 10 (every search and every live row) and, for the two test captures of the gain probe, Z = 00 |
| O: sign bit O5 "H for plus"; `0x20` = 0 V, `0x3F` = +1 V; `0x00` = 0 V, `0x1F` = −1 V | both `0x20` and `0x00` are zero; the ROM's searches start at `0x20`, walk through the positive side first and into the negative side (`0x90 …`) through the tables |
| V (Vref 0.0-3.5 V) and G (14-38 dB) | G table is laid out with the 6 dB (G4) column in a second column: G = 0 is 14.0 dB, G = `0x0A` 32.0 dB, G = `0x0A` + G4 38.0 dB; the ROM never sets G4. V = 5 (2.5 V) is used only for the gain probe, V = 3 (1.5 V) everywhere on the real unit |
| E: E3 = 1 edge *extraction*, 0 *enhancement* | E3 is never set: the ROM uses enhancement (50 % live, 100 % in the proxies) |
| "Typical register settings": P/M/X = 01/00/01 | those are the values on every recorded row (P = X = 01 on all 438).<br>**P = X holds in the §11.6.10 table (all 14 rows) but not in §11.6.11** (P = 00, 01 or 02, X always 01: 5 of its 7 rows have P ≠ X), and the datasheet never describes X beyond "8 bits × 3, 1-D filtering kernel": X = 01 in all 21 rows of both tables, so it is a constant, not a copy of P. P and M follow bits 2-1 of `0xA000` (= 01, set by the ROM, §18.2).<br>**Cross-check with the M64283FP datasheet (a different, later Mitsubishi sensor, so I, not C):** its register map (§12.3) puts P, M, X in the **low nibbles (4 bits each)** of registers 4, 5, 6 (reg 4 = `SH AZ CL - P3-P0`, reg 5 = `PX PY MV4 OB M3-M0`, reg 6 = `MV3-MV0 X3-X0`), and §12.4.2 says: *"for the X register, only one mode, X0 = 1 and X1 = X2 = X3 = 0, is effective"*; Figures 3-5 draw X0-X3 = 1 0 0 0 in all five examples, and the 19 rows of its examples table (§13) all have reg 6 = `01` (`sensor/m64283fp_examples.csv`, `tools/jp/sensor_m64283_table.py`) with P = 1, M = 0 in the low nibbles (edges are made with N/VH/E in regs 1 and 7).<br>So X is never anything but `01` there, which fits all 438 recorded rows and all 21 M64282FP table rows.<br>Those upper-nibble fields (`SH AZ CL PX PY MV OB`) and its registers 8-9 (`ST`, `END`) **exist only on the M64283FP, not on the M64282FP (none of these names appears in the M64282FP datasheet text, which has 8 registers and lists reg 4-6 as `P7-P0`, `M7-M0`, `X7-X0`)**.<br>So on the M64282FP the upper bits of regs 4-6 carry nothing known, and all values seen (datasheet tables and recordings) fit in the low 4 bits (max `05`). The datasheet's "8 bits × 3" is only the register width |

### 18.9 What was not established, and what the extra sheet is

* **Not on the bus, so outside the comparison with the real unit** (nothing needs it): the pixel-test result, the matrix and the level `L` are computed by the ROM's own code from bytes it reads, so the core and BGB reproduce them exactly; only the sensor's analog side is outside the code, and the bus recording and the sensor model cover it.
* **Bit 1 of `0xA000`**: settled, a P/M selector (18.2, AntonioND's measurements). Why the search order is Above/Below around **zero** rather than around the previous result: ? (The purpose of `0xD5` in the matrix of the first search of the gain probe is settled, 2.5 V = the probe's Vref, by the developers' scale `0x55` = 1 V, §18.4.)
* **The metering loop's sampling** (§10-B): sparse, centre-weighted vertically (the sum of the first 120 reads is doubled; horizontally those 120 reads sit one tile to the right of the frame centre, centroid x 68.6 against 63.5, as BGB's read log shows) and, in every second iteration of its first loop, starting at an odd address (plane 1 read as plane 0). (Closed: the design is lost; the prototype's loop has neither the odd start nor the shift, §10.) Read from the ROM and reproduced in BGB (C).
* **Do the test pixels see the scene? (C for one frame; for the boot itself: ?)** In the frame of §9 lines 0-7 are ordinary image lines and the 12 + 12 test pixels read like the dark scene around them: they are scene pixels, not reference lines like lines 122-127. The boot test runs at the shortest exposure (`C = 0x0010`, 0.244 ms (datasheet: 0.256 ms)), which keeps the effect of the light small (I), but the boot offsets may absorb the light at the top of the picture; the reading of the vector as a black-level reference (§18.5, I) holds only as far as that effect is small. Test: record the five boot offsets of one unit with the lens covered and in bright light (BGB cannot, its picture is fake).
* **Interpretations tagged I:** the gain probe as a unit-spread compensation, the vector as a black-level reference, the proxy modes of the boot searches, `E = 2` as the proxy ratio. (The factory calibration is made in the dark, lens covered.)
* **The `print` sheet** of two of the workbooks (identical in both): a page layout for exporting the data to PDF, not a separate recording session; its 859 rows obey the live-view rule 859 / 859 like the data they lay out. Closed.
* **BGB limits:** its fake picture is not a sensor model (above), so BGB's live view only visits register sets 1, 2 and 3 (reg 1 = `0xE3`, `0xE5`, `0xE8`: the switches 1 ↔ 2 and 2 ↔ 3 are run by the ROM there), never register set 0 or 4 and no 0 ↔ 1 or 3 ↔ 4 switch (those are validated on the two real recordings only), and its V / gain decisions differ from the real unit's (18.4).
* The option cross choices: their effect on the matrix is in 18.7, the picture each effect slot writes in §16.28, the XOR masks in §16.33.

### 18.10 Tools and data of this section

* `tools/jp/sensor_more_recordings.py sensor/recordings/camera1_2024 sensor/recordings/camera2 OUTDIR --saves <the 2024 folder of the sensor repository>` (the recordings of 18.13: `sensor/more_recordings/`).
* `tools/jp/calib_vector_bands.py OUT.csv LABEL=SAVE.sav ...` (the calibration record of a save and the five register-set references the boot takes from it, 18.13: `sensor/calib_vectors_light_CE10245109.csv`).
* `tools/jp/sensor_decode.py` (decodes the workbooks of `sensor/recordings/camera1_2024/`, writes `sensor/{boot,calibration,live}_rows.csv`: raw registers and datasheet fields), `sensor_sar_check.py` (35/35, 60/60), `sensor_exposure_check.py` (207/207, 859/859), `sensor_tc_check.py` (threshold-scan cost, implied vector), `sensor_sites.py` (writes `sensor/register_sites.csv`, 164 sites), `sensor_a000_reads.py` (every read and write of `0xA000` in a BGB boot: `sensor/a000_reads_boot.txt`), `sensor_plots.py` (the two figures), `sensor_bgb_log.py` (BGB with write watchpoints on `0xA000-0xA005` and breakpoint markers on the routines: `-wp 'A00n//w/…'`, `-br 'addr///MK name …'`, `-setting DebugMsgFile=1`; BGB writes a debug file that is kept in a private BGB folder), `sensor_scenarios.py` (24 boots / live view / SHOOT-variant scenarios), `sensor_bgb_law.py ROM EVENTS.csv…` (the exposure law on BGB's own dispatches: 2,377 of 2,377; and `L = floor(Σ / D59A)`: 236 of 236 where the sum was logged), `sensor_meter_geom.py ROM [FRAME.bin [EVENTS.csv]]` (the exact read addresses of the metering loop `0A:4FBD` taken from the ROM bytes, and its sum for a frame buffer). `sensor_window_scan.py DISASM_DIR rom_map.csv [ROM_JP ROM_US]` (18.11: every operand in `0xA000-0xA0FF`, the sites not run organically, the RAM-bank selects, the shadow accesses, and the Japanese / international comparison of bank `0x0A`). `bgb_dither_variants.py OUTDIR` (18.12: BGB screenshots of the three dither variants, one patched byte), `bgb_lens9_quadrants.py OUTDIR` (18.12: Trick Lens 8 and 9 in BGB, the four quadrants), `sensor_matrix_order.py ROM [--csv sensor/dither_matrix_order.csv] [--example A B C D] [--reference patterns.mjs]` (18.12: the order in which the three writers of `Cam_BuildDitherMatrix` fill the 16 cells x 3 bytes, the level of each cell, and the rebuild of the 4 x 16 reference patterns of dither-pattern-gen from the ROM tables).
* `sensor/`: `*_rows.csv`, `register_sites.csv`, `sar_check_real.txt`, `exposure_check_real.txt`, `live_exposure_bands.png`, `sar_traces.png`, `dither_tables.csv`, `dither_matrix_order.csv`, `dither_variants/` (BGB screenshots of the three variants and of the option screen), `m64283fp_examples.{csv,txt}`, `meter_check.txt` (the metering sum recomputed from BGB's frame buffer = the ROM's own sum), and `bgb/` (`live_frame_bank0.bin` = RAM bank 0 `0xA000-0xAFFF` at the end of the `live` run, `NAME_captures.csv` for the 24 scenarios, `NAME_events.csv` for the 14 that were logged with breakpoint markers: boot, boot_ff, boot_aa, live, live_bc, live_dark, live_bright, live_opt, shutter, shutter_save, trick_go, montage_go, gameface_go, panorama_a).

![](../sensor/live_exposure_bands.png)

![](../sensor/sar_traces.png)

### 18.11 Is there any trace of more MAC-GBD registers, or of code for an M64283FP? (scan: C; "none" only means none found by these scans)

Question: does the ROM, in used or unused code, use more of the MAC-GBD / sensor registers than §18.2 lists, for instance a variant written for the M64283FP (its extra fields `SH AZ CL PX PY MV OB` and registers 8-9 `ST`, `END`, §18.8)? **Answer: no trace in the Japanese ROM, and none in the sensor-driver bank of the international ROM.** `tools/jp/sensor_window_scan.py` (usage in its header; run on the mgbdis listing and the byte-class map of the v8 coverage run) gives:

| check | result |
|---|---|
| Every instruction operand in `0xA000-0xA0FF`, whole ROM | **283 instructions, 54 distinct addresses, all in `0xA000-0xA035`; none in `0xA036-0xA0FF`** (the matrix `0xA006-0xA035` included). By bank: `0x0A` 271 (the driver); bank 6: 5; bank 2: 6; bank 9: 1. Outside the driver, the sites that run with RAM bank `0x10` selected touch only `0xA000` (start / busy poll: `06:5F7C`, `5F7F`, `5FAB`, `5FE8`, `09:5F51`); the other seven (the six of bank 2 and `06:5E83`) are the base of a photo SRAM block, not registers (the registers answer only when the RAM bank written to `0x4000` has bit 4 set; the ROM always uses `0x10`: Pan Docs, Game Boy Camera, `4000-5FFF`, which also says that the registers repeat every `0x80` bytes, so `0xA080-0xA0B5` would be the same registers; the ROM never uses that mirror) |
| Operands above `0xA0FF` | 123 sites, 29 addresses: photo / album SRAM (RAM banks 0-8), not looked at one by one (I) |
| Which of the 283 are not run in organic runs | three, all in `Cam_ThresholdConverge`: `0A:4EA9` (`ld hl,$A006`), `4EBE` (`ld [$A000],a`), `4EC1` (`ld a,[$A000]`), class F (run only in the forced runs of §16.19-16.21). **None is in class N**, so none of the 1,192 B of never-run code (§16.21) touches the window |
| RAM-bank selects (`ld a,imm` before `ld [$4000],a`) | immediates 0, 1, 2, 8 and `0x10` (15 times: banks 6, 9, `0x0A`); no other value from `0x10` up. A bank number built in a register is not seen by this scan |
| WRAM shadows `0xD594-0xD599` of the five registers | outside organically run code only one access, `0A:4EB9` (`ld a,[$D594]`, class F, in the same routine) |
| Field values | G4, E3, Z = 01 and I = 1 are never produced (§18.2, §18.8: G4 and E3 never set, Z only 10 and 00, I = 0 on every recorded row) |
| Registers of a bigger sensor | the MAC-GBD window has an address for sensor registers 0-3 and 7 (`0xA001-0xA005`), the control byte `0xA000` and the matrix; P, M and X (registers 4-6) are made by the MAC-GBD itself (§18.2). **No instruction operand refers to anything else**, so the ROM has no way to write registers 8-9 (`ST`, `END`) or the upper-nibble fields of 4-6 (`SH AZ CL PX PY MV OB`); a ROM for the M64283FP would need the MAC-GBD to expose them (I) |
| International ROM, bank `0x0A` | the same 271 register-window operands at the same addresses with the same values. **61 bytes of the 16,384 differ, all in `0x6A67-0x7D15`, all operand bytes of `call` (41) or `jp` (20)** (re-linked targets); the register code (`0x40C5-0x50E2`) is byte-identical |

**What this does not exclude.** (1) A computed address: a pointer that starts in the window and walks past `0xA035` is not searched (the matrix loops are read in §18.3 and write 48 bytes from `0xA006`). (2) A table of register values that no instruction refers to by an operand in the window: the scans look at operands, not at data. (3) Only two builds were compared (Japanese Rev A, international); no other revision is in the repository. (4) The M64283FP is a different, later sensor read only from its datasheet (§18.8): that no code in this ROM targets it is evidence about this ROM, not about the datasheet.

### 18.12 Two outside implementations against this section: MAME `camera.cpp` and dither-pattern-gen

Both are software models, not hardware evidence: a statement that rests on them alone is **I**. (1) MAME, `src/devices/bus/gameboy/camera.cpp` (BSD-3-Clause, header "Vas Crabb"; revision not stated): the cartridge (MAC-GBD window, 16 RAM banks of 8 KB) and a simplified M64282FP. (2) [`HerrZatacke/dither-pattern-gen`](https://github.com/HerrZatacke/dither-pattern-gen) (MIT, read at `master` b153952, 2023-02-10): explains the camera's dither patterns and generates new ones; its `reference/patterns.mjs` holds four sets of 16 patterns (high light / low light, dither / no dither). The README of that repository does not say where the reference sets come from (an outside source: nothing in the ROMs can tell; closed); it credits github.com/hatchman with the idea of sorting the values.

**Already here (not new).**

* The register map `0xA000-0xA005` and its fields.
* The matrix `0xA006-0xA035` as 16 cells of 3 thresholds.
* P and M chosen by bits 2-1 of `0xA000` (MAME: 00 -> P/M 00/01, 01 -> 01/00, 10 and 11 -> 01/02, which is the prediction of 18.2). Its `0xA000` read returns those two bits back with the busy bit: the selector reading of 18.2, with no hardware evidence.
* Exposure in register steps, timed as 16 units of about 0.95 µs = 15.26 µs per step (the camera-clock value of 18.2 and Pan Docs).
* Edge ratios 50 / 75 / 100 / 125 / 200 / 300 / 400 / 500 %.
* O = +/- value/31 V (18.2 says 32 mV per step: the same within rounding); V x 0.5 V.

**The dither matrix (the useful part).**

| point | result | tag |
|---|---|---|
| Rebuild of the reference sets | the 4 x 16 reference patterns (1,024 cells of 3 bytes) are exactly what the ROM code computes from the anchor tables: set 1 "High Light" = table `0A:7C20` and set 2 "Low Light" = `0A:7C60` through the ramp of `0xD59C = 1`, sets 3 and 4 ("No Dither") = the first value of each sequence in all 16 cells (`0xD59C = 0`); **0 of 1,024 cells differ**, on both ROMs (`sensor_matrix_order.py --reference`) | C |
| Order and formula | `0xD59C = 1`: 16 levels in 4x4 Bayer order, level of cell n (rows of four) `0 12 3 15 / 8 4 11 7 / 2 14 1 13 / 10 6 9 5`; byte k = `a_k + floor(r (a_k+1 - a_k) / 16)`; dither-pattern-gen's `orderPatternDither` is the same matrix and its `generateValueRange` the same formula (its README: "linear distribution of the 16 values") | C (ROM bytes), the same in the outside source |
| Variant `0xD59C = 2` | **in neither outside source**: four levels in 2x2 blocks (top-left 0, bottom-right 1, bottom-left 2, top-right 3), `a_k + floor(g (a_k+1 - a_k) / 4)`. Its use: the dither of the SHOOT live view and shot in the variants `0xD7E3 = 0x0A, 0x0B` (the last two of the nine TRICK LENSES, `0x03 + 0xD5E5`) and `0x15` (GAME FACE), where it replaces ramp A: the option ベタぬり ON = flat, OFF = this ramp (18.7). Not a calibration or exposure mode, and reachable by the player. Why these three modes get it: they reduce the picture to half size and ramp A would then lose its dither (below). Rendering of the three variants in BGB: image below | C (write order, selector, rendering), I (reason) |
| Cell geometry | MAME (`m_threshold[y & 3][x & 3]`) and the filter of dither-pattern-gen (`pattern[y][x]`, x = column) both give cell n = 4 (y & 3) + (x & 3) and the same polarity: black if pixel < t0, dark grey if < t1, light grey if < t2, else white. The ROM only writes 48 bytes, so this is not a ROM fact; with it the level matrix above is the textbook Bayer matrix turned over its diagonal | I (two implementations agree) |
| Names | "high light" for `7C20` and "low light" for `7C60` are the community's; §7 finds `7C60` used only while `D587 = D589` (register set 2). **Which light selects each (tested in the core's sensor model, C for the model run, I for the light figures; `tools/jp/dither_table_lux.py`, `sensor/dither_table_lux.csv`):** the shooting screen with a uniform daylight scene of 0.3 to 100,000 lux (18 % grey, the camera's lens), the table read last being the one in use: `7C20` at 0.3-30 lux (gain `0xD587` = 10 or 8) and again at 1,000-30,000 lux (gain 0); `7C60` at 100-300 lux (gain 4 = `0xD589`), the light of a room, and at 100,000 lux (direct sun, where the model saturates and the auto-exposure settles on gain 4 again). So `7C60` is the table of the middle register set, not of low light, and `7C20` serves both the dark and the bright scenes; the community's "high light" / "low light" names do not match the code's use. The third table `0A:7CA0` is listed by dither-pattern-gen as unused too | I |

**The three variants in BGB** (`tools/jp/bgb_dither_variants.py`; BGB's fake sensor picture, 18.9, so this shows how the matrix is applied, not a real scene; the plain shot with the immediate of `ld a,$01` at `06:5E3F` patched to 0, 1 and 2, nothing else changed). Left to right: flat (`0xD59C = 0`, the option ON), 4x4 Bayer ramp (1, the normal setting), 2x2 blocks (2):

![](../sensor/dither_variants/montage.png)

The option screen itself (Left key on the SHOOT option cross: the menu, then Up = OFF, then Down = ON): `sensor/dither_variants/option_cross_betanuri_menu_up_down.png`.

**Why ramp B: Trick Lens 8, Trick Lens 9 and the Game Face divide the picture into four quadrants of half size (confirmed in the code and in BGB).**

* **The effect ids.** The 88-byte table `06:60DB` (4 bytes per `0xD7E3`, one per phase `0xD7E4`) gives `0x0A` (lens 8) = `08 08 08 08` and `0x0B` (lens 9) and `0x15` (Game Face) = `09 0A 0B 0C`. The byte, with `0x20` / `0x40` added by `0xD7EB` (the Up key of the option cross, はんてん), is the slot of the effect table `0A:541A` (`Cam_DispatchEffect`): slot 08 = `Fx08_Reduce2xTile2x2` (`0A:573C`), slots 09-0C = `Fx09_Reduce2xQuadTL ... Fx0C_Reduce2xQuadBR` (`0A:583B-584D`), which load DE and run `FxShared_ReduceBody_G0` (`0A:6866`). The destinations are the top-left, top-right, bottom-left and bottom-right quadrants of the 128 x 112 buffer `0xC000` (16 tiles of 16 bytes per tile row, `0x100` per tile row; the same four regions are the ones `Shoot_FxRegion01-04` (`06:73F7-740F`) XOR for the colour effect of the Down key, I). (C)
* **The reduction is a 50 % decimation, not an average.** The body reads the sensor frame at `0xA100`; each output byte is built from one source byte of tile X and one of tile X+1 (pointer +`0x10`), each passed through the 256-byte table `0A:7900`, which keeps the **left pixel of each pair** (checked: 256 of 256 entries; `0A:7A00`, used by the `0x20` slots, holds the same nibbles bit-reversed: 256 of 256); the pointer then advances 4 bytes per output row, so **rows 0, 2, 4, 6** of a tile are read and 1, 3, 5, 7 skipped; two source tile rows give one output tile row; the output is 8 x 7 tiles = **64 x 56 pixels**. (C)
* **Lens 8** (`Fx08`) writes every output byte four times, at +`0x00`, +`0x80`, +`0x780` and +`0x700` of the destination: the same half-size picture in all four quadrants (BGB: image below, icon "0 0 / 0 0" at the top left). (C)
* **Lens 9** and the Game Face (`0x15`, same table bytes) write one quadrant per phase (BGB: icon "1 2 / 3 4"). (C)
  * In the live view of `0x0B`, `0x0F` and `0x15`, the A button below the last phase only plays the shutter sound and adds 1 to `0xD7E4`; B subtracts 1 (`06:71E4-7205`, maximum 3).
  * The A press at phase 3 takes the shot (`Shoot_SavePhoto`; for `0x15` the Game Face save `02:4C37`).
  * Each live frame is reduced into the quadrant of the current phase, and the other quadrants keep the frame they had. So four shots build a 2 x 2 mosaic in one 128 x 112 picture.
* **Why ramp B (I).** The decimation only sees the cells (0|2, 0|2) of the matrix (even pixel, even row, tile-aligned).
  * In ramp A these are the levels 0, 3, 2, 1, the four lowest of 16. So the thresholds of a byte are squeezed into 3/16 of its span (row 8, byte t1: `92 95 94 93`), and the reduced picture is nearly flat.
  * In ramp B the same four cells are the four blocks (0, 3, 2, 1 of 4: `92 9E 9A 96`): a proper 2 x 2 ordered dither on the half-size picture (`sensor_matrix_order.py --example 89 92 A2 D2`).
  * The argument does not depend on which of the two cell geometries is the real one (the sampled set is symmetric).
  * BGB agrees: with ramp A forced on the mosaic, the picture is posterised like the flat one (the last three images below: ramp B, ramp A, flat).

![](../sensor/dither_variants/lens_quadrants_montage.png)

Left to right: lens 8; lens 9 after 0, 1, 2 and 3 steps (ramp B); lens 9 at step 3 with ramp A and with the flat fill (`tools/jp/bgb_lens9_quadrants.py`: the plain shot is patched to start with `0xD7E3 = 0x0A` / `0x0B`, and for ramp A / flat the `0xD59C` default is patched; BGB's fake sensor picture changes from frame to frame, so the four quadrants show different frames). The effect ids `0x29-0x2C` / `0x49-0x4C` (each reduction mirrored inside its quadrant) and the whole effect table were run in BGB later (§16.28); the labels `Fx08-Fx0C` and `FxShared_ReduceBody_G0` are `C` since then.

**The option cross (C).** Left = ベタぬり (`0xD7EA`, `Mode14_State05_OptionDither`), Right = シャッター音 (`0xD7EC`, State06), Up = はんてん (`0xD7EB`: adds `0x20` / `0x40` to the effect id) and Down = パレット (`0xD7E9`: six XOR vectors).

* State `0x07`, `Mode14_State07_OptionFlipEffect`, is the panel opened by Up (はんてん); it closes on Down.
* State `0x08`, `Mode14_State08_OptionPalette`, is the panel opened by Down; it closes on Up. On leaving, it reloads the effect graphics from `wShootEffectSel` (`0xD7E9`, the palette's XOR vectors: `06:69ED`, `Shoot_LoadEffectGfxA`).
* The `STATE_14_*` constants carry the same names.

**Where MAME differs from this section or has no counterpart.**

* **Gain.** MAME: `14 + 1.5 G[3:0] + 6 G4` dB, so G = 9 is 27.5 and G = `0x0A` is 29.0 dB; the datasheet table of 18.8 has 3 dB steps above G = 8 (29.0, 32.0). MAME uses the formula in its log text only. The ROM goes up to `0x0A`. The datasheet value stays (I; I did not re-read the datasheet for this).
* **Registers 4 and 5 only when N = 0.** MAME adds 2 x 256 cycles and updates P/M only `if (!m_n[0])` (its comment says "not clear", the code tests "clear"). In the recordings **one row = the eight registers as the sensor received them** (introduction of §18) and the 203 rows with N = 1 (56 calibration, 147 live) carry P/M/X = 01/00/01 like the others: if the workbooks are raw (the CSV cannot tell if a cell was filled down), the real MAC-GBD sends registers 4-6 also with N = 1 and MAME's model is a simplification (I). **Settled (C, real):** the raw captures (§18.16) show all eight registers on the sensor bus in every capture, N = 1 included, and the read-out 512 M-cycles shorter when N = 1.
* **Capture time.** MAME: `31,166 + 5 x 256 (+ 2 x 256 if N = 0) + 16 C` units of four 4.194304 MHz clocks (about 0.95 us), for example 32,702 for C = `0x0010` and N = 1. Pan Docs (Game Boy Camera, "Game Boy Camera Timings", from AntonioND's measurements on a real cartridge) gives the same formula in M-cycles: `32,446 + (N = 1 ? 0 : 512) + 16 × exposure` (`31,166 + 5 × 256 = 32,446`), i.e. about 30.9 ms + 15.26 µs per exposure step (M-cycles at 1,048,576 Hz). **Measured here  (C, real, §18.16):** from the MAC-GBD's RESET to the end of READ, 32,441 + 16 C M-cycles with N = 1 and 512 more with N = 0, on 774 captures; the cores had 32,446 + 16 C for every N and take the N term since then.
* **Frame location.** MAME writes the result at RAM page 0 offset `0x100` (`0xA100`), `(128 x 123) / 8` tile-row pairs = 3,936 bytes, which is 352 bytes more than the 3,584-byte photo area `0xA100-0xAEFF`, and never writes `0xA000-0xA0FF`. The ROM's pixel test reads `0xA002` and `0xA082` (18.3, C), and on the real unit the offset searches answer to it (the O sequences differ from gain to gain, `sar_check_real.txt`), so the real MAC-GBD also fills the first tile row (I). MAME's offset is a simplification; where sensor line 0 lands in the 128-line frame of the real unit is not known (only a real capture could tell; closed, the sensor model replacing hardware tests).
* **123 lines.** MAME's header "128*123 pixel" and `SENSOR_HEIGHT = 123`: a second statement of the figure of §9, no measurement of the lines it never writes (y = 123-127).
* **Not in this section, and not testable with the recordings:** MAME makes RAM unreadable (reads `0x00`) and unwritable while a capture runs (the ROM polls bit 0 before it touches RAM at the 12 poll sites of 18.2; nothing contradicts it); registers answer to A6-A0 only; write-only registers read `0x00` (the ROM reads only `0xA000`); its TODOs say it does not know what the filters do at the image edge (it clamps the coordinates), whether a capture can be cancelled, or how the levels move during the sweep at start.

**Verdict.** Nothing in either source contradicts a C statement of this section. The open point of 18.9 that these sources touch (why lines 123-128, y = 122-127, read the clipping level, §9) is not settled by them, because both are models (bit 1 of `0xA000` is settled since, 18.9). Two things are new for the repository: the decoded cell order of the three dither writers (confirmed by the 1,024-cell rebuild) and the 2x2-block variant `0xD59C = 2`, which the outside sources do not know.

### 18.13 More recordings: a second camera, the Hello Kitty and prototype ROMs, a zeroed vector, a calibration under strong light

**Source.** The sensor repository (github.com/Raphael-Boichot/Play-with-the-Game-Boy-Camera-Mitsubishi-M64282FP-sensor): folder `Research on real camera 2024` (camera 1, the unit of 18.4-18.6; the boot, calibration and live workbooks there are identical, row for row, to the three used above) and folder `Research on real Camera` (camera 2, another unit; its probe wires are in another order, the workbooks are already decoded). The workbooks of both folders are in `sensor/recordings/` (the raw `.sal` captures and the saves stay in the sensor repository). `tools/jp/sensor_more_recordings.py` decodes them with `sensor_decode.rows_of` into `sensor/more_recordings/` (one CSV per recording, `calibration_vectors.csv`, `report.txt`).

**One offset per register set (C).** Both cameras run each live register set at its own offset O (reg 0), and each is the one its boot search found (18.4):

| register set | 0: H-edge G = 0 | 1: 2-D G = 0 | 2: 2-D G = 4 | 3: 2-D G = 8 | 4: positive G = 10 |
|---|---|---|---|---|---|
| camera 1 (live, 18.6) | `0xA2` | `0xA3` | `0xA5` | `0xA9` | `0xA5` |
| camera 2 (`Violent_exposure_change`) | `0xA9` | `0xA9` | `0xAB` | `0xAF` | `0xA7` |

The absolute values are those of each sensor; the pattern is the same: O rises with the gain (about +2 steps at G = 4, +6 at G = 8) and falls for the positive mode. Camera 2's boot gives `0xA9/AA`, `0xA9/AA`, `0xAB`, `0xAF`, `0xA9` for the five searches: 4 of 5 equal the live offsets, register set 4 is 2 steps away (another session). Its `Violent_exposure_change` crosses all four register-set boundaries up and down (reloads `0x0048`, `0x0D80`, `0x3500`, `0x8500` up, `0x001F`, `0x0B00`, `0x4500`, `0x8C00` down, as in 18.6).

**What the calibration is for (I, consistent with the C facts above).** The dark level of the sensor depends on the gain and the edge mode, so without an offset per register set the black point would jump each time the auto-exposure changes register set. The vector holds one black reference per register set (18.5), each boot re-trims the five offsets to those references, and at a register-set switch the exposure is reloaded so that exposure x gain stays close (18.6): the picture passes from one register set to the next without a visible jump. Not exact: exposure x gain still steps by +10-50 % / -14-31 % (a hysteresis), and register sets 1-3 are trimmed in H-edge mode (E = 2) as a stand-in for the 2-D mode they use (18.4).

**The vector moves the offset (C/I).** With the vector of camera 1 zeroed (`00_save.sav`: twelve `0x00`, checksums `0x00 0x00`, invalid), the ROM keeps the built-in default vector in WRAM (18.4; only twelve `0xAA` triggers a calibration, the same holds for the `0xFF` pattern of `Save_injector.m`). The default differs from that camera's own vector mainly in byte 10, the reference of register set 3 (`0x7D` against `0x79`). In that live session register set 3 ran at `0xAB` instead of `0xA9`, the four other register sets at the same offsets as with the camera's own vector: +4 on one reference, +2 steps (64 mV) on that register set's offset. (The boot of that session is not in the recording: the default vector is the ROM's documented fall-back, I.)

**The factory calibration needs darkness (C).** Camera 2 recorded the factory calibration twice. In ordinary light it is the pattern of 18.5 (164 captures: offsets `0xA9-0xB1`, threshold scans of 3-8 captures, 22 for the last). Under a strong light source it takes 540: from the first 2-D point (35.2 ms; datasheet: 36.9 ms) on, the offset searches must lower V (reg 7 = 3 → 2 → 1, the V step of 18.3, never seen in the other recordings) and end on `0x93-0x9F` instead of `0xAB-0xB1`, and the threshold scans run 15 to 94 captures. Such a run measures other references and stores them; every later boot then trims the offsets to those references. The long exposures of part 1 (35.2-500 ms (datasheet: 36.9-524 ms), 18.5) only make sense in the dark, which is where the factory calibration must have been made. That camera's vector was not saved; a third camera, calibrated three times from a blank record, gives the bytes (next paragraph).

**Three calibrations of one camera in different light (C, hardware).** Camera `CE10245109` (international ROM) was calibrated three times, each time from a save filled with `0xAA` (so the boot ran the factory calibration, `Cam_FullCalibration`, §6; after the power cycle the game formatted every slot, as for any blank save): in the dark, under an intense light, and in light that changed during the run. The three records (`sensor/calib_vectors_light_CE10245109.csv`, made by `tools/jp/calib_vector_bands.py`; the four saves, the three calibrated ones and the blank `0xAA` save they started from, are in `sensor/calibration_saves/`, kept as examples: they hold no photo):

| calibration | slots 0-3 (H-edge, E = 0) | slots 4-10 (H-edge, E = 2) | slot 11 (positive) | checksum | register-set references 0-4 (probe gain 0) | steps between register sets |
|---|---|---|---|---|---|---|
| ROM default vector | `7E 7F 7F 7F` | `7E 7D 7E 7E 7D 7E 7D` | `6A` | | `7E 7E 7D 7D 6A` | 0, −1, 0, −19 |
| camera 1 (below) | `7E 7D 7D 80` | `7D 7C 7D 7B 7C 7B 79` | `6A` | `D0 10` | `7E 7D 7C 79 6A` | −1, −1, −3, −15 |
| `CE10245109`, dark | `7E 7E 7E 7E` | `79 79 78 76 73 70 67` | `68` | `97 25` | `7E 79 73 67 68` | −5, −6, −12, +1 |
| `CE10245109`, intense light | `27 2C 4E 5B` | `27 33 5D 6D 80 9A BD` | `B3` | `B7 51` | `27 27 80 BD B3` | 0, **+89**, **+61**, −10 |
| `CE10245109`, varying light | `27 2B 4D 7D` | `77 74 5D 6D 66 49 BC` | `B3` | `FC 52` | `27 77 66 BC B3` | **+80**, −17, **+86**, −9 |

What the bytes show (C): all three records have valid checksums and an equal echo, so **the ROM accepts every one of them** and uses it at every boot; nothing makes it fall back to the default vector (that happens only for an invalid record, §6), and the tolerance bytes `0xAFF0-0xAFF1` stay `0xAA` as for camera 1. The dark calibration has the shape of camera 1's and of the default vector: every reference within `0x67-0x7E`, falling slowly with the gain. Under light the references leave that range in both directions: `0x27` for the low-gain slots (a threshold scan of `0x81 − 0x27` = 90 captures, the "15 to 94 captures" of camera 2's strong-light recording above) and `0x80-0xBD` for the high-gain and positive slots, where the scan had to go up from `0x80` because the lit pixels were already above the flat threshold. The varying-light record is a mixture (slot 3 `0x7D`, slots 4-5 `0x77 0x74`: dark-like; the others light-like): the slots are measured one after the other, so each holds the light of its own moment.

What the camera does (C, hardware): with the dark calibration the camera behaves normally; with the intense-light or the varying-light calibration, photos in changing light show **violent jittering**. This is the spoiled-vector case described below, now with known bytes. Mechanism (I, from §18.4 and §18.6): each boot finds for each register set the offset that puts the black level at that register set's reference, so the black points of neighbouring register sets differ by about half an offset step per reference unit (the zeroed-vector session: +4 → +2 steps). The dark record steps by 1-12 units between register sets, the light records by 61-89 units, about 30-45 offset steps (1-1.4 V at 32 mV, more than the 5-bit range of O can follow): the picture jumps far beyond the hysteresis of the register-set switch at those boundaries, so the next metering crosses back and the loop flips between the two register sets. The probe gain chosen at boot (light dependent, §18.4) selects other slots but keeps steps of 30-90 units for the light records. Like every vector, these stay until the next calibration: a camera calibrated in the light keeps jittering until it is calibrated again from a blank record in the dark.

**Four calibrations at four temperatures (C, hardware).** The same real camera was calibrated in a freezer, outdoors, in a room and on a radiator, each time from a save filled with `0xAA` (`sensor/calibration_saves/`, `calibration_temp_*.sav`). All four records are valid. The table is part of `sensor/calib_vectors_temperature.csv`, written by `tools/jp/calib_temperature.py`.

| temperature | slots 0-3 (H-edge, E = 0) | slots 4-10 (H-edge, E = 2) | slot 11 (positive) | register-set references 0-4 (probe gain 0) |
|---|---|---|---|---|
| −11.5 °C, in a freezer | `7D 7D 7D 7C` | `7A 78 76 75 74 71 67` | `6D` | `7D 7A 74 67 6D` |
| +7.0 °C, outdoors | `7C 7E 7E 7E` | `79 78 77 76 72 70 67` | `6C` | `7C 79 72 67 6C` |
| +16.9 °C, in a room | `7C 7E 7E 7D` | `79 78 76 76 74 73 68` | `6B` | `7C 79 74 68 6B` |
| +37.2 °C, on a radiator | `7D 7D 7D 7C` | `7A 79 78 75 74 72 68` | `68` | `7D 7A 74 68 68` |

* **Only byte 11 follows the temperature clearly (C).** It is the positive image at G = 10, whose offset is found with the longest exposure of the factory calibration (500 ms). It falls at every step, by 5 units over 48.7 °C, about 1 unit per 10 °C.
* The eleven other bytes move by 3 units at most, without a clear trend.
* **The dark current explains byte 11 (I).** In the core's sensor model, a factory calibration in the dark with more dark current lowers byte 11 first: `6D` at 0.010 V/s, `6A` at 0.011, `67` at 0.013. Bytes 0-7 stay within 1 unit in the same range (same CSV, rows `factory`).
* The implied change of dark current is about 25 % over the whole range. That is small for a silicon sensor, and these calibrations cannot say why: the temperature of the chip itself was not recorded.

**What a vector made at another temperature costs (core, sensor model).** Each vector was booted with the lens covered (same CSV, rows `boot`):

| vector made at | offsets of register sets 0-4 after the boot |
|---|---|
| −11.5 °C | `22 21 21 21 25` |
| +7.0 °C | `21 20 20 21 25` |
| +16.9 °C | `21 20 21 22 24` |
| +37.2 °C | `22 21 21 22 23` |

* Register sets 0-3 move by one offset step at most. Register set 4, used in the darkest scenes, moves by two steps (64 mV) between the extremes.
* The light effect above is far larger: 61 to 89 units between neighbouring register sets, against 5 units here. A calibration at any of these temperatures gives a usable vector; a calibration in light does not.
* **The boot does not measure the dark current.** Its searches use a 0.244 ms exposure, and the five offsets stay the same in the model for a dark current from 0 to 0.044 V/s. The dark current adds to the picture only at the long exposures, and the factory vector holds the only correction for it, made at the temperature of the factory calibration (I).

**The vector of camera 1 (C).** `Calibration_procedure.sav` (vector and checksums all `0xAA`) and `Calibrated_Camera.sav` are the same camera before and after: `7E 7D 7D 80 7D 7C 7D 7B 7C 7B 79 6A`, checksums `0xD0 0x10` (Σ + `0x0D`, XOR + `0x23`), both copies equal; the two tolerance bytes `0xAFF0-0xAFF1` stay `0xAA` (the calibration does not write them; retail saves hold `0x1B 0x13`). 11 of 12 bytes are within ±1 of the prediction made from the scan lengths (18.5); byte 3 is off by 2.

**A spoiled vector (hardware observation).** One camera had a calibration vector that was corrupted but carried valid checksums (so the ROM used it); its register-set transitions *jittered*. The SRAM was lost, so the bytes are not known. It is what the mechanism predicts (I): a wrong reference gives one register set a wrong offset, the picture jumps at that register set's boundary, and when the jump exceeds the hysteresis of the register-set switch (18.6) the next metering crosses the boundary back, so the loop flips between two register sets near that light level. A test is in §19.10.

**Other ROMs (C).** The Hello Kitty ROM (`Pocket Camera (Hello Kitty)`) gives a boot identical, row for row, to the retail one, the same live offsets and the same register-set reloads: same calibration, same auto-exposure (and probably the same cartridge hardware). The prototype (`DEBAGAME`, `roms/prototype_debagame/`) uses one register set only (reg 1 `0xE4`, reg 7 `0x03`, reg 0 `0x8B` in all 128 captures), never changes register set, and moves the exposure in coarse steps (x 0.5 to x 2): no per-register set offsets, no use of a vector. The calibration of the retail ROMs came after that prototype.

### 18.14 The prototype's sensor source, left as plain text in its ROM

**What is there (C).** The prototype ROM (`Pocket Camera Prototype (Japan)`, md5 `19b50a5f...` as dumped, `1d8097de...` for the header-patched BGB copy, `roms/prototype_debagame/`) holds about 160 KB of leftover text from the developers' build in Shift-JIS: assembly source with Japanese comments (banks `0x1E`, `0x1F`, `0x24`-`0x27`, several copies of the same files at different stages), symbol listings of the source files (`siowork.dmg`, `f_screen.dmg`, `gallery.dmg`, `def.dmg`, `equ.dmg`, `bk7.dmg`, banks `0x12`-`0x15`) and `DEFB` data tables. The two listings that TCRF shows (https://tcrf.net/index.php?title=Proto:Game_Boy_Camera&oldid=1982808, section Source Code) are two of these copies: `26:4200-7FFE` and `27:4001`-`28:41FF` (`roms/prototype_debagame/assets/tcrf_source_proto.csv`, `Unused_TCRF_AsmSource1` / `2`). The sensor driver is in them: `BIT_COUNT`, `SET_DITH_MATRIX`, `REGISTER_SETTING`, `GET_OFFSET`, `CHECK_BLACK`, `OFFSET_DOWN`, `TRANSFER_TO_BUF`, the exposure loop (`LINE_CHECK`, `SCREEN_CHECK`) and the dither and contrast tables. The compiled `CHECK_BLACK` (bytes `AF EA 00 40 21 70 A7 1E 10 2A FE FF 20`) is in the prototype's bank 0 at `00:37B8`, the copy that runs, with stale copies at `1D:5FAF`, `20:7463`, `2C:7478`; the retail ROM has none of these byte patterns. Only short excerpts are quoted here; the text is Nintendo's.

**`GET_OFFSET`, the prototype's dark level (C).** Names: `CNTR0`-`CNTR5` = `0xA000`-`0xA005`, `B_CNTRn` their WRAM copies, `TH000`... the 48 matrix bytes from `0xA006`.

| step | prototype source (comment translated) | retail (18.3-18.5) |
|---|---|---|
| threshold | the whole matrix = `0x55`, "set the threshold to `0x55` (1 V)"; `0x80` for mode 6 in the bank-0 version (`00:3737`: `ld b,$80 / ... cp $06 / jr z / ld b,$55`), `0x70` (and `0x55` for mode 6) in the copies of banks `0x1D`, `0x20`, `0x2C` and in one text copy | the vector byte of the register set (boot), `0x80` (factory part 1) |
| exposure | `0x0021` (0.50 ms; datasheet: 0.53 ms), "set the charge time to `0x0021`"; `0x0000` in one older text copy (the datasheet's optical black) | `0x0010` (0.244 ms; datasheet: 0.256 ms) |
| search | offset from `0x3F` ("initial offset `0x3F` (+`0x1F`)") down one step per capture: `OFFSET_DOWN` goes +31 … 0, then −1 … −31 and stops at −31 | 8-capture successive approximation (`Above` / `Below` tables) |
| criterion | `CHECK_BLACK`: "black level reached?": every byte of the probe area `0xFF` (every pixel black) | at least 9 of 12 pixels black |
| probe area | `0xA770`, 16 bytes = one whole tile: 64 pixels, x 56-63, y 56-63 (the middle of the frame) in the running version; `0xAD0A`, 2 bytes in each of 16 tiles = one line of 128 pixels at y = 109 in one older copy | 12 pixels, x 1-3, y 1-4 (hidden top lines) |

**When the prototype runs it (C, BGB; `tools/proto_bgb_offset_search.py`).** The compiled copy is `Sensor_FillDitherFlat` (`00:3732`, with `CHECK_BLACK` `00:37B8` and `OFFSET_DOWN` `00:37D8`), and its only caller is `PARA_SET` (`00:0F0A`), which no instruction calls (it is reached through the screen dispatch). In BGB, from a blank save: choosing MOVIE TEST in the menu runs `PARA_SET` once with GAME_SEQ = `0x02`, then GAME_SEQ becomes `0x06`; B back to the menu and A again runs it a second time; Select (next image mode), Start, Right and Up held (contrast, brightness) do not; the menu alone (control) never runs it. Register 0 goes `0xA0` (`ParaSet_ByMode`), then `0xBF` and one step down per capture to `0xA0`, `0x81` … `0x9F` (63 steps; BGB's picture never reads black, §18.9). So the prototype re-finds its offset at each entry into the live screen, never at power-on, and keeps no reference.

`GET_OFFSET`'s header says "the threshold is changed, so set the dither afterwards". The source confirms the polarity used in §19.3: the loop lowers the offset ("lower the offset and repeat") until the probe area turns black, so a lower O gives a darker output.

**The exposure loop (C).**

* **The source text** counts the 1 bits of the middle 8 x 7 tiles in a checkerboard ("count the 1s of the middle 8 x 7 characters, checkerboard, 448 bytes"). A `ZENTAI` assembly switch counts the whole screen instead.
* **The compiled code that the prototype runs does not** (C, code: `SCREEN_CHECK` `00:33DA`, called by `Akarusa_Apply` with DE = `0xA000`).
  * It makes 28 rounds of 8 `BIT_COUNT` reads, 0x14 or 0x04 bytes apart after each 2-byte read: 224 reads, 448 bytes, `0xA000-0xADFF`.
  * Every tile of tile rows 0-13 gives one 8-pixel row, staggered (rows 0, 3, 6, 1, 4, 7, 2, 5 over 8 tiles). So each of the lines 0-111, the hidden top lines 0-7 included, is read in two tiles (16 of its 128 pixels), all reads with the same weight (I: the `ZENTAI` build).
  * The retail loop reads 168 rows in lines 24-103 and counts 120 of them twice (§10).
* **The correction.** The source scales the count to 0-`0xA8` and compares it with `AKARUSA` ("the target number of black dots, 0-A8"). It lengthens or shortens the charge time by `e >> s`, with `s` from two tables (`CHG_TIME_TBL_U`, `CHG_TIME_TBL_D`). It saturates at `0xFFFF` and forces `0x0021` below it ("below 21H cannot be used").
* **The count.** `BIT_COUNT` adds the pixels as 0, 1, 2, 3 through a 256-byte popcount table at `0x3E00`. The retail metering sums popcount(plane 0) + 2 x popcount(plane 1) the same way, with its table at `0A:7300`.
* The prototype recording of camera 1 (18.13) never goes below `0x0022`, and moves the exposure in coarse steps, as this code does.

**Register modes (C).** `REGISTER_SETTING` takes a mode in the low nibble (0 negative image, 1 horizontal edge enhancement, 2 vertical, 3 2-D, 4-6 edge extraction) and an edge strength in the high nibble: reg 1 = `0x02`, `0x22`, `0xC2`, `0xE2`; reg 7 = strength x 16 + V with V = 3 for weak edges (as in all retail captures), 4 or 6 for stronger ones; `0xA000` = `0x02` for the negative image and horizontal enhancement, `0x00` for the vertical and 2-D modes. **I:** with N = 1 (the vertical and 2-D modes) the sensor ignores P and M, and those are exactly the modes where the developers clear bit 1 of `0xA000`: support for bit 1 being a P/M selector written by software (18.2), not a status bit.

**Threshold scale (I).** "`0x55` (1 V)" gives about 11.7 mV per threshold step and puts `0x80` at 1.5 V, the reference voltage V = 3 of every retail measuring and live capture. On that scale camera 1's vector bytes `7E`-`79` sit 20-80 mV below the reference and `6A` about 0.25 V below (§19.6).

**Dither tables (C for the names and values, I for the match).** `SET_DITH_MATRIX` builds the 48 thresholds from a contrast row of six bytes (`S0 S1 S2` bases, `W0 W1 W2` widths) and a 4 x 4 order. The orders:

* `NO_DITHER_PAT` (all 8: no dither, the retail variant 0);
* `BAYER_PAT` (`0 8 2 A / C 4 E 6 / 3 B 1 9 / F 7 D 5`: the retail 4 x 4 Bayer order of 18.12 transposed, rows for columns);
* `HARF_PAT`, `SCREW_PAT`, `SCREW2_PAT`, `TYUUKAN_PAT` ("intermediate"), `CONCENT_PAT`;
* test shapes ("H", diagonal lines, a cross).

In the compiled bank 0 of the prototype (C): the contrast rows are at `00:3862` (131 rows), the 12 order patterns at `00:3C9A-3D59`, and the popcount table of `BIT_COUNT` at `04:4100` (not `0x3E00` as in the text copy). The controls and the remaining tables are in `roms/prototype_debagame/README.md`.

### 18.15 Why the vector has 12 bytes for 5 register sets, and which gain each register set uses

**Five register sets, never more (C).** The live loop has exactly five register sets (18.6): the register-set switch code reads five (V, O) pairs, `0xD5C1-0xD5CA`, and nothing reads a sixth; the only gains it loads are those of the five register sets. The fast calibration sanity check re-measures all 12 references but compares only slots 10 and 11 with the save (§8). The prototype goes the other way, with a single register set and no switch between sets (18.13). So the 12 bytes of the vector are not 12 register sets.

**Twelve references, five used at each boot (C for the selection, from the code; table of §6).** The factory calibration measures one black reference for every register set the camera could end up using; the gain probe of each boot (18.4) then picks the five that match the winner G (`0xD588`, 0-3; `0xD589` = 4 when G = 0 or 1, 5 when G = 2 or 3):

| live register set | live mode (18.6) | reg 1 loaded by the register-set code | gain | slots measured for it | slot used at boot |
|---|---|---|---|---|---|
| 0 | H-edge enh. 50 % | `0xD588 \| 0x20` (`Cam_MainDispatch_EnterBand0`, `0A:4138`) | G = 0 / 1 / 2 / 3 (the probe result) | 0-3 (gain 0-3) | slot G |
| 1 | 2-D edge enh. 50 % | `0xD588 \| 0xE0` (`Cam_MainDispatch_EnterBand1`, `0A:40BA`) | G = 0 / 1 / 2 / 3 | 4-7 (gain 0-3) | slot 4 + G |
| 2 | 2-D edge enh. 50 % | `0xD589 \| 0xE0` (`0xE4` / `0xE5`) | G2 = 4 (when G = 0, 1), G2 = 5 (when G = 2, 3) | 8, 9 (gain 4, 5) | slot 8 or 9 |
| 3 | 2-D edge enh. 50 % | `0xE8` | G = 8, every camera | 10 (gain 8) | slot 10 |
| 4 | positive image | `0x0A` | G = 10, every camera | 11 (gain 10) | slot 11 |

4 + 4 + 2 + 1 + 1 = 12. At any boot 7 of the 12 references are idle. The calibration runs once, before any later boot's probe result is known, so it stores a reference for every gain the probe could choose. (The references themselves are measured in the boot-search modes, H-edge 100 % standing in for the 2-D mode of register sets 1-3, 18.4.)

**So two cameras can run their first three register sets at different gains (C for the code, I for when it happens).** Register sets 0-2 follow G, register sets 3 and 4 are the same on every camera. G is not stored: the probe runs at every boot, so the same camera could in principle take another G on another day. Observed: both real units of the bus recordings passed at G = 0 at every boot (reg 1 `0x20 0x20 0x24 0x28 0x0A` for the five searches); BGB, whose fake picture fails every probe, ends on G = 3 (`0x23 0x23 0x25 0x28 0x0A`). No real camera has yet been seen with G > 0. **I:** the probe compensates the spread between sensors, so a less sensitive (or aged) sensor would fail at G = 0 and settle on G = 1 or more; light on the test pixels moves the boot offsets only from about 26 lx at the sensor face and the probe takes G = 0 at every light in the sensor model, which replaces a real-camera test (§19.10). A check needing no bus recording: read WRAM `0xD588` after power-on on several cameras.

**The fast calibration sanity check sees two of them (C, §8).** It re-measures all 12 references but compares only slots 10 and 11 (GAIN8, GAINA: register sets 3 and 4) with the stored ones, against the tolerance bytes `0xAFF0-0xAFF1`; it never writes the save.

**Consequence for a spoiled vector (C/I, 18.13).** Changing G selects other slots for register sets 0-2 only, so a vector spoiled in every slot, like the intense-light record of `CE10245109`, keeps register-set steps of 30-90 units whatever the probe picks.

### 18.16 The raw sensor-bus captures: timing, and the cores' model (C, real)

The raw logic-analyser captures behind the workbooks of §18 and §18.13 are next to them (`sensor/recordings/camera1_2024/*.sal`: camera 1, 2024: boot, factory calibration, live view and a zeroed vector with the Japanese ROM, live view of the prototype and of the Hello Kitty ROM, the Hello Kitty boot; `sensor/recordings/camera2/*.sal`: camera 2: boot, two factory resets, normal use, violent exposure changes; with their Matlab / Octave decoders). `tools/sal_read.py` reads them, `tools/sensor_sal_check.py` decodes them (`sensor/real_datalogs_captures.csv`, one row per capture, and `sensor/real_datalogs_check.txt`). The channels, found from the signals: 0 START, 1 SIN, 2 LOAD, 3 RESET, 4 XCK, 5 READ (6: one-sample spikes, 7: nothing).

* **The workbooks are the raw bus, register for register.** 3,332 captures are decoded from the wires: 983 of camera 1, 2,349 of camera 2. The power-on glitches and the captures cut by the end of a recording are left out. They give the eight registers of every row of `sensor/*_rows.csv` and `sensor/more_recordings/cam*_*.csv`, in order. So every check made on the rows (§18.4-18.15, §19) stands on raw data. Rows per recording (a missing row is the capture the recording cuts):
  * camera 1: 172 / 172 calibration, 207 / 208 live view, 58 / 58 boot, 209 / 210 zeroed vector, 127 / 128 prototype, 152 / 153 Hello Kitty live view, 58 / 58 Hello Kitty boot;
  * camera 2: 58 / 58, 164 / 164, 540 / 540, 859 / 860, and 675 / 675 for the violent changes, whose workbook starts at capture 53, 16.7 s into the recording.
* **One capture on the bus.** RESET low for about 2 µs; the 8 registers as 8 × 11 bits on SIN (3 address bits, then 8 data bits, most significant first, one bit per XCK period, LOAD high on the 11th): registers 1, 2, 3, 4, 5, 6, 7, 0, **all eight every time, N = 1 included**; START 171.7 µs after RESET; READ goes high 4.8 µs + 16 C M-cycles after START (the exposure: 15.2612 µs × C + 4.78 µs over the 762 captures of camera 1 with C > 16, largest residual 0.7 µs; camera 2: the same, 1,393 captures); READ stays high while the sensor sends its pixels; then RESET again.
* **XCK = 1,048,576 / 2 Hz** (1.9077 µs on this analyser: both cameras' crystals read 156-158 ppm slow against it, the same ratio as the exposure step).
* **The read-out depends on N.** 16,384 XCK periods (128 × 128) when N = 0, 16,128 when N = 1 (reg 1 = `0xE0`-`0xE8`, the 2-D mode): 256 periods, 512 M-cycles, fewer. From RESET to the end of READ: **32,441 + 16 C M-cycles with N = 1, 32,953 + 16 C with N = 0** (in camera M-cycles, to ±1; the same on both cameras). Pan Docs' busy time, 32,446 + (N = 1 ? 0 : 512) + 16 C, counted from the CPU's write to `0xA000`, is the same sequence (the write comes a few M-cycles before RESET; the busy bit itself is not on these wires).
* **The cores' model, corrected.** `coverage/src/cam_model.h` and the three cores held `0xA000` bit 0 for 32,446 + 16 C M-cycles whatever N; they add 512 when N = 0 (`GBCAM_CAPTURE_TIME=old` for the old constant: the traces and campaigns committed before were made with it, and the consistency check reruns the deterministic ones, the Hello Kitty forced runs and 15-puzzle campaign, with it; rerun with the N term, the forced runs execute 36 bytes fewer and read 75 more). The ROMs use N = 0 in the positive and H-edge modes (reg 1 `0x00`, `0x0A`, `0x2x`): their captures took 0.49 ms longer on hardware than in the core.
* **The live view's rhythm.** With short exposures the Japanese ROM starts a capture every 7 frames (117.2 ms) on the real camera, as in the core; longer exposures stretch the period by whole frames (8 frames at C = 4,374, 12 at 8,863, 21 at 17,965).

