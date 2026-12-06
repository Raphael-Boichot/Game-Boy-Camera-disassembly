# link_protocol — the Game Link photo exchange: emulator logs and real captures

Two kinds of logs: `real_datalogs/`, the owner's **logic-analyser captures of real Game Boys** (2026-12-04: a camera-to-camera session and a camera-to-printer session, section below), and `sniff_logs/`, byte logs between **two emulated cameras** (this section).

**What the emulator logs are.** Byte logs of the photo exchange between **two emulated cameras**: two instances of the project's link-capable emulator core (`coverage/src/gbcov8.c`, API `gb_run_link` / `gb_link_*`) joined by a modelled cable. They are **not captures of a physical Game Link Cable**. The protocol write-up is docs §14 of the findings README.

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
| `receive_scroll` | (2026-12-05, after the real capture) A (empty album) browses B's full album (30 photos) with the D-pad: pages `$80`, `$99`, `$9A`, `$9B` (page change forward, pages 1-3; the last page's positions 30-31 drawn blank), asks for photo 25 (`$59`), B confirms; the last 13 rows are later hellos | 14,454 |
| `receive_cable_pulled` | (2026-12-05) as `receive`, the cable taken out during the first thumbnail page: A's 180-frame deadline runs out (link error, message `$0C`), B's own wait runs out too | 76 |
| `send_male_to_female` | (2026-12-05) as `send`, both owners given a sex first by the game's profile editor (A male, B female): the last DATA byte (`data_index` 4095, `$CFFF`) carries A's `$DA56` = `$01`, and B counts a photo received from a boy (docs §13, §14) | 4,103 |
| `receive_male_from_female` | (2026-12-05) as `receive`, A male, B (the giver) female: the last DATA byte is `$02` | 15,854 |

**Evidence and limits.**
* The byte values and their order follow from the ROM code (docs §14, labelled **code**); these logs show them **in the emulator** (**observed**). The *timing* (frames, the length of the SYNC loops) is the emulator's.
* A BGB-to-BGB exchange (two BGB instances joined with `-listen` / `-connect`; docs §16.6, `roms/jp_rev_a/experiments/bgb/results/link_run1.txt`, `link_intl_run1.txt`, `link_counters.txt`) gives the same SRAM result; BGB was not made to log the bytes.
* On real hardware the exchange is now recorded byte by byte (`real_datalogs/`, below): every byte value and every phase of the emulator logs appear there, in the same order (docs §14.10).
* On screen the exchange is LINK > TRANSFER > SEND / RECEIVE (Japanese つうしん > こうかん > あげる / もらう), the end screens read sent / received + GOOD (あげました / もらいました + よろしい).

## real_datalogs — logic-analyser captures of real Game Boys (the owner, 2026-12-04)

The owner probed the link port of a camera (`SOUT`: its serial out, `SIN`: its serial in, `CLOCK`) with a Saleae logic analyser at 24 MHz and kept the raw captures, `Game_Boy_Camera_picture_exchange.sal` (two real cameras, 308 s of exchanges) and `Game_Boy_Camera_print_sessions.sal` (a camera and a Pocket Printer, 181 s, eight print jobs). `tools/sal_read.py` reads `.sal` files without the Saleae software (the format is not documented: reverse-engineered here and self-checked on every chunk), and `tools/real_link_logs.py` turns the two captures into byte logs and a report:

    python3 tools/real_link_logs.py        # -> real_datalogs/{picture_exchange_bytes,picture_exchange_bursts,print_sessions_packets}.csv, report.txt

| file | what |
|---|---|
| `picture_exchange_bytes.csv` | every byte of the camera-to-camera capture: time, burst, the byte on `SOUT`, the byte on `SIN` (95,240 bytes) |
| `picture_exchange_bursts.csv` | one row per burst (bytes less than 0.3 s apart), read with docs §14.3: hello and info bytes, or a request (prelude, command, SYNC until the first non-zero byte, DATA), its duration and byte period |
| `print_sessions_packets.csv` | one row per printer packet (1,005): command, length, checksum, the printer's `$81` and status, time, gap since the previous packet, the PRINT arguments |
| `report.txt` | the summary below |

**What the camera-to-camera capture shows** (`report.txt`; docs §14.10):
* 15 photos given, 11 of them in exchanges led by the sender and 4 led by the receiver; the cameras' hello `$29` / `$12`, the info byte with the receive bit, the prelude, the command (`$4n` photo *n*, `$80` thumbnail page), the SYNC loop and the 4,097 or 2,049 DATA exchanges are those of the code (§14.3), byte for byte.
* **Receiving works on real Game Boys.** A player who chooses RECEIVE and presses A first leads the exchange; the other camera becomes the sender whatever its player had chosen, its album is browsed page by page, and its player confirms each photo with A or refuses with B (`$EF` in the SYNC loop, seen twice: the receiver went back to the thumbnails and asked again). The six thumbnail pages arrived 174.2 to 177.8 frames after their request, 2.2 to 5.8 frames before the 180-frame deadline; in BGB they arrive late (README, the Game Genie code is for emulators).
* While the sender's player decides, the SYNC loop runs 1,802 to 7,550 exchanges (about 2.5 to 10.6 s); a hello with no camera answering reads `$00` (the partner was not on the link screen).
* A byte exchange takes 1.404 to 1.442 ms in the DATA phase (8 bits at 8,192 Hz = 0.977 ms, then the code's pause).

**What the camera-to-printer capture shows** (docs §17.11): 6 INIT, 68 DATA (640 bytes each, uncompressed), 8 PRINT and 923 INQUIRY packets, every checksum good, every reply `$81` + status; PRINT arguments `01 13 E4 40`, `01 03 E4 40` and a long job in three PRINTs `01 10`, `01 00`, `01 00` (3 + 7 + 5 bands); the printer reports busy (`$06`) at the first INQUIRY after PRINT and for 13.4 to 14.6 s for a 9-band photo with its feeds, the camera asking every 100.5 ms; bytes inside a packet 1.10 to 1.34 ms apart.
