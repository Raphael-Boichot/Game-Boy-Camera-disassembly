; Pocket Camera Hello Kitty (Japan), bank $0C. Written by tools/make_source.py from roms/hello_kitty/pocketcamera_kitty.sym and the tables of
; roms/hello_kitty/disasm/ (mgbdis + tools/sym_fix.py). The comment of a label is its tag (C / I / ?) and note; `; $XXXX` is the ROM address.


SECTION "ROM Bank $00c", ROMX[$4000], BANK[$c]


; ================================================================================================================
; Gfx_0C_4000_Mode05_StampWindow_State06
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 904 tiles (14464 bytes, INCBIN)
; Shown on: mode $03 state $00, mode $03 state $01, mode $03 state $04, mode $03 state $06, mode $05 state $00,
;     mode $06 state $00
; Address taken by: Photo_DrawNumber
; ================================================================================================================
; C: read in the runs by Vram_CopyHBlank, Copy_DEtoHL; first read on the screen Mode05_StampWindow_State06
; (trace/read_screens_kitty*.npz); kind T_UI from the evidence of tools/kitty_layout_kinds.py
Gfx_0C_4000_Mode05_StampWindow_State06::
    INCBIN "data/bank_0c/Gfx_0C_4000_Mode05_StampWindow_State06.2bpp" ; $4000, 14464 bytes

; ================================================================================================================
; Leftover_0C_7880
; Hello Kitty Pocket Camera: Leftover: 160 bytes (0C:7880-791F) that no run reads or executes and that no code
; names (owner rule 2026-11-11). (I)
; -- cross-references, generated from the code --
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: 160 bytes (0C:7880-791F) that no run reads or executes and that no code names (owner rule 2026-11-11)
Leftover_0C_7880::
    db $7f, $4a, $7f, $4a, $ff, $ee, $7f, $42, $ff, $e2, $7f, $70, $1f, $1f, $00, $00
    db $7f, $4e, $7f, $48, $ff, $ee, $7f, $42, $ff, $ee, $7f, $70, $1f, $1f, $00, $00
    db $7f, $4e, $7f, $48, $ff, $ee, $7f, $4a, $ff, $ee, $7f, $70, $1f, $1f, $00, $00
    db $7f, $4e, $7f, $42, $ff, $e2, $7f, $42, $ff, $e2, $7f, $70, $1f, $1f, $00, $00
    db $7f, $4e, $7f, $4a, $ff, $ee, $7f, $4a, $ff, $ee, $7f, $70, $1f, $1f, $00, $00
    db $7f, $4e, $7f, $4a, $ff, $ee, $7f, $42, $ff, $ee, $7f, $70, $1f, $1f, $00, $00
    db $7f, $40, $7f, $40, $ff, $e8, $7f, $48, $ff, $e1, $7f, $70, $1f, $1f

    ; padding
    ds $32, $00


; ================================================================================================================
; Gfx_0C_7920_Mode02_TakePhotos_State06
; Hello Kitty Pocket Camera: Digit tiles. The first $20 bytes: the blank tall digit (2 tiles) that
; `Bcd_DrawDigitTall` draws in place of a leading 0. From + $20 ($0C:7940): one tile per digit, indexed by the
; digit x 16, the units of the photo number copied to $87D0 by `Photo_DrawNumber` (its tens come from $0C:7840 +
; the digit x 16, to $87B0).
; -- cross-references, generated from the code --
; Address taken by: Bcd_DrawDigitTall, Photo_DrawNumber
; ================================================================================================================
; C: read in the runs by Vram_CopyHBlank, Copy_DEtoHL; first read on the screen Mode02_TakePhotos_State06
; (trace/read_screens_kitty*.npz); kind T_UI from the evidence of tools/kitty_layout_kinds.py
Gfx_0C_7920_Mode02_TakePhotos_State06::
    db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff
    db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff
    db $fa, $e6, $fe, $a2, $ff, $a7, $fe, $a2, $ff, $e7, $fe, $0e, $f8, $f8, $00, $00
    db $fa, $46, $fe, $c2, $ff, $47, $fe, $42, $ff, $e7, $fe, $0e, $f8, $f8, $00, $00
    db $fa, $e6, $fe, $22, $ff, $e7, $fe, $82, $ff, $e7, $fe, $0e, $f8, $f8, $00, $00
    db $fa, $e6, $fe, $22, $ff, $e7, $fe, $22, $ff, $e7, $fe, $0e, $f8, $f8, $00, $00
    db $fa, $a6, $fe, $a2, $ff, $e7, $fe, $22, $ff, $27, $fe, $0e, $f8, $f8, $00, $00
    db $fa, $e6, $fe, $82, $ff, $e7, $fe, $22, $ff, $e7, $fe, $0e, $f8, $f8, $00, $00
    db $fa, $e6, $fe, $82, $ff, $e7, $fe, $a2, $ff, $e7, $fe, $0e, $f8, $f8, $00, $00
    db $fa, $e6, $fe, $22, $ff, $27, $fe, $22, $ff, $27, $fe, $0e, $f8, $f8, $00, $00
    db $fa, $e6, $fe, $a2, $ff, $e7, $fe, $a2, $ff, $e7, $fe, $0e, $f8, $f8, $00, $00
    db $fa, $e6, $fe, $a2, $ff, $e7, $fe, $22, $ff, $e7, $fe, $0e, $f8, $f8, $00, $00

    db $fa, $06, $fe, $02, $ff, $17, $fe, $12, $ff, $87, $fe, $0e, $f8, $f8

    ; padding
    ds $52, $00


