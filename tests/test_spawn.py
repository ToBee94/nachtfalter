# Gegner muessen von rechts einfliegen und dort gezeichnet werden, wo die Logik sie hat
from harness import *
import sys
mkreu();ok=True
for lv in map(int,sys.argv[1:] or ['0','6','12','21','26','31','36']):
    fr=range(560,2300,3);m=[]
    for f in fr: m+=[f"{L['oT']:x}:20@{f}",f"{L['oX']:x}:20@{f}",f"{L['evS']:x}:192@{f}"]
    o,d=run(2320,m,level(lv));M=mems(o);first=[];bad=n=0;prev=[0]*20
    for f in fr:
        T=M[L['oT'],f];X=M[L['oX'],f];E=M[L['evS'],f];k=0
        shown=[]
        while k<24 and k<14:
            shown.append((E[24*6+k]|(256 if E[24*3+k] else 0))//2); 
            if E[24+k]==255:break
            k+=1
        for i in range(10,20):
            if T[i]>=10 and prev[i]<10: first.append(X[i])
            if T[i] and 0<X[i]<172:
                n+=1
                if not any(abs(s-X[i])<=4 for s in shown): bad+=1
        prev=T
    print('Level',lv+1,'neue Gegner',len(first),'Start-X min',min(first or [0]),'| Bilder mit Gegner',n,'falsch/fehlend',bad);ok&=bad*200<=n and bool(first) and min(first)>=170
sys.exit(not ok)
