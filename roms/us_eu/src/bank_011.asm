; Game Boy Camera (USA, Europe), bank $11. Written by tools/make_source.py from roms/us_eu/gbcam_us.sym and the tables of
; roms/us_eu/disasm/ (mgbdis + tools/sym_fix.py). The comment of a label is its tag (C / I / ?) and note; `; $XXXX` is the ROM address.


SECTION "ROM Bank $011", ROMX[$4000], BANK[$11]


; ================================================================================================================
; Gfx_11_4000_MainMenu_IconStripB_F4
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 80 tiles (1280 bytes, INCBIN)
; Shown on: mode $00 state $01 (Main menu - item0 shoot), mode $00 state $02 (Main menu - item1 view), mode $00
;     state $03 (Main menu - item2 arcade), mode $00 state $04 (Main menu - item3 doodle), mode $00 state $05
;     (Main menu - item4 link), mode $00 state $06 (Main menu - item5 special) (+ 1 more)
; Listed in: MainMenu_SlideB_Tbl0, MainMenu_SlideB_Tbl3
; ================================================================================================================
; C: frame 4 of 7 of the menu strip B (0x500 bytes = 80 tiles, copied to $9200 by the page transition B; frames 0-3 in
; bank $16 at pitch 0x500, frames 4-6 in bank $11): Tbl0 step 4 and Tbl3 steps 3-4
Gfx_11_4000_MainMenu_IconStripB_F4::
    INCBIN "data/bank_11/Gfx_11_4000_MainMenu_IconStripB_F4.2bpp" ; $4000, 1280 bytes

; ================================================================================================================
; Gfx_11_4500_MainMenu_IconStripB_F5
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 80 tiles (1280 bytes, INCBIN)
; Shown on: mode $00 state $01 (Main menu - item0 shoot), mode $00 state $02 (Main menu - item1 view), mode $00
;     state $03 (Main menu - item2 arcade), mode $00 state $04 (Main menu - item3 doodle), mode $00 state $05
;     (Main menu - item4 link), mode $00 state $06 (Main menu - item5 special) (+ 1 more)
; Listed in: MainMenu_SlideB_Tbl2, MainMenu_SlideB_Tbl3
; ================================================================================================================
; C: frame 5 of 7 of the menu strip B (0x500 bytes = 80 tiles, copied to $9200 by the page transition B; frames 0-3 in
; bank $16 at pitch 0x500, frames 4-6 in bank $11): Tbl2 steps 1-2 and Tbl3 steps 1-2
Gfx_11_4500_MainMenu_IconStripB_F5::
    INCBIN "data/bank_11/Gfx_11_4500_MainMenu_IconStripB_F5.2bpp" ; $4500, 1280 bytes

