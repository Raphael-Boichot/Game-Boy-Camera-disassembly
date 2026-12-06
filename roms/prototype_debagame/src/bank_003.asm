; Pocket Camera Prototype (Japan) ("DEBAGAME"), bank $03. Written by tools/make_source.py from roms/prototype_debagame/pocketcamera_proto.sym and the tables of
; roms/prototype_debagame/disasm/ (mgbdis + tools/sym_fix.py). The comment of a label is its tag (C / I / ?) and note; `; $XXXX` is the ROM address.


SECTION "ROM Bank $003", ROMX[$4000], BANK[$3]


; ================================================================================================================
; BankNumber_03_4000
; -- cross-references, generated from the code --
; Data: 1 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: the bank number, compared by the ROM self-test 00:06F5 (BANK_TEST)
BankNumber_03_4000::
    db $03


; ================================================================================================================
; Gfx_03_4001_FNTOOE3
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 384 tiles (6144 bytes, INCBIN)
; Address taken by: MAKE_EMI, MAKE_GALLERY, MAKE_MOVIE
; ================================================================================================================
; C: FNTOOE3 in both old symbol tables (same bank and address); this build copies the block here: Gfx: 2bpp tiles
; copied to VRAM by 00:0EBF, 00:1D7D, 00:3217
Gfx_03_4001_FNTOOE3::
    INCBIN "data/bank_03/Gfx_03_4001_FNTOOE3.2bpp" ; $4001, 6144 bytes

; ================================================================================================================
; Map_03_5801_BG_MOVIE
; -- cross-references, generated from the code --
; Data: tile map, 18 rows of 32 (576 bytes, INCBIN)
; Address taken by: MAKE_EMI, MAKE_GALLERY, MAKE_MOVIE
; ================================================================================================================
; C: BG_MOVIE in both old symbol tables (same bank and address); this build copies the block here: Map: tile-map rows
; copied to the BG map by 00:0ECB, 00:1D89, 00:3223
Map_03_5801_BG_MOVIE::
    INCBIN "data/bank_03/Map_03_5801_BG_MOVIE.tilemap" ; $5801, 576 bytes

; ================================================================================================================
; Gfx_03_5A41_CONF2
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 384 tiles (6144 bytes, INCBIN)
; Address taken by: MAKE_CONFIG
; ================================================================================================================
; C: CONF2 in both old symbol tables (same bank and address); this build copies the block here: Gfx: 2bpp tiles copied
; to VRAM by 00:1291
Gfx_03_5A41_CONF2::
    INCBIN "data/bank_03/Gfx_03_5A41_CONF2.2bpp" ; $5A41, 6144 bytes

; ================================================================================================================
; Map_03_7241_BG_CONF
; -- cross-references, generated from the code --
; Data: tile map, 18 rows of 32 (576 bytes, INCBIN)
; Address taken by: MAKE_CONFIG
; ================================================================================================================
; C: BG_CONF in both old symbol tables (same bank and address); this build copies the block here: Map: tile-map rows
; copied to the BG map by 00:129D
Map_03_7241_BG_CONF::
    INCBIN "data/bank_03/Map_03_7241_BG_CONF.tilemap" ; $7241, 576 bytes

; ================================================================================================================
; Map_03_7481_BG_F_SCR
; -- cross-references, generated from the code --
; Data: tile map, 18 rows of 32 (576 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: BG_F_SCR in both old symbol tables at this bank and address; a BG map: tile numbers $00-$FF in order (rows 0-7),
; copied by MAKE_CONFIG instead of BG_CONF it shows the configuration tile set as a sheet, digits, Latin letters and
; the kana words of the settings (C, BGB, forced: the operand at 00:1295 ...
Map_03_7481_BG_F_SCR::
    INCBIN "data/bank_03/Map_03_7481_BG_F_SCR.tilemap" ; $7481, 576 bytes

; ================================================================================================================
; Map_03_76C1_BG_EDIT
; -- cross-references, generated from the code --
; Data: tile map, 32 rows of 32 (1024 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: BG_EDIT in both old symbol tables at this bank and address; a BG map of 32 rows: three framed boxes of 11 x 7
; cells (frame tiles $0D-$2F, cells $A0, a few $80 / $81) on the background tile $AA, each with one label tile ($B4,
; $B5, $B6) at its left; copied by MAKE_CONFIG instead of BG_CONF it draws ...
Map_03_76C1_BG_EDIT::
    INCBIN "data/bank_03/Map_03_76C1_BG_EDIT.tilemap" ; $76C1, 1024 bytes

; ================================================================================================================
; Map_03_7AC1_BG_EDITW
; -- cross-references, generated from the code --
; Data: tile map, 1342 bytes (1342 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: BG_EDITW in both old symbol tables at this bank and address; a BG map of 5 rows: a block of tiles $47-$4F,
; $57-$5F, $68-$6F, $78-$7F on the background tile $AC; copied by MAKE_CONFIG instead of BG_CONF it draws that block
; (C, BGB, forced: the operand at 00:1295 patched) (tools/proto_bgb_bgmaps.py, ...
Map_03_7AC1_BG_EDITW::
    INCBIN "data/bank_03/Map_03_7AC1_BG_EDITW.tilemap" ; $7AC1, 1342 bytes

; ================================================================================================================
; BankNumber_03_7FFF
; -- cross-references, generated from the code --
; Data: 1 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: the bank number, compared by the ROM self-test 00:06F5 (BANK_TEST)
BankNumber_03_7FFF::
    db $03
