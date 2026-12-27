#!/usr/bin/env python3
"""ov_map.bin bauen. Aufruf: build.py [main.lbl] (Vorgabe ../src/main.lbl). save.s muss in main eingebunden sein (Symbole svb, sv_...)."""
import os,re,sys,subprocess,math
W=os.path.dirname(os.path.abspath(__file__));lbl=os.path.abspath(sys.argv[1] if len(sys.argv)>1 else W+'/../src/main.lbl');os.chdir(W)
sys.path.insert(0,W+'/../src')
from pack import pack,unpack
CA=os.environ.get('CC65_BIN','')and os.environ['CC65_BIN'].rstrip('/')+'/'
L={m[1]:int(m[0],16) for m in re.findall(r'al 00([0-9A-F]{4}) \.(\w+)\n',open(lbl).read())}
for m in re.findall(r'(\w+)=\$([0-9A-F]+)',open(os.path.dirname(lbl)+'/aulab.inc').read()): L.setdefault(m[0],int(m[1],16))
NEED='vb tick joy joyO ln evN evL bL1 bL2 sp0 sp1 sp2 sp3 t0 t1 input fired textat putch sfx au_tick sinT L21 L16 lit pXl ylo yhi cl320 ch320 svb svF svHi svNode sv_store sv_chk svOpt langd unpk sv_sum sv_sumx svC svm'.split()
miss=[n for n in NEED if n not in L];assert not miss,('fehlt in main.lbl:',miss)
open('mainlab.inc','w').write(''.join(f'{n}=${L[n]:04X}\n' for n in NEED))
# --- Karte
b=lambda n:[int(x) for x in re.search(n+r':\s*\.byte ([\d,]+)',open('../gfx/map.inc').read())[1].split(',')]
MX,MY=31,50     # Mondmitte (Multicolor-x, y)
x,y,cx,cy=[b(n) for n in('map_x','map_y','map_cx','map_cy')];x.append(MX+6);y.append(MY+40);cx.append(6);cy.append(5)
nav=[]
for i in range(21):
    nb=[j for j in(i-1,i+1) if 0<=j<21]
    for k,(dx,dy) in enumerate(((0,-1),(0,1),(-1,0),(1,0))):
        best=.35;t=255
        for j in nb:
            u,v=(x[j]-x[i])*2,y[j]-y[i];c=(u*dx+v*dy)/math.hypot(u,v)
            if c>best: best=c;t=j
        if t==255 and k==3 and i<20: t=i+1      # rechts = weiter, links = zurueck, falls sonst nichts passt
        if t==255 and k==2 and i: t=i-1
        nav.append(t)
    row=nav[-4:]
    for j in nb:                                # jeder Nachbar muss erreichbar sein
        if j not in row:
            u,v=(x[j]-x[i])*2,y[j]-y[i]
            c=sorted(range(4),key=lambda k:-(u*(0,0,-1,1)[k]+v*(-1,1,0,0)[k]))
            for k in c:
                if row[k]==255: nav[i*4+k]=j;break
            else: nav[i*4+(3 if j>i else 2)]=j
    row=nav[-4:];assert all(j in row for j in nb),(i,row)
by=lambda n,v:n+':\n'+''.join(' .byte '+','.join(str(int(q)&255) for q in v[i:i+20])+'\n' for i in range(0,len(v),20))
ease=[round(255*(3*t*t-2*t**3)) for t in(i/255 for i in range(256))]
sq=[i*i>>3 for i in range(46)]
D=[math.sqrt(i*8)*2 for i in range(256)]        # Abstand in Hires-Pixeln
fall=lambda r,p,e=1.0:[max(0,round(p*(1-(v/r)**e))) if v<r else 0 for v in D]
import random
rn=random.Random(4);fl=[max(0,min(3,round(1.2+math.sin(i*.39)*.8+math.sin(i*.15)*.7+rn.uniform(-.5,.5)))) for i in range(256)]
beat=[min(8,max(0,round(8-8*max(math.exp(-((i-14)/9)**2),.75*math.exp(-((i-40)/10)**2))))) for i in range(128)]
fw=open('../gfx/fontw.bin','rb').read();WF=[]      # breite Zeichen fuer den Code: 1 Bit je Bildpunkt, 7 Zeilen
for ch in 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789':
    g=fw[(ord(ch)-32)*16:][:16]
    for r in range(7): v=g[r]<<8|g[r+8];WF.append(sum(1<<k for k in range(8) if v>>2*k&3))
