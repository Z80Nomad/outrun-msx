; ---- cambio di tappa in corsa: cielo, colori, disegni e tabelle della prossima, a pezzi, mentre si guida
TR      equ 0EB40h
TRA     equ TR                ; 0 niente, 1 si copia, 2 tutto pronto
TNX     equ TR+1
TSB     equ TR+2
TUT     equ TR+3              ; mezzi pezzi (128 byte) fatti col cielo in vista (2)
TUV     equ TR+11             ; pezzi fatti nel ritorno verticale
LUNV    equ TR+5              ; lunghezza e bivio della tappa in corso (le tabelle intanto cambiano)
ZFOH    equ TR+7
TPF     equ TR+8
TPN     equ TR+9
TPW     equ TR+10
PCUR    equ TR+12
NTV     equ 23
TFA     equ TR+45             ; 0 tabelle, 1 il cielo sfuma nella nebbia, 2 si copia, 3 colori nuovi
TRB     equ 0EBA0h            ; colori verso cui si va (32)
; prossima tappa: tappa + profondita' (+1 a destra)
prossi: ld a,(TAP)
        ld b,a
        ld c,1
        cp 2
        jr c,pr_1
        inc c
        cp 4
        jr c,pr_1
        inc c
        cp 7
        jr c,pr_1
        inc c
pr_1:   ld a,(RAMO)
        add a,b
        add a,c
        ret
setl:   ld hl,(LUN)
        ld (LUNV),hl
        ld a,(ZFO+1)
        ld (ZFOH),a
        xor a
        ld (TRA),a
        ld (TPW),a
        ret
trini:  ld a,(TRA)
        or a
        ret nz
        ld a,(BIV)
        cp 2
        ret nz
        ld a,(BFA)
        ld hl,CRA
        or (hl)
        ret nz
        ld a,(TAP)
        cp 11
        ret nc
        call prossi
        ld (TNX),a
        dec a
        ld c,a
        add a,a
        add a,a
        add a,c
        add a,BTAP
        cp BTAP+30
        jr nz,sbk2
        ld a,17
sbk2:   ld (TSB),a
        xor a
        ld (TFA),a
        ld hl,0
        ld (TUT),hl
        ld a,l
        ld (TUV),a
        ld a,1
        ld (TRA),a
        ret
; colori: un gradino verso quelli nuovi
tcol:   ld hl,PCUR
        ld de,TRB
        ld b,32
        call tc1
        ld a,(TFA)            ; la strada cambia solo coi colori nuovi
        cp 3
        ret nz
        ld hl,TGB
        ld de,PALG
        ld b,14
tc1:    ld a,(de)
        xor (hl)
        jr z,tc9
        ld c,a
        and 0Fh
        jr z,tc5
        ld a,(de)
        and 0Fh
        push bc
        ld c,a
        ld a,(hl)
        and 0Fh
        cp c
        pop bc
        jr c,tc4
        dec (hl)
        jr tc5
tc4:    inc (hl)
tc5:    ld a,c
        and 0F0h
        jr z,tc9
        ld a,(de)
        cp (hl)
        ld a,(hl)
        jr c,tc6
        add a,10h
        jr tc7
tc6:    sub 10h
tc7:    ld (hl),a
tc9:    inc hl
        inc de
        djnz tc1
        ld a,1
        ld (TPW),a
        ret
tpal:   ld a,(TPW)            ; nel ritorno verticale
        or a
        ret z
        xor a
        ld (TPW),a
        outr 0,16
        ld hl,PCUR
        ld bc,209Ah
        otir
        ret
; un pezzo di disegni degli sprite (SCREEN 5)
tvu:    ld a,(CKS)
        or a
        jp nz,ckv
        ld a,(TRA)
        dec a
        ret nz
        ld a,(CRA)
        or a
        ret nz
        ld a,(TUV)
        cp NTV+1
        ret nc
        inc a
        ld (TUV),a
        cp NTV+1              ; un giro di riposo prima di passare al cielo
        ret z
        dec a
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        ld de,TVT
        add hl,de
        ld a,(TSB)
        add a,(hl)
        ld (9000h),a
        ld (BKS),a
        inc hl
        ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        push de
        ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        ld c,(hl)
        inc hl
        ld b,(hl)
        call vset
        pop hl
        ld c,98h
        otir
        ret
