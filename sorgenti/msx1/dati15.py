import sys,os,json,numpy as np
QUI='./msx1/g15/';sys.path.insert(0,QUI);sys.path.insert(0,'./msx1')
os.chdir('./msx1');import bozza as B,classi,ferrari;os.chdir(QUI)
import strada15 as S,arte15 as A,ogg15 as G
from PIL import Image
def db(n,b): b=list(b);return n+':\n'+''.join('        db '+','.join(str(int(v)&255) for v in b[k:k+24])+'\n' for k in range(0,len(b),24))
def dw(n,b): b=list(b);return n+':\n'+''.join('        dw '+','.join(str(v) if isinstance(v,str) else str(int(v)&65535) for v in b[k:k+12])+'\n' for k in range(0,len(b),12))
P=S.pend();print('pendenze',P)
BIND=2;BP=5                        # banchi: indici, disegni
KM=[(8,15),(8,15),(8,15),(8,15),(8,15),(8,14)]
def col(sc,s): a,b=A.SCH[sc];return [(a,8,14,15),(b,15 if sc!=5 else 6,14,14)][s]
# ---- pezzi di strada
pag=[];visti={};rec=[[] for _ in range(12)]
def metti(n):
    for i,t in enumerate(pag):
        if t[0]+n<=256: q=t[0];t[0]+=n;return i,q
    while len(pag)//16 in (5,19) and len(pag)%16>=12: pag.append([256,np.zeros(256,np.uint8),np.zeros((2,256),np.uint8),np.zeros((2,256),np.uint8)])   # banchi 63 e 127: con l'SCC acceso l'ultimo quarto non si vede
    pag.append([n,np.zeros(256,np.uint8),np.zeros((2,256),np.uint8),np.zeros((2,256),np.uint8)]);return len(pag)-1,0
