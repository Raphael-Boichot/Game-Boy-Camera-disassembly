; Game Boy Camera (USA, Europe), bank $3E. Written by tools/make_source.py from roms/us_eu/gbcam_us.sym and the tables of
; roms/us_eu/disasm/ (mgbdis + tools/sym_fix.py). The comment of a label is its tag (C / I / ?) and note; `; $XXXX` is the ROM address.


SECTION "ROM Bank $03e", ROMX[$4000], BANK[$3e]


; ================================================================================================================
; Gfx_3E_4000_TitleScene
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 224 tiles (3584 bytes, INCBIN)
; Shown on: mode $19 state $01 (Copyright; title scene - title first), mode $19 state $02 (Copyright; title scene
;     - title from menu), mode $19 state $03 (Copyright; title scene - title wait)
; Listed in: Title_SceneTbl
; ================================================================================================================
; C: entry 0 of the {lo,hi,bank} table 08:74DC, 3584 bytes each (constant pitch); C: entry 0 of this build's table
; points here
Gfx_3E_4000_TitleScene::
    INCBIN "data/bank_3e/Gfx_3E_4000_TitleScene.2bpp" ; $4000, 3584 bytes

; ================================================================================================================
; Gfx_3E_4E00_TitleScene
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 224 tiles (3584 bytes, INCBIN)
; Shown on: mode $19 state $01 (Copyright; title scene - title first), mode $19 state $02 (Copyright; title scene
;     - title from menu), mode $19 state $03 (Copyright; title scene - title wait)
; Listed in: Title_SceneTbl
; ================================================================================================================
; C: entry 1 of the {lo,hi,bank} table 08:74DC, 3584 bytes each (constant pitch); C: entry 1 of this build's table
; points here
Gfx_3E_4E00_TitleScene::
    INCBIN "data/bank_3e/Gfx_3E_4E00_TitleScene.2bpp" ; $4E00, 3584 bytes

; ================================================================================================================
; Gfx_3E_5C00_TitleScene
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 224 tiles (3584 bytes, INCBIN)
; Shown on: mode $19 state $01 (Copyright; title scene - title first), mode $19 state $02 (Copyright; title scene
;     - title from menu), mode $19 state $03 (Copyright; title scene - title wait)
; Listed in: Title_SceneTbl
; ================================================================================================================
; C: entry 2 of the {lo,hi,bank} table 08:74DC, 3584 bytes each (constant pitch); C: entry 2 of this build's table
; points here
Gfx_3E_5C00_TitleScene::
    INCBIN "data/bank_3e/Gfx_3E_5C00_TitleScene.2bpp" ; $5C00, 3584 bytes

; ================================================================================================================
; Gfx_3E_6A00_TitleScene
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 224 tiles (3584 bytes, INCBIN)
; Shown on: mode $19 state $01 (Copyright; title scene - title first), mode $19 state $02 (Copyright; title scene
;     - title from menu), mode $19 state $03 (Copyright; title scene - title wait)
; Listed in: Title_SceneTbl
; ================================================================================================================
; C: entry 3 of the {lo,hi,bank} table 08:74DC, 3584 bytes each (constant pitch); C: entry 3 of this build's table
; points here
Gfx_3E_6A00_TitleScene::
    INCBIN "data/bank_3e/Gfx_3E_6A00_TitleScene.2bpp" ; $6A00, 3584 bytes

; ================================================================================================================
; Border18_Tiles
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 96 tiles (1536 bytes, INCBIN)
; Shown on: mode $0A state $02 (VIEW album - setup), mode $0A state $03 (VIEW album - slider browse), mode $0A
;     state $04 (VIEW album - photo arrows), mode $0F state $05 (Delete which photo? - confirm init), mode $12
;     state $11 (Slide-show / animation editor - test start), mode $13 state $03 (Plays the show - play prepare)
;     (+ 5 more)
; Listed in: Border_SrcTbl
; ================================================================================================================
; C: entry 18 of Border_SrcTbl (08:511F); C: entry 18 of Border_SrcTbl points here
Border18_Tiles::
    INCBIN "data/bank_3e/Border18_Tiles.2bpp" ; $7800, 1536 bytes

; ================================================================================================================
; Border18_Map
; Game Boy Camera (international ROM), code not carried from the Japanese layer: Entry 18 of Border_SrcTbl
; (08:511F); C: entry 18 of Border_SrcTbl points here.
; -- cross-references, generated from the code --
; Listed in: Border_SrcTbl
; ================================================================================================================
; C: entry 18 of Border_SrcTbl (08:511F); C: entry 18 of Border_SrcTbl points here
Border18_Map::
    db $00, $01, $01, $01, $01, $02, $03, $04
    db $01, $05, $06, $07, $08, $09, $0a, $01
    db $01, $01, $01, $20, $0b, $0c, $0d, $0d
    db $0d, $0e, $0f, $10, $11, $12, $13, $14
    db $15, $16, $17, $0d, $0d, $0d, $21, $22
    db $1a, $1c, $1d, $1d, $1d, $1d, $1d, $1d
    db $1d, $1d, $1d, $1d, $1d, $1d, $1d, $1d
    db $1d, $1d, $28, $27, $1e, $1f, $1f, $1f
    db $1f, $1f, $1f, $1f, $1f, $1f, $1f, $1f
    db $1f, $1f, $1f, $1f, $1f, $1f, $1f, $29
    db $0b, $18, $23, $22, $0b, $18, $23, $22
    db $0b, $18, $23, $22, $0b, $18, $23, $22
    db $0b, $18, $23, $22, $0b, $18, $23, $22
    db $19, $18, $24, $25, $1a, $1b, $26, $27
    db $1a, $1b, $26, $27, $1a, $1b, $26, $27
    db $1a, $1b, $26, $27, $1a, $1b, $26, $27
    db $1a, $1b, $26, $27, $1a, $1b, $26, $27

    ; padding
    ds $178, $00
