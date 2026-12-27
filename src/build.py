import subprocess,sys,os,re
sys.path.insert(0,'.')
from pack import pack,pack2
os.chdir(os.path.dirname(os.path.abspath(__file__)))
G='../gfx/';CA=os.environ.get('CC65_BIN','')and os.environ['CC65_BIN'].rstrip('/')+'/'
rd=lambda p:open(p,'rb').read() if os.path.exists(p) else b''
def run(c):
    r=subprocess.run(c,shell=True,capture_output=True,text=True);return r.returncode,r.stdout+r.stderr
inv=dict(beq='bne',bne='beq',bcc='bcs',bcs='bcc',bmi='bpl',bpl='bmi')
def asm(src,obj,args=''):
    fixed={}
    for _ in range(12):
        rc,o=run(f'{CA}ca65 -g {args} -I ../gfx -I ../audio -I ../world -I ../loader --bin-include-dir ../loader --bin-include-dir ../gfx --bin-include-dir ../audio {src} -o {obj}')
        e={}
        for f,n in re.findall(r'(\S+?)(?:\(\d+\))?[:(](\d+)\)?: Error: Range error',o): e.setdefault(f,set()).add(int(n))
        if not e:
            if rc: print(o[:3000]);sys.exit(1)
            return
        for f,ns in e.items():
            L=open(f).read().split('\n')
            for n in sorted(ns,reverse=True):
                m=re.match(r'(.*?)\b(b\w\w) (\S+)(.*)',L[n-1])
                if not m: print('?',f,n,L[n-1]);sys.exit(1)
                L[n-1:n]=[f'{m[1]}{inv[m[2]]} *+5',f' jmp {m[3]}']
            open(f,'w').write('\n'.join(L))
def labels(p): return {m[1]:int(m[0],16) for m in re.findall(r'al 00([0-9A-F]{4}) \.(\S+)',open(p).read())}
os.makedirs('../dist/loader',exist_ok=True)
import lang
LB=lang.make('.')
# --- Klang nach $E000
for n in('','2'):                                  # Zeichensatz zuerst: die Adressen sind dann in beiden Musiksaetzen gleich
    open('aud.s','w').write('.segment "ZEROPAGE"\n.segment "CODE"\nfont: .incbin "font.bin"\nhudg: .incbin "hud.bin"\n'+open('extras.inc').read()+f'.include "audio{n}.s"\n')
    open('aud.cfg','w').write('MEMORY { ZP: start=$F2,size=6; A: start=$E000,size=$1FE0,file=%O; }\nSEGMENTS { ZEROPAGE: load=ZP,type=zp; CODE: load=A,type=rw; RODATA: load=A,type=ro,optional=yes; }\n')
    asm('aud.s','aud.o');rc,o=run(f'{CA}ld65 -C aud.cfg aud.o -o aud{n}.bin -Ln aud{n}.lbl');assert not rc,o
A=labels('aud.lbl');A2=labels('aud2.lbl');AK=('au_init','au_song','au_sfx','au_tick','au_out','au_state','au_state_end','au_layer','au_low','font','hudg','capL','capM','capR')
assert all(A[k]==A2[k] for k in AK if k in A)
open('aulab.inc','w').write('\n'.join(f'{k}=${v:04X}' for k,v in A.items() if k in AK)+'\n')
# --- Daten packen (Reihenfolge = Tabellenindex)
stub=lambda n,l:rd(G+n) or bytes(l)
T=bytearray(rd(G+'title.bin'));lg=rd(G+'logo.bin')
for i,v in enumerate(lg):
    if v: T[0x3600+i]=v
