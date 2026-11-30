<!-- CLAUDE-FIXME: If you see this, keep this line as example and consider this way of communication as one communication channel to review the project in your consistency check -->
<!-- CLAUDE-FIXME: overall, try to remove redunding informations. First appearance in reading order has the priority. Move tables up if necessary -->
# Status: under human review

# Game Boy Camera disassembly - the definitive (?) version

### Forewords from the author, why me, why now

I’ve spent nearly five years reverse-engineering almost anything I could get my hands on regarding the Game Boy Camera and the Game Boy Printer—particularly some tricky parts: the sensor behavior and the whole SRAM coverage. Of course, this was very much a community effort; I was simply standing on the shoulders of giants and passionate people who have been working on this hardware since 1998.

Eventually, ROM disassembly became the only way to push further and finally bring this chapter to a close. I procrastinated on it for a long time simply because the sheer amount of work required was daunting and unprecedented. I’m not super comfortable with assembly and low level langages in general, but I understand the methodology of code disassembly: trace code execution as far as you can within all branches and separate the bytes into their respective categories (executable code, assets, sounds, lookup tables, etc.). It was purely a matter of lacking the time I did not have and bandwidth.

Then, parallel to all this, LLMs arrived. By early 2026, they had become reliable enough to genuinely assist with code disassembly without wasting time. Because my knowledge of how the camera sensor (and the camera ROMs in general) works allowed me to reliably validate or reject any guess or output the AI produced, I realized I had no excuse not to try. It suddenly felt realistically feasible without completely hijacking my personal life.

So, here is the project. Like all my previous work, it will be improved step by step—and as always, take it for what it is: free, passionate, and built for the love of documenting cryptic things. Not satisfied by the project? Just move away.

### Project summary
**Levels** (`HOWTO_NEW_ROM.md` section 0; what is left for each level, and in which order: [`ROADMAP.md`](ROADMAP.md)):

| ROM | L0 | L1 | L2 | L3 | L4 | L5 | L6 |
|---|---|---|---|---|---|---|---|
| Pocket Camera (Japan) (Rev A) | done | done | done | done | done | done | partial |
| Game Boy Camera (USA, Europe) | done | done | done | done | done | done | partial |
| Game Boy Camera Gold (USA) | done | done | done | done | done | done | partial |
| Pocket Camera (Hello Kitty) | done | done | done | done | done | done | partial |
| Pocket Camera Prototype (Japan) ("DEBAGAME") | done | done | done | done | done | done | partial |

**The ROMs** (not in the repository; each rebuilt byte-exact from its source tree, `make check`):

| ROM | md5 |
|---|---|
| Pocket Camera (Japan) (Rev A) | `fdcfe686cf4df461e870b6e53b2b5a8b` |
| Game Boy Camera (USA, Europe) | `42d2f65e2549be9d1d126a6828b5d1c1` |
| Game Boy Camera Gold (USA) | `b2999cfb6dacb439f501a71f30f91762` |
| Pocket Camera (Hello Kitty) | `0a323bddc4f0159cea76cf44ed0c1a3c` |
| Pocket Camera Prototype (Japan) ("DEBAGAME") | `19b50a5f67ef4f0d015e7d813370756e` |

**The purpose of this project is not to make alternative Game Boy Camera roms as best open source alternatives yet exist, but to understand finely a piece of video game history and reveal definitively all the possible secrets buried into the code.**

This project so proposes a disassembly of the Game Boy Camera / Pocket Camera ROMs. The Japanese Rev A ROM is disassembled first; the international, Gold, Hello Kitty and prototype ROMs follow with the same tools. Work in progress, stay tuned.

