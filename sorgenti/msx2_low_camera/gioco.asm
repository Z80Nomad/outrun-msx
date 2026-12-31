; Out Run per MSX2, 15 tappe. Z80 a 3,58 MHz, V9938, 128 KB di memoria video
; righe 0-98 SCREEN 5 (punteggio e paesaggio), 99-211 SCREEN 4: strada a caratteri coi registri 2, 4 e 10 cambiati a ogni riga
        org 4000h
        db "AB"
        dw INIZIO,0,0,0,0,0,0
        include "vars.asm"
        include "ritardi.asm"
macro outr, VAL_, REG_
        ld a,VAL_
        out (99h),a
        ld a,128+REG_
        out (99h),a
        endm

INIZIO: di
        im 1
        ld sp,0F000h
        ; secondo pezzo di ROM (pagina 2) nello stesso slot
        in a,(0A8h)
        rrca
        rrca
        and 3
        ld c,a
        ld b,0
        ld hl,0FCC1h
        add hl,bc
        ld a,(hl)
        and 80h
        or c
        ld c,a
        inc hl
        inc hl
        inc hl
        inc hl
        ld a,(hl)
        and 0Ch
        or c
        ld h,80h
        call 24h
        di
        ld a,(2Dh)
        or a
        jr z,nok
        ld a,(0FAFCh)         ; e 128 KB di memoria video
        and 6
        cp 4
        jp z,okm
nok:
        ei
        call 6Ch
        ld hl,noo
no1:    ld a,(hl)
        or a
        jr z,$
        call 0A2h
        inc hl
        jr no1
noo:    db "SERVE UN MSX2 CON 128 KB DI MEMORIA VIDEO",0
okm:    ld a,(2Dh)            ; turbo R: si gira con lo Z80 (CHGCPU), i tempi sono contati li' sopra
        cp 3
        ld a,80h
        call nc,180h
        di
        xor a
        ld (5000h),a
        inc a
        ld (7000h),a
        xor a
        ld (FMP),a
        call fmpac
        call cercaf
        ld a,(FMP)
        push af
        di
        ld hl,V
        ld de,V+1
        ld bc,255
        ld (hl),0
        ldir
        ld hl,W               ; fino alla classifica: la RAM vera all'accensione e' piena di valori a caso
        ld de,W+1
        ld bc,63
        ld (hl),0
        ldir
        ld hl,0EB00h
        ld de,0EB01h
        ld bc,0EFh          ; fino a EBEF: tutte le variabili sparse
        ld (hl),0
        ldir
        pop af
        ld (FMC),a
        ld (FMP),a
        call cercas           ; senza FM: SCC se c'e', se no PSG
        ld a,(FMP)
        or a
        jr nz,is1
        ld a,(SCT)
        or a
        jr z,is1
        ld a,2
        ld (FMP),a
is1:
        ; tavolozza
        outr 0,16
        outr NERO,7
        outr 2,1              ; schermo spento
        outr 8,8             ; sprite accesi, 64K x4
        outr 82h,9            ; 212 righe, 60 Hz
        ld a,80h
        out (99h),a
        ld a,89h
        out (99h),a
        outr 0,23
        outr 0,14
        outr 0,45
        ; ---- quanto e' veloce il video: OUT in un quadro
mlr:    in a,(99h)
        ld b,3
ml0:    in a,(99h)
        rlca
        jr nc,ml0
        dec b
        jr nz,ml0
        nop
        ld de,0
ml1:    inc de
        ld a,0AFh             ; registro 47, che non esiste
        rept 8
        out (99h),a
        endm
        in a,(99h)
        rlca
        jr nc,ml1
        ld hl,600             ; segnale perso (capita sulla macchina vera): si rimisura
        or a
        sbc hl,de
        jr c,mlr
        ld (V+200),de
        ld hl,SOGLIA
        or a
        sbc hl,de
        ld a,0
        jr c,ml2
        inc a
ml2:    ld b,a
        ld a,(2Dh)            ; anche il turbo R
        cp 3
        ld a,b
        jr c,ml3
        ld a,1
ml3:    ld (LENTO),a
        ; tabelle dei registri in RAM
        ld a,BTAB
        ld (9000h),a
        ld (BKS),a
        ld hl,8000h
        ld de,TB
        ld bc,1792
        ldir
        xor a
        call brano
        ld hl,CLAD            ; classifica di partenza
        ld de,CLA
        ld bc,112
        ldir
        ; gancio delle interruzioni
        ; interruzione tutta nostra: RAM anche in pagina 0, al posto del BIOS. Il BIOS del GT ci mette 84 cicli in piu'
        ; degli altri, e la strada si taglia; cosi' il ritardo e' uguale su tutte le macchine.
        ; La RAM della pagina 0 puo' stare in uno slot suo (Sony HB-F500P): si cerca dappertutto
        ld a,0C3h             ; se non si trova resta il gancio di sempre
        ld (0FD9Ah),a
        ld hl,riga
        ld (0FD9Bh),hl
        ld b,0
ra_1:   ld hl,0FCC1h
        ld e,b
        ld d,0
        add hl,de
        ld a,(hl)
        and 80h
        or b
        ld c,a
        ld e,4                ; sottoslot
        rlca
        jr c,ra_2
        ld e,1
ra_2:   push bc
        push de
        ld a,c
        ld hl,40h
        push af
        call 0Ch
        ld d,a
        cpl
        ld e,a
        pop af
        push af
        push de
        call 14h
        pop de
        pop af
        push af
        ld hl,40h
        push de
        call 0Ch
        pop de
        ld l,a
        pop af
        ld h,a
        ld a,l
        cp e
        jr z,ra_4
        pop de
        pop bc
        ld a,c
        add a,4
        ld c,a
        dec e
        jr nz,ra_2
        inc b
        ld a,b
        cp 4
        jr nz,ra_1
        jr ra_9
ra_4:   pop de
        pop bc
        di
        ld a,h                ; trovata: H = slot
        ld c,a
        and 3
        ld b,a                ; primario
        bit 7,c
        jr z,ra_6
        ld a,b                ; registro dei sottoslot di quello slot: serve la pagina 3 (niente pila, qui)
        rrca
        rrca
        ld d,a
        in a,(0A8h)
        ld e,a
        and 3Fh
        or d
        out (0A8h),a
        ld a,c
        rrca
        rrca
        and 3
        ld d,a
        ld a,(0FFFFh)
        cpl
        and 0FCh
        or d
        ld (0FFFFh),a
        ld a,e
        out (0A8h),a
ra_6:   in a,(0A8h)
        and 0FCh
        or b
        out (0A8h),a
        ld hl,rit38
        ld de,38h
        ld bc,rit38f-rit38
        ldir
ra_9:   di
        jp TITOLO
; ================= una tappa: schermo spento, si copia tutto dalla cartuccia mentre la musica va avanti
carica: ld (TAP),a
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
        ld (CKS),a
        ld (MGN),a
        ld (MGS),a
        outr 0,15
        outr 16h,0
        call regalto
        outr 0,14
        ld a,BTAB             ; fascia del punteggio
        ld (9000h),a
        ld (BKS),a
        ld hl,8800h
        ld de,0C800h          ; riga 144 della pagina 3
        ld bc,8*256+4
        call lungo
        ld de,0D000h          ; quattro righe scure di scorta, per il cambio alla riga 16
        ld c,4
        call vset
        ld bc,2
        ld a,NERO*17
cbu1:   out (98h),a
        djnz cbu1
        dec c
        jr nz,cbu1
        ; dati
        ld a,(SBK)
        add a,4
        ld (9000h),a
        ld (BKS),a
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
        ld (9000h),a
        ld (BKS),a
        ld hl,8000h
        ld de,8800h
        ld bc,32*256+4
        call lungo
        ld a,(SBK)
        add a,2
        ld (LBK),a
        ld (9000h),a
        ld (BKS),a
        ld hl,8000h
        ld de,0A800h
        ld bc,8*256+4
        call lungo
        ld a,(SBK)
        inc a
        ld (LBK),a
        ld (9000h),a
        ld (BKS),a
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
        ld (9000h),a
        ld (BKS),a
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
        ld a,2
        ld (POSA),a
        ld (PSA),a
        ld (PSN),a
        call cifz
        ld hl,(RTV)
        call calcola0
        ld hl,(RTP)
        call calcola0
        call r9nomi
        ld hl,(LIB)
        ld (RTN),hl
        ld hl,RT0
        ld (LIB),hl
        ld hl,128
        ld (SKN),hl
        ld (SKP),hl
        ld (SKS),hl
        call calc
        call pali
        call pali2
        call costrt
        call costrb
        ld hl,RT1             ; le tre tabelle devono restare diverse: mostrata RT0, pronta RT2
        ld (RTN),hl
        xor a
        ld (NUOVA),a
        ld (BIV),a
        ld (FERMI),a
        ld (CRA),a
        ld (LOB),a
        ld hl,0
        ld (CUR),hl
        jp setl
incop:  push bc               ; B pagine in RAM
        ld bc,256
        ldir
        pop bc
        call tic
        djnz incop
        ret
lungo:  call vset             ; B pagine da HL (banco LBK) alla memoria video
lu1:    push bc
        ld bc,0098h
        otir
        ld a,h
        cp 0A0h
        jr nz,lu2
        ld h,80h
        ld a,(LBK)
        inc a
        ld (LBK),a
        ld (9000h),a
        ld (BKS),a
lu2:    pop bc
        call tic
        djnz lu1
        ret
; un passo di musica ogni due ritorni verticali
sbank:  ld a,(TAP)            ; banco = BTAP + (tappa-1)*5
        dec a
        ld c,a
        add a,a
        add a,a
        add a,c
        add a,BTAP
        cp BTAP+30            ; la tappa 7 sta prima: il banco 127 in 8000h accenderebbe l'SCC
        jr nz,sbk1
        ld a,17
sbk1:   ld (SBK),a
        ret
tic:    in a,(99h)
        rlca
        ret nc
tic1:   ld a,(FMP)
        cp 2
        jr nz,tic0
        push bc
        push de
        push hl
        call suscc
        jp tic3
tic0:   ld a,(TICM)
        xor 1
        ld (TICM),a
        ret z
        push bc
        push de
        push hl
        ld a,(MBK)
        ld (0B000h),a
        ld hl,(MPA)
        ld a,(FMP)
        or a
        jr z,tic2
        ld b,11
        call fmman
        call musica
        ld a,(MBK+1)
        ld (0B000h),a
        ld hl,(MPB)
        ld b,3
        call fmman
        jr tic3
tic2:   call psg
        call musps
        ld a,(MBK+1)
        ld (0B000h),a
        ld hl,(MPB)
        call psg
tic3:   pop hl
        pop de
        pop bc
        ret
fmman:  ld a,(hl)
        inc hl
        out (7Ch),a
        ld a,(hl)
        inc hl
        nop
        out (7Dh),a
        ld c,8
fmm1:   dec c
        jr nz,fmm1
        djnz fmman
        ret
; ---- urti con gli oggetti a bordo strada
ostacoli: ld a,(CRA)
        or a
        jr nz,os5
        ld a,(TRA)
        or a
        ret nz
        ld hl,(POS)
        ld de,48
        add hl,de
        add hl,hl
        ld e,h                ; casella accanto a noi (9 bit)
        ld d,0
        rl d
        ld a,(LOB)
        cp e
        ret z
        ld a,e
        ld (LOB),a
        ld a,(VEL+1)
        cp 2
        ret c
        ld a,(LAT+1)          ; siamo abbastanza fuori, e dalla sua parte?
        ld c,20h
        bit 7,a
        jr z,os2
        neg
        ld c,10h              ; a sinistra
os2:    cp URTO
        ret c
        ld hl,OBT
        add hl,de
        ld a,(hl)
        and c
        ret z
        ld a,1
        ld (CRA),a
        ld (SPI),a
        xor a
        ld (ARCF),a
        ld (GFA),a
        ld (NCP),a
        ld a,(POSA)
        cp 2
        ld a,0
        adc a,a
        ld (GSL),a
        ld a,15
        ld (URT),a
        ret
os5:    ld a,(LAT+1)          ; si torna piano verso l'asfalto
        bit 7,a
        jr nz,os6
        cp 86
        jr c,os7
        dec a
        jr os6b
os6:    cp 171
        jr nc,os7
        inc a
os6b:   ld (LAT+1),a
os7:    ld hl,(VEL)
        ld a,h
        or l
        ret z
        ld a,5                ; gomme che stridono
        ld (SGO),a
        ret
URTO    equ 110
; testacoda: la vista dopo si prepara a pezzi, in RAM (colori ed elenco) e nella tabella di disegni che non si vede.
; GFA 0-5 si prepara, 6 si mostra, 7 aspetta; da 8 a 19 si rimettono a posto le pose 0 e 4, 20 fine
testac: ld a,(GFA)
        cp 20
        jp z,tc_g
        cp 8
        ret nc
        cp 6
        jr nc,tc_a
        ld a,(FEU)
        or a
        ret nz
        ld a,(GFA)
tc_a:
        cp 7
        jr z,tc_7
        cp 6
        jr z,tc_6
        jr tc_p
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
        ld bc,96              ; colori
        ld de,GRAM
        or a
        jr z,tc_1
        add hl,bc
        ld e,96
tc_1:   call tc_s
        ldir
        jr tc_n
tc_b:   ld a,BGIR
        ld (9000h),a
        ld (BKS),a
        ld a,(SPI)            ; vista 1-7: 768 byte l'una
        dec a
        ld b,a
        add a,a
        add a,b
        add a,80h
        ld h,a
        ld l,0
        ret
tc_s:   ld a,(GSL)            ; secondo posto: 320 byte dopo
        or a
        ret z
        push hl
        ld hl,320
        add hl,de
        ex de,hl
        pop hl
        ret
tc_2:   ld de,GRAM+192        ; elenco: ce ne sono due, uno per posto
        ld l,192
        ld a,(GSL)
        or a
        jr z,tc_2b
        inc h
        ld l,32
tc_2b:  call tc_s
        ld bc,73
        ldir
tc_n:   ld hl,NCP
        inc (hl)
        ret
tc_p:   ld hl,GFA
        inc (hl)
        ret
tc_6:   ld a,(GSL)
        add a,5
        ld (POSA),a
        jr tc_p
tc_7:   ld a,(PSA)            ; arrivata sullo schermo?
        ld b,a
        ld a,(POSA)
        cp b
        ret nz
        ld a,(GSL)
        xor 1
        ld (GSL),a
        ld hl,SPI
        inc (hl)
        xor a
        ld (GFA),a
        ld (NCP),a
        ld a,(hl)
        cp 8
        ret nz
        ld (hl),1
        ld a,(VEL+1)
        or a
        ret nz
        ld a,2                ; di nuovo dritta
        ld (POSA),a
        ld a,8
        ld (GFA),a
        ret
tc_g:   ld hl,(VEL)
        ld a,h
        or l
        ret nz
        ld (CRA),a
        ld (MARCIA),a
        ld (GIRC),a
        ret
; 64 byte di disegni: va fatto mentre c'e' ancora la SCREEN 5, dopo la strada
FEU     equ 0EBE6h
testad: ld a,(CRA)
        or a
        ret z
        ld a,(FEU)
        or a
        ret nz
        ld a,(GFA)
        cp 6
        jr nc,tc_f
        ld c,a
        call tc_b
        inc h                 ; disegni della vista, dal byte 384
        ld l,128
        ld a,(GSL)
        ld e,a
        ld a,c
        jr tc_v
tc_f:   cp 8                  ; pose 0 e 4 come prima, 6 pezzi l'una
        ret c
        cp 20
        ret z
        ld b,a
        ld a,(PSA)
        cp 2
        ret nz
        ld a,b
        push af
        ld hl,GFA
        inc (hl)
        pop af
        sub 8
        ld e,0
        cp 6
        jr c,tc_h
        sub 6
        inc e
tc_h:   ld b,a
        ld a,(SBK)
        add a,2
        add a,e
        ld (9000h),a
        ld (BKS),a
        ld a,b
        ld hl,9680h
; A = pezzo, E = tabella (0 posa 0, 1 posa 4), HL = da dove
tc_v:   ld b,a
        ld c,0
        srl b
        rr c
        srl b
        rr c                  ; x64
        add hl,bc
        push hl
        ld hl,2680h
        ld a,e
        or a
        jr z,tc_4
        ld hl,6680h
tc_4:   add hl,bc
        ex de,hl
        ld c,4
        call vset
        pop hl
        ld bc,4098h
        otir
        ret
; ---- fine tappa, bivio, traguardo (a ogni passo di guida)
corsa:  ld a,(ARR)
        or a
        jr z,cr_1
        ld hl,(VEL)
        ld a,h
        or l
        ret nz
        ld hl,FERMI           ; fermi al traguardo: qualche secondo e si ricomincia
        inc (hl)
        ld a,(hl)
        cp 20
        ret c
        ld a,1
        ld (NUOVA),a
        ret
cr_1:   call punti
        call ostacoli
        ld a,(TRA)
        or a
        jr nz,cr_3
        ld hl,(ZFO)
        ld a,h
        or l
        jr z,cr_3
        ld de,(POS)
        or a
        sbc hl,de             ; quanto manca alla punta
        jr c,cr_2
        ld a,h
        cp 6
        jr nc,cr_3
        ld a,1
        ld (BIV),a
        jr cr_3
cr_2:   ld a,(BIV)
        cp 2
        jr z,cr_3
        ld a,2
        ld (BIV),a
        ld a,(LAT+1)          ; si va dalla parte dove si sta
        rlca
        ccf
        ld a,0
        adc a,a
        ld (RAMO),a
cr_3:   ld hl,(POS)
        ld de,(LUNV)
        or a
        sbc hl,de
        ret c
        ld a,(TAP)
        cp 11
        jr nc,cr_9
        ld a,(TRA)
        cp 2
        jp z,passa
        call prossi
        ld (NUOVA),a
        ret
cr_9:   call premio
        ld a,1
        ld (ARR),a
        ret
; tempo in piu' all'inizio della tappa nuova, al massimo 99
piutem: ld a,(TPIU)
        ld b,a
        ld a,(TIMU)
        ld c,a
        ld a,(TIMD)
        ld d,a
        add a,a
        add a,a
        add a,d
        add a,a
        add a,c
        add a,b
        cp 100
        jr c,pt_1
        ld a,99
pt_1:   ld d,-1
pt_2:   inc d
        sub 10
        jr nc,pt_2
        add a,10
        ld (TIMU),a
        ld a,d
        ld (TIMD),a
        ret
calcola0:
        ld (RTN),hl
        call calc
        ret

; copia B*256 byte dal banco (PRO) alla memoria video C:DE (C = R14 di base, 64K)
pagina: ld a,(PRO)
        ld (9000h),a
        ld (BKS),a
        inc a
        ld (0B000h),a
        ld hl,8000h
        ret
copia:  push de
        push bc
        call pagina
        pop bc
        pop de
copiac: call vset
cp1:    push bc
        ld bc,0098h
        otir
        ld a,h
        cp 0C0h
        jr nz,cp2
        ld a,(PRO)
        add a,2
        ld (PRO),a
        call pagina
cp2:    call tic              ; la musica non si ferma
        ld a,(PRO)
        inc a
        ld (0B000h),a
        pop bc
        djnz cp1
        ret
vset:   ld a,d
        rlca
        rlca
        and 3
        or c
        out (99h),a
        ld a,8Eh
        out (99h),a
        ld a,e
        out (99h),a
        ld a,d
        and 3Fh
        or 40h
        out (99h),a
        ret
bl:     push bc               ; B*256 byte da HL
        ld bc,0098h
        otir
        call tic              ; la musica non si ferma
        ld a,(PRO)
        inc a
        ld (0B000h),a
        pop bc
        djnz bl
        ret
posto:  push hl               ; come vset, HL salvo
        call vset
        pop hl
        ret
vuota:  push bc
        call vset             ; 512 colori + 128 posizioni
        ld bc,640
vu1:    ld a,217
        out (98h),a
        dec bc
        ld a,b
        or c
        jr nz,vu1
        pop bc
        ret

; ---- attesa di una riga: HALT, e l'interruzione riparte da qui con ritardo sempre uguale
rit38:  ld b,11
        djnz $
        inc hl
        nop
        jp riga
rit38f:
riga:   ld sp,(SPS)
        in a,(99h)
        ret
attendi: ; A = riga
        out (99h),a
        ld a,128+19
        out (99h),a
        ld (SPS),sp
        in a,(99h)
        ei
att1:   halt
        jr att1

; ================= giro di due quadri =================
GIRO:   outr 1,15
        outr 2,1            ; schermo acceso, sprite 16x16, interruzione di riga
        outr 16h,0
g0:     ld a,211
        call attendi
QA:     ; ---- quadro A
        ld a,(NUOVA)
        or a
        jp nz,cambio
        call orol
        call regalto
        call magr
        ld a,(BUIO)
        or a
        call nz,buio
        call fascia
        call sotto
        call tpal
        call tvu
        ld b,2
        call bvap
        call avanza
        call apri16
        call fisica
        call costrt
        call chiu16
        call fas2
        call riga99           ; con gli stessi oggetti degli elenchi appena fatti
        call bvst
        call trini
        call calc
        call fas2
        call pali
        call stridio
        ld a,(FMP)
        cp 2
        jr nz,ga0
        call suscc
        call mzk
        jr ga2
ga0:    or a
        ld a,(MBA)
        ld (0B000h),a
        ld hl,(MPA)
        jr z,ga1
        ld b,11
        call fm
        call musica
        jr ga2
ga1:    call psg
        call musps
ga2:    call fas2
        in a,(99h)            ; gia' vicini alla strada: riga pulita
        rrca
        jr nc,ga4
        ld a,2Dh
        ld (R9K),a
        jr ga3
ga4:    call r9sped
        ld b,2
        call tuc
ga3:
        call copiat
        ld a,(LENTO)
        ld b,a
        ld a,122
        sub b
        call prera
        call attendi
        call DISEGNA
        ; ---- quadro B: scambio di tutto, poi nuovi elenchi
        call orol
        xor a
        ld (FLA),a
        call ferr2
        call testad
        call tvu
        call scambia
        call sopra
        call apri1b
        ld a,(FMP)
        cp 2
        jr nz,gb0
        call suscc
        jr gb3
gb0:    or a
        ld a,(MBK+1)
        ld (0B000h),a
        ld hl,(MPB)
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
gb1:
        call pali2
        call costrb
        call chiu16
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
        call bvb
        call fas2
        call bassi
        call cku
        in a,(99h)            ; cifre e copie solo se la riga 69 non e' passata: chi arriva tardi fa un lampo a tutto schermo
        rrca
        jr c,gb6
        call cifre
        call tutl
gb6:    ld a,(LENTO)
        ld b,a
        ld a,122
        sub b
        call prera
        call attendi
        call DISEGNA
        jp QA
