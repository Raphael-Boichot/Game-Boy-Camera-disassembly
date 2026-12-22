; Pocket Camera Hello Kitty (Japan), bank $16. Written by tools/make_source.py from roms/hello_kitty/pocketcamera_kitty.sym and the tables of
; roms/hello_kitty/disasm/ (mgbdis + tools/sym_fix.py). The comment of a label is its tag (C / I / ?) and note; `; $XXXX` is the ROM address.


SECTION "ROM Bank $016", ROMX[$4000], BANK[$16]


; ================================================================================================================
; Leftover_16_4000_Tiles
; Leftover: 6144 bytes (16:4000-57FF) 384 2bpp tiles, mostly blank, with parts of frames and of kana glyphs (seen
; as tiles); nothing points at them, never read. (I)
; -- cross-references, generated from the code --
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: 6144 bytes (16:4000-57FF) 384 2bpp tiles, mostly blank, with parts of frames and of kana glyphs (seen
; as tiles); nothing points at them, never read
Leftover_16_4000_Tiles::
    db $00, $00, $00, $1f, $00, $1f, $00, $1f, $00, $1f, $00, $1f, $00, $1f, $00, $1f
    db $00, $00, $80, $00, $40, $80, $20, $c0, $10, $e0, $08, $f0, $04, $f8, $00, $fc
    db $00, $00, $00, $1f, $1f, $00, $00, $1f, $00, $1f, $00, $1f, $00, $1f, $00, $1f
    db $00, $00, $00, $80, $80, $40, $40, $a0, $20, $d0, $10, $e8, $08, $f4, $04, $f8
    db $00, $00, $00, $00, $00, $00, $1f, $00, $00, $1f, $1f, $00, $00, $1f, $00, $1f
    db $00, $00, $00, $00, $00, $00, $c0, $00, $30, $c0, $c8, $30, $30, $cc, $0c, $f0
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $1f, $00, $00, $1f
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $f8, $00, $00, $fc

    ; padding
    ds $81, $00

    db $1f, $00, $1f, $00, $1f, $00, $1f, $00, $1f, $00, $1f, $00, $1f, $00, $00, $00
    db $fc, $04, $f8, $08, $f0, $10, $e0, $20, $c0, $40, $80, $80, $00, $00, $00, $00
    db $1f, $00, $1f, $00, $1f, $00, $1f, $00, $1f, $00, $1f, $00, $00, $00, $00, $00
    db $fc, $04, $f8, $08, $f0, $10, $e0, $20, $c0, $80, $00, $00, $00, $00, $00, $00
    db $1f, $00, $1f, $00, $1f, $00, $1f, $00, $00, $00, $00, $00, $00, $00, $00, $04
    db $f8, $08, $f0, $20, $c0, $80, $00, $00, $00, $00, $00, $00, $00, $00, $00, $1f
    db $00, $00, $1f, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $fc
    db $00, $00, $f8

    ; padding
    ds $e9b, $00

    db $01, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $c7

    ; padding
    ds $13, $00

    db $04, $03, $04, $00, $07, $00, $07, $00, $03, $00, $01, $00, $00, $80, $6f, $80
    db $7f, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $fe, $00, $80, $00
    db $c0, $00, $c0, $00, $c0, $00, $c0, $00, $80, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $7e, $00, $7e, $00, $00, $00, $00, $00, $00, $00, $7c, $00
    db $38, $00, $10, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $18, $00, $18, $00, $18, $00, $18, $00, $18, $00, $18, $00, $00, $00, $00, $00
    db $00, $ff, $ff, $80, $ff, $80, $ff, $80, $ff, $80, $ff, $81, $ff, $00, $00, $00
    db $00, $ff, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $ff, $ff, $00, $00, $00
    db $00, $ff, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $f8, $ff, $00, $00, $00
    db $00, $f0, $f0, $10, $f0, $10, $f0, $1c, $f0, $1c, $f0, $1c, $f0, $81, $ff, $81
    db $ff, $81, $ff, $81, $ff, $81, $ff, $81, $ff, $81, $ff, $81, $ff, $03, $03, $1f
    db $03, $1f, $01, $1f, $01, $1f, $03, $1f, $03, $1f, $03, $01, $01, $00, $00, $ff
    db $b8, $ff, $f8, $ff, $c0, $ff, $00, $ff, $00, $ff, $fc, $fc, $fc, $00, $00, $ff
    db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $00, $00, $03, $03, $ff
    db $03, $ff, $00, $ff, $00, $ff, $00, $ff, $07, $ff, $05, $07, $07, $f0, $f0, $ff
    db $f0, $ff, $30, $ff, $e0, $ff, $30, $ff, $b0, $ff, $f0, $f0, $f0, $08, $0f, $88
    db $0f, $88, $0f, $88, $0f, $88, $0f, $88, $0f, $88, $0f, $08, $0f, $1c, $f0, $1c
    db $f0, $1c, $f0, $1c, $f0, $1c, $f0, $1c, $f0, $1c, $f0, $1c, $f0, $81, $ff, $80
    db $ff, $80, $ff, $80, $ff, $80, $ff, $ff, $ff, $1f, $00, $1f, $00, $ff, $ff, $00
    db $ff, $00, $ff, $00, $ff, $00, $ff, $ff, $ff, $ff, $00, $ff, $00, $f8, $ff, $00
    db $ff, $00, $ff, $00, $ff, $00, $ff, $ff, $ff, $ff, $00, $ff, $00, $1c, $f0, $1c
    db $f0, $1c, $f0, $1c, $f0, $1c, $f0, $fc, $f0, $fc, $00, $fc, $00, $01, $01, $1f
    db $01, $1f, $00, $1f, $00, $1f, $01, $1f, $01, $1f, $01, $01, $01, $e0, $e0, $ff
    db $ec, $ff, $6c, $ff, $6c, $ff, $fe, $ff, $fe, $ff, $ac, $ec, $ec, $08, $0f, $88
    db $0f, $88, $0f, $88, $0f, $88, $0f, $88, $0f, $88, $0f, $00, $00, $1c, $f0, $1c
    db $f0, $1c, $f0, $1c, $f0, $1c, $f0, $1c, $f0, $18, $f0, $05, $c3, $00, $00, $00
    db $00, $01, $00, $03, $01, $03, $03, $02, $07, $5e, $3f, $fc, $ff, $f9, $fb, $02
    db $f7, $04, $f6, $0e, $e4, $04, $ec, $ec, $ec, $ec, $0c, $ec, $0c, $fd, $fe, $8b
    db $07, $01, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $2e, $1f, $f4
    db $f8, $20, $c0, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $84, $0f, $0c
    db $0f, $0c, $0f, $0c, $0f, $0c, $0f, $04, $0f, $06, $07, $03, $07, $04, $0c, $0c
    db $04, $f6, $f4, $05, $f6, $03, $f7, $07, $f3, $03, $fb, $fa, $fb, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $80, $80, $00, $00, $00, $00, $00, $03, $01

    ; padding
    ds $10, $00

    db $1f, $03, $1f, $03, $1f, $00, $1f, $03, $1f, $02, $1f, $02, $03, $03, $c0, $c0
    db $ff, $e0, $ff, $ec, $ff, $dc, $ff, $f8, $ff, $dc, $ff, $dc, $6c, $6c, $06, $06
    db $ff, $07, $ff, $01, $ff, $01, $ff, $07, $ff, $07, $ff, $03, $03, $03, $00, $00
    db $ff, $f8, $ff, $80, $ff, $f8, $ff, $f8, $ff, $e0, $ff, $00, $f8, $f8, $03, $03
    db $ff, $01, $ff, $00, $ff, $03, $ff, $09, $ff, $19, $ff, $19, $19, $19, $87, $82
    db $f2, $86, $f6, $16, $f4, $96, $f4, $86, $f4, $b6, $f4, $b6, $b4, $b6, $f6, $f6
    db $02, $f6, $03, $c6, $2f, $9f, $73, $7f, $63, $01, $9d, $01, $f1, $01, $00, $00
    db $00, $00, $80, $00, $e0, $c0, $00, $00, $00, $00, $00, $80, $e0, $e0, $30, $00
    db $38, $70, $78, $70, $38, $70, $70, $30, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $01, $00, $00, $01, $00, $01, $01, $00, $00, $00, $1c, $3e, $0b, $07
    db $06, $0c, $00, $00, $00, $00, $00, $00, $00, $01, $03, $01, $00, $00, $c0, $c1
    db $42, $67, $7f, $3e, $7f, $3a, $5f, $ee, $8e, $c7, $81, $03, $01, $01, $e0, $e0
    db $df, $3f, $e7, $58, $ff, $c0, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $be, $63
    db $ef, $d9, $ef, $1d, $fe, $01, $ff, $02, $fe, $03, $fd, $03, $ed, $13, $01, $01
    db $01, $01, $00, $01, $00, $00, $00, $00, $01, $01, $02, $03, $05, $06, $f7, $08
    db $7e, $89, $ff, $80, $bf, $c1, $df, $60, $fd, $f3, $7f, $ff, $f7, $ef, $fd, $13
    db $bd, $c3, $fe, $83, $fb, $47, $f7, $0e, $de, $fe, $fa, $fe, $f6, $ef, $00, $00
    db $00, $00, $00, $00, $00, $00, $03, $01, $03, $03, $07, $02, $04, $06, $0b, $0c
    db $0f, $08, $0f, $08, $bb, $7c, $c6, $ff, $81, $03, $01, $00, $00, $00, $e7, $ff
    db $ff, $ff, $ff, $f7, $7f, $f7, $ff, $c3, $ff, $c2, $ff, $c1, $5f, $e0, $fa, $f7
    db $fe, $f3, $e5, $fb, $ff, $e9, $5f, $e9, $ff, $0f, $fc, $1f, $e0, $f0, $0e, $04
    db $04, $0c, $04, $0c, $04, $0c, $04, $0c, $0e, $04, $04, $06, $07, $02, $7f, $60
    db $37, $78, $7f, $3f, $3f, $3f, $13, $3f, $32, $1f, $13, $1e, $12, $1e, $40, $e0
    db $80, $c0, $80, $80, $80, $00, $00, $00, $00, $00, $00, $00, $00, $00, $02, $03
    db $03, $01, $00, $01, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $80, $80, $c0, $50, $e0, $7e, $31, $3f, $1f, $00, $00, $00, $00, $32, $1e
    db $16, $3e, $3f, $3e, $72, $67, $c1, $c3, $83, $01, $01, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $80, $00, $80, $80, $c0, $e1, $3f, $7f

    ; padding
    ds $12, $00

    db $88, $70, $f8, $fc, $8f, $ff, $03, $ff, $03, $ff, $01, $ff, $01, $ff, $0e, $1f
    db $37, $79, $c0, $e0, $c0, $80, $80, $00, $80, $00, $00, $80, $a2, $c1, $00, $00
    db $80, $80, $80, $c0, $c0, $40, $40, $60, $20, $60, $20, $60, $e0, $f0, $1f, $ff
    db $36, $ff, $24, $ff, $24, $ff, $1c, $ff, $0c, $ff, $04, $ff, $1f, $ff, $f7, $ff
    db $1c, $ff, $0c, $ff, $07, $ff, $05, $ff, $04, $ff, $0d, $ff, $1f, $ff, $f8, $f8
    db $08, $fc, $04, $fc, $04, $fc, $84, $fc, $84, $fc, $88, $fc, $08, $f8, $f6, $f9
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $f8, $ff
    db $98, $7f, $17, $0f, $0b, $07, $00, $00, $00, $00, $00, $00, $00, $00, $18, $fc
    db $3c, $f6, $e3, $f6, $a2, $c3, $01, $03, $01, $01, $03, $01, $0f, $07, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $5c, $bc, $e8, $f0, $c0, $80, $00, $00
    db $00, $00, $00, $00, $0c, $00, $0a, $1c, $1e, $1c, $1e, $1c, $0c, $1c, $0b, $0c
    db $00, $00, $00, $00, $00, $00, $01, $03, $00, $03, $00, $00, $00, $00, $80, $c0
    db $80, $c0, $80, $c0, $c8, $f0, $f8, $fc, $c0, $c0, $80, $c0, $80, $c0, $00, $00
    db $00, $00, $10, $e0, $f0, $10, $d0, $30, $70, $e0, $00, $00, $00, $00, $0c

    ; padding
    ds $11, $00

    db $04, $03, $03, $07, $01, $01, $01, $03, $02, $03, $03, $06, $06, $0c, $80, $c0
    db $c0, $c0, $f4, $f8, $6e, $9c, $80

    ; padding
    ds $13, $00

    db $04, $03, $7f, $ff, $00, $00, $00, $00, $00, $00, $02, $01, $0b, $07, $5e, $3f
    db $fc, $fe, $e7, $c3, $08, $1c, $10, $38, $a0, $70, $e0, $c0, $40, $80, $00, $00
    db $00, $00, $80, $00, $ef, $ff, $0c, $fe, $1e, $ff, $f7, $ef, $07, $03, $00, $01
    db $00, $00, $00, $00, $71, $e1, $38, $70, $38, $1c, $1e, $8e, $83, $c7, $f3, $e1
    db $78, $f1, $3d, $79, $80, $80, $80, $c0, $40, $c0, $40, $c0, $c0, $c0, $80, $c0
    db $c0, $80, $00, $80, $00, $00, $00, $00, $00, $00, $00, $00, $00, $80, $e1, $c0
    db $61, $ff, $1f, $3f, $1f, $3f, $0f, $1f, $19, $0f, $38, $1f, $30, $7f, $60, $ff
    db $c0, $ff, $00, $ff, $80, $00, $40, $80, $a0, $c0, $c0, $e0, $70, $e0, $3f, $ff
    db $31, $f8, $18, $f8, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $80, $00
    db $80, $c0, $c0, $40, $0c, $1f, $04, $0f, $0c, $07, $04, $07, $04, $07, $04, $07
    db $04, $07, $0c, $07, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff
    db $00, $ff, $00, $ff, $18, $f8, $18, $f8, $18, $f8, $13, $f9, $1e, $ff, $3a, $fc
    db $20, $f0, $70, $e0, $40, $40, $c0, $40, $80, $c0, $80, $80, $00, $00, $00, $00
    db $00, $00, $00, $00, $04, $0f, $08, $0f, $08, $1f, $3f, $1f, $2f, $30, $c0, $60
    db $80, $c0, $80, $00, $01, $ff, $03, $ff, $1f, $fe, $f4, $f8, $c0, $00, $00, $00
    db $00, $00, $00, $00, $e0, $c0, $00, $80, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $f0, $f0, $ff, $f0, $ff, $30, $ff, $e0, $ff, $30, $ff, $b0
    db $ff, $f0, $f0, $f0, $08, $0f, $88, $0f, $88, $0f, $88, $0f, $88, $0f, $88, $0f
    db $88, $0f, $08, $0f, $1c, $f0, $1c, $f0, $1c, $f0, $1c, $f0, $1c, $f0, $1c, $f0
    db $1c, $f0, $1c, $f0

    ; padding
    ds $1e, $00

    db $05, $03, $ff, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $ff, $ff, $ff, $00
    db $ff, $00, $f8, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $ff, $ff, $ff, $00
    db $ff, $00, $19, $f3, $12, $f7, $14, $f6, $0e, $e4, $04, $ec, $ec, $ec, $ec, $0c
    db $ec, $0c, $fd, $fe, $8b, $07, $01, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $2e, $1f, $f4, $f8, $20, $c0, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $ff, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff
    db $ff, $ff, $00, $00, $00, $00, $ff, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff
    db $f8, $ff, $04, $0c, $0c, $04, $f6, $f4, $15, $f6, $13, $f7, $17, $f3, $1b, $f3
    db $1a, $f3, $88, $88, $ff, $8c, $ff, $14, $ff, $98, $ff, $88, $ff, $b0, $ff, $b0
    db $b0, $b0, $08, $0f, $88, $0f, $88, $0f, $88, $0f, $88, $0f, $88, $0f, $88, $0f
    db $08, $0f, $17, $f2, $12, $f6, $16, $f6, $14, $f6, $14, $f6, $14, $f6, $14, $f6
    db $14, $f6, $ff, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $ff, $ff, $ff, $00
    db $ff, $00, $f8, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $ff, $ff, $ff, $00
    db $ff, $00, $16, $f6, $12, $f6, $03, $c6, $2f, $9f, $73, $7f, $63, $01, $9d, $01
    db $f1, $01

    ; padding
    ds $90, $00


