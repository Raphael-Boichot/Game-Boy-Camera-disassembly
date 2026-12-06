; Pocket Camera Prototype (Japan) ("DEBAGAME"), bank $31. Written by tools/make_source.py from roms/prototype_debagame/pocketcamera_proto.sym and the tables of
; roms/prototype_debagame/disasm/ (mgbdis + tools/sym_fix.py). The comment of a label is its tag (C / I / ?) and note; `; $XXXX` is the ROM address.


SECTION "ROM Bank $031", ROMX[$4000], BANK[$31]


; ================================================================================================================
; BankNumber_31_4000
; -- cross-references, generated from the code --
; Data: 1 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: the bank number, compared by the ROM self-test 00:06F5 (BANK_TEST)
BankNumber_31_4000::
    db $31


; ================================================================================================================
; Leftover_31_4001_AsmSource
; -- cross-references, generated from the code --
; Data: 14 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover text: 255 bytes of the developers' assembler source in clear (0 listing lines, 11 assembler lines) that
; nothing in this build reads (never read nor run in the L2 runs)
Leftover_31_4001_AsmSource::
    db "_CNTR3),A", $0d, $0a, $0d, $0a, $09, "LD", $09, "DE,$FFDF", $09, $09, "; 21H", $82, $e6, $82, $e8, $89, $ba, $82, $cd, $8e, "g", $82, $a6, $82, $c8, $82, $a2, $82, $cc, $82, $c5, $0d, $0a, $09, "ADD", $09, "HL,DE", $0d, $0a, $09, "JR", $09, "C,_SET_OK", $0d, $0a, $0d, $0a, $09, "LD", $09, "A,$00", $0d, $0a, $09, "LD", $09, "(B_CNTR2),A", $09, $09, "; ", $8b, $ad, $90, $a7, $93, "I", $82, $c9, "21H", $82, $c9, $82, $b7, $82, $e9, $0d, $0a, $09, "LD", $09, "A,$21", $0d, $0a, $09, "LD", $09, "(B_CNTR3),A", $0d, $0a, $0d, $0a, "_SET_OK", $0d, $0a, $09, "LD", $09, "A,$10", $0d, $0a, $09, "LD", $09, "($4000),A", $09, $09, "; RAM BANK", $82, $cc, $95, $cf, $8d, "X", $0d, $0a, $09, $0d, $0a, $09, "LD", $09, "A,(B_CNTR2)", $0d, $0a, $09, "LD", $09, "(CNTR2),A", $09, $09, ";", $8e, $c0, $8d, $db


; ================================================================================================================
; Leftover_31_4100_PcRam
; -- cross-references, generated from the code --
; Data: 4 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover PC memory: 4 bytes (31:4100-4103), a leftover run that holds the dword $C25DB000, a 4 KB-aligned address
; of the Windows 9x system arena ($C0000000 up), at offset $100 of the bank, as in the other banks that hold one;
; nothing in this build reads, runs or explains it; only those proofs are ...
Leftover_31_4100_PcRam::
    db $00, $b0, $5d, $c2


; ================================================================================================================
; Leftover_31_4104_AsmSource
; -- cross-references, generated from the code --
; Data: 39 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover text: 252 bytes of the developers' assembler source in clear (0 listing lines, 5 assembler lines) that
; nothing in this build reads (never read nor run in the L2 runs)
Leftover_31_4104_AsmSource::
    db $8d, "X", $82, $b7, $82, $e9, $0d, $0a, $09, "LD", $09, "A,(B_CNTR3)", $0d, $0a, $09, "LD", $09, "(CNTR3),A", $0d, $0a, $0d, $0a, $09, "RET", $0d, $0a, $0d, $0a, $0d, $0a, $0d, $0a, $0d, $0a, $0d, $0a, ";=================================================", $0d, $0a, "; ", $82, "P", $82, $cc, $90, $94, $82, $f0, $90, $94, $82, $a6, $82, $e9, $83, "T", $83, "u", $83, $8b, $81, "[", $83, "`", $83, $93, " ", $82, "P", $8d, "s", $95, $aa, $0d, $0a, ";=================================================", $0d, $0a, "LINE_CHECK", $0d, $0a, $09, "ld", $09, "a,$4", $0d, $0a, $09, "ld", $09, "(r0),a", $09, "; loop counter", $0d, $0a, "_lp", $0d


