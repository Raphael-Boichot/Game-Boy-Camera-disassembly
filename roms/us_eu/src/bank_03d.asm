; Game Boy Camera (USA, Europe), bank $3D. Written by tools/make_source.py from roms/us_eu/gbcam_us.sym and the tables of
; roms/us_eu/disasm/ (mgbdis + tools/sym_fix.py). The comment of a label is its tag (C / I / ?) and note; `; $XXXX` is the ROM address.


SECTION "ROM Bank $03d", ROMX[$4000], BANK[$3d]


; ================================================================================================================
; AlbumB_Photo27_Tiles
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 224 tiles (3584 bytes, INCBIN)
; Shown on: mode $09 state $00 (Album viewer with the edit pages - init), mode $09 state $01 (Album viewer with
;     the edit pages - slider browse), mode $09 state $0B (Album viewer with the edit pages - comment init), mode
;     $0A state $02 (VIEW album - setup), mode $0A state $03 (VIEW album - slider browse), mode $0A state $0D
;     (VIEW album - comment init) (+ 47 more)
; Listed in: AlbumB_SlotTbl
; ================================================================================================================
; C: 128x112 picture, 14 x 16 tiles; C: slot 27 of AlbumB_SlotTbl points here (thumbnail +$E00, footer +$F00); the
; picture may differ, the role holds
AlbumB_Photo27_Tiles::
    INCBIN "data/bank_3d/AlbumB_Photo27_Tiles.2bpp" ; $4000, 3584 bytes

