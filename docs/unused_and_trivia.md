# Unused content and trivia

For each ROM: **Unused assets** (the sheet of what the build never shows), **Highlights** (the most interesting of them) and **Trivia** (hidden screens, button combinations and codes, each checked in the code or in BGB; empty when there is nothing). How the unused bytes are outlined on the layout maps: [ROM layout](rom_layout.md).

### Pocket Camera (Japan) (Rev A)

**Unused assets** (`tools/retail_unused_sheet.py`): the assets that no emulator replay put on screen in a run without state pokes (TCRF graphics, the unused screens drawn from their maps, blocks never shown or shown only in forced runs; docs §16.24). The scraps, the sounds never requested and the evidence of each block are in [`really_unused.md`](../roms/jp_rev_a/experiments/unidentified/really_unused.md) and its evidence sheet [`really_unused.png`](../tcrf_check/assets/unidentified/really_unused.png).

![The unused assets of the Japanese ROM](../roms/jp_rev_a/assets/unused_sheet_jp.png)

**Highlights**

*The two unused full screens*, beside the screen the game really shows (framed in red: unused):

* the image exchange's stand-by screen as the game draws it (map `24:5180` with the tiles `15:6C00` / `15:7400`, the background layer; the game shows it inverted);
* its unused alternate version (map `23:5CC0` with the tiles `14:4000`);
* the one-page main menu with the "DEBA GAME" logo (map `25:7820` with the tiles `17:5500`), its boxes translated below it, with the names of the same items in the shipped Japanese and international menus.

The text of the two stand-by screens is translated below them. No code loads either unused screen, in either ROM (docs §14.4, §16.24, §16.25; `tools/jp/unused_screens_pair.py`).

![The image-exchange stand-by screen the game shows, its unused alternate version, and the unused "DEBA GAME" one-page main menu, side by side](../roms/jp_rev_a/experiments/unidentified/unused_screens_pair.png)

