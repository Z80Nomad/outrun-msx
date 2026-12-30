# bozza MSX1: rispetta davvero i limiti (SCREEN 2: 2 colori ogni 8 punti, 256 caratteri per terzo; sprite 16x16 di un colore, 4 per riga)
import sys,numpy as np
sys.path.insert(0,'./msx2p')
import arte2p as P;from PIL import Image
import classi,arte,ferrari
_ix=ferrari.posa(0,0);_p=np.zeros((16,4),np.uint8)
for _i,_c in ferrari.RGB.items(): _p[_i]=(*[int(v) for v in _c],255)
_a=_p[_ix];_a[_ix==0]=0;FE=Image.fromarray(_a,'RGBA');FE=FE.crop(FE.getbbox());print('ferrari',FE.size,ferrari.RGB)
T=[(0,0,0),(0,0,0),(33,200,66),(94,220,120),(84,85,237),(125,118,252),(212,82,77),(66,235,245),(252,85,84),(255,121,120),(212,193,84),(230,206,128),(33,176,59),(201,91,186),(204,204,204),(255,255,255)]
RT=np.array(T,float);HY=112     # orizzonte: da riga 88 in giu' la strada (13 file di caratteri)
def lab(c): c=np.asarray(c,float)/255;y=c@[.299,.587,.114];return np.stack([y*1.5,(c[...,0]-y),(c[...,2]-y)*.8],-1)
LT=lab(RT)
def celle(I,peso=None):
    """riduce a 2 colori ogni 8 punti"""
    o=I.copy()
    for y in range(I.shape[0]):
        for x in range(0,256,8):
            s=I[y,x:x+8];u=np.unique(s)
            if len(u)<3: continue
            b=min(((sum(min(((LT[p]-LT[q])**2).sum() for q in (i,j)) for p in s),i,j) for a,i in enumerate(u) for j in u[a+1:]))
            o[y,x:x+8]=[b[1] if ((LT[p]-LT[b[1]])**2).sum()<=((LT[p]-LT[b[2]])**2).sum() else b[2] for p in s]
    return o
def ferra():
    """l'auto ridotta a 64 punti con i colori fissi dell'MSX1: fatta di caratteri, non di sprite"""
    P.rossa(0,0) if 0 else None
    im=FE.resize((64,int(64*FE.height/FE.width*1.0)),Image.LANCZOS);a=np.array(im);o=np.zeros(a.shape[:2],np.uint8)
    for y in range(a.shape[0]):
        for x in range(64):
            r,g,b,al=[int(v) for v in a[y,x]]
            if al<128: continue
            L=.3*r+.59*g+.11*b
            if r>120 and r>1.7*max(g,b): o[y,x]=8 if r>185 else 6
            elif L>150: o[y,x]=15 if b>120 else 11
            elif L>85: o[y,x]=11 if r>b+40 else 14
            elif r>75 and r>1.8*max(g,b): o[y,x]=6
            else: o[y,x]=1
    return o
