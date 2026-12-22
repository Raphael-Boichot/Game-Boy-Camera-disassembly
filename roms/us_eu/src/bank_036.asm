; Game Boy Camera (USA, Europe), bank $36. Written by tools/make_source.py from roms/us_eu/gbcam_us.sym and the tables of
; roms/us_eu/disasm/ (mgbdis + tools/sym_fix.py). The comment of a label is its tag (C / I / ?) and note; `; $XXXX` is the ROM address.


SECTION "ROM Bank $036", ROMX[$4000], BANK[$36]


; ================================================================================================================
; AlbumB_LockedPicture_Tiles
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 224 tiles (3584 bytes, INCBIN)
; Copied by: Photo_LoadImage_Far (to wPhotoImage, $0fb8 bytes)
; Shown on: mode $09 state $00 (Album viewer with the edit pages - init), mode $09 state $01 (Album viewer with
;     the edit pages - slider browse), mode $0A state $02 (VIEW album - setup), mode $0A state $03 (VIEW album -
;     slider browse), mode $0C state $02 (Photo grid then the photo with the pointer hand - setup), mode $0C state
;     $04 (Photo grid then the photo with the pointer hand - activate) (+ 57 more)
; Address taken by: Photo_GetSramAddress_Far
; ================================================================================================================
; C: the picture shown for a locked Album B picture: the "?" on white, 128 x 112; Photo_LoadImage_Far (02:4CD2) and
; Photo_GetSramAddress_Far (02:51FF) use it when AlbumB_CheckGate refuses
AlbumB_LockedPicture_Tiles::
    INCBIN "data/bank_36/AlbumB_LockedPicture_Tiles.2bpp" ; $4000, 3584 bytes

