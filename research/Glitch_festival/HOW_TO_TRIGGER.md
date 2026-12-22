# Glitch festival — how to trigger every glitch from a save

This guide explains, for each glitch found, **which bytes of the save to change, to what, and which buttons to press** to see it,
and what happens then. Everything was run in BGB on the Japanese ROM (Pocket Camera, Rev A); entry 01 also on the international and Gold
ROMs. The detailed evidence (code addresses, sweeps of every value, contact sheets) is in the numbered entries `01`–`05` of this folder.

**Quick map**

| # | What you change | What you get | Crash? |
|---|---|---|---|
| 1 | a photo's **border number** | the Album B frame on your own photo, frames "No. 20" to "No. 255" made of garbage, broken digits | no |
| 2 | the **photo list** (state vector) | ghost photos (copies of slot 1), a "full" album, photos that come back after being deleted | no |
| 3a | a hot spot's **JUMP target** | jumps into Album B stock pictures, garbage "photos", targets read from the game's own RAM | no |
| 3b | a hot spot's **EFFECT number** | resets, hard crashes, endless transitions, nonexistent game modes | **yes** |
| 4 | a hot spot's **SOUND number** | silence (the sound engine refuses the stray ids) | no |
| 5 | the **animation border** | the Album B frame or garbage frames around the animation, broken digits in the editor | no |

---

## 0. Before you start

**Make a copy of your save.** None of these glitches erases photo data, but a ghost list hides your photos until you restore the
original file, and a crash on real hardware means turning the Game Boy off.

### The easy way: ready-made saves

```
python3 research/Glitch_festival/tools/make_glitch_saves.py MY_CAMERA.sav glitch_saves/
```

This writes 17 files, one per glitch, from your save (it needs at least 2 photos; 13 or more for `03_jump_wram_mode`, and at least one free
photo slot for the best `02_*` results). The original is never modified. Load one of them in an emulator (or write it to a flash cart)
**with the ROM it came from**, then follow the buttons given below. Each file name is listed in its section.

`tools/verify_ready_saves.py` replays all of them in BGB; `results/how_to/ready_saves_verified_jp.png` shows what each one gives
(built from a 10-photo save).

### The manual way: why a plain hex edit is not enough

The camera stores each important block **twice** (a primary copy and an echo) and protects each copy with the five letters `Magic` and
two checksum bytes. At power-on it checks both copies; a block whose copies are both bad is **reset** (border cleared, photo list emptied,
settings set to default), and the glitch never shows. So after changing a byte you must:

1. change the same byte in **both copies** (primary and echo);
2. recompute the **two checksum bytes** of each copy.

The checksum of a block is two bytes computed over the whole block, `Magic` included:

* first byte = `$4E` + the sum of all bytes, kept on 8 bits;
* second byte = `$54` XOR all bytes.

