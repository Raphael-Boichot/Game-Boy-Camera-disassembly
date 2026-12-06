; Game Boy Camera (USA, Europe), bank $34. Written by tools/make_source.py from roms/us_eu/gbcam_us.sym and the tables of
; roms/us_eu/disasm/ (mgbdis + tools/sym_fix.py). The comment of a label is its tag (C / I / ?) and note; `; $XXXX` is the ROM address.


SECTION "ROM Bank $034", ROMX[$4000], BANK[$34]


; ================================================================================================================
; Border00_Tiles
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 96 tiles (1536 bytes, INCBIN)
; Shown on: mode $0A state $02 (VIEW album - setup), mode $0A state $03 (VIEW album - slider browse), mode $0A
;     state $04 (VIEW album - photo arrows), mode $0F state $05 (Delete which photo? - confirm init), mode $12
;     state $11 (Slide-show / animation editor - test start), mode $13 state $03 (Plays the show - play prepare)
;     (+ 5 more)
; Listed in: Border_SrcTbl
; ================================================================================================================
; C: entry 0 of Border_SrcTbl (08:511F); C: entry 00 of Border_SrcTbl points here
Border00_Tiles::
    INCBIN "data/bank_34/Border00_Tiles.2bpp" ; $4000, 1536 bytes

; ================================================================================================================
; Border00_Map
; -- cross-references, generated from the code --
; Data: tile map, 136 bytes (136 bytes, INCBIN)
; Shown on: mode $0A state $02 (VIEW album - setup), mode $0A state $03 (VIEW album - slider browse), mode $0A
;     state $04 (VIEW album - photo arrows), mode $0F state $05 (Delete which photo? - confirm init), mode $12
;     state $11 (Slide-show / animation editor - test start), mode $13 state $03 (Plays the show - play prepare)
;     (+ 5 more)
; Listed in: Border_SrcTbl
; ================================================================================================================
; C: entry 0 of Border_SrcTbl (08:511F); C: entry 00 of Border_SrcTbl points here
Border00_Map::
    INCBIN "data/bank_34/Border00_Map.tilemap" ; $4600, 136 bytes

; ================================================================================================================
; Border01_Tiles
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 96 tiles (1536 bytes, INCBIN)
; Shown on: mode $0A state $02 (VIEW album - setup), mode $0A state $03 (VIEW album - slider browse), mode $0A
;     state $04 (VIEW album - photo arrows), mode $0F state $05 (Delete which photo? - confirm init), mode $12
;     state $11 (Slide-show / animation editor - test start), mode $13 state $03 (Plays the show - play prepare)
;     (+ 5 more)
; Listed in: Border_SrcTbl
; ================================================================================================================
; C: entry 1 of Border_SrcTbl (08:511F); C: entry 01 of Border_SrcTbl points here
Border01_Tiles::
    INCBIN "data/bank_34/Border01_Tiles.2bpp" ; $4688, 1536 bytes

; ================================================================================================================
; Border01_Map
; -- cross-references, generated from the code --
; Data: tile map, 136 bytes (136 bytes, INCBIN)
; Shown on: mode $0A state $02 (VIEW album - setup), mode $0A state $03 (VIEW album - slider browse), mode $0A
;     state $04 (VIEW album - photo arrows), mode $0F state $05 (Delete which photo? - confirm init), mode $12
;     state $11 (Slide-show / animation editor - test start), mode $13 state $03 (Plays the show - play prepare)
;     (+ 5 more)
; Listed in: Border_SrcTbl
; ================================================================================================================
; C: entry 1 of Border_SrcTbl (08:511F); C: entry 01 of Border_SrcTbl points here
Border01_Map::
    INCBIN "data/bank_34/Border01_Map.tilemap" ; $4C88, 136 bytes

