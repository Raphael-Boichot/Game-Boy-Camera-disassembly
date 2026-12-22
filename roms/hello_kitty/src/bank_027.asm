; Pocket Camera Hello Kitty (Japan), bank $27. Written by tools/make_source.py from roms/hello_kitty/pocketcamera_kitty.sym and the tables of
; roms/hello_kitty/disasm/ (mgbdis + tools/sym_fix.py). The comment of a label is its tag (C / I / ?) and note; `; $XXXX` is the ROM address.


SECTION "ROM Bank $027", ROMX[$4000], BANK[$27]


; ================================================================================================================
; Gfx_27_4000_Mode11_StrawberryChannel_State07
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 862 tiles (13792 bytes, INCBIN)
; Shown on: mode $11 state $00, mode $11 state $04
; Listed in: FrameRec_LoadTiles_Tbl6AAD, StrawberryCh_PieceRecords
; ================================================================================================================
; C: read in the runs by Copy_Unrolled_B, Copy_DEtoHL, Vram_CopyHBlank; first read on the screen
; Mode11_StrawberryChannel_State07 (trace/read_screens_kitty*.npz); kind T_UI from the evidence of
; tools/kitty_layout_kinds.py
Gfx_27_4000_Mode11_StrawberryChannel_State07::
    INCBIN "data/bank_27/Gfx_27_4000_Mode11_StrawberryChannel_State07.2bpp" ; $4000, 13792 bytes

; ================================================================================================================
; Gfx_27_75E0_Mode0A_NameCard_State03
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 162 tiles (2592 bytes, INCBIN)
; Shown on: mode $06 state $10, mode $06 state $11, mode $06 state $12, mode $06 state $13, mode $06 state $14,
;     mode $06 state $15 (+ 2 more)
; Listed in: FrameRec_LoadMap_Tbl6AC5, Print_LoadItemPicture_Tbl69DD
; ================================================================================================================
; C: read in the runs by Vram_CopyHBlank; first read on the screen Mode0A_NameCard_State03
; (trace/read_screens_kitty*.npz); kind T_UI from the evidence of tools/kitty_layout_kinds.py
Gfx_27_75E0_Mode0A_NameCard_State03::
    INCBIN "data/bank_27/Gfx_27_75E0_Mode0A_NameCard_State03.2bpp" ; $75E0, 2592 bytes
