; ---- cartelloni START e CHECK (arco2/cartello.py). ARCF: 0 niente, 1 partenza, 2 traguardo della tappa
CKS     equ 0E3DCh            ; CHECK: 0 niente, 1 si caricano i disegni, 2 pronti, 3 si rimettono quelli della tappa
CKL     equ 0E3DDh            ; pezzi di sotto fatti (6)
CKU     equ 0E3DEh            ; pezzi di sopra e colori fatti
CKW     equ 0E3DFh            ; giri di attesa
MGN     equ 0E3E0h            ; sprite ingranditi: elenco nuovo, tavola pronta, tavola mostrata (1 = 32x32)
MGT     equ 0E3E1h
MGS     equ 0E3E2h
CKO     equ 0E3F0h            ; 8 = seconda tavola di sopra
ACN     equ 0E3E3h            ; voci scritte
AHD     equ 0E3E4h            ; testa del quadro: sopra, semaforo, sotto, ingranditi, riga
ASP     equ 0E3EEh            ; spostamento della strada
CMDC    equ 0F0A0h+24         ; comandi della riga persa (cuci_b.asm)
CKZ     equ 44                ; il cartello sta 44 passi dopo la fine della tappa
; quadro B: elenchi. DE = prossimo posto di sotto, IYH = posti liberi
arcb:   push de
        call arcidx
        pop de
        jr c,ac0
        ld (7000h),a
        jp ak4
ac0:    xor a
        ld (AHD+5),a
        ld (NT),a
        ld (MGN),a
        ret
; quadro da mostrare: HL = indirizzo (8000h-9FFFh), A = banco; riporto = niente
arcidx: ld a,(ARCF)
        dec a
        jr nz,ak1
        ld a,(POSO+1)
        or a
        jr nz,ac1
        ld a,(POSO)
        srl a
        cp 32
        jr c,ak2
        cp 40                 ; passato: per qualche quadro niente, poi si chiude
        jr nc,ac1
        scf
        ret
ac1:    xor a
        ld (ARCF),a
        scf
        ret
ak1:    ld hl,(LUNV)
        ld de,CKZ
        add hl,de
        ld de,(POSO)
        or a
        sbc hl,de             ; distanza
        ret c
        ld a,h
        or a
        jr nz,ak3
        ld a,111
        sub l
        jr c,ak3
        srl a
        cp 32
        ccf
        ret c
ak2:    add a,80h             ; vicino
        ld h,a
        ld l,0
        ld a,BARC+1
        or a
        ret
ak3:    ld bc,-110            ; lontano
        add hl,bc
        srl h
        rr l
        ld a,h
        or a
        scf
        ret nz
        ld a,BARC
        ld (7000h),a
        ld h,85h
        ld a,(hl)
        rrca
        ld l,a
        and 0Fh
        add a,90h
        ld h,a
        ld a,l
        and 80h
        ld l,a
        ld a,BARC
        or a
        ret
; i pali nella riga persa al cambio di modo (da cuci, quadro A)
arcc:   ld a,(AHD+5)          ; quelli degli elenchi che stanno per comparire
        or a
        ret z
        ld (ACN),a
        ld hl,AHD+6
        ld ix,CMDC
        call arc1
        ld ix,CMDC+12
arc1:   ld e,(hl)
        inc l
        ld d,(hl)
        inc l
        push hl
        ld hl,(ASP)
        add hl,de
        ld a,h
        or a
        jr nz,arc9
        ld de,(SKP)           ; il cielo scorre
        add hl,de
        ld de,-7
        add hl,de
        res 0,l
        ld (ix+0),l
        ld a,h
        and 1
        ld (ix+3),a
        ld a,(ACN)
        ld c,a
        rrca
        rrca
        rrca
        rrca
        and 15
        ld b,a
        add a,l               ; non oltre il bordo della pagina
        jr nc,arc2
        xor a
        sub l
        ld b,a
arc2:   ld (ix+4),b
        ld a,c
        and 15
        ld b,a
        ld a,c
        add a,a
        add a,a
        add a,a
        add a,a
        or b
        ld (ix+8),a
arc9:   pop hl
        ret
