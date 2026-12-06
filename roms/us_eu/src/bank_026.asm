; Game Boy Camera (USA, Europe), bank $26. Written by tools/make_source.py from roms/us_eu/gbcam_us.sym and the tables of
; roms/us_eu/disasm/ (mgbdis + tools/sym_fix.py). The comment of a label is its tag (C / I / ?) and note; `; $XXXX` is the ROM address.


SECTION "ROM Bank $026", ROMX[$4000], BANK[$26]


; ================================================================================================================
; Gfx_26_4000_CreditsGirlFrame06
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 80 tiles (1280 bytes, INCBIN)
; Shown on: mode $08 state $16 (USER - credits scroll)
; Listed in: Credits_ScrollFrameTbl
; ================================================================================================================
; C: frame 6 of the staff-roll dancer (a dancing girl, not identified): {lo,hi,bank,duration} table 09:509C (13
; records, 12 frames each), 0x500 bytes copied alternately to $8000 / $8500 by Mode08_State15_CreditsScroll
Gfx_26_4000_CreditsGirlFrame06::
    INCBIN "data/bank_26/Gfx_26_4000_CreditsGirlFrame06.2bpp" ; $4000, 1280 bytes

; ================================================================================================================
; Map_26_4500_Unused_IconFrame
; -- cross-references, generated from the code --
; Data: tile map, 28 rows of 32 (896 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: 18-row map: 16x14 photo-area ramp (00-8F, 00-4F) with icon columns and icon blocks in rows 14-17, then $FF fill;
; no copy site and no table entry reaches it (README 16.25); L3 unref: no routine of this build names it; evidence I
; (2026-11-02): the Japanese label Map_26_4500_Unused_IconFrame (26:4500) ...
Map_26_4500_Unused_IconFrame::
    INCBIN "data/bank_26/Map_26_4500_Unused_IconFrame.tilemap" ; $4500, 896 bytes

; ================================================================================================================
; Gfx_26_4880_Mode1A_State03_Browse
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 64 tiles (1024 bytes, INCBIN)
; Copied by: Mode1A_State03_Browse (to $8b00, $0400 bytes)
; Shown on: mode $1A state $03 (Select photo / edit the five hot spots - browse)
; ================================================================================================================
; C: far pointer loaded by Mode1A_State03_Browse (ld a,BANK; ld hl,ADDR; call banked copy/far call); length 1024 from
; the nearby ld bc. L3 pass 2026-10-26: read in BGB in 2 replay(s) of the organic corpus, modes 1A
; (roms/jp_rev_a/experiments/l3_names/); C: the bytes changed but Mode1A_State03_Browse ...
Gfx_26_4880_Mode1A_State03_Browse::
    INCBIN "data/bank_26/Gfx_26_4880_Mode1A_State03_Browse.2bpp" ; $4880, 1024 bytes

; ================================================================================================================
; Map_26_4C80_ResultScreen_Substate0_Init
; -- cross-references, generated from the code --
; Data: tile map, 18 rows of 32 (576 bytes, INCBIN)
; Copied by: ResultScreen_Substate0_Init (to $9800, $0240 bytes)
; ================================================================================================================
; C: copied to VRAM/WRAM by ResultScreen_Substate0_Init (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26:
; read in BGB in 31 replay(s) of the organic corpus, modes 01 14 17 1D (roms/jp_rev_a/experiments/l3_names/)
Map_26_4C80_ResultScreen_Substate0_Init::
    INCBIN "data/bank_26/Map_26_4C80_ResultScreen_Substate0_Init.tilemap" ; $4C80, 576 bytes

; ================================================================================================================
; Map_26_4EC0_Mode08_State00_Init
; -- cross-references, generated from the code --
; Data: tile map, 18 rows of 32 (576 bytes, INCBIN)
; Copied by: Mode08_State00_Init (to $9800, $0240 bytes)
; Shown on: mode $08 state $00 (USER - init)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode08_State00_Init (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: read in BGB
; in 15 replay(s) of the organic corpus, modes 08 (roms/jp_rev_a/experiments/l3_names/); C: the bytes changed but
; Mode08_State00_Init reads them in this build (coverage call site or ...
Map_26_4EC0_Mode08_State00_Init::
    INCBIN "data/bank_26/Map_26_4EC0_Mode08_State00_Init.tilemap" ; $4EC0, 576 bytes

; ================================================================================================================
; Map_26_5100_Link_ShowScreenA
; -- cross-references, generated from the code --
; Data: tile map, 18 rows of 32 (576 bytes, INCBIN)
; Copied by: Link_ShowScreenA (to $9800, $0240 bytes)
; Shown on: mode $0E state $09 (Link-cable exchange - exchange done a), mode $0E state $11 (Link-cable exchange -
;     exchange done b)
; ================================================================================================================
; C: copied to VRAM/WRAM by Link_ShowScreenA (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: no organic run
; reached it (BGB replays, BGB scenarios, core organic runs); C from the code: map loaded by Link_ShowScreenA; L3
; loader: Link_ShowScreenA loads it in this build (listing)
Map_26_5100_Link_ShowScreenA::
    INCBIN "data/bank_26/Map_26_5100_Link_ShowScreenA.tilemap" ; $5100, 576 bytes

; ================================================================================================================
; Map_26_5340_Mode02_State00_Init
; -- cross-references, generated from the code --
; Data: tile map, 2 rows of 32 (64 bytes, INCBIN)
; Copied by: Mode02_State00_Init (to $9800, $02c0 bytes)
; Shown on: mode $02 state $00 (VIEW menu - init)
; ================================================================================================================
; C: far pointer loaded by Mode02_State00_Init (ld a,BANK; ld hl,ADDR; call banked copy/far call); length 704 from the
; nearby ld bc. L3 pass 2026-10-26: read in BGB in 35 replay(s) of the organic corpus, modes 02
; (roms/jp_rev_a/experiments/l3_names/); C: the bytes changed but Mode02_State00_Init reads ...
Map_26_5340_Mode02_State00_Init::
    INCBIN "data/bank_26/Map_26_5340_Mode02_State00_Init.tilemap" ; $5340, 64 bytes

; ================================================================================================================
; Src_26_5380_ViewMenu_AnimateBackground_0
; -- cross-references, generated from the code --
; Data: binary (512 bytes, INCBIN)
; Shown on: mode $02 state $01 (VIEW menu - choose)
; Listed in: ViewMenu_AnimateBackground_Map5368
; ================================================================================================================
; C: target 0 of the {lo,hi,bank} table 07:53A6; extent not known: runs to the next pointer or asset. L3 pass
; 2026-10-26: read in BGB in 35 replay(s) of the organic corpus, modes 02 (roms/jp_rev_a/experiments/l3_names/); L3
; entry: entry 0 of the pointer table ViewMenu_AnimateBackground_Map5368 here; the ...
Src_26_5380_ViewMenu_AnimateBackground_0::
    INCBIN "data/bank_26/Src_26_5380_ViewMenu_AnimateBackground_0.bin" ; $5380, 512 bytes

; ================================================================================================================
; Map_26_5580_Mode1E_State00_Init
; -- cross-references, generated from the code --
; Data: tile map, 18 rows of 32 (576 bytes, INCBIN)
; Copied by: Mode1E_State00_Init (to $9800, $0240 bytes)
; Shown on: mode $1E state $00 (Multi-photo print - init)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode1E_State00_Init (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: read in BGB
; in 36 replay(s) of the organic corpus, modes 02 1E (roms/jp_rev_a/experiments/l3_names/)
Map_26_5580_Mode1E_State00_Init::
    INCBIN "data/bank_26/Map_26_5580_Mode1E_State00_Init.tilemap" ; $5580, 576 bytes

; ================================================================================================================
; Map_26_57C0_MainMenu_LoadBackground
; -- cross-references, generated from the code --
; Data: tile map, 3 rows of 32 (96 bytes, INCBIN)
; Copied by: MainMenu_LoadBackground (to $9800, $0240 bytes)
; Shown on: mode $00 state $00 (Main menu - init)
; ================================================================================================================
; C: copied to VRAM/WRAM by MainMenu_LoadBackground (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: read in
; BGB in 203 replay(s) of the organic corpus, modes 00 (roms/jp_rev_a/experiments/l3_names/); C: the bytes changed but
; MainMenu_LoadBackground reads them in this build (coverage call site ...
Map_26_57C0_MainMenu_LoadBackground::
    INCBIN "data/bank_26/Map_26_57C0_MainMenu_LoadBackground.tilemap" ; $57C0, 96 bytes

; ================================================================================================================
; Src_26_5820_MainMenu_SlideC_Tbl1_0
; -- cross-references, generated from the code --
; Data: binary (480 bytes, INCBIN)
; Shown on: mode $00 state $04 (Main menu - item3 doodle), mode $00 state $05 (Main menu - item4 link), mode $00
;     state $06 (Main menu - item5 special), mode $00 state $07 (Main menu - item6 edit)
; Listed in: MainMenu_SlideC_Tbl1
; ================================================================================================================
; C: target 7 of the {lo,hi,bank} table 07:7CF9. L3 pass 2026-10-26: read in BGB in 203 replay(s) of the organic
; corpus, modes 00 (roms/jp_rev_a/experiments/l3_names/); L3 entry: entry 0 of the pointer table MainMenu_SlideC_Tbl1
; here; the earlier name Src_26_5820_Tbl7CF9_7 numbered it after a Japanese ...
Src_26_5820_MainMenu_SlideC_Tbl1_0::
    INCBIN "data/bank_26/Src_26_5820_MainMenu_SlideC_Tbl1_0.bin" ; $5820, 480 bytes

; ================================================================================================================
; Map_26_5A00_Mode1D_State06_LoadWaitScreen
; -- cross-references, generated from the code --
; Data: tile map, 18 rows of 32 (576 bytes, INCBIN)
; Copied by: Mode1D_State06_LoadWaitScreen (to $9800, $0240 bytes)
; Shown on: mode $1D state $06 (Print job state machine - load wait screen)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode1D_State06_LoadWaitScreen (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26:
; read in BGB in the scenarios err_card_inq80 1D:06, print_batch_1E 1D:06, print_card_1C 1D:06, print_single_1C 1D:06
; (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv); C: the bytes ...
Map_26_5A00_Mode1D_State06_LoadWaitScreen::
    INCBIN "data/bank_26/Map_26_5A00_Mode1D_State06_LoadWaitScreen.tilemap" ; $5A00, 576 bytes

; ================================================================================================================
; Map_26_5C40_CreditsNishimuraDanceMap0
; -- cross-references, generated from the code --
; Data: tile map, 18 rows of 32 (576 bytes, INCBIN)
; Copied by: Mode08_State12_CreditsEntry (to $9800, $0240 bytes)
; Shown on: mode $08 state $12 (USER - credits entry), mode $08 state $18 (USER - credits dancing man)
; Listed in: Credits_NishimuraDanceMapTbl
; ================================================================================================================
; C: map 0 of the dancing man (Kentaro Nishimura) (table 09:517D, 0x240 bytes to $9800), cycled by
; Credits_NextDancingFrame
Map_26_5C40_CreditsNishimuraDanceMap0::
    INCBIN "data/bank_26/Map_26_5C40_CreditsNishimuraDanceMap0.tilemap" ; $5C40, 576 bytes

; ================================================================================================================
; Map_26_5E80_WildFrame_LoadForPrintScreen
; -- cross-references, generated from the code --
; Data: tile map, 18 rows of 32 (576 bytes, INCBIN)
; Copied by: WildFrame_LoadForOptionScreen (to $9840, $0240 bytes), WildFrame_LoadForPrintScreen (to $9840, $0240
;     bytes)
; Shown on: mode $1C state $02 (Print one photo - show print screen), mode $1C state $04 (Print one photo -
;     options menu), mode $1C state $05 (Print one photo - option density)
; ================================================================================================================
; C: copied to VRAM/WRAM by WildFrame_LoadForPrintScreen, WildFrame_LoadForOptionScreen
; (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: read in BGB in 1 replay(s) of the organic corpus, modes
; 1C (roms/jp_rev_a/experiments/l3_names/)
Map_26_5E80_WildFrame_LoadForPrintScreen::
    INCBIN "data/bank_26/Map_26_5E80_WildFrame_LoadForPrintScreen.tilemap" ; $5E80, 576 bytes

; ================================================================================================================
; Map_26_60C0_Mode08_State0C_RecordInit
; -- cross-references, generated from the code --
; Data: tile map, 18 rows of 32 (576 bytes, INCBIN)
; Copied by: Mode08_State0C_RecordInit (to $9800, $0240 bytes)
; Shown on: mode $08 state $0C (USER - record init)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode08_State0C_RecordInit (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: read
; in BGB in 3 replay(s) of the organic corpus, modes 08 (roms/jp_rev_a/experiments/l3_names/); C: the bytes changed
; but Mode08_State0C_RecordInit reads them in this build (coverage call ...
Map_26_60C0_Mode08_State0C_RecordInit::
    INCBIN "data/bank_26/Map_26_60C0_Mode08_State0C_RecordInit.tilemap" ; $60C0, 576 bytes

; ================================================================================================================
; Map_26_6300_Link_ShowScreenB
; -- cross-references, generated from the code --
; Data: tile map, 18 rows of 32 (576 bytes, INCBIN)
; Copied by: Link_ShowScreenB (to $9800, $0240 bytes)
; Shown on: mode $0E state $09 (Link-cable exchange - exchange done a), mode $0E state $11 (Link-cable exchange -
;     exchange done b)
; ================================================================================================================
; C: copied to VRAM/WRAM by Link_ShowScreenB (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: no organic run
; reached it (BGB replays, BGB scenarios, core organic runs); C from the code: map loaded by Link_ShowScreenB
; (07:4B9E); L3 loader: Link_ShowScreenB loads it in this build (listing)
Map_26_6300_Link_ShowScreenB::
    INCBIN "data/bank_26/Map_26_6300_Link_ShowScreenB.tilemap" ; $6300, 576 bytes

; ================================================================================================================
; Map_26_6540_Mode1F_State00_TitleInit
; -- cross-references, generated from the code --
; Data: tile map, 18 rows of 32 (576 bytes, INCBIN)
; Copied by: Mode1F_State00_TitleInit (to $9800, $0240 bytes)
; Shown on: mode $1F state $00 (D.J. - title init)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode1F_State00_TitleInit (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: not
; reached by the 206 BGB replays; read in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz, first read in mode 1F); C: the bytes changed but ...
Map_26_6540_Mode1F_State00_TitleInit::
    INCBIN "data/bank_26/Map_26_6540_Mode1F_State00_TitleInit.tilemap" ; $6540, 576 bytes

; ================================================================================================================
; Map_26_6780_Mode19_State00_CopyrightScreens
; -- cross-references, generated from the code --
; Data: tile map, 18 rows of 32 (576 bytes, INCBIN)
; Copied by: Mode19_State00_CopyrightScreens (to $9800, $0240 bytes)
; Shown on: mode $19 state $00 (Copyright; title scene - copyright screens)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode19_State00_CopyrightScreens (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26:
; read in BGB in 205 replay(s) of the organic corpus, modes 19 (roms/jp_rev_a/experiments/l3_names/)
Map_26_6780_Mode19_State00_CopyrightScreens::
    INCBIN "data/bank_26/Map_26_6780_Mode19_State00_CopyrightScreens.tilemap" ; $6780, 576 bytes

; ================================================================================================================
; Map_26_69C0_Mode21_State0B_ResultSetup
; -- cross-references, generated from the code --
; Data: tile map, 18 rows of 32 (576 bytes, INCBIN)
; Copied by: Mode21_State0B_ResultSetup (to $9800, $0240 bytes)
; Shown on: mode $21 state $0B (RUN! RUN! RUN! - result setup)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode21_State0B_ResultSetup (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: read
; in BGB in the scenarios run_race_fast 21:0B, run_race_result 21:0B, run_race_slow 21:0B
; (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
Map_26_69C0_Mode21_State0B_ResultSetup::
    INCBIN "data/bank_26/Map_26_69C0_Mode21_State0B_ResultSetup.tilemap" ; $69C0, 576 bytes

; ================================================================================================================
; Map_26_6C00_Mode16_State08_StartShoot
; -- cross-references, generated from the code --
; Data: tile map, 18 rows of 32 (576 bytes, INCBIN)
; Copied by: Mode16_State08_StartShoot (to $9800, $0240 bytes)
; Shown on: mode $16 state $08 (SHUTTERBUG menu - start shoot)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode16_State08_StartShoot (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: not
; reached by the 206 BGB replays; read in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz, first read in mode 14)
Map_26_6C00_Mode16_State08_StartShoot::
    INCBIN "data/bank_26/Map_26_6C00_Mode16_State08_StartShoot.tilemap" ; $6C00, 576 bytes

; ================================================================================================================
; Map_26_6E40_Unused_Picture
; -- cross-references, generated from the code --
; Data: tile map, 18 rows of 32 (576 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: full-screen picture map (18 rows of 32, picture in columns 0-19, $A5 filler in 20-31; 245 distinct ids: 4-column
; side strip, 16-column picture and two small blocks DB-F5); no copy site reaches it and no tile block of either ROM
; fits it (tile_seam_search.py against a shuffled-map control: whole map ...
Map_26_6E40_Unused_Picture::
    INCBIN "data/bank_26/Map_26_6E40_Unused_Picture.tilemap" ; $6E40, 576 bytes

; ================================================================================================================
; Map_26_7080_CreditsNishimuraDanceMap2
; -- cross-references, generated from the code --
; Data: tile map, 18 rows of 32 (576 bytes, INCBIN)
; Shown on: mode $08 state $18 (USER - credits dancing man)
; Listed in: Credits_NishimuraDanceMapTbl
; ================================================================================================================
; C: map 2 of the dancing man (Kentaro Nishimura) (table 09:517D, 0x240 bytes to $9800), cycled by
; Credits_NextDancingFrame
Map_26_7080_CreditsNishimuraDanceMap2::
    INCBIN "data/bank_26/Map_26_7080_CreditsNishimuraDanceMap2.tilemap" ; $7080, 576 bytes

; ================================================================================================================
; Map_26_72C0_CreditsNishimuraDanceMap3
; -- cross-references, generated from the code --
; Data: tile map, 18 rows of 32 (576 bytes, INCBIN)
; Shown on: mode $08 state $18 (USER - credits dancing man)
; Listed in: Credits_NishimuraDanceMapTbl
; ================================================================================================================
; C: map 3 of the dancing man (Kentaro Nishimura) (table 09:517D, 0x240 bytes to $9800), cycled by
; Credits_NextDancingFrame
Map_26_72C0_CreditsNishimuraDanceMap3::
    INCBIN "data/bank_26/Map_26_72C0_CreditsNishimuraDanceMap3.tilemap" ; $72C0, 576 bytes

; ================================================================================================================
; Map_26_7500_CreditsNishimuraDanceMap4
; -- cross-references, generated from the code --
; Data: tile map, 18 rows of 32 (576 bytes, INCBIN)
; Shown on: mode $08 state $18 (USER - credits dancing man)
; Listed in: Credits_NishimuraDanceMapTbl
; ================================================================================================================
; C: map 4 of the dancing man (Kentaro Nishimura) (table 09:517D, 0x240 bytes to $9800), cycled by
; Credits_NextDancingFrame
Map_26_7500_CreditsNishimuraDanceMap4::
    INCBIN "data/bank_26/Map_26_7500_CreditsNishimuraDanceMap4.tilemap" ; $7500, 576 bytes

; ================================================================================================================
; Map_26_7740_Parlor_Page2
; -- cross-references, generated from the code --
; Data: tile map, 564 bytes (564 bytes, INCBIN)
; Shown on: mode $01 state $00 (SHOOT parlor - intro), mode $01 state $03 (SHOOT parlor - intro page b), mode $01
;     state $06 (SHOOT parlor - intro page c)
; Listed in: Parlor_PageTbl
; ================================================================================================================
; C: the BG map of parlor page 2: the map pointer of the page-2 record of Parlor_PageTbl (listing: dwb
; Map_26_7740_Parlor_Page2 after the page-1 record), read by Parlor_SpiralWipeIn (401 bytes) and
; ViewMenu_AnimateBackground in the coverage replay
Map_26_7740_Parlor_Page2::
    INCBIN "data/bank_26/Map_26_7740_Parlor_Page2.tilemap" ; $7740, 564 bytes

; ================================================================================================================
; Map_26_7974_Fill
; -- cross-references, generated from the code --
; Data: tile map, 12 bytes (12 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: 12 bytes of $BF right before the map 26:7980 (Mode04_State00_Init); filler of the map rows; nothing in the code
; points to it (no instruction operand with its address after a load of its bank, no table word, no copy whose range
; covers it; 2026-11-02); was Map_26_7974_Mode01_State06; evidence I ...
Map_26_7974_Fill::
    INCBIN "data/bank_26/Map_26_7974_Fill.tilemap" ; $7974, 12 bytes

; ================================================================================================================
; Map_26_7980_Mode04_State00_Init
; -- cross-references, generated from the code --
; Data: tile map, 18 rows of 32 (576 bytes, INCBIN)
; Copied by: Mode04_State00_Init (to $9800, $0240 bytes)
; Shown on: mode $04 state $00 (STAMP / PAINT tool pick - init)
; ================================================================================================================
; C: loaded by Mem_CopyFromBank at 03:7B3D: Map $240 bytes to $9800 (this build's trace)
Map_26_7980_Mode04_State00_Init::
    INCBIN "data/bank_26/Map_26_7980_Mode04_State00_Init.tilemap" ; $7980, 576 bytes

; ================================================================================================================
; Gfx_26_7BC0_Album_LoadNumeralTileB
; Game Boy Camera (international ROM), code not carried from the Japanese layer: Numeral table:
; Album_LoadNumeralTileB (04:7D21) copies 32 bytes from $7E00 + A x 32 (the second digit set of the album); same
; layout as Gfx_0C_7E00_Album_LoadNumeralTile; was Gfx_26_7E20_..._Aux; C: an operand pointing here is paired by
; the port with a Japanese operand pointing to the Japanese block.
; -- cross-references, generated from the code --
; Address taken by: Album_LoadNumeralTileB
; ================================================================================================================
; C: numeral table: Album_LoadNumeralTileB (04:7D21) copies 32 bytes from $7E00 + A x 32 (the second digit set of the
; album); same layout as Gfx_0C_7E00_Album_LoadNumeralTile; was Gfx_26_7E20_..._Aux; C: an operand pointing here is
; paired by the port with a Japanese operand pointing to the Japanese block
Gfx_26_7BC0_Album_LoadNumeralTileB::
    db $ff, $ff, $ff, $00, $ff, $3c, $ff, $7e, $ff, $66, $ff, $66, $ff, $66, $ff, $7e
    db $ff, $7e, $ff, $66, $ff, $66, $ff, $66, $ff, $66, $ff, $66, $ff, $00, $ff, $ff
    db $ff, $ff, $ff, $00, $ff, $7c, $ff, $7e, $ff, $66, $ff, $66, $ff, $66, $ff, $7c
    db $ff, $7c, $ff, $66, $ff, $66, $ff, $66, $ff, $7e, $ff, $7c, $ff, $00, $ff, $ff
    db $ff, $ff, $ff, $00, $ff, $3c, $ff, $7e, $ff, $66, $ff, $66, $ff, $66, $ff, $66
    db $ff, $66, $ff, $66, $ff, $66, $ff, $66, $ff, $7e, $ff, $3c, $ff, $00, $ff, $ff
    db $ff, $ff, $ff, $00, $ff, $1c, $ff, $1c, $ff, $0c, $ff, $0c, $ff, $0c, $ff, $0c
    db $ff, $0c, $ff, $0c, $ff, $0c, $ff, $0c, $ff, $0c, $ff, $0c, $ff, $00, $ff, $ff
    db $ff, $ff, $ff, $00, $ff, $7c, $ff, $7e, $ff, $06, $ff, $06, $ff, $06, $ff, $3e
    db $ff, $7c, $ff, $60, $ff, $60, $ff, $60, $ff, $7e, $ff, $7e, $ff, $00, $ff, $ff
    db $ff, $ff, $ff, $00, $ff, $7c, $ff, $7e, $ff, $06, $ff, $06, $ff, $06, $ff, $7e
    db $ff, $7e, $ff, $06, $ff, $06, $ff, $06, $ff, $7e, $ff, $7c, $ff, $00, $ff, $ff
    db $ff, $ff, $ff, $00, $ff, $66, $ff, $66, $ff, $66, $ff, $66, $ff, $66, $ff, $7e
    db $ff, $3e, $ff, $06, $ff, $06, $ff, $06, $ff, $06, $ff, $06, $ff, $00, $ff, $ff
    db $ff, $ff, $ff, $00, $ff, $3e, $ff, $7e, $ff, $60, $ff, $60, $ff, $60, $ff, $7c
    db $ff, $3e, $ff, $06, $ff, $06, $ff, $06, $ff, $7e, $ff, $7c, $ff, $00, $ff, $ff
    db $ff, $ff, $ff, $00, $ff, $3c, $ff, $7c, $ff, $60, $ff, $60, $ff, $60, $ff, $7c
    db $ff, $7e, $ff, $66, $ff, $66, $ff, $66, $ff, $7e, $ff, $3c, $ff, $00, $ff, $ff
    db $ff, $ff, $ff, $00, $ff, $7e, $ff, $7e, $ff, $06, $ff, $06, $ff, $06, $ff, $0e
    db $ff, $0c, $ff, $0c, $ff, $0c, $ff, $0c, $ff, $0c, $ff, $0c, $ff, $00, $ff, $ff
    db $ff, $ff, $ff, $00, $ff, $3c, $ff, $7e, $ff, $66, $ff, $66, $ff, $66, $ff, $7e
    db $ff, $7e, $ff, $66, $ff, $66, $ff, $66, $ff, $7e, $ff, $3c, $ff, $00, $ff, $ff
    db $ff, $ff, $ff, $00, $ff, $3c, $ff, $7e, $ff, $66, $ff, $66, $ff, $66, $ff, $7e
    db $ff, $3e, $ff, $06, $ff, $06, $ff, $06, $ff, $3e, $ff, $3c, $ff, $00, $ff, $ff

    ; padding
    ds $80, $00


; ================================================================================================================
; Map_26_7DC0_MainMenuAndUserMap
; -- cross-references, generated from the code --
; Data: tile map, 18 rows of 32 (576 bytes, INCBIN)
; Shown on: mode $11 state $03 (STAMP tool - palette), mode $11 state $04 (STAMP tool - place), mode $11 state $08
;     (STAMP tool - save result)
; Listed in: Stamp_CatMapSrcTbl
; ================================================================================================================
; C: $240 B = 18 rows of 32: a BG map read by MainMenu_LoadBackground and Mode08_State00_Init (the USER planet map);
; new in this build
Map_26_7DC0_MainMenuAndUserMap::
    INCBIN "data/bank_26/Map_26_7DC0_MainMenuAndUserMap.tilemap" ; $7DC0, 576 bytes
