// 6502 + 2 SID test renderer: sidr test.bin test.lbl out.wav song frames [events: frame:cmd:a:x]... ; cmds s=sfx l=layer w=low r=rewind(count)
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>
#include <stdint.h>
typedef uint8_t u8; typedef uint16_t u16;
u8 M[65536],A,X,Y,SP,P; u16 PC; long cyc,wr;
#define FC 1
#define FZ 2
#define FI 4
#define FD 8
#define FB 16
#define FV 64
#define FN 128
static u8 rd(u16 a){return M[a];}
static void wrb(u16 a,u8 v){M[a]=v;wr++;}
static void nz(u8 v){P=(P&~(FZ|FN))|(v?0:FZ)|(v&FN);}
static void cmp(u8 r,u8 v){int t=r-v;P=(P&~FC)|(t>=0?FC:0);nz(t);}
static void adc(u8 v){int t=A+v+(P&1);P=(P&~(FC|FV))|(t>255)|((~(A^v)&(A^t)&128)?FV:0);A=t;nz(A);}
static u8 sh(int op,u8 v){int c;switch(op){case 0:c=v>>7;v<<=1;break;case 1:c=v>>7;v=v<<1|(P&1);break;case 2:c=v&1;v>>=1;break;default:c=v&1;v=v>>1|(P&1)<<7;}P=(P&~FC)|c;nz(v);return v;}
static u16 w(u16 a){return M[a]|M[(u16)(a+1)]<<8;}
static u16 zw(u8 a){return M[a]|M[(u8)(a+1)]<<8;}
static void call(u16 a){
 SP=0xff;M[0x1ff]=0xff;M[0x1fe]=0xfe;SP=0xfd;PC=a;long lim=cyc+2000000;
 while(PC!=0xffff){u8 o=M[PC++];cyc+=3;if(cyc>lim){printf("RUNAWAY pc %04x\n",PC);exit(1);}
  if((o&0x1f)==0x10){static const u8 f[]={FN,FV,FC,FZ};int s=!!(P&f[o>>6]);int8_t d=M[PC++];if(s==((o>>5)&1))PC+=d;continue;}
  switch(o){
  case 0x20:{u16 t=w(PC);PC++;M[0x100+SP--]=PC>>8;M[0x100+SP--]=PC;PC=t;cyc+=3;continue;}
  case 0x60:PC=M[0x100+(u8)(SP+1)]|M[0x100+(u8)(SP+2)]<<8;SP+=2;PC++;cyc+=3;continue;
  case 0x4c:PC=w(PC);continue; case 0x6c:PC=w(w(PC));continue;
  case 0x08:M[0x100+SP--]=P|0x30;continue; case 0x28:P=M[0x100+ ++SP];continue;
  case 0x48:M[0x100+SP--]=A;continue; case 0x68:A=M[0x100+ ++SP];nz(A);continue;
  case 0x18:P&=~FC;continue;case 0x38:P|=FC;continue;case 0x58:P&=~FI;continue;case 0x78:P|=FI;continue;case 0xb8:P&=~FV;continue;case 0xd8:P&=~FD;continue;
  case 0x88:Y--;nz(Y);continue;case 0xa8:Y=A;nz(Y);continue;case 0xc8:Y++;nz(Y);continue;case 0xe8:X++;nz(X);continue;case 0xca:X--;nz(X);continue;
  case 0x8a:A=X;nz(A);continue;case 0x98:A=Y;nz(A);continue;case 0xaa:X=A;nz(X);continue;case 0xea:continue;case 0xba:X=SP;continue;case 0x9a:SP=X;continue;
  }
  int cc=o&3,m=(o>>2)&7,op=o>>5;u16 a=0;int acc=0;
  if(cc==1){switch(m){case 0:a=zw(M[PC++]+X);break;case 1:a=M[PC++];break;case 2:a=PC++;break;case 3:a=w(PC);PC+=2;break;case 4:a=zw(M[PC++])+Y;break;case 5:a=(u8)(M[PC++]+X);break;case 6:a=w(PC)+Y;PC+=2;break;case 7:a=w(PC)+X;PC+=2;}
   cyc++;switch(op){case 0:A|=rd(a);nz(A);break;case 1:A&=rd(a);nz(A);break;case 2:A^=rd(a);nz(A);break;case 3:adc(rd(a));break;case 4:wrb(a,A);break;case 5:A=rd(a);nz(A);break;case 6:cmp(A,rd(a));break;case 7:adc(~rd(a));}continue;}
  int ix=(cc==2&&(op==4||op==5))?Y:X;
  switch(m){case 0:a=PC++;break;case 1:a=M[PC++];break;case 2:acc=1;break;case 3:a=w(PC);PC+=2;break;case 5:a=(u8)(M[PC++]+ix);break;case 7:a=w(PC)+ix;PC+=2;break;default:printf("bad op %02x at %04x\n",o,PC-1);exit(1);}
  if(cc==2){if(op<4){if(acc)A=sh(op,A);else wrb(a,sh(op,rd(a)));}else if(op==4)wrb(a,X);else if(op==5){X=rd(a);nz(X);}else{u8 v=rd(a)+(op==6?-1:1);wrb(a,v);nz(v);}continue;}
  if(cc==0){switch(op){case 1:{u8 v=rd(a);P=(P&~(FZ|FN|FV))|((A&v)?0:FZ)|(v&0xc0);break;}case 4:wrb(a,Y);break;case 5:Y=rd(a);nz(Y);break;case 6:cmp(Y,rd(a));break;case 7:cmp(X,rd(a));break;default:printf("bad %02x\n",o);exit(1);}continue;}
  printf("bad op %02x at %04x\n",o,PC-1);exit(1);
 }}
