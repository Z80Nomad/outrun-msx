# schermata del titolo e scelta della musica, SCREEN 2: 2 colori ogni 8 punti. Disegni nostri.
import sys,os,numpy as np
QUI='./msx1/g15/';sys.path.insert(0,QUI);sys.path.insert(0,'./msx1')
_d=os.getcwd();os.chdir('./msx1');import bozza as B,ferrari;os.chdir(_d)
from PIL import Image,ImageDraw,ImageFont
import lettere as L
RT=B.RT;F='/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf';FO='/usr/share/fonts/truetype/dejavu/DejaVuSans-BoldOblique.ttf'
if not os.path.exists(FO): FO=F
def masc(t,f,dim,w=256,h=192,xy=(0,0),anchor='la',sp=0):
    im=Image.new('L',(w*4,h*4),0);d=ImageDraw.Draw(im);d.text((xy[0]*4,xy[1]*4),t,font=ImageFont.truetype(f,dim*4),fill=255,anchor=anchor);return np.array(im.resize((w,h),Image.BOX))>120
def scritta(I,t,cx,y,c,dim=10,f=F,om=None):
    m=masc(t,f,dim,xy=(cx,y),anchor='ma')
    if om is not None: s=np.roll(np.roll(m,1,0),1,1);I[s]=om
    I[m]=c
def incolla(I,im,x,y,col,al=120):
    a=np.array(im.convert('RGBA')).astype(float);P=RT[list(col)]
    h,w=a.shape[:2];q=((a[:,:,None,:3]-P[None,None])**2).sum(-1).argmin(-1)
    for v in range(h):
        for u in range(w):
            if a[v,u,3]>al and 0<=x+u<256 and 0<=y+v<192: I[y+v,x+u]=col[q[v,u]]
def ferr(w):
    ix=ferrari.posa(0,0);p=np.zeros((16,4),np.uint8)
    for i,c in ferrari.RGB.items(): p[i]=(*[int(v) for v in c],255)
    a=p[ix];a[ix==0]=0;im=Image.fromarray(a,'RGBA');im=im.crop(im.getbbox());return im.resize((w,round(im.height*w/im.width)),Image.NEAREST)
def titolo():
    I=np.full((192,256),5,np.uint8);yy,xx=np.mgrid[0:192,0:256]
    def banda(y0,a,b):
        for y in range(y0,y0+8): I[y,(y&1)::2]=b
        I[y0+8:]=b
    banda(56,5,13);banda(76,13,9);banda(92,9,11)
    I[(xx-128)**2+(yy-112)**2<30**2]=15
    I[112:136]=4
    for y in range(114,136,3): w=30-(y-112);I[y,128-w:128+w]=11
    I[136]=15;I[137:]=10
    # strada
    for y in range(137,192):
        i=y-137;h=6+i*1.75;x=np.abs(xx[y]-128+.5);s=int(900/(i+9))&1;I[y]=11 if s else 10;I[y][x<h*1.1+2]=15 if s else 8;I[y][x<h]=14
        if s: I[y][np.abs(x-h*.33)<max(.6,h*.02)]=15
    pal=Image.open(QUI+'palma.png')
    for x,y,h in ((-6,46,118),(196,38,128),(44,92,50),(186,94,46)):
        p=pal.resize((round(h*pal.width/pal.height),h),Image.LANCZOS);incolla(I,p,x,y,(12,2,6) if h>60 else (12,6))
    f=ferr(78);incolla(I,f,89,190-f.height,(1,8,6,15,14,11))
    for dx,dy,c in ((3,3,1),(0,0,15)):
        m=masc('OUT RUN',FO,46,xy=(128+dx,6+dy),anchor='ma')
        if c==15: 
            yg=np.where(yy<24,11,np.where(yy<34,9,8));I[m]=yg[m]
        else: I[m]=c
    I[56:68,28:228]=1;L.metti(I,'PREMI SPAZIO PER GIOCARE',128,58,15)
    return I
def musica():
    I=np.full((192,256),1,np.uint8)
    L.metti(I,'SCEGLI LA MUSICA',128,18,11,L.doppia)
    # autoradio inventata
    I[48:152,16:240]=14;I[50:150,18:238]=1;I[52:60,20:236]=14
    I[64:104,56:200]=4
    for x in range(64,194,8): I[96:100 if (x//8)%2 else 102,x]=15
    d=(np.mgrid[0:192,0:256][0]-84)**2
    yy,xx=np.mgrid[0:192,0:256]
    for cx in (36,220): 
        r=(xx-cx)**2+(yy-84)**2;I[r<15**2]=14;I[r<12**2]=1;I[76:84,cx-1:cx+1]=15
    for k in range(3): x=32+k*72;I[112:144,x-8:x+56]=14;I[114:142,x-6:x+54]=1;L.metti(I,str(k+1),x+25,121,15,L.ps,2)
    L.metti(I,'FRECCE O 1-2-3   SPAZIO: VIA',128,168,15)
    return I
NOMI=['MAGICAL SOUND SHOWER','PASSING BREEZE','SPLASH WAVE']
def titoli():
    """le tre scritte nel quadrante: 144x16 punti (x 56-199, y 72-87)"""
    o=[]
    for n in NOMI: I=np.full((192,256),4,np.uint8);a,b=n.rsplit(' ',1);L.metti(I,a,128,72,15);L.metti(I,b,128,81,15);o.append(I[72:88,56:200])
    return o
def cod(I):
    I=B.celle(I);p=bytearray();c=bytearray()
    for y in range(0,I.shape[0],8):
        for x in range(0,I.shape[1],8):
            for v in range(8):
                q=I[y+v,x:x+8];u=np.unique(q)
                if len(u)==1: p.append(0);c.append(int(u[0])*17)
                else: p.append(int(np.packbits(q==u[1])[0]));c.append(int(u[1])<<4|int(u[0]))
    return bytes(p),bytes(c)
def dati():
    a=cod(titolo());b=cod(musica());t=[cod(q) for q in titoli()]
    return [a[0].ljust(8192,b'\0'),a[1].ljust(8192,b'\0'),(b[0]+b''.join(x[0] for x in t)).ljust(8192,b'\0'),(b[1]+b''.join(x[1] for x in t)).ljust(8192,b'\0')]
if __name__=='__main__':
    q=[B.celle(titolo()),B.celle(musica())];q[1][72:88,56:200]=B.celle(titoli()[0]);O=np.concatenate(q,1);Image.fromarray(RT[O].astype(np.uint8)).resize((1536,576),0).save('./tmp/m1/sch.png')
