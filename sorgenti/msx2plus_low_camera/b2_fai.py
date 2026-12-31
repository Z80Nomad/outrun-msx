# prova dell'inquadratura bassa, SOLO tappa 1: parte da g15 e scrive b1
import re,os,sys,subprocess,numpy as np
G='./msx2p/g15/';D='./msx2p/b2/'
SH=30;NN=112-SH;SL=1.65
ym=lambda c:int(round(c*(NN-1)/111))            # riga vecchia (distanza) -> riga nuova
idx=[int(round(k*111/(NN-1))) for k in range(NN)]
hw=lambda k:4+SL*k
class T:
    def __init__(s,n): s.n=n;s.s=open(G+n).read().replace('/msx2p/g15','/msx2p/b2')
    def r(o,a,b,n=1): assert o.s.count(a)==n,(o.n,o.s.count(a),a[:80]);o.s=o.s.replace(a,b)
    def w(o): open(D+o.n,'w').write(o.s)
g=T('gioco.asm')
g.r("        call pali\n        ld b,1\n        call tuc\n","        call pali\n        ld b,2\n        call tuc\n")
g.r("        call cku\n        ld b,3\n        call tuta\n","        call cku\n        ld b,5\n        call tuta\n")
g.r("        ld a,95\n        call attendi\n","        ld a,95+SHY\n        call attendi\n",2);g.r("        outr 95-12,19","        outr 95+SHY-12,19")
g.r("        add a,100\n        ld (ix+2),a\n","        ld l,a\n        ld h,YT/256\n        ld a,(hl)\n        ld (ix+2),a\n")
g.r("        add a,101\n        ld (iy+2),a\n","        ld l,a\n        inc l\n        ld h,YT/256\n        ld a,(hl)\n        ld (iy+2),a\n")
g.r("        cp 99\n        jr nc,vs1","        cp 99+SHY\n        jr nc,vs1");g.r("        cp 99\n        jr nc,lt1","        cp 99+SHY\n        jr nc,lt1")
g.r("        cp 84\n","        cp 84+SHY\n",2)
g.r("""        inc l
        inc l
        ld a,(hl)             ; riga del piede
        cp 3
        ret nc
        add a,84
        ld c,a
""","""        inc l
        ld c,(hl)
        inc l
        ld a,(hl)             ; riga del piede
        cp 3
        ret nc
        ld a,c
        sub 17
        ld c,a
""")
g.r("""        add hl,de
        sra h                 ; meta'""","""        ld b,h                ; riga nuova = 1,37 di prima, strada 1,22 volte piu' larga: x1,875 - ... = DE*2 - DE/8
        ld c,l
        ld h,d
        ld l,e
        add hl,hl
        or a
        sbc hl,bc
        sra h                 ; meta'""")
g.r("""        ld a,c
        add a,a
        ld l,a
        ld b,0
        ld a,(hl)             ; R26, R27: i bit in piu' non contano""","""        ld a,c                ; riga vecchia (distanza) -> riga nuova
        add a,128
        ld l,a
        ld h,YT/256
        ld l,(hl)
        ld a,(RTN+1)
        ld h,a
        ld b,0
        ld a,(hl)             ; R26, R27: i bit in piu' non contano""",g.s.count("""        ld a,c
        add a,a
        ld l,a
        ld b,0
        ld a,(hl)             ; R26, R27: i bit in piu' non contano"""))
