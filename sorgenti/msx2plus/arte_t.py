import sys,subprocess,numpy as np
sys.path.insert(0,'./v9_hd');import os;os.chdir('./v9_hd')
import arte,ferrari
from PIL import Image
Q='./msx2p/';T=int(os.environ.get('T','1'));OUT=Q+'g15/t%02d/'%T;os.makedirs(OUT,exist_ok=True);OUT0=Q+'g15/'
sys.path.insert(0,Q+'g15');import cieli
import oggetti as _G
SCELTA={1:('P',2),2:(0,1),3:(0,2),4:(2,0),5:(0,1),6:(0,1),7:(1,2),8:(0,2),9:(0,2),10:('P',0),11:(2,1),12:(0,1),13:(0,1),14:(2,1),15:(0,2)}
TER={1:((246,226,196),(232,206,170)),2:((150,180,84),(134,164,72)),3:((226,186,122),(212,170,106)),4:((242,210,154),(228,192,134)),5:((118,190,86),(100,172,74)),6:((140,186,96),(122,168,82)),7:((224,186,138),(208,170,122)),8:((112,84,70),(98,72,60)),9:((216,170,74),(200,152,60)),10:((238,206,156),(224,190,140)),11:((178,178,96),(162,164,84)),12:((204,130,82),(188,114,70)),13:((206,190,150),(192,174,134)),14:((112,162,108),(98,146,96)),15:((196,160,108),(180,144,96))}
# colori logici: 0 vuoto. terne 0-7
C={1:(7,6,5),2:(6,5,4),3:(4,4,4),4:(3,3,4),5:(7,7,7),6:(7,1,1),7:(4,0,1),8:(1,1,2),9:(7,4,3),10:(7,6,2),11:(4,6,1),12:(1,4,1),13:(0,2,1),14:(4,2,1),15:(5,5,6)}
def terna(c): return tuple(int(round(min(255,max(0,v))*7/255)) for v in c)
if T!=1:
    a,b=TER[T]
    def vicina(c,no=(),k=3.):
        """la terna 0-7 piu' vicina a c per chiarezza e soprattutto per tinta"""
        c=np.array(c,float);best=(9e9,)
        for r in range(8):
            for g in range(8):
                for b_ in range(8):
                    if (r,g,b_) in no: continue
                    q=np.array((r,g,b_))*255/7;L=q@[.3,.59,.11];l=c@[.3,.59,.11];d=(L-l)**2+k*(((q-L)-(c-l)*max(.6,L/max(l,1)))**2).sum()
                    if d<best[0]: best=(d,(r,g,b_))
        return best[1]
    C[1]=vicina(a);p=np.array(C[1])*255/7;C[2]=vicina(p*.86,(C[1],),5.)
    if T in (4,7): C[3]=vicina(p*.74,(C[1],C[2]),5.);C[4]=vicina(np.array(C[3])*255/7*.88,(C[1],C[2],C[3]),5.)
    C.update({5:{2:(2,4,1)},7:{3:(4,3,3),4:(3,2,2)},12:{2:(4,2,1)},8:{2:(2,1,2)}}.get(T,{}))
C[4]=C[3]      # asfalto di un colore solo, come nel 1988: la velocita' la danno cordoli, terreno e trattini
_X=_G.SC[T][0]
def _img(q):
    if q=='P': return None
    im=_X[q][0].convert('RGBA');return im.crop(im.getbbox()),_X[q][1],_X[q][2]
IA,IB=[_img(q) for q in SCELTA[T]]
def _tinte():
    """le tre tinte 11-13 (chiara, media, scura) dai disegni di questa tappa"""
    if IA is None: return
    P=[]
    for q,p in ((IA,3),(IB,1)):
        a=np.asarray(q[0].resize((60,60),Image.BOX)).astype(float);v=a[a[...,3]>200][:,:3];P+=[v]*p
    P=np.concatenate(P);fis=np.array([C[k] for k in (5,6,7,8,10,14,15,9)])*255/7;d=((P[:,None]-fis[None])**2).sum(-1).min(1);P=P[d>900] if (d>900).sum()>200 else P
    l=P@[.3,.59,.11];c=np.array([P[(l>=np.percentile(l,a))&(l<=np.percentile(l,b))].mean(0) for a,b in ((70,96),(35,70),(4,35))]);c[2]*=.85
    for _ in range(12):
        k=((P[:,None]-c[None])**2).sum(-1).argmin(1);c=np.array([P[k==j].mean(0) if (k==j).any() else c[j] for j in range(3)])
    c=c[np.argsort(-(c@[.3,.59,.11]))];q=[terna(v) for v in c]
    for j in (1,2):
        while q[j] in q[:j] or q[j]==C[8]: q[j]=tuple(max(0,v-1) for v in q[j]);assert any(q[j])
    C[11],C[12],C[13]=q
