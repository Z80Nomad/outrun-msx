import sys;sys.path.insert(0,'.');sys.path.insert(0,'./msx2')
from arr import *;from suona import *;import psg_enc,subprocess
n,k0,L,P=S[0];a=psg_enc.psg(n,k0,L+P);b=pacca(arr(n,k0,L+P));xa=suona(a);xb=suona(b)
print(len(a),len(b),'rms',xa.std(),xb.std(),'pic',abs(xa).max(),abs(xb).max());np.save('./tmp/xa.npy',xa);np.save('./tmp/xb.npy',xb)
# note riconosciute: croma del suono contro spartito
from scipy.signal import stft
o,_=note(n,k0,L+P)
for nome,x in(('prima',xa),('dopo',xb)):
    f,t,Z=stft(x,44100,nperseg=8192,noverlap=8192-2940);Z=abs(Z);sel=(f>100)&(f<2500);pc=np.round(69+12*np.log2(f[sel]/440)).astype(int)%12
    C=np.stack([Z[sel][pc==i].sum(0) for i in range(12)],1);D=np.zeros_like(C)
    for i,tt in enumerate(t):
        k=min(len(o)-1,int(tt*FPS))
        for v in range(6):
            if o[k][0][v][0] is not None:D[i,round(o[k][0][v][0])%12]+=1
    ok=D.sum(1)>0;c=(C*D).sum(1)/(np.linalg.norm(C,axis=1)*np.linalg.norm(D,axis=1)+1e-9);S_=abs(np.fft.rfft(x))**2;ff=np.fft.rfftfreq(len(x),1/44100);tot=S_.sum()
    print(nome,'croma %.3f'%c[ok].mean(),'bande <150 %.2f 150-600 %.2f 600-3k %.2f >3k %.2f'%tuple(S_[(ff>=u)&(ff<w)].sum()/tot for u,w in((0,150),(150,600),(600,3000),(3000,22050))))
s=lambda x,i,j:x[int(i/FPS*44100):int(j/FPS*44100)]
i,j=1792,4032;sf=np.linspace(0,1,8000)
def taglio(x):
    y=s(x,i,j).copy();y[-22050:]*=np.linspace(1,0,22050);return y/x.std()*.13
y=np.concatenate([taglio(xa),np.zeros(44100),taglio(xb)]);print('picco',abs(y).max());wav('./tmp/pd.wav',np.tanh(y*1.0) if abs(y).max()>1 else y,1.0)
z=xb/xb.std()*.13;z=z[:int((L-k0+P)/FPS*44100)];z[-88200:]*=np.linspace(1,0,88200);wav('./tmp/tutta.wav',z,1.0)
