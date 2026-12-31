import re
s=open('./msx2p/b2_fai.py').read()
def r(a,b,n=1):
    global s
    assert s.count(a)==n,(s.count(a),a[:90]);s=s.replace(a,b)
r("./msx2p/g15/';","./trb/g15/';");s=s.replace("./msx2p/b2/","./trb/b2/").replace(".replace('/msx2p/g15','/msx2p/b2')",".replace('/trb/g15','/trb/b2')").replace("./msx2p/perm.txt","./trb/b2/perm.txt")
# --- gioco
i=s.index('g.r("        call pali\\n        ld b,1');j=s.index('g.r("        call cku\\n        ld b,3');s=s[:i]+s[j:]
r(';g.r("        outr 95-12,19","        outr 95+SHY-12,19")','')
r('g.r("        cp 84\\n","        cp 84+SHY\\n",2)','g.r("        sub 84\\n        cp 127\\n","        sub 84+SHY\\n        cp 127-SHY\\n",2);g.r("        add a,84\\n        ld (de),a\\n","        add a,84+SHY\\n        ld (de),a\\n",2)')
i=s.index('g.r("""        inc l\n        inc l\n        ld a,(hl)             ; riga del piede');j=s.index('g.r("""        add hl,de\n        sra h                 ; meta',i);s=s[:i]+s[j:]
i=s.index('g.r("""        ld a,c\n        add a,a\n        ld l,a\n        ld b,0\n        ld a,(hl)');j=s.index("print('letture del centro'",i)
s=s[:i]+'''g.r("""        ld a,c
        add a,a
        ld l,a
        ld b,0
        ld e,(hl)
""","""        ld a,c                ; riga vecchia (distanza) -> riga nuova
        add a,128
        ld l,a
        ld h,YT/256
        ld l,(hl)
        ld a,(RTN+1)
        ld h,a
        ld b,0
        ld e,(hl)
""",2)
g.r("        rept 80\\n        pop bc\\n","        rept 50\\n        pop bc\\n")
for k_,a_ in (("LI_A2   equ 2378-500","LI_A2   equ 2378+490-500"),("LI_MA2  equ 2378-75","LI_MA2  equ 2378+490-75"),("LI_B2   equ 2374-90","LI_B2   equ 2374+490-90"),("TA95    equ 2374-24","TA95    equ 2374+490-24"),("TB95    equ 2374-24","TB95    equ 2374+490-24")): g.r(k_,a_)
g.r("cp TETM\\n        jr c,prl2","cp TETM\\n        jr c,prl2")
'''+s[j:]
i=s.index('g.r("""        call DISEGNA\n        jp QA');j=s.index('g.r("ferr2:',i)
s=s[:i]+'''g.r("        ld de,LI_MA2\\n        call malin\\n","        call coltar\\n        ld de,LI_MA2\\n        call malin\\n")
g.r("BNUC    equ 28\\n","""BNUC    equ 28
; nel raster ora c'e' posto per 18 file di colori (6+12): le altre qui, col cielo in vista (memoria intrecciata: un byte si' e uno no)
coltar: ld a,(NB)
        sub 12
        ret c
        ret z
        ld b,a
        ld a,7
        out (99h),a
        ld a,8Eh
        out (99h),a
        ld a,(SCB)
        xor 1
        add a,40h             ; posti 26-31
        ld e,a
        ld d,5Bh
        ld hl,BA+76
ct1:    push bc
        push hl
        ld a,(hl)
        inc l
        ld h,(hl)
        ld l,a
        ld c,98h
        rept 16
        ld a,e
        out (99h),a
        ld a,d
        out (99h),a
        inc e
        inc e
        outi
        endm
        pop hl
        ld a,l
        add a,6
        ld l,a
        pop bc
        djnz ct1
        ret
""")
'''+s[j:]
i=s.index('g.r("""        ld a,(SGO)\n        or a\n        jr z,cb3');j=s.index("for i_ in range(1,16):                               # fumo",i);s=s[:i]+s[j:]
r("g.w()\nt=T('tras.asm')",'''g.r("""        ld (ARCF),a
        ld (GFA),a
        ld a,15
""","""        ld (ARCF),a
        ld (GFA),a
        ld a,(POSA)           ; testacoda: la prima vista nel posto della posa che non si vede
        cp 2
        ld a,0
        adc a,a
        ld (GSL),a
        ld a,15
""")
g.r("""        ld (iy+1),h
        ; tamponamento
""","""        ld (iy+1),h
        ld a,c                ; all'orizzonte si vedrebbero solo le ruote
        cp 2
        jr nc,uax
        ld (iy+1),128
uax:    ; tamponamento
""")
g.r("        add a,9\\n","        add a,10\\n")
g.w()
t=T('tras.asm')''')
# --- tras
r("NTU     equ 2*(23+168+8+18)\",\"NTU     equ 2*(23+168+8+18+60)","NTU     equ 2*(23+168+8+18+8)\",\"NTU     equ 2*(23+168+8+18+8+60)")
s=s.replace("add a,39  ","add a,31  ")
i=s.index('t.r("""        ld c,0\n        cp 16');j=s.index('t.r("        add a,10h\\n        ld b,a',i)
s=s[:i]+'''t.r("""        ld c,4
        cp 8
        ld d,13
        ld b,a
        ld a,d
        jr nc,tu_5b
""","""        cp 8
        jr c,cx_9
        sub 8
        jp cxpo
cx_9:   ld b,a
""")
'''+s[j:]
r('t.r("        sub 18\\n        jp cxp\\n","        sub 18\\n        jp cxpo\\n")\n','')
r("a=m.s.index('strada: outr NERO,7')","a=m.s.index('strada: ld hl,1')")
i=s.index("c=T('cuci_b.asm')");j=s.index("r=T('raster.py')");s=s[:i]+s[j:]
r("(NN,ym(44),idx)","(NN,28,idx)");r("r.r('N=112;TAG=44;MAXB=20'","r.r('N=112;TAG=40;MAXB=20'")
r('cr<28");r.r("or cr==56,cr","or cr==28,cr")','cr<56")')
# --- dati
r("[round(1.2*h+8) for h in H]","[round(1.5*h+8+max(0,k-40)*1.1) for k,h in enumerate(H)]")
i=s.index("    mis=val(s,'MIS')");j=s.index("# strada nuova");s=s[:i]+'\n'+s[j:]
i=s.index("PP=list(map(int,open(");j=s.index("sys.path[:0]=",i)
s=s[:i]+'''sys.path.insert(0,'./trb');import linee
_g=linee.pagine();open(D+'strada_bassa.bin','wb').write((_g[0]+_g[1]).ljust(4*8192,b'\\0')+_g[2]+_g[3])
'''+s[j:]
i=s.index("posti=[(b_,p_)");j=s.index("print('pagine di cielo'",i)
s=s[:i]+'''_r=open(G+'OUTRUNTR.ROM','rb').read()
posti=[(b_,p_) for b_ in (14,18) for p_ in range(32)]+[(b_,p_) for b_ in (13,17) for p_ in range(18,32)]+[(b_,p_) for b_ in (94,93,243,90,63,28,27,244)+tuple(range(103,216,8)) for p_ in range(32) if set(_r[b_*8192+256*p_:b_*8192+256*p_+256])=={255}]
'''+s[j:]
r("np.concatenate([np.diff(v,prepend=0),np.zeros(112-NN,int)])","np.concatenate([v,np.zeros(112-NN,int)])")
r("cu=(np.array(cu)&65535).astype('<u2').tobytes();cu=cu[:33*224].ljust(8192,b'\\0')+cu[32*224:]","cu=(np.array(cu)&65535).astype('<u2').tobytes()")
i=s.index("for n in ('curva.asm'");j=s.index('f.r("import pickle\\nfor b_,o_,q in","x=open(\'strada_bassa',i);s=s[:i]+s[j:]
s=s.replace("OUTRUN2P.ROM","OUTRUNTR.ROM").replace("./msx2p/bivio_b.py","./trb/bivio_b.py").replace("cartello.py $PWD/ 0 4 13 ||","cartello.py $PWD/ 0 4 8 ||").replace("$PWD/ 0 4 13 130","$PWD/ 0 4 8 130")
s=s.replace("b_ in (13,14,17,18)","b_ in (13,14,17,18)")
r('''cxset:  dec a
        ld hl,XT
        ld de,44
        jr z,cxs2
cxs1:   add hl,de
        dec a
        jr nz,cxs1
cxs2:   ld (CXB),hl
        ret
''','''cxset:  ld b,a                ; copia in RAM gli indirizzi della tappa
        ld a,XTB
        ld (7000h),a
        ld hl,XTI-44
        ld de,44
cxs1:   add hl,de
        djnz cxs1
        ld de,CXB
        ld bc,44
        ldir
        ret
''');r("CXB     equ 0EB9Ch            ; indirizzi delle 22 pagine","CXB     equ 0E5A0h            ; indirizzi delle 22 pagine");r("        ld de,(CXB)\n","        ld de,CXB\n")
i=s.index('gs=gs.replace("YT:     db "');j=s.index("open(D+'gioco.asm','w').write(gs)",i)
s=s[:i]+'''xb,xp=[posti[k] for k in range(len(XP),len(posti)-2) if posti[k+2]==(posti[k][0],posti[k][1]+2)][0];gs=gs.replace("YT:     db ","XTB     equ %d\\nXTI     equ 0%04Xh\\nYT:     db "%(xb,0x8000+256*xp));XP+=[bytes(xt)[k*256:k*256+256].ljust(256,b'\\0') for k in range(3)];_n=len(XP)-3;posti=posti[:_n]+[(xb,xp+k) for k in range(3)];pickle.dump((XP,posti),open(D+'alto.pkl','wb'));'''+s[j:]
open('b2_tr.py','w').write(s+'''
# programmi dell'R800 e strumenti: girano su b2
v=open(D+'vars.asm').read();assert 'MAXB  equ 20' in v;open(D+'vars.asm','w').write(v.replace('MAXB  equ 20','MAXB  equ 18'))
subprocess.run(['python3','./trb/auto_tr.py'],cwd=D,check=True)
q=open(D+'fai.sh').read();q=q.replace('./trb/g15','./trb/b2');open(D+'fai.sh','w').write(q)
''')
b=open('./msx2p/bivio_b.py').read().replace('./msx2p/b2/','./trb/b2/').replace('./msx2p/perm.txt','./trb/b2/perm.txt')
o=open('g15/bivio.py').read();l=[x for x in o.split('\n') if 'r=RS[min(s,NS)]' in x][0];m=[x for x in b.split('\n') if 'r=RS[min(s,NS)]' in x][0];b=b.replace('float(round(4+1.65*i))','float(np.floor(4+1.65*i+.5))');assert 'np.floor(4+1.65' in b;open('bivio_b.py','w').write(b.replace(m,l))
# --- linee.py
q=open('./msxtr/linee.py').read().replace('or/msxtr','or/trb').replace("D=H+'g15/'","D=H+'b2/'")
def z(a,b,n=1):
    global q
    assert q.count(a)==n,(q.count(a),a);q=q.replace(a,b)
