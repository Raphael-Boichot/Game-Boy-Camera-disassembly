; Game Boy Camera (USA, Europe), bank $20. Written by tools/make_source.py from roms/us_eu/gbcam_us.sym and the tables of
; roms/us_eu/disasm/ (mgbdis + tools/sym_fix.py). The comment of a label is its tag (C / I / ?) and note; `; $XXXX` is the ROM address.


SECTION "ROM Bank $020", ROMX[$4000], BANK[$20]


; ================================================================================================================
; Gfx_20_4000_CreditsSheriffBonus
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 128 tiles (2048 bytes, INCBIN)
; Copied by: Mode08_State15_CreditsSheriffBonus (to $9000, $0800 bytes)
; Shown on: mode $08 state $15 (USER - credits sheriff bonus)
; ================================================================================================================
; C: tiles of the second Sheriff scene (hearts, the couple, "BONUS !!"), copied by Mode08_State15_CreditsSheriffBonus;
; at this address the Japanese ROM has the One Love tiles (absent from this ROM)
Gfx_20_4000_CreditsSheriffBonus::
    INCBIN "data/bank_20/Gfx_20_4000_CreditsSheriffBonus.2bpp" ; $4000, 2048 bytes

; ================================================================================================================
; Gfx_20_4800_CreditsSheriffBonus
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 96 tiles (1536 bytes, INCBIN)
; Copied by: Mode08_State15_CreditsSheriffBonus (to $8a00, $0600 bytes)
; Shown on: mode $08 state $15 (USER - credits sheriff bonus)
; ================================================================================================================
; C: second block of the same tiles, copied by Mode08_State15_CreditsSheriffBonus to $8A00 ($600 bytes); Japanese: One
; Love tiles
Gfx_20_4800_CreditsSheriffBonus::
    INCBIN "data/bank_20/Gfx_20_4800_CreditsSheriffBonus.2bpp" ; $4800, 1536 bytes

