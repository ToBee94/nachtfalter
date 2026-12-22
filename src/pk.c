#include <stdio.h>
#include <stdlib.h>
#include <string.h>
static unsigned char d[70000];int main(){int n=fread(d,1,70000,stdin);int*L=calloc(n+1,4),*O=calloc(n+1,4),*c=calloc(n+2,4),*w=calloc(n+1,4);
for(int i=1;i<n;i++)for(int j=i-1;j>=0;j--){if(d[j]!=d[i])continue;int l=0;while(l<130&&i+l<n&&d[j+l]==d[i+l])l++;if(l>L[i]){L[i]=l;O[i]=i-j;if(l==130)break;}}
/* Kosten*127, Literalkopf anteilig */
for(int i=n-1;i>=0;i--){c[i]=c[i+1]+128;w[i]=1;for(int l=3;l<=L[i];l++)if(c[i+l]+3*127+20<c[i]){c[i]=c[i+l]+3*127+20;w[i]=l;}}
unsigned char q[127];int k=0;
#define FL if(k){putchar(k);fwrite(q,1,k,stdout);k=0;}
for(int i=0;i<n;){if(w[i]==1){q[k++]=d[i++];if(k==127)FL}else{FL putchar(128+w[i]-3);putchar(O[i]&255);putchar(O[i]>>8);i+=w[i];}}FL putchar(0);}
