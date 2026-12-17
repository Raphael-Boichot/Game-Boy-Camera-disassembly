; Pocket Camera Prototype (Japan) ("DEBAGAME"), bank $0A. Written by tools/make_source.py from roms/prototype_debagame/pocketcamera_proto.sym and the tables of
; roms/prototype_debagame/disasm/ (mgbdis + tools/sym_fix.py). The comment of a label is its tag (C / I / ?) and note; `; $XXXX` is the ROM address.


SECTION "ROM Bank $00a", ROMX[$4000], BANK[$a]


; ================================================================================================================
; BankNumber_0A_4000
; -- cross-references, generated from the code --
; Data: 1 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: the bank number, compared by the ROM self-test 00:06F5 (BANK_TEST)
BankNumber_0A_4000::
    db $0a


; ================================================================================================================
; Leftover_0A_4001_PcRam
; -- cross-references, generated from the code --
; Data: binary (511 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover PC memory: 511 bytes (0A:4001-41FF), a leftover run that holds 19 x86 function prologues (55 8B EC: push
; bp / mov bp,sp; $EC is no Game Boy opcode; 19 in the whole leftover run); bytes that read as 16-bit x86 code (13
; near calls and 20 RET / RETF in a linear decode; no 512-byte block of ...
Leftover_0A_4001_PcRam::
    INCBIN "data/bank_0a/Leftover_0A_4001_PcRam.bin" ; $4001, 511 bytes

; ================================================================================================================
; Leftover_0A_4200_Grid381Binary
; -- cross-references, generated from the code --
; Data: binary (15871 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: 15871 bytes: structured array of unknown kind (owner: set aside as typed data of unknown kind): part of the first
; of the two arrays of 381 columns laid through the image before the bank heads (banks $08-$10, one value a byte,
; mostly $00 / $01 / $03 / $80 / $81; tools/proto_grids.py, README, the two ...
Leftover_0A_4200_Grid381Binary::
    INCBIN "data/bank_0a/Leftover_0A_4200_Grid381Binary.bin" ; $4200, 15871 bytes

; ================================================================================================================
; BankNumber_0A_7FFF
; -- cross-references, generated from the code --
; Data: 1 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: the bank number, compared by the ROM self-test 00:06F5 (BANK_TEST)
BankNumber_0A_7FFF::
    db $0a
