# 04 — Hot-spot SOUND byte out of range (photo tag `F45-F49`, 0-63 legal): silence, no crash

Work in progress (2026-11-29). Evidence tags as in `CONTRIBUTING.md`. Same setup as entry 03 (hot spot 0 of photo 1 at (8, 7), effect 0, jump
to slot 2, PICTRIP viewer, then A; `tools/run_hotspot.py` with the `sound` field). **Result: the byte is unchecked in the game, but the
sound engine checks its ids, so no value plays anything wrong and none crashes.**

## The path (C, code, Japanese Rev A)

* `HotSpot_PlayJingle` (`03:651C`): `$FF` = off; any other byte goes to `Snd_PlayFromList` (`00:2A4B`) with `HotSpotEd_SoundList`
  (`03:7615`, 64 pairs `{id, channel}`: #1-20 SFX1, #21-24 SFX3, #25-32 SFX4, #33-64 music).
* `Snd_PlayFromList` computes the offset `2·s` **on 8 bits** (no range check: `n` and `n + $80` are the same) and writes the id to the
  request byte of the channel named by the second byte: 1 → `wSndSfx1` (`$DD60`), 2 → `wSndMusicReq` (`$DD68`), 3 → `wSndSfx3`, 4 →
  `wSndSfx4`; any other channel byte → nothing.
* For `s = $40-$7F` the pair is read from the code of `Mode06_LinkMenu` after the list (`results/hotspot/sound_list_reads_jp.csv`): only
  7 values have a channel byte 1-4: `$5B $62 $69 $70 $77` → SFX1 ids `$90 $88 $80 $98 $9C`, `$71 $78` → SFX4 id `$00`. The 57 others play
  nothing.
* The engine range-checks its requests: `Snd_RunSfx1` (`1F:52F8`) ignores ids ≥ `$3F`, `Snd_RunSfx4` (`1F:5318`) ignores 0 and ids ≥
  `$13`. So the 7 stray requests are dropped too. (The legal SFX1 ids of the list stop at `$38`, the music ids at `$42`.)

## BGB (C)

* 73 values (`$00 $05 $15 $18 $20 $3F`, all of `$40-$7F`, `$DB $F7 $FE`) × 2 screenshots (+20 and +300 frames): **146 runs, every one ends in
  the viewer `0C:03`, the transition to S02 plays, no crash, no hang.**
* Watchpoints on the four request bytes (`BGB_WP`, writes from `Snd_PlayFromList` at `00:2A59 / 2A63 / 2A6D / 2A77`), 15 values: the write
  is exactly the decoded pair for every one (`$00` → SFX1 `$14`, `$15` → SFX3 `$02`, `$18` → SFX4 `$09`, `$20` → music `$10`, `$3F` → music
  `$2B`; `$40` no write; `$5B $62 $69 $70 $77` → SFX1 `$90 $88 $80 $98 $9C`; `$71 $78` → SFX4 `$00`; `$DB` = `$5B`), and the request byte
  reads `00` 20 frames later (the engine dropped it). `results/hotspot/sound_results.json`.

The hot-spot editor's sound picker is a separate path and is not covered here (its list `03:7615` is the same; docs §16, C16).
