#!/usr/bin/env python3
"""One picture through the five register sets of the retail ROM and of Hello Kitty, in the core's sensor model (docs §19.9, §19.12).

  tools/jp/sensor_scene_sheet.py IMAGE --rom pocketcamera_jp.gb --rom-kitty pocketcamera_kitty.gb
        [--out sensor/scene_register_sets.png] [--setpoint-high 72]

The picture (any size, any colour) is turned to grey, cropped to a square, resized to 128 x 128 and used as the reflectance of the scene
(2-92 %): `gbcov.face_lux` gives the light at the sensor face behind the lens. Each ROM starts on a factory-calibrated save (the vector of
tools/jp/dither_table_lux.py) in a uniform room light (300 lx, LED), so that its power-on calibration is the ordinary one, then the keys
open the shooting screen, the scene becomes the picture at one of five lights (30,000 and 5,000 lx daylight, 300, 20 and 2 lx LED: one
light per register set) and the ROM runs its own auto-exposure for 1,500 frames. The result is the ROM's capture buffer (SRAM bank 0,
lines 8-119, decoded from the tiles), with the registers of the last capture (reg 1, reg 7, reg 0, C, the first matrix byte, which
tells the anchor table: 0x89 = High Light, 0x8C = Low Light at CONTRAST row 8). `--setpoint-high N` writes N to the BRIGHTNESS setpoint
(`wCamBrightnessSetpoint`, 0xD59A, default 84) of the retail ROM's High Light pictures only, for display (72 = one BRIGHTNESS step
brighter); the run records it. Out: the sheet (one strip per ROM, red border on the Hello Kitty pictures whose table differs from the
retail one) and a CSV beside it with the registers of every picture (and C at the default setpoint 84, before the display setpoint).

What the model leaves out (I): the real gain noise (one small Gaussian term only), the vertical stripes and the vignetting.
"""
import argparse, csv, os, subprocess, sys
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.dirname(os.path.dirname(HERE))
LIGHTS = [(0, 30000, 'daylight'), (1, 5000, 'daylight'), (2, 300, 'led'), (3, 20, 'led'), (4, 2, 'led')]
MODES = {0x20: 'H-edge', 0xE0: '2-D edge', 0x00: 'positive'}   # reg 1 bits 7-5: N, VH
TABLE = {0x89: 'High Light', 0x8C: 'Low Light'}
PAL = np.array([255, 170, 85, 0], np.uint8)