; ================================================================================================================
; Leftover_31_4200_Unused_TCRF_FacePhoto7_HOI_U_Gfx_Part4200
; -- cross-references, generated from the code --
; Data: binary (3073 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: an exact copy of 3073 bytes of Unused_TCRF_FacePhoto7_HOI_U_Gfx (from 05:4200, a part of the block)
; that nothing in this build reads, runs or explains (never read nor run in the L2 runs)
Leftover_31_4200_Unused_TCRF_FacePhoto7_HOI_U_Gfx_Part4200::
    INCBIN "data/bank_31/Leftover_31_4200_Unused_TCRF_FacePhoto7_HOI_U_Gfx_Part4200.bin" ; $4200, 3073 bytes

; ================================================================================================================
; Leftover_31_4E01_Unused_TCRF_FacePhoto8_HOI_D_Gfx
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 224 tiles (3584 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: an exact copy of Unused_TCRF_FacePhoto8_HOI_D_Gfx (05:4E01, 3584 bytes) that nothing in this build
; reads, runs or explains (never read nor run in the L2 runs)
Leftover_31_4E01_Unused_TCRF_FacePhoto8_HOI_D_Gfx::
    INCBIN "data/bank_31/Leftover_31_4E01_Unused_TCRF_FacePhoto8_HOI_D_Gfx.2bpp" ; $4E01, 3584 bytes

; ================================================================================================================
; Leftover_31_5C01_Unused_TCRF_FacePhoto9_HOI_L_Gfx
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 224 tiles (3584 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: an exact copy of Unused_TCRF_FacePhoto9_HOI_L_Gfx (05:5C01, 3584 bytes) that nothing in this build
; reads, runs or explains (never read nor run in the L2 runs)
Leftover_31_5C01_Unused_TCRF_FacePhoto9_HOI_L_Gfx::
    INCBIN "data/bank_31/Leftover_31_5C01_Unused_TCRF_FacePhoto9_HOI_L_Gfx.2bpp" ; $5C01, 3584 bytes

; ================================================================================================================
; Leftover_31_6A01_Unused_TCRF_FacePhoto10_HOI_R_Gfx
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 224 tiles (3584 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: an exact copy of Unused_TCRF_FacePhoto10_HOI_R_Gfx (05:6A01, 3584 bytes) that nothing in this build
; reads, runs or explains (never read nor run in the L2 runs)
Leftover_31_6A01_Unused_TCRF_FacePhoto10_HOI_R_Gfx::
    INCBIN "data/bank_31/Leftover_31_6A01_Unused_TCRF_FacePhoto10_HOI_R_Gfx.2bpp" ; $6A01, 3584 bytes

; ================================================================================================================
; Leftover_31_7801_PcRam
; -- cross-references, generated from the code --
; Data: binary (511 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover PC memory: 511 bytes (31:7801-79FF), a leftover run that holds bytes that read as 16-bit x86 code (18
; near calls and 6 RET / RETF in a linear decode; no 512-byte block of the retail ROMs reaches 8 and 4); nothing in
; this build reads, runs or explains it; only those proofs are proven, the ...
Leftover_31_7801_PcRam::
    INCBIN "data/bank_31/Leftover_31_7801_PcRam.bin" ; $7801, 511 bytes

; ================================================================================================================
; Leftover_31_7A00_Map_03_76C1_BG_EDIT_Part7A00
; -- cross-references, generated from the code --
; Data: 193 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: an exact copy of 193 bytes of Map_03_76C1_BG_EDIT (from 03:7A00), a part of the block; step 4b-4: a run
; of 353 bytes, 100 % equal at that shift; nothing in this build reads, runs or explains it (never read nor run in the
; L2 runs)
Leftover_31_7A00_Map_03_76C1_BG_EDIT_Part7A00::
    db $aa, $aa, $aa, $aa, $b6, $1d, $a0, $a0, $a0, $a0, $a0, $a0, $a0, $a0, $a0, $a0
    db $a0, $1f, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa
    db $aa, $aa, $aa, $aa, $aa, $1d, $a0, $a0, $a0, $a0, $a0, $a0, $a0, $a0, $a0, $a0
    db $a0, $1f, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa
    db $aa, $aa, $aa, $aa, $aa, $1d, $a0, $a0, $a0, $a0, $a0, $a0, $a0, $a0, $a0, $a0
    db $a0, $1f, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa
    db $aa, $aa, $aa, $aa, $aa, $1d, $a0, $a0, $a0, $a0, $a0, $a0, $a0, $a0, $a0, $a0
    db $a0, $1f, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa
    db $aa, $aa, $aa, $aa, $aa, $2d, $2e, $2e, $2e, $2e, $2e, $2e, $2e, $2e, $2e, $2e
    db $2e, $2f, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa
    db $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa
    db $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa
    db $aa


; ================================================================================================================
; Leftover_31_7AC1_Map_03_7AC1_BG_EDITW
; -- cross-references, generated from the code --
; Data: binary (1342 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: an exact copy of 160 bytes of Map_03_7AC1_BG_EDITW (from 03:7AC1); step 4b-4: a run of 353 bytes, 100 %
; equal at that shift; nothing in this build reads, runs or explains it (never read nor run in the L2 runs)
Leftover_31_7AC1_Map_03_7AC1_BG_EDITW::
    INCBIN "data/bank_31/Leftover_31_7AC1_Map_03_7AC1_BG_EDITW.bin" ; $7AC1, 1342 bytes

; ================================================================================================================
; BankNumber_31_7FFF
; -- cross-references, generated from the code --
; Data: 1 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: the bank number, compared by the ROM self-test 00:06F5 (BANK_TEST)
BankNumber_31_7FFF::
    db $31
