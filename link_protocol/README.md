# link_protocol — the Game Link photo exchange: emulator logs and real captures

Two kinds of logs: `real_datalogs/`, **logic-analyser captures of real Game Boys** (a camera-to-camera session and a camera-to-printer session, section below), and `sniff_logs/`, byte logs between **two emulated cameras** (this section).

**What the emulator logs are.** Byte logs of the photo exchange between **two emulated cameras**: two instances of the project's link-capable emulator core (`coverage/src/gbcov8.c`, API `gb_run_link` / `gb_link_*`) joined by a modelled cable. They are **not captures of a physical Game Link Cable**. The protocol write-up is docs §14 of the findings README.

**How to reproduce them** (they replace the logs of 2026-10, which a host script that was not kept had made):

    python3 tools/core_link_retail.py jp ROM SAVEDIR --sniff link_protocol/sniff_logs

* ROM: Pocket Camera (Japan) (Rev A), SHA-256 `b179a1db02e540547f0ac78b09ebc4085a84f806a97857bc863d5ac41f07a9a2` (md5 `fdcfe686cf4df461e870b6e53b2b5a8b`); the tool takes the international and Gold ROMs too (`us`, `gold`).
* SAVEDIR: the synthetic saves of `tools/make_synthetic_seed_saves.py` (`coverage/save_conditions.md`; the saves are not in the repository, their generator is): `CE10785322` (20 photos), `CE10063189` (no photo), `CE10238211` (30 photos, a full album). No real camera save is used.
* The cable model: the two cores run in turn, 16 CPU cycles at a time; a byte is carried when the clock unit starts it and the other unit is armed, else the clock unit reads `0xFF`. The keys are fixed key paths from power-on (listed in the tool's docstring); the sensor model of the core is on, at its default light.
* The same run writes a coverage file (not kept in the repository) and the report `roms/jp_rev_a/trace/link_core_jp.csv` (end screen, bytes moved and photo count of each unit). Logging the bytes does not change the run: the report is byte-identical with and without `--sniff`.

**Columns** (one row per serial byte; unit A = the initiator, the unit that presses A first on the link screen; the states are read when the clock unit starts the byte):

| column | meaning |
|---|---|
| `n`, `frame` | exchange number; frame of the clock unit since power-on |
| `master`, `master_tx`, `master_rx` | unit (A or B) that clocked this byte, the byte it sent, the byte it received |
| `phase` | from the clock unit's `0xDC44` (connected) and `0xDC51` (stage): HELLO (stage 0, not connected), INFO (stage 1, not connected), PRELUDE (stage 1), COMMAND (2), SYNC (3), DATA (stage 0, connected) |
| `initiator_tx`, `responder_tx` | the same byte pair per role |
| `data_index` | DATA rows: `0xDC4C:0xDC4D` before the byte; the byte is stored at `0xC000 + data_index` by each receiver (`first(not stored)` = the dummy first exchange, index `0xFFFF`) |
| `A_stage`, `B_stage`, `A_cmd`, `B_cmd_rx`, `A_ready`, `B_ready` | `0xDC51` of each unit, `0xDC56` of A, `0xDC59` of B, `0xDC5B` of each |
| `delivered` | 1 if the other unit was armed and took the byte, 0 if the clock unit read `0xFF` |

**Logs** (A = initiator, B = responder):

| log | scenario | rows |
|---|---|---|
| `send` | A (20 photos) sends photo 0 to B (empty album): HELLO, INFO (`0x14` / `0x00`), command `0x40`, SYNC, 4,097 DATA | 4,103 |
| `receive` | A (empty album, Right = receive) browses B's thumbnails (command `0x80`: one page, 2,048 bytes), requests photo 0 (`0x40`); B confirms after 9,677 SYNC exchanges (the dialog on screen). The last 7 rows are B's later hellos, with nobody answering | 15,854 |
| `receive_B_confirm` | as `receive`, but B refuses with B in the confirmation dialog (`0xEF` in SYNC): A goes back to browsing (`0x80` again), requests again, is refused again, browses | 16,952 |
| `receive_B_browse` | A presses B while browsing: command `0xEF`, both units back to the main menu (mode `0x06`) | 2,073 |
| `send_to_full` | A sends to a full album: the info byte `0x5E` (30 photos + the album-full bit 6) ends the exchange after 2 bytes | 2 |
| `cable_pulled` | as `send`, the cable taken out once 64 bytes have moved: from then on the clock unit reads `0xFF`; both units end in state `0x13` of mode `0x0E` | 66 |
| `no_partner` | A presses A with no other unit: each hello reads `0xFF` and A re-arms as responder (docs §14.7) | 3 |
| `receive_scroll` | (after the real capture) A (empty album) browses B's full album (30 photos) with the D-pad: pages `0x80`, `0x99`, `0x9A`, `0x9B` (page change forward, pages 1-3; the last page's positions 30-31 drawn blank), asks for photo 25 (`0x59`), B confirms; the last 13 rows are later hellos | 14,454 |
| `receive_cable_pulled` | as `receive`, the cable taken out during the first thumbnail page: A's 180-frame deadline runs out (link error, message `0x0C`), B's own wait runs out too | 76 |
| `send_male_to_female` | as `send`, both owners given a sex first by the game's profile editor (A male, B female): the last DATA byte (`data_index` 4095, `0xCFFF`) carries A's `0xDA56` = `0x01`, and B counts a photo received from a boy (docs §13, §14) | 4,103 |
| `receive_male_from_female` | as `receive`, A male, B (the giver) female: the last DATA byte is `0x02` | 15,854 |

