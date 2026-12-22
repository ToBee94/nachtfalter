/* u64.c - small Ultimate 64 emulator for automated testing. gcc -O3 -o u64 u64.c -lm
   The CPU drives the time: every CPU access uses one fast cycle, every `ratio` fast cycles one 1 MHz bus cycle (bus()). */
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>
#include <unistd.h>
typedef unsigned char u8; typedef unsigned short u16; typedef unsigned int u32; typedef long long i64;
#define INL static inline __attribute__((always_inline))
#define NOINL static __attribute__((noinline))
#define UNL(x) __builtin_expect(!!(x),0)

static u8 R[65536],BAS[8192],KER[8192],CHR[4096],COL[1024];
static u8 *rdp[256],*wrp[256];            /* page tables, NULL = slow path */
static u8 *REU;static char*xreu; static int noreu;
static u16 PC; static u8 A,X,Y,S=0xff,fN,fV,fD,fI=1,fZ,fC;
static u8 pdir,pdat; static int iomap;    /* iomap: 1 = I/O visible at $D000 */
static i64 busc; static int fast=1,ratio=1,ba,nostall; static u8 d031;
static int irqline,ip1,ip2,nmiline,nmip,np1,np2,quit;
static const u8 speeds[16]={1,2,3,4,5,6,8,10,12,14,16,20,24,32,40,48};
static u16 trace[32]; static int trp;
static int frame=-1,frames,exitcode;      /* frame -1: booting */
static int allowbrk;

/* ---------- warnings ---------- */
static u32 wseen[256]; static int nw;
static void warnw(u16 a,u8 v){u32 k=(u32)PC<<16|a;for(int i=0;i<nw;i++)if(wseen[i]==k)return;if(nw>=60)return;wseen[nw++]=k;
  fprintf(stderr,"WARN frame %d: write $%02X to unmapped I/O $%04X near PC $%04X\n",frame,v,a,PC);}
static void dumptrace(const char*why){fprintf(stderr,"STOP frame %d: %s at $%04X  A=%02X X=%02X Y=%02X S=%02X $01=%02X\nlast PCs:",frame,why,PC,A,X,Y,S,R[1]);
  for(int i=0;i<32;i++)fprintf(stderr,"%s%04X",i%16?" ":"\n  ",trace[(trp+i)&31]);fprintf(stderr,"\n");quit=1;exitcode=3;}

/* ---------- SID ---------- */
typedef struct{u32 acc,sh;u16 freq,pw,rate,per;u8 ctrl,ad,sr,env,st,expc,expp,hold,msb;}Voice; /* st 0 attack 1 decay/sustain 2 release */
typedef struct{Voice v[3];u16 fc;u8 rf,mv,r[32];float lp,bp,f,q,dcx,dcy,sum;}Sid;
static Sid sid[2]; static i64 sidt; static double sphase; static FILE *wav,*sidlog; static u32 wavn;
static const u16 rates[16]={9,32,63,95,149,220,267,313,392,977,1954,3126,3907,11720,19532,31251};
#define SR 48000.0
#define CLK 985248.0
static void setper(Voice*v){v->per=rates[v->st==0?v->ad>>4:v->st==1?v->ad&15:v->sr&15];}
INL void envstep(Voice*v){
  if(++v->rate&0x8000)v->rate=1;
  if(v->rate!=v->per)return;
  v->rate=0;
  if(v->st!=0&&++v->expc!=v->expp)return;
  v->expc=0; if(v->hold)return;
  if(v->st==0){v->env++;if(v->env==255){v->st=1;setper(v);}}
  else if(v->st==1){if(v->env!=(v->sr>>4)*17)v->env--;}
  else v->env--;
  switch(v->env){case 255:v->expp=1;break;case 93:v->expp=2;break;case 54:v->expp=4;break;case 26:v->expp=8;break;case 14:v->expp=16;break;case 6:v->expp=30;break;case 0:v->expp=1;v->hold=1;}
}
INL int wave(Voice*v,Voice*src){int c=v->ctrl;if(!(c&0xf0))return 0x800;int o=0xfff;
  if(c&0x10){u32 a=v->acc;if(((c&4)?a^src->acc:a)&0x800000)a=~a;o&=(a>>11)&0xfff;}
  if(c&0x20)o&=v->acc>>12;
  if(c&0x40)o&=((c&8)||(v->acc>>12)>=v->pw)?0xfff:0;
  if(c&0x80){u32 s=v->sh;o&=(s>>9&0x800)|(s>>8&0x400)|(s>>5&0x200)|(s>>3&0x100)|(s>>2&0x80)|(s<<1&0x40)|(s<<3&0x20)|(s<<4&0x10);}
  return o;}
static void sidclock(Sid*s){int m=0;
  for(int i=0;i<3;i++){Voice*v=&s->v[i];if(v->ctrl&8){v->acc=0;v->sh=0x7ffff8;}
    else{u32 o=v->acc;v->acc=(o+v->freq)&0xffffff;if(~o&v->acc&0x080000)v->sh=((v->sh<<1)|((v->sh>>22^v->sh>>17)&1))&0x7fffff;if(~o&v->acc&0x800000)m|=1<<i;}
    envstep(v);}
  if(m)for(int i=0;i<3;i++)if((s->v[i].ctrl&2)&&(m>>((i+2)%3)&1))s->v[i].acc=0;}
static void sidfilt(Sid*s){s->f=2*sinf(M_PI*(30+s->fc*(12500.0/2047))/(CLK/4));s->q=powf(2,(4-(s->rf>>4))/8.0f);}
static float sidout(Sid*s){float in=0,dir=0;for(int i=0;i<3;i++){Voice*v=&s->v[i];float o=(wave(v,&s->v[(i+2)%3])-2048)*(float)v->env;
    if(s->rf>>i&1)in+=o;else if(i!=2||!(s->mv&0x80))dir+=o;}
  s->lp+=s->f*s->bp;float hp=in-s->lp-s->q*s->bp;s->bp+=s->f*hp;
  if(s->mv&0x10)dir+=s->lp;if(s->mv&0x20)dir+=s->bp;if(s->mv&0x40)dir+=hp;
  return dir*(s->mv&15)*(1.f/15);}
static void sidrun(void){ /* catch up to busc */
  while(sidt<busc){sidclock(&sid[0]);sidclock(&sid[1]);sidt++;
    if(wav&&frame>=0&&!(sidt&3)){float o0=sidout(&sid[0]),o1=sidout(&sid[1]);const double st=4*SR/CLK;double n=sphase+st;
      if(n>=1){float w=(float)((1-sphase)/st);short b[2];float in[2]={o0,o1};
        for(int k=0;k<2;k++){Sid*q=&sid[k];float y=(q->sum+in[k]*w)*(float)st;q->sum=in[k]*(1-w);
          q->dcy=y-q->dcx+0.9995f*q->dcy;q->dcx=y;float z=q->dcy*(17000.f/(2.2f*522240));b[k]=z>32767?32767:z<-32768?-32768:(short)z;}
        fwrite(b,2,2,wav);wavn++;sphase=n-1;}
      else{sid[0].sum+=o0;sid[1].sum+=o1;sphase=n;}}}}
