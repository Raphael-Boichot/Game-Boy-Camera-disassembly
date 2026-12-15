#!/usr/bin/env python3
"""Hello Kitty: walk the object scripts of bank $02 and write their pointer words as hand-read records (2026-12-15).

  tools/kitty_objscript_walk.py ROM

An object record is 6 bytes {script, per-frame callback, routine called at creation} (Object_CreateWithParam); a script is a list of
words run by Object_RunAll: bit 7 clear, a command called with bank 2 mapped and its arguments after it; bit 7 set, a wait of that many
frames showing the sprite layout of bank $03 in the next word. The walk starts from every `ld de, X` handed to Object_Create /
Object_CreateWithParam (a record) or to Call_000_2205 (a script), from the key-prompt records of bank $06, and from the script positions
the object slots held in the core's organic paths (trace/objscript_seeds_kitty.json, gathered by the slot sampler of this file's
--seeds mode); each command's argument count comes from the table below (the ObjCmd_* routines) or from its code (bytes read with
`ld a, [hl+]` / `inc hl`; a conditional jump command skips or loads a 2-byte target). Words of data tables of bank $02 that equal a
script or record start, two or more side by side, are taken too. The result: rows of disasm/rom_operands_manual_kitty.csv with
bank_site `record` (the word becomes `dw Label` in the source, so that bank $02 can move: README, L5). The rows written by an earlier
walk are replaced.
"""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.dirname(HERE)
ROM = sys.argv[1] if len(sys.argv) > 1 else '/root/work/roms/pocketcamera_kitty.gb'

# ---- the command decoder
import re,sys
R=open(ROM,'rb').read()
S={}
for l in open(REPO+'/roms/hello_kitty/pocketcamera_kitty.sym'):
    m=re.match(r'([0-9a-f]{2}):([0-9a-f]{4}) (\w+)$',l)
    if m: S[(int(m.group(1),16),int(m.group(2),16))]=m.group(3)
def nm(b,a): return S.get((b,a)) or S.get((0,a)) if a<0x4000 else S.get((b,a))
# command: (name, params, kind) kind: c=continue, s=stop frame, j=jump, x=end
C={0x1EBA:('Sound',2,'c'),0x1EE4:('SetDC61',2,'c'),0x1EEE:('SetDC63',2,'c'),0x1EF8:('SetDC65',2,'c'),
0x1F02:('End',0,'x'),0x1F09:('Halt',0,'x'),0x1F10:('Wait',2,'s'),0x1F16:('SetCallback',2,'c'),0x1F1E:('Jump',2,'j'),
0x1F25:('SetLoop',1,'c'),0x1F2A:('Loop',2,'c'),0x1F35:('SetD5',1,'c'),0x1F3A:('SetPos',2,'c'),0x1F47:('SetPosRel',2,'c'),
0x1F55:('SetD1D2',2,'c'),0x1F5D:('SetD3D4',2,'c'),0x1F65:('SetFrac',2,'c'),0x1F6D:('SetSpeed',2,'c'),0x1F75:('SetD8',1,'c'),0x1F7A:('SetD9',1,'c'),
0x1F7F:('SetSprite',2,'c'),0x1F88:('WaitD8D9Bits',1,'c'),0x1F98:('WaitBitsSet',3,'c'),0x1FA2:('WaitBitsClear',3,'c'),0x1FB7:('WaitEqual',3,'c'),
0x1FCC:('CopyAtLine20',9,'c'),0x1FF8:('JumpRandom',None,'j'),0x2009:('JumpByByte',None,'j'),0x201E:('SetD6',1,'c'),0x2023:('OrD6',1,'c'),0x202B:('AndD6',1,'c'),
0x2030:('CreateObject',2,'c'),0x203D:('CreateObjectParam',4,'c'),0x204A:('StartSlotScript',2,'c')}
def rd(b,a,n): o=b*0x4000+a-0x4000 if a>=0x4000 else a; return R[o:o+n]
def w(b,a): d=rd(b,a,2); return d[0]|d[1]<<8
def dec(b,a,limit=60,stopat=None):
    out=[]; i=0
    while i<limit:
        x=w(b,a); 
        if x&0x8000:
            lay=w(b,a+2); out.append(f"{a:04X} show {nm(3,lay) or '$%04X'%lay} for {x&0x7fff} frames"); a+=4; i+=1; continue
        c=C.get(x)
        if c is None:
            out.append(f"{a:04X} call {nm(0,x) or '$%04X'%x}"); a+=2; i+=1; continue
        n,p,k=c
        if n=='JumpRandom':
            cnt=rd(b,a+2,1)[0]; tg=[w(b,a+3+2*j) for j in range(cnt)]
            out.append(f"{a:04X} JumpRandom of {cnt}: "+', '.join('$%04X'%t for t in tg)); break
        if n=='JumpByByte':
            ad=w(b,a+2); out.append(f"{a:04X} JumpByByte [{nm(0,ad) or '$%04X'%ad}] table at ${a+4:04X}"); break
        args=rd(b,a+2,p)
        if p==2: arg='$%04X'%(args[0]|args[1]<<8)
        else: arg=' '.join('$%02X'%v for v in args)
        if n in('Jump','Loop','SetCallback','CreateObject','StartSlotScript'):
            t=args[0]|args[1]<<8; arg=(nm(b,t) or nm(0,t) or '$%04X'%t)
        out.append(f"{a:04X} {n} {arg}"); a+=2+p; i+=1
        if k in 'jx': break
    return out