P=lambda l:0 if l<4 else 1 if l<8 else 2 if l<12 else 3 if l<20 or l>=31 else 4
t=by('mapx',x)+by('mapy',y)+by('mapcx',cx)+by('mapcy',cy)+by('nav',nav)+by('sq',sq)+by('beat',beat)
t+='LVP:\n'+''.join(f' .byte >LUT+{P(i-44) if i>=44 else 0}\n' for i in range(44+36))
t+=by('ease',ease)+by('flick',fl[:64])+by('wfont',WF)+by('fallM',fall(72,20,1.1))+by('fallN',fall(34,12,1.2))+by('fallX',fall(88,27,2.2))
open('tabdata.inc','w').write(t);open('tables.inc','w').write(f'MOONX={MX}\nMOONY={MY}\n')
# --- Assemblieren (zu weite Spruenge werden umgeschrieben)
def asm(src,obj,args=''):
    inv=dict(beq='bne',bne='beq',bcc='bcs',bcs='bcc',bmi='bpl',bpl='bmi')
    for _ in range(15):
        r=subprocess.run(f'{CA}ca65 -g {args} {src} -o {obj}',shell=True,capture_output=True,text=True);o=r.stdout+r.stderr;e={}
        for f,n in re.findall(r'(\S+?)(?:\(\d+\))?[:(](\d+)\)?: Error: Range error',o): e.setdefault(f,set()).add(int(n))
        if not e:
            if r.returncode: print(o[:3000]);sys.exit(1)
            return
        for f,ns in e.items():
            T=open(f).read().split('\n')
            for n in sorted(ns,reverse=True):
                m=re.match(r'(.*?)\b(b\w\w) (\S+)(.*)',T[n-1]);T[n-1:n]=[f'{m[1]}{inv[m[2]]} *+5',f' jmp {m[3]}']
            open(f,'w').write('\n'.join(T))
if __name__=='__main__':
    open('world.cfg','w').write('MEMORY { M: start=$8000,size=$3440,file="ov_map.bin"; B: start=$B440,size=$BC0,type=rw; }\nSEGMENTS { CODE: load=M,type=rw,align=256; BUF: load=B,type=bss; }\n')
    asm('world.s','world.o')
    r=subprocess.run(f'{CA}ld65 -C world.cfg world.o -o ov_map.bin -Ln world.lbl -m world.map',shell=True,capture_output=True,text=True)
    if r.returncode: print(r.stderr);sys.exit(1)
    print('ov_map.bin',os.path.getsize('ov_map.bin'),'Byte; frei bis Puffer:',0x3440-os.path.getsize('ov_map.bin'))
    # --- Karte: alle Namen aus dem Hauptprogramm, die karte.s nicht selbst hat
    K=open('karte.s').read()+open('txt_kart.inc').read()+open('names.inc').read()+open('levels.inc').read()+open('../src/lang.inc').read()+open('../gfx/gfx.inc').read()
    own=set(re.findall(r'(?m)^(\w+)(?::|\s*=)',K))|{'ease'}
    open('karlab.inc','w').write(''.join(f'{n}=${v:04X}\n' for n,v in L.items() if re.match(r'^[A-Za-z_]\w*$',n) and n not in own))
    open('kartab.inc','w').write(by('ease',ease))
    open('karte.cfg','w').write('MEMORY { M: start=$A000,size=$1600,file="ov_karte.bin"; }\nSEGMENTS { CODE: load=M,type=rw; }\n')
    asm('karte.s','karte.o')
    r=subprocess.run(f'{CA}ld65 -C karte.cfg karte.o -o ov_karte.bin -Ln karte.lbl',shell=True,capture_output=True,text=True)
    if r.returncode: print(r.stdout+r.stderr);sys.exit(1)
    print('ov_karte.bin',os.path.getsize('ov_karte.bin'),'von',0x1600)
