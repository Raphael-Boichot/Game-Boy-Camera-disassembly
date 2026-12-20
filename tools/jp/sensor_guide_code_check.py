"""Check the GBDK-2020 C code of the sensor guide (docs §19) against the Japanese ROM.

  * the data tables of the C blocks against the ROM bytes: shift_table (0A:7B00), table_a (0A:7C20), table_b (0A:7C60)
  * the step-3 rule of offset_search() against the two ROM tables 0A:7BA0 / 0A:7BE0, on all 64 pass / fail paths
  * the metering pattern of meter() against the 168 addresses BGB logged (sensor/meter_reads_bgb.csv)
  * the dither levels of build_matrix() against sensor/dither_matrix_order.csv (mode 2 = 4 x the ROM's block level)
  * with LCC (the GBDK-2020 compiler, e.g. /opt/gbdk/bin/lcc) set: all C blocks compiled together into one ROM

usage: sensor_guide_code_check.py ROM.gb   (environment LCC=path/to/lcc to compile)"""
import csv
import os
import re
import subprocess
import sys
import tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DOC = os.path.join(ROOT, 'docs', '19_sensor_guide.md')


def main(rom_path):
    rom = open(rom_path, 'rb').read()
    doc = open(DOC, encoding='utf-8').read()
    blocks = re.findall(r'```c\n(.*?)```', doc, re.S)
    code = '\n'.join(blocks)
    ok = True

    def rb(bank, addr, n):
        o = bank * 0x4000 + (addr - 0x4000)
        return list(rom[o:o + n])

    def carr(name):
        m = re.search(r'%s\[\d*\]\s*=\s*\{(.*?)\};' % name, code, re.S)
        body = re.sub(r'/\*.*?\*/', '', m.group(1), flags=re.S)
        return [int(x, 0) for x in re.findall(r'0x[0-9A-Fa-f]+|\d+', body)]

    def report(name, good):
        nonlocal ok
        ok &= good
        print('%-4s %s' % ('ok' if good else 'FAIL', name))

    report('shift_table = 0A:7B00 (160 bytes)', carr('shift_table') == rb(0xA, 0x7B00, 160))
    report('table_a = 0A:7C20 (64 bytes)', carr('table_a') == rb(0xA, 0x7C20, 64))
    report('table_b = 0A:7C60 (64 bytes)', carr('table_b') == rb(0xA, 0x7C60, 64))

    above, below = rb(0xA, 0x7BA0, 64), rb(0xA, 0x7BE0, 64)

    def reg(o):
        return 0x80 | (0x20 | o if o >= 0 else -o)
    bad = 0
    for path in range(64):
        r = 0xA0
        for k in range(6):
            r = (above if (path >> k) & 1 else below)[r & 0x3F]
        o = 0
        for i, step in enumerate((16, 8, 4, 2, 1)):
            o += step if (path >> i) & 1 else -step
        if not (path >> 5) & 1 and o > -31:
            o -= 1
        bad += reg(o) != r
    report('offset_search step 3 = the ROM tables on 64 of 64 paths (%d differ)' % bad, bad == 0)

    gap1, gap2 = carr('gap1'), carr('gap2')
    ads, at = [], 0x320
    for _ in range(10):
        for k in range(12):
            ads.append(0xA000 + at)
            at += 2 + gap1[k]
    at = 0x540
    for _ in range(6):
        for k in range(8):
            ads.append(0xA000 + at)
            at += 2 + gap2[k]
    bgb = [int(r['address'], 16) for r in csv.DictReader(open(os.path.join(ROOT, 'sensor', 'meter_reads_bgb.csv')))]
    report('meter() = the 168 addresses of BGB, in order', ads == bgb)

    rows = list(csv.DictReader(open(os.path.join(ROOT, 'sensor', 'dither_matrix_order.csv'))))

    def levels(w, mul):
        m = {int(r['cell_n']): int(r['level']) * mul for r in rows if r['writer'].startswith(w)}
        return [m[n] for n in range(16)]
    report('level_bayer = ramp A (mode 1)', carr('level_bayer') == levels('ramp_A', 1))
    report('level_block = 4 x ramp B (mode 2)', carr('level_block') == levels('ramp_B', 4))

    lcc = os.environ.get('LCC')
    if lcc:
        with tempfile.TemporaryDirectory() as d:
            src = os.path.join(d, 'guide.c')
            open(src, 'w').write(code + '\nvoid main(void) { uint8_t vec[12]; cam_open(); measure_vector(vec); '
                                 'SWITCH_RAM(2); if (!record_ok((const uint8_t *)0xAFF2)) return; '
                                 'boot_recalibration(vec); live_start(); for (;;) { cam_capture(); live_step(); } }\n')
            p = subprocess.run([lcc, '-o', os.path.join(d, 'guide.gb'), src], capture_output=True, text=True)
            out = (p.stdout + p.stderr).strip()
            report('GBDK-2020 compiles the %d blocks%s' % (len(blocks), (': ' + out) if out else ' without a warning'),
                   p.returncode == 0 and os.path.exists(os.path.join(d, 'guide.gb')))
    else:
        print('skip GBDK compile (set LCC)')
    return 0 if ok else 1


if __name__ == '__main__':
    sys.exit(main(sys.argv[1]))