z("N=112","N=112;M=82");z("W=[4+i for i in range(N)]","W=[R(4+1.65*i) for i in range(N)]");z("for i in range(N)]) for f in (0,1)])","for i in range(M)]) for f in (0,1)])")
z("HT=[max(1,R(.036*w))","HT=[min(4,max(1,R(.036*w)))");z("2*N*128","2*M*128");z("for i in range(5,N):","for i in range(5,M):",3);z("100+i&63|64","130+i&63|64",2);z("S[a,5:]","S[a,5:M]")
z("    return bytes(T),bytes(KO),bytes(LI)","    IDX=[int(round(k*111/81)) for k in range(M)];LI[96*16:96*16+M]=bytes(IDX)      # riga nuova -> vecchia, per le strisce\n    return bytes(T),bytes(KO),bytes(LI)")
z('x=int(d[0][0]) if len(d[0]) else 0','x=int(d[0][0]) if len(d[0]) else 127+l');z('x=int(d[0]) if len(d) else 64+128*l;x=min(x,128*l+125)','x=min(int(d[0]),128*l+125) if len(d) else 125+3*l');z('set(k)<={x} for k in d','set(k)<={x} for k in d')
open('linee.py','w').write(q)
# --- linee.asm
q=open('./msxtr/linee.asm').read()
z("        ld e,111\n","        ld e,81\n");z("        ld b,111\n","        ld b,81\n",2);z("        add a,111\n","        add a,81\n");z("        add a,100\n","        add a,130\n",2)
z("        ld h,0C1h\n        ld l,b\n        ld a,(hl)\n","        ld h,96h              ; riga vecchia: decide la striscia\n        ld l,b\n        ld l,(hl)\n        ld h,0C1h\n        ld a,(hl)\n")
z("        cp 100\n        jp nc,rip9\n","        cp 70\n        jp nc,rip9\n");z("        ld c,111              ; quante","        ld c,81               ; quante");z("        sub 40\n","        sub 28\n");z("        ld c,40\n","        ld c,28\n");z("        cp 40\n","        cp 28\n");z("        ld c,111-41\n","        ld c,81-29\n")
open('linee.asm','w').write(q)
# --- grandi.asm
q=open('./msxtr/grandi.asm').read()
z("""        ld a,(ix+2)           ; che casella e': dalla riga
        sub 101
        ld c,a
""","""        ld c,(ix+2)           ; che casella e': dalla riga
""")
z("gr12:   ld a,(hl)\n        cp c\n","gr12:   ld e,(hl)             ; riga vecchia -> riga sullo schermo\n        inc e\n        ld d,YT/256\n        ld a,(de)\n        cp c\n")
z("RIGT    equ 100\n","RIGT    equ 130\n");z("        cp 142\n        jr c,vo4\n        ld c,141\n","        cp 160\n        jr c,vo4\n        ld c,159\n");z("        cp 99\n        jr nc,vo7\n","        cp 129\n        jr nc,vo7\n");z("        cp 83\n        jr c,vo5a\n","        cp 113\n        jr c,vo5a\n")
z("        cp 84\n        jr c,vo9\n","        cp 114\n        jr c,vo9\n");z("        cp 125\n","        cp 143\n");z("        sub 84\n        cp 80  ","        sub 114\n        cp 50  ");z("        ld a,100\n        ld (de),a             ; DY","        ld a,130\n        ld (de),a             ; DY")
z("        ld b,CAPU\n        call pezzi\n        ld a,CAPU\n        sub b\n","        ld a,(NSOT)           ; molti sprite sotto: il tempo del quadro A serve ai loro colori\n        cp 15\n        ld b,CAPU\n        jr c,gr8b\n        ld b,3\ngr8b:   push bc\n        call pezzi\n        pop af\n        sub b\n")
z("        ld b,18\n","        ld b,20\n");z("ab4b:   ld a,b\n        cp 10\n        jr c,ab4c\n        sub 9\n","ab4b:   ld a,b\n        cp 11\n        jr c,ab4c\n        sub 10\n")
i=q.index("        ld a,(LEV)            ; il fumo per ultimo");j=q.index("ab1:    ld hl,(BIS)");q=q[:i]+'''        ld hl,FUNO            ; fumo: posti fissi davanti alla Ferrari (sotto in gioco.asm); con un'auto di fianco niente
        ld (FUP),hl
        ld a,(SGO)
        or a
        jr z,ab1
        ld a,(CRA)
        or a
        jr nz,ab1
        ld hl,OC+1
        call fuv
        jr nc,ab1
        ld hl,OC+7
        call fuv
        jr nc,ab1
        ld a,(CONT)           ; due sbuffi alle ruote
        and 6
        add a,a
        ld c,a
        add a,a
        add a,c
        ld c,a
        ld b,0
        ld hl,FUMI
        add hl,bc
        ld (FUP),hl
        jr ab1
fuv:    ld a,(hl)             ; riporto = non da' fastidio
        cp 128
        ccf
        ret c
        inc l
        inc l
        ld a,(hl)
        cp 75
        ret
'''+q[j:]
open('grandi.asm','w').write(q)
q=open('./msxtr/seg8.py').read().replace('or/msxtr','or/trb').replace("H+'g15/gioco.sym'","H+'b2/gioco.sym'");z("ARCF CKS","FUNO FUP CRA ARCF CKS");z("NSOT equ","YT equ 0%sh\\nNSOT equ");z("%sy['NB'])","%(sy['YT'],sy['NB']))");open('seg8.py','w').write(q)
