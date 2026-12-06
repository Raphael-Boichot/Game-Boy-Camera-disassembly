; Game Boy Camera (USA, Europe), bank $32. Written by tools/make_source.py from roms/us_eu/gbcam_us.sym and the tables of
; roms/us_eu/disasm/ (mgbdis + tools/sym_fix.py). The comment of a label is its tag (C / I / ?) and note; `; $XXXX` is the ROM address.


SECTION "ROM Bank $032", ROMX[$4000], BANK[$32]


; ================================================================================================================
; WildFrame2_TilesPart2
; -- cross-references, generated from the code --
; Data: binary (384 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: sheet tiles 256-279 of wild frame 03 (idx 2, starts at 31:7000): continues WildFrame2_Tiles across the bank 31/32
; boundary (tile 256 = byte $1000)
WildFrame2_TilesPart2::
    INCBIN "data/bank_32/WildFrame2_TilesPart2.bin" ; $4000, 384 bytes

; ================================================================================================================
; WildFrame2_LateralStrips
; -- cross-references, generated from the code --
; Data: binary (896 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: the 4 x 14 lateral strips of wild frame page 2: 2 of 896 bytes differ from the Japanese block, the same strips
WildFrame2_LateralStrips::
    INCBIN "data/bank_32/WildFrame2_LateralStrips.bin" ; $4180, 896 bytes

; ================================================================================================================
; WildFrame2_TilesTail
; -- cross-references, generated from the code --
; Data: binary (768 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: sheet tiles 336-383: 48 blank tiles
WildFrame2_TilesTail::
    INCBIN "data/bank_32/WildFrame2_TilesTail.bin" ; $4500, 768 bytes

; ================================================================================================================
; WildFrame3_Tiles
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 280 tiles (4480 bytes, INCBIN)
; Shown on: mode $1C state $02 (Print one photo - show print screen), mode $1C state $04 (Print one photo -
;     options menu), mode $1C state $05 (Print one photo - option density), mode $1C state $08 (Print one photo -
;     print job)
; Listed in: WildFrame_PageSrcTbl
; ================================================================================================================
; C: sheet tiles 0-279
WildFrame3_Tiles::
    INCBIN "data/bank_32/WildFrame3_Tiles.2bpp" ; $4800, 4480 bytes

; ================================================================================================================
; WildFrame3_LateralStrips
; -- cross-references, generated from the code --
; Data: binary (896 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: sheet tiles 280-335: 4 x 14 lateral strips (README 16.13)
WildFrame3_LateralStrips::
    INCBIN "data/bank_32/WildFrame3_LateralStrips.bin" ; $5980, 896 bytes

; ================================================================================================================
; WildFrame3_TilesTail
; -- cross-references, generated from the code --
; Data: binary (768 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: sheet tiles 336-383
WildFrame3_TilesTail::
    INCBIN "data/bank_32/WildFrame3_TilesTail.bin" ; $5D00, 768 bytes

; ================================================================================================================
; WildFrame4_Tiles
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 280 tiles (4480 bytes, INCBIN)
; Shown on: mode $1C state $02 (Print one photo - show print screen), mode $1C state $04 (Print one photo -
;     options menu), mode $1C state $05 (Print one photo - option density), mode $1C state $08 (Print one photo -
;     print job)
; Listed in: WildFrame_PageSrcTbl
; ================================================================================================================
; C: sheet tiles 0-279; C: entry 4 of WildFrame_PageSrcTbl points to this page
WildFrame4_Tiles::
    INCBIN "data/bank_32/WildFrame4_Tiles.2bpp" ; $6000, 4480 bytes

; ================================================================================================================
; WildFrame4_LateralStrips
; -- cross-references, generated from the code --
; Data: binary (896 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: sheet tiles 280-335: 4 x 14 lateral strips (README 16.13); C: entry 4 of WildFrame_PageSrcTbl points to this page
WildFrame4_LateralStrips::
    INCBIN "data/bank_32/WildFrame4_LateralStrips.bin" ; $7180, 896 bytes

; ================================================================================================================
; WildFrame4_TilesTail
; -- cross-references, generated from the code --
; Data: binary (768 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: sheet tiles 336-383
WildFrame4_TilesTail::
    INCBIN "data/bank_32/WildFrame4_TilesTail.bin" ; $7500, 768 bytes

; ================================================================================================================
; WildFrame5_Tiles
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 128 tiles (2048 bytes, INCBIN)
; Shown on: mode $1C state $02 (Print one photo - show print screen), mode $1C state $04 (Print one photo -
;     options menu), mode $1C state $05 (Print one photo - option density), mode $1C state $08 (Print one photo -
;     print job)
; Listed in: WildFrame_PageSrcTbl
; ================================================================================================================
; C: sheet tiles 0-279; C: entry 5 of WildFrame_PageSrcTbl points to this page
WildFrame5_Tiles::
    INCBIN "data/bank_32/WildFrame5_Tiles.2bpp" ; $7800, 2048 bytes
