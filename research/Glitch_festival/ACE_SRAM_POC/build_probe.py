#!/usr/bin/env python3
"""Build Game Boy Camera SRAM execution probe + control saves.

Usage:
  python build_probe.py /path/to/00_save.sav /path/to/output_dir

Input must be a 128 KiB save with valid settings, vector, owner and all 30 photo tags.
The project save sensor/recordings/camera1_2024/00_save.sav satisfies this and has no
listed photos; the script builds a synthetic 30-slot identity vector without using images.
"""
from pathlib import Path
import sys

MAGIC = b"Magic"
SRAM_SIZE = 0x20000
SLOT_BASE = lambda n: 0x2000 + (n - 1) * 0x1000
TAG, ECHO, TAG_LEN = 0xF00, 0xF5C, 0x5A
VEC, VEC_ECHO, VEC_LEN = 0x11B2, 0x11D7, 0x23
SET, SET_ECHO, SET_LEN = 0x1000, 0x10D9, 0xD7
OWNER, OWNER_ECHO, OWNER_LEN = 0x2FB8, 0x2FD1, 0x17


def checksum(buf: bytearray, start: int, length: int) -> bytes:
    data = buf[start:start + length]
    return bytes(((sum(data) + 0x4E) & 0xFF,
                  __import__('functools').reduce(lambda x, y: x ^ y, data, 0) ^ 0x54))


def block_ok(buf: bytearray, start: int, length: int) -> bool:
    return (buf[start + length - 5:start + length] == MAGIC and
            buf[start + length:start + length + 2] == checksum(buf, start, length))


def resign(buf: bytearray, start: int, length: int) -> None:
    buf[start + length:start + length + 2] = checksum(buf, start, length)
    assert block_ok(buf, start, length), hex(start)


def resign_tag(buf: bytearray, slot: int) -> None:
    base = SLOT_BASE(slot)
    for tag_offset in (TAG, ECHO):
        resign(buf, base + tag_offset, TAG_LEN)


def set_vector(buf: bytearray) -> None:
    vector = bytes(range(30))  # slot 1 -> photo 1, ..., slot 30 -> photo 30
    for start in (VEC, VEC_ECHO):
        buf[start:start + 30] = vector
        resign(buf, start, VEC_LEN)


def set_source_hotspot(buf: bytearray, effect: int) -> None:
    # Hot spot 0 of physical slot 1; pointer opens at coordinate (8,7).
    # JUMP byte 4 indexes vector[4] == 4, i.e. photo 5 in physical slot 5.
    for tag_offset in (TAG, ECHO):
        start = SLOT_BASE(1) + tag_offset
        buf[start + 0x36:start + 0x3B] = bytes(5)
        buf[start + 0x45:start + 0x54] = bytes([0xFF] * 15)
        buf[start + 0x36] = 1       # enabled
        buf[start + 0x3B] = 8       # X
        buf[start + 0x40] = 7       # Y
        buf[start + 0x45] = 0xFF    # no sound
        buf[start + 0x4A] = effect  # EFFECT
        buf[start + 0x4F] = 4       # JUMP raw slot-vector index
    resign_tag(buf, 1)


def check_all(buf: bytearray) -> None:
    assert len(buf) == SRAM_SIZE
    for start in (SET, SET_ECHO):
        assert block_ok(buf, start, SET_LEN), f"settings invalid at {start:#x}"
    for start in (VEC, VEC_ECHO):
        assert block_ok(buf, start, VEC_LEN), f"vector invalid at {start:#x}"
    for start in (OWNER, OWNER_ECHO):
        assert block_ok(buf, start, OWNER_LEN), f"owner invalid at {start:#x}"
    for slot in range(1, 31):
        base = SLOT_BASE(slot)
        for tag_offset in (TAG, ECHO):
            assert block_ok(buf, base + tag_offset, TAG_LEN), \
                f"slot {slot} tag invalid at {base + tag_offset:#x}"


def build(base: bytearray, effect: int, trampoline: bool) -> bytearray:
    buf = bytearray(base)
    check_all(buf)
    set_vector(buf)
    set_source_hotspot(buf, effect)

    # Probe-only trampoline: slot 5 primary and echo tag field F09-F0B.
    # In SRAM bank 3, this is CPU address $AF09. JP $B000 transfers into slot 6.
    if trampoline:
        slot5 = SLOT_BASE(5)
        for tag_offset in (TAG, ECHO):
            start = slot5 + tag_offset + 0x09
            buf[start:start + 3] = bytes.fromhex("C3 00 B0")
        resign_tag(buf, 5)

    # Slot 6 starts at flat SRAM offset $7000 == bank 3:$B000.
    # B000: LD A,$42
    # B002: LD ($D4A0),A (documented unused WRAM byte)
    # B005: JR $B005 (infinite loop)
    payload = bytes.fromhex("3E 42 EA A0 D4 18 FE")
    slot6 = SLOT_BASE(6)
    buf[slot6:slot6 + len(payload)] = payload

    check_all(buf)
    assert buf[VEC:VEC + 30] == bytes(range(30))
    assert buf[SLOT_BASE(1) + TAG + 0x4A] == effect
    assert buf[SLOT_BASE(1) + TAG + 0x4F] == 4
    assert buf[slot6:slot6 + len(payload)] == payload
    if trampoline:
        for tag_offset in (TAG, ECHO):
            assert buf[slot5 + tag_offset + 0x09:slot5 + tag_offset + 0x0C] == bytes.fromhex("C3 00 B0")
    return buf


def main() -> None:
    if len(sys.argv) != 3:
        raise SystemExit(__doc__)
    source = Path(sys.argv[1])
    outdir = Path(sys.argv[2])
    raw = bytearray(source.read_bytes())
    if len(raw) != SRAM_SIZE:
        raise SystemExit(f"Expected a 128 KiB save, got {len(raw)} bytes")
    check_all(raw)
    outdir.mkdir(parents=True, exist_ok=True)

    probe_dd = build(raw, effect=0xDD, trampoline=True)
    probe_5d = build(raw, effect=0x5D, trampoline=True)
    control = build(raw, effect=0x00, trampoline=False)
    (outdir / "GameBoyCamera_ACE_SRAM_probe.sav").write_bytes(probe_dd)
    (outdir / "GameBoyCamera_ACE_SRAM_probe_5D.sav").write_bytes(probe_5d)
    (outdir / "GameBoyCamera_ACE_SRAM_control.sav").write_bytes(control)
    print("Wrote DD and 5D probes plus control; settings, vector, owner, and all 60 tag copies validate.")
    print("Both out-of-range effects resolve to AF09; AF09 contains C3 00 B0; B000 contains the payload.")


if __name__ == "__main__":
    main()
