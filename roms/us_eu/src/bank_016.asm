; Game Boy Camera (USA, Europe), bank $16. Written by tools/make_source.py from roms/us_eu/gbcam_us.sym and the tables of
; roms/us_eu/disasm/ (mgbdis + tools/sym_fix.py). The comment of a label is its tag (C / I / ?) and note; `; $XXXX` is the ROM address.


SECTION "ROM Bank $016", ROMX[$4000], BANK[$16]


; ================================================================================================================
; Gfx_16_4000_Mode0B_State00_Init
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 128 tiles (2048 bytes, INCBIN)
; Copied by: Mode0B_State00_Init (to $9000, $0800 bytes)
; Shown on: mode $0B state $00 (SLIDE SHOW / ANIMATION / HOT-SPOT - init)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode0B_State00_Init (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: not reached
; by the 206 BGB replays; read in the organic runs of the core emulator (coverage/results/merged_state/cov.npz, first
; read in mode 0B); C: the bytes changed but Mode0B_State00_Init reads ...
Gfx_16_4000_Mode0B_State00_Init::
    INCBIN "data/bank_16/Gfx_16_4000_Mode0B_State00_Init.2bpp" ; $4000, 2048 bytes

; ================================================================================================================
; Gfx_16_4800_Mode0B_State00_Init
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 128 tiles (2048 bytes, INCBIN)
; Copied by: Mode0B_State00_Init (to $8800, $0800 bytes)
; Shown on: mode $0B state $00 (SLIDE SHOW / ANIMATION / HOT-SPOT - init)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode0B_State00_Init (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: not reached
; by the 206 BGB replays; read in the organic runs of the core emulator (coverage/results/merged_state/cov.npz, first
; read in mode 0B)
Gfx_16_4800_Mode0B_State00_Init::
    INCBIN "data/bank_16/Gfx_16_4800_Mode0B_State00_Init.2bpp" ; $4800, 2048 bytes

; ================================================================================================================
; Gfx_16_5000_Mode0B_State00_Init
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 88 tiles (1408 bytes, INCBIN)
; Copied by: Mode0B_State00_Init (to $8000, $0800 bytes)
; Shown on: mode $0B state $00 (SLIDE SHOW / ANIMATION / HOT-SPOT - init)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode0B_State00_Init (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: not reached
; by the 206 BGB replays; read in the organic runs of the core emulator (coverage/results/merged_state/cov.npz, first
; read in mode 0B)
Gfx_16_5000_Mode0B_State00_Init::
    INCBIN "data/bank_16/Gfx_16_5000_Mode0B_State00_Init.2bpp" ; $5000, 1408 bytes

; ================================================================================================================
; Gfx_16_5580_MainMenu_IconStripB_F0
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 80 tiles (1280 bytes, INCBIN)
; Copied by: MainMenu_LoadIconTilesB (to $9200, $0500 bytes)
; Shown on: mode $00 state $00 (Main menu - init), mode $00 state $04 (Main menu - item3 doodle), mode $00 state
;     $05 (Main menu - item4 link), mode $00 state $06 (Main menu - item5 special), mode $00 state $07 (Main menu
;     - item6 edit)
; Listed in: MainMenu_SlideB_Tbl1
; ================================================================================================================
; C: frame 0 of 7 of the menu strip B (0x500 bytes = 80 tiles, copied to $9200 by the page transition B; frames 0-3 in
; bank $16 at pitch 0x500, frames 4-6 in bank $11): Tbl1 step 4; resting tiles when $DA16 < 3
; (MainMenu_LoadIconTilesB, 07:784C)
Gfx_16_5580_MainMenu_IconStripB_F0::
    INCBIN "data/bank_16/Gfx_16_5580_MainMenu_IconStripB_F0.2bpp" ; $5580, 1280 bytes

; ================================================================================================================
; Gfx_16_5A80_MainMenu_IconStripB_F1
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 80 tiles (1280 bytes, INCBIN)
; Shown on: mode $00 state $01 (Main menu - item0 shoot), mode $00 state $02 (Main menu - item1 view), mode $00
;     state $03 (Main menu - item2 arcade), mode $00 state $04 (Main menu - item3 doodle), mode $00 state $05
;     (Main menu - item4 link), mode $00 state $06 (Main menu - item5 special) (+ 1 more)
; Listed in: MainMenu_SlideB_Tbl0, MainMenu_SlideB_Tbl1
; ================================================================================================================
; C: frame 1 of 7 of the menu strip B (0x500 bytes = 80 tiles, copied to $9200 by the page transition B; frames 0-3 in
; bank $16 at pitch 0x500, frames 4-6 in bank $11): Tbl0 step 1 and Tbl1 step 3
Gfx_16_5A80_MainMenu_IconStripB_F1::
    INCBIN "data/bank_16/Gfx_16_5A80_MainMenu_IconStripB_F1.2bpp" ; $5A80, 1280 bytes

; ================================================================================================================
; Gfx_16_5F80_MainMenu_IconStripB_F2
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 80 tiles (1280 bytes, INCBIN)
; Shown on: mode $00 state $01 (Main menu - item0 shoot), mode $00 state $02 (Main menu - item1 view), mode $00
;     state $03 (Main menu - item2 arcade), mode $00 state $04 (Main menu - item3 doodle), mode $00 state $05
;     (Main menu - item4 link), mode $00 state $06 (Main menu - item5 special) (+ 1 more)
; Listed in: MainMenu_SlideB_Tbl0, MainMenu_SlideB_Tbl1
; ================================================================================================================
; C: frame 2 of 7 of the menu strip B (0x500 bytes = 80 tiles, copied to $9200 by the page transition B; frames 0-3 in
; bank $16 at pitch 0x500, frames 4-6 in bank $11): Tbl0 step 2 and Tbl1 step 2
Gfx_16_5F80_MainMenu_IconStripB_F2::
    INCBIN "data/bank_16/Gfx_16_5F80_MainMenu_IconStripB_F2.2bpp" ; $5F80, 1280 bytes

; ================================================================================================================
; Gfx_16_6480_MainMenu_IconStripB_F3
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 80 tiles (1280 bytes, INCBIN)
; Shown on: mode $00 state $01 (Main menu - item0 shoot), mode $00 state $02 (Main menu - item1 view), mode $00
;     state $03 (Main menu - item2 arcade), mode $00 state $04 (Main menu - item3 doodle), mode $00 state $05
;     (Main menu - item4 link), mode $00 state $06 (Main menu - item5 special) (+ 1 more)
; Listed in: MainMenu_SlideB_Tbl0, MainMenu_SlideB_Tbl1
; ================================================================================================================
; C: frame 3 of 7 of the menu strip B (0x500 bytes = 80 tiles, copied to $9200 by the page transition B; frames 0-3 in
; bank $16 at pitch 0x500, frames 4-6 in bank $11): Tbl0 step 3 and Tbl1 step 1
Gfx_16_6480_MainMenu_IconStripB_F3::
    INCBIN "data/bank_16/Gfx_16_6480_MainMenu_IconStripB_F3.2bpp" ; $6480, 1280 bytes

; ================================================================================================================
; Gfx_16_6980_MainMenu_BallHeadAnim_F0
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 32 tiles (512 bytes, INCBIN)
; Copied by: MainMenu_LoadIconTilesA (to $9100, $0200 bytes)
; Shown on: mode $00 state $00 (Main menu - init), mode $00 state $02 (Main menu - item1 view), mode $00 state $03
;     (Main menu - item2 arcade), mode $00 state $04 (Main menu - item3 doodle), mode $00 state $05 (Main menu -
;     item4 link), mode $00 state $06 (Main menu - item5 special) (+ 1 more)
; Listed in: MainMenu_SlideA_Tbl1
; ================================================================================================================
; C: frame 0 of 10 of the camera ball head animation, the head in the centre of the main menu (0x200 bytes = 32 tiles,
; pitch 0x200, copied to $9100 by the page transition A): Tbl1 step 4 (the last frame of the backward sweep); resting
; tiles of the menu icons when $DA16 = 0 (MainMenu_LoadIconTilesA, ...
Gfx_16_6980_MainMenu_BallHeadAnim_F0::
    INCBIN "data/bank_16/Gfx_16_6980_MainMenu_BallHeadAnim_F0.2bpp" ; $6980, 512 bytes

; ================================================================================================================
; Gfx_16_6B80_MainMenu_BallHeadAnim_F1
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 32 tiles (512 bytes, INCBIN)
; Shown on: mode $00 state $01 (Main menu - item0 shoot), mode $00 state $02 (Main menu - item1 view), mode $00
;     state $03 (Main menu - item2 arcade), mode $00 state $04 (Main menu - item3 doodle), mode $00 state $05
;     (Main menu - item4 link), mode $00 state $06 (Main menu - item5 special) (+ 1 more)
; Listed in: MainMenu_SlideA_Tbl0, MainMenu_SlideA_Tbl1
; ================================================================================================================
; C: frame 1 of 10 of the camera ball head animation, the head in the centre of the main menu (0x200 bytes = 32 tiles,
; pitch 0x200, copied to $9100 by the page transition A): Tbl0 step 1 and Tbl1 step 3; read by the organic runs (C)
Gfx_16_6B80_MainMenu_BallHeadAnim_F1::
    INCBIN "data/bank_16/Gfx_16_6B80_MainMenu_BallHeadAnim_F1.2bpp" ; $6B80, 512 bytes

; ================================================================================================================
; Gfx_16_6D80_MainMenu_BallHeadAnim_F2
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 32 tiles (512 bytes, INCBIN)
; Shown on: mode $00 state $01 (Main menu - item0 shoot), mode $00 state $02 (Main menu - item1 view), mode $00
;     state $03 (Main menu - item2 arcade), mode $00 state $04 (Main menu - item3 doodle), mode $00 state $05
;     (Main menu - item4 link), mode $00 state $06 (Main menu - item5 special) (+ 1 more)
; Listed in: MainMenu_SlideA_Tbl0, MainMenu_SlideA_Tbl1
; ================================================================================================================
; C: frame 2 of 10 of the camera ball head animation, the head in the centre of the main menu (0x200 bytes = 32 tiles,
; pitch 0x200, copied to $9100 by the page transition A): Tbl0 step 2 and Tbl1 step 2; read by the organic runs (C)
Gfx_16_6D80_MainMenu_BallHeadAnim_F2::
    INCBIN "data/bank_16/Gfx_16_6D80_MainMenu_BallHeadAnim_F2.2bpp" ; $6D80, 512 bytes

; ================================================================================================================
; Gfx_16_6F80_MainMenu_BallHeadAnim_F3
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 32 tiles (512 bytes, INCBIN)
; Shown on: mode $00 state $01 (Main menu - item0 shoot), mode $00 state $02 (Main menu - item1 view), mode $00
;     state $03 (Main menu - item2 arcade), mode $00 state $04 (Main menu - item3 doodle), mode $00 state $05
;     (Main menu - item4 link), mode $00 state $06 (Main menu - item5 special) (+ 1 more)
; Listed in: MainMenu_SlideA_Tbl0, MainMenu_SlideA_Tbl1
; ================================================================================================================
; C: frame 3 of 10 of the camera ball head animation, the head in the centre of the main menu (0x200 bytes = 32 tiles,
; pitch 0x200, copied to $9100 by the page transition A): Tbl0 step 3 and Tbl1 step 1; read by the organic runs (C)
Gfx_16_6F80_MainMenu_BallHeadAnim_F3::
    INCBIN "data/bank_16/Gfx_16_6F80_MainMenu_BallHeadAnim_F3.2bpp" ; $6F80, 512 bytes

; ================================================================================================================
; Gfx_16_7180_MainMenu_BallHeadAnim_F4
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 32 tiles (512 bytes, INCBIN)
; Copied by: MainMenu_LoadIconTilesA (to $9100, $0200 bytes)
; Shown on: mode $00 state $00 (Main menu - init), mode $00 state $01 (Main menu - item0 shoot)
; Listed in: MainMenu_SlideA_Tbl0
; ================================================================================================================
; C: frame 4 of 10 of the camera ball head animation, the head in the centre of the main menu (0x200 bytes = 32 tiles,
; pitch 0x200, copied to $9100 by the page transition A): Tbl0 step 4 (end of the forward sweep); resting tiles when
; $DA16 = 1 or 2 (MainMenu_LoadIconTilesA, 07:7818); read by the organic ...
Gfx_16_7180_MainMenu_BallHeadAnim_F4::
    INCBIN "data/bank_16/Gfx_16_7180_MainMenu_BallHeadAnim_F4.2bpp" ; $7180, 512 bytes

; ================================================================================================================
; Gfx_16_7380_MainMenu_BallHeadAnim_F5_Unref
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 32 tiles (512 bytes, INCBIN)
; Listed in: MainMenu_SlideA_Tbl3
; ================================================================================================================
; I: frame 5 of 10 of the camera ball head animation, the head in the centre of the main menu (0x200 bytes = 32 tiles,
; pitch 0x200, copied to $9100 by the page transition A): Tbl3 step 4 only. Owner (2026-10-14): assets of the camera
; ball head animation that plays when Up / Down is pressed on the main ...
Gfx_16_7380_MainMenu_BallHeadAnim_F5_Unref::
    INCBIN "data/bank_16/Gfx_16_7380_MainMenu_BallHeadAnim_F5_Unref.2bpp" ; $7380, 512 bytes

; ================================================================================================================
; Gfx_16_7580_MainMenu_BallHeadAnim_F6_Unref
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 32 tiles (512 bytes, INCBIN)
; Listed in: MainMenu_SlideA_Tbl2, MainMenu_SlideA_Tbl3
; ================================================================================================================
; I: frame 6 of 10 of the camera ball head animation, the head in the centre of the main menu (0x200 bytes = 32 tiles,
; pitch 0x200, copied to $9100 by the page transition A): Tbl2 step 1 and Tbl3 step 3. Owner (2026-10-14): assets of
; the camera ball head animation that plays when Up / Down is pressed on ...
Gfx_16_7580_MainMenu_BallHeadAnim_F6_Unref::
    INCBIN "data/bank_16/Gfx_16_7580_MainMenu_BallHeadAnim_F6_Unref.2bpp" ; $7580, 512 bytes

; ================================================================================================================
; Gfx_16_7780_MainMenu_BallHeadAnim_F7_Unref
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 32 tiles (512 bytes, INCBIN)
; Listed in: MainMenu_SlideA_Tbl2, MainMenu_SlideA_Tbl3
; ================================================================================================================
; I: frame 7 of 10 of the camera ball head animation, the head in the centre of the main menu (0x200 bytes = 32 tiles,
; pitch 0x200, copied to $9100 by the page transition A): Tbl2 step 2 and Tbl3 step 2. Owner (2026-10-14): assets of
; the camera ball head animation that plays when Up / Down is pressed on ...
Gfx_16_7780_MainMenu_BallHeadAnim_F7_Unref::
    INCBIN "data/bank_16/Gfx_16_7780_MainMenu_BallHeadAnim_F7_Unref.2bpp" ; $7780, 512 bytes

; ================================================================================================================
; Gfx_16_7980_MainMenu_BallHeadAnim_F8_Unref
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 32 tiles (512 bytes, INCBIN)
; Listed in: MainMenu_SlideA_Tbl2, MainMenu_SlideA_Tbl3
; ================================================================================================================
; I: frame 8 of 10 of the camera ball head animation, the head in the centre of the main menu (0x200 bytes = 32 tiles,
; pitch 0x200, copied to $9100 by the page transition A): Tbl2 step 3 and Tbl3 step 1. Owner (2026-10-14): assets of
; the camera ball head animation that plays when Up / Down is pressed on ...
Gfx_16_7980_MainMenu_BallHeadAnim_F8_Unref::
    INCBIN "data/bank_16/Gfx_16_7980_MainMenu_BallHeadAnim_F8_Unref.2bpp" ; $7980, 512 bytes

; ================================================================================================================
; Gfx_16_7B80_MainMenu_BallHeadAnim_F9
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 32 tiles (512 bytes, INCBIN)
; Copied by: MainMenu_LoadIconTilesA (to $9100, $0200 bytes)
; Shown on: mode $00 state $00 (Main menu - init)
; Listed in: MainMenu_SlideA_Tbl2
; ================================================================================================================
; C: frame 9 of 10 of the camera ball head animation, the head in the centre of the main menu (0x200 bytes = 32 tiles,
; pitch 0x200, copied to $9100 by the page transition A): Tbl2 step 4 (no caller); resting tiles when $DA16 >= 3
; (MainMenu_LoadIconTilesA, 07:7827, read by the organic runs); read by the ...
Gfx_16_7B80_MainMenu_BallHeadAnim_F9::
    INCBIN "data/bank_16/Gfx_16_7B80_MainMenu_BallHeadAnim_F9.2bpp" ; $7B80, 512 bytes

; ================================================================================================================
; Map_16_7D80_Mode18_State00_Init
; -- cross-references, generated from the code --
; Data: tile map, 18 rows of 32 (576 bytes, INCBIN)
; Copied by: Mode18_State00_Init (to $9800, $0240 bytes)
; Shown on: mode $18 state $00 (PANORAMA print - init)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode18_State00_Init (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: read in BGB
; in 9 replay(s) of the organic corpus, modes 18 (roms/jp_rev_a/experiments/l3_names/); C: the bytes changed but
; Mode18_State00_Init reads them in this build (coverage call site or loader ...
Map_16_7D80_Mode18_State00_Init::
    INCBIN "data/bank_16/Map_16_7D80_Mode18_State00_Init.tilemap" ; $7D80, 576 bytes

; ================================================================================================================
; Map_16_7FC0_Mode18_State00_Init
; -- cross-references, generated from the code --
; Data: tile map, 2 rows of 32 (64 bytes, INCBIN)
; Copied by: Mode18_State00_Init (to $9800, $0040 bytes)
; Shown on: mode $18 state $00 (PANORAMA print - init)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode18_State00_Init (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: read in BGB
; in 3 replay(s) of the organic corpus, modes 18 (roms/jp_rev_a/experiments/l3_names/); C: the bytes changed but
; Mode18_State00_Init reads them in this build (coverage call site or loader ...
Map_16_7FC0_Mode18_State00_Init::
    INCBIN "data/bank_16/Map_16_7FC0_Mode18_State00_Init.tilemap" ; $7FC0, 64 bytes
