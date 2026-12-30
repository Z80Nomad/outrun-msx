# genera la versione turbo R (msxtr/g15) da quella MSX2+: stessi file, con i conti passati all'R800
import subprocess,re,os,sys
S='./msx2p/g15_v11_prima_alberi2/';D='./msxtr/g15/'
subprocess.run('rm -rf %s; cp -r %s %s'%(D[:-1],S[:-1],D[:-1]),shell=True,check=True)
subprocess.run('cp -r ./msxtr/tappe/t?? %s'%D,shell=True,check=True)
class T:
    def __init__(s,n): s.n=n;s.s=open(D+n).read()
    def r(o,a,b,n=1): assert o.s.count(a)==n,(o.n,o.s.count(a),a[:90]);o.s=o.s.replace(a,b)
    def w(o): open(D+o.n,'w').write(o.s)
sy=lambda f,n:int(re.search(r'^%s\s+equ\s+(\d+)'%n,open(D+f).read(),re.M).group(1))
bcur=sy('banchi.asm','BCUR');t=open(D+'biv.asm').read()+open(D+'bivio.asm').read()+open(D+'gioco.asm').read()+open(D+'vars.asm').read();bbiv=int(re.search(r'^BBIV\s+equ\s+(\d+)',t,re.M).group(1))
H='./msxtr/';open(H+'nuc.asm','w').write('BCUR equ %d\nBBIV equ %d\n'%(bcur,bbiv)+open(H+'nucleo.asm').read())
subprocess.run(['pasmo','nuc.asm','nucleo.bin','nucleo.sym'],cwd=H,check=True)
ns=dict(re.findall(r'^(\S+)\s+EQU 0?([0-9A-F]+)H',open(H+'nucleo.sym').read(),re.M));nb=open(H+'nucleo.bin','rb').read();print('nucleo',len(nb),'in alto',int(ns['trf'],16)-int(ns['tr0'],16))
g=T('gioco.asm')
# curve riga per riga (112 voci): bordi e linee senza gradini a coppie
a=g.s.index("        ld h,0\n        add hl,hl             ; x144");b=g.s.index("        ld de,8000h\n        add hl,de\n        ld (TMP),sp",a)
g.s=g.s[:a]+"""        rrca                  ; x224
        rrca
        rrca
        ld h,a
        and 0E0h
        ld e,a
        ld a,h
        and 1Fh
        ld d,a
        ld h,l
        ld l,0
        or a
        sbc hl,de
"""+g.s[b:]
a=g.s.index("        ld hl,0\n        ld a,(RTN+1)\n        cp RT1/256\n        jp z,cal1");b=g.s.index("; ---- elenchi degli sprite per la geometria")
def riga_(n): return """        rept %d
        pop bc
        add hl,de
        ld a,l
        add a,c
        ld c,a
        exx                   ; la frazione, per linee.asm
        ld (de),a
        inc e
        exx
        ld a,h
        adc a,b
        rl c                  ; riporto = mezzo passo: 1 punto
        ld c,a
        ld b,TB/512
        rl b
        ld a,(bc)
        exx
        ld (hl),a
        inc l
        exx
        set 2,b
        ld a,(bc)
        exx
        ld (hl),a
        inc l
        exx
        endm
"""%n
g.s=g.s[:a]+"""        exx
        ld hl,(RTN)
        ld l,0
        ld a,(FRB)            ; frazioni: 7F10h o 7F90h, una volta per uno (RAM: qui gira solo l'R800)
        xor 80h
        ld (FRB),a
        or 10h
        ld e,a
        ld a,7Fh
cl_g:   ld d,a
        exx
        ld hl,0
"""+riga_(32)+"        ld sp,(SPR)\n"+riga_(80)+"        ld sp,(TMP)\n        ret\n"+g.s[b:]
g.r("        dw INIZIO,0,0,0,0,0,0\n","        dw INIZIO,0,0,0,0,0,0\nR8      equ 0EA80h            ; fa fare HL all'R800\nR8M     equ 0%sh\n"%ns['R8M'])
g.r("        cp 2\n        jp nc,okm\n        ; serve un MSX2+\n","        cp 3\n        jp nc,okm\n        ; serve un turbo R\n")
g.r('"SERVE UN MSX2+"','"SERVE UN MSX TURBO R"')
g.r("        ld (6800h),a\n        call fmpac\n","        ld (6800h),a\n        ld a,BNUC             ; RAM veloce e R800\n        ld (7000h),a\n        ld hl,8C00h\n        ld de,0C000h\n        ld bc,1024\n        ldir\n        call 0C000h\n        call fmpac\n")
g.r("ra_9:   di\n        jp TITOLO\n","""ra_9:   di
        in a,(0A8h)           ; adesso in pagina 0 c'e' la RAM: anche nei due stati di R8
        and 3
        ld b,a
        ld hl,R8M+1
        ld a,(hl)
        and 0FCh
        or b
        ld (hl),a
        inc hl
        ld a,(hl)
        and 0FCh
        or b
        ld (hl),a
        jp TITOLO
""")
g.r("        call fisica\n        call costrt\n","        ld hl,gfis\n        call R8\n",2)
g.r("        ld a,(BFA)\n        ld hl,CRA\n        or (hl)\n        call z,suoni\n        ld a,(CRA)\n        or a\n        call z,stridio\n","")
g.r("        call musica\n        ld a,12\n","        ld a,12\n")
g.r("        ld a,(BFA)\n        ld hl,CRA\n        or (hl)\n        call nz,suoni\n        ld a,(CRA)\n        or a\n        call nz,stridio\n","        out (0E6h),a          ; da qui si conta il tempo\n        call musica\n        call suoni\n        call stridio\n")
g.r("        call calc\n        call pali\n        ld b,1\n","        ld hl,gcalc\n        call R8\n        ld b,1\n")
g.r("        ld a,(CRA)\n        or a\n        push af\n        call z,traffico\n        pop af\n        call nz,testac\n        call pali2\n        call costrb\n","        ld a,(CRA)\n        or a\n        call nz,testac\n        ld hl,gcosb\n        call R8\n        in a,(0E7h)           ; il cruscotto solo se avanza tempo (tic da 1 ms)\n        cp 3\n        call c,cifre\n")
g.r("        ld a,(NB)             ; con lo schermo pieno il cruscotto aspetta un giro\n        cp 13\n        call c,cifre\n","")
g.r("calc:   ld a,BCUR\n        ld (7000h),a\n        inc a\n        ld (7800h),a\n","""gfis:   call fisica
        jp costrt
gcalc:  call calc
        jp pali
gcosb:  ld a,(CRA)
        or a
        call z,traffico
        call pali2
        jp costrb
BNUC    equ 28
; pagina 2: banchi A e A+1, dalla cartuccia (Z80) o gia' copiati in RAM (R800)
pag2:   push af
        ld a,(R8M)
        or a
        jr nz,pg1
        pop af
        ld (7000h),a
        inc a
        ld (7800h),a
        ret
pg1:    pop af
        cp BCUR
        ld a,5
        jr z,pg2
        ld a,7
pg2:    out (0FEh),a
        ret
calc:   ld a,BCUR
        call pag2
""")
g.w()
b=T('biv.asm')
b.r("bvbk:   ld a,BBIV\n        ld (7000h),a\n        inc a\n        ld (7800h),a\n        ret\n","bvbk:   ld a,BBIV\n        jp pag2\n")
b.r("        ld a,BCUR             ; la curva di nuovo al suo posto\n        ld (7000h),a\n        inc a\n        ld (7800h),a\n","        ld a,BCUR             ; la curva di nuovo al suo posto\n        call pag2\n")
b.w()
P9='./msx2p/g15/'
for _n in ('menu.asm','schermi.asm','schermi.bin','inizio.pkl'): open(D+_n,'wb').write(open(P9+_n,'rb').read())      # autoradio
open(D+'sema.asm','w').write(open(P9+'sema.asm').read());open(D+'cartello.asm','w').write(open(P9+'cartello.asm').read())
s=T('sema.asm')
s.r("NCKL    equ 6 ","NCKL    equ 8 ");s.r("NSU     equ 3 ","NSU     equ 6 ");s.r("NSR     equ 3\n","NSR     equ 0\n")
s.w()
c=T('cartello.asm')      # gli elenchi li fa l'R800: quadri nel segmento 6 (vicini a 8000h, lontani a A000h)
c.r("        jr c,ac0\n        ld (7000h),a\n","        jr c,ac0\n        ld a,6\n        out (0FEh),a\n") if "        jr c,ac0\n        ld (7000h),a\n" in c.s else c.r("        jp c,ac0\n        ld (7000h),a\n","        jp c,ac0\n        ld a,6\n        out (0FEh),a\n")
c.r("        ld a,BARC\n        ld (7000h),a\n        ld h,85h\n","        ld a,6\n        out (0FEh),a\n        ld h,0A5h\n")
c.r("        and 0Fh\n        add a,90h\n","        and 0Fh\n        add a,0B0h\n")
i=c.s.index("; i pali nella riga persa");j=c.s.index("ak4:    push de",i);c.s=c.s[:i]+c.s[j:]
c.r("        sub c\n        db 0FDh\n        ld h,a\n        ret\n; A voci","        sub c\n        db 0FDh\n        ld h,a\n        ld hl,8018h           ; i pali nella riga persa\n        jp s8\n; A voci")
c.r(", 7Bh,4,6,9Bh\n",", 7Bh,4,6,9Bh, 83h,0,6,9Bh, 83h,4,6,9Bh\n")
c.w()
# ---------------- oggetti grandi
v=T('vars.asm');v.r("MAXT  equ 13","MAXT  equ 22");v.s+="""
LIBP    equ 0EBE8h            ; libreria degli oggetti grandi: come LIBS, visto da tutti
LIBT    equ 0EBE9h
DLR     equ 0EBEAh            ; tabella dei disegni lontani (registro 6): quella che si vede
PTN     equ 0EBEBh            ; quella del prossimo scambio
""";v.w()
g=T('gioco.asm')
g.r("        ld de,7700h           ; al cambio di modo della riga 99 il video legge qui, per un attimo, i posti degli sprite: niente fantasmi\n        ld c,0\n        call vuota\n","        ld de,7700h           ; al cambio di modo della riga 99 il video legge qui, per un attimo, i posti degli sprite: niente fantasmi\n        ld c,0\n        call vuot8            ; solo 128: di piu' si rovinano frecce e semaforo\n")
g.r("vu1:    ld a,217\n        out (98h),a\n        dec bc\n        ld a,b\n        or c\n        jr nz,vu1\n        ret\n","vu1:    ld a,217\n        out (98h),a\n        dec bc\n        ld a,b\n        or c\n        jr nz,vu1\n        ret\nvuot8:  call vset\n        ld bc,128\n        jr vu1\n")
g.r("        call pali2\n        jp costrb\nBNUC","""        call pali2
        ld hl,8000h           ; oggetti grandi
        call s8
        jp costrb
; R800: chiama HL nel segmento 8
s8:     ld a,8
        out (0FEh),a
        jp (hl)
; Z80: chiama HL nel segmento 8 (pagina 2 in RAM, pagina 1 resta cartuccia)
zz:     ld a,(R8M+1)
        and 30h
        ld b,a
        ld a,(R8M+2)
        and 0CFh
        or b
        out (0A8h),a
        call s8
        ld a,(R8M+2)
        out (0A8h),a
        ret
; un pezzo della libreria
carlib: ld hl,800Fh
        call zz
        ld hl,fettar
        jp R8
fettar: ld hl,8015h
        jr s8
; mentre si cambia tappa in corsa
carlt:  ld a,(LIBP)
        dec a
        cp 2
        ret nc
        jr carlib
; tabelle dei disegni per il raster, prima di aspettare la riga
prdis:  ld a,(PSA)
        ld e,a
        ld d,0
        ld hl,tpos
        add hl,de
        ld a,(hl)
        ld (PG6),a
        ret
; copia con il chip video, HL = 15 registri
copvd:  push hl
        outr 32,17
        pop hl
        ld bc,0F9Bh
        otir
cvd1:   call fatto
        jr c,cvd1
        ret
CVD1:    db 0,0,224,0,0,0,232,0,0,1,8,0,0,0,0D0h
CVD2:   db 0,0,240,2,0,0,0,1,0,1,14,0,0,0,0D0h
CVD3:   db 0,0,240,2,0,0,0,3,0,1,14,0,0,0,0D0h
BNUC""")
g.r("        ld a,(NT)\n        ld hl,TA\n        call colori\n","        ld a,(NT)\n        cp 17\n        jr c,so1\n        ld a,16\nso1:    ld hl,TA\n        call colori\n")
g.r("ps1:    rept 20\n","ps1:    rept 22\n")
g.r("posiz:  ld b,a                ; A voci da HL: si entra a meta' della fila, senza conti\n        ld a,20\n","posiz:  ld b,a                ; A voci da HL: si entra a meta' della fila, senza conti\n        ld a,22\n")
g.r("tpos:   db 30,31,62,63,15\n","tpos:   db 30,31,62,63,15,30,15\n")
g.r("        ld a,95\n        call attendi\n","        call prdis\n        ld a,95\n        call attendi\n",2)
g.r("        call sotto\n        call tpal\n","        call sotto\n        ld hl,8009h\n        call zz\n        call tpal\n")
g.r("        ld b,1\n        call tuc\n","        call carlt\n        ld hl,800Ch\n        call zz\n        ld hl,801Bh\n        call zz\n        ld b,1\n        call tuc\n")
g.r("cs1:    push bc\n        ld a,(ix+3)\n","cs1:    push bc\n        ld a,(ix+3)\n        or a\n        ld hl,8003h\n        jp m,cs1g\n")
g.r("        call palo\n        call metti1\n","        call palo\n        call metti1\n        jr cs1h\ncs1g:   call s8\ncs1h:\n")
g.r("cs4:    push bc\n        ld a,(ix+3)\n","cs4:    push bc\n        ld a,(ix+3)\n        or a\n        ld hl,8006h\n        jp m,cs4g\n")
g.r("        ld hl,OGB\n        call palo\n        call metti2\n","        ld hl,OGB\n        call palo\n        call metti2\n        jr cs4h\ncs4g:   call s8\ncs4h:\n")
g.r("        outr 1Ch,6            ; disegni a E000h\n","        ld a,(DLR)            ; disegni a E000h o E800h\n        and 20h\n        ld a,1Ch\n        jr z,ra2\n        inc a\nra2:    out (99h),a\n        ld a,86h\n        out (99h),a\n")
g.r("        ld de,0E000h\n        ld bc,8*256\n        call lungo\n        push hl\n","        ld de,0E000h\n        ld bc,8*256\n        call lungo\n        push hl\n        ld hl,CVD1\n        call copvd\n")
g.r("        ld de,7800h\n        ld bc,8*256+4\n        call lungo\n","        ld de,7800h\n        ld bc,8*256+4\n        call lungo\n        ld hl,CVD2\n        call copvd\n        ld hl,CVD3\n        call copvd\n        ld a,(TAP)\n        ld (LIBT),a\n        ld hl,8012h\n        call zz\nclb1:   call carlib\n        call tic\n        ld a,(LIBP)\n        cp 3\n        jr nz,clb1\n")
g.s=g.s.replace("        ld a,12\n        call attendi\n","        ld a,13\n        call attendi\n")
g.r('gcalc:  call calc\n        jp pali\n','gcalc:  call calc\n        call pali\n        ld hl,801Eh           ; la riga 99\n        jr s8\n')
g.r('        ld hl,SCA\n        ld a,(hl)\n        xor 1\n','        ld a,(PTN)            ; e la tavola dei disegni, se e pronta\n        ld (DLR),a\n        ld hl,SCA\n        ld a,(hl)\n        xor 1\n')
i_=g.s.index("costrb: ld iy,MAXB*256");j_=g.s.index("cb2:    ld ix,OL\n",i_)
g.s=g.s[:i_]+"costrb: ld hl,8021h           ; fumo e auto: vedi autob in grandi.asm\n        call s8\n"+g.s[j_:]
g.r("        ld (NB),a\n        ; pronto\n","        ld (NB),a\n        ld hl,8024h\n        call s8\n")
g.r("        call costrt\n        call costrb\n","        call costrt\n        ld hl,costrb\n        call R8\n")
g.r("        cp 84\n        jr c,vs2\n","        sub 84\n        cp 127\n        jr nc,vs2\n        add a,84\n")
g.r("        cp 84\n        jr c,lt2\n","        sub 84\n        cp 127\n        jr nc,lt2\n        add a,84\n")
g.r("        ld (hl),a\n        call regalto\n","        ld (hl),a\n        ld a,(MGN)\n        ld (MGS),a\n        call regalto\n        call magr\n")
g.r("        call regalto\n        ld b,1\n        call tuv2\n","        call regalto\n        call magr\n        ld b,1\n        call tuv2\n")
g.r("costrt: ld a,(ARCF)           ; l'arco di partenza ha gia' fatto l'elenco di sopra\n        or a\n        ret nz\n","costrt: ld a,(ARCF)           ; il cartellone ha gia' fatto l'elenco di sopra\n        or a\n        ret nz\n        ld (MGN),a\n")
g.r("        ld b,3\n        call tuta\n","        call cku\n        ld b,3\n        call tuta\n")
g.r("        ld (BDT),a\n        ld (BFA),a\n        outr 0,15\n","        ld (BDT),a\n        ld (BFA),a\n        ld (CKS),a\n        ld (MGN),a\n        ld (MGS),a\n        outr 0,15\n")
g.r("fr_2:   ld a,(RAMO)\n",'fr_2:   ld a,(TRA)            ; la tappa nuova arriva: via la freccia\n        or a\n        jr nz,cs0\n        ld a,(RAMO)\n')
g.w()
t=T('tras.asm')
t.r("        ld a,1\n        ld (TRA),a\n        ret\n; colori:","        ld a,1\n        ld (TRA),a\n        ld a,(TNX)\n        ld (LIBT),a\n        ld hl,8012h\n        jp zz\n; colori:")
t.r("NTV     equ 23\n","NTV     equ 25\n")
k=t.s.index("        db 6\n        dw 39200,31008\n        db 4,224,0\n");t.s=t.s[:k]+''.join("        db 6\n        dw %d,%d\n        db %d,224,0\n"%(39200+224*i,0x8120+224*i,c) for c in (0,4) for i in range(5))
t.r("NTU     equ 2*(23+168+8+18)\n","NTU     equ 2*(23+168+8+18+8)\n")
t.r("tu_5:   sub 176 ","tu_5:   cp 194                ; seconda tabella di sopra, e la riga 13 dell'altra pagina\n        jr nc,tu_7\n        sub 176 ")
t.r("tu_6:   or 80h\n        ld h,a\n        ld a,d\n        cp 2\n","tu_6:   or 80h\n        ld h,a\n        ld a,d\n        cp 13\n        jr nz,tu_6b\n        bit 2,c\n        jp nz,tu_3c\ntu_6b:  cp 2\n")
t.r("tu_8:   cp 15\n","""tu_7:   sub 194
        ld c,4
        cp 8
        ld d,13
        ld b,a
        ld a,d
        jp nc,tu_5b
        ld c,0
        ld a,b
        add a,0E8h
        ld b,a
        sub 0E8h-168
        jp tu_3b
tu_8:   cp 15
""")
t.r("tvu:    ld a,(TRA)\n","tvu:    ld a,(CKS)\n        or a\n        jp nz,ckv\n        ld a,(TRA)\n")
t.r("        ld a,2\n        ld (TRA),a\n        ret\n","        ld a,2\n        ld (TRA),a\n        jp ckini\n")
t.r("        call setl\n        jp piutem\n","        call setl\n        call ckfin\n        jp piutem\n")
t.w()
r_=T('raster.py')
r_.r("""        ld a,(PSA)
        ld e,a
        ld d,0
        ld hl,tpos_
        add hl,de
        ld a,(hl)
        ld (PG6),a
""","""        ld a,(DLR)
        ld e,a
""")
r_.r("        ld a,2Fh\n","        ld a,e\n");r_.r("TAG=44","TAG=40");r_.r("pad(int(R['RITB1' if w else 'RIT1']))","pad(int(R['RITB1' if w else 'RIT1'])+56)")
r_.r("""mu+=1
            elif K!=TAG and n<MAXB+6:""","""mu+=1
                elif K>=30 and cr<56 and K!=TAG:      # riga 99: 8 comandi HMMV, 7 righe l'uno
                    if cr==0 and not cp_: L+=['exx','ld hl,0F0A0h','ld c,9Bh','exx'];t+=27;cp_=1
                    elif cr%7==0: L+=['ld a,36','out (99h),a','ld a,91h','out (99h),a'];t+=40+2*w;cr+=1
                    else: L+=['exx','outi','outi','exx'];t+=46+2*w;cr+=1
            elif K!=TAG and n<MAXB+6:""")
