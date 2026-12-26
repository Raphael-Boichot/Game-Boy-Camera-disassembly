[README](../README.md) · [Section index](index.md)

## 8. Boot procedure, the factory calibration and the fast calibration sanity check

The two hidden boot screens are named the **factory calibration** (every button held, or a blank calibration record) and the **fast calibration sanity check** (every button except B). These names are used throughout this repository (labels `Cam_FactoryCalibration` and `Cam_CalibSanityCheck`).

**Confirmed, fully traced.** During normal boot, bank 0x0A's `Cam_BootSelfTest_Entry` (`0x6A52`) is
called unconditionally (far-call from bank 0x000's init sequence) with interrupts briefly disabled.
It:

1. Reads the **held** buttons (`0xffa1`, not newly-pressed — this has to be held *through* power-on).
2. If held buttons `== 0xFD` (everything **except B**) → the **fast calibration sanity check** (`Cam_CalibSanityCheck`, `0A:6A7B`, below).
3. Else if held buttons `== 0xFF` (literally everything) → the **factory calibration** (`Cam_FactoryCalibration`, `0A:6B73`, below). BGB's demo input `0xFF` is read as no key (`0xFFA1` = 0), so BGB cannot enter it from the keys; the core does (C): every key held at power-on (`0xFFA1` = `0xFF`) runs `Cam_FactoryCalibration` (163 captures with the sensor model, lens covered), and every key but B (`0xFFA1` = `0xFD`) runs the fast sanity check `0A:6A7B` (163 captures, no SRAM write).
4. Else (normal boot): calls two far stubs of bank 0x0A, `0A:7D04` (`Cam_FarStub_ValidityCheck`; it is a `call $45C9` = `Cam_Calib_ValidityCheck`, which loads the SRAM calibration vector and then runs `Cam_Calib_Loader` → `Cam_Calib_BootMeasureSeq` → the gain probe `Cam_ExposureBandSelect`) and `0A:7D10` (`Cam_FarStub_LiveInit`; `call $50AA` = `Cam_LiveInit`, which runs the gain probe again and loads the first live registers). **They are not "pings": the first one measures**, with 58 register loads on a real camera's sensor bus (§18.4). It returns nonzero (`0xFF`) only when both SRAM copies of the calibration vector are twelve `0xAA`; then the boot goes to the factory calibration as well. So the factory calibration is reached by holding every key or by a blank calibration record, **not** by a sensor that does not answer, and **not** on an ordinary boot with a valid record.

![The two hidden boot screens: the factory calibration (during, done; BGB) and the fast calibration sanity check (OK, NG; core with the sensor model), with the button combinations](../roms/jp_rev_a/experiments/secret/secret_calibration_screens.png)

*Left BGB, right the core with the sensor model* (C; `roms/jp_rev_a/experiments/secret/`, composed by `tools/jp/secret_screens_pair.py`). The BGB captures of the check are the `calib_sanity_check_*_bgb.bmp` of the same folder (`tools/jp/calib_screens_capture.py`, synthetic saves). Left, the factory calibration, opened through a blank record (BGB reads a demo byte of `0xFF` as no key, so the every-button way in cannot be replayed; both reach `0A:6B73`): STORE / PLEASE WAIT during the measurement, STORE / END when it is done. Right, the fast calibration sanity check, with the demo byte `0xFD` held through the boot: **OK** with a blank record, **NG** with the intense-light record of camera `CE10245109` (§18.13). BGB has no sensor model; its readings are always `0x0B`, so there the verdict depends on the save alone. The verdict comes after about 3,900 frames (the 537 captures of the measurement). The international ROM has the same code at the same addresses (bank `0x0A`, §1.5).

### The factory calibration (every button, or a blank record)

`Cam_FactoryCalibration` (`0A:6B73`) loads the font of bank `0x24` (`0x57E0`) and the tile map `Map_25_5AC0_Cam_FactoryCalibration` (STORE / PLEASE WAIT), plays `MUSIC_JINGLE`, and calls `Cam_FullCalibration` (`0A:4947`, via the stub `0A:7D0A`): 12 offset searches (`Cam_FactoryMeasure1`), 12 threshold scans (`Cam_FactoryMeasure2`), then `Cam_CommitVectorToSRAM` writes the 12-byte vector and its checksum to both copies (`0x04FF2` and `0x11FF2`, §6, §18.5). It then writes the row `Map_25_5D00_Cam_FactoryCalibration` (END) over PLEASE WAIT, plays song `0x3F` (`MUSIC_RUN_RACE`, the music of the RUN! RUN! RUN! race), and stops on a `jr` loop (`Cam_FactoryCalibration_EndLoop`, `0A:6BDB`) until the power is cycled. It does **not** write the two tolerance bytes `0x04FF0-0x04FF1` (`0xAFF0-0xAFF1`): after a calibration from a blank save they stay `0xAA`, while retail saves hold `1B 13` (§18.13). The light during the calibration matters: in the dark the vector is normal; under a strong or changing light the stored references are far apart and the auto-exposure jitters at its register-set switches afterwards (§18.13).

**What the sensor sees (C, code).** None of these captures is dithered: the boot and calibration loops fill the whole matrix `0xA006-0xA035` with one flat value (§7), so each capture is a binarized image, and only 12 pixels of it are read (`Cam_PixelTestHelper`, in the hidden lines above the photo, §18.3). The flat value is `0x80` for the gain probe and for the 12 offset searches of part 1; in the 12 threshold scans of part 2 it starts at `0x80` and moves by one per capture until 8 / 9 of the 12 pixels flip, and that midpoint is the stored vector byte; the five offset searches of every ordinary boot use the five register-set references of the vector (§18.4, §18.15). The prototype's source shows the same idea in an earlier form (§18.14, §19.9): `GET_OFFSET` fills the matrix with one value ("threshold `0x55` (1 V)", `0x80` in the version it runs) and lowers the offset until `CHECK_BLACK` finds every pixel of a probe tile in the middle of the picture black ("dots" in those comments are black pixels); the retail code keeps the flat threshold and the black-pixel test but probes 12 hidden pixels (9 of 12), searches in 8 captures and stores one reference per register set.

### The fast calibration sanity check (every button except B)

Hold **A+Select+Start+Right+Left+Up+Down** (everything except B) while powering on. `Cam_CalibSanityCheck` (`0A:6A7B`):

1. Loads the same font and the tile map `Map_25_5840_Cam_CalibSanityCheck`: a frame with CHECK at the top, PLEASE WAIT, and two rows labelled **GAIN8** and **GAINA** (gain index 8 and gain index `0xA` = 10: slot 10 and slot 11 of the vector, the two highest-gain references).
2. Prints four stored bytes of RAM bank 2 in hex (`Cam_CalibSanityCheck_HexDigitWrite`): the **tolerance bytes** `0xAFF0` and `0xAFF1` (flat `0x04FF0-0x04FF1`) at the top right, one above the other; the **stored** slot 10 `0xAFFC` after GAIN8 and the stored slot 11 `0xAFFD` after GAINA.
3. Plays `MUSIC_JINGLE` and runs `Cam_CalibSanityCheck_Measure` (`0A:455A`, via `Cam_FarStub_CalibSanityCheck` `0A:7CE0`): the same `Cam_FactoryMeasure1` and `Cam_FactoryMeasure2` as the factory calibration (the same 172-row bus pattern, 537 captures in BGB), so a new 12-byte vector in WRAM, but **no `Cam_CommitVectorToSRAM`: the save is not changed**. It compares only the new slot 10 (`0xD5BF`) with `0xAFFC` and the new slot 11 (`0xD5C0`) with `0xAFFD`: for each, the absolute difference goes to `0xFF8E` / `0xFF90` and a sign tile to `0xFF8D` / `0xFF8F` (`0x24` = "+" when the stored value is larger or equal, `0x25` otherwise). The test passes when difference 10 ≤ `0xAFF0` **and** difference 11 ≤ `0xAFF1` (`hCalibSanityPassFlag` `0xFF91` = 0).
4. Prints, on each GAIN row, the new value, the sign and the difference (`Cam_CalibSanityCheck_ByteToTiles`), then replaces PLEASE WAIT with **OK** (`Map_25_5A80_Cam_CalibSanityCheck_OkRow`, song `0x16` `MUSIC_CALIB_SANITY_OK`) or **NG** (`Map_25_5AA0_Cam_CalibSanityCheck_NgRow`, song `0x29` `MUSIC_TOTAKA_TUNE`, the tune that the "no blank frames" screen asks for one time in three: §16.20), and **spins forever** (`jr` at `0A:6B54`): only a power cycle leaves it.

So it is a **sanity check of the stored calibration**: the sensor measured now, in the current light, must give the two highest-gain references within the tolerances written in the save. Made in the dark, the lens covered, like the factory calibration (C, the experiments of §18.13); the boot's offset search, by contrast, runs in the player's light (§19.12). **I:** a production-line check: slots 10 and 11 react most to light and to a faulty sensor. It sees only 2 of the 12 references, so a vector spoiled only in slots 0-9 would pass, and it is not faster to run than the factory calibration (it makes the same measurement); what it saves is the write.

**What it would say with the three calibrations of `CE10245109`** (§18.13; from the code, I for the readings of a real sensor): with the tolerance bytes those saves hold (`AA AA`, 170), a difference fails only beyond 170, so a dark reading (new slot 10 / 11 about `0x67` / `0x68`) passes for all three records; it fails only for readings far from the stored ones (BGB's `0x0B` against the intense-light `0xBD` / `0xB3`: 178 and 168, NG on slot 10, the screenshot above). With the retail tolerances `1B 13` (27, 19):

| stored record (slot 10 / 11) | check run in the dark (new ≈ `0x67` / `0x68`) | check run in the same strong light |
|---|---|---|
| dark (`67 68`) | OK (a few units) | probably NG |
| intense light (`BD B3`) | **NG** (86 > 27, 75 > 19) | probably OK |
| varying light (`BC B3`) | **NG** (85, 75) | probably OK |

**With a factory-fresh save, in the core (C for the bytes and the rule, I for the sensor model's readings; `tools/jp/calib_screens_core.py`, the README figure).** A factory-fresh save as it is (tolerance `1B 13`, stored GAIN8 / GAINA `78` / `6A`), lens covered: the model reads `7C` / `6A`, differences `-04` / `+00`, **OK**. The same save with the vector of `CE10245109`'s calibration in intense light (stored `BD` / `B3`): differences `+41` / `+49`, beyond `1B` / `13`, **NG**. In light (22 lx at the sensor face, a room at 300 lx under incandescent light) the factory save itself fails: the verdict comes after about 2,600 frames instead of about 875 in the dark, and it is **NG**, which agrees with the check being made lens covered. The sensor model replaces the tests on real cameras.

### Booting damaged saves

**Question.** Can a damaged save stop the Japanese ROM before its title screen?

**Answer (C, BGB).** 6,000 damaged saves were booted. **202 did not reach the title screen at the first power-on, and none was left stuck for good.** These 202 are exactly the saves whose two calibration vectors were both twelve `0xAA`. The ROM takes that for a new camera and runs the factory calibration (above). After a power cycle, all 202 reached the title. No other damage stopped the boot, with right or wrong checksums. All 5,798 other saves also went on to the main menu after Start.

| Damage (500 saves each) | Title at the first power-on | Factory calibration first | Save check, ms | Title after, s |
|---|---:|---:|---:|---:|
| the 128 KB random, no valid checksum | 500 | 0 | 1,313 | 7.7 |
| the 128 KB random, right checksums everywhere | 500 | 0 | 114-115 | 6.5-7.1 |
| the same, the two copies of each block different | 500 | 0 | 114-115 | 6.5 |
| one copy bad, in 1 to 34 blocks | 500 | 0 | 111-141 | 8.4 |
| both copies bad, in 1 to 34 blocks | 500 | 0 | 111-1,415 | 8.4-9.7 |
| `Magic` damaged in both copies, 1 to 33 blocks | 500 | 0 | 111-1,315 | 8.4-9.6 |
| each block in its own state (intact, bad, random with right checksums, copies that differ) | 500 | 0 | 125-589 | 8.4-9.3 |
| 1 to 100,000 single bits flipped | 500 | 0 | 111-1,412 | 7.7-10.0 |
| one run of 16 bytes to 64 KB overwritten | 500 | 0 | 111-751 | 6.5-9.0 |
| the calibration record only | 500 | 0 | 111 | 8.4-9.1 |
| 4 KB pages filled with a pattern | 500 | 0 | 670-1,313 | 7.1-9.5 |
| the save shifted, or its 4 KB pages shuffled | 298 | 202 | 111-1,320 | 6.6-8.4 |
| **Total** | **5,798** | **202** | 111-1,415 | 6.5-10.0 |

* **Why the shifted saves meet it.** The unused end of a photo slot is `0xAA` on a camera that never lost its battery. A shift or a shuffle can bring these bytes to both places of the calibration vector.
* **Wrong checksums do take longer.** The check of a sound save takes 0.11 s. Rebuilding a copy adds little; resetting a block costs more, because a bad photo tag clears the whole slot. The worst case was 1.4 s. The rest of the difference in the last column is the second copyright screen, shown only with the CoroCoro tag (§16.12).
* **Why nothing hangs.** The save check goes once through each block. The boot measurement is bounded too, whatever the vector says: at most three gains are tried, then five offset searches of a limited number of captures (§18.4).

**One late effect: a photo lost at the second power-on (C, code and BGB).** The ROM asks for `Magic` in one copy only, then trusts any copy whose checksum is right. Two changed bits can cancel in both the sum and the XOR. An echo with a damaged `Magic` and a right checksum is then accepted and copied over the bad first copy. The photo is still there after this boot, but no copy has `Magic` any more, so the next boot clears the slot. It happened in 5 of the 6,000 saves, all with 2,342 to 4,903 flipped bits. Two of them were booted twice more, and both lost the photo that way. The same hole exists for the vector, the settings and the owner (§23.8).

**How it was done.** `tools/jp/bgb_boot_fuzz.py` damages a synthetic save (30 photos, no real one) and boots it in BGB at full speed.

* Execution watchpoints log the emulated time of each stage. A run stops as soon as it reaches the main menu or the end of the factory calibration, so a slow boot is never cut short.
* A save counts as stopped only after 120 emulated seconds, twelve times the slowest boot seen. No save came to that limit.
* BGB's sensor picture is fake. The three kinds that change the calibration vector with right checksums (1,500 saves) were therefore booted again in the project's core with the sensor model, at four lights from a covered lens to 10,000 lx. All 6,000 of these boots reached the title.
* Not covered: the Super Game Boy, the other ROMs, and a battery that fails while the camera runs.

One row per save: [`bgb_results.csv`](../roms/jp_rev_a/experiments/boot_fuzz/bgb_results.csv), [`bgb_summary.csv`](../roms/jp_rev_a/experiments/boot_fuzz/bgb_summary.csv) and [`core_sensor_model.csv`](../roms/jp_rev_a/experiments/boot_fuzz/core_sensor_model.csv). Family, index and seed rebuild the same save. The rules of each block are in §23.

### Second hidden combo (Select+Start+Up) — RESOLVED: "erase ALL photos?" shortcut in the *erase* album

**Short answer.** Select+Start+Up is a hidden shortcut that exists **only on the "erase a photo"
album screen** (「どの写真を消しますか？」, *which photo do you want to erase?*). Pressing it there swaps the
message for **「すべての写真を消しますか？」 ("Erase ALL photos?")** and pops up a Yes/No box
(**A はい / B いいえ**). **A** erases every photo in the album (one after another, with a sound and
animation per photo, until the photo count reaches 0); **B** cancels and nothing changes. It is the
"all photos" counterpart of the documented boot-time Start+Select+A, which erases *all save data*
(settings, Game Face, high scores, …) rather than just the photos. It does nothing at boot, nor on
the "どの写真を見ますか？" (view) screen, by construction (see below). The [GameFAQs cheats page](https://gamefaqs.gamespot.com/gameboy/564359-game-boy-camera/cheats) lists both erase shortcuts in its erase-memory entry (Start + Select at power-on; Select, Start and Up in the delete setting); §16.18 reran them in the core and in BGB and ran both copies of the test (states `0F:03` and `0F:02`).

| | |
|---|---|
| Screen (emulator, thumbnails black because of the stand-in MBC, see note) | ![erase picker](../roms/jp_rev_a/captures/erase_picker_album_emulator.png) |
| After Select+Start+Up | ![erase all confirm](../roms/jp_rev_a/captures/erase_all_confirm_emulator.png) |
| Same screen, background layer reconstructed from ROM with real thumbnails from a JP save (Yes/No sprites omitted) | ![reconstructed](../roms/jp_rev_a/captures/erase_all_confirm_reconstructed_bg.png) |

*Capture note:* the two emulator shots come from PyBoy with the cartridge header patched to MBC5 and
the camera self-test call at `0x2EA1` and the sensor busy-wait loops NOP-ed out in the **emulation copy
only** (the ROM in the repo is untouched), because PyBoy has no Pocket-Camera mapper. Album UI logic is
unaffected; photo thumbnails/viewer images come out black. The third image is built offline by
`tools/render_state10.py` from the ROM tiles + a real save.

`0xd561` already holds the photo count (30 in the test save) at the main menu, before any other mode
is visited, and the screen is the *erase* picker, not the view picker.

**How the game is organised (new, needed to read the above).** `0xd5ce` is the *mode*, `0xd5cf` the
*state inside the mode*. Modes are dispatched from a table of 3-byte entries (entry lo, entry hi,
ROM bank) at `0x2F3F` (used by `Mode_Dispatch`, `00:2F39`). Bank 0x004 hosts modes `0x01`, `0x09`, `0x0A`, `0x0F`,
`0x10`, `0x11`, so "bank 0x004" is not one screen. The relevant ones:

| mode | bank:entry | what it is |
|---|---|---|
| `0x0A` | 4:`0x7488` | "どの写真を見ますか？" — view picker (message index `0xd5d6=1`, icon `0xd5d7=2` = みる) |
| `0x09` | 4:`0x683f` | sibling picker, same family |
| **`0x0F`** | 4:`0x4649` (states `Mode0F_State00` to `0E`) | **"どの写真を消しますか？" erase picker** (`0xd5d6=2`, `0xd5d7=0` = けす) and its photo viewer/animation states |

(The full 34-entry mode table is in §2.3.)

**Code path.** In mode `0x0F` the browse loop is local state 2, and state 3
takes over when the hand is on the tabs. Both contain the same test (`Mode0F_State02_Browse` ~`0x4859`,
`Mode0F_State03_OnTab` ~`0x490e`):

```
    ldh a,[$ffa1]       ; buttons HELD this frame
    cp  $4c             ; must be EXACTLY Select(bit2)+Start(bit3)+Up(bit6), nothing else held
    jr  nz, not_combo
    ldh a,[$ffa2]       ; buttons NEWLY pressed this frame
    and $4c             ; at least one of the three must be new (edge, not level)
    jr  z, not_combo
    ld  a,[$d561]       ; photo count
    and a
    ret z               ; no photos -> nothing to erase -> ignore
    ld  a,$03 : call Snd_Sfx1         ; sound $03
    ld  a,$0a : ld [$d5cf],a          ; local state 10 = Mode0F_State0A_EraseAll ($4d1b)
```

It is evaluated only after A, B and the D-pad handlers have declined the frame, so pressing A/B or any
other direction at the same time prevents it. `Mode0F_State0A_EraseAll` (0x4d1b) then:

1. redraws the thumbnails of the current page (`PhotoPicker_LoadPageThumbs`, 8 per page, from SRAM slot+`0x0E00`);
2. loads bank `0x19:0x7560` (0x280 bytes, 40 tiles) to `0x8800` — **the Japanese message strip
   「すべての写真を消しますか？」** (render: `roms/jp_rev_a/captures/erase_all_confirm_reconstructed_bg.png`) — and
   bank `0x19:0x77e0` (0x600 bytes) to `0x8080`, the big **A はい / B いいえ** sprite lettering
   (`Mode0F_DrawEraseAllJitter` jitters these two sprites, OAM templates `0xB4/0xB5`, by ±1 px every other frame);
3. waits: **B** → sound `0x04`, restore the normal strip (`0x0E:0x4500`) and tiles (`0x13:0x5880`), back to
   state 2; **A** → `0xdbcd=1`, `Mode0F_EraseOneAnimated` plays a sound (`0x05`) and an 8-step effect over the 8
   thumbnails, then loops
   `while [$d561] != 0 { far-call bank2:$44FB(photo 0) ; Counters_IncErased }`.
   `bank2:0x44FB` marks one entry of the state vector `0xFF`, rewrites it to SRAM and re-compacts
   (`0x4466`, which also recounts `0xd561`), so the loop terminates when the album is empty.

**Verified in the emulator** (save with 30 photos, mode forced to `0x0F`, state 0): pressing
Select+Start+Up moves `0xd5cf` from 3 to 10 and shows the confirmation; **A** takes `0xd561` from 30 to 0
and the 30-byte state vector at `0xd563` to all `0xFF` in about 2 s; **B** leaves `0xd561=30` and the
vector unchanged.

**Why it "does nothing" on a real camera.** (1) The check exists only in mode `0x0F`'s browse states,
so it is dead at boot, on the main menu, in the camera, and in the view picker. (2) `0xffa1` must equal
exactly `0x4c`. (3) With 0 photos (`0xd561==0`) it silently returns. 

**How the game enters mode `0x0F` (C, BGB; §16.31).** Three routes from the main menu, each with its own writer of `0xD5CE`: STUDIO page (Select) > EDIT (Down, A) > ALBUM (A) writes the mode from the table `03:7D17` (`0x0F` = ALBUM, `0x12` = ANIMATION) at `03:7CD7` and enters at state 0, then 3 (the delete grid); VIEW > ALBUM > the photo menu > Down (DELETE page, mode `0x0A` state 8) > A writes `0x0F` at `04:7ACA` and enters at state 5, then 6 (the DELETE?? YES / NO confirm); SHOOT menu > CHECK > photo > Down (mode `0x09` state 6) > A writes it at `04:6D2A`, the same entry. The two `ld a,$0F` writes (`04:6D28`, `04:7AC8`) follow an A = yes answer to the sliding Yes / No dialog of the photo menu and carry the photo index (`0xD5ED` / `0xD5EE`) into `0xD5D8`; the EDIT route chooses the photo in the grid.

---