static void sidwr(int k,int r,u8 x){sidrun();Sid*s=&sid[k];s->r[r]=x;if(sidlog&&frame>=0)fprintf(sidlog,"%d %lld %d %02X %02X\n",frame,busc,k,r,x);
  if(r<21){Voice*v=&s->v[r/7];switch(r%7){case 0:v->freq=(v->freq&0xff00)|x;break;case 1:v->freq=(v->freq&255)|x<<8;break;
    case 2:v->pw=(v->pw&0xf00)|x;break;case 3:v->pw=(v->pw&255)|(x&15)<<8;break;
    case 4:if((x&1)&&!(v->ctrl&1)){v->st=0;v->hold=0;}else if(!(x&1)&&(v->ctrl&1))v->st=2;v->ctrl=x;setper(v);break;
    case 5:v->ad=x;setper(v);break;case 6:v->sr=x;setper(v);}}
  else switch(r){case 21:s->fc=(s->fc&0x7f8)|(x&7);sidfilt(s);break;case 22:s->fc=(s->fc&7)|x<<3;sidfilt(s);break;case 23:s->rf=x;sidfilt(s);break;case 24:s->mv=x;}}
static u8 sidrd(int k,int r){sidrun();Sid*s=&sid[k];if(r==27)return wave(&s->v[2],&s->v[1])>>4;if(r==28)return s->v[2].env;if(r==25||r==26)return 255;return 0;}

/* ---------- CIA ---------- */
typedef struct{u16 ta,tb,la,lb;u8 pra,prb,dda,ddb,cra,crb,icr,mask,irq,da,db,sdr;u8 tod[4];}Cia;
static Cia c1,c2; static u8 keym[8],joy1=0xff,joy2=0xff; /* keym[col] active-low rows */
static u8 vic[64],irr; static int rirq;
static void irqupd(void){irqline=((irr&vic[0x1a]&15)?1:0)|c1.irq|rirq;int n=c2.irq;if(n&&!nmiline)nmip=1;nmiline=n;}
static void ciaflag(Cia*c,int f){c->icr|=f;if(c->icr&c->mask&31){if(!c->irq){c->irq=1;irqupd();}}}
INL void ciatick(Cia*c){int uf=0;
  if((c->cra&0x21)==1){if(UNL(c->da))c->da--;else if(UNL(c->ta==0)){c->ta=c->la;uf=1;if(c->cra&8)c->cra&=~1;ciaflag(c,1);}else c->ta--;}
  if(c->crb&1){int m=c->crb>>5&3;if(m==0||(m>=2&&uf)){if(UNL(c->db))c->db--;else if(UNL(c->tb==0)){c->tb=c->lb;if(c->crb&8)c->crb&=~1;ciaflag(c,2);}else c->tb--;}}}
static u8 ciard(Cia*c,int r){switch(r){
  case 0:if(c==&c1){u8 pa=(c->pra|~c->dda)&joy2,pb=(c->prb|~c->ddb)&joy1,o=pa;for(int i=0;i<8;i++)if((u8)(~keym[i]&~pb))o&=~(1<<i);return o;}
         {u8 o=(c->pra|~c->dda);u8 l=(o&0x3f)|((o&0x10)?0:0x40)|((o&0x20)?0:0x80);return l;}
  case 1:{u8 pb=c->prb|~c->ddb;if(c==&c1){pb&=joy1;u8 pa=(c->pra|~c->dda)&joy2;for(int i=0;i<8;i++)if(!(pa>>i&1))pb&=keym[i];}return pb;}
  case 2:return c->dda;case 3:return c->ddb;case 4:return c->ta;case 5:return c->ta>>8;case 6:return c->tb;case 7:return c->tb>>8;
  case 8:case 9:case 10:case 11:return c->tod[r-8];case 12:return c->sdr;
  case 13:{u8 v=c->icr|(c->irq?0x80:0);c->icr=0;c->irq=0;irqupd();return v;}
  case 14:return c->cra;case 15:return c->crb;}return 0;}
static int vbank;
static void ciawr(Cia*c,int r,u8 v){switch(r){case 0:c->pra=v;break;case 1:c->prb=v;break;case 2:c->dda=v;break;case 3:c->ddb=v;break;
  case 4:c->la=(c->la&0xff00)|v;break;case 5:c->la=(c->la&255)|v<<8;if(!(c->cra&1))c->ta=c->la;break;
  case 6:c->lb=(c->lb&0xff00)|v;break;case 7:c->lb=(c->lb&255)|v<<8;if(!(c->crb&1))c->tb=c->lb;break;
  case 8:case 9:case 10:case 11:c->tod[r-8]=v;break;case 12:c->sdr=v;break;
  case 13:if(v&128)c->mask|=v&31;else c->mask&=~v;ciaflag(c,0);break;
  case 14:if((v&1)&&!(c->cra&1))c->da=1;c->cra=v&~16;if(v&16){c->ta=c->la;c->da=1;}break;
  case 15:if((v&1)&&!(c->crb&1))c->db=(v&0x60)?0:1;c->crb=v&~16;if(v&16)c->tb=c->lb;break;}
  if(c==&c2)vbank=(3-((c->pra|~c->dda)&3))<<14;}

/* ---------- VIC-II 6569 ---------- */
static u8 fb[272][384];
static int cyc=0,ras=0,rcmp=0,rmatch,allowbad,bad,disp,vc,vcbase,rc,vmli,bacnt,mainb=1,vertb=1,lastpix;
static u8 vbuf[40],cbuf[40],gnext,vnext,cnext,gsr,gv,gc,gphase,gpair;
static u8 sdma,sdisp,sexpff=0xff,smc[8],smcb[8],srun,shave; static u32 sdat[8]; static u8 scnt[8],scol[8];
static void framehook(void);
INL u8 vmem(int a){a=(a&0x3fff)|vbank;if((a&0x7000)==0x1000)return CHR[a&0xfff];return R[a];}
static void rascheck(void){int m=ras==rcmp;if(m&&!rmatch){irr|=1;irqupd();}rmatch=m;}

INL void gfx8(u8*pix,u8*fgm){
  int mode=(vic[0x11]>>4&6)|(vic[0x16]>>4&1),xs=vic[0x16]&7;u8 b0=vic[0x21]&15;u8 fgb=0;
  for(int i=0;i<8;i++){
    if(i==xs){gsr=gnext;gv=vnext;gc=cnext;gphase=0;}
    int bit=gsr>>7;if(!(gphase&1))gpair=gsr>>6;int c,f=bit;
    switch(mode){
    case 0:c=bit?gc:b0;break;
    case 1:if(gc&8){c=gpair==3?gc&7:vic[0x21+gpair]&15;f=gpair>>1;}else c=bit?gc:b0;break;
    case 2:c=bit?gv>>4:gv&15;break;
    case 3:c=gpair==0?b0:gpair==1?gv>>4:gpair==2?gv&15:gc;f=gpair>>1;break;
    case 4:c=bit?gc:vic[0x21+(gv>>6)]&15;break;
    default:c=0;if(mode&1)f=gpair>>1;}
    gsr<<=1;gphase++;pix[i]=c;fgb|=f<<(7-i);}
  *fgm=fgb;}

