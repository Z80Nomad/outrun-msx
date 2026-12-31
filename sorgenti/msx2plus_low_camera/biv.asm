; ---- bivio disegnato (dati di bivio.py, banchi 245-246 insieme a 8000h-BFFFh)
BFA     equ W+17              ; 0 niente, 1 la strada si apre, 2 resta solo il ramo scelto
BPT     equ W+18              ; prossimo pacchetto (2)
BKD     equ W+20              ; aperture gia' disegnate
BTG     equ W+21              ; aperture volute
BFE     equ W+22              ; 1 = apertura completa
BSN     equ W+23              ; chiusura: passo in lavorazione, pronto, disegnato
BSP     equ W+24
BSD     equ W+25
BDT     equ W+26              ; 1 = strada ritoccata
BUFB    equ 0EB00h
bvbk:   ld a,BBIV
        ld (7000h),a
        inc a
        ld (7800h),a
        ret
; stato, una volta a giro prima dei conti della strada
bvst:   ld a,(BFA)
        or a
        jr nz,bs1
        ld a,(BIV)
        dec a
        ret nz
        call bvdi             ; quanta strada dall'inizio dell'apertura
        ret c
        ld hl,BVS1
        ld (BPT),hl
        xor a
        ld (BKD),a
        ld (BTG),a
        ld (BFE),a
        ld (BSN),a
        ld (BSP),a
        ld (BSD),a
        inc a
        ld (BFA),a
        ld (BDT),a
        ret
bvdi:   ld de,(ZFO)
        ld hl,(POS)
        or a
        sbc hl,de
        ld de,BVZ0
        add hl,de             ; riporto = siamo gia' dentro
        ccf
        ret nc
        bit 7,h
        ret nz
        or a
        ret
bs1:    dec a
        jr nz,bs2
        call bvdi             ; /20 = x13/256
        ld a,BVNK
        jr c,bs3
        push hl
        ld de,-BVZ0
        add hl,de
        pop hl
        jr c,bs3
        ld d,h
        ld e,l
        add hl,hl
        add hl,de             ; 3
        add hl,hl
        add hl,hl             ; 12
        add hl,de
        ld a,h
        inc a
bs3:    ld (BTG),a
        ld a,(BIV)
        cp 2
        ret nz
        ld a,(BFE)
        or a
        ret z
        ld a,2
        ld (BFA),a
        ret
bs2:    ld a,(BSN)
        cp BVNL
        jr nc,bs4
        inc a
        ld (BSN),a
        ret
bs4:    ld a,(BSP)            ; ultimo passo gia' mostrato?
        cp BVNL
        ret nz
        xor a
        ld (BFA),a
        ld (BDT),a
        ret
; pezzi dell'apertura: al massimo B pacchetti
bvap:   ld a,(BFA)
        dec a
        ret nz
bvap1:  call bvbk
        ld hl,(BPT)
bv1:    ld a,(hl)
        cp 255
        jr z,bv3
        rlca
        jr nc,bv2
        ld a,(BTG)            ; comincia un'altra apertura: e' ora?
        ld c,a
        ld a,(BKD)
        cp c
        jr nc,bv4
        inc a
        ld (BKD),a
bv2:    call pacco
        djnz bv1
bv4:    ld (BPT),hl
        ret
bv3:    ld a,1
        ld (BFE),a
        jr bv4
pacco:  ld a,(hl)             ; R14, poi pezzi: lunghezza+2, indirizzo, dati; 0 = fine
        inc hl
        and 7
        out (99h),a
        ld a,8Eh
        out (99h),a
        push bc
pk1:    ld a,(hl)
        inc hl
        or a
        jr z,pk2
        ld b,a
        ld c,99h
        outi
        outi
        ld c,98h
        otir
        jp pk1
pk2:    pop bc
        ret
; quadro B, prima dello scambio: apertura o un passo della chiusura
bvb:    ld a,(BFA)
        or a
        ret z
        dec a
        ld b,3
        jr z,bvap1
        ld a,(BSP)
        ld hl,BSD
        cp (hl)
        ret z
        ld (hl),a
        cp BVNS+1
        ret nc
        push af
        call bvbk
        pop af
        dec a
        add a,a
        ld e,a
        ld d,0
        ld hl,BVPT
        add hl,de
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
bvb1:   ld a,(hl)
        inc a
        ret z
        call pacco
        jr bvb1
; chiusura: curva copiata in RAM (HL -> HL) con lo spostamento del ramo
bvof:   ld (TMP),sp           ; HL = curva (banco basso), risultato in BUFB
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
        ld a,(CBK)            ; la curva di nuovo al suo posto
        ld (7000h),a
        ld a,BCAL
        ld (7800h),a
        ld hl,BUFB
        ret
SPR     equ W+27              ; da dove si legge la curva dalla riga 32 in poi (2)
; auto oltre la punta: HL = x del centro auto, C = riga; torna con riporto se sta sul ramo che sparisce
bvau:   ld a,(BFA)
        or a
        ret z
        ld a,c
        cp 32
        ccf
        ret nc
        push bc
        push hl
        call bvbk
        ld a,(BKD)            ; apertura a quella riga
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        ld a,c                ; riga vecchia -> nuova
        add a,128
        ld e,a
        ld d,YT/256
        ld a,(de)
        rrca
        ld c,a
        ld b,80h
        add hl,bc
        ld e,(hl)
        ld d,0
        pop hl
        pop bc
        ld a,e
        or a
        ret z
        ld a,(ix+2)           ; da che parte va: 0 sinistra, 2 destra, 1 secondo la tinta
        rrca
        jr nc,ba1
        ld a,(ix+3)
ba1:    and 1                 ; corsia 2 -> 1
        push af
        ld a,(BFA)
        cp 2
        jr nz,ba2
        pop af
        push hl
        ld hl,RAMO
        cp (hl)
        jr nz,ba4
        push af
        push de
        ld a,(BSN)
        ld e,a
        ld d,0
        ld hl,BVRS
        add hl,de
        ld a,c
        add a,128
        ld e,a
        ld d,YT/256
        ld a,(de)
        rrca
        pop de
        cp (hl)
        jr c,ba5              ; riga gia' rifatta: il centro e' quello del ramo
        pop af
        pop hl
        push af
ba2:    pop af
        or a
        jr z,ba3
        add hl,de
        or a
        ret
ba3:    sbc hl,de
        or a
        ret
ba4:    pop hl
        scf
        ret
ba5:    pop af
        pop hl
        or a
        ret
