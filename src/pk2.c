/* Packer: LZ mit adaptivem Bereichskodierer (Gegenstueck: unpk in main.s)
   Kopf: 2 Byte Laenge. Wahrscheinlichkeiten 16 Bit, gerechnet wird mit (Hochbyte|1).
   Seite A: Literalbaum (256). Seite B: 0-1 Treffer? (nach Literal/Treffer), 2 alter Abstand?, 16-31 Laenge, 32-47 Laenge bei altem Abstand,
   48-55 unterste 3 Abstandsbits, 64-91 kleine Abstaende, 128-255 Abstandsklasse (4 Baeume zu 32) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>
#include <stdint.h>
#define SA 4
static unsigned char d[70000];static int n;
static uint16_t P[512];static uint64_t low;static uint32_t rg;static unsigned char o[700000];static int on;static double cst;static int real;
static double C0[257];
static void rst(void){for(int i=0;i<512;i++)P[i]=0x8000;low=0;rg=0xffff;on=0;cst=0;}
static void car(void){int k=on-1;for(;;k--){int m=1;/* Ueberlauf in die schon geschriebenen Bits */if(o[k]){o[k]=0;continue;}o[k]=m;break;}}
static void bitp(int p8,int b){/* Bereich 16 Bit, bitweise normiert; o[] haelt einzelne Bits */
  if(!real)return;
  uint32_t bd=(rg>>8)*p8;if(b){low+=bd;rg-=bd;}else rg=bd;
  if(low>>16&1){car();low&=0xffff;}
  while(rg<0x8000){o[on++]=low>>15&1;low=low<<1&0xffff;rg<<=1;}
}
static void bit(int i,int b){int p8=(P[i]>>8)|1;cst+=C0[b?256-p8:p8];bitp(p8,b);if(b)P[i]-=P[i]>>SA;else P[i]+=(uint16_t)(~P[i])>>SA;}
static void dir(int b){cst+=1;bitp(0x80,b);}
static void tree(int base,int bits,int v){int m=1;for(int k=bits-1;k>=0;k--){int b=v>>k&1;bit(base+m,b);m=m*2+b;}}
static int slot(int v){if(v<4)return v;int nb=31-__builtin_clz(v);return nb*2+(v>>(nb-1)&1);}
static const int SB[10]={0,0,0,0,320,322,324,328,332,340};
static void elen(int base,int l){int v=l-2,s=slot(v);tree(base,4,s);if(s>3)for(int k=(s>>1)-2;k>=0;k--)dir(v>>k&1);}
static void edist(int l,int ds){int v=ds-1,s=slot(v),c=l-2>3?3:l-2;tree(256+128+c*32,5,s);if(s<4)return;int e=(s>>1)-1;
  if(s<10){tree(SB[s],e,v&((1<<e)-1));return;}
  for(int k=e-1;k>=3;k--)dir(v>>k&1);tree(256+48,3,v&7);}
static int cl[70000],cd[70000];/* gewaehlt: Laenge (1=Literal), Abstand */
static void emit(int rl){real=rl;rst();int pm=0,rep=0;for(int i=0;i<n;){if(cl[i]==1){bit(256+pm,0);tree(0,8,d[i]);pm=0;i++;}else{bit(256+pm,1);int r=cd[i]==rep;bit(258,r);
  if(r)elen(256+32,cl[i]);else{elen(256+16,cl[i]);edist(cl[i],cd[i]);}rep=cd[i];pm=1;i+=cl[i];}}
  if(rl)for(int k=0;k<16;k++){o[on++]=low>>15&1;low=low<<1&0xffff;}}