# ---- argument counts read from a command's code
# instruction lengths of the SM83 (CB prefix: 2)
OPL=[1]*256
for o in (0x01,0x11,0x21,0x31,0x08,0xC2,0xC3,0xC4,0xCA,0xCC,0xCD,0xD2,0xD4,0xDA,0xDC,0xEA,0xFA): OPL[o]=3
for o in (0x06,0x0E,0x16,0x1E,0x26,0x2E,0x36,0x3E,0x18,0x20,0x28,0x30,0x38,0xC6,0xCE,0xD6,0xDE,0xE6,0xEE,0xF6,0xFE,0xE0,0xF0,0xE8,0xF8,0xCB,0x10): OPL[o]=2
def args(rom, off, limit=60):
    """arguments read from HL by a script command at ROM offset off: (n, ok)"""
    n=0; i=0
    while i<limit:
        o=rom[off+i]
        if o==0xE5: return n, True          # push hl: it keeps the script pointer
        if o==0xC9: return n, True          # ret
        if o in (0x2A,0x23): n+=1
        elif o in (0x3A,0x2B): n-=1
        elif o in (0x21,0xE1,0xE9,0x18,0x20,0x28,0x30,0x38,0xC2,0xC3,0xCA,0xD2,0xDA,0xC0,0xC8,0xD0,0xD8,0xCD,0x09,0x19,0x29,0x39,0xF9): return n, False   # branches / hl rewritten: unknown
        i+=OPL[o]
    return n, False

def cjump(rom, off, limit=40):
    """a conditional jump command: one path skips a 2-byte target (inc hl, inc hl), the other loads it into HL (ld a,[hl+] ... ld h / ld l)"""
    seg = rom[off:off + limit]
    skip = seg.find(bytes([0x23, 0x23])) >= 0
    i = seg.find(bytes([0x2A]))
    load = i >= 0 and (bytes([0x7E, 0x69, 0x67]) in seg or bytes([0x66, 0x6F]) in seg or bytes([0x66, 0x69]) in seg or bytes([0x7E, 0x6F]) in seg)
    return skip and load

# ---- the walk
import re,glob,sys,collections,json

R=R
SRC=REPO+'/roms/hello_kitty/src/'
def rw(b,a): return w(b,a)
# A/B: code sites
entries=[]   # (kind, bank2 addr, code site)
codeops=[]   # code operand sites (bank, pc, value, kind)
for f in sorted(glob.glob(SRC+'bank_0*.asm')):
    bank=int(f[-7:-4],16); L=open(f,encoding='utf-8').read().split('\n')
    ins=[]
    for l in L:
        m=re.search(r';\s*\$([0-9A-F]{4})\s*$',l)
        if l.startswith(' ') and m and not l.strip().startswith(';'): ins.append((int(m.group(1),16),l.split(';')[0].strip()))
    for k,(pc,t) in enumerate(ins):
        if not re.match(r'ld de, ',t): continue
        for pc2,t2 in ins[k+1:k+6]:
            mm=re.match(r'(call|jp) (?:\w+, )?(Object_Create|Object_CreateWithParam|Call_000_2205|Jump_000_2205)\b',t2)
            if mm:
                o=bank*0x4000+pc-0x4000 if bank else pc
                v=R[o+1]|R[o+2]<<8
                kind='rec' if mm.group(2).startswith('Object') else 'scr'
                entries.append((kind,v,'%02X:%04X'%(bank,pc))); codeops.append((bank,pc,v,kind,t)); break
            if re.match(r'(ld de|ld d,|ld e,|pop de|call |jp |ret)',t2) and not re.match(r'call (Object|Call_000_2205)',t2): break
print('code sites',len(entries))
C=C

