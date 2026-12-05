"""ctypes wrapper around the native Game Boy coverage core (build: see ../README.md)."""
import ctypes as C, numpy as np, os
import sys, platform
HERE = os.path.dirname(os.path.abspath(__file__))
_lib = {'Windows': 'gbcov.dll', 'Darwin': 'libgbcov.dylib'}.get(platform.system(), 'libgbcov.so')
L = C.CDLL(os.path.join(HERE, _lib))
L.gb_state_size.restype = C.c_size_t
L.gb_load_rom.argtypes = [C.c_char_p]; L.gb_load_rom.restype = C.c_int
L.gb_reset.argtypes = [C.c_char_p, C.c_size_t]
L.gb_save.argtypes = [C.c_void_p]; L.gb_load.argtypes = [C.c_void_p]
L.gb_set_keys.argtypes = [C.c_uint8]; L.gb_attach_printer.argtypes = [C.c_int]
L.gb_printer_model.argtypes = [C.c_int]; L.gb_printer_inject.argtypes = [C.c_int] * 4; L.gb_printer_inject.restype = C.c_int; L.gb_printer_log.argtypes = [C.c_void_p, C.c_void_p, C.c_int]; L.gb_printer_log.restype = C.c_int
L.gb_run_frames.argtypes = [C.c_int]; L.gb_run_frame.restype = C.c_int
L.gb_peek.argtypes = [C.c_uint16]; L.gb_peek.restype = C.c_uint8
L.gb_poke.argtypes = [C.c_uint16, C.c_uint8]
L.gb_pc.restype = C.c_uint16; L.gb_rombank.restype = C.c_uint8
L.gb_frame.restype = C.c_uint32; L.gb_vblanks.restype = C.c_uint32; L.gb_cycles.restype = C.c_uint64
for n in ('gb_cnt_exec', 'gb_cnt_dread', 'gb_cnt_ram'): getattr(L, n).restype = C.c_uint64
for n in ('gb_cov_exec_ptr', 'gb_cov_dread_ptr', 'gb_cov_ram_ptr', 'gb_cov_reader_ptr', 'gb_sram_ptr', 'gb_wram_ptr'):
    getattr(L, n).restype = C.c_void_p
L.gb_bsel_n.argtypes = [C.c_int]; L.gb_bsel_n.restype = C.c_uint32
L.gb_bsel_dump.argtypes = [C.c_int, C.c_void_p, C.c_void_p, C.c_int]; L.gb_bsel_dump.restype = C.c_int
L.gb_cov_load.argtypes = [C.c_void_p] * 4
L.gb_bsel_put.argtypes = [C.c_int, C.c_uint32, C.c_uint32]
L.gb_set_organic.argtypes = [C.c_int]
L.gb_cmp_dump.argtypes = [C.c_void_p, C.c_void_p, C.c_int]; L.gb_cmp_dump.restype = C.c_int
L.gb_org_load2.argtypes = [C.c_void_p, C.c_void_p, C.c_void_p]
L.gb_set_known.argtypes = [C.c_void_p]; L.gb_wild.restype = C.c_int; L.gb_org_ram_ptr.restype = C.c_void_p
L.gb_org_exec_ptr.restype = C.c_void_p; L.gb_org_dread_ptr.restype = C.c_void_p
ROMSZ = 1 << 20
STATE_SIZE = L.gb_state_size()

# joypad bits
RIGHT, LEFT, UP, DOWN, A, B, SELECT, START = 1, 2, 4, 8, 16, 32, 64, 128

def _arr(ptr, n, dt): return np.ctypeslib.as_array(C.cast(ptr, C.POINTER(dt)), shape=(n,))
def cov_exec():  return _arr(L.gb_cov_exec_ptr(), ROMSZ, C.c_uint8)
def cov_dread(): return _arr(L.gb_cov_dread_ptr(), ROMSZ, C.c_uint8)
L.gb_cam_acc_ptr.restype = C.POINTER(C.c_uint8)
def cam_acc():   return _arr(L.gb_cam_acc_ptr(), ROMSZ, C.c_uint8)   # per instruction byte: 1 writes a camera register, 2 reads $A000, 4 reads the capture buffer (bank 0 $A000-$AEFF)
def cov_reader(): return _arr(L.gb_cov_reader_ptr(), ROMSZ, C.c_uint32)
def cov_ram():   return _arr(L.gb_cov_ram_ptr(), 0x10000, C.c_uint8)
def wram():      return _arr(L.gb_wram_ptr(), 0x2000, C.c_uint8)
def sram():      return _arr(L.gb_sram_ptr(), 0x20000, C.c_uint8)

