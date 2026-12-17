; Pocket Camera Prototype (Japan) ("DEBAGAME"), bank $0F. Written by tools/make_source.py from roms/prototype_debagame/pocketcamera_proto.sym and the tables of
; roms/prototype_debagame/disasm/ (mgbdis + tools/sym_fix.py). The comment of a label is its tag (C / I / ?) and note; `; $XXXX` is the ROM address.


SECTION "ROM Bank $00f", ROMX[$4000], BANK[$f]


; ================================================================================================================
; BankNumber_0F_4000
; -- cross-references, generated from the code --
; Data: 1 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: the bank number, compared by the ROM self-test 00:06F5 (BANK_TEST)
BankNumber_0F_4000::
    db $0f


; ================================================================================================================
; Leftover_0F_4001_StreamA0
; -- cross-references, generated from the code --
; Data: binary (511 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover (download stream): 511 bytes; the head of bank $0F (PC memory, written over the 381-column array) holds
; a piece of an A0 download stream: 491 bytes of the data of a record whose header lay before the bank (an unrolled
; copy loop, inc c / ld a,[hl+] / ld [bc],a, of an older build), its ...
Leftover_0F_4001_StreamA0::
    INCBIN "data/bank_0f/Leftover_0F_4001_StreamA0.bin" ; $4001, 511 bytes

; ================================================================================================================
; Leftover_0F_4200_Grid381Binary
; -- cross-references, generated from the code --
; Data: binary (15871 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: 15871 bytes: structured array of unknown kind (owner: set aside as typed data of unknown kind): part of the first
; of the two arrays of 381 columns laid through the image before the bank heads (banks $08-$10, one value a byte,
; mostly $00 / $01 / $03 / $80 / $81; tools/proto_grids.py, README, the two ...
Leftover_0F_4200_Grid381Binary::
    INCBIN "data/bank_0f/Leftover_0F_4200_Grid381Binary.bin" ; $4200, 15871 bytes

; ================================================================================================================
; BankNumber_0F_7FFF
; -- cross-references, generated from the code --
; Data: 1 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: the bank number, compared by the ROM self-test 00:06F5 (BANK_TEST)
BankNumber_0F_7FFF::
    db $0f