print('letture del centro',g.s.count("riga vecchia (distanza)"))
assert g.s.count("        ld de,1000h\n        ld c,0\n        ld b,84\n")==1
g.r("        ld de,1000h\n        ld c,0\n        ld b,84\n","        ld de,1000h+SHY*256\n        ld c,0\n        ld b,84\n")
g.r("        ld de,1000h\n        ld c,4\n        ld b,84\n","        ld de,1000h+SHY*256\n        ld c,4\n        ld b,84\n")
g.r("""        ld b,84
        call lungo
        ld de,0E000h
""","""        ld b,84
        call lungo
        push hl
        ld a,(TAP)            ; le 30 righe di cielo in piu', in alto
        call cxset
        xor a
cxa1:   ld (CXI),a
        xor a
        ld (TMZ),a
        ld a,(CXI)
        call cxp
        ld a,128
        ld (TMZ),a
        ld a,(CXI)
        call cxp
        call tic
        ld a,(CXI)
        inc a
        cp 60
        jr nz,cxa1
        ld a,(LBK)
        ld (7000h),a
        pop hl
        ld de,0E000h
""")
g.r("""        call DISEGNA
        jp QA
""","""        call DISEGNA
        ld a,(NB)             ; nel raster ora c'e' posto per 18 file di colori: le altre 8 subito dopo, di seguito, se servono
        cp 13
        jp c,QA
        ld c,98h
"""+''.join("        ld hl,(BA+%d)\n        call f16\n"%(6*n-32) for n in range(18,24))+"        jp QA\n")
g.r("        call fisica\n        call costrt\n        call calan\n        ld a,12\n        call attendi\n        call regcielo\n","        call fisica\n        call calan\n        ld a,12\n        call attendi\n        call regcielo\n        call costrt\n")
g.r("ferr2:                        ; Ferrari","f16:    rept 16\n        outi\n        endm\n        ret\nferr2:                        ; Ferrari")
g.r("; ---- strada: 111 righe, 228 cicli l'una\n","SHY     equ %d\n; ---- strada: 111 righe, 228 cicli l'una\n"%SH)
yt=[0]+[131+ym(c) for c in range(112)]
# tabella allineata: in coda, prima di FINER
m=re.search(r'^FINER.*$',g.s,re.M);print(m.group(0));i=m.start()
g.s=g.s[:i]+"        if ($ AND 255)>0\n        ds 256-($ AND 255)\n        endif\nYT:     db "+','.join(map(str,yt+[0]*15+[2*ym(c) for c in range(112)]))+"\n"+g.s[i:]
# fumo davanti alle gomme: posti 0 e 1 (prima della Ferrari, che passa a 2-13); in cambio l'elenco di sotto scende a 18
g.r("        ld de,0EC00h+96\n","        ld de,0EC00h+128\n")
g.r("        ld de,0EE00h+48\n        call vset\n        ld a,(NB)\n","""        ld de,0EE00h
        call vset
        ld hl,(FUP)
        call fu4
        ld bc,802h
fus1:   ld a,(hl)             ; i posti 2-13 non cambiano
        ld a,c
        ld de,0EE00h+56
        ld a,(SCB)
        xor 1
        add a,a
        add a,a
        ld c,a
        call vset
        ld a,(NB)
""")
g.s=g.s.replace("""        ld bc,802h
fus1:   ld a,(hl)             ; i posti 2-13 non cambiano
        ld a,c
        ld de,0EE00h+56""","        ld de,0EE00h+56")
g.r("sotto:  ld a,(SCB)\n","""fu4:    ld c,98h
        outi
        outi
        outi
        outi
        inc hl
        inc hl
        outi
        outi
        outi
        outi
        ret
FUNO:   db 217,0,0,0,0,0,217,0,0,0
FUP     equ 0E3F2h
sotto:  ld a,(SCB)
""")
g.r("""        ld a,(PSP)
        cp (hl)
        ret z
        ld (hl),a
""","""        ld a,(hl)
        inc a
        jr nz,fe0
        push hl               ; blocco nuovo: anche i colori del fumo
        push bc
        ld de,0EC00h
        call vset
        ld c,98h
        ld hl,(FUMI+4)
        call f16
        ld hl,(FUMI+4)
        call f16
        pop bc
        pop hl
fe0:    ld a,(PSP)
        cp (hl)
        ret z
        ld (hl),a
""")
g.r("""        push hl
        push bc
        ld de,0EC00h
        call vset
        ld a,6
""","""        push hl
        push bc
        ld de,0EC00h+32
        call vset
        ld a,6
""")
g.r("""        pop bc
        ld de,0EE00h
        call vset
        pop hl
        ld a,12
""","""        pop bc
        ld de,0EE00h+8
        call vset
        pop hl
        ld a,12
""")
g.r("""        ld a,(SGO)
        or a
        jr z,cb3
        db 0FDh
        ld a,h
        cp 2
        jr c,cb3
""","""        ld hl,FUNO
        ld (FUP),hl
        ld a,(SGO)
        or a
        jr z,cb3
        ld a,(CRA)            ; testacoda: le viste usano gia' tutti gli 8 posti della riga
        or a
        jr nz,cb3
        ld hl,OC+1            ; con un'auto di fianco niente fumo: il posto sulla riga serve a lei
        call fuv
        jr nc,cb3
        ld hl,OC+7
        call fuv
        jr nc,cb3
""")
g.r("""        add hl,bc
        ld bc,12
        ldir
        db 0FDh
        dec h
        db 0FDh
        dec h
cb3:    xor a
""","""        add hl,bc
        ld (FUP),hl
        jr cb3
fuv:    ld a,(hl)             ; riporto = non da' fastidio
        cp 128
        ccf
        ret c
        inc l
        inc l
        ld a,(hl)
        cp 86
        ret
cb3:    xor a
""")
for i_ in range(1,16):                               # fumo: accostato alle ruote e a terra
    p_=D+'t%02d/dat2.asm'%i_;q_=open(p_).read();a_=q_.index('FUMI:');b_=q_.index('CURVE:');n_=0
    def fu(m):
        y,x,p=map(int,m.groups());return '        db %d,%d,%d,0'%(y+4,x+(7 if x<120 else -7),p)
    q_=q_[:a_]+re.sub(r'        db (\d+),(\d+),(\d+),0',fu,q_[a_:b_])+q_[b_:];open(p_,'w').write(q_)