; ================================================================================================================
; Gfx_20_4E00_Mode08_State0C_RecordInit
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 128 tiles (2048 bytes, INCBIN)
; Copied by: Mode08_State0C_RecordInit (to $9000, $0800 bytes), Mode08_State0F_HiScoreInit (to $9000, $0800 bytes)
; Shown on: mode $08 state $0C (USER - record init), mode $08 state $0F (USER - hi score init)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode08_State0C_RecordInit, Mode08_State0F_HiScoreInit
; (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: read in BGB in 3 replay(s) of the organic corpus, modes
; 08 (roms/jp_rev_a/experiments/l3_names/); C: the bytes changed but Mode08_State0C_RecordInit reads them in ...
Gfx_20_4E00_Mode08_State0C_RecordInit::
    INCBIN "data/bank_20/Gfx_20_4E00_Mode08_State0C_RecordInit.2bpp" ; $4E00, 2048 bytes

; ================================================================================================================
; Gfx_20_5600_Mode08_State0C_RecordInit
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 80 tiles (1280 bytes, INCBIN)
; Copied by: Mode08_State0C_RecordInit (to $8800, $0500 bytes), Mode08_State0F_HiScoreInit (to $8800, $0500 bytes)
; Shown on: mode $08 state $0C (USER - record init), mode $08 state $0F (USER - hi score init)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode08_State0C_RecordInit, Mode08_State0F_HiScoreInit
; (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: read in BGB in 3 replay(s) of the organic corpus, modes
; 08 (roms/jp_rev_a/experiments/l3_names/); C: the bytes changed but Mode08_State0C_RecordInit reads them in ...
Gfx_20_5600_Mode08_State0C_RecordInit::
    INCBIN "data/bank_20/Gfx_20_5600_Mode08_State0C_RecordInit.2bpp" ; $5600, 1280 bytes

; ================================================================================================================
; Gfx_20_5B00_Mode08_State06_EditorInit
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 88 tiles (1408 bytes, INCBIN)
; Copied by: Mode08_State06_EditorInit (to $9000, $0580 bytes)
; Shown on: mode $08 state $06 (USER - editor init)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode08_State06_EditorInit (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: read
; in BGB in 4 replay(s) of the organic corpus, modes 08 (roms/jp_rev_a/experiments/l3_names/); C: the bytes changed
; but Mode08_State06_EditorInit reads them in this build (coverage call ...
Gfx_20_5B00_Mode08_State06_EditorInit::
    INCBIN "data/bank_20/Gfx_20_5B00_Mode08_State06_EditorInit.2bpp" ; $5B00, 1408 bytes

; ================================================================================================================
; Gfx_20_6080_Mode08_State06_EditorInit
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 68 tiles (1088 bytes, INCBIN)
; Copied by: Mode08_State06_EditorInit (to $8000, $0440 bytes)
; Shown on: mode $08 state $06 (USER - editor init)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode08_State06_EditorInit (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: read
; in BGB in 4 replay(s) of the organic corpus, modes 08 (roms/jp_rev_a/experiments/l3_names/); C: the bytes changed
; but Mode08_State06_EditorInit reads them in this build (coverage call ...
Gfx_20_6080_Mode08_State06_EditorInit::
    INCBIN "data/bank_20/Gfx_20_6080_Mode08_State06_EditorInit.2bpp" ; $6080, 1088 bytes

; ================================================================================================================
; Gfx_20_64C0_OwnerCard_LoadGenderTiles
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 6 tiles (96 bytes, INCBIN)
; Copied by: Kb_Page0_Press_ToPage1 (to $8800, $0300 bytes)
; Shown on: mode $08 state $06 (USER - editor init), mode $08 state $07 (USER - edit name), mode $08 state $08
;     (USER - edit sex)
; Address taken by: OwnerCard_LoadGenderTiles
; ================================================================================================================
; C: far pointer loaded by Kb_Page0_Press, OwnerCard_LoadGenderTiles (ld a,BANK; ld hl,ADDR; call banked copy/far
; call); length 32 from the nearby ld bc. L3 pass 2026-10-26: read in BGB in 4 replay(s) of the organic corpus, modes
; 08 (roms/jp_rev_a/experiments/l3_names/)
Gfx_20_64C0_OwnerCard_LoadGenderTiles::
    INCBIN "data/bank_20/Gfx_20_64C0_OwnerCard_LoadGenderTiles.2bpp" ; $64C0, 96 bytes

; ================================================================================================================
; Src_20_6520_OwnerCard_LoadDigitTiles
; -- cross-references, generated from the code --
; Data: binary (4 bytes, INCBIN)
; Address taken by: OwnerCard_LoadDigitTiles
; ================================================================================================================
; C: far pointer loaded by OwnerCard_LoadDigitTiles (ld a,BANK; ld hl,ADDR; call banked copy/far call); length 32 from
; the nearby ld bc. L3 pass 2026-10-26: read in BGB in 3 replay(s) of the organic corpus, modes 08
; (roms/jp_rev_a/experiments/l3_names/)
Src_20_6520_OwnerCard_LoadDigitTiles::
    INCBIN "data/bank_20/Src_20_6520_OwnerCard_LoadDigitTiles.bin" ; $6520, 4 bytes

; ================================================================================================================
; Sheet_MiscellaneousStampsJpn_20_6524
; -- cross-references, generated from the code --
; Data: binary (316 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: Spriter's Resource sheet "Miscellaneous - Stamps (JPN)", 58 tiles. L3 pass 2026-10-26: read in BGB in 3 replay(s)
; of the organic corpus, modes 08 (roms/jp_rev_a/experiments/l3_names/)
Sheet_MiscellaneousStampsJpn_20_6524::
    INCBIN "data/bank_20/Sheet_MiscellaneousStampsJpn_20_6524.bin" ; $6524, 316 bytes

; ================================================================================================================
; Src_20_6660_OwnerCard_LoadBirthNumberTiles
; -- cross-references, generated from the code --
; Data: binary (32 bytes, INCBIN)
; Shown on: mode $08 state $06 (USER - editor init), mode $08 state $09 (USER - edit birth date)
; Address taken by: OwnerCard_LoadBirthNumberTiles
; ================================================================================================================
; C: far pointer loaded by OwnerCard_LoadBirthNumberTiles (ld a,BANK; ld hl,ADDR; call banked copy/far call). L3 pass
; 2026-10-26: read in BGB in 4 replay(s) of the organic corpus, modes 08 (roms/jp_rev_a/experiments/l3_names/)
Src_20_6660_OwnerCard_LoadBirthNumberTiles::
    INCBIN "data/bank_20/Src_20_6660_OwnerCard_LoadBirthNumberTiles.bin" ; $6660, 32 bytes

; ================================================================================================================
; Gfx_20_6680_OwnerCard_LoadBloodTiles
; -- cross-references, generated from the code --
; Data: binary (42 bytes, INCBIN)
; Shown on: mode $08 state $0A (USER - edit blood type)
; Address taken by: OwnerCard_LoadBloodTiles
; ================================================================================================================
; C: far pointer loaded by OwnerCard_LoadBloodTiles (ld a,BANK; ld hl,ADDR; call banked copy/far call); length 64 from
; the nearby ld bc. L3 pass 2026-10-26: read in BGB in 4 replay(s) of the organic corpus, modes 08
; (roms/jp_rev_a/experiments/l3_names/); C: an operand pointing here is paired by the port ...
Gfx_20_6680_OwnerCard_LoadBloodTiles::
    INCBIN "data/bank_20/Gfx_20_6680_OwnerCard_LoadBloodTiles.bin" ; $6680, 42 bytes

; ================================================================================================================
; Gfx_20_66AA_DjPerf_Equaliser
; -- cross-references, generated from the code --
; Data: binary (22 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: tiles: BGB, menu walk node U11 (tools/jp/guide_nodes.py, intl ROM): its first 16 bytes are in VRAM tile data;
; read by DjPerf_Equaliser
Gfx_20_66AA_DjPerf_Equaliser::
    INCBIN "data/bank_20/Gfx_20_66AA_DjPerf_Equaliser.bin" ; $66AA, 22 bytes

; ================================================================================================================
; Gfx_20_66C0_Kb_Page0_Press_ToPage1
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 16 tiles (256 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: inside the 0x300 bytes 64C0-67C0 that Kb_Page0_Press copies to $8800 (copy site 09:5CF9); was Gfx_20_66C0_Unref;
; L3 relabel: loaded here by Kb_Page0_Press_ToPage1 (coverage: 256 of 256 read bytes); the Japanese name
; Gfx_20_66C0_Kb_Page0_Press describes the Japanese loader
Gfx_20_66C0_Kb_Page0_Press_ToPage1::
    INCBIN "data/bank_20/Gfx_20_66C0_Kb_Page0_Press_ToPage1.2bpp" ; $66C0, 256 bytes

; ================================================================================================================
; Gfx_20_67C0_Mode08_State06_EditorInit
; Game Boy Camera (international ROM), code not carried from the Japanese layer: 32 bytes (2 tiles) to $8440 for
; the name editor (mode $08 state 6, `Mode08_State06_EditorInit`).
; -- cross-references, generated from the code --
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode08_State06_EditorInit (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: read
; in BGB in 4 replay(s) of the organic corpus, modes 08 (roms/jp_rev_a/experiments/l3_names/)
Gfx_20_67C0_Mode08_State06_EditorInit::
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $7c, $7c, $82, $c6, $fe, $fe
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $fe, $fe, $00, $00, $00, $00

    ; padding
    ds $20, $00


; ================================================================================================================
; Gfx_20_6800_Mode15_State01_TimerInit
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 100 tiles (1600 bytes, INCBIN)
; Copied by: Mode15_State01_TimerInit (to $9000, $0640 bytes), Mode15_State05_IntervalInit (to $9000, $0640 bytes)
; Shown on: mode $15 state $01 (Self-timer - timer init), mode $15 state $05 (Self-timer - interval init)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode15_State01_TimerInit, Mode15_State05_IntervalInit
; (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: read in BGB in 25 replay(s) of the organic corpus, modes
; 15 (roms/jp_rev_a/experiments/l3_names/); C: the bytes changed but Mode15_State01_TimerInit reads them in ...
Gfx_20_6800_Mode15_State01_TimerInit::
    INCBIN "data/bank_20/Gfx_20_6800_Mode15_State01_TimerInit.2bpp" ; $6800, 1600 bytes

; ================================================================================================================
; Gfx_20_6E40_Mode15_State01_TimerInit
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 8 tiles (128 bytes, INCBIN)
; Copied by: Mode15_State01_TimerInit (to $9720, $0080 bytes), Mode15_State05_IntervalInit (to $9720, $0080 bytes)
; Shown on: mode $15 state $01 (Self-timer - timer init), mode $15 state $05 (Self-timer - interval init)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode15_State01_TimerInit, Mode15_State05_IntervalInit
; (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: read in BGB in 25 replay(s) of the organic corpus, modes
; 15 (roms/jp_rev_a/experiments/l3_names/); C: the bytes changed but Mode15_State01_TimerInit reads them in ...
Gfx_20_6E40_Mode15_State01_TimerInit::
    INCBIN "data/bank_20/Gfx_20_6E40_Mode15_State01_TimerInit.2bpp" ; $6E40, 128 bytes

; ================================================================================================================
; Gfx_20_6EC0_Mode15_State01_TimerInit
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 6 tiles (96 bytes, INCBIN)
; Copied by: Mode15_State01_TimerInit (to $97a0, $0060 bytes), Mode15_State05_IntervalInit (to $97a0, $0060 bytes)
; Shown on: mode $15 state $01 (Self-timer - timer init), mode $15 state $05 (Self-timer - interval init)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode15_State01_TimerInit, Mode15_State05_IntervalInit
; (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: read in BGB in 25 replay(s) of the organic corpus, modes
; 15 (roms/jp_rev_a/experiments/l3_names/)
Gfx_20_6EC0_Mode15_State01_TimerInit::
    INCBIN "data/bank_20/Gfx_20_6EC0_Mode15_State01_TimerInit.2bpp" ; $6EC0, 96 bytes

; ================================================================================================================
; Gfx_20_6F20_Mode15_State01_TimerInit
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 28 tiles (448 bytes, INCBIN)
; Copied by: Mode15_State01_TimerInit (to $8800, $01c0 bytes), Mode15_State05_IntervalInit (to $8800, $01c0 bytes)
; Shown on: mode $15 state $01 (Self-timer - timer init), mode $15 state $05 (Self-timer - interval init)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode15_State01_TimerInit, Mode15_State05_IntervalInit
; (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: read in BGB in 25 replay(s) of the organic corpus, modes
; 15 (roms/jp_rev_a/experiments/l3_names/); C: the bytes changed but Mode15_State01_TimerInit reads them in ...
Gfx_20_6F20_Mode15_State01_TimerInit::
    INCBIN "data/bank_20/Gfx_20_6F20_Mode15_State01_TimerInit.2bpp" ; $6F20, 448 bytes

; ================================================================================================================
; Gfx_20_70E0_Mode15_DrawTwoDigitsInterval
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 10 tiles (160 bytes, INCBIN)
; Shown on: mode $15 state $05 (Self-timer - interval init)
; Address taken by: Mode15_DrawTwoDigitsInterval
; ================================================================================================================
; C: digit table: Mode15_DrawTwoDigitsInterval (06:43F3) copies 16 bytes (1 tile) from $70E0 + digit x 16; 10 entries
; = 70E0-7180, rendered as the digits 0-9; was named Map_ and Gfx_20_70F0_..._Aux
Gfx_20_70E0_Mode15_DrawTwoDigitsInterval::
    INCBIN "data/bank_20/Gfx_20_70E0_Mode15_DrawTwoDigitsInterval.2bpp" ; $70E0, 160 bytes

; ================================================================================================================
; Gfx_20_7180_Mode15_DrawTwoDigits
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 20 tiles (320 bytes, INCBIN)
; Shown on: mode $15 state $01 (Self-timer - timer init), mode $15 state $02 (Self-timer - timer choose), mode $15
;     state $05 (Self-timer - interval init), mode $15 state $06 (Self-timer - interval choose), mode $15 state
;     $07 (Self-timer - shots choose), mode $1E state $00 (Multi-photo print - init) (+ 2 more)
; Address taken by: Mode15_DrawTwoDigits, Print_DrawDigitTiles
; ================================================================================================================
; C: numeral table: Mode15_DrawTwoDigits (06:43BC) splits A into tens and units and copies 32 bytes from $7180 + digit
; x 32; 10 entries = 7180-72C0 (the next asset starts there); was Gfx_20_71A0_..._Aux
Gfx_20_7180_Mode15_DrawTwoDigits::
    INCBIN "data/bank_20/Gfx_20_7180_Mode15_DrawTwoDigits.2bpp" ; $7180, 320 bytes

; ================================================================================================================
; Gfx_20_72C0_Mode15_State01_TimerInit
; Game Boy Camera (international ROM), code not carried from the Japanese layer: Tiles of the self-timer and
; interval screens (mode $15): 464 bytes to $8500 (`Mode15_State01_TimerInit`, `Mode15_State05_IntervalInit`);
; drawn from the bytes, the BEGIN button among them. The bytes differ from the Japanese ones.
; -- cross-references, generated from the code --
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode15_State01_TimerInit, Mode15_State05_IntervalInit
; (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: read in BGB in 25 replay(s) of the organic corpus, modes
; 15 (roms/jp_rev_a/experiments/l3_names/); C: the bytes changed but Mode15_State01_TimerInit reads them in ...
Gfx_20_72C0_Mode15_State01_TimerInit::
    db $07, $07, $19, $1e, $24, $3b, $48, $77, $40, $7f, $90, $ef, $90, $ef, $80, $ff
    db $e0, $e0, $f8, $f8, $fc, $1c, $fe, $8e, $fe, $46, $ff, $a7, $ff, $a7, $ff, $47
    db $07, $07, $1f, $1f, $3e, $2f, $7e, $5f, $7c, $5f, $fc, $9f, $fc, $bf, $fc, $bf
    db $e0, $e0, $18, $f8, $14, $ec, $02, $fe, $22, $de, $21, $df, $01, $ff, $11, $ef
    db $07, $07, $1f, $1f, $3f, $2f, $7f, $4f, $7f, $4f, $ff, $8f, $ff, $9f, $ff, $9f
    db $e0, $e0, $98, $f8, $8c, $f4, $8c, $f4, $82, $fe, $86, $fa, $85, $fb, $85, $fb
    db $07, $07, $1f, $1f, $3f, $23, $7f, $51, $7f, $79, $ff, $a9, $ff, $a9, $ff, $a9
    db $e0, $e0, $d8, $f8, $c4, $fc, $e2, $fe, $e2, $fe, $f1, $ff, $f1, $ff, $f1, $ff
    db $88, $f7, $84, $fb, $81, $fe, $40, $7f, $40, $7f, $30, $3f, $1f, $1f, $07, $07
    db $ff, $8f, $ff, $1f, $f3, $ff, $ca, $fe, $36, $fe, $cc, $fc, $38, $f8, $e0, $e0
    db $fc, $bf, $fc, $ff, $fc, $ff, $6c, $7f, $4e, $7f, $2e, $3f, $1f, $1f, $07, $07
    db $11, $ef, $01, $ff, $07, $f9, $02, $fe, $02, $fe, $04, $fc, $18, $f8, $e0, $e0
    db $ff, $9f, $ff, $bf, $fd, $ff, $71, $7f, $4d, $7f, $33, $3f, $1f, $1f, $07, $07
    db $81, $ff, $83, $fd, $81, $ff, $82, $fe, $82, $fe, $84, $fc, $98, $f8, $e0, $e0
    db $ff, $b3, $ff, $c7, $ff, $ff, $7c, $7f, $43, $7f, $3e, $3f, $19, $1f, $07, $07
    db $f1, $ff, $f1, $ff, $31, $ff, $a2, $fe, $62, $fe, $c4, $fc, $d8, $f8, $e0, $e0
    db $00, $00, $ff, $ff, $ff, $80, $c0, $bf, $c0, $bf, $c4, $bb, $c0, $bf, $c0, $bf
    db $00, $00, $fe, $fe, $fe, $02, $06, $fb, $06, $fb, $46, $bb, $06, $fb, $06, $fb
    db $c8, $b7, $c7, $b8, $c0, $bf, $c0, $bf, $ff, $80, $ff, $ff, $00, $7f, $00, $7f
    db $26, $db, $c6, $3b, $1e, $ff, $1c, $f7, $f8, $1f, $f0, $fe, $00, $fc, $00, $f8
    db $e0, $e0, $f8, $98, $fe, $86, $ff, $81, $fe, $87, $f8, $9e, $e0, $f8, $00, $e0
    db $00, $00, $00, $00, $ff, $ff, $ff, $ff, $ff, $60, $ff, $20, $ff, $27, $ff, $27
    db $00, $00, $00, $00, $ff, $ff, $ff, $ff, $ff, $e3, $ff, $c1, $f7, $88, $eb, $9c
    db $00, $00, $00, $00, $ff, $ff, $ff, $ff, $ff, $84, $ff, $84, $ff, $cc, $ff, $cc
    db $ff, $f0, $ff, $f0, $fe, $f3, $fe, $f3, $ff, $f0, $ff, $f0, $ff, $ff, $7f, $7f
    db $ff, $61, $ff, $61, $ff, $27, $ff, $27, $ff, $60, $ff, $60, $ff, $ff, $ff, $ff
    db $ff, $9f, $f7, $98, $fb, $9c, $eb, $9c, $bf, $c0, $df, $e1, $ff, $ff, $ff, $ff
    db $ff, $cc, $ff, $cc, $ff, $cc, $ff, $cc, $ff, $84, $ff, $84, $ff, $ff, $ff, $ff
    db $ff, $0f, $ff, $0f, $ff, $8f, $ff, $8f, $ff, $cf, $ff, $cf, $ff, $ff, $fe, $fe

    ; padding
    ds $60, $00


; ================================================================================================================
; Gfx_20_74F0_Mode15_State01_TimerInit
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 1 tiles (16 bytes, INCBIN)
; Copied by: Mode15_State01_TimerInit (to $8ff0, $0010 bytes), Mode15_State05_IntervalInit (to $8ff0, $0010 bytes)
; Shown on: mode $15 state $01 (Self-timer - timer init), mode $15 state $05 (Self-timer - interval init)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode15_State01_TimerInit, Mode15_State05_IntervalInit
; (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: read in BGB in 25 replay(s) of the organic corpus, modes
; 15 (roms/jp_rev_a/experiments/l3_names/)
Gfx_20_74F0_Mode15_State01_TimerInit::
    INCBIN "data/bank_20/Gfx_20_74F0_Mode15_State01_TimerInit.2bpp" ; $74F0, 16 bytes

; ================================================================================================================
; Map_20_7500_Album_ShowPageScreen
; -- cross-references, generated from the code --
; Data: tile map, 2 bytes (2 bytes, INCBIN)
; Copied by: Album_LoadBorderScreen (to $9800, $02c0 bytes), Album_LoadSliderScreen (to $9800, $02c0 bytes),
;     Album_ShowPageScreen (to $9800, $02c0 bytes), Album_ShowPageScreenB (to $9800, $02c0 bytes),
;     Mode0A_State03_SliderBrowse (to $9800, $02c0 bytes), Mode0D_State06_PlayInit (to $9800, $02c0 bytes)
; Shown on: mode $09 state $01 (Album viewer with the edit pages - slider browse), mode $09 state $02 (Album
;     viewer with the edit pages - photo arrows), mode $0A state $03 (VIEW album - slider browse), mode $0A state
;     $04 (VIEW album - photo arrows), mode $0D state $06 (Slide-show hub; options and auto-play viewer - play
;     init)
; ================================================================================================================
; C: BG map, not tiles: Album_ShowPageScreen, Album_ShowPageScreenB, Album_LoadBorderScreen, Album_LoadSliderScreen,
; Mode0A_State03_SliderBrowse and 07:704C copy $2C0 bytes from here to $9800 (the BG map); the maps at 20:7502 and
; 20:7542 are the same rows read 2 and $42 bytes further on (three copies ...
Map_20_7500_Album_ShowPageScreen::
    INCBIN "data/bank_20/Map_20_7500_Album_ShowPageScreen.tilemap" ; $7500, 2 bytes

; ================================================================================================================
; Map_20_7502_Mode1C_DrawPrintScreen
; -- cross-references, generated from the code --
; Data: tile map, 2 rows of 32 (64 bytes, INCBIN)
; Copied by: Mode1C_DrawOptionScreen (to $9800, $02c0 bytes), Mode1C_DrawPrintScreen (to $9800, $02c0 bytes)
; Shown on: mode $1C state $03 (Print one photo - print main), mode $1C state $04 (Print one photo - options
;     menu), mode $1C state $05 (Print one photo - option density)
; ================================================================================================================
; C: loaded by Vram_CopyFromBank at 08:4809: Map $2C0 bytes to $9800 (this build's trace)
Map_20_7502_Mode1C_DrawPrintScreen::
    INCBIN "data/bank_20/Map_20_7502_Mode1C_DrawPrintScreen.tilemap" ; $7502, 64 bytes

; ================================================================================================================
; Map_20_7542_Mode17_State08_Split_Build
; -- cross-references, generated from the code --
; Data: tile map, 958 bytes (958 bytes, INCBIN)
; Copied by: Mode0E_State04_PickDone (to $9800, $02c0 bytes), Mode0E_State0D_PickSecond (to $9800, $02c0 bytes),
;     Mode17_State08_Split_Build (to $9800, $02c0 bytes), Mode17_State0E_Fusion_Build (to $9800, $02c0 bytes)
; Shown on: mode $0E state $04 (Link-cable exchange - pick done), mode $0E state $0D (Link-cable exchange - pick
;     second), mode $17 state $08 (COMPOSE - split build), mode $17 state $0E (COMPOSE - fusion build)
; ================================================================================================================
; C: loaded by Mem_CopyFromBank at 06:50B4: Map $2C0 bytes to $9800 (this build's trace)
Map_20_7542_Mode17_State08_Split_Build::
    INCBIN "data/bank_20/Map_20_7542_Mode17_State08_Split_Build.tilemap" ; $7542, 958 bytes

; ================================================================================================================
; Map_20_7900_MainMenu_SlideC_Tbl0_0
; -- cross-references, generated from the code --
; Data: tile map, 14 rows of 32 (448 bytes, INCBIN)
; Shown on: mode $00 state $01 (Main menu - item0 shoot), mode $00 state $02 (Main menu - item1 view), mode $00
;     state $03 (Main menu - item2 arcade), mode $00 state $04 (Main menu - item3 doodle), mode $00 state $05
;     (Main menu - item4 link), mode $00 state $06 (Main menu - item5 special) (+ 1 more)
; Listed in: MainMenu_SlideC_Tbl0, MainMenu_SlideC_Tbl1
; ================================================================================================================
; C: BG map strip of $1C0 bytes (MainMenu_SlideC_Step copies it to $9860), target 0 of MainMenu_SlideC_Tbl0 / Tbl1;
; the Japanese strip is 27:54B0 (37-40 of 448 bytes differ: the translated menu); the three strips are contiguous,
; 20:7900-7E40. Was Src_20_7900_MainMenu_SlideC_Tbl0_0
Map_20_7900_MainMenu_SlideC_Tbl0_0::
    INCBIN "data/bank_20/Map_20_7900_MainMenu_SlideC_Tbl0_0.tilemap" ; $7900, 448 bytes

; ================================================================================================================
; Map_20_7AC0_MainMenu_SlideC_Tbl0_2
; -- cross-references, generated from the code --
; Data: tile map, 14 rows of 32 (448 bytes, INCBIN)
; Shown on: mode $00 state $01 (Main menu - item0 shoot), mode $00 state $02 (Main menu - item1 view), mode $00
;     state $03 (Main menu - item2 arcade), mode $00 state $04 (Main menu - item3 doodle), mode $00 state $05
;     (Main menu - item4 link), mode $00 state $06 (Main menu - item5 special) (+ 1 more)
; Listed in: MainMenu_SlideC_Tbl0, MainMenu_SlideC_Tbl1
; ================================================================================================================
; C: BG map strip of $1C0 bytes to $9860 (MainMenu_SlideC_Step), target 2 of MainMenu_SlideC_Tbl0 / Tbl1 (Japanese
; 27:5670). Was Src_20_7AC0_MainMenu_SlideC_Tbl0_2
Map_20_7AC0_MainMenu_SlideC_Tbl0_2::
    INCBIN "data/bank_20/Map_20_7AC0_MainMenu_SlideC_Tbl0_2.tilemap" ; $7AC0, 448 bytes

; ================================================================================================================
; Map_20_7C80_MainMenu_SlideC_Tbl0_1
; -- cross-references, generated from the code --
; Data: tile map, 14 rows of 32 (448 bytes, INCBIN)
; Shown on: mode $00 state $01 (Main menu - item0 shoot), mode $00 state $02 (Main menu - item1 view), mode $00
;     state $03 (Main menu - item2 arcade), mode $00 state $04 (Main menu - item3 doodle), mode $00 state $05
;     (Main menu - item4 link), mode $00 state $06 (Main menu - item5 special) (+ 1 more)
; Listed in: MainMenu_SlideC_Tbl0, MainMenu_SlideC_Tbl1
; ================================================================================================================
; C: BG map strip of $1C0 bytes to $9860 (MainMenu_SlideC_Step), target 1 of MainMenu_SlideC_Tbl0 / Tbl1 (Japanese
; 27:5830); runs to 20:7E40, over the stray Japanese label 20:7D00 (removed). Was Src_20_7C80_MainMenu_SlideC_Tbl0_1
Map_20_7C80_MainMenu_SlideC_Tbl0_1::
    INCBIN "data/bank_20/Map_20_7C80_MainMenu_SlideC_Tbl0_1.tilemap" ; $7C80, 448 bytes

; ================================================================================================================
; Map_20_7E40_Mode1F_State04_PerformanceSetup
; -- cross-references, generated from the code --
; Data: tile map, 6 rows of 32 (192 bytes, INCBIN)
; Copied by: Mode1F_State04_PerformanceSetup (to $9e00, $01c0 bytes)
; Shown on: mode $1F state $04 (D.J. - performance setup)
; ================================================================================================================
; C: loaded by Mem_CopyFromBank at 05:43A6: Map $1C0 bytes to $9E00 (this build's trace)
Map_20_7E40_Mode1F_State04_PerformanceSetup::
    INCBIN "data/bank_20/Map_20_7E40_Mode1F_State04_PerformanceSetup.tilemap" ; $7E40, 192 bytes

; ================================================================================================================
; Map_20_7F00_DjPerf_Equaliser
; -- cross-references, generated from the code --
; Data: tile map, 8 rows of 32 (256 bytes, INCBIN)
; Copied by: DjPerf_Equaliser (to wBgRowBuffer, $0014 bytes)
; Shown on: mode $1F state $05 (D.J. - performance)
; ================================================================================================================
; C: BG map: BGB, menu walk node P37 (tools/jp/guide_nodes.py, intl ROM): its first 16 bytes are in VRAM map; read by
; DjPerf_Equaliser
Map_20_7F00_DjPerf_Equaliser::
    INCBIN "data/bank_20/Map_20_7F00_DjPerf_Equaliser.tilemap" ; $7F00, 256 bytes
