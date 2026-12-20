; Pocket Camera Hello Kitty (Japan), bank $2F. Written by tools/make_source.py from roms/hello_kitty/pocketcamera_kitty.sym and the tables of
; roms/hello_kitty/disasm/ (mgbdis + tools/sym_fix.py). The comment of a label is its tag (C / I / ?) and note; `; $XXXX` is the ROM address.


SECTION "ROM Bank $02f", ROMX[$4000], BANK[$2f]


; ================================================================================================================
; Frame_2F_4000_Mode02_TakePhotos_State01
; -- cross-references, generated from the code --
; Data: binary (7168 bytes, INCBIN)
; Shown on: mode $0F state $00
; Listed in: FrameCorner_Draw_Tbl41CE
; ================================================================================================================
; C: read in the runs by Copy_Unrolled_B; first read on the screen Mode02_TakePhotos_State01
; (trace/read_screens_kitty*.npz); kind T_FRM from the evidence of tools/kitty_layout_kinds.py
Frame_2F_4000_Mode02_TakePhotos_State01::
    INCBIN "data/bank_2f/Frame_2F_4000_Mode02_TakePhotos_State01.bin" ; $4000, 7168 bytes

; ================================================================================================================
; Gfx_2F_5C00_Mode02_TakePhotos_State08
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 94 tiles (1504 bytes, INCBIN)
; Shown on: mode $02 state $00, mode $02 state $04, mode $02 state $09, mode $02 state $0B, mode $02 state $0D,
;     mode $03 state $04 (+ 18 more)
; Listed in: FrameRec_LoadMap_Tbl6AC5, Src_05_68D7_Mode02_TakePhotos_State01
; ================================================================================================================
; C: read in the runs by Vram_CopyHBlank; first read on the screen Mode02_TakePhotos_State08
; (trace/read_screens_kitty*.npz); kind T_UI from the evidence of tools/kitty_layout_kinds.py; the rest of
; Data_2F_4000 after a leftover stretch
Gfx_2F_5C00_Mode02_TakePhotos_State08::
    INCBIN "data/bank_2f/Gfx_2F_5C00_Mode02_TakePhotos_State08.2bpp" ; $5C00, 1504 bytes

; ================================================================================================================
; Gfx_2F_61E0_Mode09_ExchangeCommunicating_State0C
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 93 tiles (1488 bytes, INCBIN)
; Shown on: mode $02 state $00, mode $02 state $04, mode $02 state $09, mode $02 state $0B, mode $02 state $0D,
;     mode $03 state $04 (+ 18 more)
; Listed in: Src_05_68D7_Mode02_TakePhotos_State01
; ================================================================================================================
; C: 32 tiles (2F:61E0-63DF, white kana and icons on black) inside the tile set of frame record $28: record $28 of the
; frame table 05:69E7 is {2F:5FF0 tiles, 35:7C40 map}, and FrameRec_LoadTilesScreenOff (00:0942) copies its $5E0 bytes
; (2F:5FF0-65CF) to $8A00 when Mode09_State0C (06:6B44, ld a,$28) ...
Gfx_2F_61E0_Mode09_ExchangeCommunicating_State0C::
    INCBIN "data/bank_2f/Gfx_2F_61E0_Mode09_ExchangeCommunicating_State0C.2bpp" ; $61E0, 1488 bytes

; ================================================================================================================
; Gfx_2F_67B0_Mode06_Printing_State18
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 28 tiles (448 bytes, INCBIN)
; Shown on: mode $06 state $18, mode $06 state $19
; Listed in: Mode06_State18, Mode06_State19
; ================================================================================================================
; C: named by the code of Mode06_State18, Mode06_State19 (01:7230 01:728D); read in the runs by Copy_DEtoHL; first
; read on the screen Mode14_MessageScreen_State01 (trace/read_screens_kitty*.npz); kind T_UI from the evidence of
; tools/kitty_layout_kinds.py
Gfx_2F_67B0_Mode06_Printing_State18::
    INCBIN "data/bank_2f/Gfx_2F_67B0_Mode06_Printing_State18.2bpp" ; $67B0, 448 bytes

