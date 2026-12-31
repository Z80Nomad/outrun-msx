; Out Run per MSX2+ - prova della tappa 1. Z80 a 3,58 MHz, V9958, 128 KB di memoria video
; righe 0-15 punteggio (SCREEN 11), 16-99 paesaggio (SCREEN 12, 512 punti), 100-211 strada (SCREEN 5 a registri)
        org 4000h
        db "AB"
        dw INIZIO,0,0,0,0,0,0
R8      equ 0EA80h            ; fa fare HL all'R800
R8M     equ 0EAB9h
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
        cp 3
        jp nc,okm
        ; serve un turbo R
        ei
        call 6Ch
        ld hl,noo
no1:    ld a,(hl)
        or a
        jr z,$
        call 0A2h
        inc hl
        jr no1
noo:    db "SERVE TURBO R",0
okm:    ld a,(2Dh)            ; turbo R: si gira con lo Z80 (CHGCPU), i tempi sono contati li' sopra
        cp 3
        ld a,80h
        call nc,180h
        di
        xor a
        ld (6000h),a
        inc a
        ld (6800h),a
        ld a,BNUC             ; RAM veloce e R800
        ld (7000h),a
        ld hl,8C00h
        ld de,0C000h
        ld bc,1024
        ldir
        call 0C000h
        call fmpac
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
        ld a,BPAT+1
        ld (7000h),a
        ld hl,9000h
        ld de,TB
        ld bc,2048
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
; ================= una tappa: schermo spento, si copia tutto dalla cartuccia mentre la musica va avanti
carica: ld (TAP),a
        dec a
        add a,a               ; banco = BTAP + (tappa-1)*8
        add a,a
        add a,a
        add a,BTAP
        ld (SBK),a
        outr 2,1
        ld a,(BDT)            ; interrotti a meta' bivio: si rifa' la strada
        or a
        call nz,strada
        xor a
        ld (BDT),a
        ld (BFA),a
        ld (CKS),a
        ld (MGN),a
        ld (MGS),a
        outr 0,15
        outr 0,23
        outr 0Eh,0
        outr 0Bh,25
        ld de,0               ; fascia del punteggio
        ld c,0
        call vset
        ld a,(TAP)
        add a,11
        call spacca
        ld de,0E00h           ; le ultime due righe anche nell'altra pagina: li' cambia lo scorrimento
        ld c,4
        call vset
        ld hl,0CE00h
        ld bc,0098h
        otir
        otir
        ; dati
        ld a,(SBK)
        add a,7
        ld (7000h),a
        ld hl,8000h
        ld de,0C000h
        ld b,16
        call incop
        ld hl,9000h
        ld de,0D800h
        ld b,7
        call incop
        ; cielo e disegni
        ld a,(SBK)
        ld (LBK),a
        ld (7000h),a
        ld hl,8000h
        ld de,1000h+SHY*256
        ld c,0
        ld b,84
        call lungo
        ld de,1000h+SHY*256
        ld c,4
        ld b,84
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
        ld bc,8*256
        call lungo
        push hl
        ld hl,CVD1
        call copvd
        ld de,0D800h
        ld c,0
        call vuota
        ld de,0DC00h
        ld c,0
        call vuota
        outr 6,0
        outr 3,25
        ld de,0EC00h
        ld c,0
        call vuota
        ld de,7700h           ; al cambio di modo della riga 99 il video legge qui, per un attimo, i posti degli sprite: niente fantasmi
        ld c,0
        call vuot8            ; solo 128: di piu' si rovinano frecce e semaforo
        ld de,0EC00h
        ld c,4
        call vuota
        pop hl
        ld de,0F000h          ; cinque pose della Ferrari
        ld bc,8*256
        call lungo
        ld de,0F800h
        ld bc,8*256
        call lungo
        ld de,0F000h
        ld bc,8*256+4
        call lungo
        ld de,0F800h
        ld bc,8*256+4
        call lungo
        ld de,7800h
        ld bc,8*256
        call lungo
        ld de,7800h
        ld bc,8*256+4
        call lungo
        ld hl,CVD2
        call copvd
        ld hl,CVD3
        call copvd
        ld a,(TAP)
        ld (LIBT),a
        ld hl,8012h
        call zz