// ---- SID
typedef struct{uint32_t acc,lfsr;int env,st,exp,ep;unsigned rc;u8 g;int msb,pm;}V;
typedef struct{V v[3];double bp,lp;}S;S sd[2];
static const int RP[16]={9,32,63,95,149,220,267,313,392,977,1954,3126,3907,11720,19532,31251};
static double sid(S*s,u8*r,double*vo){double fi=0,di=0;int pm[3];
 for(int i=0;i<3;i++){V*v=&s->v[i];u8*q=r+i*7;u8 c=q[4];uint32_t o=v->acc;pm[i]=0;
  if(c&8)v->acc=0;else v->acc=(v->acc+(q[0]|q[1]<<8))&0xffffff;
  pm[i]=(!(o&0x800000))&&(v->acc&0x800000);
  if(!(o&0x80000)&&(v->acc&0x80000))v->lfsr=((v->lfsr<<1)|(((v->lfsr>>22)^(v->lfsr>>17))&1))&0x7fffff;
  u8 g=c&1;if(g&&!v->g){v->st=0;}else if(!g&&v->g)v->st=2;v->g=g;
  int rate=v->st==0?q[5]>>4:v->st==1?q[5]&15:q[6]&15;
  v->rc=(v->rc+1)&0x7fff;
  if(v->rc==RP[rate]){v->rc=0;int per=v->env>93?1:v->env>54?2:v->env>26?4:v->env>14?8:v->env>6?16:30;
   if(v->st==0){if(v->env<255)v->env++;if(v->env==255)v->st=1;v->exp=0;}
   else if(++v->exp>=per){v->exp=0;if(v->st==1){if(v->env!=(q[6]>>4)*17&&v->env>0)v->env--;}else if(v->env>0)v->env--;}}
 }
 for(int i=0;i<3;i++)if((r[i*7+4]&2)&&pm[(i+2)%3])s->v[i].acc=0;
 for(int i=0;i<3;i++){V*v=&s->v[i];u8*q=r+i*7;u8 c=q[4];int a=v->acc>>12,out=4095;
  if(c&16){int m=(v->acc>>23)^((c&4)?(s->v[(i+2)%3].acc>>23):0);int t=((m&1)?~v->acc:v->acc)>>11&0xfff;out&=t;}
  if(c&32)out&=a; if(c&64)out&=(a>=((q[2]|q[3]<<8)&4095))?4095:0;
  if(c&128){uint32_t l=v->lfsr;out&=((l>>22&1)<<11)|((l>>20&1)<<10)|((l>>16&1)<<9)|((l>>13&1)<<8)|((l>>11&1)<<7)|((l>>7&1)<<6)|((l>>4&1)<<5)|((l>>2&1)<<4);}
  if(!(c&0xf0))out=2048;
  double x=(out-2048)/2048.0*v->env/255;vo[i]=x;if(r[23]>>i&1)fi+=x;else di+=x;}
 double fc=(r[21]&7|r[22]<<3)*5.9+30,w0=2*M_PI*fc/985248,q=1.0/(0.707+(r[23]>>4)/15.0);
 double hp=fi-s->bp*q-s->lp;s->bp+=w0*hp;s->lp+=w0*s->bp;
 double y=di;if(r[24]&16)y+=s->lp;if(r[24]&32)y+=s->bp;if(r[24]&64)y+=hp;return y*(r[24]&15)/15;}
