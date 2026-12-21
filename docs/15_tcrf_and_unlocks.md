[README](../README.md) · [Section index](index.md)

## 15. TCRF and unlock cross-check: what the unlocking saves reach, the documented-content checklist, code that "never ran"

*Why this section exists.* It (a) confirms findings in BGB where possible and (b) re-runs with an unlocking save so that no code is called garbage that is really the credits, the CoroCoro content or a TCRF-documented asset, and (c) retrieves every known asset. (b) and (c) are done with the emulator of §13, using joypad input and an SRAM image only unless a line says "poke". (a) was **not possible when this section was written** (BGB was not available then) and was done afterwards: the findings marked "BGB-confirmed" below were reproduced in BGB (§16.6); everything else in §15 is core-only.
**The early prototype.** Group D of the checklist (D01-D14) checks the TCRF page *Proto:Game Boy Camera* against the prototype ROM (`roms/prototype_debagame/README.md`), with the prototype's own coverage and BGB runs: 11 rows C, 3 open (the unused pictures, the editor UI, the NEO logo and the arrow cursor are not located pixel by pixel).

Evidence tags are those of [CONTRIBUTING.md](../CONTRIBUTING.md#evidence-rules) ("Evidence rules"): **C** = confirmed, here mostly by the code or data traced (code) or by a screenshot of the ROM in an emulator (BGB, core); **I** = inferred; **?** = inconclusive or not located (never guessed). The item-by-item table is `tcrf_check/TCRF_CHECKLIST.md` (`.csv` next to it); this section gives the findings behind it.

### 15.1 Method

* **Unlocking saves** (`make_unlock_saves.py`): the 14 real cameras' SRAM with the unlock counters of the settings block (`10BB-10D0`, shadow `0xDA96-0xDAAB`, §2 / §3.2) raised, and with the CoroCoro tag `56 56 53` at `0x1FFD-0x1FFF` (bank 0 `0xBFFD-0xBFFF`) in a second family. Fuzz runs from those saves: `unlock_runs/f1_organic` (joypad only).
* **Coverage v8** = v7 plus the unlocking runs and the link runs: of the 60,449 traced instructions, **57,582 (95.3 %) executed**, **50,008 (82.7 %) from joypad and SRAM only**, 7,574 only in forced runs, **2,867 never**. Never-read non-padding data bytes: 10,020 (largest blocks: `0B:42C6-4897` 1,490 B, `32:4180-44FF` 896 B, `14:4170-43E3` 628 B, `0B:48A8-4A45` 414 B, `14:4000-415F` 352 B, `26:4500-465A` 347 B, `2A:78F6-7A24` 303 B, `33:61F0-630F` 288 B). These figures do **not** include the two confirmation runs of §15.4 and §15.5.
* **VRAM tile census** (which tiles ever reach VRAM) is used only to *find candidates* for unused graphics. It cannot prove "unused", and two screens render wrongly in the core (§15.8), so it can be biased.

### 15.2 Unlock-gated content: what the gates are (C)

| Content | Gate | Where |
|---|---|---|
| **Real credits** (CLIP THIS, One Love, staff-roll text, ending picture "Don't butter me up! Be happy!!"); **BGB-confirmed** (§16.6): stored `99 99` reaches `08:17`, stored `93 77` (22:06) does not | stored `[0xDAA7:0xDAA6] >= 0x7799` | `09:4CFC-4D0B`: `ld a,[$daa7] ; cp $77 ; jr c,… ; jp nz,$4d86 ; ld a,[$daa6] ; cp $99 ; jp z,$4d86`. Below the gate only the dancers run (states `0x17`, `0x18`). Reached from mode `0x08` state `0x12` (`09:4CF2`); the credits states are `0x12-0x18` (`09:4CF2`, `4DE2`, `4EA4`, `4FD5`, `50D0`, `50E0`, `518C`). |
| (same, what the number is) | `0xDAA6-0xDAA7` is **stored as the nine's complement** of the displayed Run!Run!Run! result (§2, row `best_run`), so a stored `0x7799` is a displayed **22:00**, and a fresh save (stored `0000`) shows **99:99**. The gate therefore means "displayed result at or below 22:00" (I: it is a time; the code only compares). | |
| **CoroCoro content** | tag `56 56 53` at `0x1FFD-0x1FFF`; **2 of 3 bytes are enough** and the routine rewrites all three | `08:72E0-731B` (constant at `08:7319`); success sets `0xD582 = 1`, `0xD562 = 0x1E`, shows the second copyright screen (`21:6BC0`, `0x600` B, `08:72B7-72DF`). **BGB-confirmed (§16.6).** **In the international ROM the flag is set whether or not the tag matches (§16.5), and nothing CoroCoro is behind it: a real international camera has no CoroCoro content, and BGB shows Mario art in those slots (§16.12).** `0xD582` is read by `08:52E0` (wild-frame pages 6 → 8) and bank 4 (stamp category 3 skipped without it, `04:59AB-59D0`). |
| **Pokémon stamps 11-20** | gradual, not all-at-once | `04:5827-5832`: `0xD642 = min(0xDAA5, 5) + 4` (pages of the stamp grid); `0xDAA5` = hundreds byte of the Ball record (SRAM `10CA`). Each 100 points opens one more page (2 stamps), up to 500: TCRF's end points (10 free, 20 at 500) are right. |
| **D.J. / Ball / Run!Run!Run!** | the first wave of Space Fever II (mode `0x07`) shows a menu; the choice is tested by `0xD503 / 0xD502 / 0xD504 == 0x0A` | `07:5AFA` (modes `0x1F` / `0x20` / `0x21`). Reached organically. |
| **Album B pictures B17-B24, B25-B30** (Japanese ROM) | counters in `0xDA96-0xDAAB` (B17-B24, photo numbers `0x2E-0x35`; **8** conditions at `02:4D05`), CoroCoro flag (B25-B30, `0x36-0x3B`; with the tag Album B has a fourth page B4, without it B1-B3 only) | `0xD5D8 >= 0x1E` marks a stock picture. The **international** ROM tests **14** conditions at `02:4D0D` (the guide's B-17…B-30) and does not depend on the tag (§16.5). The stock pictures' own names and comments: §16.27. |

### 15.3 The checklist (54 items), summary

The checklist counts 69 items: 60 C, 5 I, 4 C with an inferred part, **0 with an open point** (§16.24 and §16.29 settled the last ones). Counting every TCRF section: unlock-gated content (16 rows), the "unused" sections (19 rows) and the Japanese side of "Regional Differences" (20 rows). The checklist gives for each item the ROM location, the coverage computed from the merged run (touched / organic), the finding, the tag and the file names of the retrieved assets.

**Located (I), unused graphics:** the "G" letter and the hand gestures of the album tiles (`13:5810`, `13:5C00-5F9F`); the unused B film roll and the unused Japanese text of the print bank (`18:5A50`, digits `18:5C70`, text `18:5F90`); the JP-only unknown main-menu tile = a circled X, three identical copies at `15:4480 / 4500 / 4580`; the "cannot combine the same picture" graphic (`0D:4000-425F`, 36 tiles never shown); the kanji 前 and 後 (`1C:54A0-55FF`, next to an OK tile). The `tcrf_check/assets/unused/located_items.png` sheet shows them.
**Other located items:**

* **The two unused main-menu tiles (B08).** The TCRF "Unused Menu Tile" is `15:48C0`, pixel-exact. The empty box "Unused Bank Tile" is not in the Japanese ROM; it is filler in the international and Gold ROMs.
* **The unused tile of the photo-option bank (B11).** Its icon `1A:7C90` is drawn in normal play, so it is not unused. B CANCEL `1A:7D80` is located, pixel-exact.
* **Located (§16.24, §16.29):** the kanji 中 and 持 (B10, `0D:7660`), the printer wave pattern (B15, `10:7A80`), the D.J. め tile (B14, eight tiles of `1A:4000-4D7F`) and the RUN! star (B18, the pair `1B:6180` + `6190`, drawn on a hurdle hit).
* **The Magic-bank tile (B19)** is one dither tile repeated 80 times at `0D:7000-74FF` and 16 times at `0D:7800-78FF`, pixel-exact. The cross tile between the two runs (`0D:7500`) is not in TCRF.
* **"Unused Graphic Bank 11"**, a hand flipping a newspaper, is `11:5800-693F` (B16, I). "11" is the hexadecimal bank `0x11`. Bank `0x0B` is **not** it: it is Super Game Boy data (4 bpp border tiles and packets; its never-read tail is border data that the core does not request without a full SGB handshake).
* **The "poorly drawn X after the Magic menu graphics" (B12, TCRF: international release only) (C).** It is in the international ROM at `0D:5200-5CFF` (16 x 11 tiles, 34 non-empty, one-pixel strokes), pixel-identical to the TCRF image (0 differing pixels). It sits right after the Magic-menu strips and before the "no blank frames" strip at `0D:5D00`. The Japanese ROM has no copy (`tcrf_check/assets/unused/intl_unused_X_0D_5200.png`, `TCRF_CHECKLIST.md` B12).
* **The "SPORADIC VACUUM" lettering (View screen).** BGB draws it in the lower band of the Japanese VIEW menu, and the data are the 36 tiles at `13:54C0-56FF` (§16.11). The core garbles that band.
**Not done by rule:** the 0.9 s of song `0x45` and the prelude beeps of `0x31` were not checked by ear (the song data are fully read; no ear review). **Closed:** TCRF's "Album B hot-spot shows only the exit menu" (C17: `0xD5D8 >= 0x1E` tests exist; nothing further to locate); the five items that had no location (B14, B18, C06, C12, C16, among them "B during a song keeps the music playing") are settled in §16.29.

### 15.4 Reclassified: the hold-A branch of the stamp tool is not dead code (C)

`04:5E4C-5FE1` (254 instructions, the largest "gated, never run" block of §13.4) runs in the placement state of the stamp tool (mode `0x11`, state 4) when **A is held**.

* **The timer.** `0xD641` is loaded with `0xB4` (180) after each stamp or palette close (`04:5A15`, `04:5FE7`). `04:5E3B` decrements it every frame while A is held (`FFA1` bit 0). At 0 it reloads `0x64` (100) and falls into `04:5E4C`.
* **Confirmed with joypad input only** (`tools/jp/stamp_hold_a.py`, `stamp_hold_a2.py`; and again in BGB on both ROMs, §16.6 row 5). The routine first ran 180 frames after the press, then every 100 frames.
* **An involution.** The four stamp work buffers (`0xC000`, `0xC1E0`, `0xC3C0`, `0xC5A0`) change at each firing and are **identical to their original content after two firings**. So the operation is an **involution**, not a 90-degree rotation (a rotation would need four firings).
* **A left-right mirror.** On a real camera, holding A in stamp mode reverses the stamp (a mirror image). That fits the period of 2 and the routine's bit-reversal of every stamp byte (`rl [hl]` / `rr a` chains with the cell order swapped). So it is a **left-right mirror (C for the routine and the period, user observation for the name of the effect)**.
* **Not verified in pixels.** A pixel test of the screenshots (83 pixels differ inside the stamp's box) did not discriminate by itself: the stamp is drawn semi-transparently over the photo, and BGB reproduces the flip at the level of the work buffers, not of the axis.
* Screens and buffers: `roms/jp_rev_a/experiments/stamp_hold/`. The [GameFAQs cheats page](https://gamefaqs.gamespot.com/gameboy/564359-game-boy-camera/cheats) lists the same behaviour (its entry on reversing stamps: hold A with a stamp selected; §16.18).

### 15.5 Reclassified: the hot-spot effect handlers (C) and the "S = wave" claim (C in BGB, §16.8)

The effect dispatcher `03:6543-655A` reads the effect number of the triggered hot spot from `0xD657 + n`, adds 1, and jumps through the 17-entry table at `03:655D`:

* index 0 (effect `FF`, none) = `03:6625`;
* effects 0-7 = `03:6642, 66AF, 66DC, 67D5, 6801, 6838, 68A4, 6901` (eight different handlers: the eight icons of the normal game);
* **effects 8-15 all = `03:6983`**.

**The trigger** is the hit test `03:72CD` (pointer cell `0xD667/0xD668` equal to an enabled hot spot's X/Y cell), reached from state 4 of mode `0x0C` (`03:6435`) when A is pressed. The hit path (`03:6450-645D`) ran **only in forced runs** of v8, so the eight original handlers (about 250 instructions in §13.4, as "table targets") counted as never executed organically.

* **Confirmed in the emulator** (`tools/jp/hotspot_effects.py`). With hot spot 0 armed under the pointer (a WRAM poke of the mirror `0xD643-0xD65C`, then a real A press), every effect 0-7 ran its own handler, and effect 8 ran `03:6983`.
* **What `03:6983` is.** One SCY raster loop (`0xFF42` written per scanline between LY `0x0F` and `0x7F`, eight passes), followed by the reload of the photo into VRAM. It **never tests the effect number**, so the TCRF statement that only the "S" icon produces a wave and the other seven a page flip cannot be read from the code.
* **It is true on the screen** (BGB, both ROMs, §16.8). The effect of a hot spot is the transition to the photo named by its JUMP field: value 7 (the S-shaped icon) is a wave, and values 8-15 all play the same page flip.
* The Game Genie `??FD-199-F76` (JP) patches `03:6D18 ld d,$07` to `0x0F` (checked on the ROM byte). That is what lets the editor reach the eight extra icons.

### 15.6 Asset inventory (all retrieved from the ROM or from the emulator, `tcrf_check/assets/` and `roms/jp_rev_a/experiments/`)

| Set | Files | Notes |
|---|---|---|
| Album B pictures B01-B30 + thumbnails | `albumB/` (`albumB_all.png`) | `0xDA000 + i × 0x1000`; B17 Judge, B19 Tamanoripu, B22-B24 Pokémon, B25-B30 CoroCoro |
| Wild frames 01-08 | `wild_frames/` | `0xC4000 + i × 0x1800`, 384 tiles, **20 tiles wide** |
| Frames No.01-18 | `frames/` | chooser of mode `0x09` state 9 |
| Stamps | `stamps/` (17 category sheets, palette captures), `stamps_rom/` (20 Pokémon at `2C:6000 + n × 0x190`; 10 CoroCoro at `2B:4000 + n × 0x1E0`) | CoroCoro stamps are in bank `2B` |
| Static screens | `screens/` (68 composed screens, `INDEX.csv`, 3 contact sheets) | from the copy-call catalogue of §4 |
| Hot-spot effect icons | `hotspot/` (15 icons, one per picker value 0-14: ROM `1C:5760 + 64 × value`, 2 × 2 tiles of 16 B; value 15 has no icon) | the same bytes in the international ROM; sheet with the OFF icon: `us_jp_compare/hotspot_16_effect_icons.png` |
| Japanese / international side by side (BGB) | `us_jp_compare/` (8 sheets, `effects_jp_vs_us_pixel_equality.json`) | SHOW menu, hot-spot editor and picker, effects 0-15 with a JUMP target, the 20 Pokémon stamps, the stamp chooser pages (§16.8, §16.9) |
| Funtography flowcharts walked in BGB | `guide_walk/` (5 chart sheets, `guide_nodes_verdict.json`, `guide_walk_results.json`) | §16.11 |
| Unused graphics located | `unused/located_items.png` | §15.3 |
| Screenshots (credits, CoroCoro screen, wild frames, album, SGB border, stamps) | `shots/` | |
| Confirmation runs | `stamp_hold/`, `hotspot_effects/` | §15.4, §15.5 |

### 15.7 Screens matched to the main-menu items (I, new names)

The lower page of the main menu has four items; the table at `07:7804 + item` sends them to modes `0x04, 0x06, 0x03, 0x05` (items 3, 4, 5, 6). The labels shown next to the cursor in the atlas screenshots (`00:04-00:07`) are, in order, **らくがき, つうしん, とくしゅ, へんしゅう**, and the four target modes show screens that fit those labels: `0x04` carries the caption スタンプ (tool pick of the doodle menu), `0x06` is the "ACCESS" screen with プリント / こうかん (print / exchange) bubbles, `0x03` offers ピクトリップ and ごうせい (hot-spot and compose), `0x05` offers アルバム and アニメーション. Four-for-four consistency was good evidence for the mapping; the cursor-order assumption is now **confirmed (C)** by the international screens (DOODLE, LINK, SPECIAL, EDIT) and by the guide's *Studio Menu* (§16.2). Mode `0x02` (two choices みる / どみーる, over an animated background) is the VIEW menu: ALBUM / SHOW (§16.2).

### 15.8 Caveats

* **BGB.** When this section was written BGB was not available; it was used afterwards (§16.6) for the credits gate, the CoroCoro tag, the Pokémon pages, the hold-A flip (both ROMs), the hot-spot effects, the link exchange and the gender bits, all by demo replay and state comparison. **Not done:** BGB's debugger breakpoints (`BGB_TEST_SHEET.md` keeps the list) and its printer core.
* The core renders two things wrongly although the ROM data are clean: the second stamp slot of category 2 (VRAM `0x8510`) and the bottom band of the View screen (BGB draws both correctly: **use BGB for any screenshot or asset comparison**). The VRAM census may therefore miss or invent a few candidates.
* The two confirmation runs poke the hot-spot mirror in WRAM (the key press is real); the hold-A run is joypad only.
