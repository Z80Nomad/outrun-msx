# viste della Ferrari per il testacoda: 7 angoli, al massimo 35 caratteri diversi
import sys,os,numpy as np
sys.path.insert(0,'./msx1')
from PIL import Image
def viste(B):
    d=os.getcwd();os.chdir('./v9_solo');sys.path.insert(0,'./v9_solo');import giro3d,profilo,ferrari
    q=[profilo.obliqua(47),profilo.vista(1),giro3d.vista(135),giro3d.vista(180),giro3d.vista(225),profilo.vista(-1),profilo.obliqua(45)[:,::-1]];os.chdir(d)
    M={3:14,4:14,5:15,10:11,11:8,12:6,13:1,14:9};out=[]
    RGB=np.zeros((16,4),np.uint8)
    for i,c in ferrari.RGB.items(): RGB[i]=(*[int(v) for v in c],255)
    for a in q:
        a=np.asarray(a);ys=np.flatnonzero(a.any(1));xs=np.flatnonzero(a.any(0));a=a[ys[0]:ys[-1]+1,xs[0]:xs[-1]+1];f=min(1.,86/a.shape[1]);h,w=round(a.shape[0]*f),round(a.shape[1]*f)
        # riduzione a maggioranza, il nero dei contorni pesa di piu'
        o=np.zeros((h,w),np.uint8)
        for y in range(h):
            for x in range(w):
                b=a[int(y/f):max(int(y/f)+1,int((y+1)/f)),int(x/f):max(int(x/f)+1,int((x+1)/f))].ravel();n=np.bincount(b,minlength=16).astype(float);n[13]*=.9;o[y,x]=n.argmax()
        I=np.full((40,256),14,np.uint8);x0=128-w//2;s=np.vectorize(lambda v:M.get(v,0))(o);R=I[40-h:40,x0:x0+w];R[s>0]=s[s>0];out.append(B.celle(I))
    return out
if __name__=='__main__':
    d=os.getcwd();os.chdir('./msx1');import bozza as B;os.chdir(d);V=viste(B);Image.fromarray(B.RT[np.concatenate([np.concatenate([v[:,72:184] for v in V[:4]],1),np.concatenate([v[:,72:184] for v in V[4:]]+[V[0][:,72:184]],1)])].astype(np.uint8)).resize((1344,240),0).save('./tmp/m1/spin.png')
