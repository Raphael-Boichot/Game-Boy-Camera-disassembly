; Pocket Camera Prototype (Japan) ("DEBAGAME"), bank $39. Written by tools/make_source.py from roms/prototype_debagame/pocketcamera_proto.sym and the tables of
; roms/prototype_debagame/disasm/ (mgbdis + tools/sym_fix.py). The comment of a label is its tag (C / I / ?) and note; `; $XXXX` is the ROM address.


SECTION "ROM Bank $039", ROMX[$4000], BANK[$39]


; ================================================================================================================
; BankNumber_39_4000
; DEBAGAME prototype: The bank number, compared by the ROM self-test 00:06F5 (BANK_TEST).
; -- cross-references, generated from the code --
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: the bank number, compared by the ROM self-test 00:06F5 (BANK_TEST)
BankNumber_39_4000::
    db $39

    ; padding
    ds $79, $00


; ================================================================================================================
; Leftover_39_407A_StreamA0
; DEBAGAME prototype: Leftover (download stream): 8 bytes; the checksum of the record before (1 byte); A0 header
; (record not verified: load 00:4FE8, 1018 data bytes) 7); the record is not verified: bytes after it were written
; over (tools/proto_leftover_streams.py, assets/download_streams_proto.csv). (I)
; -- cross-references, generated from the code --
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover (download stream): 8 bytes; the checksum of the record before (1 byte); A0 header (record not verified:
; load 00:4FE8, 1018 data bytes) 7); the record is not verified: bytes after it were written over
; (tools/proto_leftover_streams.py, assets/download_streams_proto.csv)
Leftover_39_407A_StreamA0::
    db $55, $a0, $ff, $03, $d0, $00, $e8, $4f

    ; padding
    ds $7f, $00

    db $f0, $18, $c2

    ; padding
    ds $79, $00


