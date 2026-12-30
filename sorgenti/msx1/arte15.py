# cieli e orizzonti delle 15 tappe coi 16 colori fissi. cielo: 64x256 (righe 16-79), orizzonte: 32x512 (righe 80-111)
import numpy as np
W=512;xw=np.arange(W);yy,xx=np.mgrid[0:32,0:W]
# tappa: cielo alto, cielo basso, schema terra
SK={1:(5,7,0),2:(5,7,1),3:(9,11,2),4:(4,5,0),5:(4,7,1),6:(4,7,1),7:(11,15,3),8:(4,13,4),9:(9,11,0),10:(5,7,0),11:(5,7,1),12:(4,5,3),13:(14,15,5),14:(13,9,1),15:(9,11,5)}
SCH=[(11,10),(3,2),(2,12),(9,10),(6,1),(15,11)]       # colori A e B della terra
def rum(seed,passi=(64,32,16,8,4),L=W):
    r=np.random.default_rng(seed);o=np.zeros(L);a=1
    for p in passi:
        n=L//p;v=r.random(n);t=np.arange(L)/p;i=t.astype(int);f=t-i;f=f*f*(3-2*f);o+=a*(v[i%n]*(1-f)+v[(i+1)%n]*f);a*=.5
    return (o-o.min())/(o.max()-o.min())
def nube(I,cx,cy,w,h,seed,c=15):
    r=np.random.default_rng(seed);H,L=I.shape;Y,X=np.mgrid[0:H,0:L]
    for k in range(22):
        u=r.uniform(-1,1);e=h*(1-u*u)*.55+1.6;I[((X-cx-u*w/2)**2+(Y-cy+e*.6*r.random())**2<e*e)&(Y<=cy+1)]=c
def fascia(I,x0,x1,y,c): I[y,x0:x1]=c
def cielo(t):
    a,b,_=SK[t];I=np.full((64,256),a,np.uint8);y0=36 if t not in (3,9,15,8) else 28
    # cinque gradini di retino (1/8, 1/4, 1/2, 3/4, 7/8) invece di uno; in cima, sui cieli azzurri, un filo di blu
    y0=24 if t!=15 else 0;I[y0+40:]=b
    Y_,X_=np.mgrid[0:8,0:256];ot=((X_+4*(Y_>>1&1))%8==0)&(Y_%2==0);qu=(X_+2*(Y_&1))%4==0;me=(X_+Y_)%2==0
    for k,m in enumerate((ot,qu,me,~qu,~ot)): I[y0+8*k:y0+8*k+8]=np.where(m,b,a)
    if a==5:
        for y in range(8): I[y,(y&1)::2]=4
    n={1:((70,22,64,15),(196,16,44,10),(140,30,40,8)),2:((190,20,60,12),(50,28,44,9)),6:((60,20,70,14),(180,30,56,12)),10:((90,18,50,11),),11:((60,16,40,9),(200,24,60,12)),14:((180,26,60,10),)}.get(t,())
    for k,(cx,cy,w,h) in enumerate(n): nube(I,cx,min(cy,22),w,h,6+k+t,15 if t!=14 else 11)
    if t==12:
        for x,w,y in ((8,96,10),(40,80,14),(136,104,20),(170,60,16),(20,120,22)): I[y,x:x+w]=15;I[y+1,x+16:x+w-16]=15
    if t==9:
        for x,w,y in ((16,88,12),(120,112,20),(60,60,16)): I[y,x:x+w]=11
    if t==15:
        Y,X=np.mgrid[0:64,0:256];I[(X-128)**2+(Y-60)**2<17**2]=15
        for x,w,y in ((0,80,16),(150,90,22)): I[y,x:x+w]=11
    if t==8:
        r=np.random.default_rng(3)
        for k in range(14): I[r.integers(0,23),r.integers(0,256)]=15
    return I
