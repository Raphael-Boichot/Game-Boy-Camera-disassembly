; Pocket Camera Hello Kitty (Japan), bank $07. Written by tools/make_source.py from roms/hello_kitty/pocketcamera_kitty.sym and the tables of
; roms/hello_kitty/disasm/ (mgbdis + tools/sym_fix.py). The comment of a label is its tag (C / I / ?) and note; `; $XXXX` is the ROM address.


SECTION "ROM Bank $007", ROMX[$4000], BANK[$7]


; ================================================================================================================
; Mode1A_State00
; Mode $1A set-up, the same code as mode $19: two far calls, two far copies, the tile toggle at line $1F, one
; object, the LCD; photo 0 loaded (`Photo_LoadToBufferAndVram`) and its frame drawn (`wSlotTagBorder` to
; `wMode06_State00_D931`, `FrameRec_LoadDefault`); a fade in to state 1. Nothing in the ROM enters this mode
; (roms/hello_kitty/README.md, The modes seen only by forcing). Forced, it shows an empty flower-and-apple frame.
; -- cross-references, generated from the code --
; Calls: Copy_FarInline, Fade_GoTo, Far_Call, Far_CallKeepA, FrameRec_LoadDefault, Lcd_Off, Lcd_SetupInline,
;     Oam_ClearShadow (+ 3 more)
; Reads: wMode06_State00_D931, wSlotTagBorder
; Writes: wMode06_State00_D931
; Listed in: Mode1A_StateTable
; ================================================================================================================
; C: handler of state $00 of mode $1A (word 0 of Mode1A_StateTable)
Mode1A_State00::
    ; Screen off, objects and scripts cleared.
    di                                            ; $4000
    call Lcd_Off                                  ; $4001
    call Oam_ClearShadow                          ; $4004
    ld b, BANK(Objects_ClearAll)                  ; $4007
    ld hl, Objects_ClearAll                       ; $4009
    call Far_Call                                 ; $400C
    ld b, BANK(ScriptSlots_Clear)                 ; $400F
    ld hl, ScriptSlots_Clear                      ; $4011
    call Far_Call                                 ; $4014

    ; Tiles and map.
    call Copy_FarInline                           ; $4017

    dwb Gfx_23_7350_Mode02_TakePhotos_State00
    db $00, $86, $00, $04

    call Copy_FarInline                           ; $4021

    dwb Gfx_31_75F0_Mode02_TakePhotos_State00
    db $00, $98, $00, $04

    ; The callbacks, one object and the LCD.
    call Stat_SetTileToggleCAt1F                  ; $402B
    ld bc, $3800                                  ; $402E
    ld de, ObjScript_02_6DD0_Mode05_StampWindow_State06 + $30 ; $4031
    call Object_CreateWithParam                   ; $4034
    call Serial_SetFarCallback                    ; $4037

    dwb Frame_UpdateAll

    call Lcd_SetupInline                          ; $403D

    db $a3, $e4, $e4, $d0, $10, $10, $07, $90, $ff, $40, $03

    ; Photo 0, with its frame.
    ei                                            ; $404B
    ld a, $00                                     ; $404C
    ld b, BANK(Photo_LoadToBufferAndVram)         ; $404E
    ld hl, Photo_LoadToBufferAndVram              ; $4050
    call Far_CallKeepA                            ; $4053
    ld a, [wSlotTagBorder]                        ; $4056
    ld [wMode06_State00_D931], a                  ; $4059
    ld a, [wMode06_State00_D931]                  ; $405C
    call FrameRec_LoadDefault                     ; $405F

    ; The fade in.
    ld b, MODE_EMPTY_FRAME1_A                     ; $4062
    ld c, STATE_1A_EMPTY_PHOTO_FRAME              ; $4064
    call Fade_GoTo                                ; $4066
    ret                                           ; $4069



; ================================================================================================================
; Mode1A_State01
; Mode $1A: B fades to the Play menu.
; -- cross-references, generated from the code --
; Calls: Fade_GoToB
; Reads: wKeysNew
; Listed in: Mode1A_StateTable
; ================================================================================================================
; C: handler of state $01 of mode $1A (word 1 of Mode1A_StateTable)
Mode1A_State01::
    ld a, [wKeysNew]                              ; $406A
    bit PADB_B, a                                 ; $406D
    jr z, jr_007_4078                             ; $406F

    ld b, MODE_PLAY_MENU                          ; $4071
    ld c, $00                                     ; $4073
    call Fade_GoToB                               ; $4075

jr_007_4078:
    ret                                           ; $4078



; ================================================================================================================
; Mode1A_EmptyFrame1A
; ModeTable entry $1A: forced BGB screen (an empty photo frame). (I)
; -- cross-references, generated from the code --
; Calls: JumpTable_ByA
; Reads: hState
; Listed in: ModeTable
; ================================================================================================================
; I: ModeTable entry $1A: forced BGB screen (an empty photo frame)
Mode1A_EmptyFrame1A::
    ldh a, [hState]                               ; $4079
    ld hl, Mode1A_StateTable                      ; $407B
    call JumpTable_ByA                            ; $407E
    jp Far_Return                                 ; $4081



; ================================================================================================================
; Mode1A_StateTable
; -- cross-references, generated from the code --
; Data: 4 bytes
; Address taken by: Mode1A_EmptyFrame1A
; ================================================================================================================
; C: state table of mode $1A, read by $0189 with hFF8E
Mode1A_StateTable::
    dw Mode1A_State00
    dw Mode1A_State01


; ================================================================================================================
; Mode1B_State00
; Mode $1B, the printing screens' fruit game on its own: two far calls, the choice flag cleared, two far copies,
; the LCD, the printing game's music; the catches `wMode06_State23_D94F` cleared and 7 fruits to fall
; (`wMode06_State10_D950`); the catches and the record (`wPrintGameRecord`) in two digits ($97A0, $97D0); the
; game's four objects; a fade in to state 1. Nothing in the ROM enters this mode (roms/hello_kitty/README.md, The
; modes seen only by forcing).
; -- cross-references, generated from the code --
; Calls: Copy_FarInline, Fade_GoTo, Far_Call, Far_CallKeepA, Lcd_Off, Lcd_SetupInline, Oam_ClearShadow,
;     Object_Create (+ 1 more)
; Reads: wMode06_State23_D94F, wPrintGameRecord
; Writes: wMode06_State10_D950, wMode06_State23_D94F, wObjResult, wSndMusicReq
; Listed in: Mode1B_StateTable
; ================================================================================================================
; C: handler of state $00 of mode $1B (word 0 of Mode1B_StateTable)
Mode1B_State00::
    di                                            ; $4088

    ; Objects and scripts cleared with the LCD off; two far copies, the frame callback, the LCD, the music.
    call Lcd_Off                                  ; $4089
    call Oam_ClearShadow                          ; $408C
    ld b, BANK(Objects_ClearAll)                  ; $408F
    ld hl, Objects_ClearAll                       ; $4091
    call Far_Call                                 ; $4094
    ld b, BANK(ScriptSlots_Clear)                 ; $4097
    ld hl, ScriptSlots_Clear                      ; $4099
    call Far_Call                                 ; $409C
    xor a                                         ; $409F
    ld [wObjResult], a                            ; $40A0
    call Copy_FarInline                           ; $40A3

    dwb Gfx_18_5800_Mode06_Printing_State23
    db $00, $80, $00, $18

    call Copy_FarInline                           ; $40AD

    dwb Map_32_7800_Mode1B_PrintingAppleGame_State00
    db $00, $98, $40, $02

    call Serial_SetFarCallback                    ; $40B7

    dwb Frame_UpdateAll

    call Lcd_SetupInline                          ; $40BD

    db $83, $e4, $e4, $d0, $00, $00, $00, $00, $ff, $00, $09

    push af                                       ; $40CB
    ld a, MUSIC_PRINTING_06_23                    ; $40CC
    ld [wSndMusicReq], a                          ; $40CE
    pop af                                        ; $40D1
    ei                                            ; $40D2
    xor a                                         ; $40D3

    ; No catch yet, 7 fruits; the catches and the record drawn as two digits.
    ld [wMode06_State23_D94F], a                  ; $40D4
    ld a, $07                                     ; $40D7
    ld [wMode06_State10_D950], a                  ; $40D9
    ld a, [wMode06_State23_D94F]                  ; $40DC
    ld de, $97a0                                  ; $40DF
    ld b, BANK(Number_DrawTwoDigits)              ; $40E2
    ld hl, Number_DrawTwoDigits                   ; $40E4
    call Far_CallKeepA                            ; $40E7
    ld a, [wPrintGameRecord]                      ; $40EA
    ld de, $97d0                                  ; $40ED
    ld b, BANK(Number_DrawTwoDigits)              ; $40F0
    ld hl, Number_DrawTwoDigits                   ; $40F2
    call Far_CallKeepA                            ; $40F5

    ; The game's four objects; fade in.
    ld de, ObjScript_02_75F0_Mode06_Printing_State24 ; $40F8
    call Object_Create                            ; $40FB
    ld de, ObjScript_02_7044_Mode06_Printing_State1F + $1C ; $40FE
    call Object_Create                            ; $4101
    ld de, ObjScript_02_7345_Mode06_Printing_State24 ; $4104
    call Object_Create                            ; $4107
    ld de, ObjScript_02_71F2_Mode06_Printing_State24 ; $410A
    call Object_Create                            ; $410D
    ld b, MODE_PRINTING_APPLE_GAME                ; $4110
    ld c, STATE_1B_PRINTING_CATCH_APPLES_GAME_PRINTER ; $4112
    call Fade_GoTo                                ; $4114
    ret                                           ; $4117



; ================================================================================================================
; Mode1B_State01
; Mode $1B: bit 1 of the choice flag or SELECT fades to the Play menu (the catches are never added to the Kitts).
; -- cross-references, generated from the code --
; Calls: Fade_GoToB
; Reads: wKeysNew, wObjResult
; Listed in: Mode1B_StateTable
; ================================================================================================================
; C: handler of state $01 of mode $1B (word 1 of Mode1B_StateTable)
Mode1B_State01::
    ; Bit 1 of the choice flag: the play menu.
    ld a, [wObjResult]                            ; $4118
    bit 1, a                                      ; $411B
    jr z, jr_007_4127                             ; $411D

    ld b, MODE_PLAY_MENU                          ; $411F
    ld c, $00                                     ; $4121
    call Fade_GoToB                               ; $4123
    ret                                           ; $4126


    ; SELECT: the same.
jr_007_4127:
    ld a, [wKeysNew]                              ; $4127
    bit PADB_SELECT, a                            ; $412A
    jr z, jr_007_4136                             ; $412C

    ld b, MODE_PLAY_MENU                          ; $412E
    ld c, $00                                     ; $4130
    call Fade_GoToB                               ; $4132
    ret                                           ; $4135


jr_007_4136:
    ret                                           ; $4136



; ================================================================================================================
; Mode1B_PrintingAppleGame
; ModeTable entry $1B: forced BGB screen (printing: catch the apples while the printer works). (I)
; -- cross-references, generated from the code --
; Calls: JumpTable_ByA
; Reads: hState
; Listed in: ModeTable
; ================================================================================================================
; I: ModeTable entry $1B: forced BGB screen (printing: catch the apples while the printer works)
Mode1B_PrintingAppleGame::
    ldh a, [hState]                               ; $4137
    ld hl, Mode1B_StateTable                      ; $4139
    call JumpTable_ByA                            ; $413C
    jp Far_Return                                 ; $413F



; ================================================================================================================
; Mode1B_StateTable
; -- cross-references, generated from the code --
; Data: 4 bytes
; Address taken by: Mode1B_PrintingAppleGame
; ================================================================================================================
; C: state table of mode $1B, read by $0189 with hFF8E
Mode1B_StateTable::
    dw Mode1B_State00
    dw Mode1B_State01


; ================================================================================================================
; Mode1C_State00
; Mode $1C set-up, the same code as mode $19: two far calls, two far copies, the tile toggle at line $1F, one
; object, the LCD; photo 0 loaded (`Photo_LoadToBufferAndVram`) and its frame drawn (`wSlotTagBorder` to
; `wMode06_State00_D931`, `FrameRec_LoadDefault`); a fade in to state 1. Nothing in the ROM enters this mode
; (roms/hello_kitty/README.md, The modes seen only by forcing). Forced, it shows an empty flower-and-apple frame.
; -- cross-references, generated from the code --
; Calls: Copy_FarInline, Fade_GoTo, Far_Call, Far_CallKeepA, FrameRec_LoadDefault, Lcd_Off, Lcd_SetupInline,
;     Oam_ClearShadow (+ 3 more)
; Reads: wMode06_State00_D931, wSlotTagBorder
; Writes: wMode06_State00_D931
; Listed in: Mode1C_StateTable
; ================================================================================================================
; C: handler of state $00 of mode $1C (word 0 of Mode1C_StateTable)
Mode1C_State00::
    ; Screen off, objects and scripts cleared.
    di                                            ; $4146
    call Lcd_Off                                  ; $4147
    call Oam_ClearShadow                          ; $414A
    ld b, BANK(Objects_ClearAll)                  ; $414D
    ld hl, Objects_ClearAll                       ; $414F
    call Far_Call                                 ; $4152
    ld b, BANK(ScriptSlots_Clear)                 ; $4155
    ld hl, ScriptSlots_Clear                      ; $4157
    call Far_Call                                 ; $415A

    ; Tiles and map.
    call Copy_FarInline                           ; $415D

    dwb Gfx_23_7350_Mode02_TakePhotos_State00
    db $00, $86, $00, $04

    call Copy_FarInline                           ; $4167

    dwb Gfx_31_75F0_Mode02_TakePhotos_State00
    db $00, $98, $00, $04

    ; The callbacks, one object and the LCD.
    call Stat_SetTileToggleCAt1F                  ; $4171
    ld bc, $3800                                  ; $4174
    ld de, ObjScript_02_6DD0_Mode05_StampWindow_State06 + $30 ; $4177
    call Object_CreateWithParam                   ; $417A
    call Serial_SetFarCallback                    ; $417D

    dwb Frame_UpdateAll

    call Lcd_SetupInline                          ; $4183

    db $a3, $e4, $e4, $d0, $10, $10, $07, $90, $ff, $40, $03

    ; Photo 0, with its frame.
    ei                                            ; $4191
    ld a, $00                                     ; $4192
    ld b, BANK(Photo_LoadToBufferAndVram)         ; $4194
    ld hl, Photo_LoadToBufferAndVram              ; $4196
    call Far_CallKeepA                            ; $4199
    ld a, [wSlotTagBorder]                        ; $419C
    ld [wMode06_State00_D931], a                  ; $419F
    ld a, [wMode06_State00_D931]                  ; $41A2
    call FrameRec_LoadDefault                     ; $41A5

    ; The fade in.
    ld b, MODE_EMPTY_FRAME1_C                     ; $41A8
    ld c, STATE_1C_EMPTY_PHOTO_FRAME              ; $41AA
    call Fade_GoTo                                ; $41AC
    ret                                           ; $41AF



; ================================================================================================================
; Mode1C_State01
; Mode $1C: B fades to the Play menu.
; -- cross-references, generated from the code --
; Calls: Fade_GoToB
; Reads: wKeysNew
; Listed in: Mode1C_StateTable
; ================================================================================================================
; C: handler of state $01 of mode $1C (word 1 of Mode1C_StateTable)
Mode1C_State01::
    ld a, [wKeysNew]                              ; $41B0
    bit PADB_B, a                                 ; $41B3
    jr z, jr_007_41be                             ; $41B5

    ld b, MODE_PLAY_MENU                          ; $41B7
    ld c, $00                                     ; $41B9
    call Fade_GoToB                               ; $41BB

jr_007_41be:
    ret                                           ; $41BE



; ================================================================================================================
; Mode1C_EmptyFrame1C
; ModeTable entry $1C: forced BGB screen (an empty photo frame). (I)
; -- cross-references, generated from the code --
; Calls: JumpTable_ByA
; Reads: hState
; Listed in: ModeTable
; ================================================================================================================
; I: ModeTable entry $1C: forced BGB screen (an empty photo frame)
Mode1C_EmptyFrame1C::
    ldh a, [hState]                               ; $41BF
    ld hl, Mode1C_StateTable                      ; $41C1
    call JumpTable_ByA                            ; $41C4
    jp Far_Return                                 ; $41C7



; ================================================================================================================
; Mode1C_StateTable
; -- cross-references, generated from the code --
; Data: 4 bytes
; Address taken by: Mode1C_EmptyFrame1C
; ================================================================================================================
; C: state table of mode $1C, read by $0189 with hFF8E
Mode1C_StateTable::
    dw Mode1C_State00
    dw Mode1C_State01


; ================================================================================================================
; FrameCorner_Draw_Tbl41CE
; -- cross-references, generated from the code --
; Data: 324 bytes
; Shown on: mode $0F state $00
; Address taken by: Mode0F_State00, TakePhotos_ResetFrameState
; ================================================================================================================
; C: read in the runs by FrameCorner_Draw; first read on the screen Mode02_TakePhotos_State01
; (trace/read_screens_kitty*.npz)
FrameCorner_Draw_Tbl41CE::
    dwb Frame_34_4000_Mode02_TakePhotos_State01
    dw Frame_34_4000_Mode02_TakePhotos_State01 + $380
    db BANK(Frame_34_4000_Mode02_TakePhotos_State01)
    dw Frame_34_4000_Mode02_TakePhotos_State01 + $700
    db BANK(Frame_34_4000_Mode02_TakePhotos_State01)
    dw Frame_34_4000_Mode02_TakePhotos_State01 + $A80
    db BANK(Frame_34_4000_Mode02_TakePhotos_State01)
    dw Frame_34_4000_Mode02_TakePhotos_State01 + $E00
    db BANK(Frame_34_4000_Mode02_TakePhotos_State01)
    dw Frame_34_4000_Mode02_TakePhotos_State01 + $1180
    db BANK(Frame_34_4000_Mode02_TakePhotos_State01)
    dw Frame_34_4000_Mode02_TakePhotos_State01 + $1500
    db BANK(Frame_34_4000_Mode02_TakePhotos_State01)
    dw Frame_34_4000_Mode02_TakePhotos_State01 + $1880
    db BANK(Frame_34_4000_Mode02_TakePhotos_State01)
    dw Frame_32_4000_Mode02_TakePhotos_State01 + $2A00
    db BANK(Frame_32_4000_Mode02_TakePhotos_State01)
    dw Frame_32_4000_Mode02_TakePhotos_State01 + $2D80
    db BANK(Frame_32_4000_Mode02_TakePhotos_State01)
    dw Frame_32_4000_Mode02_TakePhotos_State01 + $3100
    db BANK(Frame_32_4000_Mode02_TakePhotos_State01)
    dw Frame_32_4000_Mode02_TakePhotos_State01 + $3480
    db BANK(Frame_32_4000_Mode02_TakePhotos_State01)
    dwb Frame_33_4000_Mode02_TakePhotos_State01
    dw Frame_33_4000_Mode02_TakePhotos_State01 + $380
    db BANK(Frame_33_4000_Mode02_TakePhotos_State01)
    dw Frame_33_4000_Mode02_TakePhotos_State01 + $700
    db BANK(Frame_33_4000_Mode02_TakePhotos_State01)
    dw Frame_33_4000_Mode02_TakePhotos_State01 + $A80
    db BANK(Frame_33_4000_Mode02_TakePhotos_State01)
    dw Frame_34_4000_Mode02_TakePhotos_State01 + $1C00
    db BANK(Frame_34_4000_Mode02_TakePhotos_State01)
    dw Frame_34_4000_Mode02_TakePhotos_State01 + $1F80
    db BANK(Frame_34_4000_Mode02_TakePhotos_State01)
    dw Frame_34_4000_Mode02_TakePhotos_State01 + $2300
    db BANK(Frame_34_4000_Mode02_TakePhotos_State01)
    dw Frame_34_4000_Mode02_TakePhotos_State01 + $2680
    db BANK(Frame_34_4000_Mode02_TakePhotos_State01)
    dw Frame_35_4000_Mode02_TakePhotos_State01 + $E00
    db BANK(Frame_35_4000_Mode02_TakePhotos_State01)
    dw Frame_35_4000_Mode02_TakePhotos_State01 + $1180
    db BANK(Frame_35_4000_Mode02_TakePhotos_State01)
    dw Frame_35_4000_Mode02_TakePhotos_State01 + $1500
    db BANK(Frame_35_4000_Mode02_TakePhotos_State01)
    dw Frame_35_4000_Mode02_TakePhotos_State01 + $1880
    db BANK(Frame_35_4000_Mode02_TakePhotos_State01)
    dw Frame_35_4000_Mode02_TakePhotos_State01 + $1C00
    db BANK(Frame_35_4000_Mode02_TakePhotos_State01)
    dw Frame_35_4000_Mode02_TakePhotos_State01 + $1F80
    db BANK(Frame_35_4000_Mode02_TakePhotos_State01)
    dw Frame_35_4000_Mode02_TakePhotos_State01 + $2300
    db BANK(Frame_35_4000_Mode02_TakePhotos_State01)
    dw Frame_35_4000_Mode02_TakePhotos_State01 + $2680
    db BANK(Frame_35_4000_Mode02_TakePhotos_State01)
    dw Frame_34_4000_Mode02_TakePhotos_State01 + $2A00
    db BANK(Frame_34_4000_Mode02_TakePhotos_State01)
    dw Frame_34_4000_Mode02_TakePhotos_State01 + $2D80
    db BANK(Frame_34_4000_Mode02_TakePhotos_State01)
    dw Frame_34_4000_Mode02_TakePhotos_State01 + $3100
    db BANK(Frame_34_4000_Mode02_TakePhotos_State01)
    dw Frame_34_4000_Mode02_TakePhotos_State01 + $3480
    db BANK(Frame_34_4000_Mode02_TakePhotos_State01)
    dwb Frame_35_4000_Mode02_TakePhotos_State01
    dw Frame_35_4000_Mode02_TakePhotos_State01 + $380
    db BANK(Frame_35_4000_Mode02_TakePhotos_State01)
    dw Frame_35_4000_Mode02_TakePhotos_State01 + $700
    db BANK(Frame_35_4000_Mode02_TakePhotos_State01)
    dw Frame_35_4000_Mode02_TakePhotos_State01 + $A80
    db BANK(Frame_35_4000_Mode02_TakePhotos_State01)
    dw Frame_32_4000_Mode02_TakePhotos_State01 + $1C00
    db BANK(Frame_32_4000_Mode02_TakePhotos_State01)
    dw Frame_32_4000_Mode02_TakePhotos_State01 + $1F80
    db BANK(Frame_32_4000_Mode02_TakePhotos_State01)
    dw Frame_32_4000_Mode02_TakePhotos_State01 + $2300
    db BANK(Frame_32_4000_Mode02_TakePhotos_State01)
    dw Frame_32_4000_Mode02_TakePhotos_State01 + $2680
    db BANK(Frame_32_4000_Mode02_TakePhotos_State01)
    dwb Frame_30_4000_Mode02_TakePhotos_State01
    dw Frame_30_4000_Mode02_TakePhotos_State01 + $380
    db BANK(Frame_30_4000_Mode02_TakePhotos_State01)
    dw Frame_30_4000_Mode02_TakePhotos_State01 + $700
    db BANK(Frame_30_4000_Mode02_TakePhotos_State01)
    dw Frame_30_4000_Mode02_TakePhotos_State01 + $A80
    db BANK(Frame_30_4000_Mode02_TakePhotos_State01)
    dw Frame_30_4000_Mode02_TakePhotos_State01 + $E00
    db BANK(Frame_30_4000_Mode02_TakePhotos_State01)
    dwb Frame_30_5180_Mode02_TakePhotos_State01
    dw Frame_30_5180_Mode02_TakePhotos_State01 + $380
    db BANK(Frame_30_5180_Mode02_TakePhotos_State01)
    dw Frame_30_5180_Mode02_TakePhotos_State01 + $700
    db BANK(Frame_30_5180_Mode02_TakePhotos_State01)
    dw Gfx_2E_4000_Mode11_StrawberryChannel_State07 + $2A00
    db BANK(Gfx_2E_4000_Mode11_StrawberryChannel_State07)
    dw Frame_2E_6A1E_Mode02_TakePhotos_State01 + $362
    db BANK(Frame_2E_6A1E_Mode02_TakePhotos_State01)
    dw Frame_2E_6A1E_Mode02_TakePhotos_State01 + $6E2
    db BANK(Frame_2E_6A1E_Mode02_TakePhotos_State01)
    dw Frame_2E_6A1E_Mode02_TakePhotos_State01 + $A62
    db BANK(Frame_2E_6A1E_Mode02_TakePhotos_State01)
    dwb Frame_2F_4000_Mode02_TakePhotos_State01
    dw Frame_2F_4000_Mode02_TakePhotos_State01 + $380
    db BANK(Frame_2F_4000_Mode02_TakePhotos_State01)
    dw Frame_2F_4000_Mode02_TakePhotos_State01 + $700
    db BANK(Frame_2F_4000_Mode02_TakePhotos_State01)
    dw Frame_2F_4000_Mode02_TakePhotos_State01 + $A80
    db BANK(Frame_2F_4000_Mode02_TakePhotos_State01)
    dw Frame_30_5180_Mode02_TakePhotos_State01 + $A80
    db BANK(Frame_30_5180_Mode02_TakePhotos_State01)
    dw Frame_30_5180_Mode02_TakePhotos_State01 + $E00
    db BANK(Frame_30_5180_Mode02_TakePhotos_State01)
    dw Frame_30_5180_Mode02_TakePhotos_State01 + $1180
    db BANK(Frame_30_5180_Mode02_TakePhotos_State01)
    dw Frame_30_5180_Mode02_TakePhotos_State01 + $1500
    db BANK(Frame_30_5180_Mode02_TakePhotos_State01)
    dwb Frame_32_4000_Mode02_TakePhotos_State01
    dw Frame_32_4000_Mode02_TakePhotos_State01 + $380
    db BANK(Frame_32_4000_Mode02_TakePhotos_State01)
    dw Frame_32_4000_Mode02_TakePhotos_State01 + $700
    db BANK(Frame_32_4000_Mode02_TakePhotos_State01)
    dw Frame_32_4000_Mode02_TakePhotos_State01 + $A80
    db BANK(Frame_32_4000_Mode02_TakePhotos_State01)
    dw Frame_32_4000_Mode02_TakePhotos_State01 + $E00
    db BANK(Frame_32_4000_Mode02_TakePhotos_State01)
    dw Frame_32_4000_Mode02_TakePhotos_State01 + $1180
    db BANK(Frame_32_4000_Mode02_TakePhotos_State01)
    dw Frame_32_4000_Mode02_TakePhotos_State01 + $1500
    db BANK(Frame_32_4000_Mode02_TakePhotos_State01)
    dw Frame_32_4000_Mode02_TakePhotos_State01 + $1880
    db BANK(Frame_32_4000_Mode02_TakePhotos_State01)
    dw Frame_30_5180_Mode02_TakePhotos_State01 + $1880
    db BANK(Frame_30_5180_Mode02_TakePhotos_State01)
    dw Frame_30_5180_Mode02_TakePhotos_State01 + $1C00
    db BANK(Frame_30_5180_Mode02_TakePhotos_State01)
    dw Frame_30_5180_Mode02_TakePhotos_State01 + $1F80
    db BANK(Frame_30_5180_Mode02_TakePhotos_State01)
    dw Frame_30_5180_Mode02_TakePhotos_State01 + $2300
    db BANK(Frame_30_5180_Mode02_TakePhotos_State01)
    dwb Frame_31_4000_Mode02_TakePhotos_State01
    dw Frame_31_4000_Mode02_TakePhotos_State01 + $380
    db BANK(Frame_31_4000_Mode02_TakePhotos_State01)
    dwb Frame_31_4700_Mode02_TakePhotos_State01
    dw Frame_31_4700_Mode02_TakePhotos_State01 + $380
    db BANK(Frame_31_4700_Mode02_TakePhotos_State01)
    dw Frame_38_4E00_Mode02_TakePhotos_State01 + $1C00
    db BANK(Frame_38_4E00_Mode02_TakePhotos_State01)
    dw Frame_38_4E00_Mode02_TakePhotos_State01 + $1F80
    db BANK(Frame_38_4E00_Mode02_TakePhotos_State01)
    dw Frame_38_4E00_Mode02_TakePhotos_State01 + $2300
    db BANK(Frame_38_4E00_Mode02_TakePhotos_State01)
    dw Frame_38_4E00_Mode02_TakePhotos_State01 + $2680
    db BANK(Frame_38_4E00_Mode02_TakePhotos_State01)
    dwb Frame_39_4000_Mode02_TakePhotos_State01
    dw Frame_39_4000_Mode02_TakePhotos_State01 + $380
    db BANK(Frame_39_4000_Mode02_TakePhotos_State01)
    dw Frame_39_4000_Mode02_TakePhotos_State01 + $700
    db BANK(Frame_39_4000_Mode02_TakePhotos_State01)
    dw Frame_39_4000_Mode02_TakePhotos_State01 + $A80
    db BANK(Frame_39_4000_Mode02_TakePhotos_State01)
    dwb Frame_38_4E00_Mode02_TakePhotos_State01
    dw Frame_38_4E00_Mode02_TakePhotos_State01 + $380
    db BANK(Frame_38_4E00_Mode02_TakePhotos_State01)
    dw Frame_38_4E00_Mode02_TakePhotos_State01 + $700
    db BANK(Frame_38_4E00_Mode02_TakePhotos_State01)
    dw Frame_38_4E00_Mode02_TakePhotos_State01 + $A80
    db BANK(Frame_38_4E00_Mode02_TakePhotos_State01)
    dw Frame_38_4E00_Mode02_TakePhotos_State01 + $E00
    db BANK(Frame_38_4E00_Mode02_TakePhotos_State01)
    dw Frame_38_4E00_Mode02_TakePhotos_State01 + $1180
    db BANK(Frame_38_4E00_Mode02_TakePhotos_State01)
    dw Frame_38_4E00_Mode02_TakePhotos_State01 + $1500
    db BANK(Frame_38_4E00_Mode02_TakePhotos_State01)
    dw Frame_38_4E00_Mode02_TakePhotos_State01 + $1880
    db BANK(Frame_38_4E00_Mode02_TakePhotos_State01)
    dw Frame_39_4000_Mode02_TakePhotos_State01 + $E00
    db BANK(Frame_39_4000_Mode02_TakePhotos_State01)
    dw Frame_39_4000_Mode02_TakePhotos_State01 + $1180
    db BANK(Frame_39_4000_Mode02_TakePhotos_State01)
    dw Frame_39_4000_Mode02_TakePhotos_State01 + $1500
    db BANK(Frame_39_4000_Mode02_TakePhotos_State01)
    dw Frame_39_4000_Mode02_TakePhotos_State01 + $1880
    db BANK(Frame_39_4000_Mode02_TakePhotos_State01)
    dwb Frame_3A_4000_Mode02_TakePhotos_State01
    dw Frame_3A_4000_Mode02_TakePhotos_State01 + $380
    db BANK(Frame_3A_4000_Mode02_TakePhotos_State01)
    dw Frame_3A_4000_Mode02_TakePhotos_State01 + $700
    db BANK(Frame_3A_4000_Mode02_TakePhotos_State01)
    dw Frame_3A_4000_Mode02_TakePhotos_State01 + $A80
    db BANK(Frame_3A_4000_Mode02_TakePhotos_State01)
    dw Frame_3A_4000_Mode02_TakePhotos_State01 + $E00
    db BANK(Frame_3A_4000_Mode02_TakePhotos_State01)
    dw Frame_3A_4000_Mode02_TakePhotos_State01 + $1180
    db BANK(Frame_3A_4000_Mode02_TakePhotos_State01)
    dw Frame_3A_4000_Mode02_TakePhotos_State01 + $1500
    db BANK(Frame_3A_4000_Mode02_TakePhotos_State01)
    dw Frame_3A_4000_Mode02_TakePhotos_State01 + $1880
    db BANK(Frame_3A_4000_Mode02_TakePhotos_State01)
    dw Frame_39_4000_Mode02_TakePhotos_State01 + $1C00
    db BANK(Frame_39_4000_Mode02_TakePhotos_State01)
    dw Frame_39_4000_Mode02_TakePhotos_State01 + $1F80
    db BANK(Frame_39_4000_Mode02_TakePhotos_State01)
    dw Frame_39_4000_Mode02_TakePhotos_State01 + $2300
    db BANK(Frame_39_4000_Mode02_TakePhotos_State01)
    dw Frame_39_4000_Mode02_TakePhotos_State01 + $2680
    db BANK(Frame_39_4000_Mode02_TakePhotos_State01)


; ================================================================================================================
; FrameAnim_StepA
; Animation channel A of the camera frame: timer $D903 - 1; at 0 the index $D8FF + 1 and the next 5-byte keyframe
; (DE + 5 x index) gives the new timer, $FF loops to 0; HL = the keyframe.
; -- cross-references, generated from the code --
; Called by: CameraFrame_Type00to03, CameraFrame_Type04, CameraFrame_Type05, CameraFrame_Type06,
;     CameraFrame_Type08, CameraFrame_Type09, CameraFrame_Type10, CameraFrame_Type12 (+ 4 more)
; Calls: FrameAnim_KeyAddrA
; Reads: wFrameAnim_StepA_D8FF
; Writes: wFrameAnim_StepA_D8FF, wFrameAnim_StepA_D903
; Takes the address of: wFrameAnim_StepA_D903
; ================================================================================================================
; C: animation channel A of the camera frame: timer $D903 - 1; at 0 the index $D8FF + 1 and the next 5-byte keyframe
; (DE + 5 x index) gives the new timer, $FF loops to 0; HL = the keyframe
FrameAnim_StepA::
    ; This image lasts a little longer?
    ld hl, wFrameAnim_StepA_D903                  ; $4312
    dec [hl]                                      ; $4315
    jr nz, jr_007_432b                            ; $4316

    ; No: the next one.
    ld a, [wFrameAnim_StepA_D8FF]                 ; $4318
    inc a                                         ; $431B
    ld [wFrameAnim_StepA_D8FF], a                 ; $431C

    ; Its entry: the duration, then the pieces.
jr_007_431f:
    call FrameAnim_KeyAddrA                       ; $431F
    ld a, [hl+]                                   ; $4322
    cp $ff                                        ; $4323
    jr z, jr_007_4330                             ; $4325

    ld [wFrameAnim_StepA_D903], a                 ; $4327
    ret                                           ; $432A


    ; Yes: the same entry.
jr_007_432b:
    call FrameAnim_KeyAddrA                       ; $432B
    inc hl                                        ; $432E
    ret                                           ; $432F


    ; $FF: the first image again.
jr_007_4330:
    xor a                                         ; $4330
    ld [wFrameAnim_StepA_D8FF], a                 ; $4331
    jr jr_007_431f                                ; $4334


; ================================================================================================================
; FrameAnim_KeyAddrA
; HL = DE + 5 x [$D8FF].
; -- cross-references, generated from the code --
; Called by: FrameAnim_StepA
; Calls: Mul_8x8
; Reads: wFrameAnim_StepA_D8FF
; ================================================================================================================
; C: HL = DE + 5 x [$D8FF]
FrameAnim_KeyAddrA::
    ld a, [wFrameAnim_StepA_D8FF]                 ; $4336
    ld c, $05                                     ; $4339
    call Mul_8x8                                  ; $433B
    add hl, de                                    ; $433E
    ret                                           ; $433F



; ================================================================================================================
; FrameAnim_StepB
; Animation channel B of the camera frame: timer $D904 - 1; at 0 the index $D900 + 1 and the next 5-byte keyframe
; (DE + 5 x index) gives the new timer, $FF loops to 0; HL = the keyframe.
; -- cross-references, generated from the code --
; Called by: CameraFrame_Type12, CameraFrame_Type13, CameraFrame_Type14, CameraFrame_Type16, CameraFrame_Type17,
;     CameraFrame_Type18, CameraFrame_Type19, CameraFrame_Type20 (+ 1 more)
; Calls: FrameAnim_KeyAddrB
; Reads: wFrameAnim_StepB_D900
; Writes: wFrameAnim_StepB_D900, wFrameAnim_StepB_D904
; Takes the address of: wFrameAnim_StepB_D904
; ================================================================================================================
; C: animation channel B of the camera frame: timer $D904 - 1; at 0 the index $D900 + 1 and the next 5-byte keyframe
; (DE + 5 x index) gives the new timer, $FF loops to 0; HL = the keyframe
FrameAnim_StepB::
    ; This image lasts a little longer?
    ld hl, wFrameAnim_StepB_D904                  ; $4340
    dec [hl]                                      ; $4343
    jr nz, jr_007_4359                            ; $4344

    ; No: the next one.
    ld a, [wFrameAnim_StepB_D900]                 ; $4346
    inc a                                         ; $4349
    ld [wFrameAnim_StepB_D900], a                 ; $434A

    ; Its entry: the duration, then the pieces.
jr_007_434d:
    call FrameAnim_KeyAddrB                       ; $434D
    ld a, [hl+]                                   ; $4350
    cp $ff                                        ; $4351
    jr z, jr_007_435e                             ; $4353

    ld [wFrameAnim_StepB_D904], a                 ; $4355
    ret                                           ; $4358


    ; Yes: the same entry.
jr_007_4359:
    call FrameAnim_KeyAddrB                       ; $4359
    inc hl                                        ; $435C
    ret                                           ; $435D


    ; $FF: the first image again.
jr_007_435e:
    xor a                                         ; $435E
    ld [wFrameAnim_StepB_D900], a                 ; $435F
    jr jr_007_434d                                ; $4362


; ================================================================================================================
; FrameAnim_KeyAddrB
; HL = DE + 5 x [$D900].
; -- cross-references, generated from the code --
; Called by: FrameAnim_StepB
; Calls: Mul_8x8
; Reads: wFrameAnim_StepB_D900
; ================================================================================================================
; C: HL = DE + 5 x [$D900]
FrameAnim_KeyAddrB::
    ld a, [wFrameAnim_StepB_D900]                 ; $4364
    ld c, $05                                     ; $4367
    call Mul_8x8                                  ; $4369
    add hl, de                                    ; $436C
    ret                                           ; $436D



; ================================================================================================================
; FrameAnim_StepC
; Animation channel C of the camera frame: timer $D905 - 1; at 0 the index $D901 + 1 and the next 5-byte keyframe
; (DE + 5 x index) gives the new timer, $FF loops to 0; HL = the keyframe.
; -- cross-references, generated from the code --
; Called by: CameraFrame_Type20, CameraFrame_Type21, CameraFrame_Type22
; Calls: FrameAnim_KeyAddrC
; Reads: wFrameAnim_StepC_D901
; Writes: wFrameAnim_StepC_D901, wFrameAnim_StepC_D905
; Takes the address of: wFrameAnim_StepC_D905
; ================================================================================================================
; C: animation channel C of the camera frame: timer $D905 - 1; at 0 the index $D901 + 1 and the next 5-byte keyframe
; (DE + 5 x index) gives the new timer, $FF loops to 0; HL = the keyframe
FrameAnim_StepC::
    ; This image lasts a little longer?
    ld hl, wFrameAnim_StepC_D905                  ; $436E
    dec [hl]                                      ; $4371
    jr nz, jr_007_4387                            ; $4372

    ; No: the next one.
    ld a, [wFrameAnim_StepC_D901]                 ; $4374
    inc a                                         ; $4377
    ld [wFrameAnim_StepC_D901], a                 ; $4378

    ; Its entry: the duration, then the pieces.
jr_007_437b:
    call FrameAnim_KeyAddrC                       ; $437B
    ld a, [hl+]                                   ; $437E
    cp $ff                                        ; $437F
    jr z, jr_007_438c                             ; $4381

    ld [wFrameAnim_StepC_D905], a                 ; $4383
    ret                                           ; $4386


    ; Yes: the same entry.
jr_007_4387:
    call FrameAnim_KeyAddrC                       ; $4387
    inc hl                                        ; $438A
    ret                                           ; $438B


    ; $FF: the first image again.
jr_007_438c:
    xor a                                         ; $438C
    ld [wFrameAnim_StepC_D901], a                 ; $438D
    jr jr_007_437b                                ; $4390


; ================================================================================================================
; FrameAnim_KeyAddrC
; HL = DE + 5 x [$D901].
; -- cross-references, generated from the code --
; Called by: FrameAnim_StepC
; Calls: Mul_8x8
; Reads: wFrameAnim_StepC_D901
; ================================================================================================================
; C: HL = DE + 5 x [$D901]
FrameAnim_KeyAddrC::
    ld a, [wFrameAnim_StepC_D901]                 ; $4392
    ld c, $05                                     ; $4395
    call Mul_8x8                                  ; $4397
    add hl, de                                    ; $439A
    ret                                           ; $439B



; ================================================================================================================
; FrameAnim_StepD
; Animation channel D of the camera frame: timer $D906 - 1; at 0 the index $D902 + 1 and the next 5-byte keyframe
; (DE + 5 x index) gives the new timer, $FF loops to 0; HL = the keyframe.
; -- cross-references, generated from the code --
; Called by: CameraFrame_Type20, CameraFrame_Type21, CameraFrame_Type22, CameraFrame_Type23
; Calls: FrameAnim_KeyAddrD
; Reads: wFrameAnim_StepD_D902
; Writes: wFrameAnim_StepD_D902, wFrameAnim_StepD_D906
; Takes the address of: wFrameAnim_StepD_D906
; ================================================================================================================
; C: animation channel D of the camera frame: timer $D906 - 1; at 0 the index $D902 + 1 and the next 5-byte keyframe
; (DE + 5 x index) gives the new timer, $FF loops to 0; HL = the keyframe
FrameAnim_StepD::
    ; This image lasts a little longer?
    ld hl, wFrameAnim_StepD_D906                  ; $439C
    dec [hl]                                      ; $439F
    jr nz, jr_007_43b5                            ; $43A0

    ; No: the next one.
    ld a, [wFrameAnim_StepD_D902]                 ; $43A2
    inc a                                         ; $43A5
    ld [wFrameAnim_StepD_D902], a                 ; $43A6

    ; Its entry: the duration, then the pieces.
jr_007_43a9:
    call FrameAnim_KeyAddrD                       ; $43A9
    ld a, [hl+]                                   ; $43AC
    cp $ff                                        ; $43AD
    jr z, jr_007_43ba                             ; $43AF

    ld [wFrameAnim_StepD_D906], a                 ; $43B1
    ret                                           ; $43B4


    ; Yes: the same entry.
jr_007_43b5:
    call FrameAnim_KeyAddrD                       ; $43B5
    inc hl                                        ; $43B8
    ret                                           ; $43B9


    ; $FF: the first image again.
jr_007_43ba:
    xor a                                         ; $43BA
    ld [wFrameAnim_StepD_D902], a                 ; $43BB
    jr jr_007_43a9                                ; $43BE


; ================================================================================================================
; FrameAnim_KeyAddrD
; HL = DE + 5 x [$D902].
; -- cross-references, generated from the code --
; Called by: FrameAnim_StepD
; Calls: Mul_8x8
; Reads: wFrameAnim_StepD_D902
; ================================================================================================================
; C: HL = DE + 5 x [$D902]
FrameAnim_KeyAddrD::
    ld a, [wFrameAnim_StepD_D902]                 ; $43C0
    ld c, $05                                     ; $43C3
    call Mul_8x8                                  ; $43C5
    add hl, de                                    ; $43C8
    ret                                           ; $43C9



; ================================================================================================================
; FrameCorner_DrawTopLeft
; FrameCorner_Draw at $C000 of the photo buffer.
; -- cross-references, generated from the code --
; Called by: CameraFrame_Type00to03, CameraFrame_Type06, CameraFrame_Type10, CameraFrame_Type16,
;     CameraFrame_Type20, FrameCorner_DrawSet, StrawberryCh_PageAddr
; Calls: FrameCorner_Draw
; ================================================================================================================
; C: FrameCorner_Draw at $C000 of the photo buffer
FrameCorner_DrawTopLeft::
    push hl                                       ; $43CA
    ld hl, $c000                                  ; $43CB
    call FrameCorner_Draw                         ; $43CE
    pop hl                                        ; $43D1
    ret                                           ; $43D2



; ================================================================================================================
; FrameCorner_DrawTopRight
; FrameCorner_Draw at $C080 of the photo buffer.
; -- cross-references, generated from the code --
; Called by: CameraFrame_Type00to03, CameraFrame_Type04, CameraFrame_Type05, CameraFrame_Type10,
;     CameraFrame_Type12, CameraFrame_Type13, CameraFrame_Type20, CameraFrame_Type21 (+ 2 more)
; Calls: FrameCorner_Draw
; ================================================================================================================
; C: FrameCorner_Draw at $C080 of the photo buffer
FrameCorner_DrawTopRight::
    push hl                                       ; $43D3
    ld hl, $c080                                  ; $43D4
    call FrameCorner_Draw                         ; $43D7
    pop hl                                        ; $43DA
    ret                                           ; $43DB



; ================================================================================================================
; FrameCorner_DrawBottomLeft
; FrameCorner_Draw at $C700 of the photo buffer.
; -- cross-references, generated from the code --
; Called by: CameraFrame_Type00to03, CameraFrame_Type06, CameraFrame_Type08, CameraFrame_Type09,
;     CameraFrame_Type12, CameraFrame_Type13, CameraFrame_Type14, CameraFrame_Type20 (+ 4 more)
; Calls: FrameCorner_Draw
; ================================================================================================================
; C: FrameCorner_Draw at $C700 of the photo buffer
FrameCorner_DrawBottomLeft::
    push hl                                       ; $43DC
    ld hl, $c700                                  ; $43DD
    call FrameCorner_Draw                         ; $43E0
    pop hl                                        ; $43E3
    ret                                           ; $43E4



; ================================================================================================================
; FrameCorner_DrawBottomRight
; FrameCorner_Draw at $C780 of the photo buffer.
; -- cross-references, generated from the code --
; Called by: CameraFrame_Type00to03, CameraFrame_Type04, CameraFrame_Type05, CameraFrame_Type08,
;     CameraFrame_Type09, CameraFrame_Type16, CameraFrame_Type17, CameraFrame_Type18 (+ 7 more)
; Calls: FrameCorner_Draw
; ================================================================================================================
; C: FrameCorner_Draw at $C780 of the photo buffer
FrameCorner_DrawBottomRight::
    push hl                                       ; $43E5
    ld hl, $c780                                  ; $43E6
    call FrameCorner_Draw                         ; $43E9
    pop hl                                        ; $43EC
    ret                                           ; $43ED



; ================================================================================================================
; FrameCorner_Draw
; Piece A at HL: $FC-$FF fill the corner with shade 0-3 (07:4461), else the 3-byte record A of [$D92D] (address,
; bank) drawn by 00:0B7B.
; -- cross-references, generated from the code --
; Called by: FrameCorner_DrawBottomLeft, FrameCorner_DrawBottomRight, FrameCorner_DrawTopLeft,
;     FrameCorner_DrawTopRight
; Calls: Copy_PictureHalfRows, Mul_8x8
; Reads: wTakePhotos_ResetFrameState_D92D, wTakePhotos_ResetFrameState_D92E
; ================================================================================================================
; C: piece A at HL: $FC-$FF fill the corner with shade 0-3 (07:4461), else the 3-byte record A of [$D92D] (address,
; bank) drawn by 00:0B7B
FrameCorner_Draw::
    push hl                                       ; $43EE

    ; $FC-$FF: the block filled with one shade.
    cp $fc                                        ; $43EF
    jp z, Jump_007_441b                           ; $43F1

    cp $fd                                        ; $43F4
    jp z, Jump_007_4423                           ; $43F6

    cp $fe                                        ; $43F9
    jp z, Jump_007_442b                           ; $43FB

    cp $ff                                        ; $43FE
    jp z, Jump_007_4433                           ; $4400

    ; Otherwise the 3-byte record (address, bank) of the table set by the caller; the picture copied.
    ld c, $03                                     ; $4403
    call Mul_8x8                                  ; $4405
    ld a, [wTakePhotos_ResetFrameState_D92D]      ; $4408
    ld c, a                                       ; $440B
    ld a, [wTakePhotos_ResetFrameState_D92E]      ; $440C
    ld b, a                                       ; $440F
    add hl, bc                                    ; $4410
    ld a, [hl+]                                   ; $4411
    ld e, a                                       ; $4412
    ld a, [hl+]                                   ; $4413
    ld d, a                                       ; $4414
    ld a, [hl+]                                   ; $4415
    pop hl                                        ; $4416
    call Copy_PictureHalfRows                     ; $4417
    ret                                           ; $441A



; ================================================================================================================
; Jump_007_441b
; -- cross-references, generated from the code --
; Jumped to from: FrameCorner_Draw
; Calls: Fill_CornerBlock
; ================================================================================================================
Jump_007_441b:
    pop hl                                        ; $441B
    ld de, $0000                                  ; $441C
    call Fill_CornerBlock                         ; $441F
    ret                                           ; $4422



; ================================================================================================================
; Jump_007_4423
; -- cross-references, generated from the code --
; Jumped to from: FrameCorner_Draw
; Calls: Fill_CornerBlock
; ================================================================================================================
Jump_007_4423:
    pop hl                                        ; $4423
    ld de, $00ff                                  ; $4424
    call Fill_CornerBlock                         ; $4427
    ret                                           ; $442A



; ================================================================================================================
; Jump_007_442b
; -- cross-references, generated from the code --
; Jumped to from: FrameCorner_Draw
; Calls: Fill_CornerBlock
; ================================================================================================================
Jump_007_442b:
    pop hl                                        ; $442B
    ld de, $ff00                                  ; $442C
    call Fill_CornerBlock                         ; $442F
    ret                                           ; $4432



; ================================================================================================================
; Jump_007_4433
; -- cross-references, generated from the code --
; Jumped to from: FrameCorner_Draw
; Calls: Fill_CornerBlock
; ================================================================================================================
Jump_007_4433:
    pop hl                                        ; $4433
    ld de, $ffff                                  ; $4434
    call Fill_CornerBlock                         ; $4437
    ret                                           ; $443A



; ================================================================================================================
; Fill_PatternRow
; 8 x 16 bytes of the 2-byte pattern DE at HL.
; -- cross-references, generated from the code --
; Called by: Fill_CornerBlock
; ================================================================================================================
; C: 8 x 16 bytes of the 2-byte pattern DE at HL
Fill_PatternRow::
    ; Eight tiles.
    ld c, $08                                     ; $443B

    ; The two bytes of a line, eight times.
jr_007_443d:
    ld a, e                                       ; $443D
    ld [hl+], a                                   ; $443E
    ld a, d                                       ; $443F
    ld [hl+], a                                   ; $4440
    ld a, e                                       ; $4441
    ld [hl+], a                                   ; $4442
    ld a, d                                       ; $4443
    ld [hl+], a                                   ; $4444
    ld a, e                                       ; $4445
    ld [hl+], a                                   ; $4446
    ld a, d                                       ; $4447
    ld [hl+], a                                   ; $4448
    ld a, e                                       ; $4449
    ld [hl+], a                                   ; $444A
    ld a, d                                       ; $444B
    ld [hl+], a                                   ; $444C
    ld a, e                                       ; $444D
    ld [hl+], a                                   ; $444E
    ld a, d                                       ; $444F
    ld [hl+], a                                   ; $4450
    ld a, e                                       ; $4451
    ld [hl+], a                                   ; $4452
    ld a, d                                       ; $4453
    ld [hl+], a                                   ; $4454
    ld a, e                                       ; $4455
    ld [hl+], a                                   ; $4456
    ld a, d                                       ; $4457
    ld [hl+], a                                   ; $4458
    ld a, e                                       ; $4459
    ld [hl+], a                                   ; $445A
    ld a, d                                       ; $445B
    ld [hl+], a                                   ; $445C
    dec c                                         ; $445D
    jr nz, jr_007_443d                            ; $445E

    ret                                           ; $4460



; ================================================================================================================
; Fill_CornerBlock
; Seven Fill_PatternRow, $80 bytes apart.
; -- cross-references, generated from the code --
; Called by: Jump_007_441b, Jump_007_4423, Jump_007_442b, Jump_007_4433
; Calls: Fill_PatternRow
; ================================================================================================================
; C: seven Fill_PatternRow, $80 bytes apart
Fill_CornerBlock::
    ; Seven rows, $80 bytes apart.
    call Fill_PatternRow                          ; $4461
    ld bc, $0080                                  ; $4464
    add hl, bc                                    ; $4467
    call Fill_PatternRow                          ; $4468
    ld bc, $0080                                  ; $446B
    add hl, bc                                    ; $446E
    call Fill_PatternRow                          ; $446F
    ld bc, $0080                                  ; $4472
    add hl, bc                                    ; $4475
    call Fill_PatternRow                          ; $4476
    ld bc, $0080                                  ; $4479
    add hl, bc                                    ; $447C
    call Fill_PatternRow                          ; $447D
    ld bc, $0080                                  ; $4480
    add hl, bc                                    ; $4483
    call Fill_PatternRow                          ; $4484
    ld bc, $0080                                  ; $4487
    add hl, bc                                    ; $448A
    call Fill_PatternRow                          ; $448B
    ret                                           ; $448E



; ================================================================================================================
; CameraFrame_RunType
; Jump table 07:449C of 31 handlers by A (the frame type).
; -- cross-references, generated from the code --
; Address taken by: Cam_ApplyEffectOrFrame
; ================================================================================================================
; C: jump table 07:449C of 31 handlers by A (the frame type)
CameraFrame_RunType::
    sla a                                         ; $448F
    ld c, a                                       ; $4491
    ld b, $00                                     ; $4492
    ld hl, CameraFrame_RunType_JumpTbl449C        ; $4494
    add hl, bc                                    ; $4497
    ld a, [hl+]                                   ; $4498
    ld h, [hl]                                    ; $4499
    ld l, a                                       ; $449A
    jp hl                                         ; $449B



; ================================================================================================================
; CameraFrame_RunType_JumpTbl449C
; -- cross-references, generated from the code --
; Data: 64 bytes
; Shown on: mode $02 state $01 (Take photos: camera view), mode $0F state $0C (15 puzzle: the live camera)
; Address taken by: CameraFrame_RunType
; ================================================================================================================
; C: named by the code of CameraFrame_RunType (07:4494); read in the runs by CameraFrame_RunType; first read on the
; screen Mode02_TakePhotos_State01 (trace/read_screens_kitty*.npz)
CameraFrame_RunType_JumpTbl449C::
    dw CameraFrame_Type00to03
    dw CameraFrame_Type00to03
    dw CameraFrame_Type00to03
    dw CameraFrame_Type00to03
    dw CameraFrame_Type04
    dw CameraFrame_Type05
    dw CameraFrame_Type06
    dw CameraFrame_Type07
    dw CameraFrame_Type08
    dw CameraFrame_Type09
    dw CameraFrame_Type10
    dw CameraFrame_Type11
    dw CameraFrame_Type12
    dw CameraFrame_Type13
    dw CameraFrame_Type14
    dw CameraFrame_Type15
    dw CameraFrame_Type16
    dw CameraFrame_Type17
    dw CameraFrame_Type18
    dw CameraFrame_Type19
    dw CameraFrame_Type20
    dw CameraFrame_Type21
    dw CameraFrame_Type22
    dw CameraFrame_Type23
    dw CameraFrame_Type24
    dw CameraFrame_Type25
    dw CameraFrame_Type26
    dw CameraFrame_Type27
    dw CameraFrame_Type28
    dw CameraFrame_Type29
    dw CameraFrame_Type30
    dw CameraFrame_Type31


; ================================================================================================================
; CameraFrame_Type00to03
; Frame types 0-3: steps channel A over the keyframes of 07:4501 by [$D92F], draws the four corners.
; -- cross-references, generated from the code --
; Calls: FrameAnim_StepA, FrameCorner_DrawBottomLeft, FrameCorner_DrawBottomRight, FrameCorner_DrawTopLeft,
;     FrameCorner_DrawTopRight
; Reads: wTakePhotos_FrameCallback_D92F
; Listed in: CameraFrame_RunType_JumpTbl449C
; ================================================================================================================
; C: frame types 0-3: steps channel A over the keyframes of 07:4501 by [$D92F], draws the four corners
CameraFrame_Type00to03::
    ; The images of this type.
    ld a, [wTakePhotos_FrameCallback_D92F]        ; $44DC
    sla a                                         ; $44DF
    ld c, a                                       ; $44E1
    ld b, $00                                     ; $44E2
    ld hl, CameraFrame_Type00to03_Tbl4501         ; $44E4
    add hl, bc                                    ; $44E7
    ld e, [hl]                                    ; $44E8
    inc hl                                        ; $44E9
    ld d, [hl]                                    ; $44EA

    ; The current one: its four corners.
jr_007_44eb:
    call FrameAnim_StepA                          ; $44EB
    ld a, [hl+]                                   ; $44EE
    call FrameCorner_DrawTopLeft                  ; $44EF
    ld a, [hl+]                                   ; $44F2
    call FrameCorner_DrawTopRight                 ; $44F3
    ld a, [hl+]                                   ; $44F6
    call FrameCorner_DrawBottomLeft               ; $44F7
    ld a, [hl+]                                   ; $44FA
    call FrameCorner_DrawBottomRight              ; $44FB
    jp Far_Return                                 ; $44FE



; ================================================================================================================
; CameraFrame_Type00to03_Tbl4501
; -- cross-references, generated from the code --
; Data: 2 bytes
; Address taken by: CameraFrame_Type00to03
; ================================================================================================================
; C: named by the code of CameraFrame_Type00to03 (07:44E4); read in the runs by CameraFrame_Type00to03; first read on
; the screen Mode02_TakePhotos_State01 (trace/read_screens_kitty*.npz)
CameraFrame_Type00to03_Tbl4501::
    dw Mode04_StateTable + $4


; ================================================================================================================
; CameraFrame_Type24
; Frame type 24: jr back into CameraFrame_Type00to03 (not run in the core).
; -- cross-references, generated from the code --
; Listed in: CameraFrame_RunType_JumpTbl449C
; ================================================================================================================
; C: frame type 24: jr back into CameraFrame_Type00to03 (not run in the core)
CameraFrame_Type24::
    jr jr_007_44eb                                ; $4503


; ================================================================================================================
; CameraFrame_Type25
; Frame type 25: jr back into CameraFrame_Type00to03 (not run in the core).
; -- cross-references, generated from the code --
; Listed in: CameraFrame_RunType_JumpTbl449C
; ================================================================================================================
; C: frame type 25: jr back into CameraFrame_Type00to03 (not run in the core)
CameraFrame_Type25::
    jr jr_007_44eb                                ; $4505


; ================================================================================================================
; CameraFrame_Type26
; Frame type 26: jr back into CameraFrame_Type00to03 (not run in the core).
; -- cross-references, generated from the code --
; Listed in: CameraFrame_RunType_JumpTbl449C
; ================================================================================================================
; C: frame type 26: jr back into CameraFrame_Type00to03 (not run in the core)
CameraFrame_Type26::
    jr jr_007_44eb                                ; $4507


; ================================================================================================================
; CameraFrame_Type27
; Frame type 27: jr back into CameraFrame_Type00to03 (not run in the core).
; -- cross-references, generated from the code --
; Listed in: CameraFrame_RunType_JumpTbl449C
; ================================================================================================================
; C: frame type 27: jr back into CameraFrame_Type00to03 (not run in the core)
CameraFrame_Type27::
    jr jr_007_44eb                                ; $4509


; ================================================================================================================
; CameraFrame_Type28
; Frame type 28: jr back into CameraFrame_Type00to03 (not run in the core).
; -- cross-references, generated from the code --
; Listed in: CameraFrame_RunType_JumpTbl449C
; ================================================================================================================
; C: frame type 28: jr back into CameraFrame_Type00to03 (not run in the core)
CameraFrame_Type28::
    jr jr_007_44eb                                ; $450B


; ================================================================================================================
; CameraFrame_Type29
; Frame type 29: jr back into CameraFrame_Type00to03 (not run in the core).
; -- cross-references, generated from the code --
; Listed in: CameraFrame_RunType_JumpTbl449C
; ================================================================================================================
; C: frame type 29: jr back into CameraFrame_Type00to03 (not run in the core)
CameraFrame_Type29::
    jr jr_007_44eb                                ; $450D


; ================================================================================================================
; CameraFrame_Type30
; Frame type 30: jr back into CameraFrame_Type00to03 (not run in the core).
; -- cross-references, generated from the code --
; Listed in: CameraFrame_RunType_JumpTbl449C
; ================================================================================================================
; C: frame type 30: jr back into CameraFrame_Type00to03 (not run in the core)
CameraFrame_Type30::
    jr jr_007_44eb                                ; $450F


; ================================================================================================================
; CameraFrame_Type31
; Entry 31 of the frame type table 07:449C (32 words): a jr into CameraFrame_Type00to03 like types 24-30.
; -- cross-references, generated from the code --
; Listed in: CameraFrame_RunType_JumpTbl449C
; ================================================================================================================
; C: entry 31 of the frame type table 07:449C (32 words): a jr into CameraFrame_Type00to03 like types 24-30; code read
CameraFrame_Type31::
    jr jr_007_44eb                                ; $4511


; ================================================================================================================
; CameraFrame_Type04
; Frame type 4 of CameraFrame_RunType: steps one or two animation channels over a keyframe table of bank 7 and
; draws corners; some call 04:4A26 with an effect number.
; -- cross-references, generated from the code --
; Calls: Far_CallKeepA, FrameAnim_StepA, FrameCorner_DrawBottomRight, FrameCorner_DrawTopRight
; Listed in: CameraFrame_RunType_JumpTbl449C
; ================================================================================================================
; C: frame type 4 of CameraFrame_RunType: steps one or two animation channels over a keyframe table of bank 7 and
; draws corners; some call 04:4A26 with an effect number
CameraFrame_Type04::
    ld de, Mode04_StateTable + $82                ; $4513
    call FrameAnim_StepA                          ; $4516
    ld a, [hl+]                                   ; $4519
    call FrameCorner_DrawTopRight                 ; $451A
    ld a, [hl+]                                   ; $451D
    call FrameCorner_DrawBottomRight              ; $451E
    ld a, $0d                                     ; $4521
    ld b, BANK(Cam_DispatchEffect_Far)            ; $4523
    ld hl, Cam_DispatchEffect_Far                 ; $4525
    call Far_CallKeepA                            ; $4528
    jp Far_Return                                 ; $452B



; ================================================================================================================
; CameraFrame_Type05
; Frame type 5 of CameraFrame_RunType: steps one or two animation channels over a keyframe table of bank 7 and
; draws corners; some call 04:4A26 with an effect number.
; -- cross-references, generated from the code --
; Calls: FrameAnim_StepA, FrameCorner_DrawBottomRight, FrameCorner_DrawTopRight
; Listed in: CameraFrame_RunType_JumpTbl449C
; ================================================================================================================
; C: frame type 5 of CameraFrame_RunType: steps one or two animation channels over a keyframe table of bank 7 and
; draws corners; some call 04:4A26 with an effect number
CameraFrame_Type05::
    ld de, Mode04_StateTable + $82                ; $452E
    call FrameAnim_StepA                          ; $4531
    ld a, [hl+]                                   ; $4534
    call FrameCorner_DrawTopRight                 ; $4535
    ld a, [hl+]                                   ; $4538
    call FrameCorner_DrawBottomRight              ; $4539
    jp Far_Return                                 ; $453C



; ================================================================================================================
; CameraFrame_Type06
; Frame type 6 of CameraFrame_RunType: steps one or two animation channels over a keyframe table of bank 7 and
; draws corners; some call 04:4A26 with an effect number.
; -- cross-references, generated from the code --
; Calls: Far_CallKeepA, FrameAnim_StepA, FrameCorner_DrawBottomLeft, FrameCorner_DrawTopLeft
; Listed in: CameraFrame_RunType_JumpTbl449C
; ================================================================================================================
; C: frame type 6 of CameraFrame_RunType: steps one or two animation channels over a keyframe table of bank 7 and
; draws corners; some call 04:4A26 with an effect number
CameraFrame_Type06::
    ld de, Mode04_StateTable + $82                ; $453F
    call FrameAnim_StepA                          ; $4542
    ld a, [hl+]                                   ; $4545
    call FrameCorner_DrawTopLeft                  ; $4546
    ld a, [hl+]                                   ; $4549
    call FrameCorner_DrawBottomLeft               ; $454A
    ld a, $0e                                     ; $454D
    ld b, BANK(Cam_DispatchEffect_Far)            ; $454F
    ld hl, Cam_DispatchEffect_Far                 ; $4551
    call Far_CallKeepA                            ; $4554
    jp Far_Return                                 ; $4557



; ================================================================================================================
; CameraFrame_Type07
; Frame type 7 of CameraFrame_RunType: steps one or two animation channels over a keyframe table of bank 7 and
; draws corners; some call 04:4A26 with an effect number.
; -- cross-references, generated from the code --
; Calls: Far_CallKeepA
; Listed in: CameraFrame_RunType_JumpTbl449C
; ================================================================================================================
; C: frame type 7 of CameraFrame_RunType: steps one or two animation channels over a keyframe table of bank 7 and
; draws corners; some call 04:4A26 with an effect number
CameraFrame_Type07::
    ld a, $0e                                     ; $455A
    ld b, BANK(Cam_DispatchEffect_Far)            ; $455C
    ld hl, Cam_DispatchEffect_Far                 ; $455E
    call Far_CallKeepA                            ; $4561
    jp Far_Return                                 ; $4564



; ================================================================================================================
; CameraFrame_Type08
; Frame type 8 of CameraFrame_RunType: steps one or two animation channels over a keyframe table of bank 7 and
; draws corners; some call 04:4A26 with an effect number.
; -- cross-references, generated from the code --
; Calls: Far_CallKeepA, FrameAnim_StepA, FrameCorner_DrawBottomLeft, FrameCorner_DrawBottomRight
; Listed in: CameraFrame_RunType_JumpTbl449C
; ================================================================================================================
; C: frame type 8 of CameraFrame_RunType: steps one or two animation channels over a keyframe table of bank 7 and
; draws corners; some call 04:4A26 with an effect number
CameraFrame_Type08::
    ld de, Mode04_StateTable + $133               ; $4567
    call FrameAnim_StepA                          ; $456A
    ld a, [hl+]                                   ; $456D
    call FrameCorner_DrawBottomLeft               ; $456E
    ld a, [hl+]                                   ; $4571
    call FrameCorner_DrawBottomRight              ; $4572
    ld a, $0f                                     ; $4575
    ld b, BANK(Cam_DispatchEffect_Far)            ; $4577
    ld hl, Cam_DispatchEffect_Far                 ; $4579
    call Far_CallKeepA                            ; $457C
    jp Far_Return                                 ; $457F



; ================================================================================================================
; CameraFrame_Type09
; Frame type 9 of CameraFrame_RunType: steps one or two animation channels over a keyframe table of bank 7 and
; draws corners; some call 04:4A26 with an effect number.
; -- cross-references, generated from the code --
; Calls: FrameAnim_StepA, FrameCorner_DrawBottomLeft, FrameCorner_DrawBottomRight
; Listed in: CameraFrame_RunType_JumpTbl449C
; ================================================================================================================
; C: frame type 9 of CameraFrame_RunType: steps one or two animation channels over a keyframe table of bank 7 and
; draws corners; some call 04:4A26 with an effect number
CameraFrame_Type09::
    ld de, Mode04_StateTable + $133               ; $4582
    call FrameAnim_StepA                          ; $4585
    ld a, [hl+]                                   ; $4588
    call FrameCorner_DrawBottomLeft               ; $4589
    ld a, [hl+]                                   ; $458C
    call FrameCorner_DrawBottomRight              ; $458D
    jp Far_Return                                 ; $4590



; ================================================================================================================
; CameraFrame_Type10
; Frame type 10 of CameraFrame_RunType: steps one or two animation channels over a keyframe table of bank 7 and
; draws corners; some call 04:4A26 with an effect number.
; -- cross-references, generated from the code --
; Calls: Far_CallKeepA, FrameAnim_StepA, FrameCorner_DrawTopLeft, FrameCorner_DrawTopRight
; Listed in: CameraFrame_RunType_JumpTbl449C
; ================================================================================================================
; C: frame type 10 of CameraFrame_RunType: steps one or two animation channels over a keyframe table of bank 7 and
; draws corners; some call 04:4A26 with an effect number
CameraFrame_Type10::
    ld de, Mode04_StateTable + $DD                ; $4593
    call FrameAnim_StepA                          ; $4596
    ld a, [hl+]                                   ; $4599
    call FrameCorner_DrawTopLeft                  ; $459A
    ld a, [hl+]                                   ; $459D
    call FrameCorner_DrawTopRight                 ; $459E
    ld a, $10                                     ; $45A1
    ld b, BANK(Cam_DispatchEffect_Far)            ; $45A3
    ld hl, Cam_DispatchEffect_Far                 ; $45A5
    call Far_CallKeepA                            ; $45A8
    jp Far_Return                                 ; $45AB



; ================================================================================================================
; CameraFrame_Type11
; Frame type 11 of CameraFrame_RunType: steps one or two animation channels over a keyframe table of bank 7 and
; draws corners; some call 04:4A26 with an effect number.
; -- cross-references, generated from the code --
; Calls: Far_CallKeepA
; Listed in: CameraFrame_RunType_JumpTbl449C
; ================================================================================================================
; C: frame type 11 of CameraFrame_RunType: steps one or two animation channels over a keyframe table of bank 7 and
; draws corners; some call 04:4A26 with an effect number
CameraFrame_Type11::
    ld a, $10                                     ; $45AE
    ld b, BANK(Cam_DispatchEffect_Far)            ; $45B0
    ld hl, Cam_DispatchEffect_Far                 ; $45B2
    call Far_CallKeepA                            ; $45B5
    jp Far_Return                                 ; $45B8



; ================================================================================================================
; CameraFrame_Type12
; Frame type 12 of CameraFrame_RunType: steps one or two animation channels over a keyframe table of bank 7 and
; draws corners; some call 04:4A26 with an effect number.
; -- cross-references, generated from the code --
; Calls: Far_CallKeepA, FrameAnim_StepA, FrameAnim_StepB, FrameCorner_DrawBottomLeft, FrameCorner_DrawTopRight
; Listed in: CameraFrame_RunType_JumpTbl449C
; ================================================================================================================
; C: frame type 12 of CameraFrame_RunType: steps one or two animation channels over a keyframe table of bank 7 and
; draws corners; some call 04:4A26 with an effect number
CameraFrame_Type12::
    ; Effect 0 on the photo.
    ld a, $00                                     ; $45BB
    ld b, BANK(Cam_DispatchEffect_Far)            ; $45BD
    ld hl, Cam_DispatchEffect_Far                 ; $45BF
    call Far_CallKeepA                            ; $45C2

    ; Two corners, each at its own pace.
    ld de, Mode04_StateTable + $189               ; $45C5
    call FrameAnim_StepA                          ; $45C8
    ld a, [hl+]                                   ; $45CB
    call FrameCorner_DrawTopRight                 ; $45CC
    ld de, Mode04_StateTable + $189               ; $45CF
    call FrameAnim_StepB                          ; $45D2
    ld a, [hl+]                                   ; $45D5
    call FrameCorner_DrawBottomLeft               ; $45D6
    jp Far_Return                                 ; $45D9



; ================================================================================================================
; CameraFrame_Type13
; Frame type 13 of CameraFrame_RunType: steps one or two animation channels over a keyframe table of bank 7 and
; draws corners; some call 04:4A26 with an effect number.
; -- cross-references, generated from the code --
; Calls: Far_CallKeepA, FrameAnim_StepA, FrameAnim_StepB, FrameCorner_DrawBottomLeft, FrameCorner_DrawTopRight
; Listed in: CameraFrame_RunType_JumpTbl449C
; ================================================================================================================
; C: frame type 13 of CameraFrame_RunType: steps one or two animation channels over a keyframe table of bank 7 and
; draws corners; some call 04:4A26 with an effect number
CameraFrame_Type13::
    ; The first corner.
    ld de, Mode04_StateTable + $189               ; $45DC
    call FrameAnim_StepA                          ; $45DF
    ld a, [hl+]                                   ; $45E2
    call FrameCorner_DrawTopRight                 ; $45E3

    ; Effect $10 on the photo.
    ld a, $10                                     ; $45E6
    ld b, BANK(Cam_DispatchEffect_Far)            ; $45E8
    ld hl, Cam_DispatchEffect_Far                 ; $45EA
    call Far_CallKeepA                            ; $45ED

    ; The second corner.
    ld de, Mode04_StateTable + $189               ; $45F0
    call FrameAnim_StepB                          ; $45F3
    ld a, [hl+]                                   ; $45F6
    call FrameCorner_DrawBottomLeft               ; $45F7
    jp Far_Return                                 ; $45FA



; ================================================================================================================
; CameraFrame_Type14
; Frame type 14 of CameraFrame_RunType: steps one or two animation channels over a keyframe table of bank 7 and
; draws corners; some call 04:4A26 with an effect number.
; -- cross-references, generated from the code --
; Calls: Far_CallKeepA, FrameAnim_StepB, FrameCorner_DrawBottomLeft
; Listed in: CameraFrame_RunType_JumpTbl449C
; ================================================================================================================
; C: frame type 14 of CameraFrame_RunType: steps one or two animation channels over a keyframe table of bank 7 and
; draws corners; some call 04:4A26 with an effect number
CameraFrame_Type14::
    ld de, Mode04_StateTable + $189               ; $45FD
    call FrameAnim_StepB                          ; $4600
    ld a, [hl+]                                   ; $4603
    call FrameCorner_DrawBottomLeft               ; $4604
    ld a, $18                                     ; $4607
    ld b, BANK(Cam_DispatchEffect_Far)            ; $4609
    ld hl, Cam_DispatchEffect_Far                 ; $460B
    call Far_CallKeepA                            ; $460E
    jp Far_Return                                 ; $4611



; ================================================================================================================
; CameraFrame_Type15
; Frame type 15 of CameraFrame_RunType: steps one or two animation channels over a keyframe table of bank 7 and
; draws corners; some call 04:4A26 with an effect number.
; -- cross-references, generated from the code --
; Calls: Far_CallKeepA
; Listed in: CameraFrame_RunType_JumpTbl449C
; ================================================================================================================
; C: frame type 15 of CameraFrame_RunType: steps one or two animation channels over a keyframe table of bank 7 and
; draws corners; some call 04:4A26 with an effect number
CameraFrame_Type15::
    ld a, $18                                     ; $4614
    ld b, BANK(Cam_DispatchEffect_Far)            ; $4616
    ld hl, Cam_DispatchEffect_Far                 ; $4618
    call Far_CallKeepA                            ; $461B
    jp Far_Return                                 ; $461E



; ================================================================================================================
; CameraFrame_Type16
; Frame type 16 of CameraFrame_RunType: steps one or two animation channels over a keyframe table of bank 7 and
; draws corners; some call 04:4A26 with an effect number.
; -- cross-references, generated from the code --
; Calls: Far_CallKeepA, FrameAnim_StepA, FrameAnim_StepB, FrameCorner_DrawBottomRight, FrameCorner_DrawTopLeft
; Listed in: CameraFrame_RunType_JumpTbl449C
; ================================================================================================================
; C: frame type 16 of CameraFrame_RunType: steps one or two animation channels over a keyframe table of bank 7 and
; draws corners; some call 04:4A26 with an effect number
CameraFrame_Type16::
    ; Two corners, each at its own pace.
    ld de, Mode04_StateTable + $189               ; $4621
    call FrameAnim_StepA                          ; $4624
    ld a, [hl+]                                   ; $4627
    call FrameCorner_DrawTopLeft                  ; $4628
    ld de, Mode04_StateTable + $189               ; $462B
    call FrameAnim_StepB                          ; $462E
    ld a, [hl+]                                   ; $4631
    call FrameCorner_DrawBottomRight              ; $4632

    ; Effect $11 on the photo.
    ld a, $11                                     ; $4635
    ld b, BANK(Cam_DispatchEffect_Far)            ; $4637
    ld hl, Cam_DispatchEffect_Far                 ; $4639
    call Far_CallKeepA                            ; $463C
    jp Far_Return                                 ; $463F



; ================================================================================================================
; CameraFrame_Type17
; Frame type 17 of CameraFrame_RunType: steps one or two animation channels over a keyframe table of bank 7 and
; draws corners; some call 04:4A26 with an effect number.
; -- cross-references, generated from the code --
; Calls: Far_CallKeepA, FrameAnim_StepB, FrameCorner_DrawBottomRight
; Listed in: CameraFrame_RunType_JumpTbl449C
; ================================================================================================================
; C: frame type 17 of CameraFrame_RunType: steps one or two animation channels over a keyframe table of bank 7 and
; draws corners; some call 04:4A26 with an effect number
CameraFrame_Type17::
    ld de, Mode04_StateTable + $189               ; $4642
    call FrameAnim_StepB                          ; $4645
    ld a, [hl+]                                   ; $4648
    call FrameCorner_DrawBottomRight              ; $4649
    ld a, $11                                     ; $464C
    ld b, BANK(Cam_DispatchEffect_Far)            ; $464E
    ld hl, Cam_DispatchEffect_Far                 ; $4650
    call Far_CallKeepA                            ; $4653
    jp Far_Return                                 ; $4656



; ================================================================================================================
; CameraFrame_Type18
; Frame type 18 of CameraFrame_RunType: steps one or two animation channels over a keyframe table of bank 7 and
; draws corners; some call 04:4A26 with an effect number.
; -- cross-references, generated from the code --
; Calls: Far_CallKeepA, FrameAnim_StepB, FrameCorner_DrawBottomRight
; Listed in: CameraFrame_RunType_JumpTbl449C
; ================================================================================================================
; C: frame type 18 of CameraFrame_RunType: steps one or two animation channels over a keyframe table of bank 7 and
; draws corners; some call 04:4A26 with an effect number
CameraFrame_Type18::
    ld a, $10                                     ; $4659
    ld b, BANK(Cam_DispatchEffect_Far)            ; $465B
    ld hl, Cam_DispatchEffect_Far                 ; $465D
    call Far_CallKeepA                            ; $4660
    ld de, Mode04_StateTable + $189               ; $4663
    call FrameAnim_StepB                          ; $4666
    ld a, [hl+]                                   ; $4669
    call FrameCorner_DrawBottomRight              ; $466A
    jp Far_Return                                 ; $466D



; ================================================================================================================
; CameraFrame_Type19
; Frame type 19 of CameraFrame_RunType: steps one or two animation channels over a keyframe table of bank 7 and
; draws corners; some call 04:4A26 with an effect number.
; -- cross-references, generated from the code --
; Calls: FrameAnim_StepB, FrameCorner_DrawBottomRight
; Listed in: CameraFrame_RunType_JumpTbl449C
; ================================================================================================================
; C: frame type 19 of CameraFrame_RunType: steps one or two animation channels over a keyframe table of bank 7 and
; draws corners; some call 04:4A26 with an effect number
CameraFrame_Type19::
    ld de, Mode04_StateTable + $189               ; $4670
    call FrameAnim_StepB                          ; $4673
    ld a, [hl+]                                   ; $4676
    call FrameCorner_DrawBottomRight              ; $4677
    jp Far_Return                                 ; $467A



; ================================================================================================================
; CameraFrame_Type20
; Frame type 20 of CameraFrame_RunType: steps one or two animation channels over a keyframe table of bank 7 and
; draws corners; some call 04:4A26 with an effect number.
; -- cross-references, generated from the code --
; Calls: FrameAnim_StepA, FrameAnim_StepB, FrameAnim_StepC, FrameAnim_StepD, FrameCorner_DrawBottomLeft,
;     FrameCorner_DrawBottomRight, FrameCorner_DrawTopLeft, FrameCorner_DrawTopRight
; Listed in: CameraFrame_RunType_JumpTbl449C
; ================================================================================================================
; C: frame type 20 of CameraFrame_RunType: steps one or two animation channels over a keyframe table of bank 7 and
; draws corners; some call 04:4A26 with an effect number
CameraFrame_Type20::
    ; Four corners, each at its own pace.
    ld de, Mode04_StateTable + $189               ; $467D
    call FrameAnim_StepA                          ; $4680
    ld a, [hl+]                                   ; $4683
    call FrameCorner_DrawTopLeft                  ; $4684
    ld de, Mode04_StateTable + $189               ; $4687
    call FrameAnim_StepB                          ; $468A
    ld a, [hl+]                                   ; $468D
    call FrameCorner_DrawTopRight                 ; $468E
    ld de, Mode04_StateTable + $189               ; $4691
    call FrameAnim_StepC                          ; $4694
    ld a, [hl+]                                   ; $4697
    call FrameCorner_DrawBottomLeft               ; $4698
    ld de, Mode04_StateTable + $189               ; $469B
    call FrameAnim_StepD                          ; $469E
    ld a, [hl+]                                   ; $46A1
    call FrameCorner_DrawBottomRight              ; $46A2
    jp Far_Return                                 ; $46A5



; ================================================================================================================
; CameraFrame_Type21
; Frame type 21 of CameraFrame_RunType: steps one or two animation channels over a keyframe table of bank 7 and
; draws corners; some call 04:4A26 with an effect number.
; -- cross-references, generated from the code --
; Calls: FrameAnim_StepB, FrameAnim_StepC, FrameAnim_StepD, FrameCorner_DrawBottomLeft,
;     FrameCorner_DrawBottomRight, FrameCorner_DrawTopRight
; Listed in: CameraFrame_RunType_JumpTbl449C
; ================================================================================================================
; C: frame type 21 of CameraFrame_RunType: steps one or two animation channels over a keyframe table of bank 7 and
; draws corners; some call 04:4A26 with an effect number
CameraFrame_Type21::
    ; Three corners, each at its own pace.
    ld de, Mode04_StateTable + $189               ; $46A8
    call FrameAnim_StepB                          ; $46AB
    ld a, [hl+]                                   ; $46AE
    call FrameCorner_DrawTopRight                 ; $46AF
    ld de, Mode04_StateTable + $189               ; $46B2
    call FrameAnim_StepC                          ; $46B5
    ld a, [hl+]                                   ; $46B8
    call FrameCorner_DrawBottomLeft               ; $46B9
    ld de, Mode04_StateTable + $189               ; $46BC
    call FrameAnim_StepD                          ; $46BF
    ld a, [hl+]                                   ; $46C2
    call FrameCorner_DrawBottomRight              ; $46C3
    jp Far_Return                                 ; $46C6



; ================================================================================================================
; CameraFrame_Type22
; Frame type 22 of CameraFrame_RunType: steps one or two animation channels over a keyframe table of bank 7 and
; draws corners; some call 04:4A26 with an effect number.
; -- cross-references, generated from the code --
; Calls: FrameAnim_StepC, FrameAnim_StepD, FrameCorner_DrawBottomLeft, FrameCorner_DrawBottomRight
; Listed in: CameraFrame_RunType_JumpTbl449C
; ================================================================================================================
; C: frame type 22 of CameraFrame_RunType: steps one or two animation channels over a keyframe table of bank 7 and
; draws corners; some call 04:4A26 with an effect number
CameraFrame_Type22::
    ld de, Mode04_StateTable + $189               ; $46C9
    call FrameAnim_StepC                          ; $46CC
    ld a, [hl+]                                   ; $46CF
    call FrameCorner_DrawBottomLeft               ; $46D0
    ld de, Mode04_StateTable + $189               ; $46D3
    call FrameAnim_StepD                          ; $46D6
    ld a, [hl+]                                   ; $46D9
    call FrameCorner_DrawBottomRight              ; $46DA
    jp Far_Return                                 ; $46DD



; ================================================================================================================
; CameraFrame_Type23
; Frame type 23 of CameraFrame_RunType: steps one or two animation channels over a keyframe table of bank 7 and
; draws corners; some call 04:4A26 with an effect number.
; -- cross-references, generated from the code --
; Calls: FrameAnim_StepD, FrameCorner_DrawBottomRight
; Listed in: CameraFrame_RunType_JumpTbl449C
; ================================================================================================================
; C: frame type 23 of CameraFrame_RunType: steps one or two animation channels over a keyframe table of bank 7 and
; draws corners; some call 04:4A26 with an effect number
CameraFrame_Type23::
    ld de, Mode04_StateTable + $189               ; $46E0
    call FrameAnim_StepD                          ; $46E3
    ld a, [hl+]                                   ; $46E6
    call FrameCorner_DrawBottomRight              ; $46E7
    jp Far_Return                                 ; $46EA



; ================================================================================================================
; FrameCorner_DrawSet
; The four corner pieces of record A (4 bytes) of 07:470B; first run in the 15 puzzle.
; -- cross-references, generated from the code --
; Calls: FrameCorner_DrawBottomLeft, FrameCorner_DrawBottomRight, FrameCorner_DrawTopLeft,
;     FrameCorner_DrawTopRight
; Address taken by: Mode0F_State02, Puzzle15_LoadPicture
; ================================================================================================================
; C: the four corner pieces of record A (4 bytes) of 07:470B; first run in the 15 puzzle
FrameCorner_DrawSet::
    ; The record, four bytes.
    sla a                                         ; $46ED
    sla a                                         ; $46EF
    ld c, a                                       ; $46F1
    ld b, $00                                     ; $46F2
    ld hl, FrameCorner_DrawSet_Tbl470B            ; $46F4
    add hl, bc                                    ; $46F7

    ; One piece a corner.
    ld a, [hl+]                                   ; $46F8
    call FrameCorner_DrawTopLeft                  ; $46F9
    ld a, [hl+]                                   ; $46FC
    call FrameCorner_DrawTopRight                 ; $46FD
    ld a, [hl+]                                   ; $4700
    call FrameCorner_DrawBottomLeft               ; $4701
    ld a, [hl+]                                   ; $4704
    call FrameCorner_DrawBottomRight              ; $4705
    jp Far_Return                                 ; $4708



; ================================================================================================================
; FrameCorner_DrawSet_Tbl470B
; -- cross-references, generated from the code --
; Data: 20 bytes
; Shown on: mode $0F state $02
; Address taken by: FrameCorner_DrawSet
; ================================================================================================================
; C: named by the code of FrameCorner_DrawSet (07:46F4); read in the runs by FrameCorner_DrawSet; first read on the
; screen Mode0F_FifteenPuzzle_State00 (trace/read_screens_kitty*.npz)
FrameCorner_DrawSet_Tbl470B::
    db $68, $69, $6a, $6b, $4c, $4d, $4e, $4f, $54, $55, $56, $57, $3c, $3d, $3e, $3f
    db $0c, $0d, $0e, $0f


; ================================================================================================================
; Menu07_CursorCallback
; 07:4725 then Far_Return.
; -- cross-references, generated from the code --
; Calls: Menu07_CursorUpdate
; Address taken by: Obj_Menu07Cursor
; ================================================================================================================
; C: 07:4725 then Far_Return
Menu07_CursorCallback::
    call Menu07_CursorUpdate                      ; $471F
    jp Far_Return                                 ; $4722



; ================================================================================================================
; Menu07_CursorUpdate
; Menu cursor object: the D-pad picks the next item from the 8-byte item records, A selects (as 02:4CFD).
; -- cross-references, generated from the code --
; Called by: Menu07_CursorCallback
; Reads: hPlayMenu_CursorUpdate_FFD1, hPlayMenu_CursorUpdate_FFD3, wFadeRunning, wKeysNew, wKeysNewRepeat,
;     wMenu07_CursorUpdate_D8F4
; Writes: hKittHost_YesNoCursor_FFD2, hStamp_ObjSlideIn_FFD4
; ================================================================================================================
; C: menu cursor object: the D-pad picks the next item from the 8-byte item records, A selects (as 02:4CFD)
Menu07_CursorUpdate::
    ld a, [wFadeRunning]                          ; $4725
    and a                                         ; $4728
    jr nz, jr_007_4751                            ; $4729

    ; The D-pad through the 8-byte item records, with a sound.
    ld a, [wKeysNewRepeat]                        ; $472B
    ld de, $0002                                  ; $472E
    bit 5, a                                      ; $4731
    jp nz, Jump_007_4771                          ; $4733

    inc e                                         ; $4736
    bit 4, a                                      ; $4737
    jp nz, Jump_007_4797                          ; $4739

    inc e                                         ; $473C
    bit 6, a                                      ; $473D
    jp nz, Jump_007_47bf                          ; $473F

    inc e                                         ; $4742
    bit 7, a                                      ; $4743
    jp nz, Jump_007_47bf                          ; $4745

    inc e                                         ; $4748
    ld a, [wKeysNew]                              ; $4749

    ; A: the item's mode and state, the choice flag, a sound.
    bit PADB_A, a                                 ; $474C
    jp nz, Jump_007_47fe                          ; $474E

jr_007_4751:
    ldh a, [hPlayMenu_CursorUpdate_FFD1]          ; $4751
    ld c, a                                       ; $4753
    ldh a, [hPlayMenu_CursorUpdate_FFD3]          ; $4754
    ld b, a                                       ; $4756
    ld a, [wMenu07_CursorUpdate_D8F4]             ; $4757
    ld l, a                                       ; $475A
    ld h, $00                                     ; $475B
    sla l                                         ; $475D
    rl h                                          ; $475F
    sla l                                         ; $4761
    rl h                                          ; $4763
    sla l                                         ; $4765
    rl h                                          ; $4767
    add hl, bc                                    ; $4769
    ld a, [hl+]                                   ; $476A
    ldh [hKittHost_YesNoCursor_FFD2], a           ; $476B
    ld a, [hl+]                                   ; $476D
    ldh [hStamp_ObjSlideIn_FFD4], a               ; $476E
    ret                                           ; $4770



; ================================================================================================================
; Jump_007_4771
; -- cross-references, generated from the code --
; Jumped to from: Menu07_CursorUpdate
; Reads: wMenu07_CursorUpdate_D8F4, wMenu07_CursorUpdate_D907
; Writes: wMenu07_CursorUpdate_D907, wMenu07_CursorUpdate_D908, wSndSfx1
; ================================================================================================================
Jump_007_4771:
    ; Which line of the menu?
    ld a, [wMenu07_CursorUpdate_D8F4]             ; $4771
    and a                                         ; $4774
    ret z                                         ; $4775

    cp $02                                        ; $4776
    jr z, jr_007_478b                             ; $4778

    ; A sound; one step less, down to 0.
    push af                                       ; $477A
    ld a, SFX1_MENU07_34                          ; $477B
    ld [wSndSfx1], a                              ; $477D
    pop af                                        ; $4780
    ld a, [wMenu07_CursorUpdate_D907]             ; $4781
    and a                                         ; $4784
    ret z                                         ; $4785

    dec a                                         ; $4786
    ld [wMenu07_CursorUpdate_D907], a             ; $4787
    ret                                           ; $478A


    ; The order: a sound, the first choice.
jr_007_478b:
    xor a                                         ; $478B
    ld [wMenu07_CursorUpdate_D908], a             ; $478C
    push af                                       ; $478F
    ld a, SFX1_MENU07_34                          ; $4790
    ld [wSndSfx1], a                              ; $4792
    pop af                                        ; $4795
    ret                                           ; $4796



; ================================================================================================================
; Jump_007_4797
; -- cross-references, generated from the code --
; Jumped to from: Menu07_CursorUpdate
; Reads: wMenu07_CursorUpdate_D8F4, wMenu07_CursorUpdate_D907
; Writes: wMenu07_CursorUpdate_D907, wMenu07_CursorUpdate_D908, wSndSfx1
; ================================================================================================================
Jump_007_4797:
    ; Which line of the menu?
    ld a, [wMenu07_CursorUpdate_D8F4]             ; $4797
    and a                                         ; $479A
    ret z                                         ; $479B

    cp $02                                        ; $479C
    jr z, jr_007_47b2                             ; $479E

    ; A sound; one step more, up to 4.
    push af                                       ; $47A0
    ld a, SFX1_MENU07_34                          ; $47A1
    ld [wSndSfx1], a                              ; $47A3
    pop af                                        ; $47A6
    ld a, [wMenu07_CursorUpdate_D907]             ; $47A7
    cp $04                                        ; $47AA
    ret z                                         ; $47AC

    inc a                                         ; $47AD
    ld [wMenu07_CursorUpdate_D907], a             ; $47AE
    ret                                           ; $47B1


    ; The order: a sound, the second choice.
jr_007_47b2:
    ld a, $01                                     ; $47B2
    ld [wMenu07_CursorUpdate_D908], a             ; $47B4
    push af                                       ; $47B7
    ld a, SFX1_MENU07_34                          ; $47B8
    ld [wSndSfx1], a                              ; $47BA
    pop af                                        ; $47BD
    ret                                           ; $47BE



; ================================================================================================================
; Jump_007_47bf
; -- cross-references, generated from the code --
; Jumped to from: Menu07_CursorUpdate
; Calls: Obj_Sound
; Reads: hPlayMenu_CursorUpdate_FFD1, hPlayMenu_CursorUpdate_FFD3, wMenu07_CursorUpdate_D8F4
; Writes: hKittHost_YesNoCursor_FFD2, hStamp_ObjSlideIn_FFD4, wMenu07_CursorUpdate_D8F4
; Takes the address of: wObjCmd_SetDC61
; ================================================================================================================
Jump_007_47bf:
    ; The entry of the item, eight bytes, in the table of the direction pressed.
    ldh a, [hPlayMenu_CursorUpdate_FFD1]          ; $47BF
    ld c, a                                       ; $47C1
    ldh a, [hPlayMenu_CursorUpdate_FFD3]          ; $47C2
    ld b, a                                       ; $47C4
    ld a, [wMenu07_CursorUpdate_D8F4]             ; $47C5
    ld l, a                                       ; $47C8
    ld h, $00                                     ; $47C9
    sla l                                         ; $47CB
    rl h                                          ; $47CD
    sla l                                         ; $47CF
    rl h                                          ; $47D1
    sla l                                         ; $47D3
    rl h                                          ; $47D5
    add hl, bc                                    ; $47D7
    add hl, de                                    ; $47D8
    ld a, [hl]                                    ; $47D9

    ; $FF: nothing on that side.
    cp $ff                                        ; $47DA
    jr z, jr_007_47fd                             ; $47DC

    ; The cursor and its position, then a sound.
    ld [wMenu07_CursorUpdate_D8F4], a             ; $47DE
    ld l, a                                       ; $47E1
    ld h, $00                                     ; $47E2
    sla l                                         ; $47E4
    rl h                                          ; $47E6
    sla l                                         ; $47E8
    rl h                                          ; $47EA
    sla l                                         ; $47EC
    rl h                                          ; $47EE
    add hl, bc                                    ; $47F0
    ld a, [hl+]                                   ; $47F1
    ldh [hKittHost_YesNoCursor_FFD2], a           ; $47F2
    ld a, [hl+]                                   ; $47F4
    ldh [hStamp_ObjSlideIn_FFD4], a               ; $47F5
    ld hl, wObjCmd_SetDC61                        ; $47F7
    call Obj_Sound                                ; $47FA

jr_007_47fd:
    ret                                           ; $47FD



; ================================================================================================================
; Jump_007_47fe
; -- cross-references, generated from the code --
; Jumped to from: Menu07_CursorUpdate
; Calls: Obj_ClearCallback, Obj_Sound
; Reads: wMenu07_CursorUpdate_D8F4
; Writes: wObjResult
; Takes the address of: wObjCmd_SetDC63
; ================================================================================================================
Jump_007_47fe:
    ld a, [wMenu07_CursorUpdate_D8F4]             ; $47FE
    and a                                         ; $4801
    ret nz                                        ; $4802

    ld a, $01                                     ; $4803
    ld [wObjResult], a                            ; $4805
    call Obj_ClearCallback                        ; $4808
    ld hl, wObjCmd_SetDC63                        ; $480B
    call Obj_Sound                                ; $480E
    ret                                           ; $4811



; ================================================================================================================
; Menu07_CursorUpdate_Tbl4812
; -- cross-references, generated from the code --
; Data: 23 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: read in the runs by Menu07_CursorUpdate; first read on the screen Mode12_SlideShow_State01
; (trace/read_screens_kitty*.npz)
Menu07_CursorUpdate_Tbl4812::
    db $1f, $10, $ff, $ff, $ff, $01, $00, $00, $1f, $27, $ff, $ff, $00, $02, $00, $00
    db $1f, $67, $ff, $ff, $01, $ff

    db $00


; ================================================================================================================
; Leftover_07_4829
; -- cross-references, generated from the code --
; Data: 107 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: 107 bytes (07:4829-4893) that no run reads or executes and that no code names
Leftover_07_4829::
    db $00, $21, $09, $d9, $3e, $ff, $0e, $1e, $22, $0d, $20, $fc, $c3, $73, $01, $fa
    db $08, $d9, $a7, $20, $12, $21, $09, $d9, $fa, $32, $d9, $3c, $4f, $3e, $01, $22
    db $3c, $b9, $20, $fb, $c3, $73, $01, $21, $27, $d9, $35, $21, $09, $d9, $fa, $32
    db $d9, $47, $c5, $fa, $32, $d9, $cd, $12, $05, $3c, $4f, $c5, $e5, $cd, $79, $48
    db $e1, $c1, $38, $ef, $79, $22, $c1, $05, $20, $e8, $ea, $29, $d9, $c3, $73, $01
    db $21, $29, $d9, $be, $28, $10, $21, $09, $d9, $06, $1e, $be, $28, $06, $23, $05
    db $20, $f9, $a7, $c9, $37, $c9, $3e, $ff, $77, $37, $c9


; ================================================================================================================
; SlideShow_SetInterval
; $D927 = byte [$D907] of 07:48A5; slide show settings (mode $12 state $02).
; -- cross-references, generated from the code --
; Reads: wMenu07_CursorUpdate_D907
; Writes: wSlideShow_SetInterval_D927
; Address taken by: Mode12_State03
; ================================================================================================================
; C: $D927 = byte [$D907] of 07:48A5; slide show settings (mode $12 state $02); runs on its screen (12:02) in the core
; replays (trace/entry_modes_kitty.csv); code read
SlideShow_SetInterval::
    ld a, [wMenu07_CursorUpdate_D907]             ; $4894
    ld c, a                                       ; $4897
    ld b, $00                                     ; $4898
    ld hl, SlideShow_SetInterval_Tbl48A5          ; $489A
    add hl, bc                                    ; $489D
    ld a, [hl]                                    ; $489E
    ld [wSlideShow_SetInterval_D927], a           ; $489F
    jp Far_Return                                 ; $48A2



; ================================================================================================================
; SlideShow_SetInterval_Tbl48A5
; -- cross-references, generated from the code --
; Data: 5 bytes
; Shown on: mode $12 state $03
; Address taken by: SlideShow_SetInterval
; ================================================================================================================
; C: named by the code of SlideShow_SetInterval (07:489A); read in the runs by SlideShow_SetInterval; first read on
; the screen Mode12_SlideShow_State02 (trace/read_screens_kitty*.npz)
SlideShow_SetInterval_Tbl48A5::
    db $5b, $41, $29, $15, $03


; ================================================================================================================
; Mode12_State00
; The slide show (mode $12, from the play menu), its settings: objects and scripts cleared, the frame callback,
; the tile toggle; the choice flag cleared and the cursor restored (`wMode12_State01_D8FB`); two far copies, the
; music, the LCD; three objects and one far call; a fade in to state 1.
; -- cross-references, generated from the code --
; Calls: Copy_FarInline, Fade_GoTo, Far_Call, Lcd_Off, Lcd_SetupInline, Oam_ClearShadow, Object_Create,
;     Serial_SetFarCallback (+ 1 more)
; Reads: wMode12_State01_D8FB
; Writes: wMenu07_CursorUpdate_D8F4, wObjResult, wSndMusicReq
; Listed in: Mode12_StateTable
; ================================================================================================================
; C: handler of state $00 of mode $12 (word 0 of Mode12_StateTable)
Mode12_State00::
    ; Screen off, objects and scripts cleared.
    di                                            ; $48AA
    call Lcd_Off                                  ; $48AB
    call Oam_ClearShadow                          ; $48AE
    ld b, BANK(Objects_ClearAll)                  ; $48B1
    ld hl, Objects_ClearAll                       ; $48B3
    call Far_Call                                 ; $48B6
    ld b, BANK(ScriptSlots_Clear)                 ; $48B9
    ld hl, ScriptSlots_Clear                      ; $48BB
    call Far_Call                                 ; $48BE

    ; The callbacks, the cursor where it was.
    call Serial_SetFarCallback                    ; $48C1

    dwb Frame_UpdateAll

    call Stat_SetTileToggleEAt4F                  ; $48C7
    xor a                                         ; $48CA
    ld [wObjResult], a                            ; $48CB
    ld a, [wMode12_State01_D8FB]                  ; $48CE
    ld [wMenu07_CursorUpdate_D8F4], a             ; $48D1

    ; Tiles and map.
    call Copy_FarInline                           ; $48D4

    dwb Gfx_1D_4000_Mode12_SlideShow_State00
    db $00, $80, $00, $16

    call Copy_FarInline                           ; $48DE

    dwb Map_25_7900_Mode12_SlideShow_State00
    db $00, $98, $40, $02

    ; The music and the LCD.
    push af                                       ; $48E8
    ld a, MUSIC_SLIDE_SHOW                        ; $48E9
    ld [wSndMusicReq], a                          ; $48EB
    pop af                                        ; $48EE
    call Lcd_SetupInline                          ; $48EF

    db $83, $e4, $e4, $d0, $00, $00, $00, $00, $ff, $40, $03

    ; Three objects and one script.
    ld de, Gfx_00_1CBA_Mode12_SlideShow_State01 + $14 ; $48FD
    call Object_Create                            ; $4900
    ld de, Gfx_00_1D5C_Mode12_SlideShow_State00   ; $4903
    call Object_Create                            ; $4906
    ld de, Gfx_00_1DAB_Mode12_SlideShow_State00   ; $4909
    call Object_Create                            ; $490C
    ld de, Script_01_5443_Menu_ScriptOnItemChange + $5C ; $490F
    ld b, BANK(ScriptSlots_Add)                   ; $4912
    ld hl, ScriptSlots_Add                        ; $4914
    call Far_Call                                 ; $4917

    ; The fade in.
    ei                                            ; $491A
    ld b, MODE_SLIDE_SHOW                         ; $491B
    ld c, STATE_12_SLIDE_SHOW_SETTINGS            ; $491D
    call Fade_GoTo                                ; $491F
    ret                                           ; $4922



; ================================================================================================================
; Mode12_State01
; The settings menu (its objects move the cursor and set the order and speed): a choice (bit 0 of the choice flag)
; remembers the cursor and starts the show (state 2); B, a sound, the cursor remembered, the play menu (mode $04
; state 0).
; -- cross-references, generated from the code --
; Calls: Fade_GoToB
; Reads: wKeysNew, wMenu07_CursorUpdate_D8F4, wObjResult
; Writes: wMode12_State01_D8FB, wSndSfx1
; Listed in: Mode12_StateTable
; ================================================================================================================
; C: handler of state $01 of mode $12 (word 1 of Mode12_StateTable)
Mode12_State01::
    ; A choice: the cursor kept, the show starts.
    ld a, [wObjResult]                            ; $4923
    bit 0, a                                      ; $4926
    jr z, jr_007_4938                             ; $4928

    ld a, [wMenu07_CursorUpdate_D8F4]             ; $492A
    ld [wMode12_State01_D8FB], a                  ; $492D
    ld b, MODE_SLIDE_SHOW                         ; $4930
    ld c, $02                                     ; $4932
    call Fade_GoToB                               ; $4934
    ret                                           ; $4937


    ; B: a sound, the cursor kept, the play menu.
jr_007_4938:
    ld a, [wKeysNew]                              ; $4938
    bit PADB_B, a                                 ; $493B
    jr z, jr_007_4954                             ; $493D

    push af                                       ; $493F
    ld a, SFX1_01                                 ; $4940
    ld [wSndSfx1], a                              ; $4942
    pop af                                        ; $4945
    ld a, [wMenu07_CursorUpdate_D8F4]             ; $4946
    ld [wMode12_State01_D8FB], a                  ; $4949
    ld b, MODE_PLAY_MENU                          ; $494C
    ld c, $00                                     ; $494E
    call Fade_GoToB                               ; $4950
    ret                                           ; $4953


jr_007_4954:
    ret                                           ; $4954



; ================================================================================================================
; Mode12_State02
; The show starts: objects and scripts cleared, the frame callback, the tile toggle; the photo index at the last
; photo (`wMode12_State03_D928` = count - 1) so that the first step shows photo 1; one far copy, the show's music,
; the LCD; photo 1's frame (`FrameRec_LoadDefault`) or the empty frame; the first photo (`Mode12_State03`); a fade
; in to state 4.
; -- cross-references, generated from the code --
; Calls: Copy_FarInline, Fade_GoTo, Far_Call, Far_CallKeepA, FrameRec_LoadDefault, Lcd_Off, Lcd_SetupInline,
;     Mode12_State03 (+ 3 more)
; Reads: wAlbum_SlotOp6D18_D932, wSlotTagBorder
; Writes: wMode12_State03_D928, wObjResult, wSndMusicReq
; Listed in: Mode12_StateTable
; ================================================================================================================
; C: handler of state $02 of mode $12 (word 2 of Mode12_StateTable)
Mode12_State02::
    di                                            ; $4955

    ; Objects and scripts cleared with the LCD off; the tile toggle.
    call Lcd_Off                                  ; $4956
    call Oam_ClearShadow                          ; $4959
    ld b, BANK(Objects_ClearAll)                  ; $495C
    ld hl, Objects_ClearAll                       ; $495E
    call Far_Call                                 ; $4961
    ld b, BANK(ScriptSlots_Clear)                 ; $4964
    ld hl, ScriptSlots_Clear                      ; $4966
    call Far_Call                                 ; $4969
    call Serial_SetFarCallback                    ; $496C

    dwb Far_ReturnJump

    call Stat_SetTileToggleAt4F                   ; $4972

    ; The photo count kept; one far copy, the music, the LCD.
    ld a, [wAlbum_SlotOp6D18_D932]                ; $4975
    dec a                                         ; $4978
    ld [wMode12_State03_D928], a                  ; $4979
    xor a                                         ; $497C
    ld [wObjResult], a                            ; $497D
    call Copy_FarInline                           ; $4980

    dwb Gfx_31_75F0_Mode02_TakePhotos_State00
    db $00, $98, $00, $04

    push af                                       ; $498A
    ld a, MUSIC_SLIDE_SHOW_12_02                  ; $498B
    ld [wSndMusicReq], a                          ; $498D
    pop af                                        ; $4990
    call Lcd_SetupInline                          ; $4991

    db $83, $e4, $e4, $d0, $10, $10, $00, $00, $ff, $40, $03

    ei                                            ; $499F
    ld a, $01                                     ; $49A0

    ; Photo 1 and its frame (or frame 0 when there is none).
    ld b, BANK(Photo_FindSlotA)                   ; $49A2
    ld hl, Photo_FindSlotA                        ; $49A4
    call Far_CallKeepA                            ; $49A7
    jr c, jr_007_49bc                             ; $49AA

    ld b, BANK(Photo_LoadToBuffer)                ; $49AC
    ld hl, Photo_LoadToBuffer                     ; $49AE
    call Far_CallKeepA                            ; $49B1
    ld a, [wSlotTagBorder]                        ; $49B4
    call FrameRec_LoadDefault                     ; $49B7
    jr jr_007_49c0                                ; $49BA

jr_007_49bc:
    xor a                                         ; $49BC
    call FrameRec_LoadDefault                     ; $49BD

    ; The first step of the show; fade in to the playing state, the show's frame callback.
jr_007_49c0:
    call Mode12_State03                           ; $49C0
    ld b, MODE_SLIDE_SHOW                         ; $49C3
    ld c, STATE_12_SLIDE_SHOW_PLAYING             ; $49C5
    call Fade_GoTo                                ; $49C7
    call Serial_SetFarCallback                    ; $49CA

    dwb SlideShow_FrameCallback

    ret                                           ; $49D0



; ================================================================================================================
; SlideShow_FrameCallback
; 00:1AC5 then B (sound $1A) leaves; frame callback set during the fade into the slide show.
; -- cross-references, generated from the code --
; Calls: Far_Call, Serial_SetFarCallback
; Reads: wFadeRunning, wKeysNew
; Writes: wObjResult, wSndSfx1
; Listed in: Mode12_State02
; ================================================================================================================
; C: 00:1AC5 then B (sound $1A) leaves; frame callback set during the fade into the slide show; runs on its screen
; (12:04) in the core replays (trace/entry_modes_kitty.csv); code read
SlideShow_FrameCallback::
    ; The objects and the scripts.
    ld b, $00                                     ; $49D1
    ld hl, Frame_UpdateAll                        ; $49D3
    call Far_Call                                 ; $49D6

    ; B, except during a fade?
    ld a, [wFadeRunning]                          ; $49D9
    and a                                         ; $49DC
    jr nz, jr_007_49fb                            ; $49DD

    ld a, [wKeysNew]                              ; $49DF
    bit PADB_B, a                                 ; $49E2
    jr z, jr_007_49fb                             ; $49E4

    ; A sound; the plain callback comes back.
    push af                                       ; $49E6
    ld a, SFX1_1A                                 ; $49E7
    ld [wSndSfx1], a                              ; $49E9
    pop af                                        ; $49EC
    call Serial_SetFarCallback                    ; $49ED

    dwb Frame_UpdateAll

    ; Bit 1 of the choice flag: the show stops.
    ld a, $02                                     ; $49F3
    ld [wObjResult], a                            ; $49F5
    jp Far_Return                                 ; $49F8


jr_007_49fb:
    jp Far_Return                                 ; $49FB



; ================================================================================================================
; Mode12_State03
; The next photo: the interval reloaded (`SlideShow_SetInterval`); in order (`wMenu07_CursorUpdate_D908` 0) the
; next index, wrapping at the photo count; at random a new index (`Rng_Scaled`) different from the last one
; (`wMode12_State03_D929`; with one photo, photo 1); the photo loaded (`Photo_LoadToBufferAndVram`) or the no-
; photo picture. Bit 1 of the choice flag (B) ends the show (state 0); otherwise state 4.
; -- cross-references, generated from the code --
; Called by: Mode12_State02
; Jumped to from: Mode12_State04
; Calls: Fade_GoToB, Far_Call, Far_CallKeepA, FrameRec_LoadDefault, Photo_LoadEmptyPicture, Rng_Scaled
; Reads: wAlbum_SlotOp6D18_D932, wMenu07_CursorUpdate_D908, wMode12_State03_D928, wObjResult
; Writes: hState, wMode12_State03_D928
; Takes the address of: wAlbum_SlotOp6D18_D932, wMode12_State03_D929
; Listed in: Mode12_StateTable
; ================================================================================================================
; C: handler of state $03 of mode $12 (word 3 of Mode12_StateTable)
Mode12_State03::
    ld b, BANK(SlideShow_SetInterval)             ; $49FE
    ld hl, SlideShow_SetInterval                  ; $4A00
    call Far_Call                                 ; $4A03
    ld a, [wMenu07_CursorUpdate_D908]             ; $4A06
    and a                                         ; $4A09
    jr nz, jr_007_4a1c                            ; $4A0A

    ld hl, wAlbum_SlotOp6D18_D932                 ; $4A0C
    ld a, [wMode12_State03_D928]                  ; $4A0F
    inc a                                         ; $4A12
    cp [hl]                                       ; $4A13
    jr nz, jr_007_4a17                            ; $4A14

    xor a                                         ; $4A16

jr_007_4a17:
    ld [wMode12_State03_D928], a                  ; $4A17
    jr jr_007_4a2d                                ; $4A1A

jr_007_4a1c:
    ld a, [wAlbum_SlotOp6D18_D932]                ; $4A1C
    cp $01                                        ; $4A1F
    jr z, jr_007_4a2e                             ; $4A21

    ; At random: never the same photo twice in a row.
    call Rng_Scaled                               ; $4A23
    ld hl, wMode12_State03_D929                   ; $4A26
    cp [hl]                                       ; $4A29
    jr z, jr_007_4a1c                             ; $4A2A

    ld [hl], a                                    ; $4A2C

jr_007_4a2d:
    inc a                                         ; $4A2D

jr_007_4a2e:
    ld b, BANK(Photo_FindSlotA)                   ; $4A2E
    ld hl, Photo_FindSlotA                        ; $4A30
    call Far_CallKeepA                            ; $4A33
    jr c, jr_007_4a42                             ; $4A36

    ld b, BANK(Photo_LoadToBufferAndVram)         ; $4A38
    ld hl, Photo_LoadToBufferAndVram              ; $4A3A
    call Far_CallKeepA                            ; $4A3D
    jr jr_007_4a4c                                ; $4A40

jr_007_4a42:
    ld a, $01                                     ; $4A42
    call Photo_LoadEmptyPicture                   ; $4A44
    ld a, $00                                     ; $4A47
    call FrameRec_LoadDefault                     ; $4A49

jr_007_4a4c:
    ld a, [wObjResult]                            ; $4A4C
    bit 1, a                                      ; $4A4F
    jr z, jr_007_4a5b                             ; $4A51

    ld b, MODE_SLIDE_SHOW                         ; $4A53
    ld c, $00                                     ; $4A55
    call Fade_GoToB                               ; $4A57
    ret                                           ; $4A5A


jr_007_4a5b:
    ld a, $04                                     ; $4A5B
    ldh [hState], a                               ; $4A5D
    ret                                           ; $4A5F



; ================================================================================================================
; Mode12_State04
; Showing a photo: bit 1 of the choice flag ends the show (state 0, the settings); when the interval
; `wSlideShow_SetInterval_D927` runs out, the next photo (`Mode12_State03`).
; -- cross-references, generated from the code --
; Calls: Fade_GoToB
; Reads: wObjResult
; Takes the address of: wSlideShow_SetInterval_D927
; Listed in: Mode12_StateTable
; ================================================================================================================
; C: handler of state $04 of mode $12 (word 4 of Mode12_StateTable)
Mode12_State04::
    ld a, [wObjResult]                            ; $4A60
    bit 1, a                                      ; $4A63
    jr z, jr_007_4a6f                             ; $4A65

    ld b, MODE_SLIDE_SHOW                         ; $4A67
    ld c, $00                                     ; $4A69
    call Fade_GoToB                               ; $4A6B
    ret                                           ; $4A6E


jr_007_4a6f:
    ld hl, wSlideShow_SetInterval_D927            ; $4A6F
    dec [hl]                                      ; $4A72
    jr nz, jr_007_4a7d                            ; $4A73

    jp Mode12_State03                             ; $4A75


    db $3e, $03, $e0, $8e, $c9

jr_007_4a7d:
    ret                                           ; $4A7D



; ================================================================================================================
; Mode12_SlideShow
; ModeTable entry $12: BGB screens 12:01 (settings) and 12:04 (playing).
; -- cross-references, generated from the code --
; Calls: JumpTable_ByA
; Reads: hState
; Listed in: ModeTable
; ================================================================================================================
; C: ModeTable entry $12: BGB screens 12:01 (settings) and 12:04 (playing)
Mode12_SlideShow::
    ldh a, [hState]                               ; $4A7E
    ld hl, Mode12_StateTable                      ; $4A80
    call JumpTable_ByA                            ; $4A83
    jp Far_Return                                 ; $4A86



; ================================================================================================================
; Mode12_StateTable
; -- cross-references, generated from the code --
; Data: 10 bytes
; Address taken by: Mode12_SlideShow
; ================================================================================================================
; C: state table of mode $12, read by $0189 with hFF8E
Mode12_StateTable::
    dw Mode12_State00
    dw Mode12_State01
    dw Mode12_State02
    dw Mode12_State03
    dw Mode12_State04


; ================================================================================================================
; Mode13_State00
; Mode $13: an empty state. Nothing in the ROM enters this mode (roms/hello_kitty/README.md, The modes seen only
; by forcing).
; -- cross-references, generated from the code --
; Listed in: Mode13_StateTable
; ================================================================================================================
; C: handler of state $00 of mode $13 (word 0 of Mode13_StateTable)
Mode13_State00::
    ret                                           ; $4A93



; ================================================================================================================
; Mode13_BackToMainMenu13
; ModeTable entry $13: forced: returns to mode 01 at once (no screen of its own). (I)
; -- cross-references, generated from the code --
; Calls: JumpTable_ByA
; Reads: hState
; Listed in: ModeTable
; ================================================================================================================
; I: ModeTable entry $13: forced: returns to mode 01 at once (no screen of its own)
Mode13_BackToMainMenu13::
    ldh a, [hState]                               ; $4A94
    ld hl, Mode13_StateTable                      ; $4A96
    call JumpTable_ByA                            ; $4A99
    jp Far_Return                                 ; $4A9C



; ================================================================================================================
; Mode13_StateTable
; -- cross-references, generated from the code --
; Data: 4 bytes
; Address taken by: Mode13_BackToMainMenu13
; ================================================================================================================
; C: state table of mode $13, read by $0189 with hFF8E
Mode13_StateTable::
    dw Mode13_State00
    dw Mode13_State00


; ================================================================================================================
; StrawberryCh_PieceRecords
; The 3-byte records {address, bank} of the Strawberry Channel picture pieces (quarters of $380 bytes, 7 rows of 8
; tiles), indexed by `FrameCorner_Draw` from the channel's start (`StrawberryCh_ChannelPieceTbl`); the pieces sit
; in banks $35-$3F and a few others.
; -- cross-references, generated from the code --
; Data: 936 bytes
; Shown on: mode $11 state $00, mode $11 state $04
; Listed in: StrawberryCh_ChannelPieceTbl
; ================================================================================================================
; C: 3-byte records {address, bank} of the Strawberry Channel picture pieces ($380-byte quarters), read by
; FrameCorner_Draw; split from Mode13_StateTable
StrawberryCh_PieceRecords::
    dwb Gfx_39_6A00_StrawberryCh_Pieces
    db $80, $6d, $39
    db $00, $71, $39
    db $80, $74, $39
    dwb Gfx_38_4000_Mode11_StrawberryChannel_State04
    db $80, $43, $38
    db $00, $47, $38
    db $80, $4a, $38
    db $00, $4e, $36
    db $80, $51, $36
    db $00, $55, $36
    db $80, $58, $36
    db $00, $5c, $36
    db $80, $5f, $36
    db $00, $63, $36
    db $80, $66, $36
    dwb Gfx_35_6A00_Mode11_StrawberryChannel_State07
    db $80, $6d, $35
    db $00, $71, $35
    db $80, $74, $35
    dwb Gfx_36_4000_Mode11_StrawberryChannel_State07
    db $80, $43, $36
    db $00, $47, $36
    db $80, $4a, $36
    db $00, $6a, $36
    db $80, $6d, $36
    db $00, $71, $36
    db $80, $74, $36
    db $00, $5c, $37
    db $80, $5f, $37
    db $00, $63, $37
    db $80, $66, $37
    db $00, $6a, $37
    db $80, $6d, $37
    db $00, $71, $37
    db $80, $74, $37
    dwb Gfx_37_4000_Mode11_StrawberryChannel_State07
    db $80, $43, $37
    db $00, $47, $37
    db $80, $4a, $37
    db $00, $4e, $37
    db $80, $51, $37
    db $00, $55, $37
    db $80, $58, $37
    db $00, $4e, $1f
    db $80, $51, $1f
    db $00, $55, $1f
    db $80, $58, $1f
    dwb Gfx_1F_4000_Mode11_StrawberryChannel_State07
    db $80, $43, $1f
    db $00, $47, $1f
    db $80, $4a, $1f
    db $00, $5c, $1f
    db $80, $5f, $1f
    db $00, $63, $1f
    db $80, $66, $1f
    dwb Gfx_20_4000_IdCard_NameGlyphAddr
    db $80, $43, $20
    db $00, $47, $20
    db $80, $4a, $20
    db $00, $6a, $1f
    db $80, $6d, $1f
    db $00, $71, $1f
    db $80, $74, $1f
    db $00, $6a, $1e
    db $80, $6d, $1e
    db $00, $71, $1e
    db $80, $74, $1e
    db $00, $5c, $1e
    db $80, $5f, $1e
    db $00, $63, $1e
    db $80, $66, $1e
    db $00, $4e, $1e
    db $80, $51, $1e
    db $00, $55, $1e
    db $80, $58, $1e
    dwb Gfx_1E_4000_Mode11_StrawberryChannel_State07
    db $80, $43, $1e
    db $00, $47, $1e
    db $80, $4a, $1e
    dwb Gfx_29_4000_Mode11_StrawberryChannel_State07
    db $80, $43, $29
    db $00, $47, $29
    db $80, $4a, $29
    dwb Gfx_2A_4000_Mode11_StrawberryChannel_State07
    db $80, $43, $2a
    db $00, $47, $2a
    db $80, $4a, $2a
    dwb Gfx_28_4000_Mode11_StrawberryChannel_State07
    db $80, $43, $28
    db $00, $47, $28
    db $80, $4a, $28
    dwb Gfx_26_4000_Mode11_StrawberryChannel_State07
    db $80, $43, $26
    db $00, $47, $26
    db $80, $4a, $26
    dwb Gfx_27_4000_Mode11_StrawberryChannel_State07
    db $80, $43, $27
    db $00, $47, $27
    db $80, $4a, $27
    dwb Gfx_2B_4000_Mode11_StrawberryChannel_State07
    db $80, $43, $2b
    db $00, $47, $2b
    db $80, $4a, $2b
    db $00, $4e, $2e
    db $80, $51, $2e
    db $00, $55, $2e
    db $80, $58, $2e
    db $00, $5c, $2e
    db $80, $5f, $2e
    db $00, $63, $2e
    db $80, $66, $2e
    dwb Gfx_2E_4000_Mode11_StrawberryChannel_State07
    db $80, $43, $2e
    db $00, $47, $2e
    db $80, $4a, $2e
    dwb Gfx_2C_4000_Mode02_TakePhotos_State01
    db $80, $43, $2c
    db $00, $47, $2c
    db $80, $4a, $2c
    dwb Gfx_2D_4000_Mode11_StrawberryChannel_State07
    db $80, $43, $2d
    db $00, $47, $2d
    db $80, $4a, $2d
    dwb Gfx_21_4000_Mode11_StrawberryChannel_State07
    db $80, $43, $21
    db $00, $47, $21
    db $80, $4a, $21
    db $00, $4e, $21
    db $80, $51, $21
    db $00, $55, $21
    db $80, $58, $21
    db $00, $6a, $20
    db $80, $6d, $20
    db $00, $71, $20
    db $80, $74, $20
    db $00, $4e, $20
    db $80, $51, $20
    db $00, $55, $20
    db $80, $58, $20
    db $00, $5c, $20
    db $80, $5f, $20
    db $00, $63, $20
    db $80, $66, $20
    db $00, $5c, $21
    db $80, $5f, $21
    db $00, $63, $21
    db $80, $66, $21
    dwb Gfx_24_4000_Mode11_StrawberryChannel_State07
    db $80, $43, $24
    db $00, $47, $24
    db $80, $4a, $24
    dwb Gfx_25_4000_Mode11_StrawberryChannel_State07
    db $80, $43, $25
    db $00, $47, $25
    db $80, $4a, $25
    dwb Gfx_23_4000_Mode11_StrawberryChannel_State07
    db $80, $43, $23
    db $00, $47, $23
    db $80, $4a, $23
    db $00, $6a, $21
    db $80, $6d, $21
    db $00, $71, $21
    db $80, $74, $21
    dwb Gfx_22_4000_Mode11_StrawberryChannel_State07
    db $80, $43, $22
    db $00, $47, $22
    db $80, $4a, $22
    db $00, $5c, $24
    db $80, $5f, $24
    db $00, $63, $24
    db $80, $66, $24
    db $00, $5c, $27
    db $80, $5f, $27
    db $00, $63, $27
    db $80, $66, $27
    db $00, $4e, $25
    db $80, $51, $25
    db $00, $55, $25
    db $80, $58, $25
    db $00, $4e, $26
    db $80, $51, $26
    db $00, $55, $26
    db $80, $58, $26
    db $00, $5c, $28
    db $80, $5f, $28
    db $00, $63, $28
    db $80, $66, $28
    db $00, $5c, $29
    db $80, $5f, $29
    db $00, $63, $29
    db $80, $66, $29
    db $00, $4e, $24
    db $80, $51, $24
    db $00, $55, $24
    db $80, $58, $24
    db $00, $4e, $2b
    db $80, $51, $2b
    db $00, $55, $2b
    db $80, $58, $2b
    db $00, $4e, $2a
    db $80, $51, $2a
    db $00, $55, $2a
    db $80, $58, $2a
    db $00, $5c, $2b
    db $80, $5f, $2b
    db $00, $63, $2b
    db $80, $66, $2b
    db $00, $4e, $29
    db $80, $51, $29
    db $00, $55, $29
    db $80, $58, $29
    db $00, $4e, $27
    db $80, $51, $27
    db $00, $55, $27
    db $80, $58, $27
    db $00, $4e, $28
    db $80, $51, $28
    db $00, $55, $28
    db $80, $58, $28
    db $00, $5c, $2a
    db $80, $5f, $2a
    db $00, $63, $2a
    db $80, $66, $2a
    db $00, $5c, $2d
    db $80, $5f, $2d
    db $00, $63, $2d
    db $80, $66, $2d
    db $00, $6a, $3c
    db $80, $6d, $3c
    db $00, $71, $3c
    db $80, $74, $3c
    db $00, $5c, $3c
    db $80, $5f, $3c
    db $00, $63, $3c
    db $80, $66, $3c
    db $00, $4e, $3c
    db $80, $51, $3c
    db $00, $55, $3c
    db $80, $58, $3c
    db $00, $5c, $3d
    db $80, $5f, $3d
    db $00, $63, $3d
    db $80, $66, $3d
    db $00, $4e, $3d
    db $80, $51, $3d
    db $00, $55, $3d
    db $80, $58, $3d
    dwb Gfx_3D_4000_Mode11_StrawberryChannel_State07
    db $80, $43, $3d
    db $00, $47, $3d
    db $80, $4a, $3d
    dwb Gfx_3C_4000_Mode11_StrawberryChannel_State07
    db $80, $43, $3c
    db $00, $47, $3c
    db $80, $4a, $3c
    dwb Gfx_3B_4000_Mode11_StrawberryChannel_State07
    db $80, $43, $3b
    db $00, $47, $3b
    db $80, $4a, $3b
    db $00, $6a, $3a
    db $80, $6d, $3a
    db $00, $71, $3a
    db $80, $74, $3a
    dwb Gfx_3A_5C00_StrawberryCh_Pieces
    db $80, $5f, $3a
    db $00, $63, $3a
    db $80, $66, $3a
    db $00, $6a, $3b
    db $80, $6d, $3b
    db $00, $71, $3b
    db $80, $74, $3b
    db $00, $5c, $3b
    db $80, $5f, $3b
    db $00, $63, $3b
    db $80, $66, $3b
    db $00, $4e, $3b
    db $80, $51, $3b
    db $00, $55, $3b
    db $80, $58, $3b
    db $00, $4e, $33
    db $80, $51, $33
    db $00, $55, $33
    db $80, $58, $33
    db $00, $5c, $3f
    db $80, $5f, $3f
    db $00, $63, $3f
    db $80, $66, $3f
    db $00, $4e, $2d
    db $80, $51, $2d
    db $00, $55, $2d
    db $80, $58, $2d
    db $00, $4e, $2f
    db $80, $51, $2f
    db $00, $55, $2f
    db $80, $58, $2f
    dwb Gfx_31_4E00_Mode11_StrawberryChannel_State07
    db $80, $51, $31
    db $00, $55, $31
    db $80, $58, $31
    db $00, $4e, $3f
    db $80, $51, $3f
    db $00, $55, $3f
    db $80, $58, $3f
    db $00, $4e, $3e
    db $80, $51, $3e
    db $00, $55, $3e
    db $80, $58, $3e
    dwb Gfx_3E_4000_Mode11_StrawberryChannel_State07
    db $80, $43, $3e
    db $00, $47, $3e
    db $80, $4a, $3e


; ================================================================================================================
; StrawberryCh_ChannelPieceTbl
; One word per channel: the address in `StrawberryCh_PieceRecords` where the channel's pieces start, read by
; `StrawberryCh_SetCornerTable` into `wTakePhotos_ResetFrameState_D92D`.
; -- cross-references, generated from the code --
; Data: 14 bytes
; Shown on: mode $11 state $00, mode $11 state $04
; Address taken by: StrawberryCh_SetCornerTable
; ================================================================================================================
; C: one word per channel: where its run of piece records starts, read by StrawberryCh_SetCornerTable; split from
; Mode13_StateTable
StrawberryCh_ChannelPieceTbl::
    dw StrawberryCh_PieceRecords + $114
    dw StrawberryCh_PieceRecords + $A8
    dw StrawberryCh_PieceRecords + $48
    dw StrawberryCh_PieceRecords + $D8
    dw StrawberryCh_PieceRecords
    dw StrawberryCh_PieceRecords + $174
    dw StrawberryCh_PieceRecords + $2F4


; ================================================================================================================
; StrawberryCh_SetCornerTable
; $D92D-$D92E = word [$D92A] (the channel) of 07:4E4B: the corner pieces of the channel.
; -- cross-references, generated from the code --
; Reads: wStrawberryCh_LockedNoticeCallback_D92A
; Writes: wTakePhotos_ResetFrameState_D92D, wTakePhotos_ResetFrameState_D92E
; Address taken by: Mode11_State00, Mode11_State04
; ================================================================================================================
; C: $D92D-$D92E = word [$D92A] (the channel) of 07:4E4B: the corner pieces of the channel
StrawberryCh_SetCornerTable::
    ld a, [wStrawberryCh_LockedNoticeCallback_D92A] ; $4E59
    sla a                                         ; $4E5C
    ld c, a                                       ; $4E5E
    ld b, $00                                     ; $4E5F
    ld hl, StrawberryCh_ChannelPieceTbl           ; $4E61
    add hl, bc                                    ; $4E64
    ld a, [hl+]                                   ; $4E65
    ld [wTakePhotos_ResetFrameState_D92D], a      ; $4E66
    ld a, [hl+]                                   ; $4E69
    ld [wTakePhotos_ResetFrameState_D92E], a      ; $4E6A
    jp Far_Return                                 ; $4E6D



; ================================================================================================================
; StrawberryCh_PageAddr_Tbl4E70
; -- cross-references, generated from the code --
; Data: 133 bytes
; Shown on: mode $11 state $00, mode $11 state $04, mode $11 state $07 (Strawberry Channel: story pictures (Left /
;     Right turn the page))
; Address taken by: StrawberryCh_PageAddr, StrawberryCh_PickRandomPage
; ================================================================================================================
; C: read in the runs by StrawberryCh_PageAddr, StrawberryCh_PickRandomPage; first read on the screen
; Mode11_StrawberryChannel_State04 (trace/read_screens_kitty*.npz)
StrawberryCh_PageAddr_Tbl4E70::
    dw Mode04_StateTable + $243
    dw Mode04_StateTable + $243
    dw Mode04_StateTable + $243
    dw Mode04_StateTable + $243
    dw Mode04_StateTable + $243
    dw Mode04_StateTable + $243
    dw Mode04_StateTable + $243
    dw Mode04_StateTable + $243
    dw Mode04_StateTable + $2AD
    dw Mode04_StateTable + $2AD
    dw Mode04_StateTable + $2AD
    dw Mode04_StateTable + $2AD
    dw Mode04_StateTable + $2AD
    dw Mode04_StateTable + $2AD
    dw Mode04_StateTable + $2AD
    dw Mode04_StateTable + $2AD
    dw Mode04_StateTable + $2F4
    dw Mode04_StateTable + $2F4
    dw Mode04_StateTable + $309
    dw Mode04_StateTable + $309
    dw Mode04_StateTable + $309
    dw Mode04_StateTable + $309
    dw Mode04_StateTable + $3D2
    dw Mode04_StateTable + $3D2
    dw Mode04_StateTable + $3F1
    dw Mode04_StateTable + $3F1
    dw Mode04_StateTable + $3F1
    dw Mode04_StateTable + $3F1
    dw Mode04_StateTable + $3F1
    dw Mode04_StateTable + $3F1
    dw Mode04_StateTable + $3F1
    dw Mode04_StateTable + $3F1
    dw Mode04_StateTable + $415
    dw Mode04_StateTable + $415
    dw Mode04_StateTable + $42A
    dw Mode04_StateTable + $42A
    dw Mode04_StateTable + $511
    dw Mode04_StateTable + $511
    dw Mode04_StateTable + $6DE
    dw Mode04_StateTable + $6DE
    dw Mode04_StateTable + $6FD
    dw Mode04_StateTable + $6FD
    dw Mode04_StateTable + $6FD
    dw Mode04_StateTable + $6FD
    dw Mode04_StateTable + $6FD
    dw Mode04_StateTable + $6FD
    dw Mode04_StateTable + $6FD
    dw Mode04_StateTable + $6FD
    dw Mode04_StateTable + $8A7
    dw Mode04_StateTable + $8A7
    dw Mode04_StateTable + $8A7
    dw Mode04_StateTable + $8A7
    dw Mode04_StateTable + $8A7
    dw Mode04_StateTable + $8A7
    dw Mode04_StateTable + $8A7
    dw Mode04_StateTable + $8A7
    dw StrawberryCh_PageAddr_Tbl4E70
    dw StrawberryCh_PageAddr_Tbl4E70 + $10
    dw StrawberryCh_PageAddr_Tbl4E70 + $20
    dw StrawberryCh_PageAddr_Tbl4E70 + $30
    dw StrawberryCh_PageAddr_Tbl4E70 + $40
    dw StrawberryCh_PageAddr_Tbl4E70 + $50
    dw StrawberryCh_PageAddr_Tbl4E70 + $60
    db $08, $08, $08, $08, $08, $08, $08


; ================================================================================================================
; StrawberryCh_PickRandomPage
; $D92B = Rng_Scaled of byte [$D92A] of 07:4EEE: a random story page of the channel.
; -- cross-references, generated from the code --
; Calls: Rng_Scaled
; Reads: wStrawberryCh_LockedNoticeCallback_D92A
; Writes: wStrawberryCh_PickRandomPage_D92B
; Address taken by: Mode11_State00, Mode11_State04
; ================================================================================================================
; C: $D92B = Rng_Scaled of byte [$D92A] of 07:4EEE: a random story page of the channel
StrawberryCh_PickRandomPage::
    ld a, [wStrawberryCh_LockedNoticeCallback_D92A] ; $4EF5
    ld c, a                                       ; $4EF8
    ld b, $00                                     ; $4EF9
    ld hl, StrawberryCh_PageAddr_Tbl4E70 + $7E    ; $4EFB
    add hl, bc                                    ; $4EFE
    ld a, [hl]                                    ; $4EFF
    call Rng_Scaled                               ; $4F00
    ld [wStrawberryCh_PickRandomPage_D92B], a     ; $4F03
    jp Far_Return                                 ; $4F06



; ================================================================================================================
; StrawberryCh_PageAddr
; HL = word [$D92B] of the page table of channel [$D92A] (07:4EE0).
; -- cross-references, generated from the code --
; Calls: FrameAnim_StepA, FrameCorner_DrawBottomLeft, FrameCorner_DrawBottomRight, FrameCorner_DrawTopLeft,
;     FrameCorner_DrawTopRight
; Reads: wStrawberryCh_LockedNoticeCallback_D92A, wStrawberryCh_PickRandomPage_D92B
; Address taken by: Mode11_State07
; ================================================================================================================
; C: HL = word [$D92B] of the page table of channel [$D92A] (07:4EE0)
StrawberryCh_PageAddr::
    ; The table of the channel, then its page.
    ld a, [wStrawberryCh_LockedNoticeCallback_D92A] ; $4F09
    sla a                                         ; $4F0C
    ld c, a                                       ; $4F0E
    ld b, $00                                     ; $4F0F
    ld hl, StrawberryCh_PageAddr_Tbl4E70 + $70    ; $4F11
    add hl, bc                                    ; $4F14
    ld a, [hl+]                                   ; $4F15
    ld h, [hl]                                    ; $4F16
    ld l, a                                       ; $4F17
    ld a, [wStrawberryCh_PickRandomPage_D92B]     ; $4F18
    sla a                                         ; $4F1B
    ld c, a                                       ; $4F1D
    ld b, $00                                     ; $4F1E
    add hl, bc                                    ; $4F20
    ld e, [hl]                                    ; $4F21
    inc hl                                        ; $4F22
    ld d, [hl]                                    ; $4F23
    call FrameAnim_StepA                          ; $4F24

    ; The current image: its four corners.
    ld a, [hl+]                                   ; $4F27
    call FrameCorner_DrawTopLeft                  ; $4F28
    ld a, [hl+]                                   ; $4F2B
    call FrameCorner_DrawTopRight                 ; $4F2C
    ld a, [hl+]                                   ; $4F2F
    call FrameCorner_DrawBottomLeft               ; $4F30
    ld a, [hl+]                                   ; $4F33
    call FrameCorner_DrawBottomRight              ; $4F34
    jp Far_Return                                 ; $4F37



; ================================================================================================================
; StrawberryCh_CheckAfford_Tbl4F3A
; -- cross-references, generated from the code --
; Data: 14 bytes
; Shown on: mode $11 state $01, mode $11 state $04, mode $11 state $0A
; Address taken by: StrawberryCh_CheckAfford
; ================================================================================================================
; C: named by the code of StrawberryCh_CheckAfford (07:4F50); read in the runs by StrawberryCh_CheckAfford; first read
; on the screen Mode11_StrawberryChannel_State04 (trace/read_screens_kitty*.npz)
StrawberryCh_CheckAfford_Tbl4F3A::
    db $50, $00, $00, $08, $00, $01, $00, $04, $00, $02, $00, $20, $00, $00


; ================================================================================================================
; StrawberryCh_CheckAfford
; Kitts_CheckAfford with the price of channel [$D92A] (word of 07:4F3A).
; -- cross-references, generated from the code --
; Calls: Far_Call
; Reads: wStrawberryCh_LockedNoticeCallback_D92A
; Address taken by: Mode11_State01, Mode11_State04, Mode11_State0A
; ================================================================================================================
; C: Kitts_CheckAfford with the price of channel [$D92A] (word of 07:4F3A)
StrawberryCh_CheckAfford::
    ; The price of the channel.
    ld a, [wStrawberryCh_LockedNoticeCallback_D92A] ; $4F48
    sla a                                         ; $4F4B
    ld c, a                                       ; $4F4D
    ld b, $00                                     ; $4F4E
    ld hl, StrawberryCh_CheckAfford_Tbl4F3A       ; $4F50
    add hl, bc                                    ; $4F53
    ld e, [hl]                                    ; $4F54
    inc hl                                        ; $4F55
    ld d, [hl]                                    ; $4F56

    ; Enough Kitts? The carry says no.
    ld b, BANK(Kitts_CheckAfford)                 ; $4F57
    ld hl, Kitts_CheckAfford                      ; $4F59
    call Far_Call                                 ; $4F5C
    jp Far_ReturnSramBank                         ; $4F5F



; ================================================================================================================
; Mode11_State00
; The Strawberry Channel (mode $11, from the play menu; roms/hello_kitty/README.md, Strawberry Channel): objects
; and scripts cleared, the choice flag and the page and dot variables cleared, the counters loaded; the return
; point (this mode, state $0B, used by printing); the background map filled, the music stopped, the tile toggle,
; the LCD; the TV frame $29, its tiles (25:63F0, $210 bytes to $8DF0), the Kitts drawn (`Kitts_DrawAt8F20`), two
; objects; the frame animation reset; a random page (`StrawberryCh_PickRandomPage`), the corner table, the
; channel's page (`Mode11_State07`); a fade in to state 1.
; -- cross-references, generated from the code --
; Calls: Copy_FarInline, Fade_GoTo, Far_Call, FrameRec_LoadDefault, Lcd_Off, Lcd_SetupInline, Mem_FillWord,
;     Mode11_State07 (+ 6 more)
; Writes: wFrameAnim_StepA_D8FF, wFrameAnim_StepA_D903, wObjResult, wSndMusicReq, wStrawberryCh_DotTick_D92C,
;     wStrawberryCh_PickRandomPage_D92B
; Takes the address of: wMode11_State00_DFDF
; Listed in: Mode11_StateTable
; ================================================================================================================
; C: handler of state $00 of mode $11 (word 0 of Mode11_StateTable)
Mode11_State00::
    di                                            ; $4F62
    call Lcd_Off                                  ; $4F63
    call Oam_ClearShadow                          ; $4F66
    ld b, BANK(Objects_ClearAll)                  ; $4F69
    ld hl, Objects_ClearAll                       ; $4F6B
    call Far_Call                                 ; $4F6E
    ld b, BANK(ScriptSlots_Clear)                 ; $4F71
    ld hl, ScriptSlots_Clear                      ; $4F73
    call Far_Call                                 ; $4F76
    call Serial_SetFarCallback                    ; $4F79

    dwb Frame_UpdateAll

    xor a                                         ; $4F7F
    ld [wObjResult], a                            ; $4F80
    ld [wStrawberryCh_PickRandomPage_D92B], a     ; $4F83
    ld [wStrawberryCh_DotTick_D92C], a            ; $4F86
    ld b, BANK(Counters_Load)                     ; $4F89
    ld hl, Counters_Load                          ; $4F8B
    call Far_Call                                 ; $4F8E
    ld b, MODE_STRAWBERRY_CHANNEL                 ; $4F91
    ld c, $0b                                     ; $4F93

    ; The return point for printing; the background filled; the music stopped.
    call Mode_SaveReturnD8F2                      ; $4F95
    call Stat_SetTileToggleAt4F                   ; $4F98
    call Copy_FarInline                           ; $4F9B

    dwb Gfx_25_5C00_Mode11_StrawberryChannel_State00
    db $00, $86, $00, $0a

    ld de, wMode11_State00_DFDF                   ; $4FA5
    ld hl, $9800                                  ; $4FA8
    ld bc, $0400                                  ; $4FAB
    call Mem_FillWord                             ; $4FAE
    push af                                       ; $4FB1
    ld a, MUSIC_STOP                              ; $4FB2
    ld [wSndMusicReq], a                          ; $4FB4
    pop af                                        ; $4FB7
    call Lcd_SetupInline                          ; $4FB8

    db $83, $e4, $d0, $e4, $10, $10, $00, $00, $ff, $40, $03

    ld a, $29                                     ; $4FC6

    ; The TV frame, its tiles, the Kitts, two objects.
    call FrameRec_LoadDefault                     ; $4FC8
    ld de, Gfx_25_63F0_Mode11_StrawberryChannel_State00 ; $4FCB
    ld hl, $8df0                                  ; $4FCE
    ld bc, $0210                                  ; $4FD1
    ld a, $25                                     ; $4FD4
    call Vram_CopyHBlankFar                       ; $4FD6
    ld b, BANK(Kitts_DrawAt8F20)                  ; $4FD9
    ld hl, Kitts_DrawAt8F20                       ; $4FDB
    call Far_Call                                 ; $4FDE
    ld de, ObjScript_02_4F99_Album_CursorUpdate + $39 ; $4FE1
    call Object_Create                            ; $4FE4
    ld de, ObjScript_02_5016_Mode11_StrawberryChannel_State00 ; $4FE7
    call Object_Create                            ; $4FEA
    ld a, $ff                                     ; $4FED
    ld [wFrameAnim_StepA_D8FF], a                 ; $4FEF
    ld a, $01                                     ; $4FF2
    ld [wFrameAnim_StepA_D903], a                 ; $4FF4
    ld b, BANK(StrawberryCh_PickRandomPage)       ; $4FF7

    ; A random channel page, the corner table, the page loaded; a fade in.
    ld hl, StrawberryCh_PickRandomPage            ; $4FF9
    call Far_Call                                 ; $4FFC
    ld b, BANK(StrawberryCh_SetCornerTable)       ; $4FFF
    ld hl, StrawberryCh_SetCornerTable            ; $5001
    call Far_Call                                 ; $5004
    call Mode11_State07                           ; $5007
    ei                                            ; $500A
    ld b, MODE_STRAWBERRY_CHANNEL                 ; $500B
    ld c, $01                                     ; $500D
    call Fade_GoTo                                ; $500F
    ret                                           ; $5012



; ================================================================================================================
; Mode11_State01
; After the fade: the choice flag set to $FF; when the Kitts pay for the channel (`StrawberryCh_CheckAfford`, no
; carry) a far call ($53BE) and state 2, otherwise another ($5338) and state 3 (the snow).
; -- cross-references, generated from the code --
; Calls: Far_Call, Serial_SetFarCallback
; Reads: wFadeRunning
; Writes: hState, wObjResult
; Listed in: Mode11_StateTable
; ================================================================================================================
; C: handler of state $01 of mode $11 (word 1 of Mode11_StateTable)
Mode11_State01::
    ; The fade first.
    ld a, [wFadeRunning]                          ; $5013
    and a                                         ; $5016
    ret nz                                        ; $5017

    ; Can the player pay for the channel?
    di                                            ; $5018
    ld a, $ff                                     ; $5019
    ld [wObjResult], a                            ; $501B
    ld b, BANK(StrawberryCh_CheckAfford)          ; $501E
    ld hl, StrawberryCh_CheckAfford               ; $5020
    call Far_Call                                 ; $5023
    jr c, jr_007_503f                             ; $5026

    ; Yes: its script, then state 2.
    call Serial_SetFarCallback                    ; $5028

    dwb StrawberryCh_FrameCallbackA

    ld de, Script_01_524A_Mode11_StrawberryChannel_State08 + $174 ; $502E
    ld b, BANK(ScriptSlots_Add)                   ; $5031
    ld hl, ScriptSlots_Add                        ; $5033
    call Far_Call                                 ; $5036
    ei                                            ; $5039
    ld a, $02                                     ; $503A
    ldh [hState], a                               ; $503C
    ret                                           ; $503E


    ; No: the snow's script, then state 3.
jr_007_503f:
    call Serial_SetFarCallback                    ; $503F

    dwb StrawberryCh_LockedCallback

    ld de, Script_01_524A_Mode11_StrawberryChannel_State08 + $EE ; $5045
    ld b, BANK(ScriptSlots_Add)                   ; $5048
    ld hl, ScriptSlots_Add                        ; $504A
    call Far_Call                                 ; $504D
    ei                                            ; $5050
    ld a, $03                                     ; $5051
    ldh [hState], a                               ; $5053
    ret                                           ; $5055



; ================================================================================================================
; Mode11_State02
; When the objects clear the choice flag: two objects, the channel's music (`StrawberryCh_StartMusic`); state 7,
; the channel playing.
; -- cross-references, generated from the code --
; Calls: Far_Call, Object_Create
; Reads: wObjResult
; Writes: hState
; Listed in: Mode11_StateTable
; ================================================================================================================
; C: handler of state $02 of mode $11 (word 2 of Mode11_StateTable)
Mode11_State02::
    ; The script first.
    ld a, [wObjResult]                            ; $5056
    and a                                         ; $5059
    ret nz                                        ; $505A

    ; Two objects and the channel's music.
    ld de, ObjScript_02_5032_Mode11_StrawberryChannel_State04 + $1D ; $505B
    call Object_Create                            ; $505E
    ld de, ObjScript_02_5032_Mode11_StrawberryChannel_State04 + $32 ; $5061
    call Object_Create                            ; $5064
    ld b, BANK(StrawberryCh_StartMusic)           ; $5067
    ld hl, StrawberryCh_StartMusic                ; $5069
    call Far_Call                                 ; $506C
    ld a, $07                                     ; $506F
    ldh [hState], a                               ; $5071
    ret                                           ; $5073



; ================================================================================================================
; Mode11_State03
; When the objects clear the choice flag: two objects, the locked channel's music; state 8, the snow (A shows the
; price).
; -- cross-references, generated from the code --
; Calls: Object_Create
; Reads: wObjResult
; Writes: hState, wSndMusicReq
; Listed in: Mode11_StateTable
; ================================================================================================================
; C: handler of state $03 of mode $11 (word 3 of Mode11_StateTable)
Mode11_State03::
    ; The script first.
    ld a, [wObjResult]                            ; $5074
    and a                                         ; $5077
    ret nz                                        ; $5078

    ; Two objects and the music of the snow.
    ld de, ObjScript_02_5032_Mode11_StrawberryChannel_State04 + $1D ; $5079
    call Object_Create                            ; $507C
    ld de, ObjScript_02_5032_Mode11_StrawberryChannel_State04 + $32 ; $507F
    call Object_Create                            ; $5082
    push af                                       ; $5085
    ld a, MUSIC_STRAWBERRY_CHANNEL                ; $5086
    ld [wSndMusicReq], a                          ; $5088
    pop af                                        ; $508B
    ld a, $08                                     ; $508C
    ldh [hState], a                               ; $508E
    ret                                           ; $5090



; ================================================================================================================
; StrawberryCh_StartMusic
; Jump table by channel [$D92A] to the 7 sound requests below.
; -- cross-references, generated from the code --
; Calls: JumpTable_Inline
; Reads: wStrawberryCh_LockedNoticeCallback_D92A
; Address taken by: Mode11_State02, Mode11_State04, Mode11_State0A
; ================================================================================================================
; C: jump table by channel [$D92A] to the 7 sound requests below
StrawberryCh_StartMusic::
    ld a, [wStrawberryCh_LockedNoticeCallback_D92A] ; $5091
    call JumpTable_Inline                         ; $5094


; ================================================================================================================
; StrawberryCh_StartMusic_JumpTbl5097
; -- cross-references, generated from the code --
; Data: 14 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: read in the runs by JumpTable_Inline; first read on the screen Mode11_StrawberryChannel_State04
; (trace/read_screens_kitty*.npz)
StrawberryCh_StartMusic_JumpTbl5097::
    dw StrawberryCh_Music0
    dw StrawberryCh_Music1
    dw StrawberryCh_Music2
    dw StrawberryCh_Music3
    dw StrawberryCh_Music4
    dw StrawberryCh_Music5
    dw StrawberryCh_Music6


; ================================================================================================================
; StrawberryCh_Music0
; Channel 0: sound $0C into the request $D068.
; -- cross-references, generated from the code --
; Writes: wSndMusicReq
; Listed in: StrawberryCh_StartMusic_JumpTbl5097
; ================================================================================================================
; C: channel 0: sound $0C into the request $D068
StrawberryCh_Music0::
    push af                                       ; $50A5
    ld a, MUSIC_STRAWBERRY_CHANNEL_TUNE_0         ; $50A6
    ld [wSndMusicReq], a                          ; $50A8
    pop af                                        ; $50AB
    jp Far_Return                                 ; $50AC



; ================================================================================================================
; StrawberryCh_Music1
; Channel 1: sound $0A into the request $D068.
; -- cross-references, generated from the code --
; Writes: wSndMusicReq
; Listed in: StrawberryCh_StartMusic_JumpTbl5097
; ================================================================================================================
; C: channel 1: sound $0A into the request $D068
StrawberryCh_Music1::
    push af                                       ; $50AF
    ld a, MUSIC_STRAWBERRY_CHANNEL_TUNE_1         ; $50B0
    ld [wSndMusicReq], a                          ; $50B2
    pop af                                        ; $50B5
    jp Far_Return                                 ; $50B6



; ================================================================================================================
; StrawberryCh_Music2
; Channel 2: sound $09 into the request $D068.
; -- cross-references, generated from the code --
; Writes: wSndMusicReq
; Listed in: StrawberryCh_StartMusic_JumpTbl5097
; ================================================================================================================
; C: channel 2: sound $09 into the request $D068
StrawberryCh_Music2::
    push af                                       ; $50B9
    ld a, MUSIC_STRAWBERRY_CHANNEL_TUNE_2         ; $50BA
    ld [wSndMusicReq], a                          ; $50BC
    pop af                                        ; $50BF
    jp Far_Return                                 ; $50C0



; ================================================================================================================
; StrawberryCh_Music3
; Channel 3: sound $0B into the request $D068.
; -- cross-references, generated from the code --
; Writes: wSndMusicReq
; Listed in: StrawberryCh_StartMusic_JumpTbl5097
; ================================================================================================================
; C: channel 3: sound $0B into the request $D068
StrawberryCh_Music3::
    push af                                       ; $50C3
    ld a, MUSIC_STRAWBERRY_CHANNEL_TUNE_3         ; $50C4
    ld [wSndMusicReq], a                          ; $50C6
    pop af                                        ; $50C9
    jp Far_Return                                 ; $50CA



; ================================================================================================================
; StrawberryCh_Music4
; Channel 4: sound $08 into the request $D068.
; -- cross-references, generated from the code --
; Writes: wSndMusicReq
; Listed in: StrawberryCh_StartMusic_JumpTbl5097
; ================================================================================================================
; C: channel 4: sound $08 into the request $D068
StrawberryCh_Music4::
    push af                                       ; $50CD
    ld a, MUSIC_STRAWBERRY_CHANNEL_TUNE_4         ; $50CE
    ld [wSndMusicReq], a                          ; $50D0
    pop af                                        ; $50D3
    jp Far_Return                                 ; $50D4



; ================================================================================================================
; StrawberryCh_Music5
; Channel 5: sound $22 into the request $D068.
; -- cross-references, generated from the code --
; Writes: wSndMusicReq
; Listed in: StrawberryCh_StartMusic_JumpTbl5097
; ================================================================================================================
; C: channel 5: sound $22 into the request $D068
StrawberryCh_Music5::
    push af                                       ; $50D7
    ld a, MUSIC_STRAWBERRY_CHANNEL_TUNE_5         ; $50D8
    ld [wSndMusicReq], a                          ; $50DA
    pop af                                        ; $50DD
    jp Far_Return                                 ; $50DE



; ================================================================================================================
; StrawberryCh_Music6
; Channel 6: sound $0F into the request $D068.
; -- cross-references, generated from the code --
; Writes: wSndMusicReq
; Listed in: StrawberryCh_StartMusic_JumpTbl5097
; ================================================================================================================
; C: channel 6: sound $0F into the request $D068
StrawberryCh_Music6::
    push af                                       ; $50E1
    ld a, MUSIC_STRAWBERRY_CHANNEL_TUNE_6         ; $50E2
    ld [wSndMusicReq], a                          ; $50E4
    pop af                                        ; $50E7
    jp Far_Return                                 ; $50E8



; ================================================================================================================
; Mode11_State05
; Back from the pause: the dot tick cleared, the channel's tiles reloaded (25:5C00, $400 bytes to $8600); state 7.
; -- cross-references, generated from the code --
; Calls: Serial_SetFarCallback, Vram_CopyHBlankFar
; Writes: hState, wStrawberryCh_DotTick_D92C
; Listed in: Mode11_StateTable
; ================================================================================================================
; C: handler of state $05 of mode $11 (word 5 of Mode11_StateTable)
Mode11_State05::
    xor a                                         ; $50EB
    ld [wStrawberryCh_DotTick_D92C], a            ; $50EC
    ld de, Gfx_25_5C00_Mode11_StrawberryChannel_State00 ; $50EF
    ld hl, $8600                                  ; $50F2
    ld bc, $0400                                  ; $50F5
    ld a, $25                                     ; $50F8
    call Vram_CopyHBlankFar                       ; $50FA
    rst Rst08_WaitVBlank                          ; $50FD
    call Serial_SetFarCallback                    ; $50FE

    dwb StrawberryCh_FrameCallbackA

    ld a, $07                                     ; $5104
    ldh [hState], a                               ; $5106
    ret                                           ; $5108



; ================================================================================================================
; Mode11_State04
; Another channel (Left / Right, through the objects): the choice flag $FF, the frame animation reset, two
; objects, a new random page and corner table; a channel the Kitts pay for gets its music, the channel's page
; (`Mode11_State07`), a far call ($52B2) and state 7; a locked one the locked music, a far call ($527C) and state
; 8.
; -- cross-references, generated from the code --
; Calls: Far_Call, Mode11_State07, Object_Create, Serial_SetFarCallback
; Writes: hState, wFrameAnim_StepA_D8FF, wFrameAnim_StepA_D903, wObjResult, wSndMusicReq
; Listed in: Mode11_StateTable
; ================================================================================================================
; C: handler of state $04 of mode $11 (word 4 of Mode11_StateTable)
Mode11_State04::
    ; The choice flag $FF and the frame animation restarted; two objects.
    ld a, $ff                                     ; $5109
    ld [wObjResult], a                            ; $510B
    ld a, $ff                                     ; $510E
    ld [wFrameAnim_StepA_D8FF], a                 ; $5110
    ld a, $01                                     ; $5113
    ld [wFrameAnim_StepA_D903], a                 ; $5115
    ld de, ObjScript_02_5032_Mode11_StrawberryChannel_State04 + $1D ; $5118
    call Object_Create                            ; $511B
    ld de, ObjScript_02_5032_Mode11_StrawberryChannel_State04 + $32 ; $511E
    call Object_Create                            ; $5121

    ; A random page of the channel and its corner table.
    ld b, BANK(StrawberryCh_PickRandomPage)       ; $5124
    ld hl, StrawberryCh_PickRandomPage            ; $5126
    call Far_Call                                 ; $5129
    ld b, BANK(StrawberryCh_SetCornerTable)       ; $512C
    ld hl, StrawberryCh_SetCornerTable            ; $512E
    call Far_Call                                 ; $5131

    ; Affordable: the channel's music, the frame callback and its script, state 7.
    ld b, BANK(StrawberryCh_CheckAfford)          ; $5134
    ld hl, StrawberryCh_CheckAfford               ; $5136
    call Far_Call                                 ; $5139
    jr c, jr_007_515f                             ; $513C

    ld b, BANK(StrawberryCh_StartMusic)           ; $513E
    ld hl, StrawberryCh_StartMusic                ; $5140
    call Far_Call                                 ; $5143
    call Mode11_State07                           ; $5146
    call Serial_SetFarCallback                    ; $5149

    dwb StrawberryCh_FrameCallbackA

    ld de, Script_01_524A_Mode11_StrawberryChannel_State08 + $68 ; $514F
    ld b, BANK(ScriptSlots_Add)                   ; $5152
    ld hl, ScriptSlots_Add                        ; $5154
    call Far_Call                                 ; $5157
    ld a, $07                                     ; $515A
    ldh [hState], a                               ; $515C
    ret                                           ; $515E


jr_007_515f:
    push af                                       ; $515F

    ; Not affordable: the locked callback and script, state 8.
    ld a, MUSIC_STRAWBERRY_CHANNEL                ; $5160
    ld [wSndMusicReq], a                          ; $5162
    pop af                                        ; $5165
    call Serial_SetFarCallback                    ; $5166

    dwb StrawberryCh_LockedCallback

    ld de, Script_01_524A_Mode11_StrawberryChannel_State08 + $32 ; $516C
    ld b, BANK(ScriptSlots_Add)                   ; $516F
    ld hl, ScriptSlots_Add                        ; $5171
    call Far_Call                                 ; $5174
    ld a, $08                                     ; $5177
    ldh [hState], a                               ; $5179
    ret                                           ; $517B



; ================================================================================================================
; Mode11_State07
; The page of the channel (`StrawberryCh_PageAddr` puts it at $C000): $800 bytes to $9000 and $600 bytes of $C800
; to $8000; it runs on into `Mode11_State08`. As state 7, the channel playing: the objects do the work.
; -- cross-references, generated from the code --
; Called by: Mode11_State00, Mode11_State04
; Calls: Far_Call, Vram_CopyHBlank
; Listed in: Mode11_StateTable
; ================================================================================================================
; C: handler of state $07 of mode $11 (word 7 of Mode11_StateTable)
Mode11_State07::
    ld b, BANK(StrawberryCh_PageAddr)             ; $517C
    ld hl, StrawberryCh_PageAddr                  ; $517E
    call Far_Call                                 ; $5181
    ld de, $c000                                  ; $5184
    ld hl, $9000                                  ; $5187
    ld bc, $0800                                  ; $518A
    call Vram_CopyHBlank                          ; $518D
    ld de, $c800                                  ; $5190
    ld hl, $8000                                  ; $5193
    ld bc, $0600                                  ; $5196
    call Vram_CopyHBlank                          ; $5199


; ================================================================================================================
; Mode11_State08
; The channel playing or locked: an empty state, the objects and the frame callback do the work.
; -- cross-references, generated from the code --
; Listed in: Mode11_StateTable
; ================================================================================================================
; C: handler of state $08 of mode $11 (word 8 of Mode11_StateTable)
Mode11_State08::
    ret                                           ; $519C



; ================================================================================================================
; Mode11_State0B
; Back from printing a paused picture (the return point set by states 0 and $0C): $200 bytes of
; `wMode0B_State04_D400` and of $CE00 restored to $C000 and $C200, then as state $0A.
; -- cross-references, generated from the code --
; Calls: Copy_DEtoHL, Far_Call, Lcd_Off, Oam_ClearShadow
; Takes the address of: wMode0B_State04_D400
; Listed in: Mode11_StateTable
; ================================================================================================================
; C: handler of state $0B of mode $11 (word 11 of Mode11_StateTable)
Mode11_State0B::
    ; Screen off, objects and scripts cleared.
    di                                            ; $519D
    call Lcd_Off                                  ; $519E
    call Oam_ClearShadow                          ; $51A1
    ld b, BANK(Objects_ClearAll)                  ; $51A4
    ld hl, Objects_ClearAll                       ; $51A6
    call Far_Call                                 ; $51A9
    ld b, BANK(ScriptSlots_Clear)                 ; $51AC
    ld hl, ScriptSlots_Clear                      ; $51AE
    call Far_Call                                 ; $51B1

    ; The picture from before the print, in its two parts.
    ld de, wMode0B_State04_D400                   ; $51B4
    ld hl, $c000                                  ; $51B7
    ld bc, $0200                                  ; $51BA
    call Copy_DEtoHL                              ; $51BD
    ld de, $ce00                                  ; $51C0
    ld hl, $c200                                  ; $51C3
    ld bc, $0200                                  ; $51C6
    call Copy_DEtoHL                              ; $51C9
    jr jr_007_51e5                                ; $51CC


; ================================================================================================================
; Mode11_State0A
; The paused picture again (after the full-album question; state $0B also after printing, which first restores
; $200 bytes of `wMode0B_State04_D400` to $C000 and of $CE00 to $C200): the picture redrawn ($C000 to $9000, $C800
; to $8000), the question 0, the TV frame, two objects, a far call ($52B2), 8 x 16 sprites, the frame tiles and
; the Kitts, the channel's music or the locked one; a fade in to state $0C.
; -- cross-references, generated from the code --
; Calls: Copy_FarInline, Fade_GoTo, Far_Call, Far_CallKeepA, FrameRec_LoadDefault, Lcd_Off, Lcd_SetupInline,
;     Oam_ClearShadow (+ 5 more)
; Writes: wSndMusicReq, wStrawberryCh_DotTick_D92C
; Takes the address of: wLcdcShadow
; Listed in: Mode11_StateTable
; ================================================================================================================
; C: handler of state $0A of mode $11 (word 10 of Mode11_StateTable)
Mode11_State0A::
    di                                            ; $51CE
    call Lcd_Off                                  ; $51CF
    call Oam_ClearShadow                          ; $51D2
    ld b, BANK(Objects_ClearAll)                  ; $51D5
    ld hl, Objects_ClearAll                       ; $51D7
    call Far_Call                                 ; $51DA
    ld b, BANK(ScriptSlots_Clear)                 ; $51DD
    ld hl, ScriptSlots_Clear                      ; $51DF
    call Far_Call                                 ; $51E2

jr_007_51e5:
    ld a, $ff                                     ; $51E5
    ld [wStrawberryCh_DotTick_D92C], a            ; $51E7
    call Copy_FarInline                           ; $51EA

    dwb Gfx_25_5C00_Mode11_StrawberryChannel_State00
    db $00, $86, $00, $0a

    call Copy_FarInline                           ; $51F4

    dwb Gfx_31_75F0_Mode02_TakePhotos_State00
    db $00, $98, $40, $02

    call Serial_SetFarCallback                    ; $51FE

    dwb Frame_UpdateAll

    call Stat_SetTileToggleAt4F                   ; $5204
    call Lcd_SetupInline                          ; $5207

    db $83, $e4, $d0, $e4, $10, $10, $00, $00, $ff, $40, $03

    ld de, $c000                                  ; $5215
    ld hl, $9000                                  ; $5218
    ld bc, $0800                                  ; $521B

    ; The paused picture redrawn ($C000 to $9000, $C800 to $8000).
    call Vram_CopyHBlank                          ; $521E
    ld de, $c800                                  ; $5221
    ld hl, $8000                                  ; $5224
    ld bc, $0600                                  ; $5227
    call Vram_CopyHBlank                          ; $522A
    ld a, $00                                     ; $522D
    ld b, BANK(KeyPrompt_LoadSounds)              ; $522F

    ; Question 0, the TV frame, two objects.
    ld hl, KeyPrompt_LoadSounds                   ; $5231
    call Far_CallKeepA                            ; $5234
    ld a, $29                                     ; $5237
    call FrameRec_LoadDefault                     ; $5239
    ld de, ObjScript_02_4F99_Album_CursorUpdate + $39 ; $523C
    call Object_Create                            ; $523F
    ld de, ObjScript_02_5016_Mode11_StrawberryChannel_State00 ; $5242
    call Object_Create                            ; $5245
    ld de, Script_01_524A_Mode11_StrawberryChannel_State08 + $68 ; $5248
    ld b, BANK(ScriptSlots_Add)                   ; $524B
    ld hl, ScriptSlots_Add                        ; $524D
    call Far_Call                                 ; $5250
    ld hl, wLcdcShadow                            ; $5253
    set 2, [hl]                                   ; $5256
    ld de, Gfx_25_63F0_Mode11_StrawberryChannel_State00 ; $5258
    ld hl, $8df0                                  ; $525B
    ld bc, $0210                                  ; $525E
    ld a, $25                                     ; $5261
    call Vram_CopyHBlankFar                       ; $5263
    ld b, BANK(Kitts_DrawAt8F20)                  ; $5266
    ld hl, Kitts_DrawAt8F20                       ; $5268
    call Far_Call                                 ; $526B
    ei                                            ; $526E
    ld b, BANK(StrawberryCh_CheckAfford)          ; $526F

    ; The channel's music, or the locked one; a fade in to state $0C.
    ld hl, StrawberryCh_CheckAfford               ; $5271
    call Far_Call                                 ; $5274
    jr c, jr_007_5283                             ; $5277

    ld b, BANK(StrawberryCh_StartMusic)           ; $5279
    ld hl, StrawberryCh_StartMusic                ; $527B
    call Far_Call                                 ; $527E
    jr jr_007_528a                                ; $5281

jr_007_5283:
    push af                                       ; $5283
    ld a, MUSIC_STRAWBERRY_CHANNEL                ; $5284
    ld [wSndMusicReq], a                          ; $5286
    pop af                                        ; $5289

jr_007_528a:
    ld b, MODE_STRAWBERRY_CHANNEL                 ; $528A
    ld c, STATE_11_STRAWBERRY_CHANNEL_PICTURE_PAUSED ; $528C
    call Fade_GoTo                                ; $528E
    ret                                           ; $5291



; ================================================================================================================
; Mode11_State09
; The pause (A on a playing channel): 8 x 16 sprites, the keys cleared, the question print / keep / cancel
; (`KeyPrompt_LoadSounds` 0); state $0C.
; -- cross-references, generated from the code --
; Calls: Far_CallKeepA
; Writes: hState, wKeysNew
; Takes the address of: wLcdcShadow
; Listed in: Mode11_StateTable
; ================================================================================================================
; C: handler of state $09 of mode $11 (word 9 of Mode11_StateTable)
Mode11_State09::
    rst Rst08_WaitVBlank                          ; $5292
    ld hl, wLcdcShadow                            ; $5293
    set 2, [hl]                                   ; $5296
    xor a                                         ; $5298
    ld [wKeysNew], a                              ; $5299
    ld a, $00                                     ; $529C
    ld b, BANK(KeyPrompt_LoadSounds)              ; $529E
    ld hl, KeyPrompt_LoadSounds                   ; $52A0
    call Far_CallKeepA                            ; $52A3
    ld a, $0c                                     ; $52A6
    ldh [hState], a                               ; $52A8
    ret                                           ; $52AA



; ================================================================================================================
; Mode11_State0C
; The answer (`wMode06_State0A_D8DF`). Keep (bit 0): with 30 photos, the full-album question (state $0D);
; otherwise the paused picture stored as an album photo with no frame (`Sram_LoadIdCard`,
; `TakePhotos_StorePhoto`), the taken counter + 1 and 1 Kitt (`Kitts_Add` $0001, BCD), then as cancel. Cancel (bit
; 1): 8 x 8 sprites, state 5. Print (bit 3): $C000 and $C200 saved to `wMode0B_State04_D400` and $CE00, the return
; point (this mode, $0B) and printing (mode $06 state $14).
; -- cross-references, generated from the code --
; Calls: Copy_Inline, Fade_GoToB, Far_Call, Mem_ZeroInline
; Reads: wAlbum_SlotOp6D18_D932, wMode06_State0A_D8DF
; Writes: wSlotTagBorder
; Takes the address of: wMode06_State0A_D896
; Listed in: Mode11_StateTable
; ================================================================================================================
; C: handler of state $0C of mode $11 (word 12 of Mode11_StateTable)
Mode11_State0C::
    ld a, [wMode06_State0A_D8DF]                  ; $52AB
    bit 0, a                                      ; $52AE
    jp z, Jump_007_5309                           ; $52B0

    ld a, [wAlbum_SlotOp6D18_D932]                ; $52B3
    cp $1e                                        ; $52B6
    jr nz, jr_007_52c2                            ; $52B8

    ld b, MODE_STRAWBERRY_CHANNEL                 ; $52BA
    ld c, $0d                                     ; $52BC
    call Fade_GoToB                               ; $52BE
    ret                                           ; $52C1


jr_007_52c2:
    push hl                                       ; $52C2
    ld hl, wMode06_State0A_D896                   ; $52C3
    set 0, [hl]                                   ; $52C6
    pop hl                                        ; $52C8
    ld b, BANK(Sram_LoadIdCard)                   ; $52C9
    ld hl, Sram_LoadIdCard                        ; $52CB
    call Far_Call                                 ; $52CE
    call Copy_Inline                              ; $52D1

    db $db, $da, $52, $da, $12, $00

    call Mem_ZeroInline                           ; $52DA

    db $64, $da, $22, $00

    xor a                                         ; $52E1
    ld [wSlotTagBorder], a                        ; $52E2
    ld b, BANK(TakePhotos_StorePhoto)             ; $52E5
    ld hl, TakePhotos_StorePhoto                  ; $52E7
    call Far_Call                                 ; $52EA
    ld b, BANK(Counters_AddTaken)                 ; $52ED
    ld hl, Counters_AddTaken                      ; $52EF
    call Far_Call                                 ; $52F2

    ; A kept picture counts as a photo taken: 1 Kitt.
    ld de, $0001                                  ; $52F5
    ld b, BANK(Kitts_Add)                         ; $52F8
    ld hl, Kitts_Add                              ; $52FA
    call Far_Call                                 ; $52FD
    push hl                                       ; $5300
    ld hl, wMode06_State0A_D896                   ; $5301
    res 0, [hl]                                   ; $5304
    pop hl                                        ; $5306
    jr jr_007_5310                                ; $5307


; ================================================================================================================
; Jump_007_5309
; -- cross-references, generated from the code --
; Jumped to from: Mode11_State0C
; Calls: Copy_DEtoHL, Fade_GoToB, Mode_SaveReturnD93D
; Reads: wMode06_State0A_D8DF
; Writes: hState
; Takes the address of: wLcdcShadow, wMode0B_State04_D400
; ================================================================================================================
Jump_007_5309:
    ; No: the picture stays.
    ld a, [wMode06_State0A_D8DF]                  ; $5309
    bit 1, a                                      ; $530C
    jr z, jr_007_531a                             ; $530E

jr_007_5310:
    ld hl, wLcdcShadow                            ; $5310
    res 2, [hl]                                   ; $5313
    ld a, $05                                     ; $5315
    ldh [hState], a                               ; $5317
    ret                                           ; $5319


    ; Print?
jr_007_531a:
    ld a, [wMode06_State0A_D8DF]                  ; $531A
    bit 3, a                                      ; $531D
    jr z, jr_007_5348                             ; $531F

    ; The picture kept in two free places.
    ld de, $c000                                  ; $5321
    ld hl, wMode0B_State04_D400                   ; $5324
    ld bc, $0200                                  ; $5327
    call Copy_DEtoHL                              ; $532A
    ld de, $c200                                  ; $532D
    ld hl, $ce00                                  ; $5330
    ld bc, $0200                                  ; $5333
    call Copy_DEtoHL                              ; $5336

    ; The print screen, which comes back to state $0B.
    ld b, MODE_STRAWBERRY_CHANNEL                 ; $5339
    ld c, $0b                                     ; $533B
    call Mode_SaveReturnD93D                      ; $533D
    ld b, MODE_PRINTING                           ; $5340
    ld c, $14                                     ; $5342
    call Fade_GoToB                               ; $5344
    ret                                           ; $5347


jr_007_5348:
    ret                                           ; $5348



; ================================================================================================================
; Mode11_State0D
; The album is full: the tile toggle, the LCD, the music; photo 1 in frame $24 with question 1 (erase it?); a fade
; in to state $0E.
; -- cross-references, generated from the code --
; Calls: Fade_GoTo, Far_Call, Far_CallKeepA, FrameRec_LoadDefault, Lcd_Off, Lcd_SetupInline, Oam_ClearShadow,
;     Serial_SetFarCallback (+ 1 more)
; Writes: wSndMusicReq
; Listed in: Mode11_StateTable
; ================================================================================================================
; C: handler of state $0D of mode $11 (word 13 of Mode11_StateTable)
Mode11_State0D::
    ; Screen off, objects and scripts cleared.
    di                                            ; $5349
    call Lcd_Off                                  ; $534A
    call Oam_ClearShadow                          ; $534D
    ld b, BANK(Objects_ClearAll)                  ; $5350
    ld hl, Objects_ClearAll                       ; $5352
    call Far_Call                                 ; $5355
    ld b, BANK(ScriptSlots_Clear)                 ; $5358
    ld hl, ScriptSlots_Clear                      ; $535A
    call Far_Call                                 ; $535D

    ; The callbacks, the LCD and the music.
    call Stat_SetTileToggleAt4F                   ; $5360
    call Serial_SetFarCallback                    ; $5363

    dwb Frame_UpdateAll

    call Lcd_SetupInline                          ; $5369

    db $87, $e4, $d0, $e4, $10, $10, $00, $00, $ff, $40, $03

    push af                                       ; $5377
    ld a, MUSIC_TAKE_PHOTOS_02_0D                 ; $5378
    ld [wSndMusicReq], a                          ; $537A

    ; Photo 1 on the screen.
    pop af                                        ; $537D
    ld a, $01                                     ; $537E
    ld b, BANK(Photo_FindSlotA)                   ; $5380
    ld hl, Photo_FindSlotA                        ; $5382
    call Far_CallKeepA                            ; $5385
    ld b, BANK(Photo_LoadToVram)                  ; $5388
    ld hl, Photo_LoadToVram                       ; $538A
    call Far_CallKeepA                            ; $538D

    ; Its frame and the question.
    ld a, $24                                     ; $5390
    call FrameRec_LoadDefault                     ; $5392
    ld a, $01                                     ; $5395
    ld b, BANK(KeyPrompt_LoadSounds)              ; $5397
    ld hl, KeyPrompt_LoadSounds                   ; $5399
    call Far_CallKeepA                            ; $539C

    ; The fade in.
    ld b, MODE_STRAWBERRY_CHANNEL                 ; $539F
    ld c, $0e                                     ; $53A1
    call Fade_GoTo                                ; $53A3
    ei                                            ; $53A6
    ret                                           ; $53A7



; ================================================================================================================
; Mode11_State0E
; The answer: yes (bit 0) erases photo 1 (`Photo_RemoveFromVector`, `Sram_StoreVector`, `Sram_WritePhotoInfo`, the
; erased counter + 1) and returns to the question (state $0A); no (bit 1) 8 x 8 sprites, state $0A.
; -- cross-references, generated from the code --
; Calls: Fade_GoToB, Far_Call, Far_CallKeepA, Serial_SetFarCallback
; Reads: wMode06_State0A_D8DF
; Takes the address of: wLcdcShadow, wMode06_State0A_D896
; Listed in: Mode11_StateTable
; ================================================================================================================
; C: handler of state $0E of mode $11 (word 14 of Mode11_StateTable)
Mode11_State0E::
    ld a, [wMode06_State0A_D8DF]                  ; $53A8

    ; Yes: photo 1 erased (out of the vector, the vector and its info stored, one more erased); state $0A.
    bit 0, a                                      ; $53AB
    jr z, jr_007_53f9                             ; $53AD

    push hl                                       ; $53AF
    ld hl, wMode06_State0A_D896                   ; $53B0
    set 0, [hl]                                   ; $53B3
    pop hl                                        ; $53B5
    ld a, $01                                     ; $53B6
    ld b, BANK(Photo_FindSlotA)                   ; $53B8
    ld hl, Photo_FindSlotA                        ; $53BA
    call Far_CallKeepA                            ; $53BD
    jr c, jr_007_53e4                             ; $53C0

    push af                                       ; $53C2
    ld b, BANK(Photo_RemoveFromVector)            ; $53C3
    ld hl, Photo_RemoveFromVector                 ; $53C5
    call Far_CallKeepA                            ; $53C8
    ld b, BANK(Sram_StoreVector)                  ; $53CB
    ld hl, Sram_StoreVector                       ; $53CD
    call Far_Call                                 ; $53D0
    pop af                                        ; $53D3
    ld b, BANK(Sram_WritePhotoInfo)               ; $53D4
    ld hl, Sram_WritePhotoInfo                    ; $53D6
    call Far_CallKeepA                            ; $53D9
    ld b, BANK(Counters_AddErased)                ; $53DC
    ld hl, Counters_AddErased                     ; $53DE
    call Far_Call                                 ; $53E1

jr_007_53e4:
    push hl                                       ; $53E4
    ld hl, wMode06_State0A_D896                   ; $53E5
    res 0, [hl]                                   ; $53E8
    pop hl                                        ; $53EA
    call Serial_SetFarCallback                    ; $53EB

    dwb Frame_UpdateAll

    ld b, MODE_STRAWBERRY_CHANNEL                 ; $53F1
    ld c, $0a                                     ; $53F3
    call Fade_GoToB                               ; $53F5
    ret                                           ; $53F8


jr_007_53f9:
    ld a, [wMode06_State0A_D8DF]                  ; $53F9

    ; No: the window off, state $0A.
    bit 1, a                                      ; $53FC
    jr z, jr_007_5413                             ; $53FE

    ld hl, wLcdcShadow                            ; $5400
    res 2, [hl]                                   ; $5403
    call Serial_SetFarCallback                    ; $5405

    dwb Frame_UpdateAll

    ld b, MODE_STRAWBERRY_CHANNEL                 ; $540B
    ld c, $0a                                     ; $540D
    call Fade_GoToB                               ; $540F
    ret                                           ; $5412


jr_007_5413:
    ret                                           ; $5413



; ================================================================================================================
; Mode11_StrawberryChannel
; ModeTable entry $11: BGB screens 11:07 (photo story) and 11:0C (paused: print / keep / cancel).
; -- cross-references, generated from the code --
; Calls: JumpTable_ByA
; Reads: hState
; Listed in: ModeTable
; ================================================================================================================
; C: ModeTable entry $11: BGB screens 11:07 (photo story) and 11:0C (paused: print / keep / cancel)
Mode11_StrawberryChannel::
    ldh a, [hState]                               ; $5414
    ld hl, Mode11_StateTable                      ; $5416
    call JumpTable_ByA                            ; $5419
    jp Far_Return                                 ; $541C



; ================================================================================================================
; Mode11_StateTable
; -- cross-references, generated from the code --
; Data: 30 bytes
; Address taken by: Mode11_StrawberryChannel
; ================================================================================================================
; C: state table of mode $11, read by $0189 with hFF8E
Mode11_StateTable::
    dw Mode11_State00
    dw Mode11_State01
    dw Mode11_State02
    dw Mode11_State03
    dw Mode11_State04
    dw Mode11_State05
    dw Mode11_State01
    dw Mode11_State07
    dw Mode11_State08
    dw Mode11_State09
    dw Mode11_State0A
    dw Mode11_State0B
    dw Mode11_State0C
    dw Mode11_State0D
    dw Mode11_State0E


; ================================================================================================================
; StrawberryCh_FrameCallbackA
; 00:1AC5, then the keys unless $D8E0 or $D8D4 is set (A, ...); mode $11 state $02.
; -- cross-references, generated from the code --
; Calls: Far_Call, Serial_SetFarCallback
; Reads: wFadeRunning, wKeysNew, wObjResult
; Writes: hState, wSndSfx1, wStrawberryCh_DotTick_D92C
; Listed in: Mode11_State01, Mode11_State04, Mode11_State05
; ================================================================================================================
; C: 00:1AC5, then the keys unless $D8E0 or $D8D4 is set (A, ...); mode $11 state $02; runs on its screen (11:02) in
; the core replays (trace/entry_modes_kitty.csv); code read
StrawberryCh_FrameCallbackA::
    ; The objects and the scripts.
    ld b, $00                                     ; $543D
    ld hl, Frame_UpdateAll                        ; $543F
    call Far_Call                                 ; $5442

    ; Nothing during a choice or a fade.
    ld a, [wObjResult]                            ; $5445
    and a                                         ; $5448
    jp nz, Jump_007_5566                          ; $5449

    ld a, [wFadeRunning]                          ; $544C
    and a                                         ; $544F
    jp nz, Jump_007_5566                          ; $5450

    ; A: a sound, the dots start.
    ld a, [wKeysNew]                              ; $5453
    bit PADB_A, a                                 ; $5456
    jp z, Jump_007_5474                           ; $5458

    push af                                       ; $545B
    ld a, SFX1_38                                 ; $545C
    ld [wSndSfx1], a                              ; $545E
    pop af                                        ; $5461
    ld a, $ff                                     ; $5462
    ld [wStrawberryCh_DotTick_D92C], a            ; $5464

    ; The other callback, then state 9.
    call Serial_SetFarCallback                    ; $5467

    dwb Frame_UpdateAll

    ld a, $09                                     ; $546D
    ldh [hState], a                               ; $546F
    jp Far_Return                                 ; $5471



; ================================================================================================================
; Jump_007_5474
; -- cross-references, generated from the code --
; Jumped to from: StrawberryCh_FrameCallbackA
; ================================================================================================================
Jump_007_5474:
    jp Jump_007_54f9                              ; $5474



; ================================================================================================================
; StrawberryCh_LockedCallback
; Frame callback of a channel the Kitts do not pay for (StrawberryCh_CheckAfford sets carry; mode $11 states $03 /
; $08): A shows the notice (StrawberryCh_LockedNoticeCallback); BGB with 0 Kitts: the snow screen.
; -- cross-references, generated from the code --
; Calls: Far_Call, Serial_SetFarCallback
; Reads: wFadeRunning, wKeysNew, wObjResult
; Writes: wObjResult, wSndSfx1
; Listed in: Mode11_State01, Mode11_State04, StrawberryCh_LockedNoticeCallback
; ================================================================================================================
; C: frame callback of a channel the Kitts do not pay for (StrawberryCh_CheckAfford sets carry; mode $11 states $03 /
; $08): A shows the notice (StrawberryCh_LockedNoticeCallback); BGB with 0 Kitts: the snow screen
StrawberryCh_LockedCallback::
    ; The objects and the scripts.
    ld b, $00                                     ; $5477
    ld hl, Frame_UpdateAll                        ; $5479
    call Far_Call                                 ; $547C

    ; Nothing during a choice or a fade.
    ld a, [wObjResult]                            ; $547F
    and a                                         ; $5482
    jp nz, Jump_007_5566                          ; $5483

    ld a, [wFadeRunning]                          ; $5486
    and a                                         ; $5489
    jp nz, Jump_007_5566                          ; $548A

    ; A: a sound.
    ld a, [wKeysNew]                              ; $548D
    bit PADB_A, a                                 ; $5490
    jp z, Jump_007_54b5                           ; $5492

    push af                                       ; $5495
    ld a, SFX1_0E                                 ; $5496
    ld [wSndSfx1], a                              ; $5498

    ; The notice with the price.
    pop af                                        ; $549B
    ld a, $ff                                     ; $549C
    ld [wObjResult], a                            ; $549E
    ld de, Script_01_524A_Mode11_StrawberryChannel_State08 + $1E6 ; $54A1
    ld b, BANK(ScriptSlots_Add)                   ; $54A4
    ld hl, ScriptSlots_Add                        ; $54A6
    call Far_Call                                 ; $54A9

    ; The notice's callback.
    call Serial_SetFarCallback                    ; $54AC

    dwb StrawberryCh_LockedNoticeCallback

    jp Far_Return                                 ; $54B2



; ================================================================================================================
; Jump_007_54b5
; -- cross-references, generated from the code --
; Jumped to from: StrawberryCh_LockedCallback
; ================================================================================================================
Jump_007_54b5:
    jp Jump_007_54f9                              ; $54B5



; ================================================================================================================
; StrawberryCh_LockedNoticeCallback
; Frame callback while the notice is shown ("this channel can be watched with 50 Kitts"): a key goes back to
; StrawberryCh_LockedCallback; BGB with 0 Kitts.
; -- cross-references, generated from the code --
; Calls: Far_Call, Serial_SetFarCallback
; Reads: wFadeRunning, wKeysNew, wObjResult
; Writes: wObjResult, wSndSfx1
; Listed in: StrawberryCh_LockedCallback
; ================================================================================================================
; C: frame callback while the notice is shown ("this channel can be watched with 50 Kitts"): a key goes back to
; StrawberryCh_LockedCallback; BGB with 0 Kitts
StrawberryCh_LockedNoticeCallback::
    ld b, $00                                     ; $54B8
    ld hl, Frame_UpdateAll                        ; $54BA
    call Far_Call                                 ; $54BD
    ld a, [wObjResult]                            ; $54C0
    and a                                         ; $54C3
    jp nz, Jump_007_5566                          ; $54C4

    ld a, [wFadeRunning]                          ; $54C7
    and a                                         ; $54CA
    jp nz, Jump_007_5566                          ; $54CB

    ; B: the notice closes (a script), the locked channel's callback again.
    ld a, [wKeysNew]                              ; $54CE
    bit PADB_B, a                                 ; $54D1
    jp z, Jump_007_54f6                           ; $54D3

    push af                                       ; $54D6
    ld a, SFX1_0F                                 ; $54D7
    ld [wSndSfx1], a                              ; $54D9
    pop af                                        ; $54DC
    ld a, $ff                                     ; $54DD
    ld [wObjResult], a                            ; $54DF
    ld de, Script_01_524A_Mode11_StrawberryChannel_State08 + $32 ; $54E2
    ld b, BANK(ScriptSlots_Add)                   ; $54E5
    ld hl, ScriptSlots_Add                        ; $54E7
    call Far_Call                                 ; $54EA
    call Serial_SetFarCallback                    ; $54ED

    dwb StrawberryCh_LockedCallback

    jp Far_Return                                 ; $54F3



; ================================================================================================================
; Jump_007_54f6
; -- cross-references, generated from the code --
; Jumped to from: StrawberryCh_LockedNoticeCallback
; ================================================================================================================
Jump_007_54f6:
    jp Jump_007_54f9                              ; $54F6



; ================================================================================================================
; Jump_007_54f9
; -- cross-references, generated from the code --
; Jumped to from: Jump_007_5474, Jump_007_54b5, Jump_007_54f6
; Calls: Fade_GoToB, Serial_SetFarCallback
; Reads: wKeysNew, wStrawberryCh_LockedNoticeCallback_D92A
; Writes: hState, wSndSfx1, wStrawberryCh_LockedNoticeCallback_D92A
; ================================================================================================================
Jump_007_54f9:
    ld a, [wKeysNew]                              ; $54F9
    bit PADB_B, a                                 ; $54FC
    jr z, jr_007_5517                             ; $54FE

    push af                                       ; $5500
    ld a, SFX1_01                                 ; $5501
    ld [wSndSfx1], a                              ; $5503
    pop af                                        ; $5506
    call Serial_SetFarCallback                    ; $5507

    dwb Frame_UpdateAll

    ld b, MODE_PLAY_MENU                          ; $550D
    ld c, $00                                     ; $550F
    call Fade_GoToB                               ; $5511
    jp Far_Return                                 ; $5514


jr_007_5517:
    ld a, [wKeysNew]                              ; $5517

    ; Left / Right: another channel (state 4), the notice's counter stepped.
    bit PADB_LEFT, a                              ; $551A
    jr z, jr_007_553f                             ; $551C

    push af                                       ; $551E
    ld a, SFX1_03                                 ; $551F
    ld [wSndSfx1], a                              ; $5521
    pop af                                        ; $5524
    call Serial_SetFarCallback                    ; $5525

    dwb Frame_UpdateAll

    ld a, [wStrawberryCh_LockedNoticeCallback_D92A] ; $552B
    dec a                                         ; $552E
    cp $ff                                        ; $552F
    jr nz, jr_007_5535                            ; $5531

    ld a, $06                                     ; $5533

jr_007_5535:
    ld [wStrawberryCh_LockedNoticeCallback_D92A], a ; $5535
    ld a, $04                                     ; $5538
    ldh [hState], a                               ; $553A
    jp Far_Return                                 ; $553C


jr_007_553f:
    ld a, [wKeysNew]                              ; $553F
    bit PADB_RIGHT, a                             ; $5542
    jr z, jr_007_5566                             ; $5544

    push af                                       ; $5546
    ld a, SFX1_03                                 ; $5547
    ld [wSndSfx1], a                              ; $5549
    pop af                                        ; $554C
    call Serial_SetFarCallback                    ; $554D

    dwb Frame_UpdateAll

    ld a, [wStrawberryCh_LockedNoticeCallback_D92A] ; $5553
    inc a                                         ; $5556
    cp $07                                        ; $5557
    jr nz, jr_007_555c                            ; $5559

    xor a                                         ; $555B

jr_007_555c:
    ld [wStrawberryCh_LockedNoticeCallback_D92A], a ; $555C
    ld a, $04                                     ; $555F
    ldh [hState], a                               ; $5561
    jp Far_Return                                 ; $5563



; ================================================================================================================
; Jump_007_5566
; -- cross-references, generated from the code --
; Jumped to from: StrawberryCh_FrameCallbackA, StrawberryCh_LockedCallback, StrawberryCh_LockedNoticeCallback
; ================================================================================================================
Jump_007_5566:
jr_007_5566:
    jp Far_Return                                 ; $5566



; ================================================================================================================
; Puzzle15_ResetBoard
; The 16 cells $D960-$D96F = 0, 1, ... 15 (solved).
; -- cross-references, generated from the code --
; Takes the address of: wPuzzleBoard
; Address taken by: Mode0F_State00
; ================================================================================================================
; C: the 16 cells $D960-$D96F = 0, 1, ... 15 (solved)
Puzzle15_ResetBoard::
    ld hl, wPuzzleBoard                           ; $5569
    xor a                                         ; $556C

jr_007_556d:
    ld [hl+], a                                   ; $556D
    inc a                                         ; $556E
    cp $10                                        ; $556F
    jr nz, jr_007_556d                            ; $5571

    jp Far_Return                                 ; $5573



; ================================================================================================================
; Puzzle15_IsSolved
; Z when $D960-$D96F hold 0 ... 15 in order.
; -- cross-references, generated from the code --
; Takes the address of: wPuzzleBoard
; Address taken by: Puzzle15_FrameCallback2
; ================================================================================================================
; C: Z when $D960-$D96F hold 0 ... 15 in order
Puzzle15_IsSolved::
    ld hl, wPuzzleBoard                           ; $5576
    xor a                                         ; $5579

jr_007_557a:
    cp [hl]                                       ; $557A
    jr nz, jr_007_5583                            ; $557B

    inc hl                                        ; $557D
    inc a                                         ; $557E
    cp $10                                        ; $557F
    jr nz, jr_007_557a                            ; $5581

jr_007_5583:
    jp Far_ReturnSramBank                         ; $5583



; ================================================================================================================
; Puzzle15_SavePos
; $D972-$D973 = $D970-$D971 (x, y of the empty cell).
; -- cross-references, generated from the code --
; Reads: wPuzzleEmptyX, wPuzzleEmptyY
; Writes: wPuzzle15_SavePos_D972, wPuzzle15_SavePos_D973
; Address taken by: Jump_002_5115, Jump_002_5138, Jump_002_515a, Jump_002_517d
; ================================================================================================================
; C: $D972-$D973 = $D970-$D971 (x, y of the empty cell)
Puzzle15_SavePos::
    ld a, [wPuzzleEmptyX]                         ; $5586
    ld [wPuzzle15_SavePos_D972], a                ; $5589
    ld a, [wPuzzleEmptyY]                         ; $558C
    ld [wPuzzle15_SavePos_D973], a                ; $558F
    jp Far_Return                                 ; $5592



; ================================================================================================================
; Puzzle15_CellAddr
; HL = $D960 + x + 4 y of $D970-$D971.
; -- cross-references, generated from the code --
; Reads: wPuzzleEmptyX, wPuzzleEmptyY
; Takes the address of: wPuzzleBoard
; Address taken by: Puzzle15_DrawCell, Puzzle15_ObjArrived
; ================================================================================================================
; C: HL = $D960 + x + 4 y of $D970-$D971
Puzzle15_CellAddr::
    ld a, [wPuzzleEmptyX]                         ; $5595
    ld c, a                                       ; $5598
    ld a, [wPuzzleEmptyY]                         ; $5599
    sla a                                         ; $559C
    sla a                                         ; $559E
    add c                                         ; $55A0
    ld c, a                                       ; $55A1
    ld b, $00                                     ; $55A2
    ld hl, wPuzzleBoard                           ; $55A4
    add hl, bc                                    ; $55A7
    jp Far_Return                                 ; $55A8



; ================================================================================================================
; Puzzle15_CellAddrPrev
; HL = $D960 + x + 4 y of $D972-$D973.
; -- cross-references, generated from the code --
; Reads: wPuzzle15_SavePos_D972, wPuzzle15_SavePos_D973
; Takes the address of: wPuzzleBoard
; Address taken by: Puzzle15_ObjArrived, Puzzle15_ScriptSetMapPtrPrev
; ================================================================================================================
; C: HL = $D960 + x + 4 y of $D972-$D973
Puzzle15_CellAddrPrev::
    ld a, [wPuzzle15_SavePos_D972]                ; $55AB
    ld c, a                                       ; $55AE
    ld a, [wPuzzle15_SavePos_D973]                ; $55AF
    sla a                                         ; $55B2
    sla a                                         ; $55B4
    add c                                         ; $55B6
    ld c, a                                       ; $55B7
    ld b, $00                                     ; $55B8
    ld hl, wPuzzleBoard                           ; $55BA
    add hl, bc                                    ; $55BD
    jp Far_Return                                 ; $55BE



; ================================================================================================================
; Puzzle15_DrawCell
; The piece of the cell at the cursor (value x 32 into 07:55FB) drawn into the map.
; -- cross-references, generated from the code --
; Calls: Far_Call, Vram_CopyHBlankFar
; Address taken by: Puzzle15_ObjDrawCell
; ================================================================================================================
; C: the piece of the cell at the cursor (value x 32 into 07:55FB) drawn into the map; runs on its screen (0F:05) in
; the core replays (trace/entry_modes_kitty.csv); code read
Puzzle15_DrawCell::
    ; The piece in the cell, 32 bytes of pointers.
    ld b, BANK(Puzzle15_CellAddr)                 ; $55C1
    ld hl, Puzzle15_CellAddr                      ; $55C3
    call Far_Call                                 ; $55C6
    ld a, [hl]                                    ; $55C9
    ld c, a                                       ; $55CA
    ld b, $00                                     ; $55CB
    swap c                                        ; $55CD
    sla c                                         ; $55CF
    rl b                                          ; $55D1
    ld hl, Puzzle15_DrawCell_Tbl55FB              ; $55D3
    add hl, bc                                    ; $55D6
    ld e, l                                       ; $55D7
    ld d, h                                       ; $55D8
    ld hl, $8700                                  ; $55D9
    ld c, $10                                     ; $55DC

    ; Its 16 tiles, to $8700.
jr_007_55de:
    push bc                                       ; $55DE
    push hl                                       ; $55DF
    ld l, e                                       ; $55E0
    ld h, d                                       ; $55E1
    ld a, [hl+]                                   ; $55E2
    ld c, a                                       ; $55E3
    ld a, [hl+]                                   ; $55E4
    ld b, a                                       ; $55E5
    ld e, l                                       ; $55E6
    ld d, h                                       ; $55E7
    pop hl                                        ; $55E8
    push de                                       ; $55E9
    ld e, c                                       ; $55EA
    ld d, b                                       ; $55EB
    ld bc, $0010                                  ; $55EC
    xor a                                         ; $55EF
    call Vram_CopyHBlankFar                       ; $55F0
    pop de                                        ; $55F3
    pop bc                                        ; $55F4
    dec c                                         ; $55F5
    jr nz, jr_007_55de                            ; $55F6

    jp Far_Return                                 ; $55F8



; ================================================================================================================
; Puzzle15_DrawCell_Tbl55FB
; -- cross-references, generated from the code --
; Data: binary (480 bytes, INCBIN)
; Address taken by: Puzzle15_DrawCell
; ================================================================================================================
; C: named by the code of Puzzle15_DrawCell (07:55D3); read in the runs by Puzzle15_DrawCell; first read on the screen
; Mode0F_FifteenPuzzle_State05 (trace/read_screens_kitty*.npz)
Puzzle15_DrawCell_Tbl55FB::
    INCBIN "data/bank_07/Puzzle15_DrawCell_Tbl55FB.bin" ; $55FB, 480 bytes

; ================================================================================================================
; Leftover_07_57DB
; -- cross-references, generated from the code --
; Data: 32 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: 32 bytes (07:57DB-57FA) that no run reads or executes and that no code names
Leftover_07_57DB::
    db $c0, $cb, $c0, $cc, $d0, $cb, $d0, $cc, $e0, $cb, $e0, $cc, $f0, $cb, $f0, $cc
    db $c0, $cd, $00, $cf, $d0, $cd, $10, $cf, $e0, $cd, $30, $cf, $f0, $cd, $80, $cf


; ================================================================================================================
; Puzzle15_PosRecord_Tbl57FB
; -- cross-references, generated from the code --
; Data: 32 bytes
; Address taken by: Puzzle15_PosRecord
; ================================================================================================================
; C: named by the code of Puzzle15_PosRecord (07:582E); read in the runs by Puzzle15_PosRecord; first read on the
; screen Mode0F_FifteenPuzzle_State05 (trace/read_screens_kitty*.npz)
Puzzle15_PosRecord_Tbl57FB::
    db $f0, $48, $f8, $48, $f8, $48, $04, $49, $0c, $49, $e0, $48, $e0, $48, $18, $49
    db $0c, $49, $e0, $48, $e0, $48, $18, $49, $24, $49, $2c, $49, $2c, $49, $38, $49


; ================================================================================================================
; Puzzle15_PosRecord
; HL = 07:57FB + 2 x + 8 y of $D970-$D971.
; -- cross-references, generated from the code --
; Reads: wPuzzleEmptyX, wPuzzleEmptyY
; Writes: hCopyReqSrcDstCnt, hObject_RunAll_FFD0
; Address taken by: Puzzle15_ObjTick
; ================================================================================================================
; C: HL = 07:57FB + 2 x + 8 y of $D970-$D971
Puzzle15_PosRecord::
    ; The record of the empty cell.
    ld a, [wPuzzleEmptyX]                         ; $581B
    ld c, a                                       ; $581E
    ld a, [wPuzzleEmptyY]                         ; $581F
    sla c                                         ; $5822
    sla a                                         ; $5824
    sla a                                         ; $5826
    sla a                                         ; $5828
    add c                                         ; $582A
    ld c, a                                       ; $582B
    ld b, $00                                     ; $582C
    ld hl, Puzzle15_PosRecord_Tbl57FB             ; $582E
    add hl, bc                                    ; $5831

    ; The first byte, then the second one.
    ld a, [hl+]                                   ; $5832
    ldh [hCopyReqSrcDstCnt + $4], a               ; $5833
    ld a, [hl+]                                   ; $5835
    ldh [hObject_RunAll_FFD0], a                  ; $5836
    jp Far_Return                                 ; $5838



; ================================================================================================================
; Puzzle15_ScreenPosAddrPrev_Tbl583B
; -- cross-references, generated from the code --
; Data: 32 bytes
; Address taken by: Puzzle15_ScreenPosAddrPrev
; ================================================================================================================
; C: named by the code of Puzzle15_ScreenPosAddrPrev (07:5877); read in the runs by Puzzle15_CursorToCell; first read
; on the screen Mode0F_FifteenPuzzle_State05 (trace/read_screens_kitty*.npz)
Puzzle15_ScreenPosAddrPrev_Tbl583B::
    db $20, $18, $40, $18, $60, $18, $80, $18, $20, $38, $40, $38, $60, $38, $80, $38
    db $20, $58, $40, $58, $60, $58, $80, $58, $20, $78, $40, $78, $60, $78, $80, $78


; ================================================================================================================
; Puzzle15_ScreenPosAddr
; HL = 07:583B + 2 x + 8 y of $D970-$D971.
; -- cross-references, generated from the code --
; Reads: wPuzzleEmptyX, wPuzzleEmptyY
; Address taken by: Puzzle15_CursorToCell
; ================================================================================================================
; C: HL = 07:583B + 2 x + 8 y of $D970-$D971
Puzzle15_ScreenPosAddr::
    ld a, [wPuzzleEmptyX]                         ; $585B
    ld c, a                                       ; $585E
    ld a, [wPuzzleEmptyY]                         ; $585F
    jr jr_007_586b                                ; $5862


; ================================================================================================================
; Puzzle15_ScreenPosAddrPrev
; The same of $D972-$D973.
; -- cross-references, generated from the code --
; Reads: wPuzzle15_SavePos_D972, wPuzzle15_SavePos_D973
; Address taken by: Puzzle15_ScreenPosPrev
; ================================================================================================================
; C: the same of $D972-$D973
Puzzle15_ScreenPosAddrPrev::
    ; The record of the cell it was in.
    ld a, [wPuzzle15_SavePos_D972]                ; $5864
    ld c, a                                       ; $5867
    ld a, [wPuzzle15_SavePos_D973]                ; $5868

jr_007_586b:
    sla c                                         ; $586B
    sla a                                         ; $586D
    sla a                                         ; $586F
    sla a                                         ; $5871
    add c                                         ; $5873
    ld c, a                                       ; $5874
    ld b, $00                                     ; $5875
    ld hl, Puzzle15_ScreenPosAddrPrev_Tbl583B     ; $5877
    add hl, bc                                    ; $587A
    jp Far_Return                                 ; $587B



; ================================================================================================================
; Puzzle15_CursorToCell
; HFFD2 / hFFD4 (object position) from Puzzle15_ScreenPosAddr.
; -- cross-references, generated from the code --
; Calls: Far_Call
; Writes: hKittHost_YesNoCursor_FFD2, hStamp_ObjSlideIn_FFD4
; Address taken by: Jump_002_5115, Jump_002_5138, Jump_002_515a, Jump_002_517d, Puzzle15_ObjToCell
; ================================================================================================================
; C: hFFD2 / hFFD4 (object position) from Puzzle15_ScreenPosAddr
Puzzle15_CursorToCell::
    ld b, BANK(Puzzle15_ScreenPosAddr)            ; $587E
    ld hl, Puzzle15_ScreenPosAddr                 ; $5880
    call Far_Call                                 ; $5883
    jr jr_007_5890                                ; $5886

    db $06, $07, $21, $64, $58, $cd, $5b, $01

jr_007_5890:
    ld a, [hl+]                                   ; $5890
    ldh [hKittHost_YesNoCursor_FFD2], a           ; $5891
    ld a, [hl+]                                   ; $5893
    ldh [hStamp_ObjSlideIn_FFD4], a               ; $5894
    jp Far_Return                                 ; $5896


    db $06, $07, $21, $5b, $58, $cd, $5b, $01, $18, $08


; ================================================================================================================
; Puzzle15_ScreenPosPrev
; BC from Puzzle15_ScreenPosAddrPrev.
; -- cross-references, generated from the code --
; Calls: Far_Call
; Address taken by: Puzzle15_ObjArrived
; ================================================================================================================
; C: BC from Puzzle15_ScreenPosAddrPrev
Puzzle15_ScreenPosPrev::
    ld b, BANK(Puzzle15_ScreenPosAddrPrev)        ; $58A3
    ld hl, Puzzle15_ScreenPosAddrPrev             ; $58A5
    call Far_Call                                 ; $58A8
    ld a, [hl+]                                   ; $58AB
    ld c, a                                       ; $58AC
    ld b, [hl]                                    ; $58AD
    jp Far_Return                                 ; $58AE



; ================================================================================================================
; Puzzle15_MapAddrPrev_Tbl58B1
; -- cross-references, generated from the code --
; Data: 32 bytes
; Shown on: mode $0F state $01
; Address taken by: Puzzle15_DrawBoard, Puzzle15_EmptyCellMapAddr, Puzzle15_MapAddrPrev
; ================================================================================================================
; C: named by the code of Puzzle15_MapAddrPrev, Puzzle15_DrawBoard, Puzzle15_EmptyCellMapAddr (07:58ED 07:5957
; 07:5982); read in the runs by Puzzle15_SetMapPtrPrev; first read on the screen Mode0F_FifteenPuzzle_State05
; (trace/read_screens_kitty*.npz)
Puzzle15_MapAddrPrev_Tbl58B1::
    db $22, $00, $26, $00, $2a, $00, $2e, $00, $a2, $00, $a6, $00, $aa, $00, $ae, $00
    db $22, $01, $26, $01, $2a, $01, $2e, $01, $a2, $01, $a6, $01, $aa, $01, $ae, $01


; ================================================================================================================
; Puzzle15_MapAddr
; HL = 07:58B1 + 2 x + 8 y of $D970-$D971.
; -- cross-references, generated from the code --
; Reads: wPuzzleEmptyX, wPuzzleEmptyY
; Address taken by: Puzzle15_SetMapPtr
; ================================================================================================================
; C: HL = 07:58B1 + 2 x + 8 y of $D970-$D971
Puzzle15_MapAddr::
    ld a, [wPuzzleEmptyX]                         ; $58D1
    ld c, a                                       ; $58D4
    ld a, [wPuzzleEmptyY]                         ; $58D5
    jr jr_007_58e1                                ; $58D8


; ================================================================================================================
; Puzzle15_MapAddrPrev
; The same of $D972-$D973.
; -- cross-references, generated from the code --
; Reads: wPuzzle15_SavePos_D972, wPuzzle15_SavePos_D973
; Address taken by: Puzzle15_SetMapPtrPrev
; ================================================================================================================
; C: the same of $D972-$D973
Puzzle15_MapAddrPrev::
    ; The record of the cell it was in.
    ld a, [wPuzzle15_SavePos_D972]                ; $58DA
    ld c, a                                       ; $58DD
    ld a, [wPuzzle15_SavePos_D973]                ; $58DE

jr_007_58e1:
    sla c                                         ; $58E1
    sla a                                         ; $58E3
    sla a                                         ; $58E5
    sla a                                         ; $58E7
    add c                                         ; $58E9
    ld c, a                                       ; $58EA
    ld b, $00                                     ; $58EB
    ld hl, Puzzle15_MapAddrPrev_Tbl58B1           ; $58ED
    add hl, bc                                    ; $58F0
    jp Far_Return                                 ; $58F1



; ================================================================================================================
; Puzzle15_SetMapPtr
; HFFE3-hFFE4 from Puzzle15_MapAddr.
; -- cross-references, generated from the code --
; Calls: Far_Call
; Address taken by: Puzzle15_ScriptSetMapPtr
; ================================================================================================================
; C: hFFE3-hFFE4 from Puzzle15_MapAddr
Puzzle15_SetMapPtr::
    ld b, BANK(Puzzle15_MapAddr)                  ; $58F4
    ld hl, Puzzle15_MapAddr                       ; $58F6
    call Far_Call                                 ; $58F9
    jr jr_007_5906                                ; $58FC


; ================================================================================================================
; Puzzle15_SetMapPtrPrev
; HFFE3-hFFE4 from Puzzle15_MapAddrPrev.
; -- cross-references, generated from the code --
; Calls: Far_Call
; Writes: hScriptCmd_AddE3_B_FFE4, hScriptCmd_AddE3_FFE3
; Address taken by: Puzzle15_ScriptSetMapPtrPrev
; ================================================================================================================
; C: hFFE3-hFFE4 from Puzzle15_MapAddrPrev
Puzzle15_SetMapPtrPrev::
    ld b, BANK(Puzzle15_MapAddrPrev)              ; $58FE
    ld hl, Puzzle15_MapAddrPrev                   ; $5900
    call Far_Call                                 ; $5903

jr_007_5906:
    ld a, [hl+]                                   ; $5906
    ldh [hScriptCmd_AddE3_FFE3], a                ; $5907
    ld a, [hl]                                    ; $5909
    ldh [hScriptCmd_AddE3_B_FFE4], a              ; $590A
    jp Far_Return                                 ; $590C


    db $06, $07, $21, $d1, $58, $cd, $5b, $01, $18, $08, $06, $07, $21, $da, $58, $cd
    db $5b, $01, $2a, $4f, $46, $c3, $73, $01


; ================================================================================================================
; Puzzle15_CopyPiece
; 4 rows of 4 bytes from bank $26 at DE into the map at HL (rows $20 apart).
; -- cross-references, generated from the code --
; Called by: Puzzle15_DrawBoard, Puzzle15_EmptyCellMapAddr
; Calls: Copy_FarDEtoHL
; ================================================================================================================
; C: 4 rows of 4 bytes from bank $26 at DE into the map at HL (rows $20 apart)
Puzzle15_CopyPiece::
    ld c, $04                                     ; $5927

jr_007_5929:
    push bc                                       ; $5929
    ld bc, $0004                                  ; $592A
    ld a, $26                                     ; $592D
    call Copy_FarDEtoHL                           ; $592F
    ld bc, $001c                                  ; $5932
    add hl, bc                                    ; $5935
    pop bc                                        ; $5936
    dec c                                         ; $5937
    jr nz, jr_007_5929                            ; $5938

    ret                                           ; $593A



; ================================================================================================================
; Puzzle15_DrawBoard
; The tiles of each cell value (7C20 + 32 x value) for the 16 cells of $D960.
; -- cross-references, generated from the code --
; Calls: Puzzle15_CopyPiece
; Takes the address of: wPuzzleBoard
; Address taken by: Mode0F_State01
; ================================================================================================================
; C: the tiles of each cell value (7C20 + 32 x value) for the 16 cells of $D960
Puzzle15_DrawBoard::
    ; The 16 cells.
    ld hl, wPuzzleBoard                           ; $593B
    xor a                                         ; $593E

    ; The tiles of the piece in the cell, then the cell's place on the map.
jr_007_593f:
    push af                                       ; $593F
    ld a, [hl+]                                   ; $5940
    push hl                                       ; $5941
    swap a                                        ; $5942
    ld c, a                                       ; $5944
    ld b, $00                                     ; $5945
    ld hl, $7c20                                  ; $5947
    add hl, bc                                    ; $594A
    add hl, bc                                    ; $594B
    ld e, l                                       ; $594C
    ld d, h                                       ; $594D
    pop hl                                        ; $594E
    pop af                                        ; $594F
    push af                                       ; $5950
    push hl                                       ; $5951
    sla a                                         ; $5952
    ld c, a                                       ; $5954
    ld b, $00                                     ; $5955
    ld hl, Puzzle15_MapAddrPrev_Tbl58B1           ; $5957
    add hl, bc                                    ; $595A
    ld a, [hl+]                                   ; $595B
    ld h, [hl]                                    ; $595C
    ld l, a                                       ; $595D
    ld bc, $9800                                  ; $595E
    add hl, bc                                    ; $5961
    call Puzzle15_CopyPiece                       ; $5962

    ; The next cell.
    pop hl                                        ; $5965
    pop af                                        ; $5966
    inc a                                         ; $5967
    cp $10                                        ; $5968
    jr nz, jr_007_593f                            ; $596A

    jp Far_Return                                 ; $596C



; ================================================================================================================
; Puzzle15_EmptyCellMapAddr
; The map address of the empty cell from 07:58B1 by $D970-$D971.
; -- cross-references, generated from the code --
; Calls: Puzzle15_CopyPiece
; Reads: wPuzzleEmptyX, wPuzzleEmptyY
; Address taken by: Mode0F_State01
; ================================================================================================================
; C: the map address of the empty cell from 07:58B1 by $D970-$D971; runs on its screen (0F:01) in the core replays
; (trace/entry_modes_kitty.csv); code read
Puzzle15_EmptyCellMapAddr::
    ; The place of the empty cell on the map.
    ld a, [wPuzzleEmptyY]                         ; $596F
    sla a                                         ; $5972
    sla a                                         ; $5974
    sla a                                         ; $5976
    ld c, a                                       ; $5978
    ld a, [wPuzzleEmptyX]                         ; $5979
    sla a                                         ; $597C
    add c                                         ; $597E
    ld c, a                                       ; $597F
    ld b, $00                                     ; $5980
    ld hl, Puzzle15_MapAddrPrev_Tbl58B1           ; $5982
    add hl, bc                                    ; $5985
    ld a, [hl+]                                   ; $5986
    ld h, [hl]                                    ; $5987
    ld l, a                                       ; $5988
    ld bc, $9800                                  ; $5989
    add hl, bc                                    ; $598C

    ; The blank piece.
    ld de, $7e20                                  ; $598D
    call Puzzle15_CopyPiece                       ; $5990
    jp Far_Return                                 ; $5993



; ================================================================================================================
; Puzzle15_ScriptedKey
; The next key of the shuffle script 07:59AF + 16 x A + [$D979] written into $D8D9 (new keys), $D979 + 1: the
; board is shuffled by played moves.
; -- cross-references, generated from the code --
; Reads: wPuzzle15_ScriptedKey_D979
; Writes: wKeysNew
; Takes the address of: wPuzzle15_ScriptedKey_D979
; Address taken by: Puzzle15_ShuffleScriptedKey
; ================================================================================================================
; C: the next key of the shuffle script 07:59AF + 16 x A + [$D979] written into $D8D9 (new keys), $D979 + 1: the board
; is shuffled by played moves
Puzzle15_ScriptedKey::
    ; The key at this step, as if the player had pressed it.
    swap a                                        ; $5996
    ld c, a                                       ; $5998
    ld b, $00                                     ; $5999
    ld hl, Puzzle15_ScriptedKey_Tbl59AF           ; $599B
    add hl, bc                                    ; $599E
    ld a, [wPuzzle15_ScriptedKey_D979]            ; $599F
    ld c, a                                       ; $59A2
    add hl, bc                                    ; $59A3
    ld a, [hl]                                    ; $59A4
    ld [wKeysNew], a                              ; $59A5

    ; The next step.
    ld hl, wPuzzle15_ScriptedKey_D979             ; $59A8
    inc [hl]                                      ; $59AB
    jp Far_Return                                 ; $59AC



; ================================================================================================================
; Puzzle15_ScriptedKey_Tbl59AF
; -- cross-references, generated from the code --
; Data: 15 bytes
; Address taken by: Puzzle15_ScriptedKey
; ================================================================================================================
; C: named by the code of Puzzle15_ScriptedKey (07:599B); read in the runs by Puzzle15_ScriptedKey; first read on the
; screen Mode0F_FifteenPuzzle_State05 (trace/read_screens_kitty*.npz)
Puzzle15_ScriptedKey_Tbl59AF::
    db $80, $80, $80, $10, $40, $40, $40, $10, $80, $80, $80, $10, $40, $40, $40


; ================================================================================================================
; Leftover_07_59BE
; -- cross-references, generated from the code --
; Data: 49 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: 49 bytes (07:59BE-59EE) that no run reads or executes and that no code names
Leftover_07_59BE::
    db $00, $10, $10, $10, $80, $20, $20, $20, $80, $10, $10, $10, $80, $20, $20, $20
    db $00, $80, $80, $80, $10, $10, $10, $40, $40, $40, $20, $20, $80, $80, $10, $40
    db $00, $10, $10, $10, $80, $80, $80, $20, $20, $20, $40, $40, $10, $10, $80, $20
    db $00


; ================================================================================================================
; Mode0F_State02
; Kind 0, a drawing (through `Puzzle15_DispatchA`, a jump table on the kind; states 2-4 of the state table are
; never set as states): the counters loaded (`Counters_Load`); the next drawing `wPuzzleDrawingsDone` (0-4), or
; once all five are solved a random one (`Rng_Scaled` of 5), into `wPuzzlePicture`; its corner pieces
; (`FrameCorner_DrawSet`); $E00 bytes of $C000 to $8800, the LCD.
; -- cross-references, generated from the code --
; Calls: Far_Call, Far_CallKeepA, Rng_Scaled
; Reads: wPuzzleDrawingsDone
; Writes: wPuzzlePicture
; Listed in: Mode0F_StateTable, Puzzle15_DispatchA_JumpTbl5AB8
; ================================================================================================================
; C: handler of state $02 of mode $0F (word 2 of Mode0F_StateTable)
Mode0F_State02::
    ; The number of drawings solved.
    ld b, BANK(Counters_Load)                     ; $59EF
    ld hl, Counters_Load                          ; $59F1
    call Far_Call                                 ; $59F4
    ld a, [wPuzzleDrawingsDone]                   ; $59F7
    cp $05                                        ; $59FA
    jr nz, jr_007_5a03                            ; $59FC

    ; All five: one at random.
    ld a, $05                                     ; $59FE
    call Rng_Scaled                               ; $5A00

    ; The drawing.
jr_007_5a03:
    ld [wPuzzlePicture], a                        ; $5A03
    ld b, BANK(FrameCorner_DrawSet)               ; $5A06
    ld hl, FrameCorner_DrawSet                    ; $5A08
    call Far_CallKeepA                            ; $5A0B
    jr jr_007_5a1b                                ; $5A0E


; ================================================================================================================
; Puzzle15_LoadPicture
; FrameCorner_DrawSet with $D97A, then copies; mode $0F state $01.
; -- cross-references, generated from the code --
; Calls: Copy_Inline, Far_CallKeepA, Lcd_SetupInline
; Reads: wPuzzlePicture
; Listed in: Puzzle15_DispatchB_JumpTbl5AC4
; ================================================================================================================
; C: FrameCorner_DrawSet with $D97A, then copies; mode $0F state $01; runs on its screen (0F:01) in the core replays
; (trace/entry_modes_kitty.csv); code read
Puzzle15_LoadPicture::
    ld a, [wPuzzlePicture]                        ; $5A10
    ld b, BANK(FrameCorner_DrawSet)               ; $5A13
    ld hl, FrameCorner_DrawSet                    ; $5A15
    call Far_CallKeepA                            ; $5A18

jr_007_5a1b:
    call Copy_Inline                              ; $5A1B

    db $00, $c0, $00, $88, $00, $0e

    call Lcd_SetupInline                          ; $5A24

    db $87, $e4, $e4, $d0, $00, $00, $00, $00, $ff, $00, $01

    ret                                           ; $5A32



; ================================================================================================================
; Mode0F_State03
; Kind 1, an album photo (through `Puzzle15_DispatchA`, a jump table on the kind; states 2-4 of the state table
; are never set as states): the LCD; a random photo of the album (`Rng_Scaled` of the count, + 1) into
; `wPuzzlePicture`, its tiles loaded to $8800 (`Photo_FindSlotA`, `Photo_LoadTiles8800`).
; -- cross-references, generated from the code --
; Calls: Far_CallKeepA, Lcd_SetupInline, Rng_Scaled
; Reads: wAlbum_SlotOp6D18_D932
; Writes: wPuzzlePicture
; Listed in: Mode0F_StateTable, Puzzle15_DispatchA_JumpTbl5AB8
; ================================================================================================================
; C: handler of state $03 of mode $0F (word 3 of Mode0F_StateTable)
Mode0F_State03::
    call Lcd_SetupInline                          ; $5A33

    db $87, $e4, $e4, $d0, $00, $00, $00, $00, $ff, $00, $01

    ld a, [wAlbum_SlotOp6D18_D932]                ; $5A41
    call Rng_Scaled                               ; $5A44
    inc a                                         ; $5A47
    ld [wPuzzlePicture], a                        ; $5A48
    ld b, BANK(Photo_FindSlotA)                   ; $5A4B
    ld hl, Photo_FindSlotA                        ; $5A4D
    call Far_CallKeepA                            ; $5A50
    ld b, BANK(Photo_LoadTiles8800)               ; $5A53
    ld hl, Photo_LoadTiles8800                    ; $5A55
    call Far_CallKeepA                            ; $5A58
    ret                                           ; $5A5B



; ================================================================================================================
; Puzzle15_InitScreen
; Lcd_SetupInline and the screen set-up of the 15 puzzle.
; -- cross-references, generated from the code --
; Calls: Far_CallKeepA, Lcd_SetupInline
; Reads: wPuzzlePicture
; Listed in: Puzzle15_DispatchB_JumpTbl5AC4
; ================================================================================================================
; C: Lcd_SetupInline and the screen set-up of the 15 puzzle; runs on its screen (0F:01) in the core replays
; (trace/entry_modes_kitty.csv); code read
Puzzle15_InitScreen::
    call Lcd_SetupInline                          ; $5A5C

    db $87, $e4, $e4, $d0, $00, $00, $00, $00, $ff, $00, $01

    ld a, [wPuzzlePicture]                        ; $5A6A
    ld b, BANK(Photo_FindSlotA)                   ; $5A6D
    ld hl, Photo_FindSlotA                        ; $5A6F
    call Far_CallKeepA                            ; $5A72
    ld b, BANK(Photo_LoadTiles8800)               ; $5A75
    ld hl, Photo_LoadTiles8800                    ; $5A77
    call Far_CallKeepA                            ; $5A7A
    ret                                           ; $5A7D



; ================================================================================================================
; Mode0F_State04
; Kind 2, the live camera (through `Puzzle15_DispatchA`, a jump table on the kind; states 2-4 of the state table
; are never set as states): the camera at brightness 7, contrast 8, dither mode 1, its dither matrix
; (`Cam_BuildDitherMatrix_Far`), the LCD, one capture (`Mode0F_State0C`).
; -- cross-references, generated from the code --
; Calls: Far_CallKeepA, Lcd_SetupInline, Mode0F_State0C
; Reads: wCamGainSel, wTakePhotos_FrameCallback2_DA1F
; Writes: wMode02_State00_DA20, wTakePhotos_FrameCallback2_DA1E, wTakePhotos_FrameCallback2_DA1F
; Listed in: Mode0F_StateTable, Puzzle15_DispatchA_JumpTbl5AB8, Puzzle15_DispatchB_JumpTbl5AC4
; ================================================================================================================
; C: handler of state $04 of mode $0F (word 4 of Mode0F_StateTable)
Mode0F_State04::
    ; Brightness 7, contrast 8.
    ld a, $07                                     ; $5A7E
    ld [wTakePhotos_FrameCallback2_DA1E], a       ; $5A80
    ld a, $08                                     ; $5A83
    ld [wTakePhotos_FrameCallback2_DA1F], a       ; $5A85

    ; The dither matrix for them.
    ld a, $01                                     ; $5A88
    ld [wMode02_State00_DA20], a                  ; $5A8A
    ld a, $08                                     ; $5A8D
    xor a                                         ; $5A8F
    ld a, [wTakePhotos_FrameCallback2_DA1F]       ; $5A90
    ld c, a                                       ; $5A93
    ld a, [wCamGainSel]                           ; $5A94
    ld b, a                                       ; $5A97
    ld b, BANK(Cam_BuildDitherMatrix_Far)         ; $5A98  B (the gain code) is replaced by the bank $04: the matrix takes anchor table B whenever G2 = 4 (docs §19.9)
    ld hl, Cam_BuildDitherMatrix_Far              ; $5A9A
    call Far_CallKeepA                            ; $5A9D

    ; The LCD, then the first capture.
    call Lcd_SetupInline                          ; $5AA0

    db $87, $e4, $e4, $d0, $00, $00, $00, $00, $ff, $00, $01

    call Mode0F_State0C                           ; $5AAE
    ret                                           ; $5AB1



; ================================================================================================================
; Puzzle15_DispatchA
; Jump by $D974 (inline table).
; -- cross-references, generated from the code --
; Called by: Mode0F_State00
; Calls: JumpTable_Inline
; Reads: wPuzzleKind
; ================================================================================================================
; C: jump by $D974 (inline table); runs on its screen (0F:00) in the core replays (trace/entry_modes_kitty.csv); code
; read
Puzzle15_DispatchA::
    ld a, [wPuzzleKind]                           ; $5AB2
    call JumpTable_Inline                         ; $5AB5


; ================================================================================================================
; Puzzle15_DispatchA_JumpTbl5AB8
; -- cross-references, generated from the code --
; Data: 6 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: read in the runs by JumpTable_Inline; first read on the screen Mode0F_FifteenPuzzle_State00
; (trace/read_screens_kitty*.npz)
Puzzle15_DispatchA_JumpTbl5AB8::
    dw Mode0F_State02
    dw Mode0F_State03
    dw Mode0F_State04


; ================================================================================================================
; Puzzle15_DispatchB
; Jump by $D974 (inline table).
; -- cross-references, generated from the code --
; Called by: Mode0F_State01
; Calls: JumpTable_Inline
; Reads: wPuzzleKind
; ================================================================================================================
; C: jump by $D974 (inline table); runs on its screen (0F:01) in the core replays (trace/entry_modes_kitty.csv); code
; read
Puzzle15_DispatchB::
    ld a, [wPuzzleKind]                           ; $5ABE
    call JumpTable_Inline                         ; $5AC1


; ================================================================================================================
; Puzzle15_DispatchB_JumpTbl5AC4
; -- cross-references, generated from the code --
; Data: 6 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: read in the runs by JumpTable_Inline; first read on the screen Mode0F_FifteenPuzzle_State01
; (trace/read_screens_kitty*.npz)
Puzzle15_DispatchB_JumpTbl5AC4::
    dw Puzzle15_LoadPicture
    dw Puzzle15_InitScreen
    dw Mode0F_State04


; ================================================================================================================
; Puzzle15_LoadGfx
; Copy_FarInline of the puzzle graphics.
; -- cross-references, generated from the code --
; Called by: Mode0F_State00, Mode0F_State01
; Calls: Copy_FarInline
; Writes: wSndMusicReq
; ================================================================================================================
; C: Copy_FarInline of the puzzle graphics; runs on its screen (0F:00) in the core replays
; (trace/entry_modes_kitty.csv); code read
Puzzle15_LoadGfx::
    call Copy_FarInline                           ; $5ACA

    dwb Gfx_24_6A00_Puzzle15_LoadGfx
    db $00, $80, $00, $08

    call Copy_FarInline                           ; $5AD4

    dwb Gfx_24_7000_Puzzle15_LoadGfx
    db $c0, $81, $40, $00

    call Copy_FarInline                           ; $5ADE

    dwb Gfx_24_7200_Puzzle15_LoadGfx
    db $00, $96, $00, $02

    call Copy_FarInline                           ; $5AE8

    dwb Gfx_24_7200_Puzzle15_LoadGfx
    db $00, $ce, $00, $02

    call Copy_FarInline                           ; $5AF2

    dwb Map_26_7820_Puzzle15_LoadGfx
    db $00, $98, $40, $02

    push af                                       ; $5AFC
    ld a, MUSIC_FIFTEEN_PUZZLE                    ; $5AFD
    ld [wSndMusicReq], a                          ; $5AFF
    pop af                                        ; $5B02
    ret                                           ; $5B03



; ================================================================================================================
; Mode0F_State00
; The 15 puzzle (mode $0F, paid to the Kitt host; roms/hello_kitty/README.md, The 15 puzzle, played to the end), a
; new game: objects and scripts cleared; the choice flag and the prize (`wMode0F_State0F_D93F` /
; `wMode10_State03_D940`) cleared; the empty cell at column 3, row 3; `wScript_LoadCounterD97B` $0F and
; `wPuzzleTimeLeft` $10 (values the puzzle's scripts then change); the graphics (`Puzzle15_LoadGfx`), the solved
; board (`Puzzle15_ResetBoard`), the picture of the kind `wPuzzleKind` (0 a drawing, 1 an album photo, 2 the live
; camera) (through `Puzzle15_DispatchA`, a jump table on the kind; states 2-4 of the state table are never set as
; states), two objects; then by kind: a drawing or a photo fades in to the deal (state 5), the camera sets its own
; frame callback (`Puzzle15_FrameCallback`) and fades in to state $0C.
; -- cross-references, generated from the code --
; Calls: Far_Call, JumpTable_Inline, Lcd_Off, Oam_ClearShadow, Object_CreateWithParam, Puzzle15_DispatchA,
;     Puzzle15_LoadGfx, Serial_SetFarCallback
; Reads: wPuzzleKind
; Writes: wMode0F_State0F_D93F, wMode10_State03_D940, wObjResult, wPuzzle15_ObjSetCC_D977,
;     wPuzzle15_ObjSetCC_D978, wPuzzle15_SavePos_D972, wPuzzle15_SavePos_D973, wPuzzleEmptyX (+ 5 more)
; Listed in: Mode0F_StateTable
; ================================================================================================================
; C: handler of state $00 of mode $0F (word 0 of Mode0F_StateTable)
Mode0F_State00::
    di                                            ; $5B04

    ; Objects and scripts cleared with the LCD off; the frame callback.
    call Lcd_Off                                  ; $5B05
    call Oam_ClearShadow                          ; $5B08
    ld b, BANK(Objects_ClearAll)                  ; $5B0B
    ld hl, Objects_ClearAll                       ; $5B0D
    call Far_Call                                 ; $5B10
    ld b, BANK(ScriptSlots_Clear)                 ; $5B13
    ld hl, ScriptSlots_Clear                      ; $5B15
    call Far_Call                                 ; $5B18
    call Serial_SetFarCallback                    ; $5B1B

    dwb Frame_UpdateAll

    xor a                                         ; $5B21
    ld [wObjResult], a                            ; $5B22
    ld [wMode0F_State0F_D93F], a                  ; $5B25
    ld [wMode10_State03_D940], a                  ; $5B28
    ld a, $03                                     ; $5B2B

    ; The empty square at (3, 3); the board's position.
    ld [wPuzzleEmptyX], a                         ; $5B2D
    ld [wPuzzleEmptyY], a                         ; $5B30
    ld [wPuzzle15_SavePos_D972], a                ; $5B33
    ld [wPuzzle15_SavePos_D973], a                ; $5B36
    ld a, $20                                     ; $5B39
    ld [wPuzzle15_ObjSetCC_D977], a               ; $5B3B
    ld a, $e0                                     ; $5B3E
    ld [wPuzzle15_ObjSetCC_D978], a               ; $5B40
    ld a, FrameCorner_Draw_Tbl41CE & $FF          ; $5B43
    ld [wTakePhotos_ResetFrameState_D92D], a      ; $5B45
    ld a, (FrameCorner_Draw_Tbl41CE >> 8) & $FF   ; $5B48
    ld [wTakePhotos_ResetFrameState_D92E], a      ; $5B4A
    ld a, $0f                                     ; $5B4D

    ; The two counters of the scripts ($0F and $10).
    ld [wScript_LoadCounterD97B], a               ; $5B4F
    ld a, $10                                     ; $5B52
    ld [wPuzzleTimeLeft], a                       ; $5B54

    ; The tiles, the board reset and drawn.
    call Puzzle15_LoadGfx                         ; $5B57
    ld b, BANK(Puzzle15_ResetBoard)               ; $5B5A
    ld hl, Puzzle15_ResetBoard                    ; $5B5C
    call Far_Call                                 ; $5B5F
    call Puzzle15_DispatchA                       ; $5B62

    ; The two objects; then the routine of the drawing kind.
    ld bc, $1820                                  ; $5B65
    ld de, ObjScript_02_5387_Mode0F_FifteenPuzzle_State05 ; $5B68
    call Object_CreateWithParam                   ; $5B6B
    ld bc, $1820                                  ; $5B6E
    ld de, ObjScript_02_528B_Mode0F_FifteenPuzzle_State05 ; $5B71
    call Object_CreateWithParam                   ; $5B74
    ld a, [wPuzzleKind]                           ; $5B77
    call JumpTable_Inline                         ; $5B7A


; ================================================================================================================
; Mode0F_State00_JumpTbl5B7D
; -- cross-references, generated from the code --
; Data: 6 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: read in the runs by JumpTable_Inline; first read on the screen Mode0F_FifteenPuzzle_State05
; (trace/read_screens_kitty*.npz)
Mode0F_State00_JumpTbl5B7D::
    dw Puzzle15_FadeToState05
    dw Puzzle15_FadeToState05
    dw Puzzle15_FadeToState0C


; ================================================================================================================
; Puzzle15_FadeToState05
; Ei, fade to mode $0F state $05 ($0B16).
; -- cross-references, generated from the code --
; Calls: Fade_GoTo
; Listed in: Mode0F_State00_JumpTbl5B7D
; ================================================================================================================
; C: ei, fade to mode $0F state $05 ($0B16)
Puzzle15_FadeToState05::
    ei                                            ; $5B83
    ld b, MODE_FIFTEEN_PUZZLE                     ; $5B84
    ld c, STATE_0F_15_PUZZLE_DEAL                 ; $5B86
    call Fade_GoTo                                ; $5B88
    ret                                           ; $5B8B



; ================================================================================================================
; Puzzle15_FadeToState0C
; Frame callback 07:5BDB, fade to mode $0F state $0C.
; -- cross-references, generated from the code --
; Calls: Fade_GoTo, Serial_SetFarCallback
; Listed in: Mode0F_State00_JumpTbl5B7D
; ================================================================================================================
; C: frame callback 07:5BDB, fade to mode $0F state $0C
Puzzle15_FadeToState0C::
    call Serial_SetFarCallback                    ; $5B8C

    dwb Puzzle15_FrameCallback

    ei                                            ; $5B92
    ld b, MODE_FIFTEEN_PUZZLE                     ; $5B93
    ld c, STATE_0F_15_PUZZLE_LIVE_CAMERA          ; $5B95
    call Fade_GoTo                                ; $5B97
    ret                                           ; $5B9A



; ================================================================================================================
; Mode0F_State01
; Back to the board after the stop question was answered no: objects and scripts cleared, the graphics, the board
; as it was (`Puzzle15_DrawBoard`, `Puzzle15_EmptyCellMapAddr`), the picture again (`Puzzle15_DispatchB`); a fade
; in to state 9 (the play screen).
; -- cross-references, generated from the code --
; Calls: Fade_GoTo, Far_Call, Lcd_Off, Oam_ClearShadow, Puzzle15_DispatchB, Puzzle15_LoadGfx,
;     Serial_SetFarCallback
; Writes: wObjResult
; Listed in: Mode0F_StateTable
; ================================================================================================================
; C: handler of state $01 of mode $0F (word 1 of Mode0F_StateTable)
Mode0F_State01::
    ; Screen off, objects and scripts cleared.
    di                                            ; $5B9B
    call Lcd_Off                                  ; $5B9C
    call Oam_ClearShadow                          ; $5B9F
    ld b, BANK(Objects_ClearAll)                  ; $5BA2
    ld hl, Objects_ClearAll                       ; $5BA4
    call Far_Call                                 ; $5BA7
    ld b, BANK(ScriptSlots_Clear)                 ; $5BAA
    ld hl, ScriptSlots_Clear                      ; $5BAC
    call Far_Call                                 ; $5BAF

    ; The callback and the tiles.
    call Serial_SetFarCallback                    ; $5BB2

    dwb Puzzle15_FrameCallback2

    xor a                                         ; $5BB8
    ld [wObjResult], a                            ; $5BB9
    call Puzzle15_LoadGfx                         ; $5BBC

    ; The board as it was, with its empty cell.
    ld b, BANK(Puzzle15_DrawBoard)                ; $5BBF
    ld hl, Puzzle15_DrawBoard                     ; $5BC1
    call Far_Call                                 ; $5BC4
    ld b, BANK(Puzzle15_EmptyCellMapAddr)         ; $5BC7
    ld hl, Puzzle15_EmptyCellMapAddr              ; $5BC9
    call Far_Call                                 ; $5BCC

    ; The picture, then the fade in.
    call Puzzle15_DispatchB                       ; $5BCF
    ei                                            ; $5BD2
    ld b, MODE_FIFTEEN_PUZZLE                     ; $5BD3
    ld c, $09                                     ; $5BD5
    call Fade_GoTo                                ; $5BD7
    ret                                           ; $5BDA



; ================================================================================================================
; Puzzle15_FrameCallback
; Object_RunAll, ScriptSlots_Run, 00:21BE, 00:03D5, then a callback change when $D8E0 bit 2 is set.
; -- cross-references, generated from the code --
; Calls: Far_Call, Oam_HideUnused, Objects_DrawAll, Serial_SetFarCallback
; Reads: wObjResult
; Writes: hState, wPuzzle15_ObjSetCC_D977, wPuzzle15_ObjSetCC_D978
; Listed in: Puzzle15_FadeToState0C
; ================================================================================================================
; C: Object_RunAll, ScriptSlots_Run, 00:21BE, 00:03D5, then a callback change when $D8E0 bit 2 is set
Puzzle15_FrameCallback::
    ; The objects and the scripts.
    ld b, $00                                     ; $5BDB
    ld hl, Object_RunAll                          ; $5BDD
    call Far_Call                                 ; $5BE0
    ld b, BANK(ScriptSlots_Run)                   ; $5BE3
    ld hl, ScriptSlots_Run                        ; $5BE5
    call Far_Call                                 ; $5BE8

    ; Drawn. Did they set bit 2 of the choice flag?
    call Objects_DrawAll                          ; $5BEB
    call Oam_HideUnused                           ; $5BEE
    ld a, [wObjResult]                            ; $5BF1
    bit 2, a                                      ; $5BF4
    jr z, jr_007_5c0f                             ; $5BF6

    ; Yes: the other callback, then state 6.
    call Serial_SetFarCallback                    ; $5BF8

    dwb Frame_UpdateAll

    ld a, $04                                     ; $5BFE
    ld [wPuzzle15_ObjSetCC_D977], a               ; $5C00
    ld a, $fc                                     ; $5C03
    ld [wPuzzle15_ObjSetCC_D978], a               ; $5C05
    ld a, $06                                     ; $5C08
    ldh [hState], a                               ; $5C0A
    jp Far_Return                                 ; $5C0C


jr_007_5c0f:
    jp Far_Return                                 ; $5C0F



; ================================================================================================================
; Mode0F_State05
; The deal (the shuffle runs in the objects, `Puzzle15_Shuffle*`): when bit 2 of the choice flag is set,
; `wPuzzle15_ObjSetCC_D977` / `wPuzzle15_ObjSetCC_D978` = 4 / $FC; state 6.
; -- cross-references, generated from the code --
; Reads: wObjResult
; Writes: hState, wPuzzle15_ObjSetCC_D977, wPuzzle15_ObjSetCC_D978
; Listed in: Mode0F_StateTable
; ================================================================================================================
; C: handler of state $05 of mode $0F (word 5 of Mode0F_StateTable)
Mode0F_State05::
    ld a, [wObjResult]                            ; $5C12
    bit 2, a                                      ; $5C15
    jr z, jr_007_5c28                             ; $5C17

    ld a, $04                                     ; $5C19
    ld [wPuzzle15_ObjSetCC_D977], a               ; $5C1B
    ld a, $fc                                     ; $5C1E
    ld [wPuzzle15_ObjSetCC_D978], a               ; $5C20
    ld a, $06                                     ; $5C23
    ldh [hState], a                               ; $5C25
    ret                                           ; $5C27


jr_007_5c28:
    ret                                           ; $5C28



; ================================================================================================================
; Mode0F_State06
; One far call and an object; state 7.
; -- cross-references, generated from the code --
; Calls: Far_Call, ModeState_Set, Oam_ClearShadow, Object_CreateWithParam
; Listed in: Mode0F_StateTable
; ================================================================================================================
; C: handler of state $06 of mode $0F (word 6 of Mode0F_StateTable)
Mode0F_State06::
    call Oam_ClearShadow                          ; $5C29
    ld b, BANK(Objects_ClearAll)                  ; $5C2C
    ld hl, Objects_ClearAll                       ; $5C2E
    call Far_Call                                 ; $5C31
    ld bc, $48c0                                  ; $5C34
    ld de, ObjScript_02_539F_Mode0F_FifteenPuzzle_State07 + $18 ; $5C37
    call Object_CreateWithParam                   ; $5C3A
    ld b, MODE_FIFTEEN_PUZZLE                     ; $5C3D
    ld c, $07                                     ; $5C3F
    call ModeState_Set                            ; $5C41
    ret                                           ; $5C44



; ================================================================================================================
; Mode0F_State07
; Waits for bit 0 of the choice flag; state 8.
; -- cross-references, generated from the code --
; Reads: wObjResult
; Writes: hState
; Listed in: Mode0F_StateTable
; ================================================================================================================
; C: handler of state $07 of mode $0F (word 7 of Mode0F_StateTable)
Mode0F_State07::
    ld a, [wObjResult]                            ; $5C45
    bit 0, a                                      ; $5C48
    jr z, jr_007_5c50                             ; $5C4A

    ld a, $08                                     ; $5C4C
    ldh [hState], a                               ; $5C4E

jr_007_5c50:
    ret                                           ; $5C50



; ================================================================================================================
; Mode0F_State08
; The play screen (states 8 and 9): objects and scripts cleared, a far copy, four objects (the pieces, the cursor
; and the frame), $30 bytes of tiles (24:6BC0 to $81C0); then by kind the state that plays it: $0A a drawing, $0B
; a photo, $0C the camera.
; -- cross-references, generated from the code --
; Calls: Far_Call, JumpTable_Inline, Oam_ClearShadow, Object_CreateWithParam, Serial_SetFarCallback,
;     Vram_CopyHBlankFar
; Reads: wPuzzleKind
; Listed in: Mode0F_StateTable
; ================================================================================================================
; C: handler of state $08 of mode $0F (word 8 of Mode0F_StateTable)
Mode0F_State08::
    ; Objects and scripts cleared.
    di                                            ; $5C51
    call Oam_ClearShadow                          ; $5C52
    ld b, BANK(Objects_ClearAll)                  ; $5C55
    ld hl, Objects_ClearAll                       ; $5C57
    call Far_Call                                 ; $5C5A
    ld b, BANK(ScriptSlots_Clear)                 ; $5C5D
    ld hl, ScriptSlots_Clear                      ; $5C5F
    call Far_Call                                 ; $5C62

    ; One script and four objects.
    ld de, Script_01_5240_Mode0F_FifteenPuzzle_State08 ; $5C65
    ld b, BANK(ScriptSlots_Add)                   ; $5C68
    ld hl, ScriptSlots_Add                        ; $5C6A
    call Far_Call                                 ; $5C6D
    ld bc, $0790                                  ; $5C70
    ld de, ObjScript_02_5087_Mode0F_FifteenPuzzle_State0A + $C ; $5C73
    call Object_CreateWithParam                   ; $5C76
    ld bc, $1008                                  ; $5C79
    ld de, ObjScript_02_5032_Mode11_StrawberryChannel_State04 + $38 ; $5C7C
    call Object_CreateWithParam                   ; $5C7F
    ld bc, $1820                                  ; $5C82
    ld de, ObjScript_02_528B_Mode0F_FifteenPuzzle_State05 ; $5C85
    call Object_CreateWithParam                   ; $5C88
    ld bc, $484f                                  ; $5C8B
    ld de, ObjScript_02_50C8_Mode0F_FifteenPuzzle_State0A ; $5C8E
    call Object_CreateWithParam                   ; $5C91

    ; The three tiles of the time bar.
    ld de, Gfx_24_6BC0_Mode0F_FifteenPuzzle_State00 ; $5C94
    ld hl, $81c0                                  ; $5C97
    ld bc, $0030                                  ; $5C9A
    ld a, $24                                     ; $5C9D
    call Vram_CopyHBlankFar                       ; $5C9F

    ; The callback, then the state of this kind of puzzle.
    call Serial_SetFarCallback                    ; $5CA2

    dwb Puzzle15_FrameCallback2

    ld a, [wPuzzleKind]                           ; $5CA8
    call JumpTable_Inline                         ; $5CAB


; ================================================================================================================
; Mode0F_State08_JumpTbl5CAE
; -- cross-references, generated from the code --
; Data: 6 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: read in the runs by JumpTable_Inline; first read on the screen Mode0F_FifteenPuzzle_State0A
; (trace/read_screens_kitty*.npz)
Mode0F_State08_JumpTbl5CAE::
    dw Puzzle15_SetState0A
    dw Puzzle15_SetState0B
    dw Puzzle15_SetState0C


; ================================================================================================================
; Puzzle15_SetState0A
; ModeState_Set $0F / $0A.
; -- cross-references, generated from the code --
; Calls: ModeState_Set
; Listed in: Mode0F_State08_JumpTbl5CAE
; ================================================================================================================
; C: ModeState_Set $0F / $0A
Puzzle15_SetState0A::
    ld b, MODE_FIFTEEN_PUZZLE                     ; $5CB4
    ld c, STATE_0F_15_PUZZLE_DRAWING              ; $5CB6
    call ModeState_Set                            ; $5CB8
    ei                                            ; $5CBB
    ret                                           ; $5CBC



; ================================================================================================================
; Puzzle15_SetState0B
; ModeState_Set $0F / $0B.
; -- cross-references, generated from the code --
; Calls: ModeState_Set
; Listed in: Mode0F_State08_JumpTbl5CAE
; ================================================================================================================
; C: ModeState_Set $0F / $0B
Puzzle15_SetState0B::
    ld b, MODE_FIFTEEN_PUZZLE                     ; $5CBD
    ld c, STATE_0F_15_PUZZLE_PHOTO                ; $5CBF
    call ModeState_Set                            ; $5CC1
    ei                                            ; $5CC4
    ret                                           ; $5CC5



; ================================================================================================================
; Puzzle15_SetState0C
; ModeState_Set $0F / $0C.
; -- cross-references, generated from the code --
; Calls: ModeState_Set
; Listed in: Mode0F_State08_JumpTbl5CAE
; ================================================================================================================
; C: ModeState_Set $0F / $0C
Puzzle15_SetState0C::
    ld b, MODE_FIFTEEN_PUZZLE                     ; $5CC6
    ld c, STATE_0F_15_PUZZLE_LIVE_CAMERA          ; $5CC8
    call ModeState_Set                            ; $5CCA
    ei                                            ; $5CCD
    ret                                           ; $5CCE



; ================================================================================================================
; Puzzle15_FrameCallback2
; The puzzle's frame callback: objects and scripts run and drawn; after the fade, unless a tile is still moving
; (bit 0 of `wPuzzle15_ObjWaitMove_D975`), a solved board plays a sound and goes to state $0D; the give-up flag
; (bit 1 of `wObjResult`) plays a sound and fades back to the Kitt host with its line $2C.
; -- cross-references, generated from the code --
; Calls: Fade_GoToB, Far_Call, ModeState_Set, Oam_HideUnused, Objects_DrawAll, Serial_SetFarCallback
; Reads: wFadeRunning, wObjResult, wPuzzle15_ObjWaitMove_D975
; Writes: wMode0E_State1E_D943, wSndSfx1
; Listed in: Mode0F_State01, Mode0F_State08
; ================================================================================================================
; C: Object_RunAll, ScriptSlots_Run, 00:21BE, 00:03D5, then the keys unless $D8D4 is set; runs on its screen (0F:0A
; 0F:0B) in the core replays (trace/entry_modes_kitty.csv); code read
Puzzle15_FrameCallback2::
    ; Objects and scripts run and drawn.
    ld b, $00                                     ; $5CCF
    ld hl, Object_RunAll                          ; $5CD1
    call Far_Call                                 ; $5CD4
    ld b, BANK(ScriptSlots_Run)                   ; $5CD7
    ld hl, ScriptSlots_Run                        ; $5CD9
    call Far_Call                                 ; $5CDC
    call Objects_DrawAll                          ; $5CDF
    call Oam_HideUnused                           ; $5CE2

    ; Nothing more during a fade.
    ld a, [wFadeRunning]                          ; $5CE5
    and a                                         ; $5CE8
    jr z, jr_007_5cee                             ; $5CE9

    jp Far_Return                                 ; $5CEB


    ; No tile moving and the board solved: a sound, state $0D.
jr_007_5cee:
    ld a, [wPuzzle15_ObjWaitMove_D975]            ; $5CEE
    bit 0, [hl]                                   ; $5CF1
    jr nz, jr_007_5d16                            ; $5CF3

    ld b, BANK(Puzzle15_IsSolved)                 ; $5CF5
    ld hl, Puzzle15_IsSolved                      ; $5CF7
    call Far_Call                                 ; $5CFA
    jr nz, jr_007_5d16                            ; $5CFD

    push af                                       ; $5CFF
    ld a, SFX1_2F                                 ; $5D00
    ld [wSndSfx1], a                              ; $5D02
    pop af                                        ; $5D05
    call Serial_SetFarCallback                    ; $5D06

    dwb Frame_UpdateAll

    ld b, MODE_FIFTEEN_PUZZLE                     ; $5D0C
    ld c, $0d                                     ; $5D0E
    call ModeState_Set                            ; $5D10
    jp Far_Return                                 ; $5D13


    ; Given up: a sound, back to the host with line $2C.
jr_007_5d16:
    ld a, [wObjResult]                            ; $5D16
    bit 1, a                                      ; $5D19
    jr z, jr_007_5d39                             ; $5D1B

    push af                                       ; $5D1D
    ld a, SFX1_1A                                 ; $5D1E
    ld [wSndSfx1], a                              ; $5D20
    pop af                                        ; $5D23
    call Serial_SetFarCallback                    ; $5D24

    dwb Frame_UpdateAll

    ld a, $2c                                     ; $5D2A
    ld [wMode0E_State1E_D943], a                  ; $5D2C
    ld b, MODE_KITT_GAMES_HOST                    ; $5D2F
    ld c, $00                                     ; $5D31
    call Fade_GoToB                               ; $5D33
    jp Far_Return                                 ; $5D36


jr_007_5d39:
    jp Far_Return                                 ; $5D39



; ================================================================================================================
; Mode0F_State0A
; Playing a drawing or a photo (states $0A and $0B): an empty state; the objects slide the pieces and the frame
; callback checks the board (`Puzzle15_IsSolved`: solved goes to state $0D; B asks whether to stop).
; -- cross-references, generated from the code --
; Listed in: Mode0F_StateTable
; ================================================================================================================
; C: handler of state $0A of mode $0F (word 10 of Mode0F_StateTable)
Mode0F_State0A::
    ret                                           ; $5D3C



; ================================================================================================================
; Mode0F_State0C
; The live camera under the puzzle, each frame: the camera settings applied (`Cam_ApplyEffectOrFrame`), the next
; capture started (bit 0 of $A000, SRAM bank $10), the last picture ($E00 bytes of $C000) sent to $8800, the
; capture waited for, then the exposure (`Cam_PopcountLevelByIndex`) and the dither matrix.
; -- cross-references, generated from the code --
; Called by: Mode0F_State04
; Calls: Far_CallKeepA, Vram_CopyHBlank
; Reads: wCamA000Shadow, wCamBrightnessSetpoint, wCamContrastRow, wCamGainSel, wMode02_State00_DA20,
;     wTakePhotos_FrameCallback2_DA1E, wTakePhotos_FrameCallback2_DA1F
; Writes: hSram_Format_FF8C, wCamBrightnessSetpoint, wCamContrastRow, wCamDitherMode
; Listed in: Mode0F_StateTable
; ================================================================================================================
; C: handler of state $0C of mode $0F (word 12 of Mode0F_StateTable)
Mode0F_State0C::
    ld a, [wTakePhotos_FrameCallback2_DA1E]       ; $5D3D
    ld [wCamBrightnessSetpoint], a                ; $5D40
    ld a, [wTakePhotos_FrameCallback2_DA1F]       ; $5D43
    ld [wCamContrastRow], a                       ; $5D46
    ld a, [wMode02_State00_DA20]                  ; $5D49
    ld [wCamDitherMode], a                        ; $5D4C
    xor a                                         ; $5D4F
    ld b, BANK(Cam_ApplyEffectOrFrame)            ; $5D50
    ld hl, Cam_ApplyEffectOrFrame                 ; $5D52
    call Far_CallKeepA                            ; $5D55
    ld a, $10                                     ; $5D58
    ldh [hSram_Format_FF8C], a                    ; $5D5A
    ld [rRAMB], a                                 ; $5D5C
    ld a, [wCamA000Shadow]                        ; $5D5F
    set 0, a                                      ; $5D62
    ld [$a000], a                                 ; $5D64
    ld de, $c000                                  ; $5D67
    ld hl, $8800                                  ; $5D6A
    ld bc, $0e00                                  ; $5D6D
    call Vram_CopyHBlank                          ; $5D70
    ld a, $10                                     ; $5D73
    ldh [hSram_Format_FF8C], a                    ; $5D75
    ld [rRAMB], a                                 ; $5D77

    ; Wait for the capture to finish.
jr_007_5d7a:
    ld hl, $a000                                  ; $5D7A
    bit 0, [hl]                                   ; $5D7D
    jr nz, jr_007_5d7a                            ; $5D7F

    ld a, [wCamBrightnessSetpoint]                ; $5D81
    ld b, BANK(Cam_PopcountLevelByIndex)          ; $5D84
    ld hl, Cam_PopcountLevelByIndex               ; $5D86
    call Far_CallKeepA                            ; $5D89
    ld a, [wCamContrastRow]                       ; $5D8C
    ld c, a                                       ; $5D8F
    ld a, [wCamGainSel]                           ; $5D90
    ld b, a                                       ; $5D93
    ld b, BANK(Cam_BuildDitherMatrix_Far)         ; $5D94  B (the gain code) is replaced by the bank $04: the matrix takes anchor table B whenever G2 = 4 (docs §19.9)
    ld hl, Cam_BuildDitherMatrix_Far              ; $5D96
    call Far_CallKeepA                            ; $5D99
    ret                                           ; $5D9C



; ================================================================================================================
; Mode0F_State0D
; Solved: the solved music; when `wPuzzleTimeLeft` is not 0, tile $7E at $9801 + that value; the solved picture's
; map (26:7840, $220 bytes to $9820), an object; state $0E.
; -- cross-references, generated from the code --
; Calls: Far_Call, ModeState_Set, Oam_ClearShadow, Object_CreateWithParam, Vram_CopyHBlankFar, Vram_WaitHBlankLine
; Reads: wPuzzleTimeLeft
; Writes: wSndMusicReq
; Listed in: Mode0F_StateTable
; ================================================================================================================
; C: handler of state $0D of mode $0F (word 13 of Mode0F_StateTable)
Mode0F_State0D::
    ; Objects and scripts cleared.
    call Oam_ClearShadow                          ; $5D9D
    ld b, BANK(Objects_ClearAll)                  ; $5DA0
    ld hl, Objects_ClearAll                       ; $5DA2
    call Far_Call                                 ; $5DA5
    ld b, BANK(ScriptSlots_Clear)                 ; $5DA8
    ld hl, ScriptSlots_Clear                      ; $5DAA
    call Far_Call                                 ; $5DAD

    ; The music.
    push af                                       ; $5DB0
    ld a, MUSIC_FIFTEEN_PUZZLE_0F_0D              ; $5DB1
    ld [wSndMusicReq], a                          ; $5DB3

    ; Time left?
    pop af                                        ; $5DB6
    ld a, [wPuzzleTimeLeft]                       ; $5DB7
    and a                                         ; $5DBA
    jr z, jr_007_5dd6                             ; $5DBB

    ; Yes: the end of the time bar drawn, in a horizontal blank.
    ld c, a                                       ; $5DBD
    ld b, $00                                     ; $5DBE
    ld hl, $9801                                  ; $5DC0
    add hl, bc                                    ; $5DC3
    call Vram_WaitHBlankLine                      ; $5DC4

jr_007_5dc7:
    ldh a, [rSTAT]                                ; $5DC7
    and $03                                       ; $5DC9
    jr z, jr_007_5dc7                             ; $5DCB

jr_007_5dcd:
    ldh a, [rSTAT]                                ; $5DCD
    and $03                                       ; $5DCF
    jr nz, jr_007_5dcd                            ; $5DD1

    ld a, $7e                                     ; $5DD3
    ld [hl+], a                                   ; $5DD5

    ; The whole picture.
jr_007_5dd6:
    ld de, Map_26_7840_Mode0F_FifteenPuzzle_State00 ; $5DD6
    ld hl, $9820                                  ; $5DD9
    ld bc, $0220                                  ; $5DDC
    ld a, $26                                     ; $5DDF
    call Vram_CopyHBlankFar                       ; $5DE1

    ; One object, then state $0E.
    ld bc, $48c0                                  ; $5DE4
    ld de, ObjScript_02_539F_Mode0F_FifteenPuzzle_State07 + $36 ; $5DE7
    call Object_CreateWithParam                   ; $5DEA
    ld b, MODE_FIFTEEN_PUZZLE                     ; $5DED
    ld c, $0e                                     ; $5DEF
    call ModeState_Set                            ; $5DF1
    ret                                           ; $5DF4



; ================================================================================================================
; Mode0F_State0E
; Waits for bit 0 of the choice flag; state $0F.
; -- cross-references, generated from the code --
; Calls: ModeState_Set
; Reads: wObjResult
; Listed in: Mode0F_StateTable
; ================================================================================================================
; C: handler of state $0E of mode $0F (word 14 of Mode0F_StateTable)
Mode0F_State0E::
    ld a, [wObjResult]                            ; $5DF5
    bit 0, a                                      ; $5DF8
    jr z, jr_007_5e03                             ; $5DFA

    ld b, MODE_FIFTEEN_PUZZLE                     ; $5DFC
    ld c, STATE_0F_15_PUZZLE_SOLVED               ; $5DFE
    call ModeState_Set                            ; $5E00

jr_007_5e03:
    ret                                           ; $5E03



; ================================================================================================================
; Mode0F_State0F
; The solved picture shown: A or B, a sound; the prize in `wMode0F_State0F_D93F` (BCD) is 20 plus 5 for each unit
; left on the time bar (`wPuzzleTimeLeft`, 16 at the start, one unit less every 15 seconds): 100 at most, 20 after
; about 4 minutes; back to the Kitt host (mode $0E state 0) with its line $20.
; -- cross-references, generated from the code --
; Calls: Bcd_Add, Fade_GoToB
; Reads: wKeysNew, wPuzzleTimeLeft
; Writes: wMode0E_State1E_D943, wSndSfx1
; Takes the address of: wMode0F_State0F_D93F
; Listed in: Mode0F_StateTable
; ================================================================================================================
; C: handler of state $0F of mode $0F (word 15 of Mode0F_StateTable)
Mode0F_State0F::
    ld a, [wKeysNew]                              ; $5E04
    and PADF_A | PADF_B                           ; $5E07
    jr z, jr_007_5e3f                             ; $5E09

    push af                                       ; $5E0B
    ld a, SFX1_19                                 ; $5E0C
    ld [wSndSfx1], a                              ; $5E0E
    pop af                                        ; $5E11
    ld de, $0020                                  ; $5E12
    ld hl, wMode0F_State0F_D93F                   ; $5E15
    ld c, $02                                     ; $5E18
    call Bcd_Add                                  ; $5E1A
    ld a, [wPuzzleTimeLeft]                       ; $5E1D
    and a                                         ; $5E20
    jr z, jr_007_5e33                             ; $5E21

jr_007_5e23:
    push af                                       ; $5E23

    ; 5 more for each unit left in wPuzzleTimeLeft.
    ld de, $0005                                  ; $5E24
    ld hl, wMode0F_State0F_D93F                   ; $5E27
    ld c, $02                                     ; $5E2A
    call Bcd_Add                                  ; $5E2C
    pop af                                        ; $5E2F
    dec a                                         ; $5E30
    jr nz, jr_007_5e23                            ; $5E31

jr_007_5e33:
    ld a, $20                                     ; $5E33
    ld [wMode0E_State1E_D943], a                  ; $5E35
    ld b, MODE_KITT_GAMES_HOST                    ; $5E38
    ld c, $00                                     ; $5E3A
    call Fade_GoToB                               ; $5E3C

jr_007_5e3f:
    ret                                           ; $5E3F



; ================================================================================================================
; Mode0F_FifteenPuzzle
; ModeTable entry $0F: forced BGB screen (15 puzzle board); reached in the core runs (from the Play menu).
; -- cross-references, generated from the code --
; Calls: JumpTable_ByA
; Reads: hState
; Listed in: ModeTable
; ================================================================================================================
; C: ModeTable entry $0F: forced BGB screen (15 puzzle board); reached in the core runs (from the Play menu)
Mode0F_FifteenPuzzle::
    ldh a, [hState]                               ; $5E40
    ld hl, Mode0F_StateTable                      ; $5E42
    call JumpTable_ByA                            ; $5E45
    jp Far_Return                                 ; $5E48



; ================================================================================================================
; Mode0F_StateTable
; -- cross-references, generated from the code --
; Data: 32 bytes
; Address taken by: Mode0F_FifteenPuzzle
; ================================================================================================================
; C: state table of mode $0F, read by $0189 with hFF8E
Mode0F_StateTable::
    dw Mode0F_State00
    dw Mode0F_State01
    dw Mode0F_State02
    dw Mode0F_State03
    dw Mode0F_State04
    dw Mode0F_State05
    dw Mode0F_State06
    dw Mode0F_State07
    dw Mode0F_State08
    dw Mode0F_State08
    dw Mode0F_State0A
    dw Mode0F_State0A
    dw Mode0F_State0C
    dw Mode0F_State0D
    dw Mode0F_State0E
    dw Mode0F_State0F


; ================================================================================================================
; Scratch_ClearSpots
; The 6 spots $D952-$D957 = 0.
; -- cross-references, generated from the code --
; Takes the address of: wScratch_CursorUpdate_D952
; Address taken by: Mode10_State00
; ================================================================================================================
; C: the 6 spots $D952-$D957 = 0
Scratch_ClearSpots::
    ld hl, wScratch_CursorUpdate_D952             ; $5E6B
    xor a                                         ; $5E6E
    ld c, $06                                     ; $5E6F

jr_007_5e71:
    ld [hl+], a                                   ; $5E71
    dec c                                         ; $5E72
    jr nz, jr_007_5e71                            ; $5E73

    jp Far_Return                                 ; $5E75



; ================================================================================================================
; Scratch_HasPrize3
; Looks for a spot whose low nibble is 3.
; -- cross-references, generated from the code --
; Takes the address of: wScratch_CursorUpdate_D952
; Address taken by: Mode10_State00, Mode10_State01
; ================================================================================================================
; C: looks for a spot whose low nibble is 3; runs on its screen (10:02) in the core replays
; (trace/entry_modes_kitty.csv); code read
Scratch_HasPrize3::
    ld hl, wScratch_CursorUpdate_D952             ; $5E78
    ld c, $06                                     ; $5E7B

jr_007_5e7d:
    ld a, [hl+]                                   ; $5E7D
    and $0f                                       ; $5E7E
    cp $03                                        ; $5E80
    jr z, jr_007_5e8b                             ; $5E82

    dec c                                         ; $5E84
    jr nz, jr_007_5e7d                            ; $5E85

    and a                                         ; $5E87
    jp Far_ReturnSramBank                         ; $5E88


jr_007_5e8b:
    scf                                           ; $5E8B
    jp Far_ReturnSramBank                         ; $5E8C



; ================================================================================================================
; Scratch_DealSpots
; Counters loaded, a random prize from the table of 07:5F05 into $D959, then free spots by 07:5EF1.
; -- cross-references, generated from the code --
; Calls: Far_Call, Rng_Next, Scratch_PickFreeSpot, Scratch_PrizeTable, Scratch_PrizeTableB
; Reads: wScratch_DealSpots_D959, wScratch_DealSpots_D95A
; Writes: wScratch_DealSpots_D959, wScratch_DealSpots_D95A
; Takes the address of: wScratch_DealSpots_D959
; Address taken by: Mode10_State00
; ================================================================================================================
; C: counters loaded, a random prize from the table of 07:5F05 into $D959, then free spots by 07:5EF1; runs on its
; screen (10:00) in the core replays (trace/entry_modes_kitty.csv); code read
Scratch_DealSpots::
    ; The counters loaded.
    ld b, BANK(Counters_Load)                     ; $5E8F
    ld hl, Counters_Load                          ; $5E91
    call Far_Call                                 ; $5E94

    ; A random prize, put on two free spots.
    call Rng_Next                                 ; $5E97
    and $0f                                       ; $5E9A
    ld c, a                                       ; $5E9C
    ld b, $00                                     ; $5E9D
    call Scratch_PrizeTable                       ; $5E9F
    add hl, bc                                    ; $5EA2
    ld a, [hl]                                    ; $5EA3
    ld [wScratch_DealSpots_D959], a               ; $5EA4
    call Scratch_PickFreeSpot                     ; $5EA7
    call Scratch_PickFreeSpot                     ; $5EAA

    ; A second prize, different from the first, on two more spots.
jr_007_5ead:
    call Rng_Next                                 ; $5EAD
    and $0f                                       ; $5EB0
    ld c, a                                       ; $5EB2
    ld b, $00                                     ; $5EB3
    call Scratch_PrizeTable                       ; $5EB5
    add hl, bc                                    ; $5EB8
    ld a, [hl]                                    ; $5EB9
    ld hl, wScratch_DealSpots_D959                ; $5EBA
    cp [hl]                                       ; $5EBD
    jr z, jr_007_5ead                             ; $5EBE

    ld [wScratch_DealSpots_D95A], a               ; $5EC0
    call Scratch_PickFreeSpot                     ; $5EC3
    call Scratch_PickFreeSpot                     ; $5EC6

    ; A draw from the second table: $14 puts one more of each of the two prizes; any other value goes on two more
    ; spots.
    call Rng_Next                                 ; $5EC9
    and $0f                                       ; $5ECC
    ld c, a                                       ; $5ECE
    ld b, $00                                     ; $5ECF
    call Scratch_PrizeTableB                      ; $5ED1
    add hl, bc                                    ; $5ED4
    ld a, [hl]                                    ; $5ED5
    cp $14                                        ; $5ED6
    jr nz, jr_007_5ee8                            ; $5ED8

    ld a, [wScratch_DealSpots_D959]               ; $5EDA
    call Scratch_PickFreeSpot                     ; $5EDD
    ld a, [wScratch_DealSpots_D95A]               ; $5EE0
    call Scratch_PickFreeSpot                     ; $5EE3
    jr jr_007_5eee                                ; $5EE6

jr_007_5ee8:
    call Scratch_PickFreeSpot                     ; $5EE8
    call Scratch_PickFreeSpot                     ; $5EEB

jr_007_5eee:
    jp Far_Return                                 ; $5EEE



; ================================================================================================================
; Scratch_PickFreeSpot
; A random spot (Rng_Scaled 6) of $D952 that is still 0.
; -- cross-references, generated from the code --
; Called by: Scratch_DealSpots
; Calls: Rng_Scaled
; Takes the address of: wScratch_CursorUpdate_D952
; ================================================================================================================
; C: a random spot (Rng_Scaled 6) of $D952 that is still 0
Scratch_PickFreeSpot::
    ; A spot at random, until a free one comes.
    push af                                       ; $5EF1

jr_007_5ef2:
    ld a, $06                                     ; $5EF2
    call Rng_Scaled                               ; $5EF4
    ld c, a                                       ; $5EF7
    ld b, $00                                     ; $5EF8
    ld hl, wScratch_CursorUpdate_D952             ; $5EFA
    add hl, bc                                    ; $5EFD
    ld a, [hl]                                    ; $5EFE
    and a                                         ; $5EFF
    jr nz, jr_007_5ef2                            ; $5F00

    ; The prize goes there.
    pop af                                        ; $5F02
    ld [hl], a                                    ; $5F03
    ret                                           ; $5F04



; ================================================================================================================
; Scratch_PrizeTable
; HL = 07:5F41, or 07:5F21 when $DADA is not 0.
; -- cross-references, generated from the code --
; Called by: Scratch_DealSpots
; Reads: wNameCardMade
; ================================================================================================================
; C: HL = 07:5F41, or 07:5F21 when $DADA is not 0
Scratch_PrizeTable::
    ld a, [wNameCardMade]                         ; $5F05
    and a                                         ; $5F08
    jr nz, jr_007_5f0f                            ; $5F09

    ld hl, Scratch_PrizeTable_Tbl5F21 + $20       ; $5F0B
    ret                                           ; $5F0E


jr_007_5f0f:
    ld hl, Scratch_PrizeTable_Tbl5F21             ; $5F0F
    ret                                           ; $5F12



; ================================================================================================================
; Scratch_PrizeTableB
; HL = 07:5F51, or 07:5F31 when $DADA is not 0.
; -- cross-references, generated from the code --
; Called by: Scratch_DealSpots
; Reads: wNameCardMade
; ================================================================================================================
; C: HL = 07:5F51, or 07:5F31 when $DADA is not 0
Scratch_PrizeTableB::
    ld a, [wNameCardMade]                         ; $5F13
    and a                                         ; $5F16
    jr nz, jr_007_5f0f                            ; $5F17

    ld hl, Scratch_PrizeTable_Tbl5F21 + $30       ; $5F19
    ret                                           ; $5F1C


    db $21, $31, $5f, $c9


; ================================================================================================================
; Scratch_PrizeTable_Tbl5F21
; -- cross-references, generated from the code --
; Data: 76 bytes
; Shown on: mode $10 state $00, mode $10 state $01
; Address taken by: Scratch_PickCardArt, Scratch_PrizeTable, Scratch_PrizeTableB, Scratch_ReloadCardArt
; ================================================================================================================
; C: named by the code of Scratch_PrizeTable (07:5F0F); read in the runs by Scratch_DealSpots, Scratch_PickCardArt;
; first read on the screen Mode10_ScratchCard_State02 (trace/read_screens_kitty*.npz)
Scratch_PrizeTable_Tbl5F21::
    db $10, $10, $10, $10, $10, $10, $10, $11, $11, $11, $11, $11, $12, $12, $12, $13
    db $10, $10, $10, $10, $10, $10, $10, $11, $11, $11, $11, $12, $12, $13, $14, $14
    db $10, $10, $10, $10, $10, $10, $10, $11, $11, $11, $11, $11, $12, $12, $12, $12
    db $10, $10, $10, $10, $10, $10, $10, $11, $11, $11, $11, $12, $12, $12, $14, $14
    dw Gfx_33_5C00_ScratchCard_Art
    db $30, $5e, $60, $60, $90, $62, $c0, $64, $f0, $66


; ================================================================================================================
; Scratch_PickCardArt
; Three card pictures, each one of two at random (the choices kept in `wScratch_PickCardArt_D95B` to
; `wScratch_PickCardArt_D95D`, 0 or 2): $230 bytes of bank $33 each into $8F40, $9170 and $93A0, the sources from
; the table at `Scratch_PrizeTable_Tbl5F21` + $40 / + $44 / + $48.
; -- cross-references, generated from the code --
; Calls: Copy_FarDEtoHL, Rng_Next
; Writes: wScratch_PickCardArt_D95B, wScratch_PickCardArt_D95C, wScratch_PickCardArt_D95D
; Address taken by: Mode10_State00
; ================================================================================================================
; C: one of two card pictures at random ($D95B), $230 bytes of bank $33 into $8F40
Scratch_PickCardArt::
    ; Picture 1 of two to $8F40.
    call Rng_Next                                 ; $5F6D
    and $02                                       ; $5F70
    ld [wScratch_PickCardArt_D95B], a             ; $5F72
    ld c, a                                       ; $5F75
    ld b, $00                                     ; $5F76
    ld hl, Scratch_PrizeTable_Tbl5F21 + $40       ; $5F78
    add hl, bc                                    ; $5F7B
    ld e, [hl]                                    ; $5F7C
    inc hl                                        ; $5F7D
    ld d, [hl]                                    ; $5F7E
    ld hl, $8f40                                  ; $5F7F
    ld bc, $0230                                  ; $5F82
    ld a, $33                                     ; $5F85
    call Copy_FarDEtoHL                           ; $5F87

    ; Picture 2 to $9170.
    call Rng_Next                                 ; $5F8A
    and $02                                       ; $5F8D
    ld [wScratch_PickCardArt_D95C], a             ; $5F8F
    ld c, a                                       ; $5F92
    ld b, $00                                     ; $5F93
    ld hl, Scratch_PrizeTable_Tbl5F21 + $44       ; $5F95
    add hl, bc                                    ; $5F98
    ld e, [hl]                                    ; $5F99
    inc hl                                        ; $5F9A
    ld d, [hl]                                    ; $5F9B
    ld hl, $9170                                  ; $5F9C
    ld bc, $0230                                  ; $5F9F
    ld a, $33                                     ; $5FA2
    call Copy_FarDEtoHL                           ; $5FA4

    ; Picture 3 to $93A0.
    call Rng_Next                                 ; $5FA7
    and $02                                       ; $5FAA
    ld [wScratch_PickCardArt_D95D], a             ; $5FAC
    ld c, a                                       ; $5FAF
    ld b, $00                                     ; $5FB0
    ld hl, Scratch_PrizeTable_Tbl5F21 + $48       ; $5FB2
    add hl, bc                                    ; $5FB5
    ld e, [hl]                                    ; $5FB6
    inc hl                                        ; $5FB7
    ld d, [hl]                                    ; $5FB8
    ld hl, $93a0                                  ; $5FB9
    ld bc, $0230                                  ; $5FBC
    ld a, $33                                     ; $5FBF
    call Copy_FarDEtoHL                           ; $5FC1
    jp Far_Return                                 ; $5FC4



; ================================================================================================================
; Scratch_ReloadCardArt
; The card picture $D95B again into $8F40.
; -- cross-references, generated from the code --
; Calls: Copy_FarDEtoHL
; Reads: wScratch_PickCardArt_D95B, wScratch_PickCardArt_D95C, wScratch_PickCardArt_D95D
; Address taken by: Mode10_State01
; ================================================================================================================
; C: the card picture $D95B again into $8F40
Scratch_ReloadCardArt::
    ; The first drawing.
    ld a, [wScratch_PickCardArt_D95B]             ; $5FC7
    ld c, a                                       ; $5FCA
    ld b, $00                                     ; $5FCB
    ld hl, Scratch_PrizeTable_Tbl5F21 + $40       ; $5FCD
    add hl, bc                                    ; $5FD0
    ld e, [hl]                                    ; $5FD1
    inc hl                                        ; $5FD2
    ld d, [hl]                                    ; $5FD3
    ld hl, $8f40                                  ; $5FD4
    ld bc, $0230                                  ; $5FD7
    ld a, $33                                     ; $5FDA
    call Copy_FarDEtoHL                           ; $5FDC

    ; The second.
    ld a, [wScratch_PickCardArt_D95C]             ; $5FDF
    ld c, a                                       ; $5FE2
    ld b, $00                                     ; $5FE3
    ld hl, Scratch_PrizeTable_Tbl5F21 + $44       ; $5FE5
    add hl, bc                                    ; $5FE8
    ld e, [hl]                                    ; $5FE9
    inc hl                                        ; $5FEA
    ld d, [hl]                                    ; $5FEB
    ld hl, $9170                                  ; $5FEC
    ld bc, $0230                                  ; $5FEF
    ld a, $33                                     ; $5FF2
    call Copy_FarDEtoHL                           ; $5FF4

    ; The third.
    ld a, [wScratch_PickCardArt_D95D]             ; $5FF7
    ld c, a                                       ; $5FFA
    ld b, $00                                     ; $5FFB
    ld hl, Scratch_PrizeTable_Tbl5F21 + $48       ; $5FFD
    add hl, bc                                    ; $6000
    ld e, [hl]                                    ; $6001
    inc hl                                        ; $6002
    ld d, [hl]                                    ; $6003
    ld hl, $93a0                                  ; $6004
    ld bc, $0230                                  ; $6007
    ld a, $33                                     ; $600A
    call Copy_FarDEtoHL                           ; $600C
    jp Far_Return                                 ; $600F



; ================================================================================================================
; Scratch_FirstMarkedSpot
; The first spot with bit 7 set into $D8F4.
; -- cross-references, generated from the code --
; Calls: Far_Call
; Writes: wMenu07_CursorUpdate_D8F4
; Takes the address of: wScratch_CursorUpdate_D952
; Address taken by: Mode10_State01
; ================================================================================================================
; C: the first spot with bit 7 set into $D8F4
Scratch_FirstMarkedSpot::
    ; The six spots, from the first.
    xor a                                         ; $6012
    ld hl, wScratch_CursorUpdate_D952             ; $6013

jr_007_6016:
    bit 7, [hl]                                   ; $6016
    jr nz, jr_007_6023                            ; $6018

    inc hl                                        ; $601A
    inc a                                         ; $601B
    cp $06                                        ; $601C
    jr nz, jr_007_6016                            ; $601E

    jp Far_Return                                 ; $6020


    ; The cursor there, and the script that draws it.
jr_007_6023:
    ld [wMenu07_CursorUpdate_D8F4], a             ; $6023
    ld de, Script_01_5046_Puzzle15_ScriptSetPtrByItem + $C ; $6026
    ld b, BANK(ScriptSlots_Add)                   ; $6029
    ld hl, ScriptSlots_Add                        ; $602B
    call Far_Call                                 ; $602E
    jp Far_Return                                 ; $6031



; ================================================================================================================
; Scratch_DrawSpots
; For spot 5 down to 0: the prize (low nibble) into $D95F and its drawing.
; -- cross-references, generated from the code --
; Calls: Far_Call
; Writes: wMenu07_CursorUpdate_D8F4, wScratch_CursorUpdate_D95F
; Takes the address of: wScratch_CursorUpdate_D952
; Address taken by: Mode10_State03
; ================================================================================================================
; C: for spot 5 down to 0: the prize (low nibble) into $D95F and its drawing; runs on its screen (10:03) in the core
; replays (trace/entry_modes_kitty.csv); code read
Scratch_DrawSpots::
    ; The six spots, from the last.
    ld a, $05                                     ; $6034

    ; The prize of the spot.
jr_007_6036:
    push af                                       ; $6036
    ld [wMenu07_CursorUpdate_D8F4], a             ; $6037
    ld c, a                                       ; $603A
    ld b, $00                                     ; $603B
    ld hl, wScratch_CursorUpdate_D952             ; $603D
    add hl, bc                                    ; $6040
    ld a, [hl]                                    ; $6041
    and $0f                                       ; $6042
    ld [wScratch_CursorUpdate_D95F], a            ; $6044

    ; The script that draws it, one spot a frame.
    ld de, Script_01_5046_Puzzle15_ScriptSetPtrByItem + $C ; $6047
    ld b, BANK(ScriptSlots_Add)                   ; $604A
    ld hl, ScriptSlots_Add                        ; $604C
    call Far_Call                                 ; $604F
    rst Rst08_WaitVBlank                          ; $6052
    pop af                                        ; $6053
    dec a                                         ; $6054
    cp $ff                                        ; $6055
    jr nz, jr_007_6036                            ; $6057

    jp Far_Return                                 ; $6059



; ================================================================================================================
; Mode10_State00
; The scratch card (mode $10, bought from the Kitt host), a new card: objects and scripts cleared, the frame
; callback; the choice flag, the cursor variables and the prize (`wMode0F_State0F_D93F`, `wMode10_State03_D940`)
; cleared, the cursor on 1; the card photos loaded (`Sram_LoadCardPhotos`), the spots cleared and dealt
; (`Scratch_ClearSpots`, `Scratch_DealSpots`) and the card's picture chosen (`Scratch_PickCardArt`); two far
; copies, the music, the LCD; the objects (one more when `Scratch_HasPrize3` finds that symbol on the card), the
; cursor and the spots; a fade in to state 2.
; -- cross-references, generated from the code --
; Calls: Copy_FarInline, Fade_GoTo, Far_Call, Lcd_Off, Lcd_SetupInline, Oam_ClearShadow, Object_Create,
;     Serial_SetFarCallback
; Writes: wMenu07_CursorUpdate_D8F4, wMode0F_State0F_D93F, wMode10_State03_D940, wObjResult,
;     wScratch_CursorUpdate_D95E, wSndMusicReq
; Listed in: Mode10_StateTable
; ================================================================================================================
; C: handler of state $00 of mode $10 (word 0 of Mode10_StateTable)
Mode10_State00::
    di                                            ; $605C

    ; Objects and scripts cleared with the LCD off; the frame callback.
    call Lcd_Off                                  ; $605D
    call Oam_ClearShadow                          ; $6060
    ld b, BANK(Objects_ClearAll)                  ; $6063
    ld hl, Objects_ClearAll                       ; $6065
    call Far_Call                                 ; $6068
    ld b, BANK(ScriptSlots_Clear)                 ; $606B
    ld hl, ScriptSlots_Clear                      ; $606D
    call Far_Call                                 ; $6070
    call Serial_SetFarCallback                    ; $6073

    dwb Frame_UpdateAll

    xor a                                         ; $6079
    ld [wObjResult], a                            ; $607A
    ld [wScratch_CursorUpdate_D95E], a            ; $607D
    ld [wMode0F_State0F_D93F], a                  ; $6080
    ld [wMode10_State03_D940], a                  ; $6083
    ld a, $01                                     ; $6086
    ld [wMenu07_CursorUpdate_D8F4], a             ; $6088

    ; The card photos, the spots cleared and dealt, the card's art picked.
    ld b, BANK(Sram_LoadCardPhotos)               ; $608B
    ld hl, Sram_LoadCardPhotos                    ; $608D
    call Far_Call                                 ; $6090
    ld b, BANK(Scratch_ClearSpots)                ; $6093
    ld hl, Scratch_ClearSpots                     ; $6095
    call Far_Call                                 ; $6098
    ld b, BANK(Scratch_DealSpots)                 ; $609B
    ld hl, Scratch_DealSpots                      ; $609D
    call Far_Call                                 ; $60A0
    ld b, BANK(Scratch_PickCardArt)               ; $60A3
    ld hl, Scratch_PickCardArt                    ; $60A5
    call Far_Call                                 ; $60A8

    ; Tiles and map; the music and the LCD.
    call Copy_FarInline                           ; $60AB

    dwb Gfx_23_4E00_Mode10_ScratchCard_State02
    db $00, $80, $50, $0d

    call Copy_FarInline                           ; $60B5

    dwb Map_13_7B00_Mode10_ScratchCard_State00
    db $00, $98, $40, $02

    push af                                       ; $60BF
    ld a, MUSIC_SCRATCH_CARD                      ; $60C0
    ld [wSndMusicReq], a                          ; $60C2
    pop af                                        ; $60C5
    call Lcd_SetupInline                          ; $60C6

    db $87, $e4, $e4, $d0, $00, $00, $00, $00, $ff, $00, $01

    ei                                            ; $60D4

    ; The objects; one more when the card holds prize 3. Fade in to the board.
    ld de, ObjScript_02_56A9_Mode10_ScratchCard_State02 + $2D ; $60D5
    call Object_Create                            ; $60D8
    ld b, BANK(Scratch_HasPrize3)                 ; $60DB
    ld hl, Scratch_HasPrize3                      ; $60DD
    call Far_Call                                 ; $60E0
    jr nc, jr_007_60eb                            ; $60E3

    ld de, ObjScript_02_5702_Mode10_ScratchCard_State02 ; $60E5
    call Object_Create                            ; $60E8

jr_007_60eb:
    ld de, ObjScript_02_54E3_Scratch_CursorUpdate + $54 ; $60EB
    call Object_Create                            ; $60EE
    ld de, ObjScript_02_5691_Mode10_ScratchCard_State03 ; $60F1
    call Object_Create                            ; $60F4
    ld b, MODE_SCRATCH_CARD                       ; $60F7
    ld c, STATE_10_SCRATCH_CARD_BOARD             ; $60F9
    call Fade_GoTo                                ; $60FB
    ret                                           ; $60FE



; ================================================================================================================
; Mode10_State01
; The same card again (after the host's second chance): as state 0 without dealing, the card's picture reloaded
; (`Scratch_ReloadCardArt`) and the cursor on the first spot already scratched (`Scratch_FirstMarkedSpot`); a fade
; in to state 2.
; -- cross-references, generated from the code --
; Calls: Copy_FarInline, Fade_GoTo, Far_Call, Lcd_Off, Lcd_SetupInline, Oam_ClearShadow, Object_Create,
;     Serial_SetFarCallback
; Writes: wObjResult, wSndMusicReq
; Listed in: Mode10_StateTable
; ================================================================================================================
; C: handler of state $01 of mode $10 (word 1 of Mode10_StateTable)
Mode10_State01::
    di                                            ; $60FF

    ; Objects and scripts cleared with the LCD off; the frame callback.
    call Lcd_Off                                  ; $6100
    call Oam_ClearShadow                          ; $6103
    ld b, BANK(Objects_ClearAll)                  ; $6106
    ld hl, Objects_ClearAll                       ; $6108
    call Far_Call                                 ; $610B
    ld b, BANK(ScriptSlots_Clear)                 ; $610E
    ld hl, ScriptSlots_Clear                      ; $6110
    call Far_Call                                 ; $6113
    call Serial_SetFarCallback                    ; $6116

    dwb Frame_UpdateAll

    xor a                                         ; $611C
    ld [wObjResult], a                            ; $611D

    ; The card photos and the same art again; tiles and map.
    ld b, BANK(Sram_LoadCardPhotos)               ; $6120
    ld hl, Sram_LoadCardPhotos                    ; $6122
    call Far_Call                                 ; $6125
    ld b, BANK(Scratch_ReloadCardArt)             ; $6128
    ld hl, Scratch_ReloadCardArt                  ; $612A
    call Far_Call                                 ; $612D
    call Copy_FarInline                           ; $6130

    dwb Gfx_23_4E00_Mode10_ScratchCard_State02
    db $00, $80, $50, $0d

    call Copy_FarInline                           ; $613A

    dwb Map_13_7B00_Mode10_ScratchCard_State00
    db $00, $98, $40, $02

    ; The cursor on the first spot still to scratch; the music and the LCD.
    ld b, BANK(Scratch_FirstMarkedSpot)           ; $6144
    ld hl, Scratch_FirstMarkedSpot                ; $6146
    call Far_Call                                 ; $6149
    push af                                       ; $614C
    ld a, MUSIC_SCRATCH_CARD                      ; $614D
    ld [wSndMusicReq], a                          ; $614F
    pop af                                        ; $6152
    call Lcd_SetupInline                          ; $6153

    db $87, $e4, $e4, $d0, $00, $00, $00, $00, $ff, $00, $09

    ei                                            ; $6161

    ; The objects; one more when the card holds prize 3. Fade in to the board.
    ld de, ObjScript_02_56A9_Mode10_ScratchCard_State02 + $2D ; $6162
    call Object_Create                            ; $6165
    ld b, BANK(Scratch_HasPrize3)                 ; $6168
    ld hl, Scratch_HasPrize3                      ; $616A
    call Far_Call                                 ; $616D
    jr nc, jr_007_6178                            ; $6170

    ld de, ObjScript_02_5702_Mode10_ScratchCard_State02 ; $6172
    call Object_Create                            ; $6175

jr_007_6178:
    ld de, ObjScript_02_54E3_Scratch_CursorUpdate + $54 ; $6178
    call Object_Create                            ; $617B
    ld de, ObjScript_02_5691_Mode10_ScratchCard_State03 ; $617E
    call Object_Create                            ; $6181
    ld b, MODE_SCRATCH_CARD                       ; $6184
    ld c, STATE_10_SCRATCH_CARD_BOARD             ; $6186
    call Fade_GoTo                                ; $6188
    ret                                           ; $618B



; ================================================================================================================
; Mode10_State02
; Scratching (the cursor's object script): bit 1 of the choice flag (leaving) plays a sound and returns to the
; Kitt host (mode $0E state 1) with its next line in `wMode0E_State1E_D943` = $1C; bit 2 (two spots scratched)
; goes to state 3.
; -- cross-references, generated from the code --
; Calls: Fade_GoToB
; Reads: wObjResult
; Writes: hState, wMode0E_State1E_D943, wSndSfx1
; Listed in: Mode10_StateTable
; ================================================================================================================
; C: handler of state $02 of mode $10 (word 2 of Mode10_StateTable)
Mode10_State02::
    ; Leaving: a sound.
    ld a, [wObjResult]                            ; $618C
    bit 1, a                                      ; $618F
    jr z, jr_007_61a7                             ; $6191

    push af                                       ; $6193
    ld a, SFX1_1A                                 ; $6194
    ld [wSndSfx1], a                              ; $6196

    ; The host, with line $1C.
    pop af                                        ; $6199
    ld a, $1c                                     ; $619A
    ld [wMode0E_State1E_D943], a                  ; $619C
    ld b, MODE_KITT_GAMES_HOST                    ; $619F
    ld c, $01                                     ; $61A1
    call Fade_GoToB                               ; $61A3
    ret                                           ; $61A6


    ; Two spots scratched: the result.
jr_007_61a7:
    ld a, [wObjResult]                            ; $61A7
    bit 2, a                                      ; $61AA
    jr z, jr_007_61b2                             ; $61AC

    ld a, $03                                     ; $61AE
    ldh [hState], a                               ; $61B0

jr_007_61b2:
    ret                                           ; $61B2



; ================================================================================================================
; Mode10_State03
; The two spots scratched (found from both ends, `Scratch_FindMarkedFwd` / `Scratch_FindMarkedBack`): the same
; symbol wins, its prize from `Mode10_State03_Tbl623A` (2 bytes a symbol) into `wMode0F_State0F_D93F` /
; `wMode10_State03_D940`, both symbols shown by two objects (`Scratch_PrizeWord`), the spots redrawn, a sound,
; state 4; different symbols lose (prize cleared, the other two objects, another sound), state 5.
; -- cross-references, generated from the code --
; Calls: Far_Call, Object_CreateWithParam, Scratch_FindMarkedBack, Scratch_FindMarkedFwd, Scratch_PrizeWord
; Writes: hState, wMode0F_State0F_D93F, wMode10_State03_D940, wSndSfx1
; Listed in: Mode10_StateTable
; ================================================================================================================
; C: handler of state $03 of mode $10 (word 3 of Mode10_StateTable)
Mode10_State03::
    call Scratch_FindMarkedFwd                    ; $61B3
    and $0f                                       ; $61B6
    swap a                                        ; $61B8
    or b                                          ; $61BA
    ld e, a                                       ; $61BB
    call Scratch_FindMarkedBack                   ; $61BC
    and $0f                                       ; $61BF
    ld c, a                                       ; $61C1
    swap a                                        ; $61C2
    or b                                          ; $61C4
    ld d, a                                       ; $61C5
    ld a, e                                       ; $61C6
    swap a                                        ; $61C7
    and $0f                                       ; $61C9

    ; The same symbol on both spots: a prize.
    cp c                                          ; $61CB
    jr nz, jr_007_6209                            ; $61CC

    sla a                                         ; $61CE
    ld c, a                                       ; $61D0
    ld b, $00                                     ; $61D1
    ld hl, Mode10_State03_Tbl623A                 ; $61D3
    add hl, bc                                    ; $61D6
    ld a, [hl+]                                   ; $61D7
    ld [wMode0F_State0F_D93F], a                  ; $61D8
    ld a, [hl+]                                   ; $61DB
    ld [wMode10_State03_D940], a                  ; $61DC
    push de                                       ; $61DF
    ld a, e                                       ; $61E0
    call Scratch_PrizeWord                        ; $61E1
    ld de, ObjScript_02_56A9_Mode10_ScratchCard_State02 ; $61E4
    call Object_CreateWithParam                   ; $61E7
    pop de                                        ; $61EA
    ld a, d                                       ; $61EB
    call Scratch_PrizeWord                        ; $61EC
    ld de, ObjScript_02_56A9_Mode10_ScratchCard_State02 ; $61EF
    call Object_CreateWithParam                   ; $61F2
    ld b, BANK(Scratch_DrawSpots)                 ; $61F5
    ld hl, Scratch_DrawSpots                      ; $61F7
    call Far_Call                                 ; $61FA
    push af                                       ; $61FD
    ld a, SFX1_2F                                 ; $61FE
    ld [wSndSfx1], a                              ; $6200
    pop af                                        ; $6203
    ld a, $04                                     ; $6204
    ldh [hState], a                               ; $6206
    ret                                           ; $6208


jr_007_6209:
    xor a                                         ; $6209
    ld [wMode0F_State0F_D93F], a                  ; $620A
    ld [wMode10_State03_D940], a                  ; $620D
    push de                                       ; $6210
    ld a, e                                       ; $6211
    call Scratch_PrizeWord                        ; $6212
    ld de, ObjScript_02_56A9_Mode10_ScratchCard_State02 + $D ; $6215
    call Object_CreateWithParam                   ; $6218
    pop de                                        ; $621B
    ld a, d                                       ; $621C
    call Scratch_PrizeWord                        ; $621D
    ld de, ObjScript_02_56A9_Mode10_ScratchCard_State02 + $D ; $6220
    call Object_CreateWithParam                   ; $6223
    ld b, BANK(Scratch_DrawSpots)                 ; $6226
    ld hl, Scratch_DrawSpots                      ; $6228
    call Far_Call                                 ; $622B
    push af                                       ; $622E
    ld a, SFX1_10                                 ; $622F
    ld [wSndSfx1], a                              ; $6231
    pop af                                        ; $6234
    ld a, $05                                     ; $6235
    ldh [hState], a                               ; $6237
    ret                                           ; $6239



; ================================================================================================================
; Mode10_State03_Tbl623A
; -- cross-references, generated from the code --
; Data: 8 bytes
; Shown on: mode $10 state $03
; Address taken by: Mode10_State03
; ================================================================================================================
; C: named by the code of Mode10_State03 (07:61D3); read in the runs by Mode10_State03; first read on the screen
; Mode10_ScratchCard_State03 (trace/read_screens_kitty*.npz)
Mode10_State03_Tbl623A::
    db $20, $00, $40, $00, $60, $00, $00, $01


; ================================================================================================================
; Scratch_FindMarkedFwd
; B = index of the first spot of $D952 with bit 7 set (NZ), searching up.
; -- cross-references, generated from the code --
; Called by: Mode10_State03
; Takes the address of: wScratch_CursorUpdate_D952
; ================================================================================================================
; C: B = index of the first spot of $D952 with bit 7 set (NZ), searching up
Scratch_FindMarkedFwd::
    ld c, $06                                     ; $6242
    ld b, $00                                     ; $6244
    ld hl, wScratch_CursorUpdate_D952             ; $6246

jr_007_6249:
    ld a, [hl+]                                   ; $6249
    bit 7, a                                      ; $624A
    ret nz                                        ; $624C

    inc b                                         ; $624D
    dec c                                         ; $624E
    jr nz, jr_007_6249                            ; $624F


; ================================================================================================================
; Scratch_FindMarkedBack
; The same searching down from $D957.
; -- cross-references, generated from the code --
; Called by: Mode10_State03
; Takes the address of: wScratch_FindMarkedBack_D957
; ================================================================================================================
; C: the same searching down from $D957
Scratch_FindMarkedBack::
    ld c, $06                                     ; $6251
    ld b, $05                                     ; $6253
    ld hl, wScratch_FindMarkedBack_D957           ; $6255

jr_007_6258:
    ld a, [hl-]                                   ; $6258
    bit 7, a                                      ; $6259
    ret nz                                        ; $625B

    dec b                                         ; $625C
    dec c                                         ; $625D
    jr nz, jr_007_6258                            ; $625E


; ================================================================================================================
; Scratch_PrizeWord
; BC = word (A & $F) of 07:626F.
; -- cross-references, generated from the code --
; Called by: Mode10_State03
; ================================================================================================================
; C: BC = word (A & $F) of 07:626F
Scratch_PrizeWord::
    and $0f                                       ; $6260
    sla a                                         ; $6262
    ld c, a                                       ; $6264
    ld b, $00                                     ; $6265
    ld hl, Scratch_PrizeWord_Tbl626F              ; $6267
    add hl, bc                                    ; $626A
    ld c, [hl]                                    ; $626B
    inc hl                                        ; $626C
    ld b, [hl]                                    ; $626D
    ret                                           ; $626E



; ================================================================================================================
; Scratch_PrizeWord_Tbl626F
; -- cross-references, generated from the code --
; Data: 12 bytes
; Shown on: mode $10 state $03
; Address taken by: Scratch_PrizeWord
; ================================================================================================================
; C: named by the code of Scratch_PrizeWord (07:6267); read in the runs by Scratch_PrizeWord; first read on the screen
; Mode10_ScratchCard_State03 (trace/read_screens_kitty*.npz)
Scratch_PrizeWord_Tbl626F::
    db $10, $08, $40, $08, $70, $08, $10, $50, $40, $50, $70, $50


; ================================================================================================================
; Mode10_State04
; A win: when the objects are done (bit 3 of the choice flag), the Kitt host (mode $0E state 1) with its next line
; in `wMode0E_State1E_D943`: $2C when the second prize byte is 1, $30 when the first is $60, otherwise $14.
; -- cross-references, generated from the code --
; Calls: Fade_GoToB
; Reads: wMode0F_State0F_D93F, wMode10_State03_D940, wObjResult
; Writes: wMode0E_State1E_D943
; Listed in: Mode10_StateTable
; ================================================================================================================
; C: handler of state $04 of mode $10 (word 4 of Mode10_StateTable)
Mode10_State04::
    ; The animation first.
    ld a, [wObjResult]                            ; $627B
    bit 3, a                                      ; $627E
    jr z, jr_007_62a5                             ; $6280

    ; The line of the host depends on the prize.
    ld a, [wMode10_State03_D940]                  ; $6282
    cp $01                                        ; $6285
    jr nz, jr_007_628d                            ; $6287

    ld a, $2c                                     ; $6289
    jr jr_007_629a                                ; $628B

jr_007_628d:
    ld a, [wMode0F_State0F_D93F]                  ; $628D
    cp $60                                        ; $6290
    jr nz, jr_007_6298                            ; $6292

    ld a, $30                                     ; $6294
    jr jr_007_629a                                ; $6296

jr_007_6298:
    ld a, $14                                     ; $6298

    ; The host.
jr_007_629a:
    ld [wMode0E_State1E_D943], a                  ; $629A
    ld b, MODE_KITT_GAMES_HOST                    ; $629D
    ld c, $01                                     ; $629F
    call Fade_GoToB                               ; $62A1
    ret                                           ; $62A4


jr_007_62a5:
    ret                                           ; $62A5



; ================================================================================================================
; Mode10_State05
; A loss: when the objects are done (bit 3), the Kitt host (mode $0E state 1) with its next line in
; `wMode0E_State1E_D943` = $20 (the host may offer a second chance, roms/hello_kitty/README.md, The scratch card's
; three rare texts).
; -- cross-references, generated from the code --
; Calls: Fade_GoToB
; Reads: wObjResult
; Writes: wMode0E_State1E_D943
; Listed in: Mode10_StateTable
; ================================================================================================================
; C: handler of state $05 of mode $10 (word 5 of Mode10_StateTable)
Mode10_State05::
    ld a, [wObjResult]                            ; $62A6
    bit 3, a                                      ; $62A9
    jr z, jr_007_62ba                             ; $62AB

    ld a, $20                                     ; $62AD
    ld [wMode0E_State1E_D943], a                  ; $62AF
    ld b, MODE_KITT_GAMES_HOST                    ; $62B2
    ld c, $01                                     ; $62B4
    call Fade_GoToB                               ; $62B6
    ret                                           ; $62B9


jr_007_62ba:
    ret                                           ; $62BA



; ================================================================================================================
; Mode10_ScratchCard
; ModeTable entry $10: BGB screen 10:02 (scratch card board).
; -- cross-references, generated from the code --
; Calls: JumpTable_ByA
; Reads: hState
; Listed in: ModeTable
; ================================================================================================================
; C: ModeTable entry $10: BGB screen 10:02 (scratch card board)
Mode10_ScratchCard::
    ldh a, [hState]                               ; $62BB
    ld hl, Mode10_StateTable                      ; $62BD
    call JumpTable_ByA                            ; $62C0
    jp Far_Return                                 ; $62C3



; ================================================================================================================
; Mode10_StateTable
; -- cross-references, generated from the code --
; Data: 185 bytes
; Address taken by: Mode10_ScratchCard
; ================================================================================================================
; C: state table of mode $10, read by $0189 with hFF8E
Mode10_StateTable::
    dw Mode10_State00
    dw Mode10_State01
    dw Mode10_State02
    dw Mode10_State03
    dw Mode10_State04
    dw Mode10_State05

    db $fd, $25, $02, $09, $0e, $86, $67, $a6, $a0, $9c, $a4, $18, $86, $86, $86, $fd
    db $31, $e7, $eb, $9b, $8e, $7f, $31, $86, $1c, $27, $ff, $fd, $01, $4b, $05, $01
    db $86, $e8, $eb, $b4, $d0, $db, $db, $3c, $25, $27, $fd, $00, $0e, $2f, $3f, $1f
    db $2a, $7c, $ff, $fd, $40, $2b, $3f, $00, $0e, $43, $7c, $86, $86, $86, $86, $86
    db $86, $86, $fd, $ff, $fd, $9b, $6c, $7f, $2e, $86, $02, $36, $05, $0b, $12, $86
    db $86, $86, $86, $fd, $22, $13, $15, $22, $40, $0d, $41, $05, $2f, $0d, $01, $3c
    db $25, $27, $ff, $fd, $19, $23, $07, $3f, $06, $0f, $28, $86, $0f, $07, $0a, $2f
    db $86, $86, $fd, $b4, $d0, $db, $db, $2e, $86, $00, $35, $2a, $25, $27, $ff, $fd
    db $0e, $2b, $38, $4c, $00, $86, $32, $2f, $41, $4b, $12, $7b, $86, $86, $fd, $ff
    db $fd, $04, $23, $4b, $7c, $86, $86, $86, $86, $86, $86, $86, $86, $86, $86, $fd
    db $b4, $d0, $db, $db, $32, $86, $0f, $29, $14, $01, $25, $27, $ff


; ================================================================================================================
; KittHost_TextStep_Tbl637F
; -- cross-references, generated from the code --
; Data: 22 bytes
; Shown on: mode $0E state $00
; Listed in: Mode0E_State00_Tbl668C
; ================================================================================================================
; C: a text script of the Kitt host, read by KittHost_TextStep (a word of Mode0E_State00_Tbl668C points to it); kept
; as a label since the puzzle runs joined the read spans 07:62C6-6476 into one block
KittHost_TextStep_Tbl637F::
    db $fd, $0e, $2b, $38, $4c, $00, $86, $1e, $0f, $06, $12, $17, $27, $86, $86, $fd
    db $96, $56, $96, $56, $7b, $ff


; ================================================================================================================
; KittHost_TextStep_Tbl6395
; -- cross-references, generated from the code --
; Data: 89 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: the 15 puzzle's text script of the Kitt host (the word at 07:669C of Mode0E_State00_Tbl668C), read by
; KittHost_TextStep since the puzzle runs (tools/kitty_puzzle.py); was Mode0E_State00_Tbl668C_Entry6395, never read
KittHost_TextStep_Tbl6395::
    db $fd, $04, $21, $3f, $13, $02, $7b, $7b, $86, $86, $86, $86, $86, $86, $86, $fd
    db $fa, $f9, $f8, $b4, $d0, $db, $db, $86, $9d, $80, $8f, $84, $68, $7b, $ff, $fd
    db $0e, $2b, $05, $28, $86, $56, $7d, $61, $68, $eb, $1e, $01, $86, $86, $fd, $05
    db $2f, $0d, $01, $86, $04, $21, $3f, $13, $02, $7b, $ff, $fd, $11, $33, $05, $28
    db $86, $00, $0f, $28, $0b, $07, $86, $86, $86, $86, $fd, $4f, $5a, $76, $7d, $4f
    db $86, $32, $03, $28, $44, $2a, $25, $27, $ff


; ================================================================================================================
; KittHost_TextStep_Tbl63EE
; -- cross-references, generated from the code --
; Data: 53 bytes
; Shown on: mode $0E state $00
; Listed in: Mode0E_State00_Tbl668C
; ================================================================================================================
; C: a text script of the Kitt host, read by KittHost_TextStep; kept as a label since the puzzle runs joined the read
; spans
KittHost_TextStep_Tbl63EE::
    db $fd, $1e, $3c, $86, $13, $10, $4d, $02, $3c, $08, $40, $86, $86, $86, $86, $fd
    db $23, $21, $10, $4c, $02, $18, $7c, $ff, $fd, $9d, $7e, $84, $68, $0b, $0f, $29
    db $86, $0b, $4c, $0b, $2f, $2e, $86, $fd, $13, $4b, $0f, $29, $0c, $2a, $13, $86
    db $01, $01, $25, $27, $ff


; ================================================================================================================
; KittHost_TextStep_Tbl6423
; -- cross-references, generated from the code --
; Data: binary (344 bytes, INCBIN)
; Shown on: mode $0E state $00
; Listed in: Mode0E_State00_Tbl668C
; ================================================================================================================
; C: a text script of the Kitt host, read by KittHost_TextStep; kept as a label since the puzzle runs joined the read
; spans
KittHost_TextStep_Tbl6423::
    INCBIN "data/bank_07/KittHost_TextStep_Tbl6423.bin" ; $6423, 344 bytes

; ================================================================================================================
; KittHost_TextStep
; When hFF9D bit 0 is clear: the text of entry [$D946] of the pointer table [$D944].
; -- cross-references, generated from the code --
; Called by: Mode0E_State03
; Reads: hFrameCounter, wKittHost_TextStep_D944, wKittHost_TextStep_D945, wKittHost_TextStep_D946,
;     wKittHost_TextStep_D947
; ================================================================================================================
; C: when hFF9D bit 0 is clear: the text of entry [$D946] of the pointer table [$D944]; runs on its screen (0E:03) in
; the core replays (trace/entry_modes_kitty.csv); code read
KittHost_TextStep::
    ldh a, [hFrameCounter]                        ; $657B
    and $01                                       ; $657D
    ret nz                                        ; $657F

    ; The line's text from the host's pointer table.
jr_007_6580:
    ld a, [wKittHost_TextStep_D946]               ; $6580
    sla a                                         ; $6583
    ld c, a                                       ; $6585
    ld b, $00                                     ; $6586
    ld a, [wKittHost_TextStep_D944]               ; $6588
    ld l, a                                       ; $658B
    ld a, [wKittHost_TextStep_D945]               ; $658C
    ld h, a                                       ; $658F
    add hl, bc                                    ; $6590
    ld a, [hl+]                                   ; $6591
    ld h, [hl]                                    ; $6592
    ld l, a                                       ; $6593
    ld a, [wKittHost_TextStep_D947]               ; $6594
    ld c, a                                       ; $6597
    ld b, $00                                     ; $6598
    add hl, bc                                    ; $659A
    ld a, [hl]                                    ; $659B
    cp $ff                                        ; $659C
    jp z, Jump_007_65ec                           ; $659E

    cp $fe                                        ; $65A1
    jp z, Jump_007_65c2                           ; $65A3

    cp $fd                                        ; $65A6
    jp z, Jump_007_65d7                           ; $65A8

    cp $fb                                        ; $65AB
    jp z, Jump_007_65ee                           ; $65AD

    cp $fa                                        ; $65B0
    jp z, Jump_007_65f5                           ; $65B2

    cp $f9                                        ; $65B5
    jp z, Jump_007_6600                           ; $65B7

    cp $f8                                        ; $65BA
    jp z, Jump_007_6607                           ; $65BC

    jp Jump_007_660e                              ; $65BF



; ================================================================================================================
; Jump_007_65c2
; -- cross-references, generated from the code --
; Jumped to from: KittHost_TextStep
; Writes: wMode14_State01_D8EF, wMode14_State01_D8F0, wMode14_State01_D8F1
; Takes the address of: wKittHost_TextStep_D947
; ================================================================================================================
Jump_007_65c2:
    ld hl, wKittHost_TextStep_D947                ; $65C2
    inc [hl]                                      ; $65C5
    ld a, Gfx_11_4000_Mode0B_NameCardEdit_State08 & $FF ; $65C6
    ld [wMode14_State01_D8EF], a                  ; $65C8
    ld a, (Gfx_11_4000_Mode0B_NameCardEdit_State08 >> 8) & $FF ; $65CB
    ld [wMode14_State01_D8F0], a                  ; $65CD
    ld a, BANK(Gfx_11_4000_Mode0B_NameCardEdit_State08) ; $65D0
    ld [wMode14_State01_D8F1], a                  ; $65D2
    jr jr_007_6580                                ; $65D5


; ================================================================================================================
; Jump_007_65d7
; -- cross-references, generated from the code --
; Jumped to from: KittHost_TextStep
; Writes: wMode14_State01_D8EF, wMode14_State01_D8F0, wMode14_State01_D8F1
; Takes the address of: wKittHost_TextStep_D947
; ================================================================================================================
Jump_007_65d7:
    ld hl, wKittHost_TextStep_D947                ; $65D7
    inc [hl]                                      ; $65DA
    ld a, (Gfx_12_5FE0_Mode0B_NameCardEdit_State08 + $20) & $FF ; $65DB
    ld [wMode14_State01_D8EF], a                  ; $65DD
    ld a, ((Gfx_12_5FE0_Mode0B_NameCardEdit_State08 + $20) >> 8) & $FF ; $65E0
    ld [wMode14_State01_D8F0], a                  ; $65E2
    ld a, BANK(Gfx_12_5FE0_Mode0B_NameCardEdit_State08) ; $65E5
    ld [wMode14_State01_D8F1], a                  ; $65E7
    jr jr_007_6580                                ; $65EA


; ================================================================================================================
; Jump_007_65ec
; -- cross-references, generated from the code --
; Jumped to from: KittHost_TextStep
; ================================================================================================================
Jump_007_65ec:
    xor a                                         ; $65EC
    ret                                           ; $65ED



; ================================================================================================================
; Jump_007_65ee
; -- cross-references, generated from the code --
; Jumped to from: KittHost_TextStep
; Reads: wMode10_State03_D940
; ================================================================================================================
Jump_007_65ee:
    ; Control codes insert the prize's digits.
    ld a, [wMode10_State03_D940]                  ; $65EE
    swap a                                        ; $65F1
    jr jr_007_660a                                ; $65F3


; ================================================================================================================
; Jump_007_65f5
; -- cross-references, generated from the code --
; Jumped to from: KittHost_TextStep
; Reads: wMode10_State03_D940
; ================================================================================================================
Jump_007_65f5:
    ld a, [wMode10_State03_D940]                  ; $65F5
    and $0f                                       ; $65F8
    jr nz, jr_007_660a                            ; $65FA

    ld a, $86                                     ; $65FC
    jr jr_007_660e                                ; $65FE


; ================================================================================================================
; Jump_007_6600
; -- cross-references, generated from the code --
; Jumped to from: KittHost_TextStep
; Reads: wMode0F_State0F_D93F
; ================================================================================================================
Jump_007_6600:
    ld a, [wMode0F_State0F_D93F]                  ; $6600
    swap a                                        ; $6603
    jr jr_007_660a                                ; $6605


; ================================================================================================================
; Jump_007_6607
; -- cross-references, generated from the code --
; Jumped to from: KittHost_TextStep
; Reads: wMode0F_State0F_D93F
; ================================================================================================================
Jump_007_6607:
    ld a, [wMode0F_State0F_D93F]                  ; $6607

jr_007_660a:
    and $0f                                       ; $660A
    add $e6                                       ; $660C


; ================================================================================================================
; Jump_007_660e
; -- cross-references, generated from the code --
; Jumped to from: KittHost_TextStep
; Calls: Vram_CopyHBlankFar
; Reads: wKittHost_TextStep_D947, wKittHost_TextStep_D948, wMode14_State01_D8EF, wMode14_State01_D8F0,
;     wMode14_State01_D8F1
; Writes: wKittHost_TextStep_D947, wKittHost_TextStep_D948
; ================================================================================================================
Jump_007_660e:
jr_007_660e:
    ld c, a                                       ; $660E
    ld b, $00                                     ; $660F
    sla c                                         ; $6611
    rl b                                          ; $6613
    sla c                                         ; $6615
    rl b                                          ; $6617
    sla c                                         ; $6619
    rl b                                          ; $661B
    sla c                                         ; $661D
    rl b                                          ; $661F
    sla c                                         ; $6621
    rl b                                          ; $6623

    ; A character: its glyph copied to the next tile of the text area.
    ld a, [wMode14_State01_D8EF]                  ; $6625
    ld l, a                                       ; $6628
    ld a, [wMode14_State01_D8F0]                  ; $6629
    ld h, a                                       ; $662C
    add hl, bc                                    ; $662D
    ld e, l                                       ; $662E
    ld d, h                                       ; $662F
    ld a, [wKittHost_TextStep_D948]               ; $6630
    and $1f                                       ; $6633
    ld c, a                                       ; $6635
    ld b, $00                                     ; $6636
    sla c                                         ; $6638
    rl b                                          ; $663A
    sla c                                         ; $663C
    rl b                                          ; $663E
    sla c                                         ; $6640
    rl b                                          ; $6642
    sla c                                         ; $6644
    rl b                                          ; $6646
    sla c                                         ; $6648
    rl b                                          ; $664A
    ld hl, $9480                                  ; $664C
    add hl, bc                                    ; $664F
    ld bc, $0020                                  ; $6650
    ld a, [wMode14_State01_D8F1]                  ; $6653
    call Vram_CopyHBlankFar                       ; $6656
    ld a, [wKittHost_TextStep_D947]               ; $6659
    inc a                                         ; $665C
    ld [wKittHost_TextStep_D947], a               ; $665D
    ld a, [wKittHost_TextStep_D948]               ; $6660
    inc a                                         ; $6663
    ld [wKittHost_TextStep_D948], a               ; $6664
    ret                                           ; $6667



; ================================================================================================================
; KittHost_SetTextPtr
; $D941-$D942 = DE.
; -- cross-references, generated from the code --
; Called by: Mode0E_State00, Mode0E_State01
; Writes: wKittHost_SetTextPtr_D941, wKittHost_SetTextPtr_D942
; ================================================================================================================
; C: $D941-$D942 = DE
KittHost_SetTextPtr::
    ld a, e                                       ; $6668
    ld [wKittHost_SetTextPtr_D941], a             ; $6669
    ld a, d                                       ; $666C
    ld [wKittHost_SetTextPtr_D942], a             ; $666D
    ret                                           ; $6670



; ================================================================================================================
; KittHost_SetTablePtr
; $D944-$D945 = DE.
; -- cross-references, generated from the code --
; Called by: Mode0E_State00, Mode0E_State01
; Writes: wKittHost_TextStep_D944, wKittHost_TextStep_D945
; ================================================================================================================
; C: $D944-$D945 = DE
KittHost_SetTablePtr::
    ld a, e                                       ; $6671
    ld [wKittHost_TextStep_D944], a               ; $6672
    ld a, d                                       ; $6675
    ld [wKittHost_TextStep_D945], a               ; $6676
    ret                                           ; $6679



; ================================================================================================================
; KittHost_NextTextByte
; A = byte [$D943] of the text [$D941], $D943 + 1.
; -- cross-references, generated from the code --
; Called by: Mode0E_State02, Mode0E_State03, Mode0E_State05
; Reads: wKittHost_SetTextPtr_D941, wKittHost_SetTextPtr_D942
; Takes the address of: wMode0E_State1E_D943
; ================================================================================================================
; C: A = byte [$D943] of the text [$D941], $D943 + 1
KittHost_NextTextByte::
    ld hl, wMode0E_State1E_D943                   ; $667A
    ld c, [hl]                                    ; $667D
    ld b, $00                                     ; $667E
    inc [hl]                                      ; $6680
    ld a, [wKittHost_SetTextPtr_D941]             ; $6681
    ld l, a                                       ; $6684
    ld a, [wKittHost_SetTextPtr_D942]             ; $6685
    ld h, a                                       ; $6688
    add hl, bc                                    ; $6689
    ld a, [hl+]                                   ; $668A
    ret                                           ; $668B



; ================================================================================================================
; Mode0E_State00_Tbl668C
; -- cross-references, generated from the code --
; Data: 156 bytes
; Shown on: mode $0E state $00, mode $0E state $01
; Address taken by: Mode0E_State00, Mode0E_State01
; ================================================================================================================
; C: named by the code of Mode0E_State00 (07:67A8); read in the runs by KittHost_NextTextByte, KittHost_TextStep;
; first read on the screen Mode0E_KittGamesHost_State03 (trace/read_screens_kitty*.npz)
Mode0E_State00_Tbl668C::
    db $d2, $62, $ed, $62, $05, $63, $16, $63, $35, $63, $51, $63, $62, $63
    dw KittHost_TextStep_Tbl637F
    db $95, $63, $b4, $63, $d0, $63
    dw KittHost_TextStep_Tbl63EE
    db $06, $64
    dw KittHost_TextStep_Tbl6423
    db $41, $64, $58, $64, $76, $64, $93, $64, $ac, $64, $cb, $64, $dc, $64, $f3, $64
    db $04, $65, $20, $65, $3d, $65, $5c, $65, $00, $04, $ff, $04, $01, $06, $ff, $fc
    db $02, $09, $ff, $fc, $03, $04, $ff, $10, $04, $04, $ff, $14, $05, $0b, $ff, $fc
    db $06, $04, $ff, $30, $07, $0c, $ff, $fc, $08, $0d, $ff, $fc, $09, $04, $ff, $28
    db $0a, $04, $ff, $1c, $0b, $10, $ff, $fc, $0c, $04, $ff, $1c, $00, $04, $ff, $04
    db $01, $12, $ff, $fc, $02, $15, $ff, $fc, $03, $04, $ff, $28, $04, $17, $ff, $fc
    db $05, $18, $ff, $fc, $06, $1b, $ff, $fc, $07, $1f, $ff, $fc, $08, $1d, $ff, $fc
    db $09, $15, $ff, $fc, $0a, $04, $ff, $10, $0b, $18, $ff, $fc, $0c, $18, $ff, $fc



; ================================================================================================================
; KittHost_InitScreen
; Screen off, objects and slots cleared, $D8E0 / $D946 / $D947 = 0, ...; mode $0E state $01.
; -- cross-references, generated from the code --
; Called by: Mode0E_State00, Mode0E_State01
; Calls: Copy_FarInline, Far_Call, Lcd_Off, Mem_FillWord, Oam_ClearShadow, Serial_SetFarCallback
; Writes: wKittHost_TextStep_D946, wKittHost_TextStep_D947, wKittHost_TextStep_D948, wMode14_State01_D8EF,
;     wMode14_State01_D8F0, wMode14_State01_D8F1, wObjResult
; ================================================================================================================
; C: screen off, objects and slots cleared, $D8E0 / $D946 / $D947 = 0, ...; mode $0E state $01; runs on its screen
; (0E:01) in the core replays (trace/entry_modes_kitty.csv); code read
KittHost_InitScreen::
    ; Screen off, objects and scripts cleared.
    di                                            ; $6728
    call Lcd_Off                                  ; $6729
    call Oam_ClearShadow                          ; $672C
    ld b, BANK(Objects_ClearAll)                  ; $672F
    ld hl, Objects_ClearAll                       ; $6731
    call Far_Call                                 ; $6734
    ld b, BANK(ScriptSlots_Clear)                 ; $6737
    ld hl, ScriptSlots_Clear                      ; $6739
    call Far_Call                                 ; $673C

    ; The text from its start.
    xor a                                         ; $673F
    ld [wObjResult], a                            ; $6740
    ld [wKittHost_TextStep_D946], a               ; $6743
    ld [wKittHost_TextStep_D947], a               ; $6746
    ld [wKittHost_TextStep_D948], a               ; $6749

    ; The font.
    ld a, Gfx_11_4000_Mode0B_NameCardEdit_State08 & $FF ; $674C
    ld [wMode14_State01_D8EF], a                  ; $674E
    ld a, (Gfx_11_4000_Mode0B_NameCardEdit_State08 >> 8) & $FF ; $6751
    ld [wMode14_State01_D8F0], a                  ; $6753
    ld a, BANK(Gfx_11_4000_Mode0B_NameCardEdit_State08) ; $6756
    ld [wMode14_State01_D8F1], a                  ; $6758
    call Copy_FarInline                           ; $675B

    dwb Gfx_13_5F80_KittHost_InitScreen
    db $00, $80, $00, $18

    ; The text's tiles blank.
    ld hl, $9480                                  ; $6765
    ld de, $0000                                  ; $6768
    ld bc, $0380                                  ; $676B
    call Mem_FillWord                             ; $676E

    ; The Kitts and the callback.
    ld b, BANK(Kitts_DrawAt9420)                  ; $6771
    ld hl, Kitts_DrawAt9420                       ; $6773
    call Far_Call                                 ; $6776
    call Serial_SetFarCallback                    ; $6779

    dwb Frame_UpdateAll

    ret                                           ; $677F



; ================================================================================================================
; Mode0E_State00
; The Kitt host of the 15 puzzle (mode $0E; roms/hello_kitty/README.md, The 15 puzzle): the host's screen
; (`KittHost_InitScreen`), the music, the LCD; the puzzle's texts at `07:66C0` and their table
; `Mode0E_State00_Tbl668C` (indexed by `wMode0E_State1E_D943` (the host's next line, an offset into its table),
; set by the screen that comes here); a fade in to state 2.
; -- cross-references, generated from the code --
; Calls: Copy_FarInline, Fade_GoTo, KittHost_InitScreen, KittHost_SetTablePtr, KittHost_SetTextPtr,
;     Lcd_SetupInline
; Writes: wSndMusicReq
; Listed in: Mode0E_StateTable
; ================================================================================================================
; C: handler of state $00 of mode $0E (word 0 of Mode0E_StateTable)
Mode0E_State00::
    ; The host's screen and the music.
    call KittHost_InitScreen                      ; $6780
    push af                                       ; $6783
    ld a, MUSIC_KITT_GAMES_HOST                   ; $6784
    ld [wSndMusicReq], a                          ; $6786

    ; The map and the LCD.
    pop af                                        ; $6789
    call Copy_FarInline                           ; $678A

    dwb Map_1B_6E00_Mode0E_KittGamesHost_State00
    db $00, $98, $40, $02

    call Lcd_SetupInline                          ; $6794

    db $83, $e4, $e4, $d0, $00, $00, $00, $00, $ff, $00, $01

    ; The texts of the puzzle and their table.
    ld de, Mode0E_State00_Tbl668C + $34           ; $67A2
    call KittHost_SetTextPtr                      ; $67A5
    ld de, Mode0E_State00_Tbl668C                 ; $67A8
    call KittHost_SetTablePtr                     ; $67AB

    ; The fade in.
    ei                                            ; $67AE
    ld b, MODE_KITT_GAMES_HOST                    ; $67AF
    ld c, $02                                     ; $67B1
    call Fade_GoTo                                ; $67B3
    ret                                           ; $67B6



; ================================================================================================================
; Mode0E_State01
; The Kitt host of the scratch card: as state 0 with its own music, the texts at `07:66F4` and the table at
; `07:66A6` (roms/hello_kitty/README.md, The scratch card's three rare texts); a fade in to state 2.
; -- cross-references, generated from the code --
; Calls: Copy_FarInline, Fade_GoTo, KittHost_InitScreen, KittHost_SetTablePtr, KittHost_SetTextPtr,
;     Lcd_SetupInline
; Writes: wSndMusicReq
; Listed in: Mode0E_StateTable
; ================================================================================================================
; C: handler of state $01 of mode $0E (word 1 of Mode0E_StateTable)
Mode0E_State01::
    ; The host's screen and the music.
    call KittHost_InitScreen                      ; $67B7
    push af                                       ; $67BA
    ld a, MUSIC_KITT_GAMES_HOST_0E_01             ; $67BB
    ld [wSndMusicReq], a                          ; $67BD

    ; The tiles, the map and the LCD.
    pop af                                        ; $67C0
    call Copy_FarInline                           ; $67C1

    dwb Gfx_13_7780_Mode0E_KittGamesHost_State01
    db $00, $88, $80, $03

    call Copy_FarInline                           ; $67CB

    dwb Map_1B_7600_Mode0E_KittGamesHost_State01
    db $00, $98, $40, $02

    call Lcd_SetupInline                          ; $67D5

    db $83, $e4, $e4, $d0, $00, $00, $00, $00, $ff, $00, $01

    ; The texts of the scratch card and their table.
    ld de, Mode0E_State00_Tbl668C + $68           ; $67E3
    call KittHost_SetTextPtr                      ; $67E6
    ld de, Mode0E_State00_Tbl668C + $1A           ; $67E9
    call KittHost_SetTablePtr                     ; $67EC

    ; The fade in.
    ei                                            ; $67EF
    ld b, MODE_KITT_GAMES_HOST                    ; $67F0
    ld c, $02                                     ; $67F2
    call Fade_GoTo                                ; $67F4
    ret                                           ; $67F7



; ================================================================================================================
; Mode0E_State02
; Starts a line: the text area cleared ($380 bytes at $9480), the text steps cleared, the first byte of the line
; into `wKittHost_TextStep_D946`; state 3.
; -- cross-references, generated from the code --
; Calls: KittHost_NextTextByte, Vram_FillSafe
; Writes: hState, wKittHost_TextStep_D946, wKittHost_TextStep_D947, wKittHost_TextStep_D948
; Listed in: Mode0E_StateTable
; ================================================================================================================
; C: handler of state $02 of mode $0E (word 2 of Mode0E_StateTable)
Mode0E_State02::
    ld hl, $9480                                  ; $67F8
    ld de, $0000                                  ; $67FB
    ld bc, $0380                                  ; $67FE
    call Vram_FillSafe                            ; $6801
    xor a                                         ; $6804
    ld [wKittHost_TextStep_D947], a               ; $6805
    ld [wKittHost_TextStep_D948], a               ; $6808
    call KittHost_NextTextByte                    ; $680B
    ld [wKittHost_TextStep_D946], a               ; $680E
    ld a, $03                                     ; $6811
    ldh [hState], a                               ; $6813
    ret                                           ; $6815



; ================================================================================================================
; Mode0E_State03
; Types the line (`KittHost_TextStep`, one step a frame); at its end, the next state read from the host's text
; (`KittHost_NextTextByte`).
; -- cross-references, generated from the code --
; Calls: KittHost_NextTextByte, KittHost_TextStep
; Writes: hState
; Listed in: Mode0E_StateTable
; ================================================================================================================
; C: handler of state $03 of mode $0E (word 3 of Mode0E_StateTable)
Mode0E_State03::
    call KittHost_TextStep                        ; $6816
    ret nz                                        ; $6819

    call KittHost_NextTextByte                    ; $681A
    ldh [hState], a                               ; $681D
    ret                                           ; $681F



; ================================================================================================================
; Mode0E_State04
; After a line that waits for a key (states 4, $0D, $15, $18 and $1D create the same object,
; `ObjScript_02_5736_Mode0E_KittGamesHost_State15`, while the line waits): the object; state 5.
; -- cross-references, generated from the code --
; Calls: Object_CreateWithParam
; Writes: hState
; Listed in: Mode0E_StateTable
; ================================================================================================================
; C: handler of state $04 of mode $0E (word 4 of Mode0E_StateTable)
Mode0E_State04::
    ld bc, $4890                                  ; $6820
    ld de, ObjScript_02_5736_Mode0E_KittGamesHost_State15 ; $6823
    call Object_CreateWithParam                   ; $6826
    ld a, $05                                     ; $6829
    ldh [hState], a                               ; $682B
    ret                                           ; $682D



; ================================================================================================================
; Mode0E_State05
; A or B: a sound; the line's next two bytes, the second one the next line into `wMode0E_State1E_D943` (the host's
; next line, an offset into its table); state 2.
; -- cross-references, generated from the code --
; Calls: KittHost_NextTextByte
; Reads: wKeysNew
; Writes: hState, wMode0E_State1E_D943, wSndSfx1
; Listed in: Mode0E_StateTable
; ================================================================================================================
; C: handler of state $05 of mode $0E (word 5 of Mode0E_StateTable)
Mode0E_State05::
    ; A or B: a sound.
    ld a, [wKeysNew]                              ; $682E
    and PADF_A | PADF_B                           ; $6831
    jr z, jr_007_6849                             ; $6833

    push af                                       ; $6835
    ld a, SFX1_03                                 ; $6836
    ld [wSndSfx1], a                              ; $6838

    ; The second byte after the line: the next line.
    pop af                                        ; $683B
    call KittHost_NextTextByte                    ; $683C
    call KittHost_NextTextByte                    ; $683F
    ld [wMode0E_State1E_D943], a                  ; $6842
    ld a, $02                                     ; $6845
    ldh [hState], a                               ; $6847

jr_007_6849:
    ret                                           ; $6849



; ================================================================================================================
; Mode0E_State06
; A yes / no question with the cursor on yes (states 6 and $12): the host's yes / no cursor
; (`ObjScript_02_584A_KittHost_YesNoCursor`) and its window; state 7.
; -- cross-references, generated from the code --
; Calls: Object_CreateWithParam
; Writes: hState, wMenu07_CursorUpdate_D8F4
; Listed in: Mode0E_StateTable
; ================================================================================================================
; C: handler of state $06 of mode $0E (word 6 of Mode0E_StateTable)
Mode0E_State06::
    xor a                                         ; $684A
    ld [wMenu07_CursorUpdate_D8F4], a             ; $684B
    ld bc, $5850                                  ; $684E
    ld de, ObjScript_02_584A_KittHost_YesNoCursor + $36 ; $6851
    call Object_CreateWithParam                   ; $6854
    ld bc, $5850                                  ; $6857
    ld de, ObjScript_02_594D_Mode0E_KittGamesHost_State13 ; $685A
    call Object_CreateWithParam                   ; $685D
    ld a, $07                                     ; $6860
    ldh [hState], a                               ; $6862
    ret                                           ; $6864



; ================================================================================================================
; Mode0E_State07
; The answer of the puzzle's yes / no question: once chosen (bit 0 of the choice flag), a jump on the answer
; (`hMenuMode`): yes pays 25 Kitts (`KittHost_PayPuzzle`, after `Kitts_CheckAfford`), no goes to line $1C.
; -- cross-references, generated from the code --
; Calls: JumpTable_Inline
; Reads: hMenuMode, wObjResult
; Listed in: Mode0E_StateTable
; ================================================================================================================
; C: handler of state $07 of mode $0E (word 7 of Mode0E_StateTable)
Mode0E_State07::
    ld a, [wObjResult]                            ; $6865
    bit 0, a                                      ; $6868
    jr z, jr_007_68cd                             ; $686A

    ldh a, [hMenuMode]                            ; $686C
    call JumpTable_Inline                         ; $686E


; ================================================================================================================
; Mode0E_State07_JumpTbl6871
; -- cross-references, generated from the code --
; Data: 4 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: read in the runs by JumpTable_Inline; first read on the screen Mode0E_KittGamesHost_State08
; (trace/read_screens_kitty*.npz)
Mode0E_State07_JumpTbl6871::
    dw KittHost_PayPuzzle
    dw KittHost_Text1C


; ================================================================================================================
; KittHost_PayPuzzle
; Kitts_CheckAfford $0025, then Kitts_Subtract $0025 (25 Kitts, the 15 puzzle).
; -- cross-references, generated from the code --
; Calls: Far_Call, Object_CreateWithParam
; Writes: hState
; Takes the address of: wMode06_State0A_D896
; Listed in: Mode0E_State07_JumpTbl6871
; ================================================================================================================
; C: Kitts_CheckAfford $0025, then Kitts_Subtract $0025 (25 Kitts, the 15 puzzle)
KittHost_PayPuzzle::
    ; Are there 25 Kitts?
    ld de, $0025                                  ; $6875
    ld b, BANK(Kitts_CheckAfford)                 ; $6878
    ld hl, Kitts_CheckAfford                      ; $687A
    call Far_Call                                 ; $687D
    jr c, jr_007_68a9                             ; $6880

    ; Yes: paid, with the save open.
    push hl                                       ; $6882
    ld hl, wMode06_State0A_D896                   ; $6883
    set 0, [hl]                                   ; $6886
    pop hl                                        ; $6888
    ld de, $0025                                  ; $6889
    ld b, BANK(Kitts_Subtract)                    ; $688C
    ld hl, Kitts_Subtract                         ; $688E
    call Far_Call                                 ; $6891

    ; The animation of the Kitts, then state 8.
    push hl                                       ; $6894
    ld hl, wMode06_State0A_D896                   ; $6895
    res 0, [hl]                                   ; $6898
    pop hl                                        ; $689A
    ld bc, $804d                                  ; $689B
    ld de, ObjScript_02_598B_Mode0E_KittGamesHost_State08 + $45 ; $689E
    call Object_CreateWithParam                   ; $68A1
    ld a, $08                                     ; $68A4
    ldh [hState], a                               ; $68A6
    ret                                           ; $68A8


    ; No: the counters stored as they are; line $18.
jr_007_68a9:
    push hl                                       ; $68A9
    ld hl, wMode06_State0A_D896                   ; $68AA
    set 0, [hl]                                   ; $68AD
    pop hl                                        ; $68AF
    ld b, BANK(Counters_Store)                    ; $68B0
    ld hl, Counters_Store                         ; $68B2
    call Far_Call                                 ; $68B5
    push hl                                       ; $68B8
    ld hl, wMode06_State0A_D896                   ; $68B9
    res 0, [hl]                                   ; $68BC
    pop hl                                        ; $68BE
    ld a, $18                                     ; $68BF
    jr jr_007_68c5                                ; $68C1


; ================================================================================================================
; KittHost_Text1C
; $D943 = $1C, state 2.
; -- cross-references, generated from the code --
; Calls: Rng_Next
; Writes: hState, wMode0E_State1E_D943
; Listed in: Mode0E_State07_JumpTbl6871
; ================================================================================================================
; C: $D943 = $1C, state 2
KittHost_Text1C::
    ld a, $1c                                     ; $68C3

jr_007_68c5:
    ld [wMode0E_State1E_D943], a                  ; $68C5
    ld a, $02                                     ; $68C8
    ldh [hState], a                               ; $68CA
    ret                                           ; $68CC


jr_007_68cd:
    call Rng_Next                                 ; $68CD
    ret                                           ; $68D0



; ================================================================================================================
; Mode0E_State08
; Waits for the payment's animation (bit 0 of the choice flag), then line 8; state 2.
; -- cross-references, generated from the code --
; Reads: wObjResult
; Writes: hState, wMode0E_State1E_D943
; Listed in: Mode0E_StateTable
; ================================================================================================================
; C: handler of state $08 of mode $0E (word 8 of Mode0E_StateTable)
Mode0E_State08::
    ld a, [wObjResult]                            ; $68D1
    bit 0, a                                      ; $68D4
    jr z, jr_007_68e1                             ; $68D6

    ld a, $08                                     ; $68D8
    ld [wMode0E_State1E_D943], a                  ; $68DA
    ld a, $02                                     ; $68DD
    ldh [hState], a                               ; $68DF

jr_007_68e1:
    ret                                           ; $68E1



; ================================================================================================================
; Mode0E_State09
; The choice of puzzle: from the counters, while fewer than 5 drawings are solved (`wPuzzleDrawingsDone`) the
; drawing only, then the drawing and the camera; with photos in the album also a photo; the menu's two objects;
; state $0A.
; -- cross-references, generated from the code --
; Calls: Far_Call, Object_CreateWithParam
; Reads: wAlbum_SlotOp6D18_D932, wPuzzleDrawingsDone
; Writes: hState, wMenu07_CursorUpdate_D8F4
; Listed in: Mode0E_StateTable
; ================================================================================================================
; C: handler of state $09 of mode $0E (word 9 of Mode0E_StateTable)
Mode0E_State09::
    ; The drawings solved, from the save.
    xor a                                         ; $68E2
    ld [wMenu07_CursorUpdate_D8F4], a             ; $68E3
    ld b, BANK(Counters_Load)                     ; $68E6
    ld hl, Counters_Load                          ; $68E8
    call Far_Call                                 ; $68EB
    ld a, [wPuzzleDrawingsDone]                   ; $68EE
    cp $05                                        ; $68F1
    jr z, jr_007_690c                             ; $68F3

    ; Some left, no photo in the album.
    ld a, [wAlbum_SlotOp6D18_D932]                ; $68F5
    cp $00                                        ; $68F8
    jr nz, jr_007_6904                            ; $68FA

    ld de, ObjScript_02_584A_KittHost_YesNoCursor + $F4 ; $68FC
    ld bc, ObjScript_02_594D_Mode0E_KittGamesHost_State13 + $1E ; $68FF
    jr jr_007_6921                                ; $6902

    ; Some left, with photos.
jr_007_6904:
    ld de, ObjScript_02_584A_KittHost_YesNoCursor + $D6 ; $6904
    ld bc, ObjScript_02_594D_Mode0E_KittGamesHost_State13 + $18 ; $6907
    jr jr_007_6921                                ; $690A

    ; All solved: are there photos?
jr_007_690c:
    ld a, [wAlbum_SlotOp6D18_D932]                ; $690C
    cp $00                                        ; $690F
    jr nz, jr_007_691b                            ; $6911

    ld de, ObjScript_02_584A_KittHost_YesNoCursor + $B0 ; $6913
    ld bc, ObjScript_02_594D_Mode0E_KittGamesHost_State13 + $12 ; $6916
    jr jr_007_6921                                ; $6919

jr_007_691b:
    ld de, ObjScript_02_584A_KittHost_YesNoCursor + $8A ; $691B
    ld bc, ObjScript_02_594D_Mode0E_KittGamesHost_State13 + $C ; $691E

    ; The menu of that case, then its cursor.
jr_007_6921:
    push bc                                       ; $6921
    ld bc, $5850                                  ; $6922
    call Object_CreateWithParam                   ; $6925
    pop de                                        ; $6928
    ld bc, $5850                                  ; $6929
    call Object_CreateWithParam                   ; $692C
    ld a, $0a                                     ; $692F
    ldh [hState], a                               ; $6931
    ret                                           ; $6933



; ================================================================================================================
; Mode0E_State0A
; The kind chosen: `wPuzzleKind` from `hMenuMode` (0 a drawing, 1 a photo, 2 the camera), line $0C; state 2.
; -- cross-references, generated from the code --
; Reads: hMenuMode, wObjResult
; Writes: hState, wMode0E_State1E_D943, wPuzzleKind
; Listed in: Mode0E_StateTable
; ================================================================================================================
; C: handler of state $0A of mode $0E (word 10 of Mode0E_StateTable)
Mode0E_State0A::
    ld a, [wObjResult]                            ; $6934
    bit 0, a                                      ; $6937
    jr z, jr_007_6949                             ; $6939

    ldh a, [hMenuMode]                            ; $693B
    ld [wPuzzleKind], a                           ; $693D
    ld a, $0c                                     ; $6940
    ld [wMode0E_State1E_D943], a                  ; $6942
    ld a, $02                                     ; $6945
    ldh [hState], a                               ; $6947

jr_007_6949:
    ret                                           ; $6949



; ================================================================================================================
; Mode0E_State0B
; 60 frames, then the 15 puzzle (mode $0F state 0).
; -- cross-references, generated from the code --
; Calls: Fade_GoToB
; Listed in: Mode0E_StateTable
; ================================================================================================================
; C: handler of state $0B of mode $0E (word 11 of Mode0E_StateTable)
Mode0E_State0B::
    ld b, $3c                                     ; $694A

jr_007_694c:
    rst Rst08_WaitVBlank                          ; $694C
    dec b                                         ; $694D
    jr nz, jr_007_694c                            ; $694E

    ld b, MODE_FIFTEEN_PUZZLE                     ; $6950
    ld c, $00                                     ; $6952
    call Fade_GoToB                               ; $6954
    ret                                           ; $6957



; ================================================================================================================
; Mode0E_State0C
; 60 frames, then the play menu (mode $04 state 0); also state $17.
; -- cross-references, generated from the code --
; Calls: Fade_GoToB
; Listed in: Mode0E_StateTable
; ================================================================================================================
; C: handler of state $0C of mode $0E (word 12 of Mode0E_StateTable)
Mode0E_State0C::
    ld b, $3c                                     ; $6958

jr_007_695a:
    rst Rst08_WaitVBlank                          ; $695A
    dec b                                         ; $695B
    jr nz, jr_007_695a                            ; $695C

    ld b, MODE_PLAY_MENU                          ; $695E
    ld c, $00                                     ; $6960
    call Fade_GoToB                               ; $6962
    ret                                           ; $6965



; ================================================================================================================
; Mode0E_State10
; The stop question with the cursor on no (states $10 and $1F, B during a game): the host's yes / no cursor
; (`ObjScript_02_584A_KittHost_YesNoCursor`) and its window; state $11.
; -- cross-references, generated from the code --
; Calls: Object_CreateWithParam
; Writes: hState, wMenu07_CursorUpdate_D8F4
; Listed in: Mode0E_StateTable
; ================================================================================================================
; C: handler of state $10 of mode $0E (word 16 of Mode0E_StateTable)
Mode0E_State10::
    ; The cursor on no.
    di                                            ; $6966
    ld a, $01                                     ; $6967
    ld [wMenu07_CursorUpdate_D8F4], a             ; $6969

    ; The cursor and its window.
    ld bc, $5850                                  ; $696C
    ld de, ObjScript_02_584A_KittHost_YesNoCursor + $5C ; $696F
    call Object_CreateWithParam                   ; $6972
    ld bc, $5850                                  ; $6975
    ld de, ObjScript_02_594D_Mode0E_KittGamesHost_State13 + $6 ; $6978
    call Object_CreateWithParam                   ; $697B

    ; State $11.
    ei                                            ; $697E
    ld a, $11                                     ; $697F
    ldh [hState], a                               ; $6981
    ret                                           ; $6983



; ================================================================================================================
; Mode0E_State11
; The answer of the puzzle's stop question: a jump on `hMenuMode`: yes, line $1C (the game is left); no, back to
; the board (mode $0F state 1).
; -- cross-references, generated from the code --
; Calls: JumpTable_Inline
; Reads: hMenuMode, wObjResult
; Listed in: Mode0E_StateTable
; ================================================================================================================
; C: handler of state $11 of mode $0E (word 17 of Mode0E_StateTable)
Mode0E_State11::
    ld a, [wObjResult]                            ; $6984
    bit 0, a                                      ; $6987
    jr z, jr_007_69a6                             ; $6989

    ldh a, [hMenuMode]                            ; $698B
    call JumpTable_Inline                         ; $698D


; ================================================================================================================
; Mode0E_State11_JumpTbl6990
; -- cross-references, generated from the code --
; Data: 4 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: read in the runs by JumpTable_Inline; first read on the screen Mode0E_KittGamesHost_State03
; (trace/read_screens_kitty*.npz)
Mode0E_State11_JumpTbl6990::
    dw KittHost_Text1C_B
    dw KittHost_StartPuzzle


; ================================================================================================================
; KittHost_Text1C_B
; $D943 = $1C, state 2.
; -- cross-references, generated from the code --
; Writes: hState, wMode0E_State1E_D943
; Listed in: Mode0E_State11_JumpTbl6990
; ================================================================================================================
; C: $D943 = $1C, state 2
KittHost_Text1C_B::
    ld a, $1c                                     ; $6994
    ld [wMode0E_State1E_D943], a                  ; $6996
    ld a, $02                                     ; $6999
    ldh [hState], a                               ; $699B
    ret                                           ; $699D



; ================================================================================================================
; KittHost_StartPuzzle
; Fade to mode $0F state $01 (the 15 puzzle).
; -- cross-references, generated from the code --
; Calls: Fade_GoToB
; Listed in: Mode0E_State11_JumpTbl6990
; ================================================================================================================
; C: fade to mode $0F state $01 (the 15 puzzle)
KittHost_StartPuzzle::
    ld b, MODE_FIFTEEN_PUZZLE                     ; $699E
    ld c, $01                                     ; $69A0
    call Fade_GoToB                               ; $69A2
    ret                                           ; $69A5


jr_007_69a6:
    ret                                           ; $69A6



; ================================================================================================================
; Mode0E_State0D
; The waiting object (as state 4) after the puzzle's result line; state $0E.
; -- cross-references, generated from the code --
; Calls: Object_CreateWithParam
; Writes: hState
; Listed in: Mode0E_StateTable
; ================================================================================================================
; C: handler of state $0D of mode $0E (word 13 of Mode0E_StateTable)
Mode0E_State0D::
    ld bc, $4890                                  ; $69A7
    ld de, ObjScript_02_5736_Mode0E_KittGamesHost_State15 ; $69AA
    call Object_CreateWithParam                   ; $69AD
    ld a, $0e                                     ; $69B0
    ldh [hState], a                               ; $69B2
    ret                                           ; $69B4



; ================================================================================================================
; Mode0E_State0E
; A or B on the puzzle's result: a sound, the prize in Kitts (`wMode0F_State0F_D93F` / `wMode10_State03_D940`,
; BCD, `Kitts_Add`), the Kitts' object; state $0F.
; -- cross-references, generated from the code --
; Calls: Far_Call, Object_CreateWithParam
; Reads: wKeysNew, wMode0F_State0F_D93F, wMode10_State03_D940
; Writes: hState, wSndSfx1
; Takes the address of: wMode06_State0A_D896
; Listed in: Mode0E_StateTable
; ================================================================================================================
; C: handler of state $0E of mode $0E (word 14 of Mode0E_StateTable)
Mode0E_State0E::
    ; A or B: a sound.
    ld a, [wKeysNew]                              ; $69B5
    and PADF_A | PADF_B                           ; $69B8
    jr z, jr_007_69ee                             ; $69BA

    push af                                       ; $69BC
    ld a, SFX1_03                                 ; $69BD
    ld [wSndSfx1], a                              ; $69BF

    ; The prize, added with the save open.
    pop af                                        ; $69C2
    push hl                                       ; $69C3
    ld hl, wMode06_State0A_D896                   ; $69C4
    set 0, [hl]                                   ; $69C7
    pop hl                                        ; $69C9
    ld a, [wMode0F_State0F_D93F]                  ; $69CA
    ld e, a                                       ; $69CD
    ld a, [wMode10_State03_D940]                  ; $69CE
    ld d, a                                       ; $69D1
    ld b, BANK(Kitts_Add)                         ; $69D2
    ld hl, Kitts_Add                              ; $69D4
    call Far_Call                                 ; $69D7

    ; The animation of the Kitts, then state $0F.
    push hl                                       ; $69DA
    ld hl, wMode06_State0A_D896                   ; $69DB
    res 0, [hl]                                   ; $69DE
    pop hl                                        ; $69E0
    ld bc, $804d                                  ; $69E1
    ld de, ObjScript_02_598B_Mode0E_KittGamesHost_State08 + $90 ; $69E4
    call Object_CreateWithParam                   ; $69E7
    ld a, $0f                                     ; $69EA
    ldh [hState], a                               ; $69EC

jr_007_69ee:
    ret                                           ; $69EE



; ================================================================================================================
; Mode0E_State0F
; After the prize's animation: a solved drawing moves the saved counter `wPuzzleDrawingsDone` on by one (up to 5;
; `Counters_Store`); line $24 when it has just reached 5 (all the drawings), otherwise line $1C; state 2.
; -- cross-references, generated from the code --
; Calls: Far_Call
; Reads: wObjResult, wPuzzleDrawingsDone, wPuzzleKind
; Writes: hState, wMode0E_State1E_D943, wPuzzleDrawingsDone
; Takes the address of: wMode06_State0A_D896
; Listed in: Mode0E_StateTable
; ================================================================================================================
; C: handler of state $0F of mode $0E (word 15 of Mode0E_StateTable)
Mode0E_State0F::
    ; The animation first.
    ld a, [wObjResult]                            ; $69EF
    bit 0, a                                      ; $69F2
    jr z, jr_007_6a3a                             ; $69F4

    ; A drawing, and not all of them solved yet?
    ld a, [wPuzzleKind]                           ; $69F6
    cp $00                                        ; $69F9
    jr nz, jr_007_6a31                            ; $69FB

    ld b, BANK(Counters_Load)                     ; $69FD
    ld hl, Counters_Load                          ; $69FF
    call Far_Call                                 ; $6A02
    ld a, [wPuzzleDrawingsDone]                   ; $6A05
    cp $05                                        ; $6A08
    jr z, jr_007_6a31                             ; $6A0A

    ; Yes: one more, with the save open.
    inc a                                         ; $6A0C
    ld [wPuzzleDrawingsDone], a                   ; $6A0D
    push hl                                       ; $6A10
    ld hl, wMode06_State0A_D896                   ; $6A11
    set 0, [hl]                                   ; $6A14
    pop hl                                        ; $6A16
    ld b, BANK(Counters_Store)                    ; $6A17
    ld hl, Counters_Store                         ; $6A19
    call Far_Call                                 ; $6A1C

    ; All five now: line $24.
    push hl                                       ; $6A1F
    ld hl, wMode06_State0A_D896                   ; $6A20
    res 0, [hl]                                   ; $6A23
    pop hl                                        ; $6A25
    ld a, [wPuzzleDrawingsDone]                   ; $6A26
    cp $05                                        ; $6A29
    jr nz, jr_007_6a31                            ; $6A2B

    ld a, $24                                     ; $6A2D
    jr jr_007_6a33                                ; $6A2F

    ; Otherwise line $1C.
jr_007_6a31:
    ld a, $1c                                     ; $6A31

jr_007_6a33:
    ld [wMode0E_State1E_D943], a                  ; $6A33
    ld a, $02                                     ; $6A36
    ldh [hState], a                               ; $6A38

jr_007_6a3a:
    ret                                           ; $6A3A



; ================================================================================================================
; Mode0E_State12
; The scratch card's yes / no question (states $12 and $1B): as state 6; state $13.
; -- cross-references, generated from the code --
; Calls: Object_CreateWithParam
; Writes: hState, wMenu07_CursorUpdate_D8F4
; Listed in: Mode0E_StateTable
; ================================================================================================================
; C: handler of state $12 of mode $0E (word 18 of Mode0E_StateTable)
Mode0E_State12::
    xor a                                         ; $6A3B
    ld [wMenu07_CursorUpdate_D8F4], a             ; $6A3C
    ld bc, $5850                                  ; $6A3F
    ld de, ObjScript_02_584A_KittHost_YesNoCursor + $36 ; $6A42
    call Object_CreateWithParam                   ; $6A45
    ld bc, $5850                                  ; $6A48
    ld de, ObjScript_02_594D_Mode0E_KittGamesHost_State13 ; $6A4B
    call Object_CreateWithParam                   ; $6A4E
    ld a, $13                                     ; $6A51
    ldh [hState], a                               ; $6A53
    ret                                           ; $6A55



; ================================================================================================================
; Mode0E_State13
; The answer of the scratch card's question (states $13 and $1C): a jump on `hMenuMode`: yes pays 10 Kitts
; (`KittHost_PayScratch`), no goes to line $10.
; -- cross-references, generated from the code --
; Calls: JumpTable_Inline
; Reads: hMenuMode, wObjResult
; Listed in: Mode0E_StateTable
; ================================================================================================================
; C: handler of state $13 of mode $0E (word 19 of Mode0E_StateTable)
Mode0E_State13::
    ld a, [wObjResult]                            ; $6A56
    bit 0, a                                      ; $6A59
    jr z, jr_007_6abe                             ; $6A5B

    ldh a, [hMenuMode]                            ; $6A5D
    call JumpTable_Inline                         ; $6A5F


; ================================================================================================================
; Mode0E_State13_JumpTbl6A62
; -- cross-references, generated from the code --
; Data: 4 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: read in the runs by JumpTable_Inline; first read on the screen Mode0E_KittGamesHost_State14
; (trace/read_screens_kitty*.npz)
Mode0E_State13_JumpTbl6A62::
    dw KittHost_PayScratch
    dw KittHost_Text10


; ================================================================================================================
; KittHost_PayScratch
; Kitts_CheckAfford $0010, then Kitts_Subtract $0010 (10 Kitts, the scratch card).
; -- cross-references, generated from the code --
; Calls: Far_Call, Object_CreateWithParam
; Writes: hState
; Takes the address of: wMode06_State0A_D896
; Listed in: Mode0E_State13_JumpTbl6A62
; ================================================================================================================
; C: Kitts_CheckAfford $0010, then Kitts_Subtract $0010 (10 Kitts, the scratch card)
KittHost_PayScratch::
    ; Are there 10 Kitts?
    ld de, $0010                                  ; $6A66
    ld b, BANK(Kitts_CheckAfford)                 ; $6A69
    ld hl, Kitts_CheckAfford                      ; $6A6B
    call Far_Call                                 ; $6A6E
    jr c, jr_007_6a9a                             ; $6A71

    ; Yes: paid, with the save open.
    push hl                                       ; $6A73
    ld hl, wMode06_State0A_D896                   ; $6A74
    set 0, [hl]                                   ; $6A77
    pop hl                                        ; $6A79
    ld de, $0010                                  ; $6A7A
    ld b, BANK(Kitts_Subtract)                    ; $6A7D
    ld hl, Kitts_Subtract                         ; $6A7F
    call Far_Call                                 ; $6A82

    ; The animation of the Kitts, then state $14.
    push hl                                       ; $6A85
    ld hl, wMode06_State0A_D896                   ; $6A86
    res 0, [hl]                                   ; $6A89
    pop hl                                        ; $6A8B
    ld bc, $804d                                  ; $6A8C
    ld de, ObjScript_02_598B_Mode0E_KittGamesHost_State08 + $DB ; $6A8F
    call Object_CreateWithParam                   ; $6A92
    ld a, $14                                     ; $6A95
    ldh [hState], a                               ; $6A97
    ret                                           ; $6A99


    ; No: the counters stored as they are; line $0C.
jr_007_6a9a:
    push hl                                       ; $6A9A
    ld hl, wMode06_State0A_D896                   ; $6A9B
    set 0, [hl]                                   ; $6A9E
    pop hl                                        ; $6AA0
    ld b, BANK(Counters_Store)                    ; $6AA1
    ld hl, Counters_Store                         ; $6AA3
    call Far_Call                                 ; $6AA6
    push hl                                       ; $6AA9
    ld hl, wMode06_State0A_D896                   ; $6AAA
    res 0, [hl]                                   ; $6AAD
    pop hl                                        ; $6AAF
    ld a, $0c                                     ; $6AB0
    jr jr_007_6ab6                                ; $6AB2


; ================================================================================================================
; KittHost_Text10
; $D943 = $10, state 2.
; -- cross-references, generated from the code --
; Calls: Rng_Next
; Writes: hState, wMode0E_State1E_D943
; Listed in: Mode0E_State13_JumpTbl6A62
; ================================================================================================================
; C: $D943 = $10, state 2
KittHost_Text10::
    ld a, $10                                     ; $6AB4

jr_007_6ab6:
    ld [wMode0E_State1E_D943], a                  ; $6AB6
    ld a, $02                                     ; $6AB9
    ldh [hState], a                               ; $6ABB
    ret                                           ; $6ABD


jr_007_6abe:
    call Rng_Next                                 ; $6ABE
    ret                                           ; $6AC1



; ================================================================================================================
; Mode0E_State14
; Waits for the payment's animation, then line 8; state 2.
; -- cross-references, generated from the code --
; Reads: wObjResult
; Writes: hState, wMode0E_State1E_D943
; Listed in: Mode0E_StateTable
; ================================================================================================================
; C: handler of state $14 of mode $0E (word 20 of Mode0E_StateTable)
Mode0E_State14::
    ld a, [wObjResult]                            ; $6AC2
    bit 0, a                                      ; $6AC5
    jr z, jr_007_6ad2                             ; $6AC7

    ld a, $08                                     ; $6AC9
    ld [wMode0E_State1E_D943], a                  ; $6ACB
    ld a, $02                                     ; $6ACE
    ldh [hState], a                               ; $6AD0

jr_007_6ad2:
    ret                                           ; $6AD2



; ================================================================================================================
; Mode0E_State15
; The waiting object (as state 4) before the card; state $16.
; -- cross-references, generated from the code --
; Calls: Object_CreateWithParam
; Writes: hState
; Listed in: Mode0E_StateTable
; ================================================================================================================
; C: handler of state $15 of mode $0E (word 21 of Mode0E_StateTable)
Mode0E_State15::
    ld bc, $4890                                  ; $6AD3
    ld de, ObjScript_02_5736_Mode0E_KittGamesHost_State15 ; $6AD6
    call Object_CreateWithParam                   ; $6AD9
    ld a, $16                                     ; $6ADC
    ldh [hState], a                               ; $6ADE
    ret                                           ; $6AE0



; ================================================================================================================
; Mode0E_State16
; A or B: a sound and the scratch card (mode $10 state 0).
; -- cross-references, generated from the code --
; Calls: Fade_GoToB
; Reads: wKeysNew
; Writes: wSndSfx1
; Listed in: Mode0E_StateTable
; ================================================================================================================
; C: handler of state $16 of mode $0E (word 22 of Mode0E_StateTable)
Mode0E_State16::
    ld a, [wKeysNew]                              ; $6AE1
    and PADF_A | PADF_B                           ; $6AE4
    jr z, jr_007_6af6                             ; $6AE6

    push af                                       ; $6AE8
    ld a, SFX1_03                                 ; $6AE9
    ld [wSndSfx1], a                              ; $6AEB
    pop af                                        ; $6AEE
    ld b, MODE_SCRATCH_CARD                       ; $6AEF
    ld c, $00                                     ; $6AF1
    call Fade_GoToB                               ; $6AF3

jr_007_6af6:
    ret                                           ; $6AF6



; ================================================================================================================
; Mode0E_State1F
; The scratch card's stop question with the cursor on no: as state $10; state $20.
; -- cross-references, generated from the code --
; Calls: Object_CreateWithParam
; Writes: hState, wMenu07_CursorUpdate_D8F4
; Listed in: Mode0E_StateTable
; ================================================================================================================
; C: handler of state $1F of mode $0E (word 31 of Mode0E_StateTable)
Mode0E_State1F::
    ; The cursor on no.
    di                                            ; $6AF7
    ld a, $01                                     ; $6AF8
    ld [wMenu07_CursorUpdate_D8F4], a             ; $6AFA

    ; The cursor and its window.
    ld bc, $5850                                  ; $6AFD
    ld de, ObjScript_02_584A_KittHost_YesNoCursor + $5C ; $6B00
    call Object_CreateWithParam                   ; $6B03
    ld bc, $5850                                  ; $6B06
    ld de, ObjScript_02_594D_Mode0E_KittGamesHost_State13 + $6 ; $6B09
    call Object_CreateWithParam                   ; $6B0C

    ; State $20.
    ei                                            ; $6B0F
    ld a, $20                                     ; $6B10
    ldh [hState], a                               ; $6B12
    ret                                           ; $6B14



; ================================================================================================================
; Mode0E_State20
; The answer of the scratch card's stop question, a jump on `hMenuMode`: yes, line $10 (the card is left); no,
; back to the card (`KittHost_StartScratch`).
; -- cross-references, generated from the code --
; Calls: JumpTable_Inline
; Reads: hMenuMode, wObjResult
; Listed in: Mode0E_StateTable
; ================================================================================================================
; C: handler of state $20 of mode $0E (word 32 of Mode0E_StateTable)
Mode0E_State20::
    ld a, [wObjResult]                            ; $6B15
    bit 0, a                                      ; $6B18
    jr z, jr_007_6b37                             ; $6B1A

    ldh a, [hMenuMode]                            ; $6B1C
    call JumpTable_Inline                         ; $6B1E


; ================================================================================================================
; Mode0E_State20_JumpTbl6B21
; -- cross-references, generated from the code --
; Data: 4 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: read in the runs by JumpTable_Inline; first read on the screen Mode0E_KittGamesHost_State03
; (trace/read_screens_kitty*.npz)
Mode0E_State20_JumpTbl6B21::
    dw KittHost_Text10_B
    dw KittHost_StartScratch


; ================================================================================================================
; KittHost_Text10_B
; $D943 = $10, state 2.
; -- cross-references, generated from the code --
; Writes: hState, wMode0E_State1E_D943
; Listed in: Mode0E_State20_JumpTbl6B21
; ================================================================================================================
; C: $D943 = $10, state 2
KittHost_Text10_B::
    ld a, $10                                     ; $6B25
    ld [wMode0E_State1E_D943], a                  ; $6B27
    ld a, $02                                     ; $6B2A
    ldh [hState], a                               ; $6B2C
    ret                                           ; $6B2E



; ================================================================================================================
; KittHost_StartScratch
; Fade to mode $10 state $01 (the scratch card).
; -- cross-references, generated from the code --
; Calls: Fade_GoToB
; Listed in: Mode0E_State20_JumpTbl6B21
; ================================================================================================================
; C: fade to mode $10 state $01 (the scratch card)
KittHost_StartScratch::
    ld b, MODE_SCRATCH_CARD                       ; $6B2F
    ld c, $01                                     ; $6B31
    call Fade_GoToB                               ; $6B33
    ret                                           ; $6B36


jr_007_6b37:
    ret                                           ; $6B37



; ================================================================================================================
; Mode0E_State18
; The waiting object (as state 4) after a won card; state $19.
; -- cross-references, generated from the code --
; Calls: Object_CreateWithParam
; Writes: hState
; Listed in: Mode0E_StateTable
; ================================================================================================================
; C: handler of state $18 of mode $0E (word 24 of Mode0E_StateTable)
Mode0E_State18::
    ld bc, $4890                                  ; $6B38
    ld de, ObjScript_02_5736_Mode0E_KittGamesHost_State15 ; $6B3B
    call Object_CreateWithParam                   ; $6B3E
    ld a, $19                                     ; $6B41
    ldh [hState], a                               ; $6B43
    ret                                           ; $6B45



; ================================================================================================================
; Mode0E_State19
; A or B: a sound, the card's prize added to the Kitts (BCD, `Kitts_Add`), the Kitts' object; state $1A.
; -- cross-references, generated from the code --
; Calls: Far_Call, Object_CreateWithParam
; Reads: wKeysNew, wMode0F_State0F_D93F, wMode10_State03_D940
; Writes: hState, wSndSfx1
; Takes the address of: wMode06_State0A_D896
; Listed in: Mode0E_StateTable
; ================================================================================================================
; C: handler of state $19 of mode $0E (word 25 of Mode0E_StateTable)
Mode0E_State19::
    ; A or B: a sound.
    ld a, [wKeysNew]                              ; $6B46
    and PADF_A | PADF_B                           ; $6B49
    jr z, jr_007_6b7f                             ; $6B4B

    push af                                       ; $6B4D
    ld a, SFX1_03                                 ; $6B4E
    ld [wSndSfx1], a                              ; $6B50

    ; The prize, added with the save open.
    pop af                                        ; $6B53
    push hl                                       ; $6B54
    ld hl, wMode06_State0A_D896                   ; $6B55
    set 0, [hl]                                   ; $6B58
    pop hl                                        ; $6B5A
    ld a, [wMode0F_State0F_D93F]                  ; $6B5B
    ld e, a                                       ; $6B5E
    ld a, [wMode10_State03_D940]                  ; $6B5F
    ld d, a                                       ; $6B62
    ld b, BANK(Kitts_Add)                         ; $6B63
    ld hl, Kitts_Add                              ; $6B65
    call Far_Call                                 ; $6B68

    ; The animation of the Kitts, then state $1A.
    push hl                                       ; $6B6B
    ld hl, wMode06_State0A_D896                   ; $6B6C
    res 0, [hl]                                   ; $6B6F
    pop hl                                        ; $6B71
    ld bc, $804d                                  ; $6B72
    ld de, ObjScript_02_598B_Mode0E_KittGamesHost_State08 + $126 ; $6B75
    call Object_CreateWithParam                   ; $6B78
    ld a, $1a                                     ; $6B7B
    ldh [hState], a                               ; $6B7D

jr_007_6b7f:
    ret                                           ; $6B7F



; ================================================================================================================
; Mode0E_State1A
; After the prize's animation: line $18; state 2.
; -- cross-references, generated from the code --
; Reads: wObjResult
; Writes: hState, wMode0E_State1E_D943
; Listed in: Mode0E_StateTable
; ================================================================================================================
; C: handler of state $1A of mode $0E (word 26 of Mode0E_StateTable)
Mode0E_State1A::
    ld a, [wObjResult]                            ; $6B80
    bit 0, a                                      ; $6B83
    jr z, jr_007_6b90                             ; $6B85

    ld a, $18                                     ; $6B87
    ld [wMode0E_State1E_D943], a                  ; $6B89
    ld a, $02                                     ; $6B8C
    ldh [hState], a                               ; $6B8E

jr_007_6b90:
    ret                                           ; $6B90



; ================================================================================================================
; Mode0E_State1D
; The waiting object (as state 4) after a lost card; state $1E.
; -- cross-references, generated from the code --
; Calls: Object_CreateWithParam
; Writes: hState
; Listed in: Mode0E_StateTable
; ================================================================================================================
; C: handler of state $1D of mode $0E (word 29 of Mode0E_StateTable)
Mode0E_State1D::
    ld bc, $4890                                  ; $6B91
    ld de, ObjScript_02_5736_Mode0E_KittGamesHost_State15 ; $6B94
    call Object_CreateWithParam                   ; $6B97
    ld a, $1e                                     ; $6B9A
    ldh [hState], a                               ; $6B9C
    ret                                           ; $6B9E



; ================================================================================================================
; Mode0E_State1E
; A or B on a lost card: a sound; one time in eight (`Rng_Next` AND 7 = 0) line $24, the second chance, otherwise
; line $18; state 2.
; -- cross-references, generated from the code --
; Calls: Rng_Next
; Reads: wKeysNew
; Writes: hState, wMode0E_State1E_D943, wSndSfx1
; Listed in: Mode0E_StateTable
; ================================================================================================================
; C: handler of state $1E of mode $0E (word 30 of Mode0E_StateTable)
Mode0E_State1E::
    ld a, [wKeysNew]                              ; $6B9F
    and PADF_A | PADF_B                           ; $6BA2
    jr z, jr_007_6bc8                             ; $6BA4

    push af                                       ; $6BA6
    ld a, SFX1_03                                 ; $6BA7
    ld [wSndSfx1], a                              ; $6BA9
    pop af                                        ; $6BAC

    ; One time in eight: a second chance.
    call Rng_Next                                 ; $6BAD
    and $07                                       ; $6BB0
    jr z, jr_007_6bbe                             ; $6BB2

    ld a, $18                                     ; $6BB4
    ld [wMode0E_State1E_D943], a                  ; $6BB6
    ld a, $02                                     ; $6BB9
    ldh [hState], a                               ; $6BBB
    ret                                           ; $6BBD


jr_007_6bbe:
    ld a, $24                                     ; $6BBE
    ld [wMode0E_State1E_D943], a                  ; $6BC0
    ld a, $02                                     ; $6BC3
    ldh [hState], a                               ; $6BC5
    ret                                           ; $6BC7


jr_007_6bc8:
    ret                                           ; $6BC8



; ================================================================================================================
; Mode0E_KittGamesHost
; ModeTable entry $0E: BGB screens 0E:03-16 (the host who asks for the Kitts of the scratch card and the 15
; puzzle).
; -- cross-references, generated from the code --
; Calls: JumpTable_ByA
; Reads: hState
; Listed in: ModeTable
; ================================================================================================================
; C: ModeTable entry $0E: BGB screens 0E:03-16 (the host who asks for the Kitts of the scratch card and the 15 puzzle)
Mode0E_KittGamesHost::
    ldh a, [hState]                               ; $6BC9
    ld hl, Mode0E_StateTable                      ; $6BCB
    call JumpTable_ByA                            ; $6BCE
    jp Far_Return                                 ; $6BD1



; ================================================================================================================
; Mode0E_StateTable
; -- cross-references, generated from the code --
; Data: 66 bytes
; Address taken by: Mode0E_KittGamesHost
; ================================================================================================================
; C: state table of mode $0E, read by $0189 with hFF8E
Mode0E_StateTable::
    dw Mode0E_State00
    dw Mode0E_State01
    dw Mode0E_State02
    dw Mode0E_State03
    dw Mode0E_State04
    dw Mode0E_State05
    dw Mode0E_State06
    dw Mode0E_State07
    dw Mode0E_State08
    dw Mode0E_State09
    dw Mode0E_State0A
    dw Mode0E_State0B
    dw Mode0E_State0C
    dw Mode0E_State0D
    dw Mode0E_State0E
    dw Mode0E_State0F
    dw Mode0E_State10
    dw Mode0E_State11
    dw Mode0E_State12
    dw Mode0E_State13
    dw Mode0E_State14
    dw Mode0E_State15
    dw Mode0E_State16
    dw Mode0E_State0C
    dw Mode0E_State18
    dw Mode0E_State19
    dw Mode0E_State1A
    dw Mode0E_State12
    dw Mode0E_State13
    dw Mode0E_State1D
    dw Mode0E_State1E
    dw Mode0E_State1F
    dw Mode0E_State20


; ================================================================================================================
; Mode04_State00
; PLAY (the あそぶ menu, mode $04), set-up: tiles 16:5800 ($1800 bytes to $8000) and the map 1A:7000 (to $9800); the
; cursor remembered in `wMode04_State01_D8F8`; the return point (this mode, state 0); the frame callback
; `Frame_UpdateAll`; the LCD; the objects cleared and two created (the menu's script and its cursor); a fade in to
; state 1 with the menu's music. BGB screen: four items, the scratch card, the 15 puzzle, the slide show and the
; Strawberry Channel.
; -- cross-references, generated from the code --
; Calls: Copy_FarInline, Fade_GoTo, Far_Call, Lcd_Off, Lcd_SetupInline, Mode_SaveReturnD8F2, Object_Create,
;     Serial_SetFarCallback
; Reads: wMode04_State01_D8F8
; Writes: wMenu07_CursorUpdate_D8F4, wSndMusicReq
; Listed in: Mode04_StateTable
; ================================================================================================================
; C: handler of state $00 of mode $04 (word 0 of Mode04_StateTable)
Mode04_State00::
    ; Screen off; tiles and map.
    di                                            ; $6C16
    call Lcd_Off                                  ; $6C17
    call Copy_FarInline                           ; $6C1A

    dwb Gfx_16_5800_Mode04_PlayMenu_State00
    db $00, $80, $00, $18

    call Copy_FarInline                           ; $6C24

    dwb Map_1A_7000_Mode04_PlayMenu_State00
    db $00, $98, $00, $04

    ; The cursor where it was; the place to return to.
    ld a, [wMode04_State01_D8F8]                  ; $6C2E
    ld [wMenu07_CursorUpdate_D8F4], a             ; $6C31
    ld b, MODE_PLAY_MENU                          ; $6C34
    ld c, $00                                     ; $6C36
    call Mode_SaveReturnD8F2                      ; $6C38

    ; The callback and the LCD.
    call Serial_SetFarCallback                    ; $6C3B

    dwb Frame_UpdateAll

    call Lcd_SetupInline                          ; $6C41

    db $87, $e4, $d0, $e4, $00, $00, $00, $00, $ff, $00, $01

    ; Objects and scripts cleared, then two objects.
    ld b, BANK(Objects_ClearAll)                  ; $6C4F
    ld hl, Objects_ClearAll                       ; $6C51
    call Far_Call                                 ; $6C54
    ld b, BANK(ScriptSlots_Clear)                 ; $6C57
    ld hl, ScriptSlots_Clear                      ; $6C59
    call Far_Call                                 ; $6C5C
    ld de, ObjScript_02_598B_Mode0E_KittGamesHost_State08 + $160 ; $6C5F
    call Object_Create                            ; $6C62
    ld de, ObjScript_02_5B35_PlayMenu_ObjItemRecord + $10 ; $6C65
    call Object_Create                            ; $6C68

    ; The fade in and the music.
    ld b, MODE_PLAY_MENU                          ; $6C6B
    ld c, STATE_04_PLAY_MENU_SCRATCH_CARD_15      ; $6C6D
    call Fade_GoTo                                ; $6C6F
    push af                                       ; $6C72
    ld a, MUSIC_PLAY_MENU                         ; $6C73
    ld [wSndMusicReq], a                          ; $6C75
    pop af                                        ; $6C78
    ei                                            ; $6C79
    ret                                           ; $6C7A



; ================================================================================================================
; Mode04_State01
; PLAY running; the menu's object script moves the cursor (`wMenu07_CursorUpdate_D8F4`). When the choice flag (bit
; 0 of `wObjResult`) is set: the cursor remembered; the slide show (item 2) with no photo in the album
; (`wAlbum_SlotOp6D18_D932` 0) shows message 9 and stays; otherwise `wMode0E_State1E_D943` cleared and a fade to
; the target in `hMenuMode` / `hMenuState`. B: a sound, the cursor remembered, the main menu.
; -- cross-references, generated from the code --
; Calls: Fade_GoToB, Message_Show
; Reads: hMenuMode, hMenuState, wAlbum_SlotOp6D18_D932, wKeysNew, wMenu07_CursorUpdate_D8F4, wObjResult
; Writes: hMode, hState, wMode04_State01_D8F8, wMode0E_State1E_D943, wSndSfx3
; Listed in: Mode04_StateTable
; ================================================================================================================
; C: handler of state $01 of mode $04 (word 1 of Mode04_StateTable)
Mode04_State01::
    ld a, [wObjResult]                            ; $6C7B
    bit 0, a                                      ; $6C7E
    jr z, jr_007_6caa                             ; $6C80

    ld a, [wMenu07_CursorUpdate_D8F4]             ; $6C82
    ld [wMode04_State01_D8F8], a                  ; $6C85

    ; The slide show needs at least one photo: message 9 otherwise.
    cp $02                                        ; $6C88
    jr nz, jr_007_6c98                            ; $6C8A

    ld a, [wAlbum_SlotOp6D18_D932]                ; $6C8C
    and a                                         ; $6C8F
    jr nz, jr_007_6c98                            ; $6C90

    ld a, $09                                     ; $6C92
    call Message_Show                             ; $6C94
    ret                                           ; $6C97


jr_007_6c98:
    xor a                                         ; $6C98
    ld [wMode0E_State1E_D943], a                  ; $6C99
    ldh a, [hMenuMode]                            ; $6C9C
    ldh [hMode], a                                ; $6C9E
    ld b, a                                       ; $6CA0
    ldh a, [hMenuState]                           ; $6CA1
    ldh [hState], a                               ; $6CA3
    ld c, a                                       ; $6CA5
    call Fade_GoToB                               ; $6CA6
    ret                                           ; $6CA9


jr_007_6caa:
    ld a, [wKeysNew]                              ; $6CAA

    ; B: back to the main menu.
    bit PADB_B, a                                 ; $6CAD
    jr z, jr_007_6cc6                             ; $6CAF

    push af                                       ; $6CB1
    ld a, SFX3_08                                 ; $6CB2
    ld [wSndSfx3], a                              ; $6CB4
    pop af                                        ; $6CB7
    ld a, [wMenu07_CursorUpdate_D8F4]             ; $6CB8
    ld [wMode04_State01_D8F8], a                  ; $6CBB
    ld b, MODE_MAIN_MENU                          ; $6CBE
    ld c, $00                                     ; $6CC0
    call Fade_GoToB                               ; $6CC2
    ret                                           ; $6CC5


jr_007_6cc6:
    ret                                           ; $6CC6



; ================================================================================================================
; Mode04_PlayMenu
; ModeTable entry $04: BGB screen 04:01 (scratch card / 15 puzzle / slide show / Strawberry Channel).
; -- cross-references, generated from the code --
; Calls: JumpTable_ByA
; Reads: hState
; Listed in: ModeTable
; ================================================================================================================
; C: ModeTable entry $04: BGB screen 04:01 (scratch card / 15 puzzle / slide show / Strawberry Channel)
Mode04_PlayMenu::
    ldh a, [hState]                               ; $6CC7
    ld hl, Mode04_StateTable                      ; $6CC9
    call JumpTable_ByA                            ; $6CCC
    jp Far_Return                                 ; $6CCF



; ================================================================================================================
; Mode04_StateTable
; State table of mode $04, read by $0189 with hFF8E.
; -- cross-references, generated from the code --
; Address taken by: CameraFrame_Type04, CameraFrame_Type05, CameraFrame_Type06, CameraFrame_Type08,
;     CameraFrame_Type09, CameraFrame_Type10, CameraFrame_Type12, CameraFrame_Type13 (+ 10 more)
; Listed in: CameraFrame_Type00to03_Tbl4501, StrawberryCh_PageAddr_Tbl4E70
; ================================================================================================================
; C: state table of mode $04, read by $0189 with hFF8E
Mode04_StateTable::
    dw Mode04_State00
    dw Mode04_State01

    db $02, $fc, $fc, $fc, $fc, $02, $07, $07, $07, $07, $02, $05, $05, $05, $05, $02
    db $04, $04, $04, $04, $02, $09, $09, $09, $09, $02, $00, $01, $02, $03, $02, $0c
    db $0d, $0e, $0f, $02, $2a, $11, $07, $13, $02, $28, $11, $07, $13, $02, $1a, $1b
    db $07, $07, $02, $14, $15, $05, $05, $02, $05, $05, $14, $15, $02, $06, $06, $22
    db $06, $02, $07, $07, $07, $18, $02, $18, $05, $05, $19, $02, $2a, $05, $05, $20
    db $02, $3c, $3d, $3e, $39, $02, $3c, $3d, $3e, $3f, $02, $40, $41, $42, $43, $02
    db $4c, $4d, $4e, $4f, $02, $54, $55, $56, $57, $02, $58, $59, $5a, $5b, $02, $5c
    db $5d, $5e, $5f, $02, $60, $61, $62, $63, $02, $64, $65, $66, $67, $ff, $02, $fc
    db $fc, $00, $00, $02, $04, $04, $00, $00, $02, $05, $05, $00, $00, $02, $06, $06
    db $00, $00, $02, $07, $07, $00, $00, $02, $09, $09, $00, $00, $02, $11, $13, $00
    db $00, $02, $10, $12, $00, $00, $02, $1c, $1e, $00, $00, $02, $1d, $1f, $00, $00
    db $02, $2a, $07, $00, $00, $02, $2b, $07, $00, $00, $02, $2a, $16, $00, $00, $02
    db $2b, $20, $00, $00, $02, $2d, $2f, $00, $00, $02, $34, $36, $00, $00, $02, $35
    db $37, $00, $00, $02, $48, $4a, $00, $00, $ff, $02, $fc, $fc, $00, $00, $02, $04
    db $04, $00, $00, $02, $05, $05, $00, $00, $02, $06, $06, $00, $00, $02, $07, $07
    db $00, $00, $02, $09, $09, $00, $00, $02, $14, $15, $00, $00, $02, $1a, $1b, $00
    db $00, $02, $22, $07, $00, $00, $02, $1a, $07, $00, $00, $02, $07, $1b, $00, $00
    db $02, $07, $20, $00, $00, $02, $2a, $20, $00, $00, $02, $28, $20, $00, $00, $02
    db $50, $51, $00, $00, $02, $3a, $3b, $00, $00, $02, $32, $33, $00, $00, $ff, $02
    db $fc, $fc, $00, $00, $02, $04, $04, $00, $00, $02, $05, $05, $00, $00, $02, $06
    db $06, $00, $00, $02, $07, $07, $00, $00, $02, $09, $09, $00, $00, $02, $14, $15
    db $00, $00, $02, $1a, $1b, $00, $00, $02, $22, $07, $00, $00, $02, $1a, $07, $00
    db $00, $02, $07, $1b, $00, $00, $02, $07, $20, $00, $00, $02, $2a, $20, $00, $00
    db $02, $28, $20, $00, $00, $02, $50, $51, $00, $00, $02, $52, $53, $00, $00, $02
    db $32, $33, $00, $00, $ff, $02, $fc, $00, $00, $00, $02, $04, $00, $00, $00, $02
    db $05, $00, $00, $00, $02, $06, $00, $00, $00, $02, $07, $00, $00, $00, $02, $08
    db $00, $00, $00, $02, $09, $00, $00, $00, $02, $0a, $00, $00, $00, $02, $0b, $00
    db $00, $00, $02, $16, $00, $00, $00, $02, $17, $00, $00, $00, $02, $18, $00, $00
    db $00, $02, $19, $00, $00, $00, $02, $1a, $00, $00, $00, $02, $1b, $00, $00, $00
    db $02, $20, $00, $00, $00, $02, $21, $00, $00, $00, $02, $22, $00, $00, $00, $02
    db $23, $00, $00, $00, $02, $24, $00, $00, $00, $02, $25, $00, $00, $00, $02, $26
    db $00, $00, $00, $02, $27, $00, $00, $00, $02, $2a, $00, $00, $00, $02, $28, $00
    db $00, $00, $02, $2b, $00, $00, $00, $02, $29, $00, $00, $00, $02, $30, $00, $00
    db $00, $02, $31, $00, $00, $00, $02, $32, $00, $00, $00, $02, $33, $00, $00, $00
    db $02, $38, $00, $00, $00, $02, $44, $00, $00, $00, $02, $45, $00, $00, $00, $02
    db $46, $00, $00, $00, $02, $47, $00, $00, $00, $02, $2e, $00, $00, $00, $ff, $01
    db $00, $01, $02, $03, $01, $04, $05, $06, $07, $01, $08, $09, $0a, $0b, $01, $00
    db $01, $02, $03, $01, $04, $05, $06, $07, $01, $08, $09, $0a, $0b, $01, $00, $01
    db $02, $03, $01, $04, $05, $06, $07, $01, $08, $09, $0a, $0b, $01, $0c, $0d, $0e
    db $0f, $01, $10, $11, $12, $13, $01, $14, $15, $16, $17, $01, $18, $19, $1a, $1b
    db $01, $10, $11, $12, $13, $01, $14, $15, $16, $17, $01, $18, $19, $1a, $1b, $01
    db $10, $11, $12, $13, $01, $14, $15, $16, $17, $01, $18, $19, $1a, $1b, $01, $1c
    db $1d, $1e, $1f, $01, $08, $09, $0a, $0b, $ff, $04, $00, $04, $02, $06, $04, $00
    db $01, $02, $03, $04, $00, $04, $02, $06, $04, $00, $01, $02, $03, $04, $00, $04
    db $02, $06, $04, $00, $01, $02, $03, $04, $00, $04, $02, $06, $04, $00, $01, $02
    db $03, $04, $00, $04, $02, $06, $02, $08, $09, $0a, $0b, $05, $00, $09, $0c, $0d
    db $09, $00, $09, $0e, $0f, $08, $05, $09, $07, $0f, $1e, $00, $09, $0e, $0f, $ff
    db $01, $00, $01, $02, $03, $01, $04, $05, $06, $07, $01, $00, $01, $02, $03, $01
    db $08, $09, $0a, $0b, $ff, $01, $00, $01, $02, $03, $01, $04, $05, $06, $07, $01
    db $00, $01, $02, $03, $01, $08, $09, $0a, $0b, $01, $00, $01, $02, $03, $01, $04
    db $05, $06, $07, $01, $00, $01, $02, $03, $01, $08, $09, $0a, $0b, $01, $0c, $0d
    db $0e, $0f, $01, $08, $09, $0a, $0b, $01, $10, $11, $12, $13, $02, $14, $15, $16
    db $17, $01, $10, $11, $12, $13, $01, $18, $19, $1a, $1b, $02, $1c, $1d, $1e, $1f
    db $01, $18, $19, $1a, $1b, $01, $10, $11, $12, $13, $02, $14, $15, $16, $17, $01
    db $10, $11, $12, $13, $01, $18, $19, $1a, $1b, $02, $1c, $1d, $1e, $1f, $01, $18
    db $19, $1a, $1b, $01, $10, $11, $12, $13, $02, $14, $15, $16, $17, $01, $10, $11
    db $12, $13, $01, $18, $19, $1a, $1b, $02, $1c, $1d, $1e, $1f, $01, $18, $19, $1a
    db $1b, $01, $10, $11, $12, $13, $02, $14, $15, $16, $17, $01, $10, $11, $12, $13
    db $01, $18, $19, $1a, $1b, $02, $1c, $1d, $1e, $1f, $01, $18, $19, $1a, $1b, $01
    db $10, $11, $12, $13, $02, $14, $15, $16, $17, $01, $10, $11, $12, $13, $01, $18
    db $19, $1a, $1b, $02, $1c, $1d, $1e, $1f, $01, $18, $19, $1a, $1b, $ff, $02, $1c
    db $1d, $1e, $1f, $01, $18, $19, $1a, $1b, $01, $10, $11, $12, $13, $02, $14, $15
    db $16, $17, $01, $10, $11, $12, $13, $01, $18, $19, $1a, $1b, $ff, $04, $00, $01
    db $02, $03, $04, $00, $01, $04, $05, $04, $00, $01, $06, $07, $04, $00, $01, $08
    db $09, $04, $0c, $0d, $0e, $0f, $06, $10, $11, $12, $13, $09, $10, $11, $0a, $0b
    db $ff, $01, $04, $05, $06, $07, $01, $08, $09, $0a, $0b, $01, $0c, $0d, $0e, $0f
    db $01, $08, $09, $0a, $0b, $ff, $01, $04, $05, $06, $07, $01, $08, $09, $0a, $0b
    db $01, $0c, $0d, $0e, $0f, $01, $08, $09, $0a, $0b, $01, $04, $05, $06, $07, $01
    db $08, $09, $0a, $0b, $01, $0c, $0d, $0e, $0f, $01, $08, $09, $0a, $0b, $01, $04
    db $05, $06, $07, $01, $08, $09, $0a, $0b, $01, $0c, $0d, $0e, $0f, $01, $10, $11
    db $12, $13, $01, $0c, $0d, $0e, $0f, $01, $08, $09, $0a, $0b, $01, $04, $05, $06
    db $07, $01, $00, $01, $02, $03, $01, $04, $05, $06, $07, $01, $08, $09, $0a, $0b
    db $01, $0c, $0d, $0e, $0f, $01, $10, $11, $12, $13, $01, $0c, $0d, $0e, $0f, $01
    db $08, $09, $0a, $0b, $01, $04, $05, $06, $07, $01, $00, $01, $02, $03, $01, $04
    db $05, $06, $07, $01, $08, $09, $0a, $0b, $01, $0c, $0d, $0e, $0f, $01, $10, $11
    db $12, $13, $01, $0c, $0d, $0e, $0f, $01, $08, $09, $0a, $0b, $01, $04, $05, $06
    db $07, $01, $00, $01, $02, $03, $01, $04, $05, $06, $07, $01, $08, $09, $0a, $0b
    db $01, $0c, $0d, $0e, $0f, $01, $10, $11, $12, $13, $01, $0c, $0d, $0e, $0f, $01
    db $08, $09, $0a, $0b, $01, $04, $05, $06, $07, $01, $00, $01, $02, $03, $01, $04
    db $05, $06, $07, $01, $08, $09, $0a, $0b, $01, $0c, $0d, $0e, $0f, $01, $10, $11
    db $12, $13, $01, $0c, $0d, $0e, $0f, $01, $08, $09, $0a, $0b, $ff, $01, $04, $05
    db $06, $07, $01, $08, $09, $0a, $0b, $01, $0c, $0d, $0e, $0f, $01, $08, $09, $0a
    db $0b, $01, $04, $05, $06, $07, $01, $08, $09, $0a, $0b, $01, $0c, $0d, $0e, $0f
    db $01, $08, $09, $0a, $0b, $01, $04, $05, $06, $07, $01, $08, $09, $0a, $0b, $01
    db $0c, $0d, $0e, $0f, $01, $08, $09, $0a, $0b, $01, $04, $05, $06, $07, $01, $00
    db $01, $02, $03, $01, $04, $05, $06, $07, $01, $08, $09, $0a, $0b, $01, $0c, $0d
    db $0e, $0f, $01, $10, $11, $12, $13, $01, $0c, $0d, $0e, $0f, $01, $08, $09, $0a
    db $0b, $01, $04, $05, $06, $07, $01, $00, $01, $02, $03, $01, $04, $05, $06, $07
    db $01, $08, $09, $0a, $0b, $01, $0c, $0d, $0e, $0f, $01, $10, $11, $12, $13, $01
    db $0c, $0d, $0e, $0f, $01, $08, $09, $0a, $0b, $01, $04, $05, $06, $07, $01, $00
    db $01, $02, $03, $01, $04, $05, $06, $07, $01, $08, $09, $0a, $0b, $01, $0c, $0d
    db $0e, $0f, $01, $10, $11, $12, $13, $01, $0c, $0d, $0e, $0f, $01, $08, $09, $0a
    db $0b, $01, $04, $05, $06, $07, $01, $00, $01, $02, $03, $01, $04, $05, $06, $07
    db $01, $08, $09, $0a, $0b, $01, $0c, $0d, $0e, $0f, $01, $10, $11, $12, $13, $01
    db $0c, $0d, $0e, $0f, $01, $08, $09, $0a, $0b, $01, $04, $05, $06, $07, $01, $00
    db $01, $02, $03, $01, $04, $05, $06, $07, $01, $08, $09, $0a, $0b, $01, $0c, $0d
    db $0e, $0f, $01, $10, $11, $12, $13, $01, $14, $15, $16, $17, $01, $00, $01, $02
    db $03, $01, $04, $05, $06, $07, $01, $08, $09, $0a, $0b, $01, $0c, $0d, $0e, $0f
    db $01, $10, $11, $12, $13, $01, $14, $15, $16, $17, $01, $00, $01, $02, $03, $01
    db $04, $05, $06, $07, $01, $08, $09, $0a, $0b, $01, $0c, $0d, $0e, $0f, $01, $10
    db $11, $12, $13, $01, $14, $15, $16, $17, $01, $00, $01, $02, $03, $01, $04, $05
    db $06, $07, $01, $08, $09, $0a, $0b, $01, $0c, $0d, $0e, $0f, $01, $10, $11, $12
    db $13, $01, $14, $15, $16, $17, $01, $00, $01, $02, $03, $01, $04, $05, $06, $07
    db $01, $08, $09, $0a, $0b, $01, $0c, $0d, $0e, $0f, $01, $10, $11, $12, $13, $01
    db $14, $15, $16, $17, $01, $00, $01, $02, $03, $01, $04, $05, $06, $07, $01, $08
    db $09, $0a, $0b, $01, $0c, $0d, $0e, $0f, $01, $10, $11, $12, $13, $01, $0c, $0d
    db $0e, $0f, $01, $08, $09, $0a, $0b, $01, $04, $05, $06, $07, $01, $00, $01, $02
    db $03, $01, $04, $05, $06, $07, $01, $08, $09, $0a, $0b, $01, $0c, $0d, $0e, $0f
    db $01, $08, $09, $0a, $0b, $01, $04, $05, $06, $07, $01, $08, $09, $0a, $0b, $01
    db $0c, $0d, $0e, $0f, $01, $08, $09, $0a, $0b, $ff, $01, $00, $01, $02, $03, $01
    db $04, $05, $06, $07, $01, $08, $09, $0a, $0b, $01, $0c, $0d, $0e, $0f, $01, $10
    db $11, $12, $13, $01, $14, $15, $16, $17, $ff, $01, $00, $01, $02, $03, $01, $04
    db $05, $06, $07, $01, $08, $09, $0a, $0b, $01, $0c, $0d, $0e, $0f, $01, $10, $11
    db $12, $13, $01, $14, $15, $16, $17, $01, $18, $19, $1a, $1b, $01, $1c, $1d, $1e
    db $1f, $01, $00, $01, $02, $03, $01, $04, $05, $06, $07, $01, $08, $09, $0a, $0b
    db $01, $0c, $0d, $0e, $0f, $01, $10, $11, $12, $13, $01, $14, $15, $16, $17, $01
    db $18, $19, $1a, $1b, $01, $1c, $1d, $1e, $1f, $01, $00, $01, $02, $03, $01, $04
    db $05, $06, $07, $01, $08, $09, $0a, $0b, $01, $0c, $0d, $0e, $0f, $01, $10, $11
    db $12, $13, $01, $14, $15, $16, $17, $01, $18, $19, $1a, $1b, $01, $1c, $1d, $1e
    db $1f, $01, $20, $21, $22, $23, $01, $24, $25, $26, $27, $01, $28, $29, $2a, $2b
    db $01, $2c, $2d, $2e, $2f, $01, $30, $31, $32, $33, $01, $34, $35, $36, $37, $01
    db $38, $39, $3a, $3b, $01, $3c, $3d, $3e, $3f, $01, $40, $41, $42, $43, $01, $44
    db $45, $46, $47, $01, $48, $49, $4a, $4b, $01, $4c, $4d, $4e, $4f, $01, $50, $51
    db $52, $53, $01, $54, $55, $56, $57, $01, $38, $39, $3a, $3b, $01, $3c, $3d, $3e
    db $3f, $01, $40, $41, $42, $43, $01, $44, $45, $46, $47, $01, $48, $49, $4a, $4b
    db $01, $4c, $4d, $4e, $4f, $01, $50, $51, $52, $53, $01, $54, $55, $56, $57, $01
    db $38, $39, $3a, $3b, $01, $3c, $3d, $3e, $3f, $01, $40, $41, $42, $43, $01, $44
    db $45, $46, $47, $01, $48, $49, $4a, $4b, $01, $4c, $4d, $4e, $4f, $01, $50, $51
    db $52, $53, $01, $54, $55, $56, $57, $01, $38, $39, $3a, $3b, $01, $3c, $3d, $3e
    db $3f, $01, $40, $41, $42, $43, $01, $44, $45, $46, $47, $01, $48, $49, $4a, $4b
    db $01, $4c, $4d, $4e, $4f, $01, $50, $51, $52, $53, $01, $54, $55, $56, $57, $01
    db $58, $59, $5a, $5b, $01, $5c, $5d, $5e, $5f, $01, $60, $61, $62, $63, $01, $64
    db $65, $66, $67, $01, $68, $69, $6a, $6b, $01, $6c, $6d, $6e, $6f, $01, $70, $71
    db $72, $73, $01, $5c, $5d, $5e, $5f, $01, $60, $61, $62, $63, $01, $64, $65, $66
    db $67, $01, $68, $69, $6a, $6b, $01, $6c, $6d, $6e, $6f, $01, $70, $71, $72, $73
    db $01, $5c, $5d, $5e, $5f, $01, $60, $61, $62, $63, $01, $64, $65, $66, $67, $01
    db $68, $69, $6a, $6b, $01, $6c, $6d, $6e, $6f, $01, $70, $71, $72, $73, $01, $5c
    db $5d, $5e, $5f, $01, $74, $75, $76, $77, $01, $78, $79, $7a, $7b, $10, $7c, $7d
    db $7e, $7f, $ff, $05, $fc, $fc, $fc, $fc, $02, $30, $31, $32, $33, $02, $34, $35
    db $36, $37, $02, $38, $39, $3a, $3b, $02, $30, $31, $32, $33, $02, $34, $35, $36
    db $37, $02, $38, $39, $3a, $3b, $02, $30, $31, $32, $33, $02, $34, $35, $36, $37
    db $02, $38, $39, $3a, $3b, $02, $30, $31, $32, $33, $02, $34, $35, $36, $37, $02
    db $38, $39, $3a, $3b, $02, $30, $31, $32, $33, $02, $34, $35, $36, $37, $02, $38
    db $39, $3a, $3b, $02, $fc, $fc, $fc, $fc, $19, $00, $01, $fc, $fc, $02, $fc, $fc
    db $fc, $fc, $19, $04, $05, $fc, $fc, $02, $fc, $fc, $fc, $fc, $19, $06, $07, $fc
    db $fc, $02, $fc, $fc, $fc, $fc, $19, $08, $09, $0a, $0b, $02, $fc, $fc, $fc, $fc
    db $19, $02, $03, $fc, $fc, $02, $fc, $fc, $fc, $fc, $19, $0c, $0d, $0e, $0f, $02
    db $fc, $fc, $fc, $fc, $1e, $10, $11, $12, $13, $02, $fc, $fc, $fc, $fc, $1e, $14
    db $15, $16, $17, $02, $fc, $fc, $fc, $fc, $19, $18, $19, $1a, $1b, $02, $fc, $fc
    db $fc, $fc, $1e, $1c, $1d, $1e, $1f, $02, $fc, $fc, $fc, $fc, $1e, $20, $21, $22
    db $23, $02, $fc, $fc, $fc, $fc, $1e, $24, $25, $26, $27, $02, $fc, $fc, $fc, $fc
    db $1e, $28, $29, $2a, $2b, $02, $fc, $fc, $fc, $fc, $19, $2c, $2d, $fc, $fc, $02
    db $fc, $fc, $fc, $fc, $19, $2e, $2f, $fc, $fc, $19, $2e, $2f, $fc, $fc, $19, $2e
    db $2f, $fc, $fc, $ff

    ; padding
    ds $996, $00
