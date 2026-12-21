[README](../README.md) · [Section index](index.md)

## 22. Exchanging a photo over the Game Link Cable: how the camera does it, and how to do the same

> **What this page is.** The guide to the photo exchange of the Game Boy Camera, from the first byte on the cable to the stored photo: what the camera does, and how to send it a photo or take one from it with your own program. It is written for a programmer who knows the Game Boy and a little C with GBDK-2020. The code blocks are C in the GBDK-2020 style, written for this page from the disassembly. Put end to end they form one small library.
>
> The complete reference (every variable, every state, the captures) is §14. The code of this page is checked by `tools/jp/link_guide_code_check.py`: it compiles the blocks, links the program to the unmodified Japanese ROM with an emulated cable, and compares both memories after four exchanges (§22.9).

Everything here is C (code, core and hardware) unless a line says otherwise. The protocol is the same on the Japanese, international and Gold ROMs (§14).

### 22.1 The exchange in a nutshell

* One photo crosses per session. The giver's album loses it, the taker's album gains it.
* The player who presses A first is the **initiator**. The initiator chooses *send* or *receive* for both cameras, and gives all the orders. The other unit, the **responder**, only answers.
* Every transfer on the cable moves one byte **each way** at once. The two units **take turns to clock**: the initiator clocks one byte, the responder the next, and so on.

```mermaid
sequenceDiagram
  participant I as Initiator
  participant R as Responder
  I->>R: HELLO 0x29 (answer 0x12)
  R->>I: INFO, one byte each way
  Note over I,R: silence while the player chooses
  I->>R: PRELUDE 0x00
  R->>I: COMMAND (the initiator's byte counts)
  Note over I,R: SYNC: 0x00 each way until one side sends 0x01 (or 0xEF: no)
  Note over I,R: DATA: 1 dummy byte, then 4,096 bytes each way
  Note over I,R: link closed, the taker stores the photo
```

*Figure (C, code and hardware). A session in which one photo crosses. The arrow starts at the unit that clocks the byte. SYNC and DATA alternate.*

A page of eight thumbnails uses the same four steps with 2,048 bytes, and leaves the link open for the next command. That is how a camera browses the album of the other one.

### 22.2 One byte, and whose turn it is

* The unit that clocks writes `0x81` to `SC`. The other has written `0x80` before, and waits.
* The clock is the normal 8,192 Hz one: a byte takes 0.98 ms.
* Before each byte that it clocks, the camera waits 18 ticks of the 65,536 Hz timer, **0.27 ms**. In that time the other side must read its byte, load the next one and write `0x80` to `SC`. Do the same: the camera needs that time too.

**The rule that keeps a program in step:** slow work is allowed only when it is *your* turn to clock, because the camera then simply waits. When it is the camera's turn, you have 0.27 ms. This is why the code runs a request with the interrupts off.

```c
#include <gb/gb.h>
#include <stdint.h>
#include <string.h>

static uint8_t my_turn;                /* 1: this unit clocks the next byte */
static uint8_t link_lost;              /* 1: the other unit has stopped     */

/* One byte each way. Then the other unit has the turn. */
uint8_t link_swap(uint8_t out) {
    uint16_t t;
    SB_REG = out;
    if (my_turn) {
        TMA_REG = TIMA_REG = 0xEE;     /* 18 ticks of 65,536 Hz: 0.27 ms, as the camera */
        IF_REG &= ~TIM_IFLAG;
        TAC_REG = 0x06;
        while (!(IF_REG & TIM_IFLAG)) ;
        TAC_REG = 0x02;                /* timer off */
        SC_REG = 0x81;                 /* our clock */
    } else {
        SC_REG = 0x80;                 /* the other unit's clock */
    }
    for (t = 0xFFFF; SC_REG & 0x80; )  /* bit 7 falls when the byte has crossed */
        if (!--t) { link_lost = 1; SC_REG = 0; break; }
    my_turn ^= 1;
    return SB_REG;
}
```

