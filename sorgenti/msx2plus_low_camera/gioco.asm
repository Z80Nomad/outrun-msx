; Out Run per MSX2+ - prova della tappa 1. Z80 a 3,58 MHz, V9958, 128 KB di memoria video
; righe 0-15 punteggio (SCREEN 11), 16-99 paesaggio (SCREEN 12, 512 punti), 100-211 strada (SCREEN 5 a registri)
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
        cp 2
        jp nc,okm
        ; serve un MSX2+
        ei
        call 6Ch
        ld hl,noo
no1:    ld a,(hl)
        or a
        jr z,$
        call 0A2h
        inc hl
        jr no1
noo:    db "SERVE UN MSX2+",0
okm:    ld a,(2Dh)            ; turbo R: si gira con lo Z80 (CHGCPU), i tempi sono contati li' sopra
        cp 3
        ld a,80h
        call nc,180h
        di
        xor a
        ld (6000h),a
        inc a
        ld (6800h),a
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
        call vuota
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
        xor a
        ld (CPF),a
        ld hl,128
        ld (SKN),hl
        ld (SKP),hl
        ld (SKS),hl
        call calc
        call pali
        call cuciz
        call pali2
        call altaut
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
        ld a,(POSA)           ; la prima vista va nel posto della posa che non si vede (0 o 4)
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
        xor a
        ld (CPF),a
        call calc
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
GIRO:   ld a,4
        ld (RFK),a
        ld (RFE),a
        outr 1,15
        outr 42h,1            ; schermo acceso, sprite 16x16, interruzione di riga
        outr 16h,0
g0:     ld a,211
        call attendi
QA:     ; ---- quadro A, ritorno verticale: posti degli sprite di sotto nel blocco nascosto
        outr 0,19             ; calan guarda se la riga 0 e' passata
        ld a,(NUOVA)
        or a
        jp nz,cambio
        call sotto
        call tpal
        call tvu
        ld b,3
        call bvap
        call regalto
        call magr
        ld b,1
        call tuv2
        call avanza
        call fisica
        call calan
        ld a,12
        call attendi
        call regcielo
        call costrt
qa3:    call stridio
qa2:    call bvst
        call trini
        call cuci             ; con gli oggetti degli elenchi gia' pronti (quelli che si vedranno), prima di farne di nuovi
        call calcq
        call pali
        ld b,2
        call tuc
        xor a
        ld (MOT),a
        ld a,95+SHY
        call attendi
        call DISEGNA
        ; ---- quadro B: sprite di sopra, scambio di tutto, poi nuovi elenchi
        call ferr2
        outr 0,19
        in a,(99h)
        call testad
        call bvb
        call tvu
        call scambia
        call sopra
        ld b,2
        call tuv2
        call musica
        ld a,(BFA)
        ld hl,CRA
        or (hl)
        call z,suoni
        ld a,(CRA)
        or a
        call z,stridio
        ld a,(NB)             ; schermo pieno: il cruscotto adesso, se la riga 0 non e' passata
        cp 13
        jr c,cif1
        in a,(99h)
        rrca
        jr c,cif2
        call cifre
