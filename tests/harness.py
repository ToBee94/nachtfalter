import subprocess,re,tempfile,os,glob
"""Hilfen: Spiel im Emulator laufen lassen, Speicher und Bilder auslesen."""
R=os.path.dirname(os.path.dirname(os.path.abspath(__file__)));S=R+'/src'
L={}
for m in re.findall(r'al 00([0-9A-F]{4}) \.(\S+)',open(S+'/main.lbl').read()): L.setdefault(m[1],int(m[0],16))
def run(n,mem=(),poke=(),shots=(),inp='../tests/autopilot.txt',prg='../dist/Nachtfalter_Ultimate.prg',reu='reu.img:f28000',extra=()):
    d=tempfile.mkdtemp(prefix='nf');c=['../emu/u64',prg,str(n),'-reu',reu,'-o',d+'/q']
    if inp:c+=['-i',inp]
    for x in mem:c+=['-m',x]
    for x in poke:c+=['-poke',x]
    if shots:c+=['-s',','.join(map(str,shots))]
    r=subprocess.run(c+list(extra),cwd=S,capture_output=True,text=True);return r.stdout+r.stderr,d
def sheet(d,out,cols=4):
    from PIL import Image
    f=sorted(glob.glob(d+'/*.ppm'),key=lambda p:int(re.findall(r'(\d+)',os.path.basename(p))[-1]));I=[Image.open(p) for p in f];w,h=I[0].size
    o=Image.new('RGB',(w*cols,h*((len(I)+cols-1)//cols)))
    for i,x in enumerate(I):o.paste(x,(i%cols*w,i//cols*h))
    o.save(out)
def level(k,to=16000): return [f"210:{L['svF']+j:x}=83" for j in range(40)]+[f"210:{L['svNode']:x}={k:x}"]+[f"{t}:{L['inv']:x}=70" for t in range(600,to,60)]
def mkreu():
    d=open(S+'/../dist/nfdata.bin','rb').read()
    ver=int(re.search(r'LD_VER=\$([0-9A-F]+)',open(S+'/../loader/ldinfo.inc').read())[1],16);img=bytearray(0x1000000-0xF28000)
    for n in range((len(d)+0x7fff)//0x8000):
        c=d[n*0x8000:(n+1)*0x8000];a=0xF30000+n*0x8000;img[a-0xF28000:a-0xF28000+len(c)]=c
        x,y=0x4E,0x46
        for b in c:x=(x+b)&255;y=(y+x)&255
        img[16*n:16*n+16]=b'NFDT'+ver.to_bytes(2,'little')+len(c).to_bytes(2,'little')+(x|y<<8).to_bytes(2,'little')+a.to_bytes(3,'little')+bytes(3)
    open(S+'/reu.img','wb').write(img)
def mems(o):
    r={}
    for a,f,b in re.findall(r'mem ([0-9A-F]+) frame (\d+):\n((?:00[0-9A-F]{4}(?: [0-9A-F]{2})+\n)+)',o):
        r[int(a,16),int(f)]=[int(x,16) for l in b.splitlines() for x in l.split()[1:]]
    return r