def load_rom(path):
    n = L.gb_load_rom(path.encode()); assert n > 0, path; return n
def reset(sram_bytes=b''):
    L.gb_reset(sram_bytes, len(sram_bytes))
def snapshot():
    b = (C.c_uint8 * STATE_SIZE)(); L.gb_save(b); return bytes(b)
def restore(s):
    b = (C.c_uint8 * STATE_SIZE).from_buffer_copy(s); L.gb_load(b)
def run(n): L.gb_run_frames(n)
def keys(k): L.gb_set_keys(k)
def peek(a): return L.gb_peek(a)
def peek16(a): return peek(a) | peek(a + 1) << 8
def tap(k, hold=4, wait=20):
    keys(k); run(hold); keys(0); run(wait)
def bsel(t=0):
    n = L.gb_bsel_n(t); ks = (C.c_uint32 * (n + 1))(); cs = (C.c_uint32 * (n + 1))()
    m = L.gb_bsel_dump(t, ks, cs, n + 1)
    return [(k >> 24, (k >> 8) & 0xFFFF, k & 0xFF, c) for k, c in zip(ks[:m], cs[:m])]
def org_exec(): return _arr(L.gb_org_exec_ptr(), ROMSZ, C.c_uint8)
def org_dread(): return _arr(L.gb_org_dread_ptr(), ROMSZ, C.c_uint8)
def set_organic(v): L.gb_set_organic(1 if v else 0)
def poke(a, v): L.gb_poke(a, v)
def cmp_clear(): L.gb_cmp_clear()
def cmp_dump(maxn=4096):
    ks = (C.c_uint32 * maxn)(); ps = (C.c_uint32 * maxn)()
    n = L.gb_cmp_dump(ks, ps, maxn)
    return [(k >> 16, (k >> 8) & 0xFF, k & 0xFF, p) for k, p in zip(ks[:n], ps[:n])]
L.gb_rd_dump.argtypes = [C.c_void_p, C.c_void_p, C.c_int]; L.gb_rd_dump.restype = C.c_int
def rd_dump(maxn=9000):
    a = (C.c_uint16 * maxn)(); v = (C.c_uint8 * maxn)(); n = L.gb_rd_dump(a, v, maxn)
    return list(zip(a[:n], v[:n]))
def bsel_raw(t):
    n = L.gb_bsel_n(t); ks = (C.c_uint32 * (n + 1))(); cs = (C.c_uint32 * (n + 1))()
    m = L.gb_bsel_dump(t, ks, cs, n + 1)
    return np.array(list(zip(ks[:m], cs[:m])), dtype=np.uint32).reshape(-1, 2)
L.gb_site_ptr.restype = C.c_void_p; L.gb_site2_ptr.restype = C.c_void_p; L.gb_site_load.argtypes = [C.c_void_p, C.c_void_p]
L.gb_mode_ptr.restype = C.c_void_p; L.gb_mode_load.argtypes = [C.c_void_p]
def modes(): return _arr(L.gb_mode_ptr(), ROMSZ, C.c_uint16)
def site(): return _arr(L.gb_site_ptr(), ROMSZ, C.c_uint32)
L.gb_qsite_ptr.restype = C.c_void_p; L.gb_qsite_ptr.argtypes = [C.c_int]
L.gb_rchain_ptr.restype = C.c_void_p; L.gb_rchain_ptr.argtypes = [C.c_int]
def rchain(k=0): return _arr(L.gb_rchain_ptr(k), ROMSZ, C.c_uint32)    # first data read of each ROM byte: reader, its caller, the caller's caller (GBCAM_RCHAIN=1)
def qsite(k=0): return _arr(L.gb_qsite_ptr(k), ROMSZ, C.c_uint32)      # copy-queue origin of each ROM byte (writer, caller, caller's caller; GBCAM_QPC)
def site2(): return _arr(L.gb_site2_ptr(), ROMSZ, C.c_uint32)
def org_ram(): return _arr(L.gb_org_ram_ptr(), 0x10000, C.c_uint8)
def set_known(bitmap):
    b = np.ascontiguousarray(bitmap.astype(np.uint8)); L.gb_set_known(b.ctypes.data); return b
def wild(): return L.gb_wild()
def cov_save(path):
    np.savez_compressed(path, oex=org_exec().copy(), odr=org_dread().copy(), oram=org_ram().copy(), ex=cov_exec().copy(),
                        dr=cov_dread().copy(), rdr=cov_reader().copy(), ram=cov_ram().copy(),
                        bsel=np.array(bsel(0), dtype=np.uint32).reshape(-1, 4), bsel_org=np.array(bsel(1), dtype=np.uint32).reshape(-1, 4),
                        csite=bsel_raw(2), csite_org=bsel_raw(3), site=site().copy(), site2=site2().copy(), rmode=modes().copy())
