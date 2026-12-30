fisica: call leggi
        ld a,(ARR)            ; al traguardo si frena da soli
        ld b,a
        ld a,(CRA)
        or b
        jr z,fic
        ld c,2                ; in testacoda si frena e basta
fic:
fi5:    ld a,(TAS)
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
        bit 0,c               ; tempo finito: niente gas, ci si ferma piano
        jr z,fi7
        res 0,c
fi7:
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
fv5:    cp 94
        jr c,fv7
        ld de,-20             ; due ruote sul cordolo: si perde poco
        cp 102
        jr c,fv6
        ld de,-44
fv6:    ld a,h
        cp 3
        jr c,fv7
        add hl,de
fv7:    ld (VEL),hl
        ; curva
        ld a,(CURT)
        ld b,a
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
fo1:    ld a,(USC)            ; e anche nella curva d'uscita, che sta nella tappa dopo
        ld b,a
        ld a,(BIV)            ; al bivio la meta': il ramo gira forte da solo
        or b
        ld a,(hl)
        jr z,fo4
        srl a
fo4:    add a,a
        add a,a
        ld hl,0
        ld b,6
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
        ld de,0C0h
        cp 3
        jr c,fs0
        ld de,26Ch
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
        cp 120
        jr c,fs5
        ld hl,120*256
        jr fs5
fs4:    cp 136
        jr nc,fs5
        ld hl,136*256
fs5:    ld (LAT),hl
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
        ld hl,(POS)
        ld (POSO),hl
        ret
FOCU:   db 0,1,3,7,10,15,19,27,35,45
CPOS:   db 216,208,200,120,132,56,48

; pulsante A del joystick (bit 4 di B): vale solo se resta premuto; l'autofire e i contatti ballerini non contano
joya:   push hl
        ld hl,JPAS            ; ritorni passati dall'altra lettura, al massimo 2
        ld a,(TICK)
        push af
        sub (hl)
        cp 3
        jr c,jy0
        ld a,2
jy0:    ld l,a
        pop af
        ld (JPAS),a
        ld a,l
        ld hl,JF
        bit 4,b
        jr nz,jy1
        ld (hl),0
        pop hl
        ret
jy1:    add a,(hl)
        cp 7
        jr c,jy3
        ld (hl),7
        pop hl
        ret
jy3:    ld (hl),a
        res 4,b
        pop hl
        ret
; tasti e joystick -> C: 7 destra 6 giu' 5 su 4 sinistra 0 gas 1 freno
leggi:  ld a,(0FBE5h)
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
fi0:    di
        ld a,15               ; joystick della porta 1
        out (0A0h),a
        in a,(0A2h)
        and 80h
        or 0Fh
        out (0A1h),a
        ld a,14
        out (0A0h),a
        in a,(0A2h)
        ei
        cpl
        ld b,a                ; 0 su 1 giu' 2 sinistra 3 destra 4 A 5 B
        bit 2,b
        jr z,fi1
        set 4,c
fi1:    bit 3,b
        jr z,fi2
        set 7,c
fi2:    call joya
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
        ret z
        set 6,c
        ret
