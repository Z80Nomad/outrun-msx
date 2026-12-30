# scelta della musica = cruscotto con l'autoradio (dalla HD, start_hd/scelta2.py) -> radio_0..2.npy (212x256x3), radio_vuoto.npy
import sys,os,numpy as np
sys.path[:0]=['./v9_hd/start_hd','./v9_hd'];os.chdir('./v9_hd')
import scelta2 as S,prova as P,mano3d,radio_hd as A
from PIL import Image
sys.path.insert(0,'./msx2p/g15')
M,pt=mano3d.fai();F=S.abitacolo(np.array(P.scr('sc_1_m1')))
C=((0,'MAGICAL SOUND SHOWER','91.8'),(1,'PASSING BREEZE','74.6'),(2,'SPLASH WAVE','80.3'))
D='./radio/'
np.save(D+'fondo.npy',F)
for k in range(3): np.save(D+'radio_%d.npy'%k,S.quadro(F,M,pt,*C[k],8,S.RX+59+30*k,S.RY+42,True))
G=S.con_radio(F,0,C[0][1],C[0][2],8,False);np.save(D+'senza_mano.npy',G)
Image.fromarray(np.concatenate([np.load(D+'radio_%d.npy'%k) for k in range(3)]+[G],1)).save('./tmp/z.png')
