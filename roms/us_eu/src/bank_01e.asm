; Game Boy Camera (USA, Europe), bank $1E. Written by tools/make_source.py from roms/us_eu/gbcam_us.sym and the tables of
; roms/us_eu/disasm/ (mgbdis + tools/sym_fix.py). The comment of a label is its tag (C / I / ?) and note; `; $XXXX` is the ROM address.


SECTION "ROM Bank $01e", ROMX[$4000], BANK[$1e]


; ================================================================================================================
; Gfx_1E_4000_ResultPic2_RibbonWoman_Tune30
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 224 tiles (3584 bytes, INCBIN)
; Listed in: ResultScreen_PictureTbl
; ================================================================================================================
; C: picture 2 of the shared result / error screen 09:7290 (table 09:7332, 0xE00 bytes: $9000 + $8800 + $8000 parts);
; played with tune n_Tune30; seen in BGB (SHOOT parlor RUN)
Gfx_1E_4000_ResultPic2_RibbonWoman_Tune30::
    INCBIN "data/bank_1e/Gfx_1E_4000_ResultPic2_RibbonWoman_Tune30.2bpp" ; $4000, 3584 bytes

; ================================================================================================================
; Gfx_1E_4E00_ResultPic0_StarFace_Tune28
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 224 tiles (3584 bytes, INCBIN)
; Listed in: ResultScreen_PictureTbl
; ================================================================================================================
; C: result / error picture 0 of ResultScreen_PictureTbl (09:739B): $800 B to $9000, $100 to $8800, $500 to $8000 (map
; 26:4C80); in this build a face with long dark hair and a painted star, one of the two error faces TCRF lists as
; changed (the Japanese picture here is the horned man)
Gfx_1E_4E00_ResultPic0_StarFace_Tune28::
    INCBIN "data/bank_1e/Gfx_1E_4E00_ResultPic0_StarFace_Tune28.2bpp" ; $4E00, 3584 bytes

