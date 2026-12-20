; Pocket Camera (Japan) (Rev A), bank $0D. Written by tools/make_source.py from roms/jp_rev_a/pocketcamera_jp.sym and the tables of
; roms/jp_rev_a/disasm/ (mgbdis + tools/sym_fix.py). The comment of a label is its tag (C / I / ?) and note; `; $XXXX` is the ROM address.


SECTION "ROM Bank $00d", ROMX[$4000], BANK[$d]


; ================================================================================================================
; Gfx_0D_4000_Mode16_State00_Init
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 128 tiles (2048 bytes, INCBIN)
; Copied by: Mode16_State00_Init (to $9000, $0800 bytes), Mode16_State01_Redraw (to $9000, $0800 bytes)
; Shown on: mode $16 state $00 (SHUTTERBUG menu - init), mode $16 state $01 (SHUTTERBUG menu - redraw)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode16_State00_Init, Mode16_State01_Redraw (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass:
; read in BGB in 13 replay(s) of the organic corpus, modes 16 (roms/jp_rev_a/experiments/l3_names/)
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
; read in BGB in 13 replay(s) of the organic corpus, modes 16 (roms/jp_rev_a/experiments/l3_names/)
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
; read in BGB in 13 replay(s) of the organic corpus, modes 16 (roms/jp_rev_a/experiments/l3_names/)
Gfx_0D_5000_Mode16_State00_Init::
    INCBIN "data/bank_0d/Gfx_0D_5000_Mode16_State00_Init.2bpp" ; $5000, 768 bytes

; ================================================================================================================
; Gfx_0D_5300_Strip06_4B17
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 40 tiles (640 bytes, INCBIN)
; Shown on: mode $16 state $00 (SHUTTERBUG menu - init), mode $16 state $01 (SHUTTERBUG menu - redraw), mode $16
;     state $02 (SHUTTERBUG menu - main menu)
; Listed in: Mode16_PageTilesSrcTbl
; ================================================================================================================
; C: entry 3 of the {lo,hi,bank} table 06:4B17, 640 bytes each (constant pitch)
Gfx_0D_5300_Strip06_4B17::
    INCBIN "data/bank_0d/Gfx_0D_5300_Strip06_4B17.2bpp" ; $5300, 640 bytes

; ================================================================================================================
; Gfx_0D_5580_Strip06_4B17
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 40 tiles (640 bytes, INCBIN)
; Shown on: mode $16 state $00 (SHUTTERBUG menu - init), mode $16 state $01 (SHUTTERBUG menu - redraw), mode $16
;     state $02 (SHUTTERBUG menu - main menu)
; Listed in: Mode16_PageTilesSrcTbl
; ================================================================================================================
; C: entry 2 of the {lo,hi,bank} table 06:4B17, 640 bytes each (constant pitch)
Gfx_0D_5580_Strip06_4B17::
    INCBIN "data/bank_0d/Gfx_0D_5580_Strip06_4B17.2bpp" ; $5580, 640 bytes

; ================================================================================================================
; Gfx_0D_5800_Strip06_4B17
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 40 tiles (640 bytes, INCBIN)
; Shown on: mode $16 state $00 (SHUTTERBUG menu - init), mode $16 state $01 (SHUTTERBUG menu - redraw), mode $16
;     state $02 (SHUTTERBUG menu - main menu)
; Listed in: Mode16_PageTilesSrcTbl
; ================================================================================================================
; C: entry 1 of the {lo,hi,bank} table 06:4B17, 640 bytes each (constant pitch)
Gfx_0D_5800_Strip06_4B17::
    INCBIN "data/bank_0d/Gfx_0D_5800_Strip06_4B17.2bpp" ; $5800, 640 bytes

; ================================================================================================================
; Gfx_0D_5A80_Strip06_4B17
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 40 tiles (640 bytes, INCBIN)
; Shown on: mode $16 state $00 (SHUTTERBUG menu - init), mode $16 state $01 (SHUTTERBUG menu - redraw), mode $16
;     state $02 (SHUTTERBUG menu - main menu)
; Listed in: Mode16_PageTilesSrcTbl
; ================================================================================================================
; C: entry 0 of the {lo,hi,bank} table 06:4B17, 640 bytes each (constant pitch)
Gfx_0D_5A80_Strip06_4B17::
    INCBIN "data/bank_0d/Gfx_0D_5A80_Strip06_4B17.2bpp" ; $5A80, 640 bytes

; ================================================================================================================
; Gfx_0D_5D00_MsgStrip
; Entry 13 of the {lo,hi,bank} table 04:4493, 640 bytes each (constant pitch).
; -- cross-references, generated from the code --
; Listed in: LinkPick_LoadMessageStrip_Gfx4FAA, PhotoPicker_MessageStripTbl, ResultScreen_MessageTbl
; ================================================================================================================
; C: entry 13 of the {lo,hi,bank} table 04:4493, 640 bytes each (constant pitch)
Gfx_0D_5D00_MsgStrip::
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $fe, $ff, $fa, $fc, $f9, $fc, $ff, $ff
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $f7, $0f, $07, $03, $7b, $f3, $f3, $f3
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $fe, $ff, $f8, $fc, $fb, $f1
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $f5, $fa, $f1, $fa, $fa, $f2, $f6, $f2
    db $ff, $ff, $ff, $ff, $ff, $ff, $7f, $ff, $7f, $7f, $7f, $7f, $ff, $7e, $fe, $7e
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $1f, $bf, $3f, $3f, $3f, $7f, $ff, $67
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $08, $b0, $8a, $24, $fd, $38, $7f, $39
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $fa, $7c, $41, $e0, $c0, $e9, $c0, $e3
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $8f, $7f, $1e, $0c, $3d, $4e, $4c, $08
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $9b, $27, $11, $0f, $d3, $01, $0f, $03
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $e8, $c2, $e4, $c9, $88, $00, $09, $cc
    db $ff, $ff, $ff, $ff, $ff, $ff, $7f, $ff, $ac, $31, $34, $61, $75, $a1, $f5, $61
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $78, $3c, $5c, $3f, $d8, $8c, $a8, $1d
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $01, $01, $83, $2f, $03, $01, $83, $29
    db $ff, $ff, $ff, $ff, $ff, $ff, $fe, $ff, $fc, $fe, $00, $fe, $00, $80, $fa, $f1
    db $ff, $ff, $ff, $ff, $ff, $ff, $bf, $ff, $3f, $bf, $3e, $bf, $a0, $60, $63, $fc
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $7f, $7f, $1f, $07, $4f, $3f
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $e7, $f3, $c7, $e7, $8f, $cf, $1f, $9f, $7f, $3f, $ff, $ff, $ff, $ff, $ff, $ff
    db $e7, $c3, $07, $93, $b7, $f3, $f7, $f3, $f7, $f3, $f3, $ff, $ff, $ff, $ff, $ff
    db $e2, $f6, $f6, $e6, $e6, $e6, $c6, $ee, $de, $ef, $ff, $ff, $ff, $ff, $ff, $ff
    db $fe, $7c, $fd, $7c, $dd, $69, $5d, $08, $df, $3c, $ff, $ff, $ff, $ff, $ff, $ff
    db $f7, $e7, $f7, $f3, $e3, $f3, $c1, $03, $dd, $3b, $ff, $ff, $ff, $ff, $ff, $ff
    db $7f, $2f, $67, $0f, $5f, $0f, $2f, $00, $ef, $30, $ff, $ff, $ff, $ff, $ff, $ff
    db $fc, $f3, $f0, $e0, $7c, $fe, $7e, $60, $5f, $e0, $ff, $ff, $ff, $ff, $ff, $ff
    db $ed, $1f, $0c, $1e, $7e, $fc, $fe, $0c, $fe, $0f, $ff, $ff, $ff, $ff, $ff, $ff
    db $63, $87, $77, $03, $f9, $ff, $8d, $73, $83, $03, $ff, $ff, $ff, $ff, $ff, $ff
    db $8d, $dc, $9d, $9c, $38, $9d, $19, $21, $3d, $e3, $ff, $ff, $ff, $ff, $ff, $ff
    db $e9, $e4, $e8, $e4, $e5, $f8, $f8, $e1, $e4, $e0, $ff, $ff, $ff, $ff, $ff, $ff
    db $58, $0c, $ec, $4e, $c0, $ec, $3c, $ce, $0f, $1e, $ff, $ff, $ff, $ff, $ff, $ff
    db $03, $01, $85, $73, $03, $01, $15, $e3, $01, $03, $f7, $ef, $ff, $ff, $ff, $ff
    db $f3, $e7, $cf, $e7, $c7, $ef, $db, $e7, $e8, $f0, $f0, $ff, $ff, $ff, $ff, $ff
    db $f0, $f8, $f3, $f2, $f0, $f0, $ff, $f8, $7e, $7e, $7f, $fe, $ff, $ff, $ff, $ff
    db $3f, $7f, $7f, $3f, $3e, $3c, $7c, $3d, $7e, $7c, $ff, $ff, $ff, $ff, $ff, $ff
    db $ff, $ff, $ff, $ff, $ff, $7f, $7f, $7f, $ff, $7f, $ff, $ff, $ff, $ff, $ff, $ff
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff

    ; padding
    ds $80, $00


; ================================================================================================================
; Gfx_0D_6000_Icon06_46EF
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 16 tiles (256 bytes, INCBIN)
; Shown on: mode $16 state $00 (SHUTTERBUG menu - init), mode $16 state $01 (SHUTTERBUG menu - redraw), mode $16
;     state $03 (SHUTTERBUG menu - trick lenses menu)
; Listed in: Mode16_TrickLensIconSrcTbl
; ================================================================================================================
; C: entry 0 of the {lo,hi,bank} table 06:46EF, 256 bytes each (constant pitch)
Gfx_0D_6000_Icon06_46EF::
    INCBIN "data/bank_0d/Gfx_0D_6000_Icon06_46EF.2bpp" ; $6000, 256 bytes

; ================================================================================================================
; Gfx_0D_6100_Icon06_46EF
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 16 tiles (256 bytes, INCBIN)
; Shown on: mode $16 state $00 (SHUTTERBUG menu - init), mode $16 state $01 (SHUTTERBUG menu - redraw), mode $16
;     state $03 (SHUTTERBUG menu - trick lenses menu)
; Listed in: Mode16_TrickLensIconSrcTbl
; ================================================================================================================
; C: entry 1 of the {lo,hi,bank} table 06:46EF, 256 bytes each (constant pitch)
Gfx_0D_6100_Icon06_46EF::
    INCBIN "data/bank_0d/Gfx_0D_6100_Icon06_46EF.2bpp" ; $6100, 256 bytes

; ================================================================================================================
; Gfx_0D_6200_Icon06_46EF
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 16 tiles (256 bytes, INCBIN)
; Shown on: mode $16 state $00 (SHUTTERBUG menu - init), mode $16 state $01 (SHUTTERBUG menu - redraw), mode $16
;     state $03 (SHUTTERBUG menu - trick lenses menu)
; Listed in: Mode16_TrickLensIconSrcTbl
; ================================================================================================================
; C: entry 3 of the {lo,hi,bank} table 06:46EF, 256 bytes each (constant pitch)
Gfx_0D_6200_Icon06_46EF::
    INCBIN "data/bank_0d/Gfx_0D_6200_Icon06_46EF.2bpp" ; $6200, 256 bytes

; ================================================================================================================
; Gfx_0D_6300_Icon06_46EF
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 16 tiles (256 bytes, INCBIN)
; Shown on: mode $16 state $00 (SHUTTERBUG menu - init), mode $16 state $01 (SHUTTERBUG menu - redraw), mode $16
;     state $03 (SHUTTERBUG menu - trick lenses menu)
; Listed in: Mode16_TrickLensIconSrcTbl
; ================================================================================================================
; C: entry 2 of the {lo,hi,bank} table 06:46EF, 256 bytes each (constant pitch)
Gfx_0D_6300_Icon06_46EF::
    INCBIN "data/bank_0d/Gfx_0D_6300_Icon06_46EF.2bpp" ; $6300, 256 bytes

; ================================================================================================================
; Gfx_0D_6400_Icon06_46EF
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 16 tiles (256 bytes, INCBIN)
; Shown on: mode $16 state $00 (SHUTTERBUG menu - init), mode $16 state $01 (SHUTTERBUG menu - redraw), mode $16
;     state $03 (SHUTTERBUG menu - trick lenses menu)
; Listed in: Mode16_TrickLensIconSrcTbl
; ================================================================================================================
; C: entry 4 of the {lo,hi,bank} table 06:46EF, 256 bytes each (constant pitch)
Gfx_0D_6400_Icon06_46EF::
    INCBIN "data/bank_0d/Gfx_0D_6400_Icon06_46EF.2bpp" ; $6400, 256 bytes

; ================================================================================================================
; Gfx_0D_6500_Icon06_46EF
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 16 tiles (256 bytes, INCBIN)
; Shown on: mode $16 state $00 (SHUTTERBUG menu - init), mode $16 state $01 (SHUTTERBUG menu - redraw), mode $16
;     state $03 (SHUTTERBUG menu - trick lenses menu)
; Listed in: Mode16_TrickLensIconSrcTbl
; ================================================================================================================
; C: entry 5 of the {lo,hi,bank} table 06:46EF, 256 bytes each (constant pitch)
Gfx_0D_6500_Icon06_46EF::
    INCBIN "data/bank_0d/Gfx_0D_6500_Icon06_46EF.2bpp" ; $6500, 256 bytes

; ================================================================================================================
; Gfx_0D_6600_Icon06_46EF
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 16 tiles (256 bytes, INCBIN)
; Shown on: mode $16 state $00 (SHUTTERBUG menu - init), mode $16 state $01 (SHUTTERBUG menu - redraw), mode $16
;     state $03 (SHUTTERBUG menu - trick lenses menu)
; Listed in: Mode16_TrickLensIconSrcTbl
; ================================================================================================================
; C: entry 6 of the {lo,hi,bank} table 06:46EF, 256 bytes each (constant pitch)
Gfx_0D_6600_Icon06_46EF::
    INCBIN "data/bank_0d/Gfx_0D_6600_Icon06_46EF.2bpp" ; $6600, 256 bytes

; ================================================================================================================
; Gfx_0D_6700_Icon06_46EF
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 16 tiles (256 bytes, INCBIN)
; Shown on: mode $16 state $00 (SHUTTERBUG menu - init), mode $16 state $01 (SHUTTERBUG menu - redraw), mode $16
;     state $03 (SHUTTERBUG menu - trick lenses menu)
; Listed in: Mode16_TrickLensIconSrcTbl
; ================================================================================================================
; C: entry 7 of the {lo,hi,bank} table 06:46EF, 256 bytes each (constant pitch)
Gfx_0D_6700_Icon06_46EF::
    INCBIN "data/bank_0d/Gfx_0D_6700_Icon06_46EF.2bpp" ; $6700, 256 bytes

; ================================================================================================================
; Gfx_0D_6800_Icon06_46EF
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 16 tiles (256 bytes, INCBIN)
; Shown on: mode $16 state $00 (SHUTTERBUG menu - init), mode $16 state $01 (SHUTTERBUG menu - redraw), mode $16
;     state $03 (SHUTTERBUG menu - trick lenses menu)
; Listed in: Mode16_TrickLensIconSrcTbl
; ================================================================================================================
; C: entry 8 of the {lo,hi,bank} table 06:46EF, 256 bytes each (constant pitch)
Gfx_0D_6800_Icon06_46EF::
    INCBIN "data/bank_0d/Gfx_0D_6800_Icon06_46EF.2bpp" ; $6800, 256 bytes

; ================================================================================================================
; Gfx_0D_6900_Icon06_478F
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 16 tiles (256 bytes, INCBIN)
; Shown on: mode $16 state $00 (SHUTTERBUG menu - init), mode $16 state $01 (SHUTTERBUG menu - redraw), mode $16
;     state $04 (SHUTTERBUG menu - montage menu)
; Listed in: Mode16_MontageIconSrcTbl
; ================================================================================================================
; C: entry 0 of the {lo,hi,bank} table 06:478F, 256 bytes each (constant pitch)
Gfx_0D_6900_Icon06_478F::
    INCBIN "data/bank_0d/Gfx_0D_6900_Icon06_478F.2bpp" ; $6900, 256 bytes

; ================================================================================================================
; Gfx_0D_6A00_Icon06_478F
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 16 tiles (256 bytes, INCBIN)
; Shown on: mode $16 state $00 (SHUTTERBUG menu - init), mode $16 state $01 (SHUTTERBUG menu - redraw), mode $16
;     state $04 (SHUTTERBUG menu - montage menu)
; Listed in: Mode16_MontageIconSrcTbl
; ================================================================================================================
; C: entry 1 of the {lo,hi,bank} table 06:478F, 256 bytes each (constant pitch)
Gfx_0D_6A00_Icon06_478F::
    INCBIN "data/bank_0d/Gfx_0D_6A00_Icon06_478F.2bpp" ; $6A00, 256 bytes

; ================================================================================================================
; Gfx_0D_6B00_Icon06_478F
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 16 tiles (256 bytes, INCBIN)
; Shown on: mode $16 state $00 (SHUTTERBUG menu - init), mode $16 state $01 (SHUTTERBUG menu - redraw), mode $16
;     state $04 (SHUTTERBUG menu - montage menu)
; Listed in: Mode16_MontageIconSrcTbl
; ================================================================================================================
; C: entry 2 of the {lo,hi,bank} table 06:478F, 256 bytes each (constant pitch)
Gfx_0D_6B00_Icon06_478F::
    INCBIN "data/bank_0d/Gfx_0D_6B00_Icon06_478F.2bpp" ; $6B00, 256 bytes

; ================================================================================================================
; Gfx_0D_6C00_Icon06_478F
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 16 tiles (256 bytes, INCBIN)
; Shown on: mode $16 state $00 (SHUTTERBUG menu - init), mode $16 state $01 (SHUTTERBUG menu - redraw), mode $16
;     state $04 (SHUTTERBUG menu - montage menu)
; Listed in: Mode16_MontageIconSrcTbl
; ================================================================================================================
; C: entry 3 of the {lo,hi,bank} table 06:478F, 256 bytes each (constant pitch)
Gfx_0D_6C00_Icon06_478F::
    INCBIN "data/bank_0d/Gfx_0D_6C00_Icon06_478F.2bpp" ; $6C00, 256 bytes

; ================================================================================================================
; Gfx_0D_6D00_Icon06_478F
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 16 tiles (256 bytes, INCBIN)
; Shown on: mode $16 state $00 (SHUTTERBUG menu - init), mode $16 state $01 (SHUTTERBUG menu - redraw), mode $16
;     state $04 (SHUTTERBUG menu - montage menu)
; Listed in: Mode16_MontageIconSrcTbl
; ================================================================================================================
; C: entry 4 of the {lo,hi,bank} table 06:478F, 256 bytes each (constant pitch)
Gfx_0D_6D00_Icon06_478F::
    INCBIN "data/bank_0d/Gfx_0D_6D00_Icon06_478F.2bpp" ; $6D00, 256 bytes

; ================================================================================================================
; Gfx_0D_6E00_Icon06_478F
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 16 tiles (256 bytes, INCBIN)
; Shown on: mode $16 state $00 (SHUTTERBUG menu - init), mode $16 state $01 (SHUTTERBUG menu - redraw), mode $16
;     state $04 (SHUTTERBUG menu - montage menu)
; Listed in: Mode16_MontageIconSrcTbl
; ================================================================================================================
; C: entry 5 of the {lo,hi,bank} table 06:478F, 256 bytes each (constant pitch)
Gfx_0D_6E00_Icon06_478F::
    INCBIN "data/bank_0d/Gfx_0D_6E00_Icon06_478F.2bpp" ; $6E00, 256 bytes

; ================================================================================================================
; Gfx_0D_6F00_Icon06_478F
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 16 tiles (256 bytes, INCBIN)
; Shown on: mode $16 state $00 (SHUTTERBUG menu - init), mode $16 state $01 (SHUTTERBUG menu - redraw), mode $16
;     state $04 (SHUTTERBUG menu - montage menu)
; Listed in: Mode16_MontageIconSrcTbl
; ================================================================================================================
; C: entry 6 of the {lo,hi,bank} table 06:478F, 256 bytes each (constant pitch)
Gfx_0D_6F00_Icon06_478F::
    INCBIN "data/bank_0d/Gfx_0D_6F00_Icon06_478F.2bpp" ; $6F00, 256 bytes

; ================================================================================================================
; Unused_TCRF_MagicBankTile_Gfx
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 80 tiles (1280 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: one 8 x 8 dither tile (colour 1 with two 2 x 2 holes) repeated 80 times over 7000-74FF, the second run 7800-78FF
; repeats it 16 times; the TCRF "Unused Magic Bank Tile" picture is this tile at 2x, pixel-exact after a palette fold
; (tcrf_check/tools/tcrf_exact_match.py); no loader in either ROM (no ...
Unused_TCRF_MagicBankTile_Gfx::
    INCBIN "data/bank_0d/Unused_TCRF_MagicBankTile_Gfx.2bpp" ; $7000, 1280 bytes

; ================================================================================================================
; Unused_Gfx_0D_7500_CrossTiles
; -- cross-references, generated from the code --
; Data: binary (352 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: 22 copies of one 8 x 8 cross tile (an X of colour 3, 7500-765F; 8 more copies sit at 76E0-76FF and 7700-775F,
; between the rows of the kanji strip); not in TCRF; no loader in either ROM, no organic read; owner 2026-12-20 (names
; review, group 4): the TCRF picture is this tile, and the cross tile is ...
Unused_Gfx_0D_7500_CrossTiles::
    INCBIN "data/bank_0d/Unused_Gfx_0D_7500_CrossTiles.bin" ; $7500, 352 bytes

; ================================================================================================================
; Unused_TCRF_KanjiMiddleBeforeAfterHave_Gfx
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 24 tiles (384 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: TCRF unused graphic: the four kanji 中 前 後 持 as one strip of 16 tiles; pixel match against the TCRF image (15 of
; 16 unique); never on screen (README 16.24); owner 2026-12-20 (names review, group 3): C, TCRF and the BGB display
; check agree that it is never shown
Unused_TCRF_KanjiMiddleBeforeAfterHave_Gfx::
    INCBIN "data/bank_0d/Unused_TCRF_KanjiMiddleBeforeAfterHave_Gfx.2bpp" ; $7660, 384 bytes

; ================================================================================================================
; Gfx_0D_77E0_FillPatternTiles_Cont
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 2 tiles (32 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: two tiles (a corner piece and a diagonal piece) between the kanji strip and the second run of the magic-bank tile
; at 7800; no loader in either ROM, no organic read
Gfx_0D_77E0_FillPatternTiles_Cont::
    INCBIN "data/bank_0d/Gfx_0D_77E0_FillPatternTiles_Cont.2bpp" ; $77E0, 32 bytes

; ================================================================================================================
; Unused_TCRF_MagicBankTile_Gfx_Part7800
; -- cross-references, generated from the code --
; Data: binary (256 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: the second run of Unused_TCRF_MagicBankTile_Gfx: the same dither tile 16 times (7800-78FF); owner 2026-12-20
; (names review, group 4): the TCRF picture is this tile, and the cross tile is not in TCRF: C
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
