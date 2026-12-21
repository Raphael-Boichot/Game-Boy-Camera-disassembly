"""Two copies of the core (coverage/src/gbcov8.c) joined by an emulated link cable, with the host loop in C so that a long session runs in seconds.

  from link_host import Pair;  p = Pair(rom1, sav1, rom2, sav2, workdir);  p.frame(keys1, keys2);  p.peek(0, 0xD5CE);  p.wire

The two units run in turn, 16 cycles at a time while a transfer is under way (64 otherwise), and the bytes of a transfer are exchanged on the cycle where
the clock master ends it. `wire` lists every completed exchange as (frame, byte of unit 1, byte of unit 2). A unit that sends with nobody listening reads
$FF. Used by link_capture_replay.py and link_guide_code_check.py; the protocol is docs §14."""
import ctypes as C, os, subprocess, sys
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.dirname(os.path.dirname(HERE))
SRC = r'''
#include <stdint.h>
#include <stdlib.h>
#include <dlfcn.h>
typedef struct { int64_t (*run)(int); void (*keys)(uint8_t); uint8_t (*out)(void); int32_t (*cd)(void); uint8_t (*sc)(void); uint8_t (*sb)(void); void (*set_rx)(uint8_t); void (*deliver)(uint8_t,int32_t); int64_t t; int pend; } U;
static U u[2]; static uint8_t *W; static int nw, cap; static int32_t *WF; static int32_t fr;
int host_init(const char*a,const char*b){ const char*p[2]={a,b}; for(int i=0;i<2;i++){ void*h=dlopen(p[i],RTLD_NOW|RTLD_LOCAL); if(!h) return -1;
  u[i].run=dlsym(h,"gb_run_link"); u[i].keys=dlsym(h,"gb_set_keys"); u[i].out=dlsym(h,"gb_link_out"); u[i].cd=dlsym(h,"gb_link_cd"); u[i].sc=dlsym(h,"gb_link_sc"); u[i].sb=dlsym(h,"gb_link_sb");
  u[i].set_rx=dlsym(h,"gb_link_set_rx"); u[i].deliver=dlsym(h,"gb_link_deliver"); u[i].t=0; u[i].pend=-1; } nw=0; fr=0; return 0; }
static void put(int i,uint8_t mine,uint8_t theirs){ if(nw==cap){ cap=cap?cap*2:65536; W=realloc(W,2*cap); WF=realloc(WF,4*cap); } W[2*nw+i]=mine; W[2*nw+1-i]=theirs; WF[nw++]=fr; }
int host_wire(uint8_t*o,int32_t*f,int from){ for(int i=from;i<nw;i++){ if(o){o[2*(i-from)]=W[2*i]; o[2*(i-from)+1]=W[2*i+1]; f[i-from]=WF[i];} } return nw; }
void host_frame(int k0,int k1){ int64_t end=(int64_t)(++fr)*70224; u[0].keys(k0); u[1].keys(k1);
  while(u[0].t<end||u[1].t<end){ int i=u[0].t<=u[1].t?0:1; U*x=&u[i],*p=&u[1-i]; int busy=x->cd()>0||p->cd()>0||x->pend>=0||p->pend>=0;
    int64_t r=x->run(busy?16:64); x->t+=r>>2; int ev=r&3;
    if(ev&1){ uint8_t b=x->out(), psc=p->sc(); if((psc&0x81)==0x80){ uint8_t y=p->sb(); x->set_rx(y); p->deliver(b,x->cd()); put(i,b,y); }
      else if((psc&0x81)==0x81&&p->cd()>0){ uint8_t y=p->out(); x->set_rx(y); p->set_rx(b); put(i,b,y); } else { x->set_rx(0xFF); x->pend=b; } }
    if((ev&2)&&p->pend>=0&&p->cd()>0){ uint8_t y=x->sb(); p->set_rx(y); x->deliver(p->pend,p->cd()); put(i,y,p->pend); p->pend=-1; }
    if(x->pend>=0&&x->cd()<=0) x->pend=-1; } }
'''
KEY = dict(Right=1, Left=2, Up=4, Down=8, A=16, B=32, Select=64, Start=128)


