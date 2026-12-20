# MX23C8004 die: cell organisation and the prototype ROM drawn on it

The goal: to see if the unknown data of the prototype ROM, by chance, forms a secret image when written on silicon. Sadly, the metal lines cover the bits so that chip decapping does not reveal the data organization that would ease drawing bits on top of chip images. Decapped maskrom shown here is from a regular Pocket Camera, but the chip is the same on the prototype camera (MX23C8004). 

Result: inconclusive for the moment, but not that much effort was put on it, it's just a side quest. Next text is just machine generated content.

-----------------------------------------------------------------

Work of 2026-11-28 on the die photos of this folder (`../MX23C8004_Pocket_Camera_*.jpg`) and on the prototype image `GBD-IMPACT8M.gb` (md5 `19b50a5f67ef4f0d015e7d813370756e`, not in the repository: project files). Question: could the arrays of banks `0x08`-`0x19` of the prototype be a picture that shows when the bits are engraved on the die? Answer so far: the cell grid is measured, and no layout tried draws a picture (I).

Evidence tags as in `CONTRIBUTING.md`: **C** measured on the photos or the ROM by the scripts below, **I** inferred, **?** open. Every number below is printed again by the two scripts.

## Results

| Scale | Finding | Tag |
|---|---|---|
| Whole die | two arrays (x 112-576 and 765-1235 px on `whole_chip.jpg`, 1453 x 3049) on both sides of a row-decoder spine (x 578-762); both span y 252-2585 | C |
| Whole die | 129 evenly spaced dark lines per array, so **128 strips per array**, 256 in all, pitch 18.23 px (FFT 18.25); the spine repeats every 36.49 px = **2 strips** (one decoder cell per pair of strips) | C |
| Whole die | 8 Mbit / 256 strips = **32,768 bits per strip**; a strip measures about 467 x 18.2 px (25.6 : 1) | C |
| Whole die | the hatched band under the arrays (y about 2585-2630) and the logic below it are periphery (column select, sense amplifiers), not cells | I |
| Cells | 32 metal lines fitted on `details_obfuscated.jpg` (1600 x 1200), **pitch 44.13 px**; folded on that pitch, the gap between two metal lines has two troughs and a ridge at half pitch: a buried line under each gap, **cell pitch 22.07 px** | C |
| Cells | in the uncovered left margin, **32 word lines** (y 289-975, pitch 22.11 px fitted, 22.04 px FFT) cross the strip: rows and columns have the same pitch, the cells are **square** | C |
| Cells | the band below the storage area repeats the band above it 893 px lower (one strip): the close-up is **49.0 x** the whole-die photo; a strip is then 515-522 metal lines and **1,030-1,044 cell columns** wide | C |
| Strip | **1,024 columns x 32 rows**; about 512 visible metal lines, two cell columns under each; a few spare columns at the edges are possible | I (C for the counts) |
| Die | each array is a grid of **1,024 x 4,096 square cells** (128 strips of 32 rows), the die **2,048 x 4,096** split by the spine | I |
| Cells | the contact row at the top of the close-up has one contact every ~88 px (every second metal line); the other half is expected in the band at the other end of the strip | C (spacing), I (other end) |
| Cells | the beaded texture of the metal lines is **not** locked to the word-line grid: folded on the grid it varies by ±0.5 grey level for a bead spread of 11.8, the spectral power at the word-line period is 217 against a background of 210, and the beads are about 40 px long with no fixed phase; grain of the aluminium, not bits | C |
| Cells | the code is not visible on these photos: removing the metal and staining the implants (Dash etch) is needed to read it | I |

The geometry agrees with Macronix's flat-cell ROM patents: US5117389 (filed 1990, "two core cell pitches are allocated for each metal line pitch", metal lines alternating data and virtual ground, banks with bank-select lines) and US5621697 (1995, metal-to-diffusion contacts staggered above and below the banks). Neither gives the number of word lines per bank: the 32 comes from the photo. No public decap or bit map of an MX23C8004 or a close Macronix part was found (search of 2026-11-28).

