import subprocess,os,zlib,sys
H=os.path.dirname(os.path.abspath(__file__));CA=os.environ.get('CC65_BIN','')and os.environ['CC65_BIN'].rstrip('/')+'/'
MAXC=0x8000   # $4000-$BFFF, the loader runs at $C000
def run(c):
    r=subprocess.run(c,capture_output=True,text=True)
    if r.returncode: raise SystemExit(' '.join(c)+'\n'+(r.stdout+r.stderr)[:1500])
def cksum(d):
    a,c=0x4E,0x46
    for b in d: a=(a+b)&255; c=(c+a)&255
    return a|c<<8
def record(d,addr,ver): return b'NFDT'+ver.to_bytes(2,'little')+len(d).to_bytes(2,'little')+cksum(d).to_bytes(2,'little')+addr.to_bytes(3,'little')+b'\0\0\0'
CFG='MEMORY { HD: start=$07FF,size=2,file=%O; M: start=$0801,size=$C7FF,file=%O; }\nSEGMENTS { HDR: load=HD,type=ro; CODE: load=M,type=rw; }\n'
def ver(chunks): return zlib.crc32(b''.join(a.to_bytes(3,'little')+len(d).to_bytes(2,'little')+d for d,a in chunks))&0xffff
def info(chunks,v=None):
    assert 1<=len(chunks)<=4 and all(1<=len(d)<=MAXC for d,a in chunks)
    f=lambda g:','.join(str(g(*c)) for c in (chunks+[(b'',0)]*4)[:4])
    pg=[(len(d)+255)//256 for d,a in chunks];st=min(255,255*128//sum(pg))
    base=[sum(pg[:i])*st>>7 for i in range(4)]
    o=f'LD_N={len(chunks)}\nLD_VER=${ver(chunks) if v is None else v:04X}\nLD_STEP={st}\n.macro LDTABLES\n'
    for n,g in dict(tl0=lambda d,a:len(d)&255,tl1=lambda d,a:len(d)>>8,ts0=lambda d,a:cksum(d)&255,ts1=lambda d,a:cksum(d)>>8,ta0=lambda d,a:a&255,ta1=lambda d,a:a>>8&255,ta2=lambda d,a:a>>16).items(): o+=f'{n}: .byte {f(g)}\n'
    return o+'tp: .byte '+','.join(str(min(255,b)) for b in base)+'\n.endmacro\n'
def daten(name,part,out,ntotal,idx):
    """part = [(chunk number, data, address)], builds a self-starting PRG"""
    v=ver(daten.chunks);inc=f'NSEG={len(part)}\nNPRG={ntotal}\nIPRG={idx}\nPAYL={sum(len(d) for _,d,_ in part)}\n.macro SEGTAB\n'
    off=0
    for n,d,a in part:
        inc+=f' .word payload+{off},${a&0xffff:04X}\n .byte ${a>>16:02X}\n .word {len(d)}\n .word payload-NSEG*16+{16*part.index((n,d,a))},$8000+{16*n}\n .byte $F2\n .word 16\n';off+=len(d)
    open(out+'/seg.inc','w').write(inc+'.endmacro\n')
    open(out+'/pay.bin','wb').write(b''.join(record(d,a,v) for _,d,a in part)+b''.join(d for _,d,_ in part))
    open(out+'/prg.cfg','w').write(CFG)
    run([CA+'ca65','-I',out,'--bin-include-dir',out,H+'/data.s','-o',out+'/data.o']);run([CA+'ld65','-C',out+'/prg.cfg',out+'/data.o','-o',out+'/'+name])
    for f in('seg.inc','pay.bin','data.o','prg.cfg'): os.remove(out+'/'+f)
def split(blob):
    """contiguous blob from bank $F3:0000 on -> chunks"""
    return [(blob[i:i+MAXC],0xF30000+i) for i in range(0,len(blob),MAXC)]
def make(chunks,out,inc=H):
    """writes ldinfo.inc and lddrv.bin to inc, NFDATAn and NFDATEN*.PRG to out"""
    os.makedirs(out,exist_ok=True)
    for f in os.listdir(out):
        if f.startswith('NFDAT'): os.remove(out+'/'+f)
    open(inc+'/ldinfo.inc','w').write(info(chunks))
    open(out+'/raw.cfg','w').write('MEMORY { M: start=$0500,size=$100,file=%O,fill=yes; }\nSEGMENTS { CODE: load=M,type=ro; }\n')
    run([CA+'ca65',H+'/drive.s','-o',out+'/drive.o']);run([CA+'ld65','-C',out+'/raw.cfg',out+'/drive.o','-o',inc+'/lddrv.bin'])
    os.remove(out+'/raw.cfg');os.remove(out+'/drive.o')
    for i,(d,a) in enumerate(chunks): open(f'{out}/NFDATA{i+1}','wb').write(b'\0\x40'+d)
    daten.chunks=chunks;P=[(i,d,a) for i,(d,a) in enumerate(chunks)];g=[[]]
    for p in P:
        if sum(len(x[1]) for x in g[-1])+len(p[1])>49*1024: g.append([])
        g[-1].append(p)
    for i,p in enumerate(g): daten('NFDATEN.PRG' if len(g)==1 else f'NFDATEN{i+1}.PRG',p,out,len(g),i+1)
    return len(g)
