# Codes und Spielstaende: hin und zurueck, alte 12-Zeichen-Codes, Umwandlung alter Spielstaende
import random,re,os,sys
from py65.devices.mpu6502 import MPU
from harness import R,L
W={m[1]:int(m[0],16) for m in re.findall(r'al 00([0-9A-F]{4}) \.(\w+)\n',open(R+'/world/world.lbl').read())}
P=open(R+'/dist/Nachtfalter_Ultimate.prg','rb').read()[2:];O=open(R+'/world/ov_map.bin','rb').read()
def neu():
    m=MPU();m.memory[0x801:0x4000]=list(P[:0x37ff]);m.memory[0x8000:0x8000+len(O)]=list(O);return m
def call(m,a,x=0,**r):
    for k,v in r.items():setattr(m,k,v)
    m.x=x;m.sp=0xf0;m.memory[0x1f1]=0xff;m.memory[0x1f2]=0x02;m.pc=a;n=0
    while m.pc!=0x300: m.step();n+=1;assert n<3000000,hex(m.pc)
    return m.p&1
F,H=L['svF'],L['svHi'];rnd=random.Random(5);seen=set()
bcd=lambda v:[int(f'{v//10**(2*k)%100:02d}',16) for k in range(3)]
def stand(m,n,stars,hi): m.memory[F:F+41]=[0x80|s if i<n else 0 for i,s in enumerate(stars)];m.memory[H:H+3]=bcd(hi)
def alt_enc(fl,fin):                                 # Code der Versionen bis 1.4 nachgebaut
    n=0
    for y in range(19,-1,-1): n=n*5+((fl[y]&3)+1 if fl[y]&0x80 else 0)
    b=bytearray(n.to_bytes(6,'little'));b[5]|=0x80 if fin else 0
    def lf(k):
        for _ in range(8): c=k&1;k>>=1;k^=0xa001 if c else 0
        return k
    k=0x4e4e
    for x in b: k=lf(k^x)
    c0,c1=k&255,k>>8&15;k=lf((c0^0xa7)|(c1|0x50)<<8);o=bytearray()
    for x in b: k=lf(k);o.append(x^(k&255))
    v=int.from_bytes(o+bytes([c0,c1]),'little');return [v>>5*i&31 for i in range(12)]
for t in range(60):
    n=t if t<42 else rnd.randrange(42);st=[rnd.randrange(4) for _ in range(40)]+[0];hi=rnd.choice([0,5000,999999,rnd.randrange(10**6)])
    m=neu();stand(m,n,st,hi);call(m,W['cd_enc']);l=m.memory[W['cdL']];s=m.memory[W['cdS']:W['cdS']+24]
    assert l==(44+2*min(n,40))//5 and 8<=l<=24,(n,l);seen.add(tuple(s[:l]))
    z=neu();stand(z,0,st,0);z.memory[W['cdS']:W['cdS']+24]=s
    assert call(z,W['cdhead'])==0 and z.memory[W['cdL']]==l
    assert call(z,W['cd_dec2'])==1,(n,hi);assert z.memory[F:F+41]==m.memory[F:F+41] and z.memory[H:H+3]==bcd(hi),(n,hi,z.memory[H:H+3])
    # falscher Code: ein Zeichen anders -> nichts darf sich aendern
    z=neu();stand(z,3,[1]*41,777);q=list(s);i=rnd.randrange(l);q[i]^=1<<rnd.randrange(5);z.memory[W['cdS']:W['cdS']+24]=q;vor=z.memory[F:F+44]
    if call(z,W['cdhead'])==0: ok=call(z,W['cd_dec2']);assert ok==0 or z.memory[W['cdL']]*5-(40+2*min(n,40))>0;assert ok or z.memory[F:F+44]==vor
    # alter Code
    fl=[0x80|rnd.randrange(4) if k<min(n,20) else 0 for k in range(20)];z=neu();stand(z,0,st,0);z.memory[W['cdS']:W['cdS']+12]=alt_enc(fl,n>20)
    assert call(z,W['cd_dec'])==1 and z.memory[F:F+20]==fl and z.memory[F+20]==0,n
# alter Spielstand
def summe(b):
    a,c=0x5a,0xc3
    for x in reversed(b):
        s=x+a;cy=s>>8;s&=255;a=(s<<1|cy)&255;cy=s>>7;c^=0;v=a^c;v2=v+0x1d+cy;c=v2&255
    return a,c
m=neu();fl=[0x80|(i%4) for i in range(12)]+[0]*9;b=[0x2e,0x26,0x35,0x11]+fl+bcd(123456)+[1,12];b=[m.memory[L['svb']+k] for k in range(3)]+[m.memory[L['svb']+3]-1]+b[4:]
assert len(b)==30;m.memory[L['svb']:L['svb']+30]=b;call(m,L['sv_sumx'],29);b+=[m.a,m.y]
m.memory[L['svb']:L['svb']+52]=b+[0]*20;m.memory[W['dkbuf']:W['dkbuf']+32]=b
call(m,W['altneu']);assert m.memory[F:F+41]==fl+[0]*20 and m.memory[H:H+3]==bcd(123456) and call(m,L['sv_chk'])==1
print('Codes und Spielstaende in Ordnung,',len(seen),'verschiedene Codes')
