; Pocket Camera Prototype (Japan) ("DEBAGAME"), bank $04. Written by tools/make_source.py from roms/prototype_debagame/pocketcamera_proto.sym and the tables of
; roms/prototype_debagame/disasm/ (mgbdis + tools/sym_fix.py). The comment of a label is its tag (C / I / ?) and note; `; $XXXX` is the ROM address.


SECTION "ROM Bank $004", ROMX[$4000], BANK[$4]


; ================================================================================================================
; BankNumber_04_4000
; -- cross-references, generated from the code --
; Data: 1 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: the bank number, compared by the ROM self-test 00:06F5 (BANK_TEST)
BankNumber_04_4000::
    db $04


; ================================================================================================================
; Leftover_04_4001_PcRam
; -- cross-references, generated from the code --
; Data: 255 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover PC memory: 255 bytes (04:4001-40FF), a leftover run that holds 1 x86 function prologues (55 8B EC: push
; bp / mov bp,sp; $EC is no Game Boy opcode; 1 in the whole leftover run); nothing in this build reads, runs or
; explains it; only those proofs are proven, the rest of the run is taken as ...
Leftover_04_4001_PcRam::
    db $83, $7e, $5c, $00, $75, $0e, $c7, $46, $5c, $01, $00, $00, $00, $89, $7e, $58
    db $8b, $fe, $eb, $b5, $8b, $5b, $10, $eb, $d8, $eb, $ae, $85, $ff, $74, $27, $8b
    db $c7, $8b, $78, $58, $8b, $40, $18, $85, $c0, $74, $f0, $8b, $10, $83, $7a, $5c
    db $00, $75, $0c, $c7, $42, $5c, $01, $00, $00, $00, $89, $7a, $58, $8b, $fa, $8b
    db $40, $04, $eb, $e3, $eb, $d5, $59, $5a, $5d, $5f, $5e, $5b, $c3, $90, $90, $55
    db $8b, $ec, $83, $c4, $f0, $53, $56, $57, $8b, $1d, $0c, $ca, $65, $00, $8b, $55
    db $08, $8b, $5b, $04, $8b, $42, $04, $8b, $73, $34, $8b, $48, $60, $3b, $f1, $75
    db $06, $83, $78, $68, $00, $74, $07, $33, $c0, $e9, $d3, $00, $00, $00, $c1, $e1
    db $02, $8b, $40, $64, $8b, $15, $0c, $ca, $65, $00, $03, $c8, $89, $4d, $f0, $8b
    db $4a, $04, $8b, $73, $40, $3b, $45, $f0, $0f, $84, $ae, $00, $00, $00, $8b, $16
    db $80, $3a, $01, $75, $07, $33, $c0, $e9, $a5, $00, $00, $00, $8b, $52, $34, $8b
    db $ca, $66, $81, $e1, $00, $03, $66, $89, $4d, $fc, $8b, $ca, $81, $e1, $ff, $00
    db $00, $00, $89, $4d, $f4, $8b, $38, $66, $8b, $0f, $81, $e1, $ff, $03, $00, $00
    db $8b, $d9, $66, $81, $e3, $00, $03, $66, $89, $5d, $fe, $8b, $d9, $81, $e3, $ff
    db $00, $00, $00, $89, $5d, $f8, $8a, $5f, $01, $c1, $eb, $02, $83, $e3, $03, $83
    db $eb, $02, $72, $02, $eb, $43, $0f, $bf, $5d, $fe, $83, $eb, $01, $72, $1a


; ================================================================================================================
; BitCount_Table
; -- cross-references, generated from the code --
; Data: binary (256 bytes, INCBIN)
; Address taken by: BIT_COUNT
; ================================================================================================================
; C: 256-byte popcount table (entry n = number of 1 bits of n), read by BIT_COUNT (00:3433, 00:343E) in the L2 runs
BitCount_Table::
    ASSERT LOW(BitCount_Table) == 0 ; read as a page: HIGH(BitCount_Table) with the index in the low byte
    INCBIN "data/bank_04/BitCount_Table.bin" ; $4100, 256 bytes

; ================================================================================================================
; BitReverse_Table
; -- cross-references, generated from the code --
; Data: binary (256 bytes, INCBIN)
; Address taken by: ImageCopy_Mode01, ImageCopy_Mode02
; ================================================================================================================
; C: 256-byte bit-reversal table ($01 -> $80, $02 -> $40 ...), read by ImageCopy_Mode01 in the L2 runs (a mirrored
; picture: I)
BitReverse_Table::
    ASSERT LOW(BitReverse_Table) == 0 ; read as a page: HIGH(BitReverse_Table) with the index in the low byte
    INCBIN "data/bank_04/BitReverse_Table.bin" ; $4200, 256 bytes

