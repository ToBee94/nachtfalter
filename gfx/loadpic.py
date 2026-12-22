# Ladebild 160x200 Multicolour: riesiger Falter vor dem Mond. Schreibt loadpic.bin (8000 Bitmap, 40*(25 Schirm+25 Farbe), 4*64 Falter) und loadpic.inc
import numpy as np, math, random, sys
from PIL import Image, ImageDraw
S=4
PAL=np.array([(0,0,0),(255,255,255),(136,57,50),(103,182,189),(139,63,150),(85,160,73),(64,49,141),(191,206,114),(139,84,41),(87,66,0),(184,105,98),(80,80,80),(120,120,120),(148,224,137),(120,105,196),(159,159,159)],float)
BAY=np.array([[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]])/16+1/32
Y,X=np.mgrid[0:200,0:160];HX=X*2+1;B=BAY[Y&3,X&3]
def ramp(v,cols):                                   # v 0..1 -> gerasterte Farbtreppe
    t=np.clip(v,0,.9999)*(len(cols)-1);i=t.astype(int);return np.array(cols)[np.minimum(i+((t-i)>B),len(cols)-1)]
def mask(fn):
    im=Image.new('L',(320*S,200*S),0);fn(ImageDraw.Draw(im));a=np.asarray(im,float).reshape(200,S,160,2*S).mean((1,3));return a>127
P=lambda pts:[(x*S,y*S) for x,y in pts]
def poly(*q): return mask(lambda d:[d.polygon(P(p),fill=255) for p in q])
def ell(*q): return mask(lambda d:[d.ellipse([(x-a)*S,(y-b)*S,(x+a)*S,(y+b)*S],fill=255) for x,y,a,b in q])
def lines(w,*q): return mask(lambda d:[d.line(P(p),fill=255,width=int(w*S),joint='curve') for p in q])
mir=lambda pts:[(320-x,y) for x,y in pts]
def curve(pts,n=14):                                # Catmull-Rom
    o=[];q=[pts[0]]+pts+[pts[-1]]
    for i in range(1,len(q)-2):
        for k in range(n):
            t=k/n;o.append(tuple(.5*((2*q[i][c])+(q[i+1][c]-q[i-1][c])*t+(2*q[i-1][c]-5*q[i][c]+4*q[i+1][c]-q[i+2][c])*t*t+(3*q[i][c]-q[i-1][c]-3*q[i+1][c]+q[i+2][c])*t**3) for c in(0,1)))
    return o+[pts[-1]]
MX,MY,MR=160,112,82
r=np.hypot(HX-MX,Y-MY)
img=ramp(np.clip((Y-40)/118,0,1)*.55+.5*np.clip(1-(r-MR)/64,0,1)**1.5,[0,0,6,6,4,4,14,3])
# Mond
moon=r<MR;l=.92-.30*np.clip((HX-MX)/MR*.55+(Y-MY)/MR*.75,-.6,1)
rnd=random.Random(7)
for x,y,q in((-62,4,9),(66,6,10),(-22,-34,10),(20,-28,8),(-56,30,7),(58,34,8),(-34,42,9),(30,46,10),(-70,-14,5),(72,-14,5)):
    d=np.hypot(HX-MX-x,(Y-MY-y)*1.05);l=l-.30*(d<q)+.22*((d>=q)&(d<q+2.2)&(HX-MX-x+Y-MY-y>0))
img=np.where(moon,ramp(l,[9,8,10,7,7,1]),img)
crack=lines(2.6,[(196,44),(188,60),(202,74),(194,90),(210,104),(204,122),(216,138),(212,156)],[(202,74),(216,80),(221,92)],[(204,122),(192,132),(194,146)]);img=np.where(crack&(r<MR+3),0,img)
# Sterne
stars=[]
for _ in range(70):
    x,y=rnd.randrange(160),rnd.randrange(62,150)
    if r[y,x]>MR+26 : img[y,x]=rnd.choice([1,14,15,1]);stars.append((x,y))
# Berge und Wald
def ridge(b,a): return b+sum(k*math.sin(0) for k in a)
h1=np.array([146-10*abs(math.sin(x*.045+.6))-6*abs(math.sin(x*.11+1))+2*math.sin(x*.5) for x in range(160)])
img=np.where((Y>h1[X])&~(moon&(Y<150)),ramp(np.clip(1-(Y-h1[X])/22,0,1)*.8,[0,6,6,14]),img)
def tree(cx,top,w,base):
    p=[];n=6
    for k in range(n):
        y0=top+(base-top)*k/n;y1=top+(base-top)*(k+1.35)/n;ww=w*(k+1.2)/n;p.append([(cx,y0),(cx+ww,y1),(cx-ww,y1)])
    return p
