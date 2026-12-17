; Pocket Camera Hello Kitty (Japan), bank $32. Written by tools/make_source.py from roms/hello_kitty/pocketcamera_kitty.sym and the tables of
; roms/hello_kitty/disasm/ (mgbdis + tools/sym_fix.py). The comment of a label is its tag (C / I / ?) and note; `; $XXXX` is the ROM address.


SECTION "ROM Bank $032", ROMX[$4000], BANK[$32]


; ================================================================================================================
; Frame_32_4000_Mode02_TakePhotos_State01
; -- cross-references, generated from the code --
; Data: binary (14336 bytes, INCBIN)
; Shown on: mode $0F state $00
; Listed in: FrameCorner_Draw_Tbl41CE
; ================================================================================================================
; C: read in the runs by Copy_Unrolled_B; first read on the screen Mode02_TakePhotos_State01
; (trace/read_screens_kitty*.npz); kind T_FRM from the evidence of tools/kitty_layout_kinds.py
Frame_32_4000_Mode02_TakePhotos_State01::
    INCBIN "data/bank_32/Frame_32_4000_Mode02_TakePhotos_State01.bin" ; $4000, 14336 bytes

; ================================================================================================================
; Map_32_7800_Mode1B_PrintingAppleGame_State00
; -- cross-references, generated from the code --
; Data: tile map, 18 rows of 32 (576 bytes, INCBIN)
; Shown on: mode $06 state $23, mode $1B state $00
; Address taken by: Mode06_State23
; Listed in: Mode1B_State00
; ================================================================================================================
; C: named by the code of Mode1B_State00 (07:40AD); read in the runs by Vram_CopyHBlank; first read on the screen
; Mode06_Printing_State24 (trace/read_screens_kitty*.npz); kind MAP from the evidence of tools/kitty_layout_kinds.py
Map_32_7800_Mode1B_PrintingAppleGame_State00::
    INCBIN "data/bank_32/Map_32_7800_Mode1B_PrintingAppleGame_State00.tilemap" ; $7800, 576 bytes

; ================================================================================================================
; Map_32_7A40_Mode0A_NameCard_State00
; -- cross-references, generated from the code --
; Data: tile map, 18 rows of 32 (576 bytes, INCBIN)
; Shown on: mode $0A state $00
; Listed in: Mode0A_State00
; ================================================================================================================
; C: named by the code of Mode0A_State00 (06:563A); read in the runs by Copy_DEtoHL; first read on the screen
; Mode0A_NameCard_State00 (trace/read_screens_kitty*.npz); kind MAP from the evidence of tools/kitty_layout_kinds.py
Map_32_7A40_Mode0A_NameCard_State00::
    INCBIN "data/bank_32/Map_32_7A40_Mode0A_NameCard_State00.tilemap" ; $7A40, 576 bytes

; ================================================================================================================
; Map_32_7C80_Mode09_ExchangeCommunicating_State03
; -- cross-references, generated from the code --
; Data: tile map, 18 rows of 32 (576 bytes, INCBIN)
; Shown on: mode $09 state $03, mode $09 state $08, mode $09 state $09
; Listed in: Exchange_InitScreen, Mode09_State03
; ================================================================================================================
; C: named by the code of Mode09_State03, Exchange_InitScreen (06:685A 06:6A08); read in the runs by Copy_DEtoHL;
; first read on the screen Mode08_ExchangePhotoTrain_State00 (trace/read_screens_kitty*.npz); read in BGB by a read
; watchpoint (trace/bgb_reads_kitty.csv: exchange); kind MAP from the evidence ...
Map_32_7C80_Mode09_ExchangeCommunicating_State03::
    INCBIN "data/bank_32/Map_32_7C80_Mode09_ExchangeCommunicating_State03.tilemap" ; $7C80, 576 bytes

; ================================================================================================================
; Gfx_32_7EC0_Mode02_TakePhotos_State08
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 20 tiles (320 bytes, INCBIN)
; Shown on: mode $02 state $00, mode $02 state $04, mode $02 state $09, mode $02 state $0B, mode $02 state $0D,
;     mode $03 state $04 (+ 18 more)
; Listed in: Src_05_68D7_Mode02_TakePhotos_State01
; ================================================================================================================
; C: read in the runs by Vram_CopyHBlank; first read on the screen Mode02_TakePhotos_State08
; (trace/read_screens_kitty*.npz); kind T_UI from the evidence of tools/kitty_layout_kinds.py; the rest of Map_32_7C80
; after a leftover stretch
Gfx_32_7EC0_Mode02_TakePhotos_State08::
    INCBIN "data/bank_32/Gfx_32_7EC0_Mode02_TakePhotos_State08.2bpp" ; $7EC0, 320 bytes
