"""The four figures of the sensor guide (docs §19): the sensor surface, the registers and the calibration record, and the calibration in pictures.

  sensor_guide_surface.png    the 128 x 128 frame as it lands in SRAM: the 12 + 12 test pixels (tiles 0 and 8), the 168 metering reads (taken from the
                              ROM bytes by sensor_meter_lib.py), the shown photo, the hidden lines and the saturated lines 122-127 (one owner frame, §9)
  sensor_guide_registers.png  every field of the sensor registers and of the MAC-GBD, coloured by who sets it and when; the 16-byte calibration record,
                              coloured by use (vector bytes used at boot for G = 0, used only for G > 0, sanity-check only, checksum)
  sensor_guide_register_sets.png the boot, one line per register set tried in order (gain probe, five searches), one column per
                              probe result G = 0-3 (reg 1 and the reference threshold used; G = 0 = every recorded camera)
  sensor_guide_calibration.png the factory calibration (parts 1 and 2, in the dark) and the boot search, as voltage pictures (schematic: the levels are
                              not to scale; the stored bytes at or below 0x80 are C, the reading is I, §19.6)

usage: sensor_guide_figs.py ROM.gb OUTDIR [PROTO.gb]   (PROTO: the prototype as dumped, for the comparison panel of the surface figure)"""
import os
import sys
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.patches import Rectangle, Patch, FancyArrowPatch
matplotlib.rcParams['text.parse_math'] = False
matplotlib.rcParams['font.family'] = ['Inter', 'DejaVu Sans']
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from sensor_meter_lib import meter_reads, where

rom = open(sys.argv[1], 'rb').read(); outdir = sys.argv[2]; PROTO = sys.argv[3] if len(sys.argv) > 3 else None
os.makedirs(outdir, exist_ok=True)
INK, GREY, LGREY = '#1d2530', '#8a929c', '#e6e8eb'
BLUE1, BLUE2, PHOTO = '#1b5e9e', '#7db4de', '#eaf2fb'
MAG, ORA, RED, GREEN, YEL = '#d01c8b', '#e66101', '#c0392b', '#2e8b57', '#f2c14e'


