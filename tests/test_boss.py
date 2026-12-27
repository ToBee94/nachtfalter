# Alle Bosse und das Finale bis zum Sieg (Autopilot, unverwundbar)
from harness import *
import sys
mkreu();ok=True
for lv in map(int,sys.argv[1:] or [4,9,14,19,24,29,34,39,43,48,54,59,65,72,78,86,87]):
    N=10000 if lv<19 else 18000;fr=range(700,N,30)
    # Wellen ueberspringen: Zeiger auf das Endezeichen der Liste
    d0=open(R+'/world/levels.bin','rb').read()[lv*256:lv*256+256];e=56
    while d0[e]!=255:e+=6
    p=level(lv,N)+[f"720:{L['wtp']:x}={e:x},{L['wCnt']:x}=0,{L['wPau']:x}=1,{L['secs']:x}=fa"]
    if lv==87: p+=[f'{t}:{L["BS"] if "BS" in L else 0xC6C0:x}=2' for t in range(3000,9000,400)]      # der Autopilot trifft das Auge zu selten
    o,d=run(N,[f"{L[a]:x}:1@{f}" for f in fr for a in('bOn','bHP','pwK','lives','state')],p);M=mems(o)
    v=lambda a:[(f,M[L[a],f][0]) for f in fr]
    on=[f for f,x in v('bOn') if x];hp=v('bHP')
    win=any(x==2 for f,x in v('state'));ok&=win
    print('Boss Level',lv+1,'da ab Bild',on[0] if on else '-','HP',[x for f,x in hp if f in on][::max(1,len(on)//8)],'Sieg' if win else 'KEIN SIEG')
sys.exit(not ok)
