[README](../README.md) · [Section index](index.md)

## 23. The checksums that protect the save, in a nutshell

> **What this page is.** Every checksum of the 128 KB save RAM (SRAM): what it covers, how it is computed, where its second copy (the *echo*) is, what the camera does when it is wrong, and what the player loses. The full map of the SRAM is §3.

Offsets are flat offsets in a `.sav` file. Everything here is C: read in the code, then tested by damaging one block at a time and booting the ROM, in the core and (Japanese ROM) in BGB (§23.7).

### 23.1 The whole system on one screen

Japanese, international and Gold ROMs. The three share the same code and the same layout.

| Block | First copy | Echo | Bytes summed | Rule | Both copies bad: what is lost | Criticality |
|---|---|---|---:|---|---|---|
| **Photo tag**, one per photo slot | slot + `0xF00` | slot + `0xF5C` | 90 (`0x5A`) | Magic | **the photo itself**: the slot is filled with zeros | **highest** |
| **Photo vector** (which slot holds which photo) | `0x011B2` | `0x011D7` | 35 (`0x23`) | Magic | the album is empty; the pictures stay in their slots | **high**, repairable by hand |
| **Settings** (scores, counters, animation, D.J. tune) | `0x01000` | `0x010D9` | 215 (`0xD7`) | Magic | scores, counters, Album B unlocks, animation, tune | medium |
| **Owner** (ID, name, gender, blood type, birth date) | `0x02FB8` | `0x02FD1` | 23 (`0x17`) | Magic | the owner's card; the camera makes a new ID | low |
| **Calibration vector** of the sensor | `0x04FF2` | `0x11FF2` | 12 | calibration | nothing; the camera uses a built-in default vector | low |
| **Photo checksum** | slot + `0xF34` | copied with the tag | 3,584 | plain | nothing: the camera never checks it | none |

Slot *n* (1 to 30) starts at `0x02000 + (n - 1) × 0x1000`. The two checksum bytes always come right after the bytes summed, except for the photo checksum, which sits inside the tag.

**Three things to remember**

* One damaged copy costs nothing: the camera rebuilds it from the other at the next power-on.
* Each block is judged alone. A bad block never erases the others, except that a bad photo tag also removes its photo from the vector.
* The pixels are not protected. The tag is, and a bad tag destroys the pixels.

### 23.2 How the checksums are computed

Every rule is a pair of bytes: the **sum** of the data and the **XOR** of the data, each on 8 bits. Only the constants change.

| Rule | First byte | Second byte | Used by |
|---|---|---|---|
| **Magic** | sum + `0x4E` | XOR ^ `0x54` | tag, vector, settings, owner |
| **calibration** | sum + `0x0D` | XOR + `0x23` (an addition) | calibration vector |
| **plain** | sum | XOR | photo checksum |

The blocks of the Magic rule end with the five letters `Magic` (`4D 61 67 69 63`). These letters are part of the bytes summed.

```python
def checksum(data, rule):
    s = x = 0
    for b in data:
        s = (s + b) & 0xFF
        x ^= b
    if rule == 'magic':       return (s + 0x4E) & 0xFF, x ^ 0x54           # data ends with b'Magic'
    if rule == 'calibration': return (s + 0x0D) & 0xFF, (x + 0x23) & 0xFF
    return s, x                                                            # photo checksum
```

To test your own code:

| Data | Checksum |
|---|---|
| any number of `0x00`, then `Magic` (an erased tag, an empty owner block) | `2F 15` |
| 30 × `0xFF`, then `Magic` (an empty photo vector) | `11 15` |
| calibration vector `7E 7D 7D 80 7D 7C 7D 7B 7C 7B 79 6A` (a real camera) | `D0 10` |

**What these checksums miss.** One changed byte is always seen. The order of the bytes is not: two bytes exchanged give the same sum and the same XOR, so the camera accepts them.

### 23.3 The echo rules