NOINL void sprites8(int wx,u8*pix,u8 fg){
  u8 col[8],own[8],any=0,msk[8];memset(msk,0,8);
  for(int n=7;n>=0;n--){u8 b=1<<n;if(!(shave&b))continue;int i=0;
    if(!(srun&b)){int sx=vic[n*2]|((vic[0x10]>>n&1)<<8);if(sx<wx||sx>=wx+8)continue;i=sx-wx;srun|=b;scnt[n]=0;}
    int xe=vic[0x1d]&b,mc=vic[0x1c]&b;
    for(;i<8;i++){int p=scnt[n]>>(xe?1:0);if(p>=24){srun&=~b;shave&=~b;break;}
      int v,c=-1;if(mc){v=sdat[n]>>(22-(p&30))&3;if(v)c=v==2?vic[0x27+n]:v==1?vic[0x25]:vic[0x26];}else if(sdat[n]>>(23-p)&1)c=vic[0x27+n];
      if(c>=0){col[i]=c&15;own[i]=n;msk[i]|=b;any=1;}
      scnt[n]++;}}
  if(any)for(int i=0;i<8;i++)if(msk[i]){int f=fg>>(7-i)&1;
    if(msk[i]&(msk[i]-1)){if(!vic[0x1e]){irr|=4;irqupd();}vic[0x1e]|=msk[i];}
    if(f){if(!vic[0x1f]){irr|=2;irqupd();}vic[0x1f]|=msk[i];}
    if(!(f&&(vic[0x1b]>>own[i]&1)))pix[i]=col[i];}}

INL void vertcheck(void){int rs=vic[0x11]&8;if(ras==(rs?251:247))vertb=1;else if(ras==(rs?51:55)&&(vic[0x11]&16))vertb=0;}

/* one 1 MHz cycle: first half (VIC). CPU accesses of this cycle happen after the return. */
static void bus(void){
  busc++;ciatick(&c1);ciatick(&c2);
  if(++cyc>63){cyc=1;if(++ras>311){ras=0;vcbase=0;framehook();}
    if(ras==0x30)allowbad=0;rascheck();}
  if(ras==0x30&&(vic[0x11]&16))allowbad=1;
  bad=allowbad&&ras>=0x30&&ras<=0xf7&&(ras&7)==(vic[0x11]&7);
  if(bad)disp=1;
  /* borders */
  int vis=ras>=16&&ras<288;
  switch(cyc){
    case 17:if(vic[0x16]&8){vertcheck();if(!vertb)mainb=0;}break;
    case 18:if(!(vic[0x16]&8)){vertcheck();if(!vertb){if(mainb&&vis)fb[ras-16][39]=lastpix;mainb=0;}}break;
    case 56:if(!(vic[0x16]&8)){if(!mainb&&vis)fb[ras-16][343]=vic[0x20]&15;mainb=1;}break;
    case 57:if(vic[0x16]&8)mainb=1;break;
    case 63:vertcheck();break;}
  /* pixels */
  if(cyc>=13&&cyc<=60){u8 pix[8],fg=0;
    if(vis||shave){
      if(vertb||cyc<17||cyc>57){memset(pix,vic[0x21]&15,8);gsr=0;gphase=0;gv=gc=0;}
      else gfx8(pix,&fg);
      if(shave)sprites8(cyc==13?496:(cyc-14)*8,pix,fg);
      lastpix=pix[7];
      if(vis){u8*o=&fb[ras-16][(cyc-13)*8];if(mainb)memset(o,vic[0x20]&15,8);else memcpy(o,pix,8);}}}
  else if(shave){u8 pix[8];sprites8((400+8*(cyc-1))%504,pix,0);}
  gnext=0;if(cyc>56)vnext=cnext=0;
  /* memory accesses */
  if(cyc>=12&&cyc<=54){if(bad)bacnt++;else bacnt=0;}else bacnt=0;
  if(cyc==14){vc=vcbase;vmli=0;if(bad)rc=0;}
  if(cyc>=16&&cyc<=55){
    if(disp){u8 v=vbuf[vmli];int a;if(vic[0x11]&32)a=(vic[0x18]&8)<<10|vc<<3|rc;else a=(vic[0x18]&14)<<10|v<<3|rc;if(vic[0x11]&64)a&=0x39ff;
      gnext=vmem(a);vnext=v;cnext=cbuf[vmli];vc=(vc+1)&1023;vmli=(vmli+1)&63;if(vmli>39)vmli=39+0*vmli;}
    else{gnext=vmem((vic[0x11]&64)?0x39ff:0x3fff);vnext=cnext=0;}}
  if(cyc>=15&&cyc<=54&&bad){if(bacnt>3){vbuf[vmli]=vmem((vic[0x18]>>4)<<10|vc);cbuf[vmli]=COL[vc]&15;}else{vbuf[vmli]=0xff;cbuf[vmli]=15;}}
  if(cyc==58){if(rc==7&&!bad){disp=0;vcbase=vc;}else if(rc==7)vcbase=vc;if(disp)rc=(rc+1)&7;}
  /* sprite logic */
  if(cyc==55||cyc==56){u8 ye=vic[0x17];if(cyc==55)sexpff^=ye;sexpff|=~ye;u8 en=vic[0x15]&~sdma;
    if(en)for(int n=0;n<8;n++)if((en>>n&1)&&vic[n*2+1]==(ras&255)){sdma|=1<<n;smcb[n]=0;if(ye>>n&1)sexpff&=~(1<<n);}}
  else if(cyc==58){for(int n=0;n<8;n++){u8 b=1<<n;if(sdma&b){smc[n]=smcb[n];if(vic[n*2+1]==(ras&255)&&(vic[0x15]&b))sdisp|=b;}else sdisp&=~b;}}
  else if(cyc==16&&sdma){for(int n=0;n<8;n++){u8 b=1<<n;if(sdma&b){if(sexpff&b)smcb[n]=smc[n];if(smcb[n]==63)sdma&=~b;}}}
  if(sdma){int n=cyc>=59?(cyc-59)>>1:(cyc+4)>>1;   /* sprite n: cycles 58+2n / 59+2n */
    if((cyc>=59||cyc<=10)&&(cyc>=59?(cyc&1):!(cyc&1))&&n<8){u8 b=1<<n;
      if(sdma&b){int p=vmem((vic[0x18]>>4)<<10|0x3f8|n)<<6;sdat[n]=vmem(p|smc[n])<<16|vmem(p|((smc[n]+1)&63))<<8|vmem(p|((smc[n]+2)&63));smc[n]=(smc[n]+3)&63;
        if(sdisp&b)shave|=b;srun&=~b;scnt[n]=0;}}}
  /* BA */
  ba=0;if(!nostall){if(bad&&cyc>=12&&cyc<=54)ba=1;
    else if(sdma){int c=cyc>=55?cyc-55:cyc+8;for(int n=0;n<8;n++)if((sdma>>n&1)&&c>=2*n&&c<=2*n+4)ba=1;}}
}

/* ---------- REU ---------- */
static u8 rst=0x10,rcmd=0x10,rmsk=0x1f,rctl=0x3f; static u16 rhost,rhostb,rlen=0xffff,rlenb=0xffff; static u32 rreu,rreub; static int rarmed;
static u8 rdraw(u16 a); static void wrraw(u16 a,u8 v);
static i64 dmabytes;
static void memmap(void);
static void dmacyc(void){bus();while(ba)bus();}
static void reugo(void){rarmed=0;memmap();int op=rcmd&3,fh=rctl&128,fr=rctl&64;u16 h=rhost;u32 r=rreu;u32 n=rlen?rlen:65536;int fault=0;
  while(n){u8 t;dmacyc();dmabytes++;
    switch(op){case 0:REU[r]=rdraw(h);break;case 1:wrraw(h,REU[r]);break;
      case 2:t=rdraw(h);dmacyc();wrraw(h,REU[r]);REU[r]=t;break;case 3:if(rdraw(h)!=REU[r])fault=1;}
    if(!fh)h++;if(!fr)r=(r+1)&0xffffff;n--;if(fault)break;}
  rst|=(n==0?0x40:0)|(fault?0x20:0);
  if(rcmd&0x20){rhost=rhostb;rreu=rreub;rlen=rlenb;}else{rhost=h;rreu=r;rlen=n?n:1;}
  rcmd=(rcmd&0x7f)|0x10;
  if((rmsk&0x80)&&(rst&rmsk&0x60)){rst|=0x80;rirq=1;irqupd();}
  fast=ratio;}
