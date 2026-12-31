import sys;sys.path.insert(0,'.');sys.path.insert(0,'./msx2')
from arr import *;from suona import *;import psg_enc
from scipy.signal import stft
def croma(x,o,vv=range(6)):
    f,t,Z=stft(x,44100,nperseg=8192,noverlap=8192-2940);Z=abs(Z);sel=(f>75)&(f<2500);pc=np.round(69+12*np.log2(f[sel]/440)).astype(int)%12
    C=np.stack([Z[sel][pc==i].sum(0) for i in range(12)],1);D=np.zeros_like(C)
    for i,tt in enumerate(t):
        k=min(len(o)-1,int(tt*FPS))
        for v in vv:
            if o[k][0][v][0] is not None:D[i,round(o[k][0][v][0])%12]+=1
    ok=D.sum(1)>0;return ((C*D).sum(1)/(np.linalg.norm(C,axis=1)*np.linalg.norm(D,axis=1)+1e-9))[ok].mean()
if __name__=='__main__':
    n,k0,L,P=S[0];o,_=note(n,k0,k0+6000);R=arr(n,k0,k0+6000);a=psg_enc.psg(n,k0,k0+6000)
    Z=(0,0)
    def solo(q,dr=True): return [((A if 'A' in q else Z),(B if 'B' in q else Z),(C if 'C' in q else Z),no,t,(n_ if dr else 0)) for A,B,C,no,t,n_ in R]
    va=lambda q:[bytes([x[0] if 'A' in q else 0,x[1] if 'A' in q else 0,x[2] if 'B' in q else 0,x[3] if 'B' in q else 0,x[4] if 'C' in q else 0,x[5] if 'C' in q else 0,x[6]]) for x in a]
    for q,vv in (('ABC',range(6)),('A',(0,4)),('B',(1,)),('C',(2,3,5))):
        print(q,'prima %.3f'%croma(suona(va(q)),o,vv),'dopo %.3f'%croma(suona(pacca(solo(q))),o,vv),'senza rumore %.3f'%croma(suona(pacca(solo(q,False))),o,vv))