; ================================================================================================================
; Border02_Tiles
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 96 tiles (1536 bytes, INCBIN)
; Shown on: mode $0A state $02 (VIEW album - setup), mode $0A state $03 (VIEW album - slider browse), mode $0A
;     state $04 (VIEW album - photo arrows), mode $0F state $05 (Delete which photo? - confirm init), mode $12
;     state $11 (Slide-show / animation editor - test start), mode $13 state $03 (Plays the show - play prepare)
;     (+ 5 more)
; Listed in: Border_SrcTbl
; ================================================================================================================
; C: entry 2 of Border_SrcTbl (08:511F)
Border02_Tiles::
    INCBIN "data/bank_34/Border02_Tiles.2bpp" ; $4D10, 1536 bytes

; ================================================================================================================
; Border02_Map
; -- cross-references, generated from the code --
; Data: tile map, 136 bytes (136 bytes, INCBIN)
; Shown on: mode $0A state $02 (VIEW album - setup), mode $0A state $03 (VIEW album - slider browse), mode $0A
;     state $04 (VIEW album - photo arrows), mode $0F state $05 (Delete which photo? - confirm init), mode $12
;     state $11 (Slide-show / animation editor - test start), mode $13 state $03 (Plays the show - play prepare)
;     (+ 5 more)
; Listed in: Border_SrcTbl
; ================================================================================================================
; C: entry 2 of Border_SrcTbl (08:511F)
Border02_Map::
    INCBIN "data/bank_34/Border02_Map.tilemap" ; $5310, 136 bytes

; ================================================================================================================
; Border03_Tiles
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 96 tiles (1536 bytes, INCBIN)
; Shown on: mode $0A state $02 (VIEW album - setup), mode $0A state $03 (VIEW album - slider browse), mode $0A
;     state $04 (VIEW album - photo arrows), mode $0F state $05 (Delete which photo? - confirm init), mode $12
;     state $11 (Slide-show / animation editor - test start), mode $13 state $03 (Plays the show - play prepare)
;     (+ 5 more)
; Listed in: Border_SrcTbl
; ================================================================================================================
; C: entry 3 of Border_SrcTbl (08:511F)
Border03_Tiles::
    INCBIN "data/bank_34/Border03_Tiles.2bpp" ; $5398, 1536 bytes

; ================================================================================================================
; Border03_Map
; -- cross-references, generated from the code --
; Data: tile map, 136 bytes (136 bytes, INCBIN)
; Shown on: mode $0A state $02 (VIEW album - setup), mode $0A state $03 (VIEW album - slider browse), mode $0A
;     state $04 (VIEW album - photo arrows), mode $0F state $05 (Delete which photo? - confirm init), mode $12
;     state $11 (Slide-show / animation editor - test start), mode $13 state $03 (Plays the show - play prepare)
;     (+ 5 more)
; Listed in: Border_SrcTbl
; ================================================================================================================
; C: entry 3 of Border_SrcTbl (08:511F)
Border03_Map::
    INCBIN "data/bank_34/Border03_Map.tilemap" ; $5998, 136 bytes

; ================================================================================================================
; Border04_Tiles
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 96 tiles (1536 bytes, INCBIN)
; Shown on: mode $0A state $02 (VIEW album - setup), mode $0A state $03 (VIEW album - slider browse), mode $0A
;     state $04 (VIEW album - photo arrows), mode $0F state $05 (Delete which photo? - confirm init), mode $12
;     state $11 (Slide-show / animation editor - test start), mode $13 state $03 (Plays the show - play prepare)
;     (+ 5 more)
; Listed in: Border_SrcTbl
; ================================================================================================================
; C: entry 4 of Border_SrcTbl (08:511F)
Border04_Tiles::
    INCBIN "data/bank_34/Border04_Tiles.2bpp" ; $5A20, 1536 bytes