`../MX23C8004_ROM_Visualization_Summary.pdf` reached a 1024 x 32 strip from the overall aspect ratio; that match counts the spine as cells (without it the two arrays measure about 0.40, not 0.48). The cell counts above reach the same strip independently, and the "~512 vertical features" of `top.jpg` are the metal lines.

## The prototype ROM on the grid

What banks `0x08`-`0x19` hold is described in `../../../roms/prototype_debagame/README.md` (section *Leftovers*): PC memory heads, then two continuous arrays of 381 cells a row (binary cells in `0x08`-`0x10`, one `0x30`-`0x3F` cell per byte in `0x11`-`0x19`). Here they were only drawn on the die.

* **Bit-flip agreement** (C, layout-independent): for each address bit, how often a stored bit is unchanged when only that bit of the address flips. Whole ROM: A0..A19 = 0.81 0.88 0.88 0.87 0.86 0.84 0.81 0.79 0.82 0.79 0.77 0.74 0.74 0.71 0.70 0.67 0.62 0.58 0.57 0.57 (random pairs 0.58). Banks `0x08`-`0x19`: 0.98 at A0-A2 down to 0.58 at A18. The values fall with the bit, as data read in one sequence do; a picture stored with a power-of-two row would add a second peak at the bit where a row wraps. The small bumps (A8 on the whole ROM, typical of tile data; A12 and A14 in banks `0x08`-`0x19`) are no such peak (I).
* **Four plain layouts** ([`rom_on_die_layouts_M1-M4.png`](rom_on_die_layouts_M1-M4.png), 1/4 size, grey bar = spine): M1 256 columns per data bit (D0-D3 left array, D4-D7 right), rows from A8-A19; M2 A19 picks the array, 128 columns per data bit, rows from A7-A18; M3 as M2 with the 8 bits of a byte side by side; M4 as M2 with A0-A4 picking the row in a strip. No picture; the white blocks are the `0x30` cells of the digit array (bits 4 and 5 set), the black ones `0x00` runs (C, drawn).
* **Flat-cell column orders** ([`rom_on_die_flatcell_best.png`](rom_on_die_flatcell_best.png), [`rom_on_die_flatcell_M1_crop.png`](rom_on_die_flatcell_M1_crop.png)): the 4 cell columns around each data + ground pair of metal lines in each of 12 orders, every second group mirrored or not, every second strip flipped or not, on M1-M4: 192 variants ranked by neighbour agreement. Best: M1 with order (0, 2, 1, 3) and mirrored groups, side-by-side agreement 0.8123 -> 0.8627; that order makes A1, the smoother bit above, the step to the next cell, a gain any byte-oriented data would show (I). Flipping every second strip changes the row-to-row agreement by 0.002. No picture at 1/4 size; at full resolution the binary array shows as slanted streaks, its 381-cell rows wrapping on a 256-cell grid (C, drawn).

Not excluded (?): a column scrambling other than the ones tried. A Dash-etched photo, read with maskromtool and compared with the dump, would settle where every bit sits.

## Files

* `scale1_whole_die_strips.jpg`: arrays (cyan), spine (magenta), the 129 strip boundaries (yellow every 8, numbered every 16); `scale1_top_bottom_check.jpg`: top and bottom of the arrays at full resolution.
* `scale2_cells_annotated.jpg`: metal lines (yellow), hidden lines (cyan), the 32 word lines of the margin (green), the storage area (magenta).
* `scale3_beads_vs_wordlines.jpg`: the word-line grid over the metal lines, 2 x.
* `rom_on_die_*.png`: the renders above.
* `tools/die_geometry.py [PHOTO_DIR] [OUT_DIR]`: scales 1-3, prints the measured values and draws the four photo figures (`python3 analysis/tools/die_geometry.py . analysis` from this folder).
* `tools/rom_on_die.py ROM.gb [OUT_DIR]`: bit-flip agreement, the four layouts, the 192 flat-cell variants and their figures (numpy, scipy, Pillow).