static u8 reurd(int r){if(noreu)return 255;switch(r){case 0:{u8 v=rst;rst&=0x10;rirq=0;irqupd();return v;}case 1:return rcmd;case 2:return rhost;case 3:return rhost>>8;
  case 4:return rreu;case 5:return rreu>>8;case 6:return rreu>>16;case 7:return rlen;case 8:return rlen>>8;case 9:return rmsk|0x1f;case 10:return rctl|0x3f;}return 255;}
static void reuwr(int r,u8 v){if(noreu)return;switch(r){
  case 1:rcmd=v;if(v&0x80){if(v&0x10)reugo();else{rarmed=1;memmap();}}break;
  case 2:rhostb=(rhostb&0xff00)|v;rhost=rhostb;break;case 3:rhostb=(rhostb&255)|v<<8;rhost=rhostb;break;
  case 4:rreub=(rreub&0xffff00)|v;rreu=(rreu&0xff0000)|(rreub&0xffff);break;case 5:rreub=(rreub&0xff00ff)|v<<8;rreu=(rreu&0xff0000)|(rreub&0xffff);break;
  case 6:rreub=(rreub&0xffff)|v<<16;rreu=(rreu&0xffff)|v<<16;break;
  case 7:rlenb=(rlenb&0xff00)|v;rlen=rlenb;break;case 8:rlenb=(rlenb&255)|v<<8;rlen=rlenb;break;case 9:rmsk=v;break;case 10:rctl=v;}}

/* ---------- memory ---------- */
static void memmap(void){int m=(pdat|~pdir)&7;R[0]=pdir;R[1]=(pdat&pdir)|(~pdir&0x17);
  for(int i=0;i<256;i++)rdp[i]=wrp[i]=R+i*256;
  if((m&3)==3)for(int i=0;i<32;i++)rdp[0xa0+i]=BAS+i*256;
  if(m&2)for(int i=0;i<32;i++)rdp[0xe0+i]=KER+i*256;
  iomap=0;if(m&3){if(m&4){iomap=1;for(int i=0xd0;i<0xe0;i++)rdp[i]=wrp[i]=0;}else for(int i=0;i<16;i++)rdp[0xd0+i]=CHR+i*256;}
  wrp[0]=0;if(rarmed)wrp[0xff]=0;}
static u8 iord(u16 a){int p=a>>8&15;
  if(p<4){int r=a&63;switch(r){case 0x11:return (vic[r]&127)|(ras>>1&128);case 0x12:return ras;case 0x13:case 0x14:return 0;case 0x16:return vic[r]|0xc0;case 0x18:return vic[r]|1;
      case 0x19:return irr|0x70|((irr&vic[0x1a]&15)?128:0);case 0x1a:return vic[r]|0xf0;case 0x1e:case 0x1f:{u8 v=vic[r];vic[r]=0;return v;}case 0x31:return d031;}
    if(r>=0x20&&r<0x2f)return vic[r]|0xf0;if(r>=0x2f)return 255;return vic[r];}
  if(p<8)return sidrd(a>>5&1,a&31);
  if(p<12)return COL[a&1023]|0xf0;
  if(p==12)return ciard(&c1,a&15);if(p==13)return ciard(&c2,a&15);
  if(p==15)return reurd(a&31);return 255;}
static void iowr(u16 a,u8 v){int p=a>>8&15;
  if(p<4){int r=a&63;if(r<0x2f){if(r==0x19){irr&=~v;irqupd();return;}if(r==0x1e||r==0x1f)return;vic[r]=v;
      if(r==0x11||r==0x12){rcmp=vic[0x12]|(vic[0x11]&128)<<1;rascheck();}if(r==0x1a)irqupd();return;}
    if(r==0x31){d031=v;ratio=speeds[v&15];nostall=v>>7;if(nostall)ba=0;return;}
    if(frame>=0)warnw(a,v);return;}
  if(p<8){if(a>=0xd440&&frame>=0)warnw(a,v);sidwr(a>>5&1,a&31,v);return;}
  if(p<12){COL[a&1023]=v&15;return;}
  if(p==12){ciawr(&c1,a&15,v);return;}if(p==13){ciawr(&c2,a&15,v);return;}
  if(p==15&&(a&31)<11&&!noreu){reuwr(a&31,v);return;}if(frame>=0)warnw(a,v);}
static u8 rdraw(u16 a){u8*p=rdp[a>>8];return p?p[a&255]:iord(a);}
static void wrraw(u16 a,u8 v){if(a<2){if(a)pdat=v;else pdir=v;memmap();return;}if(iomap&&(a>>12)==13)iowr(a,v);else R[a]=v;}
INL void poll(void){ip2=ip1;ip1=irqline;np2=np1;np1=nmip;}
INL void tick(void){if(fast>=ratio){bus();fast=0;}fast++;}
NOINL void stall(void){while(ba)bus();fast=1;}
NOINL u8 rdio(u16 a){bus();while(ba)bus();fast=ratio;poll();return iord(a);}
INL u8 rd(u16 a){u8*p=rdp[a>>8];if(UNL(!p))return rdio(a);tick();if(UNL(ba))stall();poll();return p[a&255];}
NOINL void wrslow(u16 a,u8 v){
  if(iomap&&(a>>12)==13){bus();fast=ratio;poll();iowr(a,v);return;}
  tick();poll();if(a<2){wrraw(a,v);return;}R[a]=v;if(a==0xff00&&rarmed)reugo();}
INL void wr(u16 a,u8 v){u8*p=wrp[a>>8];if(UNL(!p)){if(a>1&&a<256){tick();poll();R[a]=v;return;}wrslow(a,v);return;}tick();poll();p[a&255]=v;}

/* ---------- 6510 ---------- */
#define NZ(v) do{u8 z_=(v);fZ=!z_;fN=z_>>7;}while(0)
#define PUSH(v) wr(0x100|S--,v)
#define PULL() rd(0x100|++S)
static u8 getP(int b){return fN<<7|fV<<6|32|b<<4|fD<<3|fI<<2|fZ<<1|fC;}
static void setP(u8 v){fN=v>>7;fV=v>>6&1;fD=v>>3&1;fI=v>>2&1;fZ=v>>1&1;fC=v&1;}
static void adc(u8 v){if(UNL(fD)){int l=(A&15)+(v&15)+fC,h=(A>>4)+(v>>4);u8 z=A+v+fC;if(l>9){l+=6;}if(l>15)h++;fZ=!z;fN=h>>3&1;fV=(~(A^v)&(A^(h<<4)))>>7&1;if(h>9)h+=6;fC=h>15;A=h<<4|(l&15);return;}
  int t=A+v+fC;fV=(~(A^v)&(A^t))>>7&1;fC=t>255;A=t;NZ(A);}
