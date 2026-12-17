; Pocket Camera Hello Kitty (Japan), bank $2D. Written by tools/make_source.py from roms/hello_kitty/pocketcamera_kitty.sym and the tables of
; roms/hello_kitty/disasm/ (mgbdis + tools/sym_fix.py). The comment of a label is its tag (C / I / ?) and note; `; $XXXX` is the ROM address.


SECTION "ROM Bank $02d", ROMX[$4000], BANK[$2d]


; ================================================================================================================
; Gfx_2D_4000_Mode11_StrawberryChannel_State07
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 898 tiles (14368 bytes, INCBIN)
; Shown on: mode $02 state $00, mode $02 state $04, mode $02 state $09, mode $02 state $0B, mode $02 state $0D,
;     mode $03 state $04 (+ 19 more)
; Listed in: FrameRec_LoadMap_Tbl6AC5, Src_05_68D7_Mode02_TakePhotos_State01, StrawberryCh_PieceRecords
; ================================================================================================================
; C: read in the runs by Copy_Unrolled_B, Vram_CopyHBlank; first read on the screen Mode11_StrawberryChannel_State07
; (trace/read_screens_kitty*.npz); kind T_UI from the evidence of tools/kitty_layout_kinds.py
Gfx_2D_4000_Mode11_StrawberryChannel_State07::
    INCBIN "data/bank_2d/Gfx_2D_4000_Mode11_StrawberryChannel_State07.2bpp" ; $4000, 14368 bytes

; ================================================================================================================
; Gfx_2D_7820_Mode17_PrintError_State00
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 30 tiles (480 bytes, INCBIN)
; Shown on: mode $17 state $00
; Listed in: Mode17_State00
; ================================================================================================================
; C: named by the code of Mode17_State00 (06:40D7); read in the runs by Vram_CopyHBlank; first read on the screen
; Mode02_TakePhotos_State08 (trace/read_screens_kitty*.npz); kind T_UI from the evidence of
; tools/kitty_layout_kinds.py
Gfx_2D_7820_Mode17_PrintError_State00::
    INCBIN "data/bank_2d/Gfx_2D_7820_Mode17_PrintError_State00.2bpp" ; $7820, 480 bytes

; ================================================================================================================
; Map_2D_7A00_Mode17_PrintError_State00
; -- cross-references, generated from the code --
; Data: tile map, 17 rows of 32 (544 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: the rest of the map that Mode17_State00 copies to $9800 (06:40D7: Copy_FarInline 2D:7820, $400 bytes); read only
; in the forced run of mode $17, which nothing enters (tools/kitty_core_paths.py, 2026-11-22)
Map_2D_7A00_Mode17_PrintError_State00::
    INCBIN "data/bank_2d/Map_2D_7A00_Mode17_PrintError_State00.tilemap" ; $7A00, 544 bytes

; ================================================================================================================
; Gfx_2D_7C20_Mode02_TakePhotos_State08
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 62 tiles (992 bytes, INCBIN)
; Shown on: mode $02 state $00, mode $02 state $04, mode $02 state $09, mode $02 state $0B, mode $02 state $0D,
;     mode $03 state $04 (+ 18 more)
; Listed in: Src_05_68D7_Mode02_TakePhotos_State01
; ================================================================================================================
; C: read in the runs by Vram_CopyHBlank; first read on the screen Mode02_TakePhotos_State08
; (trace/read_screens_kitty*.npz); kind T_UI from the evidence of tools/kitty_layout_kinds.py
Gfx_2D_7C20_Mode02_TakePhotos_State08::
    INCBIN "data/bank_2d/Gfx_2D_7C20_Mode02_TakePhotos_State08.2bpp" ; $7C20, 992 bytes
