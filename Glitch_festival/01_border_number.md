# 01 — Border number out of range (photo tag byte `F54`)

Work in progress. Evidence tags as in `CONTRIBUTING.md`: **C** = code-traced, run in BGB or in the core (the sentence says which), **I** = inferred, **?** = not checked.

## The byte

Every photo slot (4 KB, slot n at flat SRAM `$2000 + (n-1)·$1000`) holds its border number at tag offset `F54`, echoed at `FB0`
(`docs/03_sram_map.md` §3.3). Both tag copies carry `Magic` and a checksum (length `$5A`); `tools/glitch_save.py` rewrites the byte in both
copies and re-signs them, so the ROM accepts the save (C, BGB: every run below ends on the expected screen, none on the format screen).

## Why the ROM trusts it (C, code, Japanese Rev A)

* `Photo_LoadBorder_Far` (`02:4E31`) range-checks the **photo index** (`cp $1E`), never the border byte: it copies `F54` to
  `wBorderNumber` (`$D7C1`) as it is.
* `Border_SrcTbl` (`08:511F`) has **19 records** of 6 bytes, `{tiles lo, hi, bank; map lo, hi, bank}`: `$00-$11` are the 18 borders of the
  FRAME picker, `$12` is the Album B stock frame.
* The four readers (`Border_LoadMap_LcdOff` `08:5037`, `Border_LoadMap_Safe` `08:507F`, `Border_LoadMapRect` `08:50C7`,
  `Border_FillPrintSource` `08:50F6`) compute the offset as `sla a; ld c,a; sla a; add c` on 8 bits: **offset = 6·n mod 256**.
  So `n` and `n + $80` read the same record, and from `$13` on the record is read from the code that follows the table
  (`WildFramePicker_Far`, `08:5191`); `$2B-$7F` wrap into the table again at an offset that is not a multiple of 6, which
  mixes the address of one border with the bank of another.
* Each loader copies `$600` bytes from the fake `{bank:addr}` to tiles `$8900-$8EFF` and builds the map from the second fake pointer, at
  fixed destinations and sizes. `tools/border_pointers.py` decodes the record of every value
  (`results/border_number/pointers_jp.csv`): some sources are ROM, others WRAM (`$13`: tiles from `$D0FA`), VRAM, SRAM/camera
  registers or I/O, so a few pictures depend on the RAM contents at that moment (I).
* The FRAME picker (`BorderPicker_ReadKeys`, `08:4F45`): Left decrements and turns a negative value into `$11`; Right increments
  and wraps only on `== $12`. The number shown is `n + 1` in decimal, drawn as two digit tiles `$28 + digit`
  (`BorderPicker_DrawNumber`, `08:4F12`), with no limit on the tens digit.

## What BGB shows (C, BGB; synthetic 30-photo save, no real photo)

Setup: `tools/jp/make_synthetic_unlocked_save.py` (30 photos, core sensor), then `tools/run_border.py` writes the value into all 30 slots
and replays a key path. Screens: FRAME picker (`V A A A A R A`, ends in `0A:0B`) and delete confirmation (`V A A A A D A`, `0F:06`).

| Value | FRAME picker | Delete screen |
|---|---|---|
| `$00-$11` | the 18 real borders, No. 01-18 | same borders |
| `$12` | the **"アルバム B" frame**, shown as **No. 19** on an ordinary A-album photo (`jp_11_vs_12_album_b_frame.png`) | idem |
| `$13-$62` | garbage frames **No. 20-99** (tiles = ROM / RAM bytes read as graphics) | the photo in the same garbage frame |
| `$63-$76` | tens digit ≥ 10 draws a blank: shows "No. 0"-"No. 9" with the arrow pushed aside | garbage frame |
| `$77-$7F` | tens digit ≥ 12 reaches the フレーム title tiles: pieces of "レム" and "No." pasted into the number | garbage frame |
| `$80` | offset 0: the real **Pocket Camera border** with a nonsense number | real border |
| `$92` | offset = record 18: the Album B frame again | idem |
| `$FF` | "No. 00" (n + 1 = 0 on 8 bits) | garbage frame |