def new_camera(rom, path, shots, wait=200):
    """a new camera that shot `shots` photos (first boot, SHOOT, keep), written by the core"""
    code = '''import os,sys
sys.path[:0]=[%r,%r]
import lib; from lib import g
s=bytearray(b"\\xaa"*0x20000); v=bytes([0x7C]*12); x=0
for c in v: x^=c
r=v+bytes([(sum(v)+0x0D)&255,(x+0x23)&255]); s[0x4FF0:0x5000]=b"\\x1b\\x13"+r; s[0x11FF2:0x12000]=r
g.set_organic(1); g.reset(bytes(s)); g.L.gb_attach_printer(0); g.run(500)
def tap(k,w): g.keys(lib.KEY[k]); g.run(4); g.keys(0); g.run(w)
for k,w in [("A",300),("A",200),("A",300)]+[("A",%d)]*(2*%d): tap(k,w)
for i in range(8):
    if lib.cur()==(0,1): break
    tap("B",200)
b=bytes(g.sram()); n=sum(1 for x in b[0x11B2:0x11D0] if x!=0xFF); assert lib.cur()==(0,1) and n==%d,(lib.cur(),n); open(%r,"wb").write(b)
''' % (HERE, os.path.dirname(HERE), wait, shots, shots, path)
    subprocess.check_call([sys.executable, '-c', code], env=dict(os.environ, GBCAM_ROM=os.path.abspath(rom)))


class Pair:
    def __init__(self, rom1, sav1, rom2, sav2, work):
        os.makedirs(work, exist_ok=True); so = []; self.L = []
        for i, (rom, sav) in enumerate(((rom1, sav1), (rom2, sav2))):
            p = os.path.join(work, 'unit%d.so' % i); so.append(p)
            subprocess.check_call(['cc', '-O2', '-shared', '-fPIC', '-o', p, os.path.join(REPO, 'coverage', 'src', 'gbcov8.c'), '-lm'])
            L = C.CDLL(p); self.L.append(L)
            L.gb_load_rom.argtypes = [C.c_char_p]; L.gb_reset.argtypes = [C.c_char_p, C.c_size_t]; L.gb_peek.argtypes = [C.c_uint16]; L.gb_peek.restype = C.c_uint8
            L.gb_link_enable.argtypes = [C.c_int]; L.gb_set_organic.argtypes = [C.c_int]
            assert L.gb_load_rom(os.path.abspath(rom).encode()) > 0, rom
            L.gb_reset(sav, len(sav)); L.gb_set_organic(1); L.gb_link_enable(1)
        c = os.path.join(work, 'host.c'); open(c, 'w').write(SRC); h = os.path.join(work, 'host.so'); subprocess.check_call(['cc', '-O2', '-shared', '-fPIC', '-o', h, c, '-ldl'])
        H = self.H = C.CDLL(h); H.host_wire.argtypes = [C.c_void_p, C.c_void_p, C.c_int]
        assert H.host_init(so[0].encode(), so[1].encode()) == 0
        self.wire = []; self.frames = 0

    def frame(self, k1=0, k2=0):
        self.H.host_frame(k1, k2); self.frames += 1; n0 = len(self.wire); n = self.H.host_wire(None, None, n0) - n0
        if n:
            b = (C.c_uint8 * (2 * n))(); f = (C.c_int32 * n)(); self.H.host_wire(b, f, n0); self.wire += [(f[i], b[2 * i], b[2 * i + 1]) for i in range(n)]

    def peek(self, unit, addr, n=1): return bytes(self.L[unit].gb_peek(addr + i) for i in range(n))

    def sram(self, unit):
        f = self.L[unit].gb_sram_ptr; f.restype = C.c_void_p; return C.string_at(f(), 0x20000)
