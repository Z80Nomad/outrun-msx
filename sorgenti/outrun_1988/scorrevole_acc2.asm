FRIC    equ 7760h
; accelerazioni per l'Out Run originale (MSX2): stessi risultati, meno tempo
SBAS    equ 0EA00h            ; tabella in uso
SPOS    equ 0EA02h            ; voce da cui ripartire
RIP     equ 0EA04h            ; tabella dei nomi: ancora da mandare
RIC     equ 0EA05h
FPO     equ 0EA06h            ; posa della Ferrari gia' pronta
FRI     equ 0EA07h            ; quante pagine la devono ancora ricevere
FCO     equ 0EA08h
        org 9EC4h
; oggetti a bordo strada (era 877Ch): DE = posizione, HL = inizio tabella. Si riparte dall'ultima voce trovata
cerca:  ld bc,(SBAS)
        ld a,l
        cp c
        jr nz,ce0
        ld a,h
        cp b
        jr nz,ce0
        ld hl,(SPOS)
ce1:    ld a,(hl)             ; indietro finche' la voce non e' prima di DE, o e' la prima
        sub e
        inc hl
        ld a,(hl)
        dec hl
        sbc a,d
        jr c,ce2
        ld a,l
        cp c
        jr nz,ce1b
        ld a,h
        cp b
        jr z,ce2
ce1b:   ld a,l
        sub 5
        ld l,a
        jr nc,ce1
        dec h
        jr ce1
ce0:    ld (SBAS),hl
        ld (SPOS),hl
ce2:    ld c,(hl)
        inc hl
        ld b,(hl)
        inc hl
        ex de,hl
        push hl
        or a
        sbc hl,bc
        jp z,879Bh
        jp c,8793h
        ld (0C03Dh),hl
        pop hl
        ex de,hl
        dec hl
        dec hl
        ld (SPOS),hl
        ld bc,5
        add hl,bc
        jr ce2
; BC byte da HL alla porta video C (era OTIR), 16 alla volta
manda:  ld a,b
        cp 16
        jr nc,maL
        ld a,c
        and 0F0h
        or b
        rrca
        rrca
        rrca
        rrca
        ld d,c
        ld e,a
        ld a,(7)
        ld c,a
        ld a,e
        or a
        jr z,ma3
ma2:
        rept 16
        outi
        endm
        dec a
        jp nz,ma2
ma3:    ld a,d
        and 15
        jr z,ma6
        ld b,a
        otir
ma6:    pop hl
        pop de
        pop bc
        pop af
        ret
maL:    ld d,b                ; pacchi grandi: come prima
        ld b,c
        ld a,(7)
        ld c,a
        ld a,b
        or a
        jr z,maL2
        otir
maL2:   ld b,0
        otir
        dec d
        jr nz,maL2
        jr ma6
; 790Bh: la tabella dei nomi si rimandava a ogni giro, anche uguale
nomi:   ld hl,RIP
        ld a,(hl)
        or a
        jr nz,no1
        inc hl
        inc (hl)
        ld a,(hl)
        and 15
        jp nz,791Eh
        jr no2
no1:    dec (hl)
no2:    xor a
        ld hl,3900h
        jp 790Fh
cambia: ld (0C819h),a         ; 78F0h: nomi cambiati
        ld a,2
        ld (RIP),a
        jp 78F3h
;--- Ferrari: si scompatta solo se cambia posa (o ogni 16 giri). A = posa+1
posa:   ld hl,FCO
        inc (hl)
        ld b,a
        ld a,(hl)
        and 15
        ld hl,FPO
        ld a,b
        jr z,po1
        cp (hl)
        ret z                 ; gia' pronta: si torna al giro
po1:    ld (hl),a
        inc hl
        ld (hl),2
        call 731Ah
        jp 850Fh
; disegni da mandare: A = pagina. Se la Ferrari non e' cambiata si parte dopo di lei
blo1:   ld c,a
        ld de,0C417h
        ld hl,0C5B7h
        call FRIC
        jr nz,bl1
        ex de,hl
bl1:    ld a,c
        ld hl,(0C82Bh)
        or a
        sbc hl,de
        ld b,h
        ld c,l
        ld hl,1800h-0C417h
        add hl,de
        or h
        ld h,a
        jp 780Eh
blo2:   ld c,a
        ld de,0C197h
        ld hl,0C267h
        call FRIC
        jr nz,bl2
        ex de,hl
bl2:    ld a,c
        ld hl,(0C82Dh)
        or a
        sbc hl,de
        ld b,h
        ld c,l
        ld hl,1C00h-0C197h
        add hl,de
        or h
        ld h,a
        jp 7824h
blo3:   ld e,a
        call FRIC
        jp z,786Ch
        dec a
        ld (FRI),a
        ld a,e
        ld de,0C197h
        jp 7860h
FINE:
