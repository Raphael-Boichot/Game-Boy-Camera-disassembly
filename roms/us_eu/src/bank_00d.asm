; Game Boy Camera (USA, Europe), bank $0D. Written by tools/make_source.py from roms/us_eu/gbcam_us.sym and the tables of
; roms/us_eu/disasm/ (mgbdis + tools/sym_fix.py). The comment of a label is its tag (C / I / ?) and note; `; $XXXX` is the ROM address.


SECTION "ROM Bank $00d", ROMX[$4000], BANK[$d]


; ================================================================================================================
; Gfx_0D_4000_Mode16_State00_Init
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 128 tiles (2048 bytes, INCBIN)
; Copied by: Mode16_State00_Init (to $9000, $0800 bytes), Mode16_State01_Redraw (to $9000, $0800 bytes)
; Shown on: mode $16 state $00 (SHUTTERBUG menu - init), mode $16 state $01 (SHUTTERBUG menu - redraw)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode16_State00_Init, Mode16_State01_Redraw (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass:
; read in BGB in 13 replay(s) of the organic corpus, modes 16 (roms/jp_rev_a/experiments/l3_names/); L3 same: the
; readers here (Mode16_State00_Init, Mode16_State01_Redraw) are the readers ...
Gfx_0D_4000_Mode16_State00_Init::
    INCBIN "data/bank_0d/Gfx_0D_4000_Mode16_State00_Init.2bpp" ; $4000, 2048 bytes

; ================================================================================================================
; Gfx_0D_4800_Mode16_State00_Init
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 128 tiles (2048 bytes, INCBIN)
; Copied by: Mode16_State00_Init (to $8800, $0800 bytes), Mode16_State01_Redraw (to $8800, $0800 bytes)
; Shown on: mode $16 state $00 (SHUTTERBUG menu - init), mode $16 state $01 (SHUTTERBUG menu - redraw)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode16_State00_Init, Mode16_State01_Redraw (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass:
; read in BGB in 13 replay(s) of the organic corpus, modes 16 (roms/jp_rev_a/experiments/l3_names/); L3 same: the
; readers here (Mode16_State00_Init, Mode16_State01_Redraw) are the readers ...
Gfx_0D_4800_Mode16_State00_Init::
    INCBIN "data/bank_0d/Gfx_0D_4800_Mode16_State00_Init.2bpp" ; $4800, 2048 bytes

; ================================================================================================================
; Gfx_0D_5000_Mode16_State00_Init
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 48 tiles (768 bytes, INCBIN)
; Copied by: Mode16_State00_Init (to $8000, $0300 bytes), Mode16_State01_Redraw (to $8000, $0300 bytes)
; Shown on: mode $16 state $00 (SHUTTERBUG menu - init), mode $16 state $01 (SHUTTERBUG menu - redraw)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode16_State00_Init, Mode16_State01_Redraw (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass:
; read in BGB in 13 replay(s) of the organic corpus, modes 16 (roms/jp_rev_a/experiments/l3_names/); L3 same: the
; readers here (Mode16_State00_Init, Mode16_State01_Redraw) are the readers ...
Gfx_0D_5000_Mode16_State00_Init::
    INCBIN "data/bank_0d/Gfx_0D_5000_Mode16_State00_Init.2bpp" ; $5000, 768 bytes

; ================================================================================================================
; Gfx_0D_5300_Strip06_4B06
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 40 tiles (640 bytes, INCBIN)
; Listed in: Mode16_PageTilesSrcTbl
; ================================================================================================================
; C: entry 3 of the {lo,hi,bank} table 06:4B17, 640 bytes each (constant pitch); C: entry 3 of this build's table
; points here
Gfx_0D_5300_Strip06_4B06::
    INCBIN "data/bank_0d/Gfx_0D_5300_Strip06_4B06.2bpp" ; $5300, 640 bytes

; ================================================================================================================
; Gfx_0D_5580_Strip06_4B06
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 40 tiles (640 bytes, INCBIN)
; Listed in: Mode16_PageTilesSrcTbl
; ================================================================================================================
; C: entry 2 of the {lo,hi,bank} table 06:4B17, 640 bytes each (constant pitch); C: entry 2 of this build's table
; points here
Gfx_0D_5580_Strip06_4B06::
    INCBIN "data/bank_0d/Gfx_0D_5580_Strip06_4B06.2bpp" ; $5580, 640 bytes

; ================================================================================================================
; Gfx_0D_5800_Strip06_4B06
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 40 tiles (640 bytes, INCBIN)
; Listed in: Mode16_PageTilesSrcTbl
; ================================================================================================================
; C: entry 1 of the {lo,hi,bank} table 06:4B17, 640 bytes each (constant pitch); C: entry 1 of this build's table
; points here
Gfx_0D_5800_Strip06_4B06::
    INCBIN "data/bank_0d/Gfx_0D_5800_Strip06_4B06.2bpp" ; $5800, 640 bytes

; ================================================================================================================
; Gfx_0D_5A80_Strip06_4B06
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 40 tiles (640 bytes, INCBIN)
; Listed in: Mode16_PageTilesSrcTbl
; ================================================================================================================
; C: entry 0 of the {lo,hi,bank} table 06:4B17, 640 bytes each (constant pitch); C: entry 0 of this build's table
; points here
Gfx_0D_5A80_Strip06_4B06::
    INCBIN "data/bank_0d/Gfx_0D_5A80_Strip06_4B06.2bpp" ; $5A80, 640 bytes

; ================================================================================================================
; Gfx_0D_5D00_MsgStrip
; Game Boy Camera (international ROM), code not carried from the Japanese layer: Entry 13 of the {lo,hi,bank}
; table 04:4493, 640 bytes each (constant pitch); C: entry 13 of this build's table points here.
; -- cross-references, generated from the code --
; Listed in: LinkPick_LoadMessageStrip_Gfx4F67, PhotoPicker_MessageStripTbl, ResultScreen_MessageTbl
; ================================================================================================================
; C: entry 13 of the {lo,hi,bank} table 04:4493, 640 bytes each (constant pitch); C: entry 13 of this build's table
; points here
Gfx_0D_5D00_MsgStrip::
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $fe, $fc, $fe, $fc, $fe, $fc
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $fe, $ff, $9e, $1c, $5d, $08, $eb, $c9
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $7f, $ff, $3f, $7f, $bf, $3f, $1f, $bf
    db $ff, $ff, $ff, $ff, $f7, $ef, $e7, $ef, $e7, $ef, $ee, $e1, $e1, $e0, $e4, $ee
    db $ff, $ff, $ff, $ff, $ff, $cf, $ef, $cf, $ef, $cf, $ee, $ce, $ef, $ce, $6e, $cf
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $3f, $ff, $3d, $18, $dc, $18, $cd, $19
    db $ff, $ff, $ff, $ff, $f7, $f3, $f7, $f3, $f7, $f3, $36, $32, $b6, $10, $d5, $90
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $7e, $7e, $fe, $ff, $ff
    db $ff, $ff, $ff, $ff, $ff, $9f, $9f, $1f, $5f, $3f, $7b, $12, $1a, $10, $79, $30
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $f3, $ff, $e3, $61, $fd, $61, $ec, $f1
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ed, $ff, $a9, $80, $96, $80, $b2, $96
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $f3, $ff, $f3, $e1, $4c, $e1, $60, $cd
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $87, $c7, $bb, $83, $af, $9f
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $fe, $fc, $fe, $fc, $fe, $fc, $fe, $fc, $ff, $fc, $ff, $ff, $ff, $ff, $ff, $ff
    db $eb, $c9, $eb, $c9, $eb, $c9, $ed, $c8, $fa, $cc, $ff, $ff, $ff, $ff, $ff, $ff
    db $1f, $bf, $1f, $bf, $1f, $bf, $5f, $3f, $bf, $7f, $ff, $ff, $ff, $ff, $ff, $ff
    db $ec, $ee, $cc, $ee, $c0, $ec, $c0, $e1, $fd, $e3, $ff, $ff, $ff, $ff, $ff, $ff
    db $6c, $ce, $6d, $cc, $ed, $cc, $ee, $cc, $ed, $ce, $ff, $ff, $ff, $ff, $ff, $ff
    db $0d, $19, $8d, $d9, $4d, $99, $1d, $19, $bf, $59, $ff, $ff, $ff, $ff, $ff, $ff
    db $d2, $91, $d1, $90, $d4, $92, $d3, $96, $f2, $97, $ff, $ff, $ff, $ff, $ff, $ff
    db $ff, $ff, $ff, $ff, $ff, $7f, $7f, $7f, $7f, $7f, $ff, $ff, $ff, $ff, $ff, $ff
    db $7b, $31, $7b, $33, $7b, $33, $7b, $33, $bb, $73, $ff, $ff, $ff, $ff, $ff, $ff
    db $c0, $e1, $d8, $cd, $d4, $c9, $e1, $c1, $db, $e5, $ff, $ff, $ff, $ff, $ff, $ff
    db $b2, $96, $b2, $96, $b2, $96, $b2, $96, $fb, $96, $ff, $ff, $ff, $ff, $ff, $ff
    db $61, $c1, $6d, $cf, $40, $ed, $73, $e1, $6d, $f3, $ff, $ff, $ff, $ff, $ff, $ff
    db $83, $c7, $e7, $f3, $cb, $b3, $b6, $82, $ce, $c6, $ff, $ff, $ff, $ff, $ff, $ff
    db $ff, $ff, $ff, $ff, $ff, $ff, $7f, $7f, $7f, $7f, $ff, $ff, $ff, $ff, $ff, $ff
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff

    ; padding
    ds $30, $00

    db $20
    db $20

    ; padding
    ds $4e, $00


; ================================================================================================================
; Gfx_0D_6000_Icon06_46E6
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 16 tiles (256 bytes, INCBIN)
; Shown on: mode $16 state $00 (SHUTTERBUG menu - init), mode $16 state $01 (SHUTTERBUG menu - redraw), mode $16
;     state $03 (SHUTTERBUG menu - trick lenses menu)
; Listed in: Mode16_TrickLensIconSrcTbl
; ================================================================================================================
; C: entry 0 of the {lo,hi,bank} table 06:46EF, 256 bytes each (constant pitch)
Gfx_0D_6000_Icon06_46E6::
    INCBIN "data/bank_0d/Gfx_0D_6000_Icon06_46E6.2bpp" ; $6000, 256 bytes

; ================================================================================================================
; Gfx_0D_6100_Icon06_46E6
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 16 tiles (256 bytes, INCBIN)
; Shown on: mode $16 state $00 (SHUTTERBUG menu - init), mode $16 state $01 (SHUTTERBUG menu - redraw), mode $16
;     state $03 (SHUTTERBUG menu - trick lenses menu)
; Listed in: Mode16_TrickLensIconSrcTbl
; ================================================================================================================
; C: entry 1 of the {lo,hi,bank} table 06:46EF, 256 bytes each (constant pitch)
Gfx_0D_6100_Icon06_46E6::
    INCBIN "data/bank_0d/Gfx_0D_6100_Icon06_46E6.2bpp" ; $6100, 256 bytes

; ================================================================================================================
; Gfx_0D_6200_Icon06_46E6
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 16 tiles (256 bytes, INCBIN)
; Shown on: mode $16 state $00 (SHUTTERBUG menu - init), mode $16 state $01 (SHUTTERBUG menu - redraw), mode $16
;     state $03 (SHUTTERBUG menu - trick lenses menu)
; Listed in: Mode16_TrickLensIconSrcTbl
; ================================================================================================================
; C: entry 3 of the {lo,hi,bank} table 06:46EF, 256 bytes each (constant pitch)
Gfx_0D_6200_Icon06_46E6::
    INCBIN "data/bank_0d/Gfx_0D_6200_Icon06_46E6.2bpp" ; $6200, 256 bytes

; ================================================================================================================
; Gfx_0D_6300_Icon06_46E6
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 16 tiles (256 bytes, INCBIN)
; Shown on: mode $16 state $00 (SHUTTERBUG menu - init), mode $16 state $01 (SHUTTERBUG menu - redraw), mode $16
;     state $03 (SHUTTERBUG menu - trick lenses menu)
; Listed in: Mode16_TrickLensIconSrcTbl
; ================================================================================================================
; C: entry 2 of the {lo,hi,bank} table 06:46EF, 256 bytes each (constant pitch)
Gfx_0D_6300_Icon06_46E6::
    INCBIN "data/bank_0d/Gfx_0D_6300_Icon06_46E6.2bpp" ; $6300, 256 bytes

; ================================================================================================================
; Gfx_0D_6400_Icon06_46E6
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 16 tiles (256 bytes, INCBIN)
; Shown on: mode $16 state $00 (SHUTTERBUG menu - init), mode $16 state $01 (SHUTTERBUG menu - redraw), mode $16
;     state $03 (SHUTTERBUG menu - trick lenses menu)
; Listed in: Mode16_TrickLensIconSrcTbl
; ================================================================================================================
; C: entry 4 of the {lo,hi,bank} table 06:46EF, 256 bytes each (constant pitch)
Gfx_0D_6400_Icon06_46E6::
    INCBIN "data/bank_0d/Gfx_0D_6400_Icon06_46E6.2bpp" ; $6400, 256 bytes

; ================================================================================================================
; Gfx_0D_6500_Icon06_46E6
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 16 tiles (256 bytes, INCBIN)
; Shown on: mode $16 state $00 (SHUTTERBUG menu - init), mode $16 state $01 (SHUTTERBUG menu - redraw), mode $16
;     state $03 (SHUTTERBUG menu - trick lenses menu)
; Listed in: Mode16_TrickLensIconSrcTbl
; ================================================================================================================
; C: entry 5 of the {lo,hi,bank} table 06:46EF, 256 bytes each (constant pitch)
Gfx_0D_6500_Icon06_46E6::
    INCBIN "data/bank_0d/Gfx_0D_6500_Icon06_46E6.2bpp" ; $6500, 256 bytes

; ================================================================================================================
; Gfx_0D_6600_Icon06_46E6
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 16 tiles (256 bytes, INCBIN)
; Shown on: mode $16 state $00 (SHUTTERBUG menu - init), mode $16 state $01 (SHUTTERBUG menu - redraw), mode $16
;     state $03 (SHUTTERBUG menu - trick lenses menu)
; Listed in: Mode16_TrickLensIconSrcTbl
; ================================================================================================================
; C: entry 6 of the {lo,hi,bank} table 06:46EF, 256 bytes each (constant pitch)
Gfx_0D_6600_Icon06_46E6::
    INCBIN "data/bank_0d/Gfx_0D_6600_Icon06_46E6.2bpp" ; $6600, 256 bytes

; ================================================================================================================
; Gfx_0D_6700_Icon06_46E6
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 16 tiles (256 bytes, INCBIN)
; Shown on: mode $16 state $00 (SHUTTERBUG menu - init), mode $16 state $01 (SHUTTERBUG menu - redraw), mode $16
;     state $03 (SHUTTERBUG menu - trick lenses menu)
; Listed in: Mode16_TrickLensIconSrcTbl
; ================================================================================================================
; C: entry 7 of the {lo,hi,bank} table 06:46EF, 256 bytes each (constant pitch)
Gfx_0D_6700_Icon06_46E6::
    INCBIN "data/bank_0d/Gfx_0D_6700_Icon06_46E6.2bpp" ; $6700, 256 bytes

; ================================================================================================================
; Gfx_0D_6800_Icon06_46E6
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 16 tiles (256 bytes, INCBIN)
; Shown on: mode $16 state $00 (SHUTTERBUG menu - init), mode $16 state $01 (SHUTTERBUG menu - redraw), mode $16
;     state $03 (SHUTTERBUG menu - trick lenses menu)
; Listed in: Mode16_TrickLensIconSrcTbl
; ================================================================================================================
; C: entry 8 of the {lo,hi,bank} table 06:46EF, 256 bytes each (constant pitch)
Gfx_0D_6800_Icon06_46E6::
    INCBIN "data/bank_0d/Gfx_0D_6800_Icon06_46E6.2bpp" ; $6800, 256 bytes

; ================================================================================================================
; Gfx_0D_6900_Icon06_4786
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 16 tiles (256 bytes, INCBIN)
; Shown on: mode $16 state $00 (SHUTTERBUG menu - init), mode $16 state $01 (SHUTTERBUG menu - redraw), mode $16
;     state $04 (SHUTTERBUG menu - montage menu)
; Listed in: Mode16_MontageIconSrcTbl
; ================================================================================================================
; C: entry 0 of the {lo,hi,bank} table 06:478F, 256 bytes each (constant pitch)
Gfx_0D_6900_Icon06_4786::
    INCBIN "data/bank_0d/Gfx_0D_6900_Icon06_4786.2bpp" ; $6900, 256 bytes

; ================================================================================================================
; Gfx_0D_6A00_Icon06_4786
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 16 tiles (256 bytes, INCBIN)
; Shown on: mode $16 state $00 (SHUTTERBUG menu - init), mode $16 state $01 (SHUTTERBUG menu - redraw), mode $16
;     state $04 (SHUTTERBUG menu - montage menu)
; Listed in: Mode16_MontageIconSrcTbl
; ================================================================================================================
; C: entry 1 of the {lo,hi,bank} table 06:478F, 256 bytes each (constant pitch)
Gfx_0D_6A00_Icon06_4786::
    INCBIN "data/bank_0d/Gfx_0D_6A00_Icon06_4786.2bpp" ; $6A00, 256 bytes

; ================================================================================================================
; Gfx_0D_6B00_Icon06_4786
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 16 tiles (256 bytes, INCBIN)
; Shown on: mode $16 state $00 (SHUTTERBUG menu - init), mode $16 state $01 (SHUTTERBUG menu - redraw), mode $16
;     state $04 (SHUTTERBUG menu - montage menu)
; Listed in: Mode16_MontageIconSrcTbl
; ================================================================================================================
; C: entry 2 of the {lo,hi,bank} table 06:478F, 256 bytes each (constant pitch)
Gfx_0D_6B00_Icon06_4786::
    INCBIN "data/bank_0d/Gfx_0D_6B00_Icon06_4786.2bpp" ; $6B00, 256 bytes

; ================================================================================================================
; Gfx_0D_6C00_Icon06_4786
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 16 tiles (256 bytes, INCBIN)
; Shown on: mode $16 state $00 (SHUTTERBUG menu - init), mode $16 state $01 (SHUTTERBUG menu - redraw), mode $16
;     state $04 (SHUTTERBUG menu - montage menu)
; Listed in: Mode16_MontageIconSrcTbl
; ================================================================================================================
; C: entry 3 of the {lo,hi,bank} table 06:478F, 256 bytes each (constant pitch)
Gfx_0D_6C00_Icon06_4786::
    INCBIN "data/bank_0d/Gfx_0D_6C00_Icon06_4786.2bpp" ; $6C00, 256 bytes

; ================================================================================================================
; Gfx_0D_6D00_Icon06_4786
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 16 tiles (256 bytes, INCBIN)
; Shown on: mode $16 state $00 (SHUTTERBUG menu - init), mode $16 state $01 (SHUTTERBUG menu - redraw), mode $16
;     state $04 (SHUTTERBUG menu - montage menu)
; Listed in: Mode16_MontageIconSrcTbl
; ================================================================================================================
; C: entry 4 of the {lo,hi,bank} table 06:478F, 256 bytes each (constant pitch)
Gfx_0D_6D00_Icon06_4786::
    INCBIN "data/bank_0d/Gfx_0D_6D00_Icon06_4786.2bpp" ; $6D00, 256 bytes

; ================================================================================================================
; Gfx_0D_6E00_Icon06_4786
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 16 tiles (256 bytes, INCBIN)
; Shown on: mode $16 state $00 (SHUTTERBUG menu - init), mode $16 state $01 (SHUTTERBUG menu - redraw), mode $16
;     state $04 (SHUTTERBUG menu - montage menu)
; Listed in: Mode16_MontageIconSrcTbl
; ================================================================================================================
; C: entry 5 of the {lo,hi,bank} table 06:478F, 256 bytes each (constant pitch); C: entry 5 of this build's table
; points here
Gfx_0D_6E00_Icon06_4786::
    INCBIN "data/bank_0d/Gfx_0D_6E00_Icon06_4786.2bpp" ; $6E00, 256 bytes

; ================================================================================================================
; Gfx_0D_6F00_Icon06_4786
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 16 tiles (256 bytes, INCBIN)
; Shown on: mode $16 state $00 (SHUTTERBUG menu - init), mode $16 state $01 (SHUTTERBUG menu - redraw), mode $16
;     state $04 (SHUTTERBUG menu - montage menu)
; Listed in: Mode16_MontageIconSrcTbl
; ================================================================================================================
; C: entry 6 of the {lo,hi,bank} table 06:478F, 256 bytes each (constant pitch)
Gfx_0D_6F00_Icon06_4786::
    INCBIN "data/bank_0d/Gfx_0D_6F00_Icon06_4786.2bpp" ; $6F00, 256 bytes

; ================================================================================================================
; Unused_TCRF_MagicBankTile_Gfx
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 80 tiles (1280 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: byte-equal to the Japanese block; one 8 x 8 dither tile (colour 1 with two 2 x 2 holes) repeated 80 times over
; 7000-74FF, the second run 7800-78FF repeats it 16 times; the TCRF "Unused Magic Bank Tile" picture is this tile at
; 2x, pixel-exact after a palette fold ...
Unused_TCRF_MagicBankTile_Gfx::
    INCBIN "data/bank_0d/Unused_TCRF_MagicBankTile_Gfx.2bpp" ; $7000, 1280 bytes

; ================================================================================================================
; Unused_Gfx_0D_7500_CrossTiles
; -- cross-references, generated from the code --
; Data: binary (352 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: byte-equal to the Japanese block; 22 copies of one 8 x 8 cross tile (an X of colour 3, 7500-765F; 8 more copies
; sit at 76E0-76FF and 7700-775F, between the rows of the kanji strip); not in TCRF; no loader in either ROM, no
; organic read; owner 2026-12-20 (names review, group 4): the TCRF picture is ...
Unused_Gfx_0D_7500_CrossTiles::
    INCBIN "data/bank_0d/Unused_Gfx_0D_7500_CrossTiles.bin" ; $7500, 352 bytes

; ================================================================================================================
; Unused_TCRF_KanjiMiddleBeforeAfterHave_Gfx
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 24 tiles (384 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: TCRF unused graphic: the four kanji 中 前 後 持 as one strip of 16 tiles; pixel match against the TCRF image (15 of
; 16 unique); never on screen (README 16.24); L3 unref: no routine of this build names it; evidence I: the Japanese
; label Unused_TCRF_KanjiMiddleBeforeAfterHave_Gfx (0D:7660) is I; that ...
Unused_TCRF_KanjiMiddleBeforeAfterHave_Gfx::
    INCBIN "data/bank_0d/Unused_TCRF_KanjiMiddleBeforeAfterHave_Gfx.2bpp" ; $7660, 384 bytes

; ================================================================================================================
; Gfx_0D_77E0_FillPatternTiles_Cont
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 2 tiles (32 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: byte-equal to the Japanese block; two tiles (a corner piece and a diagonal piece) between the kanji strip and the
; second run of the magic-bank tile at 7800; no loader in either ROM, no organic read
Gfx_0D_77E0_FillPatternTiles_Cont::
    INCBIN "data/bank_0d/Gfx_0D_77E0_FillPatternTiles_Cont.2bpp" ; $77E0, 32 bytes

; ================================================================================================================
; Unused_TCRF_MagicBankTile_Gfx_Part7800
; -- cross-references, generated from the code --
; Data: binary (256 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: byte-equal to the Japanese block; the second run of Unused_TCRF_MagicBankTile_Gfx: the same dither tile 16 times
; (7800-78FF); owner 2026-12-20 (names review, group 4): the TCRF picture is this tile, and the cross tile is not in
; TCRF: C
Unused_TCRF_MagicBankTile_Gfx_Part7800::
    INCBIN "data/bank_0d/Unused_TCRF_MagicBankTile_Gfx_Part7800.bin" ; $7800, 256 bytes

; ================================================================================================================
; Gfx_0D_7900_Mode0F_State05_ConfirmInit
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 112 tiles (1792 bytes, INCBIN)
; Copied by: Mode0F_State05_ConfirmInit (to $8900, $0700 bytes)
; Shown on: mode $0F state $05 (Delete which photo? - confirm init)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode0F_State05_ConfirmInit (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass: read in BGB in
; 33 replay(s) of the organic corpus, modes 0F (roms/jp_rev_a/experiments/l3_names/)
Gfx_0D_7900_Mode0F_State05_ConfirmInit::
    INCBIN "data/bank_0d/Gfx_0D_7900_Mode0F_State05_ConfirmInit.2bpp" ; $7900, 1792 bytes