def surface():
    reads = meter_reads(rom)
    assert len(reads) == 168 and sum(1 for l, _ in reads if l == 1) == 120
    fig = plt.figure(figsize=(17.5, 8.2), dpi=150)
    ax = fig.add_axes([0.037, 0.06, 0.386, 0.84])
    ax.set_xlim(0, 128); ax.set_ylim(128, 0); ax.set_aspect('equal')
    ax.add_patch(Rectangle((0, 0), 128, 8, fc=LGREY, ec='none'))
    ax.add_patch(Rectangle((0, 8), 128, 112, fc=PHOTO, ec='none'))
    ax.add_patch(Rectangle((0, 120), 128, 2, fc=LGREY, ec='none'))
    ax.add_patch(Rectangle((0, 122), 128, 6, fc='#fbe3e0', ec=RED, hatch='////', lw=0))
    for loop, ad in reads:
        x, y = where(ad)
        ax.add_patch(Rectangle((x, y), 8, 1, fc=BLUE1 if loop == 1 else BLUE2, ec='none'))
    for x0, c in ((1, MAG), (65, ORA)):
        ax.add_patch(Rectangle((x0, 1), 3, 4, fc=c, ec=INK, lw=0.6, zorder=5))
    for v in range(0, 129, 8):
        ax.axhline(v, color='#c9ced6', lw=0.3, zorder=0.5); ax.axvline(v, color='#c9ced6', lw=0.3, zorder=0.5)
    ax.axhline(8, color='#26466d', lw=1.4); ax.axhline(120, color='#26466d', lw=1.4)
    ax.set_xticks(range(0, 129, 16)); ax.set_yticks([0, 8, 24, 40, 56, 72, 88, 104, 120, 122, 128])
    ax.tick_params(labelsize=8)
    ax.set_xlabel('x (pixel)', fontsize=9); ax.set_ylabel('line y (pixel, counted from 0)', fontsize=9)
    ax.text(64, 14, 'shown photo: 128 x 112, lines 8-119', ha='center', fontsize=10, color='#26466d', weight='bold')
    ax.text(64, 112, 'the metering never reads below line 103', ha='center', fontsize=8, color=BLUE1)
    ax.text(64, 125.3, 'lines 122-127: masked ("dark") pixels, read saturated', ha='center', va='center', fontsize=8.5, color=RED, weight='bold',
            bbox=dict(fc='#fbe3e0', ec='none', pad=0.6))
    ax.text(7, 4.6, 'A', fontsize=9, color=MAG, weight='bold', va='center')
    ax.text(71, 4.6, 'B', fontsize=9, color=ORA, weight='bold', va='center')
    fig.text(0.037, 0.955, 'The sensor surface: what the camera reads in each 128 x 128 capture', fontsize=14, weight='bold', color=INK)
    fig.text(0.037, 0.925, 'Pocket Camera (Japan) Rev A; the frame as it lands in SRAM bank 0, 0xA000-0xAFFF (16 x 16 tiles)', fontsize=9.5, color=GREY)

    # zoom of tiles 0 and 8: the 12 pixels
    for i, (title, x0, c) in enumerate((('A: tile 0 (x 0-7, lines 0-7)', 1, MAG), ('B: tile 8 (x 64-71, lines 0-7)', 1, ORA))):
        z = fig.add_axes([0.46 + 0.135 * i, 0.60, 0.11, 0.25])
        z.set_xlim(0, 8); z.set_ylim(8, 0); z.set_aspect('equal'); z.set_xticks([]); z.set_yticks([])
        for r in range(8):
            for col in range(8):
                hit = 1 <= r <= 4 and 1 <= col <= 3
                z.add_patch(Rectangle((col, r), 1, 1, fc=c if hit else 'white', ec='#b9bfc7', lw=0.6))
        z.set_title(title, fontsize=9, color=c, weight='bold')
    fig.text(0.46, 0.565, '12 pixels: columns 1-3 of lines 1-4 (columns 0 and 4 are skipped).\n'
             'A pass = at least 9 of the 12 read black (8 in the second half of a scan).', fontsize=8.5, color=INK, va='top')
    leg = [Patch(fc=MAG, ec=INK, label='A, tile 0: gain probe, the 5 boot offset searches,\nthe 12 threshold scans (factory calibration and sanity check, part 2)'),
           Patch(fc=ORA, ec=INK, label='B, tile 8: the 12 offset searches of the factory\ncalibration and of the sanity check (part 1)'),
           Patch(fc=BLUE1, label='auto-exposure metering, 120 reads of 8 pixels, counted twice'),
           Patch(fc=BLUE2, label='auto-exposure metering, 48 reads of 8 pixels (centre), counted once'),
           Patch(fc=PHOTO, ec='#26466d', label='shown photo (lines 8-119)'),
           Patch(fc=LGREY, label='captured, not shown (lines 0-7, 120-121)'),
           Patch(fc='#fbe3e0', ec=RED, hatch='////', label='masked lines 122-127: a flat saturated level,\nnot black (one owner frame, §9)')]
    fig.legend(handles=leg, loc='upper left', bbox_to_anchor=(0.455, 0.47), fontsize=8.5, frameon=False, labelspacing=0.9)
    fig.text(0.46, 0.05, 'Positions: C (ROM bytes; pixel test 0A:4C30, metering 0A:4FBD-5090).\nSaturation of lines 122-127: C for one owner frame (§9).',
             fontsize=7.5, color=GREY)
    if PROTO:                                                          # the prototype DEBAGAME, from the code it runs (docs §18.14)
        q = open(PROTO, 'rb').read()
        assert q[0x3304:0x330A] == bytes.fromhex('010000' '1100a0'), 'Akarusa_Apply: BC = 0, DE = 0xA000 before SCREEN_CHECK'
        assert q[0x33DA:0x33DE] == bytes.fromhex('3e1ce088'), 'SCREEN_CHECK: 28 rounds'
        steps = []; pc = 0x33DE
        for _ in range(8):                                             # call BIT_COUNT; ld hl, nn; add hl, de; ld d, h; ld e, l
            assert q[pc:pc + 3] == bytes.fromhex('cd2e34') and q[pc + 3] == 0x21 and q[pc + 6:pc + 9] == bytes.fromhex('19545d'), hex(pc)
            steps.append(q[pc + 4] | q[pc + 5] << 8); pc += 9
        assert q[0x37BC:0x37BF] == bytes.fromhex('2170a7') and q[0x37BF:0x37C1] == bytes.fromhex('1e10'), 'CHECK_BLACK: 16 bytes at 0xA770'
        de = 0xA000; preads = []
        for _ in range(28):
            for st in steps:
                preads.append(de); de += 2 + st                        # BIT_COUNT reads 2 bytes (plane 0, plane 1)
        assert len(preads) == 224
        px = fig.add_axes([0.775, 0.32, 0.205, 0.44])
        px.set_xlim(0, 128); px.set_ylim(128, 0); px.set_aspect('equal'); px.set_xticks(range(0, 129, 32)); px.set_yticks(range(0, 129, 32))
        px.tick_params(labelsize=7)
        px.add_patch(Rectangle((0, 0), 128, 128, fc='white', ec='none'))
        for ad in preads:
            x, y = where(ad); px.add_patch(Rectangle((x, y), 8, 1, fc='#5b8c3a', ec='none'))
        x, y = where(0xA770); px.add_patch(Rectangle((x, y - (y % 8)), 8, 8, fc=MAG, ec=INK, lw=0.6))
        for v in range(0, 129, 8):
            px.axhline(v, color='#d8dce2', lw=0.3, zorder=0.5); px.axvline(v, color='#d8dce2', lw=0.3, zorder=0.5)
        px.set_title('The prototype DEBAGAME, for comparison', fontsize=10, weight='bold', color=INK, loc='left')
        fig.text(0.775, 0.275, '224 metering reads of 8 pixels (SCREEN_CHECK 00:33DA),\nlines 0-111, every tile once, all counted once\n'
                 'black-level probe: the whole tile at 0xA770\n(x 56-63, y 56-63), all 64 pixels must read black\n(CHECK_BLACK 00:37B8)', fontsize=8, va='top', color=INK)
        fig.text(0.775, 0.12, 'C (code of the prototype ROM as dumped).', fontsize=7.5, color=GREY)
    fig.savefig(os.path.join(outdir, 'sensor_guide_surface.png')); plt.close(fig)


