; Pocket Camera (Japan) (Rev A), bank $03. Written by tools/make_source.py from roms/jp_rev_a/pocketcamera_jp.sym and the tables of
; roms/jp_rev_a/disasm/ (mgbdis + tools/sym_fix.py). The comment of a label is its tag (C / I / ?) and note; `; $XXXX` is the ROM address.


SECTION "ROM Bank $003", ROMX[$4000], BANK[$3]


; ================================================================================================================
; Mode12_AnimationEditor
; Mode $12, the animation editor (EDIT > ANIMATION): a list of 47 entries, each a photo number shown for a time,
; with a speed, loop ranges, a border, the tools LOOP / SORT / PACK / TEST / CLEAR and the SAVE / exit / CLEAR /
; SORT dialogs. Dispatches on `wState`.
; -- cross-references, generated from the code --
; Reads: wState
; Listed in: Mode_Table
; ================================================================================================================
; C: slide-show / animation editor (47-entry list)
Mode12_AnimationEditor::
    ld a, [wState]                                ; $4000
    rst Rst18_JumpTable                           ; $4003


; ================================================================================================================
; Mode12_StateTable
; -- cross-references, generated from the code --
; Data: 70 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: 35 states, rst $18 table of mode $12
Mode12_StateTable::
    dw Mode12_State00_Init
    dw Mode12_State01_Browse
    dw Mode12_State02_EditEntry
    dw Mode12_State03_EditSpeed
    dw Mode12_State04_ToggleLoop
    dw Mode12_State05_Exit
    dw Mode12_State06_ToolsOpen
    dw Mode12_State07_ToolsSlideIn
    dw Mode12_State08_ToolsMenu
    dw Mode12_State09_RangeBrowse
    dw Mode12_State0A_RangeAnim
    dw Mode12_State0B_RangeSelect
    dw Mode12_State0C_LoopCount
    dw Mode12_State0D_LoopApply
    dw Mode12_State0E_LoopClear
    dw Mode12_State0F_ClearAll
    dw Mode12_State10_Pack
    dw Mode12_State11_TestStart
    dw Mode12_State12_TestRun
    dw Mode12_State13_TestEnd
    dw Mode12_State14_SaveDialogOpen
    dw Mode12_State15_SaveDialogWait
    dw Mode12_State16_SaveDialogClose
    dw Mode12_State17_ExitDialogOpen
    dw Mode12_State18_ExitDialogWait
    dw Mode12_State19_ExitDialogClose
    dw Mode12_State1A_ClearDialogOpen
    dw Mode12_State1B_ClearDialogWait
    dw Mode12_State1C_ClearDialogClose
    dw Mode12_State1D_SortDialogOpen
    dw Mode12_State1E_SortDialogWait
    dw Mode12_State1F_SortDialogClose
    dw Mode12_State20_BorderRow
    dw Mode12_State21_FarBorderPicker
    dw Mode12_State22_BorderPickerReturn


; ================================================================================================================
; Mode12_State00_Init
; Animation editor state 0: loads the editor graphics, the saved list and the timing markers.
; -- cross-references, generated from the code --
; Calls: AnimEd_DrawTimingMarkers, AnimEd_InitEditor, AnimEd_LoadEntryThumb, AnimEd_ShowBorderDigits,
;     AnimEd_ShowEntryIndex, AnimEd_ShowEntryValue, AnimEd_ShowSpeed, AnimEd_StartDecorations (+ 3 more)
; Writes: hFarcallAArg, hLcdcShadow, hScxShadow, hScyShadow, hWxShadow, hWyShadow, wDirtyFlag, wPaletteTarget
; Listed in: Mode12_StateTable
; ================================================================================================================
; C: loads the editor graphics
Mode12_State00_Init::
    ; Display and palettes.
    ld a, LCDCF_WIN9C00 | LCDCF_WINON | LCDCF_OBJON | LCDCF_BGON ; $404A
    ldh [hLcdcShadow], a                          ; $404C
    ld a, DMGPAL_0123_NORMAL                      ; $404E
    ld [wPaletteTarget], a                        ; $4050
    ld [wPaletteTarget + $1], a                   ; $4053
    ld a, $d2                                     ; $4056
    ld [wPaletteTarget + $2], a                   ; $4058
    xor a                                         ; $405B

    ; Scroll, window place, and the editor's graphics.
    ldh [hScxShadow], a                           ; $405C
    ld a, $10                                     ; $405E
    ldh [hScyShadow], a                           ; $4060
    ld a, $95                                     ; $4062
    ldh [hWyShadow], a                            ; $4064
    ld a, $07                                     ; $4066
    ldh [hWxShadow], a                            ; $4068
    farcopy Mem_CopyFromBank, Gfx_0C_4000_Mode12_State00_Init, $8000, $1800 ; $406A

    ; The map, the music, and the saved list with its entries turned into photo numbers.
    farcopy Mem_CopyFromBank, Map_22_6B40_Mode12_State00_Init, $9800, $0400 ; $4078
    screen_on                                     ; $4086
    play_music MUSIC_ANIMATION_EDITOR             ; $408F
    ldh [hFarcallAArg], a                         ; $4096
    farcall Settings_LoadAnimTranslated_Far       ; $4098
    xor a                                         ; $40A0
    ld [wDirtyFlag], a                            ; $40A1
    call AnimEd_InitEditor                        ; $40A4

    ; Every field drawn once, then fade in.
    call AnimEd_LoadEntryThumb                    ; $40A7
    call AnimEd_ShowBorderDigits                  ; $40AA
    call AnimEd_ShowEntryValue                    ; $40AD
    call AnimEd_ShowEntryIndex                    ; $40B0
    call AnimEd_ShowSpeed                         ; $40B3
    call Pal_FadeIn                               ; $40B6
    call AnimEd_StartDecorations                  ; $40B9
    call AnimEd_DrawTimingMarkers                 ; $40BC
    next_state                                    ; $40BF
    ret                                           ; $40C3



; ================================================================================================================
; Mode12_State01_Browse
; Animation editor state 1, the cursor on the grid of 47 entries (three rows of 16 cells, entry n in cell n + 1,
; so the first cell of the top row is not an entry): the D-pad moves it (`AnimEd_MoveEntryCursor`; Up from the top
; row goes to the speed field, state 3; Left of entry 0 or Right of entry 46 to the loop flag, state 4). A held: a
; never-set entry ($FE) becomes blank ($FF) and the value edit starts (bit 7 of `wCurEntryIndex`, state 2). B: the
; exit, through the save dialog when something changed; Select: the tools menu (state 6).
; -- cross-references, generated from the code --
; Calls: AnimEd_ClearSparks, AnimEd_DrawEntryCursor, AnimEd_DrawHandSprite, AnimEd_LoadEntryThumb,
;     AnimEd_MoveEntryCursor, AnimEd_PreviewTick, AnimEd_ShowEntryValue, AnimEd_UpdateSparks (+ 1 more)
; Reads: hKeysHeld, hKeysNew, wCurEntryIndex, wDirtyFlag
; Writes: wCurEntryValue, wEditorRangeMode
; Takes the address of: wAnimList, wCurEntryIndex
; Listed in: Mode12_StateTable
; ================================================================================================================
; C: entry cursor: D-pad moves
Mode12_State01_Browse::
    xor a                                         ; $40C4
    ld [wEditorRangeMode], a                      ; $40C5
    call AnimEd_PreviewTick                       ; $40C8
    call AnimEd_MoveEntryCursor                   ; $40CB
    jr nc, jr_003_4100                            ; $40CE

    push af                                       ; $40D0
    call AnimEd_DrawEntryCursor                   ; $40D1
    pop af                                        ; $40D4
    and a                                         ; $40D5
    jr nz, jr_003_40fa                            ; $40D6

    farcopy Vram_CopyFromBank, Gfx_0C_5DA0_Mode12_State01_Browse, $88c0, $0060 ; $40D8
    farcopy Vram_CopyFromBank, Gfx_0C_5D70_Mode12_State01_Browse, $8950, $0030 ; $40E6
    set_state STATE_12_EDIT_SPEED                 ; $40F4
    ret                                           ; $40F9


jr_003_40fa:
    set_state STATE_12_TOGGLE_LOOP                ; $40FA
    ret                                           ; $40FF


    ; Inside the grid: the cursor, the hand, the sparks, then the keys.
jr_003_4100:
    call AnimEd_DrawEntryCursor                   ; $4100
    call AnimEd_DrawHandSprite                    ; $4103
    call AnimEd_UpdateSparks                      ; $4106
    ldh a, [hKeysHeld]                            ; $4109
    bit PADB_A, a                                 ; $410B
    jr z, jr_003_4135                             ; $410D

    ld a, [wCurEntryIndex]                        ; $410F
    ld c, a                                       ; $4112
    ld b, $00                                     ; $4113
    ld hl, wAnimList                              ; $4115
    add hl, bc                                    ; $4118
    ld a, [hl]                                    ; $4119
    cp $fe                                        ; $411A
    jr nz, jr_003_412a                            ; $411C

    ld a, $ff                                     ; $411E
    ld [hl], a                                    ; $4120
    ld [wCurEntryValue], a                        ; $4121
    call AnimEd_LoadEntryThumb                    ; $4124
    call AnimEd_ShowEntryValue                    ; $4127

jr_003_412a:
    ld hl, wCurEntryIndex                         ; $412A
    set 7, [hl]                                   ; $412D
    set_state STATE_12_EDIT_ENTRY                 ; $412F
    ret                                           ; $4134


    ; B: leave (the save dialog if changed); Select: the tools.
jr_003_4135:
    ldh a, [hKeysNew]                             ; $4135
    bit PADB_B, a                                 ; $4137
    jr z, jr_003_4150                             ; $4139

    call AnimEd_ClearSparks                       ; $413B
    ld a, [wDirtyFlag]                            ; $413E
    and a                                         ; $4141
    jr nz, jr_003_414a                            ; $4142

    set_state STATE_12_EXIT                       ; $4144
    ret                                           ; $4149


jr_003_414a:
    set_state STATE_12_SAVE_DIALOG_OPEN           ; $414A
    ret                                           ; $414F


jr_003_4150:
    bit 2, a                                      ; $4150
    ret z                                         ; $4152

    call AnimEd_ClearSparks                       ; $4153
    set_state STATE_12_TOOLS_OPEN                 ; $4156
    ret                                           ; $415B



; ================================================================================================================
; Mode12_State02_EditEntry
; Animation editor state 2, A held on an entry: Left / Right step its value, Up switches to the stock pictures and
; Down back to the photos (`AnimEd_ChangeEntryValue`). When A is released: the entry's grid cell gets the photo
; mark ($85) or the blank mark ($7E) at `$99C2` + 64 x row + column of its cell (index + 1; the rows are two tile
; rows apart), a spark, the value and index shown again; back to state 1, the animation marked changed. (The name
; tells only the end of the state.)
; -- cross-references, generated from the code --
; Calls: AnimEd_ChangeEntryValue, AnimEd_DrawEntryCursor, AnimEd_DrawHandSprite, AnimEd_PreviewTick,
;     AnimEd_ShowEntryIndex, AnimEd_ShowEntryValue, AnimEd_SpawnSpark, AnimEd_UpdateSparks (+ 1 more)
; Reads: hKeysHeld
; Takes the address of: wAnimList, wCurEntryIndex, wDirtyFlag
; Listed in: Mode12_StateTable
; ================================================================================================================
; C: A released: commits the entry value to the grid
Mode12_State02_EditEntry::
    ; While A is held: the preview, Left / Right / Up / Down on the value, the cursors.
    call AnimEd_PreviewTick                       ; $415C
    call AnimEd_ChangeEntryValue                  ; $415F
    call AnimEd_DrawEntryCursor                   ; $4162
    call AnimEd_DrawHandSprite                    ; $4165
    call AnimEd_UpdateSparks                      ; $4168
    ldh a, [hKeysHeld]                            ; $416B
    bit PADB_A, a                                 ; $416D
    ret nz                                        ; $416F

    ; A released: the grid cell gets the photo mark $85 or the blank mark $7E.
    ld hl, wCurEntryIndex                         ; $4170
    res 7, [hl]                                   ; $4173
    ld a, [hl]                                    ; $4175
    ld c, a                                       ; $4176
    ld b, $00                                     ; $4177
    ld hl, wAnimList                              ; $4179
    add hl, bc                                    ; $417C
    ld a, [hl]                                    ; $417D
    cp $fe                                        ; $417E
    jr nc, jr_003_4186                            ; $4180

    ld a, $85                                     ; $4182
    jr jr_003_4188                                ; $4184

jr_003_4186:
    ld a, $7e                                     ; $4186

jr_003_4188:
    push af                                       ; $4188
    inc c                                         ; $4189
    ld a, c                                       ; $418A
    and $30                                       ; $418B
    sla a                                         ; $418D
    sla a                                         ; $418F
    ld e, a                                       ; $4191
    ld a, c                                       ; $4192
    and $0f                                       ; $4193
    add e                                         ; $4195
    ld e, a                                       ; $4196
    ld d, $00                                     ; $4197

    ; The cell at $99C2 + 64 x row + column of entry index + 1.
    ld hl, $99c2                                  ; $4199
    add hl, de                                    ; $419C
    pop af                                        ; $419D
    call Vram_WriteByteSafe                       ; $419E

    ; A spark, the value and index shown, back to browsing; the settings marked changed.
    call AnimEd_SpawnSpark                        ; $41A1
    call AnimEd_ShowEntryValue                    ; $41A4
    call AnimEd_ShowEntryIndex                    ; $41A7
    set_state STATE_12_BROWSE                     ; $41AA
    ld hl, wDirtyFlag                             ; $41AF
    set 0, [hl]                                   ; $41B2
    ret                                           ; $41B4



; ================================================================================================================
; Mode12_State03_EditSpeed
; Animation editor state 3, the cursor on the speed field: A held with Up / Down (with repeat) lowers or raises
; `wAnimSpeed`, 0-99 wrapping (frames per photo = speed + 1, `Mode13_State04_PlayRun`); Down (A up) back to the
; grid (state 1, or 9 in the range mode); Up to the border field (state $20); Select: the tools; B: the exit.
; -- cross-references, generated from the code --
; Calls: AnimEd_ClearSparks, AnimEd_DrawEntryCursor, AnimEd_DrawSpeedHand, AnimEd_ShowSpeed, AnimEd_UpdateSparks,
;     Vram_CopyFromBank
; Reads: hKeysHeld, hKeysNew, hKeysNewRepeat, wAnimSpeed, wDirtyFlag, wEditorRangeMode
; Writes: wAnimSpeed, wSpriteAnimFrame, wSpriteAnimTick
; Takes the address of: wDirtyFlag
; Listed in: Mode12_StateTable
; ================================================================================================================
; C: A held: Up / Down changes the animation speed
Mode12_State03_EditSpeed::
    call AnimEd_DrawEntryCursor                   ; $41B5
    call AnimEd_UpdateSparks                      ; $41B8
    call AnimEd_DrawSpeedHand                     ; $41BB
    ldh a, [hKeysHeld]                            ; $41BE
    bit PADB_A, a                                 ; $41C0
    jr z, jr_003_41f5                             ; $41C2

    ld a, $02                                     ; $41C4
    ld [wSpriteAnimFrame + $4], a                 ; $41C6
    xor a                                         ; $41C9
    ld [wSpriteAnimTick + $4], a                  ; $41CA
    ldh a, [hKeysNewRepeat]                       ; $41CD
    ld b, a                                       ; $41CF
    ld a, [wAnimSpeed]                            ; $41D0
    bit 6, b                                      ; $41D3
    jr z, jr_003_41e0                             ; $41D5

    dec a                                         ; $41D7
    cp $ff                                        ; $41D8
    jr nz, jr_003_41e9                            ; $41DA

    ld a, $63                                     ; $41DC
    jr jr_003_41e9                                ; $41DE

jr_003_41e0:
    bit 7, b                                      ; $41E0
    ret z                                         ; $41E2

    inc a                                         ; $41E3
    cp $64                                        ; $41E4
    jr nz, jr_003_41e9                            ; $41E6

    xor a                                         ; $41E8

jr_003_41e9:
    ld [wAnimSpeed], a                            ; $41E9
    call AnimEd_ShowSpeed                         ; $41EC
    ld hl, wDirtyFlag                             ; $41EF
    set 0, [hl]                                   ; $41F2
    ret                                           ; $41F4


    ; A not held: the moves out of the field.
jr_003_41f5:
    ldh a, [hKeysNew]                             ; $41F5
    bit PADB_DOWN, a                              ; $41F7
    jr z, jr_003_421b                             ; $41F9

    farcopy Vram_CopyFromBank, Gfx_0C_48C0_Mode12_State0F_ClearAll, $88c0, $00c0 ; $41FB
    ld a, [wEditorRangeMode]                      ; $4209
    and a                                         ; $420C
    jr nz, jr_003_4215                            ; $420D

    set_state STATE_12_BROWSE                     ; $420F
    ret                                           ; $4214


jr_003_4215:
    set_state STATE_12_RANGE_BROWSE               ; $4215
    ret                                           ; $421A


jr_003_421b:
    bit 2, a                                      ; $421B
    jr z, jr_003_4228                             ; $421D

    call AnimEd_ClearSparks                       ; $421F
    set_state STATE_12_TOOLS_OPEN                 ; $4222
    ret                                           ; $4227


jr_003_4228:
    bit 6, a                                      ; $4228
    jr z, jr_003_424e                             ; $422A

    farcopy Vram_CopyFromBank, Gfx_0C_4950_Mode12_State03_EditSpeed, $8950, $0030 ; $422C
    farcopy Vram_CopyFromBank, Gfx_0C_5D40_Mode12_State22_BorderPickerReturn, $8920, $0030 ; $423A
    set_state STATE_12_BORDER_ROW                 ; $4248
    ret                                           ; $424D


jr_003_424e:
    bit 1, a                                      ; $424E
    ret z                                         ; $4250

    call AnimEd_ClearSparks                       ; $4251
    ld a, [wDirtyFlag]                            ; $4254
    and a                                         ; $4257
    jr nz, jr_003_4260                            ; $4258

    set_state STATE_12_EXIT                       ; $425A
    ret                                           ; $425F


jr_003_4260:
    set_state STATE_12_SAVE_DIALOG_OPEN           ; $4260
    ret                                           ; $4265



; ================================================================================================================
; AnimEd_DrawSpeedHand
; Animation editor (mode $12): Animated hand sprite beside the speed digits.
; -- cross-references, generated from the code --
; Called by: Mode12_State03_EditSpeed
; Calls: Oam_AddMeta_B01_4000
; Reads: wSpriteAnimFrame, wSpriteAnimTick
; Writes: wSpriteAnimFrame, wSpriteAnimTick
; ================================================================================================================
; C: animated hand sprite beside the speed digits. L3 pass: executed in BGB in 9 replay(s) of the organic corpus,
; modes 12 (roms/jp_rev_a/experiments/l3_names/)
AnimEd_DrawSpeedHand::
    ; The meta-sprite of the current frame; $FF draws nothing.
    ld a, [wSpriteAnimFrame + $4]                 ; $4266
    sla a                                         ; $4269
    ld e, a                                       ; $426B
    ld d, $00                                     ; $426C
    ld hl, AnimEd_DrawSpeedHand_Gfx429D           ; $426E
    add hl, de                                    ; $4271
    ld a, [hl+]                                   ; $4272
    ld bc, $9448                                  ; $4273
    push hl                                       ; $4276
    cp $ff                                        ; $4277
    jr z, jr_003_427e                             ; $4279

    call Oam_AddMeta_B01_4000                     ; $427B

    ; The frame's duration (second byte) is over: next of 3 frames.
jr_003_427e:
    pop hl                                        ; $427E
    ld a, [wSpriteAnimTick + $4]                  ; $427F
    cp [hl]                                       ; $4282
    jr nz, jr_003_4295                            ; $4283

    ld a, [wSpriteAnimFrame + $4]                 ; $4285
    inc a                                         ; $4288
    cp $03                                        ; $4289
    jr c, jr_003_428e                             ; $428B

    xor a                                         ; $428D

jr_003_428e:
    ld [wSpriteAnimFrame + $4], a                 ; $428E
    xor a                                         ; $4291
    ld [wSpriteAnimTick + $4], a                  ; $4292

    ; One more tick.
jr_003_4295:
    ld a, [wSpriteAnimTick + $4]                  ; $4295
    inc a                                         ; $4298
    ld [wSpriteAnimTick + $4], a                  ; $4299
    ret                                           ; $429C



; ================================================================================================================
; AnimEd_DrawSpeedHand_Gfx429D
; -- cross-references, generated from the code --
; Data: 8 bytes
; Shown on: mode $12 state $03 (Slide-show / animation editor - edit speed)
; Address taken by: AnimEd_DrawSpeedHand
; ================================================================================================================
; C: auto: 8 bytes, tile data; referenced by AnimEd_DrawSpeedHand. L3 pass: read in BGB in 9 replay(s) of the organic
; corpus, modes 12 (roms/jp_rev_a/experiments/l3_names/)
AnimEd_DrawSpeedHand_Gfx429D::
    db $6e, $04, $6f, $04, $70, $07, $ff, $0a


; ================================================================================================================
; Mode12_State04_ToggleLoop
; Animation editor state 4, the cursor on the loop-at-end flag: A toggles `wAnimLoopFlag` when released (the
; animation marked changed); Left goes to entry 46, Right to entry 0 (state 1, or 9 in the range mode); Select:
; the tools; B: the exit, or the save dialog when the animation was changed.
; -- cross-references, generated from the code --
; Calls: AnimEd_ClearSparks, AnimEd_DrawEntryCursor, AnimEd_DrawLoopHand, AnimEd_LoadEntryThumb,
;     AnimEd_ShowEntryIndex, AnimEd_ShowEntryValue, AnimEd_ShowLoopFlag, AnimEd_UpdateSparks (+ 2 more)
; Reads: hKeysHeld, hKeysNew, hKeysNewRepeat, wAnimLoopFlag, wDirtyFlag, wEditorRangeMode
; Writes: wAnimLoopFlag, wCurEntryValue, wSpriteAnimFrame, wSpriteAnimTick
; Takes the address of: wAnimList, wCurEntryIndex, wDirtyFlag
; Listed in: Mode12_StateTable
; ================================================================================================================
; C: toggles the loop-at-end flag
Mode12_State04_ToggleLoop::
    call AnimEd_DrawEntryCursor                   ; $42A5
    call AnimEd_UpdateSparks                      ; $42A8

    ; A: the pressed flag's tiles until A is released; then the flag toggled and shown, its animation, the animation
    ; marked changed.
    ldh a, [hKeysNew]                             ; $42AB
    bit PADB_A, a                                 ; $42AD
    jr z, jr_003_42fc                             ; $42AF

    call Oam_HideUnused                           ; $42B1
    ld a, [wAnimLoopFlag]                         ; $42B4
    and a                                         ; $42B7
    jr nz, jr_003_42ca                            ; $42B8

    farcopy Vram_CopyFromBank, Gfx_0C_5FE0_Mode12_State04_ToggleLoop, $97c0, $0020 ; $42BA
    jr jr_003_42d8                                ; $42C8

jr_003_42ca:
    farcopy Vram_CopyFromBank, Gfx_0C_6000_Mode12_State04_ToggleLoop, $97c0, $0020 ; $42CA

jr_003_42d8:
    rst Rst08_WaitVBlank                          ; $42D8
    ldh a, [hKeysHeld]                            ; $42D9
    bit PADB_A, a                                 ; $42DB
    jr nz, jr_003_42d8                            ; $42DD

    call AnimEd_DrawEntryCursor                   ; $42DF
    ld a, [wAnimLoopFlag]                         ; $42E2
    xor $ff                                       ; $42E5
    ld [wAnimLoopFlag], a                         ; $42E7
    call AnimEd_ShowLoopFlag                      ; $42EA
    ld a, $03                                     ; $42ED
    ld [wSpriteAnimFrame + $5], a                 ; $42EF
    xor a                                         ; $42F2
    ld [wSpriteAnimTick + $5], a                  ; $42F3
    ld hl, wDirtyFlag                             ; $42F6
    set 0, [hl]                                   ; $42F9
    ret                                           ; $42FB


    ; The hand on the flag; Left: entry 46, Right: entry 0, with its thumbnail, value and number; state 1, or 9 in the
    ; range mode.
jr_003_42fc:
    call AnimEd_DrawLoopHand                      ; $42FC
    ldh a, [hKeysNewRepeat]                       ; $42FF
    bit PADB_LEFT, a                              ; $4301
    jr z, jr_003_4309                             ; $4303

    ld a, $2e                                     ; $4305
    jr jr_003_430e                                ; $4307

jr_003_4309:
    bit 4, a                                      ; $4309
    jr z, jr_003_4338                             ; $430B

    xor a                                         ; $430D

jr_003_430e:
    ld hl, wCurEntryIndex                         ; $430E
    ld [hl], a                                    ; $4311
    ld c, a                                       ; $4312
    ld b, $00                                     ; $4313
    ld hl, wAnimList                              ; $4315
    add hl, bc                                    ; $4318
    ld a, [hl]                                    ; $4319
    ld [wCurEntryValue], a                        ; $431A
    call AnimEd_LoadEntryThumb                    ; $431D
    call AnimEd_ShowEntryValue                    ; $4320
    call AnimEd_ShowEntryIndex                    ; $4323
    ld a, [wEditorRangeMode]                      ; $4326
    and a                                         ; $4329
    jr nz, jr_003_4332                            ; $432A

    set_state STATE_12_BROWSE                     ; $432C
    ret                                           ; $4331


jr_003_4332:
    set_state STATE_12_RANGE_BROWSE               ; $4332
    ret                                           ; $4337


    ; Select: the tools.
jr_003_4338:
    bit 2, a                                      ; $4338
    jr z, jr_003_4345                             ; $433A

    call AnimEd_ClearSparks                       ; $433C
    set_state STATE_12_TOOLS_OPEN                 ; $433F
    ret                                           ; $4344


    ; B: the exit, or the save dialog when the animation was changed.
jr_003_4345:
    bit 1, a                                      ; $4345
    ret z                                         ; $4347

    call AnimEd_ClearSparks                       ; $4348
    ld a, [wDirtyFlag]                            ; $434B
    and a                                         ; $434E
    jr nz, jr_003_4357                            ; $434F

    set_state STATE_12_EXIT                       ; $4351
    ret                                           ; $4356


jr_003_4357:
    set_state STATE_12_SAVE_DIALOG_OPEN           ; $4357
    ret                                           ; $435C



; ================================================================================================================
; AnimEd_DrawLoopHand
; Animation editor (mode $12): Animated hand sprite beside the loop indicator.
; -- cross-references, generated from the code --
; Called by: Mode12_State04_ToggleLoop
; Calls: Oam_AddMeta_B01_4000
; Reads: wSpriteAnimFrame, wSpriteAnimTick
; Writes: wSpriteAnimFrame, wSpriteAnimTick
; ================================================================================================================
; C: animated hand sprite beside the loop indicator. L3 pass: executed in BGB in 4 replay(s) of the organic corpus,
; modes 12 (roms/jp_rev_a/experiments/l3_names/)
AnimEd_DrawLoopHand::
    ; The meta-sprite of the current frame; $FF draws nothing.
    ld a, [wSpriteAnimFrame + $5]                 ; $435D
    sla a                                         ; $4360
    ld e, a                                       ; $4362
    ld d, $00                                     ; $4363
    ld hl, AnimEd_DrawLoopHand_Map4394            ; $4365
    add hl, de                                    ; $4368
    ld a, [hl+]                                   ; $4369
    ld bc, $9a84                                  ; $436A
    push hl                                       ; $436D
    cp $ff                                        ; $436E
    jr z, jr_003_4375                             ; $4370

    call Oam_AddMeta_B01_4000                     ; $4372

    ; The frame's duration (second byte) is over: next of 3 frames.
jr_003_4375:
    pop hl                                        ; $4375
    ld a, [wSpriteAnimTick + $5]                  ; $4376
    cp [hl]                                       ; $4379
    jr nz, jr_003_438c                            ; $437A

    ld a, [wSpriteAnimFrame + $5]                 ; $437C
    inc a                                         ; $437F
    cp $03                                        ; $4380
    jr c, jr_003_4385                             ; $4382

    xor a                                         ; $4384

jr_003_4385:
    ld [wSpriteAnimFrame + $5], a                 ; $4385
    xor a                                         ; $4388
    ld [wSpriteAnimTick + $5], a                  ; $4389

    ; One more tick.
jr_003_438c:
    ld a, [wSpriteAnimTick + $5]                  ; $438C
    inc a                                         ; $438F
    ld [wSpriteAnimTick + $5], a                  ; $4390
    ret                                           ; $4393



; ================================================================================================================
; AnimEd_DrawLoopHand_Map4394
; -- cross-references, generated from the code --
; Data: 8 bytes
; Shown on: mode $12 state $04 (Slide-show / animation editor - toggle loop)
; Address taken by: AnimEd_DrawLoopHand
; ================================================================================================================
; C: auto: 8 bytes, tile map; referenced by AnimEd_DrawLoopHand. L3 pass: read in BGB in 4 replay(s) of the organic
; corpus, modes 12 (roms/jp_rev_a/experiments/l3_names/)
AnimEd_DrawLoopHand_Map4394::
    db $71, $04, $72, $04, $73, $07, $ff, $0a


; ================================================================================================================
; Mode12_State05_Exit
; Animation editor state 5: the exit transition, LCD off, back to the EDIT menu (mode $05): both branches of the
; test of A lead there, so it has no effect.
; -- cross-references, generated from the code --
; Calls: AnimEd_StartExitTransition, Lcd_Off
; Reads: wAbResult
; Writes: wMode
; Listed in: Mode12_StateTable
; ================================================================================================================
; C: fades out and returns to the edit menu (mode 05)
Mode12_State05_Exit::
    ; The same mode and state on both sides of the test.
    call AnimEd_StartExitTransition               ; $439C
    call Lcd_Off                                  ; $439F
    ld a, [wAbResult]                             ; $43A2
    bit 0, a                                      ; $43A5
    jr z, jr_003_43b4                             ; $43A7

    ld a, MODE_EDIT_MENU                          ; $43A9
    ld [wMode], a                                 ; $43AB
    set_state STATE_05_INIT                       ; $43AE
    ret                                           ; $43B3


jr_003_43b4:
    ld a, MODE_EDIT_MENU                          ; $43B4
    ld [wMode], a                                 ; $43B6
    set_state STATE_05_INIT                       ; $43B9
    ret                                           ; $43BE



; ================================================================================================================
; Mode12_State06_ToolsOpen
; Animation editor state 6: loads the tools window.
; -- cross-references, generated from the code --
; Calls: Vram_CopyFromBank
; Listed in: Mode12_StateTable
; ================================================================================================================
; C: loads the tools window graphics
Mode12_State06_ToolsOpen::
    play_sfx1 SFX1_KEY_SELECT                     ; $43BF
    farcopy Vram_CopyFromBank, Map_22_6DE0_Mode12_State06_ToolsOpen, $9840, $0040 ; $43C6
    next_state                                    ; $43D4
    ret                                           ; $43D8



; ================================================================================================================
; Mode12_State07_ToolsSlideIn
; Animation editor state 7: slides the tools window in.
; -- cross-references, generated from the code --
; Calls: Oam_ClearShadow, Vram_CopyFromBank
; Reads: hScyShadow
; Writes: hScyShadow, wSpriteAnimFrame
; Listed in: Mode12_StateTable
; ================================================================================================================
; C: slides the tools window in
Mode12_State07_ToolsSlideIn::
    ; The labels of the tools, then 16 steps of the vertical scroll, one a frame.
    farcopy Vram_CopyFromBank, Gfx_0C_4D50_Mode12_State07_ToolsSlideIn, $8d50, $0280 ; $43D9
    call Oam_ClearShadow                          ; $43E7
    ld a, $75                                     ; $43EA
    ld [wSpriteAnimFrame + $6], a                 ; $43EC
    ld hl, Slide_ScyDeltaTbl                      ; $43EF
    ld b, $10                                     ; $43F2

    ; One step.
jr_003_43f4:
    push bc                                       ; $43F4
    push hl                                       ; $43F5
    ldh a, [hScyShadow]                           ; $43F6
    add [hl]                                      ; $43F8
    ldh [hScyShadow], a                           ; $43F9
    rst Rst08_WaitVBlank                          ; $43FB
    pop hl                                        ; $43FC
    pop bc                                        ; $43FD
    inc hl                                        ; $43FE
    dec b                                         ; $43FF
    jr nz, jr_003_43f4                            ; $4400

    next_state                                    ; $4402
    ret                                           ; $4406



; ================================================================================================================
; Mode12_State08_ToolsMenu
; Animation editor state 8, the tools menu: Left / Right pick one of five tools (`wEditorMenuOption`); A: its
; press frame, 25 frames, then the menu scrolls away and `AnimEd_ToolsStateTbl` gives the next state ($09 range /
; loop, $1D sort dialog, $10 pack, $11 test, $1A clear dialog); B or Down scroll it away back to the grid (state
; 1).
; -- cross-references, generated from the code --
; Calls: AnimEd_LoadMenuTiles, AnimEd_ToolsMenuCursor, AnimEd_ToolsMenuMove, Oam_ClearShadow, Oam_HideUnused,
;     Snd_Sfx1, Vram_CopyFromBank, Wait_Frames
; Reads: hKeysNew, hScyShadow, wEditorMenuOption
; Writes: hScyShadow, wSpriteAnimFrame, wSpriteAnimTick, wState
; Listed in: Mode12_StateTable
; ================================================================================================================
; C: LOOP / SORT / PACK / TEST / CLEAR tool menu: choice goes through the table at 449D
Mode12_State08_ToolsMenu::
    call AnimEd_ToolsMenuMove                     ; $4407
    call AnimEd_ToolsMenuCursor                   ; $440A

    ; A, B or Down, each with its sound.
    ldh a, [hKeysNew]                             ; $440D
    and PADF_A | PADF_B | PADF_DOWN               ; $440F
    ret z                                         ; $4411

    push af                                       ; $4412
    bit 0, a                                      ; $4413
    ld a, SFX1_KEY_A                              ; $4415
    call nz, Snd_Sfx1                             ; $4417
    pop af                                        ; $441A
    push af                                       ; $441B
    bit 1, a                                      ; $441C
    ld a, SFX1_KEY_LEFT_RIGHT                     ; $441E
    call nz, Snd_Sfx1                             ; $4420
    pop af                                        ; $4423
    push af                                       ; $4424
    bit 7, a                                      ; $4425
    ld a, SFX1_KEY_LEFT_RIGHT                     ; $4427
    call nz, Snd_Sfx1                             ; $4429
    pop af                                        ; $442C

    ; A: the tool's pressed frame, the menu tiles, 25 frames.
    push af                                       ; $442D
    bit 0, a                                      ; $442E
    jr z, jr_003_444a                             ; $4430

    call Oam_HideUnused                           ; $4432
    rst Rst08_WaitVBlank                          ; $4435
    ld a, $76                                     ; $4436
    ld [wSpriteAnimFrame + $6], a                 ; $4438
    call AnimEd_ToolsMenuCursor                   ; $443B
    call Oam_HideUnused                           ; $443E
    call AnimEd_LoadMenuTiles                     ; $4441
    ld bc, $0019                                  ; $4444
    call Wait_Frames                              ; $4447

    ; The menu slides away, 16 frames; the top rows' map back.
jr_003_444a:
    call Oam_ClearShadow                          ; $444A
    ld hl, Slide_ScyDeltaTbl                      ; $444D
    ld b, $10                                     ; $4450

jr_003_4452:
    push bc                                       ; $4452
    push hl                                       ; $4453
    ldh a, [hScyShadow]                           ; $4454
    sub [hl]                                      ; $4456
    ldh [hScyShadow], a                           ; $4457
    rst Rst08_WaitVBlank                          ; $4459
    pop hl                                        ; $445A
    pop bc                                        ; $445B
    inc hl                                        ; $445C
    dec b                                         ; $445D
    jr nz, jr_003_4452                            ; $445E

    xor a                                         ; $4460
    ld [wSpriteAnimFrame + $3], a                 ; $4461
    ld [wSpriteAnimTick + $3], a                  ; $4464
    farcopy Vram_CopyFromBank, Map_1D_7FC0_Mode12_State08_ToolsMenu, $9840, $0040 ; $4467

    ; B or Down: the map a second time (the same copy), the grid (state 1); A: the tool's state
    ; (`AnimEd_ToolsStateTbl`).
    pop af                                        ; $4475
    bit 0, a                                      ; $4476
    jr nz, jr_003_448e                            ; $4478

    farcopy Vram_CopyFromBank, Map_1D_7FC0_Mode12_State08_ToolsMenu, $9840, $0040 ; $447A
    set_state STATE_12_BROWSE                     ; $4488
    ret                                           ; $448D


jr_003_448e:
    ld a, [wEditorMenuOption]                     ; $448E
    ld c, a                                       ; $4491
    ld b, $00                                     ; $4492
    ld hl, AnimEd_ToolsStateTbl                   ; $4494
    add hl, bc                                    ; $4497
    ld a, [hl]                                    ; $4498
    ld [wState], a                                ; $4499
    ret                                           ; $449C



; ================================================================================================================
; AnimEd_ToolsStateTbl
; -- cross-references, generated from the code --
; Data: 5 bytes
; Shown on: mode $12 state $08 (Slide-show / animation editor - tools menu)
; Address taken by: Mode12_State08_ToolsMenu
; ================================================================================================================
; C: 5 states reached by the tools menu
AnimEd_ToolsStateTbl::
    db $09, $1d, $10, $11, $1a


; ================================================================================================================
; AnimEd_ToolsMenuMove
; Left / Right (with repeat) move the tools-menu choice, 0-4, with a sound.
; -- cross-references, generated from the code --
; Called by: Mode12_State08_ToolsMenu
; Reads: hKeysNewRepeat, wEditorMenuOption
; Writes: wEditorMenuOption
; ================================================================================================================
; C: Up / Down moves the tool selection (0..4)
AnimEd_ToolsMenuMove::
    ; Left: one down, not under 0.
    ldh a, [hKeysNewRepeat]                       ; $44A2
    ld b, a                                       ; $44A4
    ld a, [wEditorMenuOption]                     ; $44A5
    bit 5, b                                      ; $44A8
    jr z, jr_003_44b1                             ; $44AA

    and a                                         ; $44AC
    ret z                                         ; $44AD

    dec a                                         ; $44AE
    jr jr_003_44b8                                ; $44AF

    ; Right: one up, not over the last choice.
jr_003_44b1:
    bit 4, b                                      ; $44B1
    ret z                                         ; $44B3

    cp $04                                        ; $44B4
    ret z                                         ; $44B6

    inc a                                         ; $44B7

    ; Stored, with the key's sound.
jr_003_44b8:
    ld [wEditorMenuOption], a                     ; $44B8
    play_sfx1 SFX1_DIRECTION_KEY                  ; $44BB
    ret                                           ; $44C2



; ================================================================================================================
; AnimEd_ToolsMenuCursor
; Animation editor (mode $12): Draws the tool menu cursor sprite.
; -- cross-references, generated from the code --
; Called by: Mode12_State08_ToolsMenu
; Calls: Oam_AddMeta_B01_4000
; Reads: hScyShadow, wEditorMenuOption, wSpriteAnimFrame
; ================================================================================================================
; C: draws the tool menu cursor sprite. L3 pass: executed in BGB in 20 replay(s) of the organic corpus, modes 12
; (roms/jp_rev_a/experiments/l3_names/)
AnimEd_ToolsMenuCursor::
    ; X from the table; Y follows the scroll, so the hand moves with the panel.
    ld a, [wEditorMenuOption]                     ; $44C3
    ld c, a                                       ; $44C6
    ld b, $00                                     ; $44C7
    ld hl, AnimEd_ToolsMenuCursor_Tbl44DB         ; $44C9
    add hl, bc                                    ; $44CC
    ld b, [hl]                                    ; $44CD
    ldh a, [hScyShadow]                           ; $44CE
    cpl                                           ; $44D0
    add $0a                                       ; $44D1
    ld c, a                                       ; $44D3
    ld a, [wSpriteAnimFrame + $6]                 ; $44D4
    call Oam_AddMeta_B01_4000                     ; $44D7
    ret                                           ; $44DA



; ================================================================================================================
; AnimEd_ToolsMenuCursor_Tbl44DB
; -- cross-references, generated from the code --
; Data: 5 bytes
; Shown on: mode $12 state $08 (Slide-show / animation editor - tools menu)
; Address taken by: AnimEd_ToolsMenuCursor
; ================================================================================================================
; C: auto: 5 bytes, bytes; referenced by AnimEd_ToolsMenuCursor. L3 pass: read in BGB in 20 replay(s) of the organic
; corpus, modes 12 (roms/jp_rev_a/experiments/l3_names/)
AnimEd_ToolsMenuCursor_Tbl44DB::
    db $08, $28, $48, $68, $88


; ================================================================================================================
; Mode12_State09_RangeBrowse
; Animation editor state 9, LOOP (from the tools): the grid cursor as in state 1 (off the grid to the speed field
; or the loop flag). A on an entry inside an existing loop (timing byte not 0) takes that loop: the anchor at its
; start (bit 7), the end at its end (bit 6), its count; A elsewhere starts a new range there, the end on the next
; entry, or the previous one when the next one already belongs to a loop (a loop on both sides: no range), count
; 2. Either way: the range animation (state $0A). Select: the tools; B: back to the grid (state 1).
; -- cross-references, generated from the code --
; Calls: AnimEd_DrawEntryCursor, AnimEd_DrawHandSprite, AnimEd_MoveEntryCursor, AnimEd_PreviewTick,
;     Vram_CopyFromBank
; Reads: hKeysNew, wCurEntryIndex
; Writes: wEditorRangeMode, wRangeAnchor, wRangeDirection, wRangeMovingEnd, wSpriteAnimTick
; Takes the address of: wAnimTiming
; Listed in: Mode12_StateTable
; ================================================================================================================
; C: range mode (loop markers): cursor moves
Mode12_State09_RangeBrowse::
    ld a, $01                                     ; $44E0
    ld [wEditorRangeMode], a                      ; $44E2
    call AnimEd_PreviewTick                       ; $44E5
    call AnimEd_MoveEntryCursor                   ; $44E8
    jr nc, jr_003_451d                            ; $44EB

    push af                                       ; $44ED
    call AnimEd_DrawEntryCursor                   ; $44EE
    pop af                                        ; $44F1
    and a                                         ; $44F2
    jr nz, jr_003_4517                            ; $44F3

    farcopy Vram_CopyFromBank, Gfx_0C_5DA0_Mode12_State01_Browse, $88c0, $0060 ; $44F5
    farcopy Vram_CopyFromBank, Gfx_0C_5D70_Mode12_State01_Browse, $8950, $0030 ; $4503
    set_state STATE_12_EDIT_SPEED                 ; $4511
    ret                                           ; $4516


jr_003_4517:
    set_state STATE_12_TOGGLE_LOOP                ; $4517
    ret                                           ; $451C


jr_003_451d:
    call AnimEd_DrawEntryCursor                   ; $451D
    call AnimEd_DrawHandSprite                    ; $4520
    ldh a, [hKeysNew]                             ; $4523
    bit PADB_A, a                                 ; $4525
    jr z, jr_003_459a                             ; $4527

    ; A inside a loop: find its end (bit 6), then its start (bit 7), the count from the start's bits 0-5.
    ld a, [wCurEntryIndex]                        ; $4529
    ld c, a                                       ; $452C
    ld b, $00                                     ; $452D
    ld hl, wAnimTiming                            ; $452F
    add hl, bc                                    ; $4532
    ld a, [hl+]                                   ; $4533
    and a                                         ; $4534
    jr z, jr_003_4569                             ; $4535

jr_003_4537:
    bit 6, a                                      ; $4537
    jr nz, jr_003_453f                            ; $4539

    inc c                                         ; $453B
    ld a, [hl+]                                   ; $453C
    jr jr_003_4537                                ; $453D

jr_003_453f:
    ld a, c                                       ; $453F
    ld [wRangeMovingEnd], a                       ; $4540
    dec hl                                        ; $4543
    dec hl                                        ; $4544
    dec c                                         ; $4545
    ld a, [hl-]                                   ; $4546

jr_003_4547:
    bit 7, a                                      ; $4547
    jr nz, jr_003_454f                            ; $4549

    dec c                                         ; $454B
    ld a, [hl-]                                   ; $454C
    jr jr_003_4547                                ; $454D

jr_003_454f:
    and $3f                                       ; $454F
    ld [wSpriteAnimTick + $9], a                  ; $4551
    ld a, c                                       ; $4554
    ld [wRangeAnchor], a                          ; $4555
    xor a                                         ; $4558
    ld [wRangeDirection], a                       ; $4559
    play_sfx1 SFX1_CHOOSE                         ; $455C
    set_state STATE_12_RANGE_ANIM                 ; $4563
    ret                                           ; $4568


    ; A outside: a new range of 2 entries beside it.
jr_003_4569:
    ld a, c                                       ; $4569
    inc a                                         ; $456A
    ld [wRangeMovingEnd], a                       ; $456B
    xor a                                         ; $456E
    ld [wRangeDirection], a                       ; $456F
    ld a, [hl-]                                   ; $4572
    and a                                         ; $4573
    jr z, jr_003_4584                             ; $4574

    dec hl                                        ; $4576
    ld a, [hl]                                    ; $4577
    and a                                         ; $4578
    ret nz                                        ; $4579

    ld a, c                                       ; $457A
    dec a                                         ; $457B
    ld [wRangeMovingEnd], a                       ; $457C
    ld a, $01                                     ; $457F
    ld [wRangeDirection], a                       ; $4581

jr_003_4584:
    ld a, $02                                     ; $4584
    ld [wSpriteAnimTick + $9], a                  ; $4586
    ld a, c                                       ; $4589
    ld [wRangeAnchor], a                          ; $458A
    play_sfx1 SFX1_CHOOSE                         ; $458D
    set_state STATE_12_RANGE_ANIM                 ; $4594
    ret                                           ; $4599


jr_003_459a:
    ldh a, [hKeysNew]                             ; $459A
    bit PADB_SELECT, a                            ; $459C
    jr z, jr_003_45a6                             ; $459E

    set_state STATE_12_TOOLS_OPEN                 ; $45A0
    ret                                           ; $45A5


jr_003_45a6:
    bit 1, a                                      ; $45A6
    ret z                                         ; $45A8

    play_sfx1 SFX1_CHOOSE_C                       ; $45A9
    set_state STATE_12_BROWSE                     ; $45B0
    ret                                           ; $45B5



; ================================================================================================================
; Mode12_State0A_RangeAnim
; Animation editor state $0A, the range's opening animation (after A in state 9). An arrow (slot 0) plays its
; script over the anchor, which then gets its mark: $A7 when the range runs right (`wRangeDirection` 0), $A9 when
; it runs left. Two arrows (slots 0 and 1) play their scripts. Then the end walks from the anchor to
; `wRangeMovingEnd`, one entry a frame: each entry passed is marked $A8 and shows its thumbnail, value and number.
; State $0B.
; -- cross-references, generated from the code --
; Calls: AnimEd_DrawEntryCursor, AnimEd_DrawRangeArrow, AnimEd_DrawRangeEndCursor, AnimEd_LoadEntryThumb,
;     AnimEd_PutGridTile, AnimEd_ShowEntryIndex, AnimEd_ShowEntryValue, AnimEd_StepRangeAnim (+ 1 more)
; Reads: wRangeAnchor, wRangeAnimDone, wRangeDirection, wRangeMovingEnd
; Writes: wCurEntryIndex, wCurEntryValue, wRangeCursorXy, wSpriteAnimFrame, wSpriteAnimTick
; Takes the address of: wAnimList
; Listed in: Mode12_StateTable
; ================================================================================================================
; C: animated start of a range. L3 pass: executed in BGB in 12 replay(s) of the organic corpus, modes 12
; (roms/jp_rev_a/experiments/l3_names/)
Mode12_State0A_RangeAnim::
    ; Arrow 0's script restarted, the arrow over the anchor (x = column x 8 + $10, y = row x 16 + $5A).
    xor a                                         ; $45B6
    ld [wSpriteAnimFrame + $7], a                 ; $45B7
    ld [wSpriteAnimTick + $7], a                  ; $45BA
    ld a, [wRangeAnchor]                          ; $45BD
    inc a                                         ; $45C0
    push af                                       ; $45C1
    and $0f                                       ; $45C2
    sla a                                         ; $45C4
    sla a                                         ; $45C6
    sla a                                         ; $45C8
    add $10                                       ; $45CA
    ld [wRangeCursorXy], a                        ; $45CC
    pop af                                        ; $45CF
    and $f0                                       ; $45D0
    add $5a                                       ; $45D2
    ld [wRangeCursorXy + $2], a                   ; $45D4

    ; Its script plays to the end.
jr_003_45d7:
    ld c, $00                                     ; $45D7
    ld de, $0000                                  ; $45D9
    call AnimEd_DrawRangeArrow                    ; $45DC
    call AnimEd_StepRangeAnim                     ; $45DF
    call AnimEd_DrawEntryCursor                   ; $45E2
    call Oam_HideUnused                           ; $45E5
    rst Rst08_WaitVBlank                          ; $45E8
    ld a, [wRangeAnimDone]                        ; $45E9
    and a                                         ; $45EC
    jr z, jr_003_45d7                             ; $45ED

    ; The anchor's mark ($A7 right, $A9 left) and the scripts of the direction ($29 / $43 right, $36 / $4C left).
    ld a, [wRangeDirection]                       ; $45EF
    and a                                         ; $45F2
    jr nz, jr_003_4602                            ; $45F3

    ld a, [wRangeAnchor]                          ; $45F5
    ld e, $a7                                     ; $45F8
    call AnimEd_PutGridTile                       ; $45FA
    ld de, $0029                                  ; $45FD
    jr jr_003_460d                                ; $4600

jr_003_4602:
    ld a, [wRangeAnchor]                          ; $4602
    ld e, $a9                                     ; $4605
    call AnimEd_PutGridTile                       ; $4607
    ld de, $0036                                  ; $460A

    ; Arrow 1 over the anchor, 4 lines lower.
jr_003_460d:
    xor a                                         ; $460D
    ld [wSpriteAnimFrame + $7], a                 ; $460E
    ld [wSpriteAnimTick + $7], a                  ; $4611
    ld c, $00                                     ; $4614
    call AnimEd_StepRangeAnim                     ; $4616
    xor a                                         ; $4619
    ld [wSpriteAnimFrame + $8], a                 ; $461A
    ld [wSpriteAnimTick + $8], a                  ; $461D
    ld a, [wRangeAnchor]                          ; $4620
    inc a                                         ; $4623
    push af                                       ; $4624
    and $0f                                       ; $4625
    sla a                                         ; $4627
    sla a                                         ; $4629
    sla a                                         ; $462B
    add $10                                       ; $462D
    ld [wRangeCursorXy + $1], a                   ; $462F
    pop af                                        ; $4632
    and $f0                                       ; $4633
    add $5e                                       ; $4635
    ld [wRangeCursorXy + $3], a                   ; $4637

    ; Both arrows' scripts, until arrow 1's ends.
jr_003_463a:
    ld a, [wRangeDirection]                       ; $463A
    and a                                         ; $463D
    jr nz, jr_003_4649                            ; $463E

    ld de, $0043                                  ; $4640
    push de                                       ; $4643
    ld de, $0029                                  ; $4644
    jr jr_003_4650                                ; $4647

jr_003_4649:
    ld de, $004c                                  ; $4649
    push de                                       ; $464C
    ld de, $0036                                  ; $464D

jr_003_4650:
    xor a                                         ; $4650
    ld [wSpriteAnimFrame + $7], a                 ; $4651
    ld [wSpriteAnimTick + $7], a                  ; $4654
    ld c, $00                                     ; $4657
    call AnimEd_DrawRangeArrow                    ; $4659
    call AnimEd_StepRangeAnim                     ; $465C
    pop de                                        ; $465F
    ld c, $01                                     ; $4660
    call AnimEd_DrawRangeArrow                    ; $4662
    call AnimEd_StepRangeAnim                     ; $4665
    call AnimEd_DrawEntryCursor                   ; $4668
    call Oam_HideUnused                           ; $466B
    rst Rst08_WaitVBlank                          ; $466E
    ld a, [wRangeAnimDone + $1]                   ; $466F
    and a                                         ; $4672
    jr z, jr_003_463a                             ; $4673

    ; The end, one entry a frame (+ 1 right, - 1 left): its mark $A8, arrow 1 and the end cursor on it, its thumbnail,
    ; value and number; until it reaches `wRangeMovingEnd`.
    ld a, [wRangeAnchor]                          ; $4675
    ld b, a                                       ; $4678
    ld a, [wRangeDirection]                       ; $4679
    and a                                         ; $467C
    jr nz, jr_003_4686                            ; $467D

    ld de, $0029                                  ; $467F
    ld c, $01                                     ; $4682
    jr jr_003_468b                                ; $4684

jr_003_4686:
    ld de, $0036                                  ; $4686
    ld c, $ff                                     ; $4689

jr_003_468b:
    ld a, b                                       ; $468B
    add c                                         ; $468C
    ld b, a                                       ; $468D
    push bc                                       ; $468E
    push de                                       ; $468F
    ld e, $a8                                     ; $4690
    call AnimEd_PutGridTile                       ; $4692
    ld a, b                                       ; $4695
    inc a                                         ; $4696
    push af                                       ; $4697
    and $0f                                       ; $4698
    sla a                                         ; $469A
    sla a                                         ; $469C
    sla a                                         ; $469E
    add $10                                       ; $46A0
    ld [wRangeCursorXy + $1], a                   ; $46A2
    pop af                                        ; $46A5
    and $f0                                       ; $46A6
    add $5e                                       ; $46A8
    ld [wRangeCursorXy + $3], a                   ; $46AA
    pop de                                        ; $46AD
    push de                                       ; $46AE
    push bc                                       ; $46AF
    ld c, $00                                     ; $46B0
    call AnimEd_DrawRangeArrow                    ; $46B2
    call AnimEd_StepRangeAnim                     ; $46B5
    call AnimEd_DrawRangeEndCursor                ; $46B8
    pop bc                                        ; $46BB
    ld a, b                                       ; $46BC
    ld [wCurEntryIndex], a                        ; $46BD
    ld c, a                                       ; $46C0
    ld b, $00                                     ; $46C1
    ld hl, wAnimList                              ; $46C3
    add hl, bc                                    ; $46C6
    ld a, [hl]                                    ; $46C7
    ld [wCurEntryValue], a                        ; $46C8
    call AnimEd_LoadEntryThumb                    ; $46CB
    call AnimEd_ShowEntryValue                    ; $46CE
    call AnimEd_ShowEntryIndex                    ; $46D1
    call AnimEd_DrawEntryCursor                   ; $46D4
    call Oam_HideUnused                           ; $46D7
    rst Rst08_WaitVBlank                          ; $46DA
    pop de                                        ; $46DB
    pop bc                                        ; $46DC
    ld a, [wRangeMovingEnd]                       ; $46DD
    cp b                                          ; $46E0
    jr nz, jr_003_468b                            ; $46E1

    ; The last frame; state $0B.
    ld c, $00                                     ; $46E3
    call AnimEd_DrawRangeArrow                    ; $46E5
    call AnimEd_StepRangeAnim                     ; $46E8
    call AnimEd_DrawRangeEndCursor                ; $46EB
    call AnimEd_DrawEntryCursor                   ; $46EE
    next_state                                    ; $46F1
    ret                                           ; $46F5



; ================================================================================================================
; AnimEd_DrawRangeArrow
; Draws range arrow C: the sprite list of its current record (byte 3 of the 4-byte record,
; `AnimEd_DrawRangeArrow_Tbl4790` is the same table 3 bytes on; $FF none) at `wRangeCursorXy` [C] (x) and [C + 2]
; (y).
; -- cross-references, generated from the code --
; Called by: AnimEd_RangeConfirmAnim, Mode12_State0A_RangeAnim, Mode12_State0B_RangeSelect
; Calls: Oam_AddMeta_B01_4000
; Takes the address of: wRangeCursorXy, wSpriteAnimFrame
; ================================================================================================================
; C: draws a range-edit arrow sprite. L3 pass: executed in BGB in 12 replay(s) of the organic corpus, modes 12
; (roms/jp_rev_a/experiments/l3_names/)
AnimEd_DrawRangeArrow::
    ; The current record of this arrow's animation.
    push bc                                       ; $46F6
    push de                                       ; $46F7
    ld b, $00                                     ; $46F8
    push bc                                       ; $46FA
    ld hl, wSpriteAnimFrame + $7                  ; $46FB
    add hl, bc                                    ; $46FE
    ld a, [hl]                                    ; $46FF
    sla a                                         ; $4700
    sla a                                         ; $4702
    ld c, a                                       ; $4704
    ld b, $00                                     ; $4705
    ld hl, AnimEd_DrawRangeArrow_Tbl4790          ; $4707
    add hl, bc                                    ; $470A
    add hl, de                                    ; $470B
    ld a, [hl]                                    ; $470C
    pop bc                                        ; $470D

    ; The arrow's position; $FF draws nothing.
    ld hl, wRangeCursorXy                         ; $470E
    add hl, bc                                    ; $4711
    ld b, [hl]                                    ; $4712
    inc hl                                        ; $4713
    inc hl                                        ; $4714
    ld c, [hl]                                    ; $4715
    cp $ff                                        ; $4716
    jr z, jr_003_471d                             ; $4718

    call Oam_AddMeta_B01_4000                     ; $471A

jr_003_471d:
    pop de                                        ; $471D
    pop bc                                        ; $471E
    ret                                           ; $471F



; ================================================================================================================
; AnimEd_StepRangeAnim
; One tick of range arrow C's script: records of 4 bytes from `AnimEd_StepRangeAnim_Tbl478D` + DE (ticks, dx, dy,
; sprite list). On its first tick a record moves the arrow (`wRangeCursorXy`) by dx, dy; after its ticks, the next
; record. A record of 0 ticks ends the script: `wRangeAnimDone` [C] is set and the script starts again.
; -- cross-references, generated from the code --
; Called by: AnimEd_RangeConfirmAnim, Mode12_State0A_RangeAnim, Mode12_State0B_RangeSelect
; Takes the address of: wRangeAnimDone, wRangeCursorXy, wSpriteAnimFrame, wSpriteAnimTick
; ================================================================================================================
; C: advances the range arrow animation. L3 pass: executed in BGB in 12 replay(s) of the organic corpus, modes 12
; (roms/jp_rev_a/experiments/l3_names/)
AnimEd_StepRangeAnim::
    ; The current record's tick count (record = frame x 4 + DE).
    push bc                                       ; $4720
    push de                                       ; $4721
    ld b, $00                                     ; $4722
    push bc                                       ; $4724
    ld hl, wRangeAnimDone                         ; $4725
    add hl, bc                                    ; $4728
    ld [hl], $00                                  ; $4729
    ld hl, wSpriteAnimFrame + $7                  ; $472B
    add hl, bc                                    ; $472E
    ld a, [hl]                                    ; $472F
    sla a                                         ; $4730
    sla a                                         ; $4732
    ld c, a                                       ; $4734
    ld hl, AnimEd_StepRangeAnim_Tbl478D           ; $4735
    add hl, bc                                    ; $4738
    add hl, de                                    ; $4739
    ld a, [hl]                                    ; $473A
    pop bc                                        ; $473B
    push bc                                       ; $473C
    push hl                                       ; $473D
    ld hl, wSpriteAnimTick + $7                   ; $473E
    add hl, bc                                    ; $4741
    cp [hl]                                       ; $4742
    ld a, [hl]                                    ; $4743
    jr nz, jr_003_4771                            ; $4744

    ; Its ticks over: the next record; 0 ticks there: done, back to the first record.
    ld hl, wSpriteAnimFrame + $7                  ; $4746
    add hl, bc                                    ; $4749
    ld a, [hl]                                    ; $474A
    inc a                                         ; $474B
    ld c, a                                       ; $474C
    pop hl                                        ; $474D
    inc hl                                        ; $474E
    inc hl                                        ; $474F
    inc hl                                        ; $4750
    inc hl                                        ; $4751
    ld a, [hl]                                    ; $4752
    and a                                         ; $4753
    jr nz, jr_003_4763                            ; $4754

    pop bc                                        ; $4756
    push bc                                       ; $4757
    ld hl, wRangeAnimDone                         ; $4758
    add hl, bc                                    ; $475B
    inc [hl]                                      ; $475C
    ld c, $00                                     ; $475D
    ld hl, AnimEd_StepRangeAnim_Tbl478D           ; $475F
    add hl, de                                    ; $4762

jr_003_4763:
    pop de                                        ; $4763
    push de                                       ; $4764
    push hl                                       ; $4765
    ld hl, wSpriteAnimFrame + $7                  ; $4766
    add hl, de                                    ; $4769
    ld [hl], c                                    ; $476A
    ld hl, wSpriteAnimTick + $7                   ; $476B
    add hl, de                                    ; $476E
    xor a                                         ; $476F
    ld [hl], a                                    ; $4770

    ; A record's first tick: the arrow moves by its dx, dy.
jr_003_4771:
    pop de                                        ; $4771
    and a                                         ; $4772
    jr nz, jr_003_4784                            ; $4773

    inc de                                        ; $4775
    pop bc                                        ; $4776
    push bc                                       ; $4777
    ld hl, wRangeCursorXy                         ; $4778
    add hl, bc                                    ; $477B
    ld a, [de]                                    ; $477C
    add [hl]                                      ; $477D
    ld [hl+], a                                   ; $477E
    inc de                                        ; $477F
    inc hl                                        ; $4780
    ld a, [de]                                    ; $4781
    add [hl]                                      ; $4782
    ld [hl], a                                    ; $4783

    ; The tick counted.
jr_003_4784:
    pop bc                                        ; $4784
    ld hl, wSpriteAnimTick + $7                   ; $4785
    add hl, bc                                    ; $4788
    inc [hl]                                      ; $4789
    pop de                                        ; $478A
    pop bc                                        ; $478B
    ret                                           ; $478C



; ================================================================================================================
; AnimEd_StepRangeAnim_Tbl478D
; The range arrows' scripts: 4-byte records (ticks, dx, dy, sprite list), each script ending with a record of 0
; ticks. With `AnimEd_DrawRangeArrow_Tbl4790` it is one table of 167 bytes, read from byte 0 for the ticks and
; moves (`AnimEd_StepRangeAnim`) and from byte 3 for the lists (`AnimEd_DrawRangeArrow`). Scripts at offset 0 (the
; arrow over the anchor: it drops 5 lines with a sideways shake, about 41 frames, list $63 then $64), $29 and $36
; (lists $69-$6B and $64-$66, 7 frames each), $43 and $4C (lists $67-$68 and $6C-$6D).
; -- cross-references, generated from the code --
; Data: 3 bytes
; Shown on: mode $12 state $0A (Slide-show / animation editor - range anim), mode $12 state $0B (Slide-show /
;     animation editor - range select)
; Address taken by: AnimEd_StepRangeAnim
; ================================================================================================================
; C: the range arrows' scripts (with the next table, 167 bytes); referenced by AnimEd_StepRangeAnim. L3 pass: read in
; BGB in 12 replay(s) of the organic corpus, modes 12 (roms/jp_rev_a/experiments/l3_names/)
AnimEd_StepRangeAnim_Tbl478D::
    db $02, $00, $02


; ================================================================================================================
; AnimEd_DrawRangeArrow_Tbl4790
; The same script table from byte 3, the sprite lists (see `AnimEd_StepRangeAnim_Tbl478D`).
; -- cross-references, generated from the code --
; Data: 164 bytes
; Shown on: mode $12 state $0A (Slide-show / animation editor - range anim), mode $12 state $0B (Slide-show /
;     animation editor - range select)
; Address taken by: AnimEd_DrawRangeArrow
; ================================================================================================================
; C: the same scripts from byte 3 (the sprite lists); referenced by AnimEd_DrawRangeArrow. L3 pass: read in BGB in 12
; replay(s) of the organic corpus, modes 12 (roms/jp_rev_a/experiments/l3_names/)
AnimEd_DrawRangeArrow_Tbl4790::
    db $63, $02, $00, $02, $63, $05, $00, $00, $63, $01, $fe, $00, $63, $03, $02, $00
    db $63, $01, $02, $00, $63, $02, $fe, $00, $63, $01, $00, $01, $63, $14, $00, $00
    db $63, $04, $00, $00, $64, $00, $07, $00, $00, $69, $07, $00, $00, $6a, $07, $00
    db $00, $6b, $00, $07, $00, $00, $64, $07, $00, $00, $65, $07, $00, $00, $66, $00
    db $0a, $00, $00, $67, $07, $00, $00, $68, $00, $0a, $00, $00, $6c, $07, $00, $00
    db $6d, $00, $14, $00, $00, $63, $01, $00, $ff, $63, $02, $fe, $00, $63, $01, $02
    db $00, $63, $03, $02, $00, $63, $01, $fe, $00, $63, $02, $00, $00, $63, $02, $00
    db $fe, $63, $02, $00, $fe, $63, $14, $00, $05, $ff, $00, $02, $00, $02, $7d, $02
    db $00, $02, $7d, $05, $00, $00, $7d, $01, $fe, $00, $7d, $03, $02, $00, $7d, $01
    db $02, $00, $7d, $02, $fe, $00, $7d, $01, $00, $01, $7d, $14, $00, $00, $7d, $04
    db $00, $00, $69, $00


; ================================================================================================================
; Mode12_State0B_RangeSelect
; Animation editor state $0B: Left / Right move the range's end (`AnimEd_MoveRangeEnd`), with the arrow for the
; direction and the end cursor. A with the end back on the anchor: the loop is removed (state $0E); A otherwise:
; the confirm animation, the range marked ($A4 first, $A5 inside, $A6 last), on to the count (state $0C). B: the
; markers redrawn, back to state 9.
; -- cross-references, generated from the code --
; Calls: AnimEd_DrawEntryCursor, AnimEd_DrawRangeArrow, AnimEd_DrawRangeEndCursor, AnimEd_DrawTimingMarkers,
;     AnimEd_MoveRangeEnd, AnimEd_PreviewTick, AnimEd_PutGridTile, AnimEd_RangeConfirmAnim (+ 1 more)
; Reads: hKeysNew, wRangeAnchor, wRangeDirection, wRangeMovingEnd
; Listed in: Mode12_StateTable
; ================================================================================================================
; C: Left / Right extends the range
Mode12_State0B_RangeSelect::
    call AnimEd_PreviewTick                       ; $4834

    ; Left / Right move the end; the arrow's shape by the direction.
    call AnimEd_MoveRangeEnd                      ; $4837
    ld a, [wRangeDirection]                       ; $483A
    and a                                         ; $483D
    jr nz, jr_003_4845                            ; $483E

    ld de, $0029                                  ; $4840
    jr jr_003_4851                                ; $4843

jr_003_4845:
    bit 7, a                                      ; $4845
    jr nz, jr_003_484e                            ; $4847

    ld de, $0036                                  ; $4849
    jr jr_003_4851                                ; $484C

jr_003_484e:
    ld de, $0055                                  ; $484E

jr_003_4851:
    ld c, $00                                     ; $4851
    call AnimEd_DrawRangeArrow                    ; $4853
    call AnimEd_StepRangeAnim                     ; $4856
    ld a, [wRangeDirection]                       ; $4859
    bit 7, a                                      ; $485C
    jr nz, jr_003_4863                            ; $485E

    call AnimEd_DrawRangeEndCursor                ; $4860

jr_003_4863:
    call AnimEd_DrawEntryCursor                   ; $4863

    ; A: on the anchor ($FF) the loop is removed.
    ldh a, [hKeysNew]                             ; $4866
    bit PADB_A, a                                 ; $4868
    jr z, jr_003_48b5                             ; $486A

    ld a, [wRangeDirection]                       ; $486C
    cp $ff                                        ; $486F
    jr nz, jr_003_4879                            ; $4871

    set_state STATE_12_LOOP_CLEAR                 ; $4873
    ret                                           ; $4878


    ; Otherwise the confirm animation and the range marked: $A4, $A5 inside, $A6 last; on to the count.
jr_003_4879:
    call AnimEd_RangeConfirmAnim                  ; $4879
    ld a, [wRangeDirection]                       ; $487C
    and a                                         ; $487F
    jr nz, jr_003_488c                            ; $4880

    ld a, [wRangeAnchor]                          ; $4882
    ld b, a                                       ; $4885
    ld a, [wRangeMovingEnd]                       ; $4886
    ld c, a                                       ; $4889
    jr jr_003_4894                                ; $488A

jr_003_488c:
    ld a, [wRangeAnchor]                          ; $488C
    ld c, a                                       ; $488F
    ld a, [wRangeMovingEnd]                       ; $4890
    ld b, a                                       ; $4893

jr_003_4894:
    ld e, $a4                                     ; $4894
    ld a, b                                       ; $4896
    call AnimEd_PutGridTile                       ; $4897
    inc e                                         ; $489A

jr_003_489b:
    inc b                                         ; $489B
    ld a, b                                       ; $489C
    cp c                                          ; $489D
    jr z, jr_003_48a5                             ; $489E

    call AnimEd_PutGridTile                       ; $48A0
    jr jr_003_489b                                ; $48A3

jr_003_48a5:
    inc e                                         ; $48A5
    call AnimEd_PutGridTile                       ; $48A6
    play_sfx1 SFX1_CURSOR_MOVE                    ; $48A9
    next_state                                    ; $48B0
    ret                                           ; $48B4


    ; B: the markers redrawn, back to browsing the range.
jr_003_48b5:
    bit 1, a                                      ; $48B5
    ret z                                         ; $48B7

    call AnimEd_DrawTimingMarkers                 ; $48B8
    set_state STATE_12_RANGE_BROWSE               ; $48BB
    ret                                           ; $48C0



; ================================================================================================================
; AnimEd_DrawRangeEndCursor
; Animation editor: the cursor at the end of a range.
; -- cross-references, generated from the code --
; Called by: Mode12_State0A_RangeAnim, Mode12_State0B_RangeSelect
; Calls: Oam_AddMeta_B01_4000
; Reads: wRangeDirection
; Takes the address of: wRangeCursorXy
; ================================================================================================================
; C: L3 pass: executed in BGB in 12 replay(s) of the organic corpus, modes 12 (roms/jp_rev_a/experiments/l3_names/)
AnimEd_DrawRangeEndCursor::
    ; The picture depends on the direction of the range.
    ld a, [wRangeDirection]                       ; $48C1
    and a                                         ; $48C4
    jr nz, jr_003_48cb                            ; $48C5

    ld a, $68                                     ; $48C7
    jr jr_003_48cd                                ; $48C9

jr_003_48cb:
    ld a, $6d                                     ; $48CB

    ; At the end's position.
jr_003_48cd:
    ld hl, wRangeCursorXy + $1                    ; $48CD
    ld b, [hl]                                    ; $48D0
    inc hl                                        ; $48D1
    inc hl                                        ; $48D2
    ld c, [hl]                                    ; $48D3
    call Oam_AddMeta_B01_4000                     ; $48D4
    ret                                           ; $48D7



; ================================================================================================================
; AnimEd_MoveRangeEnd
; The LOOP range (state 9): Left / Right (with repeat) move its moving end, entries 0-46, on either side of the
; anchor; it cannot step onto an existing loop (moving left on the anchor's left side stops at a loop end, bit 6
; of the timing byte; moving right on its right side stops at a loop start, bit 7). The grid marks follow (tile
; $A8 at the new end, $5C clearing the old one, $A7 / $A9 when the range turns round the anchor), the range
; direction (0 right of the anchor, 1 left, $FF on it) resets the cursor animation, the two cursor sprites move
; (16 + 8 x column, rows from the grid), and the entry under the end is shown.
; -- cross-references, generated from the code --
; Called by: Mode12_State0B_RangeSelect
; Calls: AnimEd_LoadEntryThumb, AnimEd_PutGridTile, AnimEd_ShowEntryIndex, AnimEd_ShowEntryValue
; Reads: hKeysNewRepeat, wRangeAnchor, wRangeDirection, wRangeMovingEnd
; Writes: wCurEntryIndex, wCurEntryValue, wRangeCursorXy, wRangeDirection, wRangeMovingEnd, wSpriteAnimFrame,
;     wSpriteAnimTick
; Takes the address of: wAnimList, wAnimTiming, wAnimTimingGuardLo, wRangeAnchor, wRangeDirection, wRangeMovingEnd
; ================================================================================================================
; C: Left / Right moves the moving end of the range
AnimEd_MoveRangeEnd::
    ; Left: not past entry 0, nor onto a loop end when on the anchor's left.
    ldh a, [hKeysNewRepeat]                       ; $48D8
    ld b, a                                       ; $48DA
    ld a, [wRangeMovingEnd]                       ; $48DB
    bit 5, b                                      ; $48DE
    jr z, jr_003_4900                             ; $48E0

    and a                                         ; $48E2
    ret z                                         ; $48E3

    play_sfx1 SFX1_KEY_LEFT_RIGHT                 ; $48E4
    ld hl, wRangeAnchor                           ; $48EB
    cp [hl]                                       ; $48EE
    jr z, jr_003_48f3                             ; $48EF

    jr nc, jr_003_48fd                            ; $48F1

jr_003_48f3:
    ld e, a                                       ; $48F3
    ld d, $00                                     ; $48F4
    ld hl, wAnimTimingGuardLo                     ; $48F6
    add hl, de                                    ; $48F9
    bit 6, [hl]                                   ; $48FA
    ret nz                                        ; $48FC

jr_003_48fd:
    dec a                                         ; $48FD
    jr jr_003_491e                                ; $48FE

    ; Right: not past entry 46, nor onto a loop start when on the anchor's right.
jr_003_4900:
    bit 4, b                                      ; $4900
    ret z                                         ; $4902

    cp $2e                                        ; $4903
    ret z                                         ; $4905

    play_sfx1 SFX1_KEY_LEFT_RIGHT                 ; $4906
    ld hl, wRangeAnchor                           ; $490D
    cp [hl]                                       ; $4910
    jr c, jr_003_491d                             ; $4911

    ld e, a                                       ; $4913
    ld d, $00                                     ; $4914
    ld hl, wAnimTiming + $1                       ; $4916
    add hl, de                                    ; $4919
    bit 7, [hl]                                   ; $491A
    ret nz                                        ; $491C

jr_003_491d:
    inc a                                         ; $491D

    ; Clear or turn the grid mark of the old end.
jr_003_491e:
    ld c, a                                       ; $491E
    ld hl, wRangeMovingEnd                        ; $491F
    ld a, [wRangeDirection]                       ; $4922
    and a                                         ; $4925
    jr nz, jr_003_492e                            ; $4926

    ld a, c                                       ; $4928
    cp [hl]                                       ; $4929
    jr nc, jr_003_494f                            ; $492A

    jr jr_003_4949                                ; $492C

jr_003_492e:
    dec a                                         ; $492E
    jr nz, jr_003_4937                            ; $492F

    ld a, c                                       ; $4931
    cp [hl]                                       ; $4932
    jr c, jr_003_494f                             ; $4933

    jr jr_003_4949                                ; $4935

jr_003_4937:
    ld a, c                                       ; $4937
    cp [hl]                                       ; $4938
    ld a, [hl]                                    ; $4939
    jr c, jr_003_4940                             ; $493A

    ld e, $a7                                     ; $493C
    jr jr_003_4942                                ; $493E

jr_003_4940:
    ld e, $a9                                     ; $4940

jr_003_4942:
    push bc                                       ; $4942
    call AnimEd_PutGridTile                       ; $4943
    pop bc                                        ; $4946
    jr jr_003_494f                                ; $4947

jr_003_4949:
    ld a, [hl]                                    ; $4949
    ld e, $5c                                     ; $494A
    call AnimEd_PutGridTile                       ; $494C

    ; The new end: its mark and the range's direction.
jr_003_494f:
    ld a, c                                       ; $494F
    ld [wRangeMovingEnd], a                       ; $4950
    ld hl, wRangeAnchor                           ; $4953
    cp [hl]                                       ; $4956
    jr c, jr_003_4963                             ; $4957

    jr z, jr_003_496c                             ; $4959

    ld e, $a8                                     ; $495B
    call AnimEd_PutGridTile                       ; $495D
    xor a                                         ; $4960
    jr jr_003_4973                                ; $4961

jr_003_4963:
    ld e, $a8                                     ; $4963
    call AnimEd_PutGridTile                       ; $4965
    ld a, $01                                     ; $4968
    jr jr_003_4973                                ; $496A

jr_003_496c:
    ld e, $5c                                     ; $496C
    call AnimEd_PutGridTile                       ; $496E
    ld a, $ff                                     ; $4971

    ; A new direction: restart the cursor animation, the anchor's cursor position.
jr_003_4973:
    ld hl, wRangeDirection                        ; $4973
    cp [hl]                                       ; $4976
    jr z, jr_003_499d                             ; $4977

    ld [wRangeDirection], a                       ; $4979
    xor a                                         ; $497C
    ld [wSpriteAnimFrame + $7], a                 ; $497D
    ld [wSpriteAnimTick + $7], a                  ; $4980
    ld a, [wRangeAnchor]                          ; $4983
    inc a                                         ; $4986
    push af                                       ; $4987
    and $0f                                       ; $4988
    sla a                                         ; $498A
    sla a                                         ; $498C
    sla a                                         ; $498E
    add $10                                       ; $4990
    ld [wRangeCursorXy], a                        ; $4992
    pop af                                        ; $4995
    and $f0                                       ; $4996
    add $5f                                       ; $4998
    ld [wRangeCursorXy + $2], a                   ; $499A

    ; The end's cursor position, then the entry under it shown.
jr_003_499d:
    ld a, [wRangeMovingEnd]                       ; $499D
    inc a                                         ; $49A0
    push af                                       ; $49A1
    and $0f                                       ; $49A2
    sla a                                         ; $49A4
    sla a                                         ; $49A6
    sla a                                         ; $49A8
    add $10                                       ; $49AA
    ld [wRangeCursorXy + $1], a                   ; $49AC
    pop af                                        ; $49AF
    and $f0                                       ; $49B0
    add $5e                                       ; $49B2
    ld [wRangeCursorXy + $3], a                   ; $49B4
    ld a, [wRangeMovingEnd]                       ; $49B7
    ld [wCurEntryIndex], a                        ; $49BA
    ld c, a                                       ; $49BD
    ld b, $00                                     ; $49BE
    ld hl, wAnimList                              ; $49C0
    add hl, bc                                    ; $49C3
    ld a, [hl]                                    ; $49C4
    ld [wCurEntryValue], a                        ; $49C5
    call AnimEd_LoadEntryThumb                    ; $49C8
    call AnimEd_ShowEntryValue                    ; $49CB
    call AnimEd_ShowEntryIndex                    ; $49CE
    ret                                           ; $49D1



; ================================================================================================================
; AnimEd_RangeConfirmAnim
; Animation editor (mode $12): Confirm animation of the range arrows.
; -- cross-references, generated from the code --
; Called by: Mode12_State0B_RangeSelect
; Calls: AnimEd_DrawEntryCursor, AnimEd_DrawRangeArrow, AnimEd_StepRangeAnim, Oam_HideUnused
; Reads: wRangeAnimDone, wRangeDirection, wRangeMovingEnd
; Writes: wRangeCursorXy, wSpriteAnimFrame, wSpriteAnimTick
; ================================================================================================================
; C: confirm animation of the range arrows. L3 pass: executed in BGB in 5 replay(s) of the organic corpus, modes 12
; (roms/jp_rev_a/experiments/l3_names/)
AnimEd_RangeConfirmAnim::
    xor a                                         ; $49D2
    ld [wSpriteAnimFrame + $8], a                 ; $49D3
    ld [wSpriteAnimTick + $8], a                  ; $49D6

    ; The arrows' X from the range's moving end.
    ld a, [wRangeMovingEnd]                       ; $49D9
    inc a                                         ; $49DC
    push af                                       ; $49DD
    and $0f                                       ; $49DE
    sla a                                         ; $49E0
    sla a                                         ; $49E2
    sla a                                         ; $49E4
    add $10                                       ; $49E6
    ld [wRangeCursorXy + $1], a                   ; $49E8
    pop af                                        ; $49EB
    and $f0                                       ; $49EC
    add $5a                                       ; $49EE
    ld [wRangeCursorXy + $3], a                   ; $49F0

    ; Each frame: both arrows (their shapes by the direction), stepped, the entry cursor; until the animation is done.
jr_003_49f3:
    ld a, [wRangeDirection]                       ; $49F3
    and a                                         ; $49F6
    jr nz, jr_003_4a11                            ; $49F7

    ld de, $0029                                  ; $49F9
    ld c, $00                                     ; $49FC
    call AnimEd_DrawRangeArrow                    ; $49FE
    call AnimEd_StepRangeAnim                     ; $4A01
    ld c, $01                                     ; $4A04
    ld de, $0000                                  ; $4A06
    call AnimEd_DrawRangeArrow                    ; $4A09
    call AnimEd_StepRangeAnim                     ; $4A0C
    jr jr_003_4a27                                ; $4A0F

jr_003_4a11:
    ld de, $0036                                  ; $4A11
    ld c, $00                                     ; $4A14
    call AnimEd_DrawRangeArrow                    ; $4A16
    call AnimEd_StepRangeAnim                     ; $4A19
    ld c, $01                                     ; $4A1C
    ld de, $007e                                  ; $4A1E
    call AnimEd_DrawRangeArrow                    ; $4A21
    call AnimEd_StepRangeAnim                     ; $4A24

jr_003_4a27:
    call AnimEd_DrawEntryCursor                   ; $4A27
    call Oam_HideUnused                           ; $4A2A
    rst Rst08_WaitVBlank                          ; $4A2D
    ld a, [wRangeAnimDone + $1]                   ; $4A2E
    and a                                         ; $4A31
    jr z, jr_003_49f3                             ; $4A32

    ret                                           ; $4A34



; ================================================================================================================
; Mode12_State0C_LoopCount
; Animation editor state $0C: Down / Up (with repeat) step the number of repeats 2-50, wrapping (Down from 2 gives
; 50, Up from 50 gives 2); A: apply (state $0D); B: the marks back to the selection's ($A7-$A9, the end $A8) and
; back to state $0B.
; -- cross-references, generated from the code --
; Calls: AnimEd_DrawLoopCountSprite, AnimEd_PutGridTile
; Reads: hKeysHeld, hKeysNew, hKeysNewRepeat, wRangeAnchor, wRangeDirection, wRangeMovingEnd, wSpriteAnimTick
; Writes: wBlinkCounter, wRangeCursorXy, wSpriteAnimFrame, wSpriteAnimTick
; Listed in: Mode12_StateTable
; ================================================================================================================
; C: number of loops 1..50 for the range
Mode12_State0C_LoopCount::
    ; Down / Up (with repeat) step the count, 2-50 wrapping; while either is held the count does not blink.
    call AnimEd_DrawLoopCountSprite               ; $4A35
    ldh a, [hKeysNewRepeat]                       ; $4A38
    ld b, a                                       ; $4A3A
    ld a, [wSpriteAnimTick + $9]                  ; $4A3B
    bit 7, b                                      ; $4A3E
    jr z, jr_003_4a50                             ; $4A40

    play_sfx1 SFX1_STEP_FAST                      ; $4A42
    cp $02                                        ; $4A49
    jr nz, jr_003_4a4f                            ; $4A4B

    ld a, $33                                     ; $4A4D

jr_003_4a4f:
    dec a                                         ; $4A4F

jr_003_4a50:
    bit 6, b                                      ; $4A50
    jr z, jr_003_4a62                             ; $4A52

    play_sfx1 SFX1_STEP_FAST                      ; $4A54
    cp $32                                        ; $4A5B
    jr nz, jr_003_4a61                            ; $4A5D

    ld a, $01                                     ; $4A5F

jr_003_4a61:
    inc a                                         ; $4A61

jr_003_4a62:
    ld [wSpriteAnimTick + $9], a                  ; $4A62
    ldh a, [hKeysHeld]                            ; $4A65
    and PADF_UP | PADF_DOWN                       ; $4A67
    jr z, jr_003_4a6f                             ; $4A69

    xor a                                         ; $4A6B
    ld [wBlinkCounter], a                         ; $4A6C

    ; A: apply (state $0D).
jr_003_4a6f:
    ldh a, [hKeysNew]                             ; $4A6F
    bit PADB_A, a                                 ; $4A71
    jr z, jr_003_4a82                             ; $4A73

    play_sfx1 SFX1_OPTION_CHANGE                  ; $4A75
    set_state STATE_12_LOOP_APPLY                 ; $4A7C
    ret                                           ; $4A81


    ; B: the range's marks redrawn ($A7 on the lower end, $A8 inside, $A9 on the higher), the end arrow and the $A8
    ; mark at the moving end; back to state $0B.
jr_003_4a82:
    bit 1, a                                      ; $4A82
    ret z                                         ; $4A84

    ld a, [wRangeDirection]                       ; $4A85
    and a                                         ; $4A88
    jr nz, jr_003_4a95                            ; $4A89

    ld a, [wRangeAnchor]                          ; $4A8B
    ld b, a                                       ; $4A8E
    ld a, [wRangeMovingEnd]                       ; $4A8F
    ld c, a                                       ; $4A92
    jr jr_003_4a9d                                ; $4A93

jr_003_4a95:
    ld a, [wRangeAnchor]                          ; $4A95
    ld c, a                                       ; $4A98
    ld a, [wRangeMovingEnd]                       ; $4A99
    ld b, a                                       ; $4A9C

jr_003_4a9d:
    ld e, $a7                                     ; $4A9D
    ld a, b                                       ; $4A9F
    call AnimEd_PutGridTile                       ; $4AA0
    inc e                                         ; $4AA3

jr_003_4aa4:
    inc b                                         ; $4AA4
    ld a, b                                       ; $4AA5
    cp c                                          ; $4AA6
    jr z, jr_003_4aae                             ; $4AA7

    call AnimEd_PutGridTile                       ; $4AA9
    jr jr_003_4aa4                                ; $4AAC

jr_003_4aae:
    inc e                                         ; $4AAE
    call AnimEd_PutGridTile                       ; $4AAF
    xor a                                         ; $4AB2
    ld [wSpriteAnimFrame + $8], a                 ; $4AB3
    ld [wSpriteAnimTick + $8], a                  ; $4AB6
    ld a, [wRangeMovingEnd]                       ; $4AB9
    inc a                                         ; $4ABC
    push af                                       ; $4ABD
    and $0f                                       ; $4ABE
    sla a                                         ; $4AC0
    sla a                                         ; $4AC2
    sla a                                         ; $4AC4
    add $10                                       ; $4AC6
    ld [wRangeCursorXy + $1], a                   ; $4AC8
    pop af                                        ; $4ACB
    and $f0                                       ; $4ACC
    add $5e                                       ; $4ACE
    ld [wRangeCursorXy + $3], a                   ; $4AD0
    ld e, $a8                                     ; $4AD3
    ld a, [wRangeMovingEnd]                       ; $4AD5
    call AnimEd_PutGridTile                       ; $4AD8
    set_state STATE_12_RANGE_SELECT               ; $4ADB
    ret                                           ; $4AE0



; ================================================================================================================
; AnimEd_DrawLoopCountSprite
; Animation editor (mode $12): Blinking digits of the loop count.
; -- cross-references, generated from the code --
; Called by: Mode12_State0C_LoopCount
; Calls: Oam_AddMeta_B01_4000
; Reads: wRangeAnchor, wSpriteAnimTick
; Takes the address of: wBlinkCounter, wRangeMovingEnd
; ================================================================================================================
; C: blinking digits of the loop count. L3 pass: executed in BGB in 5 replay(s) of the organic corpus, modes 12
; (roms/jp_rev_a/experiments/l3_names/)
AnimEd_DrawLoopCountSprite::
    ld hl, wBlinkCounter                          ; $4AE1
    inc [hl]                                      ; $4AE4

    ; Shown 8 frames of 16.
    bit 3, [hl]                                   ; $4AE5
    ret nz                                        ; $4AE7

    ld a, [wSpriteAnimTick + $9]                  ; $4AE8
    ld b, $00                                     ; $4AEB

    ; Tens and units of the loop count.
jr_003_4aed:
    cp $0a                                        ; $4AED
    jr c, jr_003_4af6                             ; $4AEF

    sub $0a                                       ; $4AF1
    inc b                                         ; $4AF3
    jr jr_003_4aed                                ; $4AF4

jr_003_4af6:
    push af                                       ; $4AF6
    push bc                                       ; $4AF7
    ld a, b                                       ; $4AF8
    ld bc, $1088                                  ; $4AF9
    and a                                         ; $4AFC
    jr z, jr_003_4b02                             ; $4AFD

    ld bc, $0c80                                  ; $4AFF

    ; X from the range's end, kept between $10 and the right limit.
jr_003_4b02:
    ld a, [wRangeAnchor]                          ; $4B02
    ld hl, wRangeMovingEnd                        ; $4B05
    add [hl]                                      ; $4B08
    inc a                                         ; $4B09
    inc a                                         ; $4B0A
    push af                                       ; $4B0B
    and $1f                                       ; $4B0C
    sla a                                         ; $4B0E
    sla a                                         ; $4B10
    add b                                         ; $4B12
    cp $10                                        ; $4B13
    jr nc, jr_003_4b1b                            ; $4B15

    ld a, $10                                     ; $4B17
    jr jr_003_4b1f                                ; $4B19

jr_003_4b1b:
    cp c                                          ; $4B1B
    jr c, jr_003_4b1f                             ; $4B1C

    ld a, c                                       ; $4B1E

jr_003_4b1f:
    ld b, a                                       ; $4B1F
    pop af                                        ; $4B20
    and $e0                                       ; $4B21
    srl a                                         ; $4B23
    add $64                                       ; $4B25
    ld c, a                                       ; $4B27
    pop af                                        ; $4B28
    and a                                         ; $4B29
    jr z, jr_003_4b37                             ; $4B2A

    add $7e                                       ; $4B2C
    push bc                                       ; $4B2E
    call Oam_AddMeta_B01_4000                     ; $4B2F
    pop bc                                        ; $4B32
    ld a, b                                       ; $4B33
    add $08                                       ; $4B34
    ld b, a                                       ; $4B36

jr_003_4b37:
    pop af                                        ; $4B37
    add $7e                                       ; $4B38
    call Oam_AddMeta_B01_4000                     ; $4B3A
    ret                                           ; $4B3D



; ================================================================================================================
; Mode12_State0D_LoopApply
; Animation editor state $0D: the range's marks blink 5 times (4 frames each); a loop that started at the anchor
; is cleared first (its timing bytes up to its end); then every timing byte of the range = the count (bits 0-5),
; the first with bit 7 (loop start), the last with bit 6 (loop end); the animation marked changed; back to state
; 9.
; -- cross-references, generated from the code --
; Calls: AnimEd_PutGridTile, AnimEd_SetTiming, Wait_Frames
; Reads: wRangeAnchor, wRangeDirection, wRangeMovingEnd, wSpriteAnimTick
; Takes the address of: wAnimTiming, wDirtyFlag
; Listed in: Mode12_StateTable
; ================================================================================================================
; C: writes the loop markers into the timing list
Mode12_State0D_LoopApply::
    ld a, [wRangeDirection]                       ; $4B3E
    and a                                         ; $4B41
    jr nz, jr_003_4b4e                            ; $4B42

    ld a, [wRangeAnchor]                          ; $4B44
    ld b, a                                       ; $4B47
    ld a, [wRangeMovingEnd]                       ; $4B48
    ld c, a                                       ; $4B4B
    jr jr_003_4b56                                ; $4B4C

jr_003_4b4e:
    ld a, [wRangeAnchor]                          ; $4B4E
    ld c, a                                       ; $4B51
    ld a, [wRangeMovingEnd]                       ; $4B52
    ld b, a                                       ; $4B55

    ; The blink of the range's marks.
jr_003_4b56:
    ld de, $05a4                                  ; $4B56

jr_003_4b59:
    push bc                                       ; $4B59
    push de                                       ; $4B5A
    ld a, b                                       ; $4B5B
    call AnimEd_PutGridTile                       ; $4B5C
    inc e                                         ; $4B5F

jr_003_4b60:
    inc b                                         ; $4B60
    ld a, b                                       ; $4B61
    cp c                                          ; $4B62
    jr z, jr_003_4b6a                             ; $4B63

    call AnimEd_PutGridTile                       ; $4B65
    jr jr_003_4b60                                ; $4B68

jr_003_4b6a:
    inc e                                         ; $4B6A
    call AnimEd_PutGridTile                       ; $4B6B
    ld bc, $0004                                  ; $4B6E
    call Wait_Frames                              ; $4B71
    pop de                                        ; $4B74
    pop bc                                        ; $4B75
    ld a, e                                       ; $4B76
    xor $03                                       ; $4B77
    ld e, a                                       ; $4B79
    dec d                                         ; $4B7A
    jr nz, jr_003_4b59                            ; $4B7B

    ; Clear an old loop that starts at the anchor.
    push bc                                       ; $4B7D
    ld a, [wRangeAnchor]                          ; $4B7E
    ld c, a                                       ; $4B81
    ld b, $00                                     ; $4B82
    ld hl, wAnimTiming                            ; $4B84
    add hl, bc                                    ; $4B87
    ld a, [hl]                                    ; $4B88
    and a                                         ; $4B89
    jr z, jr_003_4b93                             ; $4B8A

    xor a                                         ; $4B8C

jr_003_4b8d:
    ld [hl+], a                                   ; $4B8D
    bit 6, [hl]                                   ; $4B8E
    jr z, jr_003_4b8d                             ; $4B90

    ld [hl], a                                    ; $4B92

    ; Write the count: start | $80, the middle as it is, end | $40.
jr_003_4b93:
    pop bc                                        ; $4B93
    ld a, [wSpriteAnimTick + $9]                  ; $4B94
    set 7, a                                      ; $4B97
    ld e, a                                       ; $4B99
    ld a, b                                       ; $4B9A
    call AnimEd_SetTiming                         ; $4B9B
    res 7, e                                      ; $4B9E

jr_003_4ba0:
    inc b                                         ; $4BA0
    ld a, b                                       ; $4BA1
    cp c                                          ; $4BA2
    jr z, jr_003_4baa                             ; $4BA3

    call AnimEd_SetTiming                         ; $4BA5
    jr jr_003_4ba0                                ; $4BA8

jr_003_4baa:
    set 6, e                                      ; $4BAA
    call AnimEd_SetTiming                         ; $4BAC
    set_state STATE_12_RANGE_BROWSE               ; $4BAF
    ld hl, wDirtyFlag                             ; $4BB4
    set 0, [hl]                                   ; $4BB7
    ret                                           ; $4BB9



; ================================================================================================================
; AnimEd_SetTiming
; Animation editor: sets the timing of entry A.
; -- cross-references, generated from the code --
; Called by: Mode12_State0D_LoopApply
; Takes the address of: wAnimTiming
; ================================================================================================================
; C: A = entry
AnimEd_SetTiming::
    push bc                                       ; $4BBA
    ld c, a                                       ; $4BBB
    ld b, $00                                     ; $4BBC
    ld hl, wAnimTiming                            ; $4BBE
    add hl, bc                                    ; $4BC1
    ld [hl], e                                    ; $4BC2
    pop bc                                        ; $4BC3
    ret                                           ; $4BC4



; ================================================================================================================
; Mode12_State0E_LoopClear
; Animation editor state $0E (A with the range's end back on its anchor): the loop that starts at the anchor is
; removed (its timing bytes cleared up to and including its end); the animation marked changed; back to state 9.
; -- cross-references, generated from the code --
; Reads: wRangeAnchor
; Takes the address of: wAnimTiming, wDirtyFlag
; Listed in: Mode12_StateTable
; ================================================================================================================
; C: removes the loop markers of the range
Mode12_State0E_LoopClear::
    ; No loop starts at the anchor: nothing to clear.
    ld a, [wRangeAnchor]                          ; $4BC5
    ld c, a                                       ; $4BC8
    ld b, $00                                     ; $4BC9
    ld hl, wAnimTiming                            ; $4BCB
    add hl, bc                                    ; $4BCE
    ld a, [hl]                                    ; $4BCF
    and a                                         ; $4BD0
    jr z, jr_003_4bda                             ; $4BD1

    xor a                                         ; $4BD3

    ; Up to the entry with bit 6, the end of the loop,
jr_003_4bd4:
    ld [hl+], a                                   ; $4BD4
    bit 6, [hl]                                   ; $4BD5
    jr z, jr_003_4bd4                             ; $4BD7

    ; which is cleared too.
    ld [hl], a                                    ; $4BD9

    ; Back to browsing, with the change noted.
jr_003_4bda:
    set_state STATE_12_RANGE_BROWSE               ; $4BDA
    ld hl, wDirtyFlag                             ; $4BDF
    set 0, [hl]                                   ; $4BE2
    ret                                           ; $4BE4



; ================================================================================================================
; Mode12_State0F_ClearAll
; Animation editor state $0F: clears the whole list (after the CLEAR dialog).
; -- cross-references, generated from the code --
; Calls: AnimEd_ClearAll, AnimEd_DrawFrameSprites, AnimEd_DrawTimingMarkers, AnimEd_InitEditor,
;     AnimEd_LoadEntryThumb, AnimEd_ShowBorderDigits, AnimEd_ShowEntryIndex, AnimEd_ShowEntryValue (+ 4 more)
; Listed in: Mode12_StateTable
; ================================================================================================================
; C: clears the whole list after the CLEAR dialog
Mode12_State0F_ClearAll::
    ; The list emptied, the map and the tiles that the dialog had covered loaded again.
    call AnimEd_ClearAll                          ; $4BE5
    farcopy Vram_CopyFromBank, Map_22_6B40_Mode12_State00_Init, $9800, $0400 ; $4BE8
    call AnimEd_InitEditor                        ; $4BF6
    call AnimEd_DrawFrameSprites                  ; $4BF9
    farcopy Vram_CopyFromBank, Gfx_0C_5500_Mode12_State0F_ClearAll, $9500, $0060 ; $4BFC
    farcopy Vram_CopyFromBank, Gfx_0C_5100_Mode12_State0F_ClearAll, $9100, $0380 ; $4C0A
    farcopy Vram_CopyFromBank, Gfx_0C_48C0_Mode12_State0F_ClearAll, $88c0, $00c0 ; $4C18
    call AnimEd_StartDecorations                  ; $4C26

    ; Every field drawn again.
    call AnimEd_DrawTimingMarkers                 ; $4C29
    call AnimEd_LoadEntryThumb                    ; $4C2C
    call AnimEd_ShowBorderDigits                  ; $4C2F
    call AnimEd_ShowEntryValue                    ; $4C32
    call AnimEd_ShowEntryIndex                    ; $4C35
    call AnimEd_ShowSpeed                         ; $4C38
    call AnimEd_ShowLoopFlag                      ; $4C3B
    set_state STATE_12_BROWSE                     ; $4C3E
    ret                                           ; $4C43



; ================================================================================================================
; Mode12_State10_Pack
; Animation editor state $10, PACK: the screen reloaded; the blank entries ($FF, and the never-set ones $FE made
; blank first) are removed from the 47-entry list and the later entries move up, their timing bytes with them; a
; blank entry that carries a loop marker (timing bits 6-7) is kept, as a never-set entry ($FE), so the loop
; survives; the freed places at the end are never-set entries with timing 0. Then the current entry, the markers
; and the fields redrawn; back to the grid (state 1).
; -- cross-references, generated from the code --
; Calls: AnimEd_DrawFrameSprites, AnimEd_DrawTimingMarkers, AnimEd_LoadEntryThumb, AnimEd_ShowBorderDigits,
;     AnimEd_ShowEntryIndex, AnimEd_ShowEntryValue, AnimEd_ShowLoopFlag, AnimEd_ShowSpeed (+ 2 more)
; Reads: wCurEntryIndex
; Writes: wCurEntryValue
; Takes the address of: wAnimList, wAnimTiming
; Listed in: Mode12_StateTable
; ================================================================================================================
; C: PACK: reloads the screen and removes the blank entries
Mode12_State10_Pack::
    farcopy Vram_CopyFromBank, Map_22_6B40_Mode12_State00_Init, $9800, $0400 ; $4C44
    call AnimEd_DrawFrameSprites                  ; $4C52
    farcopy Vram_CopyFromBank, Gfx_0C_5500_Mode12_State0F_ClearAll, $9500, $0060 ; $4C55
    farcopy Vram_CopyFromBank, Gfx_0C_5100_Mode12_State0F_ClearAll, $9100, $0380 ; $4C63
    farcopy Vram_CopyFromBank, Gfx_0C_48C0_Mode12_State0F_ClearAll, $88c0, $00c0 ; $4C71

    ; Never-set entries ($FE) become blank ($FF).
    ld hl, wAnimList                              ; $4C7F
    ld b, $2f                                     ; $4C82

jr_003_4c84:
    ld a, [hl]                                    ; $4C84
    cp $fe                                        ; $4C85
    jr nz, jr_003_4c8b                            ; $4C87

    inc a                                         ; $4C89
    ld [hl], a                                    ; $4C8A

jr_003_4c8b:
    inc hl                                        ; $4C8B
    dec b                                         ; $4C8C
    jr nz, jr_003_4c84                            ; $4C8D

    ; Mark the timing bytes: a blank entry with a loop marker becomes $FE (kept); a blank one without gets timing 0
    ; (dropped); a kept entry with timing 0 gets $FF (a placeholder, kept as 0).
    ld hl, wAnimTiming                            ; $4C8F
    ld de, wAnimList                              ; $4C92
    ld b, $2f                                     ; $4C95

jr_003_4c97:
    ld a, [hl]                                    ; $4C97
    and $c0                                       ; $4C98
    jr z, jr_003_4ca5                             ; $4C9A

    ld a, [de]                                    ; $4C9C
    cp $ff                                        ; $4C9D
    jr nz, jr_003_4cb6                            ; $4C9F

    dec a                                         ; $4CA1
    ld [de], a                                    ; $4CA2
    jr jr_003_4cb6                                ; $4CA3

jr_003_4ca5:
    ld a, [de]                                    ; $4CA5
    cp $ff                                        ; $4CA6
    jr z, jr_003_4cb4                             ; $4CA8

    ld a, [hl]                                    ; $4CAA
    and $3f                                       ; $4CAB
    jr nz, jr_003_4cb6                            ; $4CAD

    ld a, $ff                                     ; $4CAF
    ld [hl], a                                    ; $4CB1
    jr jr_003_4cb6                                ; $4CB2

jr_003_4cb4:
    xor a                                         ; $4CB4
    ld [hl], a                                    ; $4CB5

jr_003_4cb6:
    inc hl                                        ; $4CB6
    inc de                                        ; $4CB7
    dec b                                         ; $4CB8
    jr nz, jr_003_4c97                            ; $4CB9

    ; Compact the list: every entry except $FF moves up, the rest is filled with $FE.
    ld hl, wAnimList                              ; $4CBB
    ld de, wAnimList                              ; $4CBE
    ld b, $2f                                     ; $4CC1

jr_003_4cc3:
    ld c, [hl]                                    ; $4CC3
    ld a, $fe                                     ; $4CC4
    ld [hl+], a                                   ; $4CC6
    ld a, c                                       ; $4CC7
    cp $ff                                        ; $4CC8
    jr z, jr_003_4cce                             ; $4CCA

    ld [de], a                                    ; $4CCC
    inc de                                        ; $4CCD

jr_003_4cce:
    dec b                                         ; $4CCE
    jr nz, jr_003_4cc3                            ; $4CCF

    ; Compact the timing bytes the same way: 0 is dropped, $FF is kept as 0, the rest filled with 0.
    ld hl, wAnimTiming                            ; $4CD1
    ld de, wAnimTiming                            ; $4CD4
    ld b, $2f                                     ; $4CD7

jr_003_4cd9:
    ld c, [hl]                                    ; $4CD9
    xor a                                         ; $4CDA
    ld [hl+], a                                   ; $4CDB
    ld a, c                                       ; $4CDC
    cp $ff                                        ; $4CDD
    jr nz, jr_003_4ce6                            ; $4CDF

    xor a                                         ; $4CE1
    ld [de], a                                    ; $4CE2
    inc de                                        ; $4CE3
    jr jr_003_4ceb                                ; $4CE4

jr_003_4ce6:
    and a                                         ; $4CE6
    jr z, jr_003_4ceb                             ; $4CE7

    ld [de], a                                    ; $4CE9
    inc de                                        ; $4CEA

jr_003_4ceb:
    dec b                                         ; $4CEB
    jr nz, jr_003_4cd9                            ; $4CEC

    ; Redraw the current entry and the fields.
    ld a, [wCurEntryIndex]                        ; $4CEE
    ld c, a                                       ; $4CF1
    ld b, $00                                     ; $4CF2
    ld hl, wAnimList                              ; $4CF4
    add hl, bc                                    ; $4CF7
    ld a, [hl]                                    ; $4CF8
    ld [wCurEntryValue], a                        ; $4CF9
    call AnimEd_StartDecorations                  ; $4CFC
    call AnimEd_DrawTimingMarkers                 ; $4CFF
    call AnimEd_LoadEntryThumb                    ; $4D02
    call AnimEd_ShowBorderDigits                  ; $4D05
    call AnimEd_ShowEntryValue                    ; $4D08
    call AnimEd_ShowEntryIndex                    ; $4D0B
    call AnimEd_ShowSpeed                         ; $4D0E
    call AnimEd_ShowLoopFlag                      ; $4D11
    set_state STATE_12_BROWSE                     ; $4D14
    ret                                           ; $4D19



; ================================================================================================================
; Mode12_State11_TestStart
; Animation editor state $11, TEST: the first entry below $FE (a photo) is the start, none: back to the grid; a
; loop starting there is armed (`wPlayLoopStart`, count 1); the editor's exit transition, then the player's screen
; (the animation's border, the photo tiles cleared, the STAT split at line $54), the first photo; state $12. The
; same start as the player's `Mode13_State03_PlayPrepare`.
; -- cross-references, generated from the code --
; Calls: AnimEd_LoadEntryPhoto, AnimEd_StartExitTransition, Border_LoadMap_LcdOff, Mem_CopyFromBank, Mem_Zero,
;     Pal_FadeIn
; Reads: wAnimBorder
; Writes: hFarcallAArg, hLcdcShadow, hLycShadowSplit1, hScxShadow, hScyShadow, hSplit1Latch, hStatHandlerIndex,
;     wBorderNumber (+ 8 more)
; Takes the address of: hStatShadow, wAnimList, wAnimTiming
; Listed in: Mode12_StateTable
; ================================================================================================================
; C: TEST: prepares the play variables and fades to the player screen
Mode12_State11_TestStart::
    ; Counters cleared; the first photo entry (below $FE); none: back to the grid.
    xor a                                         ; $4D1A
    ld [wPlayTick], a                             ; $4D1B
    ld [wPlayLoopCount], a                        ; $4D1E
    ld [wPlayDone], a                             ; $4D21
    ld hl, wAnimList                              ; $4D24
    ld b, $2f                                     ; $4D27

jr_003_4d29:
    ld a, [hl+]                                   ; $4D29
    cp $fe                                        ; $4D2A
    jr c, jr_003_4d37                             ; $4D2C

    dec b                                         ; $4D2E
    jr nz, jr_003_4d29                            ; $4D2F

    set_state STATE_12_BROWSE                     ; $4D31
    ret                                           ; $4D36


    ; Its position; a loop starting there is armed (count 1, flag 0), else the flag is set so that the next loop start
    ; arms itself.
jr_003_4d37:
    ld [wPlayEntry], a                            ; $4D37
    ld a, $2f                                     ; $4D3A
    sub b                                         ; $4D3C
    ld [wSpriteAnimTick + $a], a                  ; $4D3D
    ld c, a                                       ; $4D40
    ld b, $00                                     ; $4D41
    ld hl, wAnimTiming                            ; $4D43
    add hl, bc                                    ; $4D46
    bit 7, [hl]                                   ; $4D47
    jr z, jr_003_4d56                             ; $4D49

    ld [wPlayLoopStart], a                        ; $4D4B
    ld a, $01                                     ; $4D4E
    ld [wPlayLoopCount], a                        ; $4D50
    xor a                                         ; $4D53
    jr jr_003_4d58                                ; $4D54

jr_003_4d56:
    ld a, $01                                     ; $4D56

jr_003_4d58:
    ld [wPlayFlags], a                            ; $4D58

    ; The exit transition; the player's screen: palettes, scroll $10, the map, the photo tiles cleared, the
    ; animation's border.
    call AnimEd_StartExitTransition               ; $4D5B
    screen_off                                    ; $4D5E
    ld a, LCDCF_WIN9C00 | LCDCF_OBJON | LCDCF_BGON ; $4D64
    ldh [hLcdcShadow], a                          ; $4D66
    ld a, DMGPAL_0123_NORMAL                      ; $4D68
    ld [wPaletteTarget], a                        ; $4D6A
    ld [wPaletteTarget + $1], a                   ; $4D6D
    ld [wPaletteTarget + $2], a                   ; $4D70
    ld a, $10                                     ; $4D73
    ldh [hScxShadow], a                           ; $4D75
    ldh [hScyShadow], a                           ; $4D77
    farcopy Mem_CopyFromBank, Map_24_7C20_Mode12_State11_TestStart, $9800, $0400 ; $4D79
    ld hl, $8000                                  ; $4D87
    ld bc, $0500                                  ; $4D8A
    call Mem_Zero                                 ; $4D8D
    ld hl, $8800                                  ; $4D90
    ld bc, $0100                                  ; $4D93
    call Mem_Zero                                 ; $4D96
    ld hl, $9000                                  ; $4D99
    ld bc, $0800                                  ; $4D9C
    call Mem_Zero                                 ; $4D9F
    ld a, [wAnimBorder]                           ; $4DA2
    ld [wBorderNumber], a                         ; $4DA5
    ldh [hFarcallAArg], a                         ; $4DA8
    farcall Border_LoadMap_LcdOff                 ; $4DAA

    ; The STAT split at line $54 (handler 1), screen on, fade in, the first photo; state $12.
    ld a, $54                                     ; $4DB2
    ldh [hLycShadowSplit1], a                     ; $4DB4
    ldh [hSplit1Latch], a                         ; $4DB6
    ld hl, hStatShadow                            ; $4DB8
    set 6, [hl]                                   ; $4DBB
    ld hl, rIE                                    ; $4DBD
    set 1, [hl]                                   ; $4DC0
    ld a, $01                                     ; $4DC2
    ldh [hStatHandlerIndex], a                    ; $4DC4
    screen_on                                     ; $4DC6
    call Pal_FadeIn                               ; $4DCF
    call AnimEd_LoadEntryPhoto                    ; $4DD2
    next_state                                    ; $4DD5
    ret                                           ; $4DD9



; ================================================================================================================
; Mode12_State12_TestRun
; Animation editor state $12, one frame of TEST, the same stepping as the player's `Mode13_State04_PlayRun`: every
; speed + 1 frames the next entry, the loop ends sending the position back until their count, a wrap at entry 47
; only with the loop flag (else the test stops on the last photo), blank entries skipped, loop starts armed. B
; ends the test (state $13).
; -- cross-references, generated from the code --
; Calls: AnimEd_LoadEntryPhoto
; Reads: hKeysNewSticky, wAnimLoopFlag, wAnimSpeed, wPlayDone, wPlayLoopStart, wSpriteAnimTick
; Writes: wPlayEntry, wPlayLoopCount, wPlayLoopStart, wSpriteAnimTick
; Takes the address of: wAnimList, wAnimTiming, wPlayDone, wPlayFlags, wPlayLoopCount, wPlayTick
; Listed in: Mode12_StateTable
; ================================================================================================================
; C: TEST: steps the entries at the animation speed
Mode12_State12_TestRun::
    ; Stopped: only B is read.
    ld a, [wPlayDone]                             ; $4DDA
    and a                                         ; $4DDD
    jr nz, jr_003_4e5e                            ; $4DDE

    ; Every speed + 1 frames, the next entry.
    ld hl, wPlayTick                              ; $4DE0
    ld a, [wAnimSpeed]                            ; $4DE3
    sub [hl]                                      ; $4DE6
    jr nz, jr_003_4e5a                            ; $4DE7

    ld [hl], a                                    ; $4DE9
    ld b, $2f                                     ; $4DEA

    ; A loop's end (timing bit 6): back to the loop's start until the count (timing AND $3F) is reached; then the flag
    ; that re-arms loop starts, and on.
jr_003_4dec:
    ld a, [wSpriteAnimTick + $a]                  ; $4DEC
    ld c, a                                       ; $4DEF
    ld b, $00                                     ; $4DF0  B is reset on every pass (as in `Mode13_State04_PlayRun`): the count of 47 never bounds the search, which ends because state $11 found a photo.
    ld hl, wAnimTiming                            ; $4DF2
    add hl, bc                                    ; $4DF5
    bit 6, [hl]                                   ; $4DF6
    jr z, jr_003_4e11                             ; $4DF8

    ld a, [hl]                                    ; $4DFA
    and $3f                                       ; $4DFB
    ld hl, wPlayLoopCount                         ; $4DFD
    cp [hl]                                       ; $4E00
    jr z, jr_003_4e09                             ; $4E01

    inc [hl]                                      ; $4E03
    ld a, [wPlayLoopStart]                        ; $4E04
    jr jr_003_4e12                                ; $4E07

jr_003_4e09:
    ld hl, wPlayFlags                             ; $4E09
    set 0, [hl]                                   ; $4E0C
    ld a, [wSpriteAnimTick + $a]                  ; $4E0E

jr_003_4e11:
    inc a                                         ; $4E11

    ; Past entry 46: back to 0 with the loop flag, else the test stops.
jr_003_4e12:
    cp $2f                                        ; $4E12
    jr nz, jr_003_4e22                            ; $4E14

    ld a, [wAnimLoopFlag]                         ; $4E16
    and a                                         ; $4E19
    jr nz, jr_003_4e21                            ; $4E1A

    ld hl, wPlayDone                              ; $4E1C
    inc [hl]                                      ; $4E1F
    ret                                           ; $4E20


jr_003_4e21:
    xor a                                         ; $4E21

    ; A loop start (bit 7) with the flag set: armed, count 1.
jr_003_4e22:
    ld [wSpriteAnimTick + $a], a                  ; $4E22
    ld c, a                                       ; $4E25
    ld b, $00                                     ; $4E26
    ld hl, wAnimTiming                            ; $4E28
    add hl, bc                                    ; $4E2B
    bit 7, [hl]                                   ; $4E2C
    jr z, jr_003_4e41                             ; $4E2E

    ld hl, wPlayFlags                             ; $4E30
    bit 0, [hl]                                   ; $4E33
    jr z, jr_003_4e41                             ; $4E35

    res 0, [hl]                                   ; $4E37
    ld [wPlayLoopStart], a                        ; $4E39
    ld a, $01                                     ; $4E3C
    ld [wPlayLoopCount], a                        ; $4E3E

    ; The entry's photo; blank entries ($FE, $FF) skipped. The bound of 47 set in B is lost (`ld b, $00` on every
    ; pass), so the search ends only on a photo; TEST starts only when there is one.
jr_003_4e41:
    ld hl, wAnimList                              ; $4E41
    add hl, bc                                    ; $4E44
    ld a, [hl]                                    ; $4E45
    ld [wPlayEntry], a                            ; $4E46
    cp $fe                                        ; $4E49
    jr c, jr_003_4e55                             ; $4E4B

    dec b                                         ; $4E4D
    jr nz, jr_003_4dec                            ; $4E4E

    ld hl, wPlayDone                              ; $4E50
    inc [hl]                                      ; $4E53
    ret                                           ; $4E54


jr_003_4e55:
    call AnimEd_LoadEntryPhoto                    ; $4E55
    jr jr_003_4e5e                                ; $4E58

    ; Between entries: the tick counted.
jr_003_4e5a:
    ld hl, wPlayTick                              ; $4E5A
    inc [hl]                                      ; $4E5D

    ; B: the end of the test (state $13).
jr_003_4e5e:
    ldh a, [hKeysNewSticky]                       ; $4E5E
    bit PADB_B, a                                 ; $4E60
    ret z                                         ; $4E62

    next_state                                    ; $4E63
    ret                                           ; $4E67



; ================================================================================================================
; Mode12_State13_TestEnd
; Animation editor state $13: TEST ends, back to the editor screen.
; -- cross-references, generated from the code --
; Calls: AnimEd_DrawTimingMarkers, AnimEd_InitEditor, AnimEd_LoadEntryThumb, AnimEd_ShowBorderDigits,
;     AnimEd_ShowEntryIndex, AnimEd_ShowEntryValue, AnimEd_ShowSpeed, AnimEd_StartDecorations (+ 2 more)
; Writes: hLcdcShadow, hScxShadow, hScyShadow, hWxShadow, hWyShadow, wPaletteTarget
; Listed in: Mode12_StateTable
; ================================================================================================================
; C: TEST: returns to the editor screen
Mode12_State13_TestEnd::
    ; The player's raster split off, display and palettes of the editor.
    screen_off                                    ; $4E68
    stat_irq_off                                  ; $4E6E
    ld a, LCDCF_WIN9C00 | LCDCF_WINON | LCDCF_OBJON | LCDCF_BGON ; $4E78
    ldh [hLcdcShadow], a                          ; $4E7A
    ld a, DMGPAL_0123_NORMAL                      ; $4E7C
    ld [wPaletteTarget], a                        ; $4E7E
    ld [wPaletteTarget + $1], a                   ; $4E81
    ld a, $d2                                     ; $4E84
    ld [wPaletteTarget + $2], a                   ; $4E86
    xor a                                         ; $4E89
    ldh [hScxShadow], a                           ; $4E8A
    ld a, $10                                     ; $4E8C
    ldh [hScyShadow], a                           ; $4E8E
    ld a, $95                                     ; $4E90
    ldh [hWyShadow], a                            ; $4E92
    ld a, $07                                     ; $4E94

    ; Its graphics and its fields, as in state 0.
    ldh [hWxShadow], a                            ; $4E96
    farcopy Mem_CopyFromBank, Gfx_0C_4000_Mode12_State00_Init, $8000, $1800 ; $4E98
    farcopy Mem_CopyFromBank, Map_22_6B40_Mode12_State00_Init, $9800, $0400 ; $4EA6
    screen_on                                     ; $4EB4
    call AnimEd_InitEditor                        ; $4EBD
    call AnimEd_LoadEntryThumb                    ; $4EC0
    call AnimEd_ShowBorderDigits                  ; $4EC3
    call AnimEd_ShowEntryValue                    ; $4EC6

    ; The rest of the fields, fade in, back to browsing.
    call AnimEd_ShowEntryIndex                    ; $4EC9
    call AnimEd_ShowSpeed                         ; $4ECC
    call Pal_FadeIn                               ; $4ECF
    call AnimEd_StartDecorations                  ; $4ED2
    call AnimEd_DrawTimingMarkers                 ; $4ED5
    set_state STATE_12_BROWSE                     ; $4ED8
    ret                                           ; $4EDD



; ================================================================================================================
; Mode12_State14_SaveDialogOpen
; Animation editor state $14: the SAVE? dialog slides in.
; -- cross-references, generated from the code --
; Calls: AnimEd_WindowSlideOut, Oam_ClearShadow, Vram_CopyFromBank
; Writes: wSpriteAnimFrame, wSpriteAnimTick
; Listed in: Mode12_StateTable
; ================================================================================================================
; C: SAVE? dialog slides in
Mode12_State14_SaveDialogOpen::
    call Oam_ClearShadow                          ; $4EDE
    farcopy Vram_CopyFromBank, Gfx_0C_6180_Mode12_State14_SaveDialogOpen, $8c00, $03e0 ; $4EE1
    farcopy Vram_CopyFromBank, Map_27_7510_Mode12_State14_SaveDialogOpen, $9c00, $0120 ; $4EEF
    xor a                                         ; $4EFD
    ld [wSpriteAnimFrame + $b], a                 ; $4EFE
    ld [wSpriteAnimTick + $b], a                  ; $4F01
    ld de, Mode12_State14_SaveDialogOpen_4F0E     ; $4F04
    call AnimEd_WindowSlideOut                    ; $4F07
    next_state                                    ; $4F0A

; ================================================================================================================
; Mode12_State14_SaveDialogOpen_4F0E
; -- cross-references, generated from the code --
; Address taken by: Mode12_State14_SaveDialogOpen
; ================================================================================================================
Mode12_State14_SaveDialogOpen_4F0E:
    ret                                           ; $4F0E



; ================================================================================================================
; Mode12_State15_SaveDialogWait
; Animation editor state $15: waits for A or B.
; -- cross-references, generated from the code --
; Reads: hKeysNew
; Writes: wAbResult
; Listed in: Mode12_StateTable
; ================================================================================================================
; C: waits for A or B
Mode12_State15_SaveDialogWait::
    ldh a, [hKeysNew]                             ; $4F0F
    and PADF_A | PADF_B                           ; $4F11
    ret z                                         ; $4F13

    ld [wAbResult], a                             ; $4F14
    next_state                                    ; $4F17
    ret                                           ; $4F1B



; ================================================================================================================
; Mode12_State16_SaveDialogClose
; Animation editor state $16: A stores the animation list in SRAM (far call to bank 2).
; -- cross-references, generated from the code --
; Calls: AnimEd_WindowSlideIn, Settings_StoreAnimTranslated_Far, Vram_CopyFromBank
; Reads: wAbResult
; Writes: hFarcallAArg
; Listed in: Mode12_StateTable
; ================================================================================================================
; C: A: far call 02:4A07 stores the animation list
Mode12_State16_SaveDialogClose::
    ld de, Mode12_State16_SaveDialogClose_4F53    ; $4F1C
    call AnimEd_WindowSlideIn                     ; $4F1F
    farcopy Vram_CopyFromBank, Gfx_0C_4C60_Mode12_State16_SaveDialogClose, $8c60, $0370 ; $4F22
    farcopy Vram_CopyFromBank, Gfx_0C_4600_Mode12_State16_SaveDialogClose, $8600, $01f0 ; $4F30
    ld a, [wAbResult]                             ; $4F3E
    bit 0, a                                      ; $4F41
    jr z, jr_003_4f4f                             ; $4F43

    ldh [hFarcallAArg], a                         ; $4F45
    farcall Settings_StoreAnimTranslated_Far      ; $4F47

jr_003_4f4f:
    next_state                                    ; $4F4F

; ================================================================================================================
; Mode12_State16_SaveDialogClose_4F53
; -- cross-references, generated from the code --
; Address taken by: Mode12_State16_SaveDialogClose
; ================================================================================================================
Mode12_State16_SaveDialogClose_4F53:
    ret                                           ; $4F53



; ================================================================================================================
; Mode12_State17_ExitDialogOpen
; Animation editor state $17: the exit dialog slides in.
; -- cross-references, generated from the code --
; Calls: AnimEd_WindowSlideOut, Oam_ClearShadow, Vram_CopyFromBank
; Writes: wSpriteAnimFrame, wSpriteAnimTick
; Listed in: Mode12_StateTable
; ================================================================================================================
; C: exit dialog slides in
Mode12_State17_ExitDialogOpen::
    call Oam_ClearShadow                          ; $4F54
    farcopy Vram_CopyFromBank, Gfx_0C_6730_Mode12_State17_ExitDialogOpen, $8c00, $0380 ; $4F57
    farcopy Vram_CopyFromBank, Map_27_6E50_Mode12_State17_ExitDialogOpen, $9c00, $0120 ; $4F65
    xor a                                         ; $4F73
    ld [wSpriteAnimFrame + $b], a                 ; $4F74
    ld [wSpriteAnimTick + $b], a                  ; $4F77
    ld de, Mode12_State17_ExitDialogOpen_4F84     ; $4F7A
    call AnimEd_WindowSlideOut                    ; $4F7D
    next_state                                    ; $4F80

; ================================================================================================================
; Mode12_State17_ExitDialogOpen_4F84
; -- cross-references, generated from the code --
; Address taken by: Mode12_State17_ExitDialogOpen
; ================================================================================================================
Mode12_State17_ExitDialogOpen_4F84:
    ret                                           ; $4F84



; ================================================================================================================
; Mode12_State18_ExitDialogWait
; Animation editor state $18: waits for A or B.
; -- cross-references, generated from the code --
; Reads: hKeysNew
; Writes: wAbResult
; Listed in: Mode12_StateTable
; ================================================================================================================
; C: waits for A or B
Mode12_State18_ExitDialogWait::
    ldh a, [hKeysNew]                             ; $4F85
    and PADF_A | PADF_B                           ; $4F87
    ret z                                         ; $4F89

    ld [wAbResult], a                             ; $4F8A
    next_state                                    ; $4F8D
    ret                                           ; $4F91



; ================================================================================================================
; Mode12_State19_ExitDialogClose
; Animation editor state $19: A leaves the editor, B goes back to browsing.
; -- cross-references, generated from the code --
; Calls: AnimEd_WindowSlideIn, Vram_CopyFromBank
; Reads: wAbResult
; Listed in: Mode12_StateTable
; ================================================================================================================
; C: A: leaves the editor (state 05); B: back to browsing
Mode12_State19_ExitDialogClose::
    ld de, Mode12_State19_ExitDialogClose_4FC6    ; $4F92
    call AnimEd_WindowSlideIn                     ; $4F95
    farcopy Vram_CopyFromBank, Gfx_0C_4C60_Mode12_State16_SaveDialogClose, $8c60, $0370 ; $4F98
    farcopy Vram_CopyFromBank, Gfx_0C_4600_Mode12_State16_SaveDialogClose, $8600, $01f0 ; $4FA6
    ld a, [wAbResult]                             ; $4FB4
    bit 0, a                                      ; $4FB7
    jr z, jr_003_4fc1                             ; $4FB9

    set_state STATE_12_EXIT                       ; $4FBB
    ret                                           ; $4FC0


jr_003_4fc1:
    set_state STATE_12_BROWSE                     ; $4FC1

; ================================================================================================================
; Mode12_State19_ExitDialogClose_4FC6
; -- cross-references, generated from the code --
; Address taken by: Mode12_State19_ExitDialogClose
; ================================================================================================================
Mode12_State19_ExitDialogClose_4FC6:
    ret                                           ; $4FC6



; ================================================================================================================
; Mode12_State1A_ClearDialogOpen
; Animation editor state $1A: the CLEAR dialog slides in.
; -- cross-references, generated from the code --
; Calls: AnimEd_WindowSlideOut, Oam_ClearShadow, Vram_CopyFromBank
; Writes: wSpriteAnimFrame, wSpriteAnimTick
; Listed in: Mode12_StateTable
; ================================================================================================================
; C: CLEAR dialog slides in
Mode12_State1A_ClearDialogOpen::
    call Oam_ClearShadow                          ; $4FC7
    farcopy Vram_CopyFromBank, Gfx_0C_6560_Mode12_State1A_ClearDialogOpen, $8c00, $0370 ; $4FCA
    farcopy Vram_CopyFromBank, Map_27_7870_Mode12_State1A_ClearDialogOpen, $9c00, $0120 ; $4FD8
    xor a                                         ; $4FE6
    ld [wSpriteAnimFrame + $c], a                 ; $4FE7
    ld [wSpriteAnimTick + $c], a                  ; $4FEA
    ld de, Mode12_State1A_ClearDialogOpen_4FF7    ; $4FED
    call AnimEd_WindowSlideOut                    ; $4FF0
    next_state                                    ; $4FF3

; ================================================================================================================
; Mode12_State1A_ClearDialogOpen_4FF7
; -- cross-references, generated from the code --
; Address taken by: Mode12_State1A_ClearDialogOpen
; ================================================================================================================
Mode12_State1A_ClearDialogOpen_4FF7:
    ret                                           ; $4FF7



; ================================================================================================================
; Mode12_State1B_ClearDialogWait
; Animation editor state $1B: waits for A or B.
; -- cross-references, generated from the code --
; Reads: hKeysNew
; Writes: wAbResult
; Listed in: Mode12_StateTable
; ================================================================================================================
; C: waits for A or B
Mode12_State1B_ClearDialogWait::
    ldh a, [hKeysNew]                             ; $4FF8
    and PADF_A | PADF_B                           ; $4FFA
    ret z                                         ; $4FFC

    ld [wAbResult], a                             ; $4FFD
    next_state                                    ; $5000
    ret                                           ; $5004



; ================================================================================================================
; Mode12_State1C_ClearDialogClose
; Animation editor state $1C: A clears all (state $0F).
; -- cross-references, generated from the code --
; Calls: AnimEd_WindowSlideIn, Vram_CopyFromBank
; Reads: wAbResult
; Listed in: Mode12_StateTable
; ================================================================================================================
; C: A: state 0F (clear all)
Mode12_State1C_ClearDialogClose::
    ld de, Mode12_State1C_ClearDialogClose_5039   ; $5005
    call AnimEd_WindowSlideIn                     ; $5008
    farcopy Vram_CopyFromBank, Gfx_0C_4C60_Mode12_State16_SaveDialogClose, $8c60, $0370 ; $500B
    farcopy Vram_CopyFromBank, Gfx_0C_4600_Mode12_State16_SaveDialogClose, $8600, $01f0 ; $5019
    ld a, [wAbResult]                             ; $5027
    bit 0, a                                      ; $502A
    jr z, jr_003_5034                             ; $502C

    set_state STATE_12_CLEAR_ALL                  ; $502E
    ret                                           ; $5033


jr_003_5034:
    set_state STATE_12_BROWSE                     ; $5034

; ================================================================================================================
; Mode12_State1C_ClearDialogClose_5039
; -- cross-references, generated from the code --
; Address taken by: Mode12_State1C_ClearDialogClose
; ================================================================================================================
Mode12_State1C_ClearDialogClose_5039:
    ret                                           ; $5039



; ================================================================================================================
; Mode12_State1D_SortDialogOpen
; Animation editor state $1D: the SORT dialog (CANCEL / Normal / Shuffle) slides in.
; -- cross-references, generated from the code --
; Calls: AnimEd_WindowSlideOut, Oam_ClearShadow, Vram_CopyFromBank
; Writes: wAutofillMode, wSpriteAnimFrame, wSpriteAnimTick
; Listed in: Mode12_StateTable
; ================================================================================================================
; C: SORT dialog (CANCEL / Normal / Shuffle) slides in
Mode12_State1D_SortDialogOpen::
    call Oam_ClearShadow                          ; $503A
    farcopy Vram_CopyFromBank, Gfx_0C_6C30_Mode12_State1D_SortDialogOpen, $8c70, $0370 ; $503D
    farcopy Vram_CopyFromBank, Gfx_0C_6FA0_Mode12_State1D_SortDialogOpen, $8570, $0290 ; $504B
    farcopy Vram_CopyFromBank, Map_27_6D30_Mode12_State1D_SortDialogOpen, $9c00, $0120 ; $5059
    xor a                                         ; $5067
    ld [wAutofillMode], a                         ; $5068
    ld [wSpriteAnimFrame + $d], a                 ; $506B
    ld [wSpriteAnimTick + $d], a                  ; $506E
    ld de, AnimEd_SortChoiceCursor                ; $5071
    call AnimEd_WindowSlideOut                    ; $5074
    next_state                                    ; $5077
    ret                                           ; $507B



; ================================================================================================================
; Mode12_State1E_SortDialogWait
; Animation editor state $1E: Left / Right pick the fill mode.
; -- cross-references, generated from the code --
; Calls: AnimEd_SortChoiceCursor, AnimEd_SortChoiceMove, Snd_Sfx1
; Reads: hKeysNew
; Writes: wAbResult
; Listed in: Mode12_StateTable
; ================================================================================================================
; C: Left / Right picks the autofill mode
Mode12_State1E_SortDialogWait::
    ; Not before the cursor has settled.
    call AnimEd_SortChoiceMove                    ; $507C
    call AnimEd_SortChoiceCursor                  ; $507F
    ret c                                         ; $5082

    ; A or B: the answer is kept for the next state (only A has a sound here).
    ldh a, [hKeysNew]                             ; $5083
    and PADF_A | PADF_B                           ; $5085
    ret z                                         ; $5087

    push af                                       ; $5088
    bit 0, a                                      ; $5089
    ld a, SFX1_KEY_A                              ; $508B
    call nz, Snd_Sfx1                             ; $508D
    pop af                                        ; $5090
    ld [wAbResult], a                             ; $5091
    next_state                                    ; $5094
    ret                                           ; $5098



; ================================================================================================================
; AnimEd_SortChoiceMove
; Animation editor (mode $12): Left / Right changes autofill_mode 0..2.
; -- cross-references, generated from the code --
; Called by: Mode12_State1E_SortDialogWait
; Reads: hKeysNew, wAutofillMode
; Writes: wAutofillMode
; ================================================================================================================
; C: Left / Right changes autofill_mode 0..2
AnimEd_SortChoiceMove::
    ; Left: one down, not under 0.
    ldh a, [hKeysNew]                             ; $5099
    ld b, a                                       ; $509B
    ld a, [wAutofillMode]                         ; $509C
    bit 5, b                                      ; $509F
    jr z, jr_003_50a8                             ; $50A1

    and a                                         ; $50A3
    ret z                                         ; $50A4

    dec a                                         ; $50A5
    jr jr_003_50af                                ; $50A6

    ; Right: one up, not over the last choice.
jr_003_50a8:
    bit 4, b                                      ; $50A8
    ret z                                         ; $50AA

    cp $02                                        ; $50AB
    ret z                                         ; $50AD

    inc a                                         ; $50AE

    ; Stored, with the key's sound.
jr_003_50af:
    ld [wAutofillMode], a                         ; $50AF
    play_sfx1 SFX1_CONFIRM                        ; $50B2
    ret                                           ; $50B9



; ================================================================================================================
; AnimEd_SortChoiceCursor
; Animation editor (mode $12): Draws the sort dialog cursor.
; -- cross-references, generated from the code --
; Called by: Mode12_State1E_SortDialogWait
; Calls: Oam_AddMeta_B01_4000
; Reads: hWyShadow, wAutofillMode, wSpriteAnimFrame, wSpriteAnimTick
; Writes: wSpriteAnimTick
; Takes the address of: wSpriteAnimFrame
; Address taken by: Mode12_State1D_SortDialogOpen, Mode12_State1F_SortDialogClose
; ================================================================================================================
; C: draws the sort dialog cursor. L3 pass: executed in BGB in 3 replay(s) of the organic corpus, modes 12
; (roms/jp_rev_a/experiments/l3_names/)
AnimEd_SortChoiceCursor::
    ; A new choice restarts the animation.
    ld a, [wAutofillMode]                         ; $50BA
    ld hl, wSpriteAnimFrame + $d                  ; $50BD
    cp [hl]                                       ; $50C0
    jr z, jr_003_50c8                             ; $50C1

    ld [hl], a                                    ; $50C3
    xor a                                         ; $50C4
    ld [wSpriteAnimTick + $d], a                  ; $50C5

    ; For 6 frames: the first picture, carry set (keys ignored).
jr_003_50c8:
    ld a, [wSpriteAnimTick + $d]                  ; $50C8
    cp $06                                        ; $50CB
    jr z, jr_003_50ea                             ; $50CD

    inc a                                         ; $50CF
    ld [wSpriteAnimTick + $d], a                  ; $50D0
    ldh a, [hWyShadow]                            ; $50D3
    add $2b                                       ; $50D5
    ld c, a                                       ; $50D7
    ld b, $50                                     ; $50D8
    ld a, [wSpriteAnimFrame + $d]                 ; $50DA
    ld e, a                                       ; $50DD
    ld d, $00                                     ; $50DE
    ld hl, AnimEd_SortChoiceCursor_Tbl5101        ; $50E0
    add hl, de                                    ; $50E3
    ld a, [hl]                                    ; $50E4
    call Oam_AddMeta_B01_4000                     ; $50E5
    scf                                           ; $50E8
    ret                                           ; $50E9


    ; Then the second one, no carry.
jr_003_50ea:
    ldh a, [hWyShadow]                            ; $50EA
    add $2b                                       ; $50EC
    ld c, a                                       ; $50EE
    ld b, $50                                     ; $50EF
    ld a, [wSpriteAnimFrame + $d]                 ; $50F1
    ld e, a                                       ; $50F4
    ld d, $00                                     ; $50F5
    ld hl, AnimEd_SortChoiceCursor_Tbl5104        ; $50F7
    add hl, de                                    ; $50FA
    ld a, [hl]                                    ; $50FB
    call Oam_AddMeta_B01_4000                     ; $50FC
    and a                                         ; $50FF
    ret                                           ; $5100



; ================================================================================================================
; AnimEd_SortChoiceCursor_Tbl5101
; -- cross-references, generated from the code --
; Data: 3 bytes
; Shown on: mode $12 state $1D (Slide-show / animation editor - sort dialog open), mode $12 state $1E (Slide-show
;     / animation editor - sort dialog wait), mode $12 state $1F (Slide-show / animation editor - sort dialog
;     close)
; Address taken by: AnimEd_SortChoiceCursor
; ================================================================================================================
; C: auto: 3 bytes, bytes; referenced by AnimEd_SortChoiceCursor. L3 pass: read in BGB in 3 replay(s) of the organic
; corpus, modes 12 (roms/jp_rev_a/experiments/l3_names/)
AnimEd_SortChoiceCursor_Tbl5101::
    db $9c, $98, $9a


; ================================================================================================================
; AnimEd_SortChoiceCursor_Tbl5104
; -- cross-references, generated from the code --
; Data: 3 bytes
; Shown on: mode $12 state $1D (Slide-show / animation editor - sort dialog open), mode $12 state $1E (Slide-show
;     / animation editor - sort dialog wait), mode $12 state $1F (Slide-show / animation editor - sort dialog
;     close)
; Address taken by: AnimEd_SortChoiceCursor
; ================================================================================================================
; C: auto: 3 bytes, bytes; referenced by AnimEd_SortChoiceCursor. L3 pass: read in BGB in 3 replay(s) of the organic
; corpus, modes 12 (roms/jp_rev_a/experiments/l3_names/)
AnimEd_SortChoiceCursor_Tbl5104::
    db $97, $99, $9b


; ================================================================================================================
; Mode12_State1F_SortDialogClose
; Animation editor state $1F: A fills the list in the chosen order.
; -- cross-references, generated from the code --
; Calls: AnimEd_DrawTimingMarkers, AnimEd_LoadEntryThumb, AnimEd_ShowBorderDigits, AnimEd_ShowEntryIndex,
;     AnimEd_ShowEntryValue, AnimEd_ShowLoopFlag, AnimEd_ShowSpeed, AnimEd_ShuffleList (+ 3 more)
; Reads: wAbResult, wAutofillMode, wCurEntryIndex, wPhotoCount
; Writes: wCurEntryValue
; Takes the address of: wAnimList, wDirtyFlag
; Listed in: Mode12_StateTable
; ================================================================================================================
; C: A: fills the list with 0
Mode12_State1F_SortDialogClose::
    ld de, AnimEd_SortChoiceCursor                ; $5107

    ; The window slides away; the editor's tiles back.
    call AnimEd_WindowSlideIn                     ; $510A
    farcopy Vram_CopyFromBank, Gfx_0C_4C60_Mode12_State16_SaveDialogClose, $8c60, $0370 ; $510D
    farcopy Vram_CopyFromBank, Gfx_0C_4500_Mode12_State1F_SortDialogClose, $8500, $0300 ; $511B

    ; A with an order chosen and photos in the album: fill the list from the current entry.
    ld a, [wAbResult]                             ; $5129
    bit 0, a                                      ; $512C
    jr z, jr_003_519b                             ; $512E

    ld a, [wAutofillMode]                         ; $5130
    and a                                         ; $5133
    jr z, jr_003_519b                             ; $5134

    ld a, [wCurEntryIndex]                        ; $5136
    ld c, a                                       ; $5139
    ld b, $00                                     ; $513A
    ld hl, wAnimList                              ; $513C
    add hl, bc                                    ; $513F
    ld a, [wPhotoCount]                           ; $5140
    and a                                         ; $5143
    jr z, jr_003_519b                             ; $5144

    ld b, a                                       ; $5146
    add c                                         ; $5147

    ; The number of entries left to the end of the 47.
    cp $30                                        ; $5148
    jr c, jr_003_5152                             ; $514A

    sub $2f                                       ; $514C
    cpl                                           ; $514E
    inc a                                         ; $514F
    add b                                         ; $5150
    ld b, a                                       ; $5151

jr_003_5152:
    push bc                                       ; $5152
    xor a                                         ; $5153

jr_003_5154:
    ld [hl+], a                                   ; $5154
    inc a                                         ; $5155
    dec b                                         ; $5156
    jr nz, jr_003_5154                            ; $5157

    pop bc                                        ; $5159
    ld a, [wAutofillMode]                         ; $515A
    cp $02                                        ; $515D
    call z, AnimEd_ShuffleList                    ; $515F
    ld a, [wCurEntryIndex]                        ; $5162
    ld c, a                                       ; $5165
    ld b, $00                                     ; $5166
    ld hl, wAnimList                              ; $5168
    add hl, bc                                    ; $516B
    ld a, [hl]                                    ; $516C
    ld [wCurEntryValue], a                        ; $516D
    farcopy Vram_CopyFromBank, Map_22_6B40_Mode12_State00_Init, $9800, $0400 ; $5170
    call AnimEd_StartDecorations                  ; $517E
    call AnimEd_DrawTimingMarkers                 ; $5181
    call AnimEd_LoadEntryThumb                    ; $5184
    call AnimEd_ShowBorderDigits                  ; $5187
    call AnimEd_ShowEntryValue                    ; $518A
    call AnimEd_ShowEntryIndex                    ; $518D
    call AnimEd_ShowSpeed                         ; $5190
    call AnimEd_ShowLoopFlag                      ; $5193
    ld hl, wDirtyFlag                             ; $5196
    set 0, [hl]                                   ; $5199

jr_003_519b:
    set_state STATE_12_BROWSE                     ; $519B
    ret                                           ; $51A0



; ================================================================================================================
; AnimEd_ShuffleList
; Animation editor (mode $12): 10 random swaps within B entries starting at the cursor.
; -- cross-references, generated from the code --
; Called by: Mode12_State1F_SortDialogClose
; Calls: Rng_Scaled
; Reads: hScratchA, hScratchB, wCurEntryIndex
; Writes: hScratchA, hScratchB
; Takes the address of: wAnimList
; ================================================================================================================
; C: 10 random swaps within B entries starting at the cursor
AnimEd_ShuffleList::
    ; B entries from the cursor on, 10 swaps.
    ld a, b                                       ; $51A1
    ldh [hScratchA], a                            ; $51A2
    ld a, [wCurEntryIndex]                        ; $51A4
    ldh [hScratchB], a                            ; $51A7
    ld b, $0a                                     ; $51A9

    ; Two random places in the range (they may be the same).
jr_003_51ab:
    push bc                                       ; $51AB
    ldh a, [hScratchA]                            ; $51AC
    call Rng_Scaled                               ; $51AE
    ld e, a                                       ; $51B1
    ldh a, [hScratchB]                            ; $51B2
    add e                                         ; $51B4
    ld e, a                                       ; $51B5
    ld d, $00                                     ; $51B6
    ldh a, [hScratchA]                            ; $51B8
    call Rng_Scaled                               ; $51BA
    ld c, a                                       ; $51BD
    ldh a, [hScratchB]                            ; $51BE
    add c                                         ; $51C0
    ld c, a                                       ; $51C1
    ld b, $00                                     ; $51C2
    ld hl, wAnimList                              ; $51C4

    ; Their entries exchanged.
    add hl, de                                    ; $51C7
    ld a, [hl]                                    ; $51C8
    push hl                                       ; $51C9
    ld hl, wAnimList                              ; $51CA
    add hl, bc                                    ; $51CD
    ld c, [hl]                                    ; $51CE
    ld [hl], a                                    ; $51CF
    pop hl                                        ; $51D0
    ld [hl], c                                    ; $51D1
    pop bc                                        ; $51D2
    dec b                                         ; $51D3
    jr nz, jr_003_51ab                            ; $51D4

    ret                                           ; $51D6



; ================================================================================================================
; Mode12_State20_BorderRow
; Animation editor state $20: the cursor on the border indicator; A opens the border picker.
; -- cross-references, generated from the code --
; Calls: AnimEd_ClearSparks, AnimEd_DrawBorderHand, AnimEd_DrawEntryCursor, AnimEd_UpdateSparks, Vram_CopyFromBank
; Reads: hKeysNew, wAnimBorder, wDirtyFlag
; Writes: wBorderNumber, wSubstate
; Listed in: Mode12_StateTable
; ================================================================================================================
; C: cursor on the border indicator: A opens the border picker
Mode12_State20_BorderRow::
    ; A: the border picker, on the animation's border.
    call AnimEd_DrawEntryCursor                   ; $51D7
    call AnimEd_UpdateSparks                      ; $51DA
    call AnimEd_DrawBorderHand                    ; $51DD
    ldh a, [hKeysNew]                             ; $51E0
    bit PADB_A, a                                 ; $51E2
    jr z, jr_003_51fb                             ; $51E4

    screen_off                                    ; $51E6
    ld a, [wAnimBorder]                           ; $51EC
    ld [wBorderNumber], a                         ; $51EF
    xor a                                         ; $51F2
    ld [wSubstate], a                             ; $51F3
    next_state                                    ; $51F6
    ret                                           ; $51FA


    ; Down: the two highlights change place, to the speed.
jr_003_51fb:
    bit 7, a                                      ; $51FB
    jr z, jr_003_5221                             ; $51FD

    farcopy Vram_CopyFromBank, Gfx_0C_5D70_Mode12_State01_Browse, $8950, $0030 ; $51FF
    farcopy Vram_CopyFromBank, Gfx_0C_4920_Mode12_State20_BorderRow, $8920, $0030 ; $520D
    set_state STATE_12_EDIT_SPEED                 ; $521B
    ret                                           ; $5220


    ; Select: the tools.
jr_003_5221:
    bit 2, a                                      ; $5221
    jr z, jr_003_522b                             ; $5223

    set_state STATE_12_TOOLS_OPEN                 ; $5225
    ret                                           ; $522A


    ; B: the exit, through the save question when something has changed.
jr_003_522b:
    bit 1, a                                      ; $522B
    ret z                                         ; $522D

    call AnimEd_ClearSparks                       ; $522E
    ld a, [wDirtyFlag]                            ; $5231
    and a                                         ; $5234
    jr nz, jr_003_523d                            ; $5235

    set_state STATE_12_EXIT                       ; $5237
    ret                                           ; $523C


jr_003_523d:
    set_state STATE_12_SAVE_DIALOG_OPEN           ; $523D
    ret                                           ; $5242



; ================================================================================================================
; AnimEd_DrawBorderHand
; Animation editor (mode $12): Animated hand beside the border digits.
; -- cross-references, generated from the code --
; Called by: Mode12_State20_BorderRow
; Calls: Oam_AddMeta_B01_4000
; Reads: wSpriteAnimFrame, wSpriteAnimTick
; Writes: wSpriteAnimFrame, wSpriteAnimTick
; ================================================================================================================
; C: animated hand beside the border digits. L3 pass: executed in BGB in 7 replay(s) of the organic corpus, modes 12
; (roms/jp_rev_a/experiments/l3_names/)
AnimEd_DrawBorderHand::
    ; The meta-sprite of the current frame; $FF draws nothing.
    ld a, [wSpriteAnimFrame + $4]                 ; $5243
    sla a                                         ; $5246
    ld e, a                                       ; $5248
    ld d, $00                                     ; $5249
    ld hl, AnimEd_DrawBorderHand_Gfx527A          ; $524B
    add hl, de                                    ; $524E
    ld a, [hl+]                                   ; $524F
    ld bc, $9428                                  ; $5250
    push hl                                       ; $5253
    cp $ff                                        ; $5254
    jr z, jr_003_525b                             ; $5256

    call Oam_AddMeta_B01_4000                     ; $5258

    ; The frame's duration (second byte) is over: next of 3 frames.
jr_003_525b:
    pop hl                                        ; $525B
    ld a, [wSpriteAnimTick + $4]                  ; $525C
    cp [hl]                                       ; $525F
    jr nz, jr_003_5272                            ; $5260

    ld a, [wSpriteAnimFrame + $4]                 ; $5262
    inc a                                         ; $5265
    cp $03                                        ; $5266
    jr c, jr_003_526b                             ; $5268

    xor a                                         ; $526A

jr_003_526b:
    ld [wSpriteAnimFrame + $4], a                 ; $526B
    xor a                                         ; $526E
    ld [wSpriteAnimTick + $4], a                  ; $526F

    ; One more tick.
jr_003_5272:
    ld a, [wSpriteAnimTick + $4]                  ; $5272
    inc a                                         ; $5275
    ld [wSpriteAnimTick + $4], a                  ; $5276
    ret                                           ; $5279



; ================================================================================================================
; AnimEd_DrawBorderHand_Gfx527A
; -- cross-references, generated from the code --
; Data: 8 bytes
; Shown on: mode $12 state $20 (Slide-show / animation editor - border row)
; Address taken by: AnimEd_DrawBorderHand
; ================================================================================================================
; C: auto: 8 bytes, tile data; referenced by AnimEd_DrawBorderHand. L3 pass: read in BGB in 7 replay(s) of the organic
; corpus, modes 12 (roms/jp_rev_a/experiments/l3_names/)
AnimEd_DrawBorderHand_Gfx527A::
    db $6e, $04, $6f, $04, $70, $07, $ff, $0a


; ================================================================================================================
; Mode12_State21_FarBorderPicker
; Animation editor state $21: the border picker (far call to bank 8).
; -- cross-references, generated from the code --
; Calls: BorderPicker_Far
; Writes: hFarcallAArg
; Listed in: Mode12_StateTable
; ================================================================================================================
; C: far call 08:4DF2
Mode12_State21_FarBorderPicker::
    ldh [hFarcallAArg], a                         ; $5282
    farcall BorderPicker_Far                      ; $5284
    ret                                           ; $528C



; ================================================================================================================
; Mode12_State22_BorderPickerReturn
; Animation editor state $22: keeps the picked border and rebuilds the editor screen.
; -- cross-references, generated from the code --
; Calls: AnimEd_DrawTimingMarkers, AnimEd_LoadEntryThumb, AnimEd_LoadMenuTiles, AnimEd_ShowBorderDigits,
;     AnimEd_ShowEntryIndex, AnimEd_ShowEntryValue, AnimEd_ShowSpeed, AnimEd_StartDecorations (+ 2 more)
; Reads: wBorderNumber
; Writes: hLcdcShadow, hScxShadow, hScyShadow, hWxShadow, hWyShadow, wPaletteTarget
; Takes the address of: wAnimBorder, wDirtyFlag
; Listed in: Mode12_StateTable
; ================================================================================================================
; C: stores the picked border and rebuilds the editor screen
Mode12_State22_BorderPickerReturn::
    ; A different border is a change to save.
    ld a, [wBorderNumber]                         ; $528D
    ld hl, wAnimBorder                            ; $5290
    cp [hl]                                       ; $5293
    jr z, jr_003_529c                             ; $5294

    ld [hl], a                                    ; $5296
    ld hl, wDirtyFlag                             ; $5297
    set 0, [hl]                                   ; $529A

    ; Display, palettes, scroll and graphics of the editor, as in state 0.
jr_003_529c:
    ld a, LCDCF_WIN9C00 | LCDCF_WINON | LCDCF_OBJON | LCDCF_BGON ; $529C
    ldh [hLcdcShadow], a                          ; $529E
    ld a, DMGPAL_0123_NORMAL                      ; $52A0
    ld [wPaletteTarget], a                        ; $52A2
    ld [wPaletteTarget + $1], a                   ; $52A5
    ld a, $d2                                     ; $52A8
    ld [wPaletteTarget + $2], a                   ; $52AA
    xor a                                         ; $52AD
    ldh [hScxShadow], a                           ; $52AE
    ld a, $10                                     ; $52B0
    ldh [hScyShadow], a                           ; $52B2
    ld a, $95                                     ; $52B4
    ldh [hWyShadow], a                            ; $52B6
    ld a, $07                                     ; $52B8
    ldh [hWxShadow], a                            ; $52BA
    farcopy Mem_CopyFromBank, Gfx_0C_4000_Mode12_State00_Init, $8000, $1800 ; $52BC

    ; The map, and the highlight left on the border.
    farcopy Mem_CopyFromBank, Map_22_6B40_Mode12_State00_Init, $9800, $0400 ; $52CA
    farcopy Mem_CopyFromBank, Gfx_0C_5D40_Mode12_State22_BorderPickerReturn, $8920, $0030 ; $52D8
    farcopy Mem_CopyFromBank, Gfx_0C_5DA0_Mode12_State01_Browse, $88c0, $0060 ; $52E6
    screen_on                                     ; $52F4
    call AnimEd_LoadEntryThumb                    ; $52FD
    call AnimEd_ShowBorderDigits                  ; $5300
    call AnimEd_ShowEntryValue                    ; $5303
    call AnimEd_ShowEntryIndex                    ; $5306

    ; The rest of the fields, fade in.
    call AnimEd_ShowSpeed                         ; $5309
    call AnimEd_LoadMenuTiles                     ; $530C
    call Pal_FadeIn                               ; $530F
    call AnimEd_StartDecorations                  ; $5312
    call AnimEd_DrawTimingMarkers                 ; $5315
    set_state STATE_12_BORDER_ROW                 ; $5318
    ret                                           ; $531D



; ================================================================================================================
; AnimEd_LoadEntryPhoto
; Animation editor (mode $12): Loads the photo of play_entry into VRAM (far 02:5110).
; -- cross-references, generated from the code --
; Called by: Mode12_State11_TestStart, Mode12_State12_TestRun, Mode13_State03_PlayPrepare, Mode13_State04_PlayRun
; Calls: Photo_LoadToVram_Far
; Reads: wPlayEntry
; Writes: hFarcallAArg
; ================================================================================================================
; C: loads the photo of play_entry into VRAM (far 02:5110)
AnimEd_LoadEntryPhoto::
    ld a, [wPlayEntry]                            ; $531E
    cp $fe                                        ; $5321
    ret nc                                        ; $5323

    bit 7, a                                      ; $5324
    jr z, jr_003_532c                             ; $5326

    res 7, a                                      ; $5328
    add $1e                                       ; $532A

jr_003_532c:
    ldh [hFarcallAArg], a                         ; $532C
    farcall Photo_LoadToVram_Far                  ; $532E
    ret                                           ; $5336



; ================================================================================================================
; AnimEd_DrawTimingMarkers
; Animation editor (mode $12): Draws the timing / loop markers of the 47 entries on the grid.
; -- cross-references, generated from the code --
; Called by: Mode12_State00_Init, Mode12_State0B_RangeSelect, Mode12_State0F_ClearAll, Mode12_State10_Pack,
;     Mode12_State13_TestEnd, Mode12_State1F_SortDialogClose, Mode12_State22_BorderPickerReturn
; Calls: AnimEd_PutGridTile
; Takes the address of: wAnimTiming
; ================================================================================================================
; C: draws the timing / loop markers of the 47 entries on the grid
AnimEd_DrawTimingMarkers::
    ld hl, wAnimTiming                            ; $5337

    ; For the 47 entries: tile $5C for a plain entry.
    ld bc, $002f                                  ; $533A

jr_003_533d:
    ld a, [hl+]                                   ; $533D
    bit 7, a                                      ; $533E
    jr nz, jr_003_534f                            ; $5340

    ld a, b                                       ; $5342
    ld e, $5c                                     ; $5343
    push hl                                       ; $5345
    call AnimEd_PutGridTile                       ; $5346
    pop hl                                        ; $5349
    inc b                                         ; $534A
    dec c                                         ; $534B
    jr nz, jr_003_533d                            ; $534C

    ret                                           ; $534E


jr_003_534f:
    ld a, b                                       ; $534F

    ; Bit 7 opens a loop (tile $A4); the entries inside get $A5 until the one with bit 6, which closes it ($A6).
    ld e, $a4                                     ; $5350
    push hl                                       ; $5352
    call AnimEd_PutGridTile                       ; $5353
    pop hl                                        ; $5356
    inc b                                         ; $5357
    dec c                                         ; $5358

jr_003_5359:
    ld a, [hl+]                                   ; $5359
    bit 6, a                                      ; $535A
    jr nz, jr_003_536a                            ; $535C

    ld a, b                                       ; $535E
    ld e, $a5                                     ; $535F
    push hl                                       ; $5361
    call AnimEd_PutGridTile                       ; $5362
    pop hl                                        ; $5365
    inc b                                         ; $5366
    dec c                                         ; $5367
    jr jr_003_5359                                ; $5368

jr_003_536a:
    ld a, b                                       ; $536A
    ld e, $a6                                     ; $536B
    push hl                                       ; $536D
    call AnimEd_PutGridTile                       ; $536E
    pop hl                                        ; $5371
    inc b                                         ; $5372
    dec c                                         ; $5373
    jr nz, jr_003_533d                            ; $5374

    ret                                           ; $5376



; ================================================================================================================
; AnimEd_PutGridTile
; Animation editor (mode $12): A = entry index.
; -- cross-references, generated from the code --
; Called by: AnimEd_DrawTimingMarkers, AnimEd_MoveRangeEnd, Mode12_State0A_RangeAnim, Mode12_State0B_RangeSelect,
;     Mode12_State0C_LoopCount, Mode12_State0D_LoopApply
; Calls: Vram_WriteByteSafe
; ================================================================================================================
; C: A = entry index
AnimEd_PutGridTile::
    ; Row = high nibble, column = low nibble: 32 map bytes a row, hence 4 x the high nibble. The + 1 is the empty
    ; first cell of the grid.
    push bc                                       ; $5377
    inc a                                         ; $5378
    push af                                       ; $5379
    and $0f                                       ; $537A
    ld c, a                                       ; $537C
    pop af                                        ; $537D
    and $f0                                       ; $537E
    sla a                                         ; $5380
    sla a                                         ; $5382
    add c                                         ; $5384
    ld c, a                                       ; $5385
    ld b, $00                                     ; $5386
    ld hl, $99e2                                  ; $5388
    add hl, bc                                    ; $538B
    ld a, e                                       ; $538C
    push de                                       ; $538D
    call Vram_WriteByteSafe                       ; $538E
    pop de                                        ; $5391
    pop bc                                        ; $5392
    ret                                           ; $5393



; ================================================================================================================
; AnimEd_DrawEntryCursor
; Animation editor (mode $12): Animated cursor sprite on the current entry.
; -- cross-references, generated from the code --
; Called by: AnimEd_RangeConfirmAnim, Mode12_State01_Browse, Mode12_State02_EditEntry, Mode12_State03_EditSpeed,
;     Mode12_State04_ToggleLoop, Mode12_State09_RangeBrowse, Mode12_State0A_RangeAnim, Mode12_State0B_RangeSelect
;     (+ 1 more)
; Calls: Oam_AddMeta_B01_4000
; Reads: wCurEntryIndex, wCurEntryValue, wSpriteAnimFrame, wSpriteAnimTick
; Writes: wSpriteAnimFrame, wSpriteAnimTick
; ================================================================================================================
; C: animated cursor sprite on the current entry
AnimEd_DrawEntryCursor::
    ld bc, $9404                                  ; $5394
    ld e, $00                                     ; $5397

    ; The position from the entry's value (4 pixels a step), the row by bit 7.
    ld a, [wCurEntryValue]                        ; $5399
    bit 7, a                                      ; $539C
    jr nz, jr_003_53a4                            ; $539E

    ld c, $11                                     ; $53A0
    ld e, $06                                     ; $53A2

jr_003_53a4:
    and $7f                                       ; $53A4
    cp $7e                                        ; $53A6
    jr nc, jr_003_53b1                            ; $53A8

    sla a                                         ; $53AA
    sla a                                         ; $53AC
    add $10                                       ; $53AE
    ld b, a                                       ; $53B0

jr_003_53b1:
    ld a, [wCurEntryIndex]                        ; $53B1
    bit 7, a                                      ; $53B4
    jr nz, jr_003_53ba                            ; $53B6

    ld e, $0c                                     ; $53B8

    ; Frame 0-2 of the animation table (2 bytes: meta-sprite, ticks); the next frame when the ticks run out.
jr_003_53ba:
    ld a, [wSpriteAnimFrame + $2]                 ; $53BA
    sla a                                         ; $53BD
    add e                                         ; $53BF
    ld e, a                                       ; $53C0
    ld d, $00                                     ; $53C1
    ld hl, AnimEd_DrawEntryCursor_Tbl53EB         ; $53C3
    add hl, de                                    ; $53C6
    ld a, [hl+]                                   ; $53C7
    push hl                                       ; $53C8
    call Oam_AddMeta_B01_4000                     ; $53C9
    pop hl                                        ; $53CC
    ld a, [wSpriteAnimTick + $2]                  ; $53CD
    cp [hl]                                       ; $53D0
    jr nz, jr_003_53e3                            ; $53D1

    ld a, [wSpriteAnimFrame + $2]                 ; $53D3
    inc a                                         ; $53D6
    cp $03                                        ; $53D7
    jr nz, jr_003_53dc                            ; $53D9

    xor a                                         ; $53DB

jr_003_53dc:
    ld [wSpriteAnimFrame + $2], a                 ; $53DC
    xor a                                         ; $53DF
    ld [wSpriteAnimTick + $2], a                  ; $53E0

jr_003_53e3:
    ld a, [wSpriteAnimTick + $2]                  ; $53E3
    inc a                                         ; $53E6
    ld [wSpriteAnimTick + $2], a                  ; $53E7
    ret                                           ; $53EA



; ================================================================================================================
; AnimEd_DrawEntryCursor_Tbl53EB
; -- cross-references, generated from the code --
; Data: 18 bytes
; Shown on: mode $12 state $01 (Slide-show / animation editor - browse), mode $12 state $02 (Slide-show /
;     animation editor - entry released), mode $12 state $03 (Slide-show / animation editor - edit speed), mode
;     $12 state $04 (Slide-show / animation editor - toggle loop), mode $12 state $09 (Slide-show / animation
;     editor - range browse), mode $12 state $0A (Slide-show / animation editor - range anim) (+ 2 more)
; Address taken by: AnimEd_DrawEntryCursor
; ================================================================================================================
; C: auto: 18 bytes, bytes; referenced by AnimEd_DrawEntryCursor. L3 pass: read in BGB in 22 replay(s) of the organic
; corpus, modes 12 (roms/jp_rev_a/experiments/l3_names/)
AnimEd_DrawEntryCursor_Tbl53EB::
    db $50, $04, $51, $04, $52, $07, $53, $04, $54, $04, $55, $07, $7a, $04, $7a, $04
    db $7a, $07


; ================================================================================================================
; AnimEd_DrawHandSprite
; Animation editor (mode $12): Animated pointer sprite (position from the table at 5466).
; -- cross-references, generated from the code --
; Called by: Mode12_State01_Browse, Mode12_State02_EditEntry, Mode12_State09_RangeBrowse
; Calls: Oam_AddMeta_B01_4000
; Reads: wCurEntryIndex, wEditorRangeMode, wSpriteAnimFrame, wSpriteAnimTick
; Writes: wSpriteAnimFrame, wSpriteAnimTick
; ================================================================================================================
; C: animated pointer sprite (position from the table at 5466). L3 pass: executed in BGB in 22 replay(s) of the
; organic corpus, modes 12 (roms/jp_rev_a/experiments/l3_names/)
AnimEd_DrawHandSprite::
    ld a, [wCurEntryIndex]                        ; $53FD
    and $7f                                       ; $5400
    sla a                                         ; $5402
    ld c, a                                       ; $5404
    ld b, $00                                     ; $5405

    ; The position of entry `wCurEntryIndex` from the table.
    ld hl, AnimEd_DrawHandSprite_Tbl5466          ; $5407
    add hl, bc                                    ; $540A
    ld c, [hl]                                    ; $540B
    inc hl                                        ; $540C
    ld b, [hl]                                    ; $540D
    inc hl                                        ; $540E
    ld a, [wCurEntryIndex]                        ; $540F

    ; The pose by the entry's row (0-$0E, $0F-$1E, then by bit 7).
    cp $0f                                        ; $5412
    jr nc, jr_003_541a                            ; $5414

    ld e, $00                                     ; $5416
    jr jr_003_542c                                ; $5418

jr_003_541a:
    cp $1f                                        ; $541A
    jr nc, jr_003_5422                            ; $541C

    ld e, $06                                     ; $541E
    jr jr_003_542c                                ; $5420

jr_003_5422:
    bit 7, a                                      ; $5422
    jr nz, jr_003_542a                            ; $5424

    ld e, $0c                                     ; $5426
    jr jr_003_542c                                ; $5428

jr_003_542a:
    ld e, $12                                     ; $542A

jr_003_542c:
    ld a, [wSpriteAnimFrame + $3]                 ; $542C
    sla a                                         ; $542F
    add e                                         ; $5431
    ld e, a                                       ; $5432
    ld d, $00                                     ; $5433

    ; The animation table, another one in range mode; frame 0-2 by its ticks.
    ld hl, AnimEd_DrawHandSprite_Tbl54C4          ; $5435
    ld a, [wEditorRangeMode]                      ; $5438
    and a                                         ; $543B
    jr z, jr_003_5441                             ; $543C

    ld hl, AnimEd_DrawHandSprite_Tbl54DC          ; $543E

jr_003_5441:
    add hl, de                                    ; $5441
    ld a, [hl+]                                   ; $5442
    push hl                                       ; $5443
    call Oam_AddMeta_B01_4000                     ; $5444
    pop hl                                        ; $5447
    ld a, [wSpriteAnimTick + $3]                  ; $5448
    cp [hl]                                       ; $544B
    jr nz, jr_003_545e                            ; $544C

    ld a, [wSpriteAnimFrame + $3]                 ; $544E
    inc a                                         ; $5451
    cp $03                                        ; $5452
    jr nz, jr_003_5457                            ; $5454

    xor a                                         ; $5456

jr_003_5457:
    ld [wSpriteAnimFrame + $3], a                 ; $5457
    xor a                                         ; $545A
    ld [wSpriteAnimTick + $3], a                  ; $545B

jr_003_545e:
    ld a, [wSpriteAnimTick + $3]                  ; $545E
    inc a                                         ; $5461
    ld [wSpriteAnimTick + $3], a                  ; $5462
    ret                                           ; $5465



; ================================================================================================================
; AnimEd_DrawHandSprite_Tbl5466
; -- cross-references, generated from the code --
; Data: 94 bytes
; Shown on: mode $12 state $01 (Slide-show / animation editor - browse), mode $12 state $02 (Slide-show /
;     animation editor - entry released), mode $12 state $09 (Slide-show / animation editor - range browse)
; Address taken by: AnimEd_DrawHandSprite
; ================================================================================================================
; C: auto: 94 bytes, bytes; referenced by AnimEd_DrawHandSprite. L3 pass: read in BGB in 22 replay(s) of the organic
; corpus, modes 12 (roms/jp_rev_a/experiments/l3_names/)
AnimEd_DrawHandSprite_Tbl5466::
    db $60, $18, $60, $20, $60, $28, $60, $30, $60, $38, $60, $40, $60, $48, $60, $50
    db $60, $58, $60, $60, $60, $68, $60, $70, $60, $78, $60, $80, $60, $88, $70, $10
    db $70, $18, $70, $20, $70, $28, $70, $30, $70, $38, $70, $40, $70, $48, $70, $50
    db $70, $58, $70, $60, $70, $68, $70, $70, $70, $78, $70, $80, $70, $88, $80, $10
    db $80, $18, $80, $20, $80, $28, $80, $30, $80, $38, $80, $40, $80, $48, $80, $50
    db $80, $58, $80, $60, $80, $68, $80, $70, $80, $78, $80, $80, $80, $88


; ================================================================================================================
; AnimEd_DrawHandSprite_Tbl54C4
; -- cross-references, generated from the code --
; Data: 24 bytes
; Shown on: mode $12 state $01 (Slide-show / animation editor - browse), mode $12 state $02 (Slide-show /
;     animation editor - entry released), mode $12 state $09 (Slide-show / animation editor - range browse)
; Address taken by: AnimEd_DrawHandSprite
; ================================================================================================================
; C: auto: 24 bytes, bytes; referenced by AnimEd_DrawHandSprite. L3 pass: read in BGB in 22 replay(s) of the organic
; corpus, modes 12 (roms/jp_rev_a/experiments/l3_names/)
AnimEd_DrawHandSprite_Tbl54C4::
    db $91, $04, $92, $04, $93, $07, $8e, $04, $8f, $04, $90, $07, $94, $04, $95, $04
    db $96, $07, $74, $04, $74, $04, $74, $04


; ================================================================================================================
; AnimEd_DrawHandSprite_Tbl54DC
; -- cross-references, generated from the code --
; Data: 24 bytes
; Shown on: mode $12 state $01 (Slide-show / animation editor - browse), mode $12 state $02 (Slide-show /
;     animation editor - entry released), mode $12 state $09 (Slide-show / animation editor - range browse)
; Address taken by: AnimEd_DrawHandSprite
; ================================================================================================================
; C: auto: 24 bytes, bytes; referenced by AnimEd_DrawHandSprite. L3 pass: read in BGB in 19 replay(s) of the organic
; corpus, modes 12 (roms/jp_rev_a/experiments/l3_names/)
AnimEd_DrawHandSprite_Tbl54DC::
    db $88, $07, $89, $04, $8a, $04, $60, $07, $61, $04, $62, $04, $8b, $07, $8c, $04
    db $8d, $04, $74, $04, $74, $04, $74, $04


; ================================================================================================================
; AnimEd_ChangeEntryValue
; While A is held on an entry: the new value from `AnimEd_StepPhotoValue` (photos: bit 7 clear) or
; `AnimEd_StepStockValue` (stock pictures: bit 7 set); when it changed, `wCurEntryValue`, the thumbnail, the value
; field and the entry in `wAnimList` are updated.
; -- cross-references, generated from the code --
; Called by: Mode12_State02_EditEntry
; Calls: AnimEd_LoadEntryThumb, AnimEd_ShowEntryValue, AnimEd_StepPhotoValue, AnimEd_StepStockValue
; Reads: hKeysNewRepeat, wCurEntryIndex, wCurEntryValue
; Writes: wCurEntryValue
; Takes the address of: wAnimList, wCurEntryValue
; ================================================================================================================
; C: Up / Down changes the photo of the current entry
AnimEd_ChangeEntryValue::
    ; Bit 7: a stock picture, with its own range.
    ldh a, [hKeysNewRepeat]                       ; $54F4
    ld b, a                                       ; $54F6
    ld a, [wCurEntryValue]                        ; $54F7
    bit 7, a                                      ; $54FA
    jr nz, jr_003_5503                            ; $54FC

    call AnimEd_StepPhotoValue                    ; $54FE
    jr jr_003_5506                                ; $5501

jr_003_5503:
    call AnimEd_StepStockValue                    ; $5503

    ; Nothing changed: done.
jr_003_5506:
    ld hl, wCurEntryValue                         ; $5506
    cp [hl]                                       ; $5509
    ret z                                         ; $550A

    ; The new value: thumbnail, field, and the list.
    ld [wCurEntryValue], a                        ; $550B
    call AnimEd_LoadEntryThumb                    ; $550E
    call AnimEd_ShowEntryValue                    ; $5511
    ld a, [wCurEntryIndex]                        ; $5514
    res 7, a                                      ; $5517
    ld c, a                                       ; $5519
    ld b, $00                                     ; $551A
    ld hl, wAnimList                              ; $551C
    add hl, bc                                    ; $551F
    ld a, [wCurEntryValue]                        ; $5520
    ld [hl], a                                    ; $5523
    ret                                           ; $5524



; ================================================================================================================
; AnimEd_StepPhotoValue
; A = a photo number: Left / Right step it through 0 to `wPhotoCount` - 1, wrapping; Up turns it into a stock
; picture (bit 7 set, the number kept within the photo count).
; -- cross-references, generated from the code --
; Called by: AnimEd_ChangeEntryValue
; Calls: AnimEd_ReadStepKeys
; Takes the address of: wPhotoCount
; ================================================================================================================
; C: steps through the album photos
AnimEd_StepPhotoValue::
    ; Under 0: the last photo.
    call AnimEd_ReadStepKeys                      ; $5525
    ld hl, wPhotoCount                            ; $5528
    bit 7, a                                      ; $552B
    jr z, jr_003_5533                             ; $552D

    ld a, [hl]                                    ; $552F
    dec a                                         ; $5530
    jr jr_003_5537                                ; $5531

    ; Over the last: the first.
jr_003_5533:
    cp [hl]                                       ; $5533
    jr c, jr_003_5537                             ; $5534

    xor a                                         ; $5536

    ; Up: over to the stock pictures.
jr_003_5537:
    bit 6, b                                      ; $5537
    ret z                                         ; $5539

    play_sfx1 SFX1_STEP_VALUE                     ; $553A
    ld hl, wPhotoCount                            ; $5541
    cp [hl]                                       ; $5544
    jr c, jr_003_5549                             ; $5545

    ; No higher than the last photo's number.
    ld a, [hl]                                    ; $5547
    dec a                                         ; $5548

    ; Bit 7 marks a stock picture.
jr_003_5549:
    set 7, a                                      ; $5549
    ret                                           ; $554B



; ================================================================================================================
; AnimEd_StepStockValue
; A = a stock picture (bit 7) or blank ($FF): Left / Right step it through 0 to `wStockPictureCount` - 1 and
; blank, wrapping; Down (with at least one photo) turns it back into a photo number within the photo count.
; -- cross-references, generated from the code --
; Called by: AnimEd_ChangeEntryValue
; Calls: AnimEd_ReadStepKeys
; Reads: wPhotoCount
; Takes the address of: wPhotoCount, wStockPictureCount
; ================================================================================================================
; C: steps through the stock pictures
AnimEd_StepStockValue::
    ; The number without its bit 7; blank ($FF) counts as the place before 0.
    inc a                                         ; $554C
    res 7, a                                      ; $554D
    dec a                                         ; $554F
    call AnimEd_ReadStepKeys                      ; $5550
    ld hl, wStockPictureCount                     ; $5553
    cp $fe                                        ; $5556
    jr nz, jr_003_555e                            ; $5558

    ; Below blank: the last stock picture.
    ld a, [hl]                                    ; $555A
    dec a                                         ; $555B
    jr jr_003_5563                                ; $555C

    ; Over the last: blank.
jr_003_555e:
    cp [hl]                                       ; $555E
    jr c, jr_003_5563                             ; $555F

    ld a, $ff                                     ; $5561

    ; Bit 7 back. With no photo there is nothing to switch to.
jr_003_5563:
    set 7, a                                      ; $5563
    ld c, a                                       ; $5565
    ld a, [wPhotoCount]                           ; $5566
    and a                                         ; $5569
    ld a, c                                       ; $556A
    ret z                                         ; $556B

    ; Down: over to the photos,
    bit 7, b                                      ; $556C
    ret z                                         ; $556E

    play_sfx1 SFX1_STEP_VALUE                     ; $556F
    res 7, a                                      ; $5576
    ld hl, wPhotoCount                            ; $5578
    cp [hl]                                       ; $557B
    ret c                                         ; $557C

    ; no higher than the last one.
    ld a, [hl]                                    ; $557D
    dec a                                         ; $557E
    ret                                           ; $557F



; ================================================================================================================
; AnimEd_ReadStepKeys
; Animation editor (mode $12): Left / Right repeat -> -1 / +1 with a blip.
; -- cross-references, generated from the code --
; Called by: AnimEd_StepPhotoValue, AnimEd_StepStockValue
; ================================================================================================================
; C: Left / Right repeat -> -1 / +1 with a blip. L3 pass: executed in BGB in 20 replay(s) of the organic corpus, modes
; 12 (roms/jp_rev_a/experiments/l3_names/)
AnimEd_ReadStepKeys::
    bit 5, b                                      ; $5580
    jr z, jr_003_558d                             ; $5582

    dec a                                         ; $5584
    play_sfx1 SFX1_STEP_FAST                      ; $5585
    ret                                           ; $558C


jr_003_558d:
    bit 4, b                                      ; $558D
    ret z                                         ; $558F

    inc a                                         ; $5590
    play_sfx1 SFX1_STEP_FAST                      ; $5591
    ret                                           ; $5598



; ================================================================================================================
; AnimEd_MoveEntryCursor
; The D-pad (with repeat) moves the grid cursor: Left / Right by one, Up / Down by a row of 16 (Up does nothing on
; entry 15, under the cell that is not an entry; Down only from entries 0-30, the bottom row has none below).
; Carry set when the cursor leaves the grid: A = 1 past either end (the loop flag), A = 0 above the top row (the
; speed field). Otherwise, on a move, the index, the value and the thumbnail are shown.
; -- cross-references, generated from the code --
; Called by: Mode12_State01_Browse, Mode12_State09_RangeBrowse
; Calls: AnimEd_CursorLeftRight, AnimEd_CursorUpDown, AnimEd_LoadEntryThumb, AnimEd_ShowEntryIndex,
;     AnimEd_ShowEntryValue
; Reads: hKeysNewRepeat, wCurEntryIndex
; Takes the address of: wAnimList, wCurEntryIndex, wCurEntryValue
; ================================================================================================================
; C: D-pad moves the entry cursor; carry at the end of the list
AnimEd_MoveEntryCursor::
    ; Left / Right first; past the last entry the cursor leaves the grid (A = 1).
    ldh a, [hKeysNewRepeat]                       ; $5599
    ld b, a                                       ; $559B
    ld a, [wCurEntryIndex]                        ; $559C
    call AnimEd_CursorLeftRight                   ; $559F
    bit 7, a                                      ; $55A2
    jr nz, jr_003_55aa                            ; $55A4

    cp $2f                                        ; $55A6
    jr nz, jr_003_55ae                            ; $55A8

jr_003_55aa:
    ld a, $01                                     ; $55AA
    scf                                           ; $55AC
    ret                                           ; $55AD


    ; Then Up / Down; above the first row it leaves too (A = 0).
jr_003_55ae:
    call AnimEd_CursorUpDown                      ; $55AE
    bit 7, a                                      ; $55B1
    jr z, jr_003_55b8                             ; $55B3

    xor a                                         ; $55B5
    scf                                           ; $55B6
    ret                                           ; $55B7


    ; Moved: the index is shown.
jr_003_55b8:
    ld hl, wCurEntryIndex                         ; $55B8
    cp [hl]                                       ; $55BB
    ret z                                         ; $55BC

    ld [hl], a                                    ; $55BD
    call AnimEd_ShowEntryIndex                    ; $55BE
    ld a, [wCurEntryIndex]                        ; $55C1
    ld c, a                                       ; $55C4
    ld b, $00                                     ; $55C5
    ld hl, wAnimList                              ; $55C7
    add hl, bc                                    ; $55CA
    ld a, [hl]                                    ; $55CB

    ; A different picture under the cursor: thumbnail and value.
    ld hl, wCurEntryValue                         ; $55CC
    cp [hl]                                       ; $55CF
    ret z                                         ; $55D0

    ld [hl], a                                    ; $55D1
    call AnimEd_LoadEntryThumb                    ; $55D2
    call AnimEd_ShowEntryValue                    ; $55D5
    and a                                         ; $55D8
    ret                                           ; $55D9



; ================================================================================================================
; AnimEd_CursorLeftRight
; Animation editor: Left / Right move the entry cursor.
; -- cross-references, generated from the code --
; Called by: AnimEd_MoveEntryCursor
; ================================================================================================================
; C: L3 pass: executed in BGB in 22 replay(s) of the organic corpus, modes 12 (roms/jp_rev_a/experiments/l3_names/)
AnimEd_CursorLeftRight::
    bit 5, b                                      ; $55DA
    jr z, jr_003_55e7                             ; $55DC

    dec a                                         ; $55DE
    play_sfx1 SFX1_KEY_LEFT_RIGHT                 ; $55DF
    ret                                           ; $55E6


jr_003_55e7:
    bit 4, b                                      ; $55E7
    ret z                                         ; $55E9

    inc a                                         ; $55EA
    play_sfx1 SFX1_KEY_LEFT_RIGHT                 ; $55EB
    ret                                           ; $55F2



; ================================================================================================================
; AnimEd_CursorUpDown
; Animation editor (mode $12): Moves by 16 entries (one row).
; -- cross-references, generated from the code --
; Called by: AnimEd_MoveEntryCursor
; ================================================================================================================
; C: moves by 16 entries (one row). L3 pass: executed in BGB in 22 replay(s) of the organic corpus, modes 12
; (roms/jp_rev_a/experiments/l3_names/)
AnimEd_CursorUpDown::
    ; Up: a row back; entry 15 has no entry above it.
    bit 6, b                                      ; $55F3
    jr z, jr_003_5604                             ; $55F5

    cp $0f                                        ; $55F7
    ret z                                         ; $55F9

    sub $10                                       ; $55FA
    play_sfx1 SFX1_KEY_UP_DOWN                    ; $55FC
    ret                                           ; $5603


    ; Down: a row on, from the first two rows only.
jr_003_5604:
    bit 7, b                                      ; $5604
    ret z                                         ; $5606

    cp $1f                                        ; $5607
    ret nc                                        ; $5609

    add $10                                       ; $560A
    play_sfx1 SFX1_KEY_UP_DOWN                    ; $560C
    ret                                           ; $5613



; ================================================================================================================
; AnimEd_StartDecorations
; Animation editor (mode $12): Sets the three decoration contexts (5691 / 57BE / 5847).
; -- cross-references, generated from the code --
; Called by: Mode12_State00_Init, Mode12_State0F_ClearAll, Mode12_State10_Pack, Mode12_State13_TestEnd,
;     Mode12_State1F_SortDialogClose, Mode12_State22_BorderPickerReturn
; Calls: AnimEd_Ctx0_Decor
; Writes: wCoroIndex, wCtx0Ret, wCtx1Ret, wCtx2Ret, wSpriteAnimFrame, wSpriteAnimTick
; ================================================================================================================
; C: sets the three decoration contexts (5691 / 57BE / 5847)
AnimEd_StartDecorations::
    ; Animation counters of the two moving borders.
    xor a                                         ; $5614
    ld [wSpriteAnimTick], a                       ; $5615
    ld [wSpriteAnimTick + $1], a                  ; $5618
    ld a, $02                                     ; $561B
    ld [wSpriteAnimFrame], a                      ; $561D
    ld [wSpriteAnimFrame + $1], a                 ; $5620
    ld a, LOW(AnimEd_Ctx0_Decor)                  ; $5623
    ld [wCtx0Ret], a                              ; $5625

    ; The entry points of the three coroutines.
    ld a, HIGH(AnimEd_Ctx0_Decor)                 ; $5628
    ld [wCtx0Ret + $1], a                         ; $562A
    ld a, LOW(AnimEd_Ctx1_Decor)                  ; $562D
    ld [wCtx1Ret], a                              ; $562F
    ld a, HIGH(AnimEd_Ctx1_Decor)                 ; $5632
    ld [wCtx1Ret + $1], a                         ; $5634
    ld a, LOW(AnimEd_Ctx2_Decor)                  ; $5637
    ld [wCtx2Ret], a                              ; $5639

    ; The first one starts at once.
    ld a, HIGH(AnimEd_Ctx2_Decor)                 ; $563C
    ld [wCtx2Ret + $1], a                         ; $563E
    xor a                                         ; $5641
    ld [wCoroIndex], a                            ; $5642
    call AnimEd_Ctx0_Decor                        ; $5645
    ret                                           ; $5648



; ================================================================================================================
; AnimEd_CoroYield
; Animation editor (mode $12): Saves the registers of the running context and resumes the next of three (rst 08
; after the third).
; -- cross-references, generated from the code --
; Called by: AnimEd_Ctx0_Decor_RowLoop, AnimEd_Ctx1_Decor, AnimEd_Ctx2_Decor
; Calls: Oam_HideUnused
; Reads: wCoroIndex
; Writes: wCoroIndex
; Takes the address of: wCoroContext, wCtx0Pad
; ================================================================================================================
; C: saves the registers of the running context and resumes the next of three (rst 08 after the third)
AnimEd_CoroYield::
    push af                                       ; $5649
    push bc                                       ; $564A
    push de                                       ; $564B
    push hl                                       ; $564C

    ; Save this context's registers (16 bytes a context).
    ld a, [wCoroIndex]                            ; $564D
    swap a                                        ; $5650
    ld c, a                                       ; $5652
    ld b, $00                                     ; $5653
    ld hl, wCoroContext                           ; $5655
    add hl, bc                                    ; $5658
    ld b, $05                                     ; $5659

jr_003_565b:
    pop de                                        ; $565B
    ld [hl], e                                    ; $565C
    inc hl                                        ; $565D
    ld [hl], d                                    ; $565E
    inc hl                                        ; $565F
    dec b                                         ; $5660
    jr nz, jr_003_565b                            ; $5661

    ld a, [wCoroIndex]                            ; $5663
    inc a                                         ; $5666

    ; Next context; after the third, sprites hidden and a frame waited.
    cp $03                                        ; $5667
    jr nz, jr_003_5670                            ; $5669

    call Oam_HideUnused                           ; $566B
    rst Rst08_WaitVBlank                          ; $566E
    xor a                                         ; $566F

    ; Restore the next context's registers and return into it.
jr_003_5670:
    ld [wCoroIndex], a                            ; $5670
    swap a                                        ; $5673
    ld c, a                                       ; $5675
    ld b, $00                                     ; $5676
    ld hl, wCtx0Pad                               ; $5678
    add hl, bc                                    ; $567B
    ld b, $05                                     ; $567C

jr_003_567e:
    dec hl                                        ; $567E
    ld d, [hl]                                    ; $567F
    dec hl                                        ; $5680
    ld e, [hl]                                    ; $5681
    push de                                       ; $5682
    dec b                                         ; $5683
    jr nz, jr_003_567e                            ; $5684

    pop hl                                        ; $5686
    pop de                                        ; $5687
    pop bc                                        ; $5688
    pop af                                        ; $5689
    ret                                           ; $568A



; ================================================================================================================
; AnimEd_Decor_CtxEntryTbl
; -- cross-references, generated from the code --
; Data: 6 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: 3 words 5691 / 57BE / 5847 = entry points of AnimEd_Ctx0/1/2_Decor, the same values AnimEd_StartDecorations
; stores through split immediates; no reader of the table (read in forced runs only)
AnimEd_Decor_CtxEntryTbl::
    dw AnimEd_Ctx0_Decor
    dw AnimEd_Ctx1_Decor
    dw AnimEd_Ctx2_Decor


; ================================================================================================================
; AnimEd_Ctx0_Decor
; Animation editor (mode $12), context 0 of its opening (three contexts take turns, `AnimEd_CoroYield`): the grid
; built cell by cell, from the bottom row and right to left, a sprite sweeping along; then the top-left corner's
; tiles. With the loop flag set, its tiles first ($97C0, $9770).
; -- cross-references, generated from the code --
; Called by: AnimEd_StartDecorations
; Calls: Vram_CopyFromBank
; Reads: wAnimLoopFlag
; Takes the address of: wAnimList
; Address taken by: AnimEd_StartDecorations
; Listed in: AnimEd_Decor_CtxEntryTbl
; ================================================================================================================
; C: context 0 of the opening: builds the grid cell by cell. L3 pass: executed in BGB in 22 replay(s) of the organic
; corpus, modes 12 (roms/jp_rev_a/experiments/l3_names/)
AnimEd_Ctx0_Decor::
    ; With the loop flag: its tiles.
    ld a, [wAnimLoopFlag]                         ; $5691
    and a                                         ; $5694
    jr z, jr_003_56b3                             ; $5695

    farcopy Vram_CopyFromBank, Gfx_0C_5CA0_AnimEd_Ctx0_Decor, $97c0, $0020 ; $5697
    farcopy Vram_CopyFromBank, Gfx_0C_5CC0_AnimEd_Ctx0_Decor, $9770, $0010 ; $56A5

jr_003_56b3:
    ld hl, $9a53                                  ; $56B3
    ld de, AnimEd_Ctx0_Decor_Map57A6              ; $56B6
    ld bc, wAnimList + $2e                        ; $56B9
    ld a, $03                                     ; $56BC


; ================================================================================================================
; AnimEd_Ctx0_Decor_RowLoop
; One grid row of the opening (3 rows, bottom first; two tile rows each).
; -- cross-references, generated from the code --
; Calls: AnimEd_CoroYield, Oam_AddMeta_B01_4000, Vram_CopyFromBank, Vram_WriteByteSafe
; Reads: wSprXTmp, wSprYTmp
; Writes: wSprXTmp, wSprYTmp
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: row loop top (3 rows) of the grid built by context 0: two map cells per row from the table at DE, then 16 columns
; with a sprite sweep (branch target; code read)
AnimEd_Ctx0_Decor_RowLoop::
    ; The sprite's y; the right edge's two cells (`AnimEd_Ctx0_Decor_Map57A6`).
    push af                                       ; $56BE
    swap a                                        ; $56BF
    add $48                                       ; $56C1
    ld [wSprYTmp], a                              ; $56C3
    ld a, $02                                     ; $56C6

jr_003_56c8:
    push af                                       ; $56C8
    ld a, [de]                                    ; $56C9
    call Vram_WriteByteSafe                       ; $56CA
    set 5, l                                      ; $56CD
    inc de                                        ; $56CF
    ld a, [de]                                    ; $56D0
    call Vram_WriteByteSafe                       ; $56D1
    inc de                                        ; $56D4
    res 5, l                                      ; $56D5
    dec l                                         ; $56D7
    pop af                                        ; $56D8
    dec a                                         ; $56D9
    jr nz, jr_003_56c8                            ; $56DA

    ; 16 cells, right to left, one a frame: $85 for an entry holding a photo, $7E for a blank one ($FE, $FF), over
    ; $5C; the sweeping sprite (list $77 or $78, changing every two cells) on it. The entries are read from 46 down.
    push de                                       ; $56DC
    ld a, $10                                     ; $56DD

jr_003_56df:
    push af                                       ; $56DF
    sla a                                         ; $56E0
    sla a                                         ; $56E2
    sla a                                         ; $56E4
    add $f8                                       ; $56E6
    ld [wSprXTmp], a                              ; $56E8
    ld a, [bc]                                    ; $56EB
    cp $fe                                        ; $56EC
    jr nc, jr_003_56f4                            ; $56EE

    ld a, $85                                     ; $56F0
    jr jr_003_56f6                                ; $56F2

jr_003_56f4:
    ld a, $7e                                     ; $56F4

jr_003_56f6:
    call Vram_WriteByteSafe                       ; $56F6
    set 5, l                                      ; $56F9
    ld a, $5c                                     ; $56FB
    call Vram_WriteByteSafe                       ; $56FD
    res 5, l                                      ; $5700
    push bc                                       ; $5702
    ld a, [wSprXTmp]                              ; $5703
    and $10                                       ; $5706
    swap a                                        ; $5708
    add $77                                       ; $570A
    push af                                       ; $570C
    ld a, [wSprXTmp]                              ; $570D
    ld b, a                                       ; $5710
    ld a, [wSprYTmp]                              ; $5711
    ld c, a                                       ; $5714
    pop af                                        ; $5715
    call Oam_AddMeta_B01_4000                     ; $5716
    pop bc                                        ; $5719
    call AnimEd_CoroYield                         ; $571A
    dec bc                                        ; $571D
    dec l                                         ; $571E
    pop af                                        ; $571F
    dec a                                         ; $5720
    jr nz, jr_003_56df                            ; $5721

    ; The left edge's two cells; up to the next grid row.
    pop de                                        ; $5723
    ld a, $02                                     ; $5724

jr_003_5726:
    push af                                       ; $5726
    ld a, [de]                                    ; $5727
    call Vram_WriteByteSafe                       ; $5728
    set 5, l                                      ; $572B
    inc de                                        ; $572D
    ld a, [de]                                    ; $572E
    call Vram_WriteByteSafe                       ; $572F
    inc de                                        ; $5732
    res 5, l                                      ; $5733
    dec l                                         ; $5735
    pop af                                        ; $5736
    dec a                                         ; $5737
    jr nz, jr_003_5726                            ; $5738

    inc l                                         ; $573A
    ld a, l                                       ; $573B
    sub $2d                                       ; $573C
    ld l, a                                       ; $573E
    jr nc, jr_003_5742                            ; $573F

    dec h                                         ; $5741

jr_003_5742:
    pop af                                        ; $5742
    dec a                                         ; $5743
    jp nz, AnimEd_Ctx0_Decor_RowLoop              ; $5744

    ; The top-left corner's tiles (rows 12-15, columns 0-2) and the tiles at $9500.
    ld a, $67                                     ; $5747
    ld hl, $9980                                  ; $5749
    call Vram_WriteByteSafe                       ; $574C
    ld a, $68                                     ; $574F
    ld hl, $9981                                  ; $5751
    call Vram_WriteByteSafe                       ; $5754
    ld a, $72                                     ; $5757
    ld hl, $99a0                                  ; $5759
    call Vram_WriteByteSafe                       ; $575C
    ld a, $73                                     ; $575F
    ld hl, $99a1                                  ; $5761
    call Vram_WriteByteSafe                       ; $5764
    ld a, $82                                     ; $5767
    ld hl, $99c0                                  ; $5769
    call Vram_WriteByteSafe                       ; $576C
    ld a, $83                                     ; $576F
    ld hl, $99c1                                  ; $5771
    call Vram_WriteByteSafe                       ; $5774
    ld a, $84                                     ; $5777
    ld hl, $99c2                                  ; $5779
    call Vram_WriteByteSafe                       ; $577C
    ld a, $59                                     ; $577F
    ld hl, $99e0                                  ; $5781
    call Vram_WriteByteSafe                       ; $5784
    ld a, $5a                                     ; $5787
    ld hl, $99e1                                  ; $5789
    call Vram_WriteByteSafe                       ; $578C
    ld a, $5b                                     ; $578F
    ld hl, $99e2                                  ; $5791
    call Vram_WriteByteSafe                       ; $5794
    farcopy Vram_CopyFromBank, Gfx_0C_6020_AnimEd_Ctx0_Decor, $9500, $0060 ; $5797
    ret                                           ; $57A5



; ================================================================================================================
; AnimEd_Ctx0_Decor_Map57A6
; -- cross-references, generated from the code --
; Data: 24 bytes
; Shown on: mode $12 state $00 (Slide-show / animation editor - init), mode $12 state $0F (Slide-show / animation
;     editor - clear all), mode $12 state $10 (Slide-show / animation editor - pack), mode $12 state $13 (Slide-
;     show / animation editor - test end), mode $12 state $1F (Slide-show / animation editor - sort dialog close),
;     mode $12 state $22 (Slide-show / animation editor - border picker return)
; Address taken by: AnimEd_Ctx0_Decor
; ================================================================================================================
; C: auto: 24 bytes, tile map; referenced by AnimEd_Ctx0_Decor. L3 pass: read in BGB in 22 replay(s) of the organic
; corpus, modes 12 (roms/jp_rev_a/experiments/l3_names/)
AnimEd_Ctx0_Decor_Map57A6::
    db $77, $7d, $79, $7c, $78, $88, $8a, $fe, $7a, $fe, $79, $86, $78, $88, $8a, $fe
    db $7a, $fe, $79, $86, $78, $88, $fe, $fe


; ================================================================================================================
; AnimEd_Ctx1_Decor
; Animation editor (mode $12): Context 1: border animation (sprites and tiles).
; -- cross-references, generated from the code --
; Calls: AnimEd_CoroYield, AnimEd_Ctx1_BorderSprite, Oam_AddMeta_B01_4000, Vram_WriteByteSafe
; Address taken by: AnimEd_StartDecorations
; Listed in: AnimEd_Decor_CtxEntryTbl
; ================================================================================================================
; C: context 1: border animation (sprites and tiles). L3 pass: executed in BGB in 22 replay(s) of the organic corpus,
; modes 12 (roms/jp_rev_a/experiments/l3_names/)
AnimEd_Ctx1_Decor::
    ; 10 frames of the border sprite alone.
    ld bc, $1e0a                                  ; $57BE

jr_003_57c1:
    call AnimEd_Ctx1_BorderSprite                 ; $57C1
    call AnimEd_CoroYield                         ; $57C4
    dec c                                         ; $57C7
    jr nz, jr_003_57c1                            ; $57C8

    ; Then 30 steps right to left along the map row at $9842: a 2 x 2 block of tiles $A0-$A3, then $4A-$4D behind it,
    ; the sprite moving with it.
    ld hl, $9842                                  ; $57CA
    ld b, $1e                                     ; $57CD

jr_003_57cf:
    ld a, $a0                                     ; $57CF
    call Vram_WriteByteSafe                       ; $57D1
    set 5, l                                      ; $57D4
    ld a, $a2                                     ; $57D6
    call Vram_WriteByteSafe                       ; $57D8
    res 5, l                                      ; $57DB
    inc hl                                        ; $57DD
    ld a, $a1                                     ; $57DE
    call Vram_WriteByteSafe                       ; $57E0
    set 5, l                                      ; $57E3
    ld a, $a3                                     ; $57E5
    call Vram_WriteByteSafe                       ; $57E7
    res 5, l                                      ; $57EA
    dec hl                                        ; $57EC
    call AnimEd_Ctx1_BorderSprite                 ; $57ED
    call AnimEd_CoroYield                         ; $57F0
    dec b                                         ; $57F3
    ld a, $4a                                     ; $57F4
    call Vram_WriteByteSafe                       ; $57F6
    set 5, l                                      ; $57F9
    ld a, $4b                                     ; $57FB
    call Vram_WriteByteSafe                       ; $57FD
    res 5, l                                      ; $5800
    inc hl                                        ; $5802
    ld a, $4c                                     ; $5803
    call Vram_WriteByteSafe                       ; $5805
    set 5, l                                      ; $5808
    ld a, $4d                                     ; $580A
    call Vram_WriteByteSafe                       ; $580C
    res 5, l                                      ; $580F
    call AnimEd_Ctx1_BorderSprite                 ; $5811
    call AnimEd_CoroYield                         ; $5814
    dec b                                         ; $5817
    jr nz, jr_003_57cf                            ; $5818

    ; Done: meta-sprite $42 every frame from then on.
jr_003_581a:
    ld a, $42                                     ; $581A
    ld bc, $0200                                  ; $581C
    call Oam_AddMeta_B01_4000                     ; $581F
    call AnimEd_CoroYield                         ; $5822
    jr jr_003_581a                                ; $5825


; ================================================================================================================
; AnimEd_Ctx1_BorderSprite
; Animation editor: the border sprite of context 1.
; -- cross-references, generated from the code --
; Called by: AnimEd_Ctx1_Decor
; Calls: Oam_AddMeta_B01_4000
; ================================================================================================================
; C: L3 pass: executed in BGB in 22 replay(s) of the organic corpus, modes 12 (roms/jp_rev_a/experiments/l3_names/)
AnimEd_Ctx1_BorderSprite::
    ; The picture follows the step count, modulo 8.
    push bc                                       ; $5827
    push hl                                       ; $5828
    ld a, $21                                     ; $5829
    sub b                                         ; $582B
    and $07                                       ; $582C
    ld c, a                                       ; $582E
    ld b, $00                                     ; $582F
    ld hl, AnimEd_Ctx1_BorderSprite_PtrTbl583F    ; $5831
    add hl, bc                                    ; $5834
    ld a, [hl]                                    ; $5835
    ld bc, $0200                                  ; $5836
    call Oam_AddMeta_B01_4000                     ; $5839
    pop hl                                        ; $583C
    pop bc                                        ; $583D
    ret                                           ; $583E



; ================================================================================================================
; AnimEd_Ctx1_BorderSprite_PtrTbl583F
; -- cross-references, generated from the code --
; Data: 8 bytes
; Shown on: mode $12 state $00 (Slide-show / animation editor - init), mode $12 state $0F (Slide-show / animation
;     editor - clear all), mode $12 state $10 (Slide-show / animation editor - pack), mode $12 state $13 (Slide-
;     show / animation editor - test end), mode $12 state $1F (Slide-show / animation editor - sort dialog close),
;     mode $12 state $22 (Slide-show / animation editor - border picker return)
; Address taken by: AnimEd_Ctx1_BorderSprite
; ================================================================================================================
; C: auto: 8 bytes, word table; referenced by AnimEd_Ctx1_BorderSprite. L3 pass: read in BGB in 22 replay(s) of the
; organic corpus, modes 12 (roms/jp_rev_a/experiments/l3_names/)
AnimEd_Ctx1_BorderSprite_PtrTbl583F::
    dw $4342
    dw $4544
    dw $4645
    dw $4847


; ================================================================================================================
; AnimEd_Ctx2_Decor
; Animation editor (mode $12): Context 2: second border animation.
; -- cross-references, generated from the code --
; Calls: AnimEd_CoroYield, AnimEd_Ctx2_BorderSprite, AnimEd_Ctx2_InRange, Oam_AddMeta_B01_4000, Vram_WriteByteSafe
; Address taken by: AnimEd_StartDecorations
; Listed in: AnimEd_Decor_CtxEntryTbl
; ================================================================================================================
; C: context 2: second border animation. L3 pass: executed in BGB in 22 replay(s) of the organic corpus, modes 12
; (roms/jp_rev_a/experiments/l3_names/)
AnimEd_Ctx2_Decor::
    ; 10 frames of the border sprite alone.
    ld bc, $1e0a                                  ; $5847

jr_003_584a:
    call AnimEd_Ctx2_BorderSprite                 ; $584A
    call AnimEd_CoroYield                         ; $584D
    dec c                                         ; $5850
    jr nz, jr_003_584a                            ; $5851

    ; Then 30 steps along the row at $9882, the lower tiles chosen by `AnimEd_Ctx2_InRange` ($4E / $9F inside the
    ; range).
    ld hl, $9882                                  ; $5853
    ld b, $1e                                     ; $5856

jr_003_5858:
    ld a, $9c                                     ; $5858
    call Vram_WriteByteSafe                       ; $585A
    set 5, l                                      ; $585D
    ld a, $49                                     ; $585F
    call AnimEd_Ctx2_InRange                      ; $5861
    jr nc, jr_003_5868                            ; $5864

    ld a, $4e                                     ; $5866

jr_003_5868:
    call Vram_WriteByteSafe                       ; $5868
    res 5, l                                      ; $586B
    inc hl                                        ; $586D
    ld a, $9d                                     ; $586E
    call Vram_WriteByteSafe                       ; $5870
    set 5, l                                      ; $5873
    ld a, $9e                                     ; $5875
    call AnimEd_Ctx2_InRange                      ; $5877
    jr nc, jr_003_587e                            ; $587A

    ld a, $9f                                     ; $587C

jr_003_587e:
    call Vram_WriteByteSafe                       ; $587E
    res 5, l                                      ; $5881
    dec hl                                        ; $5883
    call AnimEd_Ctx2_BorderSprite                 ; $5884
    call AnimEd_CoroYield                         ; $5887
    dec b                                         ; $588A
    jr z, jr_003_58c1                             ; $588B

    ld a, $48                                     ; $588D
    call Vram_WriteByteSafe                       ; $588F
    set 5, l                                      ; $5892
    ld a, $49                                     ; $5894
    call AnimEd_Ctx2_InRange                      ; $5896
    jr nc, jr_003_589d                            ; $5899

    ld a, $4e                                     ; $589B

jr_003_589d:
    call Vram_WriteByteSafe                       ; $589D
    res 5, l                                      ; $58A0
    inc hl                                        ; $58A2
    ld a, $58                                     ; $58A3
    call Vram_WriteByteSafe                       ; $58A5
    set 5, l                                      ; $58A8
    ld a, $49                                     ; $58AA
    call AnimEd_Ctx2_InRange                      ; $58AC
    jr nc, jr_003_58b3                            ; $58AF

    ld a, $4e                                     ; $58B1

jr_003_58b3:
    call Vram_WriteByteSafe                       ; $58B3
    res 5, l                                      ; $58B6
    call AnimEd_Ctx2_BorderSprite                 ; $58B8
    call AnimEd_CoroYield                         ; $58BB
    dec b                                         ; $58BE
    jr nz, jr_003_5858                            ; $58BF

jr_003_58c1:
    ld a, $49                                     ; $58C1

    ; Done: meta-sprite $49 every frame.
    ld bc, $020d                                  ; $58C3
    call Oam_AddMeta_B01_4000                     ; $58C6
    call AnimEd_CoroYield                         ; $58C9
    jr jr_003_58c1                                ; $58CC


; ================================================================================================================
; AnimEd_Ctx2_InRange
; Animation editor (mode $12): Carry if the tile column is within the inner range.
; -- cross-references, generated from the code --
; Called by: AnimEd_Ctx2_Decor
; ================================================================================================================
; C: carry if the tile column is within the inner range. L3 pass: executed in BGB in 22 replay(s) of the organic
; corpus, modes 12 (roms/jp_rev_a/experiments/l3_names/)
AnimEd_Ctx2_InRange::
    ; Column 3 to 16: carry.
    push af                                       ; $58CE
    ld a, l                                       ; $58CF
    and $1f                                       ; $58D0
    cp $03                                        ; $58D2
    jr c, jr_003_58dd                             ; $58D4

    cp $11                                        ; $58D6
    jr nc, jr_003_58dd                            ; $58D8

    pop af                                        ; $58DA
    scf                                           ; $58DB
    ret                                           ; $58DC


    ; Outside: no carry.
jr_003_58dd:
    pop af                                        ; $58DD
    and a                                         ; $58DE
    ret                                           ; $58DF



; ================================================================================================================
; AnimEd_Ctx2_BorderSprite
; Animation editor: the border sprite of context 2.
; -- cross-references, generated from the code --
; Called by: AnimEd_Ctx2_Decor
; Calls: Oam_AddMeta_B01_4000
; ================================================================================================================
; C: L3 pass: executed in BGB in 22 replay(s) of the organic corpus, modes 12 (roms/jp_rev_a/experiments/l3_names/)
AnimEd_Ctx2_BorderSprite::
    ; The picture follows the step count, modulo 8.
    push bc                                       ; $58E0
    push hl                                       ; $58E1
    ld a, $21                                     ; $58E2
    sub b                                         ; $58E4
    and $07                                       ; $58E5
    ld c, a                                       ; $58E7
    ld b, $00                                     ; $58E8
    ld hl, AnimEd_Ctx2_BorderSprite_PtrTbl58F8    ; $58EA
    add hl, bc                                    ; $58ED
    ld a, [hl]                                    ; $58EE
    ld bc, $020d                                  ; $58EF
    call Oam_AddMeta_B01_4000                     ; $58F2
    pop hl                                        ; $58F5
    pop bc                                        ; $58F6
    ret                                           ; $58F7



; ================================================================================================================
; AnimEd_Ctx2_BorderSprite_PtrTbl58F8
; -- cross-references, generated from the code --
; Data: 8 bytes
; Shown on: mode $12 state $00 (Slide-show / animation editor - init), mode $12 state $0F (Slide-show / animation
;     editor - clear all), mode $12 state $10 (Slide-show / animation editor - pack), mode $12 state $13 (Slide-
;     show / animation editor - test end), mode $12 state $1F (Slide-show / animation editor - sort dialog close),
;     mode $12 state $22 (Slide-show / animation editor - border picker return)
; Address taken by: AnimEd_Ctx2_BorderSprite
; ================================================================================================================
; C: auto: 8 bytes, word table; referenced by AnimEd_Ctx2_BorderSprite. L3 pass: read in BGB in 22 replay(s) of the
; organic corpus, modes 12 (roms/jp_rev_a/experiments/l3_names/)
AnimEd_Ctx2_BorderSprite_PtrTbl58F8::
    dw $4a49
    dw $4c4b
    dw $4d4d
    dw $4f4e


; ================================================================================================================
; AnimEd_StartExitTransition
; Starts the editor's closing: the three contexts set to the exit routines (`AnimEd_ExitCtx0`, 1, 2), the first
; frame's three sprites, the top-left corner blanked, the tiles at $9500; then context 0 runs.
; -- cross-references, generated from the code --
; Called by: Mode12_State05_Exit, Mode12_State11_TestStart
; Calls: AnimEd_ExitCtx0, Oam_AddMeta_B01_4000, Oam_HideUnused, Vram_CopyFromBank, Vram_WriteByteSafe
; Writes: wCoroIndex, wCtx0Ret, wCtx1Ret, wCtx2Ret, wSpriteAnimFrame, wSpriteAnimTick
; ================================================================================================================
; C: sets the three exit contexts and draws the transition tiles. L3 pass: executed in BGB in 2 replay(s) of the
; organic corpus, modes 12 (roms/jp_rev_a/experiments/l3_names/)
AnimEd_StartExitTransition::
    ; Two sprite animations reset; the contexts' return addresses.
    ld a, $80                                     ; $5900
    ld [wSpriteAnimTick], a                       ; $5902
    ld [wSpriteAnimTick + $1], a                  ; $5905
    xor a                                         ; $5908
    ld [wSpriteAnimFrame], a                      ; $5909
    ld [wSpriteAnimFrame + $1], a                 ; $590C
    ld a, LOW(AnimEd_ExitCtx0)                    ; $590F
    ld [wCtx0Ret], a                              ; $5911
    ld a, HIGH(AnimEd_ExitCtx0)                   ; $5914
    ld [wCtx0Ret + $1], a                         ; $5916
    ld a, LOW(AnimEd_ExitCtx1)                    ; $5919
    ld [wCtx1Ret], a                              ; $591B
    ld a, HIGH(AnimEd_ExitCtx1)                   ; $591E
    ld [wCtx1Ret + $1], a                         ; $5920
    ld a, LOW(AnimEd_ExitCtx2)                    ; $5923
    ld [wCtx2Ret], a                              ; $5925
    ld a, HIGH(AnimEd_ExitCtx2)                   ; $5928
    ld [wCtx2Ret + $1], a                         ; $592A

    ; The first frame: three sprites.
    xor a                                         ; $592D
    ld [wCoroIndex], a                            ; $592E
    ld a, $77                                     ; $5931
    ld bc, $0058                                  ; $5933
    call Oam_AddMeta_B01_4000                     ; $5936
    ld a, $42                                     ; $5939
    ld bc, $0200                                  ; $593B
    call Oam_AddMeta_B01_4000                     ; $593E
    ld a, $49                                     ; $5941
    ld bc, $020d                                  ; $5943
    call Oam_AddMeta_B01_4000                     ; $5946
    call Oam_HideUnused                           ; $5949
    rst Rst08_WaitVBlank                          ; $594C

    ; The top-left corner's tiles: $60, $61, the rest blank ($FE).
    ld a, $60                                     ; $594D
    ld hl, $9980                                  ; $594F
    call Vram_WriteByteSafe                       ; $5952
    ld a, $61                                     ; $5955
    ld hl, $9981                                  ; $5957
    call Vram_WriteByteSafe                       ; $595A
    ld a, $fe                                     ; $595D
    ld hl, $99a0                                  ; $595F
    call Vram_WriteByteSafe                       ; $5962
    ld a, $fe                                     ; $5965
    ld hl, $99a1                                  ; $5967
    call Vram_WriteByteSafe                       ; $596A
    ld a, $fe                                     ; $596D
    ld hl, $99c0                                  ; $596F
    call Vram_WriteByteSafe                       ; $5972
    ld a, $fe                                     ; $5975
    ld hl, $99c1                                  ; $5977
    call Vram_WriteByteSafe                       ; $597A
    ld a, $fe                                     ; $597D
    ld hl, $99c2                                  ; $597F
    call Vram_WriteByteSafe                       ; $5982
    ld a, $fe                                     ; $5985
    ld hl, $99e0                                  ; $5987
    call Vram_WriteByteSafe                       ; $598A
    ld a, $fe                                     ; $598D
    ld hl, $99e1                                  ; $598F
    call Vram_WriteByteSafe                       ; $5992
    ld a, $fe                                     ; $5995
    ld hl, $99e2                                  ; $5997
    call Vram_WriteByteSafe                       ; $599A

    ; The tiles at $9500; context 0 started.
    farcopy Vram_CopyFromBank, Gfx_0C_5500_Mode12_State0F_ClearAll, $9500, $0060 ; $599D
    call AnimEd_ExitCtx0                          ; $59AB
    ret                                           ; $59AE



; ================================================================================================================
; AnimEd_CoroYield_B
; Animation editor (mode $12): Same switch as 5649 for the exit contexts.
; -- cross-references, generated from the code --
; Called by: AnimEd_ExitCtx0_RowLoop, AnimEd_ExitCtx1, AnimEd_ExitCtx2
; Calls: Oam_HideUnused
; Reads: wCoroIndex
; Writes: wCoroIndex
; Takes the address of: wCoroContext, wCtx0Pad
; ================================================================================================================
; C: same switch as 5649 for the exit contexts. L3 pass: executed in BGB in 2 replay(s) of the organic corpus, modes
; 12 (roms/jp_rev_a/experiments/l3_names/)
AnimEd_CoroYield_B::
    push af                                       ; $59AF
    push bc                                       ; $59B0
    push de                                       ; $59B1
    push hl                                       ; $59B2

    ; Save this context's registers (16 bytes a context).
    ld a, [wCoroIndex]                            ; $59B3
    swap a                                        ; $59B6
    ld c, a                                       ; $59B8
    ld b, $00                                     ; $59B9
    ld hl, wCoroContext                           ; $59BB
    add hl, bc                                    ; $59BE
    ld b, $05                                     ; $59BF

jr_003_59c1:
    pop de                                        ; $59C1
    ld [hl], e                                    ; $59C2
    inc hl                                        ; $59C3
    ld [hl], d                                    ; $59C4
    inc hl                                        ; $59C5
    dec b                                         ; $59C6
    jr nz, jr_003_59c1                            ; $59C7

    ld a, [wCoroIndex]                            ; $59C9
    inc a                                         ; $59CC

    ; Next context; after the third, sprites hidden and a frame waited.
    cp $03                                        ; $59CD
    jr nz, jr_003_59d6                            ; $59CF

    call Oam_HideUnused                           ; $59D1
    rst Rst08_WaitVBlank                          ; $59D4
    xor a                                         ; $59D5

    ; Restore the next context's registers and return into it.
jr_003_59d6:
    ld [wCoroIndex], a                            ; $59D6
    swap a                                        ; $59D9
    ld c, a                                       ; $59DB
    ld b, $00                                     ; $59DC
    ld hl, wCtx0Pad                               ; $59DE
    add hl, bc                                    ; $59E1
    ld b, $05                                     ; $59E2

jr_003_59e4:
    dec hl                                        ; $59E4
    ld d, [hl]                                    ; $59E5
    dec hl                                        ; $59E6
    ld e, [hl]                                    ; $59E7
    push de                                       ; $59E8
    dec b                                         ; $59E9
    jr nz, jr_003_59e4                            ; $59EA

    pop hl                                        ; $59EC
    pop de                                        ; $59ED
    pop bc                                        ; $59EE
    pop af                                        ; $59EF
    ret                                           ; $59F0



; ================================================================================================================
; AnimEd_Exit_CtxEntryTbl
; -- cross-references, generated from the code --
; Data: 6 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: 3 words 59F7 / 5A7A / 5B00 = entry points of AnimEd_ExitCtx0/1/2, the values AnimEd_StartExitTransition stores
; through split immediates; no reader of the table (read in forced runs only)
AnimEd_Exit_CtxEntryTbl::
    dw AnimEd_ExitCtx0
    dw AnimEd_ExitCtx1
    dw AnimEd_ExitCtx2


; ================================================================================================================
; AnimEd_ExitCtx0
; Exit context 0: the grid erased row by row, from the top and left to right, a sprite sweeping along (the opening
; of `AnimEd_Ctx0_Decor` in reverse).
; -- cross-references, generated from the code --
; Called by: AnimEd_StartExitTransition
; Address taken by: AnimEd_StartExitTransition
; Listed in: AnimEd_Exit_CtxEntryTbl
; ================================================================================================================
; C: exit context 0. L3 pass: executed in BGB in 2 replay(s) of the organic corpus, modes 12
; (roms/jp_rev_a/experiments/l3_names/)
AnimEd_ExitCtx0::
    ld hl, $99c0                                  ; $59F7
    ld a, $03                                     ; $59FA


; ================================================================================================================
; AnimEd_ExitCtx0_RowLoop
; One grid row of the closing (3 rows, top first).
; -- cross-references, generated from the code --
; Calls: AnimEd_CoroYield_B, Oam_AddMeta_B01_4000, Vram_WriteByteSafe
; Reads: wSprXTmp, wSprYTmp
; Writes: wSprXTmp, wSprYTmp
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: row loop top (3 rows) of the exit sweep of context 0: blanks two cells per row ($FE) and sweeps 16 columns with a
; sprite (branch target; code read)
AnimEd_ExitCtx0_RowLoop::
    ; The sprite's y; the left edge's two cells blanked ($FE).
    push af                                       ; $59FC
    cpl                                           ; $59FD
    add $05                                       ; $59FE
    swap a                                        ; $5A00
    add $48                                       ; $5A02
    ld [wSprYTmp], a                              ; $5A04
    ld a, $02                                     ; $5A07

jr_003_5a09:
    push af                                       ; $5A09
    ld a, $fe                                     ; $5A0A
    call Vram_WriteByteSafe                       ; $5A0C
    set 5, l                                      ; $5A0F
    call Vram_WriteByteSafe                       ; $5A11
    res 5, l                                      ; $5A14
    inc l                                         ; $5A16
    pop af                                        ; $5A17
    dec a                                         ; $5A18
    jr nz, jr_003_5a09                            ; $5A19

    ; 16 cells, left to right, one a frame: the sweeping sprite, then the cell blanked.
    ld a, $10                                     ; $5A1B

jr_003_5a1d:
    push af                                       ; $5A1D
    cpl                                           ; $5A1E
    add $12                                       ; $5A1F
    sla a                                         ; $5A21
    sla a                                         ; $5A23
    sla a                                         ; $5A25
    add $f8                                       ; $5A27
    ld [wSprXTmp], a                              ; $5A29
    push bc                                       ; $5A2C
    ld a, [wSprXTmp]                              ; $5A2D
    and $10                                       ; $5A30
    swap a                                        ; $5A32
    add $77                                       ; $5A34
    push af                                       ; $5A36
    ld a, [wSprXTmp]                              ; $5A37
    ld b, a                                       ; $5A3A
    ld a, [wSprYTmp]                              ; $5A3B
    ld c, a                                       ; $5A3E
    pop af                                        ; $5A3F
    call Oam_AddMeta_B01_4000                     ; $5A40
    pop bc                                        ; $5A43
    call AnimEd_CoroYield_B                       ; $5A44
    ld a, $fe                                     ; $5A47
    call Vram_WriteByteSafe                       ; $5A49
    set 5, l                                      ; $5A4C
    call Vram_WriteByteSafe                       ; $5A4E
    res 5, l                                      ; $5A51
    dec bc                                        ; $5A53
    inc l                                         ; $5A54
    pop af                                        ; $5A55
    dec a                                         ; $5A56
    jr nz, jr_003_5a1d                            ; $5A57

    ; The right edge's two cells blanked; down to the next grid row.
    ld a, $02                                     ; $5A59

jr_003_5a5b:
    push af                                       ; $5A5B
    ld a, $fe                                     ; $5A5C
    call Vram_WriteByteSafe                       ; $5A5E
    set 5, l                                      ; $5A61
    call Vram_WriteByteSafe                       ; $5A63
    res 5, l                                      ; $5A66
    inc l                                         ; $5A68
    pop af                                        ; $5A69
    dec a                                         ; $5A6A
    jr nz, jr_003_5a5b                            ; $5A6B

    ld a, l                                       ; $5A6D
    add $2c                                       ; $5A6E
    ld l, a                                       ; $5A70
    jr nc, jr_003_5a74                            ; $5A71

    inc h                                         ; $5A73

jr_003_5a74:
    pop af                                        ; $5A74
    dec a                                         ; $5A75
    jp nz, AnimEd_ExitCtx0_RowLoop                ; $5A76

    ret                                           ; $5A79



; ================================================================================================================
; AnimEd_ExitCtx1
; Exit context 1: 15 frames of its sprite only; then a 2 x 2 tile block ($A0-$A3) moves left along map rows 2-3
; from column $11, one column every two frames (tiles $4C / $4D for the frame between), the column it leaves
; blanked; then its sprite until the closing ends.
; -- cross-references, generated from the code --
; Calls: AnimEd_CoroYield_B, AnimEd_ExitCtx1_Sprite, Vram_WriteByteSafe
; Address taken by: AnimEd_StartExitTransition
; Listed in: AnimEd_Exit_CtxEntryTbl
; ================================================================================================================
; C: exit context 1. L3 pass: executed in BGB in 2 replay(s) of the organic corpus, modes 12
; (roms/jp_rev_a/experiments/l3_names/)
AnimEd_ExitCtx1::
    ; 15 frames of the sprite.
    ld bc, $1e0f                                  ; $5A7A

jr_003_5a7d:
    call AnimEd_ExitCtx1_Sprite                   ; $5A7D
    call AnimEd_CoroYield_B                       ; $5A80
    dec c                                         ; $5A83
    jr nz, jr_003_5a7d                            ; $5A84

    ; 30 frames: the block one column further left every two frames.
    ld hl, $9851                                  ; $5A86
    ld b, $1e                                     ; $5A89

jr_003_5a8b:
    ld a, $a1                                     ; $5A8B
    call Vram_WriteByteSafe                       ; $5A8D
    set 5, l                                      ; $5A90
    ld a, $a3                                     ; $5A92
    call Vram_WriteByteSafe                       ; $5A94
    res 5, l                                      ; $5A97
    dec hl                                        ; $5A99
    ld a, $a0                                     ; $5A9A
    call Vram_WriteByteSafe                       ; $5A9C
    set 5, l                                      ; $5A9F
    ld a, $a2                                     ; $5AA1
    call Vram_WriteByteSafe                       ; $5AA3
    res 5, l                                      ; $5AA6
    inc hl                                        ; $5AA8
    dec b                                         ; $5AA9
    call AnimEd_ExitCtx1_Sprite                   ; $5AAA
    call AnimEd_CoroYield_B                       ; $5AAD
    ld a, $fe                                     ; $5AB0
    call Vram_WriteByteSafe                       ; $5AB2
    set 5, l                                      ; $5AB5
    ld a, $fe                                     ; $5AB7
    call Vram_WriteByteSafe                       ; $5AB9
    res 5, l                                      ; $5ABC
    dec hl                                        ; $5ABE
    ld a, $4c                                     ; $5ABF
    call Vram_WriteByteSafe                       ; $5AC1
    set 5, l                                      ; $5AC4
    ld a, $4d                                     ; $5AC6
    call Vram_WriteByteSafe                       ; $5AC8
    res 5, l                                      ; $5ACB
    dec b                                         ; $5ACD
    call AnimEd_ExitCtx1_Sprite                   ; $5ACE
    call AnimEd_CoroYield_B                       ; $5AD1
    ld a, b                                       ; $5AD4
    and a                                         ; $5AD5
    jr nz, jr_003_5a8b                            ; $5AD6

    ; Done: the sprite only.
jr_003_5ad8:
    call AnimEd_ExitCtx1_Sprite                   ; $5AD8
    call AnimEd_CoroYield_B                       ; $5ADB
    jr jr_003_5ad8                                ; $5ADE


; ================================================================================================================
; AnimEd_ExitCtx1_Sprite
; Animation editor: the exit sprite of context 1.
; -- cross-references, generated from the code --
; Called by: AnimEd_ExitCtx1
; Calls: Oam_AddMeta_B01_4000
; ================================================================================================================
; C: L3 pass: executed in BGB in 2 replay(s) of the organic corpus, modes 12 (roms/jp_rev_a/experiments/l3_names/)
AnimEd_ExitCtx1_Sprite::
    ; The picture follows the step count, modulo 8.
    push bc                                       ; $5AE0
    push hl                                       ; $5AE1
    ld a, $02                                     ; $5AE2
    add b                                         ; $5AE4
    and $07                                       ; $5AE5
    ld c, a                                       ; $5AE7
    ld b, $00                                     ; $5AE8
    ld hl, AnimEd_ExitCtx1_Sprite_PtrTbl5AF8      ; $5AEA
    add hl, bc                                    ; $5AED
    ld a, [hl]                                    ; $5AEE
    ld bc, $0200                                  ; $5AEF
    call Oam_AddMeta_B01_4000                     ; $5AF2
    pop hl                                        ; $5AF5
    pop bc                                        ; $5AF6
    ret                                           ; $5AF7



; ================================================================================================================
; AnimEd_ExitCtx1_Sprite_PtrTbl5AF8
; -- cross-references, generated from the code --
; Data: 8 bytes
; Shown on: mode $12 state $05 (Slide-show / animation editor - exit), mode $12 state $11 (Slide-show / animation
;     editor - test start)
; Address taken by: AnimEd_ExitCtx1_Sprite
; ================================================================================================================
; C: auto: 8 bytes, word table; referenced by AnimEd_ExitCtx1_Sprite. L3 pass: read in BGB in 2 replay(s) of the
; organic corpus, modes 12 (roms/jp_rev_a/experiments/l3_names/)
AnimEd_ExitCtx1_Sprite_PtrTbl5AF8::
    dw $4342
    dw $4544
    dw $4645
    dw $4847


; ================================================================================================================
; AnimEd_ExitCtx2
; Exit context 2: the same on map rows 4-5 with tiles $9C-$9F; between columns 3 and $10
; (`AnimEd_ExitCtx2_InRange`) the lower row keeps the frame line ($9F, $4E, $4F); the block leaves $58 above and
; $49 or $4E below.
; -- cross-references, generated from the code --
; Calls: AnimEd_CoroYield_B, AnimEd_ExitCtx2_InRange, AnimEd_ExitCtx2_Sprite, Vram_WriteByteSafe
; Address taken by: AnimEd_StartExitTransition
; Listed in: AnimEd_Exit_CtxEntryTbl
; ================================================================================================================
; C: exit context 2. L3 pass: executed in BGB in 2 replay(s) of the organic corpus, modes 12
; (roms/jp_rev_a/experiments/l3_names/)
AnimEd_ExitCtx2::
    ; 15 frames of the sprite.
    ld bc, $1e0f                                  ; $5B00

jr_003_5b03:
    call AnimEd_ExitCtx2_Sprite                   ; $5B03
    call AnimEd_CoroYield_B                       ; $5B06
    dec c                                         ; $5B09
    jr nz, jr_003_5b03                            ; $5B0A

    ; 30 frames: the block one column further left every two frames.
    ld hl, $9891                                  ; $5B0C
    ld b, $1e                                     ; $5B0F

jr_003_5b11:
    ld a, $9d                                     ; $5B11
    call Vram_WriteByteSafe                       ; $5B13
    set 5, l                                      ; $5B16
    ld a, $9e                                     ; $5B18
    call AnimEd_ExitCtx2_InRange                  ; $5B1A
    jr nc, jr_003_5b21                            ; $5B1D

    ld a, $9f                                     ; $5B1F

jr_003_5b21:
    call Vram_WriteByteSafe                       ; $5B21
    res 5, l                                      ; $5B24
    dec hl                                        ; $5B26
    ld a, $9c                                     ; $5B27
    call Vram_WriteByteSafe                       ; $5B29
    set 5, l                                      ; $5B2C
    ld a, $49                                     ; $5B2E
    call AnimEd_ExitCtx2_InRange                  ; $5B30
    jr nc, jr_003_5b37                            ; $5B33

    ld a, $4e                                     ; $5B35

jr_003_5b37:
    call Vram_WriteByteSafe                       ; $5B37
    res 5, l                                      ; $5B3A
    inc hl                                        ; $5B3C
    dec b                                         ; $5B3D
    call AnimEd_ExitCtx2_Sprite                   ; $5B3E
    call AnimEd_CoroYield_B                       ; $5B41
    ld a, b                                       ; $5B44
    and a                                         ; $5B45
    jr z, jr_003_5b7e                             ; $5B46

    ld a, $fe                                     ; $5B48
    call Vram_WriteByteSafe                       ; $5B4A
    set 5, l                                      ; $5B4D
    ld a, $fe                                     ; $5B4F
    call AnimEd_ExitCtx2_InRange                  ; $5B51
    jr nc, jr_003_5b58                            ; $5B54

    ld a, $4f                                     ; $5B56

jr_003_5b58:
    call Vram_WriteByteSafe                       ; $5B58
    res 5, l                                      ; $5B5B
    dec hl                                        ; $5B5D
    ld a, $58                                     ; $5B5E
    call Vram_WriteByteSafe                       ; $5B60
    set 5, l                                      ; $5B63
    ld a, $49                                     ; $5B65
    call AnimEd_ExitCtx2_InRange                  ; $5B67
    jr nc, jr_003_5b6e                            ; $5B6A

    ld a, $4e                                     ; $5B6C

jr_003_5b6e:
    call Vram_WriteByteSafe                       ; $5B6E
    res 5, l                                      ; $5B71
    dec b                                         ; $5B73
    call AnimEd_ExitCtx2_Sprite                   ; $5B74
    call AnimEd_CoroYield_B                       ; $5B77
    ld a, b                                       ; $5B7A
    and a                                         ; $5B7B
    jr nz, jr_003_5b11                            ; $5B7C

    ; Done: the sprite only.
jr_003_5b7e:
    call AnimEd_ExitCtx2_Sprite                   ; $5B7E
    call AnimEd_CoroYield_B                       ; $5B81
    jr jr_003_5b7e                                ; $5B84


; ================================================================================================================
; AnimEd_ExitCtx2_InRange
; Animation editor: the range test of the exit, context 2.
; -- cross-references, generated from the code --
; Called by: AnimEd_ExitCtx2
; ================================================================================================================
; C: L3 pass: executed in BGB in 2 replay(s) of the organic corpus, modes 12 (roms/jp_rev_a/experiments/l3_names/)
AnimEd_ExitCtx2_InRange::
    ; Column 3 to 16: carry.
    push af                                       ; $5B86
    ld a, l                                       ; $5B87
    and $1f                                       ; $5B88
    cp $03                                        ; $5B8A
    jr c, jr_003_5b95                             ; $5B8C

    cp $11                                        ; $5B8E
    jr nc, jr_003_5b95                            ; $5B90

    pop af                                        ; $5B92
    scf                                           ; $5B93
    ret                                           ; $5B94


    ; Outside: no carry.
jr_003_5b95:
    pop af                                        ; $5B95
    and a                                         ; $5B96
    ret                                           ; $5B97



; ================================================================================================================
; AnimEd_ExitCtx2_Sprite
; Animation editor: the exit sprite of context 2.
; -- cross-references, generated from the code --
; Called by: AnimEd_ExitCtx2
; Calls: Oam_AddMeta_B01_4000
; ================================================================================================================
; C: L3 pass: executed in BGB in 2 replay(s) of the organic corpus, modes 12 (roms/jp_rev_a/experiments/l3_names/)
AnimEd_ExitCtx2_Sprite::
    ; The picture follows the step count, modulo 8.
    push bc                                       ; $5B98
    push hl                                       ; $5B99
    ld a, $02                                     ; $5B9A
    add b                                         ; $5B9C
    and $07                                       ; $5B9D
    ld c, a                                       ; $5B9F
    ld b, $00                                     ; $5BA0
    ld hl, AnimEd_ExitCtx2_Sprite_PtrTbl5BB0      ; $5BA2
    add hl, bc                                    ; $5BA5
    ld a, [hl]                                    ; $5BA6
    ld bc, $020d                                  ; $5BA7
    call Oam_AddMeta_B01_4000                     ; $5BAA
    pop hl                                        ; $5BAD
    pop bc                                        ; $5BAE
    ret                                           ; $5BAF



; ================================================================================================================
; AnimEd_ExitCtx2_Sprite_PtrTbl5BB0
; -- cross-references, generated from the code --
; Data: 8 bytes
; Shown on: mode $12 state $05 (Slide-show / animation editor - exit), mode $12 state $11 (Slide-show / animation
;     editor - test start)
; Address taken by: AnimEd_ExitCtx2_Sprite
; ================================================================================================================
; C: auto: 8 bytes, word table; referenced by AnimEd_ExitCtx2_Sprite. L3 pass: read in BGB in 2 replay(s) of the
; organic corpus, modes 12 (roms/jp_rev_a/experiments/l3_names/)
AnimEd_ExitCtx2_Sprite_PtrTbl5BB0::
    dw $4a49
    dw $4c4b
    dw $4d4d
    dw $4f4e


; ================================================================================================================
; AnimEd_DrawFrameSprites
; Animation editor (mode $12): Two fixed sprites of the editor frame.
; -- cross-references, generated from the code --
; Called by: Mode12_State0F_ClearAll, Mode12_State10_Pack
; Calls: Oam_AddMeta_B01_4000
; ================================================================================================================
; C: two fixed sprites of the editor frame. L3 pass: executed in BGB in 1 replay(s) of the organic corpus, modes 12
; (roms/jp_rev_a/experiments/l3_names/)
AnimEd_DrawFrameSprites::
    ld a, $49                                     ; $5BB8
    ld bc, $020d                                  ; $5BBA
    call Oam_AddMeta_B01_4000                     ; $5BBD
    ld a, $42                                     ; $5BC0
    ld bc, $0200                                  ; $5BC2
    call Oam_AddMeta_B01_4000                     ; $5BC5
    ret                                           ; $5BC8



; ================================================================================================================
; AnimEd_LoadEntryThumb
; Animation editor (mode $12): Loads the thumbnail tiles of the current entry (far 02:517B) or the blank picture
; tiles.
; -- cross-references, generated from the code --
; Called by: AnimEd_ChangeEntryValue, AnimEd_MoveEntryCursor, AnimEd_MoveRangeEnd, Mode12_State00_Init,
;     Mode12_State01_Browse, Mode12_State04_ToggleLoop, Mode12_State0A_RangeAnim, Mode12_State0F_ClearAll (+ 4
;     more)
; Calls: Photo_GetSramAddress_Far, Vram_CopyFromBank
; Reads: wCurEntryValue
; Writes: hFarcallAArg, wPreviewWait
; ================================================================================================================
; C: loads the thumbnail tiles of the current entry (far 02:517B) or the blank picture tiles
AnimEd_LoadEntryThumb::
    xor a                                         ; $5BC9
    ld [wPreviewWait], a                          ; $5BCA
    ld a, [wCurEntryValue]                        ; $5BCD

    ; An empty entry ($FE / $FF): the blank picture tiles.
    cp $fe                                        ; $5BD0
    jr nc, jr_003_5c1e                            ; $5BD2

    bit 7, a                                      ; $5BD4
    jr z, jr_003_5bdc                             ; $5BD6

    ; Bit 7: an Album B picture (30 + n).
    res 7, a                                      ; $5BD8
    add $1e                                       ; $5BDA

jr_003_5bdc:
    ldh [hFarcallAArg], a                         ; $5BDC
    farcall Photo_GetSramAddress_Far              ; $5BDE

    ; The thumbnail after the image: three rows of $40 bytes to $91A0, then four 8-byte pieces.
    ld hl, $0e00                                  ; $5BE6
    add hl, bc                                    ; $5BE9
    ld de, $91a0                                  ; $5BEA
    ld b, $03                                     ; $5BED

jr_003_5bef:
    push af                                       ; $5BEF
    push bc                                       ; $5BF0
    ld bc, $0040                                  ; $5BF1
    call Vram_CopyFromBank                        ; $5BF4
    ld a, e                                       ; $5BF7
    add $40                                       ; $5BF8
    ld e, a                                       ; $5BFA
    jr nc, jr_003_5bfe                            ; $5BFB

    inc d                                         ; $5BFD

jr_003_5bfe:
    pop bc                                        ; $5BFE
    pop af                                        ; $5BFF
    dec b                                         ; $5C00
    jr nz, jr_003_5bef                            ; $5C01

    ld b, $04                                     ; $5C03

jr_003_5c05:
    push af                                       ; $5C05
    push bc                                       ; $5C06
    ld bc, $0008                                  ; $5C07
    call Vram_CopyFromBank                        ; $5C0A
    ld a, e                                       ; $5C0D
    add $08                                       ; $5C0E
    ld e, a                                       ; $5C10
    jr nc, jr_003_5c14                            ; $5C11

    inc d                                         ; $5C13

jr_003_5c14:
    ld bc, $0008                                  ; $5C14
    add hl, bc                                    ; $5C17
    pop bc                                        ; $5C18
    pop af                                        ; $5C19
    dec b                                         ; $5C1A
    jr nz, jr_003_5c05                            ; $5C1B

    ret                                           ; $5C1D


jr_003_5c1e:
    farcopy Vram_CopyFromBank, Gfx_0C_5100_Mode12_State0F_ClearAll, $9100, $0380 ; $5C1E
    ret                                           ; $5C2C



; ================================================================================================================
; AnimEd_PreviewTick
; Animation editor (mode $12): After 5 frames reduces the entry's photo to 64x56 and copies it to VRAM $9100.
; -- cross-references, generated from the code --
; Called by: Mode12_State01_Browse, Mode12_State02_EditEntry, Mode12_State09_RangeBrowse,
;     Mode12_State0B_RangeSelect
; Calls: Img_ReduceTo64x56, Photo_GetSramAddress_Far, Vram_CopyFromBank
; Reads: hKeysHeldSticky, hKeysNewSticky, hKeysRepeatSticky, wCurEntryValue, wPreviewWait
; Writes: hFarcallAArg, hKeysHeld, hKeysNew, hKeysNewRepeat, wPreviewWait
; Takes the address of: wPreviewImage
; ================================================================================================================
; C: after 5 frames reduces the entry's photo to 64x56 and copies it to VRAM $9100
AnimEd_PreviewTick::
    ld a, [wPreviewWait]                          ; $5C2D

    ; Count 5 frames after a change ($FF: done).
    cp $05                                        ; $5C30
    jr z, jr_003_5c3c                             ; $5C32

    cp $ff                                        ; $5C34
    ret z                                         ; $5C36

    inc a                                         ; $5C37
    ld [wPreviewWait], a                          ; $5C38
    ret                                           ; $5C3B


jr_003_5c3c:
    inc a                                         ; $5C3C
    ld [wPreviewWait], a                          ; $5C3D
    ld a, [wCurEntryValue]                        ; $5C40
    cp $fe                                        ; $5C43
    ret nc                                        ; $5C45

    bit 7, a                                      ; $5C46
    jr z, jr_003_5c4e                             ; $5C48

    res 7, a                                      ; $5C4A
    add $1e                                       ; $5C4C

jr_003_5c4e:
    ldh [hFarcallAArg], a                         ; $5C4E
    farcall Photo_GetSramAddress_Far              ; $5C50
    ld l, a                                       ; $5C58
    push hl                                       ; $5C59
    push bc                                       ; $5C5A
    ld hl, sp+$00                                 ; $5C5B
    ld bc, wPreviewImage                          ; $5C5D

    ; The photo reduced to 64 x 56; carry: the reduction was cut short by a key, which is put back for the editor.
    call Img_ReduceTo64x56                        ; $5C60
    pop bc                                        ; $5C63
    pop hl                                        ; $5C64
    jr nc, jr_003_5c78                            ; $5C65

    xor a                                         ; $5C67
    ld [wPreviewWait], a                          ; $5C68
    ldh a, [hKeysHeldSticky]                      ; $5C6B
    ldh [hKeysHeld], a                            ; $5C6D
    ldh a, [hKeysNewSticky]                       ; $5C6F
    ldh [hKeysNew], a                             ; $5C71
    ldh a, [hKeysRepeatSticky]                    ; $5C73
    ldh [hKeysNewRepeat], a                       ; $5C75
    ret                                           ; $5C77


jr_003_5c78:
    ld a, $00                                     ; $5C78

    ; Done: $380 bytes to $9100.
    ld hl, wPreviewImage                          ; $5C7A
    ld de, $9100                                  ; $5C7D
    ld bc, $0380                                  ; $5C80
    call Vram_CopyFromBank                        ; $5C83
    ret                                           ; $5C86



; ================================================================================================================
; AnimEd_ShowBorderDigits
; Animation editor (mode $12): Two digit tiles of the border number.
; -- cross-references, generated from the code --
; Called by: Mode12_State00_Init, Mode12_State0F_ClearAll, Mode12_State10_Pack, Mode12_State13_TestEnd,
;     Mode12_State1F_SortDialogClose, Mode12_State22_BorderPickerReturn
; Calls: AnimEd_CopyDigitTile, AnimEd_SplitDecimal
; Reads: wAnimBorder
; ================================================================================================================
; C: two digit tiles of the border number
AnimEd_ShowBorderDigits::
    ld a, [wAnimBorder]                           ; $5C87
    call AnimEd_SplitDecimal                      ; $5C8A
    push af                                       ; $5C8D
    ld de, $8b20                                  ; $5C8E
    ld a, c                                       ; $5C91
    call AnimEd_CopyDigitTile                     ; $5C92
    pop af                                        ; $5C95
    call AnimEd_CopyDigitTile                     ; $5C96
    ret                                           ; $5C99



; ================================================================================================================
; AnimEd_ShowEntryValue
; Animation editor (mode $12): Digits of the current entry value or the empty marker.
; -- cross-references, generated from the code --
; Called by: AnimEd_ChangeEntryValue, AnimEd_MoveEntryCursor, AnimEd_MoveRangeEnd, Mode12_State00_Init,
;     Mode12_State01_Browse, Mode12_State02_EditEntry, Mode12_State04_ToggleLoop, Mode12_State0A_RangeAnim (+ 5
;     more)
; Calls: AnimEd_CopyDigitTile, AnimEd_SplitDecimal, Vram_CopyFromBank
; Reads: wCurEntryValue
; ================================================================================================================
; C: digits of the current entry value or the empty marker
AnimEd_ShowEntryValue::
    ; $FE and $FF: the marker for no picture, and blanks after it.
    ld a, [wCurEntryValue]                        ; $5C9A
    cp $fe                                        ; $5C9D
    jr c, jr_003_5ccc                             ; $5C9F

    farcopy Vram_CopyFromBank, Gfx_0C_5FA0_AnimEd_ShowEntryValue, $8aa0, $0040 ; $5CA1
    farcopy Vram_CopyFromBank, Gfx_0C_4FF0_AnimEd_ShowEntryValue, $8be0, $0010 ; $5CAF
    farcopy Vram_CopyFromBank, Gfx_0C_4FF0_AnimEd_ShowEntryValue, $8bf0, $0010 ; $5CBD
    ret                                           ; $5CCB


    ; The two digits.
jr_003_5ccc:
    call AnimEd_SplitDecimal                      ; $5CCC
    push af                                       ; $5CCF
    ld de, $8aa0                                  ; $5CD0
    ld a, c                                       ; $5CD3
    call AnimEd_CopyDigitTile                     ; $5CD4
    pop af                                        ; $5CD7
    call AnimEd_CopyDigitTile                     ; $5CD8
    ld a, [wCurEntryValue]                        ; $5CDB
    bit 7, a                                      ; $5CDE
    jr nz, jr_003_5cf1                            ; $5CE0

    ; The label of a photo,
    farcopy Vram_CopyFromBank, Gfx_0C_5B40_AnimEd_ShowEntryValue, $8be0, $0020 ; $5CE2
    ret                                           ; $5CF0


    ; or the label of a stock picture.
jr_003_5cf1:
    farcopy Vram_CopyFromBank, Gfx_0C_5B60_AnimEd_ShowEntryValue, $8be0, $0020 ; $5CF1
    ret                                           ; $5CFF



; ================================================================================================================
; AnimEd_ShowEntryIndex
; Animation editor (mode $12): Digits of the entry index.
; -- cross-references, generated from the code --
; Called by: AnimEd_MoveEntryCursor, AnimEd_MoveRangeEnd, Mode12_State00_Init, Mode12_State02_EditEntry,
;     Mode12_State04_ToggleLoop, Mode12_State0A_RangeAnim, Mode12_State0F_ClearAll, Mode12_State10_Pack (+ 3 more)
; Calls: AnimEd_CopyDigitTile, AnimEd_SplitDecimal
; Reads: wCurEntryIndex
; ================================================================================================================
; C: digits of the entry index
AnimEd_ShowEntryIndex::
    ld a, [wCurEntryIndex]                        ; $5D00
    call AnimEd_SplitDecimal                      ; $5D03
    push af                                       ; $5D06
    ld de, $8ae0                                  ; $5D07
    ld a, c                                       ; $5D0A
    call AnimEd_CopyDigitTile                     ; $5D0B
    pop af                                        ; $5D0E
    call AnimEd_CopyDigitTile                     ; $5D0F
    ret                                           ; $5D12



; ================================================================================================================
; AnimEd_ShowLoopFlag
; Animation editor (mode $12): Loop on / off indicator tiles.
; -- cross-references, generated from the code --
; Called by: Mode12_State04_ToggleLoop, Mode12_State0F_ClearAll, Mode12_State10_Pack,
;     Mode12_State1F_SortDialogClose
; Calls: Vram_CopyFromBank
; Reads: wAnimLoopFlag
; ================================================================================================================
; C: loop on / off indicator tiles
AnimEd_ShowLoopFlag::
    ld a, [wAnimLoopFlag]                         ; $5D13
    and a                                         ; $5D16
    jr nz, jr_003_5d36                            ; $5D17

    farcopy Vram_CopyFromBank, Gfx_0C_5C80_AnimEd_ShowLoopFlag, $97c0, $0020 ; $5D19
    farcopy Vram_CopyFromBank, Gfx_0C_5770_AnimEd_ShowLoopFlag, $9770, $0010 ; $5D27
    ret                                           ; $5D35


jr_003_5d36:
    farcopy Vram_CopyFromBank, Gfx_0C_5CA0_AnimEd_Ctx0_Decor, $97c0, $0020 ; $5D36
    farcopy Vram_CopyFromBank, Gfx_0C_5CC0_AnimEd_Ctx0_Decor, $9770, $0010 ; $5D44
    ret                                           ; $5D52



; ================================================================================================================
; AnimEd_ShowSpeed
; Animation editor (mode $12): Digits of the animation speed.
; -- cross-references, generated from the code --
; Called by: Mode12_State00_Init, Mode12_State03_EditSpeed, Mode12_State0F_ClearAll, Mode12_State10_Pack,
;     Mode12_State13_TestEnd, Mode12_State1F_SortDialogClose, Mode12_State22_BorderPickerReturn
; Calls: AnimEd_CopyDigitTile, AnimEd_SplitDecimal
; Reads: wAnimSpeed
; ================================================================================================================
; C: digits of the animation speed
AnimEd_ShowSpeed::
    ld a, [wAnimSpeed]                            ; $5D53
    cpl                                           ; $5D56
    add $63                                       ; $5D57
    call AnimEd_SplitDecimal                      ; $5D59
    push af                                       ; $5D5C
    ld de, $8b60                                  ; $5D5D
    ld a, c                                       ; $5D60
    call AnimEd_CopyDigitTile                     ; $5D61
    pop af                                        ; $5D64
    call AnimEd_CopyDigitTile                     ; $5D65
    ret                                           ; $5D68



; ================================================================================================================
; AnimEd_ClearAll
; Animation editor (mode $12): Empties the list ($FE).
; -- cross-references, generated from the code --
; Called by: Mode12_State0F_ClearAll
; Writes: wAnimBorder, wAnimSpeed
; Takes the address of: wAnimList, wAnimTimingGuardLo, wDirtyFlag
; ================================================================================================================
; C: empties the list ($FE)
AnimEd_ClearAll::
    ; 47 empty entries.
    ld hl, wAnimList                              ; $5D69
    ld a, $fe                                     ; $5D6C
    ld b, $2f                                     ; $5D6E

jr_003_5d70:
    ld [hl+], a                                   ; $5D70
    dec b                                         ; $5D71
    jr nz, jr_003_5d70                            ; $5D72

    ; The timing guard, the 47 timings at 0.
    xor a                                         ; $5D74
    ld [hl], a                                    ; $5D75
    ld hl, wAnimTimingGuardLo                     ; $5D76
    ld a, $ff                                     ; $5D79
    ld [hl+], a                                   ; $5D7B
    xor a                                         ; $5D7C
    ld b, $2f                                     ; $5D7D

jr_003_5d7f:
    ld [hl+], a                                   ; $5D7F
    dec b                                         ; $5D80
    jr nz, jr_003_5d7f                            ; $5D81

    ; The end guard, speed 9, border 0; the change is noted.
    ld a, $ff                                     ; $5D83
    ld [hl], a                                    ; $5D85
    ld a, $09                                     ; $5D86
    ld [wAnimSpeed], a                            ; $5D88
    xor a                                         ; $5D8B
    ld [wAnimBorder], a                           ; $5D8C
    ld hl, wDirtyFlag                             ; $5D8F
    inc [hl]                                      ; $5D92
    ret                                           ; $5D93



; ================================================================================================================
; AnimEd_InitEditor
; Animation editor (mode $12): Resets the editor variables and loads the first entry.
; -- cross-references, generated from the code --
; Called by: Mode12_State00_Init, Mode12_State0F_ClearAll, Mode12_State13_TestEnd
; Calls: AnimEd_LoadMenuTiles
; Reads: wCurEntryIndex
; Writes: wCurEntryIndex, wCurEntryValue, wEditorRangeMode, wPreviewWait, wSpriteAnimFrame, wSpriteAnimTick
; Takes the address of: wAnimList, wSparkLife
; ================================================================================================================
; C: resets the editor variables and loads the first entry
AnimEd_InitEditor::
    ; Cursor on the first entry, animations at their start.
    xor a                                         ; $5D94
    ld [wEditorRangeMode], a                      ; $5D95
    ld [wCurEntryValue], a                        ; $5D98
    ld [wCurEntryIndex], a                        ; $5D9B
    ld [wSpriteAnimTick + $2], a                  ; $5D9E
    ld [wSpriteAnimFrame + $2], a                 ; $5DA1
    ld [wSpriteAnimTick + $3], a                  ; $5DA4
    ld [wSpriteAnimFrame + $3], a                 ; $5DA7
    ld [wSpriteAnimTick + $5], a                  ; $5DAA
    ld [wSpriteAnimFrame + $5], a                 ; $5DAD
    ld [wPreviewWait], a                          ; $5DB0
    ld hl, wSparkLife                             ; $5DB3
    ld b, $10                                     ; $5DB6

    ; No spark alive.
jr_003_5db8:
    ld [hl+], a                                   ; $5DB8
    dec b                                         ; $5DB9
    jr nz, jr_003_5db8                            ; $5DBA

    ; The value under the cursor, and the menu's highlight.
    ld a, [wCurEntryIndex]                        ; $5DBC
    ld c, a                                       ; $5DBF
    ld b, $00                                     ; $5DC0
    ld hl, wAnimList                              ; $5DC2
    add hl, bc                                    ; $5DC5
    ld a, [hl]                                    ; $5DC6
    ld [wCurEntryValue], a                        ; $5DC7
    call AnimEd_LoadMenuTiles                     ; $5DCA
    ret                                           ; $5DCD



; ================================================================================================================
; AnimEd_LoadMenuTiles
; Animation editor (mode $12): Tiles for the highlighted tool menu entry.
; -- cross-references, generated from the code --
; Called by: AnimEd_InitEditor, Mode12_State08_ToolsMenu, Mode12_State22_BorderPickerReturn
; Calls: Vram_CopyFromBank
; Reads: wEditorMenuOption
; ================================================================================================================
; C: tiles for the highlighted tool menu entry. L3 pass: executed in BGB in 22 replay(s) of the organic corpus, modes
; 12 (roms/jp_rev_a/experiments/l3_names/)
AnimEd_LoadMenuTiles::
    ; 6-byte records: source, destination, length.
    ld a, [wEditorMenuOption]                     ; $5DCE
    sla a                                         ; $5DD1
    ld c, a                                       ; $5DD3
    sla a                                         ; $5DD4
    add c                                         ; $5DD6
    ld c, a                                       ; $5DD7
    ld b, $00                                     ; $5DD8
    ld hl, AnimEd_LoadMenuTiles_Tbl5DF1           ; $5DDA

    ; All from bank $0C.
    add hl, bc                                    ; $5DDD
    ld c, [hl]                                    ; $5DDE
    inc hl                                        ; $5DDF
    ld b, [hl]                                    ; $5DE0
    inc hl                                        ; $5DE1
    push bc                                       ; $5DE2
    ld e, [hl]                                    ; $5DE3
    inc hl                                        ; $5DE4
    ld d, [hl]                                    ; $5DE5
    inc hl                                        ; $5DE6
    ld c, [hl]                                    ; $5DE7
    inc hl                                        ; $5DE8
    ld b, [hl]                                    ; $5DE9
    pop hl                                        ; $5DEA
    ld a, $0c                                     ; $5DEB
    call Vram_CopyFromBank                        ; $5DED
    ret                                           ; $5DF0



; ================================================================================================================
; AnimEd_LoadMenuTiles_Tbl5DF1
; -- cross-references, generated from the code --
; Data: 30 bytes
; Shown on: mode $12 state $00 (Slide-show / animation editor - init), mode $12 state $08 (Slide-show / animation
;     editor - tools menu), mode $12 state $0F (Slide-show / animation editor - clear all), mode $12 state $13
;     (Slide-show / animation editor - test end), mode $12 state $22 (Slide-show / animation editor - border
;     picker return)
; Address taken by: AnimEd_LoadMenuTiles
; ================================================================================================================
; C: 5 records of 6 bytes {src lo, src hi, dst lo, dst hi, len lo, len hi}, bank $0C: 5A40 -> $8D50, 5AC0 -> $8DD0,
; 6100 -> $8E50, 5B80 -> $8ED0, 5C00 -> $8F50, 0x80 bytes each; AnimEd_LoadMenuTiles (03:5DCE) selects the record with
; $D719
AnimEd_LoadMenuTiles_Tbl5DF1::
    dw Gfx_0C_5A40_AnimEd_LoadMenuTiles_Entries0to1
    db $50, $8d, $80, $00
    dw Gfx_0C_5A40_AnimEd_LoadMenuTiles_Entries0to1 + $80
    db $d0, $8d, $80, $00
    dw Gfx_0C_6020_AnimEd_Ctx0_Decor + $E0
    db $50, $8e, $80, $00
    dw Gfx_0C_5B60_AnimEd_ShowEntryValue + $20
    db $d0, $8e, $80, $00
    dw Gfx_0C_5B60_AnimEd_ShowEntryValue + $A0
    db $50, $8f, $80, $00


; ================================================================================================================
; AnimEd_ClearSparks
; Animation editor (mode $12): Zeroes the 16 spark lifetimes.
; -- cross-references, generated from the code --
; Called by: Mode12_State01_Browse, Mode12_State03_EditSpeed, Mode12_State04_ToggleLoop, Mode12_State20_BorderRow
; Takes the address of: wSparkLife
; ================================================================================================================
; C: zeroes the 16 spark lifetimes
AnimEd_ClearSparks::
    xor a                                         ; $5E0F
    ld hl, wSparkLife                             ; $5E10
    ld b, $10                                     ; $5E13

jr_003_5e15:
    ld [hl+], a                                   ; $5E15
    dec b                                         ; $5E16
    jr nz, jr_003_5e15                            ; $5E17

    ret                                           ; $5E19



; ================================================================================================================
; AnimEd_SpawnSpark
; When an entry gets a value: a spark (one of a ring of 16, life 32 frames) flies from the picture's place in the
; top strips to the entry's grid cell, with its sound. Start: x = 4 x the number + $10 (a blank: x $94), y $11 for
; a photo or $04 for a stock picture (bit 7); target: the cell of entry index + 1 (x 8 x column + $10, y 16 x row
; + $60); the 8.8 velocity = (target - start) / 32 on each axis, so it lands in 32 frames.
; -- cross-references, generated from the code --
; Called by: Mode12_State02_EditEntry
; Reads: wCurEntryIndex, wCurEntryValue, wSparkRingIdx
; Writes: wSparkRingIdx
; Takes the address of: wSparkLife, wSparkVx, wSparkVy, wSparkX, wSparkY
; ================================================================================================================
; C: starts a spark sprite at the cursor (sound $36)
AnimEd_SpawnSpark::
    play_sfx1 SFX1_PAGE_STEP                      ; $5E1A

    ; The next spark of the ring: life 32, position and speed cleared.
    ld a, [wSparkRingIdx]                         ; $5E21
    inc a                                         ; $5E24
    and $0f                                       ; $5E25
    ld [wSparkRingIdx], a                         ; $5E27
    ld e, a                                       ; $5E2A
    ld d, $00                                     ; $5E2B
    ld a, $20                                     ; $5E2D
    ld hl, wSparkLife                             ; $5E2F
    add hl, de                                    ; $5E32
    ld [hl], a                                    ; $5E33
    sla e                                         ; $5E34
    xor a                                         ; $5E36
    ld hl, wSparkX                                ; $5E37
    add hl, de                                    ; $5E3A
    ld [hl], a                                    ; $5E3B
    ld hl, wSparkY                                ; $5E3C
    add hl, de                                    ; $5E3F
    ld [hl], a                                    ; $5E40
    ld hl, wSparkVx                               ; $5E41
    add hl, de                                    ; $5E44
    ld [hl+], a                                   ; $5E45
    ld [hl], a                                    ; $5E46
    ld hl, wSparkVy                               ; $5E47
    add hl, de                                    ; $5E4A
    ld [hl+], a                                   ; $5E4B
    ld [hl], a                                    ; $5E4C

    ; Start point from the value (photo, stock picture or blank).
    ld bc, $9404                                  ; $5E4D
    ld a, [wCurEntryValue]                        ; $5E50
    bit 7, a                                      ; $5E53
    jr nz, jr_003_5e59                            ; $5E55

    ld c, $11                                     ; $5E57

jr_003_5e59:
    and $7f                                       ; $5E59
    cp $7e                                        ; $5E5B
    jr nc, jr_003_5e66                            ; $5E5D

    sla a                                         ; $5E5F
    sla a                                         ; $5E61
    add $10                                       ; $5E63
    ld b, a                                       ; $5E65

jr_003_5e66:
    ld hl, wSparkX + $1                           ; $5E66
    add hl, de                                    ; $5E69
    ld [hl], b                                    ; $5E6A
    ld hl, wSparkY + $1                           ; $5E6B
    add hl, de                                    ; $5E6E
    ld [hl], c                                    ; $5E6F

    ; Velocity = (cell - start) / 32, x then y (the difference shifted right 5 times into an 8.8 word).
    ld a, [wCurEntryIndex]                        ; $5E70
    and $7f                                       ; $5E73
    inc a                                         ; $5E75
    push af                                       ; $5E76
    and $0f                                       ; $5E77
    swap a                                        ; $5E79
    srl a                                         ; $5E7B
    add $10                                       ; $5E7D
    ld hl, wSparkX + $1                           ; $5E7F
    add hl, de                                    ; $5E82
    sub [hl]                                      ; $5E83
    push af                                       ; $5E84
    ld hl, wSparkVx                               ; $5E85
    add hl, de                                    ; $5E88
    pop af                                        ; $5E89
    rr a                                          ; $5E8A
    rr [hl]                                       ; $5E8C
    sra a                                         ; $5E8E
    rr [hl]                                       ; $5E90
    sra a                                         ; $5E92
    rr [hl]                                       ; $5E94
    sra a                                         ; $5E96
    rr [hl]                                       ; $5E98
    sra a                                         ; $5E9A
    rr [hl]                                       ; $5E9C
    inc hl                                        ; $5E9E
    ld [hl], a                                    ; $5E9F
    pop af                                        ; $5EA0
    and $30                                       ; $5EA1
    add $60                                       ; $5EA3
    ld hl, wSparkY + $1                           ; $5EA5
    add hl, de                                    ; $5EA8
    sub [hl]                                      ; $5EA9
    push af                                       ; $5EAA
    ld hl, wSparkVy                               ; $5EAB
    add hl, de                                    ; $5EAE
    pop af                                        ; $5EAF
    rr a                                          ; $5EB0
    rr [hl]                                       ; $5EB2
    sra a                                         ; $5EB4
    rr [hl]                                       ; $5EB6
    sra a                                         ; $5EB8
    rr [hl]                                       ; $5EBA
    sra a                                         ; $5EBC
    rr [hl]                                       ; $5EBE
    sra a                                         ; $5EC0
    rr [hl]                                       ; $5EC2
    inc hl                                        ; $5EC4
    ld [hl], a                                    ; $5EC5
    ret                                           ; $5EC6



; ================================================================================================================
; AnimEd_UpdateSparks
; Animation editor (mode $12): Moves the sparks.
; -- cross-references, generated from the code --
; Called by: Mode12_State01_Browse, Mode12_State02_EditEntry, Mode12_State03_EditSpeed, Mode12_State04_ToggleLoop,
;     Mode12_State20_BorderRow
; Calls: AnimEd_DrawSpark
; Takes the address of: wSparkVx, wSparkX
; ================================================================================================================
; C: moves the sparks
AnimEd_UpdateSparks::
    ld de, $000f                                  ; $5EC7

    ; The 16 sparks are drawn first, last to first.
jr_003_5eca:
    push de                                       ; $5ECA
    call AnimEd_DrawSpark                         ; $5ECB
    pop de                                        ; $5ECE
    dec e                                         ; $5ECF
    bit 7, e                                      ; $5ED0
    jr z, jr_003_5eca                             ; $5ED2

    ; Then every position moves by its 16-bit speed: 16 x and 16 y in one loop, the two arrays being neighbours.
    ld de, wSparkX                                ; $5ED4
    ld hl, wSparkVx                               ; $5ED7
    ld b, $20                                     ; $5EDA

jr_003_5edc:
    ld a, [de]                                    ; $5EDC
    add [hl]                                      ; $5EDD
    ld [de], a                                    ; $5EDE
    inc de                                        ; $5EDF
    inc hl                                        ; $5EE0
    ld a, [de]                                    ; $5EE1
    adc [hl]                                      ; $5EE2
    ld [de], a                                    ; $5EE3
    inc de                                        ; $5EE4
    inc hl                                        ; $5EE5
    dec b                                         ; $5EE6
    jr nz, jr_003_5edc                            ; $5EE7

    ret                                           ; $5EE9



; ================================================================================================================
; AnimEd_DrawSpark
; Animation editor: one spark sprite.
; -- cross-references, generated from the code --
; Called by: AnimEd_UpdateSparks
; Calls: Oam_AddMeta_B01_4000
; Takes the address of: wSparkLife, wSparkX, wSparkY
; ================================================================================================================
; C: L3 pass: executed in BGB in 22 replay(s) of the organic corpus, modes 12 (roms/jp_rev_a/experiments/l3_names/)
AnimEd_DrawSpark::
    ; A dead spark is not drawn.
    ld hl, wSparkLife                             ; $5EEA
    add hl, de                                    ; $5EED
    ld a, [hl]                                    ; $5EEE
    and a                                         ; $5EEF
    ret z                                         ; $5EF0

    ; One frame less to live; its position is the high byte of each coordinate.
    dec a                                         ; $5EF1
    ld [hl], a                                    ; $5EF2
    push af                                       ; $5EF3
    sla e                                         ; $5EF4
    ld hl, wSparkX + $1                           ; $5EF6
    add hl, de                                    ; $5EF9
    ld b, [hl]                                    ; $5EFA
    ld hl, wSparkY + $1                           ; $5EFB

    ; The height offset comes from the remaining life.
    add hl, de                                    ; $5EFE
    ld c, [hl]                                    ; $5EFF
    pop af                                        ; $5F00
    push bc                                       ; $5F01
    srl a                                         ; $5F02
    ld e, a                                       ; $5F04
    ld d, $00                                     ; $5F05
    ld hl, AnimEd_DrawSpark_Tbl5F1B               ; $5F07

    ; Two sprites: $7B one pixel to the left at the offset height, then $7C at the spark's own place.
    add hl, de                                    ; $5F0A
    ld a, c                                       ; $5F0B
    add [hl]                                      ; $5F0C
    ld c, a                                       ; $5F0D
    dec b                                         ; $5F0E
    ld a, $7b                                     ; $5F0F
    call Oam_AddMeta_B01_4000                     ; $5F11
    pop bc                                        ; $5F14
    ld a, $7c                                     ; $5F15
    call Oam_AddMeta_B01_4000                     ; $5F17
    ret                                           ; $5F1A



; ================================================================================================================
; AnimEd_DrawSpark_Tbl5F1B
; -- cross-references, generated from the code --
; Data: 16 bytes
; Shown on: mode $12 state $01 (Slide-show / animation editor - browse), mode $12 state $02 (Slide-show /
;     animation editor - entry released), mode $12 state $03 (Slide-show / animation editor - edit speed), mode
;     $12 state $04 (Slide-show / animation editor - toggle loop), mode $12 state $20 (Slide-show / animation
;     editor - border row)
; Address taken by: AnimEd_DrawSpark
; ================================================================================================================
; C: auto: 16 bytes, bytes; referenced by AnimEd_DrawSpark. L3 pass: read in BGB in 20 replay(s) of the organic
; corpus, modes 12 (roms/jp_rev_a/experiments/l3_names/)
AnimEd_DrawSpark_Tbl5F1B::
    db $00, $fc, $f9, $f6, $f4, $f2, $f1, $f0, $f0, $f1, $f2, $f4, $f6, $f9, $fc, $00


; ================================================================================================================
; AnimEd_CopyDigitTile
; Animation editor (mode $12): Copies a digit glyph from bank 0C to VRAM.
; -- cross-references, generated from the code --
; Called by: AnimEd_ShowBorderDigits, AnimEd_ShowEntryIndex, AnimEd_ShowEntryValue, AnimEd_ShowSpeed
; Calls: Vram_CopyFromBank
; ================================================================================================================
; C: copies a digit glyph from bank 0C to VRAM. L3 pass: executed in BGB in 22 replay(s) of the organic corpus, modes
; 12 (roms/jp_rev_a/experiments/l3_names/)
AnimEd_CopyDigitTile::
    swap a                                        ; $5F2B
    ld c, a                                       ; $5F2D
    ld b, $00                                     ; $5F2E
    sla c                                         ; $5F30
    rl b                                          ; $5F32
    ld hl, Src_0C_5E60_AnimEd_CopyDigitTile       ; $5F34
    add hl, bc                                    ; $5F37
    ld a, BANK(Src_0C_5E60_AnimEd_CopyDigitTile)  ; $5F38
    ld bc, $0020                                  ; $5F3A
    call Vram_CopyFromBank                        ; $5F3D
    ret                                           ; $5F40



; ================================================================================================================
; AnimEd_SplitDecimal
; Animation editor (mode $12): A+1 -> C = tens.
; -- cross-references, generated from the code --
; Called by: AnimEd_ShowBorderDigits, AnimEd_ShowEntryIndex, AnimEd_ShowEntryValue, AnimEd_ShowSpeed
; ================================================================================================================
; C: A+1 -> C = tens
AnimEd_SplitDecimal::
    inc a                                         ; $5F41
    res 7, a                                      ; $5F42
    ld c, $00                                     ; $5F44

jr_003_5f46:
    cp $0a                                        ; $5F46
    ret c                                         ; $5F48

    sub $0a                                       ; $5F49
    inc c                                         ; $5F4B
    jr jr_003_5f46                                ; $5F4C


; ================================================================================================================
; AnimEd_WindowSlideIn
; Animation editor (mode $12): Moves the window up with the table 00:2FE5 and runs the contexts.
; -- cross-references, generated from the code --
; Called by: Mode12_State16_SaveDialogClose, Mode12_State19_ExitDialogClose, Mode12_State1C_ClearDialogClose,
;     Mode12_State1F_SortDialogClose
; Reads: hWyShadow
; Writes: hWyShadow
; ================================================================================================================
; C: moves the window up with the table 00:2FE5 and runs the contexts. L3 pass: executed in BGB in 6 replay(s) of the
; organic corpus, modes 12 (roms/jp_rev_a/experiments/l3_names/)
AnimEd_WindowSlideIn::
    ; 36 steps from the table.
    play_sfx1 SFX1_PANEL_OPEN                     ; $5F4E
    ld hl, Slide_WyDeltaTbl                       ; $5F55
    ld b, $24                                     ; $5F58

    ; One step of the window's Y.
jr_003_5f5a:
    push bc                                       ; $5F5A
    push de                                       ; $5F5B
    push hl                                       ; $5F5C
    ldh a, [hWyShadow]                            ; $5F5D
    add [hl]                                      ; $5F5F
    ldh [hWyShadow], a                            ; $5F60
    ld hl, AnimEd_WindowSlideIn_Resume            ; $5F62
    push hl                                       ; $5F65

    ; The caller's routine (DE) runs once per step and returns to the resume point pushed above.
    ld h, d                                       ; $5F66
    ld l, e                                       ; $5F67
    jp hl                                         ; $5F68



; ================================================================================================================
; AnimEd_WindowSlideIn_Resume
; Animation editor: resumes the window slide in after a frame.
; -- cross-references, generated from the code --
; Calls: Oam_HideUnused
; Address taken by: AnimEd_WindowSlideIn
; ================================================================================================================
; C: L3 pass: executed in BGB in 6 replay(s) of the organic corpus, modes 12 (roms/jp_rev_a/experiments/l3_names/)
AnimEd_WindowSlideIn_Resume::
    call Oam_HideUnused                           ; $5F69
    rst Rst08_WaitVBlank                          ; $5F6C
    pop hl                                        ; $5F6D
    pop de                                        ; $5F6E
    pop bc                                        ; $5F6F
    inc hl                                        ; $5F70
    dec b                                         ; $5F71
    jr nz, jr_003_5f5a                            ; $5F72

    ld h, d                                       ; $5F74
    ld l, e                                       ; $5F75
    jp hl                                         ; $5F76



; ================================================================================================================
; AnimEd_WindowSlideOut
; Animation editor (mode $12): Reverse slide.
; -- cross-references, generated from the code --
; Called by: Mode12_State14_SaveDialogOpen, Mode12_State17_ExitDialogOpen, Mode12_State1A_ClearDialogOpen,
;     Mode12_State1D_SortDialogOpen
; Reads: hWyShadow
; Writes: hWyShadow
; ================================================================================================================
; C: reverse slide. L3 pass: executed in BGB in 10 replay(s) of the organic corpus, modes 12
; (roms/jp_rev_a/experiments/l3_names/)
AnimEd_WindowSlideOut::
    ; 36 steps from the table.
    play_sfx1 SFX1_PANEL_CLOSE                    ; $5F77
    ld hl, Slide_WyDeltaTbl                       ; $5F7E
    ld b, $24                                     ; $5F81

    ; The same steps, subtracted.
jr_003_5f83:
    push bc                                       ; $5F83
    push de                                       ; $5F84
    push hl                                       ; $5F85
    ldh a, [hWyShadow]                            ; $5F86
    sub [hl]                                      ; $5F88
    ldh [hWyShadow], a                            ; $5F89
    ld hl, AnimEd_WindowSlideOut_Resume           ; $5F8B
    push hl                                       ; $5F8E

    ; The caller's routine (DE) runs once per step and returns to the resume point pushed above.
    ld h, d                                       ; $5F8F
    ld l, e                                       ; $5F90
    jp hl                                         ; $5F91



; ================================================================================================================
; AnimEd_WindowSlideOut_Resume
; Animation editor: resumes the window slide out after a frame.
; -- cross-references, generated from the code --
; Calls: Oam_HideUnused
; Address taken by: AnimEd_WindowSlideOut
; ================================================================================================================
; C: L3 pass: executed in BGB in 10 replay(s) of the organic corpus, modes 12 (roms/jp_rev_a/experiments/l3_names/)
AnimEd_WindowSlideOut_Resume::
    call Oam_HideUnused                           ; $5F92
    rst Rst08_WaitVBlank                          ; $5F95
    pop hl                                        ; $5F96
    pop de                                        ; $5F97
    pop bc                                        ; $5F98
    inc hl                                        ; $5F99
    dec b                                         ; $5F9A
    jr nz, jr_003_5f83                            ; $5F9B

    ld h, d                                       ; $5F9D
    ld l, e                                       ; $5F9E
    jp hl                                         ; $5F9F



; ================================================================================================================
; Mode13_AnimationPlayer
; Mode $13, the animation player (SHOW > ANIMATION): Select cycles the music (32 choices, each previewed), A
; starts, B leaves to the SHOW menu; the play shows the saved animation's photos one per (speed + 1) frames with
; its loops and border; Start pauses, B ends; an empty animation gives result message 6. Dispatches on `wState`.
; -- cross-references, generated from the code --
; Reads: wState
; Listed in: Mode_Table
; ================================================================================================================
; C: plays the show
Mode13_AnimationPlayer::
    ld a, [wState]                                ; $5FA0
    rst Rst18_JumpTable                           ; $5FA3


; ================================================================================================================
; Mode13_StateTable
; -- cross-references, generated from the code --
; Data: 18 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: 9 states, rst $18 table of mode $13
Mode13_StateTable::
    dw Mode13_State00_Init
    dw Mode13_State01_MusicSelect
    dw Mode13_State02_Start
    dw Mode13_State03_PlayPrepare
    dw Mode13_State04_PlayRun
    dw Mode13_State05_Exit
    dw Mode13_State06_EndMessageSetup
    dw Mode13_State07_FarResultScreen
    dw Mode13_State08_Restart


; ================================================================================================================
; Mode13_State00_Init
; Animation player state 0: the music screen (tiles of bank $17, map `Map_23_48C0_Mode13_State00_Init`, a STAT
; split at line $60), the music number shown and played, fade in; the key repeat set to 22 / 8 frames for the
; music choice; state 1.
; -- cross-references, generated from the code --
; Jumped to from: Mode13_State08_Restart
; Calls: Mem_CopyFromBank, Pal_FadeIn, Player_ShowMusicNumber, Snd_PlayFromList
; Reads: wPlayerMusic
; Writes: hKeyRepeatDelay, hKeyRepeatPeriod, hLcdcShadow, hLycShadowSplit1, hScxShadow, hScyShadow, hSplit2Line,
;     hStatHandlerIndex (+ 1 more)
; Takes the address of: hStatShadow
; Listed in: Mode13_StateTable
; ================================================================================================================
; C: loads the player graphics (bank 17)
Mode13_State00_Init::
    ; Display and palettes.
    ld a, LCDCF_WIN9C00 | LCDCF_OBJON | LCDCF_BGON ; $5FB6
    ldh [hLcdcShadow], a                          ; $5FB8
    ld a, DMGPAL_0123_NORMAL                      ; $5FBA
    ld [wPaletteTarget], a                        ; $5FBC
    ld [wPaletteTarget + $1], a                   ; $5FBF
    ld [wPaletteTarget + $2], a                   ; $5FC2
    xor a                                         ; $5FC5
    ldh [hScxShadow], a                           ; $5FC6

    ; The music screen, and the raster split line.
    ldh [hScyShadow], a                           ; $5FC8
    farcopy Mem_CopyFromBank, Gfx_17_6800_Mode13_State00_Init, $9000, $0800 ; $5FCA
    farcopy Mem_CopyFromBank, Gfx_17_7000_Mode13_State00_Init, $8800, $0800 ; $5FD8
    farcopy Mem_CopyFromBank, Gfx_17_7800_Mode13_State00_Init, $8000, $0140 ; $5FE6
    farcopy Mem_CopyFromBank, Map_23_48C0_Mode13_State00_Init, $9800, $0240 ; $5FF4
    ld a, $60                                     ; $6002
    ldh [hLycShadowSplit1], a                     ; $6004
    ldh [hSplit2Line], a                          ; $6006

    ; The STAT interrupt for the split.
    ld hl, hStatShadow                            ; $6008
    set 6, [hl]                                   ; $600B
    ld hl, rIE                                    ; $600D
    set 1, [hl]                                   ; $6010
    ld a, $01                                     ; $6012
    ldh [hStatHandlerIndex], a                    ; $6014
    screen_on                                     ; $6016
    ld a, [wPlayerMusic]                          ; $601F

    ; The chosen music, shown and played.
    call Player_ShowMusicNumber                   ; $6022
    ld a, [wPlayerMusic]                          ; $6025
    ld hl, Mode13_State00_Init_Tbl61FD            ; $6028
    call Snd_PlayFromList                         ; $602B
    call Pal_FadeIn                               ; $602E
    ld a, $16                                     ; $6031
    ldh [hKeyRepeatDelay], a                      ; $6033
    ld a, $08                                     ; $6035

    ; A slower key repeat for this screen.
    ldh [hKeyRepeatPeriod], a                     ; $6037
    set_state STATE_13_MUSIC_SELECT               ; $6039
    ret                                           ; $603E



; ================================================================================================================
; Mode13_State01_MusicSelect
; Animation player state 1: Select (with repeat): the next music, 0-31 wrapping, shown and played from
; `Mode13_State00_Init_Tbl61FD`; A or B (kept in `wAbResult`, with their sounds) restores the key repeat to 11 / 4
; frames: state 2.
; -- cross-references, generated from the code --
; Calls: Player_ShowMusicNumber, Snd_PlayFromList, Snd_Sfx1
; Reads: hKeysNew, hKeysNewRepeat, wPlayerMusic
; Writes: hKeyRepeatDelay, hKeyRepeatPeriod, wAbResult, wPlayerMusic
; Listed in: Mode13_StateTable
; ================================================================================================================
; C: Select cycles the music (0..31); the list is 03:61FD, its n-th entry = BGM n (I: the jofamo article calls the 4th
; entry, song $13, 'BGM 04'); only the international ROM requests song $13 outside this screen and the hot-spot picker
; (RUN title, BGB, README 16.27)
Mode13_State01_MusicSelect::
    ; Select: the next of 32 choices, played at once.
    ldh a, [hKeysNewRepeat]                       ; $603F
    bit PADB_SELECT, a                            ; $6041
    jr z, jr_003_6062                             ; $6043

    play_sfx4 SFX4_MUSIC_SELECT                   ; $6045
    ld a, [wPlayerMusic]                          ; $604C
    inc a                                         ; $604F
    and $1f                                       ; $6050
    ld [wPlayerMusic], a                          ; $6052
    call Player_ShowMusicNumber                   ; $6055
    ld a, [wPlayerMusic]                          ; $6058
    ld hl, Mode13_State00_Init_Tbl61FD            ; $605B
    call Snd_PlayFromList                         ; $605E
    ret                                           ; $6061


    ; A or B: kept for the next state, each with its sound.
jr_003_6062:
    ldh a, [hKeysNew]                             ; $6062
    and PADF_A | PADF_B                           ; $6064
    ret z                                         ; $6066

    ld [wAbResult], a                             ; $6067
    push af                                       ; $606A
    bit 0, a                                      ; $606B
    ld a, SFX1_KEY_A                              ; $606D
    call nz, Snd_Sfx1                             ; $606F
    pop af                                        ; $6072
    push af                                       ; $6073
    bit 1, a                                      ; $6074

    ; The normal key repeat again.
    ld a, SFX1_KEY_B                              ; $6076
    call nz, Snd_Sfx1                             ; $6078
    pop af                                        ; $607B
    ld a, $0b                                     ; $607C
    ldh [hKeyRepeatDelay], a                      ; $607E
    ld a, $04                                     ; $6080
    ldh [hKeyRepeatPeriod], a                     ; $6082
    next_state                                    ; $6084
    ret                                           ; $6088



; ================================================================================================================
; Player_ShowMusicNumber
; Shows music A + 1 (1-32) as two 2-tile digits at `$8100` (tens, then units), from
; `Src_17_7900_Player_CopyDigitTile`.
; -- cross-references, generated from the code --
; Called by: Mode13_State00_Init, Mode13_State01_MusicSelect
; Calls: Player_CopyDigitTile
; ================================================================================================================
; C: two digit tiles of the music number. L3 pass: not reached by the 206 BGB replays; executed in the organic runs of
; the core emulator (coverage/results/merged_state/cov.npz)
Player_ShowMusicNumber::
    inc a                                         ; $6089
    ld c, $00                                     ; $608A

jr_003_608c:
    cp $0a                                        ; $608C
    jr c, jr_003_6095                             ; $608E

    sub $0a                                       ; $6090
    inc c                                         ; $6092
    jr jr_003_608c                                ; $6093

jr_003_6095:
    ld de, $8100                                  ; $6095
    push af                                       ; $6098
    ld a, c                                       ; $6099
    call Player_CopyDigitTile                     ; $609A
    pop af                                        ; $609D


; ================================================================================================================
; Player_CopyDigitTile
; Copies the 32 bytes (two tiles) of digit A from `Src_17_7900_Player_CopyDigitTile` to DE.
; -- cross-references, generated from the code --
; Called by: Player_ShowMusicNumber
; Calls: Vram_CopyFromBank
; ================================================================================================================
; C: copies a digit glyph from bank 17 to VRAM. L3 pass: not reached by the 206 BGB replays; executed in the organic
; runs of the core emulator (coverage/results/merged_state/cov.npz)
Player_CopyDigitTile::
    swap a                                        ; $609E
    ld c, a                                       ; $60A0
    ld b, $00                                     ; $60A1
    sla c                                         ; $60A3
    rl b                                          ; $60A5
    ld hl, Src_17_7900_Player_CopyDigitTile       ; $60A7
    add hl, bc                                    ; $60AA
    ld a, BANK(Src_17_7900_Player_CopyDigitTile)  ; $60AB
    ld bc, $0020                                  ; $60AD
    call Vram_CopyFromBank                        ; $60B0
    ret                                           ; $60B3



; ================================================================================================================
; Mode13_State02_Start
; Animation player state 2: B: screen off, back to the SHOW menu (mode $0B). A: a two-step start banner
; (`Map_23_4B00_Mode13_State02_Start` 29 frames, then `Map_23_49E0_Mode13_State02_Start` 30 frames), fade out,
; music off, LCD off: state 3.
; -- cross-references, generated from the code --
; Calls: Lcd_Off, Pal_FadeOut, Vram_CopyFromBank, Wait_Frames
; Reads: wAbResult
; Writes: wMode
; Listed in: Mode13_StateTable
; ================================================================================================================
; C: B returns to the show menu (mode 0B); A shows the start banner and fades out
Mode13_State02_Start::
    ; B: back to the SHOW menu.
    ld a, [wAbResult]                             ; $60B4
    bit 0, a                                      ; $60B7
    jr nz, jr_003_60d6                            ; $60B9

    screen_off                                    ; $60BB
    stat_irq_off                                  ; $60C1
    ld a, MODE_SHOW_MENU                          ; $60CB
    ld [wMode], a                                 ; $60CD
    set_state STATE_0B_INIT                       ; $60D0
    ret                                           ; $60D5


    ; A: the two pictures of the start banner, about half a second each.
jr_003_60d6:
    farcopy Vram_CopyFromBank, Map_23_4B00_Mode13_State02_Start, $9920, $0060 ; $60D6
    ld bc, $001d                                  ; $60E4
    call Wait_Frames                              ; $60E7
    farcopy Vram_CopyFromBank, Map_23_49E0_Mode13_State02_Start, $9920, $0060 ; $60EA
    ld bc, $001e                                  ; $60F8
    call Wait_Frames                              ; $60FB
    call Pal_FadeOut                              ; $60FE
    play_music MUSIC_STOP                         ; $6101

    ; The LCD stays off for the next state.
    call Lcd_Off                                  ; $6108
    stat_irq_off                                  ; $610B
    next_state                                    ; $6115
    ret                                           ; $6119



; ================================================================================================================
; Mode13_State03_PlayPrepare
; Animation player state 3: loads the saved animation (`Settings_LoadAnimTranslated_Far`: list, timing, speed,
; loop flag, border); the first entry below $FE (a photo) is the start; none: the end message (state 6). A loop-
; start marker (bit 7 of its timing byte) on that entry arms the loop at once. Then the play screen
; (`Map_24_7C20_Mode12_State11_TestStart`), the photo tiles blanked, the border, a STAT split at line $54; fade
; in, 80 frames, the chosen music, 10 frames, the first photo: state 4.
; -- cross-references, generated from the code --
; Calls: AnimEd_LoadEntryPhoto, Border_LoadMap_LcdOff, Mem_CopyFromBank, Mem_FillWords, Pal_FadeIn,
;     Settings_LoadAnimTranslated_Far, Snd_PlayFromList, Wait_Frames
; Reads: wAnimBorder, wPlayerMusic
; Writes: hFarcallAArg, hLcdcShadow, hLycShadowSplit1, hScxShadow, hScyShadow, hSplit2Line, hStatHandlerIndex,
;     wBorderNumber (+ 9 more)
; Takes the address of: hStatShadow, wAnimList, wAnimTiming
; Listed in: Mode13_StateTable
; ================================================================================================================
; C: loads the animation list (far 02:4EE8)
Mode13_State03_PlayPrepare::
    ldh [hFarcallAArg], a                         ; $611A
    farcall Settings_LoadAnimTranslated_Far       ; $611C
    xor a                                         ; $6124
    ld [wPlayTick], a                             ; $6125
    ld [wPlayLoopCount], a                        ; $6128
    ld [wPlayDone], a                             ; $612B
    ld hl, wAnimList                              ; $612E
    ld b, $2f                                     ; $6131

jr_003_6133:
    ld a, [hl+]                                   ; $6133
    cp $fe                                        ; $6134
    jr c, jr_003_6141                             ; $6136

    dec b                                         ; $6138
    jr nz, jr_003_6133                            ; $6139

    set_state STATE_13_END_MESSAGE_SETUP          ; $613B
    ret                                           ; $6140


    ; The first photo's entry: its index (`wSpriteAnimTick` + $0A serves as the play position) and the loop state.
jr_003_6141:
    ld [wPlayEntry], a                            ; $6141
    ld a, $2f                                     ; $6144
    sub b                                         ; $6146
    ld [wSpriteAnimTick + $a], a                  ; $6147
    ld c, a                                       ; $614A
    ld b, $00                                     ; $614B
    ld hl, wAnimTiming                            ; $614D
    add hl, bc                                    ; $6150
    bit 7, [hl]                                   ; $6151
    jr z, jr_003_6160                             ; $6153

    ld [wPlayLoopStart], a                        ; $6155
    ld a, $01                                     ; $6158
    ld [wPlayLoopCount], a                        ; $615A
    xor a                                         ; $615D
    jr jr_003_6162                                ; $615E

jr_003_6160:
    ld a, $01                                     ; $6160

jr_003_6162:
    ld [wPlayFlags], a                            ; $6162
    ld a, LCDCF_WIN9C00 | LCDCF_OBJON | LCDCF_BGON ; $6165
    ldh [hLcdcShadow], a                          ; $6167
    ld a, DMGPAL_0123_NORMAL                      ; $6169
    ld [wPaletteTarget], a                        ; $616B
    ld [wPaletteTarget + $1], a                   ; $616E
    ld [wPaletteTarget + $2], a                   ; $6171
    ld a, $10                                     ; $6174
    ldh [hScxShadow], a                           ; $6176
    ldh [hScyShadow], a                           ; $6178
    xor a                                         ; $617A
    ld [wPlayerPause], a                          ; $617B
    farcopy Mem_CopyFromBank, Map_24_7C20_Mode12_State11_TestStart, $9800, $0400 ; $617E
    ld hl, $8000                                  ; $618C
    ld bc, $0500                                  ; $618F
    ld de, $ffff                                  ; $6192
    call Mem_FillWords                            ; $6195
    ld hl, $8800                                  ; $6198
    ld bc, $0100                                  ; $619B
    ld de, $ffff                                  ; $619E
    call Mem_FillWords                            ; $61A1
    ld hl, $9000                                  ; $61A4
    ld bc, $0800                                  ; $61A7
    ld de, $ffff                                  ; $61AA
    call Mem_FillWords                            ; $61AD
    ld a, [wAnimBorder]                           ; $61B0
    ld [wBorderNumber], a                         ; $61B3
    ldh [hFarcallAArg], a                         ; $61B6
    farcall Border_LoadMap_LcdOff                 ; $61B8
    ld a, $54                                     ; $61C0
    ldh [hLycShadowSplit1], a                     ; $61C2
    ldh [hSplit2Line], a                          ; $61C4
    ld hl, hStatShadow                            ; $61C6
    set 6, [hl]                                   ; $61C9
    ld hl, rIE                                    ; $61CB
    set 1, [hl]                                   ; $61CE
    ld a, $01                                     ; $61D0
    ldh [hStatHandlerIndex], a                    ; $61D2
    screen_on                                     ; $61D4
    call Pal_FadeIn                               ; $61DD
    ld bc, $0050                                  ; $61E0
    call Wait_Frames                              ; $61E3
    ld a, [wPlayerMusic]                          ; $61E6
    ld hl, Mode13_State00_Init_Tbl61FD            ; $61E9
    call Snd_PlayFromList                         ; $61EC
    ld bc, $000a                                  ; $61EF
    call Wait_Frames                              ; $61F2
    call AnimEd_LoadEntryPhoto                    ; $61F5
    next_state                                    ; $61F8
    ret                                           ; $61FC



; ================================================================================================================
; Mode13_State00_Init_Tbl61FD
; -- cross-references, generated from the code --
; Data: 64 bytes
; Shown on: mode $13 state $00 (Plays the show - init), mode $13 state $01 (Plays the show - music select), mode
;     $13 state $03 (Plays the show - play prepare)
; Address taken by: Mode13_State00_Init, Mode13_State01_MusicSelect, Mode13_State03_PlayPrepare
; ================================================================================================================
; C: auto: 64 bytes, bytes; referenced by Mode13_State00_Init, Mode13_State01_MusicSelect, Mode13_State03_PlayPrepare.
; L3 pass: not reached by the 206 BGB replays; read in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz, first read in mode 13)
Mode13_State00_Init_Tbl61FD::
    db MUSIC_SLIDESHOW_TUNE_01, SNDCH_MUSIC  ; #1
    db MUSIC_JINGLE, SNDCH_MUSIC  ; #2
    db MUSIC_SLIDESHOW_TUNE_03, SNDCH_MUSIC  ; #3
    db MUSIC_SLIDESHOW_TUNE_04, SNDCH_MUSIC  ; #4
    db MUSIC_SLIDESHOW_TUNE_05, SNDCH_MUSIC  ; #5
    db MUSIC_SLIDESHOW_PLAY_ALIAS_15, SNDCH_MUSIC  ; #6
    db MUSIC_RUN_RESULT, SNDCH_MUSIC  ; #7
    db MUSIC_SLIDESHOW_TUNE_08, SNDCH_MUSIC  ; #8
    db MUSIC_SLIDESHOW_TUNE_09, SNDCH_MUSIC  ; #9
    db MUSIC_JAMBO_NINTENDO_ALIAS_19, SNDCH_MUSIC  ; #10
    db MUSIC_TIMER_PRINT_OPTIONS_ALIAS_1A, SNDCH_MUSIC  ; #11
    db MUSIC_SLIDESHOW_TUNE_12, SNDCH_MUSIC  ; #12
    db MUSIC_BEETHOVEN_5TH_INTRO, SNDCH_MUSIC  ; #13
    db MUSIC_SLIDESHOW_TUNE_14, SNDCH_MUSIC  ; #14
    db MUSIC_TITLE_ALIAS_1E, SNDCH_MUSIC  ; #15
    db MUSIC_RUN_RACE_SCENE, SNDCH_MUSIC  ; #16
    db MUSIC_LINK_MENU, SNDCH_MUSIC  ; #17
    db MUSIC_SLIDESHOW_INIT, SNDCH_MUSIC  ; #18
    db MUSIC_ANIMATION_EDITOR, SNDCH_MUSIC  ; #19
    db MUSIC_MAIN_MENU, SNDCH_MUSIC  ; #20
    db MUSIC_BALL_BGM_1, SNDCH_MUSIC  ; #21
    db MUSIC_USER_SCREENS, SNDCH_MUSIC  ; #22
    db MUSIC_SLIDESHOW_TUNE_23, SNDCH_MUSIC  ; #23
    db MUSIC_COMPOSE, SNDCH_MUSIC  ; #24
    db MUSIC_COMMENT_EDITOR, SNDCH_MUSIC  ; #25
    db MUSIC_ALBUM_VIEWER, SNDCH_MUSIC  ; #26
    db MUSIC_OWNER_CARD, SNDCH_MUSIC  ; #27
    db MUSIC_RUN_PICK_CHARACTER, SNDCH_MUSIC  ; #28
    db MUSIC_RUN_RESULT_SETUP, SNDCH_MUSIC  ; #29
    db MUSIC_SPACE_FEVER_BOSS, SNDCH_MUSIC  ; #30
    db MUSIC_SLIDESHOW_TUNE_31, SNDCH_MUSIC  ; #31
    db MUSIC_PAINT, SNDCH_MUSIC  ; #32


; ================================================================================================================
; Mode13_State04_PlayRun
; Animation player state 4, one frame of the play: unless ended or paused, when `wPlayTick` reaches `wAnimSpeed`
; the next entry: a loop-end marker (bit 6, count in bits 0-5) sends the position back to the loop start until the
; count is reached; past entry 46 it wraps to 0 when the loop flag is set, else the play ends (`wPlayDone`); blank
; entries ($FE / $FF) are skipped; a loop-start marker (bit 7) re-arms the loop. Then the keys.
; -- cross-references, generated from the code --
; Calls: AnimEd_LoadEntryPhoto
; Reads: wAnimLoopFlag, wAnimSpeed, wPlayDone, wPlayerPause, wPlayLoopStart, wSpriteAnimTick
; Writes: wPlayEntry, wPlayLoopCount, wPlayLoopStart, wSpriteAnimTick
; Takes the address of: wAnimList, wAnimTiming, wPlayDone, wPlayFlags, wPlayLoopCount, wPlayTick
; Listed in: Mode13_StateTable
; ================================================================================================================
; C: steps the entries at the animation speed
Mode13_State04_PlayRun::
    ld a, [wPlayDone]                             ; $623D
    and a                                         ; $6240
    jp nz, Mode13_State04_PlayRun_Keys            ; $6241

    ld a, [wPlayerPause]                          ; $6244
    and a                                         ; $6247
    jr nz, Mode13_State04_PlayRun_Keys            ; $6248

    ld hl, wPlayTick                              ; $624A
    ld a, [wAnimSpeed]                            ; $624D
    sub [hl]                                      ; $6250
    jr nz, jr_003_62c4                            ; $6251

    ld [hl], a                                    ; $6253
    ld b, $2f                                     ; $6254

jr_003_6256:
    ld a, [wSpriteAnimTick + $a]                  ; $6256
    ld c, a                                       ; $6259
    ld b, $00                                     ; $625A  B is reset on every pass, so the count of 47 loaded above never ends the search; it ends because state 3 found at least one photo entry.
    ld hl, wAnimTiming                            ; $625C
    add hl, bc                                    ; $625F
    bit 6, [hl]                                   ; $6260
    jr z, jr_003_627b                             ; $6262

    ld a, [hl]                                    ; $6264
    and $3f                                       ; $6265
    ld hl, wPlayLoopCount                         ; $6267
    cp [hl]                                       ; $626A
    jr z, jr_003_6273                             ; $626B

    inc [hl]                                      ; $626D
    ld a, [wPlayLoopStart]                        ; $626E
    jr jr_003_627c                                ; $6271

jr_003_6273:
    ld hl, wPlayFlags                             ; $6273
    set 0, [hl]                                   ; $6276
    ld a, [wSpriteAnimTick + $a]                  ; $6278

jr_003_627b:
    inc a                                         ; $627B

jr_003_627c:
    cp $2f                                        ; $627C
    jr nz, jr_003_628c                            ; $627E

    ld a, [wAnimLoopFlag]                         ; $6280
    and a                                         ; $6283
    jr nz, jr_003_628b                            ; $6284

    ld hl, wPlayDone                              ; $6286
    inc [hl]                                      ; $6289
    ret                                           ; $628A


jr_003_628b:
    xor a                                         ; $628B

    ; The new position; a loop-start marker after a finished loop starts a new loop.
jr_003_628c:
    ld [wSpriteAnimTick + $a], a                  ; $628C
    ld c, a                                       ; $628F
    ld b, $00                                     ; $6290
    ld hl, wAnimTiming                            ; $6292
    add hl, bc                                    ; $6295
    bit 7, [hl]                                   ; $6296
    jr z, jr_003_62ab                             ; $6298

    ld hl, wPlayFlags                             ; $629A
    bit 0, [hl]                                   ; $629D
    jr z, jr_003_62ab                             ; $629F

    res 0, [hl]                                   ; $62A1
    ld [wPlayLoopStart], a                        ; $62A3
    ld a, $01                                     ; $62A6
    ld [wPlayLoopCount], a                        ; $62A8

jr_003_62ab:
    ld hl, wAnimList                              ; $62AB
    add hl, bc                                    ; $62AE
    ld a, [hl]                                    ; $62AF
    ld [wPlayEntry], a                            ; $62B0
    cp $fe                                        ; $62B3
    jr c, jr_003_62bf                             ; $62B5

    dec b                                         ; $62B7
    jr nz, jr_003_6256                            ; $62B8

    ld hl, wPlayDone                              ; $62BA
    inc [hl]                                      ; $62BD
    ret                                           ; $62BE


jr_003_62bf:
    call AnimEd_LoadEntryPhoto                    ; $62BF
    jr Mode13_State04_PlayRun_Keys                ; $62C2

jr_003_62c4:
    ld hl, wPlayTick                              ; $62C4
    inc [hl]                                      ; $62C7


; ================================================================================================================
; Mode13_State04_PlayRun_Keys
; The keys of the play: B ends it (state 5), Start toggles the pause (`wPlayerPause`).
; -- cross-references, generated from the code --
; Jumped to from: Mode13_State04_PlayRun
; Reads: hKeysNewSticky, wPlayerPause
; Writes: wPlayerPause
; ================================================================================================================
; C: key poll of the playback: bit 1 of $FFA8 (B) goes to the next state, bit 3 (Start) toggles the pause flag $D7BD
; (branch target; code read)
Mode13_State04_PlayRun_Keys::
    ldh a, [hKeysNewSticky]                       ; $62C8
    bit PADB_B, a                                 ; $62CA
    jr z, jr_003_62d3                             ; $62CC

    next_state                                    ; $62CE
    ret                                           ; $62D2


jr_003_62d3:
    bit 3, a                                      ; $62D3
    ret z                                         ; $62D5

    ld a, [wPlayerPause]                          ; $62D6
    cpl                                           ; $62D9
    ld [wPlayerPause], a                          ; $62DA
    ret                                           ; $62DD



; ================================================================================================================
; Mode13_State05_Exit
; Animation player state 5: screen off, the STAT split off, back to the music screen (state 0).
; -- cross-references, generated from the code --
; Listed in: Mode13_StateTable
; ================================================================================================================
; C: fades out and returns to state 0
Mode13_State05_Exit::
    screen_off                                    ; $62DE
    stat_irq_off                                  ; $62E4
    set_state STATE_13_INIT                       ; $62EE
    ret                                           ; $62F3



; ================================================================================================================
; Mode13_State06_EndMessageSetup
; Animation player state 6, no photo in the animation: result message 6, then the result screen (state 7).
; -- cross-references, generated from the code --
; Writes: wResultMsgId, wSubstate
; Listed in: Mode13_StateTable
; ================================================================================================================
; C: selects result message 6
Mode13_State06_EndMessageSetup::
    xor a                                         ; $62F4
    ld [wSubstate], a                             ; $62F5
    ld a, $06                                     ; $62F8
    ld [wResultMsgId], a                          ; $62FA
    next_state                                    ; $62FD
    ret                                           ; $6301



; ================================================================================================================
; Mode13_State07_FarResultScreen
; Animation player state 7: the shared result screen (far call to bank 9).
; -- cross-references, generated from the code --
; Calls: ResultScreen_Far
; Writes: hFarcallAArg
; Listed in: Mode13_StateTable
; ================================================================================================================
; C: far call 09:7290 (shared result screen)
Mode13_State07_FarResultScreen::
    ldh [hFarcallAArg], a                         ; $6302
    farcall ResultScreen_Far                      ; $6304
    ret                                           ; $630C



; ================================================================================================================
; Mode13_State08_Restart
; Animation player state 8: back to state 0.
; -- cross-references, generated from the code --
; Listed in: Mode13_StateTable
; ================================================================================================================
; C: jumps to state 0
Mode13_State08_Restart::
    jp Mode13_State00_Init                        ; $630D



; ================================================================================================================
; Mode0C_HotSpotViewer
; Mode $0C, the hot-spot viewer (SHOW > HOT SPOT): pick a photo in the photo grid, then move the pointer hand over
; it (15 x 13 cells); A on a cell holding a hot spot plays its sound, loads its JUMP photo with its transition
; effect and goes on with the hot spots of that photo; B goes back to the grid (docs §16.8). Dispatches on
; `wState`.
; -- cross-references, generated from the code --
; Reads: wState
; Listed in: Mode_Table
; ================================================================================================================
; C: photo grid then the photo with the pointer hand
Mode0C_HotSpotViewer::
    ld a, [wState]                                ; $6310
    rst Rst18_JumpTable                           ; $6313


; ================================================================================================================
; Mode0C_StateTable
; -- cross-references, generated from the code --
; Data: 10 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: 5 states, rst $18 table of mode $0C
Mode0C_StateTable::
    dw Mode0C_State00_Init
    dw Mode0C_State01_FarPhotoPicker
    dw Mode0C_State02_Setup
    dw Mode0C_State03_Browse
    dw Mode0C_State04_Activate


; ================================================================================================================
; Mode0C_State00_Init
; Hot-spot viewer state 0: the message strip and icon of the photo picker.
; -- cross-references, generated from the code --
; Writes: wIconSel, wMsgStripSel, wStockNavAllowed, wSubstate
; Listed in: Mode0C_StateTable
; ================================================================================================================
; C: selects the message strip / icon of the picker
Mode0C_State00_Init::
    ld a, $01                                     ; $631E
    ld [wMsgStripSel], a                          ; $6320
    ld a, $06                                     ; $6323
    ld [wIconSel], a                              ; $6325
    xor a                                         ; $6328
    ld [wSubstate], a                             ; $6329
    ld [wStockNavAllowed], a                      ; $632C
    next_state                                    ; $632F
    ret                                           ; $6333



; ================================================================================================================
; Mode0C_State01_FarPhotoPicker
; Hot-spot viewer state 1: the photo grid (far call to bank 4).
; -- cross-references, generated from the code --
; Calls: PhotoPicker_Far
; Writes: hFarcallAArg
; Listed in: Mode0C_StateTable
; ================================================================================================================
; C: far call 04:4000 (photo grid)
Mode0C_State01_FarPhotoPicker::
    ldh [hFarcallAArg], a                         ; $6334
    farcall PhotoPicker_Far                       ; $6336
    ret                                           ; $633E



; ================================================================================================================
; Mode0C_State02_Setup
; Hot-spot viewer state 2, after the grid: B there goes back to the SHOW menu (mode $0B); A builds the viewer: the
; pointer at cell (8, 7), the hand and frame tiles, the map `Map_3F_7D00_Mode0C_State02_Setup`, the photo as tiles
; $00-$DF (`$9000` and `$8800`), and its five hot spots into `wHotspotBlock`; music off, fade in.
; -- cross-references, generated from the code --
; Calls: Anim_ClearSlots, Mem_CopyFromBank, Mem_FillBc1, Mem_FillWords, Pal_FadeIn,
;     Photo_LoadHotspotsTranslated_Far, Photo_LoadImage_Far
; Reads: wAbResult, wHotSpotShownPhoto, wPhotoIndex
; Writes: hFarcallAArg, hLcdcShadow, hScxShadow, hScyShadow, wHotSpotShownPhoto, wHsCursorX, wHsCursorY, wMode (+
;     1 more)
; Takes the address of: wPhotoImage
; Listed in: Mode0C_StateTable
; ================================================================================================================
; C: B returns to the show menu (mode 0B); A builds the viewer screen and loads the photo
Mode0C_State02_Setup::
    ld a, [wAbResult]                             ; $633F
    bit 0, a                                      ; $6342
    jr nz, jr_003_6351                            ; $6344

    ld a, MODE_SHOW_MENU                          ; $6346
    ld [wMode], a                                 ; $6348
    set_state STATE_0B_INIT                       ; $634B
    ret                                           ; $6350


    ; A in the grid: the viewer screen (window map at $9C00, no scroll).
jr_003_6351:
    ld a, LCDCF_WIN9C00 | LCDCF_OBJON | LCDCF_BGON ; $6351
    ldh [hLcdcShadow], a                          ; $6353
    ld a, DMGPAL_0123_NORMAL                      ; $6355
    ld [wPaletteTarget], a                        ; $6357
    ld [wPaletteTarget + $1], a                   ; $635A
    ld a, $d2                                     ; $635D
    ld [wPaletteTarget + $2], a                   ; $635F
    xor a                                         ; $6362
    ldh [hScxShadow], a                           ; $6363
    ldh [hScyShadow], a                           ; $6365
    ld a, $08                                     ; $6367
    ld [wHsCursorX], a                            ; $6369
    ld a, $07                                     ; $636C
    ld [wHsCursorY], a                            ; $636E
    call Anim_ClearSlots                          ; $6371
    farcopy Mem_CopyFromBank, Gfx_1C_58A0_Mode0C_State02_Setup, $8580, $0280 ; $6374
    farcopy Mem_CopyFromBank, Gfx_1C_5B60_Mode0C_State02_Setup, $8660, $0060 ; $6382
    farcopy Mem_CopyFromBank, Gfx_1C_5C60_Mode0C_State02_Setup, $8760, $0060 ; $6390
    farcopy Mem_CopyFromBank, Gfx_3F_7700_Mode0C_State02_Setup, $8e00, $01f0 ; $639E
    farcopy Mem_CopyFromBank, Map_3F_7D00_Mode0C_State02_Setup, $9800, $0240 ; $63AC
    ld hl, $9a40                                  ; $63BA
    ld bc, $01c0                                  ; $63BD
    ld a, $ff                                     ; $63C0
    call Mem_FillBc1                              ; $63C2
    ld hl, $8ff0                                  ; $63C5
    ld bc, $0010                                  ; $63C8
    ld de, $ffff                                  ; $63CB
    call Mem_FillWords                            ; $63CE

    ; The picked photo (`wHotSpotShownPhoto`): its 224 tiles straight from `wPhotoImage` to VRAM, then its hot spots
    ; (positions, sounds, effects, jump targets).
    ld a, [wPhotoIndex]                           ; $63D1
    ld [wHotSpotShownPhoto], a                    ; $63D4
    ldh [hFarcallAArg], a                         ; $63D7
    farcall Photo_LoadImage_Far                   ; $63D9
    ld a, $00                                     ; $63E1
    ld hl, wPhotoImage                            ; $63E3
    ld de, $9000                                  ; $63E6
    ld bc, $0800                                  ; $63E9
    call Mem_CopyFromBank                         ; $63EC
    ld a, $00                                     ; $63EF
    ld hl, wPhotoImage + $800                     ; $63F1
    ld de, $8800                                  ; $63F4
    ld bc, $0600                                  ; $63F7
    call Mem_CopyFromBank                         ; $63FA
    ld a, [wHotSpotShownPhoto]                    ; $63FD
    ldh [hFarcallAArg], a                         ; $6400
    farcall Photo_LoadHotspotsTranslated_Far      ; $6402
    screen_on                                     ; $640A
    play_music MUSIC_STOP                         ; $6413
    call Pal_FadeIn                               ; $641A
    next_state                                    ; $641D
    ret                                           ; $6421



; ================================================================================================================
; Mode0C_State03_Browse
; Hot-spot viewer state 3: the D-pad moves the pointer (with repeat); A or B is kept in `wAbResult` for state 4.
; -- cross-references, generated from the code --
; Calls: HotSpot_DrawPointer, HotSpot_PointerMove
; Reads: hKeysNew
; Writes: wAbResult
; Listed in: Mode0C_StateTable
; ================================================================================================================
; C: pointer hand moves over the photo
Mode0C_State03_Browse::
    call HotSpot_PointerMove                      ; $6422
    call HotSpot_DrawPointer                      ; $6425
    ldh a, [hKeysNew]                             ; $6428
    and PADF_A | PADF_B                           ; $642A
    ret z                                         ; $642C

    ld [wAbResult], a                             ; $642D
    next_state                                    ; $6430
    ret                                           ; $6434



; ================================================================================================================
; Mode0C_State04_Activate
; Hot-spot viewer state 4: B: screen off, back to the photo grid (state 0). A: the pointer's press animation; on a
; cell with no hot spot it springs back (frame 2) to state 3; on a hot spot (index in C) it plays the spot's
; sound, loads its JUMP photo and runs its effect, then loads that photo's hot spots, so the visitor can go on
; from photo to photo.
; -- cross-references, generated from the code --
; Calls: HotSpot_FindUnderPointer, HotSpot_LoadTargetPhoto, HotSpot_PlayJingle, HotSpot_PointerAnimWait,
;     HotSpot_RunEffect, Photo_LoadHotspotsTranslated_Far
; Reads: wAbResult, wHotSpotShownPhoto
; Writes: hFarcallAArg
; Takes the address of: wSpriteAnimFrame
; Listed in: Mode0C_StateTable
; ================================================================================================================
; C: A: looks for a hot spot under the pointer and plays its effect; B leaves
Mode0C_State04_Activate::
    ld a, [wAbResult]                             ; $6435
    bit 0, a                                      ; $6438
    jr z, jr_003_6476                             ; $643A

    ld hl, wSpriteAnimFrame                       ; $643C
    inc [hl]                                      ; $643F
    call HotSpot_FindUnderPointer                 ; $6440
    jr c, jr_003_6450                             ; $6443

    ld e, $02                                     ; $6445
    call HotSpot_PointerAnimWait                  ; $6447
    set_state STATE_0C_BROWSE                     ; $644A
    ret                                           ; $644F


    ; A hot spot: sound, the JUMP photo, the transition, then the new photo's hot spots.
jr_003_6450:
    ld e, $03                                     ; $6450
    call HotSpot_PointerAnimWait                  ; $6452
    ld b, $00                                     ; $6455
    call HotSpot_PlayJingle                       ; $6457
    call HotSpot_LoadTargetPhoto                  ; $645A
    call HotSpot_RunEffect                        ; $645D
    ld a, [wHotSpotShownPhoto]                    ; $6460
    ldh [hFarcallAArg], a                         ; $6463
    farcall Photo_LoadHotspotsTranslated_Far      ; $6465
    ld a, [wHotSpotShownPhoto]                    ; $646D  Loaded and not used: `set_state` writes its own value.
    set_state STATE_0C_BROWSE                     ; $6470
    ret                                           ; $6475


jr_003_6476:
    screen_off                                    ; $6476
    set_state STATE_0C_INIT                       ; $647C
    ret                                           ; $6481



; ================================================================================================================
; HotSpot_PointerAnimWait
; Draws the pointer hand frame after frame (one VBlank each) until its animation frame `wSpriteAnimFrame` reaches
; E, then resets it to 0: the press (E = 3) or the spring back (E = 2). Keeps BC.
; -- cross-references, generated from the code --
; Called by: Mode0C_State04_Activate
; Calls: HotSpot_DrawPointer, Oam_HideUnused
; Reads: wSpriteAnimFrame
; Writes: wSpriteAnimFrame
; ================================================================================================================
; C: runs the pointer animation until frame E. L3 pass: not reached by the 206 BGB replays; executed in the organic
; runs of the core emulator (coverage/results/merged_state/cov.npz)
HotSpot_PointerAnimWait::
    push bc                                       ; $6482

    ; One frame.
jr_003_6483:
    push de                                       ; $6483
    call HotSpot_DrawPointer                      ; $6484
    call Oam_HideUnused                           ; $6487
    rst Rst08_WaitVBlank                          ; $648A
    pop de                                        ; $648B
    ld a, [wSpriteAnimFrame]                      ; $648C
    cp e                                          ; $648F
    jr nz, jr_003_6483                            ; $6490

    ; The resting picture again.
    xor a                                         ; $6492
    ld [wSpriteAnimFrame], a                      ; $6493
    call HotSpot_DrawPointer                      ; $6496
    pop bc                                        ; $6499
    ret                                           ; $649A



; ================================================================================================================
; HotSpot_DrawPointer
; Draws the pointer hand of the viewer at cell (`wHsCursorX`, `wHsCursorY`), i.e. x = 8 cx + $18, y = 8 cy + $20,
; with the meta-sprite of `HotSpot_DrawPointer_Tbl64DE` [frame] (pairs {meta-sprite, frames to hold}); the frame
; advances only while it is neither 0 (rest) nor 3 (held).
; -- cross-references, generated from the code --
; Called by: HotSpot_PointerAnimWait, Mode0C_State03_Browse
; Calls: Oam_AddMeta_B01_4000
; Reads: wHsCursorX, wHsCursorY, wSpriteAnimFrame, wSpriteAnimTick
; Writes: wSpriteAnimTick
; Takes the address of: wSpriteAnimFrame, wSpriteAnimTick
; ================================================================================================================
; C: draws the pointer hand at (cursor_x
HotSpot_DrawPointer::
    ; Cell to pixels.
    ld a, [wHsCursorX]                            ; $649B
    sla a                                         ; $649E
    sla a                                         ; $64A0
    sla a                                         ; $64A2
    add $18                                       ; $64A4
    ld b, a                                       ; $64A6
    ld a, [wHsCursorY]                            ; $64A7
    sla a                                         ; $64AA
    sla a                                         ; $64AC
    sla a                                         ; $64AE
    add $20                                       ; $64B0
    ld c, a                                       ; $64B2
    ld a, [wSpriteAnimFrame]                      ; $64B3
    sla a                                         ; $64B6
    ld e, a                                       ; $64B8
    ld d, $00                                     ; $64B9

    ; The picture of this frame, held for the number of ticks after it.
    ld hl, HotSpot_DrawPointer_Tbl64DE            ; $64BB
    add hl, de                                    ; $64BE
    ld a, [hl+]                                   ; $64BF
    call Oam_AddMeta_B01_4000                     ; $64C0
    ld a, [wSpriteAnimTick]                       ; $64C3
    cp [hl]                                       ; $64C6
    jr nz, jr_003_64d1                            ; $64C7

    ld hl, wSpriteAnimFrame                       ; $64C9
    inc [hl]                                      ; $64CC
    xor a                                         ; $64CD
    ld [wSpriteAnimTick], a                       ; $64CE

    ; Frames 0 and 3 are the ends of the movement: they hold until the caller changes the frame.
jr_003_64d1:
    ld a, [wSpriteAnimFrame]                      ; $64D1
    and a                                         ; $64D4
    ret z                                         ; $64D5

    cp $03                                        ; $64D6
    ret z                                         ; $64D8

    ld hl, wSpriteAnimTick                        ; $64D9
    inc [hl]                                      ; $64DC
    ret                                           ; $64DD



; ================================================================================================================
; HotSpot_DrawPointer_Tbl64DE
; -- cross-references, generated from the code --
; Data: 8 bytes
; Shown on: mode $0C state $03 (Photo grid then the photo with the pointer hand - browse), mode $0C state $04
;     (Photo grid then the photo with the pointer hand - activate)
; Address taken by: HotSpot_DrawPointer
; ================================================================================================================
; C: auto: 8 bytes, bytes; referenced by HotSpot_DrawPointer. L3 pass: not reached by the 206 BGB replays; read in the
; organic runs of the core emulator (coverage/results/merged_state/cov.npz, first read in mode 0C)
HotSpot_DrawPointer_Tbl64DE::
    db $a0, $06, $a1, $06, $9f, $06, $9f, $ff


; ================================================================================================================
; HotSpot_PointerMove
; The D-pad (keys new with repeat) moves the viewer's pointer: x 0-14, y 0-12, stopping at the edges. No sound.
; -- cross-references, generated from the code --
; Called by: Mode0C_State03_Browse
; Calls: HotSpot_PointerMoveX, HotSpot_PointerMoveY
; Reads: hKeysNewRepeat, wHsCursorX, wHsCursorY
; Writes: wHsCursorX, wHsCursorY
; ================================================================================================================
; C: D-pad moves the pointer (x 0..14
HotSpot_PointerMove::
    ldh a, [hKeysNewRepeat]                       ; $64E6
    ld b, a                                       ; $64E8
    ld a, [wHsCursorX]                            ; $64E9
    call HotSpot_PointerMoveX                     ; $64EC
    ld [wHsCursorX], a                            ; $64EF
    ld a, [wHsCursorY]                            ; $64F2
    call HotSpot_PointerMoveY                     ; $64F5
    ld [wHsCursorY], a                            ; $64F8
    ret                                           ; $64FB



; ================================================================================================================
; HotSpot_PointerMoveX
; A = x; Left lowers it down to 0, Right raises it up to 14 (B = keys).
; -- cross-references, generated from the code --
; Called by: HotSpot_PointerMove
; ================================================================================================================
; C: L3 pass: not reached by the 206 BGB replays; executed in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz)
HotSpot_PointerMoveX::
    bit 5, b                                      ; $64FC
    jr z, jr_003_6504                             ; $64FE

    and a                                         ; $6500
    ret z                                         ; $6501

    dec a                                         ; $6502
    ret                                           ; $6503


jr_003_6504:
    bit 4, b                                      ; $6504
    ret z                                         ; $6506

    cp $0e                                        ; $6507
    ret z                                         ; $6509

    inc a                                         ; $650A
    ret                                           ; $650B



; ================================================================================================================
; HotSpot_PointerMoveY
; A = y; Up lowers it down to 0, Down raises it up to 12 (B = keys).
; -- cross-references, generated from the code --
; Called by: HotSpot_PointerMove
; ================================================================================================================
; C: L3 pass: not reached by the 206 BGB replays; executed in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz)
HotSpot_PointerMoveY::
    bit 6, b                                      ; $650C
    jr z, jr_003_6514                             ; $650E

    and a                                         ; $6510
    ret z                                         ; $6511

    dec a                                         ; $6512
    ret                                           ; $6513


jr_003_6514:
    bit 7, b                                      ; $6514
    ret z                                         ; $6516

    cp $0c                                        ; $6517
    ret z                                         ; $6519

    inc a                                         ; $651A
    ret                                           ; $651B



; ================================================================================================================
; HotSpot_PlayJingle
; Plays the sound of hot spot C (byte $0F + C of `wHotspotBlock`; $FF = none) through `HotSpotEd_SoundList`:
; $00-$1F sound effects, $20-$3F songs. B must be 0.
; -- cross-references, generated from the code --
; Called by: Mode0C_State04_Activate
; Calls: Snd_PlayFromList
; Takes the address of: wHotspotBlock
; ================================================================================================================
; C: plays the sound list of the hot spot. L3 pass: no organic run reached it (BGB replays, BGB scenarios, core
; organic runs); C from the code: plays the sound of a hot spot (byte $0F of its record in wHotspotBlock, $FF = none)
; through HotSpotEd_SoundList
HotSpot_PlayJingle::
    ld hl, wHotspotBlock + $f                     ; $651C
    add hl, bc                                    ; $651F
    ld a, [hl]                                    ; $6520
    cp $ff                                        ; $6521
    ret z                                         ; $6523

    ld hl, HotSpotEd_SoundList                    ; $6524
    call Snd_PlayFromList                         ; $6527
    ret                                           ; $652A



; ================================================================================================================
; HotSpot_LoadTargetPhoto
; Loads the JUMP photo of hot spot C (byte $19 + C of `wHotspotBlock`; $FF = none: nothing loaded) into
; `wPhotoImage` and makes it `wHotSpotShownPhoto`. Keeps BC.
; -- cross-references, generated from the code --
; Called by: Mode0C_State04_Activate
; Calls: Photo_LoadImage_Far
; Writes: hFarcallAArg, wHotSpotShownPhoto
; Takes the address of: wHotspotBlock
; ================================================================================================================
; C: far call 02:4C80 for the JUMP target photo
HotSpot_LoadTargetPhoto::
    ld hl, wHotspotBlock + $19                    ; $652B
    add hl, bc                                    ; $652E
    ld a, [hl]                                    ; $652F
    cp $ff                                        ; $6530
    ret z                                         ; $6532

    push bc                                       ; $6533
    ld [wHotSpotShownPhoto], a                    ; $6534
    ldh [hFarcallAArg], a                         ; $6537
    farcall Photo_LoadImage_Far                   ; $6539
    pop bc                                        ; $6541
    ret                                           ; $6542



; ================================================================================================================
; HotSpot_RunEffect
; Runs the transition effect of hot spot C (byte $14 + C of `wHotspotBlock`) through `HotSpot_EffectTbl` [effect +
; 1]: $FF none (plain swap), 0-7 the eight effects, 8-15 the page flip; each effect ends with the new photo in
; VRAM. Returns through `HotSpot_RunEffect_Return` (pushed), keeping BC.
; -- cross-references, generated from the code --
; Called by: Mode0C_State04_Activate
; Takes the address of: wHotspotBlock
; ================================================================================================================
; C: dispatches the effect number through the table at 655D
HotSpot_RunEffect::
    ; The effect number of the spot; a common return address is pushed first.
    ld hl, wHotspotBlock + $14                    ; $6543
    add hl, bc                                    ; $6546
    ld a, [hl]                                    ; $6547
    push bc                                       ; $6548
    ld hl, HotSpot_RunEffect_Return               ; $6549
    push hl                                       ; $654C
    inc a                                         ; $654D
    sla a                                         ; $654E

    ; $FF (none) + 1 is entry 0.
    ld c, a                                       ; $6550
    ld b, $00                                     ; $6551
    ld hl, HotSpot_EffectTbl                      ; $6553
    add hl, bc                                    ; $6556
    ld a, [hl+]                                   ; $6557
    ld h, [hl]                                    ; $6558
    ld l, a                                       ; $6559
    jp hl                                         ; $655A



; ================================================================================================================
; HotSpot_RunEffect_Return
; Hot spots (viewer mode $0C and editor mode $1A, docs §16.8): C from the code: pop bc / ret tail of
; HotSpot_RunEffect.
; -- cross-references, generated from the code --
; Address taken by: HotSpot_RunEffect
; ================================================================================================================
; C: L3 pass: no organic run reached it (BGB replays, BGB scenarios, core organic runs); C from the code: pop bc / ret
; tail of HotSpot_RunEffect
HotSpot_RunEffect_Return::
    pop bc                                        ; $655B
    ret                                           ; $655C



; ================================================================================================================
; HotSpot_EffectTbl
; -- cross-references, generated from the code --
; Data: 34 bytes
; Shown on: mode $0C state $04 (Photo grid then the photo with the pointer hand - activate)
; Address taken by: HotSpot_RunEffect
; ================================================================================================================
; C: 17 words: effect $FF (plain swap)
HotSpot_EffectTbl::
    dw HotSpotFx_FF_PlainSwap
    dw HotSpotFx_00_Checkerboard
    dw HotSpotFx_01_StripeWipe
    dw HotSpotFx_02_FadeThroughBlack
    dw HotSpotFx_03_Negative
    dw HotSpotFx_04_WhiteFlash
    dw HotSpotFx_05_ColumnShear
    dw HotSpotFx_06_CentreWindow
    dw HotSpotFx_07_Wave
    dw HotSpotFx_08_to_0F_PageFlip
    dw HotSpotFx_08_to_0F_PageFlip
    dw HotSpotFx_08_to_0F_PageFlip
    dw HotSpotFx_08_to_0F_PageFlip
    dw HotSpotFx_08_to_0F_PageFlip
    dw HotSpotFx_08_to_0F_PageFlip
    dw HotSpotFx_08_to_0F_PageFlip
    dw HotSpotFx_08_to_0F_PageFlip


; ================================================================================================================
; HotSpot_WaitFrame
; Hot spots (viewer mode $0C and editor mode $1A, docs §16.8): Rst 08 keeping BC / DE / HL.; C from the code:
; waits one VBlank keeping BC, DE, HL (hot-spot tile effects).
; -- cross-references, generated from the code --
; Called by: HotSpotFx_00_Checkerboard
; ================================================================================================================
; C: rst 08 keeping BC / DE / HL. L3 pass: no organic run reached it (BGB replays, BGB scenarios, core organic runs);
; C from the code: waits one VBlank keeping BC, DE, HL (hot-spot tile effects)
HotSpot_WaitFrame::
    push bc                                       ; $657F
    push de                                       ; $6580
    push hl                                       ; $6581
    rst Rst08_WaitVBlank                          ; $6582
    pop hl                                        ; $6583
    pop de                                        ; $6584
    pop bc                                        ; $6585
    ret                                           ; $6586



; ================================================================================================================
; HotSpot_CopyTile
; Hot spots (viewer mode $0C and editor mode $1A, docs §16.8): A = tile number: copies the 16-byte tile of the
; working buffer to VRAM.; C from the code: copies tile A of the photo (wPhotoImage) to its own VRAM slot ($8000 /
; $9000 by bit 7), used by the spiral steps of the hot-spot effects.
; -- cross-references, generated from the code --
; Called by: HotSpotFx_00_Checkerboard, HotSpotFx_CopyColumn14, HotSpotFx_SpiralStepDown,
;     HotSpotFx_SpiralStepLeft, HotSpotFx_SpiralStepRight, HotSpotFx_SpiralStepUp
; Calls: Vram_CopyFromBank
; Takes the address of: wPhotoImage
; ================================================================================================================
; C: A = tile number: copies the 16-byte tile of the working buffer to VRAM. L3 pass: no organic run reached it (BGB
; replays, BGB scenarios, core organic runs); C from the code: copies tile A of the photo (wPhotoImage) to its own
; VRAM slot ($8000 / $9000 by bit 7), used by the spiral steps of the ...
HotSpot_CopyTile::
    ; Tiles $80 and above are at $8800, i.e. $8000 + 16 x A; the others at $9000.
    push bc                                       ; $6587
    push de                                       ; $6588
    push hl                                       ; $6589
    cp $80                                        ; $658A
    jr nc, jr_003_6593                            ; $658C

    ld hl, $9000                                  ; $658E
    jr jr_003_6596                                ; $6591

jr_003_6593:
    ld hl, $8000                                  ; $6593

    ; 16 x A, the same offset in VRAM and in the photo.
jr_003_6596:
    swap a                                        ; $6596
    push af                                       ; $6598
    and $f0                                       ; $6599
    ld c, a                                       ; $659B
    pop af                                        ; $659C
    and $0f                                       ; $659D
    ld b, a                                       ; $659F
    add hl, bc                                    ; $65A0
    push hl                                       ; $65A1
    ld hl, wPhotoImage                            ; $65A2
    add hl, bc                                    ; $65A5
    ld a, $00                                     ; $65A6
    pop de                                        ; $65A8
    ld bc, $0010                                  ; $65A9
    call Vram_CopyFromBank                        ; $65AC
    pop hl                                        ; $65AF
    pop de                                        ; $65B0
    pop bc                                        ; $65B1
    ret                                           ; $65B2



; ================================================================================================================
; HotSpot_CopyTileFrom
; Hot spots (viewer mode $0C and editor mode $1A, docs §16.8): A = destination tile.; C from the code: copies
; photo tile C to the VRAM slot of tile A (hot-spot effects).
; -- cross-references, generated from the code --
; Called by: HotSpotFx_01_StripeWipe
; Calls: Vram_CopyFromBank
; Takes the address of: wPhotoImage
; ================================================================================================================
; C: A = destination tile. L3 pass: no organic run reached it (BGB replays, BGB scenarios, core organic runs); C from
; the code: copies photo tile C to the VRAM slot of tile A (hot-spot effects)
HotSpot_CopyTileFrom::
    ; The destination: tiles $80 and above from $8000, the others from $9000.
    push de                                       ; $65B3
    push hl                                       ; $65B4
    cp $80                                        ; $65B5
    jr nc, jr_003_65be                            ; $65B7

    ld hl, $9000                                  ; $65B9
    jr jr_003_65c1                                ; $65BC

jr_003_65be:
    ld hl, $8000                                  ; $65BE

    ; Plus 16 x A.
jr_003_65c1:
    swap a                                        ; $65C1
    push af                                       ; $65C3
    and $f0                                       ; $65C4
    ld e, a                                       ; $65C6
    pop af                                        ; $65C7
    and $0f                                       ; $65C8
    ld d, a                                       ; $65CA
    add hl, de                                    ; $65CB

    ; The source: photo tile C.
    push hl                                       ; $65CC
    ld a, c                                       ; $65CD
    swap a                                        ; $65CE
    push af                                       ; $65D0
    and $f0                                       ; $65D1
    ld c, a                                       ; $65D3
    pop af                                        ; $65D4
    and $0f                                       ; $65D5
    ld b, a                                       ; $65D7
    ld hl, wPhotoImage                            ; $65D8
    add hl, bc                                    ; $65DB
    ld a, $00                                     ; $65DC
    pop de                                        ; $65DE
    ld bc, $0010                                  ; $65DF
    call Vram_CopyFromBank                        ; $65E2
    pop hl                                        ; $65E5
    pop de                                        ; $65E6
    ret                                           ; $65E7



; ================================================================================================================
; HotSpot_MoveTileInVram
; Hot spots (viewer mode $0C and editor mode $1A, docs §16.8): A = destination tile.; C from the code: copies VRAM
; tile C to the slot of tile A (hot-spot effects).
; -- cross-references, generated from the code --
; Called by: HotSpotFx_MoveColumn14
; Calls: Vram_CopyFromBank_4
; ================================================================================================================
; C: A = destination tile. L3 pass: no organic run reached it (BGB replays, BGB scenarios, core organic runs); C from
; the code: copies VRAM tile C to the slot of tile A (hot-spot effects)
HotSpot_MoveTileInVram::
    ; The destination: tiles $80 and above from $8000, the others from $9000.
    push de                                       ; $65E8
    push hl                                       ; $65E9
    cp $80                                        ; $65EA
    jr nc, jr_003_65f3                            ; $65EC

    ld hl, $9000                                  ; $65EE
    jr jr_003_65f6                                ; $65F1

jr_003_65f3:
    ld hl, $8000                                  ; $65F3

jr_003_65f6:
    swap a                                        ; $65F6
    push af                                       ; $65F8
    and $f0                                       ; $65F9
    ld e, a                                       ; $65FB
    pop af                                        ; $65FC
    and $0f                                       ; $65FD
    ld d, a                                       ; $65FF
    add hl, de                                    ; $6600

    ; The source, by the same rule.
    push hl                                       ; $6601
    ld a, c                                       ; $6602
    cp $80                                        ; $6603
    jr nc, jr_003_660c                            ; $6605

    ld hl, $9000                                  ; $6607
    jr jr_003_660f                                ; $660A

jr_003_660c:
    ld hl, $8000                                  ; $660C

    ; Plus 16 x C; copied within VRAM.
jr_003_660f:
    swap a                                        ; $660F
    push af                                       ; $6611
    and $f0                                       ; $6612
    ld c, a                                       ; $6614
    pop af                                        ; $6615
    and $0f                                       ; $6616
    ld b, a                                       ; $6618
    add hl, bc                                    ; $6619
    xor a                                         ; $661A
    pop de                                        ; $661B
    ld bc, $0010                                  ; $661C
    call Vram_CopyFromBank_4                      ; $661F
    pop hl                                        ; $6622
    pop de                                        ; $6623
    ret                                           ; $6624



; ================================================================================================================
; HotSpotFx_FF_PlainSwap
; Hot-spot effect helper (bank 3, docs §16.8, §16.28): No effect: copies the new photo to VRAM.
; -- cross-references, generated from the code --
; Calls: Vram_CopyFromBank
; Takes the address of: wPhotoImage
; Listed in: HotSpot_EffectTbl
; ================================================================================================================
; C: no effect: copies the new photo to VRAM
HotSpotFx_FF_PlainSwap::
    ld a, $00                                     ; $6625
    ld hl, wPhotoImage                            ; $6627
    ld de, $9000                                  ; $662A
    ld bc, $0800                                  ; $662D
    call Vram_CopyFromBank                        ; $6630
    ld a, $00                                     ; $6633
    ld hl, wPhotoImage + $800                     ; $6635
    ld de, $8800                                  ; $6638
    ld bc, $0600                                  ; $663B
    call Vram_CopyFromBank                        ; $663E
    ret                                           ; $6641



; ================================================================================================================
; HotSpotFx_00_Checkerboard
; Effect 0: the new photo comes in by a checkerboard of tiles in nine frames: the 16 cells of
; `HotSpotFx_00_Checkerboard_CellTbl` (every other tile of two rows) at E, moving up two rows a frame from row $C,
; then their neighbours (offset ^1) at D two frames later.
; -- cross-references, generated from the code --
; Calls: HotSpot_CopyTile, HotSpot_WaitFrame
; Listed in: HotSpot_EffectTbl
; ================================================================================================================
; C: dissolve through a checkerboard of tiles
HotSpotFx_00_Checkerboard::
    ld de, $c0c0                                  ; $6642: $11 $c0 $c0 (a number, not a RAM address: ram_exclude)

    ; Frames 1-2: the 16 cells at E.
    ld b, $02                                     ; $6645

jr_003_6647:
    ld hl, HotSpotFx_00_Checkerboard_CellTbl      ; $6647
    ld c, $10                                     ; $664A

jr_003_664c:
    ld a, [hl+]                                   ; $664C
    add e                                         ; $664D
    call HotSpot_CopyTile                         ; $664E
    dec c                                         ; $6651
    jr nz, jr_003_664c                            ; $6652

    call HotSpot_WaitFrame                        ; $6654
    ld a, e                                       ; $6657
    sub $20                                       ; $6658
    ld e, a                                       ; $665A
    dec b                                         ; $665B
    jr nz, jr_003_6647                            ; $665C

    ; Frames 3-7: the cells at E and their neighbours at D.
    ld b, $05                                     ; $665E

jr_003_6660:
    ld hl, HotSpotFx_00_Checkerboard_CellTbl      ; $6660
    ld c, $10                                     ; $6663

jr_003_6665:
    ld a, [hl+]                                   ; $6665
    push af                                       ; $6666
    add e                                         ; $6667
    call HotSpot_CopyTile                         ; $6668
    pop af                                        ; $666B
    add d                                         ; $666C
    xor $01                                       ; $666D
    call HotSpot_CopyTile                         ; $666F
    dec c                                         ; $6672
    jr nz, jr_003_6665                            ; $6673

    call HotSpot_WaitFrame                        ; $6675
    ld a, e                                       ; $6678
    sub $20                                       ; $6679
    ld e, a                                       ; $667B
    ld a, d                                       ; $667C
    sub $20                                       ; $667D
    ld d, a                                       ; $667F
    dec b                                         ; $6680
    jr nz, jr_003_6660                            ; $6681

    ; Frames 8-9: the neighbours at D only.
    ld b, $02                                     ; $6683

jr_003_6685:
    ld hl, HotSpotFx_00_Checkerboard_CellTbl      ; $6685
    ld c, $10                                     ; $6688

jr_003_668a:
    ld a, [hl+]                                   ; $668A
    add d                                         ; $668B
    xor $01                                       ; $668C
    call HotSpot_CopyTile                         ; $668E
    dec c                                         ; $6691
    jr nz, jr_003_668a                            ; $6692

    call HotSpot_WaitFrame                        ; $6694
    ld a, d                                       ; $6697
    sub $20                                       ; $6698
    ld d, a                                       ; $669A
    dec b                                         ; $669B
    jr nz, jr_003_6685                            ; $669C

    ret                                           ; $669E



; ================================================================================================================
; HotSpotFx_00_Checkerboard_CellTbl
; -- cross-references, generated from the code --
; Data: 16 bytes
; Shown on: mode $0C state $04 (Photo grid then the photo with the pointer hand - activate)
; Address taken by: HotSpotFx_00_Checkerboard
; ================================================================================================================
; C: 16 tile-index offsets $1F,$1D,...,$11,$0E,$0C,...,$00 (not tile graphics): the 16 cells of a checkerboard over
; two tile rows (row 1 odd columns, row 0 even columns); HotSpotFx_00_Checkerboard adds the band base (E or D) to each
; and copies that tile with HotSpot_CopyTile. Code read
HotSpotFx_00_Checkerboard_CellTbl::
    db $1f, $1d, $1b, $19, $17, $15, $13, $11, $0e, $0c, $0a, $08, $06, $04, $02, $00


; ================================================================================================================
; HotSpotFx_01_StripeWipe
; Effect 1: 16 passes, each copying a growing run of diagonal stripes of the new photo (D and E step through the
; tiles 16 apart, 14 rows), so the photo arrives in slanted stripes from the right. (I)
; -- cross-references, generated from the code --
; Calls: HotSpot_CopyTileFrom
; Listed in: HotSpot_EffectTbl
; ================================================================================================================
; C: ragged stripe wipe
HotSpotFx_01_StripeWipe::
    ; 16 passes, one more column each time.
    ld b, $10                                     ; $66AF

jr_003_66b1:
    push bc                                       ; $66B1
    ld a, b                                       ; $66B2
    dec a                                         ; $66B3
    ld d, a                                       ; $66B4
    ld e, $00                                     ; $66B5
    ld a, b                                       ; $66B7
    cpl                                           ; $66B8
    add $12                                       ; $66B9
    ld b, a                                       ; $66BB

    ; One column: 14 tiles, a row (16 tiles) apart.
jr_003_66bc:
    push de                                       ; $66BC
    ld c, $0e                                     ; $66BD

jr_003_66bf:
    push bc                                       ; $66BF
    ld a, d                                       ; $66C0
    ld c, e                                       ; $66C1
    call HotSpot_CopyTileFrom                     ; $66C2
    ld a, e                                       ; $66C5
    add $10                                       ; $66C6
    ld e, a                                       ; $66C8
    ld a, d                                       ; $66C9
    add $10                                       ; $66CA
    ld d, a                                       ; $66CC
    pop bc                                        ; $66CD
    dec c                                         ; $66CE
    jr nz, jr_003_66bf                            ; $66CF

    ; The next column of the pass.
    pop de                                        ; $66D1
    inc d                                         ; $66D2
    inc e                                         ; $66D3
    dec b                                         ; $66D4
    jr nz, jr_003_66bc                            ; $66D5

    pop bc                                        ; $66D7
    dec b                                         ; $66D8
    jr nz, jr_003_66b1                            ; $66D9

    ret                                           ; $66DB



; ================================================================================================================
; HotSpotFx_02_FadeThroughBlack
; Effect 2, a fade through black. The shown photo is read back from VRAM into `wPhotoImage`, then darkened four
; times by one shade, each step shown. The new photo is shown two shades darker, one shade darker, then as it is.
; The darkening works on the bit planes: high = high OR low, low = NOT old high XOR new high, which gives shade +
; 1, at most 3 (black).
; -- cross-references, generated from the code --
; Calls: Photo_LoadImage_Far, Vram_CopyFromBank, Vram_CopyFromBank_4
; Reads: wHotSpotShownPhoto
; Writes: hFarcallAArg
; Takes the address of: wPhotoImage
; Listed in: HotSpot_EffectTbl
; ================================================================================================================
; C: fade through black
HotSpotFx_02_FadeThroughBlack::
    ; The shown photo read back from VRAM ($9000, $8800).
    ld a, $00                                     ; $66DC
    ld hl, $9000                                  ; $66DE
    ld de, wPhotoImage                            ; $66E1
    ld bc, $0800                                  ; $66E4
    call Vram_CopyFromBank_4                      ; $66E7
    ld a, $00                                     ; $66EA
    ld hl, $8800                                  ; $66EC
    ld de, wPhotoImage + $800                     ; $66EF
    ld bc, $0600                                  ; $66F2
    call Vram_CopyFromBank_4                      ; $66F5

    ; Four times: every pixel one shade darker, shown.
    ld b, $04                                     ; $66F8

jr_003_66fa:
    push bc                                       ; $66FA
    ld hl, wPhotoImage + $1                       ; $66FB
    ld bc, $0700                                  ; $66FE

jr_003_6701:
    ld a, [hl-]                                   ; $6701
    or [hl]                                       ; $6702
    ld [hl+], a                                   ; $6703
    push af                                       ; $6704
    ld a, [hl-]                                   ; $6705
    cpl                                           ; $6706
    xor [hl]                                      ; $6707
    ld [hl+], a                                   ; $6708
    pop af                                        ; $6709
    ld [hl+], a                                   ; $670A
    inc hl                                        ; $670B
    dec bc                                        ; $670C
    ld a, b                                       ; $670D
    or c                                          ; $670E
    jr nz, jr_003_6701                            ; $670F

    ld a, $00                                     ; $6711
    ld hl, wPhotoImage                            ; $6713
    ld de, $9000                                  ; $6716
    ld bc, $0800                                  ; $6719
    call Vram_CopyFromBank                        ; $671C
    ld a, $00                                     ; $671F
    ld hl, wPhotoImage + $800                     ; $6721
    ld de, $8800                                  ; $6724
    ld bc, $0600                                  ; $6727
    call Vram_CopyFromBank                        ; $672A
    pop bc                                        ; $672D
    dec b                                         ; $672E
    jr nz, jr_003_66fa                            ; $672F

    ; The new photo two shades darker (high = $FF, low = high OR low), shown.
    ld a, [wHotSpotShownPhoto]                    ; $6731
    ldh [hFarcallAArg], a                         ; $6734
    farcall Photo_LoadImage_Far                   ; $6736
    ld hl, wPhotoImage + $1                       ; $673E
    ld bc, $0700                                  ; $6741

jr_003_6744:
    ld a, [hl-]                                   ; $6744
    or [hl]                                       ; $6745
    ld [hl+], a                                   ; $6746
    ld a, $ff                                     ; $6747
    ld [hl+], a                                   ; $6749
    inc hl                                        ; $674A
    dec bc                                        ; $674B
    ld a, b                                       ; $674C
    or c                                          ; $674D
    jr nz, jr_003_6744                            ; $674E

    ld a, $00                                     ; $6750
    ld hl, wPhotoImage                            ; $6752
    ld de, $9000                                  ; $6755
    ld bc, $0800                                  ; $6758
    call Vram_CopyFromBank                        ; $675B
    ld a, $00                                     ; $675E
    ld hl, wPhotoImage + $800                     ; $6760
    ld de, $8800                                  ; $6763
    ld bc, $0600                                  ; $6766
    call Vram_CopyFromBank                        ; $6769

    ; Again, one shade darker, shown.
    ld a, [wHotSpotShownPhoto]                    ; $676C
    ldh [hFarcallAArg], a                         ; $676F
    farcall Photo_LoadImage_Far                   ; $6771
    ld hl, wPhotoImage + $1                       ; $6779
    ld bc, $0700                                  ; $677C

jr_003_677f:
    ld a, [hl-]                                   ; $677F
    or [hl]                                       ; $6780
    ld [hl+], a                                   ; $6781
    push af                                       ; $6782
    ld a, [hl-]                                   ; $6783
    cpl                                           ; $6784
    xor [hl]                                      ; $6785
    ld [hl+], a                                   ; $6786
    pop af                                        ; $6787
    ld [hl+], a                                   ; $6788
    inc hl                                        ; $6789
    dec bc                                        ; $678A
    ld a, b                                       ; $678B
    or c                                          ; $678C
    jr nz, jr_003_677f                            ; $678D

    ld a, $00                                     ; $678F
    ld hl, wPhotoImage                            ; $6791
    ld de, $9000                                  ; $6794
    ld bc, $0800                                  ; $6797
    call Vram_CopyFromBank                        ; $679A
    ld a, $00                                     ; $679D
    ld hl, wPhotoImage + $800                     ; $679F
    ld de, $8800                                  ; $67A2
    ld bc, $0600                                  ; $67A5
    call Vram_CopyFromBank                        ; $67A8

    ; Again, as it is.
    ld a, [wHotSpotShownPhoto]                    ; $67AB
    ldh [hFarcallAArg], a                         ; $67AE
    farcall Photo_LoadImage_Far                   ; $67B0
    ld a, $00                                     ; $67B8
    ld hl, wPhotoImage                            ; $67BA
    ld de, $9000                                  ; $67BD
    ld bc, $0800                                  ; $67C0
    call Vram_CopyFromBank                        ; $67C3
    ld a, $00                                     ; $67C6
    ld hl, wPhotoImage + $800                     ; $67C8
    ld de, $8800                                  ; $67CB
    ld bc, $0600                                  ; $67CE
    call Vram_CopyFromBank                        ; $67D1
    ret                                           ; $67D4



; ================================================================================================================
; HotSpotFx_03_Negative
; Effect 3: inverts the palette (`hBgpShadow` complemented) for 60 frames, swaps in the new photo while it is
; inverted, then restores the palette.
; -- cross-references, generated from the code --
; Calls: Vram_CopyFromBank, Wait_Frames
; Reads: hBgpShadow
; Writes: hBgpShadow
; Takes the address of: wPhotoImage
; Listed in: HotSpot_EffectTbl
; ================================================================================================================
; C: inverts the palette for 60 frames
HotSpotFx_03_Negative::
    ; Colours inverted for one second.
    ldh a, [hBgpShadow]                           ; $67D5
    push af                                       ; $67D7
    cpl                                           ; $67D8
    ldh [hBgpShadow], a                           ; $67D9
    ld bc, $003c                                  ; $67DB
    call Wait_Frames                              ; $67DE
    ld a, $00                                     ; $67E1
    ld hl, wPhotoImage                            ; $67E3

    ; The new photo is copied while they are still inverted.
    ld de, $9000                                  ; $67E6
    ld bc, $0800                                  ; $67E9
    call Vram_CopyFromBank                        ; $67EC
    ld a, $00                                     ; $67EF
    ld hl, wPhotoImage + $800                     ; $67F1
    ld de, $8800                                  ; $67F4
    ld bc, $0600                                  ; $67F7
    call Vram_CopyFromBank                        ; $67FA

    ; Normal colours.
    pop af                                        ; $67FD
    ldh [hBgpShadow], a                           ; $67FE
    ret                                           ; $6800



; ================================================================================================================
; HotSpotFx_04_WhiteFlash
; Effect 4: the palette steps to white in two frames, stays white 10 frames while the new photo is copied, then
; comes back.
; -- cross-references, generated from the code --
; Calls: Vram_CopyFromBank, Wait_Frames
; Reads: hBgpShadow
; Writes: hBgpShadow
; Takes the address of: wPhotoImage
; Listed in: HotSpot_EffectTbl
; ================================================================================================================
; C: flash to white
HotSpotFx_04_WhiteFlash::
    ; Two lighter palettes, one frame each.
    ldh a, [hBgpShadow]                           ; $6801
    push af                                       ; $6803
    ld a, DMGPAL_0012_LIGHTER1                    ; $6804
    ldh [hBgpShadow], a                           ; $6806
    rst Rst08_WaitVBlank                          ; $6808
    ld a, DMGPAL_0001_LIGHTER2                    ; $6809
    ldh [hBgpShadow], a                           ; $680B
    rst Rst08_WaitVBlank                          ; $680D

    ; White: the photo is changed unseen.
    ld a, DMGPAL_0000_WHITE                       ; $680E
    ldh [hBgpShadow], a                           ; $6810
    ld bc, $000a                                  ; $6812
    call Wait_Frames                              ; $6815
    ld a, $00                                     ; $6818
    ld hl, wPhotoImage                            ; $681A
    ld de, $9000                                  ; $681D
    ld bc, $0800                                  ; $6820
    call Vram_CopyFromBank                        ; $6823
    ld a, $00                                     ; $6826
    ld hl, wPhotoImage + $800                     ; $6828
    ld de, $8800                                  ; $682B
    ld bc, $0600                                  ; $682E
    call Vram_CopyFromBank                        ; $6831
    pop af                                        ; $6834
    ldh [hBgpShadow], a                           ; $6835
    ret                                           ; $6837



; ================================================================================================================
; HotSpotFx_05_ColumnShear
; Effect 5: eight passes; in each the columns already moved slide one more column inward from both edges
; (`HotSpotFx_MoveColumn14` on a column and its mirror), and the next column pair of the new photo is copied
; behind them, so the new photo closes in from both sides. (I)
; -- cross-references, generated from the code --
; Calls: HotSpotFx_CopyColumn14, HotSpotFx_MirrorColumnsDE, HotSpotFx_MoveColumn14
; Listed in: HotSpot_EffectTbl
; ================================================================================================================
; C: columns shear and re-form
HotSpotFx_05_ColumnShear::
    ld b, $08                                     ; $6838

    ; 8 passes, B from 8 to 1.
jr_003_683a:
    push bc                                       ; $683A
    ld de, $0001                                  ; $683B
    jr jr_003_6850                                ; $683E

    ; The columns already in place move one further in, with their mirror images.
jr_003_6840:
    push bc                                       ; $6840
    call HotSpotFx_MoveColumn14                   ; $6841
    call HotSpotFx_MirrorColumnsDE                ; $6844
    call HotSpotFx_MoveColumn14                   ; $6847
    call HotSpotFx_MirrorColumnsDE                ; $684A
    inc d                                         ; $684D
    inc e                                         ; $684E
    pop bc                                        ; $684F

jr_003_6850:
    dec b                                         ; $6850
    jr nz, jr_003_6840                            ; $6851

    ; The new columns of this pass,
    pop bc                                        ; $6853
    dec e                                         ; $6854
    push bc                                       ; $6855
    ld a, b                                       ; $6856
    cpl                                           ; $6857
    add $0a                                       ; $6858
    ld b, a                                       ; $685A

    ; each with its mirror image.
jr_003_685b:
    push bc                                       ; $685B
    call HotSpotFx_CopyColumn14                   ; $685C
    call HotSpotFx_MirrorColumnsDE                ; $685F
    call HotSpotFx_CopyColumn14                   ; $6862
    call HotSpotFx_MirrorColumnsDE                ; $6865
    inc e                                         ; $6868
    pop bc                                        ; $6869
    dec b                                         ; $686A
    jr nz, jr_003_685b                            ; $686B

    pop bc                                        ; $686D
    dec b                                         ; $686E
    jr nz, jr_003_683a                            ; $686F

    ret                                           ; $6871



; ================================================================================================================
; HotSpotFx_MirrorColumnsDE
; Hot-spot effect helper (bank 3, docs §16.8, §16.28): D ^= $0F, E ^= $0F: mirrors the column (low nibble) of the
; two tile indices D and E (tile index = row x 16 + column, HotSpot_CopyTile: offset = index x 16 from $9000 /
; $8000); used by HotSpotFx_05_ColumnShear between its column passes. Code read.
; -- cross-references, generated from the code --
; Called by: HotSpotFx_05_ColumnShear
; ================================================================================================================
; C: D ^= $0F, E ^= $0F: mirrors the column (low nibble) of the two tile indices D and E (tile index = row x 16 +
; column, HotSpot_CopyTile: offset = index x 16 from $9000 / $8000); used by HotSpotFx_05_ColumnShear between its
; column passes. Code read
HotSpotFx_MirrorColumnsDE::
    ld a, d                                       ; $6872
    xor $0f                                       ; $6873
    ld d, a                                       ; $6875
    ld a, e                                       ; $6876
    xor $0f                                       ; $6877
    ld e, a                                       ; $6879
    ret                                           ; $687A



; ================================================================================================================
; HotSpotFx_MoveColumn14
; Hot-spot effect helper (bank 3, docs §16.8, §16.28): Moves the 14 tiles of a column inside VRAM:
; HotSpot_MoveTileInVram(tile D -> tile E), then D += $10, E += $10, 14 times. Code read.
; -- cross-references, generated from the code --
; Called by: HotSpotFx_05_ColumnShear
; Calls: HotSpot_MoveTileInVram
; ================================================================================================================
; C: moves the 14 tiles of a column inside VRAM: HotSpot_MoveTileInVram(tile D -> tile E), then D += $10, E += $10, 14
; times. Code read
HotSpotFx_MoveColumn14::
    push de                                       ; $687B
    ld c, $0e                                     ; $687C

    ; One tile, then a row down on both sides.
jr_003_687e:
    push bc                                       ; $687E
    ld a, d                                       ; $687F
    ld c, e                                       ; $6880
    call HotSpot_MoveTileInVram                   ; $6881
    ld a, e                                       ; $6884
    add $10                                       ; $6885
    ld e, a                                       ; $6887
    ld a, d                                       ; $6888
    add $10                                       ; $6889
    ld d, a                                       ; $688B
    pop bc                                        ; $688C
    dec c                                         ; $688D
    jr nz, jr_003_687e                            ; $688E

    pop de                                        ; $6890
    ret                                           ; $6891



; ================================================================================================================
; HotSpotFx_CopyColumn14
; Hot-spot effect helper (bank 3, docs §16.8, §16.28): Copies the 14 tiles of column E from the work buffer to
; VRAM: HotSpot_CopyTile(E), E += $10, 14 times. Code read.
; -- cross-references, generated from the code --
; Called by: HotSpotFx_05_ColumnShear
; Calls: HotSpot_CopyTile
; ================================================================================================================
; C: copies the 14 tiles of column E from the work buffer to VRAM: HotSpot_CopyTile(E), E += $10, 14 times. Code read
HotSpotFx_CopyColumn14::
    push de                                       ; $6892
    ld c, $0e                                     ; $6893

    ; One tile, then a row down.
jr_003_6895:
    push bc                                       ; $6895
    ld a, e                                       ; $6896
    call HotSpot_CopyTile                         ; $6897
    ld a, e                                       ; $689A
    add $10                                       ; $689B
    ld e, a                                       ; $689D
    pop bc                                        ; $689E
    dec c                                         ; $689F
    jr nz, jr_003_6895                            ; $68A0

    pop de                                        ; $68A2
    ret                                           ; $68A3



; ================================================================================================================
; HotSpotFx_06_CentreWindow
; Effect 6: a clockwise spiral of new tiles out of tile $79 (row 7, column 9): left 3, up 1, right 4, down 2, left
; 5, ... until a step of 17 (b = $11), with `HotSpotFx_Delay` between tiles.
; -- cross-references, generated from the code --
; Calls: HotSpotFx_SpiralStepDown, HotSpotFx_SpiralStepLeft, HotSpotFx_SpiralStepRight, HotSpotFx_SpiralStepUp
; Listed in: HotSpot_EffectTbl
; ================================================================================================================
; C: rectangular window opens at the centre
HotSpotFx_06_CentreWindow::
    ; The start is the tile at row 7, column 9; B is the length of the horizontal runs, C of the vertical ones.
    ld e, $79                                     ; $68A4
    ld bc, $0301                                  ; $68A6

    ; Left, up, right; each run is one longer than the last of its kind.
jr_003_68a9:
    ld d, b                                       ; $68A9
    call HotSpotFx_SpiralStepLeft                 ; $68AA
    inc b                                         ; $68AD
    ld d, c                                       ; $68AE
    call HotSpotFx_SpiralStepUp                   ; $68AF
    inc c                                         ; $68B2
    ld d, b                                       ; $68B3
    call HotSpotFx_SpiralStepRight                ; $68B4

    ; A run of 17 has covered the picture.
    inc b                                         ; $68B7
    ld a, b                                       ; $68B8
    cp $11                                        ; $68B9
    ret z                                         ; $68BB

    ; Down, and round again.
    ld d, c                                       ; $68BC
    call HotSpotFx_SpiralStepDown                 ; $68BD
    inc c                                         ; $68C0
    jr jr_003_68a9                                ; $68C1


; ================================================================================================================
; HotSpotFx_SpiralStepLeft
; Hot-spot effect helper (bank 3, docs §16.8, §16.28): Copies D tiles walking left: HotSpot_CopyTile(E), delay, E
; -= 1 (tile index = row x 16 + column). The old name said Up; the four steps of HotSpotFx_06_CentreWindow (left,
; up, right, down with the lengths 3, 1, 4, 2, ...) draw a clockwise spiral out of tile $79. Code read.
; -- cross-references, generated from the code --
; Called by: HotSpotFx_06_CentreWindow
; Calls: HotSpot_CopyTile, HotSpotFx_Delay
; ================================================================================================================
; C: copies D tiles walking left: HotSpot_CopyTile(E), delay, E -= 1 (tile index = row x 16 + column). The old name
; said Up; the four steps of HotSpotFx_06_CentreWindow (left, up, right, down with the lengths 3, 1, 4, 2, ...) draw a
; clockwise spiral out of tile $79. Code read
HotSpotFx_SpiralStepLeft::
    ld a, e                                       ; $68C3
    call HotSpot_CopyTile                         ; $68C4
    call HotSpotFx_Delay                          ; $68C7
    dec e                                         ; $68CA
    dec d                                         ; $68CB
    jr nz, HotSpotFx_SpiralStepLeft               ; $68CC

    ret                                           ; $68CE



; ================================================================================================================
; HotSpotFx_SpiralStepRight
; Hot-spot effect helper (bank 3, docs §16.8, §16.28): Copies D tiles walking right: HotSpot_CopyTile(E), delay, E
; += 1. Code read.
; -- cross-references, generated from the code --
; Called by: HotSpotFx_06_CentreWindow
; Calls: HotSpot_CopyTile, HotSpotFx_Delay
; ================================================================================================================
; C: copies D tiles walking right: HotSpot_CopyTile(E), delay, E += 1. Code read
HotSpotFx_SpiralStepRight::
    ld a, e                                       ; $68CF
    call HotSpot_CopyTile                         ; $68D0
    call HotSpotFx_Delay                          ; $68D3
    inc e                                         ; $68D6
    dec d                                         ; $68D7
    jr nz, HotSpotFx_SpiralStepRight              ; $68D8

    ret                                           ; $68DA



; ================================================================================================================
; HotSpotFx_SpiralStepUp
; Hot-spot effect helper (bank 3, docs §16.8, §16.28): Copies D tiles walking up: HotSpot_CopyTile(E), delay, E -=
; $10 (one tile row up). The old name said Down. Code read.
; -- cross-references, generated from the code --
; Called by: HotSpotFx_06_CentreWindow
; Calls: HotSpot_CopyTile, HotSpotFx_Delay
; ================================================================================================================
; C: copies D tiles walking up: HotSpot_CopyTile(E), delay, E -= $10 (one tile row up). The old name said Down. Code
; read
HotSpotFx_SpiralStepUp::
    ld a, e                                       ; $68DB
    call HotSpot_CopyTile                         ; $68DC
    call HotSpotFx_Delay                          ; $68DF
    ld a, e                                       ; $68E2
    sub $10                                       ; $68E3
    ld e, a                                       ; $68E5
    dec d                                         ; $68E6
    jr nz, HotSpotFx_SpiralStepUp                 ; $68E7

    ret                                           ; $68E9



; ================================================================================================================
; HotSpotFx_SpiralStepDown
; Hot-spot effect helper (bank 3, docs §16.8, §16.28): Copies D tiles walking down: HotSpot_CopyTile(E), delay, E
; += $10 (one tile row down). The old name said Left. Code read.
; -- cross-references, generated from the code --
; Called by: HotSpotFx_06_CentreWindow
; Calls: HotSpot_CopyTile, HotSpotFx_Delay
; ================================================================================================================
; C: copies D tiles walking down: HotSpot_CopyTile(E), delay, E += $10 (one tile row down). The old name said Left.
; Code read
HotSpotFx_SpiralStepDown::
    ld a, e                                       ; $68EA
    call HotSpot_CopyTile                         ; $68EB
    call HotSpotFx_Delay                          ; $68EE
    ld a, e                                       ; $68F1
    add $10                                       ; $68F2
    ld e, a                                       ; $68F4
    dec d                                         ; $68F5
    jr nz, HotSpotFx_SpiralStepDown               ; $68F6

    ret                                           ; $68F8



; ================================================================================================================
; HotSpotFx_Delay
; Hot-spot effect helper (bank 3, docs §16.8, §16.28): Busy wait: 255 passes of dec b / jr nz (about 1,000 cycles)
; between two tiles of the spiral. Code read.
; -- cross-references, generated from the code --
; Called by: HotSpotFx_SpiralStepDown, HotSpotFx_SpiralStepLeft, HotSpotFx_SpiralStepRight, HotSpotFx_SpiralStepUp
; ================================================================================================================
; C: busy wait: 255 passes of dec b / jr nz (about 1,000 cycles) between two tiles of the spiral. Code read
HotSpotFx_Delay::
    push bc                                       ; $68F9
    ld b, $ff                                     ; $68FA

jr_003_68fc:
    dec b                                         ; $68FC
    jr nz, jr_003_68fc                            ; $68FD

    pop bc                                        ; $68FF
    ret                                           ; $6900



; ================================================================================================================
; HotSpotFx_07_Wave
; Effect 7 (the editor's picker cannot reach it: it offers OFF and 0-6, docs §16.8): from LY $48, two bands of 16
; lines move apart two lines a frame for 36 frames, each displaced by `HotSpotFx_WaveTbl` through SCY written in
; HBlank on every line; then the new photo is copied.
; -- cross-references, generated from the code --
; Calls: HotSpotFx_Delay2, Vram_CopyFromBank
; Takes the address of: wPhotoImage
; Listed in: HotSpot_EffectTbl
; ================================================================================================================
; C: sinusoidal row displacement (S shape icon)
HotSpotFx_07_Wave::
    ; Both bands start at line $48; each frame waits for line 0.
    ld bc, $4848                                  ; $6901

jr_003_6904:
    ldh a, [rLY]                                  ; $6904
    and a                                         ; $6906
    jr nz, jr_003_6904                            ; $6907

jr_003_6909:
    ld hl, HotSpotFx_WaveTbl                      ; $6909

    ; Inside a band (16 lines from B or from C) the next wave value, elsewhere 0.
jr_003_690c:
    ldh a, [rLY]                                  ; $690C
    cp b                                          ; $690E
    jr c, jr_003_6926                             ; $690F

    sub b                                         ; $6911
    cp $10                                        ; $6912
    jr nc, jr_003_6919                            ; $6914

    ld a, [hl+]                                   ; $6916
    jr jr_003_6927                                ; $6917

jr_003_6919:
    ldh a, [rLY]                                  ; $6919
    cp c                                          ; $691B
    jr c, jr_003_6926                             ; $691C

    sub c                                         ; $691E
    cp $10                                        ; $691F
    jr nc, jr_003_6926                            ; $6921

    ld a, [hl+]                                   ; $6923
    jr jr_003_6927                                ; $6924

jr_003_6926:
    xor a                                         ; $6926

jr_003_6927:
    ld d, a                                       ; $6927

jr_003_6928:
    ldh a, [rSTAT]                                ; $6928
    and $03                                       ; $692A
    jr nz, jr_003_6928                            ; $692C

    ld a, d                                       ; $692E

    ; Written to SCY in this line's HBlank.
    ldh [rSCY], a                                 ; $692F
    call HotSpotFx_Delay2                         ; $6931
    ldh a, [rLY]                                  ; $6934
    cp $8f                                        ; $6936
    jr c, jr_003_690c                             ; $6938

    ; After the frame the bands move apart by 2 lines; 36 frames.
    inc c                                         ; $693A
    inc c                                         ; $693B
    dec b                                         ; $693C
    dec b                                         ; $693D
    jr nz, jr_003_6909                            ; $693E

    ld a, $00                                     ; $6940

    ; Then the new photo to VRAM.
    ld hl, wPhotoImage                            ; $6942
    ld de, $9000                                  ; $6945
    ld bc, $0800                                  ; $6948
    call Vram_CopyFromBank                        ; $694B
    ld a, $00                                     ; $694E
    ld hl, wPhotoImage + $800                     ; $6950
    ld de, $8800                                  ; $6953
    ld bc, $0600                                  ; $6956
    call Vram_CopyFromBank                        ; $6959
    ret                                           ; $695C



; ================================================================================================================
; HotSpotFx_WaveTbl
; -- cross-references, generated from the code --
; Data: 32 bytes
; Shown on: mode $0C state $04 (Photo grid then the photo with the pointer hand - activate)
; Address taken by: HotSpotFx_07_Wave
; ================================================================================================================
; C: SCY offsets of HotSpotFx_07_Wave: 1,2,3,4,5,6,7,7,7,7,6,5,4,3,2,1 twice (read with ld a,[hl+] on the 16-line
; bands at LY = B and C). Code read
HotSpotFx_WaveTbl::
    db $01, $02, $03, $04, $05, $06, $07, $07, $07, $07, $06, $05, $04, $03, $02, $01
    db $01, $02, $03, $04, $05, $06, $07, $07, $07, $07, $06, $05, $04, $03, $02, $01


; ================================================================================================================
; HotSpotFx_Delay2
; Hot-spot effect helper (bank 3, docs §16.8, §16.28): Busy wait of 4 passes (dec a / jr nz) between two scanlines
; of the wave. Code read.
; -- cross-references, generated from the code --
; Called by: HotSpotFx_07_Wave
; ================================================================================================================
; C: busy wait of 4 passes (dec a / jr nz) between two scanlines of the wave. Code read
HotSpotFx_Delay2::
    ld a, $04                                     ; $697D

jr_003_697f:
    dec a                                         ; $697F
    jr nz, jr_003_697f                            ; $6980

    ret                                           ; $6982



; ================================================================================================================
; HotSpotFx_08_to_0F_PageFlip
; Effects 8-15 (not offered by the picker): `HotSpotFx_PageFlipRamp`, then the new photo is copied.
; -- cross-references, generated from the code --
; Calls: HotSpotFx_PageFlipRamp, Vram_CopyFromBank
; Takes the address of: wPhotoImage
; Listed in: HotSpot_EffectTbl
; ================================================================================================================
; C: quick page flip used by the eight unused values
HotSpotFx_08_to_0F_PageFlip::
    call HotSpotFx_PageFlipRamp                   ; $6983
    ld a, $00                                     ; $6986
    ld hl, wPhotoImage                            ; $6988
    ld de, $9000                                  ; $698B
    ld bc, $0800                                  ; $698E
    call Vram_CopyFromBank                        ; $6991
    ld a, $00                                     ; $6994
    ld hl, wPhotoImage + $800                     ; $6996
    ld de, $8800                                  ; $6999
    ld bc, $0600                                  ; $699C
    call Vram_CopyFromBank                        ; $699F
    ret                                           ; $69A2



; ================================================================================================================
; HotSpotFx_PageFlipRamp
; Hot-spot effect helper (bank 3, docs §16.8, §16.28): Raster effect of HotSpotFx_08_to_0F_PageFlip: for c = 1..7,
; on every scanline LY from $0F to $7E, SCY = b - LY with b += 1 every c scanlines, SCY back to 0 afterwards. Code
; read.
; -- cross-references, generated from the code --
; Called by: HotSpotFx_08_to_0F_PageFlip
; Calls: HotSpotFx_Delay3
; ================================================================================================================
; C: raster effect of HotSpotFx_08_to_0F_PageFlip: for c = 1..7, on every scanline LY from $0F to $7E, SCY = b - LY
; with b += 1 every c scanlines, SCY back to 0 afterwards. Code read
HotSpotFx_PageFlipRamp::
    ; Seven passes, c = 1 to 7.
    ld c, $01                                     ; $69A3
    ld b, $00                                     ; $69A5
    ld hl, Unused_HotSpotFx_PageFlipTbl           ; $69A7

jr_003_69aa:
    ldh a, [rLY]                                  ; $69AA

    ; Wait for a line between $0F and $7E.
    cp $0f                                        ; $69AC
    jr c, jr_003_69aa                             ; $69AE

    cp $7f                                        ; $69B0
    jr nc, jr_003_69aa                            ; $69B2

    ld e, c                                       ; $69B4
    push bc                                       ; $69B5

    ; B goes up by 1 every c lines; SCY = B - LY in each HBlank.
jr_003_69b6:
    dec e                                         ; $69B6
    jr nz, jr_003_69bb                            ; $69B7

    ld e, c                                       ; $69B9
    inc b                                         ; $69BA

jr_003_69bb:
    ldh a, [rLY]                                  ; $69BB
    cpl                                           ; $69BD
    inc a                                         ; $69BE
    add b                                         ; $69BF
    ld d, a                                       ; $69C0

jr_003_69c1:
    ldh a, [rSTAT]                                ; $69C1
    and $03                                       ; $69C3
    jr nz, jr_003_69c1                            ; $69C5

    ld a, d                                       ; $69C7
    ldh [rSCY], a                                 ; $69C8
    call HotSpotFx_Delay3                         ; $69CA
    ldh a, [rLY]                                  ; $69CD
    cp $7f                                        ; $69CF
    jr c, jr_003_69b6                             ; $69D1

    call HotSpotFx_Delay3                         ; $69D3

jr_003_69d6:
    ldh a, [rSTAT]                                ; $69D6
    and $03                                       ; $69D8
    jr nz, jr_003_69d6                            ; $69DA

    ; At line $7F SCY back to 0; the next c.
    xor a                                         ; $69DC
    ldh [rSCY], a                                 ; $69DD
    pop bc                                        ; $69DF
    inc c                                         ; $69E0
    ld a, c                                       ; $69E1
    cp $08                                        ; $69E2
    jr nz, jr_003_69aa                            ; $69E4

    ret                                           ; $69E6



; ================================================================================================================
; Unused_HotSpotFx_PageFlipTbl
; -- cross-references, generated from the code --
; Data: 8 bytes
; Address taken by: HotSpotFx_PageFlipRamp
; ================================================================================================================
; C: 8 zero bytes that nothing reads: HotSpotFx_PageFlipRamp loads HL with this address (03:69A7) and never uses HL
; again (its loop uses B, C, D, E only), and no other instruction of the ROM holds the address $69E7. Code read
Unused_HotSpotFx_PageFlipTbl::
    db $00, $00, $00, $00, $00, $00, $00, $00


; ================================================================================================================
; HotSpotFx_Delay3
; Hot-spot effect helper (bank 3, docs §16.8, §16.28): Busy wait of 4 passes (dec a / jr nz), the same code as
; HotSpotFx_Delay2, between two scanlines of the page flip. Code read.
; -- cross-references, generated from the code --
; Called by: HotSpotFx_PageFlipRamp
; ================================================================================================================
; C: busy wait of 4 passes (dec a / jr nz), the same code as HotSpotFx_Delay2, between two scanlines of the page flip.
; Code read
HotSpotFx_Delay3::
    ld a, $04                                     ; $69EF

jr_003_69f1:
    dec a                                         ; $69F1
    jr nz, jr_003_69f1                            ; $69F2

    ret                                           ; $69F4



; ================================================================================================================
; Mode1A_HotSpotEditor
; Mode $1A, the hot-spot editor (SPECIAL > HOT SPOT EDIT): pick a photo, then up to five hot spots, each a cell
; (15 x 13) with a sound (OFF, 32 sound effects, 32 songs), a transition effect (OFF, 0-6) and a JUMP photo (OFF
; or one of the album). The pointer is on the photo or, below its last row, on the row of the five slot icons. B
; leaves, through the save dialog when something changed (docs §16.8). Dispatches on `wState`.
; -- cross-references, generated from the code --
; Reads: wState
; Listed in: Mode_Table
; ================================================================================================================
; C: select photo / edit the five hot spots
Mode1A_HotSpotEditor::
    ld a, [wState]                                ; $69F5
    rst Rst18_JumpTable                           ; $69F8


; ================================================================================================================
; Mode1A_StateTable
; -- cross-references, generated from the code --
; Data: 32 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: 16 states, rst $18 table of mode $1A
Mode1A_StateTable::
    dw Mode1A_State00_Init
    dw Mode1A_State01_FarPhotoPicker
    dw Mode1A_State02_Setup
    dw Mode1A_State03_Browse
    dw Mode1A_State04_PlaceOrDelete
    dw Mode1A_State05_PickSound
    dw Mode1A_State06_PickEffect
    dw Mode1A_State07_PickJump
    dw Mode1A_State08_PickConfirm
    dw Mode1A_State09_ChangeOrDeleteDialog
    dw Mode1A_State0A_DeleteDialog
    dw Mode1A_State0B_Unused
    dw Mode1A_State0C_Exit
    dw Mode1A_State0D_SavePrepare
    dw Mode1A_State0E_FarSaveRoutine
    dw Mode1A_State0F_SaveResult


; ================================================================================================================
; Mode1A_State00_Init
; Hot-spot editor state 0: the message strip and icon of the photo picker.
; -- cross-references, generated from the code --
; Writes: wIconSel, wMsgStripSel, wStockNavAllowed, wSubstate
; Listed in: Mode1A_StateTable
; ================================================================================================================
; C: selects the message strip / icon of the picker
Mode1A_State00_Init::
    ld a, $00                                     ; $6A19
    ld [wMsgStripSel], a                          ; $6A1B
    ld a, $06                                     ; $6A1E
    ld [wIconSel], a                              ; $6A20
    xor a                                         ; $6A23
    ld [wSubstate], a                             ; $6A24
    ld [wStockNavAllowed], a                      ; $6A27
    next_state                                    ; $6A2A
    ret                                           ; $6A2E



; ================================================================================================================
; Mode1A_State01_FarPhotoPicker
; Hot-spot editor state 1: the photo grid (far call to bank 4).
; -- cross-references, generated from the code --
; Calls: PhotoPicker_Far
; Writes: hFarcallAArg
; Listed in: Mode1A_StateTable
; ================================================================================================================
; C: far call 04:4000 (photo grid)
Mode1A_State01_FarPhotoPicker::
    ldh [hFarcallAArg], a                         ; $6A2F
    farcall PhotoPicker_Far                       ; $6A31
    ret                                           ; $6A39



; ================================================================================================================
; Mode1A_State02_Setup
; Hot-spot editor state 2, after the grid: B there goes back to the SPECIAL menu (mode $03). A: the editor screen
; (the window at WY $94 for the pickers and dialogs, a STAT split at line $54, handler 1), the pointer on the slot
; row (slot 0), the photo in VRAM and its hot spots in `wHotspotBlock`; `wDirtyFlag` cleared; music off, fade in.
; -- cross-references, generated from the code --
; Calls: HotSpotEd_ClearAnim, Mem_CopyFromBank, Pal_FadeIn, Photo_LoadHotspotsTranslated_Far, Photo_LoadToVram_Far
; Reads: wAbResult, wCopyPhotoIdxE, wPhotoIndex
; Writes: hFarcallAArg, hLcdcShadow, hLycShadowSplit1, hScxShadow, hScyShadow, hSplit1Latch, hStatHandlerIndex,
;     hWxShadow (+ 9 more)
; Takes the address of: hStatShadow
; Listed in: Mode1A_StateTable
; ================================================================================================================
; C: B returns to the special menu (mode 03); A builds the editor screen (cursor
Mode1A_State02_Setup::
    ; B in the grid: back to the SPECIAL menu.
    ld a, [wAbResult]                             ; $6A3A
    bit 0, a                                      ; $6A3D
    jr nz, jr_003_6a4c                            ; $6A3F

    ld a, MODE_SPECIAL_MENU                       ; $6A41
    ld [wMode], a                                 ; $6A43
    set_state STATE_03_INIT                       ; $6A46
    ret                                           ; $6A4B


    ; The screen: palettes, scroll, the window at (7, $94); the pointer on slot 0, no hot spot selected.
jr_003_6a4c:
    ld a, LCDCF_WIN9C00 | LCDCF_WINON | LCDCF_OBJON | LCDCF_BGON ; $6A4C
    ldh [hLcdcShadow], a                          ; $6A4E
    ld a, DMGPAL_0123_NORMAL                      ; $6A50
    ld [wPaletteTarget], a                        ; $6A52
    ld [wPaletteTarget + $1], a                   ; $6A55
    ld a, $d2                                     ; $6A58
    ld [wPaletteTarget + $2], a                   ; $6A5A
    ld a, $10                                     ; $6A5D
    ldh [hScxShadow], a                           ; $6A5F
    ldh [hScyShadow], a                           ; $6A61
    ld a, $07                                     ; $6A63
    ldh [hWxShadow], a                            ; $6A65
    ld a, $94                                     ; $6A67
    ldh [hWyShadow], a                            ; $6A69
    ld a, $02                                     ; $6A6B
    ld [wHsCursorX], a                            ; $6A6D
    ld a, $0c                                     ; $6A70
    ld [wHsCursorY], a                            ; $6A72
    ld a, $01                                     ; $6A75
    ld [wHsCursorMode], a                         ; $6A77
    call HotSpotEd_ClearAnim                      ; $6A7A
    ld a, $ff                                     ; $6A7D
    ld [wHsSelected], a                           ; $6A7F

    ; The editor's tiles and map.
    farcopy Mem_CopyFromBank, Gfx_1C_4F60_Mode1A_State02_Setup, $8900, $01c0 ; $6A82
    farcopy Mem_CopyFromBank, Gfx_1C_53A0_Mode1A_State02_Setup, $8580, $0280 ; $6A90
    farcopy Mem_CopyFromBank, Gfx_1C_5B80_Mode09_State02_PhotoArrows, $8680, $0040 ; $6A9E
    farcopy Mem_CopyFromBank, Gfx_1C_5C80_Mode09_State02_PhotoArrows, $8780, $0040 ; $6AAC
    farcopy Mem_CopyFromBank, Gfx_22_6AA0_Mode1A_State02_Setup, $8ff0, $0010 ; $6ABA
    farcopy Mem_CopyFromBank, Map_24_6620_Mode1A_State02_Setup, $9800, $02c0 ; $6AC8

    ; The photo in VRAM, the changes cleared, its hot spots read.
    ld a, [wPhotoIndex]                           ; $6AD6
    ld [wCopyPhotoIdxE], a                        ; $6AD9
    ldh [hFarcallAArg], a                         ; $6ADC
    farcall Photo_LoadToVram_Far                  ; $6ADE
    xor a                                         ; $6AE6
    ld [wDirtyFlag], a                            ; $6AE7
    ld a, [wCopyPhotoIdxE]                        ; $6AEA
    ldh [hFarcallAArg], a                         ; $6AED
    farcall Photo_LoadHotspotsTranslated_Far      ; $6AEF

    ; The split at line $54, screen on, music off, fade in.
    ld a, $54                                     ; $6AF7
    ldh [hLycShadowSplit1], a                     ; $6AF9
    ldh [hSplit1Latch], a                         ; $6AFB
    ld hl, hStatShadow                            ; $6AFD
    set 6, [hl]                                   ; $6B00
    ld hl, rIE                                    ; $6B02
    set 1, [hl]                                   ; $6B05
    ld a, $01                                     ; $6B07
    ldh [hStatHandlerIndex], a                    ; $6B09
    screen_on                                     ; $6B0B
    play_music MUSIC_STOP                         ; $6B14
    call Pal_FadeIn                               ; $6B1B
    next_state                                    ; $6B1E
    ret                                           ; $6B22



; ================================================================================================================
; Mode1A_State03_Browse
; Hot-spot editor state 3. On the photo (`wHsCursorMode` = 0): the spot under the pointer is selected; A on it
; opens the EDIT / DELETE dialog (state 9); the D-pad moves the pointer, Down past the last row goes to the slot
; row. On the slot row: Left / Right pick a slot, Up goes back to the photo; A on a used slot opens the same
; dialog, on a free one makes a new spot (state 4). B: the save dialog (state $0D) if something changed, else the
; exit (state $0C).
; -- cross-references, generated from the code --
; Calls: HotSpot_FindUnderPointer, HotSpotEd_DialogSlideIn, HotSpotEd_DrawPointer, HotSpotEd_DrawSlotPointer,
;     HotSpotEd_DrawSlots, HotSpotEd_LoadSpotFields, HotSpotEd_NewSpot, HotSpotEd_PointerMove (+ 3 more)
; Reads: hKeysNew, wDirtyFlag, wHsCursorMode, wHsSelected
; Writes: wDialogChoice, wHsSelected
; Takes the address of: wHotspotBlock
; Listed in: Mode1A_StateTable
; ================================================================================================================
; C: pointer / hot-spot slot selection; A edits or places a spot
Mode1A_State03_Browse::
    ld a, [wHsCursorMode]                         ; $6B23
    and a                                         ; $6B26
    jr nz, jr_003_6b48                            ; $6B27

    call HotSpot_FindUnderPointer                 ; $6B29
    ld a, $ff                                     ; $6B2C
    jr nc, jr_003_6b31                            ; $6B2E

    ld a, c                                       ; $6B30

jr_003_6b31:
    ld [wHsSelected], a                           ; $6B31
    call HotSpotEd_DrawPointer                    ; $6B34
    call HotSpotEd_DrawSlots                      ; $6B37
    ldh a, [hKeysNew]                             ; $6B3A
    bit PADB_A, a                                 ; $6B3C
    jr nz, jr_003_6b79                            ; $6B3E

    bit PADB_B, a                                 ; $6B40
    jr nz, jr_003_6baf                            ; $6B42

    call HotSpotEd_PointerMove                    ; $6B44
    ret                                           ; $6B47


    ; The slot row.
jr_003_6b48:
    call HotSpotEd_DrawSlotPointer                ; $6B48
    call HotSpotEd_DrawSlots                      ; $6B4B
    ldh a, [hKeysNew]                             ; $6B4E
    bit PADB_A, a                                 ; $6B50
    jr z, jr_003_6b71                             ; $6B52

    play_sfx1 SFX1_KEY_A                          ; $6B54
    ld a, [wHsSelected]                           ; $6B5B
    ld c, a                                       ; $6B5E
    ld b, $00                                     ; $6B5F
    ld hl, wHotspotBlock                          ; $6B61
    add hl, bc                                    ; $6B64
    bit 0, [hl]                                   ; $6B65
    jr nz, jr_003_6b79                            ; $6B67

    call HotSpotEd_NewSpot                        ; $6B69
    next_state                                    ; $6B6C
    ret                                           ; $6B70


jr_003_6b71:
    bit 1, a                                      ; $6B71
    jr nz, jr_003_6baf                            ; $6B73

    call HotSpotEd_SlotMove                       ; $6B75
    ret                                           ; $6B78


    ; A on a spot: the window gets the EDIT / DELETE dialog (choice 0, EDIT) and slides up.
jr_003_6b79:
    ld a, [wHsSelected]                           ; $6B79
    cp $05                                        ; $6B7C
    ret nc                                        ; $6B7E

    call Oam_ClearShadow                          ; $6B7F
    rst Rst08_WaitVBlank                          ; $6B82
    farcopy Vram_CopyFromBank, Gfx_26_4880_Mode1A_State03_Browse, $8b00, $0400 ; $6B83
    farcopy Vram_CopyFromBank, Map_27_7750_Mode1A_State03_Browse, $9c00, $0120 ; $6B91
    call HotSpotEd_LoadSpotFields                 ; $6B9F
    xor a                                         ; $6BA2
    ld [wDialogChoice], a                         ; $6BA3
    call HotSpotEd_DialogSlideIn                  ; $6BA6
    set_state STATE_1A_CHANGE_OR_DELETE_DIALOG    ; $6BA9
    ret                                           ; $6BAE


    ; B: leave, through the save dialog if the spots changed.
jr_003_6baf:
    ld a, [wDirtyFlag]                            ; $6BAF
    and a                                         ; $6BB2
    jr z, jr_003_6bbb                             ; $6BB3

    set_state STATE_1A_SAVE_PREPARE               ; $6BB5
    ret                                           ; $6BBA


jr_003_6bbb:
    set_state STATE_1A_EXIT                       ; $6BBB
    ret                                           ; $6BC0



; ================================================================================================================
; HotSpotEd_NewSpot
; Makes hot spot `wHsSelected` a new one: in use, at cell (7, 6), sound, effect and jump OFF ($FF, also in the
; edit copies), its slot animation reset; sets `wDirtyFlag` and `wHsIsNew`.
; -- cross-references, generated from the code --
; Called by: Mode1A_State03_Browse
; Reads: wHsSelected
; Writes: wDirtyFlag, wHsEditEffect, wHsEditJump, wHsEditSound, wHsIsNew
; Takes the address of: wHotspotBlock, wSpriteAnimFrame, wSpriteAnimTick
; ================================================================================================================
; C: initialises a new hot spot in the block (position 7
HotSpotEd_NewSpot::
    ; The start cell, near the middle of the photo.
    ld a, [wHsSelected]                           ; $6BC1
    ld c, a                                       ; $6BC4
    ld b, $00                                     ; $6BC5
    ld hl, wHotspotBlock + $5                     ; $6BC7
    add hl, bc                                    ; $6BCA
    ld a, $07                                     ; $6BCB
    ld [hl], a                                    ; $6BCD
    ld hl, wHotspotBlock + $a                     ; $6BCE

    ; The spot is in use.
    add hl, bc                                    ; $6BD1
    ld a, $06                                     ; $6BD2
    ld [hl], a                                    ; $6BD4
    ld hl, wHotspotBlock                          ; $6BD5
    add hl, bc                                    ; $6BD8
    ld a, $01                                     ; $6BD9
    ld [hl], a                                    ; $6BDB
    ld a, $ff                                     ; $6BDC

    ; Sound, effect and jump off, in the record and in the picker's copies.
    ld hl, wHotspotBlock + $f                     ; $6BDE
    add hl, bc                                    ; $6BE1
    ld [hl], a                                    ; $6BE2
    ld [wHsEditSound], a                          ; $6BE3
    ld hl, wHotspotBlock + $14                    ; $6BE6
    add hl, bc                                    ; $6BE9
    ld [hl], a                                    ; $6BEA
    ld [wHsEditEffect], a                         ; $6BEB
    ld hl, wHotspotBlock + $19                    ; $6BEE
    add hl, bc                                    ; $6BF1
    ld [hl], a                                    ; $6BF2
    ld [wHsEditJump], a                           ; $6BF3
    xor a                                         ; $6BF6
    ld hl, wSpriteAnimFrame + $1                  ; $6BF7
    add hl, bc                                    ; $6BFA
    ld [hl], a                                    ; $6BFB

    ; Its flag starts its animation; the change is noted, and B will still remove it.
    ld hl, wSpriteAnimTick + $1                   ; $6BFC
    add hl, bc                                    ; $6BFF
    ld [hl], a                                    ; $6C00
    ld a, $01                                     ; $6C01
    ld [wDirtyFlag], a                            ; $6C03
    ld [wHsIsNew], a                              ; $6C06
    ret                                           ; $6C09



; ================================================================================================================
; HotSpotEd_LoadSpotFields
; Copies the sound, effect and jump of hot spot `wHsSelected` to `wHsEditSound` / `wHsEditEffect` / `wHsEditJump`,
; and clears `wHsIsNew`.
; -- cross-references, generated from the code --
; Called by: Mode1A_State03_Browse
; Reads: wHsSelected
; Writes: wHsEditEffect, wHsEditJump, wHsEditSound, wHsIsNew
; Takes the address of: wHotspotBlock
; ================================================================================================================
; C: copies sound / effect / jump of the selected spot to the edit variables
HotSpotEd_LoadSpotFields::
    ; The three fields are 5-byte arrays, one byte per spot.
    ld a, [wHsSelected]                           ; $6C0A
    ld c, a                                       ; $6C0D
    ld b, $00                                     ; $6C0E
    ld hl, wHotspotBlock + $f                     ; $6C10
    add hl, bc                                    ; $6C13
    ld a, [hl]                                    ; $6C14
    ld [wHsEditSound], a                          ; $6C15
    ld hl, wHotspotBlock + $14                    ; $6C18
    add hl, bc                                    ; $6C1B
    ld a, [hl]                                    ; $6C1C
    ld [wHsEditEffect], a                         ; $6C1D
    ld hl, wHotspotBlock + $19                    ; $6C20
    add hl, bc                                    ; $6C23
    ld a, [hl]                                    ; $6C24
    ld [wHsEditJump], a                           ; $6C25
    xor a                                         ; $6C28

    ; An existing spot: B will not remove it.
    ld [wHsIsNew], a                              ; $6C29
    ret                                           ; $6C2C



; ================================================================================================================
; Mode1A_State04_PlaceOrDelete
; Hot-spot editor state 4, a new spot: the D-pad moves it (`HotSpotEd_MoveSpot`); A loads the picker window and
; slides it up (state 5, the sound); B removes the new spot (slot free again) and goes back to state 3.
; -- cross-references, generated from the code --
; Calls: HotSpotEd_DrawSlots, HotSpotEd_MoveSpot, HotSpotEd_PickerSlideIn, Oam_ClearShadow, Vram_CopyFromBank
; Reads: hKeysNew, wHsSelected
; Takes the address of: wHotspotBlock, wSpriteAnimFrame, wState
; Listed in: Mode1A_StateTable
; ================================================================================================================
; C: A opens the sound picker; BGB watchpoint pass: ran only in mode 1A and state 04 (6412 hits in 16 runs: 1A:04
; x6412; roms/jp_rev_a/experiments/mode_state_wp/)
Mode1A_State04_PlaceOrDelete::
    call HotSpotEd_MoveSpot                       ; $6C2D
    call HotSpotEd_DrawSlots                      ; $6C30
    ldh a, [hKeysNew]                             ; $6C33
    bit PADB_A, a                                 ; $6C35
    jr z, jr_003_6c7d                             ; $6C37

    ; A: the picker's tiles and map, and the window slides up.
    call Oam_ClearShadow                          ; $6C39
    rst Rst08_WaitVBlank                          ; $6C3C
    farcopy Vram_CopyFromBank, Gfx_1C_5D60_Mode1A_State04_PlaceOrDelete, $8c30, $00c0 ; $6C3D
    farcopy Vram_CopyFromBank, Gfx_1C_5E20_Mode1A_State04_PlaceOrDelete, $8da0, $0040 ; $6C4B
    farcopy Vram_CopyFromBank, Gfx_1C_51A0_Mode1A_State04_PlaceOrDelete, $8de0, $0200 ; $6C59
    farcopy Vram_CopyFromBank, Map_0E_7F00_Mode1A_State04_PlaceOrDelete, $9c00, $0120 ; $6C67
    call HotSpotEd_PickerSlideIn                  ; $6C75
    next_state                                    ; $6C78
    ret                                           ; $6C7C


    ; B: the new spot is dropped, back to the state before.
jr_003_6c7d:
    bit 1, a                                      ; $6C7D
    ret z                                         ; $6C7F

    ld a, [wHsSelected]                           ; $6C80
    ld c, a                                       ; $6C83
    ld b, $00                                     ; $6C84
    xor a                                         ; $6C86
    ld hl, wHotspotBlock                          ; $6C87
    add hl, bc                                    ; $6C8A
    ld [hl], a                                    ; $6C8B
    ld hl, wSpriteAnimFrame + $1                  ; $6C8C
    add hl, bc                                    ; $6C8F
    ld [hl], a                                    ; $6C90
    ld hl, wState                                 ; $6C91
    dec [hl]                                      ; $6C94
    ret                                           ; $6C95



; ================================================================================================================
; Mode1A_State05_PickSound
; Hot-spot editor state 5, the picker on SOUND: Up / Down scroll the value (OFF, $00-$1F sound effects, $20-$3F
; songs, wrapping; each new value is previewed); A or Right: on to EFFECT. B: the edit copies are stored back to
; the spot and the picker slides out, to state 4 for a new spot or state 3; the preview keeps playing, so a song
; can go on (docs §16.29 C16).
; -- cross-references, generated from the code --
; Calls: HotSpotEd_DrawArrows, HotSpotEd_DrawButtonIcon, HotSpotEd_DrawEffectIcon, HotSpotEd_DrawJumpIcon,
;     HotSpotEd_DrawSoundIcon, HotSpotEd_PickerScroll, HotSpotEd_PickerSlideOut, HotSpotEd_ShowSound (+ 1 more)
; Reads: hKeysNew, wHsSelected, wPickerScrollPhase
; Takes the address of: wHotspotBlock
; Listed in: Mode1A_StateTable
; ================================================================================================================
; C: picks the sound of the hot spot
Mode1A_State05_PickSound::
    ; The spot's sound, scrolled among $40 values; each new one is shown and played.
    ld a, [wHsSelected]                           ; $6C96
    ld c, a                                       ; $6C99
    ld b, $00                                     ; $6C9A
    ld hl, wHotspotBlock + $f                     ; $6C9C
    add hl, bc                                    ; $6C9F
    ld d, $40                                     ; $6CA0
    call HotSpotEd_PickerScroll                   ; $6CA2
    call nz, HotSpotEd_ShowSound                  ; $6CA5

    ; The picker's sprites; keys wait for the scroll to end.
    ld bc, $1f78                                  ; $6CA8
    call HotSpotEd_DrawArrows                     ; $6CAB
    call HotSpotEd_DrawSoundIcon                  ; $6CAE
    call HotSpotEd_DrawEffectIcon                 ; $6CB1
    call HotSpotEd_DrawJumpIcon                   ; $6CB4
    call HotSpotEd_DrawButtonIcon                 ; $6CB7
    ld a, [wPickerScrollPhase]                    ; $6CBA
    and a                                         ; $6CBD
    ret nz                                        ; $6CBE

    ; A or Right: on to the effect.
    ldh a, [hKeysNew]                             ; $6CBF
    and PADF_A | PADF_RIGHT                       ; $6CC1
    jr z, jr_003_6cd1                             ; $6CC3

    play_sfx1 SFX1_KEY_LEFT_RIGHT                 ; $6CC5
    next_state                                    ; $6CCC
    ret                                           ; $6CD0


    ; B: the fields are stored.
jr_003_6cd1:
    ldh a, [hKeysNew]                             ; $6CD1
    bit PADB_B, a                                 ; $6CD3
    ret z                                         ; $6CD5

    ; A new spot goes back to being placed,
    call HotSpotEd_StoreSpotFields                ; $6CD6
    jr z, jr_003_6ce2                             ; $6CD9

    set_state STATE_1A_PLACE_OR_DELETE            ; $6CDB
    jr jr_003_6ce7                                ; $6CE0

    ; an old one to browsing.
jr_003_6ce2:
    set_state STATE_1A_BROWSE                     ; $6CE2

jr_003_6ce7:
    call HotSpotEd_PickerSlideOut                 ; $6CE7
    ret                                           ; $6CEA



; ================================================================================================================
; HotSpotEd_StoreSpotFields
; Copies `wHsEditSound` / `wHsEditEffect` / `wHsEditJump` back to hot spot `wHsSelected`; returns NZ when the spot
; is new (`wHsIsNew`).
; -- cross-references, generated from the code --
; Called by: Mode1A_State05_PickSound
; Reads: wHsEditEffect, wHsEditJump, wHsEditSound, wHsIsNew, wHsSelected
; Takes the address of: wHotspotBlock
; ================================================================================================================
; C: copies the edit variables back to the block; Z if the spot is not new
HotSpotEd_StoreSpotFields::
    ; The three fields, one array each.
    ld a, [wHsSelected]                           ; $6CEB
    ld c, a                                       ; $6CEE
    ld b, $00                                     ; $6CEF
    ld hl, wHotspotBlock + $f                     ; $6CF1
    add hl, bc                                    ; $6CF4
    ld a, [wHsEditSound]                          ; $6CF5
    ld [hl], a                                    ; $6CF8
    ld hl, wHotspotBlock + $14                    ; $6CF9
    add hl, bc                                    ; $6CFC
    ld a, [wHsEditEffect]                         ; $6CFD
    ld [hl], a                                    ; $6D00
    ld hl, wHotspotBlock + $19                    ; $6D01
    add hl, bc                                    ; $6D04
    ld a, [wHsEditJump]                           ; $6D05
    ld [hl], a                                    ; $6D08
    ld a, [wHsIsNew]                              ; $6D09

    ; NZ for a new spot.
    and a                                         ; $6D0C
    ret                                           ; $6D0D



; ================================================================================================================
; Mode1A_State06_PickEffect
; Hot-spot editor state 6, the picker on EFFECT: Up / Down scroll OFF and 0-6 (limit 7: effect 7, the wave, and
; 8-15 cannot be picked, docs §16.8), with the effect's number and icon; A or Right: on to JUMP; B or Left: back
; to SOUND.
; -- cross-references, generated from the code --
; Calls: HotSpotEd_DrawArrows, HotSpotEd_DrawButtonIcon, HotSpotEd_DrawEffectIcon, HotSpotEd_DrawJumpIcon,
;     HotSpotEd_DrawSoundIcon, HotSpotEd_PickerScroll, HotSpotEd_ShowEffect
; Reads: hKeysNew, wHsSelected, wPickerScrollPhase
; Takes the address of: wHotspotBlock, wState
; Listed in: Mode1A_StateTable
; ================================================================================================================
; C: picks the transition effect: OFF or 0-6 (effect 7 cannot be picked, docs §16.8)
Mode1A_State06_PickEffect::
    ; The spot's effect, scrolled among OFF and 0 to 6.
    ld a, [wHsSelected]                           ; $6D0E
    ld c, a                                       ; $6D11
    ld b, $00                                     ; $6D12
    ld hl, wHotspotBlock + $14                    ; $6D14
    add hl, bc                                    ; $6D17
    ld d, $07                                     ; $6D18
    call HotSpotEd_PickerScroll                   ; $6D1A
    call nz, HotSpotEd_ShowEffect                 ; $6D1D
    ld bc, $3f78                                  ; $6D20
    call HotSpotEd_DrawArrows                     ; $6D23

    ; The picker's sprites; keys wait for the scroll to end.
    call HotSpotEd_DrawSoundIcon                  ; $6D26
    call HotSpotEd_DrawEffectIcon                 ; $6D29
    call HotSpotEd_DrawJumpIcon                   ; $6D2C
    call HotSpotEd_DrawButtonIcon                 ; $6D2F
    ld a, [wPickerScrollPhase]                    ; $6D32
    and a                                         ; $6D35
    ret nz                                        ; $6D36

    ; A or Right: on to the jump.
    ldh a, [hKeysNew]                             ; $6D37
    and PADF_A | PADF_RIGHT                       ; $6D39
    jr z, jr_003_6d49                             ; $6D3B

    play_sfx1 SFX1_KEY_LEFT_RIGHT                 ; $6D3D
    next_state                                    ; $6D44
    ret                                           ; $6D48


    ; B or Left: back to the sound.
jr_003_6d49:
    ldh a, [hKeysNew]                             ; $6D49
    and PADF_B | PADF_LEFT                        ; $6D4B
    ret z                                         ; $6D4D

    play_sfx1 SFX1_KEY_LEFT_RIGHT                 ; $6D4E
    ld hl, wState                                 ; $6D55
    dec [hl]                                      ; $6D58
    ret                                           ; $6D59



; ================================================================================================================
; Mode1A_State07_PickJump
; Hot-spot editor state 7, the picker on JUMP: Up / Down scroll OFF and the album photos (limit `wPhotoCount`),
; with the photo's number and a small thumbnail; A or Right: on to the OK button (state 8); B or Left: back to
; EFFECT.
; -- cross-references, generated from the code --
; Calls: HotSpotEd_DrawArrows, HotSpotEd_DrawButtonIcon, HotSpotEd_DrawEffectIcon, HotSpotEd_DrawJumpIcon,
;     HotSpotEd_DrawSoundIcon, HotSpotEd_PickerScroll, HotSpotEd_ShowJump
; Reads: hKeysNew, wHsSelected, wPhotoCount, wPickerScrollPhase
; Writes: wPickerButtonAnim
; Takes the address of: wHotspotBlock, wState
; Listed in: Mode1A_StateTable
; ================================================================================================================
; C: picks the JUMP target photo
Mode1A_State07_PickJump::
    ; The spot's jump, scrolled among OFF and the photos of the album.
    ld a, [wHsSelected]                           ; $6D5A
    ld c, a                                       ; $6D5D
    ld b, $00                                     ; $6D5E
    ld hl, wHotspotBlock + $19                    ; $6D60
    add hl, bc                                    ; $6D63
    ld a, [wPhotoCount]                           ; $6D64
    ld d, a                                       ; $6D67
    call HotSpotEd_PickerScroll                   ; $6D68
    call nz, HotSpotEd_ShowJump                   ; $6D6B
    ld bc, $6778                                  ; $6D6E
    call HotSpotEd_DrawArrows                     ; $6D71

    ; The picker's sprites; keys wait for the scroll to end.
    call HotSpotEd_DrawSoundIcon                  ; $6D74
    call HotSpotEd_DrawEffectIcon                 ; $6D77
    call HotSpotEd_DrawJumpIcon                   ; $6D7A
    call HotSpotEd_DrawButtonIcon                 ; $6D7D
    ld a, [wPickerScrollPhase]                    ; $6D80
    and a                                         ; $6D83
    ret nz                                        ; $6D84

    ; A or Right: on to the button, lit.
    ldh a, [hKeysNew]                             ; $6D85
    and PADF_A | PADF_RIGHT                       ; $6D87
    jr z, jr_003_6d9c                             ; $6D89

    play_sfx1 SFX1_KEY_LEFT_RIGHT                 ; $6D8B
    ld a, $01                                     ; $6D92
    ld [wPickerButtonAnim], a                     ; $6D94
    next_state                                    ; $6D97
    ret                                           ; $6D9B


    ; B or Left: back to the effect.
jr_003_6d9c:
    ldh a, [hKeysNew]                             ; $6D9C
    and PADF_B | PADF_LEFT                        ; $6D9E
    ret z                                         ; $6DA0

    play_sfx1 SFX1_KEY_LEFT_RIGHT                 ; $6DA1
    ld hl, wState                                 ; $6DA8
    dec [hl]                                      ; $6DAB
    ret                                           ; $6DAC



; ================================================================================================================
; Mode1A_State08_PickConfirm
; Hot-spot editor state 8, the OK button: A: the button blinks 12 frames, the picker slides out, back to state 3
; (the values are already in the spot: the pickers scroll the bytes of `wHotspotBlock` directly). B or Left: back
; to JUMP.
; -- cross-references, generated from the code --
; Calls: HotSpotEd_DrawButtonIcon, HotSpotEd_DrawEffectIcon, HotSpotEd_DrawJumpIcon, HotSpotEd_DrawSoundIcon,
;     HotSpotEd_PickerSlideOut, Oam_HideUnused
; Reads: hKeysNew
; Writes: wPickerButtonAnim
; Takes the address of: wState
; Listed in: Mode1A_StateTable
; ================================================================================================================
; C: A confirms with the button animation; BGB watchpoint pass: ran only in mode 1A and state 08 (1120 hits in 5 runs:
; 1A:08 x1120; roms/jp_rev_a/experiments/mode_state_wp/)
Mode1A_State08_PickConfirm::
    ; The picker's sprites.
    call HotSpotEd_DrawSoundIcon                  ; $6DAD
    call HotSpotEd_DrawEffectIcon                 ; $6DB0
    call HotSpotEd_DrawJumpIcon                   ; $6DB3
    call HotSpotEd_DrawButtonIcon                 ; $6DB6
    ldh a, [hKeysNew]                             ; $6DB9
    bit PADB_A, a                                 ; $6DBB
    jr z, jr_003_6def                             ; $6DBD

    ; A: the button blinks for 12 frames,
    play_sfx1 SFX1_KEY_A                          ; $6DBF
    call Oam_HideUnused                           ; $6DC6
    rst Rst08_WaitVBlank                          ; $6DC9
    ld b, $0c                                     ; $6DCA

jr_003_6dcc:
    push bc                                       ; $6DCC
    ld a, $02                                     ; $6DCD
    ld [wPickerButtonAnim], a                     ; $6DCF
    call HotSpotEd_DrawSoundIcon                  ; $6DD2
    call HotSpotEd_DrawEffectIcon                 ; $6DD5
    call HotSpotEd_DrawJumpIcon                   ; $6DD8
    call HotSpotEd_DrawButtonIcon                 ; $6DDB
    call Oam_HideUnused                           ; $6DDE
    rst Rst08_WaitVBlank                          ; $6DE1
    pop bc                                        ; $6DE2
    dec b                                         ; $6DE3
    jr nz, jr_003_6dcc                            ; $6DE4

    ; then the window slides out.
    call HotSpotEd_PickerSlideOut                 ; $6DE6
    set_state STATE_1A_BROWSE                     ; $6DE9
    ret                                           ; $6DEE


    ; B or Left: the button goes dark, back to the jump.
jr_003_6def:
    ldh a, [hKeysNew]                             ; $6DEF
    and PADF_B | PADF_LEFT                        ; $6DF1
    ret z                                         ; $6DF3

    play_sfx1 SFX1_KEY_LEFT_RIGHT                 ; $6DF4
    xor a                                         ; $6DFB
    ld [wPickerButtonAnim], a                     ; $6DFC
    ld hl, wState                                 ; $6DFF
    dec [hl]                                      ; $6E02
    ret                                           ; $6E03



; ================================================================================================================
; Mode1A_State09_ChangeOrDeleteDialog
; Hot-spot editor state 9: the dialog of the selected spot (opened by A in state 3), 「へんこう」 (change) / 「さくじょ」
; (delete) under a signpost and a bin (BGB; the old name said exit, but leaving goes through the save dialog of
; state $0D). Left / Right choose; A on change: the picker window slides up on SOUND (state 5) and the spots count
; as changed; A on delete: the window is reloaded with 「さくじょしますか？」 (delete? はい / いいえ, choice 1 = no) and slides up
; (state $0A); B: back to state 3.
; -- cross-references, generated from the code --
; Calls: HotSpotEd_DialogChoiceA, HotSpotEd_DialogSlideIn, HotSpotEd_DialogSlideOut, HotSpotEd_PickerSlideIn,
;     Vram_CopyFromBank
; Reads: hKeysNew, wDialogChoice
; Writes: wDialogChoice, wDirtyFlag
; Listed in: Mode1A_StateTable
; ================================================================================================================
; C: keep / discard dialog; BGB watchpoint pass: ran only in mode 1A and state 09 (1368 hits in 2 runs: 1A:09 x1368;
; roms/jp_rev_a/experiments/mode_state_wp/)
Mode1A_State09_ChangeOrDeleteDialog::
    ; Left / Right; without A, the routine after this one looks at B.
    call HotSpotEd_DialogChoiceA                  ; $6E04
    ldh a, [hKeysNew]                             ; $6E07
    bit PADB_A, a                                 ; $6E09
    jp z, Mode1A_State09_ChangeOrDeleteDialog_Cancel; $6E0B

    ld a, [wDialogChoice]                         ; $6E0E
    and a                                         ; $6E11
    jr nz, jr_003_6e5d                            ; $6E12

    ; Change: the dialog leaves, the picker's graphics come, and the picker starts on the sound.
    call HotSpotEd_DialogSlideOut                 ; $6E14
    farcopy Vram_CopyFromBank, Gfx_1C_5D60_Mode1A_State04_PlaceOrDelete, $8c30, $00c0 ; $6E17
    farcopy Vram_CopyFromBank, Gfx_1C_5E20_Mode1A_State04_PlaceOrDelete, $8da0, $0040 ; $6E25
    farcopy Vram_CopyFromBank, Gfx_1C_51A0_Mode1A_State04_PlaceOrDelete, $8de0, $0200 ; $6E33
    farcopy Vram_CopyFromBank, Map_0E_7F00_Mode1A_State04_PlaceOrDelete, $9c00, $0120 ; $6E41
    call HotSpotEd_PickerSlideIn                  ; $6E4F

    ; Noted as a change even if no value is touched.
    set_state STATE_1A_PICK_SOUND                 ; $6E52
    ld a, $01                                     ; $6E57
    ld [wDirtyFlag], a                            ; $6E59
    ret                                           ; $6E5C


    ; Delete: a second dialog, with its own tiles; the hand starts on choice 1 (no).
jr_003_6e5d:
    call HotSpotEd_DialogSlideOut                 ; $6E5D
    farcopy Vram_CopyFromBank, Gfx_23_60C0_Mode1A_State09_ChangeOrDeleteDialog, $8b00, $0400 ; $6E60
    farcopy Vram_CopyFromBank, Map_27_7630_Mode1A_State09_ChangeOrDeleteDialog, $9c00, $0120 ; $6E6E
    farcopy Vram_CopyFromBank, Map_27_7710_Mode1A_State09_ChangeOrDeleteDialog, $9c80, $0040 ; $6E7C
    ld a, $01                                     ; $6E8A
    ld [wDialogChoice], a                         ; $6E8C
    call HotSpotEd_DialogSlideIn                  ; $6E8F
    set_state STATE_1A_DELETE_DIALOG              ; $6E92
    ret                                           ; $6E97



; ================================================================================================================
; Mode1A_State09_ChangeOrDeleteDialog_Cancel
; B in the change / delete dialog: slides it out and returns to state 3.
; -- cross-references, generated from the code --
; Jumped to from: Mode1A_State09_ChangeOrDeleteDialog
; Calls: HotSpotEd_DialogSlideOut
; ================================================================================================================
; C: bit 1 of $FFA2 (B): slides the dialog out and returns to state 3 (branch target; code read)
Mode1A_State09_ChangeOrDeleteDialog_Cancel::
    bit 1, a                                      ; $6E98
    ret z                                         ; $6E9A

    call HotSpotEd_DialogSlideOut                 ; $6E9B
    set_state STATE_1A_BROWSE                     ; $6E9E
    ret                                           ; $6EA3



; ================================================================================================================
; HotSpotEd_DialogChoiceA
; Left / Right in the change / delete dialog: choice 0 or 1 in `wDialogChoice`; on a change, a sound and the
; dialog's bottom row redrawn with the hand on the choice (`$9C80`, 64 bytes).
; -- cross-references, generated from the code --
; Called by: Mode1A_State09_ChangeOrDeleteDialog
; Calls: Vram_CopyFromBank
; Reads: hKeysNew
; Takes the address of: wDialogChoice
; ================================================================================================================
; C: Left / Right toggles dialog_choice and swaps the dialog tiles. L3 pass: executed in BGB in 2 replay(s) of the
; organic corpus, modes 1A (roms/jp_rev_a/experiments/l3_names/)
HotSpotEd_DialogChoiceA::
    ; Left: choice 0. Right: choice 1.
    ldh a, [hKeysNew]                             ; $6EA4
    ld b, a                                       ; $6EA6
    bit PADB_LEFT, a                              ; $6EA7
    jr z, jr_003_6eae                             ; $6EA9

    xor a                                         ; $6EAB
    jr jr_003_6eb3                                ; $6EAC

jr_003_6eae:
    bit 4, a                                      ; $6EAE
    ret z                                         ; $6EB0

    ld a, $01                                     ; $6EB1

    ; Only a real change is heard and drawn.
jr_003_6eb3:
    ld hl, wDialogChoice                          ; $6EB3
    cp [hl]                                       ; $6EB6
    ret z                                         ; $6EB7

    ld [hl], a                                    ; $6EB8
    play_sfx1 SFX1_STEP_FAST                      ; $6EB9
    and a                                         ; $6EC0
    jr nz, jr_003_6ed2                            ; $6EC1

    ; The bottom row with the hand on choice 0,
    farcopy Vram_CopyFromBank, Map_27_77D0_HotSpotEd_DialogChoiceA, $9c80, $0040 ; $6EC3
    ret                                           ; $6ED1


    ; or on choice 1.
jr_003_6ed2:
    farcopy Vram_CopyFromBank, Map_27_7830_HotSpotEd_DialogChoiceA, $9c80, $0040 ; $6ED2
    ret                                           ; $6EE0



; ================================================================================================================
; Mode1A_State0A_DeleteDialog
; Hot-spot editor state $0A, 「さくじょしますか？」 (delete?): Left / Right choose; A on はい (yes, choice 0) deletes the spot
; (slot free, changed flag set), on いいえ (no) keeps it, each with its sound and 10 frames; B cancels. All three go
; back to state 3.
; -- cross-references, generated from the code --
; Calls: HotSpotEd_DialogChoiceB, HotSpotEd_DialogSlideOut, Wait_Frames
; Reads: hKeysNew, wDialogChoice, wHsSelected
; Writes: wDirtyFlag
; Takes the address of: wHotspotBlock, wSpriteAnimFrame
; Listed in: Mode1A_StateTable
; ================================================================================================================
; C: delete this hot spot? dialog; BGB watchpoint pass: ran only in mode 1A and state 0A (252 hits in 1 runs: 1A:0A
; x252; roms/jp_rev_a/experiments/mode_state_wp/)
Mode1A_State0A_DeleteDialog::
    call HotSpotEd_DialogChoiceB                  ; $6EE1
    ldh a, [hKeysNew]                             ; $6EE4
    bit PADB_A, a                                 ; $6EE6
    jr z, jr_003_6f1c                             ; $6EE8

    ld a, [wDialogChoice]                         ; $6EEA
    and a                                         ; $6EED
    jr nz, jr_003_6f28                            ; $6EEE

    ; A on yes: the sound, 10 frames, the dialog leaves,
    play_sfx3 SFX3_DELETE_DIALOG_FIRST            ; $6EF0
    ld bc, $000a                                  ; $6EF7
    call Wait_Frames                              ; $6EFA

    ; and the slot is free, its animation at the start.
    call HotSpotEd_DialogSlideOut                 ; $6EFD
    ld a, [wHsSelected]                           ; $6F00
    ld c, a                                       ; $6F03
    ld b, $00                                     ; $6F04
    xor a                                         ; $6F06
    ld hl, wHotspotBlock                          ; $6F07
    add hl, bc                                    ; $6F0A
    ld [hl], a                                    ; $6F0B
    ld hl, wSpriteAnimFrame + $1                  ; $6F0C
    add hl, bc                                    ; $6F0F
    ld [hl], a                                    ; $6F10

    ; The change is noted.
    set_state STATE_1A_BROWSE                     ; $6F11
    ld a, $01                                     ; $6F16
    ld [wDirtyFlag], a                            ; $6F18
    ret                                           ; $6F1B


    ; B: nothing deleted.
jr_003_6f1c:
    bit 1, a                                      ; $6F1C
    ret z                                         ; $6F1E

    call HotSpotEd_DialogSlideOut                 ; $6F1F
    set_state STATE_1A_BROWSE                     ; $6F22
    ret                                           ; $6F27


    ; A on no: the same without the deletion.
jr_003_6f28:
    play_sfx3 SFX3_DELETE_DIALOG_SECOND           ; $6F28
    ld bc, $000a                                  ; $6F2F
    call Wait_Frames                              ; $6F32
    call HotSpotEd_DialogSlideOut                 ; $6F35
    set_state STATE_1A_BROWSE                     ; $6F38
    ret                                           ; $6F3D



; ================================================================================================================
; HotSpotEd_DialogChoiceB
; Left / Right in the delete-confirm dialog, as `HotSpotEd_DialogChoiceA` with its own highlight rows.
; -- cross-references, generated from the code --
; Called by: Mode1A_State0A_DeleteDialog
; Calls: Vram_CopyFromBank
; Reads: hKeysNew
; Takes the address of: wDialogChoice
; ================================================================================================================
; C: same for the delete dialog. L3 pass: executed in BGB in 1 replay(s) of the organic corpus, modes 1A
; (roms/jp_rev_a/experiments/l3_names/)
HotSpotEd_DialogChoiceB::
    ; Left: choice 0. Right: choice 1.
    ldh a, [hKeysNew]                             ; $6F3E
    ld b, a                                       ; $6F40
    bit PADB_LEFT, a                              ; $6F41
    jr z, jr_003_6f48                             ; $6F43

    xor a                                         ; $6F45
    jr jr_003_6f4d                                ; $6F46

jr_003_6f48:
    bit 4, a                                      ; $6F48
    ret z                                         ; $6F4A

    ld a, $01                                     ; $6F4B

    ; Only a real change is heard and drawn.
jr_003_6f4d:
    ld hl, wDialogChoice                          ; $6F4D
    cp [hl]                                       ; $6F50
    ret z                                         ; $6F51

    ld [hl], a                                    ; $6F52
    play_sfx1 SFX1_STEP_FAST                      ; $6F53
    and a                                         ; $6F5A
    jr nz, jr_003_6f6c                            ; $6F5B

    ; The bottom row with the hand on choice 0,
    farcopy Vram_CopyFromBank, Map_27_76B0_HotSpotEd_DialogChoiceB, $9c80, $0040 ; $6F5D
    ret                                           ; $6F6B


    ; or on choice 1.
jr_003_6f6c:
    farcopy Vram_CopyFromBank, Map_27_7710_Mode1A_State09_ChangeOrDeleteDialog, $9c80, $0040 ; $6F6C
    ret                                           ; $6F7A



; ================================================================================================================
; Mode1A_State0B_Unused
; Hot-spot editor state $0B: a lone `ret`.
; -- cross-references, generated from the code --
; Listed in: Mode1A_StateTable
; ================================================================================================================
; C: ret
Mode1A_State0B_Unused::
    ret                                           ; $6F7B



; ================================================================================================================
; Mode1A_State0C_Exit
; Hot-spot editor state $0C: fades out, back to state 0.
; -- cross-references, generated from the code --
; Listed in: Mode1A_StateTable
; ================================================================================================================
; C: fades out and returns to state 0
Mode1A_State0C_Exit::
    screen_off                                    ; $6F7C
    stat_irq_off                                  ; $6F82
    set_state STATE_1A_INIT                       ; $6F8C
    ret                                           ; $6F91



; ================================================================================================================
; Mode1A_State0D_SavePrepare
; Hot-spot editor state $0D: the save dialog will store the hot spots (`wSaveDialogWhat` = 2) of the edited photo
; (`wCopyPhotoIdxE`).
; -- cross-references, generated from the code --
; Reads: wCopyPhotoIdxE
; Writes: wSaveDialogWhat, wSaveTargetPhoto, wSubstate
; Listed in: Mode1A_StateTable
; ================================================================================================================
; C: selects the save dialog parameters
Mode1A_State0D_SavePrepare::
    ld a, $02                                     ; $6F92
    ld [wSaveDialogWhat], a                       ; $6F94
    ld a, [wCopyPhotoIdxE]                        ; $6F97
    ld [wSaveTargetPhoto], a                      ; $6F9A
    xor a                                         ; $6F9D
    ld [wSubstate], a                             ; $6F9E
    next_state                                    ; $6FA1
    ret                                           ; $6FA5



; ================================================================================================================
; Mode1A_State0E_FarSaveRoutine
; Hot-spot editor state $0E: the save dialog (far call to bank 7).
; -- cross-references, generated from the code --
; Calls: SaveDialog_Far
; Writes: hFarcallAArg
; Listed in: Mode1A_StateTable
; ================================================================================================================
; C: far call 07:699C (save routine)
Mode1A_State0E_FarSaveRoutine::
    ldh [hFarcallAArg], a                         ; $6FA6
    farcall SaveDialog_Far                        ; $6FA8
    ret                                           ; $6FB0



; ================================================================================================================
; Mode1A_State0F_SaveResult
; Hot-spot editor state $0F: the save dialog's answer: `wSaveDialogResult` 0 leaves (state $0C), else back to the
; editor (state 3).
; -- cross-references, generated from the code --
; Reads: wSaveDialogResult
; Listed in: Mode1A_StateTable
; ================================================================================================================
; C: back to browsing or exit
Mode1A_State0F_SaveResult::
    ld a, [wSaveDialogResult]                     ; $6FB1
    and a                                         ; $6FB4
    jr nz, jr_003_6fbd                            ; $6FB5

    set_state STATE_1A_EXIT                       ; $6FB7
    ret                                           ; $6FBC


jr_003_6fbd:
    set_state STATE_1A_BROWSE                     ; $6FBD
    ret                                           ; $6FC2



; ================================================================================================================
; HotSpotEd_DrawSlots
; Draws the five hot spots, starting with the selected one: a used spot at its cell, a free one as an icon on the
; slot row (x = 24 slot + $20, y $88); the meta-sprite comes from `HotSpotEd_SlotAnimTbl` by which of sound /
; effect / jump are set (`HotSpotEd_SlotIconFlags`) and the slot's own animation. The unselected spots are drawn
; on alternate frames (a flicker that keeps under the 10-sprites-a-line limit). (I)
; -- cross-references, generated from the code --
; Called by: Mode1A_State03_Browse, Mode1A_State04_PlaceOrDelete
; Reads: wHsSelected
; ================================================================================================================
; C: draws the five hot-spot slot sprites (blinking when not selected)
HotSpotEd_DrawSlots::
    ld a, [wHsSelected]                           ; $6FC3
    cp $ff                                        ; $6FC6
    jr nz, jr_003_6fcb                            ; $6FC8

    xor a                                         ; $6FCA

jr_003_6fcb:
    ld c, a                                       ; $6FCB
    ld b, $05                                     ; $6FCC


; ================================================================================================================
; HotSpotEd_DrawSlots_SlotLoop
; One of the five slots, C (B counts them).
; -- cross-references, generated from the code --
; Calls: HotSpotEd_SlotIconFlags, HotSpotEd_SlotXY, Oam_AddMeta_B01_4000
; Reads: hFrameCounter, wHsSelected
; Takes the address of: wHotspotBlock, wSpriteAnimFrame, wSpriteAnimTick
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: per-slot loop top (B counts the slots, C the slot number): draws the slot when it is the selected one, the others
; on alternate frames (branch target; code read)
HotSpotEd_DrawSlots_SlotLoop::
    ; Not the selected slot: drawn only on alternate frames (frame counter XOR slot number).
    push bc                                       ; $6FCE
    ld b, $00                                     ; $6FCF
    ld de, $0000                                  ; $6FD1
    ld a, [wHsSelected]                           ; $6FD4
    cp c                                          ; $6FD7
    jr z, jr_003_6fe1                             ; $6FD8

    ldh a, [hFrameCounter]                        ; $6FDA
    xor c                                         ; $6FDC
    and $01                                       ; $6FDD
    jr z, jr_003_7032                             ; $6FDF

    ; A used slot: its animation from which of sound / effect / jump it has (`HotSpotEd_SlotIconFlags`), else
    ; animation 0; the current frame's meta-sprite at the slot's place (`HotSpotEd_SlotXY`).
jr_003_6fe1:
    ld hl, wHotspotBlock                          ; $6FE1
    add hl, bc                                    ; $6FE4
    bit 0, [hl]                                   ; $6FE5
    call nz, HotSpotEd_SlotIconFlags              ; $6FE7
    ld hl, HotSpotEd_SlotAnimTbl                  ; $6FEA
    add hl, de                                    ; $6FED
    ld e, [hl]                                    ; $6FEE
    add hl, de                                    ; $6FEF
    push hl                                       ; $6FF0
    ld hl, wSpriteAnimFrame + $1                  ; $6FF1
    add hl, bc                                    ; $6FF4
    ld e, [hl]                                    ; $6FF5
    sla e                                         ; $6FF6
    pop hl                                        ; $6FF8
    add hl, de                                    ; $6FF9
    ld a, [hl+]                                   ; $6FFA
    push hl                                       ; $6FFB
    push bc                                       ; $6FFC
    push af                                       ; $6FFD
    call HotSpotEd_SlotXY                         ; $6FFE
    pop af                                        ; $7001
    call Oam_AddMeta_B01_4000                     ; $7002
    pop bc                                        ; $7005

    ; After the frame's ticks: the next frame, or frame 0 at the end ($FF).
    ld hl, wSpriteAnimTick + $1                   ; $7006
    add hl, bc                                    ; $7009
    ld a, [hl]                                    ; $700A
    pop hl                                        ; $700B
    cp [hl]                                       ; $700C
    jr c, jr_003_702d                             ; $700D

    inc hl                                        ; $700F
    ld a, [hl]                                    ; $7010
    cp $ff                                        ; $7011
    jr nz, jr_003_7022                            ; $7013

    xor a                                         ; $7015
    ld hl, wSpriteAnimFrame + $1                  ; $7016
    add hl, bc                                    ; $7019
    ld [hl], a                                    ; $701A
    ld hl, wSpriteAnimTick + $1                   ; $701B
    add hl, bc                                    ; $701E
    ld [hl], a                                    ; $701F
    jr jr_003_702d                                ; $7020

jr_003_7022:
    ld hl, wSpriteAnimFrame + $1                  ; $7022
    add hl, bc                                    ; $7025
    inc [hl]                                      ; $7026
    xor a                                         ; $7027
    ld hl, wSpriteAnimTick + $1                   ; $7028
    add hl, bc                                    ; $702B
    ld [hl], a                                    ; $702C

jr_003_702d:
    ld hl, wSpriteAnimTick + $1                   ; $702D
    add hl, bc                                    ; $7030
    inc [hl]                                      ; $7031

    ; The next slot, wrapping at 5.
jr_003_7032:
    pop bc                                        ; $7032
    ld a, c                                       ; $7033
    inc a                                         ; $7034
    cp $05                                        ; $7035
    jr nz, jr_003_703a                            ; $7037

    xor a                                         ; $7039

jr_003_703a:
    ld c, a                                       ; $703A
    dec b                                         ; $703B
    jp nz, HotSpotEd_DrawSlots_SlotLoop           ; $703C

    ret                                           ; $703F



; ================================================================================================================
; HotSpotEd_SlotIconFlags
; E = bit 0 sound set, bit 1 effect set, bit 2 jump set (each field not $FF) for hot spot C.
; -- cross-references, generated from the code --
; Called by: HotSpotEd_DrawSlots_SlotLoop
; Takes the address of: wHotspotBlock
; ================================================================================================================
; C: E = bit mask of the fields (sound / effect / jump) that are set. L3 pass: executed in BGB in 8 replay(s) of the
; organic corpus, modes 1A (roms/jp_rev_a/experiments/l3_names/)
HotSpotEd_SlotIconFlags::
    ; Sound.
    ld hl, wHotspotBlock + $f                     ; $7040
    add hl, bc                                    ; $7043
    ld a, [hl]                                    ; $7044
    cp $ff                                        ; $7045
    jr z, jr_003_704b                             ; $7047

    set 0, e                                      ; $7049

    ; Effect.
jr_003_704b:
    ld hl, wHotspotBlock + $14                    ; $704B
    add hl, bc                                    ; $704E
    ld a, [hl]                                    ; $704F
    cp $ff                                        ; $7050
    jr z, jr_003_7056                             ; $7052

    set 1, e                                      ; $7054

    ; Jump.
jr_003_7056:
    ld hl, wHotspotBlock + $19                    ; $7056
    add hl, bc                                    ; $7059
    ld a, [hl]                                    ; $705A
    cp $ff                                        ; $705B
    jr z, jr_003_7061                             ; $705D

    set 2, e                                      ; $705F

jr_003_7061:
    ret                                           ; $7061



; ================================================================================================================
; HotSpotEd_SlotXY
; B, C = sprite x, y of hot spot C: its cell (8 x + $18, 8 y + $18) when in use, else its place on the slot row
; (24 C + $20, $88).
; -- cross-references, generated from the code --
; Called by: HotSpotEd_DrawSlots_SlotLoop
; Takes the address of: wHotspotBlock
; ================================================================================================================
; C: B / C = screen position of slot C. L3 pass: executed in BGB in 10 replay(s) of the organic corpus, modes 1A
; (roms/jp_rev_a/experiments/l3_names/)
HotSpotEd_SlotXY::
    ld hl, wHotspotBlock                          ; $7062
    add hl, bc                                    ; $7065
    bit 0, [hl]                                   ; $7066
    jr z, jr_003_7087                             ; $7068

    ; A spot on the photo: its cell in pixels.
    ld hl, wHotspotBlock + $5                     ; $706A
    add hl, bc                                    ; $706D
    ld a, [hl]                                    ; $706E
    sla a                                         ; $706F
    sla a                                         ; $7071
    sla a                                         ; $7073
    add $18                                       ; $7075
    ld hl, wHotspotBlock + $a                     ; $7077
    add hl, bc                                    ; $707A
    ld b, a                                       ; $707B
    ld a, [hl]                                    ; $707C
    sla a                                         ; $707D
    sla a                                         ; $707F
    sla a                                         ; $7081
    add $18                                       ; $7083
    ld c, a                                       ; $7085
    ret                                           ; $7086


    ; A free one: its place in the row under the photo.
jr_003_7087:
    ld a, c                                       ; $7087
    sla a                                         ; $7088
    add c                                         ; $708A
    sla a                                         ; $708B
    sla a                                         ; $708D
    sla a                                         ; $708F
    add $20                                       ; $7091
    ld b, a                                       ; $7093
    ld c, $88                                     ; $7094
    ret                                           ; $7096



; ================================================================================================================
; HotSpotEd_SlotAnimTbl
; -- cross-references, generated from the code --
; Data: 128 bytes
; Address taken by: HotSpotEd_DrawSlots_SlotLoop
; ================================================================================================================
; C: sprite animation lists per slot state. L3 pass: read in BGB in 10 replay(s) of the organic corpus, modes 1A
; (roms/jp_rev_a/experiments/l3_names/)
HotSpotEd_SlotAnimTbl::
    db $08, $0a, $14, $1e, $28, $36, $4c, $62, $c4, $06, $ff, $be, $06, $c6, $06, $c7
    db $06, $c6, $06, $c7, $06, $ff, $c4, $06, $c5, $06, $c4, $06, $be, $06, $be, $06
    db $ff, $c8, $06, $c9, $06, $be, $06, $c8, $06, $c9, $06, $ff, $be, $1f, $bf, $08
    db $c0, $06, $c1, $06, $c0, $06, $c2, $08, $c3, $08, $ff, $bf, $08, $c0, $06, $c1
    db $06, $c0, $06, $c2, $08, $c3, $08, $be, $06, $c6, $06, $c7, $06, $c6, $06, $c7
    db $06, $ff, $bf, $08, $c0, $06, $c1, $06, $c0, $06, $c2, $08, $c3, $08, $c4, $06
    db $c5, $06, $c4, $06, $be, $06, $be, $06, $ff, $bf, $08, $c0, $06, $c1, $06, $c0
    db $06, $c2, $08, $c3, $08, $c8, $06, $c9, $06, $be, $06, $c8, $06, $c9, $06, $ff


; ================================================================================================================
; HotSpotEd_DrawPointer
; The editor's pointer hand on the photo, as `HotSpot_DrawPointer` with the table `HotSpotEd_DrawPointer_Tbl715A`.
; -- cross-references, generated from the code --
; Called by: Mode1A_State03_Browse
; Calls: Oam_AddMeta_B01_4000
; Reads: wHsCursorX, wHsCursorY, wSpriteAnimFrame, wSpriteAnimTick
; Writes: wSpriteAnimTick
; Takes the address of: wSpriteAnimFrame, wSpriteAnimTick
; ================================================================================================================
; C: animated pointer at (cursor_x
HotSpotEd_DrawPointer::
    ; Cell to pixels.
    ld a, [wHsCursorX]                            ; $7117
    sla a                                         ; $711A
    sla a                                         ; $711C
    sla a                                         ; $711E
    add $18                                       ; $7120
    ld b, a                                       ; $7122
    ld a, [wHsCursorY]                            ; $7123
    sla a                                         ; $7126
    sla a                                         ; $7128
    sla a                                         ; $712A
    add $20                                       ; $712C
    ld c, a                                       ; $712E
    ld a, [wSpriteAnimFrame]                      ; $712F
    sla a                                         ; $7132
    ld e, a                                       ; $7134
    ld d, $00                                     ; $7135

    ; The picture of this frame, held for the number of ticks after it.
    ld hl, HotSpotEd_DrawPointer_Tbl715A          ; $7137
    add hl, de                                    ; $713A
    ld a, [hl+]                                   ; $713B
    call Oam_AddMeta_B01_4000                     ; $713C
    ld a, [wSpriteAnimTick]                       ; $713F
    cp [hl]                                       ; $7142
    jr nz, jr_003_714d                            ; $7143

    ld hl, wSpriteAnimFrame                       ; $7145
    inc [hl]                                      ; $7148
    xor a                                         ; $7149
    ld [wSpriteAnimTick], a                       ; $714A

    ; Frames 0 and 3 are the ends of the movement: they hold until the caller changes the frame.
jr_003_714d:
    ld a, [wSpriteAnimFrame]                      ; $714D
    and a                                         ; $7150
    ret z                                         ; $7151

    cp $03                                        ; $7152
    ret z                                         ; $7154

    ld hl, wSpriteAnimTick                        ; $7155
    inc [hl]                                      ; $7158
    ret                                           ; $7159



; ================================================================================================================
; HotSpotEd_DrawPointer_Tbl715A
; -- cross-references, generated from the code --
; Data: 8 bytes
; Shown on: mode $1A state $03 (Select photo / edit the five hot spots - browse)
; Address taken by: HotSpotEd_DrawPointer
; ================================================================================================================
; C: auto: 8 bytes, bytes; referenced by HotSpotEd_DrawPointer. L3 pass: read in BGB in 9 replay(s) of the organic
; corpus, modes 1A (roms/jp_rev_a/experiments/l3_names/)
HotSpotEd_DrawPointer_Tbl715A::
    db $a0, $06, $a1, $06, $9f, $06, $9f, $ff


; ================================================================================================================
; HotSpotEd_DrawSlotPointer
; The editor's pointer on the slot row: x = 24 slot + $20, y $7A, animated like the hand.
; -- cross-references, generated from the code --
; Called by: Mode1A_State03_Browse
; Calls: Oam_AddMeta_B01_4000
; Reads: wHsCursorX, wSpriteAnimFrame, wSpriteAnimTick
; Writes: wSpriteAnimTick
; Takes the address of: wSpriteAnimFrame, wSpriteAnimTick
; ================================================================================================================
; C: animated pointer in slot-selection mode
HotSpotEd_DrawSlotPointer::
    ; 24 pixels per slot; the picture of this frame.
    ld a, [wHsCursorX]                            ; $7162
    ld b, a                                       ; $7165
    sla a                                         ; $7166
    add b                                         ; $7168
    sla a                                         ; $7169
    sla a                                         ; $716B
    sla a                                         ; $716D
    add $20                                       ; $716F
    ld b, a                                       ; $7171
    ld c, $7a                                     ; $7172
    ld a, [wSpriteAnimFrame]                      ; $7174
    sla a                                         ; $7177
    ld e, a                                       ; $7179
    ld d, $00                                     ; $717A
    ld hl, HotSpotEd_DrawSlotPointer_Tbl719F      ; $717C
    add hl, de                                    ; $717F
    ld a, [hl+]                                   ; $7180
    call Oam_AddMeta_B01_4000                     ; $7181

    ; Its duration is over: the next frame.
    ld a, [wSpriteAnimTick]                       ; $7184
    cp [hl]                                       ; $7187
    jr nz, jr_003_7192                            ; $7188

    ld hl, wSpriteAnimFrame                       ; $718A
    inc [hl]                                      ; $718D
    xor a                                         ; $718E
    ld [wSpriteAnimTick], a                       ; $718F

    ; Frames 0 and 3 are the ends of the movement: they hold.
jr_003_7192:
    ld a, [wSpriteAnimFrame]                      ; $7192
    and a                                         ; $7195
    ret z                                         ; $7196

    cp $03                                        ; $7197
    ret z                                         ; $7199

    ld hl, wSpriteAnimTick                        ; $719A
    inc [hl]                                      ; $719D
    ret                                           ; $719E



; ================================================================================================================
; HotSpotEd_DrawSlotPointer_Tbl719F
; -- cross-references, generated from the code --
; Data: 8 bytes
; Shown on: mode $1A state $03 (Select photo / edit the five hot spots - browse)
; Address taken by: HotSpotEd_DrawSlotPointer
; ================================================================================================================
; C: auto: 8 bytes, bytes; referenced by HotSpotEd_DrawSlotPointer. L3 pass: read in BGB in 10 replay(s) of the
; organic corpus, modes 1A (roms/jp_rev_a/experiments/l3_names/)
HotSpotEd_DrawSlotPointer_Tbl719F::
    db $bc, $06, $bd, $06, $bb, $06, $bb, $ff


; ================================================================================================================
; HotSpotEd_PointerMove
; The D-pad moves the editor's pointer on the photo (x 0-14, y 0-12, with sounds) and clears the selection; Down
; on the last row switches to the slot row with slot x / 3.
; -- cross-references, generated from the code --
; Called by: Mode1A_State03_Browse
; Calls: HotSpotEd_PointerMoveX, HotSpotEd_PointerMoveY
; Reads: hKeysNewRepeat, wHsCursorMode, wHsCursorX, wHsCursorY
; Writes: wHsCursorX, wHsCursorY, wHsSelected
; ================================================================================================================
; C: D-pad moves the pointer; Down at the bottom switches to slot selection
HotSpotEd_PointerMove::
    ; Both coordinates; a move leaves the selected spot.
    ldh a, [hKeysNewRepeat]                       ; $71A7
    ld b, a                                       ; $71A9
    ld a, [wHsCursorX]                            ; $71AA
    call HotSpotEd_PointerMoveX                   ; $71AD
    ld [wHsCursorX], a                            ; $71B0
    ld a, [wHsCursorY]                            ; $71B3
    call HotSpotEd_PointerMoveY                   ; $71B6
    ld [wHsCursorY], a                            ; $71B9
    ld a, $ff                                     ; $71BC
    ld [wHsSelected], a                           ; $71BE

    ; The pointer has gone down to the slot row:
    ld a, [wHsCursorMode]                         ; $71C1
    and a                                         ; $71C4
    ret z                                         ; $71C5

    ld a, [wHsCursorX]                            ; $71C6
    ld c, $00                                     ; $71C9

    ; its slot is x / 3.
jr_003_71cb:
    cp $03                                        ; $71CB
    jr c, jr_003_71d4                             ; $71CD

    sub $03                                       ; $71CF
    inc c                                         ; $71D1
    jr jr_003_71cb                                ; $71D2

jr_003_71d4:
    ld a, c                                       ; $71D4
    ld [wHsCursorX], a                            ; $71D5
    ret                                           ; $71D8



; ================================================================================================================
; HotSpotEd_PointerMoveX
; Hot-spot editor: moves the pointer horizontally.
; -- cross-references, generated from the code --
; Called by: HotSpotEd_PointerMove
; ================================================================================================================
; C: L3 pass: executed in BGB in 9 replay(s) of the organic corpus, modes 1A (roms/jp_rev_a/experiments/l3_names/)
HotSpotEd_PointerMoveX::
    ; Left: one down, not under 0.
    bit 5, b                                      ; $71D9
    jr z, jr_003_71e8                             ; $71DB

    and a                                         ; $71DD
    ret z                                         ; $71DE

    play_sfx1 SFX1_KEY_LEFT_RIGHT                 ; $71DF
    dec a                                         ; $71E6
    ret                                           ; $71E7


    ; Right: one up, not over the limit.
jr_003_71e8:
    bit 4, b                                      ; $71E8
    ret z                                         ; $71EA

    cp $0e                                        ; $71EB
    ret z                                         ; $71ED

    play_sfx1 SFX1_KEY_LEFT_RIGHT                 ; $71EE
    inc a                                         ; $71F5
    ret                                           ; $71F6



; ================================================================================================================
; HotSpotEd_PointerMoveY
; Hot-spot editor: moves the pointer vertically.
; -- cross-references, generated from the code --
; Called by: HotSpotEd_PointerMove
; Writes: wHsCursorMode
; ================================================================================================================
; C: L3 pass: executed in BGB in 9 replay(s) of the organic corpus, modes 1A (roms/jp_rev_a/experiments/l3_names/)
HotSpotEd_PointerMoveY::
    ; Up, not over the first row.
    bit 6, b                                      ; $71F7
    jr z, jr_003_7206                             ; $71F9

    and a                                         ; $71FB
    ret z                                         ; $71FC

    dec a                                         ; $71FD
    play_sfx1 SFX1_KEY_UP_DOWN                    ; $71FE
    ret                                           ; $7205


    ; Down.
jr_003_7206:
    bit 7, b                                      ; $7206
    ret z                                         ; $7208

    cp $0c                                        ; $7209
    jr z, jr_003_7216                             ; $720B

    play_sfx1 SFX1_KEY_UP_DOWN                    ; $720D
    inc a                                         ; $7214
    ret                                           ; $7215


    ; From the last row: over to the slot row (mode 1), y unchanged.
jr_003_7216:
    play_sfx1 SFX1_KEY_UP_DOWN                    ; $7216
    push af                                       ; $721D
    ld a, $01                                     ; $721E
    ld [wHsCursorMode], a                         ; $7220
    pop af                                        ; $7223
    ret                                           ; $7224



; ================================================================================================================
; HotSpotEd_SlotMove
; Left / Right pick slot 0-4 on the slot row (it becomes `wHsSelected`); Up goes back to the photo with x = 3 slot
; + 1.
; -- cross-references, generated from the code --
; Called by: Mode1A_State03_Browse
; Calls: HotSpotEd_SlotMoveUp, HotSpotEd_SlotMoveX
; Reads: hKeysNewRepeat, wHsCursorMode, wHsCursorX
; Writes: wHsCursorX, wHsSelected
; ================================================================================================================
; C: Left / Right selects the slot
HotSpotEd_SlotMove::
    ; The slot under the pointer is also the selected one.
    ldh a, [hKeysNewRepeat]                       ; $7225
    ld b, a                                       ; $7227
    ld a, [wHsCursorX]                            ; $7228
    call HotSpotEd_SlotMoveX                      ; $722B
    ld [wHsCursorX], a                            ; $722E
    ld [wHsSelected], a                           ; $7231
    call HotSpotEd_SlotMoveUp                     ; $7234

    ; Up was pressed: back on the photo,
    ld a, [wHsCursorMode]                         ; $7237
    and a                                         ; $723A
    ret nz                                        ; $723B

    ; above the slot (three cells each, the middle one).
    ld a, [wHsCursorX]                            ; $723C
    ld c, a                                       ; $723F
    sla a                                         ; $7240
    add c                                         ; $7242
    inc a                                         ; $7243
    ld [wHsCursorX], a                            ; $7244
    ret                                           ; $7247



; ================================================================================================================
; HotSpotEd_SlotMoveX
; Hot-spot editor: moves the slot cursor horizontally.
; -- cross-references, generated from the code --
; Called by: HotSpotEd_SlotMove
; ================================================================================================================
; C: L3 pass: executed in BGB in 10 replay(s) of the organic corpus, modes 1A (roms/jp_rev_a/experiments/l3_names/)
HotSpotEd_SlotMoveX::
    ; Left: one down, not under 0.
    bit 5, b                                      ; $7248
    jr z, jr_003_7257                             ; $724A

    and a                                         ; $724C
    ret z                                         ; $724D

    play_sfx1 SFX1_KEY_LEFT_RIGHT                 ; $724E
    dec a                                         ; $7255
    ret                                           ; $7256


    ; Right: one up, not over the limit.
jr_003_7257:
    bit 4, b                                      ; $7257
    ret z                                         ; $7259

    cp $04                                        ; $725A
    ret z                                         ; $725C

    play_sfx1 SFX1_KEY_LEFT_RIGHT                 ; $725D
    inc a                                         ; $7264
    ret                                           ; $7265



; ================================================================================================================
; HotSpotEd_SlotMoveUp
; Hot-spot editor: moves the slot cursor up.
; -- cross-references, generated from the code --
; Called by: HotSpotEd_SlotMove
; Writes: wHsCursorMode
; ================================================================================================================
; C: L3 pass: executed in BGB in 10 replay(s) of the organic corpus, modes 1A (roms/jp_rev_a/experiments/l3_names/)
HotSpotEd_SlotMoveUp::
    bit 6, b                                      ; $7266
    ret z                                         ; $7268

    play_sfx1 SFX1_KEY_UP_DOWN                    ; $7269
    xor a                                         ; $7270
    ld [wHsCursorMode], a                         ; $7271
    ret                                           ; $7274



; ================================================================================================================
; HotSpotEd_MoveSpot
; The D-pad moves hot spot `wHsSelected` on the photo (x 0-14, y 0-12, with sounds).
; -- cross-references, generated from the code --
; Called by: Mode1A_State04_PlaceOrDelete
; Calls: HotSpotEd_MoveSpotX, HotSpotEd_MoveSpotY
; Reads: hKeysNewRepeat, wHsSelected
; Takes the address of: wHotspotBlock
; ================================================================================================================
; C: D-pad moves the selected spot over the photo
HotSpotEd_MoveSpot::
    ; The x of the spot.
    ldh a, [hKeysNewRepeat]                       ; $7275
    ld b, a                                       ; $7277
    ld a, [wHsSelected]                           ; $7278
    ld e, a                                       ; $727B
    ld d, $00                                     ; $727C
    ld hl, wHotspotBlock + $5                     ; $727E
    add hl, de                                    ; $7281
    ld a, [hl]                                    ; $7282
    call HotSpotEd_MoveSpotX                      ; $7283

    ; Its y.
    ld [hl], a                                    ; $7286
    ld hl, wHotspotBlock + $a                     ; $7287
    add hl, de                                    ; $728A
    ld a, [hl]                                    ; $728B
    call HotSpotEd_MoveSpotY                      ; $728C
    ld [hl], a                                    ; $728F
    ret                                           ; $7290



; ================================================================================================================
; HotSpotEd_MoveSpotX
; Hot-spot editor: moves the spot horizontally.
; -- cross-references, generated from the code --
; Called by: HotSpotEd_MoveSpot
; ================================================================================================================
; C: L3 pass: executed in BGB in 8 replay(s) of the organic corpus, modes 1A (roms/jp_rev_a/experiments/l3_names/)
HotSpotEd_MoveSpotX::
    ; Left: one down, not under 0.
    bit 5, b                                      ; $7291
    jr z, jr_003_72a0                             ; $7293

    and a                                         ; $7295
    ret z                                         ; $7296

    play_sfx1 SFX1_KEY_LEFT_RIGHT                 ; $7297
    dec a                                         ; $729E
    ret                                           ; $729F


    ; Right: one up, not over the limit.
jr_003_72a0:
    bit 4, b                                      ; $72A0
    ret z                                         ; $72A2

    cp $0e                                        ; $72A3
    ret z                                         ; $72A5

    play_sfx1 SFX1_KEY_LEFT_RIGHT                 ; $72A6
    inc a                                         ; $72AD
    ret                                           ; $72AE



; ================================================================================================================
; HotSpotEd_MoveSpotY
; Hot-spot editor: moves the spot vertically.
; -- cross-references, generated from the code --
; Called by: HotSpotEd_MoveSpot
; ================================================================================================================
; C: L3 pass: executed in BGB in 8 replay(s) of the organic corpus, modes 1A (roms/jp_rev_a/experiments/l3_names/)
HotSpotEd_MoveSpotY::
    ; Up, not over the first row.
    bit 6, b                                      ; $72AF
    jr z, jr_003_72be                             ; $72B1

    and a                                         ; $72B3
    ret z                                         ; $72B4

    dec a                                         ; $72B5
    play_sfx1 SFX1_KEY_UP_DOWN                    ; $72B6
    ret                                           ; $72BD


    ; Down, not under the last one: a spot does not go to the slot row.
jr_003_72be:
    bit 7, b                                      ; $72BE
    ret z                                         ; $72C0

    cp $0c                                        ; $72C1
    ret z                                         ; $72C3

    play_sfx1 SFX1_KEY_UP_DOWN                    ; $72C4
    inc a                                         ; $72CB
    ret                                           ; $72CC



; ================================================================================================================
; HotSpot_FindUnderPointer
; Carry set and C = the first used hot spot (0-4) whose cell is the pointer's (`wHsCursorX`, `wHsCursorY`); carry
; clear when none.
; -- cross-references, generated from the code --
; Called by: Mode0C_State04_Activate, Mode1A_State03_Browse
; Reads: wHsCursorX, wHsCursorY
; Takes the address of: wHotspotBlock
; ================================================================================================================
; C: carry and C = index when a spot is at the pointer position
HotSpot_FindUnderPointer::
    ld bc, $0500                                  ; $72CD

    ; A free slot is skipped,
jr_003_72d0:
    push bc                                       ; $72D0
    ld b, $00                                     ; $72D1
    ld hl, wHotspotBlock                          ; $72D3
    add hl, bc                                    ; $72D6
    ld a, [hl]                                    ; $72D7
    and a                                         ; $72D8
    jr z, jr_003_72f2                             ; $72D9

    ; so is another column,
    ld hl, wHotspotBlock + $5                     ; $72DB
    add hl, bc                                    ; $72DE
    ld a, [wHsCursorX]                            ; $72DF
    cp [hl]                                       ; $72E2
    jr nz, jr_003_72f2                            ; $72E3

    ; or another row.
    ld hl, wHotspotBlock + $a                     ; $72E5
    add hl, bc                                    ; $72E8
    ld a, [wHsCursorY]                            ; $72E9
    cp [hl]                                       ; $72EC
    jr nz, jr_003_72f2                            ; $72ED

    ; Found: carry, C is the spot.
    pop bc                                        ; $72EF
    scf                                           ; $72F0
    ret                                           ; $72F1


    ; The next of 5; none: no carry.
jr_003_72f2:
    pop bc                                        ; $72F2
    inc c                                         ; $72F3
    dec b                                         ; $72F4
    jr nz, jr_003_72d0                            ; $72F5

    and a                                         ; $72F7
    ret                                           ; $72F8



; ================================================================================================================
; HotSpotEd_PickerSlideOut
; Hot-spot editor (mode $1A): Slides the picker window out (WY table 00:2FE5) keeping the icons drawn.
; -- cross-references, generated from the code --
; Called by: Mode1A_State05_PickSound, Mode1A_State08_PickConfirm
; Calls: HotSpotEd_ClearAnim, HotSpotEd_DrawButtonIcon, HotSpotEd_DrawEffectIcon, HotSpotEd_DrawJumpIcon,
;     HotSpotEd_DrawSoundIcon, Oam_HideUnused
; Reads: hWyShadow
; Writes: hWyShadow
; ================================================================================================================
; C: slides the picker window out (WY table 00:2FE5) keeping the icons drawn
HotSpotEd_PickerSlideOut::
    ; 36 steps from the table, one a frame.
    play_sfx1 SFX1_PANEL_OPEN                     ; $72F9
    ld hl, Slide_WyDeltaTbl                       ; $7300
    ld b, $24                                     ; $7303

    ; One step; the icons follow the window.
jr_003_7305:
    push bc                                       ; $7305
    push hl                                       ; $7306
    ldh a, [hWyShadow]                            ; $7307
    add [hl]                                      ; $7309
    ldh [hWyShadow], a                            ; $730A
    call HotSpotEd_DrawSoundIcon                  ; $730C
    call HotSpotEd_DrawEffectIcon                 ; $730F
    call HotSpotEd_DrawJumpIcon                   ; $7312
    call HotSpotEd_DrawButtonIcon                 ; $7315
    call Oam_HideUnused                           ; $7318
    rst Rst08_WaitVBlank                          ; $731B
    pop hl                                        ; $731C
    pop bc                                        ; $731D
    inc hl                                        ; $731E
    dec b                                         ; $731F
    jr nz, jr_003_7305                            ; $7320

    call HotSpotEd_ClearAnim                      ; $7322
    ret                                           ; $7325



; ================================================================================================================
; HotSpotEd_PickerSlideIn
; Hot-spot editor (mode $1A): Draws the three pickers and slides the window in.
; -- cross-references, generated from the code --
; Called by: Mode1A_State04_PlaceOrDelete, Mode1A_State09_ChangeOrDeleteDialog
; Calls: HotSpotEd_DrawButtonIcon, HotSpotEd_DrawEffectIcon, HotSpotEd_DrawJumpIcon, HotSpotEd_DrawSoundIcon,
;     HotSpotEd_ShowEffect, HotSpotEd_ShowJump, HotSpotEd_ShowSound, Oam_HideUnused
; Reads: hWyShadow
; Writes: hWyShadow, wPickerButtonAnim, wPickerDir, wPickerScrollPhase
; ================================================================================================================
; C: draws the three pickers and slides the window in
HotSpotEd_PickerSlideIn::
    ; The three fields drawn from the spot.
    xor a                                         ; $7326
    ld [wPickerScrollPhase], a                    ; $7327
    ld [wPickerDir], a                            ; $732A
    ld [wPickerButtonAnim], a                     ; $732D
    call HotSpotEd_ShowSound                      ; $7330
    call HotSpotEd_ShowEffect                     ; $7333
    call HotSpotEd_ShowJump                       ; $7336

    ; 36 steps from the table, one a frame.
    rst Rst08_WaitVBlank                          ; $7339
    play_sfx1 SFX1_PANEL_CLOSE                    ; $733A
    ld hl, Slide_WyDeltaTbl                       ; $7341
    ld b, $24                                     ; $7344

    ; One step; the icons follow the window.
jr_003_7346:
    push bc                                       ; $7346
    push hl                                       ; $7347
    ldh a, [hWyShadow]                            ; $7348
    sub [hl]                                      ; $734A
    ldh [hWyShadow], a                            ; $734B
    call HotSpotEd_DrawSoundIcon                  ; $734D
    call HotSpotEd_DrawEffectIcon                 ; $7350
    call HotSpotEd_DrawJumpIcon                   ; $7353
    call HotSpotEd_DrawButtonIcon                 ; $7356
    call Oam_HideUnused                           ; $7359
    rst Rst08_WaitVBlank                          ; $735C
    pop hl                                        ; $735D
    pop bc                                        ; $735E
    inc hl                                        ; $735F
    dec b                                         ; $7360
    jr nz, jr_003_7346                            ; $7361

    ; The icons once more, at their final place.
    call HotSpotEd_DrawSoundIcon                  ; $7363
    call HotSpotEd_DrawEffectIcon                 ; $7366
    call HotSpotEd_DrawJumpIcon                   ; $7369
    call HotSpotEd_DrawButtonIcon                 ; $736C
    ret                                           ; $736F



; ================================================================================================================
; HotSpotEd_DialogSlideOut
; Hot-spot editor (mode $1A): Slides a dialog out.
; -- cross-references, generated from the code --
; Called by: Mode1A_State09_ChangeOrDeleteDialog, Mode1A_State09_ChangeOrDeleteDialog_Cancel,
;     Mode1A_State0A_DeleteDialog
; Reads: hWyShadow
; Writes: hWyShadow
; ================================================================================================================
; C: slides a dialog out. L3 pass: executed in BGB in 1 replay(s) of the organic corpus, modes 1A
; (roms/jp_rev_a/experiments/l3_names/)
HotSpotEd_DialogSlideOut::
    ; 36 steps from the table, one a frame.
    play_sfx1 SFX1_PANEL_OPEN                     ; $7370
    ld hl, Slide_WyDeltaTbl                       ; $7377
    ld b, $24                                     ; $737A

    ; One step added to the window's Y.
jr_003_737c:
    push bc                                       ; $737C
    push hl                                       ; $737D
    ldh a, [hWyShadow]                            ; $737E
    add [hl]                                      ; $7380
    ldh [hWyShadow], a                            ; $7381
    rst Rst08_WaitVBlank                          ; $7383
    pop hl                                        ; $7384
    pop bc                                        ; $7385
    inc hl                                        ; $7386
    dec b                                         ; $7387
    jr nz, jr_003_737c                            ; $7388

    ret                                           ; $738A



; ================================================================================================================
; HotSpotEd_DialogSlideIn
; Hot-spot editor (mode $1A): Slides a dialog in.
; -- cross-references, generated from the code --
; Called by: Mode1A_State03_Browse, Mode1A_State09_ChangeOrDeleteDialog
; Reads: hWyShadow
; Writes: hWyShadow
; ================================================================================================================
; C: slides a dialog in. L3 pass: executed in BGB in 2 replay(s) of the organic corpus, modes 1A
; (roms/jp_rev_a/experiments/l3_names/)
HotSpotEd_DialogSlideIn::
    ; 36 steps from the table, one a frame.
    play_sfx1 SFX1_PANEL_CLOSE                    ; $738B
    xor a                                         ; $7392
    ld hl, Slide_WyDeltaTbl                       ; $7393
    ld b, $24                                     ; $7396

    ; One step taken from the window's Y.
jr_003_7398:
    push bc                                       ; $7398
    push hl                                       ; $7399
    ldh a, [hWyShadow]                            ; $739A
    sub [hl]                                      ; $739C
    ldh [hWyShadow], a                            ; $739D
    rst Rst08_WaitVBlank                          ; $739F
    pop hl                                        ; $73A0
    pop bc                                        ; $73A1
    inc hl                                        ; $73A2
    dec b                                         ; $73A3
    jr nz, jr_003_7398                            ; $73A4

    ret                                           ; $73A6



; ================================================================================================================
; HotSpotEd_DrawSoundIcon
; Hot-spot editor: the sound icon of the picker.
; -- cross-references, generated from the code --
; Called by: HotSpotEd_PickerSlideIn, HotSpotEd_PickerSlideOut, Mode1A_State05_PickSound,
;     Mode1A_State06_PickEffect, Mode1A_State07_PickJump, Mode1A_State08_PickConfirm
; Calls: Oam_AddMeta_B01_4000
; Reads: hWyShadow, wHsSelected
; Takes the address of: wHotspotBlock
; ================================================================================================================
; C: L3 pass: executed in BGB in 6 replay(s) of the organic corpus, modes 1A (roms/jp_rev_a/experiments/l3_names/)
HotSpotEd_DrawSoundIcon::
    ; Three pictures: $CB for a sound effect (under $20), $CA for a song, $CD for OFF.
    ld a, [wHsSelected]                           ; $73A7
    ld c, a                                       ; $73AA
    ld b, $00                                     ; $73AB
    ld hl, wHotspotBlock + $f                     ; $73AD
    add hl, bc                                    ; $73B0
    ld e, $ca                                     ; $73B1
    ld a, [hl]                                    ; $73B3
    cp $20                                        ; $73B4
    jr c, jr_003_73be                             ; $73B6

    cp $ff                                        ; $73B8
    jr nz, jr_003_73bf                            ; $73BA

    inc e                                         ; $73BC
    inc e                                         ; $73BD

jr_003_73be:
    inc e                                         ; $73BE

    ; At its column, in the window.
jr_003_73bf:
    ld b, $1f                                     ; $73BF
    ldh a, [hWyShadow]                            ; $73C1
    add $21                                       ; $73C3
    ld c, a                                       ; $73C5
    ld a, e                                       ; $73C6
    call Oam_AddMeta_B01_4000                     ; $73C7
    ret                                           ; $73CA



; ================================================================================================================
; HotSpotEd_DrawEffectIcon
; Hot-spot editor: the effect icon of the picker.
; -- cross-references, generated from the code --
; Called by: HotSpotEd_PickerSlideIn, HotSpotEd_PickerSlideOut, Mode1A_State05_PickSound,
;     Mode1A_State06_PickEffect, Mode1A_State07_PickJump, Mode1A_State08_PickConfirm
; Calls: Oam_AddMeta_B01_4000
; Reads: hWyShadow, wHsSelected
; Takes the address of: wHotspotBlock
; ================================================================================================================
; C: L3 pass: executed in BGB in 6 replay(s) of the organic corpus, modes 1A (roms/jp_rev_a/experiments/l3_names/)
HotSpotEd_DrawEffectIcon::
    ; $CC with an effect, $CD for OFF.
    ld a, [wHsSelected]                           ; $73CB
    ld c, a                                       ; $73CE
    ld b, $00                                     ; $73CF
    ld hl, wHotspotBlock + $14                    ; $73D1
    add hl, bc                                    ; $73D4
    ld e, $cc                                     ; $73D5
    ld a, [hl]                                    ; $73D7
    cp $ff                                        ; $73D8
    jr nz, jr_003_73dd                            ; $73DA

    inc e                                         ; $73DC

    ; At its column, in the window.
jr_003_73dd:
    ld b, $3f                                     ; $73DD
    ldh a, [hWyShadow]                            ; $73DF
    add $21                                       ; $73E1
    ld c, a                                       ; $73E3
    ld a, e                                       ; $73E4
    call Oam_AddMeta_B01_4000                     ; $73E5
    ret                                           ; $73E8



; ================================================================================================================
; HotSpotEd_DrawJumpIcon
; Hot-spot editor: the JUMP icon of the picker.
; -- cross-references, generated from the code --
; Called by: HotSpotEd_PickerSlideIn, HotSpotEd_PickerSlideOut, Mode1A_State05_PickSound,
;     Mode1A_State06_PickEffect, Mode1A_State07_PickJump, Mode1A_State08_PickConfirm
; Calls: Oam_AddMeta_B01_4000
; Reads: hWyShadow, wHsSelected
; Takes the address of: wHotspotBlock
; ================================================================================================================
; C: L3 pass: executed in BGB in 6 replay(s) of the organic corpus, modes 1A (roms/jp_rev_a/experiments/l3_names/)
HotSpotEd_DrawJumpIcon::
    ; $CE with a photo, $CD for OFF.
    ld a, [wHsSelected]                           ; $73E9
    ld c, a                                       ; $73EC
    ld b, $00                                     ; $73ED
    ld hl, wHotspotBlock + $19                    ; $73EF
    add hl, bc                                    ; $73F2
    ld e, $ce                                     ; $73F3
    ld a, [hl]                                    ; $73F5
    cp $ff                                        ; $73F6
    jr nz, jr_003_73fb                            ; $73F8

    dec e                                         ; $73FA

    ; At its column, in the window.
jr_003_73fb:
    ld b, $67                                     ; $73FB
    ldh a, [hWyShadow]                            ; $73FD
    add $21                                       ; $73FF
    ld c, a                                       ; $7401
    ld a, e                                       ; $7402
    call Oam_AddMeta_B01_4000                     ; $7403
    ret                                           ; $7406



; ================================================================================================================
; HotSpotEd_DrawButtonIcon
; Hot-spot editor: the button icon of the picker.
; -- cross-references, generated from the code --
; Called by: HotSpotEd_PickerSlideIn, HotSpotEd_PickerSlideOut, Mode1A_State05_PickSound,
;     Mode1A_State06_PickEffect, Mode1A_State07_PickJump, Mode1A_State08_PickConfirm
; Calls: Oam_AddMeta_B01_4000
; Reads: hFrameCounter, hWyShadow, wPickerButtonAnim
; ================================================================================================================
; C: L3 pass: executed in BGB in 6 replay(s) of the organic corpus, modes 1A (roms/jp_rev_a/experiments/l3_names/)
HotSpotEd_DrawButtonIcon::
    ; 0: the button at rest.
    ld b, $82                                     ; $7407
    ldh a, [hWyShadow]                            ; $7409
    add $18                                       ; $740B
    ld c, a                                       ; $740D
    ld a, [wPickerButtonAnim]                     ; $740E
    and a                                         ; $7411
    jr nz, jr_003_741a                            ; $7412

    ld a, $d2                                     ; $7414
    call Oam_AddMeta_B01_4000                     ; $7416
    ret                                           ; $7419


    ; 1: lit, when the cursor is on it.
jr_003_741a:
    cp $01                                        ; $741A
    jr nz, jr_003_7424                            ; $741C

    ld a, $d3                                     ; $741E
    call Oam_AddMeta_B01_4000                     ; $7420
    ret                                           ; $7423


    ; 2: blinking, a change every 4 frames.
jr_003_7424:
    ldh a, [hFrameCounter]                        ; $7424
    srl a                                         ; $7426
    srl a                                         ; $7428
    and $01                                       ; $742A
    add $d2                                       ; $742C
    call Oam_AddMeta_B01_4000                     ; $742E
    ret                                           ; $7431



; ================================================================================================================
; HotSpotEd_ShowSound
; Hot-spot editor (mode $1A): Shows the number of the chosen sound.
; -- cross-references, generated from the code --
; Called by: HotSpotEd_PickerSlideIn, Mode1A_State05_PickSound
; Calls: HotSpotEd_ShowNumber
; Reads: wHsSelected, wPickerScrollPhase
; Takes the address of: wHotspotBlock
; ================================================================================================================
; C: shows the number of the chosen sound
HotSpotEd_ShowSound::
    ; The number of the spot's sound. While $1F scrolls, nothing is written.
    ld de, $8d30                                  ; $7432
    ld a, [wHsSelected]                           ; $7435
    ld c, a                                       ; $7438
    ld b, $00                                     ; $7439
    ld hl, wHotspotBlock + $f                     ; $743B
    add hl, bc                                    ; $743E
    ld a, [hl]                                    ; $743F
    cp $1f                                        ; $7440
    jr nz, jr_003_744a                            ; $7442

    ld a, [wPickerScrollPhase]                    ; $7444
    and a                                         ; $7447
    jr nz, jr_003_7459                            ; $7448

    ; OFF has no number; a song counts from 1 again.
jr_003_744a:
    ld a, [hl]                                    ; $744A
    cp $ff                                        ; $744B
    jr z, jr_003_7459                             ; $744D

    cp $20                                        ; $744F
    jr c, jr_003_7455                             ; $7451

    sub $20                                       ; $7453

jr_003_7455:
    inc a                                         ; $7455
    call HotSpotEd_ShowNumber                     ; $7456

    ; At the end of a scroll step, the sound is heard.
jr_003_7459:
    ld a, [wPickerScrollPhase]                    ; $7459
    and a                                         ; $745C
    ret nz                                        ; $745D

    jp HotSpotEd_PreviewSound                     ; $745E



; ================================================================================================================
; HotSpotEd_ShowEffect
; Hot-spot editor (mode $1A): Shows the number and icon of the chosen effect.
; -- cross-references, generated from the code --
; Called by: HotSpotEd_PickerSlideIn, Mode1A_State06_PickEffect
; Calls: HotSpotEd_ShowNumber
; Reads: wHsSelected
; Takes the address of: wHotspotBlock
; ================================================================================================================
; C: shows the number and icon of the chosen effect
HotSpotEd_ShowEffect::
    ld de, $8d50                                  ; $7461
    ld a, [wHsSelected]                           ; $7464
    ld c, a                                       ; $7467
    ld b, $00                                     ; $7468
    ld hl, wHotspotBlock + $14                    ; $746A
    add hl, bc                                    ; $746D
    ld a, [hl]                                    ; $746E
    cp $ff                                        ; $746F
    ret z                                         ; $7471

    inc a                                         ; $7472
    call HotSpotEd_ShowNumber                     ; $7473
    jp HotSpotEd_ShowEffect_CopyThumb             ; $7476



; ================================================================================================================
; HotSpotEd_ShowJump
; Hot-spot editor (mode $1A): Shows the chosen jump target.
; -- cross-references, generated from the code --
; Called by: HotSpotEd_PickerSlideIn, Mode1A_State07_PickJump
; Calls: HotSpotEd_ShowNumber, Vram_CopyFromBank
; Reads: wHsSelected
; Takes the address of: wHotspotBlock
; ================================================================================================================
; C: shows the chosen jump target
HotSpotEd_ShowJump::
    ; Photo number + 1; OFF has none.
    farcopy Vram_CopyFromBank, Gfx_1C_5710_HotSpotEd_ShowJump, $8d70, $0010 ; $7479
    ld de, $8d80                                  ; $7487
    ld a, [wHsSelected]                           ; $748A
    ld c, a                                       ; $748D
    ld b, $00                                     ; $748E
    ld hl, wHotspotBlock + $19                    ; $7490
    add hl, bc                                    ; $7493
    ld a, [hl]                                    ; $7494
    cp $ff                                        ; $7495
    jr z, jr_003_749d                             ; $7497

    inc a                                         ; $7499
    call HotSpotEd_ShowNumber                     ; $749A

    ; Then its small picture.
jr_003_749d:
    jp HotSpotEd_ShowJumpThumb                    ; $749D



; ================================================================================================================
; HotSpotEd_ShowNumber
; Hot-spot editor (mode $1A): Two digit tiles from bank 1C.
; -- cross-references, generated from the code --
; Called by: HotSpotEd_ShowEffect, HotSpotEd_ShowJump, HotSpotEd_ShowSound
; Calls: HotSpotEd_CopyNumberTile
; Reads: wPickerScrollPhase
; ================================================================================================================
; C: two digit tiles from bank 1C. L3 pass: executed in BGB in 5 replay(s) of the organic corpus, modes 1A
; (roms/jp_rev_a/experiments/l3_names/)
HotSpotEd_ShowNumber::
    ; The line offset of the scrolling digits, from the scroll phase (from 4 on).
    push af                                       ; $74A0
    ld a, [wPickerScrollPhase]                    ; $74A1
    cp $04                                        ; $74A4
    jr nc, jr_003_74aa                            ; $74A6

    ld a, $04                                     ; $74A8

jr_003_74aa:
    sub $04                                       ; $74AA
    ld b, a                                       ; $74AC
    pop af                                        ; $74AD
    ld c, $00                                     ; $74AE

    ; Tens in C, units in A.
jr_003_74b0:
    cp $0a                                        ; $74B0
    jr c, jr_003_74b9                             ; $74B2

    sub $0a                                       ; $74B4
    inc c                                         ; $74B6
    jr jr_003_74b0                                ; $74B7

    ; The tens scroll only when the units go through 9.
jr_003_74b9:
    push af                                       ; $74B9
    push bc                                       ; $74BA
    cp $09                                        ; $74BB
    jr z, jr_003_74c1                             ; $74BD

    ld b, $00                                     ; $74BF

    ; The tens; the units follow in the next routine.
jr_003_74c1:
    ld a, c                                       ; $74C1
    call HotSpotEd_CopyNumberTile                 ; $74C2
    pop bc                                        ; $74C5
    pop af                                        ; $74C6


; ================================================================================================================
; HotSpotEd_CopyNumberTile
; Hot-spot editor: copies a number tile to VRAM.
; -- cross-references, generated from the code --
; Called by: HotSpotEd_ShowNumber
; Calls: Vram_CopyFromBank
; ================================================================================================================
; C: L3 pass: executed in BGB in 5 replay(s) of the organic corpus, modes 1A (roms/jp_rev_a/experiments/l3_names/)
HotSpotEd_CopyNumberTile::
    swap a                                        ; $74C7
    add b                                         ; $74C9
    ld c, a                                       ; $74CA
    ld b, $00                                     ; $74CB
    ld hl, Gfx_1C_5660_HotSpotEd_CopyNumberTile   ; $74CD
    add hl, bc                                    ; $74D0
    ld a, BANK(Gfx_1C_5660_HotSpotEd_CopyNumberTile) ; $74D1
    ld bc, $0010                                  ; $74D3
    call Vram_CopyFromBank                        ; $74D6
    ret                                           ; $74D9



; ================================================================================================================
; HotSpotEd_ShowEffect_CopyThumb
; Hot-spot editor (mode $1A): Copies the 64-byte effect thumbnail of the current slot ($5760 + 64 x effect id,
; bank $1C) to $8CF0.
; -- cross-references, generated from the code --
; Jumped to from: HotSpotEd_ShowEffect
; Calls: Vram_CopyFromBank
; Reads: wHsSelected
; Takes the address of: wHotspotBlock
; ================================================================================================================
; C: copies the 64-byte effect thumbnail of the current slot ($5760 + 64 x effect id, bank $1C) to $8CF0 (branch
; target; code read)
HotSpotEd_ShowEffect_CopyThumb::
    ; OFF has no picture.
    ld a, [wHsSelected]                           ; $74DA
    ld c, a                                       ; $74DD
    ld b, $00                                     ; $74DE
    ld hl, wHotspotBlock + $14                    ; $74E0
    add hl, bc                                    ; $74E3
    ld a, [hl]                                    ; $74E4
    cp $ff                                        ; $74E5
    ret z                                         ; $74E7

    ; 64 bytes (4 tiles) per effect.
    swap a                                        ; $74E8
    ld c, a                                       ; $74EA
    ld b, $00                                     ; $74EB
    sla c                                         ; $74ED
    rl b                                          ; $74EF
    sla c                                         ; $74F1
    rl b                                          ; $74F3
    ld hl, Gfx_1C_5760_HotSpotEd_ShowEffectIcon   ; $74F5
    add hl, bc                                    ; $74F8
    ld a, BANK(Gfx_1C_5760_HotSpotEd_ShowEffectIcon) ; $74F9
    ld de, $8cf0                                  ; $74FB
    ld bc, $0040                                  ; $74FE
    call Vram_CopyFromBank                        ; $7501
    ret                                           ; $7504



; ================================================================================================================
; HotSpotEd_ShowJumpThumb
; Hot-spot editor (mode $1A): Thumbnail of the jump target.
; -- cross-references, generated from the code --
; Jumped to from: HotSpotEd_ShowJump
; Calls: Photo_GetSramAddress_Far, Vram_CopyFromBank
; Reads: wHsSelected
; Writes: hFarcallAArg
; Takes the address of: wHotspotBlock
; ================================================================================================================
; C: thumbnail of the jump target. L3 pass: executed in BGB in 6 replay(s) of the organic corpus, modes 1A
; (roms/jp_rev_a/experiments/l3_names/)
HotSpotEd_ShowJumpThumb::
    ld a, [wHsSelected]                           ; $7505
    ld c, a                                       ; $7508
    ld b, $00                                     ; $7509

    ; The selected hot spot's jump target; $FF: none.
    ld hl, wHotspotBlock + $19                    ; $750B
    add hl, bc                                    ; $750E
    ld a, [hl]                                    ; $750F
    cp $ff                                        ; $7510
    jr nc, jr_003_7556                            ; $7512

    bit 7, a                                      ; $7514
    jr z, jr_003_751c                             ; $7516

    res 7, a                                      ; $7518
    add $1e                                       ; $751A

jr_003_751c:
    ldh [hFarcallAArg], a                         ; $751C
    farcall Photo_GetSramAddress_Far              ; $751E

    ; The target's thumbnail: $C0 bytes to $8C30, then four 8-byte pieces to $8DA0.
    ld hl, $0e00                                  ; $7526
    add hl, bc                                    ; $7529
    ld de, $8c30                                  ; $752A
    push af                                       ; $752D
    ld bc, $00c0                                  ; $752E
    call Vram_CopyFromBank                        ; $7531
    pop af                                        ; $7534
    ld de, $8da0                                  ; $7535
    ld b, $04                                     ; $7538

jr_003_753a:
    push af                                       ; $753A
    push bc                                       ; $753B
    push de                                       ; $753C
    ld bc, $0008                                  ; $753D
    call Vram_CopyFromBank                        ; $7540
    pop de                                        ; $7543
    ld a, e                                       ; $7544
    add $10                                       ; $7545
    ld e, a                                       ; $7547
    ld a, d                                       ; $7548
    adc $00                                       ; $7549
    ld d, a                                       ; $754B
    ld bc, $0008                                  ; $754C
    add hl, bc                                    ; $754F
    pop bc                                        ; $7550
    pop af                                        ; $7551
    dec b                                         ; $7552
    jr nz, jr_003_753a                            ; $7553

    ret                                           ; $7555


    ; No target: the place-or-delete tiles instead.
jr_003_7556:
    farcopy Vram_CopyFromBank, Gfx_1C_5D60_Mode1A_State04_PlaceOrDelete, $8c30, $00c0 ; $7556
    farcopy Vram_CopyFromBank, Gfx_1C_5E20_Mode1A_State04_PlaceOrDelete, $8da0, $0040 ; $7564
    ret                                           ; $7572



; ================================================================================================================
; HotSpotEd_PickerScroll
; Up / Down held scroll the picker field at HL with a 10-step animation (`wPickerScrollPhase`, `wPickerDir`); at
; the end of a step the value moves by one, wrapping between $FF (OFF) and D - 1. Returns NZ while the phase
; changed, for the caller's redraw.
; -- cross-references, generated from the code --
; Called by: Mode1A_State05_PickSound, Mode1A_State06_PickEffect, Mode1A_State07_PickJump
; Calls: HotSpotEd_PickerScrollStep
; Reads: hKeysHeld, wPickerDir, wPickerScrollPhase
; Writes: wPickerDir, wPickerScrollPhase
; ================================================================================================================
; C: scrolls the value picker while Up / Down is held; Z/NZ
HotSpotEd_PickerScroll::
    ; A held direction starts a scroll, with a sound when none was running.
    ldh a, [hKeysHeld]                            ; $7573
    and PADF_UP | PADF_DOWN                       ; $7575
    jr z, jr_003_7589                             ; $7577

    ld [wPickerDir], a                            ; $7579
    ld a, [wPickerScrollPhase]                    ; $757C
    and a                                         ; $757F
    jr nz, jr_003_7589                            ; $7580

    play_sfx1 SFX1_KEY_UP_DOWN                    ; $7582

    ; One step; the flags of the comparison tell the caller to draw.
jr_003_7589:
    ld a, [wPickerDir]                            ; $7589
    ld b, a                                       ; $758C
    ld a, [wPickerScrollPhase]                    ; $758D
    ld c, a                                       ; $7590
    call HotSpotEd_PickerScrollStep               ; $7591
    cp c                                          ; $7594
    push af                                       ; $7595
    ld [wPickerScrollPhase], a                    ; $7596

    ; Phase 0: the scroll is over.
    and a                                         ; $7599
    jr nz, jr_003_759f                            ; $759A

    ld [wPickerDir], a                            ; $759C

    ; One over the last value: OFF.
jr_003_759f:
    ld a, [hl]                                    ; $759F
    cp d                                          ; $75A0
    jr nz, jr_003_75a7                            ; $75A1

    ld a, $ff                                     ; $75A3
    jr jr_003_75ad                                ; $75A5

    ; One under OFF: the last value.
jr_003_75a7:
    cp $fe                                        ; $75A7
    jr nz, jr_003_75ad                            ; $75A9

    ld a, d                                       ; $75AB
    dec a                                         ; $75AC

jr_003_75ad:
    ld [hl], a                                    ; $75AD
    pop af                                        ; $75AE
    ret                                           ; $75AF



; ================================================================================================================
; HotSpotEd_PickerScrollStep
; Hot-spot editor: one step of the picker's scroll.
; -- cross-references, generated from the code --
; Called by: HotSpotEd_PickerScroll
; ================================================================================================================
; C: L3 pass: executed in BGB in 6 replay(s) of the organic corpus, modes 1A (roms/jp_rev_a/experiments/l3_names/)
HotSpotEd_PickerScrollStep::
    ; Down: the phase goes 0, 18, 16 ... 0; the value changes at the start.
    bit 7, b                                      ; $75B0
    jr z, jr_003_75bb                             ; $75B2

    sub $02                                       ; $75B4
    ret nc                                        ; $75B6

    ld a, $12                                     ; $75B7
    dec [hl]                                      ; $75B9
    ret                                           ; $75BA


    ; Up: 2, 4 ... 18, 0; the value changes at the end.
jr_003_75bb:
    bit 6, b                                      ; $75BB
    ret z                                         ; $75BD

    add $02                                       ; $75BE
    cp $14                                        ; $75C0
    ret nz                                        ; $75C2

    xor a                                         ; $75C3
    inc [hl]                                      ; $75C4
    ret                                           ; $75C5



; ================================================================================================================
; HotSpotEd_DrawArrows
; Hot-spot editor (mode $1A): Arrow sprite of the HotSpotEd pickers: the caller puts the position in BC (the
; effect picker passes x = $3F, y = $78 through `ld bc`); the meta is $CF while no key is held, $D1 while Up
; ($FFA1 bit 6) and $D0 while Down (bit 7) is held, drawn by Oam_AddMeta_B01_4000.
; -- cross-references, generated from the code --
; Called by: Mode1A_State05_PickSound, Mode1A_State06_PickEffect, Mode1A_State07_PickJump
; Calls: Oam_AddMeta_B01_4000
; Reads: hKeysHeld
; ================================================================================================================
; C: arrow sprite of the HotSpotEd pickers: the caller puts the position in BC (the effect picker passes x = $3F, y =
; $78 through `ld bc`); the meta is $CF while no key is held, $D1 while Up ($FFA1 bit 6) and $D0 while Down (bit 7) is
; held, drawn by Oam_AddMeta_B01_4000
HotSpotEd_DrawArrows::
    ldh a, [hKeysHeld]                            ; $75C6
    ld d, a                                       ; $75C8
    ld a, $cf                                     ; $75C9
    bit 7, d                                      ; $75CB
    jr nz, jr_003_75d4                            ; $75CD

    bit 6, d                                      ; $75CF
    jr z, jr_003_75d5                             ; $75D1

    inc a                                         ; $75D3

jr_003_75d4:
    inc a                                         ; $75D4

jr_003_75d5:
    call Oam_AddMeta_B01_4000                     ; $75D5
    ret                                           ; $75D8



; ================================================================================================================
; HotSpotEd_ClearAnim
; Hot-spot editor (mode $1A): Zeroes the pointer animation state.
; -- cross-references, generated from the code --
; Called by: HotSpotEd_PickerSlideOut, Mode1A_State02_Setup
; Takes the address of: wSpriteAnimFrame, wSpriteAnimTick
; ================================================================================================================
; C: zeroes the pointer animation state. L3 pass: executed in BGB in 10 replay(s) of the organic corpus, modes 1A
; (roms/jp_rev_a/experiments/l3_names/)
HotSpotEd_ClearAnim::
    ld hl, wSpriteAnimFrame                       ; $75D9
    ld de, wSpriteAnimTick                        ; $75DC
    xor a                                         ; $75DF
    ld b, $06                                     ; $75E0

jr_003_75e2:
    ld [hl+], a                                   ; $75E2
    ld [de], a                                    ; $75E3
    inc de                                        ; $75E4
    dec b                                         ; $75E5
    jr nz, jr_003_75e2                            ; $75E6

    ret                                           ; $75E8



; ================================================================================================================
; HotSpotEd_PreviewSound
; Hot-spot editor (mode $1A): Plays the chosen sound from the list at 7615.
; -- cross-references, generated from the code --
; Jumped to from: HotSpotEd_ShowSound
; Calls: Snd_PlayFromList
; Reads: wHsSelected
; Takes the address of: wHotspotBlock
; ================================================================================================================
; C: plays the chosen sound from the list at 7615
HotSpotEd_PreviewSound::
    ; OFF: silence.
    ld a, [wHsSelected]                           ; $75E9
    ld c, a                                       ; $75EC
    ld b, $00                                     ; $75ED
    ld hl, wHotspotBlock + $f                     ; $75EF
    add hl, bc                                    ; $75F2
    ld a, [hl]                                    ; $75F3
    cp $ff                                        ; $75F4
    jr nz, jr_003_7600                            ; $75F6

    play_music MUSIC_STOP                         ; $75F8
    ret                                           ; $75FF


    ; A sound effect: the song stops first, one frame before.
jr_003_7600:
    cp $20                                        ; $7600
    jr nc, jr_003_760e                            ; $7602

    play_music MUSIC_STOP                         ; $7604
    push af                                       ; $760B
    rst Rst08_WaitVBlank                          ; $760C
    pop af                                        ; $760D

    ; Effects and songs are in one list.
jr_003_760e:
    ld hl, HotSpotEd_SoundList                    ; $760E
    call Snd_PlayFromList                         ; $7611
    ret                                           ; $7614



; ================================================================================================================
; HotSpotEd_SoundList
; -- cross-references, generated from the code --
; Data: 128 bytes
; Shown on: mode $0C state $04 (Photo grid then the photo with the pointer hand - activate), mode $1A state $04
;     (Select photo / edit the five hot spots - place or delete), mode $1A state $05 (Select photo / edit the five
;     hot spots - pick sound), mode $1A state $09 (Select photo / edit the five hot spots - exit dialog)
; Address taken by: HotSpot_PlayJingle, HotSpotEd_PreviewSound
; ================================================================================================================
; C: list of {sound
HotSpotEd_SoundList::
    db SFX1_HOTSPOT_SOUND_01, SNDCH_SFX1  ; #1
    db SFX1_HOTSPOT_SOUND_02, SNDCH_SFX1  ; #2
    db SFX1_OPTION_CHANGE, SNDCH_SFX1  ; #3
    db SFX1_HOTSPOT_SOUND_04, SNDCH_SFX1  ; #4
    db SFX1_HOTSPOT_SOUND_05, SNDCH_SFX1  ; #5
    db SFX1_COMPOSE_LAYOUT_KEY, SNDCH_SFX1  ; #6
    db SFX1_HOTSPOT_SOUND_07, SNDCH_SFX1  ; #7
    db SFX1_SPACE_FEVER_MENU_PICK_GAME, SNDCH_SFX1  ; #8
    db SFX1_HOTSPOT_SOUND_09, SNDCH_SFX1  ; #9
    db SFX1_PANEL_OPEN_ALIAS_1D, SNDCH_SFX1  ; #10
    db SFX1_CHOOSE, SNDCH_SFX1  ; #11
    db SFX1_HOTSPOT_SOUND_12, SNDCH_SFX1  ; #12
    db SFX1_MAIN_MENU_PAGE_DOWN, SNDCH_SFX1  ; #13
    db SFX1_MAIN_MENU_PAGE_UP, SNDCH_SFX1  ; #14
    db SFX1_DJ_PERFORM_SE_3, SNDCH_SFX1  ; #15
    db SFX1_RUN_JUMP, SNDCH_SFX1  ; #16
    db SFX1_CURSOR_MOVE, SNDCH_SFX1  ; #17
    db SFX1_KEY_LEFT_RIGHT, SNDCH_SFX1  ; #18
    db SFX1_KEY_UP_DOWN, SNDCH_SFX1  ; #19
    db SFX1_KEY_A, SNDCH_SFX1  ; #20
    db SFX3_MAIN_MENU_SHOOT, SNDCH_SFX3  ; #21
    db SFX3_MAIN_MENU_VIEW_ARCADE, SNDCH_SFX3  ; #22
    db SFX3_SHUTTER_SOUND_3, SNDCH_SFX3  ; #23
    db SFX3_SHUTTER_SOUND_2, SNDCH_SFX3  ; #24
    db SFX4_HOTSPOT_SOUND_25, SNDCH_SFX4  ; #25
    db SFX4_LINK_CHOOSE, SNDCH_SFX4  ; #26
    db SFX4_HOTSPOT_SOUND_27, SNDCH_SFX4  ; #27
    db SFX4_HOTSPOT_SOUND_28, SNDCH_SFX4  ; #28
    db SFX4_HOTSPOT_SOUND_29, SNDCH_SFX4  ; #29
    db SFX4_HOTSPOT_SOUND_30, SNDCH_SFX4  ; #30
    db SFX4_HOTSPOT_SOUND_31, SNDCH_SFX4  ; #31
    db SFX4_HOTSPOT_SOUND_32, SNDCH_SFX4  ; #32
    db MUSIC_SLIDESHOW_TUNE_31, SNDCH_MUSIC  ; #33
    db MUSIC_JINGLE, SNDCH_MUSIC  ; #34
    db MUSIC_SLIDESHOW_TUNE_03, SNDCH_MUSIC  ; #35
    db MUSIC_SLIDESHOW_TUNE_04, SNDCH_MUSIC  ; #36
    db MUSIC_SLIDESHOW_TUNE_05, SNDCH_MUSIC  ; #37
    db MUSIC_SLIDESHOW_PLAY_ALIAS_15, SNDCH_MUSIC  ; #38
    db MUSIC_CALIB_SANITY_OK, SNDCH_MUSIC  ; #39
    db MUSIC_SLIDESHOW_TUNE_08, SNDCH_MUSIC  ; #40
    db MUSIC_SLIDESHOW_TUNE_09, SNDCH_MUSIC  ; #41
    db MUSIC_JAMBO_NINTENDO_ALIAS_19, SNDCH_MUSIC  ; #42
    db MUSIC_TIMER_PRINT_OPTIONS_ALIAS_1A, SNDCH_MUSIC  ; #43
    db MUSIC_SLIDESHOW_TUNE_12, SNDCH_MUSIC  ; #44
    db MUSIC_BEETHOVEN_5TH_INTRO, SNDCH_MUSIC  ; #45
    db MUSIC_SLIDESHOW_TUNE_14, SNDCH_MUSIC  ; #46
    db MUSIC_TITLE_ALIAS_1E, SNDCH_MUSIC  ; #47
    db MUSIC_HOTSPOT_SONG_16, SNDCH_MUSIC  ; #48
    db MUSIC_LINK_MENU, SNDCH_MUSIC  ; #49
    db MUSIC_SLIDESHOW_INIT, SNDCH_MUSIC  ; #50
    db MUSIC_ANIMATION_EDITOR, SNDCH_MUSIC  ; #51
    db MUSIC_MAIN_MENU, SNDCH_MUSIC  ; #52
    db MUSIC_BALL_BGM_1, SNDCH_MUSIC  ; #53
    db MUSIC_USER_SCREENS, SNDCH_MUSIC  ; #54
    db MUSIC_SLIDESHOW_TUNE_23, SNDCH_MUSIC  ; #55
    db MUSIC_COMPOSE, SNDCH_MUSIC  ; #56
    db MUSIC_COMMENT_EDITOR, SNDCH_MUSIC  ; #57
    db MUSIC_ALBUM_VIEWER, SNDCH_MUSIC  ; #58
    db MUSIC_OWNER_CARD, SNDCH_MUSIC  ; #59
    db MUSIC_RUN_PICK_CHARACTER, SNDCH_MUSIC  ; #60
    db MUSIC_RUN_RESULT_SETUP, SNDCH_MUSIC  ; #61
    db MUSIC_SPACE_FEVER_BOSS, SNDCH_MUSIC  ; #62
    db MUSIC_RUN_RACE, SNDCH_MUSIC  ; #63
    db MUSIC_BALL_GAME_OVER, SNDCH_MUSIC  ; #64


; ================================================================================================================
; Mode06_LinkMenu
; Mode $06, the LINK menu: PRINT (mode $1B) or TRANSFER (mode $0E); B the main menu. Dispatches on `wState`.
; -- cross-references, generated from the code --
; Reads: wState
; Listed in: Mode_Table
; ================================================================================================================
; C: ACCESS: PRINT / TRANSFER
Mode06_LinkMenu::
    ld a, [wState]                                ; $7695
    rst Rst18_JumpTable                           ; $7698


; ================================================================================================================
; Mode06_StateTable
; -- cross-references, generated from the code --
; Data: 6 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: 3 states, rst $18 table of mode $06
Mode06_StateTable::
    dw Mode06_State00_Init
    dw Mode06_State01_Choose
    dw Mode06_State02_Dispatch


; ================================================================================================================
; Mode06_State00_Init
; LINK menu state 0: the menu (bank $12), the window at X $67, Y $16 with its bouncing animation, a split at line
; $50 (STAT handler 4), the music; the two items' tiles (highlighted for `wLinkMenuCursor`); fade in.
; -- cross-references, generated from the code --
; Calls: LinkMenu_LoadTilesDeselected, LinkMenu_LoadTilesSelected, Mem_CopyFromBank, Pal_FadeIn
; Reads: wLinkMenuCursor
; Writes: hLcdcShadow, hLycShadowSplit1, hScxShadow, hScyShadow, hSplit2Line, hStatHandlerIndex, hWxShadow,
;     hWyShadow (+ 4 more)
; Takes the address of: hStatShadow
; Listed in: Mode06_StateTable
; ================================================================================================================
; C: loads the link menu graphics (bank 12)
Mode06_State00_Init::
    ; The palettes for the fade, the scroll at 0.
    ld a, LCDCF_WIN9C00 | LCDCF_WINON | LCDCF_OBJON | LCDCF_BGON ; $769F
    ldh [hLcdcShadow], a                          ; $76A1
    ld a, DMGPAL_3210_INVERTED                    ; $76A3
    ld [wPaletteTarget], a                        ; $76A5
    ld [wPaletteTarget + $1], a                   ; $76A8
    ld a, $d2                                     ; $76AB
    ld [wPaletteTarget + $2], a                   ; $76AD
    xor a                                         ; $76B0
    ldh [hScxShadow], a                           ; $76B1
    ldh [hScyShadow], a                           ; $76B3

    ; The window's place, its animation from the start.
    ld a, $67                                     ; $76B5
    ldh [hWxShadow], a                            ; $76B7
    ld a, $16                                     ; $76B9
    ldh [hWyShadow], a                            ; $76BB
    xor a                                         ; $76BD
    ld [wSpriteAnimFrame], a                      ; $76BE
    ld [wSpriteAnimTick], a                       ; $76C1

    ; Tiles and maps.
    farcopy Mem_CopyFromBank, Gfx_12_4000_Mode06_State00_Init, $9000, $0800 ; $76C4
    farcopy Mem_CopyFromBank, Gfx_12_4800_Mode06_State00_Init, $8800, $0800 ; $76D2
    farcopy Mem_CopyFromBank, Gfx_12_5000_Mode06_State00_Init, $8000, $0800 ; $76E0
    farcopy Mem_CopyFromBank, Map_23_44C0_Mode06_State00_Init, $9800, $0400 ; $76EE
    farcopy Mem_CopyFromBank, Map_22_6340_Mode06_State00_Init, $9c00, $0400 ; $76FC

    ; The split at line $50.
    ld a, $50                                     ; $770A
    ldh [hLycShadowSplit1], a                     ; $770C
    ldh [hSplit2Line], a                          ; $770E
    ld hl, hStatShadow                            ; $7710
    set 6, [hl]                                   ; $7713
    ld hl, rIE                                    ; $7715
    set 1, [hl]                                   ; $7718
    ld a, $04                                     ; $771A
    ldh [hStatHandlerIndex], a                    ; $771C

    ; The music.
    screen_on                                     ; $771E
    play_music MUSIC_LINK_MENU                    ; $7727

    ; The item without the cursor, then the one with it.
    ld a, [wLinkMenuCursor]                       ; $772E
    push af                                       ; $7731
    xor $01                                       ; $7732
    ld [wLinkMenuCursor], a                       ; $7734
    call LinkMenu_LoadTilesDeselected             ; $7737
    pop af                                        ; $773A
    ld [wLinkMenuCursor], a                       ; $773B
    call LinkMenu_LoadTilesSelected               ; $773E

    ; The fade in.
    call Pal_FadeIn                               ; $7741
    next_state                                    ; $7744
    ret                                           ; $7748



; ================================================================================================================
; Mode06_State01_Choose
; LINK menu state 1: the cursor, Up / Left PRINT, Down / Right TRANSFER, the window animation, the spark; A or B
; ends.
; -- cross-references, generated from the code --
; Calls: LinkMenu_AnimateWindow, LinkMenu_DrawCursor, LinkMenu_DrawSpark, LinkMenu_MoveCursor, Snd_Sfx1
; Reads: hKeysNew
; Writes: wAbResult
; Listed in: Mode06_StateTable
; ================================================================================================================
; C: Up / Down moves between PRINT and TRANSFER
Mode06_State01_Choose::
    ; The three movements of the screen.
    call LinkMenu_DrawCursor                      ; $7749
    call LinkMenu_MoveCursor                      ; $774C
    call LinkMenu_AnimateWindow                   ; $774F
    call LinkMenu_DrawSpark                       ; $7752
    ldh a, [hKeysNew]                             ; $7755
    and PADF_A | PADF_B                           ; $7757
    ret z                                         ; $7759

    ; A or B: kept for the next state, each with its sound.
    ld [wAbResult], a                             ; $775A
    push af                                       ; $775D
    bit 0, a                                      ; $775E
    ld a, SFX1_CHOOSE_B                           ; $7760
    call nz, Snd_Sfx1                             ; $7762
    pop af                                        ; $7765
    push af                                       ; $7766
    bit 1, a                                      ; $7767
    ld a, SFX1_KEY_B                              ; $7769
    call nz, Snd_Sfx1                             ; $776B
    pop af                                        ; $776E
    next_state                                    ; $776F
    ret                                           ; $7773



; ================================================================================================================
; LinkMenu_AnimateWindow
; The window's Y from `LinkMenu_WindowAnimTbl` (Y, duration pairs; a $FF next entry holds the last).
; -- cross-references, generated from the code --
; Called by: Mode06_State01_Choose
; Reads: wSpriteAnimFrame, wSpriteAnimTick
; Writes: hWyShadow, wSpriteAnimFrame, wSpriteAnimTick
; Takes the address of: wSpriteAnimTick
; ================================================================================================================
; C: moves the window Y following the table at 779E. L3 pass: executed in BGB in 9 replay(s) of the organic corpus,
; modes 06 (roms/jp_rev_a/experiments/l3_names/)
LinkMenu_AnimateWindow::
    ; The Y of this step.
    ld a, [wSpriteAnimFrame]                      ; $7774
    sla a                                         ; $7777
    ld c, a                                       ; $7779
    ld b, $00                                     ; $777A
    ld hl, LinkMenu_WindowAnimTbl                 ; $777C
    add hl, bc                                    ; $777F
    ld a, [hl+]                                   ; $7780
    ldh [hWyShadow], a                            ; $7781

    ; Its duration is over: the next step, unless the table ends here.
    ld a, [wSpriteAnimTick]                       ; $7783
    sub [hl]                                      ; $7786
    jr nz, jr_003_7799                            ; $7787

    ld [wSpriteAnimTick], a                       ; $7789
    inc hl                                        ; $778C
    ld a, [hl]                                    ; $778D
    sub $ff                                       ; $778E
    jr z, jr_003_7796                             ; $7790

    ld a, [wSpriteAnimFrame]                      ; $7792
    inc a                                         ; $7795

jr_003_7796:
    ld [wSpriteAnimFrame], a                      ; $7796

    ; One more tick.
jr_003_7799:
    ld hl, wSpriteAnimTick                        ; $7799
    inc [hl]                                      ; $779C
    ret                                           ; $779D



; ================================================================================================================
; LinkMenu_WindowAnimTbl
; -- cross-references, generated from the code --
; Data: 33 bytes
; Shown on: mode $06 state $01 (ACCESS - choose)
; Address taken by: LinkMenu_AnimateWindow
; ================================================================================================================
; C: pairs {wy. L3 pass: read in BGB in 9 replay(s) of the organic corpus, modes 06
; (roms/jp_rev_a/experiments/l3_names/)
LinkMenu_WindowAnimTbl::
    db $16, $05, $17, $06, $18, $08, $19, $09, $1a, $0d, $19, $09, $18, $08, $17, $06
    db $16, $05, $15, $06, $14, $08, $13, $09, $12, $0d, $13, $09, $14, $08, $15, $06
    db $ff


; ================================================================================================================
; Mode06_State02_Dispatch
; LINK menu state 2: B: the main menu. A: the item's mode (`LinkMenu_TargetModeTbl`; a value of `MODE_COUNT` or
; more: the refusal beep and back to state 1), the item blinking 24 frames, screen off.
; -- cross-references, generated from the code --
; Calls: LinkMenu_DrawCursor, LinkMenu_DrawSpark, LinkMenu_LoadTilesDeselected, LinkMenu_LoadTilesSelected,
;     Oam_HideUnused
; Reads: wAbResult, wLinkMenuCursor
; Writes: wMode, wState
; Takes the address of: wState
; Listed in: Mode06_StateTable
; ================================================================================================================
; C: B returns to the main menu (mode 00); A goes to the mode of the item (table 77BF+..)
Mode06_State02_Dispatch::
    ; B: the main menu.
    ld a, [wAbResult]                             ; $77BF
    bit 0, a                                      ; $77C2
    jr nz, jr_003_77e1                            ; $77C4

    ld a, MODE_MAIN_MENU                          ; $77C6
    ld [wMode], a                                 ; $77C8
    set_state STATE_00_INIT                       ; $77CB
    screen_off                                    ; $77D0
    stat_irq_off                                  ; $77D6
    ret                                           ; $77E0


    ; A: the mode of the item.
jr_003_77e1:
    ld a, [wLinkMenuCursor]                       ; $77E1
    ld e, a                                       ; $77E4
    ld d, $00                                     ; $77E5
    ld hl, LinkMenu_TargetModeTbl                 ; $77E7
    add hl, de                                    ; $77EA
    ld a, [hl]                                    ; $77EB
    cp MODE_COUNT                                 ; $77EC
    jr c, jr_003_77fc                             ; $77EE

    ; No mode: a beep, back to the menu.
    play_sfx1 SFX1_BEEP_REFUSED                   ; $77F0
    ld hl, wState                                 ; $77F7
    dec [hl]                                      ; $77FA
    ret                                           ; $77FB


    ; Its first state.
jr_003_77fc:
    ld [wMode], a                                 ; $77FC
    xor a                                         ; $77FF
    ld [wState], a                                ; $7800

    ; The item blinks for 24 frames.
    ld b, $18                                     ; $7803

jr_003_7805:
    push bc                                       ; $7805
    ld a, b                                       ; $7806
    and $03                                       ; $7807
    jr nz, jr_003_7817                            ; $7809

    bit 2, b                                      ; $780B
    jr nz, jr_003_7814                            ; $780D

    call LinkMenu_LoadTilesDeselected             ; $780F
    jr jr_003_7817                                ; $7812

jr_003_7814:
    call LinkMenu_LoadTilesSelected               ; $7814

jr_003_7817:
    call LinkMenu_DrawCursor                      ; $7817
    call LinkMenu_DrawSpark                       ; $781A
    call Oam_HideUnused                           ; $781D
    rst Rst08_WaitVBlank                          ; $7820
    pop bc                                        ; $7821
    dec b                                         ; $7822
    jr nz, jr_003_7805                            ; $7823

    ; Screen off.
    screen_off                                    ; $7825
    stat_irq_off                                  ; $782B
    ret                                           ; $7835



; ================================================================================================================
; LinkMenu_TargetModeTbl
; The modes of PRINT and TRANSFER: $1B, $0E.
; -- cross-references, generated from the code --
; Data: 2 bytes
; Shown on: mode $06 state $02 (ACCESS - dispatch)
; Address taken by: Mode06_State02_Dispatch
; ================================================================================================================
; C: 2 bytes: target mode of PRINT / TRANSFER
LinkMenu_TargetModeTbl::
    db MODE_PRINT_MENU, MODE_LINK_TRANSFER


; ================================================================================================================
; LinkMenu_DrawCursor
; The cursor: sprite list $EE + item at Y $36, X $4A.
; -- cross-references, generated from the code --
; Called by: Mode06_State01_Choose, Mode06_State02_Dispatch
; Calls: Oam_AddMeta_B01_4000
; Reads: wLinkMenuCursor
; ================================================================================================================
; C: L3 pass: executed in BGB in 9 replay(s) of the organic corpus, modes 06 0E 1B
; (roms/jp_rev_a/experiments/l3_names/)
LinkMenu_DrawCursor::
    ld bc, $4a36                                  ; $7838
    ld a, [wLinkMenuCursor]                       ; $783B
    add $ee                                       ; $783E
    call Oam_AddMeta_B01_4000                     ; $7840
    ret                                           ; $7843



; ================================================================================================================
; LinkMenu_MoveCursor
; Up or Left: item 0, Down or Right: item 1 (with repeat and a sound); the tiles of both items swapped.
; -- cross-references, generated from the code --
; Called by: Mode06_State01_Choose
; Calls: LinkMenu_LoadTilesDeselected, LinkMenu_LoadTilesSelected
; Reads: hKeysNewRepeat, wLinkMenuCursor
; Writes: wLinkMenuCursor
; ================================================================================================================
; C
LinkMenu_MoveCursor::
    ; Up or Left: item 0.
    ldh a, [hKeysNewRepeat]                       ; $7844
    ld b, a                                       ; $7846
    ld a, [wLinkMenuCursor]                       ; $7847
    bit 6, b                                      ; $784A
    jr nz, jr_003_7852                            ; $784C

    bit 5, b                                      ; $784E
    jr z, jr_003_785e                             ; $7850

jr_003_7852:
    and a                                         ; $7852
    ret z                                         ; $7853

    play_sfx1 SFX1_KEY_UP_DOWN                    ; $7854
    dec a                                         ; $785B
    jr jr_003_7870                                ; $785C

    ; Down or Right: item 1.
jr_003_785e:
    bit 7, b                                      ; $785E
    jr nz, jr_003_7865                            ; $7860

    bit 4, b                                      ; $7862
    ret z                                         ; $7864

jr_003_7865:
    cp $01                                        ; $7865
    ret z                                         ; $7867

    play_sfx1 SFX1_KEY_UP_DOWN                    ; $7868
    inc a                                         ; $786F

    ; The old item in its normal tiles, the new one in its lit tiles.
jr_003_7870:
    call LinkMenu_LoadTilesDeselected             ; $7870
    ld [wLinkMenuCursor], a                       ; $7873
    call LinkMenu_LoadTilesSelected               ; $7876
    ret                                           ; $7879



; ================================================================================================================
; LinkMenu_DrawSpark
; The spark: a 16-bit position + 3 a frame; drawn ($F0 / $F1 alternating) every 4th step while its high byte is
; below $5D, at X = high byte - 16, Y 3.
; -- cross-references, generated from the code --
; Called by: Mode06_State01_Choose, Mode06_State02_Dispatch
; Calls: Oam_AddMeta_B01_4000
; Reads: hFrameCounter
; Takes the address of: wSweepPos16
; ================================================================================================================
; C: sweeping spark sprite. L3 pass: executed in BGB in 9 replay(s) of the organic corpus, modes 06 0E 1B
; (roms/jp_rev_a/experiments/l3_names/)
LinkMenu_DrawSpark::
    ; The position, 16 bits.
    ld hl, wSweepPos16                            ; $787A
    ld a, [hl]                                    ; $787D
    add $03                                       ; $787E
    ld [hl+], a                                   ; $7880
    ld a, [hl]                                    ; $7881
    adc $00                                       ; $7882
    ld [hl-], a                                   ; $7884

    ; Drawn one frame in four, and only on the visible part of its way.
    and $03                                       ; $7885
    ret nz                                        ; $7887

    ld a, [hl]                                    ; $7888
    cp $5d                                        ; $7889
    ret nc                                        ; $788B

    ; Two pictures in turn.
    sub $10                                       ; $788C
    ld b, a                                       ; $788E
    ld c, $03                                     ; $788F
    ldh a, [hFrameCounter]                        ; $7891
    and $01                                       ; $7893
    add $f0                                       ; $7895
    call Oam_AddMeta_B01_4000                     ; $7897
    ret                                           ; $789A



; ================================================================================================================
; LinkMenu_LoadTilesSelected
; LINK menu: the highlight tiles of the selected item.
; -- cross-references, generated from the code --
; Called by: LinkMenu_MoveCursor, Mode06_State00_Init, Mode06_State02_Dispatch
; Calls: Vram_CopyFromBank
; Reads: wLinkMenuCursor
; ================================================================================================================
; C: highlight tiles of the selected item. L3 pass: executed in BGB in 9 replay(s) of the organic corpus, modes 06 0E
; 1B (roms/jp_rev_a/experiments/l3_names/)
LinkMenu_LoadTilesSelected::
    push af                                       ; $789B
    ld a, [wLinkMenuCursor]                       ; $789C
    and a                                         ; $789F
    jr nz, jr_003_78b2                            ; $78A0

    farcopy Vram_CopyFromBank, Gfx_12_48B0_LinkMenu_LoadTilesSelected, $88b0, $00f0 ; $78A2
    jr jr_003_78c0                                ; $78B0

jr_003_78b2:
    farcopy Vram_CopyFromBank, Gfx_12_4B30_LinkMenu_LoadTilesSelected, $89a0, $00a0 ; $78B2

jr_003_78c0:
    pop af                                        ; $78C0
    ret                                           ; $78C1



; ================================================================================================================
; LinkMenu_LoadTilesDeselected
; LINK menu: the normal tiles of the item left.
; -- cross-references, generated from the code --
; Called by: LinkMenu_MoveCursor, Mode06_State00_Init, Mode06_State02_Dispatch
; Calls: Vram_CopyFromBank
; Reads: wLinkMenuCursor
; ================================================================================================================
; C: L3 pass: executed in BGB in 9 replay(s) of the organic corpus, modes 06 0E 1B
; (roms/jp_rev_a/experiments/l3_names/)
LinkMenu_LoadTilesDeselected::
    push af                                       ; $78C2
    ld a, [wLinkMenuCursor]                       ; $78C3
    and a                                         ; $78C6
    jr nz, jr_003_78d9                            ; $78C7

    farcopy Vram_CopyFromBank, Gfx_12_4A40_LinkMenu_LoadTilesDeselected, $88b0, $00f0 ; $78C9
    jr jr_003_78e7                                ; $78D7

jr_003_78d9:
    farcopy Vram_CopyFromBank, Gfx_12_49A0_LinkMenu_LoadTilesDeselected, $89a0, $00a0 ; $78D9

jr_003_78e7:
    pop af                                        ; $78E7
    ret                                           ; $78E8



; ================================================================================================================
; Mode0B_ShowMenu
; Mode $0B, the SHOW menu: SLIDE SHOW (mode $0D), ANIMATION (the player, mode $13), HOT-SPOT (mode $0C); B the
; VIEW menu. Dispatches on `wState`.
; -- cross-references, generated from the code --
; Reads: wState
; Listed in: Mode_Table
; ================================================================================================================
; C: SLIDE SHOW / ANIMATION / HOT-SPOT
Mode0B_ShowMenu::
    ld a, [wState]                                ; $78E9
    rst Rst18_JumpTable                           ; $78EC


; ================================================================================================================
; Mode0B_StateTable
; -- cross-references, generated from the code --
; Data: 6 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: 3 states, rst $18 table of mode $0B
Mode0B_StateTable::
    dw Mode0B_State00_Init
    dw Mode0B_State01_Choose
    dw Mode0B_State02_Dispatch


; ================================================================================================================
; Mode0B_State00_Init
; SHOW menu state 0: loads the menu (bank $16) and the highlight tiles.
; -- cross-references, generated from the code --
; Calls: Mem_CopyFromBank, Pal_FadeIn, ShowMenu_LoadHighlightTiles
; Writes: hLcdcShadow, hScxShadow, hScyShadow, wPaletteTarget, wSpriteAnimFrame, wSpriteAnimTick
; Listed in: Mode0B_StateTable
; ================================================================================================================
; C: loads the show menu graphics (bank 16)
Mode0B_State00_Init::
    ; Display, palettes, scroll, cursor animation.
    ld a, LCDCF_WIN9C00 | LCDCF_OBJON | LCDCF_BGON ; $78F3
    ldh [hLcdcShadow], a                          ; $78F5
    ld a, DMGPAL_0123_NORMAL                      ; $78F7
    ld [wPaletteTarget], a                        ; $78F9
    ld a, $d2                                     ; $78FC
    ld [wPaletteTarget + $1], a                   ; $78FE
    ld [wPaletteTarget + $2], a                   ; $7901
    xor a                                         ; $7904
    ldh [hScxShadow], a                           ; $7905
    ldh [hScyShadow], a                           ; $7907
    ld [wSpriteAnimFrame], a                      ; $7909
    ld [wSpriteAnimTick], a                       ; $790C

    ; The menu's tiles and map.
    farcopy Mem_CopyFromBank, Gfx_16_4000_Mode0B_State00_Init, $9000, $0800 ; $790F
    farcopy Mem_CopyFromBank, Gfx_16_4800_Mode0B_State00_Init, $8800, $0800 ; $791D
    farcopy Mem_CopyFromBank, Gfx_16_5000_Mode0B_State00_Init, $8000, $0800 ; $792B
    farcopy Mem_CopyFromBank, Map_23_7B00_Mode0B_State00_Init, $9800, $0240 ; $7939
    screen_on                                     ; $7947
    play_music MUSIC_SHOW_MENU                    ; $7950

    ; The highlight on the item last chosen.
    call Pal_FadeIn                               ; $7957
    call ShowMenu_LoadHighlightTiles              ; $795A
    next_state                                    ; $795D
    ret                                           ; $7961



; ================================================================================================================
; Mode0B_State01_Choose
; SHOW menu state 1: Up / Down over the 3 items, the cursor; A or B ends.
; -- cross-references, generated from the code --
; Calls: ShowMenu_DrawCursor, ShowMenu_MoveCursor, Snd_Sfx1
; Reads: hKeysNew
; Writes: wAbResult
; Listed in: Mode0B_StateTable
; ================================================================================================================
; C: Up / Down moves the cursor (3 items)
Mode0B_State01_Choose::
    ; Until A or B.
    call ShowMenu_MoveCursor                      ; $7962
    call ShowMenu_DrawCursor                      ; $7965
    ldh a, [hKeysNew]                             ; $7968
    and PADF_A | PADF_B                           ; $796A
    ret z                                         ; $796C

    ; The key, kept for the next state, with its sound.
    ld [wAbResult], a                             ; $796D
    push af                                       ; $7970
    bit 0, a                                      ; $7971
    ld a, SFX1_CHOOSE_D                           ; $7973
    call nz, Snd_Sfx1                             ; $7975
    pop af                                        ; $7978
    push af                                       ; $7979
    bit 1, a                                      ; $797A
    ld a, SFX1_KEY_B                              ; $797C
    call nz, Snd_Sfx1                             ; $797E
    pop af                                        ; $7981
    next_state                                    ; $7982
    ret                                           ; $7986



; ================================================================================================================
; Mode0B_State02_Dispatch
; SHOW menu state 2: B: the VIEW menu (mode $02). A: the item's mode (`ShowMenu_TargetModeTbl`), the item blinking
; 24 frames, screen off.
; -- cross-references, generated from the code --
; Calls: Oam_HideUnused, ShowMenu_DrawCursor, ShowMenu_LoadHighlightTiles, ShowMenu_LoadNormalTiles
; Reads: wAbResult, wShowMenuCursor
; Writes: wMode, wState
; Takes the address of: wState
; Listed in: Mode0B_StateTable
; ================================================================================================================
; C: B returns to the view menu (mode 02); A goes to the mode of the item (table 79E0)
Mode0B_State02_Dispatch::
    ; B: the VIEW menu.
    ld a, [wAbResult]                             ; $7987
    bit 0, a                                      ; $798A
    jr nz, jr_003_799f                            ; $798C

    ld a, MODE_VIEW_MENU                          ; $798E
    ld [wMode], a                                 ; $7990
    set_state STATE_02_INIT                       ; $7993
    screen_off                                    ; $7998
    ret                                           ; $799E


    ; A: the mode of the item.
jr_003_799f:
    ld a, [wShowMenuCursor]                       ; $799F
    ld e, a                                       ; $79A2
    ld d, $00                                     ; $79A3
    ld hl, ShowMenu_TargetModeTbl                 ; $79A5
    add hl, de                                    ; $79A8
    ld a, [hl]                                    ; $79A9
    cp MODE_NONE                                  ; $79AA
    jr nz, jr_003_79b3                            ; $79AC

    ; No mode: back to the menu.
    ld hl, wState                                 ; $79AE
    dec [hl]                                      ; $79B1
    ret                                           ; $79B2


    ; Its first state.
jr_003_79b3:
    ld [wMode], a                                 ; $79B3
    xor a                                         ; $79B6
    ld [wState], a                                ; $79B7

    ; The item blinks for 24 frames.
    ld b, $18                                     ; $79BA

jr_003_79bc:
    push bc                                       ; $79BC
    ld a, b                                       ; $79BD
    and $03                                       ; $79BE
    jr nz, jr_003_79ce                            ; $79C0

    bit 2, b                                      ; $79C2
    jr nz, jr_003_79cb                            ; $79C4

    call ShowMenu_LoadNormalTiles                 ; $79C6
    jr jr_003_79ce                                ; $79C9

jr_003_79cb:
    call ShowMenu_LoadHighlightTiles              ; $79CB

jr_003_79ce:
    call ShowMenu_DrawCursor                      ; $79CE
    call Oam_HideUnused                           ; $79D1
    rst Rst08_WaitVBlank                          ; $79D4
    pop bc                                        ; $79D5
    dec b                                         ; $79D6
    jr nz, jr_003_79bc                            ; $79D7

    ; Screen off.
    screen_off                                    ; $79D9
    ret                                           ; $79DF



; ================================================================================================================
; ShowMenu_TargetModeTbl
; The modes of the three items: $0D (slide show), $13 (animation player), $0C (hot-spot viewer).
; -- cross-references, generated from the code --
; Data: 3 bytes
; Shown on: mode $0B state $02 (SLIDE SHOW / ANIMATION / HOT-SPOT - dispatch)
; Address taken by: Mode0B_State02_Dispatch
; ================================================================================================================
; C: 3 bytes: target mode of the three items ($FF = none)
ShowMenu_TargetModeTbl::
    db MODE_SLIDE_SHOW, MODE_ANIMATION_PLAYER, MODE_HOT_SPOT_VIEWER


; ================================================================================================================
; ShowMenu_DrawCursor
; SHOW menu: the cursor sprite.
; -- cross-references, generated from the code --
; Called by: Mode0B_State01_Choose, Mode0B_State02_Dispatch
; Calls: Oam_AddMeta_B01_4000
; Reads: wShowMenuCursor, wSpriteAnimFrame, wSpriteAnimTick
; Writes: wSpriteAnimFrame, wSpriteAnimTick
; Takes the address of: wSpriteAnimTick
; ================================================================================================================
; C: L3 pass: not reached by the 206 BGB replays; executed in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz)
ShowMenu_DrawCursor::
    ; The row by item, the picture by frame.
    ld a, [wShowMenuCursor]                       ; $79E3
    ld e, a                                       ; $79E6
    ld d, $00                                     ; $79E7
    ld hl, ShowMenu_DrawCursor_Tbl7A21            ; $79E9
    add hl, de                                    ; $79EC
    ld c, [hl]                                    ; $79ED
    ld b, $02                                     ; $79EE
    ld a, [wSpriteAnimFrame]                      ; $79F0
    sla a                                         ; $79F3
    ld e, a                                       ; $79F5
    ld hl, ShowMenu_DrawCursor_Tbl7A24            ; $79F6
    add hl, de                                    ; $79F9
    ld a, [hl+]                                   ; $79FA
    push hl                                       ; $79FB
    call Oam_AddMeta_B01_4000                     ; $79FC

    ; Its duration is over: the next of 2 frames, unless the table ends here.
    pop hl                                        ; $79FF
    ld a, [wSpriteAnimTick]                       ; $7A00
    cp [hl]                                       ; $7A03
    jr nz, jr_003_7a1c                            ; $7A04

    inc hl                                        ; $7A06
    ld a, [hl]                                    ; $7A07
    sub $ff                                       ; $7A08
    jr z, jr_003_7a15                             ; $7A0A

    ld a, [wSpriteAnimFrame]                      ; $7A0C
    inc a                                         ; $7A0F
    cp $02                                        ; $7A10
    jr nz, jr_003_7a15                            ; $7A12

    xor a                                         ; $7A14

jr_003_7a15:
    ld [wSpriteAnimFrame], a                      ; $7A15
    xor a                                         ; $7A18
    ld [wSpriteAnimTick], a                       ; $7A19

    ; One more tick.
jr_003_7a1c:
    ld hl, wSpriteAnimTick                        ; $7A1C
    inc [hl]                                      ; $7A1F
    ret                                           ; $7A20



; ================================================================================================================
; ShowMenu_DrawCursor_Tbl7A21
; -- cross-references, generated from the code --
; Data: 3 bytes
; Shown on: mode $0B state $01 (SLIDE SHOW / ANIMATION / HOT-SPOT - choose), mode $0B state $02 (SLIDE SHOW /
;     ANIMATION / HOT-SPOT - dispatch)
; Address taken by: ShowMenu_DrawCursor
; ================================================================================================================
; C: auto: 3 bytes, bytes; referenced by ShowMenu_DrawCursor. L3 pass: not reached by the 206 BGB replays; read in the
; organic runs of the core emulator (coverage/results/merged_state/cov.npz, first read in mode 0B)
ShowMenu_DrawCursor_Tbl7A21::
    db $4c, $64, $7c


; ================================================================================================================
; ShowMenu_DrawCursor_Tbl7A24
; -- cross-references, generated from the code --
; Data: 11 bytes
; Shown on: mode $0B state $01 (SLIDE SHOW / ANIMATION / HOT-SPOT - choose), mode $0B state $02 (SLIDE SHOW /
;     ANIMATION / HOT-SPOT - dispatch)
; Address taken by: ShowMenu_DrawCursor
; ================================================================================================================
; C: auto: 11 bytes, bytes; referenced by ShowMenu_DrawCursor. L3 pass: not reached by the 206 BGB replays; read in
; the organic runs of the core emulator (coverage/results/merged_state/cov.npz, first read in mode 0B)
ShowMenu_DrawCursor_Tbl7A24::
    db $d7, $04, $d8, $04, $d9, $05, $da, $04, $db, $03, $ff


; ================================================================================================================
; ShowMenu_MoveCursor
; Up: item - 1, Down: item + 1 (0-2, no wrap, with repeat and a sound); the item rows' tiles swapped (3 map rows
; of 32 bytes at $9900 + item x $60).
; -- cross-references, generated from the code --
; Called by: Mode0B_State01_Choose
; Calls: ShowMenu_LoadHighlightTiles, ShowMenu_LoadNormalTiles
; Reads: hKeysNewRepeat, wShowMenuCursor
; Writes: wShowMenuCursor, wSpriteAnimFrame
; ================================================================================================================
; C
ShowMenu_MoveCursor::
    ; Up.
    ldh a, [hKeysNewRepeat]                       ; $7A2F
    ld b, a                                       ; $7A31
    ld a, [wShowMenuCursor]                       ; $7A32
    bit 6, b                                      ; $7A35
    jr z, jr_003_7a45                             ; $7A37

    and a                                         ; $7A39
    ret z                                         ; $7A3A

    play_sfx1 SFX1_KEY_UP_DOWN                    ; $7A3B
    dec a                                         ; $7A42
    jr jr_003_7a53                                ; $7A43

    ; Down.
jr_003_7a45:
    bit 7, b                                      ; $7A45
    ret z                                         ; $7A47

    cp $02                                        ; $7A48
    ret z                                         ; $7A4A

    play_sfx1 SFX1_KEY_UP_DOWN                    ; $7A4B
    inc a                                         ; $7A52

    ; The old row in its normal tiles, the new one in its lit tiles; the cursor plays its arrival frame.
jr_003_7a53:
    call ShowMenu_LoadNormalTiles                 ; $7A53
    ld [wShowMenuCursor], a                       ; $7A56
    call ShowMenu_LoadHighlightTiles              ; $7A59
    ld a, $02                                     ; $7A5C
    ld [wSpriteAnimFrame], a                      ; $7A5E
    ret                                           ; $7A61



; ================================================================================================================
; ShowMenu_LoadHighlightTiles
; SHOW menu: the highlight tiles of the selected item.
; -- cross-references, generated from the code --
; Called by: Mode0B_State00_Init, Mode0B_State02_Dispatch, ShowMenu_MoveCursor
; Calls: Vram_CopyFromBank
; Reads: wShowMenuCursor
; ================================================================================================================
; C: L3 pass: not reached by the 206 BGB replays; executed in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz)
ShowMenu_LoadHighlightTiles::
    ; Item x $60 (3 map rows), the same offset in the map and in ROM.
    push af                                       ; $7A62
    ld a, [wShowMenuCursor]                       ; $7A63
    sla a                                         ; $7A66
    ld c, a                                       ; $7A68
    sla a                                         ; $7A69
    add c                                         ; $7A6B
    swap a                                        ; $7A6C
    ld c, a                                       ; $7A6E
    ld b, $00                                     ; $7A6F
    ld hl, $9900                                  ; $7A71
    add hl, bc                                    ; $7A74
    push hl                                       ; $7A75
    ld hl, Map_23_7D60_ShowMenu_LoadHighlightTiles ; $7A76
    add hl, bc                                    ; $7A79
    ld a, BANK(Map_23_7D60_ShowMenu_LoadHighlightTiles) ; $7A7A
    pop de                                        ; $7A7C
    ld bc, $0060                                  ; $7A7D
    call Vram_CopyFromBank                        ; $7A80
    pop af                                        ; $7A83
    ret                                           ; $7A84



; ================================================================================================================
; ShowMenu_LoadNormalTiles
; SHOW menu: the normal tiles of an item.
; -- cross-references, generated from the code --
; Called by: Mode0B_State02_Dispatch, ShowMenu_MoveCursor
; Calls: Vram_CopyFromBank
; Reads: wShowMenuCursor
; ================================================================================================================
; C: L3 pass: not reached by the 206 BGB replays; executed in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz)
ShowMenu_LoadNormalTiles::
    ; Item x $60 (3 map rows), the same offset in the map and in ROM.
    push af                                       ; $7A85
    ld a, [wShowMenuCursor]                       ; $7A86
    sla a                                         ; $7A89
    ld c, a                                       ; $7A8B
    sla a                                         ; $7A8C
    add c                                         ; $7A8E
    swap a                                        ; $7A8F
    ld c, a                                       ; $7A91
    ld b, $00                                     ; $7A92
    ld hl, $9900                                  ; $7A94
    add hl, bc                                    ; $7A97
    push hl                                       ; $7A98
    ld hl, Map_23_7C00_ShowMenu_LoadNormalTiles   ; $7A99
    add hl, bc                                    ; $7A9C
    ld a, BANK(Map_23_7C00_ShowMenu_LoadNormalTiles) ; $7A9D
    pop de                                        ; $7A9F
    ld bc, $0060                                  ; $7AA0
    call Vram_CopyFromBank                        ; $7AA3
    pop af                                        ; $7AA6
    ret                                           ; $7AA7



; ================================================================================================================
; Mode04_DoodleMenu
; Mode $04, the DOODLE menu: STAMP (mode $11) or PAINT (mode $10); B back to the main menu, or to the SHUTTERBUG
; menu when opened from it (`wDoodleFromShutterbug`). Dispatches on `wState`.
; -- cross-references, generated from the code --
; Reads: wState
; Listed in: Mode_Table
; ================================================================================================================
; C: STAMP / PAINT tool pick
Mode04_DoodleMenu::
    ld a, [wState]                                ; $7AA8
    rst Rst18_JumpTable                           ; $7AAB


; ================================================================================================================
; Mode04_StateTable
; -- cross-references, generated from the code --
; Data: 6 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: 3 states, rst $18 table of mode $04
Mode04_StateTable::
    dw Mode04_State00_Init
    dw Mode04_State01_Choose
    dw Mode04_State02_Dispatch


; ================================================================================================================
; Mode04_State00_Init
; Doodle menu state 0: loads the menu (bank $15).
; -- cross-references, generated from the code --
; Calls: Mem_CopyFromBank, Pal_FadeIn
; Writes: hLcdcShadow, hScxShadow, hScyShadow, wBlinkHold, wPaletteTarget
; Listed in: Mode04_StateTable
; ================================================================================================================
; C: loads the doodle menu graphics (bank 15)
Mode04_State00_Init::
    ; Display, palettes, scroll.
    ld a, LCDCF_WIN9C00 | LCDCF_OBJON | LCDCF_BGON ; $7AB2
    ldh [hLcdcShadow], a                          ; $7AB4
    ld a, DMGPAL_0123_NORMAL                      ; $7AB6
    ld [wPaletteTarget], a                        ; $7AB8
    ld [wPaletteTarget + $1], a                   ; $7ABB
    ld a, $d2                                     ; $7ABE
    ld [wPaletteTarget + $2], a                   ; $7AC0
    xor a                                         ; $7AC3
    ldh [hScxShadow], a                           ; $7AC4
    ldh [hScyShadow], a                           ; $7AC6

    ; The menu's tiles and map.
    xor a                                         ; $7AC8
    ld [wBlinkHold], a                            ; $7AC9
    farcopy Mem_CopyFromBank, Gfx_15_5700_Mode04_State00_Init, $9000, $0800 ; $7ACC
    farcopy Mem_CopyFromBank, Gfx_15_5F00_Mode04_State00_Init, $8800, $0800 ; $7ADA
    farcopy Mem_CopyFromBank, Gfx_15_6700_Mode04_State00_Init, $8000, $0800 ; $7AE8
    farcopy Mem_CopyFromBank, Map_27_4870_Mode04_State00_Init, $9800, $0240 ; $7AF6

    ; Music and fade in.
    screen_on                                     ; $7B04
    play_music MUSIC_DOODLE_MENU                  ; $7B0D
    call Pal_FadeIn                               ; $7B14
    next_state                                    ; $7B17
    ret                                           ; $7B1B



; ================================================================================================================
; Mode04_State01_Choose
; Doodle menu state 1: Left / Right move between STAMP and PAINT.
; -- cross-references, generated from the code --
; Calls: DoodleMenu_DrawBlinker, DoodleMenu_DrawCursor, DoodleMenu_MoveCursor
; Reads: hKeysNew
; Writes: wAbResult
; Listed in: Mode04_StateTable
; ================================================================================================================
; C: Left / Right moves between STAMP and PAINT
Mode04_State01_Choose::
    call DoodleMenu_DrawCursor                    ; $7B1C
    call DoodleMenu_MoveCursor                    ; $7B1F
    call DoodleMenu_DrawBlinker                   ; $7B22
    ldh a, [hKeysNew]                             ; $7B25
    and PADF_A | PADF_B                           ; $7B27
    ret z                                         ; $7B29

    ld [wAbResult], a                             ; $7B2A
    next_state                                    ; $7B2D
    ret                                           ; $7B31



; ================================================================================================================
; Mode04_State02_Dispatch
; Doodle menu state 2: B: the main menu or the SHUTTERBUG menu (mode $16). A: the tool's mode
; (`DoodleMenu_TargetModeTbl`); opened from SHUTTERBUG, it starts at the tool's photo set-up (`wAbResult` 1, state
; 2) instead of its photo picker.
; -- cross-references, generated from the code --
; Reads: wAbResult, wDoodleFromShutterbug, wDoodleMenuCursor
; Writes: wAbResult, wMode, wState
; Takes the address of: wState
; Listed in: Mode04_StateTable
; ================================================================================================================
; C: B returns to the main menu (or the shoot menu when launched from there); A goes to the tool mode (table 7B8E)
Mode04_State02_Dispatch::
    ; B: back to the menu that opened this one.
    ld a, [wAbResult]                             ; $7B32
    bit 0, a                                      ; $7B35
    jr nz, jr_003_7b5b                            ; $7B37

    screen_off                                    ; $7B39
    ld a, [wDoodleFromShutterbug]                 ; $7B3F
    and a                                         ; $7B42
    jr nz, jr_003_7b50                            ; $7B43

    ld a, MODE_MAIN_MENU                          ; $7B45
    ld [wMode], a                                 ; $7B47
    set_state STATE_00_INIT                       ; $7B4A
    ret                                           ; $7B4F


jr_003_7b50:
    ld a, MODE_SHUTTERBUG_MAGIC                   ; $7B50
    ld [wMode], a                                 ; $7B52
    set_state STATE_16_REDRAW                     ; $7B55
    ret                                           ; $7B5A


    ; A: the tool's mode; an entry past the last mode would mean "not built": back to the choice.
jr_003_7b5b:
    ld a, [wDoodleMenuCursor]                     ; $7B5B
    ld e, a                                       ; $7B5E
    ld d, $00                                     ; $7B5F
    ld hl, DoodleMenu_TargetModeTbl               ; $7B61
    add hl, de                                    ; $7B64
    ld a, [hl]                                    ; $7B65
    cp MODE_COUNT                                 ; $7B66
    jr c, jr_003_7b6f                             ; $7B68

    ld hl, wState                                 ; $7B6A
    dec [hl]                                      ; $7B6D
    ret                                           ; $7B6E


    ; From the main menu, the tool starts with its photo picker.
jr_003_7b6f:
    ld [wMode], a                                 ; $7B6F
    screen_off                                    ; $7B72
    ld a, [wDoodleFromShutterbug]                 ; $7B78
    and a                                         ; $7B7B
    jr nz, jr_003_7b83                            ; $7B7C

    xor a                                         ; $7B7E
    ld [wState], a                                ; $7B7F
    ret                                           ; $7B82


    ; From SHUTTERBUG, at its photo set-up.
jr_003_7b83:
    ld a, $01                                     ; $7B83
    ld [wAbResult], a                             ; $7B85
    set_state STATE_04_DISPATCH                   ; $7B88
    ret                                           ; $7B8D



; ================================================================================================================
; DoodleMenu_TargetModeTbl
; The modes of the two tools: $11 (STAMP), $10 (PAINT).
; -- cross-references, generated from the code --
; Data: 2 bytes
; Shown on: mode $04 state $02 (STAMP / PAINT tool pick - dispatch)
; Address taken by: Mode04_State02_Dispatch
; ================================================================================================================
; C: 2 bytes: target mode of STAMP / PAINT
DoodleMenu_TargetModeTbl::
    db MODE_STAMP, MODE_PAINT


; ================================================================================================================
; DoodleMenu_DrawCursor
; Doodle menu: the cursor sprite.
; -- cross-references, generated from the code --
; Called by: Mode04_State01_Choose
; Calls: Oam_AddMeta_B01_4000
; Reads: hFrameCounter, wBlinkHold, wDoodleMenuCursor
; Writes: wBlinkHold
; ================================================================================================================
; C: L3 pass: executed in BGB in 35 replay(s) of the organic corpus, modes 04 (roms/jp_rev_a/experiments/l3_names/)
DoodleMenu_DrawCursor::
    ; For a while after a move the cursor blinks, 8 frames on, 8 off.
    ld a, [wBlinkHold]                            ; $7B90
    and a                                         ; $7B93
    jr z, jr_003_7b9f                             ; $7B94

    dec a                                         ; $7B96
    ld [wBlinkHold], a                            ; $7B97
    ldh a, [hFrameCounter]                        ; $7B9A
    bit 3, a                                      ; $7B9C
    ret z                                         ; $7B9E

    ; Two pictures, one per item, both with the same origin.
jr_003_7b9f:
    ld bc, $5030                                  ; $7B9F
    ld a, [wDoodleMenuCursor]                     ; $7BA2
    add $f2                                       ; $7BA5
    call Oam_AddMeta_B01_4000                     ; $7BA7
    ret                                           ; $7BAA



; ================================================================================================================
; DoodleMenu_MoveCursor
; Up or Right: STAMP, Down or Left: PAINT (with repeat and a sound); the cursor blinks for 32 frames after a move.
; -- cross-references, generated from the code --
; Called by: Mode04_State01_Choose
; Reads: hKeysNewRepeat, wDoodleMenuCursor
; Writes: wBlinkHold, wDoodleMenuCursor
; ================================================================================================================
; C
DoodleMenu_MoveCursor::
    ; Up or Right: STAMP.
    ldh a, [hKeysNewRepeat]                       ; $7BAB
    ld b, a                                       ; $7BAD
    ld a, [wDoodleMenuCursor]                     ; $7BAE
    bit 6, b                                      ; $7BB1
    jr nz, jr_003_7bb9                            ; $7BB3

    bit 4, b                                      ; $7BB5
    jr z, jr_003_7bc5                             ; $7BB7

jr_003_7bb9:
    and a                                         ; $7BB9
    ret z                                         ; $7BBA

    play_sfx1 SFX1_KEY_UP_DOWN                    ; $7BBB
    dec a                                         ; $7BC2
    jr jr_003_7bd7                                ; $7BC3

    ; Down or Left: PAINT.
jr_003_7bc5:
    bit 7, b                                      ; $7BC5
    jr nz, jr_003_7bcc                            ; $7BC7

    bit 5, b                                      ; $7BC9
    ret z                                         ; $7BCB

jr_003_7bcc:
    cp $01                                        ; $7BCC
    ret z                                         ; $7BCE

    play_sfx1 SFX1_KEY_UP_DOWN                    ; $7BCF
    inc a                                         ; $7BD6

    ; The new item, and the time of its blinking.
jr_003_7bd7:
    ld [wDoodleMenuCursor], a                     ; $7BD7
    ld a, $20                                     ; $7BDA
    ld [wBlinkHold], a                            ; $7BDC
    ret                                           ; $7BDF



; ================================================================================================================
; DoodleMenu_DrawBlinker
; Doodle menu: the blinking sprite.
; -- cross-references, generated from the code --
; Called by: Mode04_State01_Choose
; Calls: Oam_AddMeta_B01_4000
; Reads: hFrameCounter, wDoodleMenuCursor
; ================================================================================================================
; C: L3 pass: executed in BGB in 35 replay(s) of the organic corpus, modes 04 (roms/jp_rev_a/experiments/l3_names/)
DoodleMenu_DrawBlinker::
    ; 16 frames in 32, beside the chosen item.
    ldh a, [hFrameCounter]                        ; $7BE0
    bit 4, a                                      ; $7BE2
    ret z                                         ; $7BE4

    ld a, [wDoodleMenuCursor]                     ; $7BE5
    and a                                         ; $7BE8
    jr nz, jr_003_7bf4                            ; $7BE9

    ld bc, $0341                                  ; $7BEB
    ld a, $f4                                     ; $7BEE
    call Oam_AddMeta_B01_4000                     ; $7BF0
    ret                                           ; $7BF3


jr_003_7bf4:
    ld bc, $9441                                  ; $7BF4
    ld a, $f5                                     ; $7BF7
    call Oam_AddMeta_B01_4000                     ; $7BF9
    ret                                           ; $7BFC



; ================================================================================================================
; Mode05_EditMenu
; Mode $05, the EDIT menu: ALBUM (the DELETE / COPY screen, mode $0F) or ANIMATION (the animation editor, mode
; $12); B the main menu. Dispatches on `wState`.
; -- cross-references, generated from the code --
; Reads: wState
; Listed in: Mode_Table
; ================================================================================================================
; C: ALBUM / ANIMATION
Mode05_EditMenu::
    ld a, [wState]                                ; $7BFD
    rst Rst18_JumpTable                           ; $7C00


; ================================================================================================================
; Mode05_StateTable
; -- cross-references, generated from the code --
; Data: 6 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: 3 states, rst $18 table of mode $05
Mode05_StateTable::
    dw Mode05_State00_Init
    dw Mode05_State01_Choose
    dw Mode05_State02_Dispatch


; ================================================================================================================
; Mode05_State00_Init
; EDIT menu state 0: loads the menu (bank $18) and its icon animation.
; -- cross-references, generated from the code --
; Calls: EditMenu_ResetIconAnim, Mem_CopyFromBank, Pal_FadeIn
; Reads: wEditMenuCursor
; Writes: hLcdcShadow, hScxShadow, hScyShadow, wPaletteTarget
; Takes the address of: wSpriteAnimFrame
; Listed in: Mode05_StateTable
; ================================================================================================================
; C: loads the edit menu graphics (bank 18)
Mode05_State00_Init::
    ; Display, palettes, scroll.
    ld a, LCDCF_WIN9C00 | LCDCF_OBJON | LCDCF_BGON ; $7C07
    ldh [hLcdcShadow], a                          ; $7C09
    ld a, DMGPAL_0123_NORMAL                      ; $7C0B
    ld [wPaletteTarget], a                        ; $7C0D
    ld a, $d2                                     ; $7C10
    ld [wPaletteTarget + $1], a                   ; $7C12
    ld [wPaletteTarget + $2], a                   ; $7C15
    xor a                                         ; $7C18
    ldh [hScxShadow], a                           ; $7C19
    ldh [hScyShadow], a                           ; $7C1B

    ; Animation counters at 0.
    ld hl, wSpriteAnimFrame                       ; $7C1D
    ld b, $08                                     ; $7C20

jr_003_7c22:
    ld [hl+], a                                   ; $7C22
    dec b                                         ; $7C23
    jr nz, jr_003_7c22                            ; $7C24

    ; The menu's tiles and map.
    farcopy Mem_CopyFromBank, Gfx_18_4000_Mode05_State00_Init, $9000, $0800 ; $7C26
    farcopy Mem_CopyFromBank, Gfx_18_4800_Mode05_State00_Init, $8800, $0800 ; $7C34
    farcopy Mem_CopyFromBank, Gfx_18_5000_Mode05_State00_Init, $8000, $0470 ; $7C42
    farcopy Mem_CopyFromBank, Map_25_6F20_Mode05_State00_Init, $9800, $0240 ; $7C50
    screen_on                                     ; $7C5E
    play_music MUSIC_EDIT_MENU                    ; $7C67

    ; The icon of the item last chosen.
    call Pal_FadeIn                               ; $7C6E
    ld a, [wEditMenuCursor]                       ; $7C71
    call EditMenu_ResetIconAnim                   ; $7C74
    next_state                                    ; $7C77
    ret                                           ; $7C7B



; ================================================================================================================
; Mode05_State01_Choose
; EDIT menu state 1: Up / Down move between ALBUM and ANIMATION.
; -- cross-references, generated from the code --
; Calls: EditMenu_AnimateIcons, EditMenu_DrawBlinker, EditMenu_MoveCursor, Snd_Sfx1
; Reads: hKeysNew
; Writes: wAbResult
; Listed in: Mode05_StateTable
; ================================================================================================================
; C: Up / Down moves between ALBUM and ANIMATION
Mode05_State01_Choose::
    ; Until A or B.
    call EditMenu_AnimateIcons                    ; $7C7C
    call EditMenu_DrawBlinker                     ; $7C7F
    call EditMenu_MoveCursor                      ; $7C82
    ldh a, [hKeysNew]                             ; $7C85
    and PADF_A | PADF_B                           ; $7C87
    ret z                                         ; $7C89

    ; The key, kept for the next state, with its sound.
    ld [wAbResult], a                             ; $7C8A
    push af                                       ; $7C8D
    bit 0, a                                      ; $7C8E
    ld a, SFX1_CHOOSE_B                           ; $7C90
    call nz, Snd_Sfx1                             ; $7C92
    pop af                                        ; $7C95
    push af                                       ; $7C96
    bit 1, a                                      ; $7C97
    ld a, SFX1_KEY_B                              ; $7C99
    call nz, Snd_Sfx1                             ; $7C9B
    pop af                                        ; $7C9E
    next_state                                    ; $7C9F
    ret                                           ; $7CA3



; ================================================================================================================
; Mode05_State02_Dispatch
; EDIT menu state 2: B: the main menu. A: the item's mode (`EditMenu_TargetModeTbl`), its icon's exit animation
; (40 frames), screen off.
; -- cross-references, generated from the code --
; Calls: EditMenu_AnimateIcons, EditMenu_DrawBlinker, Oam_HideUnused
; Reads: wAbResult, wEditMenuCursor
; Writes: wMode, wSpriteAnimFrame, wSpriteAnimTick, wState
; Takes the address of: wState
; Listed in: Mode05_StateTable
; ================================================================================================================
; C: B returns to the main menu; A plays the exit animation and goes to the mode of the item (table 7D17)
Mode05_State02_Dispatch::
    ; B: the main menu.
    ld a, [wAbResult]                             ; $7CA4
    bit 0, a                                      ; $7CA7
    jr nz, jr_003_7cbc                            ; $7CA9

    ld a, MODE_MAIN_MENU                          ; $7CAB
    ld [wMode], a                                 ; $7CAD
    set_state STATE_00_INIT                       ; $7CB0
    screen_off                                    ; $7CB5
    ret                                           ; $7CBB


jr_003_7cbc:
    ld a, [wEditMenuCursor]                       ; $7CBC
    ld e, a                                       ; $7CBF
    ld d, $00                                     ; $7CC0

    ; The item's mode; an item with no mode refuses (a beep, back to the menu state).
    ld hl, EditMenu_TargetModeTbl                 ; $7CC2
    add hl, de                                    ; $7CC5
    ld a, [hl]                                    ; $7CC6
    cp MODE_COUNT                                 ; $7CC7
    jr c, jr_003_7cd7                             ; $7CC9

    play_sfx1 SFX1_BEEP_REFUSED                   ; $7CCB
    ld hl, wState                                 ; $7CD2
    dec [hl]                                      ; $7CD5
    ret                                           ; $7CD6


jr_003_7cd7:
    ld [wMode], a                                 ; $7CD7
    xor a                                         ; $7CDA
    ld [wState], a                                ; $7CDB

    ; The chosen icon's exit frames.
    ld a, [wEditMenuCursor]                       ; $7CDE
    and a                                         ; $7CE1
    jr nz, jr_003_7ceb                            ; $7CE2

    ld a, $04                                     ; $7CE4
    ld [wSpriteAnimFrame], a                      ; $7CE6
    jr jr_003_7cf0                                ; $7CE9

jr_003_7ceb:
    ld a, $04                                     ; $7CEB
    ld [wSpriteAnimFrame + $1], a                 ; $7CED

jr_003_7cf0:
    ld a, $02                                     ; $7CF0
    ld [wSpriteAnimFrame + $2], a                 ; $7CF2
    xor a                                         ; $7CF5
    ld [wSpriteAnimTick], a                       ; $7CF6
    ld [wSpriteAnimTick + $1], a                  ; $7CF9
    ld [wSpriteAnimTick + $2], a                  ; $7CFC

    ; 40 frames of the icons' animation, then the screen off.
    ld b, $28                                     ; $7CFF

jr_003_7d01:
    push bc                                       ; $7D01
    call EditMenu_AnimateIcons                    ; $7D02
    call EditMenu_DrawBlinker                     ; $7D05
    call Oam_HideUnused                           ; $7D08
    rst Rst08_WaitVBlank                          ; $7D0B
    pop bc                                        ; $7D0C
    dec b                                         ; $7D0D
    jr nz, jr_003_7d01                            ; $7D0E

    screen_off                                    ; $7D10
    ret                                           ; $7D16



; ================================================================================================================
; EditMenu_TargetModeTbl
; The modes of the two items: $0F (ALBUM: delete / copy), $12 (ANIMATION).
; -- cross-references, generated from the code --
; Data: 2 bytes
; Shown on: mode $05 state $02 (ALBUM / ANIMATION - dispatch)
; Address taken by: Mode05_State02_Dispatch
; ================================================================================================================
; C: 2 bytes: target mode of ALBUM / ANIMATION
EditMenu_TargetModeTbl::
    db MODE_DELETE_PHOTO, MODE_ANIMATION_EDITOR


; ================================================================================================================
; EditMenu_AnimateIcons
; EDIT menu: the icon animation.
; -- cross-references, generated from the code --
; Called by: Mode05_State01_Choose, Mode05_State02_Dispatch
; Calls: Oam_AddMeta_B01_4000
; Takes the address of: wSpriteAnimFrame, wSpriteAnimTick
; ================================================================================================================
; C: L3 pass: executed in BGB in 30 replay(s) of the organic corpus, modes 05 0F 12
; (roms/jp_rev_a/experiments/l3_names/)
EditMenu_AnimateIcons::
    ; For each of the three icons: its frame and tick.
    ld bc, $0300                                  ; $7D19

jr_003_7d1c:
    push bc                                       ; $7D1C
    ld b, $00                                     ; $7D1D
    ld hl, wSpriteAnimFrame                       ; $7D1F
    add hl, bc                                    ; $7D22
    ld e, [hl]                                    ; $7D23
    ld hl, wSpriteAnimTick                        ; $7D24
    add hl, bc                                    ; $7D27
    ld d, [hl]                                    ; $7D28

    ; The icon's frame list (meta-sprite, ticks) and its position.
    ld hl, EditMenu_AnimateIcons_Tbl7D74          ; $7D29
    add hl, bc                                    ; $7D2C
    ld c, [hl]                                    ; $7D2D
    add hl, bc                                    ; $7D2E
    ld c, e                                       ; $7D2F
    sla c                                         ; $7D30
    add hl, bc                                    ; $7D32
    ld a, [hl+]                                   ; $7D33
    pop bc                                        ; $7D34
    push bc                                       ; $7D35
    push de                                       ; $7D36
    push hl                                       ; $7D37
    sla c                                         ; $7D38
    ld b, $00                                     ; $7D3A
    ld hl, EditMenu_AnimateIcons_Tbl7D6E          ; $7D3C
    add hl, bc                                    ; $7D3F
    ld c, [hl]                                    ; $7D40
    inc hl                                        ; $7D41
    ld b, [hl]                                    ; $7D42
    and a                                         ; $7D43
    call nz, Oam_AddMeta_B01_4000                 ; $7D44
    pop hl                                        ; $7D47
    pop de                                        ; $7D48
    ld a, d                                       ; $7D49
    cp [hl]                                       ; $7D4A
    jr nz, jr_003_7d59                            ; $7D4B

    inc hl                                        ; $7D4D
    ld a, [hl+]                                   ; $7D4E

    ; Ticks run out: the next frame, or the loop target after $FF.
    cp $ff                                        ; $7D4F
    jr z, jr_003_7d56                             ; $7D51

    inc e                                         ; $7D53
    jr jr_003_7d57                                ; $7D54

jr_003_7d56:
    ld e, [hl]                                    ; $7D56

jr_003_7d57:
    ld d, $00                                     ; $7D57

jr_003_7d59:
    inc d                                         ; $7D59
    pop bc                                        ; $7D5A
    push bc                                       ; $7D5B
    ld b, $00                                     ; $7D5C
    ld hl, wSpriteAnimFrame                       ; $7D5E
    add hl, bc                                    ; $7D61
    ld [hl], e                                    ; $7D62
    ld hl, wSpriteAnimTick                        ; $7D63
    add hl, bc                                    ; $7D66
    ld [hl], d                                    ; $7D67
    pop bc                                        ; $7D68
    inc c                                         ; $7D69
    dec b                                         ; $7D6A
    jr nz, jr_003_7d1c                            ; $7D6B

    ret                                           ; $7D6D



; ================================================================================================================
; EditMenu_AnimateIcons_Tbl7D6E
; -- cross-references, generated from the code --
; Data: 6 bytes
; Shown on: mode $05 state $01 (ALBUM / ANIMATION - choose), mode $05 state $02 (ALBUM / ANIMATION - dispatch)
; Address taken by: EditMenu_AnimateIcons
; ================================================================================================================
; C: auto: 6 bytes, bytes; referenced by EditMenu_AnimateIcons. L3 pass: read in BGB in 30 replay(s) of the organic
; corpus, modes 05 0F 12 (roms/jp_rev_a/experiments/l3_names/)
EditMenu_AnimateIcons_Tbl7D6E::
    db $0b, $67, $6e, $08, $19, $36


; ================================================================================================================
; EditMenu_AnimateIcons_Tbl7D74
; -- cross-references, generated from the code --
; Data: 43 bytes
; Shown on: mode $05 state $01 (ALBUM / ANIMATION - choose), mode $05 state $02 (ALBUM / ANIMATION - dispatch)
; Address taken by: EditMenu_AnimateIcons
; ================================================================================================================
; C: auto: 43 bytes, bytes; referenced by EditMenu_AnimateIcons. L3 pass: read in BGB in 30 replay(s) of the organic
; corpus, modes 05 0F 12 (roms/jp_rev_a/experiments/l3_names/)
EditMenu_AnimateIcons_Tbl7D74::
    db $03, $10, $1d, $e3, $04, $ff, $00, $e4, $04, $ff, $02, $e3, $04, $e4, $04, $ff
    db $04, $e5, $04, $ff, $00, $e6, $04, $ff, $02, $e5, $04, $e6, $04, $ff, $04, $00
    db $04, $ff, $00, $e8, $04, $e9, $04, $ea, $04, $ff, $00


; ================================================================================================================
; EditMenu_DrawBlinker
; EDIT menu: the blinking sprite.
; -- cross-references, generated from the code --
; Called by: Mode05_State01_Choose, Mode05_State02_Dispatch
; Calls: Oam_AddMeta_B01_4000
; Reads: hFrameCounter
; Takes the address of: wSpriteXCounter
; ================================================================================================================
; C: L3 pass: executed in BGB in 30 replay(s) of the organic corpus, modes 05 0F 12
; (roms/jp_rev_a/experiments/l3_names/)
EditMenu_DrawBlinker::
    ld hl, wSpriteXCounter                        ; $7D9F
    inc [hl]                                      ; $7DA2
    ldh a, [hFrameCounter]                        ; $7DA3
    bit 3, a                                      ; $7DA5
    ret z                                         ; $7DA7

    ld b, [hl]                                    ; $7DA8
    ld c, $3f                                     ; $7DA9
    ld a, $e7                                     ; $7DAB
    call Oam_AddMeta_B01_4000                     ; $7DAD
    ret                                           ; $7DB0



; ================================================================================================================
; EditMenu_MoveCursor
; Up or Right: ALBUM, Down or Left: ANIMATION (with repeat and a sound), the icon animation reset.
; -- cross-references, generated from the code --
; Called by: Mode05_State01_Choose
; Reads: hKeysNewRepeat, wEditMenuCursor
; Writes: wEditMenuCursor
; ================================================================================================================
; C
EditMenu_MoveCursor::
    ; Up or Right: ALBUM.
    ldh a, [hKeysNewRepeat]                       ; $7DB1
    ld b, a                                       ; $7DB3
    ld a, [wEditMenuCursor]                       ; $7DB4
    bit 6, b                                      ; $7DB7
    jr nz, jr_003_7dbf                            ; $7DB9

    bit 4, b                                      ; $7DBB
    jr z, jr_003_7dcb                             ; $7DBD

jr_003_7dbf:
    and a                                         ; $7DBF
    ret z                                         ; $7DC0

    play_sfx1 SFX1_KEY_UP_DOWN                    ; $7DC1
    dec a                                         ; $7DC8
    jr jr_003_7ddd                                ; $7DC9

    ; Down or Left: ANIMATION.
jr_003_7dcb:
    bit 7, b                                      ; $7DCB
    jr nz, jr_003_7dd2                            ; $7DCD

    bit 5, b                                      ; $7DCF
    ret z                                         ; $7DD1

jr_003_7dd2:
    cp $01                                        ; $7DD2
    ret z                                         ; $7DD4

    play_sfx1 SFX1_KEY_UP_DOWN                    ; $7DD5
    inc a                                         ; $7DDC

    ; Falls through: the new icon starts its animation.
jr_003_7ddd:
    ld [wEditMenuCursor], a                       ; $7DDD


; ================================================================================================================
; EditMenu_ResetIconAnim
; EDIT menu: resets the icon animation.
; -- cross-references, generated from the code --
; Called by: Mode05_State00_Init
; Writes: wSpriteAnimFrame, wSpriteAnimTick
; ================================================================================================================
; C: L3 pass: executed in BGB in 30 replay(s) of the organic corpus, modes 05 (roms/jp_rev_a/experiments/l3_names/)
EditMenu_ResetIconAnim::
    ; Item 0: its icon on frame 2, the other at rest.
    and a                                         ; $7DE0
    jr nz, jr_003_7df3                            ; $7DE1

    ld a, $02                                     ; $7DE3
    ld [wSpriteAnimFrame], a                      ; $7DE5
    xor a                                         ; $7DE8
    ld [wSpriteAnimFrame + $1], a                 ; $7DE9
    ld [wSpriteAnimTick], a                       ; $7DEC
    ld [wSpriteAnimTick + $1], a                  ; $7DEF
    ret                                           ; $7DF2


    ; Item 1: the reverse.
jr_003_7df3:
    ld a, $02                                     ; $7DF3
    ld [wSpriteAnimFrame + $1], a                 ; $7DF5
    xor a                                         ; $7DF8
    ld [wSpriteAnimFrame], a                      ; $7DF9
    ld [wSpriteAnimTick], a                       ; $7DFC
    ld [wSpriteAnimTick + $1], a                  ; $7DFF
    ret                                           ; $7E02


    ; padding
    ds $1fd, $00