; ================================================================================================================
; Leftover_39_417D_Gfx_02_4001_FNTOOE2_Part417D
; -- cross-references, generated from the code --
; Data: binary (356 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: an exact copy of 356 bytes of Gfx_02_4001_FNTOOE2 (from 02:417D, a part of the block) that nothing in
; this build reads, runs or explains (never read nor run in the L2 runs)
Leftover_39_417D_Gfx_02_4001_FNTOOE2_Part417D::
    INCBIN "data/bank_39/Leftover_39_417D_Gfx_02_4001_FNTOOE2_Part417D.bin" ; $417D, 356 bytes

; ================================================================================================================
; Leftover_39_42E1_Unused_TCRF_ArrowCursor_TopRow_Gfx
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 2 tiles (32 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: an exact copy of Unused_TCRF_ArrowCursor_TopRow_Gfx (02:42E1, 32 bytes) that nothing in this build
; reads, runs or explains (never read nor run in the L2 runs)
Leftover_39_42E1_Unused_TCRF_ArrowCursor_TopRow_Gfx::
    INCBIN "data/bank_39/Leftover_39_42E1_Unused_TCRF_ArrowCursor_TopRow_Gfx.2bpp" ; $42E1, 32 bytes

; ================================================================================================================
; Leftover_39_4301_Gfx_02_4301_FNTOOE2_Tiles30to3D
; -- cross-references, generated from the code --
; Data: 224 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: an exact copy of Gfx_02_4301_FNTOOE2_Tiles30to3D (02:4301, 224 bytes) that nothing in this build reads,
; runs or explains (never read nor run in the L2 runs)
Leftover_39_4301_Gfx_02_4301_FNTOOE2_Tiles30to3D::
    db $20, $20, $30, $20, $13, $13, $18, $10, $0e, $0c, $03, $03, $00, $00, $00, $00
    db $04, $04, $0c, $04, $c8, $c8, $18, $08, $70, $30, $c0, $c0, $00, $00, $00, $00
    db $20, $20, $30, $20, $10, $10, $18, $10, $0e, $0c, $03, $03, $00, $00, $00, $00
    db $04, $04, $0c, $04, $f8, $f8, $18, $08, $70, $30, $c0, $c0, $00, $00, $00, $00
    db $20, $20, $30, $20, $10, $10, $18, $10, $0e, $0c, $03, $03, $00, $00, $00, $00
    db $04, $04, $0c, $04, $38, $38, $18, $08, $70, $30, $c0, $c0, $00, $00, $00, $00
    db $20, $20, $30, $20, $10, $10, $18, $10, $0e, $0c, $03, $03, $00, $00, $00, $00
    db $04, $04, $0c, $04, $18, $18, $18, $08, $70, $30, $c0, $c0, $00, $00, $00, $00
    db $20, $20, $30, $20, $10, $10, $18, $10, $0e, $0c, $03, $03, $00, $00, $00, $00
    db $04, $04, $0c, $04, $08, $08, $18, $08, $70, $30, $c0, $c0, $00, $00, $00, $00
    db $20, $20, $30, $20, $10, $10, $18, $10, $0e, $0c, $03, $03, $00, $00, $00, $00
    db $04, $04, $0c, $04, $08, $08, $18, $08, $70, $30, $c0, $c0, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00


; ================================================================================================================
; Leftover_39_43E1_Unused_TCRF_ArrowCursor_BottomRow_Gfx
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 2 tiles (32 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: an exact copy of Unused_TCRF_ArrowCursor_BottomRow_Gfx (02:43E1, 32 bytes) that nothing in this build
; reads, runs or explains (never read nor run in the L2 runs)
Leftover_39_43E1_Unused_TCRF_ArrowCursor_BottomRow_Gfx::
    INCBIN "data/bank_39/Leftover_39_43E1_Unused_TCRF_ArrowCursor_BottomRow_Gfx.2bpp" ; $43E1, 32 bytes

; ================================================================================================================
; Leftover_39_4401_Gfx_02_4401_FNTOOE2_Tiles40to17F
; -- cross-references, generated from the code --
; Data: binary (5120 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: an exact copy of Gfx_02_4401_FNTOOE2_Tiles40to17F (02:4401, 5120 bytes) that nothing in this build
; reads, runs or explains (never read nor run in the L2 runs)
Leftover_39_4401_Gfx_02_4401_FNTOOE2_Tiles40to17F::
    INCBIN "data/bank_39/Leftover_39_4401_Gfx_02_4401_FNTOOE2_Tiles40to17F.bin" ; $4401, 5120 bytes

; ================================================================================================================
; Leftover_39_5801_Map_02_5801_BG_BANK
; -- cross-references, generated from the code --
; Data: binary (576 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: an exact copy of Map_02_5801_BG_BANK (02:5801, 576 bytes) that nothing in this build reads, runs or
; explains (never read nor run in the L2 runs)
Leftover_39_5801_Map_02_5801_BG_BANK::
    INCBIN "data/bank_39/Leftover_39_5801_Map_02_5801_BG_BANK.bin" ; $5801, 576 bytes

; ================================================================================================================
; Leftover_39_5A41_Map_02_5A41_BGSRAM1
; -- cross-references, generated from the code --
; Data: binary (576 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: an exact copy of Map_02_5A41_BGSRAM1 (02:5A41, 576 bytes) that nothing in this build reads, runs or
; explains (never read nor run in the L2 runs)
Leftover_39_5A41_Map_02_5A41_BGSRAM1::
    INCBIN "data/bank_39/Leftover_39_5A41_Map_02_5A41_BGSRAM1.bin" ; $5A41, 576 bytes

; ================================================================================================================
; Leftover_39_5C81_Map_02_5C81_BGSRAM2
; -- cross-references, generated from the code --
; Data: binary (576 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: an exact copy of Map_02_5C81_BGSRAM2 (02:5C81, 576 bytes) that nothing in this build reads, runs or
; explains (never read nor run in the L2 runs)
Leftover_39_5C81_Map_02_5C81_BGSRAM2::
    INCBIN "data/bank_39/Leftover_39_5C81_Map_02_5C81_BGSRAM2.bin" ; $5C81, 576 bytes

; ================================================================================================================
; Leftover_39_5EC1_Map_02_5EC1_BGSRAM3
; -- cross-references, generated from the code --
; Data: binary (576 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: an exact copy of Map_02_5EC1_BGSRAM3 (02:5EC1, 576 bytes) that nothing in this build reads, runs or
; explains (never read nor run in the L2 runs)
Leftover_39_5EC1_Map_02_5EC1_BGSRAM3::
    INCBIN "data/bank_39/Leftover_39_5EC1_Map_02_5EC1_BGSRAM3.bin" ; $5EC1, 576 bytes

; ================================================================================================================
; Leftover_39_6101_Map_02_6101_BG_DUMP
; -- cross-references, generated from the code --
; Data: binary (576 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: an exact copy of Map_02_6101_BG_DUMP (02:6101, 576 bytes) that nothing in this build reads, runs or
; explains (never read nor run in the L2 runs)
Leftover_39_6101_Map_02_6101_BG_DUMP::
    INCBIN "data/bank_39/Leftover_39_6101_Map_02_6101_BG_DUMP.bin" ; $6101, 576 bytes

; ================================================================================================================
; Leftover_39_6341_Map_02_6341_BGPROTEC
; -- cross-references, generated from the code --
; Data: binary (576 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: an exact copy of Map_02_6341_BGPROTEC (02:6341, 576 bytes) that nothing in this build reads, runs or
; explains (never read nor run in the L2 runs)
Leftover_39_6341_Map_02_6341_BGPROTEC::
    INCBIN "data/bank_39/Leftover_39_6341_Map_02_6341_BGPROTEC.bin" ; $6341, 576 bytes

; ================================================================================================================
; Leftover_39_6581_Unused_PROGRAM_Gfx
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 128 tiles (2048 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: an exact copy of Unused_PROGRAM_Gfx (02:6581, 2048 bytes) that nothing in this build reads, runs or
; explains (never read nor run in the L2 runs)
Leftover_39_6581_Unused_PROGRAM_Gfx::
    INCBIN "data/bank_39/Leftover_39_6581_Unused_PROGRAM_Gfx.2bpp" ; $6581, 2048 bytes

; ================================================================================================================
; Leftover_39_6D81_Gfx_03_4001_FNTOOE3_Part4001
; -- cross-references, generated from the code --
; Data: binary (256 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: an exact copy of 256 bytes of Gfx_03_4001_FNTOOE3 (from 03:4001, a part of the block) that nothing in
; this build reads, runs or explains (never read nor run in the L2 runs)
Leftover_39_6D81_Gfx_03_4001_FNTOOE3_Part4001::
    INCBIN "data/bank_39/Leftover_39_6D81_Gfx_03_4001_FNTOOE3_Part4001.bin" ; $6D81, 256 bytes

; ================================================================================================================
; Leftover_39_6E81_Gfx_01_4001_FNTOOE1_Part4901
; -- cross-references, generated from the code --
; Data: 32 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: an exact copy of 32 bytes of Gfx_01_4001_FNTOOE1 (from 01:4901, a part of the block) that nothing in
; this build reads, runs or explains (never read nor run in the L2 runs)
Leftover_39_6E81_Gfx_01_4001_FNTOOE1_Part4901::
    db $00, $00, $44, $66, $44, $66, $44, $66, $47, $65, $39, $2d, $39, $29, $10, $18
    db $00, $00, $00, $00, $00, $00, $ce, $eb, $3c, $ae, $e8, $fc, $08, $8c, $c8, $ec


; ================================================================================================================
; Leftover_39_6EA1_Gfx_01_4001_FNTOOE1_VariantPart4921
; -- cross-references, generated from the code --
; Data: 15 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: 15 bytes between two pieces of a copy of Gfx_01_4001_FNTOOE1 at the same shift, where this copy differs
; from the block (01:4921; 33 % of the bytes equal): an edited version; nothing in this build reads, runs or explains
; it (never read nor run in the L2 runs)
Leftover_39_6EA1_Gfx_01_4001_FNTOOE1_VariantPart4921::
    db $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $38, $ef, $28, $ff


; ================================================================================================================
; Leftover_39_6EB0_Gfx_01_4001_FNTOOE1_Part4930
; -- cross-references, generated from the code --
; Data: 227 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: an exact copy of 227 bytes of Gfx_01_4001_FNTOOE1 (from 01:4930, a part of the block) that nothing in
; this build reads, runs or explains (never read nor run in the L2 runs)
Leftover_39_6EB0_Gfx_01_4001_FNTOOE1_Part4930::
    db $38, $00, $00, $00, $00, $10, $18, $00, $00, $00, $00, $10, $18, $00, $00, $00
    db $00, $00, $00, $00, $00, $10, $18, $00, $00, $00, $00, $10, $18, $20, $30, $00
    db $00, $00, $00, $08, $0c, $10, $18, $20, $30, $20, $30, $20, $30, $10, $18, $08
    db $0c, $00, $00, $20, $30, $10, $18, $08, $0c, $08, $0c, $08, $0c, $10, $18, $20
    db $30, $00, $00, $08, $0c, $10, $18, $20, $30, $40, $60, $20, $30, $10, $18, $08
    db $0c, $00, $00, $20, $30, $10, $18, $08, $0c, $04, $06, $08, $0c, $10, $18, $20
    db $30, $00, $00, $38, $3c, $20, $30, $20, $30, $20, $30, $20, $30, $20, $30, $38
    db $3c, $00, $00, $38, $3c, $08, $0c, $08, $0c, $08, $0c, $08, $0c, $08, $0c, $38
    db $3c, $00, $00, $00, $00, $10, $18, $10, $18, $7c, $7e, $10, $18, $10, $18, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $7c, $7e, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $7c, $7e, $00, $00, $7c, $7e, $00, $00, $00
    db $00, $00, $00, $00, $00, $44, $66, $38, $2c, $10, $18, $38, $2c, $44, $66, $00
    db $00, $00, $00, $02, $03, $04, $06, $08, $0c, $10, $18, $20, $30, $40, $60, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00


; ================================================================================================================
; Leftover_39_6F93_Gfx_01_4001_FNTOOE1_VariantPart4A13
; -- cross-references, generated from the code --
; Data: binary (350 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: 350 bytes between two pieces of a copy of Gfx_01_4001_FNTOOE1 at the same shift, where this copy
; differs from the block (01:4A13; 36 % of the bytes equal): an edited version; nothing in this build reads, runs or
; explains it (never read nor run in the L2 runs)
Leftover_39_6F93_Gfx_01_4001_FNTOOE1_VariantPart4A13::
    INCBIN "data/bank_39/Leftover_39_6F93_Gfx_01_4001_FNTOOE1_VariantPart4A13.bin" ; $6F93, 350 bytes

; ================================================================================================================
; Leftover_39_70F1_Gfx_01_4001_FNTOOE1_Part4B71
; -- cross-references, generated from the code --
; Data: binary (1168 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: an exact copy of 1168 bytes of Gfx_01_4001_FNTOOE1 (from 01:4B71, a part of the block) that nothing in
; this build reads, runs or explains (never read nor run in the L2 runs)
Leftover_39_70F1_Gfx_01_4001_FNTOOE1_Part4B71::
    INCBIN "data/bank_39/Leftover_39_70F1_Gfx_01_4001_FNTOOE1_Part4B71.bin" ; $70F1, 1168 bytes

; ================================================================================================================
; Leftover_39_7581_Unused_TCRF_EditorUI_Gfx
; -- cross-references, generated from the code --
; Data: binary (2686 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: an exact copy of Unused_TCRF_EditorUI_Gfx (02:7581, 2048 bytes) that nothing in this build reads, runs
; or explains (never read nor run in the L2 runs)
Leftover_39_7581_Unused_TCRF_EditorUI_Gfx::
    INCBIN "data/bank_39/Leftover_39_7581_Unused_TCRF_EditorUI_Gfx.bin" ; $7581, 2686 bytes

; ================================================================================================================
; BankNumber_39_7FFF
; -- cross-references, generated from the code --
; Data: 1 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: the bank number, compared by the ROM self-test 00:06F5 (BANK_TEST)
BankNumber_39_7FFF::
    db $39