**Evidence and limits.**
* The byte values and their order follow from the ROM code (docs §14, labelled **code**); these logs show them **in the emulator** (**observed**). The *timing* (frames, the length of the SYNC loops) is the emulator's.
* A BGB-to-BGB exchange (two BGB instances joined with `-listen` / `-connect`; docs §16.6, `roms/jp_rev_a/experiments/bgb/results/link_run1.txt`, `link_intl_run1.txt`, `link_counters.txt`) gives the same SRAM result; BGB was not made to log the bytes.
* On real hardware the exchange is now recorded byte by byte (`real_datalogs/`, below): every byte value and every phase of the emulator logs appear there, in the same order (docs §14.10).
* On screen the exchange is LINK > TRANSFER > SEND / RECEIVE (Japanese つうしん > こうかん > あげる / もらう), the end screens read sent / received + GOOD (あげました / もらいました + よろしい).

## real_datalogs — logic-analyser captures of real Game Boys

The link port of a camera was probed (`SOUT`: its serial out, `SIN`: its serial in, `CLOCK`) with a Saleae logic analyser at 24 MHz. The raw captures are `Game_Boy_Camera_picture_exchange.sal` (two real cameras, 308 s of exchanges) and `Game_Boy_Camera_print_sessions.sal` (a camera and a Pocket Printer, 181 s, six print jobs, eight PRINT packets). `tools/sal_read.py` reads `.sal` files without the Saleae software (the format is not documented: reverse-engineered here and self-checked on every chunk), and `tools/real_link_logs.py` turns the two captures into byte logs and a report:

    python3 tools/real_link_logs.py        # -> real_datalogs/{picture_exchange_bytes,picture_exchange_bursts,print_sessions_packets}.csv, report.txt

| file | what |
|---|---|
| `picture_exchange_bytes.csv` | every byte of the camera-to-camera capture: time, burst, the byte on `SOUT`, the byte on `SIN` (95,240 bytes) |
| `picture_exchange_bursts.csv` | one row per burst (bytes less than 0.3 s apart), read with docs §14.3: hello and info bytes, or a request (prelude, command, SYNC until the first non-zero byte, DATA), its duration and byte period |
| `print_sessions_packets.csv` | one row per printer packet (1,005): command, length, checksum, the printer's `0x81` and status, time, gap since the previous packet, the PRINT arguments |
| `capture_replay.csv` | the 17 requests of the camera-to-camera capture replayed in two linked cores (`tools/jp/link_capture_replay.py`): the wire bytes against the capture, the counters `DA9A-DA9F` before and after |
| `capture_replay_bgb.csv` | the 15 transfers replayed in linked BGB pairs (`tools/jp/link_capture_replay_bgb.py`): the counters and `F12-F14` against the core |
| `report.txt` | the summary below |

**What the camera-to-camera capture shows** (`report.txt`; docs §14.10):
* 15 photos given, 11 of them in exchanges led by the sender and 4 led by the receiver; the cameras' hello `0x29` / `0x12`, the info byte with the receive bit, the prelude, the command (`0x4n` photo *n*, `0x80` thumbnail page), the SYNC loop and the 4,097 or 2,049 DATA exchanges are those of the code (§14.3), byte for byte.
* **Receiving works on real Game Boys.** A player who chooses RECEIVE and presses A first leads the exchange; the other camera becomes the sender whatever its player had chosen, its album is browsed page by page, and its player confirms each photo with A or refuses with B (`0xEF` in the SYNC loop, seen twice: the receiver went back to the thumbnails and asked again). The six thumbnail pages arrived 174.2 to 177.8 frames after their request, 2.2 to 5.8 frames before the 180-frame deadline; in BGB they arrive late (README, the Game Genie code is for emulators).
* While the sender's player decides, the SYNC loop runs 1,802 to 7,550 exchanges (about 2.5 to 10.6 s); a hello with no camera answering reads `0x00` (the partner was not on the link screen).
* A byte exchange takes 1.404 to 1.442 ms in the DATA phase (8 bits at 8,192 Hz = 0.977 ms, then the code's pause).

**What the camera-to-printer capture shows** (docs §17.11): 6 INIT, 68 DATA (60 of 640 bytes, uncompressed, and 8 empty ones), 8 PRINT and 923 INQUIRY packets, every checksum good, every reply `0x81` + status; PRINT arguments `01 13 E4 40`, `01 03 E4 40` and a long job in three PRINTs `01 10`, `01 00`, `01 00` (3 + 7 + 5 bands); the printer reports busy (`0x06`) at the first INQUIRY after PRINT and for 13.4 to 14.6 s for a 9-band photo with its feeds, the camera asking every 100.5 ms; bytes inside a packet 1.10 to 1.34 ms apart.
