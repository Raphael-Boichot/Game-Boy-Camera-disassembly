; Pocket Camera (Japan) (Rev A), bank $27. Written by tools/make_source.py from roms/jp_rev_a/pocketcamera_jp.sym and the tables of
; roms/jp_rev_a/disasm/ (mgbdis + tools/sym_fix.py). The comment of a label is its tag (C / I / ?) and note; `; $XXXX` is the ROM address.


SECTION "ROM Bank $027", ROMX[$4000], BANK[$27]


; ================================================================================================================
; Gfx_27_4000_CreditsNishimuraDanceFrame02
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 71 tiles (1136 bytes, INCBIN)
; Shown on: mode $08 state $17 (USER - credits dancing man)
; Listed in: Credits_NishimuraDanceFrameTbl
; ================================================================================================================
; C: frame 2 of the dancing man (Kentaro Nishimura, credited CORDINATOR (sic) and SOUND COMPOSER; the "Miyamoto"
; attribution found on the web is an error: owner) of the short credits: {lo,hi,bank,duration} table 09:5145 (4
; records, 8 frames each), 0x470 bytes copied to $9000 by ...
Gfx_27_4000_CreditsNishimuraDanceFrame02::
    INCBIN "data/bank_27/Gfx_27_4000_CreditsNishimuraDanceFrame02.2bpp" ; $4000, 1136 bytes

; ================================================================================================================
; Map_27_4470_Mode0D_State06_PlayInit
; -- cross-references, generated from the code --
; Data: tile map, 2 bytes (2 bytes, INCBIN)
; Copied by: Album_LoadBorderScreen (to $9800, $02c0 bytes), Album_LoadSliderScreen (to $9800, $02c0 bytes),
;     Album_ShowPageScreen (to $9800, $02c0 bytes), Album_ShowPageScreenB (to $9800, $02c0 bytes),
;     Mode0A_State03_SliderBrowse (to $9800, $02c0 bytes), Mode0D_State06_PlayInit (to $9800, $02c0 bytes)
; Shown on: mode $09 state $01 (Album viewer with the edit pages - slider browse), mode $09 state $02 (Album
;     viewer with the edit pages - photo arrows), mode $0A state $03 (VIEW album - slider browse), mode $0A state
;     $04 (VIEW album - photo arrows), mode $0D state $06 (Slide-show hub; options and auto-play viewer - play
;     init)
; ================================================================================================================
; C: copied to VRAM/WRAM by Album_ShowPageScreen, Album_ShowPageScreenB, Mode0A_State03_SliderBrowse,
; Album_LoadSliderScreen, Album_LoadBorderScreen, Mode0D_State06_PlayInit (roms/jp_rev_a/assets/catalog_jp.csv). L3
; pass 2026-10-26: read in BGB in 71 replay(s) of the organic corpus, modes 09 0A ...
Map_27_4470_Mode0D_State06_PlayInit::
    INCBIN "data/bank_27/Map_27_4470_Mode0D_State06_PlayInit.tilemap" ; $4470, 2 bytes

; ================================================================================================================
; Map_27_4472_Mode1C_DrawOptionScreen
; -- cross-references, generated from the code --
; Data: tile map, 2 rows of 32 (64 bytes, INCBIN)
; Copied by: Mode1C_DrawOptionScreen (to $9800, $02c0 bytes), Mode1C_DrawPrintScreen (to $9800, $02c0 bytes)
; Shown on: mode $1C state $03 (Print one photo - print main), mode $1C state $04 (Print one photo - options
;     menu), mode $1C state $05 (Print one photo - option density)
; ================================================================================================================
; C: far pointer loaded by Mode1C_DrawOptionScreen, Mode1C_DrawPrintScreen (ld a,BANK; ld hl,ADDR; call banked
; copy/far call). L3 pass 2026-10-26: read in BGB in 71 replay(s) of the organic corpus, modes 09 0A 1C
; (roms/jp_rev_a/experiments/l3_names/)
Map_27_4472_Mode1C_DrawOptionScreen::
    INCBIN "data/bank_27/Map_27_4472_Mode1C_DrawOptionScreen.tilemap" ; $4472, 64 bytes

; ================================================================================================================
; Map_27_44B2_Mode17_State08_Split_Build
; -- cross-references, generated from the code --
; Data: tile map, 638 bytes (638 bytes, INCBIN)
; Copied by: Mode0E_State04_PickDone (to $9800, $02c0 bytes), Mode0E_State0D_PickSecond (to $9800, $02c0 bytes),
;     Mode17_State08_Split_Build (to $9800, $02c0 bytes), Mode17_State0E_Fusion_Build (to $9800, $02c0 bytes)
; Shown on: mode $0E state $04 (Link-cable exchange - pick done), mode $0E state $0D (Link-cable exchange - pick
;     second), mode $17 state $08 (COMPOSE - split build), mode $17 state $0E (COMPOSE - fusion build)
; ================================================================================================================
; C: far pointer loaded by Mode17_State08_Split_Build, Mode17_State0E_Fusion_Build, Mode0E_State04_PickDone,
; Mode0E_State0D_PickSecond (ld a,BANK; ld hl,ADDR; call banked copy/far call). L3 pass 2026-10-26: read in BGB in 71
; replay(s), modes 09 0A 1C (states 09:01 0A:03 09:02 1C:03 0A:04), not only by ...
Map_27_44B2_Mode17_State08_Split_Build::
    INCBIN "data/bank_27/Map_27_44B2_Mode17_State08_Split_Build.tilemap" ; $44B2, 638 bytes

