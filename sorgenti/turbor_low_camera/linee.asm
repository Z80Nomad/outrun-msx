; linee e cordoli al punto giusto. Segmento 12, banco 242 da 400h.
; quadro A: l'R800 prepara l'elenco (geometria e strisce che si vedranno dal quadro B); quadro B: lo Z80 lo manda.
        include "linee_equ.asm"
PILA    equ 0AC00h            ; righe da cambiare: indirizzo dei pezzi, da cambiare, voluti (bit 7 striscia, 4-5 = pagina)
LS      equ 0B000h
PEZZO   equ 100
STA     equ 0A800h            ; com'e' adesso: +0 striscia A, +80h striscia B
VM      equ 0A900h
        org 8400h
        jp lista              ; R800
        jp malin              ; Z80
        jp rip
        jp ripa
MODO    db 0
lista:  ld a,(LNZ)            ; strada appena copiata: tutto al posto di base
        or a
        jr z,li1
        xor a
        ld (LNZ),a
        ld hl,STA
        ld de,STA+1
        ld bc,255
        ld (hl),a
        ldir
li1:
        ld a,(BFA)
        ld hl,BDT
        or (hl)
        ret nz
        ; prima del bivio tutto torna com'era, una striscia per volta
        ld a,(BIV)
        dec a
        jr nz,li2
        ld de,(ZFO)
        ld hl,(POS)
        or a
        sbc hl,de
        ld de,BVZ0+900
        add hl,de
        bit 7,h
        jr nz,li2
        ld hl,MODO
        ld a,(hl)
        xor 80h
        ld (hl),a
        ld c,a
        ld e,81
        ld iyh,0
        ld a,(TETV)
        ld ixl,a
        ld (VM),sp
        ld sp,PILA
        ld b,81
lp0:    ld h,STA/256
        ld a,b
        or c
        ld l,a
        ld a,(hl)
        or a
        jr z,lp0b
        ld (hl),0
        ex af,af'
        ld a,b
        rlca
        rlca
        rlca
        rlca
        ld l,a
        and 0Fh
        add a,KO/256
        ld h,a
        ld a,l
        and 0F0h
        ld l,a
        push hl
        ld a,b
        add a,130
        rrca
        rrca
        and 30h
        or c
        ld l,a
        ex af,af'
        ld h,a
        push hl
        inc iyh
        ld l,a
        ld h,COSTI/256
        ld a,ixl
        sub (hl)
        ld ixl,a
        cp 11
        jp c,li5
lp0b:   djnz lp0
        jp li5
li2:    ld a,(FRQ)            ; frazioni della geometria che si vedra' allo scambio
        or 10h
        add a,81
        ld l,a
        ld h,7Fh
        ex de,hl
        ld a,(POS)            ; le strisce che fara' il raster A
        ld iyl,a
        ld iyh,0
        ld a,(TETV)
        ld ixl,a
        ld (VM),sp
        ld sp,PILA
        ld b,81
lp1:    ld a,(de)
        rrca
        rrca
        rrca
        rrca
        ld c,a
        and 7
        add a,TV/256
        ld h,a
        ld a,c
        and 80h
        or b
        ld l,a
        ld c,(hl)             ; quello che ci vuole
        ld h,96h              ; riga vecchia: decide la striscia
        ld l,b
        ld l,(hl)
        ld h,0C1h
        ld a,(hl)
        add a,iyl
        ld h,STA/256
        and 40h
        jr nz,lp3
        ld a,(hl)
        xor c
        and 0Fh
        jr nz,lp2
        dec e
        djnz lp1
        jp li5
lp3:    set 7,l
        ld a,(hl)
        xor c
        and 0Ch               ; di qua le linee non ci sono
        jr nz,lp4
        dec e
        djnz lp1
        jp li5
lp4:    call certi
        jr z,lp9
        ld a,c
        and 0Ch
        or 80h
        jr lp4b
lp2:    call certi
        jr z,lp9
        ld a,c
        and 0Fh
lp4b:   ld c,a
        ld a,(VM+8)
lp5:
        ex af,af'
        ld a,b
        rlca
        rlca
        rlca
        rlca
        ld l,a
        and 0Fh
        add a,KO/256
        ld h,a
        ld a,l
        and 0F0h
        ld l,a
        push hl
        ld a,b
        add a,130
        rrca
        rrca
        and 30h
        or c
        ld l,a
        ex af,af'
        ld h,a
        push hl
        inc iyh
        ld l,a
        ld h,COSTI/256
        ld a,ixl
        sub (hl)
        ld ixl,a
        cp 11
        jp c,li5
lp9:    dec e
        djnz lp1x
        jp li5
lp1x:   jp lp1
; quelli in bilico restano come sono. A = diversi, C = sicuri*16 + voluti, HL = stato
certi:  push hl
        ld hl,VM+8
        ld (hl),a
        ld a,c
        rrca
        rrca
        rrca
        rrca
        and (hl)
        and 0Fh
        ld (hl),a
        pop hl
        ret z
        xor (hl)
        ld (hl),a
        or 1
        ret
