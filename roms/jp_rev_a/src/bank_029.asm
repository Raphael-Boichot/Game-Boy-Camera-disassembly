; Pocket Camera (Japan) (Rev A), bank $29. Written by tools/make_source.py from roms/jp_rev_a/pocketcamera_jp.sym and the tables of
; roms/jp_rev_a/disasm/ (mgbdis + tools/sym_fix.py). The comment of a label is its tag (C / I / ?) and note; `; $XXXX` is the ROM address.


SECTION "ROM Bank $029", ROMX[$4000], BANK[$29]


; ================================================================================================================
; Credits_ScrollRowTbl
; 234 records of 32 bytes (5-byte header + tile numbers, $FF/$FE = blank): ScrollEngine_Sub1_FetchRow loads bank
; $29 and addresses $4000 + row*32 (ScrollEngine_RowToOffset).
; -- cross-references, generated from the code --
; Address taken by: ScrollEngine_Sub1_FetchRow
; ================================================================================================================
; C: 234 records of 32 bytes (5-byte header + tile numbers, $FF/$FE = blank): ScrollEngine_Sub1_FetchRow loads bank
; $29 and addresses $4000 + row*32 (ScrollEngine_RowToOffset). L3 pass 2026-10-26: read in BGB in 2 replay(s) of the
; organic corpus, modes 08 (roms/jp_rev_a/experiments/l3_names/)
Credits_ScrollRowTbl::
    db $01, $00, $03, $04, $01, $ff, $ff, $fe, $fe, $fe, $fe, $fe, $fe, $fe, $fe, $fe
    db $fe, $fe, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $00, $04, $04, $01, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $00, $00, $03, $00, $00, $ff, $ff, $fe, $fe, $fe, $fe, $0e, $08, $16, $16, $1c
    db $b4, $b4, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $00, $05, $00, $00, $ff, $ff, $fe, $fe, $34, $50, $b2, $d2, $42, $aa, $58
    db $34, $a6, $b8, $5a, $38, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $00, $06, $00, $00, $ff, $ff, $ff, $ff, $35, $51, $b3, $d3, $43, $ab, $59
    db $35, $a7, $b9, $5b, $39, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $00, $08, $00, $00, $ff, $ff, $fe, $fe, $46, $aa, $3e, $a4, $78, $fe, $e8
    db $44, $ea, $5a, $3e, $76, $a4, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $00, $09, $00, $00, $ff, $ff, $ff, $ff, $47, $ab, $3f, $a5, $79, $ff, $e9
    db $45, $eb, $5b, $3f, $77, $a5, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $00, $0b, $00, $00, $ff, $ff, $fe, $fe, $cc, $36, $c4, $5e, $56, $3e, $ea
    db $58, $62, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $00, $0c, $00, $00, $ff, $ff, $ff, $ff, $cd, $37, $c5, $5f, $57, $3f, $eb
    db $59, $63, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $00, $0e, $08, $01, $ff, $ff, $fe, $fe, $fe, $fe, $fe, $fe, $fe, $fe, $4c
    db $52, $ea, $6a, $7e, $a6, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $00, $0f, $08, $01, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $4d
    db $53, $eb, $6b, $7f, $a7, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $00, $00, $03, $00, $00, $ff, $ff, $fe, $26, $0e, $00, $1a, $14, $fe, $08, $2a
    db $08, $22, $30, $1c, $1a, $08, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $00, $00, $04, $00, $00, $ff, $ff, $fe, $fe, $fe, $10, $1a, $2a, $1c, $16, $2a
    db $08, $fe, $10, $1a, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $00, $00, $05, $00, $00, $ff, $ff, $fe, $fe, $fe, $26, $0e, $10, $24, $fe, $2c
    db $1c, $22, $14, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $07, $00, $00, $ff, $ff, $fe, $fe, $fe, $5e, $b2, $58, $b2, $d4, $38
    db $fe, $fe, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $08, $00, $00, $ff, $ff, $ff, $ff, $ff, $5f, $b3, $59, $b3, $d5, $39
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $0a, $00, $00, $ff, $ff, $fe, $fe, $fe, $48, $ea, $e8, $ac, $3a, $36
    db $ba, $f0, $38, $4a, $f0, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $0b, $00, $00, $ff, $ff, $ff, $ff, $ff, $49, $eb, $e9, $ad, $3b, $37
    db $bb, $f1, $39, $4b, $f1, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $0d, $06, $02, $ff, $ff, $fe, $fe, $fe, $5a, $38, $40, $f0, $38, $4a
    db $58, $b2, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $0e, $06, $02, $ff, $ff, $ff, $ff, $ff, $5b, $39, $41, $f1, $39, $4b
    db $59, $b3, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $07, $00, $00, $ff, $ff, $fe, $fe, $fe, $5e, $b2, $58, $b2, $d4, $38
    db $fe, $fe, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $08, $00, $00, $ff, $ff, $ff, $ff, $ff, $5f, $b3, $59, $b3, $d5, $39
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $0a, $00, $00, $ff, $ff, $fe, $fe, $fe, $3c, $3e, $7a, $70, $3a, $36
    db $ba, $f0, $38, $4a, $f0, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $0b, $00, $00, $ff, $ff, $ff, $ff, $ff, $3d, $3f, $7b, $71, $3b, $37
    db $bb, $f1, $39, $4b, $f1, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $0d, $06, $02, $ff, $ff, $fe, $fe, $fe, $5c, $c0, $7a, $3a, $36, $ba
    db $f0, $38, $4a, $f0, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $0e, $06, $02, $ff, $ff, $ff, $ff, $ff, $5d, $c1, $7b, $3b, $37, $bb
    db $f1, $39, $4b, $f1, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $07, $00, $00, $ff, $ff, $fe, $fe, $fe, $5e, $b2, $58, $b2, $d4, $38
    db $fe, $fe, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $08, $00, $00, $ff, $ff, $ff, $ff, $ff, $5f, $b3, $59, $b3, $d5, $39
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $0a, $00, $00, $ff, $ff, $fe, $fe, $fe, $3c, $3c, $48, $3e, $4a, $58
    db $b2, $fe, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $0b, $00, $00, $ff, $ff, $ff, $ff, $ff, $3d, $3d, $49, $3f, $4b, $59
    db $b3, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $0d, $06, $02, $ff, $ff, $fe, $fe, $fe, $38, $c4, $46, $38, $c4, $f0
    db $38, $fe, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $0e, $06, $02, $ff, $ff, $ff, $ff, $ff, $39, $c5, $47, $39, $c5, $f1
    db $39, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $07, $00, $00, $ff, $ff, $fe, $fe, $fe, $5e, $b2, $58, $b2, $d4, $38
    db $6e, $b2, $4a, $ec, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $08, $00, $00, $ff, $ff, $ff, $ff, $ff, $5f, $b3, $59, $b3, $d5, $39
    db $6f, $b3, $4b, $ed, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $0a, $00, $00, $ff, $ff, $fe, $fe, $fe, $fe, $fe, $fe, $fe, $fe, $fe
    db $64, $72, $5c, $48, $b2, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $0b, $00, $00, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $65, $73, $5d, $49, $b3, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $0d, $06, $01, $ff, $ff, $fe, $fe, $fe, $36, $56, $78, $c0, $42, $ac
    db $38, $48, $70, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $0e, $06, $01, $ff, $ff, $ff, $ff, $ff, $37, $57, $79, $c1, $43, $ad
    db $39, $49, $71, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $00, $03, $02, $01, $ff, $ff, $fe, $fe, $fe, $fe, $fe, $fe, $fe, $fe, $fe
    db $fe, $fe, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $00, $04, $02, $01, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $00, $00, $07, $00, $00, $ff, $ff, $fe, $1e, $1c, $04, $14, $08, $26, $fe, $04
    db $00, $18, $08, $22, $00, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $00, $00, $08, $06, $01, $ff, $ff, $fe, $fe, $fe, $fe, $fe, $24, $26, $00, $0a
    db $0a, $fe, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $00, $00, $06, $00, $00, $ff, $ff, $fe, $fe, $06, $10, $22, $08, $04, $26, $1c
    db $22, $fe, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $00, $08, $06, $01, $ff, $ff, $fe, $fe, $fe, $52, $5c, $3e, $fe, $68, $ac
    db $3e, $c6, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $00, $09, $06, $01, $ff, $ff, $ff, $ff, $ff, $53, $5d, $3f, $ff, $69, $ad
    db $3f, $c7, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $00, $00, $06, $00, $00, $ff, $ff, $0e, $00, $22, $06, $2c, $00, $22, $08, $fe
    db $06, $08, $24, $10, $0c, $1a, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $00, $08, $06, $01, $ff, $ff, $fe, $fe, $fe, $42, $ae, $66, $a4, $fe, $70
    db $48, $5a, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $00, $09, $06, $01, $ff, $ff, $ff, $ff, $ff, $43, $af, $67, $a5, $ff, $71
    db $49, $5b, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $00, $00, $03, $00, $00, $ff, $ff, $fe, $fe, $00, $24, $24, $10, $24, $26, $00
    db $1a, $26, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $00, $00, $04, $00, $00, $ff, $ff, $fe, $fe, $06, $10, $22, $08, $04, $26, $1c
    db $22, $fe, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $00, $06, $00, $00, $ff, $ff, $fe, $fe, $fe, $5c, $3e, $cc, $fe, $a6, $ee
    db $38, $36, $54, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $00, $07, $00, $00, $ff, $ff, $ff, $ff, $ff, $5d, $3f, $cd, $ff, $a7, $ef
    db $39, $37, $55, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $00, $09, $00, $00, $ff, $ff, $fe, $fe, $fe, $3c, $3c, $64, $fe, $52, $3e
    db $4a, $fe, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $00, $0a, $00, $00, $ff, $ff, $ff, $ff, $ff, $3d, $3d, $65, $ff, $53, $3f
    db $4b, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $00, $00, $0c, $00, $00, $ff, $ff, $fe, $fe, $04, $1c, $22, $06, $10, $1a, $00
    db $26, $1c, $22, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $00, $0e, $06, $01, $ff, $ff, $fe, $fe, $fe, $5e, $4a, $74, $a4, $fe, $44
    db $b2, $52, $ac, $38, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $00, $0f, $06, $01, $ff, $ff, $ff, $ff, $ff, $5f, $4b, $75, $a5, $ff, $45
    db $b3, $53, $ad, $39, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $00, $00, $06, $00, $00, $ff, $ff, $18, $00, $10, $1a, $fe, $1e, $22, $1c, $0c
    db $22, $00, $18, $18, $08, $22, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $00, $08, $06, $01, $ff, $ff, $fe, $fe, $fe, $58, $a4, $78, $5a, $fe, $64
    db $a6, $34, $40, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $00, $09, $06, $01, $ff, $ff, $ff, $ff, $ff, $59, $a5, $79, $5b, $ff, $65
    db $a7, $35, $41, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $00, $00, $03, $00, $00, $ff, $ff, $0c, $22, $00, $1e, $0e, $10, $04, $fe, $06
    db $08, $24, $10, $0c, $1a, $08, $22, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $05, $00, $00, $ff, $ff, $fe, $fe, $fe, $52, $3e, $72, $62, $fe, $4a
    db $b2, $c4, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $06, $00, $00, $ff, $ff, $ff, $ff, $ff, $53, $3f, $73, $63, $ff, $4b
    db $b3, $c5, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $08, $00, $00, $ff, $ff, $fe, $fe, $fe, $5c, $3e, $cc, $fe, $a6, $ee
    db $38, $36, $54, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $09, $00, $00, $ff, $ff, $ff, $ff, $ff, $5d, $3f, $cd, $ff, $a7, $ef
    db $39, $37, $55, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $0b, $06, $02, $ff, $ff, $fe, $fe, $fe, $3c, $3c, $64, $fe, $52, $3e
    db $4a, $fe, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $0c, $06, $02, $ff, $ff, $ff, $ff, $ff, $3d, $3d, $65, $ff, $53, $3f
    db $4b, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $05, $00, $00, $ff, $ff, $fe, $fe, $fe, $52, $5c, $3e, $fe, $68, $ac
    db $3e, $c6, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $06, $00, $00, $ff, $ff, $ff, $ff, $ff, $53, $5d, $3f, $ff, $69, $ad
    db $3f, $c7, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $08, $06, $01, $ff, $ff, $fe, $fe, $fe, $4a, $72, $c6, $fe, $36, $ea
    db $4a, $b2, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $09, $06, $01, $ff, $ff, $ff, $ff, $ff, $4b, $73, $c7, $ff, $37, $eb
    db $4b, $b3, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $00, $00, $03, $00, $00, $ff, $ff, $fe, $00, $06, $06, $10, $26, $10, $1c, $1a
    db $00, $16, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $00, $00, $04, $00, $00, $ff, $ff, $fe, $1e, $22, $1c, $0c, $22, $00, $18, $18
    db $08, $22, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $06, $00, $00, $ff, $ff, $fe, $fe, $fe, $3c, $b8, $52, $fe, $66, $52
    db $3c, $fe, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $07, $00, $00, $ff, $ff, $ff, $ff, $ff, $3d, $b9, $53, $ff, $67, $53
    db $3d, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $09, $06, $02, $ff, $ff, $fe, $fe, $fe, $7a, $70, $b8, $72, $fe, $68
    db $5a, $4a, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $0a, $06, $02, $ff, $ff, $ff, $ff, $ff, $7b, $71, $b9, $73, $ff, $69
    db $5b, $4b, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $06, $00, $00, $ff, $ff, $fe, $fe, $fe, $3c, $3c, $3a, $fe, $5a, $3c
    db $a8, $fe, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $07, $00, $00, $ff, $ff, $ff, $ff, $ff, $3d, $3d, $3b, $ff, $5b, $3d
    db $a9, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $09, $06, $01, $ff, $ff, $fe, $fe, $fe, $3e, $56, $40, $fe, $7e, $4a
    db $64, $a6, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $0a, $06, $01, $ff, $ff, $ff, $ff, $ff, $3f, $57, $41, $ff, $7f, $4b
    db $65, $a7, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $00, $00, $03, $00, $00, $ff, $ff, $fe, $24, $1c, $28, $1a, $06, $fe, $04, $1c
    db $18, $1e, $1c, $24, $08, $22, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $00, $05, $00, $00, $ff, $ff, $fe, $fe, $fe, $52, $5c, $3e, $fe, $68, $ac
    db $3e, $c6, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $00, $06, $00, $00, $ff, $ff, $ff, $ff, $ff, $53, $5d, $3f, $ff, $69, $ad
    db $3f, $c7, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $00, $08, $00, $00, $ff, $ff, $fe, $fe, $fe, $66, $70, $64, $fe, $72, $5c
    db $46, $fe, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $00, $09, $00, $00, $ff, $ff, $ff, $ff, $ff, $67, $71, $65, $ff, $73, $5d
    db $47, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $00, $0b, $06, $01, $ff, $ff, $fe, $fe, $fe, $5e, $4a, $74, $a4, $fe, $44
    db $b2, $52, $ac, $38, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $00, $0c, $06, $01, $ff, $ff, $ff, $ff, $ff, $5f, $4b, $75, $a5, $ff, $45
    db $b3, $53, $ad, $39, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $00, $00, $03, $00, $00, $ff, $ff, $00, $06, $06, $10, $26, $10, $1c, $1a, $00
    db $16, $fe, $24, $26, $00, $0a, $0a, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $00, $05, $00, $00, $ff, $ff, $fe, $fe, $fe, $7e, $4a, $5a, $72, $fe, $a6
    db $f0, $38, $c4, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $00, $06, $00, $00, $ff, $ff, $ff, $ff, $ff, $7f, $4b, $5b, $73, $ff, $a7
    db $f1, $39, $c5, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $00, $08, $00, $00, $ff, $ff, $fe, $fe, $fe, $7a, $70, $78, $5a, $fe, $44
    db $b2, $c4, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $00, $09, $00, $00, $ff, $ff, $ff, $ff, $ff, $7b, $71, $79, $5b, $ff, $45
    db $b3, $c5, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $00, $0b, $00, $00, $ff, $ff, $fe, $fe, $fe, $48, $3e, $78, $5a, $fe, $7e
    db $4a, $3c, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $00, $0c, $00, $00, $ff, $ff, $ff, $ff, $ff, $49, $3f, $79, $5b, $ff, $7f
    db $4b, $3d, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $00, $0e, $08, $01, $ff, $ff, $fe, $fe, $fe, $70, $36, $4a, $ba, $fe, $64
    db $a6, $46, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $00, $0f, $08, $01, $ff, $ff, $ff, $ff, $ff, $71, $37, $4b, $bb, $ff, $65
    db $a7, $47, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $00, $00, $03, $00, $00, $ff, $ff, $fe, $fe, $1e, $0e, $1c, $26, $1c, $fe, $18
    db $1c, $06, $08, $16, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $05, $00, $00, $ff, $ff, $fe, $fe, $fe, $46, $38, $d0, $40, $fe, $34
    db $48, $46, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $06, $00, $00, $ff, $ff, $ff, $ff, $ff, $47, $39, $d1, $41, $ff, $35
    db $49, $47, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $08, $00, $00, $ff, $ff, $fe, $fe, $fe, $7e, $78, $fe, $72, $54, $46
    db $fe, $fe, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $09, $00, $00, $ff, $ff, $ff, $ff, $ff, $7f, $79, $ff, $73, $55, $47
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $0b, $06, $02, $ff, $ff, $fe, $fe, $fe, $6a, $42, $36, $fe, $46, $38
    db $52, $fe, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $0c, $06, $02, $ff, $ff, $ff, $ff, $ff, $6b, $43, $37, $ff, $47, $39
    db $53, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $05, $00, $00, $ff, $ff, $fe, $fe, $fe, $5c, $3e, $64, $fe, $70, $48
    db $7c, $40, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $06, $00, $00, $ff, $ff, $ff, $ff, $ff, $5d, $3f, $65, $ff, $71, $49
    db $7d, $41, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $08, $00, $00, $ff, $ff, $fe, $fe, $fe, $c8, $da, $a4, $70, $b2, $fe
    db $fe, $fe, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $09, $00, $00, $ff, $ff, $ff, $ff, $ff, $c9, $db, $a5, $71, $b3, $ff
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $0b, $06, $01, $ff, $ff, $fe, $fe, $fe, $3e, $7a, $70, $fe, $34, $56
    db $4a, $fe, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $0c, $06, $01, $ff, $ff, $ff, $ff, $ff, $3f, $7b, $71, $ff, $35, $57
    db $4b, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $00, $00, $03, $00, $00, $ff, $ff, $fe, $0e, $00, $22, $06, $2c, $00, $22, $08
    db $fe, $24, $26, $00, $0a, $0a, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $05, $00, $00, $ff, $ff, $fe, $fe, $fe, $7e, $62, $7a, $70, $fe, $3e
    db $c6, $3c, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $06, $00, $00, $ff, $ff, $ff, $ff, $ff, $7f, $63, $7b, $71, $ff, $3f
    db $c7, $3d, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $08, $00, $00, $ff, $ff, $fe, $fe, $fe, $3c, $3c, $64, $fe, $52, $3e
    db $4a, $fe, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $09, $00, $00, $ff, $ff, $ff, $ff, $ff, $3d, $3d, $65, $ff, $53, $3f
    db $4b, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $0b, $06, $02, $ff, $ff, $fe, $fe, $fe, $3c, $3c, $52, $fe, $70, $48
    db $68, $46, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $0c, $06, $02, $ff, $ff, $ff, $ff, $ff, $3d, $3d, $53, $ff, $71, $49
    db $69, $47, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $05, $00, $00, $ff, $ff, $fe, $fe, $fe, $34, $48, $cc, $fe, $7a, $4c
    db $7c, $40, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $06, $00, $00, $ff, $ff, $ff, $ff, $ff, $35, $49, $cd, $ff, $7b, $4d
    db $7d, $41, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $08, $00, $00, $ff, $ff, $fe, $fe, $fe, $52, $3e, $ba, $fe, $44, $36
    db $ca, $38, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $09, $00, $00, $ff, $ff, $ff, $ff, $ff, $53, $3f, $bb, $ff, $45, $37
    db $cb, $39, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $0b, $06, $02, $ff, $ff, $fe, $fe, $fe, $6a, $c4, $78, $5a, $fe, $46
    db $38, $c4, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $0c, $06, $02, $ff, $ff, $ff, $ff, $ff, $6b, $c5, $79, $5b, $ff, $47
    db $39, $c5, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $05, $00, $00, $ff, $ff, $fe, $fe, $fe, $4a, $78, $3e, $ae, $fe, $70
    db $5c, $da, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $06, $00, $00, $ff, $ff, $ff, $ff, $ff, $4b, $79, $3f, $af, $ff, $71
    db $5d, $db, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $08, $00, $00, $ff, $ff, $fe, $fe, $fe, $3c, $3c, $3a, $fe, $5a, $3c
    db $a8, $fe, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $09, $00, $00, $ff, $ff, $ff, $ff, $ff, $3d, $3d, $3b, $ff, $5b, $3d
    db $a9, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $0b, $00, $00, $ff, $ff, $fe, $fe, $fe, $66, $52, $7a, $70, $fe, $7e
    db $38, $4c, $44, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $0c, $00, $00, $ff, $ff, $ff, $ff, $ff, $67, $53, $7b, $71, $ff, $7f
    db $39, $4d, $45, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $0e, $08, $01, $ff, $ff, $fe, $fe, $fe, $78, $72, $64, $40, $fe, $58
    db $56, $7a, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $0f, $08, $01, $ff, $ff, $ff, $ff, $ff, $79, $73, $65, $41, $ff, $59
    db $57, $7b, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $00, $00, $03, $00, $00, $ff, $ff, $fe, $fe, $00, $22, $26, $fe, $2c, $1c, $22
    db $14, $fe, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $00, $05, $00, $00, $ff, $ff, $fe, $fe, $fe, $64, $74, $a4, $fe, $6a, $c4
    db $46, $fe, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $00, $06, $00, $00, $ff, $ff, $ff, $ff, $ff, $65, $75, $a5, $ff, $6b, $c5
    db $47, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $00, $08, $00, $00, $ff, $ff, $fe, $fe, $fe, $48, $5a, $38, $fe, $64, $a6
    db $7c, $40, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $00, $09, $00, $00, $ff, $ff, $ff, $ff, $ff, $49, $5b, $39, $ff, $65, $a7
    db $7d, $41, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $00, $0b, $00, $00, $ff, $ff, $fe, $fe, $fe, $36, $64, $38, $3a, $fe, $7a
    db $4c, $3c, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $00, $0c, $00, $00, $ff, $ff, $ff, $ff, $ff, $37, $65, $39, $3b, $ff, $7b
    db $4d, $3d, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $00, $0e, $08, $01, $ff, $ff, $fe, $fe, $fe, $52, $66, $a4, $fe, $72, $54
    db $52, $3e, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $00, $0f, $08, $01, $ff, $ff, $ff, $ff, $ff, $53, $67, $a5, $ff, $73, $55
    db $53, $3f, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $00, $00, $03, $00, $00, $ff, $ff, $fe, $24, $1e, $08, $04, $10, $00, $16, $fe
    db $26, $0e, $00, $1a, $14, $24, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $05, $00, $00, $ff, $ff, $fe, $fe, $fe, $3e, $ae, $bc, $54, $fe, $52
    db $3e, $4a, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $06, $00, $00, $ff, $ff, $ff, $ff, $ff, $3f, $af, $bd, $55, $ff, $53
    db $3f, $4b, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $08, $00, $00, $ff, $ff, $fe, $fe, $fe, $36, $5a, $36, $fe, $4a, $be
    db $48, $5a, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $09, $00, $00, $ff, $ff, $ff, $ff, $ff, $37, $5b, $37, $ff, $4b, $bf
    db $49, $5b, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $0b, $06, $02, $ff, $ff, $fe, $fe, $fe, $74, $a4, $38, $54, $fe, $34
    db $40, $56, $bc, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $0c, $06, $02, $ff, $ff, $ff, $ff, $ff, $75, $a5, $39, $55, $ff, $35
    db $41, $57, $bd, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $06, $00, $00, $ff, $ff, $fe, $fe, $fe, $36, $4a, $66, $a4, $fe, $56
    db $62, $3e, $c6, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $07, $00, $00, $ff, $ff, $ff, $ff, $ff, $37, $4b, $67, $a5, $ff, $57
    db $63, $3f, $c7, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $09, $00, $00, $ff, $ff, $fe, $fe, $fe, $42, $a6, $b6, $54, $ec, $b6
    db $c6, $5e, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $0a, $00, $00, $ff, $ff, $ff, $ff, $ff, $43, $a7, $b7, $55, $ed, $b7
    db $c7, $5f, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $0b, $00, $00, $ff, $ff, $fe, $fe, $fe, $fe, $fe, $fe, $56, $d4, $38
    db $68, $5a, $52, $54, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $0c, $00, $00, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $57, $d5, $39
    db $69, $5b, $53, $55, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $0e, $06, $02, $ff, $ff, $fe, $fe, $fe, $5e, $a8, $d6, $b6, $5c, $fe
    db $fe, $fe, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $0f, $06, $02, $ff, $ff, $ff, $ff, $ff, $5f, $a9, $d7, $b7, $5d, $ff
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $06, $00, $00, $ff, $ff, $fe, $fe, $fe, $52, $c4, $a6, $fe, $48, $5a
    db $4a, $fe, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $07, $00, $00, $ff, $ff, $ff, $ff, $ff, $53, $c5, $a7, $ff, $49, $5b
    db $4b, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $09, $06, $02, $ff, $ff, $fe, $fe, $fe, $4c, $ba, $78, $a6, $fe, $44
    db $b2, $fe, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $0a, $06, $02, $ff, $ff, $ff, $ff, $ff, $4d, $bb, $79, $a7, $ff, $45
    db $b3, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $05, $00, $00, $ff, $ff, $fe, $fe, $fe, $78, $a6, $78, $5a, $fe, $4a
    db $be, $40, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $06, $00, $00, $ff, $ff, $ff, $ff, $ff, $79, $a7, $79, $5b, $ff, $4b
    db $bf, $41, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $08, $00, $00, $ff, $ff, $fe, $fe, $fe, $6a, $c4, $ae, $a4, $fe, $78
    db $5a, $6a, $72, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $09, $00, $00, $ff, $ff, $ff, $ff, $ff, $6b, $c5, $af, $a5, $ff, $79
    db $5b, $6b, $73, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $0b, $06, $02, $ff, $ff, $fe, $fe, $fe, $5e, $4a, $cc, $fe, $34, $56
    db $46, $fe, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $0c, $06, $02, $ff, $ff, $ff, $ff, $ff, $5f, $4b, $cd, $ff, $35, $57
    db $47, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $05, $00, $00, $ff, $ff, $fe, $fe, $36, $56, $78, $34, $a6, $b8, $5a
    db $38, $fe, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $06, $00, $00, $ff, $ff, $ff, $ff, $37, $57, $79, $35, $a7, $b9, $5b
    db $39, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $08, $00, $00, $ff, $ff, $fe, $fe, $fe, $5c, $3e, $cc, $fe, $72, $40
    db $46, $fe, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $09, $00, $00, $ff, $ff, $ff, $ff, $ff, $5d, $3f, $cd, $ff, $73, $41
    db $47, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $0a, $00, $00, $ff, $ff, $fe, $fe, $fe, $5e, $4a, $74, $a4, $fe, $7a
    db $4c, $46, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $0b, $00, $00, $ff, $ff, $ff, $ff, $ff, $5f, $4b, $75, $a5, $ff, $7b
    db $4d, $47, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $0d, $06, $02, $ff, $ff, $fe, $fe, $fe, $52, $36, $a4, $fe, $52, $3e
    db $46, $fe, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $0e, $06, $02, $ff, $ff, $ff, $ff, $ff, $53, $37, $a5, $ff, $53, $3f
    db $47, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $05, $00, $00, $ff, $ff, $fe, $fe, $fe, $52, $5c, $3e, $fe, $7e, $4a
    db $68, $ac, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $06, $00, $00, $ff, $ff, $ff, $ff, $ff, $53, $5d, $3f, $ff, $7f, $4b
    db $69, $ad, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $08, $00, $00, $ff, $ff, $fe, $fe, $fe, $36, $4a, $66, $a4, $fe, $4e
    db $36, $40, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $09, $00, $00, $ff, $ff, $ff, $ff, $ff, $37, $4b, $67, $a5, $ff, $4f
    db $37, $41, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $0a, $00, $00, $ff, $ff, $fe, $fe, $fe, $7e, $4a, $cc, $fe, $a6, $ee
    db $38, $36, $54, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $0b, $00, $00, $ff, $ff, $ff, $ff, $ff, $7f, $4b, $cd, $ff, $a7, $ef
    db $39, $37, $55, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $0c, $08, $02, $ff, $ff, $fe, $fe, $fe, $5c, $3e, $36, $fe, $68, $5a
    db $4a, $fe, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $0d, $08, $02, $ff, $ff, $ff, $ff, $ff, $5d, $3f, $37, $ff, $69, $5b
    db $4b, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $05, $00, $00, $ff, $ff, $fe, $fe, $fe, $3c, $3c, $4a, $70, $fe, $72
    db $56, $7c, $40, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $06, $00, $00, $ff, $ff, $ff, $ff, $ff, $3d, $3d, $4b, $71, $ff, $73
    db $57, $7d, $41, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $07, $00, $00, $ff, $ff, $fe, $fe, $fe, $48, $64, $fe, $4a, $b2, $7a
    db $fe, $fe, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $08, $00, $00, $ff, $ff, $ff, $ff, $ff, $49, $65, $ff, $4b, $b3, $7b
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $09, $00, $00, $ff, $ff, $fe, $fe, $fe, $74, $a4, $52, $fe, $5a, $78
    db $52, $3e, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $0a, $00, $00, $ff, $ff, $ff, $ff, $ff, $75, $a5, $53, $ff, $5b, $79
    db $53, $3f, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $0b, $00, $00, $ff, $ff, $fe, $fe, $fe, $58, $a4, $ca, $64, $fe, $5c
    db $3c, $6a, $72, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $0c, $00, $00, $ff, $ff, $ff, $ff, $ff, $59, $a5, $cb, $65, $ff, $5d
    db $3d, $6b, $73, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $0d, $08, $02, $ff, $ff, $fe, $fe, $fe, $66, $4c, $36, $44, $fe, $48
    db $5a, $72, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $0e, $08, $02, $ff, $ff, $ff, $ff, $ff, $67, $4d, $37, $45, $ff, $49
    db $5b, $73, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $05, $00, $00, $ff, $ff, $fe, $fe, $fe, $48, $5a, $38, $fe, $4e, $36
    db $fe, $fe, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $06, $00, $00, $ff, $ff, $ff, $ff, $ff, $49, $5b, $39, $ff, $4f, $37
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $07, $00, $00, $ff, $ff, $fe, $fe, $fe, $52, $5e, $bc, $54, $fe, $34
    db $40, $68, $ac, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $08, $00, $00, $ff, $ff, $ff, $ff, $ff, $53, $5f, $bd, $55, $ff, $35
    db $41, $69, $ad, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $09, $00, $00, $ff, $ff, $fe, $fe, $fe, $5c, $3e, $7a, $70, $fe, $5c
    db $3c, $46, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $0a, $00, $00, $ff, $ff, $ff, $ff, $ff, $5d, $3f, $7b, $71, $ff, $5d
    db $3d, $47, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $0b, $00, $00, $ff, $ff, $fe, $fe, $fe, $3e, $5a, $38, $fe, $70, $48
    db $72, $fe, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $0c, $00, $00, $ff, $ff, $ff, $ff, $ff, $3f, $5b, $39, $ff, $71, $49
    db $73, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $0d, $08, $02, $ff, $ff, $fe, $fe, $fe, $46, $70, $40, $fe, $c4, $ee
    db $b2, $46, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $0e, $08, $02, $ff, $ff, $ff, $ff, $ff, $47, $71, $41, $ff, $c5, $ef
    db $b3, $47, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $05, $00, $00, $ff, $ff, $fe, $fe, $fe, $6a, $c4, $48, $40, $fe, $7c
    db $38, $c4, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $06, $00, $00, $ff, $ff, $ff, $ff, $ff, $6b, $c5, $49, $41, $ff, $7d
    db $39, $c5, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $07, $00, $00, $ff, $ff, $fe, $fe, $fe, $50, $62, $fe, $68, $d2, $34
    db $40, $fe, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $08, $00, $00, $ff, $ff, $ff, $ff, $ff, $51, $63, $ff, $69, $d3, $35
    db $41, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $09, $00, $00, $ff, $ff, $fe, $fe, $fe, $52, $3e, $5a, $fe, $68, $ac
    db $34, $40, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $0a, $00, $00, $ff, $ff, $ff, $ff, $ff, $53, $3f, $5b, $ff, $69, $ad
    db $35, $41, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $0b, $00, $00, $ff, $ff, $fe, $fe, $fe, $3c, $c8, $fe, $52, $3e, $68
    db $ac, $fe, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $0c, $00, $00, $ff, $ff, $ff, $ff, $ff, $3d, $c9, $ff, $53, $3f, $69
    db $ad, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $0d, $08, $02, $ff, $ff, $fe, $fe, $fe, $66, $5c, $36, $fe, $c4, $ee
    db $b2, $7a, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $0e, $08, $02, $ff, $ff, $ff, $ff, $ff, $67, $5d, $37, $ff, $c5, $ef
    db $b3, $7b, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $05, $00, $00, $ff, $ff, $fe, $fe, $fe, $52, $3e, $5c, $3e, $fe, $5a
    db $78, $7a, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $06, $00, $00, $ff, $ff, $ff, $ff, $ff, $53, $3f, $5d, $3f, $ff, $5b
    db $79, $7b, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $07, $00, $00, $ff, $ff, $fe, $fe, $fe, $6a, $c4, $48, $ae, $fe, $3e
    db $5c, $46, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $08, $00, $00, $ff, $ff, $ff, $ff, $ff, $6b, $c5, $49, $af, $ff, $3f
    db $5d, $47, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $09, $00, $00, $ff, $ff, $fe, $fe, $fe, $3c, $b8, $ae, $fe, $4a, $b2
    db $52, $ac, $38, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $0a, $00, $00, $ff, $ff, $ff, $ff, $ff, $3d, $b9, $af, $ff, $4b, $b3
    db $53, $ad, $39, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $0c, $08, $02, $ff, $ff, $fe, $fe, $fe, $4c, $b6, $e0, $b6, $70, $a6
    db $3c, $42, $a4, $da, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $02, $0d, $08, $02, $ff, $ff, $ff, $ff, $ff, $4d, $b7, $e1, $b7, $71, $a7
    db $3d, $43, $a5, $db, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $08, $06, $02, $ff, $ff, $fe, $3e, $da, $4a, $40, $b8, $36, $4a, $ec
    db $fe, $c4, $ee, $e2, $52, $b6, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $09, $06, $02, $ff, $ff, $ff, $3f, $db, $4b, $41, $b9, $37, $4b, $ed
    db $ff, $c5, $ef, $e3, $53, $b7, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $00, $08, $06, $01, $ff, $ff, $fe, $fe, $fe, $7e, $46, $36, $fe, $bc, $b2
    db $e6, $36, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $00, $09, $06, $01, $ff, $ff, $ff, $ff, $ff, $7f, $47, $37, $ff, $bd, $b3
    db $e7, $37, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $00, $00, $04, $00, $00, $ff, $ff, $fe, $fe, $1e, $22, $1c, $06, $28, $04, $08
    db $22, $fe, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $00, $06, $00, $00, $ff, $ff, $fe, $fe, $fe, $3c, $3e, $cc, $fe, $48, $5a
    db $a8, $fe, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $00, $07, $00, $00, $ff, $ff, $ff, $ff, $ff, $3d, $3f, $cd, $ff, $49, $5b
    db $a9, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $00, $09, $06, $01, $ff, $ff, $fe, $fe, $fe, $36, $c6, $4a, $fe, $52, $44
    db $68, $ac, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $00, $0a, $06, $01, $ff, $ff, $ff, $ff, $ff, $37, $c7, $4b, $ff, $53, $45
    db $69, $ad, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $00, $00, $05, $00, $00, $ff, $ff, $fe, $fe, $08, $2e, $08, $04, $28, $26, $10
    db $2a, $08, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $00, $00, $06, $00, $00, $ff, $ff, $fe, $fe, $1e, $22, $1c, $06, $28, $04, $08
    db $22, $fe, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $00, $08, $06, $01, $ff, $ff, $fe, $fe, $fe, $7a, $70, $38, $54, $fe, $68
    db $ac, $4a, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $00, $09, $06, $01, $ff, $ff, $ff, $ff, $ff, $7b, $71, $39, $55, $ff, $69
    db $ad, $4b, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $00, $00, $08, $00, $00, $ff, $ff, $fe, $fe, $1e, $22, $08, $24, $08, $1a, $26
    db $08, $06, $fe, $02, $30, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $00, $00, $0a, $06, $03, $ff, $ff, $fe, $fe, $fe, $fe, $1a, $10, $1a, $26, $08
    db $1a, $06, $1c, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff

    ; padding
    ds $2c0, $00


