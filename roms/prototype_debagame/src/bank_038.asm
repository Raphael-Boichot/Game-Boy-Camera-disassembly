; Pocket Camera Prototype (Japan) ("DEBAGAME"), bank $38. Written by tools/make_source.py from roms/prototype_debagame/pocketcamera_proto.sym and the tables of
; roms/prototype_debagame/disasm/ (mgbdis + tools/sym_fix.py). The comment of a label is its tag (C / I / ?) and note; `; $XXXX` is the ROM address.


SECTION "ROM Bank $038", ROMX[$4000], BANK[$38]


; ================================================================================================================
; BankNumber_38_4000
; -- cross-references, generated from the code --
; Data: 1 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: the bank number, compared by the ROM self-test 00:06F5 (BANK_TEST)
BankNumber_38_4000::
    db $38


; ================================================================================================================
; Leftover_38_4001_Unused_TCRF_FacePhoto10_HOI_R_Gfx_Part6F11
; -- cross-references, generated from the code --
; Data: binary (256 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: an exact copy of 256 bytes of Unused_TCRF_FacePhoto10_HOI_R_Gfx (from 05:6F11, a part of the block)
; that nothing in this build reads, runs or explains (never read nor run in the L2 runs)
Leftover_38_4001_Unused_TCRF_FacePhoto10_HOI_R_Gfx_Part6F11::
    INCBIN "data/bank_38/Leftover_38_4001_Unused_TCRF_FacePhoto10_HOI_R_Gfx_Part6F11.bin" ; $4001, 256 bytes

; ================================================================================================================
; Leftover_38_4101_PcRam
; -- cross-references, generated from the code --
; Data: 3 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover PC memory: 3 bytes; 3 of the 4 bytes of the 32-bit value $C2608000 at 38:4100; every bank from $07 to
; $3F holds such a value at offset $100, each a different multiple of $1000 between $C1BE0000 and $C2650000 (an
; address of the PC's system memory, not Game Boy data: the owner's PC-memory ...
Leftover_38_4101_PcRam::
    db $80, $60, $c2


; ================================================================================================================
; Leftover_38_4104_Unused_TCRF_FacePhoto10_HOI_R_Gfx_Part7014
; -- cross-references, generated from the code --
; Data: binary (301 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: an exact copy of 301 bytes of Unused_TCRF_FacePhoto10_HOI_R_Gfx (from 05:7014, a part of the block)
; that nothing in this build reads, runs or explains (never read nor run in the L2 runs)
Leftover_38_4104_Unused_TCRF_FacePhoto10_HOI_R_Gfx_Part7014::
    INCBIN "data/bank_38/Leftover_38_4104_Unused_TCRF_FacePhoto10_HOI_R_Gfx_Part7014.bin" ; $4104, 301 bytes

; ================================================================================================================
; Leftover_38_4231_Gfx_01_4001_FNTOOE1_Part4231
; -- cross-references, generated from the code --
; Data: binary (3536 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: an exact copy of 3536 bytes of Gfx_01_4001_FNTOOE1 (from 01:4231, a part of the block) that nothing in
; this build reads, runs or explains (never read nor run in the L2 runs)
Leftover_38_4231_Gfx_01_4001_FNTOOE1_Part4231::
    INCBIN "data/bank_38/Leftover_38_4231_Gfx_01_4001_FNTOOE1_Part4231.bin" ; $4231, 3536 bytes

; ================================================================================================================
; Unused_TCRF_TitleLogoNEO_Gfx
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 96 tiles (1536 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: TCRF Proto:Game Boy Camera (Debagame Tester) unused graphic: the title logo DEBAGAME TESTER NEO, the 96 tiles
; that a title screen loads as tiles $00-$5F (a 16 x 6 block, 1,536 B; the logo is its left 11 x 6); drawn by
; Unused_TCRF_TitleLogoNEO_Map (38:5801); pixel match against the TCRF image, 0 ...
Unused_TCRF_TitleLogoNEO_Gfx::
    INCBIN "data/bank_38/Unused_TCRF_TitleLogoNEO_Gfx.2bpp" ; $5001, 1536 bytes

; ================================================================================================================
; Leftover_38_5601_Gfx_01_4001_FNTOOE1_Part5601
; -- cross-references, generated from the code --
; Data: binary (512 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: an exact copy of 512 bytes of Gfx_01_4001_FNTOOE1 (from 01:5601, a part of the block) that nothing in
; this build reads, runs or explains (never read nor run in the L2 runs)
Leftover_38_5601_Gfx_01_4001_FNTOOE1_Part5601::
    INCBIN "data/bank_38/Leftover_38_5601_Gfx_01_4001_FNTOOE1_Part5601.bin" ; $5601, 512 bytes

; ================================================================================================================
; Unused_TCRF_TitleLogoNEO_Map
; -- cross-references, generated from the code --
; Data: tile map, 18 rows of 32 (576 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: TCRF Proto:Game Boy Camera (Debagame Tester): the tile map of the NEO title, an old title screen "Ver1.00" (32 x
; 18, 576 B; the layout of the live Map_01_5801_TITLE1): with Unused_TCRF_TitleLogoNEO_Gfx as tiles $00-$5F it draws
; the TCRF logo at row 1, column 4 (rendered); as stored, tiles $00-$2C ...
Unused_TCRF_TitleLogoNEO_Map::
    INCBIN "data/bank_38/Unused_TCRF_TitleLogoNEO_Map.tilemap" ; $5801, 576 bytes

; ================================================================================================================
; Leftover_38_5A41_Map_01_5A41_MENU1_Part5A41
; -- cross-references, generated from the code --
; Data: binary (485 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: an exact copy of 485 bytes of Map_01_5A41_MENU1 (from 01:5A41, a part of the block) that nothing in
; this build reads, runs or explains (never read nor run in the L2 runs)
Leftover_38_5A41_Map_01_5A41_MENU1_Part5A41::
    INCBIN "data/bank_38/Leftover_38_5A41_Map_01_5A41_MENU1_Part5A41.bin" ; $5A41, 485 bytes

; ================================================================================================================
; Leftover_38_5C26_Map_01_5A41_MENU1_VariantPart5C26
; -- cross-references, generated from the code --
; Data: 9 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: 9 bytes between two pieces of a copy of Map_01_5A41_MENU1 at the same shift, where this copy differs
; from the block (01:5C26; 78 % of the bytes equal): an edited version; nothing in this build reads, runs or explains
; it (never read nor run in the L2 runs)
Leftover_38_5C26_Map_01_5A41_MENU1_VariantPart5C26::
    db $c8, $cf, $c9, $a0, $a0, $a0, $a0, $a0, $a0


; ================================================================================================================
; Leftover_38_5C2F_Map_01_5A41_MENU1_Part5AEF
; -- cross-references, generated from the code --
; Data: 51 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: an exact copy of 51 bytes of Map_01_5A41_MENU1 (from 01:5AEF, a part of the block) that nothing in this
; build reads, runs or explains (never read nor run in the L2 runs)
Leftover_38_5C2F_Map_01_5A41_MENU1_Part5AEF::
    db $a0, $a0, $a0, $a0, $a6, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $a5, $a0, $a0, $a0, $a0, $a0, $a0, $a0, $a0, $a0, $a0, $a0, $a0
    db $a0, $a0, $a0, $a0, $a6, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa


; ================================================================================================================
; Leftover_38_5C62_Map_01_5A41_MENU1_Part5C62
; -- cross-references, generated from the code --
; Data: 31 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover copy: 31 bytes; an exact copy of these bytes of Map_01_5A41_MENU1 (from 01:5C62, the same address in
; bank $01), below the 32-byte length of the copy step; nothing in this build reads it
Leftover_38_5C62_Map_01_5A41_MENU1_Part5C62::
    db $a7, $a8, $a8, $a8, $a8, $a8, $a8, $a8, $a8, $a8, $a8, $a8, $a8, $a8, $a8, $a8
    db $a8, $a9, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa, $aa


; ================================================================================================================
; Leftover_38_5C81_Unused_TCRF_FacePhoto5_SIMO_Gfx
; -- cross-references, generated from the code --
; Data: binary (9086 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: an exact copy of Unused_TCRF_FacePhoto5_SIMO_Gfx (01:5C81, 3584 bytes) that nothing in this build
; reads, runs or explains (never read nor run in the L2 runs)
Leftover_38_5C81_Unused_TCRF_FacePhoto5_SIMO_Gfx::
    INCBIN "data/bank_38/Leftover_38_5C81_Unused_TCRF_FacePhoto5_SIMO_Gfx.bin" ; $5C81, 9086 bytes

; ================================================================================================================
; BankNumber_38_7FFF
; -- cross-references, generated from the code --
; Data: 1 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: the bank number, compared by the ROM self-test 00:06F5 (BANK_TEST)
BankNumber_38_7FFF::
    db $38
