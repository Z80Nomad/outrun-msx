# schermate intere per MSX2+: titolo, 5 arrivi (2 pose), classifica. Disegni nostri della versione HD (goal_hd, titolo_base)
import sys,os,numpy as np
from PIL import Image,ImageDraw,ImageFont,ImageFilter
G='./msx2p/g15/';H='./v9_hd/'
FO='/usr/share/fonts/truetype/dejavu/DejaVuSans-BoldOblique.ttf';F='/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf'
if not os.path.exists(FO): FO=F
def masc(t,f,dim,x,y,anchor='ma'):
    im=Image.new('L',(256*4,212*4),0);ImageDraw.Draw(im).text((x*4,y*4),t,font=ImageFont.truetype(f,dim*4),fill=255,anchor=anchor);return np.asarray(im.resize((256,212),Image.BOX))>118
def dil(m,n=1):
    for _ in range(n): m=m|np.roll(m,1,0)|np.roll(m,-1,0)|np.roll(m,1,1)|np.roll(m,-1,1)
    return m
def testo(a,t,dim,x,y,c,f=F,anchor='ma',om=(10,8,26),bordo=1):
    m=masc(t,f,dim,x,y,anchor);a[dil(m,bordo)]=om;a[m]=c
def base():
    return np.asarray(Image.open('./arco2/inizio_base.png').convert('RGB')).copy()      # palme sulla sabbia (arco2/sfondo_inizio.py)