; ================================================================================================================
; AlbumB_Photo27_Thumb
; -- cross-references, generated from the code --
; Data: binary (256 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: 32x28 thumbnail; C: slot 27 of AlbumB_SlotTbl points here (thumbnail +$E00, footer +$F00); the picture may
; differ, the role holds
AlbumB_Photo27_Thumb::
    INCBIN "data/bank_3d/AlbumB_Photo27_Thumb.bin" ; $4E00, 256 bytes

; ================================================================================================================
; AlbumB_Photo27_Footer
; -- cross-references, generated from the code --
; Data: binary (256 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: metadata footer (README 3.3); C: slot 27 of AlbumB_SlotTbl points here (thumbnail +$E00, footer +$F00); the
; picture may differ, the role holds
AlbumB_Photo27_Footer::
    INCBIN "data/bank_3d/AlbumB_Photo27_Footer.bin" ; $4F00, 256 bytes

; ================================================================================================================
; AlbumB_Photo28_Tiles
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 224 tiles (3584 bytes, INCBIN)
; Shown on: mode $09 state $00 (Album viewer with the edit pages - init), mode $09 state $01 (Album viewer with
;     the edit pages - slider browse), mode $09 state $0B (Album viewer with the edit pages - comment init), mode
;     $0A state $02 (VIEW album - setup), mode $0A state $03 (VIEW album - slider browse), mode $0A state $0D
;     (VIEW album - comment init) (+ 47 more)
; Listed in: AlbumB_SlotTbl
; ================================================================================================================
; C: 128x112 picture, 14 x 16 tiles; C: slot 28 of AlbumB_SlotTbl points here (thumbnail +$E00, footer +$F00); the
; picture may differ, the role holds
AlbumB_Photo28_Tiles::
    INCBIN "data/bank_3d/AlbumB_Photo28_Tiles.2bpp" ; $5000, 3584 bytes

; ================================================================================================================
; AlbumB_Photo28_Thumb
; -- cross-references, generated from the code --
; Data: binary (256 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: 32x28 thumbnail; C: slot 28 of AlbumB_SlotTbl points here (thumbnail +$E00, footer +$F00); the picture may
; differ, the role holds
AlbumB_Photo28_Thumb::
    INCBIN "data/bank_3d/AlbumB_Photo28_Thumb.bin" ; $5E00, 256 bytes

; ================================================================================================================
; AlbumB_Photo28_Footer
; -- cross-references, generated from the code --
; Data: binary (256 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: metadata footer (README 3.3); C: slot 28 of AlbumB_SlotTbl points here (thumbnail +$E00, footer +$F00); the
; picture may differ, the role holds
AlbumB_Photo28_Footer::
    INCBIN "data/bank_3d/AlbumB_Photo28_Footer.bin" ; $5F00, 256 bytes

; ================================================================================================================
; AlbumB_Photo29_Tiles
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 224 tiles (3584 bytes, INCBIN)
; Shown on: mode $09 state $00 (Album viewer with the edit pages - init), mode $09 state $01 (Album viewer with
;     the edit pages - slider browse), mode $09 state $0B (Album viewer with the edit pages - comment init), mode
;     $0A state $02 (VIEW album - setup), mode $0A state $03 (VIEW album - slider browse), mode $0A state $0D
;     (VIEW album - comment init) (+ 47 more)
; Listed in: AlbumB_SlotTbl
; ================================================================================================================
; C: 128x112 picture, 14 x 16 tiles; C: slot 29 of AlbumB_SlotTbl points here (thumbnail +$E00, footer +$F00); the
; picture may differ, the role holds
AlbumB_Photo29_Tiles::
    INCBIN "data/bank_3d/AlbumB_Photo29_Tiles.2bpp" ; $6000, 3584 bytes

; ================================================================================================================
; AlbumB_Photo29_Thumb
; -- cross-references, generated from the code --
; Data: binary (256 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: 32x28 thumbnail; C: slot 29 of AlbumB_SlotTbl points here (thumbnail +$E00, footer +$F00); the picture may
; differ, the role holds
AlbumB_Photo29_Thumb::
    INCBIN "data/bank_3d/AlbumB_Photo29_Thumb.bin" ; $6E00, 256 bytes

; ================================================================================================================
; AlbumB_Photo29_Footer
; -- cross-references, generated from the code --
; Data: binary (256 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: metadata footer (README 3.3); C: slot 29 of AlbumB_SlotTbl points here (thumbnail +$E00, footer +$F00); the
; picture may differ, the role holds
AlbumB_Photo29_Footer::
    INCBIN "data/bank_3d/AlbumB_Photo29_Footer.bin" ; $6F00, 256 bytes

; ================================================================================================================
; AlbumB_Photo30_Tiles
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 224 tiles (3584 bytes, INCBIN)
; Shown on: mode $09 state $00 (Album viewer with the edit pages - init), mode $09 state $01 (Album viewer with
;     the edit pages - slider browse), mode $09 state $0B (Album viewer with the edit pages - comment init), mode
;     $0A state $02 (VIEW album - setup), mode $0A state $03 (VIEW album - slider browse), mode $0A state $0D
;     (VIEW album - comment init) (+ 47 more)
; Listed in: AlbumB_SlotTbl
; ================================================================================================================
; C: 128x112 picture, 14 x 16 tiles; C: slot 30 of AlbumB_SlotTbl points here (thumbnail +$E00, footer +$F00); the
; picture may differ, the role holds
AlbumB_Photo30_Tiles::
    INCBIN "data/bank_3d/AlbumB_Photo30_Tiles.2bpp" ; $7000, 3584 bytes

; ================================================================================================================
; AlbumB_Photo30_Thumb
; -- cross-references, generated from the code --
; Data: binary (256 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: 32x28 thumbnail; C: slot 30 of AlbumB_SlotTbl points here (thumbnail +$E00, footer +$F00); the picture may
; differ, the role holds
AlbumB_Photo30_Thumb::
    INCBIN "data/bank_3d/AlbumB_Photo30_Thumb.bin" ; $7E00, 256 bytes

; ================================================================================================================
; AlbumB_Photo30_Footer
; -- cross-references, generated from the code --
; Data: binary (256 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: metadata footer (README 3.3); C: slot 30 of AlbumB_SlotTbl points here (thumbnail +$E00, footer +$F00); the
; picture may differ, the role holds
AlbumB_Photo30_Footer::
    INCBIN "data/bank_3d/AlbumB_Photo30_Footer.bin" ; $7F00, 256 bytes