; ================================================================================================================
; Gfx_1E_5C00_Mode17_State00_Init
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 48 tiles (768 bytes, INCBIN)
; Copied by: Mode17_State00_Init (to $9000, $0300 bytes)
; Shown on: mode $17 state $00 (COMPOSE - init)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode17_State00_Init (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: read in BGB
; in 19 replay(s) of the organic corpus, modes 17 (roms/jp_rev_a/experiments/l3_names/); C: the bytes changed but
; Mode17_State00_Init reads them in this build (coverage call site or ...
Gfx_1E_5C00_Mode17_State00_Init::
    INCBIN "data/bank_1e/Gfx_1E_5C00_Mode17_State00_Init.2bpp" ; $5C00, 768 bytes

; ================================================================================================================
; Gfx_1E_5F00_Mode17_State00_Init
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 88 tiles (1408 bytes, INCBIN)
; Copied by: Mode17_State00_Init (to $8a80, $0580 bytes)
; Shown on: mode $17 state $00 (COMPOSE - init)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode17_State00_Init (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: read in BGB
; in 19 replay(s) of the organic corpus, modes 17 (roms/jp_rev_a/experiments/l3_names/); C: the bytes changed but
; Mode17_State00_Init reads them in this build (coverage call site or ...
Gfx_1E_5F00_Mode17_State00_Init::
    INCBIN "data/bank_1e/Gfx_1E_5F00_Mode17_State00_Init.2bpp" ; $5F00, 1408 bytes

; ================================================================================================================
; Gfx_1E_6480_Mode17_State00_Init
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 3 tiles (48 bytes, INCBIN)
; Copied by: Mode17_State00_Init (to $8000, $0030 bytes)
; Shown on: mode $17 state $00 (COMPOSE - init)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode17_State00_Init (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: read in BGB
; in 19 replay(s) of the organic corpus, modes 17 (roms/jp_rev_a/experiments/l3_names/)
Gfx_1E_6480_Mode17_State00_Init::
    INCBIN "data/bank_1e/Gfx_1E_6480_Mode17_State00_Init.2bpp" ; $6480, 48 bytes

; ================================================================================================================
; Gfx_1E_64B0_Compose_DrawPhotoNumber_AlbumLetter
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 2 tiles (32 bytes, INCBIN)
; Shown on: mode $17 state $02 (COMPOSE - split cursor), mode $17 state $03 (COMPOSE - split pick1), mode $17
;     state $04 (COMPOSE - split pick2), mode $17 state $05 (COMPOSE - split pick3), mode $17 state $06 (COMPOSE -
;     split pick4), mode $17 state $0A (COMPOSE - fusion cursor) (+ 2 more)
; Address taken by: Compose_DrawPhotoNumber
; ================================================================================================================
; C: 2 tiles, the letters A and B (rendered): Compose_DrawPhotoNumber (06:569E) copies 16 bytes from $64B0 + (album 0
; / 1) x 16 to VRAM $8030 (the album letter in front of the photo number)
Gfx_1E_64B0_Compose_DrawPhotoNumber_AlbumLetter::
    INCBIN "data/bank_1e/Gfx_1E_64B0_Compose_DrawPhotoNumber_AlbumLetter.2bpp" ; $64B0, 32 bytes

; ================================================================================================================
; Gfx_1E_64D0_Compose_DrawPhotoNumber_Digits
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 10 tiles (160 bytes, INCBIN)
; Shown on: mode $17 state $02 (COMPOSE - split cursor), mode $17 state $03 (COMPOSE - split pick1), mode $17
;     state $04 (COMPOSE - split pick2), mode $17 state $05 (COMPOSE - split pick3), mode $17 state $06 (COMPOSE -
;     split pick4), mode $17 state $0A (COMPOSE - fusion cursor) (+ 2 more)
; Address taken by: Compose_DrawPhotoNumber
; ================================================================================================================
; C: 10 digit tiles 0-9 (rendered): Compose_DrawPhotoNumber copies 16 bytes from $64D0 + digit x 16 for the tens
; ($8050) and the units ($8060); 64D0-6570
Gfx_1E_64D0_Compose_DrawPhotoNumber_Digits::
    INCBIN "data/bank_1e/Gfx_1E_64D0_Compose_DrawPhotoNumber_Digits.2bpp" ; $64D0, 160 bytes

; ================================================================================================================
; Gfx_1E_6570_Mode17_State00_Init
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 1 tiles (16 bytes, INCBIN)
; Copied by: Mode17_State00_Init (to $80f0, $0010 bytes)
; Shown on: mode $17 state $00 (COMPOSE - init)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode17_State00_Init (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: read in BGB
; in 19 replay(s) of the organic corpus, modes 17 (roms/jp_rev_a/experiments/l3_names/)
Gfx_1E_6570_Mode17_State00_Init::
    INCBIN "data/bank_1e/Gfx_1E_6570_Mode17_State00_Init.2bpp" ; $6570, 16 bytes

; ================================================================================================================
; Gfx_1E_6580_Mode17_State00_Init
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 1 tiles (16 bytes, INCBIN)
; Copied by: Mode17_State00_Init (to $8040, $0010 bytes)
; Shown on: mode $17 state $00 (COMPOSE - init)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode17_State00_Init (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: read in BGB
; in 19 replay(s) of the organic corpus, modes 17 (roms/jp_rev_a/experiments/l3_names/)
Gfx_1E_6580_Mode17_State00_Init::
    INCBIN "data/bank_1e/Gfx_1E_6580_Mode17_State00_Init.2bpp" ; $6580, 16 bytes

; ================================================================================================================
; Gfx_1E_6590_Mode17_State00_Init_LowerHalves
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 9 tiles (144 bytes, INCBIN)
; Shown on: mode $17 state $00 (COMPOSE - init)
; Address taken by: Mode17_State00_Init
; ================================================================================================================
; C: 4 tiles (6590, 65A0, 65B0, 65C0) of which Mode17_State00_Init (06:4D3A-4D62) reads only the second 8 bytes (rows
; 4-7): 6598, 65A8, 65B8 and 65C8, because Mem_CopyFromBank (copy site 06:4D45) advances HL and DE by 8 and the loop
; then adds 8 again; the four 8-byte pieces go to $93C8, $93D8, $93E8 and ...
Gfx_1E_6590_Mode17_State00_Init_LowerHalves::
    INCBIN "data/bank_1e/Gfx_1E_6590_Mode17_State00_Init_LowerHalves.2bpp" ; $6590, 144 bytes

; ================================================================================================================
; Unused_TCRF_CannotCombineSamePicture_Gfx
; Game Boy Camera (international ROM), code not carried from the Japanese layer: TCRF unused graphic "cannot
; combine the same picture" (prohibition sign + the two lines of Japanese text): exact match of the TCRF image, 56
; of 56 tiles (the first two are blank, 1E:6600 / 6610), laid out 8 tiles wide; never on screen in any replay and
; never read in an organic run (README 16.24); C: the 848 bytes of the Japanese type row are equal here (the
; change is after the block); evidence I (2026-11-02): the name says it is unused / never loaded; that something
; is never used rests on the absence of evidence (the Japanese convention). (I)
; -- cross-references, generated from the code --
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: TCRF unused graphic "cannot combine the same picture" (prohibition sign + the two lines of Japanese text): exact
; match of the TCRF image, 56 of 56 tiles (the first two are blank, 1E:6600 / 6610), laid out 8 tiles wide; never on
; screen in any replay and never read in an organic run (README 16.24); ...
Unused_TCRF_CannotCombineSamePicture_Gfx::
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $fe, $fe, $fc, $fc, $f8, $f8
    db $ff, $ff, $ff, $ff, $ff, $ff, $f0, $f0, $80, $80, $00, $00, $03, $03, $1f, $1f
    db $ff, $ff, $ff, $ff, $ff, $ff, $1f, $1f, $03, $03, $00, $00, $80, $80, $f0, $f0
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $7f, $7f, $3f, $3f
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $f0, $f0, $e0, $e0, $c1, $c1, $83, $83, $87, $87, $0f, $0f, $0f, $0f, $1f, $1f
    db $7f, $7f, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $fc, $fc, $fe, $fe, $fc, $fc, $f8, $f8, $f0, $f0, $e0, $e0, $c1, $c1, $83, $83
    db $1f, $1f, $0f, $0f, $07, $07, $03, $03, $43, $43, $e1, $e1, $e1, $e1, $f1, $f1
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $fe, $fe, $fe, $fe, $fe, $fe, $fe, $fe, $fe, $fe, $fe, $fe, $fe, $fe, $ff, $ff
    db $1f, $1f, $1f, $1f, $3f, $3f, $3f, $3f, $3f, $3f, $1f, $1f, $1f, $1f, $1f, $1f
    db $ff, $ff, $fe, $fe, $fc, $fc, $f8, $f8, $f0, $f0, $e0, $e0, $c1, $c1, $83, $83
    db $07, $07, $0f, $0f, $1f, $1f, $3f, $3f, $7f, $7f, $ff, $ff, $ff, $ff, $ff, $ff
    db $f0, $f0, $f0, $f0, $f8, $f8, $f8, $f8, $f8, $f8, $f0, $f0, $f0, $f0, $f1, $f1
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $0f, $0f, $0e, $0e, $84, $84, $80, $80, $c0, $c0, $e0, $e0, $f0, $f0, $f8, $f8
    db $07, $07, $0f, $0f, $1f, $1f, $3f, $3f, $7f, $7f, $ff, $ff, $7f, $7f, $1f, $1f
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $fe, $fe, $fc, $fc, $f0, $f0
    db $e1, $e1, $e1, $e1, $c3, $c3, $83, $83, $07, $07, $0f, $0f, $1f, $1f, $3f, $3f
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $e0, $e0
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $3d, $3d
    db $fc, $fc, $fe, $fe, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $40, $40
    db $03, $03, $00, $00, $80, $80, $f0, $f0, $ff, $ff, $ff, $ff, $ff, $ff, $7b, $7b
    db $80, $80, $00, $00, $03, $03, $1f, $1f, $ff, $ff, $ff, $ff, $ff, $ff, $dd, $dd
    db $7f, $7f, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $f1, $f1
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $fa, $fa
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $ef, $ef, $e8, $e8, $ef, $ef, $e8, $e8, $e8, $e8, $ef, $ef, $ff, $ff, $ff, $ff
    db $b5, $b5, $b7, $b7, $b7, $b7, $b7, $b7, $b7, $b7, $b8, $b8, $ff, $ff, $ff, $ff
    db $57, $57, $f1, $f1, $f7, $f7, $f1, $f1, $60, $60, $fd, $fd, $ff, $ff, $af, $af
    db $60, $60, $fb, $fb, $f1, $f1, $f5, $f5, $40, $40, $ee, $ee, $ff, $ff, $ff, $ff
    db $d0, $d0, $dd, $dd, $dd, $dd, $d0, $d0, $55, $55, $d1, $d1, $ff, $ff, $ff, $ff
    db $ee, $ee, $d1, $d1, $ff, $ff, $e0, $e0, $ee, $ee, $e0, $e0, $ff, $ff, $ff, $ff
    db $c0, $c0, $5b, $5b, $da, $da, $c5, $c5, $d1, $d1, $d6, $d6, $ff, $ff, $ff, $ff
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $ff, $ff, $f8, $f8, $ff, $ff, $fe, $fe, $fe, $fe, $fe, $fe, $ff, $ff, $ff, $ff
    db $ae, $ae, $38, $38, $7e, $7e, $f8, $f8, $ff, $ff, $f7, $f7, $78, $78, $ff, $ff
    db $fd, $fd, $30, $30, $fd, $fd, $30, $30, $7d, $7d, $f0, $f0, $71, $71, $ff, $ff
    db $ed, $ed, $6d, $6d, $c0, $c0, $6d, $6d, $ed, $ed, $6f, $6f, $f0, $f0, $ff, $ff
    db $ef, $ef, $ef, $ef, $ef, $ef, $ef, $ef, $de, $de, $ce, $ce, $b1, $b1, $ff, $ff
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $df, $df, $af, $af, $df, $df, $ff, $ff

    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $01, $01, $01, $01, $01, $01, $fd, $fd, $fd, $fd, $fd, $fd, $00, $00, $00, $00
    db $c0, $c0, $c0, $c0, $c0, $c0, $ff, $ff, $ff, $ff, $ff, $ff, $00, $00, $00, $00
    db $ee, $ee, $ee, $ee, $ee, $ee, $ee, $ee, $ee, $ee, $ee, $ee, $00, $00, $00, $00
    db $e1, $e1, $e0, $e0, $e0, $e0, $e0, $e0, $e0, $e0, $e0, $e0, $00, $00, $00, $00
    db $f0, $f0, $f0, $f0, $70, $70, $70, $70, $70, $70, $70, $70

    ; padding
    ds $34, $00


; ================================================================================================================
; Gfx_1E_6A00_ResultPic1_WavyBrowFace_Tune29Totaka
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 224 tiles (3584 bytes, INCBIN)
; Listed in: ResultScreen_PictureTbl
; ================================================================================================================
; C: result / error picture 1 of ResultScreen_PictureTbl (09:739B); in this build a face with wavy lines drawn on the
; forehead, the second error face TCRF lists as changed (the Japanese picture here is the bald man)
Gfx_1E_6A00_ResultPic1_WavyBrowFace_Tune29Totaka::
    INCBIN "data/bank_1e/Gfx_1E_6A00_ResultPic1_WavyBrowFace_Tune29Totaka.2bpp" ; $6A00, 3584 bytes

; ================================================================================================================
; Gfx_1E_7800_SaveDialog_Substate3_ExitInit
; Game Boy Camera (international ROM), code not carried from the Japanese layer: Far pointer loaded by
; SaveDialog_Substate3_ExitInit (ld a,BANK; ld hl,ADDR; call banked copy/far call); length 1264 from the nearby ld
; bc.; C: the bytes changed but SaveDialog_Substate3_ExitInit reads them in this build (coverage call site or
; loader layer): the name says who loads the block, which holds.
; -- cross-references, generated from the code --
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: far pointer loaded by SaveDialog_Substate3_ExitInit (ld a,BANK; ld hl,ADDR; call banked copy/far call); length
; 1264 from the nearby ld bc. L3 pass 2026-10-26: read in BGB in 1 replay(s) of the organic corpus, modes 10
; (roms/jp_rev_a/experiments/l3_names/); C: the bytes changed but ...
Gfx_1E_7800_SaveDialog_Substate3_ExitInit::
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $ff, $ff, $ff, $ff, $ff, $e0, $e0, $e0, $e0, $e0, $ff, $ff, $ff, $ff, $ff, $ff
    db $80, $c0, $80, $c0, $c0, $00, $00, $00, $00, $00, $e0, $e0, $e0, $e1, $e1, $e1
    db $3e, $3e, $3e, $3e, $3e, $7f, $7f, $7f, $77, $f7, $e3, $f7, $e3, $e3, $c1, $e3
    db $03, $03, $03, $03, $03, $03, $03, $03, $03, $83, $83, $83, $83, $c3, $c3, $c3
    db $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80
    db $70, $70, $70, $70, $70, $70, $70, $70, $70, $70, $70, $70, $70, $70, $70, $70
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $ff, $ff, $ff, $ff, $ff, $ff, $e0, $e0, $e0, $e0, $e0, $ff
    db $00, $00, $00, $00, $e1, $e1, $e0, $e1, $e0, $e0, $00, $00, $00, $00, $00, $c0
    db $00, $00, $00, $00, $c1, $e3, $e3, $e3, $e3, $f7, $77, $f7, $7f, $7f, $3e, $7f
    db $00, $00, $00, $00, $c3, $c3, $83, $c3, $83, $83, $03, $83, $03, $03, $03, $03
    db $00, $00, $00, $00, $87, $87, $87, $87, $87, $87, $80, $80, $80, $80, $80, $80
    db $00, $00, $00, $00, $ff, $ff, $ff, $ff, $ff, $ff, $70, $70, $70, $70, $70, $70
    db $00, $00, $00, $00, $01, $03, $07, $07, $07, $0f, $0f, $0f, $0e, $0e, $0e, $0e
    db $00, $00, $00, $00, $f0, $f8, $fc, $fc, $fc, $fe, $1e, $1e, $0e, $0e, $1e, $0e
    db $00, $00, $00, $00, $00, $00, $00, $01, $01, $03, $01, $03, $03, $07, $03, $07
    db $00, $1f, $1f, $7f, $7b, $f1, $e0, $f1, $f5, $e4, $c4, $ee, $ee, $ce, $9f, $c0
    db $00, $00, $00, $c0, $c0, $e1, $e0, $f0, $f0, $f8, $70, $f8, $f8, $7c, $38, $7c
    db $00, $00, $00, $00, $80, $80, $40, $c1, $21, $63, $12, $36, $0c, $1c, $08, $18
    db $00, $00, $00, $00, $4f, $df, $88, $9f, $08, $18, $08, $18, $0f, $18, $0f, $1f
    db $00, $00, $00, $00, $f8, $f8, $00, $f9, $01, $03, $01, $03, $f1, $03, $f0, $f1
    db $00, $00, $00, $00, $7c, $fe, $82, $ff, $01, $03, $00, $00, $fc, $00, $fe, $fc
    db $00, $01, $01, $07, $07, $0f, $0c, $18, $1b, $38, $1b, $39, $3b, $79, $38, $78
    db $00, $f0, $f0, $fc, $fc, $fe, $0e, $0f, $f7, $07, $fb, $f3, $fb, $f3, $03, $07
    db $00, $00, $00, $00, $01, $03, $01, $03, $01, $83, $01, $83, $81, $c3, $81, $c3
    db $00, $00, $00, $00, $01, $03, $81, $83, $01, $c3, $41, $63, $71, $23, $19, $33
    db $00, $00, $00, $00, $01, $03, $02, $07, $04, $0c, $04, $0c, $04, $0c, $04, $0c
    db $00, $00, $00, $00, $f0, $f8, $08, $fc, $04, $0c, $04, $0c, $04, $0c, $04, $0c
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $03, $07, $03, $07, $01, $03, $01, $03, $00, $01, $00, $00, $00, $00, $00, $00
    db $c0, $80, $1f, $bf, $ff, $3f, $3f, $7f, $ff, $ff, $7f, $ff, $1f, $7f, $00, $1f
    db $78, $3c, $18, $bc, $f0, $98, $90, $d8, $e0, $f0, $c0, $e0, $00, $c0, $00, $00
    db $08, $18, $08, $18, $08, $18, $08, $18, $08, $18, $00, $00, $00, $00, $00, $00
    db $0f, $18, $08, $18, $08, $18, $08, $1f, $0f, $1f, $00, $00, $00, $00, $00, $00
    db $f0, $00, $00, $00, $02, $03, $01, $fb, $f8, $f9, $00, $00, $00, $00, $00, $00
    db $ff, $02, $01, $03, $01, $03, $02, $fe, $fc, $fc, $00, $00, $00, $00, $00, $00
    db $3b, $78, $3b, $79, $1b, $39, $1b, $38, $0c, $18, $07, $0f, $01, $07, $00, $01
    db $f9, $03, $fd, $f9, $fd, $f9, $f9, $03, $02, $07, $fc, $fe, $f0, $fc, $00, $f0
    db $81, $c3, $81, $c3, $01, $83, $01, $83, $01, $03, $00, $00, $00, $00, $00, $00
    db $09, $1b, $05, $0f, $05, $07, $03, $03, $01, $03, $00, $00, $00, $00, $00, $00
    db $04, $0c, $04, $0c, $04, $0c, $02, $07, $01, $03, $00, $00, $00, $00, $00, $00
    db $04, $0c, $04, $0c, $04, $0c, $08, $f8, $f0, $f0, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $ff, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff
    db $ff, $ff, $00, $f0, $00, $f0, $00, $f0, $00, $f0, $00, $f0, $00, $f0, $00, $f0
    db $ff, $ff, $00, $0f, $00, $0f, $00, $0f, $00, $0f, $00, $0f, $00, $0f, $00, $0f
    db $ff, $ff, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $c0, $00, $c0, $00, $ff, $00, $ff
    db $00, $f0, $00, $f0, $00, $f0, $00, $f0, $00, $70, $00, $70, $00, $f0, $00, $f0
    db $00, $0f, $00, $0f, $00, $0f, $00, $0e, $00, $0e, $00, $0f, $00, $0f, $00, $0f
    db $00, $ff, $00, $ff, $00, $ff, $00, $73, $00, $23, $00, $07, $00, $8f, $00, $07
    db $00, $ce, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ca, $00, $ca, $00, $ca
    db $00, $70, $00, $f0, $00, $f0, $00, $f0, $00, $f0, $00, $70, $00, $70, $00, $70
    db $00, $0f, $00, $0f, $00, $0f, $00, $0f, $00, $0f, $00, $0f, $00, $0f, $00, $0e
    db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $f3, $00, $f3, $00, $f3, $00, $03
    db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff
    db $00, $0f, $00, $0f, $00, $0f, $00, $0f, $00, $0f, $00, $0f, $00, $0f, $00, $0f
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $3c, $7e, $78, $fc, $e0, $f0, $e0, $e0, $00, $00, $e0, $e0, $e0, $e0, $e0, $e0
    db $00, $cf, $00, $cf, $00, $cf, $00, $c0, $00, $c0, $00, $cf, $00, $cf, $00, $cf
    db $00, $f0, $00, $f0, $00, $f0, $00, $70, $00, $70, $00, $f0, $00, $f0, $00, $f0
    db $00, $0e, $00, $0e, $00, $0e, $00, $0e, $00, $0e, $00, $0e, $00, $0e, $00, $0f
    db $00, $03, $00, $03, $00, $53, $00, $53, $00, $53, $00, $53, $00, $53, $00, $ff
    db $00, $ff, $00, $ff, $00, $ce, $00, $c4, $00, $e0, $00, $f1, $00, $e0, $00, $c4
    db $00, $f0, $00, $f0, $00, $70, $00, $70, $00, $f0, $00, $f0, $00, $f0, $00, $70
    db $00, $0e, $00, $0e, $00, $0f, $00, $0f, $00, $0f, $00, $0f, $00, $0e, $00, $0e
    db $00, $23, $00, $73, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $03, $00, $03
    db $00, $ca, $00, $ca, $00, $c0, $00, $c0, $00, $ff, $00, $ff, $00, $ff, $00, $ff
    db $00, $70, $00, $70, $00, $70, $00, $70, $00, $f0, $00, $f0, $00, $f0, $00, $f0
    db $00, $0e, $00, $0f, $00, $0f, $00, $0f, $00, $0f, $00, $0f, $00, $0f, $00, $0f
    db $00, $03, $00, $f3, $00, $f3, $00, $f3, $00, $ff, $00, $ff, $00, $ff, $00, $ff
    db $00, $f0, $00, $f0, $00, $f0, $00, $f0, $00, $f0, $00, $f0, $00, $f0, $00, $f0

    ; padding
    ds $20, $00


; ================================================================================================================
; Gfx_1E_7CF0_ResultScreen_Substate0_Init
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 1 tiles (16 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: the blocks on both sides are T_UI (layout kinds) and the reader is ResultScreen_Substate0_Init: taken as part of
; the same asset; not seen in the BGB menu walk; L3 shared: read here by ResultScreen_Substate0_Init (16); the name
; gives one consumer (read sites of the interrupt-safe coverage replay, ...
Gfx_1E_7CF0_ResultScreen_Substate0_Init::
    INCBIN "data/bank_1e/Gfx_1E_7CF0_ResultScreen_Substate0_Init.2bpp" ; $7CF0, 16 bytes

; ================================================================================================================
; Gfx_1E_7D00_Unref
; Game Boy Camera (international ROM), code not carried from the Japanese layer: Tile data with no direct pointer
; in the code (unreferenced); classified from its content - see sym_unconclusive. Owner (review page, 2026-10-13):
; graphic, by eye.; evidence I (2026-11-02): the name says it is unused / never loaded; that something is never
; used rests on the absence of evidence (the Japanese convention). (I)
; -- cross-references, generated from the code --
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: tile data with no direct pointer in the code (unreferenced); classified from its content - see sym_unconclusive.
; Owner (review page, 2026-10-13): graphic, by eye.; evidence I (2026-11-02): the name says it is unused / never
; loaded; that something is never used rests on the absence of evidence (the ...
Gfx_1E_7D00_Unref::
    db $00, $00, $00, $00, $00, $00, $00, $01, $00, $02, $00, $02, $00, $04, $00, $04
    db $00, $1f, $00, $60, $04, $8e, $1f, $0e, $0a, $1b, $3b, $11, $11, $31, $60, $3f
    db $00, $00, $00, $c0, $00, $20, $00, $10, $00, $08, $80, $08, $00, $84, $c0, $84
    db $00, $04, $00, $04, $00, $02, $00, $02, $00, $01, $00, $00, $00, $00, $00, $00
    db $3f, $7f, $e0, $40, $00, $c0, $c0, $80, $00, $00, $00, $80, $00, $60, $00, $1f
    db $80, $c4, $e0, $44, $00, $68, $60, $28, $00, $10, $00, $20, $00, $c0, $00, $00
    db $00, $01, $00, $06, $00, $08, $03, $17, $04, $27, $04, $26, $04, $46, $07, $47
    db $00, $f0, $00, $0c, $00, $02, $f0, $f1, $08, $f8, $04, $0c, $04, $0c, $fc, $f8
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $80, $00, $80, $00, $40, $00, $40
    db $04, $47, $04, $46, $04, $26, $04, $27, $03, $17, $00, $08, $00, $06, $00, $01
    db $06, $fc, $02, $06, $02, $06, $06, $fc, $fc, $f9, $00, $02, $00, $0c, $00, $f0
    db $00, $40, $00, $40, $00, $80, $00, $80

    ; padding
    ds $48, $00


; ================================================================================================================
; Map_1E_7E00_PhotoPicker_PageTransitionPrev
; -- cross-references, generated from the code --
; Data: tile map, 16 rows of 32 (512 bytes, INCBIN)
; Copied by: LinkPick_PageTurnNext (to $9840, $0200 bytes), LinkPick_PageTurnPrev (to $9840, $0200 bytes),
;     PhotoPicker_PageTransitionNext (to $9840, $0200 bytes), PhotoPicker_PageTransitionPrev (to $9840, $0200
;     bytes)
; Shown on: mode $0F state $02 (Delete which photo? - browse), mode $0F state $03 (Delete which photo? -
;     selected), mode $0F state $0C (Delete which photo? - copy browse)
; ================================================================================================================
; C: far pointer loaded by PhotoPicker_PageTransitionNext, PhotoPicker_PageTransitionPrev, LinkPick_PageTurnNext,
; LinkPick_PageTurnPrev (ld a,BANK; ld hl,ADDR; call banked copy/far call); length 512 from the nearby ld bc. L3 pass
; 2026-10-26: read in BGB in 31 replay(s) of the organic corpus, modes 0F 11 ...
Map_1E_7E00_PhotoPicker_PageTransitionPrev::
    INCBIN "data/bank_1e/Map_1E_7E00_PhotoPicker_PageTransitionPrev.tilemap" ; $7E00, 512 bytes
