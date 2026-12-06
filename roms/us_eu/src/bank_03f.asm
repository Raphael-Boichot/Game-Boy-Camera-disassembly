; Game Boy Camera (USA, Europe), bank $3F. Written by tools/make_source.py from roms/us_eu/gbcam_us.sym and the tables of
; roms/us_eu/disasm/ (mgbdis + tools/sym_fix.py). The comment of a label is its tag (C / I / ?) and note; `; $XXXX` is the ROM address.


SECTION "ROM Bank $03f", ROMX[$4000], BANK[$3f]


; ================================================================================================================
; Gfx_3F_4000_TitleScene
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 224 tiles (3584 bytes, INCBIN)
; Shown on: mode $19 state $01 (Copyright; title scene - title first), mode $19 state $02 (Copyright; title scene
;     - title from menu), mode $19 state $03 (Copyright; title scene - title wait)
; Listed in: Title_SceneTbl
; ================================================================================================================
; C: entry 4 of the {lo,hi,bank} table 08:74DC, 3584 bytes each (constant pitch); C: entry 4 of this build's table
; points here
Gfx_3F_4000_TitleScene::
    INCBIN "data/bank_3f/Gfx_3F_4000_TitleScene.2bpp" ; $4000, 3584 bytes

; ================================================================================================================
; Gfx_3F_4E00_TitleScene
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 224 tiles (3584 bytes, INCBIN)
; Shown on: mode $19 state $01 (Copyright; title scene - title first), mode $19 state $02 (Copyright; title scene
;     - title from menu), mode $19 state $03 (Copyright; title scene - title wait)
; Listed in: Title_SceneTbl
; ================================================================================================================
; C: entry 5 of the {lo,hi,bank} table 08:74DC, 3584 bytes each (constant pitch); C: entry 5 of this build's table
; points here
Gfx_3F_4E00_TitleScene::
    INCBIN "data/bank_3f/Gfx_3F_4E00_TitleScene.2bpp" ; $4E00, 3584 bytes

; ================================================================================================================
; Gfx_3F_5C00_TitleScene
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 224 tiles (3584 bytes, INCBIN)
; Shown on: mode $19 state $01 (Copyright; title scene - title first), mode $19 state $02 (Copyright; title scene
;     - title from menu), mode $19 state $03 (Copyright; title scene - title wait)
; Listed in: Title_SceneTbl
; ================================================================================================================
; C: entry 6 of the {lo,hi,bank} table 08:74DC, 3584 bytes each (constant pitch); C: entry 6 of this build's table
; points here
Gfx_3F_5C00_TitleScene::
    INCBIN "data/bank_3f/Gfx_3F_5C00_TitleScene.2bpp" ; $5C00, 3584 bytes