li5:    ld (VM+2),sp
        ld a,iyh
        ld (VM+4),a
        or a
        jp z,li9
        ld hl,LS
        ld (VM+6),hl
        ld a,PEZZO
        ex af,af'
        ld a,1
        ld (COSTO),a
        ; ---- meta' d
        ld sp,(VM+2)
        ld a,(VM+4)
        ld iyl,a
        ld ixh,0
d1:    pop de
        pop bc
        ld a,d
        and 10
        jp z,d9
        ld a,e
        and 30h
        cp ixh
        jr z,d2
        ld ixh,a
        ld (hl),r_p AND 255
        inc hl
        ld (hl),r_p/256
        inc hl
        rrca
        rrca
        rrca
        rrca
        add a,4
        ld (hl),a
        inc hl
        ld (hl),8Eh
        inc hl
d2:    bit 3,d
        jr z,d5
        ex af,af'
        sub 6
        ex af,af'
        ld (hl),r_k AND 255
        inc hl
        ld (hl),r_k/256
        inc hl
        set 3,c
        ld a,(bc)
        bit 7,e
        jr z,d3
        inc a                 ; striscia B: nella memoria intrecciata e' il byte accanto
        ld (hl),a
        inc hl
        inc c
        ld a,(bc)
        ld (hl),a
        inc hl
        inc c
        inc c
        jr d4
d3:    ld (hl),a
        inc hl
        inc c
        ld a,(bc)
        ld (hl),a
        inc hl
d4:    inc c
        bit 3,e
        jr z,d4b
        inc c
d4b:   ld a,(bc)
        ld (hl),a
        inc hl
        inc hl
d5:    bit 1,d
        jp z,d8
        ld a,c
        and 0F0h
        or 8
        ld c,a
        ld a,b
        add a,7
        ld b,a
        ex af,af'
        sub 14
        ex af,af'
        ld (hl),r_l AND 255
        inc hl
        ld (hl),r_l/256
        inc hl
        ld a,(bc)
        ld (hl),a
        inc hl
        inc c
        ld a,(bc)
        ld (hl),a
        inc hl
        inc c
        bit 1,e
        jr z,d6
        inc c
        inc c
        inc c
d6:
        ld a,(bc)
        ld (hl),a
        inc hl
        inc c
        ld a,(bc)
        ld (hl),a
        inc hl
        inc c
        ld a,(bc)
        ld (hl),a
        inc hl
        inc hl
d8:    ex af,af'
        cp 20
        jr nc,d8b
        ld (hl),r_pau AND 255 ; qui ci si puo' fermare
        inc hl
        ld (hl),r_pau/256
        inc hl
        ld ixh,0
        ld a,PEZZO
d8b:   ex af,af'
d9:    dec iyl
        jp nz,d1
        ; ---- meta' s
        ld sp,(VM+2)
        ld a,(VM+4)
        ld iyl,a
        ld ixh,0
s1:    pop de
        pop bc
        ld a,d
        and 5
        jp z,s9
        ld a,e
        and 30h
        cp ixh
        jr z,s2
        ld ixh,a
        ld (hl),r_p AND 255
        inc hl
        ld (hl),r_p/256
        inc hl
        rrca
        rrca
        rrca
        rrca
        add a,0
        ld (hl),a
        inc hl
        ld (hl),8Eh
        inc hl
s2:    bit 2,d
        jr z,s5
        ex af,af'
        sub 6
        ex af,af'
        ld (hl),r_k AND 255
        inc hl
        ld (hl),r_k/256
        inc hl
        ld a,(bc)
        bit 7,e
        jr z,s3
        inc a                 ; striscia B: nella memoria intrecciata e' il byte accanto
        ld (hl),a
        inc hl
        inc c
        ld a,(bc)
        ld (hl),a
        inc hl
        inc c
        inc c
        jr s4
s3:    ld (hl),a
        inc hl
        inc c
        ld a,(bc)
        ld (hl),a
        inc hl
s4:    inc c
        bit 2,e
        jr z,s4b
        inc c
s4b:   ld a,(bc)
        ld (hl),a
        inc hl
        inc hl
s5:    bit 0,d
        jp z,s8
        ld a,c
        and 0F0h
        ld c,a
        ld a,b
        add a,7
        ld b,a
        ex af,af'
        sub 14
        ex af,af'
        ld (hl),r_l AND 255
        inc hl
        ld (hl),r_l/256
        inc hl
        ld a,(bc)
        ld (hl),a
        inc hl
        inc c
        ld a,(bc)
        ld (hl),a
        inc hl
        inc c
        bit 0,e
        jr z,s6
        inc c
        inc c
        inc c
s6:
        ld a,(bc)
        ld (hl),a
        inc hl
        inc c
        ld a,(bc)
        ld (hl),a
        inc hl
        inc c
        ld a,(bc)
        ld (hl),a
        inc hl
        inc hl