T=[]
for i in range(30):
    x=i*11+rnd.uniform(-4,4);c=abs(x-160)/160;T+=tree(x,150-24*c-rnd.uniform(0,14),7+3*c,166)
forest=poly(*T)|(Y>=158);img=np.where(forest&(Y<168),0,img)
rim=forest&~np.roll(forest,1,0)&(Y<158);img=np.where(rim&(B<.55),6,img)
# Riesenfalter
F=curve([(160,92),(142,74),(112,54),(74,46),(48,54),(56,66),(52,78),(62,88),(66,100),(92,106),(122,108),(152,106)])
H=curve([(154,102),(126,106),(96,110),(82,122),(90,130),(86,140),(100,144),(104,154),(118,148),(130,152),(140,136),(154,122)])
fw=poly(F,mir(F));hw=poly(H,mir(H))
dx=np.abs(HX-160);
img=np.where(lines(5,F+[F[0]],mir(F+[F[0]]),H+[H[0]],mir(H+[H[0]])),0,img)
img=np.where(hw,ramp(.25+.62*np.clip(1-(dx-12)/72,0,1)+.12*np.sin(dx*.35+Y*.2),[6,6,4,14,3]),img)
img=np.where(fw,ramp(.18+.68*np.clip(1-(dx-8)/104,0,1)+.13*np.sin(dx*.28-Y*.33),[6,4,2,8,10,7]),img)
v=[[(156,96),(126,78),(96,62),(60,56)],[(156,98),(118,86),(84,78),(56,78)],[(156,100),(118,95),(88,94),(68,99)],[(152,108),(122,118),(98,130),(90,139)],[(152,110),(132,126),(120,146)]]
img=np.where(lines(1.6,*v,*[mir(q) for q in v])&(fw|hw),0,img)
edge=lines(2.4,F[:62],mir(F[:62]))&(fw);img=np.where(edge,7,img)
tip=(fw&(dx>90))&((np.round((Y+dx*.25)/5)%2)==0);img=np.where(tip,1,img)
for x,y,q in((92,74,11),(112,130,9)):
    for a in(x,320-x):
        d=np.hypot(HX-a,(Y-y)*1.08);ok=fw|hw
        for c,rr in((0,q),(7,q-1.6),(8,q-4),(0,q-5.4)):img=np.where((d<rr)&ok,c,img)
        img=np.where((np.hypot(HX-a+2.4,Y-y+2.2)<2.2)&ok,1,img)
