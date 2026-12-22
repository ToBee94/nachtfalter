import re,sys
import numpy as np
from PIL import Image
P=[0,0xffffff,0x813338,0x75cec8,0x8e3c97,0x56ac4d,0x2e2c9b,0xedf171,0x8e5029,0x553800,0xc46c71,0x4a4a4a,0x7b7b7b,0xa9ff9f,0x706deb,0xb2b2b2]
R=np.array([[c>>16,c>>8&255,c&255] for c in P],np.uint8)
T={};cur=None
for l in open('colours.inc'):
    m=re.match(r'(\w+):',l)
    if m: cur=m[1];T[cur]=[]
    m=re.search(r'\.byte (.*)',l)
    if m: T[cur]+=[int(v) for v in m[1].split(',')]
SPR=open('sprites.bin','rb').read(); INC=dict(re.findall(r'(\w+) = (\d+)',open('gfx.inc').read()))
def sprite(im,n,x,y,col):
    for j in range(21):
        for i in range(12):
            v=SPR[n*64+j*3+i//4]>>(6-2*(i%4))&3
            if v and 0<=y+j<200 and 0<=x+i<im.shape[1]: im[y+j,x+i]=[0,0,col,1][v]
def cell(im,b,x,y,c,bgl):
    for j in range(8): 
        for i in range(4): im[y+j,x+i]=[bgl[j],*c][b[j]>>(6-2*i)&3]
def text(im,s,x,y,c,wide=False):
    f=open('fontw.bin' if wide else 'font.bin','rb').read(); n=16 if wide else 8
    for ch in s:
        o=(ord(ch)-32)*n
        for q in range(n//8):
            for j in range(8):
                for i in range(4):
                    if f[o+q*8+j]>>(6-2*i)&3: im[y+j,x+i]=c
            x+=4
def frame(st,scr,level,sprites=(),logo=False,light=None,cols=40):
    d=open(('stage%d'%(st+1) if st<4 else 'title')+'.bin','rb').read(); im=np.zeros((200,cols*4),int); g=T['st_grad'][st*112:st*112+112]
    def lv(cx,cy):
        if light is None: return level
        return max([level]+[int(max(0,min(7,9-(((cx*4+2-lx)*2)**2+(cy*8+4-ly)**2)**.5/(8*s)))) for lx,ly,s in light])
    lg=open('logo.bin','rb').read()
    for r in range(7):
        for c in range(min(cols,40)):
            o=r*40+c; s=lg[o*8:o*8+8] if logo else d[0x3600+o*8:0x3608+o*8]
            cell(im,s,c*4,16+r*8,[T['logo_c01'][r],T['logo_c10'][r],T['logo_c11'][r]] if logo else T['st_sky'][st*3:st*3+3],g[r*8:r*8+8])
    for r in range(16):
        for c in range(cols):
            o=r*128+(c+scr[0 if r<5 else 1 if r<11 else 2])%128; a=d[o]|d[2048+o]<<8; b=d[a-0x8000:a-0x8000+8]; L=lv(c,9+r); t=lambda k:T['st_'+k][st*8+L]
            if r<5: cell(im,b,c*4,72+r*8,T['st_mtn'][st*3:st*3+3],g[56+r*8:64+r*8])
            elif r<11: cell(im,b,c*4,72+r*8,[t('fbody'),t('fedge'),t('fglow')],[T['st_mtn'][st*3]]*8)
            else: cell(im,b,c*4,72+r*8,[t('gbody'),t('gbg'),t('gglow')],[2]*8)
    for s in sprites: sprite(im,*s)
    return im
def save(im,fn,k=2):
    a=R[im]; a=np.repeat(np.repeat(a,2*k,1),k,0); Image.fromarray(a).save(fn)
if __name__=='__main__':
    p=lambda n:int(INC['P_'+n])-16
    for st in range(5):
        a=frame(st,(0,0,0),5,cols=128)[72:]; save(np.vstack([a[:,:256],np.zeros((4,256),int),a[:,256:]]),f'pv_pan{st+1}.png',3)
        sc=[(4,38,30),(50,68,20),(50,10,5),(24,48,6),(0,0,0)][st]; boss=['SPID','KBAT','OWL','DARK','DARK'][st]; bc=[2,4,8,6,6][st]
        S=[(p('MOTH')+4,40,120,7),(p('GNAT'),66,100,5),(p('BAT')+1,80,60,4),(p('THIEF'),70,140,10),(p('EYEB'),30,50,14)]+([(p(boss)+k,112+k%3*12,90+k//3*21,bc) for k in range(6)] if st<4 else [])
        F1=frame(st,sc,0,S,st==4,[(46,130,1)]); F2=frame(st,tuple(v+40 for v in sc),0,(),False,[(110,150,1.6),(30,160,3)]); text(F1,'PUNKTE 012345 LICHT 98',0,4,7); text(F2,'NACHT 2: FROST',0,4,1,True); save(np.hstack([F1,F2]),f'pv_game{st+1}.png',3)
    save(np.vstack([np.hstack([frame(s,(8,20,20),L)[88:] for L in(0,1,2,3)]+[np.zeros((112,2),int)]) for s in range(4)]),'pv_levels.png',1)
    d=open('map.bin','rb').read(); im=np.zeros((200,160),int)
    for o in range(1000): s=d[8000+o]; cell(im,d[o*8:o*8+8],o%40*4,o//40*8,[s>>4,s&15,d[9000+o]],[0]*8)
    save(im,'pv_map.png',4)
