# verifies the promises of API.md on the exported binaries
import os
for n in('stage1','stage2','stage3','stage4','title'):
    d=open(n+'.bin','rb').read(); assert len(d)==16384 and d[0x1000:0x1008]==bytes(8)
    for r in range(16):
        for c in range(128):
            o=r*128+c; a=d[o]|d[2048+o]<<8; assert 0x9000<=a<0xb600 and a%8==0; b=d[a-0x8000:a-0x8000+8]
            if r in(0,5): assert b[0]==0,(n,r,c)
            if r==11: assert b[0]==0xaa
            if r in(4,10): assert b[6]==b[7]==0x55,(n,r,c)
            if r>10: assert all(v>>s&3 for v in b for s in(0,2,4,6))
import re
v={k:[int(x) for x in l.split(',')] for k,l in re.findall(r'(\w+):\t\.byte (.*)',open('map.inc').read())}; m=open('map.bin','rb').read(); assert len(m)==10000
for i in range(20):
    x=(v['map_cx'][i]+1)*8; y=(v['map_cy'][i]+1)*8; assert v['map_x'][i]==(x+12)//2 and v['map_y'][i]==y+40
    for a in(0,1):
        for b in(0,1): o=(v['map_cy'][i]+b)*40+v['map_cx'][i]+a; assert m[9000+o]==1 and any((q>>s&3)==3 for q in m[o*8:o*8+8] for s in(0,2,4,6))
assert not any(m[:640]) and not any(m[23*320:8000])
for f,s in(('sprites.bin',7168),('logo.bin',2240),('font.bin',512),('fontw.bin',1024)): assert os.path.getsize(f)==s
print('all checks ok')
