# Start von Diskette (KERNAL-Weg): Startprogramm -> alle Teile -> Hauptprogramm laeuft
import os
os.environ['C64_DISK']=os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))),'dist/loader')
from harness import *
open(S+'/leer.bin','wb').write(b'\0')
p=open(S+'/../dist/Nachtfalter_Ultimate.prg','rb').read()[2:];a=L['objs'];ok=True
for prg in('boot.prg','../dist/Nachtfalter_Ultimate.prg'):
    o,d=run(1650,[f'{a:x}:256@1600',f"{L['tick']:x}:1@1550",f"{L['tick']:x}:1@1600"],inp=None,prg=prg,reu='leer.bin:0');M=mems(o)
    gut=bytes(M[a,1600])==p[a-0x801:][:256] and M[L['tick'],1550]!=M[L['tick'],1600];ok&=gut
    print(prg,'startet' if gut else 'STARTET NICHT')
raise SystemExit(not ok)