; ================================================================================================================
; Gfx_16_5800_Mode04_PlayMenu_State00
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 384 tiles (6144 bytes, INCBIN)
; Shown on: mode $04 state $00
; Listed in: Mode04_State00
; ================================================================================================================
; C: named by the code of Mode04_State00 (07:6C1A); read in the runs by Copy_DEtoHL; first read on the screen
; Mode04_PlayMenu_State00 (trace/read_screens_kitty*.npz); kind T_UI from the evidence of tools/kitty_layout_kinds.py
Gfx_16_5800_Mode04_PlayMenu_State00::
    INCBIN "data/bank_16/Gfx_16_5800_Mode04_PlayMenu_State00.2bpp" ; $5800, 6144 bytes

; ================================================================================================================
; Map_16_7000_PhotoTrain_Page0
; -- cross-references, generated from the code --
; Data: tile map, 32 rows of 32 (1024 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: the map of photo-train page 0: PhotoTrain_LoadPageMap (06:6134) copies $260 bytes (19 rows of 32) from bank $16
; at word 0 of PhotoTrain_LoadPageMap_Tbl6129 ($7000 / $7400 / $7800 / $7C00, page = [wMode07_StateTable_D9FC]) to
; $9800 in Mode08_State00 (code); read in the core link runs ...
Map_16_7000_PhotoTrain_Page0::
    INCBIN "data/bank_16/Map_16_7000_PhotoTrain_Page0.tilemap" ; $7000, 1024 bytes

; ================================================================================================================
; Map_16_7400_PhotoTrain_Page1
; -- cross-references, generated from the code --
; Data: tile map, 32 rows of 32 (1024 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: the map of photo-train page 1: PhotoTrain_LoadPageMap (06:6134) copies $260 bytes (19 rows of 32) from bank $16
; at word 1 of PhotoTrain_LoadPageMap_Tbl6129 ($7000 / $7400 / $7800 / $7C00, page = [wMode07_StateTable_D9FC]) to
; $9800 in Mode08_State00 (code); read only in forced runs so far (a giver ...
Map_16_7400_PhotoTrain_Page1::
    INCBIN "data/bank_16/Map_16_7400_PhotoTrain_Page1.tilemap" ; $7400, 1024 bytes

; ================================================================================================================
; Map_16_7800_PhotoTrain_Page2
; -- cross-references, generated from the code --
; Data: tile map, 32 rows of 32 (1024 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: the map of photo-train page 2: PhotoTrain_LoadPageMap (06:6134) copies $260 bytes (19 rows of 32) from bank $16
; at word 2 of PhotoTrain_LoadPageMap_Tbl6129 ($7000 / $7400 / $7800 / $7C00, page = [wMode07_StateTable_D9FC]) to
; $9800 in Mode08_State00 (code); read only in forced runs so far (a giver ...
Map_16_7800_PhotoTrain_Page2::
    INCBIN "data/bank_16/Map_16_7800_PhotoTrain_Page2.tilemap" ; $7800, 1024 bytes

; ================================================================================================================
; Map_16_7C00_PhotoTrain_Page3
; -- cross-references, generated from the code --
; Data: tile map, 32 rows of 32 (1024 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: the map of photo-train page 3: PhotoTrain_LoadPageMap (06:6134) copies $260 bytes (19 rows of 32) from bank $16
; at word 3 of PhotoTrain_LoadPageMap_Tbl6129 ($7000 / $7400 / $7800 / $7C00, page = [wMode07_StateTable_D9FC]) to
; $9800 in Mode08_State00 (code); read only in forced runs so far (a giver ...
Map_16_7C00_PhotoTrain_Page3::
    INCBIN "data/bank_16/Map_16_7C00_PhotoTrain_Page3.tilemap" ; $7C00, 1024 bytes
