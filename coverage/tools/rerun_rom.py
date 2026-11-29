#!/usr/bin/env python3
"""One coverage recipe for every ROM (ROADMAP item 14, 2026-11-29; owner: "is the coverage tree consistent between roms?" — it was not).

  coverage/tools/rerun_rom.py TAG STAGE [--work DIR] [--minutes M]
  TAG   jp | us | gold | kitty | proto
  STAGE fuzz | hotspot | unlock | damaged | sweep_vars | sweep_auto | merge | all

The same ingredients and the same budget for every ROM, all with the core's sensor model (docs §19.12, the default since 2026-11-29) and
light changes among the fuzzer's actions (coverage_run.py, 'L' actions: lens covered to direct sun):
  (budgets)   fuzz, hotspot and unlock stop at a number of emulated frames (FR below), the same for every ROM; resumed, a stage tops up
  fuzz        coverage_run.py from the synthetic save set (tools/make_synthetic_seed_saves.py: the 14 stand-ins of the real cameras + the
              condition saves of coverage/save_conditions.md) + all-00 / all-FF, 60 minutes
  hotspot     the same from the hot-spot saves (make_hotspot_saves.py on that set), 20 minutes
  unlock      the same from the unlocking saves (tools/jp/make_unlock_saves.py on that set), 20 minutes
  damaged     damaged_saves.py, 1,000 damaged copies of the set (the self-repair paths, docs §3.6)
  sweep_vars  the effect-slot sweep in SHOOT (D7EB / D7E3 / D7E4, forced), from the fuzz corpus
  sweep_auto  the automatic single-variable sweep (forced), from the fuzz corpus, 30 minutes
  replay      the key paths of the Japanese 12-hour search (coverage/results/corpus/*.jsonl.gz, fuzz and hot-spot passes 1-4 and 9,
              + coverage/v8/unlock_fuzz) replayed from the same-named synthetic saves (replay_corpus.py), the same files on the three
              retail ROMs: the depth of that search (Erase-all, the D.J. print, the games' bosses) without the real saves
  (extra)     the ROM's deterministic tools, each writing WORK/TAG/extra/NAME/cov.npz: tools/sensor_model_scenarios.py (all five ROMs),
              tools/core_link_retail.py (the retail link exchange), the Hello Kitty and prototype tools of their READMEs
  merge       merge_states.py of the stages and the extras -> WORK/TAG/merged (cov.npz with ex, dr, oex, odr, ram ...)
The international and Gold ROMs get their own trace, roots and symbols (GBCAM_TRACE / GBCAM_ROOTS / GBCAM_SYM, SETUP.md); the key paths are
the fuzzer's own on each ROM, plus the one replayed set of the Japanese search (identical for JP, international and Gold). Every stage is resumable (its state dir) and deterministic in its seeds.
"""
import argparse, os, subprocess, sys, time
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.dirname(os.path.dirname(HERE))
ap = argparse.ArgumentParser(); ap.add_argument('tag', choices=['jp', 'us', 'gold', 'kitty', 'proto']); ap.add_argument('stage')
ap.add_argument('--work', default='/root/work/item14'); ap.add_argument('--roms', default='/root/work/roms'); ap.add_argument('--minutes', type=float)
a = ap.parse_args()
ROM = {'jp': 'pocketcamera_jp.gb', 'us': 'gbcam_us.gb', 'gold': 'gbcam_gold.gb', 'kitty': 'pocketcamera_kitty.gb', 'proto': 'pocketcamera_proto.gb'}[a.tag]
D = {'jp': ('roms/jp_rev_a/trace/trace_jp.json', 'roms/jp_rev_a/trace/extra_roots_jp.json', 'roms/jp_rev_a/pocketcamera_jp.sym'),
     'us': ('roms/us_eu/trace/trace_us.json', 'roms/us_eu/trace/extra_roots_us.json', 'roms/us_eu/gbcam_us.sym'),
     'gold': ('roms/gold/trace/trace_gold.json', 'roms/gold/trace/extra_roots_gold.json', 'roms/gold/gbcam_gold.sym'),
     'kitty': ('roms/hello_kitty/trace/trace_kitty.json', 'roms/hello_kitty/trace/extra_roots_kitty.json', 'roms/hello_kitty/pocketcamera_kitty.sym'),
     'proto': ('roms/prototype_debagame/trace/trace_proto.json', 'roms/prototype_debagame/trace/extra_roots_proto.json', 'roms/prototype_debagame/pocketcamera_proto.sym')}[a.tag]
ENV = dict(os.environ, GBCAM_ROM=os.path.join(a.roms, ROM), GBCAM_TRACE=os.path.join(REPO, D[0]), GBCAM_ROOTS=os.path.join(REPO, D[1]),
           GBCAM_SYM=os.path.join(REPO, D[2]), GBCAM_SITE_ALL='1')
