import math
o=open('tables.inc','w')
def T(n,v):
    v=[int(x)&255 for x in v]; o.write(n+':\n')
    for i in range(0,len(v),16): o.write(' .byte '+','.join(map(str,v[i:i+16]))+'\n')
def cl(v,a,b): return max(a,min(b,v))
o.write('.segment "INITTAB"\n')
D1=lambda:o.write('.segment "DATA"\n')
D2=lambda:o.write('.segment "DATA2"\n')
# log tables, 32 per octave
T('LG',[0]+[round(32*math.log2(i)) for i in range(1,128)])
T('T1',[cl(round(math.atan(2**((d-128)/32))*128/math.pi),0,63) for d in range(256)])     # angle 0..63
T('T2',[round(16*math.log2(1+2**(2*(d-128)/32))) for d in range(256)])
# zone (4.4 fixed) from log r : r in units of 2 hires px
T('ZN',[cl(16*(2**(i/32)-8)/7.6,0,240) for i in range(256)])
o.write('.segment "DATA"\n')
# dither: v=(s+7-th)>>3
M=[[0,4,1,5],[6,2,7,3]]
pv=lambda s,l,x:min(3,(s+7-M[l][x])>>3)
for l in (0,1):
    T(f'PH{l}',[pv(s,l,0)<<6|pv(s,l,1)<<4 for s in range(25)])
    T(f'PL{l}',[pv(s,l,2)<<2|pv(s,l,3) for s in range(25)])
T('CT',[42*math.sqrt(1-(i/46)**2) for i in range(46)]+[0,0])
D2()
T('AW',[40*math.sqrt(1-i/32) for i in range(32)])
D2()
T('STL',[0]+[cl(round(32*256/i),0,65535)&255 for i in range(1,33)])
D2()
T('STH',[0]+[cl(round(32*256/i),0,65535)>>8 for i in range(1,33)])
D1()
T('SQ',[min(255,(d*d)/16) for d in range(-56,57)])
T('RT',[math.sqrt(i*16) for i in range(256)])     # radius from r^2/16
# iris profile by (r - offset): glow around the pupil, bright iris, dark limbal ring, bloodshot ball fading out
prof=[]
for r in range(64):
    if r<3: v=16+r*2
    elif r<9: v=23-(r-3)*.6
    elif r<16: v=19-(r-9)*1.0
    elif r<18: v=8-(r-16)*4
    elif r<20: v=0
    else: v=12-(r-20)*.36
    prof.append(cl(round(v),0,24))
D2()
T('PROF',prof)
D1();import random; random.seed(7)
n=[0]*128
for k in range(22):
    c=random.randrange(128);w=random.choice([2,3,4]);h=random.uniform(3,7)
    for d in range(-w,w+1): n[(c+d)&127]=max(n[(c+d)&127],h*(1-abs(d)/(w+1)))
T('NOI',[cl(round(x),0,7) for x in n])
T('WAV',[round(16*max(0,math.sin(i*math.pi/128)*.8+.2*math.sin(3*i*math.pi/128)+.12)**1.3) for i in range(0,256,2)])
T('LID',[16,3,0,11,7,2,5,1,0,0,0,1])
D2()
T('DK',[0,0,0,1,1,1,2,2,3,3,4,5,6,7,8,9])
D1()
T('BAY',[0,8,2,10,12,4,14,6,3,11,1,9,15,7,13,5])
# rim: 16 bit pattern px0=10 px1=01
el0=[];el1=[];er0=[];er1=[];ml=[];mr=[]
for s in range(4):
    v=0x9000>>(2*s); el0.append(v>>8);el1.append(v&255);ml.append((0xff00>>(2*s))&255)
    # right end exclusive br at sub position s of byte cR: px br-1=10, br-2=01 -> 16 bits [cR-1,cR]
    v=((0b0110)<<(16-4))>>(2*(s+2)); er0.append(v>>8);er1.append(v&255);mr.append(0xff>>(2*s))
T('EL0',el0);T('EL1',el1);T('ML',[~x for x in ml] if 0 else ml);T('ER0',er0);T('ER1',er1);T('MR',mr)
# ---- bobs: 11 px x h pairs, transparent None
def disc(r,tip=False):
    h=2*r+1;g=[]
    for y in range(-r,r+1):
        l=[]
        for x in range(-5,6):
            d=math.hypot(x,y)
            if d>r+.35: l.append(None);continue
            q=math.hypot(x+r*.35,y+r*.4)
            if d>r-.65: v=0
            elif tip: v=3 if q<r*.55 else 2
            elif q<r*.62: v=2
            else: v=1 if y<r*.45 or (x+y)&1 else 0
            l.append(v)
        g.append(l)
    return g
def eye(op):
    g=[]
    for y in range(-2,3):
        l=[]
        for x in range(-5,6):
            w=[5,3.6,0][abs(y)] if op==2 else [4,0,0][abs(y)]
            if abs(x)<=w and w: l.append(0 if (op==2 and abs(x)<=0) else (3 if op==2 and abs(x)<=2 and y<=0 else 2))
            else: l.append(1 if abs(y)==(2 if op==2 else 1) and abs(x)<=3 else None)
        g.append(l)
    return g
B=[disc(5),disc(4),disc(3),disc(4,True),eye(2)]
o.write('.segment "CTAB"\n')
for l in (0,1):
    for x in range(4): T(f'C{l}{x}',[pv(max(0,min(24,s-7)),l,x)<<(6-2*x) for s in range(32)])
D1();o.write('.align 8\n');addr=[]
for i,g in enumerate(B):
    for s in range(4):
        v=[]
        for l in g:
            row=[None]*s+l+[None]*(5-s)
            for c in range(4):
                m=d=0
                for x in range(4):
                    p=row[c*4+x]; m=m<<2|(3 if p is None else 0); d=d<<2|(p or 0)
                v+=[m,d]
        T(f'B{i}_{s}',v);addr.append(f'B{i}_{s}')
o.write('BAL: .byte '+','.join('<'+a for a in addr)+'\nBAH: .byte '+','.join('>'+a for a in addr)+'\n')
T('BH',[len(g) for g in B])
o.close()