They are stored right after the block. (Same rule as `tools/sram_analyze.py ck` and Boichot's `checksum.m`.)

| Block | Primary copy (data, then 2 checksum bytes) | Echo copy | Used by |
|---|---|---|---|
| tag of photo slot *n* (*n* = 1-30) | `base+F00` … `base+F59`, checksum at `base+F5A` | `base+F5C` … `base+FB5`, checksum at `base+FB6` | glitches 1, 3, 4 |
| photo list (state vector) | `$11B2` … `$11D4`, checksum at `$11D5` | `$11D7` … `$11F9`, checksum at `$11FA` | glitch 2 (and 3a) |
| settings | `$1000` … `$10D6`, checksum at `$10D7` | `$10D9` … `$11AF`, checksum at `$11B0` | glitch 5 |

`base` = `$2000 + (n − 1) × $1000` (slot 1 = `$2000`, slot 2 = `$3000`, …, slot 30 = `$1F000`). Addresses are offsets in the 128 KB
`.sav` file.

`tools/glitch_save.py` does steps 1 and 2 for you:

```
python3 research/Glitch_festival/tools/glitch_save.py IN.sav OUT.sav border 0x13 --slots 1       # tag byte F54 of slot 1
python3 research/Glitch_festival/tools/glitch_save.py IN.sav OUT.sav vector "0001020304...1D"     # the 30 bytes of the photo list
python3 research/Glitch_festival/tools/glitch_save.py IN.sav OUT.sav check                        # validity of every block
```

(`set_hotspot` and `set_settings_byte` are available from Python for glitches 3-5; `make_glitch_saves.py` shows how.)

### Which slot holds which photo

A **slot** is a physical 4 KB area of the save; a **photo number** is what the album shows. The photo list at `$11B2` says, for each slot
1-30, which photo number it holds minus one (`$00` = photo 1 … `$1D` = photo 30), or `$FF` if the slot is free. Example: if byte
`$11B2 + 4` is `$00`, slot 5 holds photo 1.

### Buttons

The paths below start at the title screen. **VIEW** (みる) is the **Left** choice of the main menu on the Japanese ROM and the **Right**
choice on the international ROMs; everything after that is the same on both.

* **Album → photo menu** of photo 1: title **A**, **VIEW** + **A**, **A** (album), **A** (photo 1), **A** (photo menu).
* **SHOW menu**: title **A**, **VIEW** + **A**, **Right**, **A** (SLIDE SHOW / ANIMATION / HOT-SPOT).
* **STUDIO**: title **A**, **Down** (PLAY), **Select** (STUDIO page).

---

## 1. Photo border out of range — Album B frame, "No. 20" … "No. 255", garbage frames

**Byte:** tag offset `F54` of the photo's slot (echo `FB0`). Legal values `$00-$11` (the 18 frames); the game never checks it.

**Values to try** (files `01_border_*.sav`, all on photo 1):

| Value | What you see |
|---|---|
| `$12` | the **Album B frame** ("アルバム B / ポケットカメラ") on your own photo, numbered **No. 19** |
| `$13` | a garbage frame, **No. 20** |
| `$13`-`$62` | garbage frames No. 20 to No. 99, each different (ROM and RAM bytes drawn as tiles) |
| `$63`-`$76` | the tens digit turns blank: "No. 0" … "No. 9" with the arrow pushed aside |
| `$77`-`$7F` | the tens digit is drawn with pieces of the フレーム title ("レム", "No.") |
| `$80` | the real border No. 1 with a nonsense number (the table wraps: `n` and `n + $80` read the same frame) |
| `$92` | the Album B frame again |
| `$FF` | "No. 00" |

**Where to see it**
* **FRAME picker**: Album → photo menu of the photo, **Right** (FRAME icon), **A**. The frame and its number are shown at once.
* **Delete screen**: photo menu, **Down** (DELETE icon), **A**: the photo is drawn in its garbage frame (press **B** to cancel).
* **Printing** works and prints the garbage frame (in the core; not repeated in BGB).

**Spreading it by hand** (from the code, not run): in the FRAME picker, **Right** wraps from No. 18 back to No. 1 only because it tests
for the value 19; a photo that already sits at No. 19 or more never meets that test, so **Right walks through No. 20 … 255** and on to
No. 00 by hand (**Left** counts down the same way, except that from `$81` or more it jumps straight to No. 18); leaving the picker with the save option writes the value back with valid
checksums, and the photo carries it to another camera by link cable.

**International / Gold**: same values, same screens; `$12` is the "B album" frame, `$80` the Nintendo / GAME BOY border, and the broken tens
digits use pieces of the "wild" lettering. Gold differs from the international ROM on some garbage frames.

**Crash:** none in 694 runs (3 ROMs).

---

## 2. Photo list (state vector) — ghosts, a full album, resurrection

**Bytes:** the 30-byte photo list at `$11B2` (echo `$11D7`). Legal: each photo number `$00-$1D` once, `$FF` for free slots.

**What the game does with a bad list**
* At power-on, for each photo number 0, 1, 2 … only the **first** matching entry is renumbered; duplicates and values `$1E-$FE` keep their raw
  value.
* The photo count = every entry that is not `$FF`, **junk included**.
* A photo number with no matching entry is drawn from **slot 1** (the lookup fails and returns 0).

**Recipes**

| File | List | What you see (album: VIEW, A) |
|---|---|---|
| `02_vector_ghost_fill.sav` | every `$FF` replaced by `$40` | your photos first, then **ghost photos** (all slot 1's picture) up to 30; shooting (title **A**, **A**, **A** = shutter) says **"フィルムに空きが必要です"** (film full), のこり 00 |
| `02_vector_all_slot1.sav` | all 30 bytes `$00` | **30 copies of the photo in slot 1**; opening any of them shows slot 1. The other photos are only hidden: restore the original list to get them back |
| `02_vector_resurrect.sav` | photo 1's number written a second time in a free entry | normal album. Now **delete photo 1** (photo menu, Down, A, A), turn the camera off and on: **the hidden copy comes back as photo 1** |
| hand-made: 29 × `$40` + one `$FF` | | the album is all ghosts; shoot and save: the new photo is stored as photo 30, and after a power cycle it becomes **photo 1** |

**What does not work:** deleting a ghost does nothing (nothing is written). Deleting a real photo writes back the cleaned-up list, so the
junk partly disappears.

**Crash:** none in 109 runs.

---

## 3. Hot spots — jumps to ghosts (3a) and the crashing EFFECT byte (3b)

A hot spot is a place on a photo that plays a sound, a transition effect and a jump to another photo when you press **A** on it in the
hot-spot viewer (PICTRIP). Each photo has 5; the bytes of hot spot *k* (0-4) in the slot's tag (echo = +`$5C`):

| Offset | Meaning | Legal |
|---|---|---|
| `F36+k` | on (1) / off (0) | |
| `F3B+k`, `F40+k` | X, Y on the photo | X 0-14, Y 0-12 |
| `F45+k` | sound | 0-63, `$FF` off |
| `F4A+k` | **effect** | 0-6 (the picker), `$FF` plain swap |
| `F4F+k` | **jump target: a slot index** (slot − 1), not a photo number | 0-29, `$FF` off |

The ready-made saves put hot spot 0 of photo 1 at **(8, 7)**, which is where the pointer starts.

**To play it:** SHOW menu, **Down**, **Down** (HOT-SPOT), **A**, **A** (photo 1 in PICTRIP), then **A** on the hot spot.

### 3a. JUMP to a ghost (no crash)

The jump byte J is turned into a photo number when the photo is loaded: J below `$80` → "the photo number stored for slot J+1" (read from
the photo list in RAM **with no limit at 30**), J of `$80` or more → used as a photo number directly. A photo number of 30 or more means an
**Album B** picture.

| File / setting | What you see after A |
|---|---|
| `03_jump_albumB.sav`: a free list entry set to `$25`, J = that slot | the transition lands on an **Album B stock picture** (the night town, "しばらくお待ち下さい") from album A |
| list entry `$3C` (one past Album B) or `$40` | a **garbage "photo"** |
| `03_jump_garbage.sav`: J = `$80` (or `$FE`) | a garbage picture |
| `03_jump_wram_mode.sav`: J = `$6B` | J reads past the list into the **game's mode byte** (`$0C` in PICTRIP) → photo 12 = the 13th photo (with fewer than 13 photos: the "空き" empty picture) |
| J = `$1E` / `$1F` | read from the Game Face flag / the CoroCoro flag → photo 1 or 2 depending on your save |
| J = slot of a free entry (`$FF`) | nothing happens |

### 3b. EFFECT out of range: the crashes

The effect byte picks a transition routine from a table of 17 (`$FF`, `$00-$0F`) with no check. Values `$10`-`$7E` make the game
**jump to whatever address follows the table**; `n` and `n + $80` do the same thing; `$07`-`$0F` are real but unused transitions that work.

| File / value | What happens 5 seconds after A (BGB) |
|---|---|
| `03_effect_10_reset.sav` (`$10`, also `$14 $15 $18 $1A $26 …`) | **soft reset** to the title screen (copyright screen for `$5E $73`) |
| `03_effect_11_crash.sav` (`$11`, also `$12 $24 $28 $3F $43 $51 $5A`) | **hard crash**: the CPU runs WRAM (`$D405`), white screen, no key works |
| `$1C $1D $1E $38 $39 $3A $4C $4D $4E` | hard crash in the echo-RAM / OAM area (`$F405`, `$F539`) |
| `$2B $30 $52 $57 $60` | hard crash in video RAM |
| `03_effect_13_hang.sav` (`$13`, also `$1B $29 $37 $4B $62 $77 $7A`) | the transition **never ends**: the photo stays, the game is stuck |
| `03_effect_20_mode3D.sav` (`$20`) | the game's **mode byte becomes `$3D`** (the mode table has 34 entries, `$00-$21`) |
| `03_effect_2C_mode20.sav` (`$2C`, `$53`) | mode **`$20`** (a real mode, entered in a state it does not have), garbled screen |
| `$16 $33 $46` | garbled screen, the viewer still runs |
| `$17 $47` | back to the PICTRIP photo grid |
| `$1F $22 $27 …` (27 values) | nothing: the stray routine returns, no transition |

The full table (every value `$07-$FF`) is in `03_hotspot_jump_and_effect.md`. **These are the only real crashes found**, and
they need nothing but a valid save and normal play.

---

## 4. Hot-spot SOUND out of range — silence

**Byte:** `F45+k`. Values `$40-$7F` (and `$C0-$FE`) read the bytes after the 64-sound list; only 7 of them ask for a sound at all (`$5B $62 $69 $70
$77`: sound effects `$80-$9C`; `$71 $78`: noise sound 0), and the sound engine refuses those ids. **Result: no sound, no crash** (161 runs,
with the requests logged). Nothing to trigger; it is documented in `04_hotspot_sound.md` so nobody has to look again.

---

## 5. Animation border out of range — Album B frame and garbage around the animation

**Byte:** settings `$1060` (echo `$1139`); legal `$00-$11`. The animation also needs pictures in its list (`$1000-$102E`: photo number − 1
per frame, `$FE` = empty); the ready-made saves put photos 1-4 there.

| File / value | Animation player | Animation editor, FRAME No. |
|---|---|---|
| `05_anim_border_12.sav` (`$12`) | the animation plays inside the **Album B frame** | 19 |
| `$13-$7F` | garbage frames (some almost empty, some black blocks, stripes) | 20-99, then from 100 (`$63`) a **stray glyph** as tens digit (`05_anim_border_63_glyph.sav`) |
| `$7F`, `$80`, `$FF` | garbage, the real border, garbage | **00**, **01**, **00** (the number wraps on 7 bits) |

**Where to see it**
* **Player:** SHOW menu, **Down** (ANIMATION), **A**, **A** (play).
* **Editor:** STUDIO, **Down**, **A** (EDIT), **Down**, **A** (ANIMATION), **A**.

**Crash:** none in 234 runs.

---

## Not covered yet

* The hot-spot and animation glitches on the international and Gold ROMs (same code expected, not run).
* Hello Kitty and the prototype.
* Editing, copying, printing or sending a ghost photo by link; the editor's own border picker for the animation.
* Wild frames cannot be pushed out of range from a save: their number lives only in RAM (`01_border_number.md`).
