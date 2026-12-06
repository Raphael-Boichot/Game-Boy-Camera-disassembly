; Pocket Camera Prototype (Japan) ("DEBAGAME"), bank $17. Written by tools/make_source.py from roms/prototype_debagame/pocketcamera_proto.sym and the tables of
; roms/prototype_debagame/disasm/ (mgbdis + tools/sym_fix.py). The comment of a label is its tag (C / I / ?) and note; `; $XXXX` is the ROM address.


SECTION "ROM Bank $017", ROMX[$4000], BANK[$17]


; ================================================================================================================
; BankNumber_17_4000
; -- cross-references, generated from the code --
; Data: 1 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: the bank number, compared by the ROM self-test 00:06F5 (BANK_TEST)
BankNumber_17_4000::
    db $17


; ================================================================================================================
; Leftover_17_4001_AsmSource
; -- cross-references, generated from the code --
; Data: 78 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover text: 255 bytes of the developers' assembler source in clear (0 listing lines, 4 assembler lines) that
; nothing in this build reads (never read nor run in the L2 runs)
Leftover_17_4001_AsmSource::
    db "9C,$2E,$D0,$0F,$EA,$07,$64,$03", $0d, $0a, $09, "DEFB", $09, "$C0,$80,$80,$40,$40,$00,$60,$00,$C0,$20,$80,$70,$28,$F0,$14,$F8", $0d, $0a, $09, "DEFB", $09, "$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00", $0d, $0a, $09, "DEFB", $09, "$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00", $0d, $0a, $09, "DEFB", $09, "$00,"


; ================================================================================================================
; Leftover_17_4100_PcRam
; -- cross-references, generated from the code --
; Data: 4 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover PC memory: 4 bytes (17:4100-4103), a leftover run that holds the dword $C2171000, a 4 KB-aligned address
; of the Windows 9x system arena ($C0000000 up), at offset $100 of the bank, as in the other banks that hold one;
; nothing in this build reads, runs or explains it; only those proofs are ...
Leftover_17_4100_PcRam::
    db $00, $10, $17, $c2


; ================================================================================================================
; Leftover_17_4104_AsmSource
; -- cross-references, generated from the code --
; Data: 75 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover text: 252 bytes of the developers' assembler source in clear (0 listing lines, 3 assembler lines) that
; nothing in this build reads (never read nor run in the L2 runs)
Leftover_17_4104_AsmSource::
    db "$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00", $0d, $0a, $09, "DEFB", $09, "$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00", $0d, $0a, $09, "DEFB", $09, "$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00", $0d, $0a, $0d, $0a, $09, "DEFB", $09, "$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$"


; ================================================================================================================
; Leftover_17_4200_Grid381Digits
; -- cross-references, generated from the code --
; Data: binary (15871 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: 15871 bytes: structured array of unknown kind (owner, 2026-11-23: set aside as typed data of unknown kind): part
; of the second of the two arrays of 381 columns laid through the image before the bank heads (banks $11-$19, one code
; $30-$3F a byte, the value 0-15; tools/proto_grids.py, README, the two ...
Leftover_17_4200_Grid381Digits::
    INCBIN "data/bank_17/Leftover_17_4200_Grid381Digits.bin" ; $4200, 15871 bytes

; ================================================================================================================
; BankNumber_17_7FFF
; -- cross-references, generated from the code --
; Data: 1 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: the bank number, compared by the ROM self-test 00:06F5 (BANK_TEST)
BankNumber_17_7FFF::
    db $17
