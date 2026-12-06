; Pocket Camera Prototype (Japan) ("DEBAGAME"), bank $12. Written by tools/make_source.py from roms/prototype_debagame/pocketcamera_proto.sym and the tables of
; roms/prototype_debagame/disasm/ (mgbdis + tools/sym_fix.py). The comment of a label is its tag (C / I / ?) and note; `; $XXXX` is the ROM address.


SECTION "ROM Bank $012", ROMX[$4000], BANK[$12]


; ================================================================================================================
; BankNumber_12_4000
; -- cross-references, generated from the code --
; Data: 1 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: the bank number, compared by the ROM self-test 00:06F5 (BANK_TEST)
BankNumber_12_4000::
    db $12


; ================================================================================================================
; Leftover_12_4001_AsmSource
; -- cross-references, generated from the code --
; Data: 8 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover text: 255 bytes of the developers' assembler source in clear (3 listing lines, 4 assembler lines) that
; nothing in this build reads (never read nor run in the L2 runs)
Leftover_12_4001_AsmSource::
    db ": BufPointer", $09, $09, "ds", $09, "2", $09, ";", $91, $97, $90, "M", $83, "o", $83, "b", $83, "t", $83, "@", $83, "|", $83, "C", $83, $93, $83, "^", $0d, $0a, "siowork.dmg(51) : BufPointer_base", $09, $09, "ds", $09, "2", $09, ";", $91, $97, $90, "M", $83, "o", $83, "b", $83, "t", $83, "@", $83, "A", $83, "h", $83, $8c, $83, "X", $0d, $0a, "siowork.dmg(52) : BufPointer_base1", $09, "ds", $09, "2", $09, ";", $91, $97, $90, "M", $83, "o", $83, "b", $83, "t", $83, "@", $83, "A", $83, "h", $83, $8c, $83, "X", $91, $d2, $94, $f0, $82, "P", $0d, $0a, "siowork.dmg(53) : BufPointer_base2", $09, "ds", $09, "2", $09, ";", $91, $97, $90, "M", $83, "o", $83, "b", $83, "t", $83, "@", $83, "A", $83, "h", $83, $8c, $83, "X", $91, $d2, $94, $f0, $82, "Q", $0d, $0a, "siowork.dmg("


; ================================================================================================================
; Leftover_12_4100_PcRam
; -- cross-references, generated from the code --
; Data: 4 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover PC memory: 4 bytes (12:4100-4103), a leftover run that holds the dword $C2604000, a 4 KB-aligned address
; of the Windows 9x system arena ($C0000000 up), at offset $100 of the bank, as in the other banks that hold one;
; nothing in this build reads, runs or explains it; only those proofs are ...
Leftover_12_4100_PcRam::
    db $00, $40, $60, $c2


; ================================================================================================================
; Leftover_12_4104_AsmSource
; -- cross-references, generated from the code --
; Data: 8 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover text: 252 bytes of the developers' assembler source in clear (4 listing lines, 4 assembler lines) that
; nothing in this build reads (never read nor run in the L2 runs)
Leftover_12_4104_AsmSource::
    db ": PrnDataAddress", $09, $09, "ds", $09, "2", $09, ";------", $82, "m", $82, $8f, $82, $94, $82, "t", $82, $93, $82, $85, $82, $84, $0d, $0a, "siowork.dmg(55) : SioCheckSum_S", $09, $09, "ds", $09, "2", $09, ";", $91, $97, $90, "M", $83, "`", $83, "F", $83, "b", $83, "N", $83, "T", $83, $80, $0d, $0a, "siowork.dmg(56) : EndofTrans", $09, $09, "ds", $09, "1", $09, ";", $82, "P", $83, "p", $83, "P", $83, "b", $83, "g", $91, $97, $90, "M", $8f, "I", $97, $b9, $81, "A", $82, "Q", $81, $81, $8a, $ae, $91, "S", $0d, $0a, "siowork.dmg(57) : DummySendF", $09, $09, "ds", $09, "1", $09, ";", $83, "_", $83, "~", $81, "[", $83, "o", $83, "C", $83, "g", $91, $97, $90, "M", $8d, $cf, $82, $dd, $0d, $0a, "siowork.dmg(58) : Printer"


; ================================================================================================================
; Leftover_12_4200_Grid381Digits
; -- cross-references, generated from the code --
; Data: binary (1464 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover array: 1464 bytes; structured array of unknown kind (owner, 2026-11-23): the second 381-column array
; (banks $11-$19, tools/proto_grids.py) runs on here, the digit $30 with single bytes $00 / $40, mostly 380-381 bytes
; apart (one a row); the grid tool takes only runs of bytes $30-$3F, so ...
Leftover_12_4200_Grid381Digits::
    INCBIN "data/bank_12/Leftover_12_4200_Grid381Digits.bin" ; $4200, 1464 bytes

; ================================================================================================================
; Leftover_12_47B8_Grid381Digits
; -- cross-references, generated from the code --
; Data: binary (6011 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: 6011 bytes: structured array of unknown kind (owner, 2026-11-23: set aside as typed data of unknown kind): part
; of the second of the two arrays of 381 columns laid through the image before the bank heads (banks $11-$19, one code
; $30-$3F a byte, the value 0-15; tools/proto_grids.py, README, the two ...
Leftover_12_47B8_Grid381Digits::
    INCBIN "data/bank_12/Leftover_12_47B8_Grid381Digits.bin" ; $47B8, 6011 bytes

; ================================================================================================================
; Leftover_12_5F33_Grid381Digits
; -- cross-references, generated from the code --
; Data: 84 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover array: 84 bytes; structured array of unknown kind (owner, 2026-11-23): the second 381-column array
; (banks $11-$19, tools/proto_grids.py) runs on here, the digit $30 between a $00 and a $40; the grid tool takes only
; runs of bytes $30-$3F, so these bytes stayed out of its runs; neither run ...
Leftover_12_5F33_Grid381Digits::
    db $00, $30, $30, $30, $30, $30, $30, $30, $30, $30, $30, $30, $30, $30, $30, $30
    db $30, $30, $30, $30, $30, $30, $30, $30, $30, $30, $30, $30, $30, $30, $30, $30
    db $30, $30, $30, $30, $30, $30, $30, $30, $30, $30, $30, $30, $30, $30, $30, $30
    db $30, $30, $30, $30, $30, $30, $30, $30, $30, $30, $30, $30, $30, $30, $30, $30
    db $30, $30, $30, $30, $30, $30, $30, $30, $30, $30, $30, $30, $30, $30, $30, $30
    db $30, $30, $30, $40


; ================================================================================================================
; Leftover_12_5F87_Grid381Digits
; -- cross-references, generated from the code --
; Data: binary (8312 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: 8312 bytes: structured array of unknown kind (owner, 2026-11-23: set aside as typed data of unknown kind): part
; of the second of the two arrays of 381 columns laid through the image before the bank heads (banks $11-$19, one code
; $30-$3F a byte, the value 0-15; tools/proto_grids.py, README, the two ...
Leftover_12_5F87_Grid381Digits::
    INCBIN "data/bank_12/Leftover_12_5F87_Grid381Digits.bin" ; $5F87, 8312 bytes

; ================================================================================================================
; BankNumber_12_7FFF
; -- cross-references, generated from the code --
; Data: 1 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: the bank number, compared by the ROM self-test 00:06F5 (BANK_TEST)
BankNumber_12_7FFF::
    db $12
