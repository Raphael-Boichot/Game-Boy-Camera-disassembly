; Pocket Camera (Japan) (Rev A), bank $33. Written by tools/make_source.py from roms/jp_rev_a/pocketcamera_jp.sym and the tables of
; roms/jp_rev_a/disasm/ (mgbdis + tools/sym_fix.py). The comment of a label is its tag (C / I / ?) and note; `; $XXXX` is the ROM address.


SECTION "ROM Bank $033", ROMX[$4000], BANK[$33]


; ================================================================================================================
; WildFrame5_TilesPart2
; -- cross-references, generated from the code --
; Data: binary (2432 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: sheet tiles 128-279 of wild frame 06 (idx 5, starts at 32:7800): continues WildFrame5_Tiles across the bank 32/33
; boundary (tile 128 = byte $800)
WildFrame5_TilesPart2::
    INCBIN "data/bank_33/WildFrame5_TilesPart2.bin" ; $4000, 2432 bytes

; ================================================================================================================
; WildFrame5_LateralStrips
; -- cross-references, generated from the code --
; Data: binary (896 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: sheet tiles 280-335: 4 x 14 lateral strips, all $FF (README 16.13), tested by blanking (frame 06)
WildFrame5_LateralStrips::
    INCBIN "data/bank_33/WildFrame5_LateralStrips.bin" ; $4980, 896 bytes

; ================================================================================================================
; WildFrame5_TilesTail
; -- cross-references, generated from the code --
; Data: binary (768 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: sheet tiles 336-383: 48 blank tiles ($00, 33:4FF4-4FFF included)
WildFrame5_TilesTail::
    INCBIN "data/bank_33/WildFrame5_TilesTail.bin" ; $4D00, 768 bytes

; ================================================================================================================
; WildFrame6_Tiles
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 280 tiles (4480 bytes, INCBIN)
; Shown on: mode $1C state $02 (Print one photo - show print screen), mode $1C state $04 (Print one photo -
;     options menu), mode $1C state $05 (Print one photo - option density), mode $1C state $08 (Print one photo -
;     print job)
; Listed in: WildFrame_PageSrcTbl
; ================================================================================================================
; C: sheet tiles 0-279
WildFrame6_Tiles::
    INCBIN "data/bank_33/WildFrame6_Tiles.2bpp" ; $5000, 4480 bytes

; ================================================================================================================
; WildFrame6_LateralStrips
; -- cross-references, generated from the code --
; Data: binary (896 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: sheet tiles 280-335: 4 x 14 lateral strips (README 16.13)
WildFrame6_LateralStrips::
    INCBIN "data/bank_33/WildFrame6_LateralStrips.bin" ; $6180, 896 bytes

; ================================================================================================================
; WildFrame6_TilesTail
; -- cross-references, generated from the code --
; Data: binary (768 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: sheet tiles 336-383
WildFrame6_TilesTail::
    INCBIN "data/bank_33/WildFrame6_TilesTail.bin" ; $6500, 768 bytes

; ================================================================================================================
; WildFrame7_Tiles
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 280 tiles (4480 bytes, INCBIN)
; Shown on: mode $1C state $02 (Print one photo - show print screen), mode $1C state $04 (Print one photo -
;     options menu), mode $1C state $05 (Print one photo - option density), mode $1C state $08 (Print one photo -
;     print job)
; Listed in: WildFrame_PageSrcTbl
; ================================================================================================================
; C: sheet tiles 0-279
WildFrame7_Tiles::
    INCBIN "data/bank_33/WildFrame7_Tiles.2bpp" ; $6800, 4480 bytes

; ================================================================================================================
; WildFrame7_LateralStrips
; -- cross-references, generated from the code --
; Data: binary (896 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: sheet tiles 280-335: 4 x 14 lateral strips (README 16.13)
WildFrame7_LateralStrips::
    INCBIN "data/bank_33/WildFrame7_LateralStrips.bin" ; $7980, 896 bytes

; ================================================================================================================
; WildFrame7_TilesTail
; -- cross-references, generated from the code --
; Data: binary (768 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: sheet tiles 336-383
WildFrame7_TilesTail::
    INCBIN "data/bank_33/WildFrame7_TilesTail.bin" ; $7D00, 768 bytes
