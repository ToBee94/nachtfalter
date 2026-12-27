#!/usr/bin/env python3
import os,sys,re
D=os.path.dirname(os.path.abspath(__file__)); R=[]
def out(s): R.append(s)
def byt(l,bs):
    if l: out(l+':')
    bs=[b&255 for b in bs]
    for i in range(0,len(bs),16): out('\t.byte '+','.join('$%02x'%b for b in bs[i:i+16]))
P,G,S,T,N=0x40,0x40,0x20,0x10,0x80
A=0x80  # absolute note
C=0x40  # chord tone
# ---- wavetables: name -> rows (ctrl,arp,frames), ('L',row) = loop
W=dict(
 kick=[(0x81,A|76,1),(0x41,A|50,1),(0x11,A|42,1),(0x11,A|36,1),(0x11,A|31,2),(0x11,A|27,2),(0x10,A|24,9),('L',6)],
 snare=[(0x81,A|82,1),(0x41,A|53,1),(0x81,A|78,1),(0x41,A|47,1),(0x81,A|80,2),(0x80,A|84,9),('L',5)],
 hat=[(0x81,A|94,2),(0x80,A|95,9),('L',1)],
 ohat=[(0x81,A|95,1),(0x81,A|92,9),('L',1)],
 tomh=[(0x81,A|70,1),(0x11,A|58,2),(0x11,A|55,2),(0x11,A|52,3),(0x11,A|49,4),(0x10,A|46,9),('L',5)],
 toml=[(0x81,A|66,1),(0x11,A|50,2),(0x11,A|46,2),(0x11,A|43,3),(0x11,A|40,4),(0x10,A|37,9),('L',5)],
 crash=[(0x81,A|90,2),(0x81,A|95,3),(0x81,A|87,9),('L',1)],
 clap=[(0x81,A|80,1),(0x80,A|80,1),(0x81,A|81,1),(0x80,A|80,1),(0x81,A|79,3),(0x80,A|79,9),('L',5)],
 puls=[(0x41,0,99),('L',0)],
 saw=[(0x21,0,99),('L',0)],
 tri=[(0x11,0,99),('L',0)],
 bass=[(0x81,A|74,1),(0x41,12,1),(0x41,0,99),('L',2)],
 sbass=[(0x41,12,1),(0x21,0,2),(0x41,0,99),('L',2)],
 lead=[(0x21,12,1),(0x21,0,2),(0x41,0,99),('L',2)],
 hero=[(0x81,A|86,1),(0x21,12,1),(0x41,0,3),(0x21,0,1),('L',2)],
 bell=[(0x11,24,1),(0x11,12,2),(0x11,0,99),('L',2)],
 glass=[(0x41,24,1),(0x11,19,1),(0x11,12,2),(0x11,0,3),(0x11,12,1),('L',3)],
 flute=[(0x81,A|90,1),(0x11,0,99),('L',1)],
 ring=[(0x15,12,1),(0x15,0,99),('L',1)],
 slime=[(0x15,7,1),(0x43,12,1),(0x43,9,1),(0x43,7,1),(0x43,4,1),(0x43,2,2),(0x43,0,3),(0x43,2,2),(0x43,5,2),('L',5)],
 growl=[(0x43,30,1),(0x43,26,1),(0x43,23,1),(0x43,21,1),(0x43,19,2),(0x43,17,2),(0x43,16,3),(0x43,14,3),(0x43,16,3),('L',7)],
 chip=[(0x41,C|0,1),(0x41,C|1,1),(0x41,C|2,1),(0x41,C|3,1),('L',0)],
 slow=[(0x21,C|0,2),(0x41,C|1,2),(0x41,C|2,2),(0x41,C|4,2),(0x41,C|3,2),(0x41,C|2,2),('L',0)],
 owl=[(0x11,0xff&0x7d,2),(0x11,0,8),(0x11,0x7f,3),(0x11,0x7e,99),('L',3)],
 oct=[(0x21,0,2),(0x41,12,2),('L',0)],
)
# ---- instruments: name -> (wave,AD,SR,pw/16,pwspeed,pwdepth/16,vib,vibdelay,gate frames,layer,detune)
I={}; order=[]
def ins(n,w,ad,sr,pw=0x80,ps=0,pd=0,vd=0,vw=0,gl=0,lay=0,det=0): I[n]=(w,ad,sr,pw,ps,pd,vd,vw,gl,lay,det); order.append(n)
ins('K','kick',0x00,0xF7,gl=8)                        # drums (0..15)
ins('S','snare',0x00,0xC8,gl=6,lay=1)
ins('H','hat',0x00,0x64,gl=2,lay=2)
ins('O','ohat',0x00,0x78,gl=5,lay=2)
ins('T','tomh',0x00,0xE8,gl=10,lay=1)
ins('U','toml',0x00,0xF9,gl=11,lay=1)
ins('X','crash',0x00,0xAB,gl=8,lay=1)
ins('P','clap',0x00,0xA7,gl=7,lay=1)
ins('h','hat',0x00,0x43,gl=2,lay=3)                   # ghost hat
ins('t','tomh',0x00,0x96,gl=6,lay=3)
ins('k','kick',0x00,0xF7,gl=8,lay=0)
ins('bass','bass',0x09,0xA5,0x60,3,0x30,det=2)
ins('sbass','sbass',0x08,0x85,0x40,5,0x50,det=2)
ins('stac','bass',0x06,0x54,0x50,4,0x40,gl=5,det=2)
ins('sub','tri',0x0A,0xC8,det=1)
ins('lead','lead',0x09,0xA8,0x50,2,0x50,vd=3,vw=14,det=2)
ins('hero','hero',0x0A,0xB8,0x60,3,0x40,vd=3,vw=14,det=3)
ins('soft','puls',0x3A,0x9A,0x30,2,0x60,vd=3,vw=18,det=2)
ins('flute','flute',0x2A,0xCA,vd=4,vw=14,det=3)
ins('bell','bell',0x0A,0x5A,vd=2,vw=8,det=3)
ins('glass','glass',0x07,0x29,0x80,0,0,det=4)
ins('pluck','puls',0x06,0x26,0x30,6,0x40,det=3)
ins('arp','puls',0x00,0x77,0x28,4,0x50,gl=4,det=3)
ins('chip','chip',0x08,0x67,0x40,5,0x40,det=3)
ins('pad','slow',0x7A,0x8B,0x40,3,0x50,det=4)
ins('str','saw',0x6A,0x8B,vd=2,vw=20,det=5)
ins('ring','ring',0x09,0x99,vd=3,vw=14,det=0)
ins('slime','slime',0x08,0x97,0x70,7,0x40,det=0)
ins('growl','growl',0x09,0xA6,0x60,6,0x40,det=0)
ins('stab','chip',0x05,0x36,0x60,6,0x30,gl=7,det=4)
ins('owl','owl',0x49,0xBA,vd=3,vw=16,det=2)
ins('oct','oct',0x07,0x55,0x50,5,0x40,gl=9,det=3)
ID={n:i for i,n in enumerate(order)}
CH=['m','M','m7','M7','s2','s4','d','M9','m9','7','5','a']
CT=[(0,3,7,12),(0,4,7,12),(0,3,7,10),(0,4,7,11),(0,2,7,12),(0,5,7,12),(0,3,6,9),(0,4,7,14),(0,3,7,14),(0,4,7,10),(0,7,12,19),(0,4,8,12)]
NN={'C':0,'D':2,'E':4,'F':5,'G':7,'A':9,'B':11}
pats=[]; patidx={}
def note(s):
    m=re.match(r'^([A-G])([#b]?)(\d)$',s)
    if m: return NN[m[1]]+{'':0,'#':1,'b':-1}[m[2]]+12*int(m[3])
    m=re.match(r'^([0-3])([a-g])$',s)      # chord tone, octave a=1..g=7
    if m: return 0x64+4*(ord(m[2])-97)+int(m[1])
    raise ValueError(s)
