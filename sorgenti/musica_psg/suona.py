# sintesi del PSG dai 7 byte a quadro (AY/YM: 3,58 MHz/2)
import numpy as np
from scipy.signal import resample_poly,butter,sosfilt
CK=3579545/16;FPS=59.923
def suona(F,fps=FPS):
    N=len(F);b=np.frombuffer(b''.join(F),np.uint8).reshape(N,7).astype(int);bordi=np.round(np.arange(N+1)*CK/fps).astype(int);T=bordi[-1];q=np.repeat(np.arange(N),np.diff(bordi))
    V=np.where(np.arange(16)>0,2**((np.arange(16)-15)/2),0);out=np.zeros(T);ist=np.arange(T)
    no=np.maximum(1,b[:,6]&31);ph=np.floor(np.cumsum(1/(2*no))[-1]*0+np.cumsum(1/(2*no[q]))).astype(int);r=np.random.RandomState(1).randint(0,2,ph[-1]+2);ru=r[ph]
    for c in range(3):
        p=np.maximum(1,b[:,2*c]|(b[:,2*c+1]&15)<<8);v=b[:,2*c+1]>>4
        on=np.floor(np.cumsum(1.0/p[q])).astype(int)&1
        if c==2:
            tof=(b[:,6]>>7&1)[q];nof=(b[:,6]>>6&1)[q];on=(on|tof)&(ru|nof)
            # tutti e due spenti: livello fisso, come il chip vero
        out+=on*V[v][q]
    x=resample_poly(out,441,int(round(CK/100)))[:int(N/fps*44100)]
    x=sosfilt(butter(2,30,'hp',fs=44100,output='sos'),x);x=sosfilt(butter(1,11000,'lp',fs=44100,output='sos'),x);return x
def wav(f,x,g=None):
    import scipy.io.wavfile as w
    x=x*(g or .89/np.abs(x).max());w.write(f,44100,(np.clip(x,-1,1)*32767).astype(np.int16))
