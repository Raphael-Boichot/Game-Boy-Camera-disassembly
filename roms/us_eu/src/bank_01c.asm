; Game Boy Camera (USA, Europe), bank $1C. Written by tools/make_source.py from roms/us_eu/gbcam_us.sym and the tables of
; roms/us_eu/disasm/ (mgbdis + tools/sym_fix.py). The comment of a label is its tag (C / I / ?) and note; `; $XXXX` is the ROM address.


SECTION "ROM Bank $01c", ROMX[$4000], BANK[$1c]


; ================================================================================================================
; Gfx_1C_4000_Parlor_Page1
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 1 tiles (16 bytes, INCBIN)
; Shown on: mode $01 state $00 (SHOOT parlor - intro), mode $01 state $03 (SHOOT parlor - intro page b), mode $01
;     state $06 (SHOOT parlor - intro page c)
; Listed in: Parlor_PageTbl
; ================================================================================================================
; C: the start of the page-1 record of Parlor_PageTbl ($800 bytes to $9000), read by Parlor_LoadPage; the earlier name
; Gfx_1C_4000_Cont
Gfx_1C_4000_Parlor_Page1::
    INCBIN "data/bank_1c/Gfx_1C_4000_Parlor_Page1.2bpp" ; $4000, 16 bytes