*The unused ball head animation*: left, the head turn the main menu plays (frames F4 to F0 and back, on the front body); right, the twin set of frames F9 to F5 and back that no code plays (`MainMenu_SlideA_Tbl2` / `Tbl3` have no caller; same heads, another collar, on the back body it fits). A red line marks the unused tiles: the head frames F5 to F8, which nothing reads (F9 is the resting head of the menu's lower page, and the back body is used). Drawn from the ROM tiles at 4x on the game's timing (docs §16.24).

![The camera ball head turn of the main menu: the animation the game plays beside the unused twin set](../roms/jp_rev_a/experiments/unidentified/main_menu_head_turn_used_vs_unused.gif)

*The hand flipping a newspaper* (documented by [TCRF](https://tcrf.net/Game_Boy_Camera#Unused_Graphic_Bank_11), `11:5800-693F`): nine 40 x 40 sprite frames, arranged by the sprite list `0xBA`, that no code draws. Animated from the ROM tiles at 4x in slot order (0 to 8 and back); the order and the speed are chosen here, since no code plays them (docs §16.24).

![The unused hand flipping a newspaper, its nine frames animated from the ROM tiles](../roms/jp_rev_a/experiments/unidentified/11_5800_hand_newspaper.gif)

*An unused result message* (all three retail ROMs, not on TCRF): the result screen has 15 text strips; no code ever asks for strip `0x07`, 「まだおしえたらん」 ("I won't tell you yet") in the Japanese ROM, which the international build replaced by a blank strip (docs §16.32, with the other 14 texts and the printer conditions behind *Print error #01-#04*; framed in red: the unused strip; `tools/jp/result_messages_sheet.py`):

![The 15 result messages, international and Japanese](../roms/jp_rev_a/experiments/unused/result_messages_jp_vs_intl.png)

**Trivia**

*The two hidden boot screens* (hold the buttons while switching the camera on): the **factory calibration** (every button, or a blank calibration record: STORE / PLEASE WAIT, then STORE / END; it measures the sensor and stores the calibration vector) and the **fast calibration sanity check** (every button except B: it measures again, writes nothing, and shows OK or NG for the two highest-gain references). The calibration screens are BGB screenshots from a blank save; the check screens come from the project's core with its sensor model, lens covered, with the real values of a factory-fresh save (tolerance bytes `1B 13`, GAIN8 / GAINA `78` / `6A`): OK as it left the factory, NG once recalibrated in strong light (docs §8).

![The factory calibration and the fast calibration sanity check, with the button combinations that open them](../roms/jp_rev_a/experiments/secret/secret_calibration_screens.png)

*Inputs and codes* (each checked in the code, in the project's core and in BGB; docs §15, §16.18; the lines of the [GameFAQs cheats page](https://gamefaqs.gamespot.com/gameboy/564359-game-boy-camera/cheats) and of [TCRF](https://tcrf.net/Game_Boy_Camera) are credited where they come from):

**About the Game Genie codes of this page:** a Game Boy Camera cannot physically be plugged into a Game Genie, so these codes can only be tested in an emulator (BGB, or the project's core with the byte patched); none was tried on hardware. Each code is therefore also given as a **hex-editor patch** (file offset in the `.gb` dump, old byte -> new byte), for a flashable camera cartridge: open a copy of the dump, check the old byte at the offset, write the new one, flash the copy. No checksum needs fixing: none of these bytes is in the header (`0x0134-0x014C`, the only part the Game Boy checks), and nothing checks the global checksum. A hex patch changes only the intended byte, where an emulator's Game Genie changes every bank that holds the old value at that address while it is mapped (in the Japanese dump the first title-music code also matches banks `0x11` and `0x1F`, the second bank `0x11`, and the hot-spot code banks `0x10` and `0x2E`); the offsets and old values are checked against the dumps by `tools/gg_hex_patches.py`.

| What | How | Source, check |
|---|---|---|
| Erase all saved data | hold Start + Select at power-on: a prompt, A erases, B boots normally (boot code `09:5FAC-5FDA`) | GameFAQs; core and BGB, C |
| Erase all photos at once | in the erase picker, hold Select + Start + Up, A confirms, B cancels | GameFAQs; core, C |
| Title screen: Mario dances faster / slower | hold Up / Down on the title screen | GameFAQs; BGB, C |
| VIEW menu: the face-in-face animation faster / slower | hold Up / Down | GameFAQs; core and BGB, C |
| D.J.: the hidden song "London Bridge" | SE 9 on the performance screen, then A pressed repeatedly | GameFAQs; code, C |
| Stamps go the other way | hold A with a stamp selected (3 s by the code, not 2) | GameFAQs; BGB on the Japanese and international ROMs, C |
| Print the music | on the SOUND I page hold Start, then A | GameFAQs; BGB with the printer, C |
| RUN! RUN! RUN!: raise the flag | after winning, tap A as fast as possible | GameFAQs; BGB, C |
| RUN! RUN! RUN! itself | 2,000 points or more in Space Fever II | GameFAQs; core, C |
| The title music in full | Game Genie `453-B48-E6E` + `454-388-E6E`; hex editor: `0x233B4` and `0x23438`, `0x01` -> `0x45` each | TCRF; the patched byte is the song request at `08:73B4` / `08:7438`, C |
| The eight extra hot-spot effects | Game Genie `0FD-199-F76`; hex editor: `0x0ED19`, `0x07` -> `0x0F` | TCRF; raises `ld d,$07` at `03:6D18` to `0x0F`, C |
| Receive by browsing the partner's album | choose RECEIVE and press A first: the other camera becomes the sender, its player confirms each photo with A (B refuses); in BGB a Game Genie code or a hex patch on both Game Boys (below, per ROM) | this project; a capture of real Game Boys, C; BGB, C |

*Receiving by browsing the partner's album: in time on real Game Boys, too late in BGB, and a Game Genie code that removes the deadline for emulators* (Japanese, international and Gold ROMs).

* **How it works.** The player who chooses RECEIVE and presses A first leads the exchange. The other camera becomes the sender, whatever its player had chosen. The receiver browses its album page by page and picks a photo, and the sender's player confirms it with A or refuses it with B (docs §14.3).
* **The deadline.** When the receiver asks for a page of 8 thumbnails, the game waits for it at most 180 frames, 3 seconds (`LinkPick_RequestRemotePage`, `07:5169`, international `07:5126`; the counter is `Link_TimeoutTick`). A page is 2,055 byte exchanges of about 1.4 ms each: 8 bits at the fixed serial clock of 8,192 Hz, a 275 µs timer pause that the code inserts between bytes, and the interrupt handlers of both units. So the margin is small.
* **On real Game Boys the page arrives in time** (a logic-analyser capture of two cameras, `link_protocol/real_datalogs/`, docs §14.10). Six pages arrived 174.2 to 177.8 frames after their request, 2.2 to 5.8 frames before the deadline. Four photos were received this way; two other requests were refused by the sender with B.
* **In the project's core**, two units joined cycle by cycle, the page arrives at 178 frames (docs §13.9).
* **In BGB**, two linked units, the first page arrives after 201 frames, and the next one, asked for with the receiver's D-pad, after 207. Both are too late, so the receiver always lands on the link error screen (message `0x0C`). The core lands there too when its two units are run in coarser turns of 96 cycles.
* Exchanges started by the sender do not browse and are not affected.
* **The Game Genie code below removes the deadline**, for emulators (`dec [hl]` -> `nop`; the only bank whose byte matches is bank 7). With it on both Game Boys, browsing works in BGB as well: the receiver browses the partner's album page by page with the D-pad and picks a photo, the partner confirms with A, and the photo is transferred (BGB, docs §1.5).
* **Side effect:** every link time-out is gone, so a cable pulled during a transfer leaves both units waiting instead of showing the error screen.

| ROM | Game Genie | patch | hex editor (file offset) |
|---|---|---|---|
| Game Boy Camera (USA, Europe), Game Boy Camera Gold | `00A-8BB-3AE` | `07:4A8B` `0x35` -> `0x00` | `0x1CA8B`: `0x35` -> `0x00` |
| Pocket Camera (Japan) | `00A-CEB-3AE` | `07:4ACE` `0x35` -> `0x00` | `0x1CACE`: `0x35` -> `0x00` |
The codes are derived from the byte changes that were tested in BGB, not tried on a Game Genie: digits 1-2 = new value, 3-6 = address, 7 and 9 = the expected old value `0x35` (the 8th digit is not part of either). The Hello Kitty and prototype ROMs have no such routine.

### Game Boy Camera (USA, Europe)

**Unused assets** (from about 55 minutes of the international coverage run; table [`never_reached_us.csv`](../roms/us_eu/assets/never_reached_us.csv)).

* Of the 131 never-reached assets of the Japanese ROM (27,156 bytes), 94 are in this ROM byte for byte: 90 at the same address and 4 that moved (the "DEBA GAME" menu map, the unused photo screen and picture, the oval mask of bank 0x27). 19 have their own version here, with other bytes under the same name. 16 are too small to tell: a match elsewhere may be a coincidence. 2 are not in this ROM.
* The leftovers survive here: the unused exchange stand-by screen, the "DEBA GAME" menu, the hand-and-newspaper frames, the ball-head frames F5-F8, the other TCRF graphics.
* No byte of 79 of these 94 blocks was read by key presses in the international core. The 15 others were read, in whole or in part, and not shown: a tile block read whole by a larger copy (`1C:5920`, 512 bytes; `18:5F90`, `18:5A50`, `13:5CA0`), or a few bytes such as the Space Fever II HUD.
* **The sheet below** draws them from the international ROM's own bytes (each block checked against its Japanese source; the Gold ROM has the same bytes), with two Japanese blocks of the name font that the international keyboard cannot type. The unused exchange stand-by screen and the "DEBA GAME" menu are left out (they are in the Japanese section).
* **International display replays** (`tools/intl_display_check.py`, [`display_check_us.csv`](../roms/us_eu/assets/display_check_us.csv); I: not observed is not cannot occur). The unlock-fuzz corpus of the Japanese ROM (2,864 key-action nodes), replayed in the display-tracking core on this ROM, reaches 181 mode / state signatures.
  * Of the 93 blocks compared (the mask of bank 0x27 was not), only 47 bytes in 8 small spans are on screen in 15 frames or more: the same spans as on the Japanese ROM with the same corpus (the Space Fever II HUD bytes, `1B:6EA0`, two bytes of `24:6080`).
  * No frame shows the exchange stand-by screen, the "DEBA GAME" menu, the frames or any other leftover (`tools/retail_unused_sheet.py --tag us`).

![The unused assets of the international ROM](../roms/us_eu/assets/unused_sheet_us.png)

**Highlights**

*Hidden in the USER planet map* ([TCRF, Regional Differences](https://tcrf.net/Game_Boy_Camera/Regional_Differences), "Space"): the top three rows are drawn black, but the tiles of the Japanese sky are still loaded; put back from BGB's VRAM (docs/20):

![The international USER planet map and its hidden sky](../tcrf_check/assets/hidden/planet_hidden_sky.png)

*An unused wild frame* (international and Gold ROMs, not on TCRF): the wild-frame table keeps 8 pages but the picker offers 7; the 8th is the Super Mario World frame without its TM mark (docs/20):

![The Super Mario World wild frame and its unused copy without TM](../tcrf_check/assets/hidden/wild_frame_smw_unused.png)

Game Genie `083-32A-FA6` puts it back in the picker, as page 08 (international and Gold ROMs): it raises the page count of `WildFramePicker_ReadKeys` from 7 to 8 (`ld c,$07` at `08:5331`, the byte `08:5332` `0x07` -> `0x08`; no other bank holds `0x07` at `0x5332`; with a hex editor: file offset `0x21332`, `0x07` -> `0x08`). In the project's core, keys only, the picker then goes 0-6, 7, 0 and reads the 4,480 bytes of page 7 (`tools/jp/wild_frame8_gg.py`, C in the core; the picture below is BGB's, with the patched byte; not tried on a Game Genie):

![Wild frame No. 08 with the Game Genie code](../tcrf_check/assets/hidden/wild_frame8_gg.png)

**Trivia**

| What | How | Source, check |
|---|---|---|
| The real credits (with the two Sheriff scenes) | a RUN! RUN! RUN! record of 22:00 or lower, then USER > CREDITS | GameFAQs; BGB with the unlocking saves, C (docs §1.5) |
| The 14 album B unlock conditions (B17-B30) | the counters of the GameFAQs list, at the page's thresholds; B19 needs 15 transferred pictures, not 5 | GameFAQs; the unlock routine `02:4D01` called at and below each threshold, C (docs §16.18) |

### Game Boy Camera Gold (USA)

**Unused assets** (from three one-hour coverage runs of the Gold ROM in the project's core: a fresh start, the unlocking saves and a third seed; `tools/never_reached_port.py`, `tools/never_reached_gold.py`).

* Of the 131 never-reached assets of the Japanese ROM, 94 are in the Gold ROM (90 at the same address, 4 moved), and no organic Gold run read any byte of 79 of them. They are the same leftovers as in the international ROM, with the same bytes ([`never_reached_gold.csv`](../roms/gold/assets/never_reached_gold.csv); sheet below, `tools/retail_unused_sheet.py --tag gold`).
* The 15 others were read and not shown, as in the international ROM: for example the TCRF album hand gestures `13:5CA0`, which a larger tile copy of the album screen loads.
* **The Gold edition's own content** is 18 blocks whose bytes differ from the international ROM: the Zelda stamps of banks 0x2B / 0x2C, the three Zelda pictures of album B with their thumbnails, the album B slot and gate tables, two icon sources.
  * It is a plain asset substitution: the same code loads it from the same places as the international stamps and album B pictures, so any player sees it.
  * The automatic runs read the stamps, the tables, the icons and picture 8 with the keys alone. They read pictures 6 and 7 and the three footers only with forced states ([`gold_own_never_read.csv`](../roms/gold/assets/gold_own_never_read.csv)).
  * This is a limit of the runs, not unused content. Targeted runs by key presses only (`tools/gold_own_assets_run.py`, [`gold_own_organic.csv`](../roms/gold/assets/gold_own_organic.csv); C, core and BGB) open album B pictures 6, 7 and 8: every byte of the three pictures and thumbnails is read, and 1,504 to 1,875 bytes of each picture are on screen.
  * They also place every stamp of the two Zelda categories (6 + 6, the palette's own limit). The bytes left unread in the four stamp blocks are all `0x00`, so every byte that holds a Zelda stamp is read.
  * The slot table is read whole, and the gate table 28 of its 32 bytes.
  * BGB shows the same screens ([`albumB_photos06_08_bgb.png`](../roms/gold/screens/albumB_photos06_08_bgb.png), [`stamps_zelda_bgb.png`](../roms/gold/screens/stamps_zelda_bgb.png)).
* Not read: `Unused_Photo_SaveReceived_Far_Stray46FD` (3 bytes), as its name says.

![The unused assets of the Gold ROM](../roms/gold/assets/unused_sheet_gold.png)

**Highlights** and **Trivia**: those of the international section (the unused wild frame and its code, the album-browsing code); the Gold edition has no unused content of its own.

### Pocket Camera (Hello Kitty) (prototype)

**Unused assets** (core and BGB runs; [`assets/never_reached_kitty.csv`](../roms/hello_kitty/assets/never_reached_kitty.csv), counts in [`roms/hello_kitty/`](../roms/hello_kitty/README.md)):

![The never-reached assets of the Hello Kitty ROM](../roms/hello_kitty/assets/never_reached_kitty.png)

**Highlights** (`tools/kitty_unused_highlights.py`): the two pictures of bank `0x11` are the records of the table `00:249D` that `Photo_LoadEmptyPicture` (`00:24A6`) loads. Record 1, the "no photo" picture (しゃしんがない), is what the stamp window, the album, the slide show and `Mode09_State01` show for a photo slot without a photo (when `Photo_FindSlotA` returns carry); no recorded run took that branch. Record 0, Hello Kitty in a frame with the logo, is never requested: all six calls pass A = 1. Modes `0x17` (the print error screen) and `0x18` (the Pompompurin picture, documented by [TCRF](https://tcrf.net/Hello_Kitty_Pocket_Camera)) are reached in BGB only with the mode byte forced; no code outside mode `0x18` sets mode `0x18`.

![The two bank 0x11 pictures and the screens of modes 0x17 and 0x18](../roms/hello_kitty/assets/highlights_kitty.png)

**Trivia**

| What | How | Source, check |
|---|---|---|
| The Pompompurin picture | Game Genie `183-63B-E6E`; hex editor: `0x14363`, `0x01` -> `0x18` | TCRF (not tested here); BGB shows the screen with the mode byte forced to `0x18`, I |
| Print intensity | album print, on the print frame: hold START, then Up / Down move the squirrel between うすい (light) and こい (dark) | real camera; BGB, C |
| The ? lens slide show | camera live view, Down, Down (おもしろレンズ Ⓐ), A on the "?" lens, then wait: Hello Kitty pictures one after another in the camera frame | real camera; BGB, C |
| Four print error pictures | print with no printer connected: error #02 with one of four pictures drawn at random (`Rng_Next & 3`, table `06:4464`), the message sliding under it | real camera; BGB (12 runs), C |
| Erase or copy a photo with no question | album, on a photo page: hold START and press A with the hand on the trash can (the fifth icon) to throw the photo away at once, or on the two Kittys (the sixth icon) to copy it at once; A alone asks first (これをポイッしますか？, then an animation) | `Mode03_State02` (`05:71DC`-`7262`); BGB, two photos kept then Start + A: 2 photos -> 1 (trash can), 2 -> 3 (Kittys), C |

*Four tunes that the game never plays* (`tools/kitty_songs.py`; decoding from the bytes and playback in BGB, C). They are complete and they loop, but the song table has no entry for them and no code points to them. None of them is a song of the Japanese Pocket Camera.

The four recordings are in the folder [`roms/hello_kitty/assets/unlisted_songs/`](../roms/hello_kitty/assets/unlisted_songs/) (MP3, recorded in BGB, each tune played twice).

To hear one in the game, make the main menu play it: change its entry in the song table (`0F:5733`), open the main menu and wait. The hex patch was tested in BGB, one tune at a time. The Game Genie codes are derived from the same two bytes and were not tried on a Game Genie; both codes of a row are needed.

| Tune | Tracks | Length of one loop | Hex editor: `0x3D733` and `0x3D734`, `0x46 0x59` -> | Game Genie |
|---|---|---|---|---|
| [`0F:6CC2`](../roms/hello_kitty/assets/unlisted_songs/unlisted_song_0F_6CC2.mp3) | 3 | 10.7 s | `0xC2 0x6C` | `C27-33A-F73` + `6C7-34A-80F` |
| [`0F:7BB1`](../roms/hello_kitty/assets/unlisted_songs/unlisted_song_0F_7BB1.mp3) | 2 | 6.4 s | `0xB1 0x7B` | `B17-33A-F73` + `7B7-34A-80F` |
| [`0F:7C21`](../roms/hello_kitty/assets/unlisted_songs/unlisted_song_0F_7C21.mp3) | 2 | 16.1 s | `0x21 0x7C` | `217-33A-F73` + `7C7-34A-80F` |
| [`0F:7D01`](../roms/hello_kitty/assets/unlisted_songs/unlisted_song_0F_7D01.mp3) | 2 | 9.6 s | `0x01 0x7D` | `017-33A-F73` + `7D7-34A-80F` |

*A patch for the dither tables* (code, core and BGB, C; not tried on hardware). The camera screens of this ROM take the "Low Light" dither table at every light (on every recorded camera), because the gain code that selects the table is lost in a far call ([§19.9](19_sensor_guide.md)). The two tables themselves are intact and equal to the Japanese ones. The patch gives the gain code back, and the ROM then chooses its table as the Japanese ROM does.

Apply the IPS file [`hello_kitty_dither_fix.ips`](../roms/hello_kitty/patches/hello_kitty_dither_fix.ips) to a copy of the dump (md5 `0a323bddc4f0159cea76cf44ed0c1a3c`), or write the same bytes with a hex editor:

| File offset | Old bytes | New bytes | What it does |
|---|---|---|---|
| `0x109F3` | `0xF8 0x4C` | `0xF0 0x7F` | the call of `Cam_BuildDitherMatrix_Far` (`04:49F2`) goes to `04:7FF0` |
| `0x13FF0` | `0x00 0x00 0x00 0x00` | `0x47 0xC3 0xF8 0x4C` | in the free end of the bank: copy the gain code from A to B, then jump to `Cam_BuildDitherMatrix` |
| `0x0014E` | `0x00 0x29` | `0x02 0xA2` | the global checksum (optional: the console does not check it) |

The patched ROM has the md5 `7674ddb4f2bd0aefbe9184fc34e66636`. Photos already saved do not change.

![The same scene at five lights: Japanese ROM, Hello Kitty, Hello Kitty with the patch](../roms/hello_kitty/patches/dither_fix_comparison.png)

*Figure (C for the tables chosen, core; I for the look of the pictures, the sensor model).* One drawn scene at five lights, each ROM with its own auto-exposure. The patched ROM takes the table of the Japanese ROM at each light, and at most 1 % of the pixels differ from its picture; without the patch it is up to 30 %. In BGB the camera screen runs as before, and the table follows the gain code.

### Pocket Camera Prototype (Japan) ("DEBAGAME")

**Unused assets** (`tools/proto_unused_sheet.py`; every unused block in [`assets/unused_proto.csv`](../roms/prototype_debagame/assets/unused_proto.csv); every text in clear, source, listings and PC memory strings, in [`assets/text_sections_proto.csv`](../roms/prototype_debagame/assets/text_sections_proto.csv)): the graphics documented by [TCRF](https://tcrf.net/Proto:Game_Boy_Camera) (fourteen pictures, the NEO logo, the editor UI, the arrow cursor), located byte-exact and named `Unused_TCRF_*`, and what this project found besides them.

![The unused assets of the prototype](../roms/prototype_debagame/assets/unused_sheet_proto.png)

**Highlights**

*The older builds' title screens* (`tools/proto_build_history.py`; C for the bytes, I for the order): the spare banks keep the title map of three older builds next to their code. From left to right: this build, SECOND IMPACT Ver10.24 (bank `0x01`); SECOND IMPACT Ver2.00 (bank `0x2D`, beside the code of symbol table `0x2A`); a different title, デバガメテスター NEO Ver1.00, with a new logo (bank `0x38`, beside the code of symbol table `0x35`); SECOND IMPACT Ver2.00 again (bank `0x21`, beside the code of bank `0x20`; its logo tiles come out shifted, the tile set being found by one glyph only). Each is drawn with the tile set of its own bank. They give two lines of the tester from Ver2.00: SECOND IMPACT, ending in this build, and NEO ([`roms/prototype_debagame/`](../roms/prototype_debagame/README.md), "The older builds").

![The title screens of the prototype and of three older builds left in its spare banks](../roms/prototype_debagame/screens/old_titles_proto.png)

*An edited photo 8 in bank `0x1D`*: tile rows 2-3 of the hair, 75 % of the bytes equal, marks drawn over the rest (left; the original at the right).

![Photo 8 with the bank 0x1D rows, and the original](../roms/prototype_debagame/assets/reconstructed/FacePhoto8_variant_1D.png)

*An edited photo 10 in bank `0x1C`*: tile rows 6-7 (the eye and the glasses), set 3 tiles to the left, every tile retouched (82 % of the pixels equal), a hand-drawn mark at the end (left; the original at the right).

![Photo 10 with the bank 0x1C rows, and the original](../roms/prototype_debagame/assets/reconstructed/FacePhoto10_variant_1C.png)

*The four face drawings are the retail View menu animation* (`tools/proto_face_frames.py`; C, bytes and BGB).

* The pictures `Unused_TCRF_FaceDrawing1-4_FACE5-8_Gfx` (bank `0x06`) are frames 4 to 7 of the eight-frame animation of the retail VIEW menu (JP みる / どみーる, international and Gold ALBUM / SHOW). The face opens its mouth wide, the mouth becomes a black hole with a small face inside, and that face grows back into the first. Up / Down change its speed (Trivia of the Japanese section).
* The retail ROMs keep them in pieces. The menu's tile set `13:4000-57FF` holds the tiles of all eight frames, each kept once and shared between frames, and one tile map per frame (`19:7E60`, `27:66F0`, `27:6270`, `27:60F0` in the Japanese ROM) puts them back in place. The Japanese, international and Gold ROMs show the same eight pictures.
* They are retouched versions, not the same bytes:
  * FACE5 to FACE7 sit on the same tile grid as the retail frames, 2 tiles right and 1 down, with 1.5 %, 2.6 % and 7.0 % of their drawn pixels changed (40 of 55, 27 of 52 and 19 of 42 drawn tiles byte-equal). FACE5 and FACE6 differ mostly in the small face, FACE7 in the outline of its black ring.
  * FACE8 is a variant: its face sits 5 pixels left and 1 up of where the retail frame 7 has it, off the tile grid, with the nose, the outline of the cheeks and the mouth retouched (3.6 % of the pixels; no tile equal).
* Rows of the figure: the prototype drawing, the retail frame in BGB, the changed pixels.

![The prototype's four face drawings, the retail View menu frames 4-7, and the pixels that changed](../roms/prototype_debagame/assets/face_frames_vs_retail.png)

*The editor UI is a screen*: the picture TCRF shows is the unused tile map `BG_F_SCR` (`03:7481`) drawn with the editor tiles (`02:7581`, ids `0x80-0xFF`); and the settings font of bank `0x3A` is an older one, with 反転 where bank `0x03` has パレット (both in the sheet above).

<!-- pcram_strings:begin -->
*The development PC in the spare banks* (`tools/proto_pcram_strings.py`; C for the bytes, I for "PC memory"): every ASCII string of the PC-memory leftovers (`Leftover_*_PcRam`, 61 labels), 64 distinct strings: 5 file names or paths, 18 environment variables, 30 symbol names, 11 other (the addresses are in [`assets/pcram_strings_proto.csv`](../roms/prototype_debagame/assets/pcram_strings_proto.csv)). A Japanese Windows 95 PC (`WINDOWS VMM 4.0`, `msime95.ini`, `NWLANGUAGE=NIHONGO`, `TZ=JST-9`) whose PATH names `C:\DEBAGAME\TOOL` and `C:\DEBAGAME\ISD`, Borland C++ (`D:\BC5\BIN`, C++Builder) and OrCAD. Symbol name: a name of the symbol tables of the older builds (`disasm/leftover_symtab_proto.csv`); the strings are only listed, no source says what each program is.

| Category | Strings (separated by ·) |
|---|---|
| file name or path (5) | `msime95.ini` · `95.ini` · `C:\WINDOWS\SYSTEM\KERNEL32.DLL` · `C:\Program Files\TAC95\TAC32.EXE` · `PIFMGR.DLL` |
| environment variable (18) | `winbootdir=C:\WINDOWS` · `COMSPEC=C:\WINDOWS\COMMAND.COM` · `PROMPT=$p$g` · `PATH=C:\Program Files\TAC95;C:\Program Files\Common Files\COM Corporation;D:\BC5\BIN;C:\META;C:\WINDOWS;C:\WINDOWS\COMMAND;C:\DOS;C:\NWCLIENT;C:\BAT;C:\BIN;C:\ORCADEXE;C:\P1W;C:\DEBAGAME\TOOL;C:\DEBAGAME\ISD;;C:\PROGRA~1\BORLAND\CBUILDER\BIN;C:\PROGRA~1\BORLAND\CBUILDER\BIN` · `TEMP=C:\TEMP` · `TMP=C:\TEMP` · `TZ=JST-9` · `NWLANGUAGE=NIHONGO` · `ORCADEXE=C:\ORCADEXE\` · `ORCADESP=C:\ORCADESP\` · `ORCADPROJ=C:\ORCAD\` · `ORCADUSER=C:\ORCADESP\` · `ISDP=340` · `META=c:\meta` · `METAUSER=c:\` · `CMDLINE=WIN` · `windir=C:\WINDOWS` · `ir=C:\WINDOWS` |
| symbol name (30) | `LOOP_COUNT` · `LOOP_COUNT2` · `MABIKI2` · `MABIKI_BYTE` · `MABIKI_BYTE2` · `MABIKI_MODE` · `MABIKI_MODE2` · `MAIN_AFURE` · `MAIN_MENU` · `MAIN_SUB` · `MAKE_BANK` · `MAKE_CONFIG` · `MAKE_EMI` · `MAKE_MENU` · `MAKE_MOVIE` · `MEN_CHG_F` · `MEN_CHG_M` · `MEN_FADE` · `MEN_FADE_C` · `MEN_FADE_CLR` · `MEN_FADE_DEC` · `MEN_FADE_END` · `MEN_FADE_F` · `MEN_FADE_SET` · `MEN_FADE_T` · `MIRROR_CHR` · `MIRROR_LINE` · `MIRROR_MODE` · `CLRCHR_SET` · `CNF_CUR` |
| other (11) | `7E,VK_F15,vf` · `MS-IME` · `MSIMEGUID` · `DEFROMA` · `MSIMECOLOR` · `MSIMEKEY` · `MAKE_EDIT_DITH` · `E_GALLERY` · `WINDOWS VMM 4.0` · `Terminal` · `DOSIME` |
<!-- pcram_strings:end -->

**Trivia**

| What | How | Source, check |
|---|---|---|
| SRAM AGING runs | first PROTECT TEST > OFF: otherwise the SRAM is write-protected and AGING stops at the first byte (ERROR 00:A000 55->00) | BGB, C |
| COM counts | two Testers linked: A on either makes the number count 00-FF in a loop on both screens | [TCRF](https://tcrf.net/Proto:Game_Boy_Camera); BGB with two instances, C |
| Restart | A + B + Select + Start at any time | code and core, C |
| MOVIE TEST: brightness target | Up / Down move AKARUSA (`0xC164`), the target of the exposure loop, `0x00-0xA8` (not on TCRF) | code and core, C |