; ================================================================================================================
; AlbumB_LockedPicture_Thumb
; -- cross-references, generated from the code --
; Data: binary (256 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: thumbnail of the locked picture (the "?"), read with it by the photo loaders
AlbumB_LockedPicture_Thumb::
    INCBIN "data/bank_36/AlbumB_LockedPicture_Thumb.bin" ; $4E00, 256 bytes

; ================================================================================================================
; AlbumB_LockedPicture_Footer
; -- cross-references, generated from the code --
; Data: binary (256 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: footer of the locked picture, with the 'Magic' signature and checksum bytes (docs §3.3): the copy of $FB8 bytes
; at 02:4CD2 takes its first 184 bytes
AlbumB_LockedPicture_Footer::
    INCBIN "data/bank_36/AlbumB_LockedPicture_Footer.bin" ; $4F00, 256 bytes

; ================================================================================================================
; AlbumB_EmptyPicture_Tiles
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 224 tiles (3584 bytes, INCBIN)
; Copied by: Photo_LoadImage_Far (to wPhotoImage, $0fb8 bytes)
; Shown on: mode $09 state $00 (Album viewer with the edit pages - init), mode $09 state $01 (Album viewer with
;     the edit pages - slider browse), mode $0A state $02 (VIEW album - setup), mode $0A state $03 (VIEW album -
;     slider browse), mode $0C state $02 (Photo grid then the photo with the pointer hand - setup), mode $0C state
;     $04 (Photo grid then the photo with the pointer hand - activate) (+ 58 more)
; Address taken by: Mode0F_CopyPieceToVram, Photo_GetSramAddress_Far
; ================================================================================================================
; C: the picture shown for an empty photo place (numbers from the photo count to 29): "Blank" on white, 128 x 112;
; Photo_LoadImage_Far (02:4CB6), Photo_GetSramAddress_Far (02:51EC) and the wipe of the erase screen (mode $0F) use it
AlbumB_EmptyPicture_Tiles::
    INCBIN "data/bank_36/AlbumB_EmptyPicture_Tiles.2bpp" ; $5000, 3584 bytes

; ================================================================================================================
; AlbumB_EmptyPicture_Thumb
; -- cross-references, generated from the code --
; Data: binary (256 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: thumbnail of the empty picture ("Blank"), read with it by the photo loaders
AlbumB_EmptyPicture_Thumb::
    INCBIN "data/bank_36/AlbumB_EmptyPicture_Thumb.bin" ; $5E00, 256 bytes

; ================================================================================================================
; AlbumB_EmptyPicture_Footer
; -- cross-references, generated from the code --
; Data: binary (256 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: footer of the empty picture, with the 'Magic' signature: the copy of $FB8 bytes at 02:4CB6 takes its first 184
; bytes
AlbumB_EmptyPicture_Footer::
    INCBIN "data/bank_36/AlbumB_EmptyPicture_Footer.bin" ; $5F00, 256 bytes

; ================================================================================================================
; AlbumB_Photo01_Tiles
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 224 tiles (3584 bytes, INCBIN)
; Shown on: mode $09 state $00 (Album viewer with the edit pages - init), mode $09 state $01 (Album viewer with
;     the edit pages - slider browse), mode $09 state $0B (Album viewer with the edit pages - comment init), mode
;     $0A state $02 (VIEW album - setup), mode $0A state $03 (VIEW album - slider browse), mode $0A state $0D
;     (VIEW album - comment init) (+ 47 more)
; Listed in: AlbumB_SlotTbl
; ================================================================================================================
; C: 128x112 picture, 14 x 16 tiles
AlbumB_Photo01_Tiles::
    INCBIN "data/bank_36/AlbumB_Photo01_Tiles.2bpp" ; $6000, 3584 bytes

; ================================================================================================================
; AlbumB_Photo01_Thumb
; -- cross-references, generated from the code --
; Data: binary (256 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: 32x28 thumbnail
AlbumB_Photo01_Thumb::
    INCBIN "data/bank_36/AlbumB_Photo01_Thumb.bin" ; $6E00, 256 bytes

; ================================================================================================================
; AlbumB_Photo01_Footer
; -- cross-references, generated from the code --
; Data: binary (256 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: metadata footer (README 3.3); C: slot 01 of AlbumB_SlotTbl points here (thumbnail +$E00, footer +$F00); the
; picture may differ, the role holds
AlbumB_Photo01_Footer::
    INCBIN "data/bank_36/AlbumB_Photo01_Footer.bin" ; $6F00, 256 bytes

; ================================================================================================================
; AlbumB_Photo02_Tiles
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 224 tiles (3584 bytes, INCBIN)
; Shown on: mode $09 state $00 (Album viewer with the edit pages - init), mode $09 state $01 (Album viewer with
;     the edit pages - slider browse), mode $09 state $0B (Album viewer with the edit pages - comment init), mode
;     $0A state $02 (VIEW album - setup), mode $0A state $03 (VIEW album - slider browse), mode $0A state $0D
;     (VIEW album - comment init) (+ 47 more)
; Listed in: AlbumB_SlotTbl
; ================================================================================================================
; C: 128x112 picture, 14 x 16 tiles
AlbumB_Photo02_Tiles::
    INCBIN "data/bank_36/AlbumB_Photo02_Tiles.2bpp" ; $7000, 3584 bytes

; ================================================================================================================
; AlbumB_Photo02_Thumb
; -- cross-references, generated from the code --
; Data: binary (256 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: 32x28 thumbnail
AlbumB_Photo02_Thumb::
    INCBIN "data/bank_36/AlbumB_Photo02_Thumb.bin" ; $7E00, 256 bytes

; ================================================================================================================
; AlbumB_Photo02_Footer
; -- cross-references, generated from the code --
; Data: binary (256 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: metadata footer (README 3.3); C: slot 02 of AlbumB_SlotTbl points here (thumbnail +$E00, footer +$F00); the
; picture may differ, the role holds
AlbumB_Photo02_Footer::
    INCBIN "data/bank_36/AlbumB_Photo02_Footer.bin" ; $7F00, 256 bytes
