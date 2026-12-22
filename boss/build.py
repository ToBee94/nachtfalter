import subprocess,re,sys,os
os.chdir(os.path.dirname(os.path.abspath(__file__)));CA=os.environ.get('CC65_BIN','')and os.environ['CC65_BIN'].rstrip('/')+'/'
inv=dict(beq='bne',bne='beq',bcc='bcs',bcs='bcc',bmi='bpl',bpl='bmi',bvc='bvs',bvs='bvc')
def run(c):
    r=subprocess.run(c,shell=True,capture_output=True,text=True);return r.returncode,r.stdout+r.stderr
def asm(src):
    for _ in range(12):
        rc,o=run(f'{CA}ca65 -g {src}.s -o {src}.o')
        e={}
        for f,n in re.findall(r'(\S+?)(?:\(\d+\))?[:(](\d+)\)?: Error: Range error',o): e.setdefault(f,set()).add(int(n))
        if not e:
            if rc: print(o[:2500]);sys.exit(1)
            return
        for f,ns in e.items():
            L=open(f).read().split('\n')
            for n in sorted(ns,reverse=True):
                m=re.match(r'(.*?)\b(b\w\w) (\S+)(.*)',L[n-1]); assert m and ':' not in m[3],(f,n,L[n-1])
                L[n-1:n]=[f'{m[1]}{inv[m[2]]} *+5',f' jmp {m[3]}']
            open(f,'w').write('\n'.join(L))
def link(cfg,o,out):
    rc,x=run(f'{CA}ld65 -C {cfg} {o}.o -o {out} -Ln {o}.lbl -m {o}.map')
    if rc: print(x);sys.exit(1)
run('python3 gen.py');run('python3 mkh.py')
asm('harness');link('h.cfg','harness','h.prg')
own=len(sys.argv)<2
NEED='vb ln px py t0 t1 oT oX oY L21 L16 ylo yhi sinT random sfx spray efire dir16'.split()
lab={m[1]:m[0] for m in re.findall(r'al 00([0-9A-F]{4}) \.(\w+)',open('harness.lbl').read())}
real='../src/mainlab.inc'
if own: open('mainlab.inc','w').write('\n'.join(f'{k}=${v}' for k,v in lab.items() if k in NEED)+'\n')
else: open('mainlab.inc','w').write('\n'.join(l for l in open(real).read().split('\n') if l.split('=')[0] in NEED)+'\n')
asm('boss');link('boss.cfg','boss','boss.bin' if own else '../boss/ov_boss.bin')
for l in open('boss.map'):
    if re.match(r'(CODE|DATA|INIT|BUFS|INITTAB) ',l): print(l.strip())
if own:
    p=open('h.prg','rb').read().ljust(2+0x8000-0x801,b'\0')+open('boss.bin','rb').read()
    open('test.prg','wb').write(p)
sys.path.insert(0,'../src')
from pack import pack
print('packed',len(pack(open('boss.bin' if own else 'ov_boss.bin','rb').read())))