static void sbc(u8 v){if(UNL(fD)){int c=1-fC,t=A-v-c,l=(A&15)-(v&15)-c,h=(A>>4)-(v>>4);if(l<0){l-=6;h--;}if(h<0)h-=6;fV=((A^v)&(A^t))>>7&1;fC=!(t&0x100);NZ((u8)t);A=h<<4|(l&15);return;}adc(~v);}
INL void cmp(u8 r,u8 v){fC=r>=v;NZ((u8)(r-v));}
INL u16 aZP(void){return rd(PC++);}
INL u16 aZI(u8 i){u8 b=rd(PC++);rd(b);return (u8)(b+i);}
INL u16 aAB(void){u8 l=rd(PC++);return l|rd(PC++)<<8;}
INL u16 aAIr(u8 i){u16 b=aAB(),e=b+i;if((b^e)&0xff00)rd((b&0xff00)|(e&255));return e;}
INL u16 aAIw(u8 i){u16 b=aAB(),e=b+i;rd((b&0xff00)|(e&255));return e;}
INL u16 aIX(void){u8 b=rd(PC++);rd(b);b+=X;u8 l=rd(b);return l|rd((u8)(b+1))<<8;}
INL u16 aIYr(void){u8 z=rd(PC++);u8 l=rd(z);u16 b=l|rd((u8)(z+1))<<8,e=b+Y;if((b^e)&0xff00)rd((b&0xff00)|(e&255));return e;}
INL u16 aIYw(void){u8 z=rd(PC++);u8 l=rd(z);u16 b=l|rd((u8)(z+1))<<8,e=b+Y;rd((b&0xff00)|(e&255));return e;}
INL u8 ASL(u8 v){fC=v>>7;v<<=1;NZ(v);return v;}
INL u8 LSR(u8 v){fC=v&1;v>>=1;NZ(v);return v;}
INL u8 ROL(u8 v){u8 c=fC;fC=v>>7;v=v<<1|c;NZ(v);return v;}
INL u8 ROR(u8 v){u8 c=fC;fC=v&1;v=v>>1|c<<7;NZ(v);return v;}
INL u8 INC(u8 v){v++;NZ(v);return v;}
INL u8 DEC(u8 v){v--;NZ(v);return v;}
INL u8 SLO(u8 v){v=ASL(v);A|=v;NZ(A);return v;}
INL u8 RLA(u8 v){v=ROL(v);A&=v;NZ(A);return v;}
INL u8 SRE(u8 v){v=LSR(v);A^=v;NZ(A);return v;}
INL u8 RRA(u8 v){v=ROR(v);adc(v);return v;}
INL u8 DCP(u8 v){v--;cmp(A,v);return v;}
INL u8 ISC(u8 v){v++;sbc(v);return v;}
static void intr(u16 vec){rd(PC);rd(PC);PUSH(PC>>8);PUSH(PC);PUSH(getP(0));fI=1;u8 l=rd(vec);PC=l|rd(vec+1)<<8;ip1=ip2=0;}

/* ---------- profiler ---------- */
static int prof; static u16 *lab; static char (*lname)[48]; static i64 *ltime,pidle,pfidle; static int nlab,idlelab=-1; static u16 laddr[8192];
static u32 *fbusy; static i64 plast;
INL i64 now(void){return busc*3360+fast*(3360/ratio);}
static int lcmp(const void*a,const void*b){return ltime[*(int*)b]>ltime[*(int*)a]?1:-1;}

