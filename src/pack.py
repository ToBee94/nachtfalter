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
