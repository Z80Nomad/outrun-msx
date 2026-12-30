import numpy as np, itertools
from PIL import Image
v=open('vr_4.bin','rb').read();pal=v[16+0x20000:]
P=np.array([((pal[2*i]>>4&7)*36,(pal[2*i+1]&7)*36,(pal[2*i]&7)*36) for i in range(16)],float)
print([tuple(int(z) for z in p) for p in P])
m=v[16:]; print('colore strada 50h',m[0x7000+0x50*8:0x7000+0x50*8+8].hex() if 1 else'', m[0x5000+0x50*8:0x5000+0x50*8+8].hex())
def spr(d,i):
    g=np.zeros((16,16),int);c=d[384+16*i:400+16*i];pt=d[32*i:32*i+32]
    for l in range(16):
        w=pt[l]<<8|pt[16+l]
        for x in range(16):
            if w>>(15-x)&1:g[l,x]=c[l]&15
    return g,c
def posa(k):
    d=open('posa_%d.bin'%k,'rb').read();im=np.zeros((32,48),int)
    for r in range(2):
        for col in range(3):
            i=r*6+col*2;a,ca=spr(d,i);b,cb=spr(d,i+1)
            for l in range(16):
                for x in range(16):
                    A,B=a[l,x],b[l,x]
                    if A and B: q=(A|B) if cb[l]&0x40 else A
                    else: q=A or B
                    im[r*16+l,col*16+x]=q
    return im
def dist(a,b): d=P[a]-P[b]; return (d*d*[.3,.59,.11]).sum()
def tile(im,S):
    o=im.copy();err=0
    for l in range(32):
        for x in (16,24):
            s=[S if q==0 else q for q in im[l,x:x+8]]
            best=min(((sum(min(dist(q,a),dist(q,b)) for q in s),a,b) for a,b in itertools.combinations_with_replacement(range(5,16),2)))
            err+=best[0]
            o[l,x:x+8]=[best[1] if dist(q,best[1])<=dist(q,best[2]) else best[2] for q in s]
    return o,err
if __name__=='__main__':
    S=int(m[0x7000+0x50*8])&15 or 7
    rows=[]
    for k in (1,2,3,5,8):
        im=posa(k);o,e=tile(im,S);print(k,round(e), (im!=o)[:, 16:32].sum(), (im[:,16:32]==0).sum())
        rgb=lambda q:np.where((q==0)[...,None],P[S],P[q]).astype(np.uint8)
        rows.append(np.hstack([np.pad(rgb(im),((3,3),(4,4),(0,0)),constant_values=110),np.pad(rgb(o),((3,3),(4,4),(0,0)),constant_values=110)]))
    Image.fromarray(np.hstack(rows[:3]).astype(np.uint8)).resize((112*3*5,38*5),0).save('pose.png')
    Image.fromarray(np.hstack(rows[3:]).astype(np.uint8)).resize((112*2*5,38*5),0).save('pose2.png')