; ================================================================================================================
; Gfx_2F_6970_Mode06_Printing_State18
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 5 tiles (80 bytes, INCBIN)
; Shown on: mode $06 state $18, mode $06 state $19
; Listed in: Mode06_State18, Mode06_State19
; ================================================================================================================
; C: named by the code of Mode06_State18, Mode06_State19 (01:7252 01:72AF); read in the runs by Copy_DEtoHL; first
; read on the screen Mode14_MessageScreen_State01 (trace/read_screens_kitty*.npz); kind T_UI from the evidence of
; tools/kitty_layout_kinds.py
Gfx_2F_6970_Mode06_Printing_State18::
    INCBIN "data/bank_2f/Gfx_2F_6970_Mode06_Printing_State18.2bpp" ; $6970, 80 bytes

; ================================================================================================================
; Map_2F_69C0_Mode14_MessageScreen_State01
; -- cross-references, generated from the code --
; Data: tile map, 48 bytes (48 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: read in the runs by Copy_DEtoHL; first read on the screen Mode14_MessageScreen_State01
; (trace/read_screens_kitty*.npz); kind MAP from the evidence of tools/kitty_layout_kinds.py; the rest of Map_2F_6970
; after a leftover stretch
Map_2F_69C0_Mode14_MessageScreen_State01::
    INCBIN "data/bank_2f/Map_2F_69C0_Mode14_MessageScreen_State01.tilemap" ; $69C0, 48 bytes

; ================================================================================================================
; Gfx_2F_69F0_Mode06_Printing_State1F
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 2 tiles (32 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: read in the runs by Vram_CopyHBlank; first read on the screen Mode06_Printing_State1F
; (trace/read_screens_kitty*.npz); kind T_UI from the evidence of tools/kitty_layout_kinds.py; the rest of Map_2F_6970
; after a leftover stretch
Gfx_2F_69F0_Mode06_Printing_State1F::
    INCBIN "data/bank_2f/Gfx_2F_69F0_Mode06_Printing_State1F.2bpp" ; $69F0, 32 bytes

; ================================================================================================================
; Map_2F_6A10_Mode06_Printing_State1F
; -- cross-references, generated from the code --
; Data: tile map, 3 rows of 32 (96 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: read in the runs by Vram_CopyHBlank; first read on the screen Mode06_Printing_State1F
; (trace/read_screens_kitty*.npz); kind MAP from the evidence of tools/kitty_layout_kinds.py; the rest of Map_2F_6970
; after a leftover stretch
Map_2F_6A10_Mode06_Printing_State1F::
    INCBIN "data/bank_2f/Map_2F_6A10_Mode06_Printing_State1F.tilemap" ; $6A10, 96 bytes

; ================================================================================================================
; Map_2F_6A70_Mode06_Printing_State18
; -- cross-references, generated from the code --
; Data: tile map, 8 rows of 32 (256 bytes, INCBIN)
; Shown on: mode $06 state $18, mode $06 state $19
; Listed in: Mode06_State18, Mode06_State19
; ================================================================================================================
; C: named by the code of Mode06_State18, Mode06_State19 (01:7246 01:72A3); read in the runs by Copy_DEtoHL; first
; read on the screen Mode06_Printing_State1C (trace/read_screens_kitty*.npz); kind MAP from the evidence of
; tools/kitty_layout_kinds.py
Map_2F_6A70_Mode06_Printing_State18::
    INCBIN "data/bank_2f/Map_2F_6A70_Mode06_Printing_State18.tilemap" ; $6A70, 256 bytes

; ================================================================================================================
; Gfx_2F_6B70_Mode0A_NameCard_State01
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 329 tiles (5264 bytes, INCBIN)
; Shown on: mode $06 state $10, mode $06 state $11, mode $06 state $12, mode $06 state $13, mode $06 state $14,
;     mode $06 state $15 (+ 2 more)
; Listed in: FrameRec_LoadMap_Tbl6AC5, FrameRec_LoadTiles_Tbl6AAD, Print_LoadItemPicture_Tbl69DD
; ================================================================================================================
; C: read in the runs by Vram_CopyHBlank; first read on the screen Mode0A_NameCard_State01
; (trace/read_screens_kitty*.npz); kind T_UI from the evidence of tools/kitty_layout_kinds.py
Gfx_2F_6B70_Mode0A_NameCard_State01::
    INCBIN "data/bank_2f/Gfx_2F_6B70_Mode0A_NameCard_State01.2bpp" ; $6B70, 5264 bytes
