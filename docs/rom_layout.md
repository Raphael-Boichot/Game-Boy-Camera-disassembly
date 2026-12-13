# ROM layout

What each byte of each ROM is: code by function, data by kind (grey-blue is what is not analysed yet: it gives way to the colours as the work on a ROM lands). One legend for every ROM. What the runs reached is on its own page, [ROM coverage](rom_coverage.md); the unused content and the trivia on [Unused content and trivia](unused_and_trivia.md); the screens on [Screens reached in BGB](screens_bgb.md).

*The outline of every layout map* (owner, 2026-11-12): only the unused bytes, in three categories, the same for every ROM: **unused code** (black: routines the build never runs, copies of routines left in the ROM, and for the Japanese ROM its proven-dead code), **unused assets documented by TCRF** (orange) and **unused assets not documented by TCRF** (cyan), from `roms/<folder>/assets/unused_<tag>.csv` (`tools/unused_table.py`); an asset and its tile map share a category. Nothing else is outlined (the differences from the Japanese ROM and what no run reached stay in the csv files and the reachability maps). TCRF is credited only for what its pages show; the repository keeps no TCRF content, only links ([`tcrf_check/TCRF_SOURCES.md`](../tcrf_check/TCRF_SOURCES.md)).

The layout maps of the Gold, Hello Kitty and prototype ROMs are drawn by `python3 tools/status_maps.py --gold GOLD.gb --kitty KITTY.gb --proto PROTO.gb`, which reads whatever names, types and trace each folder holds, and every reachability map but the Japanese one by `python3 tools/reach_map.py --tag TAG ROM`: rerun them after any work on these ROMs.

### Pocket Camera (Japan) (Rev A)

The reference build ([`roms/jp_rev_a/`](../roms/jp_rev_a/README.md)).

![What each byte of the Japanese ROM is: code by function, data by kind](../roms/jp_rev_a/jp_rom_layout_map.png)

### Game Boy Camera (USA, Europe)

Ported from the Japanese tables (docs §1.5: L2 static and observed 97.1 %; L3 C 5,281 / I 130, I = unused, by evidence; L5 `make TREE=us_eu check`; L6: the character set and keyboard tables as text) ([`roms/us_eu/`](../roms/us_eu/README.md)).

![What each byte of the international ROM is](../roms/us_eu/us_rom_layout_map.png)

### Game Boy Camera Gold (USA)

Ported from the Japanese symbol file with the international tools (L3 C 5,280 / I 130; L5: an editable source tree `roms/gold/src/` built by `make TREE=gold check`, byte-exact; L6: its character set and keyboard tables as text, shared with the international ROM). Besides its new assets (Zelda stamps instead of Pokémon, the three Zelda pictures of album B), one routine changed: `Photo_RenumberVector` (02:4466) repairs a damaged photo order table instead of counting bad entries as photos ([`roms/gold/`](../roms/gold/README.md)).

![What each byte of the Gold ROM is](../roms/gold/gold_rom_layout_map.png)

### Pocket Camera (Hello Kitty) (prototype)

L0-L2 (own trace, 0 unresolved, observed in the core and BGB; symbol file, round trip byte-exact), L3 (2026-11-12: every routine entry and every data block named, <!--f:kitty.names-->2,153 names of which <!--f:kitty.names.I-->90 are not C: <!--f:kitty.leftovers-->83 leftovers `Leftover_BB_AAAA` by the owner rule, <!--f:kitty.doubts-->0 in the doubts list; the data blocks by kind and consumer, as the Japanese ones), L4 (2026-11-15: <!--f:kitty.ram-->478 names of RAM variables, the SRAM map checked on the game's own saves, the constants), L5 (`roms/hello_kitty/src/`, `make TREE=hello_kitty check` byte-exact), L6: the character set, 2026-11-22 ([`roms/hello_kitty/`](../roms/hello_kitty/README.md)).

![What each byte of the Hello Kitty ROM is](../roms/hello_kitty/kitty_rom_layout_map.png)

### Pocket Camera Prototype (Japan) ("DEBAGAME")

A hardware tester, デバガメテスター ("Debagame Tester") SECOND IMPACT Ver10.24: L0-L3 (every routine named; the 1,346 leftovers are `Leftover_BB_AAAA`, with the block they copy (whole, a part or a variant), `_AsmSource` / `_SrcListing` or `_PcRam` as suffix when known), L4-L5 (2026-11-12: RAM names, mostly the developers' from the older builds' symbol tables, the `SEQ_*` constants, and an editable source tree `roms/prototype_debagame/src/` built by `make TREE=prototype_debagame check`, byte-exact without rgbfix), L6: the character set and the screen texts, 2026-11-22 ([`roms/prototype_debagame/`](../roms/prototype_debagame/README.md)). Its running code is bank `$00` alone, traced with 0 unresolved sites and 97 % of it run in the core, the tester's BGB runs credited and every never-run byte given a verdict (L2, 2026-11-13: 6 bytes left red), and its 13 screens reached in BGB (SRAM, bank, protect and sensor tests).

![What each byte of the early prototype ROM is](../roms/prototype_debagame/proto_rom_layout_map.png)
