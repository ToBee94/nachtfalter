# NFDATEN1/2 laufen lassen und nachsehen, ob das REU danach genau die Spieldaten enthaelt
import re,sys
from py65.devices.mpu6502 import MPU
from py65.memory import ObservableMemory
from harness import R
reu=bytearray(1<<24);soll=open(R+'/dist/nfdata.bin','rb').read()
for n in(1,2):
    p=open(R+f'/dist/NFDATEN{n}.prg','rb').read();mem=ObservableMemory();S=mem._subject;S[0x801:0x801+len(p)-2]=list(p[2:]);S[1]=0x37
    def dma(a,v):
        r=[S[0xdf02+i] for i in range(9)];c=r[0]|r[1]<<8;q=r[2]|r[3]<<8|r[4]<<16;k=r[5]|r[6]<<8 or 65536
        for i in range(k):
            x,y=(c if r[8]&128 else c+i)&0xffff,(q if r[8]&64 else q+i)&0xffffff
            if v&3==0: reu[y]=S[x]
            elif v&3==1: S[x]=reu[y]
            elif v&3==2: S[x],reu[y]=reu[y],S[x]
        S[0xdf00]=0x40;return v
    def ff00(a,v):
        if S[0xdf01]&0x90==0x80: dma(a,S[0xdf01]|0x10)
        return v
    mem.subscribe_to_write([0xdf01],lambda a,v:dma(a,v) if v&0x90==0x90 else v);mem.subscribe_to_write([0xff00],ff00)
    for a in(0xffd2,0xff84,0xffe4,0xffcf,0xe544):S[a]=0x60
    m=MPU(memory=mem);m.pc=int(re.search(rb'\x9e *(\d+)',p[2:60])[1]);m.sp=0xf0;k=0;alt=0
    while k<60000000:
        a=m.pc;m.step();k+=1
        if m.pc==a or (k>5000000 and m.pc in(0xa474,0xe386)):break
        if S[m.pc]==0 and m.pc>0xa000:break
    print(f'NFDATEN{n}: {len(p)} Byte, Schritte {k}, Ende bei ${m.pc:04X}')
ok=reu[0xF30000:0xF30000+len(soll)]==soll
print('Daten im REU','vollstaendig' if ok else 'FALSCH',len(soll),'Byte; Kennungen',[bytes(reu[0xF28000+16*i:][:4]) for i in range(3)]);sys.exit(not ok)
