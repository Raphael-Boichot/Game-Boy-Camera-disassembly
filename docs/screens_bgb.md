# Screens reached in BGB

*The screen trees* (all ROMs): power-on at the left, each column one step further. One panel per mode (or part of one) with its BGB screenshots at 1x, each arrow labelled with its keys and drawn in the colour of the panel it leaves (panels whose arrows cross or run close get different colours; dashed orange: evidence I), a two-headed arrow when B leads back (measured in BGB, `tools/screen_cancel.py`), grey notes under a screenshot for the keys inside the panel and for B elsewhere. Drawn by `tools/make_screen_trees.py`; the checker redraws them.

### Pocket Camera (Japan) (Rev A)

**Screens reached in BGB** (the boot row holds the boot screen, the calibration check and the factory calibration)

![Screens (mode, state) reached in BGB](../roms/jp_rev_a/jp_screen_tree.png)

### Game Boy Camera (USA, Europe)

**Screens reached in BGB**

![Screens (mode, state) reached in BGB](../roms/us_eu/us_screen_tree.png)

### Game Boy Camera Gold (USA)

**Screens reached in BGB**: two captures, the Album B photos 06-08 (`roms/gold/screens/albumB_photos06_08_bgb.png`) and the Zelda stamps (`roms/gold/screens/stamps_zelda_bgb.png`); it has no screen tree of its own, as its menus are the international ones.

### Pocket Camera (Hello Kitty) (prototype)

**Screens reached in BGB** (the forced screens are marked as such)

![Screens (mode, state) reached in BGB](../roms/hello_kitty/kitty_screen_tree.png)

### Pocket Camera Prototype (Japan) ("DEBAGAME")

**Screens reached in BGB** (the BGB copy of the ROM, blank SRAM): the prototype has no (mode, state) pair, so each panel is one value of its screen variable `GAME_SEQ` (`$C0A0`) and `$00` is the screen as reached; `$01` marks two screens that need a condition (the prototype's Trivia, [Unused content and trivia](unused_and_trivia.md#pocket-camera-prototype-japan-debagame)). B is held for the AGING screen, which reads the keys once per cycle. Captured by `tools/proto_bgb_screens.py`.

![Screens (GAME_SEQ) reached in BGB](../roms/prototype_debagame/proto_screen_tree.png)
