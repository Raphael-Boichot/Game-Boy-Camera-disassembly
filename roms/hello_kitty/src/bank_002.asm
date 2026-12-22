; Pocket Camera Hello Kitty (Japan), bank $02. Written by tools/make_source.py from roms/hello_kitty/pocketcamera_kitty.sym and the tables of
; roms/hello_kitty/disasm/ (mgbdis + tools/sym_fix.py). The comment of a label is its tag (C / I / ?) and note; `; $XXXX` is the ROM address.


SECTION "ROM Bank $002", ROMX[$4000], BANK[$2]


; ================================================================================================================
; Leftover_02_4000_ObjScript
; -- cross-references, generated from the code --
; Data: 8 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: leftover: 8 bytes (02:4000-4007) an object script of the form of the next one (02:4008): two words, then the
; command $1F1E (ObjCmd_Jump) back to $4000, a loop; nothing points at it and no run reads it
Leftover_02_4000_ObjScript::
    db $10, $80, $1c, $46, $1e, $1f, $00, $40


; ================================================================================================================
; ObjScript_02_4008_Mode0F_FifteenPuzzle_State0A
; -- cross-references, generated from the code --
; Data: 192 bytes
; Shown on: mode $0E state $04, mode $0E state $06, mode $0E state $09, mode $0E state $0D, mode $0E state $10,
;     mode $0E state $12 (+ 10 more)
; Address taken by: Puzzle15_ObjMoving
; Listed in: ObjScript_02_5032_Mode11_StrawberryChannel_State04, ObjScript_02_5087_Mode0F_FifteenPuzzle_State0A,
;     ObjScript_02_50C8_Mode0F_FifteenPuzzle_State0A, ObjScript_02_521E_Puzzle15_ObjTick,
;     ObjScript_02_5239_Puzzle15_ObjTick, ObjScript_02_5254_Puzzle15_ObjTick, ObjScript_02_526F_Puzzle15_ObjTick,
;     ObjScript_02_539F_Mode0F_FifteenPuzzle_State07 (+ 3 more)
; ================================================================================================================
; C: read in the runs by Object_RunAll, ObjCmd_Jump; first read on the screen Mode0F_FifteenPuzzle_State0A
; (trace/read_screens_kitty*.npz); kind OAM from the evidence of tools/kitty_layout_kinds.py
ObjScript_02_4008_Mode0F_FifteenPuzzle_State0A::
    db $08, $80
    dw OamList_03_4118_Mode0E_KittGamesHost_State13 + $54C
    dw ObjCmd_Jump
    dw ObjScript_02_4008_Mode0F_FifteenPuzzle_State0A
    db $10, $80
    dw OamList_03_4118_Mode0E_KittGamesHost_State13
    dw ObjCmd_Jump
    dw ObjScript_02_4008_Mode0F_FifteenPuzzle_State0A + $8
    db $10, $80
    dw OamList_03_4118_Mode0E_KittGamesHost_State13 + $94
    dw ObjCmd_Jump
    dw ObjScript_02_4008_Mode0F_FifteenPuzzle_State0A + $10
    db $10, $80
    dw OamList_03_4118_Mode0E_KittGamesHost_State13 + $128
    dw ObjCmd_Jump
    dw ObjScript_02_4008_Mode0F_FifteenPuzzle_State0A + $18
    db $10, $80
    dw OamList_03_4118_Mode0E_KittGamesHost_State13 + $1BC
    dw ObjCmd_Jump
    dw ObjScript_02_4008_Mode0F_FifteenPuzzle_State0A + $20
    db $10, $80
    dw OamList_03_4118_Mode0E_KittGamesHost_State13 + $234
    dw ObjCmd_Jump
    dw ObjScript_02_4008_Mode0F_FifteenPuzzle_State0A + $28
    db $10, $80
    dw OamList_03_4118_Mode0E_KittGamesHost_State13 + $2AC
    dw ObjCmd_Jump
    dw ObjScript_02_4008_Mode0F_FifteenPuzzle_State0A + $30
    db $10, $80
    dw OamList_03_4118_Mode0E_KittGamesHost_State13 + $324
    dw ObjCmd_Jump
    dw ObjScript_02_4008_Mode0F_FifteenPuzzle_State0A + $38
    db $10, $80
    dw OamList_03_4118_Mode0E_KittGamesHost_State13 + $39C
    dw ObjCmd_Jump
    dw ObjScript_02_4008_Mode0F_FifteenPuzzle_State0A + $40
    db $10, $80
    dw OamList_03_4118_Mode0E_KittGamesHost_State13 + $414
    dw ObjCmd_Jump
    dw ObjScript_02_4008_Mode0F_FifteenPuzzle_State0A + $48
    db $10, $80
    dw OamList_03_4118_Mode0E_KittGamesHost_State13 + $48C
    dw ObjCmd_Jump
    dw ObjScript_02_4008_Mode0F_FifteenPuzzle_State0A + $50
    db $08, $80
    dw OamList_03_4118_Mode0E_KittGamesHost_State13 + $550
    dw ObjCmd_Jump
    dw ObjScript_02_4008_Mode0F_FifteenPuzzle_State0A + $58
    db $10, $80
    dw OamList_03_4118_Mode0E_KittGamesHost_State13 + $554
    dw ObjCmd_Jump
    dw ObjScript_02_4008_Mode0F_FifteenPuzzle_State0A + $60
    db $10, $80
    dw OamList_03_4118_Mode0E_KittGamesHost_State13 + $5E8
    dw ObjCmd_Jump
    dw ObjScript_02_4008_Mode0F_FifteenPuzzle_State0A + $68
    db $10, $80
    dw OamList_03_4118_Mode0E_KittGamesHost_State13 + $67C
    dw ObjCmd_Jump
    dw ObjScript_02_4008_Mode0F_FifteenPuzzle_State0A + $70
    db $10, $80
    dw OamList_03_4118_Mode0E_KittGamesHost_State13 + $710
    db $10, $80
    dw OamList_03_4118_Mode0E_KittGamesHost_State13 + $718
    db $10, $80
    dw OamList_03_4118_Mode0E_KittGamesHost_State13 + $720
    db $10, $80
    dw OamList_03_4118_Mode0E_KittGamesHost_State13 + $728
    dw ObjCmd_Jump
    dw ObjScript_02_4008_Mode0F_FifteenPuzzle_State0A + $78
    db $10, $80
    dw OamList_03_4118_Mode0E_KittGamesHost_State13 + $730
    db $10, $80
    dw OamList_03_4118_Mode0E_KittGamesHost_State13 + $734
    dw ObjCmd_Jump
    dw ObjScript_02_4008_Mode0F_FifteenPuzzle_State0A + $8C
    db $0a, $80, $e0, $48, $1e, $1f, $a0, $40, $10, $80
    dw OamList_03_4118_Mode0E_KittGamesHost_State13 + $738
    dw ObjCmd_Jump
    dw ObjScript_02_4008_Mode0F_FifteenPuzzle_State0A + $A0
    db $10, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $60
    dw ObjCmd_Jump
    dw ObjScript_02_4008_Mode0F_FifteenPuzzle_State0A + $A8
    db $10, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $88
    dw ObjCmd_Jump
    dw ObjScript_02_4008_Mode0F_FifteenPuzzle_State0A + $B0
    db $10, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $C8
    dw ObjCmd_Jump
    dw ObjScript_02_4008_Mode0F_FifteenPuzzle_State0A + $B8


; ================================================================================================================
; Leftover_02_40C8
; -- cross-references, generated from the code --
; Data: 72 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: 72 bytes (02:40C8-410F) that no run reads or executes and that no code names
Leftover_02_40C8::
    db $0a, $80, $f0, $48, $1e, $1f, $c8, $40, $0a, $80, $f8, $48, $1e, $1f, $d0, $40
    db $0a, $80, $04, $49, $1e, $1f, $d8, $40, $0a, $80, $0c, $49, $1e, $1f, $e0, $40
    db $0a, $80, $18, $49, $1e, $1f, $e8, $40, $0a, $80, $24, $49, $1e, $1f, $f0, $40
    db $0a, $80, $2c, $49, $1e, $1f, $f8, $40, $0a, $80, $38, $49, $1e, $1f, $00, $41
    db $10, $80, $04, $4b, $1e, $1f, $08, $41


; ================================================================================================================
; ObjScript_02_4110_Mode00_BootAndTitle_State00
; -- cross-references, generated from the code --
; Data: 484 bytes
; Shown on: mode $00 state $07, mode $01 state $00, mode $01 state $01, mode $04 state $00, mode $0F state $08,
;     mode $10 state $00 (+ 7 more)
; Listed in: ObjScript_02_5016_Mode11_StrawberryChannel_State00,
;     ObjScript_02_5032_Mode11_StrawberryChannel_State04, ObjScript_02_54E3_Scratch_CursorUpdate,
;     ObjScript_02_565E_Scratch_ObjTick, ObjScript_02_5691_Mode10_ScratchCard_State03,
;     ObjScript_02_56A9_Mode10_ScratchCard_State02, ObjScript_02_5B35_PlayMenu_ObjItemRecord,
;     ObjScript_02_5B83_Mode00_BootAndTitle_State00 (+ 1 more)
; ================================================================================================================
; C: read in the runs by Object_RunAll, ObjCmd_Jump; first read on the screen Mode00_BootAndTitle_State00
; (trace/read_screens_kitty*.npz); kind OAM from the evidence of tools/kitty_layout_kinds.py
ObjScript_02_4110_Mode00_BootAndTitle_State00::
    db $08, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $F0
    db $10, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $140
    db $20, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $190
    db $20, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $1DC
    db $14, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $210
    dw ObjCmd_Jump
    dw ObjScript_02_4110_Mode00_BootAndTitle_State00
    db $08, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $23C
    db $08, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $24C
    db $08, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $25C
    db $08, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $24C
    dw ObjCmd_Jump
    dw ObjScript_02_4110_Mode00_BootAndTitle_State00 + $18
    db $08, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $26C
    db $08, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $27C
    db $08, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $28C
    db $08, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $27C
    dw ObjCmd_Jump
    dw ObjScript_02_4110_Mode00_BootAndTitle_State00 + $2C
    db $04, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $29C
    db $04, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $2BC
    dw ObjCmd_Jump
    dw ObjScript_02_4110_Mode00_BootAndTitle_State00 + $40
    db $10, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $2DC
    dw ObjCmd_Jump
    dw ObjScript_02_4110_Mode00_BootAndTitle_State00 + $4C
    db $10, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $318
    dw ObjCmd_Jump
    dw ObjScript_02_4110_Mode00_BootAndTitle_State00 + $54
    db $10, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $334
    dw ObjCmd_Jump
    dw ObjScript_02_4110_Mode00_BootAndTitle_State00 + $5C
    db $10, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $35C
    dw ObjCmd_Jump
    dw ObjScript_02_4110_Mode00_BootAndTitle_State00 + $64
    db $10, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $384
    dw ObjCmd_Jump
    dw ObjScript_02_4110_Mode00_BootAndTitle_State00 + $6C
    db $10, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $3A8
    dw ObjCmd_Jump
    dw ObjScript_02_4110_Mode00_BootAndTitle_State00 + $74
    db $10, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $3D0
    dw ObjCmd_Jump
    dw ObjScript_02_4110_Mode00_BootAndTitle_State00 + $7C
    db $20, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $3F8
    db $20, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $408
    dw ObjCmd_Jump
    dw ObjScript_02_4110_Mode00_BootAndTitle_State00 + $84
    db $10, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $418
    db $10, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $420
    dw ObjCmd_Jump
    dw ObjScript_02_4110_Mode00_BootAndTitle_State00 + $90
    db $10, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $428
    dw ObjCmd_Jump
    dw ObjScript_02_4110_Mode00_BootAndTitle_State00 + $9C
    db $08, $80, $28, $4d, $08, $80, $48, $4d, $08, $80, $68, $4d, $08, $80, $48, $4d
    db $1e, $1f, $b4, $41, $10, $80, $88, $4d, $1e, $1f, $c8, $41, $10, $80, $a0, $4d
    db $1e, $1f, $d0, $41, $20, $80, $b8, $4d, $20, $80, $ec, $4d, $1e, $1f, $d8, $41
    db $20, $80, $20, $4e, $20, $80, $5c, $4e, $1e, $1f, $e4, $41, $20, $80, $98, $4e
    db $20, $80, $d4, $4e, $1e, $1f, $f0, $41, $20, $80, $10, $4f, $20, $80, $44, $4f
    db $1e, $1f, $fc, $41, $20, $80, $78, $4f, $20, $80, $b4, $4f, $1e, $1f, $08, $42
    db $0a, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $770
    db $28, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $710
    dw ObjCmd_Jump
    dw ObjScript_02_4110_Mode00_BootAndTitle_State00 + $104
    db $0a, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $718
    db $0a, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $770
    db $1e, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $718
    dw ObjCmd_Jump
    dw ObjScript_02_4110_Mode00_BootAndTitle_State00 + $110
    db $14, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $720
    db $0a, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $770
    db $14, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $720
    dw ObjCmd_Jump
    dw ObjScript_02_4110_Mode00_BootAndTitle_State00 + $120
    db $1e, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $728
    db $0a, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $770
    db $0a, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $728
    dw ObjCmd_Jump
    dw ObjScript_02_4110_Mode00_BootAndTitle_State00 + $130
    db $0a, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $770
    db $28, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $730
    dw ObjCmd_Jump
    dw ObjScript_02_4110_Mode00_BootAndTitle_State00 + $140
    db $0a, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $738
    db $0a, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $770
    db $1e, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $738
    dw ObjCmd_Jump
    dw ObjScript_02_4110_Mode00_BootAndTitle_State00 + $14C
    db $14, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $740
    db $0a, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $770
    db $14, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $740
    dw ObjCmd_Jump
    dw ObjScript_02_4110_Mode00_BootAndTitle_State00 + $15C
    db $1e, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $748
    db $0a, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $770
    db $0a, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $748
    dw ObjCmd_Jump
    dw ObjScript_02_4110_Mode00_BootAndTitle_State00 + $16C
    db $10, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $750
    dw ObjCmd_Jump
    dw ObjScript_02_4110_Mode00_BootAndTitle_State00 + $17C
    db $02, $80, $34, $50, $80, $80, $38, $50, $1e, $1f, $94, $42, $01, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $75C
    db $01, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $770
    db $02, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $75C
    db $02, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $770
    db $04, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $75C
    db $04, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $770
    db $06, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $75C
    db $06, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $770
    db $06, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $75C
    db $06, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $770
    db $09, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $75C
    db $09, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $770
    db $80, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $75C
    dw ObjCmd_Jump
    dw ObjScript_02_4110_Mode00_BootAndTitle_State00 + $190
    db $08, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $7A8
    dw ObjCmd_Jump
    dw ObjScript_02_4110_Mode00_BootAndTitle_State00 + $1C8
    db $08, $80, $70, $50, $28, $80, $58, $50, $08, $80, $70, $50, $08, $80, $88, $50
    db $1e, $1f, $e0, $42



; ================================================================================================================
; ObjScript_02_42F4_Mode01_MainMenu_State02
; -- cross-references, generated from the code --
; Data: 28 bytes
; Shown on: mode $01 state $00, mode $01 state $01
; Listed in: ObjScript_02_5C2A_MainMenu_ObjTick
; ================================================================================================================
; C: read in the runs by Object_RunAll, ObjCmd_Jump; first read on the screen Mode01_MainMenu_State02
; (trace/read_screens_kitty*.npz); kind OAM from the evidence of tools/kitty_layout_kinds.py
ObjScript_02_42F4_Mode01_MainMenu_State02::
    db $ff, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $7F8
    dw ObjCmd_Jump
    dw ObjScript_02_42F4_Mode01_MainMenu_State02
    db $08, $80, $c0, $50, $28, $80, $a0, $50, $08, $80, $c0, $50, $08, $80, $d8, $50
    db $1e, $1f, $fc, $42



; ================================================================================================================
; ObjScript_02_4310_Mode01_MainMenu_State05
; -- cross-references, generated from the code --
; Data: 36 bytes
; Shown on: mode $01 state $00, mode $01 state $01, mode $01 state $03, mode $01 state $04
; Listed in: ObjScript_02_4DF2_Mode01_MainMenu_State00, ObjScript_02_5C2A_MainMenu_ObjTick
; ================================================================================================================
; C: read in the runs by Object_RunAll, ObjCmd_Jump; first read on the screen Mode01_MainMenu_State05
; (trace/read_screens_kitty*.npz); kind OAM from the evidence of tools/kitty_layout_kinds.py
ObjScript_02_4310_Mode01_MainMenu_State05::
    db $ff, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $840
    dw ObjCmd_Jump
    dw ObjScript_02_4310_Mode01_MainMenu_State05
    db $18, $80, $f0, $50, $18, $80, $08, $51, $18, $80, $20, $51, $1e, $1f, $18, $43
    db $17, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $858
    db $17, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $86C
    dw ObjCmd_Jump
    dw ObjScript_02_4310_Mode01_MainMenu_State05 + $18


; ================================================================================================================
; Leftover_02_4334
; -- cross-references, generated from the code --
; Data: 36 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: 36 bytes (02:4334-4357) that no run reads or executes and that no code names
Leftover_02_4334::
    db $05, $80, $60, $51, $04, $80, $70, $51, $03, $80, $80, $51, $01, $80, $90, $51
    db $03, $80, $a0, $51, $04, $80, $b0, $51, $1e, $1f, $34, $43, $10, $80, $c0, $51
    db $1e, $1f, $50, $43


; ================================================================================================================
; ObjScript_02_4358_Mode02_TakePhotos_State01
; -- cross-references, generated from the code --
; Data: 64 bytes
; Shown on: mode $02 state $04, mode $02 state $09
; Listed in: ObjScript_02_5EFE_Mode02_TakePhotos_State01, ObjScript_02_5F6B_Mode02_TakePhotos_State01
; ================================================================================================================
; C: read in the runs by Object_RunAll, ObjCmd_Jump; first read on the screen Mode02_TakePhotos_State01
; (trace/read_screens_kitty*.npz); kind OAM from the evidence of tools/kitty_layout_kinds.py
ObjScript_02_4358_Mode02_TakePhotos_State01::
    db $04, $80
    dw OamList_03_51C0_Mode02_TakePhotos_State01 + $10
    db $04, $80
    dw OamList_03_51C0_Mode02_TakePhotos_State01 + $1C
    dw ObjCmd_Jump
    dw ObjScript_02_4358_Mode02_TakePhotos_State01
    db $04, $80
    dw OamList_03_51C0_Mode02_TakePhotos_State01 + $28
    db $04, $80
    dw OamList_03_51C0_Mode02_TakePhotos_State01 + $38
    dw ObjCmd_Jump
    dw ObjScript_02_4358_Mode02_TakePhotos_State01 + $C
    db $04, $80
    dw Leftover_03_5208
    db $04, $80
    dw Leftover_03_5208 + $24
    dw ObjCmd_Jump
    dw ObjScript_02_4358_Mode02_TakePhotos_State01 + $18
    db $70, $80
    dw OamList_03_5250_Mode02_TakePhotos_State01
    db $06, $80
    dw OamList_03_5250_Mode02_TakePhotos_State01 + $18
    db $03, $80
    dw OamList_03_5250_Mode02_TakePhotos_State01 + $30
    db $20, $80
    dw OamList_03_5250_Mode02_TakePhotos_State01 + $48
    db $06, $80
    dw OamList_03_5250_Mode02_TakePhotos_State01 + $30
    db $06, $80
    dw OamList_03_5250_Mode02_TakePhotos_State01 + $18
    dw ObjCmd_Jump
    dw ObjScript_02_4358_Mode02_TakePhotos_State01 + $24


; ================================================================================================================
; ObjScript_02_4398_Mode02_TakePhotos_State01
; -- cross-references, generated from the code --
; Data: 44 bytes
; Shown on: mode $02 state $09
; Listed in: ObjScript_02_5EFE_Mode02_TakePhotos_State01, ObjScript_02_5F2E_Mode02_TakePhotos_State01
; ================================================================================================================
; C: read in the runs by Object_RunAll; first read on the screen Mode02_TakePhotos_State01
; (trace/read_screens_kitty*.npz); kind OAM from the evidence of tools/kitty_layout_kinds.py
ObjScript_02_4398_Mode02_TakePhotos_State01::
    db $12, $80
    dw OamList_03_5250_Mode02_TakePhotos_State01
    db $0b, $80
    dw OamList_03_5250_Mode02_TakePhotos_State01 + $60
    db $0e, $80
    dw OamList_03_5250_Mode02_TakePhotos_State01 + $78
    dw ObjCmd_Jump
    dw ObjScript_02_4398_Mode02_TakePhotos_State01
    db $b0, $80
    dw OamList_03_52E0_Mode02_TakePhotos_State01
    db $08, $80
    dw OamList_03_52E0_Mode02_TakePhotos_State01 + $20
    db $05, $80
    dw OamList_03_52E0_Mode02_TakePhotos_State01
    db $09, $80
    dw OamList_03_52E0_Mode02_TakePhotos_State01 + $10
    dw ObjCmd_Jump
    dw ObjScript_02_4398_Mode02_TakePhotos_State01 + $10
    db $10, $80, $00, $53, $1e, $1f, $bc, $43


; ================================================================================================================
; ObjScript_02_43C4_Mode04_PlayMenu_State01
; -- cross-references, generated from the code --
; Data: 508 bytes
; Shown on: mode $00 state $07, mode $02 state $00, mode $02 state $03, mode $02 state $0D, mode $03 state $00,
;     mode $03 state $01 (+ 24 more)
; Listed in: ObjScript_02_4C4F_Mode02_TakePhotos_State06, ObjScript_02_4F15_Mode03_ViewAlbum_State02,
;     ObjScript_02_598B_Mode0E_KittGamesHost_State08, ObjScript_02_5AFF_PlayMenu_ObjFollowItem,
;     ObjScript_02_60DA_Mode02_TakePhotos_State01, ObjScript_02_616A_Album_Arrow614A,
;     ObjScript_02_61A2_Album_Arrow617C, ObjScript_02_6CDB_Mode05_StampWindow_State06
; ================================================================================================================
; C: read in the runs by Object_RunAll, ObjCmd_Jump; first read on the screen Mode04_PlayMenu_State01
; (trace/read_screens_kitty*.npz); kind OAM from the evidence of tools/kitty_layout_kinds.py
ObjScript_02_43C4_Mode04_PlayMenu_State01::
    db $05, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01
    db $05, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $4
    db $04, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $8
    dw ObjCmd_Jump
    dw ObjScript_02_43C4_Mode04_PlayMenu_State01
    db $05, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $C
    db $05, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $10
    db $04, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $14
    dw ObjCmd_Jump
    dw ObjScript_02_43C4_Mode04_PlayMenu_State01 + $10
    db $05, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $18
    db $05, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $1C
    db $04, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $20
    dw ObjCmd_Jump
    dw ObjScript_02_43C4_Mode04_PlayMenu_State01 + $20
    db $05, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $24
    db $05, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $28
    db $04, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $2C
    dw ObjCmd_Jump
    dw ObjScript_02_43C4_Mode04_PlayMenu_State01 + $30
    db $05, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $30
    db $05, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $34
    db $04, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $38
    dw ObjCmd_Jump
    dw ObjScript_02_43C4_Mode04_PlayMenu_State01 + $40
    db $05, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $3C
    db $05, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $40
    db $04, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $44
    dw ObjCmd_Jump
    dw ObjScript_02_43C4_Mode04_PlayMenu_State01 + $50
    db $05, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $48
    db $05, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $4C
    db $04, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $50
    dw ObjCmd_Jump
    dw ObjScript_02_43C4_Mode04_PlayMenu_State01 + $60
    db $05, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $54
    db $05, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $58
    db $04, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $5C
    dw ObjCmd_Jump
    dw ObjScript_02_43C4_Mode04_PlayMenu_State01 + $70
    db $08, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $60
    db $0a, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $90
    db $07, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $60
    db $06, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $A8
    dw ObjCmd_Jump
    dw ObjScript_02_43C4_Mode04_PlayMenu_State01 + $80
    db $10, $80, $b8, $53, $0d, $80, $d0, $53, $1e, $1f, $58, $44, $06, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $C0
    db $06, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $F0
    db $06, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $120
    db $06, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $150
    db $06, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $180
    db $06, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $1B0
    db $06, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $1E0
    db $06, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $210
    dw ObjCmd_Jump
    dw ObjScript_02_43C4_Mode04_PlayMenu_State01 + $A0
    db $06, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $248
    db $06, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $280
    db $06, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $2B8
    db $06, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $2F0
    db $06, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $328
    db $06, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $360
    db $06, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $398
    db $06, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $3D0
    dw ObjCmd_Jump
    dw ObjScript_02_43C4_Mode04_PlayMenu_State01 + $C4
    db $06, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $408
    db $06, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $428
    db $06, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $448
    db $06, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $468
    db $06, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $488
    db $06, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $4A8
    db $06, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $4D0
    db $06, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $4F8
    dw ObjCmd_Jump
    dw ObjScript_02_43C4_Mode04_PlayMenu_State01 + $E8
    db $06, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $520
    db $06, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $558
    db $06, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $590
    db $06, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $5C8
    db $06, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $600
    db $06, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $638
    db $06, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $670
    db $06, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $6A8
    dw ObjCmd_Jump
    dw ObjScript_02_43C4_Mode04_PlayMenu_State01 + $10C
    db $07, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $6E0
    db $09, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $6F8
    db $08, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $710
    dw ObjCmd_Jump
    dw ObjScript_02_43C4_Mode04_PlayMenu_State01 + $130
    db $07, $80, $80, $5a, $05, $80, $90, $5a, $0a, $80, $a0, $5a, $06, $80, $90, $5a
    db $1e, $1f, $04, $45, $07, $80, $b0, $5a, $05, $80, $c0, $5a, $0a, $80, $d0, $5a
    db $06, $80, $c0, $5a, $1e, $1f, $18, $45, $07, $80, $e0, $5a, $05, $80, $f0, $5a
    db $0a, $80, $00, $5b, $06, $80, $f0, $5a, $1e, $1f, $2c, $45, $07, $80, $10, $5b
    db $05, $80, $20, $5b, $0a, $80, $30, $5b, $06, $80, $20, $5b, $1e, $1f, $40, $45
    db $07, $80, $40, $5b, $05, $80, $50, $5b, $0a, $80, $60, $5b, $06, $80, $50, $5b
    db $1e, $1f, $54, $45, $10, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $818
    dw ObjCmd_Jump
    dw ObjScript_02_43C4_Mode04_PlayMenu_State01 + $1A4
    db $10, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $890
    dw ObjCmd_Jump
    dw ObjScript_02_43C4_Mode04_PlayMenu_State01 + $1AC
    db $80, $80, $f0, $5b, $06, $80, $10, $5c, $05, $80, $34, $5c, $30, $80, $58, $5c
    db $07, $80, $7c, $5c, $07, $80, $58, $5c, $07, $80, $7c, $5c, $50, $80, $58, $5c
    db $1e, $1f, $78, $45, $80, $80, $9c, $5c, $06, $80, $bc, $5c, $05, $80, $dc, $5c
    db $30, $80, $fc, $5c, $07, $80, $1c, $5d, $07, $80, $fc, $5c, $07, $80, $1c, $5d
    db $50, $80, $fc, $5c, $1e, $1f, $9c, $45



; ================================================================================================================
; ObjScript_02_45C0_Mode06_Printing_State0D
; -- cross-references, generated from the code --
; Data: 52 bytes
; Shown on: mode $06 state $0C
; Listed in: ObjScript_02_6E79_Mode06_Printing_State0D
; ================================================================================================================
; C: read in the runs by Object_RunAll, ObjCmd_Jump; first read on the screen Mode06_Printing_State0D
; (trace/read_screens_kitty*.npz); kind OAM from the evidence of tools/kitty_layout_kinds.py
ObjScript_02_45C0_Mode06_Printing_State0D::
    db $0f, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F
    db $0e, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $34
    dw ObjCmd_Jump
    dw ObjScript_02_45C0_Mode06_Printing_State0D
    db $50, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F
    db $07, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $68
    db $07, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F
    db $07, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $68
    dw ObjCmd_Jump
    dw ObjScript_02_45C0_Mode06_Printing_State0D + $C
    db $08, $80, $34, $5e, $08, $80, $70, $5e, $08, $80, $cc, $5e, $08, $80, $d8, $5d
    db $1e, $1f, $e0, $45



; ================================================================================================================
; ObjScript_02_45F4_Mode06_Printing_State1F
; -- cross-references, generated from the code --
; Data: 52 bytes
; Shown on: mode $06 state $1A, mode $06 state $23, mode $1B state $00
; Listed in: ObjScript_02_6F2E_Mode06_Printing_State1F, ObjScript_02_6F60_Mode06_Printing_State1F,
;     ObjScript_02_7044_Mode06_Printing_State1F
; ================================================================================================================
; C: read in the runs by Object_RunAll, ObjCmd_Jump; first read on the screen Mode06_Printing_State1F
; (trace/read_screens_kitty*.npz); kind OAM from the evidence of tools/kitty_layout_kinds.py
ObjScript_02_45F4_Mode06_Printing_State1F::
    db $10, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $1D8
    db $10, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $23C
    dw ObjCmd_Jump
    dw ObjScript_02_45F4_Mode06_Printing_State1F
    db $10, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $23C
    dw ObjCmd_Jump
    dw ObjScript_02_45F4_Mode06_Printing_State1F + $C
    db $10, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $298
    db $10, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $2B8
    dw ObjCmd_Jump
    dw ObjScript_02_45F4_Mode06_Printing_State1F + $14
    db $0c, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $2D8
    db $0c, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $2E8
    db $0c, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $2F8
    db $0c, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $308
    dw ObjCmd_Jump
    dw ObjScript_02_45F4_Mode06_Printing_State1F + $20


; ================================================================================================================
; Leftover_02_4628
; -- cross-references, generated from the code --
; Data: 44 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: 44 bytes (02:4628-4653) that no run reads or executes and that no code names
Leftover_02_4628::
    db $06, $80, $54, $60, $06, $80, $58, $60, $05, $80, $54, $60, $05, $80, $58, $60
    db $04, $80, $54, $60, $04, $80, $58, $60, $03, $80, $5c, $60, $03, $80, $6c, $60
    db $03, $80, $7c, $60, $03, $80, $8c, $60, $1e, $1f, $28, $46


; ================================================================================================================
; ObjScript_02_4654_Mode07_Exchange_State02
; -- cross-references, generated from the code --
; Data: 212 bytes
; Shown on: mode $06 state $23, mode $07 state $00, mode $1B state $00
; Listed in: ObjScript_02_70A8_Mode06_Printing_State24, ObjScript_02_7190_Mode06_Printing_State24,
;     ObjScript_02_734F_Mode06_Printing_State2A, ObjScript_02_7C2A_Mode07_Exchange_State02,
;     ObjScript_02_7C3F_Mode07_Exchange_State02, ObjScript_02_7C68_Mode07_Exchange_State02
; ================================================================================================================
; C: read in the runs by Object_RunAll, ObjCmd_Jump; first read on the screen Mode07_Exchange_State02
; (trace/read_screens_kitty*.npz); kind OAM from the evidence of tools/kitty_layout_kinds.py
ObjScript_02_4654_Mode07_Exchange_State02::
    db $10, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $360
    dw ObjCmd_Jump
    dw ObjScript_02_4654_Mode07_Exchange_State02
    db $10, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $370
    dw ObjCmd_Jump
    dw ObjScript_02_4654_Mode07_Exchange_State02 + $8
    db $0c, $80, $bc, $60, $0c, $80, $c0, $60, $1e, $1f, $64, $46, $01, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $388
    db $01, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $38C
    dw ObjCmd_Jump
    dw ObjScript_02_4654_Mode07_Exchange_State02 + $1C
    db $01, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $390
    db $01, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $394
    dw ObjCmd_Jump
    dw ObjScript_02_4654_Mode07_Exchange_State02 + $28
    db $01, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $398
    db $01, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $39C
    dw ObjCmd_Jump
    dw ObjScript_02_4654_Mode07_Exchange_State02 + $34
    db $01, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $3A0
    db $01, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $3A4
    dw ObjCmd_Jump
    dw ObjScript_02_4654_Mode07_Exchange_State02 + $40
    db $10, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $3A8
    dw ObjCmd_Jump
    dw ObjScript_02_4654_Mode07_Exchange_State02 + $4C
    db $10, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $3B8
    db $10, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $420
    dw ObjCmd_Jump
    dw ObjScript_02_4654_Mode07_Exchange_State02 + $54
    db $10, $80
    dw OamList_03_63FC_Mode06_Printing_State2A + $60
    dw ObjCmd_Jump
    dw ObjScript_02_4654_Mode07_Exchange_State02 + $60
    db $10, $80
    dw OamList_03_63FC_Mode06_Printing_State2A + $78
    dw ObjCmd_Jump
    dw ObjScript_02_4654_Mode07_Exchange_State02 + $68
    db $10, $80
    dw OamList_03_63FC_Mode06_Printing_State2A + $90
    dw ObjCmd_Jump
    dw ObjScript_02_4654_Mode07_Exchange_State02 + $70
    db $10, $80
    dw OamList_03_63FC_Mode06_Printing_State2A + $A0
    dw ObjCmd_Jump
    dw ObjScript_02_4654_Mode07_Exchange_State02 + $78
    db $10, $80
    dw OamList_03_63FC_Mode06_Printing_State2A + $B8
    dw ObjCmd_Jump
    dw ObjScript_02_4654_Mode07_Exchange_State02 + $80
    db $10, $80
    dw OamList_03_63FC_Mode06_Printing_State2A + $D0
    dw ObjCmd_Jump
    dw ObjScript_02_4654_Mode07_Exchange_State02 + $88
    db $07, $80
    dw OamList_03_63FC_Mode06_Printing_State2A + $E0
    db $09, $80
    dw OamList_03_63FC_Mode06_Printing_State2A + $E8
    db $0d, $80
    dw OamList_03_63FC_Mode06_Printing_State2A + $F0
    db $10, $80
    dw OamList_03_63FC_Mode06_Printing_State2A + $F8
    db $26, $80
    dw OamList_03_63FC_Mode06_Printing_State2A + $100
    db $10, $80
    dw OamList_03_63FC_Mode06_Printing_State2A + $F8
    db $0d, $80
    dw OamList_03_63FC_Mode06_Printing_State2A + $F0
    db $09, $80
    dw OamList_03_63FC_Mode06_Printing_State2A + $E8
    db $07, $80
    dw OamList_03_63FC_Mode06_Printing_State2A + $E0
    db $09, $80
    dw OamList_03_63FC_Mode06_Printing_State2A + $108
    db $0d, $80
    dw OamList_03_63FC_Mode06_Printing_State2A + $110
    db $10, $80
    dw OamList_03_63FC_Mode06_Printing_State2A + $118
    db $26, $80
    dw OamList_03_63FC_Mode06_Printing_State2A + $120
    db $10, $80
    dw OamList_03_63FC_Mode06_Printing_State2A + $118
    db $0d, $80
    dw OamList_03_63FC_Mode06_Printing_State2A + $110
    db $09, $80
    dw OamList_03_63FC_Mode06_Printing_State2A + $108
    dw ObjCmd_Jump
    dw ObjScript_02_4654_Mode07_Exchange_State02 + $90


; ================================================================================================================
; Leftover_02_4728
; -- cross-references, generated from the code --
; Data: 104 bytes
; Shown on: mode $0B state $00, mode $0B state $01, mode $0B state $0F
; Listed in: ObjScript_02_79CD_Mode0B_NameCardEdit_State10
; ================================================================================================================
; I: leftover: 104 bytes (02:4728-478F) that no run reads or executes and that no code names
Leftover_02_4728::
    db $05, $80, $6c, $65, $07, $80, $b4, $65, $11, $80, $fc, $65, $07, $80, $b4, $65
    db $05, $80, $6c, $65, $1e, $1f, $28, $47, $05, $80, $40, $66, $07, $80, $88, $66
    db $11, $80, $d0, $66, $07, $80, $88, $66, $05, $80, $40, $66, $1e, $1f, $40, $47
    db $10, $80, $24, $65, $1e, $1f, $58, $47, $10, $80, $14, $67, $1e, $1f, $60, $47
    db $10, $80, $5c, $67, $1e, $1f, $68, $47, $10, $80, $a4, $67, $10, $80, $24, $65
    db $1e, $1f, $70, $47, $10, $80, $ec, $67, $1e, $1f, $7c, $47, $0c, $80, $5c, $68
    db $80, $80, $cc, $68, $1e, $1f, $84, $47


; ================================================================================================================
; ObjScript_02_4790_Mode08_ExchangePhotoTrain_State05
; -- cross-references, generated from the code --
; Data: 40 bytes
; Listed in: ObjScript_02_7DF0_Mode08_ExchangePhotoTrain_State05
; ================================================================================================================
; C: read in the runs by Object_RunAll, ObjCmd_Jump; first read on the screen Mode08_ExchangePhotoTrain_State05
; (trace/read_screens_kitty*.npz)
ObjScript_02_4790_Mode08_ExchangePhotoTrain_State05::
    db $05, $80
    dw OamList_03_67EC_Mode08_ExchangePhotoTrain_State05 + $180
    db $0a, $80
    dw OamList_03_67EC_Mode08_ExchangePhotoTrain_State05 + $1E0
    db $05, $80
    dw OamList_03_67EC_Mode08_ExchangePhotoTrain_State05 + $180
    db $0a, $80
    dw OamList_03_67EC_Mode08_ExchangePhotoTrain_State05 + $240
    dw ObjCmd_Jump
    dw ObjScript_02_4790_Mode08_ExchangePhotoTrain_State05
    db $05, $80
    dw OamList_03_67EC_Mode08_ExchangePhotoTrain_State05 + $2A8
    db $0a, $80
    dw OamList_03_67EC_Mode08_ExchangePhotoTrain_State05 + $308
    db $05, $80
    dw OamList_03_67EC_Mode08_ExchangePhotoTrain_State05 + $2A8
    db $0a, $80
    dw OamList_03_67EC_Mode08_ExchangePhotoTrain_State05 + $368
    dw ObjCmd_Jump
    dw ObjScript_02_4790_Mode08_ExchangePhotoTrain_State05 + $14


; ================================================================================================================
; ObjScript_02_47B8_Mode08_ExchangePhotoTrain_State02
; -- cross-references, generated from the code --
; Data: 52 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: read in the runs by Object_RunAll, ObjCmd_Jump; first read on the screen Mode08_ExchangePhotoTrain_State02
; (trace/read_screens_kitty*.npz); read in BGB by a read watchpoint (trace/bgb_reads_kitty.csv: exchange)
ObjScript_02_47B8_Mode08_ExchangePhotoTrain_State02::
    db $07, $80, $dc, $6b, $05, $80, $cc, $6b, $0a, $80, $bc, $6b, $06, $80, $cc, $6b
    db $1e, $1f, $b8, $47, $10, $80, $ec, $6b, $1e, $1f, $cc, $47

    db $03, $80, $24, $6c, $05, $80, $ec, $6b, $03, $80, $24, $6c, $1e, $1f, $d4, $47
    db $03, $80, $24, $6c, $1e, $1f, $e4, $47


; ================================================================================================================
; ObjScript_02_47EC_Mode09_ExchangeCommunicating_State07
; -- cross-references, generated from the code --
; Data: 56 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: read in the runs by Object_RunAll, ObjCmd_Jump; first read on the screen Mode09_ExchangeCommunicating_State07
; (trace/read_screens_kitty*.npz); read in BGB by a read watchpoint (trace/bgb_reads_kitty.csv: exchange)
ObjScript_02_47EC_Mode09_ExchangeCommunicating_State07::
    db $0a, $80, $74, $6c, $0a, $80, $ac, $6c, $0a, $80, $74, $6c, $0a, $80, $ac, $6c
    db $0a, $80, $74, $6c, $0a, $80, $ac, $6c, $0a, $80, $74, $6c, $0a, $80, $ac, $6c
    db $1e, $1f, $ec, $47, $01, $80, $5c, $6c, $01, $80, $64, $6c, $01, $80, $6c, $6c
    db $01, $80, $70, $6c, $1e, $1f, $10, $48


; ================================================================================================================
; Leftover_02_4824
; -- cross-references, generated from the code --
; Data: 40 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: 40 bytes (02:4824-484B) that no run reads or executes and that no code names
Leftover_02_4824::
    db $03, $80, $84, $6d, $03, $80, $a4, $6d, $03, $80, $d4, $6d, $50, $80, $e4, $6c
    db $1e, $1f, $24, $48, $03, $80
    dw OamList_03_6C5C_Mode09_ExchangeCommunicating_State0A + $128
    db $03, $80
    dw OamList_03_6C5C_Mode09_ExchangeCommunicating_State0A + $148
    db $03, $80
    dw OamList_03_6C5C_Mode09_ExchangeCommunicating_State0A + $178
    db $50, $80
    dw OamList_03_6C5C_Mode09_ExchangeCommunicating_State0A + $D8
    dw ObjCmd_Jump
    dw Leftover_02_4824 + $14


; ================================================================================================================
; ObjScript_02_484C_AlbumText_ObjCursor
; -- cross-references, generated from the code --
; Data: 92 bytes
; Shown on: mode $03 state $0A, mode $06 state $23
; Address taken by: AlbumText_ObjCursor, AlbumText_ObjPosFromD990
; Listed in: ObjScript_02_77DE_Mode06_Printing_State2A
; ================================================================================================================
; C: named by the code of AlbumText_ObjCursor (02:7816); read in the runs by Object_RunAll, ObjCmd_Jump; first read on
; the screen Mode0B_NameCardEdit_State10 (trace/read_screens_kitty*.npz); kind OAM from the evidence of
; tools/kitty_layout_kinds.py
ObjScript_02_484C_AlbumText_ObjCursor::
    db $23, $80
    dw OamList_03_6C5C_Mode09_ExchangeCommunicating_State0A + $1B8
    db $20, $80
    dw OamList_03_6C5C_Mode09_ExchangeCommunicating_State0A + $1C8
    dw ObjCmd_Jump
    dw ObjScript_02_484C_AlbumText_ObjCursor
    db $07, $80, $28, $6e, $05, $80, $38, $6e, $0a, $80, $48, $6e, $06, $80, $38, $6e
    db $1e, $1f, $58, $48, $07, $80, $58, $6e, $05, $80, $68, $6e, $0a, $80, $78, $6e
    db $06, $80, $68, $6e, $1e, $1f, $6c, $48, $07, $80, $88, $6e, $05, $80, $98, $6e
    db $0a, $80, $a8, $6e, $06, $80, $98, $6e, $1e, $1f, $80, $48, $07, $80, $b8, $6e
    db $05, $80, $c8, $6e, $0a, $80, $d8, $6e, $06, $80, $c8, $6e, $1e, $1f, $94, $48



; ================================================================================================================
; ObjScript_02_48A8_Mode0B_NameCardEdit_State10
; -- cross-references, generated from the code --
; Data: 68 bytes
; Shown on: mode $0B state $03, mode $0B state $07, mode $0B state $09, mode $0B state $0B, mode $0B state $0D
; Listed in: ObjScript_02_7A35_NameCardEdit_ObjFieldTick
; ================================================================================================================
; C: read in the runs by Object_RunAll, ObjCmd_Jump; first read on the screen Mode0B_NameCardEdit_State10
; (trace/read_screens_kitty*.npz); kind OAM from the evidence of tools/kitty_layout_kinds.py
ObjScript_02_48A8_Mode0B_NameCardEdit_State10::
    db $07, $80, $e8, $6e, $05, $80, $f8, $6e, $0a, $80, $08, $6f, $06, $80, $f8, $6e
    db $1e, $1f, $a8, $48, $07, $80, $18, $6f, $05, $80, $28, $6f, $0a, $80, $38, $6f
    db $06, $80, $28, $6f, $1e, $1f, $bc, $48, $16, $80
    dw OamList_03_6EE8_Mode0B_NameCardEdit_State10 + $60
    db $09, $80
    dw OamList_03_6EE8_Mode0B_NameCardEdit_State10 + $68
    dw ObjCmd_Jump
    dw ObjScript_02_48A8_Mode0B_NameCardEdit_State10 + $28
    db $04, $80
    dw OamList_03_6EE8_Mode0B_NameCardEdit_State10 + $6C
    db $03, $80
    dw OamList_03_6EE8_Mode0B_NameCardEdit_State10 + $8C
    db $03, $80
    dw OamList_03_6EE8_Mode0B_NameCardEdit_State10 + $AC
    dw ObjCmd_Jump
    dw ObjScript_02_48A8_Mode0B_NameCardEdit_State10 + $34


; ================================================================================================================
; Leftover_02_48EC
; -- cross-references, generated from the code --
; Data: 96 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: 96 bytes (02:48EC-494B) that no run reads or executes and that no code names
Leftover_02_48EC::
    db $10, $80, $b4, $6f, $1e, $1f, $ec, $48, $10, $80, $c8, $6f, $1e, $1f, $f4, $48
    db $10, $80, $d0, $6f, $1e, $1f, $fc, $48, $10, $80, $e0, $6f, $1e, $1f, $04, $49
    db $10, $80, $f8, $6f, $1e, $1f, $0c, $49, $10, $80, $18, $70, $1e, $1f, $14, $49
    db $10, $80, $40, $70, $1e, $1f, $1c, $49, $10, $80, $70, $70, $1e, $1f, $24, $49
    db $10, $80, $a8, $70, $1e, $1f, $2c, $49, $10, $80, $e8, $70, $1e, $1f, $34, $49
    db $10, $80, $f8, $70, $1e, $1f, $3c, $49, $10, $80, $18, $71, $1e, $1f, $44, $49


; ================================================================================================================
; ObjScript_02_494C_Mode02_TakePhotos_State01
; -- cross-references, generated from the code --
; Data: 8 bytes
; Listed in: ObjScript_02_5E6B_Mode02_TakePhotos_State01
; ================================================================================================================
; C: read in the runs by Object_RunAll, ObjCmd_Jump; first read on the screen Mode02_TakePhotos_State01
; (trace/read_screens_kitty*.npz); kind OAM from the evidence of tools/kitty_layout_kinds.py
ObjScript_02_494C_Mode02_TakePhotos_State01::
    db $10, $80
    dw OamList_03_7148_Mode02_TakePhotos_State01
    dw ObjCmd_Jump
    dw ObjScript_02_494C_Mode02_TakePhotos_State01


; ================================================================================================================
; Leftover_02_4954
; -- cross-references, generated from the code --
; Data: 96 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: 96 bytes (02:4954-49B3) that no run reads or executes and that no code names
Leftover_02_4954::
    db $10, $80, $88, $71, $1e, $1f, $54, $49, $10, $80, $90, $71, $1e, $1f, $5c, $49
    db $10, $80, $a0, $71, $1e, $1f, $64, $49, $10, $80, $b8, $71, $1e, $1f, $6c, $49
    db $10, $80, $d8, $71, $1e, $1f, $74, $49, $10, $80, $00, $72, $1e, $1f, $7c, $49
    db $10, $80, $30, $72, $1e, $1f, $84, $49, $10, $80, $68, $72, $1e, $1f, $8c, $49
    db $10, $80, $a8, $72, $1e, $1f, $94, $49, $10, $80, $ac, $72, $1e, $1f, $9c, $49
    db $10, $80, $b4, $72, $1e, $1f, $a4, $49, $10, $80, $c0, $72, $1e, $1f, $ac, $49


; ================================================================================================================
; ObjScript_02_49B4_Mode02_TakePhotos_State06
; -- cross-references, generated from the code --
; Data: 8 bytes
; Shown on: mode $02 state $03, mode $02 state $0D, mode $03 state $07, mode $03 state $0C, mode $03 state $10,
;     mode $05 state $02 (+ 9 more)
; Listed in: ObjScript_02_4C4F_Mode02_TakePhotos_State06
; ================================================================================================================
; C: read in the runs by Object_RunAll, ObjCmd_Jump; first read on the screen Mode02_TakePhotos_State06
; (trace/read_screens_kitty*.npz); kind OAM from the evidence of tools/kitty_layout_kinds.py
ObjScript_02_49B4_Mode02_TakePhotos_State06::
    db $10, $80
    dw OamList_03_72D0_Mode02_TakePhotos_State06
    dw ObjCmd_Jump
    dw ObjScript_02_49B4_Mode02_TakePhotos_State06


; ================================================================================================================
; Leftover_02_49BC
; -- cross-references, generated from the code --
; Data: 88 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: 88 bytes (02:49BC-4A13) that no run reads or executes and that no code names
Leftover_02_49BC::
    db $10, $80, $e4, $72, $1e, $1f, $bc, $49, $10, $80, $fc, $72, $1e, $1f, $c4, $49
    db $10, $80, $18, $73, $1e, $1f, $cc, $49, $10, $80, $38, $73, $1e, $1f, $d4, $49
    db $10, $80, $40, $73, $1e, $1f, $dc, $49, $10, $80, $50, $73, $1e, $1f, $e4, $49
    db $10, $80, $68, $73, $1e, $1f, $ec, $49, $10, $80, $88, $73, $1e, $1f, $f4, $49
    db $10, $80, $8c, $73, $1e, $1f, $fc, $49, $10, $80, $94, $73, $1e, $1f, $04, $4a
    db $10, $80, $a0, $73, $1e, $1f, $0c, $4a


; ================================================================================================================
; ObjScript_02_4A14_Mode02_TakePhotos_State06
; -- cross-references, generated from the code --
; Data: 32 bytes
; Shown on: mode $02 state $03, mode $02 state $0D, mode $03 state $07, mode $03 state $0C, mode $03 state $10,
;     mode $05 state $02 (+ 9 more)
; Listed in: ObjScript_02_4C4F_Mode02_TakePhotos_State06
; ================================================================================================================
; C: read in the runs by Object_RunAll, ObjCmd_Jump; first read on the screen Mode02_TakePhotos_State06
; (trace/read_screens_kitty*.npz); kind OAM from the evidence of tools/kitty_layout_kinds.py
ObjScript_02_4A14_Mode02_TakePhotos_State06::
    db $10, $80
    dw OamList_03_73B0_Mode02_TakePhotos_State06
    dw ObjCmd_Jump
    dw ObjScript_02_4A14_Mode02_TakePhotos_State06
    db $10, $80, $c4, $73, $1e, $1f, $1c, $4a, $10, $80, $dc, $73, $1e, $1f, $24, $4a
    db $10, $80, $f8, $73, $1e, $1f, $2c, $4a



; ================================================================================================================
; ObjScript_02_4A34_Mode02_TakePhotos_State06
; -- cross-references, generated from the code --
; Data: 32 bytes
; Shown on: mode $02 state $03, mode $02 state $0D, mode $03 state $07, mode $03 state $0C, mode $03 state $10,
;     mode $05 state $02 (+ 9 more)
; Listed in: ObjScript_02_4C4F_Mode02_TakePhotos_State06
; ================================================================================================================
; C: read in the runs by Object_RunAll, ObjCmd_Jump; first read on the screen Mode02_TakePhotos_State06
; (trace/read_screens_kitty*.npz); kind OAM from the evidence of tools/kitty_layout_kinds.py
ObjScript_02_4A34_Mode02_TakePhotos_State06::
    db $10, $80
    dw OamList_03_7418_Mode06_Printing_State0A
    dw ObjCmd_Jump
    dw ObjScript_02_4A34_Mode02_TakePhotos_State06
    db $10, $80
    dw OamList_03_7418_Mode06_Printing_State0A + $20
    dw ObjCmd_Jump
    dw ObjScript_02_4A34_Mode02_TakePhotos_State06 + $8
    db $10, $80
    dw OamList_03_7418_Mode06_Printing_State0A + $40
    dw ObjCmd_Jump
    dw ObjScript_02_4A34_Mode02_TakePhotos_State06 + $10
    db $10, $80
    dw OamList_03_7418_Mode06_Printing_State0A + $64
    dw ObjCmd_Jump
    dw ObjScript_02_4A34_Mode02_TakePhotos_State06 + $18


; ================================================================================================================
; Obj_CopyD4ToD7
; HFFD7 = hFFD4 (script command).
; -- cross-references, generated from the code --
; Reads: hStamp_ObjSlideIn_FFD4
; Writes: hObjCmd_Loop_FFD7
; Listed in: ObjScript_02_4C4F_Mode02_TakePhotos_State06, ObjScript_02_7C2A_Mode07_Exchange_State02,
;     ObjScript_02_7C3F_Mode07_Exchange_State02, ObjScript_02_7C68_Mode07_Exchange_State02
; ================================================================================================================
; C: hFFD7 = hFFD4 (script command)
Obj_CopyD4ToD7::
    ldh a, [hStamp_ObjSlideIn_FFD4]               ; $4A54
    ldh [hObjCmd_Loop_FFD7], a                    ; $4A56
    scf                                           ; $4A58
    ret                                           ; $4A59



; ================================================================================================================
; Obj_AdvanceFrame30
; hFFCD-hFFCE + $30: the next animation frame of the object.
; -- cross-references, generated from the code --
; Called by: Exchange_ObjFollowD9FD, KeyPrompt_TickA, KeyPrompt_TickB, KeyPrompt_TickC, KeyPrompt_TickD,
;     KeyPrompt_TickE, KeyPrompt_TickF, KeyPrompt_TickG
; Calls: Rng_Next
; Reads: hCopyReqSrcDstCnt, hObjCmd_Loop_FFD7, hStamp_ObjSlideIn_FFD4
; Writes: hCopyReqSrcDstCnt
; ================================================================================================================
; C: hFFCD-hFFCE + $30: the next animation frame of the object
Obj_AdvanceFrame30::
    ; The vertical speed grows by $30.
    ldh a, [hCopyReqSrcDstCnt + $2]               ; $4A5A
    ld l, a                                       ; $4A5C
    ldh a, [hCopyReqSrcDstCnt + $3]               ; $4A5D
    ld h, a                                       ; $4A5F
    ld bc, $0030                                  ; $4A60
    add hl, bc                                    ; $4A63
    ld a, l                                       ; $4A64
    ldh [hCopyReqSrcDstCnt + $2], a               ; $4A65

    ; Has it reached its line?
    ld a, h                                       ; $4A67
    ldh [hCopyReqSrcDstCnt + $3], a               ; $4A68
    ldh a, [hStamp_ObjSlideIn_FFD4]               ; $4A6A
    ld b, a                                       ; $4A6C
    ldh a, [hObjCmd_Loop_FFD7]                    ; $4A6D
    cp b                                          ; $4A6F
    jr nc, jr_002_4a7e                            ; $4A70

    ; Yes: it stops, or goes up again by one pixel a frame, at random.
    xor a                                         ; $4A72
    ldh [hCopyReqSrcDstCnt + $2], a               ; $4A73
    call Rng_Next                                 ; $4A75
    and $01                                       ; $4A78
    cpl                                           ; $4A7A
    inc a                                         ; $4A7B
    ldh [hCopyReqSrcDstCnt + $3], a               ; $4A7C

jr_002_4a7e:
    ret                                           ; $4A7E



; ================================================================================================================
; KeyPrompt_Accept
; Stores the key, takes {sound id, channel} at HL ($D8E6 ...) and posts the sound on channel 0-3, then waits 15
; frames (02:4ABB).
; -- cross-references, generated from the code --
; Jumped to from: KeyPrompt_Keys4ADB, KeyPrompt_Keys4AF0, KeyPrompt_Keys4B06, KeyPrompt_Keys4B1C,
;     KeyPrompt_Keys4B3A
; Calls: JumpTable_Inline
; Writes: hScratch_CursorUpdate_FFD9, wKeysNew
; ================================================================================================================
; C: stores the key, takes {sound id, channel} at HL ($D8E6 ...) and posts the sound on channel 0-3, then waits 15
; frames (02:4ABB)
KeyPrompt_Accept::
    ldh [hScratch_CursorUpdate_FFD9], a           ; $4A7F
    ld [wKeysNew], a                              ; $4A81
    ld a, [hl+]                                   ; $4A84
    push af                                       ; $4A85
    ld a, [hl]                                    ; $4A86
    call JumpTable_Inline                         ; $4A87


; ================================================================================================================
; KeyPrompt_Accept_JumpTbl4A8A
; -- cross-references, generated from the code --
; Data: 8 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: read in the runs by JumpTable_Inline; first read on the screen Mode02_TakePhotos_State06
; (trace/read_screens_kitty*.npz)
KeyPrompt_Accept_JumpTbl4A8A::
    dw KeyPrompt_SoundCh0
    dw KeyPrompt_SoundCh1
    dw KeyPrompt_SoundCh2
    dw KeyPrompt_SoundCh3


; ================================================================================================================
; KeyPrompt_SoundCh0
; Channel 0 of KeyPrompt_Accept: sound into $D060.
; -- cross-references, generated from the code --
; Writes: wSndSfx1
; Listed in: KeyPrompt_Accept_JumpTbl4A8A
; ================================================================================================================
; C: channel 0 of KeyPrompt_Accept: sound into $D060
KeyPrompt_SoundCh0::
    pop af                                        ; $4A92
    ld [wSndSfx1], a                              ; $4A93
    jr jr_002_4aa8                                ; $4A96


; ================================================================================================================
; KeyPrompt_SoundCh1
; Channel 1 of KeyPrompt_Accept: sound into $D068.
; -- cross-references, generated from the code --
; Writes: wSndMusicReq
; Listed in: KeyPrompt_Accept_JumpTbl4A8A
; ================================================================================================================
; C: channel 1 of KeyPrompt_Accept: sound into $D068
KeyPrompt_SoundCh1::
    pop af                                        ; $4A98
    ld [wSndMusicReq], a                          ; $4A99
    jr jr_002_4aa8                                ; $4A9C


; ================================================================================================================
; KeyPrompt_SoundCh2
; Channel 2 of KeyPrompt_Accept: sound into $D070.
; -- cross-references, generated from the code --
; Writes: wSndSfx3
; Listed in: KeyPrompt_Accept_JumpTbl4A8A
; ================================================================================================================
; C: channel 2 of KeyPrompt_Accept: sound into $D070
KeyPrompt_SoundCh2::
    pop af                                        ; $4A9E
    ld [wSndSfx3], a                              ; $4A9F
    jr jr_002_4aa8                                ; $4AA2


; ================================================================================================================
; KeyPrompt_SoundCh3
; Channel 3 of KeyPrompt_Accept: sound into $D078.
; -- cross-references, generated from the code --
; Writes: hCopyReqSrcDstCnt, hExchange_ObjFollowD9FD_FFD8, wSndSfx4
; Listed in: KeyPrompt_Accept_JumpTbl4A8A
; ================================================================================================================
; C: channel 3 of KeyPrompt_Accept: sound into $D078
KeyPrompt_SoundCh3::
    pop af                                        ; $4AA4
    ld [wSndSfx4], a                              ; $4AA5

jr_002_4aa8:
    xor a                                         ; $4AA8
    ldh [hCopyReqSrcDstCnt], a                    ; $4AA9
    ldh [hCopyReqSrcDstCnt + $1], a               ; $4AAB
    ldh [hCopyReqSrcDstCnt + $2], a               ; $4AAD
    ldh [hCopyReqSrcDstCnt + $3], a               ; $4AAF
    ld a, $0f                                     ; $4AB1
    ldh [hExchange_ObjFollowD9FD_FFD8], a         ; $4AB3
    ld de, KeyPrompt_Wait                         ; $4AB5
    jp Obj_SetCallback                            ; $4AB8



; ================================================================================================================
; KeyPrompt_Wait
; HFFD8 - 1; at 0 the key into $D8DF and the object ends (00:2212).
; -- cross-references, generated from the code --
; Calls: Obj_End
; Reads: hFrameCounter, hScratch_CursorUpdate_FFD9
; Writes: hObject_RunAll_FFC9, hObject_RunAll_FFCA, wMode06_State0A_D8DF
; Takes the address of: hExchange_ObjFollowD9FD_FFD8
; Address taken by: KeyPrompt_SoundCh3
; ================================================================================================================
; C: hFFD8 - 1; at 0 the key into $D8DF and the object ends (00:2212)
KeyPrompt_Wait::
    ; The time is over: the answer is given.
    ld hl, hExchange_ObjFollowD9FD_FFD8           ; $4ABB
    dec [hl]                                      ; $4ABE
    jr nz, jr_002_4aca                            ; $4ABF

    ldh a, [hScratch_CursorUpdate_FFD9]           ; $4AC1
    ld [wMode06_State0A_D8DF], a                  ; $4AC3
    call Obj_End                                  ; $4AC6
    ret                                           ; $4AC9


    ; Until then it blinks, 4 frames each way.
jr_002_4aca:
    ldh a, [hFrameCounter]                        ; $4ACA
    and $04                                       ; $4ACC
    jr nz, jr_002_4ad3                            ; $4ACE

    jp Obj_HideSprite                             ; $4AD0


jr_002_4ad3:
    ld a, $01                                     ; $4AD3
    ldh [hObject_RunAll_FFC9], a                  ; $4AD5
    xor a                                         ; $4AD7
    ldh [hObject_RunAll_FFCA], a                  ; $4AD8
    ret                                           ; $4ADA



; ================================================================================================================
; KeyPrompt_Keys4ADB
; Key check of a button prompt: A accepts with the sound of $D8E6, B ends.
; -- cross-references, generated from the code --
; Called by: KeyPrompt_TickA
; Reads: wKeysNew
; Takes the address of: wKeyPrompt_Keys4ADB_D8E6
; ================================================================================================================
; C: key check of a button prompt: A accepts with the sound of $D8E6, B ends
KeyPrompt_Keys4ADB::
    ld a, [wKeysNew]                              ; $4ADB
    bit PADB_A, a                                 ; $4ADE
    ld a, $01                                     ; $4AE0
    ld hl, wKeyPrompt_Keys4ADB_D8E6               ; $4AE2
    jr nz, KeyPrompt_Accept                       ; $4AE5

    ld a, [wKeysNew]                              ; $4AE7
    and PADF_B                                    ; $4AEA
    jp nz, Obj_End                                ; $4AEC

    ret                                           ; $4AEF



; ================================================================================================================
; KeyPrompt_Keys4AF0
; Key check of a button prompt: B accepts with the sound of $D8E8, A ends.
; -- cross-references, generated from the code --
; Called by: KeyPrompt_TickB
; Reads: wKeysNew
; Takes the address of: wKeyPrompt_Keys4AF0_D8E8
; ================================================================================================================
; C: key check of a button prompt: B accepts with the sound of $D8E8, A ends
KeyPrompt_Keys4AF0::
    ld a, [wKeysNew]                              ; $4AF0
    and PADF_A                                    ; $4AF3
    jp nz, Obj_End                                ; $4AF5

    ld a, [wKeysNew]                              ; $4AF8
    bit PADB_B, a                                 ; $4AFB
    ld a, $02                                     ; $4AFD
    ld hl, wKeyPrompt_Keys4AF0_D8E8               ; $4AFF
    jp nz, KeyPrompt_Accept                       ; $4B02

    ret                                           ; $4B05



; ================================================================================================================
; KeyPrompt_Keys4B06
; Key check of a button prompt: A accepts ($D8E6), B or Start end.
; -- cross-references, generated from the code --
; Called by: KeyPrompt_TickC
; Reads: wKeysNew
; Takes the address of: wKeyPrompt_Keys4ADB_D8E6
; ================================================================================================================
; C: key check of a button prompt: A accepts ($D8E6), B or Start end
KeyPrompt_Keys4B06::
    ld a, [wKeysNew]                              ; $4B06
    bit PADB_A, a                                 ; $4B09
    ld a, $01                                     ; $4B0B
    ld hl, wKeyPrompt_Keys4ADB_D8E6               ; $4B0D
    jp nz, KeyPrompt_Accept                       ; $4B10

    ld a, [wKeysNew]                              ; $4B13
    and PADF_B | PADF_START                       ; $4B16
    jp nz, Obj_End                                ; $4B18

    ret                                           ; $4B1B



; ================================================================================================================
; KeyPrompt_Keys4B1C
; Key check of a button prompt: B accepts ($D8E8), A or Start end.
; -- cross-references, generated from the code --
; Called by: KeyPrompt_TickD
; Reads: wKeysNew
; Takes the address of: wKeyPrompt_Keys4AF0_D8E8
; ================================================================================================================
; C: key check of a button prompt: B accepts ($D8E8), A or Start end
KeyPrompt_Keys4B1C::
    ld a, [wKeysNew]                              ; $4B1C
    and PADF_A                                    ; $4B1F
    jp nz, Obj_End                                ; $4B21

    ld a, [wKeysNew]                              ; $4B24
    bit PADB_B, a                                 ; $4B27
    ld a, $02                                     ; $4B29
    ld hl, wKeyPrompt_Keys4AF0_D8E8               ; $4B2B
    jp nz, KeyPrompt_Accept                       ; $4B2E

    ld a, [wKeysNew]                              ; $4B31
    and PADF_START                                ; $4B34
    jp nz, Obj_End                                ; $4B36

    ret                                           ; $4B39



; ================================================================================================================
; KeyPrompt_Keys4B3A
; Key check of a button prompt: Start accepts ($D8EA), A or B end.
; -- cross-references, generated from the code --
; Called by: KeyPrompt_TickE
; Reads: wKeysNew
; Takes the address of: wKeyPrompt_Keys4B3A_D8EA
; ================================================================================================================
; C: key check of a button prompt: Start accepts ($D8EA), A or B end
KeyPrompt_Keys4B3A::
    ld a, [wKeysNew]                              ; $4B3A
    and PADF_A | PADF_B                           ; $4B3D
    jp nz, Obj_End                                ; $4B3F

    ld a, [wKeysNew]                              ; $4B42
    bit PADB_START, a                             ; $4B45
    ld a, $08                                     ; $4B47
    ld hl, wKeyPrompt_Keys4B3A_D8EA               ; $4B49
    jp nz, KeyPrompt_Accept                       ; $4B4C

    ret                                           ; $4B4F



; ================================================================================================================
; KeyPrompt_Keys4B50
; Key check of a button prompt: A, B or Start end.
; -- cross-references, generated from the code --
; Called by: KeyPrompt_TickF
; Reads: wKeysNew
; ================================================================================================================
; C: key check of a button prompt: A, B or Start end
KeyPrompt_Keys4B50::
    ld a, [wKeysNew]                              ; $4B50
    and PADF_A | PADF_B | PADF_START              ; $4B53
    jp nz, Obj_End                                ; $4B55

    ret                                           ; $4B58



; ================================================================================================================
; KeyPrompt_Keys4B59
; Key check of a button prompt: A or B end.
; -- cross-references, generated from the code --
; Called by: KeyPrompt_TickG
; Reads: wKeysNew
; ================================================================================================================
; C: key check of a button prompt: A or B end
KeyPrompt_Keys4B59::
    ld a, [wKeysNew]                              ; $4B59
    and PADF_A | PADF_B                           ; $4B5C
    jp nz, Obj_End                                ; $4B5E

    ret                                           ; $4B61



; ================================================================================================================
; KeyPrompt_StartA
; Sets the object callback to 02:4B68 (00:2225).
; -- cross-references, generated from the code --
; Listed in: ObjScript_02_4C4F_Mode02_TakePhotos_State06
; ================================================================================================================
; C: sets the object callback to 02:4B68 (00:2225)
KeyPrompt_StartA::
    ld de, KeyPrompt_TickA                        ; $4B62
    jp Obj_SetCallback                            ; $4B65



; ================================================================================================================
; KeyPrompt_TickA
; Button prompt frame: ends when $D8E1 bit 0 is set, next animation frame, then its key check.
; -- cross-references, generated from the code --
; Calls: KeyPrompt_Keys4ADB, Obj_AdvanceFrame30
; Reads: wKeyPrompt_TickA_D8E1
; Address taken by: KeyPrompt_StartA
; ================================================================================================================
; C: button prompt frame: ends when $D8E1 bit 0 is set, next animation frame, then its key check
KeyPrompt_TickA::
    ld a, [wKeyPrompt_TickA_D8E1]                 ; $4B68
    bit 0, a                                      ; $4B6B
    jp nz, Obj_End                                ; $4B6D

    call Obj_AdvanceFrame30                       ; $4B70
    call KeyPrompt_Keys4ADB                       ; $4B73
    ret                                           ; $4B76



; ================================================================================================================
; KeyPrompt_StartB
; Sets the object callback to 02:4B7D (00:2225).
; -- cross-references, generated from the code --
; Listed in: ObjScript_02_4C4F_Mode02_TakePhotos_State06
; ================================================================================================================
; C: sets the object callback to 02:4B7D (00:2225)
KeyPrompt_StartB::
    ld de, KeyPrompt_TickB                        ; $4B77
    jp Obj_SetCallback                            ; $4B7A



; ================================================================================================================
; KeyPrompt_TickB
; Button prompt frame: ends when $D8E1 bit 0 is set, next animation frame, then its key check.
; -- cross-references, generated from the code --
; Calls: KeyPrompt_Keys4AF0, Obj_AdvanceFrame30
; Reads: wKeyPrompt_TickA_D8E1
; Address taken by: KeyPrompt_StartB
; ================================================================================================================
; C: button prompt frame: ends when $D8E1 bit 0 is set, next animation frame, then its key check
KeyPrompt_TickB::
    ld a, [wKeyPrompt_TickA_D8E1]                 ; $4B7D
    bit 0, a                                      ; $4B80
    jp nz, Obj_End                                ; $4B82

    call Obj_AdvanceFrame30                       ; $4B85
    call KeyPrompt_Keys4AF0                       ; $4B88
    ret                                           ; $4B8B



; ================================================================================================================
; KeyPrompt_StartC
; Sets the object callback to 02:4B92 (00:2225).
; -- cross-references, generated from the code --
; Listed in: ObjScript_02_4C4F_Mode02_TakePhotos_State06
; ================================================================================================================
; C: sets the object callback to 02:4B92 (00:2225)
KeyPrompt_StartC::
    ld de, KeyPrompt_TickC                        ; $4B8C
    jp Obj_SetCallback                            ; $4B8F



; ================================================================================================================
; KeyPrompt_TickC
; Button prompt frame: ends when $D8E1 bit 0 is set, next animation frame, then its key check.
; -- cross-references, generated from the code --
; Calls: KeyPrompt_Keys4B06, Obj_AdvanceFrame30
; Reads: wKeyPrompt_TickA_D8E1
; Address taken by: KeyPrompt_StartC
; ================================================================================================================
; C: button prompt frame: ends when $D8E1 bit 0 is set, next animation frame, then its key check
KeyPrompt_TickC::
    ld a, [wKeyPrompt_TickA_D8E1]                 ; $4B92
    bit 0, a                                      ; $4B95
    jp nz, Obj_End                                ; $4B97

    call Obj_AdvanceFrame30                       ; $4B9A
    call KeyPrompt_Keys4B06                       ; $4B9D
    ret                                           ; $4BA0



; ================================================================================================================
; KeyPrompt_StartD
; Sets the object callback to 02:4BA7 (00:2225).
; -- cross-references, generated from the code --
; Listed in: ObjScript_02_4C4F_Mode02_TakePhotos_State06
; ================================================================================================================
; C: sets the object callback to 02:4BA7 (00:2225)
KeyPrompt_StartD::
    ld de, KeyPrompt_TickD                        ; $4BA1
    jp Obj_SetCallback                            ; $4BA4



; ================================================================================================================
; KeyPrompt_TickD
; Button prompt frame: ends when $D8E1 bit 0 is set, next animation frame, then its key check.
; -- cross-references, generated from the code --
; Calls: KeyPrompt_Keys4B1C, Obj_AdvanceFrame30
; Reads: wKeyPrompt_TickA_D8E1
; Address taken by: KeyPrompt_StartD
; ================================================================================================================
; C: button prompt frame: ends when $D8E1 bit 0 is set, next animation frame, then its key check
KeyPrompt_TickD::
    ld a, [wKeyPrompt_TickA_D8E1]                 ; $4BA7
    bit 0, a                                      ; $4BAA
    jp nz, Obj_End                                ; $4BAC

    call Obj_AdvanceFrame30                       ; $4BAF
    call KeyPrompt_Keys4B1C                       ; $4BB2
    ret                                           ; $4BB5



; ================================================================================================================
; KeyPrompt_StartE
; Sets the object callback to 02:4BBC (00:2225).
; -- cross-references, generated from the code --
; Listed in: ObjScript_02_4C4F_Mode02_TakePhotos_State06
; ================================================================================================================
; C: sets the object callback to 02:4BBC (00:2225)
KeyPrompt_StartE::
    ld de, KeyPrompt_TickE                        ; $4BB6
    jp Obj_SetCallback                            ; $4BB9



; ================================================================================================================
; KeyPrompt_TickE
; Button prompt frame: ends when $D8E1 bit 0 is set, next animation frame, then its key check.
; -- cross-references, generated from the code --
; Calls: KeyPrompt_Keys4B3A, Obj_AdvanceFrame30
; Reads: wKeyPrompt_TickA_D8E1
; Address taken by: KeyPrompt_StartE
; ================================================================================================================
; C: button prompt frame: ends when $D8E1 bit 0 is set, next animation frame, then its key check
KeyPrompt_TickE::
    ld a, [wKeyPrompt_TickA_D8E1]                 ; $4BBC
    bit 0, a                                      ; $4BBF
    jp nz, Obj_End                                ; $4BC1

    call Obj_AdvanceFrame30                       ; $4BC4
    call KeyPrompt_Keys4B3A                       ; $4BC7
    ret                                           ; $4BCA



; ================================================================================================================
; KeyPrompt_StartF
; Sets the object callback to 02:4BD1 (00:2225).
; -- cross-references, generated from the code --
; Listed in: ObjScript_02_4C4F_Mode02_TakePhotos_State06
; ================================================================================================================
; C: sets the object callback to 02:4BD1 (00:2225)
KeyPrompt_StartF::
    ld de, KeyPrompt_TickF                        ; $4BCB
    jp Obj_SetCallback                            ; $4BCE



; ================================================================================================================
; KeyPrompt_TickF
; Button prompt frame: ends when $D8E1 bit 0 is set, next animation frame, then its key check.
; -- cross-references, generated from the code --
; Calls: KeyPrompt_Keys4B50, Obj_AdvanceFrame30
; Reads: wKeyPrompt_TickA_D8E1
; Address taken by: KeyPrompt_StartF
; ================================================================================================================
; C: button prompt frame: ends when $D8E1 bit 0 is set, next animation frame, then its key check
KeyPrompt_TickF::
    ld a, [wKeyPrompt_TickA_D8E1]                 ; $4BD1
    bit 0, a                                      ; $4BD4
    jp nz, Obj_End                                ; $4BD6

    call Obj_AdvanceFrame30                       ; $4BD9
    call KeyPrompt_Keys4B50                       ; $4BDC
    ret                                           ; $4BDF



; ================================================================================================================
; KeyPrompt_StartG
; Sets the object callback to 02:4BE6 (00:2225).
; -- cross-references, generated from the code --
; Listed in: ObjScript_02_4C4F_Mode02_TakePhotos_State06
; ================================================================================================================
; C: sets the object callback to 02:4BE6 (00:2225)
KeyPrompt_StartG::
    ld de, KeyPrompt_TickG                        ; $4BE0
    jp Obj_SetCallback                            ; $4BE3



; ================================================================================================================
; KeyPrompt_TickG
; Button prompt frame: ends when $D8E1 bit 0 is set, next animation frame, then its key check.
; -- cross-references, generated from the code --
; Calls: KeyPrompt_Keys4B59, Obj_AdvanceFrame30
; Reads: wKeyPrompt_TickA_D8E1
; Address taken by: KeyPrompt_StartG
; ================================================================================================================
; C: button prompt frame: ends when $D8E1 bit 0 is set, next animation frame, then its key check
KeyPrompt_TickG::
    ld a, [wKeyPrompt_TickA_D8E1]                 ; $4BE6
    bit 0, a                                      ; $4BE9
    jp nz, Obj_End                                ; $4BEB

    call Obj_AdvanceFrame30                       ; $4BEE
    call KeyPrompt_Keys4B59                       ; $4BF1
    ret                                           ; $4BF4



; ================================================================================================================
; Obj_DrawPhotoCountPlus1
; Photo_DrawNumber with [$D932] + 1 (script callback).
; -- cross-references, generated from the code --
; Calls: Far_CallKeepA
; Reads: wAlbum_SlotOp6D18_D932
; Listed in: ObjScript_02_4C4F_Mode02_TakePhotos_State06
; ================================================================================================================
; C: Photo_DrawNumber with [$D932] + 1 (script callback)
Obj_DrawPhotoCountPlus1::
    push hl                                       ; $4BF5
    ld a, [wAlbum_SlotOp6D18_D932]                ; $4BF6
    inc a                                         ; $4BF9
    ld b, BANK(Photo_DrawNumber)                  ; $4BFA
    ld hl, Photo_DrawNumber                       ; $4BFC
    call Far_CallKeepA                            ; $4BFF
    pop hl                                        ; $4C02
    scf                                           ; $4C03
    ret                                           ; $4C04



; ================================================================================================================
; Obj_DrawPhotoCount
; Photo_DrawNumber with [$D932] (script callback).
; -- cross-references, generated from the code --
; Calls: Far_CallKeepA
; Reads: wAlbum_SlotOp6D18_D932
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: Photo_DrawNumber with [$D932] (script callback)
Obj_DrawPhotoCount::
    push hl                                       ; $4C05
    ld a, [wAlbum_SlotOp6D18_D932]                ; $4C06
    ld b, BANK(Photo_DrawNumber)                  ; $4C09
    ld hl, Photo_DrawNumber                       ; $4C0B
    call Far_CallKeepA                            ; $4C0E
    pop hl                                        ; $4C11
    scf                                           ; $4C12
    ret                                           ; $4C13



; ================================================================================================================
; Obj_DrawPhotoIndex
; Photo_DrawNumber with [$D933] (script callback).
; -- cross-references, generated from the code --
; Calls: Far_CallKeepA
; Reads: wMode03_State02_D933
; Listed in: ObjScript_02_4C4F_Mode02_TakePhotos_State06
; ================================================================================================================
; C: Photo_DrawNumber with [$D933] (script callback)
Obj_DrawPhotoIndex::
    push hl                                       ; $4C14
    ld a, [wMode03_State02_D933]                  ; $4C15
    ld b, BANK(Photo_DrawNumber)                  ; $4C18
    ld hl, Photo_DrawNumber                       ; $4C1A
    call Far_CallKeepA                            ; $4C1D
    pop hl                                        ; $4C20
    scf                                           ; $4C21
    ret                                           ; $4C22



; ================================================================================================================
; Obj_DrawPhotoIndex_4C23
; -- cross-references, generated from the code --
; Calls: Far_CallKeepA
; Reads: wPhotoTrainItem
; Listed in: ObjScript_02_4C4F_Mode02_TakePhotos_State06
; ================================================================================================================
Obj_DrawPhotoIndex_4C23:
    push hl                                       ; $4C23
    ld a, [wPhotoTrainItem]                       ; $4C24
    ld b, BANK(Photo_DrawNumber)                  ; $4C27
    ld hl, Photo_DrawNumber                       ; $4C29
    call Far_CallKeepA                            ; $4C2C
    pop hl                                        ; $4C2F
    scf                                           ; $4C30
    ret                                           ; $4C31



; ================================================================================================================
; Obj_DrawPhotoIndex_4C32
; -- cross-references, generated from the code --
; Calls: Far_CallKeepA
; Reads: wPhotoTrainItem
; Listed in: ObjScript_02_4C4F_Mode02_TakePhotos_State06
; ================================================================================================================
Obj_DrawPhotoIndex_4C32:
    push hl                                       ; $4C32
    ld a, [wPhotoTrainItem]                       ; $4C33
    ld b, BANK(Photo_DrawNumber)                  ; $4C36
    ld hl, Photo_DrawNumber + $44                 ; $4C38
    call Far_CallKeepA                            ; $4C3B
    pop hl                                        ; $4C3E
    scf                                           ; $4C3F
    ret                                           ; $4C40



; ================================================================================================================
; Obj_DrawPhotoIndex_4C41
; -- cross-references, generated from the code --
; Calls: Far_CallKeepA
; Listed in: ObjScript_02_4C4F_Mode02_TakePhotos_State06
; ================================================================================================================
Obj_DrawPhotoIndex_4C41:
    push hl                                       ; $4C41
    ld a, $01                                     ; $4C42
    ld b, BANK(Photo_DrawNumber)                  ; $4C44
    ld hl, Photo_DrawNumber                       ; $4C46
    call Far_CallKeepA                            ; $4C49
    pop hl                                        ; $4C4C
    scf                                           ; $4C4D
    ret                                           ; $4C4E



; ================================================================================================================
; ObjScript_02_4C4F_Mode02_TakePhotos_State06
; -- cross-references, generated from the code --
; Data: 174 bytes
; Shown on: mode $02 state $03, mode $02 state $0D, mode $03 state $07, mode $03 state $0C, mode $03 state $10,
;     mode $05 state $02 (+ 9 more)
; Listed in: KeyPrompt_LoadSounds_Tbl5DFA, Mode0C_StateTable
; ================================================================================================================
; C: read in the runs by Object_CreateWithParam, Object_RunAll, ObjCmd_Jump; first read on the screen
; Mode02_TakePhotos_State06 (trace/read_screens_kitty*.npz); kind OAM from the evidence of tools/kitty_layout_kinds.py
ObjScript_02_4C4F_Mode02_TakePhotos_State06::
    dw Obj_CopyD4ToD7
    dw ObjCmd_Jump
    dw ObjScript_02_43C4_Mode04_PlayMenu_State01 + $1AC
    dw ObjScript_02_4C4F_Mode02_TakePhotos_State06
    db $e0, $4b, $05, $4c
    dw ObjScript_02_4C4F_Mode02_TakePhotos_State06
    dw KeyPrompt_StartG
    dw Obj_DrawPhotoIndex
    dw ObjScript_02_4C4F_Mode02_TakePhotos_State06
    dw KeyPrompt_StartG
    dw Obj_DrawPhotoIndex
    dw ObjScript_02_4C4F_Mode02_TakePhotos_State06
    dw KeyPrompt_StartG
    dw Obj_DrawPhotoIndex_4C41
    db $4f, $4c, $cb, $4b, $05, $4c
    dw ObjScript_02_4C4F_Mode02_TakePhotos_State06
    dw KeyPrompt_StartF
    dw Obj_DrawPhotoCountPlus1
    dw ObjScript_02_4C4F_Mode02_TakePhotos_State06
    dw KeyPrompt_StartG
    dw Obj_DrawPhotoIndex_4C23
    dw ObjScript_02_4C4F_Mode02_TakePhotos_State06
    dw KeyPrompt_StartG
    dw Obj_DrawPhotoIndex_4C32
    dw Obj_CopyD4ToD7
    dw ObjCmd_Jump
    dw ObjScript_02_49B4_Mode02_TakePhotos_State06
    dw Obj_CopyD4ToD7
    dw ObjCmd_Jump
    dw ObjScript_02_4A14_Mode02_TakePhotos_State06
    dw Obj_CopyD4ToD7
    dw ObjCmd_Jump
    dw ObjScript_02_4A34_Mode02_TakePhotos_State06
    dw Obj_CopyD4ToD7
    dw ObjCmd_Jump
    dw ObjScript_02_4A34_Mode02_TakePhotos_State06 + $8
    dw Obj_CopyD4ToD7
    dw ObjCmd_Jump
    dw ObjScript_02_4A34_Mode02_TakePhotos_State06 + $10
    dw Obj_CopyD4ToD7
    dw ObjCmd_Jump
    dw ObjScript_02_4A34_Mode02_TakePhotos_State06 + $18
    dw ObjScript_02_4C4F_Mode02_TakePhotos_State06 + $36
    dw KeyPrompt_StartA
    dw Obj_NullCallback
    dw ObjScript_02_4C4F_Mode02_TakePhotos_State06 + $3C
    dw KeyPrompt_StartB
    dw Obj_NullCallback
    dw ObjScript_02_4C4F_Mode02_TakePhotos_State06 + $36
    dw KeyPrompt_StartC
    dw Obj_NullCallback
    dw ObjScript_02_4C4F_Mode02_TakePhotos_State06 + $3C
    dw KeyPrompt_StartD
    dw Obj_NullCallback
    dw ObjScript_02_4C4F_Mode02_TakePhotos_State06 + $42
    dw KeyPrompt_StartE
    dw Obj_NullCallback
    dw ObjScript_02_4C4F_Mode02_TakePhotos_State06 + $54
    dw KeyPrompt_StartE
    dw Obj_NullCallback
    dw ObjScript_02_4C4F_Mode02_TakePhotos_State06 + $36
    dw KeyPrompt_StartC
    dw Obj_NullCallback
    dw ObjScript_02_4C4F_Mode02_TakePhotos_State06 + $3C
    dw KeyPrompt_StartD
    dw Obj_NullCallback
    dw ObjScript_02_4C4F_Mode02_TakePhotos_State06 + $4E
    dw KeyPrompt_StartG
    dw Obj_NullCallback
    dw ObjScript_02_4C4F_Mode02_TakePhotos_State06 + $48
    dw KeyPrompt_StartG
    dw Obj_NullCallback
    dw ObjScript_02_4C4F_Mode02_TakePhotos_State06 + $36
    dw KeyPrompt_StartA
    dw Obj_NullCallback
    dw ObjScript_02_4C4F_Mode02_TakePhotos_State06 + $3C
    dw KeyPrompt_StartB
    dw Obj_NullCallback
    dw ObjScript_02_4C4F_Mode02_TakePhotos_State06 + $36
    dw KeyPrompt_StartA
    dw Obj_NullCallback
    dw ObjScript_02_4C4F_Mode02_TakePhotos_State06 + $3C
    dw KeyPrompt_StartB
    dw Obj_NullCallback


; ================================================================================================================
; PlayMenu_CursorUpdate
; Menu cursor object of the Play menu: D-pad through the 8-byte item records (table 02:5AB7), A copies the target
; mode and state into hFF95-hFF96 and sets $D8E0 = 1.
; -- cross-references, generated from the code --
; Called by: MainMenu_CursorTick, MainMenu_CursorTickB
; Calls: Obj_ClearCallback, Obj_Sound
; Reads: hPlayMenu_CursorUpdate_FFD1, hPlayMenu_CursorUpdate_FFD3, wFadeRunning, wKeysNew, wKeysNewRepeat,
;     wMenu07_CursorUpdate_D8F4
; Writes: hKittHost_YesNoCursor_FFD2, hMenuMode, hMenuState, hStamp_ObjSlideIn_FFD4, wMenu07_CursorUpdate_D8F4,
;     wObjResult
; Takes the address of: wObjCmd_SetDC61, wObjCmd_SetDC63
; Listed in: ObjScript_02_598B_Mode0E_KittGamesHost_State08
; ================================================================================================================
; C: menu cursor object of the Play menu: D-pad through the 8-byte item records (table 02:5AB7), A copies the target
; mode and state into hFF95-hFF96 and sets $D8E0 = 1
PlayMenu_CursorUpdate::
    ld a, [wFadeRunning]                          ; $4CFD
    and a                                         ; $4D00
    jr nz, jr_002_4d24                            ; $4D01

    ; The menu's 8-byte item records: position (2 bytes), the item reached by Left, Right, Up and Down (bytes 2-5, $FF
    ; none), the target mode and state (bytes 6-7).
    ld a, [wKeysNewRepeat]                        ; $4D03
    ld de, $0002                                  ; $4D06
    bit 5, a                                      ; $4D09
    jr nz, jr_002_4d44                            ; $4D0B

    inc e                                         ; $4D0D
    bit 4, a                                      ; $4D0E
    jr nz, jr_002_4d44                            ; $4D10

    inc e                                         ; $4D12
    bit 6, a                                      ; $4D13
    jr nz, jr_002_4d44                            ; $4D15

    inc e                                         ; $4D17
    bit 7, a                                      ; $4D18
    jr nz, jr_002_4d44                            ; $4D1A

    inc e                                         ; $4D1C
    ld a, [wKeysNew]                              ; $4D1D
    bit PADB_A, a                                 ; $4D20
    jr nz, jr_002_4d83                            ; $4D22

    ; No key: the cursor kept at its item's position.
jr_002_4d24:
    ldh a, [hPlayMenu_CursorUpdate_FFD1]          ; $4D24
    ld c, a                                       ; $4D26
    ldh a, [hPlayMenu_CursorUpdate_FFD3]          ; $4D27
    ld b, a                                       ; $4D29
    ld a, [wMenu07_CursorUpdate_D8F4]             ; $4D2A
    ld l, a                                       ; $4D2D
    ld h, $00                                     ; $4D2E
    sla l                                         ; $4D30
    rl h                                          ; $4D32
    sla l                                         ; $4D34
    rl h                                          ; $4D36
    sla l                                         ; $4D38
    rl h                                          ; $4D3A
    add hl, bc                                    ; $4D3C
    ld a, [hl+]                                   ; $4D3D
    ldh [hKittHost_YesNoCursor_FFD2], a           ; $4D3E
    ld a, [hl+]                                   ; $4D40
    ldh [hStamp_ObjSlideIn_FFD4], a               ; $4D41
    ret                                           ; $4D43


jr_002_4d44:
    ldh a, [hPlayMenu_CursorUpdate_FFD1]          ; $4D44
    ld c, a                                       ; $4D46
    ldh a, [hPlayMenu_CursorUpdate_FFD3]          ; $4D47
    ld b, a                                       ; $4D49
    ld a, [wMenu07_CursorUpdate_D8F4]             ; $4D4A
    ld l, a                                       ; $4D4D
    ld h, $00                                     ; $4D4E
    sla l                                         ; $4D50
    rl h                                          ; $4D52
    sla l                                         ; $4D54
    rl h                                          ; $4D56
    sla l                                         ; $4D58
    rl h                                          ; $4D5A
    add hl, bc                                    ; $4D5C
    add hl, de                                    ; $4D5D
    ld a, [hl]                                    ; $4D5E

    ; A direction: the item it leads to, the cursor moved there with a sound.
    cp $ff                                        ; $4D5F
    jr z, jr_002_4d82                             ; $4D61

    ld [wMenu07_CursorUpdate_D8F4], a             ; $4D63
    ld l, a                                       ; $4D66
    ld h, $00                                     ; $4D67
    sla l                                         ; $4D69
    rl h                                          ; $4D6B
    sla l                                         ; $4D6D
    rl h                                          ; $4D6F
    sla l                                         ; $4D71
    rl h                                          ; $4D73
    add hl, bc                                    ; $4D75
    ld a, [hl+]                                   ; $4D76
    ldh [hKittHost_YesNoCursor_FFD2], a           ; $4D77
    ld a, [hl+]                                   ; $4D79
    ldh [hStamp_ObjSlideIn_FFD4], a               ; $4D7A
    ld hl, wObjCmd_SetDC61                        ; $4D7C
    call Obj_Sound                                ; $4D7F

jr_002_4d82:
    ret                                           ; $4D82


jr_002_4d83:
    ldh a, [hPlayMenu_CursorUpdate_FFD1]          ; $4D83
    ld c, a                                       ; $4D85
    ldh a, [hPlayMenu_CursorUpdate_FFD3]          ; $4D86
    ld b, a                                       ; $4D88
    ld a, [wMenu07_CursorUpdate_D8F4]             ; $4D89
    ld l, a                                       ; $4D8C
    ld h, $00                                     ; $4D8D
    sla l                                         ; $4D8F
    rl h                                          ; $4D91
    sla l                                         ; $4D93
    rl h                                          ; $4D95
    sla l                                         ; $4D97
    rl h                                          ; $4D99
    add hl, bc                                    ; $4D9B
    add hl, de                                    ; $4D9C
    ld a, [hl+]                                   ; $4D9D

    ; A: the item's mode and state, the choice flag set, a sound.
    ldh [hMenuMode], a                            ; $4D9E
    ld a, [hl+]                                   ; $4DA0
    ldh [hMenuState], a                           ; $4DA1
    ld a, $01                                     ; $4DA3
    ld [wObjResult], a                            ; $4DA5
    call Obj_ClearCallback                        ; $4DA8
    ld hl, wObjCmd_SetDC63                        ; $4DAB
    call Obj_Sound                                ; $4DAE
    ret                                           ; $4DB1



; ================================================================================================================
; Obj_ClearD8E0
; Object helper: clears $D8E0.
; -- cross-references, generated from the code --
; Writes: wObjResult
; Listed in: ObjScript_02_4DF2_Mode01_MainMenu_State00, ObjScript_02_4E39_Mode01_MainMenu_State03,
;     ObjScript_02_4F99_Album_CursorUpdate, ObjScript_02_539F_Mode0F_FifteenPuzzle_State07,
;     ObjScript_02_54E3_Scratch_CursorUpdate, ObjScript_02_5691_Mode10_ScratchCard_State03,
;     ObjScript_02_56A9_Mode10_ScratchCard_State02, ObjScript_02_584A_KittHost_YesNoCursor (+ 3 more)
; ================================================================================================================
; C: $D8E0 = 0
Obj_ClearD8E0::
    xor a                                         ; $4DB2
    ld [wObjResult], a                            ; $4DB3
    ret                                           ; $4DB6



; ================================================================================================================
; ObjScript_02_4DB7_Mode01_MainMenu_State02
; -- cross-references, generated from the code --
; Data: 52 bytes
; Shown on: mode $01 state $00, mode $01 state $01, mode $01 state $03, mode $01 state $04
; Listed in: ObjScript_02_4DF2_Mode01_MainMenu_State00
; ================================================================================================================
; C: read in the runs by PlayMenu_CursorUpdate, Object_RunAll, ObjCmd_Wait; first read on the screen
; Mode01_MainMenu_State02 (trace/read_screens_kitty*.npz); kind OAM from the evidence of tools/kitty_layout_kinds.py
ObjScript_02_4DB7_Mode01_MainMenu_State02::
    db $28, $1b, $ff, $ff, $02, $01, $02, $00, $28, $43, $ff, $ff, $00, $02, $03, $00
    db $28, $6b, $ff, $ff, $01, $00, $04, $00
    dw ObjCmd_Wait
    db $10, $00
    dw ObjCmd_SetCallback
    dw MainMenu_CursorTick
    dw ObjCmd_SetDC61
    db $16, $00
    dw ObjCmd_SetDC63
    db $05, $00
    dw ObjCmd_SetPos
    db $16, $2b
    dw ObjCmd_SetFrac
    dw ObjScript_02_4DB7_Mode01_MainMenu_State02
    dw ObjCmd_Jump
    dw ObjScript_02_7FBA_Puzzle15_ObjWaitMove


; ================================================================================================================
; MainMenu_CursorTick
; 02:5BED then PlayMenu_CursorUpdate (a menu cursor that Start ends).
; -- cross-references, generated from the code --
; Calls: Menu_EndOnStart, PlayMenu_CursorUpdate
; Listed in: ObjScript_02_4DB7_Mode01_MainMenu_State02, ObjScript_02_4DF2_Mode01_MainMenu_State00
; ================================================================================================================
; C: 02:5BED then PlayMenu_CursorUpdate (a menu cursor that Start ends); runs on its screen (01:02) in the core
; replays (trace/entry_modes_kitty.csv); code read
MainMenu_CursorTick::
    call Menu_EndOnStart                          ; $4DEB
    call PlayMenu_CursorUpdate                    ; $4DEE
    ret                                           ; $4DF1



; ================================================================================================================
; ObjScript_02_4DF2_Mode01_MainMenu_State00
; -- cross-references, generated from the code --
; Data: 64 bytes
; Shown on: mode $01 state $00, mode $01 state $01, mode $01 state $03, mode $01 state $04
; Address taken by: Mode01_State00, Mode01_State01
; Listed in: ObjScript_02_4E39_Mode01_MainMenu_State03
; ================================================================================================================
; C: named by the code of Mode01_State00 (05:4591); read in the runs by PlayMenu_CursorUpdate, Object_RunAll,
; Object_CreateWithParam; first read on the screen Mode01_MainMenu_State05 (trace/read_screens_kitty*.npz); kind OAM
; from the evidence of tools/kitty_layout_kinds.py
ObjScript_02_4DF2_Mode01_MainMenu_State00::
    dw ObjScript_02_4DB7_Mode01_MainMenu_State02 + $20
    dw MainMenu_CursorTick
    dw Obj_ClearD8E0
    dw ObjScript_02_4DB7_Mode01_MainMenu_State02 + $18
    dw Obj_NullCallback
    dw Obj_ClearD8E0
    db $30, $2e, $ff, $ff, $02, $01, $0a, $00, $30, $46, $ff, $ff, $00, $02, $0c, $00
    db $30, $5e, $ff, $ff, $01, $00, $07, $00
    dw ObjCmd_SetPos
    db $c0, $b0
    dw ObjCmd_Wait
    db $10, $00
    dw ObjCmd_SetCallback
    dw MainMenu_CursorTickB
    dw ObjCmd_SetDC61
    db $07, $00
    dw ObjCmd_SetDC63
    db $05, $00
    dw ObjCmd_SetFrac
    dw ObjScript_02_4DF2_Mode01_MainMenu_State00 + $C
    dw ObjCmd_Jump
    dw ObjScript_02_4310_Mode01_MainMenu_State05 + $18


; ================================================================================================================
; MainMenu_CursorTickB
; 02:5BFE then PlayMenu_CursorUpdate (a menu cursor that B ends).
; -- cross-references, generated from the code --
; Calls: Menu_EndOnB, PlayMenu_CursorUpdate
; Listed in: ObjScript_02_4DF2_Mode01_MainMenu_State00, ObjScript_02_4E39_Mode01_MainMenu_State03
; ================================================================================================================
; C: 02:5BFE then PlayMenu_CursorUpdate (a menu cursor that B ends); runs on its screen (01:05) in the core replays
; (trace/entry_modes_kitty.csv); code read
MainMenu_CursorTickB::
    call Menu_EndOnB                              ; $4E32
    call PlayMenu_CursorUpdate                    ; $4E35
    ret                                           ; $4E38



; ================================================================================================================
; ObjScript_02_4E39_Mode01_MainMenu_State03
; -- cross-references, generated from the code --
; Data: 12 bytes
; Shown on: mode $01 state $03, mode $01 state $04
; Address taken by: Mode01_State03, Mode01_State04
; ================================================================================================================
; C: named by the code of Mode01_State03 (05:4716); read in the runs by Object_CreateWithParam; first read on the
; screen Mode01_MainMenu_State05 (trace/read_screens_kitty*.npz)
ObjScript_02_4E39_Mode01_MainMenu_State03::
    dw ObjScript_02_4DF2_Mode01_MainMenu_State00 + $30
    dw MainMenu_CursorTickB
    dw Obj_ClearD8E0
    dw ObjScript_02_4DF2_Mode01_MainMenu_State00 + $24
    dw Obj_NullCallback
    dw Obj_ClearD8E0


; ================================================================================================================
; Album_CursorUpdate
; Menu cursor like PlayMenu_CursorUpdate, ignored while Start is held; runs in the album (mode $03 state $02).
; -- cross-references, generated from the code --
; Calls: Call_000_2205, Obj_ClearCallback, Obj_Sound
; Reads: hPlayMenu_CursorUpdate_FFD1, hPlayMenu_CursorUpdate_FFD3, wFadeRunning, wKeysHeld, wKeysNew,
;     wKeysNewRepeat, wMenu07_CursorUpdate_D8F4, wMode03_State02_D933
; Writes: hKittHost_YesNoCursor_FFD2, hMenuMode, hMenuState, hStamp_ObjSlideIn_FFD4, wFadeRunning,
;     wMenu07_CursorUpdate_D8F4, wSndSfx1
; Takes the address of: wObjCmd_SetDC61, wObjCmd_SetDC63
; Listed in: ObjScript_02_4F99_Album_CursorUpdate
; ================================================================================================================
; C: menu cursor like PlayMenu_CursorUpdate, ignored while Start is held; runs in the album (mode $03 state $02)
Album_CursorUpdate::
    ld a, [wFadeRunning]                          ; $4E45
    and a                                         ; $4E48
    jr nz, jr_002_4e73                            ; $4E49

    ; Nothing while a fade runs or START is held (START + A is the album's shortcut).
    ld a, [wKeysHeld]                             ; $4E4B
    bit PADB_START, a                             ; $4E4E
    jr nz, jr_002_4e73                            ; $4E50

    ; The menu's 8-byte item records: position (2 bytes), the item reached by Left, Right, Up and Down (bytes 2-5, $FF
    ; none), the target mode and state (bytes 6-7).
    ld a, [wKeysNewRepeat]                        ; $4E52
    ld de, $0002                                  ; $4E55
    bit 5, a                                      ; $4E58
    jr nz, jr_002_4e93                            ; $4E5A

    inc e                                         ; $4E5C
    bit 4, a                                      ; $4E5D
    jr nz, jr_002_4e93                            ; $4E5F

    inc e                                         ; $4E61
    bit 6, a                                      ; $4E62
    jr nz, jr_002_4e93                            ; $4E64

    inc e                                         ; $4E66
    bit 7, a                                      ; $4E67
    jr nz, jr_002_4e93                            ; $4E69

    inc e                                         ; $4E6B
    ld a, [wKeysNew]                              ; $4E6C
    bit PADB_A, a                                 ; $4E6F
    jr nz, jr_002_4eda                            ; $4E71

    ; No key: the cursor kept at its item's position.
jr_002_4e73:
    ldh a, [hPlayMenu_CursorUpdate_FFD1]          ; $4E73
    ld c, a                                       ; $4E75
    ldh a, [hPlayMenu_CursorUpdate_FFD3]          ; $4E76
    ld b, a                                       ; $4E78
    ld a, [wMenu07_CursorUpdate_D8F4]             ; $4E79
    ld l, a                                       ; $4E7C
    ld h, $00                                     ; $4E7D
    sla l                                         ; $4E7F
    rl h                                          ; $4E81
    sla l                                         ; $4E83
    rl h                                          ; $4E85
    sla l                                         ; $4E87
    rl h                                          ; $4E89
    add hl, bc                                    ; $4E8B
    ld a, [hl+]                                   ; $4E8C
    ldh [hKittHost_YesNoCursor_FFD2], a           ; $4E8D
    ld a, [hl+]                                   ; $4E8F
    ldh [hStamp_ObjSlideIn_FFD4], a               ; $4E90
    ret                                           ; $4E92


jr_002_4e93:
    ldh a, [hPlayMenu_CursorUpdate_FFD1]          ; $4E93
    ld c, a                                       ; $4E95
    ldh a, [hPlayMenu_CursorUpdate_FFD3]          ; $4E96
    ld b, a                                       ; $4E98
    ld a, [wMenu07_CursorUpdate_D8F4]             ; $4E99
    ld l, a                                       ; $4E9C
    ld h, $00                                     ; $4E9D
    sla l                                         ; $4E9F
    rl h                                          ; $4EA1
    sla l                                         ; $4EA3
    rl h                                          ; $4EA5
    sla l                                         ; $4EA7
    rl h                                          ; $4EA9
    add hl, bc                                    ; $4EAB
    add hl, de                                    ; $4EAC
    ld a, [hl]                                    ; $4EAD

    ; A direction: the item it leads to, the cursor moved there with a sound.
    cp $ff                                        ; $4EAE
    jr z, jr_002_4ed1                             ; $4EB0

    ld [wMenu07_CursorUpdate_D8F4], a             ; $4EB2
    ld l, a                                       ; $4EB5
    ld h, $00                                     ; $4EB6
    sla l                                         ; $4EB8
    rl h                                          ; $4EBA
    sla l                                         ; $4EBC
    rl h                                          ; $4EBE
    sla l                                         ; $4EC0
    rl h                                          ; $4EC2
    add hl, bc                                    ; $4EC4
    ld a, [hl+]                                   ; $4EC5
    ldh [hKittHost_YesNoCursor_FFD2], a           ; $4EC6
    ld a, [hl+]                                   ; $4EC8
    ldh [hStamp_ObjSlideIn_FFD4], a               ; $4EC9
    ld hl, wObjCmd_SetDC61                        ; $4ECB
    call Obj_Sound                                ; $4ECE

jr_002_4ed1:
    ret                                           ; $4ED1


jr_002_4ed2:
    push af                                       ; $4ED2
    ld a, SFX1_3C                                 ; $4ED3
    ld [wSndSfx1], a                              ; $4ED5
    pop af                                        ; $4ED8
    ret                                           ; $4ED9


    ; A on the page (page 0): a refusal sound; otherwise the item's mode and state, a fade object and a sound.
jr_002_4eda:
    ld a, [wMode03_State02_D933]                  ; $4EDA
    and a                                         ; $4EDD
    jr z, jr_002_4ed2                             ; $4EDE

    ldh a, [hPlayMenu_CursorUpdate_FFD1]          ; $4EE0
    ld c, a                                       ; $4EE2
    ldh a, [hPlayMenu_CursorUpdate_FFD3]          ; $4EE3
    ld b, a                                       ; $4EE5
    ld a, [wMenu07_CursorUpdate_D8F4]             ; $4EE6
    ld l, a                                       ; $4EE9
    ld h, $00                                     ; $4EEA
    sla l                                         ; $4EEC
    rl h                                          ; $4EEE
    sla l                                         ; $4EF0
    rl h                                          ; $4EF2
    sla l                                         ; $4EF4
    rl h                                          ; $4EF6
    add hl, bc                                    ; $4EF8
    add hl, de                                    ; $4EF9
    ld a, [hl+]                                   ; $4EFA
    ldh [hMenuMode], a                            ; $4EFB
    ld a, [hl+]                                   ; $4EFD
    ldh [hMenuState], a                           ; $4EFE
    ld a, $01                                     ; $4F00
    ld [wFadeRunning], a                          ; $4F02
    call Obj_ClearCallback                        ; $4F05
    ld de, ObjScript_02_4F99_Album_CursorUpdate   ; $4F08
    call Call_000_2205                            ; $4F0B
    ld hl, wObjCmd_SetDC63                        ; $4F0E
    call Obj_Sound                                ; $4F11
    ret                                           ; $4F14



; ================================================================================================================
; ObjScript_02_4F15_Mode03_ViewAlbum_State02
; -- cross-references, generated from the code --
; Data: 68 bytes
; Shown on: mode $03 state $00, mode $03 state $01, mode $11 state $00, mode $11 state $0A
; Listed in: ObjScript_02_4F99_Album_CursorUpdate
; ================================================================================================================
; C: read in the runs by Album_CursorUpdate, Object_RunAll, ObjCmd_SetDC61; first read on the screen
; Mode03_ViewAlbum_State02 (trace/read_screens_kitty*.npz); kind OAM from the evidence of tools/kitty_layout_kinds.py
ObjScript_02_4F15_Mode03_ViewAlbum_State02::
    db $7a, $0b, $ff, $ff, $05, $01, $03, $04, $7a, $23, $ff, $ff, $00, $02, $05, $00
    db $7a, $3b, $ff, $ff, $01, $03, $06, $00, $7a, $53, $ff, $ff, $02, $04, $03, $06
    db $7a, $6b, $ff, $ff, $03, $05, $03, $0c, $7a, $83, $ff, $ff, $04, $00, $03, $10
    dw ObjCmd_SetDC61
    db $03, $00
    dw ObjCmd_SetDC63
    db $08, $00
    dw ObjCmd_SetPos
    db $70, $0b
    dw ObjCmd_SetFrac
    dw ObjScript_02_4F15_Mode03_ViewAlbum_State02
    dw ObjCmd_Jump
    dw ObjScript_02_43C4_Mode04_PlayMenu_State01 + $80


; ================================================================================================================
; Album_MenuItemGfx
; The 4-byte record [$D8F4] of 02:4F7A: $C0 bytes of tiles from bank $0D into VRAM (the graphic of the selected
; item; script callback); runs in the album (mode $03).
; -- cross-references, generated from the code --
; Calls: Vram_CopyHBlankFar
; Reads: wMenu07_CursorUpdate_D8F4
; Listed in: ObjScript_02_4F99_Album_CursorUpdate
; ================================================================================================================
; C: the 4-byte record [$D8F4] of 02:4F7A: $C0 bytes of tiles from bank $0D into VRAM (the graphic of the selected
; item; script callback); runs in the album (mode $03)
Album_MenuItemGfx::
    ; 4 bytes per item: source and target.
    push hl                                       ; $4F59
    ld a, [wMenu07_CursorUpdate_D8F4]             ; $4F5A
    sla a                                         ; $4F5D
    sla a                                         ; $4F5F
    ld c, a                                       ; $4F61
    ld b, $00                                     ; $4F62
    ld hl, Album_MenuItemGfx_Tbl4F7A              ; $4F64
    add hl, bc                                    ; $4F67
    ld a, [hl+]                                   ; $4F68
    ld e, a                                       ; $4F69
    ld a, [hl+]                                   ; $4F6A
    ld d, a                                       ; $4F6B
    ld a, [hl+]                                   ; $4F6C
    ld h, [hl]                                    ; $4F6D
    ld l, a                                       ; $4F6E
    ld a, $0d                                     ; $4F6F
    ld bc, $00c0                                  ; $4F71
    call Vram_CopyHBlankFar                       ; $4F74
    pop hl                                        ; $4F77
    scf                                           ; $4F78
    ret                                           ; $4F79



; ================================================================================================================
; Album_MenuItemGfx_Tbl4F7A
; -- cross-references, generated from the code --
; Data: 24 bytes
; Shown on: mode $03 state $00, mode $03 state $01, mode $11 state $00, mode $11 state $0A
; Address taken by: Album_MenuItemGfx
; ================================================================================================================
; C: named by the code of Album_MenuItemGfx (02:4F64); read in the runs by Album_MenuItemGfx; first read on the screen
; Mode03_ViewAlbum_State02 (trace/read_screens_kitty*.npz)
Album_MenuItemGfx_Tbl4F7A::
    dw Gfx_0D_4600_Mode03_ViewAlbum_State02
    db $80, $93
    dw Gfx_0D_4700_Album_LoadTilesBank0D
    db $40, $94
    dw Gfx_0D_4800_Album_LoadTilesBank0D
    db $00, $95
    dw Gfx_0D_4900_Album_LoadTilesBank0D
    db $c0, $84
    dw Gfx_0D_4A00_Album_LoadTilesBank0D
    db $80, $85
    dw Gfx_0D_4B00_Album_LoadTilesBank0D
    db $40, $86


; ================================================================================================================
; Obj_SetD8E0One
; $D8E0 = 1 (script callback).
; -- cross-references, generated from the code --
; Writes: wObjResult
; Listed in: ObjScript_02_4F99_Album_CursorUpdate
; ================================================================================================================
; C: $D8E0 = 1 (script callback)
Obj_SetD8E0One::
    ld a, $01                                     ; $4F92
    ld [wObjResult], a                            ; $4F94
    scf                                           ; $4F97
    ret                                           ; $4F98



; ================================================================================================================
; ObjScript_02_4F99_Album_CursorUpdate
; -- cross-references, generated from the code --
; Data: 63 bytes
; Shown on: mode $03 state $00, mode $03 state $01, mode $11 state $00, mode $11 state $0A
; Address taken by: Album_CursorUpdate, Mode03_State00, Mode03_State01, Mode11_State00, Mode11_State0A
; ================================================================================================================
; C: named by the code of Album_CursorUpdate (02:4F08); read in the runs by ObjCmd_CopyAtLine20, Object_RunAll,
; Object_CreateWithParam; first read on the screen Mode11_StrawberryChannel_State02 (trace/read_screens_kitty*.npz);
; kind OAM from the evidence of tools/kitty_layout_kinds.py
ObjScript_02_4F99_Album_CursorUpdate::
    dw Album_MenuItemGfx
    db $08, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $78
    db $10, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $60
    dw Obj_SetD8E0One
    dw ObjCmd_End
    dw ObjScript_02_4F15_Mode03_ViewAlbum_State02 + $30
    dw Album_CursorUpdate
    dw Obj_ClearD8E0
    dw ObjCmd_CopyAtLine20
    db $04, $00, $b0, $65, $a0, $8f, $10, $00, $25
    dw ObjCmd_CopyAtLine20
    db $04, $00, $c0, $65, $a0, $8f, $10, $00, $25
    dw ObjCmd_CopyAtLine20
    db $04, $00, $d0, $65, $a0, $8f, $10, $00, $25
    dw ObjCmd_Jump
    dw ObjScript_02_4F99_Album_CursorUpdate + $14
    dw ObjScript_02_4F99_Album_CursorUpdate + $14
    dw Obj_NullCallback
    dw Obj_NullCallback


; ================================================================================================================
; StrawberryCh_DotPosition
; HFFD2 = the x of channel [$D92A] (02:4FEB): the dot under the channel.
; -- cross-references, generated from the code --
; Called by: StrawberryCh_DotTick
; Reads: wStrawberryCh_LockedNoticeCallback_D92A
; Writes: hKittHost_YesNoCursor_FFD2, hStamp_ObjSlideIn_FFD4
; ================================================================================================================
; C: hFFD2 = the x of channel [$D92A] (02:4FEB): the dot under the channel; runs on its screen (11:02) in the core
; replays (trace/entry_modes_kitty.csv); code read
StrawberryCh_DotPosition::
    ld a, [wStrawberryCh_LockedNoticeCallback_D92A] ; $4FD8
    sla a                                         ; $4FDB
    ld c, a                                       ; $4FDD
    ld b, $00                                     ; $4FDE
    ld hl, StrawberryCh_DotPosition_Tbl4FEB       ; $4FE0
    add hl, bc                                    ; $4FE3
    ld a, [hl+]                                   ; $4FE4
    ldh [hKittHost_YesNoCursor_FFD2], a           ; $4FE5
    ld a, [hl+]                                   ; $4FE7
    ldh [hStamp_ObjSlideIn_FFD4], a               ; $4FE8
    ret                                           ; $4FEA



; ================================================================================================================
; StrawberryCh_DotPosition_Tbl4FEB
; -- cross-references, generated from the code --
; Data: 14 bytes
; Shown on: mode $11 state $00, mode $11 state $0A
; Address taken by: StrawberryCh_DotPosition
; ================================================================================================================
; C: named by the code of StrawberryCh_DotPosition (02:4FE0); read in the runs by StrawberryCh_DotPosition; first read
; on the screen Mode11_StrawberryChannel_State04 (trace/read_screens_kitty*.npz)
StrawberryCh_DotPosition_Tbl4FEB::
    db $2c, $88, $38, $88, $44, $88, $50, $88, $5c, $88, $68, $88, $74, $88


; ================================================================================================================
; StrawberryCh_DotTick
; StrawberryCh_DotPosition; hidden ($C0) while $D92C is set.
; -- cross-references, generated from the code --
; Calls: StrawberryCh_DotPosition
; Reads: wStrawberryCh_DotTick_D92C
; Writes: hKittHost_YesNoCursor_FFD2
; Address taken by: StrawberryCh_DotHidden
; Listed in: ObjScript_02_5016_Mode11_StrawberryChannel_State00
; ================================================================================================================
; C: StrawberryCh_DotPosition; hidden ($C0) while $D92C is set; runs on its screen (11:02) in the core replays
; (trace/entry_modes_kitty.csv); code read
StrawberryCh_DotTick::
    call StrawberryCh_DotPosition                 ; $4FF9
    ld a, [wStrawberryCh_DotTick_D92C]            ; $4FFC
    and a                                         ; $4FFF
    ret z                                         ; $5000

    ld a, $c0                                     ; $5001
    ldh [hKittHost_YesNoCursor_FFD2], a           ; $5003
    ld de, StrawberryCh_DotHidden                 ; $5005
    jp Obj_SetCallback                            ; $5008



; ================================================================================================================
; StrawberryCh_DotHidden
; Waits for $D92C = 0, then back to 02:4FF9.
; -- cross-references, generated from the code --
; Reads: wStrawberryCh_DotTick_D92C
; Address taken by: StrawberryCh_DotTick
; ================================================================================================================
; C: waits for $D92C = 0, then back to 02:4FF9; runs on its screen (11:09) in the core replays
; (trace/entry_modes_kitty.csv); code read
StrawberryCh_DotHidden::
    ld a, [wStrawberryCh_DotTick_D92C]            ; $500B
    and a                                         ; $500E
    ret nz                                        ; $500F

    ld de, StrawberryCh_DotTick                   ; $5010
    jp Obj_SetCallback                            ; $5013



; ================================================================================================================
; ObjScript_02_5016_Mode11_StrawberryChannel_State00
; -- cross-references, generated from the code --
; Data: 6 bytes
; Shown on: mode $11 state $00, mode $11 state $0A
; Address taken by: Mode11_State00, Mode11_State0A
; ================================================================================================================
; C: read in the runs by Object_CreateWithParam; first read on the screen Mode11_StrawberryChannel_State00
; (trace/read_screens_kitty*.npz)
ObjScript_02_5016_Mode11_StrawberryChannel_State00::
    dw ObjScript_02_4110_Mode00_BootAndTitle_State00 + $84
    dw StrawberryCh_DotTick
    dw Obj_NullCallback


; ================================================================================================================
; StrawberryCh_HintTick
; HFFD8 - 1 ends it; a key ($D8D9 & $33) ends it early.
; -- cross-references, generated from the code --
; Takes the address of: hExchange_ObjFollowD9FD_FFD8
; Listed in: ObjScript_02_5032_Mode11_StrawberryChannel_State04
; ================================================================================================================
; C: hFFD8 - 1 ends it; a key ($D8D9 & $33) ends it early; runs on its screen (11:04 11:07) in the core replays
; (trace/entry_modes_kitty.csv); code read
StrawberryCh_HintTick::
    ld hl, hExchange_ObjFollowD9FD_FFD8           ; $501C
    dec [hl]                                      ; $501F
    jp z, Obj_End                                 ; $5020


; ================================================================================================================
; StrawberryCh_HintTick_5023
; -- cross-references, generated from the code --
; Calls: Obj_End
; Reads: wKeysNew
; Listed in: ObjScript_02_5032_Mode11_StrawberryChannel_State04
; ================================================================================================================
StrawberryCh_HintTick_5023:
    ld a, [wKeysNew]                              ; $5023
    and PADF_A | PADF_B | PADF_RIGHT | PADF_LEFT  ; $5026
    ret z                                         ; $5028

    call Obj_End                                  ; $5029
    ld de, ObjScript_02_7FBA_Puzzle15_ObjWaitMove + $6 ; $502C
    jp Jump_000_2205                              ; $502F



; ================================================================================================================
; ObjScript_02_5032_Mode11_StrawberryChannel_State04
; -- cross-references, generated from the code --
; Data: 62 bytes
; Shown on: mode $0F state $08, mode $11 state $02, mode $11 state $03, mode $11 state $04
; Address taken by: Mode0F_State08, Mode11_State02, Mode11_State03, Mode11_State04
; ================================================================================================================
; C: read in the runs by Object_CreateWithParam, Object_RunAll, ObjCmd_JumpByByte; first read on the screen
; Mode11_StrawberryChannel_State04 (trace/read_screens_kitty*.npz); kind OAM from the evidence of
; tools/kitty_layout_kinds.py
ObjScript_02_5032_Mode11_StrawberryChannel_State04::
    dw ObjCmd_SetPos
    db $28, $31
    dw ObjCmd_SetCallback
    dw StrawberryCh_HintTick
    dw ObjCmd_SetD8
    db $78
    dw ObjCmd_JumpByByte
    db $2a, $d9
    dw ObjScript_02_4110_Mode00_BootAndTitle_State00 + $54
    dw ObjScript_02_4110_Mode00_BootAndTitle_State00 + $5C
    dw ObjScript_02_4110_Mode00_BootAndTitle_State00 + $64
    dw ObjScript_02_4110_Mode00_BootAndTitle_State00 + $6C
    dw ObjScript_02_4110_Mode00_BootAndTitle_State00 + $74
    dw ObjScript_02_4110_Mode00_BootAndTitle_State00 + $7C
    dw ObjScript_02_4110_Mode00_BootAndTitle_State00 + $9C
    dw ObjScript_02_5032_Mode11_StrawberryChannel_State04
    dw StrawberryCh_HintTick_5023
    dw Obj_NullCallback
    dw ObjCmd_SetPos
    db $28, $31
    dw ObjCmd_SetCallback
    dw StrawberryCh_HintTick
    dw ObjCmd_SetD8
    db $78
    dw ObjCmd_Jump
    dw ObjScript_02_4110_Mode00_BootAndTitle_State00 + $90
    dw ObjScript_02_5032_Mode11_StrawberryChannel_State04 + $23
    dw StrawberryCh_HintTick_5023
    dw Obj_NullCallback
    dw ObjScript_02_4008_Mode0F_FifteenPuzzle_State0A + $78
    dw Obj_NullCallback
    dw Obj_NullCallback


; ================================================================================================================
; Puzzle15_ObjFrameByD97C
; Object command of the puzzle's bar marker: its x (`hKittHost_YesNoCursor_FFD2`) from the 17-byte table after the
; routine, indexed by the units left in `wPuzzleTimeLeft` (0: $C0, off the screen; 1-16: $18 to $90 in steps of
; 8), so the marker follows the end of the bar.
; -- cross-references, generated from the code --
; Reads: wPuzzleTimeLeft
; Writes: hKittHost_YesNoCursor_FFD2
; Listed in: ObjScript_02_5087_Mode0F_FifteenPuzzle_State0A
; ================================================================================================================
; C: hFFD2 = byte [$D97C] of 02:507E
Puzzle15_ObjFrameByD97C::
    ld a, [wPuzzleTimeLeft]                       ; $5070
    ld c, a                                       ; $5073
    ld b, $00                                     ; $5074
    ld hl, Puzzle15_ObjFrameByD97C + $E           ; $5076
    add hl, bc                                    ; $5079
    ld a, [hl]                                    ; $507A
    ldh [hKittHost_YesNoCursor_FFD2], a           ; $507B
    ret                                           ; $507D


    db $c0, $18, $20, $28, $30, $38, $40, $48, $50


; ================================================================================================================
; ObjScript_02_5087_Mode0F_FifteenPuzzle_State0A
; -- cross-references, generated from the code --
; Data: 18 bytes
; Shown on: mode $0F state $08
; Address taken by: Mode0F_State08
; ================================================================================================================
; C: read in the runs by Puzzle15_ObjFrameByD97C, Object_CreateWithParam, Object_RunAll; first read on the screen
; Mode0F_FifteenPuzzle_State0A (trace/read_screens_kitty*.npz); kind OAM from the evidence of
; tools/kitty_layout_kinds.py
ObjScript_02_5087_Mode0F_FifteenPuzzle_State0A::
    db $58, $60, $68, $70, $78, $80, $88, $90
    dw ObjCmd_Jump
    dw ObjScript_02_4008_Mode0F_FifteenPuzzle_State0A + $8C
    dw ObjScript_02_5087_Mode0F_FifteenPuzzle_State0A + $8
    dw Puzzle15_ObjFrameByD97C
    dw Obj_NullCallback


; ================================================================================================================
; Puzzle15_ObjWaitMove
; Waits for $D975 bit 0, then 02:50AB.
; -- cross-references, generated from the code --
; Calls: Obj_SetCallback
; Reads: wPuzzle15_ObjWaitMove_D975
; Address taken by: Puzzle15_ObjMoving
; Listed in: ObjScript_02_50C8_Mode0F_FifteenPuzzle_State0A
; ================================================================================================================
; C: waits for $D975 bit 0, then 02:50AB; runs on its screen (0F:0A 0F:0B) in the core replays
; (trace/entry_modes_kitty.csv); code read
Puzzle15_ObjWaitMove::
    ld a, [wPuzzle15_ObjWaitMove_D975]            ; $5099
    bit 0, a                                      ; $509C
    ret z                                         ; $509E

    ld de, Puzzle15_ObjMoving                     ; $509F
    call Obj_SetCallback                          ; $50A2
    ld de, ObjScript_02_7FBA_Puzzle15_ObjWaitMove ; $50A5
    jp Jump_000_2205                              ; $50A8



; ================================================================================================================
; Puzzle15_ObjMoving
; While $D975 bit 0 is clear counts hFFD8 down, then back to 02:5099.
; -- cross-references, generated from the code --
; Calls: Obj_SetCallback
; Reads: wPuzzle15_ObjWaitMove_D975
; Writes: hExchange_ObjFollowD9FD_FFD8
; Takes the address of: hExchange_ObjFollowD9FD_FFD8
; Address taken by: Puzzle15_ObjWaitMove
; ================================================================================================================
; C: while $D975 bit 0 is clear counts hFFD8 down, then back to 02:5099; runs on its screen (0F:0A 0F:0B) in the core
; replays (trace/entry_modes_kitty.csv); code read
Puzzle15_ObjMoving::
    ; The puzzle is moving: 20 more frames.
    ld a, [wPuzzle15_ObjWaitMove_D975]            ; $50AB
    bit 0, a                                      ; $50AE
    jr nz, jr_002_50c3                            ; $50B0

    ; It rests: after them, the waiting pose.
    ld hl, hExchange_ObjFollowD9FD_FFD8           ; $50B2
    dec [hl]                                      ; $50B5
    ret nz                                        ; $50B6

    ld de, Puzzle15_ObjWaitMove                   ; $50B7
    call Obj_SetCallback                          ; $50BA
    ld de, ObjScript_02_4008_Mode0F_FifteenPuzzle_State0A + $A0 ; $50BD
    jp Jump_000_2205                              ; $50C0


jr_002_50c3:
    ld a, $14                                     ; $50C3
    ldh [hExchange_ObjFollowD9FD_FFD8], a         ; $50C5
    ret                                           ; $50C7



; ================================================================================================================
; ObjScript_02_50C8_Mode0F_FifteenPuzzle_State0A
; -- cross-references, generated from the code --
; Data: 6 bytes
; Shown on: mode $0F state $08
; Address taken by: Mode0F_State08
; ================================================================================================================
; C: read in the runs by Object_CreateWithParam; first read on the screen Mode0F_FifteenPuzzle_State0A
; (trace/read_screens_kitty*.npz)
ObjScript_02_50C8_Mode0F_FifteenPuzzle_State0A::
    dw ObjScript_02_4008_Mode0F_FifteenPuzzle_State0A + $A0
    dw Puzzle15_ObjWaitMove
    dw Obj_NullCallback


; ================================================================================================================
; Puzzle15_ObjTick
; Ends when $D8E0 bit 2 is set; animates on hFF9D bit 3.
; -- cross-references, generated from the code --
; Calls: Far_Call
; Reads: hFrameCounter, wFadeRunning, wKeysNew, wObjResult
; Writes: hCopyReqSrcDstCnt, hObject_RunAll_FFD0
; Listed in: ObjScript_02_51EC_Puzzle15_ObjArrived
; ================================================================================================================
; C: ends when $D8E0 bit 2 is set; animates on hFF9D bit 3; runs on its screen (0F:05) in the core replays
; (trace/entry_modes_kitty.csv); code read
Puzzle15_ObjTick::
    ; Ends when bit 2 of the choice flag is set; waits during a fade.
    ld a, [wObjResult]                            ; $50CE
    bit 2, a                                      ; $50D1
    jp nz, Obj_End                                ; $50D3

    ld a, [wFadeRunning]                          ; $50D6
    and a                                         ; $50D9
    ret nz                                        ; $50DA

    ; The cursor on the empty cell, blinking every 8 frames.
    ldh a, [hFrameCounter]                        ; $50DB
    and $08                                       ; $50DD
    jr nz, jr_002_50eb                            ; $50DF

    ld b, BANK(Puzzle15_PosRecord)                ; $50E1
    ld hl, Puzzle15_PosRecord                     ; $50E3
    call Far_Call                                 ; $50E6
    jr jr_002_50f0                                ; $50E9

jr_002_50eb:
    xor a                                         ; $50EB
    ldh [hCopyReqSrcDstCnt + $4], a               ; $50EC
    ldh [hObject_RunAll_FFD0], a                  ; $50EE

jr_002_50f0:
    ld a, [wKeysNew]                              ; $50F0
    bit PADB_LEFT, a                              ; $50F3
    jp nz, Jump_002_5115                          ; $50F5

    bit PADB_RIGHT, a                             ; $50F8
    jp nz, Jump_002_5138                          ; $50FA

    bit PADB_UP, a                                ; $50FD
    jp nz, Jump_002_515a                          ; $50FF

    bit PADB_DOWN, a                              ; $5102
    jp nz, Jump_002_517d                          ; $5104

    ; B: bit 1 of the choice flag (the stop question), the object ends.
    bit PADB_B, a                                 ; $5107
    jp nz, Jump_002_510d                          ; $5109

    ret                                           ; $510C



; ================================================================================================================
; Jump_002_510d
; -- cross-references, generated from the code --
; Jumped to from: Puzzle15_ObjTick
; Writes: wObjResult
; ================================================================================================================
Jump_002_510d:
    ld a, $02                                     ; $510D
    ld [wObjResult], a                            ; $510F
    jp Obj_End                                    ; $5112



; ================================================================================================================
; Jump_002_5115
; -- cross-references, generated from the code --
; Jumped to from: Puzzle15_ObjTick
; Calls: Call_000_2205, Far_Call
; Reads: wPuzzleEmptyX
; Takes the address of: wPuzzleEmptyX
; ================================================================================================================
Jump_002_5115:
    ; Left: the piece right of the empty cell slides left (the empty cell moves right, up to column 3), with its slide
    ; script.
    ld a, [wPuzzleEmptyX]                         ; $5115
    cp $03                                        ; $5118
    ret z                                         ; $511A

    ld b, BANK(Puzzle15_SavePos)                  ; $511B
    ld hl, Puzzle15_SavePos                       ; $511D
    call Far_Call                                 ; $5120
    ld hl, wPuzzleEmptyX                          ; $5123
    inc [hl]                                      ; $5126
    ld b, BANK(Puzzle15_CursorToCell)             ; $5127
    ld hl, Puzzle15_CursorToCell                  ; $5129
    call Far_Call                                 ; $512C
    ld de, ObjScript_02_521E_Puzzle15_ObjTick     ; $512F
    call Call_000_2205                            ; $5132
    jp Jump_002_519c                              ; $5135



; ================================================================================================================
; Jump_002_5138
; -- cross-references, generated from the code --
; Jumped to from: Puzzle15_ObjTick
; Calls: Call_000_2205, Far_Call
; Reads: wPuzzleEmptyX
; Takes the address of: wPuzzleEmptyX
; ================================================================================================================
Jump_002_5138:
    ; Right: the piece on the left slides right.
    ld a, [wPuzzleEmptyX]                         ; $5138
    and a                                         ; $513B
    ret z                                         ; $513C

    ld b, BANK(Puzzle15_SavePos)                  ; $513D
    ld hl, Puzzle15_SavePos                       ; $513F
    call Far_Call                                 ; $5142
    ld hl, wPuzzleEmptyX                          ; $5145
    dec [hl]                                      ; $5148
    ld b, BANK(Puzzle15_CursorToCell)             ; $5149
    ld hl, Puzzle15_CursorToCell                  ; $514B
    call Far_Call                                 ; $514E
    ld de, ObjScript_02_5239_Puzzle15_ObjTick     ; $5151
    call Call_000_2205                            ; $5154
    jp Jump_002_519c                              ; $5157



; ================================================================================================================
; Jump_002_515a
; -- cross-references, generated from the code --
; Jumped to from: Puzzle15_ObjTick
; Calls: Call_000_2205, Far_Call
; Reads: wPuzzleEmptyY
; Takes the address of: wPuzzleEmptyY
; ================================================================================================================
Jump_002_515a:
    ; Up: the piece below slides up.
    ld a, [wPuzzleEmptyY]                         ; $515A
    cp $03                                        ; $515D
    ret z                                         ; $515F

    ld b, BANK(Puzzle15_SavePos)                  ; $5160
    ld hl, Puzzle15_SavePos                       ; $5162
    call Far_Call                                 ; $5165
    ld hl, wPuzzleEmptyY                          ; $5168
    inc [hl]                                      ; $516B
    ld b, BANK(Puzzle15_CursorToCell)             ; $516C
    ld hl, Puzzle15_CursorToCell                  ; $516E
    call Far_Call                                 ; $5171
    ld de, ObjScript_02_5254_Puzzle15_ObjTick     ; $5174
    call Call_000_2205                            ; $5177
    jp Jump_002_519c                              ; $517A



; ================================================================================================================
; Jump_002_517d
; -- cross-references, generated from the code --
; Jumped to from: Puzzle15_ObjTick
; Calls: Call_000_2205, Far_Call
; Reads: wPuzzleEmptyY
; Takes the address of: wPuzzleEmptyY
; ================================================================================================================
Jump_002_517d:
    ; Down: the piece above slides down.
    ld a, [wPuzzleEmptyY]                         ; $517D
    and a                                         ; $5180
    ret z                                         ; $5181

    ld b, BANK(Puzzle15_SavePos)                  ; $5182
    ld hl, Puzzle15_SavePos                       ; $5184
    call Far_Call                                 ; $5187
    ld hl, wPuzzleEmptyY                          ; $518A
    dec [hl]                                      ; $518D
    ld b, BANK(Puzzle15_CursorToCell)             ; $518E
    ld hl, Puzzle15_CursorToCell                  ; $5190
    call Far_Call                                 ; $5193
    ld de, ObjScript_02_526F_Puzzle15_ObjTick     ; $5196
    call Call_000_2205                            ; $5199


; ================================================================================================================
; Jump_002_519c
; -- cross-references, generated from the code --
; Jumped to from: Jump_002_5115, Jump_002_5138, Jump_002_515a
; Reads: hState
; Writes: wSndSfx1
; ================================================================================================================
Jump_002_519c:
    ldh a, [hState]                               ; $519C
    cp $05                                        ; $519E
    jr z, jr_002_51a9                             ; $51A0

    push af                                       ; $51A2
    ld a, SFX1_16                                 ; $51A3
    ld [wSndSfx1], a                              ; $51A5
    pop af                                        ; $51A8

jr_002_51a9:
    ret                                           ; $51A9



; ================================================================================================================
; Puzzle15_ObjArrived
; Compares the object position with Puzzle15_ScreenPosPrev (script callback).
; -- cross-references, generated from the code --
; Calls: Far_Call
; Reads: hKittHost_YesNoCursor_FFD2, hStamp_ObjSlideIn_FFD4
; Writes: hCopyReqSrcDstCnt, hObject_RunAll_FFD0, hPlayMenu_CursorUpdate_FFD1, hPlayMenu_CursorUpdate_FFD3
; Listed in: ObjScript_02_521E_Puzzle15_ObjTick, ObjScript_02_5239_Puzzle15_ObjTick,
;     ObjScript_02_5254_Puzzle15_ObjTick, ObjScript_02_526F_Puzzle15_ObjTick
; ================================================================================================================
; C: compares the object position with Puzzle15_ScreenPosPrev (script callback); runs on its screen (0F:05) in the
; core replays (trace/entry_modes_kitty.csv); code read
Puzzle15_ObjArrived::
    ; Is the piece at its new place?
    ld b, BANK(Puzzle15_ScreenPosPrev)            ; $51AA
    ld hl, Puzzle15_ScreenPosPrev                 ; $51AC
    call Far_Call                                 ; $51AF
    ldh a, [hKittHost_YesNoCursor_FFD2]           ; $51B2
    cp c                                          ; $51B4
    ret nz                                        ; $51B5

    inc hl                                        ; $51B6
    ldh a, [hStamp_ObjSlideIn_FFD4]               ; $51B7
    cp b                                          ; $51B9
    ret nz                                        ; $51BA

    ; Yes: the map is drawn there,
    ld de, Map_01_50B8_Mode0F_FifteenPuzzle_State0A ; $51BB
    ld b, BANK(ScriptSlots_Add)                   ; $51BE
    ld hl, ScriptSlots_Add                        ; $51C0
    call Far_Call                                 ; $51C3

    ; and the two cells exchange their numbers.
    ld b, BANK(Puzzle15_CellAddr)                 ; $51C6
    ld hl, Puzzle15_CellAddr                      ; $51C8
    call Far_Call                                 ; $51CB
    push hl                                       ; $51CE
    ld b, BANK(Puzzle15_CellAddrPrev)             ; $51CF
    ld hl, Puzzle15_CellAddrPrev                  ; $51D1
    call Far_Call                                 ; $51D4
    pop de                                        ; $51D7
    ld c, [hl]                                    ; $51D8
    ld a, [de]                                    ; $51D9
    ld [hl], a                                    ; $51DA

    ; No more speed.
    ld a, c                                       ; $51DB
    ld [de], a                                    ; $51DC
    xor a                                         ; $51DD
    ldh [hPlayMenu_CursorUpdate_FFD1], a          ; $51DE
    ldh [hPlayMenu_CursorUpdate_FFD3], a          ; $51E0
    ldh [hCopyReqSrcDstCnt + $4], a               ; $51E2
    ldh [hObject_RunAll_FFD0], a                  ; $51E4
    ld de, ObjScript_02_51EC_Puzzle15_ObjArrived  ; $51E6
    jp Jump_000_2205                              ; $51E9



; ================================================================================================================
; ObjScript_02_51EC_Puzzle15_ObjArrived
; -- cross-references, generated from the code --
; Data: 16 bytes
; Shown on: mode $0F state $00, mode $0F state $08
; Address taken by: Puzzle15_ObjArrived
; Listed in: ObjScript_02_528B_Mode0F_FifteenPuzzle_State05
; ================================================================================================================
; C: named by the code of Puzzle15_ObjArrived (02:51E6); read in the runs by Object_RunAll, ObjCmd_SetCallback,
; ObjCmd_SetSpeed; first read on the screen Mode0F_FifteenPuzzle_State05 (trace/read_screens_kitty*.npz); kind OAM
; from the evidence of tools/kitty_layout_kinds.py
ObjScript_02_51EC_Puzzle15_ObjArrived::
    dw ObjCmd_SetCallback
    dw Puzzle15_ObjTick
    dw ObjCmd_SetSpeed
    db $00, $00
    dw ObjCmd_SetSprite
    db $00, $00
    dw Puzzle15_ObjToCell
    dw ObjCmd_Halt


; ================================================================================================================
; Puzzle15_ObjToCell
; $D975 bit 0 cleared, Puzzle15_CursorToCell (script callback).
; -- cross-references, generated from the code --
; Calls: Far_Call
; Takes the address of: wPuzzle15_ObjWaitMove_D975
; Listed in: ObjScript_02_51EC_Puzzle15_ObjArrived
; ================================================================================================================
; C: $D975 bit 0 cleared, Puzzle15_CursorToCell (script callback)
Puzzle15_ObjToCell::
    push hl                                       ; $51FC
    ld hl, wPuzzle15_ObjWaitMove_D975             ; $51FD
    res 0, [hl]                                   ; $5200
    ld b, BANK(Puzzle15_CursorToCell)             ; $5202
    ld hl, Puzzle15_CursorToCell                  ; $5204
    call Far_Call                                 ; $5207
    pop hl                                        ; $520A
    scf                                           ; $520B
    ret                                           ; $520C



; ================================================================================================================
; Puzzle15_ObjDrawCell
; $D975 bit 0 set, Puzzle15_DrawCell (script callback).
; -- cross-references, generated from the code --
; Calls: Far_Call
; Takes the address of: wPuzzle15_ObjWaitMove_D975
; Listed in: ObjScript_02_521E_Puzzle15_ObjTick, ObjScript_02_5239_Puzzle15_ObjTick,
;     ObjScript_02_5254_Puzzle15_ObjTick, ObjScript_02_526F_Puzzle15_ObjTick
; ================================================================================================================
; C: $D975 bit 0 set, Puzzle15_DrawCell (script callback)
Puzzle15_ObjDrawCell::
    push hl                                       ; $520D
    ld hl, wPuzzle15_ObjWaitMove_D975             ; $520E
    set 0, [hl]                                   ; $5211
    ld b, BANK(Puzzle15_DrawCell)                 ; $5213
    ld hl, Puzzle15_DrawCell                      ; $5215
    call Far_Call                                 ; $5218
    pop hl                                        ; $521B
    scf                                           ; $521C
    ret                                           ; $521D



; ================================================================================================================
; ObjScript_02_521E_Puzzle15_ObjTick
; -- cross-references, generated from the code --
; Data: 20 bytes
; Address taken by: Jump_002_5115
; ================================================================================================================
; C: named by the code of Puzzle15_ObjTick (02:512F); read in the runs by Object_RunAll, ObjCmd_StartSlotScript,
; ObjCmd_SetCallback; first read on the screen Mode0F_FifteenPuzzle_State05 (trace/read_screens_kitty*.npz); kind OAM
; from the evidence of tools/kitty_layout_kinds.py
ObjScript_02_521E_Puzzle15_ObjTick::
    dw Puzzle15_ObjDrawCell
    dw ObjCmd_StartSlotScript
    dw Script_01_5074_Mode0F_FifteenPuzzle_State05
    dw ObjCmd_SetCallback
    dw Puzzle15_ObjArrived
    dw Puzzle15_ObjSetCC_D978
    dw ObjCmd_SetSprite
    db $00, $00
    dw ObjCmd_Jump
    dw ObjScript_02_4008_Mode0F_FifteenPuzzle_State0A + $B0


; ================================================================================================================
; Puzzle15_ObjSetCC_D978
; HFFCC = $D978 (script callback).
; -- cross-references, generated from the code --
; Reads: wPuzzle15_ObjSetCC_D978
; Writes: hCopyReqSrcDstCnt
; Listed in: ObjScript_02_521E_Puzzle15_ObjTick
; ================================================================================================================
; C: hFFCC = $D978 (script callback)
Puzzle15_ObjSetCC_D978::
    ld a, [wPuzzle15_ObjSetCC_D978]               ; $5232
    ldh [hCopyReqSrcDstCnt + $1], a               ; $5235
    scf                                           ; $5237
    ret                                           ; $5238



; ================================================================================================================
; ObjScript_02_5239_Puzzle15_ObjTick
; -- cross-references, generated from the code --
; Data: 20 bytes
; Address taken by: Jump_002_5138
; ================================================================================================================
; C: named by the code of Puzzle15_ObjTick (02:5151); read in the runs by Object_RunAll, ObjCmd_StartSlotScript,
; ObjCmd_SetCallback; first read on the screen Mode0F_FifteenPuzzle_State05 (trace/read_screens_kitty*.npz); kind OAM
; from the evidence of tools/kitty_layout_kinds.py
ObjScript_02_5239_Puzzle15_ObjTick::
    dw Puzzle15_ObjDrawCell
    dw ObjCmd_StartSlotScript
    dw Script_01_5074_Mode0F_FifteenPuzzle_State05
    dw ObjCmd_SetCallback
    dw Puzzle15_ObjArrived
    dw Puzzle15_ObjSetCC_D977
    dw ObjCmd_SetSprite
    db $00, $00
    dw ObjCmd_Jump
    dw ObjScript_02_4008_Mode0F_FifteenPuzzle_State0A + $B0


; ================================================================================================================
; Puzzle15_ObjSetCC_D977
; HFFCC = $D977 (script callback).
; -- cross-references, generated from the code --
; Reads: wPuzzle15_ObjSetCC_D977
; Writes: hCopyReqSrcDstCnt
; Listed in: ObjScript_02_5239_Puzzle15_ObjTick
; ================================================================================================================
; C: hFFCC = $D977 (script callback)
Puzzle15_ObjSetCC_D977::
    ld a, [wPuzzle15_ObjSetCC_D977]               ; $524D
    ldh [hCopyReqSrcDstCnt + $1], a               ; $5250
    scf                                           ; $5252
    ret                                           ; $5253



; ================================================================================================================
; ObjScript_02_5254_Puzzle15_ObjTick
; -- cross-references, generated from the code --
; Data: 20 bytes
; Address taken by: Jump_002_515a
; ================================================================================================================
; C: named by the code of Puzzle15_ObjTick (02:5174); read in the runs by Object_RunAll, ObjCmd_StartSlotScript,
; ObjCmd_SetCallback; first read on the screen Mode0F_FifteenPuzzle_State05 (trace/read_screens_kitty*.npz); kind OAM
; from the evidence of tools/kitty_layout_kinds.py
ObjScript_02_5254_Puzzle15_ObjTick::
    dw Puzzle15_ObjDrawCell
    dw ObjCmd_StartSlotScript
    dw Script_01_5074_Mode0F_FifteenPuzzle_State05
    dw ObjCmd_SetCallback
    dw Puzzle15_ObjArrived
    dw ObjCmd_SetSpeed
    db $00, $00
    dw Puzzle15_ObjSetCE_D978
    dw ObjCmd_Jump
    dw ObjScript_02_4008_Mode0F_FifteenPuzzle_State0A + $B0


; ================================================================================================================
; Puzzle15_ObjSetCE_D978
; HFFCE = $D978 (script callback).
; -- cross-references, generated from the code --
; Reads: wPuzzle15_ObjSetCC_D978
; Writes: hCopyReqSrcDstCnt
; Listed in: ObjScript_02_5254_Puzzle15_ObjTick
; ================================================================================================================
; C: hFFCE = $D978 (script callback)
Puzzle15_ObjSetCE_D978::
    ld a, [wPuzzle15_ObjSetCC_D978]               ; $5268
    ldh [hCopyReqSrcDstCnt + $3], a               ; $526B
    scf                                           ; $526D
    ret                                           ; $526E



; ================================================================================================================
; ObjScript_02_526F_Puzzle15_ObjTick
; -- cross-references, generated from the code --
; Data: 20 bytes
; Address taken by: Jump_002_517d
; ================================================================================================================
; C: named by the code of Puzzle15_ObjTick (02:5196); read in the runs by Object_RunAll, ObjCmd_StartSlotScript,
; ObjCmd_SetCallback; first read on the screen Mode0F_FifteenPuzzle_State05 (trace/read_screens_kitty*.npz); kind OAM
; from the evidence of tools/kitty_layout_kinds.py
ObjScript_02_526F_Puzzle15_ObjTick::
    dw Puzzle15_ObjDrawCell
    dw ObjCmd_StartSlotScript
    dw Script_01_5074_Mode0F_FifteenPuzzle_State05
    dw ObjCmd_SetCallback
    dw Puzzle15_ObjArrived
    dw ObjCmd_SetSpeed
    db $00, $00
    dw Puzzle15_ObjSetCE_D977
    dw ObjCmd_Jump
    dw ObjScript_02_4008_Mode0F_FifteenPuzzle_State0A + $B0


; ================================================================================================================
; Puzzle15_ObjSetCE_D977
; HFFCE = $D977 (script callback).
; -- cross-references, generated from the code --
; Reads: wPuzzle15_ObjSetCC_D977
; Writes: hCopyReqSrcDstCnt
; Listed in: ObjScript_02_526F_Puzzle15_ObjTick
; ================================================================================================================
; C: hFFCE = $D977 (script callback)
Puzzle15_ObjSetCE_D977::
    ld a, [wPuzzle15_ObjSetCC_D977]               ; $5283
    ldh [hCopyReqSrcDstCnt + $3], a               ; $5286
    scf                                           ; $5288
    ret                                           ; $5289



; ================================================================================================================
; Puzzle15_ObjRet528A
; Puzzle 15: an object callback that only returns.
; -- cross-references, generated from the code --
; Listed in: ObjScript_02_528B_Mode0F_FifteenPuzzle_State05
; ================================================================================================================
; C: ret
Puzzle15_ObjRet528A::
    ret                                           ; $528A



; ================================================================================================================
; ObjScript_02_528B_Mode0F_FifteenPuzzle_State05
; -- cross-references, generated from the code --
; Data: 6 bytes
; Shown on: mode $0F state $00, mode $0F state $08
; Address taken by: Mode0F_State00, Mode0F_State08
; ================================================================================================================
; C: read in the runs by Object_CreateWithParam; first read on the screen Mode0F_FifteenPuzzle_State05
; (trace/read_screens_kitty*.npz)
ObjScript_02_528B_Mode0F_FifteenPuzzle_State05::
    dw ObjScript_02_51EC_Puzzle15_ObjArrived
    dw Obj_NullCallback
    dw Puzzle15_ObjRet528A


; ================================================================================================================
; Puzzle15_ShuffleTick
; Every 8 frames sound $02 on channel 0 and the next shuffle move.
; -- cross-references, generated from the code --
; Reads: hFrameCounter
; Writes: wSndSfx1
; Listed in: ObjScript_02_52A6_Mode0F_FifteenPuzzle_State05
; ================================================================================================================
; C: every 8 frames sound $02 on channel 0 and the next shuffle move; runs on its screen (0F:05) in the core replays
; (trace/entry_modes_kitty.csv); code read
Puzzle15_ShuffleTick::
    ldh a, [hFrameCounter]                        ; $5291
    and $07                                       ; $5293
    jr nz, jr_002_529e                            ; $5295

    push af                                       ; $5297
    ld a, SFX1_02                                 ; $5298
    ld [wSndSfx1], a                              ; $529A
    pop af                                        ; $529D

jr_002_529e:

; ================================================================================================================
; Puzzle15_ShuffleTick_529E
; -- cross-references, generated from the code --
; Writes: wKeysHeld, wKeysNew
; Listed in: ObjScript_02_52A6_Mode0F_FifteenPuzzle_State05, ObjScript_02_5387_Mode0F_FifteenPuzzle_State05
; ================================================================================================================
Puzzle15_ShuffleTick_529E:
    xor a                                         ; $529E
    ld [wKeysNew], a                              ; $529F
    ld [wKeysHeld], a                             ; $52A2
    ret                                           ; $52A5



; ================================================================================================================
; ObjScript_02_52A6_Mode0F_FifteenPuzzle_State05
; -- cross-references, generated from the code --
; Data: 65 bytes
; Shown on: mode $0F state $00
; Listed in: ObjScript_02_5387_Mode0F_FifteenPuzzle_State05
; ================================================================================================================
; C: read in the runs by Object_RunAll, ObjCmd_Wait, ObjCmd_Jump; first read on the screen
; Mode0F_FifteenPuzzle_State05 (trace/read_screens_kitty*.npz); kind OAM from the evidence of
; tools/kitty_layout_kinds.py
ObjScript_02_52A6_Mode0F_FifteenPuzzle_State05::
    dw ObjCmd_Wait
    db $3c, $00
    dw Puzzle15_ShuffleStartScript
    dw ObjCmd_Wait
    db $3c, $00
    dw ObjCmd_SetCallback
    dw Puzzle15_ShuffleTick
    dw ObjCmd_SetLoop
    db $0f
    dw Puzzle15_ShuffleScriptedKey
    dw ObjCmd_Wait
    db $02, $00
    dw ObjCmd_Loop
    dw ObjScript_02_52A6_Mode0F_FifteenPuzzle_State05 + $11
    dw ObjCmd_SetLoop
    db $32
    dw Puzzle15_ShuffleRandomDir
    dw ObjCmd_Wait
    db $02, $00
    dw ObjCmd_Loop
    dw ObjScript_02_52A6_Mode0F_FifteenPuzzle_State05 + $1E
    dw ObjCmd_SetLoop
    db $32
    dw Puzzle15_ShuffleRandomDir
    dw ObjCmd_Wait
    db $02, $00
    dw ObjCmd_Loop
    dw ObjScript_02_52A6_Mode0F_FifteenPuzzle_State05 + $2B
    dw ObjCmd_SetCallback
    dw Puzzle15_ShuffleTick_529E
    dw ObjCmd_Wait
    db $3c, $00
    dw Obj_SetD8E0Four
    dw ObjCmd_End


; ================================================================================================================
; Puzzle15_ShuffleStartScript
; ScriptSlots_Add with the script 02:5074 (script callback).
; -- cross-references, generated from the code --
; Calls: Far_Call
; Listed in: ObjScript_02_52A6_Mode0F_FifteenPuzzle_State05
; ================================================================================================================
; C: ScriptSlots_Add with the script 02:5074 (script callback)
Puzzle15_ShuffleStartScript::
    push hl                                       ; $52E7
    ld de, Script_01_5074_Mode0F_FifteenPuzzle_State05 ; $52E8
    ld b, BANK(ScriptSlots_Add)                   ; $52EB
    ld hl, ScriptSlots_Add                        ; $52ED
    call Far_Call                                 ; $52F0
    pop hl                                        ; $52F3
    scf                                           ; $52F4
    ret                                           ; $52F5



; ================================================================================================================
; Puzzle15_ShuffleScriptedKey
; Puzzle15_ScriptedKey with hFFD8 (script callback).
; -- cross-references, generated from the code --
; Calls: Far_CallKeepA
; Reads: hExchange_ObjFollowD9FD_FFD8
; Listed in: ObjScript_02_52A6_Mode0F_FifteenPuzzle_State05
; ================================================================================================================
; C: Puzzle15_ScriptedKey with hFFD8 (script callback)
Puzzle15_ShuffleScriptedKey::
    push hl                                       ; $52F6
    ldh a, [hExchange_ObjFollowD9FD_FFD8]         ; $52F7
    ld b, BANK(Puzzle15_ScriptedKey)              ; $52F9
    ld hl, Puzzle15_ScriptedKey                   ; $52FB
    call Far_CallKeepA                            ; $52FE
    pop hl                                        ; $5301
    scf                                           ; $5302
    ret                                           ; $5303



; ================================================================================================================
; Puzzle15_ShuffleRandomDir
; A random direction (Rng_Next & 3) other than the last one ($D976) into $D8D9.
; -- cross-references, generated from the code --
; Calls: JumpTable_Inline, Rng_Next
; Listed in: ObjScript_02_52A6_Mode0F_FifteenPuzzle_State05
; ================================================================================================================
; C: a random direction (Rng_Next & 3) other than the last one ($D976) into $D8D9
Puzzle15_ShuffleRandomDir::
    push hl                                       ; $5304

jr_002_5305:
    call Rng_Next                                 ; $5305
    and $03                                       ; $5308
    call JumpTable_Inline                         ; $530A


; ================================================================================================================
; Puzzle15_ShuffleRandomDir_JumpTbl530D
; -- cross-references, generated from the code --
; Data: 8 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: read in the runs by JumpTable_Inline; first read on the screen Mode0F_FifteenPuzzle_State05
; (trace/read_screens_kitty*.npz)
Puzzle15_ShuffleRandomDir_JumpTbl530D::
    dw Puzzle15_ShuffleDirUp
    dw Puzzle15_ShuffleDirDown
    dw Puzzle15_ShuffleDirLeft
    dw Puzzle15_ShuffleDirRight


; ================================================================================================================
; Puzzle15_ShuffleDirUp
; Direction $40 of 02:5304.
; -- cross-references, generated from the code --
; Listed in: Puzzle15_ShuffleRandomDir_JumpTbl530D
; ================================================================================================================
; C: direction $40 of 02:5304
Puzzle15_ShuffleDirUp::
    ld a, $40                                     ; $5315
    jr jr_002_5323                                ; $5317


; ================================================================================================================
; Puzzle15_ShuffleDirDown
; Direction $80 of 02:5304.
; -- cross-references, generated from the code --
; Listed in: Puzzle15_ShuffleRandomDir_JumpTbl530D
; ================================================================================================================
; C: direction $80 of 02:5304
Puzzle15_ShuffleDirDown::
    ld a, $80                                     ; $5319
    jr jr_002_5323                                ; $531B


; ================================================================================================================
; Puzzle15_ShuffleDirLeft
; Direction $20 of 02:5304.
; -- cross-references, generated from the code --
; Listed in: Puzzle15_ShuffleRandomDir_JumpTbl530D
; ================================================================================================================
; C: direction $20 of 02:5304
Puzzle15_ShuffleDirLeft::
    ld a, $20                                     ; $531D
    jr jr_002_5323                                ; $531F


; ================================================================================================================
; Puzzle15_ShuffleDirRight
; Direction $10 of 02:5304.
; -- cross-references, generated from the code --
; Calls: Puzzle15_ShuffleCheckDir
; Writes: wKeysNew
; Takes the address of: wPuzzle15_ShuffleCheckDir_D976
; Listed in: Puzzle15_ShuffleRandomDir_JumpTbl530D
; ================================================================================================================
; C: direction $10 of 02:5304
Puzzle15_ShuffleDirRight::
    ld a, $10                                     ; $5321

jr_002_5323:
    ld hl, wPuzzle15_ShuffleCheckDir_D976         ; $5323
    cp [hl]                                       ; $5326
    jr z, jr_002_5305                             ; $5327

    ld [wKeysNew], a                              ; $5329
    call Puzzle15_ShuffleCheckDir                 ; $532C
    jr z, jr_002_5305                             ; $532F

    pop hl                                        ; $5331
    scf                                           ; $5332
    ret                                           ; $5333



; ================================================================================================================
; Puzzle15_ShuffleCheckDir
; Tests whether the direction in A can move the empty cell.
; -- cross-references, generated from the code --
; Called by: Puzzle15_ShuffleDirRight
; Reads: wPuzzleEmptyX, wPuzzleEmptyY
; Writes: wPuzzle15_ShuffleCheckDir_D976
; ================================================================================================================
; C: tests whether the direction in A can move the empty cell; runs on its screen (0F:05) in the core replays
; (trace/entry_modes_kitty.csv); code read
Puzzle15_ShuffleCheckDir::
    ; Which direction?
    bit 5, a                                      ; $5334
    jr nz, jr_002_5346                            ; $5336

    bit 4, a                                      ; $5338
    jr nz, jr_002_5352                            ; $533A

    bit 6, a                                      ; $533C
    jr nz, jr_002_535d                            ; $533E

    bit 7, a                                      ; $5340
    jr nz, jr_002_5369                            ; $5342

    xor a                                         ; $5344
    ret                                           ; $5345


    ; Left: not from the last column.
jr_002_5346:
    ld a, [wPuzzleEmptyX]                         ; $5346
    cp $03                                        ; $5349
    ret z                                         ; $534B

    ld a, $10                                     ; $534C
    ld [wPuzzle15_ShuffleCheckDir_D976], a        ; $534E
    ret                                           ; $5351


    ; Right: not from the first one.
jr_002_5352:
    ld a, [wPuzzleEmptyX]                         ; $5352
    and a                                         ; $5355
    ret z                                         ; $5356

    ld a, $20                                     ; $5357
    ld [wPuzzle15_ShuffleCheckDir_D976], a        ; $5359
    ret                                           ; $535C


    ; Up: not from the last row.
jr_002_535d:
    ld a, [wPuzzleEmptyY]                         ; $535D
    cp $03                                        ; $5360
    ret z                                         ; $5362

    ld a, $80                                     ; $5363
    ld [wPuzzle15_ShuffleCheckDir_D976], a        ; $5365
    ret                                           ; $5368


    ; Down: not from the first one. The opposite direction is kept in each case.
jr_002_5369:
    ld a, [wPuzzleEmptyY]                         ; $5369
    and a                                         ; $536C
    ret z                                         ; $536D

    ld a, $40                                     ; $536E
    ld [wPuzzle15_ShuffleCheckDir_D976], a        ; $5370
    ret                                           ; $5373



; ================================================================================================================
; Obj_SetD8E0Four
; $D8E0 = 4 (script callback).
; -- cross-references, generated from the code --
; Writes: wObjResult
; Listed in: ObjScript_02_52A6_Mode0F_FifteenPuzzle_State05
; ================================================================================================================
; C: $D8E0 = 4 (script callback)
Obj_SetD8E0Four::
    ld a, $04                                     ; $5374
    ld [wObjResult], a                            ; $5376
    scf                                           ; $5379
    ret                                           ; $537A



; ================================================================================================================
; Puzzle15_ShuffleInit
; HFFD8 = Rng_Next & 3, $D979 = 0.
; -- cross-references, generated from the code --
; Calls: Rng_Next
; Writes: hExchange_ObjFollowD9FD_FFD8, wPuzzle15_ScriptedKey_D979
; Listed in: ObjScript_02_5387_Mode0F_FifteenPuzzle_State05
; ================================================================================================================
; C: hFFD8 = Rng_Next & 3, $D979 = 0
Puzzle15_ShuffleInit::
    call Rng_Next                                 ; $537B
    and $03                                       ; $537E
    ldh [hExchange_ObjFollowD9FD_FFD8], a         ; $5380
    xor a                                         ; $5382
    ld [wPuzzle15_ScriptedKey_D979], a            ; $5383
    ret                                           ; $5386



; ================================================================================================================
; ObjScript_02_5387_Mode0F_FifteenPuzzle_State05
; -- cross-references, generated from the code --
; Data: 6 bytes
; Shown on: mode $0F state $00
; Address taken by: Mode0F_State00
; ================================================================================================================
; C: read in the runs by Object_CreateWithParam; first read on the screen Mode0F_FifteenPuzzle_State05
; (trace/read_screens_kitty*.npz)
ObjScript_02_5387_Mode0F_FifteenPuzzle_State05::
    dw ObjScript_02_52A6_Mode0F_FifteenPuzzle_State05
    dw Puzzle15_ShuffleTick_529E
    dw Puzzle15_ShuffleInit


; ================================================================================================================
; Puzzle15_ObjEndAtCA
; When hFFD2 reaches $CA: $D8E0 = 1 and the object stops.
; -- cross-references, generated from the code --
; Reads: hKittHost_YesNoCursor_FFD2
; Writes: hCopyReqSrcDstCnt, wObjResult
; Listed in: ObjScript_02_539F_Mode0F_FifteenPuzzle_State07
; ================================================================================================================
; C: when hFFD2 reaches $CA: $D8E0 = 1 and the object stops
Puzzle15_ObjEndAtCA::
    ldh a, [hKittHost_YesNoCursor_FFD2]           ; $538D
    cp $ca                                        ; $538F
    ret nz                                        ; $5391

    ld a, $01                                     ; $5392
    ld [wObjResult], a                            ; $5394
    xor a                                         ; $5397
    ldh [hCopyReqSrcDstCnt], a                    ; $5398
    ldh [hCopyReqSrcDstCnt + $1], a               ; $539A
    jp Obj_End                                    ; $539C



; ================================================================================================================
; ObjScript_02_539F_Mode0F_FifteenPuzzle_State07
; -- cross-references, generated from the code --
; Data: 60 bytes
; Shown on: mode $0F state $06, mode $0F state $0D
; Address taken by: Mode0F_State06, Mode0F_State0D
; ================================================================================================================
; C: read in the runs by Object_RunAll, ObjCmd_SetSpeed, Object_CreateWithParam; first read on the screen
; Mode0F_FifteenPuzzle_State07 (trace/read_screens_kitty*.npz); kind OAM from the evidence of
; tools/kitty_layout_kinds.py
ObjScript_02_539F_Mode0F_FifteenPuzzle_State07::
    dw ObjCmd_SetSpeed
    db $00, $fe, $38, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $60
    dw ObjCmd_SetSpeed
    db $00, $00
    dw ObjCmd_Wait
    db $3c, $00
    dw ObjCmd_SetSpeed
    db $00, $fe
    dw ObjCmd_Jump
    dw ObjScript_02_4008_Mode0F_FifteenPuzzle_State0A + $A8
    dw ObjScript_02_539F_Mode0F_FifteenPuzzle_State07
    dw Puzzle15_ObjEndAtCA
    dw Obj_ClearD8E0
    dw ObjCmd_SetSpeed
    db $00, $fe, $38, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $C8
    dw ObjCmd_SetSpeed
    db $00, $00
    dw ObjCmd_Wait
    db $3c, $00
    dw ObjCmd_SetSpeed
    db $00, $fe
    dw ObjCmd_Jump
    dw ObjScript_02_4008_Mode0F_FifteenPuzzle_State0A + $B8
    dw ObjScript_02_539F_Mode0F_FifteenPuzzle_State07 + $1E
    dw Puzzle15_ObjEndAtCA
    dw Obj_ClearD8E0


; ================================================================================================================
; Scratch_CursorUpdate
; Menu cursor like PlayMenu_CursorUpdate (another menu); runs on the scratch card (mode $10 state $02).
; -- cross-references, generated from the code --
; Calls: Call_000_2205, Obj_Sound
; Reads: hPlayMenu_CursorUpdate_FFD1, hPlayMenu_CursorUpdate_FFD3, wFadeRunning, wKeysNew, wKeysNewRepeat,
;     wMenu07_CursorUpdate_D8F4
; Writes: hExchange_ObjFollowD9FD_FFD8, hKittHost_YesNoCursor_FFD2, hScratch_CursorUpdate_FFD9,
;     hStamp_ObjSlideIn_FFD4, wMenu07_CursorUpdate_D8F4
; Takes the address of: wObjCmd_SetDC61
; Listed in: ObjScript_02_54E3_Scratch_CursorUpdate
; ================================================================================================================
; C: menu cursor like PlayMenu_CursorUpdate (another menu); runs on the scratch card (mode $10 state $02)
Scratch_CursorUpdate::
    ld a, [wFadeRunning]                          ; $53DB
    and a                                         ; $53DE
    jr nz, jr_002_5408                            ; $53DF

    ; The D-pad moves the cursor over the card's spots (the menu records).
    ld a, [wKeysNewRepeat]                        ; $53E1
    ld de, $0002                                  ; $53E4
    bit 5, a                                      ; $53E7
    jr nz, jr_002_542c                            ; $53E9

    inc e                                         ; $53EB
    bit 4, a                                      ; $53EC
    jr nz, jr_002_542c                            ; $53EE

    inc e                                         ; $53F0
    bit 6, a                                      ; $53F1
    jr nz, jr_002_542c                            ; $53F3

    inc e                                         ; $53F5
    bit 7, a                                      ; $53F6
    jr nz, jr_002_542c                            ; $53F8

    inc e                                         ; $53FA
    ld a, [wKeysNew]                              ; $53FB

    ; A on a spot: scratched (`wScratch_CursorUpdate_D95F`), its picture drawn; two spots scratched end the card (bit
    ; 2 of the choice flag).
    bit PADB_A, a                                 ; $53FE
    jp nz, Jump_002_5480                          ; $5400

    ; B: bit 1 of the choice flag (leaving), the object ends.
    bit PADB_B, a                                 ; $5403
    jp nz, Jump_002_54db                          ; $5405

jr_002_5408:
    ldh a, [hPlayMenu_CursorUpdate_FFD1]          ; $5408
    ld c, a                                       ; $540A
    ldh a, [hPlayMenu_CursorUpdate_FFD3]          ; $540B
    ld b, a                                       ; $540D
    ld a, [wMenu07_CursorUpdate_D8F4]             ; $540E
    ld l, a                                       ; $5411
    ld h, $00                                     ; $5412
    sla l                                         ; $5414
    rl h                                          ; $5416
    sla l                                         ; $5418
    rl h                                          ; $541A
    sla l                                         ; $541C
    rl h                                          ; $541E
    add hl, bc                                    ; $5420
    ld a, [hl+]                                   ; $5421
    ldh [hKittHost_YesNoCursor_FFD2], a           ; $5422
    ldh [hExchange_ObjFollowD9FD_FFD8], a         ; $5424
    ld a, [hl+]                                   ; $5426
    ldh [hStamp_ObjSlideIn_FFD4], a               ; $5427
    ldh [hScratch_CursorUpdate_FFD9], a           ; $5429
    ret                                           ; $542B


jr_002_542c:
    ldh a, [hPlayMenu_CursorUpdate_FFD1]          ; $542C
    ld c, a                                       ; $542E
    ldh a, [hPlayMenu_CursorUpdate_FFD3]          ; $542F
    ld b, a                                       ; $5431
    ld a, [wMenu07_CursorUpdate_D8F4]             ; $5432
    ld l, a                                       ; $5435
    ld h, $00                                     ; $5436
    sla l                                         ; $5438
    rl h                                          ; $543A
    sla l                                         ; $543C
    rl h                                          ; $543E
    sla l                                         ; $5440
    rl h                                          ; $5442
    add hl, bc                                    ; $5444
    add hl, de                                    ; $5445
    ld a, [hl]                                    ; $5446
    cp $ff                                        ; $5447
    jr z, jr_002_547f                             ; $5449

    ld [wMenu07_CursorUpdate_D8F4], a             ; $544B
    ld l, a                                       ; $544E
    ld h, $00                                     ; $544F
    sla l                                         ; $5451
    rl h                                          ; $5453
    sla l                                         ; $5455
    rl h                                          ; $5457
    sla l                                         ; $5459
    rl h                                          ; $545B
    add hl, bc                                    ; $545D
    ld a, [hl+]                                   ; $545E
    ldh [hKittHost_YesNoCursor_FFD2], a           ; $545F
    ldh [hExchange_ObjFollowD9FD_FFD8], a         ; $5461
    ld a, [hl+]                                   ; $5463
    ldh [hStamp_ObjSlideIn_FFD4], a               ; $5464
    ldh [hScratch_CursorUpdate_FFD9], a           ; $5466
    inc hl                                        ; $5468
    inc hl                                        ; $5469
    inc hl                                        ; $546A
    inc hl                                        ; $546B
    ld c, [hl]                                    ; $546C
    ld b, $00                                     ; $546D
    ld hl, ObjScript_02_54E3_Scratch_CursorUpdate ; $546F
    add hl, bc                                    ; $5472
    ld e, [hl]                                    ; $5473
    inc hl                                        ; $5474
    ld d, [hl]                                    ; $5475
    call Call_000_2205                            ; $5476
    ld hl, wObjCmd_SetDC61                        ; $5479
    call Obj_Sound                                ; $547C

jr_002_547f:
    ret                                           ; $547F



; ================================================================================================================
; Jump_002_5480
; -- cross-references, generated from the code --
; Jumped to from: Scratch_CursorUpdate
; Calls: Call_000_2205, Far_Call, Obj_ClearCallback, Obj_Sound
; Reads: hPlayMenu_CursorUpdate_FFD1, hPlayMenu_CursorUpdate_FFD3, wMenu07_CursorUpdate_D8F4
; Writes: hMenuMode, hMenuState, wObjResult, wScratch_CursorUpdate_D95F
; Takes the address of: wObjCmd_SetDC63, wScratch_CursorUpdate_D952, wScratch_CursorUpdate_D95E
; ================================================================================================================
Jump_002_5480:
    ; A spot already scratched: nothing.
    ld a, [wMenu07_CursorUpdate_D8F4]             ; $5480
    ld c, a                                       ; $5483
    ld b, $00                                     ; $5484
    ld hl, wScratch_CursorUpdate_D952             ; $5486
    add hl, bc                                    ; $5489
    bit 7, [hl]                                   ; $548A
    jr nz, jr_002_54da                            ; $548C

    ; Marked; its prize.
    set 7, [hl]                                   ; $548E
    ld a, [hl]                                    ; $5490
    and $0f                                       ; $5491
    ld [wScratch_CursorUpdate_D95F], a            ; $5493

    ; The entry of the spot: the next mode and state.
    ldh a, [hPlayMenu_CursorUpdate_FFD1]          ; $5496
    ld c, a                                       ; $5498
    ldh a, [hPlayMenu_CursorUpdate_FFD3]          ; $5499
    ld b, a                                       ; $549B
    ld a, [wMenu07_CursorUpdate_D8F4]             ; $549C
    ld l, a                                       ; $549F
    ld h, $00                                     ; $54A0
    sla l                                         ; $54A2
    rl h                                          ; $54A4
    sla l                                         ; $54A6
    rl h                                          ; $54A8
    sla l                                         ; $54AA
    rl h                                          ; $54AC
    add hl, bc                                    ; $54AE
    add hl, de                                    ; $54AF
    ld a, [hl+]                                   ; $54B0
    ldh [hMenuMode], a                            ; $54B1
    ld a, [hl+]                                   ; $54B3
    ldh [hMenuState], a                           ; $54B4
    ld a, $01                                     ; $54B6
    ld [wObjResult], a                            ; $54B8

    ; The script that draws the prize.
    ld de, Script_01_5046_Puzzle15_ScriptSetPtrByItem + $C ; $54BB
    ld b, BANK(ScriptSlots_Add)                   ; $54BE
    ld hl, ScriptSlots_Add                        ; $54C0
    call Far_Call                                 ; $54C3

    ; The cursor waits.
    call Obj_ClearCallback                        ; $54C6
    ld de, ObjScript_02_54E3_Scratch_CursorUpdate + $5A ; $54C9
    call Call_000_2205                            ; $54CC

    ; A sound; one more spot.
    ld hl, wObjCmd_SetDC63                        ; $54CF
    call Obj_Sound                                ; $54D2
    ld hl, wScratch_CursorUpdate_D95E             ; $54D5
    inc [hl]                                      ; $54D8
    ret                                           ; $54D9


jr_002_54da:
    ret                                           ; $54DA



; ================================================================================================================
; Jump_002_54db
; -- cross-references, generated from the code --
; Jumped to from: Scratch_CursorUpdate
; Writes: wObjResult
; ================================================================================================================
Jump_002_54db:
    ld a, $02                                     ; $54DB
    ld [wObjResult], a                            ; $54DD
    jp Obj_End                                    ; $54E0



; ================================================================================================================
; ObjScript_02_54E3_Scratch_CursorUpdate
; -- cross-references, generated from the code --
; Data: 352 bytes
; Shown on: mode $10 state $00, mode $10 state $01
; Address taken by: Jump_002_5480, Mode10_State00, Mode10_State01, Scratch_CursorUpdate
; ================================================================================================================
; C: named by the code of Scratch_CursorUpdate (02:546F); read in the runs by Object_RunAll, ObjCmd_Wait,
; ObjCmd_SetPosRel; first read on the screen Mode10_ScratchCard_State02 (trace/read_screens_kitty*.npz); kind OAM from
; the evidence of tools/kitty_layout_kinds.py
ObjScript_02_54E3_Scratch_CursorUpdate::
    dw ObjScript_02_4110_Mode00_BootAndTitle_State00 + $18
    dw ObjScript_02_4110_Mode00_BootAndTitle_State00 + $2C
    db $10, $08, $ff, $01, $ff, $03, $00, $00, $40, $08, $00, $02, $ff, $04, $00, $00
    db $70, $08, $01, $ff, $ff, $05, $00, $00, $10, $50, $ff, $04, $00, $ff, $02, $00
    db $40, $50, $03, $05, $01, $ff, $02, $00, $70, $50, $04, $ff, $02, $ff, $02, $00
    dw ObjCmd_SetDC61
    db $16, $00
    dw ObjCmd_SetDC63
    db $2c, $00
    dw ObjCmd_SetFrac
    dw ObjScript_02_54E3_Scratch_CursorUpdate + $4
    dw ObjCmd_SetCallback
    dw Scratch_CursorUpdate
    dw ObjCmd_JumpByByte
    db $f4, $d8
    dw ObjScript_02_4110_Mode00_BootAndTitle_State00 + $18
    dw ObjScript_02_4110_Mode00_BootAndTitle_State00 + $18
    dw ObjScript_02_4110_Mode00_BootAndTitle_State00 + $18
    dw ObjScript_02_4110_Mode00_BootAndTitle_State00 + $2C
    dw ObjScript_02_4110_Mode00_BootAndTitle_State00 + $2C
    dw ObjScript_02_4110_Mode00_BootAndTitle_State00 + $2C
    dw ObjScript_02_54E3_Scratch_CursorUpdate + $34
    dw Obj_NullCallback
    dw Obj_ClearD8E0
    dw ObjCmd_SetCallback
    dw Obj_NullCallback
    dw ObjCmd_Wait
    db $02, $00
    dw ObjCmd_Sound
    db $2d, $00
    dw ObjCmd_SetPosRel
    db $08, $00, $04, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $224
    dw ObjCmd_SetPosRel
    db $00, $10
    dw ObjCmd_Wait
    db $04, $00
    dw ObjCmd_SetPosRel
    db $08, $08
    dw ObjCmd_Wait
    db $04, $00
    dw ObjCmd_SetPosRel
    db $10, $00
    dw ObjCmd_Wait
    db $04, $00
    dw ObjCmd_SetPosRel
    db $08, $10
    dw ObjCmd_Wait
    db $04, $00
    dw ObjCmd_SetPosRel
    db $00, $20
    dw ObjCmd_Wait
    db $04, $00
    dw ObjCmd_Sound
    db $2d, $00
    dw ObjCmd_SetPosRel
    db $08, $18
    dw ObjCmd_Wait
    db $04, $00
    dw ObjCmd_SetPosRel
    db $10, $10
    dw ObjCmd_Wait
    db $04, $00
    dw ObjCmd_SetPosRel
    db $18, $08
    dw ObjCmd_Wait
    db $04, $00
    dw ObjCmd_SetPosRel
    db $20, $00
    dw ObjCmd_Wait
    db $04, $00
    dw ObjCmd_SetPosRel
    db $18, $0e
    dw ObjCmd_Wait
    db $04, $00
    dw ObjCmd_SetPosRel
    db $10, $1c
    dw ObjCmd_Wait
    db $04, $00
    dw ObjCmd_SetPosRel
    db $08, $2a
    dw ObjCmd_Wait
    db $04, $00
    dw ObjCmd_SetPosRel
    db $00, $38
    dw ObjCmd_Wait
    db $04, $00
    dw ObjCmd_Sound
    db $2d, $00
    dw ObjCmd_SetPosRel
    db $08, $31
    dw ObjCmd_Wait
    db $04, $00
    dw ObjCmd_SetPosRel
    db $10, $2a
    dw ObjCmd_Wait
    db $04, $00
    dw ObjCmd_SetPosRel
    db $18, $22
    dw ObjCmd_Wait
    db $04, $00
    dw ObjCmd_SetPosRel
    db $20, $1b
    dw ObjCmd_Wait
    db $04, $00
    dw ObjCmd_SetPosRel
    db $28, $12
    dw ObjCmd_Wait
    db $04, $00
    dw ObjCmd_SetPosRel
    db $20, $1f
    dw ObjCmd_Wait
    db $04, $00
    dw ObjCmd_SetPosRel
    db $18, $2c
    dw ObjCmd_Wait
    db $04, $00
    dw ObjCmd_SetPosRel
    db $10, $38
    dw ObjCmd_Wait
    db $04, $00
    dw ObjCmd_Sound
    db $2d, $00
    dw ObjCmd_SetPosRel
    db $18, $31
    dw ObjCmd_Wait
    db $04, $00
    dw ObjCmd_SetPosRel
    db $20, $2a
    dw ObjCmd_Wait
    db $04, $00
    dw ObjCmd_SetPosRel
    db $28, $23
    dw ObjCmd_Wait
    db $04, $00
    dw ObjCmd_SetPosRel
    db $20, $31
    dw ObjCmd_Wait
    db $04, $00
    dw ObjCmd_SetPosRel
    db $18, $3e
    dw ObjCmd_Wait
    db $04, $00
    dw ObjCmd_SetPos
    db $c0, $00
    dw ObjCmd_JumpByByte
    db $5e, $d9, $00, $00
    dw ObjScript_02_54E3_Scratch_CursorUpdate + $158
    dw ObjScript_02_54E3_Scratch_CursorUpdate + $15C
    dw ObjCmd_Jump
    dw ObjScript_02_54E3_Scratch_CursorUpdate + $3C
    dw Obj_SetD8E0Four_B
    dw ObjCmd_End


; ================================================================================================================
; Obj_SetD8E0Four_B
; $D8E0 = 4 (script callback).
; -- cross-references, generated from the code --
; Writes: wObjResult
; Listed in: ObjScript_02_54E3_Scratch_CursorUpdate
; ================================================================================================================
; C: $D8E0 = 4 (script callback)
Obj_SetD8E0Four_B::
    ld a, $04                                     ; $5643
    ld [wObjResult], a                            ; $5645
    scf                                           ; $5648
    ret                                           ; $5649



; ================================================================================================================
; Scratch_ObjPlace
; Position from the record at [$DC5E] - 8.
; -- cross-references, generated from the code --
; Jumped to from: Scratch_ObjTick
; Reads: wGfx_00_1DAB_Mode12_SlideShow_State00_DC5E, wGfx_00_1DAB_Mode12_SlideShow_State00_DC5F
; Writes: hKittHost_YesNoCursor_FFD2, hStamp_ObjSlideIn_FFD4
; ================================================================================================================
; C: position from the record at [$DC5E] - 8; runs on its screen (10:02) in the core replays
; (trace/entry_modes_kitty.csv); code read
Scratch_ObjPlace::
    ld a, [wGfx_00_1DAB_Mode12_SlideShow_State00_DC5E] ; $564A
    ld l, a                                       ; $564D
    ld a, [wGfx_00_1DAB_Mode12_SlideShow_State00_DC5F] ; $564E
    ld h, a                                       ; $5651
    ld bc, $fff8                                  ; $5652: $01 $f8 $ff (a number, not a RAM address: ram_exclude)
    add hl, bc                                    ; $5655
    ld a, [hl+]                                   ; $5656
    ldh [hKittHost_YesNoCursor_FFD2], a           ; $5657
    inc hl                                        ; $5659
    ld a, [hl+]                                   ; $565A
    ldh [hStamp_ObjSlideIn_FFD4], a               ; $565B
    ret                                           ; $565D



; ================================================================================================================
; ObjScript_02_565E_Scratch_ObjTick
; -- cross-references, generated from the code --
; Data: 4 bytes
; Shown on: mode $10 state $00, mode $10 state $01, mode $10 state $03
; Address taken by: Scratch_ObjTick
; ================================================================================================================
; C: named by the code of Scratch_ObjTick (02:5676); read in the runs by Object_RunAll, ObjCmd_Jump; first read on the
; screen Mode10_ScratchCard_State02 (trace/read_screens_kitty*.npz); kind OAM from the evidence of
; tools/kitty_layout_kinds.py
ObjScript_02_565E_Scratch_ObjTick::
    dw ObjCmd_Jump
    dw ObjScript_02_4110_Mode00_BootAndTitle_State00


; ================================================================================================================
; Scratch_ObjTick
; Waits for $D8E0 bit 0, then a $6C-frame countdown (02:567C).
; -- cross-references, generated from the code --
; Calls: Obj_SetCallback
; Reads: wObjResult
; Writes: hExchange_ObjFollowD9FD_FFD8
; Address taken by: Scratch_ObjCountdown
; Listed in: ObjScript_02_5691_Mode10_ScratchCard_State03
; ================================================================================================================
; C: waits for $D8E0 bit 0, then a $6C-frame countdown (02:567C); runs on its screen (10:02) in the core replays
; (trace/entry_modes_kitty.csv); code read
Scratch_ObjTick::
    ld a, [wObjResult]                            ; $5662
    bit 0, a                                      ; $5665
    jr nz, jr_002_566c                            ; $5667

    jp Scratch_ObjPlace                           ; $5669


jr_002_566c:
    ld a, $6c                                     ; $566C
    ldh [hExchange_ObjFollowD9FD_FFD8], a         ; $566E
    ld de, Scratch_ObjCountdown                   ; $5670
    call Obj_SetCallback                          ; $5673
    ld de, ObjScript_02_565E_Scratch_ObjTick      ; $5676
    jp Jump_000_2205                              ; $5679



; ================================================================================================================
; Scratch_ObjCountdown
; HFFD8 - 1; at 0 $D8E0 = 0 and back to 02:5662.
; -- cross-references, generated from the code --
; Calls: Obj_SetCallback
; Writes: wObjResult
; Takes the address of: hExchange_ObjFollowD9FD_FFD8
; Address taken by: Scratch_ObjTick
; ================================================================================================================
; C: hFFD8 - 1; at 0 $D8E0 = 0 and back to 02:5662; runs on its screen (10:02) in the core replays
; (trace/entry_modes_kitty.csv); code read
Scratch_ObjCountdown::
    ld hl, hExchange_ObjFollowD9FD_FFD8           ; $567C
    dec [hl]                                      ; $567F
    ret nz                                        ; $5680

    xor a                                         ; $5681
    ld [wObjResult], a                            ; $5682
    ld de, Scratch_ObjTick                        ; $5685
    call Obj_SetCallback                          ; $5688
    ld de, ObjScript_02_7FBA_Puzzle15_ObjWaitMove ; $568B
    jp Jump_000_2205                              ; $568E



; ================================================================================================================
; ObjScript_02_5691_Mode10_ScratchCard_State03
; -- cross-references, generated from the code --
; Data: 13 bytes
; Shown on: mode $10 state $00, mode $10 state $01, mode $10 state $03
; Address taken by: Mode10_State00, Mode10_State01
; Listed in: ObjScript_02_56A9_Mode10_ScratchCard_State02
; ================================================================================================================
; C: read in the runs by Object_CreateWithParam, Object_RunAll, ObjCmd_Jump; first read on the screen
; Mode10_ScratchCard_State03 (trace/read_screens_kitty*.npz); kind OAM from the evidence of
; tools/kitty_layout_kinds.py
ObjScript_02_5691_Mode10_ScratchCard_State03::
    dw ObjScript_02_7FBA_Puzzle15_ObjWaitMove
    dw Scratch_ObjTick
    dw Obj_ClearD8E0
    dw ObjCmd_SetD8
    db $78
    dw ObjCmd_Jump
    dw ObjScript_02_4110_Mode00_BootAndTitle_State00 + $40


; ================================================================================================================
; Scratch_ObjEndCountdown
; HFFD8 - 1; at 0 $D8E0 = 8.
; -- cross-references, generated from the code --
; Writes: wObjResult
; Takes the address of: hExchange_ObjFollowD9FD_FFD8
; Listed in: ObjScript_02_56A9_Mode10_ScratchCard_State02
; ================================================================================================================
; C: hFFD8 - 1; at 0 $D8E0 = 8; runs on its screen (10:03) in the core replays (trace/entry_modes_kitty.csv); code
; read
Scratch_ObjEndCountdown::
    ld hl, hExchange_ObjFollowD9FD_FFD8           ; $569E
    dec [hl]                                      ; $56A1
    ret nz                                        ; $56A2

    ld a, $08                                     ; $56A3
    ld [wObjResult], a                            ; $56A5
    ret                                           ; $56A8



; ================================================================================================================
; ObjScript_02_56A9_Mode10_ScratchCard_State02
; Scratch card objects. Records: + 0 {script $5697 (`ObjCmd_SetD8` $78, `ObjCmd_Jump` $4150), callback
; `Scratch_ObjEndCountdown`} and + $D {script $56AF, the same callback}, used by `Mode10_State03`'s code
; (07:61E4-6220); + $2D {script $56BC, `Obj_NullCallback`}, the extra object when the card holds prize 3
; (`Mode10_State00`, `Mode10_State01`). Scripts: from $56AD `Obj_ClearD8E0` (clears `wObjResult`), `ObjCmd_SetD8`
; $78, `ObjCmd_Jump` $415C; from $56BC a loop of two `ObjCmd_CopyAtLine20` ($34 bytes of $13:7C00, then of
; $13:7D40, to $9900, 8 frames each: a blinking strip of the map); from $56DC a loop of three copies of $1E0 bytes
; from WRAM ($C230, $C460, $C690) to $95D0, 8 frames each. (An object script is a list of words run by
; `Object_RunAll`: a word with bit 7 clear calls that command, bank 2 mapped, with its arguments after it; a word
; with bit 7 set waits that many frames showing the sprite layout of bank $03 in the next word. An object record
; is the script and the per-frame callback, 4 bytes, copied by `Object_CreateWithParam`.)
; -- cross-references, generated from the code --
; Data: 88 bytes
; Shown on: mode $10 state $00, mode $10 state $01, mode $10 state $03
; Address taken by: Mode10_State00, Mode10_State01, Mode10_State03
; Listed in: ObjScript_02_5702_Mode10_ScratchCard_State02
; ================================================================================================================
; C: read in the runs by ObjCmd_CopyAtLine20, Object_CreateWithParam, Object_RunAll; first read on the screen
; Mode10_ScratchCard_State02 (trace/read_screens_kitty*.npz); kind OAM from the evidence of
; tools/kitty_layout_kinds.py
ObjScript_02_56A9_Mode10_ScratchCard_State02::
    dw ObjScript_02_5691_Mode10_ScratchCard_State03 + $6
    dw Scratch_ObjEndCountdown
    dw Obj_ClearD8E0
    dw ObjCmd_SetD8
    db $78
    dw ObjCmd_Jump
    dw ObjScript_02_4110_Mode00_BootAndTitle_State00 + $4C
    dw ObjScript_02_56A9_Mode10_ScratchCard_State02 + $6
    dw Scratch_ObjEndCountdown
    dw Obj_ClearD8E0
    dw ObjCmd_CopyAtLine20
    db $08, $00, $00, $7c, $00, $99, $34, $00, $13
    dw ObjCmd_CopyAtLine20
    db $08, $00, $40, $7d, $00, $99, $34, $00, $13
    dw ObjCmd_Jump
    dw ObjScript_02_56A9_Mode10_ScratchCard_State02 + $13
    dw ObjScript_02_56A9_Mode10_ScratchCard_State02 + $13
    dw Obj_NullCallback
    dw Obj_NullCallback
    dw ObjCmd_CopyAtLine20
    db $08, $00, $30, $c2, $d0, $95, $e0, $01, $00
    dw ObjCmd_CopyAtLine20
    db $08, $00, $60, $c4, $d0, $95, $e0, $01, $00
    dw ObjCmd_CopyAtLine20
    db $08, $00, $90, $c6, $d0, $95, $e0, $01, $00
    dw ObjCmd_Jump
    dw ObjScript_02_56A9_Mode10_ScratchCard_State02 + $33


; ================================================================================================================
; ObjScript_02_56A9_Mode10_ScratchCard_State02_5701
; -- cross-references, generated from the code --
; Listed in: ObjScript_02_5702_Mode10_ScratchCard_State02
; ================================================================================================================
ObjScript_02_56A9_Mode10_ScratchCard_State02_5701:
    ret                                           ; $5701



; ================================================================================================================
; ObjScript_02_5702_Mode10_ScratchCard_State02
; -- cross-references, generated from the code --
; Data: 13 bytes
; Shown on: mode $10 state $00, mode $10 state $01
; Address taken by: Mode10_State00, Mode10_State01
; ================================================================================================================
; C: read in the runs by Object_CreateWithParam; first read on the screen Mode10_ScratchCard_State02
; (trace/read_screens_kitty*.npz)
ObjScript_02_5702_Mode10_ScratchCard_State02::
    dw ObjScript_02_56A9_Mode10_ScratchCard_State02 + $33
    dw ObjScript_02_56A9_Mode10_ScratchCard_State02_5701
    dw Obj_NullCallback
    db $c9, $00, $40, $08, $57, $b9, $7f



; ================================================================================================================
; KittHost_ObjBlink
; Blinks on hFF9D bit 3 ($C0 = hidden).
; -- cross-references, generated from the code --
; Reads: hExchange_ObjFollowD9FD_FFD8, hFrameCounter, wKeysNew
; Writes: hKittHost_YesNoCursor_FFD2
; Listed in: ObjScript_02_5726_Mode0E_KittGamesHost_State05
; ================================================================================================================
; C: blinks on hFF9D bit 3 ($C0 = hidden); runs on its screen (0E:05) in the core replays
; (trace/entry_modes_kitty.csv); code read
KittHost_ObjBlink::
    ldh a, [hFrameCounter]                        ; $570F
    and $08                                       ; $5711
    jr z, jr_002_5719                             ; $5713

    ld a, $c0                                     ; $5715
    jr jr_002_571b                                ; $5717

jr_002_5719:
    ldh a, [hExchange_ObjFollowD9FD_FFD8]         ; $5719

jr_002_571b:
    ldh [hKittHost_YesNoCursor_FFD2], a           ; $571B
    ld a, [wKeysNew]                              ; $571D
    and PADF_A | PADF_B                           ; $5720
    jp nz, Obj_End                                ; $5722

    ret                                           ; $5725



; ================================================================================================================
; ObjScript_02_5726_Mode0E_KittGamesHost_State05
; -- cross-references, generated from the code --
; Data: 10 bytes
; Shown on: mode $0E state $04, mode $0E state $0D, mode $0E state $15, mode $0E state $18, mode $0E state $1D
; Listed in: ObjScript_02_5736_Mode0E_KittGamesHost_State15
; ================================================================================================================
; C: read in the runs by Object_RunAll, ObjCmd_SetCallback, ObjCmd_Jump; first read on the screen
; Mode0E_KittGamesHost_State05 (trace/read_screens_kitty*.npz); kind OAM from the evidence of
; tools/kitty_layout_kinds.py
ObjScript_02_5726_Mode0E_KittGamesHost_State05::
    dw KittHost_ObjSaveD2
    dw ObjCmd_SetCallback
    dw KittHost_ObjBlink
    dw ObjCmd_Jump
    dw ObjScript_02_4008_Mode0F_FifteenPuzzle_State0A


; ================================================================================================================
; KittHost_ObjSaveD2
; HFFD8 = hFFD2 (script callback).
; -- cross-references, generated from the code --
; Reads: hKittHost_YesNoCursor_FFD2
; Writes: hExchange_ObjFollowD9FD_FFD8
; Listed in: ObjScript_02_5726_Mode0E_KittGamesHost_State05
; ================================================================================================================
; C: hFFD8 = hFFD2 (script callback)
KittHost_ObjSaveD2::
    ldh a, [hKittHost_YesNoCursor_FFD2]           ; $5730
    ldh [hExchange_ObjFollowD9FD_FFD8], a         ; $5732
    scf                                           ; $5734
    ret                                           ; $5735



; ================================================================================================================
; ObjScript_02_5736_Mode0E_KittGamesHost_State15
; -- cross-references, generated from the code --
; Data: 6 bytes
; Shown on: mode $0E state $04, mode $0E state $0D, mode $0E state $15, mode $0E state $18, mode $0E state $1D
; Address taken by: Mode0E_State04, Mode0E_State0D, Mode0E_State15, Mode0E_State18, Mode0E_State1D
; ================================================================================================================
; C: named by the code of Mode0E_State15, Mode0E_State1D (07:6AD6 07:6B94); read in the runs by
; Object_CreateWithParam; first read on the screen Mode0E_KittGamesHost_State05 (trace/read_screens_kitty*.npz)
ObjScript_02_5736_Mode0E_KittGamesHost_State15::
    dw ObjScript_02_5726_Mode0E_KittGamesHost_State05
    dw Obj_NullCallback
    dw Obj_NullCallback


; ================================================================================================================
; KittHost_ObjCountdown
; HFFD8 - 1; at 0 $D8E0 = 1 and the object ends.
; -- cross-references, generated from the code --
; Writes: wObjResult
; Takes the address of: hExchange_ObjFollowD9FD_FFD8
; Address taken by: Jump_002_57f2
; ================================================================================================================
; C: hFFD8 - 1; at 0 $D8E0 = 1 and the object ends
KittHost_ObjCountdown::
    ld hl, hExchange_ObjFollowD9FD_FFD8           ; $573C
    dec [hl]                                      ; $573F
    ret nz                                        ; $5740

    ld a, $01                                     ; $5741
    ld [wObjResult], a                            ; $5743
    jp Obj_End                                    ; $5746



; ================================================================================================================
; KittHost_YesNoCursor
; Menu cursor like PlayMenu_CursorUpdate (the yes / no choice of the Kitt games).
; -- cross-references, generated from the code --
; Calls: Obj_Sound
; Reads: hFrameCounter, hPlayMenu_CursorUpdate_FFD1, hPlayMenu_CursorUpdate_FFD3, wFadeRunning, wKeysNew,
;     wKeysNewRepeat, wMenu07_CursorUpdate_D8F4
; Writes: hKittHost_YesNoCursor_FFD2, hStamp_ObjSlideIn_FFD4, wMenu07_CursorUpdate_D8F4
; Takes the address of: wObjCmd_SetDC61
; Listed in: ObjScript_02_584A_KittHost_YesNoCursor
; ================================================================================================================
; C: menu cursor like PlayMenu_CursorUpdate (the yes / no choice of the Kitt games); runs on its screen (0E:13) in the
; core replays (trace/entry_modes_kitty.csv); code read
KittHost_YesNoCursor::
    ld a, [wFadeRunning]                          ; $5749
    and a                                         ; $574C
    jr nz, jr_002_577a                            ; $574D

    ; The D-pad through the item records as the menu cursors; A on yes, or A on no and B, end the choice.
    ld a, [wKeysNewRepeat]                        ; $574F
    ld de, $0002                                  ; $5752
    bit 5, a                                      ; $5755
    jr nz, jr_002_57a5                            ; $5757

    inc e                                         ; $5759
    bit 4, a                                      ; $575A
    jr nz, jr_002_57a5                            ; $575C

    inc e                                         ; $575E
    bit 6, a                                      ; $575F
    jr nz, jr_002_57a5                            ; $5761

    inc e                                         ; $5763
    bit 7, a                                      ; $5764
    jr nz, jr_002_57a5                            ; $5766

    inc e                                         ; $5768
    ld a, [wKeysNew]                              ; $5769
    bit PADB_A, a                                 ; $576C
    jp nz, Jump_002_57e4                          ; $576E

    inc e                                         ; $5771
    ld a, [wKeysNew]                              ; $5772
    bit PADB_B, a                                 ; $5775
    jp nz, Jump_002_57f2                          ; $5777

    ; No key: the cursor blinks (hidden 8 frames of 16).
jr_002_577a:
    ldh a, [hFrameCounter]                        ; $577A
    and $08                                       ; $577C
    jr z, jr_002_5785                             ; $577E

    ld a, $c0                                     ; $5780
    ldh [hKittHost_YesNoCursor_FFD2], a           ; $5782
    ret                                           ; $5784


jr_002_5785:
    ldh a, [hPlayMenu_CursorUpdate_FFD1]          ; $5785
    ld c, a                                       ; $5787
    ldh a, [hPlayMenu_CursorUpdate_FFD3]          ; $5788
    ld b, a                                       ; $578A
    ld a, [wMenu07_CursorUpdate_D8F4]             ; $578B
    ld l, a                                       ; $578E
    ld h, $00                                     ; $578F
    sla l                                         ; $5791
    rl h                                          ; $5793
    sla l                                         ; $5795
    rl h                                          ; $5797
    sla l                                         ; $5799
    rl h                                          ; $579B
    add hl, bc                                    ; $579D
    ld a, [hl+]                                   ; $579E
    ldh [hKittHost_YesNoCursor_FFD2], a           ; $579F
    ld a, [hl+]                                   ; $57A1
    ldh [hStamp_ObjSlideIn_FFD4], a               ; $57A2
    ret                                           ; $57A4


jr_002_57a5:
    ldh a, [hPlayMenu_CursorUpdate_FFD1]          ; $57A5
    ld c, a                                       ; $57A7
    ldh a, [hPlayMenu_CursorUpdate_FFD3]          ; $57A8
    ld b, a                                       ; $57AA
    ld a, [wMenu07_CursorUpdate_D8F4]             ; $57AB
    ld l, a                                       ; $57AE
    ld h, $00                                     ; $57AF
    sla l                                         ; $57B1
    rl h                                          ; $57B3
    sla l                                         ; $57B5
    rl h                                          ; $57B7
    sla l                                         ; $57B9
    rl h                                          ; $57BB
    add hl, bc                                    ; $57BD
    add hl, de                                    ; $57BE
    ld a, [hl]                                    ; $57BF
    cp $ff                                        ; $57C0
    jr z, jr_002_57e3                             ; $57C2

    ld [wMenu07_CursorUpdate_D8F4], a             ; $57C4
    ld l, a                                       ; $57C7
    ld h, $00                                     ; $57C8
    sla l                                         ; $57CA
    rl h                                          ; $57CC
    sla l                                         ; $57CE
    rl h                                          ; $57D0
    sla l                                         ; $57D2
    rl h                                          ; $57D4
    add hl, bc                                    ; $57D6
    ld a, [hl+]                                   ; $57D7
    ldh [hKittHost_YesNoCursor_FFD2], a           ; $57D8
    ld a, [hl+]                                   ; $57DA
    ldh [hStamp_ObjSlideIn_FFD4], a               ; $57DB
    ld hl, wObjCmd_SetDC61                        ; $57DD
    call Obj_Sound                                ; $57E0

jr_002_57e3:
    ret                                           ; $57E3



; ================================================================================================================
; Jump_002_57e4
; -- cross-references, generated from the code --
; Jumped to from: KittHost_YesNoCursor
; Calls: Obj_Sound
; Reads: wMenu07_CursorUpdate_D8F4
; Takes the address of: wObjCmd_SetDC63
; ================================================================================================================
Jump_002_57e4:
    ; A on yes: one sound; A on no, or B: another.
    ld a, [wMenu07_CursorUpdate_D8F4]             ; $57E4
    and a                                         ; $57E7
    jr nz, jr_002_57f2                            ; $57E8

    ld hl, wObjCmd_SetDC63                        ; $57EA
    call Obj_Sound                                ; $57ED
    jr jr_002_57f8                                ; $57F0


; ================================================================================================================
; Jump_002_57f2
; -- cross-references, generated from the code --
; Jumped to from: KittHost_YesNoCursor
; Calls: Call_000_2205, KittHost_ItemRecord, Obj_SetCallback, Obj_Sound
; Writes: hExchange_ObjFollowD9FD_FFD8, hKittHost_YesNoCursor_FFD2, hMenuMode, hStamp_ObjSlideIn_FFD4, wObjResult
; Takes the address of: wObjCmd_SetDC65
; ================================================================================================================
Jump_002_57f2:
jr_002_57f2:
    ld hl, wObjCmd_SetDC65                        ; $57F2
    call Obj_Sound                                ; $57F5

    ; The item's byte: its low nibble the answer into `hMenuMode`, its high nibble an object script; a 60-frame
    ; countdown; bit 2 of the choice flag.
jr_002_57f8:
    call KittHost_ItemRecord                      ; $57F8
    ld a, [hl]                                    ; $57FB
    cp $ff                                        ; $57FC
    ret z                                         ; $57FE

    and $0f                                       ; $57FF
    ldh [hMenuMode], a                            ; $5801
    ld a, [hl]                                    ; $5803
    swap a                                        ; $5804
    and $0f                                       ; $5806
    sla a                                         ; $5808
    ld c, a                                       ; $580A
    ld b, $00                                     ; $580B
    ld hl, ObjScript_02_584A_KittHost_YesNoCursor ; $580D
    add hl, bc                                    ; $5810
    ld a, [hl+]                                   ; $5811
    ld e, a                                       ; $5812
    ld d, [hl]                                    ; $5813
    call Call_000_2205                            ; $5814
    ld a, $3c                                     ; $5817
    ldh [hExchange_ObjFollowD9FD_FFD8], a         ; $5819
    ld de, KittHost_ObjCountdown                  ; $581B
    call Obj_SetCallback                          ; $581E
    ld a, $50                                     ; $5821
    ldh [hKittHost_YesNoCursor_FFD2], a           ; $5823
    ld a, $58                                     ; $5825
    ldh [hStamp_ObjSlideIn_FFD4], a               ; $5827
    ld a, $04                                     ; $5829
    ld [wObjResult], a                            ; $582B
    ret                                           ; $582E



; ================================================================================================================
; KittHost_ItemRecord
; The item record [$D8F4] of the table at hFFD1-hFFD3.
; -- cross-references, generated from the code --
; Called by: Jump_002_57f2
; Reads: hPlayMenu_CursorUpdate_FFD1, hPlayMenu_CursorUpdate_FFD3, wMenu07_CursorUpdate_D8F4
; ================================================================================================================
; C: the item record [$D8F4] of the table at hFFD1-hFFD3; runs on its screen (0E:13) in the core replays
; (trace/entry_modes_kitty.csv); code read
KittHost_ItemRecord::
    ; 8 bytes per item.
    ldh a, [hPlayMenu_CursorUpdate_FFD1]          ; $582F
    ld c, a                                       ; $5831
    ldh a, [hPlayMenu_CursorUpdate_FFD3]          ; $5832
    ld b, a                                       ; $5834
    ld a, [wMenu07_CursorUpdate_D8F4]             ; $5835
    ld l, a                                       ; $5838
    ld h, $00                                     ; $5839
    sla l                                         ; $583B
    rl h                                          ; $583D
    sla l                                         ; $583F
    rl h                                          ; $5841
    sla l                                         ; $5843
    rl h                                          ; $5845
    add hl, bc                                    ; $5847
    add hl, de                                    ; $5848
    ret                                           ; $5849



; ================================================================================================================
; ObjScript_02_584A_KittHost_YesNoCursor
; -- cross-references, generated from the code --
; Data: 250 bytes
; Shown on: mode $0E state $06, mode $0E state $09, mode $0E state $10, mode $0E state $12, mode $0E state $1F
; Address taken by: Jump_002_57f2, Mode0E_State06, Mode0E_State09, Mode0E_State10, Mode0E_State12, Mode0E_State1F
; ================================================================================================================
; C: named by the code of KittHost_YesNoCursor (02:580D); read in the runs by KittHost_YesNoCursor, Object_RunAll,
; Object_CreateWithParam; first read on the screen Mode0E_KittGamesHost_State13 (trace/read_screens_kitty*.npz); kind
; OAM from the evidence of tools/kitty_layout_kinds.py
ObjScript_02_584A_KittHost_YesNoCursor::
    dw ObjScript_02_4008_Mode0F_FifteenPuzzle_State0A + $20
    dw ObjScript_02_4008_Mode0F_FifteenPuzzle_State0A + $28
    dw ObjScript_02_4008_Mode0F_FifteenPuzzle_State0A + $30
    dw ObjScript_02_4008_Mode0F_FifteenPuzzle_State0A + $38
    dw ObjScript_02_4008_Mode0F_FifteenPuzzle_State0A + $40
    dw ObjScript_02_4008_Mode0F_FifteenPuzzle_State0A + $48
    dw ObjScript_02_4008_Mode0F_FifteenPuzzle_State0A + $50
    db $50, $58, $ff, $ff, $01, $01, $00, $11, $50, $68, $ff, $ff, $00, $00, $11, $11
    dw ObjCmd_SetFrac
    dw ObjScript_02_584A_KittHost_YesNoCursor + $E
    dw ObjCmd_SetDC63
    db $19, $00
    dw ObjCmd_SetDC65
    db $0d, $00
    dw ObjCmd_SetCallback
    dw KittHost_YesNoCursor
    dw ObjCmd_SetDC61
    db $01, $00
    dw ObjCmd_Jump
    dw ObjScript_02_4008_Mode0F_FifteenPuzzle_State0A + $58
    dw ObjScript_02_584A_KittHost_YesNoCursor + $1E
    dw Obj_NullCallback
    dw Obj_ClearD8E0
    db $50, $58, $ff, $ff, $01, $01, $50, $61, $50, $68, $ff, $ff, $00, $00, $61, $61
    dw ObjCmd_SetFrac
    dw ObjScript_02_584A_KittHost_YesNoCursor + $3C
    dw ObjCmd_SetDC63
    db $0d, $00
    dw ObjCmd_SetDC65
    db $19, $00
    dw ObjCmd_Jump
    dw ObjScript_02_584A_KittHost_YesNoCursor + $2A
    dw ObjScript_02_584A_KittHost_YesNoCursor + $4C
    dw Obj_NullCallback
    dw Obj_ClearD8E0
    db $50, $58, $ff, $ff, $02, $01, $20, $ff, $50, $60, $ff, $ff, $00, $02, $31, $ff
    db $50, $68, $ff, $ff, $01, $00, $42, $ff
    dw ObjCmd_SetFrac
    dw ObjScript_02_584A_KittHost_YesNoCursor + $62
    dw ObjCmd_SetDC63
    db $19, $00
    dw ObjCmd_SetDC65
    db $19, $00
    dw ObjCmd_Jump
    dw ObjScript_02_584A_KittHost_YesNoCursor + $2A
    dw ObjScript_02_584A_KittHost_YesNoCursor + $7A
    dw Obj_NullCallback
    dw Obj_ClearD8E0
    db $50, $58, $ff, $ff, $01, $01, $20, $ff, $50, $68, $ff, $ff, $00, $00, $42, $ff
    dw ObjCmd_SetFrac
    dw ObjScript_02_584A_KittHost_YesNoCursor + $90
    dw ObjCmd_SetDC63
    db $19, $00
    dw ObjCmd_SetDC65
    db $19, $00
    dw ObjCmd_Jump
    dw ObjScript_02_584A_KittHost_YesNoCursor + $2A
    dw ObjScript_02_584A_KittHost_YesNoCursor + $A0
    dw Obj_NullCallback
    db $b2, $4d, $50, $58, $ff, $ff, $01, $01, $20, $ff, $50, $68, $ff, $ff, $00, $00
    db $31, $ff
    dw ObjCmd_SetFrac
    dw ObjScript_02_584A_KittHost_YesNoCursor + $B6
    dw ObjCmd_SetDC63
    db $19, $00
    dw ObjCmd_SetDC65
    db $19, $00
    dw ObjCmd_Jump
    dw ObjScript_02_584A_KittHost_YesNoCursor + $2A
    dw ObjScript_02_584A_KittHost_YesNoCursor + $C6
    dw Obj_NullCallback
    db $b2, $4d, $50, $58, $ff, $ff, $ff, $ff, $20, $ff
    dw ObjCmd_SetFrac
    dw ObjScript_02_584A_KittHost_YesNoCursor + $DC
    dw ObjCmd_SetDC63
    db $19, $00
    dw ObjCmd_SetDC65
    db $19, $00
    dw ObjCmd_Jump
    dw ObjScript_02_584A_KittHost_YesNoCursor + $2A
    dw ObjScript_02_584A_KittHost_YesNoCursor + $E4
    dw Obj_NullCallback
    db $b2, $4d


; ================================================================================================================
; KittHost_ObjEndOnD8E0Bit2
; Ends when $D8E0 bit 2 is set.
; -- cross-references, generated from the code --
; Reads: wObjResult
; Listed in: ObjScript_02_594D_Mode0E_KittGamesHost_State13
; ================================================================================================================
; C: ends when $D8E0 bit 2 is set
KittHost_ObjEndOnD8E0Bit2::
    ld a, [wObjResult]                            ; $5944
    bit 2, a                                      ; $5947
    jp nz, Obj_End                                ; $5949

    ret                                           ; $594C



; ================================================================================================================
; ObjScript_02_594D_Mode0E_KittGamesHost_State13
; -- cross-references, generated from the code --
; Data: 36 bytes
; Shown on: mode $0E state $06, mode $0E state $09, mode $0E state $10, mode $0E state $12, mode $0E state $1F
; Address taken by: Mode0E_State06, Mode0E_State09, Mode0E_State10, Mode0E_State12, Mode0E_State1F
; ================================================================================================================
; C: read in the runs by Object_CreateWithParam; first read on the screen Mode0E_KittGamesHost_State13
; (trace/read_screens_kitty*.npz); kind OAM from the evidence of tools/kitty_layout_kinds.py
ObjScript_02_594D_Mode0E_KittGamesHost_State13::
    dw ObjScript_02_4008_Mode0F_FifteenPuzzle_State0A + $8
    dw KittHost_ObjEndOnD8E0Bit2
    dw Obj_NullCallback
    dw ObjScript_02_4008_Mode0F_FifteenPuzzle_State0A + $18
    dw KittHost_ObjEndOnD8E0Bit2
    dw Obj_NullCallback
    dw ObjScript_02_4008_Mode0F_FifteenPuzzle_State0A + $10
    db $44, $59
    dw Obj_NullCallback
    dw ObjScript_02_4008_Mode0F_FifteenPuzzle_State0A + $60
    db $44, $59
    dw Obj_NullCallback
    dw ObjScript_02_4008_Mode0F_FifteenPuzzle_State0A + $68
    db $44, $59
    dw Obj_NullCallback
    dw ObjScript_02_4008_Mode0F_FifteenPuzzle_State0A + $70
    db $44, $59, $b9, $7f


; ================================================================================================================
; KittHost_ObjShowKitts
; Sound $05, then Kitts_DrawAt9420Vram (script callback).
; -- cross-references, generated from the code --
; Calls: Far_Call
; Writes: wSndSfx1
; Listed in: ObjScript_02_598B_Mode0E_KittGamesHost_State08
; ================================================================================================================
; C: sound $05, then Kitts_DrawAt9420Vram (script callback); runs on its screen (0E:08 0E:14) in the core replays
; (trace/entry_modes_kitty.csv); code read
KittHost_ObjShowKitts::
    push hl                                       ; $5971
    push af                                       ; $5972
    ld a, SFX1_05                                 ; $5973
    ld [wSndSfx1], a                              ; $5975
    pop af                                        ; $5978
    ld b, BANK(Kitts_DrawAt9420Vram)              ; $5979
    ld hl, Kitts_DrawAt9420Vram                   ; $597B
    call Far_Call                                 ; $597E
    pop hl                                        ; $5981
    scf                                           ; $5982
    ret                                           ; $5983



; ================================================================================================================
; Obj_SetD8E0One_B
; $D8E0 = 1 (script callback).
; -- cross-references, generated from the code --
; Writes: wObjResult
; Listed in: ObjScript_02_598B_Mode0E_KittGamesHost_State08
; ================================================================================================================
; C: $D8E0 = 1 (script callback)
Obj_SetD8E0One_B::
    ld a, $01                                     ; $5984
    ld [wObjResult], a                            ; $5986
    scf                                           ; $5989
    ret                                           ; $598A



; ================================================================================================================
; ObjScript_02_598B_Mode0E_KittGamesHost_State08
; -- cross-references, generated from the code --
; Data: 358 bytes
; Shown on: mode $04 state $00, mode $0E state $07 (15 puzzle: 25 Kitts a play - play?), mode $0E state $0E, mode
;     $0E state $13 (Scratch card: 10 Kitts a card - try?), mode $0E state $19
; Address taken by: KittHost_PayPuzzle, KittHost_PayScratch, Mode04_State00, Mode0E_State0E, Mode0E_State19
; ================================================================================================================
; C: read in the runs by ObjCmd_CopyAtLine20, Object_RunAll, PlayMenu_CursorUpdate; first read on the screen
; Mode0E_KittGamesHost_State08 (trace/read_screens_kitty*.npz); kind OAM from the evidence of
; tools/kitty_layout_kinds.py
ObjScript_02_598B_Mode0E_KittGamesHost_State08::
    dw ObjCmd_CopyAtLine20
    db $20, $00, $60, $6f, $60, $99, $e0, $00, $1b, $01, $80
    dw OamList_03_4118_Mode0E_KittGamesHost_State13 + $504
    dw ObjCmd_CopyAtLine20
    db $20, $00, $00, $72, $60, $99, $e0, $00, $1b
    dw ObjCmd_CopyAtLine20
    db $20, $00, $e0, $72, $60, $99, $e0, $00, $1b
    dw KittHost_ObjShowKitts
    dw ObjCmd_CopyAtLine20
    db $20, $00, $c0, $73, $60, $99, $e0, $00, $1b, $01, $80, $00, $00
    dw ObjCmd_CopyAtLine20
    db $20, $00, $60, $6f, $60, $99, $e0, $00, $1b
    dw Obj_SetD8E0One_B
    dw ObjCmd_End
    dw ObjScript_02_598B_Mode0E_KittGamesHost_State08
    dw Obj_NullCallback
    dw Obj_ClearD8E0
    dw ObjCmd_CopyAtLine20
    db $20, $00, $60, $6f, $60, $99, $e0, $00, $1b, $01, $80
    dw OamList_03_4118_Mode0E_KittGamesHost_State13 + $504
    dw ObjCmd_CopyAtLine20
    db $20, $00, $c0, $73, $60, $99, $e0, $00, $1b
    dw ObjCmd_CopyAtLine20
    db $20, $00, $e0, $72, $60, $99, $e0, $00, $1b
    dw KittHost_ObjShowKitts
    dw ObjCmd_CopyAtLine20
    db $20, $00, $00, $72, $60, $99, $e0, $00, $1b, $01, $80, $00, $00
    dw ObjCmd_CopyAtLine20
    db $20, $00, $60, $6f, $60, $99, $e0, $00, $1b
    dw Obj_SetD8E0One_B
    dw ObjCmd_End
    dw ObjScript_02_598B_Mode0E_KittGamesHost_State08 + $4B
    dw Obj_NullCallback
    dw Obj_ClearD8E0
    dw ObjCmd_CopyAtLine20
    db $20, $00, $60, $77, $60, $99, $e0, $00, $1b, $01, $80
    dw OamList_03_4118_Mode0E_KittGamesHost_State13 + $504
    dw ObjCmd_CopyAtLine20
    db $20, $00, $00, $7a, $60, $99, $e0, $00, $1b
    dw ObjCmd_CopyAtLine20
    db $20, $00, $e0, $7a, $60, $99, $e0, $00, $1b
    dw KittHost_ObjShowKitts
    dw ObjCmd_CopyAtLine20
    db $20, $00, $c0, $7b, $60, $99, $e0, $00, $1b, $01, $80, $00, $00
    dw ObjCmd_CopyAtLine20
    db $20, $00, $60, $77, $60, $99, $e0, $00, $1b
    dw Obj_SetD8E0One_B
    dw ObjCmd_End
    dw ObjScript_02_598B_Mode0E_KittGamesHost_State08 + $96
    dw Obj_NullCallback
    dw Obj_ClearD8E0
    dw ObjCmd_CopyAtLine20
    db $20, $00, $60, $77, $60, $99, $e0, $00, $1b, $01, $80
    dw OamList_03_4118_Mode0E_KittGamesHost_State13 + $504
    dw ObjCmd_CopyAtLine20
    db $20, $00, $c0, $7b, $60, $99, $e0, $00, $1b
    dw ObjCmd_CopyAtLine20
    db $20, $00, $e0, $7a, $60, $99, $e0, $00, $1b
    dw KittHost_ObjShowKitts
    dw ObjCmd_CopyAtLine20
    db $20, $00, $00, $7a, $60, $99, $e0, $00, $1b, $01, $80, $00, $00
    dw ObjCmd_CopyAtLine20
    db $20, $00, $60, $77, $60, $99, $e0, $00, $1b
    dw Obj_SetD8E0One_B
    dw ObjCmd_End
    dw ObjScript_02_598B_Mode0E_KittGamesHost_State08 + $E1
    dw Obj_NullCallback
    dw Obj_ClearD8E0
    db $0c, $14, $ff, $ff, $03, $01, $0e, $01, $0c, $34, $ff, $ff, $00, $02, $0e, $00
    db $0c, $54, $ff, $ff, $01, $03, $12, $00, $0c, $74, $ff, $ff, $02, $00, $11, $00
    dw ObjCmd_SetDC61
    db $16, $00
    dw ObjCmd_SetDC63
    db $05, $00
    dw ObjCmd_SetPos
    db $62, $23
    dw ObjCmd_SetFrac
    dw ObjScript_02_598B_Mode0E_KittGamesHost_State08 + $12C
    dw ObjCmd_Jump
    dw ObjScript_02_43C4_Mode04_PlayMenu_State01 + $130
    dw ObjScript_02_598B_Mode0E_KittGamesHost_State08 + $14C
    dw PlayMenu_CursorUpdate
    dw Obj_ClearD8E0


; ================================================================================================================
; PlayMenu_ObjFollowItem
; Restarts the object script 02:5AFF when $D8F4 changes; runs in the Play menu (mode $04).
; -- cross-references, generated from the code --
; Reads: wMenu07_CursorUpdate_D8F4
; Takes the address of: hExchange_ObjFollowD9FD_FFD8
; Listed in: ObjScript_02_5B35_PlayMenu_ObjItemRecord
; ================================================================================================================
; C: restarts the object script 02:5AFF when $D8F4 changes; runs in the Play menu (mode $04)
PlayMenu_ObjFollowItem::
    ld hl, hExchange_ObjFollowD9FD_FFD8           ; $5AF1
    ld a, [wMenu07_CursorUpdate_D8F4]             ; $5AF4
    cp [hl]                                       ; $5AF7
    ld de, ObjScript_02_5AFF_PlayMenu_ObjFollowItem; $5AF8
    jp nz, Jump_000_2205                          ; $5AFB

    ret                                           ; $5AFE



; ================================================================================================================
; ObjScript_02_5AFF_PlayMenu_ObjFollowItem
; -- cross-references, generated from the code --
; Data: 14 bytes
; Shown on: mode $00 state $07, mode $04 state $00
; Address taken by: PlayMenu_ObjFollowItem
; Listed in: ObjScript_02_5B35_PlayMenu_ObjItemRecord
; ================================================================================================================
; C: named by the code of PlayMenu_ObjFollowItem (02:5AF8); read in the runs by ObjCmd_JumpByByte, Object_RunAll;
; first read on the screen Mode04_PlayMenu_State01 (trace/read_screens_kitty*.npz); kind OAM from the evidence of
; tools/kitty_layout_kinds.py
ObjScript_02_5AFF_PlayMenu_ObjFollowItem::
    dw PlayMenu_ObjItemRecord
    dw ObjCmd_JumpByByte
    db $f4, $d8
    dw ObjScript_02_43C4_Mode04_PlayMenu_State01 + $C4
    dw ObjScript_02_43C4_Mode04_PlayMenu_State01 + $E8
    dw ObjScript_02_43C4_Mode04_PlayMenu_State01 + $A0
    dw ObjScript_02_43C4_Mode04_PlayMenu_State01 + $10C


; ================================================================================================================
; PlayMenu_ObjItemRecord
; HFFD8 = $D8F4, the position from the 4-byte record of that item (02:5B35) and its $240-byte BG map from bank $1A
; into $9800 (the Play menu picture of the item); runs in the Play menu (mode $04).
; -- cross-references, generated from the code --
; Calls: Vram_CopyHBlankFar
; Reads: wMenu07_CursorUpdate_D8F4
; Writes: hExchange_ObjFollowD9FD_FFD8, hKittHost_YesNoCursor_FFD2, hStamp_ObjSlideIn_FFD4
; Listed in: ObjScript_02_5AFF_PlayMenu_ObjFollowItem
; ================================================================================================================
; C: hFFD8 = $D8F4, the position from the 4-byte record of that item (02:5B35) and its $240-byte BG map from bank $1A
; into $9800 (the Play menu picture of the item); runs in the Play menu (mode $04)
PlayMenu_ObjItemRecord::
    ; 4 bytes per item: X, Y, map.
    push hl                                       ; $5B0D
    ld a, [wMenu07_CursorUpdate_D8F4]             ; $5B0E
    ldh [hExchange_ObjFollowD9FD_FFD8], a         ; $5B11
    sla a                                         ; $5B13
    sla a                                         ; $5B15
    ld c, a                                       ; $5B17
    ld b, $00                                     ; $5B18
    ld hl, ObjScript_02_5B35_PlayMenu_ObjItemRecord; $5B1A
    add hl, bc                                    ; $5B1D
    ld a, [hl+]                                   ; $5B1E
    ldh [hKittHost_YesNoCursor_FFD2], a           ; $5B1F

    ; The picture of the item.
    ld a, [hl+]                                   ; $5B21
    ldh [hStamp_ObjSlideIn_FFD4], a               ; $5B22
    ld a, [hl+]                                   ; $5B24
    ld e, a                                       ; $5B25
    ld d, [hl]                                    ; $5B26
    ld hl, $9800                                  ; $5B27
    ld bc, $0240                                  ; $5B2A
    ld a, $1a                                     ; $5B2D
    call Vram_CopyHBlankFar                       ; $5B2F
    pop hl                                        ; $5B32
    scf                                           ; $5B33
    ret                                           ; $5B34



; ================================================================================================================
; ObjScript_02_5B35_PlayMenu_ObjItemRecord
; -- cross-references, generated from the code --
; Data: 28 bytes
; Shown on: mode $00 state $07, mode $04 state $00
; Address taken by: Mode00_State07, Mode04_State00, PlayMenu_ObjItemRecord
; ================================================================================================================
; C: named by the code of PlayMenu_ObjItemRecord (02:5B1A); read in the runs by PlayMenu_ObjItemRecord,
; Object_CreateWithParam; first read on the screen Mode04_PlayMenu_State01 (trace/read_screens_kitty*.npz)
ObjScript_02_5B35_PlayMenu_ObjItemRecord::
    db $38, $18
    dw Map_1A_7000_Mode04_PlayMenu_State00
    db $2c, $38, $00, $74, $34, $58
    dw Map_1A_7800_Mode04_PlayMenu_State01
    db $38, $78
    dw Map_1A_7C00_Mode04_PlayMenu_State01
    dw ObjScript_02_5AFF_PlayMenu_ObjFollowItem
    dw PlayMenu_ObjFollowItem
    dw Obj_NullCallback
    dw ObjScript_02_4110_Mode00_BootAndTitle_State00 + $190
    dw Obj_NullCallback
    dw Obj_NullCallback


; ================================================================================================================
; Title_ObjKeys
; A or Start ($D8D9 & 9): sound $03 and the next step of the title.
; -- cross-references, generated from the code --
; Reads: wKeysNew
; Writes: wSndSfx1
; Listed in: ObjScript_02_5B83_Mode00_BootAndTitle_State00
; ================================================================================================================
; C: A or Start ($D8D9 & 9): sound $03 and the next step of the title; runs on its screen (00:05 00:08) in the core
; replays (trace/entry_modes_kitty.csv); code read
Title_ObjKeys::
    ld a, [wKeysNew]                              ; $5B51
    and PADF_A | PADF_START                       ; $5B54
    jp z, Jump_002_5b66                           ; $5B56

    push af                                       ; $5B59
    ld a, SFX1_03                                 ; $5B5A
    ld [wSndSfx1], a                              ; $5B5C
    pop af                                        ; $5B5F
    ld de, ObjScript_02_5B67_Title_ObjKeys        ; $5B60
    jp Jump_000_2205                              ; $5B63



; ================================================================================================================
; Jump_002_5b66
; -- cross-references, generated from the code --
; Jumped to from: Title_ObjKeys
; ================================================================================================================
Jump_002_5b66:
    ret                                           ; $5B66



; ================================================================================================================
; ObjScript_02_5B67_Title_ObjKeys
; -- cross-references, generated from the code --
; Data: 16 bytes
; Shown on: mode $00 state $07
; Address taken by: Title_ObjKeys
; ================================================================================================================
; C: named by the code of Title_ObjKeys (02:5B60); read in the runs by Object_RunAll, ObjCmd_SetCallback; first read
; on the screen Mode00_BootAndTitle_State08 (trace/read_screens_kitty*.npz); kind OAM from the evidence of
; tools/kitty_layout_kinds.py
ObjScript_02_5B67_Title_ObjKeys::
    dw ObjCmd_SetCallback
    dw Obj_NullCallback
    db $02, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $754
    db $30, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $758
    dw Obj_SetD8E0Four_C
    dw ObjCmd_Halt


; ================================================================================================================
; Obj_SetD8E0Four_C
; $D8E0 = 4 (script callback).
; -- cross-references, generated from the code --
; Writes: wObjResult
; Listed in: ObjScript_02_5B67_Title_ObjKeys
; ================================================================================================================
; C: $D8E0 = 4 (script callback)
Obj_SetD8E0Four_C::
    ld a, $04                                     ; $5B77
    ld [wObjResult], a                            ; $5B79
    scf                                           ; $5B7C
    ret                                           ; $5B7D



; ================================================================================================================
; Obj_ClearD8E0_B
; Object helper: clears $D8E0 (a second copy).
; -- cross-references, generated from the code --
; Writes: wObjResult
; Listed in: ObjScript_02_5B83_Mode00_BootAndTitle_State00
; ================================================================================================================
; C: $D8E0 = 0
Obj_ClearD8E0_B::
    xor a                                         ; $5B7E
    ld [wObjResult], a                            ; $5B7F
    ret                                           ; $5B82



; ================================================================================================================
; ObjScript_02_5B83_Mode00_BootAndTitle_State00
; -- cross-references, generated from the code --
; Data: 86 bytes
; Shown on: mode $00 state $07
; Address taken by: Mode00_State07
; ================================================================================================================
; C: read in the runs by Object_CreateWithParam, Object_RunAll, ObjCmd_Jump; first read on the screen
; Mode00_BootAndTitle_State00 (trace/read_screens_kitty*.npz); kind OAM from the evidence of
; tools/kitty_layout_kinds.py
ObjScript_02_5B83_Mode00_BootAndTitle_State00::
    dw ObjScript_02_4110_Mode00_BootAndTitle_State00 + $17C
    dw Title_ObjKeys
    dw Obj_ClearD8E0_B
    dw ObjCmd_Jump
    dw ObjScript_02_4110_Mode00_BootAndTitle_State00 + $104
    dw ObjScript_02_5B83_Mode00_BootAndTitle_State00 + $6
    dw Obj_NullCallback
    dw Obj_NullCallback
    dw ObjCmd_Jump
    dw ObjScript_02_4110_Mode00_BootAndTitle_State00 + $110
    dw ObjScript_02_5B83_Mode00_BootAndTitle_State00 + $10
    dw Obj_NullCallback
    dw Obj_NullCallback
    dw ObjCmd_Jump
    dw ObjScript_02_4110_Mode00_BootAndTitle_State00 + $120
    dw ObjScript_02_5B83_Mode00_BootAndTitle_State00 + $1A
    dw Obj_NullCallback
    dw Obj_NullCallback
    dw ObjCmd_Jump
    dw ObjScript_02_4110_Mode00_BootAndTitle_State00 + $130
    dw ObjScript_02_5B83_Mode00_BootAndTitle_State00 + $24
    dw Obj_NullCallback
    dw Obj_NullCallback
    dw ObjCmd_Jump
    dw ObjScript_02_4110_Mode00_BootAndTitle_State00 + $140
    dw ObjScript_02_5B83_Mode00_BootAndTitle_State00 + $2E
    dw Obj_NullCallback
    dw Obj_NullCallback
    dw ObjCmd_Jump
    dw ObjScript_02_4110_Mode00_BootAndTitle_State00 + $14C
    dw ObjScript_02_5B83_Mode00_BootAndTitle_State00 + $38
    dw Obj_NullCallback
    dw Obj_NullCallback
    dw ObjCmd_Jump
    dw ObjScript_02_4110_Mode00_BootAndTitle_State00 + $15C
    dw ObjScript_02_5B83_Mode00_BootAndTitle_State00 + $42
    dw Obj_NullCallback
    dw Obj_NullCallback
    dw ObjCmd_Jump
    dw ObjScript_02_4110_Mode00_BootAndTitle_State00 + $16C
    dw ObjScript_02_5B83_Mode00_BootAndTitle_State00 + $4C
    dw Obj_NullCallback
    dw Obj_NullCallback


; ================================================================================================================
; Menu_ObjSkipIfSameItem
; Skips two script bytes when $D8F4 equals hFFD8; runs on the title and the main menu.
; -- cross-references, generated from the code --
; Reads: hExchange_ObjFollowD9FD_FFD8, wMenu07_CursorUpdate_D8F4
; Listed in: ObjScript_02_5C2A_MainMenu_ObjTick
; ================================================================================================================
; C: skips two script bytes when $D8F4 equals hFFD8; code read; runs on the title and the main menu
Menu_ObjSkipIfSameItem::
    ldh a, [hExchange_ObjFollowD9FD_FFD8]         ; $5BD9
    ld c, a                                       ; $5BDB
    ld a, [wMenu07_CursorUpdate_D8F4]             ; $5BDC
    cp c                                          ; $5BDF
    jr nz, jr_002_5be6                            ; $5BE0

    ; The same item: past the address.
    inc hl                                        ; $5BE2
    inc hl                                        ; $5BE3
    scf                                           ; $5BE4
    ret                                           ; $5BE5


    ; Another one: the script jumps there.
jr_002_5be6:
    ld a, [hl+]                                   ; $5BE6
    ld c, a                                       ; $5BE7
    ld a, [hl]                                    ; $5BE8
    ld l, c                                       ; $5BE9
    ld h, a                                       ; $5BEA
    scf                                           ; $5BEB
    ret                                           ; $5BEC



; ================================================================================================================
; Menu_EndOnStart
; Ends the object on Start ($D8D9 bit 3) unless $D8D4 is set.
; -- cross-references, generated from the code --
; Called by: MainMenu_CursorTick, MainMenu_ObjTick, MainMenu_ObjTickB
; Reads: wFadeRunning, wKeysNew
; Listed in: ObjScript_02_5C2A_MainMenu_ObjTick
; ================================================================================================================
; C: ends the object on Start ($D8D9 bit 3) unless $D8D4 is set
Menu_EndOnStart::
    ld a, [wFadeRunning]                          ; $5BED
    and a                                         ; $5BF0
    jr nz, jr_002_5bfd                            ; $5BF1

    ld a, [wKeysNew]                              ; $5BF3
    bit PADB_START, a                             ; $5BF6
    jr z, jr_002_5bfd                             ; $5BF8

    jp Obj_End                                    ; $5BFA


jr_002_5bfd:
    ret                                           ; $5BFD



; ================================================================================================================
; Menu_EndOnB
; Ends the object on B ($D8D9 bit 1) unless $D8D4 is set.
; -- cross-references, generated from the code --
; Called by: MainMenu_CursorTickB
; Reads: wFadeRunning, wKeysNew
; ================================================================================================================
; C: ends the object on B ($D8D9 bit 1) unless $D8D4 is set
Menu_EndOnB::
    ld a, [wFadeRunning]                          ; $5BFE
    and a                                         ; $5C01
    jr nz, jr_002_5c0e                            ; $5C02

    ld a, [wKeysNew]                              ; $5C04
    bit PADB_B, a                                 ; $5C07
    jr z, jr_002_5c0e                             ; $5C09

    jp Obj_End                                    ; $5C0B


jr_002_5c0e:
    ret                                           ; $5C0E



; ================================================================================================================
; MainMenu_ObjTick
; Menu_EndOnStart, then follows the selected item.
; -- cross-references, generated from the code --
; Calls: Menu_EndOnStart
; Reads: hExchange_ObjFollowD9FD_FFD8, wMenu07_CursorUpdate_D8F4
; Listed in: ObjScript_02_5C2A_MainMenu_ObjTick
; ================================================================================================================
; C: Menu_EndOnStart, then follows the selected item; runs on its screen (01:02) in the core replays
; (trace/entry_modes_kitty.csv); code read
MainMenu_ObjTick::
    ; Another item than the last time?
    call Menu_EndOnStart                          ; $5C0F
    ldh a, [hExchange_ObjFollowD9FD_FFD8]         ; $5C12
    ld c, a                                       ; $5C14
    ld a, [wMenu07_CursorUpdate_D8F4]             ; $5C15
    cp c                                          ; $5C18
    jr nz, jr_002_5c29                            ; $5C19

    ; Yes: the script of this item.
    sla c                                         ; $5C1B
    ld b, $00                                     ; $5C1D
    ld hl, ObjScript_02_5C2A_MainMenu_ObjTick     ; $5C1F
    add hl, bc                                    ; $5C22
    ld a, [hl+]                                   ; $5C23
    ld e, a                                       ; $5C24
    ld d, [hl]                                    ; $5C25
    jp Jump_000_2205                              ; $5C26


jr_002_5c29:
    ret                                           ; $5C29



; ================================================================================================================
; ObjScript_02_5C2A_MainMenu_ObjTick
; -- cross-references, generated from the code --
; Data: 137 bytes
; Shown on: mode $01 state $00, mode $01 state $01
; Address taken by: MainMenu_ObjTick, Mode01_State00, Mode01_State01
; ================================================================================================================
; C: named by the code of MainMenu_ObjTick (02:5C1F); read in the runs by Object_RunAll, Object_CreateWithParam,
; ObjCmd_SetCallback; first read on the screen Mode01_MainMenu_State02 (trace/read_screens_kitty*.npz); kind OAM from
; the evidence of tools/kitty_layout_kinds.py
ObjScript_02_5C2A_MainMenu_ObjTick::
    dw ObjScript_02_5C2A_MainMenu_ObjTick + $11
    dw ObjScript_02_5C2A_MainMenu_ObjTick + $3E
    dw ObjScript_02_5C2A_MainMenu_ObjTick + $6B
    dw ObjCmd_SetD8
    db $00
    dw ObjCmd_SetCallback
    dw MainMenu_ObjTick
    dw ObjCmd_Jump
    dw ObjScript_02_4110_Mode00_BootAndTitle_State00 + $1C8
    dw ObjCmd_SetCallback
    dw Menu_EndOnStart
    db $08, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $790
    db $28, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $778
    db $08, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $790
    db $08, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $7A8
    dw Menu_ObjSkipIfSameItem
    dw ObjScript_02_5C2A_MainMenu_ObjTick + $6
    dw ObjCmd_Jump
    dw ObjScript_02_5C2A_MainMenu_ObjTick + $15
    dw ObjScript_02_5C2A_MainMenu_ObjTick + $6
    dw Obj_NullCallback
    dw Obj_NullCallback
    dw ObjCmd_SetD8
    db $01
    dw ObjCmd_SetCallback
    dw MainMenu_ObjTick
    dw ObjCmd_Jump
    dw ObjScript_02_42F4_Mode01_MainMenu_State02
    dw ObjCmd_SetCallback
    dw Menu_EndOnStart
    db $08, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $7E0
    db $28, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $7C0
    db $08, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $7E0
    db $08, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $7F8
    dw Menu_ObjSkipIfSameItem
    dw ObjScript_02_5C2A_MainMenu_ObjTick + $33
    dw ObjCmd_Jump
    dw ObjScript_02_5C2A_MainMenu_ObjTick + $42
    dw ObjScript_02_5C2A_MainMenu_ObjTick + $33
    dw Obj_NullCallback
    dw Obj_NullCallback
    dw ObjCmd_SetD8
    db $02
    dw ObjCmd_SetCallback
    dw MainMenu_ObjTick
    dw ObjCmd_Jump
    dw ObjScript_02_4310_Mode01_MainMenu_State05
    dw ObjCmd_SetCallback
    dw Menu_EndOnStart
    db $18, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $810
    db $18, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $828
    db $18, $80
    dw OamList_03_48E0_Mode12_SlideShow_State01 + $840
    dw Menu_ObjSkipIfSameItem
    dw ObjScript_02_5C2A_MainMenu_ObjTick + $60
    dw ObjCmd_Jump
    dw ObjScript_02_5C2A_MainMenu_ObjTick + $6F
    dw ObjScript_02_5C2A_MainMenu_ObjTick + $60
    dw Obj_NullCallback
    dw Obj_NullCallback


; ================================================================================================================
; MainMenu_ObjTickB
; Menu_EndOnStart, then follows the selected item.
; -- cross-references, generated from the code --
; Calls: Menu_EndOnStart
; Reads: hExchange_ObjFollowD9FD_FFD8, wMenu07_CursorUpdate_D8F4
; Listed in: ObjScript_02_5CCE_MainMenu_ObjTickB
; ================================================================================================================
; C: Menu_EndOnStart, then follows the selected item; runs on its screen (01:02) in the core replays
; (trace/entry_modes_kitty.csv); code read
MainMenu_ObjTickB::
    ; Another item than the last time?
    call Menu_EndOnStart                          ; $5CB3
    ld a, [wMenu07_CursorUpdate_D8F4]             ; $5CB6
    ld c, a                                       ; $5CB9
    ldh a, [hExchange_ObjFollowD9FD_FFD8]         ; $5CBA
    cp c                                          ; $5CBC
    jr z, jr_002_5ccd                             ; $5CBD

    ; Yes: the script of this item.
    sla c                                         ; $5CBF
    ld b, $00                                     ; $5CC1
    ld hl, ObjScript_02_5CCE_MainMenu_ObjTickB    ; $5CC3
    add hl, bc                                    ; $5CC6
    ld a, [hl+]                                   ; $5CC7
    ld e, a                                       ; $5CC8
    ld d, [hl]                                    ; $5CC9
    jp Jump_000_2205                              ; $5CCA


jr_002_5ccd:
    ret                                           ; $5CCD



; ================================================================================================================
; ObjScript_02_5CCE_MainMenu_ObjTickB
; -- cross-references, generated from the code --
; Data: 165 bytes
; Shown on: mode $01 state $00, mode $01 state $01
; Address taken by: MainMenu_ObjTickB, Mode01_State00, Mode01_State01
; ================================================================================================================
; C: named by the code of MainMenu_ObjTickB (02:5CC3); read in the runs by ObjCmd_CopyAtLine20, Object_RunAll,
; MainMenu_ObjTickB; first read on the screen Mode01_MainMenu_State02 (trace/read_screens_kitty*.npz); kind OAM from
; the evidence of tools/kitty_layout_kinds.py
ObjScript_02_5CCE_MainMenu_ObjTickB::
    dw ObjScript_02_5CCE_MainMenu_ObjTickB + $6
    dw ObjScript_02_5CCE_MainMenu_ObjTickB + $39
    dw ObjScript_02_5CCE_MainMenu_ObjTickB + $6C
    dw ObjCmd_SetD8
    db $00
    dw ObjCmd_CopyAtLine20
    db $01, $00, $30, $7b, $c0, $98, $a0, $00, $31
    dw ObjCmd_CopyAtLine20
    db $01, $00, $d0, $7b, $60, $99, $a0, $00, $31
    dw ObjCmd_CopyAtLine20
    db $08, $00, $f0, $72, $20, $98, $a0, $00, $2f
    dw ObjCmd_CopyAtLine20
    db $08, $00, $90, $73, $20, $98, $a0, $00, $2f
    dw ObjCmd_Jump
    dw ObjScript_02_5CCE_MainMenu_ObjTickB + $1F
    dw ObjCmd_SetD8
    db $01
    dw ObjCmd_CopyAtLine20
    db $01, $00, $90, $7a, $20, $98, $a0, $00, $31
    dw ObjCmd_CopyAtLine20
    db $01, $00, $d0, $7b, $60, $99, $a0, $00, $31
    dw ObjCmd_CopyAtLine20
    db $08, $00, $30, $74, $c0, $98, $a0, $00, $2f
    dw ObjCmd_CopyAtLine20
    db $08, $00, $d0, $74, $c0, $98, $a0, $00, $2f
    dw ObjCmd_Jump
    dw ObjScript_02_5CCE_MainMenu_ObjTickB + $52
    dw ObjCmd_SetD8
    db $02
    dw ObjCmd_CopyAtLine20
    db $01, $00, $90, $7a, $20, $98, $a0, $00, $31
    dw ObjCmd_CopyAtLine20
    db $01, $00, $30, $7b, $c0, $98, $a0, $00, $31
    dw ObjCmd_CopyAtLine20
    db $08, $00, $70, $75, $60, $99, $a0, $00, $2f
    dw ObjCmd_CopyAtLine20
    db $08, $00, $10, $76, $60, $99, $a0, $00, $2f
    dw ObjCmd_Jump
    dw ObjScript_02_5CCE_MainMenu_ObjTickB + $85
    dw ObjScript_02_5CCE_MainMenu_ObjTickB + $6
    dw MainMenu_ObjTickB
    dw Obj_NullCallback


; ================================================================================================================
; Obj_BlockKeys
; $D8D4 = 1, $D8E0 = 0.
; -- cross-references, generated from the code --
; Writes: wFadeRunning, wObjResult
; Listed in: ObjScript_02_5D96_Mode01_MainMenu_State05
; ================================================================================================================
; C: $D8D4 = 1, $D8E0 = 0
Obj_BlockKeys::
    ld a, $01                                     ; $5D73
    ld [wFadeRunning], a                          ; $5D75
    xor a                                         ; $5D78
    ld [wObjResult], a                            ; $5D79
    ret                                           ; $5D7C



; ================================================================================================================
; MainMenu_PickMode01
; HFF95-hFF96 = mode $01 state $01, $D8E0 = 1.
; -- cross-references, generated from the code --
; Writes: hMenuMode, hMenuState, wFadeRunning, wObjResult
; Listed in: ObjScript_02_5D96_Mode01_MainMenu_State05
; ================================================================================================================
; C: hFF95-hFF96 = mode $01 state $01, $D8E0 = 1
MainMenu_PickMode01::
    ld a, MODE_MAIN_MENU                          ; $5D7D
    ldh [hMenuMode], a                            ; $5D7F
    ld a, $01                                     ; $5D81
    ldh [hMenuState], a                           ; $5D83
    ld a, $01                                     ; $5D85
    ld [wObjResult], a                            ; $5D87
    xor a                                         ; $5D8A
    ld [wFadeRunning], a                          ; $5D8B
    scf                                           ; $5D8E
    ret                                           ; $5D8F



; ================================================================================================================
; Obj_UnblockKeys
; $D8D4 = 0 (script callback).
; -- cross-references, generated from the code --
; Writes: wFadeRunning
; Listed in: ObjScript_02_5D96_Mode01_MainMenu_State05
; ================================================================================================================
; C: $D8D4 = 0 (script callback)
Obj_UnblockKeys::
    xor a                                         ; $5D90
    ld [wFadeRunning], a                          ; $5D91
    scf                                           ; $5D94
    ret                                           ; $5D95



; ================================================================================================================
; ObjScript_02_5D96_Mode01_MainMenu_State05
; -- cross-references, generated from the code --
; Data: 185 bytes
; Shown on: mode $01 state $04, mode $01 state $05 (Option menu: Name / Record book / Exchange)
; Address taken by: Mode01_State04, Mode01_State05
; ================================================================================================================
; C: read in the runs by ObjCmd_CopyAtLine20, Object_RunAll, Object_CreateWithParam; first read on the screen
; Mode01_MainMenu_State05 (trace/read_screens_kitty*.npz); kind OAM from the evidence of tools/kitty_layout_kinds.py
ObjScript_02_5D96_Mode01_MainMenu_State05::
    dw ObjCmd_CopyAtLine20
    db $01, $00, $90, $7a, $20, $98, $a0, $00, $31
    dw ObjCmd_CopyAtLine20
    db $01, $00, $30, $7b, $c0, $98, $a0, $00, $31
    dw ObjCmd_CopyAtLine20
    db $01, $00, $d0, $7b, $60, $99, $a0, $00, $31
    dw ObjCmd_CopyAtLine20
    db $02, $00, $00, $65, $60, $98, $80, $00, $26
    dw ObjCmd_CopyAtLine20
    db $02, $00, $80, $65, $60, $98, $c0, $00, $26
    dw ObjCmd_CopyAtLine20
    db $02, $00, $40, $66, $60, $98, $00, $01, $26
    dw ObjCmd_CopyAtLine20
    db $02, $00, $40, $67, $60, $98, $40, $01, $26
    dw ObjCmd_CopyAtLine20
    db $02, $00, $80, $68, $60, $98, $80, $01, $26
    dw ObjCmd_CopyAtLine20
    db $01, $00, $00, $6a, $60, $98, $80, $01, $26
    dw Obj_UnblockKeys
    dw ObjCmd_End
    dw ObjScript_02_5D96_Mode01_MainMenu_State05
    dw Obj_NullCallback
    dw Obj_BlockKeys
    dw ObjCmd_CopyAtLine20
    db $02, $00, $00, $6a, $60, $98, $80, $01, $26
    dw ObjCmd_CopyAtLine20
    db $02, $00, $80, $68, $60, $98, $80, $01, $26
    dw ObjCmd_CopyAtLine20
    db $02, $00, $40, $67, $60, $98, $40, $01, $26
    dw ObjCmd_CopyAtLine20
    db $02, $00, $40, $66, $60, $98, $00, $01, $26
    dw ObjCmd_CopyAtLine20
    db $02, $00, $80, $65, $60, $98, $c0, $00, $26
    dw ObjCmd_CopyAtLine20
    db $01, $00, $00, $65, $60, $98, $80, $00, $26
    dw MainMenu_PickMode01
    dw ObjCmd_End
    dw ObjScript_02_5D96_Mode01_MainMenu_State05 + $6D
    dw Obj_NullCallback
    dw Obj_BlockKeys


; ================================================================================================================
; TakePhotos_ObjCursor
; An object of the camera view that moves to y $48 and reads the keys.
; -- cross-references, generated from the code --
; Reads: hStamp_ObjSlideIn_FFD4, wKeysNew, wKeysNewRepeat
; Writes: hCopyReqSrcDstCnt
; Listed in: ObjScript_02_5E6B_Mode02_TakePhotos_State01
; ================================================================================================================
; C: an object of the camera view that moves to y $48 and reads the keys; runs on its screen (02:01) in the core
; replays (trace/entry_modes_kitty.csv); code read
TakePhotos_ObjCursor::
    ; In place at y $48: it stops.
    ldh a, [hStamp_ObjSlideIn_FFD4]               ; $5E4F
    cp $48                                        ; $5E51
    jr nz, jr_002_5e5a                            ; $5E53

    xor a                                         ; $5E55
    ldh [hCopyReqSrcDstCnt + $2], a               ; $5E56
    ldh [hCopyReqSrcDstCnt + $3], a               ; $5E58

    ; A, B, UP or DOWN ends the object.
jr_002_5e5a:
    ld a, [wKeysNew]                              ; $5E5A
    and PADF_A | PADF_B | PADF_UP | PADF_DOWN     ; $5E5D
    jp nz, Obj_End                                ; $5E5F

    ld a, [wKeysNewRepeat]                        ; $5E62
    and PADF_UP | PADF_DOWN                       ; $5E65
    jp nz, Obj_End                                ; $5E67

    ret                                           ; $5E6A



; ================================================================================================================
; ObjScript_02_5E6B_Mode02_TakePhotos_State01
; -- cross-references, generated from the code --
; Data: 41 bytes
; Shown on: mode $02 state $00, mode $02 state $07, mode $02 state $08, mode $02 state $0B
; Address taken by: TakePhotos_LoadFrameTiles
; ================================================================================================================
; C: read in the runs by Object_CreateWithParam, Object_RunAll, ObjCmd_Jump; first read on the screen
; Mode02_TakePhotos_State01 (trace/read_screens_kitty*.npz); kind OAM from the evidence of tools/kitty_layout_kinds.py
ObjScript_02_5E6B_Mode02_TakePhotos_State01::
    dw ObjCmd_Jump
    dw ObjScript_02_494C_Mode02_TakePhotos_State01
    dw ObjScript_02_5E6B_Mode02_TakePhotos_State01
    dw TakePhotos_ObjCursor
    dw Obj_NullCallback
    db $03
    dw ObjCmd_SetSprite
    db $00, $08
    dw ObjCmd_Jump
    dw ObjScript_02_494C_Mode02_TakePhotos_State01
    dw ObjScript_02_5E6B_Mode02_TakePhotos_State01 + $B
    dw TakePhotos_ObjCursor
    dw Obj_NullCallback
    db $03
    dw ObjCmd_SetSprite
    db $00, $f8
    dw ObjCmd_Jump
    dw ObjScript_02_494C_Mode02_TakePhotos_State01
    dw ObjScript_02_5E6B_Mode02_TakePhotos_State01 + $1A
    dw TakePhotos_ObjCursor
    dw Obj_NullCallback
    db $03



; ================================================================================================================
; TakePhotos_ObjPosDelta
; Ends unless Start is held; the distance to the target position.
; -- cross-references, generated from the code --
; Called by: TakePhotos_ObjMoveA, TakePhotos_ObjMoveB
; Calls: Mul_8x16
; Reads: hPlayMenu_CursorUpdate_FFD3, hStamp_ObjSlideIn_FFD4, wKeysHeld, wTakePhotos_FrameCallback2_DA1E
; Writes: hCopyReqSrcDstCnt
; ================================================================================================================
; C: ends unless Start is held; the distance to the target position; runs on its screen (02:01 02:0B) in the core
; replays (trace/entry_modes_kitty.csv); code read
TakePhotos_ObjPosDelta::
    ; START released: the object ends.
    ld a, [wKeysHeld]                             ; $5E94
    bit PADB_START, a                             ; $5E97
    jp z, Obj_End                                 ; $5E99

    ; Minus the current y, and the target's height from the brightness step.
    ldh a, [hPlayMenu_CursorUpdate_FFD3]          ; $5E9C
    xor $ff                                       ; $5E9E
    ld e, a                                       ; $5EA0
    ldh a, [hStamp_ObjSlideIn_FFD4]               ; $5EA1
    xor $ff                                       ; $5EA3
    ld d, a                                       ; $5EA5
    inc de                                        ; $5EA6
    ld bc, $054c                                  ; $5EA7
    ld a, [wTakePhotos_FrameCallback2_DA1E]       ; $5EAA
    dec a                                         ; $5EAD
    call Mul_8x16                                 ; $5EAE

    ; An eighth of the distance: the speed.
    ld a, h                                       ; $5EB1
    add $20                                       ; $5EB2
    ld h, a                                       ; $5EB4
    ld l, $00                                     ; $5EB5
    add hl, de                                    ; $5EB7
    sra h                                         ; $5EB8
    rr l                                          ; $5EBA
    sra h                                         ; $5EBC
    rr l                                          ; $5EBE
    sra h                                         ; $5EC0
    rr l                                          ; $5EC2
    ld a, l                                       ; $5EC4
    ldh [hCopyReqSrcDstCnt + $2], a               ; $5EC5
    ld a, h                                       ; $5EC7
    ldh [hCopyReqSrcDstCnt + $3], a               ; $5EC8
    ret                                           ; $5ECA



; ================================================================================================================
; TakePhotos_ObjMoveA
; Moves while the distance is not 0 (script 02:5F08).
; -- cross-references, generated from the code --
; Calls: Call_000_2205, TakePhotos_ObjPosDelta
; Listed in: ObjScript_02_5EFE_Mode02_TakePhotos_State01
; ================================================================================================================
; C: moves while the distance is not 0 (script 02:5F08); runs on its screen (02:01 02:0B) in the core replays
; (trace/entry_modes_kitty.csv); code read
TakePhotos_ObjMoveA::
    call TakePhotos_ObjPosDelta                   ; $5ECB
    ld a, l                                       ; $5ECE
    or h                                          ; $5ECF
    jr z, jr_002_5ed8                             ; $5ED0

    ld de, ObjScript_02_5EFE_Mode02_TakePhotos_State01 + $A ; $5ED2
    call Call_000_2205                            ; $5ED5

jr_002_5ed8:
    ret                                           ; $5ED8



; ================================================================================================================
; TakePhotos_ObjMoveB
; Moves once the distance is 0 (script 02:5F00).
; -- cross-references, generated from the code --
; Calls: Call_000_2205, TakePhotos_ObjPosDelta
; Listed in: ObjScript_02_5EFE_Mode02_TakePhotos_State01
; ================================================================================================================
; C: moves once the distance is 0 (script 02:5F00); runs on its screen (02:0B) in the core replays
; (trace/entry_modes_kitty.csv); code read
TakePhotos_ObjMoveB::
    call TakePhotos_ObjPosDelta                   ; $5ED9
    ld a, l                                       ; $5EDC
    or h                                          ; $5EDD
    jr nz, jr_002_5ee6                            ; $5EDE

    ld de, ObjScript_02_5EFE_Mode02_TakePhotos_State01 + $2 ; $5EE0
    call Call_000_2205                            ; $5EE3

jr_002_5ee6:
    ret                                           ; $5EE6



; ================================================================================================================
; TakePhotos_ObjPosFromDA1E
; Position from [$DA1E] - 1 (00:0C25).
; -- cross-references, generated from the code --
; Calls: Mul_8x16
; Reads: wTakePhotos_FrameCallback2_DA1E
; Writes: hKittHost_YesNoCursor_FFD2, hStamp_ObjSlideIn_FFD4
; Listed in: ObjScript_02_5EFE_Mode02_TakePhotos_State01
; ================================================================================================================
; C: position from [$DA1E] - 1 (00:0C25); runs on its screen (02:01 02:0B) in the core replays
; (trace/entry_modes_kitty.csv); code read
TakePhotos_ObjPosFromDA1E::
    ; The brightness step times $054C, from y $20.
    push hl                                       ; $5EE7
    ld bc, $054c                                  ; $5EE8
    ld a, [wTakePhotos_FrameCallback2_DA1E]       ; $5EEB
    dec a                                         ; $5EEE
    call Mul_8x16                                 ; $5EEF
    ld a, h                                       ; $5EF2
    add $20                                       ; $5EF3
    ldh [hStamp_ObjSlideIn_FFD4], a               ; $5EF5

    ; At the right edge, x $98.
    ld a, $98                                     ; $5EF7
    ldh [hKittHost_YesNoCursor_FFD2], a           ; $5EF9
    pop hl                                        ; $5EFB
    scf                                           ; $5EFC
    ret                                           ; $5EFD



; ================================================================================================================
; ObjScript_02_5EFE_Mode02_TakePhotos_State01
; -- cross-references, generated from the code --
; Data: 24 bytes
; Shown on: mode $02 state $09
; Address taken by: Mode02_State09, TakePhotos_ObjMoveA, TakePhotos_ObjMoveB
; ================================================================================================================
; C: read in the runs by Object_RunAll, Object_CreateWithParam, ObjCmd_SetCallback; first read on the screen
; Mode02_TakePhotos_State01 (trace/read_screens_kitty*.npz); kind OAM from the evidence of tools/kitty_layout_kinds.py
ObjScript_02_5EFE_Mode02_TakePhotos_State01::
    dw TakePhotos_ObjPosFromDA1E
    dw ObjCmd_SetCallback
    dw TakePhotos_ObjMoveA
    dw ObjCmd_Jump
    dw ObjScript_02_4358_Mode02_TakePhotos_State01 + $24
    dw ObjCmd_SetCallback
    dw TakePhotos_ObjMoveB
    dw ObjCmd_Jump
    dw ObjScript_02_4398_Mode02_TakePhotos_State01
    dw ObjScript_02_5EFE_Mode02_TakePhotos_State01
    dw Obj_NullCallback
    dw Obj_NullCallback


; ================================================================================================================
; TakePhotos_ObjPosFromDA1F
; Ends unless Start is held; position from [$DA1F] - 1 x $666.
; -- cross-references, generated from the code --
; Calls: Mul_8x16
; Reads: wKeysHeld, wTakePhotos_FrameCallback2_DA1F
; Writes: hKittHost_YesNoCursor_FFD2
; Listed in: ObjScript_02_5F2E_Mode02_TakePhotos_State01
; ================================================================================================================
; C: ends unless Start is held; position from [$DA1F] - 1 x $666; runs on its screen (02:01 02:0B) in the core replays
; (trace/entry_modes_kitty.csv); code read
TakePhotos_ObjPosFromDA1F::
    ld a, [wKeysHeld]                             ; $5F16
    bit PADB_START, a                             ; $5F19
    jp z, Obj_End                                 ; $5F1B

    ld bc, $0666                                  ; $5F1E
    ld a, [wTakePhotos_FrameCallback2_DA1F]       ; $5F21
    dec a                                         ; $5F24
    call Mul_8x16                                 ; $5F25
    ld a, h                                       ; $5F28
    add $20                                       ; $5F29
    ldh [hKittHost_YesNoCursor_FFD2], a           ; $5F2B
    ret                                           ; $5F2D



; ================================================================================================================
; ObjScript_02_5F2E_Mode02_TakePhotos_State01
; -- cross-references, generated from the code --
; Data: 14 bytes
; Shown on: mode $02 state $09
; Address taken by: Mode02_State09
; ================================================================================================================
; C: read in the runs by Object_CreateWithParam, Object_RunAll, ObjCmd_SetPos; first read on the screen
; Mode02_TakePhotos_State01 (trace/read_screens_kitty*.npz); kind OAM from the evidence of tools/kitty_layout_kinds.py
ObjScript_02_5F2E_Mode02_TakePhotos_State01::
    dw ObjCmd_SetPos
    db $c0, $88
    dw ObjCmd_Jump
    dw ObjScript_02_4398_Mode02_TakePhotos_State01 + $10
    dw ObjScript_02_5F2E_Mode02_TakePhotos_State01
    dw TakePhotos_ObjPosFromDA1F
    dw Obj_NullCallback


; ================================================================================================================
; TakePhotos_FrameCursorTick
; Ends at frame $08 ($D8FD); follows $D8FE / $D8FC.
; -- cross-references, generated from the code --
; Calls: Obj_HideSprite
; Reads: wKeysHeld, wKeysNew, wLensSel, wMode02_State01_D8FC, wTakePhotos_FrameCallback3_D8FE
; Writes: hObject_RunAll_FFC9, hObject_RunAll_FFCA
; Listed in: ObjScript_02_5F6B_Mode02_TakePhotos_State01
; ================================================================================================================
; C: ends at frame $08 ($D8FD); follows $D8FE / $D8FC; runs on its screen (02:01) in the core replays
; (trace/entry_modes_kitty.csv); code read
TakePhotos_FrameCursorTick::
    ; Lens 8: the object ends.
    ld a, [wLensSel]                              ; $5F3C
    cp $08                                        ; $5F3F
    jp z, Obj_End                                 ; $5F41

    ; In two cases the cursor is hidden.
    ld a, [wTakePhotos_FrameCallback3_D8FE]       ; $5F44
    cp $04                                        ; $5F47
    jr z, jr_002_5f52                             ; $5F49

    ld a, [wMode02_State01_D8FC]                  ; $5F4B
    cp $ff                                        ; $5F4E
    jr nz, jr_002_5f5c                            ; $5F50

jr_002_5f52:
    call Obj_HideSprite                           ; $5F52
    ld a, $20                                     ; $5F55
    ldh [hObject_RunAll_FFC9], a                  ; $5F57
    xor a                                         ; $5F59
    ldh [hObject_RunAll_FFCA], a                  ; $5F5A

    ; Without START, UP or DOWN ends the object.
jr_002_5f5c:
    ld a, [wKeysHeld]                             ; $5F5C
    bit PADB_START, a                             ; $5F5F
    ret nz                                        ; $5F61

    ld a, [wKeysNew]                              ; $5F62
    and PADF_UP | PADF_DOWN                       ; $5F65
    jp nz, Obj_End                                ; $5F67

    ret                                           ; $5F6A



; ================================================================================================================
; ObjScript_02_5F6B_Mode02_TakePhotos_State01
; -- cross-references, generated from the code --
; Data: 20 bytes
; Shown on: mode $02 state $04
; Address taken by: TakePhotos_PlaceFrameObjects
; ================================================================================================================
; C: read in the runs by Object_CreateWithParam; first read on the screen Mode02_TakePhotos_State01
; (trace/read_screens_kitty*.npz)
ObjScript_02_5F6B_Mode02_TakePhotos_State01::
    dw ObjScript_02_4358_Mode02_TakePhotos_State01
    dw TakePhotos_FrameCursorTick
    dw Obj_NullCallback
    db $c9
    dw ObjScript_02_4358_Mode02_TakePhotos_State01 + $C
    dw TakePhotos_FrameCursorTick
    dw Obj_NullCallback
    db $c9
    dw ObjScript_02_4358_Mode02_TakePhotos_State01 + $18
    dw TakePhotos_FrameCursorTick
    dw Obj_NullCallback



; ================================================================================================================
; FramePick_UnhideWindow
; $D8D3 bit 7 cleared.
; -- cross-references, generated from the code --
; Takes the address of: wMode06_State0E_D8D3
; Listed in: ObjScript_02_5FF8_Mode02_TakePhotos_State08
; ================================================================================================================
; C: $D8D3 bit 7 cleared
FramePick_UnhideWindow::
    ld hl, wMode06_State0E_D8D3                   ; $5F7F
    res 7, [hl]                                   ; $5F82
    ret                                           ; $5F84



; ================================================================================================================
; FramePick_Prev
; $D931 - 1, wrapping to $18: 25 frames (script callback).
; -- cross-references, generated from the code --
; Reads: wMode06_State00_D931
; Writes: wMode06_State00_D931
; Listed in: ObjScript_02_5FF8_Mode02_TakePhotos_State08
; ================================================================================================================
; C: $D931 - 1, wrapping to $18: 25 frames (script callback)
FramePick_Prev::
    ld a, [wMode06_State00_D931]                  ; $5F85
    dec a                                         ; $5F88
    cp $ff                                        ; $5F89
    jr nz, jr_002_5f8f                            ; $5F8B

    ld a, $18                                     ; $5F8D

jr_002_5f8f:
    ld [wMode06_State00_D931], a                  ; $5F8F
    scf                                           ; $5F92
    ret                                           ; $5F93



; ================================================================================================================
; FramePick_Next
; $D931 + 1, wrapping to 0 (script callback).
; -- cross-references, generated from the code --
; Reads: wMode06_State00_D931
; Writes: wMode06_State00_D931
; Listed in: ObjScript_02_5FF8_Mode02_TakePhotos_State08
; ================================================================================================================
; C: $D931 + 1, wrapping to 0 (script callback)
FramePick_Next::
    ld a, [wMode06_State00_D931]                  ; $5F94
    inc a                                         ; $5F97
    cp $19                                        ; $5F98
    jr nz, jr_002_5f9e                            ; $5F9A

    ld a, $00                                     ; $5F9C

jr_002_5f9e:
    ld [wMode06_State00_D931], a                  ; $5F9E
    scf                                           ; $5FA1
    ret                                           ; $5FA2



; ================================================================================================================
; FramePick_DrawLeftBg
; TakePhotos_DrawRowsLeftBg with $D931 (script callback).
; -- cross-references, generated from the code --
; Calls: Far_CallKeepA
; Reads: wMode06_State00_D931
; Listed in: ObjScript_02_5FF8_Mode02_TakePhotos_State08
; ================================================================================================================
; C: TakePhotos_DrawRowsLeftBg with $D931 (script callback)
FramePick_DrawLeftBg::
    push hl                                       ; $5FA3
    ld a, [wMode06_State00_D931]                  ; $5FA4
    ld b, BANK(TakePhotos_DrawRowsLeftBg)         ; $5FA7
    ld hl, TakePhotos_DrawRowsLeftBg              ; $5FA9
    call Far_CallKeepA                            ; $5FAC
    pop hl                                        ; $5FAF
    scf                                           ; $5FB0
    ret                                           ; $5FB1



; ================================================================================================================
; FramePick_Load
; 00:077D with $D931 (script callback).
; -- cross-references, generated from the code --
; Calls: FrameRec_LoadTiles
; Reads: wMode06_State00_D931
; Listed in: ObjScript_02_5FF8_Mode02_TakePhotos_State08
; ================================================================================================================
; C: 00:077D with $D931 (script callback); runs on its screen (02:08) in the core replays
; (trace/entry_modes_kitty.csv); code read
FramePick_Load::
    push hl                                       ; $5FB2
    ld a, [wMode06_State00_D931]                  ; $5FB3
    call FrameRec_LoadTiles                       ; $5FB6
    pop hl                                        ; $5FB9
    scf                                           ; $5FBA
    ret                                           ; $5FBB



; ================================================================================================================
; FramePick_DrawRightBg
; TakePhotos_DrawRowsRightBg with $D931 (script callback).
; -- cross-references, generated from the code --
; Calls: Far_CallKeepA
; Reads: wMode06_State00_D931
; Listed in: ObjScript_02_5FF8_Mode02_TakePhotos_State08
; ================================================================================================================
; C: TakePhotos_DrawRowsRightBg with $D931 (script callback)
FramePick_DrawRightBg::
    push hl                                       ; $5FBC
    ld a, [wMode06_State00_D931]                  ; $5FBD
    ld b, BANK(TakePhotos_DrawRowsRightBg)        ; $5FC0
    ld hl, TakePhotos_DrawRowsRightBg             ; $5FC2
    call Far_CallKeepA                            ; $5FC5
    pop hl                                        ; $5FC8
    scf                                           ; $5FC9
    ret                                           ; $5FCA



; ================================================================================================================
; FramePick_DrawLeftWin
; TakePhotos_DrawRowsLeftWin with $D931 (script callback).
; -- cross-references, generated from the code --
; Calls: Far_CallKeepA
; Reads: wMode06_State00_D931
; Listed in: ObjScript_02_5FF8_Mode02_TakePhotos_State08
; ================================================================================================================
; C: TakePhotos_DrawRowsLeftWin with $D931 (script callback)
FramePick_DrawLeftWin::
    push hl                                       ; $5FCB
    ld a, [wMode06_State00_D931]                  ; $5FCC
    ld b, BANK(TakePhotos_DrawRowsLeftWin)        ; $5FCF
    ld hl, TakePhotos_DrawRowsLeftWin             ; $5FD1
    call Far_CallKeepA                            ; $5FD4
    pop hl                                        ; $5FD7
    scf                                           ; $5FD8
    ret                                           ; $5FD9



; ================================================================================================================
; FramePick_DrawRightWin
; TakePhotos_DrawRowsRightWin with $D931 (script callback).
; -- cross-references, generated from the code --
; Calls: Far_CallKeepA
; Reads: wMode06_State00_D931
; Listed in: ObjScript_02_5FF8_Mode02_TakePhotos_State08
; ================================================================================================================
; C: TakePhotos_DrawRowsRightWin with $D931 (script callback)
FramePick_DrawRightWin::
    push hl                                       ; $5FDA
    ld a, [wMode06_State00_D931]                  ; $5FDB
    ld b, BANK(TakePhotos_DrawRowsRightWin)       ; $5FDE
    ld hl, TakePhotos_DrawRowsRightWin            ; $5FE0
    call Far_CallKeepA                            ; $5FE3
    pop hl                                        ; $5FE6
    scf                                           ; $5FE7
    ret                                           ; $5FE8



; ================================================================================================================
; FramePick_LoadAndHide
; 00:07CE with $D931, $D8D3 bit 7 set (script callback).
; -- cross-references, generated from the code --
; Calls: FrameRec_LoadMap
; Reads: wMode06_State00_D931
; Takes the address of: wMode06_State0E_D8D3
; Listed in: ObjScript_02_5FF8_Mode02_TakePhotos_State08
; ================================================================================================================
; C: 00:07CE with $D931, $D8D3 bit 7 set (script callback); runs on its screen (02:08) in the core replays
; (trace/entry_modes_kitty.csv); code read
FramePick_LoadAndHide::
    push hl                                       ; $5FE9
    ld a, [wMode06_State00_D931]                  ; $5FEA
    call FrameRec_LoadMap                         ; $5FED
    ld hl, wMode06_State0E_D8D3                   ; $5FF0
    set 7, [hl]                                   ; $5FF3
    pop hl                                        ; $5FF5
    scf                                           ; $5FF6
    ret                                           ; $5FF7



; ================================================================================================================
; ObjScript_02_5FF8_Mode02_TakePhotos_State08
; -- cross-references, generated from the code --
; Data: 208 bytes
; Shown on: mode $02 state $00, mode $02 state $07, mode $02 state $08, mode $02 state $0B, mode $03 state $07,
;     mode $06 state $03 (Printing: choose the print frame (Left / Right))
; Address taken by: Jump_005_5159, Mode03_State07, Mode06_State03
; ================================================================================================================
; C: read in the runs by ObjCmd_CopyAtLine20, Object_RunAll, Object_CreateWithParam; first read on the screen
; Mode02_TakePhotos_State08 (trace/read_screens_kitty*.npz); kind OAM from the evidence of tools/kitty_layout_kinds.py
ObjScript_02_5FF8_Mode02_TakePhotos_State08::
    dw ObjCmd_Sound
    db $19, $00
    dw ObjCmd_CopyAtLine20
    db $00, $00, $00, $70, $00, $9c, $80, $02, $19
    dw FramePick_DrawLeftWin
    dw Script_SetD882Bit3Wait
    dw ObjCmd_CopyAtLine20
    db $00, $00, $00, $74, $00, $98, $80, $02, $19
    dw FramePick_DrawLeftBg
    dw Script_ClearD882Bit3Wait
    dw ObjCmd_CopyAtLine20
    db $00, $00, $00, $70, $00, $9c, $80, $02, $14
    dw Script_SetD882Bit3Wait
    dw FramePick_Next
    dw FramePick_Load
    dw ObjCmd_CopyAtLine20
    db $00, $00, $00, $78, $00, $98, $80, $02, $19
    dw FramePick_DrawRightBg
    dw Script_ClearD882Bit3Wait
    dw ObjCmd_CopyAtLine20
    db $00, $00, $00, $7c, $00, $9c, $80, $02, $19
    dw FramePick_DrawRightWin
    dw Script_SetD882Bit3Wait
    dw ObjCmd_CopyAtLine20
    db $00, $00, $f0, $75, $00, $98, $80, $02, $31
    dw FramePick_LoadAndHide
    dw Script_ClearD882Bit3Wait
    dw ObjCmd_End
    dw ObjScript_02_5FF8_Mode02_TakePhotos_State08
    dw Obj_NullCallback
    dw FramePick_UnhideWindow
    dw ObjCmd_Sound
    db $19, $00
    dw ObjCmd_CopyAtLine20
    db $00, $00, $00, $7c, $00, $9c, $80, $02, $19
    dw FramePick_DrawRightWin
    dw Script_SetD882Bit3Wait
    dw ObjCmd_CopyAtLine20
    db $00, $00, $00, $78, $00, $98, $80, $02, $19
    dw FramePick_DrawRightBg
    dw Script_ClearD882Bit3Wait
    dw ObjCmd_CopyAtLine20
    db $00, $00, $00, $70, $00, $9c, $80, $02, $14
    dw Script_SetD882Bit3Wait
    dw FramePick_Prev
    dw FramePick_Load
    dw ObjCmd_CopyAtLine20
    db $00, $00, $00, $74, $00, $98, $80, $02, $19
    dw FramePick_DrawLeftBg
    dw Script_ClearD882Bit3Wait
    dw ObjCmd_CopyAtLine20
    db $00, $00, $00, $70, $00, $9c, $80, $02, $19
    dw FramePick_DrawLeftWin
    dw Script_SetD882Bit3Wait
    dw ObjCmd_CopyAtLine20
    db $00, $00, $f0, $75, $00, $98, $80, $02, $31
    dw FramePick_LoadAndHide
    dw Script_ClearD882Bit3Wait
    dw ObjCmd_End
    dw ObjScript_02_5FF8_Mode02_TakePhotos_State08 + $68
    dw Obj_NullCallback
    dw FramePick_UnhideWindow


; ================================================================================================================
; Obj_Timeout78
; HFFD8 + 1; ends at $78 frames or on a key; runs in the camera view.
; -- cross-references, generated from the code --
; Reads: hExchange_ObjFollowD9FD_FFD8, wKeysHeld
; Writes: hExchange_ObjFollowD9FD_FFD8
; Listed in: ObjScript_02_60DA_Mode02_TakePhotos_State01
; ================================================================================================================
; C: hFFD8 + 1; ends at $78 frames or on a key; code read; runs in the camera view
Obj_Timeout78::
    ldh a, [hExchange_ObjFollowD9FD_FFD8]         ; $60C8
    inc a                                         ; $60CA
    ldh [hExchange_ObjFollowD9FD_FFD8], a         ; $60CB
    cp $78                                        ; $60CD
    jp z, Obj_End                                 ; $60CF

    ld a, [wKeysHeld]                             ; $60D2
    and a                                         ; $60D5
    jp nz, Obj_End                                ; $60D6

    ret                                           ; $60D9



; ================================================================================================================
; ObjScript_02_60DA_Mode02_TakePhotos_State01
; -- cross-references, generated from the code --
; Data: 112 bytes
; Shown on: mode $02 state $00, mode $03 state $04, mode $03 state $06, mode $06 state $00, mode $0A state $00
; Address taken by: Mode02_State00, Mode03_State04, Mode03_State06, Mode06_State00, Mode0A_State00
; ================================================================================================================
; C: read in the runs by Object_CreateWithParam, Object_RunAll, ObjCmd_SetPos; first read on the screen
; Mode02_TakePhotos_State01 (trace/read_screens_kitty*.npz); kind OAM from the evidence of tools/kitty_layout_kinds.py
ObjScript_02_60DA_Mode02_TakePhotos_State01::
    dw ObjCmd_SetPos
    db $18, $4c
    dw ObjCmd_Jump
    dw ObjScript_02_43C4_Mode04_PlayMenu_State01 + $40
    dw ObjCmd_SetPos
    db $88, $4c
    dw ObjCmd_Jump
    dw ObjScript_02_43C4_Mode04_PlayMenu_State01 + $50
    dw ObjCmd_SetPos
    db $51, $1a
    dw ObjCmd_Jump
    dw ObjScript_02_43C4_Mode04_PlayMenu_State01 + $60
    dw ObjCmd_SetPos
    db $51, $74
    dw ObjCmd_Jump
    dw ObjScript_02_43C4_Mode04_PlayMenu_State01 + $70
    dw ObjScript_02_60DA_Mode02_TakePhotos_State01
    dw Obj_Timeout78
    dw Obj_NullCallback
    dw ObjScript_02_60DA_Mode02_TakePhotos_State01 + $8
    dw Obj_Timeout78
    dw Obj_NullCallback
    dw ObjScript_02_60DA_Mode02_TakePhotos_State01 + $10
    dw Obj_Timeout78
    dw Obj_NullCallback
    dw ObjScript_02_60DA_Mode02_TakePhotos_State01 + $18
    dw Obj_Timeout78
    dw Obj_NullCallback
    dw ObjCmd_SetPos
    db $18, $4c
    dw ObjCmd_Jump
    dw ObjScript_02_43C4_Mode04_PlayMenu_State01
    dw ObjCmd_SetPos
    db $88, $4c
    dw ObjCmd_Jump
    dw ObjScript_02_43C4_Mode04_PlayMenu_State01 + $10
    dw ObjCmd_SetPos
    db $51, $1a
    dw ObjCmd_Jump
    dw ObjScript_02_43C4_Mode04_PlayMenu_State01 + $20
    dw ObjCmd_SetPos
    db $51, $74
    dw ObjCmd_Jump
    dw ObjScript_02_43C4_Mode04_PlayMenu_State01 + $30
    dw ObjScript_02_60DA_Mode02_TakePhotos_State01 + $38
    dw Obj_Timeout78
    dw Obj_NullCallback
    dw ObjScript_02_60DA_Mode02_TakePhotos_State01 + $40
    dw Obj_Timeout78
    dw Obj_NullCallback
    dw ObjScript_02_60DA_Mode02_TakePhotos_State01 + $48
    dw Obj_Timeout78
    dw Obj_NullCallback
    dw ObjScript_02_60DA_Mode02_TakePhotos_State01 + $50
    dw Obj_Timeout78
    dw Obj_NullCallback


; ================================================================================================================
; Album_Arrow614A
; Album arrow object: restarts its script when $D933 is not 0.
; -- cross-references, generated from the code --
; Reads: wMode03_State02_D933
; Listed in: ObjScript_02_6155_Album_Arrow615F
; ================================================================================================================
; C: album arrow object: restarts its script when $D933 is not 0; runs on its screen (03:02) in the core replays
; (trace/entry_modes_kitty.csv); code read
Album_Arrow614A::
    ld a, [wMode03_State02_D933]                  ; $614A
    and a                                         ; $614D
    ret z                                         ; $614E

    ld de, ObjScript_02_616A_Album_Arrow614A      ; $614F
    jp Jump_000_2205                              ; $6152



; ================================================================================================================
; ObjScript_02_6155_Album_Arrow615F
; -- cross-references, generated from the code --
; Data: 10 bytes
; Shown on: mode $03 state $00, mode $03 state $01
; Address taken by: Album_Arrow615F
; ================================================================================================================
; C: named by the code of Album_Arrow615F (02:6164); read in the runs by Object_RunAll, ObjCmd_SetCallback; first read
; on the screen Mode03_ViewAlbum_State02 (trace/read_screens_kitty*.npz); kind OAM from the evidence of
; tools/kitty_layout_kinds.py
ObjScript_02_6155_Album_Arrow615F::
    dw ObjCmd_SetCallback
    dw Album_Arrow614A
    db $08, $80, $00, $00
    dw ObjCmd_Halt


; ================================================================================================================
; Album_Arrow615F
; Album arrow object: restarts its script when $D933 is 0.
; -- cross-references, generated from the code --
; Reads: wMode03_State02_D933
; Listed in: ObjScript_02_616A_Album_Arrow614A
; ================================================================================================================
; C: album arrow object: restarts its script when $D933 is 0; runs on its screen (03:02) in the core replays
; (trace/entry_modes_kitty.csv); code read
Album_Arrow615F::
    ld a, [wMode03_State02_D933]                  ; $615F
    and a                                         ; $6162
    ret nz                                        ; $6163

    ld de, ObjScript_02_6155_Album_Arrow615F      ; $6164
    jp Jump_000_2205                              ; $6167



; ================================================================================================================
; ObjScript_02_616A_Album_Arrow614A
; -- cross-references, generated from the code --
; Data: 18 bytes
; Shown on: mode $03 state $00, mode $03 state $01
; Address taken by: Album_Arrow614A, Mode03_State00, Mode03_State01
; ================================================================================================================
; C: named by the code of Album_Arrow614A (02:614F); read in the runs by Object_RunAll, Object_CreateWithParam,
; ObjCmd_SetPos; first read on the screen Mode03_ViewAlbum_State02 (trace/read_screens_kitty*.npz); kind OAM from the
; evidence of tools/kitty_layout_kinds.py
ObjScript_02_616A_Album_Arrow614A::
    dw ObjCmd_SetPos
    db $10, $0c
    dw ObjCmd_SetCallback
    dw Album_Arrow615F
    dw ObjCmd_Jump
    dw ObjScript_02_43C4_Mode04_PlayMenu_State01
    dw ObjScript_02_616A_Album_Arrow614A
    dw Obj_NullCallback
    dw Obj_NullCallback


; ================================================================================================================
; Album_Arrow617C
; Album arrow object: restarts its script when $D933 differs from $D932.
; -- cross-references, generated from the code --
; Reads: wMode03_State02_D933
; Takes the address of: wAlbum_SlotOp6D18_D932
; Listed in: ObjScript_02_618A_Album_Arrow6194
; ================================================================================================================
; C: album arrow object: restarts its script when $D933 differs from $D932; runs on its screen (03:02) in the core
; replays (trace/entry_modes_kitty.csv); code read
Album_Arrow617C::
    ld hl, wAlbum_SlotOp6D18_D932                 ; $617C
    ld a, [wMode03_State02_D933]                  ; $617F
    cp [hl]                                       ; $6182
    ret z                                         ; $6183

    ld de, ObjScript_02_61A2_Album_Arrow617C      ; $6184
    jp Jump_000_2205                              ; $6187



; ================================================================================================================
; ObjScript_02_618A_Album_Arrow6194
; -- cross-references, generated from the code --
; Data: 10 bytes
; Shown on: mode $03 state $00, mode $03 state $01
; Address taken by: Album_Arrow6194
; ================================================================================================================
; C: named by the code of Album_Arrow6194 (02:619C); read in the runs by Object_RunAll, ObjCmd_SetCallback; first read
; on the screen Mode03_ViewAlbum_State02 (trace/read_screens_kitty*.npz); kind OAM from the evidence of
; tools/kitty_layout_kinds.py
ObjScript_02_618A_Album_Arrow6194::
    dw ObjCmd_SetCallback
    dw Album_Arrow617C
    db $08, $80, $00, $00
    dw ObjCmd_Halt


; ================================================================================================================
; Album_Arrow6194
; Album arrow object: restarts its script when $D933 equals $D932.
; -- cross-references, generated from the code --
; Reads: wMode03_State02_D933
; Takes the address of: wAlbum_SlotOp6D18_D932
; Listed in: ObjScript_02_61A2_Album_Arrow617C
; ================================================================================================================
; C: album arrow object: restarts its script when $D933 equals $D932; runs on its screen (03:02) in the core replays
; (trace/entry_modes_kitty.csv); code read
Album_Arrow6194::
    ld hl, wAlbum_SlotOp6D18_D932                 ; $6194
    ld a, [wMode03_State02_D933]                  ; $6197
    cp [hl]                                       ; $619A
    ret nz                                        ; $619B

    ld de, ObjScript_02_618A_Album_Arrow6194      ; $619C
    jp Jump_000_2205                              ; $619F



; ================================================================================================================
; ObjScript_02_61A2_Album_Arrow617C
; -- cross-references, generated from the code --
; Data: 18 bytes
; Shown on: mode $03 state $00, mode $03 state $01
; Address taken by: Album_Arrow617C, Mode03_State00, Mode03_State01
; ================================================================================================================
; C: named by the code of Album_Arrow617C (02:6184); read in the runs by Object_RunAll, Object_CreateWithParam,
; ObjCmd_SetPos; first read on the screen Mode03_ViewAlbum_State02 (trace/read_screens_kitty*.npz); kind OAM from the
; evidence of tools/kitty_layout_kinds.py
ObjScript_02_61A2_Album_Arrow617C::
    dw ObjCmd_SetPos
    db $60, $0c
    dw ObjCmd_SetCallback
    dw Album_Arrow6194
    dw ObjCmd_Jump
    dw ObjScript_02_43C4_Mode04_PlayMenu_State01 + $10
    dw ObjScript_02_61A2_Album_Arrow617C
    dw Obj_NullCallback
    dw Obj_NullCallback


; ================================================================================================================
; Album_ObjOnLeftRight
; Restarts the script 02:61CF on Left / Right ($D8DA & $30).
; -- cross-references, generated from the code --
; Reads: wKeysNewRepeat
; Listed in: ObjScript_02_61CF_Album_ObjOnLeftRight
; ================================================================================================================
; C: restarts the script 02:61CF on Left / Right ($D8DA & $30)
Album_ObjOnLeftRight::
    ld a, [wKeysNewRepeat]                        ; $61B4
    and PADF_RIGHT | PADF_LEFT                    ; $61B7
    ret z                                         ; $61B9

    ld de, ObjScript_02_61CF_Album_ObjOnLeftRight ; $61BA
    jp Jump_000_2205                              ; $61BD



; ================================================================================================================
; Album_ObjDrawIndex
; Photo_DrawNumber with [$D933] (script callback).
; -- cross-references, generated from the code --
; Calls: Far_CallKeepA
; Reads: wMode03_State02_D933
; Listed in: ObjScript_02_61CF_Album_ObjOnLeftRight, ObjScript_02_61F2_Mode05_StampWindow_State06,
;     ObjScript_02_621E_Album_Arrow61FE
; ================================================================================================================
; C: Photo_DrawNumber with [$D933] (script callback)
Album_ObjDrawIndex::
    push hl                                       ; $61C0
    ld a, [wMode03_State02_D933]                  ; $61C1
    ld b, BANK(Photo_DrawNumber)                  ; $61C4
    ld hl, Photo_DrawNumber                       ; $61C6
    call Far_CallKeepA                            ; $61C9
    pop hl                                        ; $61CC
    scf                                           ; $61CD
    ret                                           ; $61CE



; ================================================================================================================
; ObjScript_02_61CF_Album_ObjOnLeftRight
; -- cross-references, generated from the code --
; Data: 26 bytes
; Shown on: mode $03 state $04
; Address taken by: Album_ObjOnLeftRight, Mode03_State04
; ================================================================================================================
; C: named by the code of Album_ObjOnLeftRight (02:61BA); read in the runs by Object_RunAll, Object_CreateWithParam,
; ObjCmd_SetPos; first read on the screen Mode03_ViewAlbum_State05 (trace/read_screens_kitty*.npz); kind OAM from the
; evidence of tools/kitty_layout_kinds.py
ObjScript_02_61CF_Album_ObjOnLeftRight::
    dw ObjCmd_Wait
    db $01, $00
    dw Album_ObjDrawIndex
    dw ObjCmd_SetPos
    db $20, $20, $78, $80
    dw OamList_03_51C0_Mode02_TakePhotos_State01
    dw ObjCmd_SetPos
    db $c0, $20
    dw ObjCmd_Halt
    dw ObjScript_02_61CF_Album_ObjOnLeftRight + $6
    dw Album_ObjOnLeftRight
    dw Album_ObjDrawIndex


; ================================================================================================================
; Album_ObjEndOnKey
; Ends on any held key ($D8DA).
; -- cross-references, generated from the code --
; Reads: wKeysNewRepeat
; Listed in: ObjScript_02_61F2_Mode05_StampWindow_State06
; ================================================================================================================
; C: ends on any held key ($D8DA)
Album_ObjEndOnKey::
    ld a, [wKeysNewRepeat]                        ; $61E9
    and PADF_A | PADF_B | PADF_SELECT | PADF_START | PADF_RIGHT | PADF_LEFT | PADF_UP | PADF_DOWN ; $61EC
    jp nz, Obj_End                                ; $61EE

    ret                                           ; $61F1



; ================================================================================================================
; ObjScript_02_61F2_Mode05_StampWindow_State06
; -- cross-references, generated from the code --
; Data: 12 bytes
; Shown on: mode $03 state $06, mode $05 state $00, mode $06 state $00
; Address taken by: Mode03_State06, Mode05_State00, Mode06_State00
; ================================================================================================================
; C: read in the runs by Object_RunAll, Object_CreateWithParam; first read on the screen Mode05_StampWindow_State06
; (trace/read_screens_kitty*.npz); kind OAM from the evidence of tools/kitty_layout_kinds.py
ObjScript_02_61F2_Mode05_StampWindow_State06::
    db $78, $80
    dw OamList_03_5358_Mode04_PlayMenu_State01 + $890
    dw ObjCmd_End
    dw ObjScript_02_61F2_Mode05_StampWindow_State06
    dw Album_ObjEndOnKey
    dw Album_ObjDrawIndex


; ================================================================================================================
; Album_Arrow61FE
; Album arrow object: restarts its script when $D933 is not 0 (second arrow).
; -- cross-references, generated from the code --
; Reads: wMode03_State02_D933
; Listed in: ObjScript_02_6209_Album_Arrow6213
; ================================================================================================================
; C: album arrow object: restarts its script when $D933 is not 0 (second arrow); runs on its screen (03:02) in the
; core replays (trace/entry_modes_kitty.csv); code read
Album_Arrow61FE::
    ld a, [wMode03_State02_D933]                  ; $61FE
    and a                                         ; $6201
    ret z                                         ; $6202

    ld de, ObjScript_02_621E_Album_Arrow61FE      ; $6203
    jp Jump_000_2205                              ; $6206



; ================================================================================================================
; ObjScript_02_6209_Album_Arrow6213
; -- cross-references, generated from the code --
; Data: 10 bytes
; Shown on: mode $03 state $00, mode $03 state $01
; Address taken by: Album_Arrow6213
; ================================================================================================================
; C: named by the code of Album_Arrow6213 (02:6218); read in the runs by Object_RunAll, ObjCmd_SetCallback; first read
; on the screen Mode03_ViewAlbum_State02 (trace/read_screens_kitty*.npz); kind OAM from the evidence of
; tools/kitty_layout_kinds.py
ObjScript_02_6209_Album_Arrow6213::
    dw ObjCmd_SetCallback
    dw Album_Arrow61FE
    db $08, $80, $00, $00
    dw ObjCmd_Halt


; ================================================================================================================
; Album_Arrow6213
; Album arrow object: restarts its script when $D933 is 0 (second arrow).
; -- cross-references, generated from the code --
; Reads: wMode03_State02_D933
; Listed in: ObjScript_02_621E_Album_Arrow61FE
; ================================================================================================================
; C: album arrow object: restarts its script when $D933 is 0 (second arrow); runs on its screen (03:02) in the core
; replays (trace/entry_modes_kitty.csv); code read
Album_Arrow6213::
    ld a, [wMode03_State02_D933]                  ; $6213
    and a                                         ; $6216
    ret nz                                        ; $6217

    ld de, ObjScript_02_6209_Album_Arrow6213      ; $6218
    jp Jump_000_2205                              ; $621B



; ================================================================================================================
; ObjScript_02_621E_Album_Arrow61FE
; -- cross-references, generated from the code --
; Data: 16 bytes
; Shown on: mode $03 state $00, mode $03 state $01
; Address taken by: Album_Arrow61FE, Mode03_State00, Mode03_State01
; ================================================================================================================
; C: named by the code of Album_Arrow61FE (02:6203); read in the runs by Object_RunAll, Object_CreateWithParam,
; ObjCmd_SetCallback; first read on the screen Mode03_ViewAlbum_State02 (trace/read_screens_kitty*.npz); kind OAM from
; the evidence of tools/kitty_layout_kinds.py
ObjScript_02_621E_Album_Arrow61FE::
    dw ObjCmd_SetCallback
    dw Album_Arrow6213
    db $08, $80
    dw OamList_03_51C0_Mode02_TakePhotos_State01
    dw ObjCmd_Halt
    dw ObjScript_02_621E_Album_Arrow61FE
    dw Obj_NullCallback
    dw Album_ObjDrawIndex


; ================================================================================================================
; Obj_BlockKeysHideWindow
; $D8D4 = 1, $D8D3 bit 7 cleared.
; -- cross-references, generated from the code --
; Writes: wFadeRunning
; Takes the address of: wMode06_State0E_D8D3
; Listed in: ObjScript_02_6246_Mode03_ViewAlbum_State03, ObjScript_02_630C_Mode03_ViewAlbum_State03,
;     ObjScript_02_63B6_Mode03_ViewAlbum_State03
; ================================================================================================================
; C: $D8D4 = 1, $D8D3 bit 7 cleared
Obj_BlockKeysHideWindow::
    ld a, $01                                     ; $622E
    ld [wFadeRunning], a                          ; $6230
    ld hl, wMode06_State0E_D8D3                   ; $6233
    res 7, [hl]                                   ; $6236
    ret                                           ; $6238



; ================================================================================================================
; Obj_UnblockKeysShowWindow
; $D8D4 = 0, $D8D3 bit 7 set (script callback).
; -- cross-references, generated from the code --
; Writes: wFadeRunning
; Takes the address of: wMode06_State0E_D8D3
; Listed in: Leftover_02_62AA, ObjScript_02_6246_Mode03_ViewAlbum_State03,
;     ObjScript_02_630C_Mode03_ViewAlbum_State03, ObjScript_02_63B6_Mode03_ViewAlbum_State03
; ================================================================================================================
; C: $D8D4 = 0, $D8D3 bit 7 set (script callback)
Obj_UnblockKeysShowWindow::
    xor a                                         ; $6239
    ld [wFadeRunning], a                          ; $623A
    push hl                                       ; $623D
    ld hl, wMode06_State0E_D8D3                   ; $623E
    set 7, [hl]                                   ; $6241
    pop hl                                        ; $6243
    scf                                           ; $6244
    ret                                           ; $6245



; ================================================================================================================
; ObjScript_02_6246_Mode03_ViewAlbum_State03
; -- cross-references, generated from the code --
; Data: 100 bytes
; Shown on: mode $03 state $02 (View photos: album)
; Address taken by: Jump_005_7269
; ================================================================================================================
; C: read in the runs by ObjCmd_CopyAtLine20, Object_RunAll, Object_CreateWithParam; first read on the screen
; Mode03_ViewAlbum_State03 (trace/read_screens_kitty*.npz); kind OAM from the evidence of tools/kitty_layout_kinds.py
ObjScript_02_6246_Mode03_ViewAlbum_State03::
    dw ObjCmd_CopyAtLine20
    db $01, $00, $00, $7c, $00, $98, $40, $02, $21
    dw Album_ObjDrawIndexB
    dw ObjCmd_CopyAtLine20
    db $01, $00, $00, $78, $00, $98, $40, $02, $21
    dw ObjCmd_CopyAtLine20
    db $01, $00, $00, $7c, $00, $98, $40, $02, $15
    dw ObjCmd_CopyAtLine20
    db $01, $00, $00, $78, $00, $98, $40, $02, $15
    dw ObjCmd_CopyAtLine20
    db $01, $00, $00, $74, $00, $98, $40, $02, $15
    dw ObjCmd_CopyAtLine20
    db $01, $00, $00, $70, $00, $98, $40, $02, $15
    dw ObjCmd_CopyAtLine20
    db $01, $00, $00, $50, $00, $90, $80, $03, $15
    dw ObjCmd_CopyAtLine20
    db $01, $00, $40, $5a, $00, $98, $00, $04, $22
    dw Obj_UnblockKeysShowWindow
    dw ObjCmd_End
    dw ObjScript_02_6246_Mode03_ViewAlbum_State03
    dw Obj_NullCallback
    dw Obj_BlockKeysHideWindow


; ================================================================================================================
; Leftover_02_62AA
; -- cross-references, generated from the code --
; Data: 98 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: 98 bytes (02:62AA-630B) that no run reads or executes and that no code names
Leftover_02_62AA::
    dw ObjCmd_CopyAtLine20
    db $01, $00, $00, $70, $00, $98, $40, $02, $15
    dw ObjCmd_CopyAtLine20
    db $01, $00, $00, $50, $00, $90, $80, $03, $15
    dw ObjCmd_CopyAtLine20
    db $01, $00, $00, $74, $00, $98, $40, $02, $15
    dw ObjCmd_CopyAtLine20
    db $01, $00, $00, $78, $00, $98, $40, $02, $15
    dw ObjCmd_CopyAtLine20
    db $01, $00, $00, $7c, $00, $98, $40, $02, $15
    dw ObjCmd_CopyAtLine20
    db $01, $00, $00, $78, $00, $98, $40, $02, $21
    dw ObjCmd_CopyAtLine20
    db $01, $00, $00, $7c, $00, $98, $40, $02, $21
    dw ObjCmd_CopyAtLine20
    db $01, $00, $40, $5a, $00, $98, $00, $04, $22
    dw Obj_UnblockKeysShowWindow
    dw ObjCmd_End
    dw Leftover_02_62AA
    dw Obj_NullCallback
    db $2e, $62


; ================================================================================================================
; ObjScript_02_630C_Mode03_ViewAlbum_State03
; -- cross-references, generated from the code --
; Data: 95 bytes
; Shown on: mode $03 state $02 (View photos: album)
; Address taken by: Jump_005_7269
; ================================================================================================================
; C: read in the runs by ObjCmd_CopyAtLine20, Object_RunAll, Object_CreateWithParam; first read on the screen
; Mode03_ViewAlbum_State03 (trace/read_screens_kitty*.npz); kind OAM from the evidence of tools/kitty_layout_kinds.py
ObjScript_02_630C_Mode03_ViewAlbum_State03::
    dw ObjCmd_CopyAtLine20
    db $01, $00, $00, $70, $00, $98, $40, $02, $15
    dw Album_ObjDrawIndexB
    dw Album_ObjLoadSlot
    dw ObjCmd_Wait
    db $01, $00
    dw ObjCmd_CopyAtLine20
    db $01, $00, $00, $74, $00, $98, $40, $02, $15
    dw ObjCmd_CopyAtLine20
    db $01, $00, $00, $78, $00, $98, $40, $02, $15
    dw ObjCmd_CopyAtLine20
    db $01, $00, $00, $7c, $00, $98, $40, $02, $15
    dw ObjCmd_CopyAtLine20
    db $01, $00, $00, $78, $00, $98, $40, $02, $21
    dw ObjCmd_CopyAtLine20
    db $01, $00, $00, $7c, $00, $98, $40, $02, $21
    dw ObjCmd_CopyAtLine20
    db $01, $00, $40, $5e, $00, $98, $00, $04, $22
    dw Obj_UnblockKeysShowWindow
    dw ObjCmd_End
    dw ObjScript_02_630C_Mode03_ViewAlbum_State03
    dw Obj_NullCallback
    dw Obj_BlockKeysHideWindow


; ================================================================================================================
; Album_ObjDrawIndexB
; Photo_DrawNumber with [$D933] (script callback).
; -- cross-references, generated from the code --
; Calls: Far_CallKeepA
; Reads: wMode03_State02_D933
; Listed in: ObjScript_02_6246_Mode03_ViewAlbum_State03, ObjScript_02_630C_Mode03_ViewAlbum_State03,
;     ObjScript_02_63B6_Mode03_ViewAlbum_State03
; ================================================================================================================
; C: Photo_DrawNumber with [$D933] (script callback)
Album_ObjDrawIndexB::
    push hl                                       ; $636B
    ld a, [wMode03_State02_D933]                  ; $636C
    ld b, BANK(Photo_DrawNumber)                  ; $636F
    ld hl, Photo_DrawNumber                       ; $6371
    call Far_CallKeepA                            ; $6374
    pop hl                                        ; $6377
    scf                                           ; $6378
    ret                                           ; $6379



; ================================================================================================================
; Album_ObjLoadSlot
; Photo_FindSlotA with [$D933], then a photo load (script callback).
; -- cross-references, generated from the code --
; Calls: Far_Call, Far_CallKeepA, Photo_LoadEmptyThumb
; Reads: wMode03_State02_D933, wSlotTagBorder
; Writes: wMode06_State00_D931
; Listed in: ObjScript_02_630C_Mode03_ViewAlbum_State03, ObjScript_02_63B6_Mode03_ViewAlbum_State03
; ================================================================================================================
; C: Photo_FindSlotA with [$D933], then a photo load (script callback); runs on its screen (03:03) in the core replays
; (trace/entry_modes_kitty.csv); code read
Album_ObjLoadSlot::
    ; Is there a photo at this place of the album?
    push hl                                       ; $637A
    ld a, [wMode03_State02_D933]                  ; $637B
    ld b, BANK(Photo_FindSlotA)                   ; $637E
    ld hl, Photo_FindSlotA                        ; $6380
    call Far_CallKeepA                            ; $6383
    jr c, jr_002_63a1                             ; $6386

    ; Yes: its thumbnail, its frame number and its comment.
    ld b, BANK(Photo_LoadThumbToVram)             ; $6388
    ld hl, Photo_LoadThumbToVram                  ; $638A
    call Far_CallKeepA                            ; $638D
    ld a, [wSlotTagBorder]                        ; $6390
    ld [wMode06_State00_D931], a                  ; $6393
    ld b, BANK(Text_DrawSmallLine)                ; $6396
    ld hl, Text_DrawSmallLine                     ; $6398
    call Far_Call                                 ; $639B
    pop hl                                        ; $639E
    scf                                           ; $639F
    ret                                           ; $63A0


    ; No: the empty thumbnail and a blank comment.
jr_002_63a1:
    ld a, $01                                     ; $63A1
    call Photo_LoadEmptyThumb                     ; $63A3
    ld a, $00                                     ; $63A6
    ld [wMode06_State00_D931], a                  ; $63A8
    ld b, BANK(Text_DrawSmallLine)                ; $63AB
    ld hl, Text_DrawSmallLine                     ; $63AD
    call Far_Call                                 ; $63B0
    pop hl                                        ; $63B3
    scf                                           ; $63B4
    ret                                           ; $63B5



; ================================================================================================================
; ObjScript_02_63B6_Mode03_ViewAlbum_State03
; -- cross-references, generated from the code --
; Data: 190 bytes
; Shown on: mode $03 state $02 (View photos: album)
; Address taken by: Jump_005_7269
; ================================================================================================================
; C: read in the runs by ObjCmd_CopyAtLine20, Object_RunAll, Object_CreateWithParam; first read on the screen
; Mode03_ViewAlbum_State03 (trace/read_screens_kitty*.npz); kind OAM from the evidence of tools/kitty_layout_kinds.py
ObjScript_02_63B6_Mode03_ViewAlbum_State03::
    dw ObjCmd_CopyAtLine20
    db $01, $00, $00, $7c, $00, $98, $40, $02, $1f
    dw Album_ObjDrawIndexB
    dw ObjCmd_CopyAtLine20
    db $01, $00, $00, $78, $00, $98, $40, $02, $1f
    dw ObjCmd_CopyAtLine20
    db $01, $00, $40, $7a, $00, $98, $40, $02, $1c
    dw ObjCmd_CopyAtLine20
    db $01, $00, $40, $76, $00, $98, $40, $02, $1c
    dw ObjCmd_CopyAtLine20
    db $01, $00, $40, $72, $00, $98, $40, $02, $1c
    dw ObjCmd_CopyAtLine20
    db $01, $00, $40, $6e, $00, $98, $40, $02, $1c
    dw Album_ObjLoadSlot
    dw ObjCmd_Wait
    db $01, $00
    dw ObjCmd_CopyAtLine20
    db $01, $00, $40, $5e, $00, $98, $00, $04, $22
    dw Obj_UnblockKeysShowWindow
    dw ObjCmd_End
    dw ObjScript_02_63B6_Mode03_ViewAlbum_State03
    dw Obj_NullCallback
    dw Obj_BlockKeysHideWindow
    dw ObjCmd_CopyAtLine20
    db $01, $00, $40, $6e, $00, $98, $40, $02, $1c
    dw Album_ObjDrawIndexB
    dw Album_ObjLoadSlot
    dw ObjCmd_Wait
    db $01, $00
    dw ObjCmd_CopyAtLine20
    db $01, $00, $40, $72, $00, $98, $40, $02, $1c
    dw ObjCmd_CopyAtLine20
    db $01, $00, $40, $76, $00, $98, $40, $02, $1c
    dw ObjCmd_CopyAtLine20
    db $01, $00, $40, $7a, $00, $98, $40, $02, $1c
    dw ObjCmd_CopyAtLine20
    db $01, $00, $00, $78, $00, $98, $40, $02, $1f
    dw ObjCmd_CopyAtLine20
    db $01, $00, $00, $7c, $00, $98, $40, $02, $1f
    dw ObjCmd_CopyAtLine20
    db $01, $00, $40, $5e, $00, $98, $00, $04, $22
    dw Obj_UnblockKeysShowWindow
    dw ObjCmd_End
    dw ObjScript_02_63B6_Mode03_ViewAlbum_State03 + $5F
    dw Obj_NullCallback
    dw Obj_BlockKeysHideWindow


; ================================================================================================================
; Album_ObjEndOnLeftRight
; Ends on Left / Right.
; -- cross-references, generated from the code --
; Reads: wKeysNewRepeat
; Listed in: ObjScript_02_648E_Mode03_ViewAlbum_State05
; ================================================================================================================
; C: ends on Left / Right
Album_ObjEndOnLeftRight::
    ld a, [wKeysNewRepeat]                        ; $6474
    and PADF_RIGHT | PADF_LEFT                    ; $6477
    jp nz, Obj_End                                ; $6479

    ret                                           ; $647C



; ================================================================================================================
; Album_ObjFollowDAA6
; Follows $DAA6 into $D936 and redraws (00:0924).
; -- cross-references, generated from the code --
; Calls: FrameRec_LoadDefault
; Reads: wSlotTagBorder
; Takes the address of: wAlbum_ObjFollowDAA6_D936
; Listed in: ObjScript_02_648E_Mode03_ViewAlbum_State05
; ================================================================================================================
; C: follows $DAA6 into $D936 and redraws (00:0924); runs on its screen (03:05) in the core replays
; (trace/entry_modes_kitty.csv); code read
Album_ObjFollowDAA6::
    push hl                                       ; $647D
    ld hl, wAlbum_ObjFollowDAA6_D936              ; $647E
    ld a, [wSlotTagBorder]                        ; $6481
    cp [hl]                                       ; $6484
    jr z, jr_002_648b                             ; $6485

    ld [hl], a                                    ; $6487
    call FrameRec_LoadDefault                     ; $6488

jr_002_648b:
    pop hl                                        ; $648B
    scf                                           ; $648C
    ret                                           ; $648D



; ================================================================================================================
; ObjScript_02_648E_Mode03_ViewAlbum_State05
; -- cross-references, generated from the code --
; Data: 14 bytes
; Shown on: mode $03 state $05
; Address taken by: Mode03_State05
; ================================================================================================================
; C: read in the runs by Object_RunAll, Object_CreateWithParam; first read on the screen Mode03_ViewAlbum_State05
; (trace/read_screens_kitty*.npz); kind OAM from the evidence of tools/kitty_layout_kinds.py
ObjScript_02_648E_Mode03_ViewAlbum_State05::
    db $14, $80, $00, $00
    dw Album_ObjFollowDAA6
    dw ObjCmd_End
    dw ObjScript_02_648E_Mode03_ViewAlbum_State05
    dw Album_ObjEndOnLeftRight
    dw Obj_NullCallback


; ================================================================================================================
; Printing_ObjWaitAorStart
; Unless the keys are blocked ($D8D4), A or Start ($D8D9 & 9) ends the wait (hFFC9 = 1, callback cleared); in an
; object script of the printing screens (02:6576), runs in mode $06 state $04.
; -- cross-references, generated from the code --
; Reads: wFadeRunning, wKeysNew, wKeysNewRepeat
; Writes: hObject_RunAll_FFC9, hObject_RunAll_FFCA
; Listed in: ObjScript_02_6518_Mode06_Printing_State05
; ================================================================================================================
; C: unless the keys are blocked ($D8D4), A or Start ($D8D9 & 9) ends the wait (hFFC9 = 1, callback cleared); in an
; object script of the printing screens (02:6576), runs in mode $06 state $04
Printing_ObjWaitAorStart::
    ; Nothing during a fade.
    ld a, [wFadeRunning]                          ; $649C
    and a                                         ; $649F
    ret nz                                        ; $64A0

    ; A or START ends the wait.
    ld a, [wKeysNew]                              ; $64A1
    and PADF_A | PADF_START                       ; $64A4
    jr z, jr_002_64b2                             ; $64A6

    ld a, $01                                     ; $64A8
    ldh [hObject_RunAll_FFC9], a                  ; $64AA
    xor a                                         ; $64AC
    ldh [hObject_RunAll_FFCA], a                  ; $64AD
    jp Obj_ClearCallback                          ; $64AF


    ; UP or DOWN: the other script.
jr_002_64b2:
    ld a, [wKeysNewRepeat]                        ; $64B2
    and PADF_UP | PADF_DOWN                       ; $64B5
    ld de, ObjScript_02_7FBA_Puzzle15_ObjWaitMove + $6 ; $64B7
    jp nz, Jump_000_2205                          ; $64BA


; ================================================================================================================
; Printing_ObjWaitAorStart_64BD
; -- cross-references, generated from the code --
; Reads: wKeysNewRepeat
; Listed in: ObjScript_02_6518_Mode06_Printing_State05
; ================================================================================================================
Printing_ObjWaitAorStart_64BD:
    ld a, [wKeysNewRepeat]                        ; $64BD
    and PADF_RIGHT | PADF_LEFT                    ; $64C0
    ld de, ObjScript_02_7FBA_Puzzle15_ObjWaitMove + $6 ; $64C2
    jp nz, Jump_000_2205                          ; $64C5

    ret                                           ; $64C8



; ================================================================================================================
; Obj_ShowBgClearD8E0
; $D8D3 bit 6 cleared, $D8E0 = 0.
; -- cross-references, generated from the code --
; Writes: wObjResult
; Takes the address of: wMode06_State0E_D8D3
; Listed in: ObjScript_02_6518_Mode06_Printing_State05
; ================================================================================================================
; C: $D8D3 bit 6 cleared, $D8E0 = 0
Obj_ShowBgClearD8E0::
    ld hl, wMode06_State0E_D8D3                   ; $64C9
    res 6, [hl]                                   ; $64CC
    xor a                                         ; $64CE
    ld [wObjResult], a                            ; $64CF
    ret                                           ; $64D2



; ================================================================================================================
; Printing_ObjToState05
; State 5, $D8E0 = 2 (script callback).
; -- cross-references, generated from the code --
; Writes: hState, wObjResult
; Listed in: ObjScript_02_6518_Mode06_Printing_State05
; ================================================================================================================
; C: state 5, $D8E0 = 2 (script callback)
Printing_ObjToState05::
    ld a, $05                                     ; $64D3
    ldh [hState], a                               ; $64D5
    ld a, $02                                     ; $64D7
    ld [wObjResult], a                            ; $64D9
    scf                                           ; $64DC
    ret                                           ; $64DD



; ================================================================================================================
; Printing_ObjCall1918
; 00:1918 (script callback).
; -- cross-references, generated from the code --
; Calls: Stat_SetTileToggleAt4F
; Listed in: ObjScript_02_6518_Mode06_Printing_State05
; ================================================================================================================
; C: 00:1918 (script callback); runs on its screen (06:05) in the core replays (trace/entry_modes_kitty.csv); code
; read
Printing_ObjCall1918::
    push hl                                       ; $64DE
    call Stat_SetTileToggleAt4F                   ; $64DF
    pop hl                                        ; $64E2
    scf                                           ; $64E3
    ret                                           ; $64E4



; ================================================================================================================
; Printing_ObjPhotoToVram
; $C000 into tiles $9000 ($800) and $C800 into $8000 (script callback).
; -- cross-references, generated from the code --
; Calls: Vram_CopyHBlank, Vram_CopyHBlankFar
; Listed in: ObjScript_02_6518_Mode06_Printing_State05
; ================================================================================================================
; C: $C000 into tiles $9000 ($800) and $C800 into $8000 (script callback)
Printing_ObjPhotoToVram::
    ; The picture, in two blocks of tiles.
    push hl                                       ; $64E5
    ld de, $c000                                  ; $64E6
    ld hl, $9000                                  ; $64E9
    ld bc, $0800                                  ; $64EC
    call Vram_CopyHBlank                          ; $64EF
    ld de, $c800                                  ; $64F2
    ld hl, $8000                                  ; $64F5
    ld bc, $0600                                  ; $64F8
    call Vram_CopyHBlank                          ; $64FB

    ; Its map.
    ld de, Map_20_7C00_Mode06_Printing_State07    ; $64FE
    ld a, $20                                     ; $6501
    ld hl, $9882                                  ; $6503
    ld bc, $01c0                                  ; $6506
    call Vram_CopyHBlankFar                       ; $6509
    pop hl                                        ; $650C
    scf                                           ; $650D
    ret                                           ; $650E



; ================================================================================================================
; Obj_SetD8D3Bit6
; $D8D3 bit 6 set (script callback).
; -- cross-references, generated from the code --
; Takes the address of: wMode06_State0E_D8D3
; Listed in: ObjScript_02_6518_Mode06_Printing_State05
; ================================================================================================================
; C: $D8D3 bit 6 set (script callback)
Obj_SetD8D3Bit6::
    push hl                                       ; $650F
    ld hl, wMode06_State0E_D8D3                   ; $6510
    set 6, [hl]                                   ; $6513
    pop hl                                        ; $6515
    scf                                           ; $6516
    ret                                           ; $6517



; ================================================================================================================
; ObjScript_02_6518_Mode06_Printing_State05
; -- cross-references, generated from the code --
; Data: 98 bytes
; Shown on: mode $06 state $02, mode $06 state $07
; Address taken by: Mode06_State02, Mode06_State07
; ================================================================================================================
; C: read in the runs by ObjCmd_CopyAtLine20, Object_RunAll, Object_CreateWithParam; first read on the screen
; Mode06_Printing_State05 (trace/read_screens_kitty*.npz); kind OAM from the evidence of tools/kitty_layout_kinds.py
ObjScript_02_6518_Mode06_Printing_State05::
    db $96, $80, $00, $00
    dw Printing_ObjToState05
    dw ObjCmd_SetCallback
    dw Printing_ObjWaitAorStart_64BD
    dw ObjCmd_Sound
    db $01, $02
    dw ObjCmd_CopyAtLine20
    db $00, $00, $20, $78, $42, $98, $20, $01, $20
    dw ObjCmd_CopyAtLine20
    db $01, $00, $20, $7a, $62, $99, $20, $01, $20
    dw ObjCmd_CopyAtLine20
    db $00, $00, $40, $78, $42, $98, $20, $01, $20
    dw ObjCmd_CopyAtLine20
    db $01, $00, $e0, $79, $62, $99, $20, $01, $20
    dw ObjCmd_CopyAtLine20
    db $00, $00, $60, $78, $42, $98, $20, $01, $20
    dw ObjCmd_CopyAtLine20
    db $01, $00, $80, $79, $62, $99, $20, $01, $20
    dw Printing_ObjCall1918
    dw ObjCmd_Wait
    db $01, $00
    dw Printing_ObjPhotoToVram
    dw Obj_SetD8D3Bit6
    dw ObjCmd_End
    dw ObjScript_02_6518_Mode06_Printing_State05
    dw Printing_ObjWaitAorStart
    dw Obj_ShowBgClearD8E0


; ================================================================================================================
; Obj_Ret657A
; An object callback that only returns.
; -- cross-references, generated from the code --
; Listed in: ObjScript_02_659A_Mode06_Printing_State08
; ================================================================================================================
; C: ret
Obj_Ret657A::
    ret                                           ; $657A



; ================================================================================================================
; Printing_ObjCall1A80
; 00:1A80 (script callback).
; -- cross-references, generated from the code --
; Calls: Stat_SetTileToggleAt27
; Listed in: ObjScript_02_659A_Mode06_Printing_State08
; ================================================================================================================
; C: 00:1A80 (script callback); runs on its screen (06:08 06:09) in the core replays (trace/entry_modes_kitty.csv);
; code read
Printing_ObjCall1A80::
    push hl                                       ; $657B
    call Stat_SetTileToggleAt27                   ; $657C
    pop hl                                        ; $657F
    scf                                           ; $6580
    ret                                           ; $6581



; ================================================================================================================
; Printing_ObjFrameTiles
; PrintFrame_LoadTiles with [$D935] (script callback).
; -- cross-references, generated from the code --
; Calls: Far_CallKeepA
; Reads: wPrintFrame_Next_D935
; Listed in: ObjScript_02_659A_Mode06_Printing_State08
; ================================================================================================================
; C: PrintFrame_LoadTiles with [$D935] (script callback)
Printing_ObjFrameTiles::
    push hl                                       ; $6582
    ld a, [wPrintFrame_Next_D935]                 ; $6583
    ld b, BANK(PrintFrame_LoadTiles)              ; $6586
    ld hl, PrintFrame_LoadTiles                   ; $6588
    call Far_CallKeepA                            ; $658B
    pop hl                                        ; $658E
    scf                                           ; $658F
    ret                                           ; $6590



; ================================================================================================================
; Obj_ClearD8D3Bit6
; $D8D3 bit 6 cleared (script callback).
; -- cross-references, generated from the code --
; Takes the address of: wMode06_State0E_D8D3
; Listed in: ObjScript_02_659A_Mode06_Printing_State08
; ================================================================================================================
; C: $D8D3 bit 6 cleared (script callback)
Obj_ClearD8D3Bit6::
    push hl                                       ; $6591
    ld hl, wMode06_State0E_D8D3                   ; $6592
    res 6, [hl]                                   ; $6595
    pop hl                                        ; $6597
    scf                                           ; $6598
    ret                                           ; $6599



; ================================================================================================================
; ObjScript_02_659A_Mode06_Printing_State08
; -- cross-references, generated from the code --
; Data: 103 bytes
; Shown on: mode $06 state $06 (Printing: the photo in the wild frame (A prints))
; Address taken by: Mode06_State06
; ================================================================================================================
; C: read in the runs by ObjCmd_CopyAtLine20, Object_RunAll, Object_CreateWithParam; first read on the screen
; Mode06_Printing_State08 (trace/read_screens_kitty*.npz); kind OAM from the evidence of tools/kitty_layout_kinds.py
ObjScript_02_659A_Mode06_Printing_State08::
    dw ObjCmd_CopyAtLine20
    db $00, $00, $a0, $78, $82, $98, $c0, $01, $20
    dw Printing_ObjCall1A80
    dw ObjCmd_Wait
    db $01, $00
    dw Printing_ObjFrameTiles
    dw ObjCmd_Wait
    db $01, $00
    dw ObjCmd_Sound
    db $04, $03
    dw ObjCmd_CopyAtLine20
    db $00, $00, $40, $78, $42, $98, $20, $01, $20
    dw ObjCmd_CopyAtLine20
    db $01, $00, $e0, $79, $62, $99, $20, $01, $20
    dw ObjCmd_CopyAtLine20
    db $00, $00, $20, $78, $42, $98, $20, $01, $20
    dw ObjCmd_CopyAtLine20
    db $01, $00, $20, $7a, $62, $99, $20, $01, $20
    dw ObjCmd_CopyAtLine20
    db $00, $00, $00, $78, $42, $98, $20, $01, $20
    dw ObjCmd_CopyAtLine20
    db $01, $00, $60, $7a, $62, $99, $20, $01, $20
    dw Obj_ClearD8D3Bit6
    dw ObjCmd_End
    dw ObjScript_02_659A_Mode06_Printing_State08
    dw Obj_NullCallback
    dw Obj_Ret657A


; ================================================================================================================
; Obj_CallClearD882Bit4
; Calls the word at HL, then $D882 bit 4 cleared (script callback).
; -- cross-references, generated from the code --
; Calls: Call_HL
; Takes the address of: wLcdcShadow
; Listed in: ObjScript_02_6663_Mode06_Printing_State07
; ================================================================================================================
; C: calls the word at HL, then $D882 bit 4 cleared (script callback)
Obj_CallClearD882Bit4::
    push hl                                       ; $6601
    ld a, [hl+]                                   ; $6602
    ld h, [hl]                                    ; $6603
    ld l, a                                       ; $6604
    call Call_HL                                  ; $6605
    ld hl, wLcdcShadow                            ; $6608
    res 4, [hl]                                   ; $660B
    pop hl                                        ; $660D
    inc hl                                        ; $660E
    inc hl                                        ; $660F
    scf                                           ; $6610
    ret                                           ; $6611



; ================================================================================================================
; Obj_CallSetD882Bit4
; Calls the word at HL, then $D882 bit 4 set (script callback).
; -- cross-references, generated from the code --
; Calls: Call_HL
; Takes the address of: wLcdcShadow
; Listed in: ObjScript_02_6663_Mode06_Printing_State07
; ================================================================================================================
; C: calls the word at HL, then $D882 bit 4 set (script callback)
Obj_CallSetD882Bit4::
    push hl                                       ; $6612
    ld a, [hl+]                                   ; $6613
    ld h, [hl]                                    ; $6614
    ld l, a                                       ; $6615
    call Call_HL                                  ; $6616
    ld hl, wLcdcShadow                            ; $6619
    set 4, [hl]                                   ; $661C
    pop hl                                        ; $661E
    inc hl                                        ; $661F
    inc hl                                        ; $6620
    scf                                           ; $6621
    ret                                           ; $6622



; ================================================================================================================
; PrintFrame_Next
; $D935 + 1, wrapping at 6 (script callback).
; -- cross-references, generated from the code --
; Calls: Far_CallKeepA
; Reads: wPrintFrame_Next_D935
; Writes: wPrintFrame_Next_D935
; Listed in: ObjScript_02_6663_Mode06_Printing_State07
; ================================================================================================================
; C: $D935 + 1, wrapping at 6 (script callback)
PrintFrame_Next::
    ; The next of the six frames, then the first again.
    push hl                                       ; $6623
    ld a, [wPrintFrame_Next_D935]                 ; $6624
    inc a                                         ; $6627
    cp $06                                        ; $6628
    jr nz, jr_002_662d                            ; $662A

    xor a                                         ; $662C

    ; Its tiles.
jr_002_662d:
    ld [wPrintFrame_Next_D935], a                 ; $662D
    ld a, [wPrintFrame_Next_D935]                 ; $6630
    ld b, BANK(PrintFrame_LoadTiles)              ; $6633
    ld hl, PrintFrame_LoadTiles                   ; $6635
    call Far_CallKeepA                            ; $6638
    pop hl                                        ; $663B
    scf                                           ; $663C
    ret                                           ; $663D



; ================================================================================================================
; PrintFrame_Prev
; $D935 - 1, wrapping to 5 (script callback).
; -- cross-references, generated from the code --
; Calls: Far_CallKeepA
; Reads: wPrintFrame_Next_D935
; Writes: wPrintFrame_Next_D935
; Listed in: ObjScript_02_6663_Mode06_Printing_State07
; ================================================================================================================
; C: $D935 - 1, wrapping to 5 (script callback)
PrintFrame_Prev::
    ; The previous of the six frames, then the last again.
    push hl                                       ; $663E
    ld a, [wPrintFrame_Next_D935]                 ; $663F
    dec a                                         ; $6642
    cp $ff                                        ; $6643
    jr nz, jr_002_6649                            ; $6645

    ld a, $05                                     ; $6647

    ; Its tiles.
jr_002_6649:
    ld [wPrintFrame_Next_D935], a                 ; $6649
    ld a, [wPrintFrame_Next_D935]                 ; $664C
    ld b, BANK(PrintFrame_LoadTiles)              ; $664F
    ld hl, PrintFrame_LoadTiles                   ; $6651
    call Far_CallKeepA                            ; $6654
    pop hl                                        ; $6657
    scf                                           ; $6658
    ret                                           ; $6659



; ================================================================================================================
; Obj_SetD8D3Bit7
; $D8D3 bit 7 set (script callback).
; -- cross-references, generated from the code --
; Takes the address of: wMode06_State0E_D8D3
; Listed in: ObjScript_02_6663_Mode06_Printing_State07
; ================================================================================================================
; C: $D8D3 bit 7 set (script callback)
Obj_SetD8D3Bit7::
    push hl                                       ; $665A
    ld hl, wMode06_State0E_D8D3                   ; $665B
    set 7, [hl]                                   ; $665E
    pop hl                                        ; $6660
    scf                                           ; $6661
    ret                                           ; $6662



; ================================================================================================================
; ObjScript_02_6663_Mode06_Printing_State07
; -- cross-references, generated from the code --
; Data: 994 bytes
; Shown on: mode $06 state $04 (Printing: choose a wild frame (six; Up / Down)), mode $06 state $08, mode $06
;     state $09
; Listed in: ObjScript_02_6A59_Mode06_Printing_State08
; ================================================================================================================
; C: read in the runs by ObjCmd_CopyAtLine20, Object_RunAll, Obj_CallClearD882Bit4; first read on the screen
; Mode06_Printing_State07 (trace/read_screens_kitty*.npz); kind OAM from the evidence of tools/kitty_layout_kinds.py
ObjScript_02_6663_Mode06_Printing_State07::
    dw ObjCmd_Sound
    db $09, $00
    dw Obj_CallClearD882Bit4
    dw Stat_SetTileToggleAt37
    dw ObjCmd_CopyAtLine20
    db $00, $00, $c0, $7d, $42, $98, $40, $00, $20
    dw ObjCmd_CopyAtLine20
    db $00, $00, $00, $78, $82, $98, $20, $01, $20
    dw ObjCmd_CopyAtLine20
    db $01, $00, $60, $7a, $a2, $99, $e0, $00, $20
    dw Obj_CallClearD882Bit4
    dw Stat_SetTileToggleAt47
    dw ObjCmd_CopyAtLine20
    db $00, $00, $c0, $7d, $42, $98, $80, $00, $20
    dw ObjCmd_CopyAtLine20
    db $00, $00, $00, $78, $c2, $98, $20, $01, $20
    dw ObjCmd_CopyAtLine20
    db $01, $00, $60, $7a, $e2, $99, $a0, $00, $20
    dw Obj_CallClearD882Bit4
    dw Stat_SetTileToggleAt57
    dw ObjCmd_CopyAtLine20
    db $00, $00, $c0, $7d, $42, $98, $c0, $00, $20
    dw ObjCmd_CopyAtLine20
    db $00, $00, $00, $78, $02, $99, $20, $01, $20
    dw ObjCmd_CopyAtLine20
    db $01, $00, $60, $7a, $22, $9a, $60, $00, $20
    dw Obj_CallClearD882Bit4
    dw Stat_SetTileToggleAt67
    dw ObjCmd_CopyAtLine20
    db $00, $00, $c0, $7d, $42, $98, $00, $01, $20
    dw ObjCmd_CopyAtLine20
    db $00, $00, $00, $78, $42, $99, $20, $01, $20
    dw ObjCmd_CopyAtLine20
    db $01, $00, $60, $7a, $62, $9a, $20, $00, $20
    dw Obj_CallClearD882Bit4
    dw Stat_SetIdle
    dw ObjCmd_CopyAtLine20
    db $00, $00, $c0, $7d, $42, $98, $40, $01, $20
    dw ObjCmd_CopyAtLine20
    db $01, $00, $00, $78, $82, $99, $00, $01, $20
    dw ObjCmd_CopyAtLine20
    db $00, $00, $c0, $7d, $42, $98, $80, $01, $20
    dw ObjCmd_CopyAtLine20
    db $01, $00, $00, $78, $c2, $99, $c0, $00, $20
    dw ObjCmd_CopyAtLine20
    db $00, $00, $c0, $7d, $42, $98, $c0, $01, $20
    dw ObjCmd_CopyAtLine20
    db $01, $00, $00, $78, $02, $9a, $80, $00, $20
    dw ObjCmd_CopyAtLine20
    db $00, $00, $c0, $7d, $42, $98, $00, $02, $20
    dw ObjCmd_CopyAtLine20
    db $01, $00, $00, $78, $42, $9a, $40, $00, $20
    dw ObjCmd_CopyAtLine20
    db $01, $00, $c0, $7d, $42, $98, $40, $02, $20
    dw PrintFrame_Next
    dw Obj_CallSetD882Bit4
    dw Stat_SetIdle
    dw ObjCmd_CopyAtLine20
    db $00, $00, $40, $7b, $42, $98, $40, $00, $20
    dw ObjCmd_CopyAtLine20
    db $01, $00, $c0, $7d, $82, $98, $00, $02, $20
    dw ObjCmd_CopyAtLine20
    db $00, $00, $00, $7b, $42, $98, $80, $00, $20
    dw ObjCmd_CopyAtLine20
    db $01, $00, $c0, $7d, $c2, $98, $c0, $01, $20
    dw ObjCmd_CopyAtLine20
    db $00, $00, $c0, $7a, $42, $98, $c0, $00, $20
    dw ObjCmd_CopyAtLine20
    db $01, $00, $c0, $7d, $02, $99, $80, $01, $20
    dw ObjCmd_CopyAtLine20
    db $00, $00, $80, $7a, $42, $98, $00, $01, $20
    dw ObjCmd_CopyAtLine20
    db $01, $00, $c0, $7d, $42, $99, $40, $01, $20
    dw ObjCmd_CopyAtLine20
    db $00, $00, $40, $7a, $42, $98, $40, $01, $20
    dw ObjCmd_CopyAtLine20
    db $01, $00, $c0, $7d, $82, $99, $00, $01, $20
    dw ObjCmd_CopyAtLine20
    db $00, $00, $00, $7a, $42, $98, $80, $01, $20
    dw ObjCmd_CopyAtLine20
    db $01, $00, $c0, $7d, $c2, $99, $c0, $00, $20
    dw Obj_CallClearD882Bit4
    dw Stat_SetTileToggleAt17
    dw ObjCmd_CopyAtLine20
    db $00, $00, $80, $78, $42, $98, $a0, $00, $20
    dw ObjCmd_CopyAtLine20
    db $00, $00, $60, $7a, $e2, $98, $20, $01, $20
    dw ObjCmd_CopyAtLine20
    db $01, $00, $c0, $7d, $02, $9a, $80, $00, $20
    dw Obj_CallClearD882Bit4
    dw Stat_SetTileToggleAt27
    dw ObjCmd_CopyAtLine20
    db $00, $00, $40, $78, $42, $98, $e0, $00, $20
    dw ObjCmd_CopyAtLine20
    db $00, $00, $60, $7a, $22, $99, $20, $01, $20
    dw ObjCmd_CopyAtLine20
    db $01, $00, $c0, $7d, $42, $9a, $40, $00, $20
    dw Obj_CallClearD882Bit4
    dw Stat_SetTileToggleAt37
    dw ObjCmd_CopyAtLine20
    db $00, $00, $00, $78, $42, $98, $20, $01, $20
    dw ObjCmd_CopyAtLine20
    db $01, $00, $60, $7a, $62, $99, $20, $01, $20
    dw Obj_SetD8D3Bit7
    dw ObjCmd_End
    dw ObjCmd_Sound
    db $09, $00
    dw Obj_CallClearD882Bit4
    dw Stat_SetTileToggleAt27
    dw ObjCmd_CopyAtLine20
    db $00, $00, $40, $78, $42, $98, $e0, $00, $20
    dw ObjCmd_CopyAtLine20
    db $00, $00, $60, $7a, $22, $99, $20, $01, $20
    dw ObjCmd_CopyAtLine20
    db $01, $00, $c0, $7d, $42, $9a, $40, $00, $20
    dw Obj_CallClearD882Bit4
    dw Stat_SetTileToggleAt17
    dw ObjCmd_CopyAtLine20
    db $00, $00, $80, $78, $42, $98, $a0, $00, $20
    dw ObjCmd_CopyAtLine20
    db $00, $00, $60, $7a, $e2, $98, $20, $01, $20
    dw ObjCmd_CopyAtLine20
    db $01, $00, $c0, $7d, $02, $9a, $80, $00, $20
    dw Obj_CallSetD882Bit4
    dw Stat_SetIdle
    dw ObjCmd_CopyAtLine20
    db $00, $00, $00, $7a, $42, $98, $80, $01, $20
    dw ObjCmd_CopyAtLine20
    db $01, $00, $c0, $7d, $c2, $99, $c0, $00, $20
    dw ObjCmd_CopyAtLine20
    db $00, $00, $40, $7a, $42, $98, $40, $01, $20
    dw ObjCmd_CopyAtLine20
    db $01, $00, $c0, $7d, $82, $99, $00, $01, $20
    dw ObjCmd_CopyAtLine20
    db $00, $00, $80, $7a, $42, $98, $00, $01, $20
    dw ObjCmd_CopyAtLine20
    db $01, $00, $c0, $7d, $42, $99, $40, $01, $20
    dw ObjCmd_CopyAtLine20
    db $00, $00, $c0, $7a, $42, $98, $c0, $00, $20
    dw ObjCmd_CopyAtLine20
    db $01, $00, $c0, $7d, $02, $99, $80, $01, $20
    dw ObjCmd_CopyAtLine20
    db $00, $00, $00, $7b, $42, $98, $80, $00, $20
    dw ObjCmd_CopyAtLine20
    db $01, $00, $c0, $7d, $c2, $98, $c0, $01, $20
    dw ObjCmd_CopyAtLine20
    db $00, $00, $40, $7b, $42, $98, $40, $00, $20
    dw ObjCmd_CopyAtLine20
    db $01, $00, $c0, $7d, $82, $98, $00, $02, $20
    dw ObjCmd_CopyAtLine20
    db $01, $00, $c0, $7d, $42, $98, $40, $02, $20
    dw PrintFrame_Prev
    dw Obj_CallClearD882Bit4
    dw Stat_SetIdle
    dw ObjCmd_CopyAtLine20
    db $00, $00, $c0, $7d, $42, $98, $00, $02, $20
    dw ObjCmd_CopyAtLine20
    db $01, $00, $00, $78, $42, $9a, $40, $00, $20
    dw ObjCmd_CopyAtLine20
    db $00, $00, $c0, $7d, $42, $98, $c0, $01, $20
    dw ObjCmd_CopyAtLine20
    db $01, $00, $00, $78, $02, $9a, $80, $00, $20
    dw ObjCmd_CopyAtLine20
    db $00, $00, $c0, $7d, $42, $98, $80, $01, $20
    dw ObjCmd_CopyAtLine20
    db $01, $00, $00, $78, $c2, $99, $c0, $00, $20
    dw ObjCmd_CopyAtLine20
    db $00, $00, $c0, $7d, $42, $98, $40, $01, $20
    dw ObjCmd_CopyAtLine20
    db $01, $00, $00, $78, $82, $99, $00, $01, $20
    dw Obj_CallClearD882Bit4
    dw Stat_SetTileToggleAt67
    dw ObjCmd_CopyAtLine20
    db $00, $00, $c0, $7d, $42, $98, $00, $01, $20
    dw ObjCmd_CopyAtLine20
    db $00, $00, $00, $78, $42, $99, $20, $01, $20
    dw ObjCmd_CopyAtLine20
    db $01, $00, $60, $7a, $62, $9a, $20, $00, $20
    dw Obj_CallClearD882Bit4
    dw Stat_SetTileToggleAt57
    dw ObjCmd_CopyAtLine20
    db $00, $00, $c0, $7d, $42, $98, $c0, $00, $20
    dw ObjCmd_CopyAtLine20
    db $00, $00, $00, $78, $02, $99, $20, $01, $20
    dw ObjCmd_CopyAtLine20
    db $01, $00, $60, $7a, $22, $9a, $60, $00, $20
    dw Obj_CallClearD882Bit4
    dw Stat_SetTileToggleAt47
    dw ObjCmd_CopyAtLine20
    db $00, $00, $c0, $7d, $42, $98, $80, $00, $20
    dw ObjCmd_CopyAtLine20
    db $00, $00, $00, $78, $c2, $98, $20, $01, $20
    dw ObjCmd_CopyAtLine20
    db $01, $00, $60, $7a, $e2, $99, $a0, $00, $20
    dw Obj_CallClearD882Bit4
    dw Stat_SetTileToggleAt37
    dw ObjCmd_CopyAtLine20
    db $00, $00, $c0, $7d, $42, $98, $40, $00, $20
    dw ObjCmd_CopyAtLine20
    db $00, $00, $00, $78, $82, $98, $20, $01, $20
    dw ObjCmd_CopyAtLine20
    db $01, $00, $60, $7a, $a2, $99, $e0, $00, $20
    dw Obj_CallClearD882Bit4
    dw Stat_SetTileToggleAt37
    dw ObjCmd_CopyAtLine20
    db $00, $00, $00, $78, $42, $98, $20, $01, $20
    dw ObjCmd_CopyAtLine20
    db $01, $00, $60, $7a, $62, $99, $20, $01, $20
    dw Obj_SetD8D3Bit7
    dw ObjCmd_End


; ================================================================================================================
; PrintFrame_Show
; $D8D3 bit 7 cleared, 00:1A80, PrintFrame_LoadTiles with [$D935].
; -- cross-references, generated from the code --
; Calls: Far_CallKeepA, Stat_SetTileToggleAt27
; Reads: wPrintFrame_Next_D935
; Takes the address of: wMode06_State0E_D8D3
; Listed in: ObjScript_02_6A59_Mode06_Printing_State08
; ================================================================================================================
; C: $D8D3 bit 7 cleared, 00:1A80, PrintFrame_LoadTiles with [$D935]; runs on its screen (06:04 06:08) in the core
; replays (trace/entry_modes_kitty.csv); code read
PrintFrame_Show::
    ld hl, wMode06_State0E_D8D3                   ; $6A45
    res 7, [hl]                                   ; $6A48
    call Stat_SetTileToggleAt27                   ; $6A4A
    ld a, [wPrintFrame_Next_D935]                 ; $6A4D
    ld b, BANK(PrintFrame_LoadTiles)              ; $6A50
    ld hl, PrintFrame_LoadTiles                   ; $6A52
    call Far_CallKeepA                            ; $6A55
    ret                                           ; $6A58



; ================================================================================================================
; ObjScript_02_6A59_Mode06_Printing_State08
; -- cross-references, generated from the code --
; Data: 12 bytes
; Shown on: mode $06 state $04 (Printing: choose a wild frame (six; Up / Down)), mode $06 state $08, mode $06
;     state $09
; Address taken by: Mode06_State04, Mode06_State08, Mode06_State09
; ================================================================================================================
; C: read in the runs by Object_CreateWithParam; first read on the screen Mode06_Printing_State08
; (trace/read_screens_kitty*.npz)
ObjScript_02_6A59_Mode06_Printing_State08::
    dw ObjScript_02_6663_Mode06_Printing_State07
    dw Obj_NullCallback
    dw PrintFrame_Show
    dw ObjScript_02_6663_Mode06_Printing_State07 + $1F1
    dw Obj_NullCallback
    dw PrintFrame_Show


; ================================================================================================================
; Stamp_ObjLoadSelected
; Stamp_LoadSelected, $D993 bit 1 cleared (script callback).
; -- cross-references, generated from the code --
; Calls: Far_Call
; Takes the address of: wStamp_ObjPlaceOnStart_D993
; Listed in: ObjScript_02_6C3E_Mode05_StampWindow_State06
; ================================================================================================================
; C: Stamp_LoadSelected, $D993 bit 1 cleared (script callback)
Stamp_ObjLoadSelected::
    push hl                                       ; $6A65
    ld b, BANK(Stamp_LoadSelected)                ; $6A66
    ld hl, Stamp_LoadSelected                     ; $6A68
    call Far_Call                                 ; $6A6B
    ld hl, wStamp_ObjPlaceOnStart_D993            ; $6A6E
    res 1, [hl]                                   ; $6A71
    pop hl                                        ; $6A73
    scf                                           ; $6A74
    ret                                           ; $6A75



; ================================================================================================================
; Stamp_ObjSelectCategory
; Stamp_SelectCategory and Stamp_LoadWindowMapDefault (script callback).
; -- cross-references, generated from the code --
; Calls: Far_Call
; Listed in: ObjScript_02_6C3E_Mode05_StampWindow_State06
; ================================================================================================================
; C: Stamp_SelectCategory and Stamp_LoadWindowMapDefault (script callback)
Stamp_ObjSelectCategory::
    ; The new category, then its window map and its small tiles.
    push hl                                       ; $6A76
    ld b, BANK(Stamp_SelectCategory)              ; $6A77
    ld hl, Stamp_SelectCategory                   ; $6A79
    call Far_Call                                 ; $6A7C
    ld b, BANK(Stamp_LoadWindowMapDefault)        ; $6A7F
    ld hl, Stamp_LoadWindowMapDefault             ; $6A81
    call Far_Call                                 ; $6A84
    ld b, BANK(Stamp_LoadWindowMap)               ; $6A87
    ld hl, Stamp_LoadWindowMap                    ; $6A89
    call Far_Call                                 ; $6A8C
    ld b, BANK(Stamp_LoadSmallTiles)              ; $6A8F
    ld hl, Stamp_LoadSmallTiles                   ; $6A91
    call Far_Call                                 ; $6A94
    pop hl                                        ; $6A97
    scf                                           ; $6A98
    ret                                           ; $6A99



; ================================================================================================================
; Stamp_ObjCursorCallback
; Stamp_CursorCallback.
; -- cross-references, generated from the code --
; Calls: Far_Call
; Listed in: ObjScript_02_6AD4_Mode05_StampWindow_State06
; ================================================================================================================
; C: Stamp_CursorCallback
Stamp_ObjCursorCallback::
    ld b, BANK(Stamp_CursorCallback)              ; $6A9A
    ld hl, Stamp_CursorCallback                   ; $6A9C
    call Far_Call                                 ; $6A9F
    ret                                           ; $6AA2


    db $e5, $e1, $fa, $c2, $d9, $ea, $a9, $d9, $e0, $d2, $fa, $c3, $d9, $ea, $aa, $d9
    db $e0, $d4, $fa, $d8, $d9, $ea, $c4, $d9, $6f, $fa, $d9, $d9, $ea, $c5, $d9, $67
    db $37, $c9, $a3, $6a, $1e, $1f, $40, $45


; ================================================================================================================
; Stamp_ObjSelectCategoryB
; Stamp_SelectCategory.
; -- cross-references, generated from the code --
; Calls: Far_Call
; Listed in: ObjScript_02_6AD4_Mode05_StampWindow_State06
; ================================================================================================================
; C: Stamp_SelectCategory
Stamp_ObjSelectCategoryB::
    ld b, BANK(Stamp_SelectCategory)              ; $6ACB
    ld hl, Stamp_SelectCategory                   ; $6ACD
    call Far_Call                                 ; $6AD0
    ret                                           ; $6AD3



; ================================================================================================================
; ObjScript_02_6AD4_Mode05_StampWindow_State06
; -- cross-references, generated from the code --
; Data: 6 bytes
; Shown on: mode $05 state $00
; Address taken by: Mode05_State00
; ================================================================================================================
; C: read in the runs by Object_CreateWithParam; first read on the screen Mode05_StampWindow_State06
; (trace/read_screens_kitty*.npz)
ObjScript_02_6AD4_Mode05_StampWindow_State06::
    dw Stamp_ObjCursorCallback + $2B
    dw Stamp_ObjCursorCallback
    dw Stamp_ObjSelectCategoryB


; ================================================================================================================
; Stamp_ObjPlaceOnStart
; Start ($D8D9 bit 3): copies the stamp choice $D996-$D997 into $D9AF.
; -- cross-references, generated from the code --
; Reads: wKeysNew
; Address taken by: Stamp_ObjWaitState06
; Listed in: ObjScript_02_6C3E_Mode05_StampWindow_State06
; ================================================================================================================
; C: Start ($D8D9 bit 3): copies the stamp choice $D996-$D997 into $D9AF ...; runs on its screen (05:06) in the core
; replays (trace/entry_modes_kitty.csv); code read
Stamp_ObjPlaceOnStart::
    ld a, [wKeysNew]                              ; $6ADA

    ; START: the stamp list opens.
    bit PADB_START, a                             ; $6ADD
    jr z, jr_002_6b20                             ; $6ADF


; ================================================================================================================
; Jump_002_6ae1
; -- cross-references, generated from the code --
; Calls: Call_000_2205, Copy_DEtoHL, Far_Call, Obj_SetCallback
; Reads: hCopyReqSrcDstCnt, hKittHost_YesNoCursor_FFD2, hStamp_ObjSlideIn_FFD4, wKeysHeld, wKeysNew,
;     wStamp_CursorUpdate_D996, wStamp_CursorUpdate_D997, wStamp_CursorUpdate_D9A8 (+ 4 more)
; Writes: hCopyReqSrcDstCnt, hState, wSndSfx4, wStamp_CursorUpdate_D9A9, wStamp_CursorUpdate_D9AA,
;     wStamp_ObjPlaceOnStart_D9AB, wStamp_ObjPlaceOnStart_D9AC, wStamp_ObjPlaceOnStart_D9AF (+ 2 more)
; Takes the address of: wStamp_CursorUpdate_D998, wStamp_ObjPlaceOnStart_D993, wStamp_ObjPlaceOnStart_D9B1
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
Jump_002_6ae1:
    ld a, [wStamp_CursorUpdate_D996]              ; $6AE1
    ld [wStamp_ObjPlaceOnStart_D9AF], a           ; $6AE4
    ld a, [wStamp_CursorUpdate_D997]              ; $6AE7
    ld [wStamp_ObjPlaceOnStart_D9B0], a           ; $6AEA
    ld de, wStamp_CursorUpdate_D998               ; $6AED
    ld hl, wStamp_ObjPlaceOnStart_D9B1            ; $6AF0
    ld bc, $0010                                  ; $6AF3
    call Copy_DEtoHL                              ; $6AF6
    ld a, [wStamp_CursorUpdate_D9A8]              ; $6AF9
    ld [wStamp_ObjPlaceOnStart_D9C1], a           ; $6AFC
    ld a, [wStamp_ObjPlaceOnStart_D9C2]           ; $6AFF
    ld [wStamp_CursorUpdate_D9A9], a              ; $6B02
    ld a, [wStamp_ObjPlaceOnStart_D9C3]           ; $6B05
    ld [wStamp_CursorUpdate_D9AA], a              ; $6B08
    ld hl, wStamp_ObjPlaceOnStart_D993            ; $6B0B
    set 0, [hl]                                   ; $6B0E
    ld hl, wStamp_ObjPlaceOnStart_D993            ; $6B10
    set 1, [hl]                                   ; $6B13
    ld de, ObjScript_02_6C3E_Mode05_StampWindow_State06 + $1E ; $6B15
    call Call_000_2205                            ; $6B18
    ld a, $06                                     ; $6B1B
    ldh [hState], a                               ; $6B1D
    ret                                           ; $6B1F


    ; The D-pad held moves the stamp (with speed), kept on the photo (X below $A0, Y below $90).
jr_002_6b20:
    ld a, [wKeysHeld]                             ; $6B20
    and PADF_A | PADF_RIGHT | PADF_LEFT | PADF_UP | PADF_DOWN ; $6B23
    jr nz, jr_002_6b39                            ; $6B25

    ld a, [wKeysNew]                              ; $6B27
    bit PADB_B, a                                 ; $6B2A
    jr z, jr_002_6b39                             ; $6B2C

    ld de, Stamp_ObjWaitState06                   ; $6B2E
    call Obj_SetCallback                          ; $6B31
    ld a, $01                                     ; $6B34
    ldh [hState], a                               ; $6B36
    ret                                           ; $6B38


jr_002_6b39:
    ldh a, [hCopyReqSrcDstCnt]                    ; $6B39
    ld l, a                                       ; $6B3B
    ldh a, [hCopyReqSrcDstCnt + $1]               ; $6B3C
    ld h, a                                       ; $6B3E
    ld a, [wKeysHeld]                             ; $6B3F
    bit PADB_LEFT, a                              ; $6B42
    jr nz, jr_002_6b4f                            ; $6B44

    bit PADB_RIGHT, a                             ; $6B46
    jr nz, jr_002_6b5d                            ; $6B48

    ld hl, $0000                                  ; $6B4A
    jr jr_002_6b69                                ; $6B4D

jr_002_6b4f:
    ld bc, $fff0                                  ; $6b4f: $01 $f0 $ff (a number, not a RAM address: ram_exclude)
    add hl, bc                                    ; $6B52
    ld a, h                                       ; $6B53
    cp $fe                                        ; $6B54
    jr nz, jr_002_6b5b                            ; $6B56

    ld hl, $ff00                                  ; $6B58

jr_002_6b5b:
    jr jr_002_6b69                                ; $6B5B

jr_002_6b5d:
    ld bc, $0010                                  ; $6B5D
    add hl, bc                                    ; $6B60
    ld a, h                                       ; $6B61
    cp $01                                        ; $6B62
    jr nz, jr_002_6b69                            ; $6B64

    ld hl, $0100                                  ; $6B66

jr_002_6b69:
    ld a, l                                       ; $6B69
    ldh [hCopyReqSrcDstCnt], a                    ; $6B6A
    ld a, h                                       ; $6B6C
    ldh [hCopyReqSrcDstCnt + $1], a               ; $6B6D
    ldh a, [hCopyReqSrcDstCnt + $2]               ; $6B6F
    ld l, a                                       ; $6B71
    ldh a, [hCopyReqSrcDstCnt + $3]               ; $6B72
    ld h, a                                       ; $6B74
    ld a, [wKeysHeld]                             ; $6B75
    bit PADB_UP, a                                ; $6B78
    jr nz, jr_002_6b85                            ; $6B7A

    bit PADB_DOWN, a                              ; $6B7C
    jr nz, jr_002_6b93                            ; $6B7E

    ld hl, $0000                                  ; $6B80
    jr jr_002_6b9f                                ; $6B83

jr_002_6b85:
    ld bc, $fff0                                  ; $6b85: $01 $f0 $ff (a number, not a RAM address: ram_exclude)
    add hl, bc                                    ; $6B88
    ld a, h                                       ; $6B89
    cp $fe                                        ; $6B8A
    jr nz, jr_002_6b91                            ; $6B8C

    ld hl, $ff00                                  ; $6B8E

jr_002_6b91:
    jr jr_002_6b9f                                ; $6B91

jr_002_6b93:
    ld bc, $0010                                  ; $6B93
    add hl, bc                                    ; $6B96
    ld a, h                                       ; $6B97
    cp $01                                        ; $6B98
    jr nz, jr_002_6b9f                            ; $6B9A

    ld hl, $0100                                  ; $6B9C

jr_002_6b9f:
    ld a, l                                       ; $6B9F
    ldh [hCopyReqSrcDstCnt + $2], a               ; $6BA0
    ld a, h                                       ; $6BA2
    ldh [hCopyReqSrcDstCnt + $3], a               ; $6BA3
    ld a, [wStamp_ObjPlaceOnStart_D9AD]           ; $6BA5
    ld e, a                                       ; $6BA8
    ldh a, [hKittHost_YesNoCursor_FFD2]           ; $6BA9
    sub e                                         ; $6BAB
    jp c, Jump_002_6ae1                           ; $6BAC

    ldh a, [hKittHost_YesNoCursor_FFD2]           ; $6BAF
    add e                                         ; $6BB1
    cp $a0                                        ; $6BB2
    jp nc, Jump_002_6ae1                          ; $6BB4

    ld a, [wStamp_ObjPlaceOnStart_D9AE]           ; $6BB7
    ld d, a                                       ; $6BBA
    ldh a, [hStamp_ObjSlideIn_FFD4]               ; $6BBB
    sub d                                         ; $6BBD
    jp c, Jump_002_6ae1                           ; $6BBE

    ldh a, [hStamp_ObjSlideIn_FFD4]               ; $6BC1
    add d                                         ; $6BC3
    cp $90                                        ; $6BC4
    jp nc, Jump_002_6ae1                          ; $6BC6

    ld a, [wKeysNew]                              ; $6BC9
    bit PADB_A, a                                 ; $6BCC
    jr z, jr_002_6bee                             ; $6BCE

    push af                                       ; $6BD0

    ; A: the stamp put on the photo, with its sound; the photo marked changed.
    ld a, SFX4_0B                                 ; $6BD1
    ld [wSndSfx4], a                              ; $6BD3
    pop af                                        ; $6BD6
    ld hl, wStamp_ObjPlaceOnStart_D993            ; $6BD7
    set 2, [hl]                                   ; $6BDA
    ldh a, [hKittHost_YesNoCursor_FFD2]           ; $6BDC
    ld [wStamp_ObjPlaceOnStart_D9AB], a           ; $6BDE
    ldh a, [hStamp_ObjSlideIn_FFD4]               ; $6BE1
    ld [wStamp_ObjPlaceOnStart_D9AC], a           ; $6BE3
    ld b, BANK(Stamp_SetBlitArea)                 ; $6BE6
    ld hl, Stamp_SetBlitArea                      ; $6BE8
    call Far_Call                                 ; $6BEB

jr_002_6bee:
    ret                                           ; $6BEE



; ================================================================================================================
; Stamp_ObjWaitState06
; Moves on to 02:6ADA once the state hFF8E is 6.
; -- cross-references, generated from the code --
; Reads: hState
; Address taken by: Jump_002_6ae1
; ================================================================================================================
; C: moves on to 02:6ADA once the state hFF8E is 6
Stamp_ObjWaitState06::
    ldh a, [hState]                               ; $6BEF
    cp $06                                        ; $6BF1
    jr nz, jr_002_6bfb                            ; $6BF3

    ld de, Stamp_ObjPlaceOnStart                  ; $6BF5
    jp Obj_SetCallback                            ; $6BF8


jr_002_6bfb:
    ret                                           ; $6BFB



; ================================================================================================================
; Stamp_ObjStep0
; Restarts the script 02:6C4A when $D994 is 0.
; -- cross-references, generated from the code --
; Reads: wStamp_ObjSlideIn_D994
; Listed in: ObjScript_02_6C3E_Mode05_StampWindow_State06
; ================================================================================================================
; C: restarts the script 02:6C4A when $D994 is 0
Stamp_ObjStep0::
    ld a, [wStamp_ObjSlideIn_D994]                ; $6BFC
    cp $00                                        ; $6BFF
    jr nz, jr_002_6c09                            ; $6C01

    ld de, ObjScript_02_6C3E_Mode05_StampWindow_State06 + $C ; $6C03
    jp Jump_000_2205                              ; $6C06


jr_002_6c09:
    ret                                           ; $6C09



; ================================================================================================================
; Stamp_ObjClampX
; Keeps the stamp x inside the photo ($D9AD).
; -- cross-references, generated from the code --
; Reads: hKittHost_YesNoCursor_FFD2, hStamp_ObjSlideIn_FFD4, wStamp_ObjPlaceOnStart_D9AD,
;     wStamp_ObjPlaceOnStart_D9AE
; Writes: hKittHost_YesNoCursor_FFD2, hStamp_ObjSlideIn_FFD4
; Listed in: ObjScript_02_6C3E_Mode05_StampWindow_State06
; ================================================================================================================
; C: keeps the stamp x inside the photo ($D9AD); runs on its screen (05:06) in the core replays
; (trace/entry_modes_kitty.csv); code read
Stamp_ObjClampX::
    ; Past the left edge, or past the right one (159)?
    push hl                                       ; $6C0A
    ld a, [wStamp_ObjPlaceOnStart_D9AD]           ; $6C0B
    ld e, a                                       ; $6C0E
    ldh a, [hKittHost_YesNoCursor_FFD2]           ; $6C0F
    ld c, a                                       ; $6C11
    sub e                                         ; $6C12
    jr c, jr_002_6c1d                             ; $6C13

    ld a, c                                       ; $6C15
    add e                                         ; $6C16
    sub $9f                                       ; $6C17
    jr nc, jr_002_6c1d                            ; $6C19

    jr jr_002_6c23                                ; $6C1B

    ; Back by the excess.
jr_002_6c1d:
    xor $ff                                       ; $6C1D
    inc a                                         ; $6C1F
    add c                                         ; $6C20
    ldh [hKittHost_YesNoCursor_FFD2], a           ; $6C21

    ; The same for y, up to 143.
jr_002_6c23:
    ld a, [wStamp_ObjPlaceOnStart_D9AE]           ; $6C23
    ld d, a                                       ; $6C26
    ldh a, [hStamp_ObjSlideIn_FFD4]               ; $6C27
    ld b, a                                       ; $6C29
    sub d                                         ; $6C2A
    jr c, jr_002_6c35                             ; $6C2B

    ld a, b                                       ; $6C2D
    add d                                         ; $6C2E
    sub $8f                                       ; $6C2F
    jr nc, jr_002_6c35                            ; $6C31

    jr jr_002_6c3b                                ; $6C33

jr_002_6c35:
    xor $ff                                       ; $6C35
    inc a                                         ; $6C37
    add b                                         ; $6C38
    ldh [hStamp_ObjSlideIn_FFD4], a               ; $6C39

jr_002_6c3b:
    pop hl                                        ; $6C3B
    scf                                           ; $6C3C
    ret                                           ; $6C3D



; ================================================================================================================
; ObjScript_02_6C3E_Mode05_StampWindow_State06
; -- cross-references, generated from the code --
; Data: 72 bytes
; Shown on: mode $05 state $00
; Address taken by: Jump_002_6ae1, Mode05_State00, Stamp_ObjStep0
; ================================================================================================================
; C: read in the runs by Object_RunAll, ObjCmd_SetCallback, Object_CreateWithParam; first read on the screen
; Mode05_StampWindow_State06 (trace/read_screens_kitty*.npz); kind OAM from the evidence of
; tools/kitty_layout_kinds.py
ObjScript_02_6C3E_Mode05_StampWindow_State06::
    dw ObjCmd_SetPos
    db $50, $48
    dw Stamp_ObjLoadSelected
    dw ObjCmd_SetCallback
    dw Stamp_ObjPlaceOnStart
    dw ObjCmd_Halt
    dw ObjCmd_SetCallback
    dw Obj_NullCallback
    dw Stamp_ObjClampX
    db $01, $80, $00, $00
    dw Stamp_ObjLoadSelected
    dw ObjCmd_SetCallback
    dw Stamp_ObjPlaceOnStart
    dw ObjCmd_Halt
    dw ObjCmd_SetSpeed
    db $00, $00
    dw ObjCmd_SetSprite
    db $00, $00
    dw ObjCmd_SetCallback
    dw Obj_NullCallback
    dw ObjCmd_Wait
    db $04, $00
    dw Stamp_ObjSelectCategory
    db $01, $80, $00, $00
    dw ObjCmd_SetCallback
    dw Stamp_ObjStep0
    db $08, $80, $00, $00
    dw ObjCmd_Halt
    db $1e, $1f
    dw ObjScript_02_7FBA_Puzzle15_ObjWaitMove
    dw ObjScript_02_6C3E_Mode05_StampWindow_State06
    dw Obj_NullCallback
    dw Obj_NullCallback


; ================================================================================================================
; Stamp_ObjStepNot0
; Restarts the script 02:6D05 when $D994 is not 0.
; -- cross-references, generated from the code --
; Calls: Call_000_2205
; Reads: hState, wGfx_00_1DAB_Mode12_SlideShow_State00_DC5E, wGfx_00_1DAB_Mode12_SlideShow_State00_DC5F,
;     wStamp_ObjPlaceOnStart_D9AD, wStamp_ObjPlaceOnStart_D9AE, wStamp_ObjSlideIn_D994
; Writes: hKittHost_YesNoCursor_FFD2, hStamp_ObjSlideIn_FFD4
; Listed in: ObjScript_02_6CDB_Mode05_StampWindow_State06
; ================================================================================================================
; C: restarts the script 02:6D05 when $D994 is not 0
Stamp_ObjStepNot0::
    ; The window slides or is open: the other script.
    ld a, [wStamp_ObjSlideIn_D994]                ; $6C86
    cp $00                                        ; $6C89
    jr z, jr_002_6c93                             ; $6C8B

    ld de, ObjScript_02_6CDB_Mode05_StampWindow_State06 + $2A ; $6C8D
    jp Jump_000_2205                              ; $6C90


    ; Not in state 6: hidden.
jr_002_6c93:
    ldh a, [hState]                               ; $6C93
    cp $06                                        ; $6C95
    jr z, jr_002_6ca2                             ; $6C97

    ld de, ObjScript_02_6CDB_Mode05_StampWindow_State06 + $20 ; $6C99
    call Call_000_2205                            ; $6C9C
    jp Obj_HideSprite                             ; $6C9F


    ; The position from the table, less the stamp's half size.
jr_002_6ca2:
    ld a, [wStamp_ObjPlaceOnStart_D9AD]           ; $6CA2
    ld e, a                                       ; $6CA5
    ld a, [wStamp_ObjPlaceOnStart_D9AE]           ; $6CA6
    ld d, a                                       ; $6CA9
    ld a, [wGfx_00_1DAB_Mode12_SlideShow_State00_DC5E] ; $6CAA
    ld l, a                                       ; $6CAD
    ld a, [wGfx_00_1DAB_Mode12_SlideShow_State00_DC5F] ; $6CAE
    ld h, a                                       ; $6CB1
    ld bc, $fff8                                  ; $6cb2: $01 $f8 $ff (a number, not a RAM address: ram_exclude)
    add hl, bc                                    ; $6CB5
    ld a, [hl+]                                   ; $6CB6
    sub e                                         ; $6CB7
    ldh [hKittHost_YesNoCursor_FFD2], a           ; $6CB8
    inc hl                                        ; $6CBA
    ld a, [hl+]                                   ; $6CBB
    sub d                                         ; $6CBC
    ldh [hStamp_ObjSlideIn_FFD4], a               ; $6CBD
    ret                                           ; $6CBF



; ================================================================================================================
; Stamp_ObjAtState06
; Restarts the script 02:6CF3 when the state is 6.
; -- cross-references, generated from the code --
; Reads: hState
; Listed in: ObjScript_02_6CDB_Mode05_StampWindow_State06
; ================================================================================================================
; C: restarts the script 02:6CF3 when the state is 6
Stamp_ObjAtState06::
    ldh a, [hState]                               ; $6CC0
    cp $06                                        ; $6CC2
    jr nz, jr_002_6ccc                            ; $6CC4

    ld de, ObjScript_02_6CDB_Mode05_StampWindow_State06 + $18 ; $6CC6
    jp Jump_000_2205                              ; $6CC9


jr_002_6ccc:
    ret                                           ; $6CCC



; ================================================================================================================
; Stamp_ObjStep0B
; Restarts the script 02:6CE3 when $D994 is 0.
; -- cross-references, generated from the code --
; Reads: wStamp_ObjSlideIn_D994
; Listed in: ObjScript_02_6CDB_Mode05_StampWindow_State06
; ================================================================================================================
; C: restarts the script 02:6CE3 when $D994 is 0
Stamp_ObjStep0B::
    ld a, [wStamp_ObjSlideIn_D994]                ; $6CCD
    cp $00                                        ; $6CD0
    jr nz, jr_002_6cda                            ; $6CD2

    ld de, ObjScript_02_6CDB_Mode05_StampWindow_State06 + $8 ; $6CD4
    jp Jump_000_2205                              ; $6CD7


jr_002_6cda:
    ret                                           ; $6CDA



; ================================================================================================================
; ObjScript_02_6CDB_Mode05_StampWindow_State06
; -- cross-references, generated from the code --
; Data: 62 bytes
; Shown on: mode $05 state $00
; Address taken by: Mode05_State00, Stamp_ObjAtState06, Stamp_ObjStep0B, Stamp_ObjStepNot0
; ================================================================================================================
; C: read in the runs by Object_RunAll, ObjCmd_SetCallback, ObjCmd_Jump; first read on the screen
; Mode05_StampWindow_State06 (trace/read_screens_kitty*.npz); kind OAM from the evidence of
; tools/kitty_layout_kinds.py
ObjScript_02_6CDB_Mode05_StampWindow_State06::
    dw ObjCmd_SetCallback
    dw Stamp_ObjStepNot0
    dw ObjCmd_Jump
    dw ObjScript_02_43C4_Mode04_PlayMenu_State01 + $1A4
    dw ObjCmd_SetCallback
    dw Obj_NullCallback
    db $01, $80, $00, $00
    dw ObjCmd_SetCallback
    dw Stamp_ObjStepNot0
    dw ObjCmd_Jump
    dw ObjScript_02_43C4_Mode04_PlayMenu_State01 + $1A4
    dw ObjCmd_SetCallback
    dw Stamp_ObjStepNot0
    dw ObjCmd_Jump
    dw ObjScript_02_43C4_Mode04_PlayMenu_State01 + $1A4
    dw ObjCmd_SetCallback
    dw Stamp_ObjAtState06
    db $08, $80, $00, $00
    dw ObjCmd_Halt
    db $01, $80, $00, $00
    dw ObjCmd_SetCallback
    dw Stamp_ObjStep0B
    db $08, $80, $00, $00
    dw ObjCmd_Halt
    dw ObjScript_02_6CDB_Mode05_StampWindow_State06
    dw Obj_NullCallback
    dw Obj_NullCallback


; ================================================================================================================
; Stamp_ObjSlideIn
; $D882 bit 2 cleared, $D994 = 1, slides in until y $F0.
; -- cross-references, generated from the code --
; Calls: Obj_ClearCallback
; Reads: hCopyReqSrcDstCnt, hStamp_ObjSlideIn_FFD4, wLcdcShadow
; Writes: hCopyReqSrcDstCnt, hPlayMenu_CursorUpdate_FFD3, hStamp_ObjSlideIn_FFD4, wDoodleFromShutterbug,
;     wLcdcShadow, wStamp_ObjSlideIn_D994
; Listed in: ObjScript_02_6DD0_Mode05_StampWindow_State06
; ================================================================================================================
; C: $D882 bit 2 cleared, $D994 = 1, slides in until y $F0; runs on its screen (05:06) in the core replays
; (trace/entry_modes_kitty.csv); code read
Stamp_ObjSlideIn::
    ld a, [wLcdcShadow]                           ; $6D19
    and LCDCF_ON | LCDCF_WIN9C00 | LCDCF_WINON | LCDCF_BLK01 | LCDCF_BG9C00 | LCDCF_OBJON | LCDCF_BGON ; $6D1C
    ld [wLcdcShadow], a                           ; $6D1E
    ld a, $01                                     ; $6D21
    ld [wStamp_ObjSlideIn_D994], a                ; $6D23
    ldh a, [hStamp_ObjSlideIn_FFD4]               ; $6D26

    ; Not yet at the stop: the speed changed by -$C0 each frame.
    cp $f0                                        ; $6D28
    jr c, jr_002_6d5c                             ; $6D2A

    xor a                                         ; $6D2C
    ldh [hPlayMenu_CursorUpdate_FFD3], a          ; $6D2D
    ldh [hStamp_ObjSlideIn_FFD4], a               ; $6D2F
    ldh a, [hCopyReqSrcDstCnt + $2]               ; $6D31

    ; At the stop: the speed reversed and halved, a bounce; when it is under one pixel the slide ends.
    xor $ff                                       ; $6D33
    ld c, a                                       ; $6D35
    ldh a, [hCopyReqSrcDstCnt + $3]               ; $6D36
    xor $ff                                       ; $6D38
    ld b, a                                       ; $6D3A
    inc bc                                        ; $6D3B
    sra b                                         ; $6D3C
    rr c                                          ; $6D3E
    ld a, b                                       ; $6D40
    and a                                         ; $6D41
    jr nz, jr_002_6d4e                            ; $6D42

    ld a, $02                                     ; $6D44
    ld [wStamp_ObjSlideIn_D994], a                ; $6D46
    call Obj_ClearCallback                        ; $6D49
    xor a                                         ; $6D4C
    ld c, a                                       ; $6D4D

jr_002_6d4e:
    ld a, c                                       ; $6D4E
    ldh [hCopyReqSrcDstCnt + $2], a               ; $6D4F
    ld a, b                                       ; $6D51
    ldh [hCopyReqSrcDstCnt + $3], a               ; $6D52
    ldh a, [hStamp_ObjSlideIn_FFD4]               ; $6D54

    ; The window follows the object (y + $58).
    add $58                                       ; $6D56
    ld [wDoodleFromShutterbug], a                 ; $6D58
    ret                                           ; $6D5B


jr_002_6d5c:
    ldh a, [hCopyReqSrcDstCnt + $2]               ; $6D5C
    ld c, a                                       ; $6D5E
    ldh a, [hCopyReqSrcDstCnt + $3]               ; $6D5F
    ld b, a                                       ; $6D61
    ld hl, $ff40                                  ; $6D62
    add hl, bc                                    ; $6D65
    ld a, l                                       ; $6D66
    ldh [hCopyReqSrcDstCnt + $2], a               ; $6D67
    ld a, h                                       ; $6D69
    ldh [hCopyReqSrcDstCnt + $3], a               ; $6D6A
    ldh a, [hStamp_ObjSlideIn_FFD4]               ; $6D6C
    add $58                                       ; $6D6E
    ld [wDoodleFromShutterbug], a                 ; $6D70
    ret                                           ; $6D73



; ================================================================================================================
; Stamp_ObjSlideOut
; $D994 = 3, slides until y $38.
; -- cross-references, generated from the code --
; Calls: Obj_ClearCallback
; Reads: hCopyReqSrcDstCnt, hStamp_ObjSlideIn_FFD4, wLcdcShadow
; Writes: hCopyReqSrcDstCnt, hPlayMenu_CursorUpdate_FFD3, hStamp_ObjSlideIn_FFD4, wDoodleFromShutterbug,
;     wLcdcShadow, wStamp_ObjSlideIn_D994
; Listed in: ObjScript_02_6DD0_Mode05_StampWindow_State06
; ================================================================================================================
; C: $D994 = 3, slides until y $38; runs on its screen (05:06) in the core replays (trace/entry_modes_kitty.csv); code
; read
Stamp_ObjSlideOut::
    ld a, $03                                     ; $6D74
    ld [wStamp_ObjSlideIn_D994], a                ; $6D76
    ldh a, [hStamp_ObjSlideIn_FFD4]               ; $6D79

    ; Not yet at the stop: the speed changed by +$C0 each frame.
    cp $38                                        ; $6D7B
    jr c, jr_002_6db8                             ; $6D7D

    xor a                                         ; $6D7F
    ldh [hPlayMenu_CursorUpdate_FFD3], a          ; $6D80
    ld a, $39                                     ; $6D82
    ldh [hStamp_ObjSlideIn_FFD4], a               ; $6D84
    ldh a, [hCopyReqSrcDstCnt + $2]               ; $6D86

    ; At the stop: the speed reversed and halved, a bounce; when it is under one pixel the slide ends.
    xor $ff                                       ; $6D88
    ld c, a                                       ; $6D8A
    ldh a, [hCopyReqSrcDstCnt + $3]               ; $6D8B
    xor $ff                                       ; $6D8D
    ld b, a                                       ; $6D8F
    inc bc                                        ; $6D90
    sra b                                         ; $6D91
    rr c                                          ; $6D93
    ld a, b                                       ; $6D95
    and a                                         ; $6D96
    jr nz, jr_002_6daa                            ; $6D97

    ld a, [wLcdcShadow]                           ; $6D99
    or $04                                        ; $6D9C
    ld [wLcdcShadow], a                           ; $6D9E
    xor a                                         ; $6DA1
    ld [wStamp_ObjSlideIn_D994], a                ; $6DA2
    call Obj_ClearCallback                        ; $6DA5
    xor a                                         ; $6DA8
    ld c, a                                       ; $6DA9

jr_002_6daa:
    ld a, c                                       ; $6DAA
    ldh [hCopyReqSrcDstCnt + $2], a               ; $6DAB
    ld a, b                                       ; $6DAD
    ldh [hCopyReqSrcDstCnt + $3], a               ; $6DAE
    ldh a, [hStamp_ObjSlideIn_FFD4]               ; $6DB0

    ; The window follows the object (y + $58).
    add $58                                       ; $6DB2
    ld [wDoodleFromShutterbug], a                 ; $6DB4
    ret                                           ; $6DB7


jr_002_6db8:
    ldh a, [hCopyReqSrcDstCnt + $2]               ; $6DB8
    ld c, a                                       ; $6DBA
    ldh a, [hCopyReqSrcDstCnt + $3]               ; $6DBB
    ld b, a                                       ; $6DBD
    ld hl, $00c0                                  ; $6DBE
    add hl, bc                                    ; $6DC1
    ld a, l                                       ; $6DC2
    ldh [hCopyReqSrcDstCnt + $2], a               ; $6DC3
    ld a, h                                       ; $6DC5
    ldh [hCopyReqSrcDstCnt + $3], a               ; $6DC6
    ldh a, [hStamp_ObjSlideIn_FFD4]               ; $6DC8
    add $58                                       ; $6DCA
    ld [wDoodleFromShutterbug], a                 ; $6DCC
    ret                                           ; $6DCF



; ================================================================================================================
; ObjScript_02_6DD0_Mode05_StampWindow_State06
; -- cross-references, generated from the code --
; Data: 54 bytes
; Shown on: mode $05 state $00, mode $19 state $00, mode $1A state $00, mode $1C state $00
; Address taken by: Mode05_State00, Mode19_State00, Mode1A_State00, Mode1C_State00
; ================================================================================================================
; C: read in the runs by Object_RunAll, Object_CreateWithParam, ObjCmd_SetCallback; first read on the screen
; Mode05_StampWindow_State06 (trace/read_screens_kitty*.npz); kind OAM from the evidence of
; tools/kitty_layout_kinds.py
ObjScript_02_6DD0_Mode05_StampWindow_State06::
    dw ObjCmd_SetPos
    db $00, $38
    dw ObjCmd_WaitBitsSet
    db $93, $d9, $01
    dw ObjCmd_Sound
    db $30, $00
    dw ObjCmd_SetCallback
    dw Stamp_ObjSlideIn
    dw ObjCmd_SetSprite
    db $00, $00
    dw ObjCmd_Wait
    db $01, $00
    dw ObjCmd_WaitBitsClear
    db $93, $d9, $01
    dw ObjCmd_SetCallback
    dw Stamp_ObjSlideOut
    dw ObjCmd_SetSprite
    db $00, $00
    dw ObjCmd_Wait
    db $01, $00
    dw ObjCmd_Jump
    dw ObjScript_02_6DD0_Mode05_StampWindow_State06 + $4
    db $09, $1f
    dw ObjScript_02_6DD0_Mode05_StampWindow_State06
    dw Obj_NullCallback
    dw Obj_NullCallback


; ================================================================================================================
; Printing_ObjPosDelta
; The distance between the object position and its target.
; -- cross-references, generated from the code --
; Called by: Printing_ObjMoveA, Printing_ObjMoveB
; Calls: Mul_8x16
; Reads: hPlayMenu_CursorUpdate_FFD3, hStamp_ObjSlideIn_FFD4, wPrintIntensity
; Writes: hCopyReqSrcDstCnt
; ================================================================================================================
; C: the distance between the object position and its target; runs on its screen (06:0D) in the core replays
; (trace/entry_modes_kitty.csv); code read
Printing_ObjPosDelta::
    ; Minus the current y, and the target's height from the print intensity.
    ldh a, [hPlayMenu_CursorUpdate_FFD3]          ; $6E06
    xor $ff                                       ; $6E08
    ld e, a                                       ; $6E0A
    ldh a, [hStamp_ObjSlideIn_FFD4]               ; $6E0B
    xor $ff                                       ; $6E0D
    ld d, a                                       ; $6E0F
    inc de                                        ; $6E10
    ld bc, $00cc                                  ; $6E11
    ld a, [wPrintIntensity]                       ; $6E14
    call Mul_8x16                                 ; $6E17

    ; An eighth of the distance: the speed.
    ld a, h                                       ; $6E1A
    add $18                                       ; $6E1B
    ld h, a                                       ; $6E1D
    ld l, $00                                     ; $6E1E
    add hl, de                                    ; $6E20
    sra h                                         ; $6E21
    rr l                                          ; $6E23
    sra h                                         ; $6E25
    rr l                                          ; $6E27
    sra h                                         ; $6E29
    rr l                                          ; $6E2B
    ld a, l                                       ; $6E2D
    ldh [hCopyReqSrcDstCnt + $2], a               ; $6E2E
    ld a, h                                       ; $6E30
    ldh [hCopyReqSrcDstCnt + $3], a               ; $6E31

; ================================================================================================================
; Printing_ObjPosDelta_6E33
; -- cross-references, generated from the code --
; Calls: Obj_ClearCallback, Obj_End
; Reads: wKeysHeld
; Listed in: ObjScript_02_6E79_Mode06_Printing_State0D
; ================================================================================================================
Printing_ObjPosDelta_6E33:
    ld a, [wKeysHeld]                             ; $6E33
    bit PADB_START, a                             ; $6E36
    jr nz, jr_002_6e46                            ; $6E38

    call Obj_ClearCallback                        ; $6E3A
    call Obj_End                                  ; $6E3D
    ld de, ObjScript_02_7FBA_Puzzle15_ObjWaitMove + $6 ; $6E40
    jp Jump_000_2205                              ; $6E43


jr_002_6e46:
    ret                                           ; $6E46



; ================================================================================================================
; Printing_ObjMoveA
; Moves while the distance is not 0 (script 02:6E7F).
; -- cross-references, generated from the code --
; Calls: Call_000_2205, Printing_ObjPosDelta
; Listed in: ObjScript_02_6E79_Mode06_Printing_State0D
; ================================================================================================================
; C: moves while the distance is not 0 (script 02:6E7F); runs on its screen (06:0D) in the core replays
; (trace/entry_modes_kitty.csv); code read
Printing_ObjMoveA::
    call Printing_ObjPosDelta                     ; $6E47
    ld a, l                                       ; $6E4A
    or h                                          ; $6E4B
    jr z, jr_002_6e54                             ; $6E4C

    ld de, ObjScript_02_6E79_Mode06_Printing_State0D + $6 ; $6E4E
    call Call_000_2205                            ; $6E51

jr_002_6e54:
    ret                                           ; $6E54



; ================================================================================================================
; Printing_ObjMoveB
; Moves once the distance is 0 (script 02:6E87).
; -- cross-references, generated from the code --
; Calls: Call_000_2205, Printing_ObjPosDelta
; Listed in: ObjScript_02_6E79_Mode06_Printing_State0D
; ================================================================================================================
; C: moves once the distance is 0 (script 02:6E87); runs on its screen (06:0D) in the core replays
; (trace/entry_modes_kitty.csv); code read
Printing_ObjMoveB::
    call Printing_ObjPosDelta                     ; $6E55
    ld a, l                                       ; $6E58
    or h                                          ; $6E59
    jr nz, jr_002_6e62                            ; $6E5A

    ld de, ObjScript_02_6E79_Mode06_Printing_State0D + $E ; $6E5C
    call Call_000_2205                            ; $6E5F

jr_002_6e62:
    ret                                           ; $6E62



; ================================================================================================================
; Printing_ObjPosFromDAD6
; Y = [$DAD6] x $CC + $18.
; -- cross-references, generated from the code --
; Calls: Mul_8x16
; Reads: wPrintIntensity
; Writes: hKittHost_YesNoCursor_FFD2, hStamp_ObjSlideIn_FFD4
; Listed in: ObjScript_02_6E79_Mode06_Printing_State0D
; ================================================================================================================
; C: y = [$DAD6] x $CC + $18; runs on its screen (06:0D) in the core replays (trace/entry_modes_kitty.csv); code read
Printing_ObjPosFromDAD6::
    push hl                                       ; $6E63
    ld bc, $00cc                                  ; $6E64
    ld a, [wPrintIntensity]                       ; $6E67
    call Mul_8x16                                 ; $6E6A
    ld a, h                                       ; $6E6D
    add $18                                       ; $6E6E
    ldh [hStamp_ObjSlideIn_FFD4], a               ; $6E70
    ld a, $90                                     ; $6E72
    ldh [hKittHost_YesNoCursor_FFD2], a           ; $6E74
    pop hl                                        ; $6E76
    scf                                           ; $6E77
    ret                                           ; $6E78



; ================================================================================================================
; ObjScript_02_6E79_Mode06_Printing_State0D
; -- cross-references, generated from the code --
; Data: 28 bytes
; Shown on: mode $06 state $0C
; Address taken by: Mode06_State0C, Printing_ObjMoveA, Printing_ObjMoveB
; ================================================================================================================
; C: read in the runs by Object_RunAll, Object_CreateWithParam, ObjCmd_SetCallback; first read on the screen
; Mode06_Printing_State0D (trace/read_screens_kitty*.npz); kind OAM from the evidence of tools/kitty_layout_kinds.py
ObjScript_02_6E79_Mode06_Printing_State0D::
    dw Printing_ObjPosFromDAD6
    db $02, $80, $00, $00
    dw ObjCmd_SetCallback
    dw Printing_ObjMoveB
    dw ObjCmd_Jump
    dw ObjScript_02_45C0_Mode06_Printing_State0D
    dw ObjCmd_SetCallback
    dw Printing_ObjMoveA
    dw ObjCmd_Jump
    dw ObjScript_02_45C0_Mode06_Printing_State0D + $C
    dw ObjScript_02_6E79_Mode06_Printing_State0D
    dw Printing_ObjPosDelta_6E33
    dw Obj_NullCallback


; ================================================================================================================
; Leftover_02_6E95
; -- cross-references, generated from the code --
; Data: 106 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: 106 bytes (02:6E95-6EFE) that no run reads or executes and that no code names
Leftover_02_6E95::
    db $fa, $d8, $d8, $cb, $5f, $20, $03, $c3, $12, $22, $c9, $cd, $95, $6e, $fa, $d9
    db $d8, $cb, $67, $28, $0b, $21, $fc, $d3, $cb, $c6, $11, $ed, $6e, $c3, $05, $22
    db $c9, $cd, $95, $6e, $fa, $d9, $d8, $cb, $6f, $28, $0b, $21, $fc, $d3, $cb, $86
    db $11, $e1, $6e, $c3, $05, $22, $c9, $fa, $fc, $d3, $cb, $47, $20, $06, $2e, $e1
    db $26, $6e, $37, $c9, $2e, $ed, $26, $6e, $37, $c9, $cc, $6e, $3a, $1f, $28, $88
    db $16, $1f, $a0, $6e, $1e, $1f, $78, $45, $3a, $1f, $78, $88, $16, $1f, $b6, $6e
    db $1e, $1f, $9c, $45, $df, $6e
    dw Obj_NullCallback
    dw Obj_NullCallback


; ================================================================================================================
; ObjScript_02_6EFF_Mode06_Printing_State1F
; -- cross-references, generated from the code --
; Data: 26 bytes
; Shown on: mode $06 state $1A
; Listed in: ObjScript_02_6F1A_Mode06_Printing_State1F
; ================================================================================================================
; C: read in the runs by ObjCmd_CopyAtLine20, Object_RunAll, ObjCmd_Jump; first read on the screen
; Mode06_Printing_State1F (trace/read_screens_kitty*.npz); kind OAM from the evidence of tools/kitty_layout_kinds.py
ObjScript_02_6EFF_Mode06_Printing_State1F::
    dw ObjCmd_CopyAtLine20
    db $08, $00, $70, $69, $00, $9c, $80, $00, $2f
    dw ObjCmd_CopyAtLine20
    db $08, $00, $f0, $69, $00, $9c, $80, $00, $2f
    dw ObjCmd_Jump
    dw ObjScript_02_6EFF_Mode06_Printing_State1F


; ================================================================================================================
; Obj_Ret6F19
; An object callback that only returns.
; -- cross-references, generated from the code --
; Listed in: ObjScript_02_6F1A_Mode06_Printing_State1F
; ================================================================================================================
; C: ret
Obj_Ret6F19::
    ret                                           ; $6F19



; ================================================================================================================
; ObjScript_02_6F1A_Mode06_Printing_State1F
; -- cross-references, generated from the code --
; Data: 6 bytes
; Shown on: mode $06 state $1A
; Address taken by: Mode06_State1A
; ================================================================================================================
; C: read in the runs by Object_CreateWithParam; first read on the screen Mode06_Printing_State1F
; (trace/read_screens_kitty*.npz)
ObjScript_02_6F1A_Mode06_Printing_State1F::
    dw ObjScript_02_6EFF_Mode06_Printing_State1F
    dw Obj_Ret6F19
    dw Obj_NullCallback


; ================================================================================================================
; Printing_ObjSpeedFromD939
; HFFCB-hFFCC = $D939-$D93A (script callback).
; -- cross-references, generated from the code --
; Reads: wMode06_State1A_D939, wMode06_State1A_D93A
; Writes: hCopyReqSrcDstCnt
; Listed in: ObjScript_02_6F2E_Mode06_Printing_State1F, ObjScript_02_6F60_Mode06_Printing_State1F,
;     ObjScript_02_7044_Mode06_Printing_State1F
; ================================================================================================================
; C: hFFCB-hFFCC = $D939-$D93A (script callback)
Printing_ObjSpeedFromD939::
    push hl                                       ; $6F20
    ld a, [wMode06_State1A_D939]                  ; $6F21
    ldh [hCopyReqSrcDstCnt], a                    ; $6F24
    ld a, [wMode06_State1A_D93A]                  ; $6F26
    ldh [hCopyReqSrcDstCnt + $1], a               ; $6F29
    pop hl                                        ; $6F2B
    scf                                           ; $6F2C
    ret                                           ; $6F2D



; ================================================================================================================
; ObjScript_02_6F2E_Mode06_Printing_State1F
; -- cross-references, generated from the code --
; Data: 10 bytes
; Shown on: mode $06 state $1A
; Listed in: ObjScript_02_6F60_Mode06_Printing_State1F
; ================================================================================================================
; C: read in the runs by Object_RunAll, ObjCmd_SetPos, ObjCmd_Jump; first read on the screen Mode06_Printing_State1F
; (trace/read_screens_kitty*.npz); kind OAM from the evidence of tools/kitty_layout_kinds.py
ObjScript_02_6F2E_Mode06_Printing_State1F::
    dw ObjCmd_SetPos
    db $cc, $14
    dw Printing_ObjSpeedFromD939
    dw ObjCmd_Jump
    dw ObjScript_02_45F4_Mode06_Printing_State1F + $14


; ================================================================================================================
; AppleGame_ObjKeys
; B ($D8D9 bit 1) stops the object (speed 0), ... (the falling-fruit game while printing).
; -- cross-references, generated from the code --
; Reads: wKeysNew
; Writes: hCopyReqSrcDstCnt, hObject_RunAll_FFC9, hObject_RunAll_FFCA
; Listed in: ObjScript_02_6F60_Mode06_Printing_State1F
; ================================================================================================================
; C: B ($D8D9 bit 1) stops the object (speed 0), ... (the falling-fruit game while printing); runs on its screen
; (06:1B) in the core replays (trace/entry_modes_kitty.csv); code read
AppleGame_ObjKeys::
    ld a, [wKeysNew]                              ; $6F38
    bit PADB_B, a                                 ; $6F3B
    jr z, jr_002_6f4d                             ; $6F3D

    xor a                                         ; $6F3F
    ldh [hCopyReqSrcDstCnt], a                    ; $6F40
    ldh [hCopyReqSrcDstCnt + $1], a               ; $6F42
    ld a, $80                                     ; $6F44
    ldh [hObject_RunAll_FFC9], a                  ; $6F46
    ldh [hObject_RunAll_FFCA], a                  ; $6F48
    jp Obj_ClearCallback                          ; $6F4A


jr_002_6f4d:

; ================================================================================================================
; AppleGame_ObjKeys_6F4D
; -- cross-references, generated from the code --
; Reads: hKittHost_YesNoCursor_FFD2
; Writes: hCopyReqSrcDstCnt
; Listed in: ObjScript_02_6F60_Mode06_Printing_State1F
; ================================================================================================================
AppleGame_ObjKeys_6F4D:
    ldh a, [hKittHost_YesNoCursor_FFD2]           ; $6F4D
    cp $d0                                        ; $6F4F
    jr z, jr_002_6f57                             ; $6F51

    cp $d1                                        ; $6F53
    jr nz, jr_002_6f5f                            ; $6F55

jr_002_6f57:
    xor a                                         ; $6F57
    ldh [hCopyReqSrcDstCnt], a                    ; $6F58
    ldh [hCopyReqSrcDstCnt + $1], a               ; $6F5A
    jp Obj_ClearCallback                          ; $6F5C


jr_002_6f5f:
    ret                                           ; $6F5F



; ================================================================================================================
; ObjScript_02_6F60_Mode06_Printing_State1F
; -- cross-references, generated from the code --
; Data: 62 bytes
; Shown on: mode $06 state $1A
; Address taken by: AppleGame_ObjCatch, AppleGame_ObjCatch_6FDC, Mode06_State1A
; Listed in: ObjScript_02_7023_Mode06_Printing_State1F
; ================================================================================================================
; C: read in the runs by Object_RunAll, Object_CreateWithParam, ObjCmd_SetCallback; first read on the screen
; Mode06_Printing_State1F (trace/read_screens_kitty*.npz); kind OAM from the evidence of tools/kitty_layout_kinds.py
ObjScript_02_6F60_Mode06_Printing_State1F::
    dw ObjScript_02_6F2E_Mode06_Printing_State1F
    dw AppleGame_ObjKeys
    dw Obj_NullCallback
    dw ObjScript_02_6F2E_Mode06_Printing_State1F
    dw AppleGame_ObjKeys_6F4D
    dw Obj_NullCallback
    dw ObjCmd_SetCallback
    dw AppleGame_ObjCatch
    dw ObjCmd_SetPos
    db $c0, $4c
    dw Printing_ObjSpeedFromD939
    dw ObjCmd_SetCallback
    dw AppleGame_ObjCatch
    dw ObjCmd_Jump
    dw ObjScript_02_45F4_Mode06_Printing_State1F
    dw ObjCmd_SetCallback
    dw AppleGame_ObjCatch_6FDC
    db $08, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $F8
    db $08, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $134
    db $08, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $190
    db $08, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $9C
    dw ObjCmd_Jump
    dw ObjScript_02_6F60_Mode06_Printing_State1F + $16
    dw ObjCmd_SetCallback
    dw AppleGame_ObjFruitKind
    dw ObjCmd_Jump
    dw ObjScript_02_45F4_Mode06_Printing_State1F + $C


; ================================================================================================================
; AppleGame_ObjSetD886
; $D886 = $49 - hFFD2.
; -- cross-references, generated from the code --
; Called by: AppleGame_ObjCatch_6FDC, PrintGame_ObjCheckLanded
; Reads: hKittHost_YesNoCursor_FFD2
; Writes: wScxShadow
; ================================================================================================================
; C: $D886 = $49 - hFFD2; runs on its screen (06:1B) in the core replays (trace/entry_modes_kitty.csv); code read
AppleGame_ObjSetD886::
    ldh a, [hKittHost_YesNoCursor_FFD2]           ; $6F9E
    xor $ff                                       ; $6FA0
    add $49                                       ; $6FA2
    ld [wScxShadow], a                            ; $6FA4
    ret                                           ; $6FA7



; ================================================================================================================
; AppleGame_ObjFruitKind
; By the frame hFFD2 ($C0, $C1, $C2 ...).
; -- cross-references, generated from the code --
; Reads: hKittHost_YesNoCursor_FFD2
; Writes: hCopyReqSrcDstCnt, wObjResult
; Listed in: ObjScript_02_6F60_Mode06_Printing_State1F
; ================================================================================================================
; C: by the frame hFFD2 ($C0, $C1, $C2 ...); runs on its screen (06:20) in the core replays
; (trace/entry_modes_kitty.csv); code read
AppleGame_ObjFruitKind::
    ; One of the x positions $C0 to $C3?
    ldh a, [hKittHost_YesNoCursor_FFD2]           ; $6FA8
    cp $c0                                        ; $6FAA
    jr z, jr_002_6fba                             ; $6FAC

    cp $c1                                        ; $6FAE
    jr z, jr_002_6fba                             ; $6FB0

    cp $c2                                        ; $6FB2
    jr z, jr_002_6fba                             ; $6FB4

    cp $c3                                        ; $6FB6
    jr nz, jr_002_6fc7                            ; $6FB8

    ; Yes: bit 2 of the choice flag, and the object stops.
jr_002_6fba:
    ld a, $04                                     ; $6FBA
    ld [wObjResult], a                            ; $6FBC
    xor a                                         ; $6FBF
    ldh [hCopyReqSrcDstCnt], a                    ; $6FC0
    ldh [hCopyReqSrcDstCnt + $1], a               ; $6FC2
    jp Obj_ClearCallback                          ; $6FC4


jr_002_6fc7:
    ret                                           ; $6FC7



; ================================================================================================================
; AppleGame_ObjCatch
; A ($D8D9 bit 0): sound $03 on channel 2.
; -- cross-references, generated from the code --
; Calls: Call_000_2205
; Reads: wKeysNew
; Writes: wSndSfx3
; Listed in: ObjScript_02_6F60_Mode06_Printing_State1F
; ================================================================================================================
; C: A ($D8D9 bit 0): sound $03 on channel 2 ...; runs on its screen (06:1B) in the core replays
; (trace/entry_modes_kitty.csv); code read
AppleGame_ObjCatch::
    ld a, [wKeysNew]                              ; $6FC8

    ; A: a sound and the catching animation.
    bit PADB_A, a                                 ; $6FCB
    jr z, jr_002_6fdc                             ; $6FCD

    push af                                       ; $6FCF
    ld a, SFX3_03                                 ; $6FD0
    ld [wSndSfx3], a                              ; $6FD2
    pop af                                        ; $6FD5
    ld de, ObjScript_02_6F60_Mode06_Printing_State1F + $1E ; $6FD6
    call Call_000_2205                            ; $6FD9

jr_002_6fdc:

; ================================================================================================================
; AppleGame_ObjCatch_6FDC
; -- cross-references, generated from the code --
; Calls: AppleGame_ObjSetD886
; Reads: hCopyReqSrcDstCnt, hKittHost_YesNoCursor_FFD2, wKeysNew
; Writes: hCopyReqSrcDstCnt, wObjResult, wSndSfx3
; Listed in: ObjScript_02_6F60_Mode06_Printing_State1F
; ================================================================================================================
AppleGame_ObjCatch_6FDC:
    call AppleGame_ObjSetD886                     ; $6FDC
    ldh a, [hKittHost_YesNoCursor_FFD2]           ; $6FDF

    ; Off the screen ($D0 / $D1): the result 8 and the object stops.
    cp $d0                                        ; $6FE1
    jr z, jr_002_6fe9                             ; $6FE3

    cp $d1                                        ; $6FE5
    jr nz, jr_002_6ff6                            ; $6FE7

jr_002_6fe9:
    ld a, $08                                     ; $6FE9
    ld [wObjResult], a                            ; $6FEB
    xor a                                         ; $6FEE
    ldh [hCopyReqSrcDstCnt], a                    ; $6FEF
    ldh [hCopyReqSrcDstCnt + $1], a               ; $6FF1
    jp Obj_ClearCallback                          ; $6FF3


jr_002_6ff6:
    ld a, [wKeysNew]                              ; $6FF6

    ; B: the result 2, a sound, the speed reversed and the leaving animation.
    bit PADB_B, a                                 ; $6FF9
    jr z, jr_002_701d                             ; $6FFB

    ld a, $02                                     ; $6FFD
    ld [wObjResult], a                            ; $6FFF
    push af                                       ; $7002
    ld a, SFX3_09                                 ; $7003
    ld [wSndSfx3], a                              ; $7005
    pop af                                        ; $7008
    ldh a, [hCopyReqSrcDstCnt]                    ; $7009
    cpl                                           ; $700B
    add $01                                       ; $700C
    ldh [hCopyReqSrcDstCnt], a                    ; $700E
    ldh a, [hCopyReqSrcDstCnt + $1]               ; $7010
    cpl                                           ; $7012
    adc $00                                       ; $7013
    ldh [hCopyReqSrcDstCnt + $1], a               ; $7015
    ld de, ObjScript_02_6F60_Mode06_Printing_State1F + $36 ; $7017
    jp Jump_000_2205                              ; $701A


jr_002_701d:
    ret                                           ; $701D



; ================================================================================================================
; Obj_ClearD8E0_C
; Object helper: clears $D8E0 (a third copy).
; -- cross-references, generated from the code --
; Writes: wObjResult
; Listed in: ObjScript_02_7023_Mode06_Printing_State1F, ObjScript_02_7044_Mode06_Printing_State1F
; ================================================================================================================
; C: $D8E0 = 0
Obj_ClearD8E0_C::
    xor a                                         ; $701E
    ld [wObjResult], a                            ; $701F
    ret                                           ; $7022



; ================================================================================================================
; ObjScript_02_7023_Mode06_Printing_State1F
; -- cross-references, generated from the code --
; Data: 6 bytes
; Shown on: mode $06 state $1A
; Address taken by: Mode06_State1A
; ================================================================================================================
; C: read in the runs by Object_CreateWithParam; first read on the screen Mode06_Printing_State1F
; (trace/read_screens_kitty*.npz)
ObjScript_02_7023_Mode06_Printing_State1F::
    dw ObjScript_02_6F60_Mode06_Printing_State1F + $C
    dw Obj_NullCallback
    dw Obj_ClearD8E0_C


; ================================================================================================================
; PrintGame_ObjCheckLanded
; The falling fruit at the bottom (hFFD2 = $D0 / $D1): $D8E0 = 8, speed 0, callback cleared; first run in the core
; replays of tools/kitty_core_paths.py.
; -- cross-references, generated from the code --
; Calls: AppleGame_ObjSetD886
; Reads: hKittHost_YesNoCursor_FFD2
; Writes: hCopyReqSrcDstCnt, wObjResult
; Listed in: ObjScript_02_7044_Mode06_Printing_State1F
; ================================================================================================================
; C: the falling fruit at the bottom (hFFD2 = $D0 / $D1): $D8E0 = 8, speed 0, callback cleared; first run in the core
; replays of tools/kitty_core_paths.py (trace/cov_kitty_paths.npz: the prints that end with the fruit game, mode $06
; states $23 / $24); code read
PrintGame_ObjCheckLanded::
    ; At x $D0 or $D1?
    call AppleGame_ObjSetD886                     ; $7029
    ldh a, [hKittHost_YesNoCursor_FFD2]           ; $702C
    cp $d0                                        ; $702E
    jr z, jr_002_7036                             ; $7030

    cp $d1                                        ; $7032
    jr nz, jr_002_7043                            ; $7034

    ; Yes: bit 3 of the choice flag, and the object stops.
jr_002_7036:
    ld a, $08                                     ; $7036
    ld [wObjResult], a                            ; $7038
    xor a                                         ; $703B
    ldh [hCopyReqSrcDstCnt], a                    ; $703C
    ldh [hCopyReqSrcDstCnt + $1], a               ; $703E
    jp Obj_ClearCallback                          ; $7040


jr_002_7043:
    ret                                           ; $7043



; ================================================================================================================
; ObjScript_02_7044_Mode06_Printing_State1F
; -- cross-references, generated from the code --
; Data: 34 bytes
; Shown on: mode $06 state $1A, mode $06 state $23, mode $1B state $00
; Address taken by: Mode06_State1A, Mode06_State23, Mode1B_State00, ObjScript_02_7044_Mode06_Printing_State1F_706D
; ================================================================================================================
; C: read in the runs by PrintGame_ObjCheckLanded, Object_RunAll, Object_CreateWithParam; first read on the screen
; Mode06_Printing_State1F (trace/read_screens_kitty*.npz)
ObjScript_02_7044_Mode06_Printing_State1F::
    dw ObjCmd_SetCallback
    dw PrintGame_ObjCheckLanded
    dw ObjCmd_SetPos
    db $c0, $4c
    dw Printing_ObjSpeedFromD939
    dw ObjCmd_Jump
    dw ObjScript_02_45F4_Mode06_Printing_State1F
    dw ObjScript_02_7044_Mode06_Printing_State1F
    dw Obj_NullCallback
    dw Obj_ClearD8E0_C
    dw ObjCmd_SetPos
    db $08, $10
    dw ObjCmd_Jump
    dw ObjScript_02_45F4_Mode06_Printing_State1F + $20
    dw ObjScript_02_7044_Mode06_Printing_State1F + $14
    dw Obj_NullCallback
    dw Obj_NullCallback


; ================================================================================================================
; Call_002_7066
; -- cross-references, generated from the code --
; Called by: ObjScript_02_7044_Mode06_Printing_State1F_706D
; ================================================================================================================
Call_002_7066:
    ld hl, $fff0                                  ; $7066: $21 $f0 $ff (a number, not a RAM address: ram_exclude)
    add hl, bc                                    ; $7069
    ld c, l                                       ; $706A
    ld b, h                                       ; $706B
    ret                                           ; $706C



; ================================================================================================================
; ObjScript_02_7044_Mode06_Printing_State1F_706D
; -- cross-references, generated from the code --
; Calls: Call_002_7066, Far_CallKeepA, Obj_GetSpriteBC, Obj_SetSpriteBC
; Reads: hStamp_ObjSlideIn_FFD4, wMode06_State23_D94F
; Writes: hExchange_ObjFollowD9FD_FFD8, wMode06_State23_D94F
; Listed in: ObjScript_02_70A8_Mode06_Printing_State24
; ================================================================================================================
ObjScript_02_7044_Mode06_Printing_State1F_706D:
    ; The vertical speed changed by one step.
    call Obj_GetSpriteBC                          ; $706D
    call Call_002_7066                            ; $7070
    call Obj_SetSpriteBC                          ; $7073

    ; Off the screen: the object ends.
    ldh a, [hStamp_ObjSlideIn_FFD4]               ; $7076
    cp $f0                                        ; $7078
    jp nc, Obj_End                                ; $707A

    ret                                           ; $707D


    ; The height, in tiles, picks the points.
    push hl                                       ; $707E
    ldh a, [hStamp_ObjSlideIn_FFD4]               ; $707F
    sub $28                                       ; $7081
    sra a                                         ; $7083
    sra a                                         ; $7085
    sra a                                         ; $7087
    ldh [hExchange_ObjFollowD9FD_FFD8], a         ; $7089

    ; Added to the score.
    ld c, a                                       ; $708B
    ld b, $00                                     ; $708C
    ld hl, ObjScript_02_7044_Mode06_Printing_State1F + $63 ; $708E
    add hl, bc                                    ; $7091
    ld a, [wMode06_State23_D94F]                  ; $7092
    add [hl]                                      ; $7095
    ld [wMode06_State23_D94F], a                  ; $7096

    ; The new score drawn.
    ld de, $97a0                                  ; $7099
    ld b, BANK(Number_DrawTwoDigits)              ; $709C
    ld hl, Number_DrawTwoDigits                   ; $709E
    call Far_CallKeepA                            ; $70A1
    pop hl                                        ; $70A4
    scf                                           ; $70A5
    ret                                           ; $70A6


    db $04


; ================================================================================================================
; ObjScript_02_70A8_Mode06_Printing_State24
; -- cross-references, generated from the code --
; Data: 54 bytes
; Shown on: mode $06 state $23, mode $1B state $00
; Address taken by: PrintGame_ObjFall
; ================================================================================================================
; C: read in the runs by ObjCmd_JumpByByte, PrintGame_ObjCheckLanded, Img_ReduceHalf; first read on the screen
; Mode06_Printing_State24 (trace/read_screens_kitty*.npz)
ObjScript_02_70A8_Mode06_Printing_State24::
    db $04, $04, $03, $03, $03, $02, $02, $02, $01, $01, $01, $01, $7e, $70, $7f, $1f
    db $00, $01, $09, $20, $d8, $ff
    dw ObjScript_02_4654_Mode07_Exchange_State02 + $40
    dw ObjScript_02_4654_Mode07_Exchange_State02 + $40
    dw ObjScript_02_4654_Mode07_Exchange_State02 + $40
    dw ObjScript_02_4654_Mode07_Exchange_State02 + $34
    dw ObjScript_02_4654_Mode07_Exchange_State02 + $34
    dw ObjScript_02_4654_Mode07_Exchange_State02 + $34
    dw ObjScript_02_4654_Mode07_Exchange_State02 + $28
    dw ObjScript_02_4654_Mode07_Exchange_State02 + $28
    dw ObjScript_02_4654_Mode07_Exchange_State02 + $28
    dw ObjScript_02_4654_Mode07_Exchange_State02 + $1C
    dw ObjScript_02_4654_Mode07_Exchange_State02 + $1C
    dw ObjScript_02_4654_Mode07_Exchange_State02 + $1C
    dw ObjScript_02_4654_Mode07_Exchange_State02 + $1C
    dw ObjScript_02_70A8_Mode06_Printing_State24 + $C
    dw ObjScript_02_7044_Mode06_Printing_State1F_706D
    dw Obj_NullCallback


; ================================================================================================================
; PrintGame_ObjCheckCatch
; Is the fruit within 8 pixels of Kitty ($D94D / $D94E); first run in the core replays of
; tools/kitty_core_paths.py.
; -- cross-references, generated from the code --
; Called by: PrintGame_ObjFall
; Reads: hKittHost_YesNoCursor_FFD2, hStamp_ObjSlideIn_FFD4, wPrintGame_ObjCheckCatch_D94D,
;     wPrintGame_ObjCheckCatch_D94E
; ================================================================================================================
; C: is the fruit within 8 pixels of Kitty ($D94D / $D94E); first run in the core replays of tools/kitty_core_paths.py
; (trace/cov_kitty_paths.npz: the prints that end with the fruit game, mode $06 states $23 / $24); code read
PrintGame_ObjCheckCatch::
    ; Within 8 pixels of Kitty in x?
    ld a, [wPrintGame_ObjCheckCatch_D94D]         ; $70DE
    add $08                                       ; $70E1
    ld c, a                                       ; $70E3
    sub $10                                       ; $70E4
    ld b, a                                       ; $70E6
    ldh a, [hKittHost_YesNoCursor_FFD2]           ; $70E7
    sub $08                                       ; $70E9
    cp c                                          ; $70EB
    ret nc                                        ; $70EC

    add $10                                       ; $70ED
    cp b                                          ; $70EF
    jr c, jr_002_7102                             ; $70F0

    ; At the right height too? The carry says so.
    ld a, [wPrintGame_ObjCheckCatch_D94E]         ; $70F2
    sub $10                                       ; $70F5
    ld c, a                                       ; $70F7
    ldh a, [hStamp_ObjSlideIn_FFD4]               ; $70F8
    dec a                                         ; $70FA
    cp c                                          ; $70FB
    jr c, jr_002_7102                             ; $70FC

    sub $10                                       ; $70FE
    cp c                                          ; $7100
    ret                                           ; $7101


    ; No: carry clear.
jr_002_7102:
    and a                                         ; $7102
    ret                                           ; $7103



; ================================================================================================================
; PrintGame_AddGravity
; BC + $20 (the fall speed grows); first run in the core replays of tools/kitty_core_paths.py.
; -- cross-references, generated from the code --
; Called by: PrintGame_ObjFall
; ================================================================================================================
; C: BC + $20 (the fall speed grows); first run in the core replays of tools/kitty_core_paths.py
; (trace/cov_kitty_paths.npz: the prints that end with the fruit game, mode $06 states $23 / $24); code read
PrintGame_AddGravity::
    ld hl, $0020                                  ; $7104
    add hl, bc                                    ; $7107
    ld c, l                                       ; $7108
    ld b, h                                       ; $7109
    ret                                           ; $710A



; ================================================================================================================
; PrintGame_ClampSpeed
; BC kept between -$180 and +$180; first run in the core replays of tools/kitty_core_paths.py.
; -- cross-references, generated from the code --
; Called by: PrintGame_ObjFall
; ================================================================================================================
; C: BC kept between -$180 and +$180; first run in the core replays of tools/kitty_core_paths.py
; (trace/cov_kitty_paths.npz: the prints that end with the fruit game, mode $06 states $23 / $24); code read
PrintGame_ClampSpeed::
    bit 7, b                                      ; $710B
    jr z, jr_002_7118                             ; $710D

    ld hl, $0180                                  ; $710F
    add hl, bc                                    ; $7112
    ret c                                         ; $7113

    ld bc, $fe80                                  ; $7114
    ret                                           ; $7117


jr_002_7118:
    ld hl, $fe80                                  ; $7118
    add hl, bc                                    ; $711B
    ret nc                                        ; $711C

    ld bc, $0180                                  ; $711D
    ret                                           ; $7120



; ================================================================================================================
; PrintGame_ObjFall
; Per-frame fall: speed + gravity, clamped; at y $78 the fruit bounces (hFFD8 counts the bounces up to 3); first
; run in the core replays of tools/kitty_core_paths.py.
; -- cross-references, generated from the code --
; Calls: Call_000_2205, Obj_End, Obj_GetSpriteBC, Obj_SetSpriteBC, Object_CreateWithParam, PrintGame_AddGravity,
;     PrintGame_ClampSpeed, PrintGame_ObjCheckCatch
; Reads: hExchange_ObjFollowD9FD_FFD8, hKittHost_YesNoCursor_FFD2, hStamp_ObjSlideIn_FFD4
; Writes: hExchange_ObjFollowD9FD_FFD8, hPlayMenu_CursorUpdate_FFD3, hStamp_ObjSlideIn_FFD4, wSndSfx1
; Listed in: ObjScript_02_7190_Mode06_Printing_State24
; ================================================================================================================
; C: per-frame fall: speed + gravity, clamped; at y $78 the fruit bounces (hFFD8 counts the bounces up to 3); first
; run in the core replays of tools/kitty_core_paths.py (trace/cov_kitty_paths.npz: the prints that end with the fruit
; game, mode $06 states $23 / $24); code read
PrintGame_ObjFall::
    call Obj_GetSpriteBC                          ; $7121

    ; Gravity added, the speed clamped.
    call PrintGame_AddGravity                     ; $7124
    call PrintGame_ClampSpeed                     ; $7127
    ldh a, [hStamp_ObjSlideIn_FFD4]               ; $712A

    ; On the ground (y $78): up to 3 bounces at half the speed, then it stays.
    cp $78                                        ; $712C
    jr c, jr_002_7156                             ; $712E

    xor a                                         ; $7130
    ldh [hPlayMenu_CursorUpdate_FFD3], a          ; $7131
    ld a, $78                                     ; $7133
    ldh [hStamp_ObjSlideIn_FFD4], a               ; $7135
    ldh a, [hExchange_ObjFollowD9FD_FFD8]         ; $7137
    inc a                                         ; $7139
    ldh [hExchange_ObjFollowD9FD_FFD8], a         ; $713A
    cp $03                                        ; $713C
    jr nc, jr_002_7153                            ; $713E

    sra b                                         ; $7140
    rr c                                          ; $7142
    ld a, c                                       ; $7144
    cpl                                           ; $7145
    ld c, a                                       ; $7146
    ld a, b                                       ; $7147
    cpl                                           ; $7148
    ld b, a                                       ; $7149
    inc bc                                        ; $714A
    ld de, ObjScript_02_7190_Mode06_Printing_State24 + $42 ; $714B
    call Call_000_2205                            ; $714E
    jr jr_002_7156                                ; $7151

jr_002_7153:
    ld bc, $0000                                  ; $7153

jr_002_7156:
    call Obj_SetSpriteBC                          ; $7156

    ; Caught by Kitty: a sound, the fruit ends and a catch object appears at its place.
    call PrintGame_ObjCheckCatch                  ; $7159
    jr nc, jr_002_7174                            ; $715C

    push af                                       ; $715E
    ld a, SFX1_05                                 ; $715F
    ld [wSndSfx1], a                              ; $7161
    pop af                                        ; $7164
    call Obj_End                                  ; $7165
    ld de, ObjScript_02_70A8_Mode06_Printing_State24 + $30 ; $7168
    ldh a, [hKittHost_YesNoCursor_FFD2]           ; $716B
    ld c, a                                       ; $716D
    ldh a, [hStamp_ObjSlideIn_FFD4]               ; $716E
    ld b, a                                       ; $7170
    call Object_CreateWithParam                   ; $7171

jr_002_7174:
    ret                                           ; $7174



; ================================================================================================================
; PrintGame_ObjRandomStart
; A random start: x = [$D94C] + rnd(0-$7F) + $10, y = $28 + rnd(0-$0F); first run in the core replays of
; tools/kitty_core_paths.py.
; -- cross-references, generated from the code --
; Calls: Rng_Next
; Reads: wPrintGame_SaveKittyPos_D94C
; Writes: hKittHost_YesNoCursor_FFD2, hStamp_ObjSlideIn_FFD4
; Listed in: ObjScript_02_7190_Mode06_Printing_State24
; ================================================================================================================
; C: a random start: x = [$D94C] + rnd(0-$7F) + $10, y = $28 + rnd(0-$0F); first run in the core replays of
; tools/kitty_core_paths.py (trace/cov_kitty_paths.npz: the prints that end with the fruit game, mode $06 states $23 /
; $24); code read
PrintGame_ObjRandomStart::
    ; x: a random place on the screen, 16 to 143 pixels from its left edge.
    push hl                                       ; $7175
    call Rng_Next                                 ; $7176
    and $7f                                       ; $7179
    ld c, a                                       ; $717B
    ld a, [wPrintGame_SaveKittyPos_D94C]          ; $717C
    add c                                         ; $717F
    add $10                                       ; $7180
    ldh [hKittHost_YesNoCursor_FFD2], a           ; $7182

    ; y: $28 to $37.
    call Rng_Next                                 ; $7184
    and $0f                                       ; $7187
    add $28                                       ; $7189
    ldh [hStamp_ObjSlideIn_FFD4], a               ; $718B
    pop hl                                        ; $718D
    scf                                           ; $718E
    ret                                           ; $718F



; ================================================================================================================
; ObjScript_02_7190_Mode06_Printing_State24
; -- cross-references, generated from the code --
; Data: 90 bytes
; Shown on: mode $06 state $23, mode $1B state $00
; Address taken by: PrintGame_ObjFall
; Listed in: ObjScript_02_71F2_Mode06_Printing_State24
; ================================================================================================================
; C: read in the runs by Object_RunAll, ObjCmd_JumpRandom, Object_CreateWithParam; first read on the screen
; Mode06_Printing_State24 (trace/read_screens_kitty*.npz)
ObjScript_02_7190_Mode06_Printing_State24::
    dw ObjCmd_SetD8
    db $00
    dw ObjCmd_SetSprite
    db $00, $00
    dw ObjCmd_SetCallback
    dw Obj_NullCallback
    dw PrintGame_ObjRandomStart
    db $06, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $318
    db $06, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $31C
    db $05, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $318
    db $05, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $31C
    db $04, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $318
    db $04, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $31C
    db $03, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $320
    db $03, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $330
    db $03, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $340
    db $03, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $350
    dw ObjCmd_SetCallback
    dw PrintGame_ObjFall
    dw ObjCmd_JumpRandom
    db $03
    dw ObjScript_02_4654_Mode07_Exchange_State02
    dw ObjScript_02_4654_Mode07_Exchange_State02 + $8
    dw ObjScript_02_4654_Mode07_Exchange_State02 + $4C
    dw ObjCmd_Wait
    db $1e, $00
    dw ObjCmd_End
    dw ObjScript_02_7190_Mode06_Printing_State24
    dw Obj_NullCallback
    dw Obj_NullCallback
    dw ObjCmd_CreateObject
    dw ObjScript_02_7190_Mode06_Printing_State24 + $48
    dw ObjCmd_Wait
    db $28, $00
    dw ObjCmd_Jump
    dw ObjScript_02_7190_Mode06_Printing_State24 + $4E


; ================================================================================================================
; PrintGame_ObjEndIfNoneLeft
; Obj_End when no fruit is left ([$D950] = 0); first run in the core replays of tools/kitty_core_paths.py.
; -- cross-references, generated from the code --
; Reads: wMode06_State10_D950
; Listed in: ObjScript_02_71F2_Mode06_Printing_State24
; ================================================================================================================
; C: Obj_End when no fruit is left ([$D950] = 0); first run in the core replays of tools/kitty_core_paths.py
; (trace/cov_kitty_paths.npz: the prints that end with the fruit game, mode $06 states $23 / $24); code read
PrintGame_ObjEndIfNoneLeft::
    ld a, [wMode06_State10_D950]                  ; $71EA
    and a                                         ; $71ED
    jp z, Obj_End                                 ; $71EE

    ret                                           ; $71F1



; ================================================================================================================
; ObjScript_02_71F2_Mode06_Printing_State24
; -- cross-references, generated from the code --
; Data: 339 bytes
; Shown on: mode $06 state $23, mode $1B state $00
; Address taken by: Mode06_State23, Mode1B_State00
; Listed in: ObjScript_02_7345_Mode06_Printing_State24
; ================================================================================================================
; C: read in the runs by Object_RunAll, ObjCmd_CopyAtLine20, Vram_CopyHBlank; first read on the screen
; Mode06_Printing_State24 (trace/read_screens_kitty*.npz)
ObjScript_02_71F2_Mode06_Printing_State24::
    dw ObjScript_02_7190_Mode06_Printing_State24 + $4E
    dw PrintGame_ObjEndIfNoneLeft
    dw Obj_NullCallback
    db $27, $27, $27, $27, $27, $27, $27, $27, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
    db $ff, $ff
    dw ObjCmd_JumpByByte
    db $50, $d9
    dw ObjScript_02_71F2_Mode06_Printing_State24 + $18
    dw ObjScript_02_71F2_Mode06_Printing_State24 + $120
    dw ObjScript_02_71F2_Mode06_Printing_State24 + $102
    dw ObjScript_02_71F2_Mode06_Printing_State24 + $E4
    dw ObjScript_02_71F2_Mode06_Printing_State24 + $C6
    dw ObjScript_02_71F2_Mode06_Printing_State24 + $A8
    dw ObjScript_02_71F2_Mode06_Printing_State24 + $8A
    dw ObjScript_02_71F2_Mode06_Printing_State24 + $6C
    dw ObjScript_02_71F2_Mode06_Printing_State24 + $4E
    dw ObjScript_02_71F2_Mode06_Printing_State24 + $30
    dw ObjCmd_CopyAtLine20
    db $00, $00, $f8, $71, $22, $98, $09, $00, $02
    dw ObjCmd_SetPos
    db $58, $10
    dw ObjCmd_SetLoop
    db $03, $0a, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $380
    db $0a, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $384
    dw ObjCmd_Loop
    dw ObjScript_02_71F2_Mode06_Printing_State24 + $42
    dw ObjCmd_CopyAtLine20
    db $00, $00, $f9, $71, $22, $98, $09, $00, $02
    dw ObjCmd_SetPos
    db $50, $10
    dw ObjCmd_SetLoop
    db $03, $0a, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $380
    db $0a, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $384
    dw ObjCmd_Loop
    dw ObjScript_02_71F2_Mode06_Printing_State24 + $60
    dw ObjCmd_CopyAtLine20
    db $00, $00, $fa, $71, $22, $98, $09, $00, $02
    dw ObjCmd_SetPos
    db $48, $10
    dw ObjCmd_SetLoop
    db $03, $0a, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $380
    db $0a, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $384
    dw ObjCmd_Loop
    dw ObjScript_02_71F2_Mode06_Printing_State24 + $7E
    dw ObjCmd_CopyAtLine20
    db $00, $00, $fb, $71, $22, $98, $09, $00, $02
    dw ObjCmd_SetPos
    db $40, $10
    dw ObjCmd_SetLoop
    db $03, $0a, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $380
    db $0a, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $384
    dw ObjCmd_Loop
    dw ObjScript_02_71F2_Mode06_Printing_State24 + $9C
    dw ObjCmd_CopyAtLine20
    db $00, $00, $fc, $71, $22, $98, $09, $00, $02
    dw ObjCmd_SetPos
    db $38, $10
    dw ObjCmd_SetLoop
    db $03, $0a, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $380
    db $0a, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $384
    dw ObjCmd_Loop
    dw ObjScript_02_71F2_Mode06_Printing_State24 + $BA
    dw ObjCmd_CopyAtLine20
    db $00, $00, $fd, $71, $22, $98, $09, $00, $02
    dw ObjCmd_SetPos
    db $30, $10
    dw ObjCmd_SetLoop
    db $03, $0a, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $380
    db $0a, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $384
    dw ObjCmd_Loop
    dw ObjScript_02_71F2_Mode06_Printing_State24 + $D8
    dw ObjCmd_CopyAtLine20
    db $00, $00, $fe, $71, $22, $98, $09, $00, $02
    dw ObjCmd_SetPos
    db $28, $10
    dw ObjCmd_SetLoop
    db $03, $0a, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $380
    db $0a, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $384
    dw ObjCmd_Loop
    dw ObjScript_02_71F2_Mode06_Printing_State24 + $F6
    dw ObjCmd_CopyAtLine20
    db $00, $00, $ff, $71, $22, $98, $09, $00, $02
    dw ObjCmd_SetPos
    db $20, $10
    dw ObjCmd_SetLoop
    db $03, $0a, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $380
    db $0a, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $384
    dw ObjCmd_Loop
    dw ObjScript_02_71F2_Mode06_Printing_State24 + $114
    dw ObjCmd_CopyAtLine20
    db $00, $00, $00, $72, $22, $98, $09, $00, $02
    dw ObjCmd_SetPos
    db $18, $10
    dw ObjCmd_SetLoop
    db $03, $0a, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $380
    db $0a, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $384
    dw ObjCmd_Loop
    dw ObjScript_02_71F2_Mode06_Printing_State24 + $132
    dw ObjCmd_CopyAtLine20
    db $00, $00, $01, $72, $22, $98, $09, $00, $02, $3f, $73, $02, $1f, $af, $ea, $50
    db $d9, $37, $c9



; ================================================================================================================
; ObjScript_02_7345_Mode06_Printing_State24
; -- cross-references, generated from the code --
; Data: 6 bytes
; Shown on: mode $06 state $23, mode $1B state $00
; Address taken by: Mode06_State23, Mode1B_State00
; ================================================================================================================
; C: read in the runs by Object_CreateWithParam; first read on the screen Mode06_Printing_State24
; (trace/read_screens_kitty*.npz)
ObjScript_02_7345_Mode06_Printing_State24::
    dw ObjScript_02_71F2_Mode06_Printing_State24 + $18
    dw Obj_NullCallback
    dw Obj_NullCallback


; ================================================================================================================
; Obj_ScriptNop
; Push hl / pop hl, carry set: a script command that does nothing; first run in the core replays of
; tools/kitty_core_paths.py.
; -- cross-references, generated from the code --
; Listed in: ObjScript_02_734F_Mode06_Printing_State2A
; ================================================================================================================
; C: push hl / pop hl, carry set: a script command that does nothing; first run in the core replays of
; tools/kitty_core_paths.py (trace/cov_kitty_paths.npz: the prints that end with the fruit game, mode $06 states $23 /
; $24); code read
Obj_ScriptNop::
    push hl                                       ; $734B
    pop hl                                        ; $734C
    scf                                           ; $734D
    ret                                           ; $734E



; ================================================================================================================
; ObjScript_02_734F_Mode06_Printing_State2A
; -- cross-references, generated from the code --
; Data: 37 bytes
; Shown on: mode $06 state $23
; Address taken by: Mode06_State23
; ================================================================================================================
; C: read in the runs by Object_RunAll, Object_CreateWithParam, ObjCmd_SetPos; first read on the screen
; Mode06_Printing_State2A (trace/read_screens_kitty*.npz)
ObjScript_02_734F_Mode06_Printing_State2A::
    dw ObjCmd_SetPos
    db $50, $38
    dw Obj_ScriptNop
    dw ObjCmd_Jump
    dw ObjScript_02_4654_Mode07_Exchange_State02 + $54
    dw ObjScript_02_734F_Mode06_Printing_State2A
    dw Obj_NullCallback
    dw Obj_NullCallback
    db $09, $1f, $f0, $44, $fe, $10, $20, $fa, $fa, $4c, $d9, $e0, $43, $c9, $c9, $5f
    db $73, $61, $73, $6d, $73



; ================================================================================================================
; Obj_GetSpeed
; BC = hFFCB-hFFCC; first run in the core replays of tools/kitty_core_paths.py.
; -- cross-references, generated from the code --
; Called by: PrintGame_ObjKitty, PrintGame_ObjKitty_74E6, PrintGame_ObjKitty_752B, PrintGame_ObjKitty_7577,
;     PrintGame_ObjKittyJumpStep, PrintGame_SaveKittyPos_7470
; Reads: hCopyReqSrcDstCnt
; ================================================================================================================
; C: BC = hFFCB-hFFCC; first run in the core replays of tools/kitty_core_paths.py (trace/cov_kitty_paths.npz: the
; prints that end with the fruit game, mode $06 states $23 / $24); code read
Obj_GetSpeed::
    ldh a, [hCopyReqSrcDstCnt]                    ; $7374
    ld c, a                                       ; $7376
    ldh a, [hCopyReqSrcDstCnt + $1]               ; $7377
    ld b, a                                       ; $7379
    ret                                           ; $737A



; ================================================================================================================
; PrintGame_ClampX
; Kitty kept between x $08 and $98 (the fraction cleared at the edges); first run in the core replays of
; tools/kitty_core_paths.py.
; -- cross-references, generated from the code --
; Called by: PrintGame_ObjKitty, PrintGame_ObjKitty_74E6, PrintGame_ObjKitty_752B, PrintGame_ObjKitty_7577,
;     PrintGame_ObjKittyJumpStep, PrintGame_SaveKittyPos_7470
; Reads: hKittHost_YesNoCursor_FFD2
; Writes: hCopyReqSrcDstCnt, hKittHost_YesNoCursor_FFD2, hPlayMenu_CursorUpdate_FFD1
; ================================================================================================================
; C: Kitty kept between x $08 and $98 (the fraction cleared at the edges); first run in the core replays of
; tools/kitty_core_paths.py (trace/cov_kitty_paths.npz: the prints that end with the fruit game, mode $06 states $23 /
; $24); code read
PrintGame_ClampX::
    ; The left edge: x 8, speed 0.
    ldh a, [hKittHost_YesNoCursor_FFD2]           ; $737B
    cp $08                                        ; $737D
    jr nc, jr_002_738c                            ; $737F

    ld bc, $0000                                  ; $7381
    ld a, $00                                     ; $7384
    ldh [hPlayMenu_CursorUpdate_FFD1], a          ; $7386
    ld a, $08                                     ; $7388
    ldh [hKittHost_YesNoCursor_FFD2], a           ; $738A

    ; The right edge: x $97, speed 0.
jr_002_738c:
    cp $98                                        ; $738C
    jr c, jr_002_739b                             ; $738E

    ld bc, $0000                                  ; $7390
    ld a, $ff                                     ; $7393
    ldh [hPlayMenu_CursorUpdate_FFD1], a          ; $7395
    ld a, $97                                     ; $7397
    ldh [hKittHost_YesNoCursor_FFD2], a           ; $7399

    ; The speed stored back.
jr_002_739b:
    ld a, c                                       ; $739B
    ldh [hCopyReqSrcDstCnt], a                    ; $739C
    ld a, b                                       ; $739E
    ldh [hCopyReqSrcDstCnt + $1], a               ; $739F
    ret                                           ; $73A1



; ================================================================================================================
; Obj_GetSpriteBC
; BC = hFFCD-hFFCE; first run in the core replays of tools/kitty_core_paths.py.
; -- cross-references, generated from the code --
; Called by: ObjScript_02_7044_Mode06_Printing_State1F_706D, PrintGame_ObjFall, PrintGame_ObjKitty_7577,
;     PrintGame_ObjKitty_75AE
; Reads: hCopyReqSrcDstCnt
; ================================================================================================================
; C: BC = hFFCD-hFFCE; first run in the core replays of tools/kitty_core_paths.py (trace/cov_kitty_paths.npz: the
; prints that end with the fruit game, mode $06 states $23 / $24); code read
Obj_GetSpriteBC::
    ldh a, [hCopyReqSrcDstCnt + $2]               ; $73A2
    ld c, a                                       ; $73A4
    ldh a, [hCopyReqSrcDstCnt + $3]               ; $73A5
    ld b, a                                       ; $73A7
    ret                                           ; $73A8



; ================================================================================================================
; Obj_SetSpriteBC
; HFFCD-hFFCE = BC; first run in the core replays of tools/kitty_core_paths.py.
; -- cross-references, generated from the code --
; Called by: ObjScript_02_7044_Mode06_Printing_State1F_706D, PrintGame_ObjFall, PrintGame_ObjKitty_7577,
;     PrintGame_ObjKittyJump
; Writes: hCopyReqSrcDstCnt
; ================================================================================================================
; C: hFFCD-hFFCE = BC; first run in the core replays of tools/kitty_core_paths.py (trace/cov_kitty_paths.npz: the
; prints that end with the fruit game, mode $06 states $23 / $24); code read
Obj_SetSpriteBC::
    ld a, c                                       ; $73A9
    ldh [hCopyReqSrcDstCnt + $2], a               ; $73AA
    ld a, b                                       ; $73AC
    ldh [hCopyReqSrcDstCnt + $3], a               ; $73AD
    ret                                           ; $73AF



; ================================================================================================================
; Call_002_73b0
; -- cross-references, generated from the code --
; Called by: PrintGame_ObjKitty_74E6, PrintGame_ObjKitty_752B
; ================================================================================================================
Call_002_73b0:
    bit 7, b                                      ; $73B0
    jr z, jr_002_73bd                             ; $73B2

    ld hl, $0180                                  ; $73B4
    add hl, bc                                    ; $73B7
    ret c                                         ; $73B8

    ld bc, $fe80                                  ; $73B9
    ret                                           ; $73BC


jr_002_73bd:
    ld hl, $fe80                                  ; $73BD
    add hl, bc                                    ; $73C0
    ret nc                                        ; $73C1

    ld bc, $0180                                  ; $73C2
    ret                                           ; $73C5



; ================================================================================================================
; PrintGame_SpeedFromKeys
; Left / Right held ($D8D8 bits 5 / 4): the speed BC - 8 / + 8, kept in range; first run in the core replays of
; tools/kitty_core_paths.py.
; -- cross-references, generated from the code --
; Called by: PrintGame_ObjKitty, PrintGame_ObjKitty_74E6, PrintGame_ObjKitty_752B, PrintGame_SaveKittyPos_7470
; Reads: wKeysHeld
; ================================================================================================================
; C: Left / Right held ($D8D8 bits 5 / 4): the speed BC - 8 / + 8, kept in range; first run in the core replays of
; tools/kitty_core_paths.py (trace/cov_kitty_paths.npz: the prints that end with the fruit game, mode $06 states $23 /
; $24); code read
PrintGame_SpeedFromKeys::
    ld a, [wKeysHeld]                             ; $73C6

    ; Left held: the speed - 8; Right held: + 8.
    bit PADB_LEFT, a                              ; $73C9
    jr z, jr_002_73d8                             ; $73CB

    ld hl, $fff8                                  ; $73cd: $21 $f8 $ff (a number, not a RAM address: ram_exclude)
    add hl, bc                                    ; $73D0
    ld c, l                                       ; $73D1
    ld b, h                                       ; $73D2
    bit 7, b                                      ; $73D3
    jr z, jr_002_73f7                             ; $73D5

    ret                                           ; $73D7


jr_002_73d8:
    ld a, [wKeysHeld]                             ; $73D8
    bit PADB_RIGHT, a                             ; $73DB
    jr z, jr_002_73ea                             ; $73DD

    ld hl, $0008                                  ; $73DF
    add hl, bc                                    ; $73E2
    ld c, l                                       ; $73E3
    ld b, h                                       ; $73E4
    bit 7, b                                      ; $73E5
    jr nz, jr_002_73ee                            ; $73E7

    ret                                           ; $73E9


    ; No key: friction of 16 towards 0.
jr_002_73ea:
    bit 7, b                                      ; $73EA
    jr z, jr_002_73f7                             ; $73EC

jr_002_73ee:
    ld hl, $0010                                  ; $73EE
    add hl, bc                                    ; $73F1
    ld c, l                                       ; $73F2
    ld b, h                                       ; $73F3
    jr c, jr_002_7400                             ; $73F4

    ret                                           ; $73F6


jr_002_73f7:
    ld hl, $fff0                                  ; $73f7: $21 $f0 $ff (a number, not a RAM address: ram_exclude)
    add hl, bc                                    ; $73FA
    ld c, l                                       ; $73FB
    ld b, h                                       ; $73FC
    jr nc, jr_002_7400                            ; $73FD

    ret                                           ; $73FF


    ; Crossing 0: stopped.
jr_002_7400:
    ld bc, $0000                                  ; $7400
    ret                                           ; $7403


    db $cb, $78, $28, $09, $21, $80, $01, $09, $d8, $01, $80, $fe, $c9, $21, $80, $fe
    db $09, $d0, $01, $80, $01, $c9, $cb, $78, $28, $09, $21, $80, $01, $09, $d8, $01
    db $80, $fe, $c9, $21, $80, $fe, $09, $d0, $01, $80, $01, $c9


; ================================================================================================================
; Call_002_7430
; -- cross-references, generated from the code --
; Called by: PrintGame_ObjKitty_7577, PrintGame_ObjKittyJumpStep
; Reads: wKeysHeld
; ================================================================================================================
Call_002_7430:
    ld a, [wKeysHeld]                             ; $7430

    ; The second speed routine: Left - 16, Right + 16, no friction.
    bit PADB_LEFT, a                              ; $7433
    jr z, jr_002_743e                             ; $7435

    ld hl, $fff0                                  ; $7437: $21 $f0 $ff (a number, not a RAM address: ram_exclude)
    add hl, bc                                    ; $743A
    ld c, l                                       ; $743B
    ld b, h                                       ; $743C
    ret                                           ; $743D


jr_002_743e:
    ld a, [wKeysHeld]                             ; $743E
    bit PADB_RIGHT, a                             ; $7441
    jr z, jr_002_744c                             ; $7443

    ld hl, $0010                                  ; $7445
    add hl, bc                                    ; $7448
    ld c, l                                       ; $7449
    ld b, h                                       ; $744A
    ret                                           ; $744B


jr_002_744c:
    ret                                           ; $744C



; ================================================================================================================
; PrintGame_SaveKittyPos
; Kitty position into $D94D / $D94E, and [$D94C] = x - $50 kept in 0-$5F (where the next fruit falls); first run
; in the core replays of tools/kitty_core_paths.py.
; -- cross-references, generated from the code --
; Called by: PrintGame_ObjKitty, PrintGame_ObjKitty_74E6, PrintGame_ObjKitty_752B, PrintGame_ObjKitty_7577,
;     PrintGame_ObjKittyJumpStep, PrintGame_SaveKittyPos_7470
; Reads: hKittHost_YesNoCursor_FFD2, hStamp_ObjSlideIn_FFD4
; Writes: wPrintGame_ObjCheckCatch_D94D, wPrintGame_ObjCheckCatch_D94E, wPrintGame_SaveKittyPos_D94C
; ================================================================================================================
; C: Kitty position into $D94D / $D94E, and [$D94C] = x - $50 kept in 0-$5F (where the next fruit falls); first run in
; the core replays of tools/kitty_core_paths.py (trace/cov_kitty_paths.npz: the prints that end with the fruit game,
; mode $06 states $23 / $24); code read
PrintGame_SaveKittyPos::
    ldh a, [hKittHost_YesNoCursor_FFD2]           ; $744D
    ld [wPrintGame_ObjCheckCatch_D94D], a         ; $744F
    ldh a, [hStamp_ObjSlideIn_FFD4]               ; $7452
    ld [wPrintGame_ObjCheckCatch_D94E], a         ; $7454
    ldh a, [hKittHost_YesNoCursor_FFD2]           ; $7457

    ; x - $50 kept in 0-$60.
    sub $50                                       ; $7459
    jr c, jr_002_7465                             ; $745B

    cp $60                                        ; $745D
    jr nc, jr_002_746a                            ; $745F

    ld [wPrintGame_SaveKittyPos_D94C], a          ; $7461
    ret                                           ; $7464


jr_002_7465:
    xor a                                         ; $7465
    ld [wPrintGame_SaveKittyPos_D94C], a          ; $7466
    ret                                           ; $7469


jr_002_746a:
    ld a, $60                                     ; $746A
    ld [wPrintGame_SaveKittyPos_D94C], a          ; $746C
    ret                                           ; $746F



; ================================================================================================================
; PrintGame_SaveKittyPos_7470
; -- cross-references, generated from the code --
; Calls: Call_000_2205, Obj_GetSpeed, PrintGame_ClampX, PrintGame_SaveKittyPos, PrintGame_SpeedFromKeys
; Reads: wKeysNew
; Writes: wSndSfx1
; Listed in: ObjScript_02_75F0_Mode06_Printing_State24
; ================================================================================================================
PrintGame_SaveKittyPos_7470:
    call Obj_GetSpeed                             ; $7470

    ; Kitty's per-frame routine: the speed from the keys, x clamped, the position stored.
    call PrintGame_SpeedFromKeys                  ; $7473
    call PrintGame_ClampX                         ; $7476
    call PrintGame_SaveKittyPos                   ; $7479
    ld a, [wKeysNew]                              ; $747C

    ; A: a sound and the jump animation; moving: the walk; B: a third animation.
    bit PADB_A, a                                 ; $747F
    jr z, jr_002_7491                             ; $7481

    push af                                       ; $7483
    ld a, SFX1_3A                                 ; $7484
    ld [wSndSfx1], a                              ; $7486
    pop af                                        ; $7489
    ld de, ObjScript_02_75F0_Mode06_Printing_State24 + $7E ; $748A
    call Call_000_2205                            ; $748D
    ret                                           ; $7490


jr_002_7491:
    ld a, b                                       ; $7491
    or c                                          ; $7492
    jr z, jr_002_749c                             ; $7493

    ld de, ObjScript_02_75F0_Mode06_Printing_State24 + $2E ; $7495
    call Call_000_2205                            ; $7498
    ret                                           ; $749B


jr_002_749c:
    ld a, [wKeysNew]                              ; $749C
    bit PADB_B, a                                 ; $749F
    jr z, jr_002_74aa                             ; $74A1

    ld de, ObjScript_02_7725_PrintGame_ShowResult + $2E ; $74A3
    call Call_000_2205                            ; $74A6
    ret                                           ; $74A9


jr_002_74aa:
    ret                                           ; $74AA



; ================================================================================================================
; PrintGame_ObjKitty
; Kitty: speed from the keys, x clamped, position saved; A ($D8D9 bit 0) jumps (sound $3A on channel 1, script
; 02:7686); first run in the core replays of tools/kitty_core_paths.py.
; -- cross-references, generated from the code --
; Calls: Call_000_2205, Obj_GetSpeed, PrintGame_ClampX, PrintGame_SaveKittyPos, PrintGame_SpeedFromKeys
; Reads: wKeysNew
; Writes: wSndSfx1
; Listed in: ObjScript_02_75F0_Mode06_Printing_State24
; ================================================================================================================
; C: Kitty: speed from the keys, x clamped, position saved; A ($D8D9 bit 0) jumps (sound $3A on channel 1, script
; 02:7686); first run in the core replays of tools/kitty_core_paths.py (trace/cov_kitty_paths.npz: the prints that end
; with the fruit game, mode $06 states $23 / $24); code read
PrintGame_ObjKitty::
    ; Each pose: the speed from the keys, X kept in the field, the position saved for the fruits.
    call Obj_GetSpeed                             ; $74AB
    call PrintGame_SpeedFromKeys                  ; $74AE
    call PrintGame_ClampX                         ; $74B1
    call PrintGame_SaveKittyPos                   ; $74B4
    ld a, [wKeysNew]                              ; $74B7
    bit PADB_A, a                                 ; $74BA
    jr z, jr_002_74cc                             ; $74BC

    push af                                       ; $74BE

    ; A: a jump, with its sound and script.
    ld a, SFX1_3A                                 ; $74BF
    ld [wSndSfx1], a                              ; $74C1
    pop af                                        ; $74C4
    ld de, ObjScript_02_75F0_Mode06_Printing_State24 + $96 ; $74C5
    call Call_000_2205                            ; $74C8
    ret                                           ; $74CB


jr_002_74cc:
    ld a, b                                       ; $74CC
    or c                                          ; $74CD
    jr z, jr_002_74d7                             ; $74CE

    ld de, ObjScript_02_75F0_Mode06_Printing_State24 + $56 ; $74D0
    call Call_000_2205                            ; $74D3
    ret                                           ; $74D6


jr_002_74d7:
    ld a, [wKeysNew]                              ; $74D7
    bit PADB_B, a                                 ; $74DA
    jr z, jr_002_74e5                             ; $74DC

    ld de, ObjScript_02_7725_PrintGame_ShowResult + $2E ; $74DE
    call Call_000_2205                            ; $74E1
    ret                                           ; $74E4


jr_002_74e5:
    ret                                           ; $74E5



; ================================================================================================================
; PrintGame_ObjKitty_74E6
; -- cross-references, generated from the code --
; Calls: Call_000_2205, Call_002_73b0, Obj_GetSpeed, PrintGame_ClampX, PrintGame_SaveKittyPos,
;     PrintGame_SpeedFromKeys
; Reads: wKeysHeld, wKeysNew
; Writes: wSndSfx1
; Listed in: ObjScript_02_75F0_Mode06_Printing_State24
; ================================================================================================================
PrintGame_ObjKitty_74E6:
    ; The speed from the keys, the position kept on the screen.
    call Obj_GetSpeed                             ; $74E6
    call PrintGame_SpeedFromKeys                  ; $74E9
    call Call_002_73b0                            ; $74EC

    ; A: a sound and the jump.
    call PrintGame_ClampX                         ; $74EF
    call PrintGame_SaveKittyPos                   ; $74F2
    ld a, [wKeysNew]                              ; $74F5
    bit PADB_A, a                                 ; $74F8
    jr z, jr_002_750a                             ; $74FA

    push af                                       ; $74FC
    ld a, SFX1_3A                                 ; $74FD
    ld [wSndSfx1], a                              ; $74FF
    pop af                                        ; $7502
    ld de, ObjScript_02_75F0_Mode06_Printing_State24 + $7E ; $7503
    call Call_000_2205                            ; $7506
    ret                                           ; $7509


    ; RIGHT: the walk to the right.
jr_002_750a:
    ld a, [wKeysHeld]                             ; $750A
    bit PADB_RIGHT, a                             ; $750D
    jr z, jr_002_7518                             ; $750F

    ld de, ObjScript_02_75F0_Mode06_Printing_State24 + $56 ; $7511
    call Call_000_2205                            ; $7514
    ret                                           ; $7517


    ; No LEFT and no speed: she stands still.
jr_002_7518:
    ld a, [wKeysHeld]                             ; $7518
    bit PADB_LEFT, a                              ; $751B
    jr nz, jr_002_752a                            ; $751D

    ld a, b                                       ; $751F
    or c                                          ; $7520
    jr nz, jr_002_752a                            ; $7521

    ld de, ObjScript_02_75F0_Mode06_Printing_State24 + $E ; $7523
    call Call_000_2205                            ; $7526
    ret                                           ; $7529


jr_002_752a:
    ret                                           ; $752A



; ================================================================================================================
; PrintGame_ObjKitty_752B
; -- cross-references, generated from the code --
; Calls: Call_000_2205, Call_002_73b0, Obj_GetSpeed, PrintGame_ClampX, PrintGame_SaveKittyPos,
;     PrintGame_SpeedFromKeys
; Reads: wKeysHeld, wKeysNew
; Writes: wSndSfx1
; Listed in: ObjScript_02_75F0_Mode06_Printing_State24
; ================================================================================================================
PrintGame_ObjKitty_752B:
    ; The speed from the keys, the position kept on the screen.
    call Obj_GetSpeed                             ; $752B
    call PrintGame_SpeedFromKeys                  ; $752E
    call Call_002_73b0                            ; $7531

    ; A: a sound and the jump.
    call PrintGame_ClampX                         ; $7534
    call PrintGame_SaveKittyPos                   ; $7537
    ld a, [wKeysNew]                              ; $753A
    bit PADB_A, a                                 ; $753D
    jr z, jr_002_754f                             ; $753F

    push af                                       ; $7541
    ld a, SFX1_3A                                 ; $7542
    ld [wSndSfx1], a                              ; $7544
    pop af                                        ; $7547
    ld de, ObjScript_02_75F0_Mode06_Printing_State24 + $96 ; $7548
    call Call_000_2205                            ; $754B
    ret                                           ; $754E


    ; LEFT: the walk to the left.
jr_002_754f:
    ld a, [wKeysHeld]                             ; $754F
    bit PADB_LEFT, a                              ; $7552
    jr z, jr_002_755d                             ; $7554

    ld de, ObjScript_02_75F0_Mode06_Printing_State24 + $2E ; $7556
    call Call_000_2205                            ; $7559
    ret                                           ; $755C


    ; No RIGHT and no speed: she stands still.
jr_002_755d:
    ld a, [wKeysHeld]                             ; $755D
    bit PADB_RIGHT, a                             ; $7560
    jr nz, jr_002_756f                            ; $7562

    ld a, b                                       ; $7564
    or c                                          ; $7565
    jr nz, jr_002_756f                            ; $7566

    ld de, ObjScript_02_75F0_Mode06_Printing_State24 + $1E ; $7568
    call Call_000_2205                            ; $756B
    ret                                           ; $756E


jr_002_756f:
    ret                                           ; $756F



; ================================================================================================================
; Call_002_7570
; -- cross-references, generated from the code --
; Called by: PrintGame_ObjKitty_7577, PrintGame_ObjKitty_75AE
; ================================================================================================================
Call_002_7570:
    ld hl, $0040                                  ; $7570
    add hl, bc                                    ; $7573
    ld c, l                                       ; $7574
    ld b, h                                       ; $7575
    ret                                           ; $7576



; ================================================================================================================
; PrintGame_ObjKitty_7577
; -- cross-references, generated from the code --
; Calls: Call_000_2205, Call_002_7430, Call_002_7570, Obj_GetSpeed, Obj_GetSpriteBC, Obj_SetSpriteBC,
;     PrintGame_ClampX, PrintGame_SaveKittyPos
; Reads: hStamp_ObjSlideIn_FFD4, wKeysHeld
; Writes: hStamp_ObjSlideIn_FFD4
; Listed in: ObjScript_02_75F0_Mode06_Printing_State24
; ================================================================================================================
PrintGame_ObjKitty_7577:
    ; In the air: gravity. A released during the rise stops it.
    call Obj_GetSpriteBC                          ; $7577
    call Call_002_7570                            ; $757A
    ld a, [wKeysHeld]                             ; $757D
    bit PADB_A, a                                 ; $7580
    jr nz, jr_002_758b                            ; $7582

    bit 7, b                                      ; $7584
    jr z, jr_002_758b                             ; $7586

    ld bc, $0000                                  ; $7588

    ; On the ground, y $78: she lands and stands.
jr_002_758b:
    ldh a, [hStamp_ObjSlideIn_FFD4]               ; $758B
    cp $78                                        ; $758D
    jr c, jr_002_759e                             ; $758F

    ld a, $78                                     ; $7591
    ldh [hStamp_ObjSlideIn_FFD4], a               ; $7593
    ld bc, $0000                                  ; $7595
    ld de, ObjScript_02_75F0_Mode06_Printing_State24 + $E ; $7598
    call Call_000_2205                            ; $759B

    ; The sideways speed, the position kept on the screen.
jr_002_759e:
    call Obj_SetSpriteBC                          ; $759E
    call Obj_GetSpeed                             ; $75A1
    call Call_002_7430                            ; $75A4
    call PrintGame_ClampX                         ; $75A7
    call PrintGame_SaveKittyPos                   ; $75AA
    ret                                           ; $75AD



; ================================================================================================================
; PrintGame_ObjKitty_75AE
; -- cross-references, generated from the code --
; Calls: Call_000_2205, Call_002_7570, Obj_GetSpriteBC
; Reads: hStamp_ObjSlideIn_FFD4, wKeysHeld
; Writes: hStamp_ObjSlideIn_FFD4
; Listed in: ObjScript_02_75F0_Mode06_Printing_State24
; ================================================================================================================
PrintGame_ObjKitty_75AE:
    ; In the air: gravity. A released during the rise stops it.
    call Obj_GetSpriteBC                          ; $75AE
    call Call_002_7570                            ; $75B1
    ld a, [wKeysHeld]                             ; $75B4
    bit PADB_A, a                                 ; $75B7
    jr nz, jr_002_75c2                            ; $75B9

    bit 7, b                                      ; $75BB
    jr z, jr_002_75c2                             ; $75BD

    ld bc, $0000                                  ; $75BF

    ; On the ground, y $78: she lands and stands.
jr_002_75c2:
    ldh a, [hStamp_ObjSlideIn_FFD4]               ; $75C2
    cp $78                                        ; $75C4
    jr c, PrintGame_ObjKittyJump                  ; $75C6

    ld a, $78                                     ; $75C8
    ldh [hStamp_ObjSlideIn_FFD4], a               ; $75CA
    ld bc, $0000                                  ; $75CC
    ld de, ObjScript_02_75F0_Mode06_Printing_State24 + $1E ; $75CF
    call Call_000_2205                            ; $75D2


; ================================================================================================================
; PrintGame_ObjKittyJump
; Object callback of Kitty's jump in the fruit game (script 02:7686, started by A in PrintGame_ObjKitty):
; Obj_SetSpriteBC, then the rest of PrintGame_ObjKittyJumpStep; first run in the core path album_print_fruit_A
; (tools/kitty_core_paths.py).
; -- cross-references, generated from the code --
; Jumped to from: PrintGame_ObjKitty_75AE
; Calls: Obj_SetSpriteBC
; ================================================================================================================
; C: object callback of Kitty's jump in the fruit game (script 02:7686, started by A in PrintGame_ObjKitty):
; Obj_SetSpriteBC, then the rest of PrintGame_ObjKittyJumpStep; first run in the core path album_print_fruit_A
; (tools/kitty_core_paths.py); code read
PrintGame_ObjKittyJump::
    call Obj_SetSpriteBC                          ; $75D5


; ================================================================================================================
; PrintGame_ObjKittyJumpStep
; The jump step: Obj_GetSpeed, 02:7430, PrintGame_ClampX, PrintGame_SaveKittyPos (the moves of PrintGame_ObjKitty
; without the keys), ret; first run in the core path album_print_fruit_A.
; -- cross-references, generated from the code --
; Calls: Call_002_7430, Obj_GetSpeed, PrintGame_ClampX, PrintGame_SaveKittyPos
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: the jump step: Obj_GetSpeed, 02:7430, PrintGame_ClampX, PrintGame_SaveKittyPos (the moves of PrintGame_ObjKitty
; without the keys), ret; first run in the core path album_print_fruit_A; code read
PrintGame_ObjKittyJumpStep::
    call Obj_GetSpeed                             ; $75D8
    call Call_002_7430                            ; $75DB
    call PrintGame_ClampX                         ; $75DE
    call PrintGame_SaveKittyPos                   ; $75E1
    ret                                           ; $75E4



; ================================================================================================================
; Obj_SetD94D
; $D94D = $80, $D94E = $78 (not run in the core).
; -- cross-references, generated from the code --
; Writes: wPrintGame_ObjCheckCatch_D94D, wPrintGame_ObjCheckCatch_D94E
; Listed in: ObjScript_02_75F0_Mode06_Printing_State24
; ================================================================================================================
; C: $D94D = $80, $D94E = $78 (not run in the core)
Obj_SetD94D::
    ld a, $80                                     ; $75E5
    ld [wPrintGame_ObjCheckCatch_D94D], a         ; $75E7
    ld a, $78                                     ; $75EA
    ld [wPrintGame_ObjCheckCatch_D94E], a         ; $75EC
    ret                                           ; $75EF



; ================================================================================================================
; ObjScript_02_75F0_Mode06_Printing_State24
; -- cross-references, generated from the code --
; Data: 309 bytes
; Shown on: mode $06 state $23, mode $1B state $00
; Address taken by: Mode06_State23, Mode1B_State00, PrintGame_ObjKitty, PrintGame_ObjKitty_74E6,
;     PrintGame_ObjKitty_752B, PrintGame_ObjKitty_7577, PrintGame_ObjKitty_75AE, PrintGame_SaveKittyPos_7470
; ================================================================================================================
; C: read in the runs by Object_RunAll, ObjCmd_Jump, ObjCmd_SetCallback; first read on the screen
; Mode06_Printing_State24 (trace/read_screens_kitty*.npz)
ObjScript_02_75F0_Mode06_Printing_State24::
    dw ObjScript_02_75F0_Mode06_Printing_State24 + $6
    dw Obj_NullCallback
    dw Obj_SetD94D
    dw ObjCmd_SetPos
    db $50, $78
    dw ObjCmd_Jump
    dw ObjScript_02_75F0_Mode06_Printing_State24 + $1E
    dw ObjCmd_SetCallback
    dw PrintGame_SaveKittyPos_7470
    db $0c, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $514
    db $40, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $514
    dw ObjCmd_Jump
    dw ObjScript_02_75F0_Mode06_Printing_State24 + $AE
    dw ObjCmd_SetCallback
    dw PrintGame_ObjKitty
    db $0c, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $488
    db $40, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $488
    dw ObjCmd_Jump
    dw ObjScript_02_75F0_Mode06_Printing_State24 + $AE
    dw ObjCmd_SetCallback
    dw PrintGame_ObjKitty_74E6
    db $04, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $514
    db $04, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $530
    db $06, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $54C
    db $04, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $530
    db $04, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $514
    db $04, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $568
    db $06, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $584
    db $04, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $568
    dw ObjCmd_Jump
    dw ObjScript_02_75F0_Mode06_Printing_State24 + $32
    dw ObjCmd_SetCallback
    dw PrintGame_ObjKitty_752B
    db $04, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $488
    db $04, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $4A4
    db $06, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $4C0
    db $04, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $4A4
    db $04, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $488
    db $04, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $4DC
    db $06, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $4F8
    db $04, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $4DC
    dw ObjCmd_Jump
    dw ObjScript_02_75F0_Mode06_Printing_State24 + $5A
    dw ObjCmd_SetSprite
    db $00, $fb
    dw ObjCmd_SetCallback
    dw PrintGame_ObjKitty_7577
    db $04, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $514
    db $04, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $530
    db $04, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $54C
    dw ObjCmd_Jump
    dw ObjScript_02_75F0_Mode06_Printing_State24 + $8E
    dw ObjCmd_SetSprite
    db $00, $fb
    dw ObjCmd_SetCallback
    dw PrintGame_ObjKitty_75AE
    db $04, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $488
    db $04, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $4A4
    db $04, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $4C0
    dw ObjCmd_Jump
    dw ObjScript_02_75F0_Mode06_Printing_State24 + $A6
    db $10, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $5A0
    dw ObjCmd_JumpRandom
    db $05
    dw ObjScript_02_75F0_Mode06_Printing_State24 + $BF
    dw ObjScript_02_75F0_Mode06_Printing_State24 + $CB
    dw ObjScript_02_75F0_Mode06_Printing_State24 + $DF
    dw ObjScript_02_75F0_Mode06_Printing_State24 + $FB
    dw ObjScript_02_75F0_Mode06_Printing_State24 + $10F
    db $04, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $5C0
    db $70, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $5A0
    dw ObjCmd_Jump
    dw ObjScript_02_75F0_Mode06_Printing_State24 + $BF
    db $04, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $5C0
    db $04, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $5A0
    db $04, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $5C0
    db $70, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $5A0
    dw ObjCmd_Jump
    dw ObjScript_02_75F0_Mode06_Printing_State24 + $CB
    db $70, $80
    dw OamList_03_637C_Mode06_Printing_State19
    db $04, $80
    dw OamList_03_63DC_PrintGame_Kitty
    db $04, $80
    dw OamList_03_637C_Mode06_Printing_State19
    db $04, $80
    dw OamList_03_63DC_PrintGame_Kitty
    db $60, $80
    dw OamList_03_637C_Mode06_Printing_State19
    db $60, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $5A0
    dw ObjCmd_Jump
    dw ObjScript_02_75F0_Mode06_Printing_State24 + $DF
    db $08, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $488
    db $08, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $5A0
    db $08, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $514
    db $58, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $5A0
    dw ObjCmd_Jump
    dw ObjScript_02_75F0_Mode06_Printing_State24 + $FB
    db $08, $80
    dw OamList_03_63FC_Mode06_Printing_State2A + $20
    db $08, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $5A0
    db $08, $80
    dw OamList_03_63FC_Mode06_Printing_State2A + $40
    db $58, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $5A0
    dw ObjCmd_Jump
    dw ObjScript_02_75F0_Mode06_Printing_State24 + $10F
    db $e5, $fa, $d8, $da, $11, $d0, $97, $06, $01, $21, $d4, $67, $cd, $65, $01, $e1
    db $37, $c9



; ================================================================================================================
; ObjScript_02_7725_PrintGame_ShowResult
; -- cross-references, generated from the code --
; Data: 110 bytes
; Shown on: mode $03 state $0A, mode $06 state $23, mode $1B state $00
; Address taken by: PrintGame_ObjKitty, PrintGame_SaveKittyPos_7470, PrintGame_ShowResult
; ================================================================================================================
; C: named by the code of PrintGame_ShowResult (02:77CF); read in the runs by Object_RunAll, ObjCmd_Jump; first read
; on the screen Mode06_Printing_State2A (trace/read_screens_kitty*.npz)
ObjScript_02_7725_PrintGame_ShowResult::
    db $08, $80, $1c, $63, $08, $80, $dc, $62, $08, $80, $1c, $63, $08, $80, $dc, $62
    db $08, $80, $1c, $63, $08, $80, $dc, $62, $08, $80, $1c, $63, $10, $80, $dc, $62
    db $28, $80, $fc, $63, $13, $77, $70, $80, $dc, $62, $1e, $1f, $25, $77, $08, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $5E0
    db $08, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $5A0
    db $08, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $5E0
    db $08, $80
    dw OamList_03_5D3C_Mode06_Printing_State1F + $5A0
    dw ObjCmd_Jump
    dw ObjScript_02_7725_PrintGame_ShowResult + $2E
    db $04, $80, $3c, $63, $50, $80, $5c, $63, $b0, $80, $dc, $62, $1e, $1f, $67, $77
    db $06, $80, $50, $62, $56, $80, $9c, $63, $06, $80, $bc, $63, $06, $80, $9c, $63
    db $06, $80, $bc, $63, $f0, $80, $9c, $63, $1e, $1f, $77, $77



; ================================================================================================================
; PrintGame_ShowResult
; The apples caught [$D94F] against the record [$DAD8] (Counters_Load first): a new record, 50 or more, 30 or
; more, or less pick the message (02:7777 ...); first run in the core replays of tools/kitty_core_paths.py.
; -- cross-references, generated from the code --
; Calls: Far_Call
; Reads: wMode06_State23_D94F
; Writes: wPrintGameRecord
; Takes the address of: wMode06_State0A_D896, wPrintGameRecord
; Listed in: ObjScript_02_77DE_Mode06_Printing_State2A
; ================================================================================================================
; C: the apples caught [$D94F] against the record [$DAD8] (Counters_Load first): a new record, 50 or more, 30 or more,
; or less pick the message (02:7777 ...); first run in the core replays of tools/kitty_core_paths.py
; (trace/cov_kitty_paths.npz: the prints that end with the fruit game, mode $06 states ...
PrintGame_ShowResult::
    ; The saved record.
    ld a, [wMode06_State23_D94F]                  ; $7793
    push af                                       ; $7796
    ld b, BANK(Counters_Load)                     ; $7797
    ld hl, Counters_Load                          ; $7799
    call Far_Call                                 ; $779C

    ; As many apples or more: a new record.
    pop af                                        ; $779F
    ld hl, wPrintGameRecord                       ; $77A0
    cp [hl]                                       ; $77A3
    jr nc, jr_002_77b3                            ; $77A4

    ; 50 or 30 and more share one message.
    cp $32                                        ; $77A6
    jr nc, jr_002_77d4                            ; $77A8

    cp $1e                                        ; $77AA
    jr nc, jr_002_77d4                            ; $77AC

    ; Fewer: another message.
    ld hl, ObjScript_02_7725_PrintGame_ShowResult + $52 ; $77AE
    scf                                           ; $77B1
    ret                                           ; $77B2


    ; The record saved.
jr_002_77b3:
    push hl                                       ; $77B3
    ld hl, wMode06_State0A_D896                   ; $77B4
    set 0, [hl]                                   ; $77B7
    pop hl                                        ; $77B9
    ld a, [wMode06_State23_D94F]                  ; $77BA
    ld [wPrintGameRecord], a                      ; $77BD
    ld b, BANK(Counters_Store)                    ; $77C0
    ld hl, Counters_Store                         ; $77C2
    call Far_Call                                 ; $77C5

    ; The message of the new record.
    push hl                                       ; $77C8
    ld hl, wMode06_State0A_D896                   ; $77C9
    res 0, [hl]                                   ; $77CC
    pop hl                                        ; $77CE
    ld hl, ObjScript_02_7725_PrintGame_ShowResult ; $77CF
    scf                                           ; $77D2
    ret                                           ; $77D3


jr_002_77d4:
    ld hl, ObjScript_02_7725_PrintGame_ShowResult + $2E ; $77D4
    scf                                           ; $77D7
    ret                                           ; $77D8


    db $21, $67, $77, $37, $c9


; ================================================================================================================
; ObjScript_02_77DE_Mode06_Printing_State2A
; -- cross-references, generated from the code --
; Data: 16 bytes
; Shown on: mode $03 state $0A, mode $06 state $23
; Address taken by: Mode06_State23
; Listed in: ObjScript_02_7854_Mode03_ViewAlbum_State0B
; ================================================================================================================
; C: read in the runs by Object_RunAll, Object_CreateWithParam, ObjCmd_SetPos; first read on the screen
; Mode06_Printing_State2A (trace/read_screens_kitty*.npz); kind OAM from the evidence of tools/kitty_layout_kinds.py
ObjScript_02_77DE_Mode06_Printing_State2A::
    dw ObjCmd_SetPos
    db $50, $78
    dw PrintGame_ShowResult
    dw ObjScript_02_77DE_Mode06_Printing_State2A
    dw Obj_NullCallback
    dw Obj_NullCallback
    dw ObjCmd_Jump
    dw ObjScript_02_484C_AlbumText_ObjCursor


; ================================================================================================================
; AlbumText_ObjCursor
; In step 2 ($D994) follows the text cursor $D98C, else hidden at y $A0; runs in the album text window (mode $03
; state $0B).
; -- cross-references, generated from the code --
; Reads: wAlbumText_CursorUpdate_D98C, wStamp_ObjSlideIn_D994
; Writes: hKittHost_YesNoCursor_FFD2, hStamp_ObjSlideIn_FFD4
; Takes the address of: hExchange_ObjFollowD9FD_FFD8
; Listed in: ObjScript_02_7854_Mode03_ViewAlbum_State0B
; ================================================================================================================
; C: in step 2 ($D994) follows the text cursor $D98C, else hidden at y $A0; runs in the album text window (mode $03
; state $0B)
AlbumText_ObjCursor::
    ; Hidden unless the keyboard is open.
    ld a, [wStamp_ObjSlideIn_D994]                ; $77EE
    cp $02                                        ; $77F1
    jr z, jr_002_77fa                             ; $77F3

    ld a, $a0                                     ; $77F5
    ldh [hStamp_ObjSlideIn_FFD4], a               ; $77F7
    ret                                           ; $77F9


    ; The position of the character.
jr_002_77fa:
    ld a, [wAlbumText_CursorUpdate_D98C]          ; $77FA
    sla a                                         ; $77FD
    ld c, a                                       ; $77FF
    ld b, $00                                     ; $7800
    ld hl, AlbumText_ObjCursor_Tbl781D            ; $7802
    add hl, bc                                    ; $7805
    ld a, [hl+]                                   ; $7806
    ldh [hKittHost_YesNoCursor_FFD2], a           ; $7807

    ; Moved since the last frame: the cursor's blink starts again.
    ld a, [hl+]                                   ; $7809
    ldh [hStamp_ObjSlideIn_FFD4], a               ; $780A
    ld hl, hExchange_ObjFollowD9FD_FFD8           ; $780C
    ld a, [wAlbumText_CursorUpdate_D98C]          ; $780F
    cp [hl]                                       ; $7812
    ld [hl], a                                    ; $7813
    jr z, jr_002_781c                             ; $7814

    ld de, ObjScript_02_484C_AlbumText_ObjCursor  ; $7816
    jp Jump_000_2205                              ; $7819


jr_002_781c:
    ret                                           ; $781C



; ================================================================================================================
; AlbumText_ObjCursor_Tbl781D
; -- cross-references, generated from the code --
; Data: 54 bytes
; Shown on: mode $03 state $0A
; Address taken by: AlbumText_ObjCursor
; ================================================================================================================
; C: named by the code of AlbumText_ObjCursor (02:7802); read in the runs by AlbumText_ObjCursor; first read on the
; screen Mode03_ViewAlbum_State0B (trace/read_screens_kitty*.npz)
AlbumText_ObjCursor_Tbl781D::
    db $10, $08, $20, $08, $30, $08, $40, $08, $50, $08, $60, $08, $70, $08, $80, $08
    db $90, $08, $10, $20, $20, $20, $30, $20, $40, $20, $50, $20, $60, $20, $70, $20
    db $80, $20, $90, $20, $10, $38, $20, $38, $30, $38, $40, $38, $50, $38, $60, $38
    db $70, $38, $80, $38, $90, $38


; ================================================================================================================
; Obj_Ret7853
; An object callback that only returns.
; -- cross-references, generated from the code --
; Listed in: ObjScript_02_7854_Mode03_ViewAlbum_State0B
; ================================================================================================================
; C: ret
Obj_Ret7853::
    ret                                           ; $7853



; ================================================================================================================
; ObjScript_02_7854_Mode03_ViewAlbum_State0B
; -- cross-references, generated from the code --
; Data: 6 bytes
; Shown on: mode $03 state $0A
; Address taken by: Mode03_State0A
; ================================================================================================================
; C: read in the runs by Object_CreateWithParam; first read on the screen Mode03_ViewAlbum_State0B
; (trace/read_screens_kitty*.npz)
ObjScript_02_7854_Mode03_ViewAlbum_State0B::
    dw ObjScript_02_77DE_Mode06_Printing_State2A + $C
    dw AlbumText_ObjCursor
    dw Obj_Ret7853


; ================================================================================================================
; AlbumText_ObjSlideIn
; $D994 = 1, slides in until y $F0.
; -- cross-references, generated from the code --
; Calls: Obj_ClearCallback
; Reads: hCopyReqSrcDstCnt, hStamp_ObjSlideIn_FFD4
; Writes: hCopyReqSrcDstCnt, hPlayMenu_CursorUpdate_FFD3, hStamp_ObjSlideIn_FFD4, wStamp_ObjSlideIn_D994,
;     wWyShadow
; Listed in: ObjScript_02_7901_Mode03_ViewAlbum_State0B
; ================================================================================================================
; C: $D994 = 1, slides in until y $F0; runs on its screen (03:0B) in the core replays (trace/entry_modes_kitty.csv);
; code read
AlbumText_ObjSlideIn::
    ld a, $01                                     ; $785A
    ld [wStamp_ObjSlideIn_D994], a                ; $785C
    ldh a, [hStamp_ObjSlideIn_FFD4]               ; $785F

    ; Not yet at the stop: the speed changed by -$C0 each frame.
    cp $f0                                        ; $7861
    jr c, jr_002_7895                             ; $7863

    xor a                                         ; $7865
    ldh [hPlayMenu_CursorUpdate_FFD3], a          ; $7866
    ldh [hStamp_ObjSlideIn_FFD4], a               ; $7868
    ldh a, [hCopyReqSrcDstCnt + $2]               ; $786A

    ; At the stop: the speed reversed and halved, a bounce; when it is under one pixel the slide ends.
    xor $ff                                       ; $786C
    ld c, a                                       ; $786E
    ldh a, [hCopyReqSrcDstCnt + $3]               ; $786F
    xor $ff                                       ; $7871
    ld b, a                                       ; $7873
    inc bc                                        ; $7874
    sra b                                         ; $7875
    rr c                                          ; $7877
    ld a, b                                       ; $7879
    and a                                         ; $787A
    jr nz, jr_002_7887                            ; $787B

    ld a, $02                                     ; $787D
    ld [wStamp_ObjSlideIn_D994], a                ; $787F
    call Obj_ClearCallback                        ; $7882
    xor a                                         ; $7885
    ld c, a                                       ; $7886

jr_002_7887:
    ld a, c                                       ; $7887
    ldh [hCopyReqSrcDstCnt + $2], a               ; $7888
    ld a, b                                       ; $788A
    ldh [hCopyReqSrcDstCnt + $3], a               ; $788B
    ldh a, [hStamp_ObjSlideIn_FFD4]               ; $788D

    ; The window follows the object (y + $58).
    add $58                                       ; $788F
    ld [wWyShadow], a                             ; $7891
    ret                                           ; $7894


jr_002_7895:
    ldh a, [hCopyReqSrcDstCnt + $2]               ; $7895
    ld c, a                                       ; $7897
    ldh a, [hCopyReqSrcDstCnt + $3]               ; $7898
    ld b, a                                       ; $789A
    ld hl, $ff40                                  ; $789B
    add hl, bc                                    ; $789E
    ld a, l                                       ; $789F
    ldh [hCopyReqSrcDstCnt + $2], a               ; $78A0
    ld a, h                                       ; $78A2
    ldh [hCopyReqSrcDstCnt + $3], a               ; $78A3
    ldh a, [hStamp_ObjSlideIn_FFD4]               ; $78A5
    add $58                                       ; $78A7
    ld [wWyShadow], a                             ; $78A9
    ret                                           ; $78AC



; ================================================================================================================
; AlbumText_ObjSlideOut
; $D994 = 3, slides until y $38.
; -- cross-references, generated from the code --
; Calls: Obj_ClearCallback
; Reads: hCopyReqSrcDstCnt, hStamp_ObjSlideIn_FFD4
; Writes: hCopyReqSrcDstCnt, hPlayMenu_CursorUpdate_FFD3, hStamp_ObjSlideIn_FFD4, wStamp_ObjSlideIn_D994,
;     wWyShadow
; Listed in: ObjScript_02_7901_Mode03_ViewAlbum_State0B
; ================================================================================================================
; C: $D994 = 3, slides until y $38; runs on its screen (03:0B) in the core replays (trace/entry_modes_kitty.csv); code
; read
AlbumText_ObjSlideOut::
    ld a, $03                                     ; $78AD
    ld [wStamp_ObjSlideIn_D994], a                ; $78AF
    ldh a, [hStamp_ObjSlideIn_FFD4]               ; $78B2

    ; Not yet at the stop: the speed changed by +$C0 each frame.
    cp $38                                        ; $78B4
    jr c, jr_002_78e9                             ; $78B6

    xor a                                         ; $78B8
    ldh [hPlayMenu_CursorUpdate_FFD3], a          ; $78B9
    ld a, $39                                     ; $78BB
    ldh [hStamp_ObjSlideIn_FFD4], a               ; $78BD
    ldh a, [hCopyReqSrcDstCnt + $2]               ; $78BF

    ; At the stop: the speed reversed and halved, a bounce; when it is under one pixel the slide ends.
    xor $ff                                       ; $78C1
    ld c, a                                       ; $78C3
    ldh a, [hCopyReqSrcDstCnt + $3]               ; $78C4
    xor $ff                                       ; $78C6
    ld b, a                                       ; $78C8
    inc bc                                        ; $78C9
    sra b                                         ; $78CA
    rr c                                          ; $78CC
    ld a, b                                       ; $78CE
    and a                                         ; $78CF
    jr nz, jr_002_78db                            ; $78D0

    xor a                                         ; $78D2
    ld [wStamp_ObjSlideIn_D994], a                ; $78D3
    call Obj_ClearCallback                        ; $78D6
    xor a                                         ; $78D9
    ld c, a                                       ; $78DA

jr_002_78db:
    ld a, c                                       ; $78DB
    ldh [hCopyReqSrcDstCnt + $2], a               ; $78DC
    ld a, b                                       ; $78DE
    ldh [hCopyReqSrcDstCnt + $3], a               ; $78DF
    ldh a, [hStamp_ObjSlideIn_FFD4]               ; $78E1

    ; The window follows the object (y + $58).
    add $58                                       ; $78E3
    ld [wWyShadow], a                             ; $78E5
    ret                                           ; $78E8


jr_002_78e9:
    ldh a, [hCopyReqSrcDstCnt + $2]               ; $78E9
    ld c, a                                       ; $78EB
    ldh a, [hCopyReqSrcDstCnt + $3]               ; $78EC
    ld b, a                                       ; $78EE
    ld hl, $00c0                                  ; $78EF
    add hl, bc                                    ; $78F2
    ld a, l                                       ; $78F3
    ldh [hCopyReqSrcDstCnt + $2], a               ; $78F4
    ld a, h                                       ; $78F6
    ldh [hCopyReqSrcDstCnt + $3], a               ; $78F7
    ldh a, [hStamp_ObjSlideIn_FFD4]               ; $78F9
    add $58                                       ; $78FB
    ld [wWyShadow], a                             ; $78FD
    ret                                           ; $7900



; ================================================================================================================
; ObjScript_02_7901_Mode03_ViewAlbum_State0B
; -- cross-references, generated from the code --
; Data: 58 bytes
; Shown on: mode $03 state $0A
; Address taken by: Mode03_State0A
; ================================================================================================================
; C: read in the runs by Object_RunAll, Object_CreateWithParam, ObjCmd_Sound; first read on the screen
; Mode03_ViewAlbum_State0B (trace/read_screens_kitty*.npz); kind OAM from the evidence of tools/kitty_layout_kinds.py
ObjScript_02_7901_Mode03_ViewAlbum_State0B::
    dw ObjCmd_SetPos
    db $00, $38
    dw ObjCmd_WaitBitsSet
    db $8d, $d9, $01
    dw ObjCmd_Sound
    db $30, $00
    dw ObjCmd_SetCallback
    dw AlbumText_ObjSlideIn
    dw ObjCmd_SetSprite
    db $00, $00
    dw ObjCmd_Wait
    db $01, $00
    dw ObjCmd_WaitBitsClear
    db $8d, $d9, $01
    dw ObjCmd_Sound
    db $31, $00
    dw ObjCmd_SetCallback
    dw AlbumText_ObjSlideOut
    dw ObjCmd_SetSprite
    db $00, $00
    dw ObjCmd_Wait
    db $01, $00
    dw ObjCmd_Jump
    dw ObjScript_02_7901_Mode03_ViewAlbum_State0B + $4
    db $09, $1f
    dw ObjScript_02_7901_Mode03_ViewAlbum_State0B
    dw Obj_NullCallback
    dw Obj_NullCallback


; ================================================================================================================
; AlbumText_ObjCursorCallback
; Cursor_Callback61FF.
; -- cross-references, generated from the code --
; Calls: Far_Call
; Listed in: ObjScript_02_7962_Mode0A_NameCard_State01
; ================================================================================================================
; C: Cursor_Callback61FF
AlbumText_ObjCursorCallback::
    ld b, BANK(Cursor_Callback61FF)               ; $793B
    ld hl, Cursor_Callback61FF                    ; $793D
    call Far_Call                                 ; $7940
    ret                                           ; $7943



; ================================================================================================================
; AlbumText_ObjPosFromD990
; HFFD2 / hFFD4 = $D990 / $D991, HL = 02:4858 (script callback).
; -- cross-references, generated from the code --
; Reads: wAlbumText_CursorUpdate_D991, wAlbumText_ObjPosFromD990
; Writes: hKittHost_YesNoCursor_FFD2, hStamp_ObjSlideIn_FFD4
; Listed in: ObjScript_02_7953_Mode03_ViewAlbum_State0B
; ================================================================================================================
; C: hFFD2 / hFFD4 = $D990 / $D991, HL = 02:4858 (script callback)
AlbumText_ObjPosFromD990::
    ld a, [wAlbumText_ObjPosFromD990]             ; $7944
    ldh [hKittHost_YesNoCursor_FFD2], a           ; $7947
    ld a, [wAlbumText_CursorUpdate_D991]          ; $7949
    ldh [hStamp_ObjSlideIn_FFD4], a               ; $794C
    ld hl, ObjScript_02_484C_AlbumText_ObjCursor + $C ; $794E
    scf                                           ; $7951
    ret                                           ; $7952



; ================================================================================================================
; ObjScript_02_7953_Mode03_ViewAlbum_State0B
; -- cross-references, generated from the code --
; Data: 6 bytes
; Shown on: mode $03 state $0A, mode $0A state $00, mode $0A state $02 (Name card: change / print / cancel)
; Listed in: ObjScript_02_7962_Mode0A_NameCard_State01
; ================================================================================================================
; C: read in the runs by Object_RunAll; first read on the screen Mode03_ViewAlbum_State0B
; (trace/read_screens_kitty*.npz); kind OAM from the evidence of tools/kitty_layout_kinds.py
ObjScript_02_7953_Mode03_ViewAlbum_State0B::
    dw AlbumText_ObjPosFromD990
    db $1e, $1f, $40, $45


; ================================================================================================================
; AlbumText_ObjLoadGlyphPage
; Text_LoadBigGlyphPage.
; -- cross-references, generated from the code --
; Calls: Far_Call
; Listed in: ObjScript_02_7962_Mode0A_NameCard_State01
; ================================================================================================================
; C: Text_LoadBigGlyphPage
AlbumText_ObjLoadGlyphPage::
    ld b, BANK(Text_LoadBigGlyphPage)             ; $7959
    ld hl, Text_LoadBigGlyphPage                  ; $795B
    call Far_Call                                 ; $795E
    ret                                           ; $7961



; ================================================================================================================
; ObjScript_02_7962_Mode0A_NameCard_State01
; -- cross-references, generated from the code --
; Data: 55 bytes
; Shown on: mode $03 state $0A, mode $0A state $00, mode $0A state $02 (Name card: change / print / cancel)
; Address taken by: Mode03_State0A
; Listed in: ObjScript_02_79B4_Mode0A_NameCard_State01
; ================================================================================================================
; C: read in the runs by ObjCmd_CopyAtLine20, Object_RunAll, Object_CreateWithParam; first read on the screen
; Mode0A_NameCard_State01 (trace/read_screens_kitty*.npz); kind OAM from the evidence of tools/kitty_layout_kinds.py
ObjScript_02_7962_Mode0A_NameCard_State01::
    dw ObjScript_02_7953_Mode03_ViewAlbum_State0B
    dw AlbumText_ObjCursorCallback
    dw AlbumText_ObjLoadGlyphPage
    dw Obj_SetD98B
    db $00, $00
    dw ObjCmd_CopyAtLine20
    db $08, $00, $30, $c2, $b0, $8b, $30, $02, $00
    dw Obj_SetD98B
    db $01, $00
    dw ObjCmd_CopyAtLine20
    db $08, $00, $60, $c4, $b0, $8b, $30, $02, $00
    dw Obj_SetD98B
    db $02, $00
    dw ObjCmd_CopyAtLine20
    db $08, $00, $90, $c6, $b0, $8b, $30, $02, $00
    dw ObjCmd_Jump
    dw ObjScript_02_7962_Mode0A_NameCard_State01 + $6


; ================================================================================================================
; Obj_SetD98B
; $D98B = the next byte, skip one (script callback).
; -- cross-references, generated from the code --
; Writes: wPrint_LoadItemPicture_D98B
; Listed in: ObjScript_02_7962_Mode0A_NameCard_State01
; ================================================================================================================
; C: $D98B = the next byte, skip one (script callback)
Obj_SetD98B::
    ld a, [hl+]                                   ; $7999
    ld [wPrint_LoadItemPicture_D98B], a           ; $799A
    inc hl                                        ; $799D
    xor a                                         ; $799E

jr_002_799f:
    dec a                                         ; $799F
    jr nz, jr_002_799f                            ; $79A0

    scf                                           ; $79A2
    ret                                           ; $79A3



; ================================================================================================================
; Obj_EndOnA
; Ends on A ($D8D9 bit 0).
; -- cross-references, generated from the code --
; Reads: wKeysNew
; Listed in: ObjScript_02_79B4_Mode0A_NameCard_State01
; ================================================================================================================
; C: ends on A ($D8D9 bit 0)
Obj_EndOnA::
    ld a, [wKeysNew]                              ; $79A4
    bit PADB_A, a                                 ; $79A7
    jr z, jr_002_79ae                             ; $79A9

    jp Obj_End                                    ; $79AB


jr_002_79ae:
    ret                                           ; $79AE



; ================================================================================================================
; Obj_ClearD98B
; Object helper: clears $D98B.
; -- cross-references, generated from the code --
; Writes: wPrint_LoadItemPicture_D98B
; Listed in: ObjScript_02_79B4_Mode0A_NameCard_State01
; ================================================================================================================
; C: $D98B = 0
Obj_ClearD98B::
    xor a                                         ; $79AF
    ld [wPrint_LoadItemPicture_D98B], a           ; $79B0
    ret                                           ; $79B3



; ================================================================================================================
; ObjScript_02_79B4_Mode0A_NameCard_State01
; -- cross-references, generated from the code --
; Data: 6 bytes
; Shown on: mode $0A state $00, mode $0A state $02 (Name card: change / print / cancel)
; Address taken by: Mode0A_State00, Mode0A_State02
; ================================================================================================================
; C: read in the runs by Object_CreateWithParam; first read on the screen Mode0A_NameCard_State01
; (trace/read_screens_kitty*.npz)
ObjScript_02_79B4_Mode0A_NameCard_State01::
    dw ObjScript_02_7962_Mode0A_NameCard_State01 + $6
    dw Obj_EndOnA
    dw Obj_ClearD98B


; ================================================================================================================
; NameCard_ObjCursorCallback
; Menu06_CursorCallback.
; -- cross-references, generated from the code --
; Calls: Far_Call
; Listed in: ObjScript_02_79CD_Mode0B_NameCardEdit_State10
; ================================================================================================================
; C: Menu06_CursorCallback
NameCard_ObjCursorCallback::
    ld b, BANK(Menu06_CursorCallback)             ; $79BA
    ld hl, Menu06_CursorCallback                  ; $79BC
    call Far_Call                                 ; $79BF
    ret                                           ; $79C2



; ================================================================================================================
; NameCard_ObjCursorPlace
; NameCardEdit_CursorPlace (script callback).
; -- cross-references, generated from the code --
; Calls: Far_Call
; Listed in: ObjScript_02_79CD_Mode0B_NameCardEdit_State10
; ================================================================================================================
; C: NameCardEdit_CursorPlace (script callback)
NameCard_ObjCursorPlace::
    ld b, BANK(NameCardEdit_CursorPlace)          ; $79C3
    ld hl, NameCardEdit_CursorPlace               ; $79C5
    call Far_Call                                 ; $79C8
    scf                                           ; $79CB
    ret                                           ; $79CC



; ================================================================================================================
; ObjScript_02_79CD_Mode0B_NameCardEdit_State10
; -- cross-references, generated from the code --
; Data: 16 bytes
; Shown on: mode $0B state $00, mode $0B state $01, mode $0B state $0F
; Address taken by: Mode0B_State00, Mode0B_State01, Mode0B_State0F
; ================================================================================================================
; C: read in the runs by Object_RunAll, Object_CreateWithParam, ObjCmd_SetFrac; first read on the screen
; Mode0B_NameCardEdit_State10 (trace/read_screens_kitty*.npz); kind OAM from the evidence of
; tools/kitty_layout_kinds.py
ObjScript_02_79CD_Mode0B_NameCardEdit_State10::
    dw ObjCmd_SetFrac
    dw Leftover_02_4728 + $59
    dw ObjCmd_SetCallback
    dw NameCard_ObjCursorCallback
    dw NameCard_ObjCursorPlace
    dw ObjScript_02_79CD_Mode0B_NameCardEdit_State10
    dw Obj_NullCallback
    dw Obj_ClearD8E0


; ================================================================================================================
; NameCardEdit_ObjFieldPos
; The position of field [$D97E] from 02:7A6B.
; -- cross-references, generated from the code --
; Reads: wNameCardEdit_PhotoCursorUpdate_D97E
; Listed in: ObjScript_02_79EE_Mode0B_NameCardEdit_State04
; ================================================================================================================
; C: the position of field [$D97E] from 02:7A6B; runs on its screen (0B:04) in the core replays
; (trace/entry_modes_kitty.csv); code read
NameCardEdit_ObjFieldPos::
    ld a, [wNameCardEdit_PhotoCursorUpdate_D97E]  ; $79DD
    sla a                                         ; $79E0
    ld c, a                                       ; $79E2
    ld b, $00                                     ; $79E3
    ld hl, ObjScript_02_7A35_NameCardEdit_ObjFieldTick + $36 ; $79E5
    add hl, bc                                    ; $79E8
    ld a, [hl+]                                   ; $79E9
    ld h, [hl]                                    ; $79EA
    ld l, a                                       ; $79EB
    scf                                           ; $79EC
    ret                                           ; $79ED



; ================================================================================================================
; ObjScript_02_79EE_Mode0B_NameCardEdit_State04
; -- cross-references, generated from the code --
; Data: 2 bytes
; Shown on: mode $0B state $03, mode $0B state $07, mode $0B state $09, mode $0B state $0B, mode $0B state $0D
; Listed in: ObjScript_02_7A35_NameCardEdit_ObjFieldTick
; ================================================================================================================
; C: read in the runs by Object_RunAll; first read on the screen Mode0B_NameCardEdit_State04
; (trace/read_screens_kitty*.npz); kind OAM from the evidence of tools/kitty_layout_kinds.py
ObjScript_02_79EE_Mode0B_NameCardEdit_State04::
    dw NameCardEdit_ObjFieldPos


; ================================================================================================================
; NameCardEdit_ObjFieldTick
; Ends at step 0 ($D994); else follows field [$D97E].
; -- cross-references, generated from the code --
; Reads: wNameCardEdit_PhotoCursorUpdate_D97E, wNameCardEdit_PhotoCursorUpdate_D97F, wStamp_ObjSlideIn_D994
; Writes: hKittHost_YesNoCursor_FFD2, hStamp_ObjSlideIn_FFD4
; Takes the address of: hExchange_ObjFollowD9FD_FFD8
; Listed in: ObjScript_02_7A35_NameCardEdit_ObjFieldTick
; ================================================================================================================
; C: ends at step 0 ($D994); else follows field [$D97E]; runs on its screen (0B:04) in the core replays
; (trace/entry_modes_kitty.csv); code read
NameCardEdit_ObjFieldTick::
    ; The field's window closed: the object ends.
    ld a, [wStamp_ObjSlideIn_D994]                ; $79F0
    cp $00                                        ; $79F3
    jp z, Obj_End                                 ; $79F5

    ; The field's table, then the position of its item.
    ld a, [wNameCardEdit_PhotoCursorUpdate_D97E]  ; $79F8
    sla a                                         ; $79FB
    ld c, a                                       ; $79FD
    ld b, $00                                     ; $79FE
    ld hl, ObjScript_02_7A35_NameCardEdit_ObjFieldTick; $7A00
    add hl, bc                                    ; $7A03
    ld c, [hl]                                    ; $7A04
    inc hl                                        ; $7A05
    ld h, [hl]                                    ; $7A06
    ld l, c                                       ; $7A07
    ld a, [wNameCardEdit_PhotoCursorUpdate_D97F]  ; $7A08
    sla a                                         ; $7A0B
    ld c, a                                       ; $7A0D
    ld b, $00                                     ; $7A0E
    add hl, bc                                    ; $7A10
    ld a, [hl+]                                   ; $7A11
    ldh [hKittHost_YesNoCursor_FFD2], a           ; $7A12

    ; Moved since the last frame?
    ld a, [hl+]                                   ; $7A14
    ldh [hStamp_ObjSlideIn_FFD4], a               ; $7A15
    ld hl, hExchange_ObjFollowD9FD_FFD8           ; $7A17
    ld a, [wNameCardEdit_PhotoCursorUpdate_D97F]  ; $7A1A
    cp [hl]                                       ; $7A1D
    ld [hl], a                                    ; $7A1E
    jr z, jr_002_7a34                             ; $7A1F

    ; Yes: the field's cursor script starts again.
    ld a, [wNameCardEdit_PhotoCursorUpdate_D97E]  ; $7A21
    sla a                                         ; $7A24
    ld c, a                                       ; $7A26
    ld b, $00                                     ; $7A27
    ld hl, ObjScript_02_7A35_NameCardEdit_ObjFieldTick + $36 ; $7A29
    add hl, bc                                    ; $7A2C
    ld a, [hl+]                                   ; $7A2D
    ld e, a                                       ; $7A2E
    ld a, [hl+]                                   ; $7A2F
    ld d, a                                       ; $7A30
    jp Jump_000_2205                              ; $7A31


jr_002_7a34:
    ret                                           ; $7A34



; ================================================================================================================
; ObjScript_02_7A35_NameCardEdit_ObjFieldTick
; -- cross-references, generated from the code --
; Data: 70 bytes
; Shown on: mode $0B state $03, mode $0B state $07, mode $0B state $09, mode $0B state $0B, mode $0B state $0D
; Address taken by: Mode0B_State03, Mode0B_State07, Mode0B_State09, Mode0B_State0B, Mode0B_State0D,
;     NameCardEdit_ObjFieldPos, NameCardEdit_ObjFieldTick
; ================================================================================================================
; C: named by the code of NameCardEdit_ObjFieldTick (02:7A00); read in the runs by NameCardEdit_ObjFieldTick,
; NameCardEdit_ObjFieldPos, Object_CreateWithParam; first read on the screen Mode0B_NameCardEdit_State08
; (trace/read_screens_kitty*.npz)
ObjScript_02_7A35_NameCardEdit_ObjFieldTick::
    db $3f, $7a, $45, $7a, $57, $7a, $59, $7a, $69, $7a, $1c, $2a, $4c, $2a, $7c, $2a
    db $3c, $25, $44, $25, $4c, $25, $54, $25, $5c, $25, $64, $25, $6c, $25, $74, $25
    db $7c, $25, $8c, $25, $3c, $3d, $44, $3d, $4c, $3d, $54, $3d, $64, $3d, $6c, $3d
    db $7c, $3d, $84, $3d, $94, $3d
    dw ObjScript_02_48A8_Mode0B_NameCardEdit_State10 + $34
    dw ObjScript_02_48A8_Mode0B_NameCardEdit_State10 + $28
    dw ObjScript_02_48A8_Mode0B_NameCardEdit_State10 + $28
    dw ObjScript_02_48A8_Mode0B_NameCardEdit_State10 + $28
    dw ObjScript_02_48A8_Mode0B_NameCardEdit_State10 + $28
    dw ObjScript_02_79EE_Mode0B_NameCardEdit_State04
    dw NameCardEdit_ObjFieldTick
    dw Obj_NullCallback


; ================================================================================================================
; NameCardEdit_ObjSlideIn
; $D994 = 1, slides in until y $F0.
; -- cross-references, generated from the code --
; Calls: Obj_ClearCallback
; Reads: hCopyReqSrcDstCnt, hStamp_ObjSlideIn_FFD4
; Writes: hCopyReqSrcDstCnt, hPlayMenu_CursorUpdate_FFD3, hStamp_ObjSlideIn_FFD4, wStamp_ObjSlideIn_D994,
;     wWyShadow
; Listed in: ObjScript_02_7B22_Mode0B_NameCardEdit_State04
; ================================================================================================================
; C: $D994 = 1, slides in until y $F0; runs on its screen (0B:04) in the core replays (trace/entry_modes_kitty.csv);
; code read
NameCardEdit_ObjSlideIn::
    ld a, $01                                     ; $7A7B
    ld [wStamp_ObjSlideIn_D994], a                ; $7A7D
    ldh a, [hStamp_ObjSlideIn_FFD4]               ; $7A80

    ; Not yet at the stop: the speed changed by -$C0 each frame.
    cp $f0                                        ; $7A82
    jr c, jr_002_7ab6                             ; $7A84

    xor a                                         ; $7A86
    ldh [hPlayMenu_CursorUpdate_FFD3], a          ; $7A87
    ldh [hStamp_ObjSlideIn_FFD4], a               ; $7A89
    ldh a, [hCopyReqSrcDstCnt + $2]               ; $7A8B

    ; At the stop: the speed reversed and halved, a bounce; when it is under one pixel the slide ends.
    xor $ff                                       ; $7A8D
    ld c, a                                       ; $7A8F
    ldh a, [hCopyReqSrcDstCnt + $3]               ; $7A90
    xor $ff                                       ; $7A92
    ld b, a                                       ; $7A94
    inc bc                                        ; $7A95
    sra b                                         ; $7A96
    rr c                                          ; $7A98
    ld a, b                                       ; $7A9A
    and a                                         ; $7A9B
    jr nz, jr_002_7aa8                            ; $7A9C

    ld a, $02                                     ; $7A9E
    ld [wStamp_ObjSlideIn_D994], a                ; $7AA0
    call Obj_ClearCallback                        ; $7AA3
    xor a                                         ; $7AA6
    ld c, a                                       ; $7AA7

jr_002_7aa8:
    ld a, c                                       ; $7AA8
    ldh [hCopyReqSrcDstCnt + $2], a               ; $7AA9
    ld a, b                                       ; $7AAB
    ldh [hCopyReqSrcDstCnt + $3], a               ; $7AAC
    ldh a, [hStamp_ObjSlideIn_FFD4]               ; $7AAE

    ; The window follows the object (y + $58).
    add $58                                       ; $7AB0
    ld [wWyShadow], a                             ; $7AB2
    ret                                           ; $7AB5


jr_002_7ab6:
    ldh a, [hCopyReqSrcDstCnt + $2]               ; $7AB6
    ld c, a                                       ; $7AB8
    ldh a, [hCopyReqSrcDstCnt + $3]               ; $7AB9
    ld b, a                                       ; $7ABB
    ld hl, $ff40                                  ; $7ABC
    add hl, bc                                    ; $7ABF
    ld a, l                                       ; $7AC0
    ldh [hCopyReqSrcDstCnt + $2], a               ; $7AC1
    ld a, h                                       ; $7AC3
    ldh [hCopyReqSrcDstCnt + $3], a               ; $7AC4
    ldh a, [hStamp_ObjSlideIn_FFD4]               ; $7AC6
    add $58                                       ; $7AC8
    ld [wWyShadow], a                             ; $7ACA
    ret                                           ; $7ACD



; ================================================================================================================
; NameCardEdit_ObjSlideOut
; $D994 = 3, slides until y $38.
; -- cross-references, generated from the code --
; Calls: Obj_End
; Reads: hCopyReqSrcDstCnt, hStamp_ObjSlideIn_FFD4
; Writes: hCopyReqSrcDstCnt, hPlayMenu_CursorUpdate_FFD3, hStamp_ObjSlideIn_FFD4, wStamp_ObjSlideIn_D994,
;     wWyShadow
; Listed in: ObjScript_02_7B22_Mode0B_NameCardEdit_State04
; ================================================================================================================
; C: $D994 = 3, slides until y $38; runs on its screen (0B:04) in the core replays (trace/entry_modes_kitty.csv); code
; read
NameCardEdit_ObjSlideOut::
    ld a, $03                                     ; $7ACE
    ld [wStamp_ObjSlideIn_D994], a                ; $7AD0
    ldh a, [hStamp_ObjSlideIn_FFD4]               ; $7AD3

    ; Not yet at the stop: the speed changed by +$C0 each frame.
    cp $38                                        ; $7AD5
    jr c, jr_002_7b0a                             ; $7AD7

    xor a                                         ; $7AD9
    ldh [hPlayMenu_CursorUpdate_FFD3], a          ; $7ADA
    ld a, $39                                     ; $7ADC
    ldh [hStamp_ObjSlideIn_FFD4], a               ; $7ADE
    ldh a, [hCopyReqSrcDstCnt + $2]               ; $7AE0

    ; At the stop: the speed reversed and halved, a bounce; when it is under one pixel the slide ends.
    xor $ff                                       ; $7AE2
    ld c, a                                       ; $7AE4
    ldh a, [hCopyReqSrcDstCnt + $3]               ; $7AE5
    xor $ff                                       ; $7AE7
    ld b, a                                       ; $7AE9
    inc bc                                        ; $7AEA
    sra b                                         ; $7AEB
    rr c                                          ; $7AED
    ld a, b                                       ; $7AEF
    and a                                         ; $7AF0
    jr nz, jr_002_7afc                            ; $7AF1

    xor a                                         ; $7AF3
    ld [wStamp_ObjSlideIn_D994], a                ; $7AF4
    call Obj_End                                  ; $7AF7
    xor a                                         ; $7AFA
    ld c, a                                       ; $7AFB

jr_002_7afc:
    ld a, c                                       ; $7AFC
    ldh [hCopyReqSrcDstCnt + $2], a               ; $7AFD
    ld a, b                                       ; $7AFF
    ldh [hCopyReqSrcDstCnt + $3], a               ; $7B00
    ldh a, [hStamp_ObjSlideIn_FFD4]               ; $7B02

    ; The window follows the object (y + $58).
    add $58                                       ; $7B04
    ld [wWyShadow], a                             ; $7B06
    ret                                           ; $7B09


jr_002_7b0a:
    ldh a, [hCopyReqSrcDstCnt + $2]               ; $7B0A
    ld c, a                                       ; $7B0C
    ldh a, [hCopyReqSrcDstCnt + $3]               ; $7B0D
    ld b, a                                       ; $7B0F
    ld hl, $00c0                                  ; $7B10
    add hl, bc                                    ; $7B13
    ld a, l                                       ; $7B14
    ldh [hCopyReqSrcDstCnt + $2], a               ; $7B15
    ld a, h                                       ; $7B17
    ldh [hCopyReqSrcDstCnt + $3], a               ; $7B18
    ldh a, [hStamp_ObjSlideIn_FFD4]               ; $7B1A
    add $58                                       ; $7B1C
    ld [wWyShadow], a                             ; $7B1E
    ret                                           ; $7B21



; ================================================================================================================
; ObjScript_02_7B22_Mode0B_NameCardEdit_State04
; -- cross-references, generated from the code --
; Data: 49 bytes
; Shown on: mode $0B state $03, mode $0B state $07, mode $0B state $09, mode $0B state $0B, mode $0B state $0D
; Address taken by: Mode0B_State03, Mode0B_State07, Mode0B_State09, Mode0B_State0B, Mode0B_State0D
; ================================================================================================================
; C: read in the runs by Object_RunAll, Object_CreateWithParam, ObjCmd_Sound; first read on the screen
; Mode0B_NameCardEdit_State04 (trace/read_screens_kitty*.npz); kind OAM from the evidence of
; tools/kitty_layout_kinds.py
ObjScript_02_7B22_Mode0B_NameCardEdit_State04::
    dw ObjCmd_SetPos
    db $00, $38
    dw ObjCmd_Sound
    db $30, $00
    dw ObjCmd_SetCallback
    dw NameCardEdit_ObjSlideIn
    dw ObjCmd_SetSprite
    db $00, $00
    dw ObjCmd_Wait
    db $01, $00
    dw ObjCmd_WaitBitsClear
    db $81, $d9, $01
    dw ObjCmd_Sound
    db $31, $00
    dw ObjCmd_SetCallback
    dw NameCardEdit_ObjSlideOut
    dw ObjCmd_SetSprite
    db $00, $00
    dw ObjCmd_Wait
    db $01, $00
    dw ObjCmd_Halt
    dw ObjScript_02_7B22_Mode0B_NameCardEdit_State04
    dw Obj_NullCallback
    dw Obj_NullCallback


; ================================================================================================================
; NameCardEdit_ObjPhotoCursor
; NameCardEdit_PhotoCursorCallback.
; -- cross-references, generated from the code --
; Calls: Far_Call
; Listed in: ObjScript_02_7B7B_Mode0B_NameCardEdit_State10
; ================================================================================================================
; C: NameCardEdit_PhotoCursorCallback
NameCardEdit_ObjPhotoCursor::
    ld b, BANK(NameCardEdit_PhotoCursorCallback)  ; $7B53
    ld hl, NameCardEdit_PhotoCursorCallback       ; $7B55
    call Far_Call                                 ; $7B58
    ret                                           ; $7B5B


    db $fa, $7e, $d9, $a7, $20, $05, $21, $6c, $48, $37, $c9, $21, $58, $48, $37, $c9
    db $5c, $7b


; ================================================================================================================
; NameCardEdit_ObjLoadField
; $D8E0 = 0, NameCardEdit_LoadFieldGlyphs.
; -- cross-references, generated from the code --
; Calls: Far_Call
; Writes: wObjResult
; Listed in: ObjScript_02_7B7B_Mode0B_NameCardEdit_State10
; ================================================================================================================
; C: $D8E0 = 0, NameCardEdit_LoadFieldGlyphs
NameCardEdit_ObjLoadField::
    xor a                                         ; $7B6E
    ld [wObjResult], a                            ; $7B6F
    ld b, BANK(NameCardEdit_LoadFieldGlyphs)      ; $7B72
    ld hl, NameCardEdit_LoadFieldGlyphs           ; $7B74
    call Far_Call                                 ; $7B77
    ret                                           ; $7B7A



; ================================================================================================================
; ObjScript_02_7B7B_Mode0B_NameCardEdit_State10
; -- cross-references, generated from the code --
; Data: 54 bytes
; Shown on: mode $0B state $00, mode $0B state $01, mode $0B state $03, mode $0B state $07, mode $0B state $09,
;     mode $0B state $0B (+ 2 more)
; Address taken by: Mode0B_State03, Mode0B_State07, Mode0B_State09, Mode0B_State0B, Mode0B_State0D
; Listed in: ObjScript_02_7BC2_Mode0B_NameCardEdit_State10
; ================================================================================================================
; C: read in the runs by ObjCmd_CopyAtLine20, Object_RunAll, Object_CreateWithParam; first read on the screen
; Mode0B_NameCardEdit_State10 (trace/read_screens_kitty*.npz); kind OAM from the evidence of
; tools/kitty_layout_kinds.py
ObjScript_02_7B7B_Mode0B_NameCardEdit_State10::
    dw NameCardEdit_ObjPhotoCursor + $19
    dw NameCardEdit_ObjPhotoCursor
    dw NameCardEdit_ObjLoadField
    dw ObjCmd_CopyAtLine20
    db $01, $00, $30, $c2, $70, $91, $90, $06, $00
    dw ObjCmd_CopyAtLine20
    db $08, $00, $30, $c2, $b0, $8b, $30, $02, $00
    dw ObjCmd_CopyAtLine20
    db $08, $00, $60, $c4, $b0, $8b, $30, $02, $00
    dw ObjCmd_CopyAtLine20
    db $08, $00, $90, $c6, $b0, $8b, $30, $02, $00
    dw ObjCmd_Jump
    dw ObjScript_02_7B7B_Mode0B_NameCardEdit_State10 + $11


; ================================================================================================================
; Obj_EndOnD8E0Bit0
; When $D8E0 bit 0 is set: hidden and the script 02:7FC0.
; -- cross-references, generated from the code --
; Calls: Obj_ClearCallback
; Reads: wObjResult
; Listed in: ObjScript_02_7BC2_Mode0B_NameCardEdit_State10
; ================================================================================================================
; C: when $D8E0 bit 0 is set: hidden and the script 02:7FC0
Obj_EndOnD8E0Bit0::
    ld a, [wObjResult]                            ; $7BB1
    bit 0, a                                      ; $7BB4
    jr z, jr_002_7bc1                             ; $7BB6

    call Obj_ClearCallback                        ; $7BB8
    ld de, ObjScript_02_7FBA_Puzzle15_ObjWaitMove + $6 ; $7BBB
    jp Jump_000_2205                              ; $7BBE


jr_002_7bc1:
    ret                                           ; $7BC1



; ================================================================================================================
; ObjScript_02_7BC2_Mode0B_NameCardEdit_State10
; -- cross-references, generated from the code --
; Data: 6 bytes
; Shown on: mode $0B state $00, mode $0B state $01, mode $0B state $0F
; Address taken by: Mode0B_State00, Mode0B_State01, Mode0B_State0F
; ================================================================================================================
; C: read in the runs by Object_CreateWithParam; first read on the screen Mode0B_NameCardEdit_State10
; (trace/read_screens_kitty*.npz)
ObjScript_02_7BC2_Mode0B_NameCardEdit_State10::
    dw ObjScript_02_7B7B_Mode0B_NameCardEdit_State10 + $6
    dw Obj_EndOnD8E0Bit0
    dw Obj_NullCallback


; ================================================================================================================
; Obj_KeyMaskStepCallback
; Obj_KeyMaskStep.
; -- cross-references, generated from the code --
; Calls: Far_Call
; Listed in: ObjScript_02_7BD4_Mode0B_NameCardEdit_State10
; ================================================================================================================
; C: Obj_KeyMaskStep
Obj_KeyMaskStepCallback::
    ld b, BANK(Obj_KeyMaskStep)                   ; $7BC8
    ld hl, Obj_KeyMaskStep                        ; $7BCA
    call Far_Call                                 ; $7BCD
    ret                                           ; $7BD0



; ================================================================================================================
; ObjScript_02_7BD1_Mode0B_NameCardEdit_State10
; -- cross-references, generated from the code --
; Data: 2 bytes
; Shown on: mode $0B state $01, mode $0B state $0F
; Listed in: ObjScript_02_7BD4_Mode0B_NameCardEdit_State10
; ================================================================================================================
; C: read in the runs by Object_RunAll; first read on the screen Mode0B_NameCardEdit_State10
; (trace/read_screens_kitty*.npz); kind OAM from the evidence of tools/kitty_layout_kinds.py
ObjScript_02_7BD1_Mode0B_NameCardEdit_State10::
    dw ObjCmd_Halt


; ================================================================================================================
; Obj_Ret7BD3
; An object callback that only returns.
; -- cross-references, generated from the code --
; Listed in: ObjScript_02_7BD4_Mode0B_NameCardEdit_State10
; ================================================================================================================
; C: ret
Obj_Ret7BD3::
    ret                                           ; $7BD3



; ================================================================================================================
; ObjScript_02_7BD4_Mode0B_NameCardEdit_State10
; -- cross-references, generated from the code --
; Data: 6 bytes
; Shown on: mode $0B state $01, mode $0B state $0F
; Address taken by: Mode0B_State01, Mode0B_State0F
; ================================================================================================================
; C: read in the runs by Object_CreateWithParam; first read on the screen Mode0B_NameCardEdit_State10
; (trace/read_screens_kitty*.npz)
ObjScript_02_7BD4_Mode0B_NameCardEdit_State10::
    dw ObjScript_02_7BD1_Mode0B_NameCardEdit_State10
    dw Obj_KeyMaskStepCallback
    dw Obj_Ret7BD3


; ================================================================================================================
; Exchange_ObjFollowD9FD
; Next frame; follows $D9FD (the exchange direction).
; -- cross-references, generated from the code --
; Calls: Call_000_2205, Obj_AdvanceFrame30, Obj_SetCallback
; Reads: hObjCmd_End_FFC3, hObjCmd_End_FFC4, hScratch_CursorUpdate_FFD9, hState, wMode07_State02_D9FD
; Writes: hCopyReqSrcDstCnt, hExchange_ObjFollowD9FD_FFD8, hScratch_CursorUpdate_FFD9
; Listed in: ObjScript_02_7C68_Mode07_Exchange_State02
; ================================================================================================================
; C: next frame; follows $D9FD (the exchange direction); runs on its screen (07:02) in the core replays
; (trace/entry_modes_kitty.csv); code read
Exchange_ObjFollowD9FD::
    call Obj_AdvanceFrame30                       ; $7BDA

    ; A new direction: the animation of that direction from the object's table.
    ld a, [wMode07_State02_D9FD]                  ; $7BDD
    ld c, a                                       ; $7BE0
    ldh a, [hScratch_CursorUpdate_FFD9]           ; $7BE1
    cp c                                          ; $7BE3
    jr z, jr_002_7bf6                             ; $7BE4

    ld a, c                                       ; $7BE6
    ldh [hScratch_CursorUpdate_FFD9], a           ; $7BE7
    ldh a, [hObjCmd_End_FFC3]                     ; $7BE9
    ld l, a                                       ; $7BEB
    ldh a, [hObjCmd_End_FFC4]                     ; $7BEC
    ld h, a                                       ; $7BEE
    ld e, [hl]                                    ; $7BEF
    inc hl                                        ; $7BF0
    ld d, [hl]                                    ; $7BF1
    call Call_000_2205                            ; $7BF2
    ret                                           ; $7BF5


jr_002_7bf6:
    ldh a, [hState]                               ; $7BF6

    ; In state 4: blinks for $17 frames (hidden every other 4 frames), then the result 4.
    cp $04                                        ; $7BF8
    jr nz, jr_002_7c0b                            ; $7BFA

    ld de, Exchange_ObjFollowD9FD_7C0C            ; $7BFC
    call Obj_SetCallback                          ; $7BFF
    ld a, $17                                     ; $7C02
    ldh [hExchange_ObjFollowD9FD_FFD8], a         ; $7C04
    xor a                                         ; $7C06
    ldh [hCopyReqSrcDstCnt + $2], a               ; $7C07
    ldh [hCopyReqSrcDstCnt + $3], a               ; $7C09

jr_002_7c0b:
    ret                                           ; $7C0B



; ================================================================================================================
; Exchange_ObjFollowD9FD_7C0C
; -- cross-references, generated from the code --
; Reads: hExchange_ObjFollowD9FD_FFD8, hFrameCounter, hObjCmd_Loop_FFD7
; Writes: hExchange_ObjFollowD9FD_FFD8, hStamp_ObjSlideIn_FFD4, wObjResult
; Address taken by: Exchange_ObjFollowD9FD
; ================================================================================================================
Exchange_ObjFollowD9FD_7C0C:
    ; The countdown.
    ldh a, [hExchange_ObjFollowD9FD_FFD8]         ; $7C0C
    and a                                         ; $7C0E
    jr z, jr_002_7c24                             ; $7C0F

    ; Shown and hidden by turns, four frames each.
    dec a                                         ; $7C11
    ldh [hExchange_ObjFollowD9FD_FFD8], a         ; $7C12
    ldh a, [hFrameCounter]                        ; $7C14
    and $04                                       ; $7C16
    jr z, jr_002_7c1f                             ; $7C18

    ldh a, [hObjCmd_Loop_FFD7]                    ; $7C1A
    ldh [hStamp_ObjSlideIn_FFD4], a               ; $7C1C
    ret                                           ; $7C1E


jr_002_7c1f:
    ld a, $c0                                     ; $7C1F
    ldh [hStamp_ObjSlideIn_FFD4], a               ; $7C21
    ret                                           ; $7C23


    ; At 0: bit 2 of the choice flag.
jr_002_7c24:
    ld a, $04                                     ; $7C24
    ld [wObjResult], a                            ; $7C26
    ret                                           ; $7C29



; ================================================================================================================
; ObjScript_02_7C2A_Mode07_Exchange_State02
; -- cross-references, generated from the code --
; Data: 12 bytes
; Shown on: mode $07 state $00
; Listed in: ObjScript_02_7C68_Mode07_Exchange_State02
; ================================================================================================================
; C: read in the runs by Object_RunAll, ObjCmd_SetPos, ObjCmd_Jump; first read on the screen Mode07_Exchange_State02
; (trace/read_screens_kitty*.npz); kind OAM from the evidence of tools/kitty_layout_kinds.py
ObjScript_02_7C2A_Mode07_Exchange_State02::
    dw Obj_ClearD882Bit3
    dw ObjCmd_SetPos
    db $14, $20
    dw Obj_CopyD4ToD7
    dw ObjCmd_Jump
    dw ObjScript_02_4654_Mode07_Exchange_State02 + $60


; ================================================================================================================
; Obj_ClearD882Bit3
; $D882 bit 3 cleared (script callback).
; -- cross-references, generated from the code --
; Takes the address of: wLcdcShadow
; Listed in: ObjScript_02_7C2A_Mode07_Exchange_State02
; ================================================================================================================
; C: $D882 bit 3 cleared (script callback)
Obj_ClearD882Bit3::
    push hl                                       ; $7C36
    ld hl, wLcdcShadow                            ; $7C37
    res 3, [hl]                                   ; $7C3A
    pop hl                                        ; $7C3C
    scf                                           ; $7C3D
    ret                                           ; $7C3E



; ================================================================================================================
; ObjScript_02_7C3F_Mode07_Exchange_State02
; -- cross-references, generated from the code --
; Data: 32 bytes
; Shown on: mode $07 state $00
; Listed in: ObjScript_02_7C68_Mode07_Exchange_State02
; ================================================================================================================
; C: read in the runs by Object_RunAll, ObjCmd_SetPos, ObjCmd_Jump; first read on the screen Mode07_Exchange_State02
; (trace/read_screens_kitty*.npz); kind OAM from the evidence of tools/kitty_layout_kinds.py
ObjScript_02_7C3F_Mode07_Exchange_State02::
    dw ObjCmd_SetPos
    db $24, $20
    dw Obj_CopyD4ToD7
    dw ObjCmd_Jump
    dw ObjScript_02_4654_Mode07_Exchange_State02 + $68
    dw ObjCmd_SetPos
    db $38, $20
    dw Obj_CopyD4ToD7
    dw ObjCmd_Jump
    dw ObjScript_02_4654_Mode07_Exchange_State02 + $70
    dw Obj_SetD882Bit3
    dw ObjCmd_SetPos
    db $6c, $20
    dw Obj_CopyD4ToD7
    dw ObjCmd_Jump
    dw ObjScript_02_4654_Mode07_Exchange_State02 + $78


; ================================================================================================================
; Obj_SetD882Bit3
; $D882 bit 3 set (script callback).
; -- cross-references, generated from the code --
; Takes the address of: wLcdcShadow
; Listed in: ObjScript_02_7C3F_Mode07_Exchange_State02
; ================================================================================================================
; C: $D882 bit 3 set (script callback)
Obj_SetD882Bit3::
    push hl                                       ; $7C5F
    ld hl, wLcdcShadow                            ; $7C60
    set 3, [hl]                                   ; $7C63
    pop hl                                        ; $7C65
    scf                                           ; $7C66
    ret                                           ; $7C67



; ================================================================================================================
; ObjScript_02_7C68_Mode07_Exchange_State02
; The exchange screen's objects. Scripts: + 0 and + $A (`ObjCmd_SetPos` $7C, $20 or $90, $20; `Obj_CopyD4ToD7`;
; `ObjCmd_Jump` $46D4 / $46DC), and three that jump by the direction byte `$D9FD` (`ObjCmd_JumpByByte`: + $14 to
; $7C2A / $7C53, + $22 to $7C3F / $7C68, + $30 to $7C49 / $7C72). Records, named by `Mode07_State00`
; (06:6211-6226): + $1C, + $2A and + $38 {one of those scripts, callback `Exchange_ObjFollowD9FD`}, + $3E {script
; $46E4, `Obj_NullCallback`}. (An object script is a list of words run by `Object_RunAll`: a word with bit 7 clear
; calls that command, bank 2 mapped, with its arguments after it; a word with bit 7 set waits that many frames
; showing the sprite layout of bank $03 in the next word. An object record is the script and the per-frame
; callback, 4 bytes, copied by `Object_CreateWithParam`.)
; -- cross-references, generated from the code --
; Calls: Far_Call
; Address taken by: Mode07_State00
; ================================================================================================================
; C: read in the runs by Object_CreateWithParam, Object_RunAll, ObjCmd_JumpByByte; first read on the screen
; Mode07_Exchange_State02 (trace/read_screens_kitty*.npz); kind OAM from the evidence of tools/kitty_layout_kinds.py
ObjScript_02_7C68_Mode07_Exchange_State02::
    dw ObjCmd_SetPos
    db $7c, $20
    dw Obj_CopyD4ToD7
    dw ObjCmd_Jump
    dw ObjScript_02_4654_Mode07_Exchange_State02 + $80
    dw ObjCmd_SetPos
    db $90, $20
    dw Obj_CopyD4ToD7
    dw ObjCmd_Jump
    dw ObjScript_02_4654_Mode07_Exchange_State02 + $88
    dw ObjCmd_JumpByByte
    db $fd, $d9
    dw ObjScript_02_7C2A_Mode07_Exchange_State02
    dw ObjScript_02_7C3F_Mode07_Exchange_State02 + $14
    dw ObjScript_02_7C68_Mode07_Exchange_State02 + $14
    dw Exchange_ObjFollowD9FD
    dw Obj_NullCallback
    dw ObjCmd_JumpByByte
    db $fd, $d9
    dw ObjScript_02_7C3F_Mode07_Exchange_State02
    dw ObjScript_02_7C68_Mode07_Exchange_State02
    dw ObjScript_02_7C68_Mode07_Exchange_State02 + $22
    dw Exchange_ObjFollowD9FD
    dw Obj_NullCallback
    dw ObjCmd_JumpByByte
    db $fd, $d9
    dw ObjScript_02_7C3F_Mode07_Exchange_State02 + $A
    dw ObjScript_02_7C68_Mode07_Exchange_State02 + $A
    dw ObjScript_02_7C68_Mode07_Exchange_State02 + $30
    dw Exchange_ObjFollowD9FD
    dw Obj_NullCallback
    dw ObjScript_02_4654_Mode07_Exchange_State02 + $90
    dw Obj_NullCallback
    dw Obj_NullCallback

    ld b, BANK(PhotoTrain_CursorUpdate_Far)       ; $7CAC
    ld hl, PhotoTrain_CursorUpdate_Far            ; $7CAE
    call Far_Call                                 ; $7CB1
    ret                                           ; $7CB4



; ================================================================================================================
; PhotoTrain_ScriptPageBack
; -- cross-references, generated from the code --
; Data: 30 bytes
; Address taken by: PhotoTrain_TurnPageBack
; ================================================================================================================
; C: photo train of the exchange (mode $08), Left past the first column: object script of the turn to the previous
; page of 8 photos; run in the core link exchange recv_turns_pages (trace/link_core_kitty.csv)
PhotoTrain_ScriptPageBack::
    dw ObjCmd_SetCallback
    dw Obj_NullCallback
    db $d3, $7c, $10, $1f, $01, $00, $fd, $7c, $16, $1f, $0f, $7d, $1e, $80, $00, $00
    db $16, $1f, $b9, $7f, $20, $7d, $1e, $1f, $cb, $7d


; ================================================================================================================
; PhotoTrain_PageBackStart
; -- cross-references, generated from the code --
; Calls: Far_Call, Far_CallKeepA
; Reads: wPhotoTrainPage
; Writes: wScxShadow, wWxShadow
; Takes the address of: wLcdcShadow
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: photo train of the exchange (mode $08), page back: the page shown is drawn in the window, the window placed to
; slide; run in recv_turns_pages
PhotoTrain_PageBackStart::
    push hl                                       ; $7CD3
    ld b, BANK(PhotoTrain_FillEmptyTiles)         ; $7CD4
    ld hl, PhotoTrain_FillEmptyTiles + $18        ; $7CD6
    call Far_Call                                 ; $7CD9
    ld a, [wPhotoTrainPage]                       ; $7CDC
    inc a                                         ; $7CDF
    ld de, $9be0                                  ; $7CE0
    ld b, BANK(PhotoTrain_LoadPageMap)            ; $7CE3
    ld hl, PhotoTrain_LoadPageMap + $1A           ; $7CE5
    call Far_CallKeepA                            ; $7CE8
    ld hl, wLcdcShadow                            ; $7CEB
    set 5, [hl]                                   ; $7CEE
    ld a, $00                                     ; $7CF0
    ld [wWxShadow], a                             ; $7CF2
    ld a, $78                                     ; $7CF5
    ld [wScxShadow], a                            ; $7CF7
    pop hl                                        ; $7CFA
    scf                                           ; $7CFB
    ret                                           ; $7CFC



; ================================================================================================================
; PhotoTrain_PageBackDrawMap
; -- cross-references, generated from the code --
; Calls: Far_CallKeepA
; Reads: wPhotoTrainPage
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: photo train of the exchange (mode $08), page back: map of the new page ($D9FC) drawn at $9800; run in
; recv_turns_pages
PhotoTrain_PageBackDrawMap::
    push hl                                       ; $7CFD
    ld a, [wPhotoTrainPage]                       ; $7CFE
    ld de, $9800                                  ; $7D01
    ld b, BANK(PhotoTrain_LoadPageMap)            ; $7D04
    ld hl, PhotoTrain_LoadPageMap + $1A           ; $7D06
    call Far_CallKeepA                            ; $7D09
    pop hl                                        ; $7D0C
    scf                                           ; $7D0D
    ret                                           ; $7D0E



; ================================================================================================================
; PhotoTrain_PageBackSlide
; -- cross-references, generated from the code --
; Reads: wScxShadow, wWxShadow
; Writes: wScxShadow, wWxShadow
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: photo train of the exchange (mode $08), page back, every frame: window x + 4 and y or scroll - 4 ($D888 / $D886);
; run in recv_turns_pages
PhotoTrain_PageBackSlide::
    ld a, [wScxShadow]                            ; $7D0F
    sub $04                                       ; $7D12
    ld [wScxShadow], a                            ; $7D14
    ld a, [wWxShadow]                             ; $7D17
    add $04                                       ; $7D1A
    ld [wWxShadow], a                             ; $7D1C
    ret                                           ; $7D1F



; ================================================================================================================
; PhotoTrain_PageBackEnd
; -- cross-references, generated from the code --
; Calls: Vram_CopyHBlank
; Reads: hState, wPhotoTrainPage
; Writes: wWxShadow
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: photo train of the exchange (mode $08), page back: waits for state $03, then copies the thumbnails $C000-$C7FF to
; $9000; run in recv_turns_pages
PhotoTrain_PageBackEnd::
    ld a, $a0                                     ; $7D20
    ld [wWxShadow], a                             ; $7D22
    ldh a, [hState]                               ; $7D25
    cp $03                                        ; $7D27
    jr nz, jr_002_7d32                            ; $7D29

    ld bc, $0001                                  ; $7D2B
    dec hl                                        ; $7D2E
    dec hl                                        ; $7D2F
    and a                                         ; $7D30
    ret                                           ; $7D31


jr_002_7d32:
    push hl                                       ; $7D32
    ld de, $c000                                  ; $7D33
    ld hl, $9000                                  ; $7D36
    ld bc, $0800                                  ; $7D39
    call Vram_CopyHBlank                          ; $7D3C
    ld a, [wPhotoTrainPage]                       ; $7D3F
    pop hl                                        ; $7D42
    scf                                           ; $7D43
    ret                                           ; $7D44



; ================================================================================================================
; PhotoTrain_ScriptPageForward
; -- cross-references, generated from the code --
; Data: 20 bytes
; Shown on: mode $08 state $01, mode $0C state $00
; Address taken by: PhotoTrain_TurnPageForward
; ================================================================================================================
; C: photo train of the exchange (mode $08), Right past the last column: object script of the turn to the next page of
; 8 photos; run in recv_turns_pages
PhotoTrain_ScriptPageForward::
    db $59, $7d, $16, $1f, $82, $7d, $1e, $80, $00, $00, $16, $1f, $b9, $7f, $93, $7d
    db $1e, $1f, $cb, $7d


; ================================================================================================================
; PhotoTrain_PageForwardStart
; -- cross-references, generated from the code --
; Calls: Far_Call, Far_CallKeepA
; Reads: wPhotoTrainPage
; Writes: wScxShadow, wWxShadow
; Takes the address of: wLcdcShadow
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: photo train of the exchange (mode $08), page forward: the new page's map drawn in the window, the window placed
; to slide; run in recv_turns_pages
PhotoTrain_PageForwardStart::
    push hl                                       ; $7D59
    ld b, BANK(PhotoTrain_FillEmptyTiles)         ; $7D5A
    ld hl, PhotoTrain_FillEmptyTiles + $18        ; $7D5C
    call Far_Call                                 ; $7D5F
    ld a, [wPhotoTrainPage]                       ; $7D62
    ld de, $9be0                                  ; $7D65
    ld b, BANK(PhotoTrain_LoadPageMap)            ; $7D68
    ld hl, PhotoTrain_LoadPageMap + $1A           ; $7D6A
    call Far_CallKeepA                            ; $7D6D
    ld hl, wLcdcShadow                            ; $7D70
    set 5, [hl]                                   ; $7D73
    ld a, $78                                     ; $7D75
    ld [wWxShadow], a                             ; $7D77
    ld a, $00                                     ; $7D7A
    ld [wScxShadow], a                            ; $7D7C
    pop hl                                        ; $7D7F
    scf                                           ; $7D80
    ret                                           ; $7D81



; ================================================================================================================
; PhotoTrain_PageForwardSlide
; -- cross-references, generated from the code --
; Reads: wScxShadow, wWxShadow
; Writes: wScxShadow, wWxShadow
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: photo train of the exchange (mode $08), page forward, every frame: $D886 + 4, $D888 - 4; run in recv_turns_pages
PhotoTrain_PageForwardSlide::
    ld a, [wScxShadow]                            ; $7D82
    add $04                                       ; $7D85
    ld [wScxShadow], a                            ; $7D87
    ld a, [wWxShadow]                             ; $7D8A
    sub $04                                       ; $7D8D
    ld [wWxShadow], a                             ; $7D8F
    ret                                           ; $7D92



; ================================================================================================================
; PhotoTrain_PageForwardEnd
; -- cross-references, generated from the code --
; Calls: Far_CallKeepA, Vram_CopyHBlank
; Reads: hState, wPhotoTrainPage
; Writes: wScxShadow
; Takes the address of: wLcdcShadow
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: photo train of the exchange (mode $08), page forward: waits for state $03, then copies the thumbnails $C000-$C7FF
; to $9000 and draws the map at $9800; run in recv_turns_pages
PhotoTrain_PageForwardEnd::
    ldh a, [hState]                               ; $7D93
    cp $03                                        ; $7D95
    jr nz, jr_002_7da0                            ; $7D97

    ld bc, $0001                                  ; $7D99
    dec hl                                        ; $7D9C
    dec hl                                        ; $7D9D
    and a                                         ; $7D9E
    ret                                           ; $7D9F


jr_002_7da0:
    push hl                                       ; $7DA0
    ld de, $c000                                  ; $7DA1
    ld hl, $9000                                  ; $7DA4
    ld bc, $0800                                  ; $7DA7
    call Vram_CopyHBlank                          ; $7DAA
    ld a, [wPhotoTrainPage]                       ; $7DAD
    ld de, $9800                                  ; $7DB0
    ld b, BANK(PhotoTrain_LoadPageMap)            ; $7DB3
    ld hl, PhotoTrain_LoadPageMap + $1A           ; $7DB5
    call Far_CallKeepA                            ; $7DB8
    ld hl, wLcdcShadow                            ; $7DBB
    res 5, [hl]                                   ; $7DBE
    xor a                                         ; $7DC0
    ld [wScxShadow], a                            ; $7DC1
    pop hl                                        ; $7DC4
    scf                                           ; $7DC5
    ret                                           ; $7DC6



; ================================================================================================================
; ObjScript_02_7DC7_Mode08_ExchangePhotoTrain_State02
; An object script of the photo train (named by the record table at $02:7E32): `ObjCmd_SetFrac` $2D, $63, the
; command at $7DD5 (code here: an object of bank 6 drawn through $015B), `ObjCmd_SetCallback` $7CAC, `ObjCmd_Jump`
; `ObjScript_02_47B8_Mode08_ExchangePhotoTrain_State02`. The bytes after it ($7DD5-$7DEF) are that command and the
; callback at $7DE1. (An object script is a list of words run by `Object_RunAll`: a word with bit 7 clear calls
; that command, bank 2 mapped, with its arguments after it; a word with bit 7 set waits that many frames showing
; the sprite layout of bank $03 in the next word. An object record is the script and the per-frame callback, 4
; bytes, copied by `Object_CreateWithParam`.)
; -- cross-references, generated from the code --
; Calls: Far_Call
; Listed in: ObjScript_02_7E32_Mode0C_RecordBook_State01
; ================================================================================================================
; C: read in the runs by PhotoTrain_PageForwardEnd, Object_RunAll, ObjCmd_SetFrac; first read on the screen
; Mode08_ExchangePhotoTrain_State02 (trace/read_screens_kitty*.npz)
ObjScript_02_7DC7_Mode08_ExchangePhotoTrain_State02::
    dw ObjCmd_SetFrac
    db $2d, $63, $d5, $7d, $16, $1f, $ac, $7c, $1e, $1f, $b8, $47

    push hl                                       ; $7DD5
    ld b, BANK(PhotoTrain_TurnPageForward)        ; $7DD6
    ld hl, PhotoTrain_TurnPageForward + $1F       ; $7DD8
    call Far_Call                                 ; $7DDB
    pop hl                                        ; $7DDE
    scf                                           ; $7DDF
    ret                                           ; $7DE0



; ================================================================================================================
; ObjScript_02_7DC7_Mode08_ExchangePhotoTrain_State02_7DE1
; -- cross-references, generated from the code --
; Calls: Call_000_2205
; Reads: hExchange_ObjFollowD9FD_FFD8, hKittHost_YesNoCursor_FFD2
; Listed in: ObjScript_02_7DF0_Mode08_ExchangePhotoTrain_State05
; ================================================================================================================
ObjScript_02_7DC7_Mode08_ExchangePhotoTrain_State02_7DE1:
    ldh a, [hExchange_ObjFollowD9FD_FFD8]         ; $7DE1
    ld b, a                                       ; $7DE3
    ldh a, [hKittHost_YesNoCursor_FFD2]           ; $7DE4
    cp b                                          ; $7DE6
    jr nz, jr_002_7def                            ; $7DE7

    ld de, ObjScript_02_7DF0_Mode08_ExchangePhotoTrain_State05 + $18 ; $7DE9
    call Call_000_2205                            ; $7DEC

jr_002_7def:
    ret                                           ; $7DEF



; ================================================================================================================
; ObjScript_02_7DF0_Mode08_ExchangePhotoTrain_State05
; Three object scripts of the photo train. + 0 and + $C: `ObjCmd_SetCallback` $7DE1, `ObjCmd_SetSpeed` $FE00
; (left) or $0200 (right), `ObjCmd_Jump` $4790 / $47A4; bank 6 (06:651E / 06:6526) gives one of them by the
; object's x ($50 or more: + $C). The callback at $7DE1 switches to the third, + $18, once x reaches the target in
; `hExchange_ObjFollowD9FD_FFD8`: `Obj_NullCallback`, speed 0, three sprite layouts of bank $03 (16, 12 and 32
; frames) with `ObjCmd_CopyAtLine20` between them ($800 bytes of $C000 to $9000), the command at $7E2B,
; `ObjCmd_End`. (An object script is a list of words run by `Object_RunAll`: a word with bit 7 clear calls that
; command, bank 2 mapped, with its arguments after it; a word with bit 7 set waits that many frames showing the
; sprite layout of bank $03 in the next word. An object record is the script and the per-frame callback, 4 bytes,
; copied by `Object_CreateWithParam`.)
; -- cross-references, generated from the code --
; Writes: wObjResult
; Address taken by: Call_006_6443, ObjScript_02_7DC7_Mode08_ExchangePhotoTrain_State02_7DE1
; ================================================================================================================
; C: read in the runs by Object_RunAll, ObjCmd_CopyAtLine20, PhotoTrain_PageForwardEnd; first read on the screen
; Mode08_ExchangePhotoTrain_State05 (trace/read_screens_kitty*.npz)
ObjScript_02_7DF0_Mode08_ExchangePhotoTrain_State05::
    dw ObjCmd_SetCallback
    dw ObjScript_02_7DC7_Mode08_ExchangePhotoTrain_State02_7DE1
    dw ObjCmd_SetSpeed
    db $00, $fe
    dw ObjCmd_Jump
    dw ObjScript_02_4790_Mode08_ExchangePhotoTrain_State05
    dw ObjCmd_SetCallback
    dw ObjScript_02_7DC7_Mode08_ExchangePhotoTrain_State02_7DE1
    dw ObjCmd_SetSpeed
    db $00, $02
    dw ObjCmd_Jump
    dw ObjScript_02_4790_Mode08_ExchangePhotoTrain_State05 + $14
    dw ObjCmd_SetCallback
    dw Obj_NullCallback
    dw ObjCmd_SetSpeed
    db $00, $00, $10, $80
    dw OamList_03_67EC_Mode08_ExchangePhotoTrain_State05
    db $0c, $80
    dw OamList_03_67EC_Mode08_ExchangePhotoTrain_State05 + $70
    dw ObjCmd_CopyAtLine20
    db $00, $00, $00, $c0, $00, $90, $00, $08, $00, $20, $80
    dw OamList_03_67EC_Mode08_ExchangePhotoTrain_State05 + $E0
    db $2b, $7e, $02, $1f

    ld a, $01                                     ; $7E2B
    ld [wObjResult], a                            ; $7E2D
    scf                                           ; $7E30
    ret                                           ; $7E31



; ================================================================================================================
; ObjScript_02_7E32_Mode0C_RecordBook_State01
; -- cross-references, generated from the code --
; Data: 38 bytes
; Shown on: mode $08 state $01, mode $0C state $00
; Address taken by: Mode08_State01, Mode0C_State00
; ================================================================================================================
; C: read in the runs by ObjCmd_CopyAtLine20, Object_CreateWithParam, Object_RunAll; first read on the screen
; Mode0C_RecordBook_State01 (trace/read_screens_kitty*.npz); kind OAM from the evidence of tools/kitty_layout_kinds.py
ObjScript_02_7E32_Mode0C_RecordBook_State01::
    dw ObjScript_02_7DC7_Mode08_ExchangePhotoTrain_State02
    dw Obj_NullCallback
    dw Obj_ClearD8E0
    dw ObjCmd_CopyAtLine20
    db $10, $00, $10, $71, $30, $90, $10, $00, $25
    dw ObjCmd_CopyAtLine20
    db $10, $00, $20, $71, $30, $90, $10, $00, $25
    dw ObjCmd_Jump
    dw ObjScript_02_7E32_Mode0C_RecordBook_State01 + $6
    dw ObjScript_02_7E32_Mode0C_RecordBook_State01 + $6
    dw Obj_NullCallback
    dw Obj_NullCallback


; ================================================================================================================
; Fade_StepIn
; Adds one step of the three palettes $D88C-$D88E (each pair of bits) to the accumulators $D88F-$D894 and writes
; the result into $D883-$D885 (fade in).
; -- cross-references, generated from the code --
; Takes the address of: wBgpShadow, wFadeLevel, wPaletteTarget
; Listed in: ObjScript_02_7EB2_Mode00_BootAndTitle_State00
; ================================================================================================================
; C: adds one step of the three palettes $D88C-$D88E (each pair of bits) to the accumulators $D88F-$D894 and writes
; the result into $D883-$D885 (fade in); code read
Fade_StepIn::
    ; Three palettes.
    push hl                                       ; $7E58
    ld de, wPaletteTarget                         ; $7E59
    ld hl, wFadeLevel                             ; $7E5C
    ld bc, wBgpShadow                             ; $7E5F
    ld a, $03                                     ; $7E62

    ; Colors 0 and 2 of the palette, one step more.
jr_002_7e64:
    push af                                       ; $7E64
    push bc                                       ; $7E65
    ld a, [de]                                    ; $7E66
    and $33                                       ; $7E67
    add [hl]                                      ; $7E69
    ld [hl+], a                                   ; $7E6A

    ; Colors 1 and 3, the same.
    srl a                                         ; $7E6B
    srl a                                         ; $7E6D
    and $33                                       ; $7E6F
    ld c, a                                       ; $7E71
    ld a, [de]                                    ; $7E72
    and $cc                                       ; $7E73
    srl a                                         ; $7E75
    srl a                                         ; $7E77
    add [hl]                                      ; $7E79
    ld [hl+], a                                   ; $7E7A

    ; Both halves joined: the palette of this frame.
    and $cc                                       ; $7E7B
    or c                                          ; $7E7D
    pop bc                                        ; $7E7E
    ld [bc], a                                    ; $7E7F
    inc bc                                        ; $7E80
    inc de                                        ; $7E81
    pop af                                        ; $7E82
    dec a                                         ; $7E83
    jr nz, jr_002_7e64                            ; $7E84

    pop hl                                        ; $7E86
    scf                                           ; $7E87
    ret                                           ; $7E88



; ================================================================================================================
; Fade_StartIn
; Keys blocked ($D8D4 = 1), the accumulators $D88F-$D894 cleared (the start of a fade in from white).
; -- cross-references, generated from the code --
; Writes: wFadeLevel, wFadeRunning
; Listed in: ObjScript_02_7EB2_Mode00_BootAndTitle_State00
; ================================================================================================================
; C: keys blocked ($D8D4 = 1), the accumulators $D88F-$D894 cleared (the start of a fade in from white); code read
Fade_StartIn::
    ld a, $01                                     ; $7E89
    ld [wFadeRunning], a                          ; $7E8B
    xor a                                         ; $7E8E
    ld [wFadeLevel], a                            ; $7E8F
    ld [wFadeLevel + $1], a                       ; $7E92
    ld [wFadeLevel + $2], a                       ; $7E95
    ld [wFadeLevel + $3], a                       ; $7E98
    ld [wFadeLevel + $4], a                       ; $7E9B
    ld [wFadeLevel + $5], a                       ; $7E9E
    ret                                           ; $7EA1



; ================================================================================================================
; Fade_SetModeFromObject
; The fade object at its end: mode hFF8D = hFFD4 and state hFF8E = hFFD2 (its parameters from $0B16 / $0B22); the
; only way a fade changes the mode.
; -- cross-references, generated from the code --
; Reads: hKittHost_YesNoCursor_FFD2, hStamp_ObjSlideIn_FFD4
; Writes: hMode, hState, wFadeRunning
; Listed in: ObjScript_02_7EB2_Mode00_BootAndTitle_State00
; ================================================================================================================
; C: the fade object at its end: mode hFF8D = hFFD4 and state hFF8E = hFFD2 (its parameters from $0B16 / $0B22); the
; only way a fade changes the mode
Fade_SetModeFromObject::
    push hl                                       ; $7EA2
    xor a                                         ; $7EA3
    ld [wFadeRunning], a                          ; $7EA4
    ldh a, [hKittHost_YesNoCursor_FFD2]           ; $7EA7
    ldh [hState], a                               ; $7EA9
    ldh a, [hStamp_ObjSlideIn_FFD4]               ; $7EAB
    ldh [hMode], a                                ; $7EAD
    pop hl                                        ; $7EAF
    scf                                           ; $7EB0
    ret                                           ; $7EB1



; ================================================================================================================
; ObjScript_02_7EB2_Mode00_BootAndTitle_State00
; -- cross-references, generated from the code --
; Data: 60 bytes
; Shown on: mode $00 state $01, mode $00 state $03, mode $00 state $04, mode $00 state $06, mode $01 state $00,
;     mode $01 state $03 (+ 50 more)
; Address taken by: Fade_GoTo, Fade_GoToC
; ================================================================================================================
; C: read in the runs by Object_RunAll, ObjCmd_Wait, Object_CreateWithParam; first read on the screen
; Mode00_BootAndTitle_State00 (trace/read_screens_kitty*.npz); kind OAM from the evidence of
; tools/kitty_layout_kinds.py
ObjScript_02_7EB2_Mode00_BootAndTitle_State00::
    dw Fade_StepIn
    dw ObjCmd_Wait
    db $04, $00
    dw Fade_StepIn
    dw ObjCmd_Wait
    db $04, $00
    dw Fade_StepIn
    dw ObjCmd_Wait
    db $04, $00
    dw Fade_StepIn
    dw Fade_SetModeFromObject
    dw ObjCmd_End
    dw ObjScript_02_7EB2_Mode00_BootAndTitle_State00
    dw Obj_NullCallback
    dw Fade_StartIn
    dw Fade_StepIn
    dw ObjCmd_Wait
    db $01, $00
    dw Fade_StepIn
    dw ObjCmd_Wait
    db $01, $00
    dw Fade_StepIn
    dw ObjCmd_Wait
    db $01, $00
    dw Fade_StepIn
    dw Fade_SetModeFromObject
    dw ObjCmd_End
    dw ObjScript_02_7EB2_Mode00_BootAndTitle_State00 + $1E
    dw Obj_NullCallback
    dw Fade_StartIn


; ================================================================================================================
; Fade_StepOut
; The same step subtracted (fade out).
; -- cross-references, generated from the code --
; Takes the address of: wBgpShadow, wFadeLevel, wPaletteTarget
; Listed in: Leftover_02_7F97, ObjScript_02_7F75_Mode00_BootAndTitle_State00
; ================================================================================================================
; C: the same step subtracted (fade out); code read
Fade_StepOut::
    ; Three palettes.
    push hl                                       ; $7EEE
    ld de, wPaletteTarget                         ; $7EEF
    ld hl, wFadeLevel                             ; $7EF2
    ld bc, wBgpShadow                             ; $7EF5
    ld a, $03                                     ; $7EF8

    ; Colors 0 and 2 of the palette, one step less.
jr_002_7efa:
    push af                                       ; $7EFA
    push bc                                       ; $7EFB
    ld a, [de]                                    ; $7EFC
    and $33                                       ; $7EFD
    ld c, a                                       ; $7EFF
    ld a, [hl]                                    ; $7F00
    sub c                                         ; $7F01
    ld [hl+], a                                   ; $7F02

    ; Colors 1 and 3, the same.
    srl a                                         ; $7F03
    srl a                                         ; $7F05
    and $33                                       ; $7F07
    ld c, a                                       ; $7F09
    ld a, [de]                                    ; $7F0A
    and $cc                                       ; $7F0B
    srl a                                         ; $7F0D
    srl a                                         ; $7F0F
    ld b, a                                       ; $7F11
    ld a, [hl]                                    ; $7F12
    sub b                                         ; $7F13
    ld [hl+], a                                   ; $7F14

    ; Both halves joined: the palette of this frame.
    and $cc                                       ; $7F15
    or c                                          ; $7F17
    pop bc                                        ; $7F18
    ld [bc], a                                    ; $7F19
    inc bc                                        ; $7F1A
    inc de                                        ; $7F1B
    pop af                                        ; $7F1C
    dec a                                         ; $7F1D
    jr nz, jr_002_7efa                            ; $7F1E

    pop hl                                        ; $7F20
    scf                                           ; $7F21
    ret                                           ; $7F22



; ================================================================================================================
; Fade_StartOut
; Keys blocked ($D8D4 = 1), the accumulators $D88F-$D894 loaded from the palettes $D883-$D885 (the start of a fade
; out).
; -- cross-references, generated from the code --
; Reads: wBgpShadow, wObp0Shadow, wObp1Shadow
; Writes: wFadeLevel, wFadeRunning
; Listed in: ObjScript_02_7F75_Mode00_BootAndTitle_State00
; ================================================================================================================
; C: keys blocked ($D8D4 = 1), the accumulators $D88F-$D894 loaded from the palettes $D883-$D885 (the start of a fade
; out); code read
Fade_StartOut::
    ; The background palette, split in two halves.
    ld a, $01                                     ; $7F23
    ld [wFadeRunning], a                          ; $7F25
    ld a, [wBgpShadow]                            ; $7F28
    and $33                                       ; $7F2B
    sla a                                         ; $7F2D
    sla a                                         ; $7F2F
    ld [wFadeLevel], a                            ; $7F31
    ld a, [wBgpShadow]                            ; $7F34
    and $cc                                       ; $7F37
    ld [wFadeLevel + $1], a                       ; $7F39

    ; The first object palette.
    ld a, [wObp0Shadow]                           ; $7F3C
    and $33                                       ; $7F3F
    sla a                                         ; $7F41
    sla a                                         ; $7F43
    ld [wFadeLevel + $2], a                       ; $7F45
    ld a, [wObp0Shadow]                           ; $7F48
    and $cc                                       ; $7F4B
    ld [wFadeLevel + $3], a                       ; $7F4D

    ; The second object palette.
    ld a, [wObp1Shadow]                           ; $7F50
    and $33                                       ; $7F53
    sla a                                         ; $7F55
    sla a                                         ; $7F57
    ld [wFadeLevel + $4], a                       ; $7F59
    ld a, [wObp1Shadow]                           ; $7F5C
    and $cc                                       ; $7F5F
    ld [wFadeLevel + $5], a                       ; $7F61
    ret                                           ; $7F64



; ================================================================================================================
; Fade_End
; $D8D4 = 0, mode hFF8D = hFFD4 and state hFF8E = hFFD2 of the fade object (script callback).
; -- cross-references, generated from the code --
; Reads: hKittHost_YesNoCursor_FFD2, hStamp_ObjSlideIn_FFD4
; Writes: hMode, hState, wFadeRunning
; Listed in: Leftover_02_7F97, ObjScript_02_7F75_Mode00_BootAndTitle_State00
; ================================================================================================================
; C: $D8D4 = 0, mode hFF8D = hFFD4 and state hFF8E = hFFD2 of the fade object (script callback)
Fade_End::
    push hl                                       ; $7F65
    xor a                                         ; $7F66
    ld [wFadeRunning], a                          ; $7F67
    ldh a, [hKittHost_YesNoCursor_FFD2]           ; $7F6A
    ldh [hState], a                               ; $7F6C
    ldh a, [hStamp_ObjSlideIn_FFD4]               ; $7F6E
    ldh [hMode], a                                ; $7F70
    pop hl                                        ; $7F72
    scf                                           ; $7F73
    ret                                           ; $7F74



; ================================================================================================================
; ObjScript_02_7F75_Mode00_BootAndTitle_State00
; -- cross-references, generated from the code --
; Data: 34 bytes
; Shown on: mode $00 state $02 (Boot: throw away all the save data?), mode $00 state $05 (Boot: copyright notice),
;     mode $00 state $08 (Title screen), mode $01 state $02 (Main menu: Take / View / Play), mode $01 state $05
;     (Option menu: Name / Record book / Exchange), mode $02 state $00 (+ 79 more)
; Address taken by: Fade_GoToB
; ================================================================================================================
; C: read in the runs by Object_RunAll, ObjCmd_Wait, Object_CreateWithParam; first read on the screen
; Mode00_BootAndTitle_State00 (trace/read_screens_kitty*.npz); kind OAM from the evidence of
; tools/kitty_layout_kinds.py
ObjScript_02_7F75_Mode00_BootAndTitle_State00::
    dw Fade_StepOut
    dw ObjCmd_Wait
    db $04, $00
    dw Fade_StepOut
    dw ObjCmd_Wait
    db $04, $00
    dw Fade_StepOut
    dw ObjCmd_Wait
    db $04, $00
    dw Fade_StepOut
    dw ObjCmd_Wait
    db $04, $00
    dw Fade_End
    dw ObjCmd_End
    dw ObjScript_02_7F75_Mode00_BootAndTitle_State00
    dw Obj_NullCallback
    dw Fade_StartOut


; ================================================================================================================
; Leftover_02_7F97
; -- cross-references, generated from the code --
; Data: 34 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: leftover: 34 bytes (02:7F97-7FB8) that no run reads or executes and that no code names
Leftover_02_7F97::
    dw Fade_StepOut
    dw ObjCmd_Wait
    db $01, $00
    dw Fade_StepOut
    dw ObjCmd_Wait
    db $01, $00
    dw Fade_StepOut
    dw ObjCmd_Wait
    db $01, $00
    dw Fade_StepOut
    dw ObjCmd_Wait
    db $01, $00
    dw Fade_End
    dw ObjCmd_End
    dw Leftover_02_7F97
    dw Obj_NullCallback
    db $23, $7f


; ================================================================================================================
; Obj_NullCallback
; Ret: the callback of objects that do nothing each frame.
; -- cross-references, generated from the code --
; Address taken by: Obj_ClearCallback
; Listed in: Leftover_02_62AA, Leftover_02_6E95, Leftover_02_7F97, ObjScript_02_4C4F_Mode02_TakePhotos_State06,
;     ObjScript_02_4DF2_Mode01_MainMenu_State00, ObjScript_02_4E39_Mode01_MainMenu_State03,
;     ObjScript_02_4F99_Album_CursorUpdate, ObjScript_02_5016_Mode11_StrawberryChannel_State00 (+ 58 more)
; ================================================================================================================
; C: ret: the callback of objects that do nothing each frame
Obj_NullCallback::
    ret                                           ; $7FB9



; ================================================================================================================
; ObjScript_02_7FBA_Puzzle15_ObjWaitMove
; -- cross-references, generated from the code --
; Data: 8 bytes
; Shown on: mode $01 state $00, mode $01 state $01, mode $01 state $03, mode $01 state $04, mode $02 state $00,
;     mode $02 state $09 (+ 37 more)
; Address taken by: Obj_End, Obj_EndOnD8E0Bit0, Obj_KeyMaskStep,
;     ObjScript_00_1E44_Mode09_ExchangeCommunicating_State03, Printing_ObjPosDelta_6E33, Printing_ObjWaitAorStart,
;     Printing_ObjWaitAorStart_64BD, Puzzle15_ObjWaitMove (+ 2 more)
; Listed in: ObjScript_02_4DB7_Mode01_MainMenu_State02, ObjScript_02_5691_Mode10_ScratchCard_State03,
;     ObjScript_02_6C3E_Mode05_StampWindow_State06
; ================================================================================================================
; C: named by the code of Puzzle15_ObjWaitMove, Scratch_ObjCountdown (02:50A5 02:568B); read in the runs by
; Object_RunAll; first read on the screen Mode01_MainMenu_State02 (trace/read_screens_kitty*.npz); kind OAM from the
; evidence of tools/kitty_layout_kinds.py
ObjScript_02_7FBA_Puzzle15_ObjWaitMove::
    db $08, $80, $00, $00
    dw ObjCmd_Halt
    dw ObjCmd_End


; ================================================================================================================
; Objects_ClearAll
; 00:20D4, then the 16 object slots at $DAEE cleared (23 bytes each); called by every screen set-up.
; -- cross-references, generated from the code --
; Calls: Objects_Freeze, Objects_Unfreeze
; Takes the address of: wObject_CreateWithParam_DAEE
; Address taken by: Exchange_InitScreen, KittHost_InitScreen, Mode00_State00, Mode00_State01, Mode00_State04,
;     Mode00_State06, Mode01_State00, Mode01_State01 (+ 62 more)
; ================================================================================================================
; C: 00:20D4, then the 16 object slots at $DAEE cleared (23 bytes each); called by every screen set-up
Objects_ClearAll::
    call Objects_Freeze                           ; $7FC2
    ld hl, wObject_CreateWithParam_DAEE           ; $7FC5
    ld b, $10                                     ; $7FC8
    xor a                                         ; $7FCA
    ld de, $0015                                  ; $7FCB

jr_002_7fce:
    ld [hl+], a                                   ; $7FCE
    ld [hl+], a                                   ; $7FCF
    add hl, de                                    ; $7FD0
    dec b                                         ; $7FD1
    jr nz, jr_002_7fce                            ; $7FD2

    call Objects_Unfreeze                         ; $7FD4
    jp Far_Return                                 ; $7FD7


    ; padding
    ds $26, $00
