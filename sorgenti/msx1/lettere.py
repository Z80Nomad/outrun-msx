# un solo carattere per tutte le scritte: Press Start 2P (licenza OFL), 8x8; "alta" = le stesse righe allungate a 12
import numpy as np
from PIL import Image,ImageDraw,ImageFont
_F=ImageFont.truetype('./arco2/ps2p.ttf',8)
def ps(ch):
    im=Image.new('1',(8,8));ImageDraw.Draw(im).text((0,0),ch,font=_F,fill=1);return np.asarray(im).astype(int)
def alta(ch): return ps(ch)[[0,1,1,2,2,3,3,4,4,5,5,6]] if ch!=' ' else np.zeros((12,8),int)
def doppia(ch): return ps(ch)[[0,0,1,1,2,2,3,3,4,4,5,5,6,6]]
def riga(t,f=ps,n=1): return np.kron(np.concatenate([f(c) for c in t],1),np.ones((n,n),int))==1
def metti(I,t,cx,y,c,f=ps,n=1):
    m=riga(t,f,n);x=int(cx-m.shape[1]/2+.5);x=max(0,x);m=m[:I.shape[0]-y,:I.shape[1]-x];I[y:y+m.shape[0],x:x+m.shape[1]][m]=c