The camera checks the blocks **at power-on and after a soft reset only**, never while it runs. The order is owner, vector, the 30 tags, settings.

| First copy | Echo | Tag, vector, settings, owner | Calibration vector |
|---|---|---|---|
| good | good, same data | nothing to do | nothing to do |
| good | bad | the echo is rebuilt from the first copy | the same |
| bad | good | the first copy is rebuilt from the echo | the same |
| good | good, but different data | **the first copy is used**; the echo stays as it is | **neither is used**: default vector (when the checksum bytes differ) |
| bad | bad | the block is reset | default vector; nothing is written |

* `Magic` missing from **both** copies also means a reset, even when the checksums are right.
* `Magic` present in **one** copy is enough. This leaves a hole: a loss that shows only one boot later (§23.8).
* The game itself reads only the first copy. The echo serves the power-on check alone.
* When the game saves something, it writes both copies and computes both checksums again.

### 23.4 Block by block: what happens when both copies are bad

**Photo tag** (owner of the photo, comment, hot spots, border). `Sram_FormatPhotoBank` (`02:411E`) writes zeros over the picture, its thumbnail and both tags (`0xFB8` bytes), then signs the empty tag. The slot is marked free in the vector. Nothing can bring the picture back. This is the only checksum whose failure destroys a photo.