cif1:   call rifai
cif2:   ld a,12
        call attendi
        call regcielo
        outr 95+SHY-12,19         ; fin qui c'e' tempo per un pezzo
        in a,(99h)
        ld a,(BFA)
        ld hl,CRA
        or (hl)
        call nz,suoni
        ld a,(CRA)
        or a
        call nz,stridio
        call crono
        ld a,(NB)             ; con lo schermo pieno il cruscotto aspetta un giro
        cp 13                 ; (se c'era tempo l'ha gia' fatto prima della riga 0)
        call c,cifre
        ld a,(CRA)
        or a
        push af
        call z,traffico
        pop af
        call nz,testac
        call pali2
        call costrb
        call altaut
        call cku
        ld b,5
        call tuta
        ld a,1
        ld (MOT),a
        ld a,(SCB)            ; i colori li manda il raster
        xor 1
        add a,a
        add a,a
        ld c,a
        ld de,0EC00h+128
        call vset
        call rifai
        ld a,95+SHY
        call attendi
        call DISEGNA
        ld a,(NB)             ; nel raster ora c'e' posto per 18 file di colori: le altre 8 subito dopo, di seguito, se servono
        cp 13
        jp c,QA
        ld c,98h
        ld hl,(BA+76)
        call f16
        ld hl,(BA+82)
        call f16
        ld hl,(BA+88)
        call f16
        ld hl,(BA+94)
        call f16
        ld hl,(BA+100)
        call f16
        ld hl,(BA+106)
        call f16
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
        outr 1Ch,6            ; disegni a E000h
        ret
regcielo:
        ld hl,(SKS)
        ld a,l
        and 7
        ld c,a
        ld a,7
        sub c
        ld d,a                ; R27
        srl h
        rr l
        srl h
        rr l
        srl h
        rr l
        ld a,l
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
tpos:   db 30,31,62,63,15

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

sopra:          ld a,(SCA)
        add a,a
        add a,a
        add a,0D8h
        ld d,a
        ld e,0
        push de
        ld c,0
        call vset
        ld a,(NT)
        ld hl,TA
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
cis:    ld a,e                ; scorre in fretta quelle uguali (CIFG = CIFV + 12)
        or a
        ld (GIRC),a
        ret z
        dec e
        ld a,l
        sub 13
        ld l,a
        ld b,(hl)
        add a,12
        ld l,a
        ld a,(hl)
        cp b
        jr z,cis
        ld a,e
        add a,a
        add a,a
        add a,3
        ld (GIRC),a
        ld c,a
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
FOCU:   db 0,2,5,11,18,27,38,53,71,94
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
BCAL    equ 29                ; curva.asm: righe una per una (e nel banco 28 la parte vicina a coppie)
BCA2    equ 28
CBK     equ 0E3D2h            ; banco della curva in uso
CPF     equ 0E3D3h            ; 1 = le prime 16 righe sono gia' fatte
CPB     equ 0E3D4h            ; indirizzo della curva
CLT     equ 0E3D6h            ; passo laterale
CPH     equ 0E3D8h            ; centro dopo le prime 16 righe
XRI     equ 0E3DBh            ; riga entro cui comincia la parte vicina
CMO     equ 0E3DAh            ; 1 = se e' tardi la parte vicina va a coppie di righe
RFK     equ 0E0E0h            ; righe a coppie da rifare una per una: pezzo da 20 (0 = riga 32 ... 3 = riga 92)
RFE     equ 0E0E1h            ; ultimo pezzo + 1
RFH     equ 0E0E2h            ; centro
RFD     equ 0E0E4h            ; passo laterale
RFS     equ 0E0E6h            ; curva
RFB     equ 0E0E8h            ; suo banco
CTAB    equ 0A000h            ; tre CALL per tabella: righe 0-15, 16-31, 32-111
; prepara banco, indirizzo e passo laterale
calp:   ld a,(CUR)            ; curve -32..0 nel banco BCUR, 0..32 in quello dopo: 224 byte l'una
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
        ld (CPB),hl
        ld de,64
        add hl,de
        ld (SPR),hl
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
        ld (CLT),de
        ret
; se avanza tempo prima della riga 12, qui si fanno le prime 16 righe
calan:  in a,(99h)            ; riga 0 gia' passata?
        rrca
        ret c
        call calp
        ld a,2
        ld (CPF),a            ; 2 = solo preparata
        ld a,(BFA)
        cp 2
        ret nc
        ld a,BCAL
        ld (7800h),a
        ld hl,(CPB)
        ld (TMP),sp
        ld sp,hl
        ld hl,3C00h           ; vedi curva.asm
        ld a,1
        ld (CPF),a
        ld a,(RTN+1)
        cp RT1/256
        ld ix,cr1
        jp z,CTAB+3
        jp nc,CTAB+6
        jp CTAB+0
cr1:   ld sp,(TMP)
        ld (CPH),hl           ; e se c'e' ancora tempo si rifanno le coppie
; righe a coppie rifatte una per una, 20 per volta, finche' non passa la riga in R19 (la tabella e' quella pronta, non ancora mostrata)
rifai:  ld a,(RFE)
        ld b,a
        ld a,(RFK)
        cp b
        ret nc
        ld c,a
        in a,(99h)
        rrca
        ret c
        ld a,BCA2
        ld (7800h),a
        ld a,(RFB)
        ld (7000h),a
        ld a,c                ; (pezzo*3 + tabella)*3
        add a,a
        add a,c
        ld b,a
        ld a,(RTP+1)
        sub RT0/256
        add a,b
        ld b,a
        add a,a
        add a,b
        add a,27+9
        ld iyl,a
        ld iyh,CTAB/256
        ld (TMP),sp
        ld hl,(RFH)
        ld de,(RFD)
        ld sp,(RFS)
        ld ix,rif2
        jp (iy)
rif2:   ld (RFS),sp
        ld sp,(TMP)
        ld (RFH),hl
        ld hl,RFK
        inc (hl)
        jr rifai