ov=lambda p:rd(p) or bytes(16)
N={};items=[]                                     # Liste der gepackten Teile; items.inc macht daraus die Nummern IT_...
def it(name,d,a,w=1): N.setdefault(name,len(items));items.append((d,a,w))
for n in(1,2,3,4,5,6,1,2,1,2,3,4,5,6,7,8): it('WELT',rd(G+f'stage{n}.bin'),0x8000)     # 0-15: Landschaft je Welt; gleiche Daten werden nur einmal abgelegt
it('TITEL',bytes(T),0x8000,0);it('AUD',rd('aud.bin'),0xE000,0);it('SPR',rd(G+'sprites.bin'),0x4400,0);it('AUD2',rd('aud2.bin'),0xE000)
it('MAP',ov('../world/ov_map.bin'),0x8000);it('KARTE',ov('../world/ov_karte.bin'),0xA000);it('BOSSOV',ov('../boss/ov_boss.bin'),0x8000);it('INTRO',ov('ov_intro.bin'),0x8000);it('EXT',ov('ov_ext.bin'),0xA000)
for n,a in zip((0,1,2,3,4,5,0,1,0,1,2,3,4,5,6,7),(0x5700,0x5700,0x4E00,0x4E00,0x5700,0x5700,0x5700,0x4E00,0x5700,0x5700,0x4E00,0x4E00,0x5700,0x5700,0x5700,0x5700)): it('SET',rd(G+f'set{n}.bin'),a)
for n in(4,5,6,7): it('BOSS',rd(G+f'boss{n}.bin'),0x4E00)
LV=rd('../world/levels.bin')
for d in LB: it('LANG',d,0x8800)
for k in range(0,len(LV),0x2C00): it('LEVEL',LV[k:k+0x2C00],0x8800)
it('FARBEN',rd(G+'farben.bin'),0x8800)
open('items.inc','w').write(''.join(f'IT_{k}={v}\n' for k,v in N.items())+f'LVLEN={len(LV)}\n')
import hashlib,pickle
C=pickle.load(open('cache2.pkl','rb')) if os.path.exists('cache2.pkl') else {}
blob=[b'',b''];tab=[];gone={}
for i,(d,a,w) in enumerate(items):
    h=hashlib.md5(d).hexdigest()
    if h not in C: C[h]=pack2(d)
    p=C[h]
    if (h,w) in gone: tab.append(gone[h,w]+(a,));continue
    gone[h,w]=(0x4700+len(blob[0]),0xF0) if w==0 else (len(blob[1])&0xffff,0xF3+(len(blob[1])>>16));tab.append(gone[h,w]+(a,))
    print(i,len(d),'->',len(p));blob[w]+=p
pickle.dump(C,open('cache.pkl','wb'))
print('Hauptteil',len(blob[0]),'von',0x9000,'Datenpaket',len(blob[1]));assert len(blob[0])<=0x8000 and len(blob[1])<=0x20000
open('t.dat' if os.environ.get('NOLD') else '../dist/nfdata.bin','wb').write(blob[1])
assert len(tab)<=96;TB=b''.join(bytes([s&255,s>>8,b,a&255,a>>8,0,0,0]) for s,b,a in tab)
open('unp.cfg','w').write('MEMORY { A: start=$0400,size=$400,file=%O; }\nSEGMENTS { CODE: load=A,type=rw; }\n')
asm('unp.s','unp.o');rc,o=run(f'{CA}ld65 -C unp.cfg unp.o -o unp.bin');assert not rc,o
blob[0]=TB.ljust(0x300,b'\0')+rd('unp.bin').ljust(0x400,b'\0')+blob[0]
sys.path.insert(0,'../loader');import ldtool,mkdisk
D1=blob[1];chunks=[(D1[i:i+0x8000],0xF30000+i) for i in range(0,len(D1),0x8000)]
NL=os.environ.get('NOLD')
NP=0 if NL else ldtool.make(chunks,'../dist/loader')
open('ldr.cfg','w').write('MEMORY { ZP: start=$02,size=$1e; A: start=$C000,size=$1000,file=%O; }\nSEGMENTS { ZEROPAGE: load=ZP,type=zp,optional=yes; CODE: load=A,type=rw; RODATA: load=A,type=ro,optional=yes; }\n')
if NL: open('ldr.bin','wb').write(b'\x18\x60')
else:
    asm('ldr.s','ldr.o');rc,o=run(f'{CA}ld65 -C ldr.cfg ldr.o -o ldr.bin');assert not rc,o
print('Lader',len(rd('ldr.bin')))
run('python3 mkplay.py')
asm('main.s','main.o');rc,o=run(f'{CA}ld65 -C link.cfg main.o -m main.map -Ln main.lbl');
if rc: print(o);sys.exit(1)
for l in open('main.map'):
    if re.match(r'(CODE|RODATA|STATE|BSS|ZEROPAGE) ',l): print(l.strip())
