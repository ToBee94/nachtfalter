# Packer: 0=Ende, 1..127 Literale, 128..255 = Kopie (n&127)+3 mit 16-Bit-Abstand
def pack(d):
    import subprocess,os
    r=subprocess.run([os.path.join(os.path.dirname(os.path.abspath(__file__)),'pk')],input=bytes(d),capture_output=True).stdout
    assert unpack(r)==bytes(d);return r
def pack_old(d):
    out=bytearray();lit=bytearray();i=0;H={}
    def fl():
        nonlocal lit
        while lit: k=lit[:127];out.append(len(k));out.extend(k);lit=lit[127:]
    n=len(d)
    while i<n:
        best=0;bo=0
        for j in reversed(H.get(d[i:i+3],[])[-400:]):
            l=3
            while l<130 and i+l<n and d[j+l]==d[i+l]: l+=1
            if l>best: best=l;bo=i-j
            if best==130: break
        s=best if best>=4 else 0
        if s: fl();out.append(128+s-3);out+=bo.to_bytes(2,'little')
        else: lit.append(d[i]);s=1
        for k in range(i,i+s): H.setdefault(d[k:k+3],[]).append(k)
        i+=s
    fl();out.append(0);return bytes(out)
def unpack(p):
    o=bytearray();i=0
    while p[i]:
        c=p[i];i+=1
        if c<128:o+=p[i:i+c];i+=c
        else:
            f=p[i]|p[i+1]<<8;i+=2
            for _ in range((c&127)+3):o.append(o[-f])
    return bytes(o)
def unpack2(p):
    'Gegenstueck zu pk2.c, wie unpk in main.s'
    n=p[0]|p[1]<<8;src=p[2:]+bytes(8);pos=16;code=int.from_bytes(src[:2],'big');rg=0xffff;P=[0x8000]*512;o=bytearray();SB=[0]*4+[320,322,324,328,332,340]
    def raw(p8):
        nonlocal code,rg,pos
        b=(rg>>8)*p8
        if code<b: rg=b;r=0
        else: code-=b;rg-=b;r=1
        while rg<0x8000: rg<<=1;code=code<<1|(src[pos>>3]>>(7-(pos&7))&1 if pos>>3<len(src) else 0);pos+=1
        return r
    def bit(i):
        r=raw(P[i]>>8|1)
        if r: P[i]-=P[i]>>4
        else: P[i]+=(P[i]^0xffff)>>4
        return r
    def tree(b,k):
        m=1
        for _ in range(k): m=m*2+bit(b+m)
        return m-(1<<k)
    def slot(s):
        e=(s>>1)-1;return e,2|s&1
    pm=rep=0
    while len(o)<n:
        if not bit(256+pm): o.append(tree(0,8));pm=0;continue
        r=bit(258);s=tree(288 if r else 272,4);l=s
        if s>3:
            e,l=slot(s)
            for _ in range(e): l=l*2+raw(0x80)
        if not r:
            s=tree(384+min(l,3)*32,5);v=s
            if s>3:
                e,v=slot(s)
                if s<10: v=v<<e|tree(SB[s],e)
                else:
                    for _ in range(e-3): v=v*2+raw(0x80)
                    v=v<<3|tree(304,3)
            rep=v+1
        for _ in range(l+2): o.append(o[-rep])
        pm=1
    return bytes(o)
def pack2(d):
    import subprocess,os
    r=subprocess.run([os.path.join(os.path.dirname(os.path.abspath(__file__)),'pk2')],input=bytes(d),capture_output=True).stdout
    assert unpack2(r)==bytes(d),len(d);return r