r_.r("n=0;g=0;tot=0;mu=0","n=0;g=0;tot=0;mu=0;cr=0;cp_=0")
r_.r("        assert mu==2*(SA if q=='A' else SB),mu","        assert q=='B' or cr==56,cr\n        assert mu==2*(SA if q=='A' else SB),mu")
_a="        ld a,82h\n'''+''.join('        '+x+'\\n' for x in pad(r2))"
r_.r(_a,"        ld a,42h              ; sprite normali (sopra possono essere ingranditi)\n        out (99h),a\n        ld a,81h\n        out (99h),a\n        ld a,82h\n'''+''.join('        '+x+'\\n' for x in pad(r2-40-2*w))")
r_.w()
# ---------------- linee e cordoli ritoccati (linee.py, linee.asm)
sys.path.insert(0,H);import linee
v=T('vars.asm');v.s+='LNZ     equ 0EBECh            ; 1 = strada appena copiata\nCOSTO   equ 0EBEDh            ; 1 = elenco da mandare\nTETV    equ 0EBEFh            ; tempo al massimo per lato\nFRB     equ 0EBF7h            ; ultime frazioni scritte (0/80h)\nFRQ     equ 0EBF8h            ; quelle della geometria pronta\n';v.w()
m=T('menu.asm');m.r("strada: outr NERO,7","strada: ld hl,1               ; LNZ = 1, COSTO = 0 (la RAM puo' essere sporca)\n        ld (LNZ),hl\n        ld (FRB),hl\n        ld a,h\n        ld (FRB),a\n        outr NERO,7");m.w()
g=T('gioco.asm')
g.r("QA:     ; ---- quadro A, ritorno verticale: posti degli sprite di sotto nel blocco nascosto\n","QA:     ; ---- quadro A, ritorno verticale: posti degli sprite di sotto nel blocco nascosto\n        out (0E6h),a          ; il tempo si conta dalla riga 211\n")
g.r("        call R8\n        call stridio\n        ld a,13\n        call attendi\n        call regcielo\n        jr qa2\n","        call R8\n        call stridio\n        ld de,LI_MA1\n        call malin\n        ld de,LI_A1\n        ld b,70\n        call prlin\n        ld a,13\n        call attendi\n        call regcielo\n        jr qa2\n")
g.r("        ld b,1\n        call tuc\n        xor a\n        ld (MOT),a\n","        ld b,1\n        call tuc\n        ld de,LI_MA2\n        call malin\n        ld de,LI_A2\n        ld b,40\n        call prlin\n        xor a\n        ld (MOT),a\n")
g.r("        ; ---- quadro B: sprite di sopra, scambio di tutto, poi nuovi elenchi\n","        ; ---- quadro B: sprite di sopra, scambio di tutto, poi nuovi elenchi\n        out (0E6h),a\n")
g.r("        call sopra\n        ld b,2\n        call tuv2\n","        call sopra\n        ld b,2\n        call tuv2\n        ld de,LI_B1\n        call malin\n")
g.r("        call cku\n        ld b,3\n        call tuta\n","        call cku\n        ld b,3\n        call tuta\n        ld de,LI_B2\n        call malin\n")
g.r("        ld hl,(RTN)\n        ld (RTP),hl\n","        ld hl,(RTN)\n        ld (RTP),hl\n        ld a,(FRB)\n        ld (FRQ),a\n")
g.r("tempo:  ld (hl),TPASSO\n","tempo:  ld (hl),TPASSO\n        call segnat\n")
_c="        ld hl,calc            ; sempre l'R800: scrive in pagina 1\n        call R8\n"
g.r("        call calc\n        call pali\n        call pali2\n",_c+"        call pali\n        call pali2\n")
g.r("        call calc\n        ret\n",_c+"        ret\n")
g.r("BNUC    equ 28\n",'''BNUC    equ 28
LI_A1   equ 1042-480          ; tempi in 3,9 us: riga 13 e riga 95 dalla riga 211, riga 95 dalla 13; 480 per cominciare
TETM    equ 140
LI_A2   equ 2378-500
LI_PZ   equ 155               ; un pezzo d'elenco
LI_MA1  equ 1042-20-LI_PZ
LI_MA2  equ 2378-75-LI_PZ
LI_B1   equ 1042-45-LI_PZ
LI_B2   equ 2374-90-LI_PZ
TA95    equ 2374-24           ; riga 95 contata dalla 211 e dalla 13
TB95    equ 2374-24
; linee e cordoli: si prepara se c'e' tempo (DE = quando tutto deve essere pronto, B = almeno) e se il precedente e' partito
prlin:  ld a,(COSTO)
        or a
        ret nz
        call orolo
        ex de,hl
        sbc hl,de
        ret c
        srl h                 ; in unita' da 4
        rr l
        srl h
        rr l
        ld a,h
        or a
        ld a,l
        jr nz,prl1
        cp b
        ret c
        ld l,a
        rrca
        rrca
        and 3Fh
        add a,l
        jr c,prl1
        cp TETM
        jr c,prl2
prl1:   ld a,TETM
prl2:   ld (TETV),a
        ld hl,glin
        jp R8
orolo:  in a,(0E6h)
        ld l,a
        in a,(0E7h)
        ld h,a
        in a,(0E6h)           ; il basso e' ripartito fra le due letture?
        cp l
        jr c,orolo
        or a
        ret
; funzioni dello Z80 nel segmento 12: DE = tempo
malin:  ld a,(COSTO)
        or a
        ret z
        ld a,3                ; manda a pezzi, finche' ci stanno (DE = ultimo momento per cominciarne uno)
        jr z12
rip95:  ld a,6                ; DE = quando passa la riga 95: se e' tardi si rimedia, e si aspetta il quadro dopo
        call z12
        ret nc
        call regalto
        call magr
        call rip13
        jp regcielo
rip13:  ld a,9                ; riga 13: se e' gia' passata si va avanti subito
        call z12
        ret c
        ld a,13
        jp attendi
glin:   ld a,12
        out (0FEh),a
        call 8400h
        ld a,8
        out (0FEh),a
        ret
z12:    push af
        ld a,(R8M+1)
        and 30h
        ld b,a
        ld a,(R8M+2)
        and 0CFh
        or b
        out (0A8h),a
        ld a,12
        out (0FEh),a
        pop af
        ld l,a
        ld h,84h
        call z12b
        ld a,8
        out (0FEh),a
        ld a,(R8M+2)
        out (0A8h),a
        ret
z12b:   jp (hl)
''')
assert g.s.count("        ld a,13\n        call attendi\n")==2 and g.s.count("qa1:    ld a,12\n        call attendi\n")==1
g.s=g.s.replace("        ld a,13\n        call attendi\n","        call rip13\n").replace("qa1:    ld a,12\n        call attendi\n","qa1:    call rip13\n")
g.r("        out (0E6h),a          ; da qui si conta il tempo\n","")
g.r("        cp 3\n        call c,cifre\n","        cp 7\n        call c,cifre\n")
i_=0
for q_ in ('TA95','TB95'):
    i_=g.s.index("        ld a,95\n        call attendi\n        call DISEGNA\n",i_);g.s=g.s[:i_]+"        ld de,%s\n        call rip95\n"%q_+g.s[i_:];i_+=60
