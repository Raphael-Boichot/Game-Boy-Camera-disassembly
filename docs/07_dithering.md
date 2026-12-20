[README](../README.md) · [Section index](index.md)

## 7. Dithering pattern selection (high/low)

Traced fully to source. `Cam_BuildDitherMatrix`
(bank 0x0A `0x42BA`) is a *dispatcher*, not itself the ramp builder — it branches three ways on
`0xd59c`:

- **`0xd59c == 0`** → `Cam_Dither_Flat` (`0A:440C`): writes the **same** 3-byte pattern (`0xd583,0xd584,0xd585`) into
  all 16 register groups uniformly. A **flat/uniform threshold matrix** — effectively no spatial
  dithering, every 2×2 (or however the hardware groups them) cell gets an identical comparator
  value. This is one of the three live-view dither variants (set by the option cross, `06:6753`).
  It is **not** what the boot and calibration test captures use: those fill `0xa006-0xa035` with
  one flat value through their own inline loops (`0a:4738`, `4783`, `47ba`, `47f1`, `4827`,
  `4885`, `48a2`, `4968` and the three in `Cam_ThresholdConverge`, §18.3). All 48 cells equal means a binarized capture: each pixel is only above or below that one level, and the code reads 12 pixels of it. The level is `0x80` for the gain probe and the 12 offset searches of the factory calibration (part 1), a value moved from `0x80` one step per capture in its 12 threshold scans (part 2: the midpoint where 8 / 9 of the 12 pixels flip is the stored vector byte), and the five register-set references of the vector in the five offset searches of every ordinary boot (§8, §18.4, §18.15). The fast calibration sanity check runs parts 1 and 2 the same way. The prototype's `GET_OFFSET` already did this (one flat value, `0x55` "1 V" or `0x80`, and a black-pixel test, §18.14).
- **`0xd59c == 1`** → `Cam_Dither_RampA` (`0A:4427`): a computed **linear 16-level ramp** from `0xd583` in steps of
  `swap($d584-$d583)`, written across the matrix in the interleaved group order I found last
  session (not simple ascending order — matches the hardware's expected scan order for the 4×4
  comparator block).
- **else (≥2, the normal-photo path)** → the fall-through ramp code: same idea as `0xd59c==1` but a
  visibly different write order/grouping (`0xa006→0xa024→0xa01e→0xa00c→0xa015→0xa033...` vs the other
  variant's `0xa006,0xa012,0xa009,0xa015` grouping) — **not yet fully diffed against variant 1**, but
  clearly a second, distinct interleaving. `0xd59c` is set to **1** when the live view is entered
  (and **2** for the SHOOT variants with `0xd7e3` = `0x0a`, `0x0b`, `0x15`, `06:5e3e-5e47`), so the
  ordinary live view uses variant 1 and this one is the other two variants' (§18.7). **On screen
  (C, §18.12):** the first option of the option cross (Left key) is labelled ベタぬり with OFF / ON:
  ON = 0 (flat), OFF = 1, or 2 in the three variants named above.
- **Update (decoded cell by cell, §18.12; the write orders and the formula are C, the cell geometry is I):** the matrix is 16 cells x 3 bytes, cell n at `0xA006 + 3n` (Pan Docs, Game Boy Camera, `A006-A035`: the cells are "sorted by rows", and its sample code uses the cell `6 + (y·4 + x)·3` for the pixel (x, y) taken modulo 4, which is the row order assumed here). **`0xD59C = 1` (`0A:4427`) is a 16-level ramp in 4x4 Bayer order**: the level of cell n (rows of four cells) is `0 12 3 15 / 8 4 11 7 / 2 14 1 13 / 10 6 9 5` (the textbook Bayer matrix, transposed), and byte k of a cell with level r is `a_k + floor(r (a_k+1 - a_k) / 16)` for the four anchors a b c d = `0xD583-0xD586`. **`0xD59C = 2` (the fall-through, `0A:4307`) is not a second ramp order but four levels in 2x2 blocks of cells** (top-left 0, bottom-right 1, bottom-left 2, top-right 3; `a_k + floor(g (a_k+1 - a_k) / 4)`). `0xD59C = 0` is the flat fill with the first value of each sequence. So the "2x2 cell" guess above is right for variant 2 only, and "not yet fully diffed against variant 1" is closed. Tool and table: `tools/jp/sensor_matrix_order.py`, `sensor/dither_matrix_order.csv`.

**Table selection** (which 16-row, 4-bytes/row source table feeds `0xd583-0xd586`), from
`Cam_BuildDitherMatrix`'s own entry logic — confirmed, all 6 call sites in bank 0x0A checked:

```
B = 0xd587 (active gain index)   C = 0xd59b (CONTRAST setting 1-16, row = C-1)
if B == 0xd588 (winner of the gain probe, 0-3):   table = 0x7C20
elif B == 0xd589 (gain index of register set 2, 4 or 5):  table = 0x7C60
elif B == 0x08:                                   table = 0x7C20
else:                                            table = 0x7C20   (default)
```

So `0x7C20` serves register sets 0, 1, 3 and 4 and **`0x7C60` only while the active gain is `0xd589`, i.e. in
register set 2** (2-D edge mode, gain index 4 / 5, exposures 53-347 ms (datasheet: 55-364 ms), §18.6): `0xd589` is 4 or 5 for
every unit, and register set 2 is the second register set of the live view, not a bright-scene special case. Register set 2 is the register set of room light (100-300 lux of daylight-like light in the core's sensor model, `sensor/dither_table_lux.csv`, §18); what it gains from a table of its own is the developers' choice, not stated by the code (closed). The row index is the CONTRAST key
(1-16, default 8): row 1 = `80 8F D0 E6` (thresholds spread over `0x80-0xE6`), row 8 = `89 92 A2 D2`,
row 16 = `92 92 92 92` (a single flat threshold); all rows of the three tables are in
`sensor/dither_tables.csv` and no sensor register is written by the key (§18.7).

There is also a **third, completely unreferenced table** at bank 0x0A `0x7CA0` (same shape, 16×4
bytes) — confirmed zero references anywhere in the ROM: genuine unused/leftover data.

---
