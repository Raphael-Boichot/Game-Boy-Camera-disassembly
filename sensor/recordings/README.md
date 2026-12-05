# Bus-analyser recordings of the M64282FP register loads (the owner's)

The owner recorded the eight sensor registers as they reached the M64282FP of real cameras, with a logic analyser on the sensor's wires. These workbooks are copied unchanged (2026-11-22, owner's request) from his sensor repository, [Play-with-the-Game-Boy-Camera-Mitsubishi-M64282FP-sensor](https://github.com/Raphael-Boichot/Play-with-the-Game-Boy-Camera-Mitsubishi-M64282FP-sensor), commit `eae460ee9bacb716f38627a81c040a7ef81d1872` (GPL-3.0, like this repository):

* `camera1_2024/`: folder `Research on real camera 2024` (camera 1, the unit of docs §18.4-18.6). The three workbooks of docs §18 are `Search_for_sensor_at_boot.xlsx` (boot), `Calibration_procedure.xlsx` (factory calibration) and `Exposure_strategy_regular_camera_volts.xlsx` (live view); the others are the Hello Kitty and DEBAGAME ROMs on the same unit, a zeroed calibration vector (`00_save`), and the owner's working sheets (`Blank`, `Register_storage`, `Exposure_strategy_regular_camera`).
* `camera2/`: folder `Research on real Camera` (camera 2, an earlier unit; its raw captures have the same channel order as camera 1's: 0 START, 1 SIN, 2 LOAD, 3 RESET, 4 XCK, 5 READ, as the owner's `Data_analysis_4.m` reads them): boot, two factory resets, normal use, violent exposure changes, and `Sensor_Registers.xlsx`.

**Added by the owner on 2026-12-04:** the raw captures (`.sal`, Saleae Logic 2; his procedure: open them in Saleae Logic, export the channels to CSV, decode with the Matlab / Octave scripts now next to them, `Datalogger_analysis.m`, `Data_analysis_4.m`), the saves of camera 1 (`.sav`), and the PDF, PNG and JPG illustrations of camera 2. This repository reads the `.sal` files directly: `tools/sal_read.py` (no Saleae software needed) and `tools/sensor_sal_check.py` (every capture decoded from the wires, checked register for register against the workbook rows below, and timed: `sensor/real_datalogs_captures.csv`, `sensor/real_datalogs_check.txt`, docs §18.16).

Decoded here, byte for byte the committed files (checked 2026-11-22):

```bash
python3 tools/jp/sensor_decode.py sensor/recordings/camera1_2024/Search_for_sensor_at_boot.xlsx \
    sensor/recordings/camera1_2024/Calibration_procedure.xlsx \
    sensor/recordings/camera1_2024/Exposure_strategy_regular_camera_volts.xlsx OUT        # -> sensor/{boot,calibration,live}_rows.csv
python3 tools/jp/sensor_more_recordings.py sensor/recordings/camera1_2024 sensor/recordings/camera2 OUT \
    --saves "<clone of the sensor repository>/Research on real camera 2024"                # -> sensor/more_recordings/
```