### 22.3 HELLO and INFO

The link screen of the camera waits with `0x12` in `SB`. A press on A sends `0x29`.

* `0x29` answered by `0x12`: connected.
* Any other answer: nobody is there. `0xFF` means no cable or no partner. `0x00` comes from a camera that is on another screen. There is no error message: try again.

The next byte, clocked by the responder, is the **info byte** of each side:

| Bit | Meaning |
|---|---|
| 7 | the initiator wants to **receive** (the responder leaves it at 0) |
| 6 | this album is full (30 photos) |
| 5-0 | number of photos in this album |

Both units then know who gives and who takes. They refuse, each with its own message, when the taker's album is full or when the giver has no photo. A refusal closes the link at once, so test the two bytes with the same rule before you go on.

```c
#define INFO_RECEIVE 0x80              /* set by an initiator that wants to take a photo */
#define INFO_FULL    0x40
#define INFO_COUNT   0x3F

/* The initiator's side. `info`: INFO_RECEIVE or 0, plus the number of photos. 1 = connected. */
uint8_t link_call(uint8_t info, uint8_t *peer) {
    uint8_t ok = 0;
    link_lost = 0; my_turn = 1;
    disable_interrupts();
    if (link_swap(0x29) == 0x12) {
        *peer = link_swap(info);
        ok = !link_lost;
    }
    enable_interrupts();
    return ok;
}

/* The responder's side: waits for a call (B gives up). `info`: the number of photos. 1 = connected. */
uint8_t link_answer(uint8_t info, uint8_t *peer) {
    link_lost = 0;
    do {
        SB_REG = 0x12; SC_REG = 0x80;
        while (SC_REG & 0x80) {
            vsync();
            if (joypad() & J_B) { SC_REG = 0; return 0; }
        }
    } while (SB_REG != 0x29);
    my_turn = 1;                       /* the responder clocks the info byte */
    disable_interrupts();
    *peer = link_swap(info);
    enable_interrupts();
    return !link_lost;
}

/* The camera's own test: 1 if the exchange can go on. `taking`: 1 if this unit takes the photo. */
uint8_t link_allowed(uint8_t taking, uint8_t mine, uint8_t theirs) {
    if (taking) return (theirs & INFO_COUNT) && !(mine & INFO_FULL);
    return (mine & INFO_COUNT) && !(theirs & INFO_FULL);
}
```

After INFO the cable is **silent** for as long as the player likes: no time-out runs.

### 22.4 A request: PRELUDE, COMMAND, SYNC

The initiator starts every request, and always with the turn on its side:

1. **PRELUDE.** One byte `0x00`, clocked by the initiator. It wakes the other side up.
2. **COMMAND.** Clocked by the responder. The initiator's byte is the order, the responder's is `0x00`.
3. **SYNC.** Both send `0x00` until one of them sends something else. That byte is the last one of the loop.

| Command | Meaning | Bytes that follow |
|---|---|---|
| `0x40 + n` | the photo number `n` (0-29) crosses | 4,096 |
| `0x80 + p` | send the thumbnails of page `p` (0-3: photos 8p to 8p + 7) | 2,048 |
| `0xEF` | goodbye: the link is closed | none |

The **giver** says when the data can start, because it has something to prepare:

* an initiator that sends has its photo ready, and answers `0x01` at once;
* a responder that sends shows the photo and asks its player: `0x01` for A, `0xEF` for B. The loop keeps running meanwhile, up to 7,550 bytes in the capture of real cameras.

After a refusal the link stays open, and the initiator can ask for another photo.

