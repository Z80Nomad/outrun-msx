; cielo sfumato: il colore 0 cambia a 5 righe (interruzione di riga). Questo pezzo sta in RAM, dopo la copia all'avvio
RITA    equ 16
GR      equ 0F7ECh            ; >0 = sfumatura accesa (la rinnova il giro di gioco)
PTR     equ 0F7EDh
B0      equ 0F7EFh            ; colore 0 voluto dal gioco (RB, G) + riga che non viene mai
BD      equ 0F7F2h            ; colore per cui e' fatta la tabella
TAB     equ 0F7F4h            ; 7 fasce: RB, G, riga della prossima
        org 0F87Fh
; dal gancio H.KEYI
SK:     ld a,1
        call R15
        in a,(99h)
        rrca
        push af
        xor a
        call R15
        pop af
        ret nc
        ld a,(GR)
        or a
        ret z
        ld hl,(PTR)
UNA:    push hl
        ld c,(hl)
        inc hl
        ld d,(hl)
        inc hl
        ld e,(hl)
        inc hl
        ld (PTR),hl
        pop hl
        xor a
        out (99h),a
        ld a,90h
        out (99h),a
        ld a,e                ; in cima e in fondo non si vede: subito
        cp 30
        jr z,UN3
        dec hl                ; tre righe piu' giu', cosi' anche se si arriva tardi il punto e' sempre quello
        ld a,(hl)
        add a,3
        out (99h),a
        ld a,93h
        out (99h),a
        ld a,1
        call R15
        ld b,20
UN1:    in a,(99h)
        rrca
        jr c,UN2
        djnz UN1
UN2:    ld b,RITA             ; e una riga dopo, nel ritorno: il cambio cade fuori dallo schermo
        djnz $
UN3:    ld a,c
        out (9Ah),a
        ld a,d
        out (9Ah),a
        xor a
        call R15
        ld a,e
        out (99h),a
        ld a,93h
        out (99h),a
        ret
R15:    out (99h),a
        ld a,8Fh
        out (99h),a
        ret
; inizio quadro
QUA:    ld a,(GR)
        or a
        ret z
        ld a,(0C0BFh)         ; finche' si e' in corsa resta accesa, anche se il gioco si ferma a caricare
        or a
        ld a,0
        jr nz,QU1
        ld a,(0E7B8h)
QU1:    ld (GR),a
        or a
        ld hl,TAB
        jr nz,UNA
        ld hl,B0
        jr UNA
; al posto di 41BBh (D = colore, A = RB, E = G)
PAL:    push af
        push bc
        ld b,a
        inc d
        dec d
        jr nz,PA1
        ld (B0),a
        ld a,e
        ld (B0+1),a
        ld a,(GR)             ; con la sfumatura accesa ci pensa il quadro
        or a
        jr nz,PA2
PA1:    ld a,b
        ld bc,(0E7B6h)
        jp 41C1h
PA2:    pop bc
        pop af
        ret
RFINE:
