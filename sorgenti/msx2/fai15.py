# genera gioco.asm (e biv, sema, tras, menu) della MSX2 a 15 tappe dalla MSX2+ g15 e dalla prova MSX2
import re,json
from prendi import *
P2='./msx2p/base_msx2/';GR=json.load(open('gruppi.json'))
class T:
    def __init__(s,t): s.s=t
    def r(o,a,b,n=1): assert o.s.count(a)==n,(o.s.count(a),a[:90]);o.s=o.s.replace(a,b)
    def cut(o,a,b,new): i=o.s.index(a);j=o.s.index(b,i+1);q=o.s[i:j];o.s=o.s[:i]+new+o.s[j:];return q
    def fun(o,a,b,new): return o.cut('\n'+a,'\n'+b,'\n'+new.rstrip('\n'))      # da un'etichetta a un'altra
g=T(A)
g.s=re.sub(r"^; Out Run per MSX2\+.*\n; righe 0-15.*\n","; Out Run per MSX2, 15 tappe. Z80 a 3,58 MHz, V9938, 128 KB di memoria video\n; righe 0-98 SCREEN 5 (punteggio e paesaggio), 99-211 SCREEN 4: strada a caratteri coi registri 2, 4 e 10 cambiati a ogni riga\n",g.s)
g.r("        cp 2\n        jp nc,okm\n        ; serve un MSX2+\n","        or a\n        jr z,nok\n        ld a,(0FAFCh)         ; e 128 KB di memoria video\n        and 6\n        cp 4\n        jp z,okm\nnok:\n")
g.r('"SERVE UN MSX2+"','"SERVE UN MSX2 CON 128 KB DI MEMORIA VIDEO"')
g.r("        call fmpac\n","        xor a\n        ld (FMP),a\n        call fmpac\n        call cercaf\n        ld a,(FMP)\n        push af\n")
g.r("        ld a,BPAT+1\n        ld (7000h),a\n        ld hl,9000h\n        ld de,TB\n        ld bc,2048\n","        ld a,BTAB\n        ld (7000h),a\n        ld hl,8000h\n        ld de,TB\n        ld bc,1792\n")
g.r("        ld bc,0EFh          ; fino a EBEF: tutte le variabili sparse\n        ld (hl),0\n        ldir\n","        ld bc,0EFh          ; fino a EBEF: tutte le variabili sparse\n        ld (hl),0\n        ldir\n        pop af\n        ld (FMC),a\n        ld (FMP),a\n")
g.r('        include "cuci_99.asm"\n','');g.r('        call cuciz\n','')      # la MSX2 non ha la riga vuota
# ---- una tappa a schermo spento
g.fun("carica:","in1:",r"""carica: ld (TAP),a
        call sbank
        outr 2,1
        ld a,(BDT)            ; interrotti a meta' bivio: si rifa' la strada
        or a
        call nz,strada
        xor a
        ld (BDT),a
        ld (BFA),a
        ld (TRA),a
        ld (BL2),a
        outr 0,15
        outr 16h,0
        call regalto
        outr 0,14
        ld a,BTAB             ; fascia del punteggio
        ld (7000h),a
        ld hl,8800h
        ld de,8800h
        ld bc,8*256+4
        call lungo
        ; dati
        ld a,(SBK)
        add a,4
        ld (7000h),a
        ld hl,8000h
        ld de,0C000h
        ld b,16
        call incop
        ld hl,9000h
        ld de,0D800h
        ld b,7
        call incop
        ; paesaggio e disegni
        ld a,(SBK)
        ld (LBK),a
        ld (7000h),a
        ld hl,8000h
        ld de,9000h
        ld bc,26*256+4
        call lungo
        ld a,(SBK)
        inc a
        ld (LBK),a
        ld (7000h),a
        ld hl,8000h
        ld de,800h
        ld bc,16*256+4
        call lungo
        ld de,4800h
        ld bc,16*256+4
        call lungo
        ld a,(SBK)
        add a,2
        ld (LBK),a
        ld (7000h),a
        ld hl,8800h
        ld de,6800h           ; sopra l'orizzonte
        ld bc,8*256+4
        call lungo
        ld de,2000h           ; cinque pose della Ferrari
        ld bc,32*256+4
        call lungo
        ld de,6000h
        ld bc,8*256+4
        call lungo
        ld de,7000h           ; palme e auto lontane
        ld bc,8*256+4
        call lungo
        ld c,4
        ld de,0E000h
        call vuota
        ld de,0E400h
        call vuota
        ld de,0E800h
        call vuota
        ld de,0EC00h
        call vuota
        outr 1Fh,3            ; colori: conta solo il blocco scelto dal registro 10
        ld hl,PALS
        ld de,PCUR
        ld bc,32
        ldir
        ld hl,PALG
        ld de,TGB
        ld bc,14
        ldir
        ld a,1
        ld (TPW),a
        call tpal
        ld hl,0FFFFh
        ld (BLS),hl
        ld hl,0
        ld (POS),hl
        ld (POSO),hl
        xor a
        ld (LPOS),a
        ld hl,AL0
        ld de,AL
        ld bc,10
        ldir
        ld a,128
        ld (OC+1),a
        ld (OC+7),a
        ld hl,RT0
        ld (RTV),hl
        ld hl,RT1
        ld (RTP),hl
        ld hl,RT2
        ld (LIB),hl
        ld hl,0FFFFh
        ld (PBL),hl
""")
g.cut("in1:    ld (hl),3Fh\n","        ld a,2\n        ld (POSA),a","")
g.r("        call z,suoni\n","        call z,suoni\n") if 0 else None
g.r("tic:    in a,(99h)\n","sbank:  ld a,(TAP)            ; banco = BTAP + (tappa-1)*5\n        dec a\n        ld c,a\n        add a,a\n        add a,a\n        add a,c\n        add a,BTAP\n        ld (SBK),a\n        ret\ntic:    in a,(99h)\n")
g.r("        ld hl,(MPA)\n        ld b,11\n        call fmman\n","        ld hl,(MPA)\n        ld a,(FMP)\n        or a\n        jr z,tic2\n        ld b,11\n        call fmman\n")
g.r("        ld b,3\n        call fmman\n        pop hl\n        pop de\n        pop bc\n        ret\n","        ld b,3\n        call fmman\n        jr tic3\ntic2:   call psg\n        call musps\n        ld a,(MBK+1)\n        ld (7800h),a\n        ld hl,(MPB)\n        call psg\ntic3:   pop hl\n        pop de\n        pop bc\n        ret\n")
# testacoda
g.s=re.sub(r"\nBGIR    equ 244","",g.s);assert "BGIR    equ" not in g.s
g.r("        add a,5\n        add a,e\n        ld (7000h),a","        add a,2\n        add a,e\n        ld (7000h),a")
g.r("        ld hl,0F680h\n","        ld hl,2680h\n");g.r("        ld hl,7E80h\n","        ld hl,6680h\n")
i=g.s.index("\ntc_4:");k=g.s.index("        ld c,0\n",i);assert k-i<120;g.s=g.s[:k]+"        ld c,4\n"+g.s[k+len("        ld c,0\n"):]
g.fun("pat:","vuota:","""bl:     push bc               ; B*256 byte da HL
        ld bc,0098h
        otir
        call tic              ; la musica non si ferma
        ld a,(PRO)
        inc a
        ld (7800h),a
        pop bc
        djnz bl
        ret
posto:  push hl               ; come vset, HL salvo
        call vset
        pop hl
        ret""")
g.r("\nvuota:  call vset","\nvuota:  push bc\n        call vset");g.r("        jr nz,vu1\n        ret","        jr nz,vu1\n        pop bc\n        ret")
# ---- il giro
fas=pezzo(M,"fascia:","; B scritture nel chip FM").replace("add a,79","add a,83").replace("        in a,(99h)\n        ld e,a\n        ld a,1\n","        in a,(99h)\n        ld e,a\n        ld a,1\n")
g.fun("QA:","cambio:","""QA:     ; ---- quadro A
        ld a,(NUOVA)
        or a
        jp nz,cambio
        call orol
        call regalto
        call fascia
        call sotto
        call tpal
        call tvu
        ld b,2
        call bvap
        call avanza
        call fisica
        call fas2
        call costrt
        call fas2
        call bvst
        call trini
        call calc
        call fas2
        call pali
        call stridio
        ld a,(MBA)
        ld (7800h),a
        ld hl,(MPA)
        ld a,(FMP)
        or a
        jr z,ga1
        ld b,11
        call fm
        call musica
        jr ga2
ga1:    call psg
        call musps
ga2:    call fas2
        ld b,2
        call tuc
        ld a,(LENTO)
        ld b,a
        ld a,109
        sub b
        call attendi
        call DISEGNA
        ; ---- quadro B: scambio di tutto, poi nuovi elenchi
        call orol
        xor a
        ld (FLA),a
        call ferr2
        call testad
        call bvb
        call tvu
        call scambia
        ld a,(NB)             ; solo se c'e' tempo
        sub 15
        ccf
        sbc a,a
        ld hl,FLA
        or (hl)
        push af
        call z,fascia
        pop af
        call nz,fas2
        call sopra
        call fas2
        ld a,(MBK+1)
        ld (7800h),a
        ld hl,(MPB)
        ld a,(FMP)
        or a
        jr z,gb2
        ld b,3
        call fm
        jr gb3
gb2:    call psg
        call motps
gb3:    call crono
        call stridio
        ld a,(CRA)
        or a
        jr nz,gb4
        ld a,(FLA)            ; se la Ferrari ha cambiato posa non c'e' tempo per tutto
        or a
        jr nz,gb1
        call suoni
        call traffico
        jr gb1
gb4:    call suoni
        call testac
gb1:    call fas2
        call pali2
        call costrb
        call fas2
        call bassi
        call tutl
        ld a,(LENTO)
        ld b,a
        ld a,109
        sub b
        call attendi
        call DISEGNA
        jp QA
; orizzonte: 32 righe copiate dal chip video, 8 per quadro, in uno o due pezzi (la figura e' larga 512 e si chiude)
"""+fas+pezzo(M,"; B scritture nel chip FM","; registri per la parte alta"))
su=''
for i,n,p in GR: su+='        outr %d,16\n        ld hl,PCUR+%d\n'%(i,2*i)+'        outi\n'*(2*n)
g.fun("regalto:","; ---- strada: 111 righe","""regalto:
        outr 16h,0
        outr 7Fh,2
        outr 16,23
        outr 90,19            ; la riga da guardare prima di r9sped (R23 = 16: vale 74)
        outr 2Dh,6
        ld a,(SCA)
        add a,a
        add a,a
        add a,a
        or 0C7h
        out (99h),a
        ld a,128+5
        out (99h),a
        outr 3,11
        ld c,9Ah
"""+su+"        ret")
g.fun("DISEGNA:","; scambio: tutto",pezzo(M,"DISEGNA:","; scambio: tutto"))
g.fun("sopra:","listaf:",pezzo(M,"sopra:","listaf:"))
g.fun("sotto:","posiz:",pezzo(M,"sotto:","posiz:"))
g.r("        add hl,hl             ; x48\n        add hl,hl             ; x96\n","        add hl,hl             ; x48\n")
g.r("        ld bc,24\nci4b:","        ld bc,12\nci4b:")
g.r("        ld a,(SBK)\n        add a,7\n        ld (7000h),a\n        ld a,3\n","""        ld a,BTAB
        ld (7000h),a
        ld a,d                ; indirizzo: 8000h + (16+riga)*128 + x/2
        add a,16
        rrca
        ld d,a
        and 80h
        srl e
        or e
        ld e,a
        ld a,d
        and 7Fh
        or 80h
        ld d,a
        ld a,3
""")
g.r("""        ld c,0
        call vset
        ld c,98h
        rept 8
        outi
        endm
        inc d
        pop af
        dec a
        jr nz,ci7
""","""        ld c,4
        call vset
        ld c,98h
        outi
        outi
        outi
        outi
        ld a,e
        add a,128
        ld e,a
        jr nc,ci7b
        inc d
ci7b:   pop af
        dec a
        jr nz,ci7
""")
# ---- conti della strada: una tabella sola, righe a coppie
# righe una per una (curva.asm, banco BCAL), curve a differenze: -32..0 nel banco BCUR, 0..32 in quello dopo
a=g.s.index("calc:   ld a,BCUR");z=g.s.index("        ld (TMP),sp\n        push hl\n        ld hl,(LAT)",a);g.s=g.s[:a]+"""BCAL    equ 16
CBK     equ 0E3D2h            ; banco della curva in uso
CTAB    equ 0A000h
calc:   ld a,BCAL
        ld (7800h),a
        ld a,(CUR)
        ld l,BCUR
        add a,32
        cp 32
        jr c,cl_0
        sub 32
        inc l
cl_0:   ld h,a
        ld a,l
        ld (CBK),a
        ld (7000h),a
        ld a,h
        rrca                  ; x256 - x32
        rrca
        rrca
        ld l,a
        and 1Fh
        ld d,a
        ld a,l
        and 0E0h
        ld e,a
        ld l,0
        or a
        sbc hl,de
        ld de,8000h
        add hl,de
"""+g.s[z:]
a=g.s.index("        ld a,(BFA)\n        cp 2\n        jr nz,cl_1\n");z=g.s.index("; ---- elenchi degli sprite",a)
def sal(o): return "        ld a,(RTN+1)\n        cp RT1/256\n        jp z,CTAB+%d\n        jp nc,CTAB+%d\n        jp CTAB+%d\n"%(o*9+3,o*9+6,o*9)
g.s=g.s[:a]+"""        ld a,(BFA)
        cp 2
        jr nz,cl_1
        ld a,(BSN)
        or a
        jr z,cl_1
        push de
        call bvof
        pop de
        ld (TMP),sp
        ld sp,hl
        ld hl,0
"""+sal(1)+"""cl_1:   ld (TMP),sp
        ld sp,hl
        ld hl,0C000h          ; -64: la tabella comincia li' e fuori non si va
"""+sal(0)+g.s[z:]
_o="        include \"vars.asm\"\nSPR     equ SPR_\n        org 0A000h\n"+"".join("        jp %s%d\n"%(q,t) for q in "ab" for t in range(3))
_r="        pop bc\n        add hl,bc\n        add hl,de\n"
for t in range(3):
    _o+="a%d:\nK       defl 0\n        rept 32\n"%t+_r+"        ld a,h\n        ld (RT%d+K),a\nK       defl K+1\n        endm\nv%d:     ld sp,(SPR)\n        rept 80\n"%(t,t)+_r+"        ld a,h\n        ld (RT%d+K),a\nK       defl K+1\n        endm\n        ld sp,(TMP)\n        ret\n"%t
    _o+="b%d:\nK       defl 0\n        rept 32\n"%t+_r+"        ld b,TB/256\n        ld c,h\n        ld a,(bc)\n        ld (RT%d+K),a\nK       defl K+1\n        endm\n        ld bc,0C000h\n        add hl,bc\n        jp v%d\n"%(t,t)