def cov_restore(path):
    d = np.load(path)
    g_ = lambda k, alt: np.ascontiguousarray(d[k] if k in d.files else d[alt])
    ex = g_('ex', 'ex'); dr = g_('dr', 'dr'); rdr = g_('rdr', 'rdr'); ram = g_('ram', 'ram')
    L.gb_cov_load(ex.ctypes.data, dr.ctypes.data, rdr.ctypes.data, ram.ctypes.data)
    oex = g_('oex', 'ex'); odr = g_('odr', 'dr'); oram = g_('oram', 'ram')
    L.gb_org_load2(oex.ctypes.data, odr.ctypes.data, oram.ctypes.data)
    L.gb_bsel_clear()
    for wb, pc, nb, c in d['bsel']: L.gb_bsel_put(0, (int(wb) << 24) | (int(pc) << 8) | int(nb), int(c))
    bo = d['bsel_org'] if 'bsel_org' in d.files else d['bsel']
    for wb, pc, nb, c in bo: L.gb_bsel_put(1, (int(wb) << 24) | (int(pc) << 8) | int(nb), int(c))
    if 'rmode' in d.files:
        m_ = np.ascontiguousarray(d['rmode']); L.gb_mode_load(m_.ctypes.data)
    if 'site' in d.files:
        s1 = np.ascontiguousarray(d['site']); s2 = np.ascontiguousarray(d['site2']); L.gb_site_load(s1.ctypes.data, s2.ctypes.data)
    if 'csite' in d.files:
        for k, c in d['csite']: L.gb_bsel_put(2, int(k), int(c))
        for k, c in d['csite_org']: L.gb_bsel_put(3, int(k), int(c))
    return d['bsel']
# the realistic sensor (gbcov.c, opt-in, 2026-11-22): the scene is the illuminance at the sensor face in lux, 128 x 128 (row-major,
# frame lines 0-119 reach SRAM $A000-$AEFF); unit = (w_scale, kd V/s, noise V), camera 1 by default (docs §19.12)
L.gb_cam_model.argtypes = [C.c_int]; L.gb_cam_scene.argtypes = [C.c_void_p]; L.gb_cam_scene_uniform.argtypes = [C.c_float]
L.gb_cam_unit.argtypes = [C.c_float, C.c_float, C.c_float]; L.gb_cam_volts_ptr.restype = C.c_void_p
L.gb_cam_signal_mv.argtypes = [C.c_float, C.c_float]; L.gb_cam_signal_mv.restype = C.c_float; L.gb_cam_log.argtypes = [C.c_void_p, C.c_int]
def cam_model(on=True): L.gb_cam_model(1 if on else 0)
def cam_scene(lux):
    if np.isscalar(lux): L.gb_cam_scene_uniform(float(lux)); return
    a = np.ascontiguousarray(np.asarray(lux, np.float32).reshape(128 * 128)); L.gb_cam_scene(a.ctypes.data)
def cam_unit(w_scale=1.0, kd=0.011, noise=0.002): L.gb_cam_unit(w_scale, kd, noise)
def cam_volts(): return _arr(L.gb_cam_volts_ptr(), 128 * 128, C.c_float).reshape(128, 128)
def cam_signal_mv(lux, t): return L.gb_cam_signal_mv(lux, t)
def cam_log(maxn=8192):                         # every capture started since cam_log_clear(): reg 1, reg 7, reg 0, C1, C0, first matrix byte
    b = (C.c_uint8 * (6 * maxn))(); n = L.gb_cam_log(b, maxn); return [bytes(b[6 * i:6 * i + 6]) for i in range(min(n, maxn))]
def cam_log_clear(): L.gb_cam_log_clear()
L.gb_printer_tlog.argtypes = [C.c_void_p, C.c_void_p, C.c_void_p, C.c_int]; L.gb_printer_tlog.restype = C.c_int
def printer_tlog(maxn=65536):                   # every byte the printer stand-in received since gb_printer_inject_clear(): (cycle, state before it, byte)
    t = (C.c_uint64 * maxn)(); st = (C.c_uint8 * maxn)(); tx = (C.c_uint8 * maxn)(); n = min(L.gb_printer_tlog(t, st, tx, maxn), maxn)
    return [(t[i], st[i], tx[i]) for i in range(n)]