clb1:   call carlib
        call tic
        ld a,(LIBP)
        cp 3
        jr nz,clb1
        outr 0,16
        ld hl,PALT
        ld bc,209Ah
        otir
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
        ld hl,R2T
        ld b,N
in1:    ld (hl),3Fh
        inc hl
        djnz in1
        ld a,2
        ld (POSA),a
        ld (PSA),a
        ld (PSN),a
        call cifz
        ld hl,(RTV)
        call calcola0
        ld hl,(RTP)
        call calcola0
        ld hl,(LIB)
        ld (RTN),hl
        ld hl,RT0
        ld (LIB),hl
        ld hl,128
        ld (SKN),hl
        ld (SKP),hl
        ld (SKS),hl
        ld hl,calc            ; sempre l'R800: scrive in pagina 1
        call R8
        call pali
        call pali2
        call costrt
        ld hl,costrb
        call R8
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
        ld (7000h),a
lu2:    pop bc
        call tic
        djnz lu1
        ret
; un passo di musica ogni due ritorni verticali
tic:    in a,(99h)
        rlca
        ret nc
tic1:   ld a,(TICM)
        xor 1
        ld (TICM),a
        ret z
        push bc
        push de
        push hl
        ld a,(MBK)
        ld (7800h),a
        ld hl,(MPA)
        ld b,11
        call fmman
        call musica
        ld a,(MBK+1)
        ld (7800h),a
        ld hl,(MPB)
        ld b,3
        call fmman
        pop hl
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
        ld a,(POSA)           ; testacoda: la prima vista nel posto della posa che non si vede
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
BGIR    equ 244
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
        cp 3
        jr nc,tc_p
        call tc_b
        ld a,(GFA)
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
        jr tc_p
tc_b:   ld a,BGIR
        ld (7000h),a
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
        add a,5
        add a,e
        ld (7000h),a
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
        ld hl,0F680h
        ld a,e
        or a
        jr z,tc_4
        ld hl,7E80h
tc_4:   add hl,bc
        ex de,hl
        ld c,0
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
        ld hl,calc            ; sempre l'R800: scrive in pagina 1
        call R8
        ret

; copia B*256 byte dal banco (PRO) alla memoria video C:DE (C = R14 di base, 64K)
pagina: ld a,(PRO)
        ld (7000h),a
        inc a
        ld (7800h),a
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
        ld (7800h),a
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
pat:    call vset
        ld bc,0098h
        ld a,8
pa1:    otir
        dec a
        jr nz,pa1
        ret
vuota:  call vset             ; 512 colori + 128 posizioni
        ld bc,640
vu1:    ld a,217
        out (98h),a
        dec bc
        ld a,b
        or c
        jr nz,vu1
        ret
vuot8:  call vset
        ld bc,128
        jr vu1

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
        outr 42h,1            ; schermo acceso, sprite 16x16, interruzione di riga
        outr 16h,0
g0:     ld a,211
        call attendi
QA:     ; ---- quadro A, ritorno verticale: posti degli sprite di sotto nel blocco nascosto
        out (0E6h),a          ; il tempo si conta dalla riga 211
        ld a,(NUOVA)
        or a
        jp nz,cambio
        call sotto
        ld hl,8009h
        call zz
        call tpal
        call tvu
        ld b,4
        call bvap
        call regalto
        call magr
        ld b,1
        call tuv2
        call avanza
        ld a,(BFA)            ; mentre la strada si apre i conti si fanno piu' tardi
        dec a
        jr z,qa1
        ld hl,gfis
        call R8
        call stridio
        ld de,LI_MA1
        call malin
        ld de,LI_A1
        ld b,70
        call prlin
        call rip13
        call regcielo
        jr qa2
