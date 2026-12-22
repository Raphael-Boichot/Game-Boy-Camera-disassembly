; Pocket Camera Hello Kitty (Japan), bank $35. Written by tools/make_source.py from roms/hello_kitty/pocketcamera_kitty.sym and the tables of
; roms/hello_kitty/disasm/ (mgbdis + tools/sym_fix.py). The comment of a label is its tag (C / I / ?) and note; `; $XXXX` is the ROM address.


SECTION "ROM Bank $035", ROMX[$4000], BANK[$35]


; ================================================================================================================
; Frame_35_4000_Mode02_TakePhotos_State01
; -- cross-references, generated from the code --
; Data: binary (10752 bytes, INCBIN)
; Shown on: mode $0F state $00
; Listed in: FrameCorner_Draw_Tbl41CE
; ================================================================================================================
; C: read in the runs by Copy_Unrolled_B; first read on the screen Mode02_TakePhotos_State01
; (trace/read_screens_kitty*.npz); kind T_FRM from the evidence of tools/kitty_layout_kinds.py
Frame_35_4000_Mode02_TakePhotos_State01::
    INCBIN "data/bank_35/Frame_35_4000_Mode02_TakePhotos_State01.bin" ; $4000, 10752 bytes

; ================================================================================================================
; Gfx_35_6A00_Mode11_StrawberryChannel_State07
; Pieces of the Strawberry Channel pictures: blocks of $380 bytes (a quarter of a picture, 7 rows of 8 tiles),
; each named by a 3-byte record {address, bank} of the channels' piece tables (`StrawberryCh_PieceRecords`;
; `StrawberryCh_ChannelPieceTbl` gives each channel's start) and drawn by `FrameCorner_Draw` through
; `Copy_PictureHalfRows`.
; -- cross-references, generated from the code --
; Data: binary (4536 bytes, INCBIN)
; Shown on: mode $02 state $00, mode $02 state $04, mode $02 state $09, mode $02 state $0B, mode $02 state $0D,
;     mode $03 state $04 (+ 19 more)
; Listed in: FrameRec_LoadMap_Tbl6AC5, FrameRec_LoadTiles_Tbl6AAD, Src_05_68D7_Mode02_TakePhotos_State01,
;     StrawberryCh_PieceRecords
; ================================================================================================================
; C: read in the runs by Copy_Unrolled_B, Map_Write5PlusA0Safe, MapRows_Copy13; first read on the screen
; Mode11_StrawberryChannel_State07 (trace/read_screens_kitty*.npz); kind T_UI from the evidence of
; tools/kitty_layout_kinds.py; the rest of Data_35_4000 after a leftover stretch
Gfx_35_6A00_Mode11_StrawberryChannel_State07::
    INCBIN "data/bank_35/Gfx_35_6A00_Mode11_StrawberryChannel_State07.bin" ; $6A00, 4536 bytes

; ================================================================================================================
; Src_35_7BB8_Mode06_Printing_State0D
; -- cross-references, generated from the code --
; Data: binary (549 bytes, INCBIN)
; Shown on: mode $02 state $00, mode $02 state $04, mode $02 state $09, mode $02 state $0B, mode $02 state $0D,
;     mode $03 state $04 (+ 18 more)
; Listed in: FrameRec_LoadMap_Tbl6AC5, FrameRec_LoadTiles_Tbl6AAD, Src_05_68D7_Mode02_TakePhotos_State01
; ================================================================================================================
; C: read in the runs by Map_Write5PlusA0Safe, FrameRec_LoadMap, Map_WritePairsPlusA0; first read on the screen
; Mode06_Printing_State0D (trace/read_screens_kitty*.npz)
Src_35_7BB8_Mode06_Printing_State0D::
    INCBIN "data/bank_35/Src_35_7BB8_Mode06_Printing_State0D.bin" ; $7BB8, 549 bytes

; ================================================================================================================
; Leftover_35_7DDD
; Leftover: 131 bytes (35:7DDD-7E5F) that no run reads or executes and that no code names. (I)
; -- cross-references, generated from the code --
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: 131 bytes (35:7DDD-7E5F) that no run reads or executes and that no code names
Leftover_35_7DDD::
    db $00, $01, $02, $03, $04, $05, $06, $07, $00, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $08, $09, $0a, $0b, $0c, $0d, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $0e, $00, $00, $0f, $10, $11, $12, $13, $14, $15, $16
    db $17, $00, $00, $00, $20, $00, $00, $00, $00, $00, $00, $00, $00, $18, $19, $1a
    db $1b, $1c, $1d, $1e, $1f

    ; padding
    ds $3e, $00


; ================================================================================================================
; Gfx_35_7E60_Mode02_TakePhotos_State01
; -- cross-references, generated from the code --
; Data: binary (141 bytes, INCBIN)
; Listed in: FrameRec_LoadTiles_Tbl6AAD
; ================================================================================================================
; C: read in the runs by Map_Write5PlusA0Safe, FrameRec_LoadMap; first read on the screen Mode02_TakePhotos_State01
; (trace/read_screens_kitty*.npz); kind T_UI from the evidence of tools/kitty_layout_kinds.py
Gfx_35_7E60_Mode02_TakePhotos_State01::
    INCBIN "data/bank_35/Gfx_35_7E60_Mode02_TakePhotos_State01.bin" ; $7E60, 141 bytes

; ================================================================================================================
; Leftover_35_7EED
; Leftover: 131 bytes (35:7EED-7F6F) that no run reads or executes and that no code names. (I)
; -- cross-references, generated from the code --
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: 131 bytes (35:7EED-7F6F) that no run reads or executes and that no code names
Leftover_35_7EED::
    db $00, $01, $02, $03, $04, $05, $06, $07, $08, $00, $00, $00, $00, $00, $00, $00
    db $00, $00, $00, $00, $00, $09, $0a, $0b, $0c, $0d, $0e, $0f, $10, $00, $00, $00
    db $00, $00, $00, $00, $00, $00, $11, $12, $13, $14, $15, $16, $17, $18, $19, $1a
    db $1b, $1c, $1d, $1e

    ; padding
    ds $4f, $00


; ================================================================================================================
; Gfx_35_7F70_Mode02_TakePhotos_State08
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 9 tiles (144 bytes, INCBIN)
; Shown on: mode $02 state $00, mode $02 state $04, mode $02 state $09, mode $02 state $0B, mode $02 state $0D,
;     mode $03 state $04 (+ 18 more)
; Listed in: Src_05_68D7_Mode02_TakePhotos_State01
; ================================================================================================================
; C: read in the runs by Vram_CopyHBlank; first read on the screen Mode02_TakePhotos_State08
; (trace/read_screens_kitty*.npz); kind T_UI from the evidence of tools/kitty_layout_kinds.py
Gfx_35_7F70_Mode02_TakePhotos_State08::
    INCBIN "data/bank_35/Gfx_35_7F70_Mode02_TakePhotos_State08.2bpp" ; $7F70, 144 bytes