ak4:    push de
        ld de,AHD
        ld bc,10
        ldir
        push hl
        ld a,(AHD+4)
        ld c,a
        call centro
        ld hl,-128
        add hl,de
        ld (ASP),hl
        push hl
        pop ix                ; di quanto e' spostata la strada
        ld a,(AHD+3)
        ld (MGN),a
        pop hl
        xor a
        ld (ACN),a
        ld de,TA
        ld a,(AHD)
        call ac5
        ld a,(ARCF)
        dec a
        jr nz,ak5
        push de
        ld a,(AHD+1)
        call ac5
        ld a,(ACN)
        ld (NT),a
        pop de
        ld a,(AHD+1)
        or a
        call nz,ac7
        jr ak6
ak5:    ld a,(ACN)
        ld (NT),a
        ld a,(AHD+1)          ; il semaforo si salta
        add a,a
        ld c,a
        add a,a
        add a,c
        ld c,a
        ld b,0
        add hl,bc
ak6:    pop de
        xor a
        ld (ACN),a
        db 0FDh
        ld a,h                ; sotto: quanti ce ne stanno
        ld b,a
        ld a,(AHD+2)
        cp b
        jr c,ak7
        ld a,b
ak7:    call ac5
        ld a,(ACN)
        ld c,a
        db 0FDh
        ld a,h
        sub c
        db 0FDh
        ld h,a
        ret
; A voci da HL a DE, spostate di IX; quelle fuori dallo schermo si saltano, a sinistra si usa lo scatto di 32 punti
ac5:    or a
        ret z
        ld b,a
ac5a:   ld a,(hl)
        ld (de),a
        inc l
        inc e
        ld a,(hl)
        inc l
        db 0DDh
        add a,l
        ld (de),a
        ld a,(hl)
        inc l
        db 0DDh
        adc a,h
        jr nz,ac5s
        inc e
        ldi
        inc bc
        xor a
        ld (de),a
        inc e
        ldi
        inc bc
        ldi
        inc bc
ac5n:   ld a,(ACN)
        inc a
        ld (ACN),a
        djnz ac5a
        ret
ac5s:   inc a
        jr nz,ac5x
        ld a,(de)
        add a,32
        jr nc,ac5x
        ld (de),a
        inc e
        ldi
        inc bc
        xor a
        ld (de),a
        inc e
        ld a,(hl)
        inc l
        add a,160
        ld (de),a
        inc e
        ld a,(hl)
        inc l
        adc a,0
        ld (de),a
        inc e
        jr ac5n
ac5x:   dec e
        inc l
        inc l
        inc l
        djnz ac5a
        ret
; DE = le tre luci: colori di adesso
ac7:    push hl
        ld a,(SEM)
        ld hl,SEML
        dec a
        cp 4
        jr c,ac8
        ld l,(SEML+6) AND 255
        cp 29
        jr c,ac8
        ld l,(SEML+12) AND 255
        cp VERDE-1
        jr c,ac8
        ld l,(SEML+18) AND 255
ac8:    ld b,3
ac9:    inc e
        inc e
        inc e
        inc e
        ldi
        ldi
        inc bc
        inc bc
        djnz ac9
        pop hl
        ret
        if ($ AND 255)>232
        ds 256-($ AND 255)
        endif
SEML:   dw GRAM+96,GRAM+96,GRAM+96
        dw GRAM+112,GRAM+96,GRAM+96
        dw GRAM+112,GRAM+128,GRAM+96
        dw GRAM+96,GRAM+96,GRAM+144
; registro 1: sprite normali o ingranditi per la parte alta (il raster li rimette normali)
magr:   ld a,(MGS)
        add a,42h
        out (99h),a
        ld a,81h
        out (99h),a
        ret
; pezzo A (0-5) dei pali di sotto: dal banco del cartello
ckgiu:  call ckind
        ld hl,8240h
ckg1:   ld c,a
        call vset
        ld bc,4098h
        otir
        ret
ckind:  ld e,a                ; -> DE indirizzo video, A = R14, HL = la voce dopo
        add a,a
        add a,a
        ld l,a
        ld h,0
        ld de,CKT
        add hl,de
        ld d,(hl)
        inc hl
        ld e,40h
        ld a,(hl)
        inc hl
        ret
; nel ritorno verticale (da tvu)
ckv:    ld a,(CKS)
        rrca
        ret nc                ; solo 1 e 3
        ld a,(CRA)
        or a
        ret nz
        ld hl,CKW
        ld a,(hl)
        or a
        jr z,ckv1
        dec (hl)
        ret