qa1:    call rip13
        call regcielo
        ld hl,gfis
        call R8
        call stridio
qa2:    call bvst
        call trini
        ld hl,gcalc
        call R8
        call carlt
        ld hl,800Ch
        call zz
        ld hl,801Bh
        call zz
        ld b,1
        call tuc
        call cifq             ; il cruscotto in tutti e due i quadri, e prima delle linee: se no restavano cifre a meta'
        call coltar
        ld de,LI_MA2
        call malin
        ld de,LI_A2
        ld b,40
        call prlin
        xor a
        ld (MOT),a
        call prdis
        ld de,TA95
        call rip95
        ld a,95+SHY
        call attendi
        call DISEGNA
        ; ---- quadro B: sprite di sopra, scambio di tutto, poi nuovi elenchi
        out (0E6h),a
        call ferr2
        call testad
        call bvb
        call tvu
        call scambia
        call sopra
        ld b,2
        call tuv2
        ld de,LI_B1
        call malin
        call rip13
        call regcielo
        call musica
        call suoni
        call stridio
        call crono
        ld a,(CRA)
        or a
        call nz,testac
        ld hl,gcosb
        call R8
        call cku
        ld b,5
        call tuta
        call cifq
        ld de,LI_B2
        call malin
        ld a,1
        ld (MOT),a
        ld a,(SCB)            ; i colori li manda il raster
        xor 1
        add a,a
        add a,a
        ld c,a
        ld de,0EC00h+128
        call vset
        call prdis
        ld de,TB95
        call rip95
        ld a,95+SHY
        call attendi
        call DISEGNA
        jp QA

cambio: dec a                 ; 1 = la corsa e' finita
        jp z,FINECO
        inc a
        call carica
        call piutem
        jp GIRO
; registri per la parte alta (SCREEN 11 fermo)
regalto:
        outr 0,26
        outr 0,27
        outr 1Eh,0
        outr 1Bh,25
        outr 3Fh,2
        outr 4,18
        outr 1,11
        ld a,(SCA)
        or a
        ld a,0B7h
        jr z,ra1
        ld a,0BFh
ra1:    out (99h),a
        ld a,128+5
        out (99h),a
        ld a,(DLR)            ; disegni a E000h o E800h
        and 20h
        ld a,1Ch
        jr z,ra2
        inc a
ra2:    out (99h),a
        ld a,86h
        out (99h),a
        ret
regcielo:
        ld hl,(SKS)
        ld a,l
        and 7
        ld c,a
        ld a,7
        sub c
        ld d,a                ; R27
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        ld a,h                ; HL / 8
        and 63
        ld e,a
        ld a,25               ; R17: poi i tre registri di fila dalla porta 9Bh, tutti nel ritorno di riga (se no resta un trattino sotto i numeri)
        out (99h),a
        ld a,91h
        out (99h),a
        ds RC2,0
        ld l,0Bh
        ld c,9Bh
        out (c),l
        out (c),e
        out (c),d
        ret

SHY     equ 30
; ---- strada: 111 righe, 228 cicli l'una
DISEGNA:                      ; raster A000h-: 24 A, 25 B, 26 e 27 per chi aspetta un ciclo a ogni OUT; a A000h la musica
        ld a,(LENTO)
        add a,a
        ld hl,MOT
        add a,(hl)
        add a,BSTR
        ld (7000h),a
        ld a,(MOT)            ; sempre lo stesso tempo
        add a,MBK AND 255
        ld l,a
        ld h,MBK/256
        ld a,(hl)
        ld (7800h),a
        jp 8000h
tpos:   db 30,31,62,63,15,30,15