open('curva.asm','w').write(_o)
g.fun("centro:","caso:",pezzo(M,"centro:","caso:"))
g.r("fr_4:   ex af,af'\n        ld a,36\n","fr_4:   ex af,af'\n        ld a,52\n")
g.r("costrb: ld iy,MAXB*256\n",pezzo(M,"quanti:","costrb:")+"costrb: call quanti\n")
k=g.s.index("\ncs6:");g.s=g.s[:k]+g.s[k:].replace("        ld a,MAXB\n","        ld a,(MXB)\n",1)
g.cut("        call listaf           ; colori delle ultime 6 parti","; ---- musica","        ret\n")
# pali: centro da una tabella sola
k=g.s.index("\nog1:");z=g.s.index("        ld hl,FUO\n",k);y=g.s.rindex("        ld a,(RTN+1)\n",0,z);g.s=g.s[:y]+"        call centro\n"+g.s[z:]
i=g.s.index("\nmetti1:");j=g.s.index("\nmetti2:");m=g.s[i:j];assert m.count("        dec a\n        db 0FDh\n        ld l,a")==1 and m.count("cp 99")==2
g.s=g.s[:i]+m.replace("        dec a\n        db 0FDh\n        ld l,a","        add a,15\n        db 0FDh\n        ld l,a").replace("cp 99","cp 114")+g.s[j:]
# la fascia si copia a pezzi: il cielo scorre a meta' velocita'
k=g.s.index("ld de,(SKN)");g.s=g.s[:k]+g.s[k:].replace("        sra h\n        rr l\n","        sra h\n        rr l\n        sra h\n        rr l\n",1)
# ---- suoni e musica PSG
_p=pezzo(M,"; un quadro di musica PSG","suoni:");_a="        inc d\n        call psgv\n        ld a,6\n";assert _p.count(_a)==1
_p=_p.replace(_a,"        inc d\n        call psgv\n        dec hl                ; l'arpeggio un po' piu' piano\n        ld a,(hl)\n        inc hl\n        bit 6,(hl)\n        jr z,pg0\n        rrca\n        rrca\n        rrca\n        rrca\n        and 15\n        sub 2\n        jr nc,pg0b\n        xor a\npg0b:   out (0A1h),a\npg0:    ld a,6\n")
g.r("suoni:  ld de,(VEL)",_p+"suoni:  ld de,(VEL)")
g.r("su1:    ex de,hl\n",pezzo(M,"su1:","su6:")+"su6:    ex de,hl\n")
g.r("fm0:    ld a,(CONT)\n","fm0:    ld a,(SOLO)\n        or a\n        ret nz\n        ld a,(CONT)\n")
g.r("        ld hl,BRANI\n","        ld hl,BRANI\n        ld a,(FMP)\n        or a\n        jr nz,br1\n        ld hl,BRANIP\nbr1:\n")
g.r('        include "musica.asm"\n','        include "musica.asm"\n        include "musica_psg.asm"\n')
k=g.s.index("\ncentro:");k=g.s.index("\nPACT:")+1;k2=g.s.index("\n",g.s.index("db",k)+3)+1
g.s=g.s[:k2]+pezzo(M,"cercaf:","PACT:")+g.s[k2:]
# ================= bivio
b=T(open(P2+'biv.asm').read())
b.r("bvdi:   ld de,(ZFO)","bvdi:   ld de,(ZFO)");i=b.s.index("        ld d,h\n        ld e,l\n        add hl,hl\n        add hl,de             ; 3");j=b.s.index("bs3:");b.s=b.s[:i]+"        add hl,hl             ; /32\n        add hl,hl\n        add hl,hl\n        ld a,h\n        inc a\n"+b.s[j:]
b.r("        push af\n        call bvbk\n        pop af\n        dec a\n        add a,a\n","        push af\n        call bvbk\n        ld a,BBIV+2           ; la chiusura sta nel terzo banco\n        ld (7800h),a\n        pop af\n        dec a\n        add a,a\n")
a=b.s.index("bvof:   push de");z=b.s.index("        ld a,BCUR             ; la curva di nuovo",a)
b.s=b.s[:a]+"""bvof:   ld (TMP),sp           ; HL = curva (banco basso), risultato in BUFB
        ld sp,hl
        ld a,BBIV             ; gli spostamenti nel banco alto
        ld (7800h),a
        ld a,(BSN)
        rrca
        rrca
        ld l,a
        and 3
        ld h,a
        ld a,l
        and 0C0h
        ld l,a
        ld de,BVOF+2000h
        add hl,de
        ld a,(RAMO)
        or a
        jr z,bo1
        ld de,64*BVNL+64
        add hl,de
bo1:    ld de,BUFB
        rept 24               ; dalla riga 24 in giu' lo spostamento e' zero
        pop bc
        ld a,(hl)
        add a,c
        ld (de),a
        inc e
        inc hl
        ld a,(hl)
        adc a,b
        ld (de),a
        inc e
        inc hl
        endm
        ld hl,0
        add hl,sp
        ld sp,(TMP)
        ld bc,16
        ldir
        ld a,(CBK)
        ld (7000h),a
        ld a,BCAL
        ld (7800h),a
        ld hl,BUFB
        ret
"""+b.s[b.s.index("        ret\n",z)+12:]
open('biv.asm','w').write(b.s)
# ================= semaforo
P9='./msx2p/g15/'      # cartelloni: dalla MSX2+ di adesso
s=T(open(P9+'sema.asm').read())
s.r("        outr 0Eh,0            ; come SCREEN 12: li' gli indirizzi sono intrecciati\n        ld b,80               ; il cambio di modo non e' immediato\n        djnz $\n","")
s.r("        ld b,20\n        djnz $\n        outr 6,0\n","")
s.r("        ld a,(LBK)\n        ld (7000h),a\n        ld a,1\n        ld (SEM),a\n","        ld a,(SBK)            ; per rimettere i disegni della tappa 1\n        ld (TSB),a\n        ld a,(LBK)\n        ld (7000h),a\n        ld a,1\n        ld (SEM),a\n")
open('sema.asm','w').write(s.s)
c=T(open(P9+'cartello.asm').read())
c.r("ac1:    xor a\n        ld (ARCF),a\n        scf\n","ac1:    call ckfin            ; nei disegni delle palme lontane i pali stanno al posto delle due piu' piccole\n        scf\n")
i=c.s.index("; i pali nella riga persa");j=c.s.index("ak4:    push de",i);c.s=c.s[:i]+c.s[j:]
i=c.s.index("CSOPA   equ")
c.s=c.s[:i]+"""CSOPA   equ 6CC0h
CSOPC   equ 4
CKBS    equ 2
CKSS    equ 8CC0h
CKT:    db 23h,4,2,93h, 2Bh,4,2,9Bh, 33h,4,3,83h, 3Bh,4,3,8Bh, 63h,4,3,93h, 73h,4,3,9Bh
; i pali nella riga 99 (riga99.asm): quelli degli elenchi che stanno per comparire
r9arc:  ld a,(AHD+5)
        or a
        ret z
        ld hl,(AHD+6)
        call r9ar1
        ld hl,(AHD+8)
r9ar1:  ld de,(ASP)
        add hl,de
        ld a,(AHD+5)
        ld c,a
        rrca
        rrca
        rrca
        rrca
        and 15
        dec a
        jp r9gx
"""
c.r("magr:   ld a,(MGS)\n        add a,42h\n","magr:   ld a,(BUIO)           ; ai primi giri il cielo e' spento; il raster riaccende dalla strada in giu'\n        or a\n        ld a,2\n        jr nz,mag1\n        ld a,(MGS)\n        add a,42h\nmag1:\n")
open('cartello.asm','w').write(c.s)
# ================= cambio di tappa in corsa
t=T(open(P2+'tras.asm').read())
t.r("tvu:    ld a,(TRA)\n","tvu:    ld a,(CKS)\n        or a\n        jp nz,ckv\n        ld a,(TRA)\n")
t.r("NTV     equ 23\nHUDB    equ 247\n","NTV     equ 23\nTFA     equ TR+45             ; 0 tabelle, 1 il cielo sfuma nella nebbia, 2 si copia, 3 colori nuovi\nTRB     equ 0EBA0h            ; colori verso cui si va (32)\n")
t.cut("        dec a\n        add a,a\n        add a,a\n        add a,a\n        add a,BTAP\n        ld (TSB),a\n","        ld hl,0\n        ld (TUT),hl","        dec a\n        ld c,a\n        add a,a\n        add a,a\n        add a,c\n        add a,BTAP\n        ld (TSB),a\n        xor a\n        ld (TFA),a\n")
t.r("        ld hl,7*256+8\n        ld (TPF),hl\n","")
t.r("tcol:   ld hl,PCUR\n        ld de,PALT\n        ld b,32\n","tcol:   ld hl,PCUR\n        ld de,TRB\n        ld b,32\n        call tc1\n        ld a,(TFA)            ; la strada cambia solo coi colori nuovi\n        cp 3\n        ret nz\n        ld hl,TGB\n        ld de,PALG\n        ld b,14\n")
i=t.s.index("; B mezzi pezzi col cielo in vista");j=t.s.index("; con le auto in vista")
k=t.s.index("tut:",j);j=k
t.s=t.s[:i]+"""; sveglia: 16 righe prima della strada; il bit di S#1 resta acceso finche' non si legge
orol:   ld a,85
        out (99h),a
        ld a,128+19
        out (99h),a
        in a,(99h)
        ret
; copie finche' c'e' tempo
tutl:   ld b,8
tl1:    in a,(99h)
        rrca
        ret c
        push bc
        ld b,1
        call tut
        pop bc
        djnz tl1
        ret
; si va avanti: copie, oppure un gradino di colore
tuc:    ld a,(TRA)
        dec a
        ret nz
        ld a,(TFA)
        rrca
        jr c,tfum             ; 1 e 3: solo colori
        ld hl,(TUT)
        rrca
        ld a,NTU
        jr c,tuc1
        ld a,46
tuc1:   cp l
        jr nz,tutl
        ; finito questo giro di copie: si preparano i colori
        ld hl,PALS
        ld de,TRB
        ld bc,32
        ldir
        ld a,(TFA)
        or a
        jr nz,tuc3
        ld hl,PCUR            ; i colori degli oggetti per ora restano
        ld de,TRB
        ld bc,32
        ldir
        ld a,(HAZ)            ; quelli liberi diventano tutti nebbia
        add a,a
        add a,PALS AND 255
        ld l,a
        ld h,PALS/256
        ld c,(hl)
        inc l
        ld b,(hl)
"""+''.join('        ld (TRB+%d),bc\n'%(2*k) for i,n,p in GR for k in range(i,i+n))+"""        jr tuc4
tuc3:   ld hl,0FFFFh          ; la fascia va ricopiata
        ld (BLS),hl
tuc4:   ld hl,TFA
        inc (hl)
        ld hl,7*256+2
        ld (TPF),hl
        ret
tfum:   ld hl,TPF
        dec (hl)
        ret nz
        ld (hl),2
        ld a,(TPN)
        dec a
        ld (TPN),a
        jp nz,tcol
        call tcol
        ld hl,TFA
        ld a,(hl)
        inc (hl)
        cp 3
        ret nz
        ld (hl),5             ; tutto fatto (dispari: non si copia piu')
        ld a,2
        ld (TRA),a
        ret
"""+t.s[j:]
t.r("tut:    ld a,(TRA)\n        dec a\n        ret nz\n","tut:    ld a,(TRA)\n        dec a\n        ret nz\n        ld a,(TFA)            ; copie solo nelle fasi 0 e 2\n        rrca\n        ret c\n        ld hl,(TUT)\n        rrca\n        ld a,NTU\n        jr c,tut0\n        ld a,46\ntut0:   cp l\n        ret z\n        ret c\n")
t.r("NTU     equ 2*(23+168+8+18)\n","NTU     equ 2*(23+26+32+8)\n")
i=t.s.index("tuno:");j=t.s.index("tu_1:")
t.s=t.s[:i]+"""tuno:   ld hl,(TUT)
        ld a,(TFA)
        or a
        ld a,46
        jr z,tu_0
        ld a,(TUV)            ; il cielo dopo i disegni
        cp NTV
        ret c
        ld a,NTU
tu_0:   cp l
        ret z
"""+t.s[j:]
t.r("        ld a,(TSB)            ; tabelle in RAM\n        add a,7\n","        ld a,(TSB)            ; tabelle in RAM\n        add a,4\n")
i=t.s.index("tu_2:");j=t.s.index("TMZ     equ TR+44")
t.s=t.s[:i]+"""tu_2:   sub 23
        ld hl,8090h           ; banco 0 della tappa: righe ferme -> 19000h
        ld c,0
        cp 26
        jr c,tu_3
        sub 26
        ld hl,8008h           ; banco 1: fascia -> 10800h e 14800h
        inc c
        cp 16
        jr c,tu_3
        sub 16
        ld hl,9048h
        cp 16
        jr c,tu_3
        sub 16
        ld hl,8868h           ; banco 2: disegni di sopra -> 16800h
        inc c
tu_3:   ld b,a
        add a,l
        ld d,a
        ld a,b
        add a,h
        ld h,a
        ld a,(TSB)
        add a,c
        ld (7000h),a
        ld a,(TMZ)
        ld l,a
        ld e,a
        ld c,4
        call vset
        ld c,98h
        ld a,8
tu_3d:
        rept 16
        outi
        endm
        dec a
        jp nz,tu_3d
        ret
"""+t.s[j:]
i=t.s.index("TSEG:");j=t.s.index("; si entra nella tappa nuova");t.s=t.s[:i]+t.s[j:]
i=t.s.index("ORD:");j=t.s.index("TVT:");t.s=t.s[:i]+t.s[j:]
t.r("        call setl\n        jp piutem\n","        call sbank\n        call setl\n        jp piutem\n")
def tv(m):
    bk,s0,d,c0,n=[int(v) for v in m.groups()];lin=d+(0x10000 if c0==4 else 0);per={0xF000:0x2000,0xF800:0x2800,0x1F000:0x3000,0x1F800:0x3800,0x7800:0x6000,0x17800:0x7000}
    b0=lin&~0x7FF;return "        db %d\n        dw %d,%d\n        db 4,%d,0"%(bk-3,s0,per[b0]+(lin&0x7FF),n)
