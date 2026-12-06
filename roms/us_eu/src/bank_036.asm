; Game Boy Camera (USA, Europe), bank $36. Written by tools/make_source.py from roms/us_eu/gbcam_us.sym and the tables of
; roms/us_eu/disasm/ (mgbdis + tools/sym_fix.py). The comment of a label is its tag (C / I / ?) and note; `; $XXXX` is the ROM address.


SECTION "ROM Bank $036", ROMX[$4000], BANK[$36]


; ================================================================================================================
; AlbumB_UnusedSlotA_Tiles
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 224 tiles (3584 bytes, INCBIN)
; Copied by: Photo_LoadImage_Far (to wPhotoImage, $0fb8 bytes)
; Shown on: mode $09 state $00 (Album viewer with the edit pages - init), mode $09 state $01 (Album viewer with
;     the edit pages - slider browse), mode $0A state $02 (VIEW album - setup), mode $0A state $03 (VIEW album -
;     slider browse), mode $0C state $02 (Photo grid then the photo with the pointer hand - setup), mode $0C state
;     $04 (Photo grid then the photo with the pointer hand - activate) (+ 57 more)
; Address taken by: Photo_GetSramAddress_Far
; ================================================================================================================
; C: slot-sized (4096 B) blank picture: all zero; the slot table 02:5218 starts at 36:6000 so this slot is never
; listed. L3 pass 2026-10-26: not reached by the 206 BGB replays; read in the organic runs of the core emulator
; (coverage/results/merged_state/cov.npz, first read in mode 1D); C: an operand ...
AlbumB_UnusedSlotA_Tiles::
    INCBIN "data/bank_36/AlbumB_UnusedSlotA_Tiles.2bpp" ; $4000, 3584 bytes

; ================================================================================================================
; AlbumB_UnusedSlotA_Thumb
; -- cross-references, generated from the code --
; Data: binary (256 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: blank thumbnail of the unused slot. L3 pass 2026-10-26: read in BGB in 6 replay(s) of the organic corpus, modes
; 18 (roms/jp_rev_a/experiments/l3_names/); L3 unref: no routine of this build names it
AlbumB_UnusedSlotA_Thumb::
    INCBIN "data/bank_36/AlbumB_UnusedSlotA_Thumb.bin" ; $4E00, 256 bytes

; ================================================================================================================
; AlbumB_UnusedSlotA_Footer
; -- cross-references, generated from the code --
; Data: binary (256 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; I: footer with the 'Magic' signature and checksum bytes (README 3.3); L3 unref: no routine of this build names it;
; evidence I (2026-11-02): the Japanese label AlbumB_UnusedSlotA_Footer (36:4F00) is I; that something is never used
; rests on the absence of evidence (the Japanese convention)
AlbumB_UnusedSlotA_Footer::
    INCBIN "data/bank_36/AlbumB_UnusedSlotA_Footer.bin" ; $4F00, 256 bytes

; ================================================================================================================
; AlbumB_UnusedSlotB_Tiles
; -- cross-references, generated from the code --
; Data: 2bpp tiles, 224 tiles (3584 bytes, INCBIN)
; Copied by: Photo_LoadImage_Far (to wPhotoImage, $0fb8 bytes)
; Shown on: mode $09 state $00 (Album viewer with the edit pages - init), mode $09 state $01 (Album viewer with
;     the edit pages - slider browse), mode $0A state $02 (VIEW album - setup), mode $0A state $03 (VIEW album -
;     slider browse), mode $0C state $02 (Photo grid then the photo with the pointer hand - setup), mode $0C state
;     $04 (Photo grid then the photo with the pointer hand - activate) (+ 58 more)
; Address taken by: Mode0F_CopyPieceToVram, Photo_GetSramAddress_Far
; ================================================================================================================
; C: blank picture; second slot before the table range. L3 pass 2026-10-26: read in BGB in 7 replay(s) of the organic
; corpus, modes 09 0F 1E (roms/jp_rev_a/experiments/l3_names/); C: an operand pointing here is paired by the port with
; a Japanese operand pointing to the Japanese block
AlbumB_UnusedSlotB_Tiles::
    INCBIN "data/bank_36/AlbumB_UnusedSlotB_Tiles.2bpp" ; $5000, 3584 bytes

; ================================================================================================================
; AlbumB_UnusedSlotB_Thumb
; -- cross-references, generated from the code --
; Data: binary (256 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: blank thumbnail. L3 pass 2026-10-26: read in BGB in 2 replay(s) of the organic corpus, modes 09 1E
; (roms/jp_rev_a/experiments/l3_names/); L3 unref: no routine of this build names it
AlbumB_UnusedSlotB_Thumb::
    INCBIN "data/bank_36/AlbumB_UnusedSlotB_Thumb.bin" ; $5E00, 256 bytes

; ================================================================================================================
; AlbumB_UnusedSlotB_Footer
; -- cross-references, generated from the code --
; Data: binary (256 bytes, INCBIN)
; No reference in the code (reached by fall-through, a computed jump, or not at all).
; ================================================================================================================
; C: footer with the 'Magic' signature. L3 pass 2026-10-26: read in BGB in 1 replay(s) of the organic corpus, modes 09
; (roms/jp_rev_a/experiments/l3_names/); L3 unref: no routine of this build names it
AlbumB_UnusedSlotB_Footer::
    INCBIN "data/bank_36/AlbumB_UnusedSlotB_Footer.bin" ; $5F00, 256 bytes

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