# The infrared factor (docs §19.12): the Game Boy Camera has no infrared filter and the sensor is very sensitive to infrared (owner,
# 2026-11-23); the datasheet curve the model uses was measured with an infrared-cut filter. The M64283FP datasheet itself gives the
# factor under halogen light: S = 10 mV/(lx ms) without a filter (its condition 1: halogen, no infrared filter, gain 04h) against a median
# 1.4 mV/(lx ms) on the curve with the filter (100-1,000 mV), about 7 (C, both from the datasheet; the curve's light taken as halogen, I);
# black-body spectra through a silicon response and an infrared-cut edge at 650-700 nm give 4.5-9 for halogen (2,856-3,200 K), 2-3 for
# daylight (5,500-6,500 K) (I, computed); white LED and fluorescent light carry almost no infrared (1, I).
# The values live in sensor/lens_model.csv (owner 2026-11-23: the hypotheses written somewhere and easy to edit): edit them there;
# the figures below are the fallback when the file is missing.
LENS = {'focal_mm': 3.5, 'aperture_mm': 1.78, 'transmission': 0.9, 'reflectance': 0.18,
        'ir_halogen': 7.0, 'ir_incandescent': 7.0, 'ir_daylight': 2.5, 'ir_led': 1.0, 'ir_fluorescent': 1.0}
_LF = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'sensor', 'lens_model.csv')
if os.path.exists(_LF):
    import csv as _csv
    for _r in _csv.DictReader(open(_LF, encoding='utf-8')): LENS[_r['parameter']] = float(_r['value'])
IR_FACTOR = {k[3:]: v for k, v in LENS.items() if k.startswith('ir_')}
def face_lux(scene_lux, reflectance=None, transmission=None, light='daylight', aperture_mm=None, focal_mm=None):
    """The scene of the sensor model from the illuminance of the scene (docs §19.12): what the datasheet curve would see at the sensor
    face. The lens of the owner's figures: 3.5 mm (35 mm equivalent, crop factor 10), aperture opening 1.78 mm (measured by the owner,
    2026-11-23), f/1.97; transmission 90 % (plastic lens, I); the infrared factor of the light (IR_FACTOR). Reflectance: 18 % grey
    by default (objects reflect infrared differently, foliage much more: not modelled). Defaults: sensor/lens_model.csv."""
    reflectance = LENS['reflectance'] if reflectance is None else reflectance
    transmission = LENS['transmission'] if transmission is None else transmission
    n = (LENS['focal_mm'] if focal_mm is None else focal_mm) / (LENS['aperture_mm'] if aperture_mm is None else aperture_mm)
    return np.asarray(scene_lux, np.float32) * reflectance * transmission * IR_FACTOR[light] / (4 * n * n)
# (item 14, 2026-11-29) the sensor model is the core's default: after every reset the scene is uniform, a room at 300 lx under LED light
# (gbcov.face_lux: about 3.1 lx at the sensor face); cam_scene() / cam_light() change it, and a snapshot keeps a uniform scene's light.
# GBCAM_SENSOR=old gives the old synthetic picture (the runs before 2026-11-29).
L.gb_cam_default.argtypes = [C.c_float]; L.gb_cam_lux.restype = C.c_float
DEFAULT_LUX = float(face_lux(300, light='led'))
L.gb_cam_default(DEFAULT_LUX)
if os.environ.get('GBCAM_SENSOR') == 'old': L.gb_cam_model(0)
# (2026-12-05) the capture time with the N = 0 term measured on a real camera (cam_model.h); GBCAM_CAPTURE_TIME=old: 32,446 + 16 C for every N
if os.environ.get('GBCAM_CAPTURE_TIME') == 'old': L.gb_cam_n_time(0)
# $A000 bits 2-1 = 00 (P / M = 00 / 01): the model makes a negative image (AntonioND, MAME; docs §18.2), but only when reg 1 has N = 0: with
# N = 1 the sensor ignores P and M. Only the prototype writes 00, with reg 1 = $E4 (N = 1, the 2-D mode; docs §18.13, §18.14: its source clears
# $A000 bit 1 in exactly the N = 1 modes), so its picture stays positive and its exposure loop converges, as the owner's recording of the
# prototype on a real camera shows (128 captures, never below C = $0022). The first version of the rule ignored N and sent the prototype's
# loop to C = $FFFF (item 14, 2026-11-29, corrected the same day). GBCAM_PM_RULE=0 turns the rule off (checks).
L.gb_cam_pm_rule.argtypes = [C.c_int]
if os.environ.get('GBCAM_PM_RULE') == '0': L.gb_cam_pm_rule(0)
def cam_light(scene_lux, light='led'): cam_scene(float(face_lux(scene_lux, light=light)))   # a uniform scene of that illuminance
def cam_lux(): return L.gb_cam_lux()                       # the current uniform light at the sensor face (-1: a non-uniform scene)

