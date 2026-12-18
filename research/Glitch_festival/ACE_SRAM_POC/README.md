# SRAM execution proof-of-concept files

See the repository-root [`how_to_ACE.md`](../../../how_to_ACE.md) for the full analysis, construction details, BGB procedure, expected debugger state, and limitations.

Files in this directory:

- `GameBoyCamera_ACE_SRAM_probe.sav` — effect `$DD` (primary probe).
- `GameBoyCamera_ACE_SRAM_probe_5D.sav` — effect `$5D` variant.
- `GameBoyCamera_ACE_SRAM_control.sav` — legal effect `$00` control.
- `build_probe.py` — deterministic save builder. It requires the valid 128 KiB source save at `sensor/recordings/camera1_2024/00_save.sav`.

These are experimental emulator test saves, not a confirmed ACE exploit. Back up any real camera save before experimenting. No ROM image or emulator is included.
