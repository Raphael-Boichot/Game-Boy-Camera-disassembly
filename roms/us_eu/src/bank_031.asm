; Game Boy Camera (USA, Europe), bank $31. Written by tools/make_source.py from roms/us_eu/gbcam_us.sym and the tables of
; roms/us_eu/disasm/ (mgbdis + tools/sym_fix.py). The comment of a label is its tag (C / I / ?) and note; `; $XXXX` is the ROM address.


SECTION "ROM Bank $031", ROMX[$4000], BANK[$31]


; ================================================================================================================
; WildFrame0_Tiles
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 280 tiles (4480 bytes, INCBIN)
; Shown on: mode $1C state $02 (Print one photo - show print screen), mode $1C state $04 (Print one photo -
;     options menu), mode $1C state $05 (Print one photo - option density), mode $1C state $08 (Print one photo -
;     print job)
; Listed in: WildFrame_PageSrcTbl
; ================================================================================================================
; C: sheet tiles 0-279; C: entry 0 of WildFrame_PageSrcTbl points to this page
WildFrame0_Tiles::
    INCBIN "data/bank_31/WildFrame0_Tiles.2bpp" ; $4000, 4480 bytes

; ================================================================================================================
; WildFrame0_LateralStrips
; -- cross-references, generated from the code --
; Data: binary (896 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: sheet tiles 280-335: 4 x 14 lateral strips (README 16.13)
WildFrame0_LateralStrips::
    INCBIN "data/bank_31/WildFrame0_LateralStrips.bin" ; $5180, 896 bytes

; ================================================================================================================
; WildFrame0_TilesTail
; -- cross-references, generated from the code --
; Data: binary (768 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: sheet tiles 336-383
WildFrame0_TilesTail::
    INCBIN "data/bank_31/WildFrame0_TilesTail.bin" ; $5500, 768 bytes

; ================================================================================================================
; WildFrame1_Tiles
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 280 tiles (4480 bytes, INCBIN)
; Shown on: mode $1C state $02 (Print one photo - show print screen), mode $1C state $04 (Print one photo -
;     options menu), mode $1C state $05 (Print one photo - option density), mode $1C state $08 (Print one photo -
;     print job)
; Listed in: WildFrame_PageSrcTbl
; ================================================================================================================
; C: sheet tiles 0-279; C: entry 1 of WildFrame_PageSrcTbl points to this page
WildFrame1_Tiles::
    INCBIN "data/bank_31/WildFrame1_Tiles.2bpp" ; $5800, 4480 bytes

; ================================================================================================================
; WildFrame1_LateralStrips
; -- cross-references, generated from the code --
; Data: binary (896 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: sheet tiles 280-335: 4 x 14 lateral strips (README 16.13); C: entry 1 of WildFrame_PageSrcTbl points to this page
WildFrame1_LateralStrips::
    INCBIN "data/bank_31/WildFrame1_LateralStrips.bin" ; $6980, 896 bytes

; ================================================================================================================
; WildFrame1_TilesTail
; -- cross-references, generated from the code --
; Data: binary (768 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: sheet tiles 336-383
WildFrame1_TilesTail::
    INCBIN "data/bank_31/WildFrame1_TilesTail.bin" ; $6D00, 768 bytes

; ================================================================================================================
; WildFrame2_Tiles
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 256 tiles (4096 bytes, INCBIN)
; Shown on: mode $1C state $02 (Print one photo - show print screen), mode $1C state $04 (Print one photo -
;     options menu), mode $1C state $05 (Print one photo - option density), mode $1C state $08 (Print one photo -
;     print job)
; Listed in: WildFrame_PageSrcTbl
; ================================================================================================================
; C: sheet tiles 0-279; C: entry 2 of WildFrame_PageSrcTbl points to this page
WildFrame2_Tiles::
    INCBIN "data/bank_31/WildFrame2_Tiles.2bpp" ; $7000, 4096 bytes