; ================================================================================================================
; Gfx_11_4A00_MainMenu_IconStripB_F6
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 80 tiles (1280 bytes, INCBIN)
; Copied by: MainMenu_LoadIconTilesB (to $9200, $0500 bytes)
; Shown on: mode $00 state $00 (Main menu - init), mode $00 state $01 (Main menu - item0 shoot), mode $00 state
;     $02 (Main menu - item1 view), mode $00 state $03 (Main menu - item2 arcade)
; Listed in: MainMenu_SlideB_Tbl2
; ================================================================================================================
; C: frame 6 of 7 of the menu strip B (0x500 bytes = 80 tiles, copied to $9200 by the page transition B; frames 0-3 in
; bank $16 at pitch 0x500, frames 4-6 in bank $11): Tbl2 steps 3-4; resting tiles when $DA16 >= 3
; (MainMenu_LoadIconTilesB, 07:785B); L3 same: the readers here (MainMenu_LoadIconTilesB, ...
Gfx_11_4A00_MainMenu_IconStripB_F6::
    INCBIN "data/bank_11/Gfx_11_4A00_MainMenu_IconStripB_F6.2bpp" ; $4A00, 1280 bytes

; ================================================================================================================
; Gfx_11_4F00_MainMenu_LoadBaseTiles
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 16 tiles (256 bytes, INCBIN)
; Copied by: MainMenu_LoadBaseTiles (to $8000, $0300 bytes), Mode00_State00_Init (to $8000, $0300 bytes)
; Shown on: mode $00 state $00 (Main menu - init)
; ================================================================================================================
; C: copied to VRAM/WRAM by MainMenu_LoadBaseTiles, MainMenu_DrawUpperItem0 (roms/jp_rev_a/assets/catalog_jp.csv). L3
; pass 2026-10-26: read in BGB in 203 replay(s) of the organic corpus, modes 00 (roms/jp_rev_a/experiments/l3_names/);
; C: the bytes changed but MainMenu_LoadBaseTiles reads them in this ...
Gfx_11_4F00_MainMenu_LoadBaseTiles::
    INCBIN "data/bank_11/Gfx_11_4F00_MainMenu_LoadBaseTiles.2bpp" ; $4F00, 256 bytes

; ================================================================================================================
; Gfx_11_5000_MainMenu_LoadBaseTiles
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 32 tiles (512 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: far pointer loaded by MainMenu_DrawUpperItem1 (ld a,BANK; ld hl,ADDR; call banked copy/far call). L3 pass
; 2026-10-26: read in BGB in 203 replay(s) of the organic corpus, modes 00 (roms/jp_rev_a/experiments/l3_names/); L3
; relabel: loaded here by MainMenu_LoadBaseTiles (coverage: 512 of 512 read ...
Gfx_11_5000_MainMenu_LoadBaseTiles::
    INCBIN "data/bank_11/Gfx_11_5000_MainMenu_LoadBaseTiles.2bpp" ; $5000, 512 bytes

; ================================================================================================================
; Gfx_11_5200_Mode00_State00_Init
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 16 tiles (256 bytes, INCBIN)
; Copied by: Mode00_State00_Init (to $8600, $0100 bytes)
; Shown on: mode $00 state $00 (Main menu - init)
; ================================================================================================================
; C: far pointer loaded by MainMenu_DrawUpperItem0 (ld a,BANK; ld hl,ADDR; call banked copy/far call); length 512 from
; the nearby ld bc. L3 pass 2026-10-26: read in BGB in 203 replay(s) of the organic corpus, modes 00
; (roms/jp_rev_a/experiments/l3_names/); L3 relabel: loaded here by Mode00_State00_Init ...
Gfx_11_5200_Mode00_State00_Init::
    INCBIN "data/bank_11/Gfx_11_5200_Mode00_State00_Init.2bpp" ; $5200, 256 bytes

; ================================================================================================================
; Gfx_11_5300_MainMenu_LoadBaseTiles
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 16 tiles (256 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: main-menu tiles: read by Mode00_State00_Init (85 bytes), MainMenu_LoadBaseTiles (53), Mode18_State00_Init (36),
; MainMenu_SlideB_Step; MainMenu_DrawUpperItem1 does not read it here; the earlier name
; Gfx_11_5300_MainMenu_DrawUpperItem1
Gfx_11_5300_MainMenu_LoadBaseTiles::
    INCBIN "data/bank_11/Gfx_11_5300_MainMenu_LoadBaseTiles.2bpp" ; $5300, 256 bytes

; ================================================================================================================
; Gfx_11_5400_MainMenuUpperItemFramesA
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 16 tiles (256 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: main-menu tiles (frames of the upper item icons): read by Mode00_State00_Init, MainMenu_LoadBaseTiles and
; MainMenu_SlideB_Step in this build
Gfx_11_5400_MainMenuUpperItemFramesA::
    INCBIN "data/bank_11/Gfx_11_5400_MainMenuUpperItemFramesA.2bpp" ; $5400, 256 bytes

; ================================================================================================================
; Gfx_11_5500_MainMenu_SlideB_Step
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 16 tiles (256 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: main-menu tiles: read by MainMenu_SlideB_Step (66), Mode00_State00_Init (54) and MainMenu_LoadBaseTiles; the
; earlier name Gfx_11_5500_MainMenu_DrawUpperItem0
Gfx_11_5500_MainMenu_SlideB_Step::
    INCBIN "data/bank_11/Gfx_11_5500_MainMenu_SlideB_Step.2bpp" ; $5500, 256 bytes

; ================================================================================================================
; Gfx_11_5600_MainMenu_LoadBaseTiles
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 32 tiles (512 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: main-menu tiles: read by Mode00_State00_Init (175 bytes), MainMenu_LoadBaseTiles (129), Mode18_State00_Init (57);
; the earlier name Gfx_11_5600_MainMenu_DrawUpperItem1
Gfx_11_5600_MainMenu_LoadBaseTiles::
    INCBIN "data/bank_11/Gfx_11_5600_MainMenu_LoadBaseTiles.2bpp" ; $5600, 512 bytes

; ================================================================================================================
; Unused_TCRF_HandNewspaperFrames_Gfx
; Game Boy Camera (international ROM), code not carried from the Japanese layer: Nine sprite frames of a hand
; flipping a newspaper (TCRF B16, Unused Graphic Bank 11): 25 tiles per frame in 512-byte slots at 11:5800 +
; $200*j (j 0-8, the last one cut at 11:693F); arranged by OAM list $BA (OamList_B01_4000_BA, 01:5504, 5 x 5
; sprites 40 x 40 px, attr $10, tile T of slot j = 11:5800+$200*j+16*(T-$50)); frames 0 1 3 7 8 equal the TCRF
; picture pixel for pixel, frames 5 and 6 within 3 px (frame 2 has an extra top row there, frame 4 is clipped and
; lacks its bottom tile row), and every non-blank cell of that picture is a tile of this span; read only in forced
; runs; no code that draws list $BA or loads these slots was found (2026-10-13); owner: yes (2026-10-13, confirmed
; 2026-10-25: "11:5700 is exactly the TCRF image with the tiles reorganised"; the picture is a hand-made assembly
; of these tiles, README 16.24); evidence I (2026-11-02): the name says it is unused / never loaded; that
; something is never used rests on the absence of evidence (the Japanese convention). (I)
; -- cross-references, generated from the code --
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: nine sprite frames of a hand flipping a newspaper (TCRF B16, Unused Graphic Bank 11): 25 tiles per frame in
; 512-byte slots at 11:5800 + $200*j (j 0-8, the last one cut at 11:693F); arranged by OAM list $BA
; (OamList_B01_4000_BA, 01:5504, 5 x 5 sprites 40 x 40 px, attr $10, tile T of slot j = ...
Unused_TCRF_HandNewspaperFrames_Gfx::
    db $7f, $00, $ff, $7f, $ff, $40, $ff, $40, $ff, $40, $ff, $40, $ff, $40, $ff, $40
    db $ff, $00, $ff, $ff, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00
    db $ff, $00, $ff, $ff, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00
    db $ff, $00, $ff, $ff, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00
    db $e0, $00, $f0, $e0, $f0, $20, $f0, $20, $f0, $20, $f0, $20, $f0, $20, $f0, $20
    db $ff, $40, $ff, $40, $ff, $40, $ff, $40, $ff, $40, $ff, $40, $ff, $40, $ff, $40
    db $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00
    db $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00
    db $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00
    db $f0, $20, $f0, $20, $f0, $20, $f0, $20, $f0, $20, $f0, $20, $f0, $20, $f0, $20
    db $ff, $40, $ff, $40, $ff, $40, $ff, $40, $ff, $40, $ff, $40, $ff, $40, $ff, $40
    db $ff, $00, $ff, $00, $ff, $01, $ff, $01, $ff, $01, $ff, $01, $ff, $01, $ff, $01
    db $ff, $00, $ff, $e0, $3f, $f8, $2f, $fc, $27, $ff, $25, $ff, $25, $ff, $24, $ff
    db $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $80, $ff, $80
    db $f0, $20, $f0, $20, $f0, $20, $f0, $20, $f0, $20, $f0, $20, $f0, $20, $f0, $20
    db $ff, $40, $ff, $40, $ff, $40, $ff, $40, $ff, $40, $ff, $7f, $7f, $00, $00, $00
    db $ff, $01, $ff, $01, $ff, $01, $ff, $01, $ff, $03, $ff, $ff, $f2, $3f, $10, $1f
    db $24, $ff, $00, $ff, $00, $d5, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff
    db $ff, $c0, $ff, $c0, $7f, $c0, $7f, $c0, $7f, $c0, $7f, $ff, $7f, $c0, $40, $c0
    db $f0, $20, $f0, $20, $f0, $20, $f0, $20, $f0, $20, $f0, $e0, $f0, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $08, $0f, $06, $07, $03, $03, $02, $03, $02, $03, $01, $01, $00, $00, $00, $00
    db $00, $ff, $cb, $ff, $01, $ff, $00, $ff, $00, $ff, $7d, $ff, $ff, $ff, $7f, $7f
    db $c0, $c0, $80, $80, $00, $00, $80, $80, $80, $80, $c0, $c0, $80, $80, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $7f, $00, $ff, $7f, $ff, $40, $ff, $40, $ff, $40, $ff, $40, $ff, $40, $ff, $40
    db $ff, $00, $ff, $ff, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00
    db $ff, $00, $ff, $ff, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00
    db $ff, $00, $ff, $ff, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00
    db $e0, $00, $f0, $e0, $f0, $20, $f0, $20, $fc, $2c, $fc, $2c, $fc, $2c, $fc, $2c
    db $ff, $40, $ff, $40, $ff, $40, $ff, $40, $ff, $40, $ff, $40, $ff, $40, $ff, $40
    db $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00
    db $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00
    db $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00
    db $fc, $2c, $fc, $2c, $fc, $2c, $fc, $2c, $fc, $2c, $fc, $2c, $fc, $2c, $fc, $2c
    db $ff, $40, $ff, $40, $ff, $40, $ff, $40, $ff, $40, $ff, $40, $ff, $40, $ff, $40
    db $ff, $00, $ff, $00, $ff, $00, $ff, $01, $fe, $03, $fc, $07, $fc, $07, $fe, $07
    db $ff, $00, $ff, $00, $ff, $00, $ff, $b8, $4f, $f8, $27, $fe, $25, $ff, $24, $ff
    db $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $80
    db $fc, $2c, $fc, $2c, $fc, $2c, $fc, $2c, $fc, $2c, $fc, $2c, $fc, $2c, $fc, $2c
    db $ff, $40, $ff, $40, $ff, $40, $ff, $40, $ff, $40, $ff, $7f, $7f, $00, $1f, $1f
    db $ff, $03, $ff, $03, $ff, $03, $ff, $03, $ff, $03, $ff, $ff, $f2, $3f, $f0, $ff
    db $24, $ff, $00, $ff, $00, $ea, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff
    db $ff, $80, $ff, $80, $7f, $c0, $7f, $c0, $7f, $c0, $7f, $ff, $7f, $c0, $7f, $ff
    db $fc, $2c, $fc, $2c, $fc, $2c, $fc, $2c, $fc, $2c, $fc, $ec, $fc, $0c, $fc, $fc
    db $1f, $1f, $1f, $1f, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $f8, $ff, $fe, $ff, $03, $03, $01, $01, $02, $03, $01, $01, $00, $00, $00, $00
    db $00, $ff, $01, $ff, $8b, $ff, $01, $ff, $00, $ff, $01, $ff, $ff, $ff, $7f, $7f
    db $ff, $ff, $ff, $ff, $80, $80, $80, $80, $80, $80, $c0, $c0, $80, $80, $00, $00
    db $fc, $fc, $fc, $fc, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $0f, $00, $1f, $0f, $1f, $08, $1f, $08, $1f, $08, $1f, $08, $1f, $08, $1f, $08
    db $ff, $00, $ff, $ff, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00
    db $ff, $00, $ff, $ff, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00
    db $00, $00, $f8, $f8, $08, $08, $0a, $0a, $0a, $0a, $0a, $0a, $0a, $0a, $0a, $0a
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $1f, $08, $1f, $08, $1f, $08, $1f, $08, $1f, $08, $1f, $08, $1f, $08, $1f, $08
    db $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00
    db $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00
    db $0a, $0a, $0a, $0a, $0a, $0a, $0a, $0a, $0a, $0a, $0a, $0a, $0a, $0a, $0a, $0a
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $1f, $08, $1f, $08, $1f, $08, $1f, $08, $1f, $08, $1f, $08, $1f, $08, $1f, $08
    db $ff, $00, $ff, $00, $ff, $00, $ff, $01, $fe, $03, $fe, $03, $ff, $03, $ff, $01
    db $ff, $00, $ff, $00, $ff, $c0, $7f, $f8, $2f, $fc, $07, $fe, $07, $ff, $85, $ff
    db $0a, $0a, $0a, $0a, $0a, $0a, $0a, $0a, $0a, $0a, $0a, $0a, $0a, $0a, $8a, $8a
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $1f, $08, $1f, $08, $1f, $08, $1f, $08, $1f, $08, $1f, $0f, $1f, $00, $01, $01
    db $ff, $01, $ff, $00, $ff, $00, $ff, $00, $ff, $01, $ff, $ff, $f1, $1f, $f0, $ff
    db $85, $ff, $c0, $ff, $c0, $fa, $c0, $ff, $c0, $ff, $80, $ff, $00, $ff, $00, $ff
    db $8a, $8a, $8a, $8a, $8a, $8a, $8a, $8a, $8a, $8a, $fa, $fa, $82, $82, $fe, $fe
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $01, $01, $01, $01, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $f8, $ff, $fe, $ff, $03, $03, $01, $01, $02, $03, $01, $01, $00, $00, $00, $00
    db $01, $ff, $03, $ff, $a3, $ff, $01, $ff, $00, $ff, $01, $ff, $ff, $ff, $7f, $7f
    db $fe, $fe, $fe, $fe, $80, $80, $80, $80, $80, $80, $c0, $c0, $80, $80, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $01, $00, $03, $01, $03, $01, $03, $01, $03, $01, $03, $01, $03, $01, $03, $01
    db $ff, $00, $ff, $ff, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00
    db $e0, $00, $ff, $ff, $e0, $00, $e0, $00, $e0, $00, $e0, $00, $e0, $00, $e0, $00
    db $00, $00, $e0, $e0, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $03, $01, $03, $01, $03, $01, $03, $01, $03, $01, $03, $01, $03, $01, $03, $01
    db $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00
    db $e0, $00, $e0, $00, $e0, $00, $e0, $00, $e0, $00, $e0, $00, $e0, $00, $e0, $00
    db $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $03, $01, $03, $01, $03, $01, $03, $01, $03, $01, $03, $01, $03, $01, $03, $01
    db $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00
    db $e0, $00, $e0, $00, $e0, $00, $f8, $38, $ec, $7c, $c6, $7e, $c2, $7e, $c1, $7f
    db $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $03, $01, $03, $01, $03, $01, $03, $01, $03, $01, $03, $01, $03, $00, $00, $00
    db $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $ff, $fc, $0f, $3c, $3f
    db $e1, $7f, $e0, $7f, $e0, $7a, $c0, $7f, $c0, $ff, $e0, $ff, $40, $ff, $00, $ff
    db $20, $20, $a0, $a0, $a0, $a0, $a0, $a0, $a0, $a0, $e0, $e0, $80, $80, $e0, $e0
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $3e, $3f, $3f, $3f, $01, $01, $01, $01, $02, $03, $01, $01, $00, $00, $00, $00
    db $01, $ff, $03, $ff, $eb, $ff, $01, $ff, $00, $ff, $01, $ff, $ff, $ff, $7f, $7f
    db $e0, $e0, $e0, $e0, $80, $80, $80, $80, $80, $80, $c0, $c0, $80, $80, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $c0, $c0, $fe, $fe, $c2, $42, $c2, $42, $c2, $42, $c2, $42, $c2, $42, $c2, $42
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $c2, $42, $c2, $42, $c2, $42, $c2, $42, $c2, $42, $c2, $42, $c2, $42, $c2, $42
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $01, $01, $01, $01, $01, $01, $01, $01, $01, $01, $01, $01, $01, $01, $01, $01
    db $c2, $42, $c2, $42, $c2, $42, $da, $5a, $e6, $7e, $e2, $7e, $e2, $7e, $e1, $7f
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $01, $01, $01, $01, $01, $01, $03, $03, $05, $07, $04, $07, $04, $07, $04, $07
    db $f1, $7f, $f0, $7f, $f0, $7e, $f0, $7f, $f0, $ff, $e0, $ff, $00, $ff, $00, $ff
    db $00, $00, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $02, $03, $03, $03, $01, $01, $01, $01, $02, $03, $01, $01, $00, $00, $00, $00
    db $01, $ff, $03, $ff, $eb, $ff, $01, $ff, $00, $ff, $01, $ff, $ff, $ff, $7f, $7f
    db $80, $80, $00, $00, $00, $00, $80, $80, $c0, $c0, $c0, $c0, $80, $80, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $03, $03, $02, $03, $02, $03, $02, $03, $02, $03, $02, $03, $02, $03, $02, $03
    db $ff, $ff, $00, $ff, $00, $ff, $7e, $ff, $7e, $ff, $7e, $ff, $7e, $ff, $7e, $ff
    db $ff, $ff, $00, $ff, $00, $ff, $f8, $ff, $f8, $ff, $00, $ff, $00, $ff, $00, $ff
    db $f0, $f0, $10, $f0, $10, $f0, $10, $f0, $10, $f0, $10, $f0, $10, $f0, $10, $f0
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $02, $03, $02, $03, $02, $03, $02, $03, $02, $03, $02, $03, $02, $03, $02, $03
    db $7e, $ff, $7e, $ff, $7e, $ff, $7e, $ff, $7e, $ff, $7e, $ff, $00, $ff, $00, $ff
    db $7e, $ff, $00, $ff, $7e, $ff, $00, $ff, $7e, $ff, $00, $ff, $00, $ff, $00, $ff
    db $10, $f0, $10, $f0, $10, $f0, $10, $f0, $10, $f0, $10, $f0, $10, $f0, $10, $f0
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $02, $03, $02, $03, $02, $03, $02, $03, $02, $03, $02, $03, $02, $03, $02, $03
    db $00, $ff, $00, $ff, $1f, $ff, $00, $ff, $00, $ff, $00, $ff, $1f, $ff, $00, $ff
    db $00, $ff, $00, $ff, $ff, $ff, $00, $ff, $00, $ff, $00, $ff, $f5, $ff, $00, $ff
    db $10, $f0, $10, $f0, $10, $f0, $10, $f0, $10, $f0, $10, $f0, $10, $f0, $10, $f0
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $02, $03, $02, $03, $02, $03, $02, $03, $02, $03, $02, $03, $03, $03, $00, $00
    db $00, $ff, $00, $ff, $1f, $ff, $00, $ff, $00, $ff, $00, $ff, $ff, $ff, $3c, $3f
    db $00, $ff, $03, $ff, $c4, $ff, $08, $ff, $09, $ff, $09, $ff, $f0, $ff, $20, $ff
    db $10, $f0, $10, $f0, $90, $f0, $90, $f0, $10, $f0, $10, $f0, $f0, $f0, $e0, $e0
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $3e, $3f, $3f, $3f, $01, $01, $01, $01, $02, $03, $01, $01, $00, $00, $00, $00
    db $01, $ff, $03, $ff, $eb, $ff, $01, $ff, $00, $ff, $01, $ff, $ff, $ff, $7f, $7f
    db $e0, $e0, $e0, $e0, $80, $80, $80, $80, $80, $80, $c0, $c0, $80, $80, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $1f, $1f, $10, $1f, $10, $1f, $11, $1f, $11, $1f, $11, $1f, $11, $1f, $11, $1f
    db $ff, $ff, $00, $ff, $00, $ff, $fd, $ff, $fd, $ff, $fc, $ff, $fc, $ff, $fc, $ff
    db $ff, $ff, $00, $ff, $00, $ff, $fc, $ff, $fc, $ff, $00, $ff, $00, $ff, $00, $ff
    db $fc, $fc, $04, $fc, $06, $fe, $06, $fe, $06, $fe, $06, $fe, $06, $fe, $06, $fe
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $11, $1f, $11, $1f, $11, $1f, $11, $1f, $11, $1f, $11, $1f, $10, $1f, $10, $1f
    db $fc, $ff, $fc, $ff, $fc, $ff, $fc, $ff, $fc, $ff, $fc, $ff, $00, $ff, $00, $ff
    db $7f, $ff, $00, $ff, $7f, $ff, $00, $ff, $7f, $ff, $00, $ff, $00, $ff, $00, $ff
    db $06, $fe, $06, $fe, $06, $fe, $06, $fe, $06, $fe, $06, $fe, $06, $fe, $06, $fe
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $10, $1f, $10, $1f, $10, $1f, $10, $1f, $10, $1f, $10, $1f, $10, $1f, $10, $1f
    db $00, $ff, $00, $ff, $7f, $ff, $00, $ff, $00, $ff, $00, $ff, $7f, $ff, $00, $ff
    db $00, $ff, $00, $ff, $ff, $ff, $00, $ff, $00, $ff, $00, $ff, $f2, $ff, $00, $ff
    db $06, $fe, $06, $fe, $86, $fe, $06, $fe, $06, $fe, $06, $fe, $86, $fe, $06, $fe
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $10, $1f, $10, $1f, $10, $1f, $10, $1f, $10, $1f, $10, $1f, $1f, $1f, $01, $01
    db $00, $ff, $00, $ff, $7f, $ff, $00, $ff, $00, $ff, $00, $ff, $ff, $ff, $f8, $ff
    db $00, $ff, $03, $ff, $c6, $ff, $0c, $ff, $0c, $ff, $0c, $ff, $fc, $ff, $10, $ff
    db $06, $fe, $c6, $fe, $26, $fe, $26, $fe, $46, $fe, $46, $fe, $3e, $fe, $3e, $fe
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $01, $01, $01, $01, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $fc, $ff, $fe, $ff, $03, $03, $01, $01, $02, $03, $01, $01, $00, $00, $00, $00
    db $00, $ff, $00, $ff, $a3, $ff, $01, $ff, $00, $ff, $01, $ff, $ff, $ff, $7f, $7f
    db $7e, $fe, $fe, $fe, $80, $80, $80, $80, $80, $80, $c0, $c0, $80, $80, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $ff, $ff, $80, $ff, $80, $ff, $87, $ff, $87, $ff, $87, $ff, $87, $ff, $87, $ff
    db $ff, $ff, $00, $ff, $00, $ff, $fe, $ff, $fe, $ff, $fe, $ff, $fe, $ff, $fe, $ff
    db $ff, $ff, $00, $ff, $00, $ff, $ff, $ff, $ff, $ff, $00, $ff, $00, $ff, $00, $ff
    db $ff, $ff, $00, $ff, $00, $ff, $c0, $ff, $c0, $ff, $00, $ff, $00, $ff, $00, $ff
    db $f0, $f0, $10, $f0, $10, $f0, $1c, $fc, $1c, $fc, $1c, $fc, $1c, $fc, $1c, $fc
    db $87, $ff, $87, $ff, $87, $ff, $87, $ff, $87, $ff, $87, $ff, $80, $ff, $80, $ff
    db $fe, $ff, $fe, $ff, $fe, $ff, $fe, $ff, $fe, $ff, $fe, $ff, $00, $ff, $00, $ff
    db $1f, $ff, $00, $ff, $1f, $ff, $00, $ff, $1f, $ff, $00, $ff, $00, $ff, $00, $ff
    db $f0, $ff, $00, $ff, $f0, $ff, $00, $ff, $f0, $ff, $00, $ff, $00, $ff, $00, $ff
    db $1c, $fc, $1c, $fc, $1c, $fc, $1c, $fc, $1c, $fc, $1c, $fc, $1c, $fc, $1c, $fc
    db $80, $ff, $80, $ff, $80, $ff, $80, $ff, $80, $ff, $80, $ff, $80, $ff, $80, $ff
    db $00, $ff, $00, $ff, $ff, $ff, $00, $ff, $00, $ff, $00, $ff, $ff, $ff, $00, $ff
    db $00, $ff, $00, $ff, $ff, $ff, $00, $ff, $00, $ff, $00, $ff, $fe, $ff, $00, $ff
    db $00, $ff, $00, $ff, $fc, $ff, $00, $ff, $00, $ff, $00, $ff, $2c, $ff, $00, $ff
    db $1c, $fc, $1c, $fc, $1c, $fc, $1c, $fc, $1c, $fc, $1c, $fc, $1c, $fc, $1c, $fc
    db $80, $ff, $80, $ff, $80, $ff, $80, $ff, $80, $ff, $80, $ff, $ff, $ff, $1f, $1f
    db $00, $ff, $00, $ff, $ff, $ff, $00, $ff, $00, $ff, $00, $ff, $ff, $ff, $f0, $ff
    db $00, $ff, $01, $ff, $f2, $ff, $04, $ff, $04, $ff, $04, $ff, $f8, $ff, $10, $ff
    db $00, $ff, $c0, $ff, $20, $ff, $20, $ff, $40, $ff, $40, $ff, $3f, $ff, $3f, $ff
    db $1c, $fc, $1c, $fc, $1c, $fc, $1c, $fc, $1c, $fc, $1c, $fc, $fc, $fc, $fc, $fc
    db $1f, $1f, $1f, $1f, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $f8, $fb, $fe, $ff, $03, $03, $01, $01, $02, $03, $01, $01, $00, $00, $00, $00
    db $00, $ff, $00, $ff, $8b, $ff, $01, $ff, $00, $ff, $01, $ff, $ff, $ff, $7f, $7f
    db $7f, $ff, $ff, $ff, $80, $80, $80, $80, $80, $80, $c0, $c0, $80, $80, $00, $00
    db $fc, $fc, $fc, $fc, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $ff, $ff, $80, $ff, $80, $ff, $87, $ff, $87, $ff, $87, $ff, $87, $ff, $87, $ff
    db $ff, $ff, $00, $ff, $00, $ff, $fe, $ff, $fe, $ff, $fe, $ff, $fe, $ff, $fe, $ff
    db $ff, $ff, $00, $ff, $00, $ff, $ff, $ff, $ff, $ff, $00, $ff, $00, $ff, $00, $ff
    db $ff, $ff, $00, $ff, $00, $ff, $c0, $ff, $c0, $ff, $00, $ff, $00, $ff, $00, $ff
    db $f0, $f0, $10, $f0, $10, $f0, $10, $f0, $10, $f0, $10, $f0, $10, $f0, $10, $f0
    db $87, $ff, $87, $ff, $87, $ff, $87, $ff, $87, $ff, $87, $ff, $80, $ff, $80, $ff
    db $fe, $ff, $fe, $ff, $fe, $ff, $fe, $ff, $fe, $ff, $fe, $ff, $00, $ff, $00, $ff
    db $1f, $ff, $00, $ff, $1f, $ff, $00, $ff, $1f, $ff, $00, $ff, $00, $ff, $00, $ff
    db $f0, $ff, $00, $ff, $f0, $ff, $00, $ff, $f0, $ff, $00, $ff, $00, $ff, $00, $ff
    db $10, $f0, $10, $f0, $10, $f0, $10, $f0, $10, $f0, $10, $f0, $10, $f0, $10, $f0
    db $87, $ff, $87, $ff, $87, $ff, $87, $ff, $87, $ff, $87, $ff, $80, $ff, $80, $ff
    db $fe, $ff, $fe, $ff, $fe, $ff, $fe, $ff, $fe, $ff, $fe, $ff, $00, $ff, $00, $ff
    db $1f, $ff, $00, $ff, $1f, $ff, $00, $ff, $1f, $ff, $00, $ff, $00, $ff, $00, $ff
    db $f0, $ff, $00, $ff, $f0, $ff, $00, $ff, $f0, $ff, $00, $ff, $00, $ff, $00, $ff
    db $10, $f0, $10, $f0, $10, $f0, $10, $f0, $10, $f0, $10, $f0, $10, $f0, $10, $f0
    db $80, $ff, $80, $ff, $80, $ff, $80, $ff, $80, $ff, $80, $ff, $ff, $ff, $00, $00
    db $00, $ff, $00, $ff, $ff, $ff, $00, $ff, $00, $ff, $00, $ff, $ff, $ff, $00, $00
    db $00, $ff, $00, $ff, $f0, $ff, $00, $ff, $00, $ff, $00, $ff, $ff, $ff, $00, $00
    db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $ff, $ff, $00, $00
    db $10, $f0, $10, $f0, $10, $f0, $10, $f0, $10, $f0, $10, $f0, $f0, $f0, $00, $00

    ; padding
    ds $6c0, $00


; ================================================================================================================
; Gfx_11_7000_Mode18_State00_Init
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 32 tiles (512 bytes, INCBIN)
; Copied by: Mode18_State00_Init (to $9000, $0800 bytes)
; Shown on: mode $18 state $00 (PANORAMA print - init)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode18_State00_Init (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: read in BGB
; in 9 replay(s) of the organic corpus, modes 18 (roms/jp_rev_a/experiments/l3_names/); C: the bytes changed but
; Mode18_State00_Init reads them in this build (coverage call site or loader ...
Gfx_11_7000_Mode18_State00_Init::
    INCBIN "data/bank_11/Gfx_11_7000_Mode18_State00_Init.2bpp" ; $7000, 512 bytes

; ================================================================================================================
; Gfx_11_7200_Icon06_5D43
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 16 tiles (256 bytes, INCBIN)
; Shown on: mode $18 state $00 (PANORAMA print - init), mode $18 state $01 (PANORAMA print - pick first), mode $18
;     state $02 (PANORAMA print - pick last)
; Listed in: Mode18_LoadThumb_Tbl5D43
; ================================================================================================================
; C: entry 0 of the {lo,hi,bank} table 06:5D54, 256 bytes each (constant pitch)
Gfx_11_7200_Icon06_5D43::
    INCBIN "data/bank_11/Gfx_11_7200_Icon06_5D43.2bpp" ; $7200, 256 bytes

; ================================================================================================================
; Gfx_11_7300_Icon06_5D43
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 16 tiles (256 bytes, INCBIN)
; Shown on: mode $18 state $00 (PANORAMA print - init), mode $18 state $01 (PANORAMA print - pick first), mode $18
;     state $02 (PANORAMA print - pick last)
; Listed in: Mode18_LoadThumb_Tbl5D43
; ================================================================================================================
; C: entry 1 of the {lo,hi,bank} table 06:5D54, 256 bytes each (constant pitch)
Gfx_11_7300_Icon06_5D43::
    INCBIN "data/bank_11/Gfx_11_7300_Icon06_5D43.2bpp" ; $7300, 256 bytes

; ================================================================================================================
; Gfx_11_7400_Icon06_5D43
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 16 tiles (256 bytes, INCBIN)
; Shown on: mode $18 state $00 (PANORAMA print - init), mode $18 state $01 (PANORAMA print - pick first), mode $18
;     state $02 (PANORAMA print - pick last)
; Listed in: Mode18_LoadThumb_Tbl5D43
; ================================================================================================================
; C: entry 2 of the {lo,hi,bank} table 06:5D54, 256 bytes each (constant pitch)
Gfx_11_7400_Icon06_5D43::
    INCBIN "data/bank_11/Gfx_11_7400_Icon06_5D43.2bpp" ; $7400, 256 bytes

; ================================================================================================================
; Gfx_11_7500_Icon06_5D43
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 16 tiles (256 bytes, INCBIN)
; Shown on: mode $18 state $00 (PANORAMA print - init), mode $18 state $01 (PANORAMA print - pick first), mode $18
;     state $02 (PANORAMA print - pick last)
; Listed in: Mode18_LoadThumb_Tbl5D43
; ================================================================================================================
; C: entry 3 of the {lo,hi,bank} table 06:5D54, 256 bytes each (constant pitch)
Gfx_11_7500_Icon06_5D43::
    INCBIN "data/bank_11/Gfx_11_7500_Icon06_5D43.2bpp" ; $7500, 256 bytes

; ================================================================================================================
; Gfx_11_7600_Icon06_5D43
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 16 tiles (256 bytes, INCBIN)
; Shown on: mode $18 state $00 (PANORAMA print - init), mode $18 state $01 (PANORAMA print - pick first), mode $18
;     state $02 (PANORAMA print - pick last)
; Listed in: Mode18_LoadThumb_Tbl5D43
; ================================================================================================================
; C: entry 6 of the {lo,hi,bank} table 06:5D54, 256 bytes each (constant pitch)
Gfx_11_7600_Icon06_5D43::
    INCBIN "data/bank_11/Gfx_11_7600_Icon06_5D43.2bpp" ; $7600, 256 bytes

; ================================================================================================================
; Gfx_11_7000_Mode18_State00_Init_Part7700
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 16 tiles (256 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: copied to VRAM/WRAM by Compose_DrawJitter (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: read in BGB
; in 9 replay(s) of the organic corpus, modes 18 (roms/jp_rev_a/experiments/l3_names/); L3 relabel: loaded here by
; Mode18_State00_Init (coverage: 256 of 256 read bytes); the Japanese name ...
Gfx_11_7000_Mode18_State00_Init_Part7700::
    INCBIN "data/bank_11/Gfx_11_7000_Mode18_State00_Init_Part7700.2bpp" ; $7700, 256 bytes

; ================================================================================================================
; Gfx_11_7800_Mode18_State00_Init
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 68 tiles (1088 bytes, INCBIN)
; Copied by: Mode18_State00_Init (to $8800, $0800 bytes)
; Shown on: mode $18 state $00 (PANORAMA print - init), mode $18 state $01 (PANORAMA print - pick first), mode $18
;     state $02 (PANORAMA print - pick last)
; Address taken by: Mode18_DrawSlotNumber, Mode18_LoadTileIndexed
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode18_State00_Init (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: read in BGB
; in 9 replay(s) of the organic corpus, modes 18 (roms/jp_rev_a/experiments/l3_names/); C: the bytes changed but
; Mode18_State00_Init reads them in this build (coverage call site or loader ...
Gfx_11_7800_Mode18_State00_Init::
    INCBIN "data/bank_11/Gfx_11_7800_Mode18_State00_Init.2bpp" ; $7800, 1088 bytes

; ================================================================================================================
; Gfx_11_7C40_Mode18_DrawThumbFrame
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 12 tiles (192 bytes, INCBIN)
; Copied by: Mode18_DrawSlotNumber (to $8c20, $0010 bytes), Mode18_DrawSlotNumber (to $8c50, $0010 bytes),
;     Mode18_DrawSlotNumber (to $8c60, $0010 bytes)
; Shown on: mode $18 state $00 (PANORAMA print - init), mode $18 state $01 (PANORAMA print - pick first), mode $18
;     state $02 (PANORAMA print - pick last)
; Address taken by: Mode18_DrawSlotNumber
; ================================================================================================================
; C: far pointer loaded by Mode18_DrawSlotNumber (ld a,BANK; ld hl,ADDR; call banked copy/far call). L3 pass
; 2026-10-26: read in BGB in 9 replay(s) of the organic corpus, modes 18 (roms/jp_rev_a/experiments/l3_names/)
Gfx_11_7C40_Mode18_DrawThumbFrame::
    INCBIN "data/bank_11/Gfx_11_7C40_Mode18_DrawThumbFrame.2bpp" ; $7C40, 192 bytes

; ================================================================================================================
; Gfx_11_7D00_Icon06_5D43
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 16 tiles (256 bytes, INCBIN)
; Shown on: mode $18 state $00 (PANORAMA print - init), mode $18 state $01 (PANORAMA print - pick first), mode $18
;     state $02 (PANORAMA print - pick last)
; Listed in: Mode18_LoadThumb_Tbl5D43
; ================================================================================================================
; C: entry 5 of the {lo,hi,bank} table 06:5D54, 256 bytes each (constant pitch)
Gfx_11_7D00_Icon06_5D43::
    INCBIN "data/bank_11/Gfx_11_7D00_Icon06_5D43.2bpp" ; $7D00, 256 bytes

; ================================================================================================================
; Gfx_11_7E00_Icon06_5D43
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 16 tiles (256 bytes, INCBIN)
; Shown on: mode $18 state $00 (PANORAMA print - init), mode $18 state $01 (PANORAMA print - pick first), mode $18
;     state $02 (PANORAMA print - pick last)
; Listed in: Mode18_LoadThumb_Tbl5D43
; ================================================================================================================
; C: entry 7 of the {lo,hi,bank} table 06:5D54, 256 bytes each (constant pitch)
Gfx_11_7E00_Icon06_5D43::
    INCBIN "data/bank_11/Gfx_11_7E00_Icon06_5D43.2bpp" ; $7E00, 256 bytes

; ================================================================================================================
; Gfx_11_7800_Compose_DrawJitter_Part7F00
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 16 tiles (256 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: copied to VRAM/WRAM by Compose_DrawJitter (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: read in BGB
; in 9 replay(s) of the organic corpus, modes 18 (roms/jp_rev_a/experiments/l3_names/)
Gfx_11_7800_Compose_DrawJitter_Part7F00::
    INCBIN "data/bank_11/Gfx_11_7800_Compose_DrawJitter_Part7F00.2bpp" ; $7F00, 256 bytes
