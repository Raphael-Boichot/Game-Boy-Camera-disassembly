[README](../README.md) · [Section index](index.md)

## 14. Game Link Cable photo exchange: protocol and SRAM effects (logged between two emulated cameras)

*Status of this section.* The byte values and state machines come from the ROM code (`00:2AE9-2E7A`, `07:4000-51B6`, `02:462F`, `07:4A17`, `07:4ADA`); every claim was then **run** on two instances of the emulator core joined by a modelled cable (§13.1; the link-capable core is `coverage/src/gbcov8.c`, the host script that clocks the two units is `tools/core_link_retail.py` for the three retail ROMs, `tools/kitty_core_link.py` for the Hello Kitty ROM; the first host, of 2026-10, was not kept) and compared with the SRAM of both units before and after. Seven scenarios are logged byte by byte (`link_protocol/sniff_logs/*.csv`, one row per byte exchange, regenerated 2026-12-01 by `tools/core_link_retail.py jp … --sniff`; these are emulator logs, not captures of a physical cable); the simultaneous-press case (14.7) was observed but not logged. A BGB-to-BGB exchange (docs §16.6, both ROMs) gives the same SRAM result; BGB was not made to log the bytes and no physical cable was recorded (the owner's exchange between real Game Boys completes, §14.9), so the *timing* figures below are still the emulator's (marked "emulator"), and the *byte values and the order* follow from the ROM. Labels: **code** = read in the ROM, **observed** = seen in the two-core runs, **inferred** = reasoning only.

### 14.1 What the exchange does (summary)

* The Pocket Camera moves **one photo per session** between two cameras. The photo **leaves the sender's album** (the vector entry becomes `FF`; the pixels stay in the slot until overwritten) and **enters the receiver's album as a new photo** with the sender's own tag (owner ID, name, comments, image checksum) plus three reception counters (`F12-F14`). **observed**, five sender/receiver pairs, a receiver-initiated session, and a 3-hop chain.
* One unit is the **initiator** (the player who presses A on the link screen, mode `$0E`, state 1). Its own Left/Right choice (`$D5F5`: Left = *send*, Right = *receive*) decides the roles of **both** units. The other unit (the **responder**) just waits armed; its own Left/Right choice is ignored and overwritten (`07:418A` copies the protocol role `$DC52` into `$D5F5`). **observed**: with the responder pressing Left, nothing or Right, the result is identical.
* The initiator is also the only unit that sends **commands**; the responder only answers. The unit that **sends the photo always confirms with A** (the confirmation dialog of state 5 for an initiator-sender, state 14 for a responder-sender); B in that dialog refuses (the requester returns to its browse screen).
* On the wire every byte is exchanged **full duplex**, and the two units **alternate as clock master for each byte**. A whole photo is 4,103 exchanges (4,096 data + 7 protocol exchanges); a thumbnail page is 2,055. About 5.9 s and 2.9 s (emulator).

### 14.2 Physical layer and timing (code, observed)

* Standard DMG serial port. Master = `SC=$81` (internal 8,192 Hz clock, one byte = 4,096 CPU cycles = 0.98 ms); slave = `SC=$80` (external clock), armed in advance.
* **Strict alternation.** After each byte the serial IRQ (`00:2AE9`) re-arms `SC=$80` and flips `$DC43`. The unit whose `$DC43` is then 1 starts the timer (`TAC=$06`, 65,536 Hz, `TIMA=$EE`: 18 ticks = 275 µs); the timer IRQ (`00:2D50`) stops it and writes `SC=$81`, which makes this unit the master of the next byte. The other unit stays armed as slave. Hence in the logs the master column goes A, B, A, B, … (exceptions: after a half-size page, and at the start of a request, see 14.4).
* Because a shift register holds the byte just received, a byte that the IRQ does not reload is **echoed** back on the next exchange (seen in the dummy first data exchange, which carries the last SYNC bytes).
* Cost measured on the emulator: 5,981 cycles per exchange (1.43 ms, ~700 bytes/s) including IRQ latency and the 275 µs timer delay. **emulator**.
* The serial vector `$0058` jumps through the table at `$0385` indexed by `FFC6` (1 = camera link `00:2AE9`, 0 = printer driver `00:0F16`). Link set-up `00:2D5F` (called by `07:4119` on first entry of the link screen) sets `SB=$12`, `SC=$80`, clears `$DC43-$DC5E`, sets both buffer pointers to `$C000`, `TIMA=TMA=$EE`, `TAC=2` (stopped) and `IE |= $0C` (serial + timer). Link tear-down `00:2DD8` (B button on the link screen) or `00:2CEF`.

### 14.3 Handshake and roles (code, observed)

Exchange numbers are those of the logs `send` (sender = initiator) and `receive` (receiver = initiator); `M` = clock master of that byte.

| # | Phase | M | Bytes (initiator → responder, responder → initiator) | Meaning |
|---:|---|---|---|---|
| 0 | HELLO | initiator | `$29` , `$12` | The initiator (A pressed, `07:414D` → `00:2DED`) sets `DC54 := own count \| $40 if own album full`, sends `$29` with `SC=$81`. The idle responder always has `SB=$12`, `SC=$80`. On `$12` the initiator sets `DC45=1`, `DC51=1`; on `$29` the responder accepts if `DC45 = 0`. Any other byte (`$FF`: nobody listening) makes a unit re-arm as responder (`SB=$12`, `DC45=0`): **no error, no time-out**, the link screen simply stays at state 1, press A again. `$55` is accepted like `$12` (sets `DC5D`) but no code sends it (BGB with a partner patched to answer `$55`: the exchange ends as with `$12`, §16.19). |
| 1 | INFO | responder | `DC54` of each side | **Info byte**: bit 7 = "I want to receive" (set on the initiator only: `07:4146` ORs `D5F5≠0` into `DC55` when A is pressed), bit 6 = own album full (`D561 ≥ 30`), bits 0-5 = number of photos (`D561`). Observed: `$14` (20 photos), `$00`, `$5E` (30 photos, album full); `$80` (receive, 0 photos). |
| (idle) | | | *no traffic* | After INFO both units are *connected* (`DC44=1`) and stay silent until the initiator's player chooses something. No time-out while the players choose (observed waiting 32 s). Initiator screen: state 3 (pick a photo to send / browse the peer's thumbnails); responder: state 10 then 11 (wait for a command). |
| 2 | PRELUDE | initiator | `$00 , $00` (ignored) | Started by `00:2E0E` / `00:2E41` (they write `SC=$81` at once, no timer). Also repeated at the start of **every** later request. |
| 3 | COMMAND | responder | initiator's `DC56` , responder's `DC56` (`$00`) | **Command byte**, see 14.5. The responder stores it in `DC59`; both set the byte count (`DC47 = $10` for a photo, `$08` for a thumbnail page) and the argument `DC5A = byte & $3F`. `$EF` = cancel (14.7). |
| 4… | SYNC | alternating | `DC5B` of each side (`$00` not ready, `$01` ready, `$EF` cancel) | Ready loop: each unit keeps sending its `DC5B` until it has seen a non-zero byte from the peer (or has itself sent a non-zero one: latch `DC5C`). The unit that must prepare something (the sender: load the photo, show the dialog and wait for A) keeps `DC5B=0` meanwhile; with a responder-sender this loop ran for 9,677 exchanges in the log `receive` while the confirmation dialog was on screen (observed, emulator timing). |
| next | DATA (dummy) | | echoes | First exchange of the bulk phase: the index is `$FFFF`, so **nothing is stored**, and the buffer byte 0 is loaded into `SB`. |
| then | DATA | alternating | `[$C000+k]` of each side | **4,096 exchanges** (photo) or **2,048** (thumbnail page). In exchange *k* each unit stores the received byte at its own `$C000+k` and loads `$C000+k+1` (`00:2C88-2CAB`; `DC4C:DC4D` = k, big-endian). Both buffers travel; **only the sender's is meaningful**, the receiver's buffer content (leftover graphics) goes back to the sender and is discarded. |
| end | | | | When `DC4C` reaches `DC47`: photo (`$10`) → tear-down `00:2CEF` (`DC44=DC45=…=0`, `SB=SC=0`, `IE` serial/timer off, `DC4E=1` "ended"); thumbnail page (`$08`) → `00:2CC7`: back to the PRELUDE stage (`DC51=1`, `DC4F=1` "half done") so that the initiator can issue the next command on the same connection. |

