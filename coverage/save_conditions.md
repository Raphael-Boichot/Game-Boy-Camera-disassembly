# What a save must hold for each part of the coverage tree

Owner, 2026-11-29: "for the coverage tree, keep the necessary conditions required for a synthetic save in order to not ask me old saves".
The real saves that seeded the first runs (docs §11.9, §13) are the owner's and are not in the repository. Every state of the SRAM that a
part of the code needs is listed here, with the code that tests it and the synthetic save that provides it. The saves are built by
`tools/make_synthetic_seed_saves.py JP.gb INTL.gb OUTDIR` (the game itself writes them, in the project's core with the sensor model),
then by the derivation tools named in the last column; nothing needs a real save. A part of the code that only an old run reached and
none of these saves reaches is a missing condition: it gets a row here and a save in the generator (ROADMAP item 14).

| # | Condition of the SRAM | Code that needs it (docs) | Synthetic save(s) |
|---|---|---|---|
| 1 | battery loss: all `$00`, all `$FF` | the 66 `Magic` blocks rewritten at boot, every block reset (`Sram_ValidateAll_Far` `02:442C`, §3.6) | `_zero`, `_ff` (built into the fuzzer) |
| 2 | dead battery: random bytes everywhere, no valid block | the same resets from random content, the echo comparisons failing both ways (§3.6, §11.9) | `CE10000843` |
| 3 | a new camera, never booted: `$AA` + the calibration record (`1B 13` or `AA AA`) | the first boot: the boot counter `AA` -> `95`, the slots formatted, the owner ID drawn (`Owner_GenerateId_Far` `02:51D0`) | `cond_factory_new_1B13`, `cond_factory_new_AAAA` |
| 4 | no calibration record (all `$AA`) | `Cam_Calib_Loader` finds no vector; the factory calibration's blank input (§6, §8) | `cond_blank_AA` |
| 5 | calibration record, both copies valid and equal | the normal boot (`Cam_Calib_ValidityCheck`, `Cam_Calib_EchoCompare`) | every clean stand-in |
| 6 | primary bad, echo good / echo bad, primary good | one copy rebuilt from the other (`Cam_Calib_RepairPaths`, §3.6) | `cond_calib_primary_bad`, `cond_calib_echo_bad` |
| 7 | both copies valid but different / both bad | the default vector from WRAM, nothing written (§3.6) | `cond_calib_both_differ`, `cond_calib_both_bad`, `CE10251329` (`00 FF` x 7) |
| 8 | the record shifted to `FEA` | the ROM does not read it: the default vector (§3.8, §11.9) | `CE10550742` |
| 9 | tolerance bytes `1B 13`, `AA AA`, `00 00` | the sanity check's verdict and its screen (`Cam_CalibSanityCheck`, §8) | the `1B 13` and `AA AA` stand-ins, `cond_calib_tolerance_00` |
| 10 | the never-written area not `$AA` | nothing in the ROM reads it (§3.4); kept for the partly-lost camera | `CE10866859` |
| 11 | protected blocks (settings, photo vector, owner, the 30 tags): one copy bad, both bad, both good but different | the per-block self-repair (bank 2 `$432F`, §3.6) | `damaged_saves.py` on the set (1,000 copies, flipped bytes in each block and its echo) |
| 12 | album: 0, a few, 20+, 30 photos (full) | SHOOT "no blank frames" (`14:0B`), the album pages, the photo-vector renumbering (§16.2) | 0: `CE10063189`, `CE10517662`, `CE10811537`, `CE10550742`; 1-9: `PC10201702`, `PC10584071`, `CE10251329`, `CE10001819`; 20-30: `CE10785322`, `CE10229233`, `CE10238211`, `PC10696894`, `CE10866859` |
| 13 | a free frame in a full album (one photo deleted) | the shutter's save / cancel (`14:02`) without deleting first | `cond_album_one_deleted` |
| 14 | photos with enabled hot-spots (tag bytes `F36-F53`) | the hot-spot viewer, mode `$0C`, and the effect handlers (`03:655D`, §16.8) | `hs_*` (`make_hotspot_saves.py` on the set: the 9 saves with valid tags, as with the real saves, + 6 condition saves) |
| 15 | the counters at their maximum (`10BB-10CC` = `$99`) and the CoroCoro tag `56 56 53` | Album B's stock pictures (`02:4D05`, 8 conditions), Album B page 4, the CoroCoro items (§3.2, §15) | `unl_*` (`tools/jp/make_unlock_saves.py` on the set) |
| 16 | boot seed at every position of its orbit | the generator draws (owner ID, the title's random choices) | the stand-ins' boot counts: seeds `95`, `6B`, `17`, `6E`, `1D`, `7A`, `35`, `AA` |
| 17 | owner block: default (ID 00000000) and generated | the USER card, the ID on prints (§16.2) | `cond_factory_new_*` (default until the first main menu), every booted stand-in (generated) |
| 18 | the "untouched batch" sharing one owner ID | none in the code (a property of the real units, §11.9) | `CE10063189`, `CE10517662`, `CE10811537`, `PC10584071`, `PC10201702`, `CE10001819` (the same title delay) |

**Not a save condition** (reached by keys from any save above): the owner card's name, birthday and blood type; the Game Face; the slide-show
and animation lists; the stamps and frames; the printer and link screens (the printer stand-in, the link partner); the hidden boot screens
(factory calibration and sanity check: keys held at power-on, §8). **The light** is not in the save either: the fuzzer changes it (`'L'`
actions, lens covered to direct sun), and the sensor scenarios of item 14 run each of these saves at every light of the ladder.

**Hello Kitty** (`tools/kitty_sram_saves.py --save-dir`, its docstring says what each session does; then `tools/make_synthetic_saves_kitty_proto.py`): its camera code and its
calibration record are the Japanese ones (bank `$04`, the record at `$04FF0`, the echo at `$11FF2`), so rows 3-9 hold for it with the same
condition saves, built on its own two-photo save; its own states:

| # | Condition of the SRAM | Code that needs it | Synthetic save(s) |
|---|---|---|---|
| K1 | cleared RAM (all `$00`): the boot formats it (`Sram_Format`, the four signed blocks) | the first boot, the empty album | `formatted` (`nokitts`) |
| K2 | every byte `$AA` (a factory-fresh RAM): the boot finds no Magic and signs every block again | the same from `$AA` | `factory` |
| K3 | two photos taken and kept | the album, the exchange, the puzzle's photo pick | `two_photos` |
| K4 | 999,999 Kitts (`$100A-$100C`) | the puzzle and the games that cost Kitts | `puzzle_kitts` (`kitts`) |
| K5' | the erase-the-save prompt (Select + Start at power-on) answered B / A: kept, or `Sram_Format` (it writes `1B 13` at `$AFF0` of bank 2) | the prompt and the erase | `kept`, `erased` |
| K5 | the calibration record in each state of rows 3-9 | the boot's vector checks and repairs, the sanity check | `cond_calibrated`, `cond_calib_*`, `cond_factory_new_1B13` |

**The prototype** has no calibration record and no protected blocks: the only state its code tests is the picture store its MOVIE TEST
writes (`tools/make_synthetic_saves_kitty_proto.py`): an empty SRAM (`_zero`, `blank_AA`), one picture (`proto_one`), six (`proto_six`).
