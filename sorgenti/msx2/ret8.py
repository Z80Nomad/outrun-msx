# immagini a 256 colori fissi (SCREEN 8) con poca grana: errore diffuso nella luminosita', colori scelti per somiglianza
import numpy as np
LR=np.array([0,36,73,109,146,182,219,255.]);LB=np.array([0,73,146,255.])
PALT=np.array([[LR[(i>>2)&7],LR[i>>5],LB[i&3]] for i in range(256)])
def yc(c): c=np.asarray(c,float);y=c@[.299,.587,.114];return np.stack([y,(c[...,0]-y)*.42,(c[...,2]-y)*.26],-1)
def cod8(a,forza=.8,scala=1.):
    a=np.asarray(a,float);h,w,_=a.shape;P=yc(PALT);o=np.zeros((h,w),np.uint8);E=np.zeros((h+2,w+2,3));A=yc(a)
    for y in range(h):
        R=range(w) if y%2==0 else range(w-1,-1,-1);d=1 if y%2==0 else -1
        for x in R:
            v=A[y,x]+E[y,x+1]*forza;k=int(((P-v)**2).sum(1).argmin());o[y,x]=k;e=v-P[k];e=np.clip(e,-40,40)
            E[y,x+1+d]+=e*7/16;E[y+1,x+1-d]+=e*3/16;E[y+1,x+1]+=e*5/16;E[y+1,x+1+d]+=e/16
    return o
if __name__=='__main__':
    import sys;sys.path.insert(0,'./msx2p/g15');import quadri as Q;from PIL import Image
    T,C,A=Q.titolo(),Q.classifica(),Q.arrivi()[0];R=[]
    v=lambda o:PALT[o].astype(np.uint8)
    for a in (T,C,A):
        B=np.array([[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]])/16-.47;t=np.tile(B,(53,64));f=lambda c,n,k:np.clip(np.round(a[...,c]*1.*n/255+t*k),0,n).astype(int)
        R.append(np.concatenate([v((f(1,7,.75)<<5|f(0,7,.75)<<2|f(2,3,.8)).astype(np.uint8)),v(cod8(a,.85)),v(cod8(a,.55))],1))
    Image.fromarray(np.concatenate(R)).resize((768*2,212*3*2),0).save('./tmp/m2/m.png')
