# i 15 paesaggi in SCREEN 5: righe 16-66 ferme (256 punti), righe 67-98 che scorrono (512 punti). 7 colori liberi + quelli degli oggetti
import sys,os,re,subprocess,json,numpy as np
from PIL import Image,ImageFilter
P2='./msx2p/g15/';Q='./msx2/g15/'
PP=list(map(int,open('./msx2p/perm.txt').read().split()));INV=[PP.index(i) for i in range(16)]
LIB=[1,2,3,4,7,9,15];FIS=[5,6,8,10,11,12,13,14];BY=67
def tav(T):
    """colori logici della tappa, dalla tavolozza della MSX2+ (PALT)"""
    t='%st%02d/'%(P2,T);b=open(t+'tappa.bin','rb').read();s=dict(re.findall(r'^(\w+)\s+EQU 0?([0-9A-F]+)H',open(t+'tappa.sym').read(),re.M));o=int(s['PALT'],16)-0xD800+0x1800
    C={}
    for i in range(16):
        a,g=b[o+2*i],b[o+2*i+1]
        if INV[i]: C[INV[i]]=(a>>4,g,a&15)
    return C
def lab(c):
    c=np.asarray(c,float)/255;y=c@[.299,.587,.114];return np.stack([y*1.6,(c[...,0]-y)*1.0,(c[...,2]-y)*.9],-1)
G8=np.array([[r,g,b] for r in range(8) for g in range(8) for b in range(8)])
B4=np.array([[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]])/16+1/32
def immagine(T):
    if T==1:
        src=open('./v9_hd/cielo12.py').read();d=os.getcwd();os.chdir('./v9_hd');sys.path.insert(0,'.')
        import cielo12 as K
        def dise(senza):
            q=re.sub(r"(?m)^    nubi\(\[",'    (lambda *a:None)([',src) if senza else src;g={'__name__':'x','__file__':K.__file__};exec(compile(q,'c','exec'),g)
            return g['disegna']().resize((512,200),Image.BOX).crop((0,58,512,187)).resize((512,100),Image.LANCZOS)
        L=[dise(0),dise(1)];os.chdir(d)
    else: L=[Image.fromarray(np.load(P2+'pan_%d.npy'%T)).crop((0,60,512,181)).resize((512,100),Image.LANCZOS)]*2
    r=[]
    for im in L: a=np.asarray(im).astype(float);l=np.asarray(im.filter(ImageFilter.GaussianBlur(.8))).astype(float);r.append(np.clip(a+(a-l)*.6,0,255))
    con,sen=r;y=np.arange(100)
    if T==1: f=np.clip((y-44)/14,0,1)[:,None,None];a=con*(1-f)+sen*f
    else: a=con
    # vicino al confine tra parte ferma e parte che scorre il cielo e' liscio
    med=np.median(a,1,keepdims=True);k=np.convolve(med[:,0,0],np.ones(1),'same')
    w=np.where(y<BY,np.clip((62-y)/12,0,1),np.clip((y-BY+1)/5,0,1))[:,None,None]
    lum=np.abs(a-med).sum(-1,keepdims=True)
    return a*w+med*(1-w)
def fai(T,vedi=False):
    C=tav(T);a=immagine(T);X=max(range(0,512,16),key=lambda x:np.roll(a,-x,1)[18:56,:256].std(1).sum());su=np.roll(a,-X,1)[16:BY,:256];gi=np.roll(a,-128,1)[BY:99]
    px=np.concatenate([su.reshape(-1,3),gi.reshape(-1,3)]);rn=np.random.default_rng(3);PL=lab(px[rn.choice(len(px),6000,False)]);TL=lab(G8*255/7);DM=((PL[:,None]-TL[None])**2).sum(-1)
    fx=[int(np.argmin(np.abs(G8-np.array(C[c])).sum(1))) for c in FIS];base=DM[:,fx].min(1);sc=[];e=lambda b:np.minimum(b[:,None],DM).sum(0)
    for _ in range(7): k=int(e(base).argmin());sc.append(k);base=np.minimum(base,DM[:,k])
    for _ in range(6):
        for j in range(7): sc[j]=int(e(DM[:,fx+[sc[q] for q in range(7) if q!=j]].min(1)).argmin())
    # ogni posto prende il colore libero piu' simile a quello di sotto: gli oggetti all'orizzonte cambiano poco
    from itertools import permutations
    co=np.array([[np.abs(G8[k]-np.array(C[c])).sum() for k in sc] for c in LIB]);best=min(permutations(range(7)),key=lambda p:sum(co[i,p[i]] for i in range(7)))
    CT=dict(C)
    for i,c in enumerate(LIB): CT[c]=tuple(int(v) for v in G8[sc[best[i]]])
    usa=LIB+FIS;U=lab(np.array([CT[c] for c in usa])*255/7);D2=((U[:,None]-U[None])**2).sum(-1);lut=np.array([PP[c] for c in usa],np.uint8)
    ii,jj=[z.ravel() for z in np.meshgrid(range(len(usa)),range(len(usa)),indexing='ij')];ok=D2[ii,jj]<=.10;ii,jj=ii[ok],jj[ok]
    def ret(a):
        h,w=a.shape[:2];p=lab(a).reshape(-1,3);o=np.zeros(len(p),int);t4=np.tile(B4,(h//4+1,w//4+1))[:h,:w].ravel()
        for s in range(0,len(p),8192):
            q=p[s:s+8192,None];v=(U[jj]-U[ii])[None];n=(v**2).sum(-1);t=np.where(n<1e-9,0,np.clip(((q-U[ii][None])*v).sum(-1)/np.maximum(n,1e-9),0,1));t=np.round(t*4)/4
            er=((U[ii][None]+v*t[...,None]-q)**2).sum(-1)+D2[ii,jj][None]*.05*((t!=0)&(t!=1));k=er.argmin(1);tt=t[np.arange(len(k)),k];o[s:s+8192]=np.where(tt>t4[s:s+8192],jj[k],ii[k])
        return lut[o].reshape(h,w)
    S,Gi=ret(su),ret(gi)
    # le ultime 4 righe si vedono mentre cambiano i 7 colori liberi: solo quelli che non cambiano
    F=np.array([i for i,c in enumerate(usa) if c in FIS]);q=((lab(gi[-4:])[:,:,None]-U[F][None,None])**2).sum(-1).argmin(-1);Gi[-4:]=lut[F[q]]
    if T==1: Gi[-4:]=PP[5]
    RR=np.array([CT.get(INV[i],(0,0,0)) for i in range(16)])*255/7
    if vedi:
        v=np.concatenate([np.full((16,512),PP[8]),np.concatenate([S,S],1),Gi]);return RR[v].astype(np.uint8)
    # nebbia per il cambio di tappa: il colore libero piu' diffuso vicino all'orizzonte
    z=np.concatenate([S[-14:].ravel(),Gi[:6].ravel()]);cn=np.bincount(z,minlength=16);h=max([PP[c] for c in LIB],key=lambda i:cn[i])
    return S,Gi,C,CT,h
if __name__=='__main__':
    from multiprocessing import Pool
    with Pool(2) as p: L=p.starmap(fai,[(t,True) for t in range(1,16)])
    O=np.zeros((8*103,1030,3),np.uint8)
    for i,v in enumerate(L): r,c=divmod(i,2);O[r*103:r*103+99,c*516:c*516+512]=v
    Image.fromarray(O).resize((2060,8*206),0).save('./tmp/m2p/cieli2.png')
