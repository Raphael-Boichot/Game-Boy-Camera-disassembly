[README](../README.md) · [Section index](index.md)

## 19. The Game Boy Camera and its sensor: how the camera drives the M64282FP, and how to do the same

> **What this page is.** The guide to the sensor of the Game Boy Camera, from power-on to a photo: what the camera does, why, and how to do exactly the same in your own program. It is written for a programmer who knows the Game Boy and a little C with GBDK-2020 (for example someone changing a homebrew camera program such as [gb-photo](https://github.com/untoxa/gb-photo)), and for anyone who wants to understand the sensor. The code blocks are C in the GBDK-2020 style, written for this page from the camera's routines and checked against them (`tools/jp/sensor_guide_code_check.py`: the tables, the search rule and the metering pattern against the ROM and BGB, and one GBDK-2020 build of all the blocks); they are not the camera's listing. Addresses, listings and the detailed evidence stay in the sections each paragraph names: §6 (the calibration record in SRAM), §7 (the dither matrix), §8 (the two hidden boot screens), §9 (the masked lines), §10 (the metering), §18 (the registers and the bus recordings of real cameras). Tags follow [CONTRIBUTING.md](../CONTRIBUTING.md#evidence-rules): **C** = confirmed, by the code (the ROM read), the core (the project's emulator), BGB or the hardware (real cameras and bus recordings); **I** = inferred; **?** = open. Times are given at the camera's clock first, with the datasheet's nominal value in parentheses (§21.4).

The Game Boy Camera uses a Mitsubishi M64282FP CMOS sensor. Its artefacts and the ways to drive it have been covered by other projects, such as the [DashBoy Camera](https://github.com/Raphael-Boichot/Mitsubishi-M64282FP-dashcam). Driving the sensor is not hard, even with its poor datasheet. Knowing what the camera does with it is: the interesting part happens in the background and was first seen by [logging the sensor bus](https://github.com/Raphael-Boichot/Play-with-the-Game-Boy-Camera-Mitsubishi-M64282FP-sensor), and the [calibration vector](https://github.com/Raphael-Boichot/Inject-pictures-in-your-Game-Boy-Camera-saves) that the camera keeps in its SRAM was known long before what it means. The disassembly now gives the whole story, and this page tells it.

![The sensor surface: the 128 x 128 frame, the two 12-pixel test squares A (tile 0) and B (tile 8), the 168 metering reads of the auto-exposure, the shown photo and the saturated masked lines 122-127; the prototype's metering and probe tile for comparison](../sensor/sensor_guide_surface.png)

*Figure (C for the positions, from the ROM bytes; `tools/jp/sensor_guide_figs.py`).* What the camera reads in each capture. Square A (tile 0) is read by the gain probe, the five boot searches and the threshold scans of the factory calibration and of the sanity check; square B (tile 8) only by the twelve offset searches that open the factory calibration and the sanity check (§19.3). The blue rows are the 168 reads of the auto-exposure metering (§19.8). Lines 122-127 are masked pixels: on a real sensor they read a flat saturated level, not black (one real frame, §9); nothing reads them. The detailed map with the SRAM addresses is in §18.3. On the right, for comparison, the prototype `DEBAGAME` (C, its code): 224 metering reads spread evenly over lines 0-111, all counted once, and a black-level probe of one whole tile in the middle of the picture (§19.9).

### 19.1 The hardware: CPU, MAC-GBD, sensor

```mermaid
flowchart LR
  CPU["Game Boy CPU<br/>(the camera's code: ROM bank 0x0A)"] -- "writes 0xA000-0xA035<br/>(RAM bank 0x10)" --> MAC["MAC-GBD<br/>(camera chip in the cartridge)"]
  MAC -- "8 sensor registers,<br/>serial, at each capture" --> SEN["M64282FP sensor<br/>128 x 128 analog pixels"]
  SEN -- "analog pixel voltages" --> MAC
  MAC -- "each pixel compared with<br/>3 thresholds of the 4x4 matrix<br/>= 2-bit pixels in SRAM bank 0" --> CPU
```

* The program never talks to the sensor. It selects RAM bank `0x10`, writes five registers and a 48-byte **matrix** into the MAC-GBD, starts a capture by writing `0x03` to `0xA000`, and waits until bit 0 of `0xA000` reads 0 (C, code and hardware; §18.2).
* The MAC-GBD sends the eight sensor registers (the program supplies five; P, M and X go out as `01 / 00 / 01` every time), lets the sensor expose, reads the analog pixels and **turns each one into 2 bits by comparing it with three thresholds** taken from the matrix (16 cells x 3 thresholds, the cell of a pixel at (x, y) being 4 (y mod 4) + (x mod 4)). The result lands as Game Boy tiles in SRAM bank 0 (C, code and hardware; §18.2, §18.12).
* So the camera sees through a comparator. Every measurement the camera makes is a question of the form *is this pixel's voltage below this threshold?*, and every adjustment is a register change that moves the voltages.

**The registers.**

| MAC-GBD address | sensor register | what it sets | values the camera uses |
|---|---|---|---|
| `0xA000` | (control) | write `0x03` to start a capture; bit 0 reads 1 while the capture runs | `0x03` at every capture |
| `0xA001` | reg 1: N, VH, G | edge mode and analog gain (gain index G; the camera uses G = 0-5, 8 and 10) | `0x20 \| G` H-edge, `0xE0 \| G` 2-D edge, `0x0A` plain positive image at G = 10; `0x00-0x02` in the gain probe |
| `0xA002-0xA003` | reg 2-3: C | exposure time, big-endian: C x 15.26 µs (datasheet: C x 16 µs) | `0x0010` = 0.244 ms (0.256 ms) for every measurement; `0x0010-0xFFFF` (up to 1.0 s) in the live view |
| `0xA004` | reg 7: E, I, V | edge ratio E, invert I, reference voltage V (x 0.5 V) | V = 3 (1.5 V) in normal use, 5 in the gain probe; E = 0 live, E = 2 in some measurements; I = 0 |
| `0xA005` | reg 0: Z, O | zero-point mode Z and **offset O**: 5 bits of magnitude and a sign bit, 32 mV a step | `0x80 \| O` (Z = 10) everywhere; `0xA0` = 0 V, `0xBF` = +0.99 V, `0x9F` = −0.99 V; Z = 00 once per gain-probe trial |
| `0xA006-0xA035` | (the MAC-GBD's matrix) | the 48 thresholds of the 2-bit quantiser | one value in all 48 bytes for every measurement; a dither ramp for pictures |

A **register set** below means one combination of reg 1, reg 7 and reg 0 used together; the live view has five of them, each with its own range of exposures (C, code; §18.2, §18.6). The datasheet names, the conversions and the points where the datasheet is wrong are in §18.2 and §18.8.

![The sensor registers field by field, coloured by who sets each field and when, and the 16-byte calibration record coloured by use](../sensor/sensor_guide_registers.png)

*Figure (C, code and hardware; `tools/jp/sensor_guide_figs.py`).* Every field of the eight sensor registers and of the MAC-GBD: constant, sent by the MAC-GBD, set by the register set, found at every power-on (O and V, one pair per register set), changing every frame (C and the matrix), or never used (I). Below, the calibration record of §19.5: the five vector bytes used at every boot by a camera whose gain probe gives G = 0 (every camera recorded), the seven used only if it gives G > 0, the tolerances and the checksum.

**The offset O in one sentence (I, from the datasheet and the recordings):** O shifts the analog output of every pixel before the comparator; it decides where black sits against the matrix thresholds. Its right value depends on the sensor unit (camera 1 runs around `0xA2-0xA9`, camera 2 around `0xA7-0xAF`, §18.13), on the gain and on the edge mode, which is why the camera searches it.

**The frame (C, code and hardware; §9, §18.3).** A capture fills `0xA000-0xAFFF` of RAM bank 0 with 16 x 16 tiles of 8 x 8 two-bit pixels: 128 lines. Lines 0-7 (the first tile row) are never shown; the camera reads its 12 test pixels there. Lines 8-119 are the photo (128 x 112). Lines 120-127 are not shown either (lines 122-127: the masked pixels of the figure above).

**How long a capture takes (C, hardware; §18.16).** 32,441 + 16 C machine cycles from the start when N = 1, 512 more when N = 0 (one machine cycle = 1 / 1,048,576 s): about 31 ms for a 0.244 ms measuring capture.

**The basic calls in GBDK-2020** (used by every block below):

```c
#include <gb/gb.h>
#include <stdint.h>

/* The same CPU addresses reach two different things, chosen by the cartridge RAM bank:
   bank 0x10 = the MAC-GBD registers, bank 0 = the last captured frame. */
#define CAM ((volatile uint8_t *)0xA000)   /* RAM bank 0x10: CAM[0] control, CAM[1..5] registers, CAM[6..0x35] matrix */
#define PIC ((volatile uint8_t *)0xA000)   /* RAM bank 0: the frame, 16 x 16 tiles of 16 bytes          */

/* The MAC-GBD registers cannot be read back, so the camera keeps a copy of reg 7 (wCamA004Shadow);
   the V steps of the offset search (19.4) start from that copy, not from the register. */
static uint8_t reg7_copy;

void cam_open(void) {
    ENABLE_RAM;                        /* cartridge RAM on (MBC register 0x0000 = 0x0A) */
    SWITCH_RAM(0x10);                  /* bank 0x10: the camera registers */
}

void cam_set_exposure(uint16_t C) {    /* C x 15.26 us; 0x0010 = 0.244 ms for every measurement */
    CAM[2] = C >> 8;                   /* reg 2: high byte */
    CAM[3] = (uint8_t)C;               /* reg 3: low byte  */
}

void cam_set_reg7(uint8_t r7) {        /* reg 7 = E (bits 6-4), I (bit 3), V (bits 2-0) */
    CAM[4] = r7;
    reg7_copy = r7;
}

void cam_fill_matrix(uint8_t t) {      /* a flat matrix: all 48 thresholds = t, so every pixel is 0 or 3 */
    for (uint8_t i = 0x06; i < 0x36; i++) CAM[i] = t;
}

uint8_t offset_reg(int8_t O) {         /* reg 0 for an offset O of -31..+31 steps of 32 mV */
    /* bits 7-6 Z = 10 (zero-point clamp on), bit 5 = sign (1 = positive), bits 4-0 = |O|:
       0xA0 = 0 V, 0xBF = +31 steps (+0.99 V), 0x9F = -31 steps (-0.99 V) */
    return 0x80 | (O >= 0 ? 0x20 | O : -O);
}

void cam_capture(void) {
    CAM[0] = 0x03;                     /* bit 0 = start; bits 2-1 = 01 (P / M), as the camera always writes */
    while (CAM[0] & 0x01) ;            /* bit 0 reads 1 until the frame is in RAM bank 0 (about 31 ms at 0.244 ms) */
}
```

### 19.2 The camera in a nutshell

```mermaid
flowchart LR
  F["Factory calibration<br/>(once, in the dark)<br/>12 reference thresholds"] --> S[("SRAM<br/>calibration vector<br/>+ checksum, twice")]
  S --> B["Every power-on<br/>gain probe + 5 offset searches<br/>(0.24 ms captures, any light)"]
  B --> R["5 register sets<br/>(V, O per set)<br/>in WRAM only"]
  R --> L["Live view, every frame<br/>meter, correct the exposure,<br/>switch register set<br/>when needed"]
  S -. "every key but B" .-> K["Fast sanity check<br/>(measures, compares 2 bytes,<br/>writes nothing)"]
```

1. **At the factory (C, code; §19.6).** A camera whose SRAM holds no calibration starts the **factory calibration** (STORE / PLEASE WAIT).
   * It must run in the dark, lens covered (confirmed by datalogging). It measures twelve sensor configurations in two passes.
   * *Part 1:* twelve **offset searches** (of register O), one per configuration, read on square B. Each has its own register values fixed:
     * H-edge at G = 0, 1, 2, 3 with C = `0x0030`;
     * 2-D edge at G = 0, 1, 2, 3 with C = `0x0900`;
     * 2-D edge at G = 4 and 5 with C = `0x2000`;
     * 2-D edge at G = 8 with C = `0x3200`;
     * positive at G = 10 with C = `0x8000`;
     * always E = 0, V starting at 3 and the matrix flat at `0x80`.

     Each finds the offset O that puts the dark pixels, dark current of that long exposure included, exactly at `0x80`.
   * *Part 2:* twelve **threshold scans**, one per configuration, at C = `0x0010` (0.244 ms), read on square A. Each keeps the V and O that its part-1 search found (configurations 5-11 in H-edge with E = 2 instead of 2-D edge, as at power-on). Each moves the flat matrix from `0x80` until the 9-of-12 test flips, then down until fewer than 8 pixels read black; the midpoint is the configuration's **reference threshold**: the value of the flat matrix at which its dark pixels flip from black to white.
   * Only the twelve reference thresholds are kept (the offsets O are not stored): the **calibration vector**, written twice in SRAM with a checksum (bank 2 `0xAFF2-0xAFFF`, bank 8 `0xBFF2-0xBFFF`). This page calls them *reference thresholds* everywhere (byte *k* of the vector is reference threshold *k*).
   * A camera reaches it only by holding every key at power-on, which needs modified hardware (the D-pad cannot press opposite directions), or with a blank record (twelve `0xAA` in both copies of the vector: bank 2 `0xAFF2-0xAFFD` and bank 8 `0xBFF2-0xBFFD`).
2. **The sanity check (C, code; §19.6).**
   * Every key except B held at power-on runs the same measurement again (parts 1 and 2).
   * It compares only 2 of the 12 new reference thresholds, bytes 10 and 11 (the references of register sets 3 and 4, 2-D edge at G = 8 and positive at G = 10), with the stored ones, against two tolerance bytes of the save.
   * It shows OK or NG and writes nothing. A production-line test probably (I).
3. **At every power-on (C, code; §19.7).** The camera re-trims the sensor in the player's light, on square A.
   * A **gain probe** picks the gain G of register sets 0-1: the lowest of G = 0, 1, 2, 3 at which a dark test capture passes. Every recorded camera takes G = 0, so 5 of the 12 reference thresholds are used (bytes 0, 4, 8, 10, 11; tables below) and the other 7 are spares for G > 0 (I: a sensor whose dark output stays too high at G = 0; not a dirty lens, which darkens the test pixels and so helps the test pass).
   * Then five **offset searches** (of register O), one per live register set, each with its own register values fixed (edge mode, E and G: the probed G for register sets 0-1, G = 4 or 5 for register set 2, 8 for register set 3, 10 for register set 4) and V starting at 3. Each finds the offset O that puts a very short dark exposure exactly at the register set's reference threshold.
   * V moves only if O alone cannot get there; on the real cameras it never did, but the code allows it, so every register set runs at V = 3 in practice (C, hardware; §19.4).
   * The five (V, O) pairs stay in WRAM only: nothing is stored for the next boot, which starts again at V = 3. That is the end of the calibration: the reference thresholds are not read again until the next power-on (C, code).
4. **In the live view, every frame (C, code; §19.8).**
   * The camera meters 168 sparse tile rows of the last picture and divides the sum by the BRIGHTNESS setting (84 by default, 12 to 192 in steps of 12).
   * It corrects the exposure by a fraction of itself and, when the exposure leaves the range of the current register set, switches to the next one (five **register sets**, from H-edge G = 0 for daylight to positive G = 10 for darkness).
   * The picture itself is quantised to 2 bits by a 4 x 4 **dither matrix** chosen by the register set and the CONTRAST setting.

![The calibration in four pictures: factory part 1, factory part 2, every power-on, live view; the 12 test pixels against the comparator threshold](../sensor/sensor_guide_calibration.png)

*Figure (schematic, not to scale; `tools/jp/sensor_guide_figs.py`).* One register set through the whole chain. (1) At the factory, in the dark and at the register set's own long exposure, the offset search finds the O that puts the dark pixels, dark current included, at the threshold 0x80. (2) Keeping that O, a 0.244 ms capture has less dark current, so the same pixels sit lower; the threshold scan records where they flip: vector byte k. (3) At every power-on, in the player's light and at 0.244 ms, the matrix is set flat at byte k and the offset search finds the O again, the factory value plus the drift since. (4) The live view uses that V and O, so black sits where the dither matrix expects it. That the stored bytes sit at or below 0x80 is C (camera 1: 0x6A-0x80, §19.5); why they do, and what parts 1 and 2 mean, is I (§19.6).

**The factory calibration, one test per line (C, code; §19.6).** In the dark, lens covered. Every line runs, in this order. *Fixed* values are set by the code; **searched** values are found by successive approximation (the offset search of §19.4: 8 captures; the threshold scan of §19.6: one capture per step). Reg 0 is Z = 10 (bits 7-6) plus O; the 12 test pixels are those of square A (tile 0) or B (tile 8).

| # | test | reg 1 (fixed) | reg 7: E, V | reg 0: O | exposure C (fixed) | flat matrix | pixels | result |
|---|---|---|---|---|---|---|---|---|
| 1 | offset search 1 | `0x20` (H-edge, G = 0) | E = 0, V = 3 (fixed; moves only if O cannot reach) | **searched** | `0x0030` (0.732 ms) | `0x80` (fixed) | B | O0, V0: kept for line 13, not stored |
| 2 | offset search 2 | `0x21` (H-edge, G = 1) | E = 0, V = 3 (fixed; moves only if O cannot reach) | **searched** | `0x0030` (0.732 ms) | `0x80` (fixed) | B | O1, V1: kept for line 14, not stored |
| 3 | offset search 3 | `0x22` (H-edge, G = 2) | E = 0, V = 3 (fixed; moves only if O cannot reach) | **searched** | `0x0030` (0.732 ms) | `0x80` (fixed) | B | O2, V2: kept for line 15, not stored |
| 4 | offset search 4 | `0x23` (H-edge, G = 3) | E = 0, V = 3 (fixed; moves only if O cannot reach) | **searched** | `0x0030` (0.732 ms) | `0x80` (fixed) | B | O3, V3: kept for line 16, not stored |
| 5 | offset search 5 | `0xE0` (2-D edge, G = 0) | E = 0, V = 3 (fixed; moves only if O cannot reach) | **searched** | `0x0900` (35.2 ms) | `0x80` (fixed) | B | O4, V4: kept for line 17, not stored |
| 6 | offset search 6 | `0xE1` (2-D edge, G = 1) | E = 0, V = 3 (fixed; moves only if O cannot reach) | **searched** | `0x0900` (35.2 ms) | `0x80` (fixed) | B | O5, V5: kept for line 18, not stored |
| 7 | offset search 7 | `0xE2` (2-D edge, G = 2) | E = 0, V = 3 (fixed; moves only if O cannot reach) | **searched** | `0x0900` (35.2 ms) | `0x80` (fixed) | B | O6, V6: kept for line 19, not stored |
| 8 | offset search 8 | `0xE3` (2-D edge, G = 3) | E = 0, V = 3 (fixed; moves only if O cannot reach) | **searched** | `0x0900` (35.2 ms) | `0x80` (fixed) | B | O7, V7: kept for line 20, not stored |
| 9 | offset search 9 | `0xE4` (2-D edge, G = 4) | E = 0, V = 3 (fixed; moves only if O cannot reach) | **searched** | `0x2000` (125 ms) | `0x80` (fixed) | B | O8, V8: kept for line 21, not stored |
| 10 | offset search 10 | `0xE5` (2-D edge, G = 5) | E = 0, V = 3 (fixed; moves only if O cannot reach) | **searched** | `0x2000` (125 ms) | `0x80` (fixed) | B | O9, V9: kept for line 22, not stored |
| 11 | offset search 11 | `0xE8` (2-D edge, G = 8) | E = 0, V = 3 (fixed; moves only if O cannot reach) | **searched** | `0x3200` (195 ms) | `0x80` (fixed) | B | O10, V10: kept for line 23, not stored |
| 12 | offset search 12 | `0x0A` (positive, G = 10) | E = 0, V = 3 (fixed; moves only if O cannot reach) | **searched** | `0x8000` (500 ms) | `0x80` (fixed) | B | O11, V11: kept for line 24, not stored |
| 13 | threshold scan 1 | `0x20` | E = 0, V0 from line 1 (fixed) | O0 from line 1 (fixed) | `0x0010` (0.244 ms) | **searched** (starts at `0x80`) | A | vector byte 0, stored: used at every boot for register set 0 |
| 14 | threshold scan 2 | `0x21` | E = 0, V1 from line 2 (fixed) | O1 from line 2 (fixed) | `0x0010` (0.244 ms) | **searched** (starts at `0x80`) | A | vector byte 1, stored: used only if the gain probe gives G > 0 |
| 15 | threshold scan 3 | `0x22` | E = 0, V2 from line 3 (fixed) | O2 from line 3 (fixed) | `0x0010` (0.244 ms) | **searched** (starts at `0x80`) | A | vector byte 2, stored: used only if the gain probe gives G > 0 |
| 16 | threshold scan 4 | `0x23` | E = 0, V3 from line 4 (fixed) | O3 from line 4 (fixed) | `0x0010` (0.244 ms) | **searched** (starts at `0x80`) | A | vector byte 3, stored: used only if the gain probe gives G > 0 |
| 17 | threshold scan 5 | `0x20` (H-edge, E = 2 although line 5 was 2-D edge) | E = 2, V4 from line 5 (fixed) | O4 from line 5 (fixed) | `0x0010` (0.244 ms) | **searched** (starts at `0x80`) | A | vector byte 4, stored: used at every boot for register set 1 |
| 18 | threshold scan 6 | `0x21` (H-edge, E = 2 although line 6 was 2-D edge) | E = 2, V5 from line 6 (fixed) | O5 from line 6 (fixed) | `0x0010` (0.244 ms) | **searched** (starts at `0x80`) | A | vector byte 5, stored: used only if the gain probe gives G > 0 |
| 19 | threshold scan 7 | `0x22` (H-edge, E = 2 although line 7 was 2-D edge) | E = 2, V6 from line 7 (fixed) | O6 from line 7 (fixed) | `0x0010` (0.244 ms) | **searched** (starts at `0x80`) | A | vector byte 6, stored: used only if the gain probe gives G > 0 |
| 20 | threshold scan 8 | `0x23` (H-edge, E = 2 although line 8 was 2-D edge) | E = 2, V7 from line 8 (fixed) | O7 from line 8 (fixed) | `0x0010` (0.244 ms) | **searched** (starts at `0x80`) | A | vector byte 7, stored: used only if the gain probe gives G > 0 |
| 21 | threshold scan 9 | `0x24` (H-edge, E = 2 although line 9 was 2-D edge) | E = 2, V8 from line 9 (fixed) | O8 from line 9 (fixed) | `0x0010` (0.244 ms) | **searched** (starts at `0x80`) | A | vector byte 8, stored: used at every boot for register set 2 |
| 22 | threshold scan 10 | `0x25` (H-edge, E = 2 although line 10 was 2-D edge) | E = 2, V9 from line 10 (fixed) | O9 from line 10 (fixed) | `0x0010` (0.244 ms) | **searched** (starts at `0x80`) | A | vector byte 9, stored: used only if the gain probe gives G > 0 |
| 23 | threshold scan 11 | `0x28` (H-edge, E = 2 although line 11 was 2-D edge) | E = 2, V10 from line 11 (fixed) | O10 from line 11 (fixed) | `0x0010` (0.244 ms) | **searched** (starts at `0x80`) | A | vector byte 10, stored: used at every boot for register set 3; compared by the sanity check |
| 24 | threshold scan 12 | `0x0A` | E = 0, V11 from line 12 (fixed) | O11 from line 12 (fixed) | `0x0010` (0.244 ms) | **searched** (starts at `0x80`) | A | vector byte 11, stored: used at every boot for register set 4; compared by the sanity check |

Then the 12 bytes and their checksum are written to both copies (bank 2 `0xAFF2-0xAFFF`, bank 8 `0xBFF2-0xBFFF`); the two tolerance bytes are not written. The sanity check runs lines 1-24 exactly the same way, then compares only the new bytes 10 and 11 with the stored ones and writes nothing.

**Every power-on, one test per line (C, code; §19.7).** In the player's light, all at C = `0x0010` (0.244 ms) and with the pixels of square A. G is the result of the gain probe (lines 1-7); every recorded camera stops at line 2 with G = 0.

| # | test | reg 1 (fixed) | reg 7: E, V | reg 0: Z, O | flat matrix (fixed) | pixels | result | runs |
|---|---|---|---|---|---|---|---|---|
| 1 | gain probe, G = 0: offset search | `0x00` (positive, G = 0) | E = 0, V = 5 (fixed) | Z = 10, O **searched** | `0xD5` | A | an O for line 2 | always |
| 2 | gain probe, G = 0: test | `0x00` | E = 0, V = 5 | Z = 00, O of line 1 | `0x80` | A | passes (9 of 12 black): G = 0, go to line 8 | always |
| 3 | gain probe, G = 1: offset search | `0x01` (G = 1) | E = 0, V = 5 | Z = 10, O **searched** | `0xD5` | A | an O for line 4 | only if line 2 fails |
| 4 | gain probe, G = 1: test | `0x01` | E = 0, V = 5 | Z = 00, O of line 3 | `0x80` | A | passes: G = 1 | only if line 2 fails |
| 5 | gain probe, G = 2: offset search | `0x02` (G = 2) | E = 0, V = 5 | Z = 10, O **searched** | `0xD5` | A | an O for line 6 | only if line 4 fails |
| 6 | gain probe, G = 2: test | `0x02` | E = 0, V = 5 | Z = 00, O of line 5 | `0x80` | A | passes: G = 2 | only if line 4 fails |
| 7 | G = 3, no capture | | | | |  | G = 3 | only if line 6 fails |
| 8 | offset search 1 | `0x20 \| G` (H-edge) | E = 0, V = 3, V **searched** only if O cannot reach | Z = 10, O **searched** | vector byte G (byte 0 when G = 0) | A | V, O of register set 0 | always |
| 9 | offset search 2 | `0x20 \| G` (H-edge) | E = 2, V = 3, idem | Z = 10, O **searched** | vector byte 4 + G (byte 4) | A | V, O of register set 1 | always |
| 10 | offset search 3 | `0x24` if G = 0-1, `0x25` if G = 2-3 (H-edge, G = 4 / 5) | E = 2, V = 3, idem | Z = 10, O **searched** | vector byte 8 if G = 0-1, 9 if G = 2-3 (byte 8) | A | V, O of register set 2 | always |
| 11 | offset search 4 | `0x28` (H-edge, G = 8) | E = 2, V = 3, idem | Z = 10, O **searched** | vector byte 10 | A | V, O of register set 3 | always |
| 12 | offset search 5 | `0x0A` (positive, G = 10) | E = 0, V = 3, idem | Z = 10, O **searched** | vector byte 11 | A | V, O of register set 4 | always |

The five (V, O) pairs of lines 8-12 go to WRAM `0xD5C1-0xD5CA` and nowhere else: nothing of the boot is saved, and the next power-on starts again at V = 3. The live view uses them in 2-D edge mode with E = 0 for register sets 1-3 (reg 1 `0xE0 | G`, `0xE4` / `0xE5`, `0xE8`), not in the H-edge mode of lines 9-11 (I: 0.244 ms is below the datasheet's minimum for the 2-D modes). When the live view starts, it runs lines 1-7 once more (`0A:50AA`), not lines 8-12.

**What a program needs (advice).** To mimic the camera, a program needs the factory calibration on demand, limited to the 5 register sets actually used (lines 1, 5, 9, 11, 12 and 13, 17, 21, 23, 24 of the first table), the O search at every boot (lines 8-12 of the second) and the auto-exposure. The sanity check is pointless for a sensor that passed Nintendo's quality check. All of it must keep the camera's SRAM format.

### 19.3 The one measurement: a flat matrix and 12 pixels (C, code)

To measure, the camera fills the whole matrix with one value `t` (a **flat matrix**). All three thresholds of every cell are then equal, so every pixel comes out either **black** (value 3, both bit planes set) or **white** (0): the capture is a one-bit picture of "is the voltage below `t`?". The camera then reads only **12 pixels** of it and counts the black ones.

**Where the 12 pixels are.** Columns 1, 2 and 3 of pixel rows 1-4 of one tile in the hidden first tile row: tile 0 (x 1-3, y 1-4, the top-left corner) for the gain probe, the boot searches and the threshold scans, tile 8 (x 65-67, y 1-4, the top centre) for the offset searches of the factory calibration. Column 0 and column 4 are skipped (the code tests bit 3 and jumps over the count). The figure of §9 shows them next to the metering reads. **Why two squares (?):** the code confirms which routine reads which square (`Cam_FactoryMeasure1` passes `0xA082`, every other caller `0xA002`), but why the factory's part 1 reads B and everything else reads A is not understood, neither from the sensor datasheet nor from the code. A guess (I, not measured): A, in the corner, gets the least light through the lens, which suits the tests made in the player's light; part 1 runs lens covered and may take its dark level from the middle of the frame.

**The test.** "Pass" means at least `H` of the 12 pixels are black, with `H` = 9 (8 in the second half of a threshold scan). A few bright or noisy pixels, up to 3, do not change the answer. Raising O lightens the output: after a pass the offset search raises O, after a fail it lowers it, so the search ends on **the highest O at which 9 of the 12 pixels still read black**. These are scene pixels, not shielded ones; the very short exposure (0.244 ms) stands in for darkness (I), until the light gets strong (§19.7).

```c
#define TILE0 0x002   /* square A: tile 0, x 1-3, y 1-4: gain probe, boot searches, threshold scans */
#define TILE8 0x082   /* square B: tile 8, x 65-67, y 1-4: offset searches of factory part 1      */

/* 1 when at least `needed` (9, or 8 in a threshold scan) of the 12 pixels read black. */
uint8_t pixel_test(uint16_t at, uint8_t needed) {
    uint8_t n = 0;
    SWITCH_RAM(0);                                       /* the frame */
    for (uint8_t r = 0; r < 4; r++) {                    /* pixel rows 1-4 of the tile */
        uint8_t b = PIC[at + 2 * r];                     /* plane 0 of that row; with a flat matrix plane 1 is the same */
        n += ((b >> 6) & 1)                              /* column 1 (bit 7 is column 0, skipped) */
           + ((b >> 5) & 1)                              /* column 2 */
           + ((b >> 4) & 1);                             /* column 3 (the ROM tests bit 3 too but never counts it) */
    }
    SWITCH_RAM(0x10);                                    /* back to the registers */
    return n >= needed;
}
```

Three procedures are built from that one test:

| procedure | moves | until | gives | used by |
|---|---|---|---|---|
| offset search (§19.4) | O, and V if O runs out | 8 captures | the highest O at which 9 of 12 still read black at threshold `t` | the gain probe, the boot (5 searches), the factory calibration part 1 (12 searches) |
| threshold scan (§19.6) | the flat value `t`, one step per capture | the test flips both ways | the `t` between the 8th and the 9th black pixel: one vector byte | the factory calibration part 2 (12 scans) |
| gain probe (§19.7) | the gain G = 0, 1, 2 | a test capture with the zero-point clamp off passes | the lowest gain this sensor needs | every power-on |

### 19.4 The offset search, step by step (C, code and hardware)

The search is a **successive approximation** on O: 8 captures when V does not move.

1. O = +0.99 V (`0xBF`). If 9 of 12 pixels still read black even with the most lift the offset can give, raise V by one step (0.5 V) and capture again, until the test fails or V = 7.
2. Else O = −0.99 V (`0x9F`). If the test fails even there, lower V by one step and capture again, until it passes or V = 1.
3. Six captures from O = 0: after each, O moves up by 16, 8, 4, 2, 1 steps after a pass and down after a fail; after the sixth capture O stays where it is on a pass and goes down by one step on a fail. That O is the result.

The camera does step 3 with two 64-byte tables (§18.3); the rule above gives the same result as the tables on all 64 pass / fail paths (C, checked against the ROM tables for this page).

```c
/* One coarse step of V (reg 7 bits 2-0, 0.5 V a step), keeping E and I.
   As the camera does it: from V = 7, + 1 carries into bit 3 (I, invert). */
static void v_step(int8_t d) {
    uint8_t r = reg7_copy;
    cam_set_reg7((r & 0xF8) | (uint8_t)((r & 0x07) + d));
}

/* The offset search (Cam_ORegister_SAR_Search, 0A:4B6A). The caller has set reg 1, the exposure,
   reg 7 and the flat matrix. Returns the highest O at which 9 of the 12 pixels still read black;
   V, moved only when O alone cannot reach, is left in reg7_copy. */
int8_t offset_search(uint16_t tile) {
    /* Step 1: the most lift O can give. Still black? Then raise V until it is not, or V = 7. */
    CAM[5] = 0xBF; cam_capture();                              /* O = +0.99 V */
    if (pixel_test(tile, 9)) {
        for (;;) {
            v_step(+1);
            if ((reg7_copy & 7) == 7) break;                   /* V = 7: no capture, go to step 3 */
            cam_capture();
            if (!pixel_test(tile, 9)) break;
        }
    } else {
        /* Step 2: the least lift. Still not black? Then lower V until it is, or V = 1. */
        CAM[5] = 0x9F;                                         /* O = -0.99 V */
        for (;;) {
            cam_capture();
            if (pixel_test(tile, 9)) break;
            v_step(-1);
            if ((reg7_copy & 7) == 1) break;                   /* V = 1: no capture, go to step 3 */
        }
    }
    /* Step 3: binary search on O from 0, six captures. The ROM follows two 64-byte tables
       (0A:7BA0 after a pass, 0A:7BE0 after a fail); this rule gives the same result on all 64 paths. */
    int8_t O = 0;
    for (uint8_t step = 16; step; step >>= 1) {                /* captures 1-5: +-16, 8, 4, 2, 1 */
        CAM[5] = offset_reg(O); cam_capture();
        O += pixel_test(tile, 9) ? (int8_t)step : -(int8_t)step;   /* black: more lift; not black: less */
    }
    CAM[5] = offset_reg(O); cam_capture();                     /* capture 6 */
    if (!pixel_test(tile, 9) && O > -31) O--;                  /* not black: one step down */
    CAM[5] = offset_reg(O);                                    /* the result stays in reg 0 */
    return O;
}
```

**Worked example: camera 1, boot search 1** (real bus recording, H-edge G = 0, matrix = vector byte 0). The captures are `0xBF 0x9F 0xA0 0xB0 0xA8 0xA4 0xA2 0xA3`:

| capture | reg 0 | O (volts) | test | next |
|---|---|---|---|---|
| 1 | `0xBF` | +0.99 V | fail (no V change) | step 2 |
| 2 | `0x9F` | −0.99 V | pass | step 3 from 0 |
| 3 | `0xA0` | 0 V | pass | + 16 steps: `0xB0` |
| 4 | `0xB0` | +0.512 V | fail | − 8: `0xA8` |
| 5 | `0xA8` | +0.256 V | fail | − 4: `0xA4` |
| 6 | `0xA4` | +0.128 V | fail | − 2: `0xA2` |
| 7 | `0xA2` | +0.064 V | pass | + 1: `0xA3` |
| 8 | `0xA3` | +0.096 V | ? | result `0xA3` (pass) or `0xA2` (fail) |

The pass or fail of each capture is not on the bus; it is read from the next register value (35 of 35 boot steps and 60 of 60 calibration steps follow the rule, C, hardware; §18.3). The last decision is invisible, but the live view of that camera runs register set 0 at `0xA2`, so the last capture failed (§18.4). In words: about +0.06 V of offset puts this camera's dark pixels exactly at the reference level of this register set.

**When V moves (C, code and hardware).** Only in steps 1-2, as a coarse step when the offset alone cannot reach the threshold, in the searches of the boot, of the factory calibration and of the sanity check, and nowhere else. Each register set keeps the V its boot search ended on until the next power-on. On the real cameras in ordinary conditions V never moved (reg 7 is constant inside every recorded search); it moved in camera 2's factory calibration under a strong light (3 → 2 → 1, §18.13). The camera has one quirk here: the gain probe writes V = 5 to the sensor but not to its copy of reg 7, so a V step inside the probe's search starts from the previous search's V, and from a stale 7 the + 1 carries into the invert bit (seen in BGB, whose fake picture is out of range, §18.4). The `v_step` above reproduces it.

### 19.5 The calibration vector (C for the layout, I for the meaning)

**Where (C, code; §6, §3.3).** Sixteen bytes at RAM bank 2 `0xAFF0-0xAFFF` (flat `.sav` offset `0x04FF0`, the unused tail of photo slot 3): two **tolerance bytes** of the sanity check (`1B 13` in retail saves), the **12 vector bytes** (`0xAFF2-0xAFFD`), and two checksum bytes. A **backup copy** (the echo) of the last 14 bytes, the 12 vector bytes and the two checksum bytes, is at RAM bank 8 `0xBFF2-0xBFFF` (flat `0x11FF2`, the tail of photo slot 16); the tolerance bytes have no backup. The checksum is simple: the sum of the 12 bytes plus `0x0D`, then their XOR plus `0x23`.

**How the camera reads it at power-on (C, code; §6).**

| primary copy | echo copy | what the camera does |
|---|---|---|
| valid | valid, same checksum bytes | uses the primary |
| valid | invalid | uses the primary and rewrites the echo from it |
| invalid | valid | uses the echo and rewrites the primary from it |
| valid | valid, checksum bytes differ | uses the **default vector** `7E 7F 7F 7F 7E 7D 7E 7E 7D 7E 7D 6A`, in WRAM only |
| invalid | invalid | the same default vector, never written to SRAM |

Then, whatever happened above, if the 12 vector bytes of **both** SRAM copies are `0xAA` (a camera never calibrated: `0xAA` is the blank-slot marker of this SRAM), the camera runs the factory calibration (§19.6) instead of the boot re-calibration. Every other case goes on to §19.7.

**The two fallbacks, and what triggers each (C, code; §6).** `Cam_Calib_ValidityCheck` (`0A:45C9`) checks both copies at every power-on, before the boot re-calibration.

* **The backup copy** in RAM bank 8 is used when the primary copy fails its checksum and the backup passes: the camera loads the backup and rewrites the primary from it (`0A:46B7`). The opposite repair, primary valid and backup invalid, rewrites the backup (`Cam_Calib_RepairPaths`, `0A:469F`). The two copies sit in two RAM banks, at the tails of photo slots 3 and 16, so a write that spoils one region of the SRAM (a corrupted save, a bad transfer) is likely to leave the other copy intact (I).
* **The default vector** `7E 7F 7F 7F 7E 7D 7E 7E 7D 7E 7D 6A` is the fallback when no copy can be trusted: both copies invalid, or both valid with different checksum bytes (two different vectors, and the code does not choose). It is not a table: twelve `ld a, n` / `ld [wCamCalibVector + k], a` pairs (`0A:45CF-460A`) write it to WRAM `0xD5B5-0xD5C0`, and it is never written to SRAM, so the camera takes it again at every power-on until a calibration writes the record. The boot then re-calibrates against these 12 generic reference bytes instead of the camera's own.

The only writer of both copies together is the factory calibration (§19.6), which runs only when the 12 vector bytes of both copies are `0xAA`: a save of `0x00` or `0xFF` bytes, as after a battery loss, takes the default vector and is never re-calibrated in the field (C, code and BGB: an SRAM of `0xFF` bytes gives the normal boot, 111 captures; both copies `0xAA` give the factory calibration).

```c
/* p = the 14 bytes after the two tolerance bytes: the 12 vector bytes, then the two checksum bytes.
   Primary copy: SWITCH_RAM(2); record_ok((const uint8_t *)0xAFF2);
   echo copy:    SWITCH_RAM(8); record_ok((const uint8_t *)0xBFF2); */
static uint8_t record_ok(volatile const uint8_t *p) {
    uint8_t s = 0, x = 0;
    for (uint8_t i = 0; i < 12; i++) { s += p[i]; x ^= p[i]; }   /* sum and XOR of the 12 bytes */
    return p[12] == (uint8_t)(s + 0x0D)                          /* checksum byte 1: sum + 0x0D */
        && p[13] == (uint8_t)(x + 0x23);                         /* checksum byte 2: XOR + 0x23 */
}
```

**What each byte is.** Byte *k* is the reference threshold of configuration *k + 1* of the factory table (§19.2), which also says which power-on search uses it for each G.

Camera 1's vector: `7E 7D 7D 80 | 7D 7C 7D 7B 7C 7B 79 | 6A` (C, hardware; §18.13). The bytes differ by register set because each register set has its own dark level; bytes 10 and 11 (the two highest gains, labelled GAIN8 and GAINA on the sanity-check screen) are the ones the sanity check compares.

**Examples: one real camera calibrated at four temperatures (C, hardware; §18.13).** The same camera ran its factory calibration in a freezer, outdoors, in a room and on a radiator, each time from a save filled with `0xAA`. The 12 bytes are what the camera stored. The saves are in `sensor/calibration_saves/`. Only the last column is not a camera measurement: it is what the boot re-calibration (§19.7) finds with that vector in the core's sensor model, lens covered.

| temperature | bytes 0-3 (H-edge, E = 0) | bytes 4-10 (H-edge, E = 2) | byte 11 (positive, G = 10) | boot offsets O, register sets 0-4 |
|---|---|---|---|---|
| −11.5 °C, in a freezer | `7D 7D 7D 7C` | `7A 78 76 75 74 71 67` | **`6D`** | `22 21 21 21 25` |
| +7.0 °C, outdoors | `7C 7E 7E 7E` | `79 78 77 76 72 70 67` | **`6C`** | `21 20 20 21 25` |
| +16.9 °C, in a room | `7C 7E 7E 7D` | `79 78 76 76 74 73 68` | **`6B`** | `21 20 21 22 24` |
| +37.2 °C, on a radiator | `7D 7D 7D 7C` | `7A 79 78 75 74 72 68` | **`68`** | `22 21 21 22 23` |

* Only byte 11 clearly follows the temperature: about one unit less per 10 °C. The other bytes move by 3 units at most, without a clear trend.
* Its offset is found with the longest exposure of the factory calibration (500 ms), where the dark current counts most (I).
* The cost is small: the offset of register set 4 moves by two steps (64 mV) between the extremes, the others by one step at most.
* Light during the calibration does far more harm: it separates neighbouring register sets by 61 to 89 units (§18.13).

**So the reference thresholds change slowly, the offsets at every power-on (I):** the 12 bytes are written once, at the factory; the offsets are found again at each start against them.

### 19.6 The factory calibration and the fast calibration sanity check (C, code, BGB and hardware)

**How a camera gets there (C, code and BGB; §8).** The keys held at power-on are read as one byte: `0xFD` (every key but B) runs the sanity check, `0xFF` (every key) the factory calibration. Both screens end in a loop that only a power cycle leaves.

**The factory calibration (STORE / PLEASE WAIT, then END).**

The tests are lines 1-24 of the factory table (§19.2): part 1, twelve offset searches (§19.4) on square B; part 2, twelve threshold scans on square A. **The threshold scan:** it starts at `t = 0x80`. If 9 of 12 pixels read black there, it lowers `t` one step per capture until they do not (that `t` is t1); if not, it raises `t` until they do (t1). Then it goes on down from t1 until fewer than 8 read black (t2). The result is (t1 + t2) / 2: one vector byte. A scan lasts about `0x81 −` its result captures, which is how the vector was read back from a bus recording (11 of 12 bytes within 1, §18.13).

The two tolerance bytes are **not** written: after a calibration from a blank save they stay `0xAA 0xAA`.

```c
/* The twelve configurations of the factory calibration (lines 1-24 of the table of 19.2). */
static const uint8_t  p1_reg1[12] = {0x20,0x21,0x22,0x23,      /* H-edge,   G = 0-3 */
                                     0xE0,0xE1,0xE2,0xE3,      /* 2-D edge, G = 0-3 */
                                     0xE4,0xE5,                /* 2-D edge, G = 4, 5 */
                                     0xE8,                     /* 2-D edge, G = 8 */
                                     0x0A};                    /* positive, G = 10 */
static const uint16_t p1_exp[12]  = {0x0030,0x0030,0x0030,0x0030,  /* 0.732 ms */
                                     0x0900,0x0900,0x0900,0x0900,  /* 35.2 ms */
                                     0x2000,0x2000,                /* 125 ms */
                                     0x3200,                       /* 195 ms */
                                     0x8000};                      /* 500 ms */
static const uint8_t  p2_reg1[12] = {0x20,0x21,0x22,0x23,      /* part 2: the 2-D edge points are measured */
                                     0x20,0x21,0x22,0x23,      /* in H-edge (reg 1 bits 7-5 = 001), same G */
                                     0x24,0x25,0x28,
                                     0x0A};
static const uint8_t  p2_e[12]    = {0x00,0x00,0x00,0x00,      /* reg 7 E bits: E = 0 */
                                     0x20,0x20,0x20,0x20,0x20,0x20,0x20,   /* E = 2 for vector bytes 4-10 */
                                     0x00};

/* The threshold scan (Cam_ThresholdConverge, 0A:4E44): returns the flat value between the
   8th and the 9th black pixel of the 12. Registers are already set by the caller. */
uint8_t threshold_scan(uint16_t tile) {
    uint8_t t = 0x80, t1;
    cam_fill_matrix(t); cam_capture();
    if (pixel_test(tile, 9)) {                    /* black at 0x80: go down while 9 stay black */
        do { if (--t == 1) break; cam_fill_matrix(t); cam_capture(); } while (pixel_test(tile, 9));
    } else {                                      /* not black at 0x80: go up until 9 are black */
        do { if (++t == 0xFF) break; cam_fill_matrix(t); cam_capture(); } while (!pixel_test(tile, 9));
    }
    t1 = t;                                       /* where the 9-of-12 test flipped */
    do {                                          /* then down while at least 8 stay black */
        if (--t == 0) break;
        cam_fill_matrix(t); cam_capture();
    } while (pixel_test(tile, 8));
    return (uint8_t)(((uint16_t)t1 + t) / 2);     /* the midpoint: one vector byte */
}

/* The whole measurement (Cam_FullCalibration, 0A:4947), in the dark, lens covered.
   The factory calibration then writes vec and its checksum to both copies; the sanity check
   only compares vec[10] and vec[11] with the stored bytes. */
void measure_vector(uint8_t vec[12]) {
    uint8_t V[12]; int8_t O[12];
    cam_fill_matrix(0x80);                        /* part 1 measures against 0x80 */
    for (uint8_t i = 0; i < 12; i++) {           /* part 1: twelve offset searches, square B */
        CAM[1] = p1_reg1[i]; cam_set_exposure(p1_exp[i]); cam_set_reg7(0x03);   /* E = 0, V = 3 */
        O[i] = offset_search(TILE8);
        V[i] = reg7_copy & 7;                     /* kept for part 2, never stored */
    }
    for (uint8_t i = 0; i < 12; i++) {           /* part 2: twelve threshold scans, square A, 0.244 ms */
        CAM[1] = p2_reg1[i]; cam_set_exposure(0x0010);
        cam_set_reg7(V[i] | p2_e[i]);             /* the V of part 1, with E */
        CAM[5] = offset_reg(O[i]);                /* the O of part 1 */
        vec[i] = threshold_scan(TILE0);
    }
}
```

**What the two parts achieve (I, consistent with every C fact above).** Part 1 is a true dark-level calibration: in the dark, at each register set's own exposure, it finds the offset that puts that register set's dark level, dark current at that exposure included, at the threshold `0x80`. Part 2 then records, with those offsets but at 0.244 ms, the threshold at which the same dark pixels sit: the short-exposure image of "true black for that register set". At every power-on the camera can then re-find each register set's dark offset with a fast 0.244 ms capture in whatever light, by looking for the offset that puts the pixels back at the stored byte. Camera 1's vector fits this: the bytes fall as the register set's exposure x gain, and so its dark current, grows (`7E 7D 7D 80` for 0.732 ms ... `6A` for 500 ms at G = 10).

**The threshold scale (I).** If the prototype's source comment "threshold `0x55` (1 V)" (§19.9) gives the scale and `0x00` is 0 V, one step is about 11.8 mV and the thresholds span 0 to 3.0 V: `0x80` is 1.5 V, the reference voltage V = 3 of every measuring and live capture, and the normal vector bytes (`0x7E-0x79`) sit 20-80 mV below it, `0x6A` about 0.25 V below. It rests on one comment; a datasheet value for the MAC-GBD's comparator, or a voltage measured on its reference pins, would settle it.

**It must run in the dark, lens covered (C, hardware; §18.13).** Camera 2 recorded it twice: in ordinary room light 164 captures, offsets `0xA9-0xB1`, scans of 3-8 captures; under a strong light 540 captures, V forced down (3 → 1) from the 35.2 ms points on, offsets `0x93-0x9F`, scans of 15-94 captures. The long exposures of part 1 are meant for darkness; in light they measure the light, and the reference thresholds stored are wrong for good. The camera `CE10245109`, calibrated in the dark, in intense light and in changing light, shows the result: its light records are valid, their reference thresholds step by 61-89 units instead of 1-12, and the camera jitters violently at its register-set switches in changing light (§19.8).

**The fast calibration sanity check (CHECK / PLEASE WAIT, then OK or NG).** It runs parts 1 and 2 exactly as above, so the same 537 captures in BGB, then compares the new bytes 10 and 11 with the stored ones: it passes when |new byte 10 − stored byte 10| ≤ the first tolerance byte **and** |new byte 11 − stored byte 11| ≤ the second (C, code; §8). The screen prints the tolerances, the stored bytes, the new bytes, the signed differences and the verdict. It writes nothing. It is meant to be run lens covered, like the calibration.

| stored record (bytes 10 / 11) | check run in the dark (new ≈ `0x67` / `0x68`), tolerances `1B 13` (27, 19) |
|---|---|
| calibrated in the dark (`67 68`) | OK |
| calibrated in intense light (`BD B3`) | NG (86 > 27, 75 > 19) |
| calibrated in changing light (`BC B3`) | NG (85, 75) |

(I for the readings of a real sensor; C, core with the sensor model, for a factory-fresh save: stored `78 / 6A`, read `7C / 6A`, OK lens covered; NG in room light, §8.) With the tolerance bytes `0xAA 0xAA` that a blank-save calibration leaves, any difference up to 170 passes. It sees only 2 of the 12 references, so a vector spoiled only in bytes 0-9 passes. **For a sensor that passed the factory check, the sanity check tells nothing new; a homebrew program does not need it.**

**Do you need the factory calibration?** No, unless you want to recalibrate a camera on purpose, and then only in the dark. Never overwrite the record of someone's camera by accident: a photo program that writes SRAM must keep `0xAFF0-0xAFFF` of bank 2 and `0xBFF2-0xBFFF` of bank 8 (§3.3).

### 19.7 The boot re-calibration (C, code and hardware)

At every power-on with a usable vector, the camera runs the gain probe and five offset searches, all at 0.244 ms, then starts the live view, which runs the gain probe once more (58 captures on a real camera's bus, §18.4; about 1.8 s at the capture time of §19.2, I).

**The gain probe** (lines 1-7 of the power-on table, §19.2; the matrix `0xD5` is 2.5 V, the V of the probe, I). In words (I): how far does the dark output fall when the clamp is switched off? A sensor whose output does not fall by about 1 V at the lowest gain is given more gain. Register set 2's gain follows: G2 = 4 if G ≤ 1, else 5. Every real camera recorded took G = 0 (C, hardware), and so does the sensor model at every light (§19.10).

**The five searches** are lines 8-12 of the same table: each fills the matrix with its vector byte, sets its register set and finds the (V, O) that puts the dark pixels at that reference.

```c
uint8_t G, G2;                 /* the probed gain (0-3) and the gain of register set 2 (4 or 5) */
uint8_t set_V[5];              /* V of each live register set, from the boot searches (WRAM 0xD5C1-0xD5C5) */
int8_t  set_O[5];              /* O of each live register set (WRAM 0xD5C6-0xD5CA) */

/* The gain probe (Cam_ExposureBandSelect, 0A:4859): lines 1-7 of the power-on table. Uses no vector byte. */
void gain_probe(void) {
    for (G = 0; G < 3; G++) {
        CAM[1] = G;                          /* positive image, no edge operation, gain G */
        cam_set_exposure(0x0010);
        CAM[4] = 0x05;                       /* V = 5 (2.5 V); the camera does not update reg7_copy here (19.4) */
        cam_fill_matrix(0xD5);               /* 0xD5 = 2.5 V (I) */
        int8_t O = offset_search(TILE0);
        CAM[5] = offset_reg(O) & 0x7F;       /* same O, Z = 00: the zero-point clamp off */
        cam_fill_matrix(0x80);               /* 1.5 V */
        cam_capture();
        if (pixel_test(TILE0, 9)) break;     /* 9 of 12 black: keep this G */
    }                                        /* no trial passed: G = 3, untested */
    G2 = (G <= 1) ? 4 : 5;
}

/* One offset search against one vector byte (Cam_Calib_BootMeasureSeq, 0A:4724). */
static void boot_search(uint8_t rset, uint8_t ref, uint8_t reg1, uint8_t reg7) {
    cam_fill_matrix(ref);                    /* the matrix flat at the reference threshold */
    CAM[1] = reg1;
    cam_set_exposure(0x0010);
    cam_set_reg7(reg7);                      /* V = 3, E = 0 or 2 */
    set_O[rset] = offset_search(TILE0);
    set_V[rset] = reg7_copy & 7;
}

/* Every power-on: lines 1-12 of the power-on table. */
void boot_recalibration(const uint8_t vec[12]) {
    gain_probe();
    boot_search(0, vec[G],                 0x20 | G,  0x03);   /* H-edge, E = 0 */
    boot_search(1, vec[4 + G],             0x20 | G,  0x23);   /* H-edge, E = 2 (set 1 runs in 2-D edge) */
    boot_search(2, vec[(G <= 1) ? 8 : 9],  0x20 | G2, 0x23);   /* H-edge, E = 2, G = 4 or 5 */
    boot_search(3, vec[10],                0x28,      0x23);   /* H-edge, E = 2, G = 8 */
    boot_search(4, vec[11],                0x0A,      0x03);   /* positive, G = 10 */
}
```

**What the recordings show (C, hardware; §18.13).** Both real cameras run each register set at its own offset, found by its boot search: camera 1 `0xA2 0xA3 0xA5 0xA9 0xA5`, camera 2 `0xA9 0xA9 0xAB 0xAF 0xA7`. The values differ per unit, the pattern does not: higher gain, higher offset; the positive mode lower. A changed reference moves its register set's offset: with camera 1's vector zeroed, the camera falls back to the default vector, whose byte 10 is `0x7D` instead of `0x79`, and register set 3 then ran at `0xAB` instead of `0xA9`, the other four unchanged.

**Why every power-on (I).** The references are fixed; the output of the sensor can drift (supply, ageing, the electronics with temperature). Re-finding the offsets against the reference thresholds keeps black where the matrix expects it, on both sides of every register-set switch. That is the point of the whole mechanism: one offset per register set, so that the picture passes from one register set to the next without a visible jump (consistent with every C fact here).

**What it cannot correct (I, the sensor model; §18.13).** The searches use a 0.244 ms exposure, too short for the dark current to count. The extra dark signal of a warm sensor at long exposures stays in the picture.

**Light during the boot (I, the sensor model; §19.12).** The boot runs in the player's light (players have no other choice), and its 12 test pixels see the scene. In the model, with the lens and an 18 % grey scene, the five offsets are unchanged in a room at 300 lx (3 to 22 lx at the sensor face, LED or incandescent), one moves by one step by a window in daylight (26 lx), all move outdoors under an overcast sky (260 lx), and in direct sun three searches have to lower V. A camera started in strong light gets wrong offsets until its next power-on.

**Do you need it?** Yes, if your program uses the camera's five register sets: without it each register set runs at an offset that is not its own, and the picture jumps at the register-set switches. A program that runs a single register set can instead run one offset search with that set's reference, or fix O by hand.

### 19.8 The live view: metering, auto-exposure, register sets and the dither matrix (C, code, BGB and hardware)

The live view starts in **register set 2** with exposure `0x1000` (62.5 ms; 65.5 ms), the BRIGHTNESS setpoint 84, dither mode 1 and CONTRAST row 8. Then, after every capture:

1. **Meter.** 168 reads of one 8-pixel tile row each, in a fixed sparse pattern over the middle of the frame; each read is the sum of the 8 two-bit pixel values (popcount of plane 0 + 2 x popcount of plane 1), so the larger the sum, the darker the picture. The first 120 reads (a box x 16-119, y 24-103) count twice, the last 48 (the centre, x 32-95, y 40-87) once: Σ ≤ 6,912, centre-weighted (§10). The pattern sits one tile right of centre, and every second row of the first loop starts on an odd byte, so it reads plane 1 of one row with plane 0 of the next; the camera does it, so a faithful copy does it too (C, code and BGB).
2. **Level.** L = Σ / setpoint, rounded down, at most 159.
3. **Correct.** s = the shift table at L; if L ≥ 36 the exposure grows by C / 2^s (at most `0xFFFF`), else it shrinks by C / 2^s. s = 16 for L = 35, 36, 37: no change, the dead band. Very bright pictures (s = 2) shrink by 25 % a frame, very dark ones (s = 3) grow by 12.5 %.
4. **Change register set** when the new exposure leaves the register set's range: load the register set's reg 1, its V and O from the boot, and a new exposure that falls inside the new register set's range; rebuild the dither matrix when entering or leaving register set 2.

| register set | reg 1 | mode, gain | goes up when C ≥ | then C = | goes down when C < | then C = |
|---|---|---|---|---|---|---|
| 0 | `0x20 \| G` | H-edge, G = 0-3 | `0x0030` (0.732 ms; 0.768) | `0x0048` (1.10 ms; 1.15) | (floor: C is held at `0x0010`) | |
| 1 | `0xE0 \| G` | 2-D edge, G = 0-3 | `0x1200` (70.3 ms; 73.7) | `0x0D80` (52.7 ms; 55.3) | `0x0031` (0.75 ms; 0.78) | `0x001F` (0.47 ms; 0.50) |
| 2 | `0xE0 \| G2` | 2-D edge, G = 4 / 5 | `0x6000` (375 ms; 393) | `0x3500` (207 ms; 217) | `0x0800` (31.3 ms; 32.8) | `0x0B00` (43.0 ms; 45.1) |
| 3 | `0xE8` | 2-D edge, G = 8 | `0xC000` (750 ms; 786) | `0x8500` (520 ms; 545) | `0x2800` (156 ms; 164) | `0x4500` (270 ms; 283) |
| 4 | `0x0A` | positive, G = 10 | (saturates at `0xFFFF`, 1.0 s) | | `0x6000` (375 ms; 393) | `0x8C00` (547 ms; 573) |

In every register set reg 7 = the register set's V (E = 0, I = 0) and reg 0 = `0x80 |` the register set's O. The switch 0 → 1 keeps the gain and lengthens the exposure x 1.5; the switches 1 → 2, 2 → 3 and 3 → 4 raise the gain (G = 0 → 4 → 8 → 10 when the probe gave G = 0) and cut the exposure to 55-75 %, so exposure x gain rises by 10-50 %; every downward switch lowers it by 14-31 % (§18.6). This rule was checked on 207 of 207 live steps of a real camera's bus and 2,377 of 2,377 steps in BGB (C).

```c
/* The exposure shift by metered level L (Cam_ExposureShiftTable, 0A:7B00): the exposure moves by C >> s.
   s = 16 (no change) for L = 35-37, the dead band around the setpoint. */
static const uint8_t shift_table[160] = {
     2, 3, 3, 3, 4, 3, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 5, 4, 5, 5, 5, 5, 5, 6, 5, 6, 6, 6, 7,
     7, 8, 9,16,16,16, 9, 8, 7, 7, 6, 6, 5, 6, 5, 5, 5, 5, 4, 5, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4,
     4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3,
     3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3,
     3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3 };

/* The metering pattern: bytes skipped after each 2-byte read (one 8-pixel tile row: plane 0, plane 1). */
static const uint8_t gap1[12] = {20,20,4,20,20,4,20,4,20,20,4,79};   /* loop 1: 10 x 12 reads, counted twice */
static const uint8_t gap2[8]  = {20,20,4,20,20,4,20,132};            /* loop 2:  6 x 8 reads, counted once */

static uint8_t popcount(uint8_t b) { uint8_t n = 0; while (b) { n += b & 1; b >>= 1; } return n; }

/* The metered sum: the larger, the darker. At most 6,912. */
uint16_t meter(void) {
    uint16_t s1 = 0, s2 = 0, at = 0x320;               /* tile row 3, tile column 2 */
    SWITCH_RAM(0);
    for (uint8_t p = 0; p < 10; p++) for (uint8_t k = 0; k < 12; k++) {
        s1 += popcount(PIC[at]) + 2 * popcount(PIC[at + 1]);   /* sum of the 8 two-bit pixel values */
        at += 2 + gap1[k];
    }
    at = 0x540;                                         /* tile row 5, tile column 4 */
    for (uint8_t p = 0; p < 6; p++) for (uint8_t k = 0; k < 8; k++) {
        s2 += popcount(PIC[at]) + 2 * popcount(PIC[at + 1]);
        at += 2 + gap2[k];
    }
    SWITCH_RAM(0x10);
    return 2 * s1 + s2;                                 /* the box counts twice, the centre once */
}

void build_matrix(void);                                /* below */
uint8_t rset;                                           /* current live register set, 0-4 */
uint8_t setpoint = 84;                                  /* BRIGHTNESS: 12-192, Up = 12 less */
uint8_t contrast = 8;                                   /* CONTRAST: row 1-16 of the anchor tables */
uint8_t dither_mode = 1;                                /* 1 = Bayer ramp, 2 = 2 x 2 blocks, 0 = flat (19.8) */
uint16_t C = 0x1000;                                    /* the exposure */

/* Switch to live register set b with exposure new_C (Cam_MainDispatch_*, 0A:40BA-425D). */
static void set_register_set(uint8_t b, uint16_t new_C) {
    static const uint8_t fixed_reg1[5] = {0x20, 0xE0, 0xE0, 0xE8, 0x0A};
    uint8_t r1 = fixed_reg1[b];
    if (b <= 1) r1 |= G;                                /* sets 0 and 1: the probed gain */
    else if (b == 2) r1 |= G2;                          /* set 2: G = 4 or 5 */
    uint8_t rebuild = (b == 2 || rset == 2);            /* 1 <-> 2 and 2 <-> 3 change the anchor table */
    rset = b; C = new_C;
    CAM[1] = r1;
    cam_set_reg7(set_V[b]);                             /* E = 0, the V of the boot search */
    CAM[5] = offset_reg(set_O[b]);                      /* the O of the boot search */
    if (rebuild) build_matrix();
}

/* Entry to the live view (Cam_LiveInit, 0A:50AA), after boot_recalibration(). */
void live_start(void) {
    gain_probe();                                       /* the camera probes again (G may change; V and O do not) */
    rset = 2; setpoint = 84; contrast = 8; dither_mode = 1;
    CAM[1] = 0xE0 | G2; cam_set_reg7(set_V[2]); CAM[5] = offset_reg(set_O[2]);
    C = 0x1000; cam_set_exposure(C);                    /* 62.5 ms */
    build_matrix();
}

/* Once per frame, after cam_capture(): meter, correct C, switch register set at the edges. */
void live_step(void) {
    uint16_t sum = meter();
    uint8_t L = 0;
    while (sum >= setpoint && L < 159) { sum -= setpoint; L++; }   /* L = sum / setpoint, at most 159 */
    uint8_t s = shift_table[L];
    uint16_t d = (s >= 16) ? 0 : (C >> s);
    if (L >= 36) C = (C > 0xFFFF - d) ? 0xFFFF : C + d;   /* too dark: longer, at most 0xFFFF */
    else         C = C - d;                               /* too bright: shorter */
    switch (rset) {                                       /* the ranges of 19.8, with hysteresis */
    case 0: if (C >= 0x0030) set_register_set(1, 0x0048); else if (C < 0x0010) C = 0x0010; break;
    case 1: if (C <  0x0031) set_register_set(0, 0x001F); else if (C >= 0x1200) set_register_set(2, 0x0D80); break;
    case 2: if (C <  0x0800) set_register_set(1, 0x0B00); else if (C >= 0x6000) set_register_set(3, 0x3500); break;
    case 3: if (C <  0x2800) set_register_set(2, 0x4500); else if (C >= 0xC000) set_register_set(4, 0x8500); break;
    case 4: if (C <  0x6000) set_register_set(3, 0x8C00); break;
    }
    cam_set_exposure(C);                                  /* goes out with the next capture */
}
```

The `meter()` pattern above gives exactly the 168 addresses, in order, that BGB logged at the camera's two reads (`sensor/meter_reads_bgb.csv`, C, checked for this page).

**What "mid grey" means here (C, arithmetic on the code).** The loop stops correcting when L is 35-37, that is 35 x setpoint ≤ Σ < 38 x setpoint: 2,940-3,191 at the default 84, an average pixel value of about 1.3 on the 0-3 scale (2,304 weighted pixels). BRIGHTNESS changes the setpoint by 12 between 12 and 192 (Up = 12 less = a brighter picture); at 192 the target is the full 6,912, so the exposure can only shrink.

**The dither matrix for pictures (C, code; §7, §18.12).** Each of the 16 cells gets three thresholds from four **anchors** a, b, c, d: threshold k of a cell at level r is `anchor[k] + floor(r x (anchor[k+1] − anchor[k]) / 16)`. The anchors are one row of a 16-row table: the row is the CONTRAST setting (1-16, default 8, Left / Right in the live view), the table is B in register set 2 and A in the other register sets. The level of each cell depends on the dither mode: mode 1 (the ordinary live view) is a 16-level ramp in 4 x 4 Bayer order; mode 2 (three special SHOOT variants, §18.7) four levels in 2 x 2 blocks of cells; mode 0 (the option ベタぬり ON) the same three thresholds a, b, c in every cell. Neither key writes a sensor register. A photo is a live frame (§18.7); in parts 2-4 of a panorama the exposure step is skipped, so the exposure stays frozen (§10).

```c
/* Four anchors a, b, c, d per CONTRAST row: 0A:7C20 "High Light" and 0A:7C60 "Low Light". */
static const uint8_t high_light[64] = {       /* CONTRAST rows 1-16: the register sets other than 2 */
    0x80,0x8F,0xD0,0xE6, 0x82,0x90,0xC8,0xE3, 0x84,0x90,0xC0,0xE0, 0x85,0x91,0xB8,0xDD,
    0x86,0x91,0xB1,0xDB, 0x87,0x92,0xAA,0xD8, 0x88,0x92,0xA5,0xD5, 0x89,0x92,0xA2,0xD2,
    0x8A,0x92,0xA1,0xC8, 0x8B,0x92,0xA0,0xBE, 0x8C,0x92,0x9E,0xB4, 0x8D,0x92,0x9C,0xAC,
    0x8E,0x92,0x9B,0xA5, 0x8F,0x92,0x99,0xA0, 0x90,0x92,0x97,0x9A, 0x92,0x92,0x92,0x92 };
static const uint8_t low_light[64] = {        /* CONTRAST rows 1-16: register set 2 */
    0x80,0x94,0xDC,0xFF, 0x82,0x95,0xD2,0xFF, 0x84,0x96,0xCA,0xFF, 0x86,0x96,0xC4,0xFF,
    0x88,0x97,0xBE,0xFF, 0x8A,0x97,0xB8,0xFF, 0x8B,0x98,0xB2,0xF5, 0x8C,0x98,0xAC,0xEB,
    0x8D,0x98,0xAA,0xDD, 0x8E,0x98,0xA8,0xD0, 0x8F,0x98,0xA6,0xC4, 0x90,0x98,0xA4,0xBA,
    0x92,0x98,0xA1,0xB1, 0x94,0x98,0x9D,0xA8, 0x96,0x98,0x99,0xA0, 0x98,0x98,0x98,0x98 };
/* The level r (0-15) of each of the 16 cells, cell n = 4 (y mod 4) + (x mod 4). */
static const uint8_t level_bayer[16] = {0,12,3,15, 8,4,11,7, 2,14,1,13, 10,6,9,5};   /* mode 1: 4 x 4 Bayer */
static const uint8_t level_block[16] = {0,0,12,12, 0,0,12,12, 8,8,4,4, 8,8,4,4};     /* mode 2: 2 x 2 blocks */

/* Cam_BuildDitherMatrix (0A:42BA): threshold k of a cell at level r = anchor k + r x (anchor k+1 - anchor k) / 16. */
void build_matrix(void) {
    const uint8_t *a = (rset == 2 ? low_light : high_light) + 4 * (contrast - 1);   /* the row's 4 anchors */
    for (uint8_t n = 0; n < 16; n++) {
        uint8_t r = dither_mode == 1 ? level_bayer[n] : dither_mode == 2 ? level_block[n] : 0;   /* mode 0: r = 0 */
        for (uint8_t k = 0; k < 3; k++)                                         /* the cell's 3 thresholds */
            CAM[6 + 3 * n + k] = a[k] + (uint8_t)(((uint16_t)r * (uint8_t)(a[k + 1] - a[k])) >> 4);
    }
}
```

Row 1 spreads the thresholds over `0x80-0xE6` (the softest picture), row 16 is one flat threshold `0x92` (a two-level picture) (I for the look; the bytes are C). A third table of the same shape at `0A:7CA0` is read by nothing (I, no reference found, §7). All the rows are also in `sensor/dither_tables.csv`.

**Putting it together.** `cam_open()`; read the vector (§19.5); `boot_recalibration(vec)`; `live_start()`; then, every frame, `cam_capture()`, show lines 8-119 of the frame, `live_step()`. This is the order the camera follows from power-on to the SHOOT screen (C, code; §18.1).

**Why the register sets jitter on some cameras (I, with real-camera evidence).** A wrong reference gives one register set a wrong offset, so the picture jumps at that register set's boundary; if the jump is larger than the margin of the hysteresis, the next metering sends the exposure back across the boundary, and the loop flips between the two register sets near that light level. It is seen on a camera whose vector was corrupted with valid checksums, and on `CE10245109` after a calibration in the light (§18.13).

### 19.9 The other builds: international, Gold, Hello Kitty, and the prototype's own source

**International and Gold (C, code).** The sensor code and its tables are byte for byte the Japanese ones at the same addresses (bank `0x0A` `0x4000-0x50FF` and `0x7B00-0x7CDF`, compared for this page); the code of the two hidden boot screens differs in 43 bytes, at the places of the addresses and banks of what it loads and calls (I, from their positions), and the BRIGHTNESS key is the same code at another address of bank 6 (§1.5, §16.1). Everything above applies unchanged.

**Hello Kitty (C, code, core and BGB; `roms/hello_kitty/README.md`).** Its sensor bank `0x04` is the Japanese bank `0x0A`: the same routines (the factory calibration and the sanity check are edited copies with ratios above 0.99) and the same tables (`04:4800-49DF` equals `0A:7B00-7CDF`). The same two boot entries reach the same two screens.

Two differences matter here: BRIGHTNESS is kept as an index 1-16 (default 7) and turned into the setpoint by a table, `12, 24 ... 192` (index 7 = 84, the same values as the other builds), set with Up / Down while Start is held; and its erase-all (Select + Start at power-on, then A) writes `1B 13` to the tolerance bytes of the primary record, which no other build does.

Its camera screens (taking photos, mode `0x02`; the name card's photo field, `0x0B`; the 15 puzzle's live camera, `0x0F`) rebuild the dither matrix through a far call that loads B with the gain code and then with the bank of the far stub, `0x04`, so `Cam_BuildDitherMatrix` sees B = 4: with G2 = 4 (every recorded camera) the matrix takes anchor table B in every register set, and with G2 = 5 table A (C, code).

Probable source of the error (I): the call sites kept the Japanese `ld b, a`, written for a far call that takes the bank in A, while Hello Kitty's far call takes it in B.

In BGB the taking-photos screen calls `Cam_BuildDitherMatrix` every frame with B = 4 (98 of its 102 calls in a 300-frame live view). The Japanese ROM builds the matrix only at the start and at the register-set switches, with the gain code. In the core with the sensor model (G = 0, G2 = 4) the first threshold is table B's `0x8C` in register sets 0 to 4, where the Japanese ROM has table A's `0x89` in register sets 0, 1, 3 and 4 (C, BGB and core; BGB's picture makes the gain probe end on G = 3, G2 = 5, so its matrix there is table A).

Table B spreads the thresholds wider (row 8: `0x8C 0x98 0xAC 0xEB` against `0x89 0x92 0xA2 0xD2`), which gives a flatter picture outside register set 2; the Hello Kitty pictures show a lower contrast than the retail ROM's on the same real camera (hardware).

**Which anchor table each build uses, by register set** (table A `0A:7C20` is the community's "High Light", `high_light` in the code of §19.8, and table B `0A:7C60` its "Low Light", `low_light`, §18.12). The names come from AntonioND's Game Boy Camera documentation (v1.1.1, repository `gbcam-rev-engineer`), whose "Matrix set 1 (high light)" and "Matrix set 2 (low light)" at its 16 contrast levels are exactly the matrices that tables A and B give at CONTRAST rows 1-16 with the ordinary dither variant (512 cells of 3 bytes, 0 differ; C, compared with the ROM tables for this page); that documentation does not say which register set uses which. The retail builds take it from the gain code in B (C, code, BGB and core); the Hello Kitty column is the result of B = 4, for G2 = 4, every recorded camera (C, code, and core for all five register sets: `sensor/scene_register_sets.csv`):

| register set | reg 1 | exposure C kept in the register set | Japanese, international, Gold | Hello Kitty |
|---|---|---|---|---|
| 0 | `0x20 \| G` | `0x0010`-`0x002F` (0.24-0.72 ms) | High Light (A) | Low Light (B) |
| 1 | `0xE0 \| G` | `0x0031`-`0x11FF` (0.75-70.3 ms) | High Light (A) | Low Light (B) |
| 2 | `0xE0 \| G2` | `0x0800`-`0x5FFF` (31.3-375 ms) | Low Light (B) | Low Light (B) |
| 3 | `0xE8` | `0x2800`-`0xBFFF` (156-750 ms) | High Light (A) | Low Light (B) |
| 4 | `0x0A` | `0x6000`-`0xFFFF` (375-1,000 ms) | High Light (A) | Low Light (B) |

The exposure ranges are those of the register-set switch table of §19.8 (C, code; C x 15.26 µs, the measured step, §19.1): C leaves a register set when it reaches the upper limit or falls below the lower one. The ranges of neighbouring register sets overlap, so one exposure can be found in two register sets, depending on the direction the light changed.

The retail builds switch the table only when they enter or leave register set 2. In Hello Kitty the register-set switch (bank `0x04`) still builds the right table, and the camera screen rebuilds it with B = 4 on the next frame, so the right table lasts about one frame; with G2 = 5 (a gain probe that ends on G = 2 or 3) B = 4 matches no gain code and every register set takes High Light, register set 2 included (C, code).

![One picture through the five register sets of the Japanese ROM (top) and of Hello Kitty (bottom) in the core's sensor model; red border on the Hello Kitty pictures whose dither table differs from the retail one](../sensor/scene_register_sets.png)

*Figure (C for the registers and tables the ROMs chose, core; I for the look of the pictures, the sensor model; `tools/jp/sensor_scene_sheet.py`, values in `sensor/scene_register_sets.csv`).* One grey picture used as the scene of the sensor model at five lights, 30,000 and 5,000 lx daylight, 300, 20 and 2 lx LED, after a power-on in room light; each ROM runs its own auto-exposure for 1,500 frames and the picture is its capture buffer. Both builds settle in the same register set at each light (reg 1 `0x20`, `0xE0`, `0xE4`, `0xE8`, `0x0A`), so a column compares one edge mode and gain, and the rows differ only by the dither table and the exposure: Hello Kitty takes Low Light in all five, the retail ROM only in register set 2. Its auto-exposure lengthens C by 11-32 % in register sets 0, 1, 3 and 4 at the default BRIGHTNESS (it meters the dithered picture, which Low Light makes darker), and what remains is the softer picture with light-grey dots in the white areas. The retail High Light pictures of the figure are taken at the BRIGHTNESS setpoint 72 instead of 84 (one step brighter, the option `--setpoint-high`), for display. The model has no real gain noise, stripes or vignetting, and the flat picture of register set 4 comes from its dark current at a 0.6-0.8 s exposure.

**The prototype `DEBAGAME` (C for the code, I for the order of the versions; §18.13, §18.14).** It has none of the mechanism above: one register set (2-D edge, G = 4, offset `0x8B` = −0.35 V), no register-set switch, coarse exposure steps (x 0.5 to x 2), and exposures never below `0x0021` ("below `0x21` is unusable" in its source; its recording on camera 1 never goes below `0x0022`). Its ROM carries plain-text leftovers of the developers' sensor source with Japanese comments, in banks `0x1E-0x27`, and they show the idea in an earlier form:

* **`GET_OFFSET`**: fill the matrix with `0x55` (commented "threshold `0x55` (1 V)"; `0x80` for mode 6 in the version the prototype runs, `0x70` in older copies), set the exposure ("charge time") to `0x0021` (0.50 ms; 0.53 ms; `0x0000`, the datasheet's optical black, in one older version), start the offset at `0x3F` (+0.99 V) and **lower it one step per capture** until the probe area turns black: a linear search of up to 63 captures, where the retail search needs 8. The compiled ROM runs it (C, BGB, `tools/proto_bgb_offset_search.py`) when MOVIE TEST is chosen in the menu, and only then: `PARA_SET` (`00:0F0A`) calls the search (`Sensor_FillDitherFlat`, `00:3732`) before it sets GAME_SEQ to the MOVIE TEST screen, once per entry (twice after B back to the menu and A again); Select, Start, the contrast and brightness keys do not run it again, and nothing runs it at power-on. In BGB, whose sensor picture never turns black (§18.9), register 0 walks the whole path `0xBF`, `0xBE` … `0xA0`, `0x81` … `0x9F`; camera 1's prototype recording runs at `0x8B` (O = −11) in all 128 captures (§18.13), a value on that path, so the recording starts after the search (I).
* **`CHECK_BLACK`**: "black level reached" when **every pixel of the probe area is black**: one whole tile at `0xA770` (64 pixels, x 56-63, y 56-63, the middle of the picture) in the version the prototype runs, one full line of 128 pixels at y = 109 (`0xAD0A`) in an older one.
* **The auto-exposure** (`SCREEN_CHECK`, `00:33DA`, C, code) sums 224 eight-pixel rows (448 bytes, `BIT_COUNT` = popcount(plane 0) + 2 x popcount(plane 1)) over the **whole picture**: every tile of tile rows 0-13 gives one row, staggered (rows 0, 3, 6, 1, 4, 7, 2, 5 over 8 tiles), so each of the lines 0-111, the hidden top lines included, is read in two tiles (16 of its 128 pixels), all with the same weight. It compares the count with a target (`AKARUSA`, "brightness") and changes the exposure by `C >> s` from tables, the scheme the retail loop kept. The source text left in the ROM describes the middle 8 x 7 tiles in a checkerboard, with a `ZENTAI` ("whole screen") switch; the compiled code is the whole-screen pattern (§18.14).

So the retail design kept the idea (an offset search against a flat threshold on dark pixels) and changed everything around it: a 12-pixel probe outside the picture, a tolerant 9-of-12 criterion, an 8-capture search, and one factory reference per register set, re-found at each power-on.

### 19.10 What the sensor model settled in place of real-camera tests

The core's sensor model (§19.12) replaces tests on real cameras (C for the runs, I for what a real sensor would read):

* **The sanity check's verdict.** With the tolerances `1B 13`, the intense-light vector of `CE10245109` gives NG and a dark vector OK, lens covered (differences `+41` / `+49` against `-04` / `+00`, `tools/jp/calib_screens_core.py`, §8); with `AA AA`, all three of its records give OK.
* **The gain probe's winner.** With camera 1's vector the probe takes G = 0 at every light from lens covered to direct sun (`0xD588` = 0, `0xD589` = 4 after power-on), as on the recorded boots (§18.4). G > 0 needs a vector or a sensor that the probe's first trial fails; no recorded or synthetic camera does.
* **Bit 1 of `0xA000` and the `0xD5` matrix of the gain probe** (§18.9): bit 1 is a P / M selector, `0xD5` is 2.5 V, the probe's reference voltage.
* Not planned (the jitter is observed and its vectors are known, §18.13): a bus recording of the jitter itself.

### 19.11 Glossary

| term | meaning here |
|---|---|
| MAC-GBD | the camera chip of the cartridge: mapper, SRAM, sensor interface and 2-bit quantiser |
| matrix | the 48 thresholds (16 cells x 3) the MAC-GBD compares each pixel with; flat = all equal |
| pixel test | 12 pixels of the hidden top lines compared with a flat matrix; pass = at least 9 (or 8) read black |
| O (offset), Z | reg 0: a voltage added to the pixel output (32 mV steps); Z = 10 in all live and measuring captures |
| V (Vref) | reg 7: the output node bias, 0.5 V steps; 3 = 1.5 V in normal use |
| G, N, VH, E | reg 1 / reg 7: gain, edge mode and edge ratio |
| register set | one combination of reg 1, reg 7 and reg 0 used together; the live view has five, each with its range of exposures |
| offset search | the 8-capture successive approximation that finds O for one register set and one threshold |
| threshold scan | the matrix sweep that finds the threshold between the 8th and 9th black pixel: one vector byte |
| calibration vector | the 12 reference thresholds, one per factory configuration |
| reference threshold | one byte of the vector: the flat-matrix value at which a configuration's dark pixels flip, measured at the factory |
| gain probe | the power-on test that picks the gain G of register sets 0-1 (and so of register set 2) |
| setpoint | the BRIGHTNESS setting, the divisor of the metered sum |

### 19.12 A realistic sensor in the core (the model I, its checks C)

The model uses all the information available on the sensor, with the M64283FP datasheets of the sensor repository ([Mitsubishi-M64282FP-dashcam](https://github.com/Raphael-Boichot/Mitsubishi-M64282FP-dashcam), *Docs and research/Bibliography*): the M64283FP "has a very similar light behaviour as the M64282FP" and its datasheet gives the output against illuminance. The model is in `coverage/src/cam_model.h`, shared by the project's cores, and is their default (`gb_cam_model(0)` or `GBCAM_SENSOR=old` gives back the old synthetic picture, which filled `0xA100-0xAEFF` with one picture whatever the registers); `gbcov.py` drives it (`cam_model`, `cam_scene`, `cam_unit`, `cam_log`). Every ROM was run again with it, one recipe for all, the light given as a scene in lux (ROADMAP item 14, docs §13.9). The table below lists every parameter it uses and where each comes from; the paragraphs after it give the details.

**The parameters of the model.** *Source*: **measured** on real cameras (bus recordings, frames, the lens), **datasheet** (M64282FP, or the M64283FP light curve), **fitted** on camera 1's recorded searches, **inferred** (a hypothesis or a convention, used as a working value).

| parameter | value in the model | source | evidence |
|---|---|---|---|
| light response: output above black against illuminance x exposure | the 5 curves of 16 µs, 128 µs, 1 ms, 10 ms and 100 ms (55 markers), log-log between markers, two neighbouring curves mixed in log exposure | datasheet (M64283FP, page 20, at G = 4, Vref 1.5 V) | 19.12 below; `sensor/m64283fp_sensitivity_curve.csv` |
| saturation of the curves | 2,273 / 2,096 / 2,119 mV (1 / 10 / 100 ms); 2,200 mV for 16 and 128 µs | datasheet; inferred for the two short curves (not reached in the graph) | 19.12; `coverage/src/cam_model.h` |
| input referral | the curve divided by 10 (it is plotted at G = 4) | datasheet (its gain condition) | 19.12 |
| exposure | C x 16 / 1,048,576 s (15.26 µs a step) | measured (bus timing, real captures) and Pan Docs; datasheet 16 µs | §18.2, §18.16, §21.4 |
| capture time | 32,441 + 16 C machine cycles, + 512 when N = 0 | measured (logic-analyser captures) | §18.16; `sensor/real_datalogs_check.txt` |
| live-view frame rate | 8.53 to 0.93 captures per second: one capture every 7 LCD frames (117.2 ms) from C = 0x0010 to about 0x0E60 (56 ms), then whole frames more, about ceil((64,200 + 16 C) / 17,556), up to 64 frames (1.072 s) at C = 0xFFFF | measured (the start times of 1,999 consecutive live-view captures of two real cameras); the formula fitted on them (382 of the 387 periods above 7 frames) | §18.16; `sensor/real_datalogs_captures.csv` |
| gain | 14.0-51.5 dB by gain index, + 6 dB with G4 | datasheet (M64282FP) | §18.2 |
| edge modes and ratio α | H, V, 2-D kernels (P + α(2P − W − E) ...), α = 50-500 % | datasheet (M64282FP) | §18.2 |
| offset O | sign + 5 bits, 32 mV a step | datasheet (M64282FP), consistent with the recorded searches | §18.2, §18.3 |
| reference voltage V | 0.5 V a step | datasheet (M64282FP) | §18.2 |
| dark level below Vref per unit of gain, w | 9.3 mV positive, 12 + 4α mV H / V edge, 15 + 4α mV 2-D edge | fitted (camera 1: 5 boot and 12 factory searches) | 19.12; `sensor/sar_check_real.txt` |
| fixed output shift | −28 mV | fitted (camera 1) | 19.12 |
| dark current kd | 0.011 V/s | fitted (camera 1) | 19.12 |
| Z = 00 shift (zero-point clamp off) | −0.25 G V | fitted (the gain probe passes at G = 0, as on both real cameras) | §18.4, §19.7 |
| noise | 2 mV rms, Gaussian | inferred | `coverage/src/cam_model.h` |
| MAC-GBD threshold scale | threshold = 3.0 V x byte / 255 (`0x55` = 1 V) | inferred (the prototype's source comment) | §19.6, §18.14 |
| comparator polarity and cell order | black (3) if V < threshold 1, then 2, 1, 0; cell 4 (y mod 4) + (x mod 4) | inferred (MAME, dither-pattern-gen, Pan Docs) | §7, §18.12 |
| `0xA000` bits 2-1 = 00 | negative image, only when N = 0 | inferred (AntonioND's measurements and the datasheet) | §18.2, §13.9 |
| lines written | 0-119 (`0xA000-0xAEFF`); a real sensor also writes lines 120-127, 122-127 saturated | inferred (a model choice: the camera's decisions, the pixel test and the metering, read nothing below line 103) | §9 |
| sensor unit | camera 1 (`gb_cam_unit(1, 0.011, 0.002)`) | fitted | 19.12; `sensor/model_check.txt` |
| focal length | 3.5 mm | measured | `sensor/lens_model.csv` |
| aperture | 1.78 mm (f/1.97) | measured (with a ruler) | `sensor/lens_model.csv` |
| no infrared filter | the camera has none | hardware (and the sensor's strong response to infrared) | 19.12 |
| lens transmission | 90 % | inferred | `sensor/lens_model.csv` |
| scene reflectance | 18 % grey | inferred (photographic convention) | `sensor/lens_model.csv` |
| infrared factor (signal without filter / with) | halogen and incandescent 7, daylight 2.5, LED and fluorescent 1 | halogen: datasheet ratio (10 mV/(lx·ms) against 1.4); daylight: computed from black-body spectra; LED / fluorescent: inferred | 19.12; `sensor/lens_model.csv` |
| light after a reset | 3.1 lx at the face (a room at 300 lx, LED) | inferred (a convention of the runs) | `coverage/src/cam_model.h` |

**The light response (C, read from the datasheet).** The Japanese M64283FP datasheet (Ver. 2.2.3, page 20, 特性曲線: 感度特性, clamp off, 25 °C, infrared-cut filter; Vdd 5 V, 500 kHz, Vref 1.5 V, gain G = `04h`) plots the output above the black level (mV) against the illuminance at the sensor face (lx) for six exposures. The graph is vector drawing, so `tools/sensor_curve_extract.py` reads every marker exactly (55 points, [`sensor/m64283fp_sensitivity_curve.csv`](../sensor/m64283fp_sensitivity_curve.csv); the Japanese labels come from the PDF text). Examples: 1 ms at 77 lx gives 51 mV, at 741 lx 1,707 mV, and saturates at 2,273 mV; 10 ms at 8.4 lx gives 82 mV; 100 ms at 1.4 lx 138 mV; 1 s is saturated from 1.4 lx. The response depends mostly on illuminance × exposure (within a factor of 2 between the series) and grows slightly faster than linear (log-log slope about 1.1 at low signal, 1.4-1.6 near saturation). The M64282FP datasheet itself gives only the detectable range (1-10,000 lx, halogen) and a 2.0 V peak-to-peak output; its gain table (14-57.5 dB) and edge formulas (P + α(2P − W − E), P + α(4P − N − S − E − W) ...) are used as written.

**The model (per pixel; I where fitted).** `s` = the curve at the pixel's illuminance and the exposure (`C` × 16 / 1,048,576 s), two neighbouring series mixed in log exposure at the same illuminance × exposure, divided by 10 (input-referred, the curve being at G = 4), plus a dark current `kd t`; the edge kernel of reg 1 / reg 7 on that field; then `V = Vref + O + G q − 28 mV − G w` (`G` linear gain, `w` a dark level below Vref per unit of gain: 9.3 mV in positive mode, 12 + 4α mV H / V edge, 15 + 4α mV 2-D edge), `−0.25 G` more when Z = 00 (no zero-point clamp), noise 2 mV; the MAC-GBD then gives 3 / 2 / 1 / 0 by the three thresholds of the pixel's cell (scale `0x55` = 1 V, 19.6).

**Fitted on camera 1** (the five boot searches and the twelve factory searches of its bus recordings): `w`, the 28 mV and `kd` = 0.011 V/s; the Z = 00 shift so that the gain probe passes at G = 0 as on every real camera (§19.7, §18.4).

The scene is the illuminance **at the sensor face**.

**The lens**: focal length 3.5 mm (35 mm equivalent, crop factor about 10), aperture opening **1.78 mm, measured** (with a metric ruler on the lens), so f/1.97 and `face = scene x reflectance x transmission / (4 N^2) = scene x reflectance x transmission / 15.46`.

**No infrared filter** (the camera has none and the sensor is very sensitive to infrared), while the datasheet curve was measured with an infrared-cut filter.

The datasheet itself gives the factor under halogen light: its electrical table has S = 10 mV/(lx·ms) without a filter (condition 1: halogen, no infrared filter, gain `04h`), the curve a median 1.4 mV/(lx·ms) with the filter (1.0-1.9 between 100 and 1,000 mV): about **7** (C, both from the datasheet; the curve's light source is not named on page 20 and is taken as halogen, I).

Black-body spectra through a typical silicon response and an infrared-cut edge at 650-700 nm give 4.5-9 for halogen (2,856-3,200 K), **2-3 for daylight** (5,500-6,500 K), and white LED or fluorescent light carries almost none (**1**) (I, computed).

So the model's scene is the lux the datasheet curve would see: `face = scene x reflectance x 0.9 x infrared factor / 15.46`, `gbcov.face_lux(scene, reflectance=0.18, light='daylight' | 'halogen' | 'incandescent' | 'led' | 'fluorescent')` (18 % grey, the photographic mid-grey; the lens's 90 % is I; objects reflect infrared differently, foliage much more: not modelled).

In daylight: a cloudy day at 10,000 lx gives about 260 lx at the face, sunlight at 100,000 lx about 2,600; a room at 300 lx gives about 3 lx under LED light and about 22 under incandescent bulbs.

**Checked against the real camera (C: `tools/sensor_model_check.py`, [`sensor/model_check.txt`](../sensor/model_check.txt)).**

| check | result |
|---|---|
| Boot of the Japanese ROM, camera 1's recorded vector, 0 lx | 58 captures (the real bus: 58); the gain probe passes at G = 0; **all five searches capture for capture the real ones** (`BF 9F A0 B0 A8 A4 A2 A3`, `… A2 A3`, `… A6 A5`, `… AC AA A9`, `… A6 A5`) |
| the same in the player's light (the boot runs in it; through the lens, 18 % grey) | room at 300 lx, LED (3.1 lx at the face) and incandescent (22 lx): **5 of 5** the same; by a window in daylight, 1,000 lx (26 lx): 4 of 5, the G = 10 search one step lower (`A3` for `A4`); outdoors, overcast, 10,000 lx (262 lx): 0 of 5, offsets one to four steps lower, the G = 10 search far down (`04`); in the sun, 100,000 lx (2,620 lx): three searches lower V (as camera 2's strong-light calibration, 18.13) |
| Factory calibration from the blank save, 0 lx | 163 captures (camera 2 in room light: 164); 8 of 12 offset searches end on camera 1's last capture, 12 of 12 within one step; vector `7E 7D 7E 7C 7D 7E 7D 7E 7C 7C 7C 6A` against camera 1's `7E 7D 7D 80 7D 7C 7D 7B 7C 7B 79 6A` (byte 11 exact; byte 3 is 4 off, byte 10 3) |
| Hello Kitty cold boot | its `Cam_ORegSAR_Table_Above` (`04:48A0`) is read at every boot (5 bytes in the dark, 9 at 1,000 lx), as the real camera does (the step `A0 -> B0` of every real search is an Above step) |

**What the model adds on light** (I, the model; the rules themselves are in §19.6 and §19.7). With the lens above, a factory calibration is spoiled from about 2 lx at the sensor face (about 190 lx in a room at 18 % grey under LED light, about 27 lx under incandescent bulbs: 443 captures, nothing stored), and its last bytes already drop at 0.5-1 lx (vector bytes 8-11 `76 76 6B 00` / `71 71 53 00`): its 125-500 ms measurements at G = 4-10 saturate in any room light. Under the old synthetic picture every boot search took the same path and never read Hello Kitty's `Cam_ORegSAR_Table_Above`; the model reads it, as the real camera does (table above). Its negative-image rule for `0xA000` bits 2-1 = 00 applies only when N = 0 (§13.9). The lens and light values are in `sensor/lens_model.csv`, each with its tag and source, and `gbcov.face_lux` reads them from there: the hypotheses (transmission 90 %, the infrared factors) are working values, edited in that file.