PIC=rd(G+'loadpic.bin');assert len(PIC)==10256 and len(blob[0])<=0x8000-10256      # Ladebild ans Ende des Datenteils: $97F0
p=rd('main.prg');p=p.ljust(2+0x37FF,b'\0')+blob[0].ljust(0x8000-10256,b'\0')+PIC+rd('ldr.bin')
assert len(p)-2+0x801<=0xD000
ML=labels('main.lbl');open('mainlab.inc','w').write(open('../gfx/gfx.inc').read()+''.join(f'{k}=${v:04X}\n' for k,v in ML.items() if re.match(r'^[A-Za-z_]\w*$',k) and not k.startswith(('P_','N_','H_')))+open('aulab.inc').read())
open('intro.cfg','w').write('MEMORY { A: start=$8000,size=$4000,file="ov_intro.bin"; }\nSEGMENTS { CODE: load=A,type=rw; }\n')
open('ext.cfg','w').write('MEMORY { A: start=$A000,size=$1600,file="ov_ext.bin"; }\nSEGMENTS { CODE: load=A,type=rw; }\n')
old=rd('ov_ext.bin')+rd('ov_intro.bin')+rd('../world/ov_map.bin')+rd('../world/ov_karte.bin')+rd('../boss/ov_boss.bin')
for d in('world','boss'):
    rc,o=run(f'cd ../{d} && python3 build.py '+('real' if d=='boss' else ''))
    if rc:
        print(d,o[-1500:])
        if len(sys.argv)>1: sys.exit(1)       # beim ersten Durchlauf eines frischen Klons normal
asm('intro.s','intro.o');rc,o=run(f'{CA}ld65 -C intro.cfg intro.o -o ov_intro.bin');assert not rc,o
asm('ext.s','ext.o');rc,o=run(f'{CA}ld65 -C ext.cfg ext.o -o ov_ext.bin');assert not rc,o
print('Zusatzmodul',len(rd('ov_ext.bin')),'von',0x1600)
if rd('ov_ext.bin')+rd('ov_intro.bin')+rd('../world/ov_map.bin')+rd('../world/ov_karte.bin')+rd('../boss/ov_boss.bin')!=old and len(sys.argv)<2: os.execvp('python3',['python3','build.py','x'])
OUT='t.prg' if NL else '../dist/Nachtfalter_Ultimate.prg';open(OUT,'wb').write(p);print('PRG',len(p))
if not NL:
    # Startprogramm fuer die Diskette: Lader + gepacktes Ladebild; das Hauptprogramm kommt als NFDATA3/4 mit dem Schnelllader (REU $F5)
    out='../dist/loader';m=p[2:2+0x97F0-0x801];mc=[(m[k:k+0x8000],0xF50000+k) for k in range(0,len(m),0x8000)]
    for k,(d,a) in enumerate(mc): open(f'{out}/NFDATA{len(chunks)+1+k}','wb').write(b'\0\x40'+d)
    open('../loader/ldinfo4.inc','w').write(ldtool.info(chunks+mc,ldtool.ver(chunks)))
    asm('ldr.s','ldrb.o','-D BOOT');rc,o=run(f'{CA}ld65 -C ldr.cfg ldrb.o -o ldrb.bin');assert not rc,o
    run(f'{CA}ld65 -C ldr.cfg ldr.o -o ldr.bin')
    open('pic.pk','wb').write(pack(PIC));open('mlen.inc','w').write(f'MLEN={len(m)}\n')
    open('boot.cfg','w').write('MEMORY { HD: start=$07FF,size=2,file="boot.prg"; M: start=$0801,size=$37FF,file="boot.prg"; }\nSEGMENTS { HDR: load=HD,type=ro; CODE: load=M,type=rw; }\n')
    asm('boot.s','boot.o','--bin-include-dir .');rc,o=run(f'{CA}ld65 -C boot.cfg boot.o -o boot.prg');assert not rc,o
    print('Startprogramm',len(rd('boot.prg')))
    print('frei auf Diskette',mkdisk.make('../dist/Nachtfalter_Ultimate.d64','boot.prg',[f'{out}/NFDATA{k+1}' for k in range(len(chunks+mc))],il=9,skew=14))
import shutil
if not NL:
    for f in os.listdir('../dist'):                 # keine alten Teile liegen lassen
        if re.match(r'NFDATEN\d*\.prg$',f): os.remove('../dist/'+f)
    assert NP==2,'Zahl der NFDATEN-Dateien geaendert: Texte in ldr.s und README anpassen'
    for i in range(NP): shutil.copy(f'../dist/loader/NFDATEN{i+1}.PRG',f'../dist/NFDATEN{i+1}.prg')