; ================================================================================================================
; Map_27_44B2_Compose_Split_DrawMakeBlink_Part4730
; -- cross-references, generated from the code --
; Data: tile map, 66 bytes (66 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: copied to VRAM/WRAM by Compose_Fusion_DrawMakeBlink, Compose_Split_DrawMakeBlink, Mode0E_State02_MessageStrip
; (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: read in BGB in 6 replay(s), modes 1C (states 1C:03), not
; only by the consumer the name gives: a shared asset or table; first ...
Map_27_44B2_Compose_Split_DrawMakeBlink_Part4730::
    INCBIN "data/bank_27/Map_27_44B2_Compose_Split_DrawMakeBlink_Part4730.tilemap" ; $4730, 66 bytes

; ================================================================================================================
; Map_27_4772_BlankRows
; -- cross-references, generated from the code --
; Data: tile map, 254 bytes (254 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: eight blank rows ($FD) after the 22-row map copied from 27:44B2 and before the map copied from 27:4870; filler
Map_27_4772_BlankRows::
    INCBIN "data/bank_27/Map_27_4772_BlankRows.tilemap" ; $4772, 254 bytes

; ================================================================================================================
; Map_27_4870_Mode04_State00_Init
; -- cross-references, generated from the code --
; Data: tile map, 18 rows of 32 (576 bytes, INCBIN)
; Copied by: Mode04_State00_Init (to $9800, $0240 bytes)
; Shown on: mode $04 state $00 (STAMP / PAINT tool pick - init)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode04_State00_Init (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: read in BGB
; in 37 replay(s) of the organic corpus, modes 04 (roms/jp_rev_a/experiments/l3_names/)
Map_27_4870_Mode04_State00_Init::
    INCBIN "data/bank_27/Map_27_4870_Mode04_State00_Init.tilemap" ; $4870, 576 bytes

; ================================================================================================================
; TileSet_27_4AB0
; -- cross-references, generated from the code --
; Data: binary (512 bytes, INCBIN)
; Shown on: mode $10 state $03 (PAINT tool - draw)
; Listed in: Pen_Draw_Tbl6650
; ================================================================================================================
; C: small 2bpp tile set (round shapes, then $FF / $00 filler) read in part only by forced runs; it start. L3 pass
; 2026-10-26: read in BGB in 4 replay(s) of the organic corpus, modes 10 (roms/jp_rev_a/experiments/l3_names/)
TileSet_27_4AB0::
    INCBIN "data/bank_27/TileSet_27_4AB0.bin" ; $4AB0, 512 bytes

; ================================================================================================================
; Map_27_4CB0_PhotoPicker_PageTransitionPrev
; -- cross-references, generated from the code --
; Data: tile map, 16 rows of 32 (512 bytes, INCBIN)
; Copied by: LinkPick_PageTurnNext (to $9840, $0200 bytes), LinkPick_PageTurnPrev (to $9840, $0200 bytes),
;     PhotoPicker_PageTransitionNext (to $9840, $0200 bytes), PhotoPicker_PageTransitionPrev (to $9840, $0200
;     bytes)
; Shown on: mode $0F state $02 (Delete which photo? - browse), mode $0F state $03 (Delete which photo? -
;     selected), mode $0F state $0C (Delete which photo? - copy browse)
; ================================================================================================================
; C: far pointer loaded by PhotoPicker_PageTransitionNext, PhotoPicker_PageTransitionPrev, LinkPick_PageTurnNext,
; LinkPick_PageTurnPrev (ld a,BANK; ld hl,ADDR; call banked copy/far call); length 512 from the nearby ld bc. L3 pass
; 2026-10-26: read in BGB in 31 replay(s) of the organic corpus, modes 0F 11 ...
Map_27_4CB0_PhotoPicker_PageTransitionPrev::
    INCBIN "data/bank_27/Map_27_4CB0_PhotoPicker_PageTransitionPrev.tilemap" ; $4CB0, 512 bytes

; ================================================================================================================
; Map_27_4EB0_PhotoPicker_PageTransitionPrev
; -- cross-references, generated from the code --
; Data: tile map, 16 rows of 32 (512 bytes, INCBIN)
; Copied by: LinkPick_PageTurnNext (to $9840, $0200 bytes), LinkPick_PageTurnPrev (to $9840, $0200 bytes),
;     PhotoPicker_PageTransitionNext (to $9840, $0200 bytes), PhotoPicker_PageTransitionPrev (to $9840, $0200
;     bytes)
; Shown on: mode $0F state $02 (Delete which photo? - browse), mode $0F state $03 (Delete which photo? -
;     selected), mode $0F state $0C (Delete which photo? - copy browse)
; ================================================================================================================
; C: far pointer loaded by PhotoPicker_PageTransitionNext, PhotoPicker_PageTransitionPrev, LinkPick_PageTurnNext,
; LinkPick_PageTurnPrev (ld a,BANK; ld hl,ADDR; call banked copy/far call); length 512 from the nearby ld bc. L3 pass
; 2026-10-26: read in BGB in 31 replay(s) of the organic corpus, modes 0F 11 ...
Map_27_4EB0_PhotoPicker_PageTransitionPrev::
    INCBIN "data/bank_27/Map_27_4EB0_PhotoPicker_PageTransitionPrev.tilemap" ; $4EB0, 512 bytes

; ================================================================================================================
; Map_27_50B0_PhotoPicker_PageTransitionPrev
; -- cross-references, generated from the code --
; Data: tile map, 16 rows of 32 (512 bytes, INCBIN)
; Copied by: LinkPick_PageTurnNext (to $9840, $0200 bytes), LinkPick_PageTurnPrev (to $9840, $0200 bytes),
;     PhotoPicker_PageTransitionNext (to $9840, $0200 bytes), PhotoPicker_PageTransitionPrev (to $9840, $0200
;     bytes)
; Shown on: mode $0F state $02 (Delete which photo? - browse), mode $0F state $03 (Delete which photo? -
;     selected), mode $0F state $0C (Delete which photo? - copy browse)
; ================================================================================================================
; C: far pointer loaded by PhotoPicker_PageTransitionNext, PhotoPicker_PageTransitionPrev, LinkPick_PageTurnNext,
; LinkPick_PageTurnPrev (ld a,BANK; ld hl,ADDR; call banked copy/far call); length 512 from the nearby ld bc. L3 pass
; 2026-10-26: read in BGB in 31 replay(s) of the organic corpus, modes 0F 11 ...
Map_27_50B0_PhotoPicker_PageTransitionPrev::
    INCBIN "data/bank_27/Map_27_50B0_PhotoPicker_PageTransitionPrev.tilemap" ; $50B0, 512 bytes

; ================================================================================================================
; Map_27_52B0_PhotoPicker_PageTransitionPrev
; -- cross-references, generated from the code --
; Data: tile map, 16 rows of 32 (512 bytes, INCBIN)
; Copied by: LinkPick_PageTurnNext (to $9840, $0200 bytes), LinkPick_PageTurnPrev (to $9840, $0200 bytes),
;     PhotoPicker_PageTransitionNext (to $9840, $0200 bytes), PhotoPicker_PageTransitionPrev (to $9840, $0200
;     bytes)
; Shown on: mode $0F state $02 (Delete which photo? - browse), mode $0F state $03 (Delete which photo? -
;     selected), mode $0F state $0C (Delete which photo? - copy browse)
; ================================================================================================================
; C: far pointer loaded by PhotoPicker_PageTransitionNext, PhotoPicker_PageTransitionPrev, LinkPick_PageTurnNext,
; LinkPick_PageTurnPrev (ld a,BANK; ld hl,ADDR; call banked copy/far call); length 512 from the nearby ld bc. L3 pass
; 2026-10-26: read in BGB in 31 replay(s) of the organic corpus, modes 0F 11 ...
Map_27_52B0_PhotoPicker_PageTransitionPrev::
    INCBIN "data/bank_27/Map_27_52B0_PhotoPicker_PageTransitionPrev.tilemap" ; $52B0, 512 bytes

; ================================================================================================================
; Src_27_54B0_Tbl7CF9_0
; -- cross-references, generated from the code --
; Data: binary (448 bytes, INCBIN)
; Shown on: mode $00 state $01 (Main menu - item0 shoot), mode $00 state $02 (Main menu - item1 view), mode $00
;     state $03 (Main menu - item2 arcade), mode $00 state $04 (Main menu - item3 doodle), mode $00 state $05
;     (Main menu - item4 link), mode $00 state $06 (Main menu - item5 special) (+ 1 more)
; Listed in: MainMenu_SlideC_Tbl0, MainMenu_SlideC_Tbl1
; ================================================================================================================
; C: target 0 of the {lo,hi,bank} table 07:7CF9; extent not known: runs to the next pointer or asset. L3 pass
; 2026-10-26: read in BGB in 72 replay(s) of the organic corpus, modes 00 (roms/jp_rev_a/experiments/l3_names/)
Src_27_54B0_Tbl7CF9_0::
    INCBIN "data/bank_27/Src_27_54B0_Tbl7CF9_0.bin" ; $54B0, 448 bytes

; ================================================================================================================
; Src_27_5670_Tbl7CF9_2
; -- cross-references, generated from the code --
; Data: binary (448 bytes, INCBIN)
; Shown on: mode $00 state $01 (Main menu - item0 shoot), mode $00 state $02 (Main menu - item1 view), mode $00
;     state $03 (Main menu - item2 arcade), mode $00 state $04 (Main menu - item3 doodle), mode $00 state $05
;     (Main menu - item4 link), mode $00 state $06 (Main menu - item5 special) (+ 1 more)
; Listed in: MainMenu_SlideC_Tbl0, MainMenu_SlideC_Tbl1
; ================================================================================================================
; C: target 2 of the {lo,hi,bank} table 07:7CF9; extent not known: runs to the next pointer or asset. L3 pass
; 2026-10-26: read in BGB in 72 replay(s) of the organic corpus, modes 00 (roms/jp_rev_a/experiments/l3_names/)
Src_27_5670_Tbl7CF9_2::
    INCBIN "data/bank_27/Src_27_5670_Tbl7CF9_2.bin" ; $5670, 448 bytes

; ================================================================================================================
; Src_27_5830_Tbl7CF9_1
; -- cross-references, generated from the code --
; Data: binary (448 bytes, INCBIN)
; Shown on: mode $00 state $01 (Main menu - item0 shoot), mode $00 state $02 (Main menu - item1 view), mode $00
;     state $03 (Main menu - item2 arcade), mode $00 state $04 (Main menu - item3 doodle), mode $00 state $05
;     (Main menu - item4 link), mode $00 state $06 (Main menu - item5 special) (+ 1 more)
; Listed in: MainMenu_SlideC_Tbl0, MainMenu_SlideC_Tbl1
; ================================================================================================================
; C: target 1 of the {lo,hi,bank} table 07:7CF9; extent not known: runs to the next pointer or asset. L3 pass
; 2026-10-26: read in BGB in 72 replay(s) of the organic corpus, modes 00 (roms/jp_rev_a/experiments/l3_names/)
Src_27_5830_Tbl7CF9_1::
    INCBIN "data/bank_27/Src_27_5830_Tbl7CF9_1.bin" ; $5830, 448 bytes

; ================================================================================================================
; Map_27_59F0_Mode1F_State04_PerformanceSetup
; -- cross-references, generated from the code --
; Data: tile map, 6 rows of 32 (192 bytes, INCBIN)
; Copied by: Mode1F_State04_PerformanceSetup (to $9e00, $01c0 bytes)
; Shown on: mode $1F state $04 (D.J. - performance setup)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode1F_State04_PerformanceSetup (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26:
; not reached by the 206 BGB replays; read in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz, first read in mode 1F)
Map_27_59F0_Mode1F_State04_PerformanceSetup::
    INCBIN "data/bank_27/Map_27_59F0_Mode1F_State04_PerformanceSetup.tilemap" ; $59F0, 192 bytes

; ================================================================================================================
; Src_27_5AB0_DjPerf_Equaliser
; -- cross-references, generated from the code --
; Data: binary (256 bytes, INCBIN)
; Copied by: DjPerf_Equaliser (to wBgRowBuffer, $0014 bytes)
; Shown on: mode $1F state $05 (D.J. - performance)
; ================================================================================================================
; C: far pointer loaded by DjPerf_Equaliser (ld a,BANK; ld hl,ADDR; call banked copy/far call). L3 pass 2026-10-26:
; not reached by the 206 BGB replays; read in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz, first read in mode 1F)
Src_27_5AB0_DjPerf_Equaliser::
    INCBIN "data/bank_27/Src_27_5AB0_DjPerf_Equaliser.bin" ; $5AB0, 256 bytes

; ================================================================================================================
; Mask_27_5BB0_Img_AndMaskTiles_Oval
; -- cross-references, generated from the code --
; Data: binary (448 bytes, INCBIN)
; Shown on: mode $14 state $01 (Live view and shutter - live view), mode $14 state $07 (Live view and shutter -
;     option palette), mode $14 state $08 (Live view and shutter - option flip effect)
; Address taken by: Img_AndMaskTiles_Bank27
; ================================================================================================================
; C: 448 bytes = 56 tile masks x 8 bytes (one mask byte per tile row, the same byte for both bit planes), 8 x 7 tiles
; = 64 x 56 pixels; read by Img_AndMaskTiles_Bank27 (00:1569, ld hl,$5BB0) which ANDs it into one quadrant of the
; image buffer ($C000 / $C080 / $C700 / $C780 chosen by $D7E4); drawn as 1 ...
Mask_27_5BB0_Img_AndMaskTiles_Oval::
    INCBIN "data/bank_27/Mask_27_5BB0_Img_AndMaskTiles_Oval.bin" ; $5BB0, 448 bytes

; ================================================================================================================
; Map_27_5D70_Mode1F_State05_Performance
; -- cross-references, generated from the code --
; Data: tile map, 7 rows of 32 (224 bytes, INCBIN)
; Copied by: Mode1F_State05_Performance (to $9c00, $00e0 bytes)
; Shown on: mode $1F state $05 (D.J. - performance)
; ================================================================================================================
; C: far pointer loaded by Mode1F_State05_Performance (ld a,BANK; ld hl,ADDR; call banked copy/far call); length 224
; from the nearby ld bc. L3 pass 2026-10-26: not reached by the 206 BGB replays; read in the organic runs of the core
; emulator (coverage/results/merged_state/cov.npz, first read in mode 1F)
Map_27_5D70_Mode1F_State05_Performance::
    INCBIN "data/bank_27/Map_27_5D70_Mode1F_State05_Performance.tilemap" ; $5D70, 224 bytes

; ================================================================================================================
; Map_27_5E50_Mode1F_State06_SavePanel
; -- cross-references, generated from the code --
; Data: tile map, 7 rows of 32 (224 bytes, INCBIN)
; Copied by: Mode1F_State06_SavePanel (to $9c00, $00e0 bytes)
; Shown on: mode $1F state $06 (D.J. - save panel)
; ================================================================================================================
; C: far pointer loaded by Mode1F_State06_SavePanel (ld a,BANK; ld hl,ADDR; call banked copy/far call); length 224
; from the nearby ld bc. L3 pass 2026-10-26: not reached by the 206 BGB replays; read in the organic runs of the core
; emulator (coverage/results/merged_state/cov.npz, first read in mode 1F)
Map_27_5E50_Mode1F_State06_SavePanel::
    INCBIN "data/bank_27/Map_27_5E50_Mode1F_State06_SavePanel.tilemap" ; $5E50, 224 bytes

; ================================================================================================================
; Map_27_5F30_MainMenu_LoadBackground
; -- cross-references, generated from the code --
; Data: tile map, 14 rows of 32 (448 bytes, INCBIN)
; Copied by: MainMenu_LoadBackground (to $9860, $01c0 bytes)
; Shown on: mode $00 state $00 (Main menu - init), mode $00 state $01 (Main menu - item0 shoot), mode $00 state
;     $02 (Main menu - item1 view), mode $00 state $03 (Main menu - item2 arcade)
; Listed in: MainMenu_SlideC_Tbl0
; ================================================================================================================
; C: copied to VRAM/WRAM by MainMenu_LoadBackground (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: read in
; BGB in 72 replay(s) of the organic corpus, modes 00 (roms/jp_rev_a/experiments/l3_names/)
Map_27_5F30_MainMenu_LoadBackground::
    INCBIN "data/bank_27/Map_27_5F30_MainMenu_LoadBackground.tilemap" ; $5F30, 448 bytes

; ================================================================================================================
; Src_27_60F0_Tbl53A6_7
; -- cross-references, generated from the code --
; Data: binary (384 bytes, INCBIN)
; Shown on: mode $02 state $01 (VIEW menu - choose)
; Listed in: ViewMenu_AnimateBackground_Map53A6
; ================================================================================================================
; C: target 7 of the {lo,hi,bank} table 07:53A6; extent not known: runs to the next pointer or asset. L3 pass
; 2026-10-26: read in BGB in 19 replay(s) of the organic corpus, modes 02 (roms/jp_rev_a/experiments/l3_names/)
Src_27_60F0_Tbl53A6_7::
    INCBIN "data/bank_27/Src_27_60F0_Tbl53A6_7.bin" ; $60F0, 384 bytes

; ================================================================================================================
; Src_27_6270_Tbl53A6_6
; -- cross-references, generated from the code --
; Data: binary (384 bytes, INCBIN)
; Shown on: mode $02 state $01 (VIEW menu - choose)
; Listed in: ViewMenu_AnimateBackground_Map53A6
; ================================================================================================================
; C: target 6 of the {lo,hi,bank} table 07:53A6; extent not known: runs to the next pointer or asset. L3 pass
; 2026-10-26: read in BGB in 19 replay(s) of the organic corpus, modes 02 (roms/jp_rev_a/experiments/l3_names/)
Src_27_6270_Tbl53A6_6::
    INCBIN "data/bank_27/Src_27_6270_Tbl53A6_6.bin" ; $6270, 384 bytes

; ================================================================================================================
; Src_27_63F0_Tbl53A6_1
; -- cross-references, generated from the code --
; Data: binary (384 bytes, INCBIN)
; Shown on: mode $02 state $01 (VIEW menu - choose)
; Listed in: ViewMenu_AnimateBackground_Map53A6
; ================================================================================================================
; C: target 1 of the {lo,hi,bank} table 07:53A6; extent not known: runs to the next pointer or asset. L3 pass
; 2026-10-26: read in BGB in 35 replay(s) of the organic corpus, modes 02 (roms/jp_rev_a/experiments/l3_names/)
Src_27_63F0_Tbl53A6_1::
    INCBIN "data/bank_27/Src_27_63F0_Tbl53A6_1.bin" ; $63F0, 384 bytes

; ================================================================================================================
; Src_27_6570_Tbl53A6_2
; -- cross-references, generated from the code --
; Data: binary (384 bytes, INCBIN)
; Shown on: mode $02 state $01 (VIEW menu - choose)
; Listed in: ViewMenu_AnimateBackground_Map53A6
; ================================================================================================================
; C: target 2 of the {lo,hi,bank} table 07:53A6; extent not known: runs to the next pointer or asset. L3 pass
; 2026-10-26: read in BGB in 34 replay(s) of the organic corpus, modes 02 (roms/jp_rev_a/experiments/l3_names/)
Src_27_6570_Tbl53A6_2::
    INCBIN "data/bank_27/Src_27_6570_Tbl53A6_2.bin" ; $6570, 384 bytes

; ================================================================================================================
; Src_27_66F0_Tbl53A6_5
; -- cross-references, generated from the code --
; Data: binary (1024 bytes, INCBIN)
; Shown on: mode $02 state $01 (VIEW menu - choose), mode $07 state $02 (Space Fever II - play)
; Address taken by: SpaceFever_DrawBestHud, SpaceFever_DrawGameOverHud
; Listed in: ViewMenu_AnimateBackground_Map53A6
; ================================================================================================================
; C: target 5 of the {lo,hi,bank} table 07:53A6; extent not known: runs to the next pointer or asset. L3 pass
; 2026-10-26: read in BGB in 31 replay(s) of the organic corpus, modes 02 07 (roms/jp_rev_a/experiments/l3_names/)
Src_27_66F0_Tbl53A6_5::
    INCBIN "data/bank_27/Src_27_66F0_Tbl53A6_5.bin" ; $66F0, 1024 bytes

; ================================================================================================================
; Src_27_6AF0_Tbl539D_38
; -- cross-references, generated from the code --
; Data: binary (288 bytes, INCBIN)
; Shown on: mode $11 state $03 (STAMP tool - palette), mode $11 state $04 (STAMP tool - place), mode $11 state $08
;     (STAMP tool - save result)
; Listed in: Stamp_CatMapSrcTbl
; ================================================================================================================
; C: target 38 of the {lo,hi,bank} table 04:539D; extent not known: runs to the next pointer or asset. L3 pass
; 2026-10-26: not reached by the 206 BGB replays; read in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz, first read in mode 11)
Src_27_6AF0_Tbl539D_38::
    INCBIN "data/bank_27/Src_27_6AF0_Tbl539D_38.bin" ; $6AF0, 288 bytes

; ================================================================================================================
; Src_27_6C10_Tbl539D_35
; -- cross-references, generated from the code --
; Data: binary (288 bytes, INCBIN)
; Shown on: mode $11 state $03 (STAMP tool - palette), mode $11 state $04 (STAMP tool - place), mode $11 state $08
;     (STAMP tool - save result)
; Listed in: Stamp_CatMapSrcTbl
; ================================================================================================================
; C: target 35 of the {lo,hi,bank} table 04:539D; extent not known: runs to the next pointer or asset. L3 pass
; 2026-10-26: not reached by the 206 BGB replays; read in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz, first read in mode 11)
Src_27_6C10_Tbl539D_35::
    INCBIN "data/bank_27/Src_27_6C10_Tbl539D_35.bin" ; $6C10, 288 bytes

; ================================================================================================================
; Map_27_6D30_Mode12_State1D_SortDialogOpen
; -- cross-references, generated from the code --
; Data: tile map, 9 rows of 32 (288 bytes, INCBIN)
; Copied by: Mode12_State1D_SortDialogOpen (to $9c00, $0120 bytes)
; Shown on: mode $12 state $1D (Slide-show / animation editor - sort dialog open)
; ================================================================================================================
; C: far pointer loaded by Mode12_State1D_SortDialogOpen (ld a,BANK; ld hl,ADDR; call banked copy/far call); length
; 288 from the nearby ld bc. L3 pass 2026-10-26: read in BGB in 3 replay(s) of the organic corpus, modes 12
; (roms/jp_rev_a/experiments/l3_names/)
Map_27_6D30_Mode12_State1D_SortDialogOpen::
    INCBIN "data/bank_27/Map_27_6D30_Mode12_State1D_SortDialogOpen.tilemap" ; $6D30, 288 bytes

; ================================================================================================================
; Map_27_6E50_Mode12_State17_ExitDialogOpen
; -- cross-references, generated from the code --
; Data: tile map, 9 rows of 32 (288 bytes, INCBIN)
; Copied by: Mode12_State17_ExitDialogOpen (to $9c00, $0120 bytes)
; Shown on: mode $12 state $17 (Slide-show / animation editor - exit dialog open)
; ================================================================================================================
; C: far pointer loaded by Mode12_State17_ExitDialogOpen (ld a,BANK; ld hl,ADDR; call banked copy/far call); length
; 288 from the nearby ld bc. L3 pass 2026-10-26: read in BGB in 2 replay(s) of the organic corpus, modes 12
; (roms/jp_rev_a/experiments/l3_names/)
Map_27_6E50_Mode12_State17_ExitDialogOpen::
    INCBIN "data/bank_27/Map_27_6E50_Mode12_State17_ExitDialogOpen.tilemap" ; $6E50, 288 bytes

; ================================================================================================================
; Src_27_6F70_Tbl539D_36
; -- cross-references, generated from the code --
; Data: binary (288 bytes, INCBIN)
; Shown on: mode $11 state $03 (STAMP tool - palette), mode $11 state $04 (STAMP tool - place), mode $11 state $08
;     (STAMP tool - save result)
; Listed in: Stamp_CatMapSrcTbl
; ================================================================================================================
; C: target 36 of the {lo,hi,bank} table 04:539D; extent not known: runs to the next pointer or asset. L3 pass
; 2026-10-26: not reached by the 206 BGB replays; read in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz, first read in mode 11)
Src_27_6F70_Tbl539D_36::
    INCBIN "data/bank_27/Src_27_6F70_Tbl539D_36.bin" ; $6F70, 288 bytes

; ================================================================================================================
; Map_27_7090_SaveDialog_Substate0_Init
; -- cross-references, generated from the code --
; Data: tile map, 9 rows of 32 (288 bytes, INCBIN)
; Copied by: SaveDialog_Substate0_Init (to $9c00, $0120 bytes)
; ================================================================================================================
; C: far pointer loaded by SaveDialog_Substate0_Init (ld a,BANK; ld hl,ADDR; call banked copy/far call); length 288
; from the nearby ld bc. L3 pass 2026-10-26: read in BGB in 4 replay(s) of the organic corpus, modes 10 11 1A
; (roms/jp_rev_a/experiments/l3_names/)
Map_27_7090_SaveDialog_Substate0_Init::
    INCBIN "data/bank_27/Map_27_7090_SaveDialog_Substate0_Init.tilemap" ; $7090, 288 bytes

; ================================================================================================================
; Map_27_71B0_Stamp_ReloadTilemapIfDifferent
; -- cross-references, generated from the code --
; Data: tile map, 9 rows of 32 (288 bytes, INCBIN)
; Copied by: Stamp_ReloadTilemapIfDifferent (to $9c00, $0120 bytes)
; Shown on: mode $11 state $03 (STAMP tool - palette)
; ================================================================================================================
; C: far pointer loaded by Stamp_ReloadTilemapIfDifferent (ld a,BANK; ld hl,ADDR; call banked copy/far call); length
; 288 from the nearby ld bc. L3 pass 2026-10-26: not reached by the 206 BGB replays; read in the organic runs of the
; core emulator (coverage/results/merged_state/cov.npz, first read in mode ...
Map_27_71B0_Stamp_ReloadTilemapIfDifferent::
    INCBIN "data/bank_27/Map_27_71B0_Stamp_ReloadTilemapIfDifferent.tilemap" ; $71B0, 288 bytes

; ================================================================================================================
; Src_27_72D0_Tbl539D_34
; -- cross-references, generated from the code --
; Data: binary (288 bytes, INCBIN)
; Shown on: mode $11 state $03 (STAMP tool - palette), mode $11 state $04 (STAMP tool - place), mode $11 state $08
;     (STAMP tool - save result)
; Listed in: Stamp_CatMapSrcTbl
; ================================================================================================================
; C: target 34 of the {lo,hi,bank} table 04:539D; extent not known: runs to the next pointer or asset. L3 pass
; 2026-10-26: read in BGB in 2 replay(s) of the organic corpus, modes 11 (roms/jp_rev_a/experiments/l3_names/)
Src_27_72D0_Tbl539D_34::
    INCBIN "data/bank_27/Src_27_72D0_Tbl539D_34.bin" ; $72D0, 288 bytes

; ================================================================================================================
; Src_27_73F0_Tbl539D_37
; -- cross-references, generated from the code --
; Data: binary (288 bytes, INCBIN)
; Shown on: mode $11 state $03 (STAMP tool - palette), mode $11 state $04 (STAMP tool - place), mode $11 state $08
;     (STAMP tool - save result)
; Listed in: Stamp_CatMapSrcTbl
; ================================================================================================================
; C: target 37 of the {lo,hi,bank} table 04:539D; extent not known: runs to the next pointer or asset. L3 pass
; 2026-10-26: no organic run reached it (BGB replays, BGB scenarios, core organic runs); C from the code: target 37 of
; the stamp-category table 04:539D (Stamp_CatMapSrcTbl)
Src_27_73F0_Tbl539D_37::
    INCBIN "data/bank_27/Src_27_73F0_Tbl539D_37.bin" ; $73F0, 288 bytes

; ================================================================================================================
; Map_27_7510_Mode12_State14_SaveDialogOpen
; -- cross-references, generated from the code --
; Data: tile map, 9 rows of 32 (288 bytes, INCBIN)
; Copied by: Mode12_State14_SaveDialogOpen (to $9c00, $0120 bytes)
; Shown on: mode $12 state $14 (Slide-show / animation editor - save dialog open)
; ================================================================================================================
; C: far pointer loaded by Mode12_State14_SaveDialogOpen (ld a,BANK; ld hl,ADDR; call banked copy/far call); length
; 288 from the nearby ld bc. L3 pass 2026-10-26: read in BGB in 5 replay(s) of the organic corpus, modes 12
; (roms/jp_rev_a/experiments/l3_names/)
Map_27_7510_Mode12_State14_SaveDialogOpen::
    INCBIN "data/bank_27/Map_27_7510_Mode12_State14_SaveDialogOpen.tilemap" ; $7510, 288 bytes

; ================================================================================================================
; Map_27_7630_Mode1A_State09_ChangeOrDeleteDialog
; -- cross-references, generated from the code --
; Data: tile map, 4 rows of 32 (128 bytes, INCBIN)
; Copied by: Mode1A_State09_ChangeOrDeleteDialog (to $9c00, $0120 bytes)
; Shown on: mode $1A state $09 (Select photo / edit the five hot spots - exit dialog)
; ================================================================================================================
; C: far pointer loaded by Mode1A_State09_ChangeOrDeleteDialog (ld a,BANK; ld hl,ADDR; call banked copy/far call);
; length 288 from the nearby ld bc. L3 pass 2026-10-26: read in BGB in 1 replay(s) of the organic corpus, modes 1A
; (roms/jp_rev_a/experiments/l3_names/)
Map_27_7630_Mode1A_State09_ChangeOrDeleteDialog::
    INCBIN "data/bank_27/Map_27_7630_Mode1A_State09_ChangeOrDeleteDialog.tilemap" ; $7630, 128 bytes

; ================================================================================================================
; Map_27_76B0_HotSpotEd_DialogChoiceB
; -- cross-references, generated from the code --
; Data: tile map, 3 rows of 32 (96 bytes, INCBIN)
; Copied by: HotSpotEd_DialogChoiceB (to $9c80, $0040 bytes)
; Shown on: mode $1A state $0A (Select photo / edit the five hot spots - delete dialog)
; ================================================================================================================
; C: far pointer loaded by HotSpotEd_DialogChoiceB (ld a,BANK; ld hl,ADDR; call banked copy/far call); length 64 from
; the nearby ld bc. L3 pass 2026-10-26: read in BGB in 1 replay(s) of the organic corpus, modes 1A
; (roms/jp_rev_a/experiments/l3_names/)
Map_27_76B0_HotSpotEd_DialogChoiceB::
    INCBIN "data/bank_27/Map_27_76B0_HotSpotEd_DialogChoiceB.tilemap" ; $76B0, 96 bytes

; ================================================================================================================
; Map_27_7710_Mode1A_State09_ChangeOrDeleteDialog
; -- cross-references, generated from the code --
; Data: tile map, 2 rows of 32 (64 bytes, INCBIN)
; Copied by: HotSpotEd_DialogChoiceB (to $9c80, $0040 bytes), Mode1A_State09_ChangeOrDeleteDialog (to $9c80, $0040
;     bytes)
; Shown on: mode $1A state $09 (Select photo / edit the five hot spots - exit dialog), mode $1A state $0A (Select
;     photo / edit the five hot spots - delete dialog)
; ================================================================================================================
; C: far pointer loaded by HotSpotEd_DialogChoiceB, Mode1A_State09_ChangeOrDeleteDialog (ld a,BANK; ld hl,ADDR; call
; banked copy/far call); length 64 from the nearby ld bc. L3 pass 2026-10-26: read in BGB in 1 replay(s) of the
; organic corpus, modes 1A (roms/jp_rev_a/experiments/l3_names/)
Map_27_7710_Mode1A_State09_ChangeOrDeleteDialog::
    INCBIN "data/bank_27/Map_27_7710_Mode1A_State09_ChangeOrDeleteDialog.tilemap" ; $7710, 64 bytes

; ================================================================================================================
; Map_27_7750_Mode1A_State03_Browse
; -- cross-references, generated from the code --
; Data: tile map, 4 rows of 32 (128 bytes, INCBIN)
; Copied by: Mode1A_State03_Browse (to $9c00, $0120 bytes)
; Shown on: mode $1A state $03 (Select photo / edit the five hot spots - browse)
; ================================================================================================================
; C: far pointer loaded by Mode1A_State03_Browse (ld a,BANK; ld hl,ADDR; call banked copy/far call); length 288 from
; the nearby ld bc. L3 pass 2026-10-26: read in BGB in 2 replay(s) of the organic corpus, modes 1A
; (roms/jp_rev_a/experiments/l3_names/)
Map_27_7750_Mode1A_State03_Browse::
    INCBIN "data/bank_27/Map_27_7750_Mode1A_State03_Browse.tilemap" ; $7750, 128 bytes

; ================================================================================================================
; Map_27_77D0_HotSpotEd_DialogChoiceA
; -- cross-references, generated from the code --
; Data: tile map, 3 rows of 32 (96 bytes, INCBIN)
; Copied by: HotSpotEd_DialogChoiceA (to $9c80, $0040 bytes)
; Shown on: mode $1A state $09 (Select photo / edit the five hot spots - exit dialog)
; ================================================================================================================
; C: far pointer loaded by HotSpotEd_DialogChoiceA (ld a,BANK; ld hl,ADDR; call banked copy/far call); length 64 from
; the nearby ld bc. L3 pass 2026-10-26: read in BGB in 2 replay(s) of the organic corpus, modes 1A
; (roms/jp_rev_a/experiments/l3_names/)
Map_27_77D0_HotSpotEd_DialogChoiceA::
    INCBIN "data/bank_27/Map_27_77D0_HotSpotEd_DialogChoiceA.tilemap" ; $77D0, 96 bytes

; ================================================================================================================
; Map_27_7830_HotSpotEd_DialogChoiceA
; -- cross-references, generated from the code --
; Data: tile map, 2 rows of 32 (64 bytes, INCBIN)
; Copied by: HotSpotEd_DialogChoiceA (to $9c80, $0040 bytes)
; Shown on: mode $1A state $09 (Select photo / edit the five hot spots - exit dialog)
; ================================================================================================================
; C: far pointer loaded by HotSpotEd_DialogChoiceA (ld a,BANK; ld hl,ADDR; call banked copy/far call); length 64 from
; the nearby ld bc. L3 pass 2026-10-26: read in BGB in 2 replay(s) of the organic corpus, modes 1A
; (roms/jp_rev_a/experiments/l3_names/)
Map_27_7830_HotSpotEd_DialogChoiceA::
    INCBIN "data/bank_27/Map_27_7830_HotSpotEd_DialogChoiceA.tilemap" ; $7830, 64 bytes

; ================================================================================================================
; Map_27_7870_Mode12_State1A_ClearDialogOpen
; -- cross-references, generated from the code --
; Data: tile map, 9 rows of 32 (288 bytes, INCBIN)
; Copied by: Mode12_State1A_ClearDialogOpen (to $9c00, $0120 bytes)
; Shown on: mode $12 state $1A (Slide-show / animation editor - clear dialog open)
; ================================================================================================================
; C: far pointer loaded by Mode12_State1A_ClearDialogOpen (ld a,BANK; ld hl,ADDR; call banked copy/far call); length
; 288 from the nearby ld bc. L3 pass 2026-10-26: read in BGB in 3 replay(s) of the organic corpus, modes 12
; (roms/jp_rev_a/experiments/l3_names/)
Map_27_7870_Mode12_State1A_ClearDialogOpen::
    INCBIN "data/bank_27/Map_27_7870_Mode12_State1A_ClearDialogOpen.tilemap" ; $7870, 288 bytes

; ================================================================================================================
; Map_27_7990_Mode1F_State08_EditPagesSetup
; Copied to VRAM/WRAM by Mode1F_State08_EditPagesSetup .; read in the organic runs of the core emulator.
; -- cross-references, generated from the code --
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode1F_State08_EditPagesSetup (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26:
; not reached by the 206 BGB replays; read in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz, first read in mode 1F)
Map_27_7990_Mode1F_State08_EditPagesSetup::
    db $60, $61, $62, $63, $64, $65, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $66, $67, $68, $69, $6a, $6b, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $8d, $8e, $8f, $9d, $9e, $9f, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $3b, $3c, $3d, $3e, $fe, $ef, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $4b, $4c, $4d, $4e, $4f, $bd, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $fa, $fa, $fa, $fa, $fa, $fb, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff

    ; padding
    ds $5b0, $00