plen={}
def pat(txt):
    b=[];d=None;tot=0
    for t in txt.split():
        if t=='|': continue
        if t[0]=='@': b.append(0xA0+ID[t[1:]]); continue
        nd=d
        if ':' in t: t,x=t.split(':'); nd=int(x)
        leg=t[0]=='~'
        if leg: t=t[1:]
        cont=leg or t in('.','_')
        if nd!=d:
            if cont: b.append(0x62)
            b.append(0x80+nd-1); d=nd
            if leg: pass
        elif leg: b.append(0x62)
        if t=='.': b.append(0x60)
        elif t=='_': b.append(0x61)
        elif t[0]=='!': b.append(0xE0+ID[t[1:]])
        else: b.append(note(t))
        tot+=d
    b.append(0xFF); k=tuple(b)
    if k not in patidx: patidx[k]=len(pats); pats.append(k); plen[patidx[k]]=tot; assert len(b)<250
    return patidx[k]
LV={'full':0,'echo':1,'faint':2,'pan':3,'mid':4}
songs=[]
class Song:
    def __init__(s,**k): s.__dict__.update(k)
def orderlist(txt,pp):
    b=[];tot=0;rep=1;loop=None;pos={}
    for t in txt.split():
        if t=='LOOP': loop=len(b); lt=tot
        elif t[0]=='x' and t[1:].isdigit(): rep=int(t[1:]); assert 1<rep<=16; b.append(0xE0+rep-1)
        elif t[0] in'+-' : b.append(0xA0+int(t))
        elif t[0]=='=': b.append(0xF0+LV[t[1:]])
        elif t[0]=='d' and t[1:].isdigit(): b+= [0xFB,int(t[1:])]; tot+=int(t[1:])
        else:
            b.append(pp[t]); tot+=plen[pp[t]]*rep; rep=1
    if loop is None: b.append(0xFF); return b,tot,None
    b+=[0xFE,loop]; return b,tot,tot-lt
