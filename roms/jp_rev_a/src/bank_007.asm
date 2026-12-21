; Pocket Camera (Japan) (Rev A), bank $07. Written by tools/make_source.py from roms/jp_rev_a/pocketcamera_jp.sym and the tables of
; roms/jp_rev_a/disasm/ (mgbdis + tools/sym_fix.py). The comment of a label is its tag (C / I / ?) and note; `; $XXXX` is the ROM address.


SECTION "ROM Bank $007", ROMX[$4000], BANK[$7]


; ================================================================================================================
; Mode0E_LinkTransfer
; Mode $0E, the photo exchange by link cable (docs §14): SEND / RECEIVE, the handshake, the photo pick (local or
; by browsing the peer's thumbnails), the confirmation dialogs, the transfer screens with their bars and lamps,
; the result. Dispatches on `wState`.
; -- cross-references, generated from the code --
; Reads: wState
; Listed in: Mode_Table
; ================================================================================================================
; C: mode 0E: link-cable exchange (SEND / RECEIVE)
Mode0E_LinkTransfer::
    ld a, [wState]                                ; $4000
    rst Rst18_JumpTable                           ; $4003


; ================================================================================================================
; Mode0E_StateTable
; -- cross-references, generated from the code --
; Data: 42 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: 21 states
Mode0E_StateTable::
    dw Mode0E_State00_Init
    dw Mode0E_State01_Handshake
    dw Mode0E_State02_MessageStrip
    dw Mode0E_State03_PickPhoto
    dw Mode0E_State04_PickDone
    dw Mode0E_State05_InitiatorConfirmSend
    dw Mode0E_State06_ExchangeSetup
    dw Mode0E_State07_ExchangeBarsA
    dw Mode0E_State08_ExchangeWaitA
    dw Mode0E_State09_ExchangeDoneA
    dw Mode0E_State0A_ExchangeSetupB
    dw Mode0E_State0B_ExchangeBarsB
    dw Mode0E_State0C_ExchangeWaitB
    dw Mode0E_State0D_PickSecond
    dw Mode0E_State0E_ResponderConfirmSend
    dw Mode0E_State0F_Ready
    dw Mode0E_State10_ExchangeWaitC
    dw Mode0E_State11_ExchangeDoneB
    dw Mode0E_State12_ResultPrepare
    dw Mode0E_State13_ResultScreen
    dw Mode0E_State14_Abort


; ================================================================================================================
; Mode0E_State00_Init
; Exchange state 0 (also the return point after each transfer): loads the SEND / RECEIVE screen (tiles of bank
; $19, map of bank $23), the animators set for the side chosen last time (`wSavedDc52`: 0 SEND, 1 RECEIVE), the
; link handler of the serial interrupt (`hSerialHandlerIndex` 1), the link set-up still to do, LCD on, fade in.
; -- cross-references, generated from the code --
; Calls: Lcd_On, Link_DrawAnimators, Mem_CopyFromBank, Oam_ClearShadow, Pal_AllWhite, Pal_FadeIn,
;     Vram_CopyFromBank
; Reads: wSavedDc52
; Writes: hLcdcShadow, hScxShadow, hScyShadow, hSerialHandlerIndex, wLinkAnim2Frame, wLinkAnim3Frame,
;     wLinkAnimIdxA, wLinkAnimTickA (+ 3 more)
; Listed in: Mode0E_StateTable
; ================================================================================================================
; C
Mode0E_State00_Init::
    ; The screen's registers and the four animators' first frames.
    ld a, LCDCF_WIN9C00 | LCDCF_OBJON | LCDCF_BGON ; $402E
    ldh [hLcdcShadow], a                          ; $4030
    ld a, DMGPAL_0123_NORMAL                      ; $4032
    ld [wPaletteTarget], a                        ; $4034
    ld [wPaletteTarget + $1], a                   ; $4037
    ld a, $d2                                     ; $403A
    ld [wPaletteTarget + $2], a                   ; $403C
    xor a                                         ; $403F
    ldh [hScxShadow], a                           ; $4040
    ldh [hScyShadow], a                           ; $4042
    ld [wLinkAnimTickA], a                        ; $4044
    ld [wLinkAnimTickA + $1], a                   ; $4047
    ld [wLinkAnimTickB], a                        ; $404A
    ld [wLinkAnimTickB + $1], a                   ; $404D
    ld [wLinkAnimIdxA], a                         ; $4050
    ld a, $03                                     ; $4053
    ld [wLinkAnimIdxA + $1], a                    ; $4055
    ld a, $0a                                     ; $4058
    ld [wLinkAnim2Frame], a                       ; $405A
    ld a, $0c                                     ; $405D
    ld [wLinkAnim3Frame], a                       ; $405F

    ; The tiles of bank $19 and the map.
    farcopy Mem_CopyFromBank, Gfx_19_4000_Mode0E_State00_Init, $9000, $0800 ; $4062
    farcopy Mem_CopyFromBank, Gfx_19_4800_Mode0E_State00_Init, $8800, $0800 ; $4070
    farcopy Mem_CopyFromBank, Gfx_19_5000_Mode0E_State00_Init, $8000, $0800 ; $407E
    farcopy Mem_CopyFromBank, Map_23_7780_Mode0E_State00_Init, $9800, $0240 ; $408C
    call Oam_ClearShadow                          ; $409A
    call Pal_AllWhite                             ; $409D

    ; The link's serial handler, the link set-up still to do, LCD on.
    ld a, $01                                     ; $40A0
    ldh [hSerialHandlerIndex], a                  ; $40A2
    xor a                                         ; $40A4
    ld [wLinkSetupDone], a                        ; $40A5
    call Lcd_On                                   ; $40A8

    ; The side chosen last time: SEND or RECEIVE, its animators and map rows.
    ld a, [wSavedDc52]                            ; $40AB
    and a                                         ; $40AE
    jr nz, jr_007_40cb                            ; $40AF

    ld a, $0a                                     ; $40B1
    ld [wLinkAnim2Frame], a                       ; $40B3
    ld a, $10                                     ; $40B6
    ld [wLinkAnim3Frame], a                       ; $40B8
    farcopy Vram_CopyFromBank, Map_23_77A0_Mode0E_State00_Init, $9820, $00a0 ; $40BB
    jr jr_007_40e3                                ; $40C9

jr_007_40cb:
    ld a, $0e                                     ; $40CB
    ld [wLinkAnim2Frame], a                       ; $40CD
    ld a, $0c                                     ; $40D0
    ld [wLinkAnim3Frame], a                       ; $40D2
    farcopy Vram_CopyFromBank, Map_23_79C0_Mode0E_State00_Init, $9820, $00a0 ; $40D5

jr_007_40e3:
    call Link_DrawAnimators                       ; $40E3
    call Pal_FadeIn                               ; $40E6
    next_state                                    ; $40E9
    ret                                           ; $40ED



; ================================================================================================================
; Mode0E_LeaveToLinkMenu
; Leaves mode $0E: one frame at a time until `Link_Stop` succeeds (no exchange under way), not connected, back to
; the LINK menu (mode $06, state 0).
; -- cross-references, generated from the code --
; Jumped to from: Mode0E_State04_PickDone, Mode0E_State0B_ExchangeBarsB, Mode0E_State14_Abort
; Calls: Delay_Frames_Busy, Link_Stop
; Writes: wLnkConnected, wMode
; ================================================================================================================
; C: shared abort / leave tail of mode $0E: waits one frame, Link_Stop until done, clears $DC44, mode $06 state 0
; (link menu); jumped to by states 03, 0C-0D and 14 (branch target; code read)
Mode0E_LeaveToLinkMenu::
    ld bc, $0001                                  ; $40EE
    call Delay_Frames_Busy                        ; $40F1
    call Link_Stop                                ; $40F4
    jr nz, Mode0E_LeaveToLinkMenu                 ; $40F7

    xor a                                         ; $40F9
    ld [wLnkConnected], a                         ; $40FA
    ld a, MODE_LINK_MENU                          ; $40FD
    ld [wMode], a                                 ; $40FF
    set_state STATE_06_INIT                       ; $4102
    ret                                           ; $4107



; ================================================================================================================
; Mode0E_State01_Handshake
; Exchange state 1, each frame: Left / Right choose SEND or RECEIVE; on the first frame `Link_Init` (interrupts
; off meanwhile) and the own photo count and album-full flag (30 photos) for the info byte. Connected: the roles
; are known (`Link_Irq_InfoStage`), a short lamp animation (40 frames), then state 2 on the initiator, state $0A
; on the responder. Not connected: A sends HELLO (bit 7 of the info byte = RECEIVE chosen); B leaves to the LINK
; menu (when no exchange is under way); a refusal (`wLnkAbortReason`) goes to the result screen with its message.
; -- cross-references, generated from the code --
; Calls: Link_ChooseSendReceive, Link_DrawAnimators, Link_DrawPressAText, Link_Init, Link_SendHello29, Link_Stop,
;     Link_UpdateInfoByte
; Reads: hKeysNew, wLinkSetupDone, wLnkAbortReason, wPhotoCount, wSavedDc52
; Writes: wLinkSetupDone, wLnkAlbumFull, wLnkConnected, wLnkOwnCount, wMode, wResultMsgId
; Takes the address of: wLnkOwnCount
; Listed in: Mode0E_StateTable
; ================================================================================================================
; C: Left / Right choice; hello; role negotiation
Mode0E_State01_Handshake::
    call Link_ChooseSendReceive                   ; $4108
    call Link_DrawAnimators                       ; $410B

    ; First frame: start listening, own count and album-full flag.
    ld a, [wLinkSetupDone]                        ; $410E
    and a                                         ; $4111
    jr nz, jr_007_4130                            ; $4112

    inc a                                         ; $4114
    ld [wLinkSetupDone], a                        ; $4115
    di                                            ; $4118
    call Link_Init                                ; $4119
    ld a, [wPhotoCount]                           ; $411C
    cp $1e                                        ; $411F
    ccf                                           ; $4121
    rl a                                          ; $4122
    and $01                                       ; $4124
    ld [wLnkAlbumFull], a                         ; $4126
    ld a, [wPhotoCount]                           ; $4129
    ld [wLnkOwnCount], a                          ; $412C
    ei                                            ; $412F

jr_007_4130:
    call Link_UpdateInfoByte                      ; $4130
    jr nz, jr_007_418a                            ; $4133

    call Link_DrawPressAText                      ; $4135

    ; A: HELLO, as the initiator; bit 7 of the info byte says RECEIVE.
    ldh a, [hKeysNew]                             ; $4138
    cp PADF_A                                     ; $413A
    jr nz, jr_007_4151                            ; $413C

    ld a, [wSavedDc52]                            ; $413E
    and a                                         ; $4141
    jr z, jr_007_4146                             ; $4142

    ld a, $80                                     ; $4144

jr_007_4146:
    ld hl, wLnkOwnCount                           ; $4146
    res 7, [hl]                                   ; $4149
    or [hl]                                       ; $414B
    ld [hl], a                                    ; $414C
    call Link_SendHello29                         ; $414D
    ret                                           ; $4150


jr_007_4151:
    cp PADF_B                                     ; $4151
    jr nz, jr_007_416f                            ; $4153

    call Link_Stop                                ; $4155
    jr nz, jr_007_416f                            ; $4158

    screen_off                                    ; $415A
    xor a                                         ; $4160
    ld [wLnkConnected], a                         ; $4161
    ld a, MODE_LINK_MENU                          ; $4164
    ld [wMode], a                                 ; $4166
    set_state STATE_06_INIT                       ; $4169
    ret                                           ; $416E


    ; A refusal after INFO: its message, the result screen.
jr_007_416f:
    ld a, [wLnkAbortReason]                       ; $416F
    and a                                         ; $4172
    ret z                                         ; $4173

    dec a                                         ; $4174
    ld c, a                                       ; $4175
    ld b, $00                                     ; $4176
    ld hl, Mode0E_AbortReasonMsgTbl               ; $4178
    add hl, bc                                    ; $417B
    ld a, [hl]                                    ; $417C
    ld [wResultMsgId], a                          ; $417D
    set_state STATE_0E_RESULT_PREPARE             ; $4180
    ret                                           ; $4185



; ================================================================================================================
; Mode0E_AbortReasonMsgTbl
; `wLnkAbortReason` 1-4 -> message of the result screen: $09, $09 (this album full; the peer's album full), $0A
; (the peer has no photo), $0B (this album empty) (docs §14.3). The code of `Mode0E_State01_Handshake` goes on
; after it.
; -- cross-references, generated from the code --
; Calls: Link_AnimateLamps, Link_AnimateStep3, Link_DrawAnimators, Oam_HideUnused
; Reads: wLnkInitiator, wLnkRoleRx
; Writes: wSavedDc52
; Address taken by: Mode0E_State01_Handshake
; ================================================================================================================
; C: 4 bytes: wLnkAbortReason 1-4 -> message id wResultMsgId of the result / error screen = $09, $09, $0A, $0B (album
; full; peer album full; peer has no photo; own album empty), then state $12; Mode0E_State01_Handshake (07:4178),
; README 14 (read)
Mode0E_AbortReasonMsgTbl::
    db $09, $09, $0a, $0b

    ; The role that the other camera sent back.
jr_007_418a:
    ld a, [wLnkRoleRx]                            ; $418A
    ld [wSavedDc52], a                            ; $418D
    play_sfx1 SFX1_CHOOSE                         ; $4190

    ; One frame with the chosen side lit.
    call Link_AnimateLamps                        ; $4197
    call Oam_HideUnused                           ; $419A
    rst Rst08_WaitVBlank                          ; $419D

    ; 40 frames of the "go" animation.
    ld b, $28                                     ; $419E

jr_007_41a0:
    push bc                                       ; $41A0
    call Link_DrawAnimators                       ; $41A1
    call Link_AnimateStep3                        ; $41A4
    call Oam_HideUnused                           ; $41A7
    rst Rst08_WaitVBlank                          ; $41AA
    pop bc                                        ; $41AB
    dec b                                         ; $41AC
    jr nz, jr_007_41a0                            ; $41AD

    ; The initiator picks a photo first; the responder waits for a command.
    screen_off                                    ; $41AF
    ld a, [wLnkInitiator]                         ; $41B5
    cp $01                                        ; $41B8
    jr nz, jr_007_41c2                            ; $41BA

    set_state STATE_0E_MESSAGE_STRIP              ; $41BC
    ret                                           ; $41C1


jr_007_41c2:
    set_state STATE_0E_EXCHANGE_SETUP_B           ; $41C2
    ret                                           ; $41C7



; ================================================================================================================
; Unused_Mode0E_GotoState12
; Never run (no caller in the code; kept as code, tagged unused): UNREFERENCED: state := $12. (I)
; -- cross-references, generated from the code --
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: UNREFERENCED: state := $12
Unused_Mode0E_GotoState12::
    set_state STATE_0E_RESULT_PREPARE             ; $41C8
    ret                                           ; $41CD



; ================================================================================================================
; Link_AnimateLamps
; Connected: sets the animators of the chosen side to their "go" frames ($08 / $15 for SEND, $06 / $12 for
; RECEIVE).
; -- cross-references, generated from the code --
; Called by: Mode0E_AbortReasonMsgTbl
; Reads: wSavedDc52
; Writes: wLinkAnim2Frame, wLinkAnim3Frame, wLinkAnimIdxA, wLinkAnimTickA, wLinkAnimTickB
; ================================================================================================================
; C: L3 pass: executed in BGB in the scenarios link_exchange 0E:01 (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
Link_AnimateLamps::
    ld a, [wSavedDc52]                            ; $41CE
    and a                                         ; $41D1
    jr nz, jr_007_41e6                            ; $41D2

    ; SEND: the "go" frames of its two pictures, from tick 0.
    ld a, $08                                     ; $41D4
    ld [wLinkAnimIdxA + $1], a                    ; $41D6
    ld a, $15                                     ; $41D9
    ld [wLinkAnim3Frame], a                       ; $41DB
    xor a                                         ; $41DE
    ld [wLinkAnimTickA + $1], a                   ; $41DF
    ld [wLinkAnimTickB + $1], a                   ; $41E2
    ret                                           ; $41E5


    ; RECEIVE: the same for the other side.
jr_007_41e6:
    ld a, $06                                     ; $41E6
    ld [wLinkAnimIdxA], a                         ; $41E8
    ld a, $12                                     ; $41EB
    ld [wLinkAnim2Frame], a                       ; $41ED
    xor a                                         ; $41F0
    ld [wLinkAnimTickA], a                        ; $41F1
    ld [wLinkAnimTickB], a                        ; $41F4
    ret                                           ; $41F7



; ================================================================================================================
; Link_DrawPressAText
; The blinking PRESS A: every 16 frames the map rows $9820-$98BF switch between the PRESS A strip
; (`Map_23_7A60_Link_DrawPressAText`) and the strip of the chosen side.
; -- cross-references, generated from the code --
; Called by: Mode0E_State01_Handshake
; Calls: Vram_CopyFromBank
; Reads: hFrameCounter, wSavedDc52
; ================================================================================================================
; C: blinking text. L3 pass: executed in BGB in 2 replay(s) of the organic corpus, modes 0E
; (roms/jp_rev_a/experiments/l3_names/)
Link_DrawPressAText::
    ldh a, [hFrameCounter]                        ; $41F8
    bit 4, a                                      ; $41FA
    jr nz, jr_007_420d                            ; $41FC

    farcopy Vram_CopyFromBank, Map_23_7A60_Link_DrawPressAText, $9820, $00a0 ; $41FE
    ret                                           ; $420C


jr_007_420d:
    ld a, [wSavedDc52]                            ; $420D
    and a                                         ; $4210
    jr nz, jr_007_4222                            ; $4211

    farcopy Vram_CopyFromBank, Map_23_77A0_Mode0E_State00_Init, $9820, $00a0 ; $4213
    ret                                           ; $4221


jr_007_4222:
    farcopy Vram_CopyFromBank, Map_23_79C0_Mode0E_State00_Init, $9820, $00a0 ; $4222
    ret                                           ; $4230



; ================================================================================================================
; Link_AnimateStep3
; During the lamp animation: the strip of the chosen side, or the PRESS A strip once its animator has reached its
; last frame.
; -- cross-references, generated from the code --
; Called by: Mode0E_AbortReasonMsgTbl
; Calls: Vram_CopyFromBank
; Reads: wLinkAnim2Frame, wLinkAnim3Frame, wSavedDc52
; ================================================================================================================
; C: L3 pass: executed in BGB in the scenarios link_exchange 0E:01 (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
Link_AnimateStep3::
    ld a, [wSavedDc52]                            ; $4231
    and a                                         ; $4234
    jr nz, jr_007_424d                            ; $4235

    ; SEND: its strip, until its last frame.
    ld a, [wLinkAnim3Frame]                       ; $4237
    cp $15                                        ; $423A
    jr z, jr_007_4263                             ; $423C

    farcopy Vram_CopyFromBank, Map_23_77A0_Mode0E_State00_Init, $9820, $00a0 ; $423E
    ret                                           ; $424C


    ; RECEIVE: the same.
jr_007_424d:
    ld a, [wLinkAnim2Frame]                       ; $424D
    cp $12                                        ; $4250
    jr z, jr_007_4263                             ; $4252

    farcopy Vram_CopyFromBank, Map_23_79C0_Mode0E_State00_Init, $9820, $00a0 ; $4254
    ret                                           ; $4262


    ; The last frame: PRESS A.
jr_007_4263:
    farcopy Vram_CopyFromBank, Map_23_7A60_Link_DrawPressAText, $9820, $00a0 ; $4263
    ret                                           ; $4271



; ================================================================================================================
; Link_ChooseSendReceive
; Left: SEND (`wSavedDc52` = 0), Right: RECEIVE (1); on a change, a sound, the animators of the new side and its
; map strip.
; -- cross-references, generated from the code --
; Called by: Mode0E_State01_Handshake
; Calls: Vram_CopyFromBank
; Reads: hKeysNew
; Writes: wLinkAnim2Frame, wLinkAnim3Frame, wLinkAnimTickB
; Takes the address of: wSavedDc52
; ================================================================================================================
; C: Left -> D5F5 = 0; Right -> D5F5 = 1
Link_ChooseSendReceive::
    ; Left or Right.
    ldh a, [hKeysNew]                             ; $4272
    bit PADB_LEFT, a                              ; $4274
    jr z, jr_007_427b                             ; $4276

    xor a                                         ; $4278
    jr jr_007_4280                                ; $4279

jr_007_427b:
    bit 4, a                                      ; $427B
    ret z                                         ; $427D

    ld a, $01                                     ; $427E

    ; No change: nothing to do.
jr_007_4280:
    ld hl, wSavedDc52                             ; $4280
    cp [hl]                                       ; $4283
    ret z                                         ; $4284

    ld [hl], a                                    ; $4285
    play_sfx4 SFX4_LINK_CHOOSE                    ; $4286
    and a                                         ; $428D
    jr nz, jr_007_42b0                            ; $428E

    ; SEND: its picture moves, the other one rests.
    ld a, $0a                                     ; $4290
    ld [wLinkAnim2Frame], a                       ; $4292
    ld a, $10                                     ; $4295
    ld [wLinkAnim3Frame], a                       ; $4297
    xor a                                         ; $429A
    ld [wLinkAnimTickB], a                        ; $429B
    ld [wLinkAnimTickB + $1], a                   ; $429E
    farcopy Vram_CopyFromBank, Map_23_77A0_Mode0E_State00_Init, $9820, $00a0 ; $42A1
    ret                                           ; $42AF


    ; RECEIVE: the reverse.
jr_007_42b0:
    ld a, $0e                                     ; $42B0
    ld [wLinkAnim2Frame], a                       ; $42B2
    ld a, $0c                                     ; $42B5
    ld [wLinkAnim3Frame], a                       ; $42B7
    xor a                                         ; $42BA
    ld [wLinkAnimTickB], a                        ; $42BB
    ld [wLinkAnimTickB + $1], a                   ; $42BE
    farcopy Vram_CopyFromBank, Map_23_79C0_Mode0E_State00_Init, $9820, $00a0 ; $42C1
    ret                                           ; $42CF



; ================================================================================================================
; Link_DrawAnimators
; Draws the four animators of the SEND / RECEIVE screen (two at Y $53 X $33, two at Y $52 X $6D) with
; `Link_DrawAnimatorSlot`, keeping each one's frame and tick.
; -- cross-references, generated from the code --
; Called by: Mode0E_AbortReasonMsgTbl, Mode0E_State00_Init, Mode0E_State01_Handshake
; Calls: Link_DrawAnimatorSlot
; Reads: wLinkAnim2Frame, wLinkAnim3Frame, wLinkAnimIdxA, wLinkAnimTickA, wLinkAnimTickB
; Writes: wLinkAnim2Frame, wLinkAnim3Frame, wLinkAnimIdxA, wLinkAnimTickA, wLinkAnimTickB
; ================================================================================================================
; C: four animator slots
Link_DrawAnimators::
    ld a, [wLinkAnimIdxA]                         ; $42D0
    ld e, a                                       ; $42D3
    ld a, [wLinkAnimTickA]                        ; $42D4
    ld d, a                                       ; $42D7

    ; Animator 1 at (X $33, Y $53), its frame and tick kept.
    ld bc, $3353                                  ; $42D8
    call Link_DrawAnimatorSlot                    ; $42DB
    ld a, e                                       ; $42DE
    ld [wLinkAnimIdxA], a                         ; $42DF
    ld a, d                                       ; $42E2
    ld [wLinkAnimTickA], a                        ; $42E3
    ld a, [wLinkAnimIdxA + $1]                    ; $42E6
    ld e, a                                       ; $42E9
    ld a, [wLinkAnimTickA + $1]                   ; $42EA
    ld d, a                                       ; $42ED

    ; Animator 2 at ($6D, $52).
    ld bc, $6d52                                  ; $42EE
    call Link_DrawAnimatorSlot                    ; $42F1
    ld a, e                                       ; $42F4
    ld [wLinkAnimIdxA + $1], a                    ; $42F5
    ld a, d                                       ; $42F8
    ld [wLinkAnimTickA + $1], a                   ; $42F9

    ; Animators 3 and 4 at the same two places.
    ld a, [wLinkAnim2Frame]                       ; $42FC
    ld e, a                                       ; $42FF
    ld a, [wLinkAnimTickB]                        ; $4300
    ld d, a                                       ; $4303
    ld bc, $3353                                  ; $4304
    call Link_DrawAnimatorSlot                    ; $4307
    ld a, e                                       ; $430A
    ld [wLinkAnim2Frame], a                       ; $430B
    ld a, d                                       ; $430E
    ld [wLinkAnimTickB], a                        ; $430F
    ld a, [wLinkAnim3Frame]                       ; $4312
    ld e, a                                       ; $4315
    ld a, [wLinkAnimTickB + $1]                   ; $4316
    ld d, a                                       ; $4319
    ld bc, $6d52                                  ; $431A
    call Link_DrawAnimatorSlot                    ; $431D
    ld a, e                                       ; $4320
    ld [wLinkAnim3Frame], a                       ; $4321
    ld a, d                                       ; $4324
    ld [wLinkAnimTickB + $1], a                   ; $4325
    ret                                           ; $4328



; ================================================================================================================
; Link_DrawAnimatorSlot
; One animator: E = frame, D = tick. Frame record (3 bytes of `Link_DrawAnimatorSlot_Tbl4354`): up to two sprite
; lists of `OamPtrTbl_B01_5D47` (0 = none) and the frame's duration; then the next record, or after a $FF byte the
; frame it names (a loop).
; -- cross-references, generated from the code --
; Called by: Link_DrawAnimators
; Calls: Oam_AddMeta_B01_5D47
; ================================================================================================================
; C
Link_DrawAnimatorSlot::
    ; Up to two sprite lists for this frame.
    push de                                       ; $4329
    ld a, e                                       ; $432A
    sla a                                         ; $432B
    add e                                         ; $432D
    ld e, a                                       ; $432E
    ld d, $00                                     ; $432F
    ld hl, Link_DrawAnimatorSlot_Tbl4354          ; $4331
    add hl, de                                    ; $4334
    ld a, [hl+]                                   ; $4335
    and a                                         ; $4336
    call nz, Oam_AddMeta_B01_5D47                 ; $4337
    ld a, [hl+]                                   ; $433A
    and a                                         ; $433B
    call nz, Oam_AddMeta_B01_5D47                 ; $433C

    ; Has the frame lasted long enough?
    pop de                                        ; $433F
    ld a, d                                       ; $4340
    cp [hl]                                       ; $4341
    jr c, jr_007_4352                             ; $4342

    ; The next record, or the one named after an $FF.
    inc hl                                        ; $4344
    ld a, [hl+]                                   ; $4345
    cp $ff                                        ; $4346
    jr z, jr_007_434f                             ; $4348

    inc e                                         ; $434A
    ld d, $00                                     ; $434B
    jr jr_007_4352                                ; $434D

jr_007_434f:
    ld e, [hl]                                    ; $434F
    ld d, $00                                     ; $4350

jr_007_4352:
    inc d                                         ; $4352
    ret                                           ; $4353



; ================================================================================================================
; Link_DrawAnimatorSlot_Tbl4354
; -- cross-references, generated from the code --
; Data: 72 bytes
; Shown on: mode $0E state $00 (Link-cable exchange - init), mode $0E state $01 (Link-cable exchange - handshake)
; Address taken by: Link_DrawAnimatorSlot
; ================================================================================================================
; C: auto: 72 bytes, bytes; referenced by Link_DrawAnimatorSlot. L3 pass: read in BGB in 2 replay(s) of the organic
; corpus, modes 0E (roms/jp_rev_a/experiments/l3_names/)
Link_DrawAnimatorSlot_Tbl4354::
    db $c0, $c1, $20, $bf, $c2, $20, $ff, $00, $00, $c6, $c7, $20, $c5, $c8, $20, $ff
    db $03, $00, $c0, $c2, $20, $ff, $06, $00, $c6, $c8, $20, $ff, $08, $00, $bd, $00
    db $20, $ff, $0a, $00, $c3, $00, $20, $ff, $0c, $00, $be, $00, $20, $ff, $0e, $00
    db $c4, $00, $20, $ff, $10, $00, $be, $00, $04, $bd, $00, $04, $ff, $12, $00, $c4
    db $00, $04, $c3, $00, $04, $ff, $15, $00


; ================================================================================================================
; Mode0E_State02_MessageStrip
; Exchange state 2 (initiator): the message strip and icon of the photo picker by role ($0A SEND, $0E RECEIVE;
; icon 4), substate 0, then the picker.
; -- cross-references, generated from the code --
; Reads: wSavedDc52
; Writes: wAbResult, wIconSel, wMsgStripSel, wSubstate
; Listed in: Mode0E_StateTable
; ================================================================================================================
; C: message strip A or B by role
Mode0E_State02_MessageStrip::
    ld a, [wSavedDc52]                            ; $439C
    and a                                         ; $439F
    jr nz, jr_007_43b5                            ; $43A0

    ; SEND.
    ld a, $0a                                     ; $43A2
    ld [wMsgStripSel], a                          ; $43A4
    ld a, $04                                     ; $43A7
    ld [wIconSel], a                              ; $43A9
    xor a                                         ; $43AC
    ld [wSubstate], a                             ; $43AD
    next_state                                    ; $43B0
    ret                                           ; $43B4


    ; RECEIVE.
jr_007_43b5:
    ld a, $0e                                     ; $43B5
    ld [wMsgStripSel], a                          ; $43B7
    ld a, $04                                     ; $43BA
    ld [wIconSel], a                              ; $43BC
    xor a                                         ; $43BF
    ld [wSubstate], a                             ; $43C0
    ld [wAbResult], a                             ; $43C3
    next_state                                    ; $43C6
    ret                                           ; $43CA



; ================================================================================================================
; Mode0E_State03_PickPhoto
; Exchange state 3: the photo picker (`LinkPick_Far`): its own album to send, or the peer's thumbnails to receive
; (docs §14.10).
; -- cross-references, generated from the code --
; Calls: LinkPick_Far
; Writes: hFarcallAArg
; Listed in: Mode0E_StateTable
; ================================================================================================================
; C: far call 07:4C08 (photo choose dialog)
Mode0E_State03_PickPhoto::
    ldh [hFarcallAArg], a                         ; $43CB
    farcall LinkPick_Far                          ; $43CD
    ret                                           ; $43D5



; ================================================================================================================
; Mode0E_State04_PickDone
; Exchange state 4: B in the picker (`wAbResult` 2) leaves; a receiver goes straight to state 6. A sender: the
; link buffer cleared, the picked photo and the sex and blood type (`wLinkPeerGenderBlood`, sent with the photo)
; loaded, the photo shown with the confirmation dialog (tile-data split at line $54, STAT handler 1), fade in.
; -- cross-references, generated from the code --
; Calls: Lcd_On, Mem_CopyFromBank, Mem_Zero, Oam_ClearShadow, Owner_Load_Far, Pal_FadeIn, Photo_LoadImage_Far
; Reads: wAbResult, wOwnerGenderBlood, wPhotoIndex, wSavedDc52
; Writes: hFarcallAArg, hLcdcShadow, hLycShadowSplit1, hSplit1Latch, hStatHandlerIndex, wLinkPeerGenderBlood
; Takes the address of: hStatShadow, wLinkBuffer, wPhotoImage
; Listed in: Mode0E_StateTable
; ================================================================================================================
; C: after the dialog: loads the chosen photo into the link buffer; BGB watchpoint pass: ran only in mode 0E and state
; 04 (2 hits in 2 runs: 0E:04 x2; roms/jp_rev_a/experiments/mode_state_wp/)
Mode0E_State04_PickDone::
    ; B: leave; a receiver: straight to the exchange.
    ld a, [wAbResult]                             ; $43D6
    cp $02                                        ; $43D9
    jp z, Mode0E_LeaveToLinkMenu                  ; $43DB

    ld a, [wSavedDc52]                            ; $43DE
    and a                                         ; $43E1
    jp nz, Mode0E_State06_ExchangeSetup           ; $43E2

    ld a, LCDCF_WIN9C00 | LCDCF_OBJON | LCDCF_BGON ; $43E5
    ldh [hLcdcShadow], a                          ; $43E7

    ; A sender: the link buffer cleared, the photo and the sex and blood type loaded.
    ld hl, wLinkBuffer                            ; $43E9
    ld bc, $1000                                  ; $43EC
    call Mem_Zero                                 ; $43EF
    ld a, [wPhotoIndex]                           ; $43F2
    ldh [hFarcallAArg], a                         ; $43F5
    farcall Photo_LoadImage_Far                   ; $43F7
    ldh [hFarcallAArg], a                         ; $43FF
    farcall Owner_Load_Far                        ; $4401
    ld a, [wOwnerGenderBlood]                     ; $4409
    ld [wLinkPeerGenderBlood], a                  ; $440C
    ld a, $00                                     ; $440F

    ; The photo to VRAM, the dialog's map and tiles.
    ld hl, wPhotoImage                            ; $4411
    ld de, $9000                                  ; $4414
    ld bc, $0800                                  ; $4417
    call Mem_CopyFromBank                         ; $441A
    ld a, $00                                     ; $441D
    ld hl, wPhotoImage + $800                     ; $441F
    ld de, $8800                                  ; $4422
    ld bc, $0100                                  ; $4425
    call Mem_CopyFromBank                         ; $4428
    ld a, $00                                     ; $442B
    ld hl, wPhotoImage + $900                     ; $442D
    ld de, $8000                                  ; $4430
    ld bc, $0500                                  ; $4433
    call Mem_CopyFromBank                         ; $4436
    farcopy Mem_CopyFromBank, Map_27_44B2_Mode17_State08_Split_Build, $9800, $02c0 ; $4439
    farcopy Mem_CopyFromBank, Gfx_17_4950_Shoot_DrawTimerMinutes, $8ff0, $0010 ; $4447
    farcopy Mem_CopyFromBank, Gfx_17_4680_Mode0F_State05_ConfirmInit, $8500, $0080 ; $4455
    farcopy Mem_CopyFromBank, Gfx_18_7BA0_Mode0E_State04_PickDone, $8580, $00a0 ; $4463
    farcopy Mem_CopyFromBank, Gfx_17_4A60_Mode0E_State04_PickDone, $8620, $0020 ; $4471
    farcopy Mem_CopyFromBank, Gfx_17_4B60_Mode0E_State04_PickDone, $8640, $0030 ; $447F
    farcopy Mem_CopyFromBank, Gfx_17_4B90_Mode0E_State04_PickDone, $8720, $0050 ; $448D

    ; The split at line $54, LCD on, fade in.
    ld a, $54                                     ; $449B
    ldh [hLycShadowSplit1], a                     ; $449D
    ldh [hSplit1Latch], a                         ; $449F
    ld hl, hStatShadow                            ; $44A1
    set 6, [hl]                                   ; $44A4
    ld hl, rIE                                    ; $44A6
    set 1, [hl]                                   ; $44A9
    ld a, $01                                     ; $44AB
    ldh [hStatHandlerIndex], a                    ; $44AD
    call Oam_ClearShadow                          ; $44AF
    call Lcd_On                                   ; $44B2
    call Pal_FadeIn                               ; $44B5
    next_state                                    ; $44B8
    ret                                           ; $44BC



; ================================================================================================================
; Mode0E_State05_InitiatorConfirmSend
; Exchange state 5 (initiator that sends): the dialog; A: on to the transfer (state 6); B: back to the picker
; (state 2).
; -- cross-references, generated from the code --
; Calls: Link_DrawAbortJitter
; Reads: hKeysNew
; Listed in: Mode0E_StateTable
; ================================================================================================================
; C: the initiator-sender's confirmation dialog (README 14.3; the counterpart of Mode0E_State0E_ResponderConfirmSend
; on the responder, same dialog sprite Link_DrawAbortJitter): A -> state 06 (exchange set-up, the photo is sent), B ->
; state 02 (choose another photo, code only); was ...
Mode0E_State05_InitiatorConfirmSend::
    call Link_DrawAbortJitter                     ; $44BD
    ldh a, [hKeysNew]                             ; $44C0
    bit PADB_A, a                                 ; $44C2
    jr z, jr_007_44db                             ; $44C4

    ; A: on to the transfer.
    screen_off                                    ; $44C6
    stat_irq_off                                  ; $44CC
    next_state                                    ; $44D6
    ret                                           ; $44DA


jr_007_44db:
    bit 1, a                                      ; $44DB
    ret z                                         ; $44DD

    ; B: another photo.
    screen_off                                    ; $44DE
    stat_irq_off                                  ; $44E4
    set_state STATE_0E_MESSAGE_STRIP              ; $44EE
    ret                                           ; $44F3



; ================================================================================================================
; Mode0E_State06_ExchangeSetup
; Exchange state 6 (initiator): the transfer screen (tiles of bank $15, maps of bank $24, the window below the
; screen), its music, the deadline `wLinkTimeout` = 512 frames; the command for photo `wPhotoIndex`
; (`Link_QueueCommand`). Sender: ready at once, state 8. Receiver: state 7.
; -- cross-references, generated from the code --
; Jumped to from: Mode0E_State04_PickDone
; Calls: Link_QueueCommand, Mem_CopyFromBank, Pal_FadeIn
; Reads: wPhotoIndex, wSavedDc52
; Writes: hLcdcShadow, hWxShadow, hWyShadow, wLinkBarPhase, wLinkBarX, wLinkLampScript, wLinkTimeout, wLnkReadyTx
;     (+ 1 more)
; Listed in: Mode0E_StateTable
; ================================================================================================================
; C: bars and lamps for the exchange (first direction); BGB watchpoint pass: ran only in mode 0E and state 06 (4 hits
; in 2 runs: 0E:06 x4; roms/jp_rev_a/experiments/mode_state_wp/)
Mode0E_State06_ExchangeSetup::
    ; Display; bars and lamps at their start.
    ld a, LCDCF_WIN9C00 | LCDCF_WINON | LCDCF_OBJ16 | LCDCF_OBJON | LCDCF_BGON ; $44F4
    ldh [hLcdcShadow], a                          ; $44F6
    xor a                                         ; $44F8
    ld [wLinkBarX], a                             ; $44F9
    ld [wLinkBarPhase], a                         ; $44FC
    ld [wLinkLampScript], a                       ; $44FF
    ld [wLinkLampScript + $1], a                  ; $4502

    ; The window waits just under the screen.
    ld a, $07                                     ; $4505
    ldh [hWxShadow], a                            ; $4507
    ld a, $90                                     ; $4509
    ldh [hWyShadow], a                            ; $450B

    ; Tiles and maps.
    farcopy Mem_CopyFromBank, Gfx_15_6C00_Mode0E_State06_ExchangeSetup, $9000, $0800 ; $450D
    farcopy Mem_CopyFromBank, Gfx_15_7400_Mode0E_State06_ExchangeSetup, $8800, $0700 ; $451B
    farcopy Mem_CopyFromBank, Gfx_15_7C00_Mode0E_State06_ExchangeSetup, $8000, $0400 ; $4529
    farcopy Mem_CopyFromBank, Map_24_5180_Mode0E_State06_ExchangeSetup, $9800, $0240 ; $4537
    farcopy Mem_CopyFromBank, Map_24_53C0_Mode0E_State06_ExchangeSetup, $9c00, $0100 ; $4545
    screen_on                                     ; $4553

    ; Music; the deadline is $0200 = 512 frames.
    play_music MUSIC_LINK_EXCHANGE_SETUP          ; $455C
    call Pal_FadeIn                               ; $4563
    ld a, $00                                     ; $4566
    ld [wLinkTimeout], a                          ; $4568
    ld a, $02                                     ; $456B
    ld [wLinkTimeout + $1], a                     ; $456D
    ld a, [wSavedDc52]                            ; $4570
    and a                                         ; $4573
    jr nz, jr_007_458a                            ; $4574

    ; SEND: ready at once, the command goes out.
    ld a, [wPhotoIndex]                           ; $4576
    ld [wLnkSlot], a                              ; $4579
    ld a, $01                                     ; $457C
    ld [wLnkReadyTx], a                           ; $457E
    call Link_QueueCommand                        ; $4581
    set_state STATE_0E_EXCHANGE_WAIT_A            ; $4584
    ret                                           ; $4589


    ; RECEIVE: the photo is asked for.
jr_007_458a:
    ld a, [wPhotoIndex]                           ; $458A
    ld [wLnkSlot], a                              ; $458D
    call Link_QueueCommand                        ; $4590
    set_state STATE_0E_EXCHANGE_BARS_A            ; $4593
    ret                                           ; $4598



; ================================================================================================================
; Mode0E_State07_ExchangeBarsA
; Exchange state 7 (initiator that receives): bars and lamps; when a thumbnail page has arrived (`wLnkHalfDone`),
; back to the picker (state 2) after 20 frames; when the data of a photo has started (low byte of the index
; 4-$7F), state 8.
; -- cross-references, generated from the code --
; Calls: Link_DrawLamps, Link_DrawProgressBars, Wait_Frames
; Reads: wLnkHalfDone, wLnkIndex
; Writes: wLinkBarDir
; Listed in: Mode0E_StateTable
; ================================================================================================================
; C: progress bars; direction 1; ran only in mode 0E and state 07 on the initiator that receives (872 hits); FORCED
; run (tools/jp/bgb_link_rx.py): receiver-initiated link exchange between two BGB instances with the link deadline
; disabled (07:4ACE dec [hl] -> nop; without it every BGB-to-BGB run times ...
Mode0E_State07_ExchangeBarsA::
    ; The bars move from right to left.
    ld a, $01                                     ; $4599
    ld [wLinkBarDir], a                           ; $459B
    call Link_DrawLamps                           ; $459E
    call Link_DrawProgressBars                    ; $45A1
    ld a, [wLnkHalfDone]                          ; $45A4
    cp $01                                        ; $45A7
    jr nz, jr_007_45c4                            ; $45A9

    ; A page of thumbnails is there: back to the picker.
    play_sfx3 SFX3_MAIN_MENU_VIEW_ARCADE          ; $45AB
    ld bc, $0014                                  ; $45B2
    call Wait_Frames                              ; $45B5
    screen_off                                    ; $45B8
    set_state STATE_0E_MESSAGE_STRIP              ; $45BE
    ret                                           ; $45C3


    ; A photo has started once the index is from 4 to $7F.
jr_007_45c4:
    ld a, [wLnkIndex + $1]                        ; $45C4
    bit 7, a                                      ; $45C7
    ret nz                                        ; $45C9

    cp $04                                        ; $45CA
    ret c                                         ; $45CC

    next_state                                    ; $45CD
    ret                                           ; $45D1



; ================================================================================================================
; Mode0E_State08_ExchangeWaitA
; Exchange state 8: bars, lamps and the deadline (`Link_TimeoutTick`: at 0, message $0C, the result screen); the
; link ended (`wLnkEnded`): state 9.
; -- cross-references, generated from the code --
; Calls: Link_DrawLamps, Link_DrawProgressBars, Link_TimeoutTick
; Reads: wLnkEnded
; Writes: hFarcallAArg, wLinkBarDir, wResultMsgId
; Listed in: Mode0E_StateTable
; ================================================================================================================
; C: bars; direction 0; watchdog; BGB watchpoint pass: ran only in mode 0E and state 08 (1640 hits in 2 runs: 0E:08
; x1640; roms/jp_rev_a/experiments/mode_state_wp/)
Mode0E_State08_ExchangeWaitA::
    ; The bars move from left to right.
    xor a                                         ; $45D2
    ld [wLinkBarDir], a                           ; $45D3
    call Link_DrawLamps                           ; $45D6
    call Link_DrawProgressBars                    ; $45D9
    ldh [hFarcallAArg], a                         ; $45DC
    farcall Link_TimeoutTick                      ; $45DE
    jr nz, jr_007_45f3                            ; $45E6

    ; The deadline is over: the error message.
    ld a, $0c                                     ; $45E8
    ld [wResultMsgId], a                          ; $45EA
    set_state STATE_0E_RESULT_PREPARE             ; $45ED
    ret                                           ; $45F2


    ; The link has done its work: the next state.
jr_007_45f3:
    ld a, [wLnkEnded]                             ; $45F3
    and a                                         ; $45F6
    ret z                                         ; $45F7

    next_state                                    ; $45F8
    ret                                           ; $45FC



; ================================================================================================================
; Mode0E_State09_ExchangeDoneA
; Exchange state 9 (initiator, the photo has crossed): the transferred count + 1 on both sides. Receiver: the
; received-by-sex count, the photo saved (`Photo_SaveReceived_Far`), its end screen (`Link_ShowScreenB`). Sender:
; the sent photo leaves the album (its links and its vector entry erased, docs §14.6), its end screen
; (`Link_ShowScreenA`). Then state 0.
; -- cross-references, generated from the code --
; Calls: Counters_IncReceivedBySender, Counters_IncTransferred, Link_ShowScreenA, Link_ShowScreenB,
;     Photo_Erase_Far, Photo_Erase_UnlinkAll_Far, Photo_SaveReceived_Far
; Reads: wPhotoIndex, wSavedDc52
; Writes: hFarcallAArg
; Listed in: Mode0E_StateTable
; ================================================================================================================
; C: counts the transfer and shows the received picture
Mode0E_State09_ExchangeDoneA::
    ; One more transfer, on both sides.
    screen_off                                    ; $45FD
    call Counters_IncTransferred                  ; $4603
    ld a, [wSavedDc52]                            ; $4606
    and a                                         ; $4609
    jr z, jr_007_4622                             ; $460A

    ; RECEIVE: counted by the sex of the sender, then saved.
    call Counters_IncReceivedBySender             ; $460C
    ldh [hFarcallAArg], a                         ; $460F
    farcall Photo_SaveReceived_Far                ; $4611
    set_state STATE_0E_INIT                       ; $4619
    call Link_ShowScreenB                         ; $461E
    ret                                           ; $4621


    ; SEND: the photo leaves the album. First every link that points to it,
jr_007_4622:
    ld a, [wPhotoIndex]                           ; $4622
    ldh [hFarcallAArg], a                         ; $4625
    farcall Photo_Erase_UnlinkAll_Far             ; $4627

    ; then the photo itself.
    ld a, [wPhotoIndex]                           ; $462F
    ldh [hFarcallAArg], a                         ; $4632
    farcall Photo_Erase_Far                       ; $4634
    set_state STATE_0E_INIT                       ; $463C
    call Link_ShowScreenA                         ; $4641
    ret                                           ; $4644



; ================================================================================================================
; Mode0E_State0A_ExchangeSetupB
; Exchange state $0A (responder; also called by state $0F): the transfer screen as in state 6, with its music,
; then wait for the command.
; -- cross-references, generated from the code --
; Called by: Mode0E_State0F_Ready
; Calls: Mem_CopyFromBank, Pal_FadeIn
; Writes: hLcdcShadow, hWxShadow, hWyShadow, wLinkBarPhase, wLinkBarX, wLinkLampScript
; Listed in: Mode0E_StateTable
; ================================================================================================================
; C: second direction; BGB watchpoint pass: ran only in mode 0E and state 0A (4 hits in 2 runs: 0E:0A x4;
; roms/jp_rev_a/experiments/mode_state_wp/)
Mode0E_State0A_ExchangeSetupB::
    ; Display; bars and lamps at their start.
    ld a, LCDCF_WIN9C00 | LCDCF_WINON | LCDCF_OBJ16 | LCDCF_OBJON | LCDCF_BGON ; $4645
    ldh [hLcdcShadow], a                          ; $4647
    xor a                                         ; $4649
    ld [wLinkBarX], a                             ; $464A
    ld [wLinkBarPhase], a                         ; $464D
    ld [wLinkLampScript], a                       ; $4650
    ld [wLinkLampScript + $1], a                  ; $4653

    ; The window waits just under the screen.
    ld a, $07                                     ; $4656
    ldh [hWxShadow], a                            ; $4658
    ld a, $90                                     ; $465A
    ldh [hWyShadow], a                            ; $465C

    ; Tiles and maps.
    farcopy Mem_CopyFromBank, Gfx_15_6C00_Mode0E_State06_ExchangeSetup, $9000, $0800 ; $465E
    farcopy Mem_CopyFromBank, Gfx_15_7400_Mode0E_State06_ExchangeSetup, $8800, $0700 ; $466C
    farcopy Mem_CopyFromBank, Gfx_15_7C00_Mode0E_State06_ExchangeSetup, $8000, $0400 ; $467A
    farcopy Mem_CopyFromBank, Map_24_5180_Mode0E_State06_ExchangeSetup, $9800, $0240 ; $4688
    farcopy Mem_CopyFromBank, Map_24_53C0_Mode0E_State06_ExchangeSetup, $9c00, $0100 ; $4696
    screen_on                                     ; $46A4

    ; Music, then the wait for a command.
    play_music MUSIC_LINK_EXCHANGE_SETUP          ; $46AD
    call Pal_FadeIn                               ; $46B4
    next_state                                    ; $46B7
    ret                                           ; $46BB



; ================================================================================================================
; Mode0E_State0B_ExchangeBarsB
; Exchange state $0B (responder): bars and lamps; waits for the initiator's command. $EF: leave. $80 + page: the
; thumbnail page (page AND 3, 8 thumbnails) into the link buffer, ready, deadline 180 frames, state $0C. $40 +
; photo: deadline 512 frames; a sender shows the asked photo for confirmation (state $0D), a receiver waits (state
; $10).
; -- cross-references, generated from the code --
; Calls: Album_LoadThumbPage_Far, Link_DrawLamps, Link_DrawProgressBars
; Reads: wLnkCmdRx, wSavedDc52
; Writes: hFarcallAArg, wLinkBarDir, wLinkTimeout, wLnkHalfDone, wLnkReadyTx, wPhotoIndex
; Listed in: Mode0E_StateTable
; ================================================================================================================
; C: BGB watchpoint pass: ran only in mode 0E and state 0B (2352 hits in 2 runs: 0E:0B x2352;
; roms/jp_rev_a/experiments/mode_state_wp/)
Mode0E_State0B_ExchangeBarsB::
    ; The lamps and the bars move.
    ld a, $01                                     ; $46BC
    ld [wLinkBarDir], a                           ; $46BE
    call Link_DrawLamps                           ; $46C1
    call Link_DrawProgressBars                    ; $46C4

    ; The partner's command.
    ld a, [wLnkCmdRx]                             ; $46C7
    bit 7, a                                      ; $46CA
    jr z, jr_007_46fb                             ; $46CC

    cp $ef                                        ; $46CE
    jr z, jr_007_4725                             ; $46D0

    ; A page: its eight thumbnails into the link buffer.
    and $03                                       ; $46D2
    sla a                                         ; $46D4
    sla a                                         ; $46D6
    sla a                                         ; $46D8
    ldh [hFarcallAArg], a                         ; $46DA
    farcall Album_LoadThumbPage_Far               ; $46DC

    ; Ready. The partner has three seconds.
    ld a, $01                                     ; $46E4
    ld [wLnkReadyTx], a                           ; $46E6
    xor a                                         ; $46E9
    ld [wLnkHalfDone], a                          ; $46EA
    ld a, $b4                                     ; $46ED
    ld [wLinkTimeout], a                          ; $46EF
    xor a                                         ; $46F2
    ld [wLinkTimeout + $1], a                     ; $46F3
    next_state                                    ; $46F6
    ret                                           ; $46FA


    ; A photo.
jr_007_46fb:
    bit 6, a                                      ; $46FB
    ret z                                         ; $46FD

    ; The partner has 512 frames.
    and $1f                                       ; $46FE
    ld [wPhotoIndex], a                           ; $4700
    ld a, $00                                     ; $4703
    ld [wLinkTimeout], a                          ; $4705
    ld a, $02                                     ; $4708
    ld [wLinkTimeout + $1], a                     ; $470A

    ; A unit that sends shows the photo.
    ld a, [wSavedDc52]                            ; $470D
    and a                                         ; $4710
    jr nz, jr_007_471f                            ; $4711

    screen_off                                    ; $4713
    set_state STATE_0E_PICK_SECOND                ; $4719
    ret                                           ; $471E


    ; A unit that receives waits.
jr_007_471f:
    set_state STATE_0E_EXCHANGE_WAIT_C            ; $471F
    ret                                           ; $4724


    ; $EF: the partner has left.
jr_007_4725:
    screen_off                                    ; $4725
    jp Mode0E_LeaveToLinkMenu                     ; $472B



; ================================================================================================================
; Mode0E_State0C_ExchangeWaitB
; Exchange state $0C (responder that sends, a thumbnail page): bars, lamps, the deadline; when the page has gone
; (`wLnkHalfDone`), back to state $0B for the next command.
; -- cross-references, generated from the code --
; Calls: Link_DrawLamps, Link_DrawProgressBars, Link_TimeoutTick
; Reads: wLnkHalfDone
; Writes: hFarcallAArg, wLinkBarDir, wResultMsgId
; Takes the address of: wState
; Listed in: Mode0E_StateTable
; ================================================================================================================
; C: receiver-initiated link exchange in BGB (tools/jp/bgb_link_rx.py): ran only in mode 0E and state 0C (720 hits in
; 2 runs, responder that sends, JP-JP and international initiator; roms/jp_rev_a/experiments/mode_state_wp/): waits
; for wLnkHalfDone after a thumbnail page is armed, 180-frame deadline
Mode0E_State0C_ExchangeWaitB::
    ; The bars move from left to right.
    xor a                                         ; $472E
    ld [wLinkBarDir], a                           ; $472F
    call Link_DrawLamps                           ; $4732
    call Link_DrawProgressBars                    ; $4735
    ldh [hFarcallAArg], a                         ; $4738
    farcall Link_TimeoutTick                      ; $473A
    jr nz, jr_007_474f                            ; $4742

    ; The deadline is over: the error message.
    ld a, $0c                                     ; $4744
    ld [wResultMsgId], a                          ; $4746
    set_state STATE_0E_RESULT_PREPARE             ; $4749
    ret                                           ; $474E


    ; The page has gone: the next command.
jr_007_474f:
    ld a, [wLnkHalfDone]                          ; $474F
    and a                                         ; $4752
    ret z                                         ; $4753

    ld hl, wState                                 ; $4754
    dec [hl]                                      ; $4757
    ret                                           ; $4758



; ================================================================================================================
; Mode0E_State0D_PickSecond
; Exchange state $0D (responder that sends): loads the photo the initiator asked for, with the sex and blood type,
; into the link buffer and shows it with the confirmation dialog, as state 4 does.
; -- cross-references, generated from the code --
; Calls: Lcd_On, Mem_CopyFromBank, Mem_Zero, Oam_ClearShadow, Owner_Load_Far, Pal_FadeIn, Photo_LoadImage_Far
; Reads: wOwnerGenderBlood, wPhotoIndex
; Writes: hFarcallAArg, hLcdcShadow, hLycShadowSplit1, hSplit1Latch, hStatHandlerIndex, wLinkPeerGenderBlood
; Takes the address of: hStatShadow, wLinkBuffer, wPhotoImage
; Listed in: Mode0E_StateTable
; ================================================================================================================
; C: clears the slot buffer and prepares the second photo; ran only in mode 0E and state 0D on the responder that
; sends (2 hits): it builds the confirmation screen of the photo the initiator asked for; FORCED run
; (tools/jp/bgb_link_rx.py): receiver-initiated link exchange between two BGB instances with ...
Mode0E_State0D_PickSecond::
    ; The link buffer cleared.
    ld a, LCDCF_WIN9C00 | LCDCF_OBJON | LCDCF_BGON ; $4759
    ldh [hLcdcShadow], a                          ; $475B
    ld hl, wLinkBuffer                            ; $475D
    ld bc, $1000                                  ; $4760
    call Mem_Zero                                 ; $4763

    ; The photo and its owner into the buffer.
    ld a, [wPhotoIndex]                           ; $4766
    ldh [hFarcallAArg], a                         ; $4769
    farcall Photo_LoadImage_Far                   ; $476B
    ldh [hFarcallAArg], a                         ; $4773
    farcall Owner_Load_Far                        ; $4775
    ld a, [wOwnerGenderBlood]                     ; $477D
    ld [wLinkPeerGenderBlood], a                  ; $4780

    ; The photo on the screen.
    ld a, $00                                     ; $4783
    ld hl, wPhotoImage                            ; $4785
    ld de, $9000                                  ; $4788
    ld bc, $0800                                  ; $478B
    call Mem_CopyFromBank                         ; $478E
    ld a, $00                                     ; $4791
    ld hl, wPhotoImage + $800                     ; $4793
    ld de, $8800                                  ; $4796
    ld bc, $0100                                  ; $4799
    call Mem_CopyFromBank                         ; $479C
    ld a, $00                                     ; $479F
    ld hl, wPhotoImage + $900                     ; $47A1
    ld de, $8000                                  ; $47A4
    ld bc, $0500                                  ; $47A7
    call Mem_CopyFromBank                         ; $47AA

    ; The question's tiles and map.
    farcopy Mem_CopyFromBank, Map_27_44B2_Mode17_State08_Split_Build, $9800, $02c0 ; $47AD
    farcopy Mem_CopyFromBank, Gfx_17_4950_Shoot_DrawTimerMinutes, $8ff0, $0010 ; $47BB
    farcopy Mem_CopyFromBank, Gfx_17_4680_Mode0F_State05_ConfirmInit, $8500, $0080 ; $47C9
    farcopy Mem_CopyFromBank, Gfx_18_7BA0_Mode0E_State04_PickDone, $8580, $00a0 ; $47D7
    farcopy Mem_CopyFromBank, Gfx_17_4A60_Mode0E_State04_PickDone, $8620, $0020 ; $47E5
    farcopy Mem_CopyFromBank, Gfx_17_4B60_Mode0E_State04_PickDone, $8640, $0030 ; $47F3
    farcopy Mem_CopyFromBank, Gfx_17_4B90_Mode0E_State04_PickDone, $8720, $0050 ; $4801

    ; The split at line $54.
    ld a, $54                                     ; $480F
    ldh [hLycShadowSplit1], a                     ; $4811
    ldh [hSplit1Latch], a                         ; $4813
    ld hl, hStatShadow                            ; $4815
    set 6, [hl]                                   ; $4818
    ld hl, rIE                                    ; $481A
    set 1, [hl]                                   ; $481D
    ld a, $01                                     ; $481F
    ldh [hStatHandlerIndex], a                    ; $4821

    ; The LCD, then the fade in.
    call Oam_ClearShadow                          ; $4823
    call Lcd_On                                   ; $4826
    call Pal_FadeIn                               ; $4829
    next_state                                    ; $482C
    ret                                           ; $4830



; ================================================================================================================
; Mode0E_State0E_ResponderConfirmSend
; Exchange state $0E (responder that sends): the dialog; A: state $0F (ready); B: $EF as the SYNC byte, the
; refusal (the initiator goes back to its picker, docs §14.7), back to state $0A.
; -- cross-references, generated from the code --
; Calls: Link_DrawAbortJitter
; Reads: hKeysNew
; Writes: wLnkReadyTx
; Listed in: Mode0E_StateTable
; ================================================================================================================
; C: the sending responder's confirmation dialog (README 14.3, 14.7): A -> state 0F (ready, the photo is sent), B ->
; wLnkReadyTx = $EF (refuse) and state 0A; ran only in mode 0E and state 0E (778 hits) and the confirm A took it to
; 0F; FORCED run (tools/jp/bgb_link_rx.py): receiver-initiated link ...
Mode0E_State0E_ResponderConfirmSend::
    call Link_DrawAbortJitter                     ; $4831
    ldh a, [hKeysNew]                             ; $4834
    bit PADB_A, a                                 ; $4836
    jr z, jr_007_484f                             ; $4838

    ; A: ready to send.
    screen_off                                    ; $483A
    stat_irq_off                                  ; $4840
    next_state                                    ; $484A
    ret                                           ; $484E


jr_007_484f:
    bit 1, a                                      ; $484F
    ret z                                         ; $4851

    ; B: $EF tells the initiator to choose again.
    screen_off                                    ; $4852
    stat_irq_off                                  ; $4858
    ld a, $ef                                     ; $4862
    ld [wLnkReadyTx], a                           ; $4864
    set_state STATE_0E_EXCHANGE_SETUP_B           ; $4867
    ret                                           ; $486C



; ================================================================================================================
; Mode0E_State0F_Ready
; Exchange state $0F: the transfer screen again (`Mode0E_State0A_ExchangeSetupB`, which moves to state $10) and
; ready (`wLnkReadyTx` = 1): the photo is sent.
; -- cross-references, generated from the code --
; Calls: Mode0E_State0A_ExchangeSetupB
; Writes: wLnkReadyTx
; Listed in: Mode0E_StateTable
; ================================================================================================================
; C: lnk_ready_tx := 1; ran only in mode 0E and state 0F (2 hits): wLnkReadyTx := 1 after the A of the confirmation
; dialog; FORCED run (tools/jp/bgb_link_rx.py): receiver-initiated link exchange between two BGB instances with the
; link deadline disabled (07:4ACE dec [hl] -> nop; without it every ...
Mode0E_State0F_Ready::
    call Mode0E_State0A_ExchangeSetupB            ; $486D
    ld a, $01                                     ; $4870
    ld [wLnkReadyTx], a                           ; $4872
    ret                                           ; $4875



; ================================================================================================================
; Mode0E_State10_ExchangeWaitC
; Exchange state $10 (responder): bars, lamps, the deadline (message $0C at 0); the link ended: state $11.
; -- cross-references, generated from the code --
; Calls: Link_DrawLamps, Link_DrawProgressBars, Link_TimeoutTick
; Reads: wLnkEnded
; Writes: hFarcallAArg, wLinkBarDir, wResultMsgId
; Listed in: Mode0E_StateTable
; ================================================================================================================
; C: BGB watchpoint pass: ran only in mode 0E and state 10 (1640 hits in 2 runs: 0E:10 x1640;
; roms/jp_rev_a/experiments/mode_state_wp/)
Mode0E_State10_ExchangeWaitC::
    ; The bars move from left to right.
    xor a                                         ; $4876
    ld [wLinkBarDir], a                           ; $4877
    call Link_DrawLamps                           ; $487A
    call Link_DrawProgressBars                    ; $487D
    ldh [hFarcallAArg], a                         ; $4880
    farcall Link_TimeoutTick                      ; $4882
    jr nz, jr_007_4897                            ; $488A

    ; The deadline is over: the error message.
    ld a, $0c                                     ; $488C
    ld [wResultMsgId], a                          ; $488E
    set_state STATE_0E_RESULT_PREPARE             ; $4891
    ret                                           ; $4896


    ; The link has done its work: the next state.
jr_007_4897:
    ld a, [wLnkEnded]                             ; $4897
    and a                                         ; $489A
    ret z                                         ; $489B

    next_state                                    ; $489C
    ret                                           ; $48A0



; ================================================================================================================
; Mode0E_State11_ExchangeDoneB
; Exchange state $11 (responder, the photo has crossed): as state 9: counts, then the received photo saved or the
; sent one taken out of the album, the end screen, state 0.
; -- cross-references, generated from the code --
; Calls: Counters_IncReceivedBySender, Counters_IncTransferred, Link_ShowScreenA, Link_ShowScreenB,
;     Photo_Erase_Far, Photo_Erase_UnlinkAll_Far, Photo_SaveReceived_Far
; Reads: wPhotoIndex, wSavedDc52
; Writes: hFarcallAArg
; Listed in: Mode0E_StateTable
; ================================================================================================================
; C: counts the transfer and shows the received picture
Mode0E_State11_ExchangeDoneB::
    ; One more transfer, on both sides.
    screen_off                                    ; $48A1
    call Counters_IncTransferred                  ; $48A7
    ld a, [wSavedDc52]                            ; $48AA
    and a                                         ; $48AD
    jr z, jr_007_48c6                             ; $48AE

    ; RECEIVE: counted by the sex of the sender, then saved.
    call Counters_IncReceivedBySender             ; $48B0
    ldh [hFarcallAArg], a                         ; $48B3
    farcall Photo_SaveReceived_Far                ; $48B5
    set_state STATE_0E_INIT                       ; $48BD
    call Link_ShowScreenB                         ; $48C2
    ret                                           ; $48C5


    ; SEND: the photo leaves the album. First every link that points to it,
jr_007_48c6:
    ld a, [wPhotoIndex]                           ; $48C6
    ldh [hFarcallAArg], a                         ; $48C9
    farcall Photo_Erase_UnlinkAll_Far             ; $48CB

    ; then the photo itself.
    ld a, [wPhotoIndex]                           ; $48D3
    ldh [hFarcallAArg], a                         ; $48D6
    farcall Photo_Erase_Far                       ; $48D8
    set_state STATE_0E_INIT                       ; $48E0
    call Link_ShowScreenA                         ; $48E5
    ret                                           ; $48E8



; ================================================================================================================
; Mode0E_State12_ResultPrepare
; Exchange state $12: screen off, substate 0 for the result screen.
; -- cross-references, generated from the code --
; Writes: wSubstate
; Listed in: Mode0E_StateTable
; ================================================================================================================
; C
Mode0E_State12_ResultPrepare::
    screen_off                                    ; $48E9
    xor a                                         ; $48EF
    ld [wSubstate], a                             ; $48F0
    next_state                                    ; $48F3
    ret                                           ; $48F7



; ================================================================================================================
; Mode0E_State13_ResultScreen
; Exchange state $13: the shared result screen (`ResultScreen_Far`, bank 9) with `wResultMsgId` (refusals $09-$0B,
; deadline $0C).
; -- cross-references, generated from the code --
; Calls: ResultScreen_Far
; Writes: hFarcallAArg
; Listed in: Mode0E_StateTable
; ================================================================================================================
; C: far call 09:7290
Mode0E_State13_ResultScreen::
    ldh [hFarcallAArg], a                         ; $48F8
    farcall ResultScreen_Far                      ; $48FA
    ret                                           ; $4902



; ================================================================================================================
; Mode0E_State14_Abort
; Exchange state $14: the abort, through `Mode0E_LeaveToLinkMenu`.
; -- cross-references, generated from the code --
; Listed in: Mode0E_StateTable
; ================================================================================================================
; C: jp 07:40EE
Mode0E_State14_Abort::
    jp Mode0E_LeaveToLinkMenu                     ; $4903



; ================================================================================================================
; Link_DrawLamps
; The three lamps of the transfer screen (sprite lists $A5, $A6, $A7 at Y $8C, X $35, $65, $95): step
; `wLinkLampScript` of `Link_LampScriptTbl` (flags: bit 2 lamp 1, bit 1 lamp 2, bit 0 lamp 3 flickering), held for
; its duration in frames; a $FF where the next step would start goes back to step 0.
; -- cross-references, generated from the code --
; Called by: Mode0E_State07_ExchangeBarsA, Mode0E_State08_ExchangeWaitA, Mode0E_State0B_ExchangeBarsB,
;     Mode0E_State0C_ExchangeWaitB, Mode0E_State10_ExchangeWaitC
; Calls: Link_FlickerLamp3, Oam_AddMeta_B02_5272
; Reads: wLinkLampScript
; Writes: wLinkLampScript
; ================================================================================================================
; C: lamp script at 07:499E
Link_DrawLamps::
    ; The step of the script: which lamps are lit.
    ld a, [wLinkLampScript]                       ; $4906
    sla a                                         ; $4909
    ld c, a                                       ; $490B
    ld b, $00                                     ; $490C
    ld hl, Link_LampScriptTbl                     ; $490E
    add hl, bc                                    ; $4911
    ld e, [hl]                                    ; $4912
    ld bc, $358c                                  ; $4913
    ld a, $a5                                     ; $4916
    bit 2, e                                      ; $4918
    call nz, Oam_AddMeta_B02_5272                 ; $491A
    ld bc, $658c                                  ; $491D
    ld a, $a6                                     ; $4920
    bit 1, e                                      ; $4922
    call nz, Oam_AddMeta_B02_5272                 ; $4924

    ; Lamp 3 flickers.
    ld bc, $958c                                  ; $4927
    ld a, $a7                                     ; $492A
    call Link_FlickerLamp3                        ; $492C

    ; Has the step lasted long enough?
    inc hl                                        ; $492F
    ld a, [wLinkLampScript + $1]                  ; $4930
    cp [hl]                                       ; $4933
    jr c, jr_007_4943                             ; $4934

    ; The next step, or the first after the last one.
    inc hl                                        ; $4936
    ld a, [hl]                                    ; $4937
    inc a                                         ; $4938
    jr z, jr_007_493f                             ; $4939

    ld a, [wLinkLampScript]                       ; $493B
    inc a                                         ; $493E

jr_007_493f:
    ld [wLinkLampScript], a                       ; $493F
    xor a                                         ; $4942

jr_007_4943:
    inc a                                         ; $4943
    ld [wLinkLampScript + $1], a                  ; $4944
    ret                                           ; $4947



; ================================================================================================================
; Link_FlickerLamp3
; Lamp 3: while its flag is on, a level rises by 9 a frame and the lamp is drawn when it passes a threshold that
; falls by a random 10-13 each time (and rises by 8 a frame while not drawn): an irregular flicker.
; -- cross-references, generated from the code --
; Called by: Link_DrawLamps
; Calls: Oam_AddMeta_B02_5272, Rng_Next
; Reads: wLinkFlicker
; Writes: wLinkFlicker
; Takes the address of: wLinkFlicker
; ================================================================================================================
; C: random flicker of lamp 3
Link_FlickerLamp3::
    push af                                       ; $4948
    push bc                                       ; $4949
    push hl                                       ; $494A

    ; Flag off: the level cleared, the threshold recovers.
    bit 0, e                                      ; $494B
    jr nz, jr_007_4955                            ; $494D

    xor a                                         ; $494F
    ld [wLinkFlicker + $1], a                     ; $4950
    jr jr_007_498e                                ; $4953

jr_007_4955:
    ld a, [wLinkFlicker + $1]                     ; $4955

    ; The level rises by 9 (capped at $FF).
    add $09                                       ; $4958
    jr nc, jr_007_495e                            ; $495A

    ld a, $ff                                     ; $495C

jr_007_495e:
    ld [wLinkFlicker + $1], a                     ; $495E
    ld a, [wLinkFlicker + $1]                     ; $4961
    ld hl, wLinkFlicker                           ; $4964
    cp [hl]                                       ; $4967
    jr c, jr_007_498e                             ; $4968

    ld a, [wLinkFlicker + $1]                     ; $496A

    ; Past the threshold: the level drops by $23, the threshold by 10-13 at random, and the lamp is drawn.
    sub $23                                       ; $496D
    jr nc, jr_007_4972                            ; $496F

    xor a                                         ; $4971

jr_007_4972:
    ld [wLinkFlicker + $1], a                     ; $4972
    call Rng_Next                                 ; $4975
    and $03                                       ; $4978
    add $0a                                       ; $497A
    ld c, a                                       ; $497C
    ld a, [wLinkFlicker]                          ; $497D
    sub c                                         ; $4980
    jr nc, jr_007_4984                            ; $4981

    xor a                                         ; $4983

jr_007_4984:
    ld [wLinkFlicker], a                          ; $4984
    pop hl                                        ; $4987
    pop bc                                        ; $4988
    pop af                                        ; $4989
    call Oam_AddMeta_B02_5272                     ; $498A
    ret                                           ; $498D


jr_007_498e:
    ld a, [wLinkFlicker]                          ; $498E

    ; Not drawn: the threshold rises by 8 (capped at $80).
    add $08                                       ; $4991
    jr nc, jr_007_4997                            ; $4993

    ld a, $80                                     ; $4995

jr_007_4997:
    ld [wLinkFlicker], a                          ; $4997
    pop hl                                        ; $499A
    pop bc                                        ; $499B
    pop af                                        ; $499C
    ret                                           ; $499D



; ================================================================================================================
; Link_LampScriptTbl
; Lamp steps of `Link_DrawLamps`: 2 bytes each, lamp flags and duration in frames; $FF ends the script, which
; starts again.
; -- cross-references, generated from the code --
; Data: 37 bytes
; Shown on: mode $0E state $07 (Link-cable exchange - exchange bars a), mode $0E state $08 (Link-cable exchange -
;     exchange wait a), mode $0E state $0B (Link-cable exchange - exchange bars b), mode $0E state $0C (Link-cable
;     exchange - exchange wait b), mode $0E state $10 (Link-cable exchange - exchange wait c)
; Address taken by: Link_DrawLamps
; ================================================================================================================
; C: 2-byte steps {flags; duration}; $FF loops
Link_LampScriptTbl::
    db $07, $f0, $07, $f0, $07, $f0, $00, $78, $04, $3c, $00, $50, $02, $3c, $00, $50
    db $01, $3c, $00, $50, $04, $1e, $02, $1e, $01, $1e, $00, $14, $07, $1e, $00, $14
    db $07, $1e, $00, $3c, $ff


; ================================================================================================================
; Link_DrawProgressBars
; The two bars of the transfer screen: X moves 1 pixel a frame (left to right, or back for `wLinkBarDir` 1), two
; sprite lists ($A8 / $A9) at Y $24 and $54, the second mirrored; a 56-frame cycle, with BGP inverted and the
; window at Y $50 except for 8 frames of each cycle in direction 0.
; -- cross-references, generated from the code --
; Called by: Mode0E_State07_ExchangeBarsA, Mode0E_State08_ExchangeWaitA, Mode0E_State0B_ExchangeBarsB,
;     Mode0E_State0C_ExchangeWaitB, Mode0E_State10_ExchangeWaitC
; Calls: Oam_AddMeta_B02_5272
; Reads: wLinkBarDir, wLinkBarPhase, wLinkBarX
; Writes: hBgpShadow, hWyShadow, wLinkBarPhase
; Takes the address of: wLinkBarX
; ================================================================================================================
; C: the two bars that cross the screen (X in D A02)
Link_DrawProgressBars::
    ; X one pixel a frame, right or back by the direction.
    ld hl, wLinkBarX                              ; $49C3
    ld a, [wLinkBarDir]                           ; $49C6
    and a                                         ; $49C9
    jr nz, jr_007_49cf                            ; $49CA

    inc [hl]                                      ; $49CC
    jr jr_007_49d0                                ; $49CD

jr_007_49cf:
    dec [hl]                                      ; $49CF

    ; A 56-frame cycle; its first 8 frames in direction 0: normal palette, window hidden, no bars.
jr_007_49d0:
    ld a, [wLinkBarPhase]                         ; $49D0
    inc a                                         ; $49D3
    cp $38                                        ; $49D4
    jr c, jr_007_49d9                             ; $49D6

    xor a                                         ; $49D8

jr_007_49d9:
    ld [wLinkBarPhase], a                         ; $49D9
    cp $08                                        ; $49DC
    jr nc, jr_007_49ef                            ; $49DE

    ld a, [wLinkBarDir]                           ; $49E0
    and a                                         ; $49E3
    jr nz, jr_007_49ef                            ; $49E4

    ld a, DMGPAL_0123_NORMAL                      ; $49E6
    ldh [hBgpShadow], a                           ; $49E8
    ld a, $90                                     ; $49EA
    ldh [hWyShadow], a                            ; $49EC
    ret                                           ; $49EE


    ; Otherwise BGP inverted, the window at Y $50, the two bars (the second mirrored in X).
jr_007_49ef:
    ld a, DMGPAL_3210_INVERTED                    ; $49EF
    ldh [hBgpShadow], a                           ; $49F1
    ld a, $50                                     ; $49F3
    ldh [hWyShadow], a                            ; $49F5
    ld a, [wLinkBarX]                             ; $49F7
    ld b, a                                       ; $49FA
    ld c, $24                                     ; $49FB
    ld a, [wLinkBarDir]                           ; $49FD
    add $a8                                       ; $4A00
    call Oam_AddMeta_B02_5272                     ; $4A02
    ld a, [wLinkBarX]                             ; $4A05
    cpl                                           ; $4A08
    add $a1                                       ; $4A09
    ld b, a                                       ; $4A0B
    ld c, $54                                     ; $4A0C
    ld a, [wLinkBarDir]                           ; $4A0E
    add $a8                                       ; $4A11
    call Oam_AddMeta_B02_5272                     ; $4A13
    ret                                           ; $4A16



; ================================================================================================================
; Counters_IncReceivedBySender
; The owner statistics (SRAM, docs §3): + 1 (BCD, stops at 99) to the photos received from a male owner if bit 0
; of the sender's sex and blood byte `wLinkPeerGenderBlood` is set, to those from a female owner if bit 1 is set.
; -- cross-references, generated from the code --
; Called by: Mode0E_State09_ExchangeDoneA, Mode0E_State11_ExchangeDoneB
; Calls: Counters_Load_Far, Counters_Store_Far
; Reads: wLinkPeerGenderBlood
; Writes: hFarcallAArg
; Takes the address of: wCntRecvA
; ================================================================================================================
; C: received photos: counter chosen by the sender gender bit (CFFF bit 0)
Counters_IncReceivedBySender::
    ; The first counter: bit 0 of the sender's byte.
    ldh [hFarcallAArg], a                         ; $4A17
    farcall Counters_Load_Far                     ; $4A19
    ld hl, wCntRecvA                              ; $4A21
    ld a, [wLinkPeerGenderBlood]                  ; $4A24
    ld b, a                                       ; $4A27
    ld a, [hl]                                    ; $4A28
    bit 0, b                                      ; $4A29
    jr z, jr_007_4a34                             ; $4A2B

    ; It stops at 99.
    cp $99                                        ; $4A2D
    jr z, jr_007_4a34                             ; $4A2F

    add $01                                       ; $4A31
    daa                                           ; $4A33

    ; The second counter: bit 1.
jr_007_4a34:
    ld [hl+], a                                   ; $4A34
    ld a, [hl]                                    ; $4A35
    bit 1, b                                      ; $4A36
    jr z, jr_007_4a41                             ; $4A38

    cp $99                                        ; $4A3A
    jr z, jr_007_4a41                             ; $4A3C

    add $01                                       ; $4A3E
    daa                                           ; $4A40

    ; Back to the save RAM.
jr_007_4a41:
    ld [hl], a                                    ; $4A41
    ldh [hFarcallAArg], a                         ; $4A42
    farcall Counters_Store_Far                    ; $4A44
    ret                                           ; $4A4C



; ================================================================================================================
; Unused_Link_DrawPhotoNumber
; Never called: draws `wPhotoIndex` + 1 as two digits (tiles of `Gfx_17_4800_Compose_DrawFreeCount` at $8700 /
; $8720). (I)
; -- cross-references, generated from the code --
; Calls: Vram_CopyFromBank
; Reads: wPhotoIndex
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: UNREFERENCED
Unused_Link_DrawPhotoNumber::
    ; Tens in C, units in A.
    ld c, $00                                     ; $4A4D
    ld a, [wPhotoIndex]                           ; $4A4F
    inc a                                         ; $4A52

jr_007_4a53:
    cp $0a                                        ; $4A53
    jr c, jr_007_4a5c                             ; $4A55

    sub $0a                                       ; $4A57
    inc c                                         ; $4A59
    jr jr_007_4a53                                ; $4A5A

    ; The digit of the units, two tiles.
jr_007_4a5c:
    push bc                                       ; $4A5C
    ld c, a                                       ; $4A5D
    ld b, $00                                     ; $4A5E
    swap c                                        ; $4A60
    sla c                                         ; $4A62
    rl b                                          ; $4A64
    ld hl, Gfx_17_4800_Compose_DrawFreeCount      ; $4A66
    add hl, bc                                    ; $4A69
    ld a, BANK(Gfx_17_4800_Compose_DrawFreeCount) ; $4A6A
    ld de, $8720                                  ; $4A6C
    ld bc, $0020                                  ; $4A6F
    call Vram_CopyFromBank                        ; $4A72

    ; The digit of the tens.
    pop bc                                        ; $4A75
    ld b, $00                                     ; $4A76
    swap c                                        ; $4A78
    sla c                                         ; $4A7A
    rl b                                          ; $4A7C
    ld hl, Gfx_17_4800_Compose_DrawFreeCount      ; $4A7E
    add hl, bc                                    ; $4A81
    ld a, BANK(Gfx_17_4800_Compose_DrawFreeCount) ; $4A82
    ld de, $8700                                  ; $4A84
    ld bc, $0020                                  ; $4A87
    call Vram_CopyFromBank                        ; $4A8A
    ret                                           ; $4A8D



; ================================================================================================================
; Link_DrawAbortJitter
; The confirmation dialog's two sprite lists ($5F, $60 at X $79, Y $7C and $8D), each moved by a random 0-1 pixel
; every second frame.
; -- cross-references, generated from the code --
; Called by: Mode0E_State05_InitiatorConfirmSend, Mode0E_State0E_ResponderConfirmSend
; Calls: Oam_AddMeta_B02_5272, Rng_Next
; Reads: hFrameCounter, wJitterX, wJitterY
; Writes: wJitterX, wJitterY
; ================================================================================================================
; C: L3 pass: executed in BGB in the scenarios link_exchange 0E:05 (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
Link_DrawAbortJitter::
    ; A new random shake every second frame.
    ldh a, [hFrameCounter]                        ; $4A8E
    and $01                                       ; $4A90
    jr nz, jr_007_4aa0                            ; $4A92

    call Rng_Next                                 ; $4A94
    ld [wJitterX], a                              ; $4A97
    call Rng_Next                                 ; $4A9A
    ld [wJitterY], a                              ; $4A9D

    ; The upper half of the picture.
jr_007_4aa0:
    ld a, [wJitterX]                              ; $4AA0
    and $01                                       ; $4AA3
    add $79                                       ; $4AA5
    ld b, a                                       ; $4AA7
    ld a, [wJitterY]                              ; $4AA8
    and $01                                       ; $4AAB
    add $7c                                       ; $4AAD
    ld c, a                                       ; $4AAF
    ld a, $5f                                     ; $4AB0
    call Oam_AddMeta_B02_5272                     ; $4AB2

    ; The lower half.
    ld a, [wJitterX]                              ; $4AB5
    and $01                                       ; $4AB8
    add $79                                       ; $4ABA
    ld b, a                                       ; $4ABC
    ld a, [wJitterY]                              ; $4ABD
    and $01                                       ; $4AC0
    add $8d                                       ; $4AC2
    ld c, a                                       ; $4AC4
    ld a, $60                                     ; $4AC5
    call Oam_AddMeta_B02_5272                     ; $4AC7
    ret                                           ; $4ACA



; ================================================================================================================
; Link_TimeoutTick
; The deadline of the waiting states (docs §14.7: a deadline, not re-armed by progress): `wLinkTimeout` - 1, Z
; when it reaches 0; returns through `Far_Call_Return`.
; -- cross-references, generated from the code --
; Called by: LinkPick_RequestRemotePage, Mode0E_State08_ExchangeWaitA, Mode0E_State0C_ExchangeWaitB,
;     Mode0E_State10_ExchangeWaitC
; Takes the address of: wLinkTimeout
; ================================================================================================================
; C: far-return helper: watchdog of the waiting states; Z when 0
Link_TimeoutTick::
    ld hl, wLinkTimeout                           ; $4ACB
    dec [hl]                                      ; $4ACE
    ld a, [hl+]                                   ; $4ACF
    cp $ff                                        ; $4AD0
    jr nz, jr_007_4ad5                            ; $4AD2

    dec [hl]                                      ; $4AD4

jr_007_4ad5:
    ld a, [hl-]                                   ; $4AD5
    or [hl]                                       ; $4AD6
    jp Far_Call_Return                            ; $4AD7



; ================================================================================================================
; Counters_IncTransferred
; The owner statistics (SRAM, docs §3): photos transferred + 1 (BCD, 2 bytes, saturating); both the sender and the
; receiver count.
; -- cross-references, generated from the code --
; Called by: Mode0E_State09_ExchangeDoneA, Mode0E_State11_ExchangeDoneB
; Calls: Bcd_AddSaturate, Counters_Load_Far, Counters_Store_Far
; Writes: hFarcallAArg
; Takes the address of: wCntSent
; ================================================================================================================
; C: transferred photos + 1
Counters_IncTransferred::
    ldh [hFarcallAArg], a                         ; $4ADA
    farcall Counters_Load_Far                     ; $4ADC
    ld a, $01                                     ; $4AE4
    ld hl, wCntSent                               ; $4AE6
    ld b, $02                                     ; $4AE9
    call Bcd_AddSaturate                          ; $4AEB
    ldh [hFarcallAArg], a                         ; $4AEE
    farcall Counters_Store_Far                    ; $4AF0
    ret                                           ; $4AF8



; ================================================================================================================
; Link_ShowScreenA
; The sender's end screen after a photo has gone (tiles of bank $1C, map `Map_26_5340_Link_ShowScreenA`), until a
; key is pressed.
; -- cross-references, generated from the code --
; Called by: Mode0E_State09_ExchangeDoneA, Mode0E_State11_ExchangeDoneB
; Calls: Mem_CopyFromBank, Pal_FadeIn
; Reads: hKeysNew
; Writes: hLcdcShadow, hScxShadow, hScyShadow, wPaletteTarget
; ================================================================================================================
; C: L3 pass: no organic run reached it (BGB replays, BGB scenarios, core organic runs); C from the code: loads the
; link result screen A: tiles 1C:5E60 / 6660 / 6D50 and map 26:5340 (Mode0E paths jr_007_4622 / jr_007_48C6)
Link_ShowScreenA::
    ; Display, palettes, scroll.
    ld a, LCDCF_WIN9C00 | LCDCF_BGON              ; $4AF9
    ldh [hLcdcShadow], a                          ; $4AFB
    ld a, DMGPAL_0123_NORMAL                      ; $4AFD
    ld [wPaletteTarget], a                        ; $4AFF
    ld [wPaletteTarget + $1], a                   ; $4B02
    ld [wPaletteTarget + $2], a                   ; $4B05
    xor a                                         ; $4B08
    ldh [hScxShadow], a                           ; $4B09
    ldh [hScyShadow], a                           ; $4B0B

    ; Tiles and map.
    farcopy Mem_CopyFromBank, Gfx_1C_5E60_Link_ShowScreenA, $9000, $0800 ; $4B0D
    farcopy Mem_CopyFromBank, Gfx_1C_6660_Link_ShowScreenA, $8800, $0700 ; $4B1B
    farcopy Mem_CopyFromBank, Gfx_1C_6D50_Link_ShowScreenB, $8ff0, $0010 ; $4B29
    farcopy Mem_CopyFromBank, Map_26_5340_Link_ShowScreenA, $9800, $0240 ; $4B37
    screen_on                                     ; $4B45
    call Pal_FadeIn                               ; $4B4E

    ; Any key.
jr_007_4b51:
    rst Rst08_WaitVBlank                          ; $4B51
    ldh a, [hKeysNew]                             ; $4B52
    and a                                         ; $4B54
    jr z, jr_007_4b51                             ; $4B55

    screen_off                                    ; $4B57
    ret                                           ; $4B5D



; ================================================================================================================
; Link_ShowScreenB
; The receiver's end screen after a photo has arrived (the same tiles, map `Map_26_6540_Link_ShowScreenB`), until
; a key is pressed.
; -- cross-references, generated from the code --
; Called by: Mode0E_State09_ExchangeDoneA, Mode0E_State11_ExchangeDoneB
; Calls: Mem_CopyFromBank, Pal_FadeIn
; Reads: hKeysNew
; Writes: hLcdcShadow, hScxShadow, hScyShadow, wPaletteTarget
; ================================================================================================================
; C: L3 pass: no organic run reached it (BGB replays, BGB scenarios, core organic runs); C from the code: loads the
; link result screen B: the same tiles and map 26:6540 (Mode0E_State09_ExchangeDoneA, State11_ExchangeDoneB)
Link_ShowScreenB::
    ; Display, palettes, scroll.
    ld a, LCDCF_WIN9C00 | LCDCF_BGON              ; $4B5E
    ldh [hLcdcShadow], a                          ; $4B60
    ld a, DMGPAL_0123_NORMAL                      ; $4B62
    ld [wPaletteTarget], a                        ; $4B64
    ld [wPaletteTarget + $1], a                   ; $4B67
    ld [wPaletteTarget + $2], a                   ; $4B6A
    xor a                                         ; $4B6D
    ldh [hScxShadow], a                           ; $4B6E
    ldh [hScyShadow], a                           ; $4B70

    ; Tiles and map.
    farcopy Mem_CopyFromBank, Gfx_1C_5E60_Link_ShowScreenA, $9000, $0800 ; $4B72
    farcopy Mem_CopyFromBank, Gfx_1C_6660_Link_ShowScreenA, $8800, $0700 ; $4B80
    farcopy Mem_CopyFromBank, Gfx_1C_6D50_Link_ShowScreenB, $8ff0, $0010 ; $4B8E
    farcopy Mem_CopyFromBank, Map_26_6540_Link_ShowScreenB, $9800, $0240 ; $4B9C
    screen_on                                     ; $4BAA
    call Pal_FadeIn                               ; $4BB3

    ; Any key.
jr_007_4bb6:
    rst Rst08_WaitVBlank                          ; $4BB6
    ldh a, [hKeysNew]                             ; $4BB7
    and a                                         ; $4BB9
    jr z, jr_007_4bb6                             ; $4BBA

    screen_off                                    ; $4BBC
    ret                                           ; $4BC2



; ================================================================================================================
; Unused_Link_LoadTiles
; Never run (no caller): loads the tile set `Gfx_24_57E0_Cam_CalibScreenTiles` and writes hex bytes with it (a
; debug display of the link code).
; -- cross-references, generated from the code --
; Calls: Mem_CopyFromBank, Unused_Link_WriteHexByte
; Reads: wUnusedLinkBufSum, wUnusedLinkBufXor
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: UNREFERENCED
Unused_Link_LoadTiles::
    farcopy Mem_CopyFromBank, Gfx_24_57E0_Cam_CalibScreenTiles, $8ef0, $0100 ; $4BC3
    ld hl, $9a30                                  ; $4BD1
    ld a, [wUnusedLinkBufSum]                     ; $4BD4
    call Unused_Link_WriteHexByte                 ; $4BD7
    ld a, [wUnusedLinkBufXor]                     ; $4BDA


; ================================================================================================================
; Unused_Link_WriteHexByte
; Never run: writes A as two hex digits (with `Unused_Link_LoadTiles`).
; -- cross-references, generated from the code --
; Called by: Unused_Link_LoadTiles
; Calls: Unused_Link_WriteHexNibble
; ================================================================================================================
; I: UNREFERENCED
Unused_Link_WriteHexByte::
    push af                                       ; $4BDD
    swap a                                        ; $4BDE
    call Unused_Link_WriteHexNibble               ; $4BE0
    pop af                                        ; $4BE3


; ================================================================================================================
; Unused_Link_WriteHexNibble
; Never run: writes one hex digit.
; -- cross-references, generated from the code --
; Called by: Unused_Link_WriteHexByte
; ================================================================================================================
; I: UNREFERENCED
Unused_Link_WriteHexNibble::
    and $0f                                       ; $4BE4
    add $ef                                       ; $4BE6
    ld [hl+], a                                   ; $4BE8
    ret                                           ; $4BE9



; ================================================================================================================
; Unused_Link_SumSlotBuffer
; Never called: an 8-bit sum and an 8-bit XOR of the $1000 bytes of `wPhotoImage`, into `wUnusedLinkBufSum` and
; `wUnusedLinkBufXor` (shown by `Unused_Link_LoadTiles`): a check of a transferred photo, left from development. (I)
; -- cross-references, generated from the code --
; Writes: wUnusedLinkBufSum, wUnusedLinkBufXor
; Takes the address of: wPhotoImage
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: UNREFERENCED: 8-bit sum and XOR of the $1000-byte buffer
Unused_Link_SumSlotBuffer::
    ld hl, wPhotoImage                            ; $4BEA
    ld bc, $1000                                  ; $4BED
    ld de, $0000                                  ; $4BF0

    ; D: the sum. E: the XOR.
jr_007_4bf3:
    ld a, d                                       ; $4BF3
    add [hl]                                      ; $4BF4
    ld d, a                                       ; $4BF5
    ld a, e                                       ; $4BF6
    xor [hl]                                      ; $4BF7
    ld e, a                                       ; $4BF8
    dec bc                                        ; $4BF9
    ld a, b                                       ; $4BFA
    or c                                          ; $4BFB
    inc hl                                        ; $4BFC
    jr nz, jr_007_4bf3                            ; $4BFD

    ; Kept for the debug screen.
    ld a, e                                       ; $4BFF
    ld [wUnusedLinkBufXor], a                     ; $4C00
    ld a, d                                       ; $4C03
    ld [wUnusedLinkBufSum], a                     ; $4C04
    ret                                           ; $4C07



; ================================================================================================================
; LinkPick_Far
; The photo picker of the exchange (`Mode0E_State03_PickPhoto`), three substates: init, browse, exit. A sender
; picks from its own album; a receiver browses the peer's album, each page of 8 thumbnails asked for over the
; cable (docs §14.10). 30 positions in 4 pages (8, 8, 8, 6); a far-called routine, it returns through
; `Far_Call_Return`.
; -- cross-references, generated from the code --
; Called by: Mode0E_State03_PickPhoto
; Reads: wSubstate
; ================================================================================================================
; C: photo choose dialog (3 substates)
LinkPick_Far::
    ld a, [wSubstate]                             ; $4C08
    rst Rst18_JumpTable                           ; $4C0B


; ================================================================================================================
; LinkPick_SubstateTbl
; -- cross-references, generated from the code --
; Data: 6 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C
LinkPick_SubstateTbl::
    dw LinkPick_Substate0_Init
    dw LinkPick_Substate1_Browse
    dw LinkPick_Substate2_Exit


; ================================================================================================================
; LinkPick_Substate0_Init
; Picker init: clears the thumbnail tiles ($9000), loads the picker tiles and map (shared with the album picker of
; mode $0F), a black tile at $8FF0 and a black map row at $9BE0, the number of choosable photos, music, fade in;
; then the page of `wPhotoIndex` (reset to 0 if past 29): asked for or loaded, its thumbnails, the cursor (the
; enlarged thumbnail flashed if a photo is there), the message strip and icon.
; -- cross-references, generated from the code --
; Calls: LinkPick_ClearThumbSlot, LinkPick_DrawCursor, LinkPick_LoadBigThumb, LinkPick_LoadIcon,
;     LinkPick_LoadMessageStrip, LinkPick_LoadPageThumbs, LinkPick_LoadPhotoIndex, LinkPick_NoPhotoHere (+ 7 more)
; Reads: wPhotoIndex
; Writes: hLcdcShadow, hScxBand1, hScxShadow, hScyBand1, hScyShadow, wCursorSpriteVar, wLinkCancelLatch,
;     wPaletteTarget (+ 1 more)
; Takes the address of: wSubstate
; Listed in: LinkPick_SubstateTbl
; ================================================================================================================
; C
LinkPick_Substate0_Init::
    ; Display, palettes (BGP and OBP0 normal, OBP1 $D2), scroll 0, the cancel latch cleared.
    ld a, LCDCF_WIN9C00 | LCDCF_OBJON | LCDCF_BGON ; $4C12
    ldh [hLcdcShadow], a                          ; $4C14
    ld a, DMGPAL_0123_NORMAL                      ; $4C16
    ld [wPaletteTarget], a                        ; $4C18
    ld [wPaletteTarget + $1], a                   ; $4C1B
    ld a, $d2                                     ; $4C1E
    ld [wPaletteTarget + $2], a                   ; $4C20
    xor a                                         ; $4C23
    ldh [hScxShadow], a                           ; $4C24
    ldh [hScyShadow], a                           ; $4C26
    ldh [hScxBand1], a                            ; $4C28
    ldh [hScyBand1], a                            ; $4C2A
    ld [wLinkCancelLatch], a                      ; $4C2C

    ; The thumbnail tiles cleared; the picker's tiles and map.
    ld hl, $9000                                  ; $4C2F
    ld bc, $0800                                  ; $4C32
    call Mem_Zero                                 ; $4C35
    farcopy Mem_CopyFromBank, Gfx_13_5800_Mode0F_State00_Init, $8000, $1000 ; $4C38
    farcopy Mem_CopyFromBank, Map_24_54C0_Mode0F_State00_Init, $9800, $0240 ; $4C46

    ; A black tile at $8FF0 and a black map row at $9BE0.
    ld hl, $8ff0                                  ; $4C54
    ld a, $ff                                     ; $4C57
    ld b, $04                                     ; $4C59

jr_007_4c5b:
    ld [hl+], a                                   ; $4C5B
    ld [hl+], a                                   ; $4C5C
    ld [hl+], a                                   ; $4C5D
    ld [hl+], a                                   ; $4C5E
    dec b                                         ; $4C5F
    jr nz, jr_007_4c5b                            ; $4C60

    ld hl, $9be0                                  ; $4C62
    ld a, $ff                                     ; $4C65
    ld b, $08                                     ; $4C67

jr_007_4c69:
    ld [hl+], a                                   ; $4C69
    ld [hl+], a                                   ; $4C6A
    ld [hl+], a                                   ; $4C6B
    ld [hl+], a                                   ; $4C6C
    dec b                                         ; $4C6D
    jr nz, jr_007_4c69                            ; $4C6E

    ; The number of choosable photos, screen on, music, fade in.
    call LinkPick_SetBrowseLimit                  ; $4C70
    screen_on                                     ; $4C73
    play_music MUSIC_PHOTO_PICKER                 ; $4C7C
    call Pal_FadeIn                               ; $4C83

    ; The page of `wPhotoIndex` (0 if past 29): asked for or loaded, its thumbnails.
    ld a, [wPhotoIndex]                           ; $4C86
    cp $1e                                        ; $4C89
    jr c, jr_007_4c91                             ; $4C8B

    xor a                                         ; $4C8D
    ld [wPhotoIndex], a                           ; $4C8E

jr_007_4c91:
    ld a, [wPhotoIndex]                           ; $4C91
    call LinkPick_RequestRemotePage               ; $4C94
    ld a, [wPhotoIndex]                           ; $4C97
    call LinkPick_LoadPageThumbs                  ; $4C9A

    ; A photo at the cursor: the enlarged thumbnail, the cursor flashed for four frames, its tile slot blanked; no
    ; photo: cursor $11.
    call LinkPick_NoPhotoHere                     ; $4C9D
    jr c, jr_007_4ccb                             ; $4CA0

    ld a, $11                                     ; $4CA2
    ld [wCursorSpriteVar], a                      ; $4CA4
    call LinkPick_DrawCursor                      ; $4CA7
    call Oam_HideUnused                           ; $4CAA
    rst Rst08_WaitVBlank                          ; $4CAD
    call LinkPick_LoadBigThumb                    ; $4CAE
    xor a                                         ; $4CB1
    ld [wCursorSpriteVar], a                      ; $4CB2
    call LinkPick_DrawCursor                      ; $4CB5
    call Oam_HideUnused                           ; $4CB8
    ld bc, $0004                                  ; $4CBB
    call Wait_Frames                              ; $4CBE
    call LinkPick_ClearThumbSlot                  ; $4CC1
    ld a, $01                                     ; $4CC4
    ld [wCursorSpriteVar], a                      ; $4CC6
    jr jr_007_4cd0                                ; $4CC9

jr_007_4ccb:
    ld a, $11                                     ; $4CCB
    ld [wCursorSpriteVar], a                      ; $4CCD

    ; The cursor, the page tabs, the message strip and the icon; the next substate.
jr_007_4cd0:
    call LinkPick_DrawCursor                      ; $4CD0
    call LinkPick_LoadPhotoIndex                  ; $4CD3
    call LinkPick_LoadMessageStrip                ; $4CD6
    call LinkPick_LoadIcon                        ; $4CD9
    call LinkPick_DrawCursor                      ; $4CDC
    ld hl, wSubstate                              ; $4CDF
    inc [hl]                                      ; $4CE2
    jp Far_Call_Return                            ; $4CE3



; ================================================================================================================
; LinkPick_SetBrowseLimit
; `wLinkPickCount`: the own photo count on a sender (`wLnkOwnCount` without bit 7), the peer's count on a
; receiver.
; -- cross-references, generated from the code --
; Called by: LinkPick_Substate0_Init
; Reads: wLnkOwnCount, wLnkPeerCount, wLnkRoleRx
; Writes: wLinkPickCount
; ================================================================================================================
; C: number of photos that can be chosen
LinkPick_SetBrowseLimit::
    ld a, [wLnkRoleRx]                            ; $4CE6
    and a                                         ; $4CE9
    jr nz, jr_007_4cf5                            ; $4CEA

    ld a, [wLnkOwnCount]                          ; $4CEC
    res 7, a                                      ; $4CEF
    ld [wLinkPickCount], a                        ; $4CF1
    ret                                           ; $4CF4


jr_007_4cf5:
    ld a, [wLnkPeerCount]                         ; $4CF5
    ld [wLinkPickCount], a                        ; $4CF8
    ret                                           ; $4CFB



; ================================================================================================================
; LinkPick_Substate1_Browse
; Picker browse, each frame: after a B, waits for the cancel to cross (the peer's command byte $EF), then exits
; with `wAbResult` 2. B: sends the cancel ($EF as the command). A on a photo: exits with `wAbResult` 1. Else the
; D-pad (`LinkPick_Navigate`).
; -- cross-references, generated from the code --
; Calls: Link_QueueCommand, LinkPick_DrawCursor, LinkPick_Navigate, LinkPick_NoPhotoHere
; Reads: hKeysNew, wLinkCancelLatch, wLnkCmdRx
; Writes: wAbResult, wLinkCancelLatch, wLnkCmdTx
; Takes the address of: wSubstate
; Listed in: LinkPick_SubstateTbl
; ================================================================================================================
; C
LinkPick_Substate1_Browse::
    ; B was pressed before: the exit waits for the other camera's $EF.
    ld a, [wLinkCancelLatch]                      ; $4CFC
    and a                                         ; $4CFF
    jr z, jr_007_4d18                             ; $4D00

    ld a, [wLnkCmdRx]                             ; $4D02
    cp $ef                                        ; $4D05
    jr nz, jr_007_4d55                            ; $4D07

    ; It is there: exit with 2.
    ld a, $02                                     ; $4D09
    ld [wAbResult], a                             ; $4D0B
    call LinkPick_DrawCursor                      ; $4D0E
    ld hl, wSubstate                              ; $4D11
    inc [hl]                                      ; $4D14
    jp Far_Call_Return                            ; $4D15


jr_007_4d18:
    ldh a, [hKeysNew]                             ; $4D18
    cp PADF_B                                     ; $4D1A
    jr nz, jr_007_4d36                            ; $4D1C

    ; B: $EF goes out as the command.
    play_sfx1 SFX1_KEY_B                          ; $4D1E
    ld a, $ef                                     ; $4D25
    ld [wLnkCmdTx], a                             ; $4D27
    ld [wLinkCancelLatch], a                      ; $4D2A
    call Link_QueueCommand                        ; $4D2D
    call LinkPick_DrawCursor                      ; $4D30
    jp Far_Call_Return                            ; $4D33


jr_007_4d36:
    ldh a, [hKeysNew]                             ; $4D36
    cp PADF_A                                     ; $4D38
    jr nz, jr_007_4d55                            ; $4D3A

    ; A on a photo: exit with 1. On an empty place: nothing.
    ld [wAbResult], a                             ; $4D3C
    call LinkPick_NoPhotoHere                     ; $4D3F
    jr c, jr_007_4d55                             ; $4D42

    play_sfx1 SFX1_PICK_PHOTO                     ; $4D44
    call LinkPick_DrawCursor                      ; $4D4B
    ld hl, wSubstate                              ; $4D4E
    inc [hl]                                      ; $4D51
    jp Far_Call_Return                            ; $4D52


    ; The cursor and the D-pad.
jr_007_4d55:
    call LinkPick_DrawCursor                      ; $4D55
    call LinkPick_Navigate                        ; $4D58
    jp Far_Call_Return                            ; $4D5B



; ================================================================================================================
; LinkPick_Substate2_Exit
; Picker exit: after A, the cursor sprite animated through 4 frames of 9 frames each; then screen off and the next
; state of mode $0E (4, `Mode0E_State04_PickDone`, which reads `wAbResult`).
; -- cross-references, generated from the code --
; Calls: LinkPick_DrawCursor, Oam_HideUnused
; Reads: wAbResult
; Takes the address of: wCursorSpriteVar
; Listed in: LinkPick_SubstateTbl
; ================================================================================================================
; C
LinkPick_Substate2_Exit::
    ld a, [wAbResult]                             ; $4D5E
    and $01                                       ; $4D61
    jr nz, jr_007_4d72                            ; $4D63

    ; B: out at once.
    screen_off                                    ; $4D65
    next_state                                    ; $4D6B
    jp Far_Call_Return                            ; $4D6F


    ; A: the cursor closes on the photo, 4 pictures of 9 frames.
jr_007_4d72:
    ld b, $04                                     ; $4D72

jr_007_4d74:
    ld c, $09                                     ; $4D74

jr_007_4d76:
    push bc                                       ; $4D76
    call LinkPick_DrawCursor                      ; $4D77
    call Oam_HideUnused                           ; $4D7A
    rst Rst08_WaitVBlank                          ; $4D7D
    pop bc                                        ; $4D7E
    dec c                                         ; $4D7F
    jr nz, jr_007_4d76                            ; $4D80

    ld hl, wCursorSpriteVar                       ; $4D82
    inc [hl]                                      ; $4D85
    dec b                                         ; $4D86
    jr nz, jr_007_4d74                            ; $4D87

    ; Then out.
    screen_off                                    ; $4D89
    next_state                                    ; $4D8F
    jp Far_Call_Return                            ; $4D93



; ================================================================================================================
; LinkPick_DrawCursor
; The cursor: sprite list $0F + `wCursorSpriteVar` of `OamPtrTbl_B01_4000` at the position of `wPhotoIndex` AND 7
; in `LinkPick_DrawCursor_Tbl4DB0`.
; -- cross-references, generated from the code --
; Called by: LinkPick_Navigate, LinkPick_Substate0_Init, LinkPick_Substate1_Browse, LinkPick_Substate2_Exit
; Calls: Oam_AddMeta_B01_4000
; Reads: wCursorSpriteVar, wPhotoIndex
; ================================================================================================================
; C
LinkPick_DrawCursor::
    ; One of the 8 places of the page.
    ld a, [wPhotoIndex]                           ; $4D96
    and $07                                       ; $4D99
    sla a                                         ; $4D9B
    ld e, a                                       ; $4D9D
    ld d, $00                                     ; $4D9E
    ld hl, LinkPick_DrawCursor_Tbl4DB0            ; $4DA0
    add hl, de                                    ; $4DA3
    ld b, [hl]                                    ; $4DA4
    inc hl                                        ; $4DA5
    ld c, [hl]                                    ; $4DA6
    ld a, [wCursorSpriteVar]                      ; $4DA7
    add $0f                                       ; $4DAA
    call Oam_AddMeta_B01_4000                     ; $4DAC
    ret                                           ; $4DAF



; ================================================================================================================
; LinkPick_DrawCursor_Tbl4DB0
; X, Y of the 8 positions of a page: 2 at the top (Y $18), then two rows of 3 (Y $40, $68).
; -- cross-references, generated from the code --
; Data: 16 bytes
; Address taken by: LinkPick_DrawCursor
; ================================================================================================================
; C: auto: 16 bytes, bytes; referenced by LinkPick_DrawCursor. L3 pass: read in BGB in the scenarios link_exchange
; 0E:03 (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
LinkPick_DrawCursor_Tbl4DB0::
    db $48, $18, $70, $18, $20, $40, $48, $40, $70, $40, $20, $68, $48, $68, $70, $68


; ================================================================================================================
; LinkPick_Navigate
; D-pad in the picker: the next position from `LinkPick_Navigate_Tbl4E5D` (row `wPhotoIndex`, column Left / Right
; / Up / Down); $FF: no move. Bit 7 set: a page turn, bit 6 forward (`LinkPick_PageTurnNext`) or back
; (`LinkPick_PageTurnPrev`), the new page asked for first on a receiver. The thumbnail under the old position is
; put back, the one under the new position flashed enlarged (4 frames), unless there is no photo there.
; -- cross-references, generated from the code --
; Called by: LinkPick_Substate1_Browse
; Calls: LinkPick_ClearThumbSlot, LinkPick_DrawCursor, LinkPick_LoadBigThumb, LinkPick_LoadPhotoIndex,
;     LinkPick_LoadThumbOfCursor, LinkPick_NoPhotoHere, LinkPick_PageTurnNext, LinkPick_PageTurnPrev (+ 4 more)
; Reads: wPhotoIndex, wPickerCursorTarget
; Writes: wCursorSpriteVar, wPhotoIndex, wPickerCursorTarget
; Takes the address of: wPickerCursorTarget
; ================================================================================================================
; C: D-pad moves in the page; page turns
LinkPick_Navigate::
    ; The direction's entry for the current place in the neighbour table (4 per place); $FF: no move.
    call LinkPick_ReadDirection                   ; $4DC0
    ret z                                         ; $4DC3

    dec a                                         ; $4DC4
    ld c, a                                       ; $4DC5
    ld a, [wPhotoIndex]                           ; $4DC6
    and $3f                                       ; $4DC9
    sla a                                         ; $4DCB
    sla a                                         ; $4DCD
    add c                                         ; $4DCF
    ld e, a                                       ; $4DD0
    ld d, $00                                     ; $4DD1
    ld hl, LinkPick_Navigate_Tbl4E5D              ; $4DD3
    add hl, de                                    ; $4DD6
    ld a, [hl]                                    ; $4DD7
    cp $ff                                        ; $4DD8
    ret z                                         ; $4DDA

    ld [wPickerCursorTarget], a                   ; $4DDB

    ; Leaving a photo: the cursor's flash frame and its small thumbnail put back.
    call Oam_HideUnused                           ; $4DDE
    rst Rst08_WaitVBlank                          ; $4DE1
    call LinkPick_NoPhotoHere                     ; $4DE2
    jr c, jr_007_4e01                             ; $4DE5

    xor a                                         ; $4DE7
    ld [wCursorSpriteVar], a                      ; $4DE8
    call LinkPick_DrawCursor                      ; $4DEB
    call Oam_HideUnused                           ; $4DEE
    call LinkPick_LoadThumbOfCursor               ; $4DF1
    rst Rst08_WaitVBlank                          ; $4DF4
    ld a, $11                                     ; $4DF5
    ld [wCursorSpriteVar], a                      ; $4DF7
    call LinkPick_DrawCursor                      ; $4DFA
    call Oam_HideUnused                           ; $4DFD
    rst Rst08_WaitVBlank                          ; $4E00

    ; Bit 7 of the target: a page turn, forward with bit 6, else back.
jr_007_4e01:
    ld hl, wPickerCursorTarget                    ; $4E01
    bit 7, [hl]                                   ; $4E04
    jr z, jr_007_4e1a                             ; $4E06

    bit 6, [hl]                                   ; $4E08
    jr z, jr_007_4e14                             ; $4E0A

    call Oam_ClearShadow                          ; $4E0C
    call LinkPick_PageTurnNext                    ; $4E0F
    jr jr_007_4e1a                                ; $4E12

jr_007_4e14:
    call Oam_ClearShadow                          ; $4E14
    call LinkPick_PageTurnPrev                    ; $4E17

    ; The new place: on a photo its enlarged thumbnail for 4 frames, then the small one and the cursor; on an empty
    ; place the empty cursor; the page tabs or the photo number redrawn.
jr_007_4e1a:
    ld a, [wPickerCursorTarget]                   ; $4E1A
    and $3f                                       ; $4E1D
    ld [wPhotoIndex], a                           ; $4E1F
    call LinkPick_NoPhotoHere                     ; $4E22
    jr c, jr_007_4e51                             ; $4E25

    call LinkPick_LoadBigThumb                    ; $4E27
    rst Rst08_WaitVBlank                          ; $4E2A
    xor a                                         ; $4E2B
    ld [wCursorSpriteVar], a                      ; $4E2C
    call LinkPick_DrawCursor                      ; $4E2F
    call Oam_HideUnused                           ; $4E32
    ld bc, $0004                                  ; $4E35
    call Wait_Frames                              ; $4E38
    call LinkPick_ClearThumbSlot                  ; $4E3B
    ld a, $01                                     ; $4E3E
    ld [wCursorSpriteVar], a                      ; $4E40
    call LinkPick_DrawCursor                      ; $4E43
    call Oam_HideUnused                           ; $4E46
    rst Rst08_WaitVBlank                          ; $4E49
    call LinkPick_DrawCursor                      ; $4E4A
    call LinkPick_LoadPhotoIndex                  ; $4E4D
    ret                                           ; $4E50


jr_007_4e51:
    ld a, $11                                     ; $4E51
    ld [wCursorSpriteVar], a                      ; $4E53
    call LinkPick_DrawCursor                      ; $4E56
    call LinkPick_LoadPhotoIndex                  ; $4E59
    ret                                           ; $4E5C



; ================================================================================================================
; LinkPick_Navigate_Tbl4E5D
; The picker's cursor graph: for each of the 30 positions, 4 bytes (Left, Right, Up, Down): the next position, $FF
; for none, + $80 for a page turn back, + $C0 forward.
; -- cross-references, generated from the code --
; Data: 120 bytes
; Address taken by: LinkPick_Navigate
; ================================================================================================================
; C: auto: 120 bytes, bytes; referenced by LinkPick_Navigate. L3 pass: no organic run reached it (BGB replays, BGB
; scenarios, core organic runs); C from the code: the cursor graph of the link photo picker read by LinkPick_Navigate
; (120 bytes)
LinkPick_Navigate_Tbl4E5D::
    db $ff, $01, $ff, $03, $00, $c8, $ff, $04, $ff, $03, $00, $05, $02, $04, $00, $06
    db $03, $ca, $01, $07, $ff, $06, $02, $ff, $05, $07, $03, $ff, $06, $cd, $04, $ff
    db $81, $09, $ff, $0b, $08, $d0, $ff, $0c, $84, $0b, $08, $0d, $0a, $0c, $08, $0e
    db $0b, $d2, $09, $0f, $87, $0e, $0a, $ff, $0d, $0f, $0b, $ff, $0e, $d5, $0c, $ff
    db $89, $11, $ff, $13, $10, $d8, $ff, $14, $8c, $13, $10, $15, $12, $14, $10, $16
    db $13, $da, $11, $17, $8f, $16, $12, $ff, $15, $17, $13, $ff, $16, $dd, $14, $ff
    db $91, $19, $ff, $1b, $18, $ff, $ff, $1c, $94, $1b, $18, $1d, $1a, $1c, $18, $1d
    db $1b, $ff, $19, $1d, $97, $ff, $1a, $ff


; ================================================================================================================
; LinkPick_ReadDirection
; A = 1 Left, 2 Right, 3 Up, 4 Down from `hKeysNewRepeat` (with the key sound), 0 and Z for none.
; -- cross-references, generated from the code --
; Called by: LinkPick_Navigate
; Reads: hKeysNewRepeat
; ================================================================================================================
; C
LinkPick_ReadDirection::
    ; Left.
    ldh a, [hKeysNewRepeat]                       ; $4ED5
    bit PADB_LEFT, a                              ; $4ED7
    jr z, jr_007_4ee6                             ; $4ED9

    play_sfx1 SFX1_KEY_LEFT_RIGHT                 ; $4EDB
    ld a, $01                                     ; $4EE2
    jr jr_007_4f10                                ; $4EE4

    ; Right.
jr_007_4ee6:
    bit 4, a                                      ; $4EE6
    jr z, jr_007_4ef5                             ; $4EE8

    play_sfx1 SFX1_KEY_LEFT_RIGHT                 ; $4EEA
    ld a, $02                                     ; $4EF1
    jr jr_007_4f10                                ; $4EF3

    ; Up.
jr_007_4ef5:
    bit 6, a                                      ; $4EF5
    jr z, jr_007_4f04                             ; $4EF7

    play_sfx1 SFX1_KEY_UP_DOWN                    ; $4EF9
    ld a, $03                                     ; $4F00
    jr jr_007_4f10                                ; $4F02

    ; Down.
jr_007_4f04:
    bit 7, a                                      ; $4F04
    ret z                                         ; $4F06

    play_sfx1 SFX1_KEY_UP_DOWN                    ; $4F07
    ld a, $04                                     ; $4F0E

    ; Not zero: a direction.
jr_007_4f10:
    and a                                         ; $4F10
    ret                                           ; $4F11



; ================================================================================================================
; LinkPick_LoadThumbOfCursor
; Puts back the thumbnail of `wPhotoIndex` from the buffer (`LinkPick_ThumbBufferAddress`) into its tile slot
; $9000 + (index AND 7) x $100.
; -- cross-references, generated from the code --
; Called by: LinkPick_Navigate
; Calls: LinkPick_ThumbBufferAddress, Vram_CopyFromBank
; Reads: wPhotoIndex
; ================================================================================================================
; C: L3 pass: no organic run reached it (BGB replays, BGB scenarios, core organic runs); C from the code: copies the
; thumbnail of wPhotoIndex to its VRAM slot $9000 + (index & 7) x $100 (LinkPick_Navigate)
LinkPick_LoadThumbOfCursor::
    ld a, [wPhotoIndex]                           ; $4F12
    call LinkPick_ThumbBufferAddress              ; $4F15
    push af                                       ; $4F18
    ld a, [wPhotoIndex]                           ; $4F19
    and $07                                       ; $4F1C
    add $90                                       ; $4F1E
    ld d, a                                       ; $4F20
    ld e, $00                                     ; $4F21
    ld bc, $0100                                  ; $4F23
    pop af                                        ; $4F26
    call Vram_CopyFromBank                        ; $4F27
    ret                                           ; $4F2A



; ================================================================================================================
; LinkPick_LoadBigThumb
; Copies the thumbnail of `wPhotoIndex` to $8700, the tiles of the enlarged thumbnail sprite.
; -- cross-references, generated from the code --
; Called by: LinkPick_Navigate, LinkPick_Substate0_Init
; Calls: LinkPick_ThumbBufferAddress, Vram_CopyFromBank
; Reads: wPhotoIndex
; ================================================================================================================
; C: L3 pass: executed in BGB in the scenarios link_exchange 0E:03 (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
LinkPick_LoadBigThumb::
    ld a, [wPhotoIndex]                           ; $4F2B
    call LinkPick_ThumbBufferAddress              ; $4F2E
    ld de, $8700                                  ; $4F31
    ld bc, $0100                                  ; $4F34
    call Vram_CopyFromBank                        ; $4F37
    ret                                           ; $4F3A



; ================================================================================================================
; LinkPick_ClearThumbSlot
; Blanks the tile slot of `wPhotoIndex` ($9000 + (index AND 7) x $100) while the enlarged copy is shown.
; -- cross-references, generated from the code --
; Called by: LinkPick_Navigate, LinkPick_Substate0_Init
; Calls: Vram_FillViaVBlank
; Reads: wPhotoIndex
; ================================================================================================================
; C: L3 pass: executed in BGB in the scenarios link_exchange 0E:03 (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
LinkPick_ClearThumbSlot::
    ld a, [wPhotoIndex]                           ; $4F3B
    and $07                                       ; $4F3E
    add $90                                       ; $4F40
    ld h, a                                       ; $4F42
    ld l, $00                                     ; $4F43
    xor a                                         ; $4F45
    ld bc, $0100                                  ; $4F46
    call Vram_FillViaVBlank                       ; $4F49
    ret                                           ; $4F4C



; ================================================================================================================
; LinkPick_LoadPageThumbs
; The 8 tile slots of the page of A (A AND $18): a choosable photo's thumbnail from the buffer; a position past
; the count but below 30, the empty-frame tiles (`Src_13_6400_PhotoPicker_LoadPageThumbs`); 30 and 31, blank.
; -- cross-references, generated from the code --
; Called by: LinkPick_PageTurnNext, LinkPick_PageTurnPrev, LinkPick_Substate0_Init
; Calls: LinkPick_ThumbBufferAddress, Vram_CopyFromBank, Vram_FillViaVBlank
; Takes the address of: wLinkPickCount
; ================================================================================================================
; C
LinkPick_LoadPageThumbs::
    ; 8 places, from the first photo of the page.
    ld de, $9000                                  ; $4F4D
    and $18                                       ; $4F50
    ld c, a                                       ; $4F52
    ld b, $08                                     ; $4F53

jr_007_4f55:
    push bc                                       ; $4F55
    push de                                       ; $4F56
    ld a, c                                       ; $4F57
    ld hl, wLinkPickCount                         ; $4F58
    cp [hl]                                       ; $4F5B
    jr c, jr_007_4f7a                             ; $4F5C

    ; No photo here: is it one of the 30 slots?
    cp $1e                                        ; $4F5E
    jr c, jr_007_4f6d                             ; $4F60

    ; No (30 and 31): blank.
    ld l, e                                       ; $4F62
    ld h, d                                       ; $4F63
    xor a                                         ; $4F64
    ld bc, $0100                                  ; $4F65
    call Vram_FillViaVBlank                       ; $4F68
    jr jr_007_4f83                                ; $4F6B

    ; Yes: the empty frame.
jr_007_4f6d:
    ld a, BANK(Src_13_6400_PhotoPicker_LoadPageThumbs); $4F6D
    ld hl, Src_13_6400_PhotoPicker_LoadPageThumbs ; $4F6F
    ld bc, $0100                                  ; $4F72
    call Vram_CopyFromBank                        ; $4F75
    jr jr_007_4f83                                ; $4F78

    ; A photo: its thumbnail, from the buffer.
jr_007_4f7a:
    call LinkPick_ThumbBufferAddress              ; $4F7A
    ld bc, $0100                                  ; $4F7D
    call Vram_CopyFromBank                        ; $4F80

jr_007_4f83:
    pop de                                        ; $4F83
    pop bc                                        ; $4F84
    inc d                                         ; $4F85
    inc c                                         ; $4F86
    dec b                                         ; $4F87
    jr nz, jr_007_4f55                            ; $4F88

    ret                                           ; $4F8A



; ================================================================================================================
; LinkPick_LoadMessageStrip
; The message strip `wMsgStripSel` (entry of `LinkPick_LoadMessageStrip_Gfx4FAA`) to $8800, $280 bytes.
; -- cross-references, generated from the code --
; Called by: LinkPick_Substate0_Init
; Calls: Vram_CopyFromBank
; Reads: wMsgStripSel
; ================================================================================================================
; C
LinkPick_LoadMessageStrip::
    ; 3-byte records: address, bank.
    ld a, [wMsgStripSel]                          ; $4F8B
    ld e, a                                       ; $4F8E
    sla a                                         ; $4F8F
    add e                                         ; $4F91
    ld e, a                                       ; $4F92
    ld d, $00                                     ; $4F93
    ld hl, LinkPick_LoadMessageStrip_Gfx4FAA      ; $4F95
    add hl, de                                    ; $4F98
    ld e, [hl]                                    ; $4F99
    inc hl                                        ; $4F9A
    ld d, [hl]                                    ; $4F9B
    inc hl                                        ; $4F9C
    ld a, [hl]                                    ; $4F9D
    ld h, d                                       ; $4F9E
    ld l, e                                       ; $4F9F
    ld de, $8800                                  ; $4FA0
    ld bc, $0280                                  ; $4FA3
    call Vram_CopyFromBank                        ; $4FA6
    ret                                           ; $4FA9



; ================================================================================================================
; LinkPick_LoadMessageStrip_Gfx4FAA
; The 15 message strips (address and bank, `dwb`), 40 tiles each, mostly in bank $0E.
; -- cross-references, generated from the code --
; Data: 45 bytes
; Address taken by: LinkPick_LoadMessageStrip
; ================================================================================================================
; C: auto: 45 bytes, tile data; referenced by LinkPick_LoadMessageStrip. L3 pass: read in BGB in the scenarios
; link_exchange 0E:03 (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
LinkPick_LoadMessageStrip_Gfx4FAA::
    dwb Gfx_0E_4000_MsgStrip
    dwb Gfx_0E_4280_MsgStrip
    dwb Gfx_0E_4500_MsgStrip
    dwb Gfx_0E_4780_MsgStrip
    dwb Gfx_0E_4A00_MsgStrip
    dwb Gfx_0E_4C80_MsgStrip
    dwb Gfx_0E_4F00_MsgStrip
    dwb Gfx_0E_5180_MsgStrip
    dwb Gfx_0E_5400_MsgStrip
    dwb Gfx_0E_5680_MsgStrip
    dwb Gfx_0E_5900_MsgStrip
    dwb Gfx_0E_5B80_MsgStrip
    dwb Gfx_0E_5E00_MsgStrip
    dwb Gfx_0D_5D00_MsgStrip
    dwb Gfx_0E_6080_MsgStrip


; ================================================================================================================
; LinkPick_LoadIcon
; The icon `wIconSel` (entry of `LinkPick_LoadIcon_Gfx4FF6`) to $8B00, $100 bytes.
; -- cross-references, generated from the code --
; Called by: LinkPick_Substate0_Init
; Calls: Vram_CopyFromBank
; Reads: wIconSel
; ================================================================================================================
; C
LinkPick_LoadIcon::
    ; 3-byte records: address, bank.
    ld a, [wIconSel]                              ; $4FD7
    ld e, a                                       ; $4FDA
    sla a                                         ; $4FDB
    add e                                         ; $4FDD
    ld e, a                                       ; $4FDE
    ld d, $00                                     ; $4FDF
    ld hl, LinkPick_LoadIcon_Gfx4FF6              ; $4FE1
    add hl, de                                    ; $4FE4
    ld e, [hl]                                    ; $4FE5
    inc hl                                        ; $4FE6
    ld d, [hl]                                    ; $4FE7
    inc hl                                        ; $4FE8
    ld a, [hl]                                    ; $4FE9
    ld h, d                                       ; $4FEA
    ld l, e                                       ; $4FEB
    ld de, $8b00                                  ; $4FEC
    ld bc, $0100                                  ; $4FEF
    call Vram_CopyFromBank                        ; $4FF2
    ret                                           ; $4FF5



; ================================================================================================================
; LinkPick_LoadIcon_Gfx4FF6
; The 6 icons (address and bank, `dwb`) of bank $13.
; -- cross-references, generated from the code --
; Data: 21 bytes
; Address taken by: LinkPick_LoadIcon
; ================================================================================================================
; C: auto: 21 bytes, tile data; referenced by LinkPick_LoadIcon. L3 pass: no organic run reached it (BGB replays, BGB
; scenarios, core organic runs); C from the code: icon tiles copied by LinkPick_LoadIcon
LinkPick_LoadIcon_Gfx4FF6::
    dwb Gfx_13_6800_Icon04_44DC
    dwb Gfx_13_6900_Icon04_44DC
    dwb Gfx_13_6A00_Icon04_44DC

    db $00, $6b, $13

    dwb Gfx_13_6C00_Icon04_44DC
    dwb Gfx_13_6D00_Icon04_44DC
    dwb Gfx_13_6E00_Icon04_44DC


; ================================================================================================================
; LinkPick_LoadPhotoIndex
; A = `wPhotoIndex`, then `LinkPick_PageTilesRight`: the page tabs for the current page.
; -- cross-references, generated from the code --
; Called by: LinkPick_Navigate, LinkPick_Substate0_Init
; Reads: wPhotoIndex
; ================================================================================================================
; C: L3 pass: executed in BGB in the scenarios link_exchange 0E:03 (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
LinkPick_LoadPhotoIndex::
    ld a, [wPhotoIndex]                           ; $500B


; ================================================================================================================
; LinkPick_PageTilesRight
; Page tab tiles for the page of A at $8DE0-$8DFF: one from `Gfx_13_5830_PhotoPicker_LoadPageTabsFor` by A AND
; $18, one from `Gfx_13_5800_Mode0F_State00_Init` by A AND $20.
; -- cross-references, generated from the code --
; Called by: LinkPick_PageTurnNext, LinkPick_PageTurnPrev
; Calls: Vram_CopyFromBank
; ================================================================================================================
; C: L3 pass: executed in BGB in the scenarios link_exchange 0E:03 (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
LinkPick_PageTilesRight::
    ; The first tile.
    push af                                       ; $500E
    and $18                                       ; $500F
    sla a                                         ; $5011
    ld c, a                                       ; $5013
    ld b, $00                                     ; $5014
    ld hl, Gfx_13_5830_PhotoPicker_LoadPageTabsFor ; $5016
    add hl, bc                                    ; $5019
    ld a, BANK(Gfx_13_5830_PhotoPicker_LoadPageTabsFor) ; $501A
    ld de, $8df0                                  ; $501C
    ld bc, $0010                                  ; $501F
    call Vram_CopyFromBank                        ; $5022

    ; The second one: the last page looks different.
    pop af                                        ; $5025
    and $20                                       ; $5026
    srl a                                         ; $5028
    ld c, a                                       ; $502A
    ld b, $00                                     ; $502B
    ld hl, Gfx_13_5800_Mode0F_State00_Init        ; $502D
    add hl, bc                                    ; $5030
    ld a, BANK(Gfx_13_5800_Mode0F_State00_Init)   ; $5031
    ld de, $8de0                                  ; $5033
    ld bc, $0010                                  ; $5036
    call Vram_CopyFromBank                        ; $5039
    ret                                           ; $503C



; ================================================================================================================
; Unused_LinkPick_LoadPhotoIndexB
; Never run (no caller in the code; kept as code, tagged unused): Entry of arbitrary address (README 16.14). (I)
; -- cross-references, generated from the code --
; Reads: wPhotoIndex
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: entry of arbitrary address (README 16.14)
Unused_LinkPick_LoadPhotoIndexB::
    ld a, [wPhotoIndex]                           ; $503D


; ================================================================================================================
; LinkPick_PageTilesLeft
; The same two page tab tiles at $8EC0-$8EDF, the tabs shown during a page turn.
; -- cross-references, generated from the code --
; Called by: LinkPick_PageTurnNext, LinkPick_PageTurnPrev
; Calls: Vram_CopyFromBank
; ================================================================================================================
; C: L3 pass: no organic run reached it (BGB replays, BGB scenarios, core organic runs); C from the code: loads the
; two page-tab tiles of the left page from 13:5800 / 13:5830 (LinkPick_PageTurnNext / Prev)
LinkPick_PageTilesLeft::
    ; The first tile.
    push af                                       ; $5040
    and $18                                       ; $5041
    sla a                                         ; $5043
    ld c, a                                       ; $5045
    ld b, $00                                     ; $5046
    ld hl, Gfx_13_5830_PhotoPicker_LoadPageTabsFor ; $5048
    add hl, bc                                    ; $504B
    ld a, BANK(Gfx_13_5830_PhotoPicker_LoadPageTabsFor) ; $504C
    ld de, $8ed0                                  ; $504E
    ld bc, $0010                                  ; $5051
    call Vram_CopyFromBank                        ; $5054

    ; The second one: the last page looks different.
    pop af                                        ; $5057
    and $20                                       ; $5058
    srl a                                         ; $505A
    ld c, a                                       ; $505C
    ld b, $00                                     ; $505D
    ld hl, Gfx_13_5800_Mode0F_State00_Init        ; $505F
    add hl, bc                                    ; $5062
    ld a, BANK(Gfx_13_5800_Mode0F_State00_Init)   ; $5063
    ld de, $8ec0                                  ; $5065
    ld bc, $0010                                  ; $5068
    call Vram_CopyFromBank                        ; $506B
    ret                                           ; $506E



; ================================================================================================================
; LinkPick_PageTurnNext
; Page forward: six frames of map rows ($9840, $200 bytes each) from the album picker's page-turn maps, the new
; page asked for (receiver) and its thumbnails loaded between the first two, the tabs updated before the last.
; -- cross-references, generated from the code --
; Called by: LinkPick_Navigate
; Calls: LinkPick_LoadPageThumbs, LinkPick_PageTilesLeft, LinkPick_PageTilesRight, LinkPick_RequestRemotePage,
;     Vram_CopyFromBank
; Reads: wPickerCursorTarget
; ================================================================================================================
; C
LinkPick_PageTurnNext::
    ; The tab of the page that leaves; the first frame of the turn.
    ld a, [wPickerCursorTarget]                   ; $506F
    call LinkPick_PageTilesLeft                   ; $5072
    farcopy Vram_CopyFromBank, Map_27_4EB0_PhotoPicker_PageTransitionPrev, $9840, $0200 ; $5075

    ; The next page is asked for and loaded under the turning one.
    rst Rst08_WaitVBlank                          ; $5083
    ld a, [wPickerCursorTarget]                   ; $5084
    call LinkPick_RequestRemotePage               ; $5087
    ld a, [wPickerCursorTarget]                   ; $508A
    call LinkPick_LoadPageThumbs                  ; $508D
    rst Rst08_WaitVBlank                          ; $5090

    ; Four more frames.
    farcopy Vram_CopyFromBank, Map_27_4CB0_PhotoPicker_PageTransitionPrev, $9840, $0200 ; $5091
    rst Rst08_WaitVBlank                          ; $509F
    farcopy Vram_CopyFromBank, Map_27_52B0_PhotoPicker_PageTransitionPrev, $9840, $0200 ; $50A0
    rst Rst08_WaitVBlank                          ; $50AE
    farcopy Vram_CopyFromBank, Map_1E_7E00_PhotoPicker_PageTransitionPrev, $9840, $0200 ; $50AF
    rst Rst08_WaitVBlank                          ; $50BD

    ; The tab of the new page, then the flat page again.
    farcopy Vram_CopyFromBank, Map_27_50B0_PhotoPicker_PageTransitionPrev, $9840, $0200 ; $50BE
    rst Rst08_WaitVBlank                          ; $50CC
    ld a, [wPickerCursorTarget]                   ; $50CD
    call LinkPick_PageTilesRight                  ; $50D0
    farcopy Vram_CopyFromBank, Map_24_5500_PhotoPicker_PageTransitionPrev, $9840, $0200 ; $50D3
    rst Rst08_WaitVBlank                          ; $50E1
    ret                                           ; $50E2



; ================================================================================================================
; LinkPick_PageTurnPrev
; Page back: the same frames in the other order, the new page asked for and loaded before the last.
; -- cross-references, generated from the code --
; Called by: LinkPick_Navigate
; Calls: LinkPick_LoadPageThumbs, LinkPick_PageTilesLeft, LinkPick_PageTilesRight, LinkPick_RequestRemotePage,
;     Vram_CopyFromBank
; Reads: wPickerCursorTarget
; ================================================================================================================
; C
LinkPick_PageTurnPrev::
    ; Both tabs; the first frame of the turn, backwards.
    ld a, [wPickerCursorTarget]                   ; $50E3
    call LinkPick_PageTilesLeft                   ; $50E6
    farcopy Vram_CopyFromBank, Map_27_50B0_PhotoPicker_PageTransitionPrev, $9840, $0200 ; $50E9
    rst Rst08_WaitVBlank                          ; $50F7
    ld a, [wPickerCursorTarget]                   ; $50F8
    call LinkPick_PageTilesRight                  ; $50FB

    ; Three more frames.
    farcopy Vram_CopyFromBank, Map_1E_7E00_PhotoPicker_PageTransitionPrev, $9840, $0200 ; $50FE
    rst Rst08_WaitVBlank                          ; $510C
    farcopy Vram_CopyFromBank, Map_27_52B0_PhotoPicker_PageTransitionPrev, $9840, $0200 ; $510D
    rst Rst08_WaitVBlank                          ; $511B
    farcopy Vram_CopyFromBank, Map_27_4CB0_PhotoPicker_PageTransitionPrev, $9840, $0200 ; $511C
    rst Rst08_WaitVBlank                          ; $512A

    ; The last one, then the page is asked for and loaded.
    farcopy Vram_CopyFromBank, Map_27_4EB0_PhotoPicker_PageTransitionPrev, $9840, $0200 ; $512B
    rst Rst08_WaitVBlank                          ; $5139
    ld a, [wPickerCursorTarget]                   ; $513A
    call LinkPick_RequestRemotePage               ; $513D
    ld a, [wPickerCursorTarget]                   ; $5140
    call LinkPick_LoadPageThumbs                  ; $5143
    rst Rst08_WaitVBlank                          ; $5146

    ; The flat page again.
    farcopy Vram_CopyFromBank, Map_24_5500_PhotoPicker_PageTransitionPrev, $9840, $0200 ; $5147
    rst Rst08_WaitVBlank                          ; $5155
    ret                                           ; $5156



; ================================================================================================================
; LinkPick_NoPhotoHere
; Carry when `wPhotoIndex` >= `wLinkPickCount` (no photo at the cursor).
; -- cross-references, generated from the code --
; Called by: LinkPick_Navigate, LinkPick_Substate0_Init, LinkPick_Substate1_Browse
; Reads: wPhotoIndex
; Takes the address of: wLinkPickCount
; ================================================================================================================
; C: carry when photo_index >= link_pick_count
LinkPick_NoPhotoHere::
    ld a, [wPhotoIndex]                           ; $5157
    ld hl, wLinkPickCount                         ; $515A
    cp [hl]                                       ; $515D
    ccf                                           ; $515E
    ret                                           ; $515F



; ================================================================================================================
; LinkPick_ThumbBufferAddress
; HL = $C000 + (A AND 7) x $100, A = 0 (WRAM): the thumbnail of A in the buffer of the current page, which the
; link fills on a receiver.
; -- cross-references, generated from the code --
; Called by: LinkPick_LoadBigThumb, LinkPick_LoadPageThumbs, LinkPick_LoadThumbOfCursor
; ================================================================================================================
; C: H = $C0 + (A and 7). L3 pass: executed in BGB in the scenarios link_exchange 0E:03
; (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
LinkPick_ThumbBufferAddress::
    and $07                                       ; $5160
    add $c0                                       ; $5162
    ld h, a                                       ; $5164
    ld l, $00                                     ; $5165
    xor a                                         ; $5167
    ret                                           ; $5168



; ================================================================================================================
; LinkPick_RequestRemotePage
; The page of photo A: a sender loads it from its own album (`Album_LoadThumbPage_Far`); a receiver asks the peer
; ($80 + A / 8, `Link_QueuePageRequest`) and waits frame by frame for `wLnkHalfDone` with a deadline of 180 frames
; (docs §14.10: real cameras answer 2.2-5.8 frames before it); at the deadline, state $12 (result screen; no
; message is set here).
; -- cross-references, generated from the code --
; Called by: LinkPick_PageTurnNext, LinkPick_PageTurnPrev, LinkPick_Substate0_Init
; Calls: Album_LoadThumbPage_Far, Link_QueuePageRequest, Link_TimeoutTick
; Reads: wLnkHalfDone, wSavedDc52
; Writes: hFarcallAArg, wLinkTimeout, wLnkSlot
; ================================================================================================================
; C: asks the peer for a page of thumbnails (Link_QueuePageRequest)
LinkPick_RequestRemotePage::
    push af                                       ; $5169
    ld a, [wSavedDc52]                            ; $516A
    and a                                         ; $516D
    jr nz, jr_007_517c                            ; $516E

    ; This camera sends: the page is in its own album.
    pop af                                        ; $5170
    ldh [hFarcallAArg], a                         ; $5171
    farcall Album_LoadThumbPage_Far               ; $5173
    ret                                           ; $517B


    ; It receives: the page number is A / 8.
jr_007_517c:
    pop af                                        ; $517C
    srl a                                         ; $517D
    srl a                                         ; $517F
    srl a                                         ; $5181
    ld [wLnkSlot], a                              ; $5183

    ; The request, with a deadline of 180 frames.
    call Link_QueuePageRequest                    ; $5186
    ld a, $b4                                     ; $5189
    ld [wLinkTimeout], a                          ; $518B
    xor a                                         ; $518E
    ld [wLinkTimeout + $1], a                     ; $518F

jr_007_5192:
    ldh [hFarcallAArg], a                         ; $5192
    farcall Link_TimeoutTick                      ; $5194
    jr nz, jr_007_51a4                            ; $519C

    ; The deadline is over: the error message.
    set_state STATE_0E_RESULT_PREPARE             ; $519E
    ret                                           ; $51A3


    ; One frame, until the page is there.
jr_007_51a4:
    rst Rst08_WaitVBlank                          ; $51A4
    ld a, [wLnkHalfDone]                          ; $51A5
    and a                                         ; $51A8
    jr z, jr_007_5192                             ; $51A9

    ret                                           ; $51AB



; ================================================================================================================
; Mode02_ViewMenu
; Mode $02, the VIEW menu: Left the album (mode $0A), Right the SHOW menu (mode $0B), over the animated face
; picture whose frames run forward or backward with the choice; Up / Down held speed it up or slow it down. B: the
; main menu. Dispatches on `wState`.
; -- cross-references, generated from the code --
; Reads: wState
; Listed in: Mode_Table
; ================================================================================================================
; C: mode 2 VIEW menu: Left/Right choice -> album grid (mode 0A) or slide-show menu (mode 0B)
Mode02_ViewMenu::
    ld a, [wState]                                ; $51AC
    rst Rst18_JumpTable                           ; $51AF


; ================================================================================================================
; Mode02_StateTable
; -- cross-references, generated from the code --
; Data: 6 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: 3 states, rst $18 table of mode $02
Mode02_StateTable::
    dw Mode02_State00_Init
    dw Mode02_State01_Choose
    dw Mode02_State02_Leave


; ================================================================================================================
; Mode02_State00_Init
; VIEW menu state 0: loads the menu (tiles of bank $13, map of bank $26).
; -- cross-references, generated from the code --
; Calls: Mem_CopyFromBank, Pal_FadeIn
; Writes: hLcdcShadow, hLycShadowSplit1, hScxShadow, hScyShadow, hSplit2Line, hStatHandlerIndex, wBgAnimFrame,
;     wBgAnimMask (+ 1 more)
; Takes the address of: hStatShadow
; Listed in: Mode02_StateTable
; ================================================================================================================
; C
Mode02_State00_Init::
    ; Display, palettes, scroll, picture 0 of the face.
    ld a, LCDCF_WIN9C00 | LCDCF_OBJON | LCDCF_BGON ; $51B6
    ldh [hLcdcShadow], a                          ; $51B8
    ld a, DMGPAL_0123_NORMAL                      ; $51BA
    ld [wPaletteTarget], a                        ; $51BC
    ld [wPaletteTarget + $1], a                   ; $51BF
    ld a, $d2                                     ; $51C2
    ld [wPaletteTarget + $2], a                   ; $51C4
    xor a                                         ; $51C7
    ldh [hScxShadow], a                           ; $51C8
    ldh [hScyShadow], a                           ; $51CA
    ld [wBgAnimFrame], a                          ; $51CC

    ; Tiles and map.
    ld a, $07                                     ; $51CF
    ld [wBgAnimMask], a                           ; $51D1
    farcopy Mem_CopyFromBank, Gfx_13_4000_Mode02_State00_Init, $9000, $0800 ; $51D4
    farcopy Mem_CopyFromBank, Gfx_13_4800_Mode02_State00_Init, $8800, $0800 ; $51E2
    farcopy Mem_CopyFromBank, Gfx_13_5000_Mode02_State00_Init, $8000, $0800 ; $51F0
    farcopy Mem_CopyFromBank, Map_26_5580_Mode02_State00_Init, $9800, $02c0 ; $51FE

    ; The raster split at line $50.
    ld a, $50                                     ; $520C
    ldh [hLycShadowSplit1], a                     ; $520E
    ldh [hSplit2Line], a                          ; $5210
    ld hl, hStatShadow                            ; $5212
    set 6, [hl]                                   ; $5215
    ld hl, rIE                                    ; $5217
    set 1, [hl]                                   ; $521A
    ld a, $01                                     ; $521C
    ldh [hStatHandlerIndex], a                    ; $521E

    ; The LCD on, the music.
    screen_on                                     ; $5220
    play_music MUSIC_VIEW_MENU                    ; $5229
    call Pal_FadeIn                               ; $5230
    next_state                                    ; $5233
    ret                                           ; $5237



; ================================================================================================================
; Mode02_State01_Choose
; VIEW menu state 1: the background animation, Left / Right, the cursor; A or B ends (`wAbResult`).
; -- cross-references, generated from the code --
; Calls: Snd_Sfx1, ViewMenu_AnimateBackground, ViewMenu_DrawCursor, ViewMenu_ReadChoice
; Reads: hKeysNew
; Writes: wAbResult
; Listed in: Mode02_StateTable
; ================================================================================================================
; C
Mode02_State01_Choose::
    ; Until A or B.
    call ViewMenu_AnimateBackground               ; $5238
    call ViewMenu_ReadChoice                      ; $523B
    call ViewMenu_DrawCursor                      ; $523E
    ldh a, [hKeysNew]                             ; $5241
    and PADF_A | PADF_B                           ; $5243
    ret z                                         ; $5245

    ; The key, kept for the next state, with its sound.
    ld [wAbResult], a                             ; $5246
    push af                                       ; $5249
    bit 0, a                                      ; $524A
    ld a, SFX1_CHOOSE_C                           ; $524C
    call nz, Snd_Sfx1                             ; $524E
    pop af                                        ; $5251
    push af                                       ; $5252
    bit 1, a                                      ; $5253
    ld a, SFX1_KEY_B                              ; $5255
    call nz, Snd_Sfx1                             ; $5257
    pop af                                        ; $525A
    next_state                                    ; $525B
    ret                                           ; $525F



; ================================================================================================================
; Mode02_State02_Leave
; VIEW menu state 2: B: the main menu. A: the mode of `ViewMenu_TargetModeTbl`, and 24 frames with the chosen
; side's marker tiles ($FC / $FD) and its cursor before the screen goes off ($FF in the table would return to
; state 1).
; -- cross-references, generated from the code --
; Calls: Oam_HideUnused, ViewMenu_DrawCursorOnce, Vram_WriteByteSafe
; Reads: wAbResult, wYesnoH
; Writes: wMode
; Takes the address of: wState
; Listed in: Mode02_StateTable
; ================================================================================================================
; C: mode := table 07:52E5 [choice]
Mode02_State02_Leave::
    ; B: the main menu.
    ld a, [wAbResult]                             ; $5260
    bit 0, a                                      ; $5263
    jr nz, jr_007_5282                            ; $5265

    screen_off                                    ; $5267
    stat_irq_off                                  ; $526D
    ld a, MODE_MAIN_MENU                          ; $5277
    ld [wMode], a                                 ; $5279
    set_state STATE_00_INIT                       ; $527C
    ret                                           ; $5281


jr_007_5282:
    ld a, [wYesnoH]                               ; $5282
    ld e, a                                       ; $5285
    ld d, $00                                     ; $5286

    ; A: the side's mode ($FF: back to the menu state).
    ld hl, ViewMenu_TargetModeTbl                 ; $5288
    add hl, de                                    ; $528B
    ld a, [hl]                                    ; $528C
    cp MODE_NONE                                  ; $528D
    jr nz, jr_007_5296                            ; $528F

    ld hl, wState                                 ; $5291
    dec [hl]                                      ; $5294
    ret                                           ; $5295


jr_007_5296:
    ld [wMode], a                                 ; $5296
    set_state STATE_02_INIT                       ; $5299

    ; 24 frames with the chosen side's marker tiles ($FC / $FD) and cursor, then the screen off.
    ld b, $18                                     ; $529E

jr_007_52a0:
    push bc                                       ; $52A0
    call ViewMenu_DrawCursorOnce                  ; $52A1
    ld a, [wYesnoH]                               ; $52A4
    and a                                         ; $52A7
    jr nz, jr_007_52bc                            ; $52A8

    ld a, $fc                                     ; $52AA
    ld hl, $98e1                                  ; $52AC
    call Vram_WriteByteSafe                       ; $52AF
    ld a, $fd                                     ; $52B2
    ld hl, $98e2                                  ; $52B4
    call Vram_WriteByteSafe                       ; $52B7
    jr jr_007_52cc                                ; $52BA

jr_007_52bc:
    ld a, $fc                                     ; $52BC
    ld hl, $98f1                                  ; $52BE
    call Vram_WriteByteSafe                       ; $52C1
    ld a, $fd                                     ; $52C4
    ld hl, $98f2                                  ; $52C6
    call Vram_WriteByteSafe                       ; $52C9

jr_007_52cc:
    call Oam_HideUnused                           ; $52CC
    rst Rst08_WaitVBlank                          ; $52CF
    pop bc                                        ; $52D0
    dec b                                         ; $52D1
    jr nz, jr_007_52a0                            ; $52D2

    screen_off                                    ; $52D4
    stat_irq_off                                  ; $52DA
    ret                                           ; $52E4



; ================================================================================================================
; ViewMenu_TargetModeTbl
; The modes of the two choices: $0A (the album), $0B (the SHOW menu).
; -- cross-references, generated from the code --
; Data: 2 bytes
; Shown on: mode $02 state $02 (VIEW menu - leave)
; Address taken by: Mode02_State02_Leave
; ================================================================================================================
; C: $0A; $0B
ViewMenu_TargetModeTbl::
    db MODE_ALBUM_VIEW, MODE_SHOW_MENU


; ================================================================================================================
; ViewMenu_ReadChoice
; Left: choice 0, Right: choice 1 (`wYesnoH`), a sound on a change. The animation speed from the keys held: Up
; every 4 frames, Down every 16, else every 8 (`wBgAnimMask`).
; -- cross-references, generated from the code --
; Called by: Mode02_State01_Choose
; Reads: hKeysHeld, hKeysNew
; Writes: wBgAnimMask
; Takes the address of: wYesnoH
; ================================================================================================================
; C: Left/Right toggles D5EC
ViewMenu_ReadChoice::
    ; Left: choice 0. Right: choice 1.
    ldh a, [hKeysNew]                             ; $52E7
    bit PADB_LEFT, a                              ; $52E9
    jr z, jr_007_52f0                             ; $52EB

    xor a                                         ; $52ED
    jr jr_007_52f6                                ; $52EE

jr_007_52f0:
    bit 4, a                                      ; $52F0
    jr z, jr_007_5304                             ; $52F2

    ld a, $01                                     ; $52F4

    ; A sound only on a change.
jr_007_52f6:
    ld hl, wYesnoH                                ; $52F6
    cp [hl]                                       ; $52F9
    jr z, jr_007_5304                             ; $52FA

    ld [hl], a                                    ; $52FC
    play_sfx1 SFX1_CURSOR_MOVE                    ; $52FD

    ; The speed of the face: a mask on the frame counter.
jr_007_5304:
    ldh a, [hKeysHeld]                            ; $5304
    ld b, a                                       ; $5306
    ld a, $07                                     ; $5307
    bit 6, b                                      ; $5309
    jr z, jr_007_5311                             ; $530B

    ld a, $03                                     ; $530D
    jr jr_007_5317                                ; $530F

jr_007_5311:
    bit 7, b                                      ; $5311
    jr z, jr_007_5317                             ; $5313

    ld a, $0f                                     ; $5315

jr_007_5317:
    ld [wBgAnimMask], a                           ; $5317
    ret                                           ; $531A



; ================================================================================================================
; ViewMenu_DrawCursor
; The cursor at the choice's position (`ViewMenu_DrawCursor_Tbl5340`), one of 4 frames every 8 frames.
; -- cross-references, generated from the code --
; Called by: Mode02_State01_Choose
; Calls: Oam_AddMeta_B02_5272
; Reads: hFrameCounter, wYesnoH
; ================================================================================================================
; C
ViewMenu_DrawCursor::
    ; The place of the choice; one picture every 8 frames.
    ld a, [wYesnoH]                               ; $531B
    sla a                                         ; $531E
    ld c, a                                       ; $5320
    ld b, $00                                     ; $5321
    ld hl, ViewMenu_DrawCursor_Tbl5340            ; $5323
    add hl, bc                                    ; $5326
    ld c, [hl]                                    ; $5327
    inc hl                                        ; $5328
    ld b, [hl]                                    ; $5329
    ldh a, [hFrameCounter]                        ; $532A
    srl a                                         ; $532C
    srl a                                         ; $532E
    srl a                                         ; $5330
    and $03                                       ; $5332
    ld e, a                                       ; $5334
    ld d, $00                                     ; $5335
    ld hl, ViewMenu_DrawCursor_PtrTbl5344         ; $5337
    add hl, de                                    ; $533A
    ld a, [hl]                                    ; $533B
    call Oam_AddMeta_B02_5272                     ; $533C
    ret                                           ; $533F



; ================================================================================================================
; ViewMenu_DrawCursor_Tbl5340
; -- cross-references, generated from the code --
; Data: 4 bytes
; Shown on: mode $02 state $01 (VIEW menu - choose)
; Address taken by: ViewMenu_DrawCursor
; ================================================================================================================
; C: auto: 4 bytes, bytes; referenced by ViewMenu_DrawCursor. L3 pass: read in BGB in 35 replay(s) of the organic
; corpus, modes 02 (roms/jp_rev_a/experiments/l3_names/)
ViewMenu_DrawCursor_Tbl5340::
    db $54, $09, $54, $89


; ================================================================================================================
; ViewMenu_DrawCursor_PtrTbl5344
; -- cross-references, generated from the code --
; Data: 4 bytes
; Shown on: mode $02 state $01 (VIEW menu - choose)
; Address taken by: ViewMenu_DrawCursor
; ================================================================================================================
; C: auto: 4 bytes, word table; referenced by ViewMenu_DrawCursor. L3 pass: read in BGB in 35 replay(s) of the organic
; corpus, modes 02 (roms/jp_rev_a/experiments/l3_names/)
ViewMenu_DrawCursor_PtrTbl5344::
    dw $7577
    dw $7578


; ================================================================================================================
; ViewMenu_DrawCursorOnce
; VIEW menu: the cursor, once, when leaving.
; -- cross-references, generated from the code --
; Called by: Mode02_State02_Leave
; Calls: Oam_AddMeta_B02_5272
; Reads: wYesnoH
; ================================================================================================================
; C: L3 pass: executed in BGB in 33 replay(s) of the organic corpus, modes 0A (roms/jp_rev_a/experiments/l3_names/)
ViewMenu_DrawCursorOnce::
    ; The chosen cursor.
    ld a, [wYesnoH]                               ; $5348
    sla a                                         ; $534B
    ld c, a                                       ; $534D
    ld b, $00                                     ; $534E
    ld hl, ViewMenu_DrawCursorOnce_Tbl5365        ; $5350
    add hl, bc                                    ; $5353
    ld c, [hl]                                    ; $5354
    inc hl                                        ; $5355
    ld b, [hl]                                    ; $5356
    ld a, $76                                     ; $5357
    call Oam_AddMeta_B02_5272                     ; $5359

    ; A second sprite beside it, at line $50.
    dec b                                         ; $535C
    ld c, $50                                     ; $535D
    ld a, $79                                     ; $535F
    call Oam_AddMeta_B02_5272                     ; $5361
    ret                                           ; $5364



; ================================================================================================================
; ViewMenu_DrawCursorOnce_Tbl5365
; -- cross-references, generated from the code --
; Data: 4 bytes
; Shown on: mode $02 state $02 (VIEW menu - leave)
; Address taken by: ViewMenu_DrawCursorOnce
; ================================================================================================================
; C: auto: 4 bytes, bytes; referenced by ViewMenu_DrawCursorOnce. L3 pass: read in BGB in 33 replay(s) of the organic
; corpus, modes 0A (roms/jp_rev_a/experiments/l3_names/)
ViewMenu_DrawCursorOnce_Tbl5365::
    db $53, $09, $53, $89


; ================================================================================================================
; ViewMenu_AnimateBackground
; On the frames allowed by `wBgAnimMask`, the next of the 8 frames of the face picture (forward for choice 0,
; backward for choice 1): its 12 map rows ($180 bytes) to $9840.
; -- cross-references, generated from the code --
; Called by: Mode02_State01_Choose
; Calls: Vram_CopyFromBank
; Reads: hFrameCounter, wBgAnimFrame, wYesnoH
; Writes: wBgAnimFrame
; Takes the address of: wBgAnimMask
; ================================================================================================================
; C: speed set at 07:5304 from Up/Down (README 16.18)
ViewMenu_AnimateBackground::
    ; Not on every frame: the mask is the speed.
    ldh a, [hFrameCounter]                        ; $5369
    ld hl, wBgAnimMask                            ; $536B
    and [hl]                                      ; $536E
    ret nz                                        ; $536F

    ld a, [wYesnoH]                               ; $5370
    and a                                         ; $5373
    jr nz, jr_007_5381                            ; $5374

    ; Choice 0: forward.
    ld a, [wBgAnimFrame]                          ; $5376
    inc a                                         ; $5379
    and $07                                       ; $537A
    ld [wBgAnimFrame], a                          ; $537C
    jr jr_007_538a                                ; $537F

    ; Choice 1: backward.
jr_007_5381:
    ld a, [wBgAnimFrame]                          ; $5381
    dec a                                         ; $5384
    and $07                                       ; $5385
    ld [wBgAnimFrame], a                          ; $5387

    ; The map of this picture.
jr_007_538a:
    ld c, a                                       ; $538A
    sla a                                         ; $538B
    add c                                         ; $538D
    ld c, a                                       ; $538E
    ld b, $00                                     ; $538F
    ld hl, ViewMenu_AnimateBackground_Map53A6     ; $5391
    add hl, bc                                    ; $5394
    ld c, [hl]                                    ; $5395
    inc hl                                        ; $5396
    ld b, [hl]                                    ; $5397
    inc hl                                        ; $5398
    ld a, [hl]                                    ; $5399
    ld h, b                                       ; $539A
    ld l, c                                       ; $539B
    ld de, $9840                                  ; $539C
    ld bc, $0180                                  ; $539F
    call Vram_CopyFromBank                        ; $53A2
    ret                                           ; $53A5



; ================================================================================================================
; ViewMenu_AnimateBackground_Map53A6
; -- cross-references, generated from the code --
; Data: 24 bytes
; Shown on: mode $02 state $01 (VIEW menu - choose)
; Address taken by: ViewMenu_AnimateBackground
; ================================================================================================================
; C: auto: 24 bytes, tile map; referenced by ViewMenu_AnimateBackground. L3 pass: read in BGB in 35 replay(s) of the
; organic corpus, modes 02 (roms/jp_rev_a/experiments/l3_names/)
ViewMenu_AnimateBackground_Map53A6::
    dwb Src_26_55C0_Tbl53A6_0
    dwb Src_27_63F0_Tbl53A6_1
    dwb Src_27_6570_Tbl53A6_2
    dwb Src_23_7E80_Tbl53A6_3
    dwb Src_19_7E60_Tbl53A6_4
    dwb Src_27_66F0_Tbl53A6_5
    dwb Src_27_6270_Tbl53A6_6
    dwb Src_27_60F0_Tbl53A6_7


; ================================================================================================================
; Mode03_SpecialMenu
; Mode $03, the SPECIAL menu: Up the hot-spot editor (mode $1A), Down COMPOSE (mode $17); B the main menu.
; Dispatches on `wState`.
; -- cross-references, generated from the code --
; Reads: wState
; Listed in: Mode_Table
; ================================================================================================================
; C: mode 3 Special menu: vertical 2-way choice -> mode 1A or 17
Mode03_SpecialMenu::
    ld a, [wState]                                ; $53BE
    rst Rst18_JumpTable                           ; $53C1


; ================================================================================================================
; Mode03_StateTable
; -- cross-references, generated from the code --
; Data: 6 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: 3 states, rst $18 table of mode $03
Mode03_StateTable::
    dw Mode03_State00_Init
    dw Mode03_State01_Choose
    dw Mode03_State02_Leave


; ================================================================================================================
; Mode03_State00_Init
; SPECIAL menu state 0: loads the menu.
; -- cross-references, generated from the code --
; Calls: Mem_CopyFromBank, Pal_FadeIn, SpecialMenu_DrawCursor
; Writes: hLcdcShadow, hScxShadow, hScyShadow, wPaletteTarget
; Listed in: Mode03_StateTable
; ================================================================================================================
; C
Mode03_State00_Init::
    ; Display, palettes, scroll.
    ld a, LCDCF_WIN9C00 | LCDCF_OBJON | LCDCF_BGON ; $53C8
    ldh [hLcdcShadow], a                          ; $53CA
    ld a, DMGPAL_0123_NORMAL                      ; $53CC
    ld [wPaletteTarget], a                        ; $53CE
    ld a, $d2                                     ; $53D1
    ld [wPaletteTarget + $1], a                   ; $53D3
    ld [wPaletteTarget + $2], a                   ; $53D6
    xor a                                         ; $53D9
    ldh [hScxShadow], a                           ; $53DA
    ldh [hScyShadow], a                           ; $53DC

    ; Tiles and map.
    farcopy Mem_CopyFromBank, Gfx_12_7000_Mode03_State00_Init, $9000, $0800 ; $53DE
    farcopy Mem_CopyFromBank, Gfx_12_7800_Mode03_State00_Init, $8800, $0780 ; $53EC
    farcopy Mem_CopyFromBank, Map_23_64C0_Mode03_State00_Init, $9800, $0240 ; $53FA

    ; The LCD on, the music, the cursor.
    screen_on                                     ; $5408
    play_music MUSIC_SPECIAL_MENU                 ; $5411
    call SpecialMenu_DrawCursor                   ; $5418
    call Pal_FadeIn                               ; $541B
    next_state                                    ; $541E
    ret                                           ; $5422



; ================================================================================================================
; Mode03_State01_Choose
; SPECIAL menu state 1: Up / Down (with repeat), the cursor blinking every 16 frames; A or B ends.
; -- cross-references, generated from the code --
; Calls: Snd_Sfx1, SpecialMenu_DrawCursor, SpecialMenu_ReadChoice
; Reads: hFrameCounter, hKeysNew
; Writes: wAbResult
; Listed in: Mode03_StateTable
; ================================================================================================================
; C
Mode03_State01_Choose::
    ; The keys, and the blinking cursor.
    call SpecialMenu_ReadChoice                   ; $5423
    ldh a, [hFrameCounter]                        ; $5426
    bit 4, a                                      ; $5428
    call SpecialMenu_DrawCursor                   ; $542A
    ldh a, [hKeysNew]                             ; $542D
    and PADF_A | PADF_B                           ; $542F
    ret z                                         ; $5431

    ; A or B, kept for the next state, each with its sound.
    ld [wAbResult], a                             ; $5432
    push af                                       ; $5435
    bit 0, a                                      ; $5436
    ld a, SFX1_CHOOSE                             ; $5438
    call nz, Snd_Sfx1                             ; $543A
    pop af                                        ; $543D
    push af                                       ; $543E
    bit 1, a                                      ; $543F
    ld a, SFX1_KEY_B                              ; $5441
    call nz, Snd_Sfx1                             ; $5443
    pop af                                        ; $5446
    next_state                                    ; $5447
    ret                                           ; $544B



; ================================================================================================================
; Mode03_State02_Leave
; SPECIAL menu state 2: B: the main menu. A: the chosen mode, the cursor blinking 20 frames, screen off.
; -- cross-references, generated from the code --
; Calls: SpecialMenu_DrawCursor
; Reads: hFrameCounter, wAbResult, wYesnoV7
; Writes: wMode, wState
; Takes the address of: wState
; Listed in: Mode03_StateTable
; ================================================================================================================
; C
Mode03_State02_Leave::
    ld a, [wAbResult]                             ; $544C
    bit 0, a                                      ; $544F
    jr nz, jr_007_5464                            ; $5451

    ; B: the main menu.
    ld a, MODE_MAIN_MENU                          ; $5453
    ld [wMode], a                                 ; $5455
    set_state STATE_00_INIT                       ; $5458
    screen_off                                    ; $545D
    ret                                           ; $5463


    ; A: the mode of this choice.
jr_007_5464:
    ld a, [wYesnoV7]                              ; $5464
    ld e, a                                       ; $5467
    ld d, $00                                     ; $5468
    ld hl, SpecialMenu_TargetModeTbl              ; $546A
    add hl, de                                    ; $546D
    ld a, [hl]                                    ; $546E
    cp MODE_NONE                                  ; $546F
    jr nz, jr_007_5478                            ; $5471

    ; $FF: no mode here, back to the choice. The table has no such entry.
    ld hl, wState                                 ; $5473
    dec [hl]                                      ; $5476
    ret                                           ; $5477


jr_007_5478:
    ld [wMode], a                                 ; $5478
    xor a                                         ; $547B
    ld [wState], a                                ; $547C

    ; The cursor blinks for 20 frames.
    ld b, $14                                     ; $547F

jr_007_5481:
    push bc                                       ; $5481
    ldh a, [hFrameCounter]                        ; $5482
    bit 2, a                                      ; $5484
    call SpecialMenu_DrawCursor                   ; $5486
    rst Rst08_WaitVBlank                          ; $5489
    pop bc                                        ; $548A
    dec b                                         ; $548B
    jr nz, jr_007_5481                            ; $548C

    screen_off                                    ; $548E
    ret                                           ; $5494



; ================================================================================================================
; SpecialMenu_TargetModeTbl
; The modes of the two choices: $1A (hot spots), $17 (COMPOSE).
; -- cross-references, generated from the code --
; Data: 2 bytes
; Shown on: mode $03 state $02 (Special menu - leave)
; Address taken by: Mode03_State02_Leave
; ================================================================================================================
; C: $1A; $17
SpecialMenu_TargetModeTbl::
    db MODE_HOT_SPOT_EDITOR, MODE_SPLIT_FUSION


; ================================================================================================================
; SpecialMenu_ReadChoice
; Up: choice 0, Down: choice 1 (`wYesnoV7`, no wrap), with a sound.
; -- cross-references, generated from the code --
; Called by: Mode03_State01_Choose
; Reads: hKeysNewRepeat, wYesnoV7
; Writes: wYesnoV7
; ================================================================================================================
; C: Up/Down toggles D5FE
SpecialMenu_ReadChoice::
    ldh a, [hKeysNewRepeat]                       ; $5497
    ld b, a                                       ; $5499
    ld a, [wYesnoV7]                              ; $549A
    bit 6, b                                      ; $549D
    jr z, jr_007_54a6                             ; $549F

    ; Up: stops at 0.
    and a                                         ; $54A1
    ret z                                         ; $54A2

    dec a                                         ; $54A3
    jr jr_007_54ad                                ; $54A4

jr_007_54a6:
    bit 7, b                                      ; $54A6
    ret z                                         ; $54A8

    ; Down: stops at 1.
    cp $01                                        ; $54A9
    ret z                                         ; $54AB

    inc a                                         ; $54AC

jr_007_54ad:
    ld [wYesnoV7], a                              ; $54AD
    play_sfx1 SFX1_CURSOR_MOVE                    ; $54B0
    ret                                           ; $54B7



; ================================================================================================================
; SpecialMenu_DrawCursor
; SPECIAL menu: the cursor tiles.
; -- cross-references, generated from the code --
; Called by: Mode03_State00_Init, Mode03_State01_Choose, Mode03_State02_Leave
; Calls: Vram_CopyFromBank
; Reads: wYesnoV7
; ================================================================================================================
; C
SpecialMenu_DrawCursor::
    jr z, jr_007_54c9                             ; $54B8

    farcopy Vram_CopyFromBank, Map_23_67E0_SpecialMenu_DrawCursor, $9820, $00e0 ; $54BA
    ret                                           ; $54C8


jr_007_54c9:
    ld a, [wYesnoV7]                              ; $54C9
    and a                                         ; $54CC
    jr nz, jr_007_54de                            ; $54CD

    farcopy Vram_CopyFromBank, Map_23_64E0_SpecialMenu_DrawCursor, $9820, $00e0 ; $54CF
    ret                                           ; $54DD


jr_007_54de:
    farcopy Vram_CopyFromBank, Map_23_6700_SpecialMenu_DrawCursor, $9820, $00e0 ; $54DE
    ret                                           ; $54EC



; ================================================================================================================
; Mode07_ArcadeSpaceFever
; Mode $07, Space Fever II (PLAY): a vertical shoot-'em-up. Its first wave is the game menu: three targets, and
; the one shot down opens its game (enemy slot 0 BALL, 1 D.J., 2 RUN! RUN! RUN!, the third shifted while the best
; score is below 2,000, docs §16.4). Then waves 1-3 and a boss, in a loop. B in play blows up the ship; Start
; pauses (continue / quit); after a game over the same choice. Dispatches on `wState`.
; -- cross-references, generated from the code --
; Reads: wState
; Listed in: Mode_Table
; ================================================================================================================
; C: mode 7: Space Fever II (README 2.7)
Mode07_ArcadeSpaceFever::
    ld a, [wState]                                ; $54ED
    rst Rst18_JumpTable                           ; $54F0


; ================================================================================================================
; Mode07_StateTable
; -- cross-references, generated from the code --
; Data: 18 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: 9 states, rst $18 table of mode $07
Mode07_StateTable::
    dw Mode07_State00_Init
    dw Mode07_State01_Start
    dw Mode07_State02_Play
    dw Mode07_State03_GameOverMenu
    dw Mode07_State04_PauseMenu
    dw Mode07_State05_GotoDj
    dw Mode07_State06_GotoBall
    dw Mode07_State07_GotoRun
    dw Mode07_State08_Leave


; ================================================================================================================
; Mode07_State00_Init
; Space Fever state 0: score 0, wave state 0, the counters (best score) loaded, the Game Face tiles, the score
; drawn; fade in.
; -- cross-references, generated from the code --
; Calls: Counters_Load_Far, GameFace_LoadTiles_Far, Mem_CopyFromBank, Pal_FadeIn, SpaceFever_AddScore
; Writes: hFarcallAArg, hLcdcShadow, hScxShadow, hScyShadow, wPaletteTarget, wShootScoreBcd, wShootWaveState
; Listed in: Mode07_StateTable
; ================================================================================================================
; C: score and wave reset; far call
Mode07_State00_Init::
    ; Display, palettes.
    ld a, LCDCF_WIN9C00 | LCDCF_OBJ16 | LCDCF_OBJON | LCDCF_BGON ; $5503
    ldh [hLcdcShadow], a                          ; $5505
    ld a, DMGPAL_0123_NORMAL                      ; $5507
    ld [wPaletteTarget], a                        ; $5509
    ld [wPaletteTarget + $1], a                   ; $550C
    ld [wPaletteTarget + $2], a                   ; $550F

    ; Scroll, score and wave at 0; the best score.
    xor a                                         ; $5512
    ldh [hScxShadow], a                           ; $5513
    ldh [hScyShadow], a                           ; $5515
    ld [wShootScoreBcd], a                        ; $5517
    ld [wShootScoreBcd + $1], a                   ; $551A
    ld [wShootScoreBcd + $2], a                   ; $551D
    ld [wShootScoreBcd + $3], a                   ; $5520
    ld [wShootWaveState], a                       ; $5523
    ldh [hFarcallAArg], a                         ; $5526

    ; Tiles and map; the Game Face.
    farcall Counters_Load_Far                     ; $5528
    farcopy Mem_CopyFromBank, Gfx_21_4000_Mode07_State00_Init, $9000, $0800 ; $5530
    farcopy Mem_CopyFromBank, Gfx_21_4800_Mode07_State00_Init, $8800, $0400 ; $553E
    farcopy Mem_CopyFromBank, Map_25_55C0_Mode07_State00_Init, $9800, $0240 ; $554C
    ldh [hFarcallAArg], a                         ; $555A
    farcall GameFace_LoadTiles_Far                ; $555C

    ; The LCD on, the score.
    screen_on                                     ; $5564
    xor a                                         ; $556D
    call SpaceFever_AddScore                      ; $556E
    call Pal_FadeIn                               ; $5571
    next_state                                    ; $5574
    ret                                           ; $5578



; ================================================================================================================
; Mode07_State01_Start
; Space Fever state 1, a new game: the start music, the game reset, the HUD; 100 frames of stars (B leaves at
; once, state 8), then the choice text cleared: state 2.
; -- cross-references, generated from the code --
; Calls: Anim_ClearSlots, Oam_HideUnused, SpaceFever_AddScore, SpaceFever_DrawChoiceText, SpaceFever_LoadHudTiles,
;     SpaceFever_ResetGame, SpaceFever_UpdateStars
; Reads: hKeysNew, wShootWaveState
; Writes: wShootWaveState
; Listed in: Mode07_StateTable
; ================================================================================================================
; C: music $31; field and sprites reset
Mode07_State01_Start::
    ; The start music; everything reset.
    play_music MUSIC_SPACE_FEVER_START            ; $5579
    call SpaceFever_ResetGame                     ; $5580
    xor a                                         ; $5583
    call SpaceFever_AddScore                      ; $5584
    ld a, [wShootWaveState]                       ; $5587
    ld a, $00                                     ; $558A
    ld [wShootWaveState], a                       ; $558C

    ; 100 frames of stars before the game.
    call Anim_ClearSlots                          ; $558F
    call SpaceFever_LoadHudTiles                  ; $5592
    ld b, $64                                     ; $5595

jr_007_5597:
    ldh a, [hKeysNew]                             ; $5597
    bit PADB_B, a                                 ; $5599
    jr nz, jr_007_55b4                            ; $559B

    push bc                                       ; $559D
    call SpaceFever_UpdateStars                   ; $559E
    call Oam_HideUnused                           ; $55A1
    rst Rst08_WaitVBlank                          ; $55A4
    pop bc                                        ; $55A5
    dec b                                         ; $55A6
    jr nz, jr_007_5597                            ; $55A7

    ; On with the game.
    call SpaceFever_DrawChoiceText                ; $55A9
    call SpaceFever_UpdateStars                   ; $55AC
    next_state                                    ; $55AF
    ret                                           ; $55B3


    ; B: out.
jr_007_55b4:
    set_state STATE_07_LEAVE                      ; $55B4
    ret                                           ; $55B9



; ================================================================================================================
; Mode07_State02_Play
; Space Fever state 2, one frame: the ship (Left / Right), its shots, the hit flash, the wave
; (`SpaceFever_WaveStep`), the collisions (boss or waves) and the stars. Start (not while the boss is dying) opens
; the pause menu with the best score (state 4); B blows up the ship (the death jingle); when the ship's death
; animation ends (frame $0B; with the boss, after its own end), the game-over menu (state 3).
; -- cross-references, generated from the code --
; Calls: Oam_HideUnused, SpaceFever_Collide_Boss, SpaceFever_Collide_Waves, SpaceFever_DrawBestHud,
;     SpaceFever_DrawGameOverHud, SpaceFever_DrawHitFlash, SpaceFever_DrawPlayer, SpaceFever_DrawShots (+ 4 more)
; Reads: hKeysNew, wShootWaveState, wSpriteAnimFrame
; Writes: wShootChoice, wShootChoiceBob, wShootPlayerDied, wSpriteAnimFrame, wSpriteAnimTick
; Listed in: Mode07_StateTable
; ================================================================================================================
; C: player; shot; wave; stars; hit by enemy -> state 3
Mode07_State02_Play::
    ; The ship, its shots, the flash, the wave, the collisions, the stars.
    call SpaceFever_MovePlayer                    ; $55BA
    call SpaceFever_DrawPlayer                    ; $55BD
    ld a, [wSpriteAnimFrame]                      ; $55C0
    cp $02                                        ; $55C3
    call c, SpaceFever_FireShots                  ; $55C5
    call SpaceFever_DrawShots                     ; $55C8
    call SpaceFever_DrawHitFlash                  ; $55CB
    call SpaceFever_WaveStep                      ; $55CE
    ld a, [wShootWaveState]                       ; $55D1
    cp $09                                        ; $55D4
    jr nz, jr_007_55dd                            ; $55D6

    call SpaceFever_Collide_Boss                  ; $55D8
    jr jr_007_55e3                                ; $55DB

jr_007_55dd:
    call SpaceFever_Collide_Waves                 ; $55DD
    call SpaceFever_UpdateStars                   ; $55E0

    ; Start: the pause menu (not during the boss's death).
jr_007_55e3:
    ldh a, [hKeysNew]                             ; $55E3
    bit PADB_START, a                             ; $55E5
    jr z, jr_007_560d                             ; $55E7

    ld a, [wSpriteAnimFrame + $2]                 ; $55E9
    cp $05                                        ; $55EC
    ret nc                                        ; $55EE

    call Oam_HideUnused                           ; $55EF
    rst Rst08_WaitVBlank                          ; $55F2
    call SpaceFever_UpdateStars                   ; $55F3
    call Oam_HideUnused                           ; $55F6
    rst Rst08_WaitVBlank                          ; $55F9
    call SpaceFever_UpdateStars                   ; $55FA
    call SpaceFever_DrawBestHud                   ; $55FD
    xor a                                         ; $5600
    ld [wShootChoice], a                          ; $5601
    ld [wShootChoiceBob], a                       ; $5604
    set_state STATE_07_PAUSE_MENU                 ; $5607
    ret                                           ; $560C


    ; B: the ship blows up.
jr_007_560d:
    bit 1, a                                      ; $560D
    jr z, jr_007_562d                             ; $560F

    ld a, [wSpriteAnimFrame]                      ; $5611
    cp $02                                        ; $5614
    ret nc                                        ; $5616

    ld a, $02                                     ; $5617
    ld [wSpriteAnimFrame], a                      ; $5619
    xor a                                         ; $561C
    ld [wSpriteAnimTick], a                       ; $561D
    play_sfx1 SFX1_SPACE_FEVER_PLAYER_DEATH_JINGLE ; $5620
    ld a, $01                                     ; $5627
    ld [wShootPlayerDied], a                      ; $5629
    ret                                           ; $562C


    ; The death animation over: the game-over menu.
jr_007_562d:
    ld a, [wSpriteAnimFrame]                      ; $562D
    cp $0b                                        ; $5630
    ret nz                                        ; $5632

    ld a, [wShootWaveState]                       ; $5633
    cp $09                                        ; $5636
    jr nz, jr_007_5640                            ; $5638

    ld a, [wSpriteAnimFrame + $2]                 ; $563A
    cp $03                                        ; $563D
    ret nc                                        ; $563F

jr_007_5640:
    call SpaceFever_DrawGameOverHud               ; $5640
    xor a                                         ; $5643
    ld [wShootChoice], a                          ; $5644
    ld [wShootChoiceBob], a                       ; $5647
    set_state STATE_07_GAME_OVER_MENU             ; $564A
    ret                                           ; $564F



; ================================================================================================================
; Mode07_State03_GameOverMenu
; Space Fever state 3, the game-over menu over the frozen field: Up / Down choose continue (0) or quit (1); A on
; continue or Start: a new game (state 1); A on quit or B: leave (state 8).
; -- cross-references, generated from the code --
; Calls: Oam_ClearShadow, SpaceFever_DrawChoiceCursor, SpaceFever_DrawChoiceText, SpaceFever_DrawShots,
;     SpaceFever_ReadChoice, SpaceFever_UpdateStars, SpaceFever_WaveStep
; Reads: hKeysNew, wShootChoice, wShootWaveState
; Listed in: Mode07_StateTable
; ================================================================================================================
; C: game over: choice menu (wave still drawn). L3 pass: executed in BGB in 8 replay(s) of the organic corpus, modes
; 07 (roms/jp_rev_a/experiments/l3_names/)
Mode07_State03_GameOverMenu::
    ; The shots and the enemies go on moving; the stars too, except in wave state 9.
    call SpaceFever_DrawShots                     ; $5650
    call SpaceFever_WaveStep                      ; $5653
    call SpaceFever_ReadChoice                    ; $5656
    call SpaceFever_DrawChoiceCursor              ; $5659
    ld a, [wShootWaveState]                       ; $565C
    cp $09                                        ; $565F
    call nz, SpaceFever_UpdateStars               ; $5661

    ; The keys.
    ldh a, [hKeysNew]                             ; $5664
    bit PADB_START, a                             ; $5666
    jr nz, jr_007_5677                            ; $5668

    bit PADB_B, a                                 ; $566A
    jr nz, jr_007_5683                            ; $566C

    bit PADB_A, a                                 ; $566E
    ret z                                         ; $5670

    ld a, [wShootChoice]                          ; $5671
    and a                                         ; $5674
    jr nz, jr_007_5683                            ; $5675

    ; Start, or A on "continue": a new game.
jr_007_5677:
    call Oam_ClearShadow                          ; $5677
    call SpaceFever_DrawChoiceText                ; $567A
    set_state STATE_07_START                      ; $567D
    ret                                           ; $5682


    ; B, or A on "quit": out.
jr_007_5683:
    set_state STATE_07_LEAVE                      ; $5683
    ret                                           ; $5688



; ================================================================================================================
; Mode07_State04_PauseMenu
; Space Fever state 4, the pause menu: Up / Down choose continue (0) or quit (1); A on continue or Start: back to
; the game (state 2); A on quit: leave (state 8).
; -- cross-references, generated from the code --
; Calls: Oam_ClearShadow, SpaceFever_DrawChoiceCursor, SpaceFever_DrawChoiceText, SpaceFever_LoadBossTilesC,
;     SpaceFever_ReadChoice, SpaceFever_UpdateStars
; Reads: hKeysNew, wShootChoice
; Listed in: Mode07_StateTable
; ================================================================================================================
; C: choice menu (Up/Down; A = go; B = leave). L3 pass: executed in BGB in 11 replay(s) of the organic corpus, modes
; 07 (roms/jp_rev_a/experiments/l3_names/)
Mode07_State04_PauseMenu::
    ; Only the menu and the stars move.
    call SpaceFever_ReadChoice                    ; $5689
    call SpaceFever_DrawChoiceCursor              ; $568C
    call SpaceFever_UpdateStars                   ; $568F
    ldh a, [hKeysNew]                             ; $5692
    bit PADB_START, a                             ; $5694
    jr nz, jr_007_56a1                            ; $5696

    bit PADB_A, a                                 ; $5698
    ret z                                         ; $569A

    ld a, [wShootChoice]                          ; $569B
    and a                                         ; $569E
    jr nz, jr_007_56b9                            ; $569F

    ; Start, or A on "continue": on with the game.
jr_007_56a1:
    play_sfx1 SFX1_KEY_B                          ; $56A1
    call Oam_ClearShadow                          ; $56A8
    call SpaceFever_DrawChoiceText                ; $56AB

    ; The third set of boss tiles again: the zero flag is always set here.
    ld c, $02                                     ; $56AE
    call z, SpaceFever_LoadBossTilesC             ; $56B0
    set_state STATE_07_PLAY                       ; $56B3
    ret                                           ; $56B8


    ; A on "quit": out.
jr_007_56b9:
    play_sfx1 SFX1_SPACE_FEVER_MENU_PICK_GAME     ; $56B9
    set_state STATE_07_LEAVE                      ; $56C0
    ret                                           ; $56C5



; ================================================================================================================
; Mode07_State05_GotoDj
; Space Fever state 5, the D.J. target was shot: the counters stored, mode $1F (D.J.).
; -- cross-references, generated from the code --
; Calls: Counters_Store_Far, SpaceFever_UpdateStars
; Writes: hFarcallAArg, wMode
; Listed in: Mode07_StateTable
; ================================================================================================================
; C: mode := $1F
Mode07_State05_GotoDj::
    call SpaceFever_UpdateStars                   ; $56C6
    ld a, MODE_DJ_EDITOR                          ; $56C9
    ld [wMode], a                                 ; $56CB
    set_state STATE_1F_TITLE_INIT                 ; $56CE
    ldh [hFarcallAArg], a                         ; $56D3
    farcall Counters_Store_Far                    ; $56D5
    screen_off                                    ; $56DD
    ret                                           ; $56E3



; ================================================================================================================
; Mode07_State06_GotoBall
; Space Fever state 6, the BALL target was shot: the counters stored, mode $20.
; -- cross-references, generated from the code --
; Calls: Counters_Store_Far, SpaceFever_UpdateStars
; Writes: hFarcallAArg, wMode
; Listed in: Mode07_StateTable
; ================================================================================================================
; C: mode := $20
Mode07_State06_GotoBall::
    call SpaceFever_UpdateStars                   ; $56E4
    ld a, MODE_BALL                               ; $56E7
    ld [wMode], a                                 ; $56E9
    set_state STATE_20_MENU_INIT                  ; $56EC
    ldh [hFarcallAArg], a                         ; $56F1
    farcall Counters_Store_Far                    ; $56F3
    screen_off                                    ; $56FB
    ret                                           ; $5701



; ================================================================================================================
; Mode07_State07_GotoRun
; Space Fever state 7, the third target was shot: the counters stored, mode $21 (RUN! RUN! RUN!).
; -- cross-references, generated from the code --
; Calls: Counters_Store_Far, SpaceFever_UpdateStars
; Writes: hFarcallAArg, wMode
; Listed in: Mode07_StateTable
; ================================================================================================================
; C: mode := $21
Mode07_State07_GotoRun::
    call SpaceFever_UpdateStars                   ; $5702
    ld a, MODE_RUN_RUN_RUN                        ; $5705
    ld [wMode], a                                 ; $5707
    set_state STATE_21_INIT                       ; $570A
    ldh [hFarcallAArg], a                         ; $570F
    farcall Counters_Store_Far                    ; $5711
    screen_off                                    ; $5719
    ret                                           ; $571F



; ================================================================================================================
; SpaceFever_DrawChoiceCursor
; Space Fever II (mode $07, the shooting game of PLAY): Sprite $60 with bob (5747/5749).
; -- cross-references, generated from the code --
; Called by: Mode07_State03_GameOverMenu, Mode07_State04_PauseMenu
; Calls: Oam_AddMeta_B01_5D47
; Reads: wShootChoice, wShootChoiceBob
; Writes: wShootChoiceBob
; ================================================================================================================
; C: sprite $60 with bob (5747/5749)
SpaceFever_DrawChoiceCursor::
    ; The X of the choice.
    ld a, [wShootChoice]                          ; $5720
    ld e, a                                       ; $5723
    ld d, $00                                     ; $5724
    ld hl, SpaceFever_ChoiceCursorXTbl            ; $5726
    add hl, de                                    ; $5729

    ; The next of 12 steps.
    ld b, [hl]                                    ; $572A
    ld a, [wShootChoiceBob]                       ; $572B
    ld e, a                                       ; $572E
    inc a                                         ; $572F
    cp $0c                                        ; $5730
    jr nz, jr_007_5735                            ; $5732

    xor a                                         ; $5734

    ; Up to 24 pixels to the right and back.
jr_007_5735:
    ld [wShootChoiceBob], a                       ; $5735
    ld hl, SpaceFever_DrawChoiceCursor_Tbl5749    ; $5738
    add hl, de                                    ; $573B
    ld a, [hl]                                    ; $573C
    add b                                         ; $573D
    ld b, a                                       ; $573E
    ld c, $60                                     ; $573F
    ld a, $60                                     ; $5741
    call Oam_AddMeta_B01_5D47                     ; $5743
    ret                                           ; $5746



; ================================================================================================================
; SpaceFever_ChoiceCursorXTbl
; -- cross-references, generated from the code --
; Data: 2 bytes
; Shown on: mode $07 state $03 (Space Fever II - target menu a), mode $07 state $04 (Space Fever II - target menu
;     b)
; Address taken by: SpaceFever_DrawChoiceCursor
; ================================================================================================================
; C
SpaceFever_ChoiceCursorXTbl::
    dw $8050


; ================================================================================================================
; SpaceFever_DrawChoiceCursor_Tbl5749
; -- cross-references, generated from the code --
; Data: 12 bytes
; Shown on: mode $07 state $03 (Space Fever II - target menu a), mode $07 state $04 (Space Fever II - target menu
;     b)
; Address taken by: SpaceFever_DrawChoiceCursor
; ================================================================================================================
; C: auto: 12 bytes, bytes; referenced by SpaceFever_DrawChoiceCursor. L3 pass: read in BGB in 12 replay(s) of the
; organic corpus, modes 07 (roms/jp_rev_a/experiments/l3_names/)
SpaceFever_DrawChoiceCursor_Tbl5749::
    db $00, $04, $08, $0c, $10, $14, $18, $14, $10, $0c, $08, $04


; ================================================================================================================
; SpaceFever_ReadChoice
; Space Fever II (mode $07, the shooting game of PLAY): Up/Down changes shoot_choice.
; -- cross-references, generated from the code --
; Called by: Mode07_State03_GameOverMenu, Mode07_State04_PauseMenu
; Reads: hKeysNew
; Takes the address of: wShootChoice
; ================================================================================================================
; C: Up/Down changes shoot_choice
SpaceFever_ReadChoice::
    ; Left: 0. Right: 1.
    ldh a, [hKeysNew]                             ; $5755
    bit PADB_LEFT, a                              ; $5757
    jr z, jr_007_575e                             ; $5759

    xor a                                         ; $575B
    jr jr_007_5763                                ; $575C

jr_007_575e:
    bit 4, a                                      ; $575E
    ret z                                         ; $5760

    ld a, $01                                     ; $5761

    ; Only a real change is stored and heard.
jr_007_5763:
    ld hl, wShootChoice                           ; $5763
    cp [hl]                                       ; $5766
    ret z                                         ; $5767

    ld [hl], a                                    ; $5768
    play_sfx1 SFX1_KEY_UP_DOWN                    ; $5769
    ret                                           ; $5770



; ================================================================================================================
; SpaceFever_MovePlayer
; Space Fever II (mode $07, the shooting game of PLAY): Left/Right with limits.
; -- cross-references, generated from the code --
; Called by: Mode07_State02_Play
; Reads: wShootPlayerX, wSpriteAnimFrame
; Writes: wShootPlayerX
; Takes the address of: hKeysHeld
; ================================================================================================================
; C: Left/Right with limits
SpaceFever_MovePlayer::
    ; The ship is exploding: no key.
    ld a, [wSpriteAnimFrame]                      ; $5771
    cp $02                                        ; $5774
    ret nc                                        ; $5776

    ld a, [wShootPlayerX]                         ; $5777
    ld hl, hKeysHeld                              ; $577A
    bit 5, [hl]                                   ; $577D
    jr z, jr_007_5787                             ; $577F

    ; Left: 2 pixels, down to 0.
    and a                                         ; $5781
    ret z                                         ; $5782

    dec a                                         ; $5783
    dec a                                         ; $5784
    jr jr_007_5790                                ; $5785

jr_007_5787:
    bit 4, [hl]                                   ; $5787
    jr z, jr_007_5790                             ; $5789

    ; Right: 2 pixels, up to $50.
    cp $50                                        ; $578B
    ret z                                         ; $578D

    inc a                                         ; $578E
    inc a                                         ; $578F

jr_007_5790:
    ld [wShootPlayerX], a                         ; $5790
    ret                                           ; $5793



; ================================================================================================================
; SpaceFever_DrawPlayer
; Space Fever II: the player's ship.
; -- cross-references, generated from the code --
; Called by: Mode07_State02_Play
; Calls: Oam_AddMeta_B01_5D47
; Reads: wShootPlayerX, wSpriteAnimFrame, wSpriteAnimTick
; Writes: wSpriteAnimFrame, wSpriteAnimTick
; ================================================================================================================
; C
SpaceFever_DrawPlayer::
    ; The picture of this frame; 0 = nothing.
    ld a, [wSpriteAnimFrame]                      ; $5794
    sla a                                         ; $5797
    ld c, a                                       ; $5799
    ld b, $00                                     ; $579A
    ld hl, SpaceFever_DrawPlayer_Tbl57CA          ; $579C
    add hl, bc                                    ; $579F
    ld a, [hl+]                                   ; $57A0
    push af                                       ; $57A1
    ld a, [wShootPlayerX]                         ; $57A2
    add $48                                       ; $57A5
    ld b, a                                       ; $57A7
    ld c, $88                                     ; $57A8
    pop af                                        ; $57AA
    push hl                                       ; $57AB
    and a                                         ; $57AC
    call nz, Oam_AddMeta_B01_5D47                 ; $57AD

    ; Has it lasted long enough?
    pop hl                                        ; $57B0
    ld a, [wSpriteAnimTick]                       ; $57B1
    cp [hl]                                       ; $57B4
    jr nz, jr_007_57c5                            ; $57B5

    ; The next frame, or after an $FF the one it names.
    inc hl                                        ; $57B7
    ld a, [hl+]                                   ; $57B8
    inc a                                         ; $57B9
    ld a, [hl]                                    ; $57BA
    jr z, jr_007_57c1                             ; $57BB

    ld a, [wSpriteAnimFrame]                      ; $57BD
    inc a                                         ; $57C0

jr_007_57c1:
    ld [wSpriteAnimFrame], a                      ; $57C1
    xor a                                         ; $57C4

jr_007_57c5:
    inc a                                         ; $57C5
    ld [wSpriteAnimTick], a                       ; $57C6
    ret                                           ; $57C9



; ================================================================================================================
; SpaceFever_DrawPlayer_Tbl57CA
; -- cross-references, generated from the code --
; Data: 26 bytes
; Shown on: mode $07 state $02 (Space Fever II - play)
; Address taken by: SpaceFever_DrawPlayer
; ================================================================================================================
; C: auto: 26 bytes, bytes; referenced by SpaceFever_DrawPlayer. L3 pass: read in BGB in 13 replay(s) of the organic
; corpus, modes 07 (roms/jp_rev_a/experiments/l3_names/)
SpaceFever_DrawPlayer_Tbl57CA::
    db $4f, $10, $ff, $00, $50, $04, $51, $04, $52, $04, $53, $04, $52, $04, $53, $04
    db $52, $02, $53, $02, $00, $60, $00, $10, $ff, $0b


; ================================================================================================================
; SpaceFever_FireShots
; The ship's fire. Normally: only when its three shots are all gone (Y $FC or more), an A press fires, alternately
; one shot from the ship's x (slot 0) and a pair 8 pixels apart (slots 1-2, the double-hit count cleared), from Y
; $88, with the fire sound. With rapid fire (`wShootRapidFlag`): A held fires every 4 frames into the eight slots
; in turn, when the next slot is free.
; -- cross-references, generated from the code --
; Called by: Mode07_State02_Play
; Reads: hFrameCounter, hKeysHeld, hKeysNew, wShootPlayerX, wShootRapidFlag
; Writes: wShootDoubleHits, wShootShotX, wShootShotY
; Takes the address of: wShootFireCount, wShootShotX, wShootShotY
; ================================================================================================================
; C: single / rapid fire; up to 8 shot slots
SpaceFever_FireShots::
    ; Single / pair: all three shots must be off screen, then a new A press.
    ld a, [wShootRapidFlag]                       ; $57E4
    and a                                         ; $57E7
    jr nz, jr_007_583a                            ; $57E8

    ld hl, wShootShotY                            ; $57EA
    ld a, [hl+]                                   ; $57ED
    cp $fc                                        ; $57EE
    ret c                                         ; $57F0

    ld a, [hl+]                                   ; $57F1
    cp $fc                                        ; $57F2
    ret c                                         ; $57F4

    ld a, [hl+]                                   ; $57F5
    cp $fc                                        ; $57F6
    ret c                                         ; $57F8

    ldh a, [hKeysNew]                             ; $57F9
    bit PADB_A, a                                 ; $57FB
    ret z                                         ; $57FD

    ld hl, wShootFireCount                        ; $57FE
    inc [hl]                                      ; $5801
    bit 0, [hl]                                   ; $5802
    jr nz, jr_007_5819                            ; $5804

    ld a, [wShootPlayerX]                         ; $5806
    ld [wShootShotX], a                           ; $5809
    ld a, $88                                     ; $580C
    ld [wShootShotY], a                           ; $580E
    play_sfx4 SFX4_SPACE_FEVER_FIRE_SHOTS         ; $5811
    ret                                           ; $5818


jr_007_5819:
    ld a, [wShootPlayerX]                         ; $5819
    sub $04                                       ; $581C
    ld [wShootShotX + $1], a                      ; $581E
    add $08                                       ; $5821
    ld [wShootShotX + $2], a                      ; $5823
    ld a, $88                                     ; $5826
    ld [wShootShotY + $1], a                      ; $5828
    ld [wShootShotY + $2], a                      ; $582B
    xor a                                         ; $582E
    ld [wShootDoubleHits], a                      ; $582F
    play_sfx4 SFX4_SPACE_FEVER_FIRE_SHOTS         ; $5832
    ret                                           ; $5839


    ; Rapid fire: the next of 8 slots, A held, every 4th frame.
jr_007_583a:
    ld hl, wShootFireCount                        ; $583A
    ld a, [hl]                                    ; $583D
    and $07                                       ; $583E
    ld c, a                                       ; $5840
    ld b, $00                                     ; $5841
    ld hl, wShootShotY                            ; $5843
    add hl, bc                                    ; $5846
    ld a, [hl]                                    ; $5847
    cp $fc                                        ; $5848
    ret c                                         ; $584A

    ldh a, [hKeysHeld]                            ; $584B
    bit PADB_A, a                                 ; $584D
    ret z                                         ; $584F

    ldh a, [hFrameCounter]                        ; $5850
    and $03                                       ; $5852
    ret nz                                        ; $5854

    ld a, [wShootPlayerX]                         ; $5855
    ld hl, wShootShotX                            ; $5858
    add hl, bc                                    ; $585B
    ld [hl], a                                    ; $585C
    ld hl, wShootShotY                            ; $585D
    add hl, bc                                    ; $5860
    ld [hl], $88                                  ; $5861
    ld hl, wShootFireCount                        ; $5863
    inc [hl]                                      ; $5866
    ret                                           ; $5867



; ================================================================================================================
; SpaceFever_DrawShots
; Space Fever II (mode $07, the shooting game of PLAY): Sprite $5D; 4 px up per frame.
; -- cross-references, generated from the code --
; Called by: Mode07_State02_Play, Mode07_State03_GameOverMenu
; Calls: Oam_AddMeta_B01_5D47
; Takes the address of: wShootShotX, wShootShotY
; ================================================================================================================
; C: sprite $5D; 4 px up per frame
SpaceFever_DrawShots::
    ld de, $0007                                  ; $5868

    ; From slot 7 down to 0; a shot from $FC up is off the screen.
jr_007_586b:
    ld hl, wShootShotY                            ; $586B
    add hl, de                                    ; $586E
    ld a, [hl]                                    ; $586F
    cp $fc                                        ; $5870
    jr nc, jr_007_5889                            ; $5872

    ; 4 pixels up.
    dec a                                         ; $5874
    dec a                                         ; $5875
    dec a                                         ; $5876
    dec a                                         ; $5877
    ld [hl], a                                    ; $5878

    ; Its sprite.
    ld c, a                                       ; $5879
    ld hl, wShootShotX                            ; $587A
    add hl, de                                    ; $587D
    ld a, [hl]                                    ; $587E
    add $48                                       ; $587F
    ld b, a                                       ; $5881
    ld a, $5d                                     ; $5882
    push de                                       ; $5884
    call Oam_AddMeta_B01_5D47                     ; $5885
    pop de                                        ; $5888

jr_007_5889:
    dec e                                         ; $5889
    bit 7, e                                      ; $588A
    jr z, jr_007_586b                             ; $588C

    ret                                           ; $588E



; ================================================================================================================
; SpaceFever_DrawHitFlash
; Space Fever II (mode $07, the shooting game of PLAY): Sprite $61; sound $0E.
; -- cross-references, generated from the code --
; Called by: Mode07_State02_Play
; Calls: Oam_AddMeta_B01_5D47
; Reads: wShootFlashTimer, wShootFlashXy
; Writes: wShootFlashTimer
; ================================================================================================================
; C: sprite $61; sound $0E
SpaceFever_DrawHitFlash::
    ; Is there a flash?
    ld a, [wShootFlashTimer]                      ; $588F
    and a                                         ; $5892
    ret z                                         ; $5893

    ; 10 frames after the start: its sound.
    dec a                                         ; $5894
    ld [wShootFlashTimer], a                      ; $5895
    cp $23                                        ; $5898
    jr nz, jr_007_58a3                            ; $589A

    play_sfx1 SFX1_CHOOSE_D                       ; $589C

    ; The sprite, where the enemy was hit.
jr_007_58a3:
    ld a, [wShootFlashXy]                         ; $58A3
    add $48                                       ; $58A6
    ld b, a                                       ; $58A8
    ld a, [wShootFlashXy + $1]                    ; $58A9
    ld c, a                                       ; $58AC
    ld a, $61                                     ; $58AD
    call Oam_AddMeta_B01_5D47                     ; $58AF
    ret                                           ; $58B2



; ================================================================================================================
; SpaceFever_UpdateStars
; Space Fever II (mode $07, the shooting game of PLAY): Background stars; sprite $5E + type.
; -- cross-references, generated from the code --
; Called by: Mode07_State01_Start, Mode07_State02_Play, Mode07_State03_GameOverMenu, Mode07_State04_PauseMenu,
;     Mode07_State05_GotoDj, Mode07_State06_GotoBall, Mode07_State07_GotoRun
; Calls: Oam_AddMeta_B01_5D47, Rng_Next
; Reads: hFrameCounter
; Takes the address of: wShootStarType, wShootStarX, wShootStarY
; ================================================================================================================
; C: background stars; sprite $5E + type
SpaceFever_UpdateStars::
    ; For each of the 10 stars.
    ld de, $0009                                  ; $58B3

jr_007_58b6:
    ld hl, wShootStarY                            ; $58B6
    add hl, de                                    ; $58B9
    ld a, [hl]                                    ; $58BA
    cp $d0                                        ; $58BB
    jr nc, jr_007_58e4                            ; $58BD

    push af                                       ; $58BF

    ; On screen (Y below $D0): down one pixel on alternate frames (by star), drawn as sprite $5E + type.
    ldh a, [hFrameCounter]                        ; $58C0
    or e                                          ; $58C2
    ld c, a                                       ; $58C3
    pop af                                        ; $58C4
    bit 0, c                                      ; $58C5
    jr z, jr_007_58cb                             ; $58C7

    inc a                                         ; $58C9
    ld [hl], a                                    ; $58CA

jr_007_58cb:
    sub $40                                       ; $58CB
    ld c, a                                       ; $58CD
    ld hl, wShootStarX                            ; $58CE
    add hl, de                                    ; $58D1
    ld a, [hl]                                    ; $58D2
    add $48                                       ; $58D3
    ld b, a                                       ; $58D5
    ld hl, wShootStarType                         ; $58D6
    add hl, de                                    ; $58D9
    ld a, [hl]                                    ; $58DA
    add $5e                                       ; $58DB
    push de                                       ; $58DD
    call Oam_AddMeta_B01_5D47                     ; $58DE
    pop de                                        ; $58E1
    jr jr_007_590a                                ; $58E2

    ; Off the bottom: a new random X, a Y near the top and a type 0-1.
jr_007_58e4:
    call Rng_Next                                 ; $58E4
    and $0f                                       ; $58E7
    sla a                                         ; $58E9
    sla a                                         ; $58EB
    add $0c                                       ; $58ED
    ld hl, wShootStarX                            ; $58EF
    add hl, de                                    ; $58F2
    ld [hl], a                                    ; $58F3
    call Rng_Next                                 ; $58F4
    and $03                                       ; $58F7
    swap a                                        ; $58F9
    ld hl, wShootStarY                            ; $58FB
    add hl, de                                    ; $58FE
    ld [hl], a                                    ; $58FF
    call Rng_Next                                 ; $5900
    and $01                                       ; $5903
    ld hl, wShootStarType                         ; $5905
    add hl, de                                    ; $5908
    ld [hl], a                                    ; $5909

jr_007_590a:
    dec e                                         ; $590A
    bit 7, e                                      ; $590B
    jr z, jr_007_58b6                             ; $590D

    ret                                           ; $590F



; ================================================================================================================
; Mode07_State08_Leave
; Space Fever state 8: back to the main menu.
; -- cross-references, generated from the code --
; Calls: Counters_Store_Far
; Writes: hFarcallAArg, wMode
; Listed in: Mode07_StateTable
; ================================================================================================================
; C: mode := 0
Mode07_State08_Leave::
    ld a, MODE_MAIN_MENU                          ; $5910
    ld [wMode], a                                 ; $5912
    set_state STATE_00_INIT                       ; $5915
    ldh [hFarcallAArg], a                         ; $591A
    farcall Counters_Store_Far                    ; $591C
    screen_off                                    ; $5924
    ret                                           ; $592A



; ================================================================================================================
; SpaceFever_ResetGame
; Space Fever II (mode $07, the shooting game of PLAY): Shots; enemies; score; best score copy.
; -- cross-references, generated from the code --
; Called by: Mode07_State01_Start
; Calls: Rng_Next
; Writes: wShootBossVariant, wShootFireCount, wShootFlashXy, wShootNewBestFlag, wShootPlayerDied, wShootPlayerX,
;     wShootRapidFlag, wShootRound (+ 3 more)
; Takes the address of: wShootBulletY, wShootEnemyY, wShootStarType, wShootStarX, wShootStarY
; ================================================================================================================
; C: shots; enemies; score; best score copy
SpaceFever_ResetGame::
    ; The player at X $28; shots and the flash off screen.
    ld a, $28                                     ; $592B
    ld [wShootPlayerX], a                         ; $592D
    ld a, $fc                                     ; $5930
    ld [wShootShotY], a                           ; $5932
    ld [wShootShotY + $1], a                      ; $5935
    ld [wShootShotY + $2], a                      ; $5938
    ld [wShootFlashXy + $1], a                    ; $593B

    ; Enemies and the 8 bullets at Y $A0.
    ld a, $a0                                     ; $593E
    ld hl, wShootEnemyY                           ; $5940
    ld b, $03                                     ; $5943

jr_007_5945:
    ld [hl+], a                                   ; $5945
    dec b                                         ; $5946
    jr nz, jr_007_5945                            ; $5947

    ld hl, wShootBulletY                          ; $5949
    ld b, $08                                     ; $594C

jr_007_594e:
    ld [hl+], a                                   ; $594E
    dec b                                         ; $594F
    jr nz, jr_007_594e                            ; $5950

    ; One shot at a time; the shots' X, the score and the flags cleared.
    ld a, $01                                     ; $5952
    ld [wShootFireCount], a                       ; $5954
    xor a                                         ; $5957
    ld [wShootShotX], a                           ; $5958
    ld [wShootShotX + $1], a                      ; $595B
    ld [wShootShotX + $2], a                      ; $595E
    ld [wShootScoreBcd], a                        ; $5961
    ld [wShootScoreBcd + $1], a                   ; $5964
    ld [wShootScoreBcd + $2], a                   ; $5967
    ld [wShootScoreBcd + $3], a                   ; $596A
    ld [wShootNewBestFlag], a                     ; $596D
    ld [wShootPlayerDied], a                      ; $5970
    ld [wShootRound], a                           ; $5973
    ld [wShootBossVariant], a                     ; $5976
    ld [wShootRapidFlag], a                       ; $5979

    ; Ten stars at random places; their type is random AND 0, always 0.
    ld de, $0009                                  ; $597C

jr_007_597f:
    call Rng_Next                                 ; $597F
    and $38                                       ; $5982
    add $0c                                       ; $5984
    ld hl, wShootStarX                            ; $5986
    add hl, de                                    ; $5989
    ld [hl], a                                    ; $598A
    call Rng_Next                                 ; $598B
    and $c4                                       ; $598E
    ld hl, wShootStarY                            ; $5990
    add hl, de                                    ; $5993
    ld [hl], a                                    ; $5994
    call Rng_Next                                 ; $5995
    and $00                                       ; $5998
    ld hl, wShootStarType                         ; $599A
    add hl, de                                    ; $599D
    ld [hl], a                                    ; $599E
    dec e                                         ; $599F
    bit 7, e                                      ; $59A0
    jr z, jr_007_597f                             ; $59A2

    ret                                           ; $59A4



; ================================================================================================================
; SpaceFever_WaveStep
; Space Fever II (mode $07, the shooting game of PLAY): Rst18 over shoot_wave_state.
; -- cross-references, generated from the code --
; Called by: Mode07_State02_Play, Mode07_State03_GameOverMenu
; Reads: wShootWaveState
; ================================================================================================================
; C: rst18 over shoot_wave_state
SpaceFever_WaveStep::
    ld a, [wShootWaveState]                       ; $59A5
    rst Rst18_JumpTable                           ; $59A8


; ================================================================================================================
; SpaceFever_WaveJumpTbl
; -- cross-references, generated from the code --
; Data: 24 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: 12 entries: even = init; odd = play (README 2.7)
SpaceFever_WaveJumpTbl::
    dw SpaceFever_Wave0_Init
    dw SpaceFever_Wave0_Play
    dw SpaceFever_Wave1_Init
    dw SpaceFever_Wave1_Play
    dw SpaceFever_Wave2_Init
    dw SpaceFever_Wave2_Play
    dw SpaceFever_Wave3_Init
    dw SpaceFever_Wave3_Play
    dw SpaceFever_Boss_Init
    dw SpaceFever_Boss_Play
    dw SpaceFever_Boss_EndA
    dw SpaceFever_Boss_EndB


; ================================================================================================================
; SpaceFever_Wave0_Init
; Wave 0, the game menu: three targets on one path (bases x $EC, $14, 0), path speed $80; the third moves to x $40
; while the best score is below 2,000 (`wBestShooter` < 2000); the path decoded, no bullet, the start sound.
; -- cross-references, generated from the code --
; Calls: SpaceFever_ClearBullets, SpaceFever_DecodePath, SpaceFever_ResetEnemies
; Reads: wBestShooter
; Writes: wShootEnemyBaseX, wShootEnemyBaseY, wShootPathEnd, wShootPathMirror, wShootPathSpeed, wShootWaveDone,
;     wShootWaveEnemies, wShootWavePass
; Takes the address of: wMotionPath, wShootWaveState
; Listed in: SpaceFever_WaveJumpTbl
; ================================================================================================================
; C: opening wave: the three game targets
SpaceFever_Wave0_Init::
    ; Three targets: base X $EC, $14 and 0, Y 0; one path, speed $80, not mirrored.
    ld a, $ec                                     ; $59C1
    ld [wShootEnemyBaseX], a                      ; $59C3
    ld a, $14                                     ; $59C6
    ld [wShootEnemyBaseX + $1], a                 ; $59C8
    xor a                                         ; $59CB
    ld [wShootEnemyBaseX + $2], a                 ; $59CC
    ld [wShootEnemyBaseY], a                      ; $59CF
    ld [wShootEnemyBaseY + $1], a                 ; $59D2
    ld [wShootEnemyBaseY + $2], a                 ; $59D5
    ld a, [SpaceFever_Wave0_PathEnd]              ; $59D8
    ld [wShootPathEnd], a                         ; $59DB
    ld [wShootPathEnd + $1], a                    ; $59DE
    ld [wShootPathEnd + $2], a                    ; $59E1
    ld a, $80                                     ; $59E4
    ld [wShootPathSpeed], a                       ; $59E6
    ld [wShootPathSpeed + $1], a                  ; $59E9
    ld [wShootPathSpeed + $2], a                  ; $59EC
    xor a                                         ; $59EF
    ld [wShootPathMirror], a                      ; $59F0
    ld [wShootPathMirror + $1], a                 ; $59F3
    ld [wShootPathMirror + $2], a                 ; $59F6

    ; A best score below 2,000: the third target at X $40.
    ld a, [wBestShooter + $3]                     ; $59F9
    and a                                         ; $59FC
    jr nz, jr_007_5a11                            ; $59FD

    ld a, [wBestShooter + $2]                     ; $59FF
    and a                                         ; $5A02
    jr nz, jr_007_5a11                            ; $5A03

    ld a, [wBestShooter + $1]                     ; $5A05
    cp $20                                        ; $5A08
    jr nc, jr_007_5a11                            ; $5A0A

    ld a, $40                                     ; $5A0C
    ld [wShootEnemyBaseX + $2], a                 ; $5A0E

    ; Enemies reset, the path decoded, no bullet; 3 enemies, the start sound, the next wave state.
jr_007_5a11:
    call SpaceFever_ResetEnemies                  ; $5A11
    ld hl, SpaceFever_Wave0_Init_Tbl5A39          ; $5A14
    ld de, wMotionPath                            ; $5A17
    call SpaceFever_DecodePath                    ; $5A1A
    call SpaceFever_ClearBullets                  ; $5A1D
    ld a, $03                                     ; $5A20
    ld [wShootWaveEnemies], a                     ; $5A22
    xor a                                         ; $5A25
    ld [wShootWaveDone], a                        ; $5A26
    ld [wShootWavePass], a                        ; $5A29
    play_sfx1 SFX1_SPACE_FEVER_START              ; $5A2C
    ld hl, wShootWaveState                        ; $5A33
    inc [hl]                                      ; $5A36
    ret                                           ; $5A37



; ================================================================================================================
; SpaceFever_Wave0_PathEnd
; -- cross-references, generated from the code --
; Data: 1 bytes
; Address taken by: SpaceFever_Wave0_Init
; ================================================================================================================
; C: path length byte. L3 pass: read in BGB in 13 replay(s) of the organic corpus, modes 07
; (roms/jp_rev_a/experiments/l3_names/)
SpaceFever_Wave0_PathEnd::
    db $ff


; ================================================================================================================
; SpaceFever_Wave0_Init_Tbl5A39
; -- cross-references, generated from the code --
; Data: 18 bytes
; Address taken by: SpaceFever_Wave0_Init
; ================================================================================================================
; C: auto: 18 bytes, bytes; referenced by SpaceFever_Wave0_Init. L3 pass: read in BGB in 13 replay(s) of the organic
; corpus, modes 07 (roms/jp_rev_a/experiments/l3_names/)
SpaceFever_Wave0_Init_Tbl5A39::
    db $01, $27, $cd, $00, $de, $00, $cd, $00, $00, $01, $e0, $cd, $01, $de, $00, $cd
    db $ff, $00


; ================================================================================================================
; SpaceFever_ResetEnemies
; Space Fever II (mode $07, the shooting game of PLAY): Enemies off screen; path pos 0.
; -- cross-references, generated from the code --
; Called by: SpaceFever_Wave0_Init, SpaceFever_Wave0_Play
; Writes: wShootFinishedMask, wShootStartDelay, wSpriteAnimFrame
; Takes the address of: wShootEnemyState, wShootEnemyX, wShootEnemyY, wShootPathPos, wShootWaveDone,
;     wShootWavePass, wSpriteAnimTick
; ================================================================================================================
; C: enemies off screen; path pos 0
SpaceFever_ResetEnemies::
    ; The three enemies at X $60, Y $E0 (off screen).
    ld hl, wShootEnemyX                           ; $5A4B
    ld a, $60                                     ; $5A4E
    ld [hl+], a                                   ; $5A50
    ld [hl+], a                                   ; $5A51
    ld [hl], a                                    ; $5A52
    ld hl, wShootEnemyY                           ; $5A53
    ld a, $e0                                     ; $5A56
    ld [hl+], a                                   ; $5A58
    ld [hl+], a                                   ; $5A59
    ld [hl], a                                    ; $5A5A

    ; Path positions, states and ticks cleared.
    ld hl, wShootPathPos                          ; $5A5B
    xor a                                         ; $5A5E
    ld b, $06                                     ; $5A5F

jr_007_5a61:
    ld [hl+], a                                   ; $5A61
    dec b                                         ; $5A62
    jr nz, jr_007_5a61                            ; $5A63

    ld hl, wShootEnemyState                       ; $5A65
    ld [hl+], a                                   ; $5A68
    ld [hl+], a                                   ; $5A69
    ld [hl], a                                    ; $5A6A
    ld hl, wSpriteAnimTick + $2                   ; $5A6B
    ld [hl+], a                                   ; $5A6E
    ld [hl+], a                                   ; $5A6F
    ld [hl], a                                    ; $5A70
    ld [wShootFinishedMask], a                    ; $5A71

    ; A start delay of 10; the enemies' frames 0, 2 and 4.
    ld a, $0a                                     ; $5A74
    ld [wShootStartDelay], a                      ; $5A76
    ld a, $00                                     ; $5A79
    ld [wSpriteAnimFrame + $2], a                 ; $5A7B
    ld a, $02                                     ; $5A7E
    ld [wSpriteAnimFrame + $3], a                 ; $5A80
    ld a, $04                                     ; $5A83
    ld [wSpriteAnimFrame + $4], a                 ; $5A85

    ; The pass counted; the first pass also counts the wave.
    ld hl, wShootWavePass                         ; $5A88
    ld a, [hl]                                    ; $5A8B
    inc [hl]                                      ; $5A8C
    and a                                         ; $5A8D
    ret nz                                        ; $5A8E

    ld hl, wShootWaveDone                         ; $5A8F
    inc [hl]                                      ; $5A92
    ret                                           ; $5A93



; ================================================================================================================
; SpaceFever_Wave0_Play
; Space Fever II, wave 0: one frame.
; -- cross-references, generated from the code --
; Calls: SpaceFever_DrawEnemies, SpaceFever_MoveEnemies, SpaceFever_ResetEnemies, SpaceFever_Wave0_CheckTargetHit,
;     SpaceFever_Wave0_ReapKilled
; Reads: wShootFinishedMask
; Writes: wShootWaveState
; Takes the address of: wMotionPath, wShootWaveDone
; Listed in: SpaceFever_WaveJumpTbl
; ================================================================================================================
; C
SpaceFever_Wave0_Play::
    ; Hits, moves, drawings, for the 3 targets.
    call SpaceFever_Wave0_ReapKilled              ; $5A94
    ld bc, wMotionPath                            ; $5A97
    ld de, $0002                                  ; $5A9A
    call SpaceFever_MoveEnemies                   ; $5A9D
    ld bc, SpaceFever_Wave0_Play_Tbl5B20          ; $5AA0
    ld de, $0002                                  ; $5AA3
    call SpaceFever_DrawEnemies                   ; $5AA6

    ; A target shot: its game. All three gone: a new pass.
    call SpaceFever_Wave0_CheckTargetHit          ; $5AA9
    ld a, [wShootFinishedMask]                    ; $5AAC
    and $07                                       ; $5AAF
    cp $07                                        ; $5AB1
    call z, SpaceFever_ResetEnemies               ; $5AB3

    ; The wave is over: the next one.
    ld hl, wShootWaveDone                         ; $5AB6
    bit 0, [hl]                                   ; $5AB9
    ret z                                         ; $5ABB

    play_sfx1 SFX1_SPACE_FEVER_WAVE0_END          ; $5ABC
    ld a, $02                                     ; $5AC3
    ld [wShootWaveState], a                       ; $5AC5
    ret                                           ; $5AC8



; ================================================================================================================
; SpaceFever_Wave0_ReapKilled
; Wave 0: a target hit (bit 0 of its state) starts its death animation (frame 6) and scores 0 (the score drawn
; again) with the target sound.
; -- cross-references, generated from the code --
; Called by: SpaceFever_Wave0_Play
; Calls: SpaceFever_AddScore
; Takes the address of: wShootEnemyState, wSpriteAnimFrame, wSpriteAnimTick
; ================================================================================================================
; C: starts the death animation of a hit target. L3 pass: executed in BGB in 13 replay(s) of the organic corpus, modes
; 07 (roms/jp_rev_a/experiments/l3_names/)
SpaceFever_Wave0_ReapKilled::
    ld de, $0002                                  ; $5AC9

    ; Was this one hit?
jr_007_5acc:
    ld hl, wShootEnemyState                       ; $5ACC
    add hl, de                                    ; $5ACF
    bit 0, [hl]                                   ; $5AD0
    jr z, jr_007_5af4                             ; $5AD2

    ; Bit 0 moves to bit 1: counted only once. Bit 7, the double shot, goes to the carry.
    sla [hl]                                      ; $5AD4
    push af                                       ; $5AD6
    ld hl, wSpriteAnimFrame + $2                  ; $5AD7
    add hl, de                                    ; $5ADA
    ld [hl], $06                                  ; $5ADB
    ld hl, wSpriteAnimTick + $2                   ; $5ADD
    add hl, de                                    ; $5AE0
    ld [hl], $00                                  ; $5AE1

    ; The points, twice as many for a double shot.
    pop af                                        ; $5AE3
    ld a, $00                                     ; $5AE4
    jr nc, jr_007_5aea                            ; $5AE6

    add a                                         ; $5AE8
    daa                                           ; $5AE9

jr_007_5aea:
    call SpaceFever_AddScore                      ; $5AEA
    play_sfx1 SFX1_SPACE_FEVER_TARGET_KILL        ; $5AED

jr_007_5af4:
    dec e                                         ; $5AF4
    bit 7, e                                      ; $5AF5
    jr z, jr_007_5acc                             ; $5AF7

    ret                                           ; $5AF9



; ================================================================================================================
; SpaceFever_Wave0_CheckTargetHit
; Wave 0: when a target's death animation reaches frame $0A, its game: slot 0 BALL (state 6), slot 1 D.J. (state
; 5), slot 2 RUN! (state 7).
; -- cross-references, generated from the code --
; Called by: SpaceFever_Wave0_Play
; Reads: wSpriteAnimFrame
; ================================================================================================================
; C: $D502/$D503/$D504 = $0A selects mode $20/$1F/$21 (state 6/5/7)
SpaceFever_Wave0_CheckTargetHit::
    ; Target 0: BALL.
    ld a, [wSpriteAnimFrame + $2]                 ; $5AFA
    cp $0a                                        ; $5AFD
    jr nz, jr_007_5b07                            ; $5AFF

    set_state STATE_07_GOTO_BALL                  ; $5B01
    ret                                           ; $5B06


    ; Target 1: D.J.
jr_007_5b07:
    ld a, [wSpriteAnimFrame + $3]                 ; $5B07
    cp $0a                                        ; $5B0A
    jr nz, jr_007_5b14                            ; $5B0C

    set_state STATE_07_GOTO_DJ                    ; $5B0E
    ret                                           ; $5B13


    ; Target 2: RUN!
jr_007_5b14:
    ld a, [wSpriteAnimFrame + $4]                 ; $5B14
    cp $0a                                        ; $5B17
    ret nz                                        ; $5B19

    set_state STATE_07_GOTO_RUN                   ; $5B1A
    ret                                           ; $5B1F



; ================================================================================================================
; SpaceFever_Wave0_Play_Tbl5B20
; -- cross-references, generated from the code --
; Data: 24 bytes
; Address taken by: SpaceFever_Wave0_Play
; ================================================================================================================
; C: auto: 24 bytes, bytes; referenced by SpaceFever_Wave0_Play. L3 pass: read in BGB in 13 replay(s) of the organic
; corpus, modes 07 (roms/jp_rev_a/experiments/l3_names/)
SpaceFever_Wave0_Play_Tbl5B20::
    db $56, $10, $ff, $00, $55, $10, $ff, $02, $54, $10, $ff, $04, $5a, $03, $5b, $04
    db $5c, $04, $00, $10, $00, $10, $ff, $0a


; ================================================================================================================
; SpaceFever_Wave1_Init
; Space Fever II, wave 1: sets it up.
; -- cross-references, generated from the code --
; Calls: SpaceFever_ClearBullets, SpaceFever_DecodePath, SpaceFever_Wave1_RandomBase
; Reads: wShootRound
; Writes: wShootEnemyBaseY, wShootPathEnd, wShootPathMirror, wShootPathSpeed, wShootWaveDone, wShootWaveEnemies,
;     wShootWavePass
; Takes the address of: wMotionPath, wShootWaveState
; Listed in: SpaceFever_WaveJumpTbl
; ================================================================================================================
; C
SpaceFever_Wave1_Init::
    ; Two enemies, from line 0; the length of their path.
    xor a                                         ; $5B38
    ld [wShootEnemyBaseY], a                      ; $5B39
    ld [wShootEnemyBaseY + $1], a                 ; $5B3C
    ld a, [SpaceFever_Wave1_Init_Tbl5B82 + $8]    ; $5B3F
    ld [wShootPathEnd], a                         ; $5B42
    ld [wShootPathEnd + $1], a                    ; $5B45

    ; Their speed, by round.
    ld a, [wShootRound]                           ; $5B48
    ld c, a                                       ; $5B4B
    ld b, $00                                     ; $5B4C
    ld hl, SpaceFever_Wave1_Init_Tbl5B82          ; $5B4E
    add hl, bc                                    ; $5B51
    ld a, [hl]                                    ; $5B52
    ld [wShootPathSpeed], a                       ; $5B53
    ld [wShootPathSpeed + $1], a                  ; $5B56

    ; The second follows the mirror image of the path.
    xor a                                         ; $5B59
    ld [wShootPathMirror], a                      ; $5B5A
    xor $ff                                       ; $5B5D
    ld [wShootPathMirror + $1], a                 ; $5B5F

    ; The path itself.
    call SpaceFever_Wave1_RandomBase              ; $5B62
    ld hl, SpaceFever_Wave1_Init_Tbl5B8B          ; $5B65
    ld de, wMotionPath                            ; $5B68
    call SpaceFever_DecodePath                    ; $5B6B

    ; No bullets; the flags of the wave at 0.
    call SpaceFever_ClearBullets                  ; $5B6E
    ld a, $02                                     ; $5B71
    ld [wShootWaveEnemies], a                     ; $5B73
    xor a                                         ; $5B76
    ld [wShootWaveDone], a                        ; $5B77
    ld [wShootWavePass], a                        ; $5B7A
    ld hl, wShootWaveState                        ; $5B7D
    inc [hl]                                      ; $5B80
    ret                                           ; $5B81



; ================================================================================================================
; SpaceFever_Wave1_Init_Tbl5B82
; -- cross-references, generated from the code --
; Data: 9 bytes
; Address taken by: SpaceFever_Wave1_Init
; ================================================================================================================
; C: auto: 9 bytes, bytes; referenced by SpaceFever_Wave1_Init. L3 pass: read in BGB in 12 replay(s) of the organic
; corpus, modes 07 (roms/jp_rev_a/experiments/l3_names/)
SpaceFever_Wave1_Init_Tbl5B82::
    db $80, $90, $a0, $b0, $c0, $e0, $f0, $ff, $e0


; ================================================================================================================
; SpaceFever_Wave1_Init_Tbl5B8B
; -- cross-references, generated from the code --
; Data: 221 bytes
; Address taken by: SpaceFever_Wave1_Init
; ================================================================================================================
; C: auto: 221 bytes, bytes; referenced by SpaceFever_Wave1_Init. L3 pass: read in BGB in 12 replay(s) of the organic
; corpus, modes 07 (roms/jp_rev_a/experiments/l3_names/)
SpaceFever_Wave1_Init_Tbl5B8B::
    db $02, $28, $01, $80, $00, $02, $01, $00, $80, $01, $05, $00, $01, $00, $01, $00
    db $80, $01, $05, $00, $01, $00, $01, $00, $80, $01, $05, $00, $01, $00, $01, $00
    db $80, $01, $80, $00, $01, $01, $81, $00, $01, $01, $81, $00, $01, $01, $83, $00
    db $01, $01, $8d, $00, $01, $ff, $86, $00, $01, $ff, $80, $00, $03, $ff, $00, $ff
    db $80, $00, $01, $ff, $81, $00, $01, $ff, $80, $00, $02, $ff, $00, $80, $ff, $02
    db $00, $ff, $80, $00, $02, $ff, $00, $80, $ff, $04, $00, $ff, $00, $ff, $80, $00
    db $02, $ff, $00, $80, $ff, $22, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff
    db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff, $00, $ff
    db $00, $ff, $00, $ff, $00, $ff, $00, $ff, $80, $00, $01, $ff, $80, $00, $01, $ff
    db $80, $00, $01, $ff, $81, $00, $01, $ff, $80, $00, $01, $ff, $86, $00, $01, $ff
    db $87, $00, $01, $01, $86, $00, $01, $01, $80, $00, $01, $01, $81, $00, $01, $01
    db $81, $00, $03, $01, $00, $01, $80, $00, $80, $01, $02, $00, $01, $80, $00, $02
    db $01, $00, $80, $01, $03, $00, $01, $00, $80, $01, $01, $00, $80, $01, $01, $00
    db $80, $01, $02, $00, $01, $00, $01, $e0, $ff, $01, $dc, $01, $00


; ================================================================================================================
; SpaceFever_Wave1_RandomBase
; Space Fever II, wave 1: each pass of the two enemies starts from a random base X offset (-16 to +15 each), the
; enemies off screen and their paths reset, a start delay of 10; the wave counts as done after the second pass.
; -- cross-references, generated from the code --
; Called by: SpaceFever_Wave1_Init, SpaceFever_Wave1_Play
; Calls: Rng_Next
; Writes: wShootFinishedMask, wShootStartDelay
; Takes the address of: wShootEnemyBaseX, wShootEnemyState, wShootEnemyX, wShootEnemyY, wShootPathPos,
;     wShootWaveDone, wShootWavePass, wSpriteAnimFrame (+ 1 more)
; ================================================================================================================
; C: random base offsets and enemy reset
SpaceFever_Wave1_RandomBase::
    ; Two random base X offsets, -16 to +15.
    ld hl, wShootEnemyBaseX                       ; $5C68
    call Rng_Next                                 ; $5C6B
    and $1f                                       ; $5C6E
    sub $10                                       ; $5C70
    ld [hl+], a                                   ; $5C72
    call Rng_Next                                 ; $5C73
    and $1f                                       ; $5C76
    sub $10                                       ; $5C78
    ld [hl], a                                    ; $5C7A

    ; Both enemies off screen, paths, states and ticks cleared, start delay 10.
    ld hl, wShootEnemyX                           ; $5C7B
    ld a, $60                                     ; $5C7E
    ld [hl+], a                                   ; $5C80
    ld [hl], a                                    ; $5C81
    ld hl, wShootEnemyY                           ; $5C82
    ld a, $e0                                     ; $5C85
    ld [hl+], a                                   ; $5C87
    ld [hl], a                                    ; $5C88
    ld hl, wShootPathPos                          ; $5C89
    xor a                                         ; $5C8C
    ld b, $04                                     ; $5C8D

jr_007_5c8f:
    ld [hl+], a                                   ; $5C8F
    dec b                                         ; $5C90
    jr nz, jr_007_5c8f                            ; $5C91

    ld hl, wShootEnemyState                       ; $5C93
    ld [hl+], a                                   ; $5C96
    ld [hl], a                                    ; $5C97
    ld hl, wSpriteAnimTick + $2                   ; $5C98
    ld [hl+], a                                   ; $5C9B
    ld [hl], a                                    ; $5C9C
    ld [wShootFinishedMask], a                    ; $5C9D
    ld a, $0a                                     ; $5CA0
    ld [wShootStartDelay], a                      ; $5CA2
    ld hl, wSpriteAnimFrame + $2                  ; $5CA5
    ld a, $00                                     ; $5CA8
    ld [hl+], a                                   ; $5CAA
    ld [hl], a                                    ; $5CAB

    ; The pass counted; the third pass counts the wave.
    ld hl, wShootWavePass                         ; $5CAC
    ld a, [hl]                                    ; $5CAF
    inc [hl]                                      ; $5CB0
    cp $02                                        ; $5CB1
    ret nz                                        ; $5CB3

    ld hl, wShootWaveDone                         ; $5CB4
    inc [hl]                                      ; $5CB7
    ret                                           ; $5CB8



; ================================================================================================================
; SpaceFever_Wave1_Play
; Space Fever II, wave 1: one frame.
; -- cross-references, generated from the code --
; Calls: SpaceFever_DrawEnemies, SpaceFever_MoveEnemies, SpaceFever_Wave1_RandomBase, SpaceFever_Wave1_ReapKilled
; Reads: wShootFinishedMask
; Writes: wShootWaveState
; Takes the address of: wMotionPath, wShootWaveDone
; Listed in: SpaceFever_WaveJumpTbl
; ================================================================================================================
; C
SpaceFever_Wave1_Play::
    ; Hits, moves, drawings, for the 2 enemies.
    call SpaceFever_Wave1_ReapKilled              ; $5CB9
    ld bc, wMotionPath                            ; $5CBC
    ld de, $0001                                  ; $5CBF
    call SpaceFever_MoveEnemies                   ; $5CC2
    ld bc, SpaceFever_Wave1_Play_Tbl5D15          ; $5CC5
    ld de, $0001                                  ; $5CC8
    call SpaceFever_DrawEnemies                   ; $5CCB

    ; Both gone: a new pass, from a random place.
    ld a, [wShootFinishedMask]                    ; $5CCE
    and $03                                       ; $5CD1
    cp $03                                        ; $5CD3
    call z, SpaceFever_Wave1_RandomBase           ; $5CD5

    ; The wave is over: the next one.
    ld hl, wShootWaveDone                         ; $5CD8
    bit 0, [hl]                                   ; $5CDB
    ret z                                         ; $5CDD

    ld a, $04                                     ; $5CDE
    ld [wShootWaveState], a                       ; $5CE0
    ret                                           ; $5CE3



; ================================================================================================================
; SpaceFever_Wave1_ReapKilled
; Space Fever II, wave 1: removes the killed enemies and scores them.
; -- cross-references, generated from the code --
; Called by: SpaceFever_Wave1_Play
; Calls: SpaceFever_AddScore
; Takes the address of: wShootEnemyState, wSpriteAnimFrame, wSpriteAnimTick
; ================================================================================================================
; C: L3 pass: executed in BGB in 12 replay(s) of the organic corpus, modes 07 (roms/jp_rev_a/experiments/l3_names/)
SpaceFever_Wave1_ReapKilled::
    ld de, $0001                                  ; $5CE4

    ; Was this one hit?
jr_007_5ce7:
    ld hl, wShootEnemyState                       ; $5CE7
    add hl, de                                    ; $5CEA
    bit 0, [hl]                                   ; $5CEB
    jr z, jr_007_5d0f                             ; $5CED

    ; Bit 0 moves to bit 1: counted only once. Bit 7, the double shot, goes to the carry.
    sla [hl]                                      ; $5CEF
    push af                                       ; $5CF1
    ld hl, wSpriteAnimFrame + $2                  ; $5CF2
    add hl, de                                    ; $5CF5
    ld [hl], $02                                  ; $5CF6
    ld hl, wSpriteAnimTick + $2                   ; $5CF8
    add hl, de                                    ; $5CFB
    ld [hl], $00                                  ; $5CFC

    ; The points, twice as many for a double shot.
    pop af                                        ; $5CFE
    ld a, $05                                     ; $5CFF
    jr nc, jr_007_5d05                            ; $5D01

    add a                                         ; $5D03
    daa                                           ; $5D04

jr_007_5d05:
    call SpaceFever_AddScore                      ; $5D05
    play_sfx1 SFX1_SPACE_FEVER_ENEMY_KILL         ; $5D08

jr_007_5d0f:
    dec e                                         ; $5D0F
    bit 7, e                                      ; $5D10
    jr z, jr_007_5ce7                             ; $5D12

    ret                                           ; $5D14



; ================================================================================================================
; SpaceFever_Wave1_Play_Tbl5D15
; -- cross-references, generated from the code --
; Data: 12 bytes
; Address taken by: SpaceFever_Wave1_Play
; ================================================================================================================
; C: auto: 12 bytes, bytes; referenced by SpaceFever_Wave1_Play. L3 pass: read in BGB in 12 replay(s) of the organic
; corpus, modes 07 (roms/jp_rev_a/experiments/l3_names/)
SpaceFever_Wave1_Play_Tbl5D15::
    db $59, $10, $ff, $00, $5a, $04, $5b, $06, $00, $10, $ff, $04


; ================================================================================================================
; SpaceFever_Wave2_Init
; Space Fever II, wave 2: sets it up.
; -- cross-references, generated from the code --
; Calls: SpaceFever_ClearBullets, SpaceFever_DecodePath, SpaceFever_Wave2_RandomBase
; Reads: wShootRound
; Writes: wShootEnemyBaseY, wShootPathEnd, wShootPathMirror, wShootPathSpeed, wShootWaveDone, wShootWaveEnemies,
;     wShootWavePass
; Takes the address of: wMotionPath, wShootWaveState
; Listed in: SpaceFever_WaveJumpTbl
; ================================================================================================================
; C
SpaceFever_Wave2_Init::
    ; Two enemies, from line 0; the length of their path.
    xor a                                         ; $5D21
    ld [wShootEnemyBaseY], a                      ; $5D22
    ld [wShootEnemyBaseY + $1], a                 ; $5D25
    ld a, [SpaceFever_Wave2_Init_Tbl5D6B + $8]    ; $5D28
    ld [wShootPathEnd], a                         ; $5D2B
    ld [wShootPathEnd + $1], a                    ; $5D2E

    ; Their speed, by round.
    ld a, [wShootRound]                           ; $5D31
    ld c, a                                       ; $5D34
    ld b, $00                                     ; $5D35
    ld hl, SpaceFever_Wave2_Init_Tbl5D6B          ; $5D37
    add hl, bc                                    ; $5D3A
    ld a, [hl]                                    ; $5D3B
    ld [wShootPathSpeed], a                       ; $5D3C
    ld [wShootPathSpeed + $1], a                  ; $5D3F

    ; The second follows the mirror image of the path.
    xor a                                         ; $5D42
    ld [wShootPathMirror], a                      ; $5D43
    xor $ff                                       ; $5D46
    ld [wShootPathMirror + $1], a                 ; $5D48

    ; The path itself.
    call SpaceFever_Wave2_RandomBase              ; $5D4B
    ld hl, SpaceFever_Wave2_Init_Tbl5D74          ; $5D4E
    ld de, wMotionPath                            ; $5D51
    call SpaceFever_DecodePath                    ; $5D54

    ; No bullets; the flags of the wave at 0.
    call SpaceFever_ClearBullets                  ; $5D57
    ld a, $02                                     ; $5D5A
    ld [wShootWaveEnemies], a                     ; $5D5C
    xor a                                         ; $5D5F
    ld [wShootWaveDone], a                        ; $5D60
    ld [wShootWavePass], a                        ; $5D63
    ld hl, wShootWaveState                        ; $5D66
    inc [hl]                                      ; $5D69
    ret                                           ; $5D6A



; ================================================================================================================
; SpaceFever_Wave2_Init_Tbl5D6B
; -- cross-references, generated from the code --
; Data: 9 bytes
; Address taken by: SpaceFever_Wave2_Init
; ================================================================================================================
; C: auto: 9 bytes, bytes; referenced by SpaceFever_Wave2_Init. L3 pass: read in BGB in 8 replay(s) of the organic
; corpus, modes 07 (roms/jp_rev_a/experiments/l3_names/)
SpaceFever_Wave2_Init_Tbl5D6B::
    db $80, $90, $a0, $b0, $c0, $e0, $f0, $ff, $a4


; ================================================================================================================
; SpaceFever_Wave2_Init_Tbl5D74
; -- cross-references, generated from the code --
; Data: 152 bytes
; Address taken by: SpaceFever_Wave2_Init
; ================================================================================================================
; C: auto: 152 bytes, bytes; referenced by SpaceFever_Wave2_Init. L3 pass: read in BGB in 8 replay(s) of the organic
; corpus, modes 07 (roms/jp_rev_a/experiments/l3_names/)
SpaceFever_Wave2_Init_Tbl5D74::
    db $01, $3f, $85, $00, $01, $ff, $84, $00, $01, $ff, $85, $00, $01, $ff, $85, $00
    db $01, $ff, $85, $00, $01, $ff, $81, $00, $01, $ff, $81, $00, $01, $ff, $81, $00
    db $01, $ff, $81, $00, $01, $ff, $80, $00, $01, $ff, $80, $00, $01, $ff, $80, $00
    db $01, $ff, $80, $00, $03, $ff, $00, $ff, $80, $00, $07, $ff, $00, $ff, $00, $ff
    db $00, $ff, $80, $00, $02, $ff, $00, $80, $ff, $03, $00, $ff, $00, $81, $ff, $01
    db $00, $81, $ff, $01, $00, $81, $ff, $01, $00, $be, $ff, $00, $01, $e0, $e8, $01
    db $01, $00, $81, $01, $01, $00, $80, $01, $01, $00, $81, $01, $01, $00, $80, $01
    db $02, $00, $01, $80, $00, $07, $01, $00, $01, $00, $01, $00, $01, $80, $00, $01
    db $01, $80, $00, $01, $01, $83, $00, $01, $01, $82, $00, $01, $01, $83, $00, $01
    db $01, $82, $00, $01, $01, $82, $00, $00


; ================================================================================================================
; SpaceFever_Wave2_RandomBase
; Space Fever II, wave 2: each pass of the two enemies starts from a random base X offset (-16 to +15 each), the
; enemies off screen and their paths reset, a start delay of 10; the wave counts as done after the second pass.
; -- cross-references, generated from the code --
; Called by: SpaceFever_Wave2_Init, SpaceFever_Wave2_Play
; Calls: Rng_Next
; Writes: wShootFinishedMask, wShootStartDelay
; Takes the address of: wShootEnemyBaseX, wShootEnemyState, wShootEnemyX, wShootEnemyY, wShootPathPos,
;     wShootWaveDone, wShootWavePass, wSpriteAnimFrame (+ 1 more)
; ================================================================================================================
; C
SpaceFever_Wave2_RandomBase::
    ; Two random base X offsets, -16 to +15.
    ld hl, wShootEnemyBaseX                       ; $5E0C
    call Rng_Next                                 ; $5E0F
    and $1f                                       ; $5E12
    sub $10                                       ; $5E14
    ld [hl+], a                                   ; $5E16
    call Rng_Next                                 ; $5E17
    and $1f                                       ; $5E1A
    sub $10                                       ; $5E1C
    ld [hl], a                                    ; $5E1E

    ; Both enemies off screen, paths, states and ticks cleared, start delay 10.
    ld hl, wShootEnemyX                           ; $5E1F
    ld a, $60                                     ; $5E22
    ld [hl+], a                                   ; $5E24
    ld [hl], a                                    ; $5E25
    ld hl, wShootEnemyY                           ; $5E26
    ld a, $e0                                     ; $5E29
    ld [hl+], a                                   ; $5E2B
    ld [hl], a                                    ; $5E2C
    ld hl, wShootPathPos                          ; $5E2D
    xor a                                         ; $5E30
    ld b, $04                                     ; $5E31

jr_007_5e33:
    ld [hl+], a                                   ; $5E33
    dec b                                         ; $5E34
    jr nz, jr_007_5e33                            ; $5E35

    ld hl, wShootEnemyState                       ; $5E37
    ld [hl+], a                                   ; $5E3A
    ld [hl], a                                    ; $5E3B
    ld hl, wSpriteAnimTick + $2                   ; $5E3C
    ld [hl+], a                                   ; $5E3F
    ld [hl], a                                    ; $5E40
    ld [wShootFinishedMask], a                    ; $5E41
    ld a, $0a                                     ; $5E44
    ld [wShootStartDelay], a                      ; $5E46
    ld hl, wSpriteAnimFrame + $2                  ; $5E49
    ld a, $00                                     ; $5E4C
    ld [hl+], a                                   ; $5E4E
    ld [hl], a                                    ; $5E4F

    ; The pass counted; the third pass counts the wave.
    ld hl, wShootWavePass                         ; $5E50
    ld a, [hl]                                    ; $5E53
    inc [hl]                                      ; $5E54
    cp $02                                        ; $5E55
    ret nz                                        ; $5E57

    ld hl, wShootWaveDone                         ; $5E58
    inc [hl]                                      ; $5E5B
    ret                                           ; $5E5C



; ================================================================================================================
; SpaceFever_Wave2_Play
; Space Fever II, wave 2: one frame.
; -- cross-references, generated from the code --
; Calls: SpaceFever_CountBullets, SpaceFever_DrawBullets, SpaceFever_DrawEnemies, SpaceFever_MoveEnemies,
;     SpaceFever_Wave2_EnemyFire, SpaceFever_Wave2_RandomBase, SpaceFever_Wave2_ReapKilled
; Reads: wShootFinishedMask
; Writes: wShootWaveState
; Takes the address of: wMotionPath, wShootWaveDone
; Listed in: SpaceFever_WaveJumpTbl
; ================================================================================================================
; C
SpaceFever_Wave2_Play::
    ; Hits, shots of the enemies, moves, drawings.
    call SpaceFever_Wave2_ReapKilled              ; $5E5D
    call SpaceFever_Wave2_EnemyFire               ; $5E60
    ld bc, wMotionPath                            ; $5E63
    ld de, $0001                                  ; $5E66
    call SpaceFever_MoveEnemies                   ; $5E69
    ld bc, SpaceFever_Wave2_Play_Tbl5EF3          ; $5E6C
    ld de, $0001                                  ; $5E6F
    call SpaceFever_DrawEnemies                   ; $5E72

    ; The wave does not end while a bullet is on screen.
    call SpaceFever_DrawBullets                   ; $5E75
    call SpaceFever_CountBullets                  ; $5E78
    and a                                         ; $5E7B
    ret nz                                        ; $5E7C

    ; Both gone: a new pass, from a random place.
    ld a, [wShootFinishedMask]                    ; $5E7D
    and $03                                       ; $5E80
    cp $03                                        ; $5E82
    call z, SpaceFever_Wave2_RandomBase           ; $5E84

    ; The wave is over: the next one.
    ld hl, wShootWaveDone                         ; $5E87
    bit 0, [hl]                                   ; $5E8A
    ret z                                         ; $5E8C

    ld a, $06                                     ; $5E8D
    ld [wShootWaveState], a                       ; $5E8F
    ret                                           ; $5E92



; ================================================================================================================
; SpaceFever_Wave2_ReapKilled
; Space Fever II, wave 2: removes the killed enemies and scores them.
; -- cross-references, generated from the code --
; Called by: SpaceFever_Wave2_Play
; Calls: SpaceFever_AddScore
; Takes the address of: wShootEnemyState, wSpriteAnimFrame, wSpriteAnimTick
; ================================================================================================================
; C: L3 pass: executed in BGB in 8 replay(s) of the organic corpus, modes 07 (roms/jp_rev_a/experiments/l3_names/)
SpaceFever_Wave2_ReapKilled::
    ld de, $0001                                  ; $5E93

    ; Was this one hit?
jr_007_5e96:
    ld hl, wShootEnemyState                       ; $5E96
    add hl, de                                    ; $5E99
    bit 0, [hl]                                   ; $5E9A
    jr z, jr_007_5ebe                             ; $5E9C

    ; Bit 0 moves to bit 1: counted only once. Bit 7, the double shot, goes to the carry.
    sla [hl]                                      ; $5E9E
    push af                                       ; $5EA0
    ld hl, wSpriteAnimFrame + $2                  ; $5EA1
    add hl, de                                    ; $5EA4
    ld [hl], $02                                  ; $5EA5
    ld hl, wSpriteAnimTick + $2                   ; $5EA7
    add hl, de                                    ; $5EAA
    ld [hl], $00                                  ; $5EAB

    ; The points, twice as many for a double shot.
    pop af                                        ; $5EAD
    ld a, $10                                     ; $5EAE
    jr nc, jr_007_5eb4                            ; $5EB0

    add a                                         ; $5EB2
    daa                                           ; $5EB3

jr_007_5eb4:
    call SpaceFever_AddScore                      ; $5EB4
    play_sfx1 SFX1_SPACE_FEVER_ENEMY_KILL         ; $5EB7

jr_007_5ebe:
    dec e                                         ; $5EBE
    bit 7, e                                      ; $5EBF
    jr z, jr_007_5e96                             ; $5EC1

    ret                                           ; $5EC3



; ================================================================================================================
; SpaceFever_Wave2_EnemyFire
; Space Fever II (mode $07, the shooting game of PLAY): Enemy shoots when low enough and fewer than 5 bullets are
; up.
; -- cross-references, generated from the code --
; Called by: SpaceFever_Wave2_Play
; Calls: Rng_Next, SpaceFever_CountBullets, SpaceFever_FireBullet
; Reads: hFrameCounter
; Takes the address of: wShootEnemyState, wShootEnemyY
; ================================================================================================================
; C: enemy shoots when low enough and fewer than 5 bullets are up. L3 pass: executed in BGB in 8 replay(s) of the
; organic corpus, modes 07 (roms/jp_rev_a/experiments/l3_names/)
SpaceFever_Wave2_EnemyFire::
    ld de, $0001                                  ; $5EC4

    ; Only a living enemy,
jr_007_5ec7:
    ld hl, wShootEnemyState                       ; $5EC7
    add hl, de                                    ; $5ECA
    ld a, [hl]                                    ; $5ECB
    and a                                         ; $5ECC
    jr nz, jr_007_5eed                            ; $5ECD

    ; from line $20 down,
    ld hl, wShootEnemyY                           ; $5ECF
    add hl, de                                    ; $5ED2
    ld a, [hl]                                    ; $5ED3
    cp $20                                        ; $5ED4
    jr c, jr_007_5eed                             ; $5ED6

    ; with fewer than 5 bullets on screen,
    call SpaceFever_CountBullets                  ; $5ED8
    cp $05                                        ; $5EDB
    jr nc, jr_007_5eed                            ; $5EDD

    ; every 16 frames,
    ldh a, [hFrameCounter]                        ; $5EDF
    and $0f                                       ; $5EE1
    jr nz, jr_007_5eed                            ; $5EE3

    ; one time out of two.
    call Rng_Next                                 ; $5EE5
    cp $80                                        ; $5EE8
    call c, SpaceFever_FireBullet                 ; $5EEA

jr_007_5eed:
    dec e                                         ; $5EED
    bit 7, e                                      ; $5EEE
    jr z, jr_007_5ec7                             ; $5EF0

    ret                                           ; $5EF2



; ================================================================================================================
; SpaceFever_Wave2_Play_Tbl5EF3
; -- cross-references, generated from the code --
; Data: 12 bytes
; Address taken by: SpaceFever_Wave2_Play
; ================================================================================================================
; C: auto: 12 bytes, bytes; referenced by SpaceFever_Wave2_Play. L3 pass: read in BGB in 8 replay(s) of the organic
; corpus, modes 07 (roms/jp_rev_a/experiments/l3_names/)
SpaceFever_Wave2_Play_Tbl5EF3::
    db $58, $10, $ff, $00, $5a, $04, $5b, $06, $00, $10, $ff, $04


; ================================================================================================================
; SpaceFever_Wave3_Init
; Space Fever II, wave 3: sets it up.
; -- cross-references, generated from the code --
; Calls: SpaceFever_ClearBullets, SpaceFever_DecodePath, SpaceFever_Wave3_RandomBase
; Reads: wShootRound
; Writes: wShootEnemyBaseY, wShootPathEnd, wShootPathMirror, wShootPathSpeed, wShootWaveDone, wShootWaveEnemies,
;     wShootWavePass
; Takes the address of: wMotionPath, wShootWaveState
; Listed in: SpaceFever_WaveJumpTbl
; ================================================================================================================
; C
SpaceFever_Wave3_Init::
    ; Three enemies: the big one at line 0, the others 8 lines lower.
    xor a                                         ; $5EFF
    ld [wShootEnemyBaseY], a                      ; $5F00
    ld a, $08                                     ; $5F03
    ld [wShootEnemyBaseY + $1], a                 ; $5F05
    ld [wShootEnemyBaseY + $2], a                 ; $5F08

    ; The length of their path.
    ld a, [SpaceFever_Wave3_Init_Tbl5F55 + $8]    ; $5F0B
    ld [wShootPathEnd], a                         ; $5F0E
    ld [wShootPathEnd + $1], a                    ; $5F11
    ld [wShootPathEnd + $2], a                    ; $5F14

    ; Their speed, by round.
    ld a, [wShootRound]                           ; $5F17
    ld c, a                                       ; $5F1A
    ld b, $00                                     ; $5F1B
    ld hl, SpaceFever_Wave3_Init_Tbl5F55          ; $5F1D
    add hl, bc                                    ; $5F20
    ld a, [hl]                                    ; $5F21
    ld [wShootPathSpeed], a                       ; $5F22
    ld [wShootPathSpeed + $1], a                  ; $5F25
    ld [wShootPathSpeed + $2], a                  ; $5F28

    ; No mirror: all three follow the same path.
    xor a                                         ; $5F2B
    ld [wShootPathMirror], a                      ; $5F2C
    ld [wShootPathMirror + $1], a                 ; $5F2F
    ld [wShootPathMirror + $2], a                 ; $5F32

    ; The path itself.
    call SpaceFever_Wave3_RandomBase              ; $5F35
    ld hl, SpaceFever_Wave3_Init_Tbl5F5E          ; $5F38
    ld de, wMotionPath                            ; $5F3B
    call SpaceFever_DecodePath                    ; $5F3E

    ; No bullets; the flags of the wave at 0.
    call SpaceFever_ClearBullets                  ; $5F41
    ld a, $03                                     ; $5F44
    ld [wShootWaveEnemies], a                     ; $5F46
    xor a                                         ; $5F49
    ld [wShootWaveDone], a                        ; $5F4A
    ld [wShootWavePass], a                        ; $5F4D
    ld hl, wShootWaveState                        ; $5F50
    inc [hl]                                      ; $5F53
    ret                                           ; $5F54



; ================================================================================================================
; SpaceFever_Wave3_Init_Tbl5F55
; -- cross-references, generated from the code --
; Data: 9 bytes
; Address taken by: SpaceFever_Wave3_Init
; ================================================================================================================
; C: auto: 9 bytes, bytes; referenced by SpaceFever_Wave3_Init. L3 pass: not reached by the 206 BGB replays; read in
; the organic runs of the core emulator (coverage/results/merged_state/cov.npz, first read in mode 00 07 12)
SpaceFever_Wave3_Init_Tbl5F55::
    db $80, $90, $a0, $b0, $c0, $e0, $f0, $ff, $ea


; ================================================================================================================
; SpaceFever_Wave3_Init_Tbl5F5E
; -- cross-references, generated from the code --
; Data: 151 bytes
; Address taken by: SpaceFever_Wave3_Init
; ================================================================================================================
; C: auto: 151 bytes, bytes; referenced by SpaceFever_Wave3_Init. L3 pass: not reached by the 206 BGB replays; read in
; the organic runs of the core emulator (coverage/results/merged_state/cov.npz, first read in mode 07)
SpaceFever_Wave3_Init_Tbl5F5E::
    db $01, $4f, $ac, $ff, $01, $00, $81, $ff, $01, $00, $80, $ff, $01, $00, $81, $ff
    db $81, $00, $01, $ff, $81, $00, $01, $ff, $83, $00, $01, $01, $81, $00, $80, $01
    db $03, $00, $01, $00, $85, $01, $01, $00, $8b, $01, $01, $00, $86, $01, $04, $00
    db $01, $00, $01, $80, $00, $02, $01, $ff, $82, $00, $80, $ff, $01, $00, $80, $ff
    db $01, $00, $8b, $ff, $01, $00, $8b, $ff, $01, $00, $80, $ff, $04, $00, $ff, $00
    db $ff, $83, $00, $02, $ff, $01, $81, $00, $01, $01, $81, $00, $06, $01, $00, $01
    db $00, $01, $00, $81, $01, $01, $00, $ae, $01, $00, $03, $e0, $01, $00, $83, $01
    db $01, $00, $84, $01, $01, $00, $81, $01, $01, $00, $83, $01, $01, $00, $ff, $01
    db $b3, $01, $01, $00, $81, $01, $01, $00, $83, $01, $01, $00, $82, $01, $01, $00
    db $83, $01, $01, $00, $82, $01, $00


; ================================================================================================================
; SpaceFever_Wave3_RandomBase
; Space Fever II, wave 3: each pass of the three enemies starts from a random base X offset (-16 to +15; the
; second enemy 5 less, the third 5 more), the enemies off screen and their paths reset, a start delay of 10; the
; wave counts as done after the second pass.
; -- cross-references, generated from the code --
; Called by: SpaceFever_Wave3_Init, SpaceFever_Wave3_Play
; Calls: Rng_Next
; Writes: wShootFinishedMask, wShootStartDelay
; Takes the address of: wShootEnemyBaseX, wShootEnemyState, wShootEnemyX, wShootEnemyY, wShootPathPos,
;     wShootWaveDone, wShootWavePass, wSpriteAnimFrame (+ 1 more)
; ================================================================================================================
; C
SpaceFever_Wave3_RandomBase::
    ; A random base X offset (-16 to +15), the second enemy 5 to the left, the third 5 to the right.
    ld hl, wShootEnemyBaseX                       ; $5FF5
    call Rng_Next                                 ; $5FF8
    and $1f                                       ; $5FFB
    sub $10                                       ; $5FFD
    ld [hl+], a                                   ; $5FFF
    sub $05                                       ; $6000
    ld [hl+], a                                   ; $6002
    add $0a                                       ; $6003
    ld [hl], a                                    ; $6005

    ; The three off screen, paths, states and ticks cleared, start delay 10.
    ld hl, wShootEnemyX                           ; $6006
    ld a, $60                                     ; $6009
    ld [hl+], a                                   ; $600B
    ld [hl+], a                                   ; $600C
    ld [hl], a                                    ; $600D
    ld hl, wShootEnemyY                           ; $600E
    ld a, $e0                                     ; $6011
    ld [hl+], a                                   ; $6013
    ld [hl+], a                                   ; $6014
    ld [hl], a                                    ; $6015
    ld hl, wShootPathPos                          ; $6016
    xor a                                         ; $6019
    ld b, $06                                     ; $601A

jr_007_601c:
    ld [hl+], a                                   ; $601C
    dec b                                         ; $601D
    jr nz, jr_007_601c                            ; $601E

    ld hl, wShootEnemyState                       ; $6020
    ld [hl+], a                                   ; $6023
    ld [hl+], a                                   ; $6024
    ld [hl], a                                    ; $6025
    ld hl, wSpriteAnimTick + $2                   ; $6026
    ld [hl+], a                                   ; $6029
    ld [hl+], a                                   ; $602A
    ld [hl], a                                    ; $602B
    ld [wShootFinishedMask], a                    ; $602C
    ld a, $0a                                     ; $602F
    ld [wShootStartDelay], a                      ; $6031
    ld hl, wSpriteAnimFrame + $2                  ; $6034
    ld a, $00                                     ; $6037
    ld [hl+], a                                   ; $6039
    ld a, $02                                     ; $603A
    ld [hl+], a                                   ; $603C
    ld [hl], a                                    ; $603D

    ; The pass counted; the third pass counts the wave.
    ld hl, wShootWavePass                         ; $603E
    ld a, [hl]                                    ; $6041
    inc [hl]                                      ; $6042
    cp $02                                        ; $6043
    ret nz                                        ; $6045

    ld hl, wShootWaveDone                         ; $6046
    inc [hl]                                      ; $6049
    ret                                           ; $604A



; ================================================================================================================
; SpaceFever_Wave3_Play
; Space Fever II, wave 3: one frame.
; -- cross-references, generated from the code --
; Calls: SpaceFever_DrawBullets, SpaceFever_DrawEnemies, SpaceFever_MoveEnemies, SpaceFever_Wave3_RandomBase,
;     SpaceFever_Wave3_ReapKilled
; Reads: wShootFinishedMask
; Writes: wShootWaveState
; Takes the address of: wMotionPath, wShootWaveDone
; Listed in: SpaceFever_WaveJumpTbl
; ================================================================================================================
; C
SpaceFever_Wave3_Play::
    ; Hits, moves, drawings, for the 3 enemies.
    call SpaceFever_Wave3_ReapKilled              ; $604B
    ld bc, wMotionPath                            ; $604E
    ld de, $0002                                  ; $6051
    call SpaceFever_MoveEnemies                   ; $6054
    ld bc, SpaceFever_Wave3_Play_Tbl60C1          ; $6057
    ld de, $0002                                  ; $605A
    call SpaceFever_DrawEnemies                   ; $605D

    ; The bullets. All three gone: a new pass, from a random place.
    call SpaceFever_DrawBullets                   ; $6060
    ld a, [wShootFinishedMask]                    ; $6063
    and $07                                       ; $6066
    cp $07                                        ; $6068
    call z, SpaceFever_Wave3_RandomBase           ; $606A

    ; The wave is over: the boss.
    ld hl, wShootWaveDone                         ; $606D
    bit 0, [hl]                                   ; $6070
    ret z                                         ; $6072

    ld a, $08                                     ; $6073
    ld [wShootWaveState], a                       ; $6075
    ret                                           ; $6078



; ================================================================================================================
; SpaceFever_Wave3_ReapKilled
; Wave 3: a hit enemy starts its death animation (frame 4); slot 0, the big enemy, scores 30 (60 with the double-
; shot bonus), the others 5 (10), each with its sound.
; -- cross-references, generated from the code --
; Called by: SpaceFever_Wave3_Play
; Calls: SpaceFever_AddScore
; Takes the address of: wShootEnemyState, wSpriteAnimFrame, wSpriteAnimTick
; ================================================================================================================
; C: L3 pass: not reached by the 206 BGB replays; executed in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz)
SpaceFever_Wave3_ReapKilled::
    ld de, $0002                                  ; $6079

    ; Was this one hit?
jr_007_607c:
    ld hl, wShootEnemyState                       ; $607C
    add hl, de                                    ; $607F
    bit 0, [hl]                                   ; $6080
    jr z, jr_007_60bb                             ; $6082

    ; Counted only once; bit 7, the double shot, goes to the carry.
    sla [hl]                                      ; $6084
    push af                                       ; $6086
    ld hl, wSpriteAnimFrame + $2                  ; $6087
    add hl, de                                    ; $608A
    ld [hl], $04                                  ; $608B
    ld hl, wSpriteAnimTick + $2                   ; $608D
    add hl, de                                    ; $6090
    ld [hl], $00                                  ; $6091

    ; Enemy 0, the big one: 30 points, or 60.
    ld a, e                                       ; $6093
    and a                                         ; $6094
    jr nz, jr_007_60aa                            ; $6095

    pop af                                        ; $6097
    ld a, $30                                     ; $6098
    jr nc, jr_007_609e                            ; $609A

    add a                                         ; $609C
    daa                                           ; $609D

jr_007_609e:
    call SpaceFever_AddScore                      ; $609E
    play_sfx1 SFX1_SPACE_FEVER_BIG_ENEMY_KILL     ; $60A1
    jr jr_007_60bb                                ; $60A8

    ; The others: 5, or 10.
jr_007_60aa:
    pop af                                        ; $60AA
    ld a, $05                                     ; $60AB
    jr nc, jr_007_60b1                            ; $60AD

    add a                                         ; $60AF
    daa                                           ; $60B0

jr_007_60b1:
    call SpaceFever_AddScore                      ; $60B1
    play_sfx1 SFX1_SPACE_FEVER_ENEMY_KILL         ; $60B4

jr_007_60bb:
    dec e                                         ; $60BB
    bit 7, e                                      ; $60BC
    jr z, jr_007_607c                             ; $60BE

    ret                                           ; $60C0



; ================================================================================================================
; SpaceFever_Wave3_Play_Tbl60C1
; -- cross-references, generated from the code --
; Data: 16 bytes
; Address taken by: SpaceFever_Wave3_Play
; ================================================================================================================
; C: auto: 16 bytes, bytes; referenced by SpaceFever_Wave3_Play. L3 pass: not reached by the 206 BGB replays; read in
; the organic runs of the core emulator (coverage/results/merged_state/cov.npz, first read in mode 07)
SpaceFever_Wave3_Play_Tbl60C1::
    db $57, $10, $ff, $00, $59, $10, $ff, $02, $5a, $04, $5b, $06, $00, $10, $ff, $06


; ================================================================================================================
; SpaceFever_Boss_Init
; Space Fever II (mode $07, the shooting game of PLAY): Boss graphics; speed table 07:6130; music.
; -- cross-references, generated from the code --
; Calls: Sf2_BuildBossMasks, SpaceFever_Boss_ResetPass, SpaceFever_ClearBullets, SpaceFever_DecodePath,
;     SpaceFever_LoadBossTilesA, SpaceFever_LoadBossTilesB, SpaceFever_LoadBossTilesC
; Reads: wShootPlayerDied, wShootRound
; Writes: wShootEnemyBaseX, wShootPathEnd, wShootPathMirror, wShootPathSpeed, wShootWaveDone, wShootWaveEnemies,
;     wShootWavePass
; Takes the address of: wMotionPath, wShootWaveState
; Listed in: SpaceFever_WaveJumpTbl
; ================================================================================================================
; C: boss graphics; speed table 07:6130; music
SpaceFever_Boss_Init::
    ; The length of its path.
    xor a                                         ; $60D1
    ld [wShootEnemyBaseX], a                      ; $60D2
    ld a, [SpaceFever_Boss_Init_Tbl6130 + $8]     ; $60D5
    ld [wShootPathEnd], a                         ; $60D8

    ; Its speed, by round.
    ld a, [wShootRound]                           ; $60DB
    ld c, a                                       ; $60DE
    ld b, $00                                     ; $60DF
    ld hl, SpaceFever_Boss_Init_Tbl6130           ; $60E1
    add hl, bc                                    ; $60E4
    ld a, [hl]                                    ; $60E5
    ld [wShootPathSpeed], a                       ; $60E6

    ; The tiles of this boss.
    xor a                                         ; $60E9
    ld [wShootPathMirror], a                      ; $60EA
    ld c, $00                                     ; $60ED
    call SpaceFever_LoadBossTilesA                ; $60EF

    ; The third set only if the ship is alive.
    ld c, $01                                     ; $60F2
    call SpaceFever_LoadBossTilesB                ; $60F4
    ld a, [wShootPlayerDied]                      ; $60F7
    and a                                         ; $60FA
    ld c, $02                                     ; $60FB
    call z, SpaceFever_LoadBossTilesC             ; $60FD

    ; The masks for its damage, the first pass, the path.
    call Sf2_BuildBossMasks                       ; $6100
    call SpaceFever_Boss_ResetPass                ; $6103
    ld hl, SpaceFever_Boss_Init_Tbl6139           ; $6106
    ld de, wMotionPath                            ; $6109
    call SpaceFever_DecodePath                    ; $610C

    ; No bullets; the flags of the wave at 0.
    call SpaceFever_ClearBullets                  ; $610F
    ld a, $01                                     ; $6112
    ld [wShootWaveEnemies], a                     ; $6114
    xor a                                         ; $6117
    ld [wShootWaveDone], a                        ; $6118
    ld [wShootWavePass], a                        ; $611B

    ; The boss music, only if the ship is alive.
    ld a, [wShootPlayerDied]                      ; $611E
    and a                                         ; $6121
    jr nz, jr_007_612b                            ; $6122

    play_music MUSIC_SPACE_FEVER_BOSS             ; $6124

jr_007_612b:
    ld hl, wShootWaveState                        ; $612B
    inc [hl]                                      ; $612E
    ret                                           ; $612F



; ================================================================================================================
; SpaceFever_Boss_Init_Tbl6130
; -- cross-references, generated from the code --
; Data: 9 bytes
; Address taken by: SpaceFever_Boss_Init
; ================================================================================================================
; C: auto: 9 bytes, bytes; referenced by SpaceFever_Boss_Init. L3 pass: not reached by the 206 BGB replays; read in
; the organic runs of the core emulator (coverage/results/merged_state/cov.npz, first read in mode 00 07 12)
SpaceFever_Boss_Init_Tbl6130::
    db $50, $60, $70, $80, $90, $a0, $b0, $c0, $d6


; ================================================================================================================
; SpaceFever_Boss_Init_Tbl6139
; -- cross-references, generated from the code --
; Data: 154 bytes
; Address taken by: SpaceFever_Boss_Init
; ================================================================================================================
; C: auto: 154 bytes, bytes; referenced by SpaceFever_Boss_Init. L3 pass: not reached by the 206 BGB replays; read in
; the organic runs of the core emulator (coverage/results/merged_state/cov.npz, first read in mode 07 12)
SpaceFever_Boss_Init_Tbl6139::
    db $01, $28, $c3, $00, $82, $01, $07, $00, $01, $00, $01, $00, $01, $00, $80, $01
    db $07, $00, $01, $00, $01, $00, $01, $00, $86, $01, $06, $00, $01, $00, $01, $00
    db $01, $82, $00, $06, $ff, $00, $ff, $00, $ff, $00, $86, $ff, $07, $00, $ff, $00
    db $ff, $00, $ff, $00, $80, $ff, $07, $00, $ff, $00, $ff, $00, $ff, $00, $87, $ff
    db $07, $00, $ff, $00, $ff, $00, $ff, $00, $80, $ff, $07, $00, $ff, $00, $ff, $00
    db $ff, $00, $86, $ff, $06, $00, $ff, $00, $ff, $00, $ff, $82, $00, $06, $01, $00
    db $01, $00, $01, $00, $86, $01, $07, $00, $01, $00, $01, $00, $01, $00, $80, $01
    db $07, $00, $01, $00, $01, $00, $01, $00, $82, $01, $00, $01, $e0, $c3, $01, $01
    db $00, $94, $01, $80, $00, $94, $ff, $80, $00, $94, $01, $81, $00, $94, $ff, $80
    db $00, $94, $01, $80, $00, $94, $ff, $00, $45, $00


; ================================================================================================================
; SpaceFever_Boss_ResetPass
; Space Fever II, the boss: starts a new pass.
; -- cross-references, generated from the code --
; Called by: SpaceFever_Boss_Init
; Calls: Rng_Next
; Writes: wShootBossHits, wShootEnemyBaseY, wShootEnemyState, wShootEnemyX, wShootEnemyY, wShootFinishedMask,
;     wShootStartDelay, wSpriteAnimFrame (+ 1 more)
; Takes the address of: wShootPathPos, wShootWaveDone, wShootWavePass
; ================================================================================================================
; C
SpaceFever_Boss_ResetPass::
    ; A random place, from -8 to +7.
    call Rng_Next                                 ; $61D3
    and $0f                                       ; $61D6
    sub $08                                       ; $61D8
    ld [wShootEnemyBaseY], a                      ; $61DA

    ; Far to the right and above the screen, until the path moves it.
    ld a, $60                                     ; $61DD
    ld [wShootEnemyX], a                          ; $61DF
    ld a, $e0                                     ; $61E2
    ld [wShootEnemyY], a                          ; $61E4

    ; Path, state, animation and hits at 0.
    ld hl, wShootPathPos                          ; $61E7
    xor a                                         ; $61EA
    ld [hl+], a                                   ; $61EB
    ld [hl], a                                    ; $61EC
    ld [wShootEnemyState], a                      ; $61ED
    ld [wSpriteAnimTick + $2], a                  ; $61F0
    ld [wShootFinishedMask], a                    ; $61F3
    ld [wShootBossHits], a                        ; $61F6

    ; 20 frames before it comes.
    ld a, $14                                     ; $61F9
    ld [wShootStartDelay], a                      ; $61FB
    ld a, $00                                     ; $61FE
    ld [wSpriteAnimFrame + $2], a                 ; $6200

    ; Second pass: the wave is over.
    ld hl, wShootWavePass                         ; $6203
    ld a, [hl]                                    ; $6206
    inc [hl]                                      ; $6207
    and a                                         ; $6208
    ret nz                                        ; $6209

    ld hl, wShootWaveDone                         ; $620A
    inc [hl]                                      ; $620D
    ret                                           ; $620E



; ================================================================================================================
; SpaceFever_Boss_Play
; Space Fever II, the boss: one frame.
; -- cross-references, generated from the code --
; Calls: SpaceFever_Boss_EnemyFire, SpaceFever_Boss_StartFinalPass, SpaceFever_DrawBullets,
;     SpaceFever_DrawEnemies, SpaceFever_MoveEnemies
; Reads: wShootBossTimer, wShootBossVariant, wShootFinishedMask, wShootRound, wSpriteAnimFrame
; Writes: wShootBossTimer, wShootBossVariant, wShootRound, wShootWaveState, wSpriteAnimFrame
; Takes the address of: wMotionPath
; Listed in: SpaceFever_WaveJumpTbl
; ================================================================================================================
; C
SpaceFever_Boss_Play::
    ; Alive (frame below 5): it fires and moves along its path.
    ld a, [wSpriteAnimFrame + $2]                 ; $620F
    cp $05                                        ; $6212
    jr nc, jr_007_6222                            ; $6214

    call SpaceFever_Boss_EnemyFire                ; $6216
    ld bc, wMotionPath                            ; $6219
    ld de, $0000                                  ; $621C
    call SpaceFever_MoveEnemies                   ; $621F

    ; Drawn.
jr_007_6222:
    ld bc, SpaceFever_Boss_Play_Tbl62A9           ; $6222
    ld de, $0000                                  ; $6225
    call SpaceFever_DrawEnemies                   ; $6228
    ld a, [wSpriteAnimFrame + $2]                 ; $622B
    cp $05                                        ; $622E
    jr nz, jr_007_624b                            ; $6230

    ; Hit (frame 5): after 50 frames the explosion (frame $0C).
    ld a, [wShootBossTimer]                       ; $6232
    inc a                                         ; $6235
    cp $32                                        ; $6236
    jr nz, jr_007_6248                            ; $6238

    ld a, $0c                                     ; $623A
    ld [wSpriteAnimFrame + $2], a                 ; $623C
    play_sfx1 SFX1_CURSOR_MOVE                    ; $623F
    jr jr_007_624b                                ; $6246

jr_007_6248:
    ld [wShootBossTimer], a                       ; $6248

jr_007_624b:
    call SpaceFever_DrawBullets                   ; $624B

    ; The bullets; the final pass when flagged.
    ld a, [wShootFinishedMask]                    ; $624E
    and $01                                       ; $6251
    cp $01                                        ; $6253
    call z, SpaceFever_Boss_StartFinalPass        ; $6255
    ld a, [wSpriteAnimFrame + $2]                 ; $6258

    ; Explosion over (frame $14): the next wave, the round + 1 (up to 7), the next boss variant (0-2).
    cp $14                                        ; $625B
    ret c                                         ; $625D

    ld a, $0a                                     ; $625E
    ld [wShootWaveState], a                       ; $6260
    ld a, [wShootRound]                           ; $6263
    cp $07                                        ; $6266
    jr z, jr_007_626e                             ; $6268

    inc a                                         ; $626A
    ld [wShootRound], a                           ; $626B

jr_007_626e:
    ld a, [wShootBossVariant]                     ; $626E
    inc a                                         ; $6271
    cp $03                                        ; $6272
    jr nz, jr_007_6277                            ; $6274

    xor a                                         ; $6276

jr_007_6277:
    ld [wShootBossVariant], a                     ; $6277
    ret                                           ; $627A



; ================================================================================================================
; SpaceFever_Boss_StartFinalPass
; The boss: its path position set to $4500 (the final pass) and bit 0 of `wShootFinishedMask` cleared. (I)
; -- cross-references, generated from the code --
; Called by: SpaceFever_Boss_Play
; Takes the address of: wShootFinishedMask, wShootPathPos
; ================================================================================================================
; C: path pos := $4500. L3 pass: not reached by the 206 BGB replays; executed in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz)
SpaceFever_Boss_StartFinalPass::
    ld hl, wShootPathPos                          ; $627B
    xor a                                         ; $627E
    ld [hl+], a                                   ; $627F
    ld a, $45                                     ; $6280
    ld [hl], a                                    ; $6282
    ld hl, wShootFinishedMask                     ; $6283
    res 0, [hl]                                   ; $6286
    ret                                           ; $6288



; ================================================================================================================
; SpaceFever_Boss_EnemyFire
; The boss fires: while alive, with fewer than 3 bullets up, every 16 frames a chance of 80 / 256 of a bullet pair
; (`SpaceFever_FireBulletPair`).
; -- cross-references, generated from the code --
; Called by: SpaceFever_Boss_Play
; Calls: Rng_Next, SpaceFever_CountBullets, SpaceFever_FireBulletPair
; Reads: hFrameCounter
; Takes the address of: wShootEnemyState
; ================================================================================================================
; C: L3 pass: not reached by the 206 BGB replays; executed in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz)
SpaceFever_Boss_EnemyFire::
    ; Only a living boss,
    ld de, $0000                                  ; $6289
    ld hl, wShootEnemyState                       ; $628C
    ld a, [hl]                                    ; $628F
    and a                                         ; $6290
    jr nz, jr_007_62a8                            ; $6291

    ; with fewer than 3 bullets on screen,
    call SpaceFever_CountBullets                  ; $6293
    cp $03                                        ; $6296
    jr nc, jr_007_62a8                            ; $6298

    ; every 16 frames,
    ldh a, [hFrameCounter]                        ; $629A
    and $0f                                       ; $629C
    jr nz, jr_007_62a8                            ; $629E

    ; 80 times out of 256.
    call Rng_Next                                 ; $62A0
    cp $50                                        ; $62A3
    call c, SpaceFever_FireBulletPair             ; $62A5

jr_007_62a8:
    ret                                           ; $62A8



; ================================================================================================================
; SpaceFever_Boss_Play_Tbl62A9
; -- cross-references, generated from the code --
; Data: 44 bytes
; Address taken by: SpaceFever_Boss_Play
; ================================================================================================================
; C: auto: 44 bytes, bytes; referenced by SpaceFever_Boss_Play. L3 pass: not reached by the 206 BGB replays; read in
; the organic runs of the core emulator (coverage/results/merged_state/cov.npz, first read in mode 00 07 12)
SpaceFever_Boss_Play_Tbl62A9::
    db $63, $20, $64, $20, $ff, $00, $62, $08, $ff, $00, $62, $01, $68, $01, $69, $01
    db $6a, $01, $69, $01, $68, $01, $ff, $05, $62, $01, $68, $01, $69, $01, $6a, $01
    db $5a, $03, $5b, $04, $5c, $04, $00, $10, $00, $10, $ff, $14


; ================================================================================================================
; SpaceFever_Boss_EndA
; Space Fever II (mode $07, the shooting game of PLAY): State 10: boss gone; back to wave state 2 (README 16.18).
; -- cross-references, generated from the code --
; Calls: Vram_CopyFromBank
; Reads: wShootBossVariant, wSpriteAnimFrame
; Writes: wShootWaveState, wSpriteAnimFrame, wSpriteAnimTick
; Takes the address of: wShootWaveState
; Listed in: SpaceFever_WaveJumpTbl
; ================================================================================================================
; C: state 10: boss gone; back to wave state 2 (README 16.18)
SpaceFever_Boss_EndA::
    ; The ship is lost: no reward, back to wave state 2.
    ld a, [wSpriteAnimFrame]                      ; $62D5
    cp $02                                        ; $62D8
    jr c, jr_007_62e2                             ; $62DA

    ld a, $02                                     ; $62DC
    ld [wShootWaveState], a                       ; $62DE
    ret                                           ; $62E1


    ; A boss other than 0: the main music, back to wave state 2.
jr_007_62e2:
    ld a, [wShootBossVariant]                     ; $62E2
    and a                                         ; $62E5
    jr z, jr_007_62f5                             ; $62E6

    play_music MUSIC_SPACE_FEVER_MAIN             ; $62E8
    ld a, $02                                     ; $62EF
    ld [wShootWaveState], a                       ; $62F1
    ret                                           ; $62F4


    ; Boss 0: the main music and the blinking text, wave state 11.
jr_007_62f5:
    play_music MUSIC_SPACE_FEVER_MAIN             ; $62F5
    xor a                                         ; $62FC
    ld [wSpriteAnimFrame + $2], a                 ; $62FD
    ld [wSpriteAnimTick + $2], a                  ; $6300
    farcopy Vram_CopyFromBank, Map_25_5820_SpaceFever_Boss_EndB, $98c0, $0014 ; $6303
    ld hl, wShootWaveState                        ; $6311
    inc [hl]                                      ; $6314
    ret                                           ; $6315



; ================================================================================================================
; SpaceFever_Boss_EndB
; Space Fever II, the boss: the end, second part (wave state 11).
; -- cross-references, generated from the code --
; Calls: Vram_CopyFromBank
; Reads: wSpriteAnimFrame, wSpriteAnimTick
; Writes: wShootWaveState, wSpriteAnimFrame, wSpriteAnimTick
; Listed in: SpaceFever_WaveJumpTbl
; ================================================================================================================
; C: state 11
SpaceFever_Boss_EndB::
    ; The ship is lost: back to wave state 2.
    ld a, [wSpriteAnimFrame]                      ; $6316
    cp $02                                        ; $6319
    jr c, jr_007_6323                             ; $631B

    ld a, $02                                     ; $631D
    ld [wShootWaveState], a                       ; $631F
    ret                                           ; $6322


    ; Has this step lasted long enough?
jr_007_6323:
    ld a, [wSpriteAnimFrame + $2]                 ; $6323
    ld c, a                                       ; $6326
    ld b, $00                                     ; $6327
    ld hl, SpaceFever_Boss_EndFrameLimitTbl       ; $6329
    add hl, bc                                    ; $632C
    ld a, [wSpriteAnimTick + $2]                  ; $632D
    cp [hl]                                       ; $6330
    jr c, jr_007_6360                             ; $6331

    ; A limit of 0 ends the list.
    inc hl                                        ; $6333
    ld a, [hl]                                    ; $6334
    and a                                         ; $6335
    jr z, jr_007_6365                             ; $6336

    inc c                                         ; $6338
    ld a, c                                       ; $6339
    ld [wSpriteAnimFrame + $2], a                 ; $633A

    ; Odd and even steps: the text is there, or not, slower and slower.
    bit 0, a                                      ; $633D
    jr nz, jr_007_6351                            ; $633F

    farcopy Vram_CopyFromBank, Map_25_5820_SpaceFever_Boss_EndB, $98c0, $0014 ; $6341
    jr jr_007_635f                                ; $634F

jr_007_6351:
    farcopy Vram_CopyFromBank, Map_25_5680_SpaceFever_Boss_EndB, $98c0, $0014 ; $6351

jr_007_635f:
    xor a                                         ; $635F

jr_007_6360:
    inc a                                         ; $6360
    ld [wSpriteAnimTick + $2], a                  ; $6361
    ret                                           ; $6364


    ; The end: the text removed, wave state 2.
jr_007_6365:
    farcopy Vram_CopyFromBank, Map_25_5680_SpaceFever_Boss_EndB, $98c0, $0014 ; $6365
    ld a, $02                                     ; $6373
    ld [wShootWaveState], a                       ; $6375
    ret                                           ; $6378



; ================================================================================================================
; SpaceFever_Boss_EndFrameLimitTbl
; -- cross-references, generated from the code --
; Data: 14 bytes
; Address taken by: SpaceFever_Boss_EndB
; ================================================================================================================
; C: L3 pass: no organic run reached it (BGB replays, BGB scenarios, core organic runs); C from the code: frame limits
; of the boss end sequence (read at jr_007_6323)
SpaceFever_Boss_EndFrameLimitTbl::
    db $02, $02, $03, $03, $04, $04, $05, $05, $06, $06, $07, $07, $f0, $00


; ================================================================================================================
; SpaceFever_MoveEnemies
; Space Fever II (mode $07, the shooting game of PLAY): Steps the path of each enemy.
; -- cross-references, generated from the code --
; Called by: SpaceFever_Boss_Play, SpaceFever_Wave0_Play, SpaceFever_Wave1_Play, SpaceFever_Wave2_Play,
;     SpaceFever_Wave3_Play
; Calls: SpaceFever_MoveEnemy
; Takes the address of: wShootPathPos, wShootPathSpeed, wShootStartDelay
; ================================================================================================================
; C: steps the path of each enemy
SpaceFever_MoveEnemies::
    ; The wave has not started yet.
    ld hl, wShootStartDelay                       ; $6387
    ld a, [hl]                                    ; $638A
    and a                                         ; $638B
    jr z, jr_007_6390                             ; $638C

    dec [hl]                                      ; $638E
    ret                                           ; $638F


    ; Twice the speed is added to the place on the path.
jr_007_6390:
    push bc                                       ; $6390
    ld hl, wShootPathSpeed                        ; $6391
    add hl, de                                    ; $6394
    ld c, [hl]                                    ; $6395
    ld b, $00                                     ; $6396
    sla c                                         ; $6398
    rl b                                          ; $639A
    ld hl, wShootPathPos                          ; $639C
    add hl, de                                    ; $639F
    add hl, de                                    ; $63A0
    ld a, c                                       ; $63A1
    add [hl]                                      ; $63A2
    ld [hl], a                                    ; $63A3
    inc hl                                        ; $63A4
    ld a, b                                       ; $63A5
    adc [hl]                                      ; $63A6
    ld [hl], a                                    ; $63A7

    ; The enemy goes there; the next one.
    pop bc                                        ; $63A8
    call SpaceFever_MoveEnemy                     ; $63A9
    dec e                                         ; $63AC
    bit 7, e                                      ; $63AD
    jr z, SpaceFever_MoveEnemies                  ; $63AF

    ret                                           ; $63B1



; ================================================================================================================
; SpaceFever_MoveEnemy
; Enemy DE on its path (points from BC, 2 bytes each): at or past its path end its bit
; (`SpaceFever_MoveEnemy_Tbl641C`) is set in `wShootFinishedMask`; while alive (state 0) its x, y = the path point
; at its position + its base x, y, x mirrored ($50 - x) when `wShootPathMirror` has bit 7.
; -- cross-references, generated from the code --
; Called by: SpaceFever_MoveEnemies
; Takes the address of: wShootEnemyBaseX, wShootEnemyBaseY, wShootEnemyState, wShootEnemyX, wShootEnemyY,
;     wShootFinishedMask, wShootPathEnd, wShootPathMirror (+ 1 more)
; ================================================================================================================
; C: path point to screen x;y with offsets and mirror
SpaceFever_MoveEnemy::
    ; At or past the path's end: the enemy's bit into `wShootFinishedMask`.
    ld hl, wShootPathPos + $1                     ; $63B2
    add hl, de                                    ; $63B5
    add hl, de                                    ; $63B6
    ld a, [hl]                                    ; $63B7
    ld hl, wShootPathEnd                          ; $63B8
    add hl, de                                    ; $63BB
    cp [hl]                                       ; $63BC
    jr c, jr_007_63ca                             ; $63BD

    ld hl, SpaceFever_MoveEnemy_Tbl641C           ; $63BF
    add hl, de                                    ; $63C2
    ld a, [hl]                                    ; $63C3
    ld hl, wShootFinishedMask                     ; $63C4
    or [hl]                                       ; $63C7
    ld [hl], a                                    ; $63C8
    ret                                           ; $63C9


    ; Alive only: the path point at its position (2 bytes from BC).
jr_007_63ca:
    ld hl, wShootEnemyState                       ; $63CA
    add hl, de                                    ; $63CD
    ld a, [hl]                                    ; $63CE
    and a                                         ; $63CF
    ret nz                                        ; $63D0

    ld hl, wShootPathMirror                       ; $63D1
    add hl, de                                    ; $63D4
    ld a, [hl]                                    ; $63D5
    ld hl, wShootPathPos + $1                     ; $63D6
    add hl, de                                    ; $63D9
    add hl, de                                    ; $63DA
    ld l, [hl]                                    ; $63DB
    ld h, $00                                     ; $63DC
    sla l                                         ; $63DE
    rl h                                          ; $63E0
    add hl, bc                                    ; $63E2
    bit 7, a                                      ; $63E3
    jr nz, jr_007_6400                            ; $63E5

    ; x, y = point + base.
    ld a, [hl+]                                   ; $63E7
    push hl                                       ; $63E8
    ld hl, wShootEnemyBaseX                       ; $63E9
    add hl, de                                    ; $63EC
    add [hl]                                      ; $63ED
    ld hl, wShootEnemyX                           ; $63EE
    add hl, de                                    ; $63F1
    ld [hl], a                                    ; $63F2
    pop hl                                        ; $63F3
    ld a, [hl]                                    ; $63F4
    ld hl, wShootEnemyBaseY                       ; $63F5
    add hl, de                                    ; $63F8
    add [hl]                                      ; $63F9
    ld hl, wShootEnemyY                           ; $63FA
    add hl, de                                    ; $63FD
    ld [hl], a                                    ; $63FE
    ret                                           ; $63FF


    ; Mirrored: x = $50 - (point + base).
jr_007_6400:
    ld a, [hl+]                                   ; $6400
    push hl                                       ; $6401
    ld hl, wShootEnemyBaseX                       ; $6402
    add hl, de                                    ; $6405
    add [hl]                                      ; $6406
    ld hl, wShootEnemyX                           ; $6407
    add hl, de                                    ; $640A
    cpl                                           ; $640B
    add $51                                       ; $640C
    ld [hl], a                                    ; $640E
    pop hl                                        ; $640F
    ld a, [hl]                                    ; $6410
    ld hl, wShootEnemyBaseY                       ; $6411
    add hl, de                                    ; $6414
    add [hl]                                      ; $6415
    ld hl, wShootEnemyY                           ; $6416
    add hl, de                                    ; $6419
    ld [hl], a                                    ; $641A
    ret                                           ; $641B



; ================================================================================================================
; SpaceFever_MoveEnemy_Tbl641C
; -- cross-references, generated from the code --
; Data: 8 bytes
; Address taken by: SpaceFever_MoveEnemy
; ================================================================================================================
; C: auto: 8 bytes, bytes; referenced by SpaceFever_MoveEnemy. L3 pass: read in BGB in 12 replay(s) of the organic
; corpus, modes 07 (roms/jp_rev_a/experiments/l3_names/)
SpaceFever_MoveEnemy_Tbl641C::
    db $01, $02, $04, $08, $10, $20, $40, $80


; ================================================================================================================
; SpaceFever_DrawEnemies
; Space Fever II (mode $07, the shooting game of PLAY): Sprite x = value + $48.
; -- cross-references, generated from the code --
; Called by: SpaceFever_Boss_Play, SpaceFever_Wave0_Play, SpaceFever_Wave1_Play, SpaceFever_Wave2_Play,
;     SpaceFever_Wave3_Play
; Calls: SpaceFever_DrawEnemySprite
; Takes the address of: wShootEnemyX, wShootEnemyY, wSpriteAnimFrame, wSpriteAnimTick
; ================================================================================================================
; C: sprite x = value + $48
SpaceFever_DrawEnemies::
    push bc                                       ; $6424

    ; For each enemy: its frame's meta-sprite.
    ld hl, wSpriteAnimFrame + $2                  ; $6425
    add hl, de                                    ; $6428
    ld l, [hl]                                    ; $6429
    sla l                                         ; $642A
    ld h, $00                                     ; $642C
    add hl, bc                                    ; $642E
    ld a, [hl+]                                   ; $642F
    push hl                                       ; $6430
    push af                                       ; $6431
    ld hl, wShootEnemyX                           ; $6432
    add hl, de                                    ; $6435
    ld a, [hl]                                    ; $6436

    ; X $B0 and above shows as $60; then + $48.
    cp $b0                                        ; $6437
    jr c, jr_007_643d                             ; $6439

    ld a, $60                                     ; $643B

jr_007_643d:
    add $48                                       ; $643D
    ld b, a                                       ; $643F
    ld hl, wShootEnemyY                           ; $6440
    add hl, de                                    ; $6443
    ld c, [hl]                                    ; $6444
    pop af                                        ; $6445
    push de                                       ; $6446
    and a                                         ; $6447
    call nz, SpaceFever_DrawEnemySprite           ; $6448
    pop de                                        ; $644B
    ld hl, wSpriteAnimTick + $2                   ; $644C
    add hl, de                                    ; $644F
    ld a, [hl]                                    ; $6450
    pop hl                                        ; $6451
    cp [hl]                                       ; $6452
    jr c, jr_007_6463                             ; $6453

    inc hl                                        ; $6455
    ld a, [hl+]                                   ; $6456
    inc a                                         ; $6457
    ld a, [hl]                                    ; $6458
    ld hl, wSpriteAnimFrame + $2                  ; $6459
    add hl, de                                    ; $645C
    jr z, jr_007_6461                             ; $645D

    ld a, [hl]                                    ; $645F
    inc a                                         ; $6460

jr_007_6461:
    ld [hl], a                                    ; $6461
    xor a                                         ; $6462

jr_007_6463:
    inc a                                         ; $6463
    ld hl, wSpriteAnimTick + $2                   ; $6464
    add hl, de                                    ; $6467
    ld [hl], a                                    ; $6468
    pop bc                                        ; $6469
    dec e                                         ; $646A
    bit 7, e                                      ; $646B
    jr z, SpaceFever_DrawEnemies                  ; $646D

    ret                                           ; $646F



; ================================================================================================================
; SpaceFever_DrawEnemySprite
; Space Fever II (mode $07, the shooting game of PLAY): Sprite ids from $62 up are boss pieces.
; -- cross-references, generated from the code --
; Called by: SpaceFever_DrawEnemies
; Writes: wShootBossMaskIdx
; ================================================================================================================
; C: sprite ids from $62 up are boss pieces
SpaceFever_DrawEnemySprite::
    ; An ordinary enemy.
    cp $62                                        ; $6470
    jp c, Oam_AddMeta_B01_5D47                    ; $6472

    ; A piece of the boss: which mask of damage goes with it.
    push af                                       ; $6475
    sub $62                                       ; $6476
    ld [wShootBossMaskIdx], a                     ; $6478

    ; Two versions of each piece, one on each side of X = $60.
    ld a, b                                       ; $647B
    cp $60                                        ; $647C
    jr c, jr_007_6484                             ; $647E

    pop af                                        ; $6480
    jp Oam_AddMeta_B01_5D47                       ; $6481


jr_007_6484:
    pop af                                        ; $6484
    add $03                                       ; $6485
    jp Oam_AddMeta_B01_5D47                       ; $6487



; ================================================================================================================
; SpaceFever_FireBullet
; Space Fever II (mode $07, the shooting game of PLAY): Round-robin of 8 bullet slots.
; -- cross-references, generated from the code --
; Called by: SpaceFever_Wave2_EnemyFire
; Takes the address of: wShootBulletRr, wShootBulletX, wShootBulletY, wShootEnemyX, wShootEnemyY
; ================================================================================================================
; C: round-robin of 8 bullet slots
SpaceFever_FireBullet::
    ; The next of 8 slots; still on screen: no bullet.
    ld hl, wShootBulletRr                         ; $648A
    inc [hl]                                      ; $648D
    ld a, [hl]                                    ; $648E
    and $07                                       ; $648F
    ld c, a                                       ; $6491
    ld b, $00                                     ; $6492
    ld hl, wShootBulletY                          ; $6494
    add hl, bc                                    ; $6497
    ld a, [hl]                                    ; $6498
    cp $a0                                        ; $6499
    ret c                                         ; $649B

    ; The enemy must be on screen too.
    ld hl, wShootEnemyY                           ; $649C
    add hl, de                                    ; $649F
    ld a, [hl]                                    ; $64A0
    cp $a0                                        ; $64A1
    ret nc                                        ; $64A3

    ld hl, wShootEnemyX                           ; $64A4
    add hl, de                                    ; $64A7
    ld a, [hl]                                    ; $64A8
    cp $50                                        ; $64A9
    ret nc                                        ; $64AB

    ; The bullet starts where the enemy is.
    ld hl, wShootEnemyX                           ; $64AC
    add hl, de                                    ; $64AF
    ld a, [hl]                                    ; $64B0
    ld hl, wShootBulletX                          ; $64B1
    add hl, bc                                    ; $64B4
    ld [hl], a                                    ; $64B5
    ld hl, wShootEnemyY                           ; $64B6
    add hl, de                                    ; $64B9
    ld a, [hl]                                    ; $64BA
    ld hl, wShootBulletY                          ; $64BB
    add hl, bc                                    ; $64BE
    ld [hl], a                                    ; $64BF
    ret                                           ; $64C0



; ================================================================================================================
; SpaceFever_ClearBullets
; Space Fever II: clears the enemy bullets.
; -- cross-references, generated from the code --
; Called by: SpaceFever_Boss_Init, SpaceFever_Wave0_Init, SpaceFever_Wave1_Init, SpaceFever_Wave2_Init,
;     SpaceFever_Wave3_Init
; Takes the address of: wShootBulletY
; ================================================================================================================
; C
SpaceFever_ClearBullets::
    ld a, $a0                                     ; $64C1
    ld hl, wShootBulletY                          ; $64C3
    ld b, $08                                     ; $64C6

jr_007_64c8:
    ld [hl+], a                                   ; $64C8
    dec b                                         ; $64C9
    jr nz, jr_007_64c8                            ; $64CA

    ret                                           ; $64CC



; ================================================================================================================
; SpaceFever_CountBullets
; Space Fever II (mode $07, the shooting game of PLAY): A = bullets on screen.
; -- cross-references, generated from the code --
; Called by: SpaceFever_Boss_EnemyFire, SpaceFever_Wave2_EnemyFire, SpaceFever_Wave2_Play
; Takes the address of: wShootBulletY
; ================================================================================================================
; C: A = bullets on screen
SpaceFever_CountBullets::
    ld hl, wShootBulletY                          ; $64CD
    ld bc, $0800                                  ; $64D0

jr_007_64d3:
    ld a, [hl+]                                   ; $64D3
    cp $a0                                        ; $64D4
    jr nc, jr_007_64d9                            ; $64D6

    inc c                                         ; $64D8

jr_007_64d9:
    dec b                                         ; $64D9
    jr nz, jr_007_64d3                            ; $64DA

    ld a, c                                       ; $64DC
    ret                                           ; $64DD



; ================================================================================================================
; SpaceFever_FireBulletPair
; Space Fever II (mode $07, the shooting game of PLAY): Alternates single / pair at x-16; x+16.
; -- cross-references, generated from the code --
; Called by: SpaceFever_Boss_EnemyFire
; Calls: SpaceFever_FireBulletAt
; Reads: wShootBulletPairToggle
; Writes: hScratchA, wShootBulletPairToggle
; ================================================================================================================
; C: alternates single / pair at x-16; x+16
SpaceFever_FireBulletPair::
    xor a                                         ; $64DE
    ldh [hScratchA], a                            ; $64DF
    ld a, [wShootBulletPairToggle]                ; $64E1
    inc a                                         ; $64E4
    and $01                                       ; $64E5
    ld [wShootBulletPairToggle], a                ; $64E7
    jr z, SpaceFever_FireBulletAt                 ; $64EA

    ld a, $f0                                     ; $64EC
    ldh [hScratchA], a                            ; $64EE
    call SpaceFever_FireBulletAt                  ; $64F0
    ld a, $10                                     ; $64F3
    ldh [hScratchA], a                            ; $64F5


; ================================================================================================================
; SpaceFever_FireBulletAt
; Space Fever II (mode $07, the shooting game of PLAY): Spawns one bullet slot from enemy DE with the x offset in
; scratch_a ($FF8A); called twice by SpaceFever_FireBulletPair (single bullet: falls through from the toggle).
; -- cross-references, generated from the code --
; Called by: SpaceFever_FireBulletPair
; Jumped to from: SpaceFever_FireBulletPair
; Takes the address of: hScratchA, wShootBulletRr, wShootBulletX, wShootBulletY, wShootEnemyX, wShootEnemyY
; ================================================================================================================
; C: spawns one bullet slot from enemy DE with the x offset in scratch_a ($FF8A); called twice by
; SpaceFever_FireBulletPair (single bullet: falls through from the toggle). L3 pass: not reached by the 206 BGB
; replays; executed in the organic runs of the core emulator ...
SpaceFever_FireBulletAt::
    ; The next of 8 slots; still on screen: no bullet.
    ld hl, wShootBulletRr                         ; $64F7
    inc [hl]                                      ; $64FA
    ld a, [hl]                                    ; $64FB
    and $07                                       ; $64FC
    ld c, a                                       ; $64FE
    ld b, $00                                     ; $64FF
    ld hl, wShootBulletY                          ; $6501
    add hl, bc                                    ; $6504
    ld a, [hl]                                    ; $6505
    cp $a0                                        ; $6506
    ret c                                         ; $6508

    ; The enemy must be on screen too.
    ld hl, wShootEnemyY                           ; $6509
    add hl, de                                    ; $650C
    ld a, [hl]                                    ; $650D
    cp $a0                                        ; $650E
    ret nc                                        ; $6510

    ld hl, wShootEnemyX                           ; $6511
    add hl, de                                    ; $6514
    ld a, [hl]                                    ; $6515
    cp $50                                        ; $6516
    ret nc                                        ; $6518

    ; The bullet starts at the enemy, moved sideways by the offset.
    ld hl, wShootEnemyX                           ; $6519
    add hl, de                                    ; $651C
    ld a, [hl]                                    ; $651D
    ld hl, hScratchA                              ; $651E
    add [hl]                                      ; $6521
    ld hl, wShootBulletX                          ; $6522
    add hl, bc                                    ; $6525
    ld [hl], a                                    ; $6526
    ld hl, wShootEnemyY                           ; $6527
    add hl, de                                    ; $652A
    ld a, [hl]                                    ; $652B
    ld hl, wShootBulletY                          ; $652C
    add hl, bc                                    ; $652F
    ld [hl], a                                    ; $6530
    ret                                           ; $6531



; ================================================================================================================
; SpaceFever_DrawBullets
; Space Fever II (mode $07, the shooting game of PLAY): 2 px down per frame; sprite $5D.
; -- cross-references, generated from the code --
; Called by: SpaceFever_Boss_Play, SpaceFever_Wave2_Play, SpaceFever_Wave3_Play
; Calls: Oam_AddMeta_B01_5D47
; Takes the address of: wShootBulletX, wShootBulletY
; ================================================================================================================
; C: 2 px down per frame; sprite $5D
SpaceFever_DrawBullets::
    ld de, $0007                                  ; $6532

    ; From slot 7 down to 0; a bullet from line $A0 on is gone.
jr_007_6535:
    ld hl, wShootBulletY                          ; $6535
    add hl, de                                    ; $6538
    ld a, [hl]                                    ; $6539
    cp $a0                                        ; $653A
    jr nc, jr_007_6551                            ; $653C

    ; 2 pixels down.
    inc a                                         ; $653E
    inc a                                         ; $653F
    ld [hl], a                                    ; $6540

    ; Its sprite.
    ld c, a                                       ; $6541
    ld hl, wShootBulletX                          ; $6542
    add hl, de                                    ; $6545
    ld a, [hl]                                    ; $6546
    add $48                                       ; $6547
    ld b, a                                       ; $6549
    ld a, $5d                                     ; $654A
    push de                                       ; $654C
    call Oam_AddMeta_B01_5D47                     ; $654D
    pop de                                        ; $6550

jr_007_6551:
    dec e                                         ; $6551
    bit 7, e                                      ; $6552
    jr z, jr_007_6535                             ; $6554

    ret                                           ; $6556



; ================================================================================================================
; SpaceFever_DecodePath
; Space Fever II (mode $07, the shooting game of PLAY): Run-length delta list to $CE00 x;y pairs (README 2.4).
; -- cross-references, generated from the code --
; Called by: SpaceFever_Boss_Init, SpaceFever_Wave0_Init, SpaceFever_Wave1_Init, SpaceFever_Wave2_Init,
;     SpaceFever_Wave3_Init
; ================================================================================================================
; C: run-length delta list to $CE00 x;y pairs (README 2.4)
SpaceFever_DecodePath::
    ; Two lists: all the X, then all the Y.
    xor a                                         ; $6557
    ld b, $02                                     ; $6558
    push de                                       ; $655A

    ; 0 ends a list.
jr_007_655b:
    ld c, [hl]                                    ; $655B
    inc hl                                        ; $655C
    inc c                                         ; $655D
    dec c                                         ; $655E
    jr z, jr_007_657d                             ; $655F

    bit 7, c                                      ; $6561
    jr nz, jr_007_656f                            ; $6563

    ; Up to 127: that many differences follow, one per point.
jr_007_6565:
    add [hl]                                      ; $6565
    ld [de], a                                    ; $6566
    inc hl                                        ; $6567
    inc de                                        ; $6568
    inc de                                        ; $6569
    dec c                                         ; $656A
    jr nz, jr_007_6565                            ; $656B

    jr jr_007_655b                                ; $656D

    ; Bit 7: a run. (count - 128) + 1 points with the same difference.
jr_007_656f:
    res 7, c                                      ; $656F
    inc c                                         ; $6571
    inc c                                         ; $6572

jr_007_6573:
    add [hl]                                      ; $6573
    ld [de], a                                    ; $6574
    inc de                                        ; $6575
    inc de                                        ; $6576
    dec c                                         ; $6577
    jr nz, jr_007_6573                            ; $6578

    inc hl                                        ; $657A
    jr jr_007_655b                                ; $657B

    ; The second list goes to the odd addresses.
jr_007_657d:
    pop de                                        ; $657D
    inc de                                        ; $657E
    push de                                       ; $657F
    xor a                                         ; $6580
    dec b                                         ; $6581
    jr nz, jr_007_655b                            ; $6582

    pop de                                        ; $6584
    ret                                           ; $6585



; ================================================================================================================
; SpaceFever_Collide_Waves
; Space Fever II (mode $07, the shooting game of PLAY): Shots vs enemies; enemies vs player; bullets vs
; player/shots.
; -- cross-references, generated from the code --
; Called by: Mode07_State02_Play
; Calls: SpaceFever_BulletVsPlayer, SpaceFever_EnemyVsPlayer, SpaceFever_ShotVsBullet, SpaceFever_ShotVsEnemy
; ================================================================================================================
; C: shots vs enemies; enemies vs player; bullets vs player/shots
SpaceFever_Collide_Waves::
    call SpaceFever_ShotVsEnemy                   ; $6586
    call SpaceFever_EnemyVsPlayer                 ; $6589
    call SpaceFever_BulletVsPlayer                ; $658C
    call SpaceFever_ShotVsBullet                  ; $658F
    ret                                           ; $6592



; ================================================================================================================
; SpaceFever_Collide_Boss
; Space Fever II (mode $07, the shooting game of PLAY): Shots vs boss; player collisions.
; -- cross-references, generated from the code --
; Called by: Mode07_State02_Play
; Calls: SpaceFever_BulletVsPlayer, SpaceFever_EnemyVsPlayer, SpaceFever_ShotVsBoss, SpaceFever_ShotVsBullet
; ================================================================================================================
; C: shots vs boss; player collisions
SpaceFever_Collide_Boss::
    call SpaceFever_ShotVsBoss                    ; $6593
    call SpaceFever_EnemyVsPlayer                 ; $6596
    call SpaceFever_BulletVsPlayer                ; $6599
    call SpaceFever_ShotVsBullet                  ; $659C
    ret                                           ; $659F



; ================================================================================================================
; SpaceFever_ShotVsEnemy
; Space Fever II: the player's shot against the enemies.
; -- cross-references, generated from the code --
; Called by: SpaceFever_Collide_Waves
; Calls: SpaceFever_EnemyHit
; Takes the address of: wShootEnemyX, wShootEnemyY, wShootShotX, wShootShotY
; ================================================================================================================
; C
SpaceFever_ShotVsEnemy::
    ld de, $0007                                  ; $65A0

    ; A shot from $FC up is off the screen.
jr_007_65a3:
    ld hl, wShootShotY                            ; $65A3
    add hl, de                                    ; $65A6
    ld a, [hl]                                    ; $65A7
    cp $fc                                        ; $65A8
    jr nc, jr_007_65d2                            ; $65AA

    ld bc, $0002                                  ; $65AC

    ; 8 pixels in Y,
jr_007_65af:
    push af                                       ; $65AF
    ld hl, wShootEnemyY                           ; $65B0
    add hl, bc                                    ; $65B3
    sub [hl]                                      ; $65B4
    add $08                                       ; $65B5
    cp $10                                        ; $65B7
    jr nc, jr_007_65cc                            ; $65B9

    ; 6 in X: a hit.
    ld hl, wShootShotX                            ; $65BB
    add hl, de                                    ; $65BE
    ld a, [hl]                                    ; $65BF
    ld hl, wShootEnemyX                           ; $65C0
    add hl, bc                                    ; $65C3
    sub [hl]                                      ; $65C4
    add $06                                       ; $65C5
    cp $0c                                        ; $65C7
    call c, SpaceFever_EnemyHit                   ; $65C9

jr_007_65cc:
    pop af                                        ; $65CC
    dec c                                         ; $65CD
    bit 7, c                                      ; $65CE
    jr z, jr_007_65af                             ; $65D0

jr_007_65d2:
    dec e                                         ; $65D2
    bit 7, e                                      ; $65D3
    jr z, jr_007_65a3                             ; $65D5

    ret                                           ; $65D7



; ================================================================================================================
; SpaceFever_EnemyHit
; Space Fever II (mode $07, the shooting game of PLAY): Double-shot bonus.
; -- cross-references, generated from the code --
; Called by: SpaceFever_ShotVsEnemy
; Reads: wShootDoubleHits, wShootFireCount
; Writes: wShootDoubleHits, wShootFlashTimer, wShootFlashXy
; Takes the address of: wShootEnemyState, wShootEnemyX, wShootEnemyY, wShootShotY
; ================================================================================================================
; C: double-shot bonus
SpaceFever_EnemyHit::
    ; It was hit before.
    ld hl, wShootEnemyState                       ; $65D8
    add hl, bc                                    ; $65DB
    ld a, [hl]                                    ; $65DC
    and a                                         ; $65DD
    ret nz                                        ; $65DE

    ; Hit; the shot is used up.
    ld [hl], $01                                  ; $65DF
    ld hl, wShootShotY                            ; $65E1
    add hl, de                                    ; $65E4
    ld [hl], $fc                                  ; $65E5

    ; Both shots of one press on their enemies: the double.
    ld a, [wShootFireCount]                       ; $65E7
    bit 0, a                                      ; $65EA
    jr z, jr_007_6614                             ; $65EC

    ld a, [wShootDoubleHits]                      ; $65EE
    inc a                                         ; $65F1
    ld [wShootDoubleHits], a                      ; $65F2
    cp $02                                        ; $65F5
    jr nz, jr_007_6614                            ; $65F7

    ; Bit 7 doubles the points; the flash lasts 45 frames,
    ld hl, wShootEnemyState                       ; $65F9
    add hl, bc                                    ; $65FC
    set 7, [hl]                                   ; $65FD
    ld a, $2d                                     ; $65FF
    ld [wShootFlashTimer], a                      ; $6601

    ; where the second enemy was.
    ld hl, wShootEnemyX                           ; $6604
    add hl, bc                                    ; $6607
    ld a, [hl]                                    ; $6608
    ld [wShootFlashXy], a                         ; $6609
    ld hl, wShootEnemyY                           ; $660C
    add hl, bc                                    ; $660F
    ld a, [hl]                                    ; $6610
    ld [wShootFlashXy + $1], a                    ; $6611

    ; C = 0 ends the caller's loop.
jr_007_6614:
    ld c, $00                                     ; $6614
    ret                                           ; $6616



; ================================================================================================================
; SpaceFever_EnemyVsPlayer
; Space Fever II: an enemy against the player.
; -- cross-references, generated from the code --
; Called by: SpaceFever_Collide_Boss, SpaceFever_Collide_Waves
; Calls: SpaceFever_PlayerDie
; Reads: wShootPlayerX, wSpriteAnimFrame
; Takes the address of: wShootEnemyX, wShootEnemyY
; ================================================================================================================
; C
SpaceFever_EnemyVsPlayer::
    ; The ship is exploding already.
    ld a, [wSpriteAnimFrame]                      ; $6617
    cp $02                                        ; $661A
    ret nc                                        ; $661C

    ; The ship is always at line $88.
    ld a, $88                                     ; $661D
    ld bc, $0002                                  ; $661F

    ; 6 pixels in Y,
jr_007_6622:
    push af                                       ; $6622
    ld hl, wShootEnemyY                           ; $6623
    add hl, bc                                    ; $6626
    sub [hl]                                      ; $6627
    add $06                                       ; $6628
    cp $0c                                        ; $662A
    jr nc, jr_007_663d                            ; $662C

    ; 6 in X: the ship is lost.
    ld a, [wShootPlayerX]                         ; $662E
    ld hl, wShootEnemyX                           ; $6631
    add hl, bc                                    ; $6634
    sub [hl]                                      ; $6635
    add $06                                       ; $6636
    cp $0c                                        ; $6638
    call c, SpaceFever_PlayerDie                  ; $663A

jr_007_663d:
    pop af                                        ; $663D
    dec c                                         ; $663E
    bit 7, c                                      ; $663F
    jr z, jr_007_6622                             ; $6641

    ret                                           ; $6643



; ================================================================================================================
; SpaceFever_PlayerDie
; Space Fever II: the player dies.
; -- cross-references, generated from the code --
; Called by: SpaceFever_EnemyVsPlayer
; Writes: wShootPlayerDied, wSpriteAnimFrame, wSpriteAnimTick
; ================================================================================================================
; C
SpaceFever_PlayerDie::
    ld a, $02                                     ; $6644
    ld [wSpriteAnimFrame], a                      ; $6646
    xor a                                         ; $6649
    ld [wSpriteAnimTick], a                       ; $664A
    ld a, $01                                     ; $664D
    ld [wShootPlayerDied], a                      ; $664F
    play_sfx4 SFX4_SPACE_FEVER_PLAYER_DEATH       ; $6652
    ret                                           ; $6659



; ================================================================================================================
; SpaceFever_BulletVsPlayer
; Space Fever II: an enemy bullet against the player.
; -- cross-references, generated from the code --
; Called by: SpaceFever_Collide_Boss, SpaceFever_Collide_Waves
; Calls: SpaceFever_PlayerDieB
; Reads: wShootPlayerX, wSpriteAnimFrame
; Takes the address of: wShootBulletX, wShootBulletY
; ================================================================================================================
; C
SpaceFever_BulletVsPlayer::
    ; The ship is exploding already.
    ld a, [wSpriteAnimFrame]                      ; $665A
    cp $02                                        ; $665D
    ret nc                                        ; $665F

    ; The ship is always at line $88.
    ld a, $88                                     ; $6660
    ld bc, $0007                                  ; $6662

    ; 6 pixels in Y,
jr_007_6665:
    push af                                       ; $6665
    ld hl, wShootBulletY                          ; $6666
    add hl, bc                                    ; $6669
    sub [hl]                                      ; $666A
    add $08                                       ; $666B
    cp $10                                        ; $666D
    jr nc, jr_007_6680                            ; $666F

    ; 6 in X: the ship is lost.
    ld a, [wShootPlayerX]                         ; $6671
    ld hl, wShootBulletX                          ; $6674
    add hl, bc                                    ; $6677
    sub [hl]                                      ; $6678
    add $04                                       ; $6679
    cp $08                                        ; $667B
    call c, SpaceFever_PlayerDieB                 ; $667D

jr_007_6680:
    pop af                                        ; $6680
    dec c                                         ; $6681
    bit 7, c                                      ; $6682
    jr z, jr_007_6665                             ; $6684

    ret                                           ; $6686



; ================================================================================================================
; SpaceFever_PlayerDieB
; Space Fever II (mode $07, the shooting game of PLAY): Duplicate of 6644.
; -- cross-references, generated from the code --
; Called by: SpaceFever_BulletVsPlayer
; Writes: wShootPlayerDied, wSpriteAnimFrame, wSpriteAnimTick
; ================================================================================================================
; C: duplicate of 6644
SpaceFever_PlayerDieB::
    ld a, $02                                     ; $6687
    ld [wSpriteAnimFrame], a                      ; $6689
    xor a                                         ; $668C
    ld [wSpriteAnimTick], a                       ; $668D
    ld a, $01                                     ; $6690
    ld [wShootPlayerDied], a                      ; $6692
    play_sfx4 SFX4_SPACE_FEVER_PLAYER_DEATH       ; $6695
    ret                                           ; $669C



; ================================================================================================================
; SpaceFever_ShotVsBullet
; Space Fever II: the player's shot against the enemy bullets.
; -- cross-references, generated from the code --
; Called by: SpaceFever_Collide_Boss, SpaceFever_Collide_Waves
; Calls: SpaceFever_ShotCancelsBullet
; Takes the address of: wShootBulletX, wShootBulletY, wShootShotX, wShootShotY
; ================================================================================================================
; C
SpaceFever_ShotVsBullet::
    ld de, $0007                                  ; $669D

    ; A shot from $FC up is off the screen.
jr_007_66a0:
    ld hl, wShootShotY                            ; $66A0
    add hl, de                                    ; $66A3
    ld a, [hl]                                    ; $66A4
    cp $fc                                        ; $66A5
    jr nc, jr_007_66cf                            ; $66A7

    ld bc, $0007                                  ; $66A9

    ; 8 pixels in Y,
jr_007_66ac:
    push af                                       ; $66AC
    ld hl, wShootBulletY                          ; $66AD
    add hl, bc                                    ; $66B0
    sub [hl]                                      ; $66B1
    add $03                                       ; $66B2
    cp $06                                        ; $66B4
    jr nc, jr_007_66c9                            ; $66B6

    ; 6 in X: a hit.
    ld hl, wShootShotX                            ; $66B8
    add hl, de                                    ; $66BB
    ld a, [hl]                                    ; $66BC
    ld hl, wShootBulletX                          ; $66BD
    add hl, bc                                    ; $66C0
    sub [hl]                                      ; $66C1
    add $03                                       ; $66C2
    cp $06                                        ; $66C4
    call c, SpaceFever_ShotCancelsBullet          ; $66C6

jr_007_66c9:
    pop af                                        ; $66C9
    dec c                                         ; $66CA
    bit 7, c                                      ; $66CB
    jr z, jr_007_66ac                             ; $66CD

jr_007_66cf:
    dec e                                         ; $66CF
    bit 7, e                                      ; $66D0
    jr z, jr_007_66a0                             ; $66D2

    ret                                           ; $66D4



; ================================================================================================================
; SpaceFever_ShotCancelsBullet
; Space Fever II: a shot cancels a bullet and scores.
; -- cross-references, generated from the code --
; Called by: SpaceFever_ShotVsBullet
; Calls: SpaceFever_AddScore
; Takes the address of: wShootBulletY, wShootShotY
; ================================================================================================================
; C
SpaceFever_ShotCancelsBullet::
    push bc                                       ; $66D5
    ld a, $01                                     ; $66D6
    call SpaceFever_AddScore                      ; $66D8
    pop bc                                        ; $66DB
    ld hl, wShootBulletY                          ; $66DC
    add hl, bc                                    ; $66DF
    ld [hl], $a0                                  ; $66E0
    ld hl, wShootShotY                            ; $66E2
    add hl, de                                    ; $66E5
    ld [hl], $fc                                  ; $66E6
    ret                                           ; $66E8



; ================================================================================================================
; SpaceFever_ShotVsBoss
; Space Fever II (mode $07, the shooting game of PLAY): Only in wave state 9.
; -- cross-references, generated from the code --
; Called by: SpaceFever_Collide_Boss
; Calls: SpaceFever_BossHit
; Reads: wShootBossMaskIdx, wSpriteAnimFrame
; Takes the address of: wCollisionMask0, wShootEnemyX, wShootEnemyY, wShootShotX, wShootShotY
; ================================================================================================================
; C: only in wave state 9
SpaceFever_ShotVsBoss::
    ld a, [wSpriteAnimFrame + $2]                 ; $66E9

    ; Only while the boss is alive.
    cp $05                                        ; $66EC
    ret nc                                        ; $66EE

    ; For each of the 8 shots on screen: inside the boss's 56 x 64 box?
    ld bc, $0007                                  ; $66EF

jr_007_66f2:
    ld hl, wShootShotY                            ; $66F2
    add hl, bc                                    ; $66F5
    ld a, [hl]                                    ; $66F6
    cp $fc                                        ; $66F7
    jr nc, jr_007_6735                            ; $66F9

    ld hl, wShootEnemyY                           ; $66FB
    sub [hl]                                      ; $66FE
    add $20                                       ; $66FF
    cp $38                                        ; $6701
    jr nc, jr_007_6735                            ; $6703

    ; The cell in the box (8 x 8 pixels) and the boss variant's mask: a set byte is a hit.
    and $f8                                       ; $6705
    ld e, a                                       ; $6707
    ld hl, wShootShotX                            ; $6708
    add hl, bc                                    ; $670B
    ld a, [hl]                                    ; $670C
    ld hl, wShootEnemyX                           ; $670D
    sub [hl]                                      ; $6710
    add $20                                       ; $6711
    cp $40                                        ; $6713
    jr nc, jr_007_6735                            ; $6715

    srl a                                         ; $6717
    srl a                                         ; $6719
    srl a                                         ; $671B
    add e                                         ; $671D
    ld e, a                                       ; $671E
    ld a, [wShootBossMaskIdx]                     ; $671F
    sla a                                         ; $6722
    sla a                                         ; $6724
    swap a                                        ; $6726
    add e                                         ; $6728
    ld e, a                                       ; $6729
    ld d, $00                                     ; $672A
    ld hl, wCollisionMask0                        ; $672C
    add hl, de                                    ; $672F
    ld a, [hl]                                    ; $6730
    and a                                         ; $6731
    call nz, SpaceFever_BossHit                   ; $6732

jr_007_6735:
    dec c                                         ; $6735
    bit 7, c                                      ; $6736
    jr z, jr_007_66f2                             ; $6738

    ret                                           ; $673A



; ================================================================================================================
; SpaceFever_BossHit
; Space Fever II (mode $07, the shooting game of PLAY): 50 hits kill it; bonus 50 x table[D88F].
; -- cross-references, generated from the code --
; Called by: SpaceFever_ShotVsBoss
; Calls: SpaceFever_AddScoreRepeat, SpaceFever_LoadBossTilesC
; Reads: wShootBossHits, wShootBossVariant
; Writes: wShootBossTimer
; Takes the address of: wShootBossHits, wShootShotY, wSpriteAnimFrame, wSpriteAnimTick
; ================================================================================================================
; C: 50 hits kill it; bonus 50 x table[D88F]
SpaceFever_BossHit::
    ; One more hit, out of 50.
    ld hl, wShootBossHits                         ; $673B
    inc [hl]                                      ; $673E
    ld a, [wShootBossHits]                        ; $673F
    cp $32                                        ; $6742
    jr nc, jr_007_6759                            ; $6744

    ; Not enough: it flinches.
    play_sfx3 SFX3_SPACE_FEVER_BOSS_HIT           ; $6746
    ld hl, wSpriteAnimFrame + $2                  ; $674D
    ld [hl], $03                                  ; $6750
    ld hl, wSpriteAnimTick + $2                   ; $6752
    ld [hl], $00                                  ; $6755
    jr jr_007_678b                                ; $6757

    ; The 50th: it explodes.
jr_007_6759:
    play_sfx1 SFX1_SPACE_FEVER_BOSS_DEATH         ; $6759
    push bc                                       ; $6760
    push de                                       ; $6761
    ld c, $03                                     ; $6762
    call SpaceFever_LoadBossTilesC                ; $6764
    pop de                                        ; $6767
    pop bc                                        ; $6768
    ld hl, wSpriteAnimFrame + $2                  ; $6769
    ld [hl], $05                                  ; $676C
    ld hl, wSpriteAnimTick + $2                   ; $676E
    ld [hl], $00                                  ; $6771
    xor a                                         ; $6773
    ld [wShootBossTimer], a                       ; $6774

    ; 50 points, 4 to 40 times.
    push bc                                       ; $6777
    ld a, [wShootBossVariant]                     ; $6778
    ld c, a                                       ; $677B
    ld b, $00                                     ; $677C
    ld hl, SpaceFever_BossHit_Tbl6792             ; $677E
    add hl, bc                                    ; $6781
    ld c, [hl]                                    ; $6782
    ld a, $50                                     ; $6783
    call SpaceFever_AddScoreRepeat                ; $6785
    pop bc                                        ; $6788
    ld c, $00                                     ; $6789

    ; The shot is used up.
jr_007_678b:
    ld hl, wShootShotY                            ; $678B
    add hl, bc                                    ; $678E
    ld [hl], $fc                                  ; $678F
    ret                                           ; $6791



; ================================================================================================================
; SpaceFever_BossHit_Tbl6792
; -- cross-references, generated from the code --
; Data: 5 bytes
; Shown on: mode $07 state $02 (Space Fever II - play)
; Address taken by: SpaceFever_BossHit
; ================================================================================================================
; C: auto: 5 bytes, bytes; referenced by SpaceFever_BossHit. L3 pass: no organic run reached it (BGB replays, BGB
; scenarios, core organic runs); C from the code: table read when the boss is hit (jr_007_6759)
SpaceFever_BossHit_Tbl6792::
    db $04, $08, $10, $20, $40


; ================================================================================================================
; SpaceFever_UpdateBest
; Space Fever II (mode $07, the shooting game of PLAY): Compares the score with DAA0-DAA3 (SRAM $10C5).
; -- cross-references, generated from the code --
; Called by: SpaceFever_AddScore
; Writes: wShootNewBestFlag
; Takes the address of: wBestShooter, wShootScoreBcd
; ================================================================================================================
; C: compares the score with DAA0-DAA3 (SRAM $10C5)
SpaceFever_UpdateBest::
    ; Compared from the high byte down; lower or equal: done.
    ld de, wShootScoreBcd + $3                    ; $6797
    ld hl, wBestShooter + $3                      ; $679A
    ld b, $04                                     ; $679D

jr_007_679f:
    ld a, [de]                                    ; $679F
    cp [hl]                                       ; $67A0
    ret c                                         ; $67A1

    jr nz, jr_007_67aa                            ; $67A2

    dec de                                        ; $67A4
    dec hl                                        ; $67A5
    dec b                                         ; $67A6
    jr nz, jr_007_679f                            ; $67A7

    ret                                           ; $67A9


    ; Higher: the new best, and a flag for the screen.
jr_007_67aa:
    ld de, wShootScoreBcd                         ; $67AA
    ld hl, wBestShooter                           ; $67AD
    ld b, $04                                     ; $67B0

jr_007_67b2:
    ld a, [de]                                    ; $67B2
    ld [hl+], a                                   ; $67B3
    inc de                                        ; $67B4
    dec b                                         ; $67B5
    jr nz, jr_007_67b2                            ; $67B6

    ld a, $01                                     ; $67B8
    ld [wShootNewBestFlag], a                     ; $67BA
    ret                                           ; $67BD



; ================================================================================================================
; SpaceFever_AddScoreRepeat
; Space Fever II (mode $07, the shooting game of PLAY): Repeated Bcd_AddSaturate.
; -- cross-references, generated from the code --
; Called by: SpaceFever_BossHit
; Calls: Bcd_AddSaturate
; Takes the address of: wShootScoreBcd
; ================================================================================================================
; C: repeated Bcd_AddSaturate
SpaceFever_AddScoreRepeat::
    dec c                                         ; $67BE

jr_007_67bf:
    push af                                       ; $67BF
    ld hl, wShootScoreBcd                         ; $67C0
    ld b, $04                                     ; $67C3
    call Bcd_AddSaturate                          ; $67C5
    pop af                                        ; $67C8
    dec c                                         ; $67C9
    jr nz, jr_007_67bf                            ; $67CA


; ================================================================================================================
; SpaceFever_AddScore
; Space Fever II (mode $07, the shooting game of PLAY): A = points (BCD) to $D868-$D86B; then draws at $980A.
; -- cross-references, generated from the code --
; Called by: Mode07_State00_Init, Mode07_State01_Start, SpaceFever_ShotCancelsBullet, SpaceFever_Wave0_ReapKilled,
;     SpaceFever_Wave1_ReapKilled, SpaceFever_Wave2_ReapKilled, SpaceFever_Wave3_ReapKilled
; Calls: Bcd_AddSaturate, SpaceFever_DrawScore, SpaceFever_UpdateBest
; Takes the address of: wShootScoreBcd
; ================================================================================================================
; C: A = points (BCD) to $D868-$D86B; then draws at $980A
SpaceFever_AddScore::
    push de                                       ; $67CC
    ld hl, wShootScoreBcd                         ; $67CD
    ld b, $04                                     ; $67D0
    call Bcd_AddSaturate                          ; $67D2
    call SpaceFever_UpdateBest                    ; $67D5
    ld de, wShootScoreBcd + $3                    ; $67D8
    ld hl, $980a                                  ; $67DB
    call SpaceFever_DrawScore                     ; $67DE
    pop de                                        ; $67E1
    ret                                           ; $67E2



; ================================================================================================================
; SpaceFever_LoadHudTiles
; Space Fever II: the HUD tiles.
; -- cross-references, generated from the code --
; Called by: Mode07_State01_Start
; Calls: SpaceFever_CopyTextRows, Vram_CopyFromBank
; ================================================================================================================
; C
SpaceFever_LoadHudTiles::
    farcopy Vram_CopyFromBank, Gfx_21_4750_SpaceFever_LoadHudTiles, $9750, $0060 ; $67E3
    farcopy Vram_CopyFromBank, Gfx_21_4850_SpaceFever_LoadHudTiles, $8850, $0060 ; $67F1
    ld a, BANK(Map_22_7F40_SpaceFever_LoadHudTiles); $67FF
    ld hl, Map_22_7F40_SpaceFever_LoadHudTiles    ; $6801
    ld de, $98c9                                  ; $6804
    ld b, $06                                     ; $6807
    call SpaceFever_CopyTextRows                  ; $6809
    ret                                           ; $680C



; ================================================================================================================
; SpaceFever_DrawGameOverHud
; Space Fever II: the game-over HUD.
; -- cross-references, generated from the code --
; Called by: Mode07_State02_Play
; Calls: SpaceFever_CopyTextRows, SpaceFever_DrawScore
; Takes the address of: wShootScoreBcd
; ================================================================================================================
; C
SpaceFever_DrawGameOverHud::
    ; The upper part of the panel.
    ld a, BANK(Src_27_66F0_Tbl53A6_5)             ; $680D
    ld hl, Src_27_66F0_Tbl53A6_5 + $180           ; $680F
    ld de, $9889                                  ; $6812
    ld b, $05                                     ; $6815
    call SpaceFever_CopyTextRows                  ; $6817

    ; The score.
    ld de, wShootScoreBcd + $3                    ; $681A
    ld hl, $992a                                  ; $681D
    call SpaceFever_DrawScore                     ; $6820

    ; The lower part.
    ld a, BANK(Src_27_66F0_Tbl53A6_5)             ; $6823
    ld hl, Src_27_66F0_Tbl53A6_5 + $260           ; $6825
    ld de, $9969                                  ; $6828
    ld b, $03                                     ; $682B
    call SpaceFever_CopyTextRows                  ; $682D
    ret                                           ; $6830



; ================================================================================================================
; SpaceFever_DrawBestHud
; Space Fever II: the best-score HUD.
; -- cross-references, generated from the code --
; Called by: Mode07_State02_Play
; Calls: SpaceFever_CopyTextRows, SpaceFever_DrawScore, Vram_CopyFromBank
; Takes the address of: wBestShooter
; ================================================================================================================
; C
SpaceFever_DrawBestHud::
    ; The tiles, then the upper part of the panel.
    farcopy Vram_CopyFromBank, Sheet_MinigamesSpaceFeverIi_21_49FC_Part4C00, $9750, $0060 ; $6831
    farcopy Vram_CopyFromBank, Gfx_21_4C60_SpaceFever_DrawBestHud, $8850, $0060 ; $683F
    ld a, BANK(Src_27_66F0_Tbl53A6_5)             ; $684D
    ld hl, Src_27_66F0_Tbl53A6_5 + $2C0           ; $684F
    ld de, $9889                                  ; $6852
    ld b, $05                                     ; $6855
    call SpaceFever_CopyTextRows                  ; $6857

    ; The best score.
    ld de, wBestShooter + $3                      ; $685A
    ld hl, $992a                                  ; $685D
    call SpaceFever_DrawScore                     ; $6860

    ; The lower part.
    ld a, BANK(Src_27_66F0_Tbl53A6_5)             ; $6863
    ld hl, Src_27_66F0_Tbl53A6_5 + $3A0           ; $6865
    ld de, $9969                                  ; $6868
    ld b, $03                                     ; $686B
    call SpaceFever_CopyTextRows                  ; $686D
    ret                                           ; $6870



; ================================================================================================================
; SpaceFever_DrawScore
; Space Fever II (mode $07, the shooting game of PLAY): 8 BCD digits with leading zeros skipped.
; -- cross-references, generated from the code --
; Called by: SpaceFever_AddScore, SpaceFever_DrawBestHud, SpaceFever_DrawGameOverHud
; Calls: SpaceFever_DrawDigit
; ================================================================================================================
; C: 8 BCD digits with leading zeros skipped
SpaceFever_DrawScore::
    ; 4 bytes. C = 10: the blank, in place of a leading 0.
    ld bc, $040a                                  ; $6871

jr_007_6874:
    ld a, [de]                                    ; $6874
    swap a                                        ; $6875
    call SpaceFever_DrawDigit                     ; $6877

    ; The last digit is always drawn.
    ld a, b                                       ; $687A
    cp $01                                        ; $687B
    jr nz, jr_007_6881                            ; $687D

    ld c, $00                                     ; $687F

jr_007_6881:
    ld a, [de]                                    ; $6881
    call SpaceFever_DrawDigit                     ; $6882
    dec de                                        ; $6885
    dec b                                         ; $6886
    jr nz, jr_007_6874                            ; $6887

    ret                                           ; $6889



; ================================================================================================================
; SpaceFever_DrawDigit
; Space Fever II: one digit of the score.
; -- cross-references, generated from the code --
; Called by: SpaceFever_DrawScore
; Calls: Vram_WriteByteSafe
; ================================================================================================================
; C
SpaceFever_DrawDigit::
    ; From the first digit that is not 0, C is 0.
    push de                                       ; $688A
    push hl                                       ; $688B
    and $0f                                       ; $688C
    jr z, jr_007_6892                             ; $688E

    ld c, $00                                     ; $6890

    ; The upper half of the digit,
jr_007_6892:
    or c                                          ; $6892
    sla a                                         ; $6893
    ld e, a                                       ; $6895
    ld d, $00                                     ; $6896
    ld hl, SpaceFever_DigitTileTbl                ; $6898
    add hl, de                                    ; $689B
    ld a, [hl+]                                   ; $689C
    ld e, [hl]                                    ; $689D
    pop hl                                        ; $689E
    push hl                                       ; $689F
    call Vram_WriteByteSafe                       ; $68A0

    ; and the lower half on the row below.
    ld a, l                                       ; $68A3
    add $20                                       ; $68A4
    ld l, a                                       ; $68A6
    jr nc, jr_007_68aa                            ; $68A7

    inc h                                         ; $68A9

jr_007_68aa:
    ld a, e                                       ; $68AA
    call Vram_WriteByteSafe                       ; $68AB
    pop hl                                        ; $68AE
    pop de                                        ; $68AF
    inc hl                                        ; $68B0
    ret                                           ; $68B1



; ================================================================================================================
; SpaceFever_DigitTileTbl
; -- cross-references, generated from the code --
; Data: 22 bytes
; Shown on: mode $07 state $00 (Space Fever II - init), mode $07 state $01 (Space Fever II - start), mode $07
;     state $02 (Space Fever II - play)
; Address taken by: SpaceFever_DrawDigit
; ================================================================================================================
; C: L3 pass: read in BGB in 13 replay(s) of the organic corpus, modes 07 (roms/jp_rev_a/experiments/l3_names/)
SpaceFever_DigitTileTbl::
    db $60, $61, $62, $63, $64, $65, $64, $66, $67, $68, $69, $6a, $69, $57, $64, $63
    db $60, $58, $60, $68, $bf, $bf


; ================================================================================================================
; SpaceFever_DrawChoiceText
; Space Fever II: the text of the choice menu.
; -- cross-references, generated from the code --
; Called by: Mode07_State01_Start, Mode07_State03_GameOverMenu, Mode07_State04_PauseMenu
; Calls: SpaceFever_CopyTextRows
; ================================================================================================================
; C
SpaceFever_DrawChoiceText::
    ld a, BANK(Map_25_55C0_Mode07_State00_Init)   ; $68C8
    ld hl, Map_25_55C0_Mode07_State00_Init + $89  ; $68CA
    ld de, $9889                                  ; $68CD
    ld b, $0a                                     ; $68D0
    call SpaceFever_CopyTextRows                  ; $68D2
    ret                                           ; $68D5



; ================================================================================================================
; SpaceFever_CopyTextRows
; Space Fever II (mode $07, the shooting game of PLAY): B rows of 10 tiles from bank A to HL.
; -- cross-references, generated from the code --
; Called by: SpaceFever_DrawBestHud, SpaceFever_DrawChoiceText, SpaceFever_DrawGameOverHud,
;     SpaceFever_LoadHudTiles
; Calls: Vram_CopyFromBank
; ================================================================================================================
; C: B rows of 10 tiles from bank A to HL
SpaceFever_CopyTextRows::
    ; One row, 10 tiles.
    push af                                       ; $68D6
    push bc                                       ; $68D7
    push de                                       ; $68D8
    push hl                                       ; $68D9
    ld bc, $000a                                  ; $68DA
    call Vram_CopyFromBank                        ; $68DD

    ; The next row, in VRAM and in the map.
    pop hl                                        ; $68E0
    pop de                                        ; $68E1
    pop bc                                        ; $68E2
    ld a, l                                       ; $68E3
    add $20                                       ; $68E4
    ld l, a                                       ; $68E6
    jr nc, jr_007_68ea                            ; $68E7

    inc h                                         ; $68E9

jr_007_68ea:
    ld a, e                                       ; $68EA
    add $20                                       ; $68EB
    ld e, a                                       ; $68ED
    jr nc, jr_007_68f1                            ; $68EE

    inc d                                         ; $68F0

jr_007_68f1:
    pop af                                        ; $68F1
    dec b                                         ; $68F2
    jr nz, SpaceFever_CopyTextRows                ; $68F3

    ret                                           ; $68F5



; ================================================================================================================
; SpaceFever_LoadBossTilesA
; Space Fever II: the boss tiles to $8000.
; -- cross-references, generated from the code --
; Called by: SpaceFever_Boss_Init
; Calls: Photo_FarGetAddress, SpaceFever_CopyBossTiles, SpaceFever_GetBossGfxBank
; Writes: hFarcallAArg
; ================================================================================================================
; C: VRAM $8000
SpaceFever_LoadBossTilesA::
    call SpaceFever_GetBossGfxBank                ; $68F6
    ldh [hFarcallAArg], a                         ; $68F9
    farcall Photo_FarGetAddress                   ; $68FB
    ld de, $8000                                  ; $6903
    call SpaceFever_CopyBossTiles                 ; $6906
    ret                                           ; $6909



; ================================================================================================================
; SpaceFever_LoadBossTilesB
; Space Fever II: the boss tiles to $8400.
; -- cross-references, generated from the code --
; Called by: SpaceFever_Boss_Init
; Calls: Photo_FarGetAddress, SpaceFever_CopyBossTiles, SpaceFever_GetBossGfxBank
; Writes: hFarcallAArg
; ================================================================================================================
; C: VRAM $8400
SpaceFever_LoadBossTilesB::
    call SpaceFever_GetBossGfxBank                ; $690A
    ldh [hFarcallAArg], a                         ; $690D
    farcall Photo_FarGetAddress                   ; $690F
    ld de, $8400                                  ; $6917
    call SpaceFever_CopyBossTiles                 ; $691A
    ret                                           ; $691D



; ================================================================================================================
; SpaceFever_LoadBossTilesC
; Space Fever II: the boss tiles to $8C00.
; -- cross-references, generated from the code --
; Called by: Mode07_State04_PauseMenu, SpaceFever_Boss_Init, SpaceFever_BossHit
; Calls: Photo_FarGetAddress, SpaceFever_CopyBossTiles, SpaceFever_GetBossGfxBank
; Writes: hFarcallAArg
; ================================================================================================================
; C: VRAM $8C00
SpaceFever_LoadBossTilesC::
    call SpaceFever_GetBossGfxBank                ; $691E
    ldh [hFarcallAArg], a                         ; $6921
    farcall Photo_FarGetAddress                   ; $6923
    ld de, $8c00                                  ; $692B
    call SpaceFever_CopyBossTiles                 ; $692E
    ret                                           ; $6931



; ================================================================================================================
; SpaceFever_GetBossGfxBank
; Space Fever II: the bank of the boss graphics.
; -- cross-references, generated from the code --
; Called by: SpaceFever_LoadBossTilesA, SpaceFever_LoadBossTilesB, SpaceFever_LoadBossTilesC
; Reads: wShootBossVariant
; Takes the address of: wGamefacePresent
; ================================================================================================================
; C
SpaceFever_GetBossGfxBank::
    push bc                                       ; $6932
    ld a, [wShootBossVariant]                     ; $6933
    cp $02                                        ; $6936
    jr nz, jr_007_6942                            ; $6938

    ; Variant 2 (the third boss) becomes 3 when there is no Game Face.
    ld hl, wGamefacePresent                       ; $693A
    bit 0, [hl]                                   ; $693D
    jr nz, jr_007_6942                            ; $693F

    inc a                                         ; $6941

    ; The group from the table.
jr_007_6942:
    ld c, a                                       ; $6942
    ld b, $00                                     ; $6943
    ld hl, SpaceFever_BossGfxBankTbl              ; $6945
    add hl, bc                                    ; $6948
    ld a, [hl]                                    ; $6949
    pop bc                                        ; $694A
    ret                                           ; $694B



; ================================================================================================================
; SpaceFever_BossGfxBankTbl
; -- cross-references, generated from the code --
; Data: 4 bytes
; Shown on: mode $07 state $04 (Space Fever II - target menu b)
; Address taken by: SpaceFever_GetBossGfxBank
; ================================================================================================================
; C: 05 04 06 01
SpaceFever_BossGfxBankTbl::
    db $05, $04, $06, $01


; ================================================================================================================
; SpaceFever_CopyBossTiles
; Space Fever II: copies the boss tiles.
; -- cross-references, generated from the code --
; Called by: SpaceFever_LoadBossTilesA, SpaceFever_LoadBossTilesB, SpaceFever_LoadBossTilesC
; Calls: SpaceFever_ClearVramBlock, Vram_CopyFromBank_4
; Reads: hScratchA
; Writes: hScratchA
; ================================================================================================================
; C
SpaceFever_CopyBossTiles::
    ; 3 blocks of 8 tiles: each tile, then the one 8 further.
    ldh [hScratchA], a                            ; $6950
    ld b, $03                                     ; $6952

jr_007_6954:
    push bc                                       ; $6954
    ld c, $08                                     ; $6955

jr_007_6957:
    push bc                                       ; $6957
    ld bc, $0010                                  ; $6958
    ldh a, [hScratchA]                            ; $695B
    call Vram_CopyFromBank_4                      ; $695D
    ld bc, $0070                                  ; $6960
    add hl, bc                                    ; $6963
    ld bc, $0010                                  ; $6964
    ldh a, [hScratchA]                            ; $6967
    call Vram_CopyFromBank_4                      ; $6969
    ld bc, $ff80                                  ; $696c: $01 $80 $ff (a number, not a RAM address: ram_exclude)
    add hl, bc                                    ; $696F
    pop bc                                        ; $6970
    dec c                                         ; $6971
    jr nz, jr_007_6957                            ; $6972

    ; The next block.
    ld bc, $0080                                  ; $6974
    add hl, bc                                    ; $6977
    pop bc                                        ; $6978
    dec b                                         ; $6979
    jr nz, jr_007_6954                            ; $697A

    ; The last 8 tiles are alone: a cleared tile takes the other place.
    ld b, $08                                     ; $697C

jr_007_697e:
    push bc                                       ; $697E
    ld bc, $0010                                  ; $697F
    ldh a, [hScratchA]                            ; $6982
    call Vram_CopyFromBank_4                      ; $6984
    call SpaceFever_ClearVramBlock                ; $6987
    pop bc                                        ; $698A
    dec b                                         ; $698B
    jr nz, jr_007_697e                            ; $698C

    ret                                           ; $698E



; ================================================================================================================
; SpaceFever_ClearVramBlock
; Space Fever II: clears a block of VRAM.
; -- cross-references, generated from the code --
; Called by: SpaceFever_CopyBossTiles
; Calls: Vram_ClearSafe
; ================================================================================================================
; C: L3 pass: executed in BGB in 7 replay(s) of the organic corpus, modes 07 (roms/jp_rev_a/experiments/l3_names/)
SpaceFever_ClearVramBlock::
    push hl                                       ; $698F
    ld h, d                                       ; $6990
    ld l, e                                       ; $6991
    ld bc, $0010                                  ; $6992
    call Vram_ClearSafe                           ; $6995
    ld d, h                                       ; $6998
    ld e, l                                       ; $6999
    pop hl                                        ; $699A
    ret                                           ; $699B



; ================================================================================================================
; SaveDialog_Far
; The save dialog (bank 7), a far call from the editors (PAINT, STAMP, hot spots): the target in
; `wSaveTargetPhoto`, what to store in `wSaveDialogWhat` (bit 0 the picture, bit 1 the hot spots). Two windows
; (BGB): SAVE, 「セーブしますか？」 (save? A yes, B no: A stores), then EXIT, 「おわりますか？」 (quit?), whose answer goes to
; `wSaveDialogResult` (A: 0, the caller leaves; B: $FF, back to editing). A target of $1E or more skips the SAVE
; window. Substates in `wSubstate`.
; -- cross-references, generated from the code --
; Called by: Mode10_State09_SaveDialog, Mode11_State07_SaveDialog, Mode1A_State0E_FarSaveRoutine
; Reads: wSubstate
; ================================================================================================================
; C: save-photo dialog (far call from banks 3/4; 6 substates)
SaveDialog_Far::
    ld a, [wSubstate]                             ; $699C
    rst Rst18_JumpTable                           ; $699F


; ================================================================================================================
; SaveDialog_SubstateTbl
; -- cross-references, generated from the code --
; Data: 12 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C
SaveDialog_SubstateTbl::
    dw SaveDialog_Substate0_Init
    dw SaveDialog_Substate1_WaitKey
    dw SaveDialog_Substate2_Answer
    dw SaveDialog_Substate3_ExitInit
    dw SaveDialog_Substate4_WaitKey
    dw SaveDialog_Substate5_Finish


; ================================================================================================================
; SaveDialog_Substate0_Init
; Save dialog substate 0: a target of $1E or more goes straight to the EXIT window (substate 3); otherwise the
; SAVE window (`Gfx_21_65C0_SaveDialog_Substate0_Init`, `Map_27_7090_SaveDialog_Substate0_Init`: 「セーブしますか？」, A yes
; / B no) slides in (substate 1).
; -- cross-references, generated from the code --
; Calls: Oam_ClearShadow, SaveDialog_SlideIn, Vram_CopyFromBank
; Reads: wSaveTargetPhoto
; Writes: wSaveDialogScratch, wSubstate
; Takes the address of: wSubstate
; Listed in: SaveDialog_SubstateTbl
; ================================================================================================================
; C: a target of $1E or more skips the SAVE window and goes to substate 3, the EXIT window (BGB)
SaveDialog_Substate0_Init::
    ld a, [wSaveTargetPhoto]                      ; $69AC
    cp $1e                                        ; $69AF
    jr c, jr_007_69bb                             ; $69B1

    ; A stock picture cannot be saved over: only EXIT.
    ld a, $03                                     ; $69B3
    ld [wSubstate], a                             ; $69B5
    jp Far_Call_Return                            ; $69B8


    ; Tiles and map of the SAVE window, then it slides in.
jr_007_69bb:
    farcopy Vram_CopyFromBank, Gfx_21_65C0_SaveDialog_Substate0_Init, $8b00, $04f0 ; $69BB
    farcopy Vram_CopyFromBank, Map_27_7090_SaveDialog_Substate0_Init, $9c00, $0120 ; $69C9
    xor a                                         ; $69D7
    ld [wSaveDialogScratch], a                    ; $69D8
    call Oam_ClearShadow                          ; $69DB
    call SaveDialog_SlideIn                       ; $69DE
    ld hl, wSubstate                              ; $69E1
    inc [hl]                                      ; $69E4
    jp Far_Call_Return                            ; $69E5



; ================================================================================================================
; SaveDialog_Substate1_WaitKey
; The save dialog: waits for A or B.
; -- cross-references, generated from the code --
; Reads: hKeysNew
; Writes: wAbResult
; Takes the address of: wSubstate
; Listed in: SaveDialog_SubstateTbl
; ================================================================================================================
; C
SaveDialog_Substate1_WaitKey::
    ldh a, [hKeysNew]                             ; $69E8
    and PADF_A | PADF_B                           ; $69EA
    ld [wAbResult], a                             ; $69EC
    jp z, Far_Call_Return                         ; $69EF

    ld hl, wSubstate                              ; $69F2
    inc [hl]                                      ; $69F5
    jp Far_Call_Return                            ; $69F6



; ================================================================================================================
; SaveDialog_Substate2_Answer
; Save dialog substate 2: the SAVE window slides out; A stores (`SaveDialog_StoreEditedPhoto`); either way on to
; the EXIT window (substate 3).
; -- cross-references, generated from the code --
; Calls: SaveDialog_SlideOut, SaveDialog_StoreEditedPhoto
; Reads: wAbResult, wSaveTargetPhoto
; Takes the address of: wSubstate
; Listed in: SaveDialog_SubstateTbl
; ================================================================================================================
; C: A saves the photo
SaveDialog_Substate2_Answer::
    call SaveDialog_SlideOut                      ; $69F9
    ld a, [wAbResult]                             ; $69FC
    bit 0, a                                      ; $69FF
    jr z, jr_007_6a0b                             ; $6A01

    ld a, [wSaveTargetPhoto]                      ; $6A03
    cp $1e                                        ; $6A06
    call c, SaveDialog_StoreEditedPhoto           ; $6A08

jr_007_6a0b:
    ld hl, wSubstate                              ; $6A0B
    inc [hl]                                      ; $6A0E
    jp Far_Call_Return                            ; $6A0F



; ================================================================================================================
; SaveDialog_StoreEditedPhoto
; Stores what `wSaveDialogWhat` asks: bit 0, the picture read back from VRAM (`$9000`, `$8800`, `$8000`: 3,584
; bytes into `wPhotoImage`) into the target photo (`Photo_StoreImage_Far`) or, when the doodle came from
; SHUTTERBUG, into the Game Face (`GameFace_Store_Far`); bit 1, the hot spots
; (`Photo_StoreHotspotsTranslated_Far`).
; -- cross-references, generated from the code --
; Called by: SaveDialog_Substate2_Answer
; Calls: GameFace_Store_Far, Photo_StoreHotspotsTranslated_Far, Photo_StoreImage_Far, Vram_CopyFromBank_4
; Reads: wDoodleFromShutterbug, wSaveDialogWhat, wSaveTargetPhoto
; Writes: hFarcallAArg
; Takes the address of: wPhotoImage
; ================================================================================================================
; C: VRAM to $C000 buffer; far calls 02:47C4 / 02:4C37 / 02:488F
SaveDialog_StoreEditedPhoto::
    ld a, [wSaveDialogWhat]                       ; $6A12
    bit 0, a                                      ; $6A15
    jr z, jr_007_6a62                             ; $6A17

    ; The picture is read back from VRAM, in its three pieces.
    ld a, $00                                     ; $6A19
    ld hl, $9000                                  ; $6A1B
    ld de, wPhotoImage                            ; $6A1E
    ld bc, $0800                                  ; $6A21
    call Vram_CopyFromBank_4                      ; $6A24
    ld a, $00                                     ; $6A27
    ld hl, $8800                                  ; $6A29
    ld de, wPhotoImage + $800                     ; $6A2C
    ld bc, $0100                                  ; $6A2F
    call Vram_CopyFromBank_4                      ; $6A32
    ld a, $00                                     ; $6A35
    ld hl, $8000                                  ; $6A37
    ld de, wPhotoImage + $900                     ; $6A3A
    ld bc, $0500                                  ; $6A3D
    call Vram_CopyFromBank_4                      ; $6A40
    ld a, [wDoodleFromShutterbug]                 ; $6A43
    and a                                         ; $6A46
    jr nz, jr_007_6a58                            ; $6A47

    ; Into the photo it came from.
    ld a, [wSaveTargetPhoto]                      ; $6A49
    ldh [hFarcallAArg], a                         ; $6A4C
    farcall Photo_StoreImage_Far                  ; $6A4E
    jr jr_007_6a62                                ; $6A56

    ; From SHUTTERBUG: into the Game Face.
jr_007_6a58:
    ldh [hFarcallAArg], a                         ; $6A58
    farcall GameFace_Store_Far                    ; $6A5A

    ; The hotspots have changed too.
jr_007_6a62:
    ld a, [wSaveDialogWhat]                       ; $6A62
    bit 1, a                                      ; $6A65
    ret z                                         ; $6A67

    ld a, [wSaveTargetPhoto]                      ; $6A68
    ldh [hFarcallAArg], a                         ; $6A6B
    farcall Photo_StoreHotspotsTranslated_Far     ; $6A6D
    ret                                           ; $6A75



; ================================================================================================================
; SaveDialog_Substate3_ExitInit
; Save dialog substate 3: the EXIT window slides in (`Gfx_1E_7800_SaveDialog_Substate3_ExitInit`,
; `Map_24_7C20_SaveDialog_Substate3_ExitInit_Part7EE0`: 「おわりますか？」, quit? A yes / B no; BGB). The old name said
; album full: the window is the quit question, shown after every SAVE window too.
; -- cross-references, generated from the code --
; Calls: Oam_ClearShadow, SaveDialog_SlideIn, Vram_CopyFromBank
; Writes: wSaveDialogScratch
; Takes the address of: wSubstate
; Listed in: SaveDialog_SubstateTbl
; ================================================================================================================
; C: album-full message. L3 pass: executed in BGB in 1 replay(s) of the organic corpus, modes 10
; (roms/jp_rev_a/experiments/l3_names/)
SaveDialog_Substate3_ExitInit::
    farcopy Vram_CopyFromBank, Gfx_1E_7800_SaveDialog_Substate3_ExitInit, $8b00, $04f0 ; $6A76
    farcopy Vram_CopyFromBank, Map_24_7C20_SaveDialog_Substate3_ExitInit_Part7EE0, $9c00, $0120 ; $6A84
    xor a                                         ; $6A92
    ld [wSaveDialogScratch], a                    ; $6A93
    call Oam_ClearShadow                          ; $6A96
    call SaveDialog_SlideIn                       ; $6A99
    ld hl, wSubstate                              ; $6A9C
    inc [hl]                                      ; $6A9F
    jp Far_Call_Return                            ; $6AA0



; ================================================================================================================
; SaveDialog_Substate4_WaitKey
; Save dialog substate 4: waits for A or B on the EXIT window.
; -- cross-references, generated from the code --
; Reads: hKeysNew
; Writes: wAbResult
; Takes the address of: wSubstate
; Listed in: SaveDialog_SubstateTbl
; ================================================================================================================
; C: L3 pass: executed in BGB in 1 replay(s) of the organic corpus, modes 10 (roms/jp_rev_a/experiments/l3_names/)
SaveDialog_Substate4_WaitKey::
    ldh a, [hKeysNew]                             ; $6AA3
    and PADF_A | PADF_B                           ; $6AA5
    ld [wAbResult], a                             ; $6AA7
    jp z, Far_Call_Return                         ; $6AAA

    ld hl, wSubstate                              ; $6AAD
    inc [hl]                                      ; $6AB0
    jp Far_Call_Return                            ; $6AB1



; ================================================================================================================
; SaveDialog_Substate5_Finish
; Save dialog substate 5: the EXIT window slides out; `wSaveDialogResult` = 0 for A (quit), $FF for B (go on
; editing); the caller's next state.
; -- cross-references, generated from the code --
; Calls: SaveDialog_SlideOut
; Reads: wAbResult
; Writes: wSaveDialogResult
; Listed in: SaveDialog_SubstateTbl
; ================================================================================================================
; C: save_dialog_result := 0 (A) or $FF
SaveDialog_Substate5_Finish::
    call SaveDialog_SlideOut                      ; $6AB4
    ld a, [wAbResult]                             ; $6AB7
    bit 0, a                                      ; $6ABA
    jr z, jr_007_6ac1                             ; $6ABC

    xor a                                         ; $6ABE
    jr jr_007_6ac3                                ; $6ABF

jr_007_6ac1:
    ld a, $ff                                     ; $6AC1

jr_007_6ac3:
    ld [wSaveDialogResult], a                     ; $6AC3
    next_state                                    ; $6AC6
    jp Far_Call_Return                            ; $6ACA



; ================================================================================================================
; SaveDialog_SlideOut
; The save dialog (bank 7): Window moves down with the WY delta table; sound $12.
; -- cross-references, generated from the code --
; Called by: SaveDialog_Substate2_Answer, SaveDialog_Substate5_Finish
; Reads: hWyShadow
; Writes: hWyShadow
; ================================================================================================================
; C: window moves down with the WY delta table; sound $12
SaveDialog_SlideOut::
    ; 36 steps from the table, one a frame.
    play_sfx1 SFX1_PANEL_OPEN                     ; $6ACD
    ld hl, Slide_WyDeltaTbl                       ; $6AD4
    ld b, $24                                     ; $6AD7

    ; One step added to the window's Y.
jr_007_6ad9:
    push bc                                       ; $6AD9
    push hl                                       ; $6ADA
    ldh a, [hWyShadow]                            ; $6ADB
    add [hl]                                      ; $6ADD
    ldh [hWyShadow], a                            ; $6ADE
    rst Rst08_WaitVBlank                          ; $6AE0
    pop hl                                        ; $6AE1
    pop bc                                        ; $6AE2
    inc hl                                        ; $6AE3
    dec b                                         ; $6AE4
    jr nz, jr_007_6ad9                            ; $6AE5

    ret                                           ; $6AE7



; ================================================================================================================
; SaveDialog_SlideIn
; The save dialog: slides it in (sound $13).
; -- cross-references, generated from the code --
; Called by: SaveDialog_Substate0_Init, SaveDialog_Substate3_ExitInit
; Reads: hWyShadow
; Writes: hWyShadow
; ================================================================================================================
; C: sound $13
SaveDialog_SlideIn::
    ; 36 steps from the table, one a frame.
    play_sfx1 SFX1_PANEL_CLOSE                    ; $6AE8
    ld hl, Slide_WyDeltaTbl                       ; $6AEF
    ld b, $24                                     ; $6AF2

    ; One step taken from the window's Y.
jr_007_6af4:
    push bc                                       ; $6AF4
    push hl                                       ; $6AF5
    ldh a, [hWyShadow]                            ; $6AF6
    sub [hl]                                      ; $6AF8
    ldh [hWyShadow], a                            ; $6AF9
    rst Rst08_WaitVBlank                          ; $6AFB
    pop hl                                        ; $6AFC
    pop bc                                        ; $6AFD
    inc hl                                        ; $6AFE
    dec b                                         ; $6AFF
    jr nz, jr_007_6af4                            ; $6B00

    ret                                           ; $6B02



; ================================================================================================================
; Mode0D_SlideShow
; Mode $0D, the slide show (SHOW > SLIDE SHOW): a hub screen with two wandering figures; Select opens the options
; (Up: BGM or P.VOICE, Down: random or in order), A plays, B leaves to the SHOW menu. The play shows a photo every
; `wPlayInterval` frames (60 at the start; Up held shortens it, Down held lengthens it, 1-250), Left / Right turn
; the direction in order mode, A or B ends it; with no photo, a result-screen message. Dispatches on `wState`.
; -- cross-references, generated from the code --
; Reads: wState
; Listed in: Mode_Table
; ================================================================================================================
; C: mode 0D: slide-show hub; options and auto-play viewer
Mode0D_SlideShow::
    ld a, [wState]                                ; $6B03
    rst Rst18_JumpTable                           ; $6B06


; ================================================================================================================
; Mode0D_StateTable
; -- cross-references, generated from the code --
; Data: 24 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: 12 states
Mode0D_StateTable::
    dw Mode0D_State00_Init
    dw Mode0D_State01_Hub
    dw Mode0D_State02_OptionsMenu
    dw Mode0D_State03_OptionA
    dw Mode0D_State04_OptionB
    dw Mode0D_State05_FadeOutHub
    dw Mode0D_State06_PlayInit
    dw Mode0D_State07_Play
    dw Mode0D_State08_PlayExit
    dw Mode0D_State09_NoPhotosMessage
    dw Mode0D_State0A_ResultScreen
    dw Mode0D_State0B_Restart


; ================================================================================================================
; Mode0D_State00_Init
; Slide show state 0: the hub: SCY $10, the two figures' animation state cleared and their start positions from
; `Mode0D_State00_Init_Gfx6BB3` (x, y pairs; not graphics), tiles from bank $14, the map
; `Map_24_4840_Mode0D_State00_Init`, the hub music; fade in; state 1.
; -- cross-references, generated from the code --
; Jumped to from: Mode0D_State0B_Restart
; Calls: Mem_CopyFromBank, Mem_FillBc1, Mem_FillWords, Pal_FadeIn
; Writes: hLcdcShadow, hScxShadow, hScyShadow, wPaletteTarget
; Takes the address of: wActorFrame
; Listed in: Mode0D_StateTable
; ================================================================================================================
; C: hub screen
Mode0D_State00_Init::
    ; The palettes for the fade, the scroll.
    ld a, LCDCF_WIN9C00 | LCDCF_OBJON | LCDCF_BGON ; $6B1F
    ldh [hLcdcShadow], a                          ; $6B21
    ld a, DMGPAL_0123_NORMAL                      ; $6B23
    ld [wPaletteTarget], a                        ; $6B25
    ld a, $d2                                     ; $6B28
    ld [wPaletteTarget + $1], a                   ; $6B2A
    ld [wPaletteTarget + $2], a                   ; $6B2D
    ld a, $10                                     ; $6B30
    ldh [hScyShadow], a                           ; $6B32
    xor a                                         ; $6B34
    ldh [hScxShadow], a                           ; $6B35

    ; The animation of both figures from the start.
    ld hl, wActorFrame                            ; $6B37
    ld b, $08                                     ; $6B3A

jr_007_6b3c:
    ld [hl+], a                                   ; $6B3C
    dec b                                         ; $6B3D
    jr nz, jr_007_6b3c                            ; $6B3E

    ; Their places.
    ld de, Mode0D_State00_Init_Gfx6BB3            ; $6B40
    ld b, $08                                     ; $6B43

jr_007_6b45:
    ld a, [de]                                    ; $6B45
    ld [hl+], a                                   ; $6B46
    inc de                                        ; $6B47
    dec b                                         ; $6B48
    jr nz, jr_007_6b45                            ; $6B49

    ; Tiles and map.
    farcopy Mem_CopyFromBank, Gfx_14_5800_Mode0D_State00_Init, $9000, $0800 ; $6B4B
    farcopy Mem_CopyFromBank, Gfx_14_6000_Mode0D_State00_Init, $8800, $0800 ; $6B59
    farcopy Mem_CopyFromBank, Gfx_14_6800_Mode0D_State00_Init, $8000, $0800 ; $6B67
    farcopy Mem_CopyFromBank, Map_24_4840_Mode0D_State00_Init, $9840, $0240 ; $6B75

    ; The rest of the map in black.
    ld hl, $8f00                                  ; $6B83
    ld bc, $0010                                  ; $6B86
    ld de, $ffff                                  ; $6B89
    call Mem_FillWords                            ; $6B8C
    ld hl, $9ac0                                  ; $6B8F
    ld bc, $0140                                  ; $6B92
    ld a, $f0                                     ; $6B95
    call Mem_FillBc1                              ; $6B97

    ; The music, then the fade in.
    screen_on                                     ; $6B9A
    play_music MUSIC_SLIDESHOW_INIT               ; $6BA3
    call Pal_FadeIn                               ; $6BAA
    set_state STATE_0D_HUB                        ; $6BAD
    ret                                           ; $6BB2



; ================================================================================================================
; Mode0D_State00_Init_Gfx6BB3
; -- cross-references, generated from the code --
; Data: 8 bytes
; Shown on: mode $0D state $00 (Slide-show hub; options and auto-play viewer - init)
; Address taken by: Mode0D_State00_Init
; ================================================================================================================
; C: auto: 8 bytes, tile data; referenced by Mode0D_State00_Init. L3 pass: not reached by the 206 BGB replays; read in
; the organic runs of the core emulator (coverage/results/merged_state/cov.npz, first read in mode 0D)
Mode0D_State00_Init_Gfx6BB3::
    db $20, $70, $36, $36, $55, $55, $05, $05


; ================================================================================================================
; Mode0D_State01_Hub
; Slide show state 1, the hub: the two figures walk at random; Select draws the options rows (top and bottom
; strips) and goes to state 2; A or B (kept in `wAbResult`, with their sounds): state 5.
; -- cross-references, generated from the code --
; Calls: SlideHub_RandomizeSpeed, SlideHub_UpdateActors, SlideHub_WalkActors, Snd_Sfx1, Vram_CopyFromBank
; Reads: hKeysNewSticky
; Writes: wAbResult
; Listed in: Mode0D_StateTable
; ================================================================================================================
; C: two wandering sprites; Select = options; A/B = leave
Mode0D_State01_Hub::
    ; The two figures.
    call SlideHub_UpdateActors                    ; $6BBB
    call SlideHub_RandomizeSpeed                  ; $6BBE
    call SlideHub_WalkActors                      ; $6BC1
    ldh a, [hKeysNewSticky]                       ; $6BC4
    bit PADB_SELECT, a                            ; $6BC6
    jr z, jr_007_6bf2                             ; $6BC8

    ; Select: the options appear above and below.
    play_sfx1 SFX1_KEY_SELECT                     ; $6BCA
    farcopy Vram_CopyFromBank, Map_24_47C0_Mode0D_State01_Hub, $9800, $0080 ; $6BD1
    farcopy Vram_CopyFromBank, Map_24_4A80_Mode0D_State01_Hub, $9a40, $0080 ; $6BDF
    next_state                                    ; $6BED
    ret                                           ; $6BF1


jr_007_6bf2:
    and PADF_A | PADF_B                           ; $6BF2
    ret z                                         ; $6BF4

    ; A or B, kept for the exit, each with its sound.
    ld [wAbResult], a                             ; $6BF5
    push af                                       ; $6BF8
    bit 0, a                                      ; $6BF9
    ld a, SFX1_KEY_A                              ; $6BFB
    call nz, Snd_Sfx1                             ; $6BFD
    pop af                                        ; $6C00
    push af                                       ; $6C01
    bit 1, a                                      ; $6C02
    ld a, SFX1_KEY_B                              ; $6C04
    call nz, Snd_Sfx1                             ; $6C06
    pop af                                        ; $6C09
    set_state STATE_0D_FADE_OUT_HUB               ; $6C0A
    ret                                           ; $6C0F



; ================================================================================================================
; SlideHub_UpdateActors
; Slide-show hub: the two wandering figures.
; -- cross-references, generated from the code --
; Called by: Mode0D_State01_Hub
; Calls: Oam_AddMeta_B01_5D47
; Takes the address of: wActorCycleFlag, wActorFrame, wActorTick, wActorX
; ================================================================================================================
; C
SlideHub_UpdateActors::
    ld bc, $0001                                  ; $6C10

    ; This figure has not finished its cycle.
jr_007_6c13:
    push bc                                       ; $6C13
    ld hl, wActorCycleFlag                        ; $6C14
    add hl, bc                                    ; $6C17
    xor a                                         ; $6C18
    ld [hl], a                                    ; $6C19

    ; Its picture, at its place.
    ld hl, wActorFrame                            ; $6C1A
    add hl, bc                                    ; $6C1D
    ld e, [hl]                                    ; $6C1E
    ld hl, wActorTick                             ; $6C1F
    add hl, bc                                    ; $6C22
    ld d, [hl]                                    ; $6C23
    push de                                       ; $6C24
    sla e                                         ; $6C25
    ld d, $00                                     ; $6C27
    ld hl, SlideHub_ActorAnimTbl                  ; $6C29
    add hl, de                                    ; $6C2C
    ld a, [hl+]                                   ; $6C2D
    push hl                                       ; $6C2E
    ld hl, wActorX                                ; $6C2F
    add hl, bc                                    ; $6C32
    ld b, [hl]                                    ; $6C33
    inc hl                                        ; $6C34
    inc hl                                        ; $6C35
    ld c, [hl]                                    ; $6C36
    call Oam_AddMeta_B01_5D47                     ; $6C37
    pop hl                                        ; $6C3A
    pop de                                        ; $6C3B


; ================================================================================================================
; SlideHub_ActorDurations
; Slide-show hub: the figures' random durations.
; -- cross-references, generated from the code --
; Calls: Rng_Next
; Takes the address of: wActorCycleFlag, wActorFrame, wActorPhase, wActorSpeed, wActorTick
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: L3 pass: not reached by the 206 BGB replays; executed in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz)
SlideHub_ActorDurations::
    ld a, d                                       ; $6C3C
    cp [hl]                                       ; $6C3D
    jr nz, jr_007_6c5a                            ; $6C3E

    inc e                                         ; $6C40
    inc hl                                        ; $6C41
    ld a, [hl+]                                   ; $6C42

    ; Ticks run out: the next frame; at the end of the list ($FF) the loop target, the cycle counted, and 50 times in
    ; 256 (Rng below $32) the loop target kept, otherwise frame 0.
    cp $ff                                        ; $6C43
    jr nz, jr_007_6c58                            ; $6C45

    ld e, [hl]                                    ; $6C47
    pop bc                                        ; $6C48
    push bc                                       ; $6C49
    ld hl, wActorCycleFlag                        ; $6C4A
    add hl, bc                                    ; $6C4D
    inc [hl]                                      ; $6C4E
    call Rng_Next                                 ; $6C4F
    cp $32                                        ; $6C52
    jr c, jr_007_6c58                             ; $6C54

    ld e, $00                                     ; $6C56

jr_007_6c58:
    ld d, $00                                     ; $6C58

jr_007_6c5a:
    pop bc                                        ; $6C5A
    push bc                                       ; $6C5B

    ; The figure's speed added to its phase; a carry is one tick.
    ld hl, wActorSpeed                            ; $6C5C
    add hl, bc                                    ; $6C5F
    ld a, [hl]                                    ; $6C60
    ld hl, wActorPhase                            ; $6C61
    add hl, bc                                    ; $6C64
    add [hl]                                      ; $6C65
    ld [hl], a                                    ; $6C66
    jr nc, jr_007_6c6a                            ; $6C67

    inc d                                         ; $6C69

jr_007_6c6a:
    ld hl, wActorFrame                            ; $6C6A
    add hl, bc                                    ; $6C6D
    ld [hl], e                                    ; $6C6E
    ld hl, wActorTick                             ; $6C6F
    add hl, bc                                    ; $6C72
    ld [hl], d                                    ; $6C73
    pop bc                                        ; $6C74
    dec c                                         ; $6C75
    bit 7, c                                      ; $6C76
    jr z, jr_007_6c13                             ; $6C78

    ret                                           ; $6C7A



; ================================================================================================================
; SlideHub_ActorAnimTbl
; -- cross-references, generated from the code --
; Data: 80 bytes
; Shown on: mode $0D state $01 (Slide-show hub; options and auto-play viewer - hub)
; Address taken by: SlideHub_UpdateActors
; ================================================================================================================
; C: pairs: sprite id; duration
SlideHub_ActorAnimTbl::
    db $0f, $01, $10, $01, $11, $01, $12, $01, $00, $01, $01, $01, $02, $01, $03, $01
    db $04, $01, $05, $01, $06, $01, $07, $01, $08, $01, $09, $01, $0a, $01, $0b, $01
    db $0c, $01, $0d, $01, $0e, $01, $ff, $14, $22, $01, $23, $01, $24, $01, $25, $01
    db $13, $01, $14, $01, $15, $01, $16, $01, $17, $01, $18, $01, $19, $01, $1a, $01
    db $1b, $01, $1c, $01, $1d, $01, $1e, $01, $1f, $01, $20, $01, $21, $01, $ff, $14


; ================================================================================================================
; SlideHub_RandomizeSpeed
; Slide-show hub: a random speed.
; -- cross-references, generated from the code --
; Called by: Mode0D_State01_Hub
; Calls: Rng_Next
; Takes the address of: wActorCycleFlag, wActorSpeed, wActorSpeedTimer
; ================================================================================================================
; C
SlideHub_RandomizeSpeed::
    ld bc, $0001                                  ; $6CCB

    ; Only at the end of a cycle,
jr_007_6cce:
    ld hl, wActorCycleFlag                        ; $6CCE
    add hl, bc                                    ; $6CD1
    bit 0, [hl]                                   ; $6CD2
    jr z, jr_007_6cf3                             ; $6CD4

    ; and only when its timer runs out.
    ld hl, wActorSpeedTimer                       ; $6CD6
    add hl, bc                                    ; $6CD9
    dec [hl]                                      ; $6CDA
    jr nz, jr_007_6cf3                            ; $6CDB

    ; The next change after 2 to 9 cycles.
    call Rng_Next                                 ; $6CDD
    and $07                                       ; $6CE0
    add $02                                       ; $6CE2
    ld [hl], a                                    ; $6CE4

    ; A random speed, $55 at least.
    call Rng_Next                                 ; $6CE5
    cp $55                                        ; $6CE8
    jr nc, jr_007_6cee                            ; $6CEA

    ld a, $55                                     ; $6CEC

jr_007_6cee:
    ld hl, wActorSpeed                            ; $6CEE
    add hl, bc                                    ; $6CF1
    ld [hl], a                                    ; $6CF2

jr_007_6cf3:
    dec c                                         ; $6CF3
    bit 7, c                                      ; $6CF4
    jr z, jr_007_6cce                             ; $6CF6

    ret                                           ; $6CF8



; ================================================================================================================
; SlideHub_WalkActors
; Slide-show hub: the figures' random walk (-1, 0, 0, +1 per frame) inside limits.
; -- cross-references, generated from the code --
; Called by: Mode0D_State01_Hub
; Calls: Rng_Next
; Takes the address of: wActorX, wActorY
; ================================================================================================================
; C: random walk -1;0;0;+1 per frame inside limits
SlideHub_WalkActors::
    ld bc, $0001                                  ; $6CF9

    ; X: -1, 0, 0 or +1.
jr_007_6cfc:
    call Rng_Next                                 ; $6CFC
    and $03                                       ; $6CFF
    sub $02                                       ; $6D01
    jr nc, jr_007_6d06                            ; $6D03

    inc a                                         ; $6D05

    ; Refused outside this figure's limits.
jr_007_6d06:
    ld hl, wActorX                                ; $6D06
    add hl, bc                                    ; $6D09
    add [hl]                                      ; $6D0A
    ld hl, SlideHub_ActorLimitTbl                 ; $6D0B
    add hl, bc                                    ; $6D0E
    cp [hl]                                       ; $6D0F
    jr c, jr_007_6d1e                             ; $6D10

    ld hl, SlideHub_WalkActors_Tbl6D42            ; $6D12
    add hl, bc                                    ; $6D15
    cp [hl]                                       ; $6D16
    jr nc, jr_007_6d1e                            ; $6D17

    ld hl, wActorX                                ; $6D19
    add hl, bc                                    ; $6D1C
    ld [hl], a                                    ; $6D1D

    ; Y: the same,
jr_007_6d1e:
    call Rng_Next                                 ; $6D1E
    and $03                                       ; $6D21
    sub $02                                       ; $6D23
    jr nc, jr_007_6d28                            ; $6D25

    inc a                                         ; $6D27

    ; within $2E to $3D.
jr_007_6d28:
    ld hl, wActorY                                ; $6D28
    add hl, bc                                    ; $6D2B
    add [hl]                                      ; $6D2C
    cp $2e                                        ; $6D2D
    jr c, jr_007_6d3a                             ; $6D2F

    cp $3e                                        ; $6D31
    jr nc, jr_007_6d3a                            ; $6D33

    ld hl, wActorY                                ; $6D35
    add hl, bc                                    ; $6D38
    ld [hl], a                                    ; $6D39

jr_007_6d3a:
    dec c                                         ; $6D3A
    bit 7, c                                      ; $6D3B
    jr z, jr_007_6cfc                             ; $6D3D

    ret                                           ; $6D3F



; ================================================================================================================
; SlideHub_ActorLimitTbl
; -- cross-references, generated from the code --
; Data: 2 bytes
; Shown on: mode $0D state $01 (Slide-show hub; options and auto-play viewer - hub)
; Address taken by: SlideHub_WalkActors
; ================================================================================================================
; C: L3 pass: not reached by the 206 BGB replays; read in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz, first read in mode 0D)
SlideHub_ActorLimitTbl::
    dw $6010


; ================================================================================================================
; SlideHub_WalkActors_Tbl6D42
; -- cross-references, generated from the code --
; Data: 2 bytes
; Shown on: mode $0D state $01 (Slide-show hub; options and auto-play viewer - hub)
; Address taken by: SlideHub_WalkActors
; ================================================================================================================
; C: auto: 2 bytes, bytes; referenced by SlideHub_WalkActors. L3 pass: not reached by the 206 BGB replays; read in the
; organic runs of the core emulator (coverage/results/merged_state/cov.npz, first read in mode 0D)
SlideHub_WalkActors_Tbl6D42::
    dw $8030


; ================================================================================================================
; Mode0D_State02_OptionsMenu
; Slide show state 2, the options: two blinking arrows; B or Select restore the hub strips (state 1); Up scrolls
; the screen 16 frames to option A (state 3), Down the other way to option B (state 4), each starting from the
; current value.
; -- cross-references, generated from the code --
; Calls: Oam_AddMeta_B02_6E4B, Oam_ClearShadow, Vram_CopyFromBank
; Reads: hKeysNewSticky, hKeysRepeatSticky, hScyShadow, wBlinkCounter, wPlayOptA, wPlayOptB
; Writes: hScyShadow, wArrowAnimFrame, wArrowAnimTick, wBlinkCounter, wChoiceCursorA, wChoiceCursorB
; Takes the address of: wState
; Listed in: Mode0D_StateTable
; ================================================================================================================
; C: blinking arrows; Up/Down picks option row
Mode0D_State02_OptionsMenu::
    ; The two arrows, 16 frames of 32.
    ld a, [wBlinkCounter]                         ; $6D44
    inc a                                         ; $6D47
    ld [wBlinkCounter], a                         ; $6D48
    bit 4, a                                      ; $6D4B
    jr z, jr_007_6d5f                             ; $6D4D

    ld a, $00                                     ; $6D4F
    ld bc, $5010                                  ; $6D51
    call Oam_AddMeta_B02_6E4B                     ; $6D54
    ld a, $01                                     ; $6D57
    ld bc, $5080                                  ; $6D59
    call Oam_AddMeta_B02_6E4B                     ; $6D5C

    ; B or Select: the hub's strips back (state 1).
jr_007_6d5f:
    ldh a, [hKeysNewSticky]                       ; $6D5F
    and PADF_B | PADF_SELECT                      ; $6D61
    jr z, jr_007_6d8d                             ; $6D63

    play_sfx1 SFX1_KEY_B                          ; $6D65
    farcopy Vram_CopyFromBank, Map_24_4840_Mode0D_State00_Init, $9840, $0040 ; $6D6C
    farcopy Vram_CopyFromBank, Map_24_4A40_Mode0D_State02_OptionsMenu, $9a40, $0040 ; $6D7A
    ld hl, wState                                 ; $6D88
    dec [hl]                                      ; $6D8B
    ret                                           ; $6D8C


    ; Up / Down: both options' values as the panel cursors, then the 16-frame slide to option A (Up) or B (Down).
jr_007_6d8d:
    ldh a, [hKeysRepeatSticky]                    ; $6D8D
    and PADF_UP | PADF_DOWN                       ; $6D8F
    ret z                                         ; $6D91

    play_sfx1 SFX1_STEP_FAST                      ; $6D92
    xor a                                         ; $6D99
    ld [wArrowAnimTick], a                        ; $6D9A
    ld [wArrowAnimFrame], a                       ; $6D9D
    ld a, [wPlayOptA]                             ; $6DA0
    ld [wChoiceCursorA], a                        ; $6DA3
    ld a, [wPlayOptB]                             ; $6DA6
    ld [wChoiceCursorB], a                        ; $6DA9
    ldh a, [hKeysRepeatSticky]                    ; $6DAC
    bit PADB_UP, a                                ; $6DAE
    jr z, jr_007_6dce                             ; $6DB0

    call Oam_ClearShadow                          ; $6DB2
    ld hl, Slide_ScyDeltaTbl                      ; $6DB5
    ld b, $10                                     ; $6DB8

jr_007_6dba:
    push bc                                       ; $6DBA
    push hl                                       ; $6DBB
    ldh a, [hScyShadow]                           ; $6DBC
    add [hl]                                      ; $6DBE
    ldh [hScyShadow], a                           ; $6DBF
    rst Rst08_WaitVBlank                          ; $6DC1
    pop hl                                        ; $6DC2
    pop bc                                        ; $6DC3
    inc hl                                        ; $6DC4
    dec b                                         ; $6DC5
    jr nz, jr_007_6dba                            ; $6DC6

    set_state STATE_0D_OPTION_A                   ; $6DC8
    ret                                           ; $6DCD


jr_007_6dce:
    bit 7, a                                      ; $6DCE
    ret z                                         ; $6DD0

    call Oam_ClearShadow                          ; $6DD1
    ld hl, Slide_ScyDeltaTbl                      ; $6DD4
    ld b, $10                                     ; $6DD7

jr_007_6dd9:
    push bc                                       ; $6DD9
    push hl                                       ; $6DDA
    ldh a, [hScyShadow]                           ; $6DDB
    sub [hl]                                      ; $6DDD
    ldh [hScyShadow], a                           ; $6DDE
    rst Rst08_WaitVBlank                          ; $6DE0
    pop hl                                        ; $6DE1
    pop bc                                        ; $6DE2
    inc hl                                        ; $6DE3
    dec b                                         ; $6DE4
    jr nz, jr_007_6dd9                            ; $6DE5

    set_state STATE_0D_OPTION_B                   ; $6DE7
    ret                                           ; $6DEC



; ================================================================================================================
; Mode0D_State03_OptionA
; Slide show state 3, option A: Left / Right choose BGM (0, song `MUSIC_SLIDESHOW_PLAY`) or P.VOICE (1: no music,
; after each photo a jingle of the four nibbles of its image checksum, `Snd_PlayTagDigits`). A keeps the choice in
; `wPlayOptA` (the arrow's two-frame press) and returns to the hub; B drops it, Down keeps nothing either: both
; scroll back to the options (state 2).
; -- cross-references, generated from the code --
; Calls: Oam_ClearShadow, Oam_HideUnused, SlideOptA_DrawArrow, SlideOptA_DrawValue, SlideOptA_ReadKeys, Snd_Sfx1,
;     Vram_CopyFromBank
; Reads: hKeysNew, hScyShadow, wArrowAnimFrame, wChoiceCursorA
; Writes: hScyShadow, wPlayOptA
; Takes the address of: wArrowAnimFrame
; Listed in: Mode0D_StateTable
; ================================================================================================================
; C: option A ($D7D2): 0 = BGM (song $21), 1 = P.VOICE (music off; after each photo its four checksum digits are
; spoken, sfx1 $10); the earlier note 'photo number shown on/off' was wrong (README 16.27)
Mode0D_State03_OptionA::
    call SlideOptA_ReadKeys                       ; $6DED
    call SlideOptA_DrawArrow                      ; $6DF0
    call SlideOptA_DrawValue                      ; $6DF3
    ldh a, [hKeysNew]                             ; $6DF6
    and PADF_A | PADF_B | PADF_DOWN               ; $6DF8
    ret z                                         ; $6DFA

    push af                                       ; $6DFB
    bit 0, a                                      ; $6DFC
    ld a, SFX1_OPTION_CHANGE                      ; $6DFE
    call nz, Snd_Sfx1                             ; $6E00
    pop af                                        ; $6E03
    push af                                       ; $6E04
    bit 1, a                                      ; $6E05
    ld a, SFX1_KEY_B                              ; $6E07
    call nz, Snd_Sfx1                             ; $6E09
    pop af                                        ; $6E0C
    push af                                       ; $6E0D
    bit 7, a                                      ; $6E0E
    ld a, SFX1_STEP_FAST                          ; $6E10
    call nz, Snd_Sfx1                             ; $6E12
    pop af                                        ; $6E15
    push af                                       ; $6E16
    bit 0, a                                      ; $6E17
    jr z, jr_007_6e3a                             ; $6E19

    ld hl, wArrowAnimFrame                        ; $6E1B
    inc [hl]                                      ; $6E1E
    ld a, [wChoiceCursorA]                        ; $6E1F
    ld [wPlayOptA], a                             ; $6E22
    call Oam_HideUnused                           ; $6E25
    rst Rst08_WaitVBlank                          ; $6E28

jr_007_6e29:
    call SlideOptA_DrawArrow                      ; $6E29
    call SlideOptA_DrawValue                      ; $6E2C
    call Oam_HideUnused                           ; $6E2F
    rst Rst08_WaitVBlank                          ; $6E32
    ld a, [wArrowAnimFrame]                       ; $6E33
    cp $02                                        ; $6E36
    jr nz, jr_007_6e29                            ; $6E38

    ; Scroll back: then A to the hub, B / Down to the options.
jr_007_6e3a:
    call Oam_ClearShadow                          ; $6E3A
    ld hl, Mode09_State03_PageLeft_Tbl2FB5        ; $6E3D
    ld b, $10                                     ; $6E40

jr_007_6e42:
    push bc                                       ; $6E42
    push hl                                       ; $6E43
    ldh a, [hScyShadow]                           ; $6E44
    sub [hl]                                      ; $6E46
    ldh [hScyShadow], a                           ; $6E47
    rst Rst08_WaitVBlank                          ; $6E49
    pop hl                                        ; $6E4A
    pop bc                                        ; $6E4B
    inc hl                                        ; $6E4C
    dec b                                         ; $6E4D
    jr nz, jr_007_6e42                            ; $6E4E

    pop af                                        ; $6E50
    bit 0, a                                      ; $6E51
    jr nz, jr_007_6e5b                            ; $6E53

    set_state STATE_0D_OPTIONS_MENU               ; $6E55
    ret                                           ; $6E5A


jr_007_6e5b:
    farcopy Vram_CopyFromBank, Map_24_4840_Mode0D_State00_Init, $9840, $0040 ; $6E5B
    farcopy Vram_CopyFromBank, Map_24_4A40_Mode0D_State02_OptionsMenu, $9a40, $0040 ; $6E69
    set_state STATE_0D_HUB                        ; $6E77
    ret                                           ; $6E7C



; ================================================================================================================
; SlideOptA_ReadKeys
; Slide-show option A: Left / Right toggle it.
; -- cross-references, generated from the code --
; Called by: Mode0D_State03_OptionA
; Reads: hKeysNew
; Takes the address of: wChoiceCursorA
; ================================================================================================================
; C: Left/Right toggle D674. L3 pass: not reached by the 206 BGB replays; executed in the organic runs of the core
; emulator (coverage/results/merged_state/cov.npz)
SlideOptA_ReadKeys::
    ; Left: 0. Right: 1.
    ldh a, [hKeysNew]                             ; $6E7D
    bit PADB_LEFT, a                              ; $6E7F
    jr z, jr_007_6e86                             ; $6E81

    xor a                                         ; $6E83
    jr jr_007_6e8b                                ; $6E84

jr_007_6e86:
    bit 4, a                                      ; $6E86
    ret z                                         ; $6E88

    ld a, $01                                     ; $6E89

    ; Only a real change is stored and heard.
jr_007_6e8b:
    ld hl, wChoiceCursorA                         ; $6E8B
    cp [hl]                                       ; $6E8E
    ret z                                         ; $6E8F

    ld [hl], a                                    ; $6E90
    play_sfx1 SFX1_STEP_FAST                      ; $6E91
    ret                                           ; $6E98



; ================================================================================================================
; SlideOptA_DrawArrow
; Slide-show option A: the arrow, at its position for the value.
; -- cross-references, generated from the code --
; Called by: Mode0D_State03_OptionA
; Calls: Oam_AddMeta_B02_6E4B
; Reads: wArrowAnimFrame, wArrowAnimTick, wChoiceCursorA
; Writes: wArrowAnimTick
; Takes the address of: wArrowAnimFrame, wArrowAnimTick
; ================================================================================================================
; C: draws the arrow of option A: position = SlideOptA_ArrowPosTbl[$D674] ({y,x} in C,B); animation phase $D50F (2 =
; finished, nothing drawn), tick $D51F: meta and duration come from SlideOptA_DrawArrow_Tbl6EDA[phase]; the phase
; advances when the tick equals the duration and the tick counts only while ...
SlideOptA_DrawArrow::
    ; The place of the line. On picture 2 the arrow is gone.
    ld a, [wChoiceCursorA]                        ; $6E99
    sla a                                         ; $6E9C
    ld c, a                                       ; $6E9E
    ld b, $00                                     ; $6E9F
    ld hl, SlideOptA_ArrowPosTbl                  ; $6EA1
    add hl, bc                                    ; $6EA4
    ld c, [hl]                                    ; $6EA5
    inc hl                                        ; $6EA6
    ld b, [hl]                                    ; $6EA7
    ld a, [wArrowAnimFrame]                       ; $6EA8
    cp $02                                        ; $6EAB
    ret z                                         ; $6EAD

    ; The picture of this frame.
    ld a, [wArrowAnimFrame]                       ; $6EAE
    sla a                                         ; $6EB1
    ld e, a                                       ; $6EB3
    ld d, $00                                     ; $6EB4
    ld hl, SlideOptA_DrawArrow_Tbl6EDA            ; $6EB6
    add hl, de                                    ; $6EB9
    ld a, [hl+]                                   ; $6EBA
    call Oam_AddMeta_B02_6E4B                     ; $6EBB

    ; Its duration is over: the next.
    ld a, [wArrowAnimTick]                        ; $6EBE
    cp [hl]                                       ; $6EC1
    jr nz, jr_007_6ecc                            ; $6EC2

    ld hl, wArrowAnimFrame                        ; $6EC4
    inc [hl]                                      ; $6EC7
    xor a                                         ; $6EC8
    ld [wArrowAnimTick], a                        ; $6EC9

    ; Picture 0 holds until the caller starts the movement.
jr_007_6ecc:
    ld a, [wArrowAnimFrame]                       ; $6ECC
    and a                                         ; $6ECF
    ret z                                         ; $6ED0

    ld hl, wArrowAnimTick                         ; $6ED1
    inc [hl]                                      ; $6ED4
    ret                                           ; $6ED5



; ================================================================================================================
; SlideOptA_ArrowPosTbl
; -- cross-references, generated from the code --
; Data: 4 bytes
; Shown on: mode $0D state $03 (Slide-show hub; options and auto-play viewer - option a)
; Address taken by: SlideOptA_DrawArrow
; ================================================================================================================
; C: L3 pass: not reached by the 206 BGB replays; read in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz, first read in mode 0D)
SlideOptA_ArrowPosTbl::
    db $10, $24, $10, $70


; ================================================================================================================
; SlideOptA_DrawArrow_Tbl6EDA
; -- cross-references, generated from the code --
; Data: 6 bytes
; Shown on: mode $0D state $03 (Slide-show hub; options and auto-play viewer - option a)
; Address taken by: SlideOptA_DrawArrow
; ================================================================================================================
; C: 3 x {meta, duration}: 08/10, 09/0B, 09/FF (the third entry is never used: phase 2 returns before the table is
; read); read by SlideOptA_DrawArrow with $D50F x 2 (C)
SlideOptA_DrawArrow_Tbl6EDA::
    db $08, $10, $09, $0b, $09, $ff


; ================================================================================================================
; SlideOptA_DrawValue
; Slide-show option A: the value.
; -- cross-references, generated from the code --
; Called by: Mode0D_State03_OptionA
; Calls: Oam_AddMeta_B02_6E4B
; Reads: hFrameCounter, wPlayOptA
; ================================================================================================================
; C: L3 pass: not reached by the 206 BGB replays; executed in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz)
SlideOptA_DrawValue::
    ; The place of the value; two pictures, 16 frames each.
    ld a, [wPlayOptA]                             ; $6EE0
    sla a                                         ; $6EE3
    ld c, a                                       ; $6EE5
    ld b, $00                                     ; $6EE6
    ld hl, SlideOptA_ValuePosTbl                  ; $6EE8
    add hl, bc                                    ; $6EEB
    ld c, [hl]                                    ; $6EEC
    inc hl                                        ; $6EED
    ld b, [hl]                                    ; $6EEE
    ldh a, [hFrameCounter]                        ; $6EEF
    swap a                                        ; $6EF1
    and $01                                       ; $6EF3
    add $02                                       ; $6EF5
    call Oam_AddMeta_B02_6E4B                     ; $6EF7
    ret                                           ; $6EFA



; ================================================================================================================
; SlideOptA_ValuePosTbl
; -- cross-references, generated from the code --
; Data: 4 bytes
; Shown on: mode $0D state $03 (Slide-show hub; options and auto-play viewer - option a)
; Address taken by: SlideOptA_DrawValue
; ================================================================================================================
; C: L3 pass: not reached by the 206 BGB replays; read in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz, first read in mode 0D)
SlideOptA_ValuePosTbl::
    db $00, $0a, $00, $55


; ================================================================================================================
; Mode0D_State04_OptionB
; Slide show state 4, option B: Left / Right choose random (0) or in order (1); as state 3, with Up for the way
; back and `wPlayOptB`; the scroll also moves the STAT split line with SCY.
; -- cross-references, generated from the code --
; Calls: Oam_ClearShadow, Oam_HideUnused, SlideOptB_DrawArrow, SlideOptB_DrawValue, SlideOptB_ReadKeys, Snd_Sfx1,
;     Vram_CopyFromBank
; Reads: hKeysNew, hScyShadow, wArrowAnimFrame, wChoiceCursorB
; Writes: hLycShadowSplit1, hScyShadow, wPlayOptB
; Takes the address of: wArrowAnimFrame
; Listed in: Mode0D_StateTable
; ================================================================================================================
; C: option B (D7D3): random / in order. L3 pass: not reached by the 206 BGB replays; executed in the organic runs of
; the core emulator (coverage/results/merged_state/cov.npz)
Mode0D_State04_OptionB::
    call SlideOptB_ReadKeys                       ; $6EFF
    call SlideOptB_DrawArrow                      ; $6F02
    call SlideOptB_DrawValue                      ; $6F05

    ; A, B or Up, each with its sound; any other key: nothing more this frame.
    ldh a, [hKeysNew]                             ; $6F08
    and PADF_A | PADF_B | PADF_UP                 ; $6F0A
    ret z                                         ; $6F0C

    push af                                       ; $6F0D
    bit 0, a                                      ; $6F0E
    ld a, SFX1_OPTION_CHANGE                      ; $6F10
    call nz, Snd_Sfx1                             ; $6F12
    pop af                                        ; $6F15
    push af                                       ; $6F16
    bit 1, a                                      ; $6F17
    ld a, SFX1_KEY_B                              ; $6F19
    call nz, Snd_Sfx1                             ; $6F1B
    pop af                                        ; $6F1E
    push af                                       ; $6F1F
    bit 6, a                                      ; $6F20
    ld a, SFX1_STEP_FAST                          ; $6F22
    call nz, Snd_Sfx1                             ; $6F24
    pop af                                        ; $6F27
    push af                                       ; $6F28

    ; A: the choice kept in `wPlayOptB`, the arrow pressed until its animation reaches frame 2 (B and Up keep
    ; nothing).
    bit 0, a                                      ; $6F29
    jr z, jr_007_6f4c                             ; $6F2B

    ld hl, wArrowAnimFrame                        ; $6F2D
    inc [hl]                                      ; $6F30
    ld a, [wChoiceCursorB]                        ; $6F31
    ld [wPlayOptB], a                             ; $6F34
    call Oam_HideUnused                           ; $6F37
    rst Rst08_WaitVBlank                          ; $6F3A

jr_007_6f3b:
    call SlideOptB_DrawArrow                      ; $6F3B
    call SlideOptB_DrawValue                      ; $6F3E
    call Oam_HideUnused                           ; $6F41
    rst Rst08_WaitVBlank                          ; $6F44
    ld a, [wArrowAnimFrame]                       ; $6F45
    cp $02                                        ; $6F48
    jr nz, jr_007_6f3b                            ; $6F4A

    ; The options slide back, 16 frames, the STAT split line following SCY ($63 - SCY).
jr_007_6f4c:
    call Oam_ClearShadow                          ; $6F4C
    ld hl, Mode09_State03_PageLeft_Tbl2FB5        ; $6F4F
    ld b, $10                                     ; $6F52

jr_007_6f54:
    push bc                                       ; $6F54
    push hl                                       ; $6F55
    ldh a, [hScyShadow]                           ; $6F56
    add [hl]                                      ; $6F58
    ldh [hScyShadow], a                           ; $6F59
    cpl                                           ; $6F5B
    add $64                                       ; $6F5C
    ldh [hLycShadowSplit1], a                     ; $6F5E
    rst Rst08_WaitVBlank                          ; $6F60
    pop hl                                        ; $6F61
    pop bc                                        ; $6F62
    inc hl                                        ; $6F63
    dec b                                         ; $6F64
    jr nz, jr_007_6f54                            ; $6F65

    ; B or Up: the options (state 2); A: the hub's two map strips back ($9840, $9A40), the hub (state 1).
    pop af                                        ; $6F67
    bit 0, a                                      ; $6F68
    jr nz, jr_007_6f72                            ; $6F6A

    set_state STATE_0D_OPTIONS_MENU               ; $6F6C
    ret                                           ; $6F71


jr_007_6f72:
    farcopy Vram_CopyFromBank, Map_24_4840_Mode0D_State00_Init, $9840, $0040 ; $6F72
    farcopy Vram_CopyFromBank, Map_24_4A40_Mode0D_State02_OptionsMenu, $9a40, $0040 ; $6F80
    set_state STATE_0D_HUB                        ; $6F8E
    ret                                           ; $6F93



; ================================================================================================================
; SlideOptB_ReadKeys
; Slide-show option B: Left / Right toggle it.
; -- cross-references, generated from the code --
; Called by: Mode0D_State04_OptionB
; Reads: hKeysNew
; Takes the address of: wChoiceCursorB
; ================================================================================================================
; C: Left/Right toggle D675. L3 pass: not reached by the 206 BGB replays; executed in the organic runs of the core
; emulator (coverage/results/merged_state/cov.npz)
SlideOptB_ReadKeys::
    ; Left: 0. Right: 1.
    ldh a, [hKeysNew]                             ; $6F94
    bit PADB_LEFT, a                              ; $6F96
    jr z, jr_007_6f9d                             ; $6F98

    xor a                                         ; $6F9A
    jr jr_007_6fa2                                ; $6F9B

jr_007_6f9d:
    bit 4, a                                      ; $6F9D
    ret z                                         ; $6F9F

    ld a, $01                                     ; $6FA0

    ; Only a real change is stored and heard.
jr_007_6fa2:
    ld hl, wChoiceCursorB                         ; $6FA2
    cp [hl]                                       ; $6FA5
    ret z                                         ; $6FA6

    ld [hl], a                                    ; $6FA7
    play_sfx1 SFX1_STEP_FAST                      ; $6FA8
    ret                                           ; $6FAF



; ================================================================================================================
; SlideOptB_DrawArrow
; Slide-show option B: the arrow.
; -- cross-references, generated from the code --
; Called by: Mode0D_State04_OptionB
; Calls: Oam_AddMeta_B02_6E4B
; Reads: wArrowAnimFrame, wArrowAnimTick, wChoiceCursorB
; Writes: wArrowAnimTick
; Takes the address of: wArrowAnimFrame, wArrowAnimTick
; ================================================================================================================
; C: draws the arrow of option B: same routine as SlideOptA_DrawArrow with $D675, SlideOptB_ArrowPosTbl and
; SlideOptB_DrawArrow_Tbl6FF1 (C)
SlideOptB_DrawArrow::
    ; The place of the line. On picture 2 the arrow is gone.
    ld a, [wChoiceCursorB]                        ; $6FB0
    sla a                                         ; $6FB3
    ld c, a                                       ; $6FB5
    ld b, $00                                     ; $6FB6
    ld hl, SlideOptB_ArrowPosTbl                  ; $6FB8
    add hl, bc                                    ; $6FBB
    ld c, [hl]                                    ; $6FBC
    inc hl                                        ; $6FBD
    ld b, [hl]                                    ; $6FBE
    ld a, [wArrowAnimFrame]                       ; $6FBF
    cp $02                                        ; $6FC2
    ret z                                         ; $6FC4

    ; The picture of this frame.
    ld a, [wArrowAnimFrame]                       ; $6FC5
    sla a                                         ; $6FC8
    ld e, a                                       ; $6FCA
    ld d, $00                                     ; $6FCB
    ld hl, SlideOptB_DrawArrow_Tbl6FF1            ; $6FCD
    add hl, de                                    ; $6FD0
    ld a, [hl+]                                   ; $6FD1
    call Oam_AddMeta_B02_6E4B                     ; $6FD2

    ; Its duration is over: the next.
    ld a, [wArrowAnimTick]                        ; $6FD5
    cp [hl]                                       ; $6FD8
    jr nz, jr_007_6fe3                            ; $6FD9

    ld hl, wArrowAnimFrame                        ; $6FDB
    inc [hl]                                      ; $6FDE
    xor a                                         ; $6FDF
    ld [wArrowAnimTick], a                        ; $6FE0

    ; Picture 0 holds until the caller starts the movement.
jr_007_6fe3:
    ld a, [wArrowAnimFrame]                       ; $6FE3
    and a                                         ; $6FE6
    ret z                                         ; $6FE7

    ld hl, wArrowAnimTick                         ; $6FE8
    inc [hl]                                      ; $6FEB
    ret                                           ; $6FEC



; ================================================================================================================
; SlideOptB_ArrowPosTbl
; -- cross-references, generated from the code --
; Data: 4 bytes
; Shown on: mode $0D state $04 (Slide-show hub; options and auto-play viewer - option b)
; Address taken by: SlideOptB_DrawArrow
; ================================================================================================================
; C: L3 pass: not reached by the 206 BGB replays; read in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz, first read in mode 0D)
SlideOptB_ArrowPosTbl::
    db $70, $24, $70, $70


; ================================================================================================================
; SlideOptB_DrawArrow_Tbl6FF1
; -- cross-references, generated from the code --
; Data: 6 bytes
; Shown on: mode $0D state $04 (Slide-show hub; options and auto-play viewer - option b)
; Address taken by: SlideOptB_DrawArrow
; ================================================================================================================
; C: 3 x {meta, duration}: 0A/10, 0B/0B, 0B/FF (the third entry is never used); read by SlideOptB_DrawArrow (C)
SlideOptB_DrawArrow_Tbl6FF1::
    db $0a, $10, $0b, $0b, $0b, $ff


; ================================================================================================================
; SlideOptB_DrawValue
; Slide-show option B: the value.
; -- cross-references, generated from the code --
; Called by: Mode0D_State04_OptionB
; Calls: Oam_AddMeta_B02_6E4B
; Reads: hFrameCounter, wPlayOptB
; ================================================================================================================
; C: L3 pass: not reached by the 206 BGB replays; executed in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz)
SlideOptB_DrawValue::
    ; The place by the value; the pictures alternate with the frame counter.
    ld a, [wPlayOptB]                             ; $6FF7
    sla a                                         ; $6FFA
    ld c, a                                       ; $6FFC
    ld b, $00                                     ; $6FFD
    ld hl, SlideOptB_ValuePosTbl                  ; $6FFF
    add hl, bc                                    ; $7002
    ld c, [hl]                                    ; $7003
    inc hl                                        ; $7004
    ld b, [hl]                                    ; $7005
    ldh a, [hFrameCounter]                        ; $7006
    srl a                                         ; $7008
    srl a                                         ; $700A
    srl a                                         ; $700C
    and $03                                       ; $700E
    add $04                                       ; $7010
    call Oam_AddMeta_B02_6E4B                     ; $7012
    ret                                           ; $7015



; ================================================================================================================
; SlideOptB_ValuePosTbl
; -- cross-references, generated from the code --
; Data: 4 bytes
; Shown on: mode $0D state $04 (Slide-show hub; options and auto-play viewer - option b)
; Address taken by: SlideOptB_DrawValue
; ================================================================================================================
; C: L3 pass: not reached by the 206 BGB replays; read in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz, first read in mode 0D)
SlideOptB_ValuePosTbl::
    db $84, $15, $84, $60


; ================================================================================================================
; Mode0D_State05_FadeOutHub
; Slide show state 5: screen off; B: back to the SHOW menu (mode $0B); A: on to the play (state 6).
; -- cross-references, generated from the code --
; Reads: wAbResult
; Writes: wMode
; Listed in: Mode0D_StateTable
; ================================================================================================================
; C: B -> mode 0B; A -> next state
Mode0D_State05_FadeOutHub::
    screen_off                                    ; $701A
    ld a, [wAbResult]                             ; $7020
    bit 0, a                                      ; $7023
    jr nz, jr_007_7032                            ; $7025

    ld a, MODE_SHOW_MENU                          ; $7027
    ld [wMode], a                                 ; $7029
    set_state STATE_0B_INIT                       ; $702C
    ret                                           ; $7031


jr_007_7032:
    next_state                                    ; $7032
    ret                                           ; $7036



; ================================================================================================================
; Mode0D_State06_PlayInit
; Slide show state 6: no photo: the message state (9). Else the photo screen (map
; `Map_27_4470_Mode0D_State06_PlayInit`), the first photo (0 in order, a random one otherwise), interval and
; countdown 60, direction +1, the STAT split at line $54, the play music for BGM or none for P.VOICE, fade in.
; -- cross-references, generated from the code --
; Calls: Mem_CopyFromBank, Pal_FadeIn, Photo_LoadToVram_Far, Rng_Scaled
; Reads: wPhotoCount, wPlayOptA, wPlayOptB, wSlideshowIdx
; Writes: hFarcallAArg, hLcdcShadow, hLycShadowSplit1, hScxShadow, hScyShadow, hSplit1Latch, hStatHandlerIndex,
;     wPaletteTarget (+ 4 more)
; Takes the address of: hStatShadow
; Listed in: Mode0D_StateTable
; ================================================================================================================
; C: no photo -> state 9
Mode0D_State06_PlayInit::
    ld a, [wPhotoCount]                           ; $7037
    and a                                         ; $703A
    jr nz, jr_007_7043                            ; $703B

    set_state STATE_0D_NO_PHOTOS_MESSAGE          ; $703D
    ret                                           ; $7042


jr_007_7043:
    ld a, LCDCF_WIN9C00 | LCDCF_OBJON | LCDCF_BGON ; $7043
    ldh [hLcdcShadow], a                          ; $7045
    ld a, DMGPAL_0123_NORMAL                      ; $7047
    ld [wPaletteTarget], a                        ; $7049
    ld [wPaletteTarget + $1], a                   ; $704C
    ld [wPaletteTarget + $2], a                   ; $704F
    ld a, $10                                     ; $7052
    ldh [hScxShadow], a                           ; $7054
    ldh [hScyShadow], a                           ; $7056
    farcopy Mem_CopyFromBank, Gfx_0C_7930_Mode09_State00_Init, $8ff0, $0010 ; $7058
    farcopy Mem_CopyFromBank, Map_27_4470_Mode0D_State06_PlayInit, $9800, $02c0 ; $7066
    xor a                                         ; $7074
    ld [wSlideshowIdx], a                         ; $7075
    ld a, [wPlayOptB]                             ; $7078
    and a                                         ; $707B
    jr nz, jr_007_7087                            ; $707C

    ld a, [wPhotoCount]                           ; $707E
    call Rng_Scaled                               ; $7081
    ld [wSlideshowIdx], a                         ; $7084

    ; The interval, the direction and the first photo.
jr_007_7087:
    ld a, $3c                                     ; $7087
    ld [wPlayInterval], a                         ; $7089
    ld [wPlayCountdown], a                        ; $708C
    ld a, $01                                     ; $708F
    ld [wPlayDirection], a                        ; $7091
    ld a, [wSlideshowIdx]                         ; $7094
    ldh [hFarcallAArg], a                         ; $7097
    farcall Photo_LoadToVram_Far                  ; $7099
    ld a, $54                                     ; $70A1
    ldh [hLycShadowSplit1], a                     ; $70A3
    ldh [hSplit1Latch], a                         ; $70A5
    ld hl, hStatShadow                            ; $70A7
    set 6, [hl]                                   ; $70AA
    ld hl, rIE                                    ; $70AC
    set 1, [hl]                                   ; $70AF
    ld a, $01                                     ; $70B1
    ldh [hStatHandlerIndex], a                    ; $70B3
    screen_on                                     ; $70B5
    ld a, [wPlayOptA]                             ; $70BE
    and a                                         ; $70C1
    jr nz, jr_007_70cd                            ; $70C2

    play_music MUSIC_SLIDESHOW_PLAY               ; $70C4
    jr jr_007_70d4                                ; $70CB

jr_007_70cd:
    play_music MUSIC_STOP                         ; $70CD

jr_007_70d4:
    call Pal_FadeIn                               ; $70D4
    next_state                                    ; $70D7
    ret                                           ; $70DB



; ================================================================================================================
; Mode0D_State07_Play
; Slide show state 7: when the countdown runs out, the next photo (`SlidePlay_ShowNext`) and a new countdown of
; `wPlayInterval`; the keys (`SlidePlay_ReadKeys`); A or B: state 8.
; -- cross-references, generated from the code --
; Calls: SlidePlay_ReadKeys, SlidePlay_ShowNext
; Reads: hKeysNewSticky, wPlayInterval
; Writes: wAbResult
; Takes the address of: wPlayCountdown
; Listed in: Mode0D_StateTable
; ================================================================================================================
; C: countdown; next photo; Left/Right = direction; Up/Down = interval
Mode0D_State07_Play::
    ; Is it time for the next photo?
    ld hl, wPlayCountdown                         ; $70DC
    dec [hl]                                      ; $70DF
    jr nz, jr_007_70e9                            ; $70E0

    ld a, [wPlayInterval]                         ; $70E2
    ld [hl], a                                    ; $70E5
    call SlidePlay_ShowNext                       ; $70E6

    ; The keys. A or B: out.
jr_007_70e9:
    call SlidePlay_ReadKeys                       ; $70E9
    ldh a, [hKeysNewSticky]                       ; $70EC
    and PADF_A | PADF_B                           ; $70EE
    ret z                                         ; $70F0

    ld [wAbResult], a                             ; $70F1
    next_state                                    ; $70F4
    ret                                           ; $70F8



; ================================================================================================================
; Mode0D_State08_PlayExit
; Slide show state 8: screen off, the STAT split off, back to the hub (state 0): A and B lead to the same state,
; so the test of A has no effect.
; -- cross-references, generated from the code --
; Reads: wAbResult
; Listed in: Mode0D_StateTable
; ================================================================================================================
; C
Mode0D_State08_PlayExit::
    screen_off                                    ; $70F9
    stat_irq_off                                  ; $70FF
    ld a, [wAbResult]                             ; $7109
    bit 0, a                                      ; $710C
    jr nz, jr_007_7116                            ; $710E

    set_state STATE_0D_INIT                       ; $7110
    ret                                           ; $7115


jr_007_7116:
    set_state STATE_0D_INIT                       ; $7116
    ret                                           ; $711B



; ================================================================================================================
; Mode0D_State09_NoPhotosMessage
; Slide show state 9, no photo in the album: result message 5, then the result screen.
; -- cross-references, generated from the code --
; Writes: wResultMsgId, wSubstate
; Listed in: Mode0D_StateTable
; ================================================================================================================
; C: result_msg_id := 5
Mode0D_State09_NoPhotosMessage::
    xor a                                         ; $711C
    ld [wSubstate], a                             ; $711D
    ld a, $05                                     ; $7120
    ld [wResultMsgId], a                          ; $7122
    next_state                                    ; $7125
    ret                                           ; $7129



; ================================================================================================================
; Mode0D_State0A_ResultScreen
; Slide show state $0A: the shared result screen (far call to bank 9).
; -- cross-references, generated from the code --
; Calls: ResultScreen_Far
; Writes: hFarcallAArg
; Listed in: Mode0D_StateTable
; ================================================================================================================
; C: far call 09:7290
Mode0D_State0A_ResultScreen::
    ldh [hFarcallAArg], a                         ; $712A
    farcall ResultScreen_Far                      ; $712C
    ret                                           ; $7134



; ================================================================================================================
; Mode0D_State0B_Restart
; Slide show state $0B: jumps to state 0's code (the hub) without changing `wState`, which state 0 sets to 1
; itself.
; -- cross-references, generated from the code --
; Listed in: Mode0D_StateTable
; ================================================================================================================
; C: jp state 0
Mode0D_State0B_Restart::
    jp Mode0D_State00_Init                        ; $7135



; ================================================================================================================
; SlidePlay_ShowNext
; The next photo of the play: in order, the index plus `wPlayDirection`, wrapping at both ends of the album; at
; random, `Rng_Scaled` of the photo count (the same photo can come twice). Loads it to VRAM; with P.VOICE, loads
; its tag fields and plays the jingle of its checksum nibbles (`Snd_PlayTagDigits`).
; -- cross-references, generated from the code --
; Called by: Mode0D_State07_Play
; Calls: Photo_LoadTagFields_Far, Photo_LoadToVram_Far, Rng_Scaled, Snd_PlayTagDigits
; Reads: wPhotoCount, wPlayOptA, wPlayOptB, wSlideshowIdx
; Writes: hFarcallAArg, wSlideshowIdx
; Takes the address of: wPhotoCount, wPlayDirection
; ================================================================================================================
; C: random (Rng_Scaled) or next/previous; far calls 02:5110 and 02:4E5F; with the P.VOICE option ($D7D2 = 1) also
; Snd_PlayTagDigits (07:7169-717E)
SlidePlay_ShowNext::
    ld a, [wPlayOptB]                             ; $7138
    and a                                         ; $713B
    jr z, jr_007_7156                             ; $713C

    ; In order: one step in the direction of play.
    ld a, [wSlideshowIdx]                         ; $713E
    ld hl, wPlayDirection                         ; $7141
    add [hl]                                      ; $7144
    ld hl, wPhotoCount                            ; $7145
    bit 7, a                                      ; $7148
    jr z, jr_007_7150                             ; $714A

    ; Below 0: the last photo.
    ld a, [hl]                                    ; $714C
    dec a                                         ; $714D
    jr jr_007_7154                                ; $714E

    ; Past the last: the first.
jr_007_7150:
    cp [hl]                                       ; $7150
    jr nz, jr_007_7154                            ; $7151

    xor a                                         ; $7153

jr_007_7154:
    jr jr_007_715c                                ; $7154

    ; At random.
jr_007_7156:
    ld a, [wPhotoCount]                           ; $7156
    call Rng_Scaled                               ; $7159

    ; The photo on screen.
jr_007_715c:
    ld [wSlideshowIdx], a                         ; $715C
    ldh [hFarcallAArg], a                         ; $715F
    farcall Photo_LoadToVram_Far                  ; $7161
    ld a, [wPlayOptA]                             ; $7169
    and a                                         ; $716C
    ret z                                         ; $716D

    ; P.VOICE: the jingle of its owner.
    ld a, [wSlideshowIdx]                         ; $716E
    ldh [hFarcallAArg], a                         ; $7171
    farcall Photo_LoadTagFields_Far               ; $7173
    call Snd_PlayTagDigits                        ; $717B
    ret                                           ; $717E



; ================================================================================================================
; SlidePlay_ReadKeys
; Left / Right (new) set `wPlayDirection` to -1 / +1 (used only in order); Up / Down held lower or raise
; `wPlayInterval` by one a frame, 1-250 frames.
; -- cross-references, generated from the code --
; Called by: Mode0D_State07_Play
; Reads: hKeysHeldSticky, hKeysNewSticky, wPlayInterval
; Writes: wPlayDirection, wPlayInterval
; ================================================================================================================
; C: Left/Right = direction; Up/Down = interval 1..$FA
SlidePlay_ReadKeys::
    ; Left or Right: the direction.
    ldh a, [hKeysNewSticky]                       ; $717F
    ld b, a                                       ; $7181
    bit 5, b                                      ; $7182
    jr z, jr_007_718a                             ; $7184

    ld a, $ff                                     ; $7186
    jr jr_007_7190                                ; $7188

jr_007_718a:
    bit 4, b                                      ; $718A
    jr z, jr_007_7193                             ; $718C

    ld a, $01                                     ; $718E

jr_007_7190:
    ld [wPlayDirection], a                        ; $7190

    ; Up: faster, down to 1 frame.
jr_007_7193:
    ldh a, [hKeysHeldSticky]                      ; $7193
    ld b, a                                       ; $7195
    ld a, [wPlayInterval]                         ; $7196
    bit 6, b                                      ; $7199
    jr z, jr_007_71a3                             ; $719B

    cp $01                                        ; $719D
    ret z                                         ; $719F

    dec a                                         ; $71A0
    jr jr_007_71ab                                ; $71A1

    ; Down: slower, up to 250 frames.
jr_007_71a3:
    bit 7, b                                      ; $71A3
    jr z, jr_007_71ab                             ; $71A5

    cp $fa                                        ; $71A7
    ret z                                         ; $71A9

    inc a                                         ; $71AA

jr_007_71ab:
    ld [wPlayInterval], a                         ; $71AB
    ret                                           ; $71AE



; ================================================================================================================
; Mode00_MainMenu
; Mode $00, the main menu, two pages. Upper: VIEW (left), SHOOT (right), PLAY (below). Lower, in a diamond: LINK
; (top), DOODLE (left), SPECIAL (right), EDIT (bottom). Select turns the page; A opens the item
; (`MainMenu_ItemModeTbl`); on the upper page B goes to the title scenes and Start to the owner screens.
; Dispatches on `wState`.
; -- cross-references, generated from the code --
; Reads: wState
; Listed in: Mode_Table
; ================================================================================================================
; C: mode 0: main menu (two pages: SHOOT/VIEW/Arcade; Doodle/LINK/Special/Edit)
Mode00_MainMenu::
    ld a, [wState]                                ; $71AF
    rst Rst18_JumpTable                           ; $71B2


; ================================================================================================================
; Mode00_StateTable
; -- cross-references, generated from the code --
; Data: 18 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: 9 states
Mode00_StateTable::
    dw Mode00_State00_Init
    dw Mode00_State01_Item0_Shoot
    dw Mode00_State02_Item1_View
    dw Mode00_State03_Item2_Arcade
    dw Mode00_State04_Item3_Doodle
    dw Mode00_State05_Item4_Link
    dw Mode00_State06_Item5_Special
    dw Mode00_State07_Item6_Edit
    dw Mode00_State08_Launch


; ================================================================================================================
; Mode00_State00_Init
; Main menu state 0: a new owner ID if there is none (`Owner_GenerateId_Far`), the icon and base tiles and the
; background of the page of `wMenuItem`, LCD on, fade in, the menu music; then the state of the item last chosen
; (`Mode00_State00_Init_Tbl7259`).
; -- cross-references, generated from the code --
; Calls: MainMenu_LoadBackground, MainMenu_LoadBaseTiles, MainMenu_LoadIconTilesA, MainMenu_LoadIconTilesB,
;     Mem_CopyFromBank, Mem_FillBc1, Owner_GenerateId_Far, Pal_FadeIn
; Reads: wMenuItem
; Writes: hFarcallAArg, hLcdcShadow, hScxShadow, hScyShadow, wMenuUpCol, wPaletteTarget, wState
; Listed in: Mode00_StateTable
; ================================================================================================================
; C
Mode00_State00_Init::
    ; Display, palettes, scroll.
    ld a, LCDCF_WIN9C00 | LCDCF_OBJ16 | LCDCF_OBJON | LCDCF_BGON ; $71C5
    ldh [hLcdcShadow], a                          ; $71C7
    ld a, DMGPAL_0123_NORMAL                      ; $71C9
    ld [wPaletteTarget], a                        ; $71CB
    ld [wPaletteTarget + $1], a                   ; $71CE
    ld a, $d2                                     ; $71D1
    ld [wPaletteTarget + $2], a                   ; $71D3
    xor a                                         ; $71D6
    ldh [hScxShadow], a                           ; $71D7
    ldh [hScyShadow], a                           ; $71D9
    ld [wMenuUpCol], a                            ; $71DB
    ldh [hFarcallAArg], a                         ; $71DE

    ; A new camera has no owner ID yet: it gets one here.
    farcall Owner_GenerateId_Far                  ; $71E0
    call MainMenu_LoadIconTilesB                  ; $71E8
    call MainMenu_LoadIconTilesA                  ; $71EB

    ; Tiles and map.
    call MainMenu_LoadBaseTiles                   ; $71EE
    call MainMenu_LoadBackground                  ; $71F1
    farcopy Mem_CopyFromBank, Gfx_15_5400_Mode00_State00_Init, $9000, $0100 ; $71F4
    farcopy Mem_CopyFromBank, Gfx_15_4600_Mode00_State00_Init, $8e00, $0300 ; $7202
    farcopy Mem_CopyFromBank, Gfx_15_4900_Mode00_State00_Init, $9700, $0100 ; $7210
    farcopy Mem_CopyFromBank, Gfx_15_5600_Mode00_State00_Init, $8500, $0100 ; $721E

    ; The map below the screen, blank.
    ld hl, $9a40                                  ; $722C
    ld bc, $01c0                                  ; $722F
    ld a, $7f                                     ; $7232
    call Mem_FillBc1                              ; $7234

    ; The LCD on, the music.
    screen_on                                     ; $7237
    call Pal_FadeIn                               ; $7240
    play_music MUSIC_MAIN_MENU                    ; $7243

    ; On to the item chosen last time.
    ld a, [wMenuItem]                             ; $724A
    ld c, a                                       ; $724D
    ld b, $00                                     ; $724E
    ld hl, Mode00_State00_Init_Tbl7259            ; $7250
    add hl, bc                                    ; $7253
    ld a, [hl]                                    ; $7254
    ld [wState], a                                ; $7255
    ret                                           ; $7258



; ================================================================================================================
; Mode00_State00_Init_Tbl7259
; The state of each menu item 0-6: states 1-7.
; -- cross-references, generated from the code --
; Data: 7 bytes
; Shown on: mode $00 state $00 (Main menu - init)
; Address taken by: Mode00_State00_Init
; ================================================================================================================
; C: auto: 7 bytes, bytes; referenced by Mode00_State00_Init. L3 pass: read in BGB in 203 replay(s) of the organic
; corpus, modes 00 (roms/jp_rev_a/experiments/l3_names/)
Mode00_State00_Init_Tbl7259::
    db $01, $02, $03, $04, $05, $06, $07


; ================================================================================================================
; Mode00_State01_Item0_Shoot
; Main menu state 1, SHOOT: A, B or Start: state 8 (launch); Left: VIEW (with a slide); Down: PLAY; Select: the
; lower page.
; -- cross-references, generated from the code --
; Calls: MainMenu_DrawUpperItem0, MainMenu_SlideA_Begin, MainMenu_TransitionToLowerPage, Snd_Sfx1
; Reads: hKeysNew, wState
; Writes: wAbResult, wMenuItem, wMenuSelUpper, wMenuStateCopy, wMenuUpCol
; Listed in: Mode00_StateTable
; ================================================================================================================
; C: upper page item 0 selected
Mode00_State01_Item0_Shoot::
    call MainMenu_DrawUpperItem0                  ; $7260
    ldh a, [hKeysNew]                             ; $7263

    ; A, B or Start: the keys kept, a sound, launch (state 8).
    and PADF_A | PADF_B | PADF_START              ; $7265
    jr z, jr_007_728a                             ; $7267

    ld [wAbResult], a                             ; $7269
    ld a, [wState]                                ; $726C
    ld [wMenuStateCopy], a                        ; $726F
    push af                                       ; $7272
    bit 0, a                                      ; $7273
    ld a, SFX1_KEY_A                              ; $7275
    call nz, Snd_Sfx1                             ; $7277
    pop af                                        ; $727A
    push af                                       ; $727B
    bit 1, a                                      ; $727C
    ld a, SFX1_KEY_B                              ; $727E
    call nz, Snd_Sfx1                             ; $7280
    pop af                                        ; $7283
    set_state STATE_00_LAUNCH                     ; $7284
    ret                                           ; $7289


jr_007_728a:
    ldh a, [hKeysNew]                             ; $728A

    ; Left: VIEW, with a slide.
    bit PADB_LEFT, a                              ; $728C
    jr z, jr_007_72ab                             ; $728E

    play_sfx3 SFX3_MAIN_MENU_SHOOT                ; $7290
    ld de, MainMenu_SlideA_Tbl0                   ; $7297
    ld hl, MainMenu_DrawUpperItem0                ; $729A
    call MainMenu_SlideA_Begin                    ; $729D
    ld a, $01                                     ; $72A0
    ld [wMenuItem], a                             ; $72A2
    set_state STATE_00_ITEM1_VIEW                 ; $72A5
    ret                                           ; $72AA


    ; Down: PLAY (left column).
jr_007_72ab:
    bit 7, a                                      ; $72AB
    jr z, jr_007_72ce                             ; $72AD

    play_sfx3 SFX3_MAIN_MENU_SHOOT                ; $72AF
    ld de, MainMenu_SlideA_Tbl0                   ; $72B6
    ld hl, MainMenu_DrawUpperItem0                ; $72B9
    call MainMenu_SlideA_Begin                    ; $72BC
    xor a                                         ; $72BF
    ld [wMenuUpCol], a                            ; $72C0
    ld a, $02                                     ; $72C3
    ld [wMenuItem], a                             ; $72C5
    set_state STATE_00_ITEM2_ARCADE               ; $72C8
    ret                                           ; $72CD


    ; Select: the lower page.
jr_007_72ce:
    bit 2, a                                      ; $72CE
    ret z                                         ; $72D0

    play_sfx3 SFX3_MAIN_MENU_SHOOT                ; $72D1
    ld de, MainMenu_SlideA_Tbl0                   ; $72D8
    ld hl, MainMenu_DrawUpperItem0                ; $72DB
    call MainMenu_SlideA_Begin                    ; $72DE
    call MainMenu_TransitionToLowerPage           ; $72E1
    ld a, $00                                     ; $72E4
    ld [wMenuSelUpper], a                         ; $72E6
    ret                                           ; $72E9



; ================================================================================================================
; Mode00_State02_Item1_View
; Main menu state 2, VIEW: A, B or Start: state 8; Right: SHOOT; Down: PLAY (remembering the left column); Select:
; the lower page.
; -- cross-references, generated from the code --
; Calls: MainMenu_DrawUpperItem1, MainMenu_SlideA_Begin, MainMenu_TransitionToLowerPage, Snd_Sfx1
; Reads: hKeysNew, wState
; Writes: wAbResult, wMenuItem, wMenuSelUpper, wMenuStateCopy, wMenuUpCol
; Listed in: Mode00_StateTable
; ================================================================================================================
; C: upper page item 1 selected
Mode00_State02_Item1_View::
    call MainMenu_DrawUpperItem1                  ; $72EA
    ldh a, [hKeysNew]                             ; $72ED

    ; A, B or Start: the keys kept, a sound, launch (state 8).
    and PADF_A | PADF_B | PADF_START              ; $72EF
    jr z, jr_007_7314                             ; $72F1

    ld [wAbResult], a                             ; $72F3
    ld a, [wState]                                ; $72F6
    ld [wMenuStateCopy], a                        ; $72F9
    push af                                       ; $72FC
    bit 0, a                                      ; $72FD
    ld a, SFX1_KEY_A                              ; $72FF
    call nz, Snd_Sfx1                             ; $7301
    pop af                                        ; $7304
    push af                                       ; $7305
    bit 1, a                                      ; $7306
    ld a, SFX1_KEY_B                              ; $7308
    call nz, Snd_Sfx1                             ; $730A
    pop af                                        ; $730D
    set_state STATE_00_LAUNCH                     ; $730E
    ret                                           ; $7313


jr_007_7314:
    ldh a, [hKeysNew]                             ; $7314

    ; Right: SHOOT.
    bit PADB_RIGHT, a                             ; $7316
    jr z, jr_007_7334                             ; $7318

    play_sfx3 SFX3_MAIN_MENU_VIEW_ARCADE          ; $731A
    ld de, MainMenu_SlideA_Tbl1                   ; $7321
    ld hl, MainMenu_DrawUpperItem1                ; $7324
    call MainMenu_SlideA_Begin                    ; $7327
    xor a                                         ; $732A
    ld [wMenuItem], a                             ; $732B
    set_state STATE_00_ITEM0_SHOOT                ; $732E
    ret                                           ; $7333


    ; Down: PLAY (right column).
jr_007_7334:
    bit 7, a                                      ; $7334
    jr z, jr_007_734f                             ; $7336

    ld a, $01                                     ; $7338
    ld [wMenuUpCol], a                            ; $733A
    ld a, $02                                     ; $733D
    ld [wMenuItem], a                             ; $733F
    play_sfx1 SFX1_KEY_START                      ; $7342
    set_state STATE_00_ITEM2_ARCADE               ; $7349
    ret                                           ; $734E


    ; Select: the lower page.
jr_007_734f:
    bit 2, a                                      ; $734F
    ret z                                         ; $7351

    call MainMenu_TransitionToLowerPage           ; $7352
    ld a, $01                                     ; $7355
    ld [wMenuSelUpper], a                         ; $7357
    ret                                           ; $735A



; ================================================================================================================
; Mode00_State03_Item2_Arcade
; Main menu state 3, PLAY: A, B or Start: state 8; Select: the lower page; Right: SHOOT; Left: VIEW; Up: the item
; above that it came from (`wMenuUpCol`).
; -- cross-references, generated from the code --
; Calls: MainMenu_DrawUpperItem2, MainMenu_SlideA_Begin, MainMenu_TransitionToLowerPage, Snd_Sfx1,
;     Vram_CopyFromBank
; Reads: hKeysNew, wMenuUpCol, wState
; Writes: wAbResult, wMenuItem, wMenuSelUpper, wMenuStateCopy
; Listed in: Mode00_StateTable
; ================================================================================================================
; C: upper page item 2 selected
Mode00_State03_Item2_Arcade::
    call MainMenu_DrawUpperItem2                  ; $735B
    ldh a, [hKeysNew]                             ; $735E

    ; A, B or Start: the keys kept, a sound, launch (state 8).
    and PADF_A | PADF_B | PADF_START              ; $7360
    jr z, jr_007_7385                             ; $7362

    ld [wAbResult], a                             ; $7364
    ld a, [wState]                                ; $7367
    ld [wMenuStateCopy], a                        ; $736A
    push af                                       ; $736D
    bit 0, a                                      ; $736E
    ld a, SFX1_KEY_A                              ; $7370
    call nz, Snd_Sfx1                             ; $7372
    pop af                                        ; $7375
    push af                                       ; $7376
    bit 1, a                                      ; $7377
    ld a, SFX1_KEY_B                              ; $7379
    call nz, Snd_Sfx1                             ; $737B
    pop af                                        ; $737E
    set_state STATE_00_LAUNCH                     ; $737F
    ret                                           ; $7384


jr_007_7385:
    ldh a, [hKeysNew]                             ; $7385

    ; Select: the lower page.
    bit PADB_SELECT, a                            ; $7387
    jr z, jr_007_7394                             ; $7389

    call MainMenu_TransitionToLowerPage           ; $738B
    ld a, $02                                     ; $738E
    ld [wMenuSelUpper], a                         ; $7390
    ret                                           ; $7393


    ; Right: SHOOT, with a slide.
jr_007_7394:
    bit 4, a                                      ; $7394
    jr z, jr_007_73c0                             ; $7396

jr_007_7398:
    farcopy Vram_CopyFromBank, Gfx_15_4E00_MainMenu_LoadBaseTiles, $8300, $0200 ; $7398
    play_sfx3 SFX3_MAIN_MENU_VIEW_ARCADE          ; $73A6
    ld de, MainMenu_SlideA_Tbl1                   ; $73AD
    ld hl, MainMenu_DrawUpperItem2                ; $73B0
    call MainMenu_SlideA_Begin                    ; $73B3
    xor a                                         ; $73B6
    ld [wMenuItem], a                             ; $73B7
    set_state STATE_00_ITEM0_SHOOT                ; $73BA
    ret                                           ; $73BF


    ; Left: VIEW.
jr_007_73c0:
    bit 5, a                                      ; $73C0
    jr z, jr_007_73e4                             ; $73C2

jr_007_73c4:
    farcopy Vram_CopyFromBank, Gfx_15_4E00_MainMenu_LoadBaseTiles, $8300, $0200 ; $73C4
    ld a, $01                                     ; $73D2
    ld [wMenuItem], a                             ; $73D4
    play_sfx1 SFX1_KEY_START                      ; $73D7
    set_state STATE_00_ITEM1_VIEW                 ; $73DE
    ret                                           ; $73E3


    ; Up: back to the item above it came from (SHOOT or VIEW).
jr_007_73e4:
    bit 6, a                                      ; $73E4
    ret z                                         ; $73E6

    ld a, [wMenuUpCol]                            ; $73E7
    and a                                         ; $73EA
    jr z, jr_007_7398                             ; $73EB

    jr jr_007_73c4                                ; $73ED


; ================================================================================================================
; MainMenu_TransitionToLowerPage
; Select on the upper page: the icon slides out, the screen shakes 3 frames by a random -1 to +2 pixels, the lower
; page slides in, and the lower item last chosen (`wMenuSelLower`) is selected.
; -- cross-references, generated from the code --
; Called by: Mode00_State01_Item0_Shoot, Mode00_State02_Item1_View, Mode00_State03_Item2_Arcade
; Calls: MainMenu_SlideB_Begin, MainMenu_SlideC_Begin, Rng_Next, Vram_CopyFromBank
; Reads: wMenuSelLower
; Writes: hScxShadow, hScyShadow, wMenuItem
; ================================================================================================================
; C: screen shake and page slide
MainMenu_TransitionToLowerPage::
    play_sfx1 SFX1_MAIN_MENU_PAGE_TURN            ; $73EF

    ; The icon slides out.
    ld de, MainMenu_SlideB_Tbl0                   ; $73F6
    ld hl, MainMenu_TransitionToLowerPage_74A8    ; $73F9
    call MainMenu_SlideB_Begin                    ; $73FC
    ld a, $03                                     ; $73FF

jr_007_7401:
    push af                                       ; $7401

    ; 3 frames of shake: SCX and SCY at random -1 to +2.
    call Rng_Next                                 ; $7402
    and $03                                       ; $7405
    sub $01                                       ; $7407
    ldh [hScxShadow], a                           ; $7409
    call Rng_Next                                 ; $740B
    and $03                                       ; $740E
    sub $01                                       ; $7410
    ldh [hScyShadow], a                           ; $7412
    rst Rst08_WaitVBlank                          ; $7414
    pop af                                        ; $7415
    dec a                                         ; $7416
    jr nz, jr_007_7401                            ; $7417

    xor a                                         ; $7419
    ldh [hScxShadow], a                           ; $741A
    ldh [hScyShadow], a                           ; $741C
    play_sfx1 SFX1_MAIN_MENU_PAGE_DOWN            ; $741E

    ; The lower page slides in.
    ld de, MainMenu_SlideB_Tbl2                   ; $7425
    ld hl, MainMenu_TransitionToLowerPage_74A8    ; $7428
    call MainMenu_SlideB_Begin                    ; $742B
    ld de, MainMenu_SlideC_Tbl0                   ; $742E
    ld hl, MainMenu_TransitionToLowerPage_74A8    ; $7431
    call MainMenu_SlideC_Begin                    ; $7434

    ; The lower item chosen last (DOODLE, LINK, SPECIAL or EDIT): its background tiles, item and state.
    ld a, [wMenuSelLower]                         ; $7437
    and a                                         ; $743A
    jr nz, jr_007_7456                            ; $743B

    farcopy Vram_CopyFromBank, Gfx_15_4D00_MainMenu_LoadBackground, $8700, $0100 ; $743D
    ld a, $03                                     ; $744B
    ld [wMenuItem], a                             ; $744D
    set_state STATE_00_ITEM3_DOODLE               ; $7450
    ret                                           ; $7455


jr_007_7456:
    cp $01                                        ; $7456
    jr nz, jr_007_7473                            ; $7458

    farcopy Vram_CopyFromBank, Gfx_15_4A00_MainMenu_LoadBackground, $8700, $0100 ; $745A
    ld a, $04                                     ; $7468
    ld [wMenuItem], a                             ; $746A
    set_state STATE_00_ITEM4_LINK                 ; $746D
    ret                                           ; $7472


jr_007_7473:
    cp $02                                        ; $7473
    jr nz, jr_007_7490                            ; $7475

    farcopy Vram_CopyFromBank, Gfx_15_4B00_MainMenu_LoadBackground, $8700, $0100 ; $7477
    ld a, $05                                     ; $7485
    ld [wMenuItem], a                             ; $7487
    set_state STATE_00_ITEM5_SPECIAL              ; $748A
    ret                                           ; $748F


jr_007_7490:
    farcopy Vram_CopyFromBank, Gfx_15_4C00_MainMenu_LoadBackground, $8700, $0100 ; $7490
    ld a, $06                                     ; $749E
    ld [wMenuItem], a                             ; $74A0
    set_state STATE_00_ITEM6_EDIT                 ; $74A3

; ================================================================================================================
; MainMenu_TransitionToLowerPage_74A8
; -- cross-references, generated from the code --
; Address taken by: MainMenu_TransitionToLowerPage
; ================================================================================================================
MainMenu_TransitionToLowerPage_74A8:
    ret                                           ; $74A8



; ================================================================================================================
; Mode00_State04_Item3_Doodle
; Main menu state 4, DOODLE: A: state 8; Up: LINK; Right: SPECIAL; Down: EDIT; Select: the upper page (remembering
; DOODLE).
; -- cross-references, generated from the code --
; Calls: MainMenu_DrawLowerItem3, MainMenu_TransitionToUpperPage, Oam_ClearShadow, Vram_CopyFromBank
; Reads: hKeysNew, wState
; Writes: wAbResult, wMenuItem, wMenuSelLower, wMenuStateCopy
; Listed in: Mode00_StateTable
; ================================================================================================================
; C: lower page item 3 selected
Mode00_State04_Item3_Doodle::
    ; A: a sound, the item starts.
    call MainMenu_DrawLowerItem3                  ; $74A9
    ldh a, [hKeysNew]                             ; $74AC
    bit PADB_A, a                                 ; $74AE
    jr z, jr_007_74c8                             ; $74B0

    ld [wAbResult], a                             ; $74B2
    ld a, [wState]                                ; $74B5
    ld [wMenuStateCopy], a                        ; $74B8
    play_sfx1 SFX1_KEY_A                          ; $74BB
    set_state STATE_00_LAUNCH                     ; $74C2
    ret                                           ; $74C7


    ; UP: LINK.
jr_007_74c8:
    ldh a, [hKeysNew]                             ; $74C8
    bit PADB_UP, a                                ; $74CA
    jr z, jr_007_74f2                             ; $74CC

    play_sfx1 SFX1_MAIN_MENU_MOVE                 ; $74CE
    call Oam_ClearShadow                          ; $74D5
    rst Rst08_WaitVBlank                          ; $74D8
    farcopy Vram_CopyFromBank, Gfx_15_4A00_MainMenu_LoadBackground, $8700, $0100 ; $74D9
    ld a, $04                                     ; $74E7
    ld [wMenuItem], a                             ; $74E9
    set_state STATE_00_ITEM4_LINK                 ; $74EC
    ret                                           ; $74F1


    ; RIGHT: SPECIAL.
jr_007_74f2:
    bit 4, a                                      ; $74F2
    jr z, jr_007_751a                             ; $74F4

    play_sfx1 SFX1_MAIN_MENU_MOVE                 ; $74F6
    call Oam_ClearShadow                          ; $74FD
    rst Rst08_WaitVBlank                          ; $7500
    farcopy Vram_CopyFromBank, Gfx_15_4B00_MainMenu_LoadBackground, $8700, $0100 ; $7501
    ld a, $05                                     ; $750F
    ld [wMenuItem], a                             ; $7511
    set_state STATE_00_ITEM5_SPECIAL              ; $7514
    ret                                           ; $7519


    ; DOWN: EDIT.
jr_007_751a:
    bit 7, a                                      ; $751A
    jr z, jr_007_7542                             ; $751C

    play_sfx1 SFX1_MAIN_MENU_MOVE                 ; $751E
    call Oam_ClearShadow                          ; $7525
    rst Rst08_WaitVBlank                          ; $7528
    farcopy Vram_CopyFromBank, Gfx_15_4C00_MainMenu_LoadBackground, $8700, $0100 ; $7529
    ld a, $06                                     ; $7537
    ld [wMenuItem], a                             ; $7539
    set_state STATE_00_ITEM6_EDIT                 ; $753C
    ret                                           ; $7541


    ; SELECT or B: the upper page.
jr_007_7542:
    bit 2, a                                      ; $7542
    jr nz, jr_007_7549                            ; $7544

    bit 1, a                                      ; $7546
    ret z                                         ; $7548

jr_007_7549:
    xor a                                         ; $7549
    ld [wMenuSelLower], a                         ; $754A
    call MainMenu_TransitionToUpperPage           ; $754D
    ret                                           ; $7550



; ================================================================================================================
; Mode00_State05_Item4_Link
; Main menu state 5, LINK: A: state 8; Left: DOODLE; Right: SPECIAL; Down: EDIT; Select: the upper page.
; -- cross-references, generated from the code --
; Calls: MainMenu_DrawLowerItem4, MainMenu_TransitionToUpperPage, Oam_ClearShadow, Vram_CopyFromBank
; Reads: hKeysNew, wState
; Writes: wAbResult, wMenuItem, wMenuSelLower, wMenuStateCopy
; Listed in: Mode00_StateTable
; ================================================================================================================
; C: lower page item 4 selected
Mode00_State05_Item4_Link::
    ; A: a sound, the item starts.
    call MainMenu_DrawLowerItem4                  ; $7551
    ldh a, [hKeysNew]                             ; $7554
    bit PADB_A, a                                 ; $7556
    jr z, jr_007_7570                             ; $7558

    ld [wAbResult], a                             ; $755A
    ld a, [wState]                                ; $755D
    ld [wMenuStateCopy], a                        ; $7560
    play_sfx1 SFX1_KEY_A                          ; $7563
    set_state STATE_00_LAUNCH                     ; $756A
    ret                                           ; $756F


    ; LEFT: DOODLE.
jr_007_7570:
    ldh a, [hKeysNew]                             ; $7570
    bit PADB_LEFT, a                              ; $7572
    jr z, jr_007_759a                             ; $7574

    play_sfx1 SFX1_MAIN_MENU_MOVE                 ; $7576
    call Oam_ClearShadow                          ; $757D
    rst Rst08_WaitVBlank                          ; $7580
    farcopy Vram_CopyFromBank, Gfx_15_4D00_MainMenu_LoadBackground, $8700, $0100 ; $7581
    ld a, $03                                     ; $758F
    ld [wMenuItem], a                             ; $7591
    set_state STATE_00_ITEM3_DOODLE               ; $7594
    ret                                           ; $7599


    ; RIGHT: SPECIAL.
jr_007_759a:
    bit 4, a                                      ; $759A
    jr z, jr_007_75c2                             ; $759C

    play_sfx1 SFX1_MAIN_MENU_MOVE                 ; $759E
    call Oam_ClearShadow                          ; $75A5
    rst Rst08_WaitVBlank                          ; $75A8
    farcopy Vram_CopyFromBank, Gfx_15_4B00_MainMenu_LoadBackground, $8700, $0100 ; $75A9
    ld a, $05                                     ; $75B7
    ld [wMenuItem], a                             ; $75B9
    set_state STATE_00_ITEM5_SPECIAL              ; $75BC
    ret                                           ; $75C1


    ; DOWN: EDIT.
jr_007_75c2:
    bit 7, a                                      ; $75C2
    jr z, jr_007_75ea                             ; $75C4

    play_sfx1 SFX1_MAIN_MENU_MOVE                 ; $75C6
    call Oam_ClearShadow                          ; $75CD
    rst Rst08_WaitVBlank                          ; $75D0
    farcopy Vram_CopyFromBank, Gfx_15_4C00_MainMenu_LoadBackground, $8700, $0100 ; $75D1
    ld a, $06                                     ; $75DF
    ld [wMenuItem], a                             ; $75E1
    set_state STATE_00_ITEM6_EDIT                 ; $75E4
    ret                                           ; $75E9


    ; SELECT or B: the upper page.
jr_007_75ea:
    bit 2, a                                      ; $75EA
    jr nz, jr_007_75f1                            ; $75EC

    bit 1, a                                      ; $75EE
    ret z                                         ; $75F0

jr_007_75f1:
    ld a, $01                                     ; $75F1
    ld [wMenuSelLower], a                         ; $75F3
    call MainMenu_TransitionToUpperPage           ; $75F6
    ret                                           ; $75F9



; ================================================================================================================
; Mode00_State06_Item5_Special
; Main menu state 6, SPECIAL: A: state 8; Up: LINK; Left: DOODLE; Down: EDIT; Select: the upper page.
; -- cross-references, generated from the code --
; Calls: MainMenu_DrawLowerItem5, MainMenu_TransitionToUpperPage, Oam_ClearShadow, Vram_CopyFromBank
; Reads: hKeysNew, wState
; Writes: wAbResult, wMenuItem, wMenuSelLower, wMenuStateCopy
; Listed in: Mode00_StateTable
; ================================================================================================================
; C: lower page item 5 selected
Mode00_State06_Item5_Special::
    ; A: a sound, the item starts.
    call MainMenu_DrawLowerItem5                  ; $75FA
    ldh a, [hKeysNew]                             ; $75FD
    bit PADB_A, a                                 ; $75FF
    jr z, jr_007_7619                             ; $7601

    ld [wAbResult], a                             ; $7603
    ld a, [wState]                                ; $7606
    ld [wMenuStateCopy], a                        ; $7609
    play_sfx1 SFX1_KEY_A                          ; $760C
    set_state STATE_00_LAUNCH                     ; $7613
    ret                                           ; $7618


    ; UP: LINK.
jr_007_7619:
    ldh a, [hKeysNew]                             ; $7619
    bit PADB_UP, a                                ; $761B
    jr z, jr_007_7643                             ; $761D

    play_sfx1 SFX1_MAIN_MENU_MOVE                 ; $761F
    call Oam_ClearShadow                          ; $7626
    rst Rst08_WaitVBlank                          ; $7629
    farcopy Vram_CopyFromBank, Gfx_15_4A00_MainMenu_LoadBackground, $8700, $0100 ; $762A
    ld a, $04                                     ; $7638
    ld [wMenuItem], a                             ; $763A
    set_state STATE_00_ITEM4_LINK                 ; $763D
    ret                                           ; $7642


    ; LEFT: DOODLE.
jr_007_7643:
    bit 5, a                                      ; $7643
    jr z, jr_007_766b                             ; $7645

    play_sfx1 SFX1_MAIN_MENU_MOVE                 ; $7647
    call Oam_ClearShadow                          ; $764E
    rst Rst08_WaitVBlank                          ; $7651
    farcopy Vram_CopyFromBank, Gfx_15_4D00_MainMenu_LoadBackground, $8700, $0100 ; $7652
    ld a, $03                                     ; $7660
    ld [wMenuItem], a                             ; $7662
    set_state STATE_00_ITEM3_DOODLE               ; $7665
    ret                                           ; $766A


    ; DOWN: EDIT.
jr_007_766b:
    bit 7, a                                      ; $766B
    jr z, jr_007_7693                             ; $766D

    play_sfx1 SFX1_MAIN_MENU_MOVE                 ; $766F
    call Oam_ClearShadow                          ; $7676
    rst Rst08_WaitVBlank                          ; $7679
    farcopy Vram_CopyFromBank, Gfx_15_4C00_MainMenu_LoadBackground, $8700, $0100 ; $767A
    ld a, $06                                     ; $7688
    ld [wMenuItem], a                             ; $768A
    set_state STATE_00_ITEM6_EDIT                 ; $768D
    ret                                           ; $7692


    ; SELECT or B: the upper page.
jr_007_7693:
    bit 2, a                                      ; $7693
    jr nz, jr_007_769a                            ; $7695

    bit 1, a                                      ; $7697
    ret z                                         ; $7699

jr_007_769a:
    ld a, $02                                     ; $769A
    ld [wMenuSelLower], a                         ; $769C
    call MainMenu_TransitionToUpperPage           ; $769F
    ret                                           ; $76A2



; ================================================================================================================
; Mode00_State07_Item6_Edit
; Main menu state 7, EDIT: A: state 8; Up: LINK; Right: SPECIAL; Left: DOODLE; Select: the upper page.
; -- cross-references, generated from the code --
; Calls: MainMenu_DrawLowerItem6, MainMenu_TransitionToUpperPage, Oam_ClearShadow, Vram_CopyFromBank
; Reads: hKeysNew, wState
; Writes: wAbResult, wMenuItem, wMenuSelLower, wMenuStateCopy
; Listed in: Mode00_StateTable
; ================================================================================================================
; C: lower page item 6 selected
Mode00_State07_Item6_Edit::
    ; A: a sound, the item starts.
    call MainMenu_DrawLowerItem6                  ; $76A3
    ldh a, [hKeysNew]                             ; $76A6
    bit PADB_A, a                                 ; $76A8
    jr z, jr_007_76c2                             ; $76AA

    ld [wAbResult], a                             ; $76AC
    ld a, [wState]                                ; $76AF
    ld [wMenuStateCopy], a                        ; $76B2
    play_sfx1 SFX1_KEY_A                          ; $76B5
    set_state STATE_00_LAUNCH                     ; $76BC
    ret                                           ; $76C1


    ; UP: LINK.
jr_007_76c2:
    ldh a, [hKeysNew]                             ; $76C2
    bit PADB_UP, a                                ; $76C4
    jr z, jr_007_76ec                             ; $76C6

    play_sfx1 SFX1_MAIN_MENU_MOVE                 ; $76C8
    call Oam_ClearShadow                          ; $76CF
    rst Rst08_WaitVBlank                          ; $76D2
    farcopy Vram_CopyFromBank, Gfx_15_4A00_MainMenu_LoadBackground, $8700, $0100 ; $76D3
    ld a, $04                                     ; $76E1
    ld [wMenuItem], a                             ; $76E3
    set_state STATE_00_ITEM4_LINK                 ; $76E6
    ret                                           ; $76EB


    ; RIGHT: SPECIAL.
jr_007_76ec:
    bit 4, a                                      ; $76EC
    jr z, jr_007_7714                             ; $76EE

    play_sfx1 SFX1_MAIN_MENU_MOVE                 ; $76F0
    call Oam_ClearShadow                          ; $76F7
    rst Rst08_WaitVBlank                          ; $76FA
    farcopy Vram_CopyFromBank, Gfx_15_4B00_MainMenu_LoadBackground, $8700, $0100 ; $76FB
    ld a, $05                                     ; $7709
    ld [wMenuItem], a                             ; $770B
    set_state STATE_00_ITEM5_SPECIAL              ; $770E
    ret                                           ; $7713


    ; LEFT: DOODLE.
jr_007_7714:
    bit 5, a                                      ; $7714
    jr z, jr_007_773c                             ; $7716

    play_sfx1 SFX1_MAIN_MENU_MOVE                 ; $7718
    call Oam_ClearShadow                          ; $771F
    rst Rst08_WaitVBlank                          ; $7722
    farcopy Vram_CopyFromBank, Gfx_15_4D00_MainMenu_LoadBackground, $8700, $0100 ; $7723
    ld a, $03                                     ; $7731
    ld [wMenuItem], a                             ; $7733
    set_state STATE_00_ITEM3_DOODLE               ; $7736
    ret                                           ; $773B


    ; SELECT or B: the upper page.
jr_007_773c:
    bit 2, a                                      ; $773C
    jr nz, jr_007_7743                            ; $773E

    bit 1, a                                      ; $7740
    ret z                                         ; $7742

jr_007_7743:
    ld a, $03                                     ; $7743
    ld [wMenuSelLower], a                         ; $7745
    call MainMenu_TransitionToUpperPage           ; $7748
    ret                                           ; $774B



; ================================================================================================================
; MainMenu_TransitionToUpperPage
; Select on the lower page: the page slides out and the upper one in; the upper item last chosen (`wMenuSelUpper`)
; is selected.
; -- cross-references, generated from the code --
; Called by: Mode00_State04_Item3_Doodle, Mode00_State05_Item4_Link, Mode00_State06_Item5_Special,
;     Mode00_State07_Item6_Edit
; Calls: MainMenu_SlideA_Begin, MainMenu_SlideB_Begin, MainMenu_SlideC_Begin
; Reads: wMenuSelUpper
; Writes: wMenuItem
; ================================================================================================================
; C
MainMenu_TransitionToUpperPage::
    ; The lower page leaves.
    play_sfx1 SFX1_MAIN_MENU_PAGE_UP              ; $774C
    ld de, MainMenu_SlideC_Tbl1                   ; $7753
    ld hl, MainMenu_NoDrawCallback                ; $7756
    call MainMenu_SlideC_Begin                    ; $7759
    ld de, MainMenu_SlideB_Tbl3                   ; $775C
    ld hl, MainMenu_NoDrawCallback                ; $775F
    call MainMenu_SlideB_Begin                    ; $7762

    ; The upper page comes.
    play_sfx1 SFX1_MAIN_MENU_PAGE_TURN            ; $7765
    ld de, MainMenu_SlideB_Tbl1                   ; $776C
    ld hl, MainMenu_NoDrawCallback                ; $776F
    call MainMenu_SlideB_Begin                    ; $7772

    ; The item chosen last time was not SHOOT: to that one.
    ld a, [wMenuSelUpper]                         ; $7775
    and a                                         ; $7778
    jr nz, MainMenu_ReturnToUpperItem             ; $7779

    ; SHOOT.
    play_sfx3 SFX3_MAIN_MENU_VIEW_ARCADE          ; $777B
    ld de, MainMenu_SlideA_Tbl1                   ; $7782
    ld hl, MainMenu_NoDrawCallback                ; $7785
    call MainMenu_SlideA_Begin                    ; $7788
    xor a                                         ; $778B
    ld [wMenuItem], a                             ; $778C
    set_state STATE_00_ITEM0_SHOOT                ; $778F


; ================================================================================================================
; MainMenu_NoDrawCallback
; A bare `ret` used as the draw callback of a slide.
; -- cross-references, generated from the code --
; Address taken by: MainMenu_TransitionToUpperPage
; ================================================================================================================
; C: a bare ret used as the draw callback
MainMenu_NoDrawCallback::
    ret                                           ; $7794



; ================================================================================================================
; MainMenu_ReturnToUpperItem
; Back to VIEW (1) or PLAY (2) after the slide to the upper page.
; -- cross-references, generated from the code --
; Jumped to from: MainMenu_TransitionToUpperPage
; Writes: wMenuItem
; ================================================================================================================
; C: state 1 / 2 / 3 by menu_sel_upper. L3 pass: executed in BGB in 33 replay(s) of the organic corpus, modes 00
; (roms/jp_rev_a/experiments/l3_names/)
MainMenu_ReturnToUpperItem::
    cp $01                                        ; $7795
    jr nz, jr_007_77a4                            ; $7797

    ld a, $01                                     ; $7799
    ld [wMenuItem], a                             ; $779B
    set_state STATE_00_ITEM1_VIEW                 ; $779E
    ret                                           ; $77A3


jr_007_77a4:
    ld a, $02                                     ; $77A4
    ld [wMenuItem], a                             ; $77A6
    set_state STATE_00_ITEM2_ARCADE               ; $77A9
    ret                                           ; $77AE



; ================================================================================================================
; Mode00_State08_Launch
; Main menu state 8. A: the mode of the item (`MainMenu_ItemModeTbl`), state 0, screen off (a value of
; `MODE_COUNT` or more would return to the item's state). B: the title scenes (mode $19). Start: the owner screens
; (mode $08).
; -- cross-references, generated from the code --
; Reads: wAbResult, wMenuItem, wMenuStateCopy
; Writes: wDoodleFromShutterbug, wMode, wState
; Listed in: Mode00_StateTable
; ================================================================================================================
; C: mode := ItemModeTbl [menu_item]; B -> mode $19; Start -> mode 8
Mode00_State08_Launch::
    ld a, [wAbResult]                             ; $77AF
    bit 0, a                                      ; $77B2
    jr z, jr_007_77e4                             ; $77B4

    ; A: the mode of this item.
    ld a, [wMenuItem]                             ; $77B6
    ld e, a                                       ; $77B9
    ld d, $00                                     ; $77BA
    ld hl, MainMenu_ItemModeTbl                   ; $77BC
    add hl, de                                    ; $77BF
    ld a, [hl]                                    ; $77C0
    cp MODE_COUNT                                 ; $77C1
    jr c, jr_007_77d3                             ; $77C3

    ; No such mode: refused. The table has no such entry.
    play_sfx1 SFX1_BEEP_REFUSED                   ; $77C5
    ld a, [wMenuStateCopy]                        ; $77CC
    ld [wState], a                                ; $77CF
    ret                                           ; $77D2


    ; The mode, from its state 0.
jr_007_77d3:
    ld [wMode], a                                 ; $77D3
    xor a                                         ; $77D6
    ld [wState], a                                ; $77D7
    ld [wDoodleFromShutterbug], a                 ; $77DA
    screen_off                                    ; $77DD
    ret                                           ; $77E3


jr_007_77e4:
    bit 1, a                                      ; $77E4
    jr z, jr_007_77f9                             ; $77E6

    ; B: the title screen.
    ld a, MODE_TITLE_SCREENS                      ; $77E8
    ld [wMode], a                                 ; $77EA
    set_state STATE_19_TITLE_FROM_MENU            ; $77ED
    screen_off                                    ; $77F2
    ret                                           ; $77F8


    ; Start: the owner's screens.
jr_007_77f9:
    ld a, MODE_USER_SCREENS                       ; $77F9
    ld [wMode], a                                 ; $77FB
    set_state STATE_08_INIT                       ; $77FE
    ret                                           ; $7803



; ================================================================================================================
; MainMenu_ItemModeTbl
; The mode of each item: SHOOT $01, VIEW $02, PLAY $07 (Space Fever II), DOODLE $04, LINK $06, SPECIAL $03, EDIT
; $05.
; -- cross-references, generated from the code --
; Data: 8 bytes
; Shown on: mode $00 state $08 (Main menu - launch)
; Address taken by: Mode00_State08_Launch
; ================================================================================================================
; C: $01 $02 $07 $04 $06 $03 $05
MainMenu_ItemModeTbl::
    db MODE_SHOOT_PARLOR, MODE_VIEW_MENU, MODE_ARCADE_SPACE_FEVER, MODE_DOODLE_MENU, MODE_LINK_MENU, MODE_SPECIAL_MENU, MODE_EDIT_MENU, MODE_NONE


; ================================================================================================================
; MainMenu_LoadIconTilesA
; Main menu: the icon tiles, set A.
; -- cross-references, generated from the code --
; Called by: Mode00_State00_Init
; Calls: Mem_CopyFromBank
; Reads: wMenuItem
; ================================================================================================================
; C: L3 pass: executed in BGB in 203 replay(s) of the organic corpus, modes 00 (roms/jp_rev_a/experiments/l3_names/)
MainMenu_LoadIconTilesA::
    ld a, [wMenuItem]                             ; $780C
    and a                                         ; $780F
    jr z, jr_007_7834                             ; $7810

    cp $03                                        ; $7812
    jr nc, jr_007_7825                            ; $7814

    farcopy Mem_CopyFromBank, Gfx_16_7180_MainMenu_BallHeadAnim_F4, $9100, $0200 ; $7816
    ret                                           ; $7824


jr_007_7825:
    farcopy Mem_CopyFromBank, Gfx_16_7B80_MainMenu_BallHeadAnim_F9, $9100, $0200 ; $7825
    ret                                           ; $7833


jr_007_7834:
    farcopy Mem_CopyFromBank, Gfx_16_6980_MainMenu_BallHeadAnim_F0, $9100, $0200 ; $7834
    ret                                           ; $7842



; ================================================================================================================
; MainMenu_LoadIconTilesB
; Main menu: the icon tiles, set B.
; -- cross-references, generated from the code --
; Called by: Mode00_State00_Init
; Calls: Mem_CopyFromBank
; Reads: wMenuItem
; ================================================================================================================
; C: L3 pass: executed in BGB in 203 replay(s) of the organic corpus, modes 00 (roms/jp_rev_a/experiments/l3_names/)
MainMenu_LoadIconTilesB::
    ld a, [wMenuItem]                             ; $7843
    cp $03                                        ; $7846
    jr nc, jr_007_7859                            ; $7848

    farcopy Mem_CopyFromBank, Gfx_16_5580_MainMenu_IconStripB_F0, $9200, $0500 ; $784A
    ret                                           ; $7858


jr_007_7859:
    farcopy Mem_CopyFromBank, Gfx_11_4A00_MainMenu_IconStripB_F6, $9200, $0500 ; $7859
    ret                                           ; $7867



; ================================================================================================================
; MainMenu_LoadBaseTiles
; Main menu: the base tiles.
; -- cross-references, generated from the code --
; Called by: Mode00_State00_Init
; Calls: Mem_CopyFromBank
; ================================================================================================================
; C: L3 pass: executed in BGB in 203 replay(s) of the organic corpus, modes 00 (roms/jp_rev_a/experiments/l3_names/)
MainMenu_LoadBaseTiles::
    farcopy Mem_CopyFromBank, Gfx_11_4F00_MainMenu_LoadBaseTiles, $8000, $0300 ; $7868
    farcopy Mem_CopyFromBank, Gfx_15_4E00_MainMenu_LoadBaseTiles, $8300, $0200 ; $7876
    ret                                           ; $7884



; ================================================================================================================
; MainMenu_LoadBackground
; Main menu: the background map.
; -- cross-references, generated from the code --
; Called by: Mode00_State00_Init
; Calls: Mem_CopyFromBank
; Reads: wMenuItem
; ================================================================================================================
; C: L3 pass: executed in BGB in 203 replay(s) of the organic corpus, modes 00 (roms/jp_rev_a/experiments/l3_names/)
MainMenu_LoadBackground::
    ; The page of SHOOT, VIEW and PLAY.
    farcopy Mem_CopyFromBank, Map_26_5A00_MainMenu_LoadBackground, $9800, $0240 ; $7885
    farcopy Mem_CopyFromBank, Gfx_15_4000_MainMenu_LoadBackground, $8800, $0600 ; $7893
    ld a, [wMenuItem]                             ; $78A1
    cp $03                                        ; $78A4
    ret c                                         ; $78A6

    ; The other page: its map on top,
    farcopy Mem_CopyFromBank, Map_27_5F30_MainMenu_LoadBackground, $9860, $01c0 ; $78A7

    ; and the picture of the item chosen last time.
    ld a, [wMenuItem]                             ; $78B5
    cp $03                                        ; $78B8
    jr nz, jr_007_78cb                            ; $78BA

    farcopy Mem_CopyFromBank, Gfx_15_4D00_MainMenu_LoadBackground, $8700, $0100 ; $78BC
    ret                                           ; $78CA


jr_007_78cb:
    cp $04                                        ; $78CB
    jr nz, jr_007_78de                            ; $78CD

    farcopy Mem_CopyFromBank, Gfx_15_4A00_MainMenu_LoadBackground, $8700, $0100 ; $78CF
    ret                                           ; $78DD


jr_007_78de:
    cp $05                                        ; $78DE
    jr nz, jr_007_78f1                            ; $78E0

    farcopy Mem_CopyFromBank, Gfx_15_4B00_MainMenu_LoadBackground, $8700, $0100 ; $78E2
    ret                                           ; $78F0


jr_007_78f1:
    farcopy Mem_CopyFromBank, Gfx_15_4C00_MainMenu_LoadBackground, $8700, $0100 ; $78F1
    ret                                           ; $78FF



; ================================================================================================================
; MainMenu_StepIconAnimators
; Steps B icon animators of 6-byte entries at HL.
; -- cross-references, generated from the code --
; Called by: MainMenu_DrawLowerItem3, MainMenu_DrawLowerItem4, MainMenu_DrawLowerItem5, MainMenu_DrawLowerItem6,
;     MainMenu_DrawUpperItem0, MainMenu_DrawUpperItem1, MainMenu_DrawUpperItem2
; Takes the address of: wMenuAnimFrame
; ================================================================================================================
; C: B animators of 6-byte entries at HL
MainMenu_StepIconAnimators::
    ld de, wMenuAnimFrame                         ; $7900

    ; The frame must stay from the first to the last of this entry,
jr_007_7903:
    push bc                                       ; $7903
    push de                                       ; $7904
    ld a, [de]                                    ; $7905
    cp [hl]                                       ; $7906
    jr c, jr_007_790e                             ; $7907

    inc hl                                        ; $7909
    cp [hl]                                       ; $790A
    jr c, jr_007_7911                             ; $790B

    dec hl                                        ; $790D

    ; otherwise it goes back to the first.
jr_007_790e:
    ld a, [hl]                                    ; $790E
    ld [de], a                                    ; $790F
    inc hl                                        ; $7910

    ; Its Y and its X.
jr_007_7911:
    inc hl                                        ; $7911
    ld a, e                                       ; $7912
    add $05                                       ; $7913
    ld e, a                                       ; $7915
    jr nc, jr_007_7919                            ; $7916

    inc d                                         ; $7918

jr_007_7919:
    ld a, [hl+]                                   ; $7919
    ld [de], a                                    ; $791A
    ld a, e                                       ; $791B
    add $05                                       ; $791C
    ld e, a                                       ; $791E
    jr nc, jr_007_7922                            ; $791F

    inc d                                         ; $7921

    ; The entry's routine; it comes back to `MainMenu_StepIconAnimators_Next`.
jr_007_7922:
    ld a, [hl+]                                   ; $7922
    ld [de], a                                    ; $7923
    push hl                                       ; $7924
    ld bc, MainMenu_StepIconAnimators_Next        ; $7925
    push bc                                       ; $7928
    ld a, [hl+]                                   ; $7929
    ld h, [hl]                                    ; $792A
    ld l, a                                       ; $792B
    jp hl                                         ; $792C



; ================================================================================================================
; MainMenu_StepIconAnimators_Next
; The loop tail of `MainMenu_StepIconAnimators`.
; -- cross-references, generated from the code --
; Address taken by: MainMenu_StepIconAnimators
; ================================================================================================================
; C: loop tail. L3 pass: executed in BGB in 203 replay(s) of the organic corpus, modes 00
; (roms/jp_rev_a/experiments/l3_names/)
MainMenu_StepIconAnimators_Next::
    pop hl                                        ; $792D
    pop de                                        ; $792E
    pop bc                                        ; $792F
    inc hl                                        ; $7930
    inc hl                                        ; $7931
    inc de                                        ; $7932
    dec b                                         ; $7933
    jr nz, jr_007_7903                            ; $7934

    ret                                           ; $7936



; ================================================================================================================
; MainMenu_DrawUpperItem0
; Main menu, upper page: draws item 0 (SHOOT) and its animation.
; -- cross-references, generated from the code --
; Called by: Mode00_State01_Item0_Shoot
; Calls: MainMenu_StepIconAnimators, Oam_AddMeta_B02_5272, Vram_CopyFromBank
; Reads: wMenuAnimFrame, wMenuAnimTick
; Address taken by: Mode00_State01_Item0_Shoot
; ================================================================================================================
; C
MainMenu_DrawUpperItem0::
    ; The three animated pieces, and the still one.
    ld hl, MainMenu_UpperItem0_AnimTbl            ; $7937
    ld b, $03                                     ; $793A
    call MainMenu_StepIconAnimators               ; $793C
    ld bc, $5081                                  ; $793F
    ld a, $21                                     ; $7942
    call Oam_AddMeta_B02_5272                     ; $7944

    ; On the first tick of a frame, its tiles.
    ld a, [wMenuAnimTick]                         ; $7947
    cp $01                                        ; $794A
    ret nz                                        ; $794C

    ld a, [wMenuAnimFrame]                        ; $794D
    cp $39                                        ; $7950
    jr nz, jr_007_7963                            ; $7952

    farcopy Vram_CopyFromBank, Gfx_11_4F00_MainMenu_LoadBaseTiles, $8000, $0200 ; $7954
    ret                                           ; $7962


jr_007_7963:
    cp $3b                                        ; $7963
    jr nz, jr_007_7976                            ; $7965

    farcopy Vram_CopyFromBank, Gfx_11_5500_MainMenu_DrawUpperItem0, $8000, $0200 ; $7967
    ret                                           ; $7975


jr_007_7976:
    farcopy Vram_CopyFromBank, Gfx_11_5200_MainMenu_DrawUpperItem0, $8000, $0200 ; $7976
    ret                                           ; $7984



; ================================================================================================================
; MainMenu_UpperItem0_AnimTbl
; -- cross-references, generated from the code --
; Data: 18 bytes
; Shown on: mode $00 state $01 (Main menu - item0 shoot)
; Address taken by: MainMenu_DrawUpperItem0
; ================================================================================================================
; C
MainMenu_UpperItem0_AnimTbl::
    db $39, $3e, $29, $8d
    dw MainMenu_IconCallback0
    db $03, $08, $14, $64
    dw MainMenu_IconCallback1
    db $0d, $12, $5f, $7c
    dw MainMenu_IconCallback2


; ================================================================================================================
; MainMenu_DrawUpperItem1
; Main menu, upper page: draws item 1 (VIEW).
; -- cross-references, generated from the code --
; Called by: Mode00_State02_Item1_View
; Calls: MainMenu_StepIconAnimators, Oam_AddMeta_B02_5272, Vram_CopyFromBank
; Reads: wMenuAnimFrame, wMenuAnimTick
; Address taken by: Mode00_State02_Item1_View
; ================================================================================================================
; C
MainMenu_DrawUpperItem1::
    ; The three animated pieces, and the still one.
    ld hl, MainMenu_UpperItem1_AnimTbl            ; $7997
    ld b, $03                                     ; $799A
    call MainMenu_StepIconAnimators               ; $799C
    ld bc, $5081                                  ; $799F
    ld a, $21                                     ; $79A2
    call Oam_AddMeta_B02_5272                     ; $79A4

    ; On the first tick of a frame, its tiles.
    ld a, [wMenuAnimTick]                         ; $79A7
    cp $01                                        ; $79AA
    ret nz                                        ; $79AC

    ld a, [wMenuAnimFrame]                        ; $79AD
    cp $3e                                        ; $79B0
    jr nz, jr_007_79c3                            ; $79B2

    farcopy Vram_CopyFromBank, Gfx_11_5000_MainMenu_DrawUpperItem1, $8100, $0200 ; $79B4
    ret                                           ; $79C2


jr_007_79c3:
    cp $40                                        ; $79C3
    jr nz, jr_007_79d6                            ; $79C5

    farcopy Vram_CopyFromBank, Gfx_11_5600_MainMenu_DrawUpperItem1, $8100, $0200 ; $79C7
    ret                                           ; $79D5


jr_007_79d6:
    farcopy Vram_CopyFromBank, Gfx_11_5300_MainMenu_DrawUpperItem1, $8100, $0200 ; $79D6
    ret                                           ; $79E4



; ================================================================================================================
; MainMenu_UpperItem1_AnimTbl
; -- cross-references, generated from the code --
; Data: 18 bytes
; Shown on: mode $00 state $02 (Main menu - item1 view)
; Address taken by: MainMenu_DrawUpperItem1
; ================================================================================================================
; C
MainMenu_UpperItem1_AnimTbl::
    db $3e, $43, $29, $13
    dw MainMenu_IconCallback0
    db $08, $0d, $14, $3d
    dw MainMenu_IconCallback1
    db $12, $17, $5f, $24
    dw MainMenu_IconCallback2


; ================================================================================================================
; MainMenu_DrawUpperItem2
; Main menu, upper page: draws item 2 (PLAY), with its phase counter.
; -- cross-references, generated from the code --
; Called by: Mode00_State03_Item2_Arcade
; Calls: MainMenu_StepIconAnimators, Vram_CopyFromBank
; Reads: wMenuItem3Phase
; Writes: wMenuItem3Phase
; Address taken by: Mode00_State03_Item2_Arcade
; ================================================================================================================
; C: phase counter D A2F mod $28
MainMenu_DrawUpperItem2::
    ; A cycle of 40 frames.
    ld a, [wMenuItem3Phase]                       ; $79F7
    inc a                                         ; $79FA
    cp $28                                        ; $79FB
    jr c, jr_007_7a00                             ; $79FD

    xor a                                         ; $79FF

    ; The tiles change six times in the cycle.
jr_007_7a00:
    ld [wMenuItem3Phase], a                       ; $7A00
    and a                                         ; $7A03
    jr z, jr_007_7a2c                             ; $7A04

    cp $18                                        ; $7A06
    jr z, jr_007_7a1c                             ; $7A08

    cp $1c                                        ; $7A0A
    jr z, jr_007_7a2c                             ; $7A0C

    cp $20                                        ; $7A0E
    jr z, jr_007_7a1c                             ; $7A10

    cp $24                                        ; $7A12
    jr z, jr_007_7a2c                             ; $7A14

    cp $26                                        ; $7A16
    jr z, jr_007_7a1c                             ; $7A18

    jr jr_007_7a3a                                ; $7A1A

    ; One picture,
jr_007_7a1c:
    farcopy Vram_CopyFromBank, Gfx_15_4E00_MainMenu_LoadBaseTiles, $8300, $0200 ; $7A1C
    jr jr_007_7a3a                                ; $7A2A

    ; or the other.
jr_007_7a2c:
    farcopy Vram_CopyFromBank, Gfx_15_5000_MainMenu_DrawUpperItem2, $8300, $0200 ; $7A2C

    ; The three animated pieces.
jr_007_7a3a:
    ld hl, MainMenu_DrawUpperItem2_Gfx7A43        ; $7A3A
    ld b, $03                                     ; $7A3D
    call MainMenu_StepIconAnimators               ; $7A3F
    ret                                           ; $7A42



; ================================================================================================================
; MainMenu_DrawUpperItem2_Gfx7A43
; -- cross-references, generated from the code --
; Data: 18 bytes
; Shown on: mode $00 state $03 (Main menu - item2 arcade)
; Address taken by: MainMenu_DrawUpperItem2
; ================================================================================================================
; C: auto: 18 bytes, tile data; referenced by MainMenu_DrawUpperItem2. L3 pass: read in BGB in 14 replay(s) of the
; organic corpus, modes 00 (roms/jp_rev_a/experiments/l3_names/)
MainMenu_DrawUpperItem2_Gfx7A43::
    db $2d, $2f, $81, $50
    dw MainMenu_IconCallback0
    db $2f, $34, $5e, $2d
    dw MainMenu_IconCallback1
    db $34, $39, $5e, $73
    dw MainMenu_IconCallback2


; ================================================================================================================
; MainMenu_DrawLowerItem3
; Main menu, lower page: item 3 (DOODLE).
; -- cross-references, generated from the code --
; Called by: Mode00_State04_Item3_Doodle
; Calls: MainMenu_StepIconAnimators
; ================================================================================================================
; C
MainMenu_DrawLowerItem3::
    ld hl, MainMenu_LowerItem3_AnimTbl            ; $7A55
    ld b, $05                                     ; $7A58
    call MainMenu_StepIconAnimators               ; $7A5A
    ret                                           ; $7A5D



; ================================================================================================================
; MainMenu_LowerItem3_AnimTbl
; -- cross-references, generated from the code --
; Data: 30 bytes
; Shown on: mode $00 state $04 (Main menu - item3 doodle)
; Address taken by: MainMenu_DrawLowerItem3
; ================================================================================================================
; C
MainMenu_LowerItem3_AnimTbl::
    db $00, $05, $57, $20
    dw MainMenu_IconCallback0
    db $21, $24, $50, $60
    dw MainMenu_IconCallback1
    db $24, $27, $5e, $50
    dw MainMenu_IconCallback2
    db $2a, $2d, $38, $50
    dw MainMenu_IconCallback3
    db $43, $4c, $3c, $1c
    dw MainMenu_IconCallback4


; ================================================================================================================
; MainMenu_DrawLowerItem4
; Main menu, lower page: item 4 (LINK).
; -- cross-references, generated from the code --
; Called by: Mode00_State05_Item4_Link
; Calls: MainMenu_StepIconAnimators
; ================================================================================================================
; C
MainMenu_DrawLowerItem4::
    ld hl, MainMenu_LowerItem4_AnimTbl            ; $7A7C
    ld b, $05                                     ; $7A7F
    call MainMenu_StepIconAnimators               ; $7A81
    ret                                           ; $7A84



; ================================================================================================================
; MainMenu_LowerItem4_AnimTbl
; -- cross-references, generated from the code --
; Data: 30 bytes
; Shown on: mode $00 state $05 (Main menu - item4 link)
; Address taken by: MainMenu_DrawLowerItem4
; ================================================================================================================
; C
MainMenu_LowerItem4_AnimTbl::
    db $00, $05, $2f, $50
    dw MainMenu_IconCallback0
    db $21, $24, $50, $60
    dw MainMenu_IconCallback1
    db $24, $27, $5e, $50
    dw MainMenu_IconCallback2
    db $27, $2a, $50, $45
    dw MainMenu_IconCallback3
    db $43, $4c, $14, $4c
    dw MainMenu_IconCallback4


; ================================================================================================================
; MainMenu_DrawLowerItem5
; Main menu, lower page: item 5 (SPECIAL).
; -- cross-references, generated from the code --
; Called by: Mode00_State06_Item5_Special
; Calls: MainMenu_StepIconAnimators
; ================================================================================================================
; C
MainMenu_DrawLowerItem5::
    ld hl, MainMenu_LowerItem5_AnimTbl            ; $7AA3
    ld b, $05                                     ; $7AA6
    call MainMenu_StepIconAnimators               ; $7AA8
    ret                                           ; $7AAB



; ================================================================================================================
; MainMenu_LowerItem5_AnimTbl
; -- cross-references, generated from the code --
; Data: 30 bytes
; Shown on: mode $00 state $06 (Main menu - item5 special)
; Address taken by: MainMenu_DrawLowerItem5
; ================================================================================================================
; C
MainMenu_LowerItem5_AnimTbl::
    db $00, $05, $57, $80
    dw MainMenu_IconCallback0
    db $24, $27, $5e, $50
    dw MainMenu_IconCallback1
    db $27, $2a, $50, $45
    dw MainMenu_IconCallback2
    db $2a, $2d, $38, $50
    dw MainMenu_IconCallback3
    db $43, $4c, $3c, $7c
    dw MainMenu_IconCallback4


; ================================================================================================================
; MainMenu_DrawLowerItem6
; Main menu, lower page: item 6 (EDIT).
; -- cross-references, generated from the code --
; Called by: Mode00_State07_Item6_Edit
; Calls: MainMenu_StepIconAnimators
; ================================================================================================================
; C
MainMenu_DrawLowerItem6::
    ld hl, MainMenu_LowerItem6_AnimTbl            ; $7ACA
    ld b, $05                                     ; $7ACD
    call MainMenu_StepIconAnimators               ; $7ACF
    ret                                           ; $7AD2



; ================================================================================================================
; MainMenu_LowerItem6_AnimTbl
; -- cross-references, generated from the code --
; Data: 30 bytes
; Shown on: mode $00 state $07 (Main menu - item6 edit)
; Address taken by: MainMenu_DrawLowerItem6
; ================================================================================================================
; C
MainMenu_LowerItem6_AnimTbl::
    db $00, $05, $7f, $50
    dw MainMenu_IconCallback0
    db $21, $24, $50, $60
    dw MainMenu_IconCallback1
    db $27, $2a, $50, $45
    dw MainMenu_IconCallback2
    db $2a, $2d, $38, $50
    dw MainMenu_IconCallback3
    db $43, $4c, $64, $4c
    dw MainMenu_IconCallback4


; ================================================================================================================
; MainMenu_IconCallback0
; Icon animator callback 0.
; -- cross-references, generated from the code --
; Listed in: MainMenu_DrawUpperItem2_Gfx7A43, MainMenu_LowerItem3_AnimTbl, MainMenu_LowerItem4_AnimTbl,
;     MainMenu_LowerItem5_AnimTbl, MainMenu_LowerItem6_AnimTbl, MainMenu_UpperItem0_AnimTbl,
;     MainMenu_UpperItem1_AnimTbl
; ================================================================================================================
; C: animator callback (hand-decoded; README 2.0)
MainMenu_IconCallback0::
    ld de, $0000                                  ; $7AF1
    jr jr_007_7b08                                ; $7AF4


; ================================================================================================================
; MainMenu_IconCallback1
; Icon animator callback 1.
; -- cross-references, generated from the code --
; Listed in: MainMenu_DrawUpperItem2_Gfx7A43, MainMenu_LowerItem3_AnimTbl, MainMenu_LowerItem4_AnimTbl,
;     MainMenu_LowerItem5_AnimTbl, MainMenu_LowerItem6_AnimTbl, MainMenu_UpperItem0_AnimTbl,
;     MainMenu_UpperItem1_AnimTbl
; ================================================================================================================
; C
MainMenu_IconCallback1::
    ld de, $0001                                  ; $7AF6
    jr jr_007_7b08                                ; $7AF9


; ================================================================================================================
; MainMenu_IconCallback2
; Icon animator callback 2.
; -- cross-references, generated from the code --
; Listed in: MainMenu_DrawUpperItem2_Gfx7A43, MainMenu_LowerItem3_AnimTbl, MainMenu_LowerItem4_AnimTbl,
;     MainMenu_LowerItem5_AnimTbl, MainMenu_LowerItem6_AnimTbl, MainMenu_UpperItem0_AnimTbl,
;     MainMenu_UpperItem1_AnimTbl
; ================================================================================================================
; C
MainMenu_IconCallback2::
    ld de, $0002                                  ; $7AFB
    jr jr_007_7b08                                ; $7AFE


; ================================================================================================================
; MainMenu_IconCallback3
; Icon animator callback 3.
; -- cross-references, generated from the code --
; Listed in: MainMenu_LowerItem3_AnimTbl, MainMenu_LowerItem4_AnimTbl, MainMenu_LowerItem5_AnimTbl,
;     MainMenu_LowerItem6_AnimTbl
; ================================================================================================================
; C
MainMenu_IconCallback3::
    ld de, $0003                                  ; $7B00
    jr jr_007_7b08                                ; $7B03


; ================================================================================================================
; MainMenu_IconCallback4
; Icon animator callback 4; falls into the common body.
; -- cross-references, generated from the code --
; Calls: Oam_AddMeta_B02_5272
; Takes the address of: wMenuAnimFrame, wMenuAnimTick, wMenuAnimX, wMenuAnimY
; Listed in: MainMenu_LowerItem3_AnimTbl, MainMenu_LowerItem4_AnimTbl, MainMenu_LowerItem5_AnimTbl,
;     MainMenu_LowerItem6_AnimTbl
; ================================================================================================================
; C: falls into the common body at 7B08
MainMenu_IconCallback4::
    ld de, $0004                                  ; $7B05

jr_007_7b08:
    ld hl, wMenuAnimFrame                         ; $7B08
    add hl, de                                    ; $7B0B
    ld a, [hl]                                    ; $7B0C
    sla a                                         ; $7B0D
    ld c, a                                       ; $7B0F
    ld b, $00                                     ; $7B10

    ; The slot's frame (2 bytes: meta-sprite, ticks) drawn at its position.
    ld hl, MainMenu_IconFrameTbl                  ; $7B12
    add hl, bc                                    ; $7B15
    ld a, [hl+]                                   ; $7B16
    push hl                                       ; $7B17
    ld hl, wMenuAnimX                             ; $7B18
    add hl, de                                    ; $7B1B
    ld b, [hl]                                    ; $7B1C
    ld hl, wMenuAnimY                             ; $7B1D
    add hl, de                                    ; $7B20
    ld c, [hl]                                    ; $7B21
    call Oam_AddMeta_B02_5272                     ; $7B22

    ; Ticks run out: the next frame, or the loop target after $FF.
    ld hl, wMenuAnimTick                          ; $7B25
    add hl, de                                    ; $7B28
    ld a, [hl]                                    ; $7B29
    pop hl                                        ; $7B2A
    cp [hl]                                       ; $7B2B
    jr c, jr_007_7b3d                             ; $7B2C

    inc hl                                        ; $7B2E
    ld a, [hl+]                                   ; $7B2F
    cp $ff                                        ; $7B30
    ld a, [hl]                                    ; $7B32
    ld hl, wMenuAnimFrame                         ; $7B33
    add hl, de                                    ; $7B36
    jr z, jr_007_7b3b                             ; $7B37

    ld a, [hl]                                    ; $7B39
    inc a                                         ; $7B3A

jr_007_7b3b:
    ld [hl], a                                    ; $7B3B
    xor a                                         ; $7B3C

jr_007_7b3d:
    inc a                                         ; $7B3D
    ld hl, wMenuAnimTick                          ; $7B3E
    add hl, de                                    ; $7B41
    ld [hl], a                                    ; $7B42
    ret                                           ; $7B43



; ================================================================================================================
; MainMenu_IconFrameTbl
; -- cross-references, generated from the code --
; Data: 152 bytes
; Shown on: mode $00 state $04 (Main menu - item3 doodle), mode $00 state $05 (Main menu - item4 link), mode $00
;     state $06 (Main menu - item5 special), mode $00 state $07 (Main menu - item6 edit)
; Address taken by: MainMenu_IconCallback4
; ================================================================================================================
; C: 2-byte entries: sprite; duration; $FF = loop target in the next byte
MainMenu_IconFrameTbl::
    db $00, $04, $01, $04, $ff, $00, $02, $04, $03, $04, $04, $04, $05, $04, $ff, $03
    db $06, $04, $07, $04, $08, $04, $09, $04, $ff, $08, $0a, $04, $0b, $04, $0c, $04
    db $0d, $04, $ff, $0d, $0e, $04, $0f, $04, $10, $04, $11, $04, $ff, $12, $12, $04
    db $13, $03, $14, $03, $15, $03, $ff, $17, $16, $04, $17, $03, $18, $03, $19, $03
    db $ff, $1c, $12, $10, $13, $04, $ff, $21, $1a, $10, $1b, $04, $ff, $24, $18, $10
    db $19, $04, $ff, $27, $1c, $10, $1d, $04, $ff, $2a, $20, $03, $ff, $2d, $28, $04
    db $29, $04, $2a, $04, $2b, $04, $ff, $2f, $2c, $04, $2d, $04, $2e, $04, $2f, $04
    db $ff, $34, $22, $04, $23, $04, $24, $04, $23, $04, $ff, $39, $25, $04, $26, $04
    db $27, $04, $26, $04, $ff, $3e, $1e, $08, $1f, $08, $1e, $06, $1f, $06, $1e, $04
    db $1f, $03, $1e, $02, $1f, $02, $ff, $43


; ================================================================================================================
; MainMenu_SlideA_Begin
; Page slide A: 4 steps of 32 tiles to $9100 from a table of {source, bank} records, with the draw callback in HL.
; -- cross-references, generated from the code --
; Called by: MainMenu_TransitionToUpperPage, Mode00_State01_Item0_Shoot, Mode00_State02_Item1_View,
;     Mode00_State03_Item2_Arcade
; Calls: Oam_HideUnused
; Reads: hFrameCounter
; Writes: wMenuTransStamp
; ================================================================================================================
; C: page transition A, entry (BC = $0400): HL = draw callback (the caller loads MainMenu_DrawUpperItem0 or a
; sibling), DE = a table of 4 records {src lo, src hi, bank}. It hides the unused sprites, waits one VBlank, then runs
; 4 steps (B counts 4 down, C = step 0..3): each step stamps $FFC8 into $DA2E, ...
MainMenu_SlideA_Begin::
    ; The sprites of the page are hidden.
    push de                                       ; $7BDC
    push hl                                       ; $7BDD
    call Oam_HideUnused                           ; $7BDE
    rst Rst08_WaitVBlank                          ; $7BE1
    pop hl                                        ; $7BE2
    pop de                                        ; $7BE3
    ld bc, $0400                                  ; $7BE4

    ; For each step: the time, then the drawing routine; it comes back to the step.
jr_007_7be7:
    ldh a, [hFrameCounter]                        ; $7BE7
    ld [wMenuTransStamp], a                       ; $7BE9
    push hl                                       ; $7BEC
    push de                                       ; $7BED
    push bc                                       ; $7BEE
    ld bc, MainMenu_SlideA_Step                   ; $7BEF
    push bc                                       ; $7BF2
    jp hl                                         ; $7BF3



; ================================================================================================================
; MainMenu_SlideA_Step
; One step of page slide A: record C of the table, $200 bytes to $9100, then the wait.
; -- cross-references, generated from the code --
; Calls: MainMenu_SlideWait, Vram_CopyFromBank
; Address taken by: MainMenu_SlideA_Begin
; ================================================================================================================
; C: step of page transition A: record number C (3 x C added to the table) gives {src lo, hi, bank}; Vram_CopyFromBank
; copies 0x200 bytes (32 tiles) to $9100, then MainMenu_SlideWait paces the step to 4 frames; the callback is called
; every frame during the wait
MainMenu_SlideA_Step::
    ; The source of this step, 3 bytes per record.
    pop bc                                        ; $7BF4
    pop hl                                        ; $7BF5
    push hl                                       ; $7BF6
    push bc                                       ; $7BF7
    ld a, c                                       ; $7BF8
    sla a                                         ; $7BF9
    add c                                         ; $7BFB
    ld c, a                                       ; $7BFC
    ld b, $00                                     ; $7BFD
    add hl, bc                                    ; $7BFF
    ld c, [hl]                                    ; $7C00
    inc hl                                        ; $7C01
    ld b, [hl]                                    ; $7C02
    inc hl                                        ; $7C03
    ld a, [hl]                                    ; $7C04
    ld l, c                                       ; $7C05
    ld h, b                                       ; $7C06
    ld de, $9100                                  ; $7C07
    ld bc, $0200                                  ; $7C0A
    call Vram_CopyFromBank                        ; $7C0D

    ; The wait; the next step.
    call MainMenu_SlideWait                       ; $7C10
    pop bc                                        ; $7C13
    pop de                                        ; $7C14
    pop hl                                        ; $7C15
    inc c                                         ; $7C16
    dec b                                         ; $7C17
    jr nz, jr_007_7be7                            ; $7C18

    ; The drawing routine, a last time.
    jp hl                                         ; $7C1A



; ================================================================================================================
; MainMenu_SlideA_Tbl0
; -- cross-references, generated from the code --
; Data: 12 bytes
; Shown on: mode $00 state $01 (Main menu - item0 shoot)
; Address taken by: Mode00_State01_Item0_Shoot
; ================================================================================================================
; C: 4 x {lo,hi,bank} = 16:6B80, 6D80, 6F80, 7180 (frames 1-4 of the 10-frame camera ball head animation 16:6980-7D7F,
; forward sweep; the animation shown when Up / Down is pressed on the main camera menu); used by the callers 07:7297,
; 72B6, 72D8
MainMenu_SlideA_Tbl0::
    dwb Gfx_16_6B80_MainMenu_BallHeadAnim_F1
    dwb Gfx_16_6D80_MainMenu_BallHeadAnim_F2
    dwb Gfx_16_6F80_MainMenu_BallHeadAnim_F3
    dwb Gfx_16_7180_MainMenu_BallHeadAnim_F4


; ================================================================================================================
; MainMenu_SlideA_Tbl1
; -- cross-references, generated from the code --
; Data: 12 bytes
; Shown on: mode $00 state $02 (Main menu - item1 view), mode $00 state $03 (Main menu - item2 arcade), mode $00
;     state $04 (Main menu - item3 doodle), mode $00 state $05 (Main menu - item4 link), mode $00 state $06 (Main
;     menu - item5 special), mode $00 state $07 (Main menu - item6 edit)
; Address taken by: MainMenu_TransitionToUpperPage, Mode00_State02_Item1_View, Mode00_State03_Item2_Arcade
; ================================================================================================================
; C: 4 x {lo,hi,bank} = 16:6F80, 6D80, 6B80, 6980 (the same frames backwards, frame 0 last); used by the callers
; 07:7321, 73AD, 7782
MainMenu_SlideA_Tbl1::
    dwb Gfx_16_6F80_MainMenu_BallHeadAnim_F3
    dwb Gfx_16_6D80_MainMenu_BallHeadAnim_F2
    dwb Gfx_16_6B80_MainMenu_BallHeadAnim_F1
    dwb Gfx_16_6980_MainMenu_BallHeadAnim_F0


; ================================================================================================================
; MainMenu_SlideA_Tbl2
; -- cross-references, generated from the code --
; Data: 12 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: 4 x {lo,hi,bank} = 16:7580, 7780, 7980, 7B80 (frames 6-9 of the camera ball head animation, forward; the second
; set 16:7380-7B7F, which differs from frames 0-4 in the lower rows). NO caller: only Tbl0 and Tbl1 are ever loaded
; into DE ('ld de,Tbl' sites 07:7297-7782) and the step code never adds an ...
MainMenu_SlideA_Tbl2::
    dwb Gfx_16_7580_MainMenu_BallHeadAnim_F6_Unref
    dwb Gfx_16_7780_MainMenu_BallHeadAnim_F7_Unref
    dwb Gfx_16_7980_MainMenu_BallHeadAnim_F8_Unref
    dwb Gfx_16_7B80_MainMenu_BallHeadAnim_F9


; ================================================================================================================
; MainMenu_SlideA_Tbl3
; -- cross-references, generated from the code --
; Data: 12 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: 4 x {lo,hi,bank} = 16:7980, 7780, 7580, 7380 (frames 8, 7, 6, 5 of the camera ball head animation, backward). NO
; caller (see Tbl2); 16:7380 is read by no organic run and no code (I)
MainMenu_SlideA_Tbl3::
    dwb Gfx_16_7980_MainMenu_BallHeadAnim_F8_Unref
    dwb Gfx_16_7780_MainMenu_BallHeadAnim_F7_Unref
    dwb Gfx_16_7580_MainMenu_BallHeadAnim_F6_Unref
    dwb Gfx_16_7380_MainMenu_BallHeadAnim_F5_Unref


; ================================================================================================================
; MainMenu_SlideB_Begin
; Page slide B: the same loop, 80 tiles a step to $9200.
; -- cross-references, generated from the code --
; Called by: MainMenu_TransitionToLowerPage, MainMenu_TransitionToUpperPage
; Calls: Oam_HideUnused
; Reads: hFrameCounter
; Writes: wMenuTransStamp
; ================================================================================================================
; C: page transition B, entry: same loop as MainMenu_SlideA_Begin (4 steps, 3-byte records {lo,hi,bank} from DE, draw
; callback in HL); callers load Tbl0 (07:73F6), Tbl1 (07:776C), Tbl2 (07:7425) or Tbl3 (07:775C)
MainMenu_SlideB_Begin::
    ; The sprites of the page are hidden.
    push de                                       ; $7C4B
    push hl                                       ; $7C4C
    call Oam_HideUnused                           ; $7C4D
    rst Rst08_WaitVBlank                          ; $7C50
    pop hl                                        ; $7C51
    pop de                                        ; $7C52
    ld bc, $0400                                  ; $7C53

    ; For each step: the time, then the drawing routine; it comes back to the step.
jr_007_7c56:
    ldh a, [hFrameCounter]                        ; $7C56
    ld [wMenuTransStamp], a                       ; $7C58
    push hl                                       ; $7C5B
    push de                                       ; $7C5C
    push bc                                       ; $7C5D
    ld bc, MainMenu_SlideB_Step                   ; $7C5E
    push bc                                       ; $7C61
    jp hl                                         ; $7C62



; ================================================================================================================
; MainMenu_SlideB_Step
; One step of page slide B: $500 bytes to $9200, then the wait.
; -- cross-references, generated from the code --
; Calls: MainMenu_SlideWait, Vram_CopyFromBank
; Address taken by: MainMenu_SlideB_Begin
; ================================================================================================================
; C: step of page transition B: record C of the table, Vram_CopyFromBank copies 0x500 bytes (80 tiles) to $9200, then
; MainMenu_SlideWait
MainMenu_SlideB_Step::
    ; The source of this step, 3 bytes per record.
    pop bc                                        ; $7C63
    pop hl                                        ; $7C64
    push hl                                       ; $7C65
    push bc                                       ; $7C66
    ld a, c                                       ; $7C67
    sla a                                         ; $7C68
    add c                                         ; $7C6A
    ld c, a                                       ; $7C6B
    ld b, $00                                     ; $7C6C
    add hl, bc                                    ; $7C6E
    ld c, [hl]                                    ; $7C6F
    inc hl                                        ; $7C70
    ld b, [hl]                                    ; $7C71
    inc hl                                        ; $7C72
    ld a, [hl]                                    ; $7C73
    ld l, c                                       ; $7C74
    ld h, b                                       ; $7C75
    ld de, $9200                                  ; $7C76
    ld bc, $0500                                  ; $7C79
    call Vram_CopyFromBank                        ; $7C7C

    ; The wait; the next step.
    call MainMenu_SlideWait                       ; $7C7F
    pop bc                                        ; $7C82
    pop de                                        ; $7C83
    pop hl                                        ; $7C84
    inc c                                         ; $7C85
    dec b                                         ; $7C86
    jr nz, jr_007_7c56                            ; $7C87

    ; The drawing routine, a last time.
    jp hl                                         ; $7C89



; ================================================================================================================
; MainMenu_SlideB_Tbl0
; -- cross-references, generated from the code --
; Data: 12 bytes
; Shown on: mode $00 state $01 (Main menu - item0 shoot), mode $00 state $02 (Main menu - item1 view), mode $00
;     state $03 (Main menu - item2 arcade)
; Address taken by: MainMenu_TransitionToLowerPage
; ================================================================================================================
; C: 4 x {lo,hi,bank} = 16:5A80, 5F80, 6480, 11:4000 (0x500 bytes each, frames 1-4 of the 7-frame strip 16:5580-697F +
; 11:4000-4EFF, forward); used by the caller 07:73F6
MainMenu_SlideB_Tbl0::
    dwb Gfx_16_5A80_MainMenu_IconStripB_F1
    dwb Gfx_16_5F80_MainMenu_IconStripB_F2
    dwb Gfx_16_6480_MainMenu_IconStripB_F3
    dwb Gfx_11_4000_MainMenu_IconStripB_F4


; ================================================================================================================
; MainMenu_SlideB_Tbl1
; -- cross-references, generated from the code --
; Data: 12 bytes
; Shown on: mode $00 state $04 (Main menu - item3 doodle), mode $00 state $05 (Main menu - item4 link), mode $00
;     state $06 (Main menu - item5 special), mode $00 state $07 (Main menu - item6 edit)
; Address taken by: MainMenu_TransitionToUpperPage
; ================================================================================================================
; C: 4 x {lo,hi,bank} = 16:6480, 5F80, 5A80, 5580 (backward); used by the caller 07:776C
MainMenu_SlideB_Tbl1::
    dwb Gfx_16_6480_MainMenu_IconStripB_F3
    dwb Gfx_16_5F80_MainMenu_IconStripB_F2
    dwb Gfx_16_5A80_MainMenu_IconStripB_F1
    dwb Gfx_16_5580_MainMenu_IconStripB_F0


; ================================================================================================================
; MainMenu_SlideB_Tbl2
; -- cross-references, generated from the code --
; Data: 12 bytes
; Shown on: mode $00 state $01 (Main menu - item0 shoot), mode $00 state $02 (Main menu - item1 view), mode $00
;     state $03 (Main menu - item2 arcade)
; Address taken by: MainMenu_TransitionToLowerPage
; ================================================================================================================
; C: 4 x {lo,hi,bank} = 11:4500, 4500, 4A00, 4A00 (each frame twice); used by the caller 07:7425
MainMenu_SlideB_Tbl2::
    dwb Gfx_11_4500_MainMenu_IconStripB_F5
    dwb Gfx_11_4500_MainMenu_IconStripB_F5
    dwb Gfx_11_4A00_MainMenu_IconStripB_F6
    dwb Gfx_11_4A00_MainMenu_IconStripB_F6


; ================================================================================================================
; MainMenu_SlideB_Tbl3
; -- cross-references, generated from the code --
; Data: 12 bytes
; Shown on: mode $00 state $04 (Main menu - item3 doodle), mode $00 state $05 (Main menu - item4 link), mode $00
;     state $06 (Main menu - item5 special), mode $00 state $07 (Main menu - item6 edit)
; Address taken by: MainMenu_TransitionToUpperPage
; ================================================================================================================
; C: 4 x {lo,hi,bank} = 11:4500, 4500, 4000, 4000 (each frame twice, backward); used by the caller 07:775C
MainMenu_SlideB_Tbl3::
    dwb Gfx_11_4500_MainMenu_IconStripB_F5
    dwb Gfx_11_4500_MainMenu_IconStripB_F5
    dwb Gfx_11_4000_MainMenu_IconStripB_F4
    dwb Gfx_11_4000_MainMenu_IconStripB_F4


; ================================================================================================================
; MainMenu_SlideC_Begin
; Page slide C: the same loop for the map strip.
; -- cross-references, generated from the code --
; Called by: MainMenu_TransitionToLowerPage, MainMenu_TransitionToUpperPage
; Calls: Oam_HideUnused
; Reads: hFrameCounter
; Writes: wMenuTransStamp
; ================================================================================================================
; C: page transition C, entry: same loop (4 steps, records {lo,hi,bank}); callers load Tbl0 (07:742E) or Tbl1
; (07:7753)
MainMenu_SlideC_Begin::
    ; The sprites of the page are hidden.
    push de                                       ; $7CBA
    push hl                                       ; $7CBB
    call Oam_HideUnused                           ; $7CBC
    rst Rst08_WaitVBlank                          ; $7CBF
    pop hl                                        ; $7CC0
    pop de                                        ; $7CC1
    ld bc, $0400                                  ; $7CC2

    ; For each step: the time, then the drawing routine; it comes back to the step.
jr_007_7cc5:
    ldh a, [hFrameCounter]                        ; $7CC5
    ld [wMenuTransStamp], a                       ; $7CC7
    push hl                                       ; $7CCA
    push de                                       ; $7CCB
    push bc                                       ; $7CCC
    ld bc, MainMenu_SlideC_Step                   ; $7CCD
    push bc                                       ; $7CD0
    jp hl                                         ; $7CD1



; ================================================================================================================
; MainMenu_SlideC_Step
; One step of page slide C: $1C0 bytes (14 map rows) to $9860, then the wait.
; -- cross-references, generated from the code --
; Calls: MainMenu_SlideWait, Vram_CopyFromBank
; Address taken by: MainMenu_SlideC_Begin
; ================================================================================================================
; C: step of page transition C: record C, Vram_CopyFromBank copies 0x1C0 bytes (14 map rows of 32) to $9860 = the
; background map strip from row 3, then MainMenu_SlideWait
MainMenu_SlideC_Step::
    ; The source of this step, 3 bytes per record.
    pop bc                                        ; $7CD2
    pop hl                                        ; $7CD3
    push hl                                       ; $7CD4
    push bc                                       ; $7CD5
    ld a, c                                       ; $7CD6
    sla a                                         ; $7CD7
    add c                                         ; $7CD9
    ld c, a                                       ; $7CDA
    ld b, $00                                     ; $7CDB
    add hl, bc                                    ; $7CDD
    ld c, [hl]                                    ; $7CDE
    inc hl                                        ; $7CDF
    ld b, [hl]                                    ; $7CE0
    inc hl                                        ; $7CE1
    ld a, [hl]                                    ; $7CE2
    ld l, c                                       ; $7CE3
    ld h, b                                       ; $7CE4
    ld de, $9860                                  ; $7CE5
    ld bc, $01c0                                  ; $7CE8
    call Vram_CopyFromBank                        ; $7CEB

    ; The wait; the next step.
    call MainMenu_SlideWait                       ; $7CEE
    pop bc                                        ; $7CF1
    pop de                                        ; $7CF2
    pop hl                                        ; $7CF3
    inc c                                         ; $7CF4
    dec b                                         ; $7CF5
    jr nz, jr_007_7cc5                            ; $7CF6

    ; The drawing routine, a last time.
    jp hl                                         ; $7CF8



; ================================================================================================================
; MainMenu_SlideC_Tbl0
; -- cross-references, generated from the code --
; Data: 12 bytes
; Shown on: mode $00 state $01 (Main menu - item0 shoot), mode $00 state $02 (Main menu - item1 view), mode $00
;     state $03 (Main menu - item2 arcade)
; Address taken by: MainMenu_TransitionToLowerPage
; ================================================================================================================
; C: 4 x {lo,hi,bank} = 27:54B0, 5830, 5670, 5F30 (map strips of 0x1C0 bytes to $9860); used by the caller 07:742E
MainMenu_SlideC_Tbl0::
    dwb Src_27_54B0_Tbl7CF9_0
    dwb Src_27_5830_Tbl7CF9_1
    dwb Src_27_5670_Tbl7CF9_2
    dwb Map_27_5F30_MainMenu_LoadBackground


; ================================================================================================================
; MainMenu_SlideC_Tbl1
; -- cross-references, generated from the code --
; Data: 12 bytes
; Shown on: mode $00 state $04 (Main menu - item3 doodle), mode $00 state $05 (Main menu - item4 link), mode $00
;     state $06 (Main menu - item5 special), mode $00 state $07 (Main menu - item6 edit)
; Address taken by: MainMenu_TransitionToUpperPage
; ================================================================================================================
; C: 4 x {lo,hi,bank} = 27:5670, 5830, 54B0, 26:5A60 (map strips of 0x1C0 bytes to $9860, backward); used by the
; caller 07:7753
MainMenu_SlideC_Tbl1::
    dwb Src_27_5670_Tbl7CF9_2
    dwb Src_27_5830_Tbl7CF9_1
    dwb Src_27_54B0_Tbl7CF9_0
    dwb Src_26_5A60_Tbl7CF9_7


; ================================================================================================================
; MainMenu_SlideWait
; The shared wait of the slides: one step takes 4 frames from its start stamp.
; -- cross-references, generated from the code --
; Called by: MainMenu_SlideA_Step, MainMenu_SlideB_Step, MainMenu_SlideC_Step
; Calls: Oam_HideUnused
; Reads: wMenuTransStamp
; Takes the address of: hFrameCounter
; ================================================================================================================
; C: shared wait of the three transitions: waits ($DA2E - $FFC8 + 4) VBlanks, i.e. one step takes 4 frames counted
; from the stamp taken at the start of the step; the caller's draw callback (found on the stack) is called once per
; frame through MainMenu_SlideWaitLoop
MainMenu_SlideWait::
    ; The frames left out of 4.
    call Oam_HideUnused                           ; $7D11
    ld a, [wMenuTransStamp]                       ; $7D14
    ld hl, hFrameCounter                          ; $7D17
    sub [hl]                                      ; $7D1A
    add $04                                       ; $7D1B

    ; On each of them the drawing routine runs too.
jr_007_7d1d:
    push af                                       ; $7D1D
    ld hl, sp+$08                                 ; $7D1E
    ld a, [hl+]                                   ; $7D20
    ld h, [hl]                                    ; $7D21
    ld l, a                                       ; $7D22
    ld bc, MainMenu_SlideWaitLoop                 ; $7D23
    push bc                                       ; $7D26
    jp hl                                         ; $7D27



; ================================================================================================================
; MainMenu_SlideWaitLoop
; One frame of the wait: hides the unused sprites, waits for VBlank, counts down.
; -- cross-references, generated from the code --
; Calls: Oam_HideUnused
; Address taken by: MainMenu_SlideWait
; ================================================================================================================
; C: one frame of the wait: hides the unused sprites, waits for VBlank, decrements the count and loops back into
; MainMenu_SlideWait (ret when 0)
MainMenu_SlideWaitLoop::
    call Oam_HideUnused                           ; $7D28
    rst Rst08_WaitVBlank                          ; $7D2B
    pop af                                        ; $7D2C
    dec a                                         ; $7D2D
    jr nz, jr_007_7d1d                            ; $7D2E

    ret                                           ; $7D30


    ; padding
    ds $2cf, $00
