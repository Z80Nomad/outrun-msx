; ---- semaforo della partenza (solo tappa 1): due disegni nei posti 62 e 63 della tabella di sopra
SEM     equ W+29              ; giri di guida passati, 0 = spento
VERDE   equ 75
BARC    equ 2                 ; banco dell'arco di partenza: disegni e colori; in quello dopo gli elenchi, un quadro ogni 2 passi
NCKL    equ 8                 ; tavole di sotto
NSU     equ 6                 ; pezzi di sopra da caricare, e da rimettere
NSR     equ 0
ARCF    equ 0EBE7h            ; 1 = l'arco c'e'
semdis: ld a,BARC
        ld (7000h),a
        outr 0Eh,0            ; come SCREEN 12: li' gli indirizzi sono intrecciati
        ld b,80               ; il cambio di modo non e' immediato
        djnz $
        ld hl,8000h
        call ckdis
        ld b,20
        djnz $
        outr 6,0
        ld b,NCKL             ; i pali da vicino, nei disegni di sotto di ogni posa
sd1:    push bc
        ld a,NCKL
        sub b
        call ckgiu
        pop bc
        djnz sd1
        ld hl,8300h
        ld de,GRAM
        ld bc,320             ; i colori
        ldir
        ld a,(LBK)
        ld (7000h),a
        ld a,1
        ld (SEM),a
        ld (ARCF),a
        ret
ckdis:
        if NSU>3
        push hl
        ld de,CSOPA+800h
        call ckdi1
        pop hl
        endif
        ld de,CSOPA           ; HL = 9 disegni: posti 38-44 e 62-63 di sopra
ckdi1:  push de
        ld c,CSOPC
        call vset
        ld bc,0E098h
        otir
        pop de
        inc d
        inc d
        inc d
        ld c,CSOPC
        call vset
        ld bc,4098h
        otir
        ret
; un giro in piu'; riporto = ancora rosso
sempas: ld hl,SEM
        ld a,(hl)
        or a
        ret z
        inc a
        cp VERDE+45
        jr c,sm1
        xor a
sm1:    ld (hl),a
semros: ld a,(SEM)
        dec a
        cp VERDE-1
        ret
        include "cartello.asm"