g.w()
t=T('tras.asm')
t.r("NTU     equ 2*(23+168+8+18)","NTU     equ 2*(23+168+8+18+60)")
t.r("        ld (TNX),a\n        dec a\n","        ld (TNX),a\n        push af\n        call cxset\n        pop af\n        dec a\n")
t.r("        ld (TMZ),a            ; 0 o 128\n        ld a,l\n","        ld (TMZ),a            ; 0 o 128\n        ld a,h\n        or a\n        ld a,l\n        jr z,cx_0\n        add a,39              ; pezzi da 256 in su: cielo alto\n        jp cxp\ncx_0:\n")
t.r("""        ld c,0
        cp 16
        jr c,tu_5b
""","""        cp 18
        jr c,cx_9
        sub 18
        jp cxp
cx_9:   ld c,0
        cp 16
        jr c,tu_5b
""")
t.r("        add a,10h\n        ld b,a                ; indirizzo video (alto)","        add a,10h+SHY\n        ld b,a                ; indirizzo video (alto)")
t.r("TMZ     equ TR+44\n","""TMZ     equ TR+44
CXI     equ 0EB9Eh
CXB     equ 0EB9Ch            ; indirizzi delle 22 pagine di cielo alto di questa tappa
cxset:  dec a
        ld hl,XT
        ld de,44
        jr z,cxs2
cxs1:   add hl,de
        dec a
        jr nz,cxs1
cxs2:   ld (CXB),hl
        ret
; A = pagina 0-59 (30 righe, poi le altre 256 colonne), TMZ = meta'
cxp:    ld c,0
        cp 30
        jr c,cxp1
        sub 30
        ld c,4
cxp1:   ld l,a
        add a,10h
        ld b,a
        ld a,l
        sub 4                 ; le prime 5 e le ultime 5 righe sono piene
        jr c,cxp2
        jr z,cxp2
        cp 21
        jr c,cxp3
cxp2:   ld a,l
        cp 15
        ld a,0
        jr c,cxp3
        ld a,21
cxp3:   add a,a
        ld l,a
        ld h,0
        ld de,(CXB)
        add hl,de
        ld a,(hl)
        ld (7000h),a
        inc hl
        ld h,(hl)
        ld d,b
        jp tu_3c
""")
t.r("        add a,39              ; pezzi da 256 in su: cielo alto\n        jp cxp\n","        add a,39              ; pezzi da 256 in su: cielo alto\n        jp cxpo\n")
t.r("        cp 46\n        jr c,tut\n","        cp 46                 ; le tabelle in RAM le copia solo il quadro B: qui il tempo e' poco\n        ret c\n")
t.r("        sub 18\n        jp cxp\n","        sub 18\n        jp cxpo\n")
t.r("; A = pagina 0-59 (30 righe","""cxpo:   ld hl,ORX             ; nel cambio di tappa: righe sparse
        add a,l
        ld l,a
        jr nc,cxpq
        inc h
cxpq:   ld a,(hl)
        jr cxp
ORX:    db %s
; A = pagina 0-59 (30 righe"""%','.join(str((i*23)%60) for i in range(60)))
t.w()
g=T('gioco.asm') if 0 else None
v=T('biv.asm')
v.r("""        add hl,hl
        ld b,80h
        add hl,bc
""","""        add hl,hl
        ld a,c                ; riga vecchia -> nuova
        add a,128
        ld e,a
        ld d,YT/256
        ld a,(de)
        rrca
        ld c,a
        ld b,80h
        add hl,bc
""")
v.r("""        pop de
        ld a,c
        cp (hl)
""","""        ld a,c
        add a,128
        ld e,a
        ld d,YT/256
        ld a,(de)
        rrca
        pop de
        cp (hl)
""")
v.w()
m=T('menu.asm');
a=m.s.index('strada: outr NERO,7');b=m.s.index('jp copiac',a);q=m.s[a:b+9];q2=q.replace('100*128','130*128').replace('ld b,56','ld b,41');assert q2.count('ld b,41')==4;m.s=m.s.replace(q,q2);m.w()
c=T('cuci_b.asm');c.r('CZ:     db 0,0,100,','CZ:     db 0,0,130,');c.r('        sub 103  ','        sub 133  ',2);c.w()
r=T('raster.py');r.r('N=112;TAG=44;MAXB=20','N=%d;TAG=%d;MAXB=20;IDX=%s'%(NN,ym(44),idx))
r.r("n<MAXB+6:","n<18:")
r.r("(0C100h+{K})","(0C100h+{IDX[K]})");r.r("and K>=3 and mu<2*SA","and K>=2 and mu<2*SA");r.r("elif K>=30 and cr<56","elif K>=24 and cr<28");r.r("or cr==56,cr","or cr==28,cr")
r.w()
def val(s,n):
    a=s.index('\n'+n+':\n')+len(n)+3;o=[]
    for l in s[a:].split('\n'):
        k=re.match(r'\s+d[bw] (.*)',l)
        if not k: break
        o+=[int(x) for x in k.group(1).split(',')]
    return o