_tinte();print('tappa',T,'colori',{k:C[k] for k in (1,2,3,4,11,12,13)})
RGB=np.zeros((16,3));
for i,c in C.items(): RGB[i]=np.array(c)*255/7
def sm(im,w,h,usa,s=.46,nit=.6): return arte.riduci(im,w,h,RGB,usa,s,nit)
# Ferrari: disegno grande catturato da ferrari.posa, ridotto a 48 punti
cat={};o_=arte.riduci
def spia(im,*a,**k): cat['im']=im.copy();return o_(im,*a,**k)
G=[5,6,7,8,9,10,15,14,3]
def rossa(k,ru):
    arte.riduci=spia;idx=ferrari.posa(k,ru);arte.riduci=o_
    p=np.zeros((16,4));
    for i,c in ferrari.RGB.items(): p[i]=(*c,255)
    a=p[idx];a[idx==0]=0;xs=np.flatnonzero((idx>0).any(0));ys=np.flatnonzero((idx>0).any(1));a=a[:ys[-1]+1]
    im=Image.fromarray(a.astype(np.uint8),'RGBA')
    # 80x42 -> 60x32 con l'auto di circa 47 punti, tagliata a 48
    r=sm(im,60,32,G,.5,.35);r=r[:,6:54];return r
CAR=[[rossa(k,w) for w in (0,1)] for k in (-2,-1,0,1,2)]
# palme: disegno grande -> misure
PAL={}
big=arte.palma(124,120,3,R=39,cy=.33,pend=.10,n=13);_b=big.getbbox();big=big.crop(_b)
def ogg(q,hs):
    if q is None: im,h0=big,112
    else: im,_,h0=q
    h=max(5,int(round(hs*min(1.,h0/112*(1. if h0>60 else 1.25)))));w=int(round(h*im.width/im.height));m={20:16,27:32,35:32,46:32}.get(hs,48)
    if hs<20: m=16
    if w>m: h=max(4,int(round(h*m/w)));w=m
    usa=[8,11,12,13,14,2,9] if q is None else [5,6,7,8,9,10,11,12,13,14,15,3]
    return sm(im,max(3,w),h,usa,.36 if h<20 else .42)
# auto degli altri: coupe' bianca e la stessa gialla
subprocess.run(['./tmp/au/auto','16','180','120','14','3','./tmp/au/o.rgba','0','14'],check=True)
_q=np.fromfile('./tmp/au/o.rgba',np.uint8).reshape(-1,900,4)[:,340:560];_i=Image.fromarray(_q.copy(),'RGBA');_i=_i.crop(_i.getbbox())
_r=np.asarray(_i).astype(float);_c=_r[...,:3];_g=((_c.max(-1)-_c.min(-1))<45)&(_c.mean(-1)>105)&(np.arange(_r.shape[0])[:,None]>0)
_y=_r.copy();_y[_g,:3]=np.clip(_c[_g]*np.array([1.02,.86,.18]),0,255)
CB,CY=_i,Image.fromarray(_y.astype(np.uint8),'RGBA')
WA=[6,8,11,15,20,26,32,38,46]
ALT=[]
for im_ in (CB,CY):
    ALT.append([sm(im_,w,max(4,int(round(w*im_.height/im_.width))),[3,4,5,15,6,8,10] if im_ is CB else [10,9,14,6,8,5,4],.45,.5) for w in WA])
HS=[8,11,15,20,27,35,46,62]
PAL=[ogg(IA,h) for h in HS];PALB=[ogg(IB,h) for h in HS]
for p,m_ in (zip(PAL[5:],(8,8,16)) if IA is None else ()):   # ombra della sabbia dentro un solo quadro
    q=p[-16:];t=np.flatnonzero((q==14).any(0));c=int(round(t.mean()));z=np.ones(p.shape[1],bool);z[max(0,c-m_):max(0,c-m_)+2*m_]=False;b=p[-6:];b[(b==2)&z[None]]=0
# mai la stessa tinta del prato (gli oggetti ci si perdevano): come nel turbo R
for _k,_c in {2:{11:(5,6,2)},11:{11:(4,5,1)},14:{11:(3,5,3),12:(2,4,3)},3:{11:(6,3,2),12:(5,3,2),13:(2,1,1)},4:{11:(6,3,2)},7:{11:(6,3,2)}}.get(T,{}).items(): C[_k]=_c;RGB[_k]=np.array(_c)*255/7
