// sceglie l'ordine dei 16 colori perche' due sprite sovrapposti (OR) diano i colori che servono
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>
int N;unsigned char *S;float D[16][16];int P[16]; // P[colore logico]=indice vero
static float riga(const unsigned char*s,int*pa,int*pb){ // s: 16 colori logici, 0=vuoto
  int cn[16]={0},u[16],n=0;for(int i=0;i<16;i++)if(s[i]&&!cn[s[i]]++)u[n++]=s[i];else if(s[i]);
  memset(cn,0,sizeof cn);for(int i=0;i<16;i++)cn[s[i]]++;
  int inv[16];for(int i=0;i<16;i++)inv[P[i]]=i;float best=1e9;
  for(int a=1;a<16;a++)for(int b=a;b<16;b++){int c=a|b;float t=0;for(int k=0;k<n&&t<best;k++){int q=u[k];float d=D[q][inv[a]];float e=D[q][inv[b]];if(e<d)d=e;e=D[q][inv[c]];if(e<d)d=e;t+=d*cn[q];}
    if(t<best){best=t;*pa=a;*pb=b;}}
  return best;}
static float tot(){float t=0;int a,b;for(int i=0;i<N;i++)t+=riga(S+16*i,&a,&b);return t;}
int main(int c,char**v){FILE*f=fopen(v[1],"rb");fread(D,4,256,f);fseek(f,0,2);N=(ftell(f)-1024)/16;fseek(f,1024,0);S=malloc(N*16);fread(S,16,N,f);fclose(f);
  for(int i=0;i<16;i++)P[i]=i;srand(7);float e=tot(),be=e;int B[16];memcpy(B,P,64);fprintf(stderr,"righe %d inizio %f\n",N,e);
  int IT=atoi(v[2]);for(int k=0;k<IT;k++){float T=be*.02*(1-(float)k/IT)+1e-6;int i=1+rand()%15,j=1+rand()%15;if(i==j)continue;int t=P[i];P[i]=P[j];P[j]=t;float n=tot();
    if(n<e||exp((e-n)/T)>rand()/(float)RAND_MAX){e=n;if(e<be){be=e;memcpy(B,P,64);}}else{t=P[i];P[i]=P[j];P[j]=t;}}
  fprintf(stderr,"fine %f\n",be);for(int i=0;i<16;i++)printf("%d ",B[i]);puts("");}