# who sets a field, and when
K_FIX, K_MAC, K_BAND, K_BOOT, K_FRAME, K_OFF = '#d5d9df', '#eef0f3', YEL, ORA, RED, 'white'
KIND = {K_FIX: 'constant: the same value in every capture', K_MAC: 'not written by the program: sent by the MAC-GBD',
        K_BAND: 'set by the live register set (and by the gain probe: G of sets 0-2)',
        K_BOOT: 'found at every power-on, one per register set (the boot searches)',
        K_FRAME: 'changes every frame (auto-exposure; dither with CONTRAST)', K_OFF: 'a feature the camera never uses (always 0)'}


def registers():
    fig = plt.figure(figsize=(14, 10.4), dpi=150)
    ax = fig.add_axes([0.03, 0.34, 0.94, 0.57]); ax.axis('off')
    ax.set_xlim(0, 16.4); ax.set_ylim(10.4, -0.6)
    fig.text(0.03, 0.955, 'The sensor registers: which fields the camera moves, and when', fontsize=14, weight='bold', color=INK)
    fig.text(0.03, 0.928, 'one row per register; bit 7 on the left. Values in the cells: the live view (calibration values in the notes)', fontsize=9.5, color=GREY)
    for i in range(8):
        ax.text(3.0 + i + 0.5, -0.25, 'bit %d' % (7 - i), ha='center', fontsize=8, color=GREY)
    # rows: label, MAC-GBD address, fields (name, nbits, kind, value), note
    rows = [('reg 0', '0xA005', [('Z', 2, K_FIX, '10'), ('O (offset)', 6, K_BOOT, 'O of the register set')],
             'Z = 10 always (00 once per gain-probe trial). O: sign + 5 bits, 32 mV a step; searched in every measurement'),
            ('reg 1', '0xA001', [('N', 1, K_BAND, ''), ('VH', 2, K_BAND, ''), ('G (gain)', 5, K_BAND, 'G')],
             'set 0: 0x20 | G (H-edge); set 1: 0xE0 | G (2-D edge); set 2: 0xE4 or 0xE5; set 3: 0xE8; set 4: 0x0A (positive, 32 dB)'),
            ('reg 2', '0xA002', [('C high byte (exposure)', 8, K_FRAME, 'C >> 8')], 'C x 15.26 µs; 0x0010 (0.244 ms) in every measurement'),
            ('reg 3', '0xA003', [('C low byte', 8, K_FRAME, 'C & 0xFF')], 'auto-exposure: 0x0010-0xFFFF (up to 1.0 s)'),
            ('reg 4', '-', [('P', 8, K_MAC, '0x01')], 'P and M follow bits 2-1 of 0xA000 (= 01)'),
            ('reg 5', '-', [('M', 8, K_MAC, '0x00')], ''),
            ('reg 6', '-', [('X', 8, K_MAC, '0x01')], ''),
            ('reg 7', '0xA004', [('E (edge ratio)', 4, K_BAND, '0'), ('I', 1, K_OFF, '0'), ('V', 3, K_BOOT, 'V')],
             'E = 0 live, 2 in the searches of sets 1-3; V = 3 (1.5 V) normally, moved only by a search'),
            ('control', '0xA000', [('-', 5, K_FIX, ''), ('P/M', 2, K_FIX, '01'), ('go', 1, K_FIX, '1')],
             '0x03 starts a capture; bit 0 reads 1 while it runs'),
            ('matrix', '0xA006-\n0xA035', [('48 thresholds: 16 cells x 3', 8, K_FRAME, '')],
             'one flat value in every measurement; a dither ramp (register set, CONTRAST) live')]
    for r, (lab, addr, fields, note) in enumerate(rows):
        y = r
        ax.text(0.0, y + 0.45, lab, fontsize=10, weight='bold', va='center', color=INK)
        ax.text(1.25, y + 0.45, addr, fontsize=8.5, va='center', color=GREY, family='DejaVu Sans Mono')
        x = 3.0
        for name, nb, kind, val in fields:
            ax.add_patch(Rectangle((x + 0.03, y + 0.06), nb - 0.06, 0.84, fc=kind, ec=INK if kind != K_OFF else GREY, lw=0.8,
                                   hatch='xx' if kind == K_OFF else None))
            ax.text(x + nb / 2, y + 0.38, name, ha='center', va='center', fontsize=9, weight='bold', color=INK)
            if val:
                ax.text(x + nb / 2, y + 0.72, val, ha='center', va='center', fontsize=7.5, color=INK)
            x += nb
        import textwrap
        ax.text(11.2, y + 0.45, textwrap.fill(note, 62), fontsize=7.6, va='center', color=INK)
    ax.text(3.0, 10.15, 'reg 4-6 are on the sensor bus only; the matrix is in the MAC-GBD, not in the sensor.', fontsize=8, color=GREY)
    leg = [Patch(fc=k, ec=INK if k != K_OFF else GREY, hatch='xx' if k == K_OFF else None, label=t) for k, t in KIND.items()]
    fig.legend(handles=leg, loc='upper left', bbox_to_anchor=(0.03, 0.335), fontsize=8.5, frameon=False, ncol=2, columnspacing=2)

    # the calibration record
    bx = fig.add_axes([0.03, 0.08, 0.94, 0.14]); bx.axis('off'); bx.set_xlim(0, 16.6); bx.set_ylim(2.6, -0.9)
    bx.text(0, -0.6, 'The calibration record in SRAM (bank 2, 0xAFF0-0xAFFF; echo of the last 14 bytes in bank 8): which bytes are used',
            fontsize=11, weight='bold', color=INK)
    cells = [('tol\n10', '#cfe3f5'), ('tol\n11', '#cfe3f5')]
    use = {0: 'set 0', 4: 'set 1', 8: 'set 2', 10: 'set 3', 11: 'set 4'}
    for k in range(12):
        cells.append(('v%d' % k + ('\n' + use[k] if k in use else ''), GREEN if k in use else '#d5d9df'))
    cells += [('sum', '#efe3f7'), ('xor', '#efe3f7')]
    for i, (t, c) in enumerate(cells):
        bx.add_patch(Rectangle((i + 0.03, 0), 0.94, 1.1, fc=c, ec=INK, lw=0.8))
        bx.text(i + 0.5, 0.55, t, ha='center', va='center', fontsize=8, color='white' if c == GREEN else INK, weight='bold')
        bx.text(i + 0.5, 1.35, '%X' % (0xF0 + i), ha='center', fontsize=7, color=GREY, family='DejaVu Sans Mono')
    leg2 = [Patch(fc=GREEN, ec=INK, label='used at every boot (gain probe gives G = 0: every camera recorded)'),
            Patch(fc='#d5d9df', ec=INK, label='measured at the factory, used only if the gain probe gave G > 0'),
            Patch(fc='#cfe3f5', ec=INK, label='tolerances of bytes 10 / 11: the sanity check only'),
            Patch(fc='#efe3f7', ec=INK, label='checksum: sum + 0x0D, xor + 0x23 of the 12 bytes')]
    bx.legend(handles=leg2, loc='upper left', bbox_to_anchor=(0.0, -0.05), fontsize=8, frameon=False, ncol=2, columnspacing=2)
    fig.savefig(os.path.join(outdir, 'sensor_guide_registers.png')); plt.close(fig)


