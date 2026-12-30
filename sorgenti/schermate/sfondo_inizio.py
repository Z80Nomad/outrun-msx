# sfondo della schermata del titolo per la V9990 (256x212, 64 colori), disegno originale.
# Il logo e le scritte restano quelli del V9958: qui c'e' solo un buco trasparente (colore 0) dove stanno.
import numpy as np,math,random
from PIL import Image,ImageDraw,ImageFilter
W,H,S=256,212,4
HZ=112;VX=128
rnd=random.Random(7)
def grad(stops,n):
    y=np.arange(n)/(n-1);p=[s[0] for s in stops];return np.stack([np.interp(y,p,[s[1][c] for s in stops]) for c in range(3)],1)
yy,xx=np.mgrid[0:H*S,0:W*S].astype(np.float32);yy/=S;xx/=S
def scena(M):
    global im,d
    rnd.seed(7)
    ISO1,ISO2=((96,150,190),(60,130,120)) if M else ((116,40,104),(78,28,86))
    TR=((112,74,48),(92,58,40),(190,140,92),(156,110,72)) if M else ((70,30,58),(52,20,50),(206,96,76),(150,62,70))
    FO=((24,112,52),(18,88,56),(92,186,62),(48,144,62),(212,226,110),(110,180,84)) if M else ((24,74,70),(18,46,62),(58,128,78),(28,80,72),(176,170,92),(60,110,84))
    # cielo
    g=grad(M and [(0,(14,84,200)),(.45,(40,150,240)),(.8,(130,210,252)),(1,(226,246,255))] or [(0,(20,16,70)),(.3,(74,28,112)),(.55,(176,44,120)),(.78,(248,104,80)),(.93,(255,176,72)),(1,(255,224,130))],HZ*S)
    a=np.zeros((H*S,W*S,3),np.float32);a[:HZ*S]=g[:,None]
    r=np.hypot((xx-VX)/1.15,yy-100)
    gl=np.clip(1-r/120,0,1)**2
    a[:HZ*S]+=(gl[...,None]*np.array([30,20,6] if M else [90,80,40]))[:HZ*S]
    # raggi larghi dal sole
    an=np.arctan2(100-yy,xx-VX);ray=(np.sin(an*18)>0)*np.clip(1-r/170,0,1)*np.clip(r/60,0,1)
    a[:HZ*S]+=(ray[...,None]*np.array([12,10,4] if M else [34,20,10]))[:HZ*S]
    im=Image.fromarray(np.clip(a,0,255).astype(np.uint8));d=ImageDraw.Draw(im)
    def P(l,c): d.polygon([(x*S,y*S) for x,y in l],fill=c)
    def E(x0,y0,x1,y1,c): d.ellipse((x0*S,y0*S,x1*S,y1*S),fill=c)
    for _ in range(0 if M else 46):
        x,y=rnd.uniform(2,254),rnd.uniform(1,34);q=.45 if rnd.random()<.8 else .7
        E(x-q,y-q,x+q,y+q,(255,236,220))
    # nuvole a strisce
    def nuvola(x,y,l,c1,c2):
        for k in range(7):
            t=k/6;w=l*(.35+.65*math.sin(math.pi*(t*.8+.1)));o=rnd.uniform(-l*.15,l*.15);yk=y+k*1.7
            E(x+o-w/2,yk,x+o+w/2,yk+3,c1 if k<4 else c2)
    if M:
        for x,y,r0 in ((22,96,9),(34,91,12),(48,96,9),(62,100,7),(8,99,8),(200,98,8),(214,92,12),(230,88,14),(246,95,11)): E(x-r0*1.3,y-r0*.8,x+r0*1.3,y+r0*.8+3,(206,226,246))
        for x,y,r0 in ((22,94,8),(34,89,11),(48,94,8),(62,99,6),(8,97,7),(200,96,7),(214,90,11),(230,86,13),(246,93,10)): E(x-r0*1.25,y-r0*.8,x+r0*1.25,y+r0*.7,(255,255,255))
    else:
      for x,y,l,c1,c2 in((30,62,56,(226,92,128),(255,168,120)),(226,54,60,(206,72,128),(255,150,116)),(58,28,44,(120,44,126),(176,70,136)),(206,24,50,(112,40,122),(170,62,132)),(216,84,54,(255,150,96),(255,214,140)),(36,88,48,(255,154,96),(255,214,140))): nuvola(x,y,l,c1,c2)
      E(VX-30,78,VX+30,138,(255,250,206))
    # mare
    sea=grad(M and [(0,(120,214,240)),(.1,(40,170,220)),(.5,(16,110,196)),(1,(10,70,160))] or [(0,(255,170,96)),(.12,(214,96,110)),(.5,(96,52,124)),(1,(44,32,96))],(H-HZ)*S).astype(np.uint8)
    b=np.array(im);b[HZ*S:]=sea[:,None];im=Image.fromarray(b);d=ImageDraw.Draw(im)
    # isole lontane
    P([(0,HZ),(0,102),(10,99),(22,101),(34,105),(48,108),(62,HZ)],ISO1);P([(256,HZ),(256,100),(244,97),(232,100),(220,105),(204,109),(196,HZ)],ISO1)
    P([(0,HZ),(0,107),(16,105),(30,108),(44,HZ)],ISO2);P([(256,HZ),(256,106),(240,104),(226,108),(212,HZ)],ISO2)
    base=im
    # strada e spiaggia (prospettiva verso VX,HZ)
    def bordo(k,y): return VX+k*(y-HZ)
    def fascia(k0,k1,c,y0=HZ,y1=H): P([(bordo(k0,y0),y0),(bordo(k1,y0),y0),(bordo(k1,y1),y1),(bordo(k0,y1),y1)],c)
    fascia(-4.6,4.6,(236,206,150) if M else (176,96,92))
    def z(y): return 900./(y-HZ+.01)
    def tacche(k0,k1,c,per,duty,fase=0):
        y=HZ+1.
        while y<H:
            y2=y+max(.25,(y-HZ)*.02)
            if ((z(y)+fase)%per)<per*duty: fascia(k0,k1,c,y,min(y2+.1,H))
            y=y2
    tacche(-4.6,4.6,(248,224,176) if M else (196,112,96),26,.5)
    fascia(-2.02,2.02,(255,226,196));tacche(-2.02,-1.9,(214,34,48),16,.5);tacche(1.9,2.02,(214,34,48),16,.5)
    fascia(-1.9,1.9,(58,44,84));
    b=np.array(im).astype(np.float32);m=(np.abs(xx-VX)<1.9*(yy-HZ));t=np.clip((yy-HZ)/100,0,1)
    c0=np.array([176,180,190] if M else [150,92,120]);c1=np.array([92,94,106] if M else [40,32,66]);q=np.minimum(1,t*2.6)[...,None]
    b[m]=(c0*(1-q)+c1*q)[m];im=Image.fromarray(np.clip(b,0,255).astype(np.uint8));d=ImageDraw.Draw(im)
    fascia(-1.78,-1.72,(236,214,220));fascia(1.72,1.78,(236,214,220))
    tacche(-.63,-.57,(244,240,240) if M else (214,190,206),30,.42);tacche(.57,.63,(244,240,240) if M else (214,190,206),30,.42)
    if not M:
        b=np.array(im);z0=np.zeros((H*S,W*S),bool);z0[150*S:]=1;z0&=np.abs(xx-VX)<1.2*(yy-HZ);b[z0]=(40,32,66);im=Image.fromarray(b);d=ImageDraw.Draw(im)
    # palme
    def palma(x,y,h,inc,seme):
        R=random.Random(seme);n=26;pts=[]
        for i in range(n+1):
            t=i/n;pts.append((x+inc*t*t,y-h*t))
        w=h*.034
        for i in range(n):
            (x0,y0),(x1,y1)=pts[i],pts[i+1];ww=w*(1.25-.5*i/n);c=TR[0] if i%2 else TR[1]
            P([(x0-ww,y0),(x0+ww,y0),(x1+ww*.95,y1),(x1-ww*.95,y1)],c)
            P([(x0+ww*.35*(1 if x<VX else -1),y0),(x0+ww*(1 if x<VX else -1),y0),(x1+ww*(1 if x<VX else -1),y1),(x1+ww*.4*(1 if x<VX else -1),y1)],TR[2] if i%2 else TR[3])
        cx,cy=pts[-1];L=h*.46
        for j,ang in enumerate([200,168,142,118,92,66,40,14,-20,222,-42]):
            ang=math.radians(ang+R.uniform(-6,6));l=L*R.uniform(.85,1.1);px=cx;py=cy;q=[]
            for i in range(15):
                t=i/14;q.append((cx+math.cos(ang)*l*t,cy-math.sin(ang)*l*t*.8+l*.62*t*t))
            lit=(math.cos(ang)>0)==(x<VX)
            for i in range(14):
                (x0,y0),(x1,y1)=q[i],q[i+1];t=i/14;f=l*.2*math.sin(math.pi*min(1,t*.95+.12))
                dx,dy=x1-x0,y1-y0;m_=math.hypot(dx,dy) or 1;nx,ny=-dy/m_,dx/m_
                for sg in(1,-1):
                    c=(FO[0] if lit else FO[1]) if sg*ny>0 else (FO[2] if lit else FO[3])
                    P([(x0,y0),(x1,y1),(x1+sg*nx*f+dx*1.2,y1+abs(sg*ny*f)*.9+f*.35+dy)],c)
            d.line([(u*S,v*S) for u,v in q],fill=FO[4] if lit else FO[5],width=max(1,int(h*.008*S)))
        for k in range(3): E(cx-h*.025+k*h*.017-h*.012,cy+h*.005,cx-h*.025+k*h*.017+h*.02,cy+h*.037,(120,52,54))
    for y,h in((116,17),(119,27),(124,43),(132,68)):
        palma(bordo(-3.4,y),y,h,h*.12,int(y));palma(bordo(3.4,y),y,h,-h*.12,int(y)+1)
    palma(bordo(-2.95,151),151,124,-5,5);palma(bordo(2.95,149),149,120,6,9)
    # la rossa, vista da dietro
    def auto(cx,by,k):
        X=lambda x:cx+x*k*.92;Y=lambda y:by-(42-y)*k      # .92: la larghezza dell'auto in gara 
        def p(l,c): P([(X(x),Y(y)) for x,y in l],c)
        def pp(l,c): p(l,c);p([(-x,y) for x,y in l],c)
        E(X(-36),Y(36),X(36),Y(44),(22,16,44))
        pp([(17,30),(30.5,30),(30.5,40),(29,42),(18.5,42),(17,40)],(20,16,34));
        for q in (19.4,24.6): pp([(q,38.2),(q+3.6,38.2),(q+3.6,40.6),(q,40.6)],(44,38,58))
        pp([(0,4),(12.8,4),(19.6,15),(0,15)],(120,14,34));pp([(0,5.2),(11.6,5.2),(17.4,15),(0,15)],(70,58,108));pp([(5,5.2),(8,5.2),(13,15),(9,15)],(112,92,142))
        pp([(0,11.5),(17,11.5),(19,15),(0,15)],(30,20,44))
        # persone
        def L(q,c,w): d.line([(X(x)*S,Y(y)*S) for x,y in q],fill=c,width=max(1,int(w*k*S)),joint='curve')
        F=.76                                       # misura delle persone rispetto all'auto (la testa e' circa 1/10 della larghezza)
        def giu(q,c0): return [(c0+(x-c0)*F,15.6-(15.6-y)*F) for x,y in q]
        def pg(q,c): p(giu(q,hx),c)
        def Lg(q,c,w): L(giu(q,hx),c,w*F)
        def Eg(x0,y0,x1,y1,c):
            a=giu([((x0-cx)/k,42-(by-y0)/k),((x1-cx)/k,42-(by-y1)/k)],hx);E(X(a[0][0]),Y(a[0][1]),X(a[1][0]),Y(a[1][1]),c)
        # lui: nuca, collo, orecchie, capelli corti a ciocche, giacca chiara
        hx=-9.4
        pg([(hx-7.6,17),(hx-6.6,12.6),(hx-2.6,10.9),(hx+2.6,10.9),(hx+6.6,12.6),(hx+7.6,17)],(238,236,246));pg([(hx+1.6,11),(hx+6.6,12.6),(hx+7.6,17),(hx+3,17)],(196,196,220))
        pg([(hx-2.1,7.6),(hx+2.1,7.6),(hx+2.5,11.6),(hx-2.5,11.6)],(226,158,116));pg([(hx+.6,7.6),(hx+2.1,7.6),(hx+2.5,11.6),(hx+1,11.6)],(190,118,86))
        pg([(hx-2.9,11.9),(hx-2.6,10.4),(hx+2.6,10.4),(hx+2.9,11.9)],(212,212,232))
        Eg(X(hx-4.3),Y(4.6),X(hx-2.9),Y(7.4),(232,164,122));Eg(X(hx+2.9),Y(4.6),X(hx+4.3),Y(7.4),(206,136,100))
        pg([(hx-3.5,5.4),(hx-3.7,2.6),(hx-2.5,.2),(hx-.4,-.9),(hx+1.8,-.6),(hx+3.3,.9),(hx+3.8,3.2),(hx+3.4,6),(hx+2.6,8.2),(hx+1.5,8.9),(hx+.5,8.4),(hx-.6,9.1),(hx-1.6,8.5),(hx-2.7,8.2)],(58,32,30))
        for q in ([(-2.4,1),(-2.8,4),(-2.1,7.4)],[(-1,.1),(-1.3,3.6),(-.8,7.8)],[(.7,.1),(.9,3.6),(.7,7.4)],[(2.2,1),(2.7,4),(1.9,7.4)]): Lg([(hx+x,y) for x,y in q],(98,58,44),.55)
        Lg([(hx-1.9,.5),(hx-2.2,2.6)],(156,102,70),.6);Lg([(hx-.5,-.2),(hx-.8,2)],(156,102,70),.5)
        # lei: testa tonda, chioma lunga e ondulata, le punte portate dal vento
        hx=9.2;SC,ME,CH=(176,104,36),(232,170,58),(255,226,128)
        pg([(hx-6.8,17),(hx-5.8,13.6),(hx-2,11.9),(hx+2,11.9),(hx+5.8,13.6),(hx+6.8,17)],(240,176,134));pg([(hx-6.8,17),(hx-6,14.8),(hx+6,14.8),(hx+6.8,17)],(255,88,116))
        pg([(hx-4.3,3.6),(hx-3.5,1),(hx-1.6,-.6),(hx+.8,-.8),(hx+3,.4),(hx+4.3,2.8),(hx+4.3,5.4),(hx+5.2,7.4),(hx+7.2,8.2),(hx+9.4,7.4),(hx+11.6,7.6),(hx+9.8,9),(hx+11,10.6),(hx+8.4,10.8),(hx+7.4,12.8),(hx+5.2,12.2),(hx+3.8,14.6),(hx+1.8,13.4),(hx+.2,15.4),(hx-1.6,13.8),(hx-3.6,15),(hx-4.4,12.6),(hx-6.2,12.4),(hx-5.2,10),(hx-5.8,7.8),(hx-4.6,6)],SC)
        pg([(hx-3.7,3.6),(hx-2.8,1.3),(hx-1.2,.1),(hx+.6,0),(hx+2.4,1.1),(hx+3.4,3.2),(hx+3.5,5.8),(hx+4.6,8.2),(hx+6.8,9.3),(hx+8.8,9),(hx+7.2,10),(hx+5.6,11.2),(hx+4,11),(hx+3,13),(hx+1.7,12.2),(hx+.2,14),(hx-1.4,12.4),(hx-3,13.4),(hx-3.6,11.4),(hx-4.8,11),(hx-4.2,8.6),(hx-4.6,7.2)],ME)
        for q,w in (([(-2.6,2.6),(-3.3,5.4),(-2.6,8),(-3.3,10.8)],.7),([(-.7,1.4),(-1.2,4.8),(-.4,8),(-1.2,11.8)],.7),([(1.3,1.6),(1.4,4.8),(2.3,8),(1.9,11.4)],.7),([(3,5.4),(4.2,8.4),(6.4,10)],.6)): Lg([(hx+x,y) for x,y in q],SC,w)
        for q,w in (([(-1.8,1.1),(-2.4,4),(-1.8,7),(-2.4,10)],.9),([(.4,.7),(.1,4),(.9,7.4),(.3,11)],.9),([(2.2,2.4),(2.6,5.6),(3.7,8.6)],.8)): Lg([(hx+x,y) for x,y in q],CH,w)
        # corpo
        pp([(0,14),(19.5,14),(28.5,18.6),(31.6,22.5),(31.6,31),(30.4,34.5),(28,36.2),(0,36.2)],(214,24,40))
        pp([(19.5,14),(28.5,18.6),(31,21.5),(24,19.4),(16.5,14)],(255,112,84))
        p([(-15.5,20.4),(-13,14.2),(13,14.2),(15.5,20.4)],(92,10,34))
        for y in (15.4,17,18.6): p([(-13.6,y),(13.6,y),(14,y+.8),(-14,y+.8)],(170,18,40))
        p([(-31,21),(31,21),(31.4,22.4),(-31.4,22.4)],(255,138,96))
        p([(-29.6,23.2),(29.6,23.2),(29.6,28.8),(-29.6,28.8)],(26,14,32))
        for y in (24.4,26,27.6): p([(-29,y),(29,y),(29,y+.5),(-29,y+.5)],(86,30,48))
        pp([(15.5,23.8),(28.6,23.8),(28.6,28.2),(15.5,28.2)],(196,16,30));pp([(16.2,24.2),(21,24.2),(21,26.2),(16.2,26.2)],(255,226,190));pp([(22,24.2),(28,24.2),(28,26.4),(22,26.4)],(255,84,48));pp([(23,24.5),(27,24.5),(27,25.4),(23,25.4)],(255,190,110))
        p([(-31.4,29.6),(31.4,29.6),(31.3,30.6),(-31.3,30.6)],(255,96,76))
        p([(-30.6,33),(30.6,33),(28,36.2),(-28,36.2)],(126,10,36));pp([(0,32),(17,32),(16,38),(0,38)],(24,14,32))
        pp([(11.6,36),(14.6,36),(14.6,38.6),(11.6,38.6)],(190,180,196))
        pp([(20,9.4),(24,9.4),(24.4,12.2),(20.4,12.2)],(206,24,40))
        pw,pa,pb=(8.6,31,37) if k>1.5 else (8,31,37)
        p([(-pw,pa),(pw,pa),(pw,pb),(-pw,pb)],(250,246,240))
    if M: auto(128,185,1.02)
    else: auto(224,205,.94)
    im=im.resize((W,H),Image.LANCZOS)
    d=ImageDraw.Draw(im)
    q0=1
    for j,t in enumerate(["#...#..##.#.#","##.##.#....#.","#.#.#...#..#.","#...#.##..#.#"]):
        for i,q in enumerate(t):
            if q=='#':
                x0,y0=(122+i,174+j) if M else (218+i,196+j)
                d.rectangle((x0,y0,x0+q0-1,y0+q0-1),fill=(30,20,60))
    return im


if __name__=='__main__':
    scena(False).convert('RGB').save('./arco2/inizio_base.png')