# key-prompt entries of bank 6 (11 bytes; DE at + 9 is an object record) and other hand-read record words: seeds too
import csv as _csv
for _r in _csv.DictReader(open(REPO+'/roms/hello_kitty/disasm/rom_operands_manual_kitty.csv',encoding='utf-8')):
    if 'key-prompt entry' in _r['evidence'] or 'a word of a data table equal to an object record' in _r['evidence']:
        entries.append(('rec',int(_r['value'][1:],16),_r['site']))
import json as _j
_seeds=_j.load(open(REPO+'/roms/hello_kitty/trace/objscript_seeds_kitty.json'))
for v in _seeds['scr']:
    if 0x4000<=v<0x8000: entries.append(('scr',v,'run'))
stopped=[]; unknown_hl=set(); cj=set(); covered=set()
words={}   # site (bank2 addr) -> target bank
seen_s=set(); seen_r=set(); todo=collections.deque((k,v) for k,v,_ in entries)
def is2(v): return 0x4000<=v<0x8000
def bfs():
    global todo
    while todo:
        kind,a=todo.popleft()
        if not is2(a): continue
        if kind=='rec':
            if a in seen_r: continue
            seen_r.add(a); s=rw(2,a); cb=rw(2,a+2); ini=rw(2,a+4)
            words[a]=2 if is2(s) else 0; words[a+2]=2 if is2(cb) else 0; words[a+4]=2 if is2(ini) else 0
            todo.append(('scr',s)); continue
        if a in seen_s: continue
        seen_s.add(a); n=0
        while n<200:
            x=rw(2,a); n+=1
            covered.update((a,a+1))
            if x&0x8000:
                words[a+2]=3; covered.update(range(a,a+4)); a+=4; continue
            words[a]=2 if is2(x) else 0
            c=C.get(x)
            if c is None:
                b_=2 if x>=0x4000 else 0
                if (b_,x) not in S: del words[a]; stopped.append(a); break      # not a named routine: the decode is off; stop here
                o_=b_*0x4000+x-0x4000 if b_ else x
                
                SP={0x5F85:0,0x5F94:0,0x7793:0,0x79C3:0,0x7999:2,0x7944:None,0x79DD:None}   # read by hand (2026-12-15): argument bytes, None = the command sets the script pointer itself
                if x in SP:
                    words[a]=b_
                    if SP[x] is None: break
                    a+=2+SP[x]; continue
                if cjump(R,o_):                        # a conditional jump: its 2-byte target follows
                    t=rw(2,a+2); words[a]=b_; words[a+2]=2 if is2(t) else 0; todo.append(('scr',t)); cj.add(x); covered.update(range(a,a+4)); a+=4; continue
                na,ok=args(R,o_)
                if not ok: words[a]=b_; unknown_hl.add(x); break   # it may read arguments or move the pointer: stop after it
                words[a]=b_; covered.update(range(a,a+2+na)); a+=2+na; continue
            nm,p,k=c
            if nm=='JumpRandom':
                cnt=R[2*0x4000+a+2-0x4000]
                for j in range(cnt): t=rw(2,a+3+2*j); words[a+3+2*j]=2; todo.append(('scr',t))
                break
            if nm=='JumpByByte':
                # table length unknown: take words while they look like bank-2 script addresses near
                j=0
                while j<16:
                    t=rw(2,a+4+2*j)
                    if not (0x4000<=t<0x8000) or abs(t-a)>0x1000: break
                    words[a+4+2*j]=2; todo.append(('scr',t)); j+=1
                break
            if nm in ('Jump','Loop','SetCallback','CreateObject','StartSlotScript','CreateObjectParam'):
                t=rw(2,a+2); words[a+2]=(2 if is2(t) else 0) if nm!='StartSlotScript' else 1
                if nm in ('Jump','Loop'): todo.append(('scr',t))
                if nm in ('CreateObject','CreateObjectParam'): todo.append(('rec',t))
            covered.update(range(a,a+2+p))
            a+=2+p
            if k in 'jx': break
bfs()
print('stopped',len(stopped),'hl-commands',len(unknown_hl),'cjump commands',len(cj), sorted(hex(x) for x in unknown_hl)); print('records',len(seen_r),'scripts',len(seen_s),'words',len(words))