; ================================================================================================================
; DjTune_29_6000_Blank
; -- cross-references, generated from the code --
; Data: 89 bytes
; Shown on: mode $1F state $03 (D.J. - menu performer)
; Listed in: Dj_PresetTuneTbl
; ================================================================================================================
; C: entry 0 of the {lo,hi,bank} table 05:62A3, 89 bytes each (constant pitch)
DjTune_29_6000_Blank::
    db $09, $8f, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $55, $55, $55, $55
    db $00, $00, $00, $00, $ff, $ff, $ff, $ff
    db $00, $00, $00, $00, $ff, $ff, $ff, $ff
    db $09, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $55, $55, $55, $55, $ff
    db $8f, $5f, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $55, $55, $55, $55, $00, $00
    db $78


; ================================================================================================================
; DjTune_29_6059_Song1
; -- cross-references, generated from the code --
; Data: 89 bytes
; Shown on: mode $1F state $03 (D.J. - menu performer)
; Listed in: Dj_PresetTuneTbl
; ================================================================================================================
; C: entry 1 of the {lo,hi,bank} table 05:62A3, 89 bytes each (constant pitch)
DjTune_29_6059_Song1::
    db $15, $8f, $09, $00, $11, $1d, $01, $19
    db $00, $00, $1b, $00, $00, $06, $0b, $0f
    db $12, $17, $1b, $1e, $55, $55, $55, $55
    db $00, $11, $22, $33, $44, $55, $66, $77
    db $88, $99, $a4, $bb, $cc, $4d, $e4, $ff
    db $27, $04, $81, $01, $0d, $0b, $14, $01
    db $14, $16, $0d, $01, $0b, $0d, $08, $01
    db $12, $17, $1b, $55, $55, $55, $55, $ff
    db $8f, $4f, $16, $24, $23, $16, $0a, $22
    db $14, $0a, $24, $23, $16, $00, $0a, $16
    db $25, $24, $55, $55, $55, $55, $2b, $4b
    db $78


