# Jedes Level einmal: alle Wellen, danach vorgespulte Uhr. Kein Absturz, kein Stillstand, Bildrate, am Ende Sieg oder Boss
from harness import *
import sys
ok=True
if len(sys.argv)<3: mkreu()
a,b=map(int,sys.argv[1:3]) if len(sys.argv)>2 else (0,87)
for lv in range(a,b):
    N=6400;fr=range(780,N,20)
    o,d=run(N,[f"{L[x]:x}:2@{f}" for f in fr for x in('frm','state','bOn','ttl','tX')],level(lv,N)+[f"{t}:{L['secs']:x}=fa" for t in range(3900,N,50)]);M=mems(o);v=lambda x:[M[L[x],f] for f in fr]
    F=[x[0]|x[1]<<8 for x in v('frm')];E=next((i for i,x in enumerate(v('state')) if x[0]==2 or v('ttl')[i][0]==3),None) if any(x[0]==2 for x in v('state')) or any(x[0]==3 for x in v('ttl')) else None
    n=E or len(F)-1;r=[(y-x)&0xffff for x,y in zip(F[:n],F[1:n])];boss=any(x[0] for x in v('bOn'))
    gut='STOP' not in o and (E is not None or boss) and sum(x==0 for x in r)<8;ok&=gut
    print('Level',lv+1,'Bilder/s %.1f'%(sum(r)/max(1,len(r))*2.5),'Sieg' if E is not None else 'Boss' if boss else 'KEIN ENDE','Tore' if any(x[0]|x[1] for x in v('tX')) else '','' if gut else 'FEHLER '+o[-200:],flush=True)
sys.exit(not ok)