def scena(curva,pos,palme,posa,auto=None):
    I=np.full((192,256),5,np.uint8);yy,xx=np.mgrid[0:192,0:256]
    # cielo a fasce, nuvole
    I[72:HY]=7
    for y in range(64,72): I[y,(y&1)::2]=7
    rng=np.random.default_rng(6)
    for cx,cy,w,h in ((70,34,64,15),(196,28,44,10),(140,62,40,8)):
        for k in range(22):
            u=rng.uniform(-1,1);r=h*(1-abs(u)**2)*.55+2;x0=cx+u*w/2;I[((xx-x0)**2+(yy-(cy-r*.6*rng.random()))**2<r*r)&(yy<=cy+1)]=15
    # mare, isole
    I[HY-8:HY]=4;I[HY-1]=15
    for cx,w,h in ((60,96,13),(214,70,9)):
        t=h*np.clip(1-((xx-cx)/(w/2))**2,0,1)**.6*(.8+.2*np.sin(xx*.35+cx));m=(yy>HY-6-t)&(yy<HY-5);I[m]=12;I[m&((xx+yy*3)%7<2)&(yy<HY-7)]=2
    # strada: pezzi dritti alti 8 righe, posti a passi di 2 punti
    N=192-HY;sc=N/112
    def cen(i): u=(N-1-i)/(N-1);return 128+curva*u*u
    for r in range(0,N,8):
        a=round(cen(r)/2)*2;b=round(cen(min(N-1,r+8))/2)*2
        for j in range(8):
            i=r+j;y=HY+i
            if y>=192: break
            c=a+(b-a)*j/8;h=4+1.2*i/sc;d=np.arange(256)-c+.5;ax=np.abs(d);z=4400/(i/sc+4.3);s=int((z+pos)//64)&1
            q=np.full(256,11 if s==0 else 10);cu=max(0,h*.13);q[ax<h+cu]=8 if s==0 else 15;q[ax<h]=14
            if s==0 and i>5: q[np.abs(ax-h*.318)<max(.6,h*.02)]=15
            I[y]=q
    I=celle(I)
    fe=ferra();q=I[190-fe.shape[0]:190,96:96+fe.shape[1]];q[fe>0]=fe[fe>0];I[136:192]=celle(I[136:192])
    # punteggio
    I[:16]=1
    def sc_(tx,x,c):
        for ch in tx:
            if ch!=' ': g=classi.glifo(ch);I[2:14,x:x+8][g==1]=c
            x+=8
    sc_('TIME',8,10);sc_('63',48,15);sc_('L',96,14);sc_('H',112,8);sc_('SPEED',136,10);sc_('246',184,15);sc_('KM',216,10)
    car=len({(I[y:y+8,x:x+8]).tobytes() for y in range(0,64,8) for x in range(0,256,8)}),len({(I[y:y+8,x:x+8]).tobytes() for y in range(64,128,8) for x in range(0,256,8)}),len({(I[y:y+8,x:x+8]).tobytes() for y in range(128,192,8) for x in range(0,256,8)})
    # sprite
    riga=np.zeros(192,int);nsp=0;O=RT[I].astype(np.uint8)
    def spr(m,x,y,c):
        nonlocal nsp
        for v in range(0,m.shape[0],16):
            for w in range(0,m.shape[1],16):
                p=m[v:v+16,w:w+16]
                if not p.any(): continue
                nsp+=1;riga[y+v:min(192,y+v+16)]+=1
                for (b,a) in zip(*np.nonzero(p)):
                    if 0<=x+w+a<256 and 0<=y+v+b<192: O[y+v+b,x+w+a]=T[c]
    from PIL import Image as Im
    for lato,i,h in palme:
        x=int(cen(i)+lato*(1.75*(4+1.2*i/sc)+12));y=HY+i
        L=32 if h>=30 else 16;q=L/32;ch=np.zeros((16,L),bool)
        for ang,le in ((-165,15),(-140,14),(-105,9),(-70,9),(-38,14),(-14,15)):   # fronde ad arco che ricadono
            for t in np.linspace(0,1,60):
                px=L/2+np.cos(np.radians(ang))*le*t*q;py=(6 if L==32 else 5)+np.sin(np.radians(ang))*le*.62*t*q+ (13*t*t)*q
                for a in range(-1 if L==32 and t<.75 else 0,1):
                    u,v=int(px),int(py)+a
                    if 0<=u<L and 0<=v<16: ch[v,u]=1
                if L==32 and int(t*60)%6<2 and t>.25:
                    u,v=int(px),int(py)+1
                    if 0<=u<L and 0<=v+1<16: ch[v,u]=ch[v+1,u]=1
        spr(ch,x-L//2,y-h,12)
        n=h-(8 if L==32 else 6);tr=np.zeros((n,16),bool)
        for v in range(n):
            c=8+int(round((1-v/n)*0-(v/n)**1.5*3*q));w=2 if L==32 else 1;tr[v,c-1:c+w]=1
            if L==32 and v%4==3: tr[v,c-1]=0
        spr(tr,x-8,y-n,6)
    if auto:
        AU=["....########....","...#XXXXXXXX#...","..#X######XX#...","..#X######XXX#..",".XXXXXXXXXXXXXX.","XXXXXXXXXXXXXXXX","X##XXXXXXXXXX##X","X##X######XX##XX","XXXXXXXXXXXXXXXX","################",".###........###.",".###........###."]
        M=np.array([list(r) for r in AU]);x,y=auto;spr(M=='X',x,y,4);spr(M=='#',x,y,1)
    return O,car,riga.max(),nsp
A=[scena(0,20,[(-1,30,68),(1,14,34)],2,(136,122)),scena(88,50,[(-1,34,74),(1,8,30)],3,(158,128))]
for _,c,r,n in A: print('caratteri per terzo',c,'sprite per riga',r,'in tutto',n)
if __name__=='__main__':
    from PIL import ImageDraw,ImageFont
    F=lambda s:ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',s)
    m2=[Image.open('./tmp/usg/s_C-BIOS_MSX1_EU_%d.png'%t).convert('RGB').crop((32,24,288,216)) for t in (38,62)]
    W=Image.new('RGB',(1600,1370),(18,18,28));d=ImageDraw.Draw(W)
    d.text((40,18),'MSX1 - nuova bozza',font=F(38),fill=(255,220,90));d.text((40,704),'US Gold 1988 - circa 5 fps',font=F(38),fill=(255,220,90))
    for k in (0,1):
        W.paste(Image.fromarray(A[k][0]).resize((768,576),0),(24+k*784,76));W.paste(m2[k].resize((768,576),0),(24+k*784,766))
    W.save('/mnt/user-data/outputs/OutRun MSX1 - US Gold e bozza.png')