; ================================================================================================================
; Border04_Map
; -- cross-references, generated from the code --
; Data: tile map, 136 bytes (136 bytes, INCBIN)
; Shown on: mode $0A state $02 (VIEW album - setup), mode $0A state $03 (VIEW album - slider browse), mode $0A
;     state $04 (VIEW album - photo arrows), mode $0F state $05 (Delete which photo? - confirm init), mode $12
;     state $11 (Slide-show / animation editor - test start), mode $13 state $03 (Plays the show - play prepare)
;     (+ 5 more)
; Listed in: Border_SrcTbl
; ================================================================================================================
; C: entry 4 of Border_SrcTbl (08:511F)
Border04_Map::
    INCBIN "data/bank_34/Border04_Map.tilemap" ; $6020, 136 bytes

; ================================================================================================================
; Border05_Tiles
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 96 tiles (1536 bytes, INCBIN)
; Shown on: mode $0A state $02 (VIEW album - setup), mode $0A state $03 (VIEW album - slider browse), mode $0A
;     state $04 (VIEW album - photo arrows), mode $0F state $05 (Delete which photo? - confirm init), mode $12
;     state $11 (Slide-show / animation editor - test start), mode $13 state $03 (Plays the show - play prepare)
;     (+ 5 more)
; Listed in: Border_SrcTbl
; ================================================================================================================
; C: entry 5 of Border_SrcTbl (08:511F)
Border05_Tiles::
    INCBIN "data/bank_34/Border05_Tiles.2bpp" ; $60A8, 1536 bytes

; ================================================================================================================
; Border05_Map
; -- cross-references, generated from the code --
; Data: tile map, 136 bytes (136 bytes, INCBIN)
; Shown on: mode $0A state $02 (VIEW album - setup), mode $0A state $03 (VIEW album - slider browse), mode $0A
;     state $04 (VIEW album - photo arrows), mode $0F state $05 (Delete which photo? - confirm init), mode $12
;     state $11 (Slide-show / animation editor - test start), mode $13 state $03 (Plays the show - play prepare)
;     (+ 5 more)
; Listed in: Border_SrcTbl
; ================================================================================================================
; C: entry 5 of Border_SrcTbl (08:511F)
Border05_Map::
    INCBIN "data/bank_34/Border05_Map.tilemap" ; $66A8, 136 bytes

; ================================================================================================================
; Border06_Tiles
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 96 tiles (1536 bytes, INCBIN)
; Shown on: mode $0A state $02 (VIEW album - setup), mode $0A state $03 (VIEW album - slider browse), mode $0A
;     state $04 (VIEW album - photo arrows), mode $0F state $05 (Delete which photo? - confirm init), mode $12
;     state $11 (Slide-show / animation editor - test start), mode $13 state $03 (Plays the show - play prepare)
;     (+ 5 more)
; Listed in: Border_SrcTbl
; ================================================================================================================
; C: entry 6 of Border_SrcTbl (08:511F); C: entry 06 of Border_SrcTbl points here
Border06_Tiles::
    INCBIN "data/bank_34/Border06_Tiles.2bpp" ; $6730, 1536 bytes

; ================================================================================================================
; Border06_Map
; -- cross-references, generated from the code --
; Data: tile map, 136 bytes (136 bytes, INCBIN)
; Shown on: mode $0A state $02 (VIEW album - setup), mode $0A state $03 (VIEW album - slider browse), mode $0A
;     state $04 (VIEW album - photo arrows), mode $0F state $05 (Delete which photo? - confirm init), mode $12
;     state $11 (Slide-show / animation editor - test start), mode $13 state $03 (Plays the show - play prepare)
;     (+ 5 more)
; Listed in: Border_SrcTbl
; ================================================================================================================
; C: entry 6 of Border_SrcTbl (08:511F); C: entry 06 of Border_SrcTbl points here
Border06_Map::
    INCBIN "data/bank_34/Border06_Map.tilemap" ; $6D30, 136 bytes

