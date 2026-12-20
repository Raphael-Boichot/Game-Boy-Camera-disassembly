# SRAM execution proof-of-concept files

See [`how_to_ACE.md`](how_to_ACE.md) in this folder for the full analysis, construction details, BGB procedure, expected debugger state, and limitations.

Files in this directory:

- `GameBoyCamera_ACE_SRAM_probe.sav` — effect `0xDD` (primary probe).
- `GameBoyCamera_ACE_SRAM_probe_5D.sav` — effect `0x5D` variant.
- `GameBoyCamera_ACE_SRAM_control.sav` — legal effect `0x00` control.
- `build_probe.py` — deterministic save builder. It requires the valid 128 KiB source save at `sensor/recordings/camera1_2024/00_save.sav`.

These test saves confirm, in BGB, a code-execution primitive (SRAM instructions run on the `0xDD`/`0x5D` dispatch); they are not a full exploit and have not been run on real hardware. Back up any real camera save before experimenting. No ROM image or emulator is included.