t.s,n=re.subn(r"        db (\d)\n        dw (\d+),(\d+)\n        db (\d),(\d+),0",tv,t.s);assert n==23,n
t.r("        ld a,2\n        ld (TRA),a\n        ret\n","        ld a,2\n        ld (TRA),a\n        jp ckini\n")
t.r("        jp piutem\n","        call ckfin\n        jp piutem\n")
open('tras.asm','w').write(t.s)
# ================= schermate
m=T(open(P2+'menu.asm').read())
m.r("        ld a,11\n        ld b,15\n","        ld a,8                ; arancione (SCREEN 8: colori fissi)\n        ld b,15\n")
m.r("ti3:    call premuto\n","""ti3:    in a,(0AAh)           ; tasto P: musica FM o PSG, se c'e' il chip FM
        and 0F0h
        or 4
        out (0AAh),a
        ld a,(PKE)
        ld b,a
        in a,(0A9h)
        and 20h
        ld (PKE),a
        jr nz,ti3b
        ld a,b
        or a
        jr z,ti3b
        ld a,(FMC)
        or a
        jr z,ti3b
        ld hl,FMP
        xor (hl)
        ld (hl),a
        ld d,20h              ; zitte tutte le voci FM
        ld b,9
ti3c:   ld a,d
        out (7Ch),a
        xor a
        nop
        nop
        out (7Dh),a
        ld a,12
ti3d:   dec a
        jr nz,ti3d
        inc d
        djnz ti3c
        ld a,0Eh
        out (7Ch),a
        ld a,20h
        nop
        nop
        out (7Dh),a
        ld hl,PSGZ
        ld b,4
ti3e:   ld a,(hl)
        out (0A0h),a
        inc hl
        ld a,(hl)
        out (0A1h),a
        inc hl
        djnz ti3e
        ld a,(MCN)
        call brano
        ld hl,1800
        ld (FDUR),hl
ti3b:   call premuto
""")
i=m.s.index("        outr 0Eh,0\n        xor a\n        ld (SCA),a\n        call regalto\n");j=m.s.index("        outr 0,16\n        ld hl,PALM",i)
m.s=m.s[:i]+"""        outr 0Eh,0            ; SCREEN 8
        outr 0,7              ; qui il bordo e' un colore a 8 bit
        xor a
        ld (SCA),a
        ld (BL2),a
        outr 0,23
        outr 1Fh,2
        outr 0B7h,5
        outr 1,11
        outr 1Ch,6
"""+m.s[j:]
m.r("        and 7\n        push hl\n        ld hl,INK\n        or (hl)\n        pop hl\n","        ld a,(INK)\n")
m.s=m.s.replace("0B8h","0DCh").replace("0F8h","0FFh")
i=m.s.index("\nstrada:");j=m.s.index("; ---- un ritorno verticale, con la musica")
up=pezzo(M,"        ; ---- strada: disegni a 2000h","no_5:")
m.s=m.s[:i]+"\nstrada: outr NERO,7\n        outr 6,0              ; via dalla SCREEN 8: li' gli indirizzi sono intrecciati\n        ld b,80\n        djnz $\n"+up+"no_5:   ret\n"+m.s[j:]
m.r("        call carica\n        call semdis\n","""        call carica
        ld a,4                ; cielo spento per i primi giri: li' c'e' ancora il cruscotto
        ld (BUIO),a
        call semdis
""")
m.s+="""
BUIO    equ W+59              ; quadri al buio prima della partenza
buio:   dec a
        ld (BUIO),a
        ret
"""
open('menu.asm','w').write(m.s)
# testacoda: colori ed elenco si copiano nel quadro A (nel B non c'era piu' margine: sulla macchina vera la strada si rompeva)
g.r("""        cp 3
        jr nc,tc_p
        call tc_b
        ld a,(GFA)
        cp 2
        jr z,tc_2
""","""        jr tc_p
copiat: ld a,(CRA)
        or a
        ret z
        ld a,(NCP)
        cp 3
        ret nc
        call tc_b
        ld a,(NCP)
        cp 2
        jr z,tc_2
""")
g.r("""        ldir
        jr tc_p
tc_b:""","""        ldir
        jr tc_n
tc_b:""")
g.r("""        ld bc,73
        ldir
tc_p:""","""        ld bc,73
        ldir
tc_n:   ld hl,NCP
        inc (hl)
        ret
tc_p:""")
g.r("""        ld (SPI),a
        xor a
        ld (ARCF),a
        ld (GFA),a
""","""        ld (SPI),a
        xor a
        ld (ARCF),a
        ld (GFA),a
        ld (NCP),a
""")
g.r("""        inc (hl)
        xor a
        ld (GFA),a
        ld a,(hl)
        cp 8
""","""        inc (hl)
        xor a
        ld (GFA),a
        ld (NCP),a
        ld a,(hl)
        cp 8
""")
i=g.s.index("ga2:    call fas2");j=g.s.index("        call tuc\n",i)+len("        call tuc\n");assert j-i<120
g.s=g.s[:j]+"        call copiat\n"+g.s[j:]
assert g.s.count("musps:  ld hl,(MPA)")==1
g.s=g.s.replace("musps:  ld hl,(MPA)","""; con la musica PSG il motore sta nella terza voce, un quadro si' e uno no, quando non c'e' la batteria ne' gomme ne' botte
motps:  ld a,(SGO)
        ld b,a
        ld a,(URT)
        or b
        ret nz
        ld a,(hl)
        and 0C0h
        cp 40h
        ret nz
        ld de,(VEL)
        ld h,d
        ld l,e
        srl h
        rr l
        ld a,(MARCIA)
        or a
        jr nz,mp1
        ld d,h
        ld e,l
        srl d
        rr e
        add hl,de
mp1:    ex de,hl
        ld hl,1500
        or a
        sbc hl,de
        ld a,4
        out (0A0h),a
        ld a,l
        out (0A1h),a
        ld a,5
        out (0A0h),a
        ld a,h
        out (0A1h),a
        ld a,10
        out (0A0h),a
        ld a,14
        out (0A1h),a
        ret
musps:  ld hl,(MPA)""")
# ---- riga 99 e posti agli oggetti dietro
g.r("scambia:\n","scambia:\n        ld a,(R9K)\n        ld (R9KV),a\n")
g.r("        ld (hl),a\n        call regalto\n","        ld (hl),a\n        ld a,(MGN)\n        ld (MGS),a\n        call regalto\n        call magr\n")
g.r("        call orol\n        call regalto\n","        call orol\n        call regalto\n        call magr\n")
g.r("costrt: ld a,(ARCF)           ; l'arco di partenza ha gia' fatto l'elenco di sopra\n        or a\n        ret nz\n","costrt: ld a,(ARCF)           ; il cartellone ha gia' fatto l'elenco di sopra\n        or a\n        ret nz\n        ld (MGN),a\n")
g.r("        call tutl\n        ld a,(LENTO)\n","        call cku\n        in a,(99h)            ; cifre e copie solo se la riga 69 non e' passata: chi arriva tardi fa un lampo a tutto schermo\n        rrca\n        jr c,gb6\n        call cifre\n        call tutl\ngb6:    ld a,(LENTO)\n")
g.r("        ld (BFA),a\n        ld (TRA),a\n        ld (BL2),a\n","        ld (BFA),a\n        ld (TRA),a\n        ld (BL2),a\n        ld (CKS),a\n        ld (MGN),a\n        ld (MGS),a\n")
_i=g.s.index("posiz:  ld b,a");_j=g.s.index("colori: or a",_i);_q=g.s[_i:_j];assert _q.count("ld a,20\n")==1 and _q.count("rept 20\n")==1;g.s=g.s[:_i]+_q.replace("ld a,20\n","ld a,24\n").replace("rept 20\n","rept 24\n")+g.s[_j:]
g.s=g.s.replace("        call attendi\n        call DISEGNA\n","        call prera\n        call attendi\n        call DISEGNA\n")
g.r("scambia:\n","; prima di aspettare la riga: IXL = posizione, IYH = tabella delle strisce (per il raster)\nprera:  ld c,a\n        ld a,(POS)\n        db 0DDh\n        ld l,a\n        ld a,(RTV+1)\n        db 0FDh\n        ld h,a\n        ld a,c\n        ret\n\nscambia:\n")
g.r("        include \"biv.asm\"\n","        include \"biv.asm\"\n        include \"riga99.asm\"\n")
g.r("ga2:    call fas2\n        ld b,2\n        call tuc\n","ga2:    call fas2\n        in a,(99h)            ; gia' vicini alla strada: riga pulita\n        rrca\n        jr nc,ga4\n        ld a,2Dh\n        ld (R9K),a\n        jr ga3\nga4:    call r9sped\n        ld b,2\n        call tuc\nga3:\n")
g.r("        call bvst\n        call trini\n","        call riga99           ; con gli stessi oggetti degli elenchi appena fatti\n        call bvst\n        call trini\n")
g.r("        call calcola0\n        ld hl,(LIB)\n","        call calcola0\n        call r9nomi\n        ld hl,(LIB)\n")
g.r("        call magr\n        call fascia\n","        call magr\n        ld a,(BUIO)\n        or a\n        call nz,buio\n        call fascia\n")
g.r("GIRO:   outr 1,15\n        outr 42h,1 ","GIRO:   outr 1,15\n        outr 2,1 ")
g.r("fr_2:   ld a,(RAMO)\n","fr_2:   ld a,(TRA)            ; la tappa nuova arriva: via la freccia\n        or a\n        jr nz,cs0\n        ld a,(RAMO)\n")
open('gioco.asm','w').write(g.s)
v=open(P2+'vars.asm').read()
v=v.replace("R2T   equ 0E300h","TGB   equ 0EBC0h\nRG2   equ 0D400h\nRG4   equ 0D500h\nRG10  equ 0D600h\nFLA   equ V+246\nBLF   equ V+247\nBL2   equ V+248\nBLS   equ V+249\nCMD2  equ 0EBD0h\nMXB   equ 0EBE0h\nFMP   equ 0EBE1h\nSOLO  equ 0EBE2h\nFMC   equ 0EBE3h\nPKE   equ 0EBE4h\nNCP   equ 0EBE5h\nPALS  equ 0DEC0h\nPALG  equ 0DEE0h\nHAZ   equ 0DEEEh\nR2T   equ 0E300h").replace("MAXB  equ 20","MAXB  equ 18")
v=re.sub(r"BTAP  equ 96\nCIF .*\n","",v);assert 'CIF   equ' not in v
open('vars.asm','w').write(v)
for f in ('musica.asm',): open(f,'w').write(open(P2+f).read())
p=open('../musica_psg.asm').read();open('musica_psg.asm','w').write(re.sub(r"db (\d+)",lambda m:'db %d'%(int(m[1])-96+171),p))
import subprocess;subprocess.run(['python3','./urti.py','gioco.asm','W+31'],check=True)   # urti con le auto anche quando si salta un giro