```c
#define CMD_PHOTO  0x40                /* + photo number, 0-29 */
#define CMD_PAGE   0x80                /* + page number, 0-3   */
#define LINK_NO    0xEF                /* cancel, or refusal   */

/* SYNC. `ready`: 1 = ready, 0 = wait for the other side, 2 = ask the player (A yes, B no).
   Interrupts are off here: draw the question before the call. 1 = the data follow. */
static uint8_t link_sync(uint8_t ready) {
    uint8_t tx, rx, k;
    do {
        tx = ready;
        if (ready == 2) {
            k = joypad();
            tx = (k & J_A) ? 1 : (k & J_B) ? LINK_NO : 0;
        }
        rx = link_swap(tx);
        if (link_lost) return 0;
    } while (!(tx | rx));              /* the first non-zero byte, on either side, ends the loop */
    return tx != LINK_NO && rx != LINK_NO;
}
```

### 22.5 The data

* The first byte of the data phase is a **dummy**: both sides drop it.
* Then byte `k` of each buffer crosses, for `k` from 0. Both buffers travel, but only the giver's means something. The camera sends back what lies in its buffer.
* After 4,096 bytes both sides close the link. After 2,048 (a page) the link stays open, and the initiator has the turn again.

**The camera counts frames.** It gives up when its deadline is over, even if bytes still arrive:

| What crosses | Deadline | Time between two real cameras |
|---|---|---|
| a photo | 512 frames (8.6 s) | 5.8 to 5.9 s |
| a page of thumbnails | 180 frames (3.0 s) | 174 to 178 frames |

A page leaves almost no slack. Keep the 0.27 ms wait, and nothing longer, inside the data loop.

**Pause after a page.** The camera's screen code looks once per frame whether the page has gone, and the next command erases that flag (`wLnkHalfDone`). A command that follows at once leaves the camera waiting for the end of a page that has already crossed, until its deadline. The camera itself waits 20 frames after a page before it goes on.

```c
/* `n` bytes each way from and to the same buffer. `keep`: 1 = store what arrives, 0 = this unit gives. */
static uint8_t link_data(uint8_t *buf, uint16_t n, uint8_t keep) {
    uint8_t b;
    link_swap(0x00);                   /* the dummy */
    while (n && !link_lost) {
        b = link_swap(*buf);
        if (keep) *buf = b;
        buf++; n--;
    }
    return !link_lost;
}

/* The initiator's request. `ready` 1 to give (our photo is in `buf`), 0 to take. 1 = done. */
uint8_t link_request(uint8_t cmd, uint8_t *buf, uint8_t ready) {
    uint8_t ok;
    my_turn = 1;
    disable_interrupts();
    link_swap(0x00);                   /* PRELUDE */
    link_swap(cmd);                    /* COMMAND */
    ok = cmd != LINK_NO && link_sync(ready)
         && link_data(buf, (cmd & CMD_PAGE) ? 0x0800 : 0x1000, !ready);
    enable_interrupts();
    return ok;
}
```

### 22.6 The responder

A responder waits for the PRELUDE as long as it takes. Then it must not leave the cable: after the COMMAND the initiator clocks the next byte 0.27 ms later. A byte that finds nobody ready is lost, and each side then waits for the other.

So a responder that gives, and must load a page or a photo first, loads it **during SYNC, on its own turn**.

```c
/* Fills `buf` for the command: a page of eight thumbnails, or a photo. Written by your program. */
typedef void (*link_loader)(uint8_t cmd, uint8_t *buf);

/* One request of the initiator, from the PRELUDE to the data. `load`: 0 for a responder that takes.
   Returns the command (LINK_NO: the initiator has left); `*done` = 1 when the data have crossed. */
uint8_t link_serve(uint8_t *buf, link_loader load, uint8_t *done) {
    uint8_t cmd, ready = 0;
    *done = 0;
    SB_REG = 0x00; SC_REG = 0x80;
    while (SC_REG & 0x80) vsync();     /* PRELUDE: no time-out, the player is choosing */
    my_turn = 1;
    disable_interrupts();
    cmd = link_swap(0x00);             /* COMMAND, our clock */
    if (link_lost) cmd = LINK_NO;
    if (cmd != LINK_NO) {
        if (load) {
            link_swap(0x00);           /* the first SYNC byte, the initiator's clock */
            load(cmd, buf);            /* our turn: the initiator waits as long as needed */
            ready = (cmd & CMD_PAGE) ? 1 : 2;      /* a page at once, a photo if the player agrees */
        }
        *done = link_sync(ready)
                && link_data(buf, (cmd & CMD_PAGE) ? 0x0800 : 0x1000, !load);
    }
    enable_interrupts();
    return cmd;
}
```