ckv1:   ld a,(CKL)
        cp NCKL
        ret nc
        ld b,a
        inc a
        ld (CKL),a
        ld a,(CKS)
        dec a
        ld a,b
        jr nz,ckv2
        ld a,BARC
        ld (7000h),a
        ld a,b
        jr ckgiu
ckv2:   call ckind            ; quelli della tappa
        push af
        ld a,(TSB)
        add a,(hl)
        ld (7000h),a
        inc hl
        ld h,(hl)
        ld l,40h
        pop af
        jr ckg1
; col cielo in vista (da tuta, una volta per giro)
cku:    ld a,(CKS)
        or a
        ret z
        ld b,a
        ld a,(CRA)
        or a
        jr z,cku1
        ld a,b                ; testacoda: colori rovinati, si ricomincia
        cp 3
        ret z
        xor a
        ld (ARCF),a
        ld (CKL),a
        ld (CKU),a
        inc a
        ld (CKS),a
        ret
cku1:   ld a,(CKW)
        or a
        ret nz
        ld a,b
        cp 2
        jp z,ckatt
        ld a,(CKU)
        ld c,a
        inc a
        ld (CKU),a
        ld a,b
        dec a
        jr nz,cku5
        ; si carica
        ld a,BARC
        ld (7000h),a
        ld a,c
        cp NSU
        jr c,cku0
        jr nz,cku3
        ld hl,8300h
        ld de,GRAM
        ld bc,160
        ldir
        ret
cku3:   cp NSU+1
        jr nz,cku4
        ld hl,83A0h
        ld de,GRAM+160
        ld bc,160
        ldir
        ret
cku4:   ld a,NSU+2
        ld (CKU),a
        ld a,(CKL)
        cp NCKL
        ret c
        ld a,2
        ld (CKS),a
        ret
cku0:   ld hl,8120h
        ld b,0
        cp 3
        jr c,cku0b
        sub 3                 ; seconda tavola di sopra (turbo R)
        ld c,a
        ld b,8
cku0b:  ld a,b
        ld (CKO),a
        jr ckup
cku5:   ld a,c                ; si rimettono i disegni della tappa
        cp NSR
        jr nc,cku6
        ld a,(TSB)
        add a,CKBS
        ld (7000h),a
        xor a
        ld (CKO),a
        ld hl,CKSS
        jr ckupr
cku6:   ld a,5
        ld (CKU),a
        ld a,(CKL)
        cp NCKL
        ret c
        xor a
        ld (CKS),a
        ret
; tre pezzi: 38-41 (128), 42-44 (96), 62-63 (64)
ckupr:  ld a,c
        cp 2
        jr nz,ckup
        ld hl,CKSS+300h-0E0h
ckup:   ld a,c
        ld de,CSOPA
        ld b,128
        or a
        jr z,ckup1
        ld bc,128
        add hl,bc
        ld de,CSOPA+128
        ld b,96
        dec a
        jr z,ckup1
        ld bc,96
        add hl,bc
        ld de,CSOPA+300h
        ld b,64
ckup1:  push bc
        ld a,(CKO)
        add a,d
        ld d,a
        ld c,CSOPC
        call vset
        pop bc
        ld c,98h
        otir
        ret
; pronto: si accende quando il traguardo e' in vista
ckatt:  ld a,(ARCF)
        or a
        ret nz
        ld a,(BIV)
        cp 2
        ret nz
        ld hl,(LUNV)
        ld de,CKZ-618
        add hl,de
        ld de,(POS)
        or a
        sbc hl,de
        ret nc
        ld a,2
        ld (ARCF),a
        ret
; disegni pronti della tappa nuova: tocca a quelli del cartello (da tuno)
ckini:  xor a
        ld (CKL),a
        ld (CKU),a
        ld (CKW),a
        inc a
        ld (CKS),a
        ret
; tappa nuova (da passa)
ckfin:  xor a
        ld (CKL),a
        ld (CKU),a
        ld (ARCF),a
        ld a,6
        ld (CKW),a
        ld a,3
        ld (CKS),a
        ret
; MSX2+: tavola di sopra a E000h; pezzi di sotto: indirizzo alto, R14, banco e indirizzo alto nei dati della tappa
CSOPA   equ 0E4C0h
CSOPC   equ 0
CKBS    equ 5
CKSS    equ 8CC0h
CKT:    db 0F3h,0,5,93h, 0FBh,0,5,9Bh, 0F3h,4,6,83h, 0FBh,4,6,8Bh, 7Bh,0,6,93h, 7Bh,4,6,9Bh