for R in range(12):
    r=R-2
    for d in range(-P[R],P[R]+1):
        for s in range(4):
            o=S.blocco(r,d,s);pa=[v for t in o for v in t[1]];fg=[v for t in o for v in t[2]];bg=[v for t in o for v in t[3]];key=bytes(pa+fg+bg);n=len(pa)
            if key not in visti: g,q=metti(n);visti[key]=(g,q);pag[g][1][q:q+n]=pa;pag[g][2][0,q:q+n]=fg;pag[g][3][0,q:q+n]=bg
            g,q=visti[key];seg=[]
            for u in o:
                if seg and seg[-1][0]+seg[-1][1]==u[0]: seg[-1][1]+=1
                else: seg.append([u[0],1])
            assert len(seg)<=4
            sq=[q+8*sum(y[1] for y in seg[:i]) for i in range(len(seg))]
            z=[g//16,0x80+2*(g%16),len(seg)<<5|(g//32),0x80+g%32]+[v&255 for x,h in zip(seg,sq) for v in (x[0],h,x[1]*8)];rec[R].append(bytes(z+[0]*(16-len(z))))
NC=(len(pag)+15)//16;NPB=(len(pag)+31)//32;BC=BP+NPB;print('pagine',len(pag),'colori',NC,'banchi x6, disegni',NPB)
ban={}
IB=[b'',b'',b''];IXB=[];IXT=[]
for R in range(12):
    q=b''.join(rec[R]);k=[k for k in range(3) if len(IB[k])+len(q)<=8192][0];IXB.append(BIND+k);IXT.append(0xA000+len(IB[k])+P[R]*64);IB[k]+=q
assert max(map(len,IB))<=8192;ban[2],ban[3],ban[4]=IB
for g,t in enumerate(pag): ban.setdefault(BP+g//32,bytearray(8192))[(g%32)*256:(g%32+1)*256]=t[1].tobytes()
for sc in range(6):
    for g,t in enumerate(pag):
        for s in (0,1):
            c=np.array(col(sc,s));v=(c[t[2][0]]<<4|c[t[3][0]]).astype(np.uint8);o=(g%16)*512+s*256;ban.setdefault(BC+sc*NC+g//16,bytearray(8192))[o:o+256]=v.tobytes()
BT=BC+6*NC;print('tappe dal banco',BT)
# ---- strisce
def bits(f,R):
    r=R-2;o=[]
    for j in range(8):
        i=8*r+j+.5;z=4400/(i*1.4+4.3) if i>0 else 1000+(-i)*24
        o.append(int((z+f*4)//64)&1)
    return tuple(o)
L_=sorted({bits(f,R) for f in range(32) for R in range(12)});asm=''
for k,b in enumerate(L_):
    asm+='st%d:'%k+('   inc h\n' if b[0] else '\n')+'        jp sm%d\n'%k+'sl%d:'%k+(' inc h\n' if b[0]>b[7] else ' dec h\n' if b[0]<b[7] else '\n')+'sm%d:\n'%k
    for j in range(8):
        asm+='        outi\n'
        if j<7: asm+={0:'        jp $+3\n',1:'        inc h\n        cp 0\n',-1:'        dec h\n        cp 0\n'}[b[j+1]-b[j]]
    asm+='        jp nz,sl%d\n        ret\n'%k
for k,b in enumerate(L_):
    asm+='sf%d:'%k+(' inc h\n' if b[0] else '\n')+'        jp fm%d\n'%k+'fl%d:'%k+(' inc h\n' if b[0]>b[7] else ' dec h\n' if b[0]<b[7] else '\n')+'fm%d:\n'%k
    for j in range(8):
        asm+='        outi\n'
        if j<7: asm+={0:'',1:'        inc h\n',-1:'        dec h\n'}[b[j+1]-b[j]]
    asm+='        jp nz,fl%d\n        ret\n'%k
print('routine',len(L_))
def sab(q): return sorted({bits(f,R) for f in range(32) for R in q})
SA,SBb=sab(range(4)),sab(range(4,12));print('sabbie',len(SA),len(SBb));DA=1+len(SA);assert len(SBb)<=16
T=dw('STR',['st%d'%L_.index(bits(f,R)) for f in range(32) for R in range(12)])
T+=dw('STRF',['sf%d'%L_.index(bits(f,R)) for f in range(32) for R in range(12)])
T+=db('SBT',[1+(SA if R<4 else SBb).index(bits(f,R)) for f in range(32) for R in range(12)])
T+=db('IXB',IXB)+dw('IXT',IXT)+db('PT',P)
TB=dw('CTAB',[round((64+c*S.curva(r)/2)*256)+128 for c in range(-32,33) for r in range(-2,11)])
def riga(z): i=(4400/z-4.3)/1.4;return 255 if i>79 or i<0 else int(i)
T+=db('ZI',[riga(4*k+2) for k in range(256)])
T+=db('OFFP',[min(255,round(1.15*S.H(i)+6)) for i in range(80)])+db('OFFA',[round(.55*S.H(i)) for i in range(80)])
import sprite as K
T+=db('MPL',[2*max(k for k in range(5) if i/45>=G.SOG[k]) for i in range(80)])+db('MAU',[2*min(range(5),key=lambda k:abs(K.MISA[k]-.46*S.H(i))) for i in range(80)])
# archi: riga alta e bassa della trave, scostamento interno ed esterno dei piloni, per riga del piede
T+=db('ARB',[max(3,min(31,max(round((112+i-1.42*S.H(i))/8),round((112+i-1.68*S.H(i))/8)+1))) for i in range(80)])
_A1=[min(240,8*int(np.ceil((1.10*S.H(i)+2)/8))) for i in range(80)]                          # a blocchi di 8: i due piloni sempre alla stessa distanza dal centro
_A2=[min(248,max(_A1[i]+8,8*round((1.50*S.H(i)+6)/8))) for i in range(80)]
T+=db('AR1',_A1)+db('AR2',_A2)
T+=db('TMX',[round((d-32 if d>15 else d)*j/4) for d in range(32) for j in range(8)])
# bivio: di quanto ogni ramo si scosta dal centro (mezze unita' = 2 punti), per distanza della punta (-512..1023 a passi di 16)
WT=[]
for k in range(96):
    zf=-512+16*k+8;w=[]
    for r in range(-2,11):
        i=8*r;z=4400/(max(i,0)*1.4+4.3)+max(0,-i)*24;w.append(max(0.,46*(1-zf/z)) if z>zf else 0.)
    for q in range(11,-1,-1): w[q]=min(w[q],w[q+1]+[8,8,8,6,6,5,4,4,2,2,1,0][q])
    WT+=[min(120,round(v)) for v in w]
TB+=db('WT',WT)
# ---- schermo: cruscotto comune
def cella(q):
    pa=[];co=[]
    for l in q:
        u=np.unique(l);assert len(u)<3
        if len(u)==1: pa.append(0);co.append(int(u[0])<<4|int(u[0]))
        else: pa.append(int(np.packbits(l==u[1])[0]));co.append(int(u[1])<<4|int(u[0]))
    return bytes(pa),bytes(co)
class V:
    def __init__(s,base): s.b=base;s.L=[]
    def __call__(s,q):
        c=cella(q)
        if c not in s.L: s.L.append(c)
        return s.b+s.L.index(c)
    def P(s): return b''.join(a for a,_ in s.L)
    def C(s): return b''.join(b for _,b in s.L)
alto=V(0)
import lettere
def gl(ch,co): q=np.full((16,8),1,np.uint8);q[2:14][lettere.alta(ch)==1]=co;return q
hud=np.full((16,256),1,np.uint8)
def scrivi(t,x,c):
    for ch in t:
        if ch!=' ': hud[:,x:x+8]=gl(ch,c)
        x+=8
scrivi('TIME',8,10);scrivi('SPEED',136,10);scrivi('KM',216,10)
NOMI=[alto(hud[r*8:r*8+8,x:x+8]) for r in (0,1) for x in range(0,256,8)]
CI=[alto(gl(str(c),15)[h:h+8]) for c in range(10) for h in (0,8)];_f=['...XX...','..XXXX..','.XXXXXX.','XXXXXXXX','...XX...','...XX...','...XX...','...XX...'];_a=np.full((16,8),1,np.uint8)
for _y,_r in enumerate(_f):
    for _x,_k in enumerate(_r):
        if _k=='X': _a[_y+4,_x]=11
MA=[alto(q[h:h+8]) for q in (gl('L',8),gl('H',8),_a,_a[::-1]) for h in (0,8)]
T0=len(alto.L);print('cruscotto',T0);FILL=DA+60;MB=FILL+1
T+='NERO: db %d\nT0    equ %d\nFILL  equ %d\nDINA  equ %d\nBTAP  equ %d\nBCOL  equ %d\nNCOL  equ %d\nBDIS  equ %d\nBINI  equ BTAP+15\n'%(NOMI[0],T0,FILL,DA,BT,BC,NC,BP)+db('CIF',CI)+db('MAR',MA)
# ---- caratteri fissi del cielo: punteggio 160-179, GAME OVER / GOAL 180-199, semaforo 200-216
C57={'0':'0E11131519110E','1':'040C040404040E','2':'0E11010204081F','3':'1F02040201110E','4':'02060A121F0202','5':'1F101E0101110E','6':'0608101E11110E','7':'1F010204080808','8':'0E11110E11110E','9':'0E11110F01020C','S':'0F10100E01011E','C':'0E11101010110E','O':'0E11111111110E','R':'1E11111E141211','E':'1F10101E10101F','T':'1F040404040404','A':'0E11111F111111','G':'0E11101711110F'}
FX=V(160);PIC={}
for ch,h in C57.items():
    q=np.full((8,8),1,np.uint8);q[lettere.ps(ch)==1]=15 if ch.isdigit() else 10
    PIC[ch]=FX(q)
NP=len(FX.L)
while len(FX.L)<20: FX.L.append((bytes(8),b'\x11'*8))
def testo(t): return [[FX(gl(c,8 if t!='GOAL' else 11)[h:h+8]) if c!=' ' else NOMI[0] for c in t] for h in (0,8)]
GO=testo('GAME OVER');GL=testo('GOAL')
while len(FX.L)<40: FX.L.append((bytes(8),b'\x11'*8))
yy,xx=np.mgrid[0:16,0:16];LU=[]
for c in (14,8,11,2):
    q=np.full((16,16),1,np.uint8);d=(xx-7.5)**2+(yy-7.5)**2;q[d<44]=c
    if c==14: q[d<30]=1
    LU+=[FX(q[v:v+8,u:u+8]) for v in (0,8) for u in (0,8)]
CG=[]                                       # contagiri: spenta, verde, rossa
for c in (4,3,8):
    q=np.full((8,8),1,np.uint8);q[1:7,1:7]=c
    if c==4: q[1:6]=1
    CG.append(FX(q))
FX.L=FX.L[:93];print('fissi',len(FX.L));assert len(FX.L)<=93
T+=db('PIC',[PIC[c] for c in '0123456789'])+db('PSC',[PIC[c] for c in 'SCORE'])+db('PST',[PIC[c] for c in 'STAGE'])+db('MGO',GO[0]+GO[1])+db('MGL',GL[0]+GL[1])+db('LUC',LU)+db('CONG',CG)
INI=db('FXP',FX.P())+db('FXC',FX.C())+'FXN equ %d\n'%(len(FX.L)*8)+db('ALTP',alto.P())+db('ALTC',alto.C())+'ALTN equ %d\n'%T0+db('NOMI',NOMI)
# ---- tappe
mappa={};import glob
for f in sorted(glob.glob('./tmp/gr/map_*.txt'))+[QUI+'mappa.json']:
    if f.endswith('json'): 
        if not mappa and os.path.exists(f): mappa={int(k):{int(p):tuple(q) for p,q in v.items()} for k,v in json.load(open(f)).items()}
        continue
    for l in open(f):
        v=l.split()
        if len(v)>=5: s_,p_,a_,b_=map(int,v[:4]);mappa.setdefault(s_,{}).setdefault(p_,(a_,b_))
json.dump(mappa,open(QUI+'mappa.json','w'))
if not os.path.exists(QUI+'zn.json'): import shutil;shutil.copy('./tmp/m1/zn.json',QUI+'zn.json')
ZS=json.load(open(QUI+'zn.json'));SC=G.carica();big=Image.open(QUI+'palma.png');U=6
DH=[0,8,16,24,24,16,0,0,-16,-16,0,16,32,24,16,0,0]
def tratti(t):
    M=mappa[t];o=[]
    for p in sorted(M):
        a,b=M[p];c=k=0
        if a==0x98: c=127
        elif a in (0,1,2) or 0x20<=a<=0x25: pass
        elif 0x11<=a<=0x1c:
            n=b&15;g=(n+4 if b&32 else n) if a<0x1a else (n+7 if (b&32 and n<3) else n+11 if b&32 else n+9)
            k=max(-2,min(2,DH[g]//8))
        else: c=4*min(8,b&15)*(1 if a<0x90 else -1)
        if not o or o[-1][1:]!=[c,k]: o.append([p*U,c,k])
    return o
LUN={1:5622,2:5683,3:5042,4:5253,5:5253,6:5682,7:5150,8:5150,9:5362,10:5282,11:4629,12:4629,13:4468,14:4522,15:4629}
def fondi_simili(L,mx):
    """riduce il numero di caratteri unendo i piu' simili"""
    RT=B.RT;viv=list(range(len(L)));mp=list(viv);I=[RT[q].reshape(-1) for q in L];tot=0
    if len(L)>mx:
        X=np.array(I);D=((X[:,None]-X[None])**2).sum(2)/1000;np.fill_diagonal(D,1e18)
        n=len(L)
        while n>mx:
            a,b=np.unravel_index(D.argmin(),D.shape);tot+=D[a,b];D[a,:]=1e18;D[:,a]=1e18;mp=[b if v==a else v for v in mp];n-=1
    return mp,tot
import scritte;_tb,TV=scritte.banco();ban[248]=_tb;T+='BTRA equ 248\nROSSO equ 253\nQUADR equ 252\n'
for t in range(1,16):
    a_,b_,sc=A.SK[t];ci=B.celle(A.cielo(t));O=A.oriz(t)
    def caratteri(celle,base,mx,fisse):
        U_={};idx=[]
        for q in celle: k=q.tobytes();idx.append(k);U_.setdefault(k,q)
        L=[q for k,q in U_.items() if k not in fisse];mp,tot=fondi_simili(L,mx);V_=sorted(set(mp));pos={L[i].tobytes():base+V_.index(mp[i]) for i in range(len(L))};pos.update(fisse)
        c=[cella(L[v]) for v in V_];return [pos[k] for k in idx],b''.join(x for x,_ in c),b''.join(y for _,y in c),len(L),round(tot)
    tin=lambda c:np.full((8,8),c,np.uint8)
    c1=[ci[r*8:r*8+8,x:x+8] for r in range(6) for x in range(0,256,8)];n1,p1,q1,u1,e1=caratteri(c1,T0+1,252-T0,{tin(a_).tobytes():T0})
    c2=[ci[r*8:r*8+8,x:x+8] for r in (6,7) for x in range(0,256,8)]
    for sh in (0,4):
        o=np.roll(O,-sh,1);o=np.concatenate([B.celle(o[:,k:k+256]) for k in (0,256)],1);o=np.concatenate([o,o[:,:256]],1)
        c2+=[o[r*8:r*8+8,x:x+8] for r in range(4) for x in range(0,768,8)]
    n2,p2,q2,u2,e2=caratteri(c2,MB,(236 if t<11 else 230)-MB,{tin(b_).tobytes():FILL})
    PAT,E=G.tappa(t,SC,big);spr=b''.join(PAT)
    f=lambda c:bytes([c<<4|c])*8
    sab=lambda Q:b''.join(bytes([(A.SCH[sc][1 if v else 0])*17]) for b in Q for v in b)
    LEN=(LUN[t]*U+64)//128*128
    # oggetti: una casella ogni 128 passi; tipo 6 = arco, uno ogni tre caselle
    ob=bytearray(272);Z=ZS['ZN'][str(t)];sq=SC[t][1];rg=np.random.default_rng(t);lato=1
    for i in range(6,LEN//128+1):
        p=i*128/U;z=[z for z in Z if z[0]<=p]
        if z and z[-1][1]==20 and i%3==0: ob[i]=6
        if not z or z[-1][1] in (0,20): continue
        ch=sq[i%len(sq)]
        if ch in 'ABC': lato=lato if rg.random()<.25 else 3-lato;ob[i]=('ABC'.index(ch)+1)|(lato<<4)
    if t==1: ob[1]=6|64;ob[2]=0      # 64 = striscione con la scritta, 128 = GOAL
    else: ob[14]=6|64;ob[13]=ob[15]=0
    if t>10: ob[LEN//128-1]=6|64|128;ob[LEN//128]=0        # portali a strisce: partenza, controllo, arrivo
    for p,n,l in ZS['SG'][str(t)]:
        if 6<=n<=9: i=int(p*U/128);ob[i]=(5 if l==2 else 4)|((1 if l==2 else 2)<<4)          # lato 1 = destra: freccia a sinistra
    tr=tratti(t);bv=[p for p in sorted(mappa[t]) if mappa[t][p][0]==2];ZF=bv[0]*U+1000 if bv and t<11 else 0
    if ZF:
        for i in range((ZF-1050)//128,272): ob[i]=0
    # sotto archi e portali l'orizzonte sta fermo: il paesaggio dietro non si sposta
    zp=[]
    for i in range(len(ob)):
        if ob[i]&7==6: zp.append((max(0,i*128-900),i*128+64))
    P_=sorted({p for p,_,_ in tr}|{v for z in zp for v in z if v<LEN});q=[]
    for p in P_:
        c,k=[(c,k) for p1,c,k in tr if p1<=p][-1];piatto=any(x<=p<y for x,y in zp)
        if piatto and k: print('spianato',t,p,k)
        k=0 if piatto else k
        if not q or q[-1][1:]!=(c,k): q.append((p,c,k))
    tr=q
    trb=b''
    for i,(p,c,k) in enumerate(tr):
        e=tr[i+1][0] if i+1<len(tr) else 65535
        if ZF and p>=ZF-1000: c=0
        trb+=e.to_bytes(2,'little')+bytes([c&255,k&255])
    # lista sprite
    spl=b'';ptr=[]
    chi=[(n,k) for n in (1,2,3,4,5,'auto') for k in range(5)]+[(6,0),(6,1)]
    b=bytearray(64);
    def agg(x): o=0x8000+len(b);b.extend(x);return o
    base=[agg(bytes([len(E[c])])+bytes(v&255 for q in E[c] for v in (q[1],q[0],q[2],q[3]))) for c in chi]
    pspl=agg(b''.join(v.to_bytes(2,'little') for v in base))
    mat=bytes([0xFF,0x08,0x08,0x08,0xFF,0x80,0x80,0x80]);cm=[(1<<4)|(14 if t!=13 else 9)]*8;cs=[(1<<4)|(14 if t!=13 else 6)]*8     # mattone e sottotrave
    som=bytes([0xFF,0x55,0xAA,0x55,0xAA,0x55,0xAA,0xFF])
    if t not in (2,13): som=bytes([0xCC,0xCC,0x33,0x33,0xCC,0xCC,0x33,0x33]);mat=bytes([0xF0,0x78,0x3C,0x1E,0x0F,0x87,0xC3,0xE1]);cs=[0x1F]*8;cm=[0x8F]*8
    arc=[(b_v+254*8,som+mat) for b_v in (0,0x800)]+[(0x2000+b_v+254*8,bytes(cs)+bytes(cm)) for b_v in (0,0x800)]+[(0x1000+255*8,mat),(0x3000+255*8,bytes(cm))]
    car=arc+[(0x2808,sab(SA)),(0x3008,sab(SBb)),(0x2000+T0*8,f(a_)),(0x2800+FILL*8,f(b_)),((T0+1)*8,p1),(0x2000+(T0+1)*8,q1),(0x800+MB*8,p2),(0x2800+MB*8,q2),(0x3800,spr)]
    lst=b''.join(v.to_bytes(2,'little')+agg(x).to_bytes(2,'little')+len(x).to_bytes(2,'little') for v,x in car if x)+b''.join(v.to_bytes(2,'little') for e in (TV[0] if t==1 else TV[1]+(TV[2] if t>10 else [])) for v in e)+b'\0\0'
    h=[agg(lst),agg(bytes(n1+n2[:64])),agg(bytes(n2[64:])),agg(trb),agg(ob),pspl,LEN,ZF];b[0:16]=b''.join(v.to_bytes(2,'little') for v in h);b[16]=BC+sc*NC;b[17]=[0,42,38,50,45,51,51,46,45,47,43,44,43,40,41][t-1]
    assert len(b)<=8192,len(b);ban[BT+t-1]=bytes(b);print('tappa',t,'cielo',u1,e1,'orizzonte',u2,e2,'byte',len(b),'tratti',len(tr),'bivio',ZF,'lunga',LEN)
# ---- Ferrari
src=open('./msx1/gioco/dati.py').read();i=src.index("def fer(k):");j=src.index("open(Q+'dat.asm'")
class VV(V):
    def __init__(s,a,c): s.b=a;s.L=[]
    def dati(s,n): return db(n+'P',s.P())+db(n+'C',s.C())+n+'N equ %d\n'%len(s.L)
g=dict(globals());g['V']=VV;exec(src[i:j],g);FE=g['FE']
open('dat.asm','w').write(T);open('ini.asm','w').write(INI+TB+FE);open('rou.asm','w').write(asm);open('mus2.txt','w').write('')
BM=BT+16;m=open('./msx2/musica_psg.bin','rb').read()
for k in range(32): ban[BM+k]=m[k*8192:k*8192+8192]
import re
mu=open('./msx2/musica_psg.asm').read();open('musica.asm','w').write(re.sub(r'db (\d+)',lambda q:'db %d'%(int(q[1])-96+BM),mu))
import pickle
def _salva(): pickle.dump({k:bytes(v).ljust(8192,b'\xff') for k,v in ban.items()},open('banchi.pkl','wb'))
open('bini.txt','w').write(str(BT+15));
import schermi,spin
def pose(ims,NF=35):
    RT=B.RT;b=bytearray(8*len(ims));tab=[]
    def agg(x): o=0x8000+len(b);b.extend(x);return o
    asf=np.full((8,8),14,np.uint8)
    for im in ims:
        im=im[:,72:184];pos=[];U={}
        for q in range(5):
            c=[im[q*8:q*8+8,x:x+8] for x in range(0,112,8)];pi=[x for x in range(14) if not (c[x]==14).all()]
            a,e=(pi[0],pi[-1]+1) if pi else (6,7);pos.append((a,e,c[a:e]))
            for t in c[a:e]: U.setdefault(t.tobytes(),t)
        T1=[u for u in U.values() if not (u==14).all()];mp={u.tobytes():u for u in T1};mp[asf.tobytes()]=asf;tot=0;n0=len(T1)
        while len(T1)>NF:
            d,p,q=min((((RT[u]-RT[w])**2).sum()/1000,i,j) for i,u in enumerate(T1) for j,w in enumerate(T1+[asf]) if i!=j);w=(T1+[asf])[q];tot+=d
            for h in mp:
                if mp[h] is T1[p]: mp[h]=w
            T1.pop(p)
        L=[cella(u) for u in T1]+[(bytes(8),b'\xee'*8)]*(NF-len(T1));ix={u.tobytes():i for i,u in enumerate(T1)}
        def nomi(o): return b''.join(bytes([9+a,e-a])+bytes(0 if (mp[t.tobytes()]==14).all() else o+ix[mp[t.tobytes()].tobytes()] for t in c) for a,e,c in pos)
        tab+=[agg(b''.join(p for p,_ in L)),agg(b''.join(c for _,c in L)),agg(nomi(185)),agg(nomi(220))];print('testacoda',n0,round(tot))
    b[:len(tab)*2]=b''.join(v.to_bytes(2,'little') for v in tab);assert len(b)<=8192;return bytes(b)
_d=os.getcwd();ban[BM+36]=pose(spin.viste(B));os.chdir(QUI)
for k,b in enumerate(schermi.dati()): ban[BM+32+k]=b
import finali
_o,_e=finali.banchi(BM+37)
for k,b in enumerate(_o): ban[BM+37+k]=b
import percorso
for k,b in enumerate(percorso.banchi()): assert 249+k not in ban;ban[249+k]=b
T+='BPER  equ 249\n';T+='BSCH  equ %d\nBSPI  equ %d\n'%(BM+32,BM+36);T+=_e;open('dat.asm','w').write(T);print('fine',BM+36)

_salva()
