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
def stand(m,n,stars,hi): m.memory[F:F+88]=[0x80|stars[i%len(stars)] if i<n else 0 for i in range(88)];m.memory[H:H+3]=bcd(hi)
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
S=W['cdS']
hin=lambda z,c:z.memory.__setitem__(slice(S,S+24),(list(c)+[0]*24)[:24])
for t in range(120):
    n=t if t<89 else rnd.randrange(89);st=[rnd.randrange(4) for _ in range(40)];hi=rnd.choice([0,5000,999999,rnd.randrange(10**6)])
    # heutiger Code: 9 Zeichen
    m=neu();stand(m,n,st,hi);call(m,W['c3_enc']);c=m.memory[S:S+9];assert m.memory[S+9:S+24]==[0]*15;seen.add(tuple(c))
    z=neu();stand(z,0,st,0);hin(z,c);assert call(z,W['c3_dec'])==1,(n,hi)
    assert z.memory[F:F+88]==[0x81]*n+[0]*(88-n) and z.memory[H:H+3]==bcd(hi),(n,hi)
    z=neu();stand(z,50,[3],999999);hin(z,c);assert call(z,W['c3_dec'])==1 and z.memory[F:F+50]==[0x83]*50 and z.memory[H:H+3]==bcd(999999)      # Besseres bleibt
    z=neu();stand(z,3,[1],777);q=list(c);q[rnd.randrange(9)]^=1<<rnd.randrange(5);hin(z,q);vor=z.memory[F:F+91];assert call(z,W['c3_dec'])==0 and z.memory[F:F+91]==vor
    # Code aus 1.5 (8-24 Zeichen, mit Sternen); dessen Endkampf (Nr. 40) zaehlt nicht mehr
    k=n%42;m=neu();stand(m,k,st+[0],hi);call(m,W['cd_enc']);l=m.memory[W['cdL']];c=m.memory[S:S+24]
    z=neu();stand(z,0,st,0);hin(z,c);assert call(z,W['cdhead'])==0 and z.memory[W['cdL']]==l
    assert call(z,W['cd_dec2'])==1 and z.memory[F:F+40]==m.memory[F:F+40] and z.memory[F+40:F+88]==[0]*48 and z.memory[H:H+3]==bcd(hi),(k,hi)
    # Code bis 1.4 (12 Zeichen)
    fl=[0x80|rnd.randrange(4) if q<min(k,20) else 0 for q in range(20)];z=neu();stand(z,0,st,0);hin(z,alt_enc(fl,k>20))
    assert call(z,W['cd_dec'])==1 and z.memory[F:F+20]==fl and z.memory[F+20]==0,k
# alte Spielstaende: 1.4 (21 Level, 32 Byte) und 1.5 (41 Level, 52 Byte)
B=L['svb']
for nr,anz,fertig in((0x11,21,12),(0x11,21,21),(0x12,41,33),(0x12,41,41)):
    m=neu();fl=[0x80|(i%4) if i<fertig else 0 for i in range(anz)];kn=min(fertig,anz-1)
    b=[m.memory[B+k] for k in range(3)]+[nr]+fl+bcd(123456)+[1,kn]
    m.memory[B:B+len(b)]=b;call(m,L['sv_sumx'],len(b)-1);b+=[m.a,m.y];assert len(b)==(32 if anz==21 else 52)
    m.memory[B:B+99]=b+[0]*(99-len(b));m.memory[W['dkbuf']:W['dkbuf']+99]=b+[0]*(99-len(b))
    call(m,W['altneu']);assert m.memory[F:F+88]==fl[:anz-1]+[0]*(89-anz) and m.memory[H:H+3]==bcd(123456) and m.memory[L['svNode']]==min(kn,anz-1) and call(m,L['sv_chk'])==1,(anz,fertig,m.memory[F:F+88],m.memory[L['svNode']])
print('Codes und Spielstaende in Ordnung,',len(seen),'verschiedene Codes')