; ================================================================================================================
; Gfx_0C_7A40_Mode03_ViewAlbum_State0B
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 2 tiles (32 bytes, INCBIN)
; Shown on: mode $03 state $0A, mode $06 state $1C
; Address taken by: Digits_CopyDA60
; ================================================================================================================
; C: read in the runs by Copy_DEtoHL; first read on the screen Mode03_ViewAlbum_State0B
; (trace/read_screens_kitty*.npz); kind T_UI from the evidence of tools/kitty_layout_kinds.py
Gfx_0C_7A40_Mode03_ViewAlbum_State0B::
    INCBIN "data/bank_0c/Gfx_0C_7A40_Mode03_ViewAlbum_State0B.2bpp" ; $7A40, 32 bytes

; ================================================================================================================
; Leftover_0C_7A60
; -- cross-references, generated from the code --
; Data: 128 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: 128 bytes (0C:7A60-7ADF) that no run reads or executes and that no code names (owner rule 2026-11-11)
Leftover_0C_7A60::
    db $01, $03, $07, $03, $02, $06, $06, $06, $07, $07, $06, $06, $06, $06, $00, $00
    db $80, $c0, $e0, $c0, $40, $60, $60, $60, $e0, $e0, $60, $60, $60, $60, $00, $00
    db $07, $07, $06, $06, $06, $06, $07, $07, $06, $06, $06, $06, $07, $07, $00, $00
    db $40, $80, $60, $60, $40, $60, $80, $c0, $40, $60, $60, $60, $a0, $c0, $00, $00
    db $01, $03, $03, $06, $06, $06, $06, $06, $06, $06, $03, $06, $01, $03, $00, $00
    db $80, $c0, $c0, $60, $60, $60, $60, $60, $60, $60, $c0, $60, $80, $c0, $00, $00
    db $0c, $1e, $3f, $1e, $12, $33, $33, $33, $3f, $3f, $33, $33, $33, $33, $00, $00
    db $74, $78, $66, $66, $64, $66, $78, $7c, $64, $66, $66, $66, $7a, $7c, $00, $00


; ================================================================================================================
; Gfx_0C_7AE0_Mode03_ViewAlbum_State0B
; -- cross-references, generated from the code --
; Data: binary (37 bytes, INCBIN)
; Shown on: mode $03 state $0A, mode $06 state $1C
; Address taken by: Digits_CopyDA60
; ================================================================================================================
; C: read in the runs by Copy_DEtoHL; first read on the screen Mode03_ViewAlbum_State0B
; (trace/read_screens_kitty*.npz); kind T_UI from the evidence of tools/kitty_layout_kinds.py
Gfx_0C_7AE0_Mode03_ViewAlbum_State0B::
    INCBIN "data/bank_0c/Gfx_0C_7AE0_Mode03_ViewAlbum_State0B.bin" ; $7AE0, 37 bytes

; ================================================================================================================
; Leftover_0C_7B05
; -- cross-references, generated from the code --
; Data: 59 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: 59 bytes (0C:7B05-7B3F) that no run reads or executes and that no code names (owner rule 2026-11-11)
Leftover_0C_7B05::
    db $00, $03, $03, $04, $06, $04, $04, $04, $06, $03, $03, $3c, $7c, $0c, $1c, $1c
    db $34, $f4, $e4, $20, $64, $20, $20, $20, $60, $c0, $c0, $00, $00, $01, $01, $01
    db $09, $0d, $0d, $03, $07, $07, $03, $06, $0d, $0c, $18, $f0, $f0, $08, $98, $08
    db $08, $08, $98, $f0, $f0, $80, $00, $c0, $80, $40, $c0


