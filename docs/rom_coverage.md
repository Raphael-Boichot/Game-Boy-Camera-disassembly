# ROM coverage

What the runs reached in each ROM, byte by byte, in the legend of the Japanese map (`tools/reach_draw.py`; the Japanese map by `tools/rom_reach_map.py`, the others by `tools/reach_map.py --tag TAG ROM`): blue executed or read in a run, light blue executed or read only in forced runs, green (ports) not run here but the same code as a Japanese routine that ran, purple proven dead or unused, red proven code that no run executed and nothing explains, yellow the never-reached assets, orange data never read but explained by a type row or a loader, grey-blue data that nothing explains yet, then padding and fill. Each map also stands in the README of its ROM folder, with its counts and the runs behind it (the checker redraws every map). What each byte is: [ROM layout](rom_layout.md).

### Pocket Camera (Japan) (Rev A)

Counts, runs and verdicts: [`roms/jp_rev_a/README.md`](../roms/jp_rev_a/README.md).

![What the runs reached in the Japanese ROM](../roms/jp_rev_a/jp_rom_reachability_map.png)

### Game Boy Camera (USA, Europe)

Counts, runs and verdicts: [`roms/us_eu/README.md`](../roms/us_eu/README.md).

![What the runs reached in the international ROM](../roms/us_eu/us_rom_reachability_map.png)

### Game Boy Camera Gold (USA)

Counts, runs and verdicts: [`roms/gold/README.md`](../roms/gold/README.md).

![What the runs reached in the Gold ROM](../roms/gold/gold_rom_reachability_map.png)

### Pocket Camera (Hello Kitty) (prototype)

Counts, runs and verdicts: [`roms/hello_kitty/README.md`](../roms/hello_kitty/README.md).

![What the runs reached in the Hello Kitty ROM](../roms/hello_kitty/kitty_rom_reachability_map.png)

### Pocket Camera Prototype (Japan) ("DEBAGAME")

Counts, runs and verdicts: [`roms/prototype_debagame/README.md`](../roms/prototype_debagame/README.md).

![What the runs reached in the prototype ROM](../roms/prototype_debagame/proto_rom_reachability_map.png)