; la geometria nuova: calcq = nel quadro A (guarda l'orologio), calc = con calma
calcq:  ld a,(OLN)            ; quanto ci mettera' pali
        ld h,a
        ld a,(BFA)            ; al bivio niente oggetti
        dec a
        ld l,50
        jr z,cq_1
        dec a
        jr z,cq_1
        ld a,h
        cp 3
        ld l,42
        jr c,cq_1
        cp 5
        ld l,35
        jr c,cq_1
        ld l,33
cq_1:   ld a,l
        ld (XRI),a
        out (99h),a
        ld a,128+19
        out (99h),a
        in a,(99h)
        ld a,1
        jr cq_2
calc:   xor a
cq_2:   ld (CMO),a
        ld a,4
        ld (RFK),a
        ld (RFE),a
        ld a,BCAL
        ld (7800h),a
        ld a,(CPF)
        dec a
        jp z,cl_2
        dec a
        jr z,cl_0b
        call calp
cl_0b:  ld a,(CBK)
        ld (7000h),a
        ld hl,(CPB)
        ld a,(BFA)
        cp 2
        jr nz,cl_1
        ld a,(BSN)
        or a
        call nz,bvof
cl_1:   ld a,(CMO)            ; tanti oggetti e nessun anticipo: a coppie gia' dalla riga 20
        or a
        jr z,cl_1b
        ld a,(BFA)
        cp 2
        jr z,cl_1b
        ld a,(OLN)
        cp 3
        jr nc,veloce
cl_1b:  ld de,(CLT)
        ld (TMP),sp
        ld sp,hl
        ld hl,3C00h           ; vedi curva.asm
        ld a,1
        ld (CPF),a
        ld a,(RTN+1)
        cp RT1/256
        ld ix,cr2
        jp z,CTAB+3
        jp nc,CTAB+6
        jp CTAB+0
cr2:   ld sp,(TMP)
        ld (CPH),hl
        jp cl_2
; quadro pieno: 20 righe una per una e il resto a coppie, tutto di fila
veloce: ld a,(XRI)
        add a,20
        out (99h),a
        ld a,128+19
        out (99h),a
        in a,(99h)
        ld de,(CLT)
        ld (TMP),sp
        ld sp,hl
        ld hl,3C00h           ; vedi curva.asm
        ld a,(RTN+1)
        cp RT1/256
        ld ix,vel1
        jp z,CTAB+3
        jp nc,CTAB+6
        jp CTAB
vel1:   ld a,(RTN+1)
        cp RT1/256
        ld ix,vel2
        jp z,CTAB+12
        jp nc,CTAB+15
        jp CTAB+9
vel2:   ld sp,(SPR)
        ld a,BCA2
        ld (7800h),a
        xor a                 ; coppie dalla riga 32: poi si rifanno
        ld (RFK),a
        ld (RFH),hl
        ld (RFS),sp
        ld hl,(CLT)
        ld (RFD),hl
        ld hl,(RFH)
        ld a,(CBK)
        ld (RFB),a
        ld a,2
        ld (RFE),a
        ld a,(RTN+1)
        cp RT1/256
        ld ix,vel3
        jp z,CTAB+21
        jp nc,CTAB+24
        jp CTAB+18
vel3:   in a,(99h)            ; per le righe da 72 in giu' c'e' tempo?
        rrca
        jr nc,vel6
        ld a,4
        ld (RFE),a
        ld a,(RFK)
        cp 4
        jr c,vel4
        ld a,2                ; solo le righe da 72 in giu'
        ld (RFK),a
        ld (RFH),hl
        ld (RFS),sp
        ld hl,(CLT)
        ld (RFD),hl
        ld hl,(RFH)
        ld a,(CBK)
        ld (RFB),a
        jr vel4
vel6:   ld a,BCAL
        ld (7800h),a
vel4:
        ld a,(RTN+1)
        cp RT1/256
        ld ix,vel5
        jp z,CTAB+30
        jp nc,CTAB+33
        jp CTAB+27
vel5:   ld sp,(TMP)
        xor a
        ld (CPF),a
        ret
cl_2:   xor a
        ld (CPF),a
        ld a,(CBK)
        ld (7000h),a
        ld hl,(CPB)
        ld a,(BFA)
        cp 2
        jr nz,cl_3
        ld a,(BSN)
        or a
        jr z,cl_3
        ld hl,BUFB
cl_3:   ld de,32
        add hl,de
        ld (TMP),sp
        ld sp,hl
        ld hl,(CPH)
        ld de,(CLT)
        ld a,(RTN+1)
        cp RT1/256
        ld ix,cr3
        jp z,CTAB+12
        jp nc,CTAB+15
        jp CTAB+9
cr3:   ld sp,(TMP)
        ld (TMP),sp
        ld sp,(SPR)
        ld a,(CMO)
        or a
        jr z,cl_4
        in a,(99h)
        rrca
        jr nc,cl_4
        ld a,(XRI)            ; seconda occasione per le righe da 72 in giu'
        add a,19
        out (99h),a
        ld a,128+19
        out (99h),a
        in a,(99h)
        ld a,BCA2
        ld (7800h),a
        xor a                 ; coppie dalla riga 32: poi si rifanno
        ld (RFK),a
        ld (RFH),hl
        ld (RFS),sp
        ld hl,(CLT)
        ld (RFD),hl
        ld hl,(RFH)
        ld a,(CBK)
        ld (RFB),a
        ld a,2
        ld (RFE),a
        ld a,(RTN+1)
        cp RT1/256
        ld ix,vel3
        jp z,CTAB+21
        jp nc,CTAB+24
        jp CTAB+18
cl_4:
        ld a,(RTN+1)
        cp RT1/256
        ld ix,cl_5
        jp z,CTAB+21
        jp nc,CTAB+24
        jp CTAB+18
cl_5:
        ld a,(RTN+1)
        cp RT1/256
        ld ix,vel5
        jp z,CTAB+30
        jp nc,CTAB+33
        jp CTAB+27
; ---- elenchi degli sprite per la geometria in lavorazione
; voce: riga, colonna, disegno, 0, colori (2)
costrt: ld a,(ARCF)           ; il cartellone ha gia' fatto l'elenco di sopra
        or a
        ret nz
        ld (MGN),a
        ld a,(TAN)            ; sopra l'orizzonte: prima ci sono gia' le auto (altaut)
        db 0FDh
        ld h,a
        ld de,(TAE)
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
cs0:
        ld ix,OL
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
; le auto lontane spuntano sopra l'orizzonte: disegno 59, uguale nelle due tabelle. Nel quadro B, appena TA e' libera
altaut: ld de,TA
        ld a,MAXT
        ld (TAN),a
        ld (TAE),de
        ld a,(ARCF)           ; col cartellone il posto e' suo (START senza la ST)
        or a
        ret nz
        ld hl,OC
        call aa1
        ld hl,OC+6
        call aa1
        ld (TAE),de
        ret
aa1:    ld b,(hl)
        inc l
        ld a,(hl)             ; solo se tutta dentro lo schermo
        or a
        ret nz
        inc l
        ld c,(hl)
        inc l
        ld a,(hl)             ; riga del piede
        cp 3
        ret nc
        ld a,c
        sub 17
        ld c,a
        ld a,b
        sub 2
        ret c
        ld b,a
        ld a,c
        ld (de),a
        inc e
        ld a,b
        ld (de),a
        inc e
        ld a,59*4
        ld (de),a
        inc e
        inc e
        inc l
        ld a,(hl)
        inc l
        ld h,(hl)
        ld l,a
        ld bc,5
        add hl,bc
        ldi
        ldi
        ld hl,TAN
        dec (hl)
        ret
costrb: ld iy,MAXB*256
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
cb2:                          ; il fumo dopo le auto: accanto alla Ferrari il posto serve a loro
        ld hl,FUNO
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
        ld a,(CONT)           ; due sbuffi alle ruote
        and 6
        add a,a
        ld c,a
        add a,a
        add a,c               ; x6 -> 0,12.. (due voci da 6)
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
        cp 86
        ret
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
        ld a,MAXB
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
        include "cuci_99.asm"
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
        ld a,(hl)             ; R26, R27: i bit in piu' non contano
        and 63
        ld e,a
        inc l
        ld a,(hl)
        and 7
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
        ld a,c                ; dietro il cartellone l'auto all'orizzonte non c'e' (vedi altaut)
        cp 3
        jr nc,uax
        ld a,(ARCF)
        or a
        jr z,uax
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
        ld a,(hl)             ; R26, R27: i bit in piu' non contano
        and 63
        ld e,a
        inc l
        ld a,(hl)
        and 7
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
TAE     equ 0EB98h            ; elenco di sopra: dove si continua dopo le auto, e posti rimasti
TAN     equ 0EB9Ah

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
        cp 84+SHY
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
le2:   ld a,(hl)
        inc hl
        db 0FDh
        add a,l
        cp 84+SHY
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
XT:
        db 14,128,14,129,14,130,14,131,14,132,14,133,14,134,14,135,14,136,14,137,14,138,14,139,14,140,14,141,14,142,14,143,14,144,14,145,14,146,14,147,14,148,14,149
        db 14,150,14,151,14,152,14,153,14,154,14,155,14,156,14,157,14,158,14,159,18,128,18,129,18,130,18,131,18,132,18,133,18,134,18,135,18,136,18,137,18,138,18,139
        db 18,140,18,141,18,142,18,143,18,144,18,145,18,146,18,147,18,148,18,149,18,150,18,151,18,152,18,153,18,154,18,155,18,156,18,157,18,158,18,159,23,128,23,129
        db 23,130,23,131,23,132,23,133,23,134,23,135,23,136,23,137,23,138,23,139,23,140,23,141,23,142,23,143,23,144,23,145,23,146,23,147,23,148,23,149,23,150,23,151
        db 23,152,23,153,23,154,23,155,23,156,23,157,23,158,23,159,30,128,30,129,30,130,30,131,30,132,30,133,30,134,30,135,30,136,30,137,30,138,30,139,30,140,30,141
        db 30,142,30,143,30,144,30,145,30,146,30,147,30,148,30,149,30,150,30,151,30,152,30,153,30,154,30,155,30,156,30,157,30,158,30,159,31,128,31,129,31,130,31,131
        db 31,132,31,133,31,134,31,135,31,136,31,137,31,138,31,139,31,140,31,141,31,142,31,143,31,144,31,145,31,146,31,147,31,148,31,149,31,150,31,151,31,152,31,153
        db 31,154,31,155,31,156,31,157,31,158,31,159,94,128,94,129,94,130,94,131,94,132,94,133,94,134,94,135,94,136,94,137,94,138,94,139,94,140,94,141,94,142,94,143
        db 94,144,94,145,94,146,94,147,94,148,94,149,94,150,94,151,94,152,94,153,94,154,94,155,94,156,94,157,94,158,94,159,95,128,95,129,95,130,95,131,95,132,95,133
        db 95,134,95,135,95,136,95,137,95,138,95,139,95,140,95,141,95,142,95,143,95,144,95,145,95,146,95,147,95,148,95,149,95,150,95,151,95,152,95,153,95,154,95,155
        db 95,156,95,157,95,158,95,159,243,128,243,129,243,130,243,131,243,132,243,133,243,134,243,135,243,136,243,137,243,138,243,139,243,140,243,141,243,142,243,143,243,144,243,145
        db 243,146,243,147,243,148,243,149,243,150,243,151,243,152,243,153,243,154,243,155,243,156,243,157,243,158,243,159,13,146,13,147,13,148,13,149,13,150,13,151,13,152,13,153
        db 13,154,13,155,13,156,13,157,13,158,13,159,17,146,17,147,17,148,17,149,17,150,17,151,17,152,17,153,17,154,17,155,17,156,17,157,17,158,17,159,93,131,93,132
        db 93,133,93,134,93,135,93,136,93,137,93,138,93,139,93,140,93,141,93,142,93,143,93,144,93,145,93,146,93,147,93,148,93,149,93,150,93,151,93,152,93,153,93,154
        db 93,155,93,156,93,157,93,158,93,159,242,132,242,133,242,134,242,135,242,136,242,137,242,138,242,139,242,140,242,141,242,142,242,143,242,144,242,145,242,146,242,147,242,148
        if ($ AND 255)>0
        ds 256-($ AND 255)
        endif
YT:     db 0,131,132,132,133,134,135,135,136,137,138,138,139,140,140,141,142,143,143,144,145,146,146,147,148,149,149,150,151,151,152,153,154,154,155,156,157,157,158,159,159,160,161,162,162,163,164,165,165,166,167,167,168,169,170,170,171,172,173,173,174,175,176,176,177,178,178,179,180,181,181,182,183,184,184,185,186,186,187,188,189,189,190,191,192,192,193,194,194,195,196,197,197,198,199,200,200,201,202,203,203,204,205,205,206,207,208,208,209,210,211,211,212,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,2,2,4,6,8,8,10,12,14,14,16,18,18,20,22,24,24,26,28,30,30,32,34,36,36,38,40,40,42,44,46,46,48,50,52,52,54,56,56,58,60,62,62,64,66,68,68,70,72,72,74,76,78,78,80,82,84,84,86,88,90,90,92,94,94,96,98,100,100,102,104,106,106,108,110,110,112,114,116,116,118,120,122,122,124,126,126,128,130,132,132,134,136,138,138,140,142,144,144,146,148,148,150,152,154,154,156,158,160,160,162
FINER:
        ds 8000h-$,255
