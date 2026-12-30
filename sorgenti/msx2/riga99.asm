; ---- riga 99, la prima in SCREEN 4: il video vero li' non mostra gli sprite (l'emulatore si') e gli oggetti sembravano tagliati.
; Quella riga ha nomi suoi (caratteri 128-159, tabella a B000h) e il pezzo di oggetto si scrive nel disegno del carattere. Due copie, come gli elenchi.
R9P     equ 0E300h            ; 32 disegni (sempre a zero tra un giro e l'altro)
R9C     equ R9P+32            ; 32 colori
R9M     equ R9P+64            ; per copia: colori gia' scritti (2 x 32)
R9L     equ R9P+130           ; caratteri toccati: quanti, quali (nuovi; copia 0; copia 1): 3 x 20
R9K     equ R9P+192           ; tabella dei nomi per la riga 99 della copia in preparazione: 2Ch dipinta, 2Dh pulita (se manca il tempo)
R9KV    equ R9P+193           ; e di quella che si vede
R9T     equ R9P+190           ; colore del terreno di adesso
r9nomi: ld hl,R9P             ; con lo schermo spento: la fila di nomi e le due copie pulite
        ld de,R9P+1
        ld bc,194
        ld (hl),0
        ldir
        ld de,0B180h
        ld c,0
        call vset
        ld a,128
r9n1:   out (98h),a
        inc a
        cp 160
        jr nz,r9n1
        ld de,0B1C0h          ; anche due file piu' giu': finche' il registro 23 non torna a zero si vedono quelle
        ld c,0
        call vset
        ld a,128
r9n0:   out (98h),a
        inc a
        cp 160
        jr nz,r9n0
        ld de,0B580h          ; tabella pulita: tutto carattere 160
        ld c,0
        call r9nv
        ld de,0B5C0h
        ld c,0
        call r9nv
        ld a,2Dh
        ld (R9K),a
        ld (R9KV),a
r9col:  xor a                 ; tutti i colori, nelle due copie
        call r9n3
        ld a,1
r9n3:   ld c,a
        ld de,2503h           ; carattere 160
        call vset
        xor a
        out (98h),a
        nop
        nop
        out (98h),a
        ld de,0503h
        call vset
        ld a,(T99P)
        out (98h),a
        nop
        nop
        out (98h),a
        ld de,6403h           ; disegni a zero
        call r9n5
        ld de,6404h           ; anche la riga 100, che usa gli stessi nomi
        call r9n5
        ld de,4404h
        ld a,(T99P)
        call r9n6
        ld de,4403h
        ld a,(T99P)
        jr r9n6
r9n5:   xor a
r9n6:   ld l,a
        ld a,c
        out (99h),a
        ld a,8Eh
        out (99h),a
        ld b,32
r9n7:   ld a,e
        out (99h),a
        ld a,d
        out (99h),a
        ld a,e
        add a,8
        ld e,a
        ld a,l
        out (98h),a
        djnz r9n7
        ret
r9nv:   call vset
        ld b,32
r9nw:   ld a,160
        out (98h),a
        djnz r9nw
        ret
riga99: ld a,(T99P)           ; terreno cambiato: colori da rifare
        ld hl,R9T
        cp (hl)
        jr z,r9s
        ld (hl),a
        call r9col
        ld hl,R9M
        ld b,64
r9s0:   ld (hl),0
        inc l
        djnz r9s0
        xor a
        ld (R9L+20),a
        ld (R9L+40),a
r9s:    ld hl,R9L             ; conti non spediti l'altra volta: si buttano
        ld a,(hl)
        or a
        jr z,r9s3
        ld b,a
        ld (hl),0
        ld d,R9P/256
        xor a
r9s2:   inc l
        ld e,(hl)
        ld (de),a
        djnz r9s2
r9s3:
        ld a,(ARCF)
        or a
        jp nz,r9arc
        ld a,(BIV)
        cp 2
        ret z
        ld ix,OL
        ld a,(OLN)
        or a
        ret z
        cp 5
        jr c,r9s1
        ld a,4
r9s1:   ld b,a
r9l:    push bc
        call r9og
        ld bc,4
        add ix,bc
        pop bc
        ld a,(R9L)            ; dal piu' vicino, finche' i caratteri da rifare sono pochi
        cp 5
        ret nc
        djnz r9l
        ret
; spedizione alla copia nascosta
r9sped: ld a,2Ch
        ld (R9K),a
        ld a,(SCB)
        xor 1
        ld c,a
        out (99h),a
        ld a,8Eh
        out (99h),a
        ld hl,R9L+20          ; quelli di prima che non servono piu'
        ld d,R9P/256
        ld a,c
        or a
        jr z,r9o1
        ld l,(R9L+40) AND 255
r9o1:   push hl
        ld a,(hl)
        or a
        jr z,r9o4
        ld b,a
r9o2:   inc l
        ld e,(hl)
        ld a,(de)
        or a
        jr nz,r9o3
        ld a,e
        add a,a
        add a,a
        add a,a
        add a,3
        out (99h),a
        ld a,64h
        out (99h),a
        xor a
        nop
        out (98h),a
r9o3:   djnz r9o2
r9o4:   pop de
        ld hl,R9L             ; e quelli nuovi, che diventano la lista di questa copia
        ld a,(hl)
        ld (de),a
        or a
        ret z
        ld b,a
        ld a,c
        rrca
        rrca
        rrca                  ; copia x32
        add a,32
        exx
        ld h,R9P/256
        ld c,a
        exx
r9o5:   inc l
        inc e
        ld a,(hl)
        ld (de),a             ; la lista resta in HL e DE; qui si lavora con gli altri registri
        exx
        ld l,a
        add a,a
        add a,a
        add a,a
        add a,3
        ld d,a
        out (99h),a
        ld a,64h
        out (99h),a
        ld a,(hl)
        out (98h),a
        xor a
        ld (hl),a
        set 5,l
        ld e,(hl)             ; colore
        ld a,l
        add a,c               ; R9M copia 0 o 1
        ld l,a
        ld a,e
        cp (hl)
        jr z,r9o7
        ld (hl),a
        ld a,d
        out (99h),a
        ld a,44h
        out (99h),a
        ld a,e
        nop
        out (98h),a
r9o7:   exx
        djnz r9o5
        xor a
        ld (R9L),a
        ret
; un oggetto (IX): il suo tratto pieno in quella riga
r9og:   ld a,(ix+2)
        cp 102                ; lontanissimi
        ret c
        sub 101
        cp 60
        ret nc
        ld c,a
        ld a,(ix+3)
        and 16
        ld a,c
        jr z,r9g1
        add a,60
r9g1:   ld l,a
        ld h,0
        add hl,hl
        ld de,T99
        add hl,de
        ld e,(hl)             ; x, col segno
        inc hl
        ld a,(hl)
        or a
        ret z
        ld c,a                ; punti/4 e colore
        ld a,e
        rlca
        sbc a,a
        ld d,a
        ld l,(ix+0)
        ld h,(ix+1)
        add hl,de             ; primo punto
        ld a,c
        rrca
        rrca
        and 3Ch
        dec a
r9gx:   ld e,a                ; HL = primo punto, A = punti - 1, C = colore
        ld d,0
        ex de,hl
        add hl,de             ; HL = ultimo, DE = primo
        ld a,d
        or a
        jr z,r9g3
        inc a
        ret nz
        ld a,h                ; comincia fuori a sinistra
        or a
        ret nz
        ld e,0
r9g3:   ld a,h
        or a
        jr z,r9g4
        ld l,255
r9g4:   ld a,c
        rlca
        rlca
        rlca
        rlca
        and 0F0h
        ld c,a
        ld a,(T99P)
        and 15
        or c
        ld c,a                ; colore del carattere
        ld a,l
        and 7
        add a,r9md AND 255
        ld h,r9md/256
        ld b,l
        ld l,a
        ld a,(hl)
        ld (R9T+1),a          ; maschera dell'ultimo carattere
        ld a,e
        and 7
        add a,r9ms AND 255
        ld l,a
        ld d,(hl)             ; e del primo
        ld a,e
        rrca
        rrca
        rrca
        and 31
        ld l,a
        ld a,b
        rrca
        rrca
        rrca
        and 31
        ld e,a                ; ultimo carattere
        ld h,R9P/256
r9g5:   ld a,l
        cp e
        ld a,d
        jr nz,r9g6
        ld a,(R9T+1)
        and d
r9g6:   ld b,a
        ld a,(hl)
        or a
        jr nz,r9g7            ; vince il colore dell'oggetto piu' vicino
        ld (hl),b
        set 5,l
        ld (hl),c
        res 5,l
        push hl               ; in lista
        ld a,l
        ld hl,R9L
        inc (hl)
        ld b,a
        ld a,(hl)
        cp 20
        jr c,r9g8
        dec (hl)              ; piena
        pop hl
        ld (hl),0
        ret
r9g8:   add a,l
        ld l,a
        ld (hl),b
        pop hl
        jr r9g9
r9g7:   or b
        ld (hl),a
r9g9:   ld d,255
        ld a,l
        cp e
        ret z
        inc l
        jr r9g5
        ds (16-($ AND 15)) AND 15
r9ms:   db 255,127,63,31,15,7,3,1
r9md:   db 128,192,224,240,248,252,254,255