static void (*pchook)(void);
static int pcdisk(void){static int d=-1;if(d<0)d=getenv("C64_DISK")!=0;return d&&(pdat&2);}
static void cpu(void){
  while(!quit){
    if(UNL(np2)){nmip=np1=np2=0;intr(0xfffa);}
    static u8 pI=1; 
    if(UNL(ip2)&&!pI){intr(0xfffe);}
    if(UNL(pchook!=0))pchook();
    /* KERNAL LOAD aus einem Ordner (Umgebung C64_DISK), seitenweise wie ein Laufwerk */
    if(UNL(PC==0xffd5)&&pcdisk()){for(int i=0;i<40;i++)rd(0xffd5);static FILE*lf;static int la,lfr;
      if(!lf){char fn[600];int n=R[0xb7];snprintf(fn,500,"%s/",getenv("C64_DISK"));int o=strlen(fn);for(int i=0;i<n;i++)fn[o+i]=R[(R[0xbb]|R[0xbc]<<8)+i];fn[o+n]=0;lf=fopen(fn,"rb");
        if(!lf){fC=1;A=4;PC=(rd(0x100|(u8)(S+1))|rd(0x100|(u8)(S+2))<<8)+1;S+=2;continue;}la=fgetc(lf);la|=fgetc(lf)<<8;fI=0;lfr=frame;}
      if(frame-lfr>=2){lfr=frame;int c=0;for(int i=0;i<256&&(c=fgetc(lf))!=EOF;i++)R[la++]=c;R[0xae]=la;R[0xaf]=la>>8;
        if(c==EOF){fclose(lf);lf=0;R[0x90]=0x40;fC=0;X=la;Y=la>>8;PC=(R[0x100|(u8)(S+1)]|R[0x100|(u8)(S+2)]<<8)+1;S+=2;}}
      continue;}
    u16 pc0=PC;trace[trp++&31]=PC;u8 oldI=2;u16 e;u8 v;
#define BRA(k) {signed char d=rd(PC++);if(k){rd(PC);u16 t=PC+d;if((t^PC)&0xff00)rd((PC&0xff00)|(t&255));PC=t;}break;}
#define LD(op,m,x) case op:{e=m;v=rd(e);x;break;}
#define RM(op,m,f) case op:{e=m;v=rd(e);wr(e,v);wr(e,f(v));break;}
#define ALU(o,x) LD(o+1,aIX(),x) LD(o+5,aZP(),x) case o+9:v=rd(PC++);x;break; LD(o+13,aAB(),x) LD(o+0x11,aIYr(),x) LD(o+0x15,aZI(X),x) LD(o+0x19,aAIr(Y),x) LD(o+0x1d,aAIr(X),x)
#define SHF(o,f) RM(o+6,aZP(),f) RM(o+14,aAB(),f) RM(o+0x16,aZI(X),f) RM(o+0x1e,aAIw(X),f)
#define ILR(o,f) RM(o+3,aIX(),f) RM(o+7,aZP(),f) RM(o+15,aAB(),f) RM(o+0x13,aIYw(),f) RM(o+0x17,aZI(X),f) RM(o+0x1b,aAIw(Y),f) RM(o+0x1f,aAIw(X),f)
#define IMP(op,x) case op:rd(PC);x;break;
    u8 op=rd(PC++);
    switch(op){
    ALU(0x00,A|=v;NZ(A)) ALU(0x20,A&=v;NZ(A)) ALU(0x40,A^=v;NZ(A)) ALU(0x60,adc(v)) ALU(0xa0,A=v;NZ(A)) ALU(0xc0,cmp(A,v)) ALU(0xe0,sbc(v))
    case 0xeb:v=rd(PC++);sbc(v);break;
    SHF(0x00,ASL) SHF(0x20,ROL) SHF(0x40,LSR) SHF(0x60,ROR) SHF(0xc0,DEC) SHF(0xe0,INC)
    ILR(0x00,SLO) ILR(0x20,RLA) ILR(0x40,SRE) ILR(0x60,RRA) ILR(0xc0,DCP) ILR(0xe0,ISC)
    IMP(0x0a,A=ASL(A)) IMP(0x2a,A=ROL(A)) IMP(0x4a,A=LSR(A)) IMP(0x6a,A=ROR(A))
    case 0x81:e=aIX();wr(e,A);break;case 0x85:e=aZP();wr(e,A);break;case 0x8d:e=aAB();wr(e,A);break;case 0x91:e=aIYw();wr(e,A);break;case 0x95:e=aZI(X);wr(e,A);break;case 0x99:e=aAIw(Y);wr(e,A);break;case 0x9d:e=aAIw(X);wr(e,A);break;
    case 0x86:e=aZP();wr(e,X);break;case 0x8e:e=aAB();wr(e,X);break;case 0x96:e=aZI(Y);wr(e,X);break;
    case 0x84:e=aZP();wr(e,Y);break;case 0x8c:e=aAB();wr(e,Y);break;case 0x94:e=aZI(X);wr(e,Y);break;
    case 0x83:e=aIX();wr(e,A&X);break;case 0x87:e=aZP();wr(e,A&X);break;case 0x8f:e=aAB();wr(e,A&X);break;case 0x97:e=aZI(Y);wr(e,A&X);break;
    case 0xa2:v=rd(PC++);X=v;NZ(X);break; LD(0xa6,aZP(),X=v;NZ(X)) LD(0xae,aAB(),X=v;NZ(X)) LD(0xb6,aZI(Y),X=v;NZ(X)) LD(0xbe,aAIr(Y),X=v;NZ(X))
    case 0xa0:v=rd(PC++);Y=v;NZ(Y);break; LD(0xa4,aZP(),Y=v;NZ(Y)) LD(0xac,aAB(),Y=v;NZ(Y)) LD(0xb4,aZI(X),Y=v;NZ(Y)) LD(0xbc,aAIr(X),Y=v;NZ(Y))
    LD(0xa3,aIX(),A=X=v;NZ(A)) LD(0xa7,aZP(),A=X=v;NZ(A)) LD(0xaf,aAB(),A=X=v;NZ(A)) LD(0xb3,aIYr(),A=X=v;NZ(A)) LD(0xb7,aZI(Y),A=X=v;NZ(A)) LD(0xbf,aAIr(Y),A=X=v;NZ(A))
    case 0xe0:v=rd(PC++);cmp(X,v);break; LD(0xe4,aZP(),cmp(X,v)) LD(0xec,aAB(),cmp(X,v))
    case 0xc0:v=rd(PC++);cmp(Y,v);break; LD(0xc4,aZP(),cmp(Y,v)) LD(0xcc,aAB(),cmp(Y,v))
    LD(0x24,aZP(),fN=v>>7;fV=v>>6&1;fZ=!(A&v)) LD(0x2c,aAB(),fN=v>>7;fV=v>>6&1;fZ=!(A&v))
    case 0x10:BRA(!fN) case 0x30:BRA(fN) case 0x50:BRA(!fV) case 0x70:BRA(fV) case 0x90:BRA(!fC) case 0xb0:BRA(fC) case 0xd0:BRA(!fZ) case 0xf0:BRA(fZ)
    IMP(0x18,fC=0) IMP(0x38,fC=1) IMP(0x58,oldI=fI;fI=0) IMP(0x78,oldI=fI;fI=1) IMP(0xb8,fV=0) IMP(0xd8,fD=0) IMP(0xf8,fD=1)
    IMP(0x88,Y--;NZ(Y)) IMP(0xc8,Y++;NZ(Y)) IMP(0xca,X--;NZ(X)) IMP(0xe8,X++;NZ(X)) IMP(0x98,A=Y;NZ(A)) IMP(0xa8,Y=A;NZ(Y)) IMP(0x8a,A=X;NZ(A)) IMP(0xaa,X=A;NZ(X)) IMP(0x9a,S=X) IMP(0xba,X=S;NZ(X))
    IMP(0xea,) IMP(0x1a,) IMP(0x3a,) IMP(0x5a,) IMP(0x7a,) IMP(0xda,) IMP(0xfa,)
    case 0x80:case 0x82:case 0x89:case 0xc2:case 0xe2:rd(PC++);break;
    LD(0x04,aZP(),) LD(0x44,aZP(),) LD(0x64,aZP(),) LD(0x0c,aAB(),)
    LD(0x14,aZI(X),) LD(0x34,aZI(X),) LD(0x54,aZI(X),) LD(0x74,aZI(X),) LD(0xd4,aZI(X),) LD(0xf4,aZI(X),)
    LD(0x1c,aAIr(X),) LD(0x3c,aAIr(X),) LD(0x5c,aAIr(X),) LD(0x7c,aAIr(X),) LD(0xdc,aAIr(X),) LD(0xfc,aAIr(X),)
    case 0x0b:case 0x2b:v=rd(PC++);A&=v;NZ(A);fC=fN;break;
    case 0x4b:v=rd(PC++);A=LSR(A&v);break;
    case 0x6b:{v=rd(PC++);u8 t=A&v;A=t>>1|fC<<7;NZ(A);if(!fD){fC=A>>6&1;fV=(A>>6^A>>5)&1;}else{fV=(t^A)>>6&1;if((t&15)+(t&1)>5)A=(A&0xf0)|((A+6)&15);fC=(t>>4)+(t>>4&1)>5;if(fC)A+=0x60;}break;}
    case 0xcb:{v=rd(PC++);u8 t=A&X;fC=t>=v;X=t-v;NZ(X);break;}
    case 0x8b:v=rd(PC++);A=(A|0xee)&X&v;NZ(A);break;case 0xab:v=rd(PC++);A=X=(A|0xee)&v;NZ(A);break;
    LD(0xbb,aAIr(Y),A=X=S=S&v;NZ(A))
    case 0x9c:{u16 b=aAB();e=b+X;rd((b&0xff00)|(e&255));v=Y&((b>>8)+1);if((b^e)&0xff00)e=(e&255)|v<<8;wr(e,v);break;}
    case 0x9e:{u16 b=aAB();e=b+Y;rd((b&0xff00)|(e&255));v=X&((b>>8)+1);if((b^e)&0xff00)e=(e&255)|v<<8;wr(e,v);break;}
    case 0x9b:case 0x9f:{u16 b=aAB();e=b+Y;rd((b&0xff00)|(e&255));if(op==0x9b)S=A&X;v=A&X&((b>>8)+1);if((b^e)&0xff00)e=(e&255)|v<<8;wr(e,v);break;}
    case 0x93:{u8 z=rd(PC++);u8 l=rd(z);u16 b=l|rd((u8)(z+1))<<8;e=b+Y;rd((b&0xff00)|(e&255));v=A&X&((b>>8)+1);if((b^e)&0xff00)e=(e&255)|v<<8;wr(e,v);break;}
    case 0x4c:PC=aAB();break;
    case 0x6c:{e=aAB();u8 l=rd(e);PC=l|rd((e&0xff00)|((e+1)&255))<<8;break;}
    case 0x20:{u8 l=rd(PC++);rd(0x100|S);PUSH(PC>>8);PUSH(PC);PC=l|rd(PC)<<8;break;}
    case 0x60:{rd(PC);rd(0x100|S);u8 l=PULL();PC=l|PULL()<<8;rd(PC++);break;}
    case 0x40:{rd(PC);rd(0x100|S);setP(PULL());u8 l=PULL();PC=l|PULL()<<8;break;}
    case 0x08:rd(PC);PUSH(getP(1));break;
    case 0x28:rd(PC);rd(0x100|S);oldI=fI;setP(PULL());break;
    case 0x48:rd(PC);PUSH(A);break;
    case 0x68:rd(PC);rd(0x100|S);A=PULL();NZ(A);break;
    case 0x00:if(!allowbrk){PC=pc0;dumptrace("BRK");return;}rd(PC++);PUSH(PC>>8);PUSH(PC);PUSH(getP(1));fI=1;{u8 l=rd(0xfffe);PC=l|rd(0xffff)<<8;}break;
    default:{PC=pc0;char m[32];sprintf(m,"JAM opcode $%02X",op);dumptrace(m);return;}
    }
    pI=oldI==2?fI:oldI;
    if(prof&&frame>=0){i64 t=now();int l=lab[pc0];ltime[l]+=t-plast;if(l==idlelab)pfidle+=t-plast;plast=t;}
  }}