def filt(base,lfo=0,depth=0,env=0,spd=0,res=0,route=0,mode=0x10,m=0): return [base,lfo,depth,env,spd,res<<4|route,mode|15,m]
def song(name,sp,chords,pp,ch,fl,fr,thr=(0,1,0,0,1,0),force=3,rpc=16):
    pp={k:pat(v) for k,v in pp.items()}
    c=[];lp=0;n=0
    for t in chords.split():
        if t=='LOOP': lp=len(c); continue
        r,q=t.split('.'); c.append(CH.index(q)<<4|int(r))
    cl=(len(c)-lp)*rpc; c+=[0xFF,lp]
    fl=fl[:6]+[fl[6]&0xf0|13]+fl[7:]
    os_=[orderlist(x,pp) for x in ch]
    print('%-8s rows/loop'%name,[(o[1],o[2]) for o in os_],'chords',cl,'loop s %.1f'%(cl*(sp[0]+sp[1])/2/50))
    for o in os_:
        if o[2] and cl%o[2]: print('   !! loop mismatch',o[2],cl)
    songs.append((name,sp,rpc,force,c,[o[0] for o in os_],thr,fl,fr))
# SATZ=2: Musik der zweiten Karte. songs2.py ersetzt die Stuecke 2-5, alles andere bleibt gleich
SATZ=int(os.environ.get('SATZ','1'));Q=open(D+'/songs.py').read()
if SATZ==2:
    i=Q.index('# ---------------------------------------------------------------- 2 dusk');j=Q.index('# ---------------------------------------------------------------- 6 boss')
    Q=Q[:i]+open(D+'/songs2.py').read()+Q[j:]
