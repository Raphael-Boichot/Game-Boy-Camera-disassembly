; Pocket Camera Hello Kitty (Japan), bank $25. Written by tools/make_source.py from roms/hello_kitty/pocketcamera_kitty.sym and the tables of
; roms/hello_kitty/disasm/ (mgbdis + tools/sym_fix.py). The comment of a label is its tag (C / I / ?) and note; `; $XXXX` is the ROM address.


SECTION "ROM Bank $025", ROMX[$4000], BANK[$25]


; ================================================================================================================
; Gfx_25_4000_Mode11_StrawberryChannel_State07
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 448 tiles (7168 bytes, INCBIN)
; Shown on: mode $11 state $00, mode $11 state $04
; Listed in: StrawberryCh_PieceRecords
; ================================================================================================================
; C: read in the runs by Copy_Unrolled_B; first read on the screen Mode11_StrawberryChannel_State07
; (trace/read_screens_kitty*.npz); kind T_UI from the evidence of tools/kitty_layout_kinds.py
Gfx_25_4000_Mode11_StrawberryChannel_State07::
    INCBIN "data/bank_25/Gfx_25_4000_Mode11_StrawberryChannel_State07.2bpp" ; $4000, 7168 bytes

; ================================================================================================================
; Gfx_25_5C00_Mode11_StrawberryChannel_State00
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 127 tiles (2032 bytes, INCBIN)
; Shown on: mode $11 state $00, mode $11 state $05, mode $11 state $0A
; Address taken by: Mode11_State05
; Listed in: Mode11_State00, Mode11_State0A
; ================================================================================================================
; C: named by the code of Mode11_State00, Mode11_State0A (07:4F9B 07:51EA); read in the runs by Copy_DEtoHL; first
; read on the screen Mode11_StrawberryChannel_State00 (trace/read_screens_kitty*.npz); kind T_UI from the evidence of
; tools/kitty_layout_kinds.py
Gfx_25_5C00_Mode11_StrawberryChannel_State00::
    INCBIN "data/bank_25/Gfx_25_5C00_Mode11_StrawberryChannel_State00.2bpp" ; $5C00, 2032 bytes

; ================================================================================================================
; Gfx_25_63F0_Mode11_StrawberryChannel_State00
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 33 tiles (528 bytes, INCBIN)
; Shown on: mode $11 state $00, mode $11 state $0A
; Address taken by: Mode11_State00, Mode11_State0A
; ================================================================================================================
; C: read in the runs by Copy_DEtoHL; first read on the screen Mode11_StrawberryChannel_State00
; (trace/read_screens_kitty*.npz); kind T_UI from the evidence of tools/kitty_layout_kinds.py
Gfx_25_63F0_Mode11_StrawberryChannel_State00::
    INCBIN "data/bank_25/Gfx_25_63F0_Mode11_StrawberryChannel_State00.2bpp" ; $63F0, 528 bytes

; ================================================================================================================
; Gfx_25_6600_Mode05_StampWindow_State00
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 32 tiles (512 bytes, INCBIN)
; Shown on: mode $05 state $00
; Listed in: Mode05_State00
; ================================================================================================================
; C: named by the code of Mode05_State00 (05:5FE0); read in the runs by Copy_DEtoHL; first read on the screen
; Mode05_StampWindow_State00 (trace/read_screens_kitty*.npz); kind T_UI from the evidence of
; tools/kitty_layout_kinds.py
Gfx_25_6600_Mode05_StampWindow_State00::
    INCBIN "data/bank_25/Gfx_25_6600_Mode05_StampWindow_State00.2bpp" ; $6600, 512 bytes

; ================================================================================================================
; Gfx_25_6800_Mode05_StampWindow_State00
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 128 tiles (2048 bytes, INCBIN)
; Shown on: mode $05 state $05
; Address taken by: Mode05_State05
; ================================================================================================================
; C: read in the runs by Copy_DEtoHL; first read on the screen Mode05_StampWindow_State00
; (trace/read_screens_kitty*.npz); kind T_UI from the evidence of tools/kitty_layout_kinds.py
Gfx_25_6800_Mode05_StampWindow_State00::
    INCBIN "data/bank_25/Gfx_25_6800_Mode05_StampWindow_State00.2bpp" ; $6800, 2048 bytes

; ================================================================================================================
; Gfx_25_7000_Mode0C_RecordBook_State00
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 144 tiles (2304 bytes, INCBIN)
; Shown on: mode $0C state $00
; Listed in: Mode0C_State00
; ================================================================================================================
; C: named by the code of Mode0C_State00 (06:5CF3); read in the runs by Copy_DEtoHL; first read on the screen
; Mode0C_RecordBook_State01 (trace/read_screens_kitty*.npz); kind T_UI from the evidence of
; tools/kitty_layout_kinds.py
Gfx_25_7000_Mode0C_RecordBook_State00::
    INCBIN "data/bank_25/Gfx_25_7000_Mode0C_RecordBook_State00.2bpp" ; $7000, 2304 bytes

; ================================================================================================================
; Map_25_7900_Mode12_SlideShow_State00
; -- cross-references, generated from the code --
; Data: tile map, 32 rows of 32 (1024 bytes, INCBIN)
; Shown on: mode $12 state $00
; Listed in: Mode12_State00, Script_01_5443_Menu_ScriptOnItemChange
; ================================================================================================================
; C: named by the code of Mode12_State00 (07:48DE); read in the runs by Copy_DEtoHL, Map_CopyRect, Vram_CopyHBlank;
; first read on the screen Mode12_SlideShow_State01 (trace/read_screens_kitty*.npz); kind MAP from the evidence of
; tools/kitty_layout_kinds.py
Map_25_7900_Mode12_SlideShow_State00::
    INCBIN "data/bank_25/Map_25_7900_Mode12_SlideShow_State00.tilemap" ; $7900, 1024 bytes

; ================================================================================================================
; Map_25_7D00_Mode12_SlideShow_State01
; -- cross-references, generated from the code --
; Data: tile map, 24 rows of 32 (768 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: read in the runs by Vram_CopyHBlank; first read on the screen Mode12_SlideShow_State01
; (trace/read_screens_kitty*.npz); kind MAP from the evidence of tools/kitty_layout_kinds.py
Map_25_7D00_Mode12_SlideShow_State01::
    INCBIN "data/bank_25/Map_25_7D00_Mode12_SlideShow_State01.tilemap" ; $7D00, 768 bytes
