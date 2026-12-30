# timbri SCC, inviluppi e volumi ricavati dalla registrazione dei 15 strumenti dell'OPLL (strumenti_fm.wav, fatta con ins.tcl)
import numpy as np,scipy.io.wavfile as w
from scipy.optimize import differential_evolution as DE
r,a=w.read('strumenti_fm.wav');a=a.astype(float);a=a.mean(1) if a.ndim>1 else a
f0=(0x120)*2**4*49716/2**19
def una(i):
    t0=(i-1)*3.0+.4;x=a[int(t0*r):int((t0+2.6)*r)]
    e=np.array([np.sqrt((x[int(k*r/60):int((k+1)*r/60)]**2).mean()) for k in range(95)])
    y=x[int(.04*r):int(.3*r)];n=np.arange(len(y));h=np.hanning(len(y));C=[]
    fs=min(np.linspace(f0*.992,f0*1.008,41),key=lambda f:-sum(abs((y*h*np.exp(-2j*np.pi*f*q*n/r)).sum()) for q in range(1,6)))
    for q in range(1,13):
        # ampiezza: massimo vicino (il vibrato allarga le righe)
        am=max(abs((y*h*np.exp(-2j*np.pi*fs*q*(1+d)*n/r)).sum()) for d in np.linspace(-.008,.008,17))
        ph=np.angle((y*h*np.exp(-2j*np.pi*fs*q*n/r)).sum());C.append(am*np.exp(1j*ph))
    F=np.zeros(17,complex);F[1:13]=C;W=np.fft.irfft(F,32);W-=W.mean();p=W/abs(W).max();o=np.round(p*120).astype(int)
    return o,e,np.sqrt((p**2).mean())
P={};lv={}
for i in range(1,16): P[i]=una(i)
# volume a cui corrisponde il 15 dell'SCC: il piu' forte
rif=max(P[i][1].max()/P[i][2] for i in P)
o=['; generato da tab.py','ONDE:'];righe=[]
for i in range(16):
    o.append('        db '+','.join(str(int(x)&255) for x in P[i or 7][0]))
rng=np.random.default_rng(1)
for i in range(16):
    on,e,rm=P[i or 7];d=-20*np.log10(np.maximum(e/rm/rif,1e-3));d=np.minimum(d,60)
    base=float(np.percentile(d[:40],3));k0=int(np.argmax(d<base+1.5)) if (d<base+1.5).any() else 0;k0=min(k0,8)
    if (i or 7)==7: k0=0;base=2.0
    def mod(p):
        dec,sl,su=p;v=[];x=base;fase=1
        for k in range(95-k0):
            v.append(x)
            if fase==1:
                x+=dec
                if x>=base+sl: x=base+sl;fase=3
            else: x+=su
        return np.array(v)
    q=d[k0:]
    err=lambda p:(np.abs(mod(p)-q)*np.exp(-np.arange(len(q))/40)).sum()
    s=DE(err,[(0.02,8),(0,40),(0,1.5)],seed=1,maxiter=120,popsize=12,tol=1e-6).x;dec,sl,su=s
    if su<.02: su=0
    a0=int(min(40,round(min(d[0],base+24)))) if k0>0 else int(round(base));a1=max(1,int(round((a0-base)/max(1,k0)*2))) if k0>0 else 0
    f=2 if False else (1 if i in (1,2,4,5,6,7,8,9,10,12,15) else 0)
    if (i or 7) in (2,3,8,14,11,13): f&=~1
    righe.append('        db %d,%d\n        dw %d\n        db %d\n        dw %d,%d\n        db %d,%d,0'%(a0,a1,round(dec*512),min(59,round(base+sl)),round(su*512),1946,f,round(base)))
    print(i,'base %.1f k0 %d dec %.2f sl %.1f su %.3f err %.1f'%(base,k0,dec,sl,su,err(s)/40),'rms',round(rm,2))
o.append('; strumento (12 byte): inizio attacco dB, dB per passo; decadimento 8.8; tenuta dB; calo in tenuta, rilascio 8.8; bandiere (1 vibrato, 2 meta\' frequenza); dB al massimo');o.append('STRU:');o+=righe
o.append('VSCC:   db '+','.join(str(min(15,int(round(15*10**(-(q_-1)/20)))) if q_<60 else 0) for q_ in range(100)))
o.append('VPSG:   db '+','.join(str(max(0,min(14,15-int(round(q_/2.6))))) for q_ in range(100)))
o.append('PERI:   dw '+','.join(str(min(65535,int(round(1179648/max(f_,1))))) for f_ in range(512)))
o.append('VIB:    db 0,1,1,1,0,0,3,3,3')
open('tab.inc','w').write('\n'.join(o)+'\n')