def scene_grey(path):
    from PIL import Image
    im = Image.open(path).convert('L'); w, h = im.size; s = min(w, h)
    return im.crop(((w - s) // 2, (h - s) // 2, (w - s) // 2 + s, (h - s) // 2 + s)).resize((128, 128), Image.LANCZOS)

def factory_sram(v=0x7C):
    s = bytearray(b'\xaa' * 0x20000); vec = bytes([v] * 12); x = 0
    for c in vec: x ^= c
    rec = vec + bytes([(sum(vec) + 0x0D) & 0xFF, (x + 0x23) & 0xFF])
    s[0x4FF0:0x5000] = b'\x1b\x13' + rec; s[0x11FF2:0x12000] = rec
    return bytes(s)

def decode(buf):                                   # 14 x 16 tiles of 2 bit planes -> 112 x 128 pixel values 0-3 (3 = black)
    t = np.frombuffer(bytes(buf), np.uint8).reshape(14, 16, 8, 2)
    bits = np.unpackbits(t, axis=3, bitorder='big').reshape(14, 16, 8, 2, 8)
    v = bits[:, :, :, 0, :] | (bits[:, :, :, 1, :] << 1)
    return v.transpose(0, 2, 1, 3).reshape(112, 128)

def worker(image, kitty, lux, light, setpoint, out):
    sys.path.insert(0, HERE); import lib; from lib import g
    refl = np.asarray(scene_grey(image), np.float32) / 255.0 * 0.9 + 0.02
    scene = g.face_lux(lux * np.ones((128, 128), np.float32), reflectance=refl, light=light)
    g.set_organic(0); g.reset(factory_sram()); g.L.gb_attach_printer(0); g.cam_light(300, 'led'); g.run(500)
    for w in ((200, 400) if kitty else (300, 200, 300)): g.keys(g.A); g.run(4); g.keys(0); g.run(w)
    g.cam_scene(scene)
    if setpoint: g.poke(0xD59A, setpoint)
    g.cam_log_clear(); g.run(1500)
    log = g.cam_log()
    if not len(log): sys.exit('no capture: the keys did not reach the shooting screen')
    r1, r7, r0, c1, c0, m0 = (int(x) for x in log[-1])
    np.save(out, decode(np.array(g.sram())[0x100:0xF00]))
    print('%d %d %d %d %d %d' % (r1, r7, r0, (c1 << 8) | c0, m0, g.peek(0xD59A)))

def main():
    ap = argparse.ArgumentParser(); ap.add_argument('image'); ap.add_argument('--rom', required=True); ap.add_argument('--rom-kitty', required=True)
    ap.add_argument('--out', default=os.path.join(ROOT, 'sensor', 'scene_register_sets.png')); ap.add_argument('--setpoint-high', type=int, default=0)
    ap.add_argument('--worker', nargs=5, help=argparse.SUPPRESS); a = ap.parse_args()
    if a.worker:
        kitty, lux, light, sp, out = a.worker; worker(a.image, kitty == '1', float(lux), light, int(sp), out); return
    from PIL import Image, ImageDraw, ImageFont
    import tempfile
    tmp = tempfile.mkdtemp(); rows = []; pics = {}
    for name, rom in (('Japanese ROM', a.rom), ('Hello Kitty', a.rom_kitty)):
        kitty = name == 'Hello Kitty'
        for k, lux, light in LIGHTS:
            for attempt in (0, 1):                 # the retail High Light pictures are rerun with the display setpoint once the table is known
                sp = a.setpoint_high if (attempt and not kitty) else 0
                out = os.path.join(tmp, '%s_%d.npy' % ('k' if kitty else 'j', k))
                env = dict(os.environ, GBCAM_ROM=os.path.abspath(rom))
                res = subprocess.run([sys.executable, os.path.abspath(__file__), a.image, '--rom', a.rom, '--rom-kitty', a.rom_kitty,
                                      '--worker', '1' if kitty else '0', str(lux), light, str(sp), out], env=env, capture_output=True, text=True)
                if res.returncode: sys.exit(res.stderr[-2000:])
                r1, r7, r0, c, m0, setp = (int(x) for x in res.stdout.split()[-6:])
                if attempt == 0: c_default = c
                if attempt == 0 and (kitty or not a.setpoint_high or m0 != 0x89): break
            pics[(name, k)] = np.load(out)
            rows.append(dict(rom=name, register_set=k, scene_lux=lux, light=light, reg1='$%02X' % r1, reg7='$%02X' % r7, reg0='$%02X' % r0,
                             C='$%04X' % c, C_ms='%.2f' % (c * 16 / 1048.576), C_at_setpoint_84='$%04X' % c_default, first_threshold='$%02X' % m0, table=TABLE.get(m0, '?'),
                             setpoint=setp))
            print(rows[-1], flush=True)
    # the sheet
    def font(n, bold=False):
        try: return ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans%s.ttf' % ('-Bold' if bold else ''), n)
        except OSError: return ImageFont.load_default()
    F, Fb = font(15), font(17, True)
    S = 2; W, H = 128 * S, 112 * S; pad = 14; top = 90; rowh = H + 86
    grey = scene_grey(a.image).crop((0, 8, 128, 120)).resize((W, H), Image.NEAREST).convert('RGB')
    sheet = Image.new('RGB', (pad + 6 * (W + pad), top + 2 * rowh + 20), (255, 255, 255)); d = ImageDraw.Draw(sheet)
    d.text((pad, 12), "Same scene through the five register sets: the ROM's own auto-exposure, edge mode and dither table (core sensor model)", font=Fb, fill=(0, 0, 0))
    d.text((pad, 38), 'Rows: Pocket Camera (Japan) Rev A, Hello Kitty. Columns: the register set the ROM settled in at each light. Noise and stripes not modelled.', font=F, fill=(0, 0, 0))
    note = "Red border: Hello Kitty's wrong dither table (Low Light where the retail ROM uses High Light)."
    if a.setpoint_high: note += ' Japanese High Light pictures: BRIGHTNESS setpoint %d instead of 84, for display only.' % a.setpoint_high
    d.text((pad, 60), note, font=F, fill=(200, 0, 0))
    retail = {r['register_set']: r['table'] for r in rows if r['rom'] == 'Japanese ROM'}
    for i, name in enumerate(('Japanese ROM', 'Hello Kitty')):
        y0 = top + i * rowh
        d.text((pad, y0 + 4), name, font=Fb, fill=(0, 0, 0)); sheet.paste(grey, (pad, y0 + 26)); d.text((pad, y0 + 30 + H), 'input (grey)', font=F, fill=(0, 0, 0))
        for r in (r for r in rows if r['rom'] == name):
            k = r['register_set']; x0 = pad + (k + 1) * (W + pad); r1 = int(r['reg1'][1:], 16)
            sheet.paste(Image.fromarray(PAL[pics[(name, k)]]).resize((W, H), Image.NEAREST).convert('RGB'), (x0, y0 + 26))
            if name == 'Hello Kitty' and r['table'] != retail.get(k):
                d.rectangle((x0 - 4, y0 + 22, x0 + W + 3, y0 + 29 + H), outline=(220, 0, 0), width=4)
            gain = r1 & 0x1F
            d.text((x0, y0 + 4), 'set %d: %s, G=%d, %s' % (k, MODES.get(r1 & 0xE0, '?'), gain, r['table']), font=F, fill=(0, 0, 0))
            d.text((x0, y0 + 30 + H), '%s lx %s, reg 1 %s' % (format(r['scene_lux'], ','), 'day' if r['light'] == 'daylight' else 'LED', r['reg1'].replace('$', '0x')), font=F, fill=(0, 0, 0))
            ms = float(r['C_ms']); d.text((x0, y0 + 50 + H), 'C %s (%s ms)' % (r['C'].replace('$', '0x'), '%.2f' % ms if ms < 10 else '%.0f' % ms), font=F, fill=(0, 0, 0))
    os.makedirs(os.path.dirname(os.path.abspath(a.out)), exist_ok=True)
    sheet.save(a.out)
    with open(os.path.splitext(a.out)[0] + '.csv', 'w', newline='') as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0]), lineterminator='\n'); w.writeheader(); w.writerows(rows)
    print('sensor_scene_sheet: %d pictures -> %s' % (len(rows), a.out))

if __name__ == '__main__':
    main()