exec(Q)
# ---- effects: vol<<4|release, prio, segments (ctrl, freq hi or 'note', delta*32, frames)
FX=[
 (0x33,2,[(0x11,'E7',-90,2),(0x10,0,-90,2)]),                                              #0 shot
 (0xB5,4,[(0x81,0x70,-60,1),(0x41,0x2A,-60,2),(0x81,0x48,-60,2),(0x80,0,-60,3)]),                          #1 hit
 (0xFA,7,[(0x81,0x90,0,2),(0x41,0x1A,-40,3),(0x81,0x48,-22,8),(0x81,0x18,-6,8),(0x80,0x10,-4,16)]),           #2 explosion
 (0xFB,8,[(0x81,0x80,0,1),(0x41,0x14,-14,4),(0x81,0x30,-20,6),(0x81,0x20,30,3),(0x81,0x24,-14,16),(0x80,0x0C,-3,30)]), #3
 (0xB6,5,[(0x11,'E6',0,2),(0x11,'A6',0,2),(0x11,'C#7',0,2),(0x11,'E7',0,2),(0x10,'A7',0,8)]), #4 orb
 (0xFB,10,[(0x81,0xA0,0,2),(0x21,0x30,-60,6),(0x81,0x30,-30,4),(0x21,0x20,-40,7),(0x81,0x18,-12,6),(0x21,0x10,-14,9),(0x20,0,-4,14)]), #5 damage
 (0xFC,9,[(0x21,0x08,70,10),(0x81,0xF0,-90,3),(0x81,0xC0,-50,24),(0x80,0x40,-9,34)]),         #6 nova
 (0x54,3,[(0x41,0x1A,-30,3),(0x40,0,-30,4)]),                                               #7 enemy bullet
 (0x73,3,[(0x41,'A6',0,1),(0x41,'E7',0,1),(0x40,0,0,3)]),                                   #8 click
 (0xC9,10,[(0x81,0x06,24,12),(0x81,0,90,10),(0x21,0x90,-120,6),(0x11,0x20,100,12),(0x10,0,120,10)]), #9 rewind
 (0xA9,7,[(0x11,'A5',0,2),(0x41,'E6',0,2),(0x11,'B6',0,2),(0x41,'E6',0,2),(0x11,'A6',0,3),(0x41,'E7',0,2),(0x11,'B7',0,3),(0x10,'E7',0,16)]), #10 echo
 (0x96,5,[(0x41,'A5',0,4),(0x40,'A5',0,3),(0x41,'F5',0,5),(0x40,'F5',0,8)]),                #11 warning
 (0xEC,8,[(0x81,0xD0,0,2),(0x81,0x30,-40,3),(0x81,0x18,20,4),(0x81,0x1C,-14,12),(0x81,0x0A,6,8),(0x81,0x0C,-3,14),(0x80,0x06,0,40)]), #12 thunder
 (0xFA,9,[(0x21,0x05,20,6),(0x81,0x14,0,1),(0x21,0x0B,-5,5),(0x81,0x10,0,1),(0x21,0x0A,-5,6),(0x81,0x0E,0,1),(0x41,0x08,-3,8),(0x81,0x0C,-4,3),(0x21,0x06,-2,10),(0x20,0,-2,20)]), #13 roar
]
def _emit():
    code=open(D+'/engine.s').read().rstrip()+'\n'
    out('.segment "RODATA"')
    f=[min(65535,round(16.3515978*2**(n/12)*2**24/985248)) for n in range(96)]
    byt('au_ftl',[x&255 for x in f]); byt('au_fth',[x>>8 for x in f])
    byt('au_oct',[12*(i+1) for i in range(7)])
    byt('au_chords',[x for c in CT for x in c])
    used=[]; st={}; w=[];a=[];d=[]
    for n in order:
        k=I[n][0]
        if k in st: continue
        st[k]=len(w)
        for r in W[k]:
            if r[0]=='L': w.append(0);a.append(st[k]+r[1]);d.append(0)
            else: w.append(r[0]);a.append(r[1]);d.append(r[2]-1)
    assert len(w)<=256
    byt('au_wave',w);byt('au_warp',a);byt('au_wdl',d)
    byt('au_i_wt',[st[I[n][0]] for n in order])
    for j,l in enumerate(['ad','sr','pw','ps','pd','vd','vw','gl','lay','det']): byt('au_i_'+l,[I[n][j+1] for n in order])
    byt('au_sfx_prio',[x[1] for x in FX]);byt('au_sfx_vr',[x[0] for x in FX])
    s=[];g=[]
    for x in FX:
        s.append(len(g))
        for c_,f_,dt,l in x[2]:
            if isinstance(f_,str): g.append((c_|8,note(f_),dt,l))
            else: g.append((c_,f_,dt,l))
        g.append((0,0,0,0))
    byt('au_sfx_seg',s)
    for j,l in enumerate(['ctl','f','dt','len']): byt('au_g_'+l,[x[j] for x in g])
    out('au_patl:');[out('\t.byte <au_pt%d'%i) for i in range(len(pats))]
    out('au_path:');[out('\t.byte >au_pt%d'%i) for i in range(len(pats))]
    byt('au_endpat',[0xFF])
    for i,p in enumerate(pats): byt('au_pt%d'%i,p)
    out('au_songs:');[out('\t.word au_sg%d'%i) for i in range(len(songs))]
    for i,(name,sp,rpc,force,c,os_,thr,fl,fr) in enumerate(songs):
        out('; song %d %s'%(i,name))
        byt('au_sg%d'%i,[sp[0],sp[1],rpc,force]); out('\t.word au_ch%d'%i)
        for j in range(6): out('\t.word au_or%d_%d'%(i,j))
        byt('',thr);byt('',fl);byt('',fr);byt('au_ch%d'%i,c)
        for j in range(6): byt('au_or%d_%d'%(i,j),os_[j])
    open(D+('/../audio2.s' if SATZ==2 else '/../audio.s'),'w').write(code+'\n'.join(R)+'\n')
    print('patterns',len(pats),'pattern bytes',sum(map(len,pats)),'waves',len(w),'ins',len(order))
assert len(pats)<=128
_emit()
