#!/usr/bin/env python3
"""D64 writer: files on whole tracks from 17 down, then 19 up; interleave and track skew tuned for loader.s"""
import sys,argparse
spt=lambda t:21 if t<18 else 19 if t<25 else 18 if t<31 else 17
off=lambda t,s:256*(sum(spt(i) for i in range(1,t))+s)
def order(il,skew,nmain=0,ilm=10):
    """main program (loaded by the KERNAL) with interleave ilm, the rest with il"""
    s=k=0
    for t in list(range(17,0,-1))+list(range(19,36)):
        n=spt(t);seen=set();s%=n
        for i in range(n):
            while s in seen: s=(s+1)%n
            seen.add(s);yield t,s;last=s;k+=1;s=(s+(ilm if k<nmain else il))%n
        s=last+skew
def make(out,main,data,title='NACHTFALTER',il=6,skew=15,reserve=16):
    D=bytearray(174848);used={(18,0),(18,1)};seq=list(order(il,skew,-(-__import__('os').path.getsize(main)//254)));k=0;d=off(18,1);D[d+1]=255
    pad=lambda s,n:s.encode()[:n].ljust(n,b'\xa0')
    files=[('NACHTFALTER',main)]+[(f'NFDATA{i+1}',p) for i,p in enumerate(data)]
    assert len(files)<=8
    for i,(name,p) in enumerate(files):
        p=open(p,'rb').read();ch=[p[j:j+254] for j in range(0,len(p),254)];S=seq[k:k+len(ch)];k+=len(ch)
        if k>len(seq)-reserve: raise SystemExit('disk full')
        for j,c in enumerate(ch):
            o=off(*S[j]);D[o:o+2]=bytes(S[j+1]) if j+1<len(ch) else bytes([0,len(c)+1]);D[o+2:o+2+len(c)]=c;used.add(S[j])
        e=d+32*i;D[e+2]=0x82;D[e+3:e+5]=bytes(S[0]);D[e+5:e+21]=pad(name,16);D[e+30]=len(ch)&255;D[e+31]=len(ch)>>8
    b=off(18,0);D[b:b+4]=bytes([18,1,0x41,0])
    for t in range(1,36):
        f=[s for s in range(spt(t)) if (t,s) not in used];D[b+4*t]=len(f);D[b+4*t+1:b+4*t+4]=sum(1<<s for s in f).to_bytes(3,'little')
    D[b+144:b+171]=pad(title,16)+b'\xa0\xa026\xa02A'+b'\xa0'*4
    open(out,'wb').write(D);return 664-k
if __name__=='__main__':
    a=argparse.ArgumentParser();a.add_argument('out');a.add_argument('main');a.add_argument('data',nargs='+')
    a.add_argument('-t',default='NACHTFALTER');a.add_argument('-i',type=int,default=6);a.add_argument('-s',type=int,default=15);x=a.parse_args()
    print('free blocks',make(x.out,x.main,x.data,x.t,x.i,x.s))
