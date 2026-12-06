; Pocket Camera Prototype (Japan) ("DEBAGAME"), bank $18. Written by tools/make_source.py from roms/prototype_debagame/pocketcamera_proto.sym and the tables of
; roms/prototype_debagame/disasm/ (mgbdis + tools/sym_fix.py). The comment of a label is its tag (C / I / ?) and note; `; $XXXX` is the ROM address.


SECTION "ROM Bank $018", ROMX[$4000], BANK[$18]


; ================================================================================================================
; BankNumber_18_4000
; -- cross-references, generated from the code --
; Data: 1 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: the bank number, compared by the ROM self-test 00:06F5 (BANK_TEST)
BankNumber_18_4000::
    db $18


; ================================================================================================================
; Leftover_18_4001_Unused_TCRF_FaceDrawing1_FACE5_Gfx_Part44DB
; -- cross-references, generated from the code --
; Data: 92 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: an exact copy of 92 bytes of Unused_TCRF_FaceDrawing1_FACE5_Gfx (from 06:44DB, a part of the block)
; that nothing in this build reads, runs or explains (never read nor run in the L2 runs)
Leftover_18_4001_Unused_TCRF_FaceDrawing1_FACE5_Gfx_Part44DB::
    db $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00
    db $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00
    db $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00
    db $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00
    db $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00
    db $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $01, $ff, $01


; ================================================================================================================
; Leftover_18_405D_Unused_TCRF_FaceDrawing4_FACE8_Gfx_Part705D
; -- cross-references, generated from the code --
; Data: 164 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: an exact copy of 164 bytes of Unused_TCRF_FaceDrawing4_FACE8_Gfx (from 06:705D, a part of the block)
; that nothing in this build reads, runs or explains (never read nor run in the L2 runs)
Leftover_18_405D_Unused_TCRF_FaceDrawing4_FACE8_Gfx_Part705D::
    db $ff, $03, $ff, $03, $c0, $c0, $83, $83, $86, $86, $88, $88, $88, $88, $08, $08
    db $04, $04, $07, $07, $00, $00, $ff, $ff, $7c, $7c, $fe, $fe, $fe, $fe, $fe, $fe
    db $fc, $fc, $00, $00, $00, $00, $c0, $c0, $30, $30, $10, $10, $08, $08, $08, $08
    db $08, $08, $f8, $f8, $00, $00, $00, $00, $01, $01, $03, $03, $02, $02, $01, $01
    db $00, $00, $00, $00, $00, $00, $1f, $1f, $f3, $f3, $07, $07, $07, $07, $07, $07
    db $e7, $e7, $1d, $1d, $00, $00, $f0, $f0, $fc, $fc, $f2, $f2, $f9, $f9, $f9, $f9
    db $f1, $f1, $f7, $f7, $03, $02, $03, $02, $03, $02, $03, $02, $03, $02, $03, $02
    db $03, $02, $03, $02, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00
    db $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00
    db $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00
    db $ff, $00, $ff, $00


; ================================================================================================================
; Leftover_18_4101_PcRam
; -- cross-references, generated from the code --
; Data: 3 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover PC memory: 3 bytes; 3 of the 4 bytes of the 32-bit value $C21A2000 at 18:4100; every bank from $07 to
; $3F holds such a value at offset $100, each a different multiple of $1000 between $C1BE0000 and $C2650000 (an
; address of the PC's system memory, not Game Boy data: the owner's PC-memory ...
Leftover_18_4101_PcRam::
    db $20, $1a, $c2


; ================================================================================================================
; Leftover_18_4104_Unused_TCRF_FaceDrawing4_FACE8_Gfx_Part7104
; -- cross-references, generated from the code --
; Data: 252 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: an exact copy of 252 bytes of Unused_TCRF_FaceDrawing4_FACE8_Gfx (from 06:7104, a part of the block)
; that nothing in this build reads, runs or explains (never read nor run in the L2 runs)
Leftover_18_4104_Unused_TCRF_FaceDrawing4_FACE8_Gfx_Part7104::
    db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff
    db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff
    db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff
    db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff
    db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $02, $fe
    db $02, $fe, $02, $fe, $02, $fe, $06, $fc, $04, $fc, $04, $fc, $04, $01, $01, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $ff, $ff, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $80, $80, $00
    db $00, $00, $00, $00, $00, $00, $00, $04, $04, $0c, $0c, $08, $08, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $03, $03, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $f8, $f8, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $03, $02, $03
    db $02, $03, $02, $03, $02, $03, $02, $03, $02, $03, $02, $03, $02, $ff, $00, $ff
    db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff
    db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff
    db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff


; ================================================================================================================
; Leftover_18_4200_Grid381Digits
; -- cross-references, generated from the code --
; Data: binary (1459 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover array: 1459 bytes; structured array of unknown kind (owner, 2026-11-23): the second 381-column array
; (banks $11-$19, tools/proto_grids.py) runs on here, the digits $31, $33, $37, as the array that follows at 18:47B3,
; and four $07 and one $17; the grid tool takes only runs of bytes $30-$3F, ...
Leftover_18_4200_Grid381Digits::
    INCBIN "data/bank_18/Leftover_18_4200_Grid381Digits.bin" ; $4200, 1459 bytes

; ================================================================================================================
; Leftover_18_47B3_Grid381Digits
; -- cross-references, generated from the code --
; Data: binary (14412 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: 14412 bytes: structured array of unknown kind (owner, 2026-11-23: set aside as typed data of unknown kind): part
; of the second of the two arrays of 381 columns laid through the image before the bank heads (banks $11-$19, one code
; $30-$3F a byte, the value 0-15; tools/proto_grids.py, README, the two ...
Leftover_18_47B3_Grid381Digits::
    INCBIN "data/bank_18/Leftover_18_47B3_Grid381Digits.bin" ; $47B3, 14412 bytes

; ================================================================================================================
; BankNumber_18_7FFF
; -- cross-references, generated from the code --
; Data: 1 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: the bank number, compared by the ROM self-test 00:06F5 (BANK_TEST)
BankNumber_18_7FFF::
    db $18
