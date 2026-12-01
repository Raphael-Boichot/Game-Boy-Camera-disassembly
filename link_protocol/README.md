# link_protocol — Game Link photo exchange logged between two emulated cameras (Pocket Camera Japan, Rev A)

**What these logs are.** Byte logs of the photo exchange between **two emulated cameras**: two instances of the project's link-capable emulator core (`coverage/src/gbcov8.c`, API `gb_run_link` / `gb_link_*`) joined by a modelled cable. They are **not captures of a physical Game Link Cable**. The protocol write-up is docs §14 of the findings README.

**How to reproduce them** (2026-12-01; they replace the logs of 2026-10, which a host script that was not kept had made):

    python3 tools/core_link_retail.py jp ROM SAVEDIR --sniff link_protocol/sniff_logs

* ROM: Pocket Camera (Japan) (Rev A), SHA-256 `b179a1db02e540547f0ac78b09ebc4085a84f806a97857bc863d5ac41f07a9a2` (md5 `fdcfe686cf4df461e870b6e53b2b5a8b`); the tool takes the international and Gold ROMs too (`us`, `gold`).
* SAVEDIR: the synthetic saves of `tools/make_synthetic_seed_saves.py` (`coverage/save_conditions.md`; the saves are not in the repository, their generator is): `CE10785322` (20 photos), `CE10063189` (no photo), `CE10238211` (30 photos, a full album). No real camera save is used.
* The cable model: the two cores run in turn, 16 CPU cycles at a time; a byte is carried when the clock unit starts it and the other unit is armed, else the clock unit reads `$FF`. The keys are fixed key paths from power-on (listed in the tool's docstring); the sensor model of the core is on, at its default light.
* The same run writes the coverage `roms/jp_rev_a/trace/cov_jp_link.npz` and the report `roms/jp_rev_a/trace/link_core_jp.csv` (end screen, bytes moved and photo count of each unit). Logging the bytes does not change the run: the report is byte-identical with and without `--sniff`.

**Columns** (one row per serial byte; unit A = the initiator, the unit that presses A first on the link screen; the states are read when the clock unit starts the byte):

| column | meaning |
|---|---|
| `n`, `frame` | exchange number; frame of the clock unit since power-on |
| `master`, `master_tx`, `master_rx` | unit (A or B) that clocked this byte, the byte it sent, the byte it received |
| `phase` | from the clock unit's `$DC44` (connected) and `$DC51` (stage): HELLO (stage 0, not connected), INFO (stage 1, not connected), PRELUDE (stage 1), COMMAND (2), SYNC (3), DATA (stage 0, connected) |
| `initiator_tx`, `responder_tx` | the same byte pair per role |
| `data_index` | DATA rows: `$DC4C:$DC4D` before the byte; the byte is stored at `$C000 + data_index` by each receiver (`first(not stored)` = the dummy first exchange, index `$FFFF`) |
| `A_stage`, `B_stage`, `A_cmd`, `B_cmd_rx`, `A_ready`, `B_ready` | `$DC51` of each unit, `$DC56` of A, `$DC59` of B, `$DC5B` of each |
| `delivered` | 1 if the other unit was armed and took the byte, 0 if the clock unit read `$FF` |

**Logs** (A = initiator, B = responder):

| log | scenario | rows |
|---|---|---|
| `send` | A (20 photos) sends photo 0 to B (empty album): HELLO, INFO (`$14` / `$00`), command `$40`, SYNC, 4,097 DATA | 4,103 |
| `receive` | A (empty album, Right = receive) browses B's thumbnails (command `$80`: one page, 2,048 bytes), requests photo 0 (`$40`); B confirms after 9,677 SYNC exchanges (the dialog on screen). The last 7 rows are B's later hellos, with nobody answering | 15,854 |
| `receive_B_confirm` | as `receive`, but B refuses with B in the confirmation dialog (`$EF` in SYNC): A goes back to browsing (`$80` again), requests again, is refused again, browses | 16,952 |
| `receive_B_browse` | A presses B while browsing: command `$EF`, both units back to the main menu (mode `$06`) | 2,073 |
| `send_to_full` | A sends to a full album: the info byte `$5E` (30 photos + the album-full bit 6) ends the exchange after 2 bytes | 2 |
| `cable_pulled` | as `send`, the cable taken out once 64 bytes have moved: from then on the clock unit reads `$FF`; both units end in state `$13` of mode `$0E` | 66 |
| `no_partner` | A presses A with no other unit: each hello reads `$FF` and A re-arms as responder (docs §14.7) | 3 |

**Evidence and limits.**
* The byte values and their order follow from the ROM code (docs §14, labelled **code**); these logs show them **in the emulator** (**observed**). The *timing* (frames, the length of the SYNC loops) is the emulator's.
* A BGB-to-BGB exchange (two BGB instances joined with `-listen` / `-connect`; docs §16.6, `roms/jp_rev_a/experiments/bgb/results/link_run1.txt`, `link_intl_run1.txt`, `link_counters.txt`) gives the same SRAM result; BGB was not made to log the bytes.
* On real hardware the owner's exchange between two Game Boys completes (docs §13.9, §14.9), but it was not recorded: no byte log of a physical cable exists.
* On screen the exchange is LINK > TRANSFER > SEND / RECEIVE (Japanese つうしん > こうかん > あげる / もらう), the end screens read sent / received + GOOD (あげました / もらいました + よろしい).
