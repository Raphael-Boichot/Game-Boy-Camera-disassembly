; Game Boy Camera (USA, Europe), bank $05. Written by tools/make_source.py from roms/us_eu/gbcam_us.sym and the tables of
; roms/us_eu/disasm/ (mgbdis + tools/sym_fix.py). The comment of a label is its tag (C / I / ?) and note; `; $XXXX` is the ROM address.


SECTION "ROM Bank $005", ROMX[$4000], BANK[$5]


; ================================================================================================================
; Mode1F_DjEditor
; Mode $1F, D.J. (TRIPY-H), the music editor (PLAY, through Space Fever II's D.J. target): three start menus
; (source: factory songs, blank or the saved tune; the factory song; the performer, the third the Game Face), the
; performance screen (live controls of the tune), the three edit pages SOUND I, SOUND II and NOISE (Select cycles
; them, B goes back to the performance; Start held + A prints the score sheet), and on leaving the save and quit
; panels. Dispatches on `wState`.
; -- cross-references, generated from the code --
; Reads: wState
; Listed in: Mode_Table
; ================================================================================================================
; C: mode 1F: D.J. (TRIPY-H) music editor
Mode1F_DjEditor::
    ld a, [wState]                                ; $4000
    rst Rst18_JumpTable                           ; $4003


; ================================================================================================================
; Mode1F_StateTable
; -- cross-references, generated from the code --
; Data: 26 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: 13 states; L3 dispatch: Mode_Table entry $1F points to 05:4000, whose ld a,[wState] / rst $18 is followed by this
; table
Mode1F_StateTable::
    dw Mode1F_State00_TitleInit
    dw Mode1F_State01_MenuSource
    dw Mode1F_State02_MenuSong
    dw Mode1F_State03_MenuPerformer
    dw Mode1F_State04_PerformanceSetup
    dw Mode1F_State05_Performance
    dw Mode1F_State06_SavePanel
    dw Mode1F_State07_QuitPanel
    dw Mode1F_State08_EditPagesSetup
    dw Mode1F_State09_PageSound1
    dw Mode1F_State0A_PageSound2
    dw Mode1F_State0B_PageNoise
    dw Mode1F_State0C_Restart


; ================================================================================================================
; Mode1F_State00_TitleInit
; D.J. state 0, the title: the Game Face tiles (with a Game Face the performer starts on set 2, the Game Face),
; the saved tune loaded (with one the source starts on 2, the saved tune), the title music; fade in.
; -- cross-references, generated from the code --
; Calls: Dj_LoadTune_Far, GameFace_LoadTiles_Far, Mem_CopyFromBank, Pal_FadeIn
; Reads: wGamefacePresent, wSavedTunePresent
; Writes: hFarcallAArg, hLcdcShadow, hScxShadow, hScyShadow, wPaletteTarget, wStartPerformerSet, wStartTuneSource
; Listed in: Mode1F_StateTable
; ================================================================================================================
; C: title screen graphics; music; performer / source defaults
Mode1F_State00_TitleInit::
    ; Display, palettes, scroll.
    ld a, LCDCF_WIN9C00 | LCDCF_OBJ16 | LCDCF_OBJON | LCDCF_BGON ; $401E
    ldh [hLcdcShadow], a                          ; $4020
    ld a, DMGPAL_0123_NORMAL                      ; $4022
    ld [wPaletteTarget], a                        ; $4024
    ld [wPaletteTarget + $1], a                   ; $4027
    ld a, $d2                                     ; $402A
    ld [wPaletteTarget + $2], a                   ; $402C
    xor a                                         ; $402F
    ldh [hScxShadow], a                           ; $4030
    ldh [hScyShadow], a                           ; $4032
    ldh [hFarcallAArg], a                         ; $4034

    ; With a Game Face, it is the performer offered first.
    farcall GameFace_LoadTiles_Far                ; $4036
    ld a, [wGamefacePresent]                      ; $403E
    and a                                         ; $4041
    jr z, jr_005_4049                             ; $4042

    ld a, $02                                     ; $4044
    ld [wStartPerformerSet], a                    ; $4046

    ; With a saved tune, it is the source offered first.
jr_005_4049:
    ldh [hFarcallAArg], a                         ; $4049
    farcall Dj_LoadTune_Far                       ; $404B
    ld a, [wSavedTunePresent]                     ; $4053
    and a                                         ; $4056
    jr z, jr_005_405e                             ; $4057

    ld a, $02                                     ; $4059
    ld [wStartTuneSource], a                      ; $405B

    ; The title screen and its music.
jr_005_405e:
    farcopy Mem_CopyFromBank, Gfx_10_5C00_Mode1F_State00_TitleInit, $8000, $1800 ; $405E
    farcopy Mem_CopyFromBank, Map_26_6540_Mode1F_State00_TitleInit, $9800, $0240 ; $406C
    screen_on                                     ; $407A
    play_music MUSIC_DJ_TITLE                     ; $4083
    call Pal_FadeIn                               ; $408A
    next_state                                    ; $408D
    ret                                           ; $4091



; ================================================================================================================
; Mode1F_State01_MenuSource
; D.J. state 1, start menu 1, the source (Left / Right, `DjTitle_ReadSourceKeys`): A on 0 (the factory songs) goes
; to the song number (state 2); on 1 (blank) or 2 (the saved tune, refused with a beep when none is saved) to the
; performer (state 3). B: the main menu.
; -- cross-references, generated from the code --
; Calls: DjTitle_DrawMenu1, DjTitle_DrawSongNumber, DjTitle_ReadSourceKeys
; Reads: hKeysNew, wSavedTunePresent, wStartTuneSource
; Writes: wMode
; Listed in: Mode1F_StateTable
; ================================================================================================================
; C: start menu 1: source of the tune (factory songs / blank / saved)
Mode1F_State01_MenuSource::
    call DjTitle_ReadSourceKeys                   ; $4092
    call DjTitle_DrawMenu1                        ; $4095
    ldh a, [hKeysNew]                             ; $4098
    bit PADB_A, a                                 ; $409A
    jr z, jr_005_40cb                             ; $409C

    ; A on 0: the song number.
    play_sfx1 SFX1_CURSOR_MOVE                    ; $409E
    ld a, [wStartTuneSource]                      ; $40A5
    and a                                         ; $40A8
    jr nz, jr_005_40b3                            ; $40A9

    call DjTitle_DrawSongNumber                   ; $40AB
    next_state                                    ; $40AE
    ret                                           ; $40B2


    ; A on 2: refused without a saved tune.
jr_005_40b3:
    cp $01                                        ; $40B3
    jr z, jr_005_40c5                             ; $40B5

    ld a, [wSavedTunePresent]                     ; $40B7
    and a                                         ; $40BA
    jr nz, jr_005_40c5                            ; $40BB

    play_sfx1 SFX1_BEEP_REFUSED                   ; $40BD
    ret                                           ; $40C4


    ; On 1 or 2: straight to the performer.
jr_005_40c5:
    set_state STATE_1F_MENU_PERFORMER             ; $40C5
    ret                                           ; $40CA


    ; B: the main menu.
jr_005_40cb:
    bit 1, a                                      ; $40CB
    ret z                                         ; $40CD

    play_sfx1 SFX1_KEY_B                          ; $40CE
    screen_off                                    ; $40D5
    ld a, MODE_MAIN_MENU                          ; $40DB
    ld [wMode], a                                 ; $40DD
    set_state STATE_00_INIT                       ; $40E0
    ret                                           ; $40E5



; ================================================================================================================
; DjTitle_ReadSourceKeys
; Left / Right (with repeat) step `wStartTuneSource` 0-2 (factory songs, blank, saved tune), with a sound.
; -- cross-references, generated from the code --
; Called by: Mode1F_State01_MenuSource
; Reads: hKeysNewRepeat, wStartTuneSource
; Writes: wStartTuneSource
; ================================================================================================================
; C: Left / Right changes start_menu_1 (0..2; saved only if present)
DjTitle_ReadSourceKeys::
    ; Left: one down, not under 0.
    ldh a, [hKeysNewRepeat]                       ; $40E6
    ld b, a                                       ; $40E8
    ld a, [wStartTuneSource]                      ; $40E9
    bit 5, b                                      ; $40EC
    jr z, jr_005_40f5                             ; $40EE

    and a                                         ; $40F0
    ret z                                         ; $40F1

    dec a                                         ; $40F2
    jr jr_005_40fc                                ; $40F3

    ; Right: one up, not over the last choice.
jr_005_40f5:
    bit 4, b                                      ; $40F5
    ret z                                         ; $40F7

    cp $02                                        ; $40F8
    ret z                                         ; $40FA

    inc a                                         ; $40FB

    ; Stored, with the key's sound.
jr_005_40fc:
    ld [wStartTuneSource], a                      ; $40FC
    play_sfx1 SFX1_KEY_LEFT_RIGHT                 ; $40FF
    ret                                           ; $4106



; ================================================================================================================
; DjTitle_DrawMenu1
; D.J. start menu 1: draws it with its arrows.
; -- cross-references, generated from the code --
; Called by: Mode1F_State01_MenuSource
; Calls: DjTitle_DrawArrowLeft, DjTitle_DrawArrowRight, DjTitle_DrawPerformer, DjTitle_DrawSourceSprite
; ================================================================================================================
; C
DjTitle_DrawMenu1::
    call DjTitle_DrawSourceSprite                 ; $4107
    call DjTitle_DrawArrowLeft                    ; $410A
    call DjTitle_DrawArrowRight                   ; $410D
    call DjTitle_DrawPerformer                    ; $4110
    ret                                           ; $4113



; ================================================================================================================
; DjTitle_DrawSourceSprite
; D.J. start menu 1: the picture of the tune source at (x $6C, y $30): meta-sprite $58 + 2 x source, its second
; frame every 4 frames (a two-frame animation).
; -- cross-references, generated from the code --
; Called by: DjTitle_DrawMenu1
; Calls: Oam_AddMeta_B02_6F16
; Reads: hFrameCounter
; Takes the address of: wStartTuneSource
; ================================================================================================================
; C: L3 pass: not reached by the 206 BGB replays; executed in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz); C: the routine is executed in this build's coverage run and at most a
; quarter of its Japanese instructions are unpaired
DjTitle_DrawSourceSprite::
    ldh a, [hFrameCounter]                        ; $4114
    srl a                                         ; $4116
    srl a                                         ; $4118
    and $01                                       ; $411A
    ld hl, wStartTuneSource                       ; $411C
    add [hl]                                      ; $411F
    add [hl]                                      ; $4120
    add $55                                       ; $4121
    ld bc, $306c                                  ; $4123
    call Oam_AddMeta_B02_6F16                     ; $4126
    ret                                           ; $4129



; ================================================================================================================
; DjTitle_DrawArrowLeft
; D.J. editor (mode $1F), the start menus: Left arrow of the tune-source selector ($D9D5 = 0 factory songs / 1
; blank / 2 saved): drawn when $D9D5 >= 1 at x = $13 (value 1) or $2B (value 2), y = $59, meta $60 + frame; the
; sprite alternates between two frames every 4 frames ($FFC8 >> 2 & 1) through Oam_AddMeta_B02_6E4B.
; -- cross-references, generated from the code --
; Called by: DjTitle_DrawMenu1
; Calls: Oam_AddMeta_B02_6F16
; Reads: hFrameCounter, wStartTuneSource
; ================================================================================================================
; C: left arrow of the tune-source selector ($D9D5 = 0 factory songs / 1 blank / 2 saved): drawn when $D9D5 >= 1 at x
; = $13 (value 1) or $2B (value 2), y = $59, meta $60 + frame; the sprite alternates between two frames every 4 frames
; ($FFC8 >> 2 & 1) through Oam_AddMeta_B02_6E4B; C: the routine is ...
DjTitle_DrawArrowLeft::
    ; Nothing to the left of choice 0.
    ld a, [wStartTuneSource]                      ; $412A
    cp $01                                        ; $412D
    ret c                                         ; $412F

    ; Beside the choice.
    ld bc, $1359                                  ; $4130
    jr z, jr_005_4137                             ; $4133

    ld b, $2b                                     ; $4135

    ; Two pictures, 4 frames each.
jr_005_4137:
    ldh a, [hFrameCounter]                        ; $4137
    srl a                                         ; $4139
    srl a                                         ; $413B
    and $01                                       ; $413D
    add $5d                                       ; $413F
    call Oam_AddMeta_B02_6F16                     ; $4141
    ret                                           ; $4144



; ================================================================================================================
; DjTitle_DrawArrowRight
; D.J. editor (mode $1F), the start menus: Right arrow of the tune-source selector: drawn when $D9D5 < 2 at x =
; $2D (value 0) or $45 (value 1), y = $59, meta $5E + frame; the sprite alternates between two frames every 4
; frames ($FFC8 >> 2 & 1) through Oam_AddMeta_B02_6E4B.
; -- cross-references, generated from the code --
; Called by: DjTitle_DrawMenu1
; Calls: Oam_AddMeta_B02_6F16
; Reads: hFrameCounter, wStartTuneSource
; ================================================================================================================
; C: right arrow of the tune-source selector: drawn when $D9D5 < 2 at x = $2D (value 0) or $45 (value 1), y = $59,
; meta $5E + frame; the sprite alternates between two frames every 4 frames ($FFC8 >> 2 & 1) through
; Oam_AddMeta_B02_6E4B; C: the routine is executed in this build's coverage run and at most ...
DjTitle_DrawArrowRight::
    ; Nothing to the right of choice 2.
    ld a, [wStartTuneSource]                      ; $4145
    cp $02                                        ; $4148
    ret nc                                        ; $414A

    ; Beside the choice.
    ld bc, $4559                                  ; $414B
    cp $01                                        ; $414E
    jr z, jr_005_4154                             ; $4150

    ld b, $2d                                     ; $4152

    ; Two pictures, 4 frames each.
jr_005_4154:
    ldh a, [hFrameCounter]                        ; $4154
    srl a                                         ; $4156
    srl a                                         ; $4158
    and $01                                       ; $415A
    add $5b                                       ; $415C
    call Oam_AddMeta_B02_6F16                     ; $415E
    ret                                           ; $4161



; ================================================================================================================
; DjTitle_DrawPerformer
; D.J. start menu 1: the performer of the current set (`wStartPerformerSet`) at (x $8E, y $34): meta-sprite $63 +
; set.
; -- cross-references, generated from the code --
; Called by: DjTitle_DrawMenu1
; Calls: Oam_AddMeta_B02_6F16
; Reads: wStartPerformerSet
; ================================================================================================================
; C: performer sprite from start_menu_performer_character. L3 pass: not reached by the 206 BGB replays; executed in
; the organic runs of the core emulator (coverage/results/merged_state/cov.npz); C: the routine is executed in this
; build's coverage run and at most a quarter of its Japanese instructions ...
DjTitle_DrawPerformer::
    ld a, [wStartPerformerSet]                    ; $4162
    add $60                                       ; $4165
    ld bc, $348e                                  ; $4167
    call Oam_AddMeta_B02_6F16                     ; $416A
    ret                                           ; $416D



; ================================================================================================================
; Mode1F_State02_MenuSong
; D.J. state 2, start menu 2, the factory song (Left / Right, 1-4 shown): A: the performer (state 3); B: back to
; the source (state 1).
; -- cross-references, generated from the code --
; Calls: DjTitle_DrawMenu2, DjTitle_ReadSongKeys
; Reads: hKeysNew
; Takes the address of: wState
; Listed in: Mode1F_StateTable
; ================================================================================================================
; C: start menu 2: factory song number (4 songs)
Mode1F_State02_MenuSong::
    call DjTitle_ReadSongKeys                     ; $416E
    call DjTitle_DrawMenu2                        ; $4171
    ldh a, [hKeysNew]                             ; $4174
    bit PADB_A, a                                 ; $4176
    jr z, jr_005_4186                             ; $4178

    ; A: the performer.
    play_sfx1 SFX1_CURSOR_MOVE                    ; $417A
    next_state                                    ; $4181
    ret                                           ; $4185


    ; B: back to the source.
jr_005_4186:
    bit 1, a                                      ; $4186
    ret z                                         ; $4188

    play_sfx1 SFX1_KEY_B                          ; $4189
    ld hl, wState                                 ; $4190
    dec [hl]                                      ; $4193
    ret                                           ; $4194



; ================================================================================================================
; DjTitle_ReadSongKeys
; Left / Right (with repeat) step `wStartFactorySong` 0-3, with a sound, and redraw the song number (1-4).
; -- cross-references, generated from the code --
; Called by: Mode1F_State02_MenuSong
; Calls: DjTitle_DrawSongNumber
; Reads: hKeysNewRepeat, wStartFactorySong
; Writes: wStartFactorySong
; ================================================================================================================
; C
DjTitle_ReadSongKeys::
    ; Left: one down, not under 0.
    ldh a, [hKeysNewRepeat]                       ; $4195
    ld b, a                                       ; $4197
    ld a, [wStartFactorySong]                     ; $4198
    bit 5, b                                      ; $419B
    jr z, jr_005_41a4                             ; $419D

    and a                                         ; $419F
    ret z                                         ; $41A0

    dec a                                         ; $41A1
    jr jr_005_41ab                                ; $41A2

    ; Right: one up, not over 3.
jr_005_41a4:
    bit 4, b                                      ; $41A4
    ret z                                         ; $41A6

    cp $03                                        ; $41A7
    ret z                                         ; $41A9

    inc a                                         ; $41AA

    ; Stored, heard, shown.
jr_005_41ab:
    ld [wStartFactorySong], a                     ; $41AB
    play_sfx1 SFX1_KEY_LEFT_RIGHT                 ; $41AE
    call DjTitle_DrawSongNumber                   ; $41B5
    ret                                           ; $41B8



; ================================================================================================================
; DjTitle_DrawMenu2
; D.J. start menu 2: draws it.
; -- cross-references, generated from the code --
; Called by: Mode1F_State02_MenuSong
; Calls: DjTitle_DrawArrowDown2, DjTitle_DrawArrowUp2, DjTitle_DrawFrame2, DjTitle_DrawPerformer2,
;     DjTitle_DrawSourceSprite2
; ================================================================================================================
; C
DjTitle_DrawMenu2::
    call DjTitle_DrawFrame2                       ; $41B9
    call DjTitle_DrawArrowUp2                     ; $41BC
    call DjTitle_DrawArrowDown2                   ; $41BF
    call DjTitle_DrawSourceSprite2                ; $41C2
    call DjTitle_DrawPerformer2                   ; $41C5
    ret                                           ; $41C8



; ================================================================================================================
; DjTitle_DrawFrame2
; D.J. start menu 2: the two halves of the song-number frame (meta-sprites $6E, $6F at x $58, y $46 / $4E).
; -- cross-references, generated from the code --
; Called by: DjTitle_DrawMenu2
; Calls: Oam_AddMeta_B02_6F16
; ================================================================================================================
; C: two sprites $6E / $6F. L3 pass: not reached by the 206 BGB replays; executed in the organic runs of the core
; emulator (coverage/results/merged_state/cov.npz); C: called from an instruction that the port pairs with a Japanese
; call to the Japanese routine (same callee, same context)
DjTitle_DrawFrame2::
    ld a, $6b                                     ; $41C9
    ld bc, $4658                                  ; $41CB
    call Oam_AddMeta_B02_6F16                     ; $41CE
    ld a, $6c                                     ; $41D1
    ld bc, $4e58                                  ; $41D3
    call Oam_AddMeta_B02_6F16                     ; $41D6
    ret                                           ; $41D9



; ================================================================================================================
; DjTitle_DrawArrowUp2
; D.J. editor (mode $1F), the start menus: Up arrow of the factory-song selector ($D9D6 = 0-3): drawn when $D9D6
; >= 1 at x = $3E, y = $54, meta $6A + frame; the sprite alternates between two frames every 4 frames ($FFC8 >> 2
; & 1) through Oam_AddMeta_B02_6E4B.
; -- cross-references, generated from the code --
; Called by: DjTitle_DrawMenu2
; Calls: Oam_AddMeta_B02_6F16
; Reads: hFrameCounter, wStartFactorySong
; ================================================================================================================
; C: up arrow of the factory-song selector ($D9D6 = 0-3): drawn when $D9D6 >= 1 at x = $3E, y = $54, meta $6A + frame;
; the sprite alternates between two frames every 4 frames ($FFC8 >> 2 & 1) through Oam_AddMeta_B02_6E4B; C: the
; routine is executed in this build's coverage run and at most a quarter of ...
DjTitle_DrawArrowUp2::
    ld a, [wStartFactorySong]                     ; $41DA
    cp $01                                        ; $41DD
    ret c                                         ; $41DF

    ld bc, $3e54                                  ; $41E0
    ldh a, [hFrameCounter]                        ; $41E3
    srl a                                         ; $41E5
    srl a                                         ; $41E7
    and $01                                       ; $41E9
    add $67                                       ; $41EB
    call Oam_AddMeta_B02_6F16                     ; $41ED
    ret                                           ; $41F0



; ================================================================================================================
; DjTitle_DrawArrowDown2
; D.J. editor (mode $1F), the start menus: Down arrow of the factory-song selector: drawn when $D9D6 < 3 at x =
; $4E, y = $54, meta $6C + frame; the sprite alternates between two frames every 4 frames ($FFC8 >> 2 & 1) through
; Oam_AddMeta_B02_6E4B.
; -- cross-references, generated from the code --
; Called by: DjTitle_DrawMenu2
; Calls: Oam_AddMeta_B02_6F16
; Reads: hFrameCounter, wStartFactorySong
; ================================================================================================================
; C: down arrow of the factory-song selector: drawn when $D9D6 < 3 at x = $4E, y = $54, meta $6C + frame; the sprite
; alternates between two frames every 4 frames ($FFC8 >> 2 & 1) through Oam_AddMeta_B02_6E4B; C: the routine is
; executed in this build's coverage run and at most a quarter of its Japanese ...
DjTitle_DrawArrowDown2::
    ld a, [wStartFactorySong]                     ; $41F1
    cp $03                                        ; $41F4
    ret nc                                        ; $41F6

    ld bc, $4e54                                  ; $41F7
    ldh a, [hFrameCounter]                        ; $41FA
    srl a                                         ; $41FC
    srl a                                         ; $41FE
    and $01                                       ; $4200
    add $69                                       ; $4202
    call Oam_AddMeta_B02_6F16                     ; $4204
    ret                                           ; $4207



; ================================================================================================================
; DjTitle_DrawSourceSprite2
; D.J. start menu 2: the source picture, still (meta-sprite $58 + 2 x source).
; -- cross-references, generated from the code --
; Called by: DjTitle_DrawMenu2
; Calls: Oam_AddMeta_B02_6F16
; Reads: wStartTuneSource
; ================================================================================================================
; C: L3 pass: not reached by the 206 BGB replays; executed in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz); C: the routine is executed in this build's coverage run and at most a
; quarter of its Japanese instructions are unpaired
DjTitle_DrawSourceSprite2::
    ld a, [wStartTuneSource]                      ; $4208
    sla a                                         ; $420B
    add $55                                       ; $420D
    ld bc, $306c                                  ; $420F
    call Oam_AddMeta_B02_6F16                     ; $4212
    ret                                           ; $4215



; ================================================================================================================
; DjTitle_DrawPerformer2
; D.J. start menu 2: the performer of the current set (meta-sprite $63 + set), as on menu 1.
; -- cross-references, generated from the code --
; Called by: DjTitle_DrawMenu2
; Calls: Oam_AddMeta_B02_6F16
; Reads: wStartPerformerSet
; ================================================================================================================
; C: L3 pass: not reached by the 206 BGB replays; executed in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz); C: the routine is executed in this build's coverage run and at most a
; quarter of its Japanese instructions are unpaired
DjTitle_DrawPerformer2::
    ld a, [wStartPerformerSet]                    ; $4216
    add $60                                       ; $4219
    ld bc, $348e                                  ; $421B
    call Oam_AddMeta_B02_6F16                     ; $421E
    ret                                           ; $4221



; ================================================================================================================
; DjTitle_DrawSongNumber
; D.J. editor (mode $1F), the start menus: Song number as two numeral tiles at $8800.
; -- cross-references, generated from the code --
; Called by: DjTitle_ReadSongKeys, Mode1F_State01_MenuSource, Mode1F_State03_MenuPerformer
; Calls: DjTitle_LoadNumeralTile
; Reads: wStartFactorySong
; ================================================================================================================
; C: song number as two numeral tiles at $8800
DjTitle_DrawSongNumber::
    ; Shown from 1.
    ld a, [wStartFactorySong]                     ; $4222
    inc a                                         ; $4225
    ld c, $00                                     ; $4226

    ; Tens in C, units in A.
jr_005_4228:
    cp $0a                                        ; $4228
    jr c, jr_005_4231                             ; $422A

    sub $0a                                       ; $422C
    inc c                                         ; $422E
    jr jr_005_4228                                ; $422F

    ; The tens at $8800; the units follow in the next routine.
jr_005_4231:
    ld de, $8800                                  ; $4231
    push af                                       ; $4234
    ld a, c                                       ; $4235
    call DjTitle_LoadNumeralTile                  ; $4236
    pop af                                        ; $4239


; ================================================================================================================
; DjTitle_LoadNumeralTile
; D.J. editor (mode $1F), the start menus: 32-byte numeral tile from 10:7400.
; -- cross-references, generated from the code --
; Called by: DjTitle_DrawSongNumber
; Calls: Vram_CopyFromBank
; ================================================================================================================
; C: 32-byte numeral tile from 10:7400
DjTitle_LoadNumeralTile::
    swap a                                        ; $423A
    ld c, a                                       ; $423C
    ld b, $00                                     ; $423D
    sla c                                         ; $423F
    rl b                                          ; $4241
    ld hl, Gfx_10_7400_DjTitle_LoadNumeralTile    ; $4243
    add hl, bc                                    ; $4246
    ld a, BANK(Gfx_10_7400_DjTitle_LoadNumeralTile) ; $4247
    ld bc, $0020                                  ; $4249
    call Vram_CopyFromBank                        ; $424C
    ret                                           ; $424F



; ================================================================================================================
; Mode1F_State03_MenuPerformer
; D.J. state 3, start menu 3, the performer set (Left / Right 0-2, the third the Game Face): A loads the tune
; (source 0: preset song + 1, source 1: the blank preset 0, both by `Dj_LoadPresetTune`; source 2: the saved
; tune), clears the changed flag and the cursors, the wave RAM, sound on: the performance (state 4). B: back to
; the song (state 2) or the source (state 1).
; -- cross-references, generated from the code --
; Calls: Dj_LoadPresetTune, Dj_LoadTune_Far, DjEd_ResetCursors, DjSnd_BuildWaveStaging, DjSnd_LoadWaveRam,
;     DjTitle_DrawMenu3, DjTitle_DrawSongNumber, DjTitle_ReadPerformerKeys
; Reads: hKeysNew, wStartFactorySong, wStartTuneSource
; Writes: hFarcallAArg, wDirtyFlag
; Takes the address of: wState
; Listed in: Mode1F_StateTable
; ================================================================================================================
; C: start menu 3: performer character; A loads the tune and starts the editor
Mode1F_State03_MenuPerformer::
    ; Left / Right choose the performer; the menu drawn.
    call DjTitle_ReadPerformerKeys                ; $4250
    call DjTitle_DrawMenu3                        ; $4253
    ldh a, [hKeysNew]                             ; $4256
    bit PADB_A, a                                 ; $4258
    jr z, jr_005_42ad                             ; $425A

    play_sfx1 SFX1_CURSOR_MOVE                    ; $425C
    screen_off                                    ; $4263

    ; A: the tune by its source: a preset song (+ 1), the blank preset 0, or the saved tune.
    ld a, [wStartTuneSource]                      ; $4269
    and a                                         ; $426C
    jr nz, jr_005_4278                            ; $426D

    ld a, [wStartFactorySong]                     ; $426F
    inc a                                         ; $4272
    call Dj_LoadPresetTune                        ; $4273
    jr jr_005_428c                                ; $4276

jr_005_4278:
    cp $01                                        ; $4278
    jr nz, jr_005_4282                            ; $427A

    xor a                                         ; $427C
    call Dj_LoadPresetTune                        ; $427D
    jr jr_005_428c                                ; $4280

jr_005_4282:
    ldh [hFarcallAArg], a                         ; $4282
    farcall Dj_LoadTune_Far                       ; $4284

jr_005_428c:
    xor a                                         ; $428C

    ; Unchanged, the cursors reset; sound off while the wave RAM is loaded, then on; the performance.
    ld [wDirtyFlag], a                            ; $428D
    call DjEd_ResetCursors                        ; $4290
    xor a                                         ; $4293
    ldh [rNR50], a                                ; $4294
    ldh [rNR51], a                                ; $4296
    call DjSnd_BuildWaveStaging                   ; $4298
    call DjSnd_LoadWaveRam                        ; $429B
    ld a, $ff                                     ; $429E
    ldh [rNR50], a                                ; $42A0
    ldh [rNR51], a                                ; $42A2
    ld a, $80                                     ; $42A4
    ldh [rNR52], a                                ; $42A6
    next_state                                    ; $42A8
    ret                                           ; $42AC


    ; B: back to the song number, or to the source menu.
jr_005_42ad:
    bit 1, a                                      ; $42AD
    ret z                                         ; $42AF

    play_sfx1 SFX1_KEY_B                          ; $42B0
    ld a, [wStartTuneSource]                      ; $42B7
    and a                                         ; $42BA
    jr nz, jr_005_42c5                            ; $42BB

    call DjTitle_DrawSongNumber                   ; $42BD
    ld hl, wState                                 ; $42C0
    dec [hl]                                      ; $42C3
    ret                                           ; $42C4


jr_005_42c5:
    set_state STATE_1F_MENU_SOURCE                ; $42C5
    ret                                           ; $42CA



; ================================================================================================================
; DjTitle_ReadPerformerKeys
; Left / Right (with repeat) step `wStartPerformerSet` 0-2, with a sound.
; -- cross-references, generated from the code --
; Called by: Mode1F_State03_MenuPerformer
; Reads: hKeysNewRepeat, wStartPerformerSet
; Writes: wStartPerformerSet
; ================================================================================================================
; C
DjTitle_ReadPerformerKeys::
    ; Left: one down, not under 0.
    ldh a, [hKeysNewRepeat]                       ; $42CB
    ld b, a                                       ; $42CD
    ld a, [wStartPerformerSet]                    ; $42CE
    bit 5, b                                      ; $42D1
    jr z, jr_005_42da                             ; $42D3

    and a                                         ; $42D5
    ret z                                         ; $42D6

    dec a                                         ; $42D7
    jr jr_005_42e1                                ; $42D8

    ; Right: one up, not over the last choice.
jr_005_42da:
    bit 4, b                                      ; $42DA
    ret z                                         ; $42DC

    cp $02                                        ; $42DD
    ret z                                         ; $42DF

    inc a                                         ; $42E0

    ; Stored, with the key's sound.
jr_005_42e1:
    ld [wStartPerformerSet], a                    ; $42E1
    play_sfx1 SFX1_KEY_LEFT_RIGHT                 ; $42E4
    ret                                           ; $42EB



; ================================================================================================================
; DjTitle_DrawMenu3
; D.J. start menu 3: draws it.
; -- cross-references, generated from the code --
; Called by: Mode1F_State03_MenuPerformer
; Calls: DjTitle_DrawArrowLeft3, DjTitle_DrawArrowRight3, DjTitle_DrawFrame3, DjTitle_DrawPerformerBlink,
;     DjTitle_DrawSourceSprite3
; ================================================================================================================
; C
DjTitle_DrawMenu3::
    call DjTitle_DrawSourceSprite3                ; $42EC
    call DjTitle_DrawPerformerBlink               ; $42EF
    call DjTitle_DrawArrowLeft3                   ; $42F2
    call DjTitle_DrawArrowRight3                  ; $42F5
    call DjTitle_DrawFrame3                       ; $42F8
    ret                                           ; $42FB



; ================================================================================================================
; DjTitle_DrawSourceSprite3
; D.J. start menu 3: the source picture, still (meta-sprite $58 + 2 x source).
; -- cross-references, generated from the code --
; Called by: DjTitle_DrawMenu3
; Calls: Oam_AddMeta_B02_6F16
; Reads: wStartTuneSource
; ================================================================================================================
; C: L3 pass: not reached by the 206 BGB replays; executed in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz); C: the routine is executed in this build's coverage run and at most a
; quarter of its Japanese instructions are unpaired
DjTitle_DrawSourceSprite3::
    ld a, [wStartTuneSource]                      ; $42FC
    sla a                                         ; $42FF
    add $55                                       ; $4301
    ld bc, $306c                                  ; $4303
    call Oam_AddMeta_B02_6F16                     ; $4306
    ret                                           ; $4309



; ================================================================================================================
; DjTitle_DrawPerformerBlink
; D.J. start menu 3: the performer being chosen, blinking: meta-sprite $63 + set and $62 (the empty frame) every
; other 4 frames. (I)
; -- cross-references, generated from the code --
; Called by: DjTitle_DrawMenu3
; Calls: Oam_AddMeta_B02_6F16
; Reads: hFrameCounter
; Takes the address of: wStartPerformerSet
; ================================================================================================================
; C: L3 pass: not reached by the 206 BGB replays; executed in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz); C: the routine is executed in this build's coverage run and at most a
; quarter of its Japanese instructions are unpaired
DjTitle_DrawPerformerBlink::
    ldh a, [hFrameCounter]                        ; $430A
    srl a                                         ; $430C
    srl a                                         ; $430E
    and $01                                       ; $4310
    jr z, jr_005_4318                             ; $4312

    ld hl, wStartPerformerSet                     ; $4314
    add [hl]                                      ; $4317

jr_005_4318:
    add $5f                                       ; $4318
    ld bc, $348e                                  ; $431A
    call Oam_AddMeta_B02_6F16                     ; $431D
    ret                                           ; $4320



; ================================================================================================================
; DjTitle_DrawArrowLeft3
; D.J. editor (mode $1F), the start menus: Left arrow of the performer-set selector ($D9D3 = 0-2): drawn when
; $D9D3 >= 1 at x = $1E, y = $8D, meta $66 + frame; the sprite alternates between two frames every 4 frames ($FFC8
; >> 2 & 1) through Oam_AddMeta_B02_6E4B.
; -- cross-references, generated from the code --
; Called by: DjTitle_DrawMenu3
; Calls: Oam_AddMeta_B02_6F16
; Reads: hFrameCounter, wStartPerformerSet
; ================================================================================================================
; C: left arrow of the performer-set selector ($D9D3 = 0-2): drawn when $D9D3 >= 1 at x = $1E, y = $8D, meta $66 +
; frame; the sprite alternates between two frames every 4 frames ($FFC8 >> 2 & 1) through Oam_AddMeta_B02_6E4B; C: the
; routine is executed in this build's coverage run and at most a quarter ...
DjTitle_DrawArrowLeft3::
    ld a, [wStartPerformerSet]                    ; $4321
    cp $01                                        ; $4324
    ret c                                         ; $4326

    ld bc, $1e8d                                  ; $4327
    ldh a, [hFrameCounter]                        ; $432A
    srl a                                         ; $432C
    srl a                                         ; $432E
    and $01                                       ; $4330
    add $63                                       ; $4332
    call Oam_AddMeta_B02_6F16                     ; $4334
    ret                                           ; $4337



; ================================================================================================================
; DjTitle_DrawArrowRight3
; D.J. editor (mode $1F), the start menus: Right arrow of the performer-set selector: drawn when $D9D3 < 2 at x =
; $42, y = $8D, meta $68 + frame; the sprite alternates between two frames every 4 frames ($FFC8 >> 2 & 1) through
; Oam_AddMeta_B02_6E4B.
; -- cross-references, generated from the code --
; Called by: DjTitle_DrawMenu3
; Calls: Oam_AddMeta_B02_6F16
; Reads: hFrameCounter, wStartPerformerSet
; ================================================================================================================
; C: right arrow of the performer-set selector: drawn when $D9D3 < 2 at x = $42, y = $8D, meta $68 + frame; the sprite
; alternates between two frames every 4 frames ($FFC8 >> 2 & 1) through Oam_AddMeta_B02_6E4B; C: the routine is
; executed in this build's coverage run and at most a quarter of its Japanese ...
DjTitle_DrawArrowRight3::
    ld a, [wStartPerformerSet]                    ; $4338
    cp $02                                        ; $433B
    ret nc                                        ; $433D

    ld bc, $428d                                  ; $433E
    ldh a, [hFrameCounter]                        ; $4341
    srl a                                         ; $4343
    srl a                                         ; $4345
    and $01                                       ; $4347
    add $65                                       ; $4349
    call Oam_AddMeta_B02_6F16                     ; $434B
    ret                                           ; $434E



; ================================================================================================================
; DjTitle_DrawFrame3
; D.J. start menu 3: the song-number frame (meta-sprites $6E, $6F), only when the source is the factory songs
; (source 0).
; -- cross-references, generated from the code --
; Called by: DjTitle_DrawMenu3
; Calls: Oam_AddMeta_B02_6F16
; Reads: wStartTuneSource
; ================================================================================================================
; C: L3 pass: not reached by the 206 BGB replays; executed in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz); C: the routine is executed in this build's coverage run and at most a
; quarter of its Japanese instructions are unpaired
DjTitle_DrawFrame3::
    ld a, [wStartTuneSource]                      ; $434F
    and a                                         ; $4352
    ret nz                                        ; $4353

    ld a, $6b                                     ; $4354
    ld bc, $4658                                  ; $4356
    call Oam_AddMeta_B02_6F16                     ; $4359
    ld a, $6c                                     ; $435C
    ld bc, $4e58                                  ; $435E
    call Oam_AddMeta_B02_6F16                     ; $4361
    ret                                           ; $4364



; ================================================================================================================
; Mode1F_State04_PerformanceSetup
; D.J. state 4: the performance screen, the three channel indicators, the tempo and level digits.
; -- cross-references, generated from the code --
; Calls: DjPerf_DrawChannel1State, DjPerf_DrawChannel2State, DjPerf_DrawChannel3State, DjPerf_DrawLevelDigit,
;     DjPerf_DrawTempo, DjPerf_Init, DjTitle_LoadPerformerGfx, GameFace_LoadTiles_Far (+ 2 more)
; Writes: hFarcallAArg, hLcdcShadow, hLycShadowSplit1, hScxBand1, hScxBand2, hScxShadow, hScyBand1, hScyBand2 (+ 6
;     more)
; Takes the address of: hStatShadow
; Listed in: Mode1F_StateTable
; ================================================================================================================
; C: performance screen: graphics; three channel indicators; tempo and level digits; C: the routine is executed in
; this build's coverage run and at most a quarter of its Japanese instructions are unpaired
Mode1F_State04_PerformanceSetup::
    ; The screen: palettes, the scroll bands, the window at (7, $9C).
    ld a, LCDCF_WIN9C00 | LCDCF_WINON | LCDCF_OBJON | LCDCF_BGON ; $4365
    ldh [hLcdcShadow], a                          ; $4367
    ld a, DMGPAL_0123_NORMAL                      ; $4369
    ld [wPaletteTarget], a                        ; $436B
    ld [wPaletteTarget + $1], a                   ; $436E
    ld a, $d2                                     ; $4371
    ld [wPaletteTarget + $2], a                   ; $4373
    xor a                                         ; $4376
    ldh [hScxShadow], a                           ; $4377
    ldh [hScxBand1], a                            ; $4379
    ldh [hScxBand2], a                            ; $437B
    ldh [hScyShadow], a                           ; $437D
    ldh [hScyBand1], a                            ; $437F
    ld a, $30                                     ; $4381
    ldh [hScyBand2], a                            ; $4383
    ld a, $07                                     ; $4385
    ldh [hWxShadow], a                            ; $4387
    ld a, $9c                                     ; $4389
    ldh [hWyShadow], a                            ; $438B

    ; Tiles, the window map, the main map, the Game Face, the performer, the performance's variables.
    farcopy Mem_CopyFromBank, Gfx_1A_4000_Mode1F_State04_PerformanceSetup, $8000, $0d80 ; $438D
    farcopy Mem_CopyFromBank, Map_20_7E40_Mode1F_State04_PerformanceSetup, $9e00, $01c0 ; $439B
    farcopy Mem_CopyFromBank, Map_22_7B40_Mode1F_State04_PerformanceSetup, $9800, $0400 ; $43A9
    ldh [hFarcallAArg], a                         ; $43B7
    farcall GameFace_LoadTiles_Far                ; $43B9
    call DjTitle_LoadPerformerGfx                 ; $43C1
    call DjPerf_Init                              ; $43C4

    ; The split at line $0F (STAT handler 6), screen on, the music stopped and held.
    ld a, $0f                                     ; $43C7
    ldh [hLycShadowSplit1], a                     ; $43C9
    ldh [hSplit1Latch], a                         ; $43CB
    ld hl, hStatShadow                            ; $43CD
    set 6, [hl]                                   ; $43D0
    ld hl, rIE                                    ; $43D2
    set 1, [hl]                                   ; $43D5
    ld a, $06                                     ; $43D7
    ldh [hStatHandlerIndex], a                    ; $43D9
    screen_on                                     ; $43DB
    play_music MUSIC_STOP                         ; $43E4
    rst Rst08_WaitVBlank                          ; $43EB
    play_music MUSIC_HOLD                         ; $43EC

    ; The tempo, the three channels' states, the level; sound off during the fade, then on.
    call DjPerf_DrawTempo                         ; $43F3
    call DjPerf_DrawChannel1State                 ; $43F6
    call DjPerf_DrawChannel2State                 ; $43F9
    call DjPerf_DrawChannel3State                 ; $43FC
    call DjPerf_DrawLevelDigit                    ; $43FF
    xor a                                         ; $4402
    ldh [rNR50], a                                ; $4403
    ldh [rNR51], a                                ; $4405
    call Pal_FadeIn                               ; $4407
    ld a, $ff                                     ; $440A
    ldh [rNR50], a                                ; $440C
    ldh [rNR51], a                                ; $440E
    ld a, $80                                     ; $4410
    ldh [rNR52], a                                ; $4412
    next_state                                    ; $4414
    ret                                           ; $4418



; ================================================================================================================
; Mode1F_State05_Performance
; D.J. state 5, the performance: the tune's clock, the controls (`DjPerf_Input`), the performer's animation, the
; channel fades, the sound; Select: the edit pages (state 8). When the performer's B script has set state 6: an
; unchanged tune goes straight back to the title (state 0, music off); a changed one brings up the save panel.
; -- cross-references, generated from the code --
; Calls: DjEd_LoadPerformerTiles9480, DjEd_Tick, DjPanel_HideSpritesUnderWindow, DjPanel_SlideOut, DjPerf_Animate,
;     DjPerf_ChannelFade, DjPerf_Input, DjPerf_NR51MaskAll (+ 5 more)
; Reads: hKeysNew, wDirtyFlag, wState
; Listed in: Mode1F_StateTable
; ================================================================================================================
; C: plays the tune; Select goes to the edit pages (state 08)
Mode1F_State05_Performance::
    ; One frame of the show, the sound last.
    call DjEd_Tick                                ; $4419
    call DjPerf_Input                             ; $441C
    call DjPerf_Animate                           ; $441F
    call DjPerf_ChannelFade                       ; $4422
    call DjSnd_Tick                               ; $4425
    ldh a, [hKeysNew]                             ; $4428
    bit PADB_SELECT, a                            ; $442A
    jr z, jr_005_4444                             ; $442C

    ; Select: the edit pages.
    screen_off                                    ; $442E
    stat_irq_off                                  ; $4434
    set_state STATE_1F_EDIT_PAGES_SETUP           ; $443E
    ret                                           ; $4443


    ; B has been taken by the performer's script, which has set state 6.
jr_005_4444:
    ld a, [wState]                                ; $4444
    cp $06                                        ; $4447
    ret nz                                        ; $4449

    ld a, [wDirtyFlag]                            ; $444A
    and a                                         ; $444D
    jr nz, jr_005_446d                            ; $444E

    ; Nothing changed: the title.
    screen_off                                    ; $4450
    stat_irq_off                                  ; $4456
    play_music MUSIC_STOP                         ; $4460
    set_state STATE_1F_TITLE_INIT                 ; $4467
    ret                                           ; $446C


    ; Changed: the save panel. Its tiles take the place of a part of the performer's.
jr_005_446d:
    call Oam_HideUnused                           ; $446D
    ld c, $03                                     ; $4470
    call DjEd_LoadPerformerTiles9480              ; $4472
    farcopy Vram_CopyFromBank, Gfx_1A_4E00_Mode1F_State05_Performance, $8d60, $02a0 ; $4475
    farcopy Vram_CopyFromBank, Map_27_63D0_Mode1F_State05_Performance, $9c00, $00e0 ; $4483
    rst Rst08_WaitVBlank                          ; $4491

    ; The tune goes on under the panel, all channels heard.
    call DjEd_Tick                                ; $4492
    call DjPerf_NR51MaskAll                       ; $4495
    call DjSnd_Tick                               ; $4498
    call DjPanel_SlideOut                         ; $449B
    call Oam_ClearShadow                          ; $449E
    call DjPerf_UpdatePerformerTiles              ; $44A1
    call DjPanel_HideSpritesUnderWindow           ; $44A4
    ret                                           ; $44A7



; ================================================================================================================
; Mode1F_State06_SavePanel
; D.J. state 6, the save panel: A stores the tune (`Dj_StoreTune_Far`), B does not; either way the panel goes and
; the quit panel comes (state 7).
; -- cross-references, generated from the code --
; Calls: Dj_StoreTune_Far, DjPanel_HideSpritesUnderWindow, DjPanel_SlideIn, DjPanel_SlideOut,
;     DjPerf_AnimateSprites, DjPerf_UpdatePerformerTiles, Oam_ClearShadow, Oam_HideUnused (+ 1 more)
; Reads: hKeysNew
; Writes: hFarcallAArg
; Listed in: Mode1F_StateTable
; ================================================================================================================
; C: A: stores the tune (02:4A6B); slides the panel away; BGB watchpoint pass: ran only in mode 1F and state 06 (5044
; hits in 2 runs: 1F:06 x5044; roms/jp_rev_a/experiments/mode_state_wp/); C: the routine is executed in this build's
; coverage run and at most a quarter of its Japanese instructions are ...
Mode1F_State06_SavePanel::
    ; A: saved. B: not.
    call DjPerf_UpdatePerformerTiles              ; $44A8
    ldh a, [hKeysNew]                             ; $44AB
    bit PADB_B, a                                 ; $44AD
    jr nz, jr_005_44c7                            ; $44AF

    bit PADB_A, a                                 ; $44B1
    ret z                                         ; $44B3

    play_sfx3 SFX3_DELETE_DIALOG_FIRST            ; $44B4
    ldh [hFarcallAArg], a                         ; $44BB
    farcall Dj_StoreTune_Far                      ; $44BD
    jr jr_005_44ce                                ; $44C5

jr_005_44c7:
    play_sfx3 SFX3_DELETE_DIALOG_SECOND           ; $44C7

    ; The panel leaves, its contents are replaced by the quit question,
jr_005_44ce:
    call Oam_HideUnused                           ; $44CE
    rst Rst08_WaitVBlank                          ; $44D1
    call DjPerf_AnimateSprites                    ; $44D2
    call Oam_HideUnused                           ; $44D5
    call DjPanel_SlideIn                          ; $44D8

    ; and it comes back.
    farcopy Vram_CopyFromBank, Map_27_64B0_Mode1F_State06_SavePanel, $9c00, $00e0 ; $44DB
    call DjPanel_SlideOut                         ; $44E9
    call Oam_ClearShadow                          ; $44EC
    call DjPerf_UpdatePerformerTiles              ; $44EF
    call DjPanel_HideSpritesUnderWindow           ; $44F2
    next_state                                    ; $44F5
    ret                                           ; $44F9



; ================================================================================================================
; Mode1F_State07_QuitPanel
; D.J. state 7, the quit panel: A: back to the title (state 0, music off); B: the panel goes, the performer's
; tiles and the channel mask come back, the performance again (state 5).
; -- cross-references, generated from the code --
; Calls: DjEd_LoadPerformerTiles8D80, DjEd_LoadPerformerTiles9480, DjPanel_SlideIn, DjPerf_AnimateSprites,
;     DjPerf_NR51MaskFromChannels, DjPerf_UpdatePerformerTiles, Oam_HideUnused
; Reads: hKeysNew
; Listed in: Mode1F_StateTable
; ================================================================================================================
; C: A: back to the title; B: back to the performance; BGB watchpoint pass: ran only in mode 1F and state 07 (4322
; hits in 1 runs: 1F:07 x4322; roms/jp_rev_a/experiments/mode_state_wp/); C: the routine is executed in this build's
; coverage run and at most a quarter of its Japanese instructions are ...
Mode1F_State07_QuitPanel::
    call DjPerf_UpdatePerformerTiles              ; $44FA
    ldh a, [hKeysNew]                             ; $44FD
    bit PADB_A, a                                 ; $44FF
    jr z, jr_005_4534                             ; $4501

    play_sfx3 SFX3_DELETE_DIALOG_FIRST            ; $4503

    ; A: the title, in silence.
    call Oam_HideUnused                           ; $450A
    rst Rst08_WaitVBlank                          ; $450D
    call DjPerf_AnimateSprites                    ; $450E
    call Oam_HideUnused                           ; $4511
    call DjPanel_SlideIn                          ; $4514
    screen_off                                    ; $4517
    stat_irq_off                                  ; $451D
    play_music MUSIC_STOP                         ; $4527
    set_state STATE_1F_TITLE_INIT                 ; $452E
    ret                                           ; $4533


    ; B: the panel leaves, the performer's tiles come back to their place, and the channels their mask.
jr_005_4534:
    bit 1, a                                      ; $4534
    ret z                                         ; $4536

    play_sfx3 SFX3_DELETE_DIALOG_SECOND           ; $4537
    call Oam_HideUnused                           ; $453E
    rst Rst08_WaitVBlank                          ; $4541
    call DjPerf_AnimateSprites                    ; $4542
    call Oam_HideUnused                           ; $4545
    call DjPanel_SlideIn                          ; $4548
    ld c, $00                                     ; $454B
    call DjEd_LoadPerformerTiles8D80              ; $454D
    ld c, $02                                     ; $4550
    call DjEd_LoadPerformerTiles9480              ; $4552
    call DjPerf_NR51MaskFromChannels              ; $4555
    call DjPerf_AnimateSprites                    ; $4558
    set_state STATE_1F_PERFORMANCE                ; $455B
    ret                                           ; $4560



; ================================================================================================================
; Mode1F_State08_EditPagesSetup
; D.J. state 8, building the edit pages. The display: window at X $77, Y $64, SCY $FC (the background 4 lines
; lower). The performance's state and the wave staging are set up. The field cursors start at SOUND I 9, SOUND II
; 7, NOISE 5. The tiles and maps of the pages are loaded, with the page tabs in the window map ($9C00) and a black
; row at $9BE0. The wave graph's four tile sources are copied to `wLevelTileStaging`, and the STAT split at line
; $63 is switched on (handler 2). With the screen on, the SOUND I page's marks and its note row are drawn, then
; the fade in.
; -- cross-references, generated from the code --
; Calls: DjEd_DrawNoteRow, DjEd_DrawPageTabs, DjPerf_Init, DjSnd_BuildWaveStaging, Lcd_On, Mem_CopyFromBank,
;     Mem_FillBc1, Oam_ClearShadow (+ 3 more)
; Reads: wSound1DutyLen, wSound1Envelope, wSound1Modulation
; Writes: hLcdcShadow, hLycShadowSplit1, hScxBand1, hScxShadow, hScyBand1, hScyShadow, hSplit1Latch,
;     hStatHandlerIndex (+ 7 more)
; Takes the address of: hStatShadow, wDirtyFlag, wSound1Notes
; Listed in: Mode1F_StateTable
; ================================================================================================================
; C: builds the SOUND I / SOUND II / NOISE pages; wave graph and cursors
Mode1F_State08_EditPagesSetup::
    ; Display, palettes (OBP1 $D2), scroll and window.
    ld a, LCDCF_WIN9C00 | LCDCF_WINON | LCDCF_OBJON | LCDCF_BGON ; $4561
    ldh [hLcdcShadow], a                          ; $4563
    ld a, DMGPAL_0123_NORMAL                      ; $4565
    ld [wPaletteTarget], a                        ; $4567
    ld [wPaletteTarget + $1], a                   ; $456A
    ld a, $d2                                     ; $456D
    ld [wPaletteTarget + $2], a                   ; $456F
    xor a                                         ; $4572
    ldh [hScxShadow], a                           ; $4573
    ldh [hScxBand1], a                            ; $4575
    ld a, $fc                                     ; $4577
    ldh [hScyShadow], a                           ; $4579
    ldh [hScyBand1], a                            ; $457B
    ld a, $77                                     ; $457D
    ldh [hWxShadow], a                            ; $457F
    ld a, $64                                     ; $4581
    ldh [hWyShadow], a                            ; $4583

    ; The performance state, the wave staging, the three field cursors; the page marked to redraw.
    call DjPerf_Init                              ; $4585
    call DjSnd_BuildWaveStaging                   ; $4588
    ld a, $ff                                     ; $458B
    ld [wSound1FieldCursor + $1], a               ; $458D
    ld [wSound2FieldCursor + $1], a               ; $4590
    ld [wNoiseFieldCursor + $1], a                ; $4593
    ld a, $09                                     ; $4596
    ld [wSound1FieldCursor], a                    ; $4598
    ld a, $07                                     ; $459B
    ld [wSound2FieldCursor], a                    ; $459D
    ld a, $05                                     ; $45A0
    ld [wNoiseFieldCursor], a                     ; $45A2
    xor a                                         ; $45A5
    ld [wSound1FieldCursor + $2], a               ; $45A6
    ld [wSound2FieldCursor + $2], a               ; $45A9
    ld [wNoiseFieldCursor + $2], a                ; $45AC
    ld hl, wDirtyFlag                             ; $45AF
    set 0, [hl]                                   ; $45B2

    ; Tiles, the page map at $9800, the tabs at $9C00, a black row at $9BE0.
    farcopy Mem_CopyFromBank, Data_1C_6D60_Mode1F_State07_QuitPanel, $9000, $0500 ; $45B4
    farcopy Mem_CopyFromBank, Gfx_1C_7260_Mode1F_State08_EditPagesSetup, $8a00, $0600 ; $45C2
    farcopy Mem_CopyFromBank, Gfx_1C_7860_Mode1F_State08_EditPagesSetup, $8400, $0400 ; $45D0
    farcopy Mem_CopyFromBank, Gfx_1D_4000_Mode1F_State08_EditPagesSetup, $9500, $0300 ; $45DE
    farcopy Mem_CopyFromBank, Gfx_1D_4300_Mode1F_State08_EditPagesSetup, $8800, $0200 ; $45EC
    farcopy Mem_CopyFromBank, Map_23_68C0_Mode1F_State08_EditPagesSetup, $9800, $02c0 ; $45FA
    farcopy Mem_CopyFromBank, Map_27_7DB0_Mode1F_State08_EditPagesSetup, $9c00, $00c0 ; $4608
    ld hl, $9be0                                  ; $4616
    ld bc, $0020                                  ; $4619
    ld a, $ff                                     ; $461C
    call Mem_FillBc1                              ; $461E

    ; The wave graph's four tile sources, $80 bytes each, to `wLevelTileStaging`.
    farcopy Mem_CopyFromBank, Data_1C_6D60_Mode1F_State07_QuitPanel, wLevelTileStaging, $0080 ; $4621
    farcopy Mem_CopyFromBank, Src_1C_6E60_Mode1F_State08_EditPagesSetup, wLevelTileStaging + $80, $0080 ; $462F
    farcopy Mem_CopyFromBank, Src_1C_6F60_Mode1F_State08_EditPagesSetup, wLevelTileStaging + $100, $0080 ; $463D
    farcopy Mem_CopyFromBank, Src_1C_7060_Mode1F_State08_EditPagesSetup, wLevelTileStaging + $180, $0080 ; $464B

    ; The STAT split at line $63 (handler 2), the tabs, white palettes, screen on.
    ld a, $04                                     ; $4659
    ld [wWaveGraphPhase], a                       ; $465B
    ld a, $63                                     ; $465E
    ldh [hLycShadowSplit1], a                     ; $4660
    ldh [hSplit1Latch], a                         ; $4662
    ld hl, hStatShadow                            ; $4664
    set 6, [hl]                                   ; $4667
    ld hl, rIE                                    ; $4669
    set 1, [hl]                                   ; $466C
    ld a, $02                                     ; $466E
    ldh [hStatHandlerIndex], a                    ; $4670
    call Oam_ClearShadow                          ; $4672
    call DjEd_DrawPageTabs                        ; $4675
    call Pal_AllWhite                             ; $4678
    call Lcd_On                                   ; $467B

    ; The SOUND I page's marks: tile $C9 in column 1 of the row of `wSound1DutyLen` (row 3 + value), the envelope's
    ; tile ($DA + value) at $9884, tile $CA in column $11 of the row of `wSound1Modulation` byte 2; then the note row.
    ld a, [wSound1DutyLen]                        ; $467E
    swap a                                        ; $4681
    sla a                                         ; $4683
    ld c, a                                       ; $4685
    ld b, $00                                     ; $4686
    ld hl, $9861                                  ; $4688
    add hl, bc                                    ; $468B
    ld a, $c9                                     ; $468C
    call Vram_WriteByteSafe                       ; $468E
    ld a, [wSound1Envelope]                       ; $4691
    ld hl, $9884                                  ; $4694
    add $da                                       ; $4697
    call Vram_WriteByteSafe                       ; $4699
    ld a, [wSound1Modulation + $2]                ; $469C
    swap a                                        ; $469F
    sla a                                         ; $46A1
    ld c, a                                       ; $46A3
    ld b, $00                                     ; $46A4
    ld hl, $9871                                  ; $46A6
    add hl, bc                                    ; $46A9
    ld a, $ca                                     ; $46AA
    call Vram_WriteByteSafe                       ; $46AC
    ld de, wSound1Notes                           ; $46AF
    call DjEd_DrawNoteRow                         ; $46B2
    call Pal_FadeIn                               ; $46B5
    next_state                                    ; $46B8
    ret                                           ; $46BC



; ================================================================================================================
; DjEd_DrawPageTabs
; D.J. editor (mode $1F): Page tab sprites $A5 / $A7.
; -- cross-references, generated from the code --
; Called by: Mode1F_State08_EditPagesSetup, Mode1F_State09_PageSound1, Mode1F_State0A_PageSound2,
;     Mode1F_State0B_PageNoise
; Calls: Oam_AddMeta_B01_5D2B
; ================================================================================================================
; C: page tab sprites $A5 / $A7
DjEd_DrawPageTabs::
    ld bc, $0084                                  ; $46BD
    ld a, $a5                                     ; $46C0
    call Oam_AddMeta_B01_5D2B                     ; $46C2
    ld bc, $7f0e                                  ; $46C5
    ld a, $a7                                     ; $46C8
    call Oam_AddMeta_B01_5D2B                     ; $46CA
    ret                                           ; $46CD



; ================================================================================================================
; Mode1F_State09_PageSound1
; D.J. state 9, the SOUND I page: the field under the cursor (`DjS1_FieldDispatch`), the tune's clock, the values,
; the play cursor and loop bar, the sound. Select: the SOUND II page drawn (state $0A); B: back to the performance
; (state $0C); A with Start held: the score sheet is printed (`DjPrint_Job`).
; -- cross-references, generated from the code --
; Calls: DjEd_DrawNoteRow, DjEd_DrawPageTabs, DjEd_Tick, DjS1_DrawAllValues, DjS1_DrawCursorAndLoopBar,
;     DjS1_DrawModAndLoop, DjS1_FieldDispatch, DjSnd_Tick (+ 3 more)
; Reads: hKeysHeld, hKeysNew, wSound2Modulation, wSound2WaveLen
; Writes: wSound2FieldCursor
; Takes the address of: wSound2Notes
; Listed in: Mode1F_StateTable
; ================================================================================================================
; C: SOUND I page: field editor; redraw; page keys
Mode1F_State09_PageSound1::
    ; Each frame: the tabs, the field under the cursor, the tune's clock, the values, the cursors, the sound.
    call DjEd_DrawPageTabs                        ; $46CE
    call DjS1_FieldDispatch                       ; $46D1
    call DjEd_Tick                                ; $46D4
    call DjS1_DrawAllValues                       ; $46D7
    call DjS1_DrawCursorAndLoopBar                ; $46DA
    call DjSnd_Tick                               ; $46DD
    ldh a, [hKeysNew]                             ; $46E0

    ; Select: the SOUND II page drawn (its tiles, map, the value marks, the note row).
    bit PADB_SELECT, a                            ; $46E2
    jr z, jr_005_4754                             ; $46E4

    call Oam_HideUnused                           ; $46E6
    rst Rst08_WaitVBlank                          ; $46E9
    call DjEd_DrawPageTabs                        ; $46EA
    call DjS1_DrawModAndLoop                      ; $46ED
    call DjS1_DrawCursorAndLoopBar                ; $46F0
    farcopy Vram_CopyFromBank, Gfx_1D_4500_Mode1F_State09_PageSound1, $9500, $0300 ; $46F3
    farcopy Vram_CopyFromBank, Map_23_6B00_Mode1F_State09_PageSound1, $9840, $0080 ; $4701
    farcopy Vram_CopyFromBank, Gfx_1D_4800_Mode1F_State09_PageSound1, $8800, $0200 ; $470F
    ld a, [wSound2WaveLen]                        ; $471D
    swap a                                        ; $4720
    sla a                                         ; $4722
    ld c, a                                       ; $4724
    ld b, $00                                     ; $4725
    ld hl, $9861                                  ; $4727
    add hl, bc                                    ; $472A
    ld a, $cb                                     ; $472B
    call Vram_WriteByteSafe                       ; $472D
    ld a, [wSound2Modulation + $2]                ; $4730
    swap a                                        ; $4733
    sla a                                         ; $4735
    ld c, a                                       ; $4737
    ld b, $00                                     ; $4738
    ld hl, $9871                                  ; $473A
    add hl, bc                                    ; $473D
    ld a, $ca                                     ; $473E
    call Vram_WriteByteSafe                       ; $4740
    ld a, $ff                                     ; $4743
    ld [wSound2FieldCursor + $1], a               ; $4745
    ld de, wSound2Notes                           ; $4748
    call DjEd_DrawNoteRow                         ; $474B
    set_state STATE_1F_PAGE_SOUND2                ; $474E
    ret                                           ; $4753


    ; B: back to the performance.
jr_005_4754:
    bit 1, a                                      ; $4754
    jr z, jr_005_475e                             ; $4756

    set_state STATE_1F_RESTART                    ; $4758
    ret                                           ; $475D


    ; A with Start held: the score sheet printed.
jr_005_475e:
    ldh a, [hKeysHeld]                            ; $475E
    bit PADB_START, a                             ; $4760
    ret z                                         ; $4762

    ldh a, [hKeysNew]                             ; $4763
    bit PADB_A, a                                 ; $4765
    ret z                                         ; $4767

    jp DjPrint_Job                                ; $4768



; ================================================================================================================
; DjS1_FieldDispatch
; D.J. editor (mode $1F), SOUND I page: Rst $18 on the SOUND I field cursor.
; -- cross-references, generated from the code --
; Called by: Mode1F_State09_PageSound1
; Reads: wSound1FieldCursor
; ================================================================================================================
; C: rst $18 on the SOUND I field cursor
DjS1_FieldDispatch::
    ld a, [wSound1FieldCursor]                    ; $476B
    rst Rst18_JumpTable                           ; $476E


; ================================================================================================================
; DjS1_FieldTbl
; -- cross-references, generated from the code --
; Data: 24 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: 12 SOUND I field handlers; C: the Japanese bytes with relocated pointers only (every differing byte is in a word
; that maps through the byte map)
DjS1_FieldTbl::
    dw DjS1_Field00_Duty
    dw DjS1_Field01_EnvDir
    dw DjS1_Field02_Volume
    dw DjS1_Field03_EnvPeriod
    dw DjS1_Field04_Length
    dw DjS1_Field05_ModDepth
    dw DjS1_Field06_ModSpeed
    dw DjS1_Field07_ModMode
    dw DjS1_Field08_LoopLength
    dw DjS1_Field09_NoteGrid
    dw DjS1_Field0A_NoteEdit
    dw DjS1_Field0B_StereoEdit


; ================================================================================================================
; Mode1F_State0A_PageSound2
; D.J. state $0A, the SOUND II page, as state 9: Select goes on to NOISE (state $0B), B back to the performance.
; -- cross-references, generated from the code --
; Calls: DjEd_DrawNoteRow, DjEd_DrawPageTabNoise, DjEd_DrawPageTabs, DjEd_Tick, DjS2_DrawAllValues,
;     DjS2_FieldDispatch, DjS2_RedrawWaveGraphStep, DjS2_WaveGraphToVram (+ 6 more)
; Reads: hKeysNew, wNoiseEnvelope
; Writes: wNoiseFieldCursor
; Takes the address of: wNoiseNotes
; Listed in: Mode1F_StateTable
; ================================================================================================================
; C: SOUND II page
Mode1F_State0A_PageSound2::
    ; One frame of the page: tabs, field, tune, wave graph, sound.
    call DjEd_DrawPageTabs                        ; $4787
    call DjS2_FieldDispatch                       ; $478A
    call DjEd_Tick                                ; $478D
    call DjS2_RedrawWaveGraphStep                 ; $4790
    call DjS2_WaveRedrawTick                      ; $4793
    call DjS2_WaveRedrawColumns                   ; $4796
    call DjS2_WaveGraphToVram                     ; $4799
    call DjSnd_Tick                               ; $479C
    ldh a, [hKeysNew]                             ; $479F
    bit PADB_SELECT, a                            ; $47A1
    jr z, jr_005_4809                             ; $47A3

    ; Select: this page is left with its values drawn at rest,
    call Oam_HideUnused                           ; $47A5
    rst Rst08_WaitVBlank                          ; $47A8
    call DjEd_DrawPageTabs                        ; $47A9
    call DjS2_DrawAllValues                       ; $47AC
    call DjS2_WaveRedrawTick                      ; $47AF
    farcopy Vram_CopyFromBank, Map_23_6C00_Mode1F_State0A_PageSound2, $9840, $0080 ; $47B2

    ; the NOISE panel takes its place in two steps,
    farcopy Vram_CopyFromBank, Gfx_1D_4A00_Mode1F_State0A_PageSound2, $9500, $0300 ; $47C0
    farcopy Vram_CopyFromBank, Map_23_6B80_Mode1F_State0A_PageSound2, $9840, $0080 ; $47CE
    farcopy Vram_CopyFromBank, Gfx_1D_4D00_Mode1F_State0A_PageSound2, $8800, $0200 ; $47DC

    ; with its envelope and its notes.
    call DjEd_DrawPageTabNoise                    ; $47EA
    ld a, [wNoiseEnvelope]                        ; $47ED
    ld hl, $9884                                  ; $47F0
    add $da                                       ; $47F3
    call Vram_WriteByteSafe                       ; $47F5
    ld a, $ff                                     ; $47F8
    ld [wNoiseFieldCursor + $1], a                ; $47FA
    ld de, wNoiseNotes                            ; $47FD
    call DjEd_DrawNoteRow                         ; $4800
    set_state STATE_1F_PAGE_NOISE                 ; $4803
    ret                                           ; $4808


    ; B: the performance.
jr_005_4809:
    bit 1, a                                      ; $4809
    ret z                                         ; $480B

    set_state STATE_1F_RESTART                    ; $480C
    ret                                           ; $4811



; ================================================================================================================
; DjS2_FieldDispatch
; D.J. editor (mode $1F), SOUND II page: Rst $18 on the SOUND II field cursor.
; -- cross-references, generated from the code --
; Called by: Mode1F_State0A_PageSound2
; Reads: wSound2FieldCursor
; ================================================================================================================
; C: rst $18 on the SOUND II field cursor
DjS2_FieldDispatch::
    ld a, [wSound2FieldCursor]                    ; $4812
    rst Rst18_JumpTable                           ; $4815


; ================================================================================================================
; DjS2_FieldTbl
; -- cross-references, generated from the code --
; Data: 20 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: 10 SOUND II field handlers; C: the Japanese bytes with relocated pointers only (every differing byte is in a word
; that maps through the byte map)
DjS2_FieldTbl::
    dw DjS2_Field00_WavePattern
    dw DjS2_Field01_WaveGrid
    dw DjS2_Field02_Length
    dw DjS2_Field03_ModDepth
    dw DjS2_Field04_ModSpeed
    dw DjS2_Field05_ModMode
    dw DjS2_Field06_LoopLength
    dw DjS2_Field07_NoteGrid
    dw DjS2_Field08_NoteEdit
    dw DjS2_Field09_StereoEdit


; ================================================================================================================
; Mode1F_State0B_PageNoise
; D.J. state $0B, the NOISE page, as state 9: Select goes back to SOUND I (state 9), B back to the performance.
; -- cross-references, generated from the code --
; Calls: DjEd_DrawNoteRow, DjEd_DrawPageTabNoise, DjEd_DrawPageTabs, DjEd_Tick, DjNs_DrawAllValues,
;     DjNs_DrawPlayCursor, DjNs_FieldDispatch, DjSnd_Tick (+ 3 more)
; Reads: hKeysNew, wSound1DutyLen, wSound1Envelope, wSound1Modulation
; Writes: wSound1FieldCursor
; Takes the address of: wSound1Notes
; Listed in: Mode1F_StateTable
; ================================================================================================================
; C: NOISE page
Mode1F_State0B_PageNoise::
    ; Each frame: the tabs, the field under the cursor, the tune's clock, the values, the cursors, the sound.
    call DjEd_DrawPageTabs                        ; $482A
    call DjEd_DrawPageTabNoise                    ; $482D
    call DjNs_FieldDispatch                       ; $4830
    call DjEd_Tick                                ; $4833
    call DjNs_DrawAllValues                       ; $4836
    call DjNs_DrawPlayCursor                      ; $4839
    call DjSnd_Tick                               ; $483C
    ldh a, [hKeysNew]                             ; $483F

    ; Select: the SOUND I page drawn (its tiles, map, the value marks, the note row).
    bit PADB_SELECT, a                            ; $4841
    jr z, jr_005_48be                             ; $4843

    call Oam_HideUnused                           ; $4845
    rst Rst08_WaitVBlank                          ; $4848
    call DjEd_DrawPageTabs                        ; $4849
    call DjNs_DrawAllValues                       ; $484C
    call DjNs_DrawPlayCursor                      ; $484F
    farcopy Vram_CopyFromBank, Gfx_1D_4000_Mode1F_State08_EditPagesSetup, $9500, $0300 ; $4852
    farcopy Vram_CopyFromBank, Map_23_6900_Mode1F_State0B_PageNoise, $9840, $0080 ; $4860
    farcopy Vram_CopyFromBank, Gfx_1D_4300_Mode1F_State08_EditPagesSetup, $8800, $0200 ; $486E
    ld a, [wSound1DutyLen]                        ; $487C
    swap a                                        ; $487F
    sla a                                         ; $4881
    ld c, a                                       ; $4883
    ld b, $00                                     ; $4884
    ld hl, $9861                                  ; $4886
    add hl, bc                                    ; $4889
    ld a, $c9                                     ; $488A
    call Vram_WriteByteSafe                       ; $488C
    ld a, [wSound1Envelope]                       ; $488F
    ld hl, $9884                                  ; $4892
    add $da                                       ; $4895
    call Vram_WriteByteSafe                       ; $4897
    ld a, [wSound1Modulation + $2]                ; $489A
    swap a                                        ; $489D
    sla a                                         ; $489F
    ld c, a                                       ; $48A1
    ld b, $00                                     ; $48A2
    ld hl, $9871                                  ; $48A4
    add hl, bc                                    ; $48A7
    ld a, $ca                                     ; $48A8
    call Vram_WriteByteSafe                       ; $48AA
    ld a, $ff                                     ; $48AD
    ld [wSound1FieldCursor + $1], a               ; $48AF
    ld de, wSound1Notes                           ; $48B2
    call DjEd_DrawNoteRow                         ; $48B5
    set_state STATE_1F_PAGE_SOUND1                ; $48B8
    ret                                           ; $48BD


    ; B: back to the performance.
jr_005_48be:
    bit 1, a                                      ; $48BE
    ret z                                         ; $48C0

    set_state STATE_1F_RESTART                    ; $48C1
    ret                                           ; $48C6



; ================================================================================================================
; DjEd_DrawPageTabNoise
; D.J. editor (mode $1F): Tab sprite $A6.
; -- cross-references, generated from the code --
; Called by: Mode1F_State0A_PageSound2, Mode1F_State0B_PageNoise
; Calls: Oam_AddMeta_B01_5D2B
; ================================================================================================================
; C: tab sprite $A6. L3 pass: executed in BGB in the scenarios dj_perf_start_noise 1F:0A, dj_perf_start_noise 1F:0B,
; dj_print_noise 1F:0A, dj_print_noise 1F:0B (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
DjEd_DrawPageTabNoise::
    ld bc, $062f                                  ; $48C7
    ld a, $a6                                     ; $48CA
    call Oam_AddMeta_B01_5D2B                     ; $48CC
    ret                                           ; $48CF



; ================================================================================================================
; DjNs_FieldDispatch
; D.J. editor (mode $1F), NOISE page: Rst $18 on the NOISE field cursor.
; -- cross-references, generated from the code --
; Called by: Mode1F_State0B_PageNoise
; Reads: wNoiseFieldCursor
; ================================================================================================================
; C: rst $18 on the NOISE field cursor
DjNs_FieldDispatch::
    ld a, [wNoiseFieldCursor]                     ; $48D0
    rst Rst18_JumpTable                           ; $48D3


; ================================================================================================================
; DjNs_FieldTbl
; -- cross-references, generated from the code --
; Data: 16 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: 8 NOISE field handlers; C: the Japanese bytes with relocated pointers only (every differing byte is in a word
; that maps through the byte map)
DjNs_FieldTbl::
    dw DjNs_Field00_EnvDir
    dw DjNs_Field01_Volume
    dw DjNs_Field02_EnvPeriod
    dw DjNs_Field03_Gate
    dw DjNs_Field04_LoopLength
    dw DjNs_Field05_NoteGrid
    dw DjNs_Field06_NoteEdit
    dw DjNs_Field07_StereoEdit


; ================================================================================================================
; Mode1F_State0C_Restart
; D.J. state $0C: screen off, the performance screen built again (state 4).
; -- cross-references, generated from the code --
; Listed in: Mode1F_StateTable
; ================================================================================================================
; C: back to state 04 with a fade
Mode1F_State0C_Restart::
    set_state STATE_1F_PERFORMANCE_SETUP          ; $48E4
    screen_off                                    ; $48E9
    stat_irq_off                                  ; $48EF
    ret                                           ; $48F9



; ================================================================================================================
; DjEd_StepValueA_UpRaises
; While A is held: Down (new, with repeat) lowers A down to B, Up raises it up to C, each with its blip; Up and
; Down are then cleared from the held, new and repeat keys so they do not move the field cursor.
; -- cross-references, generated from the code --
; Called by: DjNs_Field01_Edit, DjNs_Field02_Edit, DjNs_Field03_Edit, DjNs_Field04_Edit, DjS1_Field02_Edit,
;     DjS1_Field03_Edit, DjS1_Field04_Edit, DjS1_Field05_Edit (+ 7 more)
; Takes the address of: hKeysHeld, hKeysNewRepeat
; ================================================================================================================
; C: A held: Left / Right steps A within [B;C] with auto repeat and a blip (variant 1)
DjEd_StepValueA_UpRaises::
    ; Only with A held.
    ld hl, hKeysHeld                              ; $48FA
    bit 0, [hl]                                   ; $48FD
    ret z                                         ; $48FF

    ; Down.
    ld hl, hKeysNewRepeat                         ; $4900
    bit 7, [hl]                                   ; $4903
    jr z, jr_005_4914                             ; $4905

    cp b                                          ; $4907
    jr z, jr_005_4923                             ; $4908

    ui_sfx $03                                    ; $490A
    dec a                                         ; $4911
    jr jr_005_4923                                ; $4912

    ; Up.
jr_005_4914:
    bit 6, [hl]                                   ; $4914
    jr z, jr_005_4923                             ; $4916

    cp c                                          ; $4918
    jr z, jr_005_4923                             ; $4919

    ui_sfx $02                                    ; $491B
    inc a                                         ; $4922

    ; The keys are used up: the three key bytes (held, new, repeat) lose both directions.
jr_005_4923:
    ld hl, hKeysHeld                              ; $4923
    res 7, [hl]                                   ; $4926
    res 6, [hl]                                   ; $4928
    inc hl                                        ; $492A
    res 7, [hl]                                   ; $492B
    res 6, [hl]                                   ; $492D
    inc hl                                        ; $492F
    res 7, [hl]                                   ; $4930
    res 6, [hl]                                   ; $4932
    ret                                           ; $4934



; ================================================================================================================
; DjEd_StepValueA_DownRaises
; While A is held: Up lowers A down to B, Down raises it up to C (a list read downwards), with blips; Up and Down
; are then cleared from the key bytes.
; -- cross-references, generated from the code --
; Called by: DjNs_Field00_Edit, DjS1_Field00_Edit, DjS1_Field01_Edit, DjS1_Field07_Edit, DjS2_Field00_Edit,
;     DjS2_Field05_Edit
; Takes the address of: hKeysHeld, hKeysNewRepeat
; ================================================================================================================
; C: same for Up / Down (bits 6 / 7)
DjEd_StepValueA_DownRaises::
    ; Only with A held.
    ld hl, hKeysHeld                              ; $4935
    bit 0, [hl]                                   ; $4938
    ret z                                         ; $493A

    ; Up.
    ld hl, hKeysNewRepeat                         ; $493B
    bit 6, [hl]                                   ; $493E
    jr z, jr_005_494f                             ; $4940

    cp b                                          ; $4942
    jr z, jr_005_495e                             ; $4943

    ui_sfx $06                                    ; $4945
    dec a                                         ; $494C
    jr jr_005_495e                                ; $494D

    ; Down.
jr_005_494f:
    bit 7, [hl]                                   ; $494F
    jr z, jr_005_495e                             ; $4951

    cp c                                          ; $4953
    jr z, jr_005_495e                             ; $4954

    ui_sfx $07                                    ; $4956
    inc a                                         ; $495D

    ; The keys are used up: the three key bytes (held, new, repeat) lose both directions.
jr_005_495e:
    ld hl, hKeysHeld                              ; $495E
    res 7, [hl]                                   ; $4961
    res 6, [hl]                                   ; $4963
    inc hl                                        ; $4965
    res 7, [hl]                                   ; $4966
    res 6, [hl]                                   ; $4968
    inc hl                                        ; $496A
    res 7, [hl]                                   ; $496B
    res 6, [hl]                                   ; $496D
    ret                                           ; $496F



; ================================================================================================================
; DjEd_StepValueA_LeftRight
; While A is held: Left lowers A down to B, Right raises it up to C, with blips; Left and Right are then cleared
; from the key bytes.
; -- cross-references, generated from the code --
; Called by: DjNs_Field04_Edit, DjS1_Field08_Edit, DjS2_Field01_Edit, DjS2_Field06_Edit
; Takes the address of: hKeysHeld, hKeysNewRepeat
; ================================================================================================================
; C: same for Left / Right (bits 5 / 4)
DjEd_StepValueA_LeftRight::
    ; Only with A held.
    ld hl, hKeysHeld                              ; $4970
    bit 0, [hl]                                   ; $4973
    ret z                                         ; $4975

    ; Left.
    ld hl, hKeysNewRepeat                         ; $4976
    bit 5, [hl]                                   ; $4979
    jr z, jr_005_498a                             ; $497B

    cp b                                          ; $497D
    jr z, jr_005_4999                             ; $497E

    ui_sfx $06                                    ; $4980
    dec a                                         ; $4987
    jr jr_005_4999                                ; $4988

    ; Right.
jr_005_498a:
    bit 4, [hl]                                   ; $498A
    jr z, jr_005_4999                             ; $498C

    cp c                                          ; $498E
    jr z, jr_005_4999                             ; $498F

    ui_sfx $07                                    ; $4991
    inc a                                         ; $4998

    ; The keys are used up: the three key bytes (held, new, repeat) lose both directions.
jr_005_4999:
    ld hl, hKeysHeld                              ; $4999
    res 4, [hl]                                   ; $499C
    res 5, [hl]                                   ; $499E
    inc hl                                        ; $49A0
    res 4, [hl]                                   ; $49A1
    res 5, [hl]                                   ; $49A3
    inc hl                                        ; $49A5
    res 4, [hl]                                   ; $49A6
    res 5, [hl]                                   ; $49A8
    ret                                           ; $49AA



; ================================================================================================================
; DjEd_StepLeftRight
; Left (new, with repeat) lowers A down to B, Right raises it up to C, with a blip; no A needed, the keys are left
; as they are.
; -- cross-references, generated from the code --
; Called by: DjNs_Field05_Edit, DjNs_Field06_Edit, DjNs_Field07_Edit, DjPerf_Input, DjS1_Field09_Edit,
;     DjS1_Field0A_Edit, DjS1_Field0B_Edit, DjS2_Field07_Edit (+ 2 more)
; Takes the address of: hKeysNewRepeat
; ================================================================================================================
; C: Left / Right step A between B and C (no A held needed)
DjEd_StepLeftRight::
    ; Left, down to B.
    ld hl, hKeysNewRepeat                         ; $49AB
    bit 5, [hl]                                   ; $49AE
    jr z, jr_005_49bd                             ; $49B0

    cp b                                          ; $49B2
    ret z                                         ; $49B3

    ui_sfx $08                                    ; $49B4
    dec a                                         ; $49BB
    ret                                           ; $49BC


    ; Right, up to C.
jr_005_49bd:
    bit 4, [hl]                                   ; $49BD
    ret z                                         ; $49BF

    cp c                                          ; $49C0
    ret z                                         ; $49C1

    ui_sfx $08                                    ; $49C2
    inc a                                         ; $49C9
    ret                                           ; $49CA



; ================================================================================================================
; DjEd_StepUpDown
; D.J. editor (mode $1F): Up / Down step A between B and C.
; -- cross-references, generated from the code --
; Called by: DjNs_Field06_Edit
; Takes the address of: hKeysNewRepeat
; ================================================================================================================
; C: Up / Down step A between B and C
DjEd_StepUpDown::
    ; Up, down to B.
    ld hl, hKeysNewRepeat                         ; $49CB
    bit 6, [hl]                                   ; $49CE
    jr z, jr_005_49dd                             ; $49D0

    cp b                                          ; $49D2
    ret z                                         ; $49D3

    ui_sfx $08                                    ; $49D4
    dec a                                         ; $49DB
    ret                                           ; $49DC


    ; Down, up to C.
jr_005_49dd:
    bit 7, [hl]                                   ; $49DD
    ret z                                         ; $49DF

    cp c                                          ; $49E0
    ret z                                         ; $49E1

    ui_sfx $08                                    ; $49E2
    inc a                                         ; $49E9
    ret                                           ; $49EA



; ================================================================================================================
; DjEd_StepDownUp
; D.J. editor (mode $1F): Down / Up step with auto repeat.
; -- cross-references, generated from the code --
; Called by: DjPerf_Input_LevelKeys, DjPerf_Input_Tbl54F7
; Takes the address of: hKeysNewRepeat
; ================================================================================================================
; C: Down / Up step with auto repeat
DjEd_StepDownUp::
    ; Down, down to B.
    ld hl, hKeysNewRepeat                         ; $49EB
    bit 7, [hl]                                   ; $49EE
    jr z, jr_005_49fd                             ; $49F0

    cp b                                          ; $49F2
    ret z                                         ; $49F3

    ui_sfx $08                                    ; $49F4
    dec a                                         ; $49FB
    ret                                           ; $49FC


    ; Up, up to C.
jr_005_49fd:
    bit 6, [hl]                                   ; $49FD
    ret z                                         ; $49FF

    cp c                                          ; $4A00
    ret z                                         ; $4A01

    ui_sfx $08                                    ; $4A02
    inc a                                         ; $4A09
    ret                                           ; $4A0A



; ================================================================================================================
; DjEd_Tick
; The tune's clock (nothing while paused): `wTempo` is added to the 16-bit `wTempoAcc` every frame; each time it
; reaches 900 ($384, subtracted) the three channels' play steps move by `wPerfStepIncrement` (+1, or -1 backwards)
; and `wTickFlag` is set; each step wraps within its channel's loop length (both ways).
; -- cross-references, generated from the code --
; Called by: Mode1F_State05_Performance, Mode1F_State09_PageSound1, Mode1F_State0A_PageSound2,
;     Mode1F_State0B_PageNoise
; Reads: wPerfPaused, wTempo
; Writes: wTickFlag
; Takes the address of: wTempoAcc, wTickFlag
; ================================================================================================================
; C: tempo accumulator: +tempo each frame; tick at 900; advances the three playback steps; C: called from an
; instruction that the port pairs with a Japanese call to the Japanese routine (same callee, same context)
DjEd_Tick::
    ; No tick while paused; tempo added to the 16-bit accumulator.
    xor a                                         ; $4A0B
    ld [wTickFlag], a                             ; $4A0C
    ld a, [wPerfPaused]                           ; $4A0F
    and a                                         ; $4A12
    ret nz                                        ; $4A13

    ld a, [wTempo]                                ; $4A14
    ld hl, wTempoAcc                              ; $4A17
    add [hl]                                      ; $4A1A
    ld [hl+], a                                   ; $4A1B
    jr nc, jr_005_4a1f                            ; $4A1C

    inc [hl]                                      ; $4A1E

    ; Below 900: no step. Else 900 subtracted and the three play steps moved by the increment (+1 or -1).
jr_005_4a1f:
    ld a, [hl-]                                   ; $4A1F
    cp $03                                        ; $4A20
    ret c                                         ; $4A22

    ld a, [hl]                                    ; $4A23
    jr nz, jr_005_4a29                            ; $4A24

    cp $84                                        ; $4A26
    ret c                                         ; $4A28

jr_005_4a29:
    sub $84                                       ; $4A29
    ld [hl+], a                                   ; $4A2B
    ld a, [hl]                                    ; $4A2C
    sbc $03                                       ; $4A2D
    ld [hl], a                                    ; $4A2F
    ld hl, wTickFlag                              ; $4A30
    inc [hl]                                      ; $4A33
    ret                                           ; $4A34



; ================================================================================================================
; DjEd_ResetCursors
; D.J. editor (mode $1F): Field cursors to their first fields and steps to 0.
; -- cross-references, generated from the code --
; Called by: Mode1F_State03_MenuPerformer
; Writes: wNoiseFieldCursor, wNoisePlayStep, wSound1FieldCursor, wSound1PlayStep, wSound2FieldCursor,
;     wSound2PlayStep
; ================================================================================================================
; C: field cursors to their first fields and steps to 0
DjEd_ResetCursors::
    ; $FF: the previous field, so that each page draws its cursor afresh.
    ld a, $ff                                     ; $4A35
    ld [wSound1FieldCursor + $1], a               ; $4A37
    ld [wSound2FieldCursor + $1], a               ; $4A3A
    ld [wNoiseFieldCursor + $1], a                ; $4A3D

    ; The first field of each page.
    ld a, $09                                     ; $4A40
    ld [wSound1FieldCursor], a                    ; $4A42
    ld a, $07                                     ; $4A45
    ld [wSound2FieldCursor], a                    ; $4A47
    ld a, $05                                     ; $4A4A
    ld [wNoiseFieldCursor], a                     ; $4A4C
    xor a                                         ; $4A4F
    ld [wSound1FieldCursor + $2], a               ; $4A50
    ld [wSound2FieldCursor + $2], a               ; $4A53
    ld [wNoiseFieldCursor + $2], a                ; $4A56

    ; The three channels back to step 0.
    xor a                                         ; $4A59
    ld [wSound1PlayStep], a                       ; $4A5A
    ld [wSound2PlayStep], a                       ; $4A5D
    ld [wNoisePlayStep], a                        ; $4A60
    ret                                           ; $4A63



; ================================================================================================================
; DjEd_StepAndDrawPlayCursor
; Calls DjEd_ApplyStepIncrement, then falls into DjEd_DrawPlayCursor; new in this build (3 callers).
; -- cross-references, generated from the code --
; Called by: DjNs_DrawPlayCursor, DjS1_DrawCursorAndLoopBar, DjS2_WaveRedrawTick
; Calls: DjEd_ApplyStepIncrement
; ================================================================================================================
; C: calls DjEd_ApplyStepIncrement, then falls into DjEd_DrawPlayCursor; new in this build (3 callers); code read
DjEd_StepAndDrawPlayCursor::
    call DjEd_ApplyStepIncrement                  ; $4A64


; ================================================================================================================
; DjEd_DrawPlayCursor
; D.J. editor (mode $1F): Playback step cursor sprite.
; -- cross-references, generated from the code --
; Calls: Oam_AddMeta_B01_5D2B
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: playback step cursor sprite
DjEd_DrawPlayCursor::
    ; 8 pixels per step; the first step of each beat (4 steps) has its own picture.
    push af                                       ; $4A67
    sla a                                         ; $4A68
    sla a                                         ; $4A6A
    sla a                                         ; $4A6C
    add $1d                                       ; $4A6E
    ld b, a                                       ; $4A70
    ld c, $49                                     ; $4A71
    pop af                                        ; $4A73
    and $03                                       ; $4A74
    jr nz, jr_005_4a7c                            ; $4A76

    ld a, $7a                                     ; $4A78
    jr jr_005_4a7e                                ; $4A7A

jr_005_4a7c:
    ld a, $7b                                     ; $4A7C

jr_005_4a7e:
    call Oam_AddMeta_B01_5D2B                     ; $4A7E
    ret                                           ; $4A81



; ================================================================================================================
; DjEd_DrawNoteStepCursor
; D.J. editor: the cursor on a note step.
; -- cross-references, generated from the code --
; Called by: DjNs_Field05_DrawCursor, DjNs_Field06_DrawCursor, DjNs_Field07_DrawCursor, DjS1_Field09_DrawCursor,
;     DjS1_Field0A_DrawCursor, DjS1_Field0B_DrawCursor, DjS2_Field07_DrawCursor, DjS2_Field08_DrawCursor (+ 1
;     more)
; Calls: DjEd_ColumnVisible, Oam_AddMeta_B01_5D2B
; ================================================================================================================
; C
DjEd_DrawNoteStepCursor::
    ; The note of the step; its picture, Y and X are in a 3-byte record.
    ld c, a                                       ; $4A82
    ld b, $00                                     ; $4A83
    add hl, bc                                    ; $4A85
    ld a, [hl]                                    ; $4A86
    ld c, a                                       ; $4A87
    sla a                                         ; $4A88
    add c                                         ; $4A8A
    ld c, a                                       ; $4A8B
    ld b, $00                                     ; $4A8C
    ld hl, DjEd_DrawNoteStepCursor_Tbl4BF8        ; $4A8E
    add hl, bc                                    ; $4A91
    ld a, [hl+]                                   ; $4A92
    push af                                       ; $4A93
    ld a, [hl+]                                   ; $4A94
    ld c, a                                       ; $4A95
    call DjEd_ColumnVisible                       ; $4A96
    pop af                                        ; $4A99
    call Oam_AddMeta_B01_5D2B                     ; $4A9A
    ret                                           ; $4A9D



; ================================================================================================================
; DjEd_ColumnVisible
; Keeps the note column at [HL] on screen: when its x minus the scroll `hScxBand1` is below $18 or from $60, the
; scroll moves (within 0-$90) so that it sits at $18 or $60; returns its screen x in B.
; -- cross-references, generated from the code --
; Called by: DjEd_DrawNoteCursorBlink, DjEd_DrawNoteStepCursor
; Takes the address of: hScxBand1
; ================================================================================================================
; C: tests whether a column is inside the scrolled window. L3 pass: not reached by the 206 BGB replays; executed in
; the organic runs of the core emulator (coverage/results/merged_state/cov.npz)
DjEd_ColumnVisible::
    ; Screen x = x - scroll; in the window: nothing to move.
    ld a, [hl]                                    ; $4A9E
    ld b, a                                       ; $4A9F
    ld hl, hScxBand1                              ; $4AA0
    sub [hl]                                      ; $4AA3
    jr c, jr_005_4ab0                             ; $4AA4

    cp $18                                        ; $4AA6
    jr c, jr_005_4ab0                             ; $4AA8

    cp $60                                        ; $4AAA
    jr nc, jr_005_4abc                            ; $4AAC

    ld b, a                                       ; $4AAE
    ret                                           ; $4AAF


    ; Too far left: scroll to x - $18,
jr_005_4ab0:
    ld a, b                                       ; $4AB0
    sub $18                                       ; $4AB1
    jr c, jr_005_4ab9                             ; $4AB3

    ld [hl], a                                    ; $4AB5
    ld b, $18                                     ; $4AB6
    ret                                           ; $4AB8


    ; not under 0.
jr_005_4ab9:
    xor a                                         ; $4AB9
    ld [hl], a                                    ; $4ABA
    ret                                           ; $4ABB


    ; Too far right: scroll to x - $60,
jr_005_4abc:
    ld a, b                                       ; $4ABC
    sub $60                                       ; $4ABD
    cp $90                                        ; $4ABF
    jr nc, jr_005_4ac7                            ; $4AC1

    ld [hl], a                                    ; $4AC3
    ld b, $60                                     ; $4AC4
    ret                                           ; $4AC6


    ; not over $90.
jr_005_4ac7:
    ld [hl], $90                                  ; $4AC7
    ld a, b                                       ; $4AC9
    sub $90                                       ; $4ACA
    ld b, a                                       ; $4ACC
    ret                                           ; $4ACD



; ================================================================================================================
; DjEd_DrawNoteMarker
; The marker under note step A of the grid: x = 8 A + $1C, y $57, through the blink tail with the table offset
; $0F.
; -- cross-references, generated from the code --
; Called by: DjNs_Field05_DrawCursor, DjS1_Field09_DrawCursor, DjS2_Field07_DrawCursor
; ================================================================================================================
; C: L3 pass: not reached by the 206 BGB replays; executed in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz)
DjEd_DrawNoteMarker::
    push af                                       ; $4ACE
    sla a                                         ; $4ACF
    sla a                                         ; $4AD1
    sla a                                         ; $4AD3
    add $1c                                       ; $4AD5
    ld b, a                                       ; $4AD7
    ld c, $57                                     ; $4AD8
    ld de, $000f                                  ; $4ADA
    jp DjEd_DrawNoteCursor_BlinkTail              ; $4ADD



; ================================================================================================================
; DjEd_DrawNoteCursorBlink
; D.J. editor (mode $1F): Blinking cursor on the note grid (blink table at 4B2E).
; -- cross-references, generated from the code --
; Called by: DjNs_Field06_DrawCursor, DjS1_Field0A_DrawCursor, DjS2_Field08_DrawCursor
; Calls: DjEd_ColumnVisible
; ================================================================================================================
; C: blinking cursor on the note grid (blink table at 4B2E)
DjEd_DrawNoteCursorBlink::
    ; The note's record: Y, then X after the scroll.
    ld c, a                                       ; $4AE0
    ld b, $00                                     ; $4AE1
    add hl, bc                                    ; $4AE3
    ld a, [hl]                                    ; $4AE4
    push af                                       ; $4AE5
    ld c, a                                       ; $4AE6
    sla a                                         ; $4AE7
    add c                                         ; $4AE9
    ld c, a                                       ; $4AEA
    ld b, $00                                     ; $4AEB
    ld hl, DjEd_DrawNoteCursorBlink_Tbl4BF9       ; $4AED
    add hl, bc                                    ; $4AF0
    ld c, [hl]                                    ; $4AF1
    inc hl                                        ; $4AF2
    call DjEd_ColumnVisible                       ; $4AF3

    ; D = 0 and E = $25: the two notes with their own picture.
    ld de, $0025                                  ; $4AF6


; ================================================================================================================
; DjEd_DrawNoteCursor_BlinkTail
; D.J. editor (mode $1F): Shared tail of DjEd_DrawNoteMarker and DjEd_DrawNoteCursorBlink: frame from the blink
; table 4B2E by the phase $D893, +4 / +2 when A = D / E, Oam_AddMeta_B01_5D47, then advances the blink counter
; $D892 / phase $D893.
; -- cross-references, generated from the code --
; Jumped to from: DjEd_DrawNoteMarker
; Calls: Oam_AddMeta_B01_5D2B
; Reads: wSndNoteBlinkCounter, wSndNoteBlinkPhase
; Writes: wSndNoteBlinkCounter
; Takes the address of: wSndNoteBlinkPhase
; ================================================================================================================
; C: shared tail of DjEd_DrawNoteMarker and DjEd_DrawNoteCursorBlink: frame from the blink table 4B2E by the phase
; $D893, +4 / +2 when A = D / E, Oam_AddMeta_B01_5D47, then advances the blink counter $D892 / phase $D893 (branch
; target; code read)
DjEd_DrawNoteCursor_BlinkTail::
    ; 4 phases, 2 bytes each: picture and duration. The note itself is compared with D and E.
    push de                                       ; $4AF9
    ld a, [wSndNoteBlinkPhase]                    ; $4AFA
    and $03                                       ; $4AFD
    sla a                                         ; $4AFF
    ld e, a                                       ; $4B01
    ld d, $00                                     ; $4B02
    ld hl, DjEd_DrawNoteCursorBlink_Tbl4B2E       ; $4B04
    add hl, de                                    ; $4B07
    pop de                                        ; $4B08
    pop af                                        ; $4B09
    cp d                                          ; $4B0A
    jr z, jr_005_4b13                             ; $4B0B

    cp e                                          ; $4B0D
    jr z, jr_005_4b17                             ; $4B0E

    xor a                                         ; $4B10
    jr jr_005_4b19                                ; $4B11

jr_005_4b13:
    ld a, $04                                     ; $4B13
    jr jr_005_4b19                                ; $4B15

jr_005_4b17:
    ld a, $02                                     ; $4B17

    ; The duration is over: the next phase.
jr_005_4b19:
    add [hl]                                      ; $4B19
    call Oam_AddMeta_B01_5D2B                     ; $4B1A
    inc hl                                        ; $4B1D
    ld a, [wSndNoteBlinkCounter]                  ; $4B1E
    cp [hl]                                       ; $4B21
    jr c, jr_005_4b29                             ; $4B22

    ld hl, wSndNoteBlinkPhase                     ; $4B24
    inc [hl]                                      ; $4B27
    xor a                                         ; $4B28

jr_005_4b29:
    inc a                                         ; $4B29
    ld [wSndNoteBlinkCounter], a                  ; $4B2A
    ret                                           ; $4B2D



; ================================================================================================================
; DjEd_DrawNoteCursorBlink_Tbl4B2E
; -- cross-references, generated from the code --
; Data: 8 bytes
; Address taken by: DjEd_DrawNoteCursor_BlinkTail
; ================================================================================================================
; C: auto: 8 bytes, bytes; referenced by DjEd_DrawNoteCursorBlink. L3 pass: not reached by the 206 BGB replays; read
; in the organic runs of the core emulator (coverage/results/merged_state/cov.npz, first read in mode 1F)
DjEd_DrawNoteCursorBlink_Tbl4B2E::
    db $8c, $15, $8d, $04, $8c, $05, $8d, $02


; ================================================================================================================
; DjEd_DrawNoteColumn
; D.J. editor: a column of the note grid.
; -- cross-references, generated from the code --
; Called by: DjNs_Field05_DrawCursor, DjNs_Field06_DrawCursor, DjNs_Field07_DrawCursor, DjS1_Field09_DrawCursor,
;     DjS1_Field0A_DrawCursor, DjS1_Field0B_DrawCursor, DjS2_Field07_DrawCursor, DjS2_Field08_DrawCursor (+ 1
;     more)
; Calls: Oam_AddMeta_B01_5D2B
; ================================================================================================================
; C
DjEd_DrawNoteColumn::
    ; The entry of the note (its low nibble), an offset relative to its place.
    ld c, a                                       ; $4B36
    ld b, $00                                     ; $4B37
    add hl, bc                                    ; $4B39
    ld a, [hl]                                    ; $4B3A
    and $0f                                       ; $4B3B
    ld c, a                                       ; $4B3D
    ld hl, DjEd_DrawNoteColumn_Tbl4B5C            ; $4B3E
    add hl, bc                                    ; $4B41
    ld c, [hl]                                    ; $4B42
    add hl, bc                                    ; $4B43
    ld d, $04                                     ; $4B44

    ; 4 sprites, 4 bytes each: X, Y, then one picture for each value of E's bit 0.
jr_005_4b46:
    ld b, [hl]                                    ; $4B46
    inc hl                                        ; $4B47
    ld c, [hl]                                    ; $4B48
    inc hl                                        ; $4B49
    push hl                                       ; $4B4A
    bit 0, e                                      ; $4B4B
    jr z, jr_005_4b50                             ; $4B4D

    inc hl                                        ; $4B4F

    ; 0: no sprite.
jr_005_4b50:
    ld a, [hl]                                    ; $4B50
    and a                                         ; $4B51
    call nz, Oam_AddMeta_B01_5D2B                 ; $4B52
    pop hl                                        ; $4B55
    inc hl                                        ; $4B56
    inc hl                                        ; $4B57
    dec d                                         ; $4B58
    jr nz, jr_005_4b46                            ; $4B59

    ret                                           ; $4B5B



; ================================================================================================================
; DjEd_DrawNoteColumn_Tbl4B5C
; -- cross-references, generated from the code --
; Data: 102 bytes
; Address taken by: DjEd_DrawNoteColumn
; ================================================================================================================
; C: auto: 102 bytes, bytes; referenced by DjEd_DrawNoteColumn. L3 pass: not reached by the 206 BGB replays; read in
; the organic runs of the core emulator (coverage/results/merged_state/cov.npz, first read in mode 1F)
DjEd_DrawNoteColumn_Tbl4B5C::
    db $06, $15, $24, $33, $42, $51, $80, $86, $74, $75, $78, $86, $6e, $6e, $92, $86
    db $71, $71, $84, $7d, $00, $af, $84, $86, $74, $75, $78, $86, $6e, $6e, $92, $86
    db $6f, $6f, $84, $7d, $00, $ad, $88, $86, $74, $75, $78, $86, $70, $70, $92, $86
    db $6f, $6f, $84, $7d, $00, $ae, $80, $86, $74, $75, $78, $86, $6e, $6e, $92, $86
    db $71, $71, $84, $7d, $00, $ac, $84, $86, $74, $75, $78, $86, $6e, $6e, $92, $86
    db $6f, $6f, $84, $7d, $00, $aa, $88, $86, $74, $75, $78, $86, $70, $70, $92, $86
    db $6f, $6f, $84, $7d, $00, $ab


; ================================================================================================================
; DjEd_DrawWidthFlag
; D.J. editor (mode $1F): NOISE width flag sprite.
; -- cross-references, generated from the code --
; Called by: DjNs_Field05_DrawCursor, DjNs_Field06_DrawCursor, DjNs_Field07_DrawCursor
; Calls: Oam_AddMeta_B01_5D2B
; ================================================================================================================
; C: NOISE width flag sprite. L3 pass: executed in BGB in the scenarios dj_perf_start_noise 1F:0B, dj_print_noise
; 1F:0B (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
DjEd_DrawWidthFlag::
    ld c, a                                       ; $4BC2
    ld b, $00                                     ; $4BC3
    add hl, bc                                    ; $4BC5
    ld a, [hl]                                    ; $4BC6
    and $10                                       ; $4BC7
    srl a                                         ; $4BC9
    add $80                                       ; $4BCB
    ld b, a                                       ; $4BCD
    ld c, $73                                     ; $4BCE
    ld a, $74                                     ; $4BD0
    call Oam_AddMeta_B01_5D2B                     ; $4BD2
    ret                                           ; $4BD5



; ================================================================================================================
; DjEd_DrawLoopBar
; D.J. editor (mode $1F): Loop-length bar sprites $74 / $6E.
; -- cross-references, generated from the code --
; Called by: DjNs_DrawPlayCursor, DjNs_Field04_LoopLength, DjS1_DrawCursorAndLoopBar, DjS1_Field08_LoopLength,
;     DjS2_Field06_LoopLength, DjS2_WaveRedrawTick
; Calls: Oam_AddMeta_B01_5D2B
; ================================================================================================================
; C: loop-length bar sprites $74 / $6E
DjEd_DrawLoopBar::
    ld bc, $8486                                  ; $4BD6
    ld a, $74                                     ; $4BD9
    call Oam_AddMeta_B01_5D2B                     ; $4BDB
    ld bc, $7886                                  ; $4BDE
    ld a, $6e                                     ; $4BE1
    call Oam_AddMeta_B01_5D2B                     ; $4BE3
    ld bc, $9286                                  ; $4BE6
    ld a, $6f                                     ; $4BE9
    call Oam_AddMeta_B01_5D2B                     ; $4BEB
    ret                                           ; $4BEE



; ================================================================================================================
; DjEd_DrawLoopBarNoise
; D.J. editor (mode $1F): C from the code: draws the loop bar sprite of the NOISE page (meta $74 at $8073).
; -- cross-references, generated from the code --
; Called by: DjNs_DrawPlayCursor, DjNs_Field04_LoopLength
; Calls: Oam_AddMeta_B01_5D2B
; ================================================================================================================
; C: L3 pass: no organic run reached it (BGB replays, BGB scenarios, core organic runs); C from the code: draws the
; loop bar sprite of the NOISE page (meta $74 at $8073)
DjEd_DrawLoopBarNoise::
    ld bc, $8073                                  ; $4BEF
    ld a, $74                                     ; $4BF2
    call Oam_AddMeta_B01_5D2B                     ; $4BF4
    ret                                           ; $4BF7



; ================================================================================================================
; DjEd_DrawNoteStepCursor_Tbl4BF8
; -- cross-references, generated from the code --
; Data: 1 bytes
; Address taken by: DjEd_DrawNoteStepCursor
; ================================================================================================================
; C: auto: 1 bytes, bytes; referenced by DjEd_DrawNoteStepCursor. L3 pass: not reached by the 206 BGB replays; read in
; the organic runs of the core emulator (coverage/results/merged_state/cov.npz, first read in mode 1F)
DjEd_DrawNoteStepCursor_Tbl4BF8::
    db $77


; ================================================================================================================
; DjEd_DrawNoteCursorBlink_Tbl4BF9
; -- cross-references, generated from the code --
; Data: 113 bytes
; Address taken by: DjEd_DrawNoteCursorBlink
; ================================================================================================================
; C: auto: 113 bytes, bytes; referenced by DjEd_DrawNoteCursorBlink. L3 pass: not reached by the 206 BGB replays; read
; in the organic runs of the core emulator (coverage/results/merged_state/cov.npz, first read in mode 1F)
DjEd_DrawNoteCursorBlink_Tbl4BF9::
    db $80, $10, $77, $80, $1e, $76, $72, $24, $77, $80, $29, $76, $72, $2e, $77, $80
    db $33, $77, $80, $3d, $76, $72, $42, $77, $80, $47, $76, $72, $4c, $77, $80, $51
    db $76, $72, $56, $77, $80, $5b, $77, $80, $66, $76, $72, $6c, $77, $80, $71, $76
    db $72, $76, $77, $80, $7b, $77, $80, $85, $76, $72, $8a, $77, $80, $8f, $76, $72
    db $94, $77, $80, $99, $76, $72, $9e, $77, $80, $a3, $77, $80, $ae, $76, $72, $b4
    db $77, $80, $b9, $76, $72, $be, $77, $80, $c3, $77, $80, $cd, $76, $72, $d2, $77
    db $80, $d7, $76, $72, $dc, $77, $80, $e1, $76, $72, $e6, $77, $80, $eb, $77, $80
    db $f6


; ================================================================================================================
; DjEd_DrawNoteRow
; D.J. editor (mode $1F): One row of 16 notes to the BG at $9923.
; -- cross-references, generated from the code --
; Called by: Mode1F_State08_EditPagesSetup, Mode1F_State09_PageSound1, Mode1F_State0A_PageSound2,
;     Mode1F_State0B_PageNoise
; Calls: Vram_WriteByteSafe
; ================================================================================================================
; C: one row of 16 notes to the BG at $9923
DjEd_DrawNoteRow::
    ld hl, $9923                                  ; $4C6A
    ld b, $10                                     ; $4C6D

    ; A step with a note: tile $CD, and $DD one row down.
jr_005_4c6f:
    push bc                                       ; $4C6F
    push hl                                       ; $4C70
    ld a, [de]                                    ; $4C71
    and a                                         ; $4C72
    jr z, jr_005_4c85                             ; $4C73

    ld a, $cd                                     ; $4C75
    call Vram_WriteByteSafe                       ; $4C77
    res 5, l                                      ; $4C7A
    set 6, l                                      ; $4C7C
    ld a, $dd                                     ; $4C7E
    call Vram_WriteByteSafe                       ; $4C80
    jr jr_005_4c93                                ; $4C83

    ; A step without: $CC and $DC. The next row is reached by address bits 5 and 6 ($9923 + $20).
jr_005_4c85:
    ld a, $cc                                     ; $4C85
    call Vram_WriteByteSafe                       ; $4C87
    res 5, l                                      ; $4C8A
    set 6, l                                      ; $4C8C
    ld a, $dc                                     ; $4C8E
    call Vram_WriteByteSafe                       ; $4C90

jr_005_4c93:
    pop hl                                        ; $4C93
    pop bc                                        ; $4C94
    inc de                                        ; $4C95
    inc hl                                        ; $4C96
    dec b                                         ; $4C97
    jr nz, jr_005_4c6f                            ; $4C98

    ret                                           ; $4C9A



; ================================================================================================================
; DjEd_DrawNoteRowOffset
; D.J. editor: the offset of a note row.
; -- cross-references, generated from the code --
; Called by: DjNs_Field05_Edit, DjNs_Field06_DrawMarker, DjS1_Field09_Edit, DjS1_Field0A_DrawMarker,
;     DjS2_Field07_Edit, DjS2_Field08_DrawMarker
; Calls: Vram_WriteByteSafe
; ================================================================================================================
; C
DjEd_DrawNoteRowOffset::
    ; The step has a note: $CD above $DD.
    ld c, a                                       ; $4C9B
    ld b, $00                                     ; $4C9C
    add hl, bc                                    ; $4C9E
    ld a, [hl]                                    ; $4C9F
    and a                                         ; $4CA0
    jr z, jr_005_4cb6                             ; $4CA1

    ld hl, $9923                                  ; $4CA3
    add hl, bc                                    ; $4CA6
    ld a, $cd                                     ; $4CA7
    call Vram_WriteByteSafe                       ; $4CA9
    res 5, l                                      ; $4CAC
    set 6, l                                      ; $4CAE
    ld a, $dd                                     ; $4CB0
    call Vram_WriteByteSafe                       ; $4CB2
    ret                                           ; $4CB5


    ; It has none: $CC above $DC.
jr_005_4cb6:
    ld hl, $9923                                  ; $4CB6
    add hl, bc                                    ; $4CB9
    ld a, $cc                                     ; $4CBA
    call Vram_WriteByteSafe                       ; $4CBC
    res 5, l                                      ; $4CBF
    set 6, l                                      ; $4CC1
    ld a, $dc                                     ; $4CC3
    call Vram_WriteByteSafe                       ; $4CC5
    ret                                           ; $4CC8



; ================================================================================================================
; DjEd_DrawFieldCursor
; D.J. editor (mode $1F): Pop-in cursor for the highlighted field (frame counter D891).
; -- cross-references, generated from the code --
; Called by: DjNs_Field00_DrawCursor, DjNs_Field01_DrawCursor, DjNs_Field02_DrawCursor, DjNs_Field03_DrawCursor,
;     DjNs_Field04_DrawCursor, DjNs_Field05_DrawCursor, DjNs_Field06_DrawCursor, DjNs_Field07_DrawCursor (+ 22
;     more)
; Calls: Oam_AddMeta_B01_5D2B
; Reads: wSndCursorPopFrames
; Writes: wSndCursorPopFrames
; ================================================================================================================
; C: pop-in cursor for the highlighted field (frame counter D891)
DjEd_DrawFieldCursor::
    ; 7 growing steps, the last one held.
    push af                                       ; $4CC9
    ld a, [wSndCursorPopFrames]                   ; $4CCA
    inc a                                         ; $4CCD
    cp $07                                        ; $4CCE
    jr c, jr_005_4cd4                             ; $4CD0

    ld a, $06                                     ; $4CD2

    ; The picture of the step, added to the cursor's own.
jr_005_4cd4:
    ld [wSndCursorPopFrames], a                   ; $4CD4
    ld e, a                                       ; $4CD7
    ld d, $00                                     ; $4CD8
    ld hl, DjEd_DrawFieldCursor_Tbl4CE5           ; $4CDA
    add hl, de                                    ; $4CDD
    ld e, [hl]                                    ; $4CDE
    pop af                                        ; $4CDF
    add e                                         ; $4CE0
    call Oam_AddMeta_B01_5D2B                     ; $4CE1
    ret                                           ; $4CE4



; ================================================================================================================
; DjEd_DrawFieldCursor_Tbl4CE5
; -- cross-references, generated from the code --
; Data: 7 bytes
; Address taken by: DjEd_DrawFieldCursor
; ================================================================================================================
; C: auto: 7 bytes, bytes; referenced by DjEd_DrawFieldCursor. L3 pass: not reached by the 206 BGB replays; read in
; the organic runs of the core emulator (coverage/results/merged_state/cov.npz, first read in mode 1F)
DjEd_DrawFieldCursor_Tbl4CE5::
    db $00, $01, $01, $02, $02, $01, $02


; ================================================================================================================
; DjPerf_Init
; D.J. editor (mode $1F), the performance screen: Performance state: pose; channel states; NR51 mask; animation
; slots.
; -- cross-references, generated from the code --
; Called by: Mode1F_State04_PerformanceSetup, Mode1F_State08_EditPagesSetup
; Reads: wPerfLevel, wTempo
; Writes: wNoiseVolAtten, wPerfChannelState, wPerfControlCursor, wPerfLevel, wPerfLevelAtRelease, wPerfNr51Mask,
;     wPerformerBeatPhase, wPerformerBounceCounter (+ 14 more)
; ================================================================================================================
; C: performance state: pose; channel states; NR51 mask; animation slots
DjPerf_Init::
    ; Pose 1, the three channels on, normal speed.
    ld a, $01                                     ; $4CEC
    ld [wPerformerPose], a                        ; $4CEE
    ld [wPerfChannelState], a                     ; $4CF1
    ld [wPerfChannelState + $1], a                ; $4CF4
    ld [wPerfChannelState + $2], a                ; $4CF7
    ld [wPerfStepIncrement], a                    ; $4CFA

    ; No mute; script, level, pause and attenuations at 0.
    ld a, $ff                                     ; $4CFD
    ld [wPerfNr51Mask], a                         ; $4CFF
    xor a                                         ; $4D02
    ld [wPerformerFrameGroup], a                  ; $4D03
    ld [wPerformerBeatPhase], a                   ; $4D06
    ld [wPerformerBounceCounter], a               ; $4D09
    ld [wPerfControlCursor], a                    ; $4D0C
    ld [wPerfLevel], a                            ; $4D0F
    ld [wPerformerScriptId], a                    ; $4D12
    ld [wPerfPaused], a                           ; $4D15
    ld [wPerfPausedIcon], a                       ; $4D18
    ld [wPerfPausedAtStart], a                    ; $4D1B
    ld [wSound1VolAtten], a                       ; $4D1E
    ld [wSound2VolAtten], a                       ; $4D21
    ld [wNoiseVolAtten], a                        ; $4D24

    ; $DD: no tiles loaded yet, so the first update loads them.
    ld a, $dd                                     ; $4D27
    ld [wPerformerTilesTarget], a                 ; $4D29
    ld [wPerformerTilesTarget2], a                ; $4D2C
    ld [wPerformerTilesShown], a                  ; $4D2F
    ld [wPerformerTilesShown2], a                 ; $4D32

    ; The tempo and the level that the needle and the slider show.
    ld a, [wTempo]                                ; $4D35
    ld [wPerfTempoAtRelease], a                   ; $4D38
    ld a, [wPerfLevel]                            ; $4D3B
    ld [wPerfLevelAtRelease], a                   ; $4D3E
    ret                                           ; $4D41



; ================================================================================================================
; DjPerf_Animate
; D.J. editor (mode $1F), the performance screen: Performer; equaliser; speaker and control sprites.
; -- cross-references, generated from the code --
; Called by: Mode1F_State05_Performance
; Calls: DjPerf_AnimateControlCursor, DjPerf_AnimateSpeakerBlink, DjPerf_BounceOffset, DjPerf_DrawLevelSlider,
;     DjPerf_DrawPlayIcon, DjPerf_DrawSpeakingIcon, DjPerf_DrawTempoNeedle, DjPerf_Equaliser (+ 5 more)
; ================================================================================================================
; C: performer; equaliser; speaker and control sprites
DjPerf_Animate::
    ; The performer.
    call DjPerf_AnimateControlCursor              ; $4D42
    call DjPerf_UpdatePose                        ; $4D45
    call DjPerf_ScrollPerformer                   ; $4D48
    call DjPerf_StepBeatPhase                     ; $4D4B
    call DjPerf_BounceOffset                      ; $4D4E
    call DjPerf_PerformerScript                   ; $4D51

    ; The speakers and the bars.
    call DjPerf_UpdatePerformerTiles              ; $4D54

    ; The speakers, the equaliser, then the controls.
    call DjPerf_AnimateSpeakerBlink               ; $4D57
    call DjPerf_Equaliser                         ; $4D5A

    ; The controls.
    call DjPerf_DrawPlayIcon                      ; $4D5D
    call DjPerf_DrawTempoNeedle                   ; $4D60
    call DjPerf_DrawSpeakingIcon                  ; $4D63
    call DjPerf_DrawLevelSlider                   ; $4D66
    ret                                           ; $4D69



; ================================================================================================================
; DjPerf_AnimateSprites
; D.J. editor (mode $1F), the performance screen: Sprites only.
; -- cross-references, generated from the code --
; Called by: Mode1F_State06_SavePanel, Mode1F_State07_QuitPanel
; Calls: DjPerf_AnimateControlCursor, DjPerf_AnimateSpeakerBlink, DjPerf_DrawLevelSlider, DjPerf_DrawPlayIcon,
;     DjPerf_DrawSpeakingIcon, DjPerf_DrawTempoNeedle, DjPerf_UpdatePerformerTiles
; ================================================================================================================
; C: sprites only
DjPerf_AnimateSprites::
    call DjPerf_AnimateControlCursor              ; $4D6A
    call DjPerf_UpdatePerformerTiles              ; $4D6D
    call DjPerf_AnimateSpeakerBlink               ; $4D70
    call DjPerf_DrawPlayIcon                      ; $4D73
    call DjPerf_DrawTempoNeedle                   ; $4D76
    call DjPerf_DrawSpeakingIcon                  ; $4D79
    call DjPerf_DrawLevelSlider                   ; $4D7C
    ret                                           ; $4D7F



; ================================================================================================================
; DjPerf_AnimateControlCursor
; D.J. performance screen: the animated control cursor.
; -- cross-references, generated from the code --
; Called by: DjPerf_Animate, DjPerf_AnimateSprites
; Calls: DjPerf_Animator
; Reads: wPerfChannelState, wPerfControlCursor
; Takes the address of: wAnimSlotFrame
; ================================================================================================================
; C
DjPerf_AnimateControlCursor::
    ; The control's own animation; controls 1 to 3 are the channels.
    ld a, [wPerfControlCursor]                    ; $4D80
    ld c, a                                       ; $4D83
    ld b, $00                                     ; $4D84
    ld hl, DjPerf_AnimateControlCursor_Tbl4DCA    ; $4D86
    add hl, bc                                    ; $4D89
    ld c, [hl]                                    ; $4D8A
    add hl, bc                                    ; $4D8B
    push hl                                       ; $4D8C
    ld c, $00                                     ; $4D8D
    ld a, [wPerfControlCursor]                    ; $4D8F
    cp $01                                        ; $4D92
    jr z, jr_005_4da0                             ; $4D94

    cp $02                                        ; $4D96
    jr z, jr_005_4dab                             ; $4D98

    cp $03                                        ; $4D9A
    jr z, jr_005_4db6                             ; $4D9C

    jr jr_005_4dbf                                ; $4D9E

    ; A muted channel uses the second half of its record, 5 bytes further.
jr_005_4da0:
    ld a, [wPerfChannelState]                     ; $4DA0
    and $01                                       ; $4DA3
    jr nz, jr_005_4dbf                            ; $4DA5

    ld c, $05                                     ; $4DA7
    jr jr_005_4dbf                                ; $4DA9

jr_005_4dab:
    ld a, [wPerfChannelState + $1]                ; $4DAB
    and $01                                       ; $4DAE
    jr nz, jr_005_4dbf                            ; $4DB0

    ld c, $05                                     ; $4DB2
    jr jr_005_4dbf                                ; $4DB4

jr_005_4db6:
    ld a, [wPerfChannelState + $2]                ; $4DB6
    and $01                                       ; $4DB9
    jr nz, jr_005_4dbf                            ; $4DBB

    ld c, $05                                     ; $4DBD

    ; Animation slot 2.
jr_005_4dbf:
    pop hl                                        ; $4DBF
    add hl, bc                                    ; $4DC0
    ld de, wAnimSlotFrame + $2                    ; $4DC1
    ld b, $01                                     ; $4DC4
    call DjPerf_Animator                          ; $4DC6
    ret                                           ; $4DC9



; ================================================================================================================
; DjPerf_AnimateControlCursor_Tbl4DCA
; -- cross-references, generated from the code --
; Data: 45 bytes
; Shown on: mode $1F state $05 (D.J. - performance), mode $1F state $06 (D.J. - save panel), mode $1F state $07
;     (D.J. - quit panel)
; Address taken by: DjPerf_AnimateControlCursor
; ================================================================================================================
; C: auto: 45 bytes, bytes; referenced by DjPerf_AnimateControlCursor. L3 pass: not reached by the 206 BGB replays;
; read in the organic runs of the core emulator (coverage/results/merged_state/cov.npz, first read in mode 1F)
DjPerf_AnimateControlCursor_Tbl4DCA::
    db $05, $09, $12, $1b, $24, $0e, $13, $01, $90, $02, $13, $16, $29, $90, $02, $16
    db $19, $21, $90, $02, $13, $16, $49, $90, $02, $16, $19, $41, $90, $02, $13, $16
    db $69, $90, $02, $16, $19, $61, $90, $02, $0e, $13, $91, $90, $02


; ================================================================================================================
; DjPerf_UpdatePose
; The performer's pose: while the tiles shown (`wPerformerTilesShown`) are below $E9, pose 1, or pose 2 for
; $DF-$E2; from $E9 the beat accumulator (+ `wTickFlag`, modulo 8) picks the pose from DjPerf_UpdatePose_Tbl4E80
; (Japanese ROM) [accumulator / 2]. (I)
; -- cross-references, generated from the code --
; Called by: DjPerf_Animate
; Reads: wPerformerTilesShown, wTickFlag
; Writes: wPerformerPose
; Takes the address of: wPerformerBeatAcc
; ================================================================================================================
; C: L3 pass: not reached by the 206 BGB replays; executed in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz)
DjPerf_UpdatePose::
    ; Tiles from $E9 on (a body in two parts): the pose follows the beat.
    ld a, [wPerformerTilesShown]                  ; $4DF7
    cp $e9                                        ; $4DFA
    jr nc, jr_005_4e12                            ; $4DFC

    cp $df                                        ; $4DFE
    jr c, jr_005_4e0c                             ; $4E00

    cp $e3                                        ; $4E02
    jr nc, jr_005_4e0c                            ; $4E04

    ; Tiles $DF-$E2: pose 2.
    ld a, $02                                     ; $4E06
    ld [wPerformerPose], a                        ; $4E08
    ret                                           ; $4E0B


    ; Any other: pose 1.
jr_005_4e0c:
    ld a, $01                                     ; $4E0C
    ld [wPerformerPose], a                        ; $4E0E
    ret                                           ; $4E11


    ; The beat, modulo 8, two ticks per pose.
jr_005_4e12:
    ld a, [wTickFlag]                             ; $4E12
    ld hl, wPerformerBeatAcc                      ; $4E15
    add [hl]                                      ; $4E18
    and $07                                       ; $4E19
    ld [hl], a                                    ; $4E1B
    srl a                                         ; $4E1C
    ld c, a                                       ; $4E1E
    ld b, $00                                     ; $4E1F
    ld hl, DjPerf_UpdatePose_Tbl4E2A              ; $4E21
    add hl, bc                                    ; $4E24
    ld a, [hl]                                    ; $4E25
    ld [wPerformerPose], a                        ; $4E26
    ret                                           ; $4E29



; ================================================================================================================
; DjPerf_UpdatePose_Tbl4E2A
; -- cross-references, generated from the code --
; Data: 4 bytes
; Shown on: mode $1F state $05 (D.J. - performance)
; Address taken by: DjPerf_UpdatePose
; ================================================================================================================
; C: auto: 4 bytes, bytes; referenced by DjPerf_UpdatePose. L3 pass: not reached by the 206 BGB replays; read in the
; organic runs of the core emulator (coverage/results/merged_state/cov.npz, first read in mode 1F)
DjPerf_UpdatePose_Tbl4E2A::
    db $00, $01, $02, $01


; ================================================================================================================
; DjPerf_ScrollPerformer
; Scrolls the performer's bands by pose: `hScxBand1` and `hScyBand2` from DjPerf_ScrollPerformer_Tbl4E97 (Japanese
; ROM) [pose].
; -- cross-references, generated from the code --
; Called by: DjPerf_Animate
; Reads: wPerformerPose
; Writes: hScxBand1, hScyBand2
; ================================================================================================================
; C: L3 pass: not reached by the 206 BGB replays; executed in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz)
DjPerf_ScrollPerformer::
    ld a, [wPerformerPose]                        ; $4E2E
    sla a                                         ; $4E31
    ld c, a                                       ; $4E33
    ld b, $00                                     ; $4E34
    ld hl, DjPerf_ScrollPerformer_Tbl4E41         ; $4E36
    add hl, bc                                    ; $4E39
    ld a, [hl+]                                   ; $4E3A
    ldh [hScxBand1], a                            ; $4E3B
    ld a, [hl]                                    ; $4E3D
    ldh [hScyBand2], a                            ; $4E3E
    ret                                           ; $4E40



; ================================================================================================================
; DjPerf_ScrollPerformer_Tbl4E41
; -- cross-references, generated from the code --
; Data: 6 bytes
; Shown on: mode $1F state $05 (D.J. - performance)
; Address taken by: DjPerf_ScrollPerformer
; ================================================================================================================
; C: auto: 6 bytes, bytes; referenced by DjPerf_ScrollPerformer. L3 pass: not reached by the 206 BGB replays; read in
; the organic runs of the core emulator (coverage/results/merged_state/cov.npz, first read in mode 1F)
DjPerf_ScrollPerformer_Tbl4E41::
    db $08, $88, $00, $30, $f8, $70


; ================================================================================================================
; DjPerf_StepBeatPhase
; The bounce of the performer: the bounce counter from the pose; script 8 forces frame group 2; else, while the
; NOISE channel plays, the noise note of the current step (modulo 6, 0 keeping the last) sets the beat phase, and
; the frame group comes from DjPerf_StepBeatPhase_Tbl4EF8 (Japanese ROM) [2 phase + pose parity]. (I)
; -- cross-references, generated from the code --
; Called by: DjPerf_Animate
; Reads: wNoisePlayStep, wPerfChannelState, wPerformerBeatPhase, wPerformerBounceCounter, wPerformerPose,
;     wPerformerScriptId
; Writes: wPerformerBeatPhase, wPerformerBounceCounter, wPerformerFrameGroup
; Takes the address of: wNoiseNotes
; ================================================================================================================
; C: L3 pass: not reached by the 206 BGB replays; executed in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz)
DjPerf_StepBeatPhase::
    ld a, [wPerformerPose]                        ; $4E47
    ld c, a                                       ; $4E4A
    ld b, $00                                     ; $4E4B

    ; The bounce counter from the pose.
    ld hl, DjPerf_StepBeatPhase_Tbl4E9F           ; $4E4D
    add hl, bc                                    ; $4E50
    ld a, [hl]                                    ; $4E51
    ld [wPerformerBounceCounter], a               ; $4E52
    ld a, [wPerformerScriptId]                    ; $4E55

    ; Script 8: frame group 2.
    cp $08                                        ; $4E58
    jr nz, jr_005_4e62                            ; $4E5A

    ld a, $02                                     ; $4E5C
    ld [wPerformerFrameGroup], a                  ; $4E5E
    ret                                           ; $4E61


jr_005_4e62:
    ld a, [wPerfChannelState + $2]                ; $4E62
    and a                                         ; $4E65
    ret z                                         ; $4E66

    ; NOISE playing: its note at this step, modulo 6, sets the beat phase (0 keeps the last).
    ld a, [wNoisePlayStep]                        ; $4E67
    ld c, a                                       ; $4E6A
    ld b, $00                                     ; $4E6B
    ld hl, wNoiseNotes                            ; $4E6D
    add hl, bc                                    ; $4E70
    ld a, [hl]                                    ; $4E71
    and a                                         ; $4E72
    jr z, jr_005_4e80                             ; $4E73

jr_005_4e75:
    cp $06                                        ; $4E75
    jr c, jr_005_4e7d                             ; $4E77

    sub $06                                       ; $4E79
    jr jr_005_4e75                                ; $4E7B

jr_005_4e7d:
    ld [wPerformerBeatPhase], a                   ; $4E7D

    ; The frame group from the phase and the pose's parity.
jr_005_4e80:
    ld a, [wPerformerBeatPhase]                   ; $4E80
    sla a                                         ; $4E83
    ld c, a                                       ; $4E85
    ld a, [wPerformerPose]                        ; $4E86
    and $01                                       ; $4E89
    add c                                         ; $4E8B
    ld c, a                                       ; $4E8C
    ld b, $00                                     ; $4E8D
    ld hl, DjPerf_StepBeatPhase_Tbl4EA2           ; $4E8F
    add hl, bc                                    ; $4E92
    ld a, [hl]                                    ; $4E93
    ld [wPerformerFrameGroup], a                  ; $4E94
    ld a, [wPerformerBounceCounter]               ; $4E97
    dec a                                         ; $4E9A
    ld [wPerformerBounceCounter], a               ; $4E9B
    ret                                           ; $4E9E



; ================================================================================================================
; DjPerf_StepBeatPhase_Tbl4E9F
; -- cross-references, generated from the code --
; Data: 3 bytes
; Shown on: mode $1F state $05 (D.J. - performance)
; Address taken by: DjPerf_StepBeatPhase
; ================================================================================================================
; C: auto: 3 bytes, bytes; referenced by DjPerf_StepBeatPhase. L3 pass: not reached by the 206 BGB replays; read in
; the organic runs of the core emulator (coverage/results/merged_state/cov.npz, first read in mode 1F)
DjPerf_StepBeatPhase_Tbl4E9F::
    db $01, $04, $01


; ================================================================================================================
; DjPerf_StepBeatPhase_Tbl4EA2
; -- cross-references, generated from the code --
; Data: 12 bytes
; Shown on: mode $1F state $05 (D.J. - performance)
; Address taken by: DjPerf_StepBeatPhase
; ================================================================================================================
; C: auto: 12 bytes, bytes; referenced by DjPerf_StepBeatPhase. L3 pass: not reached by the 206 BGB replays; read in
; the organic runs of the core emulator (coverage/results/merged_state/cov.npz, first read in mode 1F)
DjPerf_StepBeatPhase_Tbl4EA2::
    db $00, $01, $01, $02, $02, $00, $01, $00, $02, $01, $00, $02


; ================================================================================================================
; DjPerf_BounceOffset
; The performer's vertical bounce: `hScyBand1` = bounce counter + DjPerf_BounceOffset_Tbl4F15 (Japanese ROM)
; [frame group].
; -- cross-references, generated from the code --
; Called by: DjPerf_Animate
; Reads: wPerformerBounceCounter, wPerformerFrameGroup
; Writes: hScyBand1
; ================================================================================================================
; C: L3 pass: not reached by the 206 BGB replays; executed in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz)
DjPerf_BounceOffset::
    ld a, [wPerformerFrameGroup]                  ; $4EAE
    ld c, a                                       ; $4EB1
    ld b, $00                                     ; $4EB2
    ld hl, DjPerf_BounceOffset_Tbl4EBF            ; $4EB4
    add hl, bc                                    ; $4EB7
    ld a, [wPerformerBounceCounter]               ; $4EB8
    add [hl]                                      ; $4EBB
    ldh [hScyBand1], a                            ; $4EBC
    ret                                           ; $4EBE



; ================================================================================================================
; DjPerf_BounceOffset_Tbl4EBF
; -- cross-references, generated from the code --
; Data: 3 bytes
; Shown on: mode $1F state $05 (D.J. - performance)
; Address taken by: DjPerf_BounceOffset
; ================================================================================================================
; C: auto: 3 bytes, bytes; referenced by DjPerf_BounceOffset. L3 pass: not reached by the 206 BGB replays; read in the
; organic runs of the core emulator (coverage/results/merged_state/cov.npz, first read in mode 1F)
DjPerf_BounceOffset_Tbl4EBF::
    db $00, $48, $90


; ================================================================================================================
; DjPerf_PerformerScript
; The performer's animation: a script running (`wPerformerScriptId` 1-8, set by the controls) goes to its case;
; with none, the performer follows the music: the note of SOUND II's step, or of SOUND I's when SOUND II rests or
; is off, taken modulo 12 (its place in the octave; a rest gives 12) and with the pose picks from
; DjPerf_PerformerScript_Tbl4F9E (Japanese ROM) the two tile targets ($E9 + n, $EA + n) that
; `DjPerf_UpdatePerformerTiles` moves toward.
; -- cross-references, generated from the code --
; Called by: DjPerf_Animate
; Reads: wPerfChannelState, wPerformerScriptId, wSound1PlayStep, wSound2PlayStep
; Writes: wPerformerSpeakingIcon, wPerformerTilesTarget, wPerformerTilesTarget2
; Takes the address of: wPerformerPose, wSound1Notes, wSound2Notes
; ================================================================================================================
; C: runs the performer animation script ids 0..8
DjPerf_PerformerScript::
    ; The speaking icon cleared; a running script goes to its case.
    xor a                                         ; $4EC2
    ld [wPerformerSpeakingIcon], a                ; $4EC3
    ld a, [wPerformerScriptId]                    ; $4EC6
    and a                                         ; $4EC9
    jr z, jr_005_4ef5                             ; $4ECA

    cp $01                                        ; $4ECC
    jp z, DjPerf_PerformerScript_Id1              ; $4ECE

    cp $02                                        ; $4ED1
    jp z, DjPerf_PerformerScript_Id2              ; $4ED3

    cp $03                                        ; $4ED6
    jp z, DjPerf_PerformerScript_Id3              ; $4ED8

    cp $04                                        ; $4EDB
    jp z, DjPerf_PerformerScript_Id4              ; $4EDD

    cp $05                                        ; $4EE0
    jp z, DjPerf_PerformerScript_Id5              ; $4EE2

    cp $06                                        ; $4EE5
    jp z, DjPerf_PerformerScript_Id6              ; $4EE7

    cp $07                                        ; $4EEA
    jp z, DjPerf_PerformerScript_Id7              ; $4EEC

    cp $08                                        ; $4EEF
    jp z, DjPerf_PerformerScript_Id8              ; $4EF1

    ret                                           ; $4EF4


    ; No script: the note of SOUND II at its step; when SOUND II is off or rests, SOUND I's; when both rest, 12.
jr_005_4ef5:
    ld a, [wPerfChannelState + $1]                ; $4EF5
    and a                                         ; $4EF8
    jr z, jr_005_4f09                             ; $4EF9

    ld a, [wSound2PlayStep]                       ; $4EFB
    ld c, a                                       ; $4EFE
    ld b, $00                                     ; $4EFF
    ld hl, wSound2Notes                           ; $4F01
    add hl, bc                                    ; $4F04
    ld a, [hl]                                    ; $4F05
    and a                                         ; $4F06
    jr nz, jr_005_4f21                            ; $4F07

jr_005_4f09:
    ld a, [wPerfChannelState]                     ; $4F09
    and a                                         ; $4F0C
    jr z, jr_005_4f1d                             ; $4F0D

    ld a, [wSound1PlayStep]                       ; $4F0F
    ld c, a                                       ; $4F12
    ld b, $00                                     ; $4F13
    ld hl, wSound1Notes                           ; $4F15
    add hl, bc                                    ; $4F18
    ld a, [hl]                                    ; $4F19
    and a                                         ; $4F1A
    jr nz, jr_005_4f21                            ; $4F1B

jr_005_4f1d:
    ld a, $0c                                     ; $4F1D
    jr jr_005_4f2a                                ; $4F1F

    ; Note - 1 (notes count from 1), modulo 12.
jr_005_4f21:
    dec a                                         ; $4F21

jr_005_4f22:
    cp $0c                                        ; $4F22
    jr c, jr_005_4f2a                             ; $4F24

    sub $0c                                       ; $4F26
    jr jr_005_4f22                                ; $4F28

    ; Entry (n x 3 + pose) x 2: the two tile targets, $E9 + the first byte and $EA + the second.
jr_005_4f2a:
    ld c, a                                       ; $4F2A
    sla a                                         ; $4F2B
    add c                                         ; $4F2D
    ld hl, wPerformerPose                         ; $4F2E
    add [hl]                                      ; $4F31
    sla a                                         ; $4F32
    ld c, a                                       ; $4F34
    ld b, $00                                     ; $4F35
    ld hl, DjPerf_PerformerScript_Tbl4F48         ; $4F37
    add hl, bc                                    ; $4F3A
    ld a, [hl+]                                   ; $4F3B
    add $e9                                       ; $4F3C
    ld [wPerformerTilesTarget], a                 ; $4F3E
    ld a, [hl]                                    ; $4F41
    add $ea                                       ; $4F42
    ld [wPerformerTilesTarget2], a                ; $4F44
    ret                                           ; $4F47



; ================================================================================================================
; DjPerf_PerformerScript_Tbl4F48
; -- cross-references, generated from the code --
; Data: 78 bytes
; Shown on: mode $1F state $05 (D.J. - performance)
; Address taken by: DjPerf_PerformerScript
; ================================================================================================================
; C: auto: 78 bytes, bytes; referenced by DjPerf_PerformerScript. L3 pass: not reached by the 206 BGB replays; read in
; the organic runs of the core emulator (coverage/results/merged_state/cov.npz, first read in mode 1F 20)
DjPerf_PerformerScript_Tbl4F48::
    db $06, $02, $02, $02, $02, $06, $06, $00, $06, $06, $00, $06, $08, $02, $08, $08
    db $02, $08, $04, $0a, $0a, $0a, $0a, $04, $04, $06, $04, $04, $06, $04, $02, $00
    db $00, $00, $00, $02, $04, $02, $04, $04, $02, $04, $0a, $08, $08, $08, $08, $0a
    db $08, $06, $06, $06, $06, $08, $00, $04, $00, $00, $04, $00, $0a, $06, $0a, $0a
    db $0a, $06, $06, $02, $02, $08, $0a, $06, $04, $06, $04, $04, $06, $04


; ================================================================================================================
; DjPerf_PerformerScript_Id1
; D.J. editor (mode $1F), the performance screen: Case 1 of the performer script dispatch (script id in $D897 =
; 1).
; -- cross-references, generated from the code --
; Jumped to from: DjPerf_PerformerScript
; Calls: DjPerf_Animator
; Reads: wAnimSlotDone
; Writes: wAnimSlotDone, wPerformerScriptId
; Takes the address of: wAnimSlotFrame
; ================================================================================================================
; C: case 1 of the performer script dispatch (script id in $D897 = 1) (branch target; code read)
DjPerf_PerformerScript_Id1::
    ld a, [wAnimSlotDone + $3]                    ; $4F96
    and a                                         ; $4F99
    jr z, jr_005_4fa4                             ; $4F9A

    xor a                                         ; $4F9C
    ld [wPerformerScriptId], a                    ; $4F9D
    ld [wAnimSlotDone + $3], a                    ; $4FA0
    ret                                           ; $4FA3


jr_005_4fa4:
    ld hl, DjPerf_PerformerScript_Tbl4FB0         ; $4FA4
    ld de, wAnimSlotFrame + $3                    ; $4FA7
    ld b, $01                                     ; $4FAA
    call DjPerf_Animator                          ; $4FAC
    ret                                           ; $4FAF



; ================================================================================================================
; DjPerf_PerformerScript_Tbl4FB0
; -- cross-references, generated from the code --
; Data: 5 bytes
; Shown on: mode $1F state $05 (D.J. - performance)
; Address taken by: DjPerf_PerformerScript_Id1
; ================================================================================================================
; C: auto: 5 bytes, bytes; referenced by DjPerf_PerformerScript. L3 pass: not reached by the 206 BGB replays; read in
; the organic runs of the core emulator (coverage/results/merged_state/cov.npz, first read in mode 1F)
DjPerf_PerformerScript_Tbl4FB0::
    db $19, $1c, $50, $60, $03


; ================================================================================================================
; DjPerf_PerformerScript_Id2
; D.J. editor (mode $1F), the performance screen: Case 2 of the performer script dispatch (script id in $D897 =
; 2).
; -- cross-references, generated from the code --
; Jumped to from: DjPerf_PerformerScript
; Calls: DjPerf_Animator
; Reads: wAnimSlotDone
; Writes: wAnimSlotDone, wPerformerScriptId
; Takes the address of: wAnimSlotFrame
; ================================================================================================================
; C: case 2 of the performer script dispatch (script id in $D897 = 2) (branch target; code read)
DjPerf_PerformerScript_Id2::
    ld a, [wAnimSlotDone + $3]                    ; $4FB5
    and a                                         ; $4FB8
    jr z, jr_005_4fc3                             ; $4FB9

    xor a                                         ; $4FBB
    ld [wPerformerScriptId], a                    ; $4FBC
    ld [wAnimSlotDone + $3], a                    ; $4FBF
    ret                                           ; $4FC2


jr_005_4fc3:
    ld hl, DjPerf_PerformerScript_Tbl4FCF         ; $4FC3
    ld de, wAnimSlotFrame + $3                    ; $4FC6
    ld b, $01                                     ; $4FC9
    call DjPerf_Animator                          ; $4FCB
    ret                                           ; $4FCE



; ================================================================================================================
; DjPerf_PerformerScript_Tbl4FCF
; -- cross-references, generated from the code --
; Data: 5 bytes
; Shown on: mode $1F state $05 (D.J. - performance)
; Address taken by: DjPerf_PerformerScript_Id2
; ================================================================================================================
; C: auto: 5 bytes, bytes; referenced by DjPerf_PerformerScript. L3 pass: no organic run reached it (BGB replays, BGB
; scenarios, core organic runs); C from the code: frame list of performer script 3, same layout as the scripts BGB ran
; (Tbl5006, Tbl50D3)
DjPerf_PerformerScript_Tbl4FCF::
    db $22, $25, $50, $60, $03


; ================================================================================================================
; DjPerf_PerformerScript_Id3
; D.J. editor (mode $1F), the performance screen: Case 3 of the performer script dispatch (script id in $D897 =
; 3).
; -- cross-references, generated from the code --
; Jumped to from: DjPerf_PerformerScript
; Calls: DjPerf_Animator
; Reads: wAnimSlotDone
; Writes: wAnimSlotDone, wPerformerScriptId
; Takes the address of: wAnimSlotFrame
; ================================================================================================================
; C: case 3 of the performer script dispatch (script id in $D897 = 3) (branch target; code read)
DjPerf_PerformerScript_Id3::
    ld a, [wAnimSlotDone + $3]                    ; $4FD4
    and a                                         ; $4FD7
    jr z, jr_005_4fe2                             ; $4FD8

    xor a                                         ; $4FDA
    ld [wPerformerScriptId], a                    ; $4FDB
    ld [wAnimSlotDone + $3], a                    ; $4FDE
    ret                                           ; $4FE1


jr_005_4fe2:
    ld hl, DjPerf_PerformerScript_Tbl4FEE         ; $4FE2
    ld de, wAnimSlotFrame + $3                    ; $4FE5
    ld b, $01                                     ; $4FE8
    call DjPerf_Animator                          ; $4FEA
    ret                                           ; $4FED



; ================================================================================================================
; DjPerf_PerformerScript_Tbl4FEE
; -- cross-references, generated from the code --
; Data: 5 bytes
; Shown on: mode $1F state $05 (D.J. - performance)
; Address taken by: DjPerf_PerformerScript_Id3
; ================================================================================================================
; C: auto: 4 bytes, bytes; referenced by DjPerf_PerformerScript | 5 bytes 22 25 50 60 03 (the last one was cut off by
; a false label at 5048 = `ld bc,$5048` in Ball_DrawPauseText, a sprite position); the code of DjPerf_PerformerScript
; starts at 4FF3. L3 pass: no organic run reached it (BGB replays, BGB ...
DjPerf_PerformerScript_Tbl4FEE::
    db $22, $25, $50, $60, $03


; ================================================================================================================
; DjPerf_PerformerScript_Id4
; D.J. editor (mode $1F), the performance screen: Case 4 of the performer script dispatch (script id in $D897 =
; 4).
; -- cross-references, generated from the code --
; Jumped to from: DjPerf_PerformerScript
; Calls: DjPerf_Animator
; Reads: wAnimSlotDone
; Writes: wAnimSlotDone, wPerformerScriptId
; Takes the address of: wAnimSlotFrame
; ================================================================================================================
; C: case 4 of the performer script dispatch (script id in $D897 = 4) (branch target; code read)
DjPerf_PerformerScript_Id4::
    ld a, [wAnimSlotDone + $3]                    ; $4FF3
    and a                                         ; $4FF6
    jr z, jr_005_5001                             ; $4FF7

    xor a                                         ; $4FF9
    ld [wPerformerScriptId], a                    ; $4FFA
    ld [wAnimSlotDone + $3], a                    ; $4FFD
    ret                                           ; $5000


jr_005_5001:
    ld hl, DjPerf_PerformerScript_Tbl500D         ; $5001
    ld de, wAnimSlotFrame + $3                    ; $5004
    ld b, $01                                     ; $5007
    call DjPerf_Animator                          ; $5009
    ret                                           ; $500C



; ================================================================================================================
; DjPerf_PerformerScript_Tbl500D
; -- cross-references, generated from the code --
; Data: 5 bytes
; Shown on: mode $1F state $05 (D.J. - performance)
; Address taken by: DjPerf_PerformerScript_Id4
; ================================================================================================================
; C: auto: 5 bytes, bytes; referenced by DjPerf_PerformerScript. L3 pass: no organic run reached it (BGB replays, BGB
; scenarios, core organic runs); C from the code: frame list of performer script 5, same layout as the scripts BGB ran
DjPerf_PerformerScript_Tbl500D::
    db $22, $25, $50, $60, $03


; ================================================================================================================
; DjPerf_PerformerScript_Id5
; D.J. editor (mode $1F), the performance screen: Case 5 of the performer script dispatch (script id in $D897 =
; 5).
; -- cross-references, generated from the code --
; Jumped to from: DjPerf_PerformerScript
; Calls: DjPerf_Animator
; Reads: wAnimSlotDone
; Writes: wAnimSlotDone, wPerformerScriptId
; Takes the address of: wAnimSlotFrame
; ================================================================================================================
; C: case 5 of the performer script dispatch (script id in $D897 = 5) (branch target; code read)
DjPerf_PerformerScript_Id5::
    ld a, [wAnimSlotDone + $3]                    ; $5012
    and a                                         ; $5015
    jr z, jr_005_5020                             ; $5016

    xor a                                         ; $5018
    ld [wPerformerScriptId], a                    ; $5019
    ld [wAnimSlotDone + $3], a                    ; $501C
    ret                                           ; $501F


jr_005_5020:
    ld hl, DjPerf_PerformerScript_Tbl502C         ; $5020
    ld de, wAnimSlotFrame + $3                    ; $5023
    ld b, $01                                     ; $5026
    call DjPerf_Animator                          ; $5028
    ret                                           ; $502B



; ================================================================================================================
; DjPerf_PerformerScript_Tbl502C
; -- cross-references, generated from the code --
; Data: 5 bytes
; Shown on: mode $1F state $05 (D.J. - performance)
; Address taken by: DjPerf_PerformerScript_Id5
; ================================================================================================================
; C: auto: 5 bytes, bytes; referenced by DjPerf_PerformerScript. L3 pass: no organic run reached it (BGB replays, BGB
; scenarios, core organic runs); C from the code: frame list of performer script 6, same layout as the scripts BGB ran
DjPerf_PerformerScript_Tbl502C::
    db $25, $28, $50, $60, $03


; ================================================================================================================
; DjPerf_PerformerScript_Id6
; D.J. editor (mode $1F), the performance screen: Case 6 of the performer script dispatch (script id in $D897 =
; 6): sets $D8B8 = 1 and runs the longer step with the $D8A6 counter.
; -- cross-references, generated from the code --
; Jumped to from: DjPerf_PerformerScript
; Calls: DjPerf_Animator
; Reads: hKeysHeld, wAnimSlotDone, wAnimSlotFrame
; Writes: wAnimSlotDone, wAnimSlotFrame, wAnimSlotTimer, wPerformerScriptId, wPerformerSpeakingIcon
; Takes the address of: wAnimSlotFrame
; ================================================================================================================
; C: case 6 of the performer script dispatch (script id in $D897 = 6): sets $D8B8 = 1 and runs the longer step with
; the $D8A6 counter (branch target; code read)
DjPerf_PerformerScript_Id6::
    ; The speaking icon is on while the script runs.
    ld a, $01                                     ; $5031
    ld [wPerformerSpeakingIcon], a                ; $5033
    ld a, [wAnimSlotFrame + $3]                   ; $5036
    cp $20                                        ; $5039
    jr nc, jr_005_5063                            ; $503B

    ; The first part is over: wait for the release of A.
    ld a, [wAnimSlotDone + $3]                    ; $503D
    and a                                         ; $5040
    jr z, jr_005_5057                             ; $5041

    ldh a, [hKeysHeld]                            ; $5043
    bit PADB_A, a                                 ; $5045
    jr nz, jr_005_5057                            ; $5047

    ; A released: the second part starts at frame $20.
    ld a, $20                                     ; $5049
    ld [wAnimSlotFrame + $3], a                   ; $504B
    xor a                                         ; $504E
    ld [wAnimSlotTimer + $3], a                   ; $504F
    ld [wAnimSlotDone + $3], a                    ; $5052
    jr jr_005_5063                                ; $5055

    ; First part, one step.
jr_005_5057:
    ld hl, DjPerf_PerformerScript_Tbl507D         ; $5057
    ld de, wAnimSlotFrame + $3                    ; $505A
    ld b, $01                                     ; $505D
    call DjPerf_Animator                          ; $505F
    ret                                           ; $5062


    ; The second part is over: no script.
jr_005_5063:
    ld a, [wAnimSlotDone + $3]                    ; $5063
    and a                                         ; $5066
    jr z, jr_005_5071                             ; $5067

    xor a                                         ; $5069
    ld [wPerformerScriptId], a                    ; $506A
    ld [wAnimSlotDone + $3], a                    ; $506D
    ret                                           ; $5070


    ; Second part, one step.
jr_005_5071:
    ld hl, DjPerf_PerformerScript_Tbl5082         ; $5071
    ld de, wAnimSlotFrame + $3                    ; $5074
    ld b, $01                                     ; $5077
    call DjPerf_Animator                          ; $5079
    ret                                           ; $507C



; ================================================================================================================
; DjPerf_PerformerScript_Tbl507D
; -- cross-references, generated from the code --
; Data: 5 bytes
; Shown on: mode $1F state $05 (D.J. - performance)
; Address taken by: DjPerf_PerformerScript_Id6
; ================================================================================================================
; C: auto: 5 bytes, bytes; referenced by DjPerf_PerformerScript. L3 pass: not reached by the 206 BGB replays; read in
; the organic runs of the core emulator (coverage/results/merged_state/cov.npz, first read in mode 1F)
DjPerf_PerformerScript_Tbl507D::
    db $1c, $20, $50, $60, $03


; ================================================================================================================
; DjPerf_PerformerScript_Tbl5082
; -- cross-references, generated from the code --
; Data: 5 bytes
; Shown on: mode $1F state $05 (D.J. - performance)
; Address taken by: DjPerf_PerformerScript_Id6
; ================================================================================================================
; C: auto: 5 bytes, bytes; referenced by DjPerf_PerformerScript. L3 pass: read in BGB in the scenarios dj_editor
; 1F:05, dj_editor_sound2 1F:05, dj_perf_start 1F:05, dj_perf_start_noise 1F:05
; (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
DjPerf_PerformerScript_Tbl5082::
    db $20, $22, $50, $60, $03


; ================================================================================================================
; DjPerf_PerformerScript_Id7
; D.J. editor (mode $1F), the performance screen: Case 7 of the performer script dispatch (script id in $D897 =
; 7).
; -- cross-references, generated from the code --
; Jumped to from: DjPerf_PerformerScript
; Calls: DjPerf_Animator
; Reads: wAnimSlotDone, wPerfPaused
; Writes: wAnimSlotDone, wPerformerScriptId, wPerfPausedIcon
; Takes the address of: wAnimSlotFrame
; ================================================================================================================
; C: case 7 of the performer script dispatch (script id in $D897 = 7) (branch target; code read)
DjPerf_PerformerScript_Id7::
    ; The movement is over: no script, and the play icon takes the new state (paused or not).
    ld a, [wAnimSlotDone + $3]                    ; $5087
    and a                                         ; $508A
    jr z, jr_005_509b                             ; $508B

    xor a                                         ; $508D
    ld [wPerformerScriptId], a                    ; $508E
    ld [wAnimSlotDone + $3], a                    ; $5091
    ld a, [wPerfPaused]                           ; $5094
    ld [wPerfPausedIcon], a                       ; $5097
    ret                                           ; $509A


    ; One step.
jr_005_509b:
    ld hl, DjPerf_PerformerScript_Tbl50A7         ; $509B
    ld de, wAnimSlotFrame + $3                    ; $509E
    ld b, $01                                     ; $50A1
    call DjPerf_Animator                          ; $50A3
    ret                                           ; $50A6



; ================================================================================================================
; DjPerf_PerformerScript_Tbl50A7
; -- cross-references, generated from the code --
; Data: 5 bytes
; Shown on: mode $1F state $05 (D.J. - performance)
; Address taken by: DjPerf_PerformerScript_Id7
; ================================================================================================================
; C: auto: 5 bytes, bytes; referenced by DjPerf_PerformerScript. L3 pass: no organic run reached it (BGB replays, BGB
; scenarios, core organic runs); C from the code: frame list of performer script 7, same layout as the scripts BGB ran
DjPerf_PerformerScript_Tbl50A7::
    db $28, $2b, $50, $60, $03


; ================================================================================================================
; DjPerf_PerformerScript_Id8
; D.J. editor (mode $1F), the performance screen: Case 8 of the performer script dispatch (script id in $D897 =
; 8).
; -- cross-references, generated from the code --
; Jumped to from: DjPerf_PerformerScript
; Calls: DjPerf_Animator
; Reads: wAnimSlotDone
; Writes: wAnimSlotDone, wPerformerScriptId
; Takes the address of: wAnimSlotFrame
; ================================================================================================================
; C: case 8 of the performer script dispatch (script id in $D897 = 8) (branch target; code read)
DjPerf_PerformerScript_Id8::
    ; The movement is over: no script, and state 6, the way out.
    ld a, [wAnimSlotDone + $3]                    ; $50AC
    and a                                         ; $50AF
    jr z, jr_005_50be                             ; $50B0

    xor a                                         ; $50B2
    ld [wPerformerScriptId], a                    ; $50B3
    ld [wAnimSlotDone + $3], a                    ; $50B6
    next_state                                    ; $50B9
    ret                                           ; $50BD


    ; One step.
jr_005_50be:
    ld hl, DjPerf_PerformerScript_Tbl50CA         ; $50BE
    ld de, wAnimSlotFrame + $3                    ; $50C1
    ld b, $01                                     ; $50C4
    call DjPerf_Animator                          ; $50C6
    ret                                           ; $50C9



; ================================================================================================================
; DjPerf_PerformerScript_Tbl50CA
; -- cross-references, generated from the code --
; Data: 5 bytes
; Shown on: mode $1F state $05 (D.J. - performance)
; Address taken by: DjPerf_PerformerScript_Id8
; ================================================================================================================
; C: auto: 5 bytes, bytes; referenced by DjPerf_PerformerScript. L3 pass: not reached by the 206 BGB replays; read in
; the organic runs of the core emulator (coverage/results/merged_state/cov.npz, first read in mode 1F)
DjPerf_PerformerScript_Tbl50CA::
    db $2b, $2e, $50, $60, $03


; ================================================================================================================
; DjPerf_UpdatePerformerTiles
; D.J. editor (mode $1F), the performance screen: Performer sprite tile change at most every 4 frames.
; -- cross-references, generated from the code --
; Called by: DjPerf_Animate, DjPerf_AnimateSprites, Mode1F_State05_Performance, Mode1F_State06_SavePanel,
;     Mode1F_State07_QuitPanel
; Calls: Oam_AddMeta_B01_5D2B
; Reads: wPerformerTilesShown, wPerformerTilesShown2, wPerformerTilesTarget, wPerformerTilesTarget2,
;     wPerformerUpdateFrames
; Writes: wPerformerTilesShown2, wPerformerUpdateFrames
; Takes the address of: hScxBand1, wPerformerTilesShown
; ================================================================================================================
; C: performer sprite tile change at most every 4 frames
DjPerf_UpdatePerformerTiles::
    ; Frames since the last change.
    ld a, [wPerformerUpdateFrames]                ; $50CF
    inc a                                         ; $50D2
    ld [wPerformerUpdateFrames], a                ; $50D3

    ; The wanted picture is another one:
    ld hl, wPerformerTilesShown                   ; $50D6
    ld a, [wPerformerTilesTarget]                 ; $50D9
    cp [hl]                                       ; $50DC
    jr z, jr_005_50f4                             ; $50DD

    ; taken after 4 frames at least.
    ld a, [wPerformerUpdateFrames]                ; $50DF
    cp $04                                        ; $50E2
    jr c, jr_005_50f4                             ; $50E4

    ld a, [wPerformerTilesTarget]                 ; $50E6
    ld [hl], a                                    ; $50E9
    ld a, [wPerformerTilesTarget2]                ; $50EA
    ld [wPerformerTilesShown2], a                 ; $50ED
    xor a                                         ; $50F0
    ld [wPerformerUpdateFrames], a                ; $50F1

    ; Under $E9: one sprite list for the whole body.
jr_005_50f4:
    ld a, [wPerformerTilesShown]                  ; $50F4
    cp $e9                                        ; $50F7
    jr nc, jr_005_510b                            ; $50F9

    ld a, $50                                     ; $50FB
    ld hl, hScxBand1                              ; $50FD
    sub [hl]                                      ; $5100
    ld b, a                                       ; $5101
    ld c, $61                                     ; $5102
    ld a, [wPerformerTilesShown]                  ; $5104
    call Oam_AddMeta_B01_5D2B                     ; $5107
    ret                                           ; $510A


    ; From $E9: two lists. The performer moves with the background, hence x = $50 - scroll.
jr_005_510b:
    ld a, $50                                     ; $510B
    ld hl, hScxBand1                              ; $510D
    sub [hl]                                      ; $5110
    ld b, a                                       ; $5111
    ld c, $81                                     ; $5112
    ld a, [wPerformerTilesShown]                  ; $5114
    call Oam_AddMeta_B01_5D2B                     ; $5117
    ld a, [wPerformerTilesShown2]                 ; $511A
    call Oam_AddMeta_B01_5D2B                     ; $511D
    ret                                           ; $5120



; ================================================================================================================
; DjPerf_AnimateSpeakerBlink
; The speaker animation of the performance screen: while sound is on and channel 1's volume (NR12) is not 0, the
; animation of DjPerf_AnimateSpeakerBlink_Tbl51B5 (Japanese ROM), else that of DjPerf_AnimateSpeakerBlink_Tbl51BF
; (Japanese ROM); switching mirrors the frame (frame = $35 - frame) to keep its phase.
; -- cross-references, generated from the code --
; Called by: DjPerf_Animate, DjPerf_AnimateSprites
; Calls: DjPerf_Animator
; Reads: wAnimSlotFrame
; Writes: wAnimSlotFrame
; Takes the address of: wAnimSlotFrame
; ================================================================================================================
; C: L3 pass: not reached by the 206 BGB replays; executed in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz)
DjPerf_AnimateSpeakerBlink::
    ; Channel 1 sounds.
    ldh a, [rNR52]                                ; $5121
    bit 0, a                                      ; $5123
    jr z, jr_005_5146                             ; $5125

    ldh a, [rNR12]                                ; $5127
    and $f0                                       ; $5129
    jr z, jr_005_5146                             ; $512B

    ; It did not before: the frame is mirrored into the other list, so the movement goes on from the same place.
    ld a, [wAnimSlotFrame]                        ; $512D
    cp $2e                                        ; $5130
    jr nc, jr_005_513a                            ; $5132

    cpl                                           ; $5134
    add $36                                       ; $5135
    ld [wAnimSlotFrame], a                        ; $5137

    ; The list with sound.
jr_005_513a:
    ld hl, DjPerf_AnimateSpeakerBlink_Tbl515F     ; $513A
    ld de, wAnimSlotFrame                         ; $513D
    ld b, $02                                     ; $5140
    call DjPerf_Animator                          ; $5142
    ret                                           ; $5145


    ; No sound.
jr_005_5146:
    ld a, [wAnimSlotFrame]                        ; $5146
    cp $2e                                        ; $5149
    jr c, jr_005_5153                             ; $514B

    ; It did before: the frame mirrored the other way.
    cpl                                           ; $514D
    add $36                                       ; $514E
    ld [wAnimSlotFrame], a                        ; $5150

    ; The list without sound.
jr_005_5153:
    ld hl, DjPerf_AnimateSpeakerBlink_Tbl5169     ; $5153
    ld de, wAnimSlotFrame                         ; $5156
    ld b, $02                                     ; $5159
    call DjPerf_Animator                          ; $515B
    ret                                           ; $515E



; ================================================================================================================
; DjPerf_AnimateSpeakerBlink_Tbl515F
; -- cross-references, generated from the code --
; Data: 10 bytes
; Shown on: mode $1F state $05 (D.J. - performance), mode $1F state $06 (D.J. - save panel), mode $1F state $07
;     (D.J. - quit panel)
; Address taken by: DjPerf_AnimateSpeakerBlink
; ================================================================================================================
; C: auto: 10 bytes, bytes; referenced by DjPerf_AnimateSpeakerBlink. L3 pass: read in BGB in the scenarios dj_editor
; 1F:05, dj_editor_sound2 1F:05, dj_perf_start 1F:05, dj_perf_start_noise 1F:05
; (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
DjPerf_AnimateSpeakerBlink_Tbl515F::
    db $2e, $37, $78, $73, $00, $09, $0e, $80, $7a, $01


; ================================================================================================================
; DjPerf_AnimateSpeakerBlink_Tbl5169
; -- cross-references, generated from the code --
; Data: 10 bytes
; Shown on: mode $1F state $05 (D.J. - performance), mode $1F state $06 (D.J. - save panel), mode $1F state $07
;     (D.J. - quit panel)
; Address taken by: DjPerf_AnimateSpeakerBlink
; ================================================================================================================
; C: auto: 10 bytes, bytes; referenced by DjPerf_AnimateSpeakerBlink. L3 pass: not reached by the 206 BGB replays;
; read in the organic runs of the core emulator (coverage/results/merged_state/cov.npz, first read in mode 1F)
DjPerf_AnimateSpeakerBlink_Tbl5169::
    db $00, $09, $78, $73, $00, $09, $0e, $80, $7a, $01


; ================================================================================================================
; DjPerf_Equaliser
; The equaliser row of the performance screen (20 tiles, built in `wBgRowBuffer`, copied to $9EC0): the blank row,
; then every 4 ticks the first 4-tile group; 4 tiles lit for each of SOUND I, SOUND II and NOISE that is on and
; playing a note at its step; 4 more while channel 1 sounds (NR52 bit 0 and NR12's volume).
; -- cross-references, generated from the code --
; Called by: DjPerf_Animate
; Calls: DjPerf_CopyEqualiserRow, Mem_CopyFromBank, Vram_CopyFromBank
; Reads: wNoisePlayStep, wPerfChannelState, wSound1PlayStep, wSound2PlayStep, wTickFlag
; Takes the address of: wBgRowBuffer, wNoiseNotes, wPerfEqualiserPhase, wSound1Notes, wSound2Notes
; ================================================================================================================
; C: equaliser animation phase built in D000..D013; C: the routine is executed in this build's coverage run and at
; most a quarter of its Japanese instructions are unpaired
DjPerf_Equaliser::
    ; The blank row; the first group every 4 ticks (the phase counts `wTickFlag`).
    farcopy Mem_CopyFromBank, Map_20_7F00_DjPerf_Equaliser, wBgRowBuffer, $0014 ; $5173
    ld a, [wTickFlag]                             ; $5181
    ld hl, wPerfEqualiserPhase                    ; $5184
    add [hl]                                      ; $5187
    and $03                                       ; $5188
    ld [hl], a                                    ; $518A
    jr nz, jr_005_5196                            ; $518B

    ld hl, DjPerf_Equaliser_PtrTbl521E            ; $518D
    ld de, wBgRowBuffer                           ; $5190
    call DjPerf_CopyEqualiserRow                  ; $5193

    ; SOUND I on with a note at its step: its 4 tiles.
jr_005_5196:
    ld a, [wPerfChannelState]                     ; $5196
    and a                                         ; $5199
    jr z, jr_005_51b3                             ; $519A

    ld a, [wSound1PlayStep]                       ; $519C
    ld c, a                                       ; $519F
    ld b, $00                                     ; $51A0
    ld hl, wSound1Notes                           ; $51A2
    add hl, bc                                    ; $51A5
    ld a, [hl]                                    ; $51A6
    and a                                         ; $51A7
    jr z, jr_005_51b3                             ; $51A8

    ld hl, DjPerf_Equaliser_PtrTbl5222            ; $51AA
    ld de, wBgRowBuffer + $4                      ; $51AD
    call DjPerf_CopyEqualiserRow                  ; $51B0

    ; SOUND II, the same.
jr_005_51b3:
    ld a, [wPerfChannelState + $1]                ; $51B3
    and a                                         ; $51B6
    jr z, jr_005_51d0                             ; $51B7

    ld a, [wSound2PlayStep]                       ; $51B9
    ld c, a                                       ; $51BC
    ld b, $00                                     ; $51BD
    ld hl, wSound2Notes                           ; $51BF
    add hl, bc                                    ; $51C2
    ld a, [hl]                                    ; $51C3
    and a                                         ; $51C4
    jr z, jr_005_51d0                             ; $51C5

    ld hl, DjPerf_Equaliser_Tbl5226               ; $51C7
    ld de, wBgRowBuffer + $8                      ; $51CA
    call DjPerf_CopyEqualiserRow                  ; $51CD

    ; NOISE, the same.
jr_005_51d0:
    ld a, [wPerfChannelState + $2]                ; $51D0
    and a                                         ; $51D3
    jr z, jr_005_51ed                             ; $51D4

    ld a, [wNoisePlayStep]                        ; $51D6
    ld c, a                                       ; $51D9
    ld b, $00                                     ; $51DA
    ld hl, wNoiseNotes                            ; $51DC
    add hl, bc                                    ; $51DF
    ld a, [hl]                                    ; $51E0
    and a                                         ; $51E1
    jr z, jr_005_51ed                             ; $51E2

    ld hl, DjPerf_Equaliser_Tbl522A               ; $51E4
    ld de, wBgRowBuffer + $c                      ; $51E7
    call DjPerf_CopyEqualiserRow                  ; $51EA

    ; Channel 1 sounding (NR52 bit 0, NR12's volume not 0): the last 4 tiles.
jr_005_51ed:
    ldh a, [rNR52]                                ; $51ED
    bit 0, a                                      ; $51EF
    jr z, jr_005_5202                             ; $51F1

    ldh a, [rNR12]                                ; $51F3
    and $f0                                       ; $51F5
    jr z, jr_005_5202                             ; $51F7

    ld hl, DjPerf_Equaliser_Map522E               ; $51F9
    ld de, wBgRowBuffer + $10                     ; $51FC
    call DjPerf_CopyEqualiserRow                  ; $51FF

    ; The 20 tiles to $9EC0.
jr_005_5202:
    ld a, $00                                     ; $5202
    ld hl, wBgRowBuffer                           ; $5204
    ld de, $9ec0                                  ; $5207
    ld bc, $0014                                  ; $520A
    call Vram_CopyFromBank                        ; $520D
    ret                                           ; $5210



; ================================================================================================================
; DjPerf_CopyEqualiserRow
; Copies 4 bytes from HL to DE (only E is incremented: the destination stays in one page).
; -- cross-references, generated from the code --
; Called by: DjPerf_Equaliser
; ================================================================================================================
; C: L3 pass: not reached by the 206 BGB replays; executed in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz)
DjPerf_CopyEqualiserRow::
    REPT 4                                        ; $5211
        ld a, [hl+]
        ld [de], a
        inc e
    ENDR                                         ; 4 copies of 3 bytes
    ret                                           ; $521D



; ================================================================================================================
; DjPerf_Equaliser_PtrTbl521E
; -- cross-references, generated from the code --
; Data: 4 bytes
; Shown on: mode $1F state $05 (D.J. - performance)
; Address taken by: DjPerf_Equaliser
; ================================================================================================================
; C: auto: 4 bytes, word table; referenced by DjPerf_Equaliser. L3 pass: not reached by the 206 BGB replays; read in
; the organic runs of the core emulator (coverage/results/merged_state/cov.npz, first read in mode 1F)
DjPerf_Equaliser_PtrTbl521E::
    dw $4140
    dw $4342


; ================================================================================================================
; DjPerf_Equaliser_PtrTbl5222
; -- cross-references, generated from the code --
; Data: 4 bytes
; Shown on: mode $1F state $05 (D.J. - performance)
; Address taken by: DjPerf_Equaliser
; ================================================================================================================
; C: auto: 4 bytes, word table; referenced by DjPerf_Equaliser. L3 pass: read in BGB in the scenarios dj_editor 1F:05,
; dj_editor_sound2 1F:05, dj_perf_start 1F:05, dj_perf_start_noise 1F:05
; (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
DjPerf_Equaliser_PtrTbl5222::
    dw $5150
    dw $5352


; ================================================================================================================
; DjPerf_Equaliser_Tbl5226
; -- cross-references, generated from the code --
; Data: 4 bytes
; Shown on: mode $1F state $05 (D.J. - performance)
; Address taken by: DjPerf_Equaliser
; ================================================================================================================
; C: auto: 4 bytes, bytes; referenced by DjPerf_Equaliser. L3 pass: read in BGB in the scenarios dj_editor 1F:05,
; dj_editor_sound2 1F:05, dj_perf_start 1F:05, dj_perf_start_noise 1F:05
; (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
DjPerf_Equaliser_Tbl5226::
    db $50, $51, $52, $20


; ================================================================================================================
; DjPerf_Equaliser_Tbl522A
; -- cross-references, generated from the code --
; Data: 4 bytes
; Shown on: mode $1F state $05 (D.J. - performance)
; Address taken by: DjPerf_Equaliser
; ================================================================================================================
; C: auto: 4 bytes, bytes; referenced by DjPerf_Equaliser. L3 pass: read in BGB in the scenarios dj_editor 1F:05,
; dj_editor_sound2 1F:05, dj_perf_start 1F:05, dj_perf_start_noise 1F:05
; (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
DjPerf_Equaliser_Tbl522A::
    db $1c, $1d, $24, $2d


; ================================================================================================================
; DjPerf_Equaliser_Map522E
; -- cross-references, generated from the code --
; Data: 4 bytes
; Shown on: mode $1F state $05 (D.J. - performance)
; Address taken by: DjPerf_Equaliser
; ================================================================================================================
; C: auto: 4 bytes, tile map; referenced by DjPerf_Equaliser. L3 pass: read in BGB in the scenarios dj_editor 1F:05,
; dj_editor_sound2 1F:05, dj_perf_start 1F:05, dj_perf_start_noise 1F:05
; (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
DjPerf_Equaliser_Map522E::
    db $14, $15, $6e, $6e


; ================================================================================================================
; DjPerf_DrawPlayIcon
; D.J. performance screen: the play icon.
; -- cross-references, generated from the code --
; Called by: DjPerf_Animate, DjPerf_AnimateSprites
; Calls: Oam_AddMeta_B01_5D2B
; Reads: wPerfPausedIcon
; ================================================================================================================
; C
DjPerf_DrawPlayIcon::
    ld a, [wPerfPausedIcon]                       ; $5232
    and a                                         ; $5235
    jr nz, jr_005_5241                            ; $5236

    ld bc, $3d81                                  ; $5238
    ld a, $d1                                     ; $523B
    call Oam_AddMeta_B01_5D2B                     ; $523D
    ret                                           ; $5240


jr_005_5241:
    ld bc, $3f78                                  ; $5241
    ld a, $d1                                     ; $5244
    call Oam_AddMeta_B01_5D2B                     ; $5246
    ret                                           ; $5249



; ================================================================================================================
; DjPerf_DrawTempoNeedle
; D.J. performance screen: the tempo needle.
; -- cross-references, generated from the code --
; Called by: DjPerf_Animate, DjPerf_AnimateSprites
; Calls: Math_MulAL, Oam_AddMeta_B01_5D2B
; Reads: wPerfTempoAtRelease
; ================================================================================================================
; C
DjPerf_DrawTempoNeedle::
    ; The tempo from its minimum, $3C.
    ld a, [wPerfTempoAtRelease]                   ; $524A
    sub $3c                                       ; $524D
    ld l, $e3                                     ; $524F
    call Math_MulAL                               ; $5251

    ; Y = $76 + (tempo x $E3) / 4,096.
    ld bc, $0080                                  ; $5254
    add hl, bc                                    ; $5257
    ld a, h                                       ; $5258
    swap a                                        ; $5259
    and $0f                                       ; $525B
    add $76                                       ; $525D
    push af                                       ; $525F
    ld a, [wPerfTempoAtRelease]                   ; $5260
    sub $3c                                       ; $5263
    ld l, $5b                                     ; $5265
    call Math_MulAL                               ; $5267

    ; X = $2C - (tempo x $5B) / 4,096: the needle moves on a slope.
    ld bc, $0080                                  ; $526A
    add hl, bc                                    ; $526D
    ld a, h                                       ; $526E
    swap a                                        ; $526F
    and $0f                                       ; $5271
    cpl                                           ; $5273
    add $2d                                       ; $5274
    ld b, a                                       ; $5276
    pop af                                        ; $5277
    ld c, a                                       ; $5278
    ld a, $d1                                     ; $5279
    call Oam_AddMeta_B01_5D2B                     ; $527B
    ret                                           ; $527E



; ================================================================================================================
; DjPerf_DrawSpeakingIcon
; Meta-sprite $D2 at y $71, x $48 or $54 by `wPerformerSpeakingIcon`.
; -- cross-references, generated from the code --
; Called by: DjPerf_Animate, DjPerf_AnimateSprites
; Calls: Oam_AddMeta_B01_5D2B
; Reads: wPerformerSpeakingIcon
; ================================================================================================================
; C: L3 pass: not reached by the 206 BGB replays; executed in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz)
DjPerf_DrawSpeakingIcon::
    ld a, [wPerformerSpeakingIcon]                ; $527F
    and a                                         ; $5282
    jr nz, jr_005_528e                            ; $5283

    ld bc, $4871                                  ; $5285
    ld a, $d2                                     ; $5288
    call Oam_AddMeta_B01_5D2B                     ; $528A
    ret                                           ; $528D


jr_005_528e:
    ld bc, $5471                                  ; $528E
    ld a, $d2                                     ; $5291
    call Oam_AddMeta_B01_5D2B                     ; $5293
    ret                                           ; $5296



; ================================================================================================================
; DjPerf_DrawLevelSlider
; D.J. performance screen: the level slider.
; -- cross-references, generated from the code --
; Called by: DjPerf_Animate, DjPerf_AnimateSprites
; Calls: Oam_AddMeta_B01_5D2B
; Reads: wPerfLevelAtRelease
; ================================================================================================================
; C
DjPerf_DrawLevelSlider::
    ld a, [wPerfLevelAtRelease]                   ; $5297
    add $78                                       ; $529A
    ld c, a                                       ; $529C
    ld b, $57                                     ; $529D
    ld a, $d1                                     ; $529F
    call Oam_AddMeta_B01_5D2B                     ; $52A1
    ret                                           ; $52A4



; ================================================================================================================
; DjPerf_Animator
; D.J. editor (mode $1F), the performance screen: Animation slot stepper.
; -- cross-references, generated from the code --
; Called by: DjPerf_AnimateControlCursor, DjPerf_AnimateSpeakerBlink, DjPerf_PerformerScript_Id1,
;     DjPerf_PerformerScript_Id2, DjPerf_PerformerScript_Id3, DjPerf_PerformerScript_Id4,
;     DjPerf_PerformerScript_Id5, DjPerf_PerformerScript_Id6 (+ 2 more)
; Calls: DjPerf_AnimatorDraw
; ================================================================================================================
; C: animation slot stepper
DjPerf_Animator::
    ; A frame number outside the list (under its first or not under its end) goes back to the first.
    push bc                                       ; $52A5
    push de                                       ; $52A6
    ld a, [de]                                    ; $52A7
    cp [hl]                                       ; $52A8
    jr c, jr_005_52b0                             ; $52A9

    inc hl                                        ; $52AB
    cp [hl]                                       ; $52AC
    jr c, jr_005_52b3                             ; $52AD

    dec hl                                        ; $52AF

jr_005_52b0:
    ld a, [hl]                                    ; $52B0
    ld [de], a                                    ; $52B1
    inc hl                                        ; $52B2

    ; The three arrays of the slots are 4 bytes apart: frame, timer, done.
jr_005_52b3:
    inc hl                                        ; $52B3
    ld a, e                                       ; $52B4
    add $04                                       ; $52B5
    ld e, a                                       ; $52B7
    jr nc, jr_005_52bb                            ; $52B8

    inc d                                         ; $52BA

jr_005_52bb:
    ld a, [hl+]                                   ; $52BB
    ld [de], a                                    ; $52BC
    ld a, e                                       ; $52BD
    add $04                                       ; $52BE
    ld e, a                                       ; $52C0
    jr nc, jr_005_52c4                            ; $52C1

    inc d                                         ; $52C3

    ; The list's data pointer; the record is drawn and timed by `DjPerf_AnimatorDraw`.
jr_005_52c4:
    ld a, [hl+]                                   ; $52C4
    ld [de], a                                    ; $52C5
    push hl                                       ; $52C6
    ld e, [hl]                                    ; $52C7
    call DjPerf_AnimatorDraw                      ; $52C8

    ; The next slot and the next list.
    pop hl                                        ; $52CB
    pop de                                        ; $52CC
    pop bc                                        ; $52CD
    inc hl                                        ; $52CE
    inc de                                        ; $52CF
    dec b                                         ; $52D0
    jr nz, DjPerf_Animator                        ; $52D1

    ret                                           ; $52D3



; ================================================================================================================
; DjPerf_AnimatorDraw
; D.J. editor (mode $1F), the performance screen: Draws one animation slot.
; -- cross-references, generated from the code --
; Called by: DjPerf_Animator
; Calls: Oam_AddMeta_B01_5D2B
; Writes: wPerformerTilesTarget
; Takes the address of: wAnimSlotDone, wAnimSlotFrame, wAnimSlotTimer, wAnimSlotX, wAnimSlotY
; ================================================================================================================
; C: draws one animation slot
DjPerf_AnimatorDraw::
    ld d, $00                                     ; $52D4
    ld hl, wAnimSlotDone                          ; $52D6
    add hl, de                                    ; $52D9
    ld [hl], $00                                  ; $52DA

    ; The slot's frame in its animation table (2 bytes: picture, ticks).
    ld hl, wAnimSlotFrame                         ; $52DC
    add hl, de                                    ; $52DF
    ld a, [hl]                                    ; $52E0
    sla a                                         ; $52E1
    ld c, a                                       ; $52E3
    ld b, $00                                     ; $52E4
    ld hl, DjPerf_AnimatorDraw_Tbl532B            ; $52E6
    add hl, bc                                    ; $52E9
    ld a, [hl+]                                   ; $52EA
    push hl                                       ; $52EB
    ld hl, wAnimSlotX                             ; $52EC
    add hl, de                                    ; $52EF
    ld b, [hl]                                    ; $52F0
    ld hl, wAnimSlotY                             ; $52F1
    add hl, de                                    ; $52F4
    ld c, [hl]                                    ; $52F5

    ; A picture below $DD is a meta-sprite at the slot's position; $DD and above asks for performer tiles.
    cp $dd                                        ; $52F6
    jr nc, jr_005_52ff                            ; $52F8

    call Oam_AddMeta_B01_5D2B                     ; $52FA
    jr jr_005_5302                                ; $52FD

jr_005_52ff:
    ld [wPerformerTilesTarget], a                 ; $52FF

    ; Ticks run out: the next frame; at $FF, the loop target and the slot marked done.
jr_005_5302:
    ld hl, wAnimSlotTimer                         ; $5302
    add hl, de                                    ; $5305
    ld a, [hl]                                    ; $5306
    pop hl                                        ; $5307
    cp [hl]                                       ; $5308
    jr c, jr_005_5324                             ; $5309

    inc hl                                        ; $530B
    ld a, [hl+]                                   ; $530C
    cp $ff                                        ; $530D
    ld a, [hl]                                    ; $530F
    ld hl, wAnimSlotFrame                         ; $5310
    add hl, de                                    ; $5313
    jr z, jr_005_531c                             ; $5314

    ld a, [hl]                                    ; $5316
    inc a                                         ; $5317
    ld [hl], a                                    ; $5318
    xor a                                         ; $5319
    jr jr_005_5324                                ; $531A

jr_005_531c:
    ld [hl], a                                    ; $531C
    ld hl, wAnimSlotDone                          ; $531D
    add hl, de                                    ; $5320
    ld [hl], $01                                  ; $5321
    xor a                                         ; $5323

jr_005_5324:
    inc a                                         ; $5324
    ld hl, wAnimSlotTimer                         ; $5325
    add hl, de                                    ; $5328
    ld [hl], a                                    ; $5329
    ret                                           ; $532A



; ================================================================================================================
; DjPerf_AnimatorDraw_Tbl532B
; -- cross-references, generated from the code --
; Data: 110 bytes
; Address taken by: DjPerf_AnimatorDraw
; ================================================================================================================
; C: auto: 110 bytes, bytes; referenced by DjPerf_AnimatorDraw. L3 pass: not reached by the 206 BGB replays; read in
; the organic runs of the core emulator (coverage/results/merged_state/cov.npz, first read in mode 1F 20)
DjPerf_AnimatorDraw_Tbl532B::
    db $c9, $0a, $ca, $08, $cb, $08, $cc, $0a, $cd, $0a, $ce, $08, $cf, $08, $d0, $0a
    db $ff, $00, $d3, $0a, $d4, $08, $d3, $08, $d4, $0a, $ff, $09, $da, $0a, $db, $0a
    db $da, $0a, $dc, $0a, $ff, $0e, $da, $0a, $db, $0a, $ff, $13, $da, $0a, $dc, $0a
    db $ff, $16, $dd, $08, $de, $08, $ff, $1a, $df, $05, $e0, $04, $e1, $07, $ff, $1d
    db $e2, $04, $ff, $20, $e3, $08, $e4, $08, $ff, $23, $e3, $08, $e5, $08, $ff, $26
    db $e3, $08, $e6, $08, $ff, $29, $e7, $0b, $e8, $0b, $ff, $2c, $d0, $0a, $cf, $08
    db $ce, $08, $cd, $0a, $cc, $0a, $cb, $08, $ca, $08, $c9, $0a, $ff, $2e


; ================================================================================================================
; DjPerf_Input
; The performance controls. The control cursor (`wPerfControlCursor` 0-4) moves with Left / Right. With the cursor
; on 0, Left held plays the tune backwards (step -1). On 4, with Right held, Up / Down shift the pitch
; (`wPerfPitchShift`, -12 to +12), and a new Right press rewinds the three channels; when Right is let go the
; shift drifts back to 0 one step a frame. A: a voice from DjPerf_Input_Tbl554D (Japanese ROM) [level], the
; speaking icon and the performer's script 6. Start: pauses (all channels muted); released after a tap (under 30
; frames) while playing, it rewinds and stays stopped; after a hold, or when it was already stopped, it plays
; again. B: the performer's script 8 (it leads to state 6, the leave). Then the keys of the current control
; (`DjPerf_Input_Channel1Keys`-`3`, `DjPerf_Input_LevelKeys`). (I)
; -- cross-references, generated from the code --
; Called by: Mode1F_State05_Performance
; Calls: DjEd_StepLeftRight, DjPerf_DrawChannel1State, DjPerf_DrawChannel2State, DjPerf_DrawChannel3State,
;     DjPerf_NR51MaskAll, DjPerf_NR51MaskFromChannels, Snd_PlayFromList
; Reads: hKeysHeld, hKeysNew, hKeysReleased, wPerfControlCursor, wPerfLevel, wPerformerScriptId, wPerfPaused,
;     wPerfPausedAtStart (+ 2 more)
; Writes: wAnimSlotFrame, wAnimSlotTimer, wNoisePlayStep, wPerformerScriptId, wPerformerSpeakingIcon, wPerfPaused,
;     wPerfPausedAtStart, wPerfPitchShift (+ 4 more)
; Takes the address of: wPerfControlCursor, wPerfStartHold
; ================================================================================================================
; C: performance screen control: tempo / channels / level; Start; A; B; Left / Right pitch
DjPerf_Input::
    ; Step +1, unless control 0 with Left held (backwards); Right let go: the pitch drifts back to 0.
    ld a, $01                                     ; $5399
    ld [wPerfStepIncrement], a                    ; $539B
    ldh a, [hKeysHeld]                            ; $539E
    bit PADB_RIGHT, a                             ; $53A0
    jr nz, jr_005_53b5                            ; $53A2

    ld a, [wPerfPitchShift]                       ; $53A4
    and a                                         ; $53A7
    jr z, jr_005_53b5                             ; $53A8

    bit 7, a                                      ; $53AA
    jr nz, jr_005_53b1                            ; $53AC

    dec a                                         ; $53AE
    jr jr_005_53b2                                ; $53AF

jr_005_53b1:
    inc a                                         ; $53B1

jr_005_53b2:
    ld [wPerfPitchShift], a                       ; $53B2

jr_005_53b5:
    ldh a, [hKeysHeld]                            ; $53B5
    and PADF_RIGHT | PADF_LEFT                    ; $53B7
    jr z, jr_005_5421                             ; $53B9

    ld a, [wPerfControlCursor]                    ; $53BB
    and a                                         ; $53BE
    jr nz, jr_005_53cd                            ; $53BF

    ldh a, [hKeysHeld]                            ; $53C1
    bit PADB_LEFT, a                              ; $53C3
    jr z, jr_005_53cd                             ; $53C5

    ld a, $ff                                     ; $53C7
    ld [wPerfStepIncrement], a                    ; $53C9
    ret                                           ; $53CC


    ; Control 4 with Right held: Up / Down shift the pitch (-12 to +12), a new Right rewinds; else Left / Right move
    ; the control cursor.
jr_005_53cd:
    ld a, [wPerfControlCursor]                    ; $53CD
    cp $04                                        ; $53D0
    jr nz, jr_005_5411                            ; $53D2

    ldh a, [hKeysHeld]                            ; $53D4
    bit PADB_UP, a                                ; $53D6
    jr nz, jr_005_53ef                            ; $53D8

    bit PADB_DOWN, a                              ; $53DA
    jr nz, jr_005_5400                            ; $53DC

    ldh a, [hKeysNew]                             ; $53DE
    bit PADB_RIGHT, a                             ; $53E0
    jr z, jr_005_5411                             ; $53E2

    xor a                                         ; $53E4
    ld [wSound1PlayStep], a                       ; $53E5
    ld [wSound2PlayStep], a                       ; $53E8
    ld [wNoisePlayStep], a                        ; $53EB
    ret                                           ; $53EE


jr_005_53ef:
    ldh a, [hKeysHeld]                            ; $53EF
    bit PADB_RIGHT, a                             ; $53F1
    jr z, jr_005_5411                             ; $53F3

    ld a, [wPerfPitchShift]                       ; $53F5
    inc a                                         ; $53F8
    cp $0c                                        ; $53F9
    ret z                                         ; $53FB

    ld [wPerfPitchShift], a                       ; $53FC
    ret                                           ; $53FF


jr_005_5400:
    ldh a, [hKeysHeld]                            ; $5400
    bit PADB_RIGHT, a                             ; $5402
    jr z, jr_005_5411                             ; $5404

    ld a, [wPerfPitchShift]                       ; $5406
    dec a                                         ; $5409
    cp $f4                                        ; $540A
    ret z                                         ; $540C

    ld [wPerfPitchShift], a                       ; $540D
    ret                                           ; $5410


jr_005_5411:
    ld a, [wPerfControlCursor]                    ; $5411
    ld bc, $0004                                  ; $5414
    call DjEd_StepLeftRight                       ; $5417
    ld hl, wPerfControlCursor                     ; $541A
    cp [hl]                                       ; $541D
    ret z                                         ; $541E

    ld [hl], a                                    ; $541F
    ret                                           ; $5420


    ; A: the voice of the level, the speaking icon, the performer's script 6.
jr_005_5421:
    ldh a, [hKeysNew]                             ; $5421
    bit PADB_A, a                                 ; $5423
    jr z, jr_005_5449                             ; $5425

    ld a, [wPerfLevel]                            ; $5427
    ld hl, DjPerf_Input_Tbl54F7                   ; $542A
    call Snd_PlayFromList                         ; $542D
    ld a, $01                                     ; $5430
    ld [wPerformerSpeakingIcon], a                ; $5432
    ld a, [wPerformerScriptId]                    ; $5435
    and a                                         ; $5438
    ret nz                                        ; $5439

    ld a, $06                                     ; $543A
    ld [wPerformerScriptId], a                    ; $543C
    ld a, $1c                                     ; $543F
    ld [wAnimSlotFrame + $3], a                   ; $5441
    xor a                                         ; $5444
    ld [wAnimSlotTimer + $3], a                   ; $5445
    ret                                           ; $5448


    ; Start pressed: muted, the pause state kept to decide at the release.
jr_005_5449:
    ldh a, [hKeysNew]                             ; $5449
    bit PADB_START, a                             ; $544B
    jr z, jr_005_5485                             ; $544D

    ui_sfx $04                                    ; $544F
    xor a                                         ; $5456
    ld [wPerfStartHold], a                        ; $5457
    ld a, [wPerfPaused]                           ; $545A
    ld [wPerfPausedAtStart], a                    ; $545D
    ld a, $01                                     ; $5460
    ld [wPerfPaused], a                           ; $5462
    call DjPerf_NR51MaskAll                       ; $5465
    call DjPerf_DrawChannel1State                 ; $5468
    call DjPerf_DrawChannel2State                 ; $546B
    call DjPerf_DrawChannel3State                 ; $546E
    ld a, [wPerformerScriptId]                    ; $5471
    and a                                         ; $5474
    ret nz                                        ; $5475

    ld a, $07                                     ; $5476
    ld [wPerformerScriptId], a                    ; $5478
    ld a, $28                                     ; $547B
    ld [wAnimSlotFrame + $3], a                   ; $547D
    xor a                                         ; $5480
    ld [wAnimSlotTimer + $3], a                   ; $5481
    ret                                           ; $5484


    ; Start held: counted; released: a tap while playing rewinds (and stays stopped), else play again.
jr_005_5485:
    ldh a, [hKeysHeld]                            ; $5485
    bit PADB_START, a                             ; $5487
    jr z, jr_005_5491                             ; $5489

    ld hl, wPerfStartHold                         ; $548B
    inc [hl]                                      ; $548E
    jr jr_005_54df                                ; $548F

jr_005_5491:
    ldh a, [hKeysReleased]                        ; $5491
    bit PADB_START, a                             ; $5493
    jr z, jr_005_54ca                             ; $5495

    ld a, [wPerfPausedAtStart]                    ; $5497
    and a                                         ; $549A
    jr nz, jr_005_54af                            ; $549B

    ld a, [wPerfStartHold]                        ; $549D
    cp $1e                                        ; $54A0
    jr nc, jr_005_54af                            ; $54A2

    xor a                                         ; $54A4
    ld [wSound1PlayStep], a                       ; $54A5
    ld [wSound2PlayStep], a                       ; $54A8
    ld [wNoisePlayStep], a                        ; $54AB
    ret                                           ; $54AE


jr_005_54af:
    xor a                                         ; $54AF
    ld [wPerfPaused], a                           ; $54B0
    call DjPerf_NR51MaskFromChannels              ; $54B3
    ld a, [wPerformerScriptId]                    ; $54B6
    and a                                         ; $54B9
    ret nz                                        ; $54BA

    ld a, $07                                     ; $54BB
    ld [wPerformerScriptId], a                    ; $54BD
    ld a, $28                                     ; $54C0
    ld [wAnimSlotFrame + $3], a                   ; $54C2
    xor a                                         ; $54C5
    ld [wAnimSlotTimer + $3], a                   ; $54C6
    ret                                           ; $54C9


    ; B: the performer's script 8 (the leave).
jr_005_54ca:
    ldh a, [hKeysNew]                             ; $54CA
    bit PADB_B, a                                 ; $54CC
    jr z, jr_005_54df                             ; $54CE

    ld a, $08                                     ; $54D0
    ld [wPerformerScriptId], a                    ; $54D2
    ld a, $2b                                     ; $54D5
    ld [wAnimSlotFrame + $3], a                   ; $54D7
    xor a                                         ; $54DA
    ld [wAnimSlotTimer + $3], a                   ; $54DB
    ret                                           ; $54DE


    ; Up / Down for the current control.
jr_005_54df:
    ld a, [wPerfControlCursor]                    ; $54DF
    and a                                         ; $54E2
    jr z, jr_005_5509                             ; $54E3

    cp $01                                        ; $54E5
    jp z, DjPerf_Input_Channel1Keys               ; $54E7

    cp $02                                        ; $54EA
    jp z, DjPerf_Input_Channel2Keys               ; $54EC

    cp $03                                        ; $54EF
    jp z, DjPerf_Input_Channel3Keys               ; $54F1

    jp DjPerf_Input_LevelKeys                     ; $54F4



; ================================================================================================================
; DjPerf_Input_Tbl54F7
; Auto: 18 bytes, bytes; referenced by DjPerf_Input.; read in the organic runs of the core emulator ; C: the
; Japanese bytes with relocated pointers only (every differing byte is in a word that maps through the byte map).
; -- cross-references, generated from the code --
; Calls: DjEd_StepDownUp, DjPerf_DrawTempo
; Reads: hKeysNewRepeat, hKeysReleased, wPerformerScriptId, wTempo
; Writes: wAnimSlotFrame, wAnimSlotTimer, wPerformerScriptId
; Takes the address of: wDirtyFlag, wPerfTempoAtRelease, wTempo
; Address taken by: DjPerf_Input
; ================================================================================================================
; C: auto: 18 bytes, bytes; referenced by DjPerf_Input. L3 pass: not reached by the 206 BGB replays; read in the
; organic runs of the core emulator (coverage/results/merged_state/cov.npz, first read in mode 1F 20); C: the Japanese
; bytes with relocated pointers only (every differing byte is in a word that ...
DjPerf_Input_Tbl54F7::
    db SFX1_DJ_PERFORM_SE_1, SNDCH_SFX1  ; #1
    db SFX1_DJ_PERFORM_SE_2, SNDCH_SFX1  ; #2
    db SFX1_DJ_PERFORM_SE_3, SNDCH_SFX1  ; #3
    db SFX1_DJ_PERFORM_SE_4, SNDCH_SFX1  ; #4
    db SFX1_RUN_CELEBRATION, SNDCH_SFX1  ; #5
    db SFX1_DJ_PERFORM_SE_6, SNDCH_SFX1  ; #6
    db SFX1_DJ_PERFORM_SE_7, SNDCH_SFX1  ; #7
    db SFX1_DJ_PERFORM_SE_8, SNDCH_SFX1  ; #8
    db SFX1_DJ_PERFORM_SE_9, SNDCH_SFX1  ; #9

    ; Up or Down: the tempo.
jr_005_5509:
    ldh a, [hKeysNewRepeat]                       ; $5509
    and PADF_UP | PADF_DOWN                       ; $550B
    jr z, jr_005_5526                             ; $550D

    ld a, [wTempo]                                ; $550F
    ld bc, $0ff0                                  ; $5512
    call DjEd_StepDownUp                          ; $5515

    ; Drawn, and marked as changed, only if it moved.
    ld hl, wTempo                                 ; $5518
    cp [hl]                                       ; $551B
    ret z                                         ; $551C

    ld [hl], a                                    ; $551D
    call DjPerf_DrawTempo                         ; $551E
    ld hl, wDirtyFlag                             ; $5521
    inc [hl]                                      ; $5524
    ret                                           ; $5525


    ; The key is released:
jr_005_5526:
    ldh a, [hKeysReleased]                        ; $5526
    and PADF_UP | PADF_DOWN                       ; $5528
    ret z                                         ; $552A

    ld a, [wTempo]                                ; $552B
    ld hl, wPerfTempoAtRelease                    ; $552E
    cp [hl]                                       ; $5531
    ret z                                         ; $5532

    ; the performer reacts to the new tempo, unless it is busy.
    ld [hl], a                                    ; $5533
    ld a, [wPerformerScriptId]                    ; $5534
    and a                                         ; $5537
    ret nz                                        ; $5538

    ld a, $01                                     ; $5539
    ld [wPerformerScriptId], a                    ; $553B
    ld a, $19                                     ; $553E
    ld [wAnimSlotFrame + $3], a                   ; $5540
    xor a                                         ; $5543
    ld [wAnimSlotTimer + $3], a                   ; $5544
    ret                                           ; $5547



; ================================================================================================================
; DjPerf_Input_Channel1Keys
; Control 1, SOUND I: Up / Down (with repeat) change its state (`DjPerf_ChannelToggleKeys`); on a change, its
; indicator is redrawn and the performer plays script 2.
; -- cross-references, generated from the code --
; Jumped to from: DjPerf_Input
; Calls: DjPerf_ChannelToggleKeys, DjPerf_DrawChannel1State
; Reads: hKeysNewRepeat, wPerfChannelState, wPerformerScriptId
; Writes: wAnimSlotFrame, wAnimSlotTimer, wPerformerScriptId
; Takes the address of: wPerfChannelState
; ================================================================================================================
; C: selector $D8B3 = 1: Up / Down held ($FFA3 and $C0) step channel 1 ($D8B4) and redraw its state; restarts the
; performer script when idle (branch target; code read)
DjPerf_Input_Channel1Keys::
    ; Up or Down only.
    ldh a, [hKeysNewRepeat]                       ; $5548
    and PADF_UP | PADF_DOWN                       ; $554A
    ret z                                         ; $554C

    ld a, [wPerfChannelState]                     ; $554D
    call DjPerf_ChannelToggleKeys                 ; $5550
    ld hl, wPerfChannelState                      ; $5553
    cp [hl]                                       ; $5556
    ret z                                         ; $5557

    ; The new state is shown.
    ld [hl], a                                    ; $5558
    call DjPerf_DrawChannel1State                 ; $5559
    ld a, [wPerformerScriptId]                    ; $555C
    and a                                         ; $555F
    ret nz                                        ; $5560

    ; The performer plays the channel's script if it is free.
    ld a, $02                                     ; $5561
    ld [wPerformerScriptId], a                    ; $5563
    ld a, $22                                     ; $5566
    ld [wAnimSlotFrame + $3], a                   ; $5568
    xor a                                         ; $556B
    ld [wAnimSlotTimer + $3], a                   ; $556C
    ret                                           ; $556F



; ================================================================================================================
; DjPerf_Input_Channel2Keys
; Control 2, SOUND II: as `DjPerf_Input_Channel1Keys`, on `wPerfChannelState` + 1. (I)
; -- cross-references, generated from the code --
; Jumped to from: DjPerf_Input
; Calls: DjPerf_ChannelToggleKeys, DjPerf_DrawChannel2State
; Reads: hKeysNewRepeat, wPerfChannelState, wPerformerScriptId
; Writes: wAnimSlotFrame, wAnimSlotTimer, wPerformerScriptId
; Takes the address of: wPerfChannelState
; ================================================================================================================
; C: selector $D8B3 = 2: Up / Down step channel 2 ($D8B5) (branch target; code read)
DjPerf_Input_Channel2Keys::
    ; Up or Down only.
    ldh a, [hKeysNewRepeat]                       ; $5570
    and PADF_UP | PADF_DOWN                       ; $5572
    ret z                                         ; $5574

    ld a, [wPerfChannelState + $1]                ; $5575
    call DjPerf_ChannelToggleKeys                 ; $5578
    ld hl, wPerfChannelState + $1                 ; $557B
    cp [hl]                                       ; $557E
    ret z                                         ; $557F

    ; The new state is shown.
    ld [hl], a                                    ; $5580
    call DjPerf_DrawChannel2State                 ; $5581
    ld a, [wPerformerScriptId]                    ; $5584
    and a                                         ; $5587
    ret nz                                        ; $5588

    ; The performer plays the channel's script if it is free.
    ld a, $03                                     ; $5589
    ld [wPerformerScriptId], a                    ; $558B
    ld a, $22                                     ; $558E
    ld [wAnimSlotFrame + $3], a                   ; $5590
    xor a                                         ; $5593
    ld [wAnimSlotTimer + $3], a                   ; $5594
    ret                                           ; $5597



; ================================================================================================================
; DjPerf_Input_Channel3Keys
; Control 3, NOISE: as `DjPerf_Input_Channel1Keys`, on `wPerfChannelState` + 2. (I)
; -- cross-references, generated from the code --
; Jumped to from: DjPerf_Input
; Calls: DjPerf_ChannelToggleKeys, DjPerf_DrawChannel3State
; Reads: hKeysNewRepeat, wPerfChannelState, wPerformerScriptId
; Writes: wAnimSlotFrame, wAnimSlotTimer, wPerformerScriptId
; Takes the address of: wPerfChannelState
; ================================================================================================================
; C: selector $D8B3 = 3: Up / Down step channel 3 ($D8B6) (branch target; code read)
DjPerf_Input_Channel3Keys::
    ; Up or Down only.
    ldh a, [hKeysNewRepeat]                       ; $5598
    and PADF_UP | PADF_DOWN                       ; $559A
    ret z                                         ; $559C

    ld a, [wPerfChannelState + $2]                ; $559D
    call DjPerf_ChannelToggleKeys                 ; $55A0
    ld hl, wPerfChannelState + $2                 ; $55A3
    cp [hl]                                       ; $55A6
    ret z                                         ; $55A7

    ; The new state is shown.
    ld [hl], a                                    ; $55A8
    call DjPerf_DrawChannel3State                 ; $55A9
    ld a, [wPerformerScriptId]                    ; $55AC
    and a                                         ; $55AF
    ret nz                                        ; $55B0

    ; The performer plays the channel's script if it is free.
    ld a, $04                                     ; $55B1
    ld [wPerformerScriptId], a                    ; $55B3
    ld a, $22                                     ; $55B6
    ld [wAnimSlotFrame + $3], a                   ; $55B8
    xor a                                         ; $55BB
    ld [wAnimSlotTimer + $3], a                   ; $55BC
    ret                                           ; $55BF



; ================================================================================================================
; DjPerf_Input_LevelKeys
; Control 4, the level: Up / Down (with repeat) step `wPerfLevel` 0-8 (`DjEd_StepDownUp`), the digit redrawn; when
; the key is let go with a new level, the performer plays script 5. The level picks the voice of A
; (DjPerf_Input_Tbl554D (Japanese ROM)).
; -- cross-references, generated from the code --
; Jumped to from: DjPerf_Input
; Calls: DjEd_StepDownUp, DjPerf_DrawLevelDigit
; Reads: hKeysNewRepeat, hKeysReleased, wPerfLevel, wPerformerScriptId
; Writes: wAnimSlotFrame, wAnimSlotTimer, wPerformerScriptId
; Takes the address of: wPerfLevel, wPerfLevelAtRelease
; ================================================================================================================
; C: any other selector value: Up / Down step the level $D8B7 (DjEd_StepDownUp, 8 steps) and redraw the level digit
; (branch target; code read)
DjPerf_Input_LevelKeys::
    ; Up or Down held: the level, 0 to 8.
    ldh a, [hKeysNewRepeat]                       ; $55C0
    and PADF_UP | PADF_DOWN                       ; $55C2
    jr z, jr_005_55d9                             ; $55C4

    ld a, [wPerfLevel]                            ; $55C6
    ld bc, $0008                                  ; $55C9
    call DjEd_StepDownUp                          ; $55CC
    ld hl, wPerfLevel                             ; $55CF
    cp [hl]                                       ; $55D2
    ret z                                         ; $55D3

    ld [hl], a                                    ; $55D4
    call DjPerf_DrawLevelDigit                    ; $55D5
    ret                                           ; $55D8


    ; Released with a new level: the slider moves,
jr_005_55d9:
    ldh a, [hKeysReleased]                        ; $55D9
    and PADF_UP | PADF_DOWN                       ; $55DB
    ret z                                         ; $55DD

    ld a, [wPerfLevel]                            ; $55DE
    ld hl, wPerfLevelAtRelease                    ; $55E1
    cp [hl]                                       ; $55E4
    ret z                                         ; $55E5

    ; and the performer plays script 5 if it is free.
    ld [hl], a                                    ; $55E6
    ld a, [wPerformerScriptId]                    ; $55E7
    and a                                         ; $55EA
    ret nz                                        ; $55EB

    ld a, $05                                     ; $55EC
    ld [wPerformerScriptId], a                    ; $55EE
    ld a, $25                                     ; $55F1
    ld [wAnimSlotFrame + $3], a                   ; $55F3
    xor a                                         ; $55F6
    ld [wAnimSlotTimer + $3], a                   ; $55F7
    ret                                           ; $55FA



; ================================================================================================================
; DjPerf_ChannelToggleKeys
; A channel state in A: 0 off, 1 on, 2 fading out, 3 fading in. Up steps it down, Down up, both modulo 4; while
; the tune plays and B is held, Up gives 3 (fade in) and Down 2 (fade out).
; -- cross-references, generated from the code --
; Called by: DjPerf_Input_Channel1Keys, DjPerf_Input_Channel2Keys, DjPerf_Input_Channel3Keys
; Takes the address of: hKeysNew, wPerfPaused
; ================================================================================================================
; C: L3 pass: no organic run reached it (BGB replays, BGB scenarios, core organic runs); C from the code: Up / Down
; step the channel state 0-3 on the performance screen (paused: A / B shortcuts to 3 / 2)
DjPerf_ChannelToggleKeys::
    ; While the tune plays, B held gives the fades.
    ld hl, wPerfPaused                            ; $55FB
    bit 0, [hl]                                   ; $55FE
    ld hl, hKeysNew                               ; $5600
    jr nz, jr_005_5609                            ; $5603

    bit 1, a                                      ; $5605
    jr nz, jr_005_5618                            ; $5607

    ; Up: one state back.
jr_005_5609:
    bit 6, [hl]                                   ; $5609
    jr z, jr_005_5611                             ; $560B

    dec a                                         ; $560D
    and $03                                       ; $560E
    ret                                           ; $5610


    ; Down: one state on.
jr_005_5611:
    bit 7, [hl]                                   ; $5611
    ret z                                         ; $5613

    inc a                                         ; $5614
    and $03                                       ; $5615
    ret                                           ; $5617


    ; With B, Up: fade in.
jr_005_5618:
    bit 6, [hl]                                   ; $5618
    jr z, jr_005_561f                             ; $561A

    ld a, $03                                     ; $561C
    ret                                           ; $561E


    ; With B, Down: fade out.
jr_005_561f:
    bit 7, [hl]                                   ; $561F
    ret z                                         ; $5621

    ld a, $02                                     ; $5622
    ret                                           ; $5624



; ================================================================================================================
; DjPerf_ChannelFade
; D.J. editor (mode $1F), the performance screen: Fades the three channels in and out on each tick.
; -- cross-references, generated from the code --
; Called by: Mode1F_State05_Performance
; Calls: DjPerf_ChannelStep, DjPerf_DrawChannel1State, DjPerf_DrawChannel2State, DjPerf_DrawChannel3State,
;     DjSnd_BuildWaveStaging
; Reads: wTickFlag
; Takes the address of: wNoiseVolAtten, wPerfChannelState, wSound1VolAtten, wSound2VolAtten
; ================================================================================================================
; C: fades the three channels in and out on each tick
DjPerf_ChannelFade::
    ; Once per tick of the tune.
    ld a, [wTickFlag]                             ; $5625
    and a                                         ; $5628
    ret z                                         ; $5629

    ; C holds the channel's two bits of NR51.
    ld c, $22                                     ; $562A
    ld hl, wSound1VolAtten                        ; $562C
    ld de, wPerfChannelState                      ; $562F
    call DjPerf_ChannelStep                       ; $5632
    ld c, $44                                     ; $5635
    ld hl, wSound2VolAtten                        ; $5637
    ld de, wPerfChannelState + $1                 ; $563A
    call DjPerf_ChannelStep                       ; $563D
    ld c, $88                                     ; $5640
    ld hl, wNoiseVolAtten                         ; $5642
    ld de, wPerfChannelState + $2                 ; $5645
    call DjPerf_ChannelStep                       ; $5648

    ; The wave carries its own volume: built again. The three indicators.
    call DjSnd_BuildWaveStaging                   ; $564B
    call DjPerf_DrawChannel1State                 ; $564E
    call DjPerf_DrawChannel2State                 ; $5651
    call DjPerf_DrawChannel3State                 ; $5654
    ret                                           ; $5657



; ================================================================================================================
; DjPerf_ChannelStep
; One channel's state at DE, its fade counter at HL, its NR51 bits in C: 0 off (bits cleared, counter 15); 1 on
; (bits set, counter 0); 2 fading out (counter + 1 a tick; at 15 the channel goes off, state 0); 3 fading in
; (counter - 1; at 0 the state becomes 1).
; -- cross-references, generated from the code --
; Called by: DjPerf_ChannelFade
; Reads: wPerfNr51Mask
; Writes: wPerfNr51Mask
; ================================================================================================================
; C: one channel state machine (0 off .. 3 fading in)
DjPerf_ChannelStep::
    ; State 0: the channel's NR51 bits cleared, the counter at 15.
    ld a, [de]                                    ; $5658
    and a                                         ; $5659
    jr nz, jr_005_566a                            ; $565A

    ld a, c                                       ; $565C
    cpl                                           ; $565D
    ld c, a                                       ; $565E
    ld a, [wPerfNr51Mask]                         ; $565F
    and c                                         ; $5662
    ld [wPerfNr51Mask], a                         ; $5663
    ld a, $0f                                     ; $5666
    ld [hl], a                                    ; $5668
    ret                                           ; $5669


jr_005_566a:
    push af                                       ; $566A
    ld a, [wPerfNr51Mask]                         ; $566B
    or c                                          ; $566E
    ld [wPerfNr51Mask], a                         ; $566F
    pop af                                        ; $5672

    ; State 1: on, counter 0.
    cp $01                                        ; $5673
    jr nz, jr_005_567a                            ; $5675

    xor a                                         ; $5677
    ld [hl], a                                    ; $5678
    ret                                           ; $5679


    ; State 2: fading out; at 15 the channel off.
jr_005_567a:
    cp $02                                        ; $567A
    jr nz, jr_005_5693                            ; $567C

    ld a, [hl]                                    ; $567E
    cp $0f                                        ; $567F
    jr z, jr_005_5686                             ; $5681

    inc a                                         ; $5683
    ld [hl], a                                    ; $5684
    ret                                           ; $5685


jr_005_5686:
    ld a, c                                       ; $5686
    cpl                                           ; $5687
    ld c, a                                       ; $5688
    ld a, [wPerfNr51Mask]                         ; $5689
    and c                                         ; $568C
    ld [wPerfNr51Mask], a                         ; $568D
    xor a                                         ; $5690
    ld [de], a                                    ; $5691
    ret                                           ; $5692


    ; State 3: fading in; at 0 the state becomes 1.
jr_005_5693:
    ld a, [hl]                                    ; $5693
    and a                                         ; $5694
    jr z, jr_005_569a                             ; $5695

    dec a                                         ; $5697
    ld [hl], a                                    ; $5698
    ret                                           ; $5699


jr_005_569a:
    ld a, $01                                     ; $569A
    ld [de], a                                    ; $569C
    ret                                           ; $569D



; ================================================================================================================
; DjPerf_DrawTempo
; D.J. editor (mode $1F), the performance screen: Tempo digits to VRAM.
; -- cross-references, generated from the code --
; Called by: DjPerf_Input_Tbl54F7, Mode1F_State04_PerformanceSetup
; Calls: Vram_CopyFromBank
; Reads: wTempo
; ================================================================================================================
; C: tempo digits to VRAM
DjPerf_DrawTempo::
    ld a, [wTempo]                                ; $569E
    ld bc, $0000                                  ; $56A1

    ; Hundreds in B, tens in C, units in A.
jr_005_56a4:
    cp $64                                        ; $56A4
    jr c, jr_005_56ad                             ; $56A6

    sub $64                                       ; $56A8
    inc b                                         ; $56AA
    jr jr_005_56a4                                ; $56AB

jr_005_56ad:
    cp $0a                                        ; $56AD
    jr c, jr_005_56b6                             ; $56AF

    sub $0a                                       ; $56B1
    inc c                                         ; $56B3
    jr jr_005_56ad                                ; $56B4

jr_005_56b6:
    push bc                                       ; $56B6
    swap a                                        ; $56B7
    ld c, a                                       ; $56B9
    ld b, $00                                     ; $56BA
    ld hl, Gfx_1A_4D60_DjPerf_DrawTempo           ; $56BC
    add hl, bc                                    ; $56BF
    ld a, BANK(Gfx_1A_4D60_DjPerf_DrawTempo)      ; $56C0

    ; The three digit tiles: units at $8720, tens at $8710, hundreds at $8700.
    ld de, $8720                                  ; $56C2
    ld bc, $0010                                  ; $56C5
    call Vram_CopyFromBank                        ; $56C8
    pop bc                                        ; $56CB
    push bc                                       ; $56CC
    swap c                                        ; $56CD
    ld b, $00                                     ; $56CF
    ld hl, Gfx_1A_4D60_DjPerf_DrawTempo           ; $56D1
    add hl, bc                                    ; $56D4
    ld a, BANK(Gfx_1A_4D60_DjPerf_DrawTempo)      ; $56D5
    ld de, $8710                                  ; $56D7
    ld bc, $0010                                  ; $56DA
    call Vram_CopyFromBank                        ; $56DD
    pop bc                                        ; $56E0
    swap b                                        ; $56E1
    ld c, b                                       ; $56E3
    ld b, $00                                     ; $56E4
    ld hl, Gfx_1A_4D60_DjPerf_DrawTempo           ; $56E6
    add hl, bc                                    ; $56E9
    ld a, BANK(Gfx_1A_4D60_DjPerf_DrawTempo)      ; $56EA
    ld de, $8700                                  ; $56EC
    ld bc, $0010                                  ; $56EF
    call Vram_CopyFromBank                        ; $56F2
    ret                                           ; $56F5



; ================================================================================================================
; DjPerf_ToggleBlink
; For an indicator value A: 0-1 as they are; 2 and more blink (the flag at HL flipped each call, showing A or 4);
; DE = DjPerf_ToggleBlink_Tbl576B (Japanese ROM) + 3 x the shown value.
; -- cross-references, generated from the code --
; Called by: DjPerf_DrawChannel1State, DjPerf_DrawChannel2State, DjPerf_DrawChannel3State
; Reads: hScratchA
; Writes: hScratchA
; ================================================================================================================
; C: L3 pass: not reached by the 206 BGB replays; executed in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz)
DjPerf_ToggleBlink::
    ; 0 and 1: shown as they are.
    ldh [hScratchA], a                            ; $56F6
    cp $02                                        ; $56F8
    jr c, jr_005_5709                             ; $56FA

    ; A fade: one call in two shows 4 instead.
    ld a, [hl]                                    ; $56FC
    cpl                                           ; $56FD
    ld [hl], a                                    ; $56FE
    and $01                                       ; $56FF
    jr z, jr_005_5707                             ; $5701

    ldh a, [hScratchA]                            ; $5703
    jr jr_005_5709                                ; $5705

jr_005_5707:
    ld a, $04                                     ; $5707

    ; 3 tiles per value.
jr_005_5709:
    ld e, a                                       ; $5709
    sla a                                         ; $570A
    add e                                         ; $570C
    ld de, DjPerf_ToggleBlink_Tbl5715             ; $570D
    add e                                         ; $5710
    ld e, a                                       ; $5711
    ret nc                                        ; $5712

    inc d                                         ; $5713
    ret                                           ; $5714



; ================================================================================================================
; DjPerf_ToggleBlink_Tbl5715
; -- cross-references, generated from the code --
; Data: 15 bytes
; Shown on: mode $1F state $04 (D.J. - performance setup), mode $1F state $05 (D.J. - performance)
; Address taken by: DjPerf_ToggleBlink
; ================================================================================================================
; C: auto: 15 bytes, bytes; referenced by DjPerf_ToggleBlink. L3 pass: not reached by the 206 BGB replays; read in the
; organic runs of the core emulator (coverage/results/merged_state/cov.npz, first read in mode 1F)
DjPerf_ToggleBlink_Tbl5715::
    db $7a, $7c, $7c, $7e, $7a, $7b, $75, $76, $77, $7e, $78, $79, $7e, $7e, $7e


; ================================================================================================================
; DjPerf_Write3Bytes
; Writes the 3 bytes at DE to VRAM from HL (`Vram_WriteByteSafe`).
; -- cross-references, generated from the code --
; Called by: DjPerf_DrawChannel1State, DjPerf_DrawChannel2State, DjPerf_DrawChannel3State
; Calls: Vram_WriteByteSafe
; ================================================================================================================
; C: L3 pass: not reached by the 206 BGB replays; executed in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz)
DjPerf_Write3Bytes::
    ld a, [de]                                    ; $5724
    call Vram_WriteByteSafe                       ; $5725
    inc de                                        ; $5728
    inc hl                                        ; $5729
    ld a, [de]                                    ; $572A
    call Vram_WriteByteSafe                       ; $572B
    inc de                                        ; $572E
    inc hl                                        ; $572F
    ld a, [de]                                    ; $5730
    call Vram_WriteByteSafe                       ; $5731
    ret                                           ; $5734



; ================================================================================================================
; DjPerf_DrawChannel1State
; D.J. editor (mode $1F), the performance screen: Indicator tiles of SOUND I.
; -- cross-references, generated from the code --
; Called by: DjPerf_ChannelFade, DjPerf_Input, DjPerf_Input_Channel1Keys, Mode1F_State04_PerformanceSetup
; Calls: DjPerf_ToggleBlink, DjPerf_Write3Bytes, Vram_WriteByteSafe
; Reads: wPerfChannelState, wPerfPaused
; Writes: wPerfChannelBlink
; Takes the address of: wPerfChannelBlink
; ================================================================================================================
; C: indicator tiles of SOUND I
DjPerf_DrawChannel1State::
    ; The lamp: off or on.
    ld a, [wPerfChannelState]                     ; $5735
    and a                                         ; $5738
    jr nz, jr_005_573f                            ; $5739

    ld a, $c9                                     ; $573B
    jr jr_005_5741                                ; $573D

jr_005_573f:
    ld a, $ca                                     ; $573F

    ; No blinking while the tune is paused.
jr_005_5741:
    ld hl, $9ea9                                  ; $5741
    call Vram_WriteByteSafe                       ; $5744
    ld a, [wPerfPaused]                           ; $5747
    and a                                         ; $574A
    jr z, jr_005_5751                             ; $574B

    xor a                                         ; $574D
    ld [wPerfChannelBlink], a                     ; $574E

    ; The three tiles of the state.
jr_005_5751:
    ld a, [wPerfChannelState]                     ; $5751
    ld hl, wPerfChannelBlink                      ; $5754
    call DjPerf_ToggleBlink                       ; $5757
    ld hl, $9ee5                                  ; $575A
    call DjPerf_Write3Bytes                       ; $575D
    ret                                           ; $5760



; ================================================================================================================
; DjPerf_DrawChannel2State
; D.J. performance screen: the state of channel 2.
; -- cross-references, generated from the code --
; Called by: DjPerf_ChannelFade, DjPerf_Input, DjPerf_Input_Channel2Keys, Mode1F_State04_PerformanceSetup
; Calls: DjPerf_ToggleBlink, DjPerf_Write3Bytes, Vram_WriteByteSafe
; Reads: wPerfChannelState, wPerfPaused
; Writes: wPerfChannelBlink
; Takes the address of: wPerfChannelBlink
; ================================================================================================================
; C
DjPerf_DrawChannel2State::
    ; The lamp: off or on.
    ld a, [wPerfChannelState + $1]                ; $5761
    and a                                         ; $5764
    jr nz, jr_005_576b                            ; $5765

    ld a, $c9                                     ; $5767
    jr jr_005_576d                                ; $5769

jr_005_576b:
    ld a, $ca                                     ; $576B

    ; No blinking while the tune is paused.
jr_005_576d:
    ld hl, $9eaa                                  ; $576D
    call Vram_WriteByteSafe                       ; $5770
    ld a, [wPerfPaused]                           ; $5773
    and a                                         ; $5776
    jr z, jr_005_577d                             ; $5777

    xor a                                         ; $5779
    ld [wPerfChannelBlink + $1], a                ; $577A

    ; The three tiles of the state.
jr_005_577d:
    ld a, [wPerfChannelState + $1]                ; $577D
    ld hl, wPerfChannelBlink + $1                 ; $5780
    call DjPerf_ToggleBlink                       ; $5783
    ld hl, $9ee9                                  ; $5786
    call DjPerf_Write3Bytes                       ; $5789
    ret                                           ; $578C



; ================================================================================================================
; DjPerf_DrawChannel3State
; D.J. performance screen: the state of channel 3.
; -- cross-references, generated from the code --
; Called by: DjPerf_ChannelFade, DjPerf_Input, DjPerf_Input_Channel3Keys, Mode1F_State04_PerformanceSetup
; Calls: DjPerf_ToggleBlink, DjPerf_Write3Bytes, Vram_WriteByteSafe
; Reads: wPerfChannelState, wPerfPaused
; Writes: wPerfChannelBlink
; Takes the address of: wPerfChannelBlink
; ================================================================================================================
; C
DjPerf_DrawChannel3State::
    ; The lamp: off or on.
    ld a, [wPerfChannelState + $2]                ; $578D
    and a                                         ; $5790
    jr nz, jr_005_5797                            ; $5791

    ld a, $a9                                     ; $5793
    jr jr_005_5799                                ; $5795

jr_005_5797:
    ld a, $ba                                     ; $5797

    ; No blinking while the tune is paused.
jr_005_5799:
    ld hl, $9e8a                                  ; $5799
    call Vram_WriteByteSafe                       ; $579C
    ld a, [wPerfPaused]                           ; $579F
    and a                                         ; $57A2
    jr z, jr_005_57a9                             ; $57A3

    xor a                                         ; $57A5
    ld [wPerfChannelBlink + $2], a                ; $57A6

    ; The three tiles of the state.
jr_005_57a9:
    ld a, [wPerfChannelState + $2]                ; $57A9
    ld hl, wPerfChannelBlink + $2                 ; $57AC
    call DjPerf_ToggleBlink                       ; $57AF
    ld hl, $9eed                                  ; $57B2
    call DjPerf_Write3Bytes                       ; $57B5
    ret                                           ; $57B8



; ================================================================================================================
; DjPerf_DrawLevelDigit
; D.J. performance screen: the level digit.
; -- cross-references, generated from the code --
; Called by: DjPerf_Input_LevelKeys, Mode1F_State04_PerformanceSetup
; Calls: Vram_CopyFromBank
; Reads: wPerfLevel
; ================================================================================================================
; C
DjPerf_DrawLevelDigit::
    ld a, [wPerfLevel]                            ; $57B9
    inc a                                         ; $57BC
    swap a                                        ; $57BD
    ld c, a                                       ; $57BF
    ld b, $00                                     ; $57C0
    ld hl, Gfx_1A_4D60_DjPerf_DrawTempo           ; $57C2
    add hl, bc                                    ; $57C5
    ld a, BANK(Gfx_1A_4D60_DjPerf_DrawTempo)      ; $57C6
    ld de, $8730                                  ; $57C8
    ld bc, $0010                                  ; $57CB
    call Vram_CopyFromBank                        ; $57CE
    ret                                           ; $57D1



; ================================================================================================================
; DjPerf_NR51MaskAll
; D.J. editor (mode $1F), the performance screen: NR51 mask = $11.
; -- cross-references, generated from the code --
; Called by: DjPerf_Input, Mode1F_State05_Performance
; Writes: wPerfNr51Mask
; ================================================================================================================
; C: NR51 mask = $11
DjPerf_NR51MaskAll::
    ld a, $11                                     ; $57D2
    ld [wPerfNr51Mask], a                         ; $57D4
    ret                                           ; $57D7



; ================================================================================================================
; DjPerf_NR51MaskFromChannels
; D.J. performance screen: the NR51 panning mask from the channels switched on.
; -- cross-references, generated from the code --
; Called by: DjPerf_Input, Mode1F_State07_QuitPanel
; Reads: wPerfChannelState
; Writes: wPerfNr51Mask
; ================================================================================================================
; C
DjPerf_NR51MaskFromChannels::
    ; Both outputs of channel 1 stay on: it is not one of the tune's three.
    ld b, $11                                     ; $57D8
    ld a, [wPerfChannelState]                     ; $57DA
    and a                                         ; $57DD
    jr z, jr_005_57e4                             ; $57DE

    ; SOUND I is channel 2,
    set 5, b                                      ; $57E0
    set 1, b                                      ; $57E2

jr_005_57e4:
    ld a, [wPerfChannelState + $1]                ; $57E4
    and a                                         ; $57E7
    jr z, jr_005_57ee                             ; $57E8

    ; SOUND II channel 3,
    set 6, b                                      ; $57EA
    set 2, b                                      ; $57EC

jr_005_57ee:
    ld a, [wPerfChannelState + $2]                ; $57EE
    and a                                         ; $57F1
    jr z, jr_005_57f8                             ; $57F2

    ; NOISE channel 4.
    set 7, b                                      ; $57F4
    set 3, b                                      ; $57F6

jr_005_57f8:
    ld a, b                                       ; $57F8
    ld [wPerfNr51Mask], a                         ; $57F9
    ret                                           ; $57FC



; ================================================================================================================
; DjPanel_SlideIn
; D.J. editor (mode $1F), the save / quit panels: Sound $12 and window slide.
; -- cross-references, generated from the code --
; Called by: Mode1F_State06_SavePanel, Mode1F_State07_QuitPanel
; Calls: DjPanel_HideSpritesUnderWindow
; Reads: hWyShadow
; Writes: hWyShadow
; ================================================================================================================
; C: sound $12 and window slide
DjPanel_SlideIn::
    ; 36 steps from the table, one a frame.
    play_sfx1 SFX1_PANEL_OPEN                     ; $57FD
    ld hl, Slide_WyDeltaTbl                       ; $5804
    ld b, $24                                     ; $5807

    ; One step added to the window's Y; the sprites are cut at its top line.
jr_005_5809:
    push bc                                       ; $5809
    push hl                                       ; $580A
    ldh a, [hWyShadow]                            ; $580B
    add [hl]                                      ; $580D
    ldh [hWyShadow], a                            ; $580E
    call DjPanel_HideSpritesUnderWindow           ; $5810
    rst Rst08_WaitVBlank                          ; $5813
    pop hl                                        ; $5814
    pop bc                                        ; $5815
    inc hl                                        ; $5816
    dec b                                         ; $5817
    jr nz, jr_005_5809                            ; $5818

    ret                                           ; $581A



; ================================================================================================================
; DjPanel_SlideOut
; D.J. editor (mode $1F), the save / quit panels: Sound $13 and window slide back.
; -- cross-references, generated from the code --
; Called by: Mode1F_State05_Performance, Mode1F_State06_SavePanel
; Calls: DjPanel_HideSpritesUnderWindow
; Reads: hWyShadow
; Writes: hWyShadow
; ================================================================================================================
; C: sound $13 and window slide back
DjPanel_SlideOut::
    ; 36 steps from the table, one a frame.
    play_sfx1 SFX1_PANEL_CLOSE                    ; $581B
    ld hl, Slide_WyDeltaTbl                       ; $5822
    ld b, $24                                     ; $5825

    ; One step taken from the window's Y; the sprites are cut at its top line.
jr_005_5827:
    push bc                                       ; $5827
    push hl                                       ; $5828
    ldh a, [hWyShadow]                            ; $5829
    sub [hl]                                      ; $582B
    ldh [hWyShadow], a                            ; $582C
    call DjPanel_HideSpritesUnderWindow           ; $582E
    rst Rst08_WaitVBlank                          ; $5831
    pop hl                                        ; $5832
    pop bc                                        ; $5833
    inc hl                                        ; $5834
    dec b                                         ; $5835
    jr nz, jr_005_5827                            ; $5836

    ret                                           ; $5838



; ================================================================================================================
; DjPanel_HideSpritesUnderWindow
; With the window on screen (WY - 1 below $90): waits for that line and its HBlank, then turns the sprites off
; (LCDC bit 1), so no sprite shows over the panel; the frame's start turns them on again. (I)
; -- cross-references, generated from the code --
; Called by: DjPanel_SlideIn, DjPanel_SlideOut, Mode1F_State05_Performance, Mode1F_State06_SavePanel
; ================================================================================================================
; C: waits for LY to pass the window line. L3 pass: not reached by the 206 BGB replays; executed in the organic runs
; of the core emulator (coverage/results/merged_state/cov.npz)
DjPanel_HideSpritesUnderWindow::
    ; No window on the screen.
    ldh a, [rWY]                                  ; $5839
    dec a                                         ; $583B
    cp $90                                        ; $583C
    ret nc                                        ; $583E

    ld c, a                                       ; $583F

    ; The line above the window.
jr_005_5840:
    ldh a, [rLY]                                  ; $5840
    cp c                                          ; $5842
    jr nz, jr_005_5840                            ; $5843

    ld a, $03                                     ; $5845
    ld hl, $ff41                                  ; $5847

    ; Its HBlank.
jr_005_584a:
    ld a, [hl]                                    ; $584A
    and $03                                       ; $584B
    jr nz, jr_005_584a                            ; $584D

    ; Sprites off for the rest of the frame.
    ldh a, [rLCDC]                                ; $584F
    res 1, a                                      ; $5851
    ldh [rLCDC], a                                ; $5853
    ret                                           ; $5855



; ================================================================================================================
; DjEd_DivMod10
; D.J. editor (mode $1F): C = A / 10; A = A mod 10.
; -- cross-references, generated from the code --
; Called by: DjEd_DrawLoopDigitsAndPrint, DjEd_DrawModDepthDigits, DjEd_DrawModSpeedDigits, DjEd_DrawVolumeDigits
; ================================================================================================================
; C: C = A / 10; A = A mod 10
DjEd_DivMod10::
    ld c, $00                                     ; $5856

jr_005_5858:
    cp $0a                                        ; $5858
    ret c                                         ; $585A

    sub $0a                                       ; $585B
    inc c                                         ; $585D
    jr jr_005_5858                                ; $585E


; ================================================================================================================
; DjEd_DrawVolumeDigits
; D.J. editor: the volume digits.
; -- cross-references, generated from the code --
; Called by: DjNs_DrawAllValues, DjS1_DrawAllValues
; Calls: DjEd_DivMod10, Oam_AddMeta_B01_5D2B
; ================================================================================================================
; C
DjEd_DrawVolumeDigits::
    ; The tens, only when there are any (15 at most: always the figure 1).
    call DjEd_DivMod10                            ; $5860
    push af                                       ; $5863
    ld a, c                                       ; $5864
    and a                                         ; $5865
    jr z, jr_005_5870                             ; $5866

    ld bc, $2b30                                  ; $5868
    ld a, $80                                     ; $586B
    call Oam_AddMeta_B01_5D2B                     ; $586D

    ; The units.
jr_005_5870:
    pop af                                        ; $5870
    ld bc, $3130                                  ; $5871
    add $7f                                       ; $5874
    call Oam_AddMeta_B01_5D2B                     ; $5876
    ret                                           ; $5879



; ================================================================================================================
; DjEd_DrawEnvPeriodDigit
; D.J. editor: the envelope period digit.
; -- cross-references, generated from the code --
; Called by: DjNs_DrawAllValues, DjS1_DrawAllValues
; Calls: Oam_AddMeta_B01_5D2B
; ================================================================================================================
; C
DjEd_DrawEnvPeriodDigit::
    ld bc, $4030                                  ; $587A
    and a                                         ; $587D
    jr nz, jr_005_5882                            ; $587E

    ld a, $0a                                     ; $5880

jr_005_5882:
    add $7f                                       ; $5882
    call Oam_AddMeta_B01_5D2B                     ; $5884
    ret                                           ; $5887



; ================================================================================================================
; DjEd_DrawLengthDigit
; D.J. editor: the length digit.
; -- cross-references, generated from the code --
; Called by: DjNs_DrawAllValues, DjS1_DrawAllValues
; Calls: Oam_AddMeta_B01_5D2B
; ================================================================================================================
; C
DjEd_DrawLengthDigit::
    ; BC is a position (Y $2E, X $58), not the address of the routine it equals. 0 is shown as an empty place.
    push af                                       ; $5888
    ld bc, $582e                                  ; $5889
    and a                                         ; $588C
    jr nz, jr_005_5891                            ; $588D

    ld a, $0a                                     ; $588F

    ; The figure, then the mark on the scale, one pixel higher per unit.
jr_005_5891:
    add $7f                                       ; $5891
    call Oam_AddMeta_B01_5D2B                     ; $5893
    pop af                                        ; $5896
    cpl                                           ; $5897
    add $2f                                       ; $5898
    ld c, a                                       ; $589A
    ld b, $51                                     ; $589B
    ld a, $73                                     ; $589D
    call Oam_AddMeta_B01_5D2B                     ; $589F
    ret                                           ; $58A2



; ================================================================================================================
; DjEd_DrawModDepthDigits
; D.J. editor: the modulation depth digits.
; -- cross-references, generated from the code --
; Called by: DjS1_DrawAllValues, DjS1_DrawModAndLoop, DjS2_RedrawWaveGraphStep
; Calls: DjEd_DivMod10, Oam_AddMeta_B01_5D2B
; ================================================================================================================
; C
DjEd_DrawModDepthDigits::
    ; The tens, only when there are any.
    call DjEd_DivMod10                            ; $58A3
    push af                                       ; $58A6
    ld a, c                                       ; $58A7
    and a                                         ; $58A8
    jr z, jr_005_58b3                             ; $58A9

    ld bc, $6930                                  ; $58AB
    add $7f                                       ; $58AE
    call Oam_AddMeta_B01_5D2B                     ; $58B0

    ; The units.
jr_005_58b3:
    pop af                                        ; $58B3
    ld bc, $6f30                                  ; $58B4
    add $7f                                       ; $58B7
    call Oam_AddMeta_B01_5D2B                     ; $58B9
    ret                                           ; $58BC



; ================================================================================================================
; DjEd_DrawModSpeedDigits
; D.J. editor: the modulation speed digits.
; -- cross-references, generated from the code --
; Called by: DjS1_DrawAllValues, DjS1_DrawModAndLoop, DjS2_RedrawWaveGraphStep
; Calls: DjEd_DivMod10, Oam_AddMeta_B01_5D2B
; ================================================================================================================
; C
DjEd_DrawModSpeedDigits::
    ; The tens, only when there are any.
    call DjEd_DivMod10                            ; $58BD
    push af                                       ; $58C0
    ld a, c                                       ; $58C1
    and a                                         ; $58C2
    jr z, jr_005_58cd                             ; $58C3

    ld bc, $7b30                                  ; $58C5
    add $7f                                       ; $58C8
    call Oam_AddMeta_B01_5D2B                     ; $58CA

    ; The units.
jr_005_58cd:
    pop af                                        ; $58CD
    ld bc, $8130                                  ; $58CE
    add $7f                                       ; $58D1
    call Oam_AddMeta_B01_5D2B                     ; $58D3
    ret                                           ; $58D6



; ================================================================================================================
; DjEd_DrawLoopDigitsAndPrint
; D.J. editor (mode $1F): Loop digits; during print also the printer loop (A / rows).
; -- cross-references, generated from the code --
; Called by: DjNs_DrawAllValues, DjS1_DrawAllValues, DjS1_DrawModAndLoop, DjS2_DrawAllValues,
;     DjS2_RedrawWaveGraphStep
; Calls: DjEd_DivMod10, Oam_AddMeta_B01_5D2B
; ================================================================================================================
; C: loop digits; during print also the printer loop (A / rows)
DjEd_DrawLoopDigitsAndPrint::
    ; The tens (always 1), only when there are any.
    push af                                       ; $58D7
    call DjEd_DivMod10                            ; $58D8
    push af                                       ; $58DB
    ld a, c                                       ; $58DC
    and a                                         ; $58DD
    jr z, jr_005_58e8                             ; $58DE

    ld bc, $084a                                  ; $58E0
    ld a, $80                                     ; $58E3
    call Oam_AddMeta_B01_5D2B                     ; $58E5

    ; The units.
jr_005_58e8:
    pop af                                        ; $58E8
    ld bc, $0e4a                                  ; $58E9
    add $7f                                       ; $58EC
    call Oam_AddMeta_B01_5D2B                     ; $58EE

    ; The mark at the end of the loop, 8 pixels per step.
    pop af                                        ; $58F1
    sla a                                         ; $58F2
    sla a                                         ; $58F4
    sla a                                         ; $58F6
    add $18                                       ; $58F8
    ld b, a                                       ; $58FA
    ld c, $44                                     ; $58FB
    ld a, $7e                                     ; $58FD
    call Oam_AddMeta_B01_5D2B                     ; $58FF
    ret                                           ; $5902



; ================================================================================================================
; DjPrint_Job
; Prints the score sheet of the music editor (TRIPY-H): A while Start is held in the editor. Starts the serial
; printer handler, INITIALIZE, then the sheet in bands built row by row from a 39-entry table, the PRINT commands,
; and the end. Docs §16.
; -- cross-references, generated from the code --
; Jumped to from: Mode1F_State09_PageSound1
; Calls: DjPrint_BeginSerial, DjPrint_EndSerial, DjPrint_RowDispatch, DjPrint_SendBand, DjPrint_SendInitWait,
;     DjPrint_SendPrint, DjPrint_WaitDone, Prn_EngineStop
; Reads: hKeysNewSticky, wPerfPrintRow
; Writes: hKeysNewSticky, wPerfPrintRow
; Takes the address of: wPerfPrintBandFlags
; ================================================================================================================
; C: the TRIPY-H score print job (reached by A on Start-held in the editor, 05:4768): DjPrint_BeginSerial, INIT, bands
; of 9 rows (DjPrint_RowDispatch, DjPrint_SendBand), PRINT, wait, repeated until row $27 or B; ends with
; DjPrint_EndSerial (branch target; code read)
DjPrint_Job::
    xor a                                         ; $5903
    ldh [rNR51], a                                ; $5904

    ; Sound off (NR51 0), the printer's serial handler; from row 0.
    call DjPrint_BeginSerial                      ; $5906
    xor a                                         ; $5909
    ld [wPerfPrintRow], a                         ; $590A
    ld hl, wPerfPrintBandFlags                    ; $590D
    set 0, [hl]                                   ; $5910

    ; Each page: INITIALIZE, then 9 bands (fewer at the end of the 39 rows), each built and sent.
jr_005_5912:
    call DjPrint_SendInitWait                     ; $5912
    jr c, jr_005_5969                             ; $5915

    ld b, $09                                     ; $5917
    ld a, [wPerfPrintRow]                         ; $5919
    cpl                                           ; $591C
    add $28                                       ; $591D
    cp $09                                        ; $591F
    jr nc, jr_005_5924                            ; $5921

    ld b, a                                       ; $5923

jr_005_5924:
    push bc                                       ; $5924
    call DjPrint_RowDispatch                      ; $5925
    pop bc                                        ; $5928
    push bc                                       ; $5929
    ld a, b                                       ; $592A
    cp $01                                        ; $592B
    jr nz, jr_005_5933                            ; $592D

    ld a, $01                                     ; $592F
    jr jr_005_5934                                ; $5931

jr_005_5933:
    xor a                                         ; $5933

jr_005_5934:
    call DjPrint_SendBand                         ; $5934
    pop bc                                        ; $5937
    jr c, jr_005_5969                             ; $5938

    dec b                                         ; $593A
    jr nz, jr_005_5924                            ; $593B

    ld a, [wPerfPrintRow]                         ; $593D
    cp $27                                        ; $5940
    jr nz, jr_005_5949                            ; $5942

    ld hl, wPerfPrintBandFlags                    ; $5944
    set 1, [hl]                                   ; $5947

    ; PRINT (the last page with the end flag), wait until printed, the engine stopped.
jr_005_5949:
    call DjPrint_SendPrint                        ; $5949
    jr c, jr_005_5969                             ; $594C

    call DjPrint_WaitDone                         ; $594E
    push af                                       ; $5951
    call Prn_EngineStop                           ; $5952
    pop af                                        ; $5955
    jr c, jr_005_5969                             ; $5956

    ld a, [wPerfPrintRow]                         ; $5958
    cp $27                                        ; $595B
    jr z, jr_005_5969                             ; $595D

    ; Another page unless all 39 rows are done or B was pressed; any failure ends the job.
    ldh a, [hKeysNewSticky]                       ; $595F
    ld b, a                                       ; $5961
    xor a                                         ; $5962
    ldh [hKeysNewSticky], a                       ; $5963
    bit 1, b                                      ; $5965
    jr z, jr_005_5912                             ; $5967

jr_005_5969:
    call Prn_EngineStop                           ; $5969
    call DjPrint_EndSerial                        ; $596C
    ret                                           ; $596F



; ================================================================================================================
; DjPrint_BeginSerial
; Enables the printer handler of the serial interrupt and the status poll.
; -- cross-references, generated from the code --
; Called by: DjPrint_Job
; Writes: hSerialHandlerIndex, wPrnPollEnable
; ================================================================================================================
; C: enables the serial IRQ and the printer poll
DjPrint_BeginSerial::
    ld hl, rIE                                    ; $5970
    set 3, [hl]                                   ; $5973
    ld a, $00                                     ; $5975
    ldh [hSerialHandlerIndex], a                  ; $5977
    ld a, $01                                     ; $5979
    ld [wPrnPollEnable], a                        ; $597B
    ret                                           ; $597E



; ================================================================================================================
; DjPrint_SendInitWait
; Sends INITIALIZE until the engine no longer answers $F0 (busy).
; -- cross-references, generated from the code --
; Called by: DjPrint_Job
; Calls: Prn_SendInit
; Reads: wPrnDevId
; ================================================================================================================
; C: Prn_SendInit until the answer is not $F0; C: the routine is executed in this build's coverage run and at most a
; quarter of its Japanese instructions are unpaired
DjPrint_SendInitWait::
    ; Busy: once more in the next frame.
    call Prn_SendInit                             ; $597F
    cp $f0                                        ; $5982
    jr nz, jr_005_5989                            ; $5984

    rst Rst08_WaitVBlank                          ; $5986
    jr DjPrint_SendInitWait                       ; $5987

    ; No printer, or not a printer: carry.
jr_005_5989:
    cp $ff                                        ; $5989
    jr z, jr_005_5996                             ; $598B

    ld a, [wPrnDevId]                             ; $598D
    cp $81                                        ; $5990
    jr nz, jr_005_5996                            ; $5992

    and a                                         ; $5994
    ret                                           ; $5995


jr_005_5996:
    scf                                           ; $5996
    ret                                           ; $5997



; ================================================================================================================
; DjPrint_SendBand
; Sends one band of the score sheet as DATA packets.
; -- cross-references, generated from the code --
; Called by: DjPrint_Job
; Calls: Prn_SendData
; Reads: hScratchA
; Writes: hScratchA, wPrnLastChunk
; Takes the address of: wBandBuffer
; ================================================================================================================
; C: one band of 40 rows
DjPrint_SendBand::
    ldh [hScratchA], a                            ; $5998

    ; One try per frame until the packet has gone.
jr_005_599a:
    rst Rst08_WaitVBlank                          ; $599A
    ldh a, [hScratchA]                            ; $599B
    ld [wPrnLastChunk], a                         ; $599D
    ld hl, wBandBuffer                            ; $59A0
    ld a, $01                                     ; $59A3
    call Prn_SendData                             ; $59A5
    cp $f0                                        ; $59A8
    jr z, jr_005_599a                             ; $59AA

    cp $ff                                        ; $59AC
    jr z, jr_005_59b2                             ; $59AE

    ; Sent: no carry.
    and a                                         ; $59B0
    ret                                           ; $59B1


    ; Printer error: carry.
jr_005_59b2:
    scf                                           ; $59B2
    ret                                           ; $59B3



; ================================================================================================================
; DjPrint_SendPrint
; Sends PRINT with the margins of the band.
; -- cross-references, generated from the code --
; Called by: DjPrint_Job
; Calls: Prn_SendPrint
; Writes: wPrnMargin, wPrnPalette, wPrnSheets
; Takes the address of: wPerfPrintBandFlags
; ================================================================================================================
; C: print command with the margins of the band
DjPrint_SendPrint::
    ; First band: a feed of 3 before it.
    ld a, $01                                     ; $59B4
    ld [wPrnSheets], a                            ; $59B6
    xor a                                         ; $59B9
    ld hl, wPerfPrintBandFlags                    ; $59BA
    bit 0, [hl]                                   ; $59BD
    jr z, jr_005_59c5                             ; $59BF

    or $30                                        ; $59C1
    res 0, [hl]                                   ; $59C3

    ; Last band: a feed of 3 after it. Both flags are used once.
jr_005_59c5:
    bit 1, [hl]                                   ; $59C5
    jr z, jr_005_59cd                             ; $59C7

    or $03                                        ; $59C9
    res 1, [hl]                                   ; $59CB

jr_005_59cd:
    ld [wPrnMargin], a                            ; $59CD
    ld a, $e4                                     ; $59D0
    ld [wPrnPalette], a                           ; $59D2

    ; One try per frame. A retry finds the flags already cleared.
    call Prn_SendPrint                            ; $59D5
    cp $f0                                        ; $59D8
    jr nz, jr_005_59df                            ; $59DA

    rst Rst08_WaitVBlank                          ; $59DC
    jr DjPrint_SendPrint                          ; $59DD

jr_005_59df:
    cp $ff                                        ; $59DF
    jr z, jr_005_59e5                             ; $59E1

    ; Accepted: no carry.
    and a                                         ; $59E3
    ret                                           ; $59E4


    ; Printer error: carry.
jr_005_59e5:
    scf                                           ; $59E5
    ret                                           ; $59E6



; ================================================================================================================
; DjPrint_WaitDone
; Waits for the printer's status to show the page done.
; -- cross-references, generated from the code --
; Called by: DjPrint_Job
; Calls: Wait_Frames
; Reads: wPrnStatus
; ================================================================================================================
; C: waits for the printer status
DjPrint_WaitDone::
    ld bc, $000c                                  ; $59E7
    call Wait_Frames                              ; $59EA

jr_005_59ed:
    rst Rst08_WaitVBlank                          ; $59ED
    ld a, [wPrnStatus]                            ; $59EE
    cp $ff                                        ; $59F1
    jr z, jr_005_59fb                             ; $59F3

    bit 1, a                                      ; $59F5
    jr nz, jr_005_59ed                            ; $59F7

    and a                                         ; $59F9
    ret                                           ; $59FA


jr_005_59fb:
    scf                                           ; $59FB
    ret                                           ; $59FC



; ================================================================================================================
; DjPrint_EndSerial
; Ends the print: the status poll off.
; -- cross-references, generated from the code --
; Called by: DjPrint_Job
; Writes: wPrnPollEnable
; ================================================================================================================
; C
DjPrint_EndSerial::
    ld hl, rIE                                    ; $59FD
    res 3, [hl]                                   ; $5A00
    xor a                                         ; $5A02
    ld [wPrnPollEnable], a                        ; $5A03
    ret                                           ; $5A06



; ================================================================================================================
; DjPrint_RowDispatch
; Builds the next printed row: jumps through the 39-entry row table at 05:5A1B by `wPerfPrintRow`.
; -- cross-references, generated from the code --
; Called by: DjPrint_Job
; Reads: wPerfPrintRow
; Writes: wPerfPrintRow
; ================================================================================================================
; C: jumps through the 39-entry row table at 5A1B
DjPrint_RowDispatch::
    ld a, [wPerfPrintRow]                         ; $5A07
    ld c, a                                       ; $5A0A
    inc a                                         ; $5A0B
    ld [wPerfPrintRow], a                         ; $5A0C
    sla c                                         ; $5A0F
    ld b, $00                                     ; $5A11
    ld hl, DjPrint_RowTbl                         ; $5A13
    add hl, bc                                    ; $5A16
    ld a, [hl+]                                   ; $5A17
    ld h, [hl]                                    ; $5A18
    ld l, a                                       ; $5A19
    jp hl                                         ; $5A1A



; ================================================================================================================
; DjPrint_RowTbl
; -- cross-references, generated from the code --
; Data: 78 bytes
; Shown on: mode $1F state $09 (D.J. - page sound1)
; Address taken by: DjPrint_RowDispatch
; ================================================================================================================
; C: 39 code pointers: one per printed line; C: the Japanese bytes with relocated pointers only (every differing byte
; is in a word that maps through the byte map)
DjPrint_RowTbl::
    dw DjPrintRow_Text0
    dw DjPrintRow_Text1
    dw DjPrintRow_Text2
    dw DjPrintRow_Text1
    dw DjPrintRow_Text0
    dw DjPrintRow_Tempo
    dw DjPrintRow_Text3
    dw DjPrintRow_Text7
    dw DjPrintRow_S1Notes0
    dw DjPrintRow_S1Notes1
    dw DjPrintRow_S1Notes2
    dw DjPrintRow_S1Notes3
    dw DjPrintRow_S1Duty
    dw DjPrintRow_S1Envelope
    dw DjPrintRow_S1Modulation
    dw DjPrintRow_S1Loop
    dw DjPrintRow_Text4
    dw DjPrintRow_Text7
    dw DjPrintRow_S2Notes0
    dw DjPrintRow_S2Notes1
    dw DjPrintRow_S2Notes2
    dw DjPrintRow_S2Notes3
    dw DjPrintRow_S2WaveTitle
    dw DjPrintRow_S2WaveGraph0
    dw DjPrintRow_S2WaveGraph1
    dw DjPrintRow_S2WaveGraph2
    dw DjPrintRow_S2WaveGraph3
    dw DjPrintRow_S2WavePattern
    dw DjPrintRow_S2Modulation
    dw DjPrintRow_S2Loop
    dw DjPrintRow_Text5
    dw DjPrintRow_Text7
    dw DjPrintRow_NsNotes0
    dw DjPrintRow_NsNotes1
    dw DjPrintRow_NsNotes2
    dw DjPrintRow_NsNotes3
    dw DjPrintRow_NsEnvelope
    dw DjPrintRow_NsLoop
    dw DjPrintRow_Text6


; ================================================================================================================
; DjPrintRow_Text0
; Score-sheet row builder: a fixed text line (rows 0 and 4).
; -- cross-references, generated from the code --
; Listed in: DjPrint_RowTbl
; ================================================================================================================
; C: fixed text line of the score sheet (rows 0 / 4). L3 pass: executed in BGB in the scenarios dj_print 1F:09,
; err_dj_dataFF 1F:09 (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
DjPrintRow_Text0::
    ld hl, DjPrintRow_Text0_Tbl5A6F               ; $5A69
    jp DjPrint_RenderTextRow                      ; $5A6C



; ================================================================================================================
; DjPrintRow_Text0_Tbl5A6F
; -- cross-references, generated from the code --
; Data: 20 bytes
; Address taken by: DjPrintRow_Text0
; ================================================================================================================
; C: row table of DjPrintRow_Text0 (ld hl,5A6F; jp 60A2): 20 x $8B (blank row); was typed as padding
DjPrintRow_Text0_Tbl5A6F::
    db $8b, $8b, $8b, $8b, $8b, $8b, $8b, $8b, $8b, $8b, $8b, $8b, $8b, $8b, $8b, $8b, $8b, $8b, $8b, $8b


; ================================================================================================================
; DjPrintRow_Text1
; Score-sheet row builder: a fixed text line (rows 1 and 3).
; -- cross-references, generated from the code --
; Listed in: DjPrint_RowTbl
; ================================================================================================================
; C: fixed text line (rows 1 / 3). L3 pass: executed in BGB in the scenarios dj_print 1F:09
; (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
DjPrintRow_Text1::
    ld hl, DjPrintRow_Text1_Tbl5A89               ; $5A83
    jp DjPrint_RenderTextRow                      ; $5A86



; ================================================================================================================
; DjPrintRow_Text1_Tbl5A89
; -- cross-references, generated from the code --
; Data: 20 bytes
; Address taken by: DjPrintRow_Text1
; ================================================================================================================
; C: row table of DjPrintRow_Text1: $8B, 18 x $9F, $8B (20 tile codes); the 1 + 18 + 1 byte split was a typing
; artefact
DjPrintRow_Text1_Tbl5A89::
    db $8b, $9f, $9f, $9f, $9f, $9f, $9f, $9f, $9f, $9f, $9f, $9f, $9f, $9f, $9f, $9f, $9f, $9f, $9f, $8b


; ================================================================================================================
; DjPrintRow_Text2
; Score-sheet row builder: a fixed text line (row 2).
; -- cross-references, generated from the code --
; Listed in: DjPrint_RowTbl
; ================================================================================================================
; C: fixed text line (row 2). L3 pass: executed in BGB in the scenarios dj_print 1F:09
; (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
DjPrintRow_Text2::
    ld hl, DjPrintRow_Text2_Tbl5AA3               ; $5A9D
    jp DjPrint_RenderTextRow                      ; $5AA0



; ================================================================================================================
; DjPrintRow_Text2_Tbl5AA3
; -- cross-references, generated from the code --
; Data: 20 bytes
; Address taken by: DjPrintRow_Text2
; ================================================================================================================
; C: auto: 20 bytes, bytes; referenced by DjPrintRow_Text2. L3 pass: read in BGB in the scenarios dj_print 1F:09
; (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv); L3 owner: named after its reader DjPrintRow_Text2, which reads
; it here
DjPrintRow_Text2_Tbl5AA3::
    db $8b, $9f, $9f, $9f, $9f, $9f, $83, $81, $68, $6f, $6f, $88, $4d, $67, $9f, $9f
    db $9f, $9f, $9f, $8b


; ================================================================================================================
; DjPrintRow_Text3
; Score-sheet row builder: a fixed text line (row 6).
; -- cross-references, generated from the code --
; Listed in: DjPrint_RowTbl
; ================================================================================================================
; C: fixed text line (row 6). L3 pass: executed in BGB in the scenarios dj_print 1F:09
; (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
DjPrintRow_Text3::
    ld hl, DjPrintRow_Text3_Tbl5ABD               ; $5AB7
    jp DjPrint_RenderTextRow                      ; $5ABA



; ================================================================================================================
; DjPrintRow_Text3_Tbl5ABD
; -- cross-references, generated from the code --
; Data: 20 bytes
; Address taken by: DjPrintRow_Text3
; ================================================================================================================
; C: auto: 20 bytes, bytes; referenced by DjPrintRow_Text3. L3 pass: read in BGB in the scenarios dj_print 1F:09
; (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
DjPrintRow_Text3_Tbl5ABD::
    db $4d, $4d, $4d, $4d, $4d, $4d, $4d, $00, $01, $02, $03, $04, $07, $4d, $4d, $4d
    db $4d, $4d, $4d, $4d


; ================================================================================================================
; DjPrintRow_Text4
; Score-sheet row builder: a fixed text line (row 16).
; -- cross-references, generated from the code --
; Listed in: DjPrint_RowTbl
; ================================================================================================================
; C: fixed text line (row 16). L3 pass: executed in BGB in the scenarios dj_print 1F:09
; (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
DjPrintRow_Text4::
    ld hl, DjPrintRow_Text4_Tbl5AD7               ; $5AD1
    jp DjPrint_RenderTextRow                      ; $5AD4



; ================================================================================================================
; DjPrintRow_Text4_Tbl5AD7
; -- cross-references, generated from the code --
; Data: 20 bytes
; Address taken by: DjPrintRow_Text4
; ================================================================================================================
; C: auto: 20 bytes, bytes; referenced by DjPrintRow_Text4. L3 pass: read in BGB in the scenarios dj_print 1F:09
; (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
DjPrintRow_Text4_Tbl5AD7::
    db $4d, $4d, $4d, $4d, $4d, $4d, $4d, $00, $01, $02, $03, $04, $08, $4d, $4d, $4d
    db $4d, $4d, $4d, $4d


; ================================================================================================================
; DjPrintRow_Text5
; Score-sheet row builder: a fixed text line (row 30).
; -- cross-references, generated from the code --
; Listed in: DjPrint_RowTbl
; ================================================================================================================
; C: fixed text line (row 30). L3 pass: executed in BGB in the scenarios dj_print 1F:09
; (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
DjPrintRow_Text5::
    ld hl, DjPrintRow_Text5_Tbl5AF1               ; $5AEB
    jp DjPrint_RenderTextRow                      ; $5AEE



; ================================================================================================================
; DjPrintRow_Text5_Tbl5AF1
; -- cross-references, generated from the code --
; Data: 20 bytes
; Address taken by: DjPrintRow_Text5
; ================================================================================================================
; C: auto: 20 bytes, bytes; referenced by DjPrintRow_Text5. L3 pass: read in BGB in the scenarios dj_print 1F:09
; (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
DjPrintRow_Text5_Tbl5AF1::
    db $4d, $4d, $4d, $4d, $4d, $4d, $4d, $03, $01, $05, $00, $06, $4d, $4d, $4d, $4d
    db $4d, $4d, $4d, $4d


; ================================================================================================================
; DjPrintRow_Text6
; Score-sheet row builder: a fixed text line (row 38).
; -- cross-references, generated from the code --
; Listed in: DjPrint_RowTbl
; ================================================================================================================
; C: fixed text line (row 38). L3 pass: executed in BGB in the scenarios dj_print 1F:09
; (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
DjPrintRow_Text6::
    ld hl, DjPrintRow_Text6_Tbl5B0B               ; $5B05
    jp DjPrint_RenderTextRow                      ; $5B08



; ================================================================================================================
; DjPrintRow_Text6_Tbl5B0B
; -- cross-references, generated from the code --
; Data: 20 bytes
; Address taken by: DjPrintRow_Text6
; ================================================================================================================
; C: row table of DjPrintRow_Text6 (ld hl,5B0B; jp 60A2): 20 x $4D; was typed as padding
DjPrintRow_Text6_Tbl5B0B::
    db $4d, $4d, $4d, $4d, $4d, $4d, $4d, $4d, $4d, $4d, $4d, $4d, $4d, $4d, $4d, $4d, $4d, $4d, $4d, $4d


; ================================================================================================================
; DjPrintRow_Text7
; Score-sheet row builder: a fixed text line (rows 7, 17, 31).
; -- cross-references, generated from the code --
; Listed in: DjPrint_RowTbl
; ================================================================================================================
; C: fixed text line (rows 7 / 17 / 31). L3 pass: executed in BGB in the scenarios dj_print 1F:09
; (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
DjPrintRow_Text7::
    ld hl, DjPrintRow_Text7_Tbl5B25               ; $5B1F
    jp DjPrint_RenderTextRow                      ; $5B22



; ================================================================================================================
; DjPrintRow_Text7_Tbl5B25
; -- cross-references, generated from the code --
; Data: 20 bytes
; Address taken by: DjPrintRow_Text7
; ================================================================================================================
; C: auto: 20 bytes, bytes; referenced by DjPrintRow_Text7. L3 pass: read in BGB in the scenarios dj_print 1F:09
; (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
DjPrintRow_Text7_Tbl5B25::
    db $6d, $6e, $83, $64, $4e, $9f, $9f, $9f, $9f, $9f, $9f, $9f, $9f, $9f, $9f, $9f
    db $9f, $9f, $9f, $9f


; ================================================================================================================
; DjPrintRow_S1Notes0
; Score-sheet row: SOUND I notes 0-3 and their stereo codes.
; -- cross-references, generated from the code --
; Takes the address of: wSound1Notes, wSound1Stereo
; Listed in: DjPrint_RowTbl
; ================================================================================================================
; C: SOUND I notes 0-3 and their stereo codes
DjPrintRow_S1Notes0::
    ld hl, wSound1Notes                           ; $5B39
    ld de, wSound1Stereo                          ; $5B3C
    ld c, $00                                     ; $5B3F
    jp DjPrintRow_NsNotes_Build                   ; $5B41



; ================================================================================================================
; DjPrintRow_S1Notes1
; Score-sheet row: SOUND I notes 4-7.
; -- cross-references, generated from the code --
; Takes the address of: wSound1Notes, wSound1Stereo
; Listed in: DjPrint_RowTbl
; ================================================================================================================
; C: SOUND I notes 4-7
DjPrintRow_S1Notes1::
    ld hl, wSound1Notes + $4                      ; $5B44
    ld de, wSound1Stereo + $4                     ; $5B47
    ld c, $00                                     ; $5B4A
    jp DjPrintRow_NsNotes_Build                   ; $5B4C



; ================================================================================================================
; DjPrintRow_S1Notes2
; Score-sheet row: SOUND I notes 8-11.
; -- cross-references, generated from the code --
; Takes the address of: wSound1Notes, wSound1Stereo
; Listed in: DjPrint_RowTbl
; ================================================================================================================
; C: SOUND I notes 8-11
DjPrintRow_S1Notes2::
    ld hl, wSound1Notes + $8                      ; $5B4F
    ld de, wSound1Stereo + $8                     ; $5B52
    ld c, $00                                     ; $5B55
    jp DjPrintRow_NsNotes_Build                   ; $5B57



; ================================================================================================================
; DjPrintRow_S1Notes3
; Score-sheet row: SOUND I notes 12-15.
; -- cross-references, generated from the code --
; Takes the address of: wSound1Notes, wSound1Stereo
; Listed in: DjPrint_RowTbl
; ================================================================================================================
; C: SOUND I notes 12-15
DjPrintRow_S1Notes3::
    ld hl, wSound1Notes + $c                      ; $5B5A
    ld de, wSound1Stereo + $c                     ; $5B5D
    ld c, $00                                     ; $5B60
    jp DjPrintRow_NsNotes_Build                   ; $5B62



; ================================================================================================================
; DjPrintRow_S2Notes0
; Score-sheet row: SOUND II notes 0-3.
; -- cross-references, generated from the code --
; Takes the address of: wSound2Notes, wSound2Stereo
; Listed in: DjPrint_RowTbl
; ================================================================================================================
; C: SOUND II notes 0-3
DjPrintRow_S2Notes0::
    ld hl, wSound2Notes                           ; $5B65
    ld de, wSound2Stereo                          ; $5B68
    ld c, $00                                     ; $5B6B
    jp DjPrintRow_NsNotes_Build                   ; $5B6D



; ================================================================================================================
; DjPrintRow_S2Notes1
; Score-sheet row: SOUND II notes 4-7.
; -- cross-references, generated from the code --
; Takes the address of: wSound2Notes, wSound2Stereo
; Listed in: DjPrint_RowTbl
; ================================================================================================================
; C: SOUND II notes 4-7
DjPrintRow_S2Notes1::
    ld hl, wSound2Notes + $4                      ; $5B70
    ld de, wSound2Stereo + $4                     ; $5B73
    ld c, $00                                     ; $5B76
    jp DjPrintRow_NsNotes_Build                   ; $5B78



; ================================================================================================================
; DjPrintRow_S2Notes2
; Score-sheet row: SOUND II notes 8-11.
; -- cross-references, generated from the code --
; Takes the address of: wSound2Notes, wSound2Stereo
; Listed in: DjPrint_RowTbl
; ================================================================================================================
; C: SOUND II notes 8-11
DjPrintRow_S2Notes2::
    ld hl, wSound2Notes + $8                      ; $5B7B
    ld de, wSound2Stereo + $8                     ; $5B7E
    ld c, $00                                     ; $5B81
    jp DjPrintRow_NsNotes_Build                   ; $5B83



; ================================================================================================================
; DjPrintRow_S2Notes3
; Score-sheet row: SOUND II notes 12-15.
; -- cross-references, generated from the code --
; Takes the address of: wSound2Notes, wSound2Stereo
; Listed in: DjPrint_RowTbl
; ================================================================================================================
; C: SOUND II notes 12-15
DjPrintRow_S2Notes3::
    ld hl, wSound2Notes + $c                      ; $5B86
    ld de, wSound2Stereo + $c                     ; $5B89
    ld c, $00                                     ; $5B8C
    jp DjPrintRow_NsNotes_Build                   ; $5B8E



; ================================================================================================================
; DjPrintRow_NsNotes0
; Score-sheet row: NOISE notes 0-3.
; -- cross-references, generated from the code --
; Takes the address of: wNoiseNotes, wNoiseStereoWidth
; Listed in: DjPrint_RowTbl
; ================================================================================================================
; C: NOISE notes 0-3
DjPrintRow_NsNotes0::
    ld hl, wNoiseNotes                            ; $5B91
    ld de, wNoiseStereoWidth                      ; $5B94
    ld c, $10                                     ; $5B97
    jp DjPrintRow_NsNotes_Build                   ; $5B99



; ================================================================================================================
; DjPrintRow_NsNotes1
; Score-sheet row: NOISE notes 4-7.
; -- cross-references, generated from the code --
; Takes the address of: wNoiseNotes, wNoiseStereoWidth
; Listed in: DjPrint_RowTbl
; ================================================================================================================
; C: NOISE notes 4-7
DjPrintRow_NsNotes1::
    ld hl, wNoiseNotes + $4                       ; $5B9C
    ld de, wNoiseStereoWidth + $4                 ; $5B9F
    ld c, $10                                     ; $5BA2
    jp DjPrintRow_NsNotes_Build                   ; $5BA4



; ================================================================================================================
; DjPrintRow_NsNotes2
; Score-sheet row: NOISE notes 8-11.
; -- cross-references, generated from the code --
; Takes the address of: wNoiseNotes, wNoiseStereoWidth
; Listed in: DjPrint_RowTbl
; ================================================================================================================
; C: NOISE notes 8-11
DjPrintRow_NsNotes2::
    ld hl, wNoiseNotes + $8                       ; $5BA7
    ld de, wNoiseStereoWidth + $8                 ; $5BAA
    ld c, $10                                     ; $5BAD
    jp DjPrintRow_NsNotes_Build                   ; $5BAF



; ================================================================================================================
; DjPrintRow_NsNotes3
; Score-sheet row: NOISE notes 12-15; falls into the shared note-row builder.
; -- cross-references, generated from the code --
; Takes the address of: wNoiseNotes, wNoiseStereoWidth
; Listed in: DjPrint_RowTbl
; ================================================================================================================
; C: NOISE notes 12-15; followed by the shared note-row renderer
DjPrintRow_NsNotes3::
    ld hl, wNoiseNotes + $c                       ; $5BB2
    ld de, wNoiseStereoWidth + $c                 ; $5BB5
    ld c, $10                                     ; $5BB8
    jp DjPrintRow_NsNotes_Build                   ; $5BBA



; ================================================================================================================
; DjPrintRow_NsNotes_Build
; Shared tail of the score-sheet note rows. In: HL = four notes, DE = their four stereo bytes, C = 0 (SOUND I,
; SOUND II) or $10 (NOISE). The 20-glyph row template (DjPrintRow_NsNotes3_Tbl5C7E (Japanese ROM)) is copied to
; `wTextLineSrc` ($C480), then each note fills five glyphs: a rest is glyph $8A; note n gets its name (two glyphs
; of DjPrintRow_NsNotes3_Tbl5C92 (Japanese ROM) by (n - 1) mod 12) and its octave digit ($23 + (n - 1) / 12). Each
; note's stereo glyph is $F0 + the byte's bits 0-1 + its bits 4-5 (one more for NOISE) in bits 2-3. Then the row
; is rendered (`DjPrint_RenderTextRow`).
; -- cross-references, generated from the code --
; Jumped to from: DjPrintRow_NsNotes0, DjPrintRow_NsNotes1, DjPrintRow_NsNotes2, DjPrintRow_NsNotes3,
;     DjPrintRow_S1Notes0, DjPrintRow_S1Notes1, DjPrintRow_S1Notes2, DjPrintRow_S1Notes3 (+ 4 more)
; Reads: hScratchA
; Writes: hScratchA
; Takes the address of: wTextLineSrc
; ================================================================================================================
; C: shared tail of the five noise-step note rows (callers 5B41-5BB9): copies the 20-byte template Tbl5C7E to $C480,
; then writes the notes of one 4-note group (branch target; code read)
DjPrintRow_NsNotes_Build::
    ; The row template, 20 glyphs.
    push bc                                       ; $5BBD
    push de                                       ; $5BBE
    push hl                                       ; $5BBF
    ld hl, DjPrintRow_NsNotes3_Tbl5C32            ; $5BC0
    ld de, wTextLineSrc                           ; $5BC3
    ld b, $14                                     ; $5BC6

jr_005_5bc8:
    ld a, [hl+]                                   ; $5BC8
    ld [de], a                                    ; $5BC9
    inc e                                         ; $5BCA
    dec b                                         ; $5BCB
    jr nz, jr_005_5bc8                            ; $5BCC

    ; Four notes, 5 glyphs apart: a rest is glyph $8A; a note, its name and octave.
    pop hl                                        ; $5BCE
    ld de, wTextLineSrc + $1                      ; $5BCF
    ld b, $04                                     ; $5BD2

jr_005_5bd4:
    ld a, [hl+]                                   ; $5BD4
    and a                                         ; $5BD5
    jr nz, jr_005_5bdf                            ; $5BD6

    inc de                                        ; $5BD8
    ld a, $8a                                     ; $5BD9
    ld [de], a                                    ; $5BDB
    inc de                                        ; $5BDC
    jr jr_005_5c02                                ; $5BDD

jr_005_5bdf:
    dec a                                         ; $5BDF
    ld c, $00                                     ; $5BE0

jr_005_5be2:
    cp $0c                                        ; $5BE2
    jr c, jr_005_5beb                             ; $5BE4

    sub $0c                                       ; $5BE6
    inc c                                         ; $5BE8
    jr jr_005_5be2                                ; $5BE9

jr_005_5beb:
    push bc                                       ; $5BEB
    push hl                                       ; $5BEC
    sla a                                         ; $5BED
    ld c, a                                       ; $5BEF
    ld b, $00                                     ; $5BF0
    ld hl, DjPrintRow_NsNotes3_Tbl5C46            ; $5BF2
    add hl, bc                                    ; $5BF5
    ld a, [hl+]                                   ; $5BF6
    ld [de], a                                    ; $5BF7
    inc de                                        ; $5BF8
    ld a, [hl]                                    ; $5BF9
    ld [de], a                                    ; $5BFA
    inc de                                        ; $5BFB
    pop hl                                        ; $5BFC
    pop bc                                        ; $5BFD
    ld a, c                                       ; $5BFE
    add $23                                       ; $5BFF
    ld [de], a                                    ; $5C01

jr_005_5c02:
    inc de                                        ; $5C02
    inc de                                        ; $5C03
    inc de                                        ; $5C04
    dec b                                         ; $5C05
    jr nz, jr_005_5bd4                            ; $5C06

    ; The stereo glyphs: $F0 OR (byte AND 3) OR ((C + byte) / 4 AND $0C).
    pop hl                                        ; $5C08
    pop bc                                        ; $5C09
    ld a, c                                       ; $5C0A
    ldh [hScratchA], a                            ; $5C0B
    ld de, wTextLineSrc + $4                      ; $5C0D
    ld b, $04                                     ; $5C10

jr_005_5c12:
    ld a, [hl]                                    ; $5C12
    and $03                                       ; $5C13
    ld c, a                                       ; $5C15
    ldh a, [hScratchA]                            ; $5C16
    add [hl]                                      ; $5C18
    srl a                                         ; $5C19
    srl a                                         ; $5C1B
    and $0c                                       ; $5C1D
    or c                                          ; $5C1F
    or $f0                                        ; $5C20
    ld [de], a                                    ; $5C22
    inc hl                                        ; $5C23
    inc de                                        ; $5C24
    inc de                                        ; $5C25
    inc de                                        ; $5C26
    inc de                                        ; $5C27
    inc de                                        ; $5C28
    dec b                                         ; $5C29
    jr nz, jr_005_5c12                            ; $5C2A

    ; The row rendered.
    ld hl, wTextLineSrc                           ; $5C2C
    jp DjPrint_RenderTextRow                      ; $5C2F



; ================================================================================================================
; DjPrintRow_NsNotes3_Tbl5C32
; -- cross-references, generated from the code --
; Data: 20 bytes
; Address taken by: DjPrintRow_NsNotes_Build
; ================================================================================================================
; C: auto: 20 bytes, bytes; referenced by DjPrintRow_NsNotes3. L3 pass: read in BGB in the scenarios dj_print 1F:09
; (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
DjPrintRow_NsNotes3_Tbl5C32::
    db $9f, $9f, $9f, $9f, $9f, $4f, $9f, $9f, $9f, $9f, $4f, $9f, $9f, $9f, $9f, $4f
    db $9f, $9f, $9f, $9f


; ================================================================================================================
; DjPrintRow_NsNotes3_Tbl5C46
; -- cross-references, generated from the code --
; Data: 24 bytes
; Address taken by: DjPrintRow_NsNotes_Build
; ================================================================================================================
; C: auto: 24 bytes, bytes; referenced by DjPrintRow_NsNotes3. L3 pass: read in BGB in the scenarios dj_print 1F:09
; (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
DjPrintRow_NsNotes3_Tbl5C46::
    db $09, $9f, $09, $20, $0a, $9f, $0a, $20, $0b, $9f, $0c, $9f, $0c, $20, $0d, $9f
    db $0d, $20, $0e, $9f, $0e, $20, $0f, $9f


; ================================================================================================================
; DjPrintRow_S1Duty
; Score-sheet row: SOUND I duty and length.
; -- cross-references, generated from the code --
; Reads: wSound1DutyLen
; Takes the address of: wTextLineSrc
; Listed in: DjPrint_RowTbl
; ================================================================================================================
; C: SOUND I duty and length line
DjPrintRow_S1Duty::
    ; The 20-character template.
    ld hl, DjPrintRow_S1Duty_Tbl5C84              ; $5C5E
    ld de, wTextLineSrc                           ; $5C61
    ld b, $14                                     ; $5C64

jr_005_5c66:
    ld a, [hl+]                                   ; $5C66
    ld [de], a                                    ; $5C67
    inc e                                         ; $5C68
    dec b                                         ; $5C69
    jr nz, jr_005_5c66                            ; $5C6A

    ; The duty: two characters side by side.
    ld de, wTextLineSrc + $5                      ; $5C6C
    ld a, [wSound1DutyLen]                        ; $5C6F
    ld c, a                                       ; $5C72
    ld b, $00                                     ; $5C73
    ld hl, DjPrintRow_S1Duty_Tbl5C98              ; $5C75
    add hl, bc                                    ; $5C78
    ld a, [hl]                                    ; $5C79
    ld [de], a                                    ; $5C7A
    inc de                                        ; $5C7B
    inc a                                         ; $5C7C
    ld [de], a                                    ; $5C7D

    ; The row drawn.
    ld hl, wTextLineSrc                           ; $5C7E
    jp DjPrint_RenderTextRow                      ; $5C81



; ================================================================================================================
; DjPrintRow_S1Duty_Tbl5C84
; -- cross-references, generated from the code --
; Data: 20 bytes
; Address taken by: DjPrintRow_S1Duty
; ================================================================================================================
; C: auto: 20 bytes, bytes; referenced by DjPrintRow_S1Duty. L3 pass: read in BGB in the scenarios dj_print 1F:09
; (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
DjPrintRow_S1Duty_Tbl5C84::
    db $63, $84, $83, $88, $4e, $9f, $9f, $9f, $9f, $9f, $9f, $9f, $9f, $9f, $9f, $9f
    db $9f, $9f, $9f, $9f


; ================================================================================================================
; DjPrintRow_S1Duty_Tbl5C98
; -- cross-references, generated from the code --
; Data: 3 bytes
; Address taken by: DjPrintRow_S1Duty
; ================================================================================================================
; C: auto: 3 bytes, bytes; referenced by DjPrintRow_S1Duty. L3 pass: read in BGB in the scenarios dj_print 1F:09
; (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
DjPrintRow_S1Duty_Tbl5C98::
    db $2c, $2e, $40


; ================================================================================================================
; DjPrintRow_S1Envelope
; Score-sheet row: SOUND I envelope.
; -- cross-references, generated from the code --
; Reads: wSound1DutyLen, wSound1Envelope
; Writes: hScratchA, hScratchB, hScratchC, hScratchD
; Listed in: DjPrint_RowTbl
; ================================================================================================================
; C: SOUND I envelope line
DjPrintRow_S1Envelope::
    ld a, [wSound1Envelope]                       ; $5C9B
    ldh [hScratchA], a                            ; $5C9E
    ld a, [wSound1Envelope + $2]                  ; $5CA0
    ldh [hScratchB], a                            ; $5CA3
    ld a, [wSound1Envelope + $1]                  ; $5CA5
    ldh [hScratchC], a                            ; $5CA8
    ld a, [wSound1DutyLen + $1]                   ; $5CAA
    ldh [hScratchD], a                            ; $5CAD
    jp DjPrintRow_NsEnvelope_Build                ; $5CAF



; ================================================================================================================
; DjPrintRow_NsEnvelope
; Score-sheet row: NOISE envelope.
; -- cross-references, generated from the code --
; Reads: wNoiseEnvelope, wNoiseGateLoop
; Writes: hScratchA, hScratchB, hScratchC, hScratchD
; Listed in: DjPrint_RowTbl
; ================================================================================================================
; C: NOISE envelope line
DjPrintRow_NsEnvelope::
    ld a, [wNoiseEnvelope]                        ; $5CB2
    ldh [hScratchA], a                            ; $5CB5
    ld a, [wNoiseEnvelope + $2]                   ; $5CB7
    ldh [hScratchB], a                            ; $5CBA
    ld a, [wNoiseEnvelope + $1]                   ; $5CBC
    ldh [hScratchC], a                            ; $5CBF
    ld a, [wNoiseGateLoop]                        ; $5CC1
    ldh [hScratchD], a                            ; $5CC4
    jp DjPrintRow_NsEnvelope_Build                ; $5CC6



; ================================================================================================================
; DjPrintRow_NsEnvelope_Build
; Shared tail of the envelope rows: the template, then the step number, a dash and the envelope values.
; -- cross-references, generated from the code --
; Jumped to from: DjPrintRow_NsEnvelope, DjPrintRow_S1Envelope
; Calls: DjPrint_PutDash, DjPrint_PutDigitOrBlank, DjPrint_PutNumber2
; Reads: hScratchA, hScratchB, hScratchC, hScratchD
; Takes the address of: wTextLineSrc
; ================================================================================================================
; C: shared tail of the two envelope rows (callers 5CAF, 5CC6): copies the template Tbl5D4A to $C480 and writes the
; step number, the dash and the envelope values (branch target; code read)
DjPrintRow_NsEnvelope_Build::
    ; The 20-character template.
    ld hl, DjPrintRow_NsEnvelope_Tbl5CFE          ; $5CC9
    ld de, wTextLineSrc                           ; $5CCC
    ld b, $14                                     ; $5CCF

jr_005_5cd1:
    ld a, [hl+]                                   ; $5CD1
    ld [de], a                                    ; $5CD2
    inc e                                         ; $5CD3
    dec b                                         ; $5CD4
    jr nz, jr_005_5cd1                            ; $5CD5

    ; The sign of the envelope's direction.
    ld de, wTextLineSrc + $5                      ; $5CD7
    ldh a, [hScratchA]                            ; $5CDA
    add $42                                       ; $5CDC
    ld [de], a                                    ; $5CDE

    ; Volume, period and length after it, with dashes between them.
    inc de                                        ; $5CDF
    call DjPrint_PutDash                          ; $5CE0
    ldh a, [hScratchB]                            ; $5CE3
    call DjPrint_PutNumber2                       ; $5CE5
    call DjPrint_PutDash                          ; $5CE8
    ldh a, [hScratchC]                            ; $5CEB
    call DjPrint_PutDigitOrBlank                  ; $5CED
    call DjPrint_PutDash                          ; $5CF0
    ldh a, [hScratchD]                            ; $5CF3
    call DjPrint_PutDigitOrBlank                  ; $5CF5

    ; The row drawn.
    ld hl, wTextLineSrc                           ; $5CF8
    jp DjPrint_RenderTextRow                      ; $5CFB



; ================================================================================================================
; DjPrintRow_NsEnvelope_Tbl5CFE
; -- cross-references, generated from the code --
; Data: 20 bytes
; Address taken by: DjPrintRow_NsEnvelope_Build
; ================================================================================================================
; C: auto: 20 bytes, bytes; referenced by DjPrintRow_NsEnvelope. L3 pass: read in BGB in the scenarios dj_print 1F:09
; (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
DjPrintRow_NsEnvelope_Tbl5CFE::
    db $64, $6d, $85, $5f, $4e, $9f, $9f, $9f, $9f, $9f, $9f, $9f, $9f, $9f, $9f, $9f
    db $9f, $9f, $9f, $9f


; ================================================================================================================
; DjPrintRow_S2WavePattern
; Score-sheet row: SOUND II wave pattern.
; -- cross-references, generated from the code --
; Calls: DjPrint_PutDigitOrBlank
; Reads: wSound2WaveLen
; Takes the address of: wTextLineSrc
; Listed in: DjPrint_RowTbl
; ================================================================================================================
; C: SOUND II wave pattern line
DjPrintRow_S2WavePattern::
    ; The 20-character template.
    ld hl, DjPrintRow_S2WavePattern_Tbl5D2F       ; $5D12
    ld de, wTextLineSrc                           ; $5D15
    ld b, $14                                     ; $5D18

jr_005_5d1a:
    ld a, [hl+]                                   ; $5D1A
    ld [de], a                                    ; $5D1B
    inc e                                         ; $5D1C
    dec b                                         ; $5D1D
    jr nz, jr_005_5d1a                            ; $5D1E

    ; The length of SOUND II.
    ld de, wTextLineSrc + $5                      ; $5D20
    ld a, [wSound2WaveLen + $1]                   ; $5D23
    call DjPrint_PutDigitOrBlank                  ; $5D26

    ; The row drawn.
    ld hl, wTextLineSrc                           ; $5D29
    jp DjPrint_RenderTextRow                      ; $5D2C



; ================================================================================================================
; DjPrintRow_S2WavePattern_Tbl5D2F
; -- cross-references, generated from the code --
; Data: 20 bytes
; Address taken by: DjPrintRow_S2WavePattern
; ================================================================================================================
; C: auto: 20 bytes, bytes; referenced by DjPrintRow_S2WavePattern. L3 pass: read in BGB in the scenarios dj_print
; 1F:09 (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
DjPrintRow_S2WavePattern_Tbl5D2F::
    db $64, $6d, $85, $5f, $4e, $9f, $9f, $9f, $9f, $9f, $9f, $9f, $9f, $9f, $9f, $9f
    db $9f, $9f, $9f, $9f


; ================================================================================================================
; DjPrintRow_S1Modulation
; Score-sheet row: SOUND I modulation.
; -- cross-references, generated from the code --
; Reads: wSound1Modulation
; Writes: hScratchA, hScratchB, hScratchC
; Listed in: DjPrint_RowTbl
; ================================================================================================================
; C: SOUND I modulation line
DjPrintRow_S1Modulation::
    ld a, [wSound1Modulation]                     ; $5D43
    ldh [hScratchA], a                            ; $5D46
    ld a, [wSound1Modulation + $1]                ; $5D48
    ldh [hScratchB], a                            ; $5D4B
    ld a, [wSound1Modulation + $2]                ; $5D4D
    ldh [hScratchC], a                            ; $5D50
    jp DjPrintRow_S2Modulation_Build              ; $5D52



; ================================================================================================================
; DjPrintRow_S2Modulation
; Score-sheet row: SOUND II modulation.
; -- cross-references, generated from the code --
; Reads: wSound2Modulation
; Writes: hScratchA, hScratchB, hScratchC
; Listed in: DjPrint_RowTbl
; ================================================================================================================
; C: SOUND II modulation line
DjPrintRow_S2Modulation::
    ld a, [wSound2Modulation]                     ; $5D55
    ldh [hScratchA], a                            ; $5D58
    ld a, [wSound2Modulation + $1]                ; $5D5A
    ldh [hScratchB], a                            ; $5D5D
    ld a, [wSound2Modulation + $2]                ; $5D5F
    ldh [hScratchC], a                            ; $5D62
    jp DjPrintRow_S2Modulation_Build              ; $5D64



; ================================================================================================================
; DjPrintRow_S2Modulation_Build
; Shared tail of the modulation rows: the template, then the numbers and dashes.
; -- cross-references, generated from the code --
; Jumped to from: DjPrintRow_S1Modulation, DjPrintRow_S2Modulation
; Calls: DjPrint_PutDash, DjPrint_PutNumber2
; Reads: hScratchA, hScratchB, hScratchC
; Takes the address of: wTextLineSrc
; ================================================================================================================
; C: shared tail of the two modulation rows (callers 5D52, 5D64): copies the template Tbl5DE8 to $C480, then the
; numbers with DjPrint_PutNumber2 / DjPrint_PutDash (branch target; code read)
DjPrintRow_S2Modulation_Build::
    ; The 20-character template.
    ld hl, DjPrintRow_S2Modulation_Tbl5D9C        ; $5D67
    ld de, wTextLineSrc                           ; $5D6A
    ld b, $14                                     ; $5D6D

jr_005_5d6f:
    ld a, [hl+]                                   ; $5D6F
    ld [de], a                                    ; $5D70
    inc e                                         ; $5D71
    dec b                                         ; $5D72
    jr nz, jr_005_5d6f                            ; $5D73

    ; Depth and speed.
    ld de, wTextLineSrc + $5                      ; $5D75
    ldh a, [hScratchA]                            ; $5D78
    call DjPrint_PutNumber2                       ; $5D7A
    call DjPrint_PutDash                          ; $5D7D
    ldh a, [hScratchB]                            ; $5D80
    call DjPrint_PutNumber2                       ; $5D82

    ; The mode: two characters side by side.
    call DjPrint_PutDash                          ; $5D85
    ldh a, [hScratchC]                            ; $5D88
    ld c, a                                       ; $5D8A
    ld b, $00                                     ; $5D8B
    ld hl, DjPrintRow_S2Modulation_Tbl5DB0        ; $5D8D
    add hl, bc                                    ; $5D90
    ld a, [hl]                                    ; $5D91
    ld [de], a                                    ; $5D92
    inc de                                        ; $5D93
    inc a                                         ; $5D94
    ld [de], a                                    ; $5D95

    ; The row drawn.
    ld hl, wTextLineSrc                           ; $5D96
    jp DjPrint_RenderTextRow                      ; $5D99



; ================================================================================================================
; DjPrintRow_S2Modulation_Tbl5D9C
; -- cross-references, generated from the code --
; Data: 20 bytes
; Address taken by: DjPrintRow_S2Modulation_Build
; ================================================================================================================
; C: auto: 20 bytes, bytes; referenced by DjPrintRow_S2Modulation. L3 pass: read in BGB in the scenarios dj_print
; 1F:09 (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
DjPrintRow_S2Modulation_Tbl5D9C::
    db $6c, $6e, $63, $5f, $4e, $9f, $9f, $9f, $9f, $9f, $9f, $9f, $9f, $9f, $9f, $9f
    db $9f, $9f, $9f, $9f


; ================================================================================================================
; DjPrintRow_S2Modulation_Tbl5DB0
; -- cross-references, generated from the code --
; Data: 3 bytes
; Address taken by: DjPrintRow_S2Modulation_Build
; ================================================================================================================
; C: auto: 3 bytes, bytes; referenced by DjPrintRow_S2Modulation. L3 pass: read in BGB in the scenarios dj_print 1F:09
; (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
DjPrintRow_S2Modulation_Tbl5DB0::
    db $46, $44, $4a


; ================================================================================================================
; DjPrintRow_S1Loop
; Score-sheet row: SOUND I loop length.
; -- cross-references, generated from the code --
; Reads: wLoopLengths
; Writes: hScratchA
; Listed in: DjPrint_RowTbl
; ================================================================================================================
; C: SOUND I loop length line
DjPrintRow_S1Loop::
    ld a, [wLoopLengths]                          ; $5DB3
    ldh [hScratchA], a                            ; $5DB6
    jp DjPrintRow_NsLoop_Build                    ; $5DB8



; ================================================================================================================
; DjPrintRow_S2Loop
; Score-sheet row: SOUND II loop length.
; -- cross-references, generated from the code --
; Reads: wLoopLengths
; Writes: hScratchA
; Listed in: DjPrint_RowTbl
; ================================================================================================================
; C: SOUND II loop length line
DjPrintRow_S2Loop::
    ld a, [wLoopLengths + $1]                     ; $5DBB
    ldh [hScratchA], a                            ; $5DBE
    jp DjPrintRow_NsLoop_Build                    ; $5DC0



; ================================================================================================================
; DjPrintRow_NsLoop
; Score-sheet row: NOISE loop length.
; -- cross-references, generated from the code --
; Reads: wNoiseGateLoop
; Writes: hScratchA
; Listed in: DjPrint_RowTbl
; ================================================================================================================
; C: NOISE loop length line
DjPrintRow_NsLoop::
    ld a, [wNoiseGateLoop + $1]                   ; $5DC3
    ldh [hScratchA], a                            ; $5DC6
    jp DjPrintRow_NsLoop_Build                    ; $5DC8



; ================================================================================================================
; DjPrintRow_NsLoop_Build
; Shared tail of the loop rows: the template, the step number, then the row rendered.
; -- cross-references, generated from the code --
; Jumped to from: DjPrintRow_NsLoop, DjPrintRow_S1Loop, DjPrintRow_S2Loop
; Calls: DjPrint_PutNumber2
; Reads: hScratchA
; Takes the address of: wTextLineSrc
; ================================================================================================================
; C: shared tail of the three loop rows (callers 5DB8, 5DC0, 5DC8): template Tbl5E33 to $C480, step number, then
; DjPrint_RenderTextRow (branch target; code read)
DjPrintRow_NsLoop_Build::
    ; The 20-character template.
    ld hl, DjPrintRow_NsLoop_Tbl5DE7              ; $5DCB
    ld de, wTextLineSrc                           ; $5DCE
    ld b, $14                                     ; $5DD1

jr_005_5dd3:
    ld a, [hl+]                                   ; $5DD3
    ld [de], a                                    ; $5DD4
    inc e                                         ; $5DD5
    dec b                                         ; $5DD6
    jr nz, jr_005_5dd3                            ; $5DD7

    ; The number of steps in the loop.
    ld de, wTextLineSrc + $5                      ; $5DD9
    ldh a, [hScratchA]                            ; $5DDC
    call DjPrint_PutNumber2                       ; $5DDE

    ; The row drawn.
    ld hl, wTextLineSrc                           ; $5DE1
    jp DjPrint_RenderTextRow                      ; $5DE4



; ================================================================================================================
; DjPrintRow_NsLoop_Tbl5DE7
; -- cross-references, generated from the code --
; Data: 20 bytes
; Address taken by: DjPrintRow_NsLoop_Build
; ================================================================================================================
; C: auto: 20 bytes, bytes; referenced by DjPrintRow_NsLoop. L3 pass: read in BGB in the scenarios dj_print 1F:09
; (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
DjPrintRow_NsLoop_Tbl5DE7::
    db $6b, $6e, $6e, $6f, $4e, $9f, $9f, $9f, $9f, $9f, $9f, $9f, $9f, $9f, $9f, $9f
    db $9f, $9f, $9f, $9f


; ================================================================================================================
; DjPrintRow_Tempo
; Score-sheet row: the tempo.
; -- cross-references, generated from the code --
; Calls: DjPrint_PutTempo
; Reads: wTempo
; Takes the address of: wTextLineSrc
; Listed in: DjPrint_RowTbl
; ================================================================================================================
; C: tempo line
DjPrintRow_Tempo::
    ; The 20-character template.
    ld hl, DjPrintRow_Tempo_Tbl5E18               ; $5DFB
    ld de, wTextLineSrc                           ; $5DFE
    ld b, $14                                     ; $5E01

jr_005_5e03:
    ld a, [hl+]                                   ; $5E03
    ld [de], a                                    ; $5E04
    inc e                                         ; $5E05
    dec b                                         ; $5E06
    jr nz, jr_005_5e03                            ; $5E07

    ; The tempo.
    ld de, wTextLineSrc + $6                      ; $5E09
    ld a, [wTempo]                                ; $5E0C
    call DjPrint_PutTempo                         ; $5E0F

    ; The row drawn.
    ld hl, wTextLineSrc                           ; $5E12
    jp DjPrint_RenderTextRow                      ; $5E15



; ================================================================================================================
; DjPrintRow_Tempo_Tbl5E18
; -- cross-references, generated from the code --
; Data: 20 bytes
; Address taken by: DjPrintRow_Tempo
; ================================================================================================================
; C: auto: 20 bytes, bytes; referenced by DjPrintRow_Tempo. L3 pass: read in BGB in the scenarios dj_print 1F:09
; (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
DjPrintRow_Tempo_Tbl5E18::
    db $83, $64, $6c, $6f, $6e, $4e, $9f, $9f, $9f, $9f, $9f, $9f, $9f, $9f, $9f, $9f
    db $9f, $9f, $9f, $9f


; ================================================================================================================
; DjPrintRow_S2WaveTitle
; Score-sheet row: the SOUND II wave title.
; -- cross-references, generated from the code --
; Reads: wPerfPrintRow, wSound2WaveLen
; Writes: wPerfPrintRow
; Takes the address of: wTextLineSrc
; Listed in: DjPrint_RowTbl
; ================================================================================================================
; C: SOUND II wave title line. L3 pass: executed in BGB in the scenarios dj_print 1F:09
; (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
DjPrintRow_S2WaveTitle::
    ; The 20-character template.
    ld hl, DjPrintRow_S2WaveTitle_Tbl5E5E         ; $5E2C
    ld de, wTextLineSrc                           ; $5E2F
    ld b, $14                                     ; $5E32

jr_005_5e34:
    ld a, [hl+]                                   ; $5E34
    ld [de], a                                    ; $5E35
    inc e                                         ; $5E36
    dec b                                         ; $5E37
    jr nz, jr_005_5e34                            ; $5E38

    ld de, wTextLineSrc + $5                      ; $5E3A
    ld a, [wSound2WaveLen]                        ; $5E3D
    cp $02                                        ; $5E40
    jr z, jr_005_5e58                             ; $5E42

    ; A wave of the ROM: its name, two characters, and the 4 rows of the graph are skipped.
    ld c, a                                       ; $5E44
    ld b, $00                                     ; $5E45
    ld hl, DjPrintRow_S2WaveTitle_Tbl5E72         ; $5E47
    add hl, bc                                    ; $5E4A
    ld a, [hl]                                    ; $5E4B
    ld [de], a                                    ; $5E4C
    inc de                                        ; $5E4D
    inc a                                         ; $5E4E
    ld [de], a                                    ; $5E4F
    ld a, [wPerfPrintRow]                         ; $5E50
    add $04                                       ; $5E53
    ld [wPerfPrintRow], a                         ; $5E55

    ; The row drawn. The user's wave (2) has its graph after it.
jr_005_5e58:
    ld hl, wTextLineSrc                           ; $5E58
    jp DjPrint_RenderTextRow                      ; $5E5B



; ================================================================================================================
; DjPrintRow_S2WaveTitle_Tbl5E5E
; -- cross-references, generated from the code --
; Data: 20 bytes
; Address taken by: DjPrintRow_S2WaveTitle
; ================================================================================================================
; C: auto: 20 bytes, bytes; referenced by DjPrintRow_S2WaveTitle. L3 pass: read in BGB in the scenarios dj_print 1F:09
; (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
DjPrintRow_S2WaveTitle_Tbl5E5E::
    db $86, $60, $85, $64, $4e, $9f, $9f, $9f, $9f, $9f, $9f, $9f, $9f, $9f, $9f, $9f
    db $9f, $9f, $9f, $9f


; ================================================================================================================
; DjPrintRow_S2WaveTitle_Tbl5E72
; -- cross-references, generated from the code --
; Data: 2 bytes
; Address taken by: DjPrintRow_S2WaveTitle
; ================================================================================================================
; C: auto: 2 bytes, bytes; referenced by DjPrintRow_S2WaveTitle. L3 pass: no organic run reached it (BGB replays, BGB
; scenarios, core organic runs); C from the code: second table of DjPrintRow_S2WaveTitle (the first, Tbl5EAA, was read
; by the D.J. print in BGB)
DjPrintRow_S2WaveTitle_Tbl5E72::
    dw $4844


; ================================================================================================================
; DjPrintRow_S2WaveGraph0
; Score-sheet row: band 0 of the SOUND II wave graph (ruler, filled columns and bars).
; -- cross-references, generated from the code --
; Calls: DjPrint_ClearBand, DjPrint_DrawRuler, DjPrint_FillCol, DjPrint_FillRow, DjPrint_PlotBars4
; Takes the address of: wBandBuffer, wSound2UserWave
; Listed in: DjPrint_RowTbl
; ================================================================================================================
; C: wave graph band 0 (never run until the printer runs)
DjPrintRow_S2WaveGraph0::
    ; The frame: ruler, left edge, top line.
    call DjPrint_ClearBand                        ; $5E74
    call DjPrint_DrawRuler                        ; $5E77
    ld hl, wBandBuffer + $20                      ; $5E7A
    call DjPrint_FillCol                          ; $5E7D
    ld hl, wBandBuffer + $16e                     ; $5E80
    call DjPrint_FillRow                          ; $5E83
    ld de, wSound2UserWave                        ; $5E86
    ld hl, wBandBuffer + $20                      ; $5E89
    ld b, $10                                     ; $5E8C

    ; Two samples per 16 x 16 cell. Levels 12 to 15 reach this band.
jr_005_5e8e:
    ld a, [de]                                    ; $5E8E
    inc de                                        ; $5E8F
    cp $0c                                        ; $5E90
    jr c, jr_005_5e9b                             ; $5E92

    sub $0b                                       ; $5E94
    ld c, $e0                                     ; $5E96
    call DjPrint_PlotBars4                        ; $5E98

    ; The second sample, in the right half.
jr_005_5e9b:
    ld a, [de]                                    ; $5E9B
    inc de                                        ; $5E9C
    cp $0c                                        ; $5E9D
    jr c, jr_005_5ea8                             ; $5E9F

    sub $0b                                       ; $5EA1
    ld c, $0e                                     ; $5EA3
    call DjPrint_PlotBars4                        ; $5EA5

    ; The next cell.
jr_005_5ea8:
    ld a, l                                       ; $5EA8
    add $10                                       ; $5EA9
    ld l, a                                       ; $5EAB
    jr nc, jr_005_5eaf                            ; $5EAC

    inc h                                         ; $5EAE

jr_005_5eaf:
    dec b                                         ; $5EAF
    jr nz, jr_005_5e8e                            ; $5EB0

    ret                                           ; $5EB2



; ================================================================================================================
; DjPrintRow_S2WaveGraph1
; Score-sheet row: band 1 of the SOUND II wave graph.
; -- cross-references, generated from the code --
; Calls: DjPrint_ClearBand, DjPrint_DrawRuler, DjPrint_FillRow, DjPrint_PlotBars4
; Takes the address of: wBandBuffer, wSound2UserWave
; Listed in: DjPrint_RowTbl
; ================================================================================================================
; C
DjPrintRow_S2WaveGraph1::
    ; The frame: ruler and one line.
    call DjPrint_ClearBand                        ; $5EB3
    call DjPrint_DrawRuler                        ; $5EB6
    ld hl, wBandBuffer + $16f                     ; $5EB9
    call DjPrint_FillRow                          ; $5EBC
    ld de, wSound2UserWave                        ; $5EBF
    ld hl, wBandBuffer + $20                      ; $5EC2
    ld b, $10                                     ; $5EC5

    ; Two samples per 16 x 16 cell. Levels from 8 on; over 11 the band is full.
jr_005_5ec7:
    ld a, [de]                                    ; $5EC7
    inc de                                        ; $5EC8
    cp $08                                        ; $5EC9
    jr c, jr_005_5ed4                             ; $5ECB

    sub $07                                       ; $5ECD
    ld c, $e0                                     ; $5ECF
    call DjPrint_PlotBars4                        ; $5ED1

    ; The second sample, in the right half.
jr_005_5ed4:
    ld a, [de]                                    ; $5ED4
    inc de                                        ; $5ED5
    cp $08                                        ; $5ED6
    jr c, jr_005_5ee1                             ; $5ED8

    sub $07                                       ; $5EDA
    ld c, $0e                                     ; $5EDC
    call DjPrint_PlotBars4                        ; $5EDE

    ; The next cell.
jr_005_5ee1:
    ld a, l                                       ; $5EE1
    add $10                                       ; $5EE2
    ld l, a                                       ; $5EE4
    jr nc, jr_005_5ee8                            ; $5EE5

    inc h                                         ; $5EE7

jr_005_5ee8:
    dec b                                         ; $5EE8
    jr nz, jr_005_5ec7                            ; $5EE9

    ret                                           ; $5EEB



; ================================================================================================================
; DjPrintRow_S2WaveGraph2
; Score-sheet row: band 2 of the SOUND II wave graph.
; -- cross-references, generated from the code --
; Calls: DjPrint_ClearBand, DjPrint_DrawRuler, DjPrint_FillRow, DjPrint_PlotBars4B
; Takes the address of: wBandBuffer, wSound2UserWave
; Listed in: DjPrint_RowTbl
; ================================================================================================================
; C
DjPrintRow_S2WaveGraph2::
    ; The frame of the band.
    call DjPrint_ClearBand                        ; $5EEC
    call DjPrint_DrawRuler                        ; $5EEF
    ld hl, wBandBuffer + $16e                     ; $5EF2
    call DjPrint_FillRow                          ; $5EF5
    ld de, wSound2UserWave                        ; $5EF8
    ld hl, wBandBuffer + $20                      ; $5EFB
    ld b, $10                                     ; $5EFE

    ; Two samples per 16 x 16 cell. The lower half of the graph hangs from the middle: only low levels reach this
    ; band.
jr_005_5f00:
    ld a, [de]                                    ; $5F00
    inc de                                        ; $5F01
    cp $08                                        ; $5F02
    jr nc, jr_005_5f0e                            ; $5F04

    cpl                                           ; $5F06
    add $09                                       ; $5F07
    ld c, $e0                                     ; $5F09
    call DjPrint_PlotBars4B                       ; $5F0B

    ; The second sample, in the right half.
jr_005_5f0e:
    ld a, [de]                                    ; $5F0E
    inc de                                        ; $5F0F
    cp $08                                        ; $5F10
    jr nc, jr_005_5f1c                            ; $5F12

    cpl                                           ; $5F14
    add $09                                       ; $5F15
    ld c, $0e                                     ; $5F17
    call DjPrint_PlotBars4B                       ; $5F19

    ; The next cell.
jr_005_5f1c:
    ld a, l                                       ; $5F1C
    add $10                                       ; $5F1D
    ld l, a                                       ; $5F1F
    jr nc, jr_005_5f23                            ; $5F20

    inc h                                         ; $5F22

jr_005_5f23:
    dec b                                         ; $5F23
    jr nz, jr_005_5f00                            ; $5F24

    ret                                           ; $5F26



; ================================================================================================================
; DjPrintRow_S2WaveGraph3
; Score-sheet row: band 3 of the SOUND II wave graph.
; -- cross-references, generated from the code --
; Calls: DjPrint_ClearBand, DjPrint_DrawRuler, DjPrint_FillCol, DjPrint_PlotBars4B
; Takes the address of: wBandBuffer, wSound2UserWave
; Listed in: DjPrint_RowTbl
; ================================================================================================================
; C
DjPrintRow_S2WaveGraph3::
    ; The frame of the band.
    call DjPrint_ClearBand                        ; $5F27
    call DjPrint_DrawRuler                        ; $5F2A
    ld hl, wBandBuffer + $16e                     ; $5F2D
    call DjPrint_FillCol                          ; $5F30
    ld de, wSound2UserWave                        ; $5F33
    ld hl, wBandBuffer + $20                      ; $5F36
    ld b, $10                                     ; $5F39

    ; Two samples per 16 x 16 cell. The lower half of the graph hangs from the middle: only low levels reach this
    ; band.
jr_005_5f3b:
    ld a, [de]                                    ; $5F3B
    inc de                                        ; $5F3C
    cp $04                                        ; $5F3D
    jr nc, jr_005_5f49                            ; $5F3F

    cpl                                           ; $5F41
    add $05                                       ; $5F42
    ld c, $e0                                     ; $5F44
    call DjPrint_PlotBars4B                       ; $5F46

    ; The second sample, in the right half.
jr_005_5f49:
    ld a, [de]                                    ; $5F49
    inc de                                        ; $5F4A
    cp $04                                        ; $5F4B
    jr nc, jr_005_5f57                            ; $5F4D

    cpl                                           ; $5F4F
    add $05                                       ; $5F50
    ld c, $0e                                     ; $5F52
    call DjPrint_PlotBars4B                       ; $5F54

    ; The next cell.
jr_005_5f57:
    ld a, l                                       ; $5F57
    add $10                                       ; $5F58
    ld l, a                                       ; $5F5A
    jr nc, jr_005_5f5e                            ; $5F5B

    inc h                                         ; $5F5D

jr_005_5f5e:
    dec b                                         ; $5F5E
    jr nz, jr_005_5f3b                            ; $5F5F

    ret                                           ; $5F61



; ================================================================================================================
; DjPrint_ClearBand
; Clears the 20 x 2 tile band buffer of the score sheet.
; -- cross-references, generated from the code --
; Called by: DjPrintRow_S2WaveGraph0, DjPrintRow_S2WaveGraph1, DjPrintRow_S2WaveGraph2, DjPrintRow_S2WaveGraph3
; Takes the address of: wBandBuffer
; ================================================================================================================
; C: clears the 20x2 tile band buffer
DjPrint_ClearBand::
    xor a                                         ; $5F62
    ld hl, wBandBuffer                            ; $5F63
    ld b, $a0                                     ; $5F66

jr_005_5f68:
    ld [hl+], a                                   ; $5F68
    ld [hl+], a                                   ; $5F69
    ld [hl+], a                                   ; $5F6A
    ld [hl+], a                                   ; $5F6B
    dec b                                         ; $5F6C
    jr nz, jr_005_5f68                            ; $5F6D

    ret                                           ; $5F6F



; ================================================================================================================
; DjPrint_DrawRuler
; Draws the ruler marks of a wave-graph band (long and short marks).
; -- cross-references, generated from the code --
; Called by: DjPrintRow_S2WaveGraph0, DjPrintRow_S2WaveGraph1, DjPrintRow_S2WaveGraph2, DjPrintRow_S2WaveGraph3
; Calls: DjPrint_RulerLong, DjPrint_RulerShort
; Takes the address of: wBandBuffer
; ================================================================================================================
; C: ruler marks in the band
DjPrint_DrawRuler::
    ld a, $01                                     ; $5F70
    ld hl, wBandBuffer + $10                      ; $5F72
    call DjPrint_RulerLong                        ; $5F75
    ld hl, wBandBuffer + $50                      ; $5F78
    call DjPrint_RulerShort                       ; $5F7B
    ld hl, wBandBuffer + $91                      ; $5F7E
    call DjPrint_RulerShort                       ; $5F81
    ld hl, wBandBuffer + $d0                      ; $5F84
    call DjPrint_RulerShort                       ; $5F87
    ld hl, wBandBuffer + $110                     ; $5F8A


; ================================================================================================================
; DjPrint_RulerLong
; A long ruler mark of the wave graph.
; -- cross-references, generated from the code --
; Called by: DjPrint_DrawRuler
; ================================================================================================================
; C: L3 pass: executed in BGB in the scenarios dj_print 1F:09 (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
DjPrint_RulerLong::
    ; A tile line across the top tile,
    ld b, $08                                     ; $5F8D

jr_005_5f8f:
    ld [hl+], a                                   ; $5F8F
    ld [hl+], a                                   ; $5F90
    dec b                                         ; $5F91
    jr nz, jr_005_5f8f                            ; $5F92

    ; and across the one below it.
    ld bc, $0130                                  ; $5F94
    add hl, bc                                    ; $5F97
    ld b, $08                                     ; $5F98

jr_005_5f9a:
    ld [hl+], a                                   ; $5F9A
    ld [hl+], a                                   ; $5F9B
    dec b                                         ; $5F9C
    jr nz, jr_005_5f9a                            ; $5F9D

    ret                                           ; $5F9F



; ================================================================================================================
; DjPrint_RulerShort
; A short ruler mark of the wave graph.
; -- cross-references, generated from the code --
; Called by: DjPrint_DrawRuler
; ================================================================================================================
; C: L3 pass: executed in BGB in the scenarios dj_print 1F:09 (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
DjPrint_RulerShort::
    ; Every other byte in the top tile (one bit plane),
    ld b, $08                                     ; $5FA0

jr_005_5fa2:
    ld [hl+], a                                   ; $5FA2
    inc hl                                        ; $5FA3
    dec b                                         ; $5FA4
    jr nz, jr_005_5fa2                            ; $5FA5

    ; and in the one below it.
    ld bc, $0130                                  ; $5FA7
    add hl, bc                                    ; $5FAA
    ld b, $08                                     ; $5FAB

jr_005_5fad:
    ld [hl+], a                                   ; $5FAD
    inc hl                                        ; $5FAE
    dec b                                         ; $5FAF
    jr nz, jr_005_5fad                            ; $5FB0

    ret                                           ; $5FB2



; ================================================================================================================
; DjPrint_FillCol
; Fills a column of the wave graph.
; -- cross-references, generated from the code --
; Called by: DjPrintRow_S2WaveGraph0, DjPrintRow_S2WaveGraph3
; ================================================================================================================
; C: L3 pass: executed in BGB in the scenarios dj_print 1F:09 (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
DjPrint_FillCol::
    ld a, $ff                                     ; $5FB3
    ld de, $000f                                  ; $5FB5
    ld b, $10                                     ; $5FB8

jr_005_5fba:
    ld [hl+], a                                   ; $5FBA
    ld [hl], a                                    ; $5FBB
    add hl, de                                    ; $5FBC
    dec b                                         ; $5FBD
    jr nz, jr_005_5fba                            ; $5FBE

    ret                                           ; $5FC0



; ================================================================================================================
; DjPrint_FillRow
; Fills a row of the wave graph.
; -- cross-references, generated from the code --
; Called by: DjPrintRow_S2WaveGraph0, DjPrintRow_S2WaveGraph1, DjPrintRow_S2WaveGraph2
; ================================================================================================================
; C: L3 pass: executed in BGB in the scenarios dj_print 1F:09 (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
DjPrint_FillRow::
    ld a, $ff                                     ; $5FC1
    ld de, $0010                                  ; $5FC3
    ld b, $10                                     ; $5FC6

jr_005_5fc8:
    ld [hl], a                                    ; $5FC8
    add hl, de                                    ; $5FC9
    dec b                                         ; $5FCA
    jr nz, jr_005_5fc8                            ; $5FCB

    ret                                           ; $5FCD



; ================================================================================================================
; DjPrint_PlotBars4
; Plots four bars of the wave graph (upper bands).
; -- cross-references, generated from the code --
; Called by: DjPrintRow_S2WaveGraph0, DjPrintRow_S2WaveGraph1
; Calls: DjPrint_OrC3
; ================================================================================================================
; C: L3 pass: executed in BGB in the scenarios dj_print 1F:09 (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
DjPrint_PlotBars4::
    ; 4 levels or more: the bar at the top of the cell.
    push de                                       ; $5FCE
    cp $04                                        ; $5FCF
    jr c, jr_005_5fd8                             ; $5FD1

    push hl                                       ; $5FD3
    call DjPrint_OrC3                             ; $5FD4
    pop hl                                        ; $5FD7

    ; 3 or more: 4 lines lower.
jr_005_5fd8:
    cp $03                                        ; $5FD8
    jr c, jr_005_5fe5                             ; $5FDA

    push hl                                       ; $5FDC
    ld de, $0008                                  ; $5FDD
    add hl, de                                    ; $5FE0
    call DjPrint_OrC3                             ; $5FE1
    pop hl                                        ; $5FE4

    ; 2 or more: the tile below ($140 bytes further, one row of 20 tiles).
jr_005_5fe5:
    cp $02                                        ; $5FE5
    jr c, jr_005_5ff2                             ; $5FE7

    push hl                                       ; $5FE9
    ld de, $0140                                  ; $5FEA
    add hl, de                                    ; $5FED
    call DjPrint_OrC3                             ; $5FEE
    pop hl                                        ; $5FF1

    ; 1 or more: 4 lines lower. The offset is $148, not the header byte it equals.
jr_005_5ff2:
    cp $01                                        ; $5FF2
    jr c, jr_005_5fff                             ; $5FF4

    push hl                                       ; $5FF6
    ld de, HeaderROMSize                          ; $5FF7
    add hl, de                                    ; $5FFA
    call DjPrint_OrC3                             ; $5FFB
    pop hl                                        ; $5FFE

jr_005_5fff:
    pop de                                        ; $5FFF
    ret                                           ; $6000



; ================================================================================================================
; DjPrint_PlotBars4B
; Plots four bars of the wave graph (lower bands).
; -- cross-references, generated from the code --
; Called by: DjPrintRow_S2WaveGraph2, DjPrintRow_S2WaveGraph3
; Calls: DjPrint_OrC3
; ================================================================================================================
; C: L3 pass: executed in BGB in the scenarios dj_print 1F:09 (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
DjPrint_PlotBars4B::
    ; 4 levels or more: the bar at the bottom of the cell. The offset is $148, not the header byte it equals.
    push de                                       ; $6001
    cp $04                                        ; $6002
    jr c, jr_005_600f                             ; $6004

    push hl                                       ; $6006
    ld de, HeaderROMSize                          ; $6007
    add hl, de                                    ; $600A
    call DjPrint_OrC3                             ; $600B
    pop hl                                        ; $600E

    ; 3 or more: 4 lines higher.
jr_005_600f:
    cp $03                                        ; $600F
    jr c, jr_005_601c                             ; $6011

    push hl                                       ; $6013
    ld de, $0140                                  ; $6014
    add hl, de                                    ; $6017
    call DjPrint_OrC3                             ; $6018
    pop hl                                        ; $601B

    ; 2 or more: the tile above.
jr_005_601c:
    cp $02                                        ; $601C
    jr c, jr_005_6029                             ; $601E

    push hl                                       ; $6020
    ld de, $0008                                  ; $6021
    add hl, de                                    ; $6024
    call DjPrint_OrC3                             ; $6025
    pop hl                                        ; $6028

    ; 1 or more: the top.
jr_005_6029:
    cp $01                                        ; $6029
    jr c, jr_005_6032                             ; $602B

    push hl                                       ; $602D
    call DjPrint_OrC3                             ; $602E
    pop hl                                        ; $6031

jr_005_6032:
    pop de                                        ; $6032
    ret                                           ; $6033



; ================================================================================================================
; DjPrint_OrC3
; ORs C into the three bytes at HL.
; -- cross-references, generated from the code --
; Called by: DjPrint_PlotBars4, DjPrint_PlotBars4B
; ================================================================================================================
; C: ORs C into three bytes at HL. L3 pass: executed in BGB in the scenarios dj_print 1F:09
; (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
DjPrint_OrC3::
    ; 6 bytes: 3 pixel lines, both bit planes.
    ld a, [hl]                                    ; $6034
    or c                                          ; $6035
    ld [hl+], a                                   ; $6036
    ld a, [hl]                                    ; $6037
    or c                                          ; $6038
    ld [hl+], a                                   ; $6039
    ld a, [hl]                                    ; $603A
    or c                                          ; $603B
    ld [hl+], a                                   ; $603C
    ld a, [hl]                                    ; $603D
    or c                                          ; $603E
    ld [hl+], a                                   ; $603F
    ld a, [hl]                                    ; $6040
    or c                                          ; $6041
    ld [hl+], a                                   ; $6042
    ld a, [hl]                                    ; $6043
    or c                                          ; $6044
    ld [hl+], a                                   ; $6045
    ret                                           ; $6046



; ================================================================================================================
; DjPrint_PutDash
; Writes a dash glyph into the row being built.
; -- cross-references, generated from the code --
; Called by: DjPrintRow_NsEnvelope_Build, DjPrintRow_S2Modulation_Build
; ================================================================================================================
; C: L3 pass: executed in BGB in the scenarios dj_print 1F:09 (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
DjPrint_PutDash::
    ld a, $30                                     ; $6047
    ld [de], a                                    ; $6049
    inc de                                        ; $604A
    ret                                           ; $604B



; ================================================================================================================
; DjPrint_PutDigitOrBlank
; Writes a digit, or a blank, into the row being built.
; -- cross-references, generated from the code --
; Called by: DjPrintRow_NsEnvelope_Build, DjPrintRow_S2WavePattern
; ================================================================================================================
; C: L3 pass: executed in BGB in the scenarios dj_print 1F:09 (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
DjPrint_PutDigitOrBlank::
    and a                                         ; $604C
    jr nz, jr_005_6054                            ; $604D

    ld a, $4d                                     ; $604F
    ld [de], a                                    ; $6051
    inc de                                        ; $6052
    ret                                           ; $6053


jr_005_6054:
    add $21                                       ; $6054
    ld [de], a                                    ; $6056
    inc de                                        ; $6057
    ret                                           ; $6058



; ================================================================================================================
; DjPrint_PutNumber2
; Writes a two-digit number into the row being built.
; -- cross-references, generated from the code --
; Called by: DjPrintRow_NsEnvelope_Build, DjPrintRow_NsLoop_Build, DjPrintRow_S2Modulation_Build
; ================================================================================================================
; C: L3 pass: executed in BGB in the scenarios dj_print 1F:09 (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
DjPrint_PutNumber2::
    ld c, $00                                     ; $6059

    ; Tens in C, units in A.
jr_005_605b:
    cp $0a                                        ; $605B
    jr c, jr_005_6064                             ; $605D

    sub $0a                                       ; $605F
    inc c                                         ; $6061
    jr jr_005_605b                                ; $6062

    ; The tens, only when there are any; $21 is the figure 0.
jr_005_6064:
    push af                                       ; $6064
    ld a, c                                       ; $6065
    and a                                         ; $6066
    jr z, jr_005_606d                             ; $6067

    add $21                                       ; $6069
    ld [de], a                                    ; $606B
    inc de                                        ; $606C

    ; The units.
jr_005_606d:
    pop af                                        ; $606D
    add $21                                       ; $606E
    ld [de], a                                    ; $6070
    inc de                                        ; $6071
    ret                                           ; $6072



; ================================================================================================================
; DjPrint_PutTempo
; Writes the tempo value into the row being built.
; -- cross-references, generated from the code --
; Called by: DjPrintRow_Tempo
; ================================================================================================================
; C: L3 pass: executed in BGB in the scenarios dj_print 1F:09 (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
DjPrint_PutTempo::
    ld bc, $0000                                  ; $6073

    ; Hundreds in B,
jr_005_6076:
    cp $64                                        ; $6076
    jr c, jr_005_607f                             ; $6078

    sub $64                                       ; $607A
    inc b                                         ; $607C
    jr jr_005_6076                                ; $607D

    ; tens in C, units in A.
jr_005_607f:
    cp $0a                                        ; $607F
    jr c, jr_005_6088                             ; $6081

    sub $0a                                       ; $6083
    inc c                                         ; $6085
    jr jr_005_607f                                ; $6086

    ; With hundreds, the tens are always written;
jr_005_6088:
    push af                                       ; $6088
    ld a, b                                       ; $6089
    and a                                         ; $608A
    jr z, jr_005_6094                             ; $608B

    add $21                                       ; $608D
    ld [de], a                                    ; $608F
    inc de                                        ; $6090
    ld a, c                                       ; $6091
    jr jr_005_6098                                ; $6092

    ; without, only when there are any.
jr_005_6094:
    ld a, c                                       ; $6094
    and a                                         ; $6095
    jr z, jr_005_609c                             ; $6096

jr_005_6098:
    add $21                                       ; $6098
    ld [de], a                                    ; $609A
    inc de                                        ; $609B

    ; The units.
jr_005_609c:
    pop af                                        ; $609C
    add $21                                       ; $609D
    ld [de], a                                    ; $609F
    inc de                                        ; $60A0
    ret                                           ; $60A1



; ================================================================================================================
; DjPrint_RenderTextRow
; Expands a 20-character row of print glyph codes (HL) into the band at $C200 (`wBandBuffer`). Each character is
; two tiles tall, copied from the font (`Gfx_Copy16FromBank10`, tile A): its top tile in the first band row, its
; bottom tile $140 bytes later in the second. Usually the top is the code and the bottom is code + $10.
; Exceptions: $20 (space) has bottom $9F; $30 and $5F have top $9F and the code at the bottom; $4F and $9F use the
; code in both; $F0-$FF take a pair from DjPrint_PutTempo_Tbl61A6 (Japanese ROM) [code AND $0F]. The last step of
; every row builder.
; -- cross-references, generated from the code --
; Jumped to from: DjPrintRow_NsEnvelope_Build, DjPrintRow_NsLoop_Build, DjPrintRow_NsNotes_Build,
;     DjPrintRow_S1Duty, DjPrintRow_S2Modulation_Build, DjPrintRow_S2WavePattern, DjPrintRow_S2WaveTitle,
;     DjPrintRow_Tempo (+ 8 more)
; Takes the address of: wBandBuffer
; ================================================================================================================
; C: HL = 20-character row of print glyph codes: expands it into the band at $C200 (space, digit, $4F/$9F, $F0+
; cases); entry used by every DjPrintRow_* builder (branch target; code read)
DjPrint_RenderTextRow::
    ld de, wBandBuffer                            ; $60A2
    ld b, $14                                     ; $60A5


; ================================================================================================================
; DjPrint_RenderTextRow_CharLoop
; The per-character loop of `DjPrint_RenderTextRow` (B counts the 20 characters).
; -- cross-references, generated from the code --
; Calls: Gfx_Copy16FromBank10
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: per-character loop top of DjPrint_RenderTextRow (B counts the 20 characters) (branch target; code read)
DjPrint_RenderTextRow_CharLoop::
    ; Which case for the character.
    ld a, [hl+]                                   ; $60A7
    cp $20                                        ; $60A8
    jr z, jr_005_60dc                             ; $60AA

    cp $30                                        ; $60AC
    jr z, jr_005_60f6                             ; $60AE

    cp $5f                                        ; $60B0
    jr z, jr_005_60f6                             ; $60B2

    cp $4f                                        ; $60B4
    jr z, jr_005_6112                             ; $60B6

    cp $9f                                        ; $60B8
    jr z, jr_005_6112                             ; $60BA

    cp $f0                                        ; $60BC
    jr nc, jr_005_612c                            ; $60BE

    ; Usual: the code on top, code + $10 below; back to the next column.
    push af                                       ; $60C0
    call Gfx_Copy16FromBank10                     ; $60C1
    ld a, e                                       ; $60C4
    add $30                                       ; $60C5
    ld e, a                                       ; $60C7
    ld a, d                                       ; $60C8
    adc $01                                       ; $60C9
    ld d, a                                       ; $60CB
    pop af                                        ; $60CC
    add $10                                       ; $60CD
    call Gfx_Copy16FromBank10                     ; $60CF
    ld a, e                                       ; $60D2
    sub $40                                       ; $60D3
    ld e, a                                       ; $60D5
    ld a, d                                       ; $60D6
    sbc $01                                       ; $60D7
    ld d, a                                       ; $60D9
    jr jr_005_6155                                ; $60DA

    ; Space: $20 on top, $9F below.
jr_005_60dc:
    call Gfx_Copy16FromBank10                     ; $60DC
    ld a, e                                       ; $60DF
    add $30                                       ; $60E0
    ld e, a                                       ; $60E2
    ld a, d                                       ; $60E3
    adc $01                                       ; $60E4
    ld d, a                                       ; $60E6
    ld a, $9f                                     ; $60E7
    call Gfx_Copy16FromBank10                     ; $60E9
    ld a, e                                       ; $60EC
    sub $40                                       ; $60ED
    ld e, a                                       ; $60EF
    ld a, d                                       ; $60F0
    sbc $01                                       ; $60F1
    ld d, a                                       ; $60F3
    jr jr_005_6155                                ; $60F4

    ; $30, $5F: $9F on top, the code below.
jr_005_60f6:
    push af                                       ; $60F6
    ld a, $9f                                     ; $60F7
    call Gfx_Copy16FromBank10                     ; $60F9
    ld a, e                                       ; $60FC
    add $30                                       ; $60FD
    ld e, a                                       ; $60FF
    ld a, d                                       ; $6100
    adc $01                                       ; $6101
    ld d, a                                       ; $6103
    pop af                                        ; $6104
    call Gfx_Copy16FromBank10                     ; $6105
    ld a, e                                       ; $6108
    sub $40                                       ; $6109
    ld e, a                                       ; $610B
    ld a, d                                       ; $610C
    sbc $01                                       ; $610D
    ld d, a                                       ; $610F
    jr jr_005_6155                                ; $6110

    ; $4F, $9F: the code in both.
jr_005_6112:
    push af                                       ; $6112
    call Gfx_Copy16FromBank10                     ; $6113
    ld a, e                                       ; $6116
    add $30                                       ; $6117
    ld e, a                                       ; $6119
    ld a, d                                       ; $611A
    adc $01                                       ; $611B
    ld d, a                                       ; $611D
    pop af                                        ; $611E
    call Gfx_Copy16FromBank10                     ; $611F
    ld a, e                                       ; $6122
    sub $40                                       ; $6123
    ld e, a                                       ; $6125
    ld a, d                                       ; $6126
    sbc $01                                       ; $6127
    ld d, a                                       ; $6129
    jr jr_005_6155                                ; $612A

    ; $F0-$FF: the two tiles of DjPrint_PutTempo_Tbl61A6 (Japanese ROM) [code AND $0F].
jr_005_612c:
    push bc                                       ; $612C
    push hl                                       ; $612D
    and $0f                                       ; $612E
    sla a                                         ; $6130
    ld c, a                                       ; $6132
    ld b, $00                                     ; $6133
    ld hl, DjPrint_PutTempo_Tbl615A               ; $6135
    add hl, bc                                    ; $6138
    ld a, [hl+]                                   ; $6139
    push hl                                       ; $613A
    call Gfx_Copy16FromBank10                     ; $613B
    ld a, e                                       ; $613E
    add $30                                       ; $613F
    ld e, a                                       ; $6141
    ld a, d                                       ; $6142
    adc $01                                       ; $6143
    ld d, a                                       ; $6145
    pop hl                                        ; $6146
    ld a, [hl]                                    ; $6147
    call Gfx_Copy16FromBank10                     ; $6148
    ld a, e                                       ; $614B
    sub $40                                       ; $614C
    ld e, a                                       ; $614E
    ld a, d                                       ; $614F
    sbc $01                                       ; $6150
    ld d, a                                       ; $6152
    pop hl                                        ; $6153
    pop bc                                        ; $6154

jr_005_6155:
    dec b                                         ; $6155
    jp nz, DjPrint_RenderTextRow_CharLoop         ; $6156

    ret                                           ; $6159



; ================================================================================================================
; DjPrint_PutTempo_Tbl615A
; -- cross-references, generated from the code --
; Data: 32 bytes
; Address taken by: DjPrint_RenderTextRow_CharLoop
; ================================================================================================================
; C: auto: 32 bytes, bytes; referenced by DjPrint_PutTempo. L3 pass: read in BGB in the scenarios dj_print 1F:09
; (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
DjPrint_PutTempo_Tbl615A::
    db $9f, $2b, $9f, $9f, $9f, $3b, $9f, $9f, $4c, $2b, $4c, $9f, $4c, $3b, $9f, $9f
    db $5c, $2b, $5c, $9f, $5c, $3b, $9f, $9f, $9f, $9f, $9f, $9f, $9f, $9f, $9f, $9f


; ================================================================================================================
; DjTitle_LoadPerformerGfx
; D.J. editor (mode $1F), the start menus: Toggles the double buffer and loads the performer tiles.
; -- cross-references, generated from the code --
; Called by: Mode1F_State04_PerformanceSetup
; Calls: DjTitle_PickGraphicsBank, Mem_CopyFromBank, StockFace_GetGfxPart_Far
; Reads: wDjTitlePerformerToggle
; Writes: hFarcallAArg, wDjTitlePerformerToggle
; ================================================================================================================
; C: toggles the double buffer and loads the performer tiles; C: the routine is executed in this build's coverage run
; and at most a quarter of its Japanese instructions are unpaired
DjTitle_LoadPerformerGfx::
    ; The other of two sets each time.
    ld a, [wDjTitlePerformerToggle]               ; $617A
    inc a                                         ; $617D
    and $01                                       ; $617E
    ld [wDjTitlePerformerToggle], a               ; $6180

    ; Three pictures of the performer, $380 bytes each, taken from a table of far addresses.
    call DjTitle_PickGraphicsBank                 ; $6183
    push af                                       ; $6186
    ld c, $00                                     ; $6187
    ldh [hFarcallAArg], a                         ; $6189
    farcall StockFace_GetGfxPart_Far              ; $618B
    ld de, $8d80                                  ; $6193
    ld bc, $0380                                  ; $6196
    call Mem_CopyFromBank                         ; $6199
    pop af                                        ; $619C
    push af                                       ; $619D
    ld c, $01                                     ; $619E
    ldh [hFarcallAArg], a                         ; $61A0
    farcall StockFace_GetGfxPart_Far              ; $61A2
    ld de, $9100                                  ; $61AA
    ld bc, $0380                                  ; $61AD
    call Mem_CopyFromBank                         ; $61B0
    pop af                                        ; $61B3
    ld c, $02                                     ; $61B4
    ldh [hFarcallAArg], a                         ; $61B6
    farcall StockFace_GetGfxPart_Far              ; $61B8
    ld de, $9480                                  ; $61C0
    ld bc, $0380                                  ; $61C3
    call Mem_CopyFromBank                         ; $61C6
    ret                                           ; $61C9



; ================================================================================================================
; DjEd_LoadPerformerTiles8D80
; D.J. editor: the performer's tiles to $8D80.
; -- cross-references, generated from the code --
; Called by: Mode1F_State07_QuitPanel
; Calls: DjTitle_PickGraphicsBank, StockFace_GetGfxPart_Far, Vram_CopyFromBank_4
; Writes: hFarcallAArg
; ================================================================================================================
; C: C: the routine is executed in this build's coverage run and at most a quarter of its Japanese instructions are
; unpaired
DjEd_LoadPerformerTiles8D80::
    call DjTitle_PickGraphicsBank                 ; $61CA
    ldh [hFarcallAArg], a                         ; $61CD
    farcall StockFace_GetGfxPart_Far              ; $61CF
    ld de, $8d80                                  ; $61D7
    ld bc, $0380                                  ; $61DA
    call Vram_CopyFromBank_4                      ; $61DD
    ret                                           ; $61E0



; ================================================================================================================
; Unused_DjEd_LoadPerformerTiles9100
; Never run (no caller): the D.J. performer's tiles to $9100, a sibling of `DjEd_LoadPerformerTiles8D80` and
; `DjEd_LoadPerformerTiles9480`.
; -- cross-references, generated from the code --
; Calls: DjTitle_PickGraphicsBank, StockFace_GetGfxPart_Far, Vram_CopyFromBank_4
; Writes: hFarcallAArg
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: UNREFERENCED; L3 unref: no routine of this build names it; evidence I: the Japanese label
; Unused_DjEd_LoadPerformerTiles9100 (05:622D) is I; non-use cannot be proven, so the tag stays I
Unused_DjEd_LoadPerformerTiles9100::
    call DjTitle_PickGraphicsBank                 ; $61E1
    ldh [hFarcallAArg], a                         ; $61E4
    farcall StockFace_GetGfxPart_Far              ; $61E6
    ld de, $9100                                  ; $61EE
    ld bc, $0380                                  ; $61F1
    call Vram_CopyFromBank_4                      ; $61F4
    ret                                           ; $61F7



; ================================================================================================================
; DjEd_LoadPerformerTiles9480
; D.J. editor: the performer's tiles to $9480.
; -- cross-references, generated from the code --
; Called by: Mode1F_State05_Performance, Mode1F_State07_QuitPanel
; Calls: DjTitle_PickGraphicsBank, StockFace_GetGfxPart_Far, Vram_CopyFromBank_4
; Writes: hFarcallAArg
; ================================================================================================================
; C: C: the routine is executed in this build's coverage run and at most a quarter of its Japanese instructions are
; unpaired
DjEd_LoadPerformerTiles9480::
    call DjTitle_PickGraphicsBank                 ; $61F8
    ldh [hFarcallAArg], a                         ; $61FB
    farcall StockFace_GetGfxPart_Far              ; $61FD
    ld de, $9480                                  ; $6205
    ld bc, $0380                                  ; $6208
    call Vram_CopyFromBank_4                      ; $620B
    ret                                           ; $620E



; ================================================================================================================
; DjTitle_PickGraphicsBank
; D.J. editor (mode $1F), the start menus: Bank for the performer set (hidden Game Face set when present).
; -- cross-references, generated from the code --
; Called by: DjEd_LoadPerformerTiles8D80, DjEd_LoadPerformerTiles9480, DjTitle_LoadPerformerGfx,
;     Unused_DjEd_LoadPerformerTiles9100
; Reads: wDjTitlePerformerToggle, wStartPerformerSet
; Takes the address of: wGamefacePresent
; ================================================================================================================
; C: bank for the performer set (hidden Game Face set when present)
DjTitle_PickGraphicsBank::
    ; Choice 2 is the Game Face;
    push bc                                       ; $620F
    ld a, [wStartPerformerSet]                    ; $6210
    cp $02                                        ; $6213
    jr nz, jr_005_6221                            ; $6215

    ld hl, wGamefacePresent                       ; $6217
    bit 0, [hl]                                   ; $621A
    jr nz, jr_005_6221                            ; $621C

    ; without one, the choice alternates between the two others.
    ld a, [wDjTitlePerformerToggle]               ; $621E

    ; The set number.
jr_005_6221:
    ld c, a                                       ; $6221
    ld b, $00                                     ; $6222
    ld hl, DjTitle_PickGraphicsBank_Tbl622B       ; $6224
    add hl, bc                                    ; $6227
    ld a, [hl]                                    ; $6228
    pop bc                                        ; $6229
    ret                                           ; $622A



; ================================================================================================================
; DjTitle_PickGraphicsBank_Tbl622B
; -- cross-references, generated from the code --
; Data: 3 bytes
; Shown on: mode $1F state $04 (D.J. - performance setup), mode $1F state $05 (D.J. - performance), mode $1F state
;     $07 (D.J. - quit panel)
; Address taken by: DjTitle_PickGraphicsBank
; ================================================================================================================
; C: auto: 3 bytes, bytes; referenced by DjTitle_PickGraphicsBank. L3 pass: not reached by the 206 BGB replays; read
; in the organic runs of the core emulator (coverage/results/merged_state/cov.npz, first read in mode 1F); L3 owner:
; named after its reader DjTitle_PickGraphicsBank, which reads it here
DjTitle_PickGraphicsBank_Tbl622B::
    db $01, $02, $08


; ================================================================================================================
; Dj_LoadPresetTune
; Loads a preset tune: entry A of `Dj_PresetTuneTbl` (far pointers; 0 the blank tune at 29:6000, 1-4 the four
; factory songs) copied, $59 bytes, to `wSettingsPreset` and unpacked (`Dj_LoadTune_FromDE_Far`). Called by start
; menu 3: source 0 with song + 1, source 1 with 0.
; -- cross-references, generated from the code --
; Called by: Mode1F_State03_MenuPerformer
; Calls: Dj_LoadTune_FromDE_Far, Mem_CopyFromBank
; Writes: hFarcallAArg
; Takes the address of: wSettingsPreset
; ================================================================================================================
; C: L3 pass: not reached by the 206 BGB replays; executed in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz)
Dj_LoadPresetTune::
    ; 3-byte far pointers; the packed tune is $59 bytes.
    ld c, a                                       ; $622E
    sla a                                         ; $622F
    add c                                         ; $6231
    ld c, a                                       ; $6232
    ld b, $00                                     ; $6233
    ld hl, Dj_PresetTuneTbl                       ; $6235
    add hl, bc                                    ; $6238
    ld c, [hl]                                    ; $6239
    inc hl                                        ; $623A
    ld b, [hl]                                    ; $623B
    inc hl                                        ; $623C
    ld a, [hl]                                    ; $623D
    ld h, b                                       ; $623E
    ld l, c                                       ; $623F
    ld de, wSettingsPreset                        ; $6240
    ld bc, $0059                                  ; $6243
    call Mem_CopyFromBank                         ; $6246

    ; Unpacked into the editor's variables.
    ld de, wSettingsPreset                        ; $6249
    ldh [hFarcallAArg], a                         ; $624C
    farcall Dj_LoadTune_FromDE_Far                ; $624E
    ret                                           ; $6256



; ================================================================================================================
; Dj_PresetTuneTbl
; -- cross-references, generated from the code --
; Data: 15 bytes
; Shown on: mode $1F state $03 (D.J. - menu performer)
; Address taken by: Dj_LoadPresetTune
; ================================================================================================================
; C: auto: 15 bytes, bytes; referenced by Dj_LoadPresetTune. L3 pass: not reached by the 206 BGB replays; read in the
; organic runs of the core emulator (coverage/results/merged_state/cov.npz, first read in mode 1F); L3 owner: named
; after its reader Dj_LoadPresetTune, which reads it here
Dj_PresetTuneTbl::
    dwb DjPresetTune0_29_7C00
    dwb DjPresetTune1_29_7C59
    dwb DjPresetTune2_29_7D64
    dwb DjPresetTune3_29_7D0B
    dwb DjPresetTune4_29_7CB2


; ================================================================================================================
; DjEd_ApplyStepIncrement
; A = step: unless wTickFlag, subtracts wPerfStepIncrement, wrapping below 0 to C; new in this build.
; -- cross-references, generated from the code --
; Called by: DjEd_StepAndDrawPlayCursor
; Reads: wTickFlag
; Takes the address of: wPerfStepIncrement
; ================================================================================================================
; C: A = step: unless wTickFlag, subtracts wPerfStepIncrement, wrapping below 0 to C; new in this build; code read
DjEd_ApplyStepIncrement::
    ; The step is read before it moves on: one less.
    ld b, a                                       ; $6266
    ld a, [wTickFlag]                             ; $6267
    and a                                         ; $626A
    ld a, b                                       ; $626B
    jr nz, jr_005_6272                            ; $626C

    ld hl, wPerfStepIncrement                     ; $626E
    sub [hl]                                      ; $6271

    ; Below 0: the last step.
jr_005_6272:
    bit 7, a                                      ; $6272
    jr z, jr_005_6278                             ; $6274

    ld a, c                                       ; $6276
    dec a                                         ; $6277

    ; Past the end: step 0.
jr_005_6278:
    cp c                                          ; $6278
    jr c, jr_005_627c                             ; $6279

    xor a                                         ; $627B

jr_005_627c:
    ret                                           ; $627C



; ================================================================================================================
; DjS1_DrawAllValues
; D.J. editor, SOUND I page: draws every value.
; -- cross-references, generated from the code --
; Called by: Mode1F_State09_PageSound1
; Calls: DjEd_DrawEnvPeriodDigit, DjEd_DrawLengthDigit, DjEd_DrawLoopDigitsAndPrint, DjEd_DrawModDepthDigits,
;     DjEd_DrawModSpeedDigits, DjEd_DrawVolumeDigits
; Reads: wLoopLengths, wSound1DutyLen, wSound1Envelope, wSound1Modulation
; ================================================================================================================
; C
DjS1_DrawAllValues::
    ; The envelope.
    ld a, [wSound1Envelope + $2]                  ; $627D
    call DjEd_DrawVolumeDigits                    ; $6280
    ld a, [wSound1Envelope + $1]                  ; $6283
    call DjEd_DrawEnvPeriodDigit                  ; $6286

    ; Length and modulation.
    ld a, [wSound1DutyLen + $1]                   ; $6289
    call DjEd_DrawLengthDigit                     ; $628C
    ld a, [wSound1Modulation]                     ; $628F
    call DjEd_DrawModDepthDigits                  ; $6292

    ; Loop length.
    ld a, [wSound1Modulation + $1]                ; $6295
    call DjEd_DrawModSpeedDigits                  ; $6298
    ld a, [wLoopLengths]                          ; $629B
    call DjEd_DrawLoopDigitsAndPrint              ; $629E
    ret                                           ; $62A1



; ================================================================================================================
; DjS1_DrawModAndLoop
; D.J. editor, SOUND I page: the modulation and loop values.
; -- cross-references, generated from the code --
; Called by: Mode1F_State09_PageSound1
; Calls: DjEd_DrawLoopDigitsAndPrint, DjEd_DrawModDepthDigits, DjEd_DrawModSpeedDigits
; Reads: wLoopLengths, wSound1Modulation
; ================================================================================================================
; C
DjS1_DrawModAndLoop::
    ld a, [wSound1Modulation]                     ; $62A2
    call DjEd_DrawModDepthDigits                  ; $62A5
    ld a, [wSound1Modulation + $1]                ; $62A8
    call DjEd_DrawModSpeedDigits                  ; $62AB
    ld a, [wLoopLengths]                          ; $62AE
    call DjEd_DrawLoopDigitsAndPrint              ; $62B1
    ret                                           ; $62B4



; ================================================================================================================
; DjS1_Field00_Duty
; SOUND I field 0 (duty): A held, Down moves it on and Up back, 0-2 (`DjEd_StepValueA_DownRaises`); without A,
; Right: field 1; Down: field 8 (the loop length; this field is kept for the way back). Each frame it also syncs
; the page cursor (`DjS1_Field00_SyncCursor`), edits (`DjS1_Field00_Edit`) and draws its cursor
; (`DjS1_Field00_DrawCursor`).
; -- cross-references, generated from the code --
; Calls: DjS1_Field00_DrawCursor, DjS1_Field00_DrawMarker, DjS1_Field00_Edit, DjS1_Field00_SyncCursor
; Reads: hKeysNew, wSound1FieldCursor
; Writes: wSndCursorPopFrames, wSound1FieldCursor
; Listed in: DjS1_FieldTbl
; ================================================================================================================
; C: handler of the DjS1 field cursor value 0
DjS1_Field00_Duty::
    ; Cursor, value, drawing.
    call DjS1_Field00_SyncCursor                  ; $62B5
    call DjS1_Field00_Edit                        ; $62B8
    call DjS1_Field00_DrawCursor                  ; $62BB

    ; Right: the envelope.
    ldh a, [hKeysNew]                             ; $62BE
    bit PADB_RIGHT, a                             ; $62C0
    jr z, jr_005_62d8                             ; $62C2

    ui_sfx $01                                    ; $62C4
    call DjS1_Field00_DrawMarker                  ; $62CB
    ld a, $01                                     ; $62CE
    ld [wSound1FieldCursor], a                    ; $62D0
    xor a                                         ; $62D3
    ld [wSndCursorPopFrames], a                   ; $62D4
    ret                                           ; $62D7


    ; Down: the loop length; this field is remembered for the way back.
jr_005_62d8:
    bit 7, a                                      ; $62D8
    ret z                                         ; $62DA

    ui_sfx $01                                    ; $62DB
    call DjS1_Field00_DrawMarker                  ; $62E2
    ld a, [wSound1FieldCursor]                    ; $62E5
    ld [wSound1FieldCursor + $2], a               ; $62E8
    ld a, $08                                     ; $62EB
    ld [wSound1FieldCursor], a                    ; $62ED
    xor a                                         ; $62F0
    ld [wSndCursorPopFrames], a                   ; $62F1
    ret                                           ; $62F4



; ================================================================================================================
; DjS1_Field00_SyncCursor
; D.J. editor (mode $1F), SOUND I page, field $00: moves the page cursor onto the field (one of three handlers per
; field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS1_Field00_Duty
; Calls: Vram_WriteByteSafe
; Reads: wSound1FieldCursor
; Takes the address of: wSound1FieldCursor
; ================================================================================================================
; C
DjS1_Field00_SyncCursor::
    ; Only when the field has just been entered.
    ld a, [wSound1FieldCursor]                    ; $62F5
    ld hl, wSound1FieldCursor + $1                ; $62F8
    cp [hl]                                       ; $62FB
    ret z                                         ; $62FC

    ; The three choices of the column in their open form.
    ld [hl], a                                    ; $62FD
    ld a, $51                                     ; $62FE
    ld hl, $9861                                  ; $6300
    call Vram_WriteByteSafe                       ; $6303
    ld a, $51                                     ; $6306
    ld hl, $9881                                  ; $6308
    call Vram_WriteByteSafe                       ; $630B
    ld a, $51                                     ; $630E
    ld hl, $98a1                                  ; $6310
    call Vram_WriteByteSafe                       ; $6313
    ret                                           ; $6316



; ================================================================================================================
; DjS1_Field00_Edit
; D.J. editor (mode $1F), SOUND I page, field $00: edits the field value with the keys and redraws it (one of
; three handlers per field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS1_Field00_Duty
; Calls: DjEd_StepValueA_DownRaises
; Reads: wSound1DutyLen
; Takes the address of: wSound1DutyLen
; ================================================================================================================
; C
DjS1_Field00_Edit::
    ld a, [wSound1DutyLen]                        ; $6317
    ld bc, $0002                                  ; $631A
    call DjEd_StepValueA_DownRaises               ; $631D
    ld hl, wSound1DutyLen                         ; $6320
    cp [hl]                                       ; $6323
    ret z                                         ; $6324

    ld [hl], a                                    ; $6325
    ret                                           ; $6326



; ================================================================================================================
; DjS1_Field00_DrawCursor
; D.J. editor (mode $1F), SOUND I page, field $00: draws the cursor on the field (one of three handlers per field,
; from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS1_Field00_Duty
; Calls: DjEd_DrawFieldCursor, Oam_AddMeta_B01_5D2B
; Reads: hFrameCounter, wSound1DutyLen
; ================================================================================================================
; C
DjS1_Field00_DrawCursor::
    ; The frame of the field.
    ld bc, $051c                                  ; $6327
    ld a, $92                                     ; $632A
    call DjEd_DrawFieldCursor                     ; $632C

    ; 16 frames in 32: the hand beside the current choice, 8 pixels per choice.
    ldh a, [hFrameCounter]                        ; $632F
    bit 4, a                                      ; $6331
    ret z                                         ; $6333

    ld a, [wSound1DutyLen]                        ; $6334
    swap a                                        ; $6337
    srl a                                         ; $6339
    add $20                                       ; $633B
    ld c, a                                       ; $633D
    ld b, $09                                     ; $633E
    ld a, $79                                     ; $6340
    call Oam_AddMeta_B01_5D2B                     ; $6342
    ret                                           ; $6345



; ================================================================================================================
; DjS1_Field00_DrawMarker
; D.J. editor (mode $1F), SOUND I page: C from the code: draws the SOUND I duty marker (tile $C9 in the row of
; wSound1DutyLen).
; -- cross-references, generated from the code --
; Called by: DjS1_Field00_Duty
; Calls: Vram_WriteByteSafe
; Reads: wSound1DutyLen
; ================================================================================================================
; C: L3 pass: no organic run reached it (BGB replays, BGB scenarios, core organic runs); C from the code: draws the
; SOUND I duty marker (tile $C9 in the row of wSound1DutyLen)
DjS1_Field00_DrawMarker::
    ld a, [wSound1DutyLen]                        ; $6346
    swap a                                        ; $6349
    sla a                                         ; $634B
    ld c, a                                       ; $634D
    ld b, $00                                     ; $634E
    ld hl, $9861                                  ; $6350
    add hl, bc                                    ; $6353
    ld a, $c9                                     ; $6354
    call Vram_WriteByteSafe                       ; $6356
    ret                                           ; $6359



; ================================================================================================================
; DjS1_Field01_EnvDir
; SOUND I field 1 (env dir): A held, Down moves it on and Up back, 0-1 (`DjEd_StepValueA_DownRaises`); without A,
; Left: field 0; Right: field 2; Down: field 8 (the loop length; this field is kept for the way back). Each frame
; it also syncs the page cursor (`DjS1_Field01_SyncCursor`), edits (`DjS1_Field01_Edit`) and draws its cursor
; (`DjS1_Field01_DrawCursor`).
; -- cross-references, generated from the code --
; Calls: DjS1_Field01_DrawCursor, DjS1_Field01_Edit, DjS1_Field01_SyncCursor
; Reads: hKeysNew, wSound1FieldCursor
; Writes: wSndCursorPopFrames, wSound1FieldCursor
; Listed in: DjS1_FieldTbl
; ================================================================================================================
; C: handler of the DjS1 field cursor value 1
DjS1_Field01_EnvDir::
    ; Cursor, value, drawing.
    call DjS1_Field01_SyncCursor                  ; $635A
    call DjS1_Field01_Edit                        ; $635D
    call DjS1_Field01_DrawCursor                  ; $6360

    ; Left: the field before.
    ldh a, [hKeysNew]                             ; $6363
    bit PADB_LEFT, a                              ; $6365
    jr z, jr_005_637a                             ; $6367

    ui_sfx $01                                    ; $6369
    ld a, $00                                     ; $6370
    ld [wSound1FieldCursor], a                    ; $6372
    xor a                                         ; $6375
    ld [wSndCursorPopFrames], a                   ; $6376
    ret                                           ; $6379


    ; Right: the field after.
jr_005_637a:
    bit 4, a                                      ; $637A
    jr z, jr_005_638b                             ; $637C

    ui_sfx $01                                    ; $637E
    ld a, $02                                     ; $6385
    ld [wSound1FieldCursor], a                    ; $6387
    ret                                           ; $638A


    ; Down: the loop length; this field is remembered for the way back.
jr_005_638b:
    bit 7, a                                      ; $638B
    ret z                                         ; $638D

    ui_sfx $01                                    ; $638E
    ld a, [wSound1FieldCursor]                    ; $6395
    ld [wSound1FieldCursor + $2], a               ; $6398
    ld a, $08                                     ; $639B
    ld [wSound1FieldCursor], a                    ; $639D
    xor a                                         ; $63A0
    ld [wSndCursorPopFrames], a                   ; $63A1
    ret                                           ; $63A4



; ================================================================================================================
; DjS1_Field01_SyncCursor
; D.J. editor (mode $1F), SOUND I page, field $01: moves the page cursor onto the field (one of three handlers per
; field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS1_Field01_EnvDir
; Reads: wSound1FieldCursor
; Takes the address of: wSound1FieldCursor
; ================================================================================================================
; C
DjS1_Field01_SyncCursor::
    ld a, [wSound1FieldCursor]                    ; $63A5
    ld hl, wSound1FieldCursor + $1                ; $63A8
    cp [hl]                                       ; $63AB
    ret z                                         ; $63AC

    ld [hl], a                                    ; $63AD
    ret                                           ; $63AE



; ================================================================================================================
; DjS1_Field01_Edit
; D.J. editor (mode $1F), SOUND I page, field $01: edits the field value with the keys and redraws it (one of
; three handlers per field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS1_Field01_EnvDir
; Calls: DjEd_StepValueA_DownRaises, Vram_WriteByteSafe
; Reads: wSound1Envelope
; Takes the address of: wSound1Envelope
; ================================================================================================================
; C
DjS1_Field01_Edit::
    ld a, [wSound1Envelope]                       ; $63AF
    ld bc, $0001                                  ; $63B2
    call DjEd_StepValueA_DownRaises               ; $63B5
    ld hl, wSound1Envelope                        ; $63B8
    cp [hl]                                       ; $63BB
    ret z                                         ; $63BC

    ld [hl], a                                    ; $63BD
    ld hl, $9884                                  ; $63BE
    add $da                                       ; $63C1
    call Vram_WriteByteSafe                       ; $63C3
    ret                                           ; $63C6



; ================================================================================================================
; DjS1_Field01_DrawCursor
; D.J. editor (mode $1F), SOUND I page, field $01: draws the cursor on the field (one of three handlers per field,
; from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS1_Field01_EnvDir
; Calls: DjEd_DrawFieldCursor, Oam_AddMeta_B01_5D2B
; Reads: hFrameCounter, wSound1Envelope
; ================================================================================================================
; C
DjS1_Field01_DrawCursor::
    ; The frame of the field.
    ld bc, $1c1c                                  ; $63C7
    ld a, $95                                     ; $63CA
    call DjEd_DrawFieldCursor                     ; $63CC

    ; 16 frames in 32: the hand beside the current choice, 4 pixels per choice.
    ldh a, [hFrameCounter]                        ; $63CF
    bit 4, a                                      ; $63D1
    ret z                                         ; $63D3

    ld a, [wSound1Envelope]                       ; $63D4
    sla a                                         ; $63D7
    sla a                                         ; $63D9
    add $26                                       ; $63DB
    ld c, a                                       ; $63DD
    ld b, $22                                     ; $63DE
    ld a, $78                                     ; $63E0
    call Oam_AddMeta_B01_5D2B                     ; $63E2
    ret                                           ; $63E5



; ================================================================================================================
; DjS1_Field02_Volume
; SOUND I field 2 (volume): A held, Up raises it and Down lowers it, 0-15 (`DjEd_StepValueA_UpRaises`); without A,
; Left: field 1; Right: field 3; Down: field 8 (the loop length; this field is kept for the way back). Each frame
; it also syncs the page cursor (`DjS1_Field02_SyncCursor`), edits (`DjS1_Field02_Edit`) and draws its cursor
; (`DjS1_Field02_DrawCursor`).
; -- cross-references, generated from the code --
; Calls: DjS1_Field02_DrawCursor, DjS1_Field02_Edit, DjS1_Field02_SyncCursor
; Reads: hKeysNew, wSound1FieldCursor
; Writes: wSndCursorPopFrames, wSound1FieldCursor
; Listed in: DjS1_FieldTbl
; ================================================================================================================
; C: handler of the DjS1 field cursor value 2
DjS1_Field02_Volume::
    ; Cursor, value, drawing.
    call DjS1_Field02_SyncCursor                  ; $63E6
    call DjS1_Field02_Edit                        ; $63E9
    call DjS1_Field02_DrawCursor                  ; $63EC

    ; Left: the field before.
    ldh a, [hKeysNew]                             ; $63EF
    bit PADB_LEFT, a                              ; $63F1
    jr z, jr_005_6402                             ; $63F3

    ui_sfx $01                                    ; $63F5
    ld a, $01                                     ; $63FC
    ld [wSound1FieldCursor], a                    ; $63FE
    ret                                           ; $6401


    ; Right: the field after.
jr_005_6402:
    bit 4, a                                      ; $6402
    jr z, jr_005_6413                             ; $6404

    ui_sfx $01                                    ; $6406
    ld a, $03                                     ; $640D
    ld [wSound1FieldCursor], a                    ; $640F
    ret                                           ; $6412


    ; Down: the loop length; this field is remembered for the way back.
jr_005_6413:
    bit 7, a                                      ; $6413
    ret z                                         ; $6415

    ui_sfx $01                                    ; $6416
    ld a, [wSound1FieldCursor]                    ; $641D
    ld [wSound1FieldCursor + $2], a               ; $6420
    ld a, $08                                     ; $6423
    ld [wSound1FieldCursor], a                    ; $6425
    xor a                                         ; $6428
    ld [wSndCursorPopFrames], a                   ; $6429
    ret                                           ; $642C



; ================================================================================================================
; DjS1_Field02_SyncCursor
; D.J. editor (mode $1F), SOUND I page, field $02: moves the page cursor onto the field (one of three handlers per
; field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS1_Field02_Volume
; Reads: wSound1FieldCursor
; Takes the address of: wSound1FieldCursor
; ================================================================================================================
; C
DjS1_Field02_SyncCursor::
    ld a, [wSound1FieldCursor]                    ; $642D
    ld hl, wSound1FieldCursor + $1                ; $6430
    cp [hl]                                       ; $6433
    ret z                                         ; $6434

    ld [hl], a                                    ; $6435
    ret                                           ; $6436



; ================================================================================================================
; DjS1_Field02_Edit
; D.J. editor (mode $1F), SOUND I page, field $02: edits the field value with the keys and redraws it (one of
; three handlers per field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS1_Field02_Volume
; Calls: DjEd_StepValueA_UpRaises
; Reads: wSound1Envelope
; Takes the address of: wSound1Envelope
; ================================================================================================================
; C
DjS1_Field02_Edit::
    ld a, [wSound1Envelope + $2]                  ; $6437
    ld bc, $000f                                  ; $643A
    call DjEd_StepValueA_UpRaises                 ; $643D
    ld hl, wSound1Envelope + $2                   ; $6440
    cp [hl]                                       ; $6443
    ret z                                         ; $6444

    ld [hl], a                                    ; $6445
    ret                                           ; $6446



; ================================================================================================================
; DjS1_Field02_DrawCursor
; D.J. editor (mode $1F), SOUND I page, field $02: draws the cursor on the field (one of three handlers per field,
; from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS1_Field02_Volume
; Calls: DjEd_DrawFieldCursor, Oam_AddMeta_B01_5D2B
; Reads: hFrameCounter
; ================================================================================================================
; C
DjS1_Field02_DrawCursor::
    ld bc, $1c1c                                  ; $6447
    ld a, $95                                     ; $644A
    call DjEd_DrawFieldCursor                     ; $644C
    ldh a, [hFrameCounter]                        ; $644F
    bit 4, a                                      ; $6451
    ret z                                         ; $6453

    ld bc, $312c                                  ; $6454
    ld a, $7d                                     ; $6457
    call Oam_AddMeta_B01_5D2B                     ; $6459
    ret                                           ; $645C



; ================================================================================================================
; DjS1_Field03_EnvPeriod
; SOUND I field 3 (env period): A held, Up raises it and Down lowers it, 0-7 (`DjEd_StepValueA_UpRaises`); without
; A, Left: field 2; Right: field 4; Down: field 8 (the loop length; this field is kept for the way back). Each
; frame it also syncs the page cursor (`DjS1_Field03_SyncCursor`), edits (`DjS1_Field03_Edit`) and draws its
; cursor (`DjS1_Field03_DrawCursor`).
; -- cross-references, generated from the code --
; Calls: DjS1_Field03_DrawCursor, DjS1_Field03_Edit, DjS1_Field03_SyncCursor
; Reads: hKeysNew, wSound1FieldCursor
; Writes: wSndCursorPopFrames, wSound1FieldCursor
; Listed in: DjS1_FieldTbl
; ================================================================================================================
; C: handler of the DjS1 field cursor value 3
DjS1_Field03_EnvPeriod::
    ; Cursor, value, drawing.
    call DjS1_Field03_SyncCursor                  ; $645D
    call DjS1_Field03_Edit                        ; $6460
    call DjS1_Field03_DrawCursor                  ; $6463

    ; Left: the field before.
    ldh a, [hKeysNew]                             ; $6466
    bit PADB_LEFT, a                              ; $6468
    jr z, jr_005_6479                             ; $646A

    ui_sfx $01                                    ; $646C
    ld a, $02                                     ; $6473
    ld [wSound1FieldCursor], a                    ; $6475
    ret                                           ; $6478


    ; Right: the field after.
jr_005_6479:
    bit 4, a                                      ; $6479
    jr z, jr_005_648a                             ; $647B

    ui_sfx $01                                    ; $647D
    ld a, $04                                     ; $6484
    ld [wSound1FieldCursor], a                    ; $6486
    ret                                           ; $6489


    ; Down: the loop length; this field is remembered for the way back.
jr_005_648a:
    bit 7, a                                      ; $648A
    ret z                                         ; $648C

    ui_sfx $01                                    ; $648D
    ld a, [wSound1FieldCursor]                    ; $6494
    ld [wSound1FieldCursor + $2], a               ; $6497
    ld a, $08                                     ; $649A
    ld [wSound1FieldCursor], a                    ; $649C
    xor a                                         ; $649F
    ld [wSndCursorPopFrames], a                   ; $64A0
    ret                                           ; $64A3



; ================================================================================================================
; DjS1_Field03_SyncCursor
; D.J. editor (mode $1F), SOUND I page, field $03: moves the page cursor onto the field (one of three handlers per
; field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS1_Field03_EnvPeriod
; Reads: wSound1FieldCursor
; Takes the address of: wSound1FieldCursor
; ================================================================================================================
; C
DjS1_Field03_SyncCursor::
    ld a, [wSound1FieldCursor]                    ; $64A4
    ld hl, wSound1FieldCursor + $1                ; $64A7
    cp [hl]                                       ; $64AA
    ret z                                         ; $64AB

    ld [hl], a                                    ; $64AC
    ret                                           ; $64AD



; ================================================================================================================
; DjS1_Field03_Edit
; D.J. editor (mode $1F), SOUND I page, field $03: edits the field value with the keys and redraws it (one of
; three handlers per field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS1_Field03_EnvPeriod
; Calls: DjEd_StepValueA_UpRaises
; Reads: wSound1Envelope
; Takes the address of: wSound1Envelope
; ================================================================================================================
; C
DjS1_Field03_Edit::
    ld a, [wSound1Envelope + $1]                  ; $64AE
    ld bc, $0007                                  ; $64B1
    call DjEd_StepValueA_UpRaises                 ; $64B4
    ld hl, wSound1Envelope + $1                   ; $64B7
    cp [hl]                                       ; $64BA
    ret z                                         ; $64BB

    ld [hl], a                                    ; $64BC
    ret                                           ; $64BD



; ================================================================================================================
; DjS1_Field03_DrawCursor
; D.J. editor (mode $1F), SOUND I page, field $03: draws the cursor on the field (one of three handlers per field,
; from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS1_Field03_EnvPeriod
; Calls: DjEd_DrawFieldCursor, Oam_AddMeta_B01_5D2B
; Reads: hFrameCounter
; ================================================================================================================
; C
DjS1_Field03_DrawCursor::
    ld bc, $1c1c                                  ; $64BE
    ld a, $95                                     ; $64C1
    call DjEd_DrawFieldCursor                     ; $64C3
    ldh a, [hFrameCounter]                        ; $64C6
    bit 4, a                                      ; $64C8
    ret z                                         ; $64CA

    ld bc, $422c                                  ; $64CB
    ld a, $7d                                     ; $64CE
    call Oam_AddMeta_B01_5D2B                     ; $64D0
    ret                                           ; $64D3



; ================================================================================================================
; DjS1_Field04_Length
; SOUND I field 4 (length): A held, Up raises it and Down lowers it, 0-9 (`DjEd_StepValueA_UpRaises`); without A,
; Left: field 3; Right: field 5; Down: field 8 (the loop length; this field is kept for the way back). Each frame
; it also syncs the page cursor (`DjS1_Field04_SyncCursor`), edits (`DjS1_Field04_Edit`) and draws its cursor
; (`DjS1_Field04_DrawCursor`).
; -- cross-references, generated from the code --
; Calls: DjS1_Field04_DrawCursor, DjS1_Field04_Edit, DjS1_Field04_SyncCursor
; Reads: hKeysNew, wSound1FieldCursor
; Writes: wSndCursorPopFrames, wSound1FieldCursor
; Listed in: DjS1_FieldTbl
; ================================================================================================================
; C: handler of the DjS1 field cursor value 4
DjS1_Field04_Length::
    ; Cursor, value, drawing.
    call DjS1_Field04_SyncCursor                  ; $64D4
    call DjS1_Field04_Edit                        ; $64D7
    call DjS1_Field04_DrawCursor                  ; $64DA

    ; Left: the field before.
    ldh a, [hKeysNew]                             ; $64DD
    bit PADB_LEFT, a                              ; $64DF
    jr z, jr_005_64f0                             ; $64E1

    ui_sfx $01                                    ; $64E3
    ld a, $03                                     ; $64EA
    ld [wSound1FieldCursor], a                    ; $64EC
    ret                                           ; $64EF


    ; Right: the field after.
jr_005_64f0:
    bit 4, a                                      ; $64F0
    jr z, jr_005_6505                             ; $64F2

    ui_sfx $01                                    ; $64F4
    ld a, $05                                     ; $64FB
    ld [wSound1FieldCursor], a                    ; $64FD
    xor a                                         ; $6500
    ld [wSndCursorPopFrames], a                   ; $6501
    ret                                           ; $6504


    ; Down: the loop length; this field is remembered for the way back.
jr_005_6505:
    bit 7, a                                      ; $6505
    ret z                                         ; $6507

    ui_sfx $01                                    ; $6508
    ld a, [wSound1FieldCursor]                    ; $650F
    ld [wSound1FieldCursor + $2], a               ; $6512
    ld a, $08                                     ; $6515
    ld [wSound1FieldCursor], a                    ; $6517
    xor a                                         ; $651A
    ld [wSndCursorPopFrames], a                   ; $651B
    ret                                           ; $651E



; ================================================================================================================
; DjS1_Field04_SyncCursor
; D.J. editor (mode $1F), SOUND I page, field $04: moves the page cursor onto the field (one of three handlers per
; field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS1_Field04_Length
; Reads: wSound1FieldCursor
; Takes the address of: wSound1FieldCursor
; ================================================================================================================
; C
DjS1_Field04_SyncCursor::
    ld a, [wSound1FieldCursor]                    ; $651F
    ld hl, wSound1FieldCursor + $1                ; $6522
    cp [hl]                                       ; $6525
    ret z                                         ; $6526

    ld [hl], a                                    ; $6527
    ret                                           ; $6528



; ================================================================================================================
; DjS1_Field04_Edit
; D.J. editor (mode $1F), SOUND I page, field $04: edits the field value with the keys and redraws it (one of
; three handlers per field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS1_Field04_Length
; Calls: DjEd_StepValueA_UpRaises
; Reads: wSound1DutyLen
; Takes the address of: wSound1DutyLen
; ================================================================================================================
; C
DjS1_Field04_Edit::
    ld a, [wSound1DutyLen + $1]                   ; $6529
    ld bc, $0009                                  ; $652C
    call DjEd_StepValueA_UpRaises                 ; $652F
    ld hl, wSound1DutyLen + $1                    ; $6532
    cp [hl]                                       ; $6535
    ret z                                         ; $6536

    ld [hl], a                                    ; $6537
    ret                                           ; $6538



; ================================================================================================================
; DjS1_Field04_DrawCursor
; D.J. editor (mode $1F), SOUND I page, field $04: draws the cursor on the field (one of three handlers per field,
; from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS1_Field04_Length
; Calls: DjEd_DrawFieldCursor, Oam_AddMeta_B01_5D2B
; Reads: hFrameCounter
; ================================================================================================================
; C
DjS1_Field04_DrawCursor::
    ld bc, $1c1c                                  ; $6539
    ld a, $95                                     ; $653C
    call DjEd_DrawFieldCursor                     ; $653E
    ldh a, [hFrameCounter]                        ; $6541
    bit 4, a                                      ; $6543
    ret z                                         ; $6545

    ld bc, $5a2a                                  ; $6546
    ld a, $7d                                     ; $6549
    call Oam_AddMeta_B01_5D2B                     ; $654B
    ret                                           ; $654E



; ================================================================================================================
; DjS1_Field05_ModDepth
; SOUND I field 5 (mod depth): A held, Up raises it and Down lowers it, 0-99 (`DjEd_StepValueA_UpRaises`); without
; A, Left: field 4; Right: field 6; Down: field 8 (the loop length; this field is kept for the way back). Each
; frame it also syncs the page cursor (`DjS1_Field05_SyncCursor`), edits (`DjS1_Field05_Edit`) and draws its
; cursor (`DjS1_Field05_DrawCursor`).
; -- cross-references, generated from the code --
; Calls: DjS1_Field05_DrawCursor, DjS1_Field05_Edit, DjS1_Field05_SyncCursor
; Reads: hKeysNew, wSound1FieldCursor
; Writes: wSndCursorPopFrames, wSound1FieldCursor
; Listed in: DjS1_FieldTbl
; ================================================================================================================
; C: handler of the DjS1 field cursor value 5
DjS1_Field05_ModDepth::
    ; Cursor, value, drawing.
    call DjS1_Field05_SyncCursor                  ; $654F
    call DjS1_Field05_Edit                        ; $6552
    call DjS1_Field05_DrawCursor                  ; $6555

    ; Left: the field before.
    ldh a, [hKeysNew]                             ; $6558
    bit PADB_LEFT, a                              ; $655A
    jr z, jr_005_656f                             ; $655C

    ui_sfx $01                                    ; $655E
    ld a, $04                                     ; $6565
    ld [wSound1FieldCursor], a                    ; $6567
    xor a                                         ; $656A
    ld [wSndCursorPopFrames], a                   ; $656B
    ret                                           ; $656E


    ; Right: the field after.
jr_005_656f:
    bit 4, a                                      ; $656F
    jr z, jr_005_6580                             ; $6571

    ui_sfx $01                                    ; $6573
    ld a, $06                                     ; $657A
    ld [wSound1FieldCursor], a                    ; $657C
    ret                                           ; $657F


    ; Down: the loop length; this field is remembered for the way back.
jr_005_6580:
    bit 7, a                                      ; $6580
    ret z                                         ; $6582

    ui_sfx $01                                    ; $6583
    ld a, [wSound1FieldCursor]                    ; $658A
    ld [wSound1FieldCursor + $2], a               ; $658D
    ld a, $08                                     ; $6590
    ld [wSound1FieldCursor], a                    ; $6592
    xor a                                         ; $6595
    ld [wSndCursorPopFrames], a                   ; $6596
    ret                                           ; $6599



; ================================================================================================================
; DjS1_Field05_SyncCursor
; D.J. editor (mode $1F), SOUND I page, field $05: moves the page cursor onto the field (one of three handlers per
; field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS1_Field05_ModDepth
; Reads: wSound1FieldCursor
; Takes the address of: wSound1FieldCursor
; ================================================================================================================
; C
DjS1_Field05_SyncCursor::
    ld a, [wSound1FieldCursor]                    ; $659A
    ld hl, wSound1FieldCursor + $1                ; $659D
    cp [hl]                                       ; $65A0
    ret z                                         ; $65A1

    ld [hl], a                                    ; $65A2
    ret                                           ; $65A3



; ================================================================================================================
; DjS1_Field05_Edit
; D.J. editor (mode $1F), SOUND I page, field $05: edits the field value with the keys and redraws it (one of
; three handlers per field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS1_Field05_ModDepth
; Calls: DjEd_StepValueA_UpRaises
; Reads: wSound1Modulation
; Writes: wSound1Modulation
; ================================================================================================================
; C
DjS1_Field05_Edit::
    ld a, [wSound1Modulation]                     ; $65A4
    ld bc, $0063                                  ; $65A7
    call DjEd_StepValueA_UpRaises                 ; $65AA
    ld [wSound1Modulation], a                     ; $65AD
    ret                                           ; $65B0



; ================================================================================================================
; DjS1_Field05_DrawCursor
; D.J. editor (mode $1F), SOUND I page, field $05: draws the cursor on the field (one of three handlers per field,
; from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS1_Field05_ModDepth
; Calls: DjEd_DrawFieldCursor, Oam_AddMeta_B01_5D2B
; Reads: hFrameCounter
; ================================================================================================================
; C
DjS1_Field05_DrawCursor::
    ld bc, $661c                                  ; $65B1
    ld a, $98                                     ; $65B4
    call DjEd_DrawFieldCursor                     ; $65B6
    ldh a, [hFrameCounter]                        ; $65B9
    bit 4, a                                      ; $65BB
    ret z                                         ; $65BD

    ld bc, $6e2c                                  ; $65BE
    ld a, $7d                                     ; $65C1
    call Oam_AddMeta_B01_5D2B                     ; $65C3
    ret                                           ; $65C6



; ================================================================================================================
; DjS1_Field06_ModSpeed
; SOUND I field 6 (mod speed): A held, Up raises it and Down lowers it, 0-99 (`DjEd_StepValueA_UpRaises`); without
; A, Left: field 5; Right: field 7; Down: field 8 (the loop length; this field is kept for the way back). Each
; frame it also syncs the page cursor (`DjS1_Field06_SyncCursor`), edits (`DjS1_Field06_Edit`) and draws its
; cursor (`DjS1_Field06_DrawCursor`).
; -- cross-references, generated from the code --
; Calls: DjS1_Field06_DrawCursor, DjS1_Field06_Edit, DjS1_Field06_SyncCursor
; Reads: hKeysNew, wSound1FieldCursor
; Writes: wSndCursorPopFrames, wSound1FieldCursor
; Listed in: DjS1_FieldTbl
; ================================================================================================================
; C: handler of the DjS1 field cursor value 6
DjS1_Field06_ModSpeed::
    ; Cursor, value, drawing.
    call DjS1_Field06_SyncCursor                  ; $65C7
    call DjS1_Field06_Edit                        ; $65CA
    call DjS1_Field06_DrawCursor                  ; $65CD

    ; Left: the field before.
    ldh a, [hKeysNew]                             ; $65D0
    bit PADB_LEFT, a                              ; $65D2
    jr z, jr_005_65e3                             ; $65D4

    ui_sfx $01                                    ; $65D6
    ld a, $05                                     ; $65DD
    ld [wSound1FieldCursor], a                    ; $65DF
    ret                                           ; $65E2


    ; Right: the field after.
jr_005_65e3:
    bit 4, a                                      ; $65E3
    jr z, jr_005_65f4                             ; $65E5

    ui_sfx $01                                    ; $65E7
    ld a, $07                                     ; $65EE
    ld [wSound1FieldCursor], a                    ; $65F0
    ret                                           ; $65F3


    ; Down: the loop length; this field is remembered for the way back.
jr_005_65f4:
    bit 7, a                                      ; $65F4
    ret z                                         ; $65F6

    ui_sfx $01                                    ; $65F7
    ld a, [wSound1FieldCursor]                    ; $65FE
    ld [wSound1FieldCursor + $2], a               ; $6601
    ld a, $08                                     ; $6604
    ld [wSound1FieldCursor], a                    ; $6606
    xor a                                         ; $6609
    ld [wSndCursorPopFrames], a                   ; $660A
    ret                                           ; $660D



; ================================================================================================================
; DjS1_Field06_SyncCursor
; D.J. editor (mode $1F), SOUND I page, field $06: moves the page cursor onto the field (one of three handlers per
; field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS1_Field06_ModSpeed
; Reads: wSound1FieldCursor
; Takes the address of: wSound1FieldCursor
; ================================================================================================================
; C
DjS1_Field06_SyncCursor::
    ld a, [wSound1FieldCursor]                    ; $660E
    ld hl, wSound1FieldCursor + $1                ; $6611
    cp [hl]                                       ; $6614
    ret z                                         ; $6615

    ld [hl], a                                    ; $6616
    ret                                           ; $6617



; ================================================================================================================
; DjS1_Field06_Edit
; D.J. editor (mode $1F), SOUND I page, field $06: edits the field value with the keys and redraws it (one of
; three handlers per field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS1_Field06_ModSpeed
; Calls: DjEd_StepValueA_UpRaises
; Reads: wSound1Modulation
; Writes: wSound1Modulation
; ================================================================================================================
; C
DjS1_Field06_Edit::
    ld a, [wSound1Modulation + $1]                ; $6618
    ld bc, $0063                                  ; $661B
    call DjEd_StepValueA_UpRaises                 ; $661E
    ld [wSound1Modulation + $1], a                ; $6621
    ret                                           ; $6624



; ================================================================================================================
; DjS1_Field06_DrawCursor
; D.J. editor (mode $1F), SOUND I page, field $06: draws the cursor on the field (one of three handlers per field,
; from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS1_Field06_ModSpeed
; Calls: DjEd_DrawFieldCursor, Oam_AddMeta_B01_5D2B
; Reads: hFrameCounter
; ================================================================================================================
; C
DjS1_Field06_DrawCursor::
    ld bc, $661c                                  ; $6625
    ld a, $98                                     ; $6628
    call DjEd_DrawFieldCursor                     ; $662A
    ldh a, [hFrameCounter]                        ; $662D
    bit 4, a                                      ; $662F
    ret z                                         ; $6631

    ld bc, $802c                                  ; $6632
    ld a, $7d                                     ; $6635
    call Oam_AddMeta_B01_5D2B                     ; $6637
    ret                                           ; $663A



; ================================================================================================================
; DjS1_Field07_ModMode
; SOUND I field 7 (mod mode): A held, Down moves it on and Up back, 0-2 (`DjEd_StepValueA_DownRaises`); without A,
; Left: field 6; Down: field 8 (the loop length; this field is kept for the way back). Each frame it also syncs
; the page cursor (`DjS1_Field07_SyncCursor`), edits (`DjS1_Field07_Edit`) and draws its cursor
; (`DjS1_Field07_DrawCursor`).
; -- cross-references, generated from the code --
; Calls: DjS1_Field07_DrawCursor, DjS1_Field07_DrawMarker, DjS1_Field07_Edit, DjS1_Field07_SyncCursor
; Reads: hKeysNew, wSound1FieldCursor
; Writes: wSndCursorPopFrames, wSound1FieldCursor
; Listed in: DjS1_FieldTbl
; ================================================================================================================
; C: handler of the DjS1 field cursor value 7
DjS1_Field07_ModMode::
    ; Cursor, value, drawing.
    call DjS1_Field07_SyncCursor                  ; $663B
    call DjS1_Field07_Edit                        ; $663E
    call DjS1_Field07_DrawCursor                  ; $6641

    ; Left: the field before.
    ldh a, [hKeysNew]                             ; $6644
    bit PADB_LEFT, a                              ; $6646
    jr z, jr_005_665a                             ; $6648

    ui_sfx $01                                    ; $664A
    call DjS1_Field07_DrawMarker                  ; $6651
    ld a, $06                                     ; $6654
    ld [wSound1FieldCursor], a                    ; $6656
    ret                                           ; $6659


    ; Down: the loop length; this field is remembered for the way back.
jr_005_665a:
    bit 7, a                                      ; $665A
    ret z                                         ; $665C

    ui_sfx $01                                    ; $665D
    call DjS1_Field07_DrawMarker                  ; $6664
    ld a, [wSound1FieldCursor]                    ; $6667
    ld [wSound1FieldCursor + $2], a               ; $666A
    ld a, $08                                     ; $666D
    ld [wSound1FieldCursor], a                    ; $666F
    xor a                                         ; $6672
    ld [wSndCursorPopFrames], a                   ; $6673
    ret                                           ; $6676



; ================================================================================================================
; DjS1_Field07_SyncCursor
; D.J. editor (mode $1F), SOUND I page, field $07: moves the page cursor onto the field (one of three handlers per
; field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS1_Field07_ModMode
; Calls: Vram_WriteByteSafe
; Reads: wSound1FieldCursor
; Takes the address of: wSound1FieldCursor
; ================================================================================================================
; C
DjS1_Field07_SyncCursor::
    ; Only when the field has just been entered.
    ld a, [wSound1FieldCursor]                    ; $6677
    ld hl, wSound1FieldCursor + $1                ; $667A
    cp [hl]                                       ; $667D
    ret z                                         ; $667E

    ; The three choices of the column in their open form.
    ld [hl], a                                    ; $667F
    ld a, $55                                     ; $6680
    ld hl, $9871                                  ; $6682
    call Vram_WriteByteSafe                       ; $6685
    ld a, $55                                     ; $6688
    ld hl, $9891                                  ; $668A
    call Vram_WriteByteSafe                       ; $668D
    ld a, $55                                     ; $6690
    ld hl, $98b1                                  ; $6692
    call Vram_WriteByteSafe                       ; $6695
    ret                                           ; $6698



; ================================================================================================================
; DjS1_Field07_Edit
; D.J. editor (mode $1F), SOUND I page, field $07: edits the field value with the keys and redraws it (one of
; three handlers per field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS1_Field07_ModMode
; Calls: DjEd_StepValueA_DownRaises
; Reads: wSound1Modulation
; Writes: wSound1Modulation
; ================================================================================================================
; C
DjS1_Field07_Edit::
    ld a, [wSound1Modulation + $2]                ; $6699
    ld bc, $0002                                  ; $669C
    call DjEd_StepValueA_DownRaises               ; $669F
    ld [wSound1Modulation + $2], a                ; $66A2
    ret                                           ; $66A5



; ================================================================================================================
; DjS1_Field07_DrawCursor
; D.J. editor (mode $1F), SOUND I page, field $07: draws the cursor on the field (one of three handlers per field,
; from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS1_Field07_ModMode
; Calls: DjEd_DrawFieldCursor, Oam_AddMeta_B01_5D2B
; Reads: hFrameCounter, wSound1Modulation
; ================================================================================================================
; C
DjS1_Field07_DrawCursor::
    ; The frame of the field.
    ld bc, $661c                                  ; $66A6
    ld a, $98                                     ; $66A9
    call DjEd_DrawFieldCursor                     ; $66AB

    ; 16 frames in 32: the hand beside the current choice, 8 pixels per choice.
    ldh a, [hFrameCounter]                        ; $66AE
    bit 4, a                                      ; $66B0
    ret z                                         ; $66B2

    ld a, [wSound1Modulation + $2]                ; $66B3
    swap a                                        ; $66B6
    srl a                                         ; $66B8
    add $21                                       ; $66BA
    ld c, a                                       ; $66BC
    ld b, $8d                                     ; $66BD
    ld a, $79                                     ; $66BF
    call Oam_AddMeta_B01_5D2B                     ; $66C1
    ret                                           ; $66C4



; ================================================================================================================
; DjS1_Field07_DrawMarker
; D.J. editor (mode $1F), SOUND I page: C from the code: draws the marker of SOUND I field 7 (modulation mode).
; -- cross-references, generated from the code --
; Called by: DjS1_Field07_ModMode
; Calls: Vram_WriteByteSafe
; Reads: wSound1Modulation
; ================================================================================================================
; C: L3 pass: no organic run reached it (BGB replays, BGB scenarios, core organic runs); C from the code: draws the
; marker of SOUND I field 7 (modulation mode)
DjS1_Field07_DrawMarker::
    ld a, [wSound1Modulation + $2]                ; $66C5
    swap a                                        ; $66C8
    sla a                                         ; $66CA
    ld c, a                                       ; $66CC
    ld b, $00                                     ; $66CD
    ld hl, $9871                                  ; $66CF
    add hl, bc                                    ; $66D2
    ld a, $ca                                     ; $66D3
    call Vram_WriteByteSafe                       ; $66D5
    ret                                           ; $66D8



; ================================================================================================================
; DjS1_Field08_LoopLength
; SOUND I field 8 (loop length): A held, Up raises it and Down lowers it, 2-16 (`DjEd_StepValueA_UpRaises`);
; without A, Up: back to the field it came from; Down: field 9. Each frame it also syncs the page cursor
; (`DjS1_Field08_SyncCursor`), edits (`DjS1_Field08_Edit`) and draws its cursor (`DjS1_Field08_DrawCursor`).
; -- cross-references, generated from the code --
; Calls: DjEd_DrawLoopBar, DjS1_Field08_DrawCursor, DjS1_Field08_Edit, DjS1_Field08_SyncCursor
; Reads: hKeysNew, wSound1FieldCursor
; Writes: wSndCursorPopFrames, wSound1FieldCursor
; Listed in: DjS1_FieldTbl
; ================================================================================================================
; C: handler of the DjS1 field cursor value 8
DjS1_Field08_LoopLength::
    ; Cursor, value, drawing.
    call DjS1_Field08_SyncCursor                  ; $66D9
    call DjS1_Field08_Edit                        ; $66DC
    call DjS1_Field08_DrawCursor                  ; $66DF

    ; Up: back to the field the cursor came from.
    ldh a, [hKeysNew]                             ; $66E2
    bit PADB_UP, a                                ; $66E4
    jr z, jr_005_66fa                             ; $66E6

    ui_sfx $01                                    ; $66E8
    ld a, [wSound1FieldCursor + $2]               ; $66EF
    ld [wSound1FieldCursor], a                    ; $66F2
    xor a                                         ; $66F5
    ld [wSndCursorPopFrames], a                   ; $66F6
    ret                                           ; $66F9


    ; Down: the notes.
jr_005_66fa:
    bit 7, a                                      ; $66FA
    ret z                                         ; $66FC

    ui_sfx $01                                    ; $66FD
    call DjEd_DrawLoopBar                         ; $6704
    ld a, $09                                     ; $6707
    ld [wSound1FieldCursor], a                    ; $6709
    xor a                                         ; $670C
    ld [wSndCursorPopFrames], a                   ; $670D
    ret                                           ; $6710



; ================================================================================================================
; DjS1_Field08_SyncCursor
; D.J. editor (mode $1F), SOUND I page, field $08: moves the page cursor onto the field (one of three handlers per
; field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS1_Field08_LoopLength
; Reads: wSound1FieldCursor
; Takes the address of: wSound1FieldCursor
; ================================================================================================================
; C
DjS1_Field08_SyncCursor::
    ld a, [wSound1FieldCursor]                    ; $6711
    ld hl, wSound1FieldCursor + $1                ; $6714
    cp [hl]                                       ; $6717
    ret z                                         ; $6718

    ld [hl], a                                    ; $6719
    ret                                           ; $671A



; ================================================================================================================
; DjS1_Field08_Edit
; D.J. editor (mode $1F), SOUND I page, field $08: edits the field value with the keys and redraws it (one of
; three handlers per field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS1_Field08_LoopLength
; Calls: DjEd_StepValueA_LeftRight, DjEd_StepValueA_UpRaises
; Reads: wLoopLengths
; Writes: wLoopLengths
; ================================================================================================================
; C
DjS1_Field08_Edit::
    ld a, [wLoopLengths]                          ; $671B
    ld bc, $0210                                  ; $671E
    call DjEd_StepValueA_UpRaises                 ; $6721
    ld [wLoopLengths], a                          ; $6724
    ld a, [wLoopLengths]                          ; $6727
    ld bc, $0210                                  ; $672A
    call DjEd_StepValueA_LeftRight                ; $672D
    ld [wLoopLengths], a                          ; $6730
    ret                                           ; $6733



; ================================================================================================================
; DjS1_Field08_DrawCursor
; D.J. editor (mode $1F), SOUND I page, field $08: draws the cursor on the field (one of three handlers per field,
; from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS1_Field08_LoopLength
; Calls: DjEd_DrawFieldCursor, Oam_AddMeta_B01_5D2B
; Reads: hFrameCounter
; ================================================================================================================
; C
DjS1_Field08_DrawCursor::
    ld bc, $053d                                  ; $6734
    ld a, $9b                                     ; $6737
    call DjEd_DrawFieldCursor                     ; $6739
    ldh a, [hFrameCounter]                        ; $673C
    bit 4, a                                      ; $673E
    ret z                                         ; $6740

    ld bc, $0e46                                  ; $6741
    ld a, $7d                                     ; $6744
    call Oam_AddMeta_B01_5D2B                     ; $6746
    ret                                           ; $6749



; ================================================================================================================
; DjS1_Field09_NoteGrid
; D.J. editor (mode $1F), SOUND I page: Handler of the DjS1 field cursor value 9.
; -- cross-references, generated from the code --
; Calls: DjS1_Field09_DrawCursor, DjS1_Field09_Edit, DjS1_Field09_SyncCursor
; Reads: hKeysNew
; Writes: wSndCursorPopFrames, wSound1FieldCursor
; Listed in: DjS1_FieldTbl
; ================================================================================================================
; C: handler of the DjS1 field cursor value 9
DjS1_Field09_NoteGrid::
    ; Cursor, step, drawing.
    call DjS1_Field09_SyncCursor                  ; $674A
    call DjS1_Field09_Edit                        ; $674D
    call DjS1_Field09_DrawCursor                  ; $6750

    ; Up: the loop length.
    ldh a, [hKeysNew]                             ; $6753
    bit PADB_UP, a                                ; $6755
    jr z, jr_005_676a                             ; $6757

    ui_sfx $01                                    ; $6759
    ld a, $08                                     ; $6760
    ld [wSound1FieldCursor], a                    ; $6762
    xor a                                         ; $6765
    ld [wSndCursorPopFrames], a                   ; $6766
    ret                                           ; $6769


    ; Start: the stereo of the step.
jr_005_676a:
    bit 3, a                                      ; $676A
    jr z, jr_005_677b                             ; $676C

    ui_sfx $04                                    ; $676E
    ld a, $0b                                     ; $6775
    ld [wSound1FieldCursor], a                    ; $6777
    ret                                           ; $677A


    ; A: its note.
jr_005_677b:
    bit 0, a                                      ; $677B
    ret z                                         ; $677D

    ui_sfx $04                                    ; $677E
    ld a, $0a                                     ; $6785
    ld [wSound1FieldCursor], a                    ; $6787
    ret                                           ; $678A



; ================================================================================================================
; DjS1_Field09_SyncCursor
; D.J. editor (mode $1F), SOUND I page, field $09: moves the page cursor onto the field (one of three handlers per
; field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS1_Field09_NoteGrid
; Reads: wSound1FieldCursor
; Takes the address of: wSound1FieldCursor
; ================================================================================================================
; C
DjS1_Field09_SyncCursor::
    ld a, [wSound1FieldCursor]                    ; $678B
    ld hl, wSound1FieldCursor + $1                ; $678E
    cp [hl]                                       ; $6791
    ret z                                         ; $6792

    ld [hl], a                                    ; $6793
    ret                                           ; $6794



; ================================================================================================================
; DjS1_Field09_Edit
; D.J. editor (mode $1F), SOUND I page, field $09: edits the field value with the keys and redraws it (one of
; three handlers per field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS1_Field09_NoteGrid
; Calls: DjEd_DrawNoteRowOffset, DjEd_StepLeftRight
; Reads: hKeysNew, wSound1NoteCursor
; Writes: wSound1NoteCursor
; Takes the address of: wSound1Notes
; ================================================================================================================
; C
DjS1_Field09_Edit::
    ; Left / Right: the step, 0 to 15.
    ld a, [wSound1NoteCursor]                     ; $6795
    ld bc, $000f                                  ; $6798
    call DjEd_StepLeftRight                       ; $679B

    ; Down: its note is removed.
    ld [wSound1NoteCursor], a                     ; $679E
    ld a, [wSound1NoteCursor]                     ; $67A1
    ld c, a                                       ; $67A4
    ld b, $00                                     ; $67A5
    ld hl, wSound1Notes                           ; $67A7
    add hl, bc                                    ; $67AA
    ldh a, [hKeysNew]                             ; $67AB
    bit PADB_DOWN, a                              ; $67AD
    ret z                                         ; $67AF

    xor a                                         ; $67B0
    ld [hl], a                                    ; $67B1
    ld a, [wSound1NoteCursor]                     ; $67B2
    ld hl, wSound1Notes                           ; $67B5
    call DjEd_DrawNoteRowOffset                   ; $67B8
    ret                                           ; $67BB



; ================================================================================================================
; DjS1_Field09_DrawCursor
; D.J. editor (mode $1F), SOUND I page, field $09: draws the cursor on the field (one of three handlers per field,
; from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS1_Field09_NoteGrid
; Calls: DjEd_DrawFieldCursor, DjEd_DrawNoteColumn, DjEd_DrawNoteMarker, DjEd_DrawNoteStepCursor,
;     Oam_AddMeta_B01_5D2B
; Reads: hFrameCounter, wSound1NoteCursor
; Takes the address of: wSound1Notes, wSound1Stereo
; ================================================================================================================
; C
DjS1_Field09_DrawCursor::
    ; The frame of the field.
    ld bc, $0557                                  ; $67BC
    ld a, $9e                                     ; $67BF
    call DjEd_DrawFieldCursor                     ; $67C1

    ; The hand under the step, 16 frames in 32.
    ldh a, [hFrameCounter]                        ; $67C4
    bit 4, a                                      ; $67C6
    jr z, jr_005_67dd                             ; $67C8

    ld a, [wSound1NoteCursor]                     ; $67CA
    sla a                                         ; $67CD
    sla a                                         ; $67CF
    sla a                                         ; $67D1
    add $1d                                       ; $67D3
    ld b, a                                       ; $67D5
    ld c, $57                                     ; $67D6
    ld a, $7c                                     ; $67D8
    call Oam_AddMeta_B01_5D2B                     ; $67DA

    ; The step's own marks: note, name, stereo.
jr_005_67dd:
    ld a, [wSound1NoteCursor]                     ; $67DD
    call DjEd_DrawNoteMarker                      ; $67E0
    ld hl, wSound1Notes                           ; $67E3
    ld a, [wSound1NoteCursor]                     ; $67E6
    call DjEd_DrawNoteStepCursor                  ; $67E9
    ld e, $00                                     ; $67EC
    ld hl, wSound1Stereo                          ; $67EE
    ld a, [wSound1NoteCursor]                     ; $67F1
    call DjEd_DrawNoteColumn                      ; $67F4
    ret                                           ; $67F7



; ================================================================================================================
; DjS1_Field0A_NoteEdit
; D.J. editor (mode $1F), SOUND I page: Handler of the DjS1 field cursor value 10.
; -- cross-references, generated from the code --
; Calls: DjS1_Field0A_DrawCursor, DjS1_Field0A_DrawMarker, DjS1_Field0A_Edit, DjS1_Field0A_SyncCursor
; Reads: hKeysHeld
; Writes: wSound1FieldCursor
; Listed in: DjS1_FieldTbl
; ================================================================================================================
; C: handler of the DjS1 field cursor value 10
DjS1_Field0A_NoteEdit::
    call DjS1_Field0A_SyncCursor                  ; $67F8
    call DjS1_Field0A_Edit                        ; $67FB
    call DjS1_Field0A_DrawCursor                  ; $67FE
    ldh a, [hKeysHeld]                            ; $6801
    bit PADB_A, a                                 ; $6803
    ret nz                                        ; $6805

    ui_sfx $05                                    ; $6806
    call DjS1_Field0A_DrawMarker                  ; $680D
    ld a, $09                                     ; $6810
    ld [wSound1FieldCursor], a                    ; $6812
    ret                                           ; $6815



; ================================================================================================================
; DjS1_Field0A_SyncCursor
; D.J. editor (mode $1F), SOUND I page, field $0A: moves the page cursor onto the field (one of three handlers per
; field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS1_Field0A_NoteEdit
; Reads: wSound1FieldCursor
; Takes the address of: wSound1FieldCursor
; ================================================================================================================
; C
DjS1_Field0A_SyncCursor::
    ld a, [wSound1FieldCursor]                    ; $6816
    ld hl, wSound1FieldCursor + $1                ; $6819
    cp [hl]                                       ; $681C
    ret z                                         ; $681D

    ld [hl], a                                    ; $681E
    ret                                           ; $681F



; ================================================================================================================
; DjS1_Field0A_Edit
; D.J. editor (mode $1F), SOUND I page, field $0A: edits the field value with the keys and redraws it (one of
; three handlers per field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS1_Field0A_NoteEdit
; Calls: DjEd_StepLeftRight, DjS1_Field0A_DrawMarker
; Reads: wSound1NoteCursor
; Takes the address of: wSound1Notes
; ================================================================================================================
; C
DjS1_Field0A_Edit::
    ; Left / Right: the note of the step, 0 to $25.
    ld a, [wSound1NoteCursor]                     ; $6820
    ld c, a                                       ; $6823
    ld b, $00                                     ; $6824
    ld hl, wSound1Notes                           ; $6826
    add hl, bc                                    ; $6829
    ld bc, $0025                                  ; $682A
    ld a, [hl]                                    ; $682D
    push hl                                       ; $682E
    call DjEd_StepLeftRight                       ; $682F

    ; A new one is stored and shown.
    pop hl                                        ; $6832
    cp [hl]                                       ; $6833
    ret z                                         ; $6834

    ld [hl], a                                    ; $6835
    call DjS1_Field0A_DrawMarker                  ; $6836
    ret                                           ; $6839



; ================================================================================================================
; DjS1_Field0A_DrawCursor
; D.J. editor (mode $1F), SOUND I page, field $0A: draws the cursor on the field (one of three handlers per field,
; from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS1_Field0A_NoteEdit
; Calls: DjEd_DrawFieldCursor, DjEd_DrawNoteColumn, DjEd_DrawNoteCursorBlink, DjEd_DrawNoteStepCursor,
;     Oam_AddMeta_B01_5D2B
; Reads: hKeysHeld, wSound1NoteCursor
; Takes the address of: wSound1Notes, wSound1Stereo
; ================================================================================================================
; C
DjS1_Field0A_DrawCursor::
    ; The frame of the field.
    ld bc, $0557                                  ; $683A
    ld a, $9e                                     ; $683D
    call DjEd_DrawFieldCursor                     ; $683F

    ; The note; it blinks while no direction is held.
    ld hl, wSound1Notes                           ; $6842
    ld a, [wSound1NoteCursor]                     ; $6845
    call DjEd_DrawNoteStepCursor                  ; $6848
    ldh a, [hKeysHeld]                            ; $684B
    and PADF_RIGHT | PADF_LEFT                    ; $684D
    ld hl, wSound1Notes                           ; $684F
    ld a, [wSound1NoteCursor]                     ; $6852
    call z, DjEd_DrawNoteCursorBlink              ; $6855

    ; The hand under the step, steady here.
    ld a, [wSound1NoteCursor]                     ; $6858
    sla a                                         ; $685B
    sla a                                         ; $685D
    sla a                                         ; $685F
    add $1d                                       ; $6861
    ld b, a                                       ; $6863
    ld c, $57                                     ; $6864
    ld a, $7c                                     ; $6866
    call Oam_AddMeta_B01_5D2B                     ; $6868

    ; The stereo of the step.
    ld e, $00                                     ; $686B
    ld hl, wSound1Stereo                          ; $686D
    ld a, [wSound1NoteCursor]                     ; $6870
    call DjEd_DrawNoteColumn                      ; $6873
    ret                                           ; $6876



; ================================================================================================================
; DjS1_Field0A_DrawMarker
; D.J. editor (mode $1F), SOUND I page: C from the code: draws the marker of SOUND I field 10 (note edit).
; -- cross-references, generated from the code --
; Called by: DjS1_Field0A_Edit, DjS1_Field0A_NoteEdit
; Calls: DjEd_DrawNoteRowOffset
; Reads: wSound1NoteCursor
; Takes the address of: wSound1Notes
; ================================================================================================================
; C: L3 pass: no organic run reached it (BGB replays, BGB scenarios, core organic runs); C from the code: draws the
; marker of SOUND I field 10 (note edit)
DjS1_Field0A_DrawMarker::
    ld a, [wSound1NoteCursor]                     ; $6877
    ld hl, wSound1Notes                           ; $687A
    call DjEd_DrawNoteRowOffset                   ; $687D
    ret                                           ; $6880



; ================================================================================================================
; DjS1_Field0B_StereoEdit
; D.J. editor (mode $1F), SOUND I page: Handler of the DjS1 field cursor value 11.
; -- cross-references, generated from the code --
; Calls: DjS1_Field0B_DrawCursor, DjS1_Field0B_Edit, DjS1_Field0B_SyncCursor
; Reads: hKeysHeld
; Writes: wSound1FieldCursor
; Listed in: DjS1_FieldTbl
; ================================================================================================================
; C: handler of the DjS1 field cursor value 11
DjS1_Field0B_StereoEdit::
    call DjS1_Field0B_SyncCursor                  ; $6881
    call DjS1_Field0B_Edit                        ; $6884
    call DjS1_Field0B_DrawCursor                  ; $6887
    ldh a, [hKeysHeld]                            ; $688A
    bit PADB_START, a                             ; $688C
    ret nz                                        ; $688E

    ui_sfx $05                                    ; $688F
    ld a, $09                                     ; $6896
    ld [wSound1FieldCursor], a                    ; $6898
    ret                                           ; $689B



; ================================================================================================================
; DjS1_Field0B_SyncCursor
; D.J. editor (mode $1F), SOUND I page, field $0B: moves the page cursor onto the field (one of three handlers per
; field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS1_Field0B_StereoEdit
; Reads: wSound1FieldCursor, wSound1NoteCursor
; Writes: wSound1StereoEdit
; Takes the address of: wSound1FieldCursor, wSound1Stereo
; ================================================================================================================
; C
DjS1_Field0B_SyncCursor::
    ; Only when the field has just been entered.
    ld a, [wSound1FieldCursor]                    ; $689C
    ld hl, wSound1FieldCursor + $1                ; $689F
    cp [hl]                                       ; $68A2
    ret z                                         ; $68A3

    ; A copy of the step's stereo code to work on.
    ld [hl], a                                    ; $68A4
    ld a, [wSound1NoteCursor]                     ; $68A5
    ld c, a                                       ; $68A8
    ld b, $00                                     ; $68A9
    ld hl, wSound1Stereo                          ; $68AB
    add hl, bc                                    ; $68AE
    ld a, [hl]                                    ; $68AF
    and $03                                       ; $68B0
    ld [wSound1StereoEdit], a                     ; $68B2
    ret                                           ; $68B5



; ================================================================================================================
; DjS1_Field0B_Edit
; D.J. editor (mode $1F), SOUND I page, field $0B: edits the field value with the keys and redraws it (one of
; three handlers per field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS1_Field0B_StereoEdit
; Calls: DjEd_StepLeftRight
; Reads: wSound1NoteCursor, wSound1StereoEdit
; Writes: wSound1StereoEdit
; Takes the address of: wSound1Stereo
; ================================================================================================================
; C
DjS1_Field0B_Edit::
    ld a, [wSound1StereoEdit]                     ; $68B6
    ld bc, $0002                                  ; $68B9
    call DjEd_StepLeftRight                       ; $68BC
    ld [wSound1StereoEdit], a                     ; $68BF
    ld a, [wSound1NoteCursor]                     ; $68C2
    ld c, a                                       ; $68C5
    ld b, $00                                     ; $68C6
    ld hl, wSound1Stereo                          ; $68C8
    add hl, bc                                    ; $68CB
    ld a, [wSound1StereoEdit]                     ; $68CC
    ld [hl], a                                    ; $68CF
    ret                                           ; $68D0



; ================================================================================================================
; DjS1_Field0B_DrawCursor
; D.J. editor (mode $1F), SOUND I page, field $0B: draws the cursor on the field (one of three handlers per field,
; from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS1_Field0B_StereoEdit
; Calls: DjEd_DrawFieldCursor, DjEd_DrawNoteColumn, DjEd_DrawNoteStepCursor, Oam_AddMeta_B01_5D2B
; Reads: hFrameCounter, wSound1NoteCursor
; Takes the address of: wSound1Notes, wSound1Stereo
; ================================================================================================================
; C
DjS1_Field0B_DrawCursor::
    ; The frame of the field.
    ld bc, $0557                                  ; $68D1
    ld a, $9e                                     ; $68D4
    call DjEd_DrawFieldCursor                     ; $68D6

    ; The hand under the step, steady here.
    ld a, [wSound1NoteCursor]                     ; $68D9
    sla a                                         ; $68DC
    sla a                                         ; $68DE
    sla a                                         ; $68E0
    add $1d                                       ; $68E2
    ld b, a                                       ; $68E4
    ld c, $57                                     ; $68E5
    ld a, $7c                                     ; $68E7
    call Oam_AddMeta_B01_5D2B                     ; $68E9

    ; The note.
    ld hl, wSound1Notes                           ; $68EC
    ld a, [wSound1NoteCursor]                     ; $68EF
    call DjEd_DrawNoteStepCursor                  ; $68F2

    ; The stereo sign blinks, 8 frames each way.
    ldh a, [hFrameCounter]                        ; $68F5
    srl a                                         ; $68F7
    srl a                                         ; $68F9
    srl a                                         ; $68FB
    and $01                                       ; $68FD
    ld e, a                                       ; $68FF
    ld hl, wSound1Stereo                          ; $6900
    ld a, [wSound1NoteCursor]                     ; $6903
    call DjEd_DrawNoteColumn                      ; $6906
    ret                                           ; $6909



; ================================================================================================================
; DjS1_DrawCursorAndLoopBar
; Called by the SOUND I page (state 9): the play cursor at `wSound1PlayStep`, and the loop bar unless the SOUND I
; field cursor is on fields 9-$0B.
; -- cross-references, generated from the code --
; Called by: Mode1F_State09_PageSound1
; Calls: DjEd_DrawLoopBar, DjEd_StepAndDrawPlayCursor
; Reads: wLoopLengths, wSound1FieldCursor, wSound1PlayStep
; ================================================================================================================
; C: L3 pass: not reached by the 206 BGB replays; executed in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz)
DjS1_DrawCursorAndLoopBar::
    ; The cursor on the step that plays.
    ld a, [wLoopLengths]                          ; $690A
    ld c, a                                       ; $690D
    ld a, [wSound1PlayStep]                       ; $690E
    call DjEd_StepAndDrawPlayCursor               ; $6911

    ; These three fields take the place of the bar.
    ld a, [wSound1FieldCursor]                    ; $6914
    cp $09                                        ; $6917
    ret z                                         ; $6919

    cp $0a                                        ; $691A
    ret z                                         ; $691C

    cp $0b                                        ; $691D
    ret z                                         ; $691F

    call DjEd_DrawLoopBar                         ; $6920
    ret                                           ; $6923



; ================================================================================================================
; DjS2_RedrawWaveGraphStep
; D.J. editor, SOUND II page: one step of the wave graph redraw.
; -- cross-references, generated from the code --
; Called by: Mode1F_State0A_PageSound2
; Calls: DjEd_DrawLoopDigitsAndPrint, DjEd_DrawModDepthDigits, DjEd_DrawModSpeedDigits, Oam_AddMeta_B01_5D2B
; Reads: wLoopLengths, wSound2FieldCursor, wSound2Modulation, wSound2WaveLen
; ================================================================================================================
; C
DjS2_RedrawWaveGraphStep::
    ; The length; 0 is shown as an empty place.
    ld a, [wSound2WaveLen + $1]                   ; $6924
    ld bc, $5a2e                                  ; $6927
    and a                                         ; $692A
    jr nz, jr_005_692f                            ; $692B

    ld a, $0a                                     ; $692D

    ; Modulation and loop length.
jr_005_692f:
    add $7f                                       ; $692F
    call Oam_AddMeta_B01_5D2B                     ; $6931
    ld a, [wSound2Modulation]                     ; $6934
    call DjEd_DrawModDepthDigits                  ; $6937
    ld a, [wSound2Modulation + $1]                ; $693A
    call DjEd_DrawModSpeedDigits                  ; $693D
    ld a, [wLoopLengths + $1]                     ; $6940
    call DjEd_DrawLoopDigitsAndPrint              ; $6943

    ; The pen beside the wave, except when its field draws it.
    ld a, [wSound2FieldCursor]                    ; $6946
    cp $00                                        ; $6949
    ret z                                         ; $694B

    ld bc, $0b31                                  ; $694C
    ld a, $8a                                     ; $694F
    call Oam_AddMeta_B01_5D2B                     ; $6951
    ret                                           ; $6954



; ================================================================================================================
; DjS2_DrawAllValues
; D.J. editor, SOUND II page: draws every value.
; -- cross-references, generated from the code --
; Called by: Mode1F_State0A_PageSound2
; Calls: DjEd_DrawLoopDigitsAndPrint
; Reads: wLoopLengths
; ================================================================================================================
; C: L3 pass: executed in BGB in the scenarios dj_perf_start_noise 1F:0A, dj_print_noise 1F:0A
; (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
DjS2_DrawAllValues::
    ld a, [wLoopLengths + $1]                     ; $6955
    call DjEd_DrawLoopDigitsAndPrint              ; $6958
    ret                                           ; $695B



; ================================================================================================================
; DjS2_Field00_WavePattern
; D.J. editor (mode $1F), SOUND II page: Handler of the DjS2 field cursor value 0.
; -- cross-references, generated from the code --
; Calls: DjS2_Field00_DrawCursor, DjS2_Field00_DrawMarker, DjS2_Field00_Edit, DjS2_Field00_SyncCursor
; Reads: hKeysHeld, hKeysNew, wSound2FieldCursor, wSound2WaveLen
; Writes: wSndCursorPopFrames, wSound2FieldCursor
; Listed in: DjS2_FieldTbl
; ================================================================================================================
; C: handler of the DjS2 field cursor value 0
DjS2_Field00_WavePattern::
    ; Cursor, value, drawing.
    call DjS2_Field00_SyncCursor                  ; $695C
    call DjS2_Field00_Edit                        ; $695F
    call DjS2_Field00_DrawCursor                  ; $6962

    ; Right.
    ldh a, [hKeysNew]                             ; $6965
    bit PADB_RIGHT, a                             ; $6967
    jr z, jr_005_699c                             ; $6969

    ld a, [wSound2WaveLen]                        ; $696B
    cp $02                                        ; $696E
    jr nz, jr_005_6988                            ; $6970

    ; With A held on the user's wave: into the wave, to draw it.
    ldh a, [hKeysHeld]                            ; $6972
    bit PADB_A, a                                 ; $6974
    jr z, jr_005_6988                             ; $6976

    ui_sfx $01                                    ; $6978
    call DjS2_Field00_DrawMarker                  ; $697F
    ld a, $01                                     ; $6982
    ld [wSound2FieldCursor], a                    ; $6984
    ret                                           ; $6987


    ; Otherwise the length.
jr_005_6988:
    ui_sfx $01                                    ; $6988
    call DjS2_Field00_DrawMarker                  ; $698F
    ld a, $02                                     ; $6992
    ld [wSound2FieldCursor], a                    ; $6994
    xor a                                         ; $6997
    ld [wSndCursorPopFrames], a                   ; $6998
    ret                                           ; $699B


    ; Down: the loop length; this field is remembered for the way back.
jr_005_699c:
    bit 7, a                                      ; $699C
    ret z                                         ; $699E

    ui_sfx $01                                    ; $699F
    call DjS2_Field00_DrawMarker                  ; $69A6
    ld a, [wSound2FieldCursor]                    ; $69A9
    ld [wSound2FieldCursor + $2], a               ; $69AC
    ld a, $06                                     ; $69AF
    ld [wSound2FieldCursor], a                    ; $69B1
    xor a                                         ; $69B4
    ld [wSndCursorPopFrames], a                   ; $69B5
    ret                                           ; $69B8



; ================================================================================================================
; DjS2_Field00_SyncCursor
; D.J. editor (mode $1F), SOUND II page, field $00: moves the page cursor onto the field (one of three handlers
; per field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS2_Field00_WavePattern
; Calls: DjS2_WaveRedrawStart, DjSnd_BuildWaveStaging, Vram_WriteByteSafe
; Reads: wSound2FieldCursor
; Takes the address of: wSound2FieldCursor
; ================================================================================================================
; C
DjS2_Field00_SyncCursor::
    ; Only when the field has just been entered.
    ld a, [wSound2FieldCursor]                    ; $69B9
    ld hl, wSound2FieldCursor + $1                ; $69BC
    cp [hl]                                       ; $69BF
    ret z                                         ; $69C0

    ; The three choices of the column in their open form, and the mark of the wave.
    ld [hl], a                                    ; $69C1
    ld a, $51                                     ; $69C2
    ld hl, $9861                                  ; $69C4
    call Vram_WriteByteSafe                       ; $69C7
    ld a, $51                                     ; $69CA
    ld hl, $9881                                  ; $69CC
    call Vram_WriteByteSafe                       ; $69CF
    ld a, $51                                     ; $69D2
    ld hl, $98a1                                  ; $69D4
    call Vram_WriteByteSafe                       ; $69D7
    ld a, $6f                                     ; $69DA
    ld hl, $9842                                  ; $69DC
    call Vram_WriteByteSafe                       ; $69DF

    ; The graph of the current wave.
    call DjSnd_BuildWaveStaging                   ; $69E2
    call DjS2_WaveRedrawStart                     ; $69E5
    ret                                           ; $69E8



; ================================================================================================================
; DjS2_Field00_Edit
; D.J. editor (mode $1F), SOUND II page, field $00: edits the field value with the keys and redraws it (one of
; three handlers per field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS2_Field00_WavePattern
; Calls: DjEd_StepValueA_DownRaises, DjS2_WaveRedrawStart, DjSnd_BuildWaveStaging
; Reads: wSound2WaveLen
; Takes the address of: wSound2WaveLen
; ================================================================================================================
; C
DjS2_Field00_Edit::
    ld a, [wSound2WaveLen]                        ; $69E9
    ld bc, $0002                                  ; $69EC
    call DjEd_StepValueA_DownRaises               ; $69EF
    ld hl, wSound2WaveLen                         ; $69F2
    cp [hl]                                       ; $69F5
    ret z                                         ; $69F6

    ld [hl], a                                    ; $69F7
    call DjSnd_BuildWaveStaging                   ; $69F8
    call DjS2_WaveRedrawStart                     ; $69FB
    ret                                           ; $69FE



; ================================================================================================================
; DjS2_Field00_DrawCursor
; D.J. editor (mode $1F), SOUND II page, field $00: draws the cursor on the field (one of three handlers per
; field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS2_Field00_WavePattern
; Calls: DjEd_DrawFieldCursor, Oam_AddMeta_B01_5D2B
; Reads: hFrameCounter, wSound2WaveLen
; ================================================================================================================
; C
DjS2_Field00_DrawCursor::
    ; The frame of the field.
    ld bc, $051c                                  ; $69FF
    ld a, $a1                                     ; $6A02
    call DjEd_DrawFieldCursor                     ; $6A04

    ; On the user's wave the pen blinks, 8 frames each way: it can be edited.
    ld a, [wSound2WaveLen]                        ; $6A07
    cp $02                                        ; $6A0A
    jr nz, jr_005_6a1e                            ; $6A0C

    ldh a, [hFrameCounter]                        ; $6A0E
    bit 3, a                                      ; $6A10
    jr nz, jr_005_6a1e                            ; $6A12

    ld bc, $0b31                                  ; $6A14
    ld a, $70                                     ; $6A17
    call Oam_AddMeta_B01_5D2B                     ; $6A19
    jr jr_005_6a26                                ; $6A1C

    ; The pen at rest.
jr_005_6a1e:
    ld bc, $0b31                                  ; $6A1E
    ld a, $8a                                     ; $6A21
    call Oam_AddMeta_B01_5D2B                     ; $6A23

    ; 16 frames in 32: the hand beside the current choice.
jr_005_6a26:
    ldh a, [hFrameCounter]                        ; $6A26
    bit 4, a                                      ; $6A28
    ret z                                         ; $6A2A

    ld a, [wSound2WaveLen]                        ; $6A2B
    swap a                                        ; $6A2E
    srl a                                         ; $6A30
    add $20                                       ; $6A32
    ld c, a                                       ; $6A34
    ld b, $09                                     ; $6A35
    ld a, $79                                     ; $6A37
    call Oam_AddMeta_B01_5D2B                     ; $6A39
    ret                                           ; $6A3C



; ================================================================================================================
; DjS2_Field00_DrawMarker
; D.J. editor (mode $1F), SOUND II page: Wave pattern marker tile $CB.
; -- cross-references, generated from the code --
; Called by: DjS2_Field00_WavePattern
; Calls: Vram_WriteByteSafe
; Reads: wSound2WaveLen
; ================================================================================================================
; C: wave pattern marker tile $CB
DjS2_Field00_DrawMarker::
    ld a, [wSound2WaveLen]                        ; $6A3D
    swap a                                        ; $6A40
    sla a                                         ; $6A42
    ld c, a                                       ; $6A44
    ld b, $00                                     ; $6A45
    ld hl, $9861                                  ; $6A47
    add hl, bc                                    ; $6A4A
    ld a, $cb                                     ; $6A4B
    call Vram_WriteByteSafe                       ; $6A4D
    ret                                           ; $6A50



; ================================================================================================================
; DjS2_Field01_WaveGrid
; D.J. editor (mode $1F), SOUND II page: Handler of the DjS2 field cursor value 1.
; -- cross-references, generated from the code --
; Calls: DjS2_Field01_DrawCursor, DjS2_Field01_DrawMarker, DjS2_Field01_Edit, DjS2_Field01_SyncCursor
; Reads: hKeysHeld, wSound2WaveCursor
; Writes: wSndCursorPopFrames, wSound2FieldCursor
; Listed in: DjS2_FieldTbl
; ================================================================================================================
; C: handler of the DjS2 field cursor value 1
DjS2_Field01_WaveGrid::
    ; Cursor, value, drawing.
    call DjS2_Field01_SyncCursor                  ; $6A51
    call DjS2_Field01_Edit                        ; $6A54
    call DjS2_Field01_DrawCursor                  ; $6A57

    ; The field lasts as long as A is held, or until the cursor leaves on the left ($FF).
    ld a, [wSound2WaveCursor]                     ; $6A5A
    cp $ff                                        ; $6A5D
    jr z, jr_005_6a66                             ; $6A5F

    ldh a, [hKeysHeld]                            ; $6A61
    bit PADB_A, a                                 ; $6A63
    ret nz                                        ; $6A65

    ; Back to the pattern.
jr_005_6a66:
    xor a                                         ; $6A66
    ld [wSndCursorPopFrames], a                   ; $6A67
    call DjS2_Field01_DrawMarker                  ; $6A6A
    ld a, $00                                     ; $6A6D
    ld [wSound2FieldCursor], a                    ; $6A6F
    ret                                           ; $6A72



; ================================================================================================================
; DjS2_Field01_SyncCursor
; D.J. editor (mode $1F), SOUND II page, field $01: moves the page cursor onto the field (one of three handlers
; per field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS2_Field01_WaveGrid
; Calls: DjS2_WaveRedrawStart, Vram_WriteByteSafe
; Reads: wSound2FieldCursor
; Writes: wSound2WaveCursor
; Takes the address of: wSound2FieldCursor
; ================================================================================================================
; C
DjS2_Field01_SyncCursor::
    ld a, [wSound2FieldCursor]                    ; $6A73
    ld hl, wSound2FieldCursor + $1                ; $6A76
    cp [hl]                                       ; $6A79
    ret z                                         ; $6A7A

    ld [hl], a                                    ; $6A7B
    ld a, $00                                     ; $6A7C
    ld hl, $9842                                  ; $6A7E
    call Vram_WriteByteSafe                       ; $6A81
    call DjS2_WaveRedrawStart                     ; $6A84
    xor a                                         ; $6A87
    ld [wSound2WaveCursor], a                     ; $6A88
    ret                                           ; $6A8B



; ================================================================================================================
; DjS2_Field01_Edit
; D.J. editor (mode $1F), SOUND II page, field $01: edits the field value with the keys and redraws it (one of
; three handlers per field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS2_Field01_WaveGrid
; Calls: DjEd_StepValueA_LeftRight, DjEd_StepValueA_UpRaises, DjS2_WaveGraphColumn
; Reads: wSound2WaveCursor
; Takes the address of: wSound2UserWave, wSound2WaveCursor, wWaveStaging
; ================================================================================================================
; C
DjS2_Field01_Edit::
    ; Left / Right: the sample.
    ld a, [wSound2WaveCursor]                     ; $6A8C
    ld bc, $ff1f                                  ; $6a8f: $01 $1f $ff (a number, not a RAM address: ram_exclude)
    call DjEd_StepValueA_LeftRight                ; $6A92
    ld hl, wSound2WaveCursor                      ; $6A95
    cp [hl]                                       ; $6A98
    jr z, jr_005_6a9c                             ; $6A99

    ld [hl], a                                    ; $6A9B

    ; Up / Down: its level, 0 to 15.
jr_005_6a9c:
    ld c, a                                       ; $6A9C
    ld b, $00                                     ; $6A9D
    push bc                                       ; $6A9F
    ld hl, wWaveStaging                           ; $6AA0
    add hl, bc                                    ; $6AA3
    ld a, [hl]                                    ; $6AA4
    push hl                                       ; $6AA5
    ld bc, $000f                                  ; $6AA6
    call DjEd_StepValueA_UpRaises                 ; $6AA9
    pop hl                                        ; $6AAC
    pop bc                                        ; $6AAD
    cp [hl]                                       ; $6AAE
    ret z                                         ; $6AAF

    ; The user's wave takes it too; its column is drawn again.
    ld [hl], a                                    ; $6AB0
    ld hl, wSound2UserWave                        ; $6AB1
    add hl, bc                                    ; $6AB4
    ld [hl], a                                    ; $6AB5
    call DjS2_WaveGraphColumn                     ; $6AB6
    ret                                           ; $6AB9



; ================================================================================================================
; DjS2_Field01_DrawCursor
; D.J. editor (mode $1F), SOUND II page, field $01: draws the cursor on the field (one of three handlers per
; field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS2_Field01_WaveGrid
; Calls: Oam_AddMeta_B01_5D2B
; Reads: hFrameCounter, wSound2WaveCursor
; ================================================================================================================
; C
DjS2_Field01_DrawCursor::
    ; The frame of the field.
    ld bc, $051c                                  ; $6ABA
    ld a, $a4                                     ; $6ABD
    call Oam_AddMeta_B01_5D2B                     ; $6ABF

    ; 16 frames in 32: the mark of the sample, 2 pixels each.
    ldh a, [hFrameCounter]                        ; $6AC2
    bit 4, a                                      ; $6AC4
    ret z                                         ; $6AC6

    ld a, [wSound2WaveCursor]                     ; $6AC7
    sla a                                         ; $6ACA
    add $10                                       ; $6ACC
    ld b, a                                       ; $6ACE
    ld c, $33                                     ; $6ACF
    ld a, $8b                                     ; $6AD1
    call Oam_AddMeta_B01_5D2B                     ; $6AD3
    ret                                           ; $6AD6



; ================================================================================================================
; DjS2_Field01_DrawMarker
; D.J. editor (mode $1F), SOUND II page: C from the code: draws the cursor of SOUND II field 1
; (DjEd_DrawFieldCursor $A1 at $051C).
; -- cross-references, generated from the code --
; Called by: DjS2_Field01_WaveGrid
; Calls: DjEd_DrawFieldCursor
; ================================================================================================================
; C: L3 pass: no organic run reached it (BGB replays, BGB scenarios, core organic runs); C from the code: draws the
; cursor of SOUND II field 1 (DjEd_DrawFieldCursor $A1 at $051C)
DjS2_Field01_DrawMarker::
    ld bc, $051c                                  ; $6AD7
    ld a, $a1                                     ; $6ADA
    call DjEd_DrawFieldCursor                     ; $6ADC
    ret                                           ; $6ADF



; ================================================================================================================
; DjS2_Field02_Length
; SOUND II field 2 (length): A held, Up raises it and Down lowers it, 0-9 (`DjEd_StepValueA_UpRaises`); without A,
; Left: field 0; Right: field 3; Down: field 6 (the loop length; this field is kept for the way back). Each frame
; it also syncs the page cursor (`DjS2_Field02_SyncCursor`), edits (`DjS2_Field02_Edit`) and draws its cursor
; (`DjS2_Field02_DrawCursor`).
; -- cross-references, generated from the code --
; Calls: DjS2_Field02_DrawCursor, DjS2_Field02_Edit, DjS2_Field02_SyncCursor
; Reads: hKeysNew, wSound2FieldCursor
; Writes: wSndCursorPopFrames, wSound2FieldCursor
; Listed in: DjS2_FieldTbl
; ================================================================================================================
; C: handler of the DjS2 field cursor value 2
DjS2_Field02_Length::
    ; Cursor, value, drawing.
    call DjS2_Field02_SyncCursor                  ; $6AE0
    call DjS2_Field02_Edit                        ; $6AE3
    call DjS2_Field02_DrawCursor                  ; $6AE6

    ; Left: the pattern.
    ldh a, [hKeysNew]                             ; $6AE9
    bit PADB_LEFT, a                              ; $6AEB
    jr z, jr_005_6b00                             ; $6AED

    ui_sfx $01                                    ; $6AEF
    ld a, $00                                     ; $6AF6
    ld [wSound2FieldCursor], a                    ; $6AF8
    xor a                                         ; $6AFB
    ld [wSndCursorPopFrames], a                   ; $6AFC
    ret                                           ; $6AFF


    ; Right: the modulation.
jr_005_6b00:
    bit 4, a                                      ; $6B00
    jr z, jr_005_6b15                             ; $6B02

    ui_sfx $01                                    ; $6B04
    ld a, $03                                     ; $6B0B
    ld [wSound2FieldCursor], a                    ; $6B0D
    xor a                                         ; $6B10
    ld [wSndCursorPopFrames], a                   ; $6B11
    ret                                           ; $6B14


    ; Down: the loop length; this field is remembered for the way back.
jr_005_6b15:
    bit 7, a                                      ; $6B15
    ret z                                         ; $6B17

    ui_sfx $01                                    ; $6B18
    ld a, [wSound2FieldCursor]                    ; $6B1F
    ld [wSound2FieldCursor + $2], a               ; $6B22
    ld a, $06                                     ; $6B25
    ld [wSound2FieldCursor], a                    ; $6B27
    xor a                                         ; $6B2A
    ld [wSndCursorPopFrames], a                   ; $6B2B
    ret                                           ; $6B2E



; ================================================================================================================
; DjS2_Field02_SyncCursor
; D.J. editor (mode $1F), SOUND II page, field $02: moves the page cursor onto the field (one of three handlers
; per field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS2_Field02_Length
; Reads: wSound2FieldCursor
; Takes the address of: wSound2FieldCursor
; ================================================================================================================
; C
DjS2_Field02_SyncCursor::
    ld a, [wSound2FieldCursor]                    ; $6B2F
    ld hl, wSound2FieldCursor + $1                ; $6B32
    cp [hl]                                       ; $6B35
    ret z                                         ; $6B36

    ld [hl], a                                    ; $6B37


; ================================================================================================================
; DjS2_Field02_Edit
; D.J. editor (mode $1F), SOUND II page, field $02: edits the field value with the keys and redraws it (one of
; three handlers per field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS2_Field02_Length
; Calls: DjEd_StepValueA_UpRaises
; Reads: wSound2WaveLen
; Takes the address of: wSound2WaveLen
; ================================================================================================================
; C
DjS2_Field02_Edit::
    ld a, [wSound2WaveLen + $1]                   ; $6B38
    ld bc, $0009                                  ; $6B3B
    call DjEd_StepValueA_UpRaises                 ; $6B3E
    ld hl, wSound2WaveLen + $1                    ; $6B41
    cp [hl]                                       ; $6B44
    ret z                                         ; $6B45

    ld [hl], a                                    ; $6B46
    ret                                           ; $6B47



; ================================================================================================================
; DjS2_Field02_DrawCursor
; D.J. editor (mode $1F), SOUND II page, field $02: draws the cursor on the field (one of three handlers per
; field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS2_Field02_Length
; Calls: DjEd_DrawFieldCursor, Oam_AddMeta_B01_5D2B
; Reads: hFrameCounter
; ================================================================================================================
; C
DjS2_Field02_DrawCursor::
    ld bc, $541c                                  ; $6B48
    ld a, $95                                     ; $6B4B
    call DjEd_DrawFieldCursor                     ; $6B4D
    ldh a, [hFrameCounter]                        ; $6B50
    bit 4, a                                      ; $6B52
    ret z                                         ; $6B54

    ld bc, $5c2a                                  ; $6B55
    ld a, $7d                                     ; $6B58
    call Oam_AddMeta_B01_5D2B                     ; $6B5A
    ret                                           ; $6B5D



; ================================================================================================================
; DjS2_Field03_ModDepth
; SOUND II field 3 (mod depth): A held, Up raises it and Down lowers it, 0-99 (`DjEd_StepValueA_UpRaises`);
; without A, Left: field 2; Right: field 4; Down: field 6 (the loop length; this field is kept for the way back).
; Each frame it also syncs the page cursor (`DjS2_Field03_SyncCursor`), edits (`DjS2_Field03_Edit`) and draws its
; cursor (`DjS2_Field03_DrawCursor`).
; -- cross-references, generated from the code --
; Calls: DjS2_Field03_DrawCursor, DjS2_Field03_Edit, DjS2_Field03_SyncCursor
; Reads: hKeysNew, wSound2FieldCursor
; Writes: wSndCursorPopFrames, wSound2FieldCursor
; Listed in: DjS2_FieldTbl
; ================================================================================================================
; C: handler of the DjS2 field cursor value 3
DjS2_Field03_ModDepth::
    ; Cursor, value, drawing.
    call DjS2_Field03_SyncCursor                  ; $6B5E
    call DjS2_Field03_Edit                        ; $6B61
    call DjS2_Field03_DrawCursor                  ; $6B64

    ; Left: the field before.
    ldh a, [hKeysNew]                             ; $6B67
    bit PADB_LEFT, a                              ; $6B69
    jr z, jr_005_6b7e                             ; $6B6B

    ui_sfx $01                                    ; $6B6D
    ld a, $02                                     ; $6B74
    ld [wSound2FieldCursor], a                    ; $6B76
    xor a                                         ; $6B79
    ld [wSndCursorPopFrames], a                   ; $6B7A
    ret                                           ; $6B7D


    ; Right: the field after.
jr_005_6b7e:
    bit 4, a                                      ; $6B7E
    jr z, jr_005_6b8f                             ; $6B80

    ui_sfx $01                                    ; $6B82
    ld a, $04                                     ; $6B89
    ld [wSound2FieldCursor], a                    ; $6B8B
    ret                                           ; $6B8E


    ; Down: the loop length; this field is remembered for the way back.
jr_005_6b8f:
    bit 7, a                                      ; $6B8F
    ret z                                         ; $6B91

    ui_sfx $01                                    ; $6B92
    ld a, [wSound2FieldCursor]                    ; $6B99
    ld [wSound2FieldCursor + $2], a               ; $6B9C
    ld a, $06                                     ; $6B9F
    ld [wSound2FieldCursor], a                    ; $6BA1
    xor a                                         ; $6BA4
    ld [wSndCursorPopFrames], a                   ; $6BA5
    ret                                           ; $6BA8



; ================================================================================================================
; DjS2_Field03_SyncCursor
; D.J. editor (mode $1F), SOUND II page, field $03: moves the page cursor onto the field (one of three handlers
; per field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS2_Field03_ModDepth
; Reads: wSound2FieldCursor
; Writes: wSound2FieldCursor
; Takes the address of: wSound2FieldCursor
; ================================================================================================================
; C
DjS2_Field03_SyncCursor::
    ld a, [wSound2FieldCursor]                    ; $6BA9
    ld hl, wSound2FieldCursor + $1                ; $6BAC
    cp [hl]                                       ; $6BAF
    ret z                                         ; $6BB0

    ld [hl], a                                    ; $6BB1
    ld [wSound2FieldCursor + $2], a               ; $6BB2
    ret                                           ; $6BB5



; ================================================================================================================
; DjS2_Field03_Edit
; D.J. editor (mode $1F), SOUND II page, field $03: edits the field value with the keys and redraws it (one of
; three handlers per field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS2_Field03_ModDepth
; Calls: DjEd_StepValueA_UpRaises
; Reads: wSound2Modulation
; Writes: wSound2Modulation
; ================================================================================================================
; C
DjS2_Field03_Edit::
    ld a, [wSound2Modulation]                     ; $6BB6
    ld bc, $0063                                  ; $6BB9
    call DjEd_StepValueA_UpRaises                 ; $6BBC
    ld [wSound2Modulation], a                     ; $6BBF
    ret                                           ; $6BC2



; ================================================================================================================
; DjS2_Field03_DrawCursor
; D.J. editor (mode $1F), SOUND II page, field $03: draws the cursor on the field (one of three handlers per
; field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS2_Field03_ModDepth
; Calls: DjEd_DrawFieldCursor, Oam_AddMeta_B01_5D2B
; Reads: hFrameCounter
; ================================================================================================================
; C
DjS2_Field03_DrawCursor::
    ld bc, $661c                                  ; $6BC3
    ld a, $98                                     ; $6BC6
    call DjEd_DrawFieldCursor                     ; $6BC8
    ldh a, [hFrameCounter]                        ; $6BCB
    bit 4, a                                      ; $6BCD
    ret z                                         ; $6BCF

    ld bc, $6e2c                                  ; $6BD0
    ld a, $7d                                     ; $6BD3
    call Oam_AddMeta_B01_5D2B                     ; $6BD5
    ret                                           ; $6BD8



; ================================================================================================================
; DjS2_Field04_ModSpeed
; SOUND II field 4 (mod speed): A held, Up raises it and Down lowers it, 0-99 (`DjEd_StepValueA_UpRaises`);
; without A, Left: field 3; Right: field 5; Down: field 6 (the loop length; this field is kept for the way back).
; Each frame it also syncs the page cursor (`DjS2_Field04_SyncCursor`), edits (`DjS2_Field04_Edit`) and draws its
; cursor (`DjS2_Field04_DrawCursor`).
; -- cross-references, generated from the code --
; Calls: DjS2_Field04_DrawCursor, DjS2_Field04_Edit, DjS2_Field04_SyncCursor
; Reads: hKeysNew, wSound2FieldCursor
; Writes: wSndCursorPopFrames, wSound2FieldCursor
; Listed in: DjS2_FieldTbl
; ================================================================================================================
; C: handler of the DjS2 field cursor value 4
DjS2_Field04_ModSpeed::
    ; Cursor, value, drawing.
    call DjS2_Field04_SyncCursor                  ; $6BD9
    call DjS2_Field04_Edit                        ; $6BDC
    call DjS2_Field04_DrawCursor                  ; $6BDF

    ; Left: the field before.
    ldh a, [hKeysNew]                             ; $6BE2
    bit PADB_LEFT, a                              ; $6BE4
    jr z, jr_005_6bf5                             ; $6BE6

    ui_sfx $01                                    ; $6BE8
    ld a, $03                                     ; $6BEF
    ld [wSound2FieldCursor], a                    ; $6BF1
    ret                                           ; $6BF4


    ; Right: the field after.
jr_005_6bf5:
    bit 4, a                                      ; $6BF5
    jr z, jr_005_6c06                             ; $6BF7

    ui_sfx $01                                    ; $6BF9
    ld a, $05                                     ; $6C00
    ld [wSound2FieldCursor], a                    ; $6C02
    ret                                           ; $6C05


    ; Down: the loop length; this field is remembered for the way back.
jr_005_6c06:
    bit 7, a                                      ; $6C06
    ret z                                         ; $6C08

    ui_sfx $01                                    ; $6C09
    ld a, [wSound2FieldCursor]                    ; $6C10
    ld [wSound2FieldCursor + $2], a               ; $6C13
    ld a, $06                                     ; $6C16
    ld [wSound2FieldCursor], a                    ; $6C18
    xor a                                         ; $6C1B
    ld [wSndCursorPopFrames], a                   ; $6C1C
    ret                                           ; $6C1F



; ================================================================================================================
; DjS2_Field04_SyncCursor
; D.J. editor (mode $1F), SOUND II page, field $04: moves the page cursor onto the field (one of three handlers
; per field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS2_Field04_ModSpeed
; Reads: wSound2FieldCursor
; Writes: wSound2FieldCursor
; Takes the address of: wSound2FieldCursor
; ================================================================================================================
; C
DjS2_Field04_SyncCursor::
    ld a, [wSound2FieldCursor]                    ; $6C20
    ld hl, wSound2FieldCursor + $1                ; $6C23
    cp [hl]                                       ; $6C26
    ret z                                         ; $6C27

    ld [hl], a                                    ; $6C28
    ld [wSound2FieldCursor + $2], a               ; $6C29
    ret                                           ; $6C2C



; ================================================================================================================
; DjS2_Field04_Edit
; D.J. editor (mode $1F), SOUND II page, field $04: edits the field value with the keys and redraws it (one of
; three handlers per field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS2_Field04_ModSpeed
; Calls: DjEd_StepValueA_UpRaises
; Reads: wSound2Modulation
; Writes: wSound2Modulation
; ================================================================================================================
; C
DjS2_Field04_Edit::
    ld a, [wSound2Modulation + $1]                ; $6C2D
    ld bc, $0063                                  ; $6C30
    call DjEd_StepValueA_UpRaises                 ; $6C33
    ld [wSound2Modulation + $1], a                ; $6C36
    ret                                           ; $6C39



; ================================================================================================================
; DjS2_Field04_DrawCursor
; D.J. editor (mode $1F), SOUND II page, field $04: draws the cursor on the field (one of three handlers per
; field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS2_Field04_ModSpeed
; Calls: DjEd_DrawFieldCursor, Oam_AddMeta_B01_5D2B
; Reads: hFrameCounter
; ================================================================================================================
; C
DjS2_Field04_DrawCursor::
    ld bc, $661c                                  ; $6C3A
    ld a, $98                                     ; $6C3D
    call DjEd_DrawFieldCursor                     ; $6C3F
    ldh a, [hFrameCounter]                        ; $6C42
    bit 4, a                                      ; $6C44
    ret z                                         ; $6C46

    ld bc, $802c                                  ; $6C47
    ld a, $7d                                     ; $6C4A
    call Oam_AddMeta_B01_5D2B                     ; $6C4C
    ret                                           ; $6C4F



; ================================================================================================================
; DjS2_Field05_ModMode
; SOUND II field 5 (mod mode): A held, Down moves it on and Up back, 0-2 (`DjEd_StepValueA_DownRaises`); without
; A, Left: field 4; Down: field 6 (the loop length; this field is kept for the way back). Each frame it also syncs
; the page cursor (`DjS2_Field05_SyncCursor`), edits (`DjS2_Field05_Edit`) and draws its cursor
; (`DjS2_Field05_DrawCursor`).
; -- cross-references, generated from the code --
; Calls: DjS2_Field05_DrawCursor, DjS2_Field05_DrawMarker, DjS2_Field05_Edit, DjS2_Field05_SyncCursor
; Reads: hKeysNew, wSound2FieldCursor
; Writes: wSndCursorPopFrames, wSound2FieldCursor
; Listed in: DjS2_FieldTbl
; ================================================================================================================
; C: handler of the DjS2 field cursor value 5
DjS2_Field05_ModMode::
    ; Cursor, value, drawing.
    call DjS2_Field05_SyncCursor                  ; $6C50
    call DjS2_Field05_Edit                        ; $6C53
    call DjS2_Field05_DrawCursor                  ; $6C56

    ; Left: the field before.
    ldh a, [hKeysNew]                             ; $6C59
    bit PADB_LEFT, a                              ; $6C5B
    jr z, jr_005_6c6f                             ; $6C5D

    ui_sfx $01                                    ; $6C5F
    call DjS2_Field05_DrawMarker                  ; $6C66
    ld a, $04                                     ; $6C69
    ld [wSound2FieldCursor], a                    ; $6C6B
    ret                                           ; $6C6E


    ; Down: the loop length; this field is remembered for the way back.
jr_005_6c6f:
    bit 7, a                                      ; $6C6F
    ret z                                         ; $6C71

    ui_sfx $01                                    ; $6C72
    call DjS2_Field05_DrawMarker                  ; $6C79
    ld a, [wSound2FieldCursor]                    ; $6C7C
    ld [wSound2FieldCursor + $2], a               ; $6C7F
    ld a, $06                                     ; $6C82
    ld [wSound2FieldCursor], a                    ; $6C84
    xor a                                         ; $6C87
    ld [wSndCursorPopFrames], a                   ; $6C88
    ret                                           ; $6C8B



; ================================================================================================================
; DjS2_Field05_SyncCursor
; D.J. editor (mode $1F), SOUND II page, field $05: moves the page cursor onto the field (one of three handlers
; per field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS2_Field05_ModMode
; Calls: Vram_WriteByteSafe
; Reads: wSound2FieldCursor
; Writes: wSound2FieldCursor
; Takes the address of: wSound2FieldCursor
; ================================================================================================================
; C
DjS2_Field05_SyncCursor::
    ; Only when the field has just been entered; it is also noted for the way back.
    ld a, [wSound2FieldCursor]                    ; $6C8C
    ld hl, wSound2FieldCursor + $1                ; $6C8F
    cp [hl]                                       ; $6C92
    ret z                                         ; $6C93

    ; The three choices of the column in their open form.
    ld [hl], a                                    ; $6C94
    ld [wSound2FieldCursor + $2], a               ; $6C95
    ld a, $55                                     ; $6C98
    ld hl, $9871                                  ; $6C9A
    call Vram_WriteByteSafe                       ; $6C9D
    ld a, $55                                     ; $6CA0
    ld hl, $9891                                  ; $6CA2
    call Vram_WriteByteSafe                       ; $6CA5
    ld a, $55                                     ; $6CA8
    ld hl, $98b1                                  ; $6CAA
    call Vram_WriteByteSafe                       ; $6CAD
    ret                                           ; $6CB0



; ================================================================================================================
; DjS2_Field05_Edit
; D.J. editor (mode $1F), SOUND II page, field $05: edits the field value with the keys and redraws it (one of
; three handlers per field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS2_Field05_ModMode
; Calls: DjEd_StepValueA_DownRaises
; Reads: wSound2Modulation
; Writes: wSound2Modulation
; ================================================================================================================
; C
DjS2_Field05_Edit::
    ld a, [wSound2Modulation + $2]                ; $6CB1
    ld bc, $0002                                  ; $6CB4
    call DjEd_StepValueA_DownRaises               ; $6CB7
    ld [wSound2Modulation + $2], a                ; $6CBA
    ret                                           ; $6CBD



; ================================================================================================================
; DjS2_Field05_DrawCursor
; D.J. editor (mode $1F), SOUND II page, field $05: draws the cursor on the field (one of three handlers per
; field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS2_Field05_ModMode
; Calls: DjEd_DrawFieldCursor, Oam_AddMeta_B01_5D2B
; Reads: hFrameCounter, wSound2Modulation
; ================================================================================================================
; C
DjS2_Field05_DrawCursor::
    ; The frame of the field.
    ld bc, $661c                                  ; $6CBE
    ld a, $98                                     ; $6CC1
    call DjEd_DrawFieldCursor                     ; $6CC3

    ; 16 frames in 32: the hand beside the current choice, 8 pixels per choice.
    ldh a, [hFrameCounter]                        ; $6CC6
    bit 4, a                                      ; $6CC8
    ret z                                         ; $6CCA

    ld a, [wSound2Modulation + $2]                ; $6CCB
    swap a                                        ; $6CCE
    srl a                                         ; $6CD0
    add $21                                       ; $6CD2
    ld c, a                                       ; $6CD4
    ld b, $8d                                     ; $6CD5
    ld a, $79                                     ; $6CD7
    call Oam_AddMeta_B01_5D2B                     ; $6CD9
    ret                                           ; $6CDC



; ================================================================================================================
; DjS2_Field05_DrawMarker
; D.J. editor (mode $1F), SOUND II page: C from the code: draws the marker of SOUND II field 5 (modulation mode).
; -- cross-references, generated from the code --
; Called by: DjS2_Field05_ModMode
; Calls: Vram_WriteByteSafe
; Reads: wSound2Modulation
; ================================================================================================================
; C: L3 pass: no organic run reached it (BGB replays, BGB scenarios, core organic runs); C from the code: draws the
; marker of SOUND II field 5 (modulation mode)
DjS2_Field05_DrawMarker::
    ld a, [wSound2Modulation + $2]                ; $6CDD
    swap a                                        ; $6CE0
    sla a                                         ; $6CE2
    ld c, a                                       ; $6CE4
    ld b, $00                                     ; $6CE5
    ld hl, $9871                                  ; $6CE7
    add hl, bc                                    ; $6CEA
    ld a, $ca                                     ; $6CEB
    call Vram_WriteByteSafe                       ; $6CED
    ret                                           ; $6CF0



; ================================================================================================================
; DjS2_Field06_LoopLength
; SOUND II field 6 (loop length): A held, Up raises it and Down lowers it, 2-16 (`DjEd_StepValueA_UpRaises`);
; without A, Up: back to the field it came from; Down: field 7. Each frame it also syncs the page cursor
; (`DjS2_Field06_SyncCursor`), edits (`DjS2_Field06_Edit`) and draws its cursor (`DjS2_Field06_DrawCursor`).
; -- cross-references, generated from the code --
; Calls: DjEd_DrawLoopBar, DjS2_Field06_DrawCursor, DjS2_Field06_Edit, DjS2_Field06_SyncCursor
; Reads: hKeysNew, wSound2FieldCursor
; Writes: wSndCursorPopFrames, wSound2FieldCursor
; Listed in: DjS2_FieldTbl
; ================================================================================================================
; C: handler of the DjS2 field cursor value 6
DjS2_Field06_LoopLength::
    ; Cursor, value, drawing.
    call DjS2_Field06_SyncCursor                  ; $6CF1
    call DjS2_Field06_Edit                        ; $6CF4
    call DjS2_Field06_DrawCursor                  ; $6CF7

    ; Up: back to the field the cursor came from.
    ldh a, [hKeysNew]                             ; $6CFA
    bit PADB_UP, a                                ; $6CFC
    jr z, jr_005_6d12                             ; $6CFE

    ui_sfx $01                                    ; $6D00
    ld a, [wSound2FieldCursor + $2]               ; $6D07
    ld [wSound2FieldCursor], a                    ; $6D0A
    xor a                                         ; $6D0D
    ld [wSndCursorPopFrames], a                   ; $6D0E
    ret                                           ; $6D11


    ; Down: the notes.
jr_005_6d12:
    bit 7, a                                      ; $6D12
    ret z                                         ; $6D14

    ui_sfx $01                                    ; $6D15
    call DjEd_DrawLoopBar                         ; $6D1C
    ld a, $07                                     ; $6D1F
    ld [wSound2FieldCursor], a                    ; $6D21
    xor a                                         ; $6D24
    ld [wSndCursorPopFrames], a                   ; $6D25
    ret                                           ; $6D28



; ================================================================================================================
; DjS2_Field06_SyncCursor
; D.J. editor (mode $1F), SOUND II page, field $06: moves the page cursor onto the field (one of three handlers
; per field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS2_Field06_LoopLength
; Reads: wSound2FieldCursor
; Takes the address of: wSound2FieldCursor
; ================================================================================================================
; C
DjS2_Field06_SyncCursor::
    ld a, [wSound2FieldCursor]                    ; $6D29
    ld hl, wSound2FieldCursor + $1                ; $6D2C
    cp [hl]                                       ; $6D2F
    ret z                                         ; $6D30

    ld [hl], a                                    ; $6D31
    ret                                           ; $6D32



; ================================================================================================================
; DjS2_Field06_Edit
; D.J. editor (mode $1F), SOUND II page, field $06: edits the field value with the keys and redraws it (one of
; three handlers per field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS2_Field06_LoopLength
; Calls: DjEd_StepValueA_LeftRight, DjEd_StepValueA_UpRaises
; Reads: wLoopLengths
; Writes: wLoopLengths
; ================================================================================================================
; C
DjS2_Field06_Edit::
    ld a, [wLoopLengths + $1]                     ; $6D33
    ld bc, $0210                                  ; $6D36
    call DjEd_StepValueA_UpRaises                 ; $6D39
    ld [wLoopLengths + $1], a                     ; $6D3C
    ld a, [wLoopLengths + $1]                     ; $6D3F
    ld bc, $0210                                  ; $6D42
    call DjEd_StepValueA_LeftRight                ; $6D45
    ld [wLoopLengths + $1], a                     ; $6D48
    ret                                           ; $6D4B



; ================================================================================================================
; DjS2_Field06_DrawCursor
; D.J. editor (mode $1F), SOUND II page, field $06: draws the cursor on the field (one of three handlers per
; field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS2_Field06_LoopLength
; Calls: DjEd_DrawFieldCursor, Oam_AddMeta_B01_5D2B
; Reads: hFrameCounter
; ================================================================================================================
; C
DjS2_Field06_DrawCursor::
    ld bc, $053d                                  ; $6D4C
    ld a, $9b                                     ; $6D4F
    call DjEd_DrawFieldCursor                     ; $6D51
    ldh a, [hFrameCounter]                        ; $6D54
    bit 4, a                                      ; $6D56
    ret z                                         ; $6D58

    ld bc, $0e46                                  ; $6D59
    ld a, $7d                                     ; $6D5C
    call Oam_AddMeta_B01_5D2B                     ; $6D5E
    ret                                           ; $6D61



; ================================================================================================================
; DjS2_Field07_NoteGrid
; D.J. editor (mode $1F), SOUND II page: Handler of the DjS2 field cursor value 7.
; -- cross-references, generated from the code --
; Calls: DjS2_Field07_DrawCursor, DjS2_Field07_Edit, DjS2_Field07_SyncCursor
; Reads: hKeysNew
; Writes: wSndCursorPopFrames, wSound2FieldCursor
; Listed in: DjS2_FieldTbl
; ================================================================================================================
; C: handler of the DjS2 field cursor value 7
DjS2_Field07_NoteGrid::
    ; Cursor, step, drawing.
    call DjS2_Field07_SyncCursor                  ; $6D62
    call DjS2_Field07_Edit                        ; $6D65
    call DjS2_Field07_DrawCursor                  ; $6D68

    ; Up: the loop length.
    ldh a, [hKeysNew]                             ; $6D6B
    bit PADB_UP, a                                ; $6D6D
    jr z, jr_005_6d82                             ; $6D6F

    ui_sfx $01                                    ; $6D71
    ld a, $06                                     ; $6D78
    ld [wSound2FieldCursor], a                    ; $6D7A
    xor a                                         ; $6D7D
    ld [wSndCursorPopFrames], a                   ; $6D7E
    ret                                           ; $6D81


    ; Start: the stereo of the step.
jr_005_6d82:
    bit 3, a                                      ; $6D82
    jr z, jr_005_6d93                             ; $6D84

    ui_sfx $04                                    ; $6D86
    ld a, $09                                     ; $6D8D
    ld [wSound2FieldCursor], a                    ; $6D8F
    ret                                           ; $6D92


    ; A: its note.
jr_005_6d93:
    bit 0, a                                      ; $6D93
    ret z                                         ; $6D95

    ui_sfx $04                                    ; $6D96
    ld a, $08                                     ; $6D9D
    ld [wSound2FieldCursor], a                    ; $6D9F
    ret                                           ; $6DA2



; ================================================================================================================
; DjS2_Field07_SyncCursor
; D.J. editor (mode $1F), SOUND II page, field $07: moves the page cursor onto the field (one of three handlers
; per field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS2_Field07_NoteGrid
; Reads: wSound2FieldCursor
; Takes the address of: wSound2FieldCursor
; ================================================================================================================
; C
DjS2_Field07_SyncCursor::
    ld a, [wSound2FieldCursor]                    ; $6DA3
    ld hl, wSound2FieldCursor + $1                ; $6DA6
    cp [hl]                                       ; $6DA9
    ret z                                         ; $6DAA

    ld [hl], a                                    ; $6DAB
    ret                                           ; $6DAC



; ================================================================================================================
; DjS2_Field07_Edit
; D.J. editor (mode $1F), SOUND II page, field $07: edits the field value with the keys and redraws it (one of
; three handlers per field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS2_Field07_NoteGrid
; Calls: DjEd_DrawNoteRowOffset, DjEd_StepLeftRight
; Reads: hKeysNew, wSound2NoteCursor
; Writes: wSound2NoteCursor
; Takes the address of: wSound2Notes
; ================================================================================================================
; C
DjS2_Field07_Edit::
    ; Left / Right: the step, 0 to 15.
    ld a, [wSound2NoteCursor]                     ; $6DAD
    ld bc, $000f                                  ; $6DB0
    call DjEd_StepLeftRight                       ; $6DB3

    ; Down: its note is removed.
    ld [wSound2NoteCursor], a                     ; $6DB6
    ld a, [wSound2NoteCursor]                     ; $6DB9
    ld c, a                                       ; $6DBC
    ld b, $00                                     ; $6DBD
    ld hl, wSound2Notes                           ; $6DBF
    add hl, bc                                    ; $6DC2
    ldh a, [hKeysNew]                             ; $6DC3
    bit PADB_DOWN, a                              ; $6DC5
    ret z                                         ; $6DC7

    xor a                                         ; $6DC8
    ld [hl], a                                    ; $6DC9
    ld a, [wSound2NoteCursor]                     ; $6DCA
    ld hl, wSound2Notes                           ; $6DCD
    call DjEd_DrawNoteRowOffset                   ; $6DD0
    ret                                           ; $6DD3



; ================================================================================================================
; DjS2_Field07_DrawCursor
; D.J. editor (mode $1F), SOUND II page, field $07: draws the cursor on the field (one of three handlers per
; field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS2_Field07_NoteGrid
; Calls: DjEd_DrawFieldCursor, DjEd_DrawNoteColumn, DjEd_DrawNoteMarker, DjEd_DrawNoteStepCursor,
;     Oam_AddMeta_B01_5D2B
; Reads: hFrameCounter, wSound2NoteCursor
; Takes the address of: wSound2Notes, wSound2Stereo
; ================================================================================================================
; C
DjS2_Field07_DrawCursor::
    ; The frame of the field.
    ld bc, $0557                                  ; $6DD4
    ld a, $9e                                     ; $6DD7
    call DjEd_DrawFieldCursor                     ; $6DD9

    ; The hand under the step, 16 frames in 32.
    ldh a, [hFrameCounter]                        ; $6DDC
    bit 4, a                                      ; $6DDE
    jr z, jr_005_6df5                             ; $6DE0

    ld a, [wSound2NoteCursor]                     ; $6DE2
    sla a                                         ; $6DE5
    sla a                                         ; $6DE7
    sla a                                         ; $6DE9
    add $1d                                       ; $6DEB
    ld b, a                                       ; $6DED
    ld c, $57                                     ; $6DEE
    ld a, $7c                                     ; $6DF0
    call Oam_AddMeta_B01_5D2B                     ; $6DF2

    ; The step's own marks: note, name, stereo.
jr_005_6df5:
    ld a, [wSound2NoteCursor]                     ; $6DF5
    call DjEd_DrawNoteMarker                      ; $6DF8
    ld hl, wSound2Notes                           ; $6DFB
    ld a, [wSound2NoteCursor]                     ; $6DFE
    call DjEd_DrawNoteStepCursor                  ; $6E01
    ld e, $00                                     ; $6E04
    ld hl, wSound2Stereo                          ; $6E06
    ld a, [wSound2NoteCursor]                     ; $6E09
    call DjEd_DrawNoteColumn                      ; $6E0C
    ret                                           ; $6E0F



; ================================================================================================================
; DjS2_Field08_NoteEdit
; D.J. editor (mode $1F), SOUND II page: Handler of the DjS2 field cursor value 8.
; -- cross-references, generated from the code --
; Calls: DjS2_Field08_DrawCursor, DjS2_Field08_DrawMarker, DjS2_Field08_Edit, DjS2_Field08_SyncCursor
; Reads: hKeysHeld
; Writes: wSound2FieldCursor
; Listed in: DjS2_FieldTbl
; ================================================================================================================
; C: handler of the DjS2 field cursor value 8
DjS2_Field08_NoteEdit::
    call DjS2_Field08_SyncCursor                  ; $6E10
    call DjS2_Field08_Edit                        ; $6E13
    call DjS2_Field08_DrawCursor                  ; $6E16
    ldh a, [hKeysHeld]                            ; $6E19
    bit PADB_A, a                                 ; $6E1B
    ret nz                                        ; $6E1D

    ui_sfx $05                                    ; $6E1E
    call DjS2_Field08_DrawMarker                  ; $6E25
    ld a, $07                                     ; $6E28
    ld [wSound2FieldCursor], a                    ; $6E2A
    ret                                           ; $6E2D



; ================================================================================================================
; DjS2_Field08_SyncCursor
; D.J. editor (mode $1F), SOUND II page, field $08: moves the page cursor onto the field (one of three handlers
; per field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS2_Field08_NoteEdit
; Reads: wSound2FieldCursor
; Takes the address of: wSound2FieldCursor
; ================================================================================================================
; C
DjS2_Field08_SyncCursor::
    ld a, [wSound2FieldCursor]                    ; $6E2E
    ld hl, wSound2FieldCursor + $1                ; $6E31
    cp [hl]                                       ; $6E34
    ret z                                         ; $6E35

    ld [hl], a                                    ; $6E36
    ret                                           ; $6E37



; ================================================================================================================
; DjS2_Field08_Edit
; D.J. editor (mode $1F), SOUND II page, field $08: edits the field value with the keys and redraws it (one of
; three handlers per field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS2_Field08_NoteEdit
; Calls: DjEd_StepLeftRight, DjS2_Field08_DrawMarker
; Reads: wSound2NoteCursor
; Takes the address of: wSound2Notes
; ================================================================================================================
; C
DjS2_Field08_Edit::
    ; Left / Right: the note of the step, 0 to $25.
    ld a, [wSound2NoteCursor]                     ; $6E38
    ld c, a                                       ; $6E3B
    ld b, $00                                     ; $6E3C
    ld hl, wSound2Notes                           ; $6E3E
    add hl, bc                                    ; $6E41
    ld bc, $0025                                  ; $6E42
    ld a, [hl]                                    ; $6E45
    push hl                                       ; $6E46
    call DjEd_StepLeftRight                       ; $6E47

    ; A new one is stored and shown.
    pop hl                                        ; $6E4A
    cp [hl]                                       ; $6E4B
    ret z                                         ; $6E4C

    ld [hl], a                                    ; $6E4D
    call DjS2_Field08_DrawMarker                  ; $6E4E
    ret                                           ; $6E51



; ================================================================================================================
; DjS2_Field08_DrawCursor
; D.J. editor (mode $1F), SOUND II page, field $08: draws the cursor on the field (one of three handlers per
; field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS2_Field08_NoteEdit
; Calls: DjEd_DrawFieldCursor, DjEd_DrawNoteColumn, DjEd_DrawNoteCursorBlink, DjEd_DrawNoteStepCursor,
;     Oam_AddMeta_B01_5D2B
; Reads: hKeysHeld, wSound2NoteCursor
; Takes the address of: wSound2Notes, wSound2Stereo
; ================================================================================================================
; C
DjS2_Field08_DrawCursor::
    ; The frame of the field.
    ld bc, $0557                                  ; $6E52
    ld a, $9e                                     ; $6E55
    call DjEd_DrawFieldCursor                     ; $6E57

    ; The note; it blinks while no direction is held.
    ld hl, wSound2Notes                           ; $6E5A
    ld a, [wSound2NoteCursor]                     ; $6E5D
    call DjEd_DrawNoteStepCursor                  ; $6E60
    ldh a, [hKeysHeld]                            ; $6E63
    and PADF_RIGHT | PADF_LEFT                    ; $6E65
    ld hl, wSound2Notes                           ; $6E67
    ld a, [wSound2NoteCursor]                     ; $6E6A
    call z, DjEd_DrawNoteCursorBlink              ; $6E6D

    ; The hand under the step, steady here.
    ld a, [wSound2NoteCursor]                     ; $6E70
    sla a                                         ; $6E73
    sla a                                         ; $6E75
    sla a                                         ; $6E77
    add $1d                                       ; $6E79
    ld b, a                                       ; $6E7B
    ld c, $57                                     ; $6E7C
    ld a, $7c                                     ; $6E7E
    call Oam_AddMeta_B01_5D2B                     ; $6E80

    ; The stereo of the step.
    ld e, $00                                     ; $6E83
    ld hl, wSound2Stereo                          ; $6E85
    ld a, [wSound2NoteCursor]                     ; $6E88
    call DjEd_DrawNoteColumn                      ; $6E8B
    ret                                           ; $6E8E



; ================================================================================================================
; DjS2_Field08_DrawMarker
; D.J. editor (mode $1F), SOUND II page: C from the code: draws the marker of SOUND II field 8 (note edit).
; -- cross-references, generated from the code --
; Called by: DjS2_Field08_Edit, DjS2_Field08_NoteEdit
; Calls: DjEd_DrawNoteRowOffset
; Reads: wSound2NoteCursor
; Takes the address of: wSound2Notes
; ================================================================================================================
; C: L3 pass: no organic run reached it (BGB replays, BGB scenarios, core organic runs); C from the code: draws the
; marker of SOUND II field 8 (note edit)
DjS2_Field08_DrawMarker::
    ld a, [wSound2NoteCursor]                     ; $6E8F
    ld hl, wSound2Notes                           ; $6E92
    call DjEd_DrawNoteRowOffset                   ; $6E95
    ret                                           ; $6E98



; ================================================================================================================
; DjS2_Field09_StereoEdit
; D.J. editor (mode $1F), SOUND II page: Handler of the DjS2 field cursor value 9.
; -- cross-references, generated from the code --
; Calls: DjS2_Field09_DrawCursor, DjS2_Field09_Edit, DjS2_Field09_SyncCursor
; Reads: hKeysHeld
; Writes: wSound2FieldCursor
; Listed in: DjS2_FieldTbl
; ================================================================================================================
; C: handler of the DjS2 field cursor value 9
DjS2_Field09_StereoEdit::
    call DjS2_Field09_SyncCursor                  ; $6E99
    call DjS2_Field09_Edit                        ; $6E9C
    call DjS2_Field09_DrawCursor                  ; $6E9F
    ldh a, [hKeysHeld]                            ; $6EA2
    bit PADB_START, a                             ; $6EA4
    ret nz                                        ; $6EA6

    ui_sfx $05                                    ; $6EA7
    ld a, $07                                     ; $6EAE
    ld [wSound2FieldCursor], a                    ; $6EB0
    ret                                           ; $6EB3



; ================================================================================================================
; DjS2_Field09_SyncCursor
; D.J. editor (mode $1F), SOUND II page, field $09: moves the page cursor onto the field (one of three handlers
; per field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS2_Field09_StereoEdit
; Reads: wSound2FieldCursor, wSound2NoteCursor
; Writes: wSound2StereoEdit
; Takes the address of: wSound2FieldCursor, wSound2Stereo
; ================================================================================================================
; C
DjS2_Field09_SyncCursor::
    ; Only when the field has just been entered.
    ld a, [wSound2FieldCursor]                    ; $6EB4
    ld hl, wSound2FieldCursor + $1                ; $6EB7
    cp [hl]                                       ; $6EBA
    ret z                                         ; $6EBB

    ; A copy of the step's stereo code to work on.
    ld [hl], a                                    ; $6EBC
    ld a, [wSound2NoteCursor]                     ; $6EBD
    ld c, a                                       ; $6EC0
    ld b, $00                                     ; $6EC1
    ld hl, wSound2Stereo                          ; $6EC3
    add hl, bc                                    ; $6EC6
    ld a, [hl]                                    ; $6EC7
    and $03                                       ; $6EC8
    ld [wSound2StereoEdit], a                     ; $6ECA
    ret                                           ; $6ECD



; ================================================================================================================
; DjS2_Field09_Edit
; D.J. editor (mode $1F), SOUND II page, field $09: edits the field value with the keys and redraws it (one of
; three handlers per field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS2_Field09_StereoEdit
; Calls: DjEd_StepLeftRight
; Reads: wSound2NoteCursor, wSound2StereoEdit
; Writes: wSound2StereoEdit
; Takes the address of: wSound2Stereo
; ================================================================================================================
; C
DjS2_Field09_Edit::
    ld a, [wSound2StereoEdit]                     ; $6ECE
    ld bc, $0002                                  ; $6ED1
    call DjEd_StepLeftRight                       ; $6ED4
    ld [wSound2StereoEdit], a                     ; $6ED7
    ld a, [wSound2NoteCursor]                     ; $6EDA
    ld c, a                                       ; $6EDD
    ld b, $00                                     ; $6EDE
    ld hl, wSound2Stereo                          ; $6EE0
    add hl, bc                                    ; $6EE3
    ld a, [wSound2StereoEdit]                     ; $6EE4
    ld [hl], a                                    ; $6EE7
    ret                                           ; $6EE8



; ================================================================================================================
; DjS2_Field09_DrawCursor
; D.J. editor (mode $1F), SOUND II page, field $09: draws the cursor on the field (one of three handlers per
; field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjS2_Field09_StereoEdit
; Calls: DjEd_DrawFieldCursor, DjEd_DrawNoteColumn, DjEd_DrawNoteStepCursor, Oam_AddMeta_B01_5D2B
; Reads: hFrameCounter, wSound2NoteCursor
; Takes the address of: wSound2Notes, wSound2Stereo
; ================================================================================================================
; C
DjS2_Field09_DrawCursor::
    ; The frame of the field.
    ld bc, $0557                                  ; $6EE9
    ld a, $9e                                     ; $6EEC
    call DjEd_DrawFieldCursor                     ; $6EEE

    ; The hand under the step, steady here.
    ld a, [wSound2NoteCursor]                     ; $6EF1
    sla a                                         ; $6EF4
    sla a                                         ; $6EF6
    sla a                                         ; $6EF8
    add $1d                                       ; $6EFA
    ld b, a                                       ; $6EFC
    ld c, $57                                     ; $6EFD
    ld a, $7c                                     ; $6EFF
    call Oam_AddMeta_B01_5D2B                     ; $6F01

    ; The note.
    ld hl, wSound2Notes                           ; $6F04
    ld a, [wSound2NoteCursor]                     ; $6F07
    call DjEd_DrawNoteStepCursor                  ; $6F0A

    ; The stereo sign blinks, 8 frames each way.
    ldh a, [hFrameCounter]                        ; $6F0D
    srl a                                         ; $6F0F
    srl a                                         ; $6F11
    srl a                                         ; $6F13
    and $01                                       ; $6F15
    ld e, a                                       ; $6F17
    ld hl, wSound2Stereo                          ; $6F18
    ld a, [wSound2NoteCursor]                     ; $6F1B
    call DjEd_DrawNoteColumn                      ; $6F1E
    ret                                           ; $6F21



; ================================================================================================================
; DjS2_WaveRedrawTick
; D.J. editor, SOUND II page: the frame tick of the wave redraw.
; -- cross-references, generated from the code --
; Called by: Mode1F_State0A_PageSound2
; Calls: DjEd_DrawLoopBar, DjEd_StepAndDrawPlayCursor
; Reads: wLoopLengths, wSound2FieldCursor, wSound2PlayStep
; ================================================================================================================
; C
DjS2_WaveRedrawTick::
    ; The cursor on the step that plays.
    ld a, [wLoopLengths + $1]                     ; $6F22
    ld c, a                                       ; $6F25
    ld a, [wSound2PlayStep]                       ; $6F26
    call DjEd_StepAndDrawPlayCursor               ; $6F29

    ; These three fields take the place of the bar.
    ld a, [wSound2FieldCursor]                    ; $6F2C
    cp $07                                        ; $6F2F
    ret z                                         ; $6F31

    cp $08                                        ; $6F32
    ret z                                         ; $6F34

    cp $09                                        ; $6F35
    ret z                                         ; $6F37

    call DjEd_DrawLoopBar                         ; $6F38
    ret                                           ; $6F3B



; ================================================================================================================
; DjS2_WaveRedrawStart
; D.J. editor, SOUND II page: starts the wave redraw.
; -- cross-references, generated from the code --
; Called by: DjS2_Field00_Edit, DjS2_Field00_SyncCursor, DjS2_Field01_SyncCursor
; Writes: wWaveGraphPhase
; ================================================================================================================
; C: D8F1 = 4
DjS2_WaveRedrawStart::
    ld a, $04                                     ; $6F3C
    ld [wWaveGraphPhase], a                       ; $6F3E
    ret                                           ; $6F41



; ================================================================================================================
; DjS2_WaveRedrawColumns
; D.J. editor (mode $1F), SOUND II page: 8 columns per frame.
; -- cross-references, generated from the code --
; Called by: Mode1F_State0A_PageSound2
; Calls: DjS2_WaveGraphColumn
; Reads: wWaveGraphPhase
; Writes: wWaveGraphPhase
; Takes the address of: wWaveStaging
; ================================================================================================================
; C: 8 columns per frame
DjS2_WaveRedrawColumns::
    ; Four phases, from the last 8 samples to the first.
    ld a, [wWaveGraphPhase]                       ; $6F42
    and a                                         ; $6F45
    ret z                                         ; $6F46

    dec a                                         ; $6F47
    ld [wWaveGraphPhase], a                       ; $6F48
    sla a                                         ; $6F4B
    sla a                                         ; $6F4D
    sla a                                         ; $6F4F
    ld c, a                                       ; $6F51
    ld b, $00                                     ; $6F52
    ld hl, wWaveStaging                           ; $6F54
    add hl, bc                                    ; $6F57
    ld b, $08                                     ; $6F58

    ; One column per sample.
jr_005_6f5a:
    ld a, [hl+]                                   ; $6F5A
    push bc                                       ; $6F5B
    call DjS2_WaveGraphColumn                     ; $6F5C
    pop bc                                        ; $6F5F
    inc c                                         ; $6F60
    dec b                                         ; $6F61
    jr nz, jr_005_6f5a                            ; $6F62

    ret                                           ; $6F64



; ================================================================================================================
; DjS2_WaveGraphColumn
; One column of the wave graph: HL = `wLevelTileStaging` + 1 + the tile offset from bits 2-4 of C, then 15 rows
; drawn. (I)
; -- cross-references, generated from the code --
; Called by: DjS2_Field01_Edit, DjS2_WaveRedrawColumns
; Takes the address of: wLevelTileStaging
; ================================================================================================================
; C: L3 pass: not reached by the 206 BGB replays; executed in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz)
DjS2_WaveGraphColumn::
    ; Two pixels per sample, 4 samples per tile: the tile is C / 4, on two rows of 4. Falls through to the 15 levels.
    push hl                                       ; $6F65
    push af                                       ; $6F66
    ld a, c                                       ; $6F67
    and $0c                                       ; $6F68
    swap a                                        ; $6F6A
    ld e, a                                       ; $6F6C
    ld a, c                                       ; $6F6D
    and $10                                       ; $6F6E
    swap a                                        ; $6F70
    ld d, a                                       ; $6F72
    ld hl, wLevelTileStaging + $1                 ; $6F73
    add hl, de                                    ; $6F76
    pop af                                        ; $6F77
    ld b, $0f                                     ; $6F78


; ================================================================================================================
; DjS2_WaveGraphColumn_RowLoop
; D.J. editor (mode $1F), SOUND II page: Per-row loop top of one wave-graph column (B counts down, bit 3 of B
; selects the compare direction).
; -- cross-references, generated from the code --
; Writes: wWaveRedrawCountdown
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: per-row loop top of one wave-graph column (B counts down, bit 3 of B selects the compare direction) (branch
; target; code read)
DjS2_WaveGraphColumn_RowLoop::
    push af                                       ; $6F7A

    ; Rows from the top: in the upper half (bit 3 of B) a row lights while the sample is at or above it, in the lower
    ; half while it is at or below it.
    bit 3, b                                      ; $6F7B
    jr z, jr_005_6f84                             ; $6F7D

    cp b                                          ; $6F7F
    jr c, jr_005_6fa0                             ; $6F80

    jr jr_005_6f89                                ; $6F82

jr_005_6f84:
    cp b                                          ; $6F84
    jr z, jr_005_6f89                             ; $6F85

    jr nc, jr_005_6fa0                            ; $6F87

jr_005_6f89:
    push hl                                       ; $6F89
    ld a, c                                       ; $6F8A
    and $03                                       ; $6F8B
    ld e, a                                       ; $6F8D
    ld d, $00                                     ; $6F8E

    ; Lit: the column's bit (by C AND 3) set in both planes.
    ld hl, DjS2_WaveGraphColumn_Tbl6FC5           ; $6F90
    add hl, de                                    ; $6F93
    ld a, [hl]                                    ; $6F94
    pop hl                                        ; $6F95
    push af                                       ; $6F96
    or [hl]                                       ; $6F97
    ld [hl], a                                    ; $6F98
    pop af                                        ; $6F99
    inc l                                         ; $6F9A
    inc l                                         ; $6F9B
    or [hl]                                       ; $6F9C
    ld [hl], a                                    ; $6F9D
    jr jr_005_6fb5                                ; $6F9E

jr_005_6fa0:
    push hl                                       ; $6FA0
    ld a, c                                       ; $6FA1
    and $03                                       ; $6FA2
    ld e, a                                       ; $6FA4
    ld d, $00                                     ; $6FA5

    ; Unlit: the bit cleared in both planes.
    ld hl, DjS2_WaveGraphColumn_Tbl6FC9           ; $6FA7
    add hl, de                                    ; $6FAA
    ld a, [hl]                                    ; $6FAB
    pop hl                                        ; $6FAC
    push af                                       ; $6FAD
    and [hl]                                      ; $6FAE
    ld [hl], a                                    ; $6FAF
    pop af                                        ; $6FB0
    inc l                                         ; $6FB1
    inc l                                         ; $6FB2
    and [hl]                                      ; $6FB3
    ld [hl], a                                    ; $6FB4

jr_005_6fb5:
    inc l                                         ; $6FB5
    inc l                                         ; $6FB6
    pop af                                        ; $6FB7
    dec b                                         ; $6FB8
    bit 7, b                                      ; $6FB9
    jp z, DjS2_WaveGraphColumn_RowLoop            ; $6FBB

    pop hl                                        ; $6FBE

    ; Last row: a redraw countdown of 3.
    ld a, $03                                     ; $6FBF
    ld [wWaveRedrawCountdown], a                  ; $6FC1
    ret                                           ; $6FC4



; ================================================================================================================
; DjS2_WaveGraphColumn_Tbl6FC5
; -- cross-references, generated from the code --
; Data: 4 bytes
; Address taken by: DjS2_WaveGraphColumn_RowLoop
; ================================================================================================================
; C: auto: 4 bytes, bytes; referenced by DjS2_WaveGraphColumn. L3 pass: not reached by the 206 BGB replays; read in
; the organic runs of the core emulator (coverage/results/merged_state/cov.npz, first read in mode 1F)
DjS2_WaveGraphColumn_Tbl6FC5::
    db $c0, $30, $0c, $03


; ================================================================================================================
; DjS2_WaveGraphColumn_Tbl6FC9
; -- cross-references, generated from the code --
; Data: 4 bytes
; Address taken by: DjS2_WaveGraphColumn_RowLoop
; ================================================================================================================
; C: auto: 4 bytes, bytes; referenced by DjS2_WaveGraphColumn. L3 pass: not reached by the 206 BGB replays; read in
; the organic runs of the core emulator (coverage/results/merged_state/cov.npz, first read in mode 1F)
DjS2_WaveGraphColumn_Tbl6FC9::
    db $3f, $cf, $f3, $fc


; ================================================================================================================
; DjS2_WaveGraphToVram
; D.J. editor (mode $1F), SOUND II page: Copies the wave graph to VRAM $9200 / $9300.
; -- cross-references, generated from the code --
; Called by: Mode1F_State0A_PageSound2
; Calls: Vram_CopyFromBank
; Reads: wWaveRedrawCountdown
; Writes: wWaveRedrawCountdown
; Takes the address of: wLevelTileStaging
; ================================================================================================================
; C: copies the wave graph to VRAM $9200 / $9300
DjS2_WaveGraphToVram::
    ; Two frames of copying, so that each fits in a frame.
    ld a, [wWaveRedrawCountdown]                  ; $6FCD
    and a                                         ; $6FD0
    ret z                                         ; $6FD1

    dec a                                         ; $6FD2
    ld [wWaveRedrawCountdown], a                  ; $6FD3
    jr nz, jr_005_6ff5                            ; $6FD6

    ; The last one: the bottom half.
    ld a, $00                                     ; $6FD8
    ld hl, wLevelTileStaging + $100               ; $6FDA
    ld de, $9200                                  ; $6FDD
    ld bc, $0080                                  ; $6FE0
    call Vram_CopyFromBank                        ; $6FE3
    ld a, $00                                     ; $6FE6
    ld hl, wLevelTileStaging + $180               ; $6FE8
    ld de, $9300                                  ; $6FEB
    ld bc, $0080                                  ; $6FEE
    call Vram_CopyFromBank                        ; $6FF1
    ret                                           ; $6FF4


    ; The one before.
jr_005_6ff5:
    cp $01                                        ; $6FF5
    ret nz                                        ; $6FF7

    ; The top half.
    ld a, $00                                     ; $6FF8
    ld hl, wLevelTileStaging                      ; $6FFA
    ld de, $9000                                  ; $6FFD
    ld bc, $0080                                  ; $7000
    call Vram_CopyFromBank                        ; $7003
    ld a, $00                                     ; $7006
    ld hl, wLevelTileStaging + $80                ; $7008
    ld de, $9100                                  ; $700B
    ld bc, $0080                                  ; $700E
    call Vram_CopyFromBank                        ; $7011
    ret                                           ; $7014



; ================================================================================================================
; DjNs_DrawAllValues
; D.J. editor, NOISE page: draws every value.
; -- cross-references, generated from the code --
; Called by: Mode1F_State0B_PageNoise
; Calls: DjEd_DrawEnvPeriodDigit, DjEd_DrawLengthDigit, DjEd_DrawLoopDigitsAndPrint, DjEd_DrawVolumeDigits
; Reads: wNoiseEnvelope, wNoiseGateLoop
; ================================================================================================================
; C
DjNs_DrawAllValues::
    ld a, [wNoiseEnvelope + $2]                   ; $7015
    call DjEd_DrawVolumeDigits                    ; $7018
    ld a, [wNoiseEnvelope + $1]                   ; $701B
    call DjEd_DrawEnvPeriodDigit                  ; $701E
    ld a, [wNoiseGateLoop]                        ; $7021
    call DjEd_DrawLengthDigit                     ; $7024
    ld a, [wNoiseGateLoop + $1]                   ; $7027
    call DjEd_DrawLoopDigitsAndPrint              ; $702A
    ret                                           ; $702D



; ================================================================================================================
; DjNs_Field00_EnvDir
; NOISE field 0 (env dir): A held, Down moves it on and Up back, 0-1 (`DjEd_StepValueA_DownRaises`); without A,
; Right: field 1; Down: field 4 (the loop length; this field is kept for the way back). Each frame it also syncs
; the page cursor (`DjNs_Field00_SyncCursor`), edits (`DjNs_Field00_Edit`) and draws its cursor
; (`DjNs_Field00_DrawCursor`).
; -- cross-references, generated from the code --
; Calls: DjNs_Field00_DrawCursor, DjNs_Field00_Edit, DjNs_Field00_SyncCursor
; Reads: hKeysNew, wNoiseFieldCursor
; Writes: wNoiseFieldCursor, wSndCursorPopFrames
; Listed in: DjNs_FieldTbl
; ================================================================================================================
; C: handler of the DjNs field cursor value 0
DjNs_Field00_EnvDir::
    ; Cursor, value, drawing.
    call DjNs_Field00_SyncCursor                  ; $702E
    call DjNs_Field00_Edit                        ; $7031
    call DjNs_Field00_DrawCursor                  ; $7034

    ; Right: the volume.
    ldh a, [hKeysNew]                             ; $7037
    bit PADB_RIGHT, a                             ; $7039
    jr z, jr_005_704a                             ; $703B

    ui_sfx $01                                    ; $703D
    ld a, $01                                     ; $7044
    ld [wNoiseFieldCursor], a                     ; $7046
    ret                                           ; $7049


    ; Down: the loop length; this field is remembered for the way back.
jr_005_704a:
    bit 7, a                                      ; $704A
    ret z                                         ; $704C

    ui_sfx $01                                    ; $704D
    ld a, [wNoiseFieldCursor]                     ; $7054
    ld [wNoiseFieldCursor + $2], a                ; $7057
    ld a, $04                                     ; $705A
    ld [wNoiseFieldCursor], a                     ; $705C
    xor a                                         ; $705F
    ld [wSndCursorPopFrames], a                   ; $7060
    ret                                           ; $7063



; ================================================================================================================
; DjNs_Field00_SyncCursor
; D.J. editor (mode $1F), NOISE page, field $00: moves the page cursor onto the field (one of three handlers per
; field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjNs_Field00_EnvDir
; Reads: wNoiseFieldCursor
; Takes the address of: wNoiseFieldCursor
; ================================================================================================================
; C
DjNs_Field00_SyncCursor::
    ld a, [wNoiseFieldCursor]                     ; $7064
    ld hl, wNoiseFieldCursor + $1                 ; $7067
    cp [hl]                                       ; $706A
    ret z                                         ; $706B

    ld [hl], a                                    ; $706C
    ret                                           ; $706D



; ================================================================================================================
; DjNs_Field00_Edit
; D.J. editor (mode $1F), NOISE page, field $00: edits the field value with the keys and redraws it (one of three
; handlers per field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjNs_Field00_EnvDir
; Calls: DjEd_StepValueA_DownRaises, Vram_WriteByteSafe
; Reads: wNoiseEnvelope
; Takes the address of: wNoiseEnvelope
; ================================================================================================================
; C
DjNs_Field00_Edit::
    ld a, [wNoiseEnvelope]                        ; $706E
    ld bc, $0001                                  ; $7071
    call DjEd_StepValueA_DownRaises               ; $7074
    ld hl, wNoiseEnvelope                         ; $7077
    cp [hl]                                       ; $707A
    ret z                                         ; $707B

    ld [hl], a                                    ; $707C
    ld hl, $9884                                  ; $707D
    add $da                                       ; $7080
    call Vram_WriteByteSafe                       ; $7082
    ret                                           ; $7085



; ================================================================================================================
; DjNs_Field00_DrawCursor
; D.J. editor (mode $1F), NOISE page, field $00: draws the cursor on the field (one of three handlers per field,
; from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjNs_Field00_EnvDir
; Calls: DjEd_DrawFieldCursor, Oam_AddMeta_B01_5D2B
; Reads: hFrameCounter, wNoiseEnvelope
; ================================================================================================================
; C
DjNs_Field00_DrawCursor::
    ; The frame of the field.
    ld bc, $1c1c                                  ; $7086
    ld a, $95                                     ; $7089
    call DjEd_DrawFieldCursor                     ; $708B

    ; 16 frames in 32: the hand beside the current choice, 4 pixels per choice.
    ldh a, [hFrameCounter]                        ; $708E
    bit 4, a                                      ; $7090
    ret z                                         ; $7092

    ld a, [wNoiseEnvelope]                        ; $7093
    sla a                                         ; $7096
    sla a                                         ; $7098
    add $26                                       ; $709A
    ld c, a                                       ; $709C
    ld b, $22                                     ; $709D
    ld a, $78                                     ; $709F
    call Oam_AddMeta_B01_5D2B                     ; $70A1
    ret                                           ; $70A4



; ================================================================================================================
; DjNs_Field01_Volume
; NOISE field 1 (volume): A held, Up raises it and Down lowers it, 0-15 (`DjEd_StepValueA_UpRaises`); without A,
; Left: field 0; Right: field 2; Down: field 4 (the loop length; this field is kept for the way back). Each frame
; it also syncs the page cursor (`DjNs_Field01_SyncCursor`), edits (`DjNs_Field01_Edit`) and draws its cursor
; (`DjNs_Field01_DrawCursor`).
; -- cross-references, generated from the code --
; Calls: DjNs_Field01_DrawCursor, DjNs_Field01_Edit, DjNs_Field01_SyncCursor
; Reads: hKeysNew, wNoiseFieldCursor
; Writes: wNoiseFieldCursor, wSndCursorPopFrames
; Listed in: DjNs_FieldTbl
; ================================================================================================================
; C: handler of the DjNs field cursor value 1
DjNs_Field01_Volume::
    ; Cursor, value, drawing.
    call DjNs_Field01_SyncCursor                  ; $70A5
    call DjNs_Field01_Edit                        ; $70A8
    call DjNs_Field01_DrawCursor                  ; $70AB

    ; Left: the field before.
    ldh a, [hKeysNew]                             ; $70AE
    bit PADB_LEFT, a                              ; $70B0
    jr z, jr_005_70c1                             ; $70B2

    ui_sfx $01                                    ; $70B4
    ld a, $00                                     ; $70BB
    ld [wNoiseFieldCursor], a                     ; $70BD
    ret                                           ; $70C0


    ; Right: the field after.
jr_005_70c1:
    bit 4, a                                      ; $70C1
    jr z, jr_005_70d2                             ; $70C3

    ui_sfx $01                                    ; $70C5
    ld a, $02                                     ; $70CC
    ld [wNoiseFieldCursor], a                     ; $70CE
    ret                                           ; $70D1


    ; Down: the loop length; this field is remembered for the way back.
jr_005_70d2:
    bit 7, a                                      ; $70D2
    ret z                                         ; $70D4

    ui_sfx $01                                    ; $70D5
    ld a, [wNoiseFieldCursor]                     ; $70DC
    ld [wNoiseFieldCursor + $2], a                ; $70DF
    ld a, $04                                     ; $70E2
    ld [wNoiseFieldCursor], a                     ; $70E4
    xor a                                         ; $70E7
    ld [wSndCursorPopFrames], a                   ; $70E8
    ret                                           ; $70EB



; ================================================================================================================
; DjNs_Field01_SyncCursor
; D.J. editor (mode $1F), NOISE page, field $01: moves the page cursor onto the field (one of three handlers per
; field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjNs_Field01_Volume
; Reads: wNoiseFieldCursor
; Takes the address of: wNoiseFieldCursor
; ================================================================================================================
; C
DjNs_Field01_SyncCursor::
    ld a, [wNoiseFieldCursor]                     ; $70EC
    ld hl, wNoiseFieldCursor + $1                 ; $70EF
    cp [hl]                                       ; $70F2
    ret z                                         ; $70F3

    ld [hl], a                                    ; $70F4
    ret                                           ; $70F5



; ================================================================================================================
; DjNs_Field01_Edit
; D.J. editor (mode $1F), NOISE page, field $01: edits the field value with the keys and redraws it (one of three
; handlers per field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjNs_Field01_Volume
; Calls: DjEd_StepValueA_UpRaises
; Reads: wNoiseEnvelope
; Takes the address of: wNoiseEnvelope
; ================================================================================================================
; C
DjNs_Field01_Edit::
    ld a, [wNoiseEnvelope + $2]                   ; $70F6
    ld bc, $000f                                  ; $70F9
    call DjEd_StepValueA_UpRaises                 ; $70FC
    ld hl, wNoiseEnvelope + $2                    ; $70FF
    cp [hl]                                       ; $7102
    ret z                                         ; $7103

    ld [hl], a                                    ; $7104
    ret                                           ; $7105



; ================================================================================================================
; DjNs_Field01_DrawCursor
; D.J. editor (mode $1F), NOISE page, field $01: draws the cursor on the field (one of three handlers per field,
; from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjNs_Field01_Volume
; Calls: DjEd_DrawFieldCursor, Oam_AddMeta_B01_5D2B
; Reads: hFrameCounter
; ================================================================================================================
; C
DjNs_Field01_DrawCursor::
    ld bc, $1c1c                                  ; $7106
    ld a, $95                                     ; $7109
    call DjEd_DrawFieldCursor                     ; $710B
    ldh a, [hFrameCounter]                        ; $710E
    bit 4, a                                      ; $7110
    ret z                                         ; $7112

    ld bc, $312c                                  ; $7113
    ld a, $7d                                     ; $7116
    call Oam_AddMeta_B01_5D2B                     ; $7118
    ret                                           ; $711B



; ================================================================================================================
; DjNs_Field02_EnvPeriod
; NOISE field 2 (env period): A held, Up raises it and Down lowers it, 0-7 (`DjEd_StepValueA_UpRaises`); without
; A, Left: field 1; Right: field 3; Down: field 4 (the loop length; this field is kept for the way back). Each
; frame it also syncs the page cursor (`DjNs_Field02_SyncCursor`), edits (`DjNs_Field02_Edit`) and draws its
; cursor (`DjNs_Field02_DrawCursor`).
; -- cross-references, generated from the code --
; Calls: DjNs_Field02_DrawCursor, DjNs_Field02_Edit, DjNs_Field02_SyncCursor
; Reads: hKeysNew, wNoiseFieldCursor
; Writes: wNoiseFieldCursor, wSndCursorPopFrames
; Listed in: DjNs_FieldTbl
; ================================================================================================================
; C: handler of the DjNs field cursor value 2
DjNs_Field02_EnvPeriod::
    ; Cursor, value, drawing.
    call DjNs_Field02_SyncCursor                  ; $711C
    call DjNs_Field02_Edit                        ; $711F
    call DjNs_Field02_DrawCursor                  ; $7122

    ; Left: the field before.
    ldh a, [hKeysNew]                             ; $7125
    bit PADB_LEFT, a                              ; $7127
    jr z, jr_005_7138                             ; $7129

    ui_sfx $01                                    ; $712B
    ld a, $01                                     ; $7132
    ld [wNoiseFieldCursor], a                     ; $7134
    ret                                           ; $7137


    ; Right: the field after.
jr_005_7138:
    bit 4, a                                      ; $7138
    jr z, jr_005_7149                             ; $713A

    ui_sfx $01                                    ; $713C
    ld a, $03                                     ; $7143
    ld [wNoiseFieldCursor], a                     ; $7145
    ret                                           ; $7148


    ; Down: the loop length; this field is remembered for the way back.
jr_005_7149:
    bit 7, a                                      ; $7149
    ret z                                         ; $714B

    ui_sfx $01                                    ; $714C
    ld a, [wNoiseFieldCursor]                     ; $7153
    ld [wNoiseFieldCursor + $2], a                ; $7156
    ld a, $04                                     ; $7159
    ld [wNoiseFieldCursor], a                     ; $715B
    xor a                                         ; $715E
    ld [wSndCursorPopFrames], a                   ; $715F
    ret                                           ; $7162



; ================================================================================================================
; DjNs_Field02_SyncCursor
; D.J. editor (mode $1F), NOISE page, field $02: moves the page cursor onto the field (one of three handlers per
; field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjNs_Field02_EnvPeriod
; Reads: wNoiseFieldCursor
; Writes: wNoiseFieldCursor
; Takes the address of: wNoiseFieldCursor
; ================================================================================================================
; C
DjNs_Field02_SyncCursor::
    ld a, [wNoiseFieldCursor]                     ; $7163
    ld hl, wNoiseFieldCursor + $1                 ; $7166
    cp [hl]                                       ; $7169
    ret z                                         ; $716A

    ld [hl], a                                    ; $716B
    ld [wNoiseFieldCursor + $2], a                ; $716C
    ret                                           ; $716F



; ================================================================================================================
; DjNs_Field02_Edit
; D.J. editor (mode $1F), NOISE page, field $02: edits the field value with the keys and redraws it (one of three
; handlers per field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjNs_Field02_EnvPeriod
; Calls: DjEd_StepValueA_UpRaises
; Reads: wNoiseEnvelope
; Takes the address of: wNoiseEnvelope
; ================================================================================================================
; C
DjNs_Field02_Edit::
    ld a, [wNoiseEnvelope + $1]                   ; $7170
    ld bc, $0007                                  ; $7173
    call DjEd_StepValueA_UpRaises                 ; $7176
    ld hl, wNoiseEnvelope + $1                    ; $7179
    cp [hl]                                       ; $717C
    ret z                                         ; $717D

    ld [hl], a                                    ; $717E
    ret                                           ; $717F



; ================================================================================================================
; DjNs_Field02_DrawCursor
; D.J. editor (mode $1F), NOISE page, field $02: draws the cursor on the field (one of three handlers per field,
; from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjNs_Field02_EnvPeriod
; Calls: DjEd_DrawFieldCursor, Oam_AddMeta_B01_5D2B
; Reads: hFrameCounter
; ================================================================================================================
; C
DjNs_Field02_DrawCursor::
    ld bc, $1c1c                                  ; $7180
    ld a, $95                                     ; $7183
    call DjEd_DrawFieldCursor                     ; $7185
    ldh a, [hFrameCounter]                        ; $7188
    bit 4, a                                      ; $718A
    ret z                                         ; $718C

    ld bc, $422c                                  ; $718D
    ld a, $7d                                     ; $7190
    call Oam_AddMeta_B01_5D2B                     ; $7192
    ret                                           ; $7195



; ================================================================================================================
; DjNs_Field03_Gate
; NOISE field 3 (gate): A held, Up raises it and Down lowers it, 0-9 (`DjEd_StepValueA_UpRaises`); without A,
; Left: field 2; Down: field 4 (the loop length; this field is kept for the way back). Each frame it also syncs
; the page cursor (`DjNs_Field03_SyncCursor`), edits (`DjNs_Field03_Edit`) and draws its cursor
; (`DjNs_Field03_DrawCursor`).
; -- cross-references, generated from the code --
; Calls: DjNs_Field03_DrawCursor, DjNs_Field03_Edit, DjNs_Field03_SyncCursor
; Reads: hKeysNew, wNoiseFieldCursor
; Writes: wNoiseFieldCursor, wSndCursorPopFrames
; Listed in: DjNs_FieldTbl
; ================================================================================================================
; C: handler of the DjNs field cursor value 3
DjNs_Field03_Gate::
    ; Cursor, value, drawing.
    call DjNs_Field03_SyncCursor                  ; $7196
    call DjNs_Field03_Edit                        ; $7199
    call DjNs_Field03_DrawCursor                  ; $719C

    ; Left: the envelope period.
    ldh a, [hKeysNew]                             ; $719F
    bit PADB_LEFT, a                              ; $71A1
    jr z, jr_005_71b2                             ; $71A3

    ui_sfx $01                                    ; $71A5
    ld a, $02                                     ; $71AC
    ld [wNoiseFieldCursor], a                     ; $71AE
    ret                                           ; $71B1


    ; Down: the loop length; this field is remembered for the way back.
jr_005_71b2:
    bit 7, a                                      ; $71B2
    ret z                                         ; $71B4

    ui_sfx $01                                    ; $71B5
    ld a, [wNoiseFieldCursor]                     ; $71BC
    ld [wNoiseFieldCursor + $2], a                ; $71BF
    ld a, $04                                     ; $71C2
    ld [wNoiseFieldCursor], a                     ; $71C4
    xor a                                         ; $71C7
    ld [wSndCursorPopFrames], a                   ; $71C8
    ret                                           ; $71CB



; ================================================================================================================
; DjNs_Field03_SyncCursor
; D.J. editor (mode $1F), NOISE page, field $03: moves the page cursor onto the field (one of three handlers per
; field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjNs_Field03_Gate
; Reads: wNoiseFieldCursor
; Writes: wNoiseFieldCursor
; Takes the address of: wNoiseFieldCursor
; ================================================================================================================
; C
DjNs_Field03_SyncCursor::
    ld a, [wNoiseFieldCursor]                     ; $71CC
    ld hl, wNoiseFieldCursor + $1                 ; $71CF
    cp [hl]                                       ; $71D2
    ret z                                         ; $71D3

    ld [hl], a                                    ; $71D4
    ld [wNoiseFieldCursor + $2], a                ; $71D5
    ret                                           ; $71D8



; ================================================================================================================
; DjNs_Field03_Edit
; D.J. editor (mode $1F), NOISE page, field $03: edits the field value with the keys and redraws it (one of three
; handlers per field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjNs_Field03_Gate
; Calls: DjEd_StepValueA_UpRaises
; Reads: wNoiseGateLoop
; Takes the address of: wNoiseGateLoop
; ================================================================================================================
; C
DjNs_Field03_Edit::
    ld a, [wNoiseGateLoop]                        ; $71D9
    ld bc, $0009                                  ; $71DC
    call DjEd_StepValueA_UpRaises                 ; $71DF
    ld hl, wNoiseGateLoop                         ; $71E2
    cp [hl]                                       ; $71E5
    ret z                                         ; $71E6

    ld [hl], a                                    ; $71E7
    ret                                           ; $71E8



; ================================================================================================================
; DjNs_Field03_DrawCursor
; D.J. editor (mode $1F), NOISE page, field $03: draws the cursor on the field (one of three handlers per field,
; from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjNs_Field03_Gate
; Calls: DjEd_DrawFieldCursor, Oam_AddMeta_B01_5D2B
; Reads: hFrameCounter
; ================================================================================================================
; C
DjNs_Field03_DrawCursor::
    ld bc, $1c1c                                  ; $71E9
    ld a, $95                                     ; $71EC
    call DjEd_DrawFieldCursor                     ; $71EE
    ldh a, [hFrameCounter]                        ; $71F1
    bit 4, a                                      ; $71F3
    ret z                                         ; $71F5

    ld bc, $5a2a                                  ; $71F6
    ld a, $7d                                     ; $71F9
    call Oam_AddMeta_B01_5D2B                     ; $71FB
    ret                                           ; $71FE



; ================================================================================================================
; DjNs_Field04_LoopLength
; NOISE field 4 (loop length): A held, Up raises it and Down lowers it, 2-16 (`DjEd_StepValueA_UpRaises`); without
; A, Up: back to the field it came from; Down: field 5. Each frame it also syncs the page cursor
; (`DjNs_Field04_SyncCursor`), edits (`DjNs_Field04_Edit`) and draws its cursor (`DjNs_Field04_DrawCursor`).
; -- cross-references, generated from the code --
; Calls: DjEd_DrawLoopBar, DjEd_DrawLoopBarNoise, DjNs_Field04_DrawCursor, DjNs_Field04_Edit,
;     DjNs_Field04_SyncCursor
; Reads: hKeysNew, wNoiseFieldCursor
; Writes: wNoiseFieldCursor, wSndCursorPopFrames
; Listed in: DjNs_FieldTbl
; ================================================================================================================
; C: handler of the DjNs field cursor value 4
DjNs_Field04_LoopLength::
    ; Cursor, value, drawing.
    call DjNs_Field04_SyncCursor                  ; $71FF
    call DjNs_Field04_Edit                        ; $7202
    call DjNs_Field04_DrawCursor                  ; $7205

    ; Up: back to the field the cursor came from.
    ldh a, [hKeysNew]                             ; $7208
    bit PADB_UP, a                                ; $720A
    jr z, jr_005_7220                             ; $720C

    ui_sfx $01                                    ; $720E
    ld a, [wNoiseFieldCursor + $2]                ; $7215
    ld [wNoiseFieldCursor], a                     ; $7218
    xor a                                         ; $721B
    ld [wSndCursorPopFrames], a                   ; $721C
    ret                                           ; $721F


    ; Down: the notes.
jr_005_7220:
    bit 7, a                                      ; $7220
    ret z                                         ; $7222

    ui_sfx $01                                    ; $7223
    call DjEd_DrawLoopBar                         ; $722A
    call DjEd_DrawLoopBarNoise                    ; $722D
    ld a, $05                                     ; $7230
    ld [wNoiseFieldCursor], a                     ; $7232
    xor a                                         ; $7235
    ld [wSndCursorPopFrames], a                   ; $7236
    ret                                           ; $7239



; ================================================================================================================
; DjNs_Field04_SyncCursor
; D.J. editor (mode $1F), NOISE page, field $04: moves the page cursor onto the field (one of three handlers per
; field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjNs_Field04_LoopLength
; Reads: wNoiseFieldCursor
; Takes the address of: wNoiseFieldCursor
; ================================================================================================================
; C
DjNs_Field04_SyncCursor::
    ld a, [wNoiseFieldCursor]                     ; $723A
    ld hl, wNoiseFieldCursor + $1                 ; $723D
    cp [hl]                                       ; $7240
    ret z                                         ; $7241

    ld [hl], a                                    ; $7242
    ret                                           ; $7243



; ================================================================================================================
; DjNs_Field04_Edit
; D.J. editor (mode $1F), NOISE page, field $04: edits the field value with the keys and redraws it (one of three
; handlers per field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjNs_Field04_LoopLength
; Calls: DjEd_StepValueA_LeftRight, DjEd_StepValueA_UpRaises
; Reads: wNoiseGateLoop
; Writes: wNoiseGateLoop
; ================================================================================================================
; C
DjNs_Field04_Edit::
    ld a, [wNoiseGateLoop + $1]                   ; $7244
    ld bc, $0210                                  ; $7247
    call DjEd_StepValueA_UpRaises                 ; $724A
    ld [wNoiseGateLoop + $1], a                   ; $724D
    ld a, [wNoiseGateLoop + $1]                   ; $7250
    ld bc, $0210                                  ; $7253
    call DjEd_StepValueA_LeftRight                ; $7256
    ld [wNoiseGateLoop + $1], a                   ; $7259
    ret                                           ; $725C



; ================================================================================================================
; DjNs_Field04_DrawCursor
; D.J. editor (mode $1F), NOISE page, field $04: draws the cursor on the field (one of three handlers per field,
; from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjNs_Field04_LoopLength
; Calls: DjEd_DrawFieldCursor, Oam_AddMeta_B01_5D2B
; Reads: hFrameCounter
; ================================================================================================================
; C
DjNs_Field04_DrawCursor::
    ld bc, $053d                                  ; $725D
    ld a, $9b                                     ; $7260
    call DjEd_DrawFieldCursor                     ; $7262
    ldh a, [hFrameCounter]                        ; $7265
    bit 4, a                                      ; $7267
    ret z                                         ; $7269

    ld bc, $0e46                                  ; $726A
    ld a, $7d                                     ; $726D
    call Oam_AddMeta_B01_5D2B                     ; $726F
    ret                                           ; $7272



; ================================================================================================================
; DjNs_Field05_NoteGrid
; D.J. editor (mode $1F), NOISE page: Handler of the DjNs field cursor value 5.
; -- cross-references, generated from the code --
; Calls: DjNs_Field05_DrawCursor, DjNs_Field05_Edit, DjNs_Field05_SyncCursor
; Reads: hKeysNew
; Writes: wNoiseFieldCursor, wSndCursorPopFrames
; Listed in: DjNs_FieldTbl
; ================================================================================================================
; C: handler of the DjNs field cursor value 5
DjNs_Field05_NoteGrid::
    ; Cursor, step, drawing.
    call DjNs_Field05_SyncCursor                  ; $7273
    call DjNs_Field05_Edit                        ; $7276
    call DjNs_Field05_DrawCursor                  ; $7279

    ; Up: the loop length.
    ldh a, [hKeysNew]                             ; $727C
    bit PADB_UP, a                                ; $727E
    jr z, jr_005_7293                             ; $7280

    ui_sfx $01                                    ; $7282
    ld a, $04                                     ; $7289
    ld [wNoiseFieldCursor], a                     ; $728B
    xor a                                         ; $728E
    ld [wSndCursorPopFrames], a                   ; $728F
    ret                                           ; $7292


    ; Start: the stereo of the step.
jr_005_7293:
    bit 3, a                                      ; $7293
    jr z, jr_005_72a4                             ; $7295

    ui_sfx $04                                    ; $7297
    ld a, $07                                     ; $729E
    ld [wNoiseFieldCursor], a                     ; $72A0
    ret                                           ; $72A3


    ; A: its note.
jr_005_72a4:
    bit 0, a                                      ; $72A4
    ret z                                         ; $72A6

    ui_sfx $04                                    ; $72A7
    ld a, $06                                     ; $72AE
    ld [wNoiseFieldCursor], a                     ; $72B0
    ret                                           ; $72B3



; ================================================================================================================
; DjNs_Field05_SyncCursor
; D.J. editor (mode $1F), NOISE page, field $05: moves the page cursor onto the field (one of three handlers per
; field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjNs_Field05_NoteGrid
; Reads: wNoiseFieldCursor
; Takes the address of: wNoiseFieldCursor
; ================================================================================================================
; C
DjNs_Field05_SyncCursor::
    ld a, [wNoiseFieldCursor]                     ; $72B4
    ld hl, wNoiseFieldCursor + $1                 ; $72B7
    cp [hl]                                       ; $72BA
    ret z                                         ; $72BB

    ld [hl], a                                    ; $72BC
    ret                                           ; $72BD



; ================================================================================================================
; DjNs_Field05_Edit
; D.J. editor (mode $1F), NOISE page, field $05: edits the field value with the keys and redraws it (one of three
; handlers per field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjNs_Field05_NoteGrid
; Calls: DjEd_DrawNoteRowOffset, DjEd_StepLeftRight
; Reads: hKeysNew, wNoiseNoteCursor
; Writes: wNoiseNoteCursor
; Takes the address of: wNoiseNotes
; ================================================================================================================
; C
DjNs_Field05_Edit::
    ; Left / Right: the step, 0 to 15.
    ld a, [wNoiseNoteCursor]                      ; $72BE
    ld bc, $000f                                  ; $72C1
    call DjEd_StepLeftRight                       ; $72C4

    ; Down: its note is removed.
    ld [wNoiseNoteCursor], a                      ; $72C7
    ld a, [wNoiseNoteCursor]                      ; $72CA
    ld c, a                                       ; $72CD
    ld b, $00                                     ; $72CE
    ld hl, wNoiseNotes                            ; $72D0
    add hl, bc                                    ; $72D3
    ldh a, [hKeysNew]                             ; $72D4
    bit PADB_DOWN, a                              ; $72D6
    ret z                                         ; $72D8

    xor a                                         ; $72D9
    ld [hl], a                                    ; $72DA
    ld a, [wNoiseNoteCursor]                      ; $72DB
    ld hl, wNoiseNotes                            ; $72DE
    call DjEd_DrawNoteRowOffset                   ; $72E1
    ret                                           ; $72E4



; ================================================================================================================
; DjNs_Field05_DrawCursor
; D.J. editor (mode $1F), NOISE page, field $05: draws the cursor on the field (one of three handlers per field,
; from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjNs_Field05_NoteGrid
; Calls: DjEd_DrawFieldCursor, DjEd_DrawNoteColumn, DjEd_DrawNoteMarker, DjEd_DrawNoteStepCursor,
;     DjEd_DrawWidthFlag, Oam_AddMeta_B01_5D2B
; Reads: hFrameCounter, wNoiseNoteCursor
; Takes the address of: wNoiseNotes, wNoiseStereoWidth
; ================================================================================================================
; C
DjNs_Field05_DrawCursor::
    ; The frame of the field.
    ld bc, $0557                                  ; $72E5
    ld a, $9e                                     ; $72E8
    call DjEd_DrawFieldCursor                     ; $72EA

    ; The hand under the step, 16 frames in 32.
    ldh a, [hFrameCounter]                        ; $72ED
    bit 4, a                                      ; $72EF
    jr z, jr_005_7306                             ; $72F1

    ld a, [wNoiseNoteCursor]                      ; $72F3
    sla a                                         ; $72F6
    sla a                                         ; $72F8
    sla a                                         ; $72FA
    add $1d                                       ; $72FC
    ld b, a                                       ; $72FE
    ld c, $57                                     ; $72FF
    ld a, $7c                                     ; $7301
    call Oam_AddMeta_B01_5D2B                     ; $7303

    ; The step's own marks: note, name, stereo, width.
jr_005_7306:
    ld a, [wNoiseNoteCursor]                      ; $7306
    call DjEd_DrawNoteMarker                      ; $7309
    ld hl, wNoiseNotes                            ; $730C
    ld a, [wNoiseNoteCursor]                      ; $730F
    call DjEd_DrawNoteStepCursor                  ; $7312
    ld e, $00                                     ; $7315
    ld hl, wNoiseStereoWidth                      ; $7317
    ld a, [wNoiseNoteCursor]                      ; $731A
    call DjEd_DrawNoteColumn                      ; $731D
    ld e, $00                                     ; $7320
    ld hl, wNoiseStereoWidth                      ; $7322
    ld a, [wNoiseNoteCursor]                      ; $7325
    call DjEd_DrawWidthFlag                       ; $7328
    ret                                           ; $732B



; ================================================================================================================
; DjNs_Field06_NoteEdit
; D.J. editor (mode $1F), NOISE page: Handler of the DjNs field cursor value 6.
; -- cross-references, generated from the code --
; Calls: DjNs_Field06_DrawCursor, DjNs_Field06_DrawMarker, DjNs_Field06_Edit, DjNs_Field06_SyncCursor
; Reads: hKeysHeld
; Writes: wNoiseFieldCursor
; Listed in: DjNs_FieldTbl
; ================================================================================================================
; C: handler of the DjNs field cursor value 6
DjNs_Field06_NoteEdit::
    call DjNs_Field06_SyncCursor                  ; $732C
    call DjNs_Field06_Edit                        ; $732F
    call DjNs_Field06_DrawCursor                  ; $7332
    ldh a, [hKeysHeld]                            ; $7335
    bit PADB_A, a                                 ; $7337
    ret nz                                        ; $7339

    ui_sfx $05                                    ; $733A
    call DjNs_Field06_DrawMarker                  ; $7341
    ld a, $07                                     ; $7344
    ld [wNoiseFieldCursor], a                     ; $7346
    ret                                           ; $7349



; ================================================================================================================
; DjNs_Field06_SyncCursor
; D.J. editor (mode $1F), NOISE page, field $06: moves the page cursor onto the field (one of three handlers per
; field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjNs_Field06_NoteEdit
; Reads: wNoiseFieldCursor
; Takes the address of: wNoiseFieldCursor
; ================================================================================================================
; C
DjNs_Field06_SyncCursor::
    ld a, [wNoiseFieldCursor]                     ; $734A
    ld hl, wNoiseFieldCursor + $1                 ; $734D
    cp [hl]                                       ; $7350
    ret z                                         ; $7351

    ld [hl], a                                    ; $7352
    ret                                           ; $7353



; ================================================================================================================
; DjNs_Field06_Edit
; D.J. editor (mode $1F), NOISE page, field $06: edits the field value with the keys and redraws it (one of three
; handlers per field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjNs_Field06_NoteEdit
; Calls: DjEd_StepLeftRight, DjEd_StepUpDown, DjNs_Field06_DrawMarker
; Reads: wNoiseNoteCursor
; Takes the address of: wNoiseNotes, wNoiseStereoWidth
; ================================================================================================================
; C
DjNs_Field06_Edit::
    ; Left / Right: the note of the step, 0 to $25.
    ld a, [wNoiseNoteCursor]                      ; $7354
    ld c, a                                       ; $7357
    ld b, $00                                     ; $7358
    ld hl, wNoiseNotes                            ; $735A
    add hl, bc                                    ; $735D
    ld bc, $0025                                  ; $735E
    ld a, [hl]                                    ; $7361
    push hl                                       ; $7362
    call DjEd_StepLeftRight                       ; $7363
    pop hl                                        ; $7366
    cp [hl]                                       ; $7367
    jr z, jr_005_736e                             ; $7368

    ld [hl], a                                    ; $736A
    call DjNs_Field06_DrawMarker                  ; $736B

    ; Up / Down: its width flag, bit 4 of the stereo byte.
jr_005_736e:
    ld a, [wNoiseNoteCursor]                      ; $736E
    ld c, a                                       ; $7371
    ld b, $00                                     ; $7372
    ld hl, wNoiseStereoWidth                      ; $7374
    add hl, bc                                    ; $7377
    ld bc, $0001                                  ; $7378
    ld a, [hl]                                    ; $737B
    and $10                                       ; $737C
    swap a                                        ; $737E
    ld e, a                                       ; $7380
    push hl                                       ; $7381
    call DjEd_StepUpDown                          ; $7382
    pop hl                                        ; $7385
    cp e                                          ; $7386
    ret z                                         ; $7387

    ; The stereo code in the low nibble is kept.
    swap a                                        ; $7388
    ld e, a                                       ; $738A
    ld a, [hl]                                    ; $738B
    and $0f                                       ; $738C
    or e                                          ; $738E
    ld [hl], a                                    ; $738F
    ret                                           ; $7390



; ================================================================================================================
; DjNs_Field06_DrawCursor
; D.J. editor (mode $1F), NOISE page, field $06: draws the cursor on the field (one of three handlers per field,
; from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjNs_Field06_NoteEdit
; Calls: DjEd_DrawFieldCursor, DjEd_DrawNoteColumn, DjEd_DrawNoteCursorBlink, DjEd_DrawNoteStepCursor,
;     DjEd_DrawWidthFlag, Oam_AddMeta_B01_5D2B
; Reads: hKeysHeld, wNoiseNoteCursor
; Takes the address of: wNoiseNotes, wNoiseStereoWidth
; ================================================================================================================
; C
DjNs_Field06_DrawCursor::
    ; The frame of the field.
    ld bc, $0557                                  ; $7391
    ld a, $9e                                     ; $7394
    call DjEd_DrawFieldCursor                     ; $7396

    ; The note; it blinks while no direction is held.
    ld hl, wNoiseNotes                            ; $7399
    ld a, [wNoiseNoteCursor]                      ; $739C
    call DjEd_DrawNoteStepCursor                  ; $739F
    ldh a, [hKeysHeld]                            ; $73A2
    and PADF_RIGHT | PADF_LEFT                    ; $73A4
    ld hl, wNoiseNotes                            ; $73A6
    ld a, [wNoiseNoteCursor]                      ; $73A9
    call z, DjEd_DrawNoteCursorBlink              ; $73AC

    ; The hand under the step, steady here.
    ld a, [wNoiseNoteCursor]                      ; $73AF
    sla a                                         ; $73B2
    sla a                                         ; $73B4
    sla a                                         ; $73B6
    add $1d                                       ; $73B8
    ld b, a                                       ; $73BA
    ld c, $57                                     ; $73BB
    ld a, $7c                                     ; $73BD
    call Oam_AddMeta_B01_5D2B                     ; $73BF

    ; Stereo and width of the step.
    ld e, $00                                     ; $73C2
    ld hl, wNoiseStereoWidth                      ; $73C4
    ld a, [wNoiseNoteCursor]                      ; $73C7
    call DjEd_DrawNoteColumn                      ; $73CA
    ld e, $00                                     ; $73CD
    ld hl, wNoiseStereoWidth                      ; $73CF
    ld a, [wNoiseNoteCursor]                      ; $73D2
    call DjEd_DrawWidthFlag                       ; $73D5
    ret                                           ; $73D8



; ================================================================================================================
; DjNs_Field06_DrawMarker
; D.J. editor (mode $1F), NOISE page: C from the code: draws the marker of NOISE field 6 (note edit).
; -- cross-references, generated from the code --
; Called by: DjNs_Field06_Edit, DjNs_Field06_NoteEdit
; Calls: DjEd_DrawNoteRowOffset
; Reads: wNoiseNoteCursor
; Takes the address of: wNoiseNotes
; ================================================================================================================
; C: L3 pass: no organic run reached it (BGB replays, BGB scenarios, core organic runs); C from the code: draws the
; marker of NOISE field 6 (note edit)
DjNs_Field06_DrawMarker::
    ld a, [wNoiseNoteCursor]                      ; $73D9
    ld hl, wNoiseNotes                            ; $73DC
    call DjEd_DrawNoteRowOffset                   ; $73DF
    ret                                           ; $73E2



; ================================================================================================================
; DjNs_Field07_StereoEdit
; D.J. editor (mode $1F), NOISE page: Handler of the DjNs field cursor value 7.
; -- cross-references, generated from the code --
; Calls: DjNs_Field07_DrawCursor, DjNs_Field07_Edit, DjNs_Field07_SyncCursor
; Reads: hKeysHeld
; Writes: wNoiseFieldCursor
; Listed in: DjNs_FieldTbl
; ================================================================================================================
; C: handler of the DjNs field cursor value 7
DjNs_Field07_StereoEdit::
    call DjNs_Field07_SyncCursor                  ; $73E3
    call DjNs_Field07_Edit                        ; $73E6
    call DjNs_Field07_DrawCursor                  ; $73E9
    ldh a, [hKeysHeld]                            ; $73EC
    bit PADB_START, a                             ; $73EE
    ret nz                                        ; $73F0

    ui_sfx $05                                    ; $73F1
    ld a, $05                                     ; $73F8
    ld [wNoiseFieldCursor], a                     ; $73FA
    ret                                           ; $73FD



; ================================================================================================================
; DjNs_Field07_SyncCursor
; D.J. editor (mode $1F), NOISE page, field $07: moves the page cursor onto the field (one of three handlers per
; field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjNs_Field07_StereoEdit
; Reads: wNoiseFieldCursor, wNoiseNoteCursor
; Writes: wNoiseStereoEdit
; Takes the address of: wNoiseFieldCursor, wNoiseStereoWidth
; ================================================================================================================
; C
DjNs_Field07_SyncCursor::
    ; Only when the field has just been entered.
    ld a, [wNoiseFieldCursor]                     ; $73FE
    ld hl, wNoiseFieldCursor + $1                 ; $7401
    cp [hl]                                       ; $7404
    ret z                                         ; $7405

    ; A copy of the step's stereo code to work on.
    ld [hl], a                                    ; $7406
    ld a, [wNoiseNoteCursor]                      ; $7407
    ld c, a                                       ; $740A
    ld b, $00                                     ; $740B
    ld hl, wNoiseStereoWidth                      ; $740D
    add hl, bc                                    ; $7410
    ld a, [hl]                                    ; $7411
    and $03                                       ; $7412
    ld [wNoiseStereoEdit], a                      ; $7414
    ret                                           ; $7417



; ================================================================================================================
; DjNs_Field07_Edit
; D.J. editor (mode $1F), NOISE page, field $07: edits the field value with the keys and redraws it (one of three
; handlers per field, from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjNs_Field07_StereoEdit
; Calls: DjEd_StepLeftRight
; Reads: wNoiseNoteCursor, wNoiseStereoEdit
; Writes: wNoiseStereoEdit
; Takes the address of: wNoiseStereoEdit, wNoiseStereoWidth
; ================================================================================================================
; C
DjNs_Field07_Edit::
    ; Left / Right: the stereo code, 0 to 2.
    ld a, [wNoiseStereoEdit]                      ; $7418
    ld bc, $0002                                  ; $741B
    call DjEd_StepLeftRight                       ; $741E

    ; Stored under the width flag, which is kept.
    ld [wNoiseStereoEdit], a                      ; $7421
    ld a, [wNoiseNoteCursor]                      ; $7424
    ld c, a                                       ; $7427
    ld b, $00                                     ; $7428
    ld hl, wNoiseStereoWidth                      ; $742A
    add hl, bc                                    ; $742D
    push hl                                       ; $742E
    ld a, [hl]                                    ; $742F
    and $f0                                       ; $7430
    ld hl, wNoiseStereoEdit                       ; $7432
    or [hl]                                       ; $7435
    pop hl                                        ; $7436
    ld [hl], a                                    ; $7437
    ret                                           ; $7438



; ================================================================================================================
; DjNs_Field07_DrawCursor
; D.J. editor (mode $1F), NOISE page, field $07: draws the cursor on the field (one of three handlers per field,
; from the field tables of the page).
; -- cross-references, generated from the code --
; Called by: DjNs_Field07_StereoEdit
; Calls: DjEd_DrawFieldCursor, DjEd_DrawNoteColumn, DjEd_DrawNoteStepCursor, DjEd_DrawWidthFlag,
;     Oam_AddMeta_B01_5D2B
; Reads: hFrameCounter, wNoiseNoteCursor
; Takes the address of: wNoiseNotes, wNoiseStereoWidth
; ================================================================================================================
; C
DjNs_Field07_DrawCursor::
    ; The frame of the field.
    ld bc, $0557                                  ; $7439
    ld a, $9e                                     ; $743C
    call DjEd_DrawFieldCursor                     ; $743E

    ; The hand under the step, steady here.
    ld a, [wNoiseNoteCursor]                      ; $7441
    sla a                                         ; $7444
    sla a                                         ; $7446
    sla a                                         ; $7448
    add $1d                                       ; $744A
    ld b, a                                       ; $744C
    ld c, $57                                     ; $744D
    ld a, $7c                                     ; $744F
    call Oam_AddMeta_B01_5D2B                     ; $7451

    ; The note.
    ld hl, wNoiseNotes                            ; $7454
    ld a, [wNoiseNoteCursor]                      ; $7457
    call DjEd_DrawNoteStepCursor                  ; $745A

    ; The stereo sign blinks, 8 frames each way,
    ldh a, [hFrameCounter]                        ; $745D
    srl a                                         ; $745F
    srl a                                         ; $7461
    srl a                                         ; $7463
    and $01                                       ; $7465
    ld e, a                                       ; $7467
    ld hl, wNoiseStereoWidth                      ; $7468
    ld a, [wNoiseNoteCursor]                      ; $746B
    call DjEd_DrawNoteColumn                      ; $746E

    ; and the width sign with it.
    ldh a, [hFrameCounter]                        ; $7471
    srl a                                         ; $7473
    srl a                                         ; $7475
    srl a                                         ; $7477
    and $01                                       ; $7479
    ld e, a                                       ; $747B
    ld hl, wNoiseStereoWidth                      ; $747C
    ld a, [wNoiseNoteCursor]                      ; $747F
    call DjEd_DrawWidthFlag                       ; $7482
    ret                                           ; $7485



; ================================================================================================================
; DjNs_DrawPlayCursor
; D.J. editor, NOISE page: the play cursor.
; -- cross-references, generated from the code --
; Called by: Mode1F_State0B_PageNoise
; Calls: DjEd_DrawLoopBar, DjEd_DrawLoopBarNoise, DjEd_StepAndDrawPlayCursor
; Reads: wNoiseFieldCursor, wNoiseGateLoop, wNoisePlayStep
; ================================================================================================================
; C
DjNs_DrawPlayCursor::
    ; The cursor on the step that plays.
    ld a, [wNoiseGateLoop + $1]                   ; $7486
    ld c, a                                       ; $7489
    ld a, [wNoisePlayStep]                        ; $748A
    call DjEd_StepAndDrawPlayCursor               ; $748D

    ; These three fields take the place of the bars.
    ld a, [wNoiseFieldCursor]                     ; $7490
    cp $05                                        ; $7493
    ret z                                         ; $7495

    cp $06                                        ; $7496
    ret z                                         ; $7498

    cp $07                                        ; $7499
    ret z                                         ; $749B

    call DjEd_DrawLoopBar                         ; $749C
    call DjEd_DrawLoopBarNoise                    ; $749F
    ret                                           ; $74A2



; ================================================================================================================
; Mode20_Ball
; Mode $20, BALL (PLAY menu; also MAGIC > GAME FACE): a juggling game in the manner of the Game & Watch Ball.
; Three balls on arcs of 8, 10 and 12 steps between the juggler's hands; the juggler stands in one of three places
; (Left or B, Right or A) and each catch sends the ball back for a point; a ball that reaches the end of its arc
; falls and ends the game. The menu picks the music (2) and the face (3, the third the Game Face). Dispatches on
; `wState`.
; -- cross-references, generated from the code --
; Reads: wState
; Listed in: Mode_Table
; ================================================================================================================
; C: mode 20: BALL
Mode20_Ball::
    ld a, [wState]                                ; $74A3
    rst Rst18_JumpTable                           ; $74A6


; ================================================================================================================
; Mode20_StateTable
; -- cross-references, generated from the code --
; Data: 24 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: 12 states; C: the Japanese bytes with relocated pointers only (every differing byte is in a word that maps
; through the byte map)
Mode20_StateTable::
    dw Mode20_State00_MenuInit
    dw Mode20_State01_Menu
    dw Mode20_State02_GameSetup
    dw Mode20_State03_GameStart
    dw Mode20_State04_Play
    dw Mode20_State05_PlayDemo
    dw Mode20_State06_GameOver
    dw Mode20_State07_Pause
    dw Mode20_State08_Leave
    dw Mode20_State09_ResultInit
    dw Mode20_State0A_ResultKeys
    dw Mode20_State0B_ResultLeave


; ================================================================================================================
; Mode20_State00_MenuInit
; BALL state 0, the menu: loads the Game Face tiles; with a Game Face stored, the face choice starts on it
; (`wPickCharacter` 2); the menu music; fade in.
; -- cross-references, generated from the code --
; Calls: Ball_DrawMenuBall, GameFace_LoadTiles_Far, Mem_CopyFromBank, Pal_FadeIn
; Reads: wGamefacePresent
; Writes: hFarcallAArg, hLcdcShadow, hScxShadow, hScyShadow, wMenuRow, wPaletteTarget, wPickCharacter
; Listed in: Mode20_StateTable
; ================================================================================================================
; C: character / music pick menu
Mode20_State00_MenuInit::
    ; Display, palettes, scroll.
    ld a, LCDCF_WIN9C00 | LCDCF_OBJON | LCDCF_BGON ; $74BF
    ldh [hLcdcShadow], a                          ; $74C1
    ld a, DMGPAL_0123_NORMAL                      ; $74C3
    ld [wPaletteTarget], a                        ; $74C5
    ld [wPaletteTarget + $1], a                   ; $74C8
    ld a, $d2                                     ; $74CB
    ld [wPaletteTarget + $2], a                   ; $74CD
    xor a                                         ; $74D0
    ldh [hScxShadow], a                           ; $74D1
    ldh [hScyShadow], a                           ; $74D3
    ld [wMenuRow], a                              ; $74D5
    ldh [hFarcallAArg], a                         ; $74D8

    ; With a Game Face, it is the juggler offered first.
    farcall GameFace_LoadTiles_Far                ; $74DA
    ld a, [wGamefacePresent]                      ; $74E2
    and a                                         ; $74E5
    jr z, jr_005_74ed                             ; $74E6

    ld a, $02                                     ; $74E8
    ld [wPickCharacter], a                        ; $74EA

    ; The menu's tiles and map.
jr_005_74ed:
    farcopy Mem_CopyFromBank, Gfx_1A_6400_Mode20_State00_MenuInit, $9000, $0800 ; $74ED
    farcopy Mem_CopyFromBank, Gfx_1A_6C00_Mode20_State00_MenuInit, $8800, $0800 ; $74FB
    farcopy Mem_CopyFromBank, Gfx_1A_7400_Mode20_State00_MenuInit, $8000, $0200 ; $7509
    farcopy Mem_CopyFromBank, Map_24_4480_Mode20_State00_MenuInit, $9800, $0240 ; $7517
    screen_on                                     ; $7525
    xor a                                         ; $752E
    call Ball_DrawMenuBall                        ; $752F

    ; Music and fade in.
    play_music MUSIC_BALL_MENU                    ; $7532
    call Pal_FadeIn                               ; $7539
    next_state                                    ; $753C
    ret                                           ; $7540



; ================================================================================================================
; Mode20_State01_Menu
; BALL state 1, the menu: the rows and their choices (`Ball_MenuInput`), the cursor, the animations; A: the choice
; blinks, the caller is kept in `wMode20Caller`, on to the game (state 2); B: the main menu (mode $00).
; -- cross-references, generated from the code --
; Calls: Ball_DrawMenuBall, Ball_MenuAnimA, Ball_MenuAnimate, Ball_MenuBlinkSelection, Ball_MenuDrawCursor,
;     Ball_MenuInput
; Reads: hKeysNew, wMode
; Writes: wMode, wMode20Caller
; Listed in: Mode20_StateTable
; ================================================================================================================
; C
Mode20_State01_Menu::
    ; Rows, cursor, animations.
    call Ball_MenuInput                           ; $7541
    call Ball_MenuDrawCursor                      ; $7544
    call Ball_MenuAnimA                           ; $7547
    call Ball_MenuAnimate                         ; $754A
    xor a                                         ; $754D
    call Ball_DrawMenuBall                        ; $754E
    ldh a, [hKeysNew]                             ; $7551
    bit PADB_A, a                                 ; $7553
    jr z, jr_005_7574                             ; $7555

    ; A: the choice blinks, then the game; the mode it was started from is kept for the way back.
    play_sfx1 SFX1_CHOOSE_D                       ; $7557
    ld a, $01                                     ; $755E
    call Ball_MenuBlinkSelection                  ; $7560
    screen_off                                    ; $7563
    ld a, [wMode]                                 ; $7569
    ld [wMode20Caller], a                         ; $756C
    next_state                                    ; $756F
    ret                                           ; $7573


    ; B: it blinks too, then the main menu.
jr_005_7574:
    bit 1, a                                      ; $7574
    ret z                                         ; $7576

    play_sfx1 SFX1_TAG_DIGITS_JINGLE              ; $7577
    ld a, $02                                     ; $757E
    call Ball_MenuBlinkSelection                  ; $7580
    screen_off                                    ; $7583
    ld a, MODE_MAIN_MENU                          ; $7589
    ld [wMode], a                                 ; $758B
    set_state STATE_00_INIT                       ; $758E
    ret                                           ; $7593



; ================================================================================================================
; Ball_MenuInput
; Up / Down pick row 0 (music, `wPickMusic` 0-1) or row 1 (face, `wPickCharacter` 0-2: the limit is row + 1), the
; row redrawn; Left / Right step the row's value, no wrap.
; -- cross-references, generated from the code --
; Called by: Mode20_State01_Menu
; Calls: Ball_MenuLoadRow
; Reads: hKeysNew, wMenuRow
; Takes the address of: wMenuRow, wPickMusic
; ================================================================================================================
; C
Ball_MenuInput::
    ; Up: row 0. Down: row 1.
    ldh a, [hKeysNew]                             ; $7594
    bit PADB_UP, a                                ; $7596
    jr z, jr_005_759d                             ; $7598

    xor a                                         ; $759A
    jr jr_005_75a3                                ; $759B

jr_005_759d:
    bit 7, a                                      ; $759D
    jr z, jr_005_75b4                             ; $759F

    ld a, $01                                     ; $75A1

    ; A new row is drawn.
jr_005_75a3:
    ld hl, wMenuRow                               ; $75A3
    cp [hl]                                       ; $75A6
    jr z, jr_005_75b4                             ; $75A7

    ld [hl], a                                    ; $75A9
    play_sfx1 SFX1_MENU_CHOOSE                    ; $75AA
    call Ball_MenuLoadRow                         ; $75B1

    ; The value of the row; the last one is row + 1.
jr_005_75b4:
    ld a, [wMenuRow]                              ; $75B4
    ld c, a                                       ; $75B7
    ld b, $00                                     ; $75B8
    ld hl, wPickMusic                             ; $75BA
    add hl, bc                                    ; $75BD
    inc c                                         ; $75BE
    ldh a, [hKeysNew]                             ; $75BF
    ld b, a                                       ; $75C1
    ld a, [hl]                                    ; $75C2
    bit 5, b                                      ; $75C3
    jr z, jr_005_75cc                             ; $75C5

    and a                                         ; $75C7
    ret z                                         ; $75C8

    dec a                                         ; $75C9
    jr jr_005_75d2                                ; $75CA

    ; Left was one down, Right is one up.
jr_005_75cc:
    bit 4, b                                      ; $75CC
    ret z                                         ; $75CE

    cp c                                          ; $75CF
    ret z                                         ; $75D0

    inc a                                         ; $75D1

    ; Stored and heard.
jr_005_75d2:
    ld [hl], a                                    ; $75D2
    play_sfx1 SFX1_KEY_LEFT_RIGHT                 ; $75D3
    ret                                           ; $75DA



; ================================================================================================================
; Ball_MenuDrawCursor
; The menu cursor (meta-sprite $8E) at the place of row r, choice v from Ball_MenuDrawCursor_Tbl762B (Japanese
; ROM) [3 r + v], shown 8 frames of 16.
; -- cross-references, generated from the code --
; Called by: Mode20_State01_Menu
; Calls: Oam_AddMeta_B02_52BD
; Reads: hFrameCounter, wMenuRow
; Takes the address of: wPickMusic
; ================================================================================================================
; C: L3 pass: executed in BGB in 5 replay(s) of the organic corpus, modes 20 (roms/jp_rev_a/experiments/l3_names/)
Ball_MenuDrawCursor::
    ; Three places per row; shown 8 frames in 16.
    ld a, [wMenuRow]                              ; $75DB
    ld c, a                                       ; $75DE
    ld b, $00                                     ; $75DF
    ld hl, wPickMusic                             ; $75E1
    add hl, bc                                    ; $75E4
    ld a, [wMenuRow]                              ; $75E5
    ld c, a                                       ; $75E8
    sla a                                         ; $75E9
    add c                                         ; $75EB
    add [hl]                                      ; $75EC
    ld c, a                                       ; $75ED
    sla c                                         ; $75EE
    ld hl, Ball_MenuDrawCursor_Tbl7602            ; $75F0
    add hl, bc                                    ; $75F3
    ld c, [hl]                                    ; $75F4
    inc hl                                        ; $75F5
    ld b, [hl]                                    ; $75F6
    ldh a, [hFrameCounter]                        ; $75F7
    bit 3, a                                      ; $75F9
    ret z                                         ; $75FB

    ld a, $8e                                     ; $75FC
    call Oam_AddMeta_B02_52BD                     ; $75FE
    ret                                           ; $7601



; ================================================================================================================
; Ball_MenuDrawCursor_Tbl7602
; -- cross-references, generated from the code --
; Data: 12 bytes
; Shown on: mode $20 state $01 (BALL - menu)
; Address taken by: Ball_MenuDrawCursor
; ================================================================================================================
; C: auto: 12 bytes, bytes; referenced by Ball_MenuDrawCursor. L3 pass: read in BGB in 5 replay(s) of the organic
; corpus, modes 20 (roms/jp_rev_a/experiments/l3_names/)
Ball_MenuDrawCursor_Tbl7602::
    db $08, $60, $08, $70, $08, $80, $88, $60, $88, $70, $88, $80


; ================================================================================================================
; Ball_MenuAnimate
; BALL menu: the animations.
; -- cross-references, generated from the code --
; Called by: Mode20_State01_Menu
; Calls: Ball_MenuAnimB, Ball_MenuAnimC
; ================================================================================================================
; C: L3 pass: executed in BGB in 5 replay(s) of the organic corpus, modes 20 (roms/jp_rev_a/experiments/l3_names/)
Ball_MenuAnimate::
    call Ball_MenuAnimB                           ; $760E
    call Ball_MenuAnimC                           ; $7611
    ret                                           ; $7614



; ================================================================================================================
; Ball_MenuAnimB
; BALL menu: animation B.
; -- cross-references, generated from the code --
; Called by: Ball_MenuAnimate
; Calls: Oam_AddMeta_B02_52BD
; Reads: wMenuAnimBPhase, wMenuAnimBTick, wMenuRow, wPickMusic
; Writes: wMenuAnimBPhase, wMenuAnimBTick
; ================================================================================================================
; C: L3 pass: executed in BGB in 5 replay(s) of the organic corpus, modes 20 (roms/jp_rev_a/experiments/l3_names/)
Ball_MenuAnimB::
    ; This picture moves only when its row (0) is chosen.
    ld a, [wMenuRow]                              ; $7615
    and a                                         ; $7618
    jr z, jr_005_7621                             ; $7619

    xor a                                         ; $761B
    ld [wMenuAnimBPhase], a                       ; $761C
    jr jr_005_763a                                ; $761F

    ; 4 frames per picture, 4 pictures.
jr_005_7621:
    ld a, [wMenuAnimBTick]                        ; $7621
    inc a                                         ; $7624
    cp $04                                        ; $7625
    jr c, jr_005_7636                             ; $7627

    ld a, [wMenuAnimBPhase]                       ; $7629
    inc a                                         ; $762C
    cp $04                                        ; $762D
    jr c, jr_005_7632                             ; $762F

    xor a                                         ; $7631

jr_005_7632:
    ld [wMenuAnimBPhase], a                       ; $7632
    xor a                                         ; $7635

jr_005_7636:
    inc a                                         ; $7636
    ld [wMenuAnimBTick], a                        ; $7637

    ; At the place of the chosen music.
jr_005_763a:
    ld a, [wPickMusic]                            ; $763A
    sla a                                         ; $763D
    ld c, a                                       ; $763F
    ld b, $00                                     ; $7640
    ld hl, Ball_MenuAnimB_Tbl7658                 ; $7642
    add hl, bc                                    ; $7645
    ld c, [hl]                                    ; $7646
    inc hl                                        ; $7647
    ld b, [hl]                                    ; $7648
    ld a, [wMenuAnimBPhase]                       ; $7649
    ld e, a                                       ; $764C
    ld d, $00                                     ; $764D
    ld hl, Ball_MenuAnimB_Tbl765E                 ; $764F
    add hl, de                                    ; $7652
    ld a, [hl]                                    ; $7653
    call Oam_AddMeta_B02_52BD                     ; $7654
    ret                                           ; $7657



; ================================================================================================================
; Ball_MenuAnimB_Tbl7658
; -- cross-references, generated from the code --
; Data: 6 bytes
; Shown on: mode $20 state $01 (BALL - menu)
; Address taken by: Ball_MenuAnimB
; ================================================================================================================
; C: auto: 6 bytes, bytes; referenced by Ball_MenuAnimB. L3 pass: read in BGB in 5 replay(s) of the organic corpus,
; modes 20 (roms/jp_rev_a/experiments/l3_names/)
Ball_MenuAnimB_Tbl7658::
    db $18, $60, $18, $70, $18, $80


; ================================================================================================================
; Ball_MenuAnimB_Tbl765E
; -- cross-references, generated from the code --
; Data: 4 bytes
; Shown on: mode $20 state $01 (BALL - menu)
; Address taken by: Ball_MenuAnimB
; ================================================================================================================
; C: auto: 4 bytes, bytes; referenced by Ball_MenuAnimB. L3 pass: read in BGB in 5 replay(s) of the organic corpus,
; modes 20 (roms/jp_rev_a/experiments/l3_names/)
Ball_MenuAnimB_Tbl765E::
    db $84, $85, $86, $85


; ================================================================================================================
; Ball_MenuAnimC
; BALL menu: animation C.
; -- cross-references, generated from the code --
; Called by: Ball_MenuAnimate
; Calls: Oam_AddMeta_B02_52BD
; Reads: wMenuAnimCPhase, wMenuAnimCTick, wMenuRow, wPickCharacter
; Writes: wMenuAnimCPhase, wMenuAnimCTick
; ================================================================================================================
; C: L3 pass: executed in BGB in 5 replay(s) of the organic corpus, modes 20 (roms/jp_rev_a/experiments/l3_names/)
Ball_MenuAnimC::
    ; This picture moves only when its row (1) is chosen.
    ld a, [wMenuRow]                              ; $7662
    and a                                         ; $7665
    jr nz, jr_005_766e                            ; $7666

    xor a                                         ; $7668
    ld [wMenuAnimCPhase], a                       ; $7669
    jr jr_005_7687                                ; $766C

    ; 4 frames per picture, 4 pictures.
jr_005_766e:
    ld a, [wMenuAnimCTick]                        ; $766E
    inc a                                         ; $7671
    cp $04                                        ; $7672
    jr c, jr_005_7683                             ; $7674

    ld a, [wMenuAnimCPhase]                       ; $7676
    inc a                                         ; $7679
    cp $04                                        ; $767A
    jr c, jr_005_767f                             ; $767C

    xor a                                         ; $767E

jr_005_767f:
    ld [wMenuAnimCPhase], a                       ; $767F
    xor a                                         ; $7682

jr_005_7683:
    inc a                                         ; $7683
    ld [wMenuAnimCTick], a                        ; $7684

    ; At the place of the chosen face.
jr_005_7687:
    ld a, [wPickCharacter]                        ; $7687
    sla a                                         ; $768A
    ld c, a                                       ; $768C
    ld b, $00                                     ; $768D
    ld hl, Ball_MenuAnimC_Tbl76A5                 ; $768F
    add hl, bc                                    ; $7692
    ld c, [hl]                                    ; $7693
    inc hl                                        ; $7694
    ld b, [hl]                                    ; $7695
    ld a, [wMenuAnimCPhase]                       ; $7696
    ld e, a                                       ; $7699
    ld d, $00                                     ; $769A
    ld hl, Ball_MenuAnimC_Tbl76AB                 ; $769C
    add hl, de                                    ; $769F
    ld a, [hl]                                    ; $76A0
    call Oam_AddMeta_B02_52BD                     ; $76A1
    ret                                           ; $76A4



; ================================================================================================================
; Ball_MenuAnimC_Tbl76A5
; -- cross-references, generated from the code --
; Data: 6 bytes
; Shown on: mode $20 state $01 (BALL - menu)
; Address taken by: Ball_MenuAnimC
; ================================================================================================================
; C: auto: 6 bytes, bytes; referenced by Ball_MenuAnimC. L3 pass: read in BGB in 5 replay(s) of the organic corpus,
; modes 20 (roms/jp_rev_a/experiments/l3_names/)
Ball_MenuAnimC_Tbl76A5::
    db $80, $60, $80, $70, $80, $80


; ================================================================================================================
; Ball_MenuAnimC_Tbl76AB
; -- cross-references, generated from the code --
; Data: 4 bytes
; Shown on: mode $20 state $01 (BALL - menu)
; Address taken by: Ball_MenuAnimC
; ================================================================================================================
; C: auto: 4 bytes, bytes; referenced by Ball_MenuAnimC. L3 pass: read in BGB in 5 replay(s) of the organic corpus,
; modes 20 (roms/jp_rev_a/experiments/l3_names/)
Ball_MenuAnimC_Tbl76AB::
    db $81, $82, $83, $82


; ================================================================================================================
; Ball_MenuAnimA
; BALL menu: animation A.
; -- cross-references, generated from the code --
; Called by: Mode20_State01_Menu
; Calls: Oam_AddMeta_B02_52BD
; Reads: wMenuAnimAPhase, wMenuAnimATick, wMenuRow
; Writes: wMenuAnimAPhase, wMenuAnimATick
; ================================================================================================================
; C: L3 pass: executed in BGB in 5 replay(s) of the organic corpus, modes 20 (roms/jp_rev_a/experiments/l3_names/)
Ball_MenuAnimA::
    ; 3 frames per picture, 12 pictures.
    ld a, [wMenuAnimATick]                        ; $76AF
    inc a                                         ; $76B2
    cp $03                                        ; $76B3
    jr c, jr_005_76c4                             ; $76B5

    ld a, [wMenuAnimAPhase]                       ; $76B7
    inc a                                         ; $76BA
    cp $0c                                        ; $76BB
    jr c, jr_005_76c0                             ; $76BD

    xor a                                         ; $76BF

jr_005_76c0:
    ld [wMenuAnimAPhase], a                       ; $76C0
    xor a                                         ; $76C3

    ; At the place of the current row.
jr_005_76c4:
    inc a                                         ; $76C4
    ld [wMenuAnimATick], a                        ; $76C5
    ld a, [wMenuRow]                              ; $76C8
    sla a                                         ; $76CB
    ld c, a                                       ; $76CD
    ld b, $00                                     ; $76CE
    ld hl, Ball_MenuAnimA_Tbl76E6                 ; $76D0
    add hl, bc                                    ; $76D3
    ld c, [hl]                                    ; $76D4
    inc hl                                        ; $76D5
    ld b, [hl]                                    ; $76D6
    ld a, [wMenuAnimAPhase]                       ; $76D7
    ld e, a                                       ; $76DA
    ld d, $00                                     ; $76DB
    ld hl, Ball_MenuAnimA_Tbl76EA                 ; $76DD
    add hl, de                                    ; $76E0
    ld a, [hl]                                    ; $76E1
    call Oam_AddMeta_B02_52BD                     ; $76E2
    ret                                           ; $76E5



; ================================================================================================================
; Ball_MenuAnimA_Tbl76E6
; -- cross-references, generated from the code --
; Data: 4 bytes
; Shown on: mode $20 state $01 (BALL - menu)
; Address taken by: Ball_MenuAnimA
; ================================================================================================================
; C: auto: 4 bytes, bytes; referenced by Ball_MenuAnimA. L3 pass: read in BGB in 5 replay(s) of the organic corpus,
; modes 20 (roms/jp_rev_a/experiments/l3_names/)
Ball_MenuAnimA_Tbl76E6::
    db $11, $30, $91, $30


; ================================================================================================================
; Ball_MenuAnimA_Tbl76EA
; -- cross-references, generated from the code --
; Data: 12 bytes
; Shown on: mode $20 state $01 (BALL - menu)
; Address taken by: Ball_MenuAnimA
; ================================================================================================================
; C: auto: 12 bytes, bytes; referenced by Ball_MenuAnimA. L3 pass: read in BGB in 5 replay(s) of the organic corpus,
; modes 20 (roms/jp_rev_a/experiments/l3_names/)
Ball_MenuAnimA_Tbl76EA::
    db $87, $88, $89, $8a, $8b, $8c, $8d, $8c, $8b, $8a, $89, $88


; ================================================================================================================
; Ball_DrawMenuBall
; BALL menu: the ball sprite.
; -- cross-references, generated from the code --
; Called by: Ball_MenuBlinkSelection, Mode20_State00_MenuInit, Mode20_State01_Menu
; Calls: Oam_AddMeta_B02_52BD
; ================================================================================================================
; C: L3 pass: executed in BGB in 6 replay(s) of the organic corpus, modes 20 (roms/jp_rev_a/experiments/l3_names/)
Ball_DrawMenuBall::
    ld bc, $1870                                  ; $76F6
    add $7e                                       ; $76F9
    call Oam_AddMeta_B02_52BD                     ; $76FB
    ret                                           ; $76FE



; ================================================================================================================
; Ball_MenuBlinkSelection
; BALL menu: blinks the selection.
; -- cross-references, generated from the code --
; Called by: Mode20_State01_Menu
; Calls: Ball_DrawMenuBall, Oam_HideUnused
; Reads: hScratchA
; Writes: hScratchA
; ================================================================================================================
; C: L3 pass: executed in BGB in 4 replay(s) of the organic corpus, modes 20 (roms/jp_rev_a/experiments/l3_names/)
Ball_MenuBlinkSelection::
    ldh [hScratchA], a                            ; $76FF
    call Oam_HideUnused                           ; $7701
    rst Rst08_WaitVBlank                          ; $7704

    ; Three rounds.
    ld b, $03                                     ; $7705

    ; First at rest, then the picture given in A.
jr_005_7707:
    ld d, $00                                     ; $7707
    ld c, $02                                     ; $7709

    ; Each round is one frame shorter than the last: the blinking gets faster.
jr_005_770b:
    push bc                                       ; $770B
    ld a, b                                       ; $770C
    add $02                                       ; $770D

jr_005_770f:
    push af                                       ; $770F
    ld a, d                                       ; $7710
    call Ball_DrawMenuBall                        ; $7711
    call Oam_HideUnused                           ; $7714
    rst Rst08_WaitVBlank                          ; $7717
    pop af                                        ; $7718
    dec a                                         ; $7719
    jr nz, jr_005_770f                            ; $771A

    pop bc                                        ; $771C
    ldh a, [hScratchA]                            ; $771D
    ld d, a                                       ; $771F
    dec c                                         ; $7720
    jr nz, jr_005_770b                            ; $7721

    dec b                                         ; $7723
    jr nz, jr_005_7707                            ; $7724

    ret                                           ; $7726



; ================================================================================================================
; Ball_MenuLoadRow
; The BALL menu's lower panel for the row: row 0 (music) `Map_24_4480_Ball_MenuLoadRow_Part4500`, row 1 (face)
; `Map_24_46C0_Ball_MenuLoadRow`, 256 bytes to `$9880`.
; -- cross-references, generated from the code --
; Called by: Ball_MenuInput
; Calls: Vram_CopyFromBank
; Reads: wMenuRow
; ================================================================================================================
; C: L3 pass: not reached by the 206 BGB replays; executed in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz)
Ball_MenuLoadRow::
    ld a, [wMenuRow]                              ; $7727
    and a                                         ; $772A
    jr nz, jr_005_773c                            ; $772B

    farcopy Vram_CopyFromBank, Map_24_4480_Ball_MenuLoadRow_Part4500, $9880, $0100 ; $772D
    ret                                           ; $773B


jr_005_773c:
    farcopy Vram_CopyFromBank, Map_24_46C0_Ball_MenuLoadRow, $9880, $0100 ; $773C
    ret                                           ; $774A



; ================================================================================================================
; Mode20_State02_GameSetup
; BALL state 2: the game screen: the counters (best score) loaded, the Game Face tiles, the chosen face's
; graphics, three scroll bands (a STAT split at line $27, handler 5) for the juggler's background and pose; the
; HUD.
; -- cross-references, generated from the code --
; Calls: Ball_DrawHud, Ball_LoadCharacterGfx, Counters_Load_Far, GameFace_LoadTiles_Far, Mem_CopyFromBank
; Writes: hFarcallAArg, hLcdcShadow, hLycShadowSplit1, hScxBand1, hScxBand2, hScxShadow, hScyBand1, hScyBand2 (+ 4
;     more)
; Takes the address of: hStatShadow
; Listed in: Mode20_StateTable
; ================================================================================================================
; C
Mode20_State02_GameSetup::
    ; Display and palettes.
    ld a, LCDCF_WIN9C00 | LCDCF_OBJON | LCDCF_BGON ; $774B
    ldh [hLcdcShadow], a                          ; $774D
    ld a, DMGPAL_0123_NORMAL                      ; $774F
    ld [wPaletteTarget], a                        ; $7751
    ld [wPaletteTarget + $1], a                   ; $7754

    ; The scroll of the three bands.
    ld a, $d2                                     ; $7757
    ld [wPaletteTarget + $2], a                   ; $7759
    ld a, $00                                     ; $775C
    ldh [hScxShadow], a                           ; $775E
    ldh [hScxBand1], a                            ; $7760
    xor a                                         ; $7762
    ldh [hScyShadow], a                           ; $7763
    ldh [hScyBand1], a                            ; $7765
    ldh [hScxBand2], a                            ; $7767
    ld a, $98                                     ; $7769
    ldh [hScyBand2], a                            ; $776B
    ldh [hFarcallAArg], a                         ; $776D

    ; The best score, the tiles, the two maps, the juggler.
    farcall Counters_Load_Far                     ; $776F
    farcopy Mem_CopyFromBank, Gfx_1D_5D00_Mode20_State02_GameSetup, $8000, $0d80 ; $7777
    farcopy Mem_CopyFromBank, Map_22_7740_Mode20_State02_GameSetup, $9800, $0400 ; $7785
    farcopy Mem_CopyFromBank, Map_22_5F40_Mode20_State02_GameSetup, $9c00, $0400 ; $7793
    ldh [hFarcallAArg], a                         ; $77A1
    farcall GameFace_LoadTiles_Far                ; $77A3

    ; The raster split at line $27.
    call Ball_LoadCharacterGfx                    ; $77AB
    ld a, $27                                     ; $77AE
    ldh [hLycShadowSplit1], a                     ; $77B0
    ldh [hSplit1Latch], a                         ; $77B2
    ld hl, hStatShadow                            ; $77B4
    set 6, [hl]                                   ; $77B7
    ld hl, rIE                                    ; $77B9
    set 1, [hl]                                   ; $77BC
    ld a, $05                                     ; $77BE
    ldh [hStatHandlerIndex], a                    ; $77C0

    ; The LCD on, the scores.
    screen_on                                     ; $77C2
    call Ball_DrawHud                             ; $77CB
    next_state                                    ; $77CE
    ret                                           ; $77D2



; ================================================================================================================
; Mode20_State03_GameStart
; BALL state 3, a new game: the chosen music (Mode20_State03_GameStart_Tbl781B (Japanese ROM)), the game reset,
; score 0, the face's first pose; fade in; state 4.
; -- cross-references, generated from the code --
; Calls: Ball_DrawHud, Ball_DrawScore, Ball_LoadGfx8D80, Ball_ResetGame, Pal_FadeIn, Snd_PlayFromList
; Reads: wPickMusic
; Listed in: Mode20_StateTable
; ================================================================================================================
; C
Mode20_State03_GameStart::
    ld a, [wPickMusic]                            ; $77D3
    ld hl, Mode20_State03_GameStart_Tbl77F2       ; $77D6
    call Snd_PlayFromList                         ; $77D9
    call Ball_DrawHud                             ; $77DC
    call Ball_ResetGame                           ; $77DF
    call Ball_DrawScore                           ; $77E2
    ld c, $00                                     ; $77E5
    call Ball_LoadGfx8D80                         ; $77E7
    call Pal_FadeIn                               ; $77EA
    next_state                                    ; $77ED
    ret                                           ; $77F1



; ================================================================================================================
; Mode20_State03_GameStart_Tbl77F2
; -- cross-references, generated from the code --
; Data: 4 bytes
; Shown on: mode $20 state $03 (BALL - game start), mode $20 state $07 (BALL - pause)
; Address taken by: Mode20_State03_GameStart, Mode20_State07_Pause
; ================================================================================================================
; C: auto: 4 bytes, bytes; referenced by Mode20_State03_GameStart, Mode20_State07_Pause. L3 pass: read in BGB in 4
; replay(s) of the organic corpus, modes 20 (roms/jp_rev_a/experiments/l3_names/)
Mode20_State03_GameStart_Tbl77F2::
    db MUSIC_BALL_BGM_1, SNDCH_MUSIC  ; #1
    db MUSIC_BALL_BGM_2, SNDCH_MUSIC  ; #2


; ================================================================================================================
; Mode20_State04_Play
; BALL state 4, one frame of the game: the balls step (`Ball_StepObjects`), the juggler moves
; (`Ball_PlayerInput`), animation, scroll bands, the balls drawn, the catches (`Ball_Collide`). Start: 10 frames,
; music off, the pause (state 7).
; -- cross-references, generated from the code --
; Calls: Ball_Animate, Ball_Collide, Ball_DrawHud, Ball_DrawObjects, Ball_DrawPlayer, Ball_PlayerInput,
;     Ball_PoseScroll, Ball_ScrollBg (+ 2 more)
; Reads: hKeysNew
; Listed in: Mode20_StateTable
; ================================================================================================================
; C
Mode20_State04_Play::
    ; One frame: balls first, then the juggler, then the catches.
    call Ball_DrawHud                             ; $77F6
    call Ball_StepObjects                         ; $77F9
    call Ball_PlayerInput                         ; $77FC
    call Ball_Animate                             ; $77FF
    call Ball_DrawPlayer                          ; $7802
    call Ball_ScrollBg                            ; $7805
    call Ball_PoseScroll                          ; $7808
    call Ball_DrawObjects                         ; $780B
    call Ball_Collide                             ; $780E

    ; Start: the pause.
    ldh a, [hKeysNew]                             ; $7811
    bit PADB_START, a                             ; $7813
    ret z                                         ; $7815

    play_sfx1 SFX1_KEY_START                      ; $7816
    ld bc, $000a                                  ; $781D
    call Wait_Frames                              ; $7820
    play_music MUSIC_STOP                         ; $7823
    set_state STATE_20_PAUSE                      ; $782A
    ret                                           ; $782F



; ================================================================================================================
; Mode20_State05_PlayDemo
; BALL state 5, the demo after a game over: the same frame with the autopilot's keys (`Ball_DemoInput`); any key
; starts a new game (state 3).
; -- cross-references, generated from the code --
; Calls: Ball_Animate, Ball_Collide, Ball_DemoInput, Ball_DrawHud, Ball_DrawObjects, Ball_DrawPlayer,
;     Ball_PlayerInput, Ball_PoseScroll (+ 3 more)
; Reads: hKeysNew
; Listed in: Mode20_StateTable
; ================================================================================================================
; C: input from the demo / autopilot (7DB4)
Mode20_State05_PlayDemo::
    ; The real keys are kept aside: the demo writes its own.
    ldh a, [hKeysNew]                             ; $7830
    push af                                       ; $7832
    call Ball_DemoInput                           ; $7833

    ; One frame of the game.
    call Ball_DrawHud                             ; $7836
    call Ball_StepObjects                         ; $7839
    call Ball_PlayerInput                         ; $783C
    call Ball_Animate                             ; $783F
    call Ball_DrawPlayer                          ; $7842
    call Ball_ScrollBg                            ; $7845
    call Ball_PoseScroll                          ; $7848
    call Ball_DrawObjects                         ; $784B
    call Ball_Collide                             ; $784E

    ; A real key: a new game.
    pop af                                        ; $7851
    bit 1, a                                      ; $7852
    jr z, jr_005_7863                             ; $7854

    play_sfx1 SFX1_KEY_B                          ; $7856
    set_state STATE_20_LEAVE                      ; $785D
    ret                                           ; $7862


jr_005_7863:
    and a                                         ; $7863
    ret z                                         ; $7864

    set_state STATE_20_GAME_START                 ; $7865
    call Pal_FadeOut                              ; $786A
    ret                                           ; $786D



; ================================================================================================================
; Mode20_State06_GameOver
; BALL state 6, game over: the palettes blink (6 flips), then the game-over music and the face's last pose; after
; a 120-frame time-out any key goes to the result screen (state 9); left alone, 8 x 256 frames later, the demo
; (state 5) with a fresh game.
; -- cross-references, generated from the code --
; Calls: Ball_DrawHud, Ball_DrawObjects, Ball_DrawPlayer, Ball_DrawScore, Ball_FlipPalettes, Ball_LoadGfx8D80,
;     Ball_ResetGame
; Reads: hFrameCounter, hKeysNew, wBallGameoverBlink, wBallGameoverTimeout
; Writes: wBallGameoverBlink, wBallGameoverTimeout
; Takes the address of: wBallGameoverDelay
; Listed in: Mode20_StateTable
; ================================================================================================================
; C
Mode20_State06_GameOver::
    ; The game goes on being drawn.
    call Ball_DrawHud                             ; $786E
    call Ball_DrawPlayer                          ; $7871
    call Ball_DrawObjects                         ; $7874

    ; Each count that ends inverts the palettes.
    ld a, [wBallGameoverBlink]                    ; $7877
    dec a                                         ; $787A
    call z, Ball_FlipPalettes                     ; $787B
    jr nz, jr_005_788f                            ; $787E

    ; At the last one, the music and the last face.
    play_music MUSIC_BALL_GAME_OVER               ; $7880
    push af                                       ; $7887
    rst Rst08_WaitVBlank                          ; $7888
    ld c, $03                                     ; $7889
    call Ball_LoadGfx8D80                         ; $788B
    pop af                                        ; $788E

    ; The next count.
jr_005_788f:
    bit 7, a                                      ; $788F
    jr nz, jr_005_7896                            ; $7891

    ld [wBallGameoverBlink], a                    ; $7893

    ; Two seconds without the keys.
jr_005_7896:
    ld a, [wBallGameoverTimeout]                  ; $7896
    dec a                                         ; $7899
    jr nz, jr_005_78b7                            ; $789A

    ; Then any key: the result.
    ldh a, [hKeysNew]                             ; $789C
    and a                                         ; $789E
    jr z, jr_005_78ba                             ; $789F

    screen_off                                    ; $78A1
    stat_irq_off                                  ; $78A7
    set_state STATE_20_RESULT_INIT                ; $78B1
    ret                                           ; $78B6


jr_005_78b7:
    ld [wBallGameoverTimeout], a                  ; $78B7

    ; The demo comes after eight times 256 frames.
jr_005_78ba:
    ldh a, [hFrameCounter]                        ; $78BA
    and a                                         ; $78BC
    ret nz                                        ; $78BD

    ld hl, wBallGameoverDelay                     ; $78BE
    dec [hl]                                      ; $78C1
    ret nz                                        ; $78C2

    ; A new game for the demo.
    ld c, $00                                     ; $78C3
    call Ball_LoadGfx8D80                         ; $78C5
    set_state STATE_20_PLAY_DEMO                  ; $78C8
    call Ball_FlipPalettes                        ; $78CD
    call Ball_DrawHud                             ; $78D0
    call Ball_ResetGame                           ; $78D3
    call Ball_DrawScore                           ; $78D6
    ret                                           ; $78D9



; ================================================================================================================
; Mode20_State07_Pause
; BALL state 7, the pause: the pause text; A or Start resume (the music again, state 4); B leaves (state 8).
; -- cross-references, generated from the code --
; Calls: Ball_DrawHud, Ball_DrawPauseText, Ball_DrawPlayer, Snd_PlayFromList, Wait_Frames
; Reads: hKeysNew, wPickMusic
; Listed in: Mode20_StateTable
; ================================================================================================================
; C: L3 pass: executed in BGB in 1 replay(s) of the organic corpus, modes 20 (roms/jp_rev_a/experiments/l3_names/)
Mode20_State07_Pause::
    ; Nothing moves.
    call Ball_DrawHud                             ; $78DA
    call Ball_DrawPlayer                          ; $78DD
    call Ball_DrawPauseText                       ; $78E0
    ldh a, [hKeysNew]                             ; $78E3
    bit PADB_A, a                                 ; $78E5
    jr nz, jr_005_78ed                            ; $78E7

    bit PADB_START, a                             ; $78E9
    jr z, jr_005_7909                             ; $78EB

    ; A or Start: the music again, on with the game.
jr_005_78ed:
    play_sfx1 SFX1_KEY_START                      ; $78ED
    ld bc, $000a                                  ; $78F4
    call Wait_Frames                              ; $78F7
    ld a, [wPickMusic]                            ; $78FA
    ld hl, Mode20_State03_GameStart_Tbl77F2       ; $78FD
    call Snd_PlayFromList                         ; $7900
    set_state STATE_20_PLAY                       ; $7903
    ret                                           ; $7908


    ; B: out.
jr_005_7909:
    bit 1, a                                      ; $7909
    ret z                                         ; $790B

    play_sfx1 SFX1_KEY_B                          ; $790C
    set_state STATE_20_LEAVE                      ; $7913
    ret                                           ; $7918



; ================================================================================================================
; Ball_DrawPauseText
; BALL: the pause text.
; -- cross-references, generated from the code --
; Called by: Mode20_State07_Pause
; Calls: Oam_AddMeta_B01_5D2B
; ================================================================================================================
; C: L3 pass: executed in BGB in 1 replay(s) of the organic corpus, modes 20 (roms/jp_rev_a/experiments/l3_names/)
Ball_DrawPauseText::
    ld bc, $5048                                  ; $7919
    ld a, $b7                                     ; $791C
    call Oam_AddMeta_B01_5D2B                     ; $791E
    ret                                           ; $7921



; ================================================================================================================
; Mode20_State08_Leave
; BALL state 8: screen off; opened from MAGIC, back to mode $16 with state 1 (the value of `STATE_20_MENU`,
; MAGIC's redraw state); else the BALL menu (state 0).
; -- cross-references, generated from the code --
; Calls: Ball_DrawHud
; Reads: wMode20Caller
; Writes: wMode
; Listed in: Mode20_StateTable
; ================================================================================================================
; C
Mode20_State08_Leave::
    call Ball_DrawHud                             ; $7922
    screen_off                                    ; $7925
    stat_irq_off                                  ; $792B
    ld a, [wMode20Caller]                         ; $7935
    cp MODE_SHUTTERBUG_MAGIC                      ; $7938
    jr nz, jr_005_7945                            ; $793A

    ld [wMode], a                                 ; $793C
    set_state STATE_20_MENU                       ; $793F
    ret                                           ; $7944


jr_005_7945:
    set_state STATE_20_MENU_INIT                  ; $7945
    ret                                           ; $794A



; ================================================================================================================
; Mode20_State09_ResultInit
; BALL state 9: the result screen (score and best), fade in.
; -- cross-references, generated from the code --
; Calls: Mem_CopyFromBank, Pal_FadeIn
; Writes: hLcdcShadow, hScxShadow, hScyShadow, wPaletteTarget
; Listed in: Mode20_StateTable
; ================================================================================================================
; C
Mode20_State09_ResultInit::
    ; Display, palettes, scroll.
    ld a, LCDCF_WIN9C00 | LCDCF_BLK01 | LCDCF_OBJON | LCDCF_BGON ; $794B
    ldh [hLcdcShadow], a                          ; $794D
    ld a, DMGPAL_0123_NORMAL                      ; $794F
    ld [wPaletteTarget], a                        ; $7951
    ld [wPaletteTarget + $1], a                   ; $7954
    ld a, $d2                                     ; $7957
    ld [wPaletteTarget + $2], a                   ; $7959
    xor a                                         ; $795C
    ldh [hScxShadow], a                           ; $795D
    ldh [hScyShadow], a                           ; $795F

    ; The result screen.
    farcopy Mem_CopyFromBank, Gfx_1B_5100_Ball_LoseScreen_Tiles, $8000, $1000 ; $7961
    farcopy Mem_CopyFromBank, Map_23_4CC0_Ball_LoseScreen_Map, $9800, $0400 ; $796F
    screen_on                                     ; $797D
    call Pal_FadeIn                               ; $7986
    next_state                                    ; $7989
    ret                                           ; $798D



; ================================================================================================================
; Mode20_State0A_ResultKeys
; BALL state $0A: A or B (kept in `wAbResult`, with its sound): state $0B.
; -- cross-references, generated from the code --
; Reads: hKeysNew
; Writes: wAbResult
; Listed in: Mode20_StateTable
; ================================================================================================================
; C
Mode20_State0A_ResultKeys::
    ldh a, [hKeysNew]                             ; $798E
    and PADF_A | PADF_B                           ; $7990
    ret z                                         ; $7992

    ld [wAbResult], a                             ; $7993
    bit 0, a                                      ; $7996
    jr z, jr_005_79a6                             ; $7998

    play_sfx1 SFX1_KEY_A                          ; $799A
    next_state                                    ; $79A1
    ret                                           ; $79A5


jr_005_79a6:
    play_sfx1 SFX1_KEY_B                          ; $79A6
    next_state                                    ; $79AD
    ret                                           ; $79B1



; ================================================================================================================
; Mode20_State0B_ResultLeave
; BALL state $0B: A: another game (state 2); B: as state 8, MAGIC or the BALL menu.
; -- cross-references, generated from the code --
; Reads: wAbResult, wMode20Caller
; Writes: wMode
; Listed in: Mode20_StateTable
; ================================================================================================================
; C
Mode20_State0B_ResultLeave::
    ; A: another game.
    screen_off                                    ; $79B2
    ld a, [wAbResult]                             ; $79B8
    bit 0, a                                      ; $79BB
    jr z, jr_005_79c5                             ; $79BD

    set_state STATE_20_GAME_SETUP                 ; $79BF
    ret                                           ; $79C4


    ; B: back to the mode that opened the game,
jr_005_79c5:
    ld a, [wMode20Caller]                         ; $79C5
    cp MODE_SHUTTERBUG_MAGIC                      ; $79C8
    jr nz, jr_005_79d6                            ; $79CA

    ld [wMode], a                                 ; $79CC
    set_state STATE_20_MENU                       ; $79CF
    jr jr_005_79db                                ; $79D4

    ; or to its own menu.
jr_005_79d6:
    set_state STATE_20_MENU_INIT                  ; $79D6

jr_005_79db:
    ret                                           ; $79DB



; ================================================================================================================
; Ball_ResetGame
; A new game: score 0, ball 0 at step 0 going up (+1), ball 1 at step 9 going down (-1), ball 2 at 0 going up; the
; juggler in place 1 (middle); speed accumulator 0.
; -- cross-references, generated from the code --
; Called by: Mode20_State03_GameStart, Mode20_State06_GameOver
; Writes: wBallBlinkCounter, wBallBlinkPhase, wBallDir, wBallNextIndex, wBallPlayerPos, wBallPos, wBallPose,
;     wBallScoreBcd (+ 1 more)
; ================================================================================================================
; C: score; positions; directions; speed
Ball_ResetGame::
    ; Ball 1 goes down; pose, places, speed and score at 0.
    ld a, $ff                                     ; $79DC
    ld [wBallDir + $1], a                         ; $79DE
    inc a                                         ; $79E1
    ld [wBallPose], a                             ; $79E2
    ld [wBallPos], a                              ; $79E5
    ld [wBallPos + $2], a                         ; $79E8
    ld [wBallSpeedAcc], a                         ; $79EB
    ld [wBallSpeedAcc + $1], a                    ; $79EE
    ld [wBallNextIndex], a                        ; $79F1
    ld [wBallScoreBcd], a                         ; $79F4
    ld [wBallScoreBcd + $1], a                    ; $79F7
    ld [wBallBlinkCounter], a                     ; $79FA

    ; Balls 0 and 2 go up; the juggler in the middle.
    inc a                                         ; $79FD
    ld [wBallDir], a                              ; $79FE
    ld [wBallDir + $2], a                         ; $7A01
    ld [wBallBlinkPhase], a                       ; $7A04
    ld [wBallPlayerPos], a                        ; $7A07

    ; Ball 1 starts high, so that the balls do not fall together.
    ld a, $09                                     ; $7A0A
    ld [wBallPos + $1], a                         ; $7A0C
    ret                                           ; $7A0F



; ================================================================================================================
; Ball_PlayerInput
; Left or B moves the juggler one place left, Right or A one place right (places 0-2), with a sound.
; -- cross-references, generated from the code --
; Called by: Mode20_State04_Play, Mode20_State05_PlayDemo
; Reads: wBallPlayerPos
; Writes: wBallPlayerPos
; Takes the address of: hKeysNew
; ================================================================================================================
; C
Ball_PlayerInput::
    ; Left or B.
    ld a, [wBallPlayerPos]                        ; $7A10
    ld hl, hKeysNew                               ; $7A13
    bit 5, [hl]                                   ; $7A16
    jr nz, jr_005_7a1e                            ; $7A18

    bit 1, [hl]                                   ; $7A1A
    jr z, jr_005_7a2a                             ; $7A1C

jr_005_7a1e:
    and a                                         ; $7A1E
    ret z                                         ; $7A1F

    play_sfx1 SFX1_KEY_LEFT_RIGHT                 ; $7A20
    dec a                                         ; $7A27
    jr jr_005_7a3c                                ; $7A28

    ; Right or A.
jr_005_7a2a:
    bit 4, [hl]                                   ; $7A2A
    jr nz, jr_005_7a31                            ; $7A2C

    bit 0, [hl]                                   ; $7A2E
    ret z                                         ; $7A30

jr_005_7a31:
    cp $02                                        ; $7A31
    ret z                                         ; $7A33

    play_sfx1 SFX1_KEY_LEFT_RIGHT                 ; $7A34
    inc a                                         ; $7A3B

jr_005_7a3c:
    ld [wBallPlayerPos], a                        ; $7A3C
    ret                                           ; $7A3F



; ================================================================================================================
; Ball_DrawPlayer
; BALL: the player sprite.
; -- cross-references, generated from the code --
; Called by: Mode20_State04_Play, Mode20_State05_PlayDemo, Mode20_State06_GameOver, Mode20_State07_Pause
; Calls: Oam_AddMeta_B01_5D2B
; Reads: wBallPlayerPos
; ================================================================================================================
; C
Ball_DrawPlayer::
    ; Two sprites per place: x and picture of each.
    ld a, [wBallPlayerPos]                        ; $7A40
    sla a                                         ; $7A43
    sla a                                         ; $7A45
    ld c, a                                       ; $7A47
    ld b, $00                                     ; $7A48
    ld hl, Ball_DrawPlayer_Tbl7A61                ; $7A4A
    add hl, bc                                    ; $7A4D
    ld b, [hl]                                    ; $7A4E
    inc hl                                        ; $7A4F
    ld c, $70                                     ; $7A50
    ld a, [hl+]                                   ; $7A52
    push hl                                       ; $7A53
    call Oam_AddMeta_B01_5D2B                     ; $7A54
    pop hl                                        ; $7A57
    ld b, [hl]                                    ; $7A58
    inc hl                                        ; $7A59
    ld c, $70                                     ; $7A5A
    ld a, [hl]                                    ; $7A5C
    call Oam_AddMeta_B01_5D2B                     ; $7A5D
    ret                                           ; $7A60



; ================================================================================================================
; Ball_DrawPlayer_Tbl7A61
; -- cross-references, generated from the code --
; Data: 12 bytes
; Shown on: mode $20 state $04 (BALL - play), mode $20 state $05 (BALL - play demo), mode $20 state $06 (BALL -
;     game over), mode $20 state $07 (BALL - pause)
; Address taken by: Ball_DrawPlayer
; ================================================================================================================
; C: auto: 12 bytes, bytes; referenced by Ball_DrawPlayer. L3 pass: read in BGB in 4 replay(s) of the organic corpus,
; modes 20 (roms/jp_rev_a/experiments/l3_names/)
Ball_DrawPlayer_Tbl7A61::
    db $20, $b5, $70, $b4, $28, $b1, $78, $b2, $30, $b3, $80, $b6


; ================================================================================================================
; Ball_ScrollBg
; BALL: scrolls the background band.
; -- cross-references, generated from the code --
; Called by: Mode20_State04_Play, Mode20_State05_PlayDemo
; Reads: wBallPlayerPos
; Writes: hScxBand2, hScyBand2
; ================================================================================================================
; C: L3 pass: executed in BGB in 4 replay(s) of the organic corpus, modes 20 (roms/jp_rev_a/experiments/l3_names/)
Ball_ScrollBg::
    ld a, [wBallPlayerPos]                        ; $7A6D
    sla a                                         ; $7A70
    ld c, a                                       ; $7A72
    ld b, $00                                     ; $7A73
    ld hl, Ball_ScrollBg_Tbl7A80                  ; $7A75
    add hl, bc                                    ; $7A78
    ld a, [hl+]                                   ; $7A79
    ldh [hScyBand2], a                            ; $7A7A
    ld a, [hl]                                    ; $7A7C
    ldh [hScxBand2], a                            ; $7A7D
    ret                                           ; $7A7F



; ================================================================================================================
; Ball_ScrollBg_Tbl7A80
; -- cross-references, generated from the code --
; Data: 6 bytes
; Shown on: mode $20 state $04 (BALL - play), mode $20 state $05 (BALL - play demo)
; Address taken by: Ball_ScrollBg
; ================================================================================================================
; C: auto: 6 bytes, bytes; referenced by Ball_ScrollBg. L3 pass: read in BGB in 4 replay(s) of the organic corpus,
; modes 20 (roms/jp_rev_a/experiments/l3_names/)
Ball_ScrollBg_Tbl7A80::
    db $e8, $08, $98, $00, $c0, $f8


; ================================================================================================================
; Ball_PoseScroll
; BALL: scrolls the pose band.
; -- cross-references, generated from the code --
; Called by: Mode20_State04_Play, Mode20_State05_PlayDemo
; Reads: wBallPlayerPos, wBallPose
; Writes: hScxBand1, hScyBand1
; ================================================================================================================
; C: L3 pass: executed in BGB in 4 replay(s) of the organic corpus, modes 20 (roms/jp_rev_a/experiments/l3_names/)
Ball_PoseScroll::
    ; The background map holds the juggler in each place and pose: scroll X picks the place,
    ld a, [wBallPlayerPos]                        ; $7A86
    ld c, a                                       ; $7A89
    ld b, $00                                     ; $7A8A
    ld hl, Ball_PoseScroll_Tbl7AA1                ; $7A8C
    add hl, bc                                    ; $7A8F
    ld a, [hl]                                    ; $7A90
    ldh [hScxBand1], a                            ; $7A91

    ; scroll Y the pose.
    ld a, [wBallPose]                             ; $7A93
    ld c, a                                       ; $7A96
    ld b, $00                                     ; $7A97
    ld hl, Ball_PoseScroll_Tbl7AA4                ; $7A99
    add hl, bc                                    ; $7A9C
    ld a, [hl]                                    ; $7A9D
    ldh [hScyBand1], a                            ; $7A9E
    ret                                           ; $7AA0



; ================================================================================================================
; Ball_PoseScroll_Tbl7AA1
; -- cross-references, generated from the code --
; Data: 3 bytes
; Shown on: mode $20 state $04 (BALL - play), mode $20 state $05 (BALL - play demo)
; Address taken by: Ball_PoseScroll
; ================================================================================================================
; C: auto: 3 bytes, bytes; referenced by Ball_PoseScroll. L3 pass: read in BGB in 4 replay(s) of the organic corpus,
; modes 20 (roms/jp_rev_a/experiments/l3_names/)
Ball_PoseScroll_Tbl7AA1::
    db $08, $00, $f8


; ================================================================================================================
; Ball_PoseScroll_Tbl7AA4
; -- cross-references, generated from the code --
; Data: 3 bytes
; Shown on: mode $20 state $04 (BALL - play), mode $20 state $05 (BALL - play demo)
; Address taken by: Ball_PoseScroll
; ================================================================================================================
; C: auto: 3 bytes, bytes; referenced by Ball_PoseScroll. L3 pass: read in BGB in 4 replay(s) of the organic corpus,
; modes 20 (roms/jp_rev_a/experiments/l3_names/)
Ball_PoseScroll_Tbl7AA4::
    db $00, $48, $90


; ================================================================================================================
; Ball_StepObjects
; The balls' clock: a 16-bit speed from the score is added to `wBallSpeedAcc`; on a carry one ball moves (round
; robin `wBallNextIndex`, its tick sound $20 + ball). The speed: score 0-4 the first entry of
; Ball_StepObjects_Tbl7B6D (Japanese ROM), then Ball_StepObjects_Tbl7B6F (Japanese ROM) [10 x hundreds + tens] up
; to entry 39 (score 399), and from 400 on, entry 40 + tens digit, so the speed comes back each hundred. The ball
; steps by its direction; reaching -1 or the end of its arc (8, 10, 12, Ball_StepObjects_Tbl7BD3 (Japanese ROM))
; is a fall: game over (best score stored, blink and time-outs set).
; -- cross-references, generated from the code --
; Called by: Mode20_State04_Play, Mode20_State05_PlayDemo
; Calls: Ball_StoreBest, Snd_Sfx1
; Reads: wBallNextIndex, wBallScoreBcd, wBallSpeedAcc
; Writes: wBallAnimTick, wBallGameoverBlink, wBallGameoverDelay, wBallGameoverTimeout, wBallNextIndex, wBallPose,
;     wBallSpeedAcc, wBallStepFlag
; Takes the address of: wBallDir, wBallPos
; ================================================================================================================
; C: speed table 05:7B55; objects 0..2; bounce / miss; end of game
Ball_StepObjects::
    ; The speed word: from the score (BCD), see the header.
    xor a                                         ; $7AA7
    ld [wBallStepFlag], a                         ; $7AA8
    ld c, $28                                     ; $7AAB
    ld a, [wBallScoreBcd + $1]                    ; $7AAD
    cp $04                                        ; $7AB0
    jr nc, jr_005_7abd                            ; $7AB2

    sla a                                         ; $7AB4
    ld c, a                                       ; $7AB6
    sla a                                         ; $7AB7
    sla a                                         ; $7AB9
    add c                                         ; $7ABB
    ld c, a                                       ; $7ABC

jr_005_7abd:
    ld a, [wBallScoreBcd]                         ; $7ABD
    and $f0                                       ; $7AC0
    swap a                                        ; $7AC2
    add c                                         ; $7AC4
    ld c, a                                       ; $7AC5
    and a                                         ; $7AC6
    jr nz, jr_005_7ad5                            ; $7AC7

    ld a, [wBallScoreBcd]                         ; $7AC9
    cp $05                                        ; $7ACC
    jr nc, jr_005_7ad5                            ; $7ACE

    ld hl, Ball_StepObjects_Tbl7B55               ; $7AD0
    jr jr_005_7adf                                ; $7AD3

jr_005_7ad5:
    ld b, $00                                     ; $7AD5
    sla c                                         ; $7AD7
    rl b                                          ; $7AD9
    ld hl, Ball_StepObjects_Tbl7B57               ; $7ADB
    add hl, bc                                    ; $7ADE

    ; Add it to the accumulator; no carry, no step this frame.
jr_005_7adf:
    ld a, [wBallSpeedAcc]                         ; $7ADF
    add [hl]                                      ; $7AE2
    ld [wBallSpeedAcc], a                         ; $7AE3
    inc hl                                        ; $7AE6
    ld a, [wBallSpeedAcc + $1]                    ; $7AE7
    adc [hl]                                      ; $7AEA
    ld [wBallSpeedAcc + $1], a                    ; $7AEB
    ret nc                                        ; $7AEE

    ; A step: the tick sound of the ball that moves; a fallen ball (step -1 or the end of its arc) does not move.
    ld a, $01                                     ; $7AEF
    ld [wBallStepFlag], a                         ; $7AF1
    ld a, [wBallNextIndex]                        ; $7AF4
    add $20                                       ; $7AF7
    call Snd_Sfx1                                 ; $7AF9
    ld a, [wBallNextIndex]                        ; $7AFC
    ld c, a                                       ; $7AFF
    ld b, $00                                     ; $7B00
    ld hl, wBallPos                               ; $7B02
    add hl, bc                                    ; $7B05
    ld a, [hl]                                    ; $7B06
    bit 7, a                                      ; $7B07
    ret nz                                        ; $7B09

    ld hl, Ball_StepObjects_Tbl7BBB               ; $7B0A
    add hl, bc                                    ; $7B0D
    cp [hl]                                       ; $7B0E
    ret z                                         ; $7B0F

    ; Move it by its direction; still in the air: the next ball moves next time.
    ld hl, wBallDir                               ; $7B10
    add hl, bc                                    ; $7B13
    add [hl]                                      ; $7B14
    ld hl, wBallPos                               ; $7B15
    add hl, bc                                    ; $7B18
    ld [hl], a                                    ; $7B19
    bit 7, a                                      ; $7B1A
    jr nz, jr_005_7b32                            ; $7B1C

    ld hl, Ball_StepObjects_Tbl7BBB               ; $7B1E
    add hl, bc                                    ; $7B21
    cp [hl]                                       ; $7B22
    jr z, jr_005_7b32                             ; $7B23

    ld a, [wBallNextIndex]                        ; $7B25
    inc a                                         ; $7B28
    cp $03                                        ; $7B29
    jr nz, jr_005_7b2e                            ; $7B2B

    xor a                                         ; $7B2D

jr_005_7b2e:
    ld [wBallNextIndex], a                        ; $7B2E
    ret                                           ; $7B31


    ; It fell: game over, the best score stored, the blink and time-outs set.
jr_005_7b32:
    set_state STATE_20_GAME_OVER                  ; $7B32
    call Ball_StoreBest                           ; $7B37
    ld a, $06                                     ; $7B3A
    ld [wBallGameoverBlink], a                    ; $7B3C
    ld a, $08                                     ; $7B3F
    ld [wBallGameoverDelay], a                    ; $7B41
    ld a, $78                                     ; $7B44
    ld [wBallGameoverTimeout], a                  ; $7B46
    xor a                                         ; $7B49
    ld [wBallPose], a                             ; $7B4A
    xor a                                         ; $7B4D
    ld [wBallStepFlag], a                         ; $7B4E
    ld [wBallAnimTick], a                         ; $7B51
    ret                                           ; $7B54



; ================================================================================================================
; Ball_StepObjects_Tbl7B55
; -- cross-references, generated from the code --
; Data: 2 bytes
; Shown on: mode $20 state $04 (BALL - play), mode $20 state $05 (BALL - play demo)
; Address taken by: Ball_StepObjects
; ================================================================================================================
; C: auto: 2 bytes, bytes; referenced by Ball_StepObjects. L3 pass: read in BGB in 4 replay(s) of the organic corpus,
; modes 20 (roms/jp_rev_a/experiments/l3_names/)
Ball_StepObjects_Tbl7B55::
    dw $0c30


; ================================================================================================================
; Ball_StepObjects_Tbl7B57
; -- cross-references, generated from the code --
; Data: 100 bytes
; Shown on: mode $20 state $04 (BALL - play), mode $20 state $05 (BALL - play demo)
; Address taken by: Ball_StepObjects
; ================================================================================================================
; C: auto: 100 bytes, bytes; referenced by Ball_StepObjects. L3 pass: not reached by the 206 BGB replays; read in the
; organic runs of the core emulator (coverage/results/merged_state/cov.npz, first read in mode 1F 20)
Ball_StepObjects_Tbl7B57::
    db $38, $0e, $65, $13, $51, $14, $55, $15, $75, $16, $b4, $17, $19, $19, $ab, $1a
    db $72, $1c, $7a, $1e, $51, $14, $55, $15, $75, $16, $b4, $17, $19, $19, $ab, $1a
    db $72, $1c, $7a, $1e, $d2, $20, $8e, $23, $75, $16, $b4, $17, $19, $19, $ab, $1a
    db $72, $1c, $7a, $1e, $d2, $20, $8e, $23, $ca, $26, $ab, $2a, $19, $19, $ab, $1a
    db $72, $1c, $7a, $1e, $d2, $20, $8e, $23, $ca, $26, $ab, $2a, $68, $2f, $55, $35
    db $d2, $20, $8e, $23, $ca, $26, $ab, $2a, $68, $2f, $55, $35, $55, $35, $55, $35
    db $55, $35, $55, $35


; ================================================================================================================
; Ball_StepObjects_Tbl7BBB
; -- cross-references, generated from the code --
; Data: 3 bytes
; Shown on: mode $20 state $04 (BALL - play), mode $20 state $05 (BALL - play demo)
; Address taken by: Ball_StepObjects
; ================================================================================================================
; C: auto: 3 bytes, bytes; referenced by Ball_StepObjects. L3 pass: read in BGB in 4 replay(s) of the organic corpus,
; modes 20 (roms/jp_rev_a/experiments/l3_names/)
Ball_StepObjects_Tbl7BBB::
    db $08, $0a, $0c


; ================================================================================================================
; Ball_DrawObjects
; BALL: draws the balls.
; -- cross-references, generated from the code --
; Called by: Mode20_State04_Play, Mode20_State05_PlayDemo, Mode20_State06_GameOver
; Calls: Ball_DrawObject
; Reads: wBallPos
; ================================================================================================================
; C
Ball_DrawObjects::
    ld a, [wBallPos]                              ; $7BBE
    ld hl, Ball_DrawObjects_Tbl7C0B               ; $7BC1
    call Ball_DrawObject                          ; $7BC4
    ld a, [wBallPos + $1]                         ; $7BC7
    ld hl, Ball_DrawObjects_Tbl7C1F               ; $7BCA
    call Ball_DrawObject                          ; $7BCD
    ld a, [wBallPos + $2]                         ; $7BD0
    ld hl, Ball_DrawObjects_Tbl7C37               ; $7BD3
    call Ball_DrawObject                          ; $7BD6
    ret                                           ; $7BD9



; ================================================================================================================
; Ball_DrawObject
; One ball at the {y, x} of its step in the table at HL (step - 1 entry first, for the fall at -1): meta-sprite
; $B0 in flight; a fallen ball (y entry with bit 7) as $BC.
; -- cross-references, generated from the code --
; Called by: Ball_DrawObjects
; Calls: Oam_AddMeta_B01_5D2B
; Reads: wBallBlinkCounter, wBallBlinkPhase
; Writes: wBallBlinkCounter, wBallBlinkPhase
; ================================================================================================================
; C
Ball_DrawObject::
    ; The place of this step.
    inc a                                         ; $7BDA
    sla a                                         ; $7BDB
    ld c, a                                       ; $7BDD
    ld b, $00                                     ; $7BDE
    add hl, bc                                    ; $7BE0
    ld c, [hl]                                    ; $7BE1
    inc hl                                        ; $7BE2
    ld b, [hl]                                    ; $7BE3
    ld a, $b0                                     ; $7BE4
    bit 7, c                                      ; $7BE6
    jr nz, jr_005_7bee                            ; $7BE8

    call Oam_AddMeta_B01_5D2B                     ; $7BEA
    ret                                           ; $7BED


    ; A fallen ball. The phase read here is overwritten at once: it never changes the picture.
jr_005_7bee:
    ld a, [wBallBlinkPhase]                       ; $7BEE  The blink phase read here is overwritten by the next load: the fallen ball does not blink; the phase still flips every 18 frames.
    ld a, $bc                                     ; $7BF1
    call Oam_AddMeta_B01_5D2B                     ; $7BF3

    ; The phase turns every 18 frames, for nothing (see above).
    ld a, [wBallBlinkCounter]                     ; $7BF6
    cp $12                                        ; $7BF9
    jr nz, jr_005_7c06                            ; $7BFB

    ld a, [wBallBlinkPhase]                       ; $7BFD
    xor $01                                       ; $7C00
    ld [wBallBlinkPhase], a                       ; $7C02
    xor a                                         ; $7C05

jr_005_7c06:
    inc a                                         ; $7C06
    ld [wBallBlinkCounter], a                     ; $7C07
    ret                                           ; $7C0A



; ================================================================================================================
; Ball_DrawObjects_Tbl7C0B
; -- cross-references, generated from the code --
; Data: 20 bytes
; Shown on: mode $20 state $04 (BALL - play), mode $20 state $05 (BALL - play demo), mode $20 state $06 (BALL -
;     game over)
; Address taken by: Ball_DrawObjects
; ================================================================================================================
; C: auto: 20 bytes, bytes; referenced by Ball_DrawObjects. L3 pass: read in BGB in 4 replay(s) of the organic corpus,
; modes 20 (roms/jp_rev_a/experiments/l3_names/)
Ball_DrawObjects_Tbl7C0B::
    db $88, $17, $63, $28, $4a, $2b, $32, $33, $20, $44, $20, $5c, $32, $6d, $4a, $75
    db $63, $78, $88, $7e


; ================================================================================================================
; Ball_DrawObjects_Tbl7C1F
; -- cross-references, generated from the code --
; Data: 24 bytes
; Shown on: mode $20 state $04 (BALL - play), mode $20 state $05 (BALL - play demo), mode $20 state $06 (BALL -
;     game over)
; Address taken by: Ball_DrawObjects
; ================================================================================================================
; C: auto: 24 bytes, bytes; referenced by Ball_DrawObjects. L3 pass: read in BGB in 4 replay(s) of the organic corpus,
; modes 20 (roms/jp_rev_a/experiments/l3_names/)
Ball_DrawObjects_Tbl7C1F::
    db $88, $17, $63, $18, $4a, $1b, $32, $22, $1d, $2f, $12, $44, $12, $5c, $1d, $71
    db $32, $7e, $4a, $85, $63, $88, $88, $7e


; ================================================================================================================
; Ball_DrawObjects_Tbl7C37
; -- cross-references, generated from the code --
; Data: 28 bytes
; Shown on: mode $20 state $04 (BALL - play), mode $20 state $05 (BALL - play demo), mode $20 state $06 (BALL -
;     game over)
; Address taken by: Ball_DrawObjects
; ================================================================================================================
; C: auto: 28 bytes, bytes; referenced by Ball_DrawObjects. L3 pass: read in BGB in 4 replay(s) of the organic corpus,
; modes 20 (roms/jp_rev_a/experiments/l3_names/)
Ball_DrawObjects_Tbl7C37::
    db $88, $17, $63, $08, $48, $0b, $30, $12, $1a, $1d, $09, $2d, $05, $44, $05, $5c
    db $09, $73, $1a, $83, $30, $8e, $48, $95, $63, $98, $88, $7e


; ================================================================================================================
; Ball_Collide
; The catches: in place 0 the juggler's hands meet ball 0 at step 7 and ball 2 at step 0; in place 1 ball 1 at
; steps 9 and 0; in place 2 ball 2 at step 11 and ball 0 at step 0. A ball arriving there (not already turned)
; turns back, a point (`Ball_AddPoint`).
; -- cross-references, generated from the code --
; Called by: Mode20_State04_Play, Mode20_State05_PlayDemo
; Calls: Ball_AddPoint
; Reads: wBallPlayerPos, wBallPos
; Writes: wBallBounceFlag
; Takes the address of: wBallDir
; ================================================================================================================
; C
Ball_Collide::
    ; Place 0: ball 0 at step 7 and ball 2 at step 0.
    xor a                                         ; $7C53
    ld [wBallBounceFlag], a                       ; $7C54
    ld a, [wBallPlayerPos]                        ; $7C57
    and a                                         ; $7C5A
    jr nz, jr_005_7c8b                            ; $7C5B

    ld a, [wBallPos]                              ; $7C5D
    cp $07                                        ; $7C60
    jr nz, jr_005_7c75                            ; $7C62

    ld hl, wBallDir                               ; $7C64
    ld a, $ff                                     ; $7C67
    cp [hl]                                       ; $7C69
    jr z, jr_005_7c75                             ; $7C6A

    ld [hl], a                                    ; $7C6C
    call Ball_AddPoint                            ; $7C6D
    ld a, $01                                     ; $7C70
    ld [wBallBounceFlag], a                       ; $7C72

jr_005_7c75:
    ld a, [wBallPos + $2]                         ; $7C75
    and a                                         ; $7C78
    ret nz                                        ; $7C79

    ld hl, wBallDir + $2                          ; $7C7A
    ld a, $01                                     ; $7C7D
    cp [hl]                                       ; $7C7F
    ret z                                         ; $7C80

    ld [hl], a                                    ; $7C81
    call Ball_AddPoint                            ; $7C82
    ld a, $01                                     ; $7C85
    ld [wBallBounceFlag], a                       ; $7C87
    ret                                           ; $7C8A


    ; Place 1: ball 1 at steps 9 and 0.
jr_005_7c8b:
    dec a                                         ; $7C8B
    jr nz, jr_005_7cbc                            ; $7C8C

    ld a, [wBallPos + $1]                         ; $7C8E
    cp $09                                        ; $7C91
    jr nz, jr_005_7ca6                            ; $7C93

    ld hl, wBallDir + $1                          ; $7C95
    ld a, $ff                                     ; $7C98
    cp [hl]                                       ; $7C9A
    jr z, jr_005_7ca6                             ; $7C9B

    ld [hl], a                                    ; $7C9D
    call Ball_AddPoint                            ; $7C9E
    ld a, $01                                     ; $7CA1
    ld [wBallBounceFlag], a                       ; $7CA3

jr_005_7ca6:
    ld a, [wBallPos + $1]                         ; $7CA6
    and a                                         ; $7CA9
    ret nz                                        ; $7CAA

    ld hl, wBallDir + $1                          ; $7CAB
    ld a, $01                                     ; $7CAE
    cp [hl]                                       ; $7CB0
    ret z                                         ; $7CB1

    ld [hl], a                                    ; $7CB2
    call Ball_AddPoint                            ; $7CB3
    ld a, $01                                     ; $7CB6
    ld [wBallBounceFlag], a                       ; $7CB8
    ret                                           ; $7CBB


    ; Place 2: ball 2 at step 11 and ball 0 at step 0.
jr_005_7cbc:
    dec a                                         ; $7CBC
    ret nz                                        ; $7CBD

    ld a, [wBallPos + $2]                         ; $7CBE
    cp $0b                                        ; $7CC1
    jr nz, jr_005_7cd6                            ; $7CC3

    ld hl, wBallDir + $2                          ; $7CC5
    ld a, $ff                                     ; $7CC8
    cp [hl]                                       ; $7CCA
    jr z, jr_005_7cd6                             ; $7CCB

    ld [hl], a                                    ; $7CCD
    call Ball_AddPoint                            ; $7CCE
    ld a, $01                                     ; $7CD1
    ld [wBallBounceFlag], a                       ; $7CD3

jr_005_7cd6:
    ld a, [wBallPos]                              ; $7CD6
    and a                                         ; $7CD9
    ret nz                                        ; $7CDA

    ld hl, wBallDir                               ; $7CDB
    ld a, $01                                     ; $7CDE
    cp [hl]                                       ; $7CE0
    ret z                                         ; $7CE1

    ld [hl], a                                    ; $7CE2
    call Ball_AddPoint                            ; $7CE3
    ld a, $01                                     ; $7CE6
    ld [wBallBounceFlag], a                       ; $7CE8
    ret                                           ; $7CEB



; ================================================================================================================
; Ball_Animate
; The juggler's pose: idle for 70 frames or more, it follows the ball clock; a key pressed within 10 frames of the
; last gives pose 2, within 60 frames the clock's pose 1-2. (I)
; -- cross-references, generated from the code --
; Called by: Mode20_State04_Play, Mode20_State05_PlayDemo
; Reads: hKeysNew, wBallAnimTick, wBallIdleFrames
; Writes: wBallAnimTick, wBallIdleFrames, wBallPose
; Takes the address of: wBallStepFlag
; ================================================================================================================
; C
Ball_Animate::
    ; The clock of the balls.
    ld a, [wBallAnimTick]                         ; $7CEC
    ld hl, wBallStepFlag                          ; $7CEF
    add [hl]                                      ; $7CF2
    ld [wBallAnimTick], a                         ; $7CF3

    ; Frames since the last key, up to 255.
    ld a, [wBallIdleFrames]                       ; $7CF6
    cp $ff                                        ; $7CF9
    jr z, jr_005_7d01                             ; $7CFB

    inc a                                         ; $7CFD
    ld [wBallIdleFrames], a                       ; $7CFE

    ; Long idle: the juggler moves with the balls.
jr_005_7d01:
    cp $46                                        ; $7D01
    jr c, jr_005_7d0f                             ; $7D03

    ld a, [wBallAnimTick]                         ; $7D05
    srl a                                         ; $7D08
    and $01                                       ; $7D0A
    ld [wBallPose], a                             ; $7D0C

    ; A key: how long since the last one?
jr_005_7d0f:
    ldh a, [hKeysNew]                             ; $7D0F
    and a                                         ; $7D11
    ret z                                         ; $7D12

    ld a, [wBallIdleFrames]                       ; $7D13
    push af                                       ; $7D16
    xor a                                         ; $7D17
    ld [wBallIdleFrames], a                       ; $7D18
    pop af                                        ; $7D1B
    cp $0a                                        ; $7D1C
    jr nc, jr_005_7d26                            ; $7D1E

    ; Under 10 frames: a hurried pose.
    ld a, $02                                     ; $7D20
    ld [wBallPose], a                             ; $7D22
    ret                                           ; $7D25


    ; Under 60: pose 1 or 2, with the balls.
jr_005_7d26:
    cp $3c                                        ; $7D26
    ret nc                                        ; $7D28

    ld a, [wBallAnimTick]                         ; $7D29
    srl a                                         ; $7D2C
    and $01                                       ; $7D2E
    inc a                                         ; $7D30
    ld [wBallPose], a                             ; $7D31
    ret                                           ; $7D34



; ================================================================================================================
; Ball_AddPoint
; BALL (mode $20): Sound $23 and +1 on the BCD score (saturating at 9999).
; -- cross-references, generated from the code --
; Called by: Ball_Collide
; Calls: Bcd_AddSaturate
; Takes the address of: wBallScoreBcd
; ================================================================================================================
; C: sound $23 and +1 on the BCD score (saturating at 9999)
Ball_AddPoint::
    play_sfx1 SFX1_BALL_POINT                     ; $7D35
    ld a, $01                                     ; $7D3C
    ld hl, wBallScoreBcd                          ; $7D3E
    ld b, $02                                     ; $7D41
    call Bcd_AddSaturate                          ; $7D43


; ================================================================================================================
; Ball_DrawScore
; BALL: the score.
; -- cross-references, generated from the code --
; Called by: Mode20_State03_GameStart, Mode20_State06_GameOver
; Calls: Vram_WriteByteSafe
; Takes the address of: wBallScoreBcd
; ================================================================================================================
; C
Ball_DrawScore::
    ; Two BCD bytes, high first, as four 8 x 16 digits at $9830 (tiles $80 + digit above, $90 + digit below).
    ld de, wBallScoreBcd + $1                     ; $7D46
    ld hl, $9830                                  ; $7D49
    ld bc, $020a                                  ; $7D4C
    jr jr_005_7d6f                                ; $7D4F

jr_005_7d51:
    ld a, [de]                                    ; $7D51

    ; Leading zeros drawn as blank (C = $0A) until the first non-zero digit; the last digit always shows.
    swap a                                        ; $7D52
    and $0f                                       ; $7D54
    jr nz, jr_005_7d5b                            ; $7D56

    ld a, c                                       ; $7D58
    jr jr_005_7d5d                                ; $7D59

jr_005_7d5b:
    ld c, $00                                     ; $7D5B

jr_005_7d5d:
    add $80                                       ; $7D5D
    call Vram_WriteByteSafe                       ; $7D5F
    res 5, l                                      ; $7D62
    set 6, l                                      ; $7D64
    add $10                                       ; $7D66
    call Vram_WriteByteSafe                       ; $7D68
    set 5, l                                      ; $7D6B
    res 6, l                                      ; $7D6D

jr_005_7d6f:
    inc hl                                        ; $7D6F
    ld a, b                                       ; $7D70
    cp $01                                        ; $7D71
    jr nz, jr_005_7d77                            ; $7D73

    ld c, $00                                     ; $7D75

jr_005_7d77:
    ld a, [de]                                    ; $7D77
    and $0f                                       ; $7D78
    jr nz, jr_005_7d7f                            ; $7D7A

    ld a, c                                       ; $7D7C
    jr jr_005_7d81                                ; $7D7D

jr_005_7d7f:
    ld c, $00                                     ; $7D7F

jr_005_7d81:
    add $80                                       ; $7D81
    call Vram_WriteByteSafe                       ; $7D83
    res 5, l                                      ; $7D86
    set 6, l                                      ; $7D88
    add $10                                       ; $7D8A
    call Vram_WriteByteSafe                       ; $7D8C
    set 5, l                                      ; $7D8F
    res 6, l                                      ; $7D91
    inc hl                                        ; $7D93
    dec de                                        ; $7D94
    dec b                                         ; $7D95
    jr nz, jr_005_7d51                            ; $7D96

    ret                                           ; $7D98



; ================================================================================================================
; Ball_DrawHud
; BALL: the HUD sprites.
; -- cross-references, generated from the code --
; Called by: Mode20_State02_GameSetup, Mode20_State03_GameStart, Mode20_State04_Play, Mode20_State05_PlayDemo,
;     Mode20_State06_GameOver, Mode20_State07_Pause, Mode20_State08_Leave
; Calls: Oam_AddMeta_B01_5D2B
; ================================================================================================================
; C: L3 pass: executed in BGB in 4 replay(s) of the organic corpus, modes 20 (roms/jp_rev_a/experiments/l3_names/)
Ball_DrawHud::
    ld bc, $8808                                  ; $7D99
    ld a, $b8                                     ; $7D9C
    call Oam_AddMeta_B01_5D2B                     ; $7D9E
    ret                                           ; $7DA1



; ================================================================================================================
; Ball_FlipPalettes
; BALL (mode $20): Game-over blink.
; -- cross-references, generated from the code --
; Called by: Mode20_State06_GameOver
; Reads: hBgpShadow, hObp0Shadow, hObp1Shadow
; Writes: hBgpShadow, hObp0Shadow, hObp1Shadow
; ================================================================================================================
; C: game-over blink. L3 pass: executed in BGB in 2 replay(s) of the organic corpus, modes 20
; (roms/jp_rev_a/experiments/l3_names/)
Ball_FlipPalettes::
    push af                                       ; $7DA2
    ldh a, [hBgpShadow]                           ; $7DA3
    cpl                                           ; $7DA5
    ldh [hBgpShadow], a                           ; $7DA6
    ldh a, [hObp0Shadow]                          ; $7DA8
    cpl                                           ; $7DAA
    ldh [hObp0Shadow], a                          ; $7DAB
    ldh a, [hObp1Shadow]                          ; $7DAD
    cpl                                           ; $7DAF
    ldh [hObp1Shadow], a                          ; $7DB0
    pop af                                        ; $7DB2
    ret                                           ; $7DB3



; ================================================================================================================
; Ball_DemoInput
; The demo's autopilot (every other frame, keys replaced): for the ball that moves next, when it is one step from
; a hand (step 1 going down, or one before its far end going up), the key that brings the juggler to the right
; place; already there, it waits a frame (`Ball_DemoInput_SetHoldoff`).
; -- cross-references, generated from the code --
; Called by: Mode20_State05_PlayDemo
; Reads: hFrameCounter, wBallDir, wBallNextIndex, wBallPlayerPos, wBallPos, wDemoInputHoldoff
; Writes: hKeysNew, wDemoInputHoldoff
; ================================================================================================================
; C: autopilot
Ball_DemoInput::
    ; No real key; one frame of wait after a refused move; then only every other frame.
    xor a                                         ; $7DB4
    ldh [hKeysNew], a                             ; $7DB5
    ld a, [wDemoInputHoldoff]                     ; $7DB7
    and a                                         ; $7DBA
    jr z, jr_005_7dc2                             ; $7DBB

    dec a                                         ; $7DBD
    ld [wDemoInputHoldoff], a                     ; $7DBE
    ret                                           ; $7DC1


jr_005_7dc2:
    ldh a, [hFrameCounter]                        ; $7DC2
    and $01                                       ; $7DC4
    ret nz                                        ; $7DC6

    ld a, [wBallNextIndex]                        ; $7DC7
    and a                                         ; $7DCA
    jr z, jr_005_7dd2                             ; $7DCB

    dec a                                         ; $7DCD
    jr z, jr_005_7e00                             ; $7DCE

    jr jr_005_7e3e                                ; $7DD0

    ; Ball 0 next: one step from a hand (step 1 going down, step 6 going up), move to the hand's place.
jr_005_7dd2:
    ld a, [wBallPos]                              ; $7DD2
    cp $01                                        ; $7DD5
    jr nz, jr_005_7dec                            ; $7DD7

    ld a, [wBallDir]                              ; $7DD9
    cp $ff                                        ; $7DDC
    ret nz                                        ; $7DDE

    ld a, [wBallPlayerPos]                        ; $7DDF
    cp $02                                        ; $7DE2
    jp z, Ball_DemoInput_SetHoldoff               ; $7DE4

    ld a, PADF_RIGHT                              ; $7DE7
    ldh [hKeysNew], a                             ; $7DE9
    ret                                           ; $7DEB


jr_005_7dec:
    cp $06                                        ; $7DEC
    ret nz                                        ; $7DEE

    ld a, [wBallDir]                              ; $7DEF
    cp $01                                        ; $7DF2
    ret nz                                        ; $7DF4

    ld a, [wBallPlayerPos]                        ; $7DF5
    and a                                         ; $7DF8
    jr z, Ball_DemoInput_SetHoldoff               ; $7DF9

    ld a, PADF_LEFT                               ; $7DFB
    ldh [hKeysNew], a                             ; $7DFD
    ret                                           ; $7DFF


    ; Ball 1 next: steps 1 and 8.
jr_005_7e00:
    ld a, [wBallPos + $1]                         ; $7E00
    cp $01                                        ; $7E03
    jr nz, jr_005_7e21                            ; $7E05

    ld a, [wBallDir + $1]                         ; $7E07
    cp $ff                                        ; $7E0A
    ret nz                                        ; $7E0C

    ld a, [wBallPlayerPos]                        ; $7E0D
    and a                                         ; $7E10
    jr nz, jr_005_7e18                            ; $7E11

    ld a, PADF_RIGHT                              ; $7E13
    ldh [hKeysNew], a                             ; $7E15
    ret                                           ; $7E17


jr_005_7e18:
    cp $02                                        ; $7E18
    jr nz, Ball_DemoInput_SetHoldoff              ; $7E1A

    ld a, PADF_LEFT                               ; $7E1C
    ldh [hKeysNew], a                             ; $7E1E
    ret                                           ; $7E20


jr_005_7e21:
    cp $08                                        ; $7E21
    ret nz                                        ; $7E23

    ld a, [wBallDir + $1]                         ; $7E24
    cp $01                                        ; $7E27
    ret nz                                        ; $7E29

    ld a, [wBallPlayerPos]                        ; $7E2A
    and a                                         ; $7E2D
    jr nz, jr_005_7e35                            ; $7E2E

    ld a, PADF_RIGHT                              ; $7E30
    ldh [hKeysNew], a                             ; $7E32
    ret                                           ; $7E34


jr_005_7e35:
    cp $02                                        ; $7E35
    jr nz, Ball_DemoInput_SetHoldoff              ; $7E37

    ld a, PADF_LEFT                               ; $7E39
    ldh [hKeysNew], a                             ; $7E3B
    ret                                           ; $7E3D


    ; Ball 2 next: steps 1 and 10.
jr_005_7e3e:
    ld a, [wBallPos + $2]                         ; $7E3E
    cp $01                                        ; $7E41
    jr nz, jr_005_7e56                            ; $7E43

    ld a, [wBallDir + $2]                         ; $7E45
    cp $ff                                        ; $7E48
    ret nz                                        ; $7E4A

    ld a, [wBallPlayerPos]                        ; $7E4B
    and a                                         ; $7E4E
    jr z, Ball_DemoInput_SetHoldoff               ; $7E4F

    ld a, PADF_LEFT                               ; $7E51
    ldh [hKeysNew], a                             ; $7E53
    ret                                           ; $7E55


jr_005_7e56:
    cp $0a                                        ; $7E56
    ret nz                                        ; $7E58

    ld a, [wBallDir + $2]                         ; $7E59
    cp $01                                        ; $7E5C
    ret nz                                        ; $7E5E

    ld a, [wBallPlayerPos]                        ; $7E5F
    cp $02                                        ; $7E62
    jr z, Ball_DemoInput_SetHoldoff               ; $7E64

    ld a, PADF_RIGHT                              ; $7E66
    ldh [hKeysNew], a                             ; $7E68
    ret                                           ; $7E6A



; ================================================================================================================
; Ball_DemoInput_SetHoldoff
; BALL (mode $20): Sets wDemoInputHoldoff ($D9EA) = 1 and returns: the autopilot waits one more frame; shared by
; the cases where $D9D7 (ball player position) fits no move.
; -- cross-references, generated from the code --
; Jumped to from: Ball_DemoInput
; Writes: wDemoInputHoldoff
; ================================================================================================================
; C: sets wDemoInputHoldoff ($D9EA) = 1 and returns: the autopilot waits one more frame; shared by the cases where
; $D9D7 (ball player position) fits no move (branch target; code read)
Ball_DemoInput_SetHoldoff::
    ld a, $01                                     ; $7E6B
    ld [wDemoInputHoldoff], a                     ; $7E6D
    ret                                           ; $7E70



; ================================================================================================================
; Ball_StoreBest
; BALL (mode $20): Best score compare and far store.
; -- cross-references, generated from the code --
; Called by: Ball_StepObjects
; Calls: Counters_Store_Far
; Writes: hFarcallAArg
; Takes the address of: wBallScoreBcd, wBestBall
; ================================================================================================================
; C: best score compare and far store
Ball_StoreBest::
    ; Compared from the high byte down; lower or equal: done.
    ld de, wBallScoreBcd + $1                     ; $7E71
    ld hl, wBestBall + $1                         ; $7E74
    ld b, $02                                     ; $7E77

jr_005_7e79:
    ld a, [de]                                    ; $7E79
    cp [hl]                                       ; $7E7A
    ret c                                         ; $7E7B

    jr nz, jr_005_7e84                            ; $7E7C

    dec de                                        ; $7E7E
    dec hl                                        ; $7E7F
    dec b                                         ; $7E80
    jr nz, jr_005_7e79                            ; $7E81

    ret                                           ; $7E83


    ; Higher: the new best, saved with the counters.
jr_005_7e84:
    ld de, wBallScoreBcd                          ; $7E84
    ld hl, wBestBall                              ; $7E87
    ld b, $02                                     ; $7E8A

jr_005_7e8c:
    ld a, [de]                                    ; $7E8C
    ld [hl+], a                                   ; $7E8D
    inc de                                        ; $7E8E
    dec b                                         ; $7E8F
    jr nz, jr_005_7e8c                            ; $7E90

    ldh [hFarcallAArg], a                         ; $7E92
    farcall Counters_Store_Far                    ; $7E94
    ret                                           ; $7E9C



; ================================================================================================================
; Ball_LoadCharacterGfx
; BALL: loads the character's graphics (a photo through the far helper).
; -- cross-references, generated from the code --
; Called by: Mode20_State02_GameSetup
; Calls: Ball_PickGfxBank, Mem_CopyFromBank, StockFace_GetGfxPart_Far
; Reads: wPickGfxToggle
; Writes: hFarcallAArg, wPickGfxToggle
; ================================================================================================================
; C: C: the routine is executed in this build's coverage run and at most a quarter of its Japanese instructions are
; unpaired
Ball_LoadCharacterGfx::
    ; The other of two sets each time.
    ld a, [wPickGfxToggle]                        ; $7E9D
    inc a                                         ; $7EA0
    and $01                                       ; $7EA1
    ld [wPickGfxToggle], a                        ; $7EA3

    ; Three pictures of the performer, $380 bytes each, taken from a table of far addresses.
    call Ball_PickGfxBank                         ; $7EA6
    push af                                       ; $7EA9
    ld c, $00                                     ; $7EAA
    ldh [hFarcallAArg], a                         ; $7EAC
    farcall StockFace_GetGfxPart_Far              ; $7EAE
    ld de, $8d80                                  ; $7EB6
    ld bc, $0380                                  ; $7EB9
    call Mem_CopyFromBank                         ; $7EBC
    pop af                                        ; $7EBF
    push af                                       ; $7EC0
    ld c, $01                                     ; $7EC1
    ldh [hFarcallAArg], a                         ; $7EC3
    farcall StockFace_GetGfxPart_Far              ; $7EC5
    ld de, $9100                                  ; $7ECD
    ld bc, $0380                                  ; $7ED0
    call Mem_CopyFromBank                         ; $7ED3
    pop af                                        ; $7ED6
    ld c, $02                                     ; $7ED7
    ldh [hFarcallAArg], a                         ; $7ED9
    farcall StockFace_GetGfxPart_Far              ; $7EDB
    ld de, $9480                                  ; $7EE3
    ld bc, $0380                                  ; $7EE6
    call Mem_CopyFromBank                         ; $7EE9
    ret                                           ; $7EEC



; ================================================================================================================
; Ball_LoadGfx8D80
; BALL: graphics to $8D80.
; -- cross-references, generated from the code --
; Called by: Mode20_State03_GameStart, Mode20_State06_GameOver
; Calls: Ball_PickGfxBank, StockFace_GetGfxPart_Far, Vram_CopyFromBank_4
; Writes: hFarcallAArg
; ================================================================================================================
; C: C: the routine is executed in this build's coverage run and at most a quarter of its Japanese instructions are
; unpaired
Ball_LoadGfx8D80::
    call Ball_PickGfxBank                         ; $7EED
    ldh [hFarcallAArg], a                         ; $7EF0
    farcall StockFace_GetGfxPart_Far              ; $7EF2
    ld de, $8d80                                  ; $7EFA
    ld bc, $0380                                  ; $7EFD
    call Vram_CopyFromBank_4                      ; $7F00
    ret                                           ; $7F03



; ================================================================================================================
; Unused_Ball_LoadGfx9100
; Never run (no caller): BALL graphics to $9100, a sibling of `Ball_LoadGfx8D80`.
; -- cross-references, generated from the code --
; Calls: Ball_PickGfxBank, StockFace_GetGfxPart_Far, Vram_CopyFromBank_4
; Writes: hFarcallAArg
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: UNREFERENCED; L3 unref: no routine of this build names it; evidence I: the Japanese label Unused_Ball_LoadGfx9100
; (05:7F1C) is I; non-use cannot be proven, so the tag stays I
Unused_Ball_LoadGfx9100::
    call Ball_PickGfxBank                         ; $7F04
    ldh [hFarcallAArg], a                         ; $7F07
    farcall StockFace_GetGfxPart_Far              ; $7F09
    ld de, $9100                                  ; $7F11
    ld bc, $0380                                  ; $7F14
    call Vram_CopyFromBank_4                      ; $7F17
    ret                                           ; $7F1A



; ================================================================================================================
; Unused_Ball_LoadGfx9480
; Never run (no caller): BALL graphics to $9480, a sibling of `Ball_LoadGfx8D80`.
; -- cross-references, generated from the code --
; Calls: Ball_PickGfxBank, StockFace_GetGfxPart_Far, Vram_CopyFromBank_4
; Writes: hFarcallAArg
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: UNREFERENCED; L3 unref: no routine of this build names it; evidence I: the Japanese label Unused_Ball_LoadGfx9480
; (05:7F33) is I; non-use cannot be proven, so the tag stays I
Unused_Ball_LoadGfx9480::
    call Ball_PickGfxBank                         ; $7F1B
    ldh [hFarcallAArg], a                         ; $7F1E
    farcall StockFace_GetGfxPart_Far              ; $7F20
    ld de, $9480                                  ; $7F28
    ld bc, $0380                                  ; $7F2B
    call Vram_CopyFromBank_4                      ; $7F2E
    ret                                           ; $7F31



; ================================================================================================================
; Ball_PickGfxBank
; BALL: the bank of the character's graphics.
; -- cross-references, generated from the code --
; Called by: Ball_LoadCharacterGfx, Ball_LoadGfx8D80, Unused_Ball_LoadGfx9100, Unused_Ball_LoadGfx9480
; Reads: wPickCharacter, wPickGfxToggle
; Takes the address of: wGamefacePresent
; ================================================================================================================
; C
Ball_PickGfxBank::
    ; Choice 2 is the Game Face;
    push bc                                       ; $7F32
    ld a, [wPickCharacter]                        ; $7F33
    cp $02                                        ; $7F36
    jr nz, jr_005_7f44                            ; $7F38

    ld hl, wGamefacePresent                       ; $7F3A
    bit 0, [hl]                                   ; $7F3D
    jr nz, jr_005_7f44                            ; $7F3F

    ; without one, the choice alternates between the two others.
    ld a, [wPickGfxToggle]                        ; $7F41

    ; The set number.
jr_005_7f44:
    ld c, a                                       ; $7F44
    ld b, $00                                     ; $7F45
    ld hl, Ball_PickGfxBank_Tbl7F4E               ; $7F47
    add hl, bc                                    ; $7F4A
    ld a, [hl]                                    ; $7F4B
    pop bc                                        ; $7F4C
    ret                                           ; $7F4D



; ================================================================================================================
; Ball_PickGfxBank_Tbl7F4E
; 3 bytes, $00 $07 $08: the value `Ball_PickGfxBank` returns for index 0, 1 or 2 (the index is `wPickCharacter`,
; or `wPickGfxToggle` for character 2 when no Game Face is stored).
; -- cross-references, generated from the code --
; Address taken by: Ball_PickGfxBank
; ================================================================================================================
; C: auto: 3 bytes, bytes; referenced by Ball_PickGfxBank. L3 pass: read in BGB in 4 replay(s) of the organic corpus,
; modes 20 (roms/jp_rev_a/experiments/l3_names/); L3 owner: named after its reader Ball_PickGfxBank, which reads it
; here
Ball_PickGfxBank_Tbl7F4E::
    db $00

    db $07, $08, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00

    ; padding
    ds $a1, $00
