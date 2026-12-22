import zlib,lzma,sys
L=lambda b:len(lzma.compress(b,lzma.FORMAT_RAW,filters=[dict(id=lzma.FILTER_LZMA2,preset=9|lzma.PRESET_EXTREME,lc=0,lp=0,pb=0)]))
Z=lambda b:len(zlib.compress(b,9))
tz=tl=tf=0
def filt(d):
    lo,hi=d[:2048],d[2048:4096]; m=[(a|b<<8)-0x9000>>3 for a,b in zip(lo,hi)]; dl=[(m[i]-(m[i-1] if i else 0))&0xffff for i in range(2048)]
    return bytes(v&255 for v in dl)+bytes(v>>8 for v in dl)+d[4096:]
for n in('stage1','stage2','stage3','stage4','title'):
    d=open(n+'.bin','rb').read(); parts=[d[:4096],d[4096:0x3600],d[0x3600:0x3ec0]]
    print(n,'zlib',Z(d),'lzma',L(d),'filtered',Z(filt(d)),L(filt(d)),'maps/cells/sky',[Z(p) for p in parts]); tz+=Z(d);tl+=L(d);tf+=Z(filt(d))
print('total',tz,tl,'filtered zlib',tf)
sys.path.insert(0,'../src'); sys.dont_write_bytecode=True
from pack import pack
t=0
for n in('stage1','stage2','stage3','stage4','title'):
    d=open(n+'.bin','rb').read(); s=[len(pack(p)) for p in(d,d[:2048],d[2048:4096],d[4096:0x3600],d[0x3600:0x3ec0])]; t+=s[0]; print(n,'pack.py',s)
print('total pack.py',t)