; ================================================================================================================
; Sheet_MenusShootMenu_1C_4010
; -- cross-references, generated from the code --
; Data: binary (561 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: 1 byte of 561 differs from the Japanese block: the same shoot-parlor art (sheet "Menus - Shoot Menu"); record 1
; of Parlor_PageTbl
Sheet_MenusShootMenu_1C_4010::
    INCBIN "data/bank_1c/Sheet_MenusShootMenu_1C_4010.bin" ; $4010, 561 bytes

; ================================================================================================================
; Gfx_1C_4241_Parlor_Page1
; -- cross-references, generated from the code --
; Data: binary (607 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: inside record 1 of page 1 (1C:4000 +$0800 -> $9000, VRAM $9241 onward) of Parlor_PageTbl (04:7436), loaded by
; Parlor_LoadPage; load extent from the code and the coverage log (every byte of the record is read), content = tile
; data by its look (I); L3 module: read here by Parlor_LoadPage (1150), of ...
Gfx_1C_4241_Parlor_Page1::
    INCBIN "data/bank_1c/Gfx_1C_4241_Parlor_Page1.bin" ; $4241, 607 bytes

; ================================================================================================================
; Gfx_1C_44A0_Mode01_State03
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 1 tiles (16 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: tiles: BGB, menu walk node H00 (tools/jp/guide_nodes.py, intl ROM): its first 16 bytes are in VRAM tile data;
; read by Mode01_State03
Gfx_1C_44A0_Mode01_State03::
    INCBIN "data/bank_1c/Gfx_1C_44A0_Mode01_State03.2bpp" ; $44A0, 16 bytes

; ================================================================================================================
; Gfx_1C_44B0_Parlor_Page1
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 28 tiles (448 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: inside record 1 of page 1 (1C:4000 +$0800 -> $9000, VRAM $94B0 onward) of Parlor_PageTbl (04:7436), loaded by
; Parlor_LoadPage; load extent from the code and the coverage log (every byte of the record is read), content = tile
; data by its look (I); L3 module: read here by Parlor_LoadPage (896), of ...
Gfx_1C_44B0_Parlor_Page1::
    INCBIN "data/bank_1c/Gfx_1C_44B0_Parlor_Page1.2bpp" ; $44B0, 448 bytes

; ================================================================================================================
; Sheet_MenusShootMenu_1C_4670
; -- cross-references, generated from the code --
; Data: binary (1993 bytes, INCBIN)
; Shown on: mode $01 state $00 (SHOOT parlor - intro), mode $01 state $03 (SHOOT parlor - intro page b), mode $01
;     state $06 (SHOOT parlor - intro page c)
; Listed in: Parlor_PageTbl
; ================================================================================================================
; C: the same shoot-parlor art as in Japan; the last tiles differ (150 bytes): stripes and the English text "Welcome
; to" where the Japanese block has stripes and blanks (sheets_jp_vs_intl.png)
Sheet_MenusShootMenu_1C_4670::
    INCBIN "data/bank_1c/Sheet_MenusShootMenu_1C_4670.bin" ; $4670, 1993 bytes

; ================================================================================================================
; Gfx_1C_4E39_Mode01_State03
; Game Boy Camera (international ROM), code not carried from the Japanese layer: Tiles: BGB, menu walk node H00
; (tools/jp/guide_nodes.py, intl ROM): its first 16 bytes are in VRAM tile data; read by Mode01_State03.
; -- cross-references, generated from the code --
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: tiles: BGB, menu walk node H00 (tools/jp/guide_nodes.py, intl ROM): its first 16 bytes are in VRAM tile data;
; read by Mode01_State03
Gfx_1C_4E39_Mode01_State03::
    db $00, $ff, $ff, $00, $00, $00, $00, $d3, $d3, $00, $00, $00, $ff, $00, $00, $ff
    db $00, $ff, $ff, $00, $00, $00, $00, $99, $99, $00, $00, $00, $ff, $00, $00, $ff
    db $00, $ff, $ff, $00, $00, $00, $00, $53, $53, $00, $00, $00, $ff, $00, $00, $ff
    db $00, $ff, $ff, $00, $00, $00, $00, $81, $81, $00, $00, $00, $ff, $00, $00, $ff
    db $00, $ff, $ff, $00, $00, $00, $00, $98, $98, $00, $00, $00, $ff, $00, $00, $ff
    db $00, $ff, $ff, $00, $00, $00, $00, $2a, $2a, $00, $00, $00, $ff, $00, $00, $ff
    db $00, $ff, $ff, $00, $00, $00, $00, $20, $20, $c0, $c0, $00, $ff, $00, $00, $ff
    db $00, $ff, $ff, $00, $00, $00, $00, $e3, $e3, $80, $80, $00, $ff, $00, $00, $ff
    db $00, $ff, $ff, $00, $00, $00, $00, $50, $50, $00, $00, $00, $ff, $00, $00, $ff
    db $00, $ff, $ff, $00, $00, $00, $00, $99, $99, $00, $00, $00, $ff, $00, $00, $ff
    db $00, $ff, $ff, $00, $00, $00, $00, $08, $08, $00, $00, $00, $ff, $00, $00, $ff
    db $00, $ff, $ff

    ; padding
    ds $14, $00


; ================================================================================================================
; Gfx_1C_4F00_Mode01_State03
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 6 tiles (96 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: tiles of the SHOOT parlor (mode $01): all 192 read bytes come from Parlor_LoadPage, the parlor page loader of
; mode $01
Gfx_1C_4F00_Mode01_State03::
    INCBIN "data/bank_1c/Gfx_1C_4F00_Mode01_State03.2bpp" ; $4F00, 96 bytes

; ================================================================================================================
; Gfx_1C_4F60_Mode1A_State02_Setup
; Game Boy Camera (international ROM), code not carried from the Japanese layer: Copied to VRAM/WRAM by
; Mode1A_State02_Setup | also inside record 2 of page 1 of Parlor_PageTbl (1C:4800 +$0800 -> $8800, C).; C: the
; bytes changed but Mode1A_State02_Setup reads them in this build (coverage call site or loader layer): the name
; says who loads the block, which holds.
; -- cross-references, generated from the code --
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode1A_State02_Setup (roms/jp_rev_a/assets/catalog_jp.csv) | also inside record 2 of page
; 1 of Parlor_PageTbl (1C:4800 +$0800 -> $8800, C). L3 pass 2026-10-26: read in BGB in 24 replay(s) of the organic
; corpus, modes 01 1A (roms/jp_rev_a/experiments/l3_names/); C: the bytes ...
Gfx_1C_4F60_Mode1A_State02_Setup::
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $ff, $ff, $ff, $ff, $bb, $99, $bb, $99, $bb, $99, $bb, $99, $bb, $81, $83, $81
    db $ff, $ff, $ff, $ff, $e7, $c3, $db, $81, $bd, $99, $bd, $99, $bd, $99, $bd, $99
    db $ff, $ff, $ff, $ff, $ff, $81, $81, $81, $81, $e7, $e7, $e7, $e7, $e7, $e7, $e7
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $ff, $ff, $ff, $ff, $e7, $c3, $c3, $81, $93, $99, $9f, $9f, $cb, $87, $e1, $c3
    db $ff, $ff, $ff, $ff, $fd, $03, $83, $01, $bd, $01, $bd, $39, $bd, $39, $83, $01
    db $ff, $ff, $ff, $ff, $e7, $c3, $db, $81, $bd, $99, $bd, $99, $bd, $99, $bd, $99
    db $ff, $ff, $ff, $ff, $ff, $81, $81, $81, $81, $e7, $e7, $e7, $e7, $e7, $e7, $e7
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $bb, $99, $3b, $99, $3b, $99, $3b, $99, $37, $99, $ff, $ff, $ff, $ff, $ff, $ff
    db $bd, $99, $bd, $99, $bd, $99, $db, $81, $e7, $c3, $ff, $ff, $ff, $ff, $ff, $ff
    db $e7, $e7, $e7, $e7, $e7, $e7, $e7, $e7, $e7, $e7, $ff, $ff, $ff, $ff, $ff, $ff
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $f1, $f1, $b9, $f9, $99, $81, $81, $83, $a3, $c7, $ff, $ff, $ff, $ff, $ff, $ff
    db $83, $03, $bf, $3f, $bf, $3f, $bf, $3f, $bf, $3f, $ff, $ff, $ff, $ff, $ff, $ff
    db $bd, $99, $bd, $99, $bd, $99, $db, $81, $e7, $c3, $ff, $ff, $ff, $ff, $ff, $ff
    db $e7, $e7, $e7, $e7, $e7, $e7, $e7, $e7, $e7, $e7, $ff, $ff, $ff, $ff, $ff, $ff
    db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $fc, $fc, $fd, $fc, $fd, $fc, $fd, $fc, $fd, $fc, $fd, $fc, $fd, $fc, $fd, $fc
    db $00, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00
    db $7c, $3c, $bd, $7c, $bd, $7c, $bd, $7c, $bd, $7c, $bd, $7c, $bd, $7c, $bd, $7c
    db $7f, $3f, $bf, $7f, $bf, $7f, $bf, $7f, $bf, $7f, $bf, $7f, $bf, $7f, $bf, $7f
    db $fd, $fc, $fd, $fc, $fd, $fc, $fd, $fc, $fd, $fc, $fd, $fc, $fd, $fc, $fe, $fd
    db $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $00, $ff
    db $bd, $7c, $bd, $7c, $bd, $7c, $bd, $7c, $bd, $7c, $bd, $7c, $bd, $7c, $3e, $fd
    db $bf, $7f, $bf, $7f, $bf, $7f, $bf, $7f, $bf, $7f, $bf, $7f, $bf, $7f, $3f, $ff

    ; padding
    ds $40, $00


; ================================================================================================================
; Gfx_1C_5160_Mode1A_State02_Setup
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 4 tiles (64 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: tiles of the hot-spot editor: Mode1A_State02_Setup reads all of them in this build (1,216 bytes, read site of the
; coverage replay of 2026-11-02 with the interrupt-safe sites), also Mode1A_State04_PlaceOrDelete and
; Mode1A_State09_ChangeOrDeleteDialog; byte-equal to the Japanese block, whose note ...
Gfx_1C_5160_Mode1A_State02_Setup::
    INCBIN "data/bank_1c/Gfx_1C_5160_Mode1A_State02_Setup.2bpp" ; $5160, 64 bytes

; ================================================================================================================
; Gfx_1C_51A0_Mode1A_State04_PlaceOrDelete
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 32 tiles (512 bytes, INCBIN)
; Copied by: Mode1A_State04_PlaceOrDelete (to $8de0, $0200 bytes), Mode1A_State09_ChangeOrDeleteDialog (to $8de0,
;     $0200 bytes)
; Shown on: mode $1A state $04 (Select photo / edit the five hot spots - place or delete), mode $1A state $09
;     (Select photo / edit the five hot spots - exit dialog)
; ================================================================================================================
; C: far pointer loaded by Mode1A_State04_PlaceOrDelete, Mode1A_State09_ChangeOrDeleteDialog (ld a,BANK; ld hl,ADDR;
; call banked copy/far call); length 512 from the nearby ld bc. L3 pass 2026-10-26: read in BGB in 6 replay(s) of the
; organic corpus, modes 1A (roms/jp_rev_a/experiments/l3_names/)
Gfx_1C_51A0_Mode1A_State04_PlaceOrDelete::
    INCBIN "data/bank_1c/Gfx_1C_51A0_Mode1A_State04_PlaceOrDelete.2bpp" ; $51A0, 512 bytes

; ================================================================================================================
; Gfx_1C_53A0_Mode1A_State02_Setup
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 38 tiles (608 bytes, INCBIN)
; Copied by: Mode1A_State02_Setup (to $8580, $0280 bytes)
; Shown on: mode $1A state $02 (Select photo / edit the five hot spots - setup)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode1A_State02_Setup (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: read in
; BGB in 10 replay(s) of the organic corpus, modes 1A (roms/jp_rev_a/experiments/l3_names/)
Gfx_1C_53A0_Mode1A_State02_Setup::
    INCBIN "data/bank_1c/Gfx_1C_53A0_Mode1A_State02_Setup.2bpp" ; $53A0, 608 bytes

; ================================================================================================================
; Gfx_1C_5600_Album_ShowPageScreenB
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 2 tiles (32 bytes, INCBIN)
; Copied by: Album_LoadBorderScreen (to $87e0, $0020 bytes), Album_ShowPageScreenB (to $87e0, $0020 bytes),
;     Mode1C_DrawOptionScreen (to $87e0, $0020 bytes), Shoot_DrawOptionPanel (to $87e0, $0020 bytes)
; Shown on: mode $09 state $01 (Album viewer with the edit pages - slider browse), mode $0A state $03 (VIEW album
;     - slider browse), mode $14 state $01 (Live view and shutter - live view), mode $1C state $03 (Print one
;     photo - print main)
; ================================================================================================================
; C: far pointer loaded by Album_ShowPageScreenB, Album_LoadBorderScreen, Shoot_DrawOptionPanel,
; Mode1C_DrawOptionScreen (ld a,BANK; ld hl,ADDR; call banked copy/far call). L3 pass 2026-10-26: read in BGB in 76
; replay(s) of the organic corpus, modes 09 0A 14 1A 1C (roms/jp_rev_a/experiments/l3_names/)
Gfx_1C_5600_Album_ShowPageScreenB::
    INCBIN "data/bank_1c/Gfx_1C_5600_Album_ShowPageScreenB.2bpp" ; $5600, 32 bytes

; ================================================================================================================
; TileGap_1C_5620
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 4 tiles (64 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: 64 bytes of tiles (by eye) between the copied blocks 1C:5600 ($20 bytes) and the digit tiles 1C:5660; bytes equal
; to the Japanese ones; nothing in the code points to it (no instruction operand with its address after a load of its
; bank, no table word, no copy whose range covers it; 2026-11-02); ...
TileGap_1C_5620::
    INCBIN "data/bank_1c/TileGap_1C_5620.2bpp" ; $5620, 64 bytes

; ================================================================================================================
; Gfx_1C_5660_HotSpotEd_CopyNumberTile
; -- cross-references, generated from the code --
; Data: binary (174 bytes, INCBIN)
; Shown on: mode $1A state $05 (Select photo / edit the five hot spots - pick sound), mode $1A state $06 (Select
;     photo / edit the five hot spots - pick effect), mode $1A state $07 (Select photo / edit the five hot spots -
;     pick jump)
; Address taken by: HotSpotEd_CopyNumberTile
; ================================================================================================================
; C: digit table: HotSpotEd_CopyNumberTile (03:74C7) copies 16 bytes (1 tile) from $5660 + digit x 16 (+ B, 0 or a
; small offset); 10 entries = 5660-5700; was followed by Gfx_1C_5670_..._Aux
Gfx_1C_5660_HotSpotEd_CopyNumberTile::
    INCBIN "data/bank_1c/Gfx_1C_5660_HotSpotEd_CopyNumberTile.bin" ; $5660, 174 bytes

; ================================================================================================================
; Gfx_1C_570E_HotSpotEd_ShowJump
; -- cross-references, generated from the code --
; Data: binary (2 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: 18 bytes read by HotSpotEd_ShowJump (from HotSpotEd_PickerSlideIn) and HotSpotEd_CopyNumberTile in this build
; (coverage read sites); byte-equal to Japan (the earlier name TileGap_1C_570E); evidence I (2026-11-02): the Japanese
; label TileGap_1C_570E (1C:570E) is I; that something is never used rests ...
Gfx_1C_570E_HotSpotEd_ShowJump::
    INCBIN "data/bank_1c/Gfx_1C_570E_HotSpotEd_ShowJump.bin" ; $570E, 2 bytes

; ================================================================================================================
; Gfx_1C_5710_HotSpotEd_ShowJump
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 1 tiles (16 bytes, INCBIN)
; Copied by: HotSpotEd_ShowJump (to $8d70, $0010 bytes)
; Shown on: mode $1A state $04 (Select photo / edit the five hot spots - place or delete), mode $1A state $07
;     (Select photo / edit the five hot spots - pick jump), mode $1A state $09 (Select photo / edit the five hot
;     spots - exit dialog)
; ================================================================================================================
; C: far pointer loaded by HotSpotEd_ShowJump (ld a,BANK; ld hl,ADDR; call banked copy/far call); length 16 from the
; nearby ld bc. L3 pass 2026-10-26: read in BGB in 6 replay(s) of the organic corpus, modes 1A
; (roms/jp_rev_a/experiments/l3_names/)
Gfx_1C_5710_HotSpotEd_ShowJump::
    INCBIN "data/bank_1c/Gfx_1C_5710_HotSpotEd_ShowJump.2bpp" ; $5710, 16 bytes

; ================================================================================================================
; Gfx_1C_5720_HotSpotEd_CopyNumberTile
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 4 tiles (64 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: 64 bytes (4 tiles) read by HotSpotEd_CopyNumberTile (from HotSpotEd_ShowSound) in this build, all of them
; (coverage read sites): the sound-number tiles of the hot-spot editor; byte-equal to Japan (the earlier name
; TileGap_1C_5720); evidence I (2026-11-02): the Japanese label TileGap_1C_5720 ...
Gfx_1C_5720_HotSpotEd_CopyNumberTile::
    INCBIN "data/bank_1c/Gfx_1C_5720_HotSpotEd_CopyNumberTile.2bpp" ; $5720, 64 bytes

; ================================================================================================================
; Gfx_1C_5760_HotSpotEd_ShowEffectIcon
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 20 tiles (320 bytes, INCBIN)
; Shown on: mode $1A state $04 (Select photo / edit the five hot spots - place or delete), mode $1A state $06
;     (Select photo / edit the five hot spots - pick effect), mode $1A state $09 (Select photo / edit the five hot
;     spots - exit dialog)
; Address taken by: HotSpotEd_ShowEffect_CopyThumb
; ================================================================================================================
; C: 64-byte entries: 03:74EA-7504 copies 64 bytes from $5760 + A x 64 to $8CF0 (A = byte of the table $D657 indexed
; by $D665, swap a then two shifts left); the icons of the hot-spot editor; the block 57A0-58A0 was
; Gfx_1C_57A0_..._Aux. Extent of the table not known (the extra icons at 5920 are ...
Gfx_1C_5760_HotSpotEd_ShowEffectIcon::
    INCBIN "data/bank_1c/Gfx_1C_5760_HotSpotEd_ShowEffectIcon.2bpp" ; $5760, 320 bytes

; ================================================================================================================
; Gfx_1C_58A0_Mode0C_State02_Setup
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 8 tiles (128 bytes, INCBIN)
; Copied by: Mode0C_State02_Setup (to $8580, $0280 bytes), Mode0F_State05_ConfirmInit (to $8580, $0280 bytes)
; Shown on: mode $0C state $02 (Photo grid then the photo with the pointer hand - setup), mode $0F state $05
;     (Delete which photo? - confirm init)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode0C_State02_Setup, Mode0F_State05_ConfirmInit (roms/jp_rev_a/assets/catalog_jp.csv). L3
; pass 2026-10-26: read in BGB in 33 replay(s) of the organic corpus, modes 0F 1A
; (roms/jp_rev_a/experiments/l3_names/)
Gfx_1C_58A0_Mode0C_State02_Setup::
    INCBIN "data/bank_1c/Gfx_1C_58A0_Mode0C_State02_Setup.2bpp" ; $58A0, 128 bytes

; ================================================================================================================
; Unused_TCRF_HotSpotEffectIcons_Extra_Gfx
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 32 tiles (512 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: TCRF unused graphics: the 8 extra hot-spot effect icons (32 tiles); on screen only in runs that force the effect
; number above 7 (README 16.8, 16.24). L3 pass 2026-10-26: copied to VRAM with the block around it (read in BGB in 33
; replay(s) of the organic corpus, modes 0F) but never displayed, as ...
Unused_TCRF_HotSpotEffectIcons_Extra_Gfx::
    INCBIN "data/bank_1c/Unused_TCRF_HotSpotEffectIcons_Extra_Gfx.2bpp" ; $5920, 512 bytes

; ================================================================================================================
; Gfx_1C_5B20_Parlor_LoadPage_Cont
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 4 tiles (64 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: continues the span of Gfx_1C_58A0_Mode0C_State02_Setup (the label before the TCRF-unused block); L3 relabel-top:
; read here by Parlor_LoadPage (22), not by Mode0C_State02_Setup; the earlier name
; Gfx_1C_5B20_Mode0C_State02_Setup_Cont; evidence I (2026-11-02): the Japanese label ...
Gfx_1C_5B20_Parlor_LoadPage_Cont::
    INCBIN "data/bank_1c/Gfx_1C_5B20_Parlor_LoadPage_Cont.2bpp" ; $5B20, 64 bytes

; ================================================================================================================
; Gfx_1C_5B60_Mode0C_State02_Setup
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 2 tiles (32 bytes, INCBIN)
; Copied by: Mode0C_State02_Setup (to $8660, $0060 bytes), Mode0F_State05_ConfirmInit (to $8660, $0060 bytes)
; Shown on: mode $0C state $02 (Photo grid then the photo with the pointer hand - setup), mode $0F state $05
;     (Delete which photo? - confirm init)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode0C_State02_Setup, Mode0F_State05_ConfirmInit (roms/jp_rev_a/assets/catalog_jp.csv). L3
; pass 2026-10-26: read in BGB in 33 replay(s) of the organic corpus, modes 0F (roms/jp_rev_a/experiments/l3_names/)
Gfx_1C_5B60_Mode0C_State02_Setup::
    INCBIN "data/bank_1c/Gfx_1C_5B60_Mode0C_State02_Setup.2bpp" ; $5B60, 32 bytes

; ================================================================================================================
; Gfx_1C_5B80_Mode09_State02_PhotoArrows
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 4 tiles (64 bytes, INCBIN)
; Copied by: Mode09_State02_PhotoArrows (to $8680, $0040 bytes), Mode0A_State04_PhotoArrows (to $8680, $0040
;     bytes), Mode14_State04_OptionsPage (to $8680, $0040 bytes), Mode1A_State02_Setup (to $8680, $0040 bytes),
;     Mode1C_State04_OptionsMenu (to $8680, $0040 bytes)
; Shown on: mode $09 state $02 (Album viewer with the edit pages - photo arrows), mode $0A state $04 (VIEW album -
;     photo arrows), mode $14 state $04 (Live view and shutter - options page), mode $1A state $02 (Select photo /
;     edit the five hot spots - setup), mode $1C state $04 (Print one photo - options menu)
; ================================================================================================================
; C: far pointer loaded by Mode1A_State02_Setup, Mode09_State02_PhotoArrows, Mode0A_State04_PhotoArrows,
; Mode14_State04_OptionsPage, Mode1C_State04_OptionsMenu (ld a,BANK; ld hl,ADDR; call banked copy/far call). L3 pass
; 2026-10-26: read in BGB in 66 replay(s) of the organic corpus, modes 09 0A 0F 14 1A ...
Gfx_1C_5B80_Mode09_State02_PhotoArrows::
    INCBIN "data/bank_1c/Gfx_1C_5B80_Mode09_State02_PhotoArrows.2bpp" ; $5B80, 64 bytes

; ================================================================================================================
; TileGap_1C_5BC0
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 2 tiles (32 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: 32 bytes = two tiles of the hand-cursor family of its neighbours (by eye), between the copies of 1C:5B80 and
; 1C:5BE0; bytes equal to the Japanese ones; nothing in the code points to it (no instruction operand with its address
; after a load of its bank, no table word, no copy whose range covers it; ...
TileGap_1C_5BC0::
    INCBIN "data/bank_1c/TileGap_1C_5BC0.2bpp" ; $5BC0, 32 bytes

; ================================================================================================================
; Gfx_1C_5BE0_Mode09_State02_PhotoArrows
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 4 tiles (64 bytes, INCBIN)
; Copied by: Mode09_State02_PhotoArrows (to $8680, $0040 bytes), Mode0A_State04_PhotoArrows (to $8680, $0040
;     bytes), Mode14_State04_OptionsPage (to $8680, $0040 bytes)
; Shown on: mode $09 state $02 (Album viewer with the edit pages - photo arrows), mode $0A state $04 (VIEW album -
;     photo arrows), mode $14 state $04 (Live view and shutter - options page)
; ================================================================================================================
; C: far pointer loaded by Mode09_State02_PhotoArrows, Mode0A_State04_PhotoArrows, Mode14_State04_OptionsPage (ld
; a,BANK; ld hl,ADDR; call banked copy/far call); length 64 from the nearby ld bc. L3 pass 2026-10-26: read in BGB in
; 48 replay(s) of the organic corpus, modes 09 0A 14 ...
Gfx_1C_5BE0_Mode09_State02_PhotoArrows::
    INCBIN "data/bank_1c/Gfx_1C_5BE0_Mode09_State02_PhotoArrows.2bpp" ; $5BE0, 64 bytes

; ================================================================================================================
; Gfx_1C_5C20_Mode09_State02_PhotoArrows_Aux
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 4 tiles (64 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: tile data with no direct pointer in the code (, same bank/neighbour of Mode09_State02_PhotoArrows); classified
; from its content - see sym_unconclusive. Owner (review page, 2026-10-13): graphic, by eye.
Gfx_1C_5C20_Mode09_State02_PhotoArrows_Aux::
    INCBIN "data/bank_1c/Gfx_1C_5C20_Mode09_State02_PhotoArrows_Aux.2bpp" ; $5C20, 64 bytes

; ================================================================================================================
; Gfx_1C_5C60_Mode0C_State02_Setup
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 2 tiles (32 bytes, INCBIN)
; Copied by: Mode0C_State02_Setup (to $8760, $0060 bytes), Mode0F_State05_ConfirmInit (to $8760, $0060 bytes)
; Shown on: mode $0C state $02 (Photo grid then the photo with the pointer hand - setup), mode $0F state $05
;     (Delete which photo? - confirm init)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode0C_State02_Setup, Mode0F_State05_ConfirmInit (roms/jp_rev_a/assets/catalog_jp.csv). L3
; pass 2026-10-26: read in BGB in 33 replay(s) of the organic corpus, modes 0F (roms/jp_rev_a/experiments/l3_names/)
Gfx_1C_5C60_Mode0C_State02_Setup::
    INCBIN "data/bank_1c/Gfx_1C_5C60_Mode0C_State02_Setup.2bpp" ; $5C60, 32 bytes

; ================================================================================================================
; Gfx_1C_5C80_Mode09_State02_PhotoArrows
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 4 tiles (64 bytes, INCBIN)
; Copied by: Mode09_State02_PhotoArrows (to $8780, $0040 bytes), Mode0A_State04_PhotoArrows (to $8780, $0040
;     bytes), Mode14_State04_OptionsPage (to $8780, $0040 bytes), Mode1A_State02_Setup (to $8780, $0040 bytes),
;     Mode1C_State04_OptionsMenu (to $8780, $0040 bytes)
; Shown on: mode $09 state $02 (Album viewer with the edit pages - photo arrows), mode $0A state $04 (VIEW album -
;     photo arrows), mode $14 state $04 (Live view and shutter - options page), mode $1A state $02 (Select photo /
;     edit the five hot spots - setup), mode $1C state $04 (Print one photo - options menu)
; ================================================================================================================
; C: far pointer loaded by Mode1A_State02_Setup, Mode09_State02_PhotoArrows, Mode0A_State04_PhotoArrows,
; Mode14_State04_OptionsPage, Mode1C_State04_OptionsMenu (ld a,BANK; ld hl,ADDR; call banked copy/far call). L3 pass
; 2026-10-26: read in BGB in 66 replay(s) of the organic corpus, modes 09 0A 0F 14 1A ...
Gfx_1C_5C80_Mode09_State02_PhotoArrows::
    INCBIN "data/bank_1c/Gfx_1C_5C80_Mode09_State02_PhotoArrows.2bpp" ; $5C80, 64 bytes

; ================================================================================================================
; TileGap_1C_5CC0
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 2 tiles (32 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: 32 bytes = two hand-cursor tiles (by eye) between the copies of 1C:5C80 and 1C:5CE0; bytes equal to the Japanese
; ones; nothing in the code points to it (no instruction operand with its address after a load of its bank, no table
; word, no copy whose range covers it; 2026-11-02); evidence I ...
TileGap_1C_5CC0::
    INCBIN "data/bank_1c/TileGap_1C_5CC0.2bpp" ; $5CC0, 32 bytes

; ================================================================================================================
; Gfx_1C_5CE0_Mode09_State02_PhotoArrows
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 4 tiles (64 bytes, INCBIN)
; Copied by: Mode09_State02_PhotoArrows (to $8780, $0040 bytes), Mode0A_State04_PhotoArrows (to $8780, $0040
;     bytes), Mode14_State04_OptionsPage (to $8780, $0040 bytes)
; Shown on: mode $09 state $02 (Album viewer with the edit pages - photo arrows), mode $0A state $04 (VIEW album -
;     photo arrows), mode $14 state $04 (Live view and shutter - options page)
; ================================================================================================================
; C: far pointer loaded by Mode09_State02_PhotoArrows, Mode0A_State04_PhotoArrows, Mode14_State04_OptionsPage (ld
; a,BANK; ld hl,ADDR; call banked copy/far call); length 64 from the nearby ld bc. L3 pass 2026-10-26: read in BGB in
; 48 replay(s) of the organic corpus, modes 09 0A 14 ...
Gfx_1C_5CE0_Mode09_State02_PhotoArrows::
    INCBIN "data/bank_1c/Gfx_1C_5CE0_Mode09_State02_PhotoArrows.2bpp" ; $5CE0, 64 bytes

; ================================================================================================================
; TileGap_1C_5D20
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 4 tiles (64 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: 64 bytes of tiles (by eye) between the copy of 1C:5CE0 and 1C:5D60; bytes equal to the Japanese ones; nothing in
; the code points to it (no instruction operand with its address after a load of its bank, no table word, no copy
; whose range covers it; 2026-11-02); evidence I (2026-11-02): the Japanese ...
TileGap_1C_5D20::
    INCBIN "data/bank_1c/TileGap_1C_5D20.2bpp" ; $5D20, 64 bytes

; ================================================================================================================
; Gfx_1C_5D60_Mode1A_State04_PlaceOrDelete
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 12 tiles (192 bytes, INCBIN)
; Copied by: HotSpotEd_ShowJumpThumb (to $8c30, $00c0 bytes), Mode1A_State04_PlaceOrDelete (to $8c30, $00c0
;     bytes), Mode1A_State09_ChangeOrDeleteDialog (to $8c30, $00c0 bytes)
; Shown on: mode $1A state $04 (Select photo / edit the five hot spots - place or delete), mode $1A state $07
;     (Select photo / edit the five hot spots - pick jump), mode $1A state $09 (Select photo / edit the five hot
;     spots - exit dialog)
; ================================================================================================================
; C: far pointer loaded by HotSpotEd_ShowJumpThumb, Mode1A_State04_PlaceOrDelete, Mode1A_State09_ChangeOrDeleteDialog
; (ld a,BANK; ld hl,ADDR; call banked copy/far call); length 192 from the nearby ld bc. L3 pass 2026-10-26: read in
; BGB in 6 replay(s) of the organic corpus, modes 1A ...
Gfx_1C_5D60_Mode1A_State04_PlaceOrDelete::
    INCBIN "data/bank_1c/Gfx_1C_5D60_Mode1A_State04_PlaceOrDelete.2bpp" ; $5D60, 192 bytes

; ================================================================================================================
; Gfx_1C_5E20_Mode1A_State04_PlaceOrDelete
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 4 tiles (64 bytes, INCBIN)
; Copied by: HotSpotEd_ShowJumpThumb (to $8da0, $0040 bytes), Mode1A_State04_PlaceOrDelete (to $8da0, $0040
;     bytes), Mode1A_State09_ChangeOrDeleteDialog (to $8da0, $0040 bytes)
; Shown on: mode $1A state $04 (Select photo / edit the five hot spots - place or delete), mode $1A state $07
;     (Select photo / edit the five hot spots - pick jump), mode $1A state $09 (Select photo / edit the five hot
;     spots - exit dialog)
; ================================================================================================================
; C: far pointer loaded by HotSpotEd_ShowJumpThumb, Mode1A_State04_PlaceOrDelete, Mode1A_State09_ChangeOrDeleteDialog
; (ld a,BANK; ld hl,ADDR; call banked copy/far call); length 64 from the nearby ld bc. L3 pass 2026-10-26: read in BGB
; in 6 replay(s) of the organic corpus, modes 1A ...
Gfx_1C_5E20_Mode1A_State04_PlaceOrDelete::
    INCBIN "data/bank_1c/Gfx_1C_5E20_Mode1A_State04_PlaceOrDelete.2bpp" ; $5E20, 64 bytes

; ================================================================================================================
; Gfx_1C_5E60_Link_ShowScreenA
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 113 tiles (1808 bytes, INCBIN)
; Copied by: Link_ShowScreenA (to $9000, $0800 bytes), Link_ShowScreenB (to $9000, $0800 bytes)
; Shown on: mode $0E state $09 (Link-cable exchange - exchange done a), mode $0E state $11 (Link-cable exchange -
;     exchange done b)
; ================================================================================================================
; C: copied to VRAM/WRAM by Link_ShowScreenA, Link_ShowScreenB (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass
; 2026-10-26: no organic run reached it (BGB replays, BGB scenarios, core organic runs); C from the code: tiles loaded
; by Link_ShowScreenA and Link_ShowScreenB (07:4B0F / 4B74, $800 B to $9000); ...
Gfx_1C_5E60_Link_ShowScreenA::
    INCBIN "data/bank_1c/Gfx_1C_5E60_Link_ShowScreenA.2bpp" ; $5E60, 1808 bytes

; ================================================================================================================
; Gfx_1C_6570_Link_ShowScreenA
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 15 tiles (240 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: copied to VRAM/WRAM by Link_ShowScreenA, Link_ShowScreenB (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass
; 2026-10-26: no organic run reached it (BGB replays, BGB scenarios, core organic runs); C from the code: tiles loaded
; by Link_ShowScreenA and Link_ShowScreenB (07:4B1D / 4B82, $700 B to $8800); ...
Gfx_1C_6570_Link_ShowScreenA::
    INCBIN "data/bank_1c/Gfx_1C_6570_Link_ShowScreenA.2bpp" ; $6570, 240 bytes

; ================================================================================================================
; Gfx_1C_6660_Link_ShowScreenA
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 111 tiles (1776 bytes, INCBIN)
; Copied by: Link_ShowScreenA (to $8800, $0700 bytes), Link_ShowScreenB (to $8800, $0700 bytes)
; Shown on: mode $0E state $09 (Link-cable exchange - exchange done a), mode $0E state $11 (Link-cable exchange -
;     exchange done b)
; ================================================================================================================
; C: loaded by Mem_CopyFromBank at 07:4AE3: Gfx $700 bytes to $8800 (this build's trace)
Gfx_1C_6660_Link_ShowScreenA::
    INCBIN "data/bank_1c/Gfx_1C_6660_Link_ShowScreenA.2bpp" ; $6660, 1776 bytes

; ================================================================================================================
; Gfx_1C_6D50_Link_ShowScreenB
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 1 tiles (16 bytes, INCBIN)
; Copied by: Link_ShowScreenA (to $8ff0, $0010 bytes), Link_ShowScreenB (to $8ff0, $0010 bytes)
; Shown on: mode $0E state $09 (Link-cable exchange - exchange done a), mode $0E state $11 (Link-cable exchange -
;     exchange done b)
; ================================================================================================================
; C: far pointer loaded by Link_ShowScreenA, Link_ShowScreenB (ld a,BANK; ld hl,ADDR; call banked copy/far call). L3
; pass 2026-10-26: no organic run reached it (BGB replays, BGB scenarios, core organic runs); C from the code: tile
; loaded by Link_ShowScreenA and Link_ShowScreenB (07:4B2B / 4B90, 16 B to ...
Gfx_1C_6D50_Link_ShowScreenB::
    INCBIN "data/bank_1c/Gfx_1C_6D50_Link_ShowScreenB.2bpp" ; $6D50, 16 bytes

; ================================================================================================================
; Data_1C_6D60_Mode1F_State07_QuitPanel
; -- cross-references, generated from the code --
; Data: 128 bytes
; Copied by: Mode1F_State08_EditPagesSetup (to $9000, $0500 bytes), Mode1F_State08_EditPagesSetup (to
;     wLevelTileStaging, $0080 bytes)
; Shown on: mode $1F state $08 (D.J. - edit pages setup)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode1F_State08_EditPagesSetup (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26:
; not reached by the 206 BGB replays; read in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz, first read in mode 1F)
Data_1C_6D60_Mode1F_State07_QuitPanel::
    db $00, $ff, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $55, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $ff, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $55, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $ff
    db $00, $ff, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $55, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $ff, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $55, $00
    db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $ff


; ================================================================================================================
; Gfx_1C_6D60_Mode1F_State07_QuitPanel_Part6DE0
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 8 tiles (128 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode1F_State07_QuitPanel (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: not
; reached by the 206 BGB replays; read in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz, first read in mode 1F)
Gfx_1C_6D60_Mode1F_State07_QuitPanel_Part6DE0::
    INCBIN "data/bank_1c/Gfx_1C_6D60_Mode1F_State07_QuitPanel_Part6DE0.2bpp" ; $6DE0, 128 bytes

; ================================================================================================================
; Src_1C_6E60_Mode1F_State08_EditPagesSetup
; -- cross-references, generated from the code --
; Data: binary (256 bytes, INCBIN)
; Copied by: Mode1F_State08_EditPagesSetup (to wLevelTileStaging + $80, $0080 bytes)
; Shown on: mode $1F state $08 (D.J. - edit pages setup)
; ================================================================================================================
; C: far pointer loaded by Mode1F_State08_EditPagesSetup (ld a,BANK; ld hl,ADDR; call banked copy/far call). L3 pass
; 2026-10-26: not reached by the 206 BGB replays; read in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz, first read in mode 1F)
Src_1C_6E60_Mode1F_State08_EditPagesSetup::
    INCBIN "data/bank_1c/Src_1C_6E60_Mode1F_State08_EditPagesSetup.bin" ; $6E60, 256 bytes

; ================================================================================================================
; Src_1C_6F60_Mode1F_State08_EditPagesSetup
; -- cross-references, generated from the code --
; Data: binary (256 bytes, INCBIN)
; Copied by: Mode1F_State08_EditPagesSetup (to wLevelTileStaging + $100, $0080 bytes)
; Shown on: mode $1F state $08 (D.J. - edit pages setup)
; ================================================================================================================
; C: far pointer loaded by Mode1F_State08_EditPagesSetup (ld a,BANK; ld hl,ADDR; call banked copy/far call). L3 pass
; 2026-10-26: not reached by the 206 BGB replays; read in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz, first read in mode 1F)
Src_1C_6F60_Mode1F_State08_EditPagesSetup::
    INCBIN "data/bank_1c/Src_1C_6F60_Mode1F_State08_EditPagesSetup.bin" ; $6F60, 256 bytes

; ================================================================================================================
; Src_1C_7060_Mode1F_State08_EditPagesSetup
; -- cross-references, generated from the code --
; Data: binary (512 bytes, INCBIN)
; Copied by: Mode1F_State08_EditPagesSetup (to wLevelTileStaging + $180, $0080 bytes)
; Shown on: mode $1F state $08 (D.J. - edit pages setup)
; ================================================================================================================
; C: far pointer loaded by Mode1F_State08_EditPagesSetup (ld a,BANK; ld hl,ADDR; call banked copy/far call). L3 pass
; 2026-10-26: not reached by the 206 BGB replays; read in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz, first read in mode 1F)
Src_1C_7060_Mode1F_State08_EditPagesSetup::
    INCBIN "data/bank_1c/Src_1C_7060_Mode1F_State08_EditPagesSetup.bin" ; $7060, 512 bytes

; ================================================================================================================
; Gfx_1C_7260_Mode1F_State08_EditPagesSetup
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 96 tiles (1536 bytes, INCBIN)
; Copied by: Mode1F_State08_EditPagesSetup (to $8a00, $0600 bytes)
; Shown on: mode $1F state $08 (D.J. - edit pages setup)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode1F_State08_EditPagesSetup (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26:
; not reached by the 206 BGB replays; read in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz, first read in mode 1F)
Gfx_1C_7260_Mode1F_State08_EditPagesSetup::
    INCBIN "data/bank_1c/Gfx_1C_7260_Mode1F_State08_EditPagesSetup.2bpp" ; $7260, 1536 bytes

; ================================================================================================================
; Gfx_1C_7860_Mode1F_State08_EditPagesSetup
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 64 tiles (1024 bytes, INCBIN)
; Copied by: Mode1F_State08_EditPagesSetup (to $8400, $0400 bytes)
; Shown on: mode $1F state $08 (D.J. - edit pages setup)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode1F_State08_EditPagesSetup (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26:
; not reached by the 206 BGB replays; read in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz, first read in mode 1F); C: the bytes changed but ...
Gfx_1C_7860_Mode1F_State08_EditPagesSetup::
    INCBIN "data/bank_1c/Gfx_1C_7860_Mode1F_State08_EditPagesSetup.2bpp" ; $7860, 1024 bytes

; ================================================================================================================
; Map_1C_7C60_Mode08_CreditsReal
; -- cross-references, generated from the code --
; Data: tile map, 5 rows of 32 (160 bytes, INCBIN)
; Copied by: Mode08_CreditsReal (to $9800, $0240 bytes)
; Shown on: mode $08 state $12 (USER - credits entry)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode08_CreditsReal (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: read in BGB
; in 6 replay(s) of the organic corpus, modes 08 (roms/jp_rev_a/experiments/l3_names/)
Map_1C_7C60_Mode08_CreditsReal::
    INCBIN "data/bank_1c/Map_1C_7C60_Mode08_CreditsReal.tilemap" ; $7C60, 160 bytes

; ================================================================================================================
; Map_1C_7D00_Mode08_State13_CreditsPageA
; -- cross-references, generated from the code --
; Data: tile map, 13 rows of 32 (416 bytes, INCBIN)
; Copied by: Mode08_State13_CreditsPageA (to $98a0, $0160 bytes)
; Shown on: mode $08 state $13 (USER - credits page a)
; ================================================================================================================
; C: far pointer loaded by Mode08_State13_CreditsPageA (ld a,BANK; ld hl,ADDR; call banked copy/far call). L3 pass
; 2026-10-26: read in BGB in 6 replay(s) of the organic corpus, modes 08 (roms/jp_rev_a/experiments/l3_names/)
Map_1C_7D00_Mode08_State13_CreditsPageA::
    INCBIN "data/bank_1c/Map_1C_7D00_Mode08_State13_CreditsPageA.tilemap" ; $7D00, 416 bytes

; ================================================================================================================
; Map_1C_7EA0_Mode08_State13_CreditsPageA
; -- cross-references, generated from the code --
; Data: tile map, 11 rows of 32 (352 bytes, INCBIN)
; Copied by: Mode08_State13_CreditsPageA (to $98a0, $0160 bytes)
; Shown on: mode $08 state $13 (USER - credits page a)
; ================================================================================================================
; C: far pointer loaded by Mode08_State13_CreditsPageA (ld a,BANK; ld hl,ADDR; call banked copy/far call); length 352
; from the nearby ld bc. L3 pass 2026-10-26: read in BGB in 5 replay(s) of the organic corpus, modes 08
; (roms/jp_rev_a/experiments/l3_names/)
Map_1C_7EA0_Mode08_State13_CreditsPageA::
    INCBIN "data/bank_1c/Map_1C_7EA0_Mode08_State13_CreditsPageA.tilemap" ; $7EA0, 352 bytes