g.w()
linee.ritocca(D);b_=open(D+'bivio.py').read().replace("G_='./msx2p/g15_v11_prima_alberi2/'","G_='%s'"%D);open(D+'bivio.py','w').write(b_)
# ---------------- librerie compresse nei banchi liberi, e il programma del segmento 8
import compat
sys.path.insert(0,H)
bl=[];ini=[0];tot=b''
for tt in range(1,16):
    b=open(D+'t%02d/grandi.bin'%tt,'rb').read();z=compat.lz(b);assert compat.disfa(z)==b,tt;tot+=z;ini.append(len(tot))
print('librerie',len(tot));assert len(tot)<=57344
open(H+'inizi.inc','w').write('INIZI:  dw '+','.join(map(str,ini))+'\n')
open(H+'librerie.bin','wb').write(tot)
f=T('fai.sh');f.r("cd ./msx2p/g15_v11_prima_alberi2;","cd ./msxtr/g15;")
f.r("for k in $(seq 1 60)","for k in $(seq 1 90)")
a="x=open('arco.bin','rb').read()";f.r(a,"x=open('../nucleo.bin','rb').read();assert len(x)<=1024;r[28*8192:28*8192+len(x)]=x\n"+a);f.r("python3 raster.py || exit 1\n","python3 raster.py || exit 1\npython3 ../seg8.py || exit 1\n")
f.r("x=open('../nucleo.bin','rb').read();assert len(x)<=1024;r[28*8192:28*8192+len(x)]=x\n","""x=open('../seg8.bin','rb').read();assert len(x)<=0xC00;r[28*8192:28*8192+len(x)]=x
x=open('../nucleo.bin','rb').read();assert len(x)<=1024;r[28*8192+0xC00:28*8192+0xC00+len(x)]=x
x=open('../librerie.bin','rb').read()
for k,b_ in enumerate((23,29,30,31,95,243,255)):
    assert set(r[b_*8192:b_*8192+8192])=={255},b_
    q=x[k*8192:k*8192+8192];r[b_*8192:b_*8192+len(q)]=q
""")
f.r("open('OUTRUN2P.ROM','wb').write(r)","""import pickle
for b_,o_,q in pickle.load(open('inizio.pkl','rb')):
    z=b_*8192+o_;assert set(r[z:z+len(q)])=={255},(b_,o_);r[z:z+len(q)]=q
open('OUTRUN2P.ROM','wb').write(r)""")
f.r("import pickle\nfor b_,o_,q","x=open('../linee.bin','rb').read();z=242*8192+1024;assert set(r[z:z+7168])=={255} and set(r[8192+0x1F10:16384])=={255};r[z:z+len(x)]=x\nimport pickle\nfor b_,o_,q");f.r("python3 ../seg8.py || exit 1\n","python3 ../seg8.py || exit 1\npython3 ../linee.py || exit 1\n")
f.r("OUTRUN2P.ROM","OUTRUNTR.ROM");f.w()
_f=open(D+'fai.sh').read();assert _f.count('python3 ./arco/arco.py $PWD/ 0 4 ||')==1;open(D+'fai.sh','w').write(_f.replace('python3 ./arco/arco.py $PWD/ 0 4 ||','python3 ./arco2/cartello.py $PWD/ 0 4 8 ||'))
subprocess.run(['rm','-f',D+'OUTRUN2P.ROM'])
subprocess.run(['bash','fai.sh'],cwd=D)
