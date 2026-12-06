; Game Boy Camera (USA, Europe), bank $18. Written by tools/make_source.py from roms/us_eu/gbcam_us.sym and the tables of
; roms/us_eu/disasm/ (mgbdis + tools/sym_fix.py). The comment of a label is its tag (C / I / ?) and note; `; $XXXX` is the ROM address.


SECTION "ROM Bank $018", ROMX[$4000], BANK[$18]


; ================================================================================================================
; Gfx_18_4000_Mode05_State00_Init
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 128 tiles (2048 bytes, INCBIN)
; Copied by: Mode05_State00_Init (to $9000, $0800 bytes)
; Shown on: mode $05 state $00 (ALBUM / ANIMATION - init)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode05_State00_Init (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: read in BGB
; in 32 replay(s) of the organic corpus, modes 05 (roms/jp_rev_a/experiments/l3_names/)
Gfx_18_4000_Mode05_State00_Init::
    INCBIN "data/bank_18/Gfx_18_4000_Mode05_State00_Init.2bpp" ; $4000, 2048 bytes

; ================================================================================================================
; Gfx_18_4800_Mode05_State00_Init
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 128 tiles (2048 bytes, INCBIN)
; Copied by: Mode05_State00_Init (to $8800, $0800 bytes)
; Shown on: mode $05 state $00 (ALBUM / ANIMATION - init)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode05_State00_Init (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: read in BGB
; in 32 replay(s) of the organic corpus, modes 05 (roms/jp_rev_a/experiments/l3_names/)
Gfx_18_4800_Mode05_State00_Init::
    INCBIN "data/bank_18/Gfx_18_4800_Mode05_State00_Init.2bpp" ; $4800, 2048 bytes

; ================================================================================================================
; Gfx_18_5000_Mode05_State00_Init
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 71 tiles (1136 bytes, INCBIN)
; Copied by: Mode05_State00_Init (to $8000, $0470 bytes)
; Shown on: mode $05 state $00 (ALBUM / ANIMATION - init)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode05_State00_Init (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: read in BGB
; in 32 replay(s) of the organic corpus, modes 05 (roms/jp_rev_a/experiments/l3_names/); C: the bytes changed but
; Mode05_State00_Init reads them in this build (coverage call site or ...
Gfx_18_5000_Mode05_State00_Init::
    INCBIN "data/bank_18/Gfx_18_5000_Mode05_State00_Init.2bpp" ; $5000, 1136 bytes

; ================================================================================================================
; Gfx_18_5470_Mode1E_State00_Init
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 94 tiles (1504 bytes, INCBIN)
; Copied by: Mode1E_State00_Init (to $9000, $0800 bytes)
; Shown on: mode $1E state $00 (Multi-photo print - init)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode1E_State00_Init (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: read in BGB
; in 1 replay(s) of the organic corpus, modes 1E (roms/jp_rev_a/experiments/l3_names/); C: the bytes changed but
; Mode1E_State00_Init reads them in this build (coverage call site or loader ...
Gfx_18_5470_Mode1E_State00_Init::
    INCBIN "data/bank_18/Gfx_18_5470_Mode1E_State00_Init.2bpp" ; $5470, 1504 bytes

; ================================================================================================================
; Unused_TCRF_MarginPrint_BFilmRoll_Gfx
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 6 tiles (96 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: TCRF unused graphic: film roll with a B for the margin-print option (6 tiles); loaded with the option screen but
; never stably on screen (README 16.24). L3 pass 2026-10-26: copied to VRAM with the block around it (read in BGB in 1
; replay(s) of the organic corpus, modes 1E) but never displayed, as ...
Unused_TCRF_MarginPrint_BFilmRoll_Gfx::
    INCBIN "data/bank_18/Unused_TCRF_MarginPrint_BFilmRoll_Gfx.2bpp" ; $5A50, 96 bytes

; ================================================================================================================
; Gfx_18_5AB0_Mode1E_State00_Init_Cont
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 28 tiles (448 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: continues the span of Gfx_18_5470_Mode1C_DrawOptionScreen (the label before the TCRF-unused block). L3 pass
; 2026-10-26: read in BGB in 1 replay(s), modes 1E (states 1E:00), not only by the consumer the name gives: a shared
; asset or table; first organic loader in the core: 08:48C5; L3 relabel: ...
Gfx_18_5AB0_Mode1E_State00_Init_Cont::
    INCBIN "data/bank_18/Gfx_18_5AB0_Mode1E_State00_Init_Cont.2bpp" ; $5AB0, 448 bytes

; ================================================================================================================
; Gfx_18_5C70_Mode1E_State00_Init
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 50 tiles (800 bytes, INCBIN)
; Copied by: Mode1E_State00_Init (to $8800, $0800 bytes)
; Shown on: mode $1E state $00 (Multi-photo print - init), mode $1E state $02 (Multi-photo print - page2 select
;     photos)
; Address taken by: Print_LoadDigitTile
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode1E_State00_Init, Print_LoadDigitTile (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass
; 2026-10-26: read in BGB in 1 replay(s) of the organic corpus, modes 1E (roms/jp_rev_a/experiments/l3_names/); C: the
; bytes changed but Mode1E_State00_Init reads them in this build ...
Gfx_18_5C70_Mode1E_State00_Init::
    INCBIN "data/bank_18/Gfx_18_5C70_Mode1E_State00_Init.2bpp" ; $5C70, 800 bytes

; ================================================================================================================
; Unused_TCRF_MarginPrint_OutlinedText_Gfx
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 12 tiles (192 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: TCRF unused graphic: outlined Japanese text of the margin-print option (12 tiles); never stably on screen (README
; 16.24). L3 pass 2026-10-26: copied to VRAM with the block around it (read in BGB in 1 replay(s) of the organic
; corpus, modes 1E) but never displayed, as TCRF says; the verdict stays ...
Unused_TCRF_MarginPrint_OutlinedText_Gfx::
    INCBIN "data/bank_18/Unused_TCRF_MarginPrint_OutlinedText_Gfx.2bpp" ; $5F90, 192 bytes

; ================================================================================================================
; Gfx_18_6050_Mode1C_DrawOptionScreen_Cont
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 66 tiles (1056 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: continues the span of Gfx_18_5C70_Mode1C_DrawOptionScreen (the label before the TCRF-unused block). L3 pass
; 2026-10-26: read in BGB in 1 replay(s), modes 1E (states 1E:00), not only by the consumer the name gives: a shared
; asset or table; first organic loader in the core: 08:48D3
Gfx_18_6050_Mode1C_DrawOptionScreen_Cont::
    INCBIN "data/bank_18/Gfx_18_6050_Mode1C_DrawOptionScreen_Cont.2bpp" ; $6050, 1056 bytes

; ================================================================================================================
; Gfx_18_6470_Mode1B_State00_Init
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 128 tiles (2048 bytes, INCBIN)
; Copied by: Mode1B_State00_Init (to $9000, $0800 bytes)
; Shown on: mode $1B state $00 (Printer menu - init)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode1B_State00_Init (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: read in BGB
; in 9 replay(s) of the organic corpus, modes 1B (roms/jp_rev_a/experiments/l3_names/); C: the bytes changed but
; Mode1B_State00_Init reads them in this build (coverage call site or loader ...
Gfx_18_6470_Mode1B_State00_Init::
    INCBIN "data/bank_18/Gfx_18_6470_Mode1B_State00_Init.2bpp" ; $6470, 2048 bytes

; ================================================================================================================
; Gfx_18_6C70_Mode1B_State00_Init
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 121 tiles (1936 bytes, INCBIN)
; Copied by: Mode1B_State00_Init (to $8800, $0800 bytes)
; Shown on: mode $1B state $00 (Printer menu - init)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode1B_State00_Init (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: read in BGB
; in 9 replay(s) of the organic corpus, modes 1B (roms/jp_rev_a/experiments/l3_names/); C: the bytes changed but
; Mode1B_State00_Init reads them in this build (coverage call site or loader ...
Gfx_18_6C70_Mode1B_State00_Init::
    INCBIN "data/bank_18/Gfx_18_6C70_Mode1B_State00_Init.2bpp" ; $6C70, 1936 bytes

; ================================================================================================================
; Gfx_18_7400_Mode1C_State02_ShowPrintScreen
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 7 tiles (112 bytes, INCBIN)
; Copied by: Mode1C_DrawOptionScreen (to $8b00, $0500 bytes), Mode1C_State02_ShowPrintScreen (to $8b00, $0500
;     bytes)
; Shown on: mode $1C state $02 (Print one photo - show print screen), mode $1C state $03 (Print one photo - print
;     main)
; ================================================================================================================
; C: far pointer loaded by Mode1C_DrawOptionScreen, Mode1C_State02_ShowPrintScreen (ld a,BANK; ld hl,ADDR; call banked
; copy/far call). L3 pass 2026-10-26: read in BGB in 18 replay(s) of the organic corpus, modes 1B 1C
; (roms/jp_rev_a/experiments/l3_names/)
Gfx_18_7400_Mode1C_State02_ShowPrintScreen::
    INCBIN "data/bank_18/Gfx_18_7400_Mode1C_State02_ShowPrintScreen.2bpp" ; $7400, 112 bytes

; ================================================================================================================
; Gfx_18_7400_Mode1C_State02_ShowPrintScreen_Part7470
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 73 tiles (1168 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode1C_State02_ShowPrintScreen (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26:
; read in BGB in 9 replay(s) of the organic corpus, modes 1C (roms/jp_rev_a/experiments/l3_names/); C: the bytes
; changed but Mode1C_State02_ShowPrintScreen reads them in this build ...
Gfx_18_7400_Mode1C_State02_ShowPrintScreen_Part7470::
    INCBIN "data/bank_18/Gfx_18_7400_Mode1C_State02_ShowPrintScreen_Part7470.2bpp" ; $7470, 1168 bytes

; ================================================================================================================
; Gfx_18_7900_Mode1C_LoadToggleTiles
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 12 tiles (192 bytes, INCBIN)
; Copied by: Mode1C_LoadToggleTiles (to $8df0, $00c0 bytes)
; Shown on: mode $1C state $06 (Print one photo - option toggle)
; ================================================================================================================
; C: far pointer loaded by Mode1C_LoadToggleTiles (ld a,BANK; ld hl,ADDR; call banked copy/far call); length 192 from
; the nearby ld bc. L3 pass 2026-10-26: read in BGB in 1 replay(s) of the organic corpus, modes 1C
; (roms/jp_rev_a/experiments/l3_names/); C: the bytes changed but Mode1C_LoadToggleTiles ...
Gfx_18_7900_Mode1C_LoadToggleTiles::
    INCBIN "data/bank_18/Gfx_18_7900_Mode1C_LoadToggleTiles.2bpp" ; $7900, 192 bytes

; ================================================================================================================
; Gfx_18_79C0_Mode1C_LoadToggleTiles
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 12 tiles (192 bytes, INCBIN)
; Copied by: Mode1C_LoadToggleTiles (to $8ef0, $00c0 bytes)
; Shown on: mode $1C state $06 (Print one photo - option toggle)
; ================================================================================================================
; C: far pointer loaded by Mode1C_LoadToggleTiles (ld a,BANK; ld hl,ADDR; call banked copy/far call); length 192 from
; the nearby ld bc. L3 pass 2026-10-26: read in BGB in 2 replay(s) of the organic corpus, modes 1C
; (roms/jp_rev_a/experiments/l3_names/); C: the bytes changed but Mode1C_LoadToggleTiles ...
Gfx_18_79C0_Mode1C_LoadToggleTiles::
    INCBIN "data/bank_18/Gfx_18_79C0_Mode1C_LoadToggleTiles.2bpp" ; $79C0, 192 bytes

; ================================================================================================================
; Gfx_18_7A80_Mode1C_State02_ShowPrintScreen
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 8 tiles (128 bytes, INCBIN)
; Copied by: Mode1C_State02_ShowPrintScreen (to $86a0, $0080 bytes), Mode1C_State04_OptionsMenu (to $86a0, $0080
;     bytes)
; Shown on: mode $1C state $02 (Print one photo - show print screen), mode $1C state $04 (Print one photo -
;     options menu)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode1C_State02_ShowPrintScreen, Mode1C_State04_OptionsMenu
; (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: read in BGB in 9 replay(s) of the organic corpus, modes
; 1C (roms/jp_rev_a/experiments/l3_names/)
Gfx_18_7A80_Mode1C_State02_ShowPrintScreen::
    INCBIN "data/bank_18/Gfx_18_7A80_Mode1C_State02_ShowPrintScreen.2bpp" ; $7A80, 128 bytes

; ================================================================================================================
; Gfx_18_7B00_Mode1C_State02_ShowPrintScreen
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 10 tiles (160 bytes, INCBIN)
; Copied by: Mode1C_State02_ShowPrintScreen (to $8580, $00a0 bytes)
; Shown on: mode $1C state $02 (Print one photo - show print screen)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode1C_State02_ShowPrintScreen (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26:
; read in BGB in 9 replay(s) of the organic corpus, modes 1C (roms/jp_rev_a/experiments/l3_names/); C: the bytes
; changed but Mode1C_State02_ShowPrintScreen reads them in this build ...
Gfx_18_7B00_Mode1C_State02_ShowPrintScreen::
    INCBIN "data/bank_18/Gfx_18_7B00_Mode1C_State02_ShowPrintScreen.2bpp" ; $7B00, 160 bytes

; ================================================================================================================
; Gfx_18_7BA0_Mode0E_State04_PickDone
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 10 tiles (160 bytes, INCBIN)
; Copied by: Mode0E_State04_PickDone (to $8580, $00a0 bytes), Mode0E_State0D_PickSecond (to $8580, $00a0 bytes)
; Shown on: mode $0E state $04 (Link-cable exchange - pick done), mode $0E state $0D (Link-cable exchange - pick
;     second)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode0E_State04_PickDone, Mode0E_State0D_PickSecond (roms/jp_rev_a/assets/catalog_jp.csv).
; L3 pass 2026-10-26: read in BGB in the scenarios link_exchange 0E:04
; (roms/jp_rev_a/experiments/l3_names/scen_hits*.csv); C: the bytes changed but Mode0E_State04_PickDone reads them in
; ...
Gfx_18_7BA0_Mode0E_State04_PickDone::
    INCBIN "data/bank_18/Gfx_18_7BA0_Mode0E_State04_PickDone.2bpp" ; $7BA0, 160 bytes

; ================================================================================================================
; Gfx_18_7C40_Mode0F_State05_ConfirmInit
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 18 tiles (288 bytes, INCBIN)
; Copied by: Mode0F_State05_ConfirmInit (to $8520, $0120 bytes)
; Shown on: mode $0F state $05 (Delete which photo? - confirm init)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode0F_State05_ConfirmInit (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: read
; in BGB in 33 replay(s) of the organic corpus, modes 0F (roms/jp_rev_a/experiments/l3_names/); C: the bytes changed
; but Mode0F_State05_ConfirmInit reads them in this build (coverage call ...
Gfx_18_7C40_Mode0F_State05_ConfirmInit::
    INCBIN "data/bank_18/Gfx_18_7C40_Mode0F_State05_ConfirmInit.2bpp" ; $7C40, 288 bytes

; ================================================================================================================
; Gfx_18_7D60_Mode0F_State05_ConfirmInit
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 2 tiles (32 bytes, INCBIN)
; Copied by: Mode0F_State05_ConfirmInit (to $8640, $0020 bytes)
; Shown on: mode $0F state $05 (Delete which photo? - confirm init)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode0F_State05_ConfirmInit (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: read
; in BGB in 33 replay(s) of the organic corpus, modes 0F (roms/jp_rev_a/experiments/l3_names/); C: the bytes changed
; but Mode0F_State05_ConfirmInit reads them in this build (coverage call ...
Gfx_18_7D60_Mode0F_State05_ConfirmInit::
    INCBIN "data/bank_18/Gfx_18_7D60_Mode0F_State05_ConfirmInit.2bpp" ; $7D60, 32 bytes

; ================================================================================================================
; Gfx_18_7D80_Mode0F_State04_LeaveSelected_Aux
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 16 tiles (256 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: tile data with no direct pointer in the code (, same bank/neighbour of Mode0F_State04_LeaveSelected); classified
; from its content - see sym_unconclusive. Owner (review page, 2026-10-13): graphic, by eye.
Gfx_18_7D80_Mode0F_State04_LeaveSelected_Aux::
    INCBIN "data/bank_18/Gfx_18_7D80_Mode0F_State04_LeaveSelected_Aux.2bpp" ; $7D80, 256 bytes

; ================================================================================================================
; Gfx_18_7E80_Mode0F_State05_ConfirmInit
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 14 tiles (224 bytes, INCBIN)
; Copied by: Mode0F_State05_ConfirmInit (to $8660, $00e0 bytes)
; Shown on: mode $0F state $05 (Delete which photo? - confirm init)
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode0F_State05_ConfirmInit (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: read
; in BGB in 33 replay(s) of the organic corpus, modes 0F (roms/jp_rev_a/experiments/l3_names/); C: the bytes changed
; but Mode0F_State05_ConfirmInit reads them in this build (coverage call ...
Gfx_18_7E80_Mode0F_State05_ConfirmInit::
    INCBIN "data/bank_18/Gfx_18_7E80_Mode0F_State05_ConfirmInit.2bpp" ; $7E80, 224 bytes

; ================================================================================================================
; Gfx_18_7F60_Mode1C_State02_ShowPrintScreen
; Game Boy Camera (international ROM), code not carried from the Japanese layer: Copied to VRAM/WRAM by
; Mode1C_State02_ShowPrintScreen, Mode1C_DrawPrintScreen .; C: the bytes changed but
; Mode1C_State02_ShowPrintScreen reads them in this build (coverage call site or loader layer): the name says who
; loads the block, which holds.
; -- cross-references, generated from the code --
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: copied to VRAM/WRAM by Mode1C_State02_ShowPrintScreen, Mode1C_DrawPrintScreen
; (roms/jp_rev_a/assets/catalog_jp.csv). L3 pass 2026-10-26: read in BGB in 9 replay(s) of the organic corpus, modes
; 1C (roms/jp_rev_a/experiments/l3_names/); C: the bytes changed but Mode1C_State02_ShowPrintScreen reads ...
Gfx_18_7F60_Mode1C_State02_ShowPrintScreen::
    db $0f, $0f, $3f, $38, $7f, $60, $7f, $40, $ff, $c5, $ff, $80, $ff, $80, $ff, $9a
    db $f0, $f0, $fc, $1c, $fe, $06, $fe, $02, $ff, $b3, $ff, $01, $ff, $01, $ff, $a9
    db $ff, $80, $ff, $80, $ff, $cb, $7f, $40, $7f, $60, $3f, $30, $3f, $3e, $7f, $67
    db $ff, $01, $ff, $01, $ff, $51, $ff, $03, $fe, $02, $fe, $06, $fc, $3c, $e0, $e0
    db $7e, $42, $7e, $66, $3e, $3e, $1e, $12, $1e, $12, $1f, $1f, $07, $05, $07, $07

    ; padding
    ds $50, $00