body=ell((160,100,8,13),(160,126,6.4,22));img=np.where(ell((160,100,10,15),(160,126,8.4,24),(160,84,9.4,8.6)),0,img)
img=np.where(body,ramp(.95-np.abs(HX-157)/11-.25*((Y%6)<2),[9,8,10,7,1]),img)
img=np.where(ell((160,84,7.4,6.6)),ramp(.9-np.abs(HX-157)/12,[8,10,7]),img)
for a in(154.4,165.6): img=np.where(np.hypot(HX-a,Y-84)<3.6,1,img);img=np.where(np.hypot(HX-a-.6,Y-84.6)<1.9,0,img)
an=curve([(156,79),(148,68),(134,63),(124,66)]);img=np.where(lines(2.2,an,mir(an)),7,img)
for k in range(4,len(an),4): img=np.where(lines(1.8,[an[k],(an[k][0]+1,an[k][1]+6)],mir([an[k],(an[k][0]+1,an[k][1]+6)])),7,img)
# Augen im Wald
eyes=[]
for x,y,c in((22,155,7),(50,157,10),(96,159,13),(226,159,13),(262,156,10),(298,154,7)):
    for a in(x-4,x+4): img=np.where((np.abs(HX-a)<2.1)&(np.abs(Y-y)<1.6),c,img)
    eyes.append((x//8,y//8))
# Bahn des Falters bleibt frei (Zeilen 20-22), Lampen darunter, Text
img[160:]=0;img=np.where((Y>=160)&(Y<164)&forest,0,img)
# Logo: eigene Farben je Zeile
logo=open('logo.bin','rb').read();src=open('colours.inc').read()
import re
lc=lambda n:[int(x.strip().replace('$','0x'),0) for x in re.search(n+r':[^\n]*\n\s*\.byte ([^\n;]+)',src)[1].split(',')]
C1,C2,C3=lc('logo_c01'),lc('logo_c10'),lc('logo_c11')
for i in range(280):
    if any(logo[i*8:i*8+8]): img[i//40*8+8:i//40*8+16,(i%40)*4:(i%40)*4+4]=0
    for k in range(8):
        for q in range(4):
            p=logo[i*8+k]>>(6-2*q)&3
            if p: img[i//40*8+k+8,(i%40)*4+q]=(0,C1,C2,C3)[p][i//40] if p else 0
font=open('font.bin','rb').read()
def text(s,row,c):
    x0=20-len(s)//2
    for i,ch in enumerate(s):
        for k in range(8):
            for q in range(4):
                if font[(ord(ch)-32)*8+k]>>(6-2*q)&3: img[row*8+k,(x0+i)*4+q]=c
for i in range(1,40,2):                             # Laternen
    x=i*4+1;img[193:195,x:x+2]=7;img[195,x:x+2]=8
for a,b,c in((3,'ULTIMATE',3),(14,'DAS LICHT KEHRT ZURUECK',15)):
    for i,ch in enumerate(b):
        for k in range(8):
            for q in range(4):
                if font[(ord(ch)-32)*8+k]>>(6-2*q)&3: img[184+k,(a+i)*4+q]=c
img=img.astype(int)
# ---- Zellen: Hintergrund 0 + 3 Farben
D=((PAL[:,None]-PAL[None])**2*np.array([.3,.59,.11])).sum(2)
bmp=bytearray();att=[[0]*50 for _ in range(40)];out=np.zeros((200,160),int)
import itertools
for cy in range(25):
    for cx in range(40):
        c=img[cy*8:cy*8+8,cx*4:cx*4+4];u,n=np.unique(c,return_counts=True);cand=[x for x in u if x]
        if len(cand)>3:
            best=min(itertools.combinations(cand,3),key=lambda t:sum(k*min(D[a][b] for b in(0,)+t) for a,k in zip(u,n)))
        else: best=tuple(cand)+(0,)*(3-len(cand))
        if 20<=cy<=22: best=(0,7,1)
        pal=(0,)+tuple(best)
        for y in range(8):
            v=0
            for x in range(4):
                a=c[y][x];i=min(range(4),key=lambda k:D[a][pal[k]]);v=v<<2|i;out[cy*8+y,cx*4+x]=pal[i]
            bmp.append(v)
        att[cx][cy]=pal[1]<<4|pal[2];att[cx][25+cy]=pal[3]
spr=open('sprites.bin','rb').read()
open('loadpic.bin','wb').write(bytes(bmp)+b''.join(bytes(a) for a in att)+spr[:256])
# funkelnde Zellen: Sterne, deren Farbe im Farb-RAM liegt
tw=[]
for x,y in stars:
    cx,cy=x//4,y//8;c=set(out[cy*8:cy*8+8,cx*4:cx*4+4].flat)-{0}
    if len(c)==1 and (out[cy*8:cy*8+8,cx*4:cx*4+4]>0).sum()<=2 and (cx,cy) not in tw and cy<19: tw.append((cx,cy))
b=bytearray(open('loadpic.bin','rb').read())        # weitere Sterne in ganz schwarze Himmelszellen
frei=[(cx,cy) for cy in range(16) for cx in range(40) if not any(b[(cy*40+cx)*8:(cy*40+cx)*8+8])];rnd.shuffle(frei)
for cx,cy in frei[:12-len(tw)]:
    b[(cy*40+cx)*8+rnd.randrange(8)]=3<<2*rnd.randrange(4);tw.append((cx,cy))
open('loadpic.bin','wb').write(b)
tw=tw[:12]
for cx,cy in tw:                                    # Stern auf Paar 11 legen
    o=(cy*40+cx)*8;b=bytearray(open('loadpic.bin','rb').read())
    for k in range(8):
        v=b[o+k];b[o+k]=sum(3<<(2*q) for q in range(4) if v>>(2*q)&3)
    b[8000+cx*50+cy]=0;b[8000+cx*50+25+cy]=1;open('loadpic.bin','wb').write(b)
open('loadpic.inc','w').write('PICTW=%d\n.macro PICTAB\n'%len(tw)+'twl: .byte '+','.join(f'<({cy*40+cx})' for cx,cy in tw)+'\ntwh: .byte '+','.join(f'>({cy*40+cx})' for cx,cy in tw)+'\n.endmacro\n')
if len(sys.argv)>1:
    a=PAL[out].astype(np.uint8);im=Image.fromarray(a).resize((640,400),0);im.resize((1280,800),0).save(sys.argv[1])
    print(len(tw),'Sterne; Zellen verlustfrei:',(out==img).mean().round(4))
