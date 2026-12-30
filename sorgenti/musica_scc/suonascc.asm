; ---- musica SCC gia' pronta (enc.py). FMP: 0 PSG, 1 FM, 2 SCC. Da definire: SV (RAM, 160 byte), KBA (indirizzo del banco A000h), K5, BKS (banco di 8000h, solo K5)
SCT     equ SV+0            ; 0 niente SCC, 2 in un altro slot, 3 cartuccia che ci ospita (solo K5)
SLO     equ SV+1            ; suo slot
NOS     equ SV+2            ; il nostro
SA8     equ SV+3            ; suo slot primario nei bit 4-5
NSC     equ SV+4
SCB_    equ SV+6            ; quadri che restano del pezzo ripetuto
SRB     equ SV+7            ; ritorno: banco, posto
SRP     equ SV+8
SPB     equ SV+10           ; dove si legge
SPP     equ SV+11
SPR0    equ SV+13           ; prove: 3 byte
SBUF    equ SV+16           ; 94 byte
; un quadro di musica
suscc:  call su_l
        jr su_q
; dove sta il prossimo quadro: HL, A = suo primo byte (HL gia' oltre)
su_l:   ld a,(SPB)
        ld (KBA),a
        ld hl,(SPP)
su_t:   ld a,(hl)
        inc hl
        cp 255
        ret nz
        ld d,(hl)           ; salto
        inc hl
        ld c,(hl)
        inc hl
        ld b,(hl)
        inc hl
        ld a,(hl)
        inc hl
        or a
        jr z,su_j
        ld (SCB_),a
        ld (SRP),hl
        ld a,(SPB)
        ld (SRB),a
su_j:   ld h,b
        ld l,c
        ld a,d
        ld (SPB),a
        ld (KBA),a
        jr su_t
su_q:   or a
        jp p,su_n           ; niente tamburo
        ld b,a
        ld a,(SGO)          ; gomme e botte hanno la precedenza sul canale C
        ld c,a
        ld a,(URT)
        or c
        jr nz,su_nt
        ld a,10
        out (0A0h),a
        ld a,(hl)
        and 15
        out (0A1h),a
        ld a,(hl)
        and 0F0h
        jr z,su_nt
        push hl
        rrca
        rrca
        ld c,a
        ld a,b
        ex af,af'
        ld b,0
        ld hl,TAMB-4
        add hl,bc
        ld a,7
        out (0A0h),a
        ld a,(hl)
        inc hl
        out (0A1h),a
        ld a,6
        out (0A0h),a
        ld a,(hl)
        inc hl
        out (0A1h),a
        ld a,4
        out (0A0h),a
        ld a,(hl)
        inc hl
        out (0A1h),a
        ld a,5
        out (0A0h),a
        ld a,(hl)
        out (0A1h),a
        pop hl
        ex af,af'
        ld b,a
su_nt:  inc hl
        ld a,b
        and 7Fh
su_n:   jr z,su_f0
        if K5
        ld (NSC),a          ; quante scritture
        ld b,a
        ld a,3Fh
        ld (9000h),a
        ld d,98h
su_1:   ld e,(hl)
        inc hl
        ld a,(hl)
        inc hl
        ld (de),a
        djnz su_1
        ld a,(BKS)
        ld (9000h),a
        else
        ld c,a
        ld (NSC),a          ; quante scritture
        add a,a
        push bc
        ld c,a
        ld b,0
        ld de,SBUF
        ldir
        pop bc
        push hl
        in a,(0A8h)         ; pagina 2 sull'SCC (la pagina 0 puo' essere RAM: niente BIOS)
        push af
        and 0CFh
        ld hl,SA8
        or (hl)
        out (0A8h),a
        call su_w
        pop af
        out (0A8h),a
        pop hl
        endif
su_f0:  ld a,(SCB_)
        or a
        jr z,su_f
        dec a
        ld (SCB_),a
        jr nz,su_f
        ld a,(SRB)
        ld (SPB),a
        ld hl,(SRP)
su_f:   ld (SPP),hl
        ret
        if K5
        else
su_w:   ld hl,SBUF          ; C scritture
        ld b,c
        ld d,98h
su_w1:  ld e,(hl)
        inc hl
        ld a,(hl)
        inc hl
        ld (de),a
        djnz su_w1
        ret
        endif
