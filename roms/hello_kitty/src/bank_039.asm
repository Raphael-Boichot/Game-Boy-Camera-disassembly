; Pocket Camera Hello Kitty (Japan), bank $39. Written by tools/make_source.py from roms/hello_kitty/pocketcamera_kitty.sym and the tables of
; roms/hello_kitty/disasm/ (mgbdis + tools/sym_fix.py). The comment of a label is its tag (C / I / ?) and note; `; $XXXX` is the ROM address.


SECTION "ROM Bank $039", ROMX[$4000], BANK[$39]


; ================================================================================================================
; Frame_39_4000_Mode02_TakePhotos_State01
; -- cross-references, generated from the code --
; Data: binary (10760 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: read in the runs by Copy_Unrolled_B; first read on the screen Mode02_TakePhotos_State01
; (trace/read_screens_kitty*.npz); kind T_FRM from the evidence of tools/kitty_layout_kinds.py
Frame_39_4000_Mode02_TakePhotos_State01::
    INCBIN "data/bank_39/Frame_39_4000_Mode02_TakePhotos_State01.bin" ; $4000, 10760 bytes

; ================================================================================================================
; Gfx_39_6A08_Mode11_StrawberryChannel_State07
; Hello Kitty Pocket Camera: Pieces of the Strawberry Channel pictures: blocks of $380 bytes (a quarter of a
; picture, 7 rows of 8 tiles), each named by a 3-byte record {address, bank} of the channels' piece tables (the
; data after the state words of `Mode13_StateTable`; `StrawberryCh_SetCornerTable` picks the channel's table) and
; drawn by `FrameCorner_Draw` through `Copy_PictureHalfRows`. The label starts 8 bytes into a piece: the records
; name $39:6A00, $6D80, $7100 and $7480.
; -- cross-references, generated from the code --
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: read in the runs by Copy_Unrolled_B; first read on the screen Mode11_StrawberryChannel_State07
; (trace/read_screens_kitty*.npz); kind T_UI from the evidence of tools/kitty_layout_kinds.py; the rest of
; Data_39_4000 after a leftover stretch
Gfx_39_6A08_Mode11_StrawberryChannel_State07::
    db $55, $aa, $aa, $55, $55, $aa, $aa, $55, $15, $ea, $aa, $55, $55, $aa, $ae, $51
    db $55, $aa, $aa, $55, $55, $aa, $aa, $55, $55, $aa, $ab, $54, $55, $aa, $aa, $55
    db $55, $aa, $ab, $54, $55, $aa, $ee, $11, $55, $aa, $aa, $55, $55, $aa, $ee, $11
    db $55, $aa, $bb, $44, $55, $aa, $ee, $11, $55, $aa, $ab, $54, $55, $aa, $ef, $10
    db $55, $aa, $ab, $54, $55, $aa, $ee, $11, $55, $aa, $bb, $44, $55, $aa, $ef, $10
    db $55, $aa, $bf, $40, $55, $aa, $ff, $00, $55, $aa, $bf, $40, $55, $aa, $ff, $00
    db $55, $aa, $bb, $44, $55, $aa, $ff, $00, $55, $aa, $ff, $00, $55, $aa, $ff, $00
    db $55, $aa, $bf, $40, $55, $aa, $ff, $00, $55, $aa, $aa, $55, $55, $aa, $ea, $15
    db $55, $aa, $aa, $55, $55, $aa, $ae, $51, $55, $aa, $ab, $54, $55, $aa, $ae, $51
    db $55, $aa, $ba, $45, $55, $aa, $ee, $11, $55, $aa, $aa, $55, $55, $aa, $af, $50
    db $55, $aa, $ab, $54, $55, $aa, $ea, $15, $55, $aa, $bb, $44, $55, $aa, $fe, $01
    db $55, $aa, $bb, $44, $55, $aa, $ef, $10, $55, $aa, $bb, $44, $55, $aa, $ef, $10
    db $55, $aa, $bb, $44, $55, $aa, $ff, $00, $55, $aa, $bb, $44, $55, $aa, $ff, $00
    db $55, $aa, $bb, $44, $55, $aa, $ef, $10, $55, $aa, $bb, $44, $55, $aa, $ff, $00
    db $55, $aa, $bb, $44, $55, $aa, $fe, $01, $55, $aa, $bf, $40, $55, $aa, $ff, $00
    db $55, $aa, $ab, $54, $55, $aa, $ff, $00, $55, $aa, $aa, $55, $55, $aa, $fe, $01
    db $55, $aa, $ab, $54, $55, $aa, $ee, $11, $55, $aa, $bb, $44, $55, $aa, $fe, $01
    db $55, $aa, $ab, $54, $55, $aa, $fe, $01, $55, $aa, $bb, $44, $55, $aa, $ee, $11
    db $55, $aa, $ab, $54, $55, $aa, $ff, $00, $55, $aa, $bb, $44, $55, $aa, $ff, $00
    db $55, $aa, $bb, $44, $55, $aa, $ff, $00, $55, $aa, $bb, $44, $55, $aa, $ff, $00
    db $55, $aa, $bb, $44, $55, $aa, $ee, $11, $55, $aa, $bb, $44, $55, $aa, $ff, $00
    db $55, $aa, $bb, $44, $55, $aa, $ff, $00, $55, $aa, $bb, $44, $55, $aa, $ff, $00
    db $55, $aa, $bb, $44, $55, $aa, $fe, $01, $55, $aa, $bb, $44, $55, $aa, $ef, $10
    db $55, $aa, $fb, $04, $55, $aa, $ff, $00, $55, $aa, $bb, $44, $55, $aa, $ae, $51
    db $55, $aa, $ab, $54, $55, $aa, $ff, $00, $55, $aa, $bb, $44, $55, $aa, $fe, $01
    db $55, $aa, $bb, $44, $55, $aa, $ef, $10, $55, $aa, $bb, $44, $55, $aa, $ef, $10
    db $55, $aa, $bb, $44, $55, $aa, $ef, $10, $55, $aa, $bb, $44, $55, $aa, $ff, $00
    db $55, $aa, $bb, $44, $55, $aa, $ef, $10, $55, $aa, $bb, $44, $55, $aa, $ff, $00
    db $55, $aa, $bf, $40, $55, $aa, $ff, $00, $55, $aa, $bb, $44, $55, $aa, $ff, $00
    db $55, $aa, $bf, $40, $55, $aa, $ff, $00, $55, $aa, $bb, $44, $55, $aa, $ff, $00
    db $55, $aa, $ff, $00, $55, $aa, $ff, $00, $55, $aa, $fb, $04, $55, $aa, $ff, $00
    db $55, $aa, $ff, $00, $55, $aa, $ff, $00, $55, $aa, $bf, $40, $55, $aa, $ff, $00
    db $55, $aa, $bb, $44, $55, $aa, $ef, $10, $55, $aa, $bb, $44, $55, $aa, $ff, $00
    db $55, $aa, $fb, $04, $55, $aa, $ff, $00, $55, $aa, $bf, $40, $55, $aa, $ff, $00
    db $55, $aa, $fb, $04, $55, $aa, $ff, $00, $55, $aa, $fb, $04, $55, $aa, $ef, $10
    db $55, $aa, $fb, $04, $55, $aa, $ff, $00, $55, $aa, $bf, $40, $55, $aa, $ff, $00
    db $55, $aa, $ff, $00, $55, $aa, $ff, $00, $55, $aa, $bf, $40, $55, $aa, $ff, $00
    db $55, $aa, $bd, $40, $57, $a8, $ff, $00, $55, $aa, $ff, $00, $d5, $2a, $ff, $00
    db $55, $aa, $55, $00, $bb, $00, $77, $00, $55, $aa, $ff, $00, $55, $aa, $ff, $00
    db $55, $aa, $55, $00, $aa, $00, $77, $00, $55, $aa, $bb, $44, $55, $aa, $ff, $00
    db $55, $aa, $ff, $00, $55, $aa, $ff, $00, $55, $aa, $fb, $04, $55, $aa, $ff, $00
    db $55, $aa, $bf, $40, $55, $aa, $ff, $00, $55, $aa, $ff, $00, $55, $aa, $ff, $00
    db $55, $aa, $bf, $40, $55, $aa, $ff, $00, $55, $aa, $fa, $05, $50, $af, $fc, $07
    db $56, $af, $c4, $03, $a6, $03, $70, $07, $75, $8a, $ab, $54, $05, $fa, $0f, $f0
    db $9d, $e2, $66, $c1, $fa, $80, $35, $c0, $57, $a8, $ff, $00, $dd, $22, $ff, $00
    db $57, $a8, $ad, $50, $aa, $00, $00, $00, $77, $88, $ff, $00, $dd, $22, $ff, $00
    db $51, $ae, $01, $00, $00, $00, $00, $00, $77, $88, $ff, $00, $dd, $22, $fe, $01
    db $55, $aa, $aa, $55, $ff, $00, $00, $00, $55, $aa, $bb, $44, $55, $aa, $ff, $00
    db $55, $aa, $bb, $44, $55, $aa, $ff, $00, $55, $aa, $bf, $40, $55, $aa, $ff, $00
    db $55, $aa, $bb, $44, $55, $aa, $ff, $00, $55, $aa, $fb, $04, $55, $aa, $ff, $00
    db $55, $aa, $ff, $00, $55, $aa, $ff, $00, $d2, $2f, $a8, $57, $42, $bf, $e8, $17
    db $52, $af, $bc, $47, $52, $af, $fc, $07, $95, $ea, $7a, $c5, $d7, $e8, $4d, $f0
    db $ff, $f8, $73, $fc, $fd, $fa, $57, $f8, $77, $88, $aa, $55, $fb, $00, $40, $00
    db $7a, $80, $fd, $00, $5f, $a0, $af, $50, $ff, $00, $aa, $55, $ff, $00, $00, $00
    db $aa, $00, $54, $00, $f6, $08, $51, $3c, $ff, $00, $bf, $40, $fd, $02, $06, $01
    db $8c, $03, $5a, $05, $b4, $0b, $5a, $05, $55, $aa, $ff, $00, $55, $aa, $ff, $00
    db $55, $aa, $fb, $04, $55, $aa, $ef, $10, $55, $aa, $bb, $44, $55, $aa, $ff, $00
    db $55, $aa, $bb, $44, $55, $aa, $ff, $00, $55, $aa, $fb, $04, $5d, $a2, $ff, $00
    db $55, $aa, $bb, $44, $55, $aa, $ff, $00, $55, $aa, $ff, $00, $55, $aa, $ff, $00
    db $55, $aa, $fb, $04, $55, $aa, $ff, $00, $55, $aa, $fb, $04, $5d, $a2, $ff, $00
    db $55, $aa, $ff, $00, $55, $aa, $ff, $00, $55, $aa, $ff, $00, $d5, $2a, $ff, $00
    db $55, $aa, $ff, $00, $55, $aa, $ff, $00, $55, $aa, $ff, $00, $55, $aa, $ff, $00
    db $55, $aa, $ff, $00, $55, $aa, $ff, $00, $55, $aa, $fb, $04, $55, $aa, $ff, $00
    db $55, $aa, $ff, $00, $55, $aa, $ff, $00, $55, $aa, $ba, $45, $55, $aa, $ef, $10
    db $55, $aa, $fb, $04, $55, $aa, $ff, $00, $55, $aa, $ba, $45, $55, $aa, $ff, $00
    db $55, $aa, $bb, $44, $55, $aa, $ff, $00, $55, $aa, $bf, $40, $55, $aa, $ff, $00
    db $55, $aa, $fb, $04, $55, $aa, $ff, $00, $55, $aa, $bf, $40, $55, $aa, $ff, $00
    db $55, $aa, $bb, $44, $55, $aa, $ff, $00, $55, $aa, $ff, $00, $55, $aa, $ff, $00
    db $55, $aa, $bf, $40, $55, $aa, $fe, $01, $55, $aa, $ff, $00, $d5, $2a, $ff, $00
    db $55, $aa, $ab, $54, $55, $aa, $ee, $11, $55, $aa, $ff, $00, $55, $aa, $ff, $00
    db $55, $aa, $fb, $04, $55, $aa, $ff, $00, $55, $aa, $fb, $04, $55, $aa, $ff, $00
    db $55, $aa, $bf, $40, $55, $aa, $ff, $00, $55, $aa, $bb, $44, $55, $aa, $ee, $11
    db $55, $aa, $bb, $44, $55, $aa, $ff, $00, $55, $aa, $bb, $44, $55, $aa, $ff, $00
    db $55, $aa, $bb, $44, $55, $aa, $fe, $01, $55, $aa, $ab, $54, $55, $aa, $ff, $00
    db $55, $aa, $bb, $44, $55, $aa, $ff, $00, $55, $aa, $bb, $44, $55, $aa, $ff, $00
    db $55, $aa, $bb, $44, $55, $aa, $ff, $00, $55, $aa, $ba, $45, $55, $aa, $ff, $00
    db $55, $aa, $bb, $44, $55, $aa, $ff, $00, $55, $aa, $bb, $44, $55, $aa, $ff, $00
    db $55, $aa, $bf, $40, $55, $aa, $ef, $10, $55, $aa, $bb, $44, $55, $aa, $ff, $00
    db $55, $aa, $bb, $44, $55, $aa, $ff, $00, $55, $aa, $bf, $40, $55, $aa, $ff, $00
    db $55, $aa, $bb, $44, $55, $aa, $ff, $00, $55, $aa, $ff, $00, $d5, $2a, $ff, $00
    db $55, $aa, $fb, $04, $55, $aa, $ff, $00, $55, $aa, $bf, $40, $55, $aa, $ff, $00
    db $55, $aa, $bb, $44, $55, $aa, $fe, $01, $55, $aa, $fb, $04, $55, $aa, $ee, $11
    db $55, $aa, $ba, $45, $55, $aa, $fe, $01, $55, $aa, $bf, $40, $55, $aa, $ff, $00
    db $55, $aa, $ab, $54, $55, $aa, $ef, $10, $55, $aa, $bf, $40, $55, $aa, $ff, $00
    db $55, $aa, $bb, $44, $55, $aa, $ff, $00, $55, $aa, $bb, $44, $55, $aa, $ff, $00
    db $55, $aa, $bb, $44, $55, $aa, $ef, $10, $55, $aa, $bf, $40, $55, $aa, $ff, $00
    db $55, $aa, $bb, $44, $55, $aa, $ff, $00, $55, $aa, $bb, $44, $55, $aa, $fe, $01
    db $55, $aa, $bb, $44, $5d, $a2, $ff, $00, $55, $aa, $bb, $44, $55, $aa, $ff, $00
    db $55, $aa, $dd, $00, $aa, $00, $7f, $00, $55, $aa, $bb, $44, $55, $aa, $ff, $00
    db $55, $aa, $fd, $00, $aa, $00, $77, $00, $55, $aa, $bb, $44, $d5, $2a, $fe, $01
    db $55, $aa, $fb, $04, $ad, $02, $57, $00, $55, $aa, $bb, $44, $55, $aa, $ef, $10
    db $55, $aa, $bb, $44, $55, $aa, $ff, $00, $55, $aa, $bb, $44, $55, $aa, $ff, $00
    db $55, $aa, $be, $41, $55, $aa, $ee, $11, $55, $aa, $bb, $44, $55, $aa, $ff, $00
    db $55, $aa, $bb, $44, $55, $aa, $ee, $11, $55, $aa, $bb, $44, $55, $aa, $ff, $00
    db $55, $aa, $ab, $54, $55, $aa, $ef, $10, $55, $aa, $bb, $44, $55, $aa, $ff, $00
    db $55, $aa, $bb, $44, $55, $aa, $ff, $00, $55, $aa, $ff, $00, $d5, $2a, $ff, $00
    db $7f, $80, $ff, $00, $bf, $00, $11, $00, $57, $a8, $bb, $44, $55, $aa, $fb, $04
    db $fd, $02, $ff, $00, $ff, $00, $11, $00, $75, $8a, $ff, $00, $5f, $a0, $fe, $01
    db $5e, $a3, $b5, $43, $59, $a3, $55, $03, $55, $aa, $bb, $44, $d5, $2a, $ee, $11
    db $b5, $ea, $4a, $f5, $ff, $80, $40, $80, $55, $aa, $bb, $44, $55, $aa, $ff, $00
    db $55, $aa, $ab, $54, $55, $aa, $7e, $01, $55, $aa, $bb, $44, $55, $aa, $ff, $00
    db $55, $aa, $bb, $44, $55, $aa, $ef, $10, $55, $aa, $bb, $44, $55, $aa, $ff, $00
    db $55, $aa, $bb, $44, $55, $aa, $ff, $00, $55, $aa, $bf, $40, $55, $aa, $ff, $00
    db $55, $aa, $fb, $04, $55, $aa, $ff, $00, $ff, $00, $ff, $00, $55, $aa, $aa, $55
    db $00, $ff, $00, $ff, $22, $ff, $00, $ff, $ff, $00, $ff, $00, $55, $aa, $aa, $55
    db $00, $ff, $00, $ff, $22, $ff, $00, $ff, $f4, $0b, $f9, $07, $52, $af, $a9, $57
    db $12, $ef, $29, $d7, $02, $ff, $09, $f7, $fe, $80, $3f, $c0, $85, $fa, $2b, $d4
    db $91, $ee, $3b, $c4, $d5, $aa, $3f, $c0, $b5, $0a, $fa, $05, $f5, $0a, $ff, $00
    db $55, $aa, $ff, $00, $dd, $22, $ff, $00, $55, $aa, $bb, $44, $55, $aa, $ff, $00
    db $54, $ab, $f9, $07, $d7, $2b, $fb, $07, $55, $aa, $fa, $05, $cb, $3f, $7f, $ff
    db $ff, $ff, $dd, $ff, $ff, $ff, $77, $ff, $55, $aa, $ab, $54, $9d, $e2, $4e, $f1
    db $f8, $ff, $fc, $ff, $fe, $ff, $77, $ff, $55, $aa, $bb, $44, $55, $aa, $ff, $00
    db $55, $aa, $bb, $44, $55, $aa, $fe, $01, $55, $aa, $bb, $44, $55, $aa, $ff, $00
    db $55, $aa, $bf, $40, $55, $aa, $ef, $10, $55, $aa, $bf, $40, $55, $aa, $fe, $01
    db $55, $aa, $ff, $00, $55, $aa, $ff, $00, $56, $af, $bc, $47, $52, $af, $fd, $07
    db $56, $af, $f5, $0f, $53, $af, $f5, $0f, $fd, $fa, $57, $f8, $fd, $fa, $57, $f8
    db $fd, $fa, $53, $fc, $fd, $fa, $53, $fc, $55, $aa, $ab, $54, $55, $aa, $fb, $04
    db $51, $ae, $f8, $07, $50, $af, $f8, $07, $7b, $be, $b4, $7f, $fe, $3f, $df, $3f
    db $4f, $bf, $be, $41, $15, $ea, $00, $ff, $f8, $0f, $fa, $0d, $a9, $fe, $70, $ff
    db $fa, $ff, $90, $7f, $42, $bf, $00, $ff, $55, $aa, $ba, $45, $55, $aa, $ee, $11
    db $55, $aa, $bb, $44, $55, $aa, $ef, $10, $55, $aa, $fb, $04, $55, $aa, $ff, $00
    db $55, $aa, $bb, $44, $55, $aa, $ff, $00, $55, $aa, $bb, $44, $55, $aa, $ef, $10
    db $55, $aa, $bb, $44, $55, $aa, $ff, $00, $5e, $af, $b5, $4f, $5a, $af, $e5, $1f
    db $5a, $af, $e5, $1f, $4a, $bf, $e1, $1f, $ab, $fc, $5b, $fc, $ed, $fa, $53, $fc
    db $eb, $fc, $5b, $fc, $bb, $fc, $53, $fc, $54, $ab, $ff, $00, $d5, $2a, $ff, $00
    db $55, $aa, $ff, $00, $5d, $a2, $ff, $00, $88, $ff, $aa, $55, $d5, $2a, $ff, $00
    db $75, $8a, $ff, $00, $dd, $22, $ff, $00, $8a, $ff, $00, $ff, $55, $aa, $ff, $00
    db $57, $a8, $ff, $00, $dd, $22, $ff, $00, $55, $aa, $bb, $44, $55, $aa, $ee, $11
    db $55, $aa, $ab, $54, $00, $ff, $77, $00, $55, $aa, $bb, $44, $55, $aa, $fe, $01
    db $55, $aa, $bb, $44, $40, $bf, $77, $00, $55, $aa, $ab, $54, $55, $aa, $ef, $10
    db $55, $aa, $bf, $40, $44, $bb, $77, $00, $4a, $bf, $e5, $1f, $4a, $bf, $e1, $1f
    db $4a, $bf, $a0, $5f, $4a, $bf, $70, $1f, $6b, $fc, $df, $7c, $2b, $fc, $97, $7c
    db $2d, $fe, $96, $7d, $28, $ff, $37, $7c, $57, $a8, $ff, $00, $5d, $a2, $ff, $00
    db $55, $aa, $aa, $55, $45, $ba, $55, $00, $57, $a8, $bf, $40, $55, $aa, $ff, $00
    db $55, $aa, $ab, $54, $55, $aa, $55, $00, $55, $aa, $ff, $00, $d5, $2a, $ff, $00
    db $55, $aa, $bf, $40, $55, $aa, $55, $00, $ff, $00, $dd, $00, $ff, $00, $55, $00
    db $ff, $00, $dd, $00, $ff, $00, $55, $00, $ff, $00, $d5, $00, $ff, $00, $55, $00
    db $ff, $00, $55, $00, $bf, $00, $55, $00, $ff, $00, $dd, $00, $ff, $00, $55, $00
    db $ff, $00, $55, $00, $ff, $00, $55, $00, $ea, $1f, $74, $1f, $fa, $1f, $70, $1f
    db $ca, $3f, $74, $1f, $da, $3f, $56, $3f, $af, $7c, $37, $7c, $fc, $3e, $77, $3e
    db $fe, $3f, $5f, $3f, $ff, $3f, $5f, $3f, $ff, $00, $55, $00, $ff, $00, $55, $00
    db $ff, $00, $dd, $00, $ff, $80, $d5, $c0, $ff, $00, $55, $00, $ff, $00, $55, $00
    db $ff, $00, $55, $00, $ff, $00, $57, $00, $ff, $00, $55, $00, $ff, $00, $55, $00
    db $ff, $00, $dd, $00, $ff, $00, $ff, $00, $ff, $00, $55, $00, $bb, $00, $55, $00
    db $ff, $00, $55, $00, $bb, $00, $55, $00, $ff, $00, $55, $00, $ff, $00, $55, $00
    db $ff, $00, $55, $00, $ff, $00, $55, $00, $ff, $00, $5d, $00, $ff, $00, $57, $00
    db $ff, $00, $ff, $00, $ff, $00, $7f, $00, $ee, $3f, $d4, $3f, $eb, $3e, $d4, $3f
    db $ee, $3f, $d5, $3f, $ef, $3f, $57, $3f, $ff, $3f, $df, $3f, $ff, $3f, $e7, $1f
    db $6f, $9f, $d8, $07, $40, $bf, $14, $ff, $e8, $ff, $d5, $ff, $fa, $ff, $70, $ff
    db $fa, $ff, $f0, $ff, $02, $ff, $00, $ff, $15, $ea, $55, $ff, $aa, $ff, $00, $ff
    db $aa, $ff, $00, $ff, $02, $ff, $00, $ff, $55, $aa, $44, $ff, $aa, $ff, $01, $ff
    db $aa, $ff, $00, $ff, $00, $ff, $00, $ff, $ef, $00, $55, $00, $bb, $00, $55, $00
    db $ee, $00, $55, $00, $ba, $00, $55, $00, $ff, $00, $55, $00, $bf, $00, $55, $00
    db $ee, $00, $55, $00, $aa, $00, $55, $00, $ff, $00, $df, $00, $ff, $00, $55, $00
    db $ef, $00, $55, $00, $aa, $00, $55, $00, $e8, $3f, $90, $7f, $eb, $3f, $fd, $1f
    db $cf, $3f, $55, $00, $aa, $00, $55, $00, $80, $ff, $02, $fd, $aa, $ff, $55, $ff
    db $ff, $ff, $f8, $07, $aa, $00, $55, $00, $00, $ff, $aa, $55, $a0, $ff, $55, $ff
    db $ff, $ff, $5f, $ff, $bf, $00, $55, $00, $00, $ff, $a2, $5d, $04, $fb, $51, $ff
    db $ff, $ff, $fd, $ff, $4b, $bf, $55, $00, $00, $ff, $20, $df, $00, $ff, $00, $ff
    db $ee, $ff, $d5, $ff, $ff, $ff, $7e, $01, $ee, $00, $55, $00, $aa, $00, $55, $00
    db $ee, $00, $55, $00, $aa, $00, $55, $00, $ee, $00, $55, $00, $aa, $00, $55, $00
    db $ea, $00, $55, $00, $aa, $00, $55, $00, $ee, $00, $55, $00, $aa, $00, $55, $00
    db $ee, $00, $55, $00, $aa, $00, $55, $00, $ee, $00, $55, $00, $aa, $00, $55, $00
    db $ae, $00, $55, $00, $aa, $00, $55, $00, $ee, $00, $55, $00, $aa, $00, $55, $00
    db $ee, $00, $55, $00, $aa, $00, $55, $00, $ee, $00, $55, $00, $aa, $00, $55, $00
    db $ee, $00, $55, $00, $aa, $00, $55, $00, $ee, $00, $55, $00, $aa, $00, $55, $00
    db $ee, $00, $55, $00, $aa, $00, $55, $00, $ee, $00, $55, $00, $bb, $00, $55, $00
    db $ee, $00, $55, $00, $aa, $00, $55, $00, $aa, $ff, $00, $ff, $2a, $ff, $28, $d7
    db $81, $fe, $20, $df, $02, $ff, $08, $f7, $aa, $ff, $45, $ff, $ab, $ff, $47, $ff
    db $0f, $ff, $54, $ff, $aa, $ff, $00, $ff, $a6, $fb, $c9, $f7, $a6, $fb, $09, $f7
    db $a2, $ff, $49, $f7, $a6, $fb, $09, $f7, $95, $ea, $3f, $c0, $d5, $aa, $3f, $c0
    db $97, $e8, $3f, $c0, $95, $ea, $3f, $c0, $75, $8a, $ff, $00, $5d, $a2, $ff, $00
    db $55, $aa, $bf, $40, $55, $aa, $ff, $00, $53, $af, $ff, $07, $53, $af, $e7, $1f
    db $7f, $bf, $9f, $7f, $3f, $ff, $77, $ff, $ff, $ff, $df, $ff, $ff, $ff, $77, $ff
    db $ff, $ff, $ff, $ff, $ff, $ff, $77, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $77, $ff
    db $ff, $ff, $ff, $ff, $ff, $ff, $77, $ff, $80, $ff, $00, $ff, $54, $ab, $ff, $00
    db $57, $a8, $ff, $00, $d5, $2a, $ff, $00, $a8, $ff, $00, $ff, $40, $bf, $fe, $01
    db $75, $8a, $ff, $00, $d5, $2a, $ff, $00, $86, $fb, $09, $f7, $0e, $f3, $e9, $17
    db $52, $af, $f9, $07, $5e, $a3, $f9, $07, $95, $ea, $3f, $c0, $95, $ea, $3f, $c0
    db $95, $ea, $3f, $c0, $15, $ea, $3f, $c0, $55, $aa, $fe, $01, $54, $ab, $fe, $01
    db $56, $a9, $fe, $01, $5d, $a2, $ff, $00, $ff, $ff, $ff, $ff, $ff, $ff, $f7, $ff
    db $ff, $ff, $ff, $ff, $ff, $ff, $7f, $ff, $ff, $ff, $df, $ff, $ff, $ff, $77, $ff
    db $ff, $ff, $ff, $ff, $ff, $ff, $f7, $ff, $ff, $ff, $fd, $ff, $ff, $ff, $77, $ff
    db $ff, $ff, $ff, $ff, $ff, $ff, $77, $ff, $57, $a8, $ff, $00, $5d, $a2, $ff, $00
    db $55, $aa, $ff, $00, $55, $aa, $55, $00, $55, $aa, $ff, $00, $5d, $a2, $ff, $00
    db $55, $aa, $ff, $00, $55, $aa, $55, $00, $52, $af, $f9, $07, $5e, $a3, $f9, $07
    db $52, $af, $f9, $07, $52, $af, $51, $07, $95, $ea, $3b, $c4, $15, $ea, $3f, $c0
    db $95, $ea, $3f, $c0, $14, $eb, $d5, $00, $55, $aa, $bf, $40, $5d, $a2, $ff, $00
    db $55, $aa, $bf, $40, $00, $ff, $55, $00, $7f, $ff, $bf, $7f, $ff, $3f, $ff, $1f
    db $5f, $af, $b9, $47, $04, $fb, $55, $00, $ff, $ff, $ff, $ff, $ff, $ff, $77, $ff
    db $ff, $ff, $ff, $ff, $bf, $ff, $4f, $1f, $ff, $ff, $df, $ff, $ff, $ff, $77, $ff
    db $ff, $ff, $dd, $ff, $ff, $ff, $54, $ff, $ff, $00, $55, $00, $ff, $00, $55, $00
    db $ff, $00, $dd, $00, $ff, $00, $ff, $00, $ff, $00, $55, $00, $bb, $00, $55, $00
    db $ff, $00, $d5, $00, $ff, $00, $55, $00, $fa, $07, $50, $07, $ba, $07, $51, $07
    db $fa, $07, $50, $07, $fa, $07, $50, $07, $7f, $80, $15, $c0, $7b, $80, $15, $c0
    db $ff, $80, $15, $c0, $ff, $80, $57, $80, $ff, $00, $55, $00, $bb, $00, $55, $00
    db $ff, $00, $fd, $00, $fd, $02, $ff, $00, $ff, $00, $55, $00, $ba, $00, $54, $01
    db $ff, $03, $dd, $07, $4f, $bf, $e5, $1f, $ef, $1f, $4d, $1f, $af, $1f, $57, $ff
    db $ff, $ff, $5d, $ff, $ff, $ff, $ff, $ff, $fe, $e0, $55, $e0, $af, $f0, $5d, $f0
    db $fb, $fc, $54, $ff, $ea, $ff, $50, $ff, $77, $88, $0b, $f4, $aa, $ff, $11, $ff
    db $aa, $ff, $44, $ff, $2a, $ff, $00, $ff, $ff, $00, $dd, $00, $a0, $ff, $01, $ff
    db $a2, $ff, $45, $ff, $bf, $ff, $1f, $ff, $fe, $0f, $cc, $1f, $3a, $ff, $7c, $ff
    db $aa, $ff, $54, $ff, $ea, $ff, $d0, $ff, $ff, $80, $1d, $c0, $7f, $80, $37, $c0
    db $ff, $80, $5d, $80, $7f, $80, $f5, $00, $7f, $80, $fd, $00, $ff, $00, $75, $00
    db $ff, $00, $fd, $00, $ff, $00, $55, $00, $ff, $00, $ff, $00, $ff, $00, $55, $00
    db $ff, $00, $55, $00, $ba, $00, $55, $00, $2f, $ff, $fe, $01, $ff, $00, $77, $00
    db $ff, $00, $55, $00, $ab, $00, $55, $00, $fe, $ff, $5f, $ff, $ff, $00, $75, $00
    db $ff, $00, $55, $00, $ab, $00, $55, $00, $88, $ff, $00, $ff, $00, $ff, $08, $f7
    db $ea, $ff, $55, $ff, $ff, $ff, $81, $7f, $ae, $ff, $00, $ff, $03, $ff, $00, $ff
    db $a8, $ff, $55, $ff, $fb, $ff, $57, $ff, $ba, $ff, $54, $ff, $fa, $ff, $54, $ff
    db $af, $fe, $54, $ff, $bb, $fe, $f5, $fe, $7f, $80, $d5, $00, $bf, $00, $55, $00
    db $ff, $00, $55, $00, $fb, $00, $55, $00, $ff, $00, $55, $00, $bb, $00, $55, $00
    db $ff, $00, $55, $00, $bb, $00, $55, $00, $ee, $00, $55, $00, $ba, $00, $55, $00
    db $ee, $00, $55, $00, $bb, $00, $55, $00, $ee, $00, $55, $00, $aa, $00, $55, $00
    db $ee, $00, $55, $00, $aa, $00, $55, $00, $ee, $00, $55, $00, $aa, $00, $55, $00
    db $ae, $00, $55, $00, $aa, $00, $55, $00, $ef, $00, $55, $00, $aa, $00, $55, $00
    db $ea, $00, $55, $00, $aa, $00, $55, $00, $fd, $02, $55, $00, $aa, $00, $55, $00
    db $ee, $00, $55, $00, $aa, $00, $55, $00, $29, $fe, $55, $00, $aa, $00, $55, $00
    db $ee, $00, $55, $00, $aa, $00, $55, $00, $ee, $00, $55, $00, $aa, $00, $55, $00
    db $aa, $00, $55, $00, $aa, $00, $55, $00, $ee, $00, $55, $00, $aa, $00, $55, $00
    db $aa, $00, $55, $00, $aa, $00, $11, $00, $ee, $00, $55, $00, $aa, $00, $55, $00
    db $aa, $00, $55, $00, $aa, $00, $55, $00, $ee, $00, $55, $00, $aa, $00, $55, $00
    db $aa, $00, $55, $00, $aa, $00, $55, $00, $aa, $00, $55, $00, $aa, $00, $55, $00
    db $aa, $00, $55, $00, $aa, $00, $55, $00

    ; padding
    ds $800, $00
