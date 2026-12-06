; Game Boy Camera Gold (USA), bank $2F. Written by tools/make_source.py from roms/gold/gbcam_gold.sym and the tables of
; roms/gold/disasm/ (mgbdis + tools/sym_fix.py). The comment of a label is its tag (C / I / ?) and note; `; $XXXX` is the ROM address.


SECTION "ROM Bank $02f", ROMX[$4000], BANK[$2f]


; ================================================================================================================
; StampCat01_BigStamps_Mask
; -- cross-references, generated from the code --
; Data: binary (6144 bytes, INCBIN)
; Shown on: mode $11 state $02, mode $11 state $03, mode $11 state $08
; Listed in: Stamp_IconSrcMaskTbl
; ================================================================================================================
; C: stamp category 1 (big stamps): the 1bpp masks, 128 bytes per stamp; block to 2F:5800, room for 48 stamps (an
; upper bound)
StampCat01_BigStamps_Mask::
    INCBIN "data/bank_2f/StampCat01_BigStamps_Mask.bin" ; $4000, 6144 bytes

; ================================================================================================================
; StampCat14_Symbols_Gfx
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 640 tiles (10240 bytes, INCBIN)
; Shown on: mode $11 state $02, mode $11 state $03, mode $11 state $04, mode $11 state $08
; Listed in: Stamp_IconSrcGfxTbl, Stamp_PageGfxTbl
; ================================================================================================================
; C: stamp category 14 (symbols): the stamp tiles, 64 bytes per stamp; block to 2F:8000, room for 160 stamps (an upper
; bound)
StampCat14_Symbols_Gfx::
    INCBIN "data/bank_2f/StampCat14_Symbols_Gfx.2bpp" ; $5800, 10240 bytes
