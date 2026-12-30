# MSX2 15 tappe: strada a caratteri; le righe di schermo del bivio (0-4) hanno caratteri tutti loro, cosi' si aprono riscrivendo solo i disegni
import sys,numpy as np
sys.path.insert(0,'./msx2')
import strada2 as S
from strada2 import N,PP,hw,cella,RG2,RG4,RG10
sys.path.insert(0,'./msx2p/g15');import geom
def riga(i,d):
    """bordi su punti pari, uguali a coppie di righe: col centro che si muove di 2 punti non ci sono dentini"""
    h,he,hp,ht=geom.forma(i,2);ax=np.abs(d);r=np.zeros(d.shape,int);r[ax<he]=1;r[ax<h]=2;r[(ax>=hp)&(ax<hp+ht)]=3
    if i<5: r[ax<he]=2
    if i<1: r[:]=0
    return r
S.riga=riga;S.mem.clear()
TB=[max(0,min(127,a-64)) for a in range(256)]
Z=np.array([4400/(i+4.3) for i in range(N)]);A=1/128;R=32;NR=5;M0,M1=-9,9      # celle da M0 a M1-1
def gap(zs): g=(np.floor(np.maximum(0,hw*A*(Z-zs))/2+.5)*2).astype(int);return g[np.arange(N)//2*2]
def rigab(i,d,G):
    """riga con lo spartitraffico largo 2G in mezzo"""
    if G==0 or i<1: return riga(i,d)
    r=riga(i,np.where(d<0,d+G,d-G));b=np.abs(d)<G;r[b]=0
    k=min(G,max(2,round(hw[i]*.065)*2))
    if i>=5: r[b&(np.abs(d)>=G-k)]=1
    return r
tile={}
def norm(r,m): return S.tl(r,m)
def ncar(t): return tile.setdefault(t,len(tile))
vuoto=ncar(S.tl(14,-32) if False else S.tl(0,-32))
nomi=np.zeros((32,15,32),np.uint8);FB={}
for r in range(NR):
    for m in range(M0,M1): FB[r,m]=256-NR*(M1-M0)+r*(M1-M0)+m-M0
for r in range(15):
    for m in range(-32,32):
        n=FB[r,m] if (r,m) in FB else ncar(S.tl(r,m))
        j=np.arange(32);c=m+j;ok=(c>=0)&(c<32);nomi[j[ok],r,c[ok]]=n
if __name__=='__main__':
    print('comuni',len(tile),'del bivio',len(FB),'primo',min(FB.values()))
    mx=max(max((hw[i]*1.13+G+2) for i,G in enumerate(gap(z)[:32])) for z in range(1000,150,-20));print('mezza larghezza massima',mx,'celle',(M1*8))