; ================================================================================================================
; BitDoubleHigh_Table
; -- cross-references, generated from the code --
; Data: binary (256 bytes, INCBIN)
; Address taken by: Jump_000_236c, Jump_000_24ae
; ================================================================================================================
; C: 256-byte table: entry n is the high nibble of n with each bit doubled (n = $10 -> $03, $20 -> $0C ...; 4 pixels
; -> 8), checked on all 256 bytes; read by ImageCopy_Mode06 with BitDouble_Table (the low nibble) in the L2 runs: the
; 2x horizontal zoom (was Zoom_TableA)
BitDoubleHigh_Table::
    ASSERT LOW(BitDoubleHigh_Table) == 0 ; read as a page: HIGH(BitDoubleHigh_Table) with the index in the low byte
    INCBIN "data/bank_04/BitDoubleHigh_Table.bin" ; $4300, 256 bytes

; ================================================================================================================
; BitDouble_Table
; -- cross-references, generated from the code --
; Data: binary (256 bytes, INCBIN)
; Address taken by: Jump_000_236c, Jump_000_24ae
; ================================================================================================================
; C: 256-byte table: entry n is the low nibble of n with each bit doubled ($01 -> $03, $02 -> $0C ...; 4 pixels -> 8),
; checked on all 256 bytes; read by ImageCopy_Mode06 with BitDoubleHigh_Table (the high nibble) in the L2 runs: the 2x
; zoom
BitDouble_Table::
    ASSERT LOW(BitDouble_Table) == 0 ; read as a page: HIGH(BitDouble_Table) with the index in the low byte
    INCBIN "data/bank_04/BitDouble_Table.bin" ; $4400, 256 bytes

; ================================================================================================================
; HalfBits_Table
; DEBAGAME prototype: 256-byte table: entry n packs bits 1, 3, 5 and 7 of n into bits 0-3 (00 00 01 01 00 00 01 01
; 02 02 03 03 ...), checked on all 256 bytes; read by ImageCopy_Mode08 in the L2 runs: every other pixel kept, a
; 1/2 reduction.
; -- cross-references, generated from the code --
; Address taken by: ImageCopy_Common2AC0, ImageCopy_Common2C4B, ImageCopy_Mode08
; ================================================================================================================
; C: 256-byte table: entry n packs bits 1, 3, 5 and 7 of n into bits 0-3 (00 00 01 01 00 00 01 01 02 02 03 03 ...),
; checked on all 256 bytes; read by ImageCopy_Mode08 in the L2 runs: every other pixel kept, a 1/2 reduction
HalfBits_Table::
    ASSERT LOW(HalfBits_Table) == 0 ; read as a page: HIGH(HalfBits_Table) with the index in the low byte
    db $00, $00, $01, $01, $00, $00, $01, $01, $02, $02, $03, $03, $02, $02, $03, $03
    db $00, $00, $01, $01, $00, $00, $01, $01, $02, $02, $03, $03, $02, $02, $03, $03
    db $04, $04, $05, $05, $04, $04, $05, $05, $06, $06, $07, $07, $06, $06, $07, $07
    db $04, $04, $05, $05, $04, $04, $05, $05, $06, $06, $07, $07, $06, $06, $07, $07
    db $00, $00, $01, $01, $00, $00, $01, $01, $02, $02, $03, $03, $02, $02, $03, $03
    db $00, $00, $01, $01, $00, $00, $01, $01, $02, $02, $03, $03, $02, $02, $03, $03
    db $04, $04, $05, $05, $04, $04, $05, $05, $06, $06, $07, $07, $06, $06, $07, $07
    db $04, $04, $05, $05, $04, $04, $05, $05, $06, $06, $07, $07, $06, $06, $07, $07
    db $08, $08, $09, $09, $08, $08, $09, $09, $0a, $0a, $0b, $0b, $0a, $0a, $0b, $0b
    db $08, $08, $09, $09, $08, $08, $09, $09, $0a, $0a, $0b, $0b, $0a, $0a, $0b, $0b
    db $0c, $0c, $0d, $0d, $0c, $0c, $0d, $0d, $0e, $0e, $0f, $0f, $0e, $0e, $0f, $0f
    db $0c, $0c, $0d, $0d, $0c, $0c, $0d, $0d, $0e, $0e, $0f, $0f, $0e, $0e, $0f, $0f
    db $08, $08, $09, $09, $08, $08, $09, $09, $0a, $0a, $0b, $0b, $0a, $0a, $0b, $0b
    db $08, $08, $09, $09, $08, $08, $09, $09, $0a, $0a, $0b, $0b, $0a, $0a, $0b, $0b
    db $0c, $0c, $0d, $0d, $0c, $0c, $0d, $0d, $0e, $0e, $0f, $0f, $0e, $0e, $0f, $0f
    db $0c, $0c, $0d, $0d, $0c, $0c, $0d, $0d, $0e, $0e, $0f, $0f, $0e, $0e, $0f, $0f

    ; padding
    ds $5f0, $00


