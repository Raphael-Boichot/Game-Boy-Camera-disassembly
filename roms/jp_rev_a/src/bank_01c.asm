; Pocket Camera (Japan) (Rev A), bank $1C. Written by tools/make_source.py from roms/jp_rev_a/pocketcamera_jp.sym and the tables of
; roms/jp_rev_a/disasm/ (mgbdis + tools/sym_fix.py). The comment of a label is its tag (C / I / ?) and note; `; $XXXX` is the ROM address.


SECTION "ROM Bank $01c", ROMX[$4000], BANK[$1c]

    ; padding
    ds $10, $00


; ================================================================================================================
; Sheet_MenusShootMenu_1C_4010
; -- cross-references, generated from the code --
; Data: binary (561 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: Spriter's Resource sheet "Menus - Shoot Menu", 49 tiles | also inside record 1 of page 1 of Parlor_PageTbl
; (1C:4000 +$0800 -> $9000, C). L3 pass 2026-10-26: read in BGB in 24 replay(s) of the organic corpus, modes 01
; (roms/jp_rev_a/experiments/l3_names/)
Sheet_MenusShootMenu_1C_4010::
    INCBIN "data/bank_1c/Sheet_MenusShootMenu_1C_4010.bin" ; $4010, 561 bytes

; ================================================================================================================
; Gfx_1C_4241_Parlor_Page1
; Inside record 1 of page 1 (1C:4000 +$0800 -> $9000, VRAM $9241 onward) of Parlor_PageTbl (04:7436), loaded by
; Parlor_LoadPage; load extent from the code and the coverage log (every byte of the record is read), content =
; tile data by its look (I).
; -- cross-references, generated from the code --
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: inside record 1 of page 1 (1C:4000 +$0800 -> $9000, VRAM $9241 onward) of Parlor_PageTbl (04:7436), loaded by
; Parlor_LoadPage; load extent from the code and the coverage log (every byte of the record is read), content = tile
; data by its look (I)
Gfx_1C_4241_Parlor_Page1::
    db $80, $80, $00, $00, $00, $00, $ff, $00, $00, $ff, $00, $ff, $00, $ff, $ff, $a0
    db $c0, $81, $21, $00, $00, $00, $ff, $00, $00, $ff, $00, $ff, $00, $ff, $ff, $14
    db $94, $0f, $0b, $00, $00, $00, $ff, $00, $00, $ff, $00, $ff, $00, $ff, $ff, $35
    db $24, $3c, $18, $00, $00, $00, $ff, $00, $00, $ff, $00, $ff, $00, $ff, $ff, $00
    db $00, $00, $00, $00, $00, $00, $ff, $00, $00, $ff, $00, $ff, $00, $ff, $ff, $30
    db $88, $30, $88, $30, $88, $38, $87, $38, $80, $3f, $80, $3f, $80, $7f, $ff, $ff
    db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $00
    db $00, $00, $00, $00, $00, $00, $80, $80, $40, $40, $40, $40, $40, $40, $40, $c2
    db $c2, $81, $81, $80, $80, $c3, $c7, $84, $88, $88, $88, $80, $80, $c0, $80, $13
    db $0b, $90, $90, $10, $10, $13, $13, $90, $90, $10, $10, $10, $10, $93, $17, $04
    db $04, $3f, $3f, $04, $04, $04, $04, $3f, $3f, $04, $04, $04, $04, $3e, $1f, $e0
    db $1f, $ff, $00, $ff, $00, $ff, $00, $fc, $00, $fc, $03, $ff, $00, $ff, $00, $20
    db $20, $20, $10, $d0, $d0, $70, $30, $30, $20, $e0, $c0, $00, $00, $00, $00, $04
    db $04, $08, $08, $03, $01, $02, $02, $01, $02, $00, $01, $00, $00, $00, $00, $11
    db $11, $11, $11, $11, $11, $11, $11, $12, $11, $91, $8a, $00, $00, $00, $00, $20
    db $20, $20, $20, $20, $20, $20, $20, $36, $24, $01, $13, $00, $00, $00, $00, $10
    db $10, $11, $12, $22, $21, $21, $21, $4b, $47, $75, $79, $00, $00, $00, $00, $7f
    db $7f, $08, $08, $08, $08, $10, $08, $10, $10, $10, $20, $00, $00, $00, $00, $08
    db $08, $38, $18, $48, $68, $08, $08, $08, $08, $08, $08, $00, $00, $00, $00, $09
    db $09, $0a, $0a, $0c, $0c, $10, $08, $10, $10, $10, $20, $00, $00, $00, $00, $01
    db $02, $0a, $0c, $00, $00, $00, $00, $80, $80, $00, $00, $00, $00, $c0, $c0, $04
    db $02, $18, $1c, $00, $00, $00, $00, $af, $af, $a1, $a1, $02, $02, $c3, $c3, $04
    db $04, $1f, $1f, $00, $00, $00, $00, $00, $00, $91, $91, $11, $91, $17, $17, $18
    db $08, $20, $30, $00, $00, $00, $00, $00, $00, $27, $23, $24, $24, $20, $21, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $08, $08, $08, $08, $10, $08, $30
    db $20, $e0, $c0, $00, $00, $00, $00, $00, $00, $3e, $3e, $00, $00, $00, $00, $01
    db $02, $80, $81, $00, $00, $00, $00, $00, $00, $02, $02, $04, $02, $04, $04, $20
    db $40, $1f, $3f, $00, $00, $00, $00, $00, $00, $7f, $7f, $01, $01, $01, $01, $ff
    db $03, $e0, $1f, $ff, $00, $ff, $03, $e0, $1f, $ff, $00, $ff, $01, $e0, $1f, $00
    db $02, $00, $02, $00, $02, $00, $02, $00, $02, $00, $02, $00, $02, $00, $02, $00
    db $00, $00, $00, $80, $80, $80, $80, $80, $80, $80, $80, $00, $80, $80, $00, $00
    db $00, $10, $10, $1f, $1f, $10, $10, $20, $10, $00, $20, $01, $00, $00, $01, $00
    db $00, $00, $00, $00, $00, $00, $00, $28, $28, $29, $29, $29, $29, $02, $01, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $9f, $9f, $04, $04, $04, $04, $02
    db $02, $04, $04, $38, $38, $04, $04, $04, $04, $7f, $7f, $04, $04, $08, $04, $80
    db $80, $00, $00, $00, $00, $c0, $c0, $20, $20, $20, $10, $d0, $d0, $70, $30, $0f
    db $0f, $01, $01, $02, $02, $03, $83, $84, $04, $08, $08, $03, $01, $02, $02, $10
    db $10, $08, $08, $08, $08, $09, $08, $0e, $0f, $18, $30, $20, $40, $40, $40

    ; padding
    ds $10, $00


; ================================================================================================================
; Gfx_1C_44B0_Parlor_Page1
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 28 tiles (448 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: inside record 1 of page 1 (1C:4000 +$0800 -> $9000, VRAM $94B0 onward) of Parlor_PageTbl (04:7436), loaded by
; Parlor_LoadPage; load extent from the code and the coverage log (every byte of the record is read), content = tile
; data by its look (I)
Gfx_1C_44B0_Parlor_Page1::
    INCBIN "data/bank_1c/Gfx_1C_44B0_Parlor_Page1.2bpp" ; $44B0, 448 bytes

; ================================================================================================================
; Sheet_MenusShootMenu_1C_4670
; Spriter's Resource sheet "Menus - Shoot Menu", 151 tiles | also inside record 1 of page 1 of Parlor_PageTbl
; (1C:4000 +$0800 -> $9000, C).
; -- cross-references, generated from the code --
; Listed in: Parlor_PageTbl
; ================================================================================================================
; C: Spriter's Resource sheet "Menus - Shoot Menu", 151 tiles | also inside record 1 of page 1 of Parlor_PageTbl
; (1C:4000 +$0800 -> $9000, C). L3 pass 2026-10-26: read in BGB in 24 replay(s) of the organic corpus, modes 01
; (roms/jp_rev_a/experiments/l3_names/)
Sheet_MenusShootMenu_1C_4670::
    db $3f, $87, $30, $88, $30, $88, $30, $88, $30, $88, $30, $88, $30, $88, $30, $88
    db $80, $ff, $40, $ff, $20, $7f, $40, $ff, $c0, $7f, $00, $00, $ff, $00, $ff, $00
    db $33, $3f, $00, $60, $d1, $fa, $ff, $7f, $b5, $6e, $00, $00, $ff, $00, $ff, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $01, $02, $00, $00, $ff, $00, $ff, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $ff, $00, $ff, $00
    db $00, $00, $00, $00, $00, $00, $11, $02, $3a, $17, $00, $00, $ff, $00, $ff, $00
    db $00, $18, $18, $08, $70, $78, $78, $d0, $d8, $d0, $00, $00, $ff, $00, $ff, $00
    db $04, $fe, $04, $fc, $0a, $fc, $0e, $fe, $07, $fd, $00, $00, $ff, $00, $ff, $00
    db $04, $03, $04, $03, $f0, $0f, $00, $ff, $00, $ff, $00, $00, $ff, $00, $ff, $00
    db $e0, $00, $ee, $10, $d0, $0f, $88, $07, $02, $c1, $00, $00, $ff, $00, $ff, $00
    db $0f, $00, $ef, $10, $0f, $e0, $43, $84, $00, $0c, $00, $00, $ff, $00, $ff, $00
    db $00, $c0, $20, $c0, $00, $ff, $00, $ff, $01, $fe, $00, $00, $ff, $00, $ff, $00
    db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $00, $ff, $00, $ff, $00
    db $38, $8f, $30, $8f, $38, $87, $3c, $83, $3e, $81, $3f, $80, $3f, $80, $3f, $80
    db $0c, $07, $0c, $07, $0c, $07, $08, $0f, $18, $0f, $10, $1f, $60, $3f, $40, $ff
    db $14, $c0, $7c, $9c, $9c, $bc, $00, $ac, $40, $80, $80, $40, $40, $40, $15, $68
    db $00, $00, $00, $00, $00, $00, $20, $40, $6c, $78, $fc, $78, $c8, $48, $00, $00
    db $50, $f0, $f0, $f0, $e8, $f8, $f8, $f8, $d0, $f0, $d0, $70, $10, $e0, $00, $00
    db $01, $03, $07, $03, $03, $07, $03, $03, $03, $01, $01, $01, $80, $01, $00, $00
    db $30, $10, $10, $10, $08, $10, $08, $10, $1e, $11, $37, $1f, $b5, $6f, $a1, $fc
    db $bc, $be, $b6, $84, $80, $80, $40, $c0, $40, $e0, $30, $f0, $1d, $f8, $03, $ff
    db $10, $0f, $20, $1f, $40, $3f, $00, $ff, $00, $ff, $00, $ff, $10, $0f, $04, $03
    db $00, $38, $48, $30, $40, $30, $01, $60, $04, $43, $d0, $0f, $ee, $10, $e0, $00
    db $00, $1c, $12, $0c, $02, $0c, $80, $06, $20, $c2, $07, $f0, $cf, $30, $0f, $00
    db $78, $ff, $20, $7f, $20, $3f, $50, $1f, $50, $ff, $e8, $ff, $98, $2f, $0c, $07
    db $9a, $cd, $f8, $70, $30, $10, $00, $00, $00, $00, $00, $00, $00, $60, $c0, $40
    db $01, $03, $00, $00, $1a, $10, $1e, $3e, $3e, $3e, $24, $06, $00, $00, $00, $00
    db $08, $3c, $30, $f8, $b8, $50, $30, $10, $00, $30, $30, $20, $a0, $20, $b0, $e0
    db $3d, $0b, $0c, $07, $08, $04, $44, $84, $c2, $84, $c0, $86, $c3, $02, $01, $03
    db $38, $70, $40, $e0, $80, $80, $02, $86, $83, $47, $63, $47, $04, $62, $10, $20
    db $f4, $f8, $19, $fe, $31, $e1, $40, $c0, $80, $c0, $80, $80, $ac, $86, $bc, $be
    db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $1f, $10, $0f, $10, $0f
    db $00, $ff, $00, $ff, $80, $7f, $40, $3f, $00, $3f, $01, $3e, $02, $3c, $04, $38
    db $00, $ff, $00, $ff, $01, $fe, $02, $fc, $00, $fc, $00, $fc, $80, $7c, $00, $3c
    db $08, $f0, $04, $f8, $02, $fc, $00, $ff, $00, $ff, $00, $ff, $21, $c0, $00, $c0
    db $10, $9f, $10, $9f, $50, $9f, $08, $df, $88, $5f, $58, $4f, $18, $0f, $28, $1f
    db $40, $24, $00, $24, $02, $24, $10, $26, $06, $32, $12, $32, $23, $10, $01, $16
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $80, $80, $80, $88, $f0, $2d, $1e
    db $00, $60, $20, $60, $00, $60, $00, $60, $3f, $7f, $43, $e1, $47, $83, $07, $06
    db $02, $03, $02, $03, $03, $02, $03, $02, $02, $ff, $81, $ff, $01, $80, $58, $f8
    db $40, $20, $20, $40, $40, $40, $80, $40, $01, $c0, $c1, $81, $07, $83, $1e, $4c
    db $02, $62, $24, $42, $42, $44, $84, $44, $4c, $84, $c0, $8c, $88, $80, $c0, $80
    db $06, $fc, $04, $fc, $08, $fc, $08, $f8, $08, $f8, $10, $f8, $18, $f0, $0f, $ff
    db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $07, $f8, $08, $f0, $08, $f0
    db $60, $3f, $20, $3f, $20, $3f, $20, $3f, $20, $3f, $b0, $1f, $10, $9f, $10, $9f
    db $80, $12, $09, $92, $12, $89, $00, $89, $41, $89, $84, $49, $44, $49, $29, $44
    db $09, $0d, $00, $19, $61, $30, $e0, $c0, $80, $00, $00, $00, $00, $00, $00, $00
    db $c0, $80, $80, $80, $80, $00, $01, $00, $00, $ff, $38, $e0, $00, $20, $40, $20
    db $01, $01, $00, $01, $00, $00, $a0, $c0, $41, $3e, $07, $03, $00, $03, $02, $03
    db $08, $d0, $0c, $d8, $d8, $96, $92, $91, $20, $90, $00, $30, $10, $20, $00, $20
    db $c4, $88, $80, $88, $10, $88, $89, $10, $10, $11, $01, $31, $12, $21, $21, $22
    db $00, $ff, $00, $ff, $01, $ff, $01, $ff, $01, $ff, $02, $ff, $03, $fe, $04, $fe
    db $42, $81, $00, $c1, $20, $c1, $10, $e1, $0c, $f3, $00, $ff, $00, $ff, $00, $ff
    db $80, $ff, $80, $ff, $80, $ff, $c0, $7f, $40, $7f, $40, $7f, $40, $7f, $60, $3f
    db $00, $80, $08, $84, $84, $04, $00, $04, $02, $24, $14, $22, $24, $12, $10, $12
    db $f1, $f0, $f0, $f1, $f1, $f1, $13, $e1, $00, $03, $43, $02, $66, $c3, $05, $07
    db $0f, $0f, $0f, $0f, $0f, $0f, $08, $07, $00, $00, $00, $00, $00, $00, $80, $c0
    db $f0, $f8, $f2, $f9, $f3, $fa, $06, $02, $03, $00, $00, $00, $00, $00, $03, $01
    db $cf, $4f, $4f, $4f, $47, $4f, $40, $40, $20, $40, $46, $22, $07, $22, $00, $30
    db $10, $f1, $20, $f3, $33, $e2, $26, $e2, $44, $e2, $62, $c4, $44, $c4, $88, $c4
    db $00, $ff, $00, $ff, $c0, $3f, $10, $0f, $08, $07, $08, $07, $08, $07, $70, $8f
    db $f0, $0f, $e6, $01, $f0, $00, $88, $30, $24, $18, $12, $0c, $01, $86, $00, $83
    db $04, $83, $80, $07, $88, $07, $80, $0f, $60, $9f, $00, $ff, $00, $ff, $00, $ff
    db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $80, $ff, $80, $ff
    db $04, $87, $02, $83, $02, $83, $03, $81, $81, $81, $81, $81, $00, $81, $00, $80
    db $45, $00, $59, $80, $e8, $d0, $f0, $f8, $fc, $f8, $f0, $f8, $f0, $f8, $f9, $d0
    db $04, $0e, $20, $14, $35, $1e, $2f, $1f, $1d, $0c, $1d, $0c, $1f, $0f, $1f, $0e
    db $80, $c3, $19, $10, $b0, $f0, $f8, $f0, $f8, $f0, $f8, $f0, $f8, $f0, $f8, $d0
    db $01, $d8, $04, $c9, $5f, $a5, $5f, $9f, $1d, $cc, $8d, $cc, $8f, $cf, $4f, $ce
    db $02, $fe, $06, $fc, $04, $fc, $04, $fc, $08, $fc, $08, $f8, $10, $f8, $18, $f0
    db $00, $ff, $00, $ff, $70, $8f, $08, $07, $08, $07, $08, $07, $30, $0f, $80, $7f
    db $04, $83, $08, $87, $90, $0f, $21, $1e, $04, $38, $d8, $20, $e0, $00, $f3, $00
    db $3f, $c0, $8f, $00, $1f, $00, $27, $10, $13, $60, $00, $e3, $00, $c3, $44, $83
    db $00, $ff, $03, $fc, $18, $e0, $20, $c0, $20, $c0, $20, $c0, $12, $e1, $00, $ff
    db $c0, $7f, $c0, $ff, $20, $7f, $30, $1f, $18, $0f, $08, $8f, $04, $8f, $04, $87
    db $46, $3f, $82, $01, $80, $98, $10, $90, $91, $10, $18, $91, $08, $99, $cd, $6c
    db $00, $00, $04, $08, $1d, $08, $00, $19, $00, $19, $18, $09, $08, $08, $0c, $08
    db $c0, $00, $87, $c2, $06, $84, $00, $0c, $0c, $08, $0c, $08, $00, $0c, $82, $04
    db $b6, $f8, $a0, $d8, $11, $b1, $22, $21, $02, $63, $c1, $62, $82, $61, $40, $b1
    db $00, $ff, $00, $ff, $01, $ff, $01, $ff, $01, $ff, $03, $fe, $03, $fe, $02, $fe
    db $00, $ff, $00, $ff, $00, $ff, $12, $e1, $20, $c1, $00, $c1, $42, $81, $42, $81
    db $00, $c3, $22, $c1, $12, $e1, $88, $71, $49, $30, $27, $18, $0f, $00, $8f, $00
    db $00, $ff, $1c, $e3, $23, $c0, $00, $c0, $00, $c0, $20, $c0, $0c, $f0, $01, $fe
    db $c0, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff
    db $39, $f9, $e6, $c3, $0c, $07, $08, $0f, $18, $8f, $d0, $9f, $b0, $9f, $60, $3f
    db $00, $ff, $03, $ff, $9d, $fe, $78, $e0, $01, $00, $01, $01, $01, $01, $18, $e0
    db $c6, $e3, $e1, $33, $38, $71, $78, $f0, $d0, $f0, $90, $f0, $e0, $e0, $6d, $ff
    db $38, $f1, $43, $e1, $c1, $82, $03, $02, $01, $03, $03, $01, $00, $01, $ff, $ff
    db $00, $3f, $00, $3f, $c1, $bf, $ff, $7e, $34, $08, $40, $60, $e0, $60, $11, $6f
    db $88, $88, $6c, $64, $13, $73, $09, $78, $8c, $78, $04, $fc, $02, $fe, $01, $ff
    db $00, $78, $80, $78, $00, $f8, $00, $f8, $04, $f8, $03, $fc, $00, $ff, $00, $ff
    db $00, $f0, $00, $f0, $09, $f0, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff
    db $38, $8f, $38, $8f, $38, $8f, $38, $8f, $38, $8f, $38, $8f, $38, $8f, $38, $8f
    db $00, $ff, $00, $ff, $70, $8f, $88, $07, $80, $07, $84, $03, $84, $03, $40, $83
    db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $c0, $ff, $20, $3f, $20, $3f, $20, $3f
    db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $01, $ff, $02, $fe, $02, $fe, $06, $fe
    db $10, $1f, $30, $1f, $a0, $bf, $e0, $bf, $b0, $3f, $10, $1f, $08, $0f, $c4, $07
    db $01, $ff, $01, $ff, $00, $ff, $00, $ff, $01, $ff, $03, $fe, $04, $fe, $08, $fc
    db $04, $03, $04, $03, $f0, $0f, $00, $ff, $00, $ff, $00, $ff, $00, $7f, $40, $3f
    db $e0, $00, $ee, $10, $d0, $0f, $88, $07, $02, $c1, $f0, $70, $88, $88, $88, $88
    db $0f, $00, $ef, $10, $0f, $e0, $43, $84, $00, $0c, $04, $18, $24, $18, $00, $38
    db $00, $c0, $20, $c0, $00, $ff, $00, $ff, $01, $fe, $00, $fc, $00, $f8, $00, $f0
    db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff
    db $3c, $87, $38, $8f, $38, $8f, $38, $8f, $38, $8f, $38, $8f, $38, $8f, $38, $8f
    db $00, $ff, $00, $00, $ff, $00, $ff, $00, $ff, $ff, $00, $ff, $e0, $ff, $10, $1f
    db $00, $ff, $00, $00, $ff, $00, $ff, $00, $ff, $ff, $00, $ff, $00, $ff, $01, $ff
    db $00, $ff, $00, $00, $ff, $00, $ff, $00, $ff, $ff, $00, $ff, $10, $0f, $04, $03
    db $00, $ff, $00, $00, $ff, $00, $ff, $00, $ff, $ff, $d0, $0f, $ee, $10, $e0, $00
    db $00, $ff, $00, $00, $ff, $00, $ff, $00, $ff, $ff, $07, $f0, $cf, $30, $0f, $00
    db $00, $ff, $00, $00, $ff, $00, $ff, $00, $ff, $ff, $00, $ff, $21, $c0, $00, $c0
    db $00, $ff, $00, $00, $ff, $00, $ff, $00, $ff, $ff, $00, $ff, $00, $ff, $00, $ff
    db $00, $ff, $00, $c0, $3f, $80, $3f, $80, $3f, $80, $3f, $81, $3e, $83, $3c, $87
    db $00, $ff, $00, $00, $ff, $00, $ff, $00, $ff, $ff, $20, $c0, $0c, $f0, $01, $fe
    db $00, $ff, $00, $00, $ff, $00, $ff, $00, $ff, $ff, $27, $18, $0f, $00, $8f, $00
    db $00, $ff, $00, $00, $ff, $00, $ff, $00, $ff, $ff, $d8, $20, $e0, $00, $f3, $00
    db $00, $ff, $00, $00, $ff, $00, $ff, $00, $ff, $ff, $08, $07, $30, $0f, $80, $7f
    db $f0, $0f, $e6, $01, $f0, $00, $88, $30, $24, $18, $72, $7c, $89, $8e, $88, $8b
    db $8a, $89, $6c, $e5, $33, $d3, $19, $e8, $0c, $f8, $04, $fc, $02, $fe, $01, $ff
    db $00, $ff, $00, $ff, $81, $ff, $ff, $7e, $34, $08, $40, $60, $e0, $60, $11, $6f
    db $00, $ff, $03, $fc, $18, $e0, $20, $c0, $20, $c0, $00, $00, $ff, $00, $ff, $00
    db $00, $00, $00, $00, $00, $00, $80, $80, $c0, $c0, $e0, $e0, $f0, $f0, $f8, $f8
    db $f0, $0f, $e6, $01, $f0, $00, $88, $30, $24, $18, $00, $00, $ff, $00, $ff, $00
    db $00, $ff, $00, $ff, $c0, $3f, $10, $0f, $08, $07, $00, $00, $ff, $00, $ff, $00
    db $3f, $c0, $8f, $00, $1f, $00, $27, $10, $13, $60, $00, $00, $ff, $00, $ff, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00

    ; padding
    ds $127, $00


; ================================================================================================================
; Gfx_1C_4F60_Mode1A_State02_Setup
; Copied to VRAM/WRAM by Mode1A_State02_Setup | also inside record 2 of page 1 of Parlor_PageTbl (1C:4800 +$0800
; -> $8800, C).
; -- cross-references, generated from the code --
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode1A_State02_Setup (roms/jp_rev_a/assets/catalog_jp.csv) | also inside record 2 of page
; 1 of Parlor_PageTbl (1C:4800 +$0800 -> $8800, C). L3 pass 2026-10-26: read in BGB in 24 replay(s) of the organic
; corpus, modes 01 1A (roms/jp_rev_a/experiments/l3_names/)
Gfx_1C_4F60_Mode1A_State02_Setup::
    db $ff, $ff, $ff, $ff, $ff, $ff, $fe, $ff, $ff, $fe, $ff, $fe, $ff, $fe, $fe, $fe
    db $ff, $ff, $ff, $ff, $f8, $fd, $ba, $7a, $38, $7d, $7a, $7c, $31, $40, $0b, $07
    db $ff, $ff, $ff, $ff, $ff, $ff, $fd, $fb, $f0, $f9, $78, $f0, $62, $f1, $c7, $e7
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $fe, $f7, $0e, $03, $06, $f7, $e2, $f3, $e6
    db $ff, $ff, $ff, $ff, $ff, $ff, $3f, $7f, $3f, $7f, $3f, $7f, $2f, $1f, $03, $07
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $cf, $ef, $cf, $ef, $cf, $ef, $cf, $e7, $cf
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $9f, $bf, $9f, $bd, $9e, $b6, $92, $b3, $92
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $e4, $fe, $f4, $66, $6f, $67
    db $ff, $ff, $ff, $ff, $fe, $ff, $fe, $fe, $61, $80, $1c, $00, $bc, $7e, $fc, $fe
    db $ff, $ff, $ff, $ff, $3f, $7f, $bf, $bf, $3f, $7f, $ff, $7f, $ff, $7f, $ff, $7f
    db $fe, $fe, $fe, $fe, $fe, $fe, $ff, $fe, $ff, $fe, $ff, $ff, $ff, $ff, $ff, $ff
    db $1f, $7f, $7f, $7f, $7f, $7f, $3c, $7f, $38, $00, $86, $01, $ff, $ff, $ff, $ff
    db $d7, $ef, $ff, $ff, $ff, $ff, $be, $7f, $3e, $7c, $f9, $fc, $f9, $ff, $ff, $ff
    db $c7, $e6, $87, $ce, $0f, $9e, $1f, $3e, $3f, $7e, $7f, $fe, $fe, $ff, $ff, $ff
    db $11, $60, $3c, $78, $3f, $7e, $3f, $7f, $3f, $7f, $3f, $7f, $bf, $7f, $ff, $ff
    db $e7, $cf, $67, $4f, $d7, $6f, $ff, $fe, $fc, $f8, $f9, $f8, $ff, $ff, $ff, $ff
    db $b0, $9b, $3b, $99, $9b, $3f, $3f, $3f, $3e, $7c, $f9, $f8, $f9, $ff, $ff, $ff
    db $0f, $67, $4f, $cf, $df, $8f, $bf, $1f, $7f, $3f, $7f, $ff, $ff, $ff, $ff, $ff
    db $fe, $fc, $f9, $fc, $f1, $f9, $e1, $f3, $e3, $c7, $97, $cf, $9f, $ff, $ff, $ff
    db $7f, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $fc, $fc, $fd, $fc, $fd, $fc, $fd, $fc, $fd, $fc, $fd, $fc, $fd, $fc, $fd, $fc
    db $00, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00
    db $7c, $3c, $bd, $7c, $bd, $7c, $bd, $7c, $bd, $7c, $bd, $7c, $bd, $7c, $bd, $7c
    db $7f, $3f, $bf, $7f, $bf, $7f, $bf, $7f, $bf, $7f, $bf, $7f, $bf, $7f, $bf, $7f
    db $fd, $fc, $fd, $fc, $fd, $fc, $fd, $fc, $fd, $fc, $fd, $fc, $fd, $fc, $fe, $fd
    db $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $00, $ff
    db $bd, $7c, $bd, $7c, $bd, $7c, $bd, $7c, $bd, $7c, $bd, $7c, $bd, $7c, $3e, $fd
    db $bf, $7f, $bf, $7f, $bf, $7f, $bf, $7f, $bf, $7f, $bf, $7f, $bf, $7f, $3f, $ff

    ; padding
    ds $40, $00


; ================================================================================================================
; TileGap_1C_5160
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 4 tiles (64 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: bytes of a 2bpp tile block that no copy reads (organic readers on both sides)
TileGap_1C_5160::
    INCBIN "data/bank_1c/TileGap_1C_5160.2bpp" ; $5160, 64 bytes

; ================================================================================================================
; Gfx_1C_51A0_Mode1A_State04_PlaceOrDelete
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 32 tiles (512 bytes, INCBIN)
; Copied by: Mode1A_State04_PlaceOrDelete (to $8de0, $0200 bytes), Mode1A_State09_ChangeOrDeleteDialog (to $8de0,
;     $0200 bytes)
; Shown on: mode $1A state $04 (Select photo / edit the five hot spots - place or delete), mode $1A state $09
;     (Select photo / edit the five hot spots - exit dialog)
; ================================================================================================================
; C: far pointer loaded by Mode1A_State04_PlaceOrDelete, Mode1A_State09_ChangeOrDeleteDialog (ld a,BANK; ld hl,ADDR;
; call banked copy/far call); length 512 from the nearby ld bc. L3 pass 2026-10-26: read in BGB in 6 replay(s) of the
; organic corpus, modes 1A (roms/jp_rev_a/experiments/l3_names/)
Gfx_1C_51A0_Mode1A_State04_PlaceOrDelete::
    INCBIN "data/bank_1c/Gfx_1C_51A0_Mode1A_State04_PlaceOrDelete.2bpp" ; $51A0, 512 bytes

; ================================================================================================================
; Gfx_1C_53A0_Mode1A_State02_Setup
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 38 tiles (608 bytes, INCBIN)
; Copied by: Mode1A_State02_Setup (to $8580, $0280 bytes)
; Shown on: mode $1A state $02 (Select photo / edit the five hot spots - setup)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode1A_State02_Setup (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: read in
; BGB in 10 replay(s) of the organic corpus, modes 1A (roms/jp_rev_a/experiments/l3_names/)
Gfx_1C_53A0_Mode1A_State02_Setup::
    INCBIN "data/bank_1c/Gfx_1C_53A0_Mode1A_State02_Setup.2bpp" ; $53A0, 608 bytes

; ================================================================================================================
; Gfx_1C_5600_Album_ShowPageScreenB
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 2 tiles (32 bytes, INCBIN)
; Copied by: Album_LoadBorderScreen (to $87e0, $0020 bytes), Album_ShowPageScreenB (to $87e0, $0020 bytes),
;     Mode1C_DrawOptionScreen (to $87e0, $0020 bytes), Shoot_DrawOptionPanel (to $87e0, $0020 bytes)
; Shown on: mode $09 state $01 (Album viewer with the edit pages - slider browse), mode $0A state $03 (VIEW album
;     - slider browse), mode $14 state $01 (Live view and shutter - live view), mode $1C state $03 (Print one
;     photo - print main)
; ================================================================================================================
; C: far pointer loaded by Album_ShowPageScreenB, Album_LoadBorderScreen, Shoot_DrawOptionPanel,
; Mode1C_DrawOptionScreen (ld a,BANK; ld hl,ADDR; call banked copy/far call). L3 pass 2026-10-26: read in BGB in 76
; replay(s) of the organic corpus, modes 09 0A 14 1A 1C (roms/jp_rev_a/experiments/l3_names/)
Gfx_1C_5600_Album_ShowPageScreenB::
    INCBIN "data/bank_1c/Gfx_1C_5600_Album_ShowPageScreenB.2bpp" ; $5600, 32 bytes

; ================================================================================================================
; TileGap_1C_5620
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 4 tiles (64 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: 64 bytes of tile-like data between the loaded 5600 block (32 bytes copied) and the digit table 5660: never
; copied; was Data_1C_5620 + TileGap_1C_5622 + Data_1C_5623 + TileGap_1C_564D + Data_1C_564E (fill-run splits)
TileGap_1C_5620::
    INCBIN "data/bank_1c/TileGap_1C_5620.2bpp" ; $5620, 64 bytes

; ================================================================================================================
; Gfx_1C_5660_HotSpotEd_CopyNumberTile
; -- cross-references, generated from the code --
; Data: binary (174 bytes, INCBIN)
; Shown on: mode $1A state $05 (Select photo / edit the five hot spots - pick sound), mode $1A state $06 (Select
;     photo / edit the five hot spots - pick effect), mode $1A state $07 (Select photo / edit the five hot spots -
;     pick jump)
; Address taken by: HotSpotEd_CopyNumberTile
; ================================================================================================================
; C: digit table: HotSpotEd_CopyNumberTile (03:74C7) copies 16 bytes (1 tile) from $5660 + digit x 16 (+ B, 0 or a
; small offset); 10 entries = 5660-5700; was followed by Gfx_1C_5670_..._Aux
Gfx_1C_5660_HotSpotEd_CopyNumberTile::
    INCBIN "data/bank_1c/Gfx_1C_5660_HotSpotEd_CopyNumberTile.bin" ; $5660, 174 bytes

; ================================================================================================================
; TileGap_1C_570E
; -- cross-references, generated from the code --
; Data: binary (2 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: bytes of a 2bpp tile block that no copy reads (organic readers on both sides)
TileGap_1C_570E::
    INCBIN "data/bank_1c/TileGap_1C_570E.bin" ; $570E, 2 bytes

; ================================================================================================================
; Gfx_1C_5710_HotSpotEd_ShowJump
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 1 tiles (16 bytes, INCBIN)
; Copied by: HotSpotEd_ShowJump (to $8d70, $0010 bytes)
; Shown on: mode $1A state $04 (Select photo / edit the five hot spots - place or delete), mode $1A state $07
;     (Select photo / edit the five hot spots - pick jump), mode $1A state $09 (Select photo / edit the five hot
;     spots - exit dialog)
; ================================================================================================================
; C: far pointer loaded by HotSpotEd_ShowJump (ld a,BANK; ld hl,ADDR; call banked copy/far call); length 16 from the
; nearby ld bc. L3 pass 2026-10-26: read in BGB in 6 replay(s) of the organic corpus, modes 1A
; (roms/jp_rev_a/experiments/l3_names/)
Gfx_1C_5710_HotSpotEd_ShowJump::
    INCBIN "data/bank_1c/Gfx_1C_5710_HotSpotEd_ShowJump.2bpp" ; $5710, 16 bytes

; ================================================================================================================
; TileGap_1C_5720
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 4 tiles (64 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: 64 bytes of tile-like data between Gfx_1C_5710_HotSpotEd_ShowJump (16 bytes copied) and the icon table 5760; no
; copy reads it; was Data_1C_5720
TileGap_1C_5720::
    INCBIN "data/bank_1c/TileGap_1C_5720.2bpp" ; $5720, 64 bytes

; ================================================================================================================
; Gfx_1C_5760_HotSpotEd_ShowEffectIcon
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 20 tiles (320 bytes, INCBIN)
; Shown on: mode $1A state $04 (Select photo / edit the five hot spots - place or delete), mode $1A state $06
;     (Select photo / edit the five hot spots - pick effect), mode $1A state $09 (Select photo / edit the five hot
;     spots - exit dialog)
; Address taken by: HotSpotEd_ShowEffect_CopyThumb
; ================================================================================================================
; C: 64-byte entries: 03:74EA-7504 copies 64 bytes from $5760 + A x 64 to $8CF0 (A = byte of the table $D657 indexed
; by $D665, swap a then two shifts left); the icons of the hot-spot editor; the block 57A0-58A0 was
; Gfx_1C_57A0_..._Aux. Extent of the table not known (the extra icons at 5920 are ...
Gfx_1C_5760_HotSpotEd_ShowEffectIcon::
    INCBIN "data/bank_1c/Gfx_1C_5760_HotSpotEd_ShowEffectIcon.2bpp" ; $5760, 320 bytes

; ================================================================================================================
; Gfx_1C_58A0_Mode0C_State02_Setup
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 8 tiles (128 bytes, INCBIN)
; Copied by: Mode0C_State02_Setup (to $8580, $0280 bytes), Mode0F_State05_ConfirmInit (to $8580, $0280 bytes)
; Shown on: mode $0C state $02 (Photo grid then the photo with the pointer hand - setup), mode $0F state $05
;     (Delete which photo? - confirm init)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode0C_State02_Setup, Mode0F_State05_ConfirmInit (roms/jp_rev_a/assets/catalog_jp.csv). L3
; pass 2026-10-26: read in BGB in 33 replay(s) of the organic corpus, modes 0F 1A
; (roms/jp_rev_a/experiments/l3_names/)
Gfx_1C_58A0_Mode0C_State02_Setup::
    INCBIN "data/bank_1c/Gfx_1C_58A0_Mode0C_State02_Setup.2bpp" ; $58A0, 128 bytes

; ================================================================================================================
; Unused_TCRF_HotSpotEffectIcons_Extra_Gfx
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 32 tiles (512 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: TCRF unused graphics: the 8 extra hot-spot effect icons (32 tiles); on screen only in runs that force the effect
; number above 7 (README 16.8, 16.24). L3 pass 2026-10-26: copied to VRAM with the block around it (read in BGB in 33
; replay(s) of the organic corpus, modes 0F) but never displayed, as ...
Unused_TCRF_HotSpotEffectIcons_Extra_Gfx::
    INCBIN "data/bank_1c/Unused_TCRF_HotSpotEffectIcons_Extra_Gfx.2bpp" ; $5920, 512 bytes

; ================================================================================================================
; Gfx_1C_5B20_Mode0C_State02_Setup_Cont
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 4 tiles (64 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: continues the span of Gfx_1C_58A0_Mode0C_State02_Setup (the label before the TCRF-unused block)
Gfx_1C_5B20_Mode0C_State02_Setup_Cont::
    INCBIN "data/bank_1c/Gfx_1C_5B20_Mode0C_State02_Setup_Cont.2bpp" ; $5B20, 64 bytes

; ================================================================================================================
; Gfx_1C_5B60_Mode0C_State02_Setup
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 2 tiles (32 bytes, INCBIN)
; Copied by: Mode0C_State02_Setup (to $8660, $0060 bytes), Mode0F_State05_ConfirmInit (to $8660, $0060 bytes)
; Shown on: mode $0C state $02 (Photo grid then the photo with the pointer hand - setup), mode $0F state $05
;     (Delete which photo? - confirm init)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode0C_State02_Setup, Mode0F_State05_ConfirmInit (roms/jp_rev_a/assets/catalog_jp.csv). L3
; pass 2026-10-26: read in BGB in 33 replay(s) of the organic corpus, modes 0F (roms/jp_rev_a/experiments/l3_names/)
Gfx_1C_5B60_Mode0C_State02_Setup::
    INCBIN "data/bank_1c/Gfx_1C_5B60_Mode0C_State02_Setup.2bpp" ; $5B60, 32 bytes

; ================================================================================================================
; Gfx_1C_5B80_Mode09_State02_PhotoArrows
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 4 tiles (64 bytes, INCBIN)
; Copied by: Mode09_State02_PhotoArrows (to $8680, $0040 bytes), Mode0A_State04_PhotoArrows (to $8680, $0040
;     bytes), Mode14_State04_OptionsPage (to $8680, $0040 bytes), Mode1A_State02_Setup (to $8680, $0040 bytes),
;     Mode1C_State04_OptionsMenu (to $8680, $0040 bytes)
; Shown on: mode $09 state $02 (Album viewer with the edit pages - photo arrows), mode $0A state $04 (VIEW album -
;     photo arrows), mode $14 state $04 (Live view and shutter - options page), mode $1A state $02 (Select photo /
;     edit the five hot spots - setup), mode $1C state $04 (Print one photo - options menu)
; ================================================================================================================
; C: far pointer loaded by Mode1A_State02_Setup, Mode09_State02_PhotoArrows, Mode0A_State04_PhotoArrows,
; Mode14_State04_OptionsPage, Mode1C_State04_OptionsMenu (ld a,BANK; ld hl,ADDR; call banked copy/far call). L3 pass
; 2026-10-26: read in BGB in 66 replay(s) of the organic corpus, modes 09 0A 0F 14 1A ...
Gfx_1C_5B80_Mode09_State02_PhotoArrows::
    INCBIN "data/bank_1c/Gfx_1C_5B80_Mode09_State02_PhotoArrows.2bpp" ; $5B80, 64 bytes

; ================================================================================================================
; TileGap_1C_5BC0
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 2 tiles (32 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: 32 bytes of tile-like data between two loaded PhotoArrows blocks (5B80+0x40 and 5BE0): no copy reads it; was
; Data_1C_5BC0 + TileGap_1C_5BDA
TileGap_1C_5BC0::
    INCBIN "data/bank_1c/TileGap_1C_5BC0.2bpp" ; $5BC0, 32 bytes

; ================================================================================================================
; Gfx_1C_5BE0_Mode09_State02_PhotoArrows
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 4 tiles (64 bytes, INCBIN)
; Copied by: Mode09_State02_PhotoArrows (to $8680, $0040 bytes), Mode0A_State04_PhotoArrows (to $8680, $0040
;     bytes), Mode14_State04_OptionsPage (to $8680, $0040 bytes)
; Shown on: mode $09 state $02 (Album viewer with the edit pages - photo arrows), mode $0A state $04 (VIEW album -
;     photo arrows), mode $14 state $04 (Live view and shutter - options page)
; ================================================================================================================
; C: far pointer loaded by Mode09_State02_PhotoArrows, Mode0A_State04_PhotoArrows, Mode14_State04_OptionsPage (ld
; a,BANK; ld hl,ADDR; call banked copy/far call); length 64 from the nearby ld bc. L3 pass 2026-10-26: read in BGB in
; 48 replay(s) of the organic corpus, modes 09 0A 14 ...
Gfx_1C_5BE0_Mode09_State02_PhotoArrows::
    INCBIN "data/bank_1c/Gfx_1C_5BE0_Mode09_State02_PhotoArrows.2bpp" ; $5BE0, 64 bytes

; ================================================================================================================
; Gfx_1C_5C20_Mode09_State02_PhotoArrows_Aux
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 4 tiles (64 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: tile data with no direct pointer in the code (, same bank/neighbour of Mode09_State02_PhotoArrows); classified
; from its content - see sym_unconclusive. Owner (review page, 2026-10-13): graphic, by eye.
Gfx_1C_5C20_Mode09_State02_PhotoArrows_Aux::
    INCBIN "data/bank_1c/Gfx_1C_5C20_Mode09_State02_PhotoArrows_Aux.2bpp" ; $5C20, 64 bytes

; ================================================================================================================
; Gfx_1C_5C60_Mode0C_State02_Setup
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 2 tiles (32 bytes, INCBIN)
; Copied by: Mode0C_State02_Setup (to $8760, $0060 bytes), Mode0F_State05_ConfirmInit (to $8760, $0060 bytes)
; Shown on: mode $0C state $02 (Photo grid then the photo with the pointer hand - setup), mode $0F state $05
;     (Delete which photo? - confirm init)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode0C_State02_Setup, Mode0F_State05_ConfirmInit (roms/jp_rev_a/assets/catalog_jp.csv). L3
; pass 2026-10-26: read in BGB in 33 replay(s) of the organic corpus, modes 0F (roms/jp_rev_a/experiments/l3_names/)
Gfx_1C_5C60_Mode0C_State02_Setup::
    INCBIN "data/bank_1c/Gfx_1C_5C60_Mode0C_State02_Setup.2bpp" ; $5C60, 32 bytes

; ================================================================================================================
; Gfx_1C_5C80_Mode09_State02_PhotoArrows
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 4 tiles (64 bytes, INCBIN)
; Copied by: Mode09_State02_PhotoArrows (to $8780, $0040 bytes), Mode0A_State04_PhotoArrows (to $8780, $0040
;     bytes), Mode14_State04_OptionsPage (to $8780, $0040 bytes), Mode1A_State02_Setup (to $8780, $0040 bytes),
;     Mode1C_State04_OptionsMenu (to $8780, $0040 bytes)
; Shown on: mode $09 state $02 (Album viewer with the edit pages - photo arrows), mode $0A state $04 (VIEW album -
;     photo arrows), mode $14 state $04 (Live view and shutter - options page), mode $1A state $02 (Select photo /
;     edit the five hot spots - setup), mode $1C state $04 (Print one photo - options menu)
; ================================================================================================================
; C: far pointer loaded by Mode1A_State02_Setup, Mode09_State02_PhotoArrows, Mode0A_State04_PhotoArrows,
; Mode14_State04_OptionsPage, Mode1C_State04_OptionsMenu (ld a,BANK; ld hl,ADDR; call banked copy/far call). L3 pass
; 2026-10-26: read in BGB in 66 replay(s) of the organic corpus, modes 09 0A 0F 14 1A ...
Gfx_1C_5C80_Mode09_State02_PhotoArrows::
    INCBIN "data/bank_1c/Gfx_1C_5C80_Mode09_State02_PhotoArrows.2bpp" ; $5C80, 64 bytes

; ================================================================================================================
; TileGap_1C_5CC0
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 2 tiles (32 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: 32 bytes of tile-like data between two loaded PhotoArrows blocks (5C80+0x40 and 5CE0): no copy reads it; was
; Data_1C_5CC0 + TileGap_1C_5CCB + Data_1C_5CD3
TileGap_1C_5CC0::
    INCBIN "data/bank_1c/TileGap_1C_5CC0.2bpp" ; $5CC0, 32 bytes

; ================================================================================================================
; Gfx_1C_5CE0_Mode09_State02_PhotoArrows
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 4 tiles (64 bytes, INCBIN)
; Copied by: Mode09_State02_PhotoArrows (to $8780, $0040 bytes), Mode0A_State04_PhotoArrows (to $8780, $0040
;     bytes), Mode14_State04_OptionsPage (to $8780, $0040 bytes)
; Shown on: mode $09 state $02 (Album viewer with the edit pages - photo arrows), mode $0A state $04 (VIEW album -
;     photo arrows), mode $14 state $04 (Live view and shutter - options page)
; ================================================================================================================
; C: far pointer loaded by Mode09_State02_PhotoArrows, Mode0A_State04_PhotoArrows, Mode14_State04_OptionsPage (ld
; a,BANK; ld hl,ADDR; call banked copy/far call); length 64 from the nearby ld bc. L3 pass 2026-10-26: read in BGB in
; 48 replay(s) of the organic corpus, modes 09 0A 14 ...
Gfx_1C_5CE0_Mode09_State02_PhotoArrows::
    INCBIN "data/bank_1c/Gfx_1C_5CE0_Mode09_State02_PhotoArrows.2bpp" ; $5CE0, 64 bytes

; ================================================================================================================
; TileGap_1C_5D20
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 4 tiles (64 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: 64 bytes of tile-like data after the PhotoArrows block 5CE0 (0x40 copied) and before Gfx_1C_5D60: no copy reads
; it; was Data_1C_5D20 + TileGap_1C_5D47 + Data_1C_5D48
TileGap_1C_5D20::
    INCBIN "data/bank_1c/TileGap_1C_5D20.2bpp" ; $5D20, 64 bytes

; ================================================================================================================
; Gfx_1C_5D60_Mode1A_State04_PlaceOrDelete
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 12 tiles (192 bytes, INCBIN)
; Copied by: HotSpotEd_ShowJumpThumb (to $8c30, $00c0 bytes), Mode1A_State04_PlaceOrDelete (to $8c30, $00c0
;     bytes), Mode1A_State09_ChangeOrDeleteDialog (to $8c30, $00c0 bytes)
; Shown on: mode $1A state $04 (Select photo / edit the five hot spots - place or delete), mode $1A state $07
;     (Select photo / edit the five hot spots - pick jump), mode $1A state $09 (Select photo / edit the five hot
;     spots - exit dialog)
; ================================================================================================================
; C: far pointer loaded by HotSpotEd_ShowJumpThumb, Mode1A_State04_PlaceOrDelete, Mode1A_State09_ChangeOrDeleteDialog
; (ld a,BANK; ld hl,ADDR; call banked copy/far call); length 192 from the nearby ld bc. L3 pass 2026-10-26: read in
; BGB in 6 replay(s) of the organic corpus, modes 1A ...
Gfx_1C_5D60_Mode1A_State04_PlaceOrDelete::
    INCBIN "data/bank_1c/Gfx_1C_5D60_Mode1A_State04_PlaceOrDelete.2bpp" ; $5D60, 192 bytes

; ================================================================================================================
; Gfx_1C_5E20_Mode1A_State04_PlaceOrDelete
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 4 tiles (64 bytes, INCBIN)
; Copied by: HotSpotEd_ShowJumpThumb (to $8da0, $0040 bytes), Mode1A_State04_PlaceOrDelete (to $8da0, $0040
;     bytes), Mode1A_State09_ChangeOrDeleteDialog (to $8da0, $0040 bytes)
; Shown on: mode $1A state $04 (Select photo / edit the five hot spots - place or delete), mode $1A state $07
;     (Select photo / edit the five hot spots - pick jump), mode $1A state $09 (Select photo / edit the five hot
;     spots - exit dialog)
; ================================================================================================================
; C: far pointer loaded by HotSpotEd_ShowJumpThumb, Mode1A_State04_PlaceOrDelete, Mode1A_State09_ChangeOrDeleteDialog
; (ld a,BANK; ld hl,ADDR; call banked copy/far call); length 64 from the nearby ld bc. L3 pass 2026-10-26: read in BGB
; in 6 replay(s) of the organic corpus, modes 1A ...
Gfx_1C_5E20_Mode1A_State04_PlaceOrDelete::
    INCBIN "data/bank_1c/Gfx_1C_5E20_Mode1A_State04_PlaceOrDelete.2bpp" ; $5E20, 64 bytes

; ================================================================================================================
; Gfx_1C_5E60_Link_ShowScreenA
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 128 tiles (2048 bytes, INCBIN)
; Copied by: Link_ShowScreenA (to $9000, $0800 bytes), Link_ShowScreenB (to $9000, $0800 bytes)
; Shown on: mode $0E state $09 (Link-cable exchange - exchange done a), mode $0E state $11 (Link-cable exchange -
;     exchange done b)
; ================================================================================================================
; C: copied to VRAM/WRAM by Link_ShowScreenA, Link_ShowScreenB (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass
; 2026-10-26: no organic run reached it (BGB replays, BGB scenarios, core organic runs); C from the code: tiles loaded
; by Link_ShowScreenA and Link_ShowScreenB (07:4B0F / 4B74, $800 B to $9000)
Gfx_1C_5E60_Link_ShowScreenA::
    INCBIN "data/bank_1c/Gfx_1C_5E60_Link_ShowScreenA.2bpp" ; $5E60, 2048 bytes

; ================================================================================================================
; Gfx_1C_6660_Link_ShowScreenA
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 111 tiles (1776 bytes, INCBIN)
; Copied by: Link_ShowScreenA (to $8800, $0700 bytes), Link_ShowScreenB (to $8800, $0700 bytes)
; Shown on: mode $0E state $09 (Link-cable exchange - exchange done a), mode $0E state $11 (Link-cable exchange -
;     exchange done b)
; ================================================================================================================
; C: copied to VRAM/WRAM by Link_ShowScreenA, Link_ShowScreenB (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass
; 2026-10-26: no organic run reached it (BGB replays, BGB scenarios, core organic runs); C from the code: tiles loaded
; by Link_ShowScreenA and Link_ShowScreenB (07:4B1D / 4B82, $700 B to $8800)
Gfx_1C_6660_Link_ShowScreenA::
    INCBIN "data/bank_1c/Gfx_1C_6660_Link_ShowScreenA.2bpp" ; $6660, 1776 bytes

; ================================================================================================================
; Gfx_1C_6D50_Link_ShowScreenB
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 1 tiles (16 bytes, INCBIN)
; Copied by: Link_ShowScreenA (to $8ff0, $0010 bytes), Link_ShowScreenB (to $8ff0, $0010 bytes)
; Shown on: mode $0E state $09 (Link-cable exchange - exchange done a), mode $0E state $11 (Link-cable exchange -
;     exchange done b)
; ================================================================================================================
; C: far pointer loaded by Link_ShowScreenA, Link_ShowScreenB (ld a,BANK; ld hl,ADDR; call banked copy/far call). L3
; pass 2026-10-26: no organic run reached it (BGB replays, BGB scenarios, core organic runs); C from the code: tile
; loaded by Link_ShowScreenA and Link_ShowScreenB (07:4B2B / 4B90, 16 B to ...
Gfx_1C_6D50_Link_ShowScreenB::
    INCBIN "data/bank_1c/Gfx_1C_6D50_Link_ShowScreenB.2bpp" ; $6D50, 16 bytes

; ================================================================================================================
; Data_1C_6D60_Mode1F_State07_QuitPanel
; -- cross-references, generated from the code --
; Data: 128 bytes
; Copied by: Mode1F_State08_EditPagesSetup (to $9000, $0500 bytes), Mode1F_State08_EditPagesSetup (to
;     wLevelTileStaging, $0080 bytes)
; Shown on: mode $1F state $08 (D.J. - edit pages setup)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode1F_State08_EditPagesSetup (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26:
; not reached by the 206 BGB replays; read in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz, first read in mode 1F)
Data_1C_6D60_Mode1F_State07_QuitPanel::
    db $00, $ff, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $55, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $ff, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $55, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $ff
    db $00, $ff, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $55, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $ff, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $55, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $ff


; ================================================================================================================
; Gfx_1C_6D60_Mode1F_State07_QuitPanel_Part6DE0
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 8 tiles (128 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode1F_State07_QuitPanel (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: not
; reached by the 206 BGB replays; read in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz, first read in mode 1F)
Gfx_1C_6D60_Mode1F_State07_QuitPanel_Part6DE0::
    INCBIN "data/bank_1c/Gfx_1C_6D60_Mode1F_State07_QuitPanel_Part6DE0.2bpp" ; $6DE0, 128 bytes

; ================================================================================================================
; Src_1C_6E60_Mode1F_State08_EditPagesSetup
; -- cross-references, generated from the code --
; Data: binary (256 bytes, INCBIN)
; Copied by: Mode1F_State08_EditPagesSetup (to wLevelTileStaging + $80, $0080 bytes)
; Shown on: mode $1F state $08 (D.J. - edit pages setup)
; ================================================================================================================
; C: far pointer loaded by Mode1F_State08_EditPagesSetup (ld a,BANK; ld hl,ADDR; call banked copy/far call). L3 pass
; 2026-10-26: not reached by the 206 BGB replays; read in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz, first read in mode 1F)
Src_1C_6E60_Mode1F_State08_EditPagesSetup::
    INCBIN "data/bank_1c/Src_1C_6E60_Mode1F_State08_EditPagesSetup.bin" ; $6E60, 256 bytes

; ================================================================================================================
; Src_1C_6F60_Mode1F_State08_EditPagesSetup
; -- cross-references, generated from the code --
; Data: binary (256 bytes, INCBIN)
; Copied by: Mode1F_State08_EditPagesSetup (to wLevelTileStaging + $100, $0080 bytes)
; Shown on: mode $1F state $08 (D.J. - edit pages setup)
; ================================================================================================================
; C: far pointer loaded by Mode1F_State08_EditPagesSetup (ld a,BANK; ld hl,ADDR; call banked copy/far call). L3 pass
; 2026-10-26: not reached by the 206 BGB replays; read in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz, first read in mode 1F)
Src_1C_6F60_Mode1F_State08_EditPagesSetup::
    INCBIN "data/bank_1c/Src_1C_6F60_Mode1F_State08_EditPagesSetup.bin" ; $6F60, 256 bytes

; ================================================================================================================
; Src_1C_7060_Mode1F_State08_EditPagesSetup
; -- cross-references, generated from the code --
; Data: binary (512 bytes, INCBIN)
; Copied by: Mode1F_State08_EditPagesSetup (to wLevelTileStaging + $180, $0080 bytes)
; Shown on: mode $1F state $08 (D.J. - edit pages setup)
; ================================================================================================================
; C: far pointer loaded by Mode1F_State08_EditPagesSetup (ld a,BANK; ld hl,ADDR; call banked copy/far call). L3 pass
; 2026-10-26: not reached by the 206 BGB replays; read in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz, first read in mode 1F)
Src_1C_7060_Mode1F_State08_EditPagesSetup::
    INCBIN "data/bank_1c/Src_1C_7060_Mode1F_State08_EditPagesSetup.bin" ; $7060, 512 bytes

; ================================================================================================================
; Gfx_1C_7260_Mode1F_State08_EditPagesSetup
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 96 tiles (1536 bytes, INCBIN)
; Copied by: Mode1F_State08_EditPagesSetup (to $8a00, $0600 bytes)
; Shown on: mode $1F state $08 (D.J. - edit pages setup)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode1F_State08_EditPagesSetup (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26:
; not reached by the 206 BGB replays; read in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz, first read in mode 1F)
Gfx_1C_7260_Mode1F_State08_EditPagesSetup::
    INCBIN "data/bank_1c/Gfx_1C_7260_Mode1F_State08_EditPagesSetup.2bpp" ; $7260, 1536 bytes

; ================================================================================================================
; Gfx_1C_7860_Mode1F_State08_EditPagesSetup
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 64 tiles (1024 bytes, INCBIN)
; Copied by: Mode1F_State08_EditPagesSetup (to $8400, $0400 bytes)
; Shown on: mode $1F state $08 (D.J. - edit pages setup)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode1F_State08_EditPagesSetup (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26:
; not reached by the 206 BGB replays; read in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz, first read in mode 1F)
Gfx_1C_7860_Mode1F_State08_EditPagesSetup::
    INCBIN "data/bank_1c/Gfx_1C_7860_Mode1F_State08_EditPagesSetup.2bpp" ; $7860, 1024 bytes

; ================================================================================================================
; Map_1C_7C60_Mode08_CreditsReal
; -- cross-references, generated from the code --
; Data: tile map, 5 rows of 32 (160 bytes, INCBIN)
; Copied by: Mode08_CreditsReal (to $9800, $0240 bytes)
; Shown on: mode $08 state $12 (USER - credits entry)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode08_CreditsReal (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: read in BGB
; in 6 replay(s) of the organic corpus, modes 08 (roms/jp_rev_a/experiments/l3_names/)
Map_1C_7C60_Mode08_CreditsReal::
    INCBIN "data/bank_1c/Map_1C_7C60_Mode08_CreditsReal.tilemap" ; $7C60, 160 bytes

; ================================================================================================================
; Map_1C_7D00_Mode08_State13_CreditsPageA
; -- cross-references, generated from the code --
; Data: tile map, 13 rows of 32 (416 bytes, INCBIN)
; Copied by: Mode08_State13_CreditsPageA (to $98a0, $0160 bytes)
; Shown on: mode $08 state $13 (USER - credits page a)
; ================================================================================================================
; C: far pointer loaded by Mode08_State13_CreditsPageA (ld a,BANK; ld hl,ADDR; call banked copy/far call). L3 pass
; 2026-10-26: read in BGB in 6 replay(s) of the organic corpus, modes 08 (roms/jp_rev_a/experiments/l3_names/)
Map_1C_7D00_Mode08_State13_CreditsPageA::
    INCBIN "data/bank_1c/Map_1C_7D00_Mode08_State13_CreditsPageA.tilemap" ; $7D00, 416 bytes

; ================================================================================================================
; Map_1C_7EA0_Mode08_State13_CreditsPageA
; -- cross-references, generated from the code --
; Data: tile map, 11 rows of 32 (352 bytes, INCBIN)
; Copied by: Mode08_State13_CreditsPageA (to $98a0, $0160 bytes)
; Shown on: mode $08 state $13 (USER - credits page a)
; ================================================================================================================
; C: far pointer loaded by Mode08_State13_CreditsPageA (ld a,BANK; ld hl,ADDR; call banked copy/far call); length 352
; from the nearby ld bc. L3 pass 2026-10-26: read in BGB in 5 replay(s) of the organic corpus, modes 08
; (roms/jp_rev_a/experiments/l3_names/)
Map_1C_7EA0_Mode08_State13_CreditsPageA::
    INCBIN "data/bank_1c/Map_1C_7EA0_Mode08_State13_CreditsPageA.tilemap" ; $7EA0, 352 bytes