; ================================================================================================================
; Gfx_3F_6A00_Mode19_State01_TitleFirst
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 112 tiles (1792 bytes, INCBIN)
; Copied by: Mode19_State01_TitleFirst (to $8900, $0700 bytes), Mode19_State02_TitleFromMenu (to $8900, $0700
;     bytes)
; Shown on: mode $19 state $01 (Copyright; title scene - title first), mode $19 state $02 (Copyright; title scene
;     - title from menu)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode19_State01_TitleFirst, Mode19_State02_TitleFromMenu
; (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: read in BGB in 205 replay(s) of the organic corpus, modes
; 19 (roms/jp_rev_a/experiments/l3_names/); C: the bytes changed but Mode19_State01_TitleFirst reads them ...
Gfx_3F_6A00_Mode19_State01_TitleFirst::
    INCBIN "data/bank_3f/Gfx_3F_6A00_Mode19_State01_TitleFirst.2bpp" ; $6A00, 1792 bytes

; ================================================================================================================
; Gfx_3F_7100_Mode19_State01_TitleFirst
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 24 tiles (384 bytes, INCBIN)
; Copied by: Mode19_State01_TitleFirst (to $9500, $0180 bytes), Mode19_State02_TitleFromMenu (to $9500, $0180
;     bytes)
; Shown on: mode $19 state $01 (Copyright; title scene - title first), mode $19 state $02 (Copyright; title scene
;     - title from menu)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode19_State01_TitleFirst, Mode19_State02_TitleFromMenu
; (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: read in BGB in 205 replay(s) of the organic corpus, modes
; 19 (roms/jp_rev_a/experiments/l3_names/)
Gfx_3F_7100_Mode19_State01_TitleFirst::
    INCBIN "data/bank_3f/Gfx_3F_7100_Mode19_State01_TitleFirst.2bpp" ; $7100, 384 bytes

; ================================================================================================================
; Map_3F_7280_Mode19_State00_CopyrightScreens
; Game Boy Camera (international ROM), code not carried from the Japanese layer: Copied to VRAM/WRAM by
; Mode19_State00_CopyrightScreens, Mode19_State01_TitleFirst, Mode19_State02_TitleFromMenu .; L3 same: the readers
; here (Mode19_State00_CopyrightScreens, Mode19_State01_TitleFirst, Mode19_State02_TitleFromMenu) are the readers
; of the same name in the Japanese listing.
; -- cross-references, generated from the code --
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode19_State00_CopyrightScreens, Mode19_State01_TitleFirst, Mode19_State02_TitleFromMenu
; (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: read in BGB in 205 replay(s) of the organic corpus, modes
; 19 (roms/jp_rev_a/experiments/l3_names/); L3 same: the readers here ...
Map_3F_7280_Mode19_State00_CopyrightScreens::
    db $c0, $c1, $c2, $c3, $c4, $c5, $c6, $c7, $c8, $c9, $ca, $cb, $cc, $cd, $ce, $cf, $d0, $d1, $d2, $d3, $00, $01, $02, $00, $03, $04, $00, $05, $06, $05, $ff, $ff
    db $90, $91, $92, $93, $94, $95, $96, $97, $98, $99, $9a, $9b, $9c, $9d, $9e, $9f, $b4, $b5, $b6, $b7, $05, $05, $05, $05, $05, $05, $05, $05, $05, $05, $00, $ff
    db $a0, $a1, $a2, $a3, $a4, $a5, $a6, $a7, $a8, $a9, $aa, $ab, $ac, $ad, $ae, $af, $b8, $b9, $ba, $bb, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $b0, $b1, $00, $01, $02, $03, $04, $05, $06, $07, $08, $09, $0a, $0b, $0c, $0d, $0e, $0f, $bc, $bd, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $b2, $b3, $10, $11, $12, $13, $14, $15, $16, $17, $18, $19, $1a, $1b, $1c, $1d, $1e, $1f, $be, $bf, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $d4, $d5, $20, $21, $22, $23, $24, $25, $26, $27, $28, $29, $2a, $2b, $2c, $2d, $2e, $2f, $d6, $d7, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $d8, $d9, $30, $31, $32, $33, $34, $35, $36, $37, $38, $39, $3a, $3b, $3c, $3d, $3e, $3f, $da, $db, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $dc, $dd, $40, $41, $42, $43, $44, $45, $46, $47, $48, $49, $4a, $4b, $4c, $4d, $4e, $4f, $de, $df, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $e0, $e1, $50, $51, $52, $53, $54, $55, $56, $57, $58, $59, $5a, $5b, $5c, $5d, $5e, $5f, $e2, $e3, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $e4, $e5, $60, $61, $62, $63, $64, $65, $66, $67, $68, $69, $6a, $6b, $6c, $6d, $6e, $6f, $e6, $e7, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $e8, $e9, $70, $71, $72, $73, $74, $75, $76, $77, $78, $79, $7a, $7b, $7c, $7d, $7e, $7f, $ea, $eb, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $ec, $ed, $80, $81, $82, $83, $84, $85, $86, $87, $88, $89, $8a, $8b, $8c, $8d, $8e, $8f, $ee, $ef, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $f0, $f1, $00, $01, $02, $03, $04, $05, $06, $07, $08, $09, $0a, $0b, $0c, $0d, $0e, $0f, $f2, $f3, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $f4, $f5, $10, $11, $12, $13, $14, $15, $16, $17, $18, $19, $1a, $1b, $1c, $1d, $1e, $1f, $f6, $f7, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $f8, $f9, $20, $21, $22, $23, $24, $25, $26, $27, $28, $29, $2a, $2b, $2c, $2d, $2e, $2f, $fa, $fb, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $fc, $fd, $30, $31, $32, $33, $34, $35, $36, $37, $38, $39, $3a, $3b, $3c, $3d, $3e, $3f, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $50, $51, $40, $41, $42, $43, $44, $45, $46, $47, $48, $49, $4a, $4b, $4c, $4d, $4e, $4f, $52, $53, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $54, $55, $56, $57, $58, $59, $5a, $5b, $5c, $5d, $5e, $5f, $60, $61, $62, $63, $64, $65, $66, $67, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00

    ; padding
    ds $80, $00


; ================================================================================================================
; Gfx_3F_7700_Mode0C_State02_Setup
; Game Boy Camera (international ROM), code not carried from the Japanese layer: Copied to VRAM/WRAM by
; Mode0C_State02_Setup .; read in the organic runs of the core emulator ; C: the bytes changed but
; Mode0C_State02_Setup reads them in this build (coverage call site or loader layer): the name says who loads the
; block, which holds.
; -- cross-references, generated from the code --
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode0C_State02_Setup (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: not
; reached by the 206 BGB replays; read in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz, first read in mode 0C); C: the bytes changed but Mode0C_State02_Setup ...
Gfx_3F_7700_Mode0C_State02_Setup::
    db $ff, $00, $ff, $00, $00, $ff, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00
    db $ff, $00, $ff, $00, $ff, $00, $00, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $ff
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $ff, $ff, $ff, $00, $ff, $00, $ff, $00, $00, $00, $ff, $00, $ff, $00, $ff, $00
    db $ff, $ff, $ff, $00, $ff, $00, $f3, $00, $eb, $06, $6b, $86, $6b, $86, $68, $80
    db $ff, $ff, $ff, $00, $ff, $00, $e7, $00, $d7, $0c, $d6, $0c, $d6, $0c, $36, $0c
    db $ff, $ff, $ff, $00, $ff, $00, $81, $00, $7e, $01, $df, $3c, $bd, $60, $bd, $60
    db $ff, $ff, $ff, $00, $ff, $00, $f0, $00, $ef, $80, $7e, $ce, $7e, $c0, $7e, $c0
    db $ff, $ff, $ff, $00, $ff, $00, $07, $00, $ff, $04, $bf, $78, $bf, $60, $be, $60
    db $ff, $ff, $ff, $00, $ff, $00, $ff, $00, $fe, $00, $fd, $00, $fd, $00, $0d, $00
    db $ff, $ff, $ff, $00, $ff, $00, $00, $00, $ff, $00, $bf, $7f, $ff, $40, $c3, $00
    db $ff, $ff, $ff, $00, $ff, $00, $e0, $00, $df, $80, $d7, $0f, $d7, $0c, $d0, $00
    db $ff, $ff, $ff, $00, $ff, $00, $3f, $00, $de, $30, $ed, $98, $ad, $18, $6d, $18
    db $ff, $ff, $ff, $00, $ff, $00, $03, $00, $fd, $03, $be, $79, $7a, $c1, $7a, $c1
    db $ff, $ff, $ff, $00, $ff, $00, $e0, $00, $df, $00, $fd, $9c, $fd, $80, $fd, $80
    db $ff, $ff, $ff, $00, $ff, $00, $0f, $00, $ff, $08, $7e, $f0, $7e, $c0, $7e, $c0
    db $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $00, $ff, $ff, $00, $ff, $00
    db $6f, $80, $6b, $87, $6b, $86, $6b, $86, $6b, $86, $ff, $0c, $ff, $00, $ff, $00
    db $f6, $0c, $d6, $cc, $d6, $0c, $d6, $0c, $d7, $0c, $ff, $18, $ff, $00, $ff, $00
    db $bd, $60, $bd, $60, $bd, $60, $c3, $00, $fe, $81, $ff, $7f, $ff, $00, $ff, $00
    db $7e, $c0, $7e, $c0, $7e, $c0, $7e, $c0, $fe, $80, $ff, $00, $ff, $00, $ff, $00
    db $bd, $60, $bf, $61, $bf, $60, $bf, $60, $bf, $60, $ff, $c0, $ff, $00, $ff, $00
    db $ff, $09, $ff, $f0, $ff, $00, $fe, $00, $fd, $00, $ff, $01, $ff, $00, $ff, $00
    db $fd, $03, $fe, $f9, $fa, $01, $06, $01, $fd, $03, $ff, $fe, $ff, $00, $ff, $00
    db $df, $00, $d7, $8f, $d7, $8c, $d7, $8c, $d7, $0c, $ff, $18, $ff, $00, $ff, $00
    db $dd, $30, $fd, $e0, $fd, $00, $fd, $00, $ff, $01, $ff, $00, $ff, $00, $ff, $00
    db $7a, $c1, $7a, $c1, $7a, $c1, $86, $01, $fd, $03, $ff, $fe, $ff, $00, $ff, $00
    db $fd, $80, $fd, $80, $fd, $80, $fd, $80, $fd, $00, $ff, $01, $ff, $00, $ff, $00
    db $7e, $c0, $7e, $c0, $7e, $c0, $7e, $c0, $7e, $c0, $ff, $80, $ff, $00, $ff, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00

    ; padding
    ds $410, $00


; ================================================================================================================
; Map_3F_7D00_Mode0C_State02_Setup
; Game Boy Camera (international ROM), code not carried from the Japanese layer: Copied to VRAM/WRAM by
; Mode0C_State02_Setup .; read in the organic runs of the core emulator ; C: the bytes changed but
; Mode0C_State02_Setup reads them in this build (coverage call site or loader layer): the name says who loads the
; block, which holds.
; -- cross-references, generated from the code --
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode0C_State02_Setup (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: not
; reached by the 206 BGB replays; read in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz, first read in mode 0C); C: the bytes changed but Mode0C_State02_Setup ...
Map_3F_7D00_Mode0C_State02_Setup::
    db $e0, $e0, $e0, $e0, $e0, $e0, $e0, $e0, $e0, $e0, $e0, $e0, $e0, $e0, $e0, $e0, $e0, $e0, $e0, $e0, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $e1, $e1, $e1, $e1, $e1, $e1, $e1, $e1, $e1, $e1, $e1, $e1, $e1, $e1, $e1, $e1, $e1, $e1, $e1, $e1, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $e2, $e2, $00, $01, $02, $03, $04, $05, $06, $07, $08, $09, $0a, $0b, $0c, $0d, $0e, $0f, $e2, $e2, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $e2, $e2, $10, $11, $12, $13, $14, $15, $16, $17, $18, $19, $1a, $1b, $1c, $1d, $1e, $1f, $e2, $e2, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $e2, $e2, $20, $21, $22, $23, $24, $25, $26, $27, $28, $29, $2a, $2b, $2c, $2d, $2e, $2f, $e2, $e2, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $e2, $e2, $30, $31, $32, $33, $34, $35, $36, $37, $38, $39, $3a, $3b, $3c, $3d, $3e, $3f, $e2, $e2, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $e2, $e2, $40, $41, $42, $43, $44, $45, $46, $47, $48, $49, $4a, $4b, $4c, $4d, $4e, $4f, $e2, $e2, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $e2, $e2, $50, $51, $52, $53, $54, $55, $56, $57, $58, $59, $5a, $5b, $5c, $5d, $5e, $5f, $e2, $e2, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $e2, $e2, $60, $61, $62, $63, $64, $65, $66, $67, $68, $69, $6a, $6b, $6c, $6d, $6e, $6f, $e2, $e2, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $e2, $e2, $70, $71, $72, $73, $74, $75, $76, $77, $78, $79, $7a, $7b, $7c, $7d, $7e, $7f, $e2, $e2, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $e2, $e2, $80, $81, $82, $83, $84, $85, $86, $87, $88, $89, $8a, $8b, $8c, $8d, $8e, $8f, $e2, $e2, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $e2, $e2, $90, $91, $92, $93, $94, $95, $96, $97, $98, $99, $9a, $9b, $9c, $9d, $9e, $9f, $e2, $e2, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $e2, $e2, $a0, $a1, $a2, $a3, $a4, $a5, $a6, $a7, $a8, $a9, $aa, $ab, $ac, $ad, $ae, $af, $e2, $e2, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $e2, $e2, $b0, $b1, $b2, $b3, $b4, $b5, $b6, $b7, $b8, $b9, $ba, $bb, $bc, $bd, $be, $bf, $e2, $e2, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $e2, $e2, $c0, $c1, $c2, $c3, $c4, $c5, $c6, $c7, $c8, $c9, $ca, $cb, $cc, $cd, $ce, $cf, $e2, $e2, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $e2, $e2, $d0, $d1, $d2, $d3, $d4, $d5, $d6, $d7, $d8, $d9, $da, $db, $dc, $dd, $de, $df, $e2, $e2, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $e3, $e3, $e3, $e3, $e4, $e5, $e6, $e7, $e8, $e9, $ea, $eb, $ec, $ed, $ee, $ef, $e3, $e3, $e3, $e3, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $f0, $f0, $f0, $f0, $f1, $f2, $f3, $f4, $f5, $f6, $f7, $f8, $f9, $fa, $fb, $fc, $f0, $f0, $f0, $f0, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00

    ; padding
    ds $c0, $00