TAMB:   db 0B8h,0       ; cassa: tono (rumore spento sul C)
        dw 1017
        db 9Ch,9,0,0        ; rullante
        db 9Ch,3,0,0        ; piatto
        db 9Ch,1,0,0        ; charleston
        db 0B8h,0
        dw 932
; zitto l'SCC
sczit:  ld e,0
scvoc:  ld a,(SCT)          ; E = voci accese
        or a
        ret z
        if K5
        ld a,3Fh
        ld (9000h),a
        ld a,e
        ld (988Fh),a
        ld a,(BKS)
        ld (9000h),a
        ret
        else
        in a,(0A8h)
        ld c,a
        and 0CFh
        ld hl,SA8
        or (hl)
        out (0A8h),a
        ld a,e
        ld (988Fh),a
        ld a,c
        out (0A8h),a
        ret
        endif
; c'e' un SCC? Da chiamare all'inizio
cercas: ld hl,SV
        ld de,SV+1
        ld bc,15
        ld (hl),0
        ldir
        if K5
        ld a,3Fh            ; nella cartuccia che ci ospita
        ld (9000h),a
        ld hl,9800h
        ld a,(hl)
        ld c,a
        cpl
        ld (hl),a
        cp (hl)
        ld (hl),c
        ld a,(BKS)
        ld (9000h),a
        ret nz
        ld a,3
        ld (SCT),a
        ret
        else
        in a,(0A8h)
        rrca
        rrca
        rrca
        rrca
        and 3
        ld c,a
        ld b,0
        ld hl,0FCC1h
        add hl,bc
        ld a,(hl)
        and 80h
        jr z,ce1_
        or c
        ld c,a
        inc hl
        inc hl
        inc hl
        inc hl
        ld a,(hl)
        rrca
        rrca
        and 0Ch
        or c
        ld c,a
ce1_:   ld a,c
        ld (NOS),a
        ld a,(0FCC1h)       ; slot 0, forse espanso
        and 80h
ce2_:   ld (SLO),a
        ld hl,NOS
        cp (hl)
        jr z,ce3_
        call sc_p
        jr z,cetr
ce3_:   ld a,(SLO)
        bit 7,a
        jr z,ce4_
        add a,4
        bit 4,a
        jr z,ce2_
ce4_:   and 3
        inc a
        cp 4
        ret nc
        ld c,a
        ld b,0
        ld hl,0FCC1h
        add hl,bc
        ld a,(hl)
        and 80h
        or c
        jr ce2_
cetr:   ld a,(SLO)          ; solo se sta in un altro slot primario: poi basta A8h
        ld hl,NOS
        xor (hl)
        and 3
        jr z,ce3_
        ld a,(SLO)          ; la pagina 2 si sceglie una volta (sottoslot), poi si torna qui
        ld h,80h
        call 24h
        di
        ld a,(NOS)
        ld h,80h
        call 24h
        di
        ld a,(SLO)
        and 3
        rrca
        rrca
        rrca
        rrca
        ld (SA8),a
        ld a,2
        ld (SCT),a
        ret
; slot SLO: Z = ha un SCC. Quello che si scrive si rimette a posto (potrebbe essere RAM)
sc_p:  ld hl,9000h
        call sc_l
        ld (SPR0),a
        ld e,3Fh
        call sc_w
        ld hl,9800h
        call sc_l
        ld (SPR0+1),a
        cpl
        ld (SPR0+2),a
        ld e,a
        call sc_w
        call sc_l
        ld hl,SPR0+2
        cp (hl)
        jr nz,pr1_
        ld hl,9000h
        ld e,0
        call sc_w
        ld hl,9800h         ; con un altro banco non si deve poter scrivere: se no e' RAM
        call sc_l
        cpl
        ld (SPR0+2),a
        ld e,a
        call sc_w
        call sc_l
        ld hl,SPR0+2
        cp (hl)
        jr z,pr1_
        ld hl,9000h
        ld e,3Fh
        call sc_w
        xor a
        ret
pr1_:   ld a,(SPR0+1)
        ld e,a
        ld hl,9800h
        call sc_w
        ld a,(SPR0)
        ld e,a
        ld hl,9000h
        call sc_w
        or 1
        ret
sc_l:  push hl
        ld a,(SLO)
        call 0Ch
        di
        pop hl
        ret
sc_w:   push hl
        ld a,(SLO)
        call 14h
        di
        pop hl
        ret
        endif