; scambio: tutto quello che e' pronto diventa visibile
scambia:
        ld hl,(RTV)
        ld (LIB),hl
        ld hl,(RTP)
        ld (RTV),hl
        ld hl,(SKP)
        ld (SKS),hl
        ld a,(PSP)
        ld (PSA),a
        ld a,(PTN)            ; e la tavola dei disegni, se e pronta
        ld (DLR),a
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

sopra:  ld a,(SCA)
        add a,a
        add a,a
        add a,0D8h
        ld d,a
        ld e,0
        push de
        ld c,0
        call vset
        ld a,(NT)
        cp 17
        jr c,so1
        ld a,16
so1:    ld hl,TA
        call colori
        pop de
        inc d
        inc d
        ld c,0
        call vset
        ld a,(NT)
        ld hl,TA
        jp posiz
f16:    rept 16
        outi
        endm
        ret
ferr2:                        ; Ferrari nel blocco nascosto, se cambia posa: qui 6 file di colori e i posti,
        xor a
        ld (FEU),a
        ld a,(SCB)            ; le altre 6 le manda sempre il raster
        xor 1
        ld c,a
        ld b,0
        ld hl,PBL
        add hl,bc
        add a,a
        add a,a
        ld c,a                ; R14
        ld a,(hl)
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
        ld (FEU),a            ; mandata: niente disegni nuovi in questo quadro (0 = posa 0: lo dice il bit 7)
        ld hl,FEU
        set 7,(hl)
        call listaf
        push hl
        push bc
        ld de,0EC00h+32
        call vset
        ld a,6
        call colori
        pop bc
        ld de,0EE00h+8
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
fu4:    ld c,98h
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
        xor 1
        add a,a
        add a,a
        ld c,a                ; R14
        ld de,0EE00h
        call vset
        ld hl,(FUP)
        call fu4
        ld de,0EE00h+56
        ld a,(SCB)
        xor 1
        add a,a
        add a,a
        ld c,a
        call vset
        ld a,(NB)
        ld hl,BA
posiz:  ld b,a                ; A voci da HL: si entra a meta' della fila, senza conti
        ld a,22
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
ps1:    rept 22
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
cifq:   call orolo            ; un pezzo costa circa 60 tic da 3,9 us
        ld de,LI_CI
        sbc hl,de
        ld hl,W+31
        jr c,cifp
        dec (hl)              ; tardi: si salta, ma non piu' di qualche volta di fila
        ret nz
cifp:   ld (hl),5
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
        add hl,hl             ; x96
        pop de
        ld a,c
        and 3
        ld d,2
        jr z,ci5
        ld bc,24
ci4b:   add hl,bc
        inc d
        inc d
        inc d
        dec a
        jr nz,ci4b
ci5:    ld bc,CIF
        add hl,bc
        ld a,(SBK)
        add a,7
        ld (7000h),a
        ld a,3
ci7:    push af
        ld c,0
        call vset
        ld c,98h
        rept 8
        outi
        endm
        inc d
        pop af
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
FOCU:   db 0,2,5,11,18,27,38,53,71,94   ; turbo R piu' severo: a tavoletta in curva si esce
CPOS:   db 216,208,200,88,100,108,116,124,132,56,48
PSGI:   db 7,09Ch, 8,12, 9,11, 10,0
AL0:    dw 500
        db 2,0,9
        dw 900
        db 0,1,12
