; Game Boy Camera (USA, Europe), bank $2D. Written by tools/make_source.py from roms/us_eu/gbcam_us.sym and the tables of
; roms/us_eu/disasm/ (mgbdis + tools/sym_fix.py). The comment of a label is its tag (C / I / ?) and note; `; $XXXX` is the ROM address.


SECTION "ROM Bank $02d", ROMX[$4000], BANK[$2d]


; ================================================================================================================
; StampCat01_BigStamps_Gfx
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 768 tiles (12288 bytes, INCBIN)
; Shown on: mode $11 state $02 (STAMP tool - setup), mode $11 state $03 (STAMP tool - palette), mode $11 state $04
;     (STAMP tool - place), mode $11 state $08 (STAMP tool - save result)
; Listed in: Stamp_IconSrcGfxTbl, Stamp_PageGfxTbl
; ================================================================================================================
; C: stamp category 1 (big stamps): the stamp tiles, 256 bytes per stamp; the block runs to the next set or name
; (2D:7000), room for 48 stamps (an upper bound)
StampCat01_BigStamps_Gfx::
    INCBIN "data/bank_2d/StampCat01_BigStamps_Gfx.2bpp" ; $4000, 12288 bytes

; ================================================================================================================
; StampCat00_SmallFace_Mask
; -- cross-references, generated from the code --
; Data: binary (4096 bytes, INCBIN)
; Shown on: mode $11 state $02 (STAMP tool - setup), mode $11 state $03 (STAMP tool - palette), mode $11 state $08
;     (STAMP tool - save result)
; Listed in: Stamp_IconSrcMaskTbl
; ================================================================================================================
; C: stamp category 0 (small face parts): the 1bpp masks, 64 bytes per stamp; the block runs to the next set or name
; (2D:8000), room for 64 stamps (an upper bound)
StampCat00_SmallFace_Mask::
    INCBIN "data/bank_2d/StampCat00_SmallFace_Mask.bin" ; $7000, 4096 bytes