def oriz(t):
    a,b,sc=SK[t];O=np.full((32,W),b,np.uint8);h=lambda s,*p:rum(s,*p)
    def riempi(alt,c,base=32): O[(yy>=base-alt[None])&(yy<base)]=c
    def macchie(alt,c,base,dens,seed,fino=3):
        m=(yy>=base-alt[None])&(yy<base);O[m&(((xx*7+yy*13+(xx//5)*yy)%dens)<fino)]=c
    def colline(seed,hmin,hmax,c,c2=None,base=32,p=(128,64,32)):
        al=hmin+(hmax-hmin)*h(seed,p);riempi(al,c,base)
        if c2: O[(yy>=base-al[None]+1)&(yy<base)&((xx+yy*3)%7<2)&(yy<base-2)]=c2
        return al
    def bosco(seed,hmin,hmax,c,c2,base=31):
        al=hmin+(hmax-hmin)*np.abs(np.sin(xw*np.pi/ (13)+3*h(seed,(64,32))))*(.6+.4*h(seed+1));riempi(al,c,base)
        if c2: O[(yy>=base-al[None]+1)&(yy<base-2)&((xx+yy*3)%7<2)]=c2
    def monti(seed,hmin,hmax,c,neve,ombra,base=32,L=64):
        r=np.random.default_rng(seed);al=np.zeros(W);cima=np.zeros(W)
        for k in range(W//L):
            cx=k*L+r.uniform(0,L*.5);H=r.uniform(hmin,hmax);w=H*r.uniform(1.5,2.1);d=np.abs((xw-cx+W/2)%W-W/2);v=H*(1-d/w);m=v>al;al[m]=v[m];cima[m]=cx
        al+=1.5*rum(seed+5,(8,4));riempi(np.maximum(al,2),c,base)
        d=((xx-cima[None]+W/2)%W-W/2);m=(yy>=base-al[None])&(yy<base)
        if ombra: O[m&(d>1+(yy%3))&((xx+yy)%2==0)]=ombra
        if neve: O[m&(yy<base-al.max()*.38+2*np.sin(xx*.7))]=neve
    def mare(y,c=4): O[y:31]=c;O[31]=15
    if t==1:
        mare(24)
        for cx,w,H in ((60,96,13),(214,70,9),(330,120,15),(440,50,7)):
            q=H*np.clip(1-((xw-cx)/(w/2))**2,0,1)**.6*(.8+.2*np.sin(xw*.35+cx));m=(yy>26-q)&(yy<27);O[m]=2;O[m&((xx+yy*3)%7<2)&(yy<25)]=3
    if t==2: colline(3,5,14,12,2);bosco(4,2,6,12,None)
    if t==3:
        r=np.random.default_rng(5);x=0;env=rum(7,(128,32))
        while x<W:
            w=int(r.integers(5,13));H=6+20*env[min(W-1,x)]*r.uniform(.7,1.1);q=np.minimum((xw-x)*3.,(x+w-xw)*2.2);q=np.where((xw>=x)&(xw<x+w),np.minimum(H,H*.55+q*2),0);m=(yy>=32-q[None])&(q[None]>0);O[m]=14;O[m&(xx>=x+w-1-(yy//6)%2)]=1;x+=w-int(r.integers(0,3))
        O[30:][(xx[30:]%7<4)]=14
    if t==4: colline(5,2,7,10,None,32,(128,64));O[30:]=9
    if t==5: monti(11,18,30,14,15,5,28);bosco(6,2,5,12,None,32);O[(yy==31)&(xx%5==0)]=8
    if t==6: colline(8,6,16,12,2);nube(O,120,14,90,16,3);nube(O,380,12,110,17,5);bosco(9,3,8,12,None)
    if t==7:
        for x,w,H in ((30,70,17),(160,34,20),(290,90,13),(430,50,18)): O[32-H:32,x:x+w]=9;O[32-H+3:32,x+w-10:x+w]=6;O[32-H-1:32-H,x+3:x+w-3]=9
        riempi(2+2*h(3),9)
    if t==8: colline(4,5,12,1,None);bosco(5,3,9,1,None,32)
    if t==9: bosco(12,5,11,6,8,32);O[26:32,60:72]=15;O[23:26,58:74]=8;O[25:32,300:312]=15;O[22:25,298:314]=8
    if t==10:
        mare(25)
        colline(6,2,9,2,None,27,(64,32))
        for x in range(200,300,16): O[21-(x//16)%3:26,x:x+8]=15;O[19-(x//16)%3:21-(x//16)%3,x:x+8]=8
        O[27:31]=np.where(yy[27:31]>=27,4,O[27:31])
    if t==11: monti(21,16,30,5,15,None,29,128);colline(4,3,6,12,None);[O.__setitem__((slice(24,30),slice(x,x+8)),15) or O.__setitem__((slice(22,24),slice(x,x+8)),8) for x in (80,96,312,328)]
    if t==12:
        for x,w,H in ((20,90,15),(210,60,22),(330,120,12)): 
            q=np.clip(np.minimum(xw-x,x+w-xw)*2.,0,H);m=(yy>=32-q[None])&(q[None]>0);O[m]=6;O[m&(yy%4==0)]=8
        riempi(1+2*h(3),6)
    if t==13:
        colline(7,3,8,14,None)
        for x in range(40,110,12): O[12:32,x:x+4]=14
        O[10:13,38:114]=14;O[20:32,300:304]=14;O[16:32,320:324]=14
        for x in range(40,110,12): O[13:32,x+3]=1
        O[13,38:114]=1;O[20:32,303]=1;O[16:32,323]=1
    if t==14: colline(9,8,18,12,None);bosco(3,3,7,12,2);O[14:28,96:100]=11;O[10:28,112:118]=11;O[16:28,124:128]=11
    if t==15: colline(13,3,16,6,None);bosco(14,2,7,6,8,32)
    return O