; ---- rumori: motore (due voci un po' stonate, l'altezza segue velocita' e marcia), botta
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
su1:    ex de,hl
        ld hl,1500
        or a
        sbc hl,de
        ld a,5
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
fm0:    ld a,(CONT)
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
gfis:   call fisica
        jp costrt
gcalc:  call calc
        call pali
        ld hl,801Eh           ; la riga 99
        jr s8
gcosb:  ld a,(CRA)
        or a
        call z,traffico
        call pali2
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
BNUC    equ 28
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
        dec b
        jp nz,ct1
        ret
LI_A1   equ 1042-480          ; tempi in 3,9 us: riga 13 e riga 95 dalla riga 211, riga 95 dalla 13; 480 per cominciare
TETM    equ 140
LI_A2   equ 2378+490-500
LI_PZ   equ 155               ; un pezzo d'elenco
LI_MA1  equ 1042-20-LI_PZ
LI_MA2  equ 2378+490-75-LI_PZ
LI_CI   equ 2000
LI_B1   equ 1042-45-LI_PZ
LI_B2   equ 2374+490-90-LI_PZ
TA95    equ 2374+490-24           ; riga 95 contata dalla 211 e dalla 13
TB95    equ 2374+490-24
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
        ld a,(CUR)
        add a,32
        ld l,a
        rrca                  ; x224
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
        ld b,h                ; riga nuova = 1,37 di prima, strada 1,22 volte piu' larga: x1,875 - ... = DE*2 - DE/8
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
        call nz,bvof
cl_1:
        ld sp,hl
        exx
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
        rept 32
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
        ld sp,(SPR)
        rept 50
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
        ld sp,(TMP)
        ret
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
        or a
        ld hl,8003h
        jp m,cs1g
        ld c,a
        ld b,0
        ld hl,OGT
        call palo
        call metti1
        jr cs1h
cs1g:   call s8
cs1h:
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
costrb: ld hl,8021h           ; fumo e auto: vedi autob in grandi.asm
        call s8
cb2:    ld ix,OL
        ld a,(OLN)
        or a
        jr z,cs6
        ld b,a
cs4:    push bc
        ld a,(ix+3)
        or a
        ld hl,8006h
        jp m,cs4g
        ld c,a
        ld b,0
        ld hl,OGB
        call palo
        call metti2
        jr cs4h
cs4g:   call s8
cs4h:
        ld bc,4
        add ix,bc
        pop bc
        djnz cs4
cs6:    ld a,(ARCF)
        or a
        call nz,arcb
        db 0FDh
        ld b,h
        ld a,MAXB
        sub b
        ld (NB),a
        ld hl,8024h
        call s8
        ld a,(BSN)
        ld (BSP),a
        ld hl,(RTN)
        ld (RTP),hl
        ld a,(FRB)
        ld (FRQ),a
        ld hl,(LIB)
        ld (RTN),hl
        ld hl,(SKN)
        ld (SKP),hl
        ld a,(POSA)
        ld (PSP),a
        call listaf           ; colori delle ultime 6 parti, per il raster
        ld de,6*6+4
        add hl,de
        ld de,FP
        ld b,6
cs7:    ld a,(hl)
        ld (de),a
        inc hl
        inc de
        ld a,(hl)
        ld (de),a
        inc de
        push de
        ld de,5
        add hl,de
        pop de
        djnz cs7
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
        in a,(0AAh)           ; tasti 1 2 3: canzone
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
        add a,a
        add a,a
        add a,a
        add a,c
        ld c,a
        ld b,0
        ld hl,BRANI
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
        include "musica.asm"
; ---- le altre auto
centro: ld a,(RTN+1)          ; C = riga -> DE = centro della strada, B = 0
        ld h,a
        ld a,c                ; riga vecchia (distanza) -> riga nuova
        add a,128
        ld l,a
        ld h,YT/256
        ld l,(hl)
        ld a,(RTN+1)
        ld h,a
        ld b,0
        ld e,(hl)
        inc l
        ld a,(hl)
        ld l,e
        ld h,b
        add hl,hl
        add hl,hl
        add hl,hl
        ex de,hl
        ld l,a
        ld h,1
        or a
        sbc hl,de
        ex de,hl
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
unauto: ld (iy+1),128         ; non si vede
        ld (iy+3),0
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
        jr nz,ua_p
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
        add hl,hl             ; diviso 4 (H < 4)
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        ld l,h
        ld h,ZIR/256
        ld a,(hl)
        cp 255
        jr nz,ua3
        jr ua_q               ; vicinissima: e' passata di fianco o ci siamo entrati dentro?
ua_p:   ld a,h                ; superata da poco: idem
        inc a
        jr nz,ua1
ua_q:   ld a,100
        jr ua3
ua_r:   ld (iy+1),128         ; di fianco: sorpassata davvero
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
        jr ua_m
ua9:    ld a,c
        cp 100
        jp nc,ua_r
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
        ld a,(RTN+1)
        ld h,a
        ld a,c                ; riga vecchia (distanza) -> riga nuova
        add a,128
        ld l,a
        ld h,YT/256
        ld l,(hl)
        ld a,(RTN+1)
        ld h,a
        ld b,0
        ld e,(hl)
        inc l
        ld a,(hl)             ; R26, R27
        ld l,e
        ld h,b
        add hl,hl
        add hl,hl
        add hl,hl
        ex de,hl
        ld l,a
        ld h,1                ; 256+R27-R26*8 = centro della strada
        or a
        sbc hl,de
        ex de,hl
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
        jr nz,le1
        db 0DDh
        ld a,l
        sub 32
        cp 192
        jr nc,le1
ve1:   ld a,(hl)
        inc hl
        db 0FDh
        add a,l
        cp 99+SHY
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
le1:   ld a,(hl)
        inc hl
        db 0FDh
        add a,l
        cp 99+SHY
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
lq1:   or a
        jr nz,lr1
        inc hl
        inc e
        ldi
        ldi
        ldi
        ldi
        db 0FDh
        dec h
        jr z,lef1
        djnz le1
lef1:   pop ix
        ret
lr1:   dec e
lt1:   inc hl
        inc hl
        inc hl
        inc hl
        inc hl
        djnz le1
        pop ix
        ret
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
        jr nz,le2
        db 0DDh
        ld a,l
        sub 32
        cp 192
        jr nc,le2
ve2:   ld a,(hl)
        inc hl
        db 0FDh
        add a,l
        sub 84+SHY
        cp 127-SHY
        jr nc,vs2
        add a,84+SHY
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
le2:   ld a,(hl)
        inc hl
        db 0FDh
        add a,l
        sub 84+SHY
        cp 127-SHY
        jr nc,lt2
        add a,84+SHY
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
lq2:   or a
        jr nz,lr2
        inc hl
        inc e
        ldi
        ldi
        ldi
        ldi
        db 0FDh
        dec h
        jr z,lef2
        djnz le2
lef2:   pop ix
        ret
lr2:   dec e
lt2:   inc hl
        inc hl
        inc hl
        inc hl
        inc hl
        djnz le2
        pop ix
        ret
        include "biv.asm"
        include "sema.asm"
        include "tras.asm"
        include "menu.asm"
        if ($ AND 255)>0
        ds 256-($ AND 255)
        endif
XTB     equ 191
XTI     equ 08C00h
YT:     db 0,131,132,132,133,134,135,135,136,137,138,138,139,140,140,141,142,143,143,144,145,146,146,147,148,149,149,150,151,151,152,153,154,154,155,156,157,157,158,159,159,160,161,162,162,163,164,165,165,166,167,167,168,169,170,170,171,172,173,173,174,175,176,176,177,178,178,179,180,181,181,182,183,184,184,185,186,186,187,188,189,189,190,191,192,192,193,194,194,195,196,197,197,198,199,200,200,201,202,203,203,204,205,205,206,207,208,208,209,210,211,211,212,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,2,2,4,6,8,8,10,12,14,14,16,18,18,20,22,24,24,26,28,30,30,32,34,36,36,38,40,40,42,44,46,46,48,50,52,52,54,56,56,58,60,62,62,64,66,68,68,70,72,72,74,76,78,78,80,82,84,84,86,88,90,90,92,94,94,96,98,100,100,102,104,106,106,108,110,110,112,114,116,116,118,120,122,122,124,126,126,128,130,132,132,134,136,138,138,140,142,144,144,146,148,148,150,152,154,154,156,158,160,160,162
FINER:
        ds 8000h-$,255
