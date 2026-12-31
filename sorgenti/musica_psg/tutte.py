from mis import *;import zlib
O='/mnt/user-data/outputs/musica_psg/';import subprocess
T={0:('Passing',1548,3700),1:('Splash',1748,3700)}
for n,k0,L,P in S[1:]:
    if (L-k0)%2:L+=1
    o,_=note(n,k0,L+P);a=psg_enc.psg(n,k0,L+P);b=pacca(arr(n,k0,L+P));xa=suona(a);xb=suona(b)
    q=np.array([[x[1]>>4,x[3]>>4,x[5]>>4] for x in b]);v=np.array([[x[1]>>4,x[3]>>4,x[5]>>4] for x in a])
    print(T[n][0],'croma %.3f -> %.3f'%(croma(xa,o),croma(xb,o)),'rms %.2f -> %.2f'%(xa.std(),xb.std()),'muti',(v==0).mean(0).round(2),(q==0).mean(0).round(2),'zip',len(zlib.compress(b''.join(a),9)),len(zlib.compress(b''.join(b),9)))
    i,j=T[n][1:];c=lambda x:x[int(i/FPS*44100):int(j/FPS*44100)]/x.std()*.13
    def f(x):
        y=c(x).copy();y[-22050:]*=np.linspace(1,0,22050);return y
    y=np.concatenate([f(xa),np.zeros(44100),f(xb)]);print('  dopo a',(j-i)/FPS+1,'picco',abs(y).max());wav('./tmp/y.wav',np.tanh(y) if abs(y).max()>1 else y,1.0)
    subprocess.run(['ffmpeg','-v','error','-y','-i','./tmp/y.wav','-b:a','192k',O+T[n][0]+'_PSG_prima_e_dopo.mp3'],check=True)
