; Game Boy Camera (USA, Europe), bank $39. Written by tools/make_source.py from roms/us_eu/gbcam_us.sym and the tables of
; roms/us_eu/disasm/ (mgbdis + tools/sym_fix.py). The comment of a label is its tag (C / I / ?) and note; `; $XXXX` is the ROM address.


SECTION "ROM Bank $039", ROMX[$4000], BANK[$39]


; ================================================================================================================
; AlbumB_Photo11_Tiles
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 224 tiles (3584 bytes, INCBIN)
; Shown on: mode $09 state $00 (Album viewer with the edit pages - init), mode $09 state $01 (Album viewer with
;     the edit pages - slider browse), mode $09 state $0B (Album viewer with the edit pages - comment init), mode
;     $0A state $02 (VIEW album - setup), mode $0A state $03 (VIEW album - slider browse), mode $0A state $0D
;     (VIEW album - comment init) (+ 47 more)
; Listed in: AlbumB_SlotTbl
; ================================================================================================================
; C: 128x112 picture, 14 x 16 tiles; C: slot 11 of AlbumB_SlotTbl points here (thumbnail +$E00, footer +$F00); the
; picture may differ, the role holds
AlbumB_Photo11_Tiles::
    INCBIN "data/bank_39/AlbumB_Photo11_Tiles.2bpp" ; $4000, 3584 bytes

; ================================================================================================================
; AlbumB_Photo11_Thumb
; -- cross-references, generated from the code --
; Data: binary (256 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: 32x28 thumbnail; entry 11 of AlbumB_SlotTbl (02:5263)
AlbumB_Photo11_Thumb::
    INCBIN "data/bank_39/AlbumB_Photo11_Thumb.bin" ; $4E00, 256 bytes

; ================================================================================================================
; AlbumB_Photo11_Footer
; -- cross-references, generated from the code --
; Data: binary (256 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: metadata footer (README 3.3); entry 11 of AlbumB_SlotTbl (02:5263)
AlbumB_Photo11_Footer::
    INCBIN "data/bank_39/AlbumB_Photo11_Footer.bin" ; $4F00, 256 bytes

; ================================================================================================================
; AlbumB_Photo12_Tiles
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 224 tiles (3584 bytes, INCBIN)
; Shown on: mode $09 state $00 (Album viewer with the edit pages - init), mode $09 state $01 (Album viewer with
;     the edit pages - slider browse), mode $09 state $0B (Album viewer with the edit pages - comment init), mode
;     $0A state $02 (VIEW album - setup), mode $0A state $03 (VIEW album - slider browse), mode $0A state $0D
;     (VIEW album - comment init) (+ 47 more)
; Listed in: AlbumB_SlotTbl
; ================================================================================================================
; C: 128x112 picture, 14 x 16 tiles; entry 12 of AlbumB_SlotTbl (02:5263); the picture is the Japanese album B picture
; 14
AlbumB_Photo12_Tiles::
    INCBIN "data/bank_39/AlbumB_Photo12_Tiles.2bpp" ; $5000, 3584 bytes

; ================================================================================================================
; AlbumB_Photo12_Thumb
; -- cross-references, generated from the code --
; Data: binary (256 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: 32x28 thumbnail; entry 12 of AlbumB_SlotTbl (02:5263)
AlbumB_Photo12_Thumb::
    INCBIN "data/bank_39/AlbumB_Photo12_Thumb.bin" ; $5E00, 256 bytes

; ================================================================================================================
; AlbumB_Photo12_Footer
; -- cross-references, generated from the code --
; Data: binary (256 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: metadata footer (README 3.3); entry 12 of AlbumB_SlotTbl (02:5263)
AlbumB_Photo12_Footer::
    INCBIN "data/bank_39/AlbumB_Photo12_Footer.bin" ; $5F00, 256 bytes

; ================================================================================================================
; AlbumB_Photo13_Tiles
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 224 tiles (3584 bytes, INCBIN)
; Shown on: mode $09 state $00 (Album viewer with the edit pages - init), mode $09 state $01 (Album viewer with
;     the edit pages - slider browse), mode $09 state $0B (Album viewer with the edit pages - comment init), mode
;     $0A state $02 (VIEW album - setup), mode $0A state $03 (VIEW album - slider browse), mode $0A state $0D
;     (VIEW album - comment init) (+ 47 more)
; Listed in: AlbumB_SlotTbl
; ================================================================================================================
; C: 128x112 picture, 14 x 16 tiles; entry 13 of AlbumB_SlotTbl (02:5263); a picture of this build (no Japanese album
; B picture has these bytes)
AlbumB_Photo13_Tiles::
    INCBIN "data/bank_39/AlbumB_Photo13_Tiles.2bpp" ; $6000, 3584 bytes

; ================================================================================================================
; AlbumB_Photo13_Thumb
; -- cross-references, generated from the code --
; Data: binary (256 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: 32x28 thumbnail; entry 13 of AlbumB_SlotTbl (02:5263)
AlbumB_Photo13_Thumb::
    INCBIN "data/bank_39/AlbumB_Photo13_Thumb.bin" ; $6E00, 256 bytes

; ================================================================================================================
; AlbumB_Photo13_Footer
; -- cross-references, generated from the code --
; Data: binary (256 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: metadata footer (README 3.3); entry 13 of AlbumB_SlotTbl (02:5263)
AlbumB_Photo13_Footer::
    INCBIN "data/bank_39/AlbumB_Photo13_Footer.bin" ; $6F00, 256 bytes

; ================================================================================================================
; AlbumB_Photo14_Tiles
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 224 tiles (3584 bytes, INCBIN)
; Shown on: mode $09 state $00 (Album viewer with the edit pages - init), mode $09 state $01 (Album viewer with
;     the edit pages - slider browse), mode $09 state $0B (Album viewer with the edit pages - comment init), mode
;     $0A state $02 (VIEW album - setup), mode $0A state $03 (VIEW album - slider browse), mode $0A state $0D
;     (VIEW album - comment init) (+ 47 more)
; Listed in: AlbumB_SlotTbl
; ================================================================================================================
; C: 128x112 picture, 14 x 16 tiles; entry 14 of AlbumB_SlotTbl (02:5263); a picture of this build (no Japanese album
; B picture has these bytes)
AlbumB_Photo14_Tiles::
    INCBIN "data/bank_39/AlbumB_Photo14_Tiles.2bpp" ; $7000, 3584 bytes

; ================================================================================================================
; AlbumB_Photo14_Thumb
; -- cross-references, generated from the code --
; Data: binary (256 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: 32x28 thumbnail; entry 14 of AlbumB_SlotTbl (02:5263)
AlbumB_Photo14_Thumb::
    INCBIN "data/bank_39/AlbumB_Photo14_Thumb.bin" ; $7E00, 256 bytes

; ================================================================================================================
; AlbumB_Photo14_Footer
; -- cross-references, generated from the code --
; Data: binary (256 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: metadata footer (README 3.3); entry 14 of AlbumB_SlotTbl (02:5263)
AlbumB_Photo14_Footer::
    INCBIN "data/bank_39/AlbumB_Photo14_Footer.bin" ; $7F00, 256 bytes
