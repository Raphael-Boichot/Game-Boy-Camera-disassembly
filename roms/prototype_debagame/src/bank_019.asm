; Pocket Camera Prototype (Japan) ("DEBAGAME"), bank $19. Written by tools/make_source.py from roms/prototype_debagame/pocketcamera_proto.sym and the tables of
; roms/prototype_debagame/disasm/ (mgbdis + tools/sym_fix.py). The comment of a label is its tag (C / I / ?) and note; `; $XXXX` is the ROM address.


SECTION "ROM Bank $019", ROMX[$4000], BANK[$19]


; ================================================================================================================
; BankNumber_19_4000
; -- cross-references, generated from the code --
; Data: 1 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: the bank number, compared by the ROM self-test 00:06F5 (BANK_TEST)
BankNumber_19_4000::
    db $19


; ================================================================================================================
; Leftover_19_4001_Unused_TCRF_FaceDrawing2_FACE6_Gfx_Part5001
; -- cross-references, generated from the code --
; Data: binary (256 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover copy: 256 bytes; an exact copy of these bytes of Unused_TCRF_FaceDrawing2_FACE6_Gfx (from 06:5001, its
; light background: FF 00 repeated), continued by the copy at 19:4104; bytes 19:4101-4103 are the PC value of the bank
; head (Leftover_19_4101_PcRam); nothing in this build reads it
Leftover_19_4001_Unused_TCRF_FaceDrawing2_FACE6_Gfx_Part5001::
    INCBIN "data/bank_19/Leftover_19_4001_Unused_TCRF_FaceDrawing2_FACE6_Gfx_Part5001.bin" ; $4001, 256 bytes

; ================================================================================================================
; Leftover_19_4101_PcRam
; -- cross-references, generated from the code --
; Data: 3 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover PC memory: 3 bytes; 3 of the 4 bytes of the 32-bit value $C25EC000 at 19:4100 (see
; Leftover_07_4101_PcRam: every bank from $07 holds one at offset $100), written over the copy of face drawing 2
Leftover_19_4101_PcRam::
    db $c0, $5e, $c2


; ================================================================================================================
; Leftover_19_4104_Unused_TCRF_FaceDrawing2_FACE6_Gfx_Part5104
; -- cross-references, generated from the code --
; Data: 252 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: an exact copy of 252 bytes of Unused_TCRF_FaceDrawing2_FACE6_Gfx (from 06:5104, a part of the block)
; that nothing in this build reads, runs or explains (never read nor run in the L2 runs)
Leftover_19_4104_Unused_TCRF_FaceDrawing2_FACE6_Gfx_Part5104::
    db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff
    db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff
    db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff
    db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff
    db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff
    db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $03, $ff, $07, $ff, $00, $ff
    db $00, $ff, $00, $ff, $00, $ff, $03, $fe, $3e, $e8, $e8, $e7, $e7, $ff, $00, $ff
    db $00, $ff, $00, $ff, $01, $ff, $ff, $00, $00, $07, $07, $ff, $ff, $ff, $00, $ff
    db $60, $df, $d0, $8f, $8c, $ff, $ff, $00, $00, $fe, $fe, $ff, $ff, $ff, $00, $ff
    db $00, $ff, $00, $ff, $00, $ff, $c0, $ff, $f8, $1f, $1c, $cf, $c7, $ff, $00, $ff
    db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff
    db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff
    db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff
    db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff
    db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff
    db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff


; ================================================================================================================
; Leftover_19_4200_Grid381Digits
; -- cross-references, generated from the code --
; Data: binary (15871 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: 15871 bytes: structured array of unknown kind (owner, 2026-11-23: set aside as typed data of unknown kind): part
; of the second of the two arrays of 381 columns laid through the image before the bank heads (banks $11-$19, one code
; $30-$3F a byte, the value 0-15; tools/proto_grids.py, README, the two ...
Leftover_19_4200_Grid381Digits::
    INCBIN "data/bank_19/Leftover_19_4200_Grid381Digits.bin" ; $4200, 15871 bytes

; ================================================================================================================
; BankNumber_19_7FFF
; -- cross-references, generated from the code --
; Data: 1 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: the bank number, compared by the ROM self-test 00:06F5 (BANK_TEST)
BankNumber_19_7FFF::
    db $19