def calibration():
    fig, axs = plt.subplots(1, 4, figsize=(15, 6.6), dpi=150, gridspec_kw=dict(wspace=0.35))
    fig.subplots_adjust(left=0.04, right=0.99, top=0.80, bottom=0.17)
    fig.text(0.04, 0.95, 'The calibration in pictures: one register set, dark pixels against the comparator', fontsize=14, weight='bold', color=INK)
    fig.text(0.04, 0.915, 'vertical: the voltage of the 12 test pixels at the comparator; a pixel reads black when it sits below the threshold t of the flat matrix. '
             'Schematic, not to scale.', fontsize=9.5, color=GREY)
    import random
    random.seed(3)
    spread = [random.gauss(0, 0.035) for _ in range(12)]
    panels = [('1. Factory, part 1', 'in the dark, lens covered\nthe set\'s own long exposure', 'offset search', 0.50, 0.50, 'dark level\n+ dark current',
               't = 0x80', 'O found: dark level\nat t = 0x80', '#2b2f36'),
              ('2. Factory, part 2', 'in the dark, 0.244 ms\nkeeping the O of part 1', 'threshold scan', 0.38, 0.38, 'dark level\n(little dark current)',
               't = byte k (e.g. 0x7C)', 'the t where the pixels\nflip is stored: byte k', '#2b2f36'),
              ('3. Every power-on', 'in the player\'s light, 0.244 ms\nmatrix flat at byte k', 'offset search', 0.38, 0.38, 'dark level today\n(drifted)',
               't = byte k', 'O found again:\nthe factory O + drift', '#6b5a2e'),
              ('4. Live view', 'the set\'s exposure,\nany light', 'no search', 0.36, None, 'black of the scene',
               'dither thresholds', 'black sits where the\ndither matrix expects it', '#6b5a2e')]
    for ax, (title, cond, proc, lvl, t, lvlname, tname, result, bg) in zip(axs, panels):
        ax.set_xlim(0, 1); ax.set_ylim(0, 1); ax.set_xticks([]); ax.set_yticks([])
        for s in ax.spines.values(): s.set_color('#b9bfc7')
        ax.set_facecolor('#3a3f47' if 'dark' in cond else '#fff7e0')
        txt = 'white' if 'dark' in cond else INK
        ax.set_title(title, fontsize=11.5, weight='bold', color=INK, loc='left')
        ax.text(0.04, 0.95, cond, fontsize=8.5, color=txt, va='top')
        ax.text(0.04, 0.82, proc, fontsize=9, color=ORA if proc != 'no search' else GREY, va='top', weight='bold')
        if t is not None:
            ax.axhline(t, xmin=0.05, xmax=0.95, color=MAG, lw=1.6, ls='--')
            ax.text(0.06 if proc == 'threshold scan' else 0.95, t + 0.025, tname, ha='left' if proc == 'threshold scan' else 'right', fontsize=8.5, color=MAG, weight='bold')
        else:
            for k, tt in enumerate((0.42, 0.55, 0.68)):
                ax.axhline(tt, xmin=0.05, xmax=0.95, color=MAG, lw=1.0, ls=':')
            ax.text(0.95, 0.70, tname, ha='right', fontsize=8.5, color=MAG)
        for i, d in enumerate(spread):
            ax.plot(0.2 + 0.035 * i, lvl + d - 0.03, 'o', ms=6, mfc='#111' if lvl + d - 0.03 < (t if t is not None else 0.42) else '#ddd',
                    mec='#bbb', mew=0.6)
        ax.text(0.2, lvl - 0.13, lvlname, fontsize=8, color=txt)
        if proc == 'offset search':
            ax.add_patch(FancyArrowPatch((0.75, lvl - 0.25), (0.75, lvl - 0.02), arrowstyle='-|>', mutation_scale=14, color=ORA, lw=1.6))
            ax.text(0.77, lvl - 0.18, 'O lifts\nall pixels', fontsize=8, color=ORA)
        if proc == 'threshold scan':
            ax.add_patch(FancyArrowPatch((0.62, 0.50), (0.62, t + 0.01), arrowstyle='-|>', mutation_scale=14, color=MAG, lw=1.6))
            ax.text(0.66, 0.60, 't moves\ndown from\n0x80', fontsize=8, color=MAG)
            ax.axhline(0.50, xmin=0.05, xmax=0.95, color=MAG, lw=0.8, ls=':')
        ax.text(0.5, -0.09, result, transform=ax.transAxes, ha='center', va='top', fontsize=9, color=INK)
    for a, b, lab in ((0, 1, 'same O'), (1, 2, 'byte k in SRAM\n(written once)'), (2, 3, 'the set\'s V, O\n(in WRAM)')):
        x0 = axs[a].get_position().x1; x1 = axs[b].get_position().x0
        fig.patches.append(FancyArrowPatch((x0 + 0.003, 0.50), (x1 - 0.003, 0.50), transform=fig.transFigure, arrowstyle='-|>', mutation_scale=16,
                                           color=INK, lw=1.4))
        fig.text((x0 + x1) / 2, 0.53, lab, ha='center', fontsize=7.5, color=INK)
    fig.text(0.04, 0.03, 'That the stored bytes sit at or below 0x80 is C (camera 1: 0x6A-0x80); why, and what parts 1 and 2 mean, is I (§19.6). '
             'Black dots: pixels below t; the test passes when at least 9 of 12 are black.', fontsize=8, color=GREY)
    fig.savefig(os.path.join(outdir, 'sensor_guide_calibration.png')); plt.close(fig)