**Photo vector** (30 bytes, one per slot: the photo's number minus one, or `0xFF` for a free slot). Every entry becomes `0xFF`. The album shows no photo, but pictures and tags are untouched. They can be listed again by writing the vector in a save editor, as long as no new photo has taken their slots.

**Settings.** The block goes back to its default: counters and scores at zero, so the Album B pictures they unlock are locked again; animation and D.J. tune erased; print intensity `0x40`. The Game Face flag is cleared too: the picture stays at `0x011FC`, but the games no longer use it.

**Owner.** The 18 bytes become zero. The main menu then gives the camera a new random ID (`Owner_GenerateId_Far`). Photos already taken keep the old ID and name, because each tag holds its own copy.

**Calibration vector.** The camera works with the default vector `7E 7F 7F 7F 7E 7D 7E 7E 7D 7E 7D 6A`, taken again at every power-on. The black level then follows generic values instead of this sensor's own (§19.5).

* One value is special: twelve `0xAA` in **both** copies mean "never calibrated". The camera starts the factory calibration and stays on that screen until it is switched off (§6).
* A wrong vector with **right** checksums is worse than a bad checksum: the camera trusts it (§18.13).

**Photo checksum.** Computed once, when the photo is taken. Editing the photo does not update it, so a mismatch is not an error. Its only use is a sound: its four hexadecimal digits are played as four notes when a new photo is saved, and in the slide show with the P.VOICE option (§16.30).

### 23.5 What has no checksum

| Area | Offset | If it is damaged |
|---|---|---|
| Pictures and thumbnails | slot + `0x000-0xEFF` | the damage shows on the picture, nothing else |
| Game Face picture | `0x011FC-0x01FFB` | the same |
| CoroCoro tag `56 56 53` | `0x01FFD-0x01FFF` | one wrong byte is repaired at power-on; two wrong bytes lose the unlock |
| Tolerances of the calibration check, `1B 13` | `0x04FF0-0x04FF1` | only the hidden sanity check reads them (§8); no echo |
| Random seed | `0x02FFF` | nothing: rewritten at every power-on |
| Last sensor image | `0x00000-0x00FFF` | nothing: rewritten by every capture |

### 23.6 The two prototypes

**Hello Kitty** uses the same rules and offsets for the tags, the vector, the owner (its ID card) and the calibration vector, but not the same echo rules:

* For tag, vector and ID card **only the first copy counts**. The echo is written and never read. One bad byte in the first copy is enough to reset the block, even with a perfect echo.
* A bad tag fills the slot with zeros, but the slot is **not** marked free: the vector still lists the photo, now empty.
* The calibration vector is repaired from its echo as on the Japanese ROM.
* There is no settings block. The counters and the Kitts (`0x01000-0x01011`) are followed by `Magic` at `0x01012`, with **no checksum and no echo**: any value is accepted. A damaged `Magic` clears the counters, and with them the ID card and the name card photos.

**DEBAGAME** protects nothing: its pictures are plain 4 KB blocks, with no `Magic`, no checksum and no echo ([its page](../roms/prototype_debagame/README.md)).

### 23.7 Editing a save, and how this page was checked

**To edit a protected block by hand:** change the data, keep `Magic`, compute the two bytes, write them after the block, then copy the whole block (data, `Magic`, checksum) over the echo. If you skip the last step, the camera still takes your first copy, but the spare holds the old data and comes back if the first copy is damaged. For the calibration vector never skip it: two different copies mean that neither is used.

**The test.** `tools/sram_checksum_boot_test.py` fills a save, puts one fault in one block, boots the ROM and compares the SRAM before and after. The faults: one byte wrong in the first copy, in the echo, in both; `Magic` damaged in both; two valid but different copies; two bytes exchanged; the late loss of §23.8. The result for the four ROMs is [`boot_faults.csv`](../roms/jp_rev_a/experiments/sram_checksums/boot_faults.csv). BGB gives the same outcome as the core on all the Japanese cases.

**The code.**

| What | Japanese ROM | Hello Kitty |
|---|---|---|
| compute the Magic rule | `Sram_Checksum` `02:431F`, `Sram_WriteChecksum` `02:432F` | `01:4711`, `01:4721` |
| check and repair at power-on | `Sram_ValidateAll_Far` `02:442C` | `Mode00_State03` `05:414C` |
| calibration vector | `Cam_Calib_ValidityCheck` `0A:45C9` | `04:500B` |
| photo checksum | `Sram_ComputeImageChecksums` `02:4005` | `01:4771` |

All four are at the same addresses, with the same code, in the international and Gold ROMs. The same rules seen in 33 real saves are in §11.1.

### 23.8 How well it holds: 6,000 damaged saves

**Can a damaged save stop the camera from starting?** 6,000 saves were damaged at random and booted in BGB on the Japanese ROM: 500 for each of 12 kinds of damage, with right or wrong checksums (C, BGB; the full table is in [§8](08_boot_factory_calibration_and_sanity_check.md#booting-damaged-saves)).

| Result | Saves |
|---|---:|
| title screen at the first power-on | 5,798 |
| factory calibration first, title screen at the next power-on | 202 |
| never reaches the title screen | 0 |

* **The 202** have twelve `0xAA` in both copies of the calibration vector, the special value of §23.4. They all come from saves that were shifted or shuffled. The share depends on the kinds of damage chosen: it is not a failure rate of real cameras.
* **Repairs take time.** The check lasts 0.11 s on a sound save and 1.4 s at worst, mostly spent clearing photo slots.

**The late loss: a photo erased one power-on later (C, code, core and BGB).** The check looks for `Magic` in either copy, then trusts any copy whose checksum is right, without asking whether *that* copy has `Magic`.

| Step | First copy | Echo |
|---|---|---|
| the damage | `Magic` good, checksum wrong | `Magic` damaged, checksum still right |
| first power-on | rebuilt from the echo, so its `Magic` is now damaged too | unchanged |
| second power-on | no `Magic` in either copy: **reset** | **reset** |

After the first power-on the photo is still in the album. At the second one its slot is filled with zeros. The vector, the settings and the owner are lost the same way. The Japanese, international and Gold ROMs all do this; Hello Kitty resets the block at the first power-on, because it reads the first copy only.

It takes bad luck: at least two changed bits must cancel in both the sum and the XOR. It happened in 5 of the 6,000 saves, all with more than 2,000 flipped bits. **If a save editor or a repair tool finds a copy with a right checksum and a damaged `Magic`, it should write `Magic` again and recompute the checksum before the next power-on.**