The work is produced by AI (Claude), from reading the code and running it in emulators (BGB and the project's own core), with the owner's checks and answers; findings tagged **C** were confirmed in code, in BGB or by the owner on real hardware, **I** are inferred, **?** are open; since 2026-11-22 a C names its source (code, core, BGB or hardware, and "forced" when a run was forced), and the rules for contributors are in [CONTRIBUTING.md](CONTRIBUTING.md).

Two maps per ROM, each in one legend for every ROM: the layout map, what each byte is (code by function, data by kind; grey-blue is what is not analysed yet: it gives way to the colours as the work on a ROM lands), and the reachability map, what the runs reached (the colours of the Japanese map, `tools/reach_draw.py`). The layout maps are shown below, the reachability maps in each ROM's folder.

Every ROM below has the same five parts: **ROM layout** (what each byte is), **Screens reached in BGB**, **Unused assets** (the sheet of what the build never shows), **Highlights** (the most interesting of them) and **Trivia** (hidden screens, button combinations and codes, each checked in the code or in BGB; empty when there is nothing).

*The outline of every layout map* (owner, 2026-11-12): only the unused bytes, in three categories, the same for every ROM: **unused code** (black: routines the build never runs, copies of routines left in the ROM, and for the Japanese ROM its proven-dead code), **unused assets documented by TCRF** (orange) and **unused assets not documented by TCRF** (cyan), from `roms/<folder>/assets/unused_<tag>.csv` (`tools/unused_table.py`); an asset and its tile map share a category. Nothing else is outlined (the differences from the Japanese ROM and what no run reached stay in the csv files and the reachability maps). TCRF is credited only for what its pages show; the repository keeps no TCRF content, only links ([`tcrf_check/TCRF_SOURCES.md`](tcrf_check/TCRF_SOURCES.md)).

*The screen trees* (all ROMs): power-on at the left, each column one step further; one panel per mode (or part of one) with its BGB screenshots at 1x, each arrow labelled with its keys, a two-headed arrow when B leads back (measured in BGB, `tools/screen_cancel.py`), grey notes under a screenshot for the keys inside the panel and for B elsewhere. Drawn by `tools/make_screen_trees.py`; the checker redraws them.

### Pocket Camera (Japan) (Rev A)

The reference build: L0-L5 done, L6 partial ([`roms/jp_rev_a/`](roms/jp_rev_a/README.md); the reachability map, what the emulator runs reached, is there).

**ROM layout**

![What each byte of the Japanese ROM is: code by function, data by kind](roms/jp_rev_a/jp_rom_layout_map.png)

**Screens reached in BGB** (2026-11-08; the boot row holds the boot screen, the calibration check and the factory calibration)

![Screens (mode, state) reached in BGB](roms/jp_rev_a/jp_screen_tree.png)
<!-- CLAUDE-FIXME: use different colors for arrows (same color for a bunch of arrows originating from the same menu source, but different groups of colors to distinguish between them when they cross), it's barely readable as it, same for all trees-->
**Unused assets** (`tools/retail_unused_sheet.py`): the assets that no emulator replay put on screen in a run without state pokes (TCRF graphics, the unused screens drawn from their maps, blocks never shown or shown only in forced runs; docs §16.24). The scraps, the sounds never requested and the evidence of each block are in [`really_unused.md`](roms/jp_rev_a/experiments/unidentified/really_unused.md) and its evidence sheet [`really_unused.png`](tcrf_check/assets/unidentified/really_unused.png).

![The unused assets of the Japanese ROM](roms/jp_rev_a/assets/unused_sheet_jp.png)
**Highlights**

*The two unused full screens*, beside the screen the game really shows (framed in red: unused): the image exchange's stand-by screen as the game draws it (map `24:5180` with the tiles `15:6C00` / `15:7400`, the background layer; the game shows it inverted), its unused alternate version (map `23:5CC0` with the tiles `14:4000`), and the one-page main menu with the "DEBA GAME" logo (map `25:7820` with the tiles `17:5500`). No code loads either unused screen, in either ROM (docs §14.4, §16.24, §16.25; `tools/jp/unused_screens_pair.py`).

![The image-exchange stand-by screen the game shows, its unused alternate version, and the unused "DEBA GAME" one-page main menu, side by side](roms/jp_rev_a/experiments/unidentified/unused_screens_pair.png)
*The unused ball head animation*: left, the head turn the main menu plays (frames F4 to F0 and back, on the front body); right, the twin set of frames F9 to F5 and back that no code plays (`MainMenu_SlideA_Tbl2` / `Tbl3` have no caller; same heads, another collar, on the back body it fits). A red line marks the unused tiles: the head frames F5 to F8, which nothing reads (F9 is the resting head of the menu's lower page, and the back body is used). Drawn from the ROM tiles at 4x on the game's timing (docs §16.24).

![The camera ball head turn of the main menu: the animation the game plays beside the unused twin set](roms/jp_rev_a/experiments/unidentified/main_menu_head_turn_used_vs_unused.gif)

*The hand flipping a newspaper* (documented by [TCRF](https://tcrf.net/Game_Boy_Camera#Unused_Graphic_Bank_11), `11:5800-693F`): nine 40 x 40 sprite frames, arranged by the sprite list `$BA`, that no code draws. Animated from the ROM tiles at 4x in slot order (0 to 8 and back); the order and the speed are chosen here, since no code plays them (docs §16.24).

![The unused hand flipping a newspaper, its nine frames animated from the ROM tiles](roms/jp_rev_a/experiments/unidentified/11_5800_hand_newspaper.gif)

*An unused result message* (all three retail ROMs, not on TCRF): the result screen has 15 text strips; no code ever asks for strip `$07`, 「まだおしえたらん」 ("I won't tell you yet") in the Japanese ROM, which the international build replaced by a blank strip (docs §16.32, with the other 14 texts and the printer conditions behind *Print error #01-#04*; framed in red: the unused strip; `tools/jp/result_messages_sheet.py`):

![The 15 result messages, international and Japanese](roms/jp_rev_a/experiments/unused/result_messages_jp_vs_intl.png)
**Trivia**

*The two hidden boot screens* (hold the buttons while switching the camera on): the **factory calibration** (every button, or a blank calibration record: STORE / PLEASE WAIT, then STORE / END; it measures the sensor and stores the calibration vector) and the **fast calibration sanity check** (every button except B: it measures again, writes nothing, and shows OK or NG for the two highest-gain references). The calibration screens are BGB screenshots from a blank save; the check screens come from the project's core with its sensor model, lens covered, with the real values of a factory-fresh save (tolerance bytes `1B 13`, GAIN8 / GAINA `78` / `6A`): OK as it left the factory, NG once recalibrated in strong light (docs §8).

![The factory calibration and the fast calibration sanity check, with the button combinations that open them](roms/jp_rev_a/experiments/secret/secret_calibration_screens.png)
*Inputs and codes* (each checked in the code, in the project's core and in BGB; docs §15, §16.18; the lines of the [GameFAQs cheats page](https://gamefaqs.gamespot.com/gameboy/564359-game-boy-camera/cheats) and of [TCRF](https://tcrf.net/Game_Boy_Camera) are credited where they come from):

**About the Game Genie codes of this README:** a Game Boy Camera cannot physically be plugged into a Game Genie, so these codes can only be tested in an emulator (BGB, or the project's core with the byte patched); none was tried on hardware. Each code is therefore also given as a **hex-editor patch** (file offset in the `.gb` dump, old byte -> new byte), for a flashable camera cartridge: open a copy of the dump, check the old byte at the offset, write the new one, flash the copy. The offset of a banked address `BB:AAAA` is `BB × $4000 + AAAA − $4000` (bank 0: `AAAA`). No checksum needs fixing: none of these bytes is in the header (`$0134-$014C`, the only part the Game Boy checks), and the global checksum is not checked. A hex patch changes only the intended byte, where an emulator's Game Genie changes every bank that holds the old value at that address while it is mapped (in the Japanese dump the first title-music code also matches banks `$11` and `$1F`, the second bank `$11`, and the hot-spot code banks `$10` and `$2E`); the offsets and old values are checked against the dumps by `tools/gg_hex_patches.py`.


| What | How | Source, check |
|---|---|---|
| Erase all saved data | hold Start + Select at power-on: a prompt, A erases, B boots normally (boot code `09:5FAC-5FDA`) | GameFAQs; core and BGB, C |
| Erase all photos at once | in the erase picker, hold Select + Start + Up, A confirms, B cancels | GameFAQs; core, C |
| Title screen: Mario dances faster / slower | hold Up / Down on the title screen | GameFAQs; BGB, C |
| VIEW menu: the face-in-face animation faster / slower | hold Up / Down | GameFAQs; core and BGB, C |
| D.J.: the hidden song "London Bridge" | SE 9 on the performance screen, then A pressed repeatedly | GameFAQs; code, C |
| Stamps go the other way | hold A with a stamp selected (3 s by the code, not 2) | GameFAQs; BGB, C |
| Print the music | on the SOUND I page hold Start, then A | GameFAQs; BGB with the printer, C |
| RUN! RUN! RUN!: raise the flag | after winning, tap A as fast as possible | GameFAQs; BGB, C |
| RUN! RUN! RUN! itself | 2,000 points or more in Space Fever II | GameFAQs; core, C |
| The title music in full | Game Genie `453-B48-E6E` + `454-388-E6E`; hex editor: `0x233B4` and `0x23438`, `$01` -> `$45` each | TCRF; the patched byte is the song request at `08:73B4` / `08:7438`, C |
| The eight extra hot-spot effects | Game Genie `0FD-199-F76`; hex editor: `0x0ED19`, `$07` -> `$0F` | TCRF; raises `ld d,$07` at `03:6D18` to `$0F`, C |
| Receive by browsing the partner's album in BGB (in time by a hair on real Game Boys) | Game Genie `00A-CEB-3AE` on both Game Boys (below); hex editor: `0x1CACE`, `$35` -> `$00` | this project; BGB, C; the real exchange: owner |

*Receiving by browsing the partner's album: in time by a hair on real Game Boys, too late in BGB, and a Game Genie code that removes the deadline* (Japanese, international and Gold ROMs). When the player who starts the exchange chooses to receive, the game asks the partner for a page of 8 thumbnails and waits for it at most 180 frames, 3 seconds (`LinkPick_RequestRemotePage`, `07:5126`; the counter is `Link_TimeoutTick`). A page is 2,055 byte exchanges, and each exchange costs about 5,980 CPU cycles (8 bits at the fixed serial clock of 8,192 Hz, a 275 µs timer pause that the code inserts between bytes, and the interrupt handlers of both units): about 175 frames on the wire alone, before the partner has even loaded its 8 thumbnails. On two real Game Boys the page arrives just in time (owner, 2026-11-29: "the deadline is missed in BGB and met by a hair in real exchange"), and so it does in the project's core, two units joined cycle by cycle: 1 tick of the 180 left, 0.4 frame before the deadline, and the photo is received (docs §13.9). In BGB, two linked units, the first page arrives after 201 frames and the next one, asked for with the receiver's D-pad, after 207: both too late, so the receiver always lands on the link error screen (message `$0C`); the core lands there too when its two units are run in coarser turns of 96 cycles. Exchanges started by the sender do not browse and are not affected. The Game Genie code below removes the deadline (`dec [hl]` -> `nop`, the only bank whose byte matches is bank 7): with it on both Game Boys, browsing works in BGB as well, the receiver browsing the partner's album page by page with the D-pad, picking a photo, the partner confirming with A and the photo transferred (BGB, docs §1.5), and the real exchange no longer depends on a fraction of a frame. Side effect: every link time-out is gone, so a cable pulled during a transfer leaves both units waiting instead of showing the error screen.

| ROM | Game Genie | patch | hex editor (file offset) |
|---|---|---|---|
| Game Boy Camera (USA, Europe), Game Boy Camera Gold | `00A-8BB-3AE` | `07:4A8B` `$35` -> `$00` | `0x1CA8B`: `$35` -> `$00` |
| Pocket Camera (Japan) | `00A-CEB-3AE` | `07:4ACE` `$35` -> `$00` | `0x1CACE`: `$35` -> `$00` |
<!-- CLAUDE-FIXME: precise that XX:XXXX is bank:offset -->
The codes are derived from the byte changes that were tested in BGB, not tried on a Game Genie: digits 1-2 = new value, 3-6 = address, 7 and 9 = the expected old value `$35` (the 8th digit is not part of either). The Hello Kitty and prototype ROMs have no such routine.

### Game Boy Camera (USA, Europe)

Ported from the Japanese tables: L0-L5 done, L6 partial ([`roms/us_eu/`](roms/us_eu/README.md); the reachability map is there).

**ROM layout**

![What each byte of the international ROM is](roms/us_eu/us_rom_layout_map.png)

**Screens reached in BGB** (2026-11-08)

![Screens (mode, state) reached in BGB](roms/us_eu/us_screen_tree.png)

**Unused assets** (first pass, 2026-10-31, from about 55 minutes of the international coverage run (twice cut by a container restart); table [`never_reached_us.csv`](roms/us_eu/assets/never_reached_us.csv)): of the 131 never-reached assets of the Japanese ROM (27,156 bytes), 90 are in this ROM byte for byte at the same address and 5 more elsewhere (in banks $25 and $26, which moved: the "DEBA GAME" menu map, the unused photo screen and picture, the option-page head rows). The leftovers survive here: the unused exchange stand-by screen, the "DEBA GAME" menu, the hand-and-newspaper frames, the ball-head frames F5-F8, the other TCRF graphics. None of these 95 blocks was read in an organic run of the international core (the only organic reads are 8 small blocks of 2 to 10 bytes, mostly the Space Fever II HUD bytes that the Japanese ROM also reads without showing them). 11 are not in this ROM: six slots of the Japanese font, two tile sets of bank $15 and three small blocks. The sheet below draws them from the international ROM's own bytes (each block checked against its Japanese source; the Gold ROM has the same bytes), with two Japanese blocks of the name font that the international keyboard cannot type; the unused exchange stand-by screen and the "DEBA GAME" menu are left out (they are in the Japanese section). International display replays (2026-11-22, `tools/intl_display_check.py`, [`display_check_us.csv`](roms/us_eu/assets/display_check_us.csv); I: not observed is not cannot occur): the unlock-fuzz corpus of the Japanese ROM (2,864 key-action nodes) replayed in the display-tracking core on this ROM reaches 181 mode / state signatures, and of the 95 blocks (25,949 bytes) only 47 bytes in 8 small spans are on screen in 15 frames or more, the same spans as on the Japanese ROM with the same corpus (the Space Fever II HUD bytes, `1B:6EA0`, two bytes of `24:6080`); no frame shows the exchange stand-by screen, the "DEBA GAME" menu, the frames or any other leftover (`tools/retail_unused_sheet.py --tag us`).

![The unused assets of the international ROM](roms/us_eu/assets/unused_sheet_us.png)

**Highlights**

*Hidden in the USER planet map* ([TCRF, Regional Differences](https://tcrf.net/Game_Boy_Camera/Regional_Differences), "Space"): the top three rows are drawn black, but the tiles of the Japanese sky are still loaded; put back from BGB's VRAM (docs/20):

![The international USER planet map and its hidden sky](tcrf_check/assets/hidden/planet_hidden_sky.png)

*An unused wild frame* (international and Gold ROMs, not on TCRF): the wild-frame table keeps 8 pages but the picker offers 7; the 8th is the Super Mario World frame without its TM mark (docs/20):

![The Super Mario World wild frame and its unused copy without TM](tcrf_check/assets/hidden/wild_frame_smw_unused.png)
Game Genie `083-32A-FA6` puts it back in the picker, as page 08 (international and Gold ROMs): it raises the page count of `WildFramePicker_ReadKeys` from 7 to 8 (`ld c,$07` at `08:5331`, the byte `08:5332` `$07` -> `$08`; no other bank holds `$07` at `$5332`; with a hex editor: file offset `0x21332`, `$07` -> `$08`). In the project's core, keys only, the picker then goes 0-6, 7, 0 and reads the 4,480 bytes of page 7 (`tools/jp/wild_frame8_gg.py`, C in the core; the picture below is BGB's, with the patched byte; not tried on a Game Genie):

![Wild frame No. 08 with the Game Genie code](tcrf_check/assets/hidden/wild_frame8_gg.png)
*The unused result message*: strip `$07` is blank here (the Japanese section shows both builds).

**Trivia**

| What | How | Source, check |
|---|---|---|
| The real credits (with the two Sheriff scenes) | a RUN! RUN! RUN! record of 22:00 or lower, then USER > CREDITS | GameFAQs; BGB with the unlocking saves, C (docs §1.5) |
| The 14 album B unlock conditions (B17-B30) | the counters of the GameFAQs list, at the page's thresholds; B19 needs 15 transferred pictures, not 5 | GameFAQs; the unlock routine `02:4D01` called at and below each threshold, C (docs §16.18) |
| Stamps go the other way | hold A with a stamp selected | GameFAQs; BGB on both ROMs, C |
| Receive by browsing the partner's album in BGB (in time by a hair on real Game Boys) | Game Genie `00A-8BB-3AE` on both Game Boys (Japanese section); hex editor: `0x1CA8B`, `$35` -> `$00` | this project; BGB, C; the real exchange: owner |
| The unused 8th wild frame | Game Genie `083-32A-FA6` (above); hex editor: `0x21332`, `$07` -> `$08` | this project; the core, C |

### Game Boy Camera Gold (USA)

Ported from the Japanese symbol file with the international tools: L0-L5 done (an editable source tree `roms/gold/src/` built by `make TREE=gold check`, byte-exact), L6 partial (its character set and keyboard tables as text, shared with the international ROM). Besides its new assets (Zelda stamps instead of Pokémon, the three Zelda pictures of album B), one routine changed: `Photo_RenumberVector` (02:4466) repairs a damaged photo order table instead of counting bad entries as photos ([`roms/gold/`](roms/gold/README.md); the reachability map is there).

**ROM layout**

![What each byte of the Gold ROM is](roms/gold/gold_rom_layout_map.png)

**Screens reached in BGB**: no BGB screen capture of this ROM yet; its menus are the international ones.

**Unused assets** (2026-11-02, from three one-hour coverage runs of the Gold ROM in the project's core: a fresh start, the unlocking saves and a third seed; `tools/never_reached_gold.py`): of the 131 never-reached assets of the Japanese ROM, 86 are in the Gold ROM (81 at the same address, 5 moved) and no organic Gold run read them, the same leftovers as in the international ROM, with the same bytes ([`never_reached_gold.csv`](roms/gold/assets/never_reached_gold.csv); sheet below, `tools/retail_unused_sheet.py --tag gold`); 9 small blocks were read (the Space Fever II HUD bytes, as in the other builds, and the TCRF album hand gestures `13:5CA0`, which a larger tile copy of the album screen loads without showing them). The Gold edition's own content (18 blocks whose bytes differ from the international ROM: the Zelda stamps of banks $2B / $2C, the three Zelda pictures of album B with their thumbnails, the album B slot and gate tables, two icon sources) is a plain asset substitution: the same code loads it from the same places as the international stamps and album B pictures, so any player sees it. The automatic runs simply did not get there in normal play, in either build (the international run did not read the international stamps and album B pictures at these addresses either); they were read only by runs with forced states ([`gold_own_never_read.csv`](roms/gold/assets/gold_own_never_read.csv)). This is a limit of the runs, not unused content: targeted runs by key presses only (2026-11-22, `tools/gold_own_assets_run.py`, [`gold_own_organic.csv`](roms/gold/assets/gold_own_organic.csv); C, core and BGB) open album B pictures 6, 7 and 8 (every byte of the three pictures and thumbnails read, 1,504 to 1,875 bytes of each picture on screen) and place every stamp of the two Zelda categories (6 + 6, the palette's own limit: the bytes left unread in the four stamp blocks are all `$00`, so every byte that holds a Zelda stamp is read); the slot table is read whole and the gate table 28 of its 32 bytes. BGB shows the same screens ([`albumB_photos06_08_bgb.png`](roms/gold/screens/albumB_photos06_08_bgb.png), [`stamps_zelda_bgb.png`](roms/gold/screens/stamps_zelda_bgb.png)). Not read: `Unused_Photo_SaveReceived_Far_Stray46FD` (3 bytes), as its name says.

![The unused assets of the Gold ROM](roms/gold/assets/unused_sheet_gold.png)
**Highlights**: the unused Super Mario World wild frame of the international section is here too; the Gold edition has no unused content of its own.

**Trivia**

| What | How | Source, check |
|---|---|---|
| Receive by browsing the partner's album in BGB (in time by a hair on real Game Boys) | Game Genie `00A-8BB-3AE` on both Game Boys (Japanese section); hex editor: `0x1CA8B`, `$35` -> `$00` | this project; BGB, C; the real exchange: owner |
| The unused 8th wild frame | Game Genie `083-32A-FA6` (international section); hex editor: `0x21332`, `$07` -> `$08` | this project; the core, C |

### Pocket Camera (Hello Kitty) (prototype)

L0-L3 done (2026-11-12: every routine entry and every data block named, <!--f:kitty.names-->2,153 names of which <!--f:kitty.names.I-->90 are not C: <!--f:kitty.leftovers-->83 leftovers `Leftover_BB_AAAA` by the owner rule, <!--f:kitty.doubts-->0 in the doubts list; the data blocks by kind and consumer, as the Japanese ones), L4 done (2026-11-15: <!--f:kitty.ram-->478 names of RAM variables, the SRAM map checked on the game's own saves, the constants), L5 done (`roms/hello_kitty/src/`, `make TREE=hello_kitty check` byte-exact), L6 partial: the character set, 2026-11-22 ([`roms/hello_kitty/`](roms/hello_kitty/README.md); the reachability map is there).

**ROM layout**

![What each byte of the Hello Kitty ROM is](roms/hello_kitty/kitty_rom_layout_map.png)

**Screens reached in BGB** (2026-11-08; the forced screens are marked as such)

![Screens (mode, state) reached in BGB](roms/hello_kitty/kitty_screen_tree.png)

**Unused assets** (core and BGB runs, 2026-11-08; [`assets/never_reached_kitty.csv`](roms/hello_kitty/assets/never_reached_kitty.csv), counts in [`roms/hello_kitty/`](roms/hello_kitty/README.md)):

![The never-reached assets of the Hello Kitty ROM](roms/hello_kitty/assets/never_reached_kitty.png)

**Highlights** (`tools/kitty_unused_highlights.py`): the two pictures of bank `$11` are the records of the table `00:249D` that `Photo_LoadEmptyPicture` (`00:24A6`) loads. Record 1, the "no photo" picture (しゃしんがない), is what the stamp window, the album, the slide show and `Mode09_State01` show for a photo slot without a photo (when `Photo_FindSlotA` returns carry); no recorded run took that branch. Record 0, Hello Kitty in a frame with the logo, is never requested: all six calls pass A = 1. Modes `$17` (the print error screen) and `$18` (the Pompompurin picture, documented by [TCRF](https://tcrf.net/Hello_Kitty_Pocket_Camera)) are reached in BGB only with the mode byte forced; no code outside mode `$18` sets mode `$18`.

![The two bank $11 pictures and the screens of modes $17 and $18](roms/hello_kitty/assets/highlights_kitty.png)

**Trivia**

| What | How | Source, check |
|---|---|---|
| The Pompompurin picture | Game Genie `183-63B-E6E`; hex editor: `0x14363`, `$01` -> `$18` | TCRF (not tested here); BGB shows the screen with the mode byte forced to `$18`, I |
| Print intensity | album print, on the print frame: hold START, then Up / Down move the squirrel between うすい (light) and こい (dark) | owner; BGB, C |
| The ? lens slide show | camera live view, Down, Down (おもしろレンズ Ⓐ), A on the "?" lens, then wait: Hello Kitty pictures one after another in the camera frame | owner; BGB, C |
| Four print error pictures | print with no printer connected: error #02 with one of four pictures drawn at random (`Rng_Next & 3`, table `06:4464`), the message sliding under it | owner; BGB (12 runs), C |

### Pocket Camera Prototype (Japan) ("DEBAGAME")

A hardware tester, デバガメテスター ("Debagame Tester") SECOND IMPACT Ver10.24: L0-L3 done (every routine named; the 1,346 leftovers are `Leftover_BB_AAAA`, with the block they copy (whole, a part or a variant), `_AsmSource` / `_SrcListing` or `_PcRam` as suffix when known), L4-L5 done (2026-11-12: RAM names, mostly the developers' from the older builds' symbol tables, the `SEQ_*` constants, and an editable source tree `roms/prototype_debagame/src/` built by `make TREE=prototype_debagame check`, byte-exact without rgbfix), L6 partial: the character set and the screen texts, 2026-11-22 ([`roms/prototype_debagame/`](roms/prototype_debagame/README.md); the reachability map is there). Its running code is bank `$00` alone, traced with 0 unresolved sites and 97 % of it run in the core, the tester's BGB runs credited and every never-run byte given a verdict (L2, 2026-11-13: 6 bytes left red), and its 13 screens reached in BGB (SRAM, bank, protect and sensor tests).

**ROM layout**

![What each byte of the early prototype ROM is](roms/prototype_debagame/proto_rom_layout_map.png)

**Screens reached in BGB** (2026-11-09; the BGB copy of the ROM, blank SRAM): the prototype has no (mode, state) pair, so each panel is one value of its screen variable `GAME_SEQ` (`$C0A0`) and `$00` is the screen as reached; `$01` marks two screens that need a condition (Trivia below). A two-headed arrow means B leads back (B held: the AGING screen reads the keys once per cycle). Captured by `tools/proto_bgb_screens.py`.

![Screens (GAME_SEQ) reached in BGB](roms/prototype_debagame/proto_screen_tree.png)

**Unused assets** (`tools/proto_unused_sheet.py`; every unused block in [`assets/unused_proto.csv`](roms/prototype_debagame/assets/unused_proto.csv); every text in clear, source, listings and PC memory strings, in [`assets/text_sections_proto.csv`](roms/prototype_debagame/assets/text_sections_proto.csv)): the graphics documented by [TCRF](https://tcrf.net/Proto:Game_Boy_Camera) (fourteen pictures, the NEO logo, the editor UI, the arrow cursor), located byte-exact and named `Unused_TCRF_*`, and what this project found besides them.

![The unused assets of the prototype](roms/prototype_debagame/assets/unused_sheet_proto.png)
<!-- CLAUDE-FIXME: drawing X FACEX are 4 frames used in the Japanese / international / Zelda rom, find the tiles (probably scrambled) and mention it. IF they are a variant, mention it too-->
**Highlights**

*The older builds' title screens* (2026-11-22, `tools/proto_build_history.py`; C for the bytes, I for the order): the spare banks keep the title map of three older builds next to their code. From left to right: this build, SECOND IMPACT Ver10.24 (bank `$01`); SECOND IMPACT Ver2.00 (bank `$2D`, beside the code of symbol table `$2A`); a different title, デバガメテスター NEO Ver1.00, with a new logo (bank `$38`, beside the code of symbol table `$35`); SECOND IMPACT Ver2.00 again (bank `$21`, beside the code of bank `$20`; its logo tiles come out shifted, the tile set being found by one glyph only). Each is drawn with the tile set of its own bank. They give two lines of the tester from Ver2.00: SECOND IMPACT, ending in this build, and NEO ([`roms/prototype_debagame/`](roms/prototype_debagame/README.md), "The bank 0 of the older builds").

![The title screens of the prototype and of three older builds left in its spare banks](roms/prototype_debagame/screens/old_titles_proto.png)

*An edited photo 8 in bank `$1D`*: tile rows 2-3 of the hair, 75 % of the bytes equal, marks drawn over the rest (left; the original at the right).

![Photo 8 with the bank $1D rows, and the original](roms/prototype_debagame/assets/reconstructed/FacePhoto8_variant_1D.png)

*An edited photo 10 in bank `$1C`*: tile rows 6-7 (the eye and the glasses), set 3 tiles to the left, every tile retouched (82 % of the pixels equal), a hand-drawn mark at the end (left; the original at the right).

![Photo 10 with the bank $1C rows, and the original](roms/prototype_debagame/assets/reconstructed/FacePhoto10_variant_1C.png)

*The editor UI is a screen*: the picture TCRF shows is the unused tile map `BG_F_SCR` (`03:7481`) drawn with the editor tiles (`02:7581`, ids `$80-$FF`); and the settings font of bank `$3A` is an older one, with 反転 where bank `$03` has パレット (both in the sheet above).

<!-- pcram_strings:begin -->
*The development PC in the spare banks* (2026-11-23, `tools/proto_pcram_strings.py`; C for the bytes, I for "PC memory"): every ASCII string of the PC-memory leftovers (`Leftover_*_PcRam`, 61 labels), 64 distinct strings: 5 file names or paths, 18 environment variables, 30 symbol names, 11 other (the addresses are in [`assets/pcram_strings_proto.csv`](roms/prototype_debagame/assets/pcram_strings_proto.csv)). A Japanese Windows 95 PC (`WINDOWS VMM 4.0`, `msime95.ini`, `NWLANGUAGE=NIHONGO`, `TZ=JST-9`) whose PATH names `C:\DEBAGAME\TOOL` and `C:\DEBAGAME\ISD`, Borland C++ (`D:\BC5\BIN`, C++Builder) and OrCAD. Symbol name: a name of the symbol tables of the older builds (`disasm/leftover_symtab_proto.csv`); the strings are only listed, what each program is is not checked.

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
| MOVIE TEST: brightness target | Up / Down move AKARUSA (`$C164`), the target of the exposure loop, `$00-$A8` (not on TCRF) | code and core, C |

The layout maps of the Gold, Hello Kitty and prototype ROMs are drawn by `python3 tools/status_maps.py --gold GOLD.gb --kitty KITTY.gb --proto PROTO.gb`, which reads whatever names, types and trace each folder holds, and every reachability map but the Japanese one by `python3 tools/reach_map.py --tag TAG ROM`: rerun them after any work on these ROMs.

## ROMs

| ROM | MD5 | Folder | Status |
|---|---|---|---|
| Pocket Camera (Japan) (Rev A) (SGB Enhanced) | `fdcfe686cf4df461e870b6e53b2b5a8b` | [`roms/jp_rev_a/`](roms/jp_rev_a/) | L0-L5 done, L6 partial |
| Game Boy Camera (USA, Europe) (SGB Enhanced) | `42d2f65e2549be9d1d126a6828b5d1c1` | [`roms/us_eu/`](roms/us_eu/) | L0-L5 done (ported from the Japanese tables, docs §1.5: L2 static and observed 97.1 %; L3 C 5,281 / I 130, I = unused, by evidence; L5 `make TREE=us_eu check`), L6 partial (character set and keyboard tables as text) |
| Game Boy Camera Gold (USA) (SGB Enhanced) | `b2999cfb6dacb439f501a71f30f91762` | [`roms/gold/`](roms/gold/) | L0-L5 done (ported as the international ROM: L3 C 5,280 / I 130; L5 `make TREE=gold check`), L6 partial (character set) |
| Pocket Camera (Hello Kitty) (prototype) | `0a323bddc4f0159cea76cf44ed0c1a3c` | [`roms/hello_kitty/`](roms/hello_kitty/) | L0-L2 done (own trace, 0 unresolved, observed in the core and BGB; symbol file, round trip byte-exact), L3 done (every routine and data block named; 0 placeholder), L4 done (RAM names, SRAM map, constants), L5 done (`src/`, `make TREE=hello_kitty check` byte-exact), L6 partial (the character set, 2026-11-22) |
| Pocket Camera Prototype (Japan) ("DEBAGAME") | `19b50a5f67ef4f0d015e7d813370756e` as dumped (`1d8097de3497db8b182bcd2a984b6063`: the header-patched copy for BGB) | [`roms/prototype_debagame/`](roms/prototype_debagame/) | L0-L2 done (own trace, 0 unresolved, all code in bank $00; symbol file, round trip byte-exact without rgbfix; 97 % of the code run, 13 screens confirmed in BGB), L3 done (every routine named, mostly with the developers' names from two older builds; 109 leftover runs named `Leftover_BB_AAAA`, I), L4-L5 done (RAM names and `SEQ_*` constants; `make TREE=prototype_debagame check`, no rgbfix), L6 partial (the character set and the screen texts, 2026-11-22) |

The ROMs are not in the repository (md5 values in §1.1; the owner supplies them outside it).

## Contents

| Path | What it is |
|---|---|
| [`roms/jp_rev_a/`](roms/jp_rev_a/) | the Japanese Rev A disassembly: the symbol file `pocketcamera_jp.sym` (every byte typed and named), the RAM symbols, `disasm/` (the name, type, constant and charset tables the listing is built from, the rename log, the owner's answers), `wram/` (WRAM / HRAM map and the static trace), `assets/` (asset catalog, layout and reach tables), the two ROM maps |
| [`docs/`](docs/) | the project notes, one file per section (memory maps, SRAM, boot, sensor, link cable, printing, coverage, TCRF, menus and the international ROM, open questions); [`docs/index.md`](docs/index.md) maps every `§N.M` to its file; [`docs/19_sensor_guide.md`](docs/19_sensor_guide.md) is a readable guide to the sensor: registers, offset search, calibration vector, auto-exposure |
| [`tools/`](tools/) | the pipeline: static tracer, symbol-file builder, listing post-processor (`sym_fix.py`: tables, RAM names, constants, charmap), RAM / constant / state / charmap generators, doubts list, consistency checker |
| [`tcrf_check/`](tcrf_check/) | TCRF only: the checklist of what the TCRF pages document, the pictures that answer its rows, the picture-matching tools |
| [`roms/jp_rev_a/experiments/`](roms/jp_rev_a/experiments/), [`tools/jp/`](tools/jp/) | the Japanese-ROM experiments (BGB harness and probes, printer and link runs, forced runs, display tracking) and their scripts |
| [`sensor/`](sensor/) | the sensor: real calibration saves, BGB sensor recordings, checks |
| [`coverage/`](coverage/) | the project's own emulator core, fuzzer and coverage results |
| [`link_protocol/`](link_protocol/) | Game Link Cable captures between two emulated cameras |
| [`source/`](source/) | the owner's material: source pack, Spriters Resource sheets, TCRF pages and pictures, the cameras' SRAM summary |
| [`ROADMAP.md`](ROADMAP.md) | what is left for each level of each ROM, and the order of the work |
| [`HOWTO_NEW_ROM.md`](HOWTO_NEW_ROM.md), [`skills/`](skills/) | the playbook (levels L0-L6) for the next ROM |
| [`CLAUDE.md`](CLAUDE.md) | working rules for the AI sessions |

## Building

The international ROM: `make TREE=us_eu check` builds `build/us_eu/gbcam_us.gb` from `roms/us_eu/src/` (md5 `42d2f65e2549be9d1d126a6828b5d1c1`; docs §1.5).
The prototype: `make TREE=prototype_debagame check` builds `build/prototype_debagame/pocketcamera_proto.gb` from `roms/prototype_debagame/src/` (md5 `19b50a5f67ef4f0d015e7d813370756e`, the image as dumped: the build skips rgbfix).

Hello Kitty: `make TREE=hello_kitty check` builds `build/hello_kitty/pocketcamera_kitty.gb` from `roms/hello_kitty/src/` (md5 `0a323bddc4f0159cea76cf44ed0c1a3c`).

### Japanese Rev A

From the source tree (rgbds 1.0.4 in `PATH`, or `RGBDS=/path/to/rgbds/`):

```bash
make check                       # build/jp_rev_a/pocketcamera_jp.gb, md5 fdcfe686cf4df461e870b6e53b2b5a8b
```

`roms/jp_rev_a/src/` holds 64 bank files, 899 `INCBIN` files (675,352 bytes; 494 tile blocks as PNG), 4,921 label notes, 837 far pointers written as labels (13 left as numbers) (docs §1.4), and uses the macros of `macros.inc` (far copies and calls, far pointer rows, states, sound requests, screen on / off, `REPT`). Its ROM addresses are labels, so code and data can move: `tools/relocation_test.py` moved 29 banks, rebuilt and replayed 2,835 corpus entries with no difference but one read the original program makes past its font (docs §1.4). It is generated: `make source ROM=pocketcamera_jp.gb` rewrites it from the tables of `roms/jp_rev_a/disasm/` (and overwrites hand edits).

The listing the tree comes from, by hand. Tools: [mgbdis](https://github.com/mattcurrie/mgbdis) master (commit 95d951a) and rgbds 1.0.4. mgbdis reads `<rom basename>.sym` beside the ROM.

```bash
mkdir build && cp pocketcamera_jp.gb roms/jp_rev_a/pocketcamera_jp.sym build/
python3 mgbdis.py build/pocketcamera_jp.gb --output-dir build/disasm --print-hex
python3 tools/sym_fix.py build/disasm --tables --const --rom build/pocketcamera_jp.gb
cd build/disasm && make          # rgbasm -> rgblink -> rgbfix
md5sum game.gb                   # fdcfe686cf4df461e870b6e53b2b5a8b
```

`sym_fix.py --const` writes the RAM names, the hardware, mode, state and sound constants and the character map into the listing (docs §1.1, §2.13, §2.14). After editing a table of `roms/jp_rev_a/disasm/`, rebuild the symbol file with `python3 tools/sym_build.py ROM` and run `python3 tools/check_repo_consistency.py --rom ROM --roundtrip` (0 failures, four byte-exact rebuilds plus the source tree), then `make source ROM=ROM`.

## Disassembly status (Japanese Rev A)

| Level | State |
|---|---|
| L0 ROM identified, header, banks | done |
| L1 every byte typed (code, data, padding, text) | done |
| L2 code proven by a static trace and observed in emulators | done |
| L3 every routine and asset named | done: no `?` name, no doubtful row; the `I` names are all proven unused |
| L4 RAM names and constants in the source | done |
| L5 buildable, editable source tree (committed `.asm`, split assets) | done: `roms/jp_rev_a/src/`, `make check` |
| L6 understanding | partial |

Details and counts: [`docs/01_toolchain_and_status.md`](docs/01_toolchain_and_status.md) and [`roms/jp_rev_a/`](roms/jp_rev_a/). The overview of the findings (the ROM maps, what was settled): [`docs/00_overview.md`](docs/00_overview.md).

## Sources

Every public source the project used since the start, in one place, grouped by author; what was taken from each, in a few words. Nothing here outranks the ROM: what a source says and the ROM cannot confirm is tagged **I** or **?**, never **C**.

**Raphaël Boichot (the owner)**
- [Play-with-the-Game-Boy-Camera-Mitsubishi-M64282FP-sensor](https://github.com/Raphael-Boichot/Play-with-the-Game-Boy-Camera-Mitsubishi-M64282FP-sensor): bus-analyser recordings of two real cameras and calibration saves (§18.4-18.6, §18.13).
- [Mitsubishi-M64282FP-dashcam](https://github.com/Raphael-Boichot/Mitsubishi-M64282FP-dashcam), its bibliography: the [M64282FP datasheet](https://github.com/Raphael-Boichot/Mitsubishi-M64282FP-dashcam/blob/main/Docs%20and%20research/Bibliography/Mitsubishi%20Integrated%20Circuit%20M64282FP%20Image%20Sensor.pdf) (register names and bits, §18) and the Japanese M64283FP datasheet (the light-response curves of the sensor model, §19.12).
- [Game-Boy-Printer-disassembly](https://github.com/Raphael-Boichot/Game-Boy-Printer-disassembly): the printer firmware's protocol, limits and timing (§17.10, §21.3).
- [Inject-pictures-in-your-Game-Boy-Camera-saves](https://github.com/Raphael-Boichot/Inject-pictures-in-your-Game-Boy-Camera-saves): the SRAM map that was the starting point of docs §3 (its facts not traced in the code are the rows tagged **B**), the image-tag checksum scheme (§6), the structure of the Hello Kitty save ([`roms/hello_kitty/`](roms/hello_kitty/README.md)), and `Data_injector.m` / `checksum.m`, ported for the unlocking saves (`tools/make_unlocked_saves.py`).

**The Cutting Room Floor** (community wiki)
- [Game Boy Camera](https://tcrf.net/Game_Boy_Camera), revision [1968673](https://tcrf.net/index.php?title=Game_Boy_Camera&oldid=1968673): the list of unused and hidden content behind the TCRF checklist (§15, §16.24, §16.29).
- [Game Boy Camera/Regional Differences](https://tcrf.net/Game_Boy_Camera/Regional_Differences), revision [1846909](https://tcrf.net/index.php?title=Game_Boy_Camera/Regional_Differences&oldid=1846909): the differences between the Japanese and international builds (§15).

**gbdev community**
- [Pan Docs](https://gbdev.io/pandocs/) ([Camera](https://gbdev.io/pandocs/Gameboy_Camera.html), [Printer](https://gbdev.io/pandocs/Gameboy_Printer.html), [SGB borders](https://gbdev.io/pandocs/SGB_Command_Border.html)): the `$A000` register and the SGB border layout; the whole of it cross-checked (§21).
- rgbds 1.0.4 (`rgbasm`, `rgblink`, `rgbfix`): the assembler of every byte-exact rebuild (§1.1).

**Other authors**
- AntonioND, [gbcam-rev-engineer](https://github.com/AntonioND/gbcam-rev-engineer): measurements of the sensor registers, the P/M bits of `$A000` (§18.9).
- [Andreas Hahne](https://github.com/HerrZatacke) (HerrZatacke): the sensor sniffing and the explanation of the dither matrix; [dither-pattern-gen](https://github.com/HerrZatacke/dither-pattern-gen) (`master` b153952): the dither-matrix cell order (§18.12).
- [Cristofer Cruz](https://github.com/cristofercruz): the saves of Japanese cameras from a seller's box, so new and out of the factory (undisclosed at his request, but heavily analysed: §3, §11); [gb-camera-frames](https://github.com/cristofercruz/gb-camera-frames): the frame and wild-frame layout constants (§16.23).
- Jonathan Traynor, "Secrets of the Pocket Camera" (jofamo.com, [Wayback copy of 2025-09-27](https://web.archive.org/web/20250927101352/https://www.jofamo.com/blog/secrets-of-the-pocket-camera)): claims on the Album B pictures, BGM 04, the P.VOICE and the character table (§16.27).
- FunkyLizard, [Game Boy Camera - Menu Guide](https://gamefaqs.gamespot.com/gameboy/564359-game-boy-camera/map/63-menu-guide) (GameFAQs): a second reading of the menu tree (§16.11).
- Vas Crabb, MAME `src/devices/bus/gameboy/camera.cpp`: the MAC-GBD window and a simple sensor model (§9, §18.12).
- Matt Currie, [mgbdis](https://github.com/mattcurrie/mgbdis) (commit 95d951a): the disassembler (§1.1).
- beware, [BGB](https://bgb.bircd.org/) 1.5.x: the emulator behind every "BGB" check (§16.6, §17).
- [Untoxa](https://github.com/untoxa), [gb-photo](https://github.com/untoxa/gb-photo): named only, to identify a third-party save (§3.8).
- Yuko Sasaki for help in Japanese cryptic pun translations

**Nintendo and community references**
- The Funtography guide ([Internet Archive](https://archive.org/details/nintendofuntographyguide), 1998, Nintendo Power): menu names and the five flowcharts (§16).
- [GameFAQs cheats](https://gamefaqs.gamespot.com/gameboy/564359-game-boy-camera/cheats) and [FAQs](https://gamefaqs.gamespot.com/gameboy/564359-game-boy-camera/faqs): the cheat and secret list, each line tried in BGB (§16.18).
- [The Spriters Resource, Game Boy Camera](https://www.spriters-resource.com/game_boy_gbc/gameboycamera/): 16 sheets matched tile by tile against the ROM (§1.1.1, §16.13).
- [Nintendo Wiki (Fandom), Totaka's Song](https://nintendo.fandom.com/wiki/Totaka%27s_Song): the tune of the "no blank frames" screen (§16.20).
- [みんなで決めるゲーム音楽ベスト100まとめwiki, ポケットカメラ](https://w.atwiki.jp/gamemusicbest100/pages/6150.html): composers and a track list, matched against the song table (§16.37).

Not public, so not listed: the real saves are the owner's and Cristofer Cruz's (§3, §11; only the three calibration saves of camera `CE10245109` are kept, in `sensor/calibration_saves/`); the ROMs (md5 above).

## Acknowledgements

- All people from the Game Boy community that rendered this project possible: every author of the Sources above (listed there once, with what the project owes them) and, to name a few more: Jeff Frohwein (the starting point), Rabidrodent (comprehensive assets for validation), Furrtek (scope measurements of the printer head, through the printer disassembly). List to be continued.