def register_sets():
    """The boot, one line per register set it tries, in order; one column per gain-probe outcome G = 0-3 (G = 0: every recorded camera)."""
    K_ALL, K_ALT, K_NOT, K_STEP = GREEN, '#f2f3f5', '#fbfbfc', '#d6d9de'
    fig = plt.figure(figsize=(17.4, 10.3), dpi=150)
    ax = fig.add_axes([0.02, 0.02, 0.96, 0.96]); ax.set_xlim(0, 174); ax.set_ylim(103, 0); ax.axis('off')
    ax.text(1, 3, 'Every power-on: the register sets the camera tries, in the order it tries them',
            fontsize=14, weight='bold', color=INK, va='center')
    ax.text(1, 6.5, 'Pocket Camera (Japan) Rev A: gain probe Cam_ExposureBandSelect (0A:4859), then the five searches of Cam_Calib_BootMeasureSeq (0A:4724). '
            'C = 0x0010 (0.244 ms) on every capture.', fontsize=9.5, color=GREY, va='center')
    cols = [('#', 5), ('step', 22), ('sensor mode, E, V\n(reg 1 N VH, reg 7)', 33),
            ('what happens, by the result G of the gain probe\n(reg 1 value; flat matrix = reference threshold)', 88), ('result kept', 24)]
    x = [1]
    for _, w in cols: x.append(x[-1] + w)
    y0, hh, rh = 10, 7, 7.0
    for (name, w), xl in zip(cols, x):
        ax.text(xl + w / 2, y0 + hh / 2, name, ha='center', va='center', fontsize=9.5, weight='bold', color=INK)
    gw = cols[3][1] / 4
    for g in range(4):
        ax.text(x[3] + g * gw + gw / 2, y0 + hh + 1.2, 'G = %d%s' % (g, ' (every recorded camera)' if g == 0 else ''),
                ha='center', va='center', fontsize=8.5, weight='bold', color=GREEN if g == 0 else GREY)
    y0 += 2.6
    def box(xl, w, yy, fc, top, bot=None, tc=INK, ec=INK, ls='-'):
        ax.add_patch(Rectangle((xl + 0.3, yy + 0.3), w - 0.6, rh - 0.6, fc=fc, ec=ec, lw=0.6, ls=ls))
        if bot is None:
            ax.text(xl + w / 2, yy + rh / 2, top, ha='center', va='center', fontsize=9, color=tc, weight='bold')
        else:
            ax.text(xl + w / 2, yy + rh * 0.36, top, ha='center', va='center', fontsize=9, color=tc, weight='bold')
            ax.text(xl + w / 2, yy + rh * 0.70, bot, ha='center', va='center', fontsize=7.8, color=tc)
    NR = ('not run', None)
    rows = [
        ('1', 'gain probe, trial G = 0', 'positive, 14 dB', 'reg 1 0x00, reg 7 0x05 (E = 0, V = 5)',
         [('0x00: passes', 'search O, then Z = 00 test at 0x80'), ('0x00: fails', None), ('0x00: fails', None), ('0x00: fails', None)], 'G = 0 if it passes'),
        ('2', 'gain probe, trial G = 1', 'positive, 15.5 dB', 'reg 1 0x01, reg 7 0x05', [NR, ('0x01: passes', None), ('0x01: fails', None), ('0x01: fails', None)], 'G = 1 if it passes'),
        ('3', 'gain probe, trial G = 2', 'positive, 17 dB', 'reg 1 0x02, reg 7 0x05', [NR, NR, ('0x02: passes', None), ('0x02: fails', None)], 'G = 2 if it passes'),
        ('-', 'G = 3 without a test', '(no capture)', '18.5 dB', [NR, NR, NR, ('G = 3 kept', 'if trials 0-2 all fail')], 'G = 3'),
        ('4', 'search 1', 'H-edge 50 %, G', 'reg 7 0x03 (E = 0, V = 3)', [('0x20', 'byte 0'), ('0x21', 'byte 1'), ('0x22', 'byte 2'), ('0x23', 'byte 3')], 'O, V of live set 0'),
        ('5', 'search 2', 'H-edge 100 %, G', 'reg 7 0x23 (E = 2, V = 3)', [('0x20', 'byte 4'), ('0x21', 'byte 5'), ('0x22', 'byte 6'), ('0x23', 'byte 7')], 'O, V of live set 1'),
        ('6', 'search 3', 'H-edge 100 %, G2 = 4 or 5', 'reg 7 0x23', [('0x24', 'byte 8'), ('0x24', 'byte 8'), ('0x25', 'byte 9'), ('0x25', 'byte 9')], 'O, V of live set 2'),
        ('7', 'search 4', 'H-edge 100 %, G = 8 (26 dB)', 'reg 7 0x23', [('0x28', 'byte 10')] * 4, 'O, V of live set 3'),
        ('8', 'search 5', 'positive, G = 10 (32 dB)', 'reg 7 0x03', [('0x0A', 'byte 11')] * 4, 'O, V of live set 4'),
    ]
    for i, (n, step, mode, reg, cells, res) in enumerate(rows):
        yy = y0 + hh + i * rh + (1.6 if i >= 4 else 0)
        ax.text(x[0] + cols[0][1] / 2, yy + rh / 2, n, ha='center', va='center', fontsize=10, weight='bold', color=INK)
        box(x[1], cols[1][1], yy, K_STEP, step)
        box(x[2], cols[2][1], yy, K_STEP, mode, reg)
        for g, (top, bot) in enumerate(cells):
            if top == 'not run':
                box(x[3] + g * gw, gw, yy, K_NOT, 'not run', tc='#b4bac2', ec='#c9ced6', ls='--')
            else:
                box(x[3] + g * gw, gw, yy, K_ALL if g == 0 else K_ALT, top, bot, tc='white' if g == 0 else INK)
        box(x[4], cols[4][1], yy, '#fde3cf' if i >= 4 else YEL, res)
    ax.plot([x[0], x[-1]], [y0 + hh + 4 * rh + 0.8] * 2, color=GREY, lw=0.8, ls=':')
    ax.text(x[1] + 0.5, y0 + hh + 4 * rh + 0.8, ' the five offset searches (8 captures each; the matrix flat at the byte shown) ',
            fontsize=8, color=GREY, va='center', bbox=dict(fc='white', ec='none', pad=0.5))
    yl = y0 + hh + 9 * rh + 4.5
    leg = [(K_ALL, 'what every recorded camera runs (the probe passes at G = 0): reference bytes 0, 4, 8, 10, 11'),
           (K_ALT, 'what a camera would run if its probe gave G = 1, 2 or 3 (never recorded)'),
           (YEL, 'the probe result G: decides reg 1 and the reference byte of searches 1-3'),
           ('#fde3cf', 'found again at every power-on, kept in WRAM until power-off')]
    for k, (c, t) in enumerate(leg):
        xx, yy = 2 + (k % 2) * 86, yl + (k // 2) * 4.2
        ax.add_patch(Rectangle((xx, yy - 1.2), 3, 2.4, fc=c, ec=INK, lw=0.6))
        ax.text(xx + 4.5, yy, t, va='center', fontsize=9.5, color=INK)
    ax.text(1, yl + 9.5, 'The live view does not use the modes of searches 2-4: sets 1-3 run in 2-D edge mode with E = 0 (reg 1 0xE0 | G, 0xE4 / 0xE5, 0xE8); the searches use '
            'H-edge with E = 2 (I: 0.244 ms is below the 2-D minimum, §18.4).', fontsize=8.5, color=GREY, va='center')
    ax.text(1, yl + 12.5, 'Bytes 1, 2, 3, 5, 6, 7 and 9 are measured at the factory for the gains a probe could pick; a camera whose probe gives G = 0 never reads them. '
            'Then the live view runs the probe once more (0A:50AA) and starts in set 2. C: code and recordings (§18.4).', fontsize=8.5, color=GREY, va='center')
    fig.savefig(os.path.join(outdir, 'sensor_guide_register_sets.png')); plt.close(fig)

surface(); registers(); calibration(); register_sets()
print('wrote', outdir)