int L(char*f,char*n){FILE*h=fopen(f,"r");char b[200],s[99];int a;while(fgets(b,200,h))if(sscanf(b,"al %x .%s",&a,s)==2&&!strcmp(s,n)){fclose(h);return a;}printf("no %s\n",n);exit(1);}
int main(int c,char**v){FILE*f=fopen(v[1],"rb");fread(M+0x1000,1,0x7000,f);fclose(f);
 int st=L(v[2],"au_state"),en=L(v[2],"au_state_end"),ti=L(v[2],"au_tick"),ou=L(v[2],"au_out"),song=atoi(v[4]),n=atoi(v[5]),sz=en-st;
 for(int i=0;i<2;i++)for(int j=0;j<3;j++)sd[i].v[j].lfsr=0x7ffff8,sd[i].v[j].st=2;
 P=FI;call(L(v[2],"au_init"));if(song>=0){A=song;call(L(v[2],"au_song"));}
 M[L(v[2],"au_layer")]=getenv("LAYER")?atoi(getenv("LAYER")):3;
 u8*hist=malloc((size_t)(n+1)*sz);int hp=0,rw=0;long mx=0,mw=0;FILE*o=fopen(v[3],"wb");
 FILE*lg=getenv("LOG")?fopen(getenv("LOG"),"wb"):0;
 int fs=48000;uint32_t dl=(uint32_t)((double)n*0.02*fs)*4;u8 h[44]="RIFF\0\0\0\0WAVEfmt \20\0\0\0\1\0\2\0";*(uint32_t*)(h+4)=dl+36;*(uint32_t*)(h+24)=fs;*(uint32_t*)(h+28)=fs*4;*(u16*)(h+32)=4;*(u16*)(h+34)=16;memcpy(h+36,"data",4);*(uint32_t*)(h+40)=dl;fwrite(h,1,44,o);
 double ph=0,ac[2]={0},cn=0,dc[2]={0};double ve[6]={0};
 for(int i=0;i<n;i++){
  for(int k=6;k<c;k++){int fr,a=0,x=0;char cm;sscanf(v[k],"%d:%c:%d:%d",&fr,&cm,&a,&x);if(fr!=i)continue;
   if(cm=='s'){A=a;X=x;call(L(v[2],"au_sfx"));}if(cm=='l')M[L(v[2],"au_layer")]=a;if(cm=='w')M[L(v[2],"au_low")]=a;if(cm=='r')rw=a;if(cm=='g'){A=a;call(L(v[2],"au_song"));}}
  long c0=cyc,w0=wr;
  if(rw&&hp){rw--;hp--;memcpy(M+st,hist+(size_t)hp*sz,sz);call(ou);}
  else{call(ti);memcpy(hist+(size_t)hp*sz,M+st,sz);hp++;}
  if(cyc-c0>mx)mx=cyc-c0;if(wr-w0>mw)mw=wr-w0;
  if(lg)fwrite(M+st,1,sz,lg);
  for(int q=0;q<19656;q++){double t[3];for(int s=0;s<2;s++){ac[s]+=sid(&sd[s],M+(s?0xd420:0xd400),t);if(!(q&63))for(int z=0;z<3;z++)ve[s*3+z]+=t[z]*t[z];}cn++;ph+=fs;if(ph>=985248){ph-=985248;int16_t z[2];for(int s=0;s<2;s++){double y=ac[s]/cn;ac[s]=0;dc[s]+=(y-dc[s])*0.0005;y=(y-dc[s])*9500;z[s]=y>32767?32767:y<-32768?-32768:y;}cn=0;fwrite(z,2,2,o);}}
 }
 fprintf(stderr,"song %d state %d maxcyc~%ld voice rms",song,sz,mx);for(int i=0;i<6;i++)fprintf(stderr," %.3f",sqrt(ve[i]/n/307));fprintf(stderr,"\n");
 // header length fix
 long e=ftell(o)-44;fseek(o,40,0);uint32_t d=e;fwrite(&d,4,1,o);fseek(o,4,0);d=e+36;fwrite(&d,4,1,o);fclose(o);}