; orizzonte: 32 righe copiate dal chip video, 8 per quadro, in uno o due pezzi (la figura e' larga 512 e si chiude)
fascia: ld a,(BL2)
        or a
        jp nz,fas2            ; ancora il pezzo di prima
        ld a,(BLF)
        add a,8
        and 1Fh
        ld (BLF),a
        jr nz,fa1
        ld hl,(SKN)
        res 0,l
        ld de,(BLS)
        or a
        sbc hl,de
        add hl,de
        jr z,fa0
        ld (BLS),hl
fa1:    ld hl,(BLS)
        ld a,l
        ld (CMD2+0),a         ; sorgente x
        xor a
        ld (CMD2+1),a
        ld a,h
        call fari
        ld a,(BLF)
        add a,96
        ld (CMD2+6),a
        ld a,3
        ld (CMD2+7),a
        ld hl,0
        ld (CMD2+4),hl
        ld (CMD2+12),hl
        ld hl,8
        ld (CMD2+10),hl
        ld a,0D0h
        ld (CMD2+14),a
        ld a,(BLS)            ; largo 256 - x
        ld l,0
        ld h,1
        ld e,a
        ld d,0
        or a
        sbc hl,de
        ld (CMD2+8),hl
        or a
        jr z,fa3
        ld a,1
        ld (BL2),a
fa3:    jr fainv
fa0:    ld a,24
        ld (BLF),a            ; fermo: niente da fare
        ret
; riga sorgente dalla meta' in A (bit 0)
fari:   and 1
        ld a,16
        jr z,fr1
        ld a,144
fr1:    ld hl,BLF
        add a,(hl)
        ld (CMD2+2),a
        ld a,2
        ld (CMD2+3),a
        ret
fas2:   ld a,(BL2)
        or a
        ret z
        ld a,2
        out (99h),a
        ld a,8Fh
        out (99h),a
        in a,(99h)
        ld e,a
        ld a,1
        out (99h),a
        ld a,8Fh
        out (99h),a
        bit 0,e
        ret nz
        xor a
        ld (BL2),a
        ld (CMD2+0),a
        ld a,(BLS+1)
        inc a
        call fari
        ld hl,(CMD2+8)
        ld (CMD2+4),hl
        ld hl,(BLS)
        ld h,0
        ld (CMD2+8),hl
fainv:  ld a,32
        out (99h),a
        ld a,91h
        out (99h),a
        ld hl,CMD2
        ld bc,0F9Bh
        otir
        ret
; B scritture nel chip FM da HL
fm:     ld a,(hl)
        out (7Ch),a
        inc hl
        ld a,(hl)
        out (7Dh),a
        inc hl
        ex (sp),hl
        ex (sp),hl
        djnz fm
        ret
; colori degli sprite di sotto, nel blocco nascosto (la Ferrari li ha gia')
bassi:  ld a,(SCB)
        xor 1
        add a,a
        add a,a
        add a,0E8h
        ld d,a
        ld e,224
        ld c,4
        call vset
        ld a,(NB)
        ld hl,BA
        jp colori
cambio: dec a                 ; 1 = la corsa e' finita
        jp z,FINECO
        inc a
        call carica
        call piutem
        jp GIRO
; registri per la parte alta (SCREEN 11 fermo)
regalto:
        outr 16h,0
        outr 7Fh,2
        outr 144,23           ; cruscotto: righe 144-159 della pagina 3; alla riga 16 si passa a zero (cambio16)
        outr 159,19           ; la riga 15
        outr 0Ah,8            ; niente sprite sul cruscotto (i pali della partenza)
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
        outr 1,16
        ld hl,PCUR+2
        outi
        outi
        outi
        outi
        outi
        outi
        outi
        outi
        outr 10,16
        ld hl,PCUR+20
        outi
        outi
        outi
        outi
        outr 15,16
        ld hl,PCUR+30
        outi
        outi
        ret
; ---- strada: 111 righe, 228 cicli l'una
DISEGNA:                      ; raster: 24, oppure 25 per chi aspetta un ciclo a ogni OUT
        ld a,(LENTO)
        add a,BSTR
        ld (9000h),a
        ld (BKS),a
        jp 8000h
; mentre si fanno i conti: alla riga 15 (R19 = 159) un'interruzione mette a zero il registro 23
apri16: ld hl,39h
        ld a,(38h)
        cp 0C3h
        jr z,ap2
        cp 6                  ; c'e' il nostro programma in pagina 0?
        jr nz,ap3
ap2:    ld a,0C3h
        ld (38h),a
        ld hl,int16
        ld (39h),hl
ap3:    xor a
        ld (F16),a
        ei
        ret
int16:  push af
        outr 0,23
        outr 8,8              ; da qui si rivedono gli sprite
        outr 98,19            ; la riga da guardare prima di r9sped
        in a,(99h)
        ld a,1
        ld (F16),a
        pop af
        ret
chiu16: ld a,(F16)
        or a
        jr z,chiu16
        di
        ld a,6
        ld (38h),a
        ld hl,100Bh
        ld (39h),hl
        ret
F16     equ 0EBEEh
SHY     equ 29
; scambio: tutto quello che e' pronto diventa visibile
; prima di aspettare la riga: IXL = posizione, IYH = tabella delle strisce (per il raster)
prera:  ld c,a
        ld a,(POS)
        db 0DDh
        ld l,a
        ld a,(RTV+1)
        db 0FDh
        ld h,a
        ld a,c
        ret

scambia:
        ld a,(R9K)
        ld (R9KV),a
        ld hl,(RTV)
        ld (LIB),hl
        ld hl,(RTP)
        ld (RTV),hl
        ld hl,(SKP)
        ld (SKS),hl
        ld a,(PSP)
        ld (PSA),a
        ld hl,SCA
        ld a,(hl)
        xor 1
        ld (hl),a
        inc hl
        ld a,(hl)
        xor 1
        ld (hl),a
        ld a,(MGN)
        ld (MGS),a
        call regalto
        call magr
avanza: ld hl,(PRO)           ; strada percorsa, a ogni quadro
        ld de,(VEL)
        add hl,de
        ld a,h
        ld h,0
        ld (PRO),hl
        ld c,a
        ld b,0
        ld hl,(POS)
        add hl,bc
        ld (POS),hl
        ret

sopra:  xor a
        ld (F16),a
        in a,(99h)
        ld a,(SCA)
        add a,a
        add a,a
        add a,0E0h
        ld d,a
        ld e,PVU*16
        push de
        inc d
        inc d
        ld e,0
        ld c,4
        call vset
        ld b,PVU              ; i primi posti vuoti: il video vero li guarda ancora mentre la tabella cambia, e ci disegnava pezzi di Ferrari all'orizzonte
so0:    ld a,217
        out (98h),a
        nop
        nop
        out (98h),a
        nop
        nop
        out (98h),a
        nop
        nop
        out (98h),a
        djnz so0
        ld a,(NT)
        ld hl,TA
        call posiz
        pop de
        ld c,4
        call vset
        ld a,(NT)
        ld hl,TA
        or a
        ret z
        ld c,98h
        ld de,4
        add hl,de
        ld (TMP),sp
        ld sp,hl
so1:    ex af,af'
        pop hl
        rept 16
        outi
        endm
        pop de
        pop de
        in a,(99h)
        rrca
        jr nc,so2
        outr 0,23
        outr 8,8
        outr 98,19
        ld a,1
        ld (F16),a
so2:    ex af,af'
        dec a
        jp nz,so1
        ld sp,(TMP)
        ret
PVU     equ 11
apri1b: ld a,(F16)
        or a
        ret nz
        jp apri16
ferr2:                        ; Ferrari nel blocco nascosto, se cambia posa: qui 6 file di colori e i posti,
        ld a,(SCB)            ; le altre 6 le manda sempre il raster
        xor 1
        ld c,a
        ld b,0
        ld hl,PBL
        add hl,bc
        add a,a
        add a,a
        add a,0E8h
        ld b,a                ; posto
        ld a,(hl)
        inc a
        jr nz,fe0
        push hl               ; blocco nuovo: anche i colori del fumo
        push bc
        ld d,b
        ld e,0
        ld c,4
        call vset
        ld a,2
fe00:   ld hl,(FUMI+4)
        ld bc,1098h
        otir
        dec a
        jr nz,fe00
        pop bc
        pop hl
fe0:    ld a,(PSP)
        cp (hl)
        ret z
        ld (hl),a
        call listaf
        push hl
        push bc
        ld d,b
        ld e,32
        ld c,4
        call vset
        ld a,12
        ld (FLA),a
        call colori
        pop bc
        ld d,b
        inc d
        inc d
        ld e,8
        ld c,4
        call vset
        pop hl
        ld a,12
        ld c,98h
fe1:    outi
        outi
        outi
        outi
        inc hl
        inc hl
        dec a
        jp nz,fe1
        ret
listaf: cp 5                  ; 5 e 6: viste del testacoda, in RAM
        jr c,lf1
        ld hl,GRAM+193
        ret z
        ld hl,GRAM+320+193
        ret
lf1:    add a,a               ; A = posa -> HL = elenco
        ld e,a
        ld d,0
        ld hl,AUTO
        add hl,de
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        inc hl
        ret
sotto:  ld a,(SCB)
        xor 1
        add a,a
        add a,a
        add a,0EAh
        ld d,a
        ld e,0
        ld c,4
        push de
        call vset
        ld hl,(FUP)
        ld c,98h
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
        pop de
        ld e,56
        ld c,4
        call vset
        ld a,(NB)
        ld hl,BA
posiz:  ld b,a                ; A voci da HL: si entra a meta' della fila, senza conti
        ld a,24
        sub b
        add a,a
        ld c,a
        add a,a
        add a,a
        add a,c               ; x10
        ld c,a
        ld b,0
        ex de,hl
        ld hl,ps1
        add hl,bc
        push hl
        ex de,hl
        ld c,98h
        ret
ps1:    rept 24
        outi
        outi
        outi
        outi
        inc l
        inc l
        endm
ps2:    ld a,216
        out (98h),a
        ret
colori: or a
        ret z
        ld c,98h
        ld de,4
        add hl,de
        ld (TMP),sp
        ld sp,hl
co1:    pop hl
        rept 16
        outi
        endm
        pop de
        pop de
        dec a
        jp nz,co1
        ld sp,(TMP)
        ret

; cifre della velocita': una per volta
tnuovo: ld hl,6*256+7         ; si parte con 67, come nell'originale
        ld (TIMU),hl
        ld a,TPASSO
        ld (TFR),a
        ld hl,0
        ld (POS),hl
        xor a
        ld (LPOS),a
        ret
TPASSO  equ 41                ; un'unita' ogni 1,37 secondi (misurato nell'originale)
TGIRO   equ 50                ; tempo aggiunto a fine tappa
; un'unita' in meno; a fine tappa (32768 passi) si aggiunge tempo
tempo:  ld (hl),TPASSO
        call segnat
        ld a,(ARR)
        or a
        ret nz
        ld hl,(POS)
        ld a,h
        or l
        ret z                 ; ancora fermi alla partenza
te1:    ld hl,TIMU
        ld a,(hl)
        or a
        jr z,te2
        dec (hl)
        ret
te2:    inc hl
        or (hl)
        ret z                 ; finito
        dec (hl)
        dec hl
        ld (hl),9
        ret
crono:  ld hl,TFR             ; il cronometro va sempre, anche se il cruscotto aspetta
        dec (hl)
        ret nz
        jp tempo
cifre:  ld a,(GIRC)           ; tre righe di una cifra per volta, solo le cifre cambiate
        dec a
        jp p,ci0
        ld hl,(VEL)           ; km/h = VEL/8
        srl h
        rr l
        srl h
        rr l
        srl h
        rr l
        ld de,100
        ld c,-1
ci1:    inc c
        or a
        sbc hl,de
        jr nc,ci1
        add hl,de
        ld a,l
        ld b,-1
ci2:    inc b
        sub 10
        jr nc,ci2
        add a,10
        ld (CIFV),a
        ld a,b
        ld (CIFV+1),a
        ld a,c
        ld (CIFV+2),a
        ld a,47
        ld (GIRC),a
        ret
cgiri:  jr z,cgir2            ; contagiri: 10 tacche sul massimo della marcia. Prima si contano...
        ld hl,(VEL)
        ld de,-150
        ld a,(MARCIA)
        or a
        jr z,tb0
        ld de,-230
tb0:    ld bc,10*256
tb1:    add hl,de
        jr nc,tb2
        inc c
        djnz tb1
tb2:    ld a,c
        ld (NTAC),a
        ret
cgir2:  ld a,(NTAC)           ; ...poi si preparano i pezzi
        ld c,a
        ld hl,CIFV+4
        ld de,TBAS
        ld b,5
tb3:    ld a,c
        cp 2
        jr c,tb4
        ld a,2
tb4:    or a
        jr z,tb5
        ex de,hl
        add a,(hl)
        ex de,hl
        jr tb6
tb5:    ld a,14
tb6:    ld (hl),a
        inc hl
        inc de
        ld a,c
        sub 2
        jr nc,tb7
        xor a
tb7:    ld c,a
        djnz tb3
        ; una lettera sola; quando conviene cambiare si alterna con una freccia
        ld a,(BLK)
        xor 1
        ld (BLK),a
        ld b,a
        ld a,(MARCIA)
        add a,10
        ld c,a
        djnz ci6c             ; un giro si' e uno no
        ld hl,(VEL)
        rrca
        jr c,ci6b
        ld de,-540h           ; bassa oltre 168 km/h
        add hl,de
        jr nc,ci6c
        ld c,12
        jr ci6c
ci6b:   ld a,h                ; alta sotto 96
        cp 3
        jr nc,ci6c
        ld c,13
ci6c:   ld a,c
        ld (CIFV+3),a
        ld hl,(TIMU)
        ld (CIFV+9),hl
        ld a,44
        ld (GIRC),a
        ret
TBAS:   db 14,14,14,16,18
; tutte le cifre da rifare
cifz:   push bc
        ld hl,CIFG
        ld b,11
cz1:    ld (hl),255
        inc hl
        djnz cz1
        pop bc
        ret
ci0:    ld (GIRC),a           ; tre righe per volta, le cifre uguali si saltano
        cp 45
        jp nc,cgiri
        ld c,a
        srl a
        srl a
        ld e,a
        ld d,0
        ld hl,CIFV
        add hl,de
        ld b,(hl)             ; cifra
        ld hl,CIFG
        add hl,de
        ld a,(hl)
        cp b
        jr nz,ci8
        ld a,e
        add a,a
        add a,a
        ld (GIRC),a
        ret z
        dec a
        jr ci0
ci8:    ld a,c
        and 3
        jr nz,ci9
        ld (hl),b
ci9:    ld hl,CPOS            ; posto
        add hl,de
        ld a,(hl)
ci4:    ld e,a
        ld l,b
        ld h,0
        ld d,h
        ld a,b
        add hl,hl
        push de
        ld e,a
        add hl,de             ; x3
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl             ; x48
        pop de
        ld a,c
        and 3
        ld d,2
        jr z,ci5
        ld bc,12
ci4b:   add hl,bc
        inc d
        inc d
        inc d
        dec a
        jr nz,ci4b
ci5:    ld bc,CIF
        add hl,bc
        ld a,BTAB
        ld (9000h),a
        ld (BKS),a
        ld a,d                ; indirizzo: 8000h + (16+riga)*128 + x/2
        add a,144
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
ci7:    push af
        ld c,4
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
        ret

; ---- comandi e guida (30 volte al secondo)
fisica: ld a,(0FBE5h)
        in a,(0AAh)
        and 0F0h
        or 8
        out (0AAh),a
        in a,(0A9h)
        cpl
        and 0F1h
        ld c,a                ; 7 destra 6 giu' 5 su 4 sinistra 0 spazio; 1 = freno (GRAPH)
        in a,(0AAh)
        and 0F0h
        or 6
        out (0AAh),a
        in a,(0A9h)
        and 4
        jr nz,fi0
        set 1,c
fi0:    ld a,15               ; joystick della porta 1
        out (0A0h),a
        in a,(0A2h)
        and 80h
        or 0Fh
        out (0A1h),a
        ld a,14
        out (0A0h),a
        in a,(0A2h)
        cpl
        ld b,a                ; 0 su 1 giu' 2 sinistra 3 destra 4 A 5 B
        bit 2,b
        jr z,fi1
        set 4,c
fi1:    bit 3,b
        jr z,fi2
        set 7,c
fi2:    ld a,2
        call joya
        bit 4,b
        jr z,fi3
        set 0,c
fi3:    bit 5,b
        jr z,fi4
        set 1,c
fi4:    bit 0,b               ; leva su o giu' = marcia, come le frecce
        jr z,fi4b
        set 5,c
fi4b:   bit 1,b
        jr z,fi5
        set 6,c
fi5:    ld a,(ARR)            ; al traguardo e negli incidenti si frena da soli
        ld hl,CRA
        or (hl)
        jr z,fi5a
        ld c,2
fi5a:   ld a,(TAS)
        ld b,a
        ld a,c
        ld (TAS),a
        bit 6,c               ; giu' = alta (H), su = bassa (L): ripremere la stessa non cambia niente
        ld a,1
        jr nz,fmar
        bit 5,c
        jr z,fi6
        dec a
fmar:   ld hl,MARCIA
        cp (hl)
        jr z,fi6
        ld (hl),a
        xor a
        ld (GIRC),a           ; si aggiorna subito in alto
fi6:    ld hl,(TIMU)
        ld a,h
        or l
        jr nz,fi7
        res 0,c               ; tempo finito: niente gas, ci si ferma piano e poi la classifica
        ld a,(ARR)
        or a
        jr nz,fi7
        ld hl,(VEL)
        ld a,h
        or l
        jr nz,fi7
        ld hl,FERMI
        inc (hl)
        ld a,(hl)
        cp 45
        jr c,fi7
        ld a,1
        ld (NUOVA),a
fi7:    call sempas
        jr nc,fi7b
        ld a,c
        and 0F2h              ; col rosso niente gas
        ld c,a
fi7b:
        ; velocita': bassa fino a 193 km/h e scattante, alta fino a 293 ma pigra sotto i 150
        ld hl,(VEL)
        bit 1,c
        jr z,fv1
        ld de,-40
        jr fv2
fv1:    bit 0,c
        ld de,-8
        jr z,fv2
        ld a,(MARCIA)
        or a
        ld de,14
        jr z,fv2
        ld de,4
        ld a,h
        cp 4
        jr c,fv2
        ld de,8
fv2:    add hl,de
        bit 7,h
        jr z,fv3
        ld hl,0
fv3:    ld de,928h            ; 293 km/h
        ld a,(MARCIA)
        or a
        jr nz,fv8
        ld de,608h            ; 193 km/h
fv8:    or a
        sbc hl,de
        add hl,de
        jr c,fv4
        ld a,l                ; oltre il massimo della marcia: si scende senza strappi
        sub e
        cp 24
        ld a,h
        sbc a,d
        jr nz,fv9
        ex de,hl
        jr fv4
fv9:    ld de,-24
        add hl,de
fv4:    ld a,(LAT+1)          ; fuori strada si rallenta
        bit 7,a
        jr z,fv5
        neg
fv5:    cp 98
        jr c,fv7
        ld a,h
        cp 3
        jr c,fv7
        ld de,-44
        add hl,de
fv7:    ld (VEL),hl
        ; curva
        ld a,(POS+1)
        ld e,a
        ld d,0
        ld hl,CURVE
        add hl,de
        ld b,(hl)
        ld a,(TRA)
        or a
        jr z,fc00
        ld b,0
fc00:   ld a,(BIV)            ; ramo scelto: la strada gira da quella parte
        cp 2
        jr nz,fc0
        ld a,(ZFOH)
        add a,4
        cp e
        jr c,fc0
        ld a,(RAMO)
        or a
        ld b,-26
        jr z,fc0
        ld b,26
fc0:
        ld a,(VEL+1)
        or a
        ld a,(CUR)
        jr z,fc2
        cp b
        jr z,fc2
        ld d,a
        sub b
        jp p,fc1              ; piu' grande: scende
        ld a,d
        inc a
        jr fc2
fc1:    ld a,d
        dec a
fc2:    ld (CUR),a
        ; HL = curva * velocita'
        ld e,a
        rlca
        sbc a,a
        ld d,a
        ld a,(VEL+1)
        ld hl,0
        or a
        jr z,fc4
        ld b,a
fc3:    add hl,de
        djnz fc3
fc4:    push hl
        ld de,(SKN)           ; il cielo scorre con la curva
        sra h
        rr l
        sra h
        rr l
        sra h
        rr l
        sra h
        rr l
        sra h
        rr l
        sra h
        rr l
        add hl,de
        ld a,h
        and 1
        ld h,a
        ld (SKN),hl
        pop hl
        ; la curva porta fuori: a 290 lo sterzo pareggia la curva 15, a 225 la 24, a 193 la 32
        ld a,(CUR)
        ld e,a
        rlca
        sbc a,a
        ld d,a
        ld a,(VEL+1)
        ld hl,FOCU
        add a,l
        ld l,a
        jr nc,fo1
        inc h
fo1:    ld a,(BIV)            ; al bivio la meta': il ramo gira forte da solo
        or a
        ld a,(hl)
        jr z,fo4
        srl a
fo4:    add a,a
        ld hl,0
        ld b,7
fo2:    add hl,hl
        add a,a
        jr nc,fo3
        add hl,de
fo3:    djnz fo2
        ex de,hl
        ld hl,(LAT)
        or a
        sbc hl,de
        ld a,(VEL+1)
        or a
        ld de,0
        jr z,fs3
        ld de,120h
        cp 3
        jr c,fs0
        ld de,3A0h
fs0:    bit 7,c
        jr z,fs1
        add hl,de
fs1:    bit 4,c
        jr z,fs3
        or a
        sbc hl,de
fs3:    ld a,h
        bit 7,a
        jr nz,fs4
        cp 118
        jr c,fs5
        ld hl,118*256
        jr fs5
fs4:    cp 138
        jr nc,fs5
        ld hl,138*256
fs5:    ld (LAT),hl
        ld a,(CRA)
        or a
        jr nz,sg6b
        ; posa della Ferrari
        ld a,(POSA)
        ld b,2
        bit 7,c
        jr z,fp1
        inc b
        inc b
fp1:    bit 4,c
        jr z,fp2
        dec b
        dec b
fp2:    ld a,(CONT)
        inc a
        ld (CONT),a
        and 3
        ld a,(POSA)
        jr nz,fp4
        cp b
        jr z,fp4
        jr c,fp3
        dec a
        dec a
fp3:    inc a
fp4:    ld (POSA),a
        ld b,0                ; sgommata? partenza da fermi col gas, o curva forte oltre 170 km/h sterzando
        ld hl,(VEL)
        ld a,h
        cp 2
        jr nc,sg1
        bit 0,c
        jr z,sg9
        ld a,(MARCIA)
        or a
        jr nz,sg9
        ld a,h
        or l
        jr z,sg9
        jr sg8
sg1:    ld de,-550h
        add hl,de
        jr nc,sg9
        ld a,(CUR)
        add a,13
        cp 27
        jr c,sg9
        ld a,(POSA)
        cp 2
        jr z,sg9
        ld a,c
        and 90h
        jr z,sg9
sg8:    ld b,5                ; dura almeno 5 giri, senza sfarfallare
sg9:    ld a,(SGO)
        or a
        jr z,sg7
        dec a
sg7:    or b
        cp 6
        jr c,sg6
        ld a,5
sg6:    ld (SGO),a
sg6b:
        ld hl,(POS)
        ld (POSO),hl
        jp corsa
FOCU:   db 0,2,5,11,18,27,38,53,71,94
CPOS:   db 216,208,200,88,100,108,116,124,132,56,48
PSGI:   db 7,09Ch, 8,12, 9,11, 10,0
AL0:    dw 500
        db 2,0,9
        dw 900
        db 0,1,12
; ---- rumori: motore (due voci un po' stonate, l'altezza segue velocita' e marcia), botta
; un quadro di musica PSG: 7 byte (tre voci: altezza 12 bit e volume; rumore). La terza voce si cede a gomme e botte
psg:    ld c,0A1h
        xor a
        out (0A0h),a
        outi
        inc a
        out (0A0h),a
        ld a,(hl)
        out (0A1h),a          ; conta solo la meta' bassa
        ld d,8
        call psgv
        ld a,2
        out (0A0h),a
        outi
        inc a
        out (0A0h),a
        ld a,(hl)
        out (0A1h),a
        inc d
        call psgv
        ld a,(SGO)
        ld e,a
        ld a,(URT)
        or e
        ret nz
        ld a,4
        out (0A0h),a
        outi
        inc a
        out (0A0h),a
        ld a,(hl)
        out (0A1h),a
        inc d
        call psgv
        dec hl                ; l'arpeggio un po' piu' piano
        ld a,(hl)
        inc hl
        bit 6,(hl)
        jr z,pg0
        rrca
        rrca
        rrca
        rrca
        and 15
        sub 2
        jr nc,pg0b
        xor a
pg0b:   out (0A1h),a
pg0:    ld a,6
        out (0A0h),a
        ld a,(hl)
        and 1Fh
        out (0A1h),a
        ld a,7
        out (0A0h),a
        ld a,98h
        bit 7,(hl)
        jr z,pg1
        or 4
pg1:    bit 6,(hl)
        jr z,pg2
        or 20h
pg2:    out (0A1h),a
        ret
psgv:   ld a,d
        out (0A0h),a
        ld a,(hl)
        rrca
        rrca
        rrca
        rrca
        and 15
        out (0A1h),a
        inc hl
        ret
; si passa al pezzo dopo (14 byte = due quadri)
; con la musica PSG il motore sta nella terza voce, un quadro si' e uno no, quando non c'e' la batteria ne' gomme ne' botte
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
musps:  ld hl,(MPA)
        ld de,7
        add hl,de
        ld (MPB),hl
        add hl,de
        ld a,(MBA)
        ld (MBK+1),a
        ld c,a
        ld de,FINP
        or a
        sbc hl,de
        add hl,de
        jp nz,mz1
        inc c
        ld hl,0A000h
        jp mz1
suoni:  ld de,(VEL)
        ld h,d
        ld l,e
        srl h
        rr l
        ld a,(MARCIA)
        or a
        jr nz,su1
        ld d,h                ; in bassa 3/4
        ld e,l
        srl d
        rr e
        add hl,de
su1:    ld a,(FMP)            ; con la musica PSG niente motore: solo le botte
        cp 2
        jr nz,su1b
        xor a                 ; con l'SCC la voce C e' dei tamburi: si tocca solo per gomme e botte
        ld (SOLO),a
        ex de,hl
        ld hl,1500
        or a
        sbc hl,de
        ld a,8                ; il motore un gradino sotto: l'SCC suona piu' piano dell'FM
        out (0A0h),a
        ld a,11
        out (0A1h),a
        ld a,9
        out (0A0h),a
        ld a,10
        out (0A1h),a
        ld a,(SGO)
        ld c,a
        ld a,(URT)
        or c
        jr nz,su1c
        ld a,(SBU)
        or a
        jp z,fm0
        xor a
        ld (SBU),a
        ld a,10
        out (0A0h),a
        xor a
        out (0A1h),a
        jp fm0
su1c:   ld (SBU),a
        jr su7
su1b:   or a
        jr nz,su5
        ld a,(SGO)
        ld c,a
        ld a,(URT)
        or c
        ret z
        ld a,1
        ld (SOLO),a
        jr su6
su5:    xor a
        ld (SOLO),a
su6:    ex de,hl
        ld hl,1500
        or a
        sbc hl,de
su7:    ld a,5
        out (0A0h),a
        xor a
        out (0A1h),a
        ld a,7
        out (0A0h),a
        ld a,(SGO)
        or a
        ld a,98h              ; voce C = fischio e fruscio per le gomme
        jr nz,su2
        ld a,9Ch              ; oppure rumore bianco per la botta
su2:    out (0A1h),a
        ld a,(SGO)
        or a
        jr nz,fm0
        ld a,10
        out (0A0h),a
        ld a,(URT)
        out (0A1h),a
        or a
        jr z,fm0
        dec a
        ld (URT),a
fm0:    ld a,(SOLO)
        or a
        ret nz
        ld a,(CONT)
        rrca
        jr c,fm1
        xor a
        out (0A0h),a
        ld a,l
        out (0A1h),a
        ld a,1
        out (0A0h),a
        ld a,h
        out (0A1h),a
        jr fm2
fm1:    ld de,11
        add hl,de
        ld a,2
        out (0A0h),a
        ld a,l
        out (0A1h),a
        ld a,3
        out (0A0h),a
        ld a,h
        out (0A1h),a
fm2:
        ret
; stridio delle gomme, un passo a quadro: solo quando c'e' il fumo
stridio:
        ld a,(SGO)
        or a
        ret z
        ld hl,STRI
        ld a,(STP)
        inc a
        cp 3
        jr c,sr1
        xor a
sr1:    ld (STP),a
        add a,a
        ld e,a
        ld d,0
        add hl,de
        ld a,4                ; fischio acuto con fruscio: diverso dalle note della musica
        out (0A0h),a
        ld a,(hl)
        out (0A1h),a
        inc hl
        ld a,5
        out (0A0h),a
        xor a
        out (0A1h),a
        ld a,6
        out (0A0h),a
        ld a,3
        out (0A1h),a
        ld a,10
        out (0A0h),a
        ld a,(hl)
        out (0A1h),a
        ret
STRI:   db 84,10, 93,9, 79,10
; ---- registri di scorrimento delle 112 righe
BCAL    equ 16
CBK     equ 0E3D2h            ; banco della curva in uso
CTAB    equ 0A000h
calc:   ld a,BCAL
        ld (0B000h),a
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
        ld (9000h),a
        ld (BKS),a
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
        ld (TMP),sp
        push hl
        ld hl,(LAT)           ; /128 + /1024
        add hl,hl
        ld a,h
        ld e,a
        sbc a,a
        ld d,a
        ld h,d
        ld l,e
        sra h
        rr l
        sra h
        rr l
        sra h
        rr l
        ld b,h                ; strada piu' larga: x1,875
        ld c,l
        ld h,d
        ld l,e
        add hl,hl
        or a
        sbc hl,bc
        sra h                 ; meta' (unita' da 2 punti) e al contrario
        rr l
        xor a
        sub l
        ld e,a
        sbc a,a
        sub h
        ld d,a
        pop hl
        ld bc,64
        add hl,bc
        ld (SPR),hl
        or a
        sbc hl,bc
        ld a,(BFA)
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
        ld a,(RTN+1)
        cp RT1/256
        jp z,CTAB+12
        jp nc,CTAB+15
        jp CTAB+9
cl_1:   ld (TMP),sp
        ld sp,hl
        ld hl,0C000h          ; -64: la tabella comincia li' e fuori non si va
        ld a,(RTN+1)
        cp RT1/256
        jp z,CTAB+3
        jp nc,CTAB+6
        jp CTAB+0
; ---- elenchi degli sprite per la geometria in lavorazione
; voce: riga, colonna, disegno, 0, colori (2)
costrt: ld a,(ARCF)           ; il cartellone ha gia' fatto l'elenco di sopra
        or a
        ret nz
        ld (MGN),a
        ld iy,MAXT*256        ; sopra l'orizzonte
        ld de,TA
        ld a,(BIV)
        or a
        jr z,cs0
        ld b,a
        ld a,(CONT)
        and 8
        jr z,cs0
        ld hl,FRECCE
        djnz fr_2             ; ramo scelto: solo la sua
        call fr_s
        jr fr_3
fr_2:   ld a,(TRA)            ; la tappa nuova arriva: via la freccia
        or a
        jr nz,cs0
        ld a,(RAMO)
        or a
        jr nz,fr_3
        call fr_s
        jr cs0
fr_3:   ld a,(FRECCE+1)       ; destra
        ld c,192
        jr fr_4
fr_s:   ld a,(FRECCE)
        ld c,48
fr_4:   ex af,af'
        ld a,36
        ld (de),a
        inc e
        ld a,c
        ld (de),a
        inc e
        ex af,af'
        ld (de),a
        inc e
        inc e
        ld hl,FRECCE+2
        ldi
        ldi
        db 0FDh
        dec h
        ld a,c
        cp 190                ; LDI ha tolto 2
        ret nz
cs0:    ld ix,OL
        ld a,(OLN)
        or a
        jr z,cs3
        ld b,a
cs1:    push bc
        ld a,(ix+3)
        ld c,a
        ld b,0
        ld hl,OGT
        call palo
        call metti1
        ld bc,4
        add ix,bc
        pop bc
        djnz cs1
cs3:    db 0FDh
        ld b,h
        ld a,MAXT
        sub b
        ld (NT),a
        ret
quanti: ld a,(LENTO)          ; posti per gli sprite di sotto
        ld b,a
        ld a,(FLA)
        or a
        ld a,MAXB
        jr z,qu1
        ld a,15
qu1:    sub b
        ld (MXB),a
        db 0FDh
        ld l,0
        db 0FDh
        ld h,a
        ret
costrb: call quanti
        ld de,BA
        ld ix,OC              ; prima le auto
        ld a,(ix+1)
        cp 128
        jr z,cb1
        ld l,(ix+4)
        ld h,(ix+5)
        call metti2
cb1:    ld ix,OC+6
        ld a,(ix+1)
        cp 128
        jr z,cb2
        ld l,(ix+4)
        ld h,(ix+5)
        call metti2
cb2:    ld hl,FUNO            ; fumo: niente con un'auto di fianco o in testacoda (al massimo 8 sprite per riga)
        ld (FUP),hl
        ld a,(SGO)
        or a
        jr z,cb3
        ld a,(CRA)
        or a
        jr nz,cb3
        ld hl,OC+1
        call fuv
        jr nc,cb3
        ld hl,OC+7
        call fuv
        jr nc,cb3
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
        jr cb3
fuv:    ld a,(hl)             ; riporto = non da' fastidio
        cp 128
        ccf
        ret c
        inc l
        inc l
        ld a,(hl)
        cp 75
        ret
FUNO:   db 217,0,0,0,0,0,217,0,0,0
FUP     equ 0E3F2h
cb3:    xor a
        ld (RIS),a
        ld ix,OL
        ld a,(OLN)
        or a
        jr z,cs6
        ld b,a
cs4:    push bc
        ld a,(ix+3)
        ld c,a
        ld b,0
        ld hl,OGB
        call palo
        ld a,(RIS)            ; 255 = quote finite
        inc a
        jr z,cqf
        push hl
        db 0FDh
        ld a,h
        cp 16                 ; se c'e' posto, il primo ne lascia sei agli altri e il secondo due
        ld c,0
        jr nc,cq1
        ld a,(RIS)            ; gia' ridotto dal primo?
        or a
        ld a,255
        jr z,cq5
        ld c,2
        jr cq2
cq5:    ld (RIS),a
        jr cq3
cq1:    ld a,(OLN)
        dec a
        jr z,cq3
        ld c,6
cq2:    ld (RIS),a
        db 0FDh
        ld a,h
        sub c
        jr c,cq3
        jr z,cq3
        db 0FDh
        ld h,a
        jr cq4
cq3:    ld c,0
cq4:    ld a,c
        ld (RI2),a
        pop hl
        call metti2
        ld a,(RI2)
        ld c,a
        db 0FDh
        ld a,h
        add a,c
        db 0FDh
        ld h,a
        jr cqn
cqf:    call metti2
cqn:    ld bc,4
        add ix,bc
        pop bc
        djnz cs4
cs6:    ld a,(ARCF)
        or a
        call nz,arcb
        db 0FDh
        ld b,h
        ld a,(MXB)
        sub b
        ld (NB),a
        ; pronto
        ld a,(BSN)
        ld (BSP),a
        ld hl,(RTN)
        ld (RTP),hl
        ld hl,(LIB)
        ld (RTN),hl
        ld hl,(SKN)
        ld (SKP),hl
        ld a,(POSA)
        ld (PSP),a
        ret
; ---- musica: i valori del chip FM sono gia' pronti in cartuccia, il raster li manda; qui si passa al pezzo dopo
musica: ld hl,(MPA)           ; il quadro B suona la seconda meta' di questo pezzo
        ld de,RECA
        add hl,de
        ld (MPB),hl
        ld de,REC-RECA
        add hl,de
        ld a,(MBA)
        ld (MBK+1),a
        ld c,a
        ld de,FINB
        or a
        sbc hl,de
        add hl,de
        jr nz,mz1
        inc c
        ld hl,0A000h
mz1:    ld a,(MFB)            ; fine della canzone: si riprende dal ritornello
        cp c
        jr nz,mz2
        ld de,(MFP)
        or a
        sbc hl,de
        add hl,de
        jr nz,mz2
        ld a,(MLB)
        ld c,a
        ld hl,(MLP)
mz2:    ld a,c
        ld (MBA),a
        ld (MBK),a
        ld (MPA),hl
mzk:    in a,(0AAh)           ; tasti 1 2 3: canzone
        and 0F0h
        out (0AAh),a
        in a,(0A9h)
        cpl
        and 0Eh
        ret z
        ld b,0
        bit 1,a
        jr nz,mz3
        inc b
        bit 2,a
        jr nz,mz3
        inc b
mz3:    ld a,(MCN)
        cp b
        ret z
        ld a,b
brano:  ld (MCN),a
        ld c,a
        ld a,(FMP)
        cp 2
        ld a,c
        jr nz,br0
        add a,a
        add a,c
        ld c,a
        ld b,0
        ld hl,BRANIS
        add hl,bc
        ld de,SPB
        ld bc,3
        ldir
        xor a
        ld (SCB_),a
        ret
br0:
        add a,a
        add a,a
        add a,a
        add a,c
        ld c,a
        ld b,0
        ld hl,BRANI
        ld a,(FMP)
        or a
        jr nz,br1
        ld hl,BRANIP
br1:
        add hl,bc
        ld de,MBA
        ld bc,9
        ldir
        ld a,(MBA)
        ld (MBK),a
        ret
; accende l'FM esterno (FM-PAC e simili); quello interno e' sempre acceso
fmpac:  ld b,0
fp0_:   push bc
        ld hl,0FCC1h
        ld e,b
        ld d,0
        add hl,de
        ld a,(hl)
        and 80h
        or b
        ld c,a
        ld b,1
        jp p,fp1_
        ld b,4
fp1_:   push bc
        ld a,c
        ld hl,4018h
        ld de,PACT
        ld b,8
fp2_:   push af
        push bc
        push de
        call 0Ch
        pop de
        pop bc
        ld c,a
        ld a,(de)
        cp c
        jr nz,fp3_
        pop af
        inc hl
        inc de
        djnz fp2_
        push af
        ld hl,7FF6h
        call 0Ch
        or 1
        ld e,a
        pop af
        push af
        ld hl,7FF6h
        call 14h
fp3_:   pop af
        pop bc
        ld a,c
        add a,4
        ld c,a
        djnz fp1_
        pop bc
        inc b
        ld a,b
        cp 4
        jr nz,fp0_
        ret
PACT:   db "PAC2OPLL"
cercaf:  ld b,0
fq0_:   push bc
        ld hl,0FCC1h
        ld e,b
        ld d,0
        add hl,de
        ld a,(hl)
        and 80h
        or b
        ld c,a
        ld b,1
        jp p,fq1_
        ld b,4
fq1_:   push bc
        ld a,c
        ld hl,401Ch
        ld de,PACT+4
        ld b,4
fq2_:   push af
        push bc
        push de
        call 0Ch
        pop de
        pop bc
        ld c,a
        ld a,(de)
        cp c
        jr nz,fq3_
        pop af
        inc hl
        inc de
        djnz fq2_
        ld a,1
        ld (FMP),a
        push af
fq3_:   pop af
        pop bc
        ld a,c
        add a,4
        ld c,a
        djnz fq1_
        pop bc
        inc b
        ld a,b
        cp 4
        jr nz,fq0_
        ret
        include "musica.asm"
        include "musica_psg.asm"
BRANIS:
        db 22
        dw 40960
        db 126
        dw 48726
        db 130
        dw 43434
SV equ 0EC00h
BKS equ SV+14
SBU equ SV+15
KBA equ 0B000h
K5 equ 1
        include "../../scc/suonascc.asm"
; ---- le altre auto
centro: ld a,c                ; C = riga vecchia (distanza) -> DE = centro della strada, B = 0
        add a,128
        ld l,a
        ld h,YT/256
        ld l,(hl)
        ld a,(RTN+1)
        ld h,a
        ld b,0
        ld e,(hl)
        ld d,b
        sla e
        rl d
        ret
caso:   ld a,(SEME)
        ld l,a
        add a,a
        add a,a
        add a,l
        add a,57
        ld (SEME),a
        ret
traffico:
        ld ix,AL
        ld iy,OC
        call unauto
        ld ix,AL+5
        ld iy,OC+6
        call unauto
        ld a,(OC+3)           ; la piu' vicina davanti
        ld b,a
        ld a,(OC+6+3)
        cp b
        ret c
        ret z
        ld hl,OC
        ld de,OC+6
        ld b,6
tr1:    ld c,(hl)
        ld a,(de)
        ld (hl),a
        ld a,c
        ld (de),a
        inc hl
        inc de
        djnz tr1
        ret
unauto: xor a
        ld (W+31),a
        ld (iy+1),128         ; non si vede
        ld (iy+3),a
        ld l,(ix+0)
        ld h,(ix+1)
        push hl
        call semros
        pop hl
        ld de,0
        jr c,ua_f             ; col rosso stanno ferme anche loro
        ld e,(ix+4)
ua_f:   add hl,de
        ld (ix+0),l
        ld (ix+1),h
        ld de,(POSO)
        or a
        sbc hl,de             ; distanza
        bit 7,h
        jp nz,ua_p
        ld a,(BIV)            ; al bivio non ne arrivano altre
        dec a
        jr z,ua8
        ld a,(TRA)            ; e nemmeno mentre cambia il paesaggio
        dec a
        jr z,ua8
        ld a,(BFA)
        or a
        jr z,uac
ua8:    ld a,h
        cp 3
        jr nc,ua0
uac:    ld a,h
        cp 4
        jr nc,ua0             ; troppo avanti: aspetta
        srl h
        rr l
        srl h
        rr l
        ld h,ZIR/256
        ld a,(hl)
        cp 255
        jp nz,ua3
        ld a,l                ; vicinissima: e' passata da questa parte o ci siamo entrati dentro?
        cp 10
        jp c,ua_q
        jp ua1
ua_p:   ld a,h                ; superata da poco (al massimo due giri): idem
        inc a
        jp nz,ua1
        ld a,l
        cp 160
        jp c,ua1
ua_q:   ld a,1
        ld (W+31),a
        ld a,100
        jp ua3
ua_r:   ld (iy+1),128         ; di fianco: sorpassata davvero
        ld (iy+3),0
ua1:    call caso             ; sorpassata: ne arriva un'altra
        ld l,a
        ld h,4
        ld de,(POSO)
        add hl,de
        ld (ix+0),l
        ld (ix+1),h
        call caso
        rrca
        rrca
        rrca
        ld c,a
        and 1
        ld (ix+3),a
        ld a,c
        rrca
        and 3
        jr z,ua2
        dec a
ua2:    ld (ix+2),a           ; corsia 0 1 2
        ret
ua0:    ld hl,1030
        add hl,de
        ld (ix+0),l
        ld (ix+1),h
        ret
ua3:    ld c,a
        ld b,0
        ld l,a
        inc l
        ld h,YT/256
        ld a,(hl)
        ld (iy+2),a
        ld (iy+3),c
        push bc
        call centro
        pop bc
        ld hl,CORS
        add hl,bc
        ld a,(ix+2)
        dec a
        jr z,ua5
        ld l,(hl)
        ld h,0
        ex de,hl
        jp m,ua4
        add hl,de
        jr ua6
ua4:    or a
        sbc hl,de
        jr ua6
ua5:    ex de,hl
ua6:    call bvau
        jp c,ua1
        ld de,40
        add hl,de
        ld a,h
        cp 2
        ret nc
        or a
        jr z,ua7
        ld a,l
        cp 80
        ret nc
ua7:    or a
        sbc hl,de
        ld (iy+0),l
        ld (iy+1),h
        ld a,c                ; all'orizzonte si vedrebbero solo le ruote
        cp 2
        jr nc,uax
        ld (iy+1),128
uax:    ; tamponamento
        ld a,c
        cp 86
        jr c,ua9
        ld a,h
        or a
        jr nz,ua9
        ld a,l
        sub 128-38
        cp 76
        jr nc,ua9
        ld hl,(VEL)
        srl h
        rr l
        ld (VEL),hl
        ld a,14
        ld (URT),a
        ld hl,(POSO)          ; l'altra schizza avanti
        ld de,108
        add hl,de
        ld (ix+0),l
        ld (ix+1),h
        jp ua_m
ua9:    ld a,(W+31)
        or a
        jp nz,ua_r
ua_m:   ld hl,MISA
        add hl,bc
        ld a,(hl)
        ld l,(ix+3)
        dec l
        jr nz,ub1
        add a,10
ub1:    add a,a
        ld c,a
        ld hl,OGA
        add hl,bc
        ld a,(hl)
        ld (iy+4),a
        inc hl
        ld a,(hl)
        ld (iy+5),a
        ret
palo:   add hl,bc
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ret
pali:   ld a,(BIV)            ; dopo il bivio e mentre si cambia tappa non c'e' niente ai bordi
        cp 2
        jr nz,pa_0
        xor a
        ld (OLN),a
        ld (PLR),a
        ret
pa_0:   ld ix,OL
        ld hl,(POSO)
        add hl,hl             ; casella (9 bit), la prossima
        ld l,h
        ld h,0
        rl h
        ld bc,OBT+1
        add hl,bc
        push hl
        exx
        pop hl
        exx
        ld hl,(POSO)
        ld a,l
        rlca
        ld a,h
        adc a,a
        and 1
        ld h,a                ; lato del primo
        ld a,l
        and 127
        ld e,a
        ld a,128
        sub e
        rrca
        rrca
        and 63
        ld l,a
        ld a,14
        add a,h
        ld h,a
        push hl
        pop iy                ; IYH = conto (il bit 0 dice il lato), IYL = distanza
og1:    exx
        ld a,(hl)
        inc hl
        exx
        or a
        jp z,og9
        ld (OBV),a
        db 0FDh
        ld e,l
        ld d,ZIR/256
        ld a,(de)
        ld c,a
        inc a
        jp z,og9
        ld l,a
        ld h,YT/256
        ld a,(hl)
        ld (ix+2),a
        call centro
        ld hl,FUO
        add hl,bc
        add hl,bc
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ex de,hl
        ld a,(OBV)
        and 20h
        jr z,un1
        add hl,de
        jr un2
un1:    or a
        sbc hl,de
un2:    ld (ix+0),l
        ld (ix+1),h
        ld a,h
        or a
        jr z,un3
        inc a
        jr z,un4
        cp 2
        jr nz,og9
        ld a,l
        cp 40
        jr nc,og9
        jr un3
un4:    ld a,l
        cp 216
        jr c,og9
un3:    ld hl,MIS
        add hl,bc
        ld a,(hl)
        add a,a
        ld hl,OBV
        bit 1,(hl)            ; secondo oggetto
        jr z,un5
        add a,16
un5:    ld (ix+3),a
        ld bc,4
        add ix,bc
og9:    db 0FDh
        ld a,l
        add a,32
        jr c,og8
        db 0FDh
        ld l,a
        db 0FDh
        dec h
        db 0FDh
        ld a,h
        cp 10                 ; meta' adesso, le altre caselle nel quadro B
        jr z,og7
        cp 8
        jp nc,og1
og8:    xor a
        ld (PLR),a
        db 0DDh
        ld a,l
        sub OL AND 255
        rrca
        rrca
        and 63
        ld (OLN),a
        ret
og7:    ld (PLX),ix
        ld (PLY),iy
        exx
        ld (PLH),hl
        exx
        ld a,1
        ld (PLR),a
        ret
; il resto delle caselle
pali2:  ld a,(PLR)
        or a
        ret z
        ld ix,(PLX)
        ld iy,(PLY)
        exx
        ld hl,(PLH)
        exx
        jp og1
PLR     equ 0EB90h
PLX     equ 0EB92h
PLY     equ 0EB94h
PLH     equ 0EB96h

metti1:                       ; HL = voci, IX = oggetto, IYH = posti liberi
        db 0FDh
        ld a,h
        or a
        ret z
        ld b,(hl)
        inc hl
        ld c,255              ; LDI scala C, B resta
        ld a,(ix+2)
        dec a
        db 0FDh
        ld l,a
        push ix
        push hl
        ld l,(ix+0)
        ld h,(ix+1)
        push hl
        pop ix
        pop hl
        db 0DDh
        ld a,h
        or a
        jp nz,qi1
        db 0DDh
        ld a,l
        sub 32
        cp 192
        jp nc,qi1
ve1:   ld a,(hl)
        inc hl
        db 0FDh
        add a,l
        cp 127
        jr nc,vs1
        ld (de),a
        inc e
        ld a,(hl)
        inc hl
        db 0DDh
        add a,l
        ld (de),a
        inc e
        ldi
        ldi
        ldi
        ldi
        db 0FDh
        dec h
        jr z,vef1
        djnz ve1
vef1:   pop ix
        ret
vs1:   inc hl
        inc hl
        inc hl
        inc hl
        inc hl
        djnz ve1
        pop ix
        ret
qi1:    xor a
        ld (LSX),a
        push hl
        inc hl
        call qcol
        ld (LSN),a
        pop hl
le1:    ld a,(hl)
        inc hl
        db 0FDh
        add a,l
        cp 127
        jr nc,lt1
        ld (de),a
        inc e
        ld a,(hl)
        db 0DDh
        add a,l
        ld (de),a
        db 0DDh
        ld a,h
        adc a,0
        bit 7,(hl)
        jr z,lq1
        dec a
lq1:    or a
        jr nz,lr1
        ld a,(LSX)
        or a
        jr z,qk1
        push bc
        ld b,a
        ld a,(de)
        cp b
        pop bc
        jr nc,qk1
        call qdet
        jr nz,qv1             ; dettaglio rimasto senza fondo
qk1:    inc hl
        inc e
        ldi
        ldi
        ldi
        ldi
        db 0FDh
        dec h
        jr z,lef1
        dec b
        jp nz,le1
lef1:   pop ix
        ret
lr1:    inc a
        call z,qsin
qv1:    dec e
lt1:    inc hl
        inc hl
        inc hl
        inc hl
        inc hl
        dec b
        jp nz,le1
        pop ix
        ret
qcol:   push hl               ; HL = scostamento x della voce -> A = colore
        inc hl
        inc hl
        inc hl
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ld a,(hl)
        and 15
        pop hl
        ret
qdet:   push bc               ; NZ = dettaglio
        ld a,(LSN)
        ld b,a
        call qcol
        cp b
        pop bc
        ret
qsin:   call qdet             ; pezzo di fondo a cavallo del bordo: i dettagli prima della sua fine saltano
        ret nz
        ld a,(de)
        add a,16
        ret nc
        push bc
        ld b,a
        ld a,(LSX)
        cp b
        jr nc,qsi1
        ld a,b
        ld (LSX),a
qsi1:   pop bc
        ret
LSX     equ 0E3F4h
LSN     equ 0E3F5h
metti2:                       ; HL = voci, IX = oggetto, IYH = posti liberi
        db 0FDh
        ld a,h
        or a
        ret z
        ld b,(hl)
        inc hl
        ld c,255              ; LDI scala C, B resta
        ld a,(ix+2)
        dec a
        db 0FDh
        ld l,a
        push ix
        push hl
        ld l,(ix+0)
        ld h,(ix+1)
        push hl
        pop ix
        pop hl
        db 0DDh
        ld a,h
        or a
        jp nz,qi2
        db 0DDh
        ld a,l
        sub 32
        cp 192
        jp nc,qi2
ve2:   ld a,(hl)
        inc hl
        db 0FDh
        add a,l
        cp 113
        jr c,vs2
        ld (de),a
        inc e
        ld a,(hl)
        inc hl
        db 0DDh
        add a,l
        ld (de),a
        inc e
        ldi
        ldi
        ldi
        ldi
        db 0FDh
        dec h
        jr z,vef2
        djnz ve2
vef2:   pop ix
        ret
vs2:   inc hl
        inc hl
        inc hl
        inc hl
        inc hl
        djnz ve2
        pop ix
        ret
qi2:    xor a
        ld (LSX),a
        push hl
        inc hl
        call qcol
        ld (LSN),a
        pop hl
le2:    ld a,(hl)
        inc hl
        db 0FDh
        add a,l
        cp 113
        jr c,lt2
        ld (de),a
        inc e
        ld a,(hl)
        db 0DDh
        add a,l
        ld (de),a
        db 0DDh
        ld a,h
        adc a,0
        bit 7,(hl)
        jr z,lq2
        dec a
lq2:    or a
        jr nz,lr2
        ld a,(LSX)
        or a
        jr z,qk2
        push bc
        ld b,a
        ld a,(de)
        cp b
        pop bc
        jr nc,qk2
        call qdet
        jr nz,qv2             ; dettaglio rimasto senza fondo
qk2:    inc hl
        inc e
        ldi
        ldi
        ldi
        ldi
        db 0FDh
        dec h
        jr z,lef2
        dec b
        jp nz,le2
lef2:   pop ix
        ret
lr2:    inc a
        call z,qsin
qv2:    dec e
lt2:    inc hl
        inc hl
        inc hl
        inc hl
        inc hl
        dec b
        jp nz,le2
        pop ix
        ret
        include "biv.asm"
        include "riga99.asm"
        include "sema.asm"
        include "tras.asm"
        include "menu.asm"
        if ($ AND 255)>0
        ds 256-($ AND 255)
        endif
YT:     db 0,130,131,131,132,133,134,134,135,136,137,137,138,139,140,140,141,142,143,143,144,145,146,146,147,148,148,149,150,151,151,152,153,154,154,155,156,157,157,158,159,160,160,161,162,163,163,164,165,165,166,167,168,168,169,170,171,171,172,173,174,174,175,176,177,177,178,179,179,180,181,182,182,183,184,185,185,186,187,188,188,189,190,191,191,192,193,194,194,195,196,196,197,198,199,199,200,201,202,202,203,204,205,205,206,207,208,208,209,210,211,211,212,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1,1,2,3,4,4,5,6,7,7,8,9,10,10,11,12,13,13,14,15,16,16,17,18,18,19,20,21,21,22,23,24,24,25,26,27,27,28,29,30,30,31,32,33,33,34,35,35,36,37,38,38,39,40,41,41,42,43,44,44,45,46,47,47,48,49,49,50,51,52,52,53,54,55,55,56,57,58,58,59,60,61,61,62,63,64,64,65,66,66,67,68,69,69,70,71,72,72,73,74,75,75,76,77,78,78,79,80,81,81,82
FINER:
        ds 8000h-$,255
