# i 15 paesaggi della versione HD (piani.py, disegni nostri) portati a 512x84 per SCREEN 12
import sys,os,numpy as np
sys.path.insert(0,'./v9_hd');os.chdir('./v9_hd')
from PIL import Image,ImageFilter
G='./msx2p/g15/'
def uno(t):
    f=G+'pan_%d.npy'%t
    if os.path.exists(f): return np.load(f)
    import piani
    c,(m,mm),(fr,fm)=piani.strati(t);a=np.asarray(c).astype(float)[...,:3].copy();a[mm]=np.asarray(m)[mm][...,:3];a[fm]=np.asarray(fr)[fm][...,:3];np.save(f,np.clip(a,0,255).astype(np.uint8));return np.load(f)
if __name__=='__main__':
    q=[]
    for t in range(1,16):
        a=uno(t);print(t,a.shape);q.append(a)
    h=q[0].shape[0];O=np.zeros((5*(h+4),3*516,3),np.uint8)
    for i,a in enumerate(q): r,c=divmod(i,3);O[r*(h+4):r*(h+4)+h,c*516:c*516+512]=a
    Image.fromarray(O).save('./tmp/m2p/pan.png')
