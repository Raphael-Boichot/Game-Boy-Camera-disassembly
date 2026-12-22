# Calibration example saves

128 KB SRAM images of one camera (international ROM), each made by a **factory calibration** started from a save filled with `0xAA` (docs §8), then a power cycle (the camera formatted every slot). They hold **no photo**: the 30 slots are empty and RAM bank 0 holds only the last raw capture of the calibration (a binarized frame of sensor noise). Kept as examples; the saves that hold photos stay out of git.

| file | calibration | vector `0x04FF2-0x04FFD` | checksum | md5 |
|---|---|---|---|---|
| `CE10245109_calibration_in_dark.sav` | in the dark (normal use afterwards) | `7E 7E 7E 7E 79 79 78 76 73 70 67 68` | `97 25` | `1422cc5359ccea6752c930c3e2c89232` |
| `CE10245109_calibration_in_intense_light.sav` | under an intense light (violent jittering afterwards) | `27 2C 4E 5B 27 33 5D 6D 80 9A BD B3` | `B7 51` | `0155348893a0e255c7d4d8eaa55ab790` |
| `CE10245109_calibration_in_varying_light.sav` | in light that changed during the run (jittering) | `27 2B 4D 7D 77 74 5D 6D 66 49 BC B3` | `FC 52` | `39ce49baeda7c4249b83f499c1cb3f11` |
| `blank_AA_128KB.sav` | none: 131,072 × `0xAA`, the starting save (rebuilt: the uploaded copy had been converted to text, every byte replaced by `EF BF BD`) | twelve `0xAA` → factory calibration at the next boot | `AA AA` | `be68df46e3cf60b559376a35f9fbb05d` |

In all three calibrated saves the echo at `0x11FF2` equals the primary, both checksums are valid, and the tolerance bytes `0x04FF0-0x04FF1` stay `AA AA` (the calibration does not write them; retail saves hold `1B 13`). Analysis: docs §18.13 (vectors, band references, jitter), §8 (what the fast calibration sanity check would say), §18.15; derived table `../calib_vectors_light_CE10245109.csv` made by `tools/jp/calib_vector_bands.py`.

## Calibrations at four temperatures

Four more saves of one real camera (hardware). It ran its factory calibration in a freezer, outdoors, in a room and on a radiator, at the temperatures below. They have the same layout as the three above: every slot formatted, RAM bank 0 holding the last raw capture of the calibration (a frame of sensor noise), no photo. The files do not hold the serial of the camera nor the name of its ROM. The study of the vector against temperature is in docs §18.13 (`tools/jp/calib_temperature.py`, table `../calib_vectors_temperature.csv`).

| file | temperature | vector `0x04FF2-0x04FFD` | checksum | md5 |
|---|---|---|---|---|
| `calibration_temp_minus11.5C.sav` | −11.5 °C, in a freezer | `7D 7D 7D 7C 7A 78 76 75 74 71 67 6D` | `96 32` | `f8cf18ddafada9f4abd3bcae0f5e7661` |
| `calibration_temp_plus07.0C.sav` | +7.0 °C, outdoors | `7C 7E 7E 7E 79 78 77 76 72 70 67 6C` | `96 2E` | `aff5621199e3ec9c557c5a539cccddca` |
| `calibration_temp_plus16.9C.sav` | +16.9 °C, in a room | `7C 7E 7E 7D 79 78 76 76 74 73 68 6B` | `99 27` | `c0bd7a041feecc150b89b9a2152470b9` |
| `calibration_temp_plus37.2C.sav` | +37.2 °C, on a radiator | `7D 7D 7D 7C 7A 79 78 75 74 72 68 68` | `96 2C` | `269dc35ac03abb2a3a3c1ff70aa5b2d1` |

In all four the echo at `0x11FF2` equals the primary, both checksums are valid, and the tolerance bytes are `AA AA` (C, `tools/jp/calib_vector_bands.py`).