def metti(s,n,v,w='db',per=24):
    a=s.index('\n'+n+':\n')+len(n)+3;b=a
    for l in s[a:].split('\n'):
        if not re.match(r'\s+d[bw] ',l): break
        b+=len(l)+1
    return s[:a]+''.join('        %s '%w+','.join(map(str,v[k:k+per]))+'\n' for k in range(0,len(v),per))+s[b:]
sg=lambda v:v-256 if v>127 else v
for TT in range(1,16):
    s=open(G+'t%02d/'%TT+'dati.asm').read()
    H=[hw(ym(k)) for k in range(112)]
    s=metti(s,'CORS',[round(.62*h) for h in H]);s=metti(s,'FUO',[round(1.2*h+8) for h in H],'dw',16)
    open(D+'t%02d/'%TT+'dati.asm','w').write(s)
    mis=val(s,'MIS');COL=val(s,'COL')
    b=bytearray(open(G+'t%02d/'%TT+'banchi.bin','rb').read());al=b[(21-4)*8192+2048*7:][:2048]
    q=open(G+'t%02d/'%TT+'dat2.asm').read();VO={}
    for bl in re.finditer(r'((?:lb\d+:\s*)+)db (\d+)\n((?:\s+db .*\n\s+dw COL\+\d+\n)*)',q):
        L=[(tuple(int(x) for x in e[0].split(',')),int(e[1])) for e in re.findall(r'db (.*)\n\s+dw COL\+(\d+)',bl.group(3))]
        for n in re.findall(r'lb(\d+):',bl.group(1)): VO[int(n)]=L
    assert len(VO)==16,sorted(VO)
    sg=lambda v:v-256 if v>127 else v
    inv=[min(range(112),key=lambda c:(abs(ym(c)-y),c)) for y in range(60)]
    t9=[]
    for o_ in (0,1):
        for y in range(60):
            c_=inv[y];z=np.zeros(160,int);ri=-y-1
            for (dy,dx,p,_),co in VO[o_*8+mis[c_]]:
                dy,dx=sg(dy),sg(dx)
                if dy<=ri<dy+16 and dy!=-14:
                    u=np.unpackbits(np.frombuffer(bytes(al[p*8:p*8+32]),np.uint8)).reshape(2,16,8);m_=np.concatenate([u[0],u[1]],1)[ri-dy]>0;z[80+dx:96+dx]|=np.where(m_,COL[co+ri-dy]&15,0)
            be=(0,0);x_=0
            while x_<160:
                if z[x_]:
                    y_=x_
                    while y_<159 and z[y_+1:y_+3].any(): y_+=1
                    while not z[y_]: y_-=1
                    if y_+1-x_>be[0]: be=(y_+1-x_,x_)
                    x_=y_+1
                else: x_+=1
            n_,x_=be
            if n_<3: t9+=[0,0];continue
            v,k=np.unique(z[x_:x_+n_][z[x_:x_+n_]>0],return_counts=True);l4=max(1,min(15,int(round(n_/4))));t9+=[(x_-80+(n_-4*l4)//2)&255,l4<<4|int(v[k.argmax()])]
    u=open(G+'t%02d/'%TT+'cuci.asm').read();open(D+'t%02d/'%TT+'cuci.asm','w').write(metti('\n'+u,'T99',t9)[1:])

# strada nuova
PP=list(map(int,open('./msx2p/perm.txt').read().split()));x=np.arange(512)-255.5;pag=[]
for f in range(2):
    im=np.zeros((NN,512),np.uint8)
    for i in range(NN):
        W=int(round(hw(i)));he=W+round(.13*W);hp=round(.318*W);ht=1 if W<34 else 2 if W<80 else 4;l=np.full(512,1 if f==0 else 2);ax=np.abs(x)
        l[ax<he]=6 if f==0 else 5;l[ax<W]=3 if f==0 else 4
        if f==0: l[(ax>=hp)&(ax<hp+ht)]=5
        if i<4: l[ax<he]=3
        if i<1: l[:]=1 if f==0 else 2
        im[i]=[PP[c] for c in l]
    for m_ in (0,1): z=im[:,256*m_:256*m_+256];pag.append((z[:,0::2]<<4|z[:,1::2]).tobytes())
open(D+'strada_bassa.bin','wb').write((pag[0]+pag[1]).ljust(4*8192,b'\0')+pag[2]+pag[3])
sys.path[:0]=['./v9_hd','./msx2p/g15'];_d=os.getcwd();os.chdir('./v9_hd')
import cielo12 as K,cieli
from PIL import Image,ImageFilter
XP=[];ante=[]
for t in range(1,16):
    im=K.disegna().resize((512,200),Image.BOX) if t==1 else Image.fromarray(cieli.uno(t))
    y0,y1=(58,187) if t==1 else (60,181);sc=(y1-y0)/100
    tutto=im.crop((0,y0-int(round(30*sc)),512,y1)).resize((512,130),Image.LANCZOS)     # riga 30 = riga 0 di prima
    a_=np.asarray(tutto).astype(float)[...,:3];l=np.asarray(tutto.filter(ImageFilter.GaussianBlur(.8))).astype(float)[...,:3];a_=np.clip(a_+(a_-l)*.5,0,255)
    gi=a_[30:]
    if t==1: c1=np.array([24.,70.,176.])
    else: c0=gi[16:24].mean((0,1));l0=max(1,c0@[.3,.59,.11]);c1=c0*min(1.,62/l0)
    me=np.stack([np.convolve(np.pad(np.median(a_,1)[:,q],4,'edge'),np.ones(9)/9,'valid') for q in range(3)],-1)[:,None]   # tinta media di ogni riga
    gi_=a_.copy();y=np.arange(130)[:,None,None]
    g_=np.clip((y-45)/11,0,1);gi_=a_*g_+me*(1-g_)                    # la giunta e' alla riga 46: li' solo la tinta media
    o_,v0=K.codifica(gi_)
    f_=D+'t%02d/banchi.bin'%t;q=bytearray(open(f_,'rb').read());q[4096:25600]=o_[46:,:256].tobytes();q[25600+4096:51200]=o_[46:,256:].tobytes();open(f_,'wb').write(q)
    su=a_[16:46]
    pz=max(range(0,225,16),key=lambda x:su[:,x:x+256].std(1).sum());w=su[:,pz:pz+256].copy();R=32;al=np.linspace(0,1,R)[None,:,None];w[:,:R]=w[:,:R]*al+su[:,pz+256:pz+256+R]*(1-al)
    y=np.arange(30)[:,None,None];f=np.clip((y-4)/6,0,1)*np.clip((25-y)/8,0,1);z_=w*f+me[16:46]*(1-f);k_=np.clip((y+1)/12,0,1);k_[:1]=0;z_=z_*k_+c1*(1-k_)
    # righe 0-4 e 25-29: nessun disegno, ma ognuna con la sua tinta: 2 pagine sole
    o,v_=K.codifica(z_);p=[o[2]]+[o[r_] for r_ in range(5,25)]+[o[27]];XP+=[q_.tobytes() for q_ in p];ante.append(np.concatenate([v_[[2]*5+list(range(5,25))+[27]*5],v0[46:,:256]]))
Image.fromarray(np.concatenate(ante)).save('./tmp/ca/alto.png');os.chdir(_d)
posti=[(b_,p_) for b_,n0,n1 in ((14,0,32),(18,0,32),(23,0,32),(30,0,32),(31,0,32),(94,0,32),(95,0,32),(243,0,32),(13,18,32),(17,18,32),(93,3,32),(242,4,32)) for p_ in range(n0,n1)]
print('pagine di cielo',len(XP),'posti',len(posti));assert len(XP)<=len(posti)
xt=[z for b_,p_ in posti[:len(XP)] for z in (b_,0x80+p_)]
import pickle;pickle.dump((XP,posti),open(D+'alto.pkl','wb'))
gs=open(D+'gioco.asm').read();gs=gs.replace("YT:     db ","XT:\n"+''.join('        db '+','.join(map(str,xt[k:k+44]))+'\n' for k in range(0,len(xt),44))+"        if ($ AND 255)>0\n        ds 256-($ AND 255)\n        endif\nYT:     db ");open(D+'gioco.asm','w').write(gs)
f=T('fai.sh')
U=1-np.arange(NN)/(NN-1);cu=[]
for c in range(-32,33):
    v=np.round(((256+c/32*118*U**2)/2+.25)*256).astype(int);cu.append(np.concatenate([np.diff(v,prepend=0),np.zeros(112-NN,int)]))
cu=(np.array(cu)&65535).astype('<u2').tobytes();cu=cu[:33*224].ljust(8192,b'\0')+cu[32*224:]
open(D+'curve_basse.bin','wb').write(cu)
f.r("import pickle\nfor b_,o_,q in","x=open('curve_basse.bin','rb').read();r[19*8192:19*8192+len(x)]=x\nimport pickle\nfor b_,o_,q in")
for n in ('curva.asm','curva2.asm'):                 # via le righe oltre l'82a
    L=T(n).s.split('\n');o=[];salta=False;tolte=0
    for i,l in enumerate(L):
        if l.strip()=='pop bc' and not salta:
            for z in L[i:i+30]:
                m=re.search(r'ld \(RT\d\+(\d+)\),a',z)
                if m: salta=int(m.group(1))>=2*NN;break
                if 'jp (ix)' in z: break
        if 'jp (ix)' in l: salta=False
        if salta: tolte+=1
        else: o.append(l)
    print(n,'righe tolte',tolte);open(D+n,'w').write('\n'.join(o))
f.r("import pickle\nfor b_,o_,q in","x=open('strada_bassa.bin','rb').read();r[11*8192:11*8192+len(x)]=x\nimport pickle\nfor b_,o_,q in")
f.r("open('OUTRUN2P.ROM','wb').write(r)","XP,po=pickle.load(open('alto.pkl','rb'))\nfor q,(b_,p_) in zip(XP,po):\n    z=b_*8192+p_*256;assert len(set(r[z:z+256]))==1 or b_ in (13,14,17,18),(b_,p_);r[z:z+256]=q\nopen('OUTRUN2P.ROM','wb').write(r)")
f.r("python3 bivio.py > bivio.log || exit 1\n","python3 ./msx2p/bivio_b.py > bivio.log || exit 1\n")
f.r("python3 ./arco2/cartello.py $PWD/ 0 4 13 || exit 1","python3 ./msx2p/cartello_b.py $PWD/ 0 4 13 130 || exit 1")
f.w()
