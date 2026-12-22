; Game Boy Camera (USA, Europe), bank $00. Written by tools/make_source.py from roms/us_eu/gbcam_us.sym and the tables of
; roms/us_eu/disasm/ (mgbdis + tools/sym_fix.py). The comment of a label is its tag (C / I / ?) and note; `; $XXXX` is the ROM address.


SECTION "ROM Bank $000", ROM0[$0]


; ================================================================================================================
; RST_00
; -- cross-references, generated from the code --
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
RST_00::
    di                                            ; $0000
    jp Boot                                       ; $0001



; ================================================================================================================
; Unused_Rst00_Tail
; -- cross-references, generated from the code --
; Data: 4 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: 4 zero bytes after the jp Boot of RST $00, before RST $08: never executed nor read; evidence I: the name says it
; is unused / never loaded; non-use cannot be proven, so the tag stays I
Unused_Rst00_Tail::
    db $00
    db $00
    db $00
    db $00


; ================================================================================================================
; Rst08_WaitVBlank
; rst $08: waits one frame: returns at once when the LCD is off, else clears the VBlank tick and halts until the
; VBlank handler sets it.
; -- cross-references, generated from the code --
; Takes the address of: hVblankTick
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: returns if LCD off; clears vblank_tick then halts until the VBlank handler bumps it (one frame)
Rst08_WaitVBlank::
    ldh a, [rLCDC]                                ; $0008
    bit 7, a                                      ; $000A  LCDC bit 7: the LCD is on
    ret z                                         ; $000C  LCD off: no VBlank will come, return at once

    ; Falls into rst $10 with HL = the VBlank tick: wait for the VBlank handler to set it.
    ld hl, hVblankTick                            ; $000D


; ================================================================================================================
; Rst10_WaitFlagSet
; rst $10: clears the flag byte at HL and halts until an interrupt sets it.
; -- cross-references, generated from the code --
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: HL = flag byte: clears it and halts until non-zero
Rst10_WaitFlagSet::
    xor a                                         ; $0010
    ld [hl], a                                    ; $0011

    ; Halt until an interrupt, then test the flag; any interrupt wakes the CPU, so loop until this one has set it.
jr_000_0012:
    halt                                          ; $0012
    ld a, [hl]                                    ; $0013
    and a                                         ; $0014
    jr z, jr_000_0012                             ; $0015

    ret                                           ; $0017



; ================================================================================================================
; Rst18_JumpTable
; rst $18: jumps to entry A of the word table that follows the `rst` instruction (the return address is the
; table).
; -- cross-references, generated from the code --
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: A = index; inline word table follows the rst; pops return address as table base
Rst18_JumpTable::
    sla a                                         ; $0018  word index (index < 128)
    pop hl                                        ; $001A  HL = the return address = the table after the rst
    push de                                       ; $001B
    ld e, a                                       ; $001C
    ld d, $00                                     ; $001D
    add hl, de                                    ; $001F


; ================================================================================================================
; Rst18_JumpTable_Fetch
; The shared tail of the jump tables: loads the word at HL and jumps to it.
; -- cross-references, generated from the code --
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: load word at HL and jp (shared tail)
Rst18_JumpTable_Fetch::
    ; Read the word and jump to it; DE is preserved.
    ld e, [hl]                                    ; $0020
    inc hl                                        ; $0021
    ld d, [hl]                                    ; $0022
    ld l, e                                       ; $0023
    ld h, d                                       ; $0024
    pop de                                        ; $0025
    jp hl                                         ; $0026


    ; padding
    ds $1, $00


; ================================================================================================================
; RST_28
; -- cross-references, generated from the code --
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
RST_28::
    nop                                           ; $0028
    nop                                           ; $0029
    nop                                           ; $002A
    nop                                           ; $002B
    nop                                           ; $002C
    nop                                           ; $002D
    nop                                           ; $002E
    nop                                           ; $002F


; ================================================================================================================
; RST_30
; -- cross-references, generated from the code --
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
RST_30::
    nop                                           ; $0030
    nop                                           ; $0031
    nop                                           ; $0032
    nop                                           ; $0033
    nop                                           ; $0034
    nop                                           ; $0035
    nop                                           ; $0036
    nop                                           ; $0037


; ================================================================================================================
; RST_38
; -- cross-references, generated from the code --
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
RST_38::
    nop                                           ; $0038
    nop                                           ; $0039
    nop                                           ; $003A
    nop                                           ; $003B
    nop                                           ; $003C
    nop                                           ; $003D
    nop                                           ; $003E
    nop                                           ; $003F


; ================================================================================================================
; Vec_VBlank
; The VBlank interrupt vector ($0040): jumps to `Irq_VBlank`.
; -- cross-references, generated from the code --
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: jp 02A3
Vec_VBlank::
    jp Irq_VBlank                                 ; $0040


    db $00
    db $00
    db $00
    db $00
    db $00


; ================================================================================================================
; Vec_Stat
; The STAT interrupt vector ($0048): jumps to `Irq_Stat`.
; -- cross-references, generated from the code --
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: jp 033B
Vec_Stat::
    jp Irq_Stat                                   ; $0048


    db $00
    db $00
    db $00
    db $00
    db $00


; ================================================================================================================
; Vec_Timer
; The timer interrupt vector ($0050): jumps to `Link_TimerIrq`.
; -- cross-references, generated from the code --
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: jp 2E52
Vec_Timer::
    jp Link_TimerIrq                              ; $0050


    db $00
    db $00
    db $00
    db $00
    db $00


; ================================================================================================================
; Vec_Serial
; The serial interrupt vector ($0058): jumps to `Irq_Serial`.
; -- cross-references, generated from the code --
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: jp 0368
Vec_Serial::
    jp Irq_Serial                                 ; $0058


    db $00
    db $00
    db $00
    db $00
    db $00


; ================================================================================================================
; Vec_Joypad
; The joypad interrupt vector ($0060): jumps to `Irq_Joypad`.
; -- cross-references, generated from the code --
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: jp 0389
Vec_Joypad::
    jp Irq_Joypad                                 ; $0060


    ; padding
    ds $9d, $00


; ================================================================================================================
; Boot
; -- cross-references, generated from the code --
; Jumped to from: RST_00
; ================================================================================================================
Boot::
    nop                                           ; $0100
    jp Boot_ColdStart                             ; $0101



; ================================================================================================================
; HeaderLogo
; -- cross-references, generated from the code --
; Data: 48 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: cartridge header: the Nintendo logo ($30 B) checked by the boot ROM
HeaderLogo::
    db $ce, $ed, $66, $66, $cc, $0d, $00, $0b, $03, $73, $00, $83, $00, $0c, $00, $0d
    db $00, $08, $11, $1f, $88, $89, $00, $0e, $dc, $cc, $6e, $e6, $dd, $dd, $d9, $99
    db $bb, $bb, $67, $63, $6e, $0e, $ec, $cc, $dd, $dc, $99, $9f, $bb, $b9, $33, $3e


; ================================================================================================================
; HeaderTitle
; -- cross-references, generated from the code --
; Data: 16 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: cartridge header: title and the header fields up to $014F (licensee, SGB flag, type $FC, ROM / RAM size,
; checksums)
HeaderTitle::
    db $47
    db $41
    db $4d
    db $45
    db $42
    db $4f
    db $59
    db $43
    db $41
    db $4d
    db $45
    db $52
    db $41
    db $00
    db $00
    db $00


; ================================================================================================================
; HeaderNewLicenseeCode
; -- cross-references, generated from the code --
; Data: 2 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
HeaderNewLicenseeCode::
    db $30, $31


; ================================================================================================================
; HeaderSGBFlag
; -- cross-references, generated from the code --
; Data: 1 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
HeaderSGBFlag::
    db $03


; ================================================================================================================
; HeaderCartridgeType
; -- cross-references, generated from the code --
; Data: 1 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
HeaderCartridgeType::
    db $fc


; ================================================================================================================
; HeaderROMSize
; -- cross-references, generated from the code --
; Data: 1 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
HeaderROMSize::
    db $05


; ================================================================================================================
; HeaderRAMSize
; -- cross-references, generated from the code --
; Data: 1 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
HeaderRAMSize::
    db $04


; ================================================================================================================
; HeaderDestinationCode
; -- cross-references, generated from the code --
; Data: 1 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
HeaderDestinationCode::
    db $01


; ================================================================================================================
; HeaderOldLicenseeCode
; -- cross-references, generated from the code --
; Data: 1 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
HeaderOldLicenseeCode::
    db $33


; ================================================================================================================
; HeaderMaskROMVersion
; -- cross-references, generated from the code --
; Data: 1 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
HeaderMaskROMVersion::
    db $00


; ================================================================================================================
; HeaderComplementCheck
; -- cross-references, generated from the code --
; Data: 1 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
HeaderComplementCheck::
    db $9d


; ================================================================================================================
; HeaderGlobalChecksum
; -- cross-references, generated from the code --
; Data: 2 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
HeaderGlobalChecksum::
    db $ba, $f9


; ================================================================================================================
; Boot_ColdStart
; The power-on start (from `Boot`): blanks the screen, clears WRAM and HRAM, sets the mappers, installs the OAM
; DMA routine, clears the maps and the queues, starts the sound engine, probes the Super Game Boy, seeds the
; random generator, runs the Start + Select erase prompt (`Boot_EraseAllPrompt_Far`, `hFarcallAArg` = 0: prompt
; allowed) and jumps to `Main_Entry`.
; -- cross-references, generated from the code --
; Jumped to from: Boot
; Calls: Boot_EraseAllPrompt_Far, Delay_Frames_Busy, Far_Jump, Lcd_Off, Mem_Zero, Oam_ClearShadow,
;     OamDma_InstallRoutine, Rng_Init (+ 5 more)
; Writes: hCopyReqFlag, hFarcallAArg, hFillReqFlag, hRomBankShadow, hSerialHandlerIndex, hSgbMaskActive,
;     hSgbPresent, hStatHandlerIndex (+ 6 more)
; Takes the address of: hBootSp, hLcdcShadow, hOamDmaRoutine, wStackTop
; ================================================================================================================
; C
Boot_ColdStart::
    ; SP in HRAM while WRAM is cleared; interrupts off.
    ld sp, hBootSp                                ; $0150
    di                                            ; $0153
    xor a                                         ; $0154
    ldh [rIF], a                                  ; $0155

    ; LCD on if it was off, 2 frames, wait for VBlank (LY >= $91), then LCDC = on with BG and sprites off and all
    ; palettes 0, 2 more frames, then the LCD off.
    ldh a, [rLCDC]                                ; $0157
    bit 7, a                                      ; $0159
    jr nz, jr_000_0161                            ; $015B

    set 7, a                                      ; $015D
    ldh [rLCDC], a                                ; $015F

jr_000_0161:
    ld bc, $0002                                  ; $0161
    call Delay_Frames_Busy                        ; $0164

jr_000_0167:
    ldh a, [rLY]                                  ; $0167
    cp $91                                        ; $0169
    jr c, jr_000_0167                             ; $016B

    ld a, LCDCF_ON                                ; $016D
    ldh [rLCDC], a                                ; $016F
    xor a                                         ; $0171
    ldh [rBGP], a                                 ; $0172
    ldh [rOBP0], a                                ; $0174
    ldh [rOBP1], a                                ; $0176
    ld bc, $0002                                  ; $0178
    call Delay_Frames_Busy                        ; $017B
    call Lcd_Off                                  ; $017E

    ; Clear $C000-$DFFE ($1FFF bytes: $DFFF, the top of the stack, is left), RAM off, ROM bank 1, RAM bank 0.
    ld hl, _RAM                                   ; $0181
    ld bc, $1fff                                  ; $0184
    call Mem_Zero                                 ; $0187
    ld a, $00                                     ; $018A
    ld [rRAMG], a                                 ; $018C
    ld a, $01                                     ; $018F
    ld [rROMB0], a                                ; $0191
    ld a, $00                                     ; $0194
    ld [rRAMB], a                                 ; $0196
    ld a, $01                                     ; $0199
    ldh [hRomBankShadow], a                       ; $019B

    ; Stack at `wStackTop`; clear HRAM $FF80-$FFFD and copy the OAM DMA routine there.
    ld sp, wStackTop                              ; $019D
    ld hl, hOamDmaRoutine                         ; $01A0
    ld bc, $007e                                  ; $01A3
    call Mem_Zero                                 ; $01A6
    call OamDma_InstallRoutine                    ; $01A9
    call Oam_ClearShadow                          ; $01AC
    call Vram_ClearBgMap0                         ; $01AF
    call Vram_ClearBgMap1                         ; $01B2

    ; Empty VRAM queue, STAT and serial handlers 0 (none), no copy/fill request, no printer poll, soft reset off, no
    ; SGB mask.
    xor a                                         ; $01B5
    ld [wVqWriteIdx], a                           ; $01B6
    ld [wVqReadIdx], a                            ; $01B9
    ld [wUnusedD522], a                           ; $01BC
    ldh [hStatHandlerIndex], a                    ; $01BF
    ldh [hSerialHandlerIndex], a                  ; $01C1
    ldh [hCopyReqFlag], a                         ; $01C3
    ldh [hFillReqFlag], a                         ; $01C5
    ld [wPrnPollEnable], a                        ; $01C7
    ld [wSoftResetEnable], a                      ; $01CA
    ldh [hSgbMaskActive], a                       ; $01CD

    ; The 10 register shadows from `hLcdcShadow`: all 0 (LCD off), but WY = $8F and WX = $A6, the window off screen.
    ld hl, hLcdcShadow                            ; $01CF
    xor a                                         ; $01D2
    ld [hl+], a                                   ; $01D3
    ld [hl+], a                                   ; $01D4
    ld [hl+], a                                   ; $01D5
    ld [hl+], a                                   ; $01D6
    ld [hl+], a                                   ; $01D7
    ld [hl+], a                                   ; $01D8
    ld [hl+], a                                   ; $01D9
    ld [hl+], a                                   ; $01DA
    ld a, $8f                                     ; $01DB
    ld [hl+], a                                   ; $01DD
    ld a, $a6                                     ; $01DE
    ld [hl+], a                                   ; $01E0
    call Snd_Init_Tramp                           ; $01E1

    ; SGB present: bit 7 of `Sgb_Probe`'s result into `hSgbPresent`, then the SGB start-up packets.
    call Sgb_Probe                                ; $01E4
    rl a                                          ; $01E7
    and $01                                       ; $01E9
    ldh [hSgbPresent], a                          ; $01EB
    call Sgb_SendInitSequence                     ; $01ED

    ; VBlank interrupt on; random generator with modulus 255.
    ld a, IEF_VBLANK                              ; $01F0
    ldh [rIE], a                                  ; $01F2
    ei                                            ; $01F4
    ld a, $ff                                     ; $01F5
    ld [wRngModulus], a                           ; $01F7
    call Rng_Init                                 ; $01FA

    ; Erase prompt (allowed: A = 0), then `Main_Entry` in bank 0's caller convention (`Far_Jump`, A = bank).
    xor a                                         ; $01FD
    ldh [hFarcallAArg], a                         ; $01FE
    farcall Boot_EraseAllPrompt_Far               ; $0200
    ld a, $00                                     ; $0208
    ld hl, Main_Entry                             ; $020A
    call Far_Jump                                 ; $020D


; ================================================================================================================
; Boot_SoftReset
; The soft reset (A + B + Start + Select, when `wSoftResetEnable` is set; reached from `Irq_VBlank`): the cold
; start without the screen and HRAM steps and without the SGB probe (`hSgbPresent` is kept); clears all of WRAM,
; and passes `hFarcallAArg` = 1 so the erase prompt is skipped.
; -- cross-references, generated from the code --
; Calls: Boot_EraseAllPrompt_Far, Delay_Frames_Busy, Far_Jump, Lcd_Off, Mem_Zero, Oam_ClearShadow,
;     OamDma_InstallRoutine, Rng_Init (+ 3 more)
; Writes: hBgpShadow, hCopyReqFlag, hFarcallAArg, hFillReqFlag, hObp0Shadow, hObp1Shadow, hRomBankShadow,
;     hSerialHandlerIndex (+ 7 more)
; Takes the address of: hBootSp, hLcdcShadow, wStackTop
; Address taken by: Irq_VBlank
; ================================================================================================================
; C: A+B+Start+Select reset path
Boot_SoftReset::
    ; Palette shadows to white and 2 frames for VBlank to show it, then interrupts off and the LCD off.
    ld sp, hBootSp                                ; $0210
    xor a                                         ; $0213
    ldh [hBgpShadow], a                           ; $0214
    ldh [hObp0Shadow], a                          ; $0216
    ldh [hObp1Shadow], a                          ; $0218
    ld bc, $0002                                  ; $021A
    call Delay_Frames_Busy                        ; $021D
    di                                            ; $0220
    xor a                                         ; $0221
    ldh [rIF], a                                  ; $0222
    ld sp, hBootSp                                ; $0224
    call Lcd_Off                                  ; $0227
    ld a, $00                                     ; $022A
    ld [rRAMG], a                                 ; $022C
    ld a, $01                                     ; $022F
    ld [rROMB0], a                                ; $0231
    ld a, $00                                     ; $0234
    ld [rRAMB], a                                 ; $0236
    ld a, $01                                     ; $0239
    ldh [hRomBankShadow], a                       ; $023B

    ; Clear all of $C000-$DFFF (the stack is in HRAM here).
    ld hl, _RAM                                   ; $023D
    ld bc, $2000                                  ; $0240
    call Mem_Zero                                 ; $0243
    ld sp, wStackTop                              ; $0246
    call OamDma_InstallRoutine                    ; $0249
    call Oam_ClearShadow                          ; $024C
    call Vram_ClearBgMap0                         ; $024F
    call Vram_ClearBgMap1                         ; $0252
    xor a                                         ; $0255
    ld [wVqWriteIdx], a                           ; $0256
    ld [wVqReadIdx], a                            ; $0259
    ld [wUnusedD522], a                           ; $025C
    ldh [hStatHandlerIndex], a                    ; $025F
    ldh [hSerialHandlerIndex], a                  ; $0261
    ldh [hCopyReqFlag], a                         ; $0263
    ldh [hFillReqFlag], a                         ; $0265
    ld [wPrnPollEnable], a                        ; $0267
    ld [wSoftResetEnable], a                      ; $026A
    ld hl, hLcdcShadow                            ; $026D
    xor a                                         ; $0270
    ld [hl+], a                                   ; $0271
    ld [hl+], a                                   ; $0272
    ld [hl+], a                                   ; $0273
    ld [hl+], a                                   ; $0274
    ld [hl+], a                                   ; $0275
    ld [hl+], a                                   ; $0276
    ld [hl+], a                                   ; $0277
    ld [hl+], a                                   ; $0278
    ld a, $8f                                     ; $0279
    ld [hl+], a                                   ; $027B
    ld a, $a6                                     ; $027C
    ld [hl+], a                                   ; $027E
    call Snd_Init_Tramp                           ; $027F
    ld a, IEF_VBLANK                              ; $0282
    ldh [rIE], a                                  ; $0284
    ei                                            ; $0286
    ld a, $ff                                     ; $0287
    ld [wRngModulus], a                           ; $0289
    call Rng_Init                                 ; $028C

    ; No erase prompt on a soft reset (A = 1).
    ld a, $01                                     ; $028F
    ldh [hFarcallAArg], a                         ; $0291
    farcall Boot_EraseAllPrompt_Far               ; $0293
    ld a, $00                                     ; $029B
    ld hl, Main_Entry                             ; $029D
    call Far_Jump                                 ; $02A0


; ================================================================================================================
; Irq_VBlank
; The VBlank interrupt: OAM DMA, the VRAM queue, the copy and fill requests, the LCD shadows to the registers, the
; joypad, the soft-reset test, the frame counters, the sound tick and the printer poll.
; -- cross-references, generated from the code --
; Jumped to from: Vec_VBlank
; Calls: Irq_VBlank_CopyRequest, Irq_VBlank_FillRequest, Joy_Read, Prn_VBlankPoll, Snd_Tick_Tramp, Vq_Process
; Reads: hKeysHeld, hKeysNew, hLycShadowSplit1, hScxBand1, hScxBand2, hScyBand1, hScyBand2, hSplit2Line (+ 2 more)
; Writes: hScxBand1Latch, hScxBand2Latch, hScyBand1Latch, hScyBand2Latch, hSplit1Latch, hSplit2Latch
; Takes the address of: hFrameCounter, hLcdcShadow, hVblankCounter, hVblankTick
; ================================================================================================================
; C: OAM DMA; VRAM queue; copy/fill requests; LCD shadows; joypad; soft-reset test; frame counters; sound tick
Irq_VBlank::
    push af                                       ; $02A3
    push bc                                       ; $02A4
    push de                                       ; $02A5
    push hl                                       ; $02A6

    ; OAM DMA from the HRAM routine (the sprites of the shadow), then interrupts back on: the rest may be interrupted
    ; by the STAT splits and the serial byte.
    call $ff80                                    ; $02A7
    ei                                            ; $02AA

    ; The VRAM work posted by the game: the queued blocks, the word-copy request, the zero-fill request.
    call Vq_Process                               ; $02AB
    call Irq_VBlank_CopyRequest                   ; $02AE
    call Irq_VBlank_FillRequest                   ; $02B1

    ; The LCD shadows to the registers, in the order of $FF40-$FF4B: LCDC, STAT, SCY, SCX, (LY skipped) LYC, (DMA
    ; skipped) BGP, OBP0, OBP1, WY, WX.
    ld hl, hLcdcShadow                            ; $02B4
    ld c, $40                                     ; $02B7
    ld a, [hl+]                                   ; $02B9
    ldh [c], a                                    ; $02BA
    inc c                                         ; $02BB
    ld a, [hl+]                                   ; $02BC
    ldh [c], a                                    ; $02BD
    inc c                                         ; $02BE
    ld a, [hl+]                                   ; $02BF
    ldh [c], a                                    ; $02C0
    inc c                                         ; $02C1
    ld a, [hl+]                                   ; $02C2
    ldh [c], a                                    ; $02C3
    inc c                                         ; $02C4
    inc c                                         ; $02C5
    ld a, [hl+]                                   ; $02C6
    ldh [c], a                                    ; $02C7
    inc c                                         ; $02C8
    inc c                                         ; $02C9
    ld a, [hl+]                                   ; $02CA
    ldh [c], a                                    ; $02CB
    inc c                                         ; $02CC
    ld a, [hl+]                                   ; $02CD
    ldh [c], a                                    ; $02CE
    inc c                                         ; $02CF
    ld a, [hl+]                                   ; $02D0
    ldh [c], a                                    ; $02D1
    inc c                                         ; $02D2
    ld a, [hl+]                                   ; $02D3
    ldh [c], a                                    ; $02D4
    inc c                                         ; $02D5
    ld a, [hl+]                                   ; $02D6
    ldh [c], a                                    ; $02D7

    ; Latch the values the STAT handlers of this frame use (split lines, band scrolls), so the game can change them
    ; mid-frame.
    ldh a, [hLycShadowSplit1]                     ; $02D8
    ldh [hSplit1Latch], a                         ; $02DA
    ldh a, [hSplit2Line]                          ; $02DC
    ldh [hSplit2Latch], a                         ; $02DE
    ldh a, [hScxBand1]                            ; $02E0
    ldh [hScxBand1Latch], a                       ; $02E2
    ldh a, [hScyBand1]                            ; $02E4
    ldh [hScyBand1Latch], a                       ; $02E6
    ldh a, [hScxBand2]                            ; $02E8
    ldh [hScxBand2Latch], a                       ; $02EA
    ldh a, [hScyBand2]                            ; $02EC
    ldh [hScyBand2Latch], a                       ; $02EE

    ; The joypad; then the soft reset: when enabled, A + B + Select + Start held with one of them newly pressed.
    call Joy_Read                                 ; $02F0
    ld a, [wSoftResetEnable]                      ; $02F3
    and a                                         ; $02F6
    jr z, jr_000_031c                             ; $02F7

    ldh a, [hKeysHeld]                            ; $02F9
    cp PADF_BUTTONS                               ; $02FB
    jr nz, jr_000_031c                            ; $02FD

    ldh a, [hKeysNew]                             ; $02FF
    and PADF_BUTTONS                              ; $0301
    jr z, jr_000_031c                             ; $0303

    ; Soft reset: palettes black, SRAM off, serial and interrupts off, sound off, then 'return' into `Boot_SoftReset`.
    xor a                                         ; $0305
    ldh [rBGP], a                                 ; $0306
    ldh [rOBP0], a                                ; $0308
    ldh [rOBP1], a                                ; $030A
    ld [rRAMG], a                                 ; $030C
    ldh [rSB], a                                  ; $030F
    ldh [rSC], a                                  ; $0311
    ldh [rIE], a                                  ; $0313
    ldh [rNR52], a                                ; $0315
    ld hl, Boot_SoftReset                         ; $0317
    push hl                                       ; $031A
    reti                                          ; $031B


    ; Frame counters: `hFrameCounter` + 1 only when the tick was 0 (the main loop had cleared it while waiting: a
    ; frame of the game loop); `hVblankCounter` + 1 every VBlank.
jr_000_031c:
    ld hl, hVblankTick                            ; $031C
    ld a, [hl]                                    ; $031F
    inc [hl]                                      ; $0320
    and a                                         ; $0321
    jr nz, jr_000_0328                            ; $0322

    ld hl, hFrameCounter                          ; $0324
    inc [hl]                                      ; $0327

jr_000_0328:
    ld hl, hVblankCounter                         ; $0328
    inc [hl]                                      ; $032B

    ; The printer's status poll when a print is running, then the sound tick (bank $1F).
    ld a, [wPrnPollEnable]                        ; $032C
    and a                                         ; $032F
    call nz, Prn_VBlankPoll                       ; $0330
    call Snd_Tick_Tramp                           ; $0333
    pop hl                                        ; $0336
    pop de                                        ; $0337
    pop bc                                        ; $0338
    pop af                                        ; $0339
    reti                                          ; $033A



; ================================================================================================================
; Irq_Stat
; The STAT interrupt: runs the handler `hStatHandlerIndex` selects (the mid-frame scroll and palette splits).
; -- cross-references, generated from the code --
; Jumped to from: Vec_Stat
; Reads: hStatHandlerIndex
; ================================================================================================================
; C: dispatch through Irq_Stat_HandlerTable by stat_handler_index
Irq_Stat::
    push af                                       ; $033B
    push bc                                       ; $033C
    push de                                       ; $033D
    push hl                                       ; $033E

    ; Jump to handler `hStatHandlerIndex` of the table below; the handlers end at `Irq_Stat_Exit`.
    ldh a, [hStatHandlerIndex]                    ; $033F
    sla a                                         ; $0341
    ld c, a                                       ; $0343
    ld b, $00                                     ; $0344
    ld hl, Irq_Stat_HandlerTable                  ; $0346
    add hl, bc                                    ; $0349
    ld a, [hl+]                                   ; $034A
    ld h, [hl]                                    ; $034B
    ld l, a                                       ; $034C
    jp hl                                         ; $034D



; ================================================================================================================
; Irq_Stat_Exit
; The end of the STAT handlers: sets the STAT-seen flag and returns from the interrupt.
; -- cross-references, generated from the code --
; Jumped to from: Stat_00_None, Stat_01_TileDataToggle, Stat_02_ScrollOneBand, Stat_03_ScrollTwoBands_Map1,
;     Stat_04_WindowOff, Stat_05_ScrollTwoBands_Split67, Stat_06_ThreeBands, Stat_07_ScrollTwoBands_Map1b
; Writes: hStatSeenFlag
; ================================================================================================================
; C: sets stat_seen_flag then pops and reti
Irq_Stat_Exit::
    ld a, $01                                     ; $034E
    ldh [hStatSeenFlag], a                        ; $0350
    pop hl                                        ; $0352
    pop de                                        ; $0353
    pop bc                                        ; $0354
    pop af                                        ; $0355
    reti                                          ; $0356



; ================================================================================================================
; Irq_Stat_HandlerTable
; -- cross-references, generated from the code --
; Data: 16 bytes
; Address taken by: Irq_Stat
; ================================================================================================================
; C: 8 words; C: the Japanese bytes with relocated pointers only (every differing byte is in a word that maps through
; the byte map)
Irq_Stat_HandlerTable::
    dw Stat_00_None
    dw Stat_01_TileDataToggle
    dw Stat_02_ScrollOneBand
    dw Stat_03_ScrollTwoBands_Map1
    dw Stat_04_WindowOff
    dw Stat_05_ScrollTwoBands_Split67
    dw Stat_06_ThreeBands
    dw Stat_07_ScrollTwoBands_Map1b


; ================================================================================================================
; Reti_Unused
; A lone `reti` that nothing references. (I)
; -- cross-references, generated from the code --
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: unreferenced reti; L3 unref: no routine of this build names it; evidence I: the Japanese label Reti_Unused
; (00:0367) is I; non-use cannot be proven, so the tag stays I
Reti_Unused::
    reti                                          ; $0367



; ================================================================================================================
; Irq_Serial
; The serial interrupt: runs the handler `hSerialHandlerIndex` selects (the printer or the camera link).
; -- cross-references, generated from the code --
; Jumped to from: Vec_Serial
; Reads: hSerialHandlerIndex
; ================================================================================================================
; C: dispatch through Irq_Serial_HandlerTable by serial_handler_index
Irq_Serial::
    push af                                       ; $0368
    push bc                                       ; $0369
    push de                                       ; $036A
    push hl                                       ; $036B

    ; Push the common exit, then 'return' into handler `hSerialHandlerIndex`: 0 the printer, 1 the camera link.
    ld hl, Irq_Serial_Exit                        ; $036C
    push hl                                       ; $036F
    ldh a, [hSerialHandlerIndex]                  ; $0370
    sla a                                         ; $0372
    ld c, a                                       ; $0374
    ld b, $00                                     ; $0375
    ld hl, Irq_Serial_HandlerTable                ; $0377
    add hl, bc                                    ; $037A
    ld c, [hl]                                    ; $037B
    inc hl                                        ; $037C
    ld b, [hl]                                    ; $037D
    push bc                                       ; $037E
    ret                                           ; $037F



; ================================================================================================================
; Irq_Serial_Exit
; The end of the serial handlers.
; -- cross-references, generated from the code --
; Address taken by: Irq_Serial
; ================================================================================================================
; C
Irq_Serial_Exit::
    pop hl                                        ; $0380
    pop de                                        ; $0381
    pop bc                                        ; $0382
    pop af                                        ; $0383
    reti                                          ; $0384



; ================================================================================================================
; Irq_Serial_HandlerTable
; -- cross-references, generated from the code --
; Data: 4 bytes
; Address taken by: Irq_Serial
; ================================================================================================================
; C: 2 words: printer 0FAB / link 2BEB; C: the Japanese bytes with relocated pointers only (every differing byte is in
; a word that maps through the byte map)
Irq_Serial_HandlerTable::
    dw Prn_SerialIrq
    dw Link_SerialIrq


; ================================================================================================================
; Irq_Joypad
; The joypad interrupt: `reti` (unused).
; -- cross-references, generated from the code --
; Jumped to from: Vec_Joypad
; ================================================================================================================
; C: reti
Irq_Joypad::
    reti                                          ; $0389



; ================================================================================================================
; Call_InlineTable3
; Calls entry A of the table of 3-byte entries (address, bank) that follows the call, switching to the entry's
; bank; used by `Mode_Dispatch`.
; -- cross-references, generated from the code --
; Called by: Mode_Dispatch
; Reads: hRomBankShadow
; Writes: hRomBankShadow
; ================================================================================================================
; C: A = index; inline table of {addr
Call_InlineTable3::
    ; Entry A of the 3-byte table that follows the call: offset 3A from the return address (A < 86).
    ld e, a                                       ; $038A
    add a                                         ; $038B
    add e                                         ; $038C
    pop hl                                        ; $038D
    ld e, a                                       ; $038E
    ld d, $00                                     ; $038F
    add hl, de                                    ; $0391
    ld e, [hl]                                    ; $0392
    inc hl                                        ; $0393
    ld d, [hl]                                    ; $0394
    inc hl                                        ; $0395

    ; Save the current ROM bank, map the entry's bank, push `Call_InlineTable3_Return`, jump to the entry: the
    ; handler's `ret` comes back through the bank restore.
    ldh a, [hRomBankShadow]                       ; $0396
    push af                                       ; $0398
    ld a, [hl]                                    ; $0399
    ldh [hRomBankShadow], a                       ; $039A
    ld [rROMB0], a                                ; $039C
    ld l, e                                       ; $039F
    ld h, d                                       ; $03A0
    ld de, Call_InlineTable3_Return               ; $03A1
    push de                                       ; $03A4
    jp hl                                         ; $03A5



; ================================================================================================================
; Call_InlineTable3_Return
; Restores the caller's ROM bank.
; -- cross-references, generated from the code --
; Writes: hRomBankShadow
; Address taken by: Call_InlineTable3
; ================================================================================================================
; C: restores the bank
Call_InlineTable3_Return::
    pop af                                        ; $03A6
    ldh [hRomBankShadow], a                       ; $03A7
    ld [rROMB0], a                                ; $03A9
    ret                                           ; $03AC



; ================================================================================================================
; Lcd_Off
; Turns the LCD off: waits for VBlank (LY = $91), then clears LCDC bit 7 and its shadow.
; -- cross-references, generated from the code --
; Called by: Boot_ColdStart, Boot_SoftReset, Mode12_State05_Exit, Mode13_State02_Start,
;     Mode1D_State06_LoadWaitScreen, UserMap_ScrollOut
; Reads: hLcdcShadow
; Writes: hLcdcShadow
; ================================================================================================================
; C: waits for VBlank (LY=$91) then clears LCDC bit 7
Lcd_Off::
    ldh a, [rLCDC]                                ; $03AD
    bit 7, a                                      ; $03AF
    ret z                                         ; $03B1  already off

    ; Mask VBlank and STAT while waiting (IE bits 0-1), wait for line $91 (inside VBlank: the LCD may only be turned
    ; off then), clear LCDC bit 7, restore IE.
    ldh a, [rIE]                                  ; $03B2
    push af                                       ; $03B4
    and $fc                                       ; $03B5
    ldh [rIE], a                                  ; $03B7

jr_000_03b9:
    ldh a, [rLY]                                  ; $03B9
    cp $91                                        ; $03BB
    jr nz, jr_000_03b9                            ; $03BD

    ldh a, [hLcdcShadow]                          ; $03BF
    res 7, a                                      ; $03C1
    ldh [rLCDC], a                                ; $03C3
    ldh [hLcdcShadow], a                          ; $03C5
    pop af                                        ; $03C7
    ldh [rIE], a                                  ; $03C8
    ret                                           ; $03CA



; ================================================================================================================
; Lcd_On
; Turns the LCD on from the LCDC shadow.
; -- cross-references, generated from the code --
; Called by: Boot_EraseAllPrompt_Far, Mode08_CreditsReal, Mode08_State15_CreditsSheriffBonus, Mode0E_State00_Init,
;     Mode0E_State04_PickDone, Mode0E_State0D_PickSecond, Mode17_State08_Split_Build, Mode17_State0E_Fusion_Build
;     (+ 4 more)
; Reads: hLcdcShadow
; Writes: hLcdcShadow
; ================================================================================================================
; C
Lcd_On::
    ldh a, [hLcdcShadow]                          ; $03CB
    set 7, a                                      ; $03CD
    ldh [rLCDC], a                                ; $03CF
    ldh [hLcdcShadow], a                          ; $03D1
    ret                                           ; $03D3



; ================================================================================================================
; Unused_Irq_DisableVBlank
; Clears the VBlank enable bit of IE. No caller in the trace; kept as code, tagged unused. (I)
; -- cross-references, generated from the code --
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: unreferenced. Dead-code root: nothing calls it; assembled as code tagged unused (README 13.6).; L3 unref: no
; routine of this build names it; evidence I: the Japanese label Unused_Irq_DisableVBlank (00:03D4) is I; non-use
; cannot be proven, so the tag stays I
Unused_Irq_DisableVBlank::
    ldh a, [rIE]                                  ; $03D4
    res 0, a                                      ; $03D6
    ldh [rIE], a                                  ; $03D8
    ret                                           ; $03DA



; ================================================================================================================
; Unused_Irq_EnableVBlank
; Sets the VBlank enable bit of IE. No caller; kept as code, tagged unused. (I)
; -- cross-references, generated from the code --
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: unreferenced. Dead-code root: nothing calls it; assembled as code tagged unused (README 13.6).; L3 unref: no
; routine of this build names it; evidence I: the Japanese label Unused_Irq_EnableVBlank (00:03DB) is I; non-use
; cannot be proven, so the tag stays I
Unused_Irq_EnableVBlank::
    ldh a, [rIE]                                  ; $03DB
    set 0, a                                      ; $03DD
    ldh [rIE], a                                  ; $03DF
    ret                                           ; $03E1



; ================================================================================================================
; OamDma_InstallRoutine
; Copies the 10-byte OAM DMA routine to HRAM $FF80 (it must run from HRAM during the DMA).
; -- cross-references, generated from the code --
; Called by: Boot_ColdStart, Boot_SoftReset
; ================================================================================================================
; C: copies 10 bytes from OamDma_RomImage to HRAM $FF80
OamDma_InstallRoutine::
    ld c, $80                                     ; $03E2  to HRAM $FF80: the CPU may only run from HRAM during the DMA
    ld b, $0a                                     ; $03E4
    ld hl, OamDma_RomImage                        ; $03E6

jr_000_03e9:
    ld a, [hl+]                                   ; $03E9
    ldh [c], a                                    ; $03EA
    inc c                                         ; $03EB
    dec b                                         ; $03EC
    jr nz, jr_000_03e9                            ; $03ED

    ret                                           ; $03EF



; ================================================================================================================
; OamDma_RomImage
; The OAM DMA routine as copied to HRAM: starts the DMA from the OAM shadow and waits for it.
; -- cross-references, generated from the code --
; Address taken by: OamDma_InstallRoutine
; ================================================================================================================
; C: the code copied to HRAM: ld a
OamDma_RomImage::
    ld a, $d4                                     ; $03F0  source page $D4: the OAM shadow is $D400-$D49F
    ldh [rDMA], a                                 ; $03F2
    ld a, $28                                     ; $03F4  wait 40 loops (160 M-cycles) for the 160-byte DMA

jr_000_03f6:
    dec a                                         ; $03F6
    jr nz, jr_000_03f6                            ; $03F7

    ret                                           ; $03F9



; ================================================================================================================
; Vram_WaitHBlank
; Waits for STAT mode 0 (HBlank), then a short delay: a window for a few VRAM writes during display.
; -- cross-references, generated from the code --
; Called by: Unused_Vram_AndByteSafe, Unused_Vram_CopyFromBank_8, Unused_Vram_OrByteSafe,
;     Unused_Vram_ReadByteSafe, Vram_ClearSafe, Vram_CopyFromBank, Vram_CopyFromBank4_Padded, Vram_CopyFromBank_4
;     (+ 1 more)
; ================================================================================================================
; C: waits STAT mode 0 then a short delay
Vram_WaitHBlank::
    ldh a, [rSTAT]                                ; $03FA  STAT mode 0 = HBlank
    and $03                                       ; $03FC
    jr nz, Vram_WaitHBlank                        ; $03FE

    ld a, $0a                                     ; $0400  a short delay after the start of the HBlank

jr_000_0402:
    dec a                                         ; $0402
    jr nz, jr_000_0402                            ; $0403

    ret                                           ; $0405



; ================================================================================================================
; Vram_WaitHBlankLine
; Waits for LY in 1-$8D and STAT mode 0 (the sync before a short VRAM burst).
; -- cross-references, generated from the code --
; Called by: Border_CopyFrameAddTile_Safe, Unused_Vram_AndByteSafe, Unused_Vram_CopyFromBank_8,
;     Unused_Vram_OrByteSafe, Unused_Vram_ReadByteSafe, Vram_ClearSafe, Vram_CopyFromBank,
;     Vram_CopyFromBank4_Padded (+ 3 more)
; ================================================================================================================
; C: waits for LY in 1..$8D and STAT mode 0 (sync before a short VRAM burst). L3 pass: executed in BGB in 203
; replay(s) of the organic corpus, modes 00 01 02 03 06 07 08 09 0A 0E 0F 10 11 12 14 15 16 17 18 19 1A 1B 1C 1E 20
; (roms/jp_rev_a/experiments/l3_names/)
Vram_WaitHBlankLine::
    ; In the band already.
    ldh a, [rLY]                                  ; $0406
    cp $01                                        ; $0408
    jr c, jr_000_0410                             ; $040A

    cp $8e                                        ; $040C
    jr c, jr_000_0428                             ; $040E

    ; The band of the next frame.
jr_000_0410:
    ldh a, [rLY]                                  ; $0410
    cp $01                                        ; $0412
    jr c, jr_000_0410                             ; $0414

    cp $8e                                        ; $0416
    jr nc, jr_000_0410                            ; $0418

    ; The horizontal blank.
jr_000_041a:
    ldh a, [rSTAT]                                ; $041A
    and $03                                       ; $041C
    jr nz, jr_000_041a                            ; $041E

    ; A short delay, still inside it.
    ld a, $15                                     ; $0420

jr_000_0422:
    dec a                                         ; $0422
    jr nz, jr_000_0422                            ; $0423

    nop                                           ; $0425
    nop                                           ; $0426
    nop                                           ; $0427

jr_000_0428:
    ret                                           ; $0428



; ================================================================================================================
; Vram_WaitHBlankInBand
; Waits until LY is in $10-$8D (else for the next frame's band), then for mode 0, then a $15-loop delay: an HBlank
; inside the middle of the screen; new in this build (no JP counterpart), called by Vram_CopyFromBank4_Padded.
; -- cross-references, generated from the code --
; Called by: Vram_CopyFromBank4_Padded
; ================================================================================================================
; C: waits until LY is in $10-$8D (else for the next frame's band), then for mode 0, then a $15-loop delay: an HBlank
; inside the middle of the screen; new in this build (no JP counterpart), called by Vram_CopyFromBank4_Padded; code
; read
Vram_WaitHBlankInBand::
    ; In the band already.
    ldh a, [rLY]                                  ; $0429
    cp $10                                        ; $042B
    jr c, jr_000_0433                             ; $042D

    cp $8e                                        ; $042F
    jr c, jr_000_044b                             ; $0431

    ; The band of the next frame.
jr_000_0433:
    ldh a, [rLY]                                  ; $0433
    cp $10                                        ; $0435
    jr c, jr_000_0433                             ; $0437

    cp $8e                                        ; $0439
    jr nc, jr_000_0433                            ; $043B

    ; The horizontal blank.
jr_000_043d:
    ldh a, [rSTAT]                                ; $043D
    and $03                                       ; $043F
    jr nz, jr_000_043d                            ; $0441

    ; A short delay, still inside it.
    ld a, $15                                     ; $0443

jr_000_0445:
    dec a                                         ; $0445
    jr nz, jr_000_0445                            ; $0446

    nop                                           ; $0448
    nop                                           ; $0449
    nop                                           ; $044A

jr_000_044b:
    ret                                           ; $044B



; ================================================================================================================
; Mem_FillBc1
; Fills BC + 1 bytes at HL with A.
; -- cross-references, generated from the code --
; Called by: Mode00_State00_Init, Mode08_State00_Init, Mode08_State03_CardInit, Mode08_State06_EditorInit,
;     Mode08_State0C_RecordInit, Mode08_State0F_HiScoreInit, Mode08_State12_CreditsEntry,
;     Mode08_State15_CreditsSheriffBonus (+ 8 more)
; ================================================================================================================
; C: fills BC+1 bytes at HL with A
Mem_FillBc1::
    dec bc                                        ; $044C

jr_000_044d:
    ld [hl+], a                                   ; $044D
    dec bc                                        ; $044E
    bit 7, b                                      ; $044F  stops when BC goes negative: BC + 1 bytes in all
    jr z, jr_000_044d                             ; $0451

    ret                                           ; $0453



; ================================================================================================================
; Mem_FillWords
; Fills BC / 2 words at HL with DE.
; -- cross-references, generated from the code --
; Called by: Mode08_State12_CreditsEntry, Mode0C_State02_Setup, Mode0D_State00_Init, Mode13_State03_PlayPrepare,
;     Mode14_State00_Init, Mode1C_State02_ShowPrintScreen, ResultScreen_Substate0_Init
; ================================================================================================================
; C: fills BC/2 words at HL with DE
Mem_FillWords::
    srl b                                         ; $0454  BC bytes -> BC / 2 words
    rr c                                          ; $0456

jr_000_0458:
    ld a, e                                       ; $0458
    ld [hl+], a                                   ; $0459
    ld a, d                                       ; $045A
    ld [hl+], a                                   ; $045B
    dec bc                                        ; $045C
    ld a, b                                       ; $045D
    or c                                          ; $045E
    jr nz, jr_000_0458                            ; $045F

    ret                                           ; $0461



; ================================================================================================================
; Mem_Zero
; Clears BC bytes at HL (BC >= 1).
; -- cross-references, generated from the code --
; Called by: Boot_ColdStart, Boot_SoftReset, LinkPick_Substate0_Init, Mode0E_State04_PickDone,
;     Mode0E_State0D_PickSecond, Mode0F_State00_Init, Mode0F_State01_ReInit, Mode12_State11_TestStart (+ 8 more)
; ================================================================================================================
; C: clears BC bytes at HL (BC>=1)
Mem_Zero::
    xor a                                         ; $0462
    ld [hl+], a                                   ; $0463
    dec bc                                        ; $0464
    ld a, c                                       ; $0465
    or b                                          ; $0466
    jr nz, Mem_Zero                               ; $0467

    ret                                           ; $0469



; ================================================================================================================
; Mem_Copy
; Copies BC bytes from HL to DE (BC >= 1).
; -- cross-references, generated from the code --
; Called by: Mode1C_State08_PrintJob_CommentCard, Prn_QueuePrint, Sgb_SendVramTransfer
; ================================================================================================================
; C: HL -> DE BC bytes (BC>=1)
Mem_Copy::
    ld a, [hl+]                                   ; $046A
    ld [de], a                                    ; $046B
    inc de                                        ; $046C
    dec bc                                        ; $046D
    ld a, c                                       ; $046E
    or b                                          ; $046F
    jr nz, Mem_Copy                               ; $0470

    ret                                           ; $0472



; ================================================================================================================
; Mem_CopyFromBank
; Copies BC bytes from HL to DE with ROM bank A (HL < $8000) or SRAM bank A (HL >= $8000) mapped, then restores
; the bank. The LCD must be off for a VRAM destination.
; -- cross-references, generated from the code --
; Called by: Ball_LoadCharacterGfx, Border_LoadMap_LcdOff, BorderPicker_AnimateIcon, Compose_FusionLoadRows,
;     Compose_SplitQuadrant, Dj_LoadPresetTune, DjTitle_LoadPerformerGfx, Mode0C_State02_Setup (+ 18 more)
; Jumped to from: Vram_CopyFromBankAuto
; Reads: hBankTmp, hRomBankShadow
; Writes: hBankTmp, hRomBankShadow
; ================================================================================================================
; C: A = ROM bank (HL<$8000) or SRAM bank (HL>=$8000); HL -> DE BC bytes
Mem_CopyFromBank::
    ; HL < $8000: a ROM source; save the ROM bank, map bank A, carry set (restore at the end). HL >= $8000: an SRAM
    ; source, map RAM bank A, carry clear (no restore).
    bit 7, h                                      ; $0473
    jr nz, jr_000_0486                            ; $0475

    ldh [hBankTmp], a                             ; $0477
    ldh a, [hRomBankShadow]                       ; $0479
    push af                                       ; $047B
    ldh a, [hBankTmp]                             ; $047C
    ldh [hRomBankShadow], a                       ; $047E
    ld [rROMB0], a                                ; $0480
    scf                                           ; $0483
    jr jr_000_048a                                ; $0484

jr_000_0486:
    ld [rRAMB], a                                 ; $0486
    and a                                         ; $0489

jr_000_048a:
    push af                                       ; $048A

    ; Copy BC bytes, then restore the ROM bank when one was mapped.
jr_000_048b:
    ld a, [hl+]                                   ; $048B
    ld [de], a                                    ; $048C
    inc de                                        ; $048D
    dec bc                                        ; $048E
    ld a, c                                       ; $048F
    or b                                          ; $0490
    jr nz, jr_000_048b                            ; $0491

    pop af                                        ; $0493
    ret nc                                        ; $0494

    pop af                                        ; $0495
    ldh [hRomBankShadow], a                       ; $0496
    ld [rROMB0], a                                ; $0498
    ret                                           ; $049B



; ================================================================================================================
; Vram_CopyFromBankAuto
; `Mem_CopyFromBank` when the LCD is off, `Vram_CopyFromBank` when it is on.
; -- cross-references, generated from the code --
; Called by: CommentCard_DrawBlood_Far, CommentCard_DrawDigit, CommentCard_DrawDigitB, CommentCard_DrawDigitC,
;     CommentCard_DrawGender_Far, CommentCard_DrawNibble, CommentCard_DrawNumber, CommentCard_UploadThumbnail_Far
;     (+ 5 more)
; ================================================================================================================
; C: LCD off: Mem_CopyFromBank; LCD on: Vram_CopyFromBank
Vram_CopyFromBankAuto::
    push hl                                       ; $049C
    ld hl, $ff40                                  ; $049D
    bit 7, [hl]                                   ; $04A0  LCDC bit 7: LCD on or off
    pop hl                                        ; $04A2
    jp z, Mem_CopyFromBank                        ; $04A3

    jp Vram_CopyFromBank                          ; $04A6



; ================================================================================================================
; Border_CopyFrameAddTile_LcdOff
; Copies a border (photo frame) map into a 20 x 18 screen map, adding C to every tile id, with plain writes (LCD
; off): the two top rows and the two bottom rows across the 20 columns, then the two left and the two right
; columns of rows 2-15; the inside (the photo) is left alone. In: A = the source bank (ROM, or SRAM when HL >=
; $8000), HL = the 112-byte frame map, DE = the screen map, C = the tile offset.
; -- cross-references, generated from the code --
; Called by: Border_LoadMap_LcdOff
; Reads: hBankTmp, hRomBankShadow
; Writes: hBankTmp, hRomBankShadow
; ================================================================================================================
; C: copies a 20-tile-wide screen map (HL source, bank in A or SRAM bit; DE = VRAM $98xx) adding C to every tile
; number, 32-tile row stride in VRAM; no STAT wait (LCD off); callers 08:50C3 (border picker, C = $90)
Border_CopyFrameAddTile_LcdOff::
    bit 7, h                                      ; $04A9
    jr nz, jr_000_04bc                            ; $04AB

    ldh [hBankTmp], a                             ; $04AD
    ldh a, [hRomBankShadow]                       ; $04AF
    push af                                       ; $04B1
    ldh a, [hBankTmp]                             ; $04B2
    ldh [hRomBankShadow], a                       ; $04B4
    ld [rROMB0], a                                ; $04B6
    scf                                           ; $04B9
    jr jr_000_04c0                                ; $04BA

jr_000_04bc:
    ld [rRAMB], a                                 ; $04BC
    and a                                         ; $04BF

jr_000_04c0:
    push af                                       ; $04C0
    push de                                       ; $04C1

    ; Two blocks of two rows of 20 tiles: rows 0-1, then (+14 rows) rows 16-17.
    ld b, $02                                     ; $04C2

jr_000_04c4:
    push bc                                       ; $04C4
    ld b, $02                                     ; $04C5

jr_000_04c7:
    push bc                                       ; $04C7
    ld b, $14                                     ; $04C8

jr_000_04ca:
    ld a, [hl+]                                   ; $04CA
    add c                                         ; $04CB
    ld [de], a                                    ; $04CC
    inc e                                         ; $04CD
    dec b                                         ; $04CE
    jr nz, jr_000_04ca                            ; $04CF

    pop bc                                        ; $04D1
    ld a, e                                       ; $04D2
    add $0c                                       ; $04D3
    ld e, a                                       ; $04D5
    jr nc, jr_000_04d9                            ; $04D6

    inc d                                         ; $04D8

jr_000_04d9:
    dec b                                         ; $04D9
    jr nz, jr_000_04c7                            ; $04DA

    ld a, e                                       ; $04DC
    add $c0                                       ; $04DD
    ld e, a                                       ; $04DF
    ld a, d                                       ; $04E0
    adc $01                                       ; $04E1
    ld d, a                                       ; $04E3
    pop bc                                        ; $04E4
    dec b                                         ; $04E5
    jr nz, jr_000_04c4                            ; $04E6

    ; The sides: from row 2, 14 rows of two tiles at columns 0-1 and two at columns 18-19 (E bit 4 set jumps 16
    ; columns).
    pop de                                        ; $04E8
    ld a, e                                       ; $04E9
    add $40                                       ; $04EA
    ld e, a                                       ; $04EC
    jr nc, jr_000_04f0                            ; $04ED

    inc d                                         ; $04EF

jr_000_04f0:
    ld b, $0e                                     ; $04F0

jr_000_04f2:
    ld a, [hl+]                                   ; $04F2
    add c                                         ; $04F3
    ld [de], a                                    ; $04F4
    inc e                                         ; $04F5
    ld a, [hl+]                                   ; $04F6
    add c                                         ; $04F7
    ld [de], a                                    ; $04F8
    inc e                                         ; $04F9
    set 4, e                                      ; $04FA
    ld a, [hl+]                                   ; $04FC
    add c                                         ; $04FD
    ld [de], a                                    ; $04FE
    inc e                                         ; $04FF
    ld a, [hl+]                                   ; $0500
    add c                                         ; $0501
    ld [de], a                                    ; $0502
    ld a, e                                       ; $0503
    add $0d                                       ; $0504
    ld e, a                                       ; $0506
    jr nc, jr_000_050a                            ; $0507

    inc d                                         ; $0509

jr_000_050a:
    dec b                                         ; $050A
    jr nz, jr_000_04f2                            ; $050B

    pop af                                        ; $050D
    ret nc                                        ; $050E

    pop af                                        ; $050F
    ldh [hRomBankShadow], a                       ; $0510
    ld [rROMB0], a                                ; $0512
    ret                                           ; $0515



; ================================================================================================================
; Border_CopyFrameAddTile_Safe
; As `Border_CopyFrameAddTile_LcdOff`, with the LCD on: every pair of tile writes waits for an HBlank
; (`Vram_WaitHBlankLine`).
; -- cross-references, generated from the code --
; Called by: Border_LoadMap_Safe, Border_LoadMapRect
; Calls: Vram_WaitHBlankLine
; Reads: hBankTmp, hRomBankShadow
; Writes: hBankTmp, hRomBankShadow
; ================================================================================================================
; C: same copy as Border_CopyFrameAddTile_LcdOff with STAT waits (LCD on); callers 08:510B and 08:513C (border picker)
Border_CopyFrameAddTile_Safe::
    ; The source: ROM bank A when HL is below $8000 (mapped, carry set to restore it), else SRAM bank A.
    bit 7, h                                      ; $0516
    jr nz, jr_000_0529                            ; $0518

    ldh [hBankTmp], a                             ; $051A
    ldh a, [hRomBankShadow]                       ; $051C
    push af                                       ; $051E
    ldh a, [hBankTmp]                             ; $051F
    ldh [hRomBankShadow], a                       ; $0521
    ld [rROMB0], a                                ; $0523
    scf                                           ; $0526
    jr jr_000_052d                                ; $0527

jr_000_0529:
    ld [rRAMB], a                                 ; $0529
    and a                                         ; $052C

    ; Rows 0-1, then rows 16-17 (14 rows skipped): 20 tiles each, every tile number + C.
jr_000_052d:
    push af                                       ; $052D
    push de                                       ; $052E
    ld b, $02                                     ; $052F

jr_000_0531:
    push bc                                       ; $0531
    ld b, $02                                     ; $0532

jr_000_0534:
    push bc                                       ; $0534
    ld b, $0a                                     ; $0535

jr_000_0537:
    ldh a, [rSTAT]                                ; $0537
    and $03                                       ; $0539
    jr nz, jr_000_0537                            ; $053B

    ld a, [hl+]                                   ; $053D
    add c                                         ; $053E
    ld [de], a                                    ; $053F
    inc e                                         ; $0540
    ld a, [hl+]                                   ; $0541
    add c                                         ; $0542
    ld [de], a                                    ; $0543
    inc e                                         ; $0544
    call Vram_WaitHBlankLine                      ; $0545
    dec b                                         ; $0548
    jr nz, jr_000_0537                            ; $0549

    pop bc                                        ; $054B
    ld a, e                                       ; $054C
    add $0c                                       ; $054D
    ld e, a                                       ; $054F
    jr nc, jr_000_0553                            ; $0550

    inc d                                         ; $0552

jr_000_0553:
    dec b                                         ; $0553
    jr nz, jr_000_0534                            ; $0554

    ld a, e                                       ; $0556
    add $c0                                       ; $0557
    ld e, a                                       ; $0559
    ld a, d                                       ; $055A
    adc $01                                       ; $055B
    ld d, a                                       ; $055D
    pop bc                                        ; $055E
    dec b                                         ; $055F
    jr nz, jr_000_0531                            ; $0560

    ; Rows 2-15: columns 0-1 and 18-19 (`set 4, e` jumps from column 2 to column 18).
    pop de                                        ; $0562
    ld a, e                                       ; $0563
    add $40                                       ; $0564
    ld e, a                                       ; $0566
    jr nc, jr_000_056a                            ; $0567

    inc d                                         ; $0569

jr_000_056a:
    ld b, $0e                                     ; $056A

jr_000_056c:
    ldh a, [rSTAT]                                ; $056C
    and $03                                       ; $056E
    jr nz, jr_000_056c                            ; $0570

    ld a, [hl+]                                   ; $0572
    add c                                         ; $0573
    ld [de], a                                    ; $0574
    inc e                                         ; $0575
    ld a, [hl+]                                   ; $0576
    add c                                         ; $0577
    ld [de], a                                    ; $0578
    inc e                                         ; $0579
    set 4, e                                      ; $057A
    call Vram_WaitHBlankLine                      ; $057C

jr_000_057f:
    ldh a, [rSTAT]                                ; $057F
    and $03                                       ; $0581
    jr nz, jr_000_057f                            ; $0583

    ld a, [hl+]                                   ; $0585
    add c                                         ; $0586
    ld [de], a                                    ; $0587
    inc e                                         ; $0588
    ld a, [hl+]                                   ; $0589
    add c                                         ; $058A
    ld [de], a                                    ; $058B
    ld a, e                                       ; $058C
    add $0d                                       ; $058D
    ld e, a                                       ; $058F
    jr nc, jr_000_0593                            ; $0590

    inc d                                         ; $0592

jr_000_0593:
    call Vram_WaitHBlankLine                      ; $0593
    dec b                                         ; $0596
    jr nz, jr_000_056c                            ; $0597

    ; The ROM bank back when one was mapped.
    pop af                                        ; $0599
    ret nc                                        ; $059A

    pop af                                        ; $059B
    ldh [hRomBankShadow], a                       ; $059C
    ld [rROMB0], a                                ; $059E
    ret                                           ; $05A1



; ================================================================================================================
; Unused_Delay_Short
; A two-loop delay. No caller; kept as code, tagged unused. (I)
; -- cross-references, generated from the code --
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: unreferenced. Dead-code root: nothing calls it; assembled as code tagged unused (README 13.6).; L3 unref: no
; routine of this build names it; evidence I: the Japanese label Unused_Delay_Short (00:057F) is I; non-use cannot be
; proven, so the tag stays I
Unused_Delay_Short::
    ld a, $02                                     ; $05A2

jr_000_05a4:
    nop                                           ; $05A4
    dec a                                         ; $05A5
    jr nz, jr_000_05a4                            ; $05A6

    ret                                           ; $05A8



; ================================================================================================================
; Vram_CopyFromBank4_Padded
; Banked copy to VRAM, 4 bytes per HBlank, BC bytes: HL < $8000 maps the ROM bank A (restored at the end), HL >=
; $8000 writes A to the SRAM bank register $4000; waits with Vram_WaitHBlankInBand and pads every 4-byte burst
; with NOPs; a 2-byte tail. New in this build (no JP counterpart); called by the animation editor in bank 03
; (wPhotoImage, 16 bytes). Only a length that is a multiple of 4, or one with a remainder of exactly 2, is copied
; whole: a remainder of 1 or 3 bytes is left out.
; -- cross-references, generated from the code --
; Called by: HotSpot_CopyTile, HotSpot_CopyTileFrom, HotSpot_MoveTileInVram, HotSpotFx_02_FadeThroughBlack,
;     HotSpotFx_03_Negative, HotSpotFx_04_WhiteFlash, HotSpotFx_07_Wave, HotSpotFx_08_to_0F_PageFlip (+ 1 more)
; Calls: Vram_WaitHBlank, Vram_WaitHBlankInBand, Vram_WaitHBlankLine
; Reads: hBankTmp, hRomBankShadow
; Writes: hBankTmp, hRomBankShadow
; ================================================================================================================
; C: banked copy to VRAM, 4 bytes per HBlank, BC bytes: HL < $8000 maps the ROM bank A (restored at the end), HL >=
; $8000 writes A to the SRAM bank register $4000; waits with Vram_WaitHBlankInBand and pads every 4-byte burst with
; NOPs; a 2-byte tail. New in this build (no JP counterpart); called by the ...
Vram_CopyFromBank4_Padded::
    ; HL below $8000: the ROM bank A mapped, the old one kept for the end (carry set); from $8000: A to the SRAM bank
    ; register (carry clear).
    bit 7, h                                      ; $05A9
    jr nz, jr_000_05bc                            ; $05AB

    ldh [hBankTmp], a                             ; $05AD
    ldh a, [hRomBankShadow]                       ; $05AF
    push af                                       ; $05B1
    ldh a, [hBankTmp]                             ; $05B2
    ldh [hRomBankShadow], a                       ; $05B4
    ld [rROMB0], a                                ; $05B6
    scf                                           ; $05B9
    jr jr_000_05c0                                ; $05BA

jr_000_05bc:
    ld [rRAMB], a                                 ; $05BC
    and a                                         ; $05BF

    ; One HBlank, then each 4-byte burst inside the screen band (`Vram_WaitHBlankInBand`) at mode 0, padded with NOPs.
jr_000_05c0:
    push af                                       ; $05C0
    call Vram_WaitHBlank                          ; $05C1

jr_000_05c4:
    call Vram_WaitHBlankInBand                    ; $05C4

jr_000_05c7:
    ldh a, [rSTAT]                                ; $05C7
    and $03                                       ; $05C9
    jr nz, jr_000_05c7                            ; $05CB

    ld a, [hl+]                                   ; $05CD
    ld [de], a                                    ; $05CE
    inc de                                        ; $05CF
    ld a, [hl+]                                   ; $05D0
    ld [de], a                                    ; $05D1
    inc de                                        ; $05D2
    ld a, [hl+]                                   ; $05D3
    ld [de], a                                    ; $05D4
    inc de                                        ; $05D5
    ld a, [hl+]                                   ; $05D6
    ld [de], a                                    ; $05D7
    inc de                                        ; $05D8
    nop                                           ; $05D9
    nop                                           ; $05DA
    nop                                           ; $05DB
    nop                                           ; $05DC
    nop                                           ; $05DD
    nop                                           ; $05DE
    nop                                           ; $05DF
    nop                                           ; $05E0
    nop                                           ; $05E1
    nop                                           ; $05E2
    nop                                           ; $05E3
    nop                                           ; $05E4
    dec bc                                        ; $05E5
    dec bc                                        ; $05E6
    dec bc                                        ; $05E7
    dec bc                                        ; $05E8
    nop                                           ; $05E9
    nop                                           ; $05EA
    nop                                           ; $05EB
    nop                                           ; $05EC

    ; 4 bytes or more left: the next burst. A remainder of 2 goes to the tail; 0, 1 or 3: done, the ROM bank restored
    ; when one was mapped.
    ld a, b                                       ; $05ED
    and a                                         ; $05EE
    jr nz, jr_000_05c4                            ; $05EF

    ld a, c                                       ; $05F1
    cp $04                                        ; $05F2
    jr nc, jr_000_05c4                            ; $05F4

    cp $02                                        ; $05F6
    jr z, jr_000_0603                             ; $05F8

    pop af                                        ; $05FA
    ret nc                                        ; $05FB

    pop af                                        ; $05FC
    ldh [hRomBankShadow], a                       ; $05FD
    ld [rROMB0], a                                ; $05FF
    ret                                           ; $0602


    ; The tail: two bytes in the next line's HBlank, then the same restore.
jr_000_0603:
    call Vram_WaitHBlankLine                      ; $0603

jr_000_0606:
    ldh a, [rSTAT]                                ; $0606
    and $03                                       ; $0608
    jr nz, jr_000_0606                            ; $060A

    ld a, [hl+]                                   ; $060C
    ld [de], a                                    ; $060D
    inc de                                        ; $060E
    ld a, [hl+]                                   ; $060F
    ld [de], a                                    ; $0610
    inc de                                        ; $0611
    pop af                                        ; $0612
    ret nc                                        ; $0613

    pop af                                        ; $0614
    ldh [hRomBankShadow], a                       ; $0615
    ld [rROMB0], a                                ; $0617
    ret                                           ; $061A



; ================================================================================================================
; Vram_CopyFromBank_4
; The bank-aware VRAM copy during display, 4 bytes per HBlank window.
; -- cross-references, generated from the code --
; Called by: Ball_LoadGfx8D80, DjEd_LoadPerformerTiles8D80, DjEd_LoadPerformerTiles9480,
;     Mode17_State09_Split_Result, Mode17_State0F_Fusion_Result, Run_LoadCharacterGraphicsB,
;     Run_LoadCharacterGraphicsC, SaveDialog_StoreEditedPhoto (+ 5 more)
; Calls: Vram_WaitHBlank, Vram_WaitHBlankLine
; Reads: hBankTmp, hRomBankShadow
; Writes: hBankTmp, hRomBankShadow
; ================================================================================================================
; C: 4 bytes per HBlank window. L3 pass: executed in BGB in 8 replay(s) of the organic corpus, modes 07 10 20
; (roms/jp_rev_a/experiments/l3_names/)
Vram_CopyFromBank_4::
    ; Map the source bank as `Mem_CopyFromBank` does (ROM: restore at the end; SRAM when HL >= $8000).
    bit 7, h                                      ; $061B
    jr nz, jr_000_062e                            ; $061D

    ldh [hBankTmp], a                             ; $061F
    ldh a, [hRomBankShadow]                       ; $0621
    push af                                       ; $0623
    ldh a, [hBankTmp]                             ; $0624
    ldh [hRomBankShadow], a                       ; $0626
    ld [rROMB0], a                                ; $0628
    scf                                           ; $062B
    jr jr_000_0632                                ; $062C

jr_000_062e:
    ld [rRAMB], a                                 ; $062E
    and a                                         ; $0631

jr_000_0632:
    push af                                       ; $0632
    call Vram_WaitHBlank                          ; $0633

    ; One HBlank window: 4 bytes, then padding so the window is not overrun; BC counts down by 4.
jr_000_0636:
    call Vram_WaitHBlankLine                      ; $0636

jr_000_0639:
    ldh a, [rSTAT]                                ; $0639
    and $03                                       ; $063B
    jr nz, jr_000_0639                            ; $063D

    ld a, [hl+]                                   ; $063F
    ld [de], a                                    ; $0640
    inc de                                        ; $0641
    ld a, [hl+]                                   ; $0642
    ld [de], a                                    ; $0643
    inc de                                        ; $0644
    ld a, [hl+]                                   ; $0645
    ld [de], a                                    ; $0646
    inc de                                        ; $0647
    ld a, [hl+]                                   ; $0648
    ld [de], a                                    ; $0649
    inc de                                        ; $064A
    nop                                           ; $064B
    nop                                           ; $064C
    nop                                           ; $064D
    nop                                           ; $064E
    nop                                           ; $064F
    nop                                           ; $0650
    nop                                           ; $0651
    nop                                           ; $0652
    nop                                           ; $0653
    nop                                           ; $0654
    nop                                           ; $0655
    nop                                           ; $0656
    dec bc                                        ; $0657
    dec bc                                        ; $0658
    dec bc                                        ; $0659
    dec bc                                        ; $065A
    nop                                           ; $065B
    nop                                           ; $065C
    nop                                           ; $065D
    nop                                           ; $065E

    ; Loop while 4 or more bytes are left; a remainder of 2 gets one more window (lengths are even: tiles and map
    ; rows).
    ld a, b                                       ; $065F
    and a                                         ; $0660
    jr nz, jr_000_0636                            ; $0661

    ld a, c                                       ; $0663
    cp $04                                        ; $0664
    jr nc, jr_000_0636                            ; $0666

    cp $02                                        ; $0668
    jr z, jr_000_0675                             ; $066A

    pop af                                        ; $066C
    ret nc                                        ; $066D

    pop af                                        ; $066E
    ldh [hRomBankShadow], a                       ; $066F
    ld [rROMB0], a                                ; $0671
    ret                                           ; $0674


jr_000_0675:
    call Vram_WaitHBlankLine                      ; $0675

jr_000_0678:
    ldh a, [rSTAT]                                ; $0678
    and $03                                       ; $067A
    jr nz, jr_000_0678                            ; $067C

    ld a, [hl+]                                   ; $067E
    ld [de], a                                    ; $067F
    inc de                                        ; $0680
    ld a, [hl+]                                   ; $0681
    ld [de], a                                    ; $0682
    inc de                                        ; $0683
    pop af                                        ; $0684
    ret nc                                        ; $0685

    pop af                                        ; $0686
    ldh [hRomBankShadow], a                       ; $0687
    ld [rROMB0], a                                ; $0689
    ret                                           ; $068C



; ================================================================================================================
; Vram_CopyFromBank
; The bank-aware VRAM copy during display: 6 bytes per HBlank window. In: A = bank, HL = source, DE = destination,
; BC = length.
; -- cross-references, generated from the code --
; Called by: Album_LoadNumeralTile, Album_LoadNumeralTileB, AnimEd_CopyDigitTile, AnimEd_LoadEntryThumb,
;     AnimEd_LoadMenuTiles, AnimEd_PreviewTick, Border_LoadMap_Safe, Border_LoadMapRect (+ 90 more)
; Jumped to from: Vram_CopyFromBankAuto
; Calls: Vram_WaitHBlank, Vram_WaitHBlankLine
; Reads: hBankTmp, hRomBankShadow
; Writes: hBankTmp, hRomBankShadow
; ================================================================================================================
; C: bank-aware VRAM copy during display: 6 bytes per HBlank window
Vram_CopyFromBank::
    ; Map the source bank; swap HL and DE so HL is the VRAM destination for `ld [hl+], a`.
    bit 7, h                                      ; $068D
    jr nz, jr_000_06a0                            ; $068F

    ldh [hBankTmp], a                             ; $0691
    ldh a, [hRomBankShadow]                       ; $0693
    push af                                       ; $0695
    ldh a, [hBankTmp]                             ; $0696
    ldh [hRomBankShadow], a                       ; $0698
    ld [rROMB0], a                                ; $069A
    scf                                           ; $069D
    jr jr_000_06a4                                ; $069E

jr_000_06a0:
    ld [rRAMB], a                                 ; $06A0
    and a                                         ; $06A3

jr_000_06a4:
    push af                                       ; $06A4
    push hl                                       ; $06A5
    push de                                       ; $06A6
    pop hl                                        ; $06A7
    pop de                                        ; $06A8
    call Vram_WaitHBlank                          ; $06A9

jr_000_06ac:
    nop                                           ; $06AC
    nop                                           ; $06AD
    nop                                           ; $06AE
    nop                                           ; $06AF
    nop                                           ; $06B0

    ; One HBlank window: the first two bytes are read before the wait (B, C), then 6 bytes written; BC counts down by
    ; 6.
jr_000_06b1:
    push bc                                       ; $06B1
    ld a, [de]                                    ; $06B2
    ld c, a                                       ; $06B3
    inc de                                        ; $06B4
    ld a, [de]                                    ; $06B5
    ld b, a                                       ; $06B6
    inc de                                        ; $06B7
    call Vram_WaitHBlankLine                      ; $06B8

jr_000_06bb:
    ldh a, [rSTAT]                                ; $06BB
    and $03                                       ; $06BD
    jr nz, jr_000_06bb                            ; $06BF

    ld a, c                                       ; $06C1
    ld [hl+], a                                   ; $06C2
    ld a, b                                       ; $06C3
    ld [hl+], a                                   ; $06C4
    ld a, [de]                                    ; $06C5
    ld [hl+], a                                   ; $06C6
    inc de                                        ; $06C7
    ld a, [de]                                    ; $06C8
    ld [hl+], a                                   ; $06C9
    inc de                                        ; $06CA
    ld a, [de]                                    ; $06CB
    ld [hl+], a                                   ; $06CC
    inc de                                        ; $06CD
    ld a, [de]                                    ; $06CE
    ld [hl+], a                                   ; $06CF
    inc de                                        ; $06D0
    pop bc                                        ; $06D1
    dec bc                                        ; $06D2
    dec bc                                        ; $06D3
    dec bc                                        ; $06D4
    dec bc                                        ; $06D5
    dec bc                                        ; $06D6
    dec bc                                        ; $06D7

    ; Loop while 6 or more bytes are left; a remainder of 4 or 2 gets one shorter window. Other remainders (odd
    ; lengths) are dropped: callers copy tiles and map rows.
    ld a, b                                       ; $06D8
    and a                                         ; $06D9
    jr nz, jr_000_06ac                            ; $06DA

    ld a, c                                       ; $06DC
    cp $06                                        ; $06DD
    jr nc, jr_000_06b1                            ; $06DF

    cp $04                                        ; $06E1
    jr z, jr_000_06f6                             ; $06E3

    cp $02                                        ; $06E5
    jr z, jr_000_0718                             ; $06E7

    ; Swap back, restore the ROM bank when one was mapped.
    push hl                                       ; $06E9
    push de                                       ; $06EA
    pop hl                                        ; $06EB
    pop de                                        ; $06EC
    pop af                                        ; $06ED
    ret nc                                        ; $06EE

    pop af                                        ; $06EF
    ldh [hRomBankShadow], a                       ; $06F0
    ld [rROMB0], a                                ; $06F2
    ret                                           ; $06F5


jr_000_06f6:
    call Vram_WaitHBlankLine                      ; $06F6

jr_000_06f9:
    ldh a, [rSTAT]                                ; $06F9
    and $03                                       ; $06FB
    jr nz, jr_000_06f9                            ; $06FD

    ld a, [de]                                    ; $06FF
    ld [hl+], a                                   ; $0700
    inc de                                        ; $0701
    ld a, [de]                                    ; $0702
    ld [hl+], a                                   ; $0703
    inc de                                        ; $0704
    ld a, [de]                                    ; $0705
    ld [hl+], a                                   ; $0706
    inc de                                        ; $0707
    ld a, [de]                                    ; $0708
    ld [hl+], a                                   ; $0709
    inc de                                        ; $070A
    push hl                                       ; $070B
    push de                                       ; $070C
    pop hl                                        ; $070D
    pop de                                        ; $070E
    pop af                                        ; $070F
    ret nc                                        ; $0710

    pop af                                        ; $0711
    ldh [hRomBankShadow], a                       ; $0712
    ld [rROMB0], a                                ; $0714
    ret                                           ; $0717


jr_000_0718:
    call Vram_WaitHBlankLine                      ; $0718

jr_000_071b:
    ldh a, [rSTAT]                                ; $071B
    and $03                                       ; $071D
    jr nz, jr_000_071b                            ; $071F

    ld a, [de]                                    ; $0721
    ld [hl+], a                                   ; $0722
    inc de                                        ; $0723
    ld a, [de]                                    ; $0724
    ld [hl+], a                                   ; $0725
    inc de                                        ; $0726
    push hl                                       ; $0727
    push de                                       ; $0728
    pop hl                                        ; $0729
    pop de                                        ; $072A
    pop af                                        ; $072B
    ret nc                                        ; $072C

    pop af                                        ; $072D
    ldh [hRomBankShadow], a                       ; $072E
    ld [rROMB0], a                                ; $0730
    ret                                           ; $0733



; ================================================================================================================
; Unused_Vram_CopyFromBank_8
; An 8-bytes-per-HBlank variant of `Vram_CopyFromBank`, BC in bytes (divided by 8). No caller; kept as code,
; tagged unused. It steps the source with `inc e` inside each group of 8, so it needs a source aligned on 8 bytes. (I)
; -- cross-references, generated from the code --
; Calls: Vram_WaitHBlank, Vram_WaitHBlankLine
; Reads: hBankTmp, hRomBankShadow
; Writes: hBankTmp, hRomBankShadow
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: unreferenced; 8 bytes per window with page-wrapping source. Dead-code root: nothing calls it; assembled as code
; tagged unused (README 13.6).; L3 unref: no routine of this build names it; evidence I: the Japanese label
; Unused_Vram_CopyFromBank_8 (00:069F) is I; non-use cannot be proven, so the tag ...
Unused_Vram_CopyFromBank_8::
    ; A source in ROM: its bank, the old one kept.
    bit 7, h                                      ; $0734
    jr nz, jr_000_0747                            ; $0736

    ldh [hBankTmp], a                             ; $0738
    ldh a, [hRomBankShadow]                       ; $073A
    push af                                       ; $073C
    ldh a, [hBankTmp]                             ; $073D
    ldh [hRomBankShadow], a                       ; $073F
    ld [rROMB0], a                                ; $0741
    scf                                           ; $0744
    jr jr_000_074b                                ; $0745

    ; In save RAM: its bank.
jr_000_0747:
    ld [rRAMB], a                                 ; $0747
    and a                                         ; $074A

    ; The count in groups of eight bytes.
jr_000_074b:
    push af                                       ; $074B
    srl b                                         ; $074C
    rr c                                          ; $074E
    srl b                                         ; $0750
    rr c                                          ; $0752
    srl b                                         ; $0754
    rr c                                          ; $0756
    push de                                       ; $0758
    push hl                                       ; $0759
    pop de                                        ; $075A
    pop hl                                        ; $075B
    call Vram_WaitHBlank                          ; $075C

    ; Two bytes are read before the horizontal blank.
jr_000_075f:
    push bc                                       ; $075F
    ld a, [de]                                    ; $0760
    ld b, a                                       ; $0761
    inc e                                         ; $0762
    ld a, [de]                                    ; $0763
    ld c, a                                       ; $0764
    inc e                                         ; $0765
    call Vram_WaitHBlankLine                      ; $0766

jr_000_0769:
    ldh a, [rSTAT]                                ; $0769
    and $03                                       ; $076B
    jr nz, jr_000_0769                            ; $076D

    ; The eight bytes, in one horizontal blank.
    ld a, b                                       ; $076F
    ld [hl+], a                                   ; $0770
    ld a, c                                       ; $0771
    ld [hl+], a                                   ; $0772
    ld a, [de]                                    ; $0773
    ld [hl+], a                                   ; $0774
    inc e                                         ; $0775
    ld a, [de]                                    ; $0776
    ld [hl+], a                                   ; $0777
    inc e                                         ; $0778
    ld a, [de]                                    ; $0779
    ld [hl+], a                                   ; $077A
    inc e                                         ; $077B
    ld a, [de]                                    ; $077C
    ld [hl+], a                                   ; $077D
    inc e                                         ; $077E
    ld a, [de]                                    ; $077F
    ld [hl+], a                                   ; $0780
    inc e                                         ; $0781
    ld a, [de]                                    ; $0782
    ld [hl+], a                                   ; $0783

    ; The next group.
    inc de                                        ; $0784
    pop bc                                        ; $0785
    dec bc                                        ; $0786
    ld a, b                                       ; $0787
    or c                                          ; $0788
    jr nz, jr_000_075f                            ; $0789

    ; The old ROM bank.
    pop af                                        ; $078B
    ret nc                                        ; $078C

    pop af                                        ; $078D
    ldh [hRomBankShadow], a                       ; $078E
    ld [rROMB0], a                                ; $0790
    ret                                           ; $0793



; ================================================================================================================
; Vram_ClearSafe
; Clears BC bytes of VRAM at HL during display.
; -- cross-references, generated from the code --
; Called by: Mode0F_State09_EraseOne, Mode0F_State0A_EraseAll, Mode0F_State0E_CopyDo, PhotoPicker_ClearThumbSlot,
;     PhotoPicker_LoadPageThumbs, SpaceFever_ClearVramBlock
; Calls: Vram_WaitHBlank, Vram_WaitHBlankLine
; ================================================================================================================
; C: zero BC bytes of VRAM at HL
Vram_ClearSafe::
    call Vram_WaitHBlank                          ; $0794

    ; 8 bytes per HBlank: wait for the line to end, then for mode 0.
jr_000_0797:
    call Vram_WaitHBlankLine                      ; $0797

jr_000_079a:
    ldh a, [rSTAT]                                ; $079A
    and $03                                       ; $079C
    jr nz, jr_000_079a                            ; $079E

    ; 8 zeros, BC down by 8.
    xor a                                         ; $07A0
    ld [hl+], a                                   ; $07A1
    ld [hl+], a                                   ; $07A2
    ld [hl+], a                                   ; $07A3
    ld [hl+], a                                   ; $07A4
    ld [hl+], a                                   ; $07A5
    ld [hl+], a                                   ; $07A6
    ld [hl+], a                                   ; $07A7
    ld [hl+], a                                   ; $07A8
    dec bc                                        ; $07A9  8 bytes per HBlank window: BC must be a multiple of 8, or the count wraps and the loop does not end
    dec bc                                        ; $07AA
    dec bc                                        ; $07AB
    dec bc                                        ; $07AC
    dec bc                                        ; $07AD
    dec bc                                        ; $07AE
    dec bc                                        ; $07AF
    dec bc                                        ; $07B0
    ld a, b                                       ; $07B1
    or c                                          ; $07B2
    jr nz, jr_000_0797                            ; $07B3

    ret                                           ; $07B5



; ================================================================================================================
; Vram_FillFFSafe
; Fills BC bytes of VRAM at HL with $FF during display.
; -- cross-references, generated from the code --
; Called by: Map_SpiralWipeIn, ScrollEngine_DrawRowUp1, ScrollEngine_DrawRowUp2, Shoot_ClearVram8900,
;     Shoot_ClearVram8900Small, Shoot_ClearVram8B00
; Calls: Vram_WaitHBlank, Vram_WaitHBlankLine
; ================================================================================================================
; C: fill BC bytes of VRAM with $FF
Vram_FillFFSafe::
    call Vram_WaitHBlank                          ; $07B6

    ; 8 bytes per HBlank: wait for the line to end, then for mode 0.
jr_000_07b9:
    call Vram_WaitHBlankLine                      ; $07B9

jr_000_07bc:
    ldh a, [rSTAT]                                ; $07BC
    and $03                                       ; $07BE
    jr nz, jr_000_07bc                            ; $07C0

    ; 8 bytes of $FF, BC down by 8.
    ld a, $ff                                     ; $07C2
    ld [hl+], a                                   ; $07C4
    ld [hl+], a                                   ; $07C5
    ld [hl+], a                                   ; $07C6
    ld [hl+], a                                   ; $07C7
    ld [hl+], a                                   ; $07C8
    ld [hl+], a                                   ; $07C9
    ld [hl+], a                                   ; $07CA
    ld [hl+], a                                   ; $07CB
    dec bc                                        ; $07CC  8 bytes per window: BC must be a multiple of 8
    dec bc                                        ; $07CD
    dec bc                                        ; $07CE
    dec bc                                        ; $07CF
    dec bc                                        ; $07D0
    dec bc                                        ; $07D1
    dec bc                                        ; $07D2
    dec bc                                        ; $07D3
    ld a, b                                       ; $07D4
    or c                                          ; $07D5
    jr nz, jr_000_07b9                            ; $07D6

    ret                                           ; $07D8



; ================================================================================================================
; Vram_WriteByteSafe
; Writes A to the VRAM byte at HL after an HBlank sync.
; -- cross-references, generated from the code --
; Called by: Album_DrawChoiceMarker, AnimEd_Ctx0_Decor_RowLoop, AnimEd_Ctx1_Decor, AnimEd_Ctx2_Decor,
;     AnimEd_ExitCtx0_RowLoop, AnimEd_ExitCtx1, AnimEd_ExitCtx2, AnimEd_PutGridTile (+ 41 more)
; Calls: Vram_WaitHBlankLine
; ================================================================================================================
; C: A -> [HL] after an HBlank sync
Vram_WriteByteSafe::
    push af                                       ; $07D9
    call Vram_WaitHBlankLine                      ; $07DA

jr_000_07dd:
    ldh a, [rSTAT]                                ; $07DD
    and $03                                       ; $07DF
    jr nz, jr_000_07dd                            ; $07E1

    pop af                                        ; $07E3
    ld [hl], a                                    ; $07E4
    ret                                           ; $07E5



; ================================================================================================================
; Unused_Vram_OrByteSafe
; ORs A into the VRAM byte at HL during an HBlank. No caller; kept as code, tagged unused. (I)
; -- cross-references, generated from the code --
; Calls: Vram_WaitHBlank, Vram_WaitHBlankLine
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: unreferenced. Dead-code root: nothing calls it; assembled as code tagged unused (README 13.6).; L3 unref: no
; routine of this build names it; evidence I: the Japanese label Unused_Vram_OrByteSafe (00:0751) is I; non-use cannot
; be proven, so the tag stays I
Unused_Vram_OrByteSafe::
    push af                                       ; $07E6
    call Vram_WaitHBlank                          ; $07E7
    call Vram_WaitHBlankLine                      ; $07EA

jr_000_07ed:
    ldh a, [rSTAT]                                ; $07ED
    and $03                                       ; $07EF
    jr nz, jr_000_07ed                            ; $07F1

    pop af                                        ; $07F3
    or [hl]                                       ; $07F4
    ld [hl], a                                    ; $07F5
    ret                                           ; $07F6



; ================================================================================================================
; Unused_Vram_AndByteSafe
; ANDs A into the VRAM byte at HL during an HBlank. No caller; kept as code, tagged unused. (I)
; -- cross-references, generated from the code --
; Calls: Vram_WaitHBlank, Vram_WaitHBlankLine
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: unreferenced. Dead-code root: nothing calls it; assembled as code tagged unused (README 13.6).; L3 unref: no
; routine of this build names it; evidence I: the Japanese label Unused_Vram_AndByteSafe (00:0762) is I; non-use
; cannot be proven, so the tag stays I
Unused_Vram_AndByteSafe::
    push af                                       ; $07F7
    call Vram_WaitHBlank                          ; $07F8
    call Vram_WaitHBlankLine                      ; $07FB

jr_000_07fe:
    ldh a, [rSTAT]                                ; $07FE
    and $03                                       ; $0800
    jr nz, jr_000_07fe                            ; $0802

    pop af                                        ; $0804
    and [hl]                                      ; $0805
    ld [hl], a                                    ; $0806
    ret                                           ; $0807



; ================================================================================================================
; Unused_Vram_ReadByteSafe
; Reads the VRAM byte at HL during an HBlank. No caller; kept as code, tagged unused. (I)
; -- cross-references, generated from the code --
; Calls: Vram_WaitHBlank, Vram_WaitHBlankLine
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: unreferenced. Dead-code root: nothing calls it; assembled as code tagged unused (README 13.6).; L3 unref: no
; routine of this build names it; evidence I: the Japanese label Unused_Vram_ReadByteSafe (00:0773) is I; non-use
; cannot be proven, so the tag stays I
Unused_Vram_ReadByteSafe::
    call Vram_WaitHBlank                          ; $0808
    call Vram_WaitHBlankLine                      ; $080B

jr_000_080e:
    ldh a, [rSTAT]                                ; $080E
    and $03                                       ; $0810
    jr nz, jr_000_080e                            ; $0812

    ld a, [hl]                                    ; $0814
    ret                                           ; $0815



; ================================================================================================================
; Unused_Vram_CopyViaVBlank
; Copies BC bytes from HL (bank A) to DE through the VBlank copy request ($20 words per frame, fewer for the last
; chunk), waiting one frame per chunk. No caller; kept as code, tagged unused. The request it posts is the one
; `Irq_VBlank_CopyRequest` serves. (I)
; -- cross-references, generated from the code --
; Reads: hBankTmp, hCopyReqFlag, hCopyReqSrcDstCnt, hRomBankShadow
; Writes: hBankTmp, hCopyReqFlag, hCopyReqSrcDstCnt, hRomBankShadow
; Takes the address of: hCopyReqSrcDstCnt
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: unreferenced; posts the word-copy request in chunks and waits for each. Dead-code root: nothing calls it;
; assembled as code tagged unused (README 13.6).; L3 unref: no routine of this build names it; evidence I: the
; Japanese label Unused_Vram_CopyViaVBlank (00:0781) is I; non-use cannot be proven, ...
Unused_Vram_CopyViaVBlank::
    bit 7, h                                      ; $0816
    jr nz, jr_000_0829                            ; $0818

    ldh [hBankTmp], a                             ; $081A
    ldh a, [hRomBankShadow]                       ; $081C
    push af                                       ; $081E
    ldh a, [hBankTmp]                             ; $081F
    ldh [hRomBankShadow], a                       ; $0821
    ld [rROMB0], a                                ; $0823
    scf                                           ; $0826
    jr jr_000_082d                                ; $0827

jr_000_0829:
    ld [rRAMB], a                                 ; $0829
    and a                                         ; $082C

jr_000_082d:
    push af                                       ; $082D

    ; Post the request: source, destination, word count ($20, or the rest / 2 when fewer than $40 bytes are left).
jr_000_082e:
    ld a, h                                       ; $082E
    ldh [hCopyReqSrcDstCnt], a                    ; $082F
    ld a, l                                       ; $0831
    ldh [hCopyReqSrcDstCnt + $1], a               ; $0832
    ld a, d                                       ; $0834
    ldh [hCopyReqSrcDstCnt + $2], a               ; $0835
    ld a, e                                       ; $0837
    ldh [hCopyReqSrcDstCnt + $3], a               ; $0838
    ld a, $20                                     ; $083A
    ldh [hCopyReqSrcDstCnt + $4], a               ; $083C
    ld a, b                                       ; $083E
    and a                                         ; $083F
    jr nz, jr_000_084b                            ; $0840

    ld a, c                                       ; $0842
    cp $40                                        ; $0843
    jr nc, jr_000_084b                            ; $0845

    srl a                                         ; $0847
    ldh [hCopyReqSrcDstCnt + $4], a               ; $0849

    ; Raise the flag and wait for VBlank to serve it, then advance both pointers by the bytes copied.
jr_000_084b:
    ld a, $01                                     ; $084B
    ldh [hCopyReqFlag], a                         ; $084D
    push hl                                       ; $084F
    push de                                       ; $0850
    push bc                                       ; $0851

jr_000_0852:
    rst Rst08_WaitVBlank                          ; $0852
    ldh a, [hCopyReqFlag]                         ; $0853
    and a                                         ; $0855
    jr nz, jr_000_0852                            ; $0856

    pop bc                                        ; $0858
    ld hl, hCopyReqSrcDstCnt + $4                 ; $0859
    sla [hl]                                      ; $085C
    ld a, c                                       ; $085E
    sub [hl]                                      ; $085F
    ld c, a                                       ; $0860
    jr nc, jr_000_0864                            ; $0861

    dec b                                         ; $0863

jr_000_0864:
    pop de                                        ; $0864
    ldh a, [hCopyReqSrcDstCnt + $4]               ; $0865
    add e                                         ; $0867
    ld e, a                                       ; $0868
    jr nc, jr_000_086c                            ; $0869

    inc d                                         ; $086B

jr_000_086c:
    pop hl                                        ; $086C
    ldh a, [hCopyReqSrcDstCnt + $4]               ; $086D
    add l                                         ; $086F
    ld l, a                                       ; $0870
    jr nc, jr_000_0874                            ; $0871

    inc h                                         ; $0873

jr_000_0874:
    ld a, b                                       ; $0874
    or c                                          ; $0875
    jr nz, jr_000_082e                            ; $0876

    pop af                                        ; $0878
    ret nc                                        ; $0879

    pop af                                        ; $087A
    ldh [hRomBankShadow], a                       ; $087B
    ld [rROMB0], a                                ; $087D
    ret                                           ; $0880



; ================================================================================================================
; Irq_VBlank_CopyRequest
; In VBlank: runs the posted word-copy request ($FFCB-$FFCF).
; -- cross-references, generated from the code --
; Called by: Irq_VBlank
; Reads: hCopyReqFlag, hCopyReqSrcDstCnt
; Writes: hCopyReqFlag
; ================================================================================================================
; C: executes the word-copy request at $FFCB-$FFCF
Irq_VBlank_CopyRequest::
    ldh a, [hCopyReqFlag]                         ; $0881
    and a                                         ; $0883
    ret z                                         ; $0884

    ; Source, destination and word count from the request, copy, clear the flag (the poster waits for it).
    ldh a, [hCopyReqSrcDstCnt]                    ; $0885
    ld h, a                                       ; $0887
    ldh a, [hCopyReqSrcDstCnt + $1]               ; $0888
    ld l, a                                       ; $088A
    ldh a, [hCopyReqSrcDstCnt + $2]               ; $088B
    ld d, a                                       ; $088D
    ldh a, [hCopyReqSrcDstCnt + $3]               ; $088E
    ld e, a                                       ; $0890
    ldh a, [hCopyReqSrcDstCnt + $4]               ; $0891
    ld c, a                                       ; $0893

jr_000_0894:
    ld a, [hl+]                                   ; $0894
    ld [de], a                                    ; $0895
    inc de                                        ; $0896
    ld a, [hl+]                                   ; $0897
    ld [de], a                                    ; $0898
    inc de                                        ; $0899
    dec c                                         ; $089A
    jr nz, jr_000_0894                            ; $089B

    xor a                                         ; $089D
    ldh [hCopyReqFlag], a                         ; $089E
    ret                                           ; $08A0



; ================================================================================================================
; Vram_FillViaVBlank
; Posts a zero-fill request for VBlank, in chunks, and waits for each.
; -- cross-references, generated from the code --
; Called by: LinkPick_ClearThumbSlot, LinkPick_LoadPageThumbs
; Reads: hBankTmp, hFillReqFlag, hFillReqWords, hRomBankShadow
; Writes: hBankTmp, hFillReqDst, hFillReqFlag, hFillReqWords, hRomBankShadow
; Takes the address of: hFillReqWords
; ================================================================================================================
; C: posts the zero-fill request in chunks
Vram_FillViaVBlank::
    bit 7, h                                      ; $08A1
    jr nz, jr_000_08b4                            ; $08A3

    ldh [hBankTmp], a                             ; $08A5
    ldh a, [hRomBankShadow]                       ; $08A7
    push af                                       ; $08A9
    ldh a, [hBankTmp]                             ; $08AA
    ldh [hRomBankShadow], a                       ; $08AC
    ld [rROMB0], a                                ; $08AE
    scf                                           ; $08B1
    jr jr_000_08b8                                ; $08B2

jr_000_08b4:
    ld [rRAMB], a                                 ; $08B4
    and a                                         ; $08B7

jr_000_08b8:
    push af                                       ; $08B8

    ; Post a zero-fill of $20 words (or the rest / 2), wait for VBlank to serve it, advance; until BC bytes are done.
    ; The bank mapped first does not matter for a fill (kept from the copy routine it was made from) (I).
jr_000_08b9:
    ld a, h                                       ; $08B9
    ldh [hFillReqDst], a                          ; $08BA
    ld a, l                                       ; $08BC
    ldh [hFillReqDst + $1], a                     ; $08BD
    ld a, $20                                     ; $08BF
    ldh [hFillReqWords], a                        ; $08C1
    ld a, b                                       ; $08C3
    and a                                         ; $08C4
    jr nz, jr_000_08d0                            ; $08C5

    ld a, c                                       ; $08C7
    cp $40                                        ; $08C8
    jr nc, jr_000_08d0                            ; $08CA

    srl a                                         ; $08CC
    ldh [hFillReqWords], a                        ; $08CE

jr_000_08d0:
    ld a, $01                                     ; $08D0
    ldh [hFillReqFlag], a                         ; $08D2
    push hl                                       ; $08D4
    push bc                                       ; $08D5

jr_000_08d6:
    rst Rst08_WaitVBlank                          ; $08D6
    ldh a, [hFillReqFlag]                         ; $08D7
    and a                                         ; $08D9
    jr nz, jr_000_08d6                            ; $08DA

    pop bc                                        ; $08DC
    ld hl, hFillReqWords                          ; $08DD
    sla [hl]                                      ; $08E0
    ld a, c                                       ; $08E2
    sub [hl]                                      ; $08E3
    ld c, a                                       ; $08E4
    jr nc, jr_000_08e8                            ; $08E5

    dec b                                         ; $08E7

jr_000_08e8:
    pop hl                                        ; $08E8
    ldh a, [hFillReqWords]                        ; $08E9
    add l                                         ; $08EB
    ld l, a                                       ; $08EC
    jr nc, jr_000_08f0                            ; $08ED

    inc h                                         ; $08EF

jr_000_08f0:
    ld a, b                                       ; $08F0
    or c                                          ; $08F1
    jr nz, jr_000_08b9                            ; $08F2

    pop af                                        ; $08F4
    ret nc                                        ; $08F5

    pop af                                        ; $08F6
    ldh [hRomBankShadow], a                       ; $08F7
    ld [rROMB0], a                                ; $08F9
    ret                                           ; $08FC



; ================================================================================================================
; Irq_VBlank_FillRequest
; In VBlank: runs the posted zero-fill request ($FFD1-$FFD4).
; -- cross-references, generated from the code --
; Called by: Irq_VBlank
; Reads: hFillReqDst, hFillReqFlag, hFillReqWords
; Writes: hFillReqFlag
; ================================================================================================================
; C: executes the zero-fill request at $FFD1-$FFD4
Irq_VBlank_FillRequest::
    ; No request posted: nothing to do.
    ldh a, [hFillReqFlag]                         ; $08FD
    and a                                         ; $08FF
    ret z                                         ; $0900

    ldh a, [hFillReqDst]                          ; $0901
    ld h, a                                       ; $0903
    ldh a, [hFillReqDst + $1]                     ; $0904
    ld l, a                                       ; $0906
    ldh a, [hFillReqWords]                        ; $0907
    ld c, a                                       ; $0909
    xor a                                         ; $090A

    ; Two zeros per count: the length is in words.
jr_000_090b:
    ld [hl+], a                                   ; $090B
    ld [hl+], a                                   ; $090C
    dec c                                         ; $090D
    jr nz, jr_000_090b                            ; $090E

    ; Request done: the flag is cleared for the next one.
    xor a                                         ; $0910
    ldh [hFillReqFlag], a                         ; $0911
    ret                                           ; $0913



; ================================================================================================================
; Vram_ClearBgMap0
; Fills the background map $9800-$9BFF with $FF.
; -- cross-references, generated from the code --
; Called by: Boot_ColdStart, Boot_SoftReset
; ================================================================================================================
; C: fills $9800-$9BFF with $FF
Vram_ClearBgMap0::
    ld a, $ff                                     ; $0914
    ld hl, $9800                                  ; $0916

jr_000_0919:
    ld [hl+], a                                   ; $0919
    bit 2, h                                      ; $091A  stops when HL reaches $9C00
    jr z, jr_000_0919                             ; $091C

    ret                                           ; $091E



; ================================================================================================================
; Vram_ClearBgMap1
; Fills the background map $9C00-$9FFF with $FF.
; -- cross-references, generated from the code --
; Called by: Boot_ColdStart, Boot_SoftReset
; ================================================================================================================
; C: fills $9C00-$9FFF with $FF
Vram_ClearBgMap1::
    ld a, $ff                                     ; $091F
    ld hl, $9c00                                  ; $0921

jr_000_0924:
    ld [hl+], a                                   ; $0924
    bit 5, h                                      ; $0925  stops when HL reaches $A000
    jr z, jr_000_0924                             ; $0927

    ret                                           ; $0929



; ================================================================================================================
; Oam_ClearShadow
; Fills the 160-byte OAM shadow with $F0 (all sprites off screen) and resets the OAM cursor.
; -- cross-references, generated from the code --
; Called by: Album_LoadBorderScreen, Album_LoadSliderScreen, Album_ShowPageScreen, Album_ShowPageScreenB,
;     Boot_ColdStart, Boot_SoftReset, CommentEditor_Sub2_Edit, LinkPick_Navigate (+ 77 more)
; Writes: hOamCursor
; Takes the address of: wOamShadow
; ================================================================================================================
; C: all 160 bytes = $F0 and cursor 0
Oam_ClearShadow::
    ld hl, wOamShadow                             ; $092A
    ld b, $a0                                     ; $092D
    ld a, $f0                                     ; $092F  Y = $F0: below the screen, the sprite is hidden

jr_000_0931:
    ld [hl+], a                                   ; $0931
    dec b                                         ; $0932
    jr nz, jr_000_0931                            ; $0933

    xor a                                         ; $0935
    ldh [hOamCursor], a                           ; $0936
    ret                                           ; $0938



; ================================================================================================================
; Oam_HideUnused
; Hides the unused tail of the OAM shadow (after the cursor) and resets the cursor; called each frame by the main
; loop.
; -- cross-references, generated from the code --
; Called by: AnimEd_CoroYield, AnimEd_CoroYield_B, AnimEd_RangeConfirmAnim, AnimEd_StartExitTransition,
;     AnimEd_WindowSlideIn_Resume, AnimEd_WindowSlideOut_Resume, Ball_MenuBlinkSelection, BorderPicker_SlideToNext
;     (+ 64 more)
; Reads: hOamCursor
; Writes: hOamCursor
; Takes the address of: wOamShadow
; ================================================================================================================
; C: hides the unused tail of the OAM shadow and resets the cursor
Oam_HideUnused::
    ldh a, [hOamCursor]                           ; $0939
    cp $a0                                        ; $093B
    jr nc, jr_000_094c                            ; $093D

    ; From the cursor to the end of the 160 bytes: Y = $F0; then the cursor back to 0 for the next frame's sprites.
    ld l, a                                       ; $093F
    ld h, HIGH(wOamShadow)                        ; $0940
    cpl                                           ; $0942
    add $a1                                       ; $0943
    ld b, a                                       ; $0945
    ld a, $f0                                     ; $0946

jr_000_0948:
    ld [hl+], a                                   ; $0948
    dec b                                         ; $0949
    jr nz, jr_000_0948                            ; $094A

jr_000_094c:
    xor a                                         ; $094C
    ldh [hOamCursor], a                           ; $094D
    ret                                           ; $094F



; ================================================================================================================
; Far_Jump
; Jumps to HL in ROM bank A.
; -- cross-references, generated from the code --
; Called by: Boot_ColdStart, Boot_SoftReset
; Writes: hRomBankShadow
; ================================================================================================================
; C: A = bank; jp HL
Far_Jump::
    ldh [hRomBankShadow], a                       ; $0950
    ld [rROMB0], a                                ; $0952
    jp hl                                         ; $0955



; ================================================================================================================
; Far_Call
; Calls HL in ROM bank A, passing `hFarcallAArg` as A; the callee returns through `Far_Call_Return`.
; -- cross-references, generated from the code --
; Reads: hBankTmp, hFarcallAArg, hRomBankShadow
; Writes: hBankTmp, hRomBankShadow
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: A = bank; HL = routine; $FF9E passed as A
Far_Call::
    ; Push the caller's bank, map bank A, load A from `hFarcallAArg` and jump: the callee ends with `jp
    ; Far_Call_Return`.
    ldh [hBankTmp], a                             ; $0956
    ldh a, [hRomBankShadow]                       ; $0958
    push af                                       ; $095A
    ldh a, [hBankTmp]                             ; $095B
    ldh [hRomBankShadow], a                       ; $095D
    ld [rROMB0], a                                ; $095F
    ldh a, [hFarcallAArg]                         ; $0962
    jp hl                                         ; $0964



; ================================================================================================================
; Far_Call_Return
; Restores the caller's ROM bank and returns.
; -- cross-references, generated from the code --
; Jumped to from: Album_LoadThumbPage_Far, Boot_EraseAllPrompt_Far_Validate, Border_FillPrintSource,
;     Border_LoadMap_LcdOff, Border_LoadMap_Safe, BorderPicker_Substate0_Init, BorderPicker_Substate1_Browse,
;     BorderPicker_Substate2_Exit (+ 82 more)
; Writes: hRomBankShadow
; ================================================================================================================
; C: restores the caller's bank (return address pushed by Far_Call)
Far_Call_Return::
    push af                                       ; $0965
    push hl                                       ; $0966
    ld hl, sp+$05                                 ; $0967  the saved bank, under the two pushes
    ld a, [hl]                                    ; $0969
    ldh [hRomBankShadow], a                       ; $096A
    ld [rROMB0], a                                ; $096C
    pop hl                                        ; $096F
    pop af                                        ; $0970
    inc sp                                        ; $0971  drop the saved bank word: return to the far call's caller with its A and HL
    inc sp                                        ; $0972
    ret                                           ; $0973



; ================================================================================================================
; Wait_Frames
; Waits BC frames (rst $08).
; -- cross-references, generated from the code --
; Called by: Credits_PageA_FadeIn, Credits_PageA_FadeOut, Credits_PageB_FadeIn, Credits_PageB_FadeOut,
;     DjPrint_WaitDone, HotSpotFx_03_Negative, HotSpotFx_04_WhiteFlash, Kb_Page2_PressBirthDate_ToSave (+ 30 more)
; ================================================================================================================
; C: BC frames via rst 08
Wait_Frames::
    push bc                                       ; $0974
    rst Rst08_WaitVBlank                          ; $0975  one frame (returns at once with the LCD off: then BC is not a time)
    pop bc                                        ; $0976
    dec bc                                        ; $0977
    ld a, c                                       ; $0978
    or b                                          ; $0979
    jr nz, Wait_Frames                            ; $097A

    ret                                           ; $097C



; ================================================================================================================
; Delay_Frames_Busy
; A busy wait of about BC frames (for use without interrupts).
; -- cross-references, generated from the code --
; Called by: Boot_ColdStart, Boot_SoftReset, Mode0E_LeaveToLinkMenu, Sgb_MaskCancel, Sgb_MaskFreeze,
;     Sgb_SendInitSequence, Sgb_SendVramTransfer
; ================================================================================================================
; C: BC x about one frame busy-wait
Delay_Frames_Busy::
    ld de, $06d6                                  ; $097D  $06D6 loops of the inner wait, about one frame

    ; The inner loop is one frame long, counted in CPU cycles, not in VBlanks.
jr_000_0980:
    nop                                           ; $0980
    nop                                           ; $0981
    nop                                           ; $0982
    dec de                                        ; $0983
    ld a, d                                       ; $0984
    or e                                          ; $0985
    jr nz, jr_000_0980                            ; $0986

    dec bc                                        ; $0988
    ld a, b                                       ; $0989
    or c                                          ; $098A
    jr nz, Delay_Frames_Busy                      ; $098B

    ret                                           ; $098D



; ================================================================================================================
; Rng_Next
; The next random byte: a subtractive generator after Knuth (TAOCP 3.2.2, the ran3 of Numerical Recipes): a table
; of 55 values below `wRngModulus` (255, set at boot), read in order and refilled by `Rng_Refill` every 55 calls.
; The refill is flawed (see `Rng_Refill`): the numbers repeat every 55 calls except in two places (docs/16
; §16.24). Out: A. Keeps BC, DE, HL.
; -- cross-references, generated from the code --
; Called by: Compose_DrawJitter, DjSnd_ModulateSoundI, DjSnd_ModulateSoundII, Link_DrawAbortJitter,
;     MainMenu_TransitionToLowerPage, Mode01_State00_Intro, Mode01_State09_RunInit, Mode01_State0B_RunEnd (+ 32
;     more)
; Calls: Rng_Refill
; Reads: wRngIndex
; Writes: wRngIndex
; Takes the address of: wRngTable
; ================================================================================================================
; C: next byte of the 55-byte subtractive generator
Rng_Next::
    push bc                                       ; $098E
    push de                                       ; $098F
    push hl                                       ; $0990
    ld a, [wRngIndex]                             ; $0991
    ld c, a                                       ; $0994
    ld b, $00                                     ; $0995
    inc a                                         ; $0997
    cp $37                                        ; $0998  55 values used: refill the table

    ; The table of 55 values is used up: refill it and restart at its first value.
    jr nz, jr_000_09a3                            ; $099A

    call Rng_Refill                               ; $099C
    xor a                                         ; $099F
    ld bc, $0000                                  ; $09A0

    ; The value at the index.
jr_000_09a3:
    ld [wRngIndex], a                             ; $09A3
    ld hl, wRngTable                              ; $09A6
    add hl, bc                                    ; $09A9
    ld a, [hl]                                    ; $09AA
    pop hl                                        ; $09AB
    pop de                                        ; $09AC
    pop bc                                        ; $09AD
    ret                                           ; $09AE



; ================================================================================================================
; Rng_Init
; Seeds the generator's table from the seed byte in SRAM ($AFFF), as in Knuth's ran3, and stores a new seed back.
; In: `wRngModulus` set (255).
; -- cross-references, generated from the code --
; Called by: Boot_ColdStart, Boot_SoftReset
; Calls: Rng_Next, Rng_Refill
; Reads: wRngModulus, wRngSeedTmp
; Writes: wRngSeedTmp, wRngTable
; Takes the address of: wRngTable
; ================================================================================================================
; C: fills the 55-byte table from SRAM $AFFF seed and stores a new seed back
Rng_Init::
    ; The seed: the byte at SRAM bank 1 $AFFF, reduced below the modulus; it goes in entry 54.
    ld a, [wRngModulus]                           ; $09AF
    ld d, a                                       ; $09B2
    ld a, $01                                     ; $09B3
    ld [rRAMB], a                                 ; $09B5
    ld a, [$afff]                                 ; $09B8

jr_000_09bb:
    cp d                                          ; $09BB
    jr c, jr_000_09c1                             ; $09BC

    sub d                                         ; $09BE
    jr jr_000_09bb                                ; $09BF

jr_000_09c1:
    ld [wRngSeedTmp], a                           ; $09C1
    ld [wRngTable + $36], a                       ; $09C4

    ; Knuth's initialisation: entries `Rng_InitOrder` get 1, then each next value is the previous one subtracted from
    ; the one before (mod m); then three refills (which, with the flawed `Rng_Refill`, mix only two entries).
    ld e, $01                                     ; $09C7
    ld hl, Rng_InitOrder                          ; $09C9
    ld a, $36                                     ; $09CC

jr_000_09ce:
    push af                                       ; $09CE
    ld c, [hl]                                    ; $09CF
    inc hl                                        ; $09D0
    ld b, $00                                     ; $09D1
    push hl                                       ; $09D3
    ld hl, wRngTable                              ; $09D4
    add hl, bc                                    ; $09D7
    ld [hl], e                                    ; $09D8
    ld a, [wRngSeedTmp]                           ; $09D9
    sub e                                         ; $09DC
    jr nc, jr_000_09e0                            ; $09DD

    add d                                         ; $09DF

jr_000_09e0:
    ld e, a                                       ; $09E0
    ld a, [hl]                                    ; $09E1
    ld [wRngSeedTmp], a                           ; $09E2
    pop hl                                        ; $09E5
    pop af                                        ; $09E6
    dec a                                         ; $09E7
    jr nz, jr_000_09ce                            ; $09E8

    call Rng_Refill                               ; $09EA
    call Rng_Refill                               ; $09ED
    call Rng_Refill                               ; $09F0

    ; Store the next random byte as the next boot's seed ($AFFF, SRAM writes on for it): the sequence differs at every
    ; power-on.
    push af                                       ; $09F3
    ld a, $0a                                     ; $09F4
    ld [rRAMG], a                                 ; $09F6
    pop af                                        ; $09F9
    ld a, $01                                     ; $09FA
    ld [rRAMB], a                                 ; $09FC
    call Rng_Next                                 ; $09FF
    ld [$afff], a                                 ; $0A02
    push af                                       ; $0A05
    xor a                                         ; $0A06
    ld [rRAMG], a                                 ; $0A07
    pop af                                        ; $0A0A
    ret                                           ; $0A0B



; ================================================================================================================
; Rng_InitOrder
; -- cross-references, generated from the code --
; Data: 54 bytes
; Address taken by: Rng_Init
; ================================================================================================================
; C: 54-byte index order used by Rng_Init
Rng_InitOrder::
    db $14, $29, $07, $1c, $31, $0f, $24, $02, $17, $2c, $0a, $1f, $34, $12, $27, $05
    db $1a, $2f, $0d, $22, $00, $15, $2a, $08, $1d, $32, $10, $25, $03, $18, $2d, $0b
    db $20, $35, $13, $28, $06, $1b, $30, $0e, $23, $01, $16, $2b, $09, $1e, $33, $11
    db $26, $04, $19, $2e, $0c, $21


; ================================================================================================================
; Rng_Refill
; Meant as one pass of Knuth's recurrence a[k] = a[k] - a[k + 31] (mod m) over the 55-byte table, in two runs (24,
; then 31 entries) so the indices wrap. Flaw: neither loop advances BC or HL, so only entries 0 (24 times) and $18
; (31 times) change; the other 53 keep their seeded values (docs/16 §16.24, docs/02).
; -- cross-references, generated from the code --
; Called by: Rng_Init, Rng_Next
; Reads: wRngModulus
; Takes the address of: wRngTable
; ================================================================================================================
; C: one pass of the subtractive recurrence over the table
Rng_Refill::
    ; Run 1: a[0] -= a[31], 24 times (BC and HL are never incremented).
    ld a, [wRngModulus]                           ; $0A42
    ld d, a                                       ; $0A45
    ld bc, wRngTable                              ; $0A46
    ld hl, wRngTable + $1f                        ; $0A49
    ld e, $18                                     ; $0A4C

jr_000_0a4e:
    ld a, [bc]                                    ; $0A4E
    sub [hl]                                      ; $0A4F
    jr nc, jr_000_0a53                            ; $0A50

    add d                                         ; $0A52

jr_000_0a53:
    ld [bc], a                                    ; $0A53
    dec e                                         ; $0A54
    jr nz, jr_000_0a4e                            ; $0A55

    ; Run 2: a[$18] -= a[0], 31 times.
    ld bc, wRngTable + $18                        ; $0A57
    ld hl, wRngTable                              ; $0A5A
    ld e, $1f                                     ; $0A5D

jr_000_0a5f:
    ld a, [bc]                                    ; $0A5F
    sub [hl]                                      ; $0A60
    jr nc, jr_000_0a64                            ; $0A61

    add d                                         ; $0A63

jr_000_0a64:
    ld [bc], a                                    ; $0A64
    dec e                                         ; $0A65
    jr nz, jr_000_0a5f                            ; $0A66

    ret                                           ; $0A68



; ================================================================================================================
; Rng_Scaled
; A = n (0-31): returns a random value 0 to n - 1 (floor of `Rng_Next` x n / 256).
; -- cross-references, generated from the code --
; Called by: AnimEd_ShuffleList, Mode0D_State06_PlayInit, SlidePlay_ShowNext
; Calls: Math_MulAL, Rng_Next
; ================================================================================================================
; C: A = n (0-31): returns floor(Rng_Next x n / 256), i.e. a random value 0..n-1; builds L = n x 8 from
; Rng_Scaled_Mul8Tbl, multiplies with Math_MulAL and shifts H right 3 times; n >= 32 reads past the table
Rng_Scaled::
    ; `Rng_Scaled_Mul8Tbl` gives 8 x n, so that a table read replaces the shifts.
    push bc                                       ; $0A69
    push hl                                       ; $0A6A
    ld c, a                                       ; $0A6B
    ld b, $00                                     ; $0A6C
    ld hl, Rng_Scaled_Mul8Tbl                     ; $0A6E  L = 8 n from the table
    add hl, bc                                    ; $0A71
    ld l, [hl]                                    ; $0A72
    call Rng_Next                                 ; $0A73

    ; (8n x random) / 8, high byte: n x random / 256.
    call Math_MulAL                               ; $0A76
    srl h                                         ; $0A79  H / 8: (random x 8 n / 256) / 8 = random x n / 256
    srl h                                         ; $0A7B
    srl h                                         ; $0A7D
    ld a, h                                       ; $0A7F
    pop hl                                        ; $0A80
    pop bc                                        ; $0A81
    ret                                           ; $0A82



; ================================================================================================================
; Rng_Scaled_Mul8Tbl
; -- cross-references, generated from the code --
; Data: 32 bytes
; Shown on: mode $0D state $06 (Slide-show hub; options and auto-play viewer - play init), mode $0D state $07
;     (Slide-show hub; options and auto-play viewer - play), mode $12 state $1F (Slide-show / animation editor -
;     sort dialog close)
; Address taken by: Rng_Scaled
; ================================================================================================================
; C: 32 entries n x 8 ($00 $08 ... $F8), read by Rng_Scaled as L for Math_MulAL (the multiplier n x 8 is shifted back
; by the 3 srl h)
Rng_Scaled_Mul8Tbl::
    db $00, $08, $10, $18, $20, $28, $30, $38, $40, $48, $50, $58, $60, $68, $70, $78
    db $80, $88, $90, $98, $a0, $a8, $b0, $b8, $c0, $c8, $d0, $d8, $e0, $e8, $f0, $f8


; ================================================================================================================
; Joy_Read
; Reads the joypad: the keys held, newly pressed, released, with auto-repeat, and the sticky presses the main loop
; clears.
; -- cross-references, generated from the code --
; Called by: Boot_EraseAllPrompt_Far, Irq_VBlank
; Reads: hKeyRepeatDelay, hKeyRepeatPeriod, hKeysHeld, hKeysNew, hKeysNewRepeat
; Writes: hKeyRepeatCounter, hKeysHeld, hKeysNew, hKeysNewRepeat, hKeysPrev, hKeysReleased
; Takes the address of: hKeyRepeatCounter, hKeysHeld, hKeysHeldSticky, hKeysPrev
; ================================================================================================================
; C: reads the pad; keys_held / new / released / repeat / sticky
Joy_Read::
    ; The D-pad (read twice to let the lines settle), then the buttons (read six times): bits 7-4 D-pad (Down, Up,
    ; Left, Right), 3-0 buttons (Start, Select, B, A); 1 = pressed after the `cpl`.
    ld a, P1F_GET_DPAD                            ; $0AA3
    ldh [rP1], a                                  ; $0AA5
    ldh a, [rP1]                                  ; $0AA7
    ldh a, [rP1]                                  ; $0AA9
    and $0f                                       ; $0AAB
    swap a                                        ; $0AAD
    ld b, a                                       ; $0AAF
    ld a, P1F_GET_NONE                            ; $0AB0
    ldh [rP1], a                                  ; $0AB2
    ld a, P1F_GET_BTN                             ; $0AB4
    ldh [rP1], a                                  ; $0AB6
    ldh a, [rP1]                                  ; $0AB8
    ldh a, [rP1]                                  ; $0ABA
    ldh a, [rP1]                                  ; $0ABC
    ldh a, [rP1]                                  ; $0ABE
    ldh a, [rP1]                                  ; $0AC0
    ldh a, [rP1]                                  ; $0AC2
    and $0f                                       ; $0AC4
    or b                                          ; $0AC6
    cpl                                           ; $0AC7
    ldh [hKeysHeld], a                            ; $0AC8
    ld a, P1F_GET_NONE                            ; $0ACA
    ldh [rP1], a                                  ; $0ACC

    ; New presses (held now, not before) and releases (held before, not now).
    ldh a, [hKeysHeld]                            ; $0ACE
    ld hl, hKeysPrev                              ; $0AD0
    xor [hl]                                      ; $0AD3
    push af                                       ; $0AD4
    ld hl, hKeysHeld                              ; $0AD5
    and [hl]                                      ; $0AD8
    ldh [hKeysNew], a                             ; $0AD9
    ldh [hKeysNewRepeat], a                       ; $0ADB
    pop af                                        ; $0ADD
    ld hl, hKeysPrev                              ; $0ADE
    and [hl]                                      ; $0AE1
    ldh [hKeysReleased], a                        ; $0AE2

    ; Auto-repeat: a key held unchanged counts `hKeyRepeatCounter` down; at 0 it is new again in `hKeysNewRepeat` and
    ; the counter reloads with the period; a change reloads the delay.
    ldh a, [hKeysHeld]                            ; $0AE4
    and a                                         ; $0AE6
    jr z, jr_000_0aff                             ; $0AE7

    ld hl, hKeysPrev                              ; $0AE9
    cp [hl]                                       ; $0AEC
    jr nz, jr_000_0aff                            ; $0AED

    ld hl, hKeyRepeatCounter                      ; $0AEF
    dec [hl]                                      ; $0AF2
    jr nz, jr_000_0b03                            ; $0AF3

    ldh a, [hKeysHeld]                            ; $0AF5
    ldh [hKeysNewRepeat], a                       ; $0AF7
    ldh a, [hKeyRepeatPeriod]                     ; $0AF9
    ldh [hKeyRepeatCounter], a                    ; $0AFB
    jr jr_000_0b03                                ; $0AFD

jr_000_0aff:
    ldh a, [hKeyRepeatDelay]                      ; $0AFF
    ldh [hKeyRepeatCounter], a                    ; $0B01

    ; OR the keys (held, new, new with repeat) into the sticky copies `hKeysHeldSticky`, `hKeysNewSticky`,
    ; `hKeysRepeatSticky`: this runs in every VBlank, and a pass of the main loop can last several frames (a capture,
    ; a print), so a press between two passes is kept until `Joy_ClearSticky`.
jr_000_0b03:
    ldh a, [hKeysHeld]                            ; $0B03
    ldh [hKeysPrev], a                            ; $0B05
    ld hl, hKeysHeldSticky                        ; $0B07
    ldh a, [hKeysHeld]                            ; $0B0A
    or [hl]                                       ; $0B0C
    ld [hl+], a                                   ; $0B0D
    ldh a, [hKeysNew]                             ; $0B0E
    or [hl]                                       ; $0B10
    ld [hl+], a                                   ; $0B11
    ldh a, [hKeysNewRepeat]                       ; $0B12
    or [hl]                                       ; $0B14
    ld [hl+], a                                   ; $0B15
    ret                                           ; $0B16



; ================================================================================================================
; Joy_ClearSticky
; Clears `hKeysHeldSticky`, `hKeysNewSticky` and `hKeysRepeatSticky`; called by `Main_Loop` after each pass of the
; mode code.
; -- cross-references, generated from the code --
; Called by: Main_Loop
; Takes the address of: hKeysHeldSticky
; ================================================================================================================
; C
Joy_ClearSticky::
    ld hl, hKeysHeldSticky                        ; $0B17
    xor a                                         ; $0B1A
    ld [hl+], a                                   ; $0B1B
    ld [hl+], a                                   ; $0B1C
    ld [hl], a                                    ; $0B1D
    ret                                           ; $0B1E



; ================================================================================================================
; Vq_Push
; Queues a stream of VRAM writes (format in `Vq_RunStream`) for the next VBlank. In: BC = stream address, A = its
; ROM bank. The queue `wVramQueue` is a 256-byte ring of 4-byte entries ($FF, address low, high, bank), ended by a
; 0 marker. With the LCD off the stream runs at once.
; -- cross-references, generated from the code --
; Called by: BorderPicker_AnimateIcon, Mode1D_AdvanceProgress, WildFramePicker_AnimateIcon
; Calls: Vq_Process
; Reads: wVqWriteIdx
; Writes: wVqWriteIdx
; Takes the address of: wVqWriteIdx, wVramQueue
; ================================================================================================================
; C: queues a block (BC = data pointer
Vq_Push::
    ; Entry at `wVqWriteIdx`: $FF, C, B, bank, then 0 marks the end of the queue (overwritten by the next push).
    push af                                       ; $0B1F
    ld hl, wVqWriteIdx                            ; $0B20
    ld l, [hl]                                    ; $0B23
    ld h, HIGH(wVramQueue)                        ; $0B24
    ld a, $ff                                     ; $0B26
    ld [hl], a                                    ; $0B28
    inc l                                         ; $0B29
    pop af                                        ; $0B2A
    ld [hl], c                                    ; $0B2B
    inc l                                         ; $0B2C
    ld [hl], b                                    ; $0B2D
    inc l                                         ; $0B2E
    ld [hl], a                                    ; $0B2F
    inc l                                         ; $0B30
    xor a                                         ; $0B31
    ld [hl], a                                    ; $0B32
    ld a, [wVqWriteIdx]                           ; $0B33
    add $04                                       ; $0B36
    ld [wVqWriteIdx], a                           ; $0B38

    ; LCD off: run the queue now, with the VBlank interrupt masked so `Irq_VBlank` cannot run it at the same time.
    ldh a, [rLCDC]                                ; $0B3B
    bit 7, a                                      ; $0B3D
    ret nz                                        ; $0B3F

    ldh a, [rIE]                                  ; $0B40
    push af                                       ; $0B42
    res 0, a                                      ; $0B43
    ldh [rIE], a                                  ; $0B45
    call Vq_Process                               ; $0B47
    pop af                                        ; $0B4A
    ldh [rIE], a                                  ; $0B4B
    ret                                           ; $0B4D



; ================================================================================================================
; Vq_Process
; Runs the queued streams from `wVqReadIdx` up to the 0 marker, switching to each stream's bank, and moves
; `wVqReadIdx` there. Called from `Irq_VBlank` and by `Vq_Push` with the LCD off.
; -- cross-references, generated from the code --
; Called by: Irq_VBlank, Vq_Push
; Calls: Vq_RunStream
; Reads: hRomBankShadow, wVqWriteIdx
; Writes: hRomBankShadow, wVqReadIdx
; Takes the address of: wVqReadIdx, wVramQueue
; ================================================================================================================
; C: VBlank: runs queued blocks
Vq_Process::
    ld a, [wVqWriteIdx]                           ; $0B4E
    ld hl, wVqReadIdx                             ; $0B51
    cp [hl]                                       ; $0B54
    ret z                                         ; $0B55

    ld l, [hl]                                    ; $0B56
    ld h, HIGH(wVramQueue)                        ; $0B57

    ; Each entry: marker (0 = end), stream address, bank; the current bank is restored after each.
jr_000_0b59:
    ld a, [hl]                                    ; $0B59
    and a                                         ; $0B5A
    jr z, jr_000_0b77                             ; $0B5B

    inc l                                         ; $0B5D
    ld e, [hl]                                    ; $0B5E
    inc l                                         ; $0B5F
    ld d, [hl]                                    ; $0B60
    inc l                                         ; $0B61
    ldh a, [hRomBankShadow]                       ; $0B62
    push af                                       ; $0B64
    ld a, [hl]                                    ; $0B65
    ldh [hRomBankShadow], a                       ; $0B66
    ld [rROMB0], a                                ; $0B68
    inc l                                         ; $0B6B
    call Vq_RunStream                             ; $0B6C
    pop af                                        ; $0B6F
    ldh [hRomBankShadow], a                       ; $0B70
    ld [rROMB0], a                                ; $0B72
    jr jr_000_0b59                                ; $0B75

jr_000_0b77:
    ld a, l                                       ; $0B77
    ld [wVqReadIdx], a                            ; $0B78
    ret                                           ; $0B7B



; ================================================================================================================
; Vq_RunStream
; Writes one stream to VRAM. Records: destination address (high byte first), a control byte, data; a 0 where the
; next high byte would be ends the stream. Control bits 7-6: 00 copy n bytes, 01 fill n bytes with one byte, 10
; copy n bytes down a column (step 32, a BG map column), 11 fill n bytes of a column; bits 5-0 = n (0 gives 256).
; VBlank interrupt masked while it runs.
; -- cross-references, generated from the code --
; Called by: Vq_Process
; ================================================================================================================
; C: decodes one stream: dest hi/lo + control (bit7 column step
Vq_RunStream::
    ldh a, [rIE]                                  ; $0B7C
    push af                                       ; $0B7E
    res 0, a                                      ; $0B7F
    ldh [rIE], a                                  ; $0B81
    push hl                                       ; $0B83

    ; Destination (big-endian) and control byte.
jr_000_0b84:
    ld a, [de]                                    ; $0B84
    ld h, a                                       ; $0B85
    inc de                                        ; $0B86
    ld a, [de]                                    ; $0B87
    ld l, a                                       ; $0B88
    inc de                                        ; $0B89
    ld a, [de]                                    ; $0B8A
    inc de                                        ; $0B8B
    bit 7, a                                      ; $0B8C
    jr nz, jr_000_0baa                            ; $0B8E

    bit 6, a                                      ; $0B90
    jr nz, jr_000_0b9f                            ; $0B92

    and $3f                                       ; $0B94  00: copy n bytes
    ld b, a                                       ; $0B96

jr_000_0b97:
    ld a, [de]                                    ; $0B97
    ld [hl+], a                                   ; $0B98
    inc de                                        ; $0B99
    dec b                                         ; $0B9A
    jr nz, jr_000_0b97                            ; $0B9B

    jr jr_000_0bcc                                ; $0B9D

jr_000_0b9f:
    and $3f                                       ; $0B9F  01: fill n bytes with the next byte
    ld b, a                                       ; $0BA1
    ld a, [de]                                    ; $0BA2

jr_000_0ba3:
    ld [hl+], a                                   ; $0BA3
    dec b                                         ; $0BA4
    jr nz, jr_000_0ba3                            ; $0BA5

    inc de                                        ; $0BA7
    jr jr_000_0bcc                                ; $0BA8

jr_000_0baa:
    bit 6, a                                      ; $0BAA
    jr nz, jr_000_0bbe                            ; $0BAC

    and $3f                                       ; $0BAE  10: copy n bytes down a column
    ld bc, $0020                                  ; $0BB0

jr_000_0bb3:
    push af                                       ; $0BB3
    ld a, [de]                                    ; $0BB4
    ld [hl], a                                    ; $0BB5
    inc de                                        ; $0BB6
    add hl, bc                                    ; $0BB7
    pop af                                        ; $0BB8
    dec a                                         ; $0BB9
    jr nz, jr_000_0bb3                            ; $0BBA

    jr jr_000_0bcc                                ; $0BBC

jr_000_0bbe:
    and $3f                                       ; $0BBE  11: fill n bytes of a column
    ld bc, $0020                                  ; $0BC0

jr_000_0bc3:
    push af                                       ; $0BC3
    ld a, [de]                                    ; $0BC4
    ld [hl], a                                    ; $0BC5
    add hl, bc                                    ; $0BC6
    pop af                                        ; $0BC7
    dec a                                         ; $0BC8
    jr nz, jr_000_0bc3                            ; $0BC9

    inc de                                        ; $0BCB

jr_000_0bcc:
    ld a, [de]                                    ; $0BCC  0: end of the stream
    and a                                         ; $0BCD
    jr nz, jr_000_0b84                            ; $0BCE

    pop hl                                        ; $0BD0
    pop af                                        ; $0BD1
    ldh [rIE], a                                  ; $0BD2
    ret                                           ; $0BD4



; ================================================================================================================
; Stat_00_None
; STAT interrupt handlers: Jp Irq_Stat_Exit.
; -- cross-references, generated from the code --
; Listed in: Irq_Stat_HandlerTable
; ================================================================================================================
; C: jp Irq_Stat_Exit
Stat_00_None::
    jp Irq_Stat_Exit                              ; $0BD5



; ================================================================================================================
; Stat_01_TileDataToggle
; STAT interrupt handlers: Flips LCDC bit 4 (BG tile data $8000/$8800) at the split line.
; -- cross-references, generated from the code --
; Reads: hLcdcShadow
; Takes the address of: hSplit1Latch
; Listed in: Irq_Stat_HandlerTable
; ================================================================================================================
; C: flips LCDC bit 4 (BG tile data $8000/$8800) at the split line
Stat_01_TileDataToggle::
    ; Acts only on lines split1 to split1 + 3, then waits for HBlank (STAT mode 0) before writing LCDC with bit 4
    ; flipped.
    ld hl, hSplit1Latch                           ; $0BD8
    ld c, [hl]                                    ; $0BDB
    ldh a, [rLY]                                  ; $0BDC
    cp c                                          ; $0BDE
    jp c, Irq_Stat_Exit                           ; $0BDF

    inc c                                         ; $0BE2
    inc c                                         ; $0BE3
    inc c                                         ; $0BE4
    inc c                                         ; $0BE5
    cp c                                          ; $0BE6
    jp nc, Irq_Stat_Exit                          ; $0BE7

    ld hl, $ff41                                  ; $0BEA

jr_000_0bed:
    ld a, [hl]                                    ; $0BED
    and $03                                       ; $0BEE
    jr nz, jr_000_0bed                            ; $0BF0

    ldh a, [hLcdcShadow]                          ; $0BF2
    xor $10                                       ; $0BF4
    ldh [rLCDC], a                                ; $0BF6
    jp Irq_Stat_Exit                              ; $0BF8



; ================================================================================================================
; Stat_02_ScrollOneBand
; STAT interrupt handlers: Loads SCX/SCY of band 1 at the split line.
; -- cross-references, generated from the code --
; Reads: hScxBand1, hScyBand1
; Takes the address of: hSplit1Latch
; Listed in: Irq_Stat_HandlerTable
; ================================================================================================================
; C: loads SCX/SCY of band 1 at the split line
Stat_02_ScrollOneBand::
    ; At line split1: wait for HBlank, then load the band-1 scroll.
    ld hl, hSplit1Latch                           ; $0BFB
    ldh a, [rLY]                                  ; $0BFE
    cp [hl]                                       ; $0C00
    jp nz, Irq_Stat_Exit                          ; $0C01

    ldh a, [hScxBand1]                            ; $0C04
    ld b, a                                       ; $0C06
    ldh a, [hScyBand1]                            ; $0C07
    ld c, a                                       ; $0C09
    ld hl, $ff41                                  ; $0C0A

jr_000_0c0d:
    ld a, [hl]                                    ; $0C0D
    and $03                                       ; $0C0E
    jr nz, jr_000_0c0d                            ; $0C10

    ld a, b                                       ; $0C12
    ldh [rSCX], a                                 ; $0C13
    ld a, c                                       ; $0C15
    ldh [rSCY], a                                 ; $0C16
    jp Irq_Stat_Exit                              ; $0C18



; ================================================================================================================
; Stat_03_ScrollTwoBands_Map1
; STAT interrupt handlers: Band 2 switches the BG map to $9C00 (LCDC bit 3).
; -- cross-references, generated from the code --
; Reads: hLcdcShadow, hScxBand1Latch, hScxBand2Latch, hScyBand1Latch, hScyBand2Latch, hSplit2Latch
; Takes the address of: hSplit1Latch, hSplit2Latch
; Listed in: Irq_Stat_HandlerTable
; ================================================================================================================
; C: band 2 switches the BG map to $9C00 (LCDC bit 3)
Stat_03_ScrollTwoBands_Map1::
    ; Line split1: band-1 scroll and BG map $9C00 at HBlank, then LYC = split2 for the second interrupt.
    ld hl, hSplit1Latch                           ; $0C1B
    ldh a, [rLY]                                  ; $0C1E
    cp [hl]                                       ; $0C20
    jr nz, jr_000_0c46                            ; $0C21

    ldh a, [hScxBand1Latch]                       ; $0C23
    ld b, a                                       ; $0C25
    ldh a, [hScyBand1Latch]                       ; $0C26
    ld c, a                                       ; $0C28
    ldh a, [hLcdcShadow]                          ; $0C29
    set 3, a                                      ; $0C2B
    ld e, a                                       ; $0C2D
    ld hl, $ff41                                  ; $0C2E

jr_000_0c31:
    ld a, [hl]                                    ; $0C31
    and $03                                       ; $0C32
    jr nz, jr_000_0c31                            ; $0C34

    ld a, b                                       ; $0C36
    ldh [rSCX], a                                 ; $0C37
    ld a, c                                       ; $0C39
    ldh [rSCY], a                                 ; $0C3A
    ld a, e                                       ; $0C3C
    ldh [rLCDC], a                                ; $0C3D
    ldh a, [hSplit2Latch]                         ; $0C3F
    ldh [rLYC], a                                 ; $0C41
    jp Irq_Stat_Exit                              ; $0C43


    ; Line split2: band-2 scroll and LCDC back to its shadow at HBlank.
jr_000_0c46:
    ld hl, hSplit2Latch                           ; $0C46
    ldh a, [rLY]                                  ; $0C49
    cp [hl]                                       ; $0C4B
    jp nz, Irq_Stat_Exit                          ; $0C4C

    ldh a, [hScxBand2Latch]                       ; $0C4F
    ld b, a                                       ; $0C51
    ldh a, [hScyBand2Latch]                       ; $0C52
    ld c, a                                       ; $0C54
    ldh a, [hLcdcShadow]                          ; $0C55
    ld e, a                                       ; $0C57
    ld hl, $ff41                                  ; $0C58

jr_000_0c5b:
    ld a, [hl]                                    ; $0C5B
    and $03                                       ; $0C5C
    jr nz, jr_000_0c5b                            ; $0C5E

    ld a, b                                       ; $0C60
    ldh [rSCX], a                                 ; $0C61
    ld a, c                                       ; $0C63
    ldh [rSCY], a                                 ; $0C64
    ld a, e                                       ; $0C66
    ldh [rLCDC], a                                ; $0C67
    jp Irq_Stat_Exit                              ; $0C69



; ================================================================================================================
; Stat_04_WindowOff
; STAT interrupt handlers: LCDC bit 5 off and WX=$A5 at the split line.
; -- cross-references, generated from the code --
; Reads: hLcdcShadow
; Takes the address of: hSplit1Latch
; Listed in: Irq_Stat_HandlerTable
; ================================================================================================================
; C: LCDC bit 5 off and WX=$A5 at the split line
Stat_04_WindowOff::
    ; At line split1: window off (LCDC bit 5) and WX = $A5, off screen.
    ld hl, hSplit1Latch                           ; $0C6C
    ldh a, [rLY]                                  ; $0C6F
    cp [hl]                                       ; $0C71
    jp nz, Irq_Stat_Exit                          ; $0C72

    ld hl, $ff41                                  ; $0C75

jr_000_0c78:
    ld a, [hl]                                    ; $0C78
    and $03                                       ; $0C79
    jr nz, jr_000_0c78                            ; $0C7B

    ldh a, [hLcdcShadow]                          ; $0C7D
    res 5, a                                      ; $0C7F
    ldh [rLCDC], a                                ; $0C81
    ld a, $a5                                     ; $0C83
    ldh [rWX], a                                  ; $0C85
    jp Irq_Stat_Exit                              ; $0C87



; ================================================================================================================
; Stat_05_ScrollTwoBands_Split67
; STAT interrupt handlers: Second split fixed at LY=$67 with BG map $9C00.
; -- cross-references, generated from the code --
; Reads: hLcdcShadow, hScxBand1, hScxBand2, hScyBand1, hScyBand2
; Takes the address of: hSplit1Latch
; Listed in: Irq_Stat_HandlerTable
; ================================================================================================================
; C: second split fixed at LY=$67 with BG map $9C00
Stat_05_ScrollTwoBands_Split67::
    ; Line split1: band-1 scroll, then LYC = $67 (line 103).
    ld hl, hSplit1Latch                           ; $0C8A
    ldh a, [rLY]                                  ; $0C8D
    cp [hl]                                       ; $0C8F
    jr nz, jr_000_0cad                            ; $0C90

    ldh a, [hScxBand1]                            ; $0C92
    ld b, a                                       ; $0C94
    ldh a, [hScyBand1]                            ; $0C95
    ld c, a                                       ; $0C97
    ld hl, $ff41                                  ; $0C98

jr_000_0c9b:
    ld a, [hl]                                    ; $0C9B
    and $03                                       ; $0C9C
    jr nz, jr_000_0c9b                            ; $0C9E

    ld a, b                                       ; $0CA0
    ldh [rSCX], a                                 ; $0CA1
    ld a, c                                       ; $0CA3
    ldh [rSCY], a                                 ; $0CA4
    ld a, $67                                     ; $0CA6
    ldh [rLYC], a                                 ; $0CA8
    jp Irq_Stat_Exit                              ; $0CAA


    ; Line $67: band-2 scroll and BG map $9C00.
jr_000_0cad:
    ldh a, [rLY]                                  ; $0CAD
    cp $67                                        ; $0CAF
    jp nz, Irq_Stat_Exit                          ; $0CB1

    ldh a, [hScxBand2]                            ; $0CB4
    ld b, a                                       ; $0CB6
    ldh a, [hScyBand2]                            ; $0CB7
    ld c, a                                       ; $0CB9
    ldh a, [hLcdcShadow]                          ; $0CBA
    set 3, a                                      ; $0CBC
    ld e, a                                       ; $0CBE
    ld hl, $ff41                                  ; $0CBF

jr_000_0cc2:
    ld a, [hl]                                    ; $0CC2
    and $03                                       ; $0CC3
    jr nz, jr_000_0cc2                            ; $0CC5

    ld a, b                                       ; $0CC7
    ldh [rSCX], a                                 ; $0CC8
    ld a, c                                       ; $0CCA
    ldh [rSCY], a                                 ; $0CCB
    ld a, e                                       ; $0CCD
    ldh [rLCDC], a                                ; $0CCE
    jp Irq_Stat_Exit                              ; $0CD0



; ================================================================================================================
; Stat_06_ThreeBands
; STAT interrupt handlers: Splits at the latch line then LY=$4F then LY=$67.
; -- cross-references, generated from the code --
; Reads: hLcdcShadow, hScxBand1Latch, hScxBand2Latch, hScyBand1Latch, hScyBand2Latch
; Takes the address of: hSplit1Latch
; Listed in: Irq_Stat_HandlerTable
; ================================================================================================================
; C: splits at the latch line then LY=$4F then LY=$67
Stat_06_ThreeBands::
    ; Line split1: band-1 scroll, then LYC = $4F (line 79).
    ld hl, hSplit1Latch                           ; $0CD3
    ldh a, [rLY]                                  ; $0CD6
    cp [hl]                                       ; $0CD8
    jr nz, jr_000_0cf6                            ; $0CD9

    ldh a, [hScxBand1Latch]                       ; $0CDB
    ld b, a                                       ; $0CDD
    ldh a, [hScyBand1Latch]                       ; $0CDE
    ld c, a                                       ; $0CE0
    ld hl, $ff41                                  ; $0CE1

jr_000_0ce4:
    ld a, [hl]                                    ; $0CE4
    and $03                                       ; $0CE5
    jr nz, jr_000_0ce4                            ; $0CE7

    ld a, b                                       ; $0CE9
    ldh [rSCX], a                                 ; $0CEA
    ld a, c                                       ; $0CEC
    ldh [rSCY], a                                 ; $0CED
    ld a, $4f                                     ; $0CEF
    ldh [rLYC], a                                 ; $0CF1
    jp Irq_Stat_Exit                              ; $0CF3


    ; Line $4F: band-2 scroll, BG map $9C00 and tile data $8000, then LYC = $67.
jr_000_0cf6:
    ldh a, [rLY]                                  ; $0CF6
    cp $4f                                        ; $0CF8
    jr nz, jr_000_0d21                            ; $0CFA

    ldh a, [hScxBand2Latch]                       ; $0CFC
    ld b, a                                       ; $0CFE
    ldh a, [hScyBand2Latch]                       ; $0CFF
    ld c, a                                       ; $0D01
    ldh a, [hLcdcShadow]                          ; $0D02
    set 3, a                                      ; $0D04
    set 4, a                                      ; $0D06
    ld e, a                                       ; $0D08
    ld hl, $ff41                                  ; $0D09

jr_000_0d0c:
    ld a, [hl]                                    ; $0D0C
    and $03                                       ; $0D0D
    jr nz, jr_000_0d0c                            ; $0D0F

    ld a, b                                       ; $0D11
    ldh [rSCX], a                                 ; $0D12
    ld a, c                                       ; $0D14
    ldh [rSCY], a                                 ; $0D15
    ld a, e                                       ; $0D17
    ldh [rLCDC], a                                ; $0D18
    ld a, $67                                     ; $0D1A
    ldh [rLYC], a                                 ; $0D1C
    jp Irq_Stat_Exit                              ; $0D1E


    ; Line $67: SCX = 0, SCY = $30 (fixed).
jr_000_0d21:
    ldh a, [rLY]                                  ; $0D21
    cp $67                                        ; $0D23
    jp nz, Irq_Stat_Exit                          ; $0D25

    ld bc, $0030                                  ; $0D28
    ld hl, $ff41                                  ; $0D2B

jr_000_0d2e:
    ld a, [hl]                                    ; $0D2E
    and $03                                       ; $0D2F
    jr nz, jr_000_0d2e                            ; $0D31

    ld a, b                                       ; $0D33
    ldh [rSCX], a                                 ; $0D34
    ld a, c                                       ; $0D36
    ldh [rSCY], a                                 ; $0D37
    jp Irq_Stat_Exit                              ; $0D39



; ================================================================================================================
; Stat_07_ScrollTwoBands_Map1b
; STAT interrupt handlers: Like 03 with the second split from split2_latch.
; -- cross-references, generated from the code --
; Reads: hLcdcShadow, hScxBand1Latch, hScxBand2Latch, hScyBand1Latch, hScyBand2Latch, hSplit2Latch
; Takes the address of: hSplit1Latch, hSplit2Latch
; Listed in: Irq_Stat_HandlerTable
; ================================================================================================================
; C: like 03 with the second split from split2_latch
Stat_07_ScrollTwoBands_Map1b::
    ; Line split1: band-1 scroll (map unchanged), then LYC = split2.
    ld hl, hSplit1Latch                           ; $0D3C
    ldh a, [rLY]                                  ; $0D3F
    cp [hl]                                       ; $0D41
    jr nz, jr_000_0d5f                            ; $0D42

    ldh a, [hScxBand1Latch]                       ; $0D44
    ld b, a                                       ; $0D46
    ldh a, [hScyBand1Latch]                       ; $0D47
    ld c, a                                       ; $0D49
    ld hl, $ff41                                  ; $0D4A

jr_000_0d4d:
    ld a, [hl]                                    ; $0D4D
    and $03                                       ; $0D4E
    jr nz, jr_000_0d4d                            ; $0D50

    ld a, b                                       ; $0D52
    ldh [rSCX], a                                 ; $0D53
    ld a, c                                       ; $0D55
    ldh [rSCY], a                                 ; $0D56
    ldh a, [hSplit2Latch]                         ; $0D58
    ldh [rLYC], a                                 ; $0D5A
    jp Irq_Stat_Exit                              ; $0D5C


    ; Line split2: band-2 scroll and BG map $9C00.
jr_000_0d5f:
    ld hl, hSplit2Latch                           ; $0D5F
    ldh a, [rLY]                                  ; $0D62
    cp [hl]                                       ; $0D64
    jp nz, Irq_Stat_Exit                          ; $0D65

    ldh a, [hScxBand2Latch]                       ; $0D68
    ld b, a                                       ; $0D6A
    ldh a, [hScyBand2Latch]                       ; $0D6B
    ld c, a                                       ; $0D6D
    ldh a, [hLcdcShadow]                          ; $0D6E
    set 3, a                                      ; $0D70
    ld e, a                                       ; $0D72
    ld hl, $ff41                                  ; $0D73

jr_000_0d76:
    ld a, [hl]                                    ; $0D76
    and $03                                       ; $0D77
    jr nz, jr_000_0d76                            ; $0D79

    ld a, b                                       ; $0D7B
    ldh [rSCX], a                                 ; $0D7C
    ld a, c                                       ; $0D7E
    ldh [rSCY], a                                 ; $0D7F
    ld a, e                                       ; $0D81
    ldh [rLCDC], a                                ; $0D82
    jp Irq_Stat_Exit                              ; $0D84



; ================================================================================================================
; Joy_DpadBitToIndex
; A = keys (`Joy_Read` layout): returns 1 Left, 2 Right, 3 Up, 4 Down for the first of bits 5, 4, 6, 7 set, else
; 0.
; -- cross-references, generated from the code --
; Called by: Stamp_PaletteInput
; ================================================================================================================
; C: returns 1/2/3/4 for the first set of bits 5/4/6/7 (left right up down). L3 pass: executed in BGB in 2 replay(s)
; of the organic corpus, modes 11 (roms/jp_rev_a/experiments/l3_names/)
Joy_DpadBitToIndex::
    ; Left first, then Right, Up, Down: with two directions held the first test wins.
    bit 5, a                                      ; $0D87
    jr z, jr_000_0d8e                             ; $0D89

    ld a, $01                                     ; $0D8B
    ret                                           ; $0D8D


jr_000_0d8e:
    bit 4, a                                      ; $0D8E
    jr z, jr_000_0d95                             ; $0D90

    ld a, $02                                     ; $0D92
    ret                                           ; $0D94


jr_000_0d95:
    bit 6, a                                      ; $0D95
    jr z, jr_000_0d9c                             ; $0D97

    ld a, $03                                     ; $0D99
    ret                                           ; $0D9B


jr_000_0d9c:
    bit 7, a                                      ; $0D9C
    jr z, jr_000_0da3                             ; $0D9E

    ld a, $04                                     ; $0DA0
    ret                                           ; $0DA2


jr_000_0da3:
    xor a                                         ; $0DA3
    ret                                           ; $0DA4



; ================================================================================================================
; Pal_AllWhite
; Sets the three palette shadows (BGP, OBP0, OBP1) to 0: all white.
; -- cross-references, generated from the code --
; Called by: Boot_EraseAllPrompt_Far, Mode08_CreditsReal, Mode08_State15_CreditsSheriffBonus,
;     Mode08_State16_CreditsScroll, Mode0E_State00_Init, Mode19_State00_CopyrightScreens,
;     Mode1F_State08_EditPagesSetup, Parlor_ScreenOn
; Writes: hBgpShadow, hObp0Shadow, hObp1Shadow
; ================================================================================================================
; C: BGP/OBP0/OBP1 shadows = 0
Pal_AllWhite::
    xor a                                         ; $0DA5
    ldh [hBgpShadow], a                           ; $0DA6
    ldh [hObp0Shadow], a                          ; $0DA8
    ldh [hObp1Shadow], a                          ; $0DAA
    ret                                           ; $0DAC



; ================================================================================================================
; Pal_FadeIn
; Fades BGP, OBP0, OBP1 from white to `wPaletteTarget` in 3 steps, 2 frames apart. For each 2-bit shade s of the
; target: step 1 gives 1 where s = 3, step 2 adds s >> 1, step 3 adds 1 where s > 0; so 3 goes 1, 2, 3, 2 goes 0,
; 1, 2, 1 goes 0, 0, 1 (no carry between fields).
; -- cross-references, generated from the code --
; Called by: Boot_EraseAllPrompt_Far, BorderPicker_Substate0_Init, Cam_CalibSanityCheck, Cam_FactoryCalibration,
;     CommentEditor_Sub0_Init, Link_ShowScreenA, Link_ShowScreenB, LinkPick_Substate0_Init (+ 70 more)
; Calls: Wait_Frames
; Takes the address of: hBgpShadow, wPaletteTarget
; ================================================================================================================
; C: 3 steps (2 frames each) from white to palette_target
Pal_FadeIn::
    ld hl, hBgpShadow                             ; $0DAD
    ld de, wPaletteTarget                         ; $0DB0
    ld b, $03                                     ; $0DB3

    ; Step 1: (s & 1) & (s >> 1) per field.
jr_000_0db5:
    ld a, [de]                                    ; $0DB5
    and $55                                       ; $0DB6
    ld c, a                                       ; $0DB8
    ld a, [de]                                    ; $0DB9
    and $aa                                       ; $0DBA
    srl a                                         ; $0DBC
    and c                                         ; $0DBE
    ld [hl+], a                                   ; $0DBF
    inc de                                        ; $0DC0
    dec b                                         ; $0DC1
    jr nz, jr_000_0db5                            ; $0DC2

    ld bc, $0002                                  ; $0DC4
    call Wait_Frames                              ; $0DC7
    ld hl, hBgpShadow                             ; $0DCA
    ld de, wPaletteTarget                         ; $0DCD
    ld b, $03                                     ; $0DD0

    ; Step 2: + (s >> 1).
jr_000_0dd2:
    ld a, [de]                                    ; $0DD2
    and $aa                                       ; $0DD3
    srl a                                         ; $0DD5
    add [hl]                                      ; $0DD7
    ld [hl+], a                                   ; $0DD8
    inc de                                        ; $0DD9
    dec b                                         ; $0DDA
    jr nz, jr_000_0dd2                            ; $0DDB

    ld bc, $0002                                  ; $0DDD
    call Wait_Frames                              ; $0DE0
    ld hl, hBgpShadow                             ; $0DE3
    ld de, wPaletteTarget                         ; $0DE6
    ld b, $03                                     ; $0DE9

    ; Step 3: + ((s & 1) | (s >> 1)): the target.
jr_000_0deb:
    ld a, [de]                                    ; $0DEB
    and $55                                       ; $0DEC
    ld c, a                                       ; $0DEE
    ld a, [de]                                    ; $0DEF
    and $aa                                       ; $0DF0
    srl a                                         ; $0DF2
    or c                                          ; $0DF4
    add [hl]                                      ; $0DF5
    ld [hl+], a                                   ; $0DF6
    inc de                                        ; $0DF7
    dec b                                         ; $0DF8
    jr nz, jr_000_0deb                            ; $0DF9

    ld bc, $0002                                  ; $0DFB
    call Wait_Frames                              ; $0DFE
    ret                                           ; $0E01



; ================================================================================================================
; Pal_FadeOut
; Fades BGP, OBP0, OBP1 to white: 3 steps 2 frames apart, each taking 1 from every non-zero 2-bit shade (no borrow
; between fields), then all three to 0 and 2 more frames.
; -- cross-references, generated from the code --
; Called by: Mode08_State16_CreditsScroll, Mode13_State02_Start, Mode1D_State06_LoadWaitScreen,
;     Mode20_State05_PlayDemo
; Calls: Wait_Frames
; Takes the address of: hBgpShadow
; ================================================================================================================
; C: 3 steps down to 0
Pal_FadeOut::
    ld hl, hBgpShadow                             ; $0E02
    ld b, $03                                     ; $0E05

jr_000_0e07:
    push bc                                       ; $0E07
    push hl                                       ; $0E08
    ld b, $03                                     ; $0E09

    ; Per palette: x - ((x & $55) | ((x & $AA) >> 1)), i.e. 1 off each non-zero field.
jr_000_0e0b:
    ld a, [hl]                                    ; $0E0B
    and $55                                       ; $0E0C
    ld c, a                                       ; $0E0E
    ld a, [hl]                                    ; $0E0F
    and $aa                                       ; $0E10
    srl a                                         ; $0E12
    or c                                          ; $0E14
    cpl                                           ; $0E15
    inc a                                         ; $0E16
    add [hl]                                      ; $0E17
    ld [hl+], a                                   ; $0E18
    dec b                                         ; $0E19
    jr nz, jr_000_0e0b                            ; $0E1A

    ld bc, $0002                                  ; $0E1C
    call Wait_Frames                              ; $0E1F
    pop hl                                        ; $0E22
    pop bc                                        ; $0E23
    dec b                                         ; $0E24
    jr nz, jr_000_0e07                            ; $0E25

    xor a                                         ; $0E27
    ld hl, hBgpShadow                             ; $0E28
    ld [hl+], a                                   ; $0E2B
    ld [hl+], a                                   ; $0E2C
    ld [hl], a                                    ; $0E2D
    ld bc, $0002                                  ; $0E2E
    call Wait_Frames                              ; $0E31
    ret                                           ; $0E34



; ================================================================================================================
; Map_SpiralWipeIn
; The SHOOT parlor's wipe in: blanks the BG map with tile $FF (`Gfx_WipeTile`, copied to $8FF0), sets BGP from
; `wPaletteTarget`, then copies a 32-wide map from ROM cell by cell in a spiral from the centre (map row 9, column
; 8) outwards: right 3, up 1, left 4, down 2, right 5... until a left run of 20; a frame wait every 8 cells, 4
; frames at the end. In: A = bank, HL = source map (same 32-byte rows as $9800).
; -- cross-references, generated from the code --
; Called by: Parlor_SpiralWipeIn
; Calls: Vram_CopyFromBank, Vram_FillFFSafe
; Reads: hBankTmp, hRomBankShadow, wPaletteTarget
; Writes: hBankTmp, hBgpShadow, hRomBankShadow
; ================================================================================================================
; C: draws a BG map (HL. L3 pass: executed in BGB in 89 replay(s) of the organic corpus, modes 01
; (roms/jp_rev_a/experiments/l3_names/)
Map_SpiralWipeIn::
    ; The blank tile, then the whole map filled with it.
    push af                                       ; $0E35
    push hl                                       ; $0E36
    ld a, $00                                     ; $0E37
    ld hl, Gfx_WipeTile                           ; $0E39
    ld de, $8ff0                                  ; $0E3C
    ld bc, $0010                                  ; $0E3F
    call Vram_CopyFromBank                        ; $0E42
    ld a, $00                                     ; $0E45
    ld hl, $9800                                  ; $0E47
    ld bc, $0400                                  ; $0E4A
    call Vram_FillFFSafe                          ; $0E4D

    ; The palette can come back now: the screen shows nothing but the blank tile.
    ld a, [wPaletteTarget]                        ; $0E50
    ldh [hBgpShadow], a                           ; $0E53
    pop hl                                        ; $0E55
    pop af                                        ; $0E56
    ldh [hBankTmp], a                             ; $0E57

    ; The map's ROM bank, the caller's on the stack.
    ldh a, [hRomBankShadow]                       ; $0E59
    push af                                       ; $0E5B
    ldh a, [hBankTmp]                             ; $0E5C
    ldh [hRomBankShadow], a                       ; $0E5E
    ld [rROMB0], a                                ; $0E60

    ; The start cell (row 9, column 8) and the first run lengths: 3 across, 1 up or down.
    ld de, $0128                                  ; $0E63
    ld bc, $0301                                  ; $0E66


; ================================================================================================================
; Map_SpiralWipeIn_CellLoop
; The per-cell loop of the spiral wipe: writes one map byte through the safe VRAM write.
; -- cross-references, generated from the code --
; Calls: Vram_WriteByteSafe, Wait_Frames
; Writes: hRomBankShadow
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: per-cell loop top of the spiral wipe: writes one map byte through Vram_WriteByteSafe, waits a frame every 8th
; cell (branch target; code read)
Map_SpiralWipeIn_CellLoop::
    ; Right B cells (DE + 1 each).
    push bc                                       ; $0E69

jr_000_0e6a:
    push bc                                       ; $0E6A
    push de                                       ; $0E6B
    push hl                                       ; $0E6C
    add hl, de                                    ; $0E6D
    ld a, [hl]                                    ; $0E6E
    ld hl, $9800                                  ; $0E6F
    add hl, de                                    ; $0E72
    call Vram_WriteByteSafe                       ; $0E73
    ld a, b                                       ; $0E76
    and $07                                       ; $0E77
    jr nz, jr_000_0e7c                            ; $0E79

    rst Rst08_WaitVBlank                          ; $0E7B

jr_000_0e7c:
    pop hl                                        ; $0E7C
    pop de                                        ; $0E7D
    pop bc                                        ; $0E7E
    inc de                                        ; $0E7F
    dec b                                         ; $0E80
    jr nz, jr_000_0e6a                            ; $0E81

    ; B + 1; up C cells (DE - 32 each).
    pop bc                                        ; $0E83
    inc b                                         ; $0E84
    push bc                                       ; $0E85

jr_000_0e86:
    push bc                                       ; $0E86
    push de                                       ; $0E87
    push hl                                       ; $0E88
    add hl, de                                    ; $0E89
    ld a, [hl]                                    ; $0E8A
    ld hl, $9800                                  ; $0E8B
    add hl, de                                    ; $0E8E
    call Vram_WriteByteSafe                       ; $0E8F
    ld a, c                                       ; $0E92
    and $07                                       ; $0E93
    jr nz, jr_000_0e98                            ; $0E95

    rst Rst08_WaitVBlank                          ; $0E97

jr_000_0e98:
    pop hl                                        ; $0E98
    pop de                                        ; $0E99
    pop bc                                        ; $0E9A
    ld a, e                                       ; $0E9B
    add $e0                                       ; $0E9C
    ld e, a                                       ; $0E9E
    ld a, d                                       ; $0E9F
    adc $ff                                       ; $0EA0
    ld d, a                                       ; $0EA2
    dec c                                         ; $0EA3
    jr nz, jr_000_0e86                            ; $0EA4

    ; C + 1; left B cells.
    pop bc                                        ; $0EA6
    inc c                                         ; $0EA7
    push bc                                       ; $0EA8

jr_000_0ea9:
    push bc                                       ; $0EA9
    push de                                       ; $0EAA
    push hl                                       ; $0EAB
    add hl, de                                    ; $0EAC
    ld a, [hl]                                    ; $0EAD
    ld hl, $9800                                  ; $0EAE
    add hl, de                                    ; $0EB1
    call Vram_WriteByteSafe                       ; $0EB2
    ld a, b                                       ; $0EB5
    and $07                                       ; $0EB6
    jr nz, jr_000_0ebb                            ; $0EB8

    rst Rst08_WaitVBlank                          ; $0EBA

jr_000_0ebb:
    pop hl                                        ; $0EBB
    pop de                                        ; $0EBC
    pop bc                                        ; $0EBD
    dec de                                        ; $0EBE
    dec b                                         ; $0EBF
    jr nz, jr_000_0ea9                            ; $0EC0

    ; B + 1; done when it reaches 21. Else down C cells, C + 1, and around again.
    pop bc                                        ; $0EC2
    inc b                                         ; $0EC3
    ld a, b                                       ; $0EC4
    cp $15                                        ; $0EC5
    jr z, jr_000_0eef                             ; $0EC7

    push bc                                       ; $0EC9

jr_000_0eca:
    push bc                                       ; $0ECA
    push de                                       ; $0ECB
    push hl                                       ; $0ECC
    add hl, de                                    ; $0ECD
    ld a, [hl]                                    ; $0ECE
    ld hl, $9800                                  ; $0ECF
    add hl, de                                    ; $0ED2
    call Vram_WriteByteSafe                       ; $0ED3
    ld a, c                                       ; $0ED6
    and $07                                       ; $0ED7
    jr nz, jr_000_0edc                            ; $0ED9

    rst Rst08_WaitVBlank                          ; $0EDB

jr_000_0edc:
    pop hl                                        ; $0EDC
    pop de                                        ; $0EDD
    pop bc                                        ; $0EDE
    ld a, e                                       ; $0EDF
    add $20                                       ; $0EE0
    ld e, a                                       ; $0EE2
    ld a, d                                       ; $0EE3
    adc $00                                       ; $0EE4
    ld d, a                                       ; $0EE6
    dec c                                         ; $0EE7
    jr nz, jr_000_0eca                            ; $0EE8

    pop bc                                        ; $0EEA
    inc c                                         ; $0EEB
    jp Map_SpiralWipeIn_CellLoop                  ; $0EEC


jr_000_0eef:
    ld bc, $0004                                  ; $0EEF
    call Wait_Frames                              ; $0EF2
    pop af                                        ; $0EF5
    ldh [hRomBankShadow], a                       ; $0EF6
    ld [rROMB0], a                                ; $0EF8
    ret                                           ; $0EFB



; ================================================================================================================
; Map_SpiralWipeOut
; The SHOOT parlor's wipe out: covers the 20 x 17 visible map cells with tile $FF (`Gfx_WipeTile`) clockwise from
; the top-left corner inwards (right, down, left, up, each run one shorter), waiting a frame every 8 cells; then
; BGP all black and 4 frames.
; -- cross-references, generated from the code --
; Called by: Mode01_State02_ApplyPageA, Mode01_State05_ApplyPageB, Mode01_State08_ApplyPageC
; Calls: Vram_CopyFromBank, Vram_WriteByteSafe, Wait_Frames
; Writes: hBgpShadow
; ================================================================================================================
; C: fills the BG map with $FF in a spiral order (20x17). L3 pass: executed in BGB in 85 replay(s) of the organic
; corpus, modes 01 (roms/jp_rev_a/experiments/l3_names/)
Map_SpiralWipeOut::
    ld a, $00                                     ; $0EFC
    ld hl, Gfx_WipeTile                           ; $0EFE
    ld de, $8ff0                                  ; $0F01
    ld bc, $0010                                  ; $0F04
    call Vram_CopyFromBank                        ; $0F07
    ld hl, $9800                                  ; $0F0A
    ld bc, $1411                                  ; $0F0D

    ; B = run across, C = run down; a run of 0 ends the spiral.
jr_000_0f10:
    ld a, b                                       ; $0F10
    and a                                         ; $0F11
    jr z, jr_000_0f90                             ; $0F12

    push bc                                       ; $0F14

jr_000_0f15:
    push bc                                       ; $0F15
    ld a, $ff                                     ; $0F16
    call Vram_WriteByteSafe                       ; $0F18
    ld a, b                                       ; $0F1B
    and $07                                       ; $0F1C
    jr nz, jr_000_0f23                            ; $0F1E

    push hl                                       ; $0F20
    rst Rst08_WaitVBlank                          ; $0F21
    pop hl                                        ; $0F22

jr_000_0f23:
    pop bc                                        ; $0F23
    inc hl                                        ; $0F24
    dec b                                         ; $0F25
    jr nz, jr_000_0f15                            ; $0F26

    pop bc                                        ; $0F28
    ld de, $001f                                  ; $0F29
    add hl, de                                    ; $0F2C
    dec b                                         ; $0F2D
    ld a, c                                       ; $0F2E
    and a                                         ; $0F2F
    jr z, jr_000_0f90                             ; $0F30

    push bc                                       ; $0F32

jr_000_0f33:
    push bc                                       ; $0F33
    ld a, $ff                                     ; $0F34
    call Vram_WriteByteSafe                       ; $0F36
    ld a, c                                       ; $0F39
    and $07                                       ; $0F3A
    jr nz, jr_000_0f41                            ; $0F3C

    push hl                                       ; $0F3E
    rst Rst08_WaitVBlank                          ; $0F3F
    pop hl                                        ; $0F40

jr_000_0f41:
    pop bc                                        ; $0F41
    ld de, $0020                                  ; $0F42
    add hl, de                                    ; $0F45
    dec c                                         ; $0F46
    jr nz, jr_000_0f33                            ; $0F47

    pop bc                                        ; $0F49
    ld de, $ffdf                                  ; $0f4a: $11 $df $ff (a number, not a RAM address: ram_exclude)
    add hl, de                                    ; $0F4D
    dec c                                         ; $0F4E
    ld a, b                                       ; $0F4F
    and a                                         ; $0F50
    jr z, jr_000_0f90                             ; $0F51

    push bc                                       ; $0F53

jr_000_0f54:
    push bc                                       ; $0F54
    ld a, $ff                                     ; $0F55
    call Vram_WriteByteSafe                       ; $0F57
    ld a, b                                       ; $0F5A
    and $07                                       ; $0F5B
    jr nz, jr_000_0f62                            ; $0F5D

    push hl                                       ; $0F5F
    rst Rst08_WaitVBlank                          ; $0F60
    pop hl                                        ; $0F61

jr_000_0f62:
    pop bc                                        ; $0F62
    dec hl                                        ; $0F63
    dec b                                         ; $0F64
    jr nz, jr_000_0f54                            ; $0F65

    pop bc                                        ; $0F67
    ld de, $ffe1                                  ; $0f68: $11 $e1 $ff (a number, not a RAM address: ram_exclude)
    add hl, de                                    ; $0F6B
    dec b                                         ; $0F6C
    ld a, c                                       ; $0F6D
    and a                                         ; $0F6E
    jr z, jr_000_0f90                             ; $0F6F

    push bc                                       ; $0F71

jr_000_0f72:
    push bc                                       ; $0F72
    ld a, $ff                                     ; $0F73
    call Vram_WriteByteSafe                       ; $0F75
    ld a, c                                       ; $0F78
    and $07                                       ; $0F79
    jr nz, jr_000_0f80                            ; $0F7B

    push hl                                       ; $0F7D
    rst Rst08_WaitVBlank                          ; $0F7E
    pop hl                                        ; $0F7F

jr_000_0f80:
    pop bc                                        ; $0F80
    ld de, $ffe0                                  ; $0f81: $11 $e0 $ff (a number, not a RAM address: ram_exclude)
    add hl, de                                    ; $0F84
    dec c                                         ; $0F85
    jr nz, jr_000_0f72                            ; $0F86

    pop bc                                        ; $0F88
    ld de, $0021                                  ; $0F89
    add hl, de                                    ; $0F8C
    dec c                                         ; $0F8D
    jr jr_000_0f10                                ; $0F8E

    ; BGP = black: the tile's colour no longer matters.
jr_000_0f90:
    ld a, DMGPAL_3333_BLACK                       ; $0F90
    ldh [hBgpShadow], a                           ; $0F92
    ld bc, $0004                                  ; $0F94
    call Wait_Frames                              ; $0F97
    ret                                           ; $0F9A



; ================================================================================================================
; Gfx_WipeTile
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 1 tiles (16 bytes, INCBIN)
; Shown on: mode $01 state $00 (SHOOT parlor - intro), mode $01 state $02 (SHOOT parlor - apply page a), mode $01
;     state $03 (SHOOT parlor - intro page b), mode $01 state $05 (SHOOT parlor - apply page b), mode $01 state
;     $06 (SHOOT parlor - intro page c), mode $01 state $08 (SHOOT parlor - apply page c)
; Address taken by: Map_SpiralWipeIn, Map_SpiralWipeOut
; ================================================================================================================
; C: 16-byte tile used by the wipes. L3 pass: read in BGB in 89 replay(s) of the organic corpus, modes 01
; (roms/jp_rev_a/experiments/l3_names/)
Gfx_WipeTile::
    INCBIN "data/bank_00/Gfx_WipeTile.2bpp" ; $0F9B, 16 bytes

; ================================================================================================================
; Prn_SerialIrq
; The printer side of the serial interrupt (docs §17): when the transfer has ended (SC bit 7 clear), notes it in
; `wPrnIrqSeen` and runs one step of the packet engine (`Prn_SerialStep`), which starts the next byte. SIOINT in
; the prototype's printer library.
; -- cross-references, generated from the code --
; Calls: Prn_SerialStep
; Writes: wPrnIrqSeen
; Listed in: Irq_Serial_HandlerTable
; ================================================================================================================
; C: developers' name SIOINT (the prototype's older builds, printer library at 2C:6AD5, the code the same; alias, I
; for this ROM); serial interrupt body of the printer driver
Prn_SerialIrq::
    push af                                       ; $0FAB
    ldh a, [rSC]                                  ; $0FAC
    bit 7, a                                      ; $0FAE
    jr nz, jr_000_0fc0                            ; $0FB0

    ; The transfer has ended: note it and let the packet engine send its next byte.
    push bc                                       ; $0FB2
    push de                                       ; $0FB3
    push hl                                       ; $0FB4
    ld a, $01                                     ; $0FB5
    ld [wPrnIrqSeen], a                           ; $0FB7
    call Prn_SerialStep                           ; $0FBA
    pop hl                                        ; $0FBD
    pop de                                        ; $0FBE
    pop bc                                        ; $0FBF

jr_000_0fc0:
    pop af                                        ; $0FC0
    reti                                          ; $0FC1



; ================================================================================================================
; Prn_VBlankPoll
; Called from the VBlank handler when `wPrnPollEnable` is set: with the printer idle (`wPrnState` 1, a status
; received, no packet in flight), every 6th frame it clears `wPrnBusySeen` and sends an INQUIRY packet; with the
; packet's own length this gives the 100.5 ms poll of the real capture (docs §17.11). SIOWATCHDOG in the
; prototype's library.
; -- cross-references, generated from the code --
; Called by: Irq_VBlank
; Calls: Prn_SendInquiry
; Reads: wPrnState, wPrnStatus, wPrnTxBusy
; Writes: wPrnBusySeen
; Takes the address of: wPrnPollCnt
; ================================================================================================================
; C: developers' name SIOWATCHDOG (the prototype's older builds, printer library at 2C:6AEC, the code 97 % the same;
; alias, I for this ROM); every 6th VBlank sends the status poll when the printer is idle
Prn_VBlankPoll::
    ; Only an idle printer that has answered is polled: state 1, status not $FF, no packet in flight.
    ld a, [wPrnState]                             ; $0FC2
    cp $01                                        ; $0FC5
    ret nz                                        ; $0FC7

    ld a, [wPrnStatus]                            ; $0FC8
    cp $ff                                        ; $0FCB
    ret z                                         ; $0FCD

    ld a, [wPrnTxBusy]                            ; $0FCE
    and a                                         ; $0FD1
    ret nz                                        ; $0FD2

    ; One frame in 6.
    ld hl, wPrnPollCnt                            ; $0FD3
    inc [hl]                                      ; $0FD6
    ld a, [hl]                                    ; $0FD7
    cp $06                                        ; $0FD8
    ret c                                         ; $0FDA

    ; The INQUIRY; its answer updates `wPrnStatus`.
    xor a                                         ; $0FDB
    ld [hl], a                                    ; $0FDC
    ld [wPrnBusySeen], a                          ; $0FDD
    call Prn_SendInquiry                          ; $0FE0
    ret                                           ; $0FE3



; ================================================================================================================
; Math_MulAL
; HL = A x L, unsigned 8 x 8 bits, by shift and add (unrolled over the 8 bits of A). Keeps BC.
; -- cross-references, generated from the code --
; Called by: DjPerf_DrawTempoNeedle, DjSnd_ModulateSoundI, DjSnd_ModulateSoundII, EraseAnim_Particle,
;     Mode1C_DrawDensityMarker, ResultScreen_ChoosePicture, Rng_Scaled, Shoot_DrawBrightnessMark (+ 1 more)
; ================================================================================================================
; C: HL = A * L (8x8 shift-add)
Math_MulAL::
    push bc                                       ; $0FE4
    ld c, l                                       ; $0FE5
    ld b, $00                                     ; $0FE6
    ld hl, $0000                                  ; $0FE8

    ; For each bit of A from bit 0: add the shifted L to HL.
    bit 0, a                                      ; $0FEB
    jr z, jr_000_0ff0                             ; $0FED

    add hl, bc                                    ; $0FEF

jr_000_0ff0:
    sla c                                         ; $0FF0
    rl b                                          ; $0FF2
    bit 1, a                                      ; $0FF4
    jr z, jr_000_0ff9                             ; $0FF6

    add hl, bc                                    ; $0FF8

jr_000_0ff9:
    sla c                                         ; $0FF9
    rl b                                          ; $0FFB
    bit 2, a                                      ; $0FFD
    jr z, jr_000_1002                             ; $0FFF

    add hl, bc                                    ; $1001

jr_000_1002:
    sla c                                         ; $1002
    rl b                                          ; $1004
    bit 3, a                                      ; $1006
    jr z, jr_000_100b                             ; $1008

    add hl, bc                                    ; $100A

jr_000_100b:
    sla c                                         ; $100B
    rl b                                          ; $100D
    bit 4, a                                      ; $100F
    jr z, jr_000_1014                             ; $1011

    add hl, bc                                    ; $1013

jr_000_1014:
    sla c                                         ; $1014
    rl b                                          ; $1016
    bit 5, a                                      ; $1018
    jr z, jr_000_101d                             ; $101A

    add hl, bc                                    ; $101C

jr_000_101d:
    sla c                                         ; $101D
    rl b                                          ; $101F
    bit 6, a                                      ; $1021
    jr z, jr_000_1026                             ; $1023

    add hl, bc                                    ; $1025

jr_000_1026:
    sla c                                         ; $1026
    rl b                                          ; $1028
    bit 7, a                                      ; $102A
    jr z, jr_000_102f                             ; $102C

    add hl, bc                                    ; $102E

jr_000_102f:
    pop bc                                        ; $102F
    ret                                           ; $1030



; ================================================================================================================
; Bcd_AddSaturate
; Adds A (BCD) to the B-byte BCD number at HL, lowest byte first; a carry out of the top byte sets every byte to
; $99. Used for the printed-photo count and the Space Fever II score.
; -- cross-references, generated from the code --
; Called by: Ball_AddPoint, Counters_IncErased, Counters_IncTaken, Counters_IncTransferred,
;     Print_CountPrintedPhoto, SpaceFever_AddScore, SpaceFever_AddScoreRepeat
; ================================================================================================================
; C: adds A (BCD) to the B-byte BCD number at HL; saturates at all $99
Bcd_AddSaturate::
    push bc                                       ; $1031
    push hl                                       ; $1032

    ; Add with `daa`; carry goes on as 1 into the next byte.
jr_000_1033:
    add [hl]                                      ; $1033
    daa                                           ; $1034
    ld [hl+], a                                   ; $1035
    jr nc, jr_000_103d                            ; $1036

    ld a, $01                                     ; $1038
    dec b                                         ; $103A
    jr nz, jr_000_1033                            ; $103B

    ; Overflow: all $99.
jr_000_103d:
    pop hl                                        ; $103D
    pop bc                                        ; $103E
    ret nc                                        ; $103F

    ld a, $99                                     ; $1040

jr_000_1042:
    ld [hl+], a                                   ; $1042
    dec b                                         ; $1043
    jr nz, jr_000_1042                            ; $1044

    ret                                           ; $1046



; ================================================================================================================
; Math_Sin
; A = angle (256 steps per turn): returns A = |sine| x 255 from the quarter-wave `Math_SinTable` (mirrored for
; angles with bit 6 set) and the sign in the Z flag: Z set for angles 0-127 (positive), clear for 128-255
; (negative). Uses BC, HL.
; -- cross-references, generated from the code --
; Called by: DjSnd_ModulateSoundI, DjSnd_ModulateSoundII, EraseAnim_Particle
; Jumped to from: Math_Cos
; ================================================================================================================
; C: quarter-wave table lookup: A = angle 0..255
Math_Sin::
    ; Bit 7 (the half turn) is the sign: its Z flag is kept on the stack for the end.
    bit 7, a                                      ; $1047
    push af                                       ; $1049  keep the half-turn bit for the flags at the end
    bit 6, a                                      ; $104A
    jr z, jr_000_104f                             ; $104C

    ; Second and fourth quarters: the table is read backwards.
    cpl                                           ; $104E  second and fourth quarters: mirror the index

    ; The quarter-wave entry, then the sign's Z flag.
jr_000_104f:
    and $3f                                       ; $104F
    ld c, a                                       ; $1051
    ld b, $00                                     ; $1052
    ld hl, Math_SinTable                          ; $1054
    add hl, bc                                    ; $1057
    ld c, [hl]                                    ; $1058
    pop af                                        ; $1059  Z flag back from the `bit 7` test
    ld a, c                                       ; $105A
    ret                                           ; $105B



; ================================================================================================================
; Math_Cos
; The cosine: `Math_Sin`(A + $40).
; -- cross-references, generated from the code --
; Called by: EraseAnim_Particle
; ================================================================================================================
; C: Math_Sin(A+$40)
Math_Cos::
    add $40                                       ; $105C
    jr Math_Sin                                   ; $105E


; ================================================================================================================
; Math_SinTable
; -- cross-references, generated from the code --
; Data: 64 bytes
; Address taken by: Math_Sin
; ================================================================================================================
; C: 64-byte quarter-wave table
Math_SinTable::
    db $00, $06, $0c, $12, $19, $1f, $25, $2b, $31, $38, $3e, $44, $4a, $50, $56, $5c
    db $61, $67, $6d, $73, $78, $7e, $83, $88, $8e, $93, $98, $9d, $a2, $a7, $ab, $b0
    db $b5, $b9, $bd, $c1, $c5, $c9, $cd, $d1, $d4, $d8, $db, $de, $e1, $e4, $e7, $ea
    db $ec, $ee, $f1, $f3, $f4, $f6, $f8, $f9, $fb, $fc, $fd, $fe, $fe, $ff, $ff, $ff


; ================================================================================================================
; Anim_ClearSlots
; Clears the 32 bytes of sprite-animation slots from `wSpriteAnimFrame` ($D500).
; -- cross-references, generated from the code --
; Called by: Mode07_State01_Start, Mode0C_State02_Setup
; Takes the address of: wSpriteAnimFrame
; ================================================================================================================
; C: clears the 32-byte sprite-animation slot area at $D500
Anim_ClearSlots::
    ld hl, wSpriteAnimFrame                       ; $10A0
    xor a                                         ; $10A3
    ld b, $10                                     ; $10A4

jr_000_10a6:
    ld [hl+], a                                   ; $10A6
    ld [hl+], a                                   ; $10A7
    dec b                                         ; $10A8
    jr nz, jr_000_10a6                            ; $10A9

    ret                                           ; $10AB



; ================================================================================================================
; DjSnd_Tick
; D.J.'s tune player, once a frame: on a tick (`wTickFlag`) the three channels take their next step; then, at LY
; $80, the registers of each channel that is switched on (`wPerfChannelState`) and not resting are written from
; their shadows (channel 2 for SOUND I, the wave channel with a fresh wave RAM for SOUND II, channel 4 for NOISE),
; and NR51 = the stereo shadow, channel 1 kept ($11), masked by the fades (`wPerfNr51Mask`). Without a tick only
; the modulation runs (`DjSnd_ModulationOnly`).
; -- cross-references, generated from the code --
; Called by: Mode1F_State05_Performance, Mode1F_State09_PageSound1, Mode1F_State0A_PageSound2,
;     Mode1F_State0B_PageNoise
; Calls: DjSnd_AdvancePlaySteps, DjSnd_LoadWaveRam, DjSnd_StepNoise, DjSnd_StepSoundI, DjSnd_StepSoundII
; Reads: wNoiseNr43, wNr21Nr22Shadow, wNr30Nr32Shadow, wNr41Nr42Shadow, wNr44ControlShadow, wNr51PanShadow,
;     wPerfChannelState, wRestFlags (+ 3 more)
; Takes the address of: wNr24ControlShadow, wNr34ControlShadow, wPerfNr51Mask
; ================================================================================================================
; C: D.J. editor sound engine: steps the three channels then writes NR2x NR3x NR4x NR51 at LY=$80
DjSnd_Tick::
    ld a, [wTickFlag]                             ; $10AC
    and a                                         ; $10AF
    jp z, DjSnd_ModulationOnly                    ; $10B0

    call DjSnd_StepSoundI                         ; $10B3
    call DjSnd_StepSoundII                        ; $10B6
    call DjSnd_StepNoise                          ; $10B9
    call DjSnd_AdvancePlaySteps                   ; $10BC

    ; Wait for line $80, then write the registers.
jr_000_10bf:
    ldh a, [rLY]                                  ; $10BF
    cp $80                                        ; $10C1
    jr nz, jr_000_10bf                            ; $10C3

    ; SOUND I on channel 2: NR21-NR24 (the frequency with the trigger).
    ld a, [wPerfChannelState]                     ; $10C5
    and a                                         ; $10C8
    jr z, jr_000_10e9                             ; $10C9

    ld a, [wRestFlags]                            ; $10CB
    and a                                         ; $10CE
    jr nz, jr_000_10e9                            ; $10CF

    ld a, [wNr21Nr22Shadow]                       ; $10D1
    ldh [rNR21], a                                ; $10D4
    ld a, [wNr21Nr22Shadow + $1]                  ; $10D6
    ldh [rNR22], a                                ; $10D9
    ld hl, wNr24ControlShadow                     ; $10DB
    ld a, [wSound1FreqCur]                        ; $10DE
    ldh [rNR23], a                                ; $10E1
    ld a, [wSound1FreqCur + $1]                   ; $10E3
    or [hl]                                       ; $10E6
    ldh [rNR24], a                                ; $10E7

    ; SOUND II on channel 3: DAC off, the wave RAM reloaded (`DjSnd_LoadWaveRam`), then NR30-NR34.
jr_000_10e9:
    ld a, [wPerfChannelState + $1]                ; $10E9
    and a                                         ; $10EC
    jr z, jr_000_1118                             ; $10ED

    ld a, [wRestFlags + $1]                       ; $10EF
    and a                                         ; $10F2
    jr nz, jr_000_1118                            ; $10F3

    xor a                                         ; $10F5
    ldh [rNR30], a                                ; $10F6
    call DjSnd_LoadWaveRam                        ; $10F8
    ld a, [wNr30Nr32Shadow]                       ; $10FB
    ldh [rNR30], a                                ; $10FE
    ld a, [wNr30Nr32Shadow + $1]                  ; $1100
    ldh [rNR31], a                                ; $1103
    ld a, [wNr30Nr32Shadow + $2]                  ; $1105
    ldh [rNR32], a                                ; $1108
    ld hl, wNr34ControlShadow                     ; $110A
    ld a, [wSound2FreqCur]                        ; $110D
    ldh [rNR33], a                                ; $1110
    ld a, [wSound2FreqCur + $1]                   ; $1112
    or [hl]                                       ; $1115
    ldh [rNR34], a                                ; $1116

    ; NOISE on channel 4: NR41-NR44.
jr_000_1118:
    ld a, [wPerfChannelState + $2]                ; $1118
    and a                                         ; $111B
    jr z, jr_000_1138                             ; $111C

    ld a, [wRestFlags + $2]                       ; $111E
    and a                                         ; $1121
    jr nz, jr_000_1138                            ; $1122

    ld a, [wNr41Nr42Shadow]                       ; $1124
    ldh [rNR41], a                                ; $1127
    ld a, [wNr41Nr42Shadow + $1]                  ; $1129
    ldh [rNR42], a                                ; $112C
    ld a, [wNoiseNr43]                            ; $112E
    ldh [rNR43], a                                ; $1131
    ld a, [wNr44ControlShadow]                    ; $1133
    ldh [rNR44], a                                ; $1136

    ; NR51: the stereo codes of the three channels, channel 1 always on both sides, cut by the fade mask.
jr_000_1138:
    ld a, [wNr51PanShadow]                        ; $1138
    or $11                                        ; $113B
    ld hl, wPerfNr51Mask                          ; $113D
    and [hl]                                      ; $1140
    ldh [rNR51], a                                ; $1141
    ret                                           ; $1143



; ================================================================================================================
; DjSnd_AdvancePlaySteps
; Adds wPerfStepIncrement to the play steps of sound 1, sound 2 and noise, wrapping each at its loop length
; (wLoopLengths, wNoiseGateLoop); new in this build, called from DjSnd_Tick.
; -- cross-references, generated from the code --
; Called by: DjSnd_Tick
; Reads: wLoopLengths, wNoiseGateLoop, wNoisePlayStep, wSound1PlayStep, wSound2PlayStep
; Writes: wNoisePlayStep, wSound1PlayStep, wSound2PlayStep
; Takes the address of: wLoopLengths, wNoiseGateLoop, wPerfStepIncrement
; ================================================================================================================
; C: adds wPerfStepIncrement to the play steps of sound 1, sound 2 and noise, wrapping each at its loop length
; (wLoopLengths, wNoiseGateLoop); new in this build, called from DjSnd_Tick; code read
DjSnd_AdvancePlaySteps::
    ; Each channel's play step + `wPerfStepIncrement` (SOUND I, SOUND II, NOISE).
    ld hl, wPerfStepIncrement                     ; $1144
    ld a, [wSound1PlayStep]                       ; $1147
    add [hl]                                      ; $114A
    ld [wSound1PlayStep], a                       ; $114B
    ld a, [wSound2PlayStep]                       ; $114E
    add [hl]                                      ; $1151
    ld [wSound2PlayStep], a                       ; $1152
    ld a, [wNoisePlayStep]                        ; $1155
    add [hl]                                      ; $1158
    ld [wNoisePlayStep], a                        ; $1159

    ; Below 0 (a negative increment): the loop's last step (length - 1).
    ld a, [wSound1PlayStep]                       ; $115C
    bit 7, a                                      ; $115F
    jr z, jr_000_116a                             ; $1161

    ld a, [wLoopLengths]                          ; $1163
    dec a                                         ; $1166
    ld [wSound1PlayStep], a                       ; $1167

jr_000_116a:
    ld a, [wSound2PlayStep]                       ; $116A
    bit 7, a                                      ; $116D
    jr z, jr_000_1178                             ; $116F

    ld a, [wLoopLengths + $1]                     ; $1171
    dec a                                         ; $1174
    ld [wSound2PlayStep], a                       ; $1175

jr_000_1178:
    ld a, [wNoisePlayStep]                        ; $1178
    bit 7, a                                      ; $117B
    jr z, jr_000_1186                             ; $117D

    ld a, [wNoiseGateLoop + $1]                   ; $117F
    dec a                                         ; $1182
    ld [wNoisePlayStep], a                        ; $1183

    ; At or past the loop length: step 0.
jr_000_1186:
    ld a, [wSound1PlayStep]                       ; $1186
    ld hl, wLoopLengths                           ; $1189
    cp [hl]                                       ; $118C
    jr c, jr_000_1193                             ; $118D

    xor a                                         ; $118F
    ld [wSound1PlayStep], a                       ; $1190

jr_000_1193:
    ld a, [wSound2PlayStep]                       ; $1193
    ld hl, wLoopLengths + $1                      ; $1196
    cp [hl]                                       ; $1199
    jr c, jr_000_11a0                             ; $119A

    xor a                                         ; $119C
    ld [wSound2PlayStep], a                       ; $119D

jr_000_11a0:
    ld a, [wNoisePlayStep]                        ; $11A0
    ld hl, wNoiseGateLoop + $1                    ; $11A3
    cp [hl]                                       ; $11A6
    jr c, jr_000_11ad                             ; $11A7

    xor a                                         ; $11A9
    ld [wNoisePlayStep], a                        ; $11AA

jr_000_11ad:
    ret                                           ; $11AD



; ================================================================================================================
; Snd_UiEffect_Dead
; Sound (bank 0, the requests to the driver of bank $1F): Unreferenced; loads NR10-NR14 from Snd_UiEffect_Table. (I)
; -- cross-references, generated from the code --
; Reads: wUiSfxRequest
; Writes: wUiSfxRequest
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: unreferenced; loads NR10-NR14 from Snd_UiEffect_Table; L3 unref: no routine of this build names it; evidence I:
; the Japanese label Snd_UiEffect_Dead (00:10AC) is I; non-use cannot be proven, so the tag stays I
Snd_UiEffect_Dead::
    ld a, [wUiSfxRequest]                         ; $11AE
    and a                                         ; $11B1
    ret z                                         ; $11B2

    ; The table starts with one offset per effect, relative to its own place.
    dec a                                         ; $11B3
    ld c, a                                       ; $11B4
    ld b, $00                                     ; $11B5
    ld hl, Snd_UiEffect_Table                     ; $11B7
    add hl, bc                                    ; $11BA
    ld c, [hl]                                    ; $11BB
    add hl, bc                                    ; $11BC
    ld c, $10                                     ; $11BD

    ; Five bytes to NR10-NR14, then the request is cleared.
    ld a, [hl+]                                   ; $11BF
    ldh [c], a                                    ; $11C0
    inc c                                         ; $11C1
    ld a, [hl+]                                   ; $11C2
    ldh [c], a                                    ; $11C3
    inc c                                         ; $11C4
    ld a, [hl+]                                   ; $11C5
    ldh [c], a                                    ; $11C6
    inc c                                         ; $11C7
    ld a, [hl+]                                   ; $11C8
    ldh [c], a                                    ; $11C9
    inc c                                         ; $11CA
    ld a, [hl]                                    ; $11CB
    ldh [c], a                                    ; $11CC
    xor a                                         ; $11CD
    ld [wUiSfxRequest], a                         ; $11CE
    ret                                           ; $11D1



; ================================================================================================================
; Snd_UiEffect_Table
; -- cross-references, generated from the code --
; Data: 48 bytes
; Address taken by: Snd_UiEffect_Dead
; ================================================================================================================
; I: L3 same: the readers here (Snd_UiEffect_Dead) are the readers of the same name in the Japanese listing; evidence
; I: the Japanese label Snd_UiEffect_Table (00:10D0) is I; non-use cannot be proven, so the tag stays I
Snd_UiEffect_Table::
    db $08, $0c, $10, $14, $18, $1c, $20, $24, $17, $78, $f1, $00, $c7, $17, $7d, $f1
    db $40, $c7, $1f, $7d, $f1, $40, $c7, $77, $60, $f3, $80, $c7, $7f, $60, $8b, $80
    db $c7, $17, $7e, $f0, $c0, $c7, $1f, $7e, $f0, $c0, $c7, $17, $7e, $f1, $00, $c7


; ================================================================================================================
; DjSnd_StepSoundI
; D.J.'s tune player, one step of SOUND I, played on the hardware's channel 2 (NR21-NR24, NR51 bits 1 and 5): the
; register shadows for the step's note (duty, length, envelope minus `wSound1VolAtten`), its frequency and
; modulation base, and its stereo code. A note of 0, or one pushed past $25 by `wPerfPitchShift`, is a rest; a
; rest lasting the whole loop pans the channel off. Runs with bank $1F mapped (the tables).
; -- cross-references, generated from the code --
; Called by: DjSnd_Tick
; Reads: hRomBankShadow, wNr51PanShadow, wRestCounters, wSound1DutyLen, wSound1Envelope, wSound1PlayStep,
;     wSound1VolAtten
; Writes: hRomBankShadow, wNr21Nr22Shadow, wNr51PanShadow, wRestCounters, wRestFlags, wSound1FreqBase,
;     wSound1FreqCur, wSound1ModBase (+ 1 more)
; Takes the address of: wLoopLengths, wNr24ControlShadow, wPerfPitchShift, wSound1Notes, wSound1Stereo
; ================================================================================================================
; C: SOUND I (NR21-NR24) next step
DjSnd_StepSoundI::
    ldh a, [hRomBankShadow]                       ; $1202
    push af                                       ; $1204
    ld a, $1f                                     ; $1205
    ldh [hRomBankShadow], a                       ; $1207
    ld [rROMB0], a                                ; $1209

    ; NR24 control: trigger and length enable; a length of 0 means no length limit (bit 6 cleared).
    ld hl, wNr24ControlShadow                     ; $120C
    ld [hl], $c0                                  ; $120F
    ld a, [wSound1DutyLen + $1]                   ; $1211
    and a                                         ; $1214
    jr nz, jr_000_121a                            ; $1215

    res 6, [hl]                                   ; $1217
    inc a                                         ; $1219

jr_000_121a:
    dec a                                         ; $121A
    ld c, a                                       ; $121B
    ld b, $00                                     ; $121C

    ; NR21: the duty in bits 6-7, the length from `Snd_LengthTbl`.
    ld hl, Snd_LengthTbl                          ; $121E
    add hl, bc                                    ; $1221
    ld a, [wSound1DutyLen]                        ; $1222
    swap a                                        ; $1225
    sla a                                         ; $1227
    sla a                                         ; $1229
    or [hl]                                       ; $122B
    ld [wNr21Nr22Shadow], a                       ; $122C

    ; NR22: the volume lowered by the fade (`wSound1VolAtten`, not below 0), the direction (stored inverted), the
    ; period.
    ld a, [wSound1VolAtten]                       ; $122F
    ld c, a                                       ; $1232
    ld a, [wSound1Envelope + $2]                  ; $1233
    sub c                                         ; $1236
    jr nc, jr_000_123a                            ; $1237

    xor a                                         ; $1239

jr_000_123a:
    swap a                                        ; $123A
    ld c, a                                       ; $123C
    ld a, [wSound1Envelope]                       ; $123D
    xor $01                                       ; $1240
    sla a                                         ; $1242
    sla a                                         ; $1244
    sla a                                         ; $1246
    or c                                          ; $1248
    ld c, a                                       ; $1249
    ld a, [wSound1Envelope + $1]                  ; $124A
    or c                                          ; $124D
    ld [wNr21Nr22Shadow + $1], a                  ; $124E
    xor a                                         ; $1251
    ld [wRestFlags], a                            ; $1252

    ; The step's note, shifted by the performance pitch; 0 or past $25 is a rest.
    ld a, [wSound1PlayStep]                       ; $1255
    ld c, a                                       ; $1258
    ld b, $00                                     ; $1259
    ld hl, wSound1Notes                           ; $125B
    add hl, bc                                    ; $125E
    ld a, [hl]                                    ; $125F
    and a                                         ; $1260
    jr z, jr_000_126b                             ; $1261

    ld hl, wPerfPitchShift                        ; $1263
    add [hl]                                      ; $1266
    cp $26                                        ; $1267
    jr c, jr_000_128e                             ; $1269

    ; A rest: counted; once the count reaches the loop length the channel is panned off.
jr_000_126b:
    ld a, $01                                     ; $126B
    ld [wRestFlags], a                            ; $126D
    ld a, [wRestCounters]                         ; $1270
    ld hl, wLoopLengths                           ; $1273
    cp [hl]                                       ; $1276
    jr c, jr_000_1283                             ; $1277

    ld a, [wNr51PanShadow]                        ; $1279
    and $dd                                       ; $127C
    ld [wNr51PanShadow], a                        ; $127E
    jr jr_000_1287                                ; $1281

jr_000_1283:
    inc a                                         ; $1283
    ld [wRestCounters], a                         ; $1284

jr_000_1287:
    pop af                                        ; $1287
    ldh [hRomBankShadow], a                       ; $1288
    ld [rROMB0], a                                ; $128A
    ret                                           ; $128D


    ; A note: its modulation base (`Snd_ModBaseTbl`) and frequency (`Snd_FreqTbl` + $18), the modulation restarted,
    ; the stereo code's NR51 bits (`DjSnd_StereoMaskI`), the rest count cleared.
jr_000_128e:
    dec a                                         ; $128E
    ld c, a                                       ; $128F
    ld b, $00                                     ; $1290
    ld hl, Snd_ModBaseTbl                         ; $1292
    add hl, bc                                    ; $1295
    ld a, [hl]                                    ; $1296
    ld [wSound1ModBase], a                        ; $1297
    sla c                                         ; $129A
    rl b                                          ; $129C
    ld hl, Snd_FreqTbl + $18                      ; $129E
    add hl, bc                                    ; $12A1
    ld a, [hl+]                                   ; $12A2
    ld [wSound1FreqCur], a                        ; $12A3
    ld [wSound1FreqBase], a                       ; $12A6
    ld a, [hl]                                    ; $12A9
    ld [wSound1FreqCur + $1], a                   ; $12AA
    ld [wSound1FreqBase + $1], a                  ; $12AD
    xor a                                         ; $12B0
    ld [wSound1ModPhase], a                       ; $12B1
    ld [wSound1ModPhase + $1], a                  ; $12B4
    ld a, [wSound1PlayStep]                       ; $12B7
    ld c, a                                       ; $12BA
    ld b, $00                                     ; $12BB
    ld hl, wSound1Stereo                          ; $12BD
    add hl, bc                                    ; $12C0
    ld c, [hl]                                    ; $12C1
    ld hl, DjSnd_StereoMaskI                      ; $12C2
    add hl, bc                                    ; $12C5
    ld a, [wNr51PanShadow]                        ; $12C6
    and $dd                                       ; $12C9
    or [hl]                                       ; $12CB
    ld [wNr51PanShadow], a                        ; $12CC
    xor a                                         ; $12CF
    ld [wRestCounters], a                         ; $12D0
    pop af                                        ; $12D3
    ldh [hRomBankShadow], a                       ; $12D4
    ld [rROMB0], a                                ; $12D6
    ret                                           ; $12D9



; ================================================================================================================
; DjSnd_StereoMaskI
; -- cross-references, generated from the code --
; Data: 3 bytes
; Shown on: mode $1F state $05 (D.J. - performance), mode $1F state $09 (D.J. - page sound1), mode $1F state $0A
;     (D.J. - page sound2), mode $1F state $0B (D.J. - page noise)
; Address taken by: DjSnd_StepSoundI
; ================================================================================================================
; C: 3 bytes NR51 masks
DjSnd_StereoMaskI::
    db $20, $22, $02


; ================================================================================================================
; DjSnd_StepSoundII
; One step of SOUND II, played on the wave channel 3 (NR30-NR34, NR51 bits 2 and 6): as `DjSnd_StepSoundI`, with
; the wave length for NR31, the DAC on (NR30 $80) and full volume (NR32 $20); a rest lasting the whole loop pans
; the channel off.
; -- cross-references, generated from the code --
; Called by: DjSnd_Tick
; Reads: hRomBankShadow, wNr51PanShadow, wRestCounters, wSound2PlayStep, wSound2WaveLen
; Writes: hRomBankShadow, wNr30Nr32Shadow, wNr51PanShadow, wRestCounters, wRestFlags, wSound2FreqBase,
;     wSound2FreqCur, wSound2ModBase (+ 1 more)
; Takes the address of: wLoopLengths, wNr34ControlShadow, wPerfPitchShift, wSound2Notes, wSound2Stereo
; ================================================================================================================
; C: SOUND II (wave channel NR30-NR34) next step
DjSnd_StepSoundII::
    ldh a, [hRomBankShadow]                       ; $12DD
    push af                                       ; $12DF
    ld a, $1f                                     ; $12E0
    ldh [hRomBankShadow], a                       ; $12E2
    ld [rROMB0], a                                ; $12E4

    ; NR34 control (a length of 0: no limit) and NR31 from `Snd_LengthTbl` (1F:4025, written here as a number).
    ld hl, wNr34ControlShadow                     ; $12E7
    ld [hl], $c0                                  ; $12EA
    ld a, [wSound2WaveLen + $1]                   ; $12EC
    and a                                         ; $12EF
    jr nz, jr_000_12f5                            ; $12F0

    res 6, [hl]                                   ; $12F2
    inc a                                         ; $12F4

jr_000_12f5:
    dec a                                         ; $12F5
    ld c, a                                       ; $12F6
    ld b, $00                                     ; $12F7
    ld hl, Snd_LengthTbl                          ; $12F9
    add hl, bc                                    ; $12FC
    ld a, [hl]                                    ; $12FD
    or $c0                                        ; $12FE
    ld [wNr30Nr32Shadow + $1], a                  ; $1300
    ld a, $80                                     ; $1303
    ld [wNr30Nr32Shadow], a                       ; $1305
    ld a, $20                                     ; $1308
    ld [wNr30Nr32Shadow + $2], a                  ; $130A
    xor a                                         ; $130D
    ld [wRestFlags + $1], a                       ; $130E

    ; The step's note, shifted by the performance pitch; 0 or past $25 is a rest (counted, then the channel panned
    ; off).
    ld a, [wSound2PlayStep]                       ; $1311
    ld c, a                                       ; $1314
    ld b, $00                                     ; $1315
    ld hl, wSound2Notes                           ; $1317
    add hl, bc                                    ; $131A
    ld a, [hl]                                    ; $131B
    and a                                         ; $131C
    jr z, jr_000_1327                             ; $131D

    ld hl, wPerfPitchShift                        ; $131F
    add [hl]                                      ; $1322
    cp $26                                        ; $1323
    jr c, jr_000_134a                             ; $1325

jr_000_1327:
    ld a, $01                                     ; $1327
    ld [wRestFlags + $1], a                       ; $1329
    ld a, [wRestCounters + $1]                    ; $132C
    ld hl, wLoopLengths + $1                      ; $132F
    cp [hl]                                       ; $1332
    jr c, jr_000_133f                             ; $1333

    ld a, [wNr51PanShadow]                        ; $1335
    and $bb                                       ; $1338
    ld [wNr51PanShadow], a                        ; $133A
    jr jr_000_1343                                ; $133D

jr_000_133f:
    inc a                                         ; $133F
    ld [wRestCounters + $1], a                    ; $1340

jr_000_1343:
    pop af                                        ; $1343
    ldh [hRomBankShadow], a                       ; $1344
    ld [rROMB0], a                                ; $1346
    ret                                           ; $1349


    ; A note: modulation base (`Snd_ModBaseTbl`, 1F:41BE) and frequency (`Snd_FreqTbl` + $18, 1F:4051; both written as
    ; numbers here), the modulation restarted, the stereo code's NR51 bits (`DjSnd_StereoMaskII`), the rest count
    ; cleared.
jr_000_134a:
    dec a                                         ; $134A
    ld c, a                                       ; $134B
    ld b, $00                                     ; $134C
    ld hl, Snd_ModBaseTbl                         ; $134E
    add hl, bc                                    ; $1351
    ld a, [hl]                                    ; $1352
    ld [wSound2ModBase], a                        ; $1353
    sla c                                         ; $1356
    rl b                                          ; $1358
    ld hl, Snd_FreqTbl + $18                      ; $135A
    add hl, bc                                    ; $135D
    ld a, [hl+]                                   ; $135E
    ld [wSound2FreqCur], a                        ; $135F
    ld [wSound2FreqBase], a                       ; $1362
    ld a, [hl]                                    ; $1365
    ld [wSound2FreqCur + $1], a                   ; $1366
    ld [wSound2FreqBase + $1], a                  ; $1369
    xor a                                         ; $136C
    ld [wSound2ModPhase], a                       ; $136D
    ld [wSound2ModPhase + $1], a                  ; $1370
    ld a, [wSound2PlayStep]                       ; $1373
    ld c, a                                       ; $1376
    ld b, $00                                     ; $1377
    ld hl, wSound2Stereo                          ; $1379
    add hl, bc                                    ; $137C
    ld c, [hl]                                    ; $137D
    ld hl, DjSnd_StereoMaskII                     ; $137E
    add hl, bc                                    ; $1381
    ld a, [wNr51PanShadow]                        ; $1382
    and $bb                                       ; $1385
    or [hl]                                       ; $1387
    ld [wNr51PanShadow], a                        ; $1388
    xor a                                         ; $138B
    ld [wRestCounters + $1], a                    ; $138C
    pop af                                        ; $138F
    ldh [hRomBankShadow], a                       ; $1390
    ld [rROMB0], a                                ; $1392
    ret                                           ; $1395



; ================================================================================================================
; DjSnd_StereoMaskII
; -- cross-references, generated from the code --
; Data: 3 bytes
; Shown on: mode $1F state $05 (D.J. - performance), mode $1F state $09 (D.J. - page sound1), mode $1F state $0A
;     (D.J. - page sound2), mode $1F state $0B (D.J. - page noise)
; Address taken by: DjSnd_StepSoundII
; ================================================================================================================
; C: 3 bytes NR51 masks
DjSnd_StereoMaskII::
    db $40, $44, $04


; ================================================================================================================
; DjSnd_StepNoise
; One step of NOISE (channel 4, NR41-NR44, NR51 bits 3 and 7): the gate (length) and the envelope minus
; `wNoiseVolAtten`; the note (0 a rest, counted and then panned off) gives NR43 from `Snd_NoiseNR43Tbl` (1F:4000),
; with the step's width flag (bit 4 of its stereo / width byte) as NR43 bit 3, the 7-bit noise; the stereo code
; from `DjSnd_StepNoise_Tbl1452`.
; -- cross-references, generated from the code --
; Called by: DjSnd_Tick
; Reads: hRomBankShadow, wNoiseEnvelope, wNoiseGateLoop, wNoisePlayStep, wNoiseVolAtten, wNr51PanShadow,
;     wRestCounters
; Writes: hRomBankShadow, wNoiseNr43, wNr41Nr42Shadow, wNr51PanShadow, wRestCounters, wRestFlags
; Takes the address of: wNoiseGateLoop, wNoiseNotes, wNoiseNr43, wNoiseStereoWidth, wNr44ControlShadow
; ================================================================================================================
; C: NOISE (NR41-NR44) next step
DjSnd_StepNoise::
    ldh a, [hRomBankShadow]                       ; $1399
    push af                                       ; $139B
    ld a, $1f                                     ; $139C
    ldh [hRomBankShadow], a                       ; $139E
    ld [rROMB0], a                                ; $13A0

    ; NR44 control (a gate of 0: no length limit) and NR41 from `Snd_LengthTbl` (written as a number).
    ld hl, wNr44ControlShadow                     ; $13A3
    ld a, $c0                                     ; $13A6
    ld [hl], a                                    ; $13A8
    ld a, [wNoiseGateLoop]                        ; $13A9
    and a                                         ; $13AC
    jr nz, jr_000_13b2                            ; $13AD

    res 6, [hl]                                   ; $13AF
    inc a                                         ; $13B1

jr_000_13b2:
    dec a                                         ; $13B2
    ld c, a                                       ; $13B3
    ld b, $00                                     ; $13B4
    ld hl, Snd_LengthTbl                          ; $13B6
    add hl, bc                                    ; $13B9
    ld a, [hl]                                    ; $13BA
    ld [wNr41Nr42Shadow], a                       ; $13BB

    ; NR42: the volume lowered by the fade, the direction (inverted), the period.
    ld a, [wNoiseVolAtten]                        ; $13BE
    ld c, a                                       ; $13C1
    ld a, [wNoiseEnvelope + $2]                   ; $13C2
    sub c                                         ; $13C5
    jr nc, jr_000_13c9                            ; $13C6

    xor a                                         ; $13C8

jr_000_13c9:
    swap a                                        ; $13C9
    ld c, a                                       ; $13CB
    ld a, [wNoiseEnvelope]                        ; $13CC
    xor $01                                       ; $13CF
    sla a                                         ; $13D1
    sla a                                         ; $13D3
    sla a                                         ; $13D5
    or c                                          ; $13D7
    ld c, a                                       ; $13D8
    ld a, [wNoiseEnvelope + $1]                   ; $13D9
    or c                                          ; $13DC
    ld [wNr41Nr42Shadow + $1], a                  ; $13DD
    xor a                                         ; $13E0
    ld [wRestFlags + $2], a                       ; $13E1
    ld a, [wNoisePlayStep]                        ; $13E4
    ld c, a                                       ; $13E7
    ld b, $00                                     ; $13E8
    ld hl, wNoiseNotes                            ; $13EA
    add hl, bc                                    ; $13ED
    ld a, [hl]                                    ; $13EE
    and a                                         ; $13EF
    jr nz, jr_000_1415                            ; $13F0

    ld a, $01                                     ; $13F2
    ld [wRestFlags + $2], a                       ; $13F4
    ld a, [wRestCounters + $2]                    ; $13F7
    ld hl, wNoiseGateLoop + $1                    ; $13FA
    cp [hl]                                       ; $13FD
    jr c, jr_000_140a                             ; $13FE

    ld a, [wNr51PanShadow]                        ; $1400
    and $77                                       ; $1403
    ld [wNr51PanShadow], a                        ; $1405
    jr jr_000_140e                                ; $1408

jr_000_140a:
    inc a                                         ; $140A
    ld [wRestCounters + $2], a                    ; $140B

jr_000_140e:
    pop af                                        ; $140E
    ldh [hRomBankShadow], a                       ; $140F
    ld [rROMB0], a                                ; $1411
    ret                                           ; $1414


    ; A note: NR43 from `Snd_NoiseNR43Tbl`, the stereo code's NR51 bits, then the width flag into NR43 bit 3; the rest
    ; count cleared.
jr_000_1415:
    dec a                                         ; $1415
    ld c, a                                       ; $1416
    ld b, $00                                     ; $1417
    ld hl, Snd_NoiseNR43Tbl                       ; $1419
    add hl, bc                                    ; $141C
    ld a, [hl]                                    ; $141D
    ld [wNoiseNr43], a                            ; $141E
    ld a, [wNoisePlayStep]                        ; $1421
    ld c, a                                       ; $1424
    ld b, $00                                     ; $1425
    ld hl, wNoiseStereoWidth                      ; $1427
    add hl, bc                                    ; $142A
    ld a, [hl]                                    ; $142B
    push af                                       ; $142C
    and $0f                                       ; $142D
    ld c, a                                       ; $142F
    ld hl, DjSnd_StepNoise_Tbl1452                ; $1430
    add hl, bc                                    ; $1433
    ld a, [wNr51PanShadow]                        ; $1434
    and $77                                       ; $1437
    or [hl]                                       ; $1439
    ld [wNr51PanShadow], a                        ; $143A
    pop af                                        ; $143D
    and $10                                       ; $143E
    srl a                                         ; $1440
    ld hl, wNoiseNr43                             ; $1442
    or [hl]                                       ; $1445
    ld [hl], a                                    ; $1446
    xor a                                         ; $1447
    ld [wRestCounters + $2], a                    ; $1448
    pop af                                        ; $144B
    ldh [hRomBankShadow], a                       ; $144C
    ld [rROMB0], a                                ; $144E
    ret                                           ; $1451



; ================================================================================================================
; DjSnd_StepNoise_Tbl1452
; -- cross-references, generated from the code --
; Data: 3 bytes
; Shown on: mode $1F state $05 (D.J. - performance), mode $1F state $09 (D.J. - page sound1), mode $1F state $0A
;     (D.J. - page sound2), mode $1F state $0B (D.J. - page noise)
; Address taken by: DjSnd_StepNoise
; ================================================================================================================
; C: auto: 3 bytes, bytes; referenced by DjSnd_StepNoise. L3 pass: read in BGB in the scenarios dj_editor 1F:05,
; dj_editor 1F:09, dj_editor_sound2 1F:05, dj_editor_sound2 1F:09 (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
DjSnd_StepNoise_Tbl1452::
    db $80, $88, $08


; ================================================================================================================
; DjSnd_LoadWaveRam
; Packs the 32 samples of `wWaveStaging` (one 4-bit sample a byte) two to a byte into the wave RAM $FF30-$FF3F,
; unrolled; the caller turns the DAC off first.
; -- cross-references, generated from the code --
; Called by: DjSnd_Tick, Mode1F_State03_MenuPerformer
; Takes the address of: wWaveStaging
; ================================================================================================================
; C: writes the 32-nibble staging buffer to wave RAM $FF30-$FF3F
DjSnd_LoadWaveRam::
    ; The first two samples, in one byte.
    ld c, $30                                     ; $1455
    ld hl, wWaveStaging                           ; $1457
    ld a, [hl+]                                   ; $145A
    swap a                                        ; $145B
    or [hl]                                       ; $145D
    ldh [c], a                                    ; $145E

    ; The 15 other bytes, the same way.
    inc hl                                        ; $145F
    inc c                                         ; $1460
    ld a, [hl+]                                   ; $1461
    swap a                                        ; $1462
    or [hl]                                       ; $1464
    ldh [c], a                                    ; $1465
    inc hl                                        ; $1466
    inc c                                         ; $1467
    ld a, [hl+]                                   ; $1468
    swap a                                        ; $1469
    or [hl]                                       ; $146B
    ldh [c], a                                    ; $146C
    inc hl                                        ; $146D
    inc c                                         ; $146E
    ld a, [hl+]                                   ; $146F
    swap a                                        ; $1470
    or [hl]                                       ; $1472
    ldh [c], a                                    ; $1473
    inc hl                                        ; $1474
    inc c                                         ; $1475
    ld a, [hl+]                                   ; $1476
    swap a                                        ; $1477
    or [hl]                                       ; $1479
    ldh [c], a                                    ; $147A
    inc hl                                        ; $147B
    inc c                                         ; $147C
    ld a, [hl+]                                   ; $147D
    swap a                                        ; $147E
    or [hl]                                       ; $1480
    ldh [c], a                                    ; $1481
    inc hl                                        ; $1482
    inc c                                         ; $1483
    ld a, [hl+]                                   ; $1484
    swap a                                        ; $1485
    or [hl]                                       ; $1487
    ldh [c], a                                    ; $1488
    inc hl                                        ; $1489
    inc c                                         ; $148A
    ld a, [hl+]                                   ; $148B
    swap a                                        ; $148C
    or [hl]                                       ; $148E
    ldh [c], a                                    ; $148F
    inc hl                                        ; $1490
    inc c                                         ; $1491
    ld a, [hl+]                                   ; $1492
    swap a                                        ; $1493
    or [hl]                                       ; $1495
    ldh [c], a                                    ; $1496
    inc hl                                        ; $1497
    inc c                                         ; $1498
    ld a, [hl+]                                   ; $1499
    swap a                                        ; $149A
    or [hl]                                       ; $149C
    ldh [c], a                                    ; $149D
    inc hl                                        ; $149E
    inc c                                         ; $149F
    ld a, [hl+]                                   ; $14A0
    swap a                                        ; $14A1
    or [hl]                                       ; $14A3
    ldh [c], a                                    ; $14A4
    inc hl                                        ; $14A5
    inc c                                         ; $14A6
    ld a, [hl+]                                   ; $14A7
    swap a                                        ; $14A8
    or [hl]                                       ; $14AA
    ldh [c], a                                    ; $14AB
    inc hl                                        ; $14AC
    inc c                                         ; $14AD
    ld a, [hl+]                                   ; $14AE
    swap a                                        ; $14AF
    or [hl]                                       ; $14B1
    ldh [c], a                                    ; $14B2
    inc hl                                        ; $14B3
    inc c                                         ; $14B4
    ld a, [hl+]                                   ; $14B5
    swap a                                        ; $14B6
    or [hl]                                       ; $14B8
    ldh [c], a                                    ; $14B9
    inc hl                                        ; $14BA
    inc c                                         ; $14BB
    ld a, [hl+]                                   ; $14BC
    swap a                                        ; $14BD
    or [hl]                                       ; $14BF
    ldh [c], a                                    ; $14C0
    inc hl                                        ; $14C1
    inc c                                         ; $14C2
    ld a, [hl+]                                   ; $14C3
    swap a                                        ; $14C4
    or [hl]                                       ; $14C6
    ldh [c], a                                    ; $14C7
    inc hl                                        ; $14C8
    inc c                                         ; $14C9
    ret                                           ; $14CA



; ================================================================================================================
; DjSnd_BuildWaveStaging
; D.J. editor (mode $1F), the tune player: Copies the selected wave (D985) to the staging buffer minus the volume
; attenuation.
; -- cross-references, generated from the code --
; Called by: DjPerf_ChannelFade, DjS2_Field00_Edit, DjS2_Field00_SyncCursor, Mode1F_State03_MenuPerformer,
;     Mode1F_State08_EditPagesSetup
; Reads: wSound2VolAtten, wSound2WaveLen
; Takes the address of: wWaveStaging
; ================================================================================================================
; C: copies the selected wave (D985) to the staging buffer minus the volume attenuation
DjSnd_BuildWaveStaging::
    ; The address of the selected wave.
    ld a, [wSound2WaveLen]                        ; $14CB
    sla a                                         ; $14CE
    ld c, a                                       ; $14D0
    ld b, $00                                     ; $14D1
    ld hl, DjSnd_WavePtrs                         ; $14D3
    add hl, bc                                    ; $14D6
    ld a, [hl+]                                   ; $14D7
    ld h, [hl]                                    ; $14D8

    ; The attenuation, less one step (never under 0).
    ld l, a                                       ; $14D9
    ld de, wWaveStaging                           ; $14DA
    ld a, [wSound2VolAtten]                       ; $14DD
    sub $01                                       ; $14E0
    jr nc, jr_000_14e5                            ; $14E2

    xor a                                         ; $14E4

jr_000_14e5:
    ld c, a                                       ; $14E5
    ld b, $20                                     ; $14E6

    ; 32 samples, each lowered by it (never under 0).
jr_000_14e8:
    ld a, [hl+]                                   ; $14E8
    sub c                                         ; $14E9
    jr nc, jr_000_14ed                            ; $14EA

    xor a                                         ; $14EC

jr_000_14ed:
    ld [de], a                                    ; $14ED
    inc de                                        ; $14EE
    dec b                                         ; $14EF
    jr nz, jr_000_14e8                            ; $14F0

    ret                                           ; $14F2



; ================================================================================================================
; DjSnd_WavePtrs
; -- cross-references, generated from the code --
; Data: 6 bytes
; Shown on: mode $1F state $03 (D.J. - menu performer), mode $1F state $05 (D.J. - performance), mode $1F state
;     $08 (D.J. - edit pages setup)
; Address taken by: DjSnd_BuildWaveStaging
; ================================================================================================================
; C: pointer table of the built-in waves. L3 pass: not reached by the 206 BGB replays; read in the organic runs of the
; core emulator (coverage/results/merged_state/cov.npz, first read in mode 0E 1F); C: the Japanese bytes with
; relocated pointers only (every differing byte is in a word that maps through ...
DjSnd_WavePtrs::
    db $f9, $14, $19, $15, $65, $d9


; ================================================================================================================
; DjSnd_WaveA
; -- cross-references, generated from the code --
; Data: 32 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: 32 nibbles. L3 pass: not reached by the 206 BGB replays; read in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz, first read in mode 1F)
DjSnd_WaveA::
    db $00, $00, $00, $00, $00, $00, $00, $00, $0f, $0f, $0f, $0f, $0f, $0f, $0f, $0f
    db $00, $00, $00, $00, $00, $00, $00, $00, $0f, $0f, $0f, $0f, $0f, $0f, $0f, $0f


; ================================================================================================================
; DjSnd_WaveB
; -- cross-references, generated from the code --
; Data: 32 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: 32 nibbles. L3 pass: no organic run reached it (BGB replays, BGB scenarios, core organic runs); C from the code:
; wave 2 of DjSnd_WavePtrs (00:14F3, read by the wave loader at 00:14D3)
DjSnd_WaveB::
    dw $0209
    dw $0604
    dw $020b
    dw $040d
    dw $0b09
    dw $0d02
    dw $0904
    dw $0609
    dw $0a06
    dw $0606
    dw $020b
    dw $030d
    dw $0b09
    dw $0d02
    dw $0904
    dw $0609


; ================================================================================================================
; DjSnd_ModulationOnly
; D.J. editor (mode $1F), the tune player: Per-frame vibrato and frequency write when no new step.
; -- cross-references, generated from the code --
; Jumped to from: DjSnd_Tick
; Calls: DjSnd_ModulateSoundI, DjSnd_ModulateSoundII
; Reads: wNr24ControlShadow, wNr34ControlShadow, wNr51PanShadow, wSound1FreqCur, wSound2FreqCur
; Takes the address of: wPerfNr51Mask
; ================================================================================================================
; C: per-frame vibrato and frequency write when no new step
DjSnd_ModulationOnly::
    call DjSnd_ModulateSoundI                     ; $1539
    call DjSnd_ModulateSoundII                    ; $153C

    ; The frequency registers are written from line $80 on, at a fixed place in the frame.
jr_000_153f:
    ldh a, [rLY]                                  ; $153F
    cp $80                                        ; $1541
    jr nz, jr_000_153f                            ; $1543

    ; Bit 7 of NR24 cleared: the new frequency without a restart of the note (SOUND I, channel 2).
    ld a, [wNr24ControlShadow]                    ; $1545
    res 7, a                                      ; $1548
    ld c, a                                       ; $154A
    ld a, [wSound1FreqCur]                        ; $154B
    ldh [rNR23], a                                ; $154E
    ld a, [wSound1FreqCur + $1]                   ; $1550
    or c                                          ; $1553
    ldh [rNR24], a                                ; $1554

    ; The same for SOUND II (channel 3).
    ld a, [wNr34ControlShadow]                    ; $1556
    res 7, a                                      ; $1559
    ld c, a                                       ; $155B
    ld a, [wSound2FreqCur]                        ; $155C
    ldh [rNR33], a                                ; $155F
    ld a, [wSound2FreqCur + $1]                   ; $1561
    or c                                          ; $1564
    ldh [rNR34], a                                ; $1565

    ; Panning: the score's stereo code, with both outputs of channel 1 kept, under the performer's mute mask.
    ld a, [wNr51PanShadow]                        ; $1567
    or $11                                        ; $156A
    ld hl, wPerfNr51Mask                          ; $156C
    and [hl]                                      ; $156F
    ldh [rNR51], a                                ; $1570
    ret                                           ; $1572



; ================================================================================================================
; DjSnd_ModulateSoundI
; The modulation of SOUND I, once a frame: amplitude = depth x the note's modulation base / 256; the 16-bit phase
; advances by (99 - speed) x 128 + $0D80 (so a higher speed value is slower); the wave by mode: 0 a sine of the
; phase's high byte (`Math_Sin`), 1 a square (full amplitude, up or down by bit 7 of the phase), 2 random (a new
; `Rng_Next` value each time bit 6 of the phase changes). `wSound1FreqCur` = the base frequency plus or minus
; amplitude x wave / 256.
; -- cross-references, generated from the code --
; Called by: DjSnd_ModulationOnly
; Calls: Math_MulAL, Math_Sin, Rng_Next
; Reads: wModRandPhase, wSound1FreqBase, wSound1ModBase, wSound1Modulation
; Writes: wModRandPhase, wSound1FreqCur
; Takes the address of: wSound1ModPhase
; ================================================================================================================
; C: vibrato / LFO of SOUND I (sine
DjSnd_ModulateSoundI::
    ld a, [wSound1Modulation]                     ; $1573
    ld l, a                                       ; $1576
    ld a, [wSound1ModBase]                        ; $1577
    call Math_MulAL                               ; $157A
    ld l, h                                       ; $157D
    push hl                                       ; $157E

    ; The phase step from the speed.
    ld a, [wSound1Modulation + $1]                ; $157F
    cpl                                           ; $1582
    add $64                                       ; $1583
    ld l, $80                                     ; $1585
    call Math_MulAL                               ; $1587
    ld bc, $0d80                                  ; $158A
    add hl, bc                                    ; $158D
    ld c, l                                       ; $158E
    ld b, h                                       ; $158F
    ld hl, wSound1ModPhase                        ; $1590
    ld a, [hl]                                    ; $1593
    add c                                         ; $1594
    ld [hl+], a                                   ; $1595
    ld a, [hl]                                    ; $1596
    adc b                                         ; $1597
    ld [hl], a                                    ; $1598

    ; The wave by mode: 0 sine, 1 square, 2 random.
    ld a, [wSound1Modulation + $2]                ; $1599
    and a                                         ; $159C
    jr z, jr_000_15e2                             ; $159D

    dec a                                         ; $159F
    jr z, jr_000_15e8                             ; $15A0

    ld a, [wModRandPhase]                         ; $15A2
    xor [hl]                                      ; $15A5
    bit 6, a                                      ; $15A6
    jr nz, jr_000_15d4                            ; $15A8

    pop hl                                        ; $15AA
    ret                                           ; $15AB


    ; Frequency = base + or - amplitude x wave / 256 (the sign from the wave's flags).
jr_000_15ac:
    pop hl                                        ; $15AC
    push af                                       ; $15AD
    call Math_MulAL                               ; $15AE
    pop af                                        ; $15B1
    jr nz, jr_000_15c4                            ; $15B2

    ld a, [wSound1FreqBase]                       ; $15B4
    add h                                         ; $15B7
    ld [wSound1FreqCur], a                        ; $15B8
    ld a, [wSound1FreqBase + $1]                  ; $15BB
    adc $00                                       ; $15BE
    ld [wSound1FreqCur + $1], a                   ; $15C0
    ret                                           ; $15C3


jr_000_15c4:
    ld a, [wSound1FreqBase]                       ; $15C4
    sub h                                         ; $15C7
    ld [wSound1FreqCur], a                        ; $15C8
    ld a, [wSound1FreqBase + $1]                  ; $15CB
    sbc $00                                       ; $15CE
    ld [wSound1FreqCur + $1], a                   ; $15D0
    ret                                           ; $15D3


jr_000_15d4:
    ld a, [hl]                                    ; $15D4
    ld [wModRandPhase], a                         ; $15D5
    xor a                                         ; $15D8
    push af                                       ; $15D9
    call Rng_Next                                 ; $15DA
    ld c, a                                       ; $15DD
    pop af                                        ; $15DE
    ld a, c                                       ; $15DF
    jr jr_000_15ac                                ; $15E0

jr_000_15e2:
    ld a, [hl]                                    ; $15E2
    call Math_Sin                                 ; $15E3
    jr jr_000_15ac                                ; $15E6

jr_000_15e8:
    ld a, [hl]                                    ; $15E8
    bit 7, a                                      ; $15E9
    ld a, $ff                                     ; $15EB
    jr jr_000_15ac                                ; $15ED


; ================================================================================================================
; DjSnd_ModulateSoundII
; The modulation of SOUND II, the same code as `DjSnd_ModulateSoundI` on the SOUND II variables. (I)
; -- cross-references, generated from the code --
; Called by: DjSnd_ModulationOnly
; Calls: Math_MulAL, Math_Sin, Rng_Next
; Reads: wModRandPhase, wSound2FreqBase, wSound2ModBase, wSound2Modulation
; Writes: wModRandPhase, wSound2FreqCur
; Takes the address of: wSound2ModPhase
; ================================================================================================================
; C: vibrato / LFO of SOUND II
DjSnd_ModulateSoundII::
    ; The speed of the modulation, from the setting and its base.
    ld a, [wSound2Modulation]                     ; $15EF
    ld l, a                                       ; $15F2
    ld a, [wSound2ModBase]                        ; $15F3
    call Math_MulAL                               ; $15F6
    ld l, h                                       ; $15F9
    push hl                                       ; $15FA
    ld a, [wSound2Modulation + $1]                ; $15FB
    cpl                                           ; $15FE
    add $64                                       ; $15FF
    ld l, $80                                     ; $1601
    call Math_MulAL                               ; $1603

    ; The phase moves on.
    ld bc, $0d80                                  ; $1606
    add hl, bc                                    ; $1609
    ld c, l                                       ; $160A
    ld b, h                                       ; $160B
    ld hl, wSound2ModPhase                        ; $160C
    ld a, [hl]                                    ; $160F
    add c                                         ; $1610
    ld [hl+], a                                   ; $1611
    ld a, [hl]                                    ; $1612
    adc b                                         ; $1613
    ld [hl], a                                    ; $1614

    ; The wave: a sine, a square or random steps.
    ld a, [wSound2Modulation + $2]                ; $1615
    and a                                         ; $1618
    jr z, jr_000_165e                             ; $1619

    dec a                                         ; $161B
    jr z, jr_000_1664                             ; $161C

    ; Random: a new value at each half turn.
    ld a, [wModRandPhase + $1]                    ; $161E
    xor [hl]                                      ; $1621
    bit 6, a                                      ; $1622
    jr nz, jr_000_1650                            ; $1624

    pop hl                                        ; $1626
    ret                                           ; $1627


    ; The depth times the wave.
jr_000_1628:
    pop hl                                        ; $1628
    push af                                       ; $1629
    call Math_MulAL                               ; $162A
    pop af                                        ; $162D
    jr nz, jr_000_1640                            ; $162E

    ; Added to the pitch.
    ld a, [wSound2FreqBase]                       ; $1630
    add h                                         ; $1633
    ld [wSound2FreqCur], a                        ; $1634
    ld a, [wSound2FreqBase + $1]                  ; $1637
    adc $00                                       ; $163A
    ld [wSound2FreqCur + $1], a                   ; $163C
    ret                                           ; $163F


    ; Or taken from it, by the sign.
jr_000_1640:
    ld a, [wSound2FreqBase]                       ; $1640
    sub h                                         ; $1643
    ld [wSound2FreqCur], a                        ; $1644
    ld a, [wSound2FreqBase + $1]                  ; $1647
    sbc $00                                       ; $164A
    ld [wSound2FreqCur + $1], a                   ; $164C
    ret                                           ; $164F


    ; The new random value.
jr_000_1650:
    ld a, [hl]                                    ; $1650
    ld [wModRandPhase + $1], a                    ; $1651
    xor a                                         ; $1654
    push af                                       ; $1655
    call Rng_Next                                 ; $1656
    ld c, a                                       ; $1659
    pop af                                        ; $165A
    ld a, c                                       ; $165B
    jr jr_000_1628                                ; $165C

    ; The sine.
jr_000_165e:
    ld a, [hl]                                    ; $165E
    call Math_Sin                                 ; $165F
    jr jr_000_1628                                ; $1662

    ; The square: full depth, up or down.
jr_000_1664:
    ld a, [hl]                                    ; $1664
    bit 7, a                                      ; $1665
    ld a, $ff                                     ; $1667
    jr jr_000_1628                                ; $1669


; ================================================================================================================
; Img_AndMaskTiles_Bank27
; The Game Face's oval: ANDs a block of 8 x 7 tiles (64 x 56 pixels; the image rows are 16 tiles wide, so $80
; bytes are skipped after each row of 8) with the oval mask `Mask_27_6210_Img_AndMaskTiles_Oval`, one mask byte
; for both planes of each pixel line, so everything outside the oval becomes white. The block is picked by
; `wShootPhase` from `Img_AndMaskTiles_Ptrs`. Bank $27 mapped during the work; called by the shooting (variant
; $15).
; -- cross-references, generated from the code --
; Called by: Mode14_State01_LiveView, Mode14_State08_OptionPalette, Shoot_Options_ReadKeysC,
;     Shoot_Options_ReadKeysD
; Reads: hRomBankShadow, wShootPhase
; Writes: hRomBankShadow
; ================================================================================================================
; C: ANDs a 7x8-tile image (pointer from Img_AndMaskTiles_Ptrs indexed by $D7E4) with the mask at 27:6210, 2 image
; bytes per mask byte; callers in bank 6
Img_AndMaskTiles_Bank27::
    ldh a, [hRomBankShadow]                       ; $166B
    push af                                       ; $166D
    ld a, $27                                     ; $166E
    ldh [hRomBankShadow], a                       ; $1670
    ld [rROMB0], a                                ; $1672
    ld a, [wShootPhase]                           ; $1675
    sla a                                         ; $1678
    ld c, a                                       ; $167A
    ld b, $00                                     ; $167B
    ld hl, Img_AndMaskTiles_Ptrs                  ; $167D
    add hl, bc                                    ; $1680
    ld e, [hl]                                    ; $1681
    inc hl                                        ; $1682
    ld d, [hl]                                    ; $1683
    ld hl, Mask_27_6210_Img_AndMaskTiles_Oval     ; $1684
    ld b, $07                                     ; $1687

    ; One tile row: 8 tiles of 8 lines, unrolled 8 lines a tile (each mask byte ANDs the low and the high plane).
jr_000_1689:
    ld c, $08                                     ; $1689

jr_000_168b:
    ld a, [de]                                    ; $168B
    and [hl]                                      ; $168C
    ld [de], a                                    ; $168D
    inc de                                        ; $168E
    ld a, [de]                                    ; $168F
    and [hl]                                      ; $1690
    ld [de], a                                    ; $1691
    inc de                                        ; $1692
    inc hl                                        ; $1693
    ld a, [de]                                    ; $1694
    and [hl]                                      ; $1695
    ld [de], a                                    ; $1696
    inc de                                        ; $1697
    ld a, [de]                                    ; $1698
    and [hl]                                      ; $1699
    ld [de], a                                    ; $169A
    inc de                                        ; $169B
    inc hl                                        ; $169C
    ld a, [de]                                    ; $169D
    and [hl]                                      ; $169E
    ld [de], a                                    ; $169F
    inc de                                        ; $16A0
    ld a, [de]                                    ; $16A1
    and [hl]                                      ; $16A2
    ld [de], a                                    ; $16A3
    inc de                                        ; $16A4
    inc hl                                        ; $16A5
    ld a, [de]                                    ; $16A6
    and [hl]                                      ; $16A7
    ld [de], a                                    ; $16A8
    inc de                                        ; $16A9
    ld a, [de]                                    ; $16AA
    and [hl]                                      ; $16AB
    ld [de], a                                    ; $16AC
    inc de                                        ; $16AD
    inc hl                                        ; $16AE
    ld a, [de]                                    ; $16AF
    and [hl]                                      ; $16B0
    ld [de], a                                    ; $16B1
    inc de                                        ; $16B2
    ld a, [de]                                    ; $16B3
    and [hl]                                      ; $16B4
    ld [de], a                                    ; $16B5
    inc de                                        ; $16B6
    inc hl                                        ; $16B7
    ld a, [de]                                    ; $16B8
    and [hl]                                      ; $16B9
    ld [de], a                                    ; $16BA
    inc de                                        ; $16BB
    ld a, [de]                                    ; $16BC
    and [hl]                                      ; $16BD
    ld [de], a                                    ; $16BE
    inc de                                        ; $16BF
    inc hl                                        ; $16C0
    ld a, [de]                                    ; $16C1
    and [hl]                                      ; $16C2
    ld [de], a                                    ; $16C3
    inc de                                        ; $16C4
    ld a, [de]                                    ; $16C5
    and [hl]                                      ; $16C6
    ld [de], a                                    ; $16C7
    inc de                                        ; $16C8
    inc hl                                        ; $16C9
    ld a, [de]                                    ; $16CA
    and [hl]                                      ; $16CB
    ld [de], a                                    ; $16CC
    inc de                                        ; $16CD
    ld a, [de]                                    ; $16CE
    and [hl]                                      ; $16CF
    ld [de], a                                    ; $16D0
    inc de                                        ; $16D1
    inc hl                                        ; $16D2
    dec c                                         ; $16D3
    jr nz, jr_000_168b                            ; $16D4

    ; Skip the other 8 tiles of the image row.
    ld a, e                                       ; $16D6
    add $80                                       ; $16D7
    ld e, a                                       ; $16D9
    jr nc, jr_000_16dd                            ; $16DA

    inc d                                         ; $16DC

jr_000_16dd:
    dec b                                         ; $16DD
    jr nz, jr_000_1689                            ; $16DE

    pop af                                        ; $16E0
    ldh [hRomBankShadow], a                       ; $16E1
    ld [rROMB0], a                                ; $16E3
    ret                                           ; $16E6



; ================================================================================================================
; Img_AndMaskTiles_Ptrs
; -- cross-references, generated from the code --
; Data: 8 bytes
; Shown on: mode $14 state $01 (Live view and shutter - live view), mode $14 state $07 (Live view and shutter -
;     option palette), mode $14 state $08 (Live view and shutter - option flip effect)
; Address taken by: Img_AndMaskTiles_Bank27
; ================================================================================================================
; C: pointer table indexed by $D7E4 x 2: image pointers for Img_AndMaskTiles_Bank27
Img_AndMaskTiles_Ptrs::
    db $00, $c0, $80, $c0, $00, $c7, $80, $c7


; ================================================================================================================
; Vec_GetPhotoVectorByte
; A < $80: returns byte A of the photo vector in WRAM (the slot / photo number map, docs §3).
; -- cross-references, generated from the code --
; Called by: Photo_LoadHotspotsTranslated_Far, Settings_LoadAnimTranslated_Far
; Takes the address of: wPhotoVectorRam
; ================================================================================================================
; C: A<$80: A = photo_vector_ram[A]. L3 pass: executed in BGB in 55 replay(s) of the organic corpus, modes 0F 12 1A
; (roms/jp_rev_a/experiments/l3_names/)
Vec_GetPhotoVectorByte::
    push bc                                       ; $16EF
    push de                                       ; $16F0
    push hl                                       ; $16F1
    bit 7, a                                      ; $16F2
    jr nz, jr_000_16fe                            ; $16F4

    ; Under $80: the entry of the vector; $80 and above (stock pictures, blank) come back unchanged.
    ld c, a                                       ; $16F6
    ld b, $00                                     ; $16F7
    ld hl, wPhotoVectorRam                        ; $16F9
    add hl, bc                                    ; $16FC
    ld a, [hl]                                    ; $16FD

jr_000_16fe:
    pop hl                                        ; $16FE
    pop de                                        ; $16FF
    pop bc                                        ; $1700
    ret                                           ; $1701



; ================================================================================================================
; Vec_GetPhotoVectorByteFar
; A < $80: the same through a far call to bank 2.
; -- cross-references, generated from the code --
; Called by: Photo_StoreHotspotsTranslated_Far, Settings_StoreAnimTranslated_Far
; Calls: Photo_FindSlot_Far
; Writes: hFarcallAArg
; ================================================================================================================
; C: A<$80: far call 02:444D. L3 pass: executed in BGB in 2 replay(s) of the organic corpus, modes 12
; (roms/jp_rev_a/experiments/l3_names/)
Vec_GetPhotoVectorByteFar::
    push bc                                       ; $1702
    push de                                       ; $1703
    push hl                                       ; $1704
    bit 7, a                                      ; $1705
    jr nz, jr_000_1713                            ; $1707

    ldh [hFarcallAArg], a                         ; $1709
    farcall Photo_FindSlot_Far                    ; $170B

jr_000_1713:
    pop hl                                        ; $1713
    pop de                                        ; $1714
    pop bc                                        ; $1715
    ret                                           ; $1716



; ================================================================================================================
; Gfx_Copy16FromBank10
; Copies glyph A of the font of bank $10 ($7600 + 16 x A) for the printed score sheet.
; -- cross-references, generated from the code --
; Called by: DjPrint_RenderTextRow_CharLoop
; Reads: hRomBankShadow
; Writes: hRomBankShadow
; ================================================================================================================
; C: glyph A of the font table of bank $10 ($7600 + 16 x A, 160 slots up to $7FFF) copied as 16 bytes to DE; the DJ
; print renderer (05:60A2) calls it twice per character: glyph code and code + $10 (an 8x16 character, two tiles one
; over the other, to $C200 + col x 16 and +$130 for the second row), except ...
Gfx_Copy16FromBank10::
    ; BC = 16 x A, the offset of the glyph.
    push bc                                       ; $1717
    push hl                                       ; $1718
    swap a                                        ; $1719
    push af                                       ; $171B
    and $f0                                       ; $171C
    ld c, a                                       ; $171E
    pop af                                        ; $171F
    and $0f                                       ; $1720
    ld b, a                                       ; $1722
    ld hl, Gfx_10_7600_DjPrintFont_Tiles00to2A    ; $1723
    add hl, bc                                    ; $1726
    ldh a, [hRomBankShadow]                       ; $1727
    push af                                       ; $1729
    ld a, $10                                     ; $172A
    ldh [hRomBankShadow], a                       ; $172C
    ld [rROMB0], a                                ; $172E

    ; 16 bytes, unrolled; the destination must not cross a page before the last one (`inc e`).
    REPT 15                                       ; $1731
        ld a, [hl+]
        ld [de], a
        inc e
    ENDR                                         ; 15 copies of 3 bytes
    ld a, [hl+]                                   ; $175E
    ld [de], a                                    ; $175F
    inc de                                        ; $1760
    pop af                                        ; $1761
    ldh [hRomBankShadow], a                       ; $1762
    ld [rROMB0], a                                ; $1764
    pop hl                                        ; $1767
    pop bc                                        ; $1768
    ret                                           ; $1769



; ================================================================================================================
; Sf2_BuildBossMasks
; Space Fever II: builds the three collision masks of the boss at $D000 / $D040 / $D080 from its tiles.
; -- cross-references, generated from the code --
; Called by: SpaceFever_Boss_Init
; Calls: Gfx_BuildCellMask, Sf2_BossVariantToGroup, StockFace_GetGfxPart_Far
; Writes: hFarcallAArg
; Takes the address of: wCollisionMask0, wCollisionMask1, wCollisionMask2
; ================================================================================================================
; C: builds the three boss collision masks at D000/D040/D080 (via 05:7F69 and 16C4 (Japanese ROM)); C: the routine is
; executed in this build's coverage run and at most a quarter of its Japanese instructions are unpaired
Sf2_BuildBossMasks::
    ; One mask per collision frame. The group's pictures are read in the order 2, 0, 1.
    call Sf2_BossVariantToGroup                   ; $176A
    push af                                       ; $176D
    ld c, $02                                     ; $176E
    ldh [hFarcallAArg], a                         ; $1770
    farcall StockFace_GetGfxPart_Far              ; $1772
    ld de, wCollisionMask0                        ; $177A
    call Gfx_BuildCellMask                        ; $177D
    pop af                                        ; $1780
    push af                                       ; $1781
    ld c, $00                                     ; $1782
    ldh [hFarcallAArg], a                         ; $1784
    farcall StockFace_GetGfxPart_Far              ; $1786
    ld de, wCollisionMask1                        ; $178E
    call Gfx_BuildCellMask                        ; $1791
    pop af                                        ; $1794
    ld c, $01                                     ; $1795
    ldh [hFarcallAArg], a                         ; $1797
    farcall StockFace_GetGfxPart_Far              ; $1799
    ld de, wCollisionMask2                        ; $17A1
    call Gfx_BuildCellMask                        ; $17A4
    ret                                           ; $17A7



; ================================================================================================================
; Sf2_BossVariantToGroup
; Space Fever II: the boss variant to its graphics group (variant 2 depends on whether a Game Face exists).
; -- cross-references, generated from the code --
; Called by: Sf2_BuildBossMasks
; Reads: wShootBossVariant
; Takes the address of: wGamefacePresent
; ================================================================================================================
; C: boss variant -> graphics group (variant 2 depends on gameface_present)
Sf2_BossVariantToGroup::
    push bc                                       ; $17A8
    ld a, [wShootBossVariant]                     ; $17A9
    cp $02                                        ; $17AC
    jr nz, jr_000_17b8                            ; $17AE

    ; Variant 2 (the third boss) becomes 3 when there is no Game Face.
    ld hl, wGamefacePresent                       ; $17B0
    bit 0, [hl]                                   ; $17B3
    jr nz, jr_000_17b8                            ; $17B5

    inc a                                         ; $17B7

    ; The group from the table.
jr_000_17b8:
    ld c, a                                       ; $17B8
    ld b, $00                                     ; $17B9
    ld hl, Sf2_BossGroupTable                     ; $17BB
    add hl, bc                                    ; $17BE
    ld a, [hl]                                    ; $17BF
    pop bc                                        ; $17C0
    ret                                           ; $17C1



; ================================================================================================================
; Sf2_BossGroupTable
; -- cross-references, generated from the code --
; Data: 4 bytes
; Address taken by: Sf2_BossVariantToGroup
; ================================================================================================================
; C: 4 bytes
Sf2_BossGroupTable::
    db $05, $04, $06, $01


; ================================================================================================================
; Gfx_BuildCellMask
; ORs each of 56 cells of 16 bytes into one byte: a mask of the non-empty tiles.
; -- cross-references, generated from the code --
; Called by: Sf2_BuildBossMasks
; Reads: hBankTmp, hRomBankShadow
; Writes: hBankTmp, hRomBankShadow
; ================================================================================================================
; C: 56 cells of 16 bytes OR-ed to one byte each (tile non-empty mask)
Gfx_BuildCellMask::
    ; Source under $8000: ROM bank A, the caller's bank kept on the stack; carry marks this case for the end.
    bit 7, h                                      ; $17C6
    jr nz, jr_000_17d9                            ; $17C8

    ldh [hBankTmp], a                             ; $17CA
    ldh a, [hRomBankShadow]                       ; $17CC
    push af                                       ; $17CE
    ldh a, [hBankTmp]                             ; $17CF
    ldh [hRomBankShadow], a                       ; $17D1
    ld [rROMB0], a                                ; $17D3
    scf                                           ; $17D6
    jr jr_000_17dd                                ; $17D7

    ; Source in SRAM: RAM bank A, no carry.
jr_000_17d9:
    ld [rRAMB], a                                 ; $17D9
    and a                                         ; $17DC

jr_000_17dd:
    push af                                       ; $17DD
    ld b, $38                                     ; $17DE

    ; One cell: its 16 bytes ORed together, 0 only when the tile is empty.
jr_000_17e0:
    xor a                                         ; $17E0
    ld c, $10                                     ; $17E1

jr_000_17e3:
    or [hl]                                       ; $17E3
    inc hl                                        ; $17E4
    dec c                                         ; $17E5
    jr nz, jr_000_17e3                            ; $17E6

    ld [de], a                                    ; $17E8
    inc de                                        ; $17E9
    dec b                                         ; $17EA
    jr nz, jr_000_17e0                            ; $17EB

    ; The ROM bank back, if it was changed.
    pop af                                        ; $17ED
    ret nc                                        ; $17EE

    pop af                                        ; $17EF
    ldh [hRomBankShadow], a                       ; $17F0
    ld [rROMB0], a                                ; $17F2
    ret                                           ; $17F5



; ================================================================================================================
; Snd_PlayTagDigits
; Sound (bank 0, the requests to the driver of bank $1F): Splits the slot's image checksum (F34 = sum, F35 = xor
; of the 3,584 photo bytes, copied to $DA8F/$DA90) into four nibbles $DD03-$DD06 and requests sfx1 $10 = the
; P.VOICE; BGB: the four nibbles equal F34/F35 for the 21 copied stock pictures in the slide show (P.VOICE option)
; and for a photo just shot and saved (README 16.27).
; -- cross-references, generated from the code --
; Called by: Mode0D_State06_PlayInit, Mode17_State09_Split_Result, Mode17_State0F_Fusion_Result,
;     Shoot_SavePanoramaShotA, Shoot_SavePanoramaShotB, Shoot_SavePhoto, SlidePlay_ShowNext
; Reads: wTagImageCheck
; Writes: wSndDurTabHi, wSndSfx10Digits
; ================================================================================================================
; C: splits the slot's image checksum (F34 = sum, F35 = xor of the 3,584 photo bytes, copied to $DA8F/$DA90) into four
; nibbles $DD03-$DD06 and requests sfx1 $10 = the P.VOICE; BGB: the four nibbles equal F34/F35 for the 21 copied stock
; pictures in the slide show (P.VOICE option) and for a photo just ...
Snd_PlayTagDigits::
    ; The sum: high nibble, low nibble.
    ld a, [wTagImageCheck]                        ; $17F6
    swap a                                        ; $17F9
    and $0f                                       ; $17FB
    ld [wSndDurTabHi], a                          ; $17FD
    ld a, [wTagImageCheck]                        ; $1800
    and $0f                                       ; $1803
    ld [wSndSfx10Digits], a                       ; $1805
    ld a, [wTagImageCheck + $1]                   ; $1808

    ; The XOR, the same way.
    swap a                                        ; $180B
    and $0f                                       ; $180D
    ld [wSndSfx10Digits + $1], a                  ; $180F
    ld a, [wTagImageCheck + $1]                   ; $1812
    and $0f                                       ; $1815
    ld [wSndSfx10Digits + $2], a                  ; $1817
    play_sfx1 SFX1_TAG_DIGITS_JINGLE              ; $181A
    ret                                           ; $1821



; ================================================================================================================
; ScrollEngine_CopyRowRecords
; The scroll engine (the staff roll of the credits): A = bank, HL = source, DE = row buffer: copies 32-byte row
; records (1 + 3 + 28 bytes) until 18 rows are copied or a record pair closes (first byte non-zero toggles bit 7
; of C); returns the row count in B; only caller 09:403E ScrollEngine_Sub1_FetchRow (credits text scroller, bank
; $29 script).
; -- cross-references, generated from the code --
; Called by: ScrollEngine_Sub1_FetchRow
; Reads: hBankTmp, hRomBankShadow
; Writes: hBankTmp, hRomBankShadow
; ================================================================================================================
; C: A = bank, HL = source, DE = row buffer: copies 32-byte row records (1 + 3 + 28 bytes) until 18 rows are copied or
; a record pair closes (first byte non-zero toggles bit 7 of C); returns the row count in B; only caller 09:403E
; ScrollEngine_Sub1_FetchRow (credits text scroller, bank $29 script); was ...
ScrollEngine_CopyRowRecords::
    ldh [hBankTmp], a                             ; $1822
    ldh a, [hRomBankShadow]                       ; $1824
    push af                                       ; $1826
    ldh a, [hBankTmp]                             ; $1827
    ldh [hRomBankShadow], a                       ; $1829
    ld [rROMB0], a                                ; $182B

    ; B counts the rows, C the open record pairs.
    ld bc, $0000                                  ; $182E

jr_000_1831:
    ld a, [hl+]                                   ; $1831
    ld [de], a                                    ; $1832
    inc de                                        ; $1833
    and a                                         ; $1834
    jr z, jr_000_183b                             ; $1835

    ld a, c                                       ; $1837

    ; A non-zero first byte opens or closes a pair (bit 7 of C).
    xor $80                                       ; $1838
    ld c, a                                       ; $183A

jr_000_183b:
    ld a, [hl+]                                   ; $183B
    ld [de], a                                    ; $183C
    inc de                                        ; $183D
    ld a, [hl+]                                   ; $183E
    ld [de], a                                    ; $183F
    inc de                                        ; $1840
    ld a, [hl+]                                   ; $1841
    ld [de], a                                    ; $1842
    inc de                                        ; $1843
    and a                                         ; $1844
    jr z, jr_000_1848                             ; $1845

    inc c                                         ; $1847

jr_000_1848:
    push bc                                       ; $1848

    ; The 28 text bytes of the row.
    ld b, $07                                     ; $1849

jr_000_184b:
    ld a, [hl+]                                   ; $184B
    ld [de], a                                    ; $184C
    inc de                                        ; $184D
    ld a, [hl+]                                   ; $184E
    ld [de], a                                    ; $184F
    inc de                                        ; $1850
    ld a, [hl+]                                   ; $1851
    ld [de], a                                    ; $1852
    inc de                                        ; $1853
    ld a, [hl+]                                   ; $1854
    ld [de], a                                    ; $1855
    inc de                                        ; $1856
    dec b                                         ; $1857
    jr nz, jr_000_184b                            ; $1858

    pop bc                                        ; $185A
    inc b                                         ; $185B
    ld a, c                                       ; $185C
    bit 7, a                                      ; $185D
    jr nz, jr_000_1865                            ; $185F

    and $7f                                       ; $1861
    jr nz, jr_000_186a                            ; $1863

jr_000_1865:
    ld a, b                                       ; $1865

    ; Stop at 18 rows, or when a pair has closed.
    cp $12                                        ; $1866
    jr nz, jr_000_1831                            ; $1868

jr_000_186a:
    pop af                                        ; $186A
    ldh [hRomBankShadow], a                       ; $186B
    ld [rROMB0], a                                ; $186D
    ret                                           ; $1870



; ================================================================================================================
; Prn_SerialStep
; One step of the packet engine, run at the end of each serial byte (`Prn_SerialIrq`): with the abort flag set,
; nothing; in state 7 (the last byte sent) read the status (`Prn_ReceiveStatus`); else send the next byte: the
; second sync byte, a header or payload byte, a checksum byte, or a trailer byte. Every byte is sent with the
; internal clock (SC = $81). SIOPROC in the prototype's library.
; -- cross-references, generated from the code --
; Called by: Prn_SerialIrq
; Calls: Prn_SendChecksumByte, Prn_SendPacketByte, Prn_SendSyncByte, Prn_SendTrailerByte
; Reads: wPrnAbort, wPrnChkIdx, wPrnDataDone, wPrnHdrDone, wPrnState, wPrnSyncDone
; ================================================================================================================
; C: developers' name SIOPROC (the prototype's older builds, printer library at 2C:6B0B, the code the same; alias, I
; for this ROM); one serial IRQ step of the printer packet state machine
Prn_SerialStep::
    ld a, [wPrnAbort]                             ; $1871
    and a                                         ; $1874
    jp nz, Prn_ReceiveStatus_Ret                  ; $1875

    ld a, [wPrnState]                             ; $1878
    cp $07                                        ; $187B
    jp z, Prn_ReceiveStatus                       ; $187D

    ; Sync bytes first, then header and payload, then the 2 checksum bytes, then the 2 trailer bytes.
    ld a, [wPrnSyncDone]                          ; $1880
    and a                                         ; $1883
    jr nz, jr_000_188c                            ; $1884

    call Prn_SendSyncByte                         ; $1886
    jp Prn_SerialStep_Exit                        ; $1889


jr_000_188c:
    ld a, [wPrnHdrDone]                           ; $188C
    and a                                         ; $188F
    jr z, jr_000_18a9                             ; $1890

    ld a, [wPrnDataDone]                          ; $1892
    and a                                         ; $1895
    jr z, jr_000_18a9                             ; $1896

    ld a, [wPrnChkIdx]                            ; $1898
    cp $02                                        ; $189B
    jr z, jr_000_18a4                             ; $189D

    call Prn_SendChecksumByte                     ; $189F
    jr jr_000_18ac                                ; $18A2

jr_000_18a4:
    call Prn_SendTrailerByte                      ; $18A4
    jr jr_000_18ac                                ; $18A7

jr_000_18a9:
    call Prn_SendPacketByte                       ; $18A9

jr_000_18ac:
    jp Prn_SerialStep_Exit                        ; $18AC



; ================================================================================================================
; Prn_SendSyncByte
; Sends sync byte `wPrnTxIdx` of `Prn_SyncBytes` ($88, $33); after the second, clears the index and sets
; `wPrnSyncDone`. PREAMBLETRANS in the prototype's library.
; -- cross-references, generated from the code --
; Called by: Prn_SerialStep
; Reads: wPrnTxIdx
; Writes: wPrnSyncDone, wPrnTxIdx
; Takes the address of: wPrnTxIdx
; ================================================================================================================
; C: developers' name PREAMBLETRANS (the prototype's older builds, printer library at 2C:6B49, the code the same;
; alias, I for this ROM); sends $88 $33
Prn_SendSyncByte::
    ; The next sync byte into SB; the index moves on.
    ld hl, wPrnTxIdx                              ; $18AF
    ld c, [hl]                                    ; $18B2
    inc [hl]                                      ; $18B3
    ld b, $00                                     ; $18B4
    ld hl, Prn_SyncBytes                          ; $18B6
    add hl, bc                                    ; $18B9
    ld a, [hl]                                    ; $18BA
    ldh [rSB], a                                  ; $18BB

    ; Started on the internal clock. After the second byte, the sync phase is over.
    ld a, SCF_SOURCE                              ; $18BD
    ldh [rSC], a                                  ; $18BF
    ld a, SCF_START | SCF_SOURCE                  ; $18C1
    ldh [rSC], a                                  ; $18C3
    ld a, [wPrnTxIdx]                             ; $18C5
    cp $02                                        ; $18C8
    ret nz                                        ; $18CA

    xor a                                         ; $18CB
    ld [wPrnTxIdx], a                             ; $18CC
    inc a                                         ; $18CF
    ld [wPrnSyncDone], a                          ; $18D0
    ret                                           ; $18D3



; ================================================================================================================
; Prn_SendPacketByte
; Sends byte `wPrnTxIdx` of the current source (`wPrnSrcPtr`) and adds it to the 16-bit `wPrnChecksum`; keeps the
; byte received for the previous one in `wPrnPrevRx`. At the end of the source (`wPrnTargetLen`): after the header
; of a DATA packet it switches the source to the payload (`wPrnDataPtr`, `wPrnDataLen`); after the payload it puts
; the header back (`Prn_RestoreHeaderPtr`) and the checksum follows. A packet without payload (INIT, PRINT,
; INQUIRY, empty DATA: their 8 or 12 bytes already hold the checksum and the two trailer bytes) ends here: the
; reply to the second-last byte goes to `wPrnDevId`, state 7, so the next interrupt reads the status. TRANSMIT in
; the prototype's library.
; -- cross-references, generated from the code --
; Called by: Prn_SerialStep
; Calls: Prn_ResetPacketState, Prn_RestoreHeaderPtr
; Reads: wPrnChecksum, wPrnDataLen, wPrnDataPtr, wPrnHasData, wPrnPrevRx, wPrnSrcPtr, wPrnState, wPrnTargetLen (+
;     1 more)
; Writes: wPrnChecksum, wPrnDevId, wPrnPrevRx, wPrnSrcPtr, wPrnState, wPrnTargetLen, wPrnTxIdx, wPrnTxPhase
; Takes the address of: wPrnDataDone, wPrnHdrDone, wPrnTxIdx
; ================================================================================================================
; C: developers' name TRANSMIT (the prototype's older builds, printer library at 2C:6B6E, the code 95 % the same;
; alias, I for this ROM); sends one header/data byte and adds it to the checksum
Prn_SendPacketByte::
    ; Send the byte, add it to the checksum.
    ld a, [wPrnTxIdx]                             ; $18D4
    ld c, a                                       ; $18D7
    ld a, [wPrnTxIdx + $1]                        ; $18D8
    ld b, a                                       ; $18DB
    ld a, [wPrnSrcPtr]                            ; $18DC
    ld l, a                                       ; $18DF
    ld a, [wPrnSrcPtr + $1]                       ; $18E0
    ld h, a                                       ; $18E3
    add hl, bc                                    ; $18E4
    ldh a, [rSB]                                  ; $18E5
    ld [wPrnPrevRx], a                            ; $18E7
    ld a, [hl]                                    ; $18EA
    ldh [rSB], a                                  ; $18EB
    ld l, a                                       ; $18ED
    ld a, [wPrnChecksum]                          ; $18EE
    add l                                         ; $18F1
    ld [wPrnChecksum], a                          ; $18F2
    ld a, [wPrnChecksum + $1]                     ; $18F5
    adc $00                                       ; $18F8
    ld [wPrnChecksum + $1], a                     ; $18FA
    ld a, SCF_SOURCE                              ; $18FD
    ldh [rSC], a                                  ; $18FF
    ld a, SCF_START | SCF_SOURCE                  ; $1901
    ldh [rSC], a                                  ; $1903

    ; Index + 1; end of the current source?
    ld hl, wPrnTxIdx                              ; $1905
    inc [hl]                                      ; $1908
    jr nz, jr_000_190d                            ; $1909

    inc hl                                        ; $190B
    inc [hl]                                      ; $190C

jr_000_190d:
    ld hl, wPrnTxIdx                              ; $190D
    ld a, [wPrnTargetLen]                         ; $1910
    cp [hl]                                       ; $1913
    jr nz, jr_000_191d                            ; $1914

    inc hl                                        ; $1916
    ld a, [wPrnTargetLen + $1]                    ; $1917
    cp [hl]                                       ; $191A
    jr z, jr_000_191f                             ; $191B

jr_000_191d:
    jr jr_000_195d                                ; $191D

    ; End of the header (or of the payload): count it.
jr_000_191f:
    ld hl, wPrnHdrDone                            ; $191F
    ld a, [hl]                                    ; $1922
    and a                                         ; $1923
    jr z, jr_000_1929                             ; $1924

    ld hl, wPrnDataDone                           ; $1926

jr_000_1929:
    inc [hl]                                      ; $1929

    ; A DATA packet whose payload is not yet sent: the payload is the next source.
    ld a, [wPrnHasData]                           ; $192A
    and a                                         ; $192D
    jr z, jr_000_1962                             ; $192E

    ld a, [wPrnState]                             ; $1930
    cp $06                                        ; $1933
    jr z, jr_000_1962                             ; $1935

    ld hl, wPrnDataDone                           ; $1937
    ld a, [hl]                                    ; $193A
    and a                                         ; $193B
    jr nz, jr_000_195e                            ; $193C

    xor a                                         ; $193E
    ld [wPrnTxIdx], a                             ; $193F
    ld [wPrnTxIdx + $1], a                        ; $1942
    ld a, [wPrnDataPtr]                           ; $1945
    ld [wPrnSrcPtr], a                            ; $1948
    ld a, [wPrnDataPtr + $1]                      ; $194B
    ld [wPrnSrcPtr + $1], a                       ; $194E
    ld a, [wPrnDataLen]                           ; $1951
    ld [wPrnTargetLen], a                         ; $1954
    ld a, [wPrnDataLen + $1]                      ; $1957
    ld [wPrnTargetLen + $1], a                    ; $195A

jr_000_195d:
    ret                                           ; $195D


jr_000_195e:
    call Prn_RestoreHeaderPtr                     ; $195E
    ret                                           ; $1961


    ; No payload: the packet already ended with its checksum and trailer; keep the $81 device byte and wait for the
    ; status byte.
jr_000_1962:
    ld a, [wPrnPrevRx]                            ; $1962
    ld [wPrnDevId], a                             ; $1965

jr_000_1968:
    ld a, $07                                     ; $1968
    ld [wPrnState], a                             ; $196A
    ld a, $01                                     ; $196D
    ld [wPrnTxPhase], a                           ; $196F
    call Prn_ResetPacketState                     ; $1972


; ================================================================================================================
; Prn_RestoreHeaderPtr
; Puts the packet's header pointer and length back as the current source (`wPrnSrcPtr`, `wPrnTargetLen`), so the
; next packet built from it, or a retry, starts at the header. FORRETRY_DATATRANS in the prototype's library.
; -- cross-references, generated from the code --
; Called by: Prn_SendPacketByte
; Reads: wPrnHdrLen, wPrnHdrPtr
; Writes: wPrnSrcPtr, wPrnTargetLen
; ================================================================================================================
; C: developers' name FORRETRY_DATATRANS (the prototype's older builds, printer library at 2C:6C0F, the code the same;
; alias, I for this ROM); restores length and pointer for the next section
Prn_RestoreHeaderPtr::
    ld a, [wPrnHdrLen]                            ; $1975
    ld [wPrnTargetLen], a                         ; $1978
    ld a, [wPrnHdrLen + $1]                       ; $197B
    ld [wPrnTargetLen + $1], a                    ; $197E
    ld a, [wPrnHdrPtr]                            ; $1981
    ld [wPrnSrcPtr], a                            ; $1984
    ld a, [wPrnHdrPtr + $1]                       ; $1987
    ld [wPrnSrcPtr + $1], a                       ; $198A
    ret                                           ; $198D



; ================================================================================================================
; Prn_SendChecksumByte
; Sends checksum byte A (0 = low, 1 = high) of `wPrnChecksum`, the sum of the header and payload bytes, and moves
; `wPrnChkIdx` on. TRANSCHECKSUM in the prototype's library.
; -- cross-references, generated from the code --
; Called by: Prn_SerialStep
; Takes the address of: wPrnChecksum, wPrnChkIdx
; ================================================================================================================
; C: developers' name TRANSCHECKSUM (the prototype's older builds, printer library at 2C:6C28, the code the same;
; alias, I for this ROM)
Prn_SendChecksumByte::
    ; The low or the high byte of the sum, sent on the internal clock.
    ld c, a                                       ; $198E
    ld b, $00                                     ; $198F
    ld hl, wPrnChecksum                           ; $1991
    add hl, bc                                    ; $1994
    ld a, [hl]                                    ; $1995
    ldh [rSB], a                                  ; $1996
    ld a, SCF_SOURCE                              ; $1998
    ldh [rSC], a                                  ; $199A
    ld a, SCF_START | SCF_SOURCE                  ; $199C
    ldh [rSC], a                                  ; $199E
    ld hl, wPrnChkIdx                             ; $19A0
    inc [hl]                                      ; $19A3
    ret                                           ; $19A4



; ================================================================================================================
; Prn_SendTrailerByte
; Sends a 0 trailer byte and keeps the byte the printer returned for the previous one in `wPrnDevId` (for the
; second trailer: $81, the printer's device byte); after the second, state 7: the reply to it is the status, read
; by `Prn_ReceiveStatus`. TRANSDUMMY in the prototype's library.
; -- cross-references, generated from the code --
; Called by: Prn_SerialStep
; Writes: wPrnDevId
; Takes the address of: wPrnTrailCnt
; ================================================================================================================
; C: developers' name TRANSDUMMY (the prototype's older builds, printer library at 2C:6C3F, the code the same; alias,
; I for this ROM); two dummy bytes after the checksum; reads device id
Prn_SendTrailerByte::
    ; SB still holds the printer's reply to the byte before: kept, then a 0 is sent.
    ldh a, [rSB]                                  ; $19A5
    ld [wPrnDevId], a                             ; $19A7
    xor a                                         ; $19AA
    ldh [rSB], a                                  ; $19AB
    ld a, SCF_SOURCE                              ; $19AD
    ldh [rSC], a                                  ; $19AF
    ld a, SCF_START | SCF_SOURCE                  ; $19B1
    ldh [rSC], a                                  ; $19B3

    ; After the second trailer, on to the last state of the packet.
    ld hl, wPrnTrailCnt                           ; $19B5
    inc [hl]                                      ; $19B8
    ld a, [hl]                                    ; $19B9
    cp $02                                        ; $19BA
    jr z, jr_000_1968                             ; $19BC

    ret                                           ; $19BE



; ================================================================================================================
; Prn_ReceiveStatus
; End of a packet: keeps the packet type in `wPrnLastType` and the previous status in `wPrinterPrevStatus`, reads
; the status byte. $FF (no printer): state 0. Bit 1 (busy): `wPrnBusySeen`. Bit 4 (packet error): state 0, else
; state 1 (printer ready). Phase 2 (packet done) in every case; the busy flag `wPrnTxBusy` is cleared except after
; a DATA packet, which `Prn_SendData` ends. GETPRINTERSTATUS in the prototype's library.
; -- cross-references, generated from the code --
; Jumped to from: Prn_SerialStep
; Reads: wPrnHasData, wPrnPktType, wPrnStatus
; Writes: wPrinterPrevStatus, wPrnBusySeen, wPrnLastType, wPrnState, wPrnStatus, wPrnTxBusy, wPrnTxPhase
; ================================================================================================================
; C: developers' name GETPRINTERSTATUS (the prototype's older builds, printer library at 2C:6C59, the code 90 % the
; same; alias, I for this ROM); end of packet: stores the status byte and sets the engine state
Prn_ReceiveStatus::
    ld a, [wPrnPktType]                           ; $19BF
    ld [wPrnLastType], a                          ; $19C2
    ld a, [wPrnStatus]                            ; $19C5
    ld [wPrinterPrevStatus + $1], a               ; $19C8
    cp $ff                                        ; $19CB
    jr z, jr_000_19d2                             ; $19CD

    ld [wPrinterPrevStatus], a                    ; $19CF

    ; The status byte (the reply to the second trailer byte).
jr_000_19d2:
    ldh a, [rSB]                                  ; $19D2
    ld [wPrnStatus], a                            ; $19D4
    cp $ff                                        ; $19D7
    jr nz, jr_000_19e7                            ; $19D9

    ld a, $00                                     ; $19DB
    ld [wPrnTxBusy], a                            ; $19DD
    ld [wPrnState], a                             ; $19E0
    ld a, $02                                     ; $19E3
    jr jr_000_19ff                                ; $19E5

    ; Bit 1, the printer is printing.
jr_000_19e7:
    bit 1, a                                      ; $19E7
    jr z, jr_000_19f0                             ; $19E9

    ld a, $01                                     ; $19EB
    ld [wPrnBusySeen], a                          ; $19ED

    ; Bit 4, packet error: state 0; else state 1.
jr_000_19f0:
    bit 4, a                                      ; $19F0
    ld a, $00                                     ; $19F2
    ld [wPrnState], a                             ; $19F4
    ld a, $01                                     ; $19F7
    jr nz, jr_000_19fe                            ; $19F9

    ld [wPrnState], a                             ; $19FB

jr_000_19fe:
    inc a                                         ; $19FE

jr_000_19ff:
    ld [wPrnTxPhase], a                           ; $19FF
    ld a, [wPrnHasData]                           ; $1A02
    and a                                         ; $1A05
    jr nz, Prn_ReceiveStatus_Ret                  ; $1A06

    xor a                                         ; $1A08
    ld [wPrnTxBusy], a                            ; $1A09


; ================================================================================================================
; Prn_ReceiveStatus_Ret
; The shared `ret` of the status tail, also taken by `Prn_SerialStep` when the abort flag is set.
; -- cross-references, generated from the code --
; Jumped to from: Prn_ReceiveStatus, Prn_SerialStep
; ================================================================================================================
; C: RET shared by the status-byte tail of Prn_SerialStep (taken when the abort flag DC3C is set) (branch target; code
; read)
Prn_ReceiveStatus_Ret::
    ret                                           ; $1A0C



; ================================================================================================================
; Prn_StopSerial_Dead
; Dead bytes inside the printer engine: nothing jumps here (kept as code). (I)
; -- cross-references, generated from the code --
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: unreferenced; L3 unref: no routine of this build names it; evidence I: the Japanese label Prn_StopSerial_Dead
; (00:190B) is I; non-use cannot be proven, so the tag stays I
Prn_StopSerial_Dead::
    xor a                                         ; $1A0D
    ldh [rSC], a                                  ; $1A0E


; ================================================================================================================
; Prn_SerialStep_Exit
; A shared `ret` of the sync-byte and packet-byte branches of `Prn_SerialStep`.
; -- cross-references, generated from the code --
; Jumped to from: Prn_SerialStep
; ================================================================================================================
; C: RET at 1A10 shared by the live sync-byte and packet-byte branches of Prn_SerialStep (the dead Prn_StopSerial_Dead
; bytes sit around it) (branch target; code read)
Prn_SerialStep_Exit::
    ret                                           ; $1A10



; ================================================================================================================
; Prn_StopSerial2_Dead
; Dead bytes inside the printer engine: nothing jumps here (kept as code). (I)
; -- cross-references, generated from the code --
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: unreferenced; L3 unref: no routine of this build names it; evidence I: the Japanese label Prn_StopSerial2_Dead
; (00:190F) is I; non-use cannot be proven, so the tag stays I
Prn_StopSerial2_Dead::
    xor a                                         ; $1A11
    ldh [rSC], a                                  ; $1A12
    ldh [rSB], a                                  ; $1A14


; ================================================================================================================
; Prn_EngineStop
; Stops the printer engine: serial port off, state 0, status and device byte $FF (no printer known), transmit
; flags and packet state cleared. SIOINITIALIZE in the prototype's library.
; -- cross-references, generated from the code --
; Called by: DjPrint_Job, Mode1D_Abort, Mode1D_State07_WaitPrinted, Mode1D_UserCancel
; Calls: Prn_ClearTxFlags
; Writes: wPrnDevId, wPrnState, wPrnStatus
; ================================================================================================================
; C: developers' name SIOINITIALIZE (the prototype's older builds, printer library at 2C:6CE5, the code 90 % the same;
; alias, I for this ROM); clears serial and state; status = $FF
Prn_EngineStop::
    xor a                                         ; $1A16
    ldh [rSB], a                                  ; $1A17
    ldh [rSC], a                                  ; $1A19
    ld [wPrnState], a                             ; $1A1B
    dec a                                         ; $1A1E
    ld [wPrnStatus], a                            ; $1A1F
    ld [wPrnDevId], a                             ; $1A22
    call Prn_ClearTxFlags                         ; $1A25
    ret                                           ; $1A28



; ================================================================================================================
; Prn_ClearTxFlags
; Clears the transmit phase, `wPrnIrqSeen` and `wPrnTxBusy`, then the packet state (falls into
; `Prn_ResetPacketState`). SIOFLAGINIT in the prototype's library.
; -- cross-references, generated from the code --
; Called by: Prn_EngineStop
; Writes: wPrnIrqSeen, wPrnTxBusy, wPrnTxPhase
; ================================================================================================================
; C: developers' name SIOFLAGINIT (the prototype's older builds, printer library at 2C:6CFD, the code the same; alias,
; I for this ROM)
Prn_ClearTxFlags::
    xor a                                         ; $1A29
    ld [wPrnTxPhase], a                           ; $1A2A
    ld [wPrnIrqSeen], a                           ; $1A2D
    ld [wPrnTxBusy], a                            ; $1A30


; ================================================================================================================
; Prn_ResetPacketState
; Clears the per-packet state: sync, header and payload done, checksum index and sum, trailer count, byte index,
; the abort flag and `wPrnBusySeen`. CLEARFLAGS in the prototype's library.
; -- cross-references, generated from the code --
; Called by: Prn_QueuePacket, Prn_SendPacketByte
; Writes: wPrnAbort, wPrnBusySeen, wPrnChecksum, wPrnChkIdx, wPrnDataDone, wPrnHdrDone, wPrnSyncDone, wPrnTrailCnt
;     (+ 1 more)
; ================================================================================================================
; C: developers' name CLEARFLAGS (the prototype's older builds, printer library at 2C:6D07, the code 96 % the same;
; alias, I for this ROM)
Prn_ResetPacketState::
    ; One 0 for each; the printer's state and status are not touched.
    xor a                                         ; $1A33
    ld [wPrnSyncDone], a                          ; $1A34
    ld [wPrnHdrDone], a                           ; $1A37
    ld [wPrnDataDone], a                          ; $1A3A
    ld [wPrnChkIdx], a                            ; $1A3D
    ld [wPrnTrailCnt], a                          ; $1A40
    ld [wPrnChecksum], a                          ; $1A43
    ld [wPrnChecksum + $1], a                     ; $1A46
    ld [wPrnTxIdx], a                             ; $1A49
    ld [wPrnTxIdx + $1], a                        ; $1A4C
    ld [wPrnAbort], a                             ; $1A4F
    ld [wPrnBusySeen], a                          ; $1A52
    ret                                           ; $1A55



; ================================================================================================================
; Prn_SendInit
; Sends INITIALIZE when the engine is free: a packet in flight, or a previous INIT, must first be finished
; (`Prn_CheckTxDone`; its carry means send again). Returns A: $F0 sending, else what `Prn_CheckTxDone` returned.
; `Prn_StartTransmit` sends INIT only in state 0, i.e. while no printer has answered. CONNECTPRN in the
; prototype's library.
; -- cross-references, generated from the code --
; Called by: DjPrint_SendInitWait, Mode1D_State02_SendInit
; Calls: Prn_CheckTxDone, Prn_QueueInit
; Reads: wPrnLastType, wPrnTxBusy
; ================================================================================================================
; C: developers' name CONNECTPRN (the prototype's older builds, printer library at 2C:6D27, the code the same; alias,
; I for this ROM); queues the INITIALIZE command (A=0 ready)
Prn_SendInit::
    ld a, [wPrnTxBusy]                            ; $1A56
    and a                                         ; $1A59
    jr z, jr_000_1a60                             ; $1A5A

    call Prn_CheckTxDone                          ; $1A5C
    ret nc                                        ; $1A5F

jr_000_1a60:
    ld a, [wPrnLastType]                          ; $1A60
    cp $01                                        ; $1A63
    jr nz, jr_000_1a6b                            ; $1A65

    call Prn_CheckTxDone                          ; $1A67
    ret nc                                        ; $1A6A

jr_000_1a6b:
    call Prn_QueueInit                            ; $1A6B
    jp Prn_StartTransmit                          ; $1A6E



; ================================================================================================================
; Prn_CheckTxDone
; Whether the last packet has ended and what the printer said. Phase not 2: A = $F0 (still sending), carry clear.
; Ended: poll counter and last type cleared, state 1; then status $FF: state 0, A = $FF; bit 0 (checksum error) or
; bit 1 (busy): carry set, the caller sends the packet again; bit 4 (packet error): state 0, A = status; else A =
; status. CHECKENDOFTRANS in the prototype's library.
; -- cross-references, generated from the code --
; Called by: Prn_SendBreak_Dead, Prn_SendInit, Prn_SendInquiry, Prn_SendPrint
; Reads: wPrnStatus, wPrnTxPhase
; Writes: wPrnLastType, wPrnPollCnt, wPrnState
; ================================================================================================================
; C: developers' name CHECKENDOFTRANS (the prototype's older builds, printer library at 2C:6D42, the code 81 % the
; same; alias, I for this ROM); completion routine: carry = packet must be re-sent
Prn_CheckTxDone::
    ld a, [wPrnTxPhase]                           ; $1A71
    cp $02                                        ; $1A74
    jr nz, jr_000_1ab0                            ; $1A76

    xor a                                         ; $1A78
    ld [wPrnPollCnt], a                           ; $1A79
    ld [wPrnLastType], a                          ; $1A7C
    inc a                                         ; $1A7F
    ld [wPrnState], a                             ; $1A80
    ld a, [wPrnStatus]                            ; $1A83
    cp $ff                                        ; $1A86
    jr z, jr_000_1aa9                             ; $1A88

    ; Checksum error or busy: send again (carry).
    bit 0, a                                      ; $1A8A
    jr nz, jr_000_1aa2                            ; $1A8C

    bit 1, a                                      ; $1A8E
    jr nz, jr_000_1aa2                            ; $1A90

    ; Packet error: back to state 0.
    bit 4, a                                      ; $1A92
    jr z, jr_000_1aae                             ; $1A94

    xor a                                         ; $1A96
    ld [wPrnState], a                             ; $1A97
    ld [wPrnLastType], a                          ; $1A9A
    ld a, [wPrnStatus]                            ; $1A9D
    jr jr_000_1aae                                ; $1AA0

jr_000_1aa2:
    scf                                           ; $1AA2
    ret                                           ; $1AA3



; ================================================================================================================
; Prn_Unused1AA4
; Bytes of `Prn_CheckTxDone` with no entry from the code (last type 0); nothing jumps to its start. The live code
; resumes at its sixth byte, the target of two exits of the routine. (I)
; -- cross-references, generated from the code --
; Writes: wPrnLastType, wPrnState
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: unreferenced; L3 unref: no routine of this build names it; evidence I: the Japanese label Prn_Unused19A2
; (00:19A2) is I; non-use cannot be proven, so the tag stays I
Prn_Unused1AA4::
    xor a                                         ; $1AA4
    ld [wPrnLastType], a                          ; $1AA5
    dec a                                         ; $1AA8

jr_000_1aa9:
    inc a                                         ; $1AA9
    ld [wPrnState], a                             ; $1AAA
    dec a                                         ; $1AAD

jr_000_1aae:
    and a                                         ; $1AAE
    ret                                           ; $1AAF


jr_000_1ab0:
    xor a                                         ; $1AB0
    ld a, $f0                                     ; $1AB1
    ret                                           ; $1AB3



; ================================================================================================================
; Prn_SendPrint
; Sends PRINT (sheets, margins, palette, exposure: `Prn_QueuePrint`) when the printer is ready (state 1 or 2) and
; not busy: A = $FF in state 0 (no printer), $F0 while busy or sending; a previous PRINT must have ended first.
; INSTRUCTPRN in the prototype's library.
; -- cross-references, generated from the code --
; Called by: DjPrint_SendPrint, Mode1D_State05_SendPrint
; Calls: Prn_CheckTxDone, Prn_QueuePrint
; Reads: wPrnBusySeen, wPrnLastType, wPrnState, wPrnStatus, wPrnTxBusy
; ================================================================================================================
; C: developers' name INSTRUCTPRN (the prototype's older builds, printer library at 2C:6D85, the code 94 % the same;
; alias, I for this ROM); queues the PRINT command; returns $F0 while busy
Prn_SendPrint::
    ; Allowed in states 1 and 2 only.
    ld a, [wPrnState]                             ; $1AB4
    cp $01                                        ; $1AB7
    jr z, jr_000_1ac6                             ; $1AB9

    cp $02                                        ; $1ABB
    jr z, jr_000_1ac6                             ; $1ABD

    ; State 0, no printer: $FF.
    and a                                         ; $1ABF
    ld a, $ff                                     ; $1AC0
    ret z                                         ; $1AC2

    ; Busy: $F0, the caller tries again on the next frame.
jr_000_1ac3:
    ld a, $f0                                     ; $1AC3
    ret                                           ; $1AC5


    ; The printer must be neither busy nor in the middle of a packet.
jr_000_1ac6:
    ld a, [wPrnBusySeen]                          ; $1AC6
    and a                                         ; $1AC9
    jr nz, jr_000_1ac3                            ; $1ACA

    ld a, [wPrnTxBusy]                            ; $1ACC
    and a                                         ; $1ACF
    jr z, jr_000_1ad6                             ; $1AD0

    call Prn_CheckTxDone                          ; $1AD2
    ret nc                                        ; $1AD5

    ; A previous PRINT must have ended.
jr_000_1ad6:
    ld a, [wPrnLastType]                          ; $1AD6
    cp $02                                        ; $1AD9
    jr nz, jr_000_1ae1                            ; $1ADB

    call Prn_CheckTxDone                          ; $1ADD
    ret nc                                        ; $1AE0

    ; No answer from the printer: return with A = $FF.
jr_000_1ae1:
    ld a, [wPrnStatus]                            ; $1AE1
    cp $ff                                        ; $1AE4
    ret z                                         ; $1AE6

    call Prn_QueuePrint                           ; $1AE7
    jp Prn_StartTransmit                          ; $1AEA



; ================================================================================================================
; Prn_SendData
; Sends the image as DATA packets, one call per frame of the print job. First call (no packet in flight): A =
; number of bands, HL = the first band; the counter `wPrnChunkCnt` = bands + 1, the first band queued ($280 bytes,
; or with compression on the length from `wPrinterLenTable`). Later calls, after each DATA has ended: status bit 4
; aborts (`wPrnAbort`); bit 1 (busy) sends the same band again from the same pointer; bit 0 (checksum error) moves
; on without counting the band (docs §17.10: the error arrives one packet late); otherwise the band is counted.
; When only the last count is left, the empty DATA packet if `wPrnLastChunk` is set. Returns A = $F0 while
; sending, else the status. In state 0 returns the status at once. (DATA packets are sent in state 1 or 3.)
; -- cross-references, generated from the code --
; Called by: DjPrint_SendBand, Mode1D_State04_SendBand
; Reads: wPrnChunkCnt, wPrnCompEnable, wPrnState, wPrnStatus, wPrnTxBusy
; Writes: wPrnBandCompFlag, wPrnBandPtrCopy, wPrnChunkCnt
; Takes the address of: wPrinterDc0cTable, wPrinterLenTable
; ================================================================================================================
; C: queues a DATA packet (HL = band
Prn_SendData::
    ld c, a                                       ; $1AED
    ld a, [wPrnState]                             ; $1AEE
    and a                                         ; $1AF1
    ld a, [wPrnStatus]                            ; $1AF2
    ret z                                         ; $1AF5

    ld a, [wPrnState]                             ; $1AF6
    cp $01                                        ; $1AF9
    jr z, jr_000_1b04                             ; $1AFB

    cp $03                                        ; $1AFD
    jr z, jr_000_1b04                             ; $1AFF

    ld a, $f0                                     ; $1B01
    ret                                           ; $1B03


    ; First call: counter, band pointer, compression flag and length of the first band.
jr_000_1b04:
    ld a, [wPrnTxBusy]                            ; $1B04
    and a                                         ; $1B07
    jr nz, jr_000_1b53                            ; $1B08

    ld a, c                                       ; $1B0A
    inc a                                         ; $1B0B
    ld [wPrnChunkCnt], a                          ; $1B0C
    ld a, l                                       ; $1B0F
    ld [wPrnBandPtrCopy], a                       ; $1B10
    ld a, h                                       ; $1B13
    ld [wPrnBandPtrCopy + $1], a                  ; $1B14
    ld a, [wPrnStatus]                            ; $1B17
    cp $ff                                        ; $1B1A
    ret z                                         ; $1B1C

    ld a, [wPrnCompEnable]                        ; $1B1D
    ld [wPrnBandCompFlag], a                      ; $1B20
    and a                                         ; $1B23
    jr z, jr_000_1b4a                             ; $1B24

    ld a, [wPrnChunkCnt]                          ; $1B26
    dec a                                         ; $1B29
    dec a                                         ; $1B2A
    push af                                       ; $1B2B
    ld c, a                                       ; $1B2C
    ld b, $00                                     ; $1B2D
    push hl                                       ; $1B2F
    ld hl, wPrinterDc0cTable                      ; $1B30
    add hl, bc                                    ; $1B33
    ld a, [hl]                                    ; $1B34
    pop hl                                        ; $1B35
    ld [wPrnBandCompFlag], a                      ; $1B36
    pop af                                        ; $1B39
    add a                                         ; $1B3A
    ld c, a                                       ; $1B3B
    ld b, $00                                     ; $1B3C
    push hl                                       ; $1B3E
    ld hl, wPrinterLenTable                       ; $1B3F
    add hl, bc                                    ; $1B42
    ld a, [hl+]                                   ; $1B43
    ld b, [hl]                                    ; $1B44
    pop hl                                        ; $1B45
    ld c, a                                       ; $1B46
    jp Prn_SendData_QueueAndStart                 ; $1B47


jr_000_1b4a:
    ld bc, $0280                                  ; $1B4A


; ================================================================================================================
; Prn_SendData_QueueAndStart
; Shared tail of the DATA cases: queues the chunk (BC = length, HL = source) and starts the transmission.
; -- cross-references, generated from the code --
; Jumped to from: Prn_SendData, Prn_SendData_QueueFromPtr
; Calls: Prn_QueueData
; Reads: wPrnStatus, wPrnTxPhase
; Takes the address of: wPrnChunkCnt
; ================================================================================================================
; C: BC = length, HL = source: Prn_QueueData then Prn_StartTransmit (shared tail of the DATA packet cases) (branch
; target; code read)
Prn_SendData_QueueAndStart::
    call Prn_QueueData                            ; $1B4D
    jp Prn_StartTransmit                          ; $1B50


    ; A DATA packet was sent: wait for its end, then read the status.
jr_000_1b53:
    ld a, [wPrnTxPhase]                           ; $1B53
    cp $02                                        ; $1B56
    ld a, $f0                                     ; $1B58
    jp nz, Prn_SendData_RetBusy                   ; $1B5A

    ld hl, wPrnChunkCnt                           ; $1B5D
    ld a, [wPrnStatus]                            ; $1B60
    bit 4, a                                      ; $1B63
    jp nz, Prn_SendData_Abort                     ; $1B65

    bit 1, a                                      ; $1B68
    jp nz, Prn_SendData_NextChunk                 ; $1B6A

    bit 0, a                                      ; $1B6D
    jp nz, Prn_SendData_NextChunk                 ; $1B6F

    dec [hl]                                      ; $1B72
    ld a, [wPrnStatus]                            ; $1B73
    jr z, jr_000_1bd4                             ; $1B76


; ================================================================================================================
; Prn_SendData_NextChunk
; The next band: counter at 1, the empty DATA packet (or the end); else $280 bytes (or the compressed length of
; `wPrinterLenTable`), from the same pointer if the printer was busy, else from the pointer + $280.
; -- cross-references, generated from the code --
; Jumped to from: Prn_SendData_QueueAndStart
; Reads: wPrnChunkCnt, wPrnCompEnable, wPrnDataPtr, wPrnStatus
; Writes: wPrnBandCompFlag, wPrnDataPtr
; Takes the address of: wPrinterDc0cTable, wPrinterLenTable
; ================================================================================================================
; C: next band chunk: last chunk when the counter DC3E = 1, else length $0280 or the table value at DBEC (branch
; target; code read)
Prn_SendData_NextChunk::
    ld a, [hl]                                    ; $1B78

    ; Counter at 1: the empty DATA packet.
    cp $01                                        ; $1B79
    jr z, jr_000_1bde                             ; $1B7B

    ld bc, $0280                                  ; $1B7D

    ; Compressed: this band's flag and length from the two tables.
    ld a, [wPrnCompEnable]                        ; $1B80
    ld [wPrnBandCompFlag], a                      ; $1B83
    and a                                         ; $1B86
    jr z, jr_000_1baa                             ; $1B87

    ld a, [wPrnChunkCnt]                          ; $1B89
    dec a                                         ; $1B8C
    dec a                                         ; $1B8D
    push af                                       ; $1B8E
    ld c, a                                       ; $1B8F
    ld b, $00                                     ; $1B90
    push hl                                       ; $1B92
    ld hl, wPrinterDc0cTable                      ; $1B93
    add hl, bc                                    ; $1B96
    ld a, [hl]                                    ; $1B97
    pop hl                                        ; $1B98
    ld [wPrnBandCompFlag], a                      ; $1B99
    pop af                                        ; $1B9C
    add a                                         ; $1B9D
    ld c, a                                       ; $1B9E
    ld b, $00                                     ; $1B9F
    push hl                                       ; $1BA1
    ld hl, wPrinterLenTable                       ; $1BA2
    add hl, bc                                    ; $1BA5
    ld a, [hl+]                                   ; $1BA6
    ld b, [hl]                                    ; $1BA7
    pop hl                                        ; $1BA8
    ld c, a                                       ; $1BA9

    ; Printer busy: resend from the same pointer; otherwise the pointer + $280.
jr_000_1baa:
    ld a, [wPrnStatus]                            ; $1BAA
    bit 1, a                                      ; $1BAD
    jp nz, Prn_SendData_QueueFromPtr              ; $1BAF

    ld a, [wPrnDataPtr]                           ; $1BB2
    add $80                                       ; $1BB5
    ld [wPrnDataPtr], a                           ; $1BB7
    ld a, [wPrnDataPtr + $1]                      ; $1BBA
    adc $02                                       ; $1BBD
    ld [wPrnDataPtr + $1], a                      ; $1BBF


; ================================================================================================================
; Prn_SendData_QueueFromPtr
; Reloads the source from the data pointer and queues: a retry sends the same chunk, otherwise the pointer has
; advanced by $0280.
; -- cross-references, generated from the code --
; Jumped to from: Prn_SendData_NextChunk
; Reads: wPrnDataPtr
; ================================================================================================================
; C: reload HL from the data pointer DC1F:DC20 and queue (retry sends the same chunk, otherwise the pointer was
; advanced by $0280) (branch target; code read)
Prn_SendData_QueueFromPtr::
    ld a, [wPrnDataPtr]                           ; $1BC2
    ld l, a                                       ; $1BC5
    ld a, [wPrnDataPtr + $1]                      ; $1BC6
    ld h, a                                       ; $1BC9
    jp Prn_SendData_QueueAndStart                 ; $1BCA



; ================================================================================================================
; Prn_SendData_Abort
; Status bit 4 (packet error): sets `wPrnAbort`; then (also the normal end) clears `wPrnHasData` and `wPrnTxBusy`
; and returns the status.
; -- cross-references, generated from the code --
; Jumped to from: Prn_SendData_QueueAndStart
; Writes: wPrnAbort, wPrnHasData, wPrnTxBusy
; ================================================================================================================
; C: status bit 4 (packet error): sets the abort flag DC3C, clears has-data DC2C and busy DC3B (branch target; code
; read)
Prn_SendData_Abort::
    push af                                       ; $1BCD
    ld a, $01                                     ; $1BCE
    ld [wPrnAbort], a                             ; $1BD0
    pop af                                        ; $1BD3

jr_000_1bd4:
    push af                                       ; $1BD4
    xor a                                         ; $1BD5
    ld [wPrnHasData], a                           ; $1BD6
    ld [wPrnTxBusy], a                            ; $1BD9
    pop af                                        ; $1BDC


; ================================================================================================================
; Prn_SendData_RetBusy
; Returns A = $F0: the printer engine is busy.
; -- cross-references, generated from the code --
; Jumped to from: Prn_SendData_QueueAndStart
; Calls: Prn_QueueDataEnd
; Reads: wPrnLastChunk, wPrnStatus
; ================================================================================================================
; C: RET with A = $F0 (printer engine busy) (branch target; code read)
Prn_SendData_RetBusy::
    ret                                           ; $1BDD


jr_000_1bde:
    ld a, [wPrnLastChunk]                         ; $1BDE
    and a                                         ; $1BE1
    ld a, [wPrnStatus]                            ; $1BE2
    jr z, jr_000_1bd4                             ; $1BE5

    call Prn_QueueDataEnd                         ; $1BE7
    jp Prn_StartTransmit                          ; $1BEA



; ================================================================================================================
; Prn_SendBreak_Dead
; The BREAK sender (like `Prn_SendInquiry`, with a previous BREAK finished first); no caller in this ROM. BREAKPRN
; in the prototype's library. (I)
; -- cross-references, generated from the code --
; Calls: Prn_CheckTxDone, Unused_Prn_QueueBreak
; Reads: wPrnLastType, wPrnState, wPrnStatus, wPrnTxBusy
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: unreferenced; L3 unref: no routine of this build names it; evidence I: the Japanese label Prn_SendBreak_Dead
; (00:1AEB) is I; non-use cannot be proven, so the tag stays I
Prn_SendBreak_Dead::
    ; Allowed in states 1 and 3 only.
    ld a, [wPrnState]                             ; $1BED
    cp $01                                        ; $1BF0
    jr z, jr_000_1bff                             ; $1BF2

    cp $03                                        ; $1BF4
    jr z, jr_000_1bff                             ; $1BF6

    ; State 0: $FF (no printer); any other: $F0 (try again).
    and a                                         ; $1BF8
    ld a, $ff                                     ; $1BF9
    ret z                                         ; $1BFB

    ld a, $f0                                     ; $1BFC
    ret                                           ; $1BFE


    ; A packet in flight must have ended.
jr_000_1bff:
    ld a, [wPrnTxBusy]                            ; $1BFF
    and a                                         ; $1C02
    jr z, jr_000_1c09                             ; $1C03

    call Prn_CheckTxDone                          ; $1C05
    ret nc                                        ; $1C08

    ; So must a previous BREAK.
jr_000_1c09:
    ld a, [wPrnLastType]                          ; $1C09
    cp $04                                        ; $1C0C
    jr nz, jr_000_1c14                            ; $1C0E

    call Prn_CheckTxDone                          ; $1C10
    ret nc                                        ; $1C13

    ; No answer from the printer: return with A = $FF.
jr_000_1c14:
    ld a, [wPrnStatus]                            ; $1C14
    cp $ff                                        ; $1C17
    ret z                                         ; $1C19

    call Unused_Prn_QueueBreak                    ; $1C1A
    jp Prn_StartTransmit                          ; $1C1D



; ================================================================================================================
; Prn_SendInquiry
; Sends INQUIRY (the status poll) when the printer is in state 1 or 3 and the previous packet has ended: A = $FF
; in state 0, $F0 while sending or in another state. NULTRANSPRN in the prototype's library.
; -- cross-references, generated from the code --
; Called by: Prn_VBlankPoll
; Calls: Prn_CheckTxDone, Prn_QueueInquiry
; Reads: wPrnState, wPrnStatus, wPrnTxBusy
; ================================================================================================================
; C: developers' name NULTRANSPRN (the prototype's older builds, printer library at 2C:6EE9, the code the same; alias,
; I for this ROM); queues the INQUIRY command (status poll)
Prn_SendInquiry::
    ; Allowed in states 1 and 3 only.
    ld a, [wPrnState]                             ; $1C20
    cp $01                                        ; $1C23
    jr z, jr_000_1c32                             ; $1C25

    cp $03                                        ; $1C27
    jr z, jr_000_1c32                             ; $1C29

    ; State 0: $FF (no printer); any other: $F0 (try again).
    and a                                         ; $1C2B
    ld a, $ff                                     ; $1C2C
    ret z                                         ; $1C2E

    ld a, $f0                                     ; $1C2F
    ret                                           ; $1C31


    ; A packet in flight must have ended.
jr_000_1c32:
    ld a, [wPrnTxBusy]                            ; $1C32
    and a                                         ; $1C35
    jr z, jr_000_1c3c                             ; $1C36

    call Prn_CheckTxDone                          ; $1C38
    ret nc                                        ; $1C3B

    ; No answer from the printer: return with A = $FF.
jr_000_1c3c:
    ld a, [wPrnStatus]                            ; $1C3C
    cp $ff                                        ; $1C3F
    ret z                                         ; $1C41

    call Prn_QueueInquiry                         ; $1C42
    jp Prn_StartTransmit                          ; $1C45



; ================================================================================================================
; Prn_QueuePacket
; Prepares a packet: A = type (1 INIT, 2 PRINT, 3 DATA, 4 BREAK, 5 INQUIRY, 6 empty DATA) into `wPrnPktType`, D =
; 1 if a payload follows the header, HL = header, BC = its length (both kept to restart a packet); phase 0 and the
; packet state cleared. INITDATATRANS in the prototype's library.
; -- cross-references, generated from the code --
; Called by: Prn_QueueData, Prn_QueuePrint
; Jumped to from: Prn_QueueDataEnd, Prn_QueueInit, Prn_QueueInquiry, Unused_Prn_QueueBreak
; Calls: Prn_ResetPacketState
; Writes: wPrnHasData, wPrnHdrLen, wPrnHdrPtr, wPrnPktType, wPrnSrcPtr, wPrnTargetLen, wPrnTxPhase
; ================================================================================================================
; C: developers' name INITDATATRANS (the prototype's older builds, printer library at 2C:6F11, the code the same;
; alias, I for this ROM); A = type
Prn_QueuePacket::
    ; Type, payload flag, and the source pointer twice: one moves, one is kept to restart the packet.
    ld [wPrnPktType], a                           ; $1C48
    ld a, d                                       ; $1C4B
    ld [wPrnHasData], a                           ; $1C4C
    ld a, l                                       ; $1C4F
    ld [wPrnSrcPtr], a                            ; $1C50
    ld [wPrnHdrPtr], a                            ; $1C53
    ld a, h                                       ; $1C56
    ld [wPrnSrcPtr + $1], a                       ; $1C57

    ; The length, twice for the same reason.
    ld [wPrnHdrPtr + $1], a                       ; $1C5A
    ld a, c                                       ; $1C5D
    ld [wPrnTargetLen], a                         ; $1C5E
    ld [wPrnHdrLen], a                            ; $1C61
    ld a, b                                       ; $1C64
    ld [wPrnTargetLen + $1], a                    ; $1C65
    ld [wPrnHdrLen + $1], a                       ; $1C68
    xor a                                         ; $1C6B
    ld [wPrnTxPhase], a                           ; $1C6C
    call Prn_ResetPacketState                     ; $1C6F
    ret                                           ; $1C72



; ================================================================================================================
; Prn_SyncBytes
; -- cross-references, generated from the code --
; Data: 2 bytes
; Shown on: mode $1D state $02 (Print job state machine - send init), mode $1D state $04 (Print job state machine
;     - send band), mode $1D state $05 (Print job state machine - send print)
; Address taken by: Prn_SendSyncByte, Prn_StartTransmit
; ================================================================================================================
; C: developers' name PREAMBLEDATA (the prototype's older builds, printer library at 2C:6F3C, the code the same;
; alias, I for this ROM); $88 $33
Prn_SyncBytes::
    dw $3388


; ================================================================================================================
; Prn_PktInit
; -- cross-references, generated from the code --
; Data: 8 bytes
; Shown on: mode $1D state $02 (Print job state machine - send init)
; Address taken by: Prn_QueueInit
; ================================================================================================================
; C: developers' name PACKET1 (the prototype's older builds, printer library at 2C:6F3E, the code the same; alias, I
; for this ROM); INITIALIZE packet
Prn_PktInit::
    db $01, $00, $00, $00, $01, $00, $00, $00


; ================================================================================================================
; Prn_PktPrintHdr
; -- cross-references, generated from the code --
; Data: 4 bytes
; Shown on: mode $1D state $05 (Print job state machine - send print)
; Address taken by: Prn_QueuePrint
; ================================================================================================================
; C: developers' name PACKET2 (the prototype's older builds, printer library at 2C:6F46, the code the same; alias, I
; for this ROM); PRINT header bytes
Prn_PktPrintHdr::
    db $02, $00, $04, $00


; ================================================================================================================
; Prn_PktDataEnd
; -- cross-references, generated from the code --
; Data: 8 bytes
; Shown on: mode $1D state $04 (Print job state machine - send band)
; Address taken by: Prn_QueueData, Prn_QueueDataEnd
; ================================================================================================================
; C: developers' name PACKET6 (the prototype's older builds, printer library at 2C:6F4A, the code the same; alias, I
; for this ROM); empty DATA packet (end of data)
Prn_PktDataEnd::
    db $04, $00, $00, $00, $04, $00, $00, $00


; ================================================================================================================
; Prn_PktBreak
; -- cross-references, generated from the code --
; Data: 8 bytes
; Address taken by: Unused_Prn_QueueBreak
; ================================================================================================================
; C: developers' name PACKET4 (the prototype's older builds, printer library at 2C:6F52, the code the same; alias, I
; for this ROM)
Prn_PktBreak::
    db $08, $00, $00, $00, $08, $00, $00, $00


; ================================================================================================================
; Prn_PktInquiry
; -- cross-references, generated from the code --
; Data: 8 bytes
; Address taken by: Prn_QueueInquiry
; ================================================================================================================
; C: developers' name PACKET5 (the prototype's older builds, printer library at 2C:6F5A, the code the same; alias, I
; for this ROM)
Prn_PktInquiry::
    db $0f, $00, $00, $00, $0f, $00, $00, $00


; ================================================================================================================
; Prn_QueueInit
; Prepares INITIALIZE (type 1, 8 bytes of `Prn_PktInit`). PREPAREPACKET1 in the prototype's library.
; -- cross-references, generated from the code --
; Called by: Prn_SendInit
; ================================================================================================================
; C: developers' name PREPAREPACKET1 (the prototype's older builds, printer library at 2C:6F62, the code the same;
; alias, I for this ROM)
Prn_QueueInit::
    ld a, $01                                     ; $1C99
    ld d, $00                                     ; $1C9B
    ld hl, Prn_PktInit                            ; $1C9D
    ld bc, $0008                                  ; $1CA0
    jp Prn_QueuePacket                            ; $1CA3



; ================================================================================================================
; Prn_QueuePrint
; Builds the 12-byte PRINT packet in `wPrnPktBuf` (type 2): header, then `wPrnSheets`, `wPrnMargin`,
; `wPrnPalette`, `wPrintIntensity`, the checksum (from 6, the header's sum), two 0 trailer bytes. PREPAREPACKET2
; in the prototype's library.
; -- cross-references, generated from the code --
; Called by: Prn_SendPrint
; Calls: Mem_Copy, Prn_AddToChecksumDE, Prn_QueuePacket
; Reads: wPrintIntensity, wPrnMargin, wPrnPalette, wPrnSheets
; Writes: wPrnPktBuf
; Takes the address of: wPrnPktBuf
; ================================================================================================================
; C: developers' name PREPAREPACKET2 (the prototype's older builds, printer library at 2C:6F6F, the code 83 % the
; same; alias, I for this ROM); builds the PRINT body from sheets / margin / palette / intensity
Prn_QueuePrint::
    ; The 4 header bytes from ROM.
    ld a, $02                                     ; $1CA6
    ld d, $00                                     ; $1CA8
    ld hl, wPrnPktBuf                             ; $1CAA
    ld bc, $000c                                  ; $1CAD
    call Prn_QueuePacket                          ; $1CB0
    ld hl, Prn_PktPrintHdr                        ; $1CB3
    ld de, wPrnPktBuf                             ; $1CB6
    ld bc, $0004                                  ; $1CB9

    ; The 4 parameters, each added to the checksum, which starts at 6 (the sum of the header).
    call Mem_Copy                                 ; $1CBC
    ld de, $0006                                  ; $1CBF
    ld a, [wPrnSheets]                            ; $1CC2
    ld [wPrnPktBuf + $4], a                       ; $1CC5
    call Prn_AddToChecksumDE                      ; $1CC8
    ld a, [wPrnMargin]                            ; $1CCB
    ld [wPrnPktBuf + $5], a                       ; $1CCE
    call Prn_AddToChecksumDE                      ; $1CD1
    ld a, [wPrnPalette]                           ; $1CD4
    ld [wPrnPktBuf + $6], a                       ; $1CD7
    call Prn_AddToChecksumDE                      ; $1CDA
    ld a, [wPrintIntensity]                       ; $1CDD
    ld [wPrnPktBuf + $7], a                       ; $1CE0
    call Prn_AddToChecksumDE                      ; $1CE3
    ld a, e                                       ; $1CE6
    ld [wPrnPktBuf + $8], a                       ; $1CE7

    ; The checksum's high byte and the two trailer bytes.
    ld a, d                                       ; $1CEA
    ld [wPrnPktBuf + $9], a                       ; $1CEB
    xor a                                         ; $1CEE
    ld [wPrnPktBuf + $a], a                       ; $1CEF
    ld [wPrnPktBuf + $b], a                       ; $1CF2
    ret                                           ; $1CF5



; ================================================================================================================
; Prn_AddToChecksumDE
; DE += A, one byte into a 16-bit checksum.
; -- cross-references, generated from the code --
; Called by: Prn_QueuePrint
; ================================================================================================================
; C: DE += A
Prn_AddToChecksumDE::
    add e                                         ; $1CF6
    ld e, a                                       ; $1CF7
    ld a, d                                       ; $1CF8
    adc $00                                       ; $1CF9
    ld d, a                                       ; $1CFB
    ret                                           ; $1CFC



; ================================================================================================================
; Prn_QueueData
; Prepares a DATA packet (type 3, with payload): payload pointer HL and length BC kept, the 4-byte header in
; `wPrnPktBuf`: command $04, the band's compression flag `wPrnBandCompFlag`, the length. PREPAREPACKET3 in the
; prototype's library.
; -- cross-references, generated from the code --
; Called by: Prn_SendData_QueueAndStart
; Calls: Prn_QueuePacket
; Reads: wPrnBandCompFlag
; Writes: wPrnDataLen, wPrnDataPtr, wPrnPktBuf
; Takes the address of: wPrnPktBuf
; ================================================================================================================
; C: developers' name PREPAREPACKET3 (the prototype's older builds, printer library at 2C:6FC9, the code the same;
; alias, I for this ROM)
Prn_QueueData::
    ; The payload, sent after the header.
    ld a, l                                       ; $1CFD
    ld [wPrnDataPtr], a                           ; $1CFE
    ld a, h                                       ; $1D01
    ld [wPrnDataPtr + $1], a                      ; $1D02
    ld a, c                                       ; $1D05
    ld [wPrnDataLen], a                           ; $1D06
    ld a, b                                       ; $1D09
    ld [wPrnDataLen + $1], a                      ; $1D0A

    ; A 4-byte header packet of type 3.
    push bc                                       ; $1D0D
    ld a, $03                                     ; $1D0E
    ld d, $01                                     ; $1D10
    ld hl, wPrnPktBuf                             ; $1D12
    ld bc, $0004                                  ; $1D15
    call Prn_QueuePacket                          ; $1D18
    ld a, [Prn_PktDataEnd]                        ; $1D1B
    ld [wPrnPktBuf], a                            ; $1D1E

    ; Compression flag and payload length in the header.
    ld a, [wPrnBandCompFlag]                      ; $1D21
    ld [wPrnPktBuf + $1], a                       ; $1D24
    pop bc                                        ; $1D27
    ld a, c                                       ; $1D28
    ld [wPrnPktBuf + $2], a                       ; $1D29
    ld a, b                                       ; $1D2C
    ld [wPrnPktBuf + $3], a                       ; $1D2D
    ret                                           ; $1D30



; ================================================================================================================
; Unused_Prn_QueueBreak
; Prepares BREAK (type 4, `Prn_PktBreak`); only the unused BREAK sender would call it. (I)
; -- cross-references, generated from the code --
; Called by: Prn_SendBreak_Dead
; ================================================================================================================
; I: Dead-code root: nothing calls it; assembled as code tagged unused (README 13.6).; evidence I: the name says it is
; unused / never loaded; non-use cannot be proven, so the tag stays I
Unused_Prn_QueueBreak::
    ld a, $04                                     ; $1D31
    ld d, $00                                     ; $1D33
    ld hl, Prn_PktBreak                           ; $1D35
    ld bc, $0008                                  ; $1D38
    jp Prn_QueuePacket                            ; $1D3B



; ================================================================================================================
; Prn_QueueInquiry
; Prepares INQUIRY (type 5, `Prn_PktInquiry`). PREPAREPACKET5 in the prototype's library.
; -- cross-references, generated from the code --
; Called by: Prn_SendInquiry
; ================================================================================================================
; C: developers' name PREPAREPACKET5 (the prototype's older builds, printer library at 2C:700A, the code the same;
; alias, I for this ROM)
Prn_QueueInquiry::
    ld a, $05                                     ; $1D3E
    ld d, $00                                     ; $1D40
    ld hl, Prn_PktInquiry                         ; $1D42
    ld bc, $0008                                  ; $1D45
    jp Prn_QueuePacket                            ; $1D48



; ================================================================================================================
; Prn_QueueDataEnd
; Prepares the empty DATA packet (type 6, `Prn_PktDataEnd`; flagged with payload, but `Prn_SendPacketByte` treats
; type 6 as a packet without one). PREPAREPACKET6 in the prototype's library.
; -- cross-references, generated from the code --
; Called by: Prn_SendData_RetBusy
; ================================================================================================================
; C: developers' name PREPAREPACKET6 (the prototype's older builds, printer library at 2C:7017, the code 91 % the
; same; alias, I for this ROM)
Prn_QueueDataEnd::
    ld a, $06                                     ; $1D4B
    ld d, $01                                     ; $1D4D
    ld hl, Prn_PktDataEnd                         ; $1D4F
    ld bc, $0008                                  ; $1D52
    jp Prn_QueuePacket                            ; $1D55



; ================================================================================================================
; Unused_Prn_Ret
; Never run (no caller in the code; kept as code, tagged unused): Dead-code root: nothing calls it; assembled as
; code tagged unused (README 13.6). (I)
; -- cross-references, generated from the code --
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: Dead-code root: nothing calls it; assembled as code tagged unused (README 13.6).; evidence I: the name says it is
; unused / never loaded; non-use cannot be proven, so the tag stays I
Unused_Prn_Ret::
    ret                                           ; $1D58



; ================================================================================================================
; Prn_StartTransmit
; Starts the queued packet: in state 1 the state becomes the packet type (INIT refused: carry); in state 0 only
; INIT is sent (others: carry); then phase 0, `wPrnTxBusy` set, the first sync byte sent with the internal clock.
; Returns A = $F0. STARTSTRINGTRANS in the prototype's library.
; -- cross-references, generated from the code --
; Jumped to from: Prn_SendBreak_Dead, Prn_SendData_QueueAndStart, Prn_SendData_RetBusy, Prn_SendInit,
;     Prn_SendInquiry, Prn_SendPrint
; Reads: wPrnPktType, wPrnState
; Writes: wPrnLastType, wPrnState, wPrnTxBusy, wPrnTxIdx, wPrnTxPhase
; ================================================================================================================
; C: developers' name STARTSTRINGTRANS (the prototype's older builds, printer library at 2C:7025, the code the same;
; alias, I for this ROM); starts the queued packet and sends the first sync byte
Prn_StartTransmit::
    ; State 0 accepts INIT only.
    ld a, [wPrnState]                             ; $1D59
    cp $01                                        ; $1D5C
    jr z, jr_000_1d6c                             ; $1D5E

    and a                                         ; $1D60
    jr nz, jr_000_1d6a                            ; $1D61

    ld a, [wPrnPktType]                           ; $1D63
    cp $01                                        ; $1D66
    jr z, jr_000_1d76                             ; $1D68

    ; Refused: carry.
jr_000_1d6a:
    scf                                           ; $1D6A
    ret                                           ; $1D6B


    ; State 1 accepts everything but INIT.
jr_000_1d6c:
    ld a, [wPrnPktType]                           ; $1D6C
    cp $01                                        ; $1D6F
    jr z, jr_000_1d6a                             ; $1D71

    ; The packet type becomes the engine's state.
    ld [wPrnState], a                             ; $1D73

    ; Phase 0; the first sync byte goes out here and the serial interrupt sends the rest.
jr_000_1d76:
    xor a                                         ; $1D76
    ld [wPrnTxPhase], a                           ; $1D77
    ld [wPrnLastType], a                          ; $1D7A
    ld a, $01                                     ; $1D7D
    ld [wPrnTxIdx], a                             ; $1D7F
    ld [wPrnTxBusy], a                            ; $1D82
    ld a, [Prn_SyncBytes]                         ; $1D85
    ldh [rSB], a                                  ; $1D88
    ld a, SCF_SOURCE                              ; $1D8A
    ldh [rSC], a                                  ; $1D8C
    ld a, SCF_START | SCF_SOURCE                  ; $1D8E
    ldh [rSC], a                                  ; $1D90
    ld a, $f0                                     ; $1D92
    ret                                           ; $1D94



; ================================================================================================================
; Sgb_SendPacket
; Super Game Boy: sends the command at HL in ROM bank A through the joypad port. The low 3 bits of its first byte
; give the number of 16-byte packets (0: nothing sent); each packet is a reset pulse (P14 and P15 low), 128 bits
; lowest first (P14 low for a 0, P15 low for a 1, both high between), a stop bit 0, and `Sgb_Delay` between
; packets (Pan Docs "SGB Command Packet").
; -- cross-references, generated from the code --
; Called by: Sgb_MaskCancel, Sgb_MaskFreeze, Sgb_Probe, Sgb_Probe_Found, Sgb_SendInitSequence,
;     Sgb_SendVramTransfer
; Calls: Sgb_Delay
; Reads: hBankTmp, hRomBankShadow
; Writes: hBankTmp, hRomBankShadow
; ================================================================================================================
; C: A = bank; HL = packets (16 bytes each
Sgb_SendPacket::
    ldh [hBankTmp], a                             ; $1D95
    ldh a, [hRomBankShadow]                       ; $1D97
    push af                                       ; $1D99
    ldh a, [hBankTmp]                             ; $1D9A
    ldh [hRomBankShadow], a                       ; $1D9C
    ld [rROMB0], a                                ; $1D9E
    ld a, [hl]                                    ; $1DA1
    and $07                                       ; $1DA2
    jr z, jr_000_1dd9                             ; $1DA4

    ld b, a                                       ; $1DA6
    ld c, $00                                     ; $1DA7

    ; Reset pulse, then 16 bytes of 8 bits.
jr_000_1da9:
    push bc                                       ; $1DA9
    ld a, $00                                     ; $1DAA
    ldh [c], a                                    ; $1DAC
    ld a, $30                                     ; $1DAD
    ldh [c], a                                    ; $1DAF
    ld b, $10                                     ; $1DB0

jr_000_1db2:
    ld e, $08                                     ; $1DB2
    ld a, [hl+]                                   ; $1DB4
    ld d, a                                       ; $1DB5

jr_000_1db6:
    bit 0, d                                      ; $1DB6
    ld a, $10                                     ; $1DB8
    jr nz, jr_000_1dbe                            ; $1DBA

    ld a, $20                                     ; $1DBC

jr_000_1dbe:
    ldh [c], a                                    ; $1DBE
    ld a, $30                                     ; $1DBF
    ldh [c], a                                    ; $1DC1
    rr d                                          ; $1DC2
    dec e                                         ; $1DC4
    jr nz, jr_000_1db6                            ; $1DC5

    dec b                                         ; $1DC7
    jr nz, jr_000_1db2                            ; $1DC8

    ; Stop bit (0).
    ld a, $20                                     ; $1DCA
    ldh [c], a                                    ; $1DCC
    ld a, $30                                     ; $1DCD
    ldh [c], a                                    ; $1DCF
    pop bc                                        ; $1DD0
    dec b                                         ; $1DD1
    jr z, jr_000_1dd9                             ; $1DD2

    call Sgb_Delay                                ; $1DD4
    jr jr_000_1da9                                ; $1DD7

jr_000_1dd9:
    pop af                                        ; $1DD9
    ldh [hRomBankShadow], a                       ; $1DDA
    ld [rROMB0], a                                ; $1DDC
    ret                                           ; $1DDF



; ================================================================================================================
; Sgb_Delay
; Super Game Boy: a busy wait between two packets, 7,000 passes of 40 clock cycles: 280,000 cycles, about 4
; frames.
; -- cross-references, generated from the code --
; Called by: Sgb_Probe, Sgb_Probe_Found, Sgb_SendPacket
; ================================================================================================================
; C
Sgb_Delay::
    ld de, $1b58                                  ; $1DE0

jr_000_1de3:
    nop                                           ; $1DE3
    nop                                           ; $1DE4
    nop                                           ; $1DE5
    dec de                                        ; $1DE6
    ld a, d                                       ; $1DE7
    or e                                          ; $1DE8
    jr nz, jr_000_1de3                            ; $1DE9

    ret                                           ; $1DEB



; ================================================================================================================
; Sgb_Probe
; Super Game Boy detection (Pan Docs "Detecting SGB hardware"): sends MLT_REQ for two players and reads the joypad
; ID; carry set (through `Sgb_Probe_Found`) if the ID changes, i.e. an SGB answers, then MLT_REQ back to one
; player.
; -- cross-references, generated from the code --
; Called by: Boot_ColdStart
; Calls: Sgb_Delay, Sgb_SendPacket
; ================================================================================================================
; C: MLT_REQ probe; carry set when a Super Game Boy answers
Sgb_Probe::
    ld a, BANK(Sgb_MltReqPackets)                 ; $1DEC
    ld hl, Sgb_MltReqPackets + $10                ; $1DEE
    call Sgb_SendPacket                           ; $1DF1
    call Sgb_Delay                                ; $1DF4

    ; P1 bits 0-1 not 3: a second player ID, an SGB.
    ldh a, [rP1]                                  ; $1DF7
    and $03                                       ; $1DF9
    cp $03                                        ; $1DFB
    jr nz, Sgb_Probe_Found                        ; $1DFD

    ; Pulse P14, then P15, to step the SGB to the next ID, and read again.
    ld a, P1F_GET_DPAD                            ; $1DFF
    ldh [rP1], a                                  ; $1E01
    ldh a, [rP1]                                  ; $1E03
    ldh a, [rP1]                                  ; $1E05
    ld a, P1F_GET_NONE                            ; $1E07
    ldh [rP1], a                                  ; $1E09
    ld a, P1F_GET_BTN                             ; $1E0B
    ldh [rP1], a                                  ; $1E0D
    ldh a, [rP1]                                  ; $1E0F
    ldh a, [rP1]                                  ; $1E11
    ldh a, [rP1]                                  ; $1E13
    ldh a, [rP1]                                  ; $1E15
    ldh a, [rP1]                                  ; $1E17
    ldh a, [rP1]                                  ; $1E19
    ld a, P1F_GET_NONE                            ; $1E1B
    ldh [rP1], a                                  ; $1E1D
    ldh a, [rP1]                                  ; $1E1F
    ldh a, [rP1]                                  ; $1E21
    ldh a, [rP1]                                  ; $1E23
    ldh a, [rP1]                                  ; $1E25
    and $03                                       ; $1E27
    cp $03                                        ; $1E29
    jr nz, Sgb_Probe_Found                        ; $1E2B

    ; No SGB: MLT_REQ one player, carry clear.
    ld a, BANK(Sgb_MltReqPackets)                 ; $1E2D
    ld hl, Sgb_MltReqPackets                      ; $1E2F
    call Sgb_SendPacket                           ; $1E32
    call Sgb_Delay                                ; $1E35
    and a                                         ; $1E38
    ret                                           ; $1E39



; ================================================================================================================
; Sgb_Probe_Found
; SGB found: MLT_REQ back to one player, carry set.
; -- cross-references, generated from the code --
; Jumped to from: Sgb_Probe
; Calls: Sgb_Delay, Sgb_SendPacket
; ================================================================================================================
; C
Sgb_Probe_Found::
    ld a, BANK(Sgb_MltReqPackets)                 ; $1E3A
    ld hl, Sgb_MltReqPackets                      ; $1E3C
    call Sgb_SendPacket                           ; $1E3F
    call Sgb_Delay                                ; $1E42
    scf                                           ; $1E45
    ret                                           ; $1E46



; ================================================================================================================
; Sgb_SendVramTransfer
; Super Game Boy *_TRN command: copies the $1000 bytes that follow the 16-byte packet (bank A, HL) to VRAM
; $8800-$97FF, shows them as the 256 tiles ($80-$FF, then $00-$7F in the $8800 addressing) on 20 x 13 map cells
; with the normal palette, waits 5 frames, sends the packet (the SGB reads the screen), waits 6 frames, then
; restores BGP and LCDC from their shadows.
; -- cross-references, generated from the code --
; Called by: Sgb_SendInitSequence
; Calls: Delay_Frames_Busy, Mem_Copy, Sgb_SendPacket
; Reads: hBankTmp, hBgpShadow, hLcdcShadow, hRomBankShadow
; Writes: hBankTmp, hRomBankShadow
; ================================================================================================================
; C: copies the $1000 bytes following the packet to VRAM $8800 and sends the packet
Sgb_SendVramTransfer::
    ldh [hBankTmp], a                             ; $1E47
    ldh a, [hRomBankShadow]                       ; $1E49
    push af                                       ; $1E4B
    ldh a, [hBankTmp]                             ; $1E4C
    ldh [hRomBankShadow], a                       ; $1E4E
    ld [rROMB0], a                                ; $1E50
    push af                                       ; $1E53
    push hl                                       ; $1E54
    ld a, DMGPAL_0123_NORMAL                      ; $1E55
    ldh [rBGP], a                                 ; $1E57

    ; The $1000 bytes after the packet to $8800.
    ld bc, $0010                                  ; $1E59
    add hl, bc                                    ; $1E5C
    ld de, $8800                                  ; $1E5D
    ld bc, $1000                                  ; $1E60
    call Mem_Copy                                 ; $1E63

    ; The map: 13 rows of 20 tiles numbered on from $80.
    ld hl, $9800                                  ; $1E66
    ld de, $000c                                  ; $1E69
    ld a, $80                                     ; $1E6C
    ld c, $0d                                     ; $1E6E

jr_000_1e70:
    ld b, $14                                     ; $1E70

jr_000_1e72:
    ld [hl+], a                                   ; $1E72
    inc a                                         ; $1E73
    dec b                                         ; $1E74
    jr nz, jr_000_1e72                            ; $1E75

    add hl, de                                    ; $1E77
    dec c                                         ; $1E78
    jr nz, jr_000_1e70                            ; $1E79

    ld a, LCDCF_ON | LCDCF_BGON                   ; $1E7B
    ldh [rLCDC], a                                ; $1E7D
    ld bc, $0005                                  ; $1E7F
    call Delay_Frames_Busy                        ; $1E82
    pop hl                                        ; $1E85
    pop af                                        ; $1E86

    ; Screen on for 5 frames, then the packet: the SGB reads the screen.
    call Sgb_SendPacket                           ; $1E87
    ld bc, $0006                                  ; $1E8A
    call Delay_Frames_Busy                        ; $1E8D

    ; 6 frames later, the palette and LCDC back.
    ldh a, [hBgpShadow]                           ; $1E90
    ldh [rBGP], a                                 ; $1E92
    ldh a, [hLcdcShadow]                          ; $1E94
    ldh [rLCDC], a                                ; $1E96
    pop af                                        ; $1E98
    ldh [hRomBankShadow], a                       ; $1E99
    ld [rROMB0], a                                ; $1E9B
    ret                                           ; $1E9E



; ================================================================================================================
; Sgb_SendInitSequence
; Super Game Boy set-up at power-on (only with an SGB): after 120 frames, freezes the SGB screen, sends the 8
; DATA_SND packets of the standard OBJ patch (docs/16 §16.25), PAL_TRN, ATTR_TRN, PAL_SET (palette 16), and the
; border: CHR_TRN of tiles 0-127 and 128-255, then PCT_TRN; 4 frames between steps. The screen stays frozen until
; `Sgb_MaskCancel`.
; -- cross-references, generated from the code --
; Called by: Boot_ColdStart
; Calls: Delay_Frames_Busy, Sgb_MaskFreeze, Sgb_SendPacket, Sgb_SendVramTransfer
; Reads: hSgbPresent
; ================================================================================================================
; C: boot: after 120 frames sends the 0B:69E6.. packets then the border VRAM transfers; only when an SGB is present
Sgb_SendInitSequence::
    ; Only with an SGB: 120 frames, then the screen frozen.
    ldh a, [hSgbPresent]                          ; $1E9F
    and a                                         ; $1EA1
    ret z                                         ; $1EA2

    ld bc, $0078                                  ; $1EA3
    call Delay_Frames_Busy                        ; $1EA6
    call Sgb_MaskFreeze                           ; $1EA9

    ; The 8 DATA_SND packets ($10 bytes apart), 4 frames after each.
    ld a, BANK(Sgb_DataSndPackets)                ; $1EAC
    ld hl, Sgb_DataSndPackets                     ; $1EAE
    call Sgb_SendPacket                           ; $1EB1
    ld bc, $0004                                  ; $1EB4
    call Delay_Frames_Busy                        ; $1EB7
    ld a, BANK(Sgb_DataSndPackets)                ; $1EBA
    ld hl, Sgb_DataSndPackets + $10               ; $1EBC
    call Sgb_SendPacket                           ; $1EBF
    ld bc, $0004                                  ; $1EC2
    call Delay_Frames_Busy                        ; $1EC5
    ld a, BANK(Sgb_DataSndPackets)                ; $1EC8
    ld hl, Sgb_DataSndPackets + $20               ; $1ECA
    call Sgb_SendPacket                           ; $1ECD
    ld bc, $0004                                  ; $1ED0
    call Delay_Frames_Busy                        ; $1ED3
    ld a, BANK(Sgb_DataSndPackets)                ; $1ED6
    ld hl, Sgb_DataSndPackets + $30               ; $1ED8
    call Sgb_SendPacket                           ; $1EDB
    ld bc, $0004                                  ; $1EDE
    call Delay_Frames_Busy                        ; $1EE1
    ld a, BANK(Sgb_DataSndPackets)                ; $1EE4
    ld hl, Sgb_DataSndPackets + $40               ; $1EE6
    call Sgb_SendPacket                           ; $1EE9
    ld bc, $0004                                  ; $1EEC
    call Delay_Frames_Busy                        ; $1EEF
    ld a, BANK(Sgb_DataSndPackets)                ; $1EF2
    ld hl, Sgb_DataSndPackets + $50               ; $1EF4
    call Sgb_SendPacket                           ; $1EF7
    ld bc, $0004                                  ; $1EFA
    call Delay_Frames_Busy                        ; $1EFD
    ld a, BANK(Sgb_DataSndPackets)                ; $1F00
    ld hl, Sgb_DataSndPackets + $60               ; $1F02
    call Sgb_SendPacket                           ; $1F05
    ld bc, $0004                                  ; $1F08
    call Delay_Frames_Busy                        ; $1F0B
    ld a, BANK(Sgb_DataSndPackets)                ; $1F0E
    ld hl, Sgb_DataSndPackets + $70               ; $1F10
    call Sgb_SendPacket                           ; $1F13
    ld bc, $0004                                  ; $1F16
    call Delay_Frames_Busy                        ; $1F19

    ; The palettes (PAL_TRN), the attributes (ATTR_TRN), PAL_SET.
    ld a, BANK(Sgb_PalTrnPacket)                  ; $1F1C
    ld hl, Sgb_PalTrnPacket                       ; $1F1E
    call Sgb_SendVramTransfer                     ; $1F21
    ld bc, $0004                                  ; $1F24
    call Delay_Frames_Busy                        ; $1F27
    ld a, BANK(Sgb_AttrTrnPacket)                 ; $1F2A
    ld hl, Sgb_AttrTrnPacket                      ; $1F2C
    call Sgb_SendVramTransfer                     ; $1F2F
    ld bc, $0004                                  ; $1F32
    call Delay_Frames_Busy                        ; $1F35
    ld a, BANK(Sgb_PalSetPacket)                  ; $1F38
    ld hl, Sgb_PalSetPacket                       ; $1F3A
    call Sgb_SendPacket                           ; $1F3D
    ld bc, $0004                                  ; $1F40
    call Delay_Frames_Busy                        ; $1F43

    ; The border: its tiles in two halves (CHR_TRN), its map and palettes (PCT_TRN).
    ld a, BANK(Sgb_ChrTrnPacket0)                 ; $1F46
    ld hl, Sgb_ChrTrnPacket0                      ; $1F48
    call Sgb_SendVramTransfer                     ; $1F4B
    ld bc, $0004                                  ; $1F4E
    call Delay_Frames_Busy                        ; $1F51
    ld a, BANK(Sgb_ChrTrnPacket1)                 ; $1F54
    ld hl, Sgb_ChrTrnPacket1                      ; $1F56
    call Sgb_SendVramTransfer                     ; $1F59
    ld bc, $0004                                  ; $1F5C
    call Delay_Frames_Busy                        ; $1F5F
    ld a, BANK(Sgb_PctTrnPacket)                  ; $1F62
    ld hl, Sgb_PctTrnPacket                       ; $1F64
    call Sgb_SendVramTransfer                     ; $1F67
    ret                                           ; $1F6A



; ================================================================================================================
; Sgb_MaskFreeze
; Super Game Boy: MASK_EN 1 (freeze the picture) once, if an SGB is present and the mask is not already on; sets
; `hSgbMaskActive`.
; -- cross-references, generated from the code --
; Called by: Sgb_SendInitSequence
; Calls: Delay_Frames_Busy, Sgb_SendPacket
; Reads: hSgbMaskActive, hSgbPresent
; Writes: hSgbMaskActive
; ================================================================================================================
; C: MASK_EN freeze ($B9 $01) once; sets sgb_mask_active
Sgb_MaskFreeze::
    ; Only on a Super Game Boy, and only once.
    ldh a, [hSgbPresent]                          ; $1F6B
    and a                                         ; $1F6D
    ret z                                         ; $1F6E

    ldh a, [hSgbMaskActive]                       ; $1F6F
    and a                                         ; $1F71
    ret nz                                        ; $1F72

    ; The packet, then 4 frames for the SGB to take it.
    ld a, BANK(Sgb_MaskEnPackets)                 ; $1F73
    ld hl, Sgb_MaskEnPackets                      ; $1F75
    call Sgb_SendPacket                           ; $1F78
    ld bc, $0004                                  ; $1F7B
    call Delay_Frames_Busy                        ; $1F7E
    ld a, $ff                                     ; $1F81
    ldh [hSgbMaskActive], a                       ; $1F83
    ret                                           ; $1F85



; ================================================================================================================
; Sgb_MaskCancel
; Super Game Boy: after 2 frames, MASK_EN 0 (show the Game Boy screen again) if the freeze is on; clears
; `hSgbMaskActive`. Called by the copyright screens and the start-up erase prompt.
; -- cross-references, generated from the code --
; Called by: Boot_EraseAllPrompt_Far, Mode19_State00_CopyrightScreens
; Calls: Delay_Frames_Busy, Sgb_SendPacket
; Reads: hSgbMaskActive, hSgbPresent
; Writes: hSgbMaskActive
; ================================================================================================================
; C: MASK_EN cancel ($B9 $00) if the freeze is on
Sgb_MaskCancel::
    ldh a, [hSgbPresent]                          ; $1F86
    and a                                         ; $1F88
    ret z                                         ; $1F89

    ; 2 frames first, so that the new screen is there before it is shown.
    ld bc, $0002                                  ; $1F8A
    call Delay_Frames_Busy                        ; $1F8D
    ldh a, [hSgbMaskActive]                       ; $1F90
    and a                                         ; $1F92
    ret z                                         ; $1F93

    ; The second packet of the pair: mask off.
    ld a, BANK(Sgb_MaskEnPackets)                 ; $1F94
    ld hl, Sgb_MaskEnPackets + $10                ; $1F96
    call Sgb_SendPacket                           ; $1F99
    ld bc, $0004                                  ; $1F9C
    call Delay_Frames_Busy                        ; $1F9F
    xor a                                         ; $1FA2
    ldh [hSgbMaskActive], a                       ; $1FA3
    ret                                           ; $1FA5



; ================================================================================================================
; Blit_SpriteToBg
; The software blitter of the PAINT pen and the STAMP tool: draws a picture at any pixel position into the
; background tiles. In: B = x, C = y (pixels of the 20 x 18 tile screen), HL = an 8-byte descriptor: width (bit 7:
; mask from the picture, bit 6: source 16 tiles wide), height, picture (2bpp tiles: address, bank), mask (1 byte
; per pixel row, 8 per tile: address, bank).
; Builds `wBlitPatchList`, one 5-byte record per pixel row and destination tile (VRAM address, AND mask, two OR
; bytes), then writes it to VRAM in HBlanks. A mask bit 1 keeps the background pixel.
; -- cross-references, generated from the code --
; Called by: Pen_Draw, Stamp_Commit
; Calls: Blit_ApplyPatchList, Blit_BuildPatchList, Blit_ImagePass, Blit_MaskPass_SrcA, Blit_MaskPass_SrcB,
;     Blit_PrepareMasks
; Reads: hBlitFlagMaskFromA
; Writes: hBlitFlagMaskFromA, hBlitFlagStride
; Takes the address of: hBlitWidth
; ================================================================================================================
; C: software sprite-to-BG blit; HL = 8-byte descriptor (width / height / source A / source B)
Blit_SpriteToBg::
    ; Copy the descriptor to `hBlitWidth`..; take the two flags out of the width.
    push bc                                       ; $1FA6
    ld de, hBlitWidth                             ; $1FA7
    ld b, $08                                     ; $1FAA

jr_000_1fac:
    ld a, [hl+]                                   ; $1FAC
    ld [de], a                                    ; $1FAD
    inc de                                        ; $1FAE
    dec b                                         ; $1FAF
    jr nz, jr_000_1fac                            ; $1FB0

    ld hl, hBlitWidth                             ; $1FB2
    ld a, [hl]                                    ; $1FB5
    and $80                                       ; $1FB6
    ldh [hBlitFlagMaskFromA], a                   ; $1FB8
    res 7, [hl]                                   ; $1FBA
    ld a, [hl]                                    ; $1FBC
    and $40                                       ; $1FBD
    ldh [hBlitFlagStride], a                      ; $1FBF
    res 6, [hl]                                   ; $1FC1
    pop bc                                        ; $1FC3

    ; VRAM addresses, shift and edge masks, then the AND masks (from the mask, or from the picture: colour 0
    ; transparent), the OR bytes, and the VRAM writes.
    call Blit_BuildPatchList                      ; $1FC4
    push bc                                       ; $1FC7
    call Blit_PrepareMasks                        ; $1FC8
    ldh a, [hBlitFlagMaskFromA]                   ; $1FCB
    and a                                         ; $1FCD
    jr nz, jr_000_1fd5                            ; $1FCE

    call Blit_MaskPass_SrcB                       ; $1FD0
    jr jr_000_1fd8                                ; $1FD3

jr_000_1fd5:
    call Blit_MaskPass_SrcA                       ; $1FD5

jr_000_1fd8:
    call Blit_ImagePass                           ; $1FD8
    pop bc                                        ; $1FDB
    call Blit_ApplyPatchList                      ; $1FDC
    ret                                           ; $1FDF



; ================================================================================================================
; Blit_MaskTbl_Copy_Dead
; -- cross-references, generated from the code --
; Data: 16 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: 16 bytes identical to 20A4; no reader found; L3 unref: no routine of this build names it; evidence I: the
; Japanese label Blit_MaskTbl_Copy_Dead (00:1EDE) is I; non-use cannot be proven, so the tag stays I
Blit_MaskTbl_Copy_Dead::
    db $ff, $7f, $3f, $1f, $0f, $07, $03, $01, $ff, $80, $c0, $e0, $f0, $f8, $fc, $fe


; ================================================================================================================
; Blit_MakePatchEntry
; One patch record at DE for the pixel (B, C): the VRAM address of the tile row (`Blit_TileRowPtrTbl` row C / 8,
; column B / 8, plus 2 x (C mod 8)); DE moves on 5 bytes (the masks are filled later).
; -- cross-references, generated from the code --
; Called by: Blit_BuildPatchList
; ================================================================================================================
; C: computes the tile address for one cell through the row table 00:2272 and stores a patch record. L3 pass: executed
; in BGB in 7 replay(s) of the organic corpus, modes 10 11 (roms/jp_rev_a/experiments/l3_names/)
Blit_MakePatchEntry::
    ; The row's VRAM address: entry C / 8 of the pointer table.
    push de                                       ; $1FF0
    ld a, c                                       ; $1FF1
    and $f8                                       ; $1FF2
    srl a                                         ; $1FF4
    srl a                                         ; $1FF6
    ld e, a                                       ; $1FF8
    ld d, $00                                     ; $1FF9
    ld hl, Blit_TileRowPtrTbl                     ; $1FFB

    ; Plus B / 8 columns, looked up in the row's own list, plus 2 bytes per line of the tile.
    add hl, de                                    ; $1FFE
    ld a, [hl+]                                   ; $1FFF
    ld h, [hl]                                    ; $2000
    ld l, a                                       ; $2001
    ld a, b                                       ; $2002
    and $f8                                       ; $2003
    srl a                                         ; $2005
    srl a                                         ; $2007
    ld e, a                                       ; $2009
    add hl, de                                    ; $200A
    pop de                                        ; $200B
    ld a, c                                       ; $200C
    and $07                                       ; $200D
    sla a                                         ; $200F
    add [hl]                                      ; $2011
    ld [de], a                                    ; $2012

    ; Stored in the record; the 3 mask bytes are skipped.
    inc hl                                        ; $2013
    inc de                                        ; $2014
    ld a, [hl]                                    ; $2015
    ld [de], a                                    ; $2016
    inc de                                        ; $2017
    inc de                                        ; $2018
    inc de                                        ; $2019
    inc de                                        ; $201A
    ret                                           ; $201B



; ================================================================================================================
; Blit_BuildPatchList
; Fills `wBlitPatchList`: for each of the height's pixel rows, one record per destination tile ((x mod 8 + width -
; 1) / 8 + 1 tiles); ends with a 0 address.
; -- cross-references, generated from the code --
; Called by: Blit_SpriteToBg
; Calls: Blit_MakePatchEntry
; Reads: hBlitDstTiles, hBlitHeight, hBlitRows
; Writes: hBlitDstTiles, hBlitRows
; Takes the address of: hBlitWidth, wBlitPatchList
; ================================================================================================================
; C: builds the 5-byte patch list at $C800 for the destination rectangle. L3 pass: executed in BGB in 7 replay(s) of
; the organic corpus, modes 10 11 (roms/jp_rev_a/experiments/l3_names/)
Blit_BuildPatchList::
    ; How many tiles the picture covers in a row, from the pixel offset in the first one.
    push bc                                       ; $201C
    ld hl, hBlitWidth                             ; $201D
    ld a, b                                       ; $2020
    and $07                                       ; $2021
    add [hl]                                      ; $2023
    dec a                                         ; $2024
    srl a                                         ; $2025
    srl a                                         ; $2027
    srl a                                         ; $2029
    inc a                                         ; $202B
    ldh [hBlitDstTiles], a                        ; $202C
    ldh a, [hBlitHeight]                          ; $202E
    ldh [hBlitRows], a                            ; $2030
    ld de, wBlitPatchList                         ; $2032
    ldh a, [hBlitRows]                            ; $2035

    ; One pixel row per pass.
jr_000_2037:
    push af                                       ; $2037
    push bc                                       ; $2038
    ldh a, [hBlitDstTiles]                        ; $2039

    ; One record per tile, 8 pixels further right each time.
jr_000_203b:
    push af                                       ; $203B
    call Blit_MakePatchEntry                      ; $203C
    ld a, b                                       ; $203F
    add $08                                       ; $2040
    ld b, a                                       ; $2042
    pop af                                        ; $2043
    dec a                                         ; $2044
    jr nz, jr_000_203b                            ; $2045

    pop bc                                        ; $2047
    pop af                                        ; $2048
    inc c                                         ; $2049
    dec a                                         ; $204A
    jr nz, jr_000_2037                            ; $204B

    ; A 0 address ends the list.
    pop bc                                        ; $204D
    xor a                                         ; $204E
    ld [de], a                                    ; $204F
    inc de                                        ; $2050
    ld [de], a                                    ; $2051
    ret                                           ; $2052



; ================================================================================================================
; Blit_PrepareMasks
; From x mod 8 and the width: the page of `Blit_ShiftTbl` (rotate right by x mod 8), the left mask (pixels of the
; first tile from x on) and the right mask (pixels of the last tile before x + width), each with its complement;
; the number of source tiles per row, and the source stride after 8 rows (width / 8 - 1 tiles, or 15 for a
; 16-tile-wide sheet).
; -- cross-references, generated from the code --
; Called by: Blit_SpriteToBg
; Reads: hBlitFlagStride, hBlitWidth
; Writes: hBlitLeftMask, hBlitRightMask, hBlitShiftPage, hBlitSrcTiles, hBlitStride
; Takes the address of: hBlitWidth
; ================================================================================================================
; C: derives the shift page and the left / right edge masks from the x offset and width. L3 pass: executed in BGB in 7
; replay(s) of the organic corpus, modes 10 11 (roms/jp_rev_a/experiments/l3_names/)
Blit_PrepareMasks::
    ld a, b                                       ; $2053
    and $07                                       ; $2054

    ; The rotation page from x mod 8.
    add HIGH(Blit_ShiftTbl)                       ; $2056
    ldh [hBlitShiftPage], a                       ; $2058
    ld a, b                                       ; $205A
    and $07                                       ; $205B
    ld e, a                                       ; $205D
    ld d, $00                                     ; $205E

    ; The left edge's mask and its complement.
    ld hl, Blit_LeftMaskTbl                       ; $2060
    add hl, de                                    ; $2063
    ld a, [hl]                                    ; $2064
    ldh [hBlitLeftMask], a                        ; $2065
    cpl                                           ; $2067
    ldh [hBlitLeftMask + $1], a                   ; $2068
    ld hl, hBlitWidth                             ; $206A
    ld a, b                                       ; $206D
    add [hl]                                      ; $206E
    and $07                                       ; $206F
    ld e, a                                       ; $2071
    ld d, $00                                     ; $2072

    ; The right edge's mask, from (x + width) mod 8.
    ld hl, Blit_RightMaskTbl                      ; $2074
    add hl, de                                    ; $2077
    ld a, [hl]                                    ; $2078
    ldh [hBlitRightMask], a                       ; $2079
    cpl                                           ; $207B
    ldh [hBlitRightMask + $1], a                  ; $207C

    ; Source tiles per row: (width - 1) / 8 + 1.
    ldh a, [hBlitWidth]                           ; $207E
    dec a                                         ; $2080
    srl a                                         ; $2081
    srl a                                         ; $2083
    srl a                                         ; $2085
    inc a                                         ; $2087
    ldh [hBlitSrcTiles], a                        ; $2088

    ; The stride: (width / 8 - 1) tiles, or $F0 for a sheet 16 tiles wide.
    ldh a, [hBlitFlagStride]                      ; $208A
    and a                                         ; $208C
    jr nz, jr_000_209f                            ; $208D

    ldh a, [hBlitWidth]                           ; $208F
    srl a                                         ; $2091
    srl a                                         ; $2093
    srl a                                         ; $2095
    dec a                                         ; $2097
    swap a                                        ; $2098
    and $f0                                       ; $209A
    ldh [hBlitStride], a                          ; $209C
    ret                                           ; $209E


jr_000_209f:
    ld a, $f0                                     ; $209F
    ldh [hBlitStride], a                          ; $20A1
    ret                                           ; $20A3



; ================================================================================================================
; Blit_LeftMaskTbl
; -- cross-references, generated from the code --
; Data: 8 bytes
; Shown on: mode $10 state $03 (PAINT tool - draw), mode $11 state $04 (STAMP tool - place)
; Address taken by: Blit_PrepareMasks
; ================================================================================================================
; C: 8 byte mask table indexed by x mod 8. L3 pass: read in BGB in 7 replay(s) of the organic corpus, modes 10 11
; (roms/jp_rev_a/experiments/l3_names/)
Blit_LeftMaskTbl::
    db $ff, $7f, $3f, $1f, $0f, $07, $03, $01


; ================================================================================================================
; Blit_RightMaskTbl
; -- cross-references, generated from the code --
; Data: 8 bytes
; Shown on: mode $10 state $03 (PAINT tool - draw), mode $11 state $04 (STAMP tool - place)
; Address taken by: Blit_PrepareMasks
; ================================================================================================================
; C: 9 byte mask table indexed by (x+w) mod 8. L3 pass: read in BGB in 7 replay(s) of the organic corpus, modes 10 11
; (roms/jp_rev_a/experiments/l3_names/)
Blit_RightMaskTbl::
    db $ff, $80, $c0, $e0, $f0, $f8, $fc, $fe


; ================================================================================================================
; Blit_MaskPass_SrcB
; The AND masks from the 1-bit mask (source B): each mask byte, rotated by x mod 8, goes left part into this
; tile's record and right part into the next one's; the first record of a row starts with the complement of the
; left mask (keep the pixels left of x), the last one gets the complement of the right mask (keep those right of
; the edge).
; -- cross-references, generated from the code --
; Called by: Blit_SpriteToBg
; Reads: hBlitDstTiles, hBlitLeftMask, hBlitRows, hBlitShiftPage, hBlitSrcB, hBlitSrcTiles, hBlitStride, hBlitTmp
;     (+ 1 more)
; Writes: hBlitTmp, hRomBankShadow
; Takes the address of: hBlitLeftMask, hBlitRightMask, wBlitFirstAndMask
; ================================================================================================================
; C: mask pass using source B as the explicit 1-bit mask
Blit_MaskPass_SrcB::
    ; Source B's address and bank; DE = the first record's AND mask.
    ldh a, [hBlitSrcB]                            ; $20B4
    ld l, a                                       ; $20B6
    ldh a, [hBlitSrcB + $1]                       ; $20B7
    ld h, a                                       ; $20B9
    ldh a, [hRomBankShadow]                       ; $20BA
    push af                                       ; $20BC
    ldh a, [hBlitSrcB + $2]                       ; $20BD
    ldh [hRomBankShadow], a                       ; $20BF
    ld [rROMB0], a                                ; $20C1
    ld de, wBlitFirstAndMask                      ; $20C4
    ld b, $08                                     ; $20C7
    ldh a, [hBlitRows]                            ; $20C9

    ; Each pixel line: its first record starts with the complement of the left mask.
jr_000_20cb:
    push af                                       ; $20CB
    push hl                                       ; $20CC
    ldh a, [hBlitLeftMask + $1]                   ; $20CD
    ld [de], a                                    ; $20CF
    ldh a, [hBlitSrcTiles]                        ; $20D0
    ld c, a                                       ; $20D2
    ldh a, [hBlitDstTiles]                        ; $20D3

    ; Each destination tile: the mask byte (0 past the source's width; the next source tile 8 bytes on) rotated by x
    ; mod 8 (`hBlitShiftPage`); the part from x on OR'd into this record, the rest into the next one (5 bytes on).
jr_000_20d5:
    push af                                       ; $20D5
    push bc                                       ; $20D6
    ld a, c                                       ; $20D7
    and a                                         ; $20D8
    jr z, jr_000_20e0                             ; $20D9

    ld a, [hl]                                    ; $20DB
    ld bc, $0008                                  ; $20DC
    add hl, bc                                    ; $20DF

jr_000_20e0:
    push hl                                       ; $20E0
    ld l, a                                       ; $20E1
    ldh a, [hBlitShiftPage]                       ; $20E2
    ld h, a                                       ; $20E4
    ld a, [hl]                                    ; $20E5
    ldh [hBlitTmp], a                             ; $20E6
    ld hl, hBlitLeftMask                          ; $20E8
    and [hl]                                      ; $20EB
    ld l, e                                       ; $20EC
    ld h, d                                       ; $20ED
    or [hl]                                       ; $20EE
    ld [hl], a                                    ; $20EF
    inc de                                        ; $20F0
    inc de                                        ; $20F1
    inc de                                        ; $20F2
    inc de                                        ; $20F3
    inc de                                        ; $20F4
    ldh a, [hBlitTmp]                             ; $20F5
    ld hl, hBlitLeftMask + $1                     ; $20F7
    and [hl]                                      ; $20FA
    ld [de], a                                    ; $20FB
    pop hl                                        ; $20FC
    pop bc                                        ; $20FD
    pop af                                        ; $20FE
    dec c                                         ; $20FF
    dec a                                         ; $2100
    jr nz, jr_000_20d5                            ; $2101

    ; The line's last record: OR the complement of the right mask.
    push de                                       ; $2103
    dec de                                        ; $2104
    dec de                                        ; $2105
    dec de                                        ; $2106
    dec de                                        ; $2107
    dec de                                        ; $2108
    ld hl, hBlitRightMask + $1                    ; $2109
    ld a, [de]                                    ; $210C
    or [hl]                                       ; $210D
    ld [de], a                                    ; $210E

    ; The next mask line; after 8, the next tile row (stride / 2 on).
    pop de                                        ; $210F
    pop hl                                        ; $2110
    inc hl                                        ; $2111
    dec b                                         ; $2112
    jr nz, jr_000_211d                            ; $2113

    ldh a, [hBlitStride]                          ; $2115
    srl a                                         ; $2117
    ld c, a                                       ; $2119
    add hl, bc                                    ; $211A
    ld b, $08                                     ; $211B

jr_000_211d:
    pop af                                        ; $211D
    dec a                                         ; $211E
    jr nz, jr_000_20cb                            ; $211F

    ; The bank restored.
    pop af                                        ; $2121
    ldh [hRomBankShadow], a                       ; $2122
    ld [rROMB0], a                                ; $2124
    ret                                           ; $2127



; ================================================================================================================
; Blit_MaskPass_SrcA
; Like `Blit_MaskPass_SrcB`, with the mask made from the picture (source A): NOT (plane 0 OR plane 1), so colour 0
; pixels keep the background.
; -- cross-references, generated from the code --
; Called by: Blit_SpriteToBg
; Reads: hBlitDstTiles, hBlitLeftMask, hBlitRows, hBlitShiftPage, hBlitSrcA, hBlitSrcTiles, hBlitStride, hBlitTmp
;     (+ 1 more)
; Writes: hBlitTmp, hRomBankShadow
; Takes the address of: hBlitLeftMask, hBlitRightMask, wBlitFirstAndMask
; ================================================================================================================
; C: mask pass deriving the mask from source A (OR of both planes)
Blit_MaskPass_SrcA::
    ; Map the picture's bank; DE = the first record's AND mask.
    ldh a, [hBlitSrcA]                            ; $2128
    ld l, a                                       ; $212A
    ldh a, [hBlitSrcA + $1]                       ; $212B
    ld h, a                                       ; $212D
    ldh a, [hRomBankShadow]                       ; $212E
    push af                                       ; $2130
    ldh a, [hBlitSrcA + $2]                       ; $2131
    ldh [hRomBankShadow], a                       ; $2133
    ld [rROMB0], a                                ; $2135
    ld de, wBlitFirstAndMask                      ; $2138
    ld b, $08                                     ; $213B
    ldh a, [hBlitRows]                            ; $213D

    ; One pixel line: the row's first mask starts as the complement of the left mask (keep the pixels left of x).
jr_000_213f:
    push af                                       ; $213F
    push hl                                       ; $2140
    ldh a, [hBlitLeftMask + $1]                   ; $2141
    ld [de], a                                    ; $2143
    ldh a, [hBlitSrcTiles]                        ; $2144
    ld c, a                                       ; $2146
    ldh a, [hBlitDstTiles]                        ; $2147

    ; Per tile: the mask is NOT (plane 0 OR plane 1), colour 0 transparent (0 past the source width), rotated, split
    ; between this record (OR'd) and the next (written).
jr_000_2149:
    push af                                       ; $2149
    push bc                                       ; $214A
    ld a, c                                       ; $214B
    and a                                         ; $214C
    jr z, jr_000_2157                             ; $214D

    ld a, [hl+]                                   ; $214F
    or [hl]                                       ; $2150
    cpl                                           ; $2151
    dec hl                                        ; $2152
    ld bc, $0010                                  ; $2153
    add hl, bc                                    ; $2156

jr_000_2157:
    push hl                                       ; $2157
    ld l, a                                       ; $2158
    ldh a, [hBlitShiftPage]                       ; $2159
    ld h, a                                       ; $215B
    ld a, [hl]                                    ; $215C
    ldh [hBlitTmp], a                             ; $215D
    ld hl, hBlitLeftMask                          ; $215F
    and [hl]                                      ; $2162
    ld l, e                                       ; $2163
    ld h, d                                       ; $2164
    or [hl]                                       ; $2165
    ld [hl], a                                    ; $2166
    inc de                                        ; $2167
    inc de                                        ; $2168
    inc de                                        ; $2169
    inc de                                        ; $216A
    inc de                                        ; $216B
    ldh a, [hBlitTmp]                             ; $216C
    ld hl, hBlitLeftMask + $1                     ; $216E
    and [hl]                                      ; $2171
    ld [de], a                                    ; $2172
    pop hl                                        ; $2173
    pop bc                                        ; $2174
    pop af                                        ; $2175
    dec c                                         ; $2176
    dec a                                         ; $2177
    jr nz, jr_000_2149                            ; $2178

    ; The last record keeps the pixels right of the picture (OR the right mask's complement).
    push de                                       ; $217A
    dec de                                        ; $217B
    dec de                                        ; $217C
    dec de                                        ; $217D
    dec de                                        ; $217E
    dec de                                        ; $217F
    ld hl, hBlitRightMask + $1                    ; $2180
    ld a, [de]                                    ; $2183
    or [hl]                                       ; $2184
    ld [de], a                                    ; $2185
    pop de                                        ; $2186

    ; Next source line; the stride after 8 lines; then the bank back.
    pop hl                                        ; $2187
    inc hl                                        ; $2188
    inc hl                                        ; $2189
    dec b                                         ; $218A
    jr nz, jr_000_2193                            ; $218B

    ldh a, [hBlitStride]                          ; $218D
    ld c, a                                       ; $218F
    add hl, bc                                    ; $2190
    ld b, $08                                     ; $2191

jr_000_2193:
    pop af                                        ; $2193
    dec a                                         ; $2194
    jr nz, jr_000_213f                            ; $2195

    pop af                                        ; $2197
    ldh [hRomBankShadow], a                       ; $2198
    ld [rROMB0], a                                ; $219A
    ret                                           ; $219D



; ================================================================================================================
; Blit_ImagePass
; The OR bytes of the records: both bit planes of the picture (source A), rotated by x mod 8 and split between
; this tile and the next like the masks; the last record of each row is cut at the right edge.
; -- cross-references, generated from the code --
; Called by: Blit_SpriteToBg
; Reads: hBlitRows, hBlitSrcA, hRomBankShadow
; Writes: hRomBankShadow
; Takes the address of: wBlitFirstOrBytes
; ================================================================================================================
; C: image pass (2-bit source A)
Blit_ImagePass::
    ldh a, [hBlitSrcA]                            ; $219E
    ld l, a                                       ; $21A0
    ldh a, [hBlitSrcA + $1]                       ; $21A1
    ld h, a                                       ; $21A3
    ldh a, [hRomBankShadow]                       ; $21A4
    push af                                       ; $21A6
    ldh a, [hBlitSrcA + $2]                       ; $21A7
    ldh [hRomBankShadow], a                       ; $21A9
    ld [rROMB0], a                                ; $21AB
    ld de, wBlitFirstOrBytes                      ; $21AE
    ld b, $08                                     ; $21B1
    ldh a, [hBlitRows]                            ; $21B3


; ================================================================================================================
; Blit_ImagePass_Loop
; The image pass, one pixel line of the picture per turn (A = lines left): the two plane bytes of each source
; tile, rotated by x mod 8, are split between this destination record (bits from x on, OR'd in) and the next (the
; bits that spill over, written); then the row's last record is cut at the right edge; then the next source line
; (the source stride after every 8 lines).
; -- cross-references, generated from the code --
; Reads: hBlitDstTiles, hBlitShiftPage, hBlitSrcTiles, hBlitStride, hBlitTmp
; Writes: hBlitTmp, hRomBankShadow
; Takes the address of: hBlitLeftMask, hBlitRightMask
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: loop top of the image pass: saves AF/HL, clears two bytes at DE, runs the next 8 lines (branch target; code read)
Blit_ImagePass_Loop::
    ; Clear the plane bytes of the row's first record.
    push af                                       ; $21B5
    push hl                                       ; $21B6
    xor a                                         ; $21B7
    ld [de], a                                    ; $21B8
    inc de                                        ; $21B9
    ld [de], a                                    ; $21BA
    dec de                                        ; $21BB
    ldh a, [hBlitSrcTiles]                        ; $21BC
    ld c, a                                       ; $21BE
    ldh a, [hBlitDstTiles]                        ; $21BF

    ; Per destination tile: the source tile's two plane bytes through the rotation page (`hBlitShiftPage`), or 0 once
    ; the source tiles of the row are used up.
jr_000_21c1:
    push af                                       ; $21C1
    push bc                                       ; $21C2
    ld a, c                                       ; $21C3
    and a                                         ; $21C4
    jr z, jr_000_21e0                             ; $21C5

    ld a, [hl+]                                   ; $21C7
    push hl                                       ; $21C8
    ld l, a                                       ; $21C9
    ldh a, [hBlitShiftPage]                       ; $21CA
    ld h, a                                       ; $21CC
    ld a, [hl]                                    ; $21CD
    ldh [hBlitTmp], a                             ; $21CE
    pop hl                                        ; $21D0
    ld a, [hl]                                    ; $21D1
    ld bc, $000f                                  ; $21D2
    add hl, bc                                    ; $21D5
    push hl                                       ; $21D6
    ld l, a                                       ; $21D7
    ldh a, [hBlitShiftPage]                       ; $21D8
    ld h, a                                       ; $21DA
    ld a, [hl]                                    ; $21DB
    ldh [hBlitTmp + $1], a                        ; $21DC
    jr jr_000_21e5                                ; $21DE

jr_000_21e0:
    ldh [hBlitTmp], a                             ; $21E0
    ldh [hBlitTmp + $1], a                        ; $21E2
    push hl                                       ; $21E4

    ; Left part (`hBlitLeftMask`) OR'd into this record, right part (its complement) written into the next record, 5
    ; bytes on.
jr_000_21e5:
    ldh a, [hBlitTmp]                             ; $21E5
    ld hl, hBlitLeftMask                          ; $21E7
    and [hl]                                      ; $21EA
    ld l, e                                       ; $21EB
    ld h, d                                       ; $21EC
    or [hl]                                       ; $21ED
    ld [hl], a                                    ; $21EE
    inc de                                        ; $21EF
    ldh a, [hBlitTmp + $1]                        ; $21F0
    ld hl, hBlitLeftMask                          ; $21F2
    and [hl]                                      ; $21F5
    ld l, e                                       ; $21F6
    ld h, d                                       ; $21F7
    or [hl]                                       ; $21F8
    ld [hl], a                                    ; $21F9
    inc de                                        ; $21FA
    inc de                                        ; $21FB
    inc de                                        ; $21FC
    inc de                                        ; $21FD
    ldh a, [hBlitTmp]                             ; $21FE
    ld hl, hBlitLeftMask + $1                     ; $2200
    and [hl]                                      ; $2203
    ld [de], a                                    ; $2204
    inc de                                        ; $2205
    ldh a, [hBlitTmp + $1]                        ; $2206
    ld hl, hBlitLeftMask + $1                     ; $2208
    and [hl]                                      ; $220B
    ld [de], a                                    ; $220C
    dec de                                        ; $220D
    pop hl                                        ; $220E
    pop bc                                        ; $220F
    pop af                                        ; $2210
    dec c                                         ; $2211
    dec a                                         ; $2212
    jr nz, jr_000_21c1                            ; $2213

    ; The row's last record ANDed with the right edge mask.
    push de                                       ; $2215
    dec de                                        ; $2216
    dec de                                        ; $2217
    dec de                                        ; $2218
    dec de                                        ; $2219
    dec de                                        ; $221A
    ld hl, hBlitRightMask                         ; $221B
    ld a, [de]                                    ; $221E
    and [hl]                                      ; $221F
    ld [de], a                                    ; $2220
    inc de                                        ; $2221
    ld a, [de]                                    ; $2222
    and [hl]                                      ; $2223
    ld [de], a                                    ; $2224
    dec de                                        ; $2225
    pop de                                        ; $2226

    ; Next source line; after 8 lines, the stride to the next tile row of the picture.
    pop hl                                        ; $2227
    inc hl                                        ; $2228
    inc hl                                        ; $2229
    dec b                                         ; $222A
    jr nz, jr_000_2233                            ; $222B

    ldh a, [hBlitStride]                          ; $222D
    ld c, a                                       ; $222F
    add hl, bc                                    ; $2230
    ld b, $08                                     ; $2231

jr_000_2233:
    pop af                                        ; $2233
    dec a                                         ; $2234
    jp nz, Blit_ImagePass_Loop                    ; $2235

    pop af                                        ; $2238
    ldh [hRomBankShadow], a                       ; $2239
    ld [rROMB0], a                                ; $223B
    ret                                           ; $223E



; ================================================================================================================
; Blit_ApplyPatchList
; Writes `wBlitPatchList` to VRAM: for each record, the two bytes of the tile row become (byte AND mask) OR plane
; byte; each write waits for a line between 32 and 135 and for HBlank, so it can run with the screen on. A 0
; address ends the list.
; -- cross-references, generated from the code --
; Called by: Blit_SpriteToBg
; Takes the address of: wBlitPatchList
; ================================================================================================================
; C: applies the $C800 patch list to the tile buffer
Blit_ApplyPatchList::
    ld hl, wBlitPatchList                         ; $223F

    ; A short pause between two records.
jr_000_2242:
    ld a, $04                                     ; $2242

jr_000_2244:
    nop                                           ; $2244
    dec a                                         ; $2245
    jr nz, jr_000_2244                            ; $2246

    ; The address; 0 ends the list.
    ld a, [hl+]                                   ; $2248
    ld e, a                                       ; $2249
    ld d, [hl]                                    ; $224A
    or d                                          ; $224B
    ret z                                         ; $224C

    ; The mask (L) and the two plane bytes (C, B).
    inc hl                                        ; $224D
    ld a, [hl+]                                   ; $224E
    ld c, [hl]                                    ; $224F
    inc hl                                        ; $2250
    ld b, [hl]                                    ; $2251
    inc hl                                        ; $2252
    push hl                                       ; $2253
    ld l, a                                       ; $2254

    ; Lines 32 to 135 only, and in HBlank.
jr_000_2255:
    ldh a, [rLY]                                  ; $2255
    cp $20                                        ; $2257
    jr c, jr_000_2255                             ; $2259

    cp $88                                        ; $225B
    jr nc, jr_000_2255                            ; $225D

jr_000_225f:
    ldh a, [rSTAT]                                ; $225F
    and $03                                       ; $2261
    jr nz, jr_000_225f                            ; $2263

    ; Both plane bytes in one HBlank.
    ld a, [de]                                    ; $2265
    and l                                         ; $2266
    or c                                          ; $2267
    ld [de], a                                    ; $2268
    inc de                                        ; $2269
    ld a, [de]                                    ; $226A
    and l                                         ; $226B
    or b                                          ; $226C
    ld [de], a                                    ; $226D
    inc de                                        ; $226E
    pop hl                                        ; $226F
    jr jr_000_2242                                ; $2270


; ================================================================================================================
; Blit_TileRowPtrTbl
; -- cross-references, generated from the code --
; Data: 36 bytes
; Address taken by: Blit_MakePatchEntry
; ================================================================================================================
; C: 18 words: pointer to the VRAM address row of each tile row. L3 pass: read in BGB in 7 replay(s) of the organic
; corpus, modes 10 11 (roms/jp_rev_a/experiments/l3_names/); C: the Japanese bytes with relocated pointers only (every
; differing byte is in a word that maps through the byte map)
Blit_TileRowPtrTbl::
    dw Blit_TileAddrTbl
    dw Blit_TileAddrTbl + $28
    dw Blit_TileAddrTbl + $50
    dw Blit_TileAddrTbl + $78
    dw Blit_TileAddrTbl + $A0
    dw Blit_TileAddrTbl + $C8
    dw Blit_TileAddrTbl + $F0
    dw Blit_TileAddrTbl + $118
    dw Blit_TileAddrTbl + $140
    dw Blit_TileAddrTbl + $168
    dw Blit_TileAddrTbl + $190
    dw Blit_TileAddrTbl + $1B8
    dw Blit_TileAddrTbl + $1E0
    dw Blit_TileAddrTbl + $208
    dw Blit_TileAddrTbl + $230
    dw Blit_TileAddrTbl + $258
    dw Blit_TileAddrTbl + $280
    dw Blit_TileAddrTbl + $2A8


; ================================================================================================================
; Blit_TileAddrTbl
; -- cross-references, generated from the code --
; Data: binary (720 bytes, INCBIN)
; Listed in: Blit_TileRowPtrTbl
; ================================================================================================================
; C: 18 rows x 20 words: low/high byte of the VRAM address of each tile cell (2 bytes per entry). L3 pass: read in BGB
; in 7 replay(s) of the organic corpus, modes 10 11 (roms/jp_rev_a/experiments/l3_names/)
Blit_TileAddrTbl::
    INCBIN "data/bank_00/Blit_TileAddrTbl.bin" ; $2296, 720 bytes

; ================================================================================================================
; Oam_AddMeta_B02_6F16
; Adds sprite list A of the pointer table `OamPtrTbl_B02_6F16` (bank 2) to the OAM shadow at `hOamCursor`, C added
; to each Y and B to each X. Keeps BC, DE, HL.
; -- cross-references, generated from the code --
; Called by: DjTitle_DrawArrowDown2, DjTitle_DrawArrowLeft, DjTitle_DrawArrowLeft3, DjTitle_DrawArrowRight,
;     DjTitle_DrawArrowRight3, DjTitle_DrawArrowUp2, DjTitle_DrawFrame2, DjTitle_DrawFrame3 (+ 16 more)
; Reads: hRomBankShadow
; Writes: hRomBankShadow
; ================================================================================================================
; C: adds an OAM list from the pointer table 02:6F16 (A = index) at the OAM cursor; BC = Y/X offset
Oam_AddMeta_B02_6F16::
    ; DE = 2 x the list number.
    push bc                                       ; $2566
    push de                                       ; $2567
    push hl                                       ; $2568
    ld e, a                                       ; $2569
    ld d, $00                                     ; $256A
    sla e                                         ; $256C
    rl d                                          ; $256E
    ldh a, [hRomBankShadow]                       ; $2570

    ; The bank and the pointer table of this entry point; the rest is shared.
    push af                                       ; $2572
    ld a, $02                                     ; $2573
    ldh [hRomBankShadow], a                       ; $2575
    ld [rROMB0], a                                ; $2577
    ld hl, OamPtrTbl_B02_6F16                     ; $257A
    jr Oam_AddMeta_Common                         ; $257D


; ================================================================================================================
; Oam_AddMeta_B02_52BD
; Same as `Oam_AddMeta_B02_6F16` with the table `OamPtrTbl_B02_52BD` (bank 2).
; -- cross-references, generated from the code --
; Called by: Ball_DrawMenuBall, Ball_MenuAnimA, Ball_MenuAnimB, Ball_MenuAnimC, Ball_MenuDrawCursor,
;     CommentEditor_DrawCaret, CommentEditor_DrawGridCursor, CommentEditor_DrawTextCursor (+ 44 more)
; Reads: hRomBankShadow
; Writes: hRomBankShadow
; ================================================================================================================
; C: same with the table 02:52BD
Oam_AddMeta_B02_52BD::
    ; DE = 2 x the list number.
    push bc                                       ; $257F
    push de                                       ; $2580
    push hl                                       ; $2581
    ld e, a                                       ; $2582
    ld d, $00                                     ; $2583
    sla e                                         ; $2585
    rl d                                          ; $2587
    ldh a, [hRomBankShadow]                       ; $2589

    ; The bank and the pointer table of this entry point; the rest is shared.
    push af                                       ; $258B
    ld a, $02                                     ; $258C
    ldh [hRomBankShadow], a                       ; $258E
    ld [rROMB0], a                                ; $2590
    ld hl, OamPtrTbl_B02_52BD                     ; $2593
    jr Oam_AddMeta_Common                         ; $2596


; ================================================================================================================
; Oam_AddMeta_B01_5D2B
; Same as `Oam_AddMeta_B02_6F16` with the table `OamPtrTbl_B01_5D2B` (bank 1, 246 lists).
; -- cross-references, generated from the code --
; Called by: Ball_DrawHud, Ball_DrawObject, Ball_DrawPauseText, Ball_DrawPlayer, BorderPicker_DrawNumber,
;     Compose_DrawJitter, DjEd_DrawEnvPeriodDigit, DjEd_DrawFieldCursor (+ 70 more)
; Jumped to from: SpaceFever_DrawEnemySprite
; Reads: hRomBankShadow
; Writes: hRomBankShadow
; ================================================================================================================
; C: same with the table 01:5D2B (246 entries)
Oam_AddMeta_B01_5D2B::
    ; DE = 2 x the list number.
    push bc                                       ; $2598
    push de                                       ; $2599
    push hl                                       ; $259A
    ld e, a                                       ; $259B
    ld d, $00                                     ; $259C
    sla e                                         ; $259E
    rl d                                          ; $25A0
    ldh a, [hRomBankShadow]                       ; $25A2

    ; The bank and the pointer table of this entry point; the rest is shared.
    push af                                       ; $25A4
    ld a, $01                                     ; $25A5
    ldh [hRomBankShadow], a                       ; $25A7
    ld [rROMB0], a                                ; $25A9
    ld hl, OamPtrTbl_B01_5D2B                     ; $25AC
    jr Oam_AddMeta_Common                         ; $25AF


; ================================================================================================================
; Oam_AddMeta_B01_4000
; Same as `Oam_AddMeta_B02_6F16` with the table `OamPtrTbl_B01_4000` (bank 1, 249 lists).
; -- cross-references, generated from the code --
; Called by: AlbumPage_DrawChoiceA, AlbumPage_DrawChoiceB, AlbumPage_DrawDown, AlbumPage_DrawUp,
;     AnimEd_Ctx0_Decor_RowLoop, AnimEd_Ctx1_BorderSprite, AnimEd_Ctx1_Decor, AnimEd_Ctx2_BorderSprite (+ 59 more)
; Reads: hRomBankShadow
; Writes: hRomBankShadow
; ================================================================================================================
; C: same with the table 01:4000 (249 entries)
Oam_AddMeta_B01_4000::
    ; DE = 2 x the list number.
    push bc                                       ; $25B1
    push de                                       ; $25B2
    push hl                                       ; $25B3
    ld e, a                                       ; $25B4
    ld d, $00                                     ; $25B5
    sla e                                         ; $25B7
    rl d                                          ; $25B9
    ldh a, [hRomBankShadow]                       ; $25BB

    ; Bank 1 and its table; falls through to the shared tail.
    push af                                       ; $25BD
    ld a, $01                                     ; $25BE
    ldh [hRomBankShadow], a                       ; $25C0
    ld [rROMB0], a                                ; $25C2
    ld hl, OamPtrTbl_B01_4000                     ; $25C5


; ================================================================================================================
; Oam_AddMeta_Common
; The shared tail of the four adders: a sprite list is 4-byte OAM records (Y, X, tile, attributes) ended by a Y of
; $80; each is copied to `wOamShadow` at `hOamCursor` with C added to Y and B to X, and the cursor moves on. There
; is no check against the 40-sprite limit. Restores the ROM bank and BC, DE, HL.
; -- cross-references, generated from the code --
; Jumped to from: Oam_AddMeta_B01_5D2B, Oam_AddMeta_B02_52BD, Oam_AddMeta_B02_6F16
; Reads: hOamCursor
; Writes: hOamCursor, hRomBankShadow
; Takes the address of: wOamShadow
; ================================================================================================================
; C: shared tail: copies 4-byte records (Y+C
Oam_AddMeta_Common::
    ; The list's address, and the write place in the OAM shadow.
    add hl, de                                    ; $25C8
    ld a, [hl+]                                   ; $25C9
    ld e, a                                       ; $25CA
    ld a, [hl]                                    ; $25CB
    ld d, a                                       ; $25CC
    ldh a, [hOamCursor]                           ; $25CD
    ld l, a                                       ; $25CF
    ld h, HIGH(wOamShadow)                        ; $25D0

    ; A Y of $80 ends the list.
jr_000_25d2:
    ld a, [de]                                    ; $25D2
    cp $80                                        ; $25D3
    jr z, jr_000_25e6                             ; $25D5

    ; Y + C, X + B, then tile and attributes as they are.
    add c                                         ; $25D7
    ld [hl+], a                                   ; $25D8
    inc de                                        ; $25D9
    ld a, [de]                                    ; $25DA
    add b                                         ; $25DB
    ld [hl+], a                                   ; $25DC
    inc de                                        ; $25DD
    ld a, [de]                                    ; $25DE
    ld [hl+], a                                   ; $25DF
    inc de                                        ; $25E0
    ld a, [de]                                    ; $25E1
    ld [hl+], a                                   ; $25E2
    inc de                                        ; $25E3
    jr jr_000_25d2                                ; $25E4

    ; The cursor for the next list; the caller's bank back.
jr_000_25e6:
    ld a, l                                       ; $25E6
    ldh [hOamCursor], a                           ; $25E7
    pop af                                        ; $25E9
    ldh [hRomBankShadow], a                       ; $25EA
    ld [rROMB0], a                                ; $25EC
    pop hl                                        ; $25EF
    pop de                                        ; $25F0
    pop bc                                        ; $25F1
    ret                                           ; $25F2



; ================================================================================================================
; Oam_AddMetaTile_B02_6F16_Dead
; The adder with a tile offset (D added to each tile number, read back from the stack), table
; `OamPtrTbl_B02_6F16`; unreferenced. (I)
; -- cross-references, generated from the code --
; Reads: hRomBankShadow
; Writes: hRomBankShadow
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: variant of the adder that also adds D to the tile number; unreferenced; L3 unref: no routine of this build names
; it; evidence I: the Japanese label Oam_AddMetaTile_B02_6E4B_Dead (00:24F1) is I; non-use cannot be proven, so the
; tag stays I
Oam_AddMetaTile_B02_6F16_Dead::
    ; DE = 2 x the list number.
    push bc                                       ; $25F3
    push de                                       ; $25F4
    push hl                                       ; $25F5
    ld e, a                                       ; $25F6
    ld d, $00                                     ; $25F7
    sla e                                         ; $25F9
    rl d                                          ; $25FB
    ldh a, [hRomBankShadow]                       ; $25FD

    ; The bank and the pointer table of this entry point; the rest is shared.
    push af                                       ; $25FF
    ld a, $02                                     ; $2600
    ldh [hRomBankShadow], a                       ; $2602
    ld [rROMB0], a                                ; $2604
    ld hl, OamPtrTbl_B02_6F16                     ; $2607
    jr jr_000_2655                                ; $260A


; ================================================================================================================
; Oam_AddMetaTile_B02_52BD
; The adder with a tile offset, table `OamPtrTbl_B02_52BD`: like `Oam_AddMeta_Common`, and D (the caller's, read
; back from the stack) is added to each tile number. One caller, the credits scroll.
; -- cross-references, generated from the code --
; Called by: Mode08_State16_CreditsScroll
; Reads: hRomBankShadow
; Writes: hRomBankShadow
; ================================================================================================================
; C: variant that also adds D to the tile number (one caller 09:5139)
Oam_AddMetaTile_B02_52BD::
    ; DE = 2 x the list number.
    push bc                                       ; $260C
    push de                                       ; $260D
    push hl                                       ; $260E
    ld e, a                                       ; $260F
    ld d, $00                                     ; $2610
    sla e                                         ; $2612
    rl d                                          ; $2614
    ldh a, [hRomBankShadow]                       ; $2616

    ; The bank and the pointer table of this entry point; the rest is shared.
    push af                                       ; $2618
    ld a, $02                                     ; $2619
    ldh [hRomBankShadow], a                       ; $261B
    ld [rROMB0], a                                ; $261D
    ld hl, OamPtrTbl_B02_52BD                     ; $2620
    jr jr_000_2655                                ; $2623


; ================================================================================================================
; Oam_AddMetaTile_B01_5D2B_Dead
; The adder with a tile offset D, table `OamPtrTbl_B01_5D2B`; unreferenced. (I)
; -- cross-references, generated from the code --
; Reads: hRomBankShadow
; Writes: hRomBankShadow
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: variant with tile offset; unreferenced; L3 unref: no routine of this build names it; evidence I: the Japanese
; label Oam_AddMetaTile_B01_5D47_Dead (00:2523) is I; non-use cannot be proven, so the tag stays I
Oam_AddMetaTile_B01_5D2B_Dead::
    ; DE = 2 x the list number.
    push bc                                       ; $2625
    push de                                       ; $2626
    push hl                                       ; $2627
    ld e, a                                       ; $2628
    ld d, $00                                     ; $2629
    sla e                                         ; $262B
    rl d                                          ; $262D
    ldh a, [hRomBankShadow]                       ; $262F

    ; The bank and the pointer table of this entry point; the rest is shared.
    push af                                       ; $2631
    ld a, $01                                     ; $2632
    ldh [hRomBankShadow], a                       ; $2634
    ld [rROMB0], a                                ; $2636
    ld hl, OamPtrTbl_B01_5D2B                     ; $2639
    jr jr_000_2655                                ; $263C


; ================================================================================================================
; Oam_AddMetaTile_B01_4000_Dead
; The adder with a tile offset D, table `OamPtrTbl_B01_4000`; unreferenced. (I)
; -- cross-references, generated from the code --
; Reads: hOamCursor, hRomBankShadow
; Writes: hOamCursor, hRomBankShadow
; Takes the address of: wOamShadow
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: variant with tile offset; unreferenced; L3 unref: no routine of this build names it; evidence I: the Japanese
; label Oam_AddMetaTile_B01_4000_Dead (00:253C) is I; non-use cannot be proven, so the tag stays I
Oam_AddMetaTile_B01_4000_Dead::
    push bc                                       ; $263E
    push de                                       ; $263F
    push hl                                       ; $2640
    ld e, a                                       ; $2641
    ld d, $00                                     ; $2642
    sla e                                         ; $2644
    rl d                                          ; $2646
    ldh a, [hRomBankShadow]                       ; $2648
    push af                                       ; $264A
    ld a, $01                                     ; $264B
    ldh [hRomBankShadow], a                       ; $264D
    ld [rROMB0], a                                ; $264F

    ; The meta-sprite's pointer in bank 1.
    ld hl, OamPtrTbl_B01_4000                     ; $2652

jr_000_2655:
    add hl, de                                    ; $2655
    ld a, [hl+]                                   ; $2656
    ld e, a                                       ; $2657
    ld a, [hl]                                    ; $2658
    ld d, a                                       ; $2659
    ldh a, [hOamCursor]                           ; $265A
    ld l, a                                       ; $265C
    ld h, HIGH(wOamShadow)                        ; $265D

jr_000_265f:
    ld a, [de]                                    ; $265F

    ; Each 4-byte entry until $80: Y + C, X + B, tile + the caller's D, attributes.
    cp $80                                        ; $2660
    jr z, jr_000_2678                             ; $2662

    add c                                         ; $2664
    ld [hl+], a                                   ; $2665
    inc de                                        ; $2666
    ld a, [de]                                    ; $2667
    add b                                         ; $2668
    ld [hl+], a                                   ; $2669
    inc de                                        ; $266A
    ld a, [de]                                    ; $266B
    push hl                                       ; $266C
    ld hl, sp+$07                                 ; $266D  the caller's D, pushed at the entry
    add [hl]                                      ; $266F
    pop hl                                        ; $2670
    ld [hl+], a                                   ; $2671
    inc de                                        ; $2672
    ld a, [de]                                    ; $2673
    ld [hl+], a                                   ; $2674
    inc de                                        ; $2675
    jr jr_000_265f                                ; $2676

jr_000_2678:
    ld a, l                                       ; $2678
    ldh [hOamCursor], a                           ; $2679
    pop af                                        ; $267B
    ldh [hRomBankShadow], a                       ; $267C
    ld [rROMB0], a                                ; $267E
    pop hl                                        ; $2681
    pop de                                        ; $2682
    pop bc                                        ; $2683
    ret                                           ; $2684



; ================================================================================================================
; Img_ReduceToThumbnail
; Photo -> the 32 x 28 thumbnail (4 x 4 tiles, the last row of tiles half used). In: HL = a 3-byte source
; descriptor (address, bank: a ROM bank below $A000, else an SRAM bank), BC = the destination tiles. Each
; thumbnail pixel is the sum of the 16 shades (0-3) of a 4 x 4 block of the photo (`Img_PairLookup`), 0-48,
; brought to 2 bits as (sum + 0 or 8) / 16 by `Img_PackQuadBits` (a fixed pattern of rounding offsets).
; -- cross-references, generated from the code --
; Called by: Photo_SaveShot_Far, Photo_StoreImage_Far
; Calls: Img_PackQuadBits, Img_PairLookup
; Reads: hBankTmp, hRomBankShadow
; Writes: hBankTmp, hRomBankShadow
; Takes the address of: wReducerAccum
; ================================================================================================================
; C: photo -> 32x28 thumbnail (4x4 blocks with the quantizer); callers 02:472C / 02:47ED
Img_ReduceToThumbnail::
    push bc                                       ; $2685
    push de                                       ; $2686
    push hl                                       ; $2687
    ld e, [hl]                                    ; $2688
    inc hl                                        ; $2689
    ld a, [hl+]                                   ; $268A
    ld d, a                                       ; $268B
    cp $a0                                        ; $268C
    ld a, [hl]                                    ; $268E
    jr nc, jr_000_26a0                            ; $268F

    ldh [hBankTmp], a                             ; $2691
    ldh a, [hRomBankShadow]                       ; $2693
    push af                                       ; $2695
    ldh a, [hBankTmp]                             ; $2696
    ldh [hRomBankShadow], a                       ; $2698
    ld [rROMB0], a                                ; $269A
    scf                                           ; $269D
    jr jr_000_26a4                                ; $269E

jr_000_26a0:
    ld [rRAMB], a                                 ; $26A0
    and a                                         ; $26A3

    ; 4 rows of thumbnail tiles (the 4th: 2 groups of 4 pixel rows), 4 tiles across.
jr_000_26a4:
    push af                                       ; $26A4
    ld h, b                                       ; $26A5
    ld l, c                                       ; $26A6
    ld c, $04                                     ; $26A7

jr_000_26a9:
    push bc                                       ; $26A9
    ld b, $04                                     ; $26AA
    ld a, c                                       ; $26AC
    cp $01                                        ; $26AD
    jr nz, jr_000_26b3                            ; $26AF

    ld b, $02                                     ; $26B1

jr_000_26b3:
    ld c, $04                                     ; $26B3
    push hl                                       ; $26B5

jr_000_26b6:
    push bc                                       ; $26B6
    push hl                                       ; $26B7

    ; Sum 4 source rows into the 16 accumulators `wReducerAccum` (left and right halves of each 8-pixel row).
    ld hl, wReducerAccum                          ; $26B8
    ld b, $08                                     ; $26BB

jr_000_26bd:
    ld c, $04                                     ; $26BD
    xor a                                         ; $26BF
    ld [hl+], a                                   ; $26C0
    ld [hl], a                                    ; $26C1

jr_000_26c2:
    call Img_PairLookup                           ; $26C2
    push af                                       ; $26C5
    and $0f                                       ; $26C6
    add [hl]                                      ; $26C8
    ld [hl-], a                                   ; $26C9
    pop af                                        ; $26CA
    swap a                                        ; $26CB
    and $0f                                       ; $26CD
    add [hl]                                      ; $26CF
    ld [hl+], a                                   ; $26D0
    dec c                                         ; $26D1
    jr nz, jr_000_26c2                            ; $26D2

    inc hl                                        ; $26D4
    dec b                                         ; $26D5
    jr nz, jr_000_26bd                            ; $26D6

    pop hl                                        ; $26D8
    push de                                       ; $26D9
    push hl                                       ; $26DA

    ; Pack the sums into the two bit planes of thumbnail rows.
    ld hl, wReducerAccum                          ; $26DB
    ld de, $0080                                  ; $26DE
    call Img_PackQuadBits                         ; $26E1
    pop hl                                        ; $26E4
    ld [hl], c                                    ; $26E5
    inc hl                                        ; $26E6
    ld [hl], b                                    ; $26E7
    inc hl                                        ; $26E8
    push hl                                       ; $26E9
    ld hl, wReducerAccum + $2                     ; $26EA
    ld de, $0008                                  ; $26ED
    call Img_PackQuadBits                         ; $26F0
    pop hl                                        ; $26F3
    ld [hl], c                                    ; $26F4
    inc hl                                        ; $26F5
    ld [hl], b                                    ; $26F6
    ld bc, $000d                                  ; $26F7
    add hl, bc                                    ; $26FA
    pop de                                        ; $26FB
    pop bc                                        ; $26FC
    dec c                                         ; $26FD
    jr nz, jr_000_26b6                            ; $26FE

    pop hl                                        ; $2700
    inc hl                                        ; $2701
    inc hl                                        ; $2702
    inc hl                                        ; $2703
    inc hl                                        ; $2704
    dec b                                         ; $2705
    jr nz, jr_000_26b3                            ; $2706

    ld bc, $0030                                  ; $2708
    add hl, bc                                    ; $270B
    pop bc                                        ; $270C
    dec c                                         ; $270D
    jr nz, jr_000_26a9                            ; $270E

    pop af                                        ; $2710
    jr nc, jr_000_2719                            ; $2711

    pop af                                        ; $2713
    ldh [hRomBankShadow], a                       ; $2714
    ld [rROMB0], a                                ; $2716

jr_000_2719:
    pop hl                                        ; $2719
    pop de                                        ; $271A
    pop bc                                        ; $271B
    ret                                           ; $271C



; ================================================================================================================
; Img_PairLookup
; The shades of one 8-pixel row (two bit-plane bytes at DE, DE += 2): A high nibble = sum of the left 4 pixels'
; shades, low nibble = the right 4 (`Img_PairLookupTbl`: popcount of each nibble of a byte; plane 1 counts twice).
; -- cross-references, generated from the code --
; Called by: Img_ReduceToThumbnail
; ================================================================================================================
; C: two bytes through the table at $37xx -> one 2-bit value (b + 2*c). L3 pass: executed in BGB in 3 replay(s) of the
; organic corpus, modes 10 14 (roms/jp_rev_a/experiments/l3_names/)
Img_PairLookup::
    ; Plane 0: one count per nibble.
    push bc                                       ; $271D
    push hl                                       ; $271E
    ld b, $00                                     ; $271F
    ld a, [de]                                    ; $2721
    inc de                                        ; $2722
    ld l, a                                       ; $2723
    ld h, HIGH(Img_PairLookupTbl)                 ; $2724
    ld b, [hl]                                    ; $2726

    ; Plane 1 counts double: a shade is plane 0 + 2 x plane 1.
    ld a, [de]                                    ; $2727
    inc de                                        ; $2728
    ld l, a                                       ; $2729
    ld h, HIGH(Img_PairLookupTbl)                 ; $272A
    ld a, [hl]                                    ; $272C
    sla a                                         ; $272D
    add b                                         ; $272F
    pop hl                                        ; $2730
    pop bc                                        ; $2731
    ret                                           ; $2732



; ================================================================================================================
; Img_PackQuadBits
; Packs 4 pairs of block sums at HL (4 bytes apart) into one thumbnail row: each sum + D (first) or + E (second),
; bits 4-5 of the result into the planes B and C (an offset $08 rounds, $80 or 0 truncates).
; -- cross-references, generated from the code --
; Called by: Img_ReduceToThumbnail
; ================================================================================================================
; C: packs four rows of 2-bit values into BC after adding the dither offsets D / E. L3 pass: executed in BGB in 3
; replay(s) of the organic corpus, modes 10 14 (roms/jp_rev_a/experiments/l3_names/)
Img_PackQuadBits::
    ld bc, $0000                                  ; $2733
    ld a, $04                                     ; $2736

    ; First sum of the pair: bit 4 of the result goes to plane B or C by two shifts through the carry.
jr_000_2738:
    push af                                       ; $2738
    ld a, [hl+]                                   ; $2739
    add d                                         ; $273A
    swap a                                        ; $273B
    srl a                                         ; $273D
    rl c                                          ; $273F
    srl a                                         ; $2741
    rl b                                          ; $2743

    ; Second sum, then 2 bytes skipped to the next pair.
    ld a, [hl+]                                   ; $2745
    add e                                         ; $2746
    swap a                                        ; $2747
    srl a                                         ; $2749
    rl c                                          ; $274B
    srl a                                         ; $274D
    rl b                                          ; $274F
    inc hl                                        ; $2751
    inc hl                                        ; $2752
    pop af                                        ; $2753
    dec a                                         ; $2754
    jr nz, jr_000_2738                            ; $2755

    ret                                           ; $2757



; ================================================================================================================
; Img_ReduceTo64x56
; Photo -> the 64 x 56 preview (8 x 7 tiles) at BC, 2 x 2 photo pixels per preview pixel (`Img_CombineNibbleMap`,
; `Img_QuantizeBlockDither`). In: HL = a 3-byte source descriptor (address, bank: ROM below $A000, else SRAM).
; Stops with carry when a key other than A or Start is held between two rows of tiles (the caller retries later);
; else carry clear. Used by the multi-print screen and the animation editor's preview.
; -- cross-references, generated from the code --
; Called by: AnimEd_PreviewTick, Print_IdleThumbnailRefresh
; Reads: hBankTmp, hRomBankShadow
; Writes: hBankTmp, hRomBankShadow
; ================================================================================================================
; C: photo -> 64x56 preview at $C000
Img_ReduceTo64x56::
    ; The source: address, then bank.
    push bc                                       ; $2758
    push de                                       ; $2759
    push hl                                       ; $275A
    ld e, [hl]                                    ; $275B
    inc hl                                        ; $275C
    ld a, [hl+]                                   ; $275D
    ld d, a                                       ; $275E
    cp $a0                                        ; $275F
    ld a, [hl]                                    ; $2761
    jr nc, jr_000_2773                            ; $2762

    ; In ROM: its bank, the old one kept.
    ldh [hBankTmp], a                             ; $2764
    ldh a, [hRomBankShadow]                       ; $2766
    push af                                       ; $2768
    ldh a, [hBankTmp]                             ; $2769
    ldh [hRomBankShadow], a                       ; $276B
    ld [rROMB0], a                                ; $276D
    scf                                           ; $2770
    jr jr_000_2777                                ; $2771

    ; In the save RAM. The carry remembers which it was.
jr_000_2773:
    ld [rRAMB], a                                 ; $2773
    and a                                         ; $2776

    ; 7 rows of tiles.
jr_000_2777:
    push af                                       ; $2777
    ld h, b                                       ; $2778
    ld l, c                                       ; $2779
    ld c, $07                                     ; $277A


; ================================================================================================================
; Img_ReduceTo64x56_RowLoop
; Image processing: Row-group loop top of the 64x56 reducer (B = 2, C = 8 reloaded).
; -- cross-references, generated from the code --
; Jumped to from: Img_ReduceTo64x56_ColLoop
; ================================================================================================================
; C: row-group loop top of the 64x56 reducer (B = 2, C = 8 reloaded) (branch target; code read)
Img_ReduceTo64x56_RowLoop::
    push bc                                       ; $277C
    ld b, $02                                     ; $277D


; ================================================================================================================
; Img_ReduceTo64x56_ColLoop
; Image processing: Column loop top of the 64x56 reducer (C = 8 reloaded, B counts down).
; -- cross-references, generated from the code --
; Calls: Img_CombineNibbleMap, Img_QuantizeBlockDither
; Reads: hKeysHeld, wReducerResult
; Writes: hRomBankShadow
; Takes the address of: wReducerAccum
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: column loop top of the 64x56 reducer (C = 8 reloaded, B counts down) (branch target; code read)
Img_ReduceTo64x56_ColLoop::
    ld c, $08                                     ; $277F
    push hl                                       ; $2781

jr_000_2782:
    push bc                                       ; $2782
    push hl                                       ; $2783
    ld hl, wReducerAccum                          ; $2784
    ld b, $08                                     ; $2787

jr_000_2789:
    ld c, $02                                     ; $2789
    xor a                                         ; $278B
    ld [hl+], a                                   ; $278C
    ld [hl+], a                                   ; $278D
    ld [hl+], a                                   ; $278E
    ld [hl], a                                    ; $278F

jr_000_2790:
    call Img_CombineNibbleMap                     ; $2790
    ld a, [wReducerResult]                        ; $2793
    push af                                       ; $2796
    and $0f                                       ; $2797
    add [hl]                                      ; $2799
    ld [hl-], a                                   ; $279A
    pop af                                        ; $279B
    swap a                                        ; $279C
    and $0f                                       ; $279E
    add [hl]                                      ; $27A0
    ld [hl-], a                                   ; $27A1
    ld a, [wReducerResult + $1]                   ; $27A2
    push af                                       ; $27A5
    and $0f                                       ; $27A6
    add [hl]                                      ; $27A8
    ld [hl-], a                                   ; $27A9
    pop af                                        ; $27AA
    swap a                                        ; $27AB
    and $0f                                       ; $27AD
    add [hl]                                      ; $27AF
    ld [hl+], a                                   ; $27B0
    inc hl                                        ; $27B1
    inc hl                                        ; $27B2
    dec c                                         ; $27B3
    jr nz, jr_000_2790                            ; $27B4

    inc hl                                        ; $27B6
    dec b                                         ; $27B7
    jr nz, jr_000_2789                            ; $27B8

    pop hl                                        ; $27BA
    push de                                       ; $27BB
    push hl                                       ; $27BC
    ld hl, wReducerAccum                          ; $27BD
    ld de, $0020                                  ; $27C0
    call Img_QuantizeBlockDither                  ; $27C3
    pop hl                                        ; $27C6
    ld [hl], c                                    ; $27C7
    inc hl                                        ; $27C8
    ld [hl], b                                    ; $27C9
    inc hl                                        ; $27CA
    push hl                                       ; $27CB
    ld de, $0002                                  ; $27CC
    ld hl, wReducerAccum + $4                     ; $27CF
    call Img_QuantizeBlockDither                  ; $27D2
    pop hl                                        ; $27D5
    ld [hl], c                                    ; $27D6
    inc hl                                        ; $27D7
    ld [hl], b                                    ; $27D8
    inc hl                                        ; $27D9
    push hl                                       ; $27DA
    ld de, $0020                                  ; $27DB
    ld hl, wReducerAccum + $8                     ; $27DE
    call Img_QuantizeBlockDither                  ; $27E1
    pop hl                                        ; $27E4
    ld [hl], c                                    ; $27E5
    inc hl                                        ; $27E6
    ld [hl], b                                    ; $27E7
    inc hl                                        ; $27E8
    push hl                                       ; $27E9
    ld de, $0002                                  ; $27EA
    ld hl, wReducerAccum + $c                     ; $27ED
    call Img_QuantizeBlockDither                  ; $27F0
    pop hl                                        ; $27F3
    ld [hl], c                                    ; $27F4
    inc hl                                        ; $27F5
    ld [hl], b                                    ; $27F6
    ld bc, $0009                                  ; $27F7
    add hl, bc                                    ; $27FA
    pop de                                        ; $27FB
    pop bc                                        ; $27FC
    dec c                                         ; $27FD
    jr nz, jr_000_2782                            ; $27FE

    pop hl                                        ; $2800
    push bc                                       ; $2801
    ld bc, $0008                                  ; $2802
    add hl, bc                                    ; $2805
    pop bc                                        ; $2806
    dec b                                         ; $2807
    jp nz, Img_ReduceTo64x56_ColLoop              ; $2808

    ld bc, $0070                                  ; $280B
    add hl, bc                                    ; $280E
    pop bc                                        ; $280F

    ; A key held (not A or Start): give up, carry set.
    ldh a, [hKeysHeld]                            ; $2810
    and PADF_B | PADF_SELECT | PADF_START | PADF_RIGHT | PADF_LEFT | PADF_UP | PADF_DOWN ; $2812
    jr nz, jr_000_2828                            ; $2814

    dec c                                         ; $2816
    jp nz, Img_ReduceTo64x56_RowLoop              ; $2817

    pop af                                        ; $281A
    jr nc, jr_000_2823                            ; $281B

    pop af                                        ; $281D
    ldh [hRomBankShadow], a                       ; $281E
    ld [rROMB0], a                                ; $2820

jr_000_2823:
    pop hl                                        ; $2823
    pop de                                        ; $2824
    pop bc                                        ; $2825
    and a                                         ; $2826
    ret                                           ; $2827


jr_000_2828:
    pop af                                        ; $2828
    jr nc, jr_000_2831                            ; $2829

    pop af                                        ; $282B
    ldh [hRomBankShadow], a                       ; $282C
    ld [rROMB0], a                                ; $282E

jr_000_2831:
    pop hl                                        ; $2831
    pop de                                        ; $2832
    pop bc                                        ; $2833
    scf                                           ; $2834
    ret                                           ; $2835



; ================================================================================================================
; Img_ReduceQuadrantTo4x4Tiles
; A 64 x 64 quadrant of a photo -> 4 x 4 tiles (32 x 32 pixels) at BC, 2 x 2 pixels per pixel, rounded
; (`Img_QuantizeBlockRound`). In: HL = a 3-byte source descriptor, as `Img_ReduceTo64x56`.
; -- cross-references, generated from the code --
; Called by: Compose_LoadQuad0, Compose_LoadQuad1, Compose_LoadQuad2, Compose_LoadQuad3
; Reads: hBankTmp, hRomBankShadow
; Writes: hBankTmp, hRomBankShadow
; ================================================================================================================
; C: quadrant -> 4x4 tile grid at $C000-$C0FF
Img_ReduceQuadrantTo4x4Tiles::
    ; The source: address, then bank.
    push bc                                       ; $2836
    push de                                       ; $2837
    push hl                                       ; $2838
    ld e, [hl]                                    ; $2839
    inc hl                                        ; $283A
    ld a, [hl+]                                   ; $283B
    ld d, a                                       ; $283C
    cp $a0                                        ; $283D
    ld a, [hl]                                    ; $283F
    jr nc, jr_000_2851                            ; $2840

    ; In ROM: its bank, the old one kept.
    ldh [hBankTmp], a                             ; $2842
    ldh a, [hRomBankShadow]                       ; $2844
    push af                                       ; $2846
    ldh a, [hBankTmp]                             ; $2847
    ldh [hRomBankShadow], a                       ; $2849
    ld [rROMB0], a                                ; $284B
    scf                                           ; $284E
    jr jr_000_2855                                ; $284F

    ; In the save RAM. The carry remembers which it was.
jr_000_2851:
    ld [rRAMB], a                                 ; $2851
    and a                                         ; $2854

    ; 7 rows of tiles.
jr_000_2855:
    push af                                       ; $2855
    ld h, b                                       ; $2856
    ld l, c                                       ; $2857
    ld c, $04                                     ; $2858


; ================================================================================================================
; Img_ReduceQuadrantTo4x4Tiles_RowLoop
; Image processing: Row-group loop top of the quadrant reducer (B = 2, C = 4 reloaded).
; -- cross-references, generated from the code --
; Jumped to from: Img_ReduceQuadrantTo4x4Tiles_ColLoop
; ================================================================================================================
; C: row-group loop top of the quadrant reducer (B = 2, C = 4 reloaded) (branch target; code read)
Img_ReduceQuadrantTo4x4Tiles_RowLoop::
    push bc                                       ; $285A
    ld b, $02                                     ; $285B


; ================================================================================================================
; Img_ReduceQuadrantTo4x4Tiles_ColLoop
; Image processing: Column loop top of the quadrant reducer (C = 4 reloaded, B counts down).
; -- cross-references, generated from the code --
; Calls: Img_CombineNibbleMap, Img_QuantizeBlockRound
; Reads: wReducerResult
; Writes: hRomBankShadow
; Takes the address of: wReducerAccum
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: column loop top of the quadrant reducer (C = 4 reloaded, B counts down) (branch target; code read)
Img_ReduceQuadrantTo4x4Tiles_ColLoop::
    ; One source tile row of the quadrant: 4 destination tiles, each from 2 source tiles side by side.
    ld c, $04                                     ; $285D
    push hl                                       ; $285F

    ; Two source tiles (32 bytes at DE) into 8 accumulator rows of 4 sums, each sum a 2 x 2 block (two pixel lines
    ; through `Img_CombineNibbleMap`): rows 0-3 the left tile, 4-7 the right one.
jr_000_2860:
    push bc                                       ; $2860
    push hl                                       ; $2861
    ld hl, wReducerAccum                          ; $2862
    ld b, $08                                     ; $2865

jr_000_2867:
    ld c, $02                                     ; $2867
    xor a                                         ; $2869
    ld [hl+], a                                   ; $286A
    ld [hl+], a                                   ; $286B
    ld [hl+], a                                   ; $286C
    ld [hl], a                                    ; $286D

jr_000_286e:
    call Img_CombineNibbleMap                     ; $286E
    ld a, [wReducerResult]                        ; $2871
    push af                                       ; $2874
    and $0f                                       ; $2875
    add [hl]                                      ; $2877
    ld [hl-], a                                   ; $2878
    pop af                                        ; $2879
    swap a                                        ; $287A
    and $0f                                       ; $287C
    add [hl]                                      ; $287E
    ld [hl-], a                                   ; $287F
    ld a, [wReducerResult + $1]                   ; $2880
    push af                                       ; $2883
    and $0f                                       ; $2884
    add [hl]                                      ; $2886
    ld [hl-], a                                   ; $2887
    pop af                                        ; $2888
    swap a                                        ; $2889
    and $0f                                       ; $288B
    add [hl]                                      ; $288D
    ld [hl+], a                                   ; $288E
    inc hl                                        ; $288F
    inc hl                                        ; $2890
    dec c                                         ; $2891
    jr nz, jr_000_286e                            ; $2892

    inc hl                                        ; $2894
    dec b                                         ; $2895
    jr nz, jr_000_2867                            ; $2896

    ; Four destination lines: line r of the left and right tiles packed into one line (`Img_QuantizeBlockRound`); then
    ; the next destination tile (16 bytes on).
    ld hl, wReducerAccum                          ; $2898
    call Img_QuantizeBlockRound                   ; $289B
    pop hl                                        ; $289E
    ld [hl], c                                    ; $289F
    inc hl                                        ; $28A0
    ld [hl], b                                    ; $28A1
    inc hl                                        ; $28A2
    push hl                                       ; $28A3
    ld hl, wReducerAccum + $4                     ; $28A4
    call Img_QuantizeBlockRound                   ; $28A7
    pop hl                                        ; $28AA
    ld [hl], c                                    ; $28AB
    inc hl                                        ; $28AC
    ld [hl], b                                    ; $28AD
    inc hl                                        ; $28AE
    push hl                                       ; $28AF
    ld hl, wReducerAccum + $8                     ; $28B0
    call Img_QuantizeBlockRound                   ; $28B3
    pop hl                                        ; $28B6
    ld [hl], c                                    ; $28B7
    inc hl                                        ; $28B8
    ld [hl], b                                    ; $28B9
    inc hl                                        ; $28BA
    push hl                                       ; $28BB
    ld hl, wReducerAccum + $c                     ; $28BC
    call Img_QuantizeBlockRound                   ; $28BF
    pop hl                                        ; $28C2
    ld [hl], c                                    ; $28C3
    inc hl                                        ; $28C4
    ld [hl], b                                    ; $28C5
    ld bc, $0009                                  ; $28C6
    add hl, bc                                    ; $28C9
    pop bc                                        ; $28CA
    dec c                                         ; $28CB
    jr nz, jr_000_2860                            ; $28CC

    ; Source: past the other quadrant's half of the tile row ($80 bytes). Destination: the lower half of the same
    ; tiles (+ 8); after two source rows, the next row of destination tiles.
    ld a, e                                       ; $28CE
    add $80                                       ; $28CF
    ld e, a                                       ; $28D1
    jr nc, jr_000_28d5                            ; $28D2

    inc d                                         ; $28D4

jr_000_28d5:
    pop hl                                        ; $28D5
    push bc                                       ; $28D6
    ld bc, $0008                                  ; $28D7
    add hl, bc                                    ; $28DA
    pop bc                                        ; $28DB
    dec b                                         ; $28DC
    jp nz, Img_ReduceQuadrantTo4x4Tiles_ColLoop   ; $28DD

    ld bc, $0030                                  ; $28E0
    add hl, bc                                    ; $28E3
    pop bc                                        ; $28E4
    dec c                                         ; $28E5
    jp nz, Img_ReduceQuadrantTo4x4Tiles_RowLoop   ; $28E6

    ; The bank restored.
    pop af                                        ; $28E9
    jr nc, jr_000_28f2                            ; $28EA

    pop af                                        ; $28EC
    ldh [hRomBankShadow], a                       ; $28ED
    ld [rROMB0], a                                ; $28EF

jr_000_28f2:
    pop hl                                        ; $28F2
    pop de                                        ; $28F3
    pop bc                                        ; $28F4
    ret                                           ; $28F5



; ================================================================================================================
; Img_ReduceAlternateLinePairs
; Half the lines of a photo, halved: the 2 x 2 blocks of source lines 0-1, 4-5, 8-9 and so on (every other pair of
; lines; a source 4 bytes on gives lines 2-3, 6-7, ...), rounded (`Img_QuantizeBlockRound`). The result is 64 x 28
; pixels, 224 two-byte lines in the $1C0 bytes at BC. They come as 8-byte cells of four lines (two from each of
; two source tile rows), 8 cells per row group, 7 row groups. In: HL = a 3-byte source descriptor (address, bank:
; ROM below $A000, else SRAM). Its callers are COMPOSE's FUSION preview (`Compose_LoadFusionPreview1`,
; `Compose_LoadFusionPreview2`), which puts the two pictures on alternate lines of a 64 x 56 image (checked in
; BGB: `roms/jp_rev_a/experiments/easy_wins/compose/bgb_compose_end_picture2_changed.png`).
; -- cross-references, generated from the code --
; Called by: Compose_LoadFusionPreview1, Compose_LoadFusionPreview2
; Reads: hBankTmp, hRomBankShadow
; Writes: hBankTmp, hRomBankShadow
; ================================================================================================================
; C: every other pair of lines, 2 x 2 blocks: 64 x 28 to $C000-$C1BF (6 callers in bank 06, the FUSION preview). L3
; pass: executed in BGB in 4 replay(s) of the organic corpus, modes 17 (roms/jp_rev_a/experiments/l3_names/)
Img_ReduceAlternateLinePairs::
    ; The source: address, then bank.
    push bc                                       ; $28F6
    push de                                       ; $28F7
    push hl                                       ; $28F8
    ld e, [hl]                                    ; $28F9
    inc hl                                        ; $28FA
    ld a, [hl+]                                   ; $28FB
    ld d, a                                       ; $28FC
    cp $a0                                        ; $28FD
    ld a, [hl]                                    ; $28FF
    jr nc, jr_000_2911                            ; $2900

    ; In ROM: its bank, the old one kept.
    ldh [hBankTmp], a                             ; $2902
    ldh a, [hRomBankShadow]                       ; $2904
    push af                                       ; $2906
    ldh a, [hBankTmp]                             ; $2907
    ldh [hRomBankShadow], a                       ; $2909
    ld [rROMB0], a                                ; $290B
    scf                                           ; $290E
    jr jr_000_2915                                ; $290F

    ; In the save RAM. The carry remembers which it was.
jr_000_2911:
    ld [rRAMB], a                                 ; $2911
    and a                                         ; $2914

    ; 7 rows of tiles.
jr_000_2915:
    push af                                       ; $2915
    ld h, b                                       ; $2916
    ld l, c                                       ; $2917
    ld c, $07                                     ; $2918


; ================================================================================================================
; Img_ReduceAlternateLinePairs_RowLoop
; Image processing: Row-group loop top of the half-size reducer (B = 2, C = 8).
; -- cross-references, generated from the code --
; Calls: Img_CombineNibbleMap, Img_QuantizeBlockRound
; Reads: wReducerResult
; Writes: hRomBankShadow
; Takes the address of: wReducerAccum
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: row-group loop top of the half-size reducer (B = 2, C = 8) (branch target; code read)
Img_ReduceAlternateLinePairs_RowLoop::
    ; Two source tile rows, the upper (B = 2) then the lower; 8 cells across.
    push bc                                       ; $291A
    ld b, $02                                     ; $291B

jr_000_291d:
    ld c, $08                                     ; $291D
    push hl                                       ; $291F

    ; Two source tiles (32 bytes at DE): 4 accumulator rows of 4 sums, each a 2 x 2 block of lines 0-1 or 4-5 of a
    ; tile; lines 2-3 and 6-7 skipped.
jr_000_2920:
    push bc                                       ; $2920
    push hl                                       ; $2921
    ld hl, wReducerAccum                          ; $2922
    ld b, $04                                     ; $2925

jr_000_2927:
    ld c, $02                                     ; $2927
    xor a                                         ; $2929
    ld [hl+], a                                   ; $292A
    ld [hl+], a                                   ; $292B
    ld [hl+], a                                   ; $292C
    ld [hl], a                                    ; $292D

jr_000_292e:
    call Img_CombineNibbleMap                     ; $292E
    ld a, [wReducerResult]                        ; $2931
    push af                                       ; $2934
    and $0f                                       ; $2935
    add [hl]                                      ; $2937
    ld [hl-], a                                   ; $2938
    pop af                                        ; $2939
    swap a                                        ; $293A
    and $0f                                       ; $293C
    add [hl]                                      ; $293E
    ld [hl-], a                                   ; $293F
    ld a, [wReducerResult + $1]                   ; $2940
    push af                                       ; $2943
    and $0f                                       ; $2944
    add [hl]                                      ; $2946
    ld [hl-], a                                   ; $2947
    pop af                                        ; $2948
    swap a                                        ; $2949
    and $0f                                       ; $294B
    add [hl]                                      ; $294D
    ld [hl+], a                                   ; $294E
    inc hl                                        ; $294F
    inc hl                                        ; $2950
    dec c                                         ; $2951
    jr nz, jr_000_292e                            ; $2952

    inc de                                        ; $2954
    inc de                                        ; $2955
    inc de                                        ; $2956
    inc de                                        ; $2957
    inc hl                                        ; $2958
    inc hl                                        ; $2959
    inc hl                                        ; $295A
    inc hl                                        ; $295B
    inc hl                                        ; $295C
    dec b                                         ; $295D
    jr nz, jr_000_2927                            ; $295E

    ; Two lines of the cell: each the left and right tiles' blocks packed (`Img_QuantizeBlockRound`); then the next
    ; cell (8 bytes on).
    ld hl, wReducerAccum                          ; $2960
    call Img_QuantizeBlockRound                   ; $2963
    pop hl                                        ; $2966
    ld [hl], c                                    ; $2967
    inc hl                                        ; $2968
    ld [hl], b                                    ; $2969
    inc hl                                        ; $296A
    push hl                                       ; $296B
    ld hl, wReducerAccum + $8                     ; $296C
    call Img_QuantizeBlockRound                   ; $296F
    pop hl                                        ; $2972
    ld [hl], c                                    ; $2973
    inc hl                                        ; $2974
    ld [hl], b                                    ; $2975
    ld bc, $0005                                  ; $2976
    add hl, bc                                    ; $2979
    pop bc                                        ; $297A
    dec c                                         ; $297B
    jr nz, jr_000_2920                            ; $297C

    ; The lower source tile row fills bytes 4-7 of the same cells; then the next row group ($40 bytes on).
    pop hl                                        ; $297E
    push bc                                       ; $297F
    ld bc, $0004                                  ; $2980
    add hl, bc                                    ; $2983
    pop bc                                        ; $2984
    dec b                                         ; $2985
    jr nz, jr_000_291d                            ; $2986

    ld bc, $0038                                  ; $2988
    add hl, bc                                    ; $298B
    pop bc                                        ; $298C
    dec c                                         ; $298D
    jp nz, Img_ReduceAlternateLinePairs_RowLoop   ; $298E

    ; The bank restored.
    pop af                                        ; $2991
    jr nc, jr_000_299a                            ; $2992

    pop af                                        ; $2994
    ldh [hRomBankShadow], a                       ; $2995
    ld [rROMB0], a                                ; $2997

jr_000_299a:
    pop hl                                        ; $299A
    pop de                                        ; $299B
    pop bc                                        ; $299C
    ret                                           ; $299D



; ================================================================================================================
; Img_CombineNibbleMap
; The shade sums of the 4 pixel pairs of one 8-pixel row (two bit-plane bytes at DE, DE += 2), through
; `Img_NibbleMapTbl` ($36F0: 2 bits of a nibble -> their count, one count per nibble half): `wReducerResult` =
; pairs 1-2 (high / low nibble), `wReducerResult` + 1 = pairs 3-4; plane 1 counts twice. Each sum is 0-6.
; -- cross-references, generated from the code --
; Called by: Img_ReduceAlternateLinePairs_RowLoop, Img_ReduceQuadrantTo4x4Tiles_ColLoop, Img_ReduceTo64x56_ColLoop
; Writes: wReducerResult
; ================================================================================================================
; C: maps the nibbles of two bytes through the 16-entry table at 00:36F0 -> $D000 / $D001
Img_CombineNibbleMap::
    push bc                                       ; $299E
    push hl                                       ; $299F

    ; Plane 0: the counts of its two nibbles.
    ld a, [de]                                    ; $29A0
    and $0f                                       ; $29A1
    add $f0                                       ; $29A3
    ld l, a                                       ; $29A5
    ld h, $36                                     ; $29A6
    ld a, [hl]                                    ; $29A8
    ld c, a                                       ; $29A9
    ld a, [de]                                    ; $29AA
    swap a                                        ; $29AB
    and $0f                                       ; $29AD
    add $f0                                       ; $29AF
    ld l, a                                       ; $29B1
    ld h, $36                                     ; $29B2
    ld b, [hl]                                    ; $29B4
    inc de                                        ; $29B5
    ld a, [de]                                    ; $29B6
    and $0f                                       ; $29B7
    add $f0                                       ; $29B9
    ld l, a                                       ; $29BB
    ld h, $36                                     ; $29BC
    ld a, [hl]                                    ; $29BE

    ; Plane 1 counts twice: pairs 1-2.
    sla a                                         ; $29BF
    add c                                         ; $29C1
    ld [wReducerResult], a                        ; $29C2
    ld a, [de]                                    ; $29C5
    swap a                                        ; $29C6
    and $0f                                       ; $29C8
    add $f0                                       ; $29CA
    ld l, a                                       ; $29CC
    ld h, $36                                     ; $29CD
    ld a, [hl]                                    ; $29CF

    ; Pairs 3-4.
    sla a                                         ; $29D0
    add b                                         ; $29D2
    ld [wReducerResult + $1], a                   ; $29D3
    inc de                                        ; $29D6
    pop hl                                        ; $29D7
    pop bc                                        ; $29D8
    ret                                           ; $29D9



; ================================================================================================================
; Img_QuantizeBlockRound
; Packs 8 block sums (2 rows of 4, 16 bytes apart) into one tile row: each (sum + 2) / 4, bits 0-1 of the result
; into the planes C and B: 2 x 2 blocks (sums 0-12) to a shade 0-3, rounded.
; -- cross-references, generated from the code --
; Called by: Img_ReduceAlternateLinePairs_RowLoop, Img_ReduceQuadrantTo4x4Tiles_ColLoop
; ================================================================================================================
; C: adds 2 and keeps 2-bit level planes of an 8x2 block. L3 pass: executed in BGB in 19 replay(s) of the organic
; corpus, modes 17 (roms/jp_rev_a/experiments/l3_names/)
Img_QuantizeBlockRound::
    push de                                       ; $29DA
    ld de, $000c                                  ; $29DB
    ld bc, $0000                                  ; $29DE
    ld a, $02                                     ; $29E1

jr_000_29e3:
    push af                                       ; $29E3
    ld a, [hl+]                                   ; $29E4

    ; (sum + 2) / 4: bit 0 into plane C, bit 1 into plane B; four sums a row.
    add $02                                       ; $29E5
    srl a                                         ; $29E7
    srl a                                         ; $29E9
    srl a                                         ; $29EB
    rl c                                          ; $29ED
    srl a                                         ; $29EF
    rl b                                          ; $29F1
    ld a, [hl+]                                   ; $29F3
    add $02                                       ; $29F4
    srl a                                         ; $29F6
    srl a                                         ; $29F8
    srl a                                         ; $29FA
    rl c                                          ; $29FC
    srl a                                         ; $29FE
    rl b                                          ; $2A00
    ld a, [hl+]                                   ; $2A02
    add $02                                       ; $2A03
    srl a                                         ; $2A05
    srl a                                         ; $2A07
    srl a                                         ; $2A09
    rl c                                          ; $2A0B
    srl a                                         ; $2A0D
    rl b                                          ; $2A0F
    ld a, [hl+]                                   ; $2A11
    add $02                                       ; $2A12
    srl a                                         ; $2A14
    srl a                                         ; $2A16
    srl a                                         ; $2A18
    rl c                                          ; $2A1A
    srl a                                         ; $2A1C
    rl b                                          ; $2A1E

    ; Second row of sums, 16 bytes on.
    add hl, de                                    ; $2A20
    pop af                                        ; $2A21
    dec a                                         ; $2A22
    jr nz, jr_000_29e3                            ; $2A23

    pop de                                        ; $2A25
    ret                                           ; $2A26



; ================================================================================================================
; Img_QuantizeBlockDither
; As `Img_QuantizeBlockRound` with the offsets D and E in turn instead of 2 (callers: 0 / $20, which do not round,
; and 0 / 2): a fixed pattern of rounded and truncated pixels.
; -- cross-references, generated from the code --
; Called by: Img_ReduceTo64x56_ColLoop
; ================================================================================================================
; C: same with the dither offsets D / E. L3 pass: executed in BGB in 2 replay(s) of the organic corpus, modes 12 1E
; (roms/jp_rev_a/experiments/l3_names/)
Img_QuantizeBlockDither::
    ld bc, $0000                                  ; $2A27
    ld a, $02                                     ; $2A2A

jr_000_2a2c:
    push af                                       ; $2A2C
    ld a, [hl+]                                   ; $2A2D

    ; Each block sum + D or + E in turn, / 4; bit 0 into plane C, bit 1 into plane B.
    add d                                         ; $2A2E
    srl a                                         ; $2A2F
    srl a                                         ; $2A31
    srl a                                         ; $2A33
    rl c                                          ; $2A35
    srl a                                         ; $2A37
    rl b                                          ; $2A39
    ld a, [hl+]                                   ; $2A3B
    add e                                         ; $2A3C
    srl a                                         ; $2A3D
    srl a                                         ; $2A3F
    srl a                                         ; $2A41
    rl c                                          ; $2A43
    srl a                                         ; $2A45
    rl b                                          ; $2A47
    ld a, [hl+]                                   ; $2A49
    add d                                         ; $2A4A
    srl a                                         ; $2A4B
    srl a                                         ; $2A4D
    srl a                                         ; $2A4F
    rl c                                          ; $2A51
    srl a                                         ; $2A53
    rl b                                          ; $2A55
    ld a, [hl+]                                   ; $2A57
    add e                                         ; $2A58
    srl a                                         ; $2A59
    srl a                                         ; $2A5B
    srl a                                         ; $2A5D
    rl c                                          ; $2A5F
    srl a                                         ; $2A61
    rl b                                          ; $2A63
    ld a, l                                       ; $2A65

    ; Second row of sums, 16 bytes on.
    add $0c                                       ; $2A66
    ld l, a                                       ; $2A68
    jr nc, jr_000_2a6c                            ; $2A69

    inc h                                         ; $2A6B

jr_000_2a6c:
    pop af                                        ; $2A6C
    dec a                                         ; $2A6D
    jr nz, jr_000_2a2c                            ; $2A6E

    ret                                           ; $2A70



; ================================================================================================================
; Thumb_DrawFrame
; Draws a one-pixel frame in shade A (bit 0 the low plane, bit 1 the high plane) around a 32 x 28 thumbnail in a
; buffer of 4 x 4 tiles at HL (64 bytes a tile row): the top line (line 0 of the four top tiles), the bottom line
; (line 3 of the bottom tiles, pixel row 27), the left edge (bit 7 of every line of the left column, 28 lines) and
; the right edge (bit 0 of the right column).
; -- cross-references, generated from the code --
; Called by: Photo_SaveShot_Far, Photo_StoreImage_Far
; ================================================================================================================
; C: draws the thumbnail frame and the bottom line at pixel row 27. L3 pass: executed in BGB in 3 replay(s) of the
; organic corpus, modes 10 14 (roms/jp_rev_a/experiments/l3_names/)
Thumb_DrawFrame::
    push bc                                       ; $2A71
    push de                                       ; $2A72
    push hl                                       ; $2A73

    ; E, D = the low and high plane bytes of the shade.
    ld de, $0000                                  ; $2A74
    bit 0, a                                      ; $2A77
    jr z, jr_000_2a7d                             ; $2A79

    ld e, $ff                                     ; $2A7B

jr_000_2a7d:
    bit 1, a                                      ; $2A7D
    jr z, jr_000_2a83                             ; $2A7F

    ld d, $ff                                     ; $2A81

    ; The top line, then the bottom line (pixel row 27).
jr_000_2a83:
    push hl                                       ; $2A83
    ld bc, $000f                                  ; $2A84
    ld a, $04                                     ; $2A87

jr_000_2a89:
    ld [hl], e                                    ; $2A89
    inc hl                                        ; $2A8A
    ld [hl], d                                    ; $2A8B
    add hl, bc                                    ; $2A8C
    dec a                                         ; $2A8D
    jr nz, jr_000_2a89                            ; $2A8E

    ld bc, $0086                                  ; $2A90
    add hl, bc                                    ; $2A93
    ld bc, $000f                                  ; $2A94
    ld a, $04                                     ; $2A97

jr_000_2a99:
    ld [hl], e                                    ; $2A99
    inc hl                                        ; $2A9A
    ld [hl], d                                    ; $2A9B
    add hl, bc                                    ; $2A9C
    dec a                                         ; $2A9D
    jr nz, jr_000_2a99                            ; $2A9E

    pop hl                                        ; $2AA0

    ; The left edge: bit 7 of each line, 8 lines in tile rows 0-2 and 4 in row 3.
    push de                                       ; $2AA1
    push hl                                       ; $2AA2
    ld a, e                                       ; $2AA3
    and $80                                       ; $2AA4
    ld e, a                                       ; $2AA6
    ld a, d                                       ; $2AA7
    and $80                                       ; $2AA8
    ld d, a                                       ; $2AAA
    ld b, $04                                     ; $2AAB

jr_000_2aad:
    push bc                                       ; $2AAD
    ld c, $08                                     ; $2AAE
    dec b                                         ; $2AB0
    jr nz, jr_000_2ab5                            ; $2AB1

    ld c, $04                                     ; $2AB3

jr_000_2ab5:
    ld a, [hl]                                    ; $2AB5
    and $7f                                       ; $2AB6
    or e                                          ; $2AB8
    ld [hl+], a                                   ; $2AB9
    ld a, [hl]                                    ; $2ABA
    and $7f                                       ; $2ABB
    or d                                          ; $2ABD
    ld [hl+], a                                   ; $2ABE
    dec c                                         ; $2ABF
    jr nz, jr_000_2ab5                            ; $2AC0

    ld bc, $0030                                  ; $2AC2
    add hl, bc                                    ; $2AC5
    pop bc                                        ; $2AC6
    dec b                                         ; $2AC7
    jr nz, jr_000_2aad                            ; $2AC8

    pop hl                                        ; $2ACA
    pop de                                        ; $2ACB

    ; The right edge: bit 0 of each line of the right column (tile 3 of each row).
    ld bc, $0030                                  ; $2ACC
    add hl, bc                                    ; $2ACF
    ld a, e                                       ; $2AD0
    and $01                                       ; $2AD1
    ld e, a                                       ; $2AD3
    ld a, d                                       ; $2AD4
    and $01                                       ; $2AD5
    ld d, a                                       ; $2AD7
    ld b, $04                                     ; $2AD8

jr_000_2ada:
    push bc                                       ; $2ADA
    ld c, $08                                     ; $2ADB
    dec b                                         ; $2ADD
    jr nz, jr_000_2ae2                            ; $2ADE

    ld c, $04                                     ; $2AE0

jr_000_2ae2:
    ld a, [hl]                                    ; $2AE2
    and $fe                                       ; $2AE3
    or e                                          ; $2AE5
    ld [hl+], a                                   ; $2AE6
    ld a, [hl]                                    ; $2AE7
    and $fe                                       ; $2AE8
    or d                                          ; $2AEA
    ld [hl+], a                                   ; $2AEB
    dec c                                         ; $2AEC
    jr nz, jr_000_2ae2                            ; $2AED

    ld bc, $0030                                  ; $2AEF
    add hl, bc                                    ; $2AF2
    pop bc                                        ; $2AF3
    dec b                                         ; $2AF4
    jr nz, jr_000_2ada                            ; $2AF5

    pop hl                                        ; $2AF7
    pop de                                        ; $2AF8
    pop bc                                        ; $2AF9
    ret                                           ; $2AFA



; ================================================================================================================
; Thumb_DrawCopyBadge
; Draws the copy badge on a thumbnail: six records of a row offset, an OR mask and an XOR mask.
; -- cross-references, generated from the code --
; Called by: Photo_SaveCopy_Far, Photo_StoreImage_Far
; ================================================================================================================
; C: 6 records {row byte offset, OR mask, XOR mask}: for the two bytes at DE+offset sets bits 7-2 to (b OR $FC) XOR
; mask, which draws a white C cut out of a black 6 x 6 block on tile rows 1-6 of the tile at D:E (D = $CE from
; 02:47FE); only called when the work-buffer copy flag $CF33 is not 0 (album ...
Thumb_DrawCopyBadge::
    ld hl, Thumb_CopyBadgeTbl                     ; $2AFB
    ld b, $06                                     ; $2AFE

    ; One tile line: both plane bytes, OR then XOR with the same two masks (badge pixels set, then its drawing cut
    ; out).
jr_000_2b00:
    ld e, [hl]                                    ; $2B00
    inc hl                                        ; $2B01
    ld a, [de]                                    ; $2B02
    or [hl]                                       ; $2B03
    inc hl                                        ; $2B04
    xor [hl]                                      ; $2B05
    ld [de], a                                    ; $2B06
    inc de                                        ; $2B07
    dec hl                                        ; $2B08
    ld a, [de]                                    ; $2B09
    or [hl]                                       ; $2B0A
    inc hl                                        ; $2B0B
    xor [hl]                                      ; $2B0C
    ld [de], a                                    ; $2B0D
    inc hl                                        ; $2B0E
    dec b                                         ; $2B0F
    jr nz, jr_000_2b00                            ; $2B10

    ret                                           ; $2B12



; ================================================================================================================
; Thumb_CopyBadgeTbl
; -- cross-references, generated from the code --
; Data: 18 bytes
; Shown on: mode $0F state $0E (Delete which photo? - copy do)
; Address taken by: Thumb_DrawCopyBadge
; ================================================================================================================
; C: 6 x 3 bytes {offset, OR mask $FC, XOR mask}: 02 FC 30 / 04 FC 48 / 06 FC 40 / 08 FC 48 / 0A FC 30 / 0C FC 00 =
; the rows of the copy badge
Thumb_CopyBadgeTbl::
    db $02, $fc, $30, $04, $fc, $48, $06, $fc, $40, $08, $fc, $48, $0a, $fc, $30, $0c
    db $fc, $00


; ================================================================================================================
; Snd_Init_Tramp
; Sound (bank 0, the requests to the driver of bank $1F): Calls 1F:7FF6 (sound init) from bank 0.
; -- cross-references, generated from the code --
; Called by: Boot_ColdStart, Boot_SoftReset
; Calls: Snd_InitEntry
; Reads: hRomBankShadow
; Writes: hRomBankShadow
; ================================================================================================================
; C: calls 1F:7FF6 (sound init) from bank 0. L3 pass: executed in BGB in 204 replay(s) of the organic corpus, modes 00
; (roms/jp_rev_a/experiments/l3_names/)
Snd_Init_Tramp::
    ldh a, [hRomBankShadow]                       ; $2B25
    push af                                       ; $2B27
    ld a, $1f                                     ; $2B28
    ldh [hRomBankShadow], a                       ; $2B2A
    ld [rROMB0], a                                ; $2B2C
    call Snd_InitEntry                            ; $2B2F
    pop af                                        ; $2B32
    ldh [hRomBankShadow], a                       ; $2B33
    ld [rROMB0], a                                ; $2B35
    ret                                           ; $2B38



; ================================================================================================================
; Snd_Tick_Tramp
; Sound (bank 0, the requests to the driver of bank $1F): Calls the sound tick 1F:7FF0 from the timer-or-frame
; hook 00:0333.
; -- cross-references, generated from the code --
; Called by: Irq_VBlank
; Calls: Snd_TickEntry
; Reads: hRomBankShadow
; Writes: hRomBankShadow
; ================================================================================================================
; C: calls the sound tick 1F:7FF0 from the timer-or-frame hook 00:0333
Snd_Tick_Tramp::
    ldh a, [hRomBankShadow]                       ; $2B39
    push af                                       ; $2B3B
    ld a, $1f                                     ; $2B3C
    ldh [hRomBankShadow], a                       ; $2B3E
    ld [rROMB0], a                                ; $2B40
    call Snd_TickEntry                            ; $2B43
    pop af                                        ; $2B46
    ldh [hRomBankShadow], a                       ; $2B47
    ld [rROMB0], a                                ; $2B49
    ret                                           ; $2B4C



; ================================================================================================================
; Snd_PlayFromList
; Sound (bank 0, the requests to the driver of bank $1F): HL = list of {sound.
; -- cross-references, generated from the code --
; Called by: DjPerf_Input, HotSpot_PlayJingle, HotSpotEd_PreviewSound, Mode13_State00_Init,
;     Mode13_State01_MusicSelect, Mode13_State03_PlayPrepare, Mode20_State03_GameStart, Mode20_State07_Pause (+ 2
;     more)
; Writes: wSndMusicReq, wSndSfx1, wSndSfx3, wSndSfx4
; ================================================================================================================
; C: HL = list of {sound
Snd_PlayFromList::
    ; Entry A of the list, 2 bytes each; the second byte is the channel.
    push bc                                       ; $2B4D
    sla a                                         ; $2B4E
    ld c, a                                       ; $2B50
    ld b, $00                                     ; $2B51
    add hl, bc                                    ; $2B53
    inc hl                                        ; $2B54
    ld a, [hl-]                                   ; $2B55
    cp $01                                        ; $2B56
    jr nz, jr_000_2b60                            ; $2B58

    ; Channel 1: a sound effect on the pulse channel.
    ld a, [hl]                                    ; $2B5A
    ld [wSndSfx1], a                              ; $2B5B
    pop bc                                        ; $2B5E
    ret                                           ; $2B5F


jr_000_2b60:
    cp $02                                        ; $2B60
    jr nz, jr_000_2b6a                            ; $2B62

    ; Channel 2: a song.
    ld a, [hl]                                    ; $2B64
    ld [wSndMusicReq], a                          ; $2B65
    pop bc                                        ; $2B68
    ret                                           ; $2B69


jr_000_2b6a:
    cp $03                                        ; $2B6A
    jr nz, jr_000_2b74                            ; $2B6C

    ; Channel 3.
    ld a, [hl]                                    ; $2B6E
    ld [wSndSfx3], a                              ; $2B6F
    pop bc                                        ; $2B72
    ret                                           ; $2B73


jr_000_2b74:
    cp $04                                        ; $2B74
    jr nz, jr_000_2b7c                            ; $2B76

    ; Channel 4.
    ld a, [hl]                                    ; $2B78
    ld [wSndSfx4], a                              ; $2B79

jr_000_2b7c:
    pop bc                                        ; $2B7C
    ret                                           ; $2B7D



; ================================================================================================================
; Snd_Sfx1
; Sound (bank 0, the requests to the driver of bank $1F): A -> $DD60 (channel 1 effect).
; -- cross-references, generated from the code --
; Called by: Ball_StepObjects, Mode00_State01_Item0_Shoot, Mode00_State02_Item1_View, Mode00_State03_Item2_Arcade,
;     Mode01_State01_MenuPageA, Mode01_State04_MenuPageB, Mode01_State07_MenuPageC, Mode02_State01_Choose (+ 31
;     more)
; Writes: wSndSfx1
; ================================================================================================================
; C: A -> $DD60 (channel 1 effect)
Snd_Sfx1::
    ld [wSndSfx1], a                              ; $2B7E
    ret                                           ; $2B81



; ================================================================================================================
; Snd_Sfx3
; Sound (bank 0, the requests to the driver of bank $1F): A -> $DD70 (channel 3 effect).
; -- cross-references, generated from the code --
; Called by: Mode12_State15_SaveDialogWait, Mode12_State18_ExitDialogWait, SaveDialog_Substate1_WaitKey,
;     SaveDialog_Substate4_WaitKey
; Writes: wSndSfx3
; ================================================================================================================
; C: A -> $DD70 (channel 3 effect)
Snd_Sfx3::
    ld [wSndSfx3], a                              ; $2B82
    ret                                           ; $2B85



; ================================================================================================================
; Snd_Sfx4
; Sound (bank 0, the requests to the driver of bank $1F): A -> $DD78 (channel 4 effect).
; -- cross-references, generated from the code --
; Writes: wSndSfx4
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: A -> $DD78 (channel 4 effect)
Snd_Sfx4::
    ld [wSndSfx4], a                              ; $2B86
    ret                                           ; $2B89



; ================================================================================================================
; Snd_Music
; Sound (bank 0, the requests to the driver of bank $1F): A -> $DD68 (song / jingle request).
; -- cross-references, generated from the code --
; Writes: wSndMusicReq
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: A -> $DD68 (song / jingle request)
Snd_Music::
    ld [wSndMusicReq], a                          ; $2B8A
    ret                                           ; $2B8D



; ================================================================================================================
; Snd_KeyBlips
; Sound (bank 0, the requests to the driver of bank $1F): Plays a blip for each held key (menus of bank 06).
; -- cross-references, generated from the code --
; Called by: Mode14_State05_OptionDither, Mode14_State06_OptionShutterSound, Mode14_State07_OptionFlipEffect,
;     Mode14_State08_OptionPalette, Shoot_Options_ReadKeysA, Shoot_Options_ReadKeysB, Shoot_Options_ReadKeysC,
;     Shoot_Options_ReadKeysD
; Reads: hKeysHeld
; ================================================================================================================
; C: plays a blip for each held key (menus of bank 06)
Snd_KeyBlips::
    ; One test per key, A first; later requests replace earlier ones on the same channel.
    push af                                       ; $2B8E
    ldh a, [hKeysHeld]                            ; $2B8F
    bit PADB_A, a                                 ; $2B91
    jr z, jr_000_2b9c                             ; $2B93

    play_sfx1 SFX1_KEY_A                          ; $2B95

jr_000_2b9c:
    bit 1, a                                      ; $2B9C
    jr z, jr_000_2ba7                             ; $2B9E

    play_sfx1 SFX1_KEY_B                          ; $2BA0

jr_000_2ba7:
    bit 5, a                                      ; $2BA7
    jr z, jr_000_2bb2                             ; $2BA9

    play_sfx1 SFX1_KEY_LEFT_RIGHT                 ; $2BAB

jr_000_2bb2:
    bit 4, a                                      ; $2BB2
    jr z, jr_000_2bbd                             ; $2BB4

    play_sfx1 SFX1_KEY_LEFT_RIGHT                 ; $2BB6

jr_000_2bbd:
    bit 6, a                                      ; $2BBD
    jr z, jr_000_2bc8                             ; $2BBF

    play_sfx1 SFX1_KEY_UP_DOWN                    ; $2BC1

jr_000_2bc8:
    bit 7, a                                      ; $2BC8
    jr z, jr_000_2bd3                             ; $2BCA

    play_sfx1 SFX1_KEY_UP_DOWN                    ; $2BCC

jr_000_2bd3:
    bit 3, a                                      ; $2BD3
    jr z, jr_000_2bde                             ; $2BD5

    play_sfx1 SFX1_KEY_START                      ; $2BD7

jr_000_2bde:
    bit 2, a                                      ; $2BDE
    jr z, jr_000_2be9                             ; $2BE0

    play_sfx1 SFX1_KEY_SELECT                     ; $2BE2

jr_000_2be9:
    pop af                                        ; $2BE9
    ret                                           ; $2BEA



; ================================================================================================================
; Link_SerialIrq
; The serial interrupt of the camera-to-camera link (docs §14.3), one call per byte exchanged. Not connected,
; stage 0: the HELLO byte. The initiator (sent $29) becomes connected-to-be on the reply $12 (or $55, which sets
; `wLnkFlag55`; no code sends it); the idle responder takes $29 if it is not itself an initiator. Any other byte:
; back to responder, $12 in SB, external clock. Either way the next byte is the info byte `wLnkInfoTx`. Stage 1:
; `Link_Irq_InfoStage`; connected: `Link_Irq_Connected`.
; -- cross-references, generated from the code --
; Reads: wLnkConnected, wLnkInfoTx, wLnkInitiator, wLnkStage
; Writes: wLnkFlag55, wLnkInitiator, wLnkStage, wLnkTurn
; Listed in: Irq_Serial_HandlerTable
; ================================================================================================================
; C: serial interrupt handler of the camera link (stages: hello / info / command / data)
Link_SerialIrq::
    push af                                       ; $2BEB
    push bc                                       ; $2BEC
    push de                                       ; $2BED
    push hl                                       ; $2BEE
    ld a, [wLnkConnected]                         ; $2BEF
    and a                                         ; $2BF2
    jp nz, Link_Irq_Connected                     ; $2BF3

    ld a, [wLnkStage]                             ; $2BF6
    and a                                         ; $2BF9
    jr nz, Link_Irq_InfoStage                     ; $2BFA

    ; HELLO received: $12 (or $55) from a responder, $29 from an initiator.
    ldh a, [rSB]                                  ; $2BFC
    cp $12                                        ; $2BFE
    jr z, jr_000_2c27                             ; $2C00

    cp $55                                        ; $2C02
    jr z, jr_000_2c22                             ; $2C04

    cp $29                                        ; $2C06
    jr nz, jr_000_2c10                            ; $2C08

    ld a, [wLnkInitiator]                         ; $2C0A
    and a                                         ; $2C0D
    jr z, jr_000_2c2f                             ; $2C0E

    ; Anything else (no partner, $FF; a partner not on the link screen, $00): wait as responder.
jr_000_2c10:
    xor a                                         ; $2C10
    ld [wLnkTurn], a                              ; $2C11
    ld [wLnkInitiator], a                         ; $2C14
    ld a, $12                                     ; $2C17
    ldh [rSB], a                                  ; $2C19
    ld a, SCF_START                               ; $2C1B
    ldh [rSC], a                                  ; $2C1D
    jp Link_Irq_Exit                              ; $2C1F


jr_000_2c22:
    ld a, $01                                     ; $2C22
    ld [wLnkFlag55], a                            ; $2C24

jr_000_2c27:
    ld a, $01                                     ; $2C27
    ld [wLnkInitiator], a                         ; $2C29
    ld [wLnkTurn], a                              ; $2C2C

    ; Stage 1: the info bytes next.
jr_000_2c2f:
    ld a, $01                                     ; $2C2F
    ld [wLnkStage], a                             ; $2C31
    ld a, [wLnkInfoTx]                            ; $2C34
    ldh [rSB], a                                  ; $2C37
    jp Link_Irq_StartTimer                        ; $2C39



; ================================================================================================================
; Link_Irq_InfoStage
; The INFO byte of the peer (bit 7 wants to receive, bit 6 album full, bits 0-5 photo count): decides the roles
; (the initiator receives if its own bit 7 is set; the responder receives if the peer's bit 7 is clear) and
; refuses with `wLnkAbortReason`: 1 receiver with a full album, 2 sender whose peer is full, 3 receiver whose peer
; has no photo, 4 sender with no photo. Else connected; the data index $FFFF, a 0 byte ready, the turn passed.
; -- cross-references, generated from the code --
; Jumped to from: Link_SerialIrq
; Reads: wLnkInfoRx, wLnkInfoTx, wLnkInitiator, wLnkOwnCount, wLnkPeerCount, wLnkTurn
; Writes: wLnkAbortReason, wLnkConnected, wLnkEnded, wLnkIndex, wLnkInfoRx, wLnkPeerCount, wLnkRoleRx, wLnkTurn
; ================================================================================================================
; C: stage 0 byte after the hello: role decision from the info bytes
Link_Irq_InfoStage::
    ldh a, [rSB]                                  ; $2C3C
    ld [wLnkInfoRx], a                            ; $2C3E
    and $1f                                       ; $2C41
    ld [wLnkPeerCount], a                         ; $2C43
    ld a, $01                                     ; $2C46
    ld [wLnkRoleRx], a                            ; $2C48

    ; This unit receives: the peer must have photos, and its own album must not be full.
    ld a, [wLnkInitiator]                         ; $2C4B
    and a                                         ; $2C4E
    jr nz, jr_000_2c5e                            ; $2C4F

    ld a, [wLnkInfoRx]                            ; $2C51
    and $80                                       ; $2C54
    jr z, jr_000_2c65                             ; $2C56

    xor a                                         ; $2C58
    ld [wLnkRoleRx], a                            ; $2C59
    jr jr_000_2c84                                ; $2C5C

jr_000_2c5e:
    ld a, [wLnkOwnCount]                          ; $2C5E
    and $80                                       ; $2C61
    jr z, jr_000_2c84                             ; $2C63

jr_000_2c65:
    ld a, [wLnkPeerCount]                         ; $2C65
    and $3f                                       ; $2C68
    jr z, jr_000_2c7c                             ; $2C6A

    ld a, [wLnkInfoTx]                            ; $2C6C
    and $40                                       ; $2C6F
    and a                                         ; $2C71
    jr z, jr_000_2ca6                             ; $2C72

    ld a, $01                                     ; $2C74
    ld [wLnkAbortReason], a                       ; $2C76
    jp Link_Irq_Abort                             ; $2C79


jr_000_2c7c:
    ld a, $03                                     ; $2C7C
    ld [wLnkAbortReason], a                       ; $2C7E
    jp Link_Irq_Abort                             ; $2C81


    ; This unit sends: it must have photos, and the peer must not be full.
jr_000_2c84:
    xor a                                         ; $2C84
    ld [wLnkRoleRx], a                            ; $2C85
    ld a, [wLnkOwnCount]                          ; $2C88
    and $3f                                       ; $2C8B
    jr z, jr_000_2c9e                             ; $2C8D

    ld a, [wLnkInfoRx]                            ; $2C8F
    and $40                                       ; $2C92
    jr z, jr_000_2ca6                             ; $2C94

    ld a, $02                                     ; $2C96
    ld [wLnkAbortReason], a                       ; $2C98
    jp Link_Irq_Abort                             ; $2C9B


jr_000_2c9e:
    ld a, $04                                     ; $2C9E
    ld [wLnkAbortReason], a                       ; $2CA0
    jp Link_Irq_Abort                             ; $2CA3


    ; Connected.
jr_000_2ca6:
    ld a, $01                                     ; $2CA6
    ld [wLnkConnected], a                         ; $2CA8
    xor a                                         ; $2CAB
    ld [wLnkEnded], a                             ; $2CAC
    ldh [rSB], a                                  ; $2CAF
    ld a, $ff                                     ; $2CB1
    ld [wLnkIndex], a                             ; $2CB3
    ld [wLnkIndex + $1], a                        ; $2CB6
    ld a, SCF_START                               ; $2CB9
    ldh [rSC], a                                  ; $2CBB
    ld a, [wLnkTurn]                              ; $2CBD
    xor $01                                       ; $2CC0
    ld [wLnkTurn], a                              ; $2CC2
    jp Link_Irq_Exit                              ; $2CC5



; ================================================================================================================
; Link_Irq_Connected
; Connected, the byte after the PRELUDE (stage 1 -> 2 sends the command `wLnkCmdTx`), the COMMAND byte (stage 3:
; read the peer's, $EF or our own cancel ends the link; else the size, $10 pages of 256 bytes for a photo or 8 for
; a thumbnail page from bit 7, and the slot from bits 0-5 of the byte received), and the SYNC loop (stage 4, kept
; at 4: each side sends `wLnkReadyTx` until it has seen, or sent, a non-zero byte; $EF cancels). Stage 0: the data
; (`Link_Irq_BulkData`).
; -- cross-references, generated from the code --
; Jumped to from: Link_SerialIrq
; Reads: wLnkCancelSent, wLnkCmdRx, wLnkCmdTx, wLnkInitiator, wLnkReadySent, wLnkReadyTx, wLnkStage
; Writes: wLnkCancelSent, wLnkCmdRx, wLnkHalfDone, wLnkPages, wLnkReadySent, wLnkReadyTx, wLnkSlot, wLnkStage
; ================================================================================================================
; C: connected: bulk data / sync exchange. L3 pass: executed in BGB in the scenarios link_exchange 0E:08,
; link_exchange 0E:0B, link_exchange 0E:10, link_exchange 0E:12 (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
Link_Irq_Connected::
    ld a, [wLnkStage]                             ; $2CC8
    and a                                         ; $2CCB
    jp z, Link_Irq_BulkData                       ; $2CCC

    inc a                                         ; $2CCF
    ld [wLnkStage], a                             ; $2CD0
    cp $03                                        ; $2CD3
    jr z, jr_000_2d23                             ; $2CD5

    cp $04                                        ; $2CD7
    jr z, jr_000_2cee                             ; $2CD9

    ; Stage 2: our command byte; $EF also marks the cancel as sent.
    ld a, [wLnkCmdTx]                             ; $2CDB
    cp $ef                                        ; $2CDE
    jr nz, jr_000_2ce5                            ; $2CE0

    ld [wLnkCancelSent], a                        ; $2CE2

jr_000_2ce5:
    ldh [rSB], a                                  ; $2CE5
    xor a                                         ; $2CE7
    ld [wLnkHalfDone], a                          ; $2CE8
    jp Link_Irq_StartTimer                        ; $2CEB


    ; Stage 4: SYNC. A non-zero byte seen or sent: on to the data (stage 0), or the end if it was $EF.
jr_000_2cee:
    dec a                                         ; $2CEE
    ld [wLnkStage], a                             ; $2CEF
    ld a, [wLnkReadySent]                         ; $2CF2
    and a                                         ; $2CF5
    jr z, jr_000_2cfa                             ; $2CF6

    jr jr_000_2cff                                ; $2CF8

jr_000_2cfa:
    ldh a, [rSB]                                  ; $2CFA
    and a                                         ; $2CFC
    jr z, jr_000_2d12                             ; $2CFD

jr_000_2cff:
    cp $ef                                        ; $2CFF
    ld a, $00                                     ; $2D01
    ld [wLnkStage], a                             ; $2D03
    ld [wLnkReadySent], a                         ; $2D06
    ld [wLnkReadyTx], a                           ; $2D09
    jp z, Link_Irq_HalfDone                       ; $2D0C

    jp Link_Irq_StartTimer                        ; $2D0F


jr_000_2d12:
    ld a, [wLnkReadyTx]                           ; $2D12
    and a                                         ; $2D15
    jr z, jr_000_2d1b                             ; $2D16

    ld [wLnkReadySent], a                         ; $2D18

jr_000_2d1b:
    ld a, [wLnkReadyTx]                           ; $2D1B
    ldh [rSB], a                                  ; $2D1E
    jp Link_Irq_StartTimer                        ; $2D20


    ; Stage 3: the peer's command byte.
jr_000_2d23:
    ldh a, [rSB]                                  ; $2D23
    ld [wLnkCmdRx], a                             ; $2D25
    cp $ef                                        ; $2D28
    ld a, $00                                     ; $2D2A
    jp z, Link_Irq_Abort_ClearState               ; $2D2C

    ld a, [wLnkCancelSent]                        ; $2D2F
    and a                                         ; $2D32
    jr z, jr_000_2d3d                             ; $2D33

    ld [wLnkCmdRx], a                             ; $2D35
    ld a, $00                                     ; $2D38
    jp Link_Irq_Abort_ClearState                  ; $2D3A


    ; The size from bit 7 of the initiator's command (our own on the initiator, the byte received on the responder);
    ; the slot from bits 0-5 of the byte received.
jr_000_2d3d:
    xor a                                         ; $2D3D
    ldh [rSB], a                                  ; $2D3E
    ld a, [wLnkInitiator]                         ; $2D40
    and a                                         ; $2D43
    jr z, jr_000_2d6d                             ; $2D44

    ld a, [wLnkCmdTx]                             ; $2D46
    and $80                                       ; $2D49
    jr z, jr_000_2d5d                             ; $2D4B

    ld a, $08                                     ; $2D4D
    ld [wLnkPages], a                             ; $2D4F
    ld a, [wLnkCmdRx]                             ; $2D52
    and $3f                                       ; $2D55
    ld [wLnkSlot], a                              ; $2D57
    jp Link_Irq_StartTimer                        ; $2D5A


jr_000_2d5d:
    ld a, $10                                     ; $2D5D
    ld [wLnkPages], a                             ; $2D5F
    ld a, [wLnkCmdRx]                             ; $2D62
    and $3f                                       ; $2D65
    ld [wLnkSlot], a                              ; $2D67
    jp Link_Irq_StartTimer                        ; $2D6A


jr_000_2d6d:
    ld a, [wLnkCmdRx]                             ; $2D6D
    ld b, a                                       ; $2D70
    and $80                                       ; $2D71
    jr z, jr_000_2d7c                             ; $2D73

    ld a, $08                                     ; $2D75
    ld [wLnkPages], a                             ; $2D77
    jr jr_000_2d81                                ; $2D7A

jr_000_2d7c:
    ld a, $10                                     ; $2D7C
    ld [wLnkPages], a                             ; $2D7E

jr_000_2d81:
    ld a, b                                       ; $2D81
    and $3f                                       ; $2D82
    ld [wLnkSlot], a                              ; $2D84
    jp Link_Irq_StartTimer                        ; $2D87



; ================================================================================================================
; Link_Irq_BulkData
; The data phase, one byte each way per exchange: the received byte goes to `wLnkRxBase` + index (not for index
; $FFFF, the first exchange), the next byte of `wLnkTxBase` + index goes out. When the high byte of the index
; reaches `wLnkPages`: after a photo ($10 pages, 4,096 bytes) the link ends (`Link_Irq_Abort`, which also tears
; down); after a thumbnail page (8, 2,048 bytes) back to the PRELUDE (`Link_Irq_HalfDone`).
; -- cross-references, generated from the code --
; Jumped to from: Link_Irq_Connected
; Reads: wLnkIndex, wLnkPages, wLnkRxBase, wLnkTxBase
; Writes: wLnkIndex
; ================================================================================================================
; C: bulk transfer: stores each received byte at [DC48:DC49] + index
Link_Irq_BulkData::
    ; Where the received byte goes; index $FFFF is the first exchange, whose byte is not data.
    ld a, [wLnkRxBase]                            ; $2D8A
    ld h, a                                       ; $2D8D
    ld a, [wLnkRxBase + $1]                       ; $2D8E
    ld l, a                                       ; $2D91
    ld a, [wLnkIndex + $1]                        ; $2D92
    ld e, a                                       ; $2D95
    ld a, [wLnkIndex]                             ; $2D96
    ld d, a                                       ; $2D99
    cp $ff                                        ; $2D9A
    jr z, jr_000_2da2                             ; $2D9C

    ; Stored.
    add hl, de                                    ; $2D9E
    ldh a, [rSB]                                  ; $2D9F
    ld [hl], a                                    ; $2DA1

    ; The next byte to send, at the next index.
jr_000_2da2:
    inc de                                        ; $2DA2
    ld a, [wLnkTxBase]                            ; $2DA3
    ld h, a                                       ; $2DA6
    ld a, [wLnkTxBase + $1]                       ; $2DA7
    ld l, a                                       ; $2DAA
    add hl, de                                    ; $2DAB
    ld a, [hl]                                    ; $2DAC
    ldh [rSB], a                                  ; $2DAD

    ; Until the page count is reached, the timer starts the next exchange.
    ld a, d                                       ; $2DAF
    ld [wLnkIndex], a                             ; $2DB0
    ld a, e                                       ; $2DB3
    ld [wLnkIndex + $1], a                        ; $2DB4
    ld a, [wLnkIndex]                             ; $2DB7
    ld b, a                                       ; $2DBA
    ld a, [wLnkPages]                             ; $2DBB
    cp b                                          ; $2DBE
    jp nz, Link_Irq_StartTimer                    ; $2DBF

    ; $10 pages: a photo has been transferred, the link closes. Otherwise it was a thumbnail page.
    ld a, [wLnkPages]                             ; $2DC2
    cp $10                                        ; $2DC5
    jr z, Link_Irq_Abort                          ; $2DC7


; ================================================================================================================
; Link_Irq_HalfDone
; A thumbnail page has been exchanged: command and size cleared, index $FFFF, `wLnkHalfDone` set, stage 1 (next
; request on the same connection), external clock, the turn back to the initiator.
; -- cross-references, generated from the code --
; Jumped to from: Link_Irq_Connected
; Reads: wLnkInitiator
; Writes: wLnkCmdArmed, wLnkCmdRx, wLnkCmdTx, wLnkHalfDone, wLnkIndex, wLnkPages, wLnkStage, wLnkTurn
; ================================================================================================================
; C: end of one direction
Link_Irq_HalfDone::
    ; No command, no size, the index back before the first byte.
    xor a                                         ; $2DC9
    ld [wLnkCmdArmed], a                          ; $2DCA
    ld [wLnkPages], a                             ; $2DCD
    ld [wLnkCmdTx], a                             ; $2DD0
    ld [wLnkCmdRx], a                             ; $2DD3
    dec a                                         ; $2DD6
    ld [wLnkIndex], a                             ; $2DD7
    ld [wLnkIndex + $1], a                        ; $2DDA

    ; Ready for the next request; the initiator has the turn.
    ld a, $01                                     ; $2DDD
    ld [wLnkHalfDone], a                          ; $2DDF
    ld [wLnkStage], a                             ; $2DE2
    ld a, SCF_START                               ; $2DE5
    ldh [rSC], a                                  ; $2DE7
    ld a, [wLnkInitiator]                         ; $2DE9
    ld [wLnkTurn], a                              ; $2DEC
    jr Link_Irq_Exit                              ; $2DEF


; ================================================================================================================
; Link_Irq_Abort
; End of the link (a photo exchanged, a refusal, a cancel): falls into `Link_Irq_Abort_ClearState` with A = 0.
; -- cross-references, generated from the code --
; Jumped to from: Link_Irq_BulkData, Link_Irq_InfoStage
; Writes: wLnkCmdRx
; ================================================================================================================
; C: exchange refused or cancelled: reset
Link_Irq_Abort::
    xor a                                         ; $2DF1
    ld [wLnkCmdRx], a                             ; $2DF2


; ================================================================================================================
; Link_Irq_Abort_ClearState
; Tears the link down: the link state bytes to 0 (A), SB and SC to 0, the data index $FFFF, the serial and timer
; interrupts masked, `wLnkEnded` set.
; -- cross-references, generated from the code --
; Jumped to from: Link_Irq_Connected
; Writes: wLnkCancelSent, wLnkCmdArmed, wLnkCmdTx, wLnkConnected, wLnkEnded, wLnkFlag55, wLnkIndex, wLnkInitiator
;     (+ 6 more)
; ================================================================================================================
; C: A = 0 on both paths: clears the link state bytes DC43-DC5E and SB/SC, sets DC4C/DC4D = $FF, masks the serial and
; timer interrupts (IE and $F3), DC4E = 1, then Link_Irq_Exit (branch target; code read)
Link_Irq_Abort_ClearState::
    ; The state bytes, all to the 0 in A.
    ld [wLnkConnected], a                         ; $2DF5
    ld [wLnkTurn], a                              ; $2DF8
    ld [wLnkInitiator], a                         ; $2DFB
    ld [wLnkRxBase], a                            ; $2DFE
    ld [wLnkRxBase + $1], a                       ; $2E01
    ld [wLnkTxBase], a                            ; $2E04
    ld [wLnkTxBase + $1], a                       ; $2E07
    ld [wLnkCmdArmed], a                          ; $2E0A
    ld [wLnkCmdTx], a                             ; $2E0D
    ld [wLnkOwnCount], a                          ; $2E10
    ld [wLnkPeerCount], a                         ; $2E13
    ld [wLnkFlag55], a                            ; $2E16
    ld [wLnkCancelSent], a                        ; $2E19
    ld [wLnkStage], a                             ; $2E1C
    ldh [rSB], a                                  ; $2E1F
    ldh [rSC], a                                  ; $2E21

    ; The index back to $FFFF, timer and serial interrupts off, and the end told to the screen code.
    dec a                                         ; $2E23
    ld [wLnkIndex], a                             ; $2E24
    ld [wLnkIndex + $1], a                        ; $2E27
    ldh a, [rIE]                                  ; $2E2A
    and $f3                                       ; $2E2C
    ldh [rIE], a                                  ; $2E2E
    ld a, $01                                     ; $2E30
    ld [wLnkEnded], a                             ; $2E32
    jr Link_Irq_Exit                              ; $2E35


; ================================================================================================================
; Link_Irq_StartTimer
; After each byte: ready on the external clock (SC = $80), then pass the turn; on our turn the timer runs (TAC =
; $06, 65,536 Hz, from TIMA = $EE: 18 ticks, about 0.27 ms) and `Link_TimerIrq` starts the next byte on our clock.
; The peer's turn: wait for its clock.
; -- cross-references, generated from the code --
; Jumped to from: Link_Irq_BulkData, Link_Irq_Connected, Link_SerialIrq
; Reads: wLnkTurn
; Writes: wLnkTurn
; ================================================================================================================
; C: re-arms the timer for the next byte. L3 pass: executed in BGB in the scenarios link_exchange 0E:01, link_exchange
; 0E:08, link_exchange 0E:0B, link_exchange 0E:10 (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv)
Link_Irq_StartTimer::
    ld a, SCF_START                               ; $2E37
    ldh [rSC], a                                  ; $2E39
    ld a, [wLnkTurn]                              ; $2E3B
    xor $01                                       ; $2E3E
    ld [wLnkTurn], a                              ; $2E40
    ld a, [wLnkTurn]                              ; $2E43
    and a                                         ; $2E46
    jr z, Link_Irq_Exit                           ; $2E47

    ld a, $06                                     ; $2E49
    ldh [rTAC], a                                 ; $2E4B


; ================================================================================================================
; Link_Irq_Exit
; Restores HL, DE, BC, AF and returns from the interrupt.
; -- cross-references, generated from the code --
; Jumped to from: Link_Irq_Abort_ClearState, Link_Irq_HalfDone, Link_Irq_InfoStage, Link_Irq_StartTimer,
;     Link_SerialIrq
; ================================================================================================================
; C: pops and reti
Link_Irq_Exit::
    pop hl                                        ; $2E4D
    pop de                                        ; $2E4E
    pop bc                                        ; $2E4F
    pop af                                        ; $2E50
    reti                                          ; $2E51



; ================================================================================================================
; Link_TimerIrq
; The link's timer interrupt: timer stopped (TAC = $02), TIMA back to $EE, the next byte started with the internal
; clock (SC = $81).
; -- cross-references, generated from the code --
; Jumped to from: Vec_Timer
; ================================================================================================================
; C: timer interrupt: restarts the serial transfer as master
Link_TimerIrq::
    push af                                       ; $2E52
    ld a, $02                                     ; $2E53
    ldh [rTAC], a                                 ; $2E55
    ld a, $ee                                     ; $2E57
    ldh [rTIMA], a                                ; $2E59
    ld a, SCF_START | SCF_SOURCE                  ; $2E5B
    ldh [rSC], a                                  ; $2E5D
    pop af                                        ; $2E5F
    reti                                          ; $2E60



; ================================================================================================================
; Link_Init
; Starts the link screen's listening: SB = $12 on the external clock (the idle responder), every link variable 0,
; receive buffer $C000, send buffer `wLinkBuffer`, timer reload $EE stopped, serial and timer interrupts on.
; -- cross-references, generated from the code --
; Called by: Mode0E_State01_Handshake
; Writes: wLnkAbortReason, wLnkAlbumFull, wLnkCancelSent, wLnkCmdArmed, wLnkCmdRx, wLnkCmdTx, wLnkConnected,
;     wLnkEnded (+ 17 more)
; Takes the address of: wLinkBuffer
; ================================================================================================================
; C: reset of the link variables and enable of the serial + timer interrupts
Link_Init::
    ld a, $10                                     ; $2E61
    ld [wLnkPages], a                             ; $2E63

    ; $12 waiting in SB on the external clock: the idle answer.
    ld a, $12                                     ; $2E66
    ldh [rSB], a                                  ; $2E68
    ld a, SCF_START                               ; $2E6A
    ldh [rSC], a                                  ; $2E6C

    ; Every link variable cleared.
    xor a                                         ; $2E6E
    ld [wLnkTurn], a                              ; $2E6F
    ld [wLnkConnected], a                         ; $2E72
    ld [wLnkInitiator], a                         ; $2E75
    ld [wLnkCmdArmed], a                          ; $2E78
    ld [wLnkIndex], a                             ; $2E7B
    ld [wLnkIndex + $1], a                        ; $2E7E
    ld [wLnkEnded], a                             ; $2E81
    ld [wLnkHalfDone], a                          ; $2E84
    ld [wLnkAbortReason], a                       ; $2E87
    ld [wLnkStage], a                             ; $2E8A
    ld [wLnkRoleRx], a                            ; $2E8D
    ld [wLnkAlbumFull], a                         ; $2E90
    ld [wLnkInfoTx], a                            ; $2E93
    ld [wLnkOwnCount], a                          ; $2E96
    ld [wLnkCmdTx], a                             ; $2E99
    ld [wLnkInfoRx], a                            ; $2E9C
    ld [wLnkPeerCount], a                         ; $2E9F
    ld [wLnkCmdRx], a                             ; $2EA2
    ld [wLnkSlot], a                              ; $2EA5
    ld [wLnkReadyTx], a                           ; $2EA8
    ld [wLnkReadySent], a                         ; $2EAB
    ld [wLnkFlag55], a                            ; $2EAE
    ld [wLnkCancelSent], a                        ; $2EB1

    ; Receive at $C000, send from wLinkBuffer.
    ld a, $c0                                     ; $2EB4
    ld [wLnkRxBase], a                            ; $2EB6
    ld a, $00                                     ; $2EB9
    ld [wLnkRxBase + $1], a                       ; $2EBB
    ld hl, wLinkBuffer                            ; $2EBE
    ld a, h                                       ; $2EC1
    ld [wLnkTxBase], a                            ; $2EC2
    ld a, l                                       ; $2EC5
    ld [wLnkTxBase + $1], a                       ; $2EC6

    ; The timer: reload $EE, stopped (TAC 2); serial and timer interrupts on.
    ld a, $ee                                     ; $2EC9
    ldh [rTMA], a                                 ; $2ECB
    ldh [rTIMA], a                                ; $2ECD
    ld a, $02                                     ; $2ECF
    ldh [rTAC], a                                 ; $2ED1
    ldh a, [rIE]                                  ; $2ED3
    or $0c                                        ; $2ED5
    ldh [rIE], a                                  ; $2ED7
    ret                                           ; $2ED9



; ================================================================================================================
; Link_Stop
; Leaving the link screen: SB = 0; if no exchange is under way (stage 0), SC = 0 and the serial and timer
; interrupts off, A = 0; else returns with A = the stage.
; -- cross-references, generated from the code --
; Called by: Mode0E_LeaveToLinkMenu, Mode0E_State01_Handshake
; Reads: wLnkStage
; Writes: wLnkPages
; ================================================================================================================
; C: tear-down; disables the serial + timer interrupts when stage = 0
Link_Stop::
    xor a                                         ; $2EDA
    ldh [rSB], a                                  ; $2EDB
    ld a, [wLnkStage]                             ; $2EDD
    and a                                         ; $2EE0
    ret nz                                        ; $2EE1

    ldh [rSC], a                                  ; $2EE2
    ld [wLnkPages], a                             ; $2EE4
    ldh a, [rIE]                                  ; $2EE7
    and $f3                                       ; $2EE9
    ldh [rIE], a                                  ; $2EEB
    xor a                                         ; $2EED
    ret                                           ; $2EEE



; ================================================================================================================
; Link_SendHello29
; A pressed on the link screen (stage 0 only): the info byte = own photo count, + $40 if the album is full; then
; HELLO $29 on the internal clock, as the initiator.
; -- cross-references, generated from the code --
; Called by: Mode0E_State01_Handshake
; Reads: wLnkAlbumFull, wLnkOwnCount, wLnkStage
; Writes: wLnkInfoTx, wLnkInitiator
; ================================================================================================================
; C: sends the hello byte $29 as initiator
Link_SendHello29::
    ; Only before a connection.
    ld a, [wLnkStage]                             ; $2EEF
    and a                                         ; $2EF2
    ret nz                                        ; $2EF3

    ; The info byte: the photo count and bit 6 for a full album.
    ld a, [wLnkAlbumFull]                         ; $2EF4
    and a                                         ; $2EF7
    jr z, jr_000_2efc                             ; $2EF8

    ld a, $40                                     ; $2EFA

jr_000_2efc:
    ld c, a                                       ; $2EFC
    ld a, [wLnkOwnCount]                          ; $2EFD
    or c                                          ; $2F00
    ld [wLnkInfoTx], a                            ; $2F01
    ld a, $29                                     ; $2F04
    ldh [rSB], a                                  ; $2F06
    ld a, SCF_START | SCF_SOURCE                  ; $2F08
    ldh [rSC], a                                  ; $2F0A

    ; This side is the initiator.
    ld [wLnkInitiator], a                         ; $2F0C
    ret                                           ; $2F0F



; ================================================================================================================
; Link_QueueCommand
; Initiator, connected, on its turn, no command pending: starts a request for photo `wLnkSlot` (command $40 +
; slot; a $EF already in `wLnkCmdTx`, the cancel, is kept): the PRELUDE byte goes out at once on the internal
; clock.
; -- cross-references, generated from the code --
; Called by: LinkPick_Substate1_Browse, Mode0E_State06_ExchangeSetup
; Reads: wLnkCmdArmed, wLnkCmdTx, wLnkInitiator, wLnkSlot, wLnkTurn
; Writes: wLnkCmdArmed, wLnkCmdTx, wLnkTxBase
; Takes the address of: wLinkBuffer
; ================================================================================================================
; C: sends the command byte $40 + slot (or the $EF cancel)
Link_QueueCommand::
    ; Three conditions: initiator, no command pending, its turn.
    ld a, [wLnkInitiator]                         ; $2F10
    and a                                         ; $2F13
    ret z                                         ; $2F14

    ld a, [wLnkCmdArmed]                          ; $2F15
    and a                                         ; $2F18
    ret nz                                        ; $2F19

    ld a, [wLnkTurn]                              ; $2F1A
    and a                                         ; $2F1D
    ret z                                         ; $2F1E

    ; The data phase will send from `wLinkBuffer`. A cancel ($EF) already queued is not replaced.
    ld hl, wLinkBuffer                            ; $2F1F
    ld a, h                                       ; $2F22
    ld [wLnkTxBase], a                            ; $2F23
    ld a, l                                       ; $2F26
    ld [wLnkTxBase + $1], a                       ; $2F27
    ld a, [wLnkCmdTx]                             ; $2F2A
    cp $ef                                        ; $2F2D
    jr z, jr_000_2f3b                             ; $2F2F

    ; Request for one photo.
    ld a, [wLnkSlot]                              ; $2F31
    ld b, a                                       ; $2F34
    ld a, $40                                     ; $2F35
    or b                                          ; $2F37
    ld [wLnkCmdTx], a                             ; $2F38

    ; The prelude byte goes out; the interrupt sends the command after it.
jr_000_2f3b:
    ld a, SCF_START | SCF_SOURCE                  ; $2F3B
    ldh [rSC], a                                  ; $2F3D
    ld [wLnkCmdArmed], a                          ; $2F3F
    ret                                           ; $2F42



; ================================================================================================================
; Link_QueuePageRequest
; Initiator, no command pending: asks for thumbnail page `wLnkSlot` (command $80 + page, 2,048 bytes; receive by
; browsing, docs §14.10), the PRELUDE byte at once.
; -- cross-references, generated from the code --
; Called by: LinkPick_RequestRemotePage
; Reads: wLnkCmdArmed, wLnkInitiator, wLnkSlot
; Writes: wLnkCmdArmed, wLnkCmdTx, wLnkTxBase
; Takes the address of: wLinkBuffer
; ================================================================================================================
; C: sends the command byte $80 + slot
Link_QueuePageRequest::
    ; Two conditions: initiator, no command pending.
    ld a, [wLnkInitiator]                         ; $2F43
    and a                                         ; $2F46
    ret z                                         ; $2F47

    ld a, [wLnkCmdArmed]                          ; $2F48
    and a                                         ; $2F4B
    ret nz                                        ; $2F4C

    ; The data phase will send from `wLinkBuffer`; the command asks for a page of thumbnails.
    ld hl, wLinkBuffer                            ; $2F4D
    ld a, h                                       ; $2F50
    ld [wLnkTxBase], a                            ; $2F51
    ld a, l                                       ; $2F54
    ld [wLnkTxBase + $1], a                       ; $2F55
    ld a, [wLnkSlot]                              ; $2F58
    ld b, a                                       ; $2F5B
    ld a, $80                                     ; $2F5C
    or b                                          ; $2F5E
    ld [wLnkCmdTx], a                             ; $2F5F
    ld a, SCF_START | SCF_SOURCE                  ; $2F62
    ldh [rSC], a                                  ; $2F64
    ld [wLnkCmdArmed], a                          ; $2F66
    ret                                           ; $2F69



; ================================================================================================================
; Link_UpdateInfoByte
; ORs the own photo count and the album-full bit ($40) into `wLnkInfoTx`; returns A = `wLnkConnected` with the
; flags set.
; -- cross-references, generated from the code --
; Called by: Mode0E_State01_Handshake
; Reads: wLnkAlbumFull, wLnkConnected, wLnkInfoTx, wLnkOwnCount
; Writes: wLnkInfoTx
; ================================================================================================================
; C: ORs own photo count / album-full bits into the info byte
Link_UpdateInfoByte::
    ; Bit 6 for a full album.
    ld a, [wLnkInfoTx]                            ; $2F6A
    ld b, a                                       ; $2F6D
    ld a, [wLnkAlbumFull]                         ; $2F6E
    and a                                         ; $2F71
    jr z, jr_000_2f76                             ; $2F72

    ld a, $40                                     ; $2F74

    ; The photo count and the bit are ORed into what is already there.
jr_000_2f76:
    ld c, a                                       ; $2F76
    ld a, [wLnkOwnCount]                          ; $2F77
    or b                                          ; $2F7A
    or c                                          ; $2F7B
    ld [wLnkInfoTx], a                            ; $2F7C
    ld a, [wLnkConnected]                         ; $2F7F
    and a                                         ; $2F82
    ret                                           ; $2F83



; ================================================================================================================
; Unused_Delay_BC
; Never run (no caller in the code; kept as code, tagged unused): Dec bc until zero. Dead-code root: nothing calls
; it; assembled as code tagged unused (README 13.6). (I)
; -- cross-references, generated from the code --
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: dec bc until zero. Dead-code root: nothing calls it; assembled as code tagged unused (README 13.6).; evidence I:
; the name says it is unused / never loaded; non-use cannot be proven, so the tag stays I
Unused_Delay_BC::
    dec bc                                        ; $2F84
    ld a, b                                       ; $2F85
    or c                                          ; $2F86
    jr nz, Unused_Delay_BC                        ; $2F87

    ret                                           ; $2F89



; ================================================================================================================
; Unused_Str_MainPass
; -- cross-references, generated from the code --
; Data: 2 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: ASCII 'MAIN PASS',0 right after Delay_BC; no immediate load of its address in the trace; L3 unref: no routine of
; this build names it; evidence I: the Japanese label Unused_Str_MainPass (00:2E88) is I; non-use cannot be proven, so
; the tag stays I
Unused_Str_MainPass::
    db "MAIN PASS", $00


; ================================================================================================================
; Main_Entry
; The start of the game after the reset code: the camera's boot (`Cam_BootSelfTest_Entry`: calibration check, the
; hidden screens, the live-view registers), the key repeat, then the main loop.
; -- cross-references, generated from the code --
; Calls: Cam_BootSelfTest_Entry, Mem_CopyFromBank
; Reads: wPhotoCount
; Writes: hFarcallAArg, hKeyRepeatDelay, hKeyRepeatPeriod, wBurstPhotos, wMenuItem, wMenuSelUpper, wMenuUpCol,
;     wMode (+ 17 more)
; Takes the address of: wCategoryPosB, wCompose4Cursor, wMode1CursorA
; Address taken by: Boot_ColdStart, Boot_SoftReset
; ================================================================================================================
; C: far-jumped from the reset code; runs the self-test
Main_Entry::
    ; Key auto-repeat: first repeat after 11 frames, then every 4.
    ld a, $0b                                     ; $2F94
    ldh [hKeyRepeatDelay], a                      ; $2F96
    ld a, $04                                     ; $2F98
    ldh [hKeyRepeatPeriod], a                     ; $2F9A

    ; The camera boot, `Cam_BootSelfTest_Entry` (far call, A = 4).
    ldh [hFarcallAArg], a                         ; $2F9C
    farcall Cam_BootSelfTest_Entry                ; $2F9E

    ; First mode: the title screens (state 0), photo 0.
    ld a, MODE_TITLE_SCREENS                      ; $2FA6
    ld [wMode], a                                 ; $2FA8
    xor a                                         ; $2FAB
    ld [wState], a                                ; $2FAC
    ld [wPhotoIndex], a                           ; $2FAF

    ; Clear the menu cursors and the remembered choices of the modes ($21 bytes from `wMode1CursorA`, $17 from
    ; `wCategoryPosB`, 8 from `wCompose4Cursor`, and the single options).
    ld hl, wMode1CursorA                          ; $2FB2
    ld b, $21                                     ; $2FB5

jr_000_2fb7:
    ld [hl+], a                                   ; $2FB7
    dec b                                         ; $2FB8
    jr nz, jr_000_2fb7                            ; $2FB9

    ld hl, wCategoryPosB                          ; $2FBB
    ld b, $17                                     ; $2FBE

jr_000_2fc0:
    ld [hl+], a                                   ; $2FC0
    dec b                                         ; $2FC1
    jr nz, jr_000_2fc0                            ; $2FC2

    ld hl, wCompose4Cursor                        ; $2FC4
    ld b, $08                                     ; $2FC7

jr_000_2fc9:
    ld [hl+], a                                   ; $2FC9
    dec b                                         ; $2FCA
    jr nz, jr_000_2fc9                            ; $2FCB

    ld [wShutterSound], a                         ; $2FCD
    ld [wPickMusic], a                            ; $2FD0
    ld [wPickCharacter], a                        ; $2FD3
    ld [wStartPerformerSet], a                    ; $2FD6
    ld [wPickCharacter21], a                      ; $2FD9
    ld [wPlayerMusic], a                          ; $2FDC
    ld [wPlayOptA], a                             ; $2FDF
    ld [wStartTuneSource], a                      ; $2FE2
    ld [wStartFactorySong], a                     ; $2FE5
    ld [wPenPattern], a                           ; $2FE8
    ld [wMenuItem], a                             ; $2FEB
    ld [wMenuUpCol], a                            ; $2FEE
    ld [wMenuSelUpper], a                         ; $2FF1

    ; Defaults: play option B 1, pen speed 1, pen size 1; no burst photo picked ($FF x 4).
    ld a, $01                                     ; $2FF4
    ld [wPlayOptB], a                             ; $2FF6
    ld [wPenSpeed], a                             ; $2FF9
    ld [wPenSize], a                              ; $2FFC
    ld a, $ff                                     ; $2FFF
    ld [wBurstPhotos], a                          ; $3001
    ld [wBurstPhotos + $1], a                     ; $3004
    ld [wBurstPhotos + $2], a                     ; $3007
    ld [wBurstPhotos + $3], a                     ; $300A

    ; The category positions from ROM ($14 bytes), a print margin of 3, and the A + B + Start + Select soft reset
    ; allowed from now on.
    farcopy Mem_CopyFromBank, Stamp_CategoryPosInitTbl, wCategoryPosA, $0014 ; $300D
    ld a, $03                                     ; $301B
    ld [wPrintMarginLines], a                     ; $301D
    ld a, $01                                     ; $3020
    ld [wSoftResetEnable], a                      ; $3022

    ; No photo in the album: photo index 0.
    ld a, [wPhotoCount]                           ; $3025
    and a                                         ; $3028
    jr nz, Main_Loop                              ; $3029

    xor a                                         ; $302B
    ld [wPhotoIndex], a                           ; $302C


; ================================================================================================================
; Main_Loop
; The main loop, once a frame: runs the current mode (`Mode_Dispatch`), hides the unused sprites, clears the
; sticky keys, waits for VBlank.
; -- cross-references, generated from the code --
; Jumped to from: Main_Entry
; Calls: Joy_ClearSticky, Mode_Dispatch, Oam_HideUnused
; ================================================================================================================
; C: mode dispatcher + OAM hide + sticky keys + wait vblank
Main_Loop::
    call Mode_Dispatch                            ; $302F
    call Oam_HideUnused                           ; $3032
    call Joy_ClearSticky                          ; $3035
    rst Rst08_WaitVBlank                          ; $3038
    jr Main_Loop                                  ; $3039


; ================================================================================================================
; Mode_Dispatch
; Calls the handler of the current mode `wMode` in its bank, from `Mode_Table` (through `Call_InlineTable3`).
; -- cross-references, generated from the code --
; Called by: Main_Loop
; Calls: Call_InlineTable3
; Reads: wMode
; ================================================================================================================
; C: A = mode; 3-byte entries {lo
Mode_Dispatch::
    ld a, [wMode]                                 ; $303B
    call Call_InlineTable3                        ; $303E


; ================================================================================================================
; Mode_Table
; -- cross-references, generated from the code --
; Data: 102 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: 34 entries of {lo; L3 dispatch: each of its 34 {lo,hi,bank} entries points to the label ModeNN_* of mode NN in
; this build
Mode_Table::
    dwb Mode00_MainMenu
    dwb Mode01_ShootParlor
    dwb Mode02_ViewMenu
    dwb Mode03_SpecialMenu
    dwb Mode04_DoodleMenu
    dwb Mode05_EditMenu
    dwb Mode06_LinkMenu
    dwb Mode07_ArcadeSpaceFever
    dwb Mode08_UserScreens
    dwb Mode09_AlbumEdit
    dwb Mode0A_AlbumView
    dwb Mode0B_ShowMenu
    dwb Mode0C_HotSpotViewer
    dwb Mode0D_SlideShow
    dwb Mode0E_LinkTransfer
    dwb Mode0F_DeletePhoto
    dwb Mode10_Paint
    dwb Mode11_Stamp
    dwb Mode12_AnimationEditor
    dwb Mode13_AnimationPlayer
    dwb Mode14_ShootLiveView
    dwb Mode15_SelfTimerInterval
    dwb Mode16_ShutterbugMagic
    dwb Mode17_SplitFusion
    dwb Mode18_PanoramaPrint
    dwb Mode19_TitleScreens
    dwb Mode1A_HotSpotEditor
    dwb Mode1B_PrintMenu
    dwb Mode1C_PrintPhotoPicker
    dwb Mode1D_PrintJob
    dwb Mode1E_PrintOption
    dwb Mode1F_DjEditor
    dwb Mode20_Ball
    dwb Mode21_RunRunRun


; ================================================================================================================
; Slide_ScyDeltaTbl
; -- cross-references, generated from the code --
; Data: 16 bytes
; Shown on: mode $09 state $02 (Album viewer with the edit pages - photo arrows), mode $0A state $04 (VIEW album -
;     photo arrows), mode $0D state $02 (Slide-show hub; options and auto-play viewer - options menu), mode $12
;     state $07 (Slide-show / animation editor - tools slide in), mode $12 state $08 (Slide-show / animation
;     editor - tools menu), mode $14 state $04 (Live view and shutter - options page) (+ 2 more)
; Address taken by: Mode09_State02_PhotoArrows, Mode0A_State04_PhotoArrows, Mode0D_State02_OptionsMenu,
;     Mode12_State07_ToolsSlideIn, Mode12_State08_ToolsMenu, Mode14_State04_OptionsPage,
;     Mode1C_State04_OptionsMenu, Mode1C_State06_OptionToggle
; ================================================================================================================
; C: 16 signed deltas added to scroll Y per frame for the popup slide (03:43F6). L3 pass: read in BGB in 91 replay(s)
; of the organic corpus, modes 09 0A 12 14 1C (roms/jp_rev_a/experiments/l3_names/)
Slide_ScyDeltaTbl::
    db $ff, $fa, $f7, $fa, $ff, $03, $04, $03, $00, $ff, $fe, $ff, $00, $00, $01, $00


; ================================================================================================================
; Mode09_State03_PageLeft_Tbl30B7
; -- cross-references, generated from the code --
; Data: 48 bytes
; Shown on: mode $09 state $03 (Album viewer with the edit pages - page left), mode $09 state $04 (Album viewer
;     with the edit pages - page right), mode $09 state $05 (Album viewer with the edit pages - page up), mode $09
;     state $06 (Album viewer with the edit pages - page down), mode $0A state $05 (VIEW album - page left), mode
;     $0A state $06 (VIEW album - page right) (+ 9 more)
; Address taken by: Mode09_State03_PageLeft_SlideOut, Mode09_State04_PageRight, Mode09_State05_PageUp,
;     Mode09_State06_PageDown, Mode0A_State05_PageLeft_SlideOut, Mode0A_State06_PageRight, Mode0A_State07_PageUp,
;     Mode0A_State08_PageDown (+ 7 more)
; ================================================================================================================
; C: auto: 48 bytes, bytes; referenced by Mode09_State03_PageLeft, Mode09_State04_PageRight, Mode09_State05_PageUp. L3
; pass: read in BGB in 66 replay(s) of the organic corpus, modes 09 0A 14 (roms/jp_rev_a/experiments/l3_names/)
Mode09_State03_PageLeft_Tbl30B7::
    db $ff, $fa, $f7, $fa, $ff, $03, $04, $03, $00, $ff, $fe, $ff, $00, $00, $01, $00
    db $fe, $fe, $fe, $fe, $fe, $fe, $fe, $fe, $fe, $fe, $fe, $fe, $00, $00, $04, $04
    db $02, $02, $02, $02, $00, $00, $fd, $fd, $fd, $fd, $fe, $fe, $fe, $fe, $fe, $fe


; ================================================================================================================
; Slide_WyDeltaTbl
; -- cross-references, generated from the code --
; Data: 48 bytes
; Shown on: mode $10 state $03 (PAINT tool - draw), mode $10 state $04 (PAINT tool - menu size), mode $10 state
;     $05 (PAINT tool - menu pattern), mode $10 state $06 (PAINT tool - menu speed), mode $11 state $03 (STAMP
;     tool - palette), mode $11 state $04 (STAMP tool - place) (+ 18 more)
; Address taken by: AnimEd_WindowSlideIn, AnimEd_WindowSlideOut, CommentEditor_SlidePanelIn,
;     CommentEditor_SlidePanelOut, DjPanel_SlideIn, DjPanel_SlideOut, HotSpotEd_DialogSlideIn,
;     HotSpotEd_DialogSlideOut (+ 8 more)
; ================================================================================================================
; C: 36 deltas added to window Y per frame for the window slide (03:5F85). L3 pass: read in BGB in 25 replay(s) of the
; organic corpus, modes 10 11 12 1A (roms/jp_rev_a/experiments/l3_names/)
Slide_WyDeltaTbl::
    db $18, $16, $0b, $02, $ff, $fd, $fa, $f9, $fa, $ff, $07, $09, $06, $02, $00, $00
    db $ff, $fe, $fe, $ff, $00, $03, $03, $01, $00, $00, $00, $00, $ff, $00, $00, $01
    db $01, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00


; ================================================================================================================
; Mode1D_PrintJob
; Mode $1D, the print job (docs §17): the transfer screen (a TV with dancing figures) while the page is rendered
; band by band and sent to the printer, then the printing screen until the printer is done; returns to the mode
; that started it. Dispatches on `wState`.
; -- cross-references, generated from the code --
; Reads: wState
; Listed in: Mode_Table
; ================================================================================================================
; C: print job state machine (the data transfer screen; TV with dancing figures); also called Transferring in the
; README
Mode1D_PrintJob::
    ld a, [wState]                                ; $3117
    rst Rst18_JumpTable                           ; $311A


; ================================================================================================================
; Mode1D_StateTable
; -- cross-references, generated from the code --
; Data: 24 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: 12 words for rst $18; C: the Japanese bytes with relocated pointers only (every differing byte is in a word that
; maps through the byte map)
Mode1D_StateTable::
    dw Mode1D_State00_Init
    dw Mode1D_State01_LoadScreen
    dw Mode1D_State02_SendInit
    dw Mode1D_State03_BuildBand
    dw Mode1D_State04_SendBand
    dw Mode1D_State05_SendPrint
    dw Mode1D_State06_LoadWaitScreen
    dw Mode1D_State07_WaitPrinted
    dw Mode1D_State08_Exit
    dw Mode1D_State09_Cleanup
    dw Mode1D_State0A_ErrorScreen
    dw Mode1D_State0B_Return


; ================================================================================================================
; Mode1D_State00_Init
; Print job state 0: clears the page counters and flags (`wPrintPageNo`, `wPrintScriptOff`, last page, abort),
; marks the first page, enables the serial interrupt with the printer handler (`hSerialHandlerIndex` 0) and the
; VBlank status poll.
; -- cross-references, generated from the code --
; Writes: hSerialHandlerIndex, wPrintAbortFlag, wPrintFirstPage, wPrintLastPage, wPrintPageNo, wPrintScriptOff,
;     wPrnPollEnable
; Listed in: Mode1D_StateTable
; ================================================================================================================
; C: clears the print counters; enables the printer serial handler
Mode1D_State00_Init::
    ; Counters and flags of the job.
    xor a                                         ; $3133
    ld [wPrintLastPage], a                        ; $3134
    ld [wPrintScriptOff], a                       ; $3137
    ld [wPrintScriptOff + $1], a                  ; $313A
    ld [wPrintPageNo], a                          ; $313D
    ld [wPrintAbortFlag], a                       ; $3140
    ld a, $01                                     ; $3143
    ld [wPrintFirstPage], a                       ; $3145

    ; The serial interrupt goes to the printer engine, and the VBlank polls the status.
    ld hl, rIE                                    ; $3148
    set 3, [hl]                                   ; $314B
    ld a, $00                                     ; $314D
    ldh [hSerialHandlerIndex], a                  ; $314F
    ld a, $01                                     ; $3151
    ld [wPrnPollEnable], a                        ; $3153
    next_state                                    ; $3156
    ret                                           ; $315A



; ================================================================================================================
; Mode1D_State01_LoadScreen
; Print job state 1 (also the start of every further page): loads the transfer screen (tiles of bank $20 at $9000
; and $8800, map of bank $25), the LCD on, the TV sprites, a fade in.
; -- cross-references, generated from the code --
; Calls: Mem_CopyFromBank, Mode1D_DrawTvAnimation, Pal_FadeIn
; Writes: hLcdcShadow, hScxShadow, hScyShadow, wPaletteTarget
; Listed in: Mode1D_StateTable
; ================================================================================================================
; C: loads the transfer screen graphics (banks $20 / $25); C: the routine is executed in this build's coverage run and
; at most a quarter of its Japanese instructions are unpaired
Mode1D_State01_LoadScreen::
    ; Display, palettes and scroll.
    ld a, LCDCF_WIN9C00 | LCDCF_OBJON | LCDCF_BGON ; $315B
    ldh [hLcdcShadow], a                          ; $315D
    ld a, DMGPAL_0123_NORMAL                      ; $315F
    ld [wPaletteTarget], a                        ; $3161
    ld [wPaletteTarget + $1], a                   ; $3164
    ld [wPaletteTarget + $2], a                   ; $3167
    xor a                                         ; $316A
    ldh [hScxShadow], a                           ; $316B

    ; The transfer screen: tiles and map.
    ldh [hScyShadow], a                           ; $316D
    farcopy Mem_CopyFromBank, Gfx_27_4000_Mode1D_State01_LoadScreen, $9000, $0800 ; $316F
    farcopy Mem_CopyFromBank, Gfx_27_4800_Mode1D_State01_LoadScreen, $8800, $0400 ; $317D
    farcopy Mem_CopyFromBank, Map_25_61A0_Mode1D_State01_LoadScreen, $9800, $0240 ; $318B
    screen_on                                     ; $3199
    call Mode1D_DrawTvAnimation                   ; $31A2
    call Pal_FadeIn                               ; $31A5
    next_state                                    ; $31A8
    ret                                           ; $31AC



; ================================================================================================================
; Mode1D_State02_SendInit
; Print job state 2: sends INITIALIZE each frame until it has ended (`Prn_SendInit` returns $F0 meanwhile); no
; printer ($FF) or a device byte other than $81 goes to `Mode1D_Abort`. Then the transfer music, the band and
; progress counters at 0 and the progress step of the page (`Mode1D_LoadProgressStep`).
; -- cross-references, generated from the code --
; Calls: Mode1D_DrawTvAnimation, Mode1D_LoadProgressStep, Prn_SendInit
; Reads: wPrnDevId
; Writes: wPrintBandNo, wPrintLastBand, wPrintProgressAcc
; Listed in: Mode1D_StateTable
; ================================================================================================================
; C: sends INITIALIZE and checks the device id $81
Mode1D_State02_SendInit::
    ; $F0: still sending, try again on the next frame.
    call Mode1D_DrawTvAnimation                   ; $31AD
    call Prn_SendInit                             ; $31B0
    cp $f0                                        ; $31B3
    ret z                                         ; $31B5

    ; No printer, or an answer that is not the printer's device byte: the error screen.
    cp $ff                                        ; $31B6
    jp z, Mode1D_Abort                            ; $31B8

    ld a, [wPrnDevId]                             ; $31BB
    cp $81                                        ; $31BE
    jp nz, Mode1D_Abort                           ; $31C0

    ; The printer is there: transfer music, counters at 0.
    play_music MUSIC_TRANSFER_SEND                ; $31C3
    xor a                                         ; $31CA
    ld [wPrintBandNo], a                          ; $31CB
    ld [wPrintLastBand], a                        ; $31CE
    ld [wPrintProgressAcc], a                     ; $31D1
    ld [wPrintProgressAcc + $1], a                ; $31D4
    call Mode1D_LoadProgressStep                  ; $31D7
    next_state                                    ; $31DA
    ret                                           ; $31DE



; ================================================================================================================
; Mode1D_LoadProgressStep
; The progress-bar step of this page: `Mode1D_ProgressTbl` gives, for the layout `wPrintLayoutType`, the offset of
; its list of 16-bit steps, one per page; the step goes to `wPrintProgressStep`.
; -- cross-references, generated from the code --
; Called by: Mode1D_State02_SendInit
; Reads: wPrintLayoutType, wPrintPageNo
; Writes: wPrintProgressStep
; ================================================================================================================
; C: reads the progress step of the page from the table at 31FB
Mode1D_LoadProgressStep::
    ; The layout's own list of steps, through an offset relative to its place.
    ld a, [wPrintLayoutType]                      ; $31DF
    ld c, a                                       ; $31E2
    ld b, $00                                     ; $31E3
    ld hl, Mode1D_ProgressTbl                     ; $31E5
    add hl, bc                                    ; $31E8
    ld c, [hl]                                    ; $31E9
    add hl, bc                                    ; $31EA
    ld a, [wPrintPageNo]                          ; $31EB

    ; The 16-bit step of this page.
    sla a                                         ; $31EE
    ld c, a                                       ; $31F0
    add hl, bc                                    ; $31F1
    ld a, [hl+]                                   ; $31F2
    ld [wPrintProgressStep], a                    ; $31F3
    ld a, [hl]                                    ; $31F6
    ld [wPrintProgressStep + $1], a               ; $31F7
    ret                                           ; $31FA



; ================================================================================================================
; Mode1D_ProgressTbl
; -- cross-references, generated from the code --
; Data: 31 bytes
; Shown on: mode $1D state $02 (Print job state machine - send init)
; Address taken by: Mode1D_LoadProgressStep
; ================================================================================================================
; C: per layout offsets then per page progress words
Mode1D_ProgressTbl::
    db $05, $06, $0b, $12, $19, $5b, $00, $11, $01, $75, $00, $a3, $00, $75, $00, $75
    db $00, $75, $00, $75, $00, $66, $00, $66, $00, $66, $00, $66, $00, $5b, $00


; ================================================================================================================
; Mode1D_State03_BuildBand
; Print job state 3: copies the next 20 records (80 bytes, from bank 8) of the layout script
; (`Mode1D_LayoutScriptPtrs`, offset `wPrintScriptOff`) to `wPrintBandDesc` and renders them into the band buffer
; at $CF00 (`Mode1D_RenderBand`); the 9th band of a page is the last.
; -- cross-references, generated from the code --
; Calls: Mode1D_CopyDescriptors, Mode1D_DrawTvAnimation, Mode1D_RenderBand
; Reads: wPrintLayoutType, wPrintScriptOff
; Writes: wPrintLastBand, wPrintScriptOff
; Takes the address of: wPrintBandDesc, wPrintBandNo
; Listed in: Mode1D_StateTable
; ================================================================================================================
; C: copies the band descriptors of the layout and renders the band
Mode1D_State03_BuildBand::
    ; The script of the layout.
    call Mode1D_DrawTvAnimation                   ; $321A
    ld a, [wPrintLayoutType]                      ; $321D
    sla a                                         ; $3220
    ld c, a                                       ; $3222
    ld b, $00                                     ; $3223
    ld hl, Mode1D_LayoutScriptPtrs                ; $3225
    add hl, bc                                    ; $3228
    ld a, [hl+]                                   ; $3229

    ; Its current place: one script covers all the pages of the job.
    ld h, [hl]                                    ; $322A
    ld l, a                                       ; $322B
    ld a, [wPrintScriptOff]                       ; $322C
    ld c, a                                       ; $322F
    ld a, [wPrintScriptOff + $1]                  ; $3230
    ld b, a                                       ; $3233
    push bc                                       ; $3234
    add hl, bc                                    ; $3235

    ; One band is 20 records of 4 bytes.
    ld a, $08                                     ; $3236
    ld de, wPrintBandDesc                         ; $3238
    ld c, $14                                     ; $323B
    call Mode1D_CopyDescriptors                   ; $323D
    pop hl                                        ; $3240
    ld bc, $0050                                  ; $3241
    add hl, bc                                    ; $3244
    ld a, l                                       ; $3245

    ; The band's 40 tiles are rendered; the 9th band is the last of the page.
    ld [wPrintScriptOff], a                       ; $3246
    ld a, h                                       ; $3249
    ld [wPrintScriptOff + $1], a                  ; $324A
    call Mode1D_RenderBand                        ; $324D
    ld hl, wPrintBandNo                           ; $3250
    inc [hl]                                      ; $3253
    ld a, [hl]                                    ; $3254
    cp $09                                        ; $3255
    jr nz, jr_000_325e                            ; $3257

    ld a, $01                                     ; $3259
    ld [wPrintLastBand], a                        ; $325B

jr_000_325e:
    next_state                                    ; $325E
    ret                                           ; $3262



; ================================================================================================================
; Mode1D_RenderBand
; Renders one band, 160 x 16 pixels = 40 tiles = 640 bytes, into $CF00 from the 40 two-byte records of
; `wPrintBandDesc`. Byte 0: the tile number (its offset x 16), or with flag bit 5 a byte offset. Byte 1, flags:
; bits 0-1 the source (a 4-byte entry of `wPrintSrcTable`: address, bank); bit 7 last band; bit 6 a blank tile;
; bit 5 indirect, the tile number read from the source and looked up in `wPrintSrcTable2`; bit 4 the tile turned a
; quarter turn (`Mode1D_InterleaveTileRows`); bit 3 last page.
; -- cross-references, generated from the code --
; Called by: Mode1D_State03_BuildBand
; Calls: Mode1D_ByteToDE, Mode1D_CopyDescriptors, Mode1D_FillBlank, Mode1D_InterleaveTileRows,
;     Mode1D_ReadByteFromBank, Mode1D_ReadSrcEntry, Mode1D_SplitNibbles
; Writes: wPrintLastBand, wPrintLastPage
; Takes the address of: wPrintBandDesc, wPrintSrcTable, wPrintSrcTable2, wSlotTagOwnerCopy
; ================================================================================================================
; C: renders one band of descriptors to $CF00
Mode1D_RenderBand::
    ld hl, wPrintBandDesc                         ; $3263
    ld de, wSlotTagOwnerCopy                      ; $3266
    ld b, $28                                     ; $3269

jr_000_326b:
    push bc                                       ; $326B
    push hl                                       ; $326C
    push de                                       ; $326D

    ; Offset in the source: tile x 16, or the byte itself (indirect).
    ld a, [hl+]                                   ; $326E
    bit 5, [hl]                                   ; $326F
    call z, Mode1D_SplitNibbles                   ; $3271
    call nz, Mode1D_ByteToDE                      ; $3274
    push de                                       ; $3277
    ld a, [hl]                                    ; $3278
    ld b, a                                       ; $3279
    ld hl, wPrintSrcTable                         ; $327A
    call Mode1D_ReadSrcEntry                      ; $327D
    pop hl                                        ; $3280
    add hl, de                                    ; $3281
    pop de                                        ; $3282
    bit 7, b                                      ; $3283
    jr z, jr_000_328e                             ; $3285

    push af                                       ; $3287
    ld a, $01                                     ; $3288
    ld [wPrintLastBand], a                        ; $328A
    pop af                                        ; $328D

    ; Bit 6: a blank tile.
jr_000_328e:
    bit 6, b                                      ; $328E
    jr z, jr_000_3299                             ; $3290

    ld c, $04                                     ; $3292
    call Mode1D_FillBlank                         ; $3294
    jr jr_000_32c0                                ; $3297

    ; Bit 5: read the tile number at the offset, then its tile in the second source.
jr_000_3299:
    bit 5, b                                      ; $3299
    jr z, jr_000_32b0                             ; $329B

    push de                                       ; $329D
    call Mode1D_ReadByteFromBank                  ; $329E
    ld a, c                                       ; $32A1
    call Mode1D_SplitNibbles                      ; $32A2
    push de                                       ; $32A5
    ld a, b                                       ; $32A6
    ld hl, wPrintSrcTable2                        ; $32A7
    call Mode1D_ReadSrcEntry                      ; $32AA
    pop hl                                        ; $32AD
    add hl, de                                    ; $32AE
    pop de                                        ; $32AF

    ; Copy the 16 bytes of the tile, turned (bit 4) or as they are.
jr_000_32b0:
    bit 4, b                                      ; $32B0
    jr z, jr_000_32bb                             ; $32B2

    ld c, $04                                     ; $32B4
    call Mode1D_InterleaveTileRows                ; $32B6
    jr jr_000_32c0                                ; $32B9

jr_000_32bb:
    ld c, $04                                     ; $32BB
    call Mode1D_CopyDescriptors                   ; $32BD

jr_000_32c0:
    bit 3, b                                      ; $32C0
    jr z, jr_000_32c9                             ; $32C2

    ld a, $01                                     ; $32C4
    ld [wPrintLastPage], a                        ; $32C6

jr_000_32c9:
    pop hl                                        ; $32C9
    pop bc                                        ; $32CA
    inc hl                                        ; $32CB
    inc hl                                        ; $32CC
    dec b                                         ; $32CD
    jr nz, jr_000_326b                            ; $32CE

    ret                                           ; $32D0



; ================================================================================================================
; Mode1D_SplitNibbles
; A -> DE = A x 16 (D = high nibble, E = low nibble << 4): a tile number to its byte offset. Keeps A and the
; flags.
; -- cross-references, generated from the code --
; Called by: Mode1D_RenderBand
; ================================================================================================================
; C: A -> D (high nibble) and E (low nibble << 4); BGB watchpoint pass: ran only in mode 1D (1840 hits in 2 runs:
; 1D:03 x1840; roms/jp_rev_a/experiments/mode_state_wp/)
Mode1D_SplitNibbles::
    push af                                       ; $32D1
    swap a                                        ; $32D2
    push af                                       ; $32D4
    and $f0                                       ; $32D5
    ld e, a                                       ; $32D7
    pop af                                        ; $32D8
    and $0f                                       ; $32D9
    ld d, a                                       ; $32DB
    pop af                                        ; $32DC
    ret                                           ; $32DD



; ================================================================================================================
; Mode1D_ByteToDE
; A -> DE = A (D = 0). Keeps A and the flags.
; -- cross-references, generated from the code --
; Called by: Mode1D_RenderBand
; ================================================================================================================
; C: A -> DE; BGB watchpoint pass: ran only in mode 1D (272 hits in 1 runs: 1D:03 x272;
; roms/jp_rev_a/experiments/mode_state_wp/)
Mode1D_ByteToDE::
    push af                                       ; $32DE
    ld e, a                                       ; $32DF
    ld d, $00                                     ; $32E0
    pop af                                        ; $32E2
    ret                                           ; $32E3



; ================================================================================================================
; Mode1D_ReadSrcEntry
; Entry A AND 3 of the 4-byte table at HL: DE = its address, A = its bank.
; -- cross-references, generated from the code --
; Called by: Mode1D_RenderBand
; ================================================================================================================
; C: A and 3 selects a 4-byte entry of a source table; returns DE; BGB watchpoint pass: ran only in mode 1D (2112 hits
; in 2 runs: 1D:03 x2112; roms/jp_rev_a/experiments/mode_state_wp/)
Mode1D_ReadSrcEntry::
    and $03                                       ; $32E4
    sla a                                         ; $32E6
    sla a                                         ; $32E8
    ld e, a                                       ; $32EA
    ld d, $00                                     ; $32EB
    add hl, de                                    ; $32ED
    ld e, [hl]                                    ; $32EE
    inc hl                                        ; $32EF
    ld d, [hl]                                    ; $32F0
    inc hl                                        ; $32F1
    ld a, [hl]                                    ; $32F2
    ret                                           ; $32F3



; ================================================================================================================
; Mode1D_ReadByteFromBank
; C = the byte at HL in bank A: a ROM bank below $8000, else a RAM bank (SRAM, the photos).
; -- cross-references, generated from the code --
; Called by: Mode1D_RenderBand
; Reads: hBankTmp, hRomBankShadow
; Writes: hBankTmp, hRomBankShadow
; ================================================================================================================
; C: reads [HL] of bank A into C; BGB watchpoint pass: ran only in mode 1D (272 hits in 1 runs: 1D:03 x272;
; roms/jp_rev_a/experiments/mode_state_wp/)
Mode1D_ReadByteFromBank::
    ; Under $8000: ROM bank A, the caller's bank on the stack, carry as the marker.
    bit 7, h                                      ; $32F4
    jr nz, jr_000_3307                            ; $32F6

    ldh [hBankTmp], a                             ; $32F8
    ldh a, [hRomBankShadow]                       ; $32FA
    push af                                       ; $32FC
    ldh a, [hBankTmp]                             ; $32FD
    ldh [hRomBankShadow], a                       ; $32FF
    ld [rROMB0], a                                ; $3301
    scf                                           ; $3304
    jr jr_000_330b                                ; $3305

    ; Else SRAM bank A, no carry.
jr_000_3307:
    ld [rRAMB], a                                 ; $3307
    and a                                         ; $330A

    ; The byte; in the ROM case the bank is put back.
jr_000_330b:
    push af                                       ; $330B
    ld c, [hl]                                    ; $330C
    pop af                                        ; $330D
    ret nc                                        ; $330E

    pop af                                        ; $330F
    ldh [hRomBankShadow], a                       ; $3310
    ld [rROMB0], a                                ; $3312
    ret                                           ; $3315



; ================================================================================================================
; Mode1D_CopyDescriptors
; Copies C records of 4 bytes from HL in bank A (ROM below $8000, else SRAM bank A) to DE; bank $FF writes zeros
; instead (`Mode1D_FillBlank`). Used for the layout script and for tile data.
; -- cross-references, generated from the code --
; Called by: Mode1D_RenderBand, Mode1D_State03_BuildBand
; Reads: hBankTmp, hRomBankShadow
; Writes: hBankTmp, hRomBankShadow
; ================================================================================================================
; C: copies C records of 4 bytes from bank A to DE
Mode1D_CopyDescriptors::
    ; Bank $FF stands for a blank source.
    cp $ff                                        ; $3316
    jp z, Mode1D_FillBlank                        ; $3318

    ; Under $8000: ROM bank A, the caller's bank on the stack, carry as the marker.
    bit 7, h                                      ; $331B
    jr nz, jr_000_332e                            ; $331D

    ldh [hBankTmp], a                             ; $331F
    ldh a, [hRomBankShadow]                       ; $3321
    push af                                       ; $3323
    ldh a, [hBankTmp]                             ; $3324
    ldh [hRomBankShadow], a                       ; $3326
    ld [rROMB0], a                                ; $3328
    scf                                           ; $332B
    jr jr_000_3332                                ; $332C

    ; Else SRAM bank A, no carry.
jr_000_332e:
    ld [rRAMB], a                                 ; $332E
    and a                                         ; $3331

jr_000_3332:
    push af                                       ; $3332

    ; 4 bytes per record.
jr_000_3333:
    ld a, [hl+]                                   ; $3333
    ld [de], a                                    ; $3334
    inc de                                        ; $3335
    ld a, [hl+]                                   ; $3336
    ld [de], a                                    ; $3337
    inc de                                        ; $3338
    ld a, [hl+]                                   ; $3339
    ld [de], a                                    ; $333A
    inc de                                        ; $333B
    ld a, [hl+]                                   ; $333C
    ld [de], a                                    ; $333D
    inc de                                        ; $333E
    dec c                                         ; $333F
    jr nz, jr_000_3333                            ; $3340

    ; The ROM bank back, if it was changed.
    pop af                                        ; $3342
    ret nc                                        ; $3343

    pop af                                        ; $3344
    ldh [hRomBankShadow], a                       ; $3345
    ld [rROMB0], a                                ; $3347
    ret                                           ; $334A



; ================================================================================================================
; Mode1D_InterleaveTileRows
; Like `Mode1D_CopyDescriptors` (C / 4 tiles from bank A at HL to DE), but each 8 x 8 tile turned a quarter turn:
; bit 7-k of source row i becomes bit i of row k, in both bit planes. Only the records with flag bit 4 use it,
; which only the rotated four-photo layout `Print_Layout3_FourPhotosRotated` has.
; -- cross-references, generated from the code --
; Called by: Mode1D_RenderBand
; Reads: hBankTmp, hRomBankShadow
; Writes: hBankTmp, hRomBankShadow
; ================================================================================================================
; C: interleaves bitplanes of a row of 8x8 tiles into the band buffer; called only at 00:32B6 for descriptors whose
; flag byte has bit 4, which only Print_Layout3_FourPhotosRotated (08:65B8) has (252 descriptors): the 4-photo
; panorama print of the row pick (wOpt3ToggleB = 0); BGB (print_pano1b, printer ...
Mode1D_InterleaveTileRows::
    ; Bank A = $FF: blank tiles instead. ROM or SRAM source as in `Border_CopyFrameAddTile_Safe`.
    cp $ff                                        ; $334B
    jp z, Mode1D_FillBlank                        ; $334D

    bit 7, h                                      ; $3350
    jr nz, jr_000_3363                            ; $3352

    ldh [hBankTmp], a                             ; $3354
    ldh a, [hRomBankShadow]                       ; $3356
    push af                                       ; $3358
    ldh a, [hBankTmp]                             ; $3359
    ldh [hRomBankShadow], a                       ; $335B
    ld [rROMB0], a                                ; $335D
    scf                                           ; $3360
    jr jr_000_3367                                ; $3361

jr_000_3363:
    ld [rRAMB], a                                 ; $3363
    and a                                         ; $3366

jr_000_3367:
    push af                                       ; $3367
    srl c                                         ; $3368
    srl c                                         ; $336A

    ; Per tile (C / 4 tiles): each of the 8 source rows (two plane bytes) is shifted out bit by bit, its bit 7-k
    ; rotated into row k of the destination, low plane into the even bytes, high plane into the odd ones.
jr_000_336c:
    push bc                                       ; $336C
    ld c, $08                                     ; $336D

jr_000_336f:
    ld a, [hl+]                                   ; $336F
    ld b, [hl]                                    ; $3370
    push hl                                       ; $3371
    ld h, d                                       ; $3372
    ld l, e                                       ; $3373
    sla a                                         ; $3374
    rr [hl]                                       ; $3376
    inc hl                                        ; $3378
    sla b                                         ; $3379
    rr [hl]                                       ; $337B
    inc hl                                        ; $337D
    sla a                                         ; $337E
    rr [hl]                                       ; $3380
    inc hl                                        ; $3382
    sla b                                         ; $3383
    rr [hl]                                       ; $3385
    inc hl                                        ; $3387
    sla a                                         ; $3388
    rr [hl]                                       ; $338A
    inc hl                                        ; $338C
    sla b                                         ; $338D
    rr [hl]                                       ; $338F
    inc hl                                        ; $3391
    sla a                                         ; $3392
    rr [hl]                                       ; $3394
    inc hl                                        ; $3396
    sla b                                         ; $3397
    rr [hl]                                       ; $3399
    inc hl                                        ; $339B
    sla a                                         ; $339C
    rr [hl]                                       ; $339E
    inc hl                                        ; $33A0
    sla b                                         ; $33A1
    rr [hl]                                       ; $33A3
    inc hl                                        ; $33A5
    sla a                                         ; $33A6
    rr [hl]                                       ; $33A8
    inc hl                                        ; $33AA
    sla b                                         ; $33AB
    rr [hl]                                       ; $33AD
    inc hl                                        ; $33AF
    sla a                                         ; $33B0
    rr [hl]                                       ; $33B2
    inc hl                                        ; $33B4
    sla b                                         ; $33B5
    rr [hl]                                       ; $33B7
    inc hl                                        ; $33B9
    sla a                                         ; $33BA
    rr [hl]                                       ; $33BC
    inc hl                                        ; $33BE
    sla b                                         ; $33BF
    rr [hl]                                       ; $33C1
    inc hl                                        ; $33C3
    pop hl                                        ; $33C4
    inc hl                                        ; $33C5
    dec c                                         ; $33C6
    jr nz, jr_000_336f                            ; $33C7

    ; Next destination tile.
    pop bc                                        ; $33C9
    ld a, e                                       ; $33CA
    add $10                                       ; $33CB
    ld e, a                                       ; $33CD
    jr nc, jr_000_33d1                            ; $33CE

    inc d                                         ; $33D0

jr_000_33d1:
    dec c                                         ; $33D1
    jr nz, jr_000_336c                            ; $33D2

    pop af                                        ; $33D4
    ret nc                                        ; $33D5

    pop af                                        ; $33D6
    ldh [hRomBankShadow], a                       ; $33D7
    ld [rROMB0], a                                ; $33D9
    ret                                           ; $33DC



; ================================================================================================================
; Mode1D_FillBlank
; Writes C x 4 zero bytes at DE (a blank tile for C = 4).
; -- cross-references, generated from the code --
; Called by: Mode1D_RenderBand
; Jumped to from: Mode1D_CopyDescriptors, Mode1D_InterleaveTileRows
; ================================================================================================================
; C: fills the band buffer with zero bytes; BGB watchpoint pass: ran only in mode 1D (224 hits in 1 runs: 1D:03 x224;
; roms/jp_rev_a/experiments/mode_state_wp/)
Mode1D_FillBlank::
    xor a                                         ; $33DD

jr_000_33de:
    ld [de], a                                    ; $33DE
    inc de                                        ; $33DF
    ld [de], a                                    ; $33E0
    inc de                                        ; $33E1
    ld [de], a                                    ; $33E2
    inc de                                        ; $33E3
    ld [de], a                                    ; $33E4
    inc de                                        ; $33E5
    dec c                                         ; $33E6
    jr nz, jr_000_33de                            ; $33E7

    ret                                           ; $33E9



; ================================================================================================================
; Mode1D_LayoutScriptPtrs
; -- cross-references, generated from the code --
; Data: 10 bytes
; Shown on: mode $1D state $03 (Print job state machine - build band)
; Address taken by: Mode1D_State03_BuildBand
; ================================================================================================================
; C: one word per layout type; L3 same: the readers here (Mode1D_State03_BuildBand) are the readers of the same name
; in the Japanese listing
Mode1D_LayoutScriptPtrs::
    dw Print_Layout0_Plain
    dw Print_Layout1_Framed
    dw Print_Layout2_FourPhotos
    dw Print_Layout3_FourPhotosRotated
    dw Print_Layout4_InfoPage


; ================================================================================================================
; Mode1D_State04_SendBand
; Print job state 4, once a frame: sends the band at $CF00 as one DATA packet (`Prn_SendData`, A = 1), with the
; empty DATA packet after it on the last band of the page. While sending ($F0) B cancels and the progress bar
; moves; when it has ended: the next band (back to state 3), or after the last band the page number + 1 (the last
; page when it reaches `wPrintPages`) and PRINT. No printer: `Mode1D_Abort`.
; -- cross-references, generated from the code --
; Calls: Mode1D_AdvanceProgress, Mode1D_DrawTvAnimation, Prn_SendData
; Reads: hKeysNew, wPrintLastBand, wPrintPages
; Writes: wPrintLastPage, wPrnLastChunk
; Takes the address of: wPrintPageNo, wSlotTagOwnerCopy, wState
; Listed in: Mode1D_StateTable
; ================================================================================================================
; C: sends the DATA packet of the band
Mode1D_State04_SendBand::
    ; The band goes as one DATA packet; the empty DATA follows the last one.
    call Mode1D_DrawTvAnimation                   ; $33F4
    ld a, [wPrintLastBand]                        ; $33F7
    ld [wPrnLastChunk], a                         ; $33FA
    ld hl, wSlotTagOwnerCopy                      ; $33FD
    ld a, $01                                     ; $3400
    call Prn_SendData                             ; $3402
    cp $ff                                        ; $3405
    jp z, Mode1D_Abort                            ; $3407

    ; Still sending: B cancels, and the bar moves.
    cp $f0                                        ; $340A
    jr nz, jr_000_3419                            ; $340C

    ldh a, [hKeysNew]                             ; $340E
    bit PADB_B, a                                 ; $3410
    jp nz, Mode1D_UserCancel                      ; $3412

    call Mode1D_AdvanceProgress                   ; $3415
    ret                                           ; $3418


    ; Sent. The last band ends the page:
jr_000_3419:
    ld a, [wPrintLastBand]                        ; $3419
    and a                                         ; $341C
    jr z, jr_000_3436                             ; $341D

    ; the page number moves on, and equal to the page count it marks the last page.
    ld hl, wPrintPageNo                           ; $341F
    inc [hl]                                      ; $3422
    ld a, [wPrintPages]                           ; $3423
    and a                                         ; $3426
    jr z, jr_000_3431                             ; $3427

    cp [hl]                                       ; $3429
    jr nz, jr_000_3431                            ; $342A

    ld a, $01                                     ; $342C
    ld [wPrintLastPage], a                        ; $342E

jr_000_3431:
    next_state                                    ; $3431
    ret                                           ; $3435


    ; Not the last band: back to state 3 for the next one.
jr_000_3436:
    ld hl, wState                                 ; $3436
    dec [hl]                                      ; $3439
    ret                                           ; $343A



; ================================================================================================================
; Mode1D_State05_SendPrint
; Print job state 5: PRINT with 1 sheet, palette $E4 and the margins: feed before only on the first page, feed
; after only on the last, from $10 / $03 (1 before, 3 after) or the job's own `wPrintMarginByte` if
; `wPrintCustomMargin` is set; pages between get 0. Sent each frame until it has ended; then the print music.
; -- cross-references, generated from the code --
; Calls: Mode1D_DrawTvAnimation, Prn_SendPrint
; Reads: wPrintCustomMargin, wPrintFirstPage, wPrintLastPage, wPrintMarginByte
; Writes: wPrnMargin, wPrnPalette, wPrnSheets
; Listed in: Mode1D_StateTable
; ================================================================================================================
; C: sends the PRINT command with margin and palette
Mode1D_State05_SendPrint::
    ; Default margins: 1 before, 3 after.
    call Mode1D_DrawTvAnimation                   ; $343B
    ld a, $01                                     ; $343E
    ld [wPrnSheets], a                            ; $3440
    ld de, $1003                                  ; $3443
    ld a, [wPrintCustomMargin]                    ; $3446
    and a                                         ; $3449
    jr z, jr_000_3458                             ; $344A

    ; The job's own margins, one per nibble (each left in its place for the final OR).
    ld a, [wPrintMarginByte]                      ; $344C
    and $f0                                       ; $344F
    ld d, a                                       ; $3451
    ld a, [wPrintMarginByte]                      ; $3452
    and $0f                                       ; $3455
    ld e, a                                       ; $3457

    ; The feed before only on the first page.
jr_000_3458:
    ld bc, $0000                                  ; $3458
    ld a, [wPrintFirstPage]                       ; $345B
    and a                                         ; $345E
    jr z, jr_000_3462                             ; $345F

    ld b, d                                       ; $3461

    ; The feed after only on the last page.
jr_000_3462:
    ld a, [wPrintLastPage]                        ; $3462
    and a                                         ; $3465
    jr z, jr_000_3469                             ; $3466

    ld c, e                                       ; $3468

    ; PRINT; $FF is an error, $F0 means try again.
jr_000_3469:
    ld a, b                                       ; $3469
    or c                                          ; $346A
    ld [wPrnMargin], a                            ; $346B
    ld a, $e4                                     ; $346E
    ld [wPrnPalette], a                           ; $3470
    call Prn_SendPrint                            ; $3473
    cp $ff                                        ; $3476
    jp z, Mode1D_Abort                            ; $3478

    cp $f0                                        ; $347B
    ret z                                         ; $347D

    ; Accepted: the printing music.
    play_music MUSIC_TRANSFER_PRINT               ; $347E
    next_state                                    ; $3485
    ret                                           ; $3489



; ================================================================================================================
; Mode1D_State06_LoadWaitScreen
; Print job state 6: after 12 frames and a fade out, waits for the VBlank poll counter to read 1 (a poll has just
; started), leaving through `Mode1D_Abort` when `wPrnStatus` is $FF or has one of bits 4-7 set; then loads the
; printing screen with the LCD off (tiles of bank $1B, map of bank $26), sets the counter to 4 so the next poll
; comes 2 frames later, then the busy sprite and a fade in.
; -- cross-references, generated from the code --
; Calls: Lcd_Off, Lcd_On, Mem_CopyFromBank, Mode1D_DrawBusyIcon, Oam_ClearShadow, Pal_FadeIn, Pal_FadeOut,
;     Wait_Frames
; Reads: wPrnPollCnt, wPrnStatus
; Writes: wPrnPollCnt
; Listed in: Mode1D_StateTable
; ================================================================================================================
; C: waits for the printer then loads the printing screen
Mode1D_State06_LoadWaitScreen::
    ld bc, $000c                                  ; $348A
    call Wait_Frames                              ; $348D
    call Pal_FadeOut                              ; $3490

    ; One frame after a poll was sent; a printer error or no printer aborts.
jr_000_3493:
    rst Rst08_WaitVBlank                          ; $3493
    ld a, [wPrnStatus]                            ; $3494
    cp $ff                                        ; $3497
    jp z, Mode1D_Abort                            ; $3499

    and $f0                                       ; $349C
    jp nz, Mode1D_Abort                           ; $349E

    ld a, [wPrnPollCnt]                           ; $34A1
    cp $01                                        ; $34A4
    jr nz, jr_000_3493                            ; $34A6

    ; The printing screen; the poll counter is set so that the next poll comes soon.
    call Lcd_Off                                  ; $34A8
    farcopy Mem_CopyFromBank, Gfx_1B_7100_Mode1D_State06_LoadWaitScreen, $9000, $0800 ; $34AB
    farcopy Mem_CopyFromBank, Gfx_1B_7900_Mode1D_State06_LoadWaitScreen, $8800, $0650 ; $34B9
    farcopy Mem_CopyFromBank, Map_26_5A00_Mode1D_State06_LoadWaitScreen, $9800, $0240 ; $34C7
    call Lcd_On                                   ; $34D5
    ld a, $04                                     ; $34D8
    ld [wPrnPollCnt], a                           ; $34DA
    call Oam_ClearShadow                          ; $34DD
    call Mode1D_DrawBusyIcon                      ; $34E0
    call Pal_FadeIn                               ; $34E3
    next_state                                    ; $34E6
    ret                                           ; $34EA



; ================================================================================================================
; Mode1D_State07_WaitPrinted
; Print job state 7: reads the status the VBlank poll keeps up to date: $FF or an error bit (4-7) ->
; `Mode1D_Abort`; busy (bit 1) -> wait. Done: another page goes back to state 1 with the first-page flag off;
; after the last page the printed-photo count (`Print_CountPrintedPhoto`), the engine stopped, state 8.
; -- cross-references, generated from the code --
; Calls: Mode1D_DrawBusyIcon, Print_CountPrintedPhoto, Prn_EngineStop
; Reads: wPrintLastPage, wPrnStatus
; Writes: wPrintFirstPage
; Listed in: Mode1D_StateTable
; ================================================================================================================
; C: polls the status until the page is done
Mode1D_State07_WaitPrinted::
    ; No answer, or an error bit.
    call Mode1D_DrawBusyIcon                      ; $34EB
    ld a, [wPrnStatus]                            ; $34EE
    ld b, a                                       ; $34F1
    cp $ff                                        ; $34F2
    jr z, Mode1D_Abort                            ; $34F4

    and $f0                                       ; $34F6
    jr nz, Mode1D_Abort                           ; $34F8

    ; Bit 1: still printing.
    bit 1, b                                      ; $34FA
    ret nz                                        ; $34FC

    ld a, [wPrintLastPage]                        ; $34FD
    and a                                         ; $3500
    jr nz, jr_000_3513                            ; $3501

    ; Pages left: the job goes round again, no longer on its first page.
    screen_off                                    ; $3503
    xor a                                         ; $3509
    ld [wPrintFirstPage], a                       ; $350A
    set_state STATE_1D_LOAD_SCREEN                ; $350D
    ret                                           ; $3512


    ; Last page: the printed-photo counter, and the engine stops.
jr_000_3513:
    call Print_CountPrintedPhoto                  ; $3513
    call Prn_EngineStop                           ; $3516
    next_state                                    ; $3519
    ret                                           ; $351D



; ================================================================================================================
; Mode1D_Abort
; Printer error: the message of the result screen `wResultMsgId` from the status: bit 7 (low battery) 0, bit 6
; (other error) 3, bit 5 (paper jam) 2, else 1 (no printer, a packet error, or a device byte other than $81: both
; branches give 1); abort flag set, engine stopped, state 9 (clean-up, then the result screen). Status bits as in
; the Pan Docs "Game Boy Printer".
; -- cross-references, generated from the code --
; Jumped to from: Mode1D_State02_SendInit, Mode1D_State04_SendBand, Mode1D_State05_SendPrint,
;     Mode1D_State06_LoadWaitScreen, Mode1D_State07_WaitPrinted
; Calls: Prn_EngineStop
; Reads: wPrnDevId, wPrnStatus
; Writes: wPrintAbortFlag, wResultMsgId
; ================================================================================================================
; C: maps the printer status to the error message
Mode1D_Abort::
    ; No status at all: straight to the device byte.
    ld a, [wPrnStatus]                            ; $351E
    cp $ff                                        ; $3521
    jr z, jr_000_353d                             ; $3523

    ; Low battery, other error, paper jam, in that order of priority.
    bit 7, a                                      ; $3525
    jr z, jr_000_352d                             ; $3527

    ld a, $00                                     ; $3529
    jr jr_000_354a                                ; $352B

jr_000_352d:
    bit 6, a                                      ; $352D
    jr z, jr_000_3535                             ; $352F

    ld a, $03                                     ; $3531
    jr jr_000_354a                                ; $3533

jr_000_3535:
    bit 5, a                                      ; $3535
    jr z, jr_000_353d                             ; $3537

    ld a, $02                                     ; $3539
    jr jr_000_354a                                ; $353B

    ; Both ways give message 1: the test of the device byte has no effect.
jr_000_353d:
    ld a, [wPrnDevId]                             ; $353D
    cp $81                                        ; $3540
    jr z, jr_000_3548                             ; $3542

    ld a, $01                                     ; $3544
    jr jr_000_354a                                ; $3546

jr_000_3548:
    ld a, $01                                     ; $3548

    ; The message, the abort flag, and the engine stops.
jr_000_354a:
    ld [wResultMsgId], a                          ; $354A
    ld a, $01                                     ; $354D
    ld [wPrintAbortFlag], a                       ; $354F
    call Prn_EngineStop                           ; $3552
    set_state STATE_1D_CLEANUP                    ; $3555
    ret                                           ; $355A



; ================================================================================================================
; Mode1D_UserCancel
; B during the transfer: abort flag, engine stopped, state 8 (back to the calling mode, no message).
; -- cross-references, generated from the code --
; Jumped to from: Mode1D_State04_SendBand
; Calls: Prn_EngineStop
; Writes: wPrintAbortFlag
; ================================================================================================================
; C: B pressed
Mode1D_UserCancel::
    ld a, $01                                     ; $355B
    ld [wPrintAbortFlag], a                       ; $355D
    call Prn_EngineStop                           ; $3560
    set_state STATE_1D_EXIT                       ; $3563
    ret                                           ; $3568



; ================================================================================================================
; Mode1D_State08_Exit
; Print job state 8: screen off, serial interrupt and status poll off, then back to the caller (falls into
; `Mode1D_ReturnToCaller`).
; -- cross-references, generated from the code --
; Writes: wPrnPollEnable
; Listed in: Mode1D_StateTable
; ================================================================================================================
; C: fade out and return to the calling mode through 00:3592
Mode1D_State08_Exit::
    screen_off                                    ; $3569
    ld hl, rIE                                    ; $356F
    res 3, [hl]                                   ; $3572
    xor a                                         ; $3574
    ld [wPrnPollEnable], a                        ; $3575


; ================================================================================================================
; Mode1D_ReturnToCaller
; Sets `wAbResult` to 1 and `wMode` / `wState` from `Mode1D_ReturnTbl` entry `wPrintReturnIdx`: the mode that
; started the job.
; -- cross-references, generated from the code --
; Jumped to from: Mode1D_State0B_Return
; Reads: wPrintReturnIdx
; Writes: wAbResult, wMode, wState
; ================================================================================================================
; C: sets mode / state from the table at 3592 using DB6E
Mode1D_ReturnToCaller::
    ; The mode and state to go back to, by the index of the job's caller.
    ld a, $01                                     ; $3578
    ld [wAbResult], a                             ; $357A
    ld a, [wPrintReturnIdx]                       ; $357D
    sla a                                         ; $3580
    ld c, a                                       ; $3582
    ld b, $00                                     ; $3583
    ld hl, Mode1D_ReturnTbl                       ; $3585
    add hl, bc                                    ; $3588
    ld a, [hl+]                                   ; $3589
    ld [wMode], a                                 ; $358A
    ld a, [hl]                                    ; $358D
    ld [wState], a                                ; $358E
    ret                                           ; $3591



; ================================================================================================================
; Mode1D_ReturnTbl
; -- cross-references, generated from the code --
; Data: 10 bytes
; Shown on: mode $1D state $0B (Print job state machine - return)
; Address taken by: Mode1D_ReturnToCaller
; ================================================================================================================
; C: 5 x {mode
Mode1D_ReturnTbl::
    db MODE_PRINT_PHOTO_PICKER, STATE_1C_PRINT_JOB, MODE_PRINT_PHOTO_PICKER, STATE_1C_PRINT_JOB, MODE_PANORAMA_PRINT, STATE_18_INIT, MODE_PANORAMA_PRINT, STATE_18_INIT, MODE_PRINT_OPTION, STATE_1E_PRINT_JOB


; ================================================================================================================
; Mode1D_State09_Cleanup
; Print job state 9, after an error: screen off, serial interrupt and status poll off, substate 0 for the result
; screen.
; -- cross-references, generated from the code --
; Writes: wPrnPollEnable, wSubstate
; Listed in: Mode1D_StateTable
; ================================================================================================================
; C: printer error clean-up
Mode1D_State09_Cleanup::
    screen_off                                    ; $359C
    ld hl, rIE                                    ; $35A2
    res 3, [hl]                                   ; $35A5
    xor a                                         ; $35A7
    ld [wPrnPollEnable], a                        ; $35A8
    xor a                                         ; $35AB
    ld [wSubstate], a                             ; $35AC
    next_state                                    ; $35AF
    ret                                           ; $35B3



; ================================================================================================================
; Mode1D_State0A_ErrorScreen
; Print job state $0A: the shared result screen (`ResultScreen_Far`, bank 9) with the message of `wResultMsgId`.
; -- cross-references, generated from the code --
; Calls: ResultScreen_Far
; Writes: hFarcallAArg
; Listed in: Mode1D_StateTable
; ================================================================================================================
; C: far call 09:72FB (shared result / error screen)
Mode1D_State0A_ErrorScreen::
    ldh [hFarcallAArg], a                         ; $35B4
    farcall ResultScreen_Far                      ; $35B6
    ret                                           ; $35BE



; ================================================================================================================
; Mode1D_State0B_Return
; Print job state $0B: back to the caller.
; -- cross-references, generated from the code --
; Listed in: Mode1D_StateTable
; ================================================================================================================
; C: jp 3578
Mode1D_State0B_Return::
    jp Mode1D_ReturnToCaller                      ; $35BF



; ================================================================================================================
; Mode1D_DrawBusyIcon
; The printing screen's sprite: list $AA or $AB of `OamPtrTbl_B02_52BD` at Y $64, X $26, alternating every 8
; frames.
; -- cross-references, generated from the code --
; Called by: Mode1D_State06_LoadWaitScreen, Mode1D_State07_WaitPrinted
; Calls: Oam_AddMeta_B02_52BD
; Reads: hFrameCounter
; ================================================================================================================
; C: blinking sprite while printing; BGB watchpoint pass: ran only in mode 1D (246 hits in 2 runs: 1D:06 x3 1D:07
; x243; roms/jp_rev_a/experiments/mode_state_wp/)
Mode1D_DrawBusyIcon::
    ldh a, [hFrameCounter]                        ; $35C2
    srl a                                         ; $35C4
    srl a                                         ; $35C6
    srl a                                         ; $35C8
    and $01                                       ; $35CA
    add $aa                                       ; $35CC
    ld bc, $2664                                  ; $35CE
    call Oam_AddMeta_B02_52BD                     ; $35D1
    ret                                           ; $35D4



; ================================================================================================================
; Mode1D_DrawTvAnimation
; The transfer screen's figures: 15 sprite lists at the positions of `Mode1D_TvAnimTbl` (Y, X); each shows list
; $F7 or $F8 of `OamPtrTbl_B01_4000`, switching every 16 frames, the 9th piece 4 frames out of step with the
; others.
; -- cross-references, generated from the code --
; Called by: Mode1D_State01_LoadScreen, Mode1D_State02_SendInit, Mode1D_State03_BuildBand,
;     Mode1D_State04_SendBand, Mode1D_State05_SendPrint
; Calls: Oam_AddMeta_B01_4000
; Reads: hFrameCounter, hScratchA
; Writes: hScratchA
; ================================================================================================================
; C: 15 sprite pieces of the TV animation; BGB watchpoint pass: ran only in mode 1D (2284 hits in 11 runs: 1D:01 x30
; 1D:02 x60 1D:03 x46 1D:04 x2136 1D:05 x12; roms/jp_rev_a/experiments/mode_state_wp/)
Mode1D_DrawTvAnimation::
    ; Two pictures, $F7 and $F8, swapped every 16 frames: E for the odd piece (4 frames late), A for the others.
    ld hl, Mode1D_TvAnimTbl                       ; $35D5
    ldh a, [hFrameCounter]                        ; $35D8
    sub $04                                       ; $35DA
    swap a                                        ; $35DC
    and $01                                       ; $35DE
    add $f7                                       ; $35E0
    ld e, a                                       ; $35E2
    ldh a, [hFrameCounter]                        ; $35E3
    swap a                                        ; $35E5
    and $01                                       ; $35E7
    add $f7                                       ; $35E9
    ld d, $0f                                     ; $35EB

    ; The position of the next piece; the piece at count 7 takes the late picture.
jr_000_35ed:
    push af                                       ; $35ED
    ld c, [hl]                                    ; $35EE
    inc hl                                        ; $35EF
    ld b, [hl]                                    ; $35F0
    inc hl                                        ; $35F1
    ldh [hScratchA], a                            ; $35F2
    ld a, d                                       ; $35F4
    cp $07                                        ; $35F5
    jr nz, jr_000_35fc                            ; $35F7

    ld a, e                                       ; $35F9
    jr jr_000_35fe                                ; $35FA

jr_000_35fc:
    ldh a, [hScratchA]                            ; $35FC

    ; Drawn, 15 times.
jr_000_35fe:
    call Oam_AddMeta_B01_4000                     ; $35FE
    pop af                                        ; $3601
    dec d                                         ; $3602
    jr nz, jr_000_35ed                            ; $3603

    ret                                           ; $3605



; ================================================================================================================
; Mode1D_TvAnimTbl
; -- cross-references, generated from the code --
; Data: 30 bytes
; Shown on: mode $1D state $01 (Print job state machine - load screen), mode $1D state $02 (Print job state
;     machine - send init), mode $1D state $03 (Print job state machine - build band), mode $1D state $04 (Print
;     job state machine - send band), mode $1D state $05 (Print job state machine - send print)
; Address taken by: Mode1D_DrawTvAnimation
; ================================================================================================================
; C: 15 x {x; BGB watchpoint pass: ran only in mode 1D (33360 hits in 4 runs: 1D:01 x150 1D:02 x300 1D:03 x690 1D:04
; x32040 1D:05 x180; roms/jp_rev_a/experiments/mode_state_wp/)
Mode1D_TvAnimTbl::
    db $22, $25, $22, $35, $22, $45, $22, $55, $22, $65, $32, $25, $32, $35, $32, $45
    db $32, $55, $32, $65, $42, $25, $42, $35, $42, $45, $42, $55, $42, $65


; ================================================================================================================
; Mode1D_AdvanceProgress
; While a band's payload is being sent (header sent, payload not yet), adds the page's step to
; `wPrintProgressAcc`; cell min(high byte / 8, 15) of the bar is queued for VRAM (`Print_ProgressPackets`, 5-byte
; streams, through `Vq_Push`).
; -- cross-references, generated from the code --
; Called by: Mode1D_State04_SendBand
; Calls: Vq_Push
; Reads: wPrnDataDone, wPrnHdrDone
; Takes the address of: wPrintProgressAcc, wPrintProgressStep
; ================================================================================================================
; C: adds the page progress step and queues the progress-bar tile row (VRAM queue)
Mode1D_AdvanceProgress::
    ; Only while a payload is on the wire.
    ld a, [wPrnHdrDone]                           ; $3624
    and a                                         ; $3627
    ret z                                         ; $3628

    ld a, [wPrnDataDone]                          ; $3629
    and a                                         ; $362C
    ret nz                                        ; $362D

    ; The accumulator moves by the page's 16-bit step.
    ld hl, wPrintProgressAcc                      ; $362E
    ld de, wPrintProgressStep                     ; $3631
    ld a, [de]                                    ; $3634
    add [hl]                                      ; $3635
    ld [hl+], a                                   ; $3636
    inc de                                        ; $3637
    ld a, [de]                                    ; $3638
    adc [hl]                                      ; $3639

    ; Cell = high byte / 8, 15 at most.
    ld [hl], a                                    ; $363A
    srl a                                         ; $363B
    srl a                                         ; $363D
    srl a                                         ; $363F
    cp $0f                                        ; $3641
    jr c, jr_000_3647                             ; $3643

    ld a, $0f                                     ; $3645

    ; 5 bytes per VRAM packet: the packet of this cell is queued.
jr_000_3647:
    ld c, a                                       ; $3647
    sla a                                         ; $3648
    sla a                                         ; $364A
    add c                                         ; $364C
    ld c, a                                       ; $364D
    ld b, $00                                     ; $364E
    ld hl, Print_ProgressPackets                  ; $3650
    add hl, bc                                    ; $3653
    ld b, h                                       ; $3654
    ld c, l                                       ; $3655
    ld a, BANK(Print_ProgressPackets)             ; $3656
    call Vq_Push                                  ; $3658
    ret                                           ; $365B



; ================================================================================================================
; Print_CountPrintedPhoto
; After a print: adds 1 to the printed-photos counter of the owner statistics (BCD, saturating), through the far
; counter helpers (docs §3).
; -- cross-references, generated from the code --
; Called by: Mode1D_State07_WaitPrinted
; Calls: Bcd_AddSaturate, Counters_Load_Far, Counters_Store_Far
; Writes: hFarcallAArg
; Takes the address of: wCntPrinted
; ================================================================================================================
; C: far calls 02:508E then adds 1 to the printed-photos counter (BCD saturating) and far calls 02:4BB2
Print_CountPrintedPhoto::
    ldh [hFarcallAArg], a                         ; $365C
    farcall Counters_Load_Far                     ; $365E
    ld a, $01                                     ; $3666
    ld hl, wCntPrinted                            ; $3668
    ld b, $02                                     ; $366B
    call Bcd_AddSaturate                          ; $366D
    ldh [hFarcallAArg], a                         ; $3670
    farcall Counters_Store_Far                    ; $3672
    ret                                           ; $367A



; ================================================================================================================
; Bank00_ZeroFill
; -- cross-references, generated from the code --
; Data: 117 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: 117 zero bytes; nothing in the code points to it (no instruction operand with its address after a load of its
; bank, no table word, no copy whose range covers it); read only by forced runs
Bank00_ZeroFill::
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00
    db $00


; ================================================================================================================
; Img_NibbleMapTbl
; -- cross-references, generated from the code --
; Data: 16 bytes
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: 16 entries: (popcount of bits 3-2) << 4 | popcount of bits 1-0 of the nibble; the old 1 + 15 byte split was a
; typing artefact
Img_NibbleMapTbl::
    db $00, $01, $01, $02, $10, $11, $11, $12, $10, $11, $11, $12, $20, $21, $21, $22


; ================================================================================================================
; Img_PairLookupTbl
; -- cross-references, generated from the code --
; Data: binary (256 bytes, INCBIN)
; Shown on: mode $14 state $03 (Live view and shutter - shot), mode $17 state $09 (COMPOSE - split result), mode
;     $17 state $0F (COMPOSE - fusion result)
; Address taken by: Img_PairLookup
; ================================================================================================================
; C: 256 entries; index = pixel pair byte | the false labels at 3780 (ld bc,$3780 of AlbumPage_DrawDown = a sprite
; position) were removed: this table is the whole 3700-37FF
Img_PairLookupTbl::
    ASSERT LOW(Img_PairLookupTbl) == 0 ; read as a page: HIGH(Img_PairLookupTbl) with the index in the low byte
    INCBIN "data/bank_00/Img_PairLookupTbl.bin" ; $3700, 256 bytes

; ================================================================================================================
; Blit_ShiftTbl
; -- cross-references, generated from the code --
; Data: binary (2048 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: 8 pages of 256 bytes: page k = source byte shifted for an x offset of k pixels (page 0 = identity) | 2,048 bytes
; = 8 pages of 256 (3800-3FFF); the labels that used to cut it at 3818, 3878, 3910, 3D81, 3E54 and 3F78 were sprite
; positions (`ld bc,$3818` etc. before Oam_AddMeta calls of ...
Blit_ShiftTbl::
    ASSERT LOW(Blit_ShiftTbl) == 0 ; read as a page: HIGH(Blit_ShiftTbl) with the index in the low byte
    INCBIN "data/bank_00/Blit_ShiftTbl.bin" ; $3800, 2048 bytes
