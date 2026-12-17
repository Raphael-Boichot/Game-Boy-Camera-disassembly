; Pocket Camera Hello Kitty (Japan), bank $2C. Written by tools/make_source.py from roms/hello_kitty/pocketcamera_kitty.sym and the tables of
; roms/hello_kitty/disasm/ (mgbdis + tools/sym_fix.py). The comment of a label is its tag (C / I / ?) and note; `; $XXXX` is the ROM address.


SECTION "ROM Bank $02c", ROMX[$4000], BANK[$2c]


; ================================================================================================================
; Gfx_2C_4000_Mode02_TakePhotos_State01
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 909 tiles (14544 bytes, INCBIN)
; Shown on: mode $02 state $00, mode $02 state $04, mode $02 state $09, mode $02 state $0B, mode $02 state $0D,
;     mode $03 state $04 (+ 27 more)
; Listed in: FrameRec_LoadMap_Tbl6AC5, Print_LoadItemPicture_Tbl69DD, Src_05_68D7_Mode02_TakePhotos_State01,
;     StrawberryCh_PieceRecords
; ================================================================================================================
; C: read in the runs by Vram_CopyHBlank, Copy_Unrolled_B; first read on the screen Mode02_TakePhotos_State01
; (trace/read_screens_kitty*.npz); kind T_UI from the evidence of tools/kitty_layout_kinds.py
Gfx_2C_4000_Mode02_TakePhotos_State01::
    INCBIN "data/bank_2c/Gfx_2C_4000_Mode02_TakePhotos_State01.2bpp" ; $4000, 14544 bytes

; ================================================================================================================
; Gfx_2C_78D0_Mode09_ExchangeCommunicating_State0C
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 30 tiles (480 bytes, INCBIN)
; Shown on: mode $09 state $0C
; Listed in: Mode09_State0C
; ================================================================================================================
; C: named by the code of Mode09_State0C (06:6B13); read in the runs by Vram_CopyHBlank; first read on the screen
; Mode02_TakePhotos_State08 (trace/read_screens_kitty*.npz); kind T_UI from the evidence of
; tools/kitty_layout_kinds.py
Gfx_2C_78D0_Mode09_ExchangeCommunicating_State0C::
    INCBIN "data/bank_2c/Gfx_2C_78D0_Mode09_ExchangeCommunicating_State0C.2bpp" ; $78D0, 480 bytes

; ================================================================================================================
; Map_2C_7AB0_Mode09_ExchangeCommunicating_State0C
; -- cross-references, generated from the code --
; Data: tile map, 17 rows of 32 (544 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: read in the runs by Copy_DEtoHL; first read on the screen Mode09_ExchangeCommunicating_State0C
; (trace/read_screens_kitty*.npz); kind MAP from the evidence of tools/kitty_layout_kinds.py; the rest of Map_2C_78D0
; after a leftover stretch
Map_2C_7AB0_Mode09_ExchangeCommunicating_State0C::
    INCBIN "data/bank_2c/Map_2C_7AB0_Mode09_ExchangeCommunicating_State0C.tilemap" ; $7AB0, 544 bytes

; ================================================================================================================
; Gfx_2C_7CD0_Mode02_TakePhotos_State01
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 51 tiles (816 bytes, INCBIN)
; Shown on: mode $02 state $00, mode $02 state $04, mode $02 state $09, mode $02 state $0B, mode $02 state $0D,
;     mode $03 state $04 (+ 18 more)
; Listed in: Src_05_68D7_Mode02_TakePhotos_State01
; ================================================================================================================
; C: read in the runs by Vram_CopyHBlank; first read on the screen Mode02_TakePhotos_State01
; (trace/read_screens_kitty*.npz); kind T_UI from the evidence of tools/kitty_layout_kinds.py; the rest of Map_2C_78D0
; after a leftover stretch
Gfx_2C_7CD0_Mode02_TakePhotos_State01::
    INCBIN "data/bank_2c/Gfx_2C_7CD0_Mode02_TakePhotos_State01.2bpp" ; $7CD0, 816 bytes
