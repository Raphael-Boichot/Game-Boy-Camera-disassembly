[README](../README.md) · [Section index](index.md)

## 5. The lookup table at ROM `0x02B300–0x02B3FF` (international) / bank 0x0A `0x7300` (JP, byte-identical)

**Confirmed exactly**: `table[i] == popcount(i)` (Hamming weight / number of set bits), verified
by direct comparison for all 256 input values — not a fit, an exact match.

How it's used: the auto-exposure metering routine (`Cam_PopcountSampleLoop`, bank 0x0A `0x4FBD`)
walks the dithered 2-bit picture in the `0xA000` capture window 8 pixels (1 byte of each bit plane) at a
time and looks each byte up in this table to get "how many of these 8 pixels have this bit set"
(plane 0 counts once, plane 1 twice, §10) in one memory read instead of a bit-counting loop. The running total feeds
the coarse-then-fine auto-exposure adjustment. By emulating the sample-address sequence directly (script
below), the routine's row coverage is **y = 24 to 103** of the 128-row buffer (entry `Cam_MainDispatch`, `0A:4000`,
`DE = 0xA320` initially: 168 samples, x 16-119, y 24-103) — it stays well clear of the bottom of the
frame (see §9 on masked lines).

So: it's not a brightness/contrast curve, it's a **fast bit-population counter** — "brightness" is
the *result* of summing these counts across the sampled window, not anything encoded in the
table itself.

**Table filled with `00`, tested in BGB (C for the numbers, I for what it would look like).** With `0A:7300-73FF` set to zero, `Cam_PopcountSampleLoop` returns Σ = 0 on every one of the 239 dispatches of a live-view run, so `L = 0`, the correction shift is 2 and the exposure loses a quarter per frame from `0x1000` (62.5 ms; datasheet: 65.5 ms) down to the `0x0010` floor (0.244 ms; datasheet: 0.256 ms, register set 0, reg 1 `0x23`), where it stays for the last 219 of 241 captures; the unpatched ROM ends at `0x0CDD` (50.2 ms; datasheet: 52.7 ms; reg 1 `0xE3`) with L between 0 and 35. So the camera "cannot adjust the exposure" in the sense that it believes every picture is saturated and shortens the exposure to the minimum. BGB's sensor is a fixed fake picture, so the result is the exposure the code asks for, not an image (`sensor/zero_popcount_test.txt`).

---
