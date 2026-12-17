; Pocket Camera Hello Kitty (Japan), bank $1F. Written by tools/make_source.py from roms/hello_kitty/pocketcamera_kitty.sym and the tables of
; roms/hello_kitty/disasm/ (mgbdis + tools/sym_fix.py). The comment of a label is its tag (C / I / ?) and note; `; $XXXX` is the ROM address.


SECTION "ROM Bank $01f", ROMX[$4000], BANK[$1f]


; ================================================================================================================
; Gfx_1F_4000_Mode11_StrawberryChannel_State07
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 896 tiles (14336 bytes, INCBIN)
; Shown on: mode $11 state $00, mode $11 state $04
; Listed in: StrawberryCh_PieceRecords
; ================================================================================================================
; C: read in the runs by Copy_Unrolled_B; first read on the screen Mode11_StrawberryChannel_State07
; (trace/read_screens_kitty*.npz); kind T_UI from the evidence of tools/kitty_layout_kinds.py
Gfx_1F_4000_Mode11_StrawberryChannel_State07::
    INCBIN "data/bank_1f/Gfx_1F_4000_Mode11_StrawberryChannel_State07.2bpp" ; $4000, 14336 bytes

; ================================================================================================================
; Map_1F_7800_Mode03_ViewAlbum_State02
; -- cross-references, generated from the code --
; Data: tile map, 32 rows of 32 (1024 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: read in the runs by Vram_CopyHBlank; first read on the screen Mode03_ViewAlbum_State02
; (trace/read_screens_kitty*.npz); kind MAP from the evidence of tools/kitty_layout_kinds.py; the rest of Data_1F_4000
; after a leftover stretch
Map_1F_7800_Mode03_ViewAlbum_State02::
    INCBIN "data/bank_1f/Map_1F_7800_Mode03_ViewAlbum_State02.tilemap" ; $7800, 1024 bytes

; ================================================================================================================
; Map_1F_7C00_Mode03_ViewAlbum_State02
; -- cross-references, generated from the code --
; Data: tile map, 32 rows of 32 (1024 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: read in the runs by Vram_CopyHBlank; first read on the screen Mode03_ViewAlbum_State02
; (trace/read_screens_kitty*.npz); kind MAP from the evidence of tools/kitty_layout_kinds.py
Map_1F_7C00_Mode03_ViewAlbum_State02::
    INCBIN "data/bank_1f/Map_1F_7C00_Mode03_ViewAlbum_State02.tilemap" ; $7C00, 1024 bytes
