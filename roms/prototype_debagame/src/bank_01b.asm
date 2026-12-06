; Pocket Camera Prototype (Japan) ("DEBAGAME"), bank $1B. Written by tools/make_source.py from roms/prototype_debagame/pocketcamera_proto.sym and the tables of
; roms/prototype_debagame/disasm/ (mgbdis + tools/sym_fix.py). The comment of a label is its tag (C / I / ?) and note; `; $XXXX` is the ROM address.


SECTION "ROM Bank $01b", ROMX[$4000], BANK[$1b]


; ================================================================================================================
; BankNumber_1B_4000
; -- cross-references, generated from the code --
; Data: 1 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: the bank number, compared by the ROM self-test 00:06F5 (BANK_TEST)
BankNumber_1B_4000::
    db $1b


; ================================================================================================================
; Leftover_1B_4001_AsmSource
; -- cross-references, generated from the code --
; Data: 78 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover text: 255 bytes of the developers' assembler source in clear (0 listing lines, 4 assembler lines) that
; nothing in this build reads (never read nor run in the L2 runs)
Leftover_1B_4001_AsmSource::
    db "FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF", $0d, $0a, $09, "DEFB", $09, "$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF", $0d, $0a, $09, "DEFB", $09, "$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF", $0d, $0a, $09, "DEFB", $09, "$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF", $0d, $0a, $09, "DEFB", $09, "$80,"


; ================================================================================================================
; Leftover_1B_4100_PcRam
; -- cross-references, generated from the code --
; Data: 4 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover PC memory: 4 bytes (1B:4100-4103), a leftover run that holds the dword $C21D0000, a 4 KB-aligned address
; of the Windows 9x system arena ($C0000000 up), at offset $100 of the bank, as in the other banks that hold one;
; nothing in this build reads, runs or explains it; only those proofs are ...
Leftover_1B_4100_PcRam::
    db $00, $00, $1d, $c2


; ================================================================================================================
; Leftover_1B_4104_AsmSource
; DEBAGAME prototype: Leftover text: 252 bytes of the developers' assembler source in clear (0 listing lines, 3
; assembler lines) that nothing in this build reads (never read nor run in the L2 runs). (I)
; -- cross-references, generated from the code --
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover text: 252 bytes of the developers' assembler source in clear (0 listing lines, 3 assembler lines) that
; nothing in this build reads (never read nor run in the L2 runs)
Leftover_1B_4104_AsmSource::
    db "$C0,$C0,$E0,$C0,$E0,$C0,$E0,$C0,$E0,$C0,$80,$E0,$E0,$C0", $0d, $0a, $09, "DEFB", $09, "$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00", $0d, $0a, $09, "DEFB", $09, "$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00", $0d, $0a, $0d, $0a, $09, "DEFB", $09, "$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$"

    ; padding
    ds $e00, $00


; ================================================================================================================
; Leftover_1B_5000_PcRam
; DEBAGAME prototype: Leftover PC memory: 5 bytes; the 32-bit value $008E2008 and $F0 at 1B:5000; bank $1B holds
; $008E2008 and bank $1C $008E6008 at the same offset $1000, $4000 apart as the two banks are: probably two
; addresses of the PC tool's 16 KB bank buffers (the owner's PC-memory principle). (I)
; -- cross-references, generated from the code --
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover PC memory: 5 bytes; the 32-bit value $008E2008 and $F0 at 1B:5000; bank $1B holds $008E2008 and bank $1C
; $008E6008 at the same offset $1000, $4000 apart as the two banks are: probably two addresses of the PC tool's 16 KB
; bank buffers (the owner's PC-memory principle)
Leftover_1B_5000_PcRam::
    db $08, $20, $8e, $00, $f0

    ; padding
    ds $f3, $00

    db $ff

    ; padding
    ds $f07, $00

    db $08, $30, $8e, $00, $f0

    ; padding
    ds $f3, $00

    db $ff

    ; padding
    ds $f07, $00

    db $08, $40, $8e, $00, $f0

    ; padding
    ds $f3, $00

    db $ff

    ; padding
    ds $f06, $00


; ================================================================================================================
; BankNumber_1B_7FFF
; -- cross-references, generated from the code --
; Data: 1 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: the bank number, compared by the ROM self-test 00:06F5 (BANK_TEST)
BankNumber_1B_7FFF::
    db $1b
