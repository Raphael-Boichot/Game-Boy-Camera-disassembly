#!/usr/bin/env python3
"""What every border byte value makes the game read: the 6-byte record at Border_SrcTbl + (6n mod 256), decoded from the ROM.

  border_pointers.py ROM TABLE_ADDR [--csv OUT.csv]      e.g.  pocketcamera_jp.gb 08:511F    gbcam_us.gb 08:5169

The readers (Border_LoadMap_LcdOff / _Safe / Border_LoadMapRect / Border_FillPrintSource, bank 8) compute the offset with
`sla a; ld c,a; sla a; add c` on 8 bits, so n and n+$80 read the same record. Columns: value, offset, record index
(fractional when the offset is not a multiple of 6), tiles {bank:addr}, map {bank:addr}, and where they point
(ROM bank / RAM area). The ROM bank is taken as the camera mapper keeps it (bank byte & $3F, bank 0 for $0000-$3FFF).
"""
import argparse, csv
ap = argparse.ArgumentParser(); ap.add_argument('rom'); ap.add_argument('table'); ap.add_argument('--csv')
a = ap.parse_args()
rom = open(a.rom, 'rb').read()
bk, ad = (int(x, 16) for x in a.table.split(':'))
base = bk * 0x4000 + (ad - 0x4000)


def where(addr, bank):
    if addr < 0x4000: return 'ROM 00:%04X' % addr
    if addr < 0x8000: return 'ROM %02X:%04X' % (bank & 0x3F, addr)
    if addr < 0xA000: return 'VRAM'
    if addr < 0xC000: return 'SRAM/cam regs'
    if addr < 0xE000: return 'WRAM'
    if addr < 0xFE00: return 'echo RAM'
    return 'OAM/IO/HRAM'


rows = []
for n in range(256):
    off = (6 * n) & 0xFF
    r = rom[base + off:base + off + 6]
    t = (r[0] | r[1] << 8, r[2]); m = (r[3] | r[4] << 8, r[5])
    rows.append(dict(value='%02X' % n, offset='%02X' % off, entry=('%d' % (off // 6)) if off % 6 == 0 else '%.2f' % (off / 6),
                     tiles='%02X:%04X' % (t[1], t[0]), tiles_in=where(*t), map='%02X:%04X' % (m[1], m[0]), map_in=where(*m)))
if a.csv:
    with open(a.csv, 'w', newline='') as f:
        w = csv.DictWriter(f, rows[0].keys()); w.writeheader(); w.writerows(rows)
for r in rows[0x11:0x80]:
    print(' '.join('%-14s' % v for v in r.values()))