; ================================================================================================================
; Gfx_0C_7B40_Mode03_ViewAlbum_State0B
; -- cross-references, generated from the code --
; Data: binary (17 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: read in the runs by Copy_DEtoHL; first read on the screen Mode03_ViewAlbum_State0B
; (trace/read_screens_kitty*.npz); kind T_UI from the evidence of tools/kitty_layout_kinds.py
Gfx_0C_7B40_Mode03_ViewAlbum_State0B::
    INCBIN "data/bank_0c/Gfx_0C_7B40_Mode03_ViewAlbum_State0B.bin" ; $7B40, 17 bytes

; ================================================================================================================
; Leftover_0C_7B51
; Hello Kitty Pocket Camera: Leftover: 239 bytes (0C:7B51-7C3F) that no run reads or executes and that no code
; names (owner rule 2026-11-11). (I)
; -- cross-references, generated from the code --
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: 239 bytes (0C:7B51-7C3F) that no run reads or executes and that no code names (owner rule 2026-11-11)
Leftover_0C_7B51::
    db $00, $2d, $1e, $12, $33, $33, $33, $33, $33, $33, $33, $12, $33, $2d, $1e, $00
    db $00, $1c, $0c, $3c, $3c, $38, $3c, $1c, $08, $08, $18, $18, $18, $18, $18, $00
    db $00, $5a, $3c, $66, $66, $06, $06, $2a, $1c, $70, $38, $30, $70, $7e, $7e, $00
    db $00, $5a, $3c, $66, $66, $06, $06, $08, $1c, $06, $06, $66, $66, $5a, $3c, $00
    db $00, $0e, $1e, $1e, $36, $34, $66, $46, $6c, $7f, $7f, $18, $18, $18, $18, $00
    db $00, $30, $18, $1e, $3e, $20, $70, $7a, $7c, $0e, $06, $7e, $3c, $3c, $78, $00
    db $00, $38, $18, $18, $38, $30, $30, $3c, $7c, $66, $66, $66, $66, $5a, $3c, $00
    db $00, $3e, $7e, $66, $66, $1c, $0e, $38, $1c, $18, $30, $30, $30, $30, $30, $00
    db $00, $5a, $3c, $66, $66, $66, $66, $3c, $3c, $66, $66, $66, $66, $5a, $3c, $00
    db $00, $5a, $3c, $66, $66, $66, $66, $3c, $3e, $0c, $0c, $18, $1c, $1c, $18

    ; padding
    ds $50, $00


; ================================================================================================================
; Gfx_0C_7C40_Mode0A_NameCard_State01
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 10 tiles (160 bytes, INCBIN)
; Shown on: mode $06 state $23, mode $0C state $00, mode $11 state $00, mode $11 state $0A, mode $1B state $00
; Address taken by: Bcd_DrawDigit, Bcd_DrawDigitVram, Number_DrawDigit
; ================================================================================================================
; C: read in the runs by Vram_CopyHBlank, Copy_DEtoHL; first read on the screen Mode0A_NameCard_State01
; (trace/read_screens_kitty*.npz); kind T_UI from the evidence of tools/kitty_layout_kinds.py
Gfx_0C_7C40_Mode0A_NameCard_State01::
    INCBIN "data/bank_0c/Gfx_0C_7C40_Mode0A_NameCard_State01.2bpp" ; $7C40, 160 bytes

; ================================================================================================================
; Gfx_0C_7CE0_Mode0C_RecordBook_State01
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 10 tiles (160 bytes, INCBIN)
; Shown on: mode $0A state $00, mode $0C state $00, mode $11 state $00, mode $11 state $0A
; Address taken by: Bcd_DrawDigit, Bcd_DrawDigitTall, Bcd_DrawDigitVram, IdCard_DrawIdNumber
; ================================================================================================================
; C: read in the runs by Copy_DEtoHL, Vram_CopyHBlank; first read on the screen Mode0C_RecordBook_State01
; (trace/read_screens_kitty*.npz); kind T_UI from the evidence of tools/kitty_layout_kinds.py
Gfx_0C_7CE0_Mode0C_RecordBook_State01::
    INCBIN "data/bank_0c/Gfx_0C_7CE0_Mode0C_RecordBook_State01.2bpp" ; $7CE0, 160 bytes

; ================================================================================================================
; Leftover_0C_7D80
; -- cross-references, generated from the code --
; Data: 160 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: 160 bytes (0C:7D80-7E1F) that no run reads or executes and that no code names (owner rule 2026-11-11)
Leftover_0C_7D80::
    db $00, $ff, $00, $ff, $0c, $f3, $00, $f3, $10, $e3, $08, $e3, $28, $c3, $48, $93
    db $08, $93, $3a, $81, $00, $81, $08, $f3, $08, $f3, $00, $ff, $00, $ff, $00, $ff
    db $00, $ff, $00, $ff, $00, $83, $3c, $83, $20, $9f, $30, $8f, $00, $87, $68, $93
    db $08, $f3, $08, $f3, $28, $93, $34, $83, $08, $c7, $00, $ff, $00, $ff, $00, $ff
    db $00, $ff, $00, $ff, $04, $c3, $5a, $81, $22, $99, $20, $9f, $20, $9f, $04, $83
    db $1a, $81, $22, $99, $22, $99, $5a, $81, $24, $c3, $00, $ff, $00, $ff, $00, $ff
    db $00, $ff, $00, $ff, $00, $81, $7a, $81, $08, $f3, $04, $f3, $04, $f3, $10, $e7
    db $08, $e7, $08, $e7, $20, $cf, $20, $cf, $20, $cf, $00, $ff, $00, $ff, $00, $ff
    db $00, $ff, $00, $ff, $24, $c3, $5a, $81, $42, $99, $42, $99, $24, $c3, $42, $81
    db $18, $81, $24, $99, $00, $99, $42, $81, $3c, $c3, $00, $ff, $00, $ff, $00, $ff


; ================================================================================================================
; Gfx_0C_7E20_Mode06_Printing_State24
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 6 tiles (96 bytes, INCBIN)
; Shown on: mode $06 state $23
; Address taken by: Number_DrawTallDigit
; ================================================================================================================
; C: read in the runs by Copy_DEtoHL, Vram_CopyHBlank; first read on the screen Mode06_Printing_State24
; (trace/read_screens_kitty*.npz); kind T_UI from the evidence of tools/kitty_layout_kinds.py
Gfx_0C_7E20_Mode06_Printing_State24::
    INCBIN "data/bank_0c/Gfx_0C_7E20_Mode06_Printing_State24.2bpp" ; $7E20, 96 bytes

; ================================================================================================================
; Src_0C_7E80_Prn_SendPacketByte
; -- cross-references, generated from the code --
; Data: binary (65 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: read in the runs by Vram_CopyHBlank, Prn_SendPacketByte, VramQueue_Run
Src_0C_7E80_Prn_SendPacketByte::
    INCBIN "data/bank_0c/Src_0C_7E80_Prn_SendPacketByte.bin" ; $7E80, 65 bytes

; ================================================================================================================
; Leftover_0C_7EC1
; -- cross-references, generated from the code --
; Data: 191 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: 191 bytes (0C:7EC1-7F7F) that no run reads or executes and that no code names (owner rule 2026-11-11)
Leftover_0C_7EC1::
    db $00, $24, $24, $24, $7e, $5a, $5a, $5a, $5a, $5a, $5a, $5a, $5a, $42, $42, $42
    db $42, $3a, $7a, $3a, $3a, $0a, $0a, $0a, $0a, $04, $0e, $04, $04, $00, $00, $00
    db $00, $3c, $3c, $3c, $7e, $42, $42, $42, $42, $5c, $5e, $5c, $5e, $42, $42, $42
    db $42, $3a, $7a, $3a, $7a, $42, $42, $42, $42, $3c, $7e, $3c, $3c, $00, $00, $00
    db $00, $3c, $3c, $3c, $7e, $42, $42, $42, $42, $5c, $5e, $5c, $5e, $42, $42, $42
    db $42, $5a, $5a, $5a, $5a, $42, $42, $42, $42, $3c, $7e, $3c, $3c, $00, $00, $00
    db $00, $3c, $3c, $3c, $7e, $42, $42, $42, $42, $5a, $5a, $5a, $5a, $2a, $7a, $2a
    db $2a, $0a, $0a, $0a, $0a, $0a, $0a, $0a, $0a, $04, $0e, $04, $04, $00, $00, $00
    db $00, $3c, $3c, $3c, $7e, $42, $42, $42, $42, $5a, $5a, $5a, $5a, $42, $42, $42
    db $42, $5a, $5a, $5a, $5a, $42, $42, $42, $42, $3c, $7e, $3c, $3c, $00, $00, $00
    db $00, $3c, $3c, $3c, $7e, $42, $42, $42, $42, $5a, $5a, $5a, $5a, $42, $42, $42
    db $42, $3a, $7a, $3a, $7a, $42, $42, $42, $42, $3c, $7e, $3c, $3c, $00, $00


; ================================================================================================================
; Gfx_0C_7F80_Mode02_TakePhotos_State08
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 8 tiles (128 bytes, INCBIN)
; Shown on: mode $02 state $00, mode $02 state $04, mode $02 state $09, mode $02 state $0B, mode $02 state $0D,
;     mode $03 state $04 (+ 18 more)
; Listed in: Src_05_68D7_Mode02_TakePhotos_State01
; ================================================================================================================
; C: read in the runs by Vram_CopyHBlank; first read on the screen Mode02_TakePhotos_State08
; (trace/read_screens_kitty*.npz); kind T_UI from the evidence of tools/kitty_layout_kinds.py
Gfx_0C_7F80_Mode02_TakePhotos_State08::
    INCBIN "data/bank_0c/Gfx_0C_7F80_Mode02_TakePhotos_State08.2bpp" ; $7F80, 128 bytes
