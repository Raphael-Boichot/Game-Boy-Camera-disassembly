# Sensor: recordings, calibration saves and checks

AI slop, do not trust until human validation.

The image sensor (Mitsubishi M64282FP) as the camera ROMs drive it: real data and the checks made on it, moved here from
`tcrf_check/assets/sensor/`  (a topic folder like `link_protocol/`; nothing here is TCRF material). It serves every
camera ROM: the Hello Kitty forced runs use the same calibration routes. The docs are §5-§10 and §18, with the readable guide in
[`docs/19_sensor_guide.md`](../docs/19_sensor_guide.md); the scripts are `tools/jp/sensor_*.py`, `calib_*.py`, `bgb_calib_sanity_check.py`.

* `calibration_saves/`: three real saves of camera CE10245109 calibrated in the dark, in intense light and in varying light, four saves calibrated at −11.5, +7.0, +16.9 and +37.2 °C (`ROADMAP.md` item 29), and
  the blank save of 128 KiB of `0xAA` that makes the boot run the factory calibration.
* `real_datalogs_captures.csv`, `real_datalogs_check.txt`: the raw logic-analyser captures of the sensor bus of cameras 1 and 2 (`recordings/camera1_2024/*.sal`, `recordings/camera2/*.sal`, read by `tools/sal_read.py`) decoded by `tools/sensor_sal_check.py`: one row per capture (registers, exposure and read-out times, the MAC-GBD's sequence in M-cycles) and the check against the workbook rows and the cores' capture time (docs §18.16).
* `bgb/`: BGB recordings of the register writes and captures (boot, `0xAA` boot, `0xFD` / `0xFF` boot combos, live view in several lights).
* `recordings/`: the bus-analyser workbooks (camera 1 and camera 2), copied from the sensor repository; the CSV files of this folder and of `more_recordings/` are decoded from them (`recordings/README.md`).
* `more_recordings/`, `dither_variants/`: further captures and the dither tables they gave.
* `scene_register_sets.png`, `scene_register_sets.csv`: one picture through the five register sets of the Japanese ROM and of Hello Kitty in the core's sensor model, with the registers and the dither table of each capture (`tools/jp/sensor_scene_sheet.py`, docs §19.9).
* `m64283fp_sensitivity_curve.csv`: the light response read from the M64283FP datasheet (`tools/sensor_curve_extract.py`); `model_check.txt`: the core's sensor model against camera 1 (`tools/sensor_model_check.py`, docs §19.12).
* The csv / txt files: the register sites, calibration rows, dither matrix order, exposure, SAR and meter checks, the 128 x 128 pixel map.
