// lz ENTRATA USCITA SFASO : pacco a gettoni interi, finestra 4096. 00-3F letterali n+1; 40-7F copia n+3 dist 1 byte (+1); 80-BF copia n+3 dist 2 byte; C0-FC copia n+3 dist 256; FE fine; FF banco dopo
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
static unsigned char b[1<<20],o[1<<20];static int n,co[1<<20],tip[1<<20],le[1<<20],di[1<<20];
int main(int c,char**v){FILE*f=fopen(v[1],"rb");n=fread(b,1,sizeof b,f);fclose(f);int off=c>3?atoi(v[3]):0;
 static int head[65536],prev[1<<20];static int bl[2][1<<20],bd[1<<20];memset(head,-1,sizeof head);
 static int m1[1<<20],d1[1<<20],m2[1<<20],d2[1<<20],m3[1<<20];
 for(int i=0;i<n;i++){m1[i]=m2[i]=m3[i]=0;if(i+2<n){int h=(b[i]|b[i+1]<<8)*40503u>>0&65535;h=(h^b[i+2]*2654)&65535;
   for(int p=head[h],k=0;p>=0&&i-p<=4000&&k<2000;p=prev[p],k++){int l=0;while(l<66&&i+l<n&&b[p+l]==b[i+l])l++;int d=i-p;if(d<=256&&l>m1[i]){m1[i]=l;d1[i]=d;}if(l>m2[i]){m2[i]=l;d2[i]=d;}if(m1[i]==66)break;}
   prev[i]=head[h];head[h]=i;}
   if(i>=256){int l=0;while(l<63&&i+l<n&&b[i-256+l]==b[i+l])l++;m3[i]=l;}}
 // costo minimo da i in fondo; letterali: 1 byte ogni 64 -> si approssima con costo di apertura
 static int cl[1<<20],cm[1<<20];co[n]=0;cl[n]=1<<29;static int nl[1<<20];
 for(int i=n-1;i>=0;i--){int q=1<<30;
   for(int l=3;l<=m1[i];l++)if(2+co[i+l]<q){q=2+co[i+l];tip[i]=1;le[i]=l;di[i]=d1[i];}
   for(int l=3;l<=m2[i];l++)if(3+co[i+l]<q){q=3+co[i+l];tip[i]=2;le[i]=l;di[i]=d2[i];}
   for(int l=3;l<=m3[i];l++)if(1+co[i+l]<q){q=1+co[i+l];tip[i]=3;le[i]=l;}
   // letterali di lunghezza 1..64
   for(int l=1;l<=64&&i+l<=n;l++)if(1+l+co[i+l]<q){q=1+l+co[i+l];tip[i]=0;le[i]=l;}
   co[i]=q;}
 int w=0;
 #define SP(k) {int r=8192-((off+w)&8191);if(r<(k)+1){o[w++]=255;for(r--;r>0;r--)o[w++]=0;}}
 for(int i=0;i<n;){int l=le[i];if(tip[i]==0){int r=8192-((off+w)&8191);if(r<l+2&&r>=3){l=r-2;}else if(r<l+2)SP(l+1);o[w++]=l-1;memcpy(o+w,b+i,l);w+=l;}
  else if(tip[i]==1){SP(2);o[w++]=0x40|(l-3);o[w++]=di[i]-1;}else if(tip[i]==2){SP(3);o[w++]=0x80|(l-3);o[w++]=di[i];o[w++]=di[i]>>8;}else{SP(1);o[w++]=0xC0|(l-3);}i+=l;}
 SP(1);o[w++]=254;f=fopen(v[2],"wb");fwrite(o,1,w,f);fclose(f);printf("%d -> %d\n",n,w);}