Sweep: `$13-$7F` and `$80, $92, $93, $9C, $C7, $E3, $FE, $FF` on both screens (234 runs) + `$11, $12` (4 runs): **no crash, no hang**;
every run ended on the expected mode:state with the CPU in the V-Blank wait (`PC = $0040`). Contact sheets:
`sweep_jp_frame_picker.png`, `sweep_jp_delete_screen.png`, the first check `first_check_jp_00_vs_13.png`.

**International ROM** (`gbcam_us.gb`, table at `08:5169`, same save; 228 runs on `$11-$7F, $80, $92, $FF`): same behaviour, no crash
(`sweep_us_frame_picker.png`, `sweep_us_delete_screen.png`). `$12` is the "B album" frame, `$80` the Nintendo / GAME BOY border, and the
tens digits past 9 pull in pieces of the "wild" lettering. Raw end states: `sweep_jp_results.json`, `sweep_us_results.json`.

**Gold ROM** (`gbcam_gold.gb`, table also at `08:5169`, same save; 228 runs, same values): no crash either
(`sweep_gold_frame_picker.png`, `sweep_gold_delete_screen.png`, `sweep_gold_results.json`). 174 of the 228 screenshots are pixel-identical
to the international ones; **54 differ** (garbage frames such as `$16`, `$1A`, `$44`, `$56-$5E`), because several fake pointers land in data
that the Gold build changed. Fake records of the three builds: `pointers_jp.csv`, `pointers_us.csv`, `pointers_gold.csv`.

**Slide show:** draws no border at all (same picture for `$00` and `$13`), so it does not show this glitch (C, BGB).

## Spreading in normal play (I: from the code, not run yet)

Once one photo holds `$12`, the FRAME picker shows No. 19, and **Right** goes to `$13` (the wrap test is `== $12`): Right then walks
through No. 20 … 255 and wraps to 0, all by hand. Saving the picker (`Mode09_State0A_FrameSave` → `Photo_StoreBorder_Far` `02:48F7`)
writes the garbage value back to SRAM with valid checksums, so the glitch survives power-off and travels to another camera with the photo
(the tag is sent by the link exchange, §14).

## Printing (C, core; BGB link stalled)

Path: album, photo 1, PRINT (Up), preview `1C:03`, A. In BGB the printer link (`tools/print_border.py`, the project's
`bgb_printer.py` helper) **stalled after the handshake** in this sandbox (version + one status packet, then BGB closed the socket), with
`-headless` or `-hf`, with or without `PRN_SYNC3_PERIOD`, and the project's own `tools/jp/bgb_print_options.py border2` stalled the same
way; so the print was run in the core (`tools/print_border_core.py`: real-trace printer model, the bytes the printer received
decoded by `bgb_printer.Printer`). Result for `$00`, `$13`, `$7C`: **it just prints**. Each run sends 6,114 bytes / 35 packets, one
page, and returns to the preview `1C:03`. `$00` prints the Pocket Camera border, `$13` a repeated garbage pattern (not the same picture as
on screen: the print builds its frame from `wPrintSrcTable` / `wPrintSrcTable2`, filled by `Border_FillPrintSource`), `$7C` an empty
white frame (`print_core_jp_00_13_7C.png`, `print_core_XX.json`). No crash. Per the owner (2026-11-29), no further print tests.

## Wild frames (C, code: no SRAM path)

The wild-frame number is WRAM only: `wPageIndex8` (`$D5FF`) is zeroed at boot and written only by the wild-frame picker
(`WildFramePicker_SlideLeft/Right`, `08:5315` / `08:5365`), which wraps it inside 6 pages, or 8 when `wCoroFlag` (`$D582`) = 1.
`wCoroFlag` is set from the CoroCoro tag in SRAM (`Title_CheckCoroTag`, `Mode19_State00` `08:72B9`) but only ever holds 0 or 1.
So no save can push a wild frame out of range; the only SRAM lever is 6 vs 8 pages. The wild frames' own data
(`WildFrame_PageSrcTbl`, `WildFrame_LoadForPrintScreen` `08:543C`) share the same unchecked pattern, so an out-of-range page would
read the same kind of garbage, but only a WRAM poke can reach that (not done: outside "glitches from SRAM").

## Not done

* Hello Kitty and the prototype: not checked.
* The animation border `wAnimBorder` (settings byte `$1060`, read by `Mode12_State22_BorderPickerReturn` `03:528D`): next candidate.
* Values `$81-$FF` other than those listed were not run (same records as `n - $80`; only the number differs).
