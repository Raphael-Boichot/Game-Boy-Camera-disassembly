; Game Boy Camera (USA, Europe), bank $2E. Written by tools/make_source.py from roms/us_eu/gbcam_us.sym and the tables of
; roms/us_eu/disasm/ (mgbdis + tools/sym_fix.py). The comment of a label is its tag (C / I / ?) and note; `; $XXXX` is the ROM address.


SECTION "ROM Bank $02e", ROMX[$4000], BANK[$2e]


; ================================================================================================================
; StampCat06_07_LettersB_Gfx
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 512 tiles (8192 bytes, INCBIN)
; Shown on: mode $11 state $02 (STAMP tool - setup), mode $11 state $03 (STAMP tool - palette), mode $11 state $04
;     (STAMP tool - place), mode $11 state $08 (STAMP tool - save result)
; Listed in: Stamp_IconSrcGfxTbl, Stamp_PageGfxTbl
; ================================================================================================================
; C: stamp category 6/7 (letters, set B): the stamp tiles, 64 bytes per stamp; the block runs to the next set or name
; (2E:6000), room for 128 stamps (an upper bound)
StampCat06_07_LettersB_Gfx::
    INCBIN "data/bank_2e/StampCat06_07_LettersB_Gfx.2bpp" ; $4000, 8192 bytes

; ================================================================================================================
; StampCat12_13_Kanji_Gfx
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 512 tiles (8192 bytes, INCBIN)
; Shown on: mode $11 state $02 (STAMP tool - setup), mode $11 state $03 (STAMP tool - palette), mode $11 state $04
;     (STAMP tool - place), mode $11 state $08 (STAMP tool - save result)
; Listed in: Stamp_IconSrcGfxTbl, Stamp_PageGfxTbl
; ================================================================================================================
; C: stamp category 12/13 (kanji): the stamp tiles, 64 bytes per stamp; the block runs to the next set or name
; (2E:8000), room for 128 stamps (an upper bound)
StampCat12_13_Kanji_Gfx::
    INCBIN "data/bank_2e/StampCat12_13_Kanji_Gfx.2bpp" ; $6000, 8192 bytes