; ================================================================================================================
; DjTune_29_60B2_Song4
; -- cross-references, generated from the code --
; Data: 89 bytes
; Shown on: mode $1F state $03 (D.J. - menu performer)
; Listed in: Dj_PresetTuneTbl
; ================================================================================================================
; C: entry 4 of the {lo,hi,bank} table 05:62A3, 89 bytes each (constant pitch)
DjTune_29_60B2_Song4::
    db $20, $ef, $00, $00, $22, $00, $1b, $00
    db $1d, $00, $22, $00, $22, $00, $1b, $00
    db $1d, $00, $20, $00, $55, $55, $55, $55
    db $00, $00, $ff, $ff, $00, $00, $ff, $ff
    db $00, $00, $ff, $ff, $00, $00, $ff, $ff
    db $27, $8f, $00, $20, $1d, $00, $00, $19
    db $1b, $00, $00, $22, $1d, $00, $00, $19
    db $1b, $00, $00, $55, $55, $55, $55, $ff
    db $8f, $5f, $0e, $00, $08, $00, $08, $00
    db $1f, $00, $1d, $1a, $00, $13, $1e, $1a
    db $00, $00, $55, $55, $55, $55, $a8, $00
    db $3c


; ================================================================================================================
; DjTune_29_610B_Song3
; -- cross-references, generated from the code --
; Data: 89 bytes
; Shown on: mode $1F state $03 (D.J. - menu performer)
; Listed in: Dj_PresetTuneTbl
; ================================================================================================================
; C: entry 3 of the {lo,hi,bank} table 05:62A3, 89 bytes each (constant pitch)
DjTune_29_610B_Song3::
    db $17, $8f, $a5, $08, $01, $00, $01, $01
    db $20, $00, $00, $00, $06, $00, $00, $00
    db $0d, $00, $00, $00, $55, $55, $55, $55
    db $00, $00, $00, $00, $ff, $ff, $ff, $ff
    db $00, $00, $00, $00, $ff, $ff, $ff, $ff
    db $19, $94, $00, $0d, $00, $0d, $0d, $0d
    db $00, $08, $00, $0b, $00, $0b, $00, $0d
    db $00, $00, $00, $55, $55, $55, $55, $ff
    db $8f, $8f, $00, $00, $20, $00, $00, $08
    db $1d, $00, $00, $00, $05, $00, $03, $00
    db $00, $00, $55, $55, $55, $55, $04, $28
    db $3c


; ================================================================================================================
; DjTune_29_6164_Song2
; Entry 2 of the {lo,hi,bank} table 05:62A3, 89 bytes each (constant pitch).
; -- cross-references, generated from the code --
; Listed in: Dj_PresetTuneTbl
; ================================================================================================================
; C: entry 2 of the {lo,hi,bank} table 05:62A3, 89 bytes each (constant pitch)
DjTune_29_6164_Song2::
    db $27, $af, $00, $00, $01, $04, $00, $13
    db $00, $00, $07, $00, $00, $00, $00, $19
    db $00, $21, $00, $00, $55, $55, $55, $55
    db $00, $00, $00, $00, $ff, $ff, $ff, $ff
    db $00, $00, $00, $00, $ff, $ff, $ff, $ff
    db $17, $1c, $0d, $03, $1c, $00, $00, $15
    db $00, $00, $00, $00, $1d, $00, $00, $23
    db $00, $04, $00, $55, $55, $55, $55, $ff
    db $8d, $2f, $09, $20, $00, $23, $00, $21
    db $00, $23, $12, $1c, $11, $23, $20, $00
    db $23, $25, $55, $55, $55, $55, $44, $a8
    db $78

    ; padding
    ds $1e43, $00
