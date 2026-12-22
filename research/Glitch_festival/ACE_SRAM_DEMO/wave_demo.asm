; "Who are you running from?": a small demo run from the camera's own save.
;
; build_wave_demo.py assembles this file and places its two blocks in SRAM bank 3 of a save:
;   $A000-$AEFF, the image area of photo slot 5: 15 tables of 256 bytes;
;   $B000-$BEFF, the image area of photo slot 6: the program, two tables, the font, the scroll text.
; Entry: hot-spot effect $DD -> jp hl to $AF09 (tag of slot 5) -> jp $B000, with SRAM bank 3 mapped.
; The same bytes run on the Japanese Rev A, international and Gold ROMs. The pictures and messages sit at the same
; addresses in the three; only the sound tick moves, and the header's destination byte tells which one to call.
;
; The interrupts stay off. The program polls STAT and writes SCX, SCY, LCDC and BGP in the H-Blank of each line:
; everything on the screen (waves, spinning picture, bars, tall letters) is one still background map read in another
; order. Only the picture tiles (at each change of face) and one letter every 8 frames are written to VRAM.
;
; A = next face, B = next effect, START = back to the camera (restart).

DEF rROMB0 EQU $2000
DEF rP1    EQU $FF00
DEF rLCDC  EQU $FF40
DEF rSTAT  EQU $FF41
DEF rSCY   EQU $FF42
DEF rSCX   EQU $FF43
DEF rLY    EQU $FF44
DEF rBGP   EQU $FF47