; sveglia: 16 righe prima della strada; il bit di S#1 resta acceso finche' non si legge
orol:   ld a,159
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
        ld (TRB+2),bc
        ld (TRB+4),bc
        ld (TRB+6),bc
        ld (TRB+8),bc
        ld (TRB+20),bc
        ld (TRB+22),bc
        ld (TRB+30),bc
        jr tuc4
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
        jp ckini
tut:    ld a,(TRA)
        dec a
        ret nz
        ld a,(TFA)            ; copie solo nelle fasi 0 e 2
        rrca
        ret c
        ld hl,(TUT)
        rrca
        ld a,NTU
        jr c,tut0
        ld a,46
tut0:   cp l
        ret z
        ret c
        ld a,(CRA)
        or a
        ret nz
tut1:   push bc
        call tuno
        pop bc
        djnz tut1
        ret
NTU     equ 2*(23+40+32+8)
tuno:   ld hl,(TUT)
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
tu_1:   push hl
        inc hl
        ld (TUT),hl
        pop hl
        srl h
        rr l                  ; L = pezzo, riporto = seconda meta'
        ld a,0
        rra
        ld (TMZ),a            ; 0 o 128
        ld a,l
        cp 23
        jr nc,tu_2
        ld b,a
        ld a,(TSB)            ; tabelle in RAM
        add a,4
        ld (9000h),a
        ld (BKS),a
        ld a,(TMZ)
        ld l,a
        ld e,a
        ld a,b
        add a,80h
        ld h,a
        add a,0C0h-80h
        cp 0D0h
        jr c,tu_1b
        add a,8
tu_1b:  ld d,a
        ld bc,128
        ldir
        ret
tu_2:   sub 23
        ld hl,8088h           ; banco 0 della tappa: righe ferme -> 18800h
        ld c,0
        cp 32
        jr c,tu_3
        sub 32
        ld hl,80A8h           ; e nel banco 2 le ultime 16
        ld c,2
        cp 8
        jr c,tu_3
        sub 8
        ld hl,8008h           ; banco 1: fascia -> 10800h e 14800h
        ld c,1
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
        ld (9000h),a
        ld (BKS),a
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
TMZ     equ TR+44
; si entra nella tappa nuova senza fermarsi
passa:  ld de,(LUNV)
        ld hl,(POS)
        or a
        sbc hl,de
        ld (POS),hl
        ld hl,(POSO)
        or a
        sbc hl,de
        ld (POSO),hl
        ld hl,(AL)
        or a
        sbc hl,de
        ld (AL),hl
        ld hl,(AL+5)
        or a
        sbc hl,de
        ld (AL+5),hl
        ld a,(TNX)
        ld (TAP),a
        xor a
        ld (BIV),a
        ld (FERMI),a
        ld (LOB),a
        call sbank
        call setl
        call ckfin
        jp piutem
TVT:                          ; 0 = 256 byte: posti 9-32 nelle 5 tavole di sotto
        db 2
        dw 37152,8480
        db 4,0,0
        db 2
        dw 37408,8736
        db 4,0,0
        db 2
        dw 37664,8992
        db 4,0,0
        db 2
        dw 39200,10528
        db 4,0,0
        db 2
        dw 39456,10784
        db 4,0,0
        db 2
        dw 39712,11040
        db 4,0,0
        db 3
        dw 33056,12576
        db 4,0,0
        db 3
        dw 33312,12832
        db 4,0,0
        db 3
        dw 33568,13088
        db 4,0,0
        db 3
        dw 35104,14624
        db 4,0,0
        db 3
        dw 35360,14880
        db 4,0,0
        db 3
        dw 35616,15136
        db 4,0,0
        db 3
        dw 37152,24864
        db 4,0,0
        db 3
        dw 37408,25120
        db 4,0,0
        db 3
        dw 37664,25376
        db 4,0,0
        db 3
        dw 39200,28960
        db 4,224,0
        db 3
        dw 39424,29184
        db 4,224,0
        db 3
        dw 39648,29408
        db 4,224,0
        db 3
        dw 39872,29632
        db 4,224,0
        db 3
        dw 40096,29856
        db 4,224,0
        db 3
        dw 40320,30080
        db 4,224,0
        db 3
        dw 40544,30304
        db 4,224,0
        db 3
        dw 40768,30528
        db 4,64,0