The deadline of a page (180 frames) already runs while the page is loaded, so the loading must take one or two frames at most. Prepare the thumbnails in advance.

### 22.7 The 4,096 bytes of a photo

The buffer is the photo slot of the save (§3.3), plus one byte.

| Offset | Bytes | What | What the taker does with it |
|---|---|---|---|
| `0x000-0xDFF` | 3,584 | the picture, 128 x 112, as 224 Game Boy tiles (16 a row) | stored |
| `0xE00-0xEFF` | 256 | the thumbnail, 32 x 32, 16 tiles (4 a row): the picture on lines 0-27, lines 28-31 at 0 | stored |
| `0xF00-0xF03` | 4 | the owner's ID, 8 digits, each stored as digit + 1 in 4 bits | stored |
| `0xF04-0xF11` | 14 | the owner's name (9), sex and blood type (1), birth date (4) | stored |
| `0xF12-0xF14` | 3 | travel counters | + 1 on `0xF14`; + 1 on `0xF12` or `0xF13` when the taker's owner is male or female |
| `0xF15-0xF2F` | 27 | the comment, in the camera's own characters | stored |
| `0xF33` | 1 | 1 = a copy made in the album | stored |
| `0xF34-0xF35` | 2 | sum and XOR of the 3,584 picture bytes | stored, not tested |
| `0xF36-0xF53` | 30 | the hot spots | set to 0 |
| `0xF54` | 1 | the frame number | stored |
| `0xF55-0xF5B` | 7 | `Magic` and the checksum of the block | written again |
| `0xF5C-0xFB7` | 92 | a second copy of `0xF00-0xF5B` | the same, on its own bytes |
| `0xFFF` | 1 | the sex and blood type of the **giver's** owner | counted: photos received from a male (bit 0) or female (bit 1) owner |

The taker tests nothing: whatever arrives becomes a photo. The two copies must therefore agree, because the camera changes each one separately.

`Magic` and the checksums of the block are written by the taker, so a program that sends does not compute them. A program that stores a photo in a real save must (§3.6).

```c
#define SHADE(p, x) ((((p)[0] >> (7 - (x))) & 1) | ((((p)[1] >> (7 - (x))) & 1) << 1))

/* The thumbnail: the mean shade of each 4 x 4 block, in a black frame. The camera does the same,
   with a pattern of two rounding offsets (0 and 8) where this code always adds 8. */
static void photo_thumbnail(uint8_t *s) {
    uint8_t x, y, i, j, sum, *t;
    const uint8_t *p;
    memset(s + 0xE00, 0, 0x100);
    for (y = 0; y != 28; y++)
        for (x = 0; x != 32; x++) {
            p = s + ((uint16_t)(y >> 1) << 8) + ((x >> 1) << 4) + ((y & 1) << 3);
            for (sum = 8, j = 0; j != 4; j++, p += 2)
                for (i = 0; i != 4; i++) sum += SHADE(p, i + ((x & 1) << 2));
            sum >>= 4;                 /* (sum of the 16 shades + 8) / 16 */
            if (x == 0 || x == 31 || y == 0 || y == 27) sum = 3;
            t = s + 0xE00 + ((y >> 3) << 6) + ((x >> 3) << 4) + ((y & 7) << 1);
            if (sum & 1) t[0] |= 0x80 >> (x & 7);
            if (sum & 2) t[1] |= 0x80 >> (x & 7);
        }
}

/* `s`: 4,096 bytes whose first 3,584 hold the picture. Fills the rest. `id`: 8 digits, 0-9. */
void photo_finish(uint8_t *s, const uint8_t *id) {
    uint16_t k;
    uint8_t sum = 0, x = 0;
    photo_thumbnail(s);
    memset(s + 0xF00, 0, 0x100);
    for (k = 0; k != 4; k++) s[0xF00 + k] = ((id[2 * k] + 1) << 4) | (id[2 * k + 1] + 1);
    for (k = 0; k != 0xE00; k++) { sum += s[k]; x ^= s[k]; }
    s[0xF34] = sum; s[0xF35] = x;
    memcpy(s + 0xF5C, s + 0xF00, 0x5C);
}
```