def pulito(a,t,x,y,c=(255,255,255),om=(40,10,50)):
    """caratteri da sala giochi, 8x8 (Press Start 2P, licenza OFL): un punto = un punto, niente sbavature"""
    im=Image.new('1',(256,212));d=ImageDraw.Draw(im);f=ImageFont.truetype('./arco2/ps2p.ttf',8);w=int(d.textlength(t,font=f));d.text((x-w//2,y),t,font=f,fill=1)
    m=np.asarray(im);o=np.roll(np.roll(m,1,0),1,1);a[o]=om;a[m]=c
def titolo(riga=''):
    """schermata d'inizio: tramonto e scritta cromata nostra """
    sys.path.insert(0,'./arco2');import cromata
    a=cromata.A(base());pulito(a,'PREMI SPAZIO',116,150)
    if riga: pulito(a,riga,116,174,(255,214,120))
    return a
def radio(k):
    """scelta della musica: solo il cruscotto con l'autoradio (radio/fai_radio.py), canzone k; i livelli del display sono sprite"""
    a=np.load('./radio/radio_%d.npy'%k).copy()
    X,Y=75+93,99+10
    for i in range(14):
        for j in range(6): a[Y+j,X+2*i]=(44,30,13)
    return a
def arrivi():
    f=G+'sch/arrivi.npy'
    if os.path.exists(f): return np.load(f)
    sys.path[:0]=[H,H+'goal_hd',H+'start_hd'];os.chdir(H);import scena as Z
    LG=Z.tela_goal();A=Z.auto();B=Z.bandiere_hd();O=[]
    for T in Z.GT:
        F_,co=Z.figure(T)
        for p in (0,1):
            V=Z.quadro(T,p,LG)
            for k,x,y in Z.BAND: Z.metti(V,B[k+4*p],x,y)
            Z.metti(V,Z.striscione(LG,0),0,0);f=lambda k,x,y:Z.metti(V,F_[k],x-21,y-61)
            f(9+4*p,84,177);f(10+4*p,110,173);f(11+4*p,198,176);Z.metti(V,A,Z.AX,Z.AY);f(12+4*p,36,198)
            if T==15: Z.metti(V,Z.bacio(T),160-21,196-61);h=Z.cuore();Z.metti(V,h,178,120-4*p);Z.metti(V,h,142+4*p,128-3*p)
            elif T==12:
                v=Z.volo(T);Z.metti(V,v,130,[124,104][p]);f(7+p,212,197)
            elif T==11:
                f(3,158,196);h,w=co.shape[:2];Z.metti(V,co,158-w//2,196-61-h+[9,7][p]);f(7+p,190,197)
            else: f(p,158,196);f(7+p,186,197)
            O.append(V.copy())
    np.save(G+'sch/arrivi.npy',np.stack(O));return np.stack(O)
FRASI={11:'LA COPPA È TUA!',12:'VIVA IL CAMPIONE!',13:'IL MOTORE NON CE LA FA PIÙ...',14:'STASERA SI BALLA!',15:'LEI TI STAVA ASPETTANDO'}
def segni():
    """39 segni 8x12 per la classifica: Press Start 2P alta 8, tratti larghi e buchi aperti (si legge anche sul televisore)"""
    f=ImageFont.truetype('./arco2/ps2p.ttf',8);o=b''
    for ch in ' 0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ.-':
        im=Image.new('1',(8,12));ImageDraw.Draw(im).text((0,2),ch,font=f,fill=1);o+=np.packbits(np.asarray(im).astype(np.uint8),1).tobytes()
    assert len(o)==39*12;return o
def classifica(tinta=(18,14,56)):
    """sfondo scuro e senza puntini dietro alla tabella"""
    a=np.asarray(Image.fromarray(base()).filter(ImageFilter.GaussianBlur(1.2))).astype(float)
    a=a*.30;yy,xx=np.mgrid[0:212,0:256];p=(yy>=24)&(yy<206)&(xx>=8)&(xx<248);a[p]=tinta
    a=a.astype(np.uint8)
    im=Image.new('1',(256,212));d=ImageDraw.Draw(im);f=ImageFont.truetype('./arco2/ps2p.ttf',16);w=int(d.textlength('CLASSIFICA',font=f));d.text((128-w//2,4),'CLASSIFICA',font=f,fill=1);m=np.asarray(im)
    a[np.roll(np.roll(m,2,0),2,1)]=(20,8,30);a[m]=(255,216,72)
    for t,x in (('NOME',NX),('PUNTI',PX),('TAPPA',TX)): pulito(a,t,x,28,(120,240,255),(8,8,30))
    return a
MCOL=[[1],[2,3],[4,5,6],[7,8,9,10],[11,12,13,14,15]];MX0,MPX,MW,MH,MPY=12,48,36,24,36
def posto(c,r): return MX0+c*MPX,114+(2*r-c)*MPY//2-MH//2
def mappa(acceso):
    """percorso a fine gara: le 15 tappe ad albero. Spento = caselle scure col numero, acceso = paesaggi e strade gialle"""
    import json
    a=np.zeros((212,256,3),float);a[:]=(18,14,56);yy,xx=np.mgrid[0:212,0:256]
    im=Image.new('1',(256,212));d=ImageDraw.Draw(im);f=ImageFont.truetype('./arco2/ps2p.ttf',16);w=int(d.textlength('PERCORSO',font=f));d.text((128-w//2,6),'PERCORSO',font=f,fill=1);m=np.asarray(im)
    a[np.roll(np.roll(m,2,0),2,1)]=(8,6,26);a[m]=(255,216,72)
    # strade fra le caselle: due punti di bordo, linea spessa
    im=Image.new('L',(256,212));d=ImageDraw.Draw(im)
    for c in range(4):
        for r in range(c+1):
            x,y=posto(c,r)
            for q in (0,1):
                u,v=posto(c+1,r+q);z=-1 if q==0 else 1
                d.line((x+MW,y+MH//2+z*3,u-1,v+MH//2-z*3),fill=1,width=4)
    q=np.asarray(im)>0;a[q]=(255,216,72) if acceso else (74,74,120)
    f=ImageFont.truetype('./arco2/ps2p.ttf',8)
    for c,L in enumerate(MCOL):
        for r,t in enumerate(L):
            x,y=posto(c,r);a[y:y+MH,x:x+MW]=(255,216,72) if acceso else (74,74,120)
            if acceso:
                pan=np.load(G+'pan_%d.npy'%t).astype(float);pan=pan[-90:] if pan.shape[0]==100 else pan[20:200]
                h=pan.shape[0];n=pan[:,40:40+int(h*32/15)];n=np.asarray(Image.fromarray(n.astype(np.uint8)).resize((32,14),Image.LANCZOS)).astype(float)
                g=TERRA.get(t,(120,170,80));b=np.zeros((20,32,3));b[:14]=n;b[14:]=g
                for k in range(6): b[14+k,int(16-2-k*1.7):int(16+2+k*1.7)]=(150,150,150)
                a[y+2:y+22,x+2:x+34]=b
            else:
                a[y+2:y+MH-2,x+2:x+MW-2]=(34,30,84)
                im=Image.new('1',(MW,MH));d=ImageDraw.Draw(im);w=int(d.textlength(str(t),font=f));d.text((MW//2-w//2,8),str(t),font=f,fill=1);m=np.asarray(im);a[y:y+MH,x:x+MW][m]=(160,160,210)
    return a.clip(0,255).astype(np.uint8)
TERRA={1:(236,204,160),3:(226,196,140),4:(222,180,120),7:(214,168,110),8:(210,190,130)}
NX,PX,TX=64,164,220
if __name__=='__main__':
    L=[titolo(),classifica()]+list(arrivi());O=Image.new('RGB',(4*516,3*428))
    for i,a in enumerate(L): O.paste(Image.fromarray(a).resize((512,424),0),((i%4)*516,(i//4)*428))
    O.save('./tmp/m2p/quadri.png')