; ================================================================================================================
; Leftover_04_4BF0_PcRam
; DEBAGAME prototype: Leftover PC memory: 13327 bytes (04:4BF0-7FFE), a leftover run that holds 2 strings of the
; development PC's RAM (msime95.ini / C:\WINDOWS\SYSTEM\KERNEL32.DLL ...); nothing in this build reads, runs or
; explains it; only those proofs are proven, the rest of the run is taken as the same memory (owner: any sign of
; PC memory makes the run PC memory). (I)
; -- cross-references, generated from the code --
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover PC memory: 13327 bytes (04:4BF0-7FFE), a leftover run that holds 2 strings of the development PC's RAM
; (msime95.ini / C:\WINDOWS\SYSTEM\KERNEL32.DLL ...); nothing in this build reads, runs or explains it; only those
; proofs are proven, the rest of the run is taken as the same memory (owner: ...
Leftover_04_4BF0_PcRam::
    db $6d, $73, $69, $6d, $65, $39, $35, $2e, $69, $6e, $69

    ; padding
    ds $bf, $00

    db $6b, $6f, $68, $6f, $00, $39, $35, $2e, $69, $6e, $69

    ; padding
    ds $bf, $00

    db $4d, $53, $49, $4d, $45, $00, $35, $2e, $69, $6e, $69

    ; padding
    ds $bf, $00

    db $4d, $53, $49, $4d, $45, $00, $35, $2e, $69, $6e, $69

    ; padding
    ds $bf, $00

    db $43, $3a, $5c, $57, $49, $4e, $44, $4f, $57, $53, $5c, $53, $59, $53, $54, $45
    db $4d, $5c, $4b, $45, $52, $4e, $45, $4c, $33, $32, $2e, $44, $4c, $4c

    ; padding
    ds $ea, $00

    db $04, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $ac, $c5, $57, $81
    db $00, $00, $00, $00, $00, $00, $00, $00, $04, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $78, $c5, $57, $81, $00, $00, $00, $00, $00, $00, $00, $00
    db $04, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $44, $c5, $57, $81

    ; padding
    ds $10, $00

    db $37, $45

    ; padding
    ds $fe, $00

    db $30, $2c, $30, $2c, $30, $31, $30, $30, $30, $30, $30, $64, $2c, $30, $2c, $30
    db $2c, $30, $31, $30, $30, $30, $30, $30, $64, $2c, $30, $2c, $30, $31, $30, $30
    db $30, $30, $30, $64, $2c, $30, $31, $30, $30, $30, $30, $30, $64, $2c, $30, $2c
    db $30, $31, $30, $30, $30, $30, $30, $44, $2c, $30, $2c, $30, $2c, $30, $2c, $30
    db $2c, $30, $2c, $30, $2c, $30, $2c, $30, $2c, $30, $00, $30, $30, $30, $30, $44
    db $2c, $30, $31, $30, $30, $30, $30, $30, $31, $2c, $30, $31, $30, $30, $30, $30
    db $30, $45, $2c, $30, $30, $30, $30, $46, $46, $46, $46, $2c, $30, $30, $30, $30
    db $30, $30, $30, $30, $2c, $30, $30, $30, $30, $46, $46, $46, $46, $2c, $30, $30
    db $30, $30, $30, $30, $30, $30, $2c, $30, $30, $30, $30, $30, $30, $30, $30, $2c
    db $30, $30, $30, $30, $30, $30, $30, $30, $2c, $30, $30, $30, $30, $30, $30, $30
    db $30, $2c, $30, $30, $30, $30, $30, $30, $30, $30, $2c, $30, $30, $30, $30, $30
    db $30, $30, $30

    ; padding
    ds $4d, $00

    db $46, $31, $92, $50, $8c, $ea, $2f, $97, $70, $97, $e1, $93, $6f, $98, $5e, $20
    db $46, $32, $92, $50, $8c, $ea, $2f, $97, $70, $97, $e1, $8d, $ed, $8f, $9c, $20
    db $46, $33, $8e, $ab, $8f, $91, $90, $dd, $92, $e8, $20, $46, $34, $ba, $b0, $c4
    db $de, $93, $fc, $97, $cd, $20, $46, $35, $8a, $c2, $8b, $ab, $90, $dd, $92, $e8
    db $20, $46, $36, $92, $50, $8a, $bf, $8e, $9a, $8c, $9f, $8d, $f5, $20

    ; padding
    ds $b2, $00

    db $37, $45, $2c, $56, $4b, $5f, $46, $31, $35, $2c, $76, $66, $a5, $35, $09, $2c
    db $46, $31, $35, $09, $2c, $46, $31, $35, $09, $09, $2c, $50, $46, $31, $35, $09
    db $09, $2c, $46, $31, $35, $00, $09, $09, $2c, $43, $74, $72, $6c, $00, $2c, $50
    db $67, $44, $6e, $00, $cf, $8a, $b7

    ; padding
    ds $c9, $00

    db $38, $30, $00, $00, $00, $6f, $77, $6e

    ; padding
    ds $f8, $00

    db $4d, $53, $2d, $49, $4d, $45

    ; padding
    ds $7a, $00

    db $4d, $53, $49, $4d, $45, $47, $55, $49, $44

    ; padding
    ds $77, $00

    db $44, $45, $46, $52, $4f, $4d, $41

    ; padding
    ds $79, $00

    db $4c, $32, $46, $31, $35, $3d, $38, $30, $00, $31, $43, $20, $31, $43, $20, $30
    db $30, $20, $30, $30, $00, $30, $30, $20, $30, $30, $00, $46, $00, $20, $30, $30
    db $00, $00, $30

    ; padding
    ds $dd, $00

    db $4d, $53, $49, $4d, $45, $43, $4f, $4c, $4f, $52

    ; padding
    ds $76, $00

    db $4d, $53, $49, $4d, $45, $4b, $45, $59

    ; padding
    ds $79, $00

    db $03, $03, $01, $03, $03, $03, $03, $03, $03, $03, $03, $03, $03, $03, $03, $03
    db $03, $03, $03, $03, $03, $03, $03, $03, $03, $03, $03, $03, $03, $03, $03, $03
    db $03, $03, $03, $03, $03, $03, $03, $03, $00, $00, $00, $00, $00, $00, $00, $0a
    db $00, $04, $00, $06, $00, $04, $00, $08, $00, $04, $00, $08, $00, $04, $00, $08
    db $00, $04, $00, $08, $00, $04, $00, $06, $00, $04, $00, $04, $00, $04, $00, $04
    db $00, $04, $00, $09, $00, $04, $00, $09, $00, $04, $00, $05, $00, $04, $00, $09
    db $00, $04, $00, $05, $00, $04, $00, $09, $00, $04, $00, $07, $00, $04, $00, $07
    db $00, $04, $00, $09, $00, $04, $00, $09, $00, $04, $00, $09, $00, $04, $00, $0a
    db $00, $04, $00, $08, $00, $04, $00, $04, $00, $04, $00, $08, $00, $04, $00, $04
    db $00, $04, $00, $08, $00, $04, $00, $08, $00, $04, $00, $08, $00, $04, $00, $04
    db $00, $04, $00, $08, $00, $04, $00, $04, $00, $04, $00, $08, $00, $04, $00, $00
    db $00, $04, $00, $04, $00, $04, $00, $04, $00, $04, $00, $00, $00, $04, $00, $07
    db $00, $04, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $01, $02, $02, $80, $80, $80, $02, $02, $02, $02, $02, $02, $02, $80, $80, $80
    db $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80
    db $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80
    db $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80
    db $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80
    db $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80
    db $80, $80, $80, $80, $80, $80, $80

    ; padding
    ds $a8, $00

    db $02

    ; padding
    ds $79f, $00

    db $01, $00, $00, $00, $df, $3f, $40, $00, $29, $4d, $40, $00, $4f, $39, $40, $00
    db $c8, $26, $40, $00, $78, $1b, $40, $00, $1f, $2b, $40, $00, $74, $3d, $40, $00
    db $25, $48, $40, $00, $e7, $1f, $40, $00, $c3, $1f, $40, $00, $12, $20, $40, $00
    db $e9, $3f, $40, $00, $7f, $39, $40, $00, $5c, $f0, $4f, $00, $20, $00, $00, $00
    db $70, $22, $40, $00, $3d, $20, $40, $00, $9c, $3f, $40, $00, $00, $00, $c4, $7f

    ; padding
    ds $1002, $00

    db $60, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $50, $00, $00, $00, $01, $00, $00, $00, $10

    ; padding
    ds $301, $00

    db $f8, $c1, $fb, $bf, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $d2, $d1, $c6, $7f, $00, $00, $00, $00, $00, $00, $00, $00, $bb, $c9, $c6, $7f

    ; padding
    ds $a03, $00


; ================================================================================================================
; BankNumber_04_7FFF
; -- cross-references, generated from the code --
; Data: 1 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: the bank number, compared by the ROM self-test 00:06F5 (BANK_TEST)
BankNumber_04_7FFF::
    db $04