### 22.8 The four programs

With `slot` a buffer of 4,096 bytes, and the camera on its link screen:

```c
static uint8_t slot[0x1000];

/* 1. Our player presses A first and gives the photo that is in `slot`. */
uint8_t give_as_initiator(void) {
    uint8_t peer;
    if (!link_call(1, &peer)) return 0;             /* one photo to give */
    if (!link_allowed(0, 1, peer)) return 0;           /* the camera's album is full */
    return link_request(CMD_PHOTO | 0, slot, 1);
}

/* 2. Our player presses A first and takes photo `n`: the camera's player confirms. */
uint8_t take_as_initiator(uint8_t n) {
    uint8_t peer, i;
    if (!link_call(INFO_RECEIVE, &peer)) return 0;
    if (!link_allowed(1, INFO_RECEIVE, peer)) return 0;
    if (!link_request(CMD_PAGE | (n >> 3), slot, 0)) return 0;   /* 8 thumbnails: show them here */
    for (i = 0; i != 20; i++) vsync();                           /* the camera needs a pause after a page */
    return link_request(CMD_PHOTO | n, slot, 0);                 /* 0: refused, ask again */
}

/* 3. The camera's player presses A first and gives. */
uint8_t take_as_responder(void) {
    uint8_t peer, done;
    if (!link_answer(0, &peer)) return 0;
    if ((peer & INFO_RECEIVE) || !link_allowed(1, 0, peer)) return 0;
    link_serve(slot, 0, &done);
    return done;
}

/* 4. The camera's player presses A first and takes: `load` fills the pages, then the photo. */
uint8_t give_as_responder(uint8_t count, link_loader load) {
    uint8_t peer, cmd, done;
    if (!link_answer(count, &peer)) return 0;
    if (!(peer & INFO_RECEIVE) || !link_allowed(0, count, peer)) return 0;
    do {
        cmd = link_serve(slot, load, &done);
        if (cmd == LINK_NO) return 0;                /* the camera's player left with B */
    } while (!done || (cmd & CMD_PAGE));             /* until a photo has crossed */
    return 1;
}
```

**Good manners.** The camera deletes the photo that it gives. A program that takes one should store it before anything else. When it gives a photo, it may keep its own copy: nothing on the cable says so.

### 22.9 How this page was checked

`LCC=path/to/lcc python3 tools/jp/link_guide_code_check.py pocketcamera_jp.gb` compiles the C blocks with GBDK-2020 (4.3.0 here) and plays the four programs against the unmodified Japanese ROM, in two copies of the project's core joined by a cable (C, core). The camera starts from a new save with three photos.

| Program | Bytes on the cable | Result |
|---|---:|---|
| 1. we call and give | 4,102 | the camera has 4 photos; the new one is ours, with its travel counter at 1 |
| 2. we call and take photo 2 | 8,211 | our 4,024 first bytes are the camera's slot; the camera has 2 photos left |
| 3. the camera calls and gives | 4,103 | the same, with its photo 0 |
| 4. the camera calls and takes | 8,363 | as program 1; the question on our side was answered with A |

**What the camera changes in a photo it receives** (programs 1 and 4): `0xF14` and `0xF70` (the travel counter), `Magic` and the two checksums. Nothing else.

**What was not tried:** the programs of this page on a real Game Boy. The protocol itself is the one two real cameras used in the capture of §14.10, byte for byte.