DEF SND_TICK_JP     EQU $2A37          ; Snd_Tick_Tramp, Japanese Rev A
DEF SND_TICK_WEST   EQU $2B39          ; Snd_Tick_Tramp, international and Gold
DEF SND_MUSIC_REQ   EQU $DD68          ; wSndMusicReq
DEF MUSIC_STAFF_ROLL EQU $02           ; MUSIC_CREDITS_PAGE_B, the song of the scrolling staff roll ("Livin' in your town"); it loops
DEF AMP_MAX         EQU 11             ; sine tables 0 to 11
DEF SPLIT_ROW       EQU $54            ; from this picture row on, tiles 0-127 are those of $8000 (as on the ROM's own screen)
DEF PICTURE_LINES   EQU 128            ; message and picture; the scroll text has the 16 lines below
DEF BLACK_ROW       EQU 136            ; a row of the map that is all black
DEF TEXT_ROW        EQU 160            ; map row 20 holds the scroll text
DEF LCDC_TOP        EQU $81            ; LCD on, BG on, tiles from $8800
DEF LCDC_BOTTOM     EQU $91            ; the same, tiles from $8000
DEF FONT_TILE       EQU $B8            ; tile of the first letter ($8B80)
DEF PAL_NORMAL      EQU %11100100

; Kinds of script lines
DEF K_WAVE EQU 0
DEF K_SPIN EQU 1
DEF K_LOAD EQU 2

; HRAM the sound engine does not use (the game's own variables, set again by the restart)
RSSET $FFA0
DEF hStepX   RB 1                      ; phase added per line, SCX wave
DEF hStepY   RB 1                      ; the same, SCY wave
DEF hPageX   RB 1                      ; high byte of the SCX sine table
DEF hPageY   RB 1
DEF hPalPage RB 1                      ; high byte of the palette table
DEF hPalPos  RB 1
DEF hOutX    RB 1
DEF hOutY    RB 1
DEF hOutLcdc RB 1
DEF hStepLo  RB 1                      ; picture rows per screen line, 8.8 fixed point (spin)
DEF hStepHi  RB 1
DEF hScroll  RB 1

; WRAM the game does not use ($D4A0-$D4FF)
RSSET $D4A0
DEF wTop     RB 1                      ; first line of the spinning picture. Followed by:
DEF wHeight  RB 1                      ; its height
DEF wAccLo   RB 1                      ; picture row of line 0, 8.8
DEF wAccHi   RB 1
DEF wPhaseX  RB 1
DEF wPhaseY  RB 1
DEF wAmp     RB 1
DEF wAngle   RB 1
DEF wPart    RB 1                      ; line of the script
DEF wKind    RB 1
DEF wMaxX    RB 1
DEF wMaxY    RB 1
DEF wPalStep RB 1
DEF wTimer   RB 1                      ; frames left / 2
DEF wFrame   RB 1
DEF wPicture RB 1
DEF wKeys    RB 1
DEF wTick    RB 2                      ; address of the sound tick
DEF wText    RB 2                      ; next letter
DEF wJobs    RB 1                      ; copy jobs left
DEF wBank    RB 1
DEF wSrc     RB 2
DEF wDst     RB 2
DEF wCount   RB 1                      ; tiles left in the job
DEF wLateLy  RB 1                      ; last LY of the frame work, worst case (measurement: must stay in 144-153)

SECTION "image", ROM0[$0000]

; ================================================================================================================
; Slot 5: tables
; ================================================================================================================
LOAD "tables", SRAM[$A000]
Waves:                                 ; sine, one page per height: 0, 1, 2, 3, 4, 5, 6, 8, 10, 12, 14, 17 pixels
FOR n, AMP_MAX + 1
    DEF height = n + (n * n) / 20
    FOR i, 256
        db ROUND(MUL(height << 16, SIN(i << 8))) >> 16
    ENDR
ENDR

PalFlat:
    ds 256, PAL_NORMAL

PalBars:                               ; the palette of each line: a dark bar and a bright bar, 256 lines apart
    ds 24, PAL_NORMAL
    ds 3, $F9
    ds 3, $FE
    ds 6, $FF
    ds 3, $FE
    ds 3, $F9
    ds 80, PAL_NORMAL
    ds 3, $90
    ds 3, $40
    ds 6, $00
    ds 3, $40
    ds 3, $90
    ds 256 - (@ - PalBars), PAL_NORMAL

Sin64:                                 ; height of the spinning picture, -64 to 64
    FOR i, 256
        db ROUND(MUL(64.0, SIN(i << 8))) >> 16
    ENDR
ENDL
    ds $1000 - @, $00

; ================================================================================================================
; Slot 6: the program
; ================================================================================================================
LOAD "program", SRAM[$B000]
Start:
    di
    ld a, $ff
    ld [wKeys], a                      ; the A press that launched the demo is not a new key
    xor a
    ld [wPhaseX], a
    ld [wPhaseY], a
    ld [wFrame], a
    ld [wPicture], a
    ld [wPart], a
    ld [wLateLy], a
    ldh [hPalPos], a
    ldh [hScroll], a
    ld hl, ScrollText
    ld a, l
    ld [wText], a
    ld a, h
    ld [wText + 1], a

    ; Header byte $014A: 0 = Japan
    ld hl, SND_TICK_JP
    ld a, [$014a]
    and a
    jr z, .tick
    ld hl, SND_TICK_WEST
.tick
    ld a, l
    ld [wTick], a
    ld a, h
    ld [wTick + 1], a

    call BuildScreen
    ld a, MUSIC_STAFF_ROLL
    ld [SND_MUSIC_REQ], a
    call StartPart

; ================================================================================================================
; One frame: 128 picture lines, then the sound, the keys and the animation during the 16 text lines and the V-Blank
; ================================================================================================================
Frame:
    ldh a, [rLY]
    cp 144
    jr nc, Frame
    ld a, [wKind]
    and a
    jp z, WaveLines
    dec a
    jp z, SpinLines
    jp LoadLines

CallHL:
    jp hl

; Waits for the start of an H-Blank. The callers' work per line is longer than an H-Blank and shorter than a line
MACRO wait_hblank
.hblank\@
    ldh a, [rSTAT]
    and 3
    jr nz, .hblank\@
ENDM

; ---- waves: SCX and SCY follow two sines -----------------------------------------------------------------------
WaveLines:
    ld a, [wPhaseX]
    ld b, a
    ld a, [wPhaseY]
    ld c, a
    ld d, 1                            ; the line being prepared
.line
    ldh a, [hStepX]
    add b
    ld b, a
    ld l, a
    ldh a, [hPageX]
    ld h, a
    ld e, [hl]                         ; SCX

    ldh a, [hStepY]
    add c
    ld c, a
    ld l, a
    ldh a, [hPageY]
    ld h, a
    ld a, [hl]
    ldh [hOutY], a                     ; SCY

    add d                              ; the picture row this line shows
    cp SPLIT_ROW
    ld a, LCDC_TOP
    jr c, .upper
    ld a, LCDC_BOTTOM
.upper
    ldh [hOutLcdc], a

    ldh a, [hPalPos]
    add d
    ld l, a
    ldh a, [hPalPage]
    ld h, a
    ld h, [hl]                         ; BGP
    ldh a, [hOutLcdc]
    ld l, a

    wait_hblank
    ld a, e
    ldh [rSCX], a
    ldh a, [hOutY]
    ldh [rSCY], a
    ld a, l
    ldh [rLCDC], a
    ld a, h
    ldh [rBGP], a

    inc d
    bit 7, d
    jr z, .line
    jp TextLines

; ---- spin: the picture squeezed to wHeight lines around line 64, upside down for half of the turn ----------------
SpinLines:
    ld a, [wPhaseX]
    ld b, a
    ld c, 1                            ; the line being prepared
    ld a, [wAccLo]
    ld e, a
    ld a, [wAccHi]
    ld d, a                            ; DE = picture row, 8.8
.line
    ldh a, [hStepX]
    add b
    ld b, a
    ld l, a
    ldh a, [hPageX]
    ld h, a
    ld a, [hl]
    ldh [hOutX], a

    ldh a, [hStepLo]
    add e
    ld e, a
    ldh a, [hStepHi]
    adc d
    ld d, a

    ld hl, wTop
    ld a, c
    sub [hl]
    inc l
    cp [hl]
    ld a, d
    jr c, .inside
    ld a, BLACK_ROW
.inside
    cp SPLIT_ROW
    ld h, LCDC_TOP
    jr c, .upper
    ld h, LCDC_BOTTOM
.upper
    sub c
    ldh [hOutY], a
    ld a, h
    ldh [hOutLcdc], a

    ldh a, [hPalPos]
    add c
    ld l, a
    ldh a, [hPalPage]
    ld h, a
    ld h, [hl]

    wait_hblank
    ldh a, [hOutX]
    ldh [rSCX], a
    ldh a, [hOutY]
    ldh [rSCY], a
    ldh a, [hOutLcdc]
    ldh [rLCDC], a
    ld a, h
    ldh [rBGP], a

    inc c
    bit 7, c
    jr z, .line
    jp TextLines

; ---- change of face: the 128 lines are black, the CPU copies the tiles of the next picture -----------------------
LoadLines:
    ld a, $ff
    ldh [rBGP], a
    ld a, [wJobs]
    and a
    jr z, .wait
    ld a, [wBank]
    ld [rROMB0], a                     ; the sound tick maps the game's bank again
    ld hl, wSrc
    ld a, [hl+]
    ld e, a
    ld a, [hl+]
    ld d, a
    ld a, [hl+]
    ld h, [hl]
    ld l, a
.tile
    ld c, 16
.byte
    ldh a, [rSTAT]
    and 2
    jr nz, .byte                       ; H-Blank here: the write lands in mode 0 or 2 at the latest
    ld a, [de]
    ld [hl+], a
    inc de
    dec c
    jr nz, .byte
    push hl
    ld hl, wCount
    dec [hl]
    pop hl
    jr z, .jobDone
    ldh a, [rLY]
    cp 122
    jr c, .tile
    ld a, e
    ld [wSrc], a
    ld a, d
    ld [wSrc + 1], a
    ld a, l
    ld [wDst], a
    ld a, h
    ld [wDst + 1], a
    jr .wait
.jobDone
    ld a, e                            ; the next job reads on from here, unless it is the message
    ld [wSrc], a
    ld a, d
    ld [wSrc + 1], a
    ld hl, wJobs
    dec [hl]
    call NextJob
.wait
    ; falls into the text lines, which wait for line 127

; ---- scroll text: 16 lines with one setting, so the CPU is free for the rest of the frame --------------------------
TextLines:
    ldh a, [rLY]
    cp PICTURE_LINES - 1
    jr nz, TextLines                   ; the H-Blank of line 126 may not be over
    wait_hblank
    ldh a, [hScroll]
    ldh [rSCX], a
    ld a, TEXT_ROW - PICTURE_LINES
    ldh [rSCY], a
    ld a, PAL_NORMAL
    ldh [rBGP], a
    ld a, LCDC_TOP
    ldh [rLCDC], a

    ld hl, wTick
    ld a, [hl+]
    ld h, [hl]
    ld l, a
    call CallHL                        ; Snd_Tick_Tramp: up to 16 lines
    call ReadKeys
    call Animate
.vblank
    ldh a, [rLY]
    cp 144
    jr c, .vblank
    call ScrollStep
    xor a                              ; line 0: black
    ldh [rSCX], a
    ld a, BLACK_ROW
    ldh [rSCY], a

    ldh a, [rLY]
    ld hl, wLateLy
    cp [hl]
    jr c, .early
    ld [hl], a
.early
    jp Frame

; ================================================================================================================
; Work of each frame
; ================================================================================================================

; Scrolls the text by one pixel; every 8 pixels, writes the letter that is about to come in
ScrollStep:
    ld hl, hScroll
    inc [hl]
    ld a, [hl]
    and 7
    ret nz
    ld hl, wText
    ld a, [hl+]
    ld h, [hl]
    ld l, a
    ld a, [hl+]
    and a
    jr nz, .letter
    ld hl, ScrollText
    ld a, [hl+]
.letter
    ld b, a
    ld a, l
    ld [wText], a
    ld a, h
    ld [wText + 1], a
    ldh a, [hScroll]
    rrca
    rrca
    rrca
    add 22                             ; two columns past the right edge
    and 31
    add LOW($9800 + TEXT_ROW / 8 * 32)
    ld l, a
    ld h, HIGH($9800 + TEXT_ROW / 8 * 32)
    ld a, b                            ; two tiles per letter, one above the other
    add a
    add FONT_TILE - 2
    ld [hl], a
    set 5, l                           ; the row below ($9A80 -> $9AA0)
    inc a
    ld [hl], a
    ret

ReadKeys:
    ld a, $10                          ; the buttons only
    ldh [rP1], a
    REPT 4
    ldh a, [rP1]
    ENDR
    cpl
    and $0f                            ; Start Select B A
    ld c, a
    ld a, $30
    ldh [rP1], a
    ld hl, wKeys
    ld a, [hl]
    cpl
    and c
    ld [hl], c
    bit 3, a                           ; Start: restart the camera
    jp nz, $0000
    ld b, a
    ld a, [wKind]
    cp K_LOAD
    ret z
    bit 0, b                           ; A: the last effect of this face, then the next one
    jr z, .noA
    ld a, [wPart]
    cp LAST_PART
    ret z
    ld a, LAST_PART
    ld [wPart], a
    jp StartPart
.noA
    bit 1, b                           ; B: next effect
    ret z
    jp NextPart

Animate:
    ld a, [wPalStep]
    ld hl, hPalPos
    add [hl]
    ld [hl], a
    ld hl, wPhaseX
    ld a, [hl]
    add 3
    ld [hl+], a
    ld a, [hl]
    sub 2
    ld [hl], a

    ld a, [wKind]
    cp K_LOAD
    jr nz, .timed
    ld a, [wJobs]
    and a
    ret nz
    jp NextPart

.timed
    ld hl, wFrame
    inc [hl]
    bit 0, [hl]
    jr nz, .running
    ld hl, wTimer
    dec [hl]
    jp z, NextPart
.running
    ld a, [wKind]
    dec a
    jr z, SpinStep

    ; Wave height: one step every 4 frames, up at the start of the effect, down at its end
    ld a, [wFrame]
    and 3
    ret nz
    ld hl, wAmp
    ld a, [wTimer]
    cp 2 * AMP_MAX + 2
    jr c, .down
    ld a, [hl]
    cp AMP_MAX
    ret z
    inc [hl]
    jr SetPages
.down
    ld a, [hl]
    and a
    ret z
    dec [hl]

; Sine tables for the current height, each wave with its own limit
SetPages:
    ld a, [wAmp]
    ld b, a
    ld a, [wMaxX]
    cp b
    jr c, .x
    ld a, b
.x
    add HIGH(Waves)
    ldh [hPageX], a
    ld a, [wMaxY]
    cp b
    jr c, .y
    ld a, b
.y
    add HIGH(Waves)
    ldh [hPageY], a
    ret

; Spin: height = 64 sin(angle), rows per line = 64 / height, row of line 0 = 64 - 64 x (rows per line)
SpinStep:
    ld hl, wAngle
    ldh a, [hStepY]                    ; the speed of the turn
    add [hl]
    ld [hl], a
SetSpin:
    ld a, [wAngle]
    ld l, a
    ld h, HIGH(Sin64)
    ld a, [hl]
    ld b, a                            ; bit 7 = upside down
    bit 7, a
    jr z, .positive
    cpl
    inc a
.positive
    ld c, a
    ld a, 64
    sub c
    ld [wTop], a
    ld a, c
    add a
    ld [wHeight], a
    ld l, a
    ld h, HIGH(RowsPerLine)
    ld a, [hl+]
    ld h, [hl]
    ld l, a
    bit 7, b
    jr z, .store
    ld a, l                            ; upside down: the rows go backwards
    cpl
    ld l, a
    ld a, h
    cpl
    ld h, a
    inc hl
.store
    ld a, l
    ldh [hStepLo], a
    ld a, h
    ldh [hStepHi], a
    REPT 6
    add hl, hl
    ENDR
    xor a                              ; $4000 - HL (one less when upside down)
    sub l
    ld l, a
    ld a, $40
    sbc h
    ld h, a
    bit 7, b
    jr z, .row
    dec hl
.row
    ld a, l
    ld [wAccLo], a
    ld a, h
    ld [wAccHi], a
    ret

; ================================================================================================================
; The script
; ================================================================================================================
NextPart:
    ld hl, wPart
    inc [hl]
    ld a, [hl]
    cp LAST_PART + 1
    jr nz, StartPart
    xor a
    ld [hl], a
    ld hl, wPicture
    ld a, [hl]
    inc a
    and 3
    ld [hl], a

; Reads line wPart of the script
StartPart:
    ld a, [wPart]
    add a
    add a
    add a
    ld c, a
    ld b, 0
    ld hl, Script
    add hl, bc
    ld a, [hl+]
    ld [wKind], a
    ld a, [hl+]
    ldh [hStepX], a
    ld a, [hl+]
    ldh [hStepY], a
    ld a, [hl+]
    ld [wMaxX], a
    ld a, [hl+]
    ld [wMaxY], a
    ld [wAngle], a
    ld a, [hl+]
    ldh [hPalPage], a
    ld a, [hl+]
    ld [wPalStep], a
    ld a, [hl]
    ld [wTimer], a
    xor a
    ld [wFrame], a
    ld [wAmp], a
    call SetPages
    ld a, [wKind]
    and a
    ret z
    dec a
    jr nz, .load
    ld a, [wMaxX]                      ; a spin has its SCX wave at full height from the start
    add HIGH(Waves)
    ldh [hPageX], a
    jp SetSpin

    ; Change of face: 4 copy jobs
.load
    ld a, [wPicture]
    ld c, a
    add a
    add c
    ld c, a
    ld b, 0
    ld hl, Pictures
    add hl, bc
    ld a, [hl+]
    ld [wBank], a
    ld a, [hl+]
    ld [wSrc], a
    ld a, [hl+]
    ld [wSrc + 1], a
    ld a, 4
    ld [wJobs], a

; Destination and length of the job number wJobs (4 to 1). Job 1 is the message, from another bank
NextJob:
    ld a, [wJobs]
    and a
    ret z
    dec a
    ld c, a
    add a
    add c
    ld c, a
    ld b, 0
    ld hl, Jobs
    add hl, bc
    ld a, [hl+]
    ld [wDst], a
    ld a, [hl+]
    ld [wDst + 1], a
    ld a, [hl]
    ld [wCount], a
    ld a, c
    and a
    ret nz
    ld a, $28
    ld [wBank], a
    ld hl, $4a00                       ; "who are you running from?"
    ld a, [wPicture]
    cp 3
    jr nz, .message
    ld hl, $6080                       ; the strip of the equator picture
.message
    ld a, l
    ld [wSrc], a
    ld a, h
    ld [wSrc + 1], a
    ret

; ================================================================================================================
; The still screen: font, black tile, map. LCD off for this only
; ================================================================================================================
BuildScreen:
.vblank
    ldh a, [rLY]
    cp 144
    jr nz, .vblank
    ld a, $ff
    ldh [rBGP], a
    xor a
    ldh [rLCDC], a

    ld de, Font
    ld hl, $8000 + FONT_TILE * 16
    ld bc, ProgramEnd - Font
.font
    ld a, [de]
    inc de
    ld [hl+], a
    dec bc
    ld a, b
    or c
    jr nz, .font

    ld hl, $8ff0
    ld c, 16
.black
    ld [hl], $ff
    inc hl
    dec c
    jr nz, .black
    ld hl, $9800
    ld bc, $0400
.map
    ld a, $ff
    ld [hl+], a
    dec bc
    ld a, b
    or c
    jr nz, .map

    ; Message: 2 rows of 20 tiles from $90. Picture: 14 rows of 16 tiles, at (2, 2)
    ld a, $90
    ld hl, $9800
    ld bc, (2 << 8) | 20
    call Block
    xor a
    ld hl, $9842
    ld bc, (9 << 8) | 16
    call Block
    xor a
    ld hl, $9962
    ld bc, (5 << 8) | 16
    call Block

    ld a, LCDC_TOP
    ldh [rLCDC], a
    ret

; B rows of C tiles, numbered from A, at HL
Block:
    push bc
    push hl
.tile
    ld [hl+], a
    inc a
    dec c
    jr nz, .tile
    pop hl
    ld bc, 32
    add hl, bc
    pop bc
    dec b
    jr nz, Block
    ret

; ================================================================================================================
; Data
; ================================================================================================================
; kind, SCX phase per line, SCY phase per line (spin: speed), SCX limit, SCY limit (spin: first angle), palette table,
; palette speed, frames / 2
Script:
    db K_LOAD, 0,   0, 0,  0,  HIGH(PalFlat), 0, 0
    db K_SPIN, 0,   1, 0,  0,  HIGH(PalFlat), 0, 32    ; the picture opens
    db K_WAVE, 0,   0, 0,  0,  HIGH(PalBars), 2, 110   ; still, bars
    db K_WAVE, 3,   0, 11, 0,  HIGH(PalFlat), 0, 120   ; flag
    db K_WAVE, 0,   8, 0,  3,  HIGH(PalFlat), 0, 120   ; water
    db K_WAVE, $83, 0, 9,  0,  HIGH(PalFlat), 0, 100   ; comb: one line left, one line right
    db K_WAVE, 4,   3, 10, 7,  HIGH(PalBars), LOW(-3), 160 ; melting, bars
LastPart:
    db K_SPIN, 2,   4, 8,  64, HIGH(PalFlat), 0, 104   ; spin, closed at the end
DEF LAST_PART EQU (LastPart - Script) / 8

Pictures:                              ; bank, tiles (ResultScreen_PictureTbl)
    db $1e
    dw $4e00
    db $1e
    dw $6a00
    db $1e
    dw $4000
    db $1d
    dw $4f00

Jobs:                                  ; destination, tiles; the last line first
    dw $8900
    db $28
    dw $8000
    db $50
    dw $8800
    db $10
    dw $9000
    db $80

ScrollText:
    INCBIN "text.bin"                  ; letter numbers from 1, then 0 (build_wave_demo.py)

Font:                                  ; the letters the text uses, 2 tiles each
    INCBIN "font.bin"
ProgramEnd:
    ASSERT ProgramEnd <= $BE00
    ASSERT ProgramEnd - Font <= 71 * 16  ; free tiles from FONT_TILE to $FE
    ds $BE00 - @, $00

RowsPerLine:                           ; 64 / height in 8.8, for heights 0 to 64
    dw 0
    FOR lines, 1, 65
        dw (64 * 256 + lines / 2) / lines
    ENDR
ENDL
DEF PROGRAM_BYTES EQU ProgramEnd - Start
PRINTLN "code and data: {d:PROGRAM_BYTES} of 3584 bytes, then the 130-byte table at $BE00"
