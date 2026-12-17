; Pocket Camera Hello Kitty (Japan), bank $13. Written by tools/make_source.py from roms/hello_kitty/pocketcamera_kitty.sym and the tables of
; roms/hello_kitty/disasm/ (mgbdis + tools/sym_fix.py). The comment of a label is its tag (C / I / ?) and note; `; $XXXX` is the ROM address.


SECTION "ROM Bank $013", ROMX[$4000], BANK[$13]


; ================================================================================================================
; Gfx_13_4000_Sram_Format
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 504 tiles (8064 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: named by the code of Sram_Format (01:49B7); read in the runs by Copy_DEtoHL; first read on the screen
; Mode05_StampWindow_State06 (trace/read_screens_kitty*.npz); kind T_UI from the evidence of
; tools/kitty_layout_kinds.py
Gfx_13_4000_Sram_Format::
    INCBIN "data/bank_13/Gfx_13_4000_Sram_Format.2bpp" ; $4000, 8064 bytes

; ================================================================================================================
; Gfx_13_5F80_KittHost_InitScreen
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 384 tiles (6144 bytes, INCBIN)
; Shown on: mode $0E state $00, mode $0E state $01
; Listed in: KittHost_InitScreen
; ================================================================================================================
; C: named by the code of KittHost_InitScreen (07:675B); read in the runs by Copy_DEtoHL; first read on the screen
; Mode0E_KittGamesHost_State03 (trace/read_screens_kitty*.npz); kind T_UI from the evidence of
; tools/kitty_layout_kinds.py
Gfx_13_5F80_KittHost_InitScreen::
    INCBIN "data/bank_13/Gfx_13_5F80_KittHost_InitScreen.2bpp" ; $5F80, 6144 bytes

; ================================================================================================================
; Gfx_13_7780_Mode0E_KittGamesHost_State01
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 56 tiles (896 bytes, INCBIN)
; Shown on: mode $0E state $01
; Listed in: Mode0E_State01
; ================================================================================================================
; C: named by the code of Mode0E_State01 (07:67C1); read in the runs by Copy_DEtoHL; first read on the screen
; Mode0E_KittGamesHost_State03 (trace/read_screens_kitty*.npz); kind T_UI from the evidence of
; tools/kitty_layout_kinds.py
Gfx_13_7780_Mode0E_KittGamesHost_State01::
    INCBIN "data/bank_13/Gfx_13_7780_Mode0E_KittGamesHost_State01.2bpp" ; $7780, 896 bytes

; ================================================================================================================
; Map_13_7B00_Mode10_ScratchCard_State00
; -- cross-references, generated from the code --
; Data: tile map, 628 bytes (628 bytes, INCBIN)
; Shown on: mode $10 state $00, mode $10 state $01
; Listed in: Mode10_State00, Mode10_State01
; ================================================================================================================
; C: named by the code of Mode10_State00, Mode10_State01 (07:60B5 07:613A); read in the runs by Copy_DEtoHL,
; Vram_CopyHBlank; first read on the screen Mode10_ScratchCard_State02 (trace/read_screens_kitty*.npz); kind MAP from
; the evidence of tools/kitty_layout_kinds.py
Map_13_7B00_Mode10_ScratchCard_State00::
    INCBIN "data/bank_13/Map_13_7B00_Mode10_ScratchCard_State00.tilemap" ; $7B00, 628 bytes

; ================================================================================================================
; Leftover_13_7D74
; -- cross-references, generated from the code --
; Data: binary (396 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: 396 bytes (13:7D74-7EFF) that no run reads or executes and that no code names (owner rule 2026-11-11)
Leftover_13_7D74::
    INCBIN "data/bank_13/Leftover_13_7D74.bin" ; $7D74, 396 bytes

; ================================================================================================================
; Map_13_7F00_Mode10_ScratchCard_State02
; -- cross-references, generated from the code --
; Data: tile map, 2 rows of 32 (64 bytes, INCBIN)
; Shown on: mode $10 state $01, mode $10 state $03
; Listed in: Script_01_5000_Mode10_ScratchCard_State02
; ================================================================================================================
; C: read in the runs by Map_CopyRect; first read on the screen Mode10_ScratchCard_State02
; (trace/read_screens_kitty*.npz); kind MAP from the evidence of tools/kitty_layout_kinds.py
Map_13_7F00_Mode10_ScratchCard_State02::
    INCBIN "data/bank_13/Map_13_7F00_Mode10_ScratchCard_State02.tilemap" ; $7F00, 64 bytes

; ================================================================================================================
; Map_13_7F40_Mode10_ScratchCard_State02
; -- cross-references, generated from the code --
; Data: tile map, 2 rows of 32 (64 bytes, INCBIN)
; Shown on: mode $10 state $01, mode $10 state $03
; Listed in: Script_01_5000_Mode10_ScratchCard_State02
; ================================================================================================================
; C: read in the runs by Map_CopyRect; first read on the screen Mode10_ScratchCard_State02
; (trace/read_screens_kitty*.npz); kind MAP from the evidence of tools/kitty_layout_kinds.py
Map_13_7F40_Mode10_ScratchCard_State02::
    INCBIN "data/bank_13/Map_13_7F40_Mode10_ScratchCard_State02.tilemap" ; $7F40, 64 bytes

; ================================================================================================================
; Map_13_7F80_Mode10_ScratchCard_State02
; -- cross-references, generated from the code --
; Data: tile map, 2 rows of 32 (64 bytes, INCBIN)
; Shown on: mode $10 state $01, mode $10 state $03
; Listed in: Script_01_5000_Mode10_ScratchCard_State02
; ================================================================================================================
; C: read in the runs by Map_CopyRect; first read on the screen Mode10_ScratchCard_State02
; (trace/read_screens_kitty*.npz); kind MAP from the evidence of tools/kitty_layout_kinds.py
Map_13_7F80_Mode10_ScratchCard_State02::
    INCBIN "data/bank_13/Map_13_7F80_Mode10_ScratchCard_State02.tilemap" ; $7F80, 64 bytes

; ================================================================================================================
; Src_13_7FC0_Mode10_ScratchCard_State02
; -- cross-references, generated from the code --
; Data: binary (64 bytes, INCBIN)
; Shown on: mode $10 state $01, mode $10 state $03
; Listed in: Script_01_5000_Mode10_ScratchCard_State02
; ================================================================================================================
; C: read in the runs by Map_CopyRect; first read on the screen Mode10_ScratchCard_State02
; (trace/read_screens_kitty*.npz)
Src_13_7FC0_Mode10_ScratchCard_State02::
    INCBIN "data/bank_13/Src_13_7FC0_Mode10_ScratchCard_State02.bin" ; $7FC0, 64 bytes
