# ROM layout

What each byte of each ROM is: code by function, data by kind (grey-blue is what is not analysed yet: it gives way to the colours as the work on a ROM lands). One legend for every ROM. What the runs reached is on its own page, [ROM coverage](rom_coverage.md); the unused content and the trivia on [Unused content and trivia](unused_and_trivia.md); the screens on [Screens reached in BGB](screens_bgb.md).

*The outline of every layout map* (owner): only the unused bytes, in three categories, the same for every ROM: **unused code** (black: routines the build never runs, copies of routines left in the ROM, and for the Japanese ROM its proven-dead code), **unused assets documented by TCRF** (orange) and **unused assets not documented by TCRF** (cyan), from `roms/<folder>/assets/unused_<tag>.csv` (`tools/unused_table.py`); an asset and its tile map share a category. Nothing else is outlined (the differences from the Japanese ROM and what no run reached stay in the csv files and the reachability maps). TCRF is credited only for what its pages show; the repository keeps no TCRF content, only links ([`tcrf_check/TCRF_SOURCES.md`](../tcrf_check/TCRF_SOURCES.md)).

All the maps are drawn by `tools/regen.py --maps` from the symbol and type tables that the source trees are built from, so a map and its source tree always agree.

### Pocket Camera (Japan) (Rev A)

The reference build ([`roms/jp_rev_a/`](../roms/jp_rev_a/README.md)).

![What each byte of the Japanese ROM is: code by function, data by kind](../roms/jp_rev_a/jp_rom_layout_map.png)

### Game Boy Camera (USA, Europe)

The same program as the Japanese ROM with its own assets ([`roms/us_eu/`](../roms/us_eu/README.md)).

![What each byte of the international ROM is](../roms/us_eu/us_rom_layout_map.png)

### Game Boy Camera Gold (USA)

The international ROM with new assets and one changed routine ([`roms/gold/`](../roms/gold/README.md)).

![What each byte of the Gold ROM is](../roms/gold/gold_rom_layout_map.png)

### Pocket Camera (Hello Kitty) (prototype)

A late prototype with its own program ([`roms/hello_kitty/`](../roms/hello_kitty/README.md)).

![What each byte of the Hello Kitty ROM is](../roms/hello_kitty/kitty_rom_layout_map.png)

### Pocket Camera Prototype (Japan) ("DEBAGAME")

A hardware tester, デバガメテスター ("Debagame Tester") SECOND IMPACT Ver10.24, from an early build ([`roms/prototype_debagame/`](../roms/prototype_debagame/README.md)).

![What each byte of the early prototype ROM is](../roms/prototype_debagame/proto_rom_layout_map.png)