/* feste Kosten aus gezaehlten Haeufigkeiten */
static double F[512][2],K[512][2];static int cnt;
static void cbit(int i,int b){F[i][b]+=1;}
static double kt(int base,int bits,int v){double c=0;int m=1;for(int k=bits-1;k>=0;k--){int b=v>>k&1;c+=K[base+m][b];m=m*2+b;}return c;}
static void ct(int base,int bits,int v){int m=1;for(int k=bits-1;k>=0;k--){int b=v>>k&1;cbit(base+m,b);m=m*2+b;}}
static double klen(int base,int l){int v=l-2,s=slot(v);return kt(base,4,s)+(s>3?(s>>1)-1:0);}
static double kdist(int l,int ds){int v=ds-1,s=slot(v),c=l-2>3?3:l-2;double r=kt(384+c*32,5,s);if(s<4)return r;int e=(s>>1)-1;if(s<10)return r+kt(SB[s],e,v&((1<<e)-1));return r+e-3+kt(304,3,v&7);}
static void count(void){for(int i=0;i<512;i++)F[i][0]=F[i][1]=.4;int pm=0,rep=0;for(int i=0;i<n;){if(cl[i]==1){cbit(256+pm,0);ct(0,8,d[i]);pm=0;i++;}else{int l=cl[i],r=cd[i]==rep;cbit(256+pm,1);cbit(258,r);int v=l-2,s=slot(v);ct(r?288:272,4,s);
  if(!r){int w=cd[i]-1,t=slot(w),c=v>3?3:v;ct(384+c*32,5,t);if(t>=4){int e=(t>>1)-1;if(t<10)ct(SB[t],e,w&((1<<e)-1));else ct(304,3,w&7);}}rep=cd[i];pm=1;i+=l;}}
  for(int i=0;i<512;i++){double s=F[i][0]+F[i][1];K[i][0]=-log2(F[i][0]/s);K[i][1]=-log2(F[i][1]/s);}}
static float dp[70001][2];static int fl[70001][2],fd[70001][2],fp[70001][2],rp[70001][2];
static int *M[70000],MN[70000];
int main(int ac,char**av){for(int i=1;i<=256;i++)C0[i]=-log2(i/256.);n=fread(d,1,70000,stdin);
  /* Treffer: je Laenge der naechste Abstand */
  static int tmp[600];static int hd[65536],nx[70000];memset(hd,-1,sizeof hd);
  for(int i=0;i<n;i++){int best=1,c=0;if(i+1<n){int h=d[i]|d[i+1]<<8;for(int j=hd[h];j>=0;j=nx[j]){int l=2;while(l<255&&i+l<n&&d[j+l]==d[i+l])l++;if(l>best){tmp[c++]=l;tmp[c++]=i-j;best=l;if(l==255)break;}}nx[i]=hd[h];hd[h]=i;}
    M[i]=malloc(c*4+4);memcpy(M[i],tmp,c*4);MN[i]=c;}
  for(int i=0;i<512;i++)K[i][0]=K[i][1]=1;
  K[256][0]=.5;K[256][1]=1.5;
  double bestc=1e18;static int bl[70000],bd[70000];
  for(int it=0;it<14;it++){
    for(int i=0;i<=n;i++)dp[i][0]=dp[i][1]=1e18;dp[0][0]=0;rp[0][0]=0;
    for(int i=0;i<n;i++)for(int s=0;s<2;s++){double c=dp[i][s];if(c>1e17)continue;int rep=rp[i][s];
      double q=c+K[256+s][0]+kt(0,8,d[i]);if(q<dp[i+1][0]){dp[i+1][0]=q;fl[i+1][0]=1;fp[i+1][0]=s;rp[i+1][0]=rep;}
      double m=c+K[256+s][1];
      if(rep){int l=0;while(l<255&&i+l<n&&d[i+l-rep]==d[i+l])l++;for(int k=2;k<=l;k++){double q=m+K[258][1]+klen(288,k);if(q<dp[i+k][1]){dp[i+k][1]=q;fl[i+k][1]=k;fd[i+k][1]=rep;fp[i+k][1]=s;rp[i+k][1]=rep;}}}
      int k=2;for(int z=0;z<MN[i];z+=2){int L=M[i][z],D=M[i][z+1];for(;k<=L;k++){double q=m+K[258][0]+klen(272,k)+kdist(k,D);if(q<dp[i+k][1]){dp[i+k][1]=q;fl[i+k][1]=k;fd[i+k][1]=D;fp[i+k][1]=s;rp[i+k][1]=D;}}}
    }
    int s=dp[n][0]<=dp[n][1]?0:1;for(int i=n;i>0;){int l=fl[i][s],D=fd[i][s],p=fp[i][s];cl[i-l]=l;cd[i-l]=s?D:0;i-=l;s=p;}
    emit(0);if(cst<bestc){bestc=cst;memcpy(bl,cl,sizeof bl);memcpy(bd,cd,sizeof bd);}
    count();}
  memcpy(cl,bl,sizeof bl);memcpy(cd,bd,sizeof bd);emit(1);putchar(n&255);putchar(n>>8);while(on>1&&!o[on-1])on--;for(int i=0;i<on;i+=8){int v=0;for(int k=0;k<8;k++)v=v*2+(i+k<on?o[i+k]:0);putchar(v);}return 0;}