; ================================================================================================================
; Border07_Tiles
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 96 tiles (1536 bytes, INCBIN)
; Shown on: mode $0A state $02 (VIEW album - setup), mode $0A state $03 (VIEW album - slider browse), mode $0A
;     state $04 (VIEW album - photo arrows), mode $0F state $05 (Delete which photo? - confirm init), mode $12
;     state $11 (Slide-show / animation editor - test start), mode $13 state $03 (Plays the show - play prepare)
;     (+ 5 more)
; Listed in: Border_SrcTbl
; ================================================================================================================
; C: entry 7 of Border_SrcTbl (08:511F)
Border07_Tiles::
    INCBIN "data/bank_34/Border07_Tiles.2bpp" ; $6DB8, 1536 bytes

; ================================================================================================================
; Border07_Map
; -- cross-references, generated from the code --
; Data: tile map, 136 bytes (136 bytes, INCBIN)
; Shown on: mode $0A state $02 (VIEW album - setup), mode $0A state $03 (VIEW album - slider browse), mode $0A
;     state $04 (VIEW album - photo arrows), mode $0F state $05 (Delete which photo? - confirm init), mode $12
;     state $11 (Slide-show / animation editor - test start), mode $13 state $03 (Plays the show - play prepare)
;     (+ 5 more)
; Listed in: Border_SrcTbl
; ================================================================================================================
; C: entry 7 of Border_SrcTbl (08:511F)
Border07_Map::
    INCBIN "data/bank_34/Border07_Map.tilemap" ; $73B8, 136 bytes

; ================================================================================================================
; Border08_Tiles
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 96 tiles (1536 bytes, INCBIN)
; Shown on: mode $0A state $02 (VIEW album - setup), mode $0A state $03 (VIEW album - slider browse), mode $0A
;     state $04 (VIEW album - photo arrows), mode $0F state $05 (Delete which photo? - confirm init), mode $12
;     state $11 (Slide-show / animation editor - test start), mode $13 state $03 (Plays the show - play prepare)
;     (+ 5 more)
; Listed in: Border_SrcTbl
; ================================================================================================================
; C: entry 8 of Border_SrcTbl (08:511F); C: entry 08 of Border_SrcTbl points here
Border08_Tiles::
    INCBIN "data/bank_34/Border08_Tiles.2bpp" ; $7440, 1536 bytes

; ================================================================================================================
; Border08_Map
; Game Boy Camera (international ROM), code not carried from the Japanese layer: Entry 8 of Border_SrcTbl
; (08:511F).
; -- cross-references, generated from the code --
; Listed in: Border_SrcTbl
; ================================================================================================================
; C: entry 8 of Border_SrcTbl (08:511F)
Border08_Map::
    db $00, $01, $02, $03, $01, $02, $03, $01
    db $02, $03, $01, $02, $03, $01, $02, $03
    db $01, $02, $03, $24, $04, $05, $06, $07
    db $08, $06, $07, $08, $06, $07, $08, $06
    db $07, $08, $06, $07, $08, $06, $25, $0d
    db $04, $0e, $01, $02, $03, $0f, $10, $11
    db $12, $13, $14, $15, $16, $17, $18, $02
    db $03, $01, $26, $0d, $19, $07, $08, $06
    db $07, $1a, $1b, $1c, $1d, $1e, $1f, $20
    db $21, $22, $23, $06, $07, $08, $06, $27
    db $09, $0a, $09, $0a, $0b, $0c, $0b, $0c
    db $04, $0d, $04, $0d, $09, $0a, $09, $0a
    db $0b, $0c, $0b, $0c, $04, $0d, $04, $0d
    db $09, $0a, $09, $0a, $0b, $0c, $0b, $0c
    db $04, $0d, $04, $0d, $09, $0a, $09, $0a
    db $0b, $0c, $0b, $0c, $04, $0d, $04, $0d
    db $09, $0a, $09, $0a, $0b, $0c, $0b, $0c

    ; padding
    ds $538, $00
