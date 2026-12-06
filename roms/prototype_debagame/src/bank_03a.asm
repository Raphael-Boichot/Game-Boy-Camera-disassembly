; Pocket Camera Prototype (Japan) ("DEBAGAME"), bank $3A. Written by tools/make_source.py from roms/prototype_debagame/pocketcamera_proto.sym and the tables of
; roms/prototype_debagame/disasm/ (mgbdis + tools/sym_fix.py). The comment of a label is its tag (C / I / ?) and note; `; $XXXX` is the ROM address.


SECTION "ROM Bank $03a", ROMX[$4000], BANK[$3a]


; ================================================================================================================
; BankNumber_3A_4000
; -- cross-references, generated from the code --
; Data: 1 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: the bank number, compared by the ROM self-test 00:06F5 (BANK_TEST)
BankNumber_3A_4000::
    db $3a


; ================================================================================================================
; Leftover_3A_4001_PcRam
; -- cross-references, generated from the code --
; Data: binary (511 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover PC memory: 511 bytes (3A:4001-41FF), a leftover run that holds 1 x86 function prologues (55 8B EC: push
; bp / mov bp,sp; $EC is no Game Boy opcode; 1 in the whole leftover run); bytes that read as 16-bit x86 code (39 near
; calls and 15 RET / RETF in a linear decode; no 512-byte block of the ...
Leftover_3A_4001_PcRam::
    INCBIN "data/bank_3a/Leftover_3A_4001_PcRam.bin" ; $4001, 511 bytes

; ================================================================================================================
; Leftover_3A_4200_Gfx_03_4001_FNTOOE3_Part4200
; -- cross-references, generated from the code --
; Data: binary (5633 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: an exact copy of 5633 bytes of Gfx_03_4001_FNTOOE3 (from 03:4200, a part of the block) that nothing in
; this build reads, runs or explains (never read nor run in the L2 runs)
Leftover_3A_4200_Gfx_03_4001_FNTOOE3_Part4200::
    INCBIN "data/bank_3a/Leftover_3A_4200_Gfx_03_4001_FNTOOE3_Part4200.bin" ; $4200, 5633 bytes

; ================================================================================================================
; Leftover_3A_5801_Map_03_5801_BG_MOVIE
; -- cross-references, generated from the code --
; Data: binary (576 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: an exact copy of Map_03_5801_BG_MOVIE (03:5801, 576 bytes) that nothing in this build reads, runs or
; explains (never read nor run in the L2 runs)
Leftover_3A_5801_Map_03_5801_BG_MOVIE::
    INCBIN "data/bank_3a/Leftover_3A_5801_Map_03_5801_BG_MOVIE.bin" ; $5801, 576 bytes

; ================================================================================================================
; Leftover_3A_5A41_Gfx_03_5A41_CONF2_Part5A41
; -- cross-references, generated from the code --
; Data: binary (3268 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: an exact copy of 3268 bytes of Gfx_03_5A41_CONF2 (from 03:5A41, a part of the block) that nothing in
; this build reads, runs or explains (never read nor run in the L2 runs)
Leftover_3A_5A41_Gfx_03_5A41_CONF2_Part5A41::
    INCBIN "data/bank_3a/Leftover_3A_5A41_Gfx_03_5A41_CONF2_Part5A41.bin" ; $5A41, 3268 bytes

; ================================================================================================================
; Leftover_3A_6705_Gfx_03_5A41_CONF2_VariantPart6705
; -- cross-references, generated from the code --
; Data: 60 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: 60 bytes between two pieces of a copy of Gfx_03_5A41_CONF2 at the same shift, where this copy differs
; from the block (03:6705; 15 % of the bytes equal): an edited version; nothing in this build reads, runs or explains
; it (never read nor run in the L2 runs)
Leftover_3A_6705_Gfx_03_5A41_CONF2_VariantPart6705::
    db $30, $31, $1f, $3f, $1c, $1e, $18, $18, $18, $19, $1f, $3f, $00, $00, $00, $20
    db $e0, $f0, $f1, $f9, $00, $00, $00, $00, $c1, $e3, $e1, $f1, $00, $00, $40, $40
    db $60, $68, $f9, $fb, $61, $f1, $60, $68, $fe, $fe, $ff, $ef, $00, $00, $00, $00
    db $30, $38, $f8, $fc, $80, $c0, $00, $0c, $3c, $7e, $f6, $fe


; ================================================================================================================
; Leftover_3A_6741_Gfx_03_5A41_CONF2_Part6741
; -- cross-references, generated from the code --
; Data: 192 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: an exact copy of 192 bytes of Gfx_03_5A41_CONF2 (from 03:6741, a part of the block) that nothing in
; this build reads, runs or explains (never read nor run in the L2 runs)
Leftover_3A_6741_Gfx_03_5A41_CONF2_Part6741::
    db $30, $30, $23, $73, $61, $61, $61, $61, $21, $73, $33, $3b, $0e, $1f, $00, $00
    db $09, $19, $91, $99, $91, $b1, $bf, $bf, $21, $b1, $21, $61, $61, $61, $00, $00
    db $99, $99, $99, $99, $91, $99, $91, $b3, $b3, $b3, $b3, $b3, $b3, $b3, $00, $00
    db $a4, $b6, $94, $bc, $1c, $9c, $0c, $1c, $0c, $0c, $0c, $0c, $08, $0c, $00, $00
    db $1c, $3c, $3c, $3c, $4c, $6c, $8c, $cc, $0c, $8c, $0c, $1c, $04, $0c, $00, $00
    db $1b, $1f, $11, $1b, $20, $30, $40, $60, $00, $40, $00, $80, $00, $00, $00, $00
    db $e8, $ec, $d0, $d0, $c5, $c5, $c5, $c5, $48, $f8, $31, $71, $02, $02, $00, $00
    db $3e, $3e, $32, $37, $73, $73, $70, $70, $b0, $f0, $30, $b0, $00, $10, $00, $00
    db $30, $30, $20, $70, $60, $60, $60, $60, $20, $71, $33, $3b, $0c, $1e, $00, $00
    db $18, $18, $1f, $1f, $10, $18, $10, $b0, $b0, $b0, $30, $30, $30, $30, $00, $00
    db $46, $66, $c4, $ce, $cc, $cc, $cc, $cc, $c4, $ce, $c6, $c7, $81, $c3, $00, $00
    db $00, $00, $70, $70, $30, $30, $30, $30, $20, $70, $60, $60, $c0, $e0, $00, $00


; ================================================================================================================
; Leftover_3A_6801_Gfx_03_5A41_CONF2_VariantPart6801
; -- cross-references, generated from the code --
; Data: 60 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: 60 bytes between two pieces of a copy of Gfx_03_5A41_CONF2 at the same shift, where this copy differs
; from the block (03:6801; 12 % of the bytes equal): an edited version; nothing in this build reads, runs or explains
; it (never read nor run in the L2 runs)
Leftover_3A_6801_Gfx_03_5A41_CONF2_VariantPart6801::
    db $30, $38, $34, $36, $32, $33, $21, $71, $63, $63, $44, $66, $88, $d8, $00, $00
    db $61, $71, $41, $e1, $81, $c1, $00, $80, $e1, $e1, $38, $7c, $08, $18, $00, $00
    db $eb, $fb, $f8, $78, $e1, $e1, $7b, $7f, $f3, $fb, $61, $61, $20, $20, $00, $00
    db $c0, $c0, $d0, $d8, $88, $8c, $bc, $be, $e4, $e6, $86, $c6


; ================================================================================================================
; Leftover_3A_683D_Gfx_01_4001_FNTOOE1_Part47FD
; -- cross-references, generated from the code --
; Data: binary (262 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: an exact copy of 262 bytes of Gfx_01_4001_FNTOOE1 (from 01:47FD, a part of the block) that nothing in
; this build reads, runs or explains (never read nor run in the L2 runs)
Leftover_3A_683D_Gfx_01_4001_FNTOOE1_Part47FD::
    INCBIN "data/bank_3a/Leftover_3A_683D_Gfx_01_4001_FNTOOE1_Part47FD.bin" ; $683D, 262 bytes

; ================================================================================================================
; Leftover_3A_6943_Gfx_03_5A41_CONF2_Part6943
; -- cross-references, generated from the code --
; Data: binary (2302 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: an exact copy of 2302 bytes of Gfx_03_5A41_CONF2 (from 03:6943, a part of the block) that nothing in
; this build reads, runs or explains (never read nor run in the L2 runs)
Leftover_3A_6943_Gfx_03_5A41_CONF2_Part6943::
    INCBIN "data/bank_3a/Leftover_3A_6943_Gfx_03_5A41_CONF2_Part6943.bin" ; $6943, 2302 bytes

; ================================================================================================================
; Leftover_3A_7241_Map_03_7241_BG_CONF
; -- cross-references, generated from the code --
; Data: binary (576 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: an exact copy of Map_03_7241_BG_CONF (03:7241, 576 bytes) that nothing in this build reads, runs or
; explains (never read nor run in the L2 runs)
Leftover_3A_7241_Map_03_7241_BG_CONF::
    INCBIN "data/bank_3a/Leftover_3A_7241_Map_03_7241_BG_CONF.bin" ; $7241, 576 bytes

; ================================================================================================================
; Leftover_3A_7481_Map_03_7481_BG_F_SCR
; -- cross-references, generated from the code --
; Data: binary (576 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: an exact copy of 576 bytes of Map_03_7481_BG_F_SCR (from 03:7481); step 4b-4: a run of 1760 bytes, 100
; % equal at that shift; nothing in this build reads, runs or explains it (never read nor run in the L2 runs)
Leftover_3A_7481_Map_03_7481_BG_F_SCR::
    INCBIN "data/bank_3a/Leftover_3A_7481_Map_03_7481_BG_F_SCR.bin" ; $7481, 576 bytes

; ================================================================================================================
; Leftover_3A_76C1_Map_03_76C1_BG_EDIT
; -- cross-references, generated from the code --
; Data: binary (1024 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: an exact copy of 1024 bytes of Map_03_76C1_BG_EDIT (from 03:76C1); step 4b-4: a run of 1760 bytes, 100
; % equal at that shift; nothing in this build reads, runs or explains it (never read nor run in the L2 runs)
Leftover_3A_76C1_Map_03_76C1_BG_EDIT::
    INCBIN "data/bank_3a/Leftover_3A_76C1_Map_03_76C1_BG_EDIT.bin" ; $76C1, 1024 bytes

; ================================================================================================================
; Leftover_3A_7AC1_Map_03_7AC1_BG_EDITW
; -- cross-references, generated from the code --
; Data: binary (1342 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: an exact copy of 160 bytes of Map_03_7AC1_BG_EDITW (from 03:7AC1); step 4b-4: a run of 1760 bytes, 100
; % equal at that shift; nothing in this build reads, runs or explains it (never read nor run in the L2 runs)
Leftover_3A_7AC1_Map_03_7AC1_BG_EDITW::
    INCBIN "data/bank_3a/Leftover_3A_7AC1_Map_03_7AC1_BG_EDITW.bin" ; $7AC1, 1342 bytes

; ================================================================================================================
; BankNumber_3A_7FFF
; -- cross-references, generated from the code --
; Data: 1 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: the bank number, compared by the ROM self-test 00:06F5 (BANK_TEST)
BankNumber_3A_7FFF::
    db $3a
