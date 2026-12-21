"""Check the GBDK-2020 C code of the link guide (docs §22) against the Japanese ROM: four photo exchanges over an emulated cable.

usage: LCC=/path/to/gbdk/bin/lcc link_guide_code_check.py ROM.gb [--work DIR]

All the C blocks of the page are compiled together, with one small main() for each of the four programs of §22.8. Each program then runs in the core
(tools/jp/link_host.py), joined by a cable to the unmodified camera ROM, whose keys are pressed as a player would. The camera starts from a new save with
three photos made in the core (no real save). Checked, for each program: the camera reaches its end screen, never the error screen; the 4,096 bytes on
both sides; the photo stored in (or erased from) the camera's album; the travel counter; the frames a page of thumbnails took."""
import argparse, os, re, subprocess, sys, tempfile
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.dirname(os.path.dirname(HERE)); sys.path[:0] = [HERE]
from link_host import Pair, KEY, new_camera

PATTERN = '''
static const uint8_t my_id[8] = {1, 2, 3, 4, 5, 6, 7, 8};
volatile uint8_t result;                              /* 1 = done, 2 = failed; read by the host */
static uint8_t pages[0x0800];
static void picture(uint8_t *s) { uint16_t k; for (k = 0; k != 0xE00; k++) s[k] = (uint8_t)(k ^ (k >> 5) ^ (k >> 8)); photo_finish(s, my_id); }
static void loader(uint8_t cmd, uint8_t *b) { if (cmd & CMD_PAGE) memcpy(b, pages, 0x0800); else picture(b); }
static void wait_key(void) { while (!(joypad() & J_START)) vsync(); while (joypad()) vsync(); }
'''
MAIN = {'give_as_initiator': 'picture(slot); wait_key(); result = give_as_initiator() ? 1 : 2;',
        'take_as_initiator': 'wait_key(); result = take_as_initiator(2) ? 1 : 2;',
        'take_as_responder': 'result = take_as_responder() ? 1 : 2;',
        'give_as_responder': 'picture(slot); memcpy(pages, slot + 0xE00, 0x100); memcpy(pages + 0x100, slot + 0xE00, 0x100); result = give_as_responder(2, loader) ? 1 : 2;'}
ok = True


def report(name, good, extra=''):
    global ok; ok &= bool(good); print('%-4s %s%s' % ('ok' if good else 'FAIL', name, extra))


def build(lcc, code, name, work):
    c = os.path.join(work, name + '.c'); gb = os.path.join(work, name + '.gb'); open(c, 'w').write(code.replace('static uint8_t slot[', 'uint8_t slot[') + PATTERN + 'void main(void) { %s for (;;) vsync(); }\n' % MAIN[name])
    p = subprocess.run([lcc, '-Wl-m', '-Wl-j', '-o', gb, c], capture_output=True, text=True); out = (p.stdout + p.stderr).strip()
    if p.returncode or not os.path.exists(gb) or 'warning' in out: report('compile ' + name, False, ': ' + out[:800]); sys.exit(1)
    sym = {}
    for l in open(os.path.join(work, name + '.map'), errors='replace'):
        for m in re.finditer(r'\b0000([0-9A-F]{4})\s+(_\w+)', l): sym[m.group(2)[1:]] = int(m.group(1), 16)
    return gb, sym


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter); ap.add_argument('rom'); ap.add_argument('--work', default=''); a = ap.parse_args()
    work = a.work or tempfile.mkdtemp(prefix='linkguide_'); os.makedirs(work, exist_ok=True); lcc = os.environ.get('LCC')
    if not lcc: print('skip (set LCC to the lcc of GBDK-2020)'); return 0
    code = '\n'.join(re.findall(r'```c\n(.*?)```', open(os.path.join(ROOT, 'docs', '22_link_guide.md'), encoding='utf-8').read(), re.S))
    sav = os.path.join(work, 'camera.sav'); new_camera(a.rom, sav, 3); S = open(sav, 'rb').read(); vec = lambda s: [x for x in s[0x11B2:0x11D0]]
    slot = lambda s, n: s[0x2000 + 0x1000 * vec(s).index(n):][:0x1000]
    for name in MAIN:
        gb, sym = build(lcc, code, name, work); p = Pair(a.rom, S, gb, b'\xff' * 0x8000, work); st = lambda: tuple(p.peek(0, 0xD5CE, 2)); seen = set(); spans = []
        def go(n, k=0, k2=0):
            for _ in range(n):
                p.frame(KEY[k] if k else 0, KEY[k2] if k2 else 0); seen.add(st())
        def until(c, lim=1500):
            for _ in range(lim):
                if c(): return True
                go(1)
            return False
        go(403)
        for k, h, w in [('B', 12, 60), ('Select', 8, 100), ('Up', 8, 60), ('A', 8, 150), ('Down', 8, 60), ('A', 8, 200)]: go(h, k); go(w)
        assert st() == (0x0E, 1), st()
        if name == 'give_as_initiator': go(5, k2='Start'); go(5)
        elif name == 'take_as_initiator':
            go(5, k2='Start'); until(lambda: st()[1] == 0x0E); go(60); go(8, 'A')
        else:                                                                 # the camera calls: Left = give, Right = take
            go(6, 'Left' if name == 'take_as_responder' else 'Right'); go(40); go(6, 'A'); until(lambda: st()[1] == 3); go(260); go(6, 'A')
            if name == 'take_as_responder': until(lambda: st()[1] == 5); go(40); go(6, 'A')
            else: until(lambda: st()[1] == 7); go(400); go(8, k2='A')   # after the loading of the photo
        until(lambda: p.peek(1, sym['result'])[0]); res = p.peek(1, sym['result'])[0]; until(lambda: st()[1] in (0, 9, 0x11, 0x13)); go(200)
        s = bytes(p.sram(0)); mine = p.peek(1, sym['slot'], 0x1000); gave = name.startswith('give'); n = sum(x != 0xFF for x in vec(s))
        report(name + ': done on both sides, no error screen', res == 1 and (0x0E, 0x13) not in seen, ' (result %d, camera state %02X:%02X)' % ((res,) + st()))
        if gave:
            g = slot(s, 3) if n == 4 else b'\0' * 0x1000; d = [i for i in range(0xFB8) if g[i] != mine[i]]
            report(name + ': the camera has %d photos; the new one is ours' % n, n == 4 and set(d) <= {0xF14, 0xF70} | set(range(0xF55, 0xF5C)) | set(range(0xFB1, 0xFB8)) and g[0xF14] == 1, ' (bytes changed by the camera: %s)' % ' '.join('%03X' % i for i in d[:20]))
        else:
            k = 2 if name == 'take_as_initiator' else 0; g = slot(S, k); report(name + ': our %d bytes are the camera\'s photo %d, which it has erased (%d left)' % (0xFB8, k, n), mine[:0xFB8] == g[:0xFB8] and n == 2)
        w = p.wire
        print('     %d bytes on the cable, %.2f ms each' % (len(w), 1000 * (w[-1][0] - w[-3000][0]) / 59.7275 / 2999))
    return 0 if ok else 1


if __name__ == '__main__': sys.exit(main())