/* ---------- command line, input, output ---------- */
static const u32 pal[16]={0x000000,0xffffff,0x813338,0x75cec8,0x8e3c97,0x56ac4d,0x2e2c9b,0xedf171,0x8e5029,0x553800,0xc46c71,0x4a4a4a,0x7b7b7b,0xa9ff9f,0x706deb,0xb2b2b2};
static const char*prefix="shot"; static int every,estart; static u8 *shotf;
typedef struct{int f,a,n,kind;}Dump; static Dump dumps[4096]; static int nd;
typedef struct{int f,a,v;}Poke; static Poke pokes[4096]; static int npk;
typedef struct{int f;u8 k[8],j1,j2;}Inp; static Inp *inp; static int ni,ii;
static u8 prg[70000]; static int prgn;
static const char*knames[8][8]={{"DEL","RETURN","CRSRLR","F7","F1","F3","F5","CRSRUD"},{"3","W","A","4","Z","S","E","LSHIFT"},{"5","R","D","6","C","F","T","X"},{"7","Y","G","8","B","H","U","V"},
 {"9","I","J","0","M","K","O","N"},{"PLUS","P","L","MINUS","PERIOD","COLON","AT","COMMA"},{"POUND","ASTERISK","SEMICOLON","HOME","RSHIFT","EQUAL","ARROWUP","SLASH"},{"1","ARROWLEFT","CTRL","2","SPACE","COMMODORE","Q","RUNSTOP"}};
static void die(const char*m,const char*a){fprintf(stderr,"u64: %s %s\n",m,a?a:"");exit(1);}
static void loadinput(const char*fn){FILE*f=fopen(fn,"r");if(!f)die("cannot open",fn);char l[1024];inp=calloc(65536,sizeof*inp);
  while(fgets(l,sizeof l,f)){char*h=strchr(l,'#');if(h)*h=0;int n=0,fr;if(sscanf(l,"%d%n",&fr,&n)!=1)continue;if(ni>=65536)die("too many input lines",0);
    Inp*i=&inp[ni++];i->f=fr;memset(i->k,255,8);i->j1=i->j2=0xff;
    for(char*t=strtok(l+n,"+ \t\r\n");t;t=strtok(0,"+ \t\r\n")){u8*j=&i->j2;if(!strncasecmp(t,"j1:",3)){j=&i->j1;t+=3;}
      if(!strcasecmp(t,"up"))*j&=~1;else if(!strcasecmp(t,"down"))*j&=~2;else if(!strcasecmp(t,"left"))*j&=~4;else if(!strcasecmp(t,"right"))*j&=~8;else if(!strcasecmp(t,"fire"))*j&=~16;
      else if(!strncasecmp(t,"key:",4)){int ok=0;for(int c=0;c<8;c++)for(int r=0;r<8;r++)if(!strcasecmp(knames[c][r],t+4)){i->k[c]&=~(1<<r);ok=1;}if(!ok)die("unknown key",t);}
      else if(strcasecmp(t,"none")&&strcmp(t,"-"))die("unknown input token",t);}}
  fclose(f);}
static void shot(int f){char n[1024];snprintf(n,sizeof n,"%s_%d.ppm",prefix,f);FILE*o=fopen(n,"wb");if(!o)die("cannot write",n);fprintf(o,"P6\n384 272\n255\n");static u8 b[272*384*3];u8*p=b;
  for(int i=0;i<272*384;i++){u32 c=pal[fb[0][i]];*p++=c>>16;*p++=c>>8;*p++=c;}fwrite(b,1,sizeof b,o);fclose(o);}
static void dump(Dump*d){printf("mem %s%04X frame %d:",d->kind==1?"reu:":d->kind==2?"col:":"",d->a,d->f);for(int i=0;i<d->n;i++){int a=d->a+i;u8 v=d->kind==1?(REU?REU[a&0xffffff]:0):d->kind==2?COL[a&1023]:d->kind==3?vic[a&63]:R[a&65535];if(i%16==0)printf("\n%06X",a);printf(" %02X",v);}printf("\n");}
static void applyframe(void){while(ii<ni&&inp[ii].f<=frame){memcpy(keym,inp[ii].k,8);joy1=inp[ii].j1;joy2=inp[ii].j2;ii++;}
  for(int i=0;i<npk;i++)if(pokes[i].f==frame){if(pokes[i].a<2)wrraw(pokes[i].a,pokes[i].v);else R[pokes[i].a]=pokes[i].v;}}
static void framehook(void){static int tc;if(++tc==5){tc=0;Cia*c[2]={&c1,&c2};for(int i=0;i<2;i++){u8*t=c[i]->tod;if(++t[0]>9){t[0]=0;if((++t[1]&15)>9)t[1]+=6;if(t[1]>=0x60){t[1]=0;if((++t[2]&15)>9)t[2]+=6;if(t[2]>=0x60)t[2]=0;}}}}
  sidrun();if(frame<0)return;
  if(frame<frames&&(shotf[frame]||(every&&frame>=estart&&(frame-estart)%every==0)))shot(frame);
  for(int i=0;i<nd;i++)if(dumps[i].f==frame)dump(&dumps[i]);
  if(prof&&frame<frames){fbusy[frame]=(u32)((312*63*3360LL-pfidle)/3360);pfidle=0;}
  frame++;if(frame>=frames){quit=1;return;}applyframe();}
static void hook_run(void){if(PC==0xa871||PC==0xe12a){pchook=0;frame=0;plast=now();applyframe();}}
static void hook_boot(void){static int once;if(PC!=0xe5cd||once++<20)return;int a=prg[0]|prg[1]<<8;memcpy(R+a,prg+2,prgn-2);int e=a+prgn-2;char k[16];
  if(a==0x0801){R[0x2d]=R[0x2f]=R[0x31]=R[0xae]=e;R[0x2e]=R[0x30]=R[0x32]=R[0xaf]=e>>8;strcpy(k,"RUN\r");}else snprintf(k,sizeof k,"SYS%d\r",a);
  memcpy(R+0x277,k,strlen(k));R[0xc6]=strlen(k);pchook=hook_run;}