s8:    ex af,af'
        cp 20
        jr nc,s8b
        ld (hl),r_pau AND 255 ; qui ci si puo' fermare
        inc hl
        ld (hl),r_pau/256
        inc hl
        ld ixh,0
        ld a,PEZZO
s8b:   ex af,af'
s9:    dec iyl
        jp nz,s1
        ld (hl),r_fin AND 255
        inc hl
        ld (hl),r_fin/256
li9:    ld sp,(VM)
        ret
orolo:  in a,(0E6h)
        ld l,a
        in a,(0E7h)
        ld h,a
        in a,(0E6h)           ; il basso e' ripartito fra le due letture?
        cp l
        jr c,orolo
        or a
        ret
malin:  ld a,(COSTO)
        or a
        ret z
        call orolo
        sbc hl,de
        ret nc
        call manda
        jr malin
ripa:   call orolo            ; gia' oltre la riga 13? riporto = si'
        ld de,1014
        sbc hl,de
        ccf
        ret
; siamo in tempo per la riga 95 (DE)? Se no: strada semplice, senza musica ne' colori, dalla prima riga che si puo'
rip:    call orolo
        sbc hl,de
        ccf
        ret nc                ; in tempo
        srl h                 ; /16
        rr l
        srl h
        rr l
        srl h
        rr l
        srl h
        rr l
        ld a,h
        or a
        jp nz,rip9            ; tardissimo: non c'e' niente da salvare
        ld a,l
        add a,3
        cp 70
        jp nc,rip9
        ld (VM),sp
        ld e,a                ; prima riga
        ld c,81               ; quante: fino alla 40 coi disegni lontani, poi quelli della Ferrari
        sub 28
        jr nc,rip2
        ld c,28
rip2:   ld a,c
        sub e
        ld c,a
        ld d,R2T/256
        ld hl,(RTV)
        ld a,e
        add a,a
        ld l,a
        ld sp,hl
        ld hl,RIPR            ; registri della parte bassa
        ld b,RIPN
rp1:    ld a,(hl)
        inc hl
        out (99h),a
        ld a,(hl)
        inc hl
        out (99h),a
        djnz rp1
        ld a,(SCB)            ; posti degli sprite di sotto
        add a,a
        inc a
        out (99h),a
        ld a,139
        out (99h),a
        ld a,e
        cp 28
        ld a,(DLR)
        jr c,rip3
        ld a,(PG6)
rip3:   out (99h),a
        ld a,134
        out (99h),a
        ld a,2                ; si parte al ritorno di riga
        out (99h),a
        ld a,143
        out (99h),a
        exx
        ld bc,9A99h
        ld d,9Bh
        exx
rp2:    in a,(99h)
        and 20h
        jr nz,rp2
rp3:    in a,(99h)
        and 20h
        jr z,rp3
rp4:    ld a,(de)             ; 228 cicli a riga: come il raster
        inc e
        dec c
        exx
        pop hl
        ld e,a
        ld a,82h
        out (c),l
        out (c),b
        out (c),h
        out (c),d
        out (c),e
        out (99h),a
        exx
        ld a,0
        rept 15
        nop
        endm
        jp nz,rp4
        ld a,e
        cp 60
        jr nc,rp5
        ld a,(PG6)
        out (99h),a
        ld a,134
        out (99h),a
        ld c,81-29
        jp rp4
rp5:
        ld sp,(VM)
        ld a,1
        out (99h),a
        ld a,143
        out (99h),a
rip9:   scf
        ret
RIPR:   db 0,146, 16h,128, 3,153, 42h,129, 0DFh,133
RIPN    equ 5
; ---- Z80, interruzioni spente: l'elenco e' una pila di indirizzi e dati
manda:  ld (VM),sp
        ld sp,(VM+6)
        ld c,99h
        ret
r_p:    pop hl
        out (c),l
        out (c),h
        ret
r_k:    pop hl
        out (c),l
        out (c),h
        pop hl
        ld a,l
        out (98h),a
        ret
r_l:    pop hl
        out (c),l
        out (c),h
        pop hl
        ld b,BASF             ; in mezzo i byte dell'altra striscia: solo asfalto
        ld a,l
        out (98h),a
        ld a,b
        nop
        nop
        out (98h),a
        ld a,h
        nop
        nop
        out (98h),a
        pop hl
        ld a,b
        out (98h),a
        ld a,l
        nop
        nop
        out (98h),a
        ret
r_fin:  xor a
        ld (COSTO),a
r_pau:  ld (VM+6),sp
        ld sp,(VM)
        ret
FINE_C:
        ds 8900h-$,0
KO:     incbin "linee_k.bin"
LI:     incbin "linee_l.bin"
        ds 9700h-$,0
TV:     incbin "linee_t.bin"
COSTI:  db 0,4,4,7,2,5,5,9,2,5,5,9,3,7,7,10