if a.tag == 'kitty': ENV.update(GBCAM_SIG='FF8D,FF8E', GBCAM_MODES='1E')        # hMode, hState
if a.tag == 'proto': ENV.update(GBCAM_SIG='C0A0,C0A0', GBCAM_MODES='0E')   # GAME_SEQ
W = os.path.join(a.work, a.tag); os.makedirs(W, exist_ok=True)
SYN, HS, UNL = {'kitty': '/root/work/saves_kitty', 'proto': '/root/work/saves_proto'}.get(a.tag, '/root/work/saves_synth'), os.path.join(a.work, 'saves_hs'), os.path.join(a.work, 'saves_unl')
ENV['GBCAM_SAVES'] = SYN   # the sweeps rebuild the corpus entries from their seed saves (paths.SAVES)
SEED = 1          # the same seed for every ROM: the same draws where the ROMs agree
T = {'fuzz': 60, 'hotspot': 20, 'unlock': 20, 'sweep_auto': 30}
# the budget of the three fuzz stages is in emulated frames, the same for every ROM: what the Japanese and international runs did in their
# 60 / 20 / 20 minutes alone on a core (a ROM run while the machine was shared did less in the same time, so time is only the cap)
FR = {'fuzz': 31405375, 'hotspot': 10768211, 'unlock': 9119402}
def run(stage, cmd, env=ENV):
    t = time.time(); print('rerun_rom %s %s: %s' % (a.tag, stage, ' '.join(cmd[1:])[:200]), flush=True)
    r = subprocess.run(cmd, env=env, cwd=REPO); print('rerun_rom %s %s: exit %d, %.0f s' % (a.tag, stage, r.returncode, time.time() - t), flush=True)
    if r.returncode: sys.exit(r.returncode)
PY = sys.executable; CT = os.path.join(REPO, 'coverage', 'tools')
def fuzz(stage, savdir):
    m = a.minutes if a.minutes else T[stage]
    run(stage, [PY, os.path.join(CT, 'coverage_run.py'), '--savdir', savdir, '--state', os.path.join(W, stage), '--mirror', '', '--hours', '%.4f' % (3 * m / 60), '--frames', str(FR[stage]), '--seed', str(SEED)])
STAGES = {'kitty': ['fuzz', 'damaged', 'sweep_auto', 'merge'], 'proto': ['fuzz', 'sweep_auto', 'merge']}.get(a.tag, ['fuzz', 'hotspot', 'unlock', 'damaged', 'sweep_vars', 'sweep_auto', 'replay', 'merge'])
CORPORA = ['01_fuzz_a', '01_fuzz_b', '02_fuzz_a', '02_fuzz_b', '03_fuzz_a', '03_fuzz_c', '04_fuzz_final', '09_hotspot']
def replay():
    import glob, gzip, shutil
    allsv = os.path.join(a.work, 'saves_all'); os.makedirs(allsv, exist_ok=True)       # every synthetic save under its name
    for dd in (SYN, HS, UNL):
        for p in glob.glob(os.path.join(dd, '*.sav')): shutil.copy(p, allsv)
    # the old unlock corpus starts from a downloaded all-unlocked save too: its stand-in is the full unlocked album (counters at $99, CoroCoro tag)
    shutil.copy(os.path.join(UNL, 'unl_CE10238211.sav'), os.path.join(allsv, 'GAMEBOYCAMERA_all_unlocked.sav'))
    srcs = [(c, os.path.join(REPO, 'coverage', 'results', 'corpus', c + '.jsonl.gz')) for c in CORPORA] + [('v8_unlock', os.path.join(REPO, 'coverage', 'v8', 'unlock_fuzz', 'f1_organic', 'corpus.jsonl'))]
    for c, src in srcs:
        out = os.path.join(W, 'replay', c)
        if os.path.exists(os.path.join(out, 'cov.npz')): continue                        # resumable
        st = os.path.join(W, 'replay_src', c); os.makedirs(st, exist_ok=True)
        op = gzip.open if src.endswith('.gz') else open
        with op(src, 'rb') as f, open(os.path.join(st, 'corpus.jsonl'), 'wb') as g: g.write(f.read())
        run('replay ' + c, [PY, os.path.join(CT, 'replay_corpus.py'), st, out], dict(ENV, GBCAM_SAVES=allsv))
# Hello Kitty: its own six saves + the calibration conditions (no hot-spots, its unlock is the Kitts counter: puzzle_kitts / kitts are in the set;
# the effect-slot variables are the retail ROMs'); the prototype: its MOVIE TEST saves (no protected blocks to damage). Each also has its own
# deterministic tools (README of the ROM), run after these stages.
for st in (STAGES if a.stage == 'all' else [a.stage]):
    if st == 'fuzz': fuzz(st, SYN)
    elif st == 'hotspot': fuzz(st, HS)
    elif st == 'unlock': fuzz(st, UNL)
    elif st == 'damaged': run(st, [PY, os.path.join(CT, 'damaged_saves.py'), os.path.join(W, st), '--n', '1000'], dict(ENV, GBCAM_SAVES=SYN))
    elif st == 'sweep_vars':
        run(st, [PY, os.path.join(CT, 'sweep_vars.py'), os.path.join(W, 'fuzz'), os.path.join(W, st), '--mode', '0x14', '--vars', 'D7EB=0,1,2;D7E3=0-32;D7E4=0-3'], dict(ENV, SWEEP_TAINTED='1'))
    elif st == 'sweep_auto':
        run(st, [PY, os.path.join(CT, 'sweep_auto.py'), os.path.join(W, 'fuzz'), os.path.join(W, st), '--maxsec', str(int(60 * (a.minutes or T[st])))])
    elif st == 'replay': replay()
    elif st == 'merge':
        import glob
        run(st, [PY, os.path.join(CT, 'merge_states.py'), os.path.join(W, 'merged')] + [os.path.join(W, s) for s in STAGES[:-1] if os.path.exists(os.path.join(W, s, 'cov.npz'))]
            + sorted(os.path.dirname(p) for p in glob.glob(os.path.join(W, 'replay', '*', 'cov.npz')) + glob.glob(os.path.join(W, 'extra', '*', 'cov.npz'))))
    else: sys.exit('unknown stage ' + st)