static void rom(const char*dir,const char*n,u8*p,int l){char b[2048];const char*e=getenv("C64_ROMS");const char*d[3]={e?e:dir,dir,"roms"};for(int i=0;i<3;i++){snprintf(b,sizeof b,"%s/%s",d[i],n);FILE*f=fopen(b,"rb");if(f){if(fread(p,1,l,f)!=(size_t)l)die("short ROM",b);fclose(f);return;}}die("ROM not found",n);}
static void le(FILE*f,u32 v,int n){while(n--){fputc(v&255,f);v>>=8;}}
static void wavhdr(void){rewind(wav);fwrite("RIFF",1,4,wav);le(wav,36+wavn*4,4);fwrite("WAVEfmt ",1,8,wav);le(wav,16,4);le(wav,1,2);le(wav,2,2);le(wav,48000,4);le(wav,192000,4);le(wav,4,2);le(wav,16,2);fwrite("data",1,4,wav);le(wav,wavn*4,4);}
static void loadlabels(const char*fn){FILE*f=fopen(fn,"r");if(!f)die("cannot open",fn);lname=calloc(8193,48);lab=calloc(65536,2);char l[512];unsigned a;char n[256];
  strcpy(lname[0],"(before first label)");nlab=1;while(fgets(l,sizeof l,f)&&nlab<8192)if(sscanf(l,"al %*[C:]%x .%255s",&a,n)==2||sscanf(l,"al %x .%255s",&a,n)==2){if(a>65535||a<0x200||n[0]=='@'||!strncmp(n,"__",2))continue;laddr[nlab]=a;snprintf(lname[nlab],48,"%s",n);if(!strcmp(n,"idle"))idlelab=nlab;nlab++;}
  fclose(f);u16*at=calloc(65536,2);for(int i=1;i<nlab;i++)if(!at[laddr[i]]||i==idlelab)at[laddr[i]]=i;int c=0;for(int i=0;i<65536;i++){if(at[i])c=at[i];lab[i]=c;}free(at);ltime=calloc(nlab,8);prof=1;}
static void profout(void){int*o=malloc(nlab*sizeof(int));i64 tot=0;for(int i=0;i<nlab;i++){o[i]=i;tot+=ltime[i];}qsort(o,nlab,sizeof(int),lcmp);
  int nf=frame>0?frame:1;printf("PROFILE %d frames; 1 MHz cycles per frame (of 19656), share, label\n",nf);
  for(int i=0;i<nlab&&i<50&&ltime[o[i]];i++)printf("%9.1f %5.1f%% $%04X %s\n",ltime[o[i]]/3360.0/nf,100.0*ltime[o[i]]/(tot?tot:1),laddr[o[i]],lname[o[i]]);
  if(idlelab<0){printf("no label named 'idle'\n");return;}double s=0;int mx=0,over=0;for(int i=0;i<nf&&i<frames;i++){s+=fbusy[i];if(fbusy[i]>fbusy[mx])mx=i;if(fbusy[i]>=19600)over++;}
  printf("BUSY (outside idle) per frame: avg %.0f max %u (frame %d) of 19656; frames without idle: %d\n",s/nf,fbusy[mx],mx,over);}
int main(int n,char**v){
  if(n<3){fprintf(stderr,"usage: u64 game.prg FRAMES [-i input.txt] [-w out.wav] [-s f1,f2] [-e every start] [-o prefix] [-m [reu:|col:|vic:]hexaddr:len@frame] [-poke frame:addr=val,...] [-prof labels.lbl] [-sid regs.txt] [-noreu] [-brk]\n");return 1;}
  FILE*f=fopen(v[1],"rb");if(!f)die("cannot open",v[1]);prgn=fread(prg,1,sizeof prg,f);fclose(f);if(prgn<3||(prg[0]|prg[1]<<8)+prgn-2>65536)die("bad PRG",v[1]);
  frames=atoi(v[2]);if(frames<1)die("bad frame count",v[2]);shotf=calloc(frames+1,1);fbusy=calloc(frames+1,4);
#define ARG (i+1<n?v[++i]:(die("missing value for",v[i]),""))
  for(int i=3;i<n;i++){char*o=v[i];
    if(!strcmp(o,"-i"))loadinput(ARG);
    else if(!strcmp(o,"-w")){char*a=ARG;wav=fopen(a,"wb");if(!wav)die("cannot write",a);wavhdr();}
    else if(!strcmp(o,"-s")){char*a=ARG;for(char*t=strtok(a,",");t;t=strtok(0,",")){int k=atoi(t);if(k>=0&&k<frames)shotf[k]=1;else fprintf(stderr,"WARN screenshot frame %d is outside 0..%d\n",k,frames-1);}}
    else if(!strcmp(o,"-e")){every=atoi(ARG);estart=atoi(ARG);}
    else if(!strcmp(o,"-o"))prefix=ARG;
    else if(!strcmp(o,"-m")){char*a=ARG;Dump*d=&dumps[nd++];if(nd>4095)die("too many -m",0);d->kind=0;if(!strncmp(a,"reu:",4))d->kind=1;else if(!strncmp(a,"col:",4))d->kind=2;else if(!strncmp(a,"vic:",4))d->kind=3;if(d->kind)a+=4;if(sscanf(a,"%x:%d@%d",&d->a,&d->n,&d->f)!=3)die("bad -m",a);if(d->f>=frames)fprintf(stderr,"WARN -m frame %d is never reached\n",d->f);}
    else if(!strcmp(o,"-poke")){char*a=ARG;int fr,c=0;if(sscanf(a,"%d:%n",&fr,&c)!=1||!c)die("bad -poke",a);for(char*t=strtok(a+c,",");t;t=strtok(0,",")){Poke*p=&pokes[npk++];if(npk>4095)die("too many pokes",0);p->f=fr;if(sscanf(t,"%x=%x",&p->a,&p->v)!=2)die("bad -poke",t);p->a&=65535;}}
    else if(!strcmp(o,"-prof"))loadlabels(ARG);
    else if(!strcmp(o,"-sid")){char*a=ARG;sidlog=fopen(a,"w");if(!sidlog)die("cannot write",a);}
    else if(!strcmp(o,"-noreu"))noreu=1;else if(!strcmp(o,"-reu")){xreu=v[++i];}else if(!strcmp(o,"-brk"))allowbrk=1;else die("unknown option",o);}
  char ex[1024]={0},dir[1100];if(readlink("/proc/self/exe",ex,1000)<0)ex[0]=0;char*sl=strrchr(ex,'/');if(sl)*sl=0;snprintf(dir,sizeof dir,"%s/../roms",ex);
  rom(dir,"basic-901226-01.bin",BAS,8192);rom(dir,"kernal-901227-03.bin",KER,8192);rom(dir,"chargen-901225-01.bin",CHR,4096);
  if(!noreu)REU=calloc(1,1<<24);if(xreu){char fn[256];unsigned ad;sscanf(xreu,"%[^:]:%x",fn,&ad);FILE*z=fopen(fn,"rb");if(!z)die("reu",fn);fread(REU+ad,1,(1<<24)-ad,z);fclose(z);}
  for(int i=0;i<65536;i++)R[i]=(i&64)?255:0;memset(keym,255,8);
  for(int k=0;k<2;k++)for(int i=0;i<3;i++){Voice*w=&sid[k].v[i];w->st=2;w->hold=1;w->expp=1;w->sh=0x7ffff8;w->per=9;}
  sidfilt(&sid[0]);sidfilt(&sid[1]);c1.la=c1.lb=c2.la=c2.lb=c1.ta=c1.tb=c2.ta=c2.tb=0xffff;ciawr(&c2,0,0);
  pdir=0;pdat=0x37;memmap();PC=KER[0x1ffc]|KER[0x1ffd]<<8;pchook=hook_boot;
  cpu();
  sidrun();if(wav){wavhdr();fclose(wav);}if(sidlog)fclose(sidlog);if(prof)profout();
  return exitcode;}
