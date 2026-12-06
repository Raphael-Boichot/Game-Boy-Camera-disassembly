; Game Boy Camera (USA, Europe), bank $13. Written by tools/make_source.py from roms/us_eu/gbcam_us.sym and the tables of
; roms/us_eu/disasm/ (mgbdis + tools/sym_fix.py). The comment of a label is its tag (C / I / ?) and note; `; $XXXX` is the ROM address.


SECTION "ROM Bank $013", ROMX[$4000], BANK[$13]


; ================================================================================================================
; Gfx_13_4000_Mode02_State00_Init
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 128 tiles (2048 bytes, INCBIN)
; Copied by: Mode02_State00_Init (to $9000, $0800 bytes)
; Shown on: mode $02 state $00 (VIEW menu - init)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode02_State00_Init (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: read in BGB
; in 35 replay(s) of the organic corpus, modes 02 (roms/jp_rev_a/experiments/l3_names/)
Gfx_13_4000_Mode02_State00_Init::
    INCBIN "data/bank_13/Gfx_13_4000_Mode02_State00_Init.2bpp" ; $4000, 2048 bytes

; ================================================================================================================
; Gfx_13_4800_Mode02_State00_Init
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 128 tiles (2048 bytes, INCBIN)
; Copied by: Mode02_State00_Init (to $8800, $0800 bytes)
; Shown on: mode $02 state $00 (VIEW menu - init)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode02_State00_Init (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: read in BGB
; in 35 replay(s) of the organic corpus, modes 02 (roms/jp_rev_a/experiments/l3_names/); C: the bytes changed but
; Mode02_State00_Init reads them in this build (coverage call site or ...
Gfx_13_4800_Mode02_State00_Init::
    INCBIN "data/bank_13/Gfx_13_4800_Mode02_State00_Init.2bpp" ; $4800, 2048 bytes

; ================================================================================================================
; Gfx_13_5000_Mode02_State00_Init
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 128 tiles (2048 bytes, INCBIN)
; Copied by: Mode02_State00_Init (to $8000, $0800 bytes)
; Shown on: mode $02 state $00 (VIEW menu - init)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode02_State00_Init (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: read in BGB
; in 35 replay(s) of the organic corpus, modes 02 (roms/jp_rev_a/experiments/l3_names/); C: the bytes changed but
; Mode02_State00_Init reads them in this build (coverage call site or ...
Gfx_13_5000_Mode02_State00_Init::
    INCBIN "data/bank_13/Gfx_13_5000_Mode02_State00_Init.2bpp" ; $5000, 2048 bytes

; ================================================================================================================
; Gfx_13_5800_Mode0F_State00_Init
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 3 tiles (48 bytes, INCBIN)
; Copied by: LinkPick_Substate0_Init (to $8000, $1000 bytes), Mode0F_State00_Init (to $8000, $1000 bytes),
;     Mode0F_State01_ReInit (to $8000, $1000 bytes), PhotoPicker_Init (to $8000, $1000 bytes)
; Shown on: mode $0F state $00 (Delete which photo? - init), mode $0F state $01 (Delete which photo? - re init),
;     mode $0F state $02 (Delete which photo? - browse), mode $0F state $03 (Delete which photo? - selected), mode
;     $0F state $0C (Delete which photo? - copy browse)
; Address taken by: LinkPick_PageTilesLeft, LinkPick_PageTilesRight, PhotoPicker_LoadPageTabs2For,
;     PhotoPicker_LoadPageTabsFor
; ================================================================================================================
; C: copied to VRAM/WRAM by PhotoPicker_Init, PhotoPicker_LoadPageTabsFor, PhotoPicker_LoadPageTabs2For,
; Mode0F_State00_Init, Mode0F_State01_ReInit, LinkPick_Substate0_Init, LinkPick_PageTilesRight, LinkPick_PageTilesLeft
; (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: read in BGB in 83 ...
Gfx_13_5800_Mode0F_State00_Init::
    INCBIN "data/bank_13/Gfx_13_5800_Mode0F_State00_Init.2bpp" ; $5800, 48 bytes

; ================================================================================================================
; Gfx_13_5830_PhotoPicker_LoadPageTabsFor
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 5 tiles (80 bytes, INCBIN)
; Shown on: mode $0F state $02 (Delete which photo? - browse), mode $0F state $03 (Delete which photo? -
;     selected), mode $0F state $0C (Delete which photo? - copy browse)
; Address taken by: LinkPick_PageTilesLeft, LinkPick_PageTilesRight, PhotoPicker_LoadPageTabs2For,
;     PhotoPicker_LoadPageTabsFor
; ================================================================================================================
; C: far pointer loaded by PhotoPicker_LoadPageTabsFor, PhotoPicker_LoadPageTabs2For, LinkPick_PageTilesRight,
; LinkPick_PageTilesLeft (ld a,BANK; ld hl,ADDR; call banked copy/far call). L3 pass 2026-10-26: read in BGB in 83
; replay(s) of the organic corpus, modes 0A 0F 10 11 1A 1C ...
Gfx_13_5830_PhotoPicker_LoadPageTabsFor::
    INCBIN "data/bank_13/Gfx_13_5830_PhotoPicker_LoadPageTabsFor.2bpp" ; $5830, 80 bytes

; ================================================================================================================
; Gfx_13_5880_Mode0F_State0A_EraseAll
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 13 tiles (208 bytes, INCBIN)
; Copied by: Mode0F_State0A_EraseAll (to $8080, $0600 bytes)
; Shown on: mode $0F state $0A (Delete which photo? - erase all)
; ================================================================================================================
; C: far pointer loaded by Mode0F_State0A_EraseAll (ld a,BANK; ld hl,ADDR; call banked copy/far call). L3 pass
; 2026-10-26: read in BGB in 83 replay(s) of the organic corpus, modes 0A 0F 10 11 1A 1C
; (roms/jp_rev_a/experiments/l3_names/)
Gfx_13_5880_Mode0F_State0A_EraseAll::
    INCBIN "data/bank_13/Gfx_13_5880_Mode0F_State0A_EraseAll.2bpp" ; $5880, 208 bytes

; ================================================================================================================
; Gfx_13_5950_Mode0F_DrawCopyCount
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 53 tiles (848 bytes, INCBIN)
; Shown on: mode $0F state $0E (Delete which photo? - copy do)
; Address taken by: Mode0F_DrawCopyCount
; ================================================================================================================
; C: far pointer loaded by Mode0F_DrawCopyCount (ld a,BANK; ld hl,ADDR; call banked copy/far call). L3 pass
; 2026-10-26: read in BGB in 83 replay(s) of the organic corpus, modes 0A 0F 10 11 1A 1C
; (roms/jp_rev_a/experiments/l3_names/)
Gfx_13_5950_Mode0F_DrawCopyCount::
    INCBIN "data/bank_13/Gfx_13_5950_Mode0F_DrawCopyCount.2bpp" ; $5950, 848 bytes

; ================================================================================================================
; Unused_TCRF_AlbumHandGestures_Gfx
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 6 tiles (96 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: TCRF unused hand gestures, exact match: the TCRF picture (Game_Boy_Camera_Unused_Album_Hand_Gestures.png, a 2x
; enlargement) is 31 cells of 8 x 8 plus the left half of 13:5A50, every one an exact tile of the sheet 13:5A00-5FFF
; (13:5CA0-5CF0 / 5DA0-5DF0 / 5EA0-5EF0 as a 6 x 3 block, 5AE0-5AF0, ...
Unused_TCRF_AlbumHandGestures_Gfx::
    INCBIN "data/bank_13/Unused_TCRF_AlbumHandGestures_Gfx.2bpp" ; $5CA0, 96 bytes

; ================================================================================================================
; Gfx_13_5D00_PhotoPicker_Init_Cont
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 112 tiles (1792 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: continues the sheet 13:5800-67FF that the album loaders copy whole to $8000 (copy site 04:403B, 4,096 B); the
; label before is the TCRF hand-gesture block 13:5CA0. L3 pass 2026-10-26: read in BGB in 83 replay(s) of the organic
; corpus, modes 0A 0F 10 11 1A 1C (roms/jp_rev_a/experiments/l3_names/); L3 ...
Gfx_13_5D00_PhotoPicker_Init_Cont::
    INCBIN "data/bank_13/Gfx_13_5D00_PhotoPicker_Init_Cont.2bpp" ; $5D00, 1792 bytes

; ================================================================================================================
; Src_13_6400_PhotoPicker_LoadPageThumbs
; -- cross-references, generated from the code --
; Data: binary (1024 bytes, INCBIN)
; Shown on: mode $0F state $00 (Delete which photo? - init), mode $0F state $01 (Delete which photo? - re init),
;     mode $0F state $02 (Delete which photo? - browse), mode $0F state $03 (Delete which photo? - selected), mode
;     $0F state $09 (Delete which photo? - erase one), mode $0F state $0A (Delete which photo? - erase all) (+ 2
;     more)
; Address taken by: LinkPick_LoadPageThumbs, PhotoPicker_LoadPageThumbs
; ================================================================================================================
; C: far pointer loaded by LinkPick_LoadPageThumbs, PhotoPicker_LoadPageThumbs (ld a,BANK; ld hl,ADDR; call banked
; copy/far call). L3 pass 2026-10-26: read in BGB in 83 replay(s) of the organic corpus, modes 0A 0F 10 11 1A 1C
; (roms/jp_rev_a/experiments/l3_names/)
Src_13_6400_PhotoPicker_LoadPageThumbs::
    INCBIN "data/bank_13/Src_13_6400_PhotoPicker_LoadPageThumbs.bin" ; $6400, 1024 bytes

; ================================================================================================================
; Gfx_13_6800_Icon04_44DC
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 16 tiles (256 bytes, INCBIN)
; Shown on: mode $0F state $00 (Delete which photo? - init), mode $0F state $01 (Delete which photo? - re init),
;     mode $0F state $03 (Delete which photo? - selected), mode $0F state $0A (Delete which photo? - erase all)
; Listed in: LinkPick_LoadIcon_Gfx4FB3, PhotoPicker_IconTbl
; ================================================================================================================
; C: entry 0 of the {lo,hi,bank} table 04:44DC, 256 bytes each (constant pitch); C: entry 0 of this build's table
; points here
Gfx_13_6800_Icon04_44DC::
    INCBIN "data/bank_13/Gfx_13_6800_Icon04_44DC.2bpp" ; $6800, 256 bytes

; ================================================================================================================
; Gfx_13_6900_Icon04_44DC
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 16 tiles (256 bytes, INCBIN)
; Shown on: mode $0F state $00 (Delete which photo? - init), mode $0F state $01 (Delete which photo? - re init),
;     mode $0F state $03 (Delete which photo? - selected), mode $0F state $0A (Delete which photo? - erase all)
; Listed in: LinkPick_LoadIcon_Gfx4FB3, PhotoPicker_IconTbl
; ================================================================================================================
; C: entry 1 of the {lo,hi,bank} table 04:44DC, 256 bytes each (constant pitch); C: entry 1 of this build's table
; points here
Gfx_13_6900_Icon04_44DC::
    INCBIN "data/bank_13/Gfx_13_6900_Icon04_44DC.2bpp" ; $6900, 256 bytes

; ================================================================================================================
; Gfx_13_6A00_Icon04_44DC
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 16 tiles (256 bytes, INCBIN)
; Shown on: mode $0F state $00 (Delete which photo? - init), mode $0F state $01 (Delete which photo? - re init),
;     mode $0F state $03 (Delete which photo? - selected), mode $0F state $0A (Delete which photo? - erase all)
; Listed in: LinkPick_LoadIcon_Gfx4FB3, PhotoPicker_IconTbl
; ================================================================================================================
; C: entry 2 of the {lo,hi,bank} table 04:44DC, 256 bytes each (constant pitch); C: entry 2 of this build's table
; points here
Gfx_13_6A00_Icon04_44DC::
    INCBIN "data/bank_13/Gfx_13_6A00_Icon04_44DC.2bpp" ; $6A00, 256 bytes

; ================================================================================================================
; Gfx_13_6B00_Icon04_44DC
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 16 tiles (256 bytes, INCBIN)
; Shown on: mode $0F state $00 (Delete which photo? - init), mode $0F state $01 (Delete which photo? - re init),
;     mode $0F state $03 (Delete which photo? - selected), mode $0F state $0A (Delete which photo? - erase all)
; Listed in: PhotoPicker_IconTbl
; ================================================================================================================
; C: entry 3 of the {lo,hi,bank} table 04:44DC, 256 bytes each (constant pitch); C: entry 3 of this build's table
; points here
Gfx_13_6B00_Icon04_44DC::
    INCBIN "data/bank_13/Gfx_13_6B00_Icon04_44DC.2bpp" ; $6B00, 256 bytes

; ================================================================================================================
; Gfx_13_6C00_Icon04_44DC
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 16 tiles (256 bytes, INCBIN)
; Shown on: mode $0F state $00 (Delete which photo? - init), mode $0F state $01 (Delete which photo? - re init),
;     mode $0F state $03 (Delete which photo? - selected), mode $0F state $0A (Delete which photo? - erase all)
; Listed in: LinkPick_LoadIcon_Gfx4FB3, PhotoPicker_IconTbl
; ================================================================================================================
; C: entry 4 of the {lo,hi,bank} table 04:44DC, 256 bytes each (constant pitch); C: entry 4 of this build's table
; points here
Gfx_13_6C00_Icon04_44DC::
    INCBIN "data/bank_13/Gfx_13_6C00_Icon04_44DC.2bpp" ; $6C00, 256 bytes

; ================================================================================================================
; Gfx_13_6D00_Icon04_44DC
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 16 tiles (256 bytes, INCBIN)
; Shown on: mode $0F state $00 (Delete which photo? - init), mode $0F state $01 (Delete which photo? - re init),
;     mode $0F state $03 (Delete which photo? - selected), mode $0F state $0A (Delete which photo? - erase all)
; Listed in: LinkPick_LoadIcon_Gfx4FB3, PhotoPicker_IconTbl
; ================================================================================================================
; C: entry 5 of the {lo,hi,bank} table 04:44DC, 256 bytes each (constant pitch); C: entry 5 of this build's table
; points here
Gfx_13_6D00_Icon04_44DC::
    INCBIN "data/bank_13/Gfx_13_6D00_Icon04_44DC.2bpp" ; $6D00, 256 bytes

; ================================================================================================================
; Gfx_13_6E00_Icon04_44DC
; Game Boy Camera (international ROM), code not carried from the Japanese layer: Entry 6 of the {lo,hi,bank} table
; 04:44DC, 256 bytes each (constant pitch); C: entry 6 of this build's table points here.
; -- cross-references, generated from the code --
; Listed in: LinkPick_LoadIcon_Gfx4FB3, PhotoPicker_IconTbl
; ================================================================================================================
; C: entry 6 of the {lo,hi,bank} table 04:44DC, 256 bytes each (constant pitch); C: entry 6 of this build's table
; points here
Gfx_13_6E00_Icon04_44DC::
    db $00, $00, $00, $00, $00, $00, $00, $00, $52, $52, $55, $55, $55, $55, $75, $75
    db $00, $00, $00, $00, $00, $00, $00, $00, $70, $70, $20, $20, $20, $20, $26, $26
    db $00, $00, $00, $00, $00, $00, $00, $00, $6c, $6c, $8a, $8a, $8a, $8a, $4c, $4c
    db $00, $00, $00, $00, $00, $00, $00, $00, $4e, $4e, $a4, $a4, $a4, $a4, $a4, $a4
    db $55, $55, $55, $55, $52, $52, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $20, $20, $20, $20, $20, $20, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $28, $28, $28, $28, $c8, $c8, $00, $00, $00, $80, $00, $84, $00, $88, $00, $10
    db $a4, $a4, $a4, $a4, $44, $44, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $1f, $00, $10, $07, $10, $07, $11, $05, $13, $07, $13, $07, $13, $05, $13
    db $00, $ff, $00, $00, $77, $f8, $8e, $8d, $35, $37, $36, $37, $8f, $8e, $75, $76
    db $00, $c0, $00, $4e, $00, $40, $ff, $ff, $1c, $08, $f0, $f0, $13, $53, $16, $53
    db $00, $00, $00, $00, $00, $00, $80, $80, $e0, $60, $18, $1c, $14, $14, $14, $94
    db $07, $11, $07, $10, $00, $10, $00, $1f, $00, $00, $07, $00, $1f, $00, $00, $00
    db $8f, $8c, $77, $f8, $00, $00, $00, $ff, $00, $00, $ff, $00, $ff, $00, $00, $00
    db $1c, $5c, $0c, $48, $07, $44, $03, $c3, $00, $00, $8f, $00, $ff, $00, $07, $00
    db $bc, $d4, $fc, $94, $f8, $ec, $80, $80, $00, $00, $f8, $00, $f8, $00, $f0, $00

    ; padding
    ds $100, $00


; ================================================================================================================
; Gfx_13_7000_Mode08_CreditsReal
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 128 tiles (2048 bytes, INCBIN)
; Copied by: Mode08_CreditsReal (to $9000, $0800 bytes)
; Shown on: mode $08 state $12 (USER - credits entry)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode08_CreditsReal (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: read in BGB
; in 6 replay(s) of the organic corpus, modes 08 (roms/jp_rev_a/experiments/l3_names/)
Gfx_13_7000_Mode08_CreditsReal::
    INCBIN "data/bank_13/Gfx_13_7000_Mode08_CreditsReal.2bpp" ; $7000, 2048 bytes

; ================================================================================================================
; Gfx_13_7800_Mode08_CreditsReal
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 128 tiles (2048 bytes, INCBIN)
; Copied by: Mode08_CreditsReal (to $8800, $0800 bytes)
; Shown on: mode $08 state $12 (USER - credits entry)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode08_CreditsReal (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: read in BGB
; in 6 replay(s) of the organic corpus, modes 08 (roms/jp_rev_a/experiments/l3_names/)
Gfx_13_7800_Mode08_CreditsReal::
    INCBIN "data/bank_13/Gfx_13_7800_Mode08_CreditsReal.2bpp" ; $7800, 2048 bytes
