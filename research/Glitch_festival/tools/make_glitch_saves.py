#!/usr/bin/env python3
"""Ready-to-play glitch saves from any Game Boy Camera / Pocket Camera save (128 KB .sav): one file per glitch of the festival.

  make_glitch_saves.py IN.sav OUTDIR

IN.sav must hold at least 2 photos (a real save or tools/jp/make_synthetic_unlocked_save.py). Every output passes the ROM's checks:
the changed bytes are written in both copies of their block and both checksums are recomputed (glitch_save.py). The input is never
modified. What each file does and the buttons that show it: research/Glitch_festival/HOW_TO_TRIGGER.md. Files written:

  01_border_12_albumB_frame.sav   photo 1 framed with the Album B frame, shown as FRAME No. 19
  01_border_13_frame_no20.sav     photo 1 with garbage frame No. 20 (the picker then walks No. 20 ... 255 with Right)
  01_border_77_glyph_digits.sav   garbage frame, the number drawn with pieces of the FRAME title
  01_border_80_wrap.sav           the real border 00 with a nonsense number
  02_vector_ghost_fill.sav        every free photo entry -> $40: the album fills up to 30 with ghosts of slot 1, the camera says it is full
  02_vector_all_slot1.sav         every entry -> $00: 30 copies of slot 1's photo (the other photos are hidden, not erased)
  02_vector_resurrect.sav         photo 1 listed twice: delete it, power off/on, and the hidden copy comes back as photo 1
  03_jump_albumB.sav              hot spot on photo 1 that jumps into an Album B stock picture
  03_jump_garbage.sav             hot spot on photo 1 that jumps to a garbage "photo"
  03_jump_wram_mode.sav           hot spot on photo 1 whose target is read from the game mode byte (photo 12 = slot of photo 13)
  03_effect_10_reset.sav          hot spot effect $10: the game resets to the title screen
  03_effect_11_crash.sav          hot spot effect $11: the CPU runs WRAM, the game freezes (hard crash)
  03_effect_13_hang.sav           hot spot effect $13: the transition never ends
  03_effect_20_mode3D.sav         hot spot effect $20: the game mode byte becomes $3D (no such mode)
  03_effect_2C_mode20.sav         hot spot effect $2C: the game mode byte becomes $20 (no such mode), garbled screen
  05_anim_border_12.sav           the animation plays inside the Album B frame
  05_anim_border_63_glyph.sav     animation with a garbage frame; the editor shows FRAME No. "?0" with a stray glyph
"""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
import glitch_save as GS
import run_vector as RV


def photo_slot(rn, k):                       # physical slot (1-30) holding photo number k after the boot renumbering, or None
    return rn.index(k) + 1 if k in rn else None


def main(inp, outdir):
    base = bytearray(open(inp, 'rb').read())
    assert len(base) == 0x20000, 'a 128 KB camera save is expected'
    vec = list(base[0x11B2:0x11D0]); rn, cnt = RV.renumber(vec)
    p1, p2 = photo_slot(rn, 0), photo_slot(rn, 1)
    if p1 is None or p2 is None: sys.exit('the save needs at least 2 photos')
    os.makedirs(outdir, exist_ok=True); made = []

    def save(name, b):
        open(os.path.join(outdir, name), 'wb').write(bytes(b)); made.append(name)

    for v, name in ((0x12, 'albumB_frame'), (0x13, 'frame_no20'), (0x77, 'glyph_digits'), (0x80, 'wrap')):   # 01: photo 1's border
        b = bytearray(base); GS.set_tag_byte(b, p1, 0x54, v); save('01_border_%02X_%s.sav' % (v, name), b)

    b = bytearray(base); GS.set_vector(b, [0x40 if x == 0xFF else x for x in vec]); save('02_vector_ghost_fill.sav', b)
    b = bytearray(base); GS.set_vector(b, [0x00] * 30); save('02_vector_all_slot1.sav', b)
    free = [i for i, x in enumerate(vec) if x == 0xFF]
    dup = free[0] if free else p2 - 1                            # a free entry (or photo 2's) gets photo 1's raw number
    v2 = list(vec); v2[dup] = vec[p1 - 1]
    b = bytearray(base); GS.set_vector(b, v2); save('02_vector_resurrect.sav', b)

    # 03: hot spot 0 of photo 1 at (8, 7) = where the pointer starts in the hot-spot viewer
    junk = free[0] if free else p2 - 1                           # a vector entry made $25 = Album B photo 8; the jump names its slot
    v3 = list(vec); v3[junk] = 0x25
    b = bytearray(base); GS.set_vector(b, v3); GS.set_hotspot(b, p1, effect=0, jump=junk); save('03_jump_albumB.sav', b)
    b = bytearray(base); GS.set_hotspot(b, p1, effect=0, jump=0x80); save('03_jump_garbage.sav', b)
    b = bytearray(base); GS.set_hotspot(b, p1, effect=0, jump=0x6B); save('03_jump_wram_mode.sav', b)
    for e, name in ((0x10, 'reset'), (0x11, 'crash'), (0x13, 'hang'), (0x20, 'mode3D'), (0x2C, 'mode20')):
        b = bytearray(base); GS.set_hotspot(b, p1, effect=e, jump=p2 - 1); save('03_effect_%02X_%s.sav' % (e, name), b)

    for v, name in ((0x12, ''), (0x63, '_glyph')):              # 05: animation border, with photos 1-4 (or what exists) as the list
        b = bytearray(base)
        n = min(4, cnt)
        for i in range(47): GS.set_settings_byte(b, 0x1000 + i, i if i < n else 0xFE)
        GS.set_settings_byte(b, 0x1060, v); save('05_anim_border_%02X%s.sav' % (v, name), b)

    import sram_analyze as S                                     # every block is as valid as in the input (none made worse)
    st0 = S.status(base)
    def flat(st): return [st['settings'], st['vector']] + list(st['tags'])
    for f in made:
        st = S.status(bytearray(open(os.path.join(outdir, f), 'rb').read()))
        worse = [i for i, (a, b) in enumerate(zip(flat(st0), flat(st))) if sum(b) < sum(a)]
        print('%-34s %s' % (f, 'valid' if not worse else 'CHECK blocks %s' % worse))


if __name__ == '__main__':
    main(*sys.argv[1:3])