# words of data tables in bank 2 (outside the decoded scripts) whose value is a script or record start: labels too
def dbpos(bank):
    f=REPO+'/roms/hello_kitty/src/bank_%03x.asm'%bank
    sym={}
    for l in open(REPO+'/roms/hello_kitty/pocketcamera_kitty.sym'):
        m=re.match(r'([0-9a-f]{2}):([0-9a-f]{4}) (\w+)$',l)
        if m and int(m.group(1),16)==bank: sym[m.group(3)]=int(m.group(2),16)
    pos=set(); a=None
    for l in open(f,encoding='utf-8').read().split('\n'):
        m=re.match(r'^(\w+):{1,2}',l)
        if m:
            a=sym.get(m.group(1)); continue
        t=l.split(';')[0].strip()
        if re.search(r';\s*\$[0-9A-F]{4}\s*$',l) and l.startswith(' ') and not t.startswith(('db','dw')): a=None; continue
        if a is None or not t: continue
        if t.startswith('db '):
            n=t.count(',')+1; pos.update(range(a,a+n)); a+=n
        elif t.startswith('dw '): n=2*(t.count(',')+1); pos.update(range(a,a+n)); a+=n
        elif t.startswith('dwb '): pos.update(range(a,a+3)); a+=3
        else: a=None
    return pos
P=dbpos(2)
def plausible(v):
    a=v
    for _ in range(12):
        if a in seen_s or a in covered: return a!=v or True
        x=rw(2,a)
        if x&0x8000: a+=4; continue
        c=C.get(x)
        if c is not None:
            if c[1] is None: return False
            if c[2] in 'jx': return True              # a jump or an end: the decode held up to it
            a+=2+c[1]; continue
        b_=2 if x>=0x4000 else 0
        if (b_,x) not in S: return False
        o_=b_*0x4000+x-0x4000 if b_ else x
        
        if cjump(R,o_): a+=4; continue
        na,ok=args(R,o_)
        if not ok: return False
        a+=2+na
    return False
for it in range(4):
    new_=set()
    for a in sorted(P):
        if a in covered or a+1 in covered or a in words or (a-1) in words or a+1 not in P: continue
        v=rw(2,a)
        if 0x4000<=v<0x8000 and v not in seen_s and v not in seen_r and v not in covered and plausible(v):
            nb=[rw(2,a+d) for d in (-2,2)]
            if any(0x4000<=u<0x8000 and (u in seen_s or u in seen_r or plausible(u)) for u in nb): new_.add(v)   # only inside a table of two or more such words
    if not new_: break
    for v in new_: todo.append(('scr',v))
    bfs(); print('pass',it,'new starts',len(new_))
starts=seen_s|seen_r; extra=0
for a in sorted(P):
    if a in covered or a+1 in covered or a in words or (a-1) in words: continue
    if a+1 not in P: continue
    v=rw(2,a)
    if v in starts and any(rw(2,a+d) in starts for d in (-2,2)): words[a]=2; extra+=1   # a table: two or more such words side by side
print('table words',extra)


# the rows of an earlier walk are replaced
_p=REPO+'/roms/hello_kitty/disasm/rom_operands_manual_kitty.csv'
_L=open(_p,encoding='utf-8').read().split('\n'); _L=[l for l in _L if 'the object-script walk from the code' not in l]; open(_p,'w',encoding='utf-8').write('\n'.join(_L))

# ---- the rows
import json,csv,re
d={'words':{'%04X'%k:v for k,v in words.items()},'codeops':codeops}

p=REPO+'/roms/hello_kitty/disasm/rom_operands_manual_kitty.csv'
existing={r['site'] for r in csv.DictReader(open(p,encoding='utf-8'))}
rows=[]
EV={2:'a pointer into bank $02 (a script, or a record word: script, per-frame callback, routine called at creation)',0:'a command or callback of bank $00',3:'the sprite layout of bank $03 shown during the wait',1:'a script of the script slots (bank $01)'}
for k,tb in sorted(d['words'].items()):
    a=int(k,16); v=R[2*0x4000+a-0x4000]|R[2*0x4000+a-0x4000+1]<<8
    if tb==3 and v<0x4000: continue
    site='02:%04X'%a
    if site in existing: continue
    rows.append([site,'$%04X'%v,'%02X'%tb,'record','',"C (decoded 2026-12-15, the object-script walk from the code's Object_Create / script-switch sites): "+EV[tb]+"; written as a label so that the bank can move"])
for b,pc,v,kind,t in ([] if True else d['codeops']):
    if not re.match(r'ld de, \$',t): continue
    site='%02X:%04X'%(b,pc)
    if site in existing: continue
    tb=2 if v>=0x4000 else 0
    what='object record handed to Object_Create' if kind=='rec' else "object script handed to Call_000_2205 (the object's script replaced)"
    rows.append([site,'$%04X'%v,'%02X'%tb,'','',"C (code read 2026-12-15): the "+what+", read with bank 2 mapped"])
with open(p,'a',encoding='utf-8',newline='') as f: csv.writer(f,lineterminator='\n').writerows(rows)
print('added',len(rows))