**Role decision** (code `00:2B3A-2BA4`, observed, all eight combinations of Left/Right × album states were run). `rx` is the peer's info byte.

| Unit | Rule |
|---|---|
| initiator | receiver if its own `DC55` bit 7 is set (it pressed Right), otherwise sender |
| responder | **receiver if the peer's info byte has bit 7 clear, sender if set** (own choice ignored) |

Refusals right after INFO (both units run the test, so each shows a message): receiver with `album full` (`DC54` bit 6) → `DC50=1`; sender whose peer has `album full` → `DC50=2`; receiver whose peer has **no photo** (`count=0`) → `DC50=3`; sender with an **empty album** → `DC50=4`. Bank 7 maps `DC50` through the table `07:4186` = `09 09 0A 0B` into the message index `$DBCF` and goes to state 18/19 (error screen). Observed pairs: (sender, full receiver) → sender `2`, receiver `1`; (empty sender, receiver) → sender `4`, receiver `3`. Only **two** exchanges (HELLO, INFO) cross the cable in these cases.

### 14.4 Mode `$0E` (bank 7 `7:4000`), states seen on each side (observed)

| Flow | Initiator | Responder |
|---|---|---|
| initiator **sends** | 1 → 3 (pick own photo) → 4 → 5 (confirm A / B) → 6 → 8 (bulk) → **9** (done) → 0 | 1 → 10 → 11 (wait for command) → 16 (bulk) → **17** (done) → 0 |
| initiator **receives** | 1 → 3 (**browse** the peer's thumbnails; stays here while paging) → 4 → 7 (wait) → 8 (bulk) → **9** → 0 | 1 → 10 → 11 ⇄ 12 (serve one thumbnail page, repeated) → 13 → 14 (confirm dialog, A/B) → 15 → 16 (bulk) → **17** → 0 |
| error | 18 → 19 (message `$DBCF`; the abort cases of 14.3 were seen ending in 19, the time-out in 18) | idem |

States 9 and 17 are the same code (`07:45FD`, `07:48A1`): `call 07:4ADA` (**transferred counter +1, both roles**), then `$D5F5 ≠ 0` (this unit received): `07:4A17` (received counters) and `02:462F` (store the photo as a new one); `$D5F5 = 0` (this unit sent): delete the sent photo (`02:452A`, `02:44FB`). This answers the open question of §3.3: **the only callers of `02:462F` are the two "transfer finished" states of the link-cable exchange**.

**Screens of mode `$0E` (BGB, C; `tools/jp/exchange_screens_check.py`, `roms/jp_rev_a/experiments/unidentified/mode0E_exchange_screens_vs_unref.png`, 2026-10-13).** BGB's VRAM at the end of real linked exchanges (sender on `link_protocol/saves/flow1_A_sender_before.sav`, receiver on `flow1_B_receiver_before.sav`, `bgb_link.py`; states 8 / 16 at 100-450 frames after the confirm) equals the ROM bytes that the setup states copy, exactly (1.000): state 0 (`07:402E`, the choice screen あげる / もらう): tiles `19:4000` / `4800` / `5000` to `$9000` / `$8800` / `$8000`, map `23:7780` with 160-byte strips `23:77A0` / `79C0` / `7A60` over `$9820`; states 6 and 10 (`07:44F4`, `07:4645`: the stand-by screen of the bulk states 8 and 16): tiles `15:6C00` (`$9000`, 0x800), `15:7400` (`$8800`, 0x700), `15:7C00` (`$8000`, the sprites, 0x400), map `24:5180` (`$9800`), second map `24:53C0` (`$9C00`; `22:6340` on the international ROM); states 9 / 17 (the result screens `Link_ShowScreenA` `07:4AF9`, "あげました", for the sender and `Link_ShowScreenB` `07:4B5E`, "もらいました", for the receiver): tiles `1C:5E60` / `1C:6660` / `1C:6D50`, maps `26:5340` / `26:6540`. The Japanese stand-by screen draws 任天堂 and a scrolling つうしん with 32 sprites (tiles 0-34 and 36-48); the international one shows Peach and Wario (checklist C09) with a scrolling "transferring". The alternate set `14:4000` / `23:5CC0` of §16.24 (3) is loaded by none of these screens. A run on `flow1_A` / `flow1_B` takes about 55 s of wall time per pair; the exchange itself is over about 500-600 frames after the confirm.

**An unused second version of the stand-by screen (not in the TCRF checklist, I).** `14:4000-502F` (259 tiles) and the tile map `23:5CC0-5F03` draw a version of the stand-by screen that **no code loads** and that is **byte-identical in the Japanese and international ROMs**: what looks like the same print (by eye) in a closer crop, over the same band "アイデアがいっぱい", with the large 任天堂 made of background tiles instead of sprites and without the scrolling つうしん label; the picture is 16 tiles wide (20 in the shipped screen) and its tile list is de-duplicated and descending (§16.24 (3) has the map layout, the loader search and the reader of the stray pointer). The checklist row C09 covers the shipped screens only; which version is older is not known. **Settled by the owner (2026-11-29): an alternative stand-by screen of the image exchange, unused.** The prototype holds neither the map nor the tile set (a byte search of 2026-11-29: none of the 36 non-blank 16-byte rows of the map and 6 of the 235 non-blank tiles are found anywhere in it, C). A second unused screen, a one-page main menu with the seven items on one page, is documented in §16.25.1.

![The shipped stand-by screen (BG layer from BGB's VRAM) against the unused rendering, same palette](../roms/jp_rev_a/experiments/unidentified/mode0E_exchange_screens_vs_unref_same_palette.png)

*Same palette for both: the shipped screen's background layer rebuilt from BGB's VRAM (`15:6C00` / `15:7400` + map `24:5180`, no sprites) and the unused `14:4000` + `23:5CC0`. Tools: `tools/jp/exchange_screens_check.py` (BGB VRAM check and both figures), `tools/jp/map_23_5CC0_screen.py`.*

![The stand-by screen of the image exchange in BGB on the Japanese and the international ROM, and the unused set 14:4000 + 23:5CC0](../roms/jp_rev_a/experiments/unidentified/mode0E_exchange_screens_vs_unref.png)

*Left and middle: real BGB captures of a photo exchange (sender, state 8). Right: the unused set drawn straight from ROM bytes in four plain greys (its own palette is unknown; the game shows the shipped art inverted).*

### 14.5 Command byte, thumbnails and the buffer (code, observed)

| Byte | Sent by | Meaning |
|---|---|---|
| `$40 \| n` | initiator | Transfer **photo number n** (album position `n`, 0-29) = `07:4579` (initiator-sender: own photo `D5D8`) or `07:517C` (initiator-receiver: peer photo chosen in the browse screen). Observed: `$40` (photo 0), `$4B` (photo 11). |
| `$80 \| x` | initiator-receiver | Send a **thumbnail page**: the responder uses **bits 0-1 only** as the page number (page *p* = photos 8p … 8p+7, so at most 4 pages) and loads 8 thumbnails of 256 bytes = `$0800` bytes into `$C000-$C7FF` (`02:50CD`). The argument `DC5A = A >> 3` of `07:5169` also carries bits 3-4 of the caller's value, which the responder ignores: observed `$80` (page 0 at entry), `$99` (page 1), `$9A` (page 2), `$9B` (page 3), `$92` (page 2 again when the cursor wraps backwards). The page is a **look-ahead** for the cursor's direction. Verified byte for byte: the received buffer equals the sender's thumbnails `E00-EFF` of album positions 0-7. |
| `$EF` | either | Cancel (14.7). |

**Photo buffer** (4,096 bytes, `$C000-$CFFF` on both sides): `0000-0DFF` photo (3,584 B), `0E00-0EFF` thumbnail, `0F00-0F5B` tag, `0F5C-0FB7` tag echo = **the first `$FB8` bytes of the slot, unchanged** (loaded by `02:4C80`, `07:43F2`, `07:4766`); `0FB8-0FFE` = `00`; **`0FFF` = the sender's owner byte `$DA56`** (gender + blood type, `07:4409`, `07:477D`). Verified: after a transfer the receiver's `$C000-$CFB7` equals the sender's slot `000-FB7` and `$CFFF` equals the sender's `$DA56`.

### 14.6 SRAM effects, and the signature of an exchanged photo (observed, code)

Compared with a run of the same scenario without cable, only these bytes differ (settings/vector checksums and echoes aside):

| Where | Sender | Receiver |
|---|---|---|
| State vector `11B2-11CF` (+ echo `11D7-11F4`) | entry of the sent album position → **`FF`** (no compaction of the other entries); Magic/checksum `11D5-11D6` recomputed | first `FF` entry → **photo number** (`00` for slot 1), checksum recomputed |
| Slots | **none** (pixels, thumbnail and tag stay in the slot; it is only no longer listed) | first free slot gets the whole `$FB8` image, thumbnail and **both tag copies** |
| Counter `10BF-10C0` (photos **transferred**, BCD) | +1 | +1 (**both roles** count: the unlock test "transferred ≥ 15" counts sent plus received) |
| Counters `10C3` / `10C4` (received from a male / female owner) | unchanged | **+1 on `10C3` if the *sender's* owner byte has bit 0, on `10C4` if bit 1** (`07:4A17` reads `$CFFF`, which the transfer overwrote with the **sender's** `$DA56`). Observed: male sender → female receiver bumps `10C3` (not `10C4`). Cap `$99` (a save whose counters are all `99` does not change). |
| Settings block `10D7-10D8`, echo `11B0-11B1` | recomputed (counter changed) | recomputed |

**Tag of the received photo** (`F00-F5B`, copy `F5C-FB7`), compared with the sender's tag of the same photo: **only these bytes differ**: `F12`, `F13`, `F14` and the two checksum bytes `F5A-F5B` / `FB6-FB7`. Everything else is copied: owner **ID** `F00-F03`, **name** `F04-F0C`, gender/blood `F0D`, birth date `F0E-F11`, comments `F15-F2F`, copy flag `F33`, **image checksum `F34-F35` (stays valid: it matches the pixels)**. The hot-spot block `F36-F53` is **cleared** by `02:462F` (verified only on tags that had none; the clearing is in the code, `02:468B`), and `Magic` and both checksums are rewritten.

**The signature, therefore:**

1. **`F14 ≥ 1`**: the number of cable transfers the photo has been through (cap 99). A photo shot on this camera has `F12-F14 = 00 00 00`.
2. **`F12` = number of those hops whose *receiver's* owner was male** (`$DA56` bit 0 of the *receiving* camera, `02:4664`), **`F13`** = female receivers (bit 1). A receiver with an unset gender adds nothing to `F12/F13` but still `F14`.
3. The owner ID `F00-F03` (and name) is that of the **camera that shot the photo**, so it differs from the receiving camera's own owner block. On a camera that shot and then passed the photo on, the ID of the shooter is kept.
4. The three counters **travel with the tag** and keep accumulating on every further hop. Observed chain (male sender → camera with unset gender → female camera → male camera): `(F12,F13,F14)` = `0,0,1` → `0,1,2` → `1,1,3`.
5. The thumbnail carries **no** badge (the copy badge is only drawn for `F33 = 01`, album copy).
6. At camera level, `10BF` and `10C3/10C4` move as in the table above.

Not exchanged, therefore never in a received tag: the receiver's own owner ID, the hot-spot data (cleared).

### 14.7 Cancel, refusal, time-outs, unplugging (observed)

* **Receiver presses B while browsing**: the initiator sends `$EF` as command (log `receive_B_browse`: a COMMAND exchange with `$EF`); both units tear the link down (`DC4E=1`) and return to the main menu (mode 6).
* **Sender presses B in the confirmation dialog**: it puts `$EF` in `DC5B`; the SYNC exchange carries `$EF`, `00:2BFD` jumps to the "half done" path (`00:2CC7`), no data are transferred, and the requester **returns to its browse screen** with the link still up (log `receive_B_confirm`: the next command is the thumbnail request `$80` again).
* **Cable pulled during a transfer** (log `cable_pulled`): nothing is detected on the wire. Bank 7 counts a 16-bit frame counter `DA0B:DA0C` down once per frame (loaded with `$0200` = 512 frames when the bulk phase is set up, `$00B4` = 180 frames after a command has been issued or received) and when it reaches zero it shows the error screen with message `$0C` (state 18). **It is a deadline, not a per-byte watchdog**: it is not re-armed by progress. Observed: pulled during the bulk phase, the error came exactly when the remaining count had run out (469 frames after the unplug, the counter held `$01D5`). A photo needs about 350 frames (margin ~160); a thumbnail page needs about 175 frames against the 180-frame budget (**emulator timing**; a margin of 5 frames, so a slower real cable cycle would show this error; **inferred**, not tried on hardware).
* **Both players press A**: if one press precedes the other by 1-3 frames (tested) the first unit is the initiator and the session proceeds normally. If both are processed in the *same* frame (the harness's coincidence case) the first hello succeeds on one unit while the other has just started its own hello: the pair was once left inconsistent in an earlier host (one unit waiting in stage 1, `DC51=1`, whose `00:2DED` and `00:2DD8` then refuse to act). **Tested 2026-11-29 (C, two cores; `tools/core_link_both_a.py`, `roms/jp_rev_a/trace/link_both_a_jp.csv`):** both units press A in the same frame, unit 2 ahead by 0 to 15/16 of a frame in 16 steps, then by 1-3 frames. In 11 of the 16 same-frame phases and with every lag of 1-3 frames a normal session starts (unit 1 in `0E:03` PICK_PHOTO, unit 2 in `0E:0B` waiting); with unit 2 ahead by about 0.19-0.25 frame both stay in `0E:01` (no session on either side); with 0.31-0.62 frame both go to the result screen `0E:13` together. No phase leaves one unit in a session and the other out of it, and in every case B brings both units back to the link menu `06:01`. So the case is harmless: at worst nothing starts and the players press A again (I for real hardware, whose timing the core approximates).
* **Nobody listening** (log `no_partner`): the hello reads `$FF` (no partner or cable unplugged) and the unit re-arms as responder (`SB=$12`, `SC=$80`): no message, no time-out (observed).

### 14.8 SRAM of the two cameras after the first example (reproduce)

`link_protocol/saves/flow1_*` and `flow2_*` (not in the repository since 2026-11-02: save files hold photos and are supplied from outside): before/after images written by the emulator for the sender-initiates and the receiver-initiates scenarios (**emulator-generated, not real cameras**; each also carries the ~3.5 KB of normal boot-time changes, so diff them against the *unlinked* run or look only at the regions of 14.6). The log format is described in `link_protocol/README.md`.

### 14.9 The former open points (all settled, 2026-11-29)

* **Hardware / BGB confirmation of the byte timing and of the alternation** closed 2026-11-29: a BGB-to-BGB exchange gives the same SRAM result as the emulator (§16.6, row 7), and the owner's exchange between real Game Boys completes, the receive deadline met by a hair where BGB misses it (§13.9); the byte-level timing figures stay those of the emulator (BGB was not made to log the bytes; not needed).
* **Bits 3-4 of the thumbnail command and the count's bit 5** settled 2026-11-29 from the code (C): the picker's navigation table `LinkPick_Navigate_Tbl4E5D` (`07:4E5D`) gives the cursor target with bit 7 = the move leaves the page and bit 6 = it goes forward (`$C8`: forward to photo 8, `$81`: back to photo 1); `LinkPick_RequestRemotePage` (`07:5169`) shifts that byte right by 3 and `Link_QueuePageRequest` (`00:2E41`) ORs it with `$80`, so bit 4 of the command is the page-change flag, bit 3 the direction and bits 0-1 the page (`$99` = page change, forward, page 1; `$92` = page change, backward, page 2; `$80` at entry, where the index carries no flag). The responder keeps bits 0-1 only (`Album_LoadThumbPage_Far`, `02:50CD`, `and $18` on its own index), so the two flags are a by-product of the shift, not a protocol field. The count's bit 5 would need 32 photos: never set (the maximum is 30).
* **The `$55` hello, the `DC5D` flag and the page of photos 24-31** settled 2026-11-29 (C, code; the `$55` run of §16.19): `wLnkFlag55` (`$DC5D`) is written at `00:2B22`, `2D14` and `2DAC` and **read nowhere**, so the `$55` hello has no effect beyond ending the exchange as `$12` does. The last page: the responder fills every position of the page, a position past its album taking the thumbnail of slot 0 (`02:50DA`: `Photo_FindSlot_Far` fails, slot 0), but the picker draws by its own count (`LinkPick_LoadPageThumbs`, `07:4F4D`): positions below the partner's count show the received thumbnail, positions from the count to 29 the empty-slot frame `13:6400` (a dashed rectangle), positions 30-31 a blank (`$00`) block. So with 27 photos the page shows 24-26, three dashed frames and two blanks; the 5 extra thumbnails received are never drawn.
