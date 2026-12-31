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
NTV     equ 25
HUDB    equ 247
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
        push af
        call cxset
        pop af
        dec a
        add a,a
        add a,a
        add a,a
        add a,BTAP
        ld (TSB),a
        ld hl,PALT
        ld de,PCUR
        ld bc,32
        ldir
        ld hl,0
        ld (TUT),hl
        ld a,l
        ld (TUV),a
        ld hl,7*256+8
        ld (TPF),hl
        ld a,1
        ld (TRA),a
        ld a,(TNX)
        ld (LIBT),a
        ld hl,8012h
        jp zz
; colori: un gradino verso quelli nuovi
tcol:   ld hl,PCUR
        ld de,PALT
        ld b,32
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
        ld (7000h),a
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
; B mezzi pezzi col cielo in vista (SCREEN 12); un giro su otto invece un gradino di colore
tuc:    ld a,(TRA)
        dec a
        ret nz
        ld hl,(TUT)
        ld a,h
        or a
        jr nz,tuc1
        ld a,l
        cp 46                 ; le tabelle in RAM le copia solo il quadro B: qui il tempo e' poco
        ret c
tuc1:   ld a,(TPN)
        or a
        jr z,tut
        ld hl,TPF
        dec (hl)
        jr nz,tut
        ld (hl),7
        dec a
        ld (TPN),a
        jp tcol
; con le auto in vista due pezzi in meno
tuta:   ld a,(OC+1)
        ld hl,OC+7
        and (hl)
        rlca
        jr c,tut
        ld b,1
        jr tut
; questi solo quando i disegni sono finiti
tuv2:   ld a,(TUV)
        cp NTV+1
        ret c
tut:    ld a,(TRA)
        dec a
        ret nz
        ld a,(CRA)
        or a
        ret nz
tut1:   push bc
        call tuno
        pop bc
        djnz tut1
        ret
NTU     equ 2*(23+168+8+18+8+60)
tuno:   ld hl,(TUT)
        ld de,NTU
        or a
        sbc hl,de
        add hl,de
        jr c,tu_1
        ld a,(TUV)            ; finito tutto?
        cp NTV
        ret c
        ld a,(TPN)
        or a
        ret nz
        ld a,2
        ld (TRA),a
        jp ckini
tu_1:   push hl
        inc hl
        ld (TUT),hl
        pop hl
        srl h
        rr l                  ; L = pezzo, riporto = seconda meta'
        ld a,0
        rra
        ld (TMZ),a            ; 0 o 128
        ld a,h
        or a
        ld a,l
        jr z,cx_0
        add a,31              ; pezzi da 256 in su: cielo alto
        jp cxpo
cx_0:
        cp 23
        jr nc,tu_2
        ld b,a
        ld a,(TSB)            ; tabelle in RAM
        add a,7
        ld (7000h),a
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
        cp 168
        jr nc,tu_4
        srl a                 ; cielo: riga e pagina
        ld l,a
        ld h,0
        ld a,h
        rla
        ld de,ORD
        add hl,de
        ld e,(hl)
        or a
        ld a,e
        ld c,0
        jr z,tu_3
        add a,84
        ld c,4
tu_3:   ld d,a
        ld a,e
        add a,10h+SHY
        ld b,a                ; indirizzo video (alto)
        ld a,d
tu_3b:  ld d,a                ; A = pagina nel pacco
        rlca
        rlca
        rlca
        and 7
        ld e,a
        ld a,(TSB)
        add a,e
        ld (7000h),a
        ld a,d
        and 31
        or 80h
        ld h,a
        ld d,b
tu_3c:  ld a,(TMZ)
        ld l,a
        ld e,a
        call vset             ; non tocca HL
        ld c,98h
        ld a,8
tu_3d:
        rept 16
        outi
        endm
        dec a
        jr nz,tu_3d
        ret
tu_4:   cp 176                ; disegni di sopra
        jr nc,tu_5
        ld c,0
        ld d,a
        add a,0E0h-168
        ld b,a
        ld a,d
        jr tu_3b
tu_5:   cp 194                ; seconda tabella di sopra, e la riga 13 dell'altra pagina
        jr nc,tu_7
        sub 176               ; fascia del punteggio, senza toccare le cifre; 16 e 17 = righe 14 e 15 dell'altra pagina
        ld c,0
        cp 16
        jr c,tu_5b
        ld c,4
        sub 2
tu_5b:  ld d,a
        ld a,(TNX)
        dec a
        srl a
        push af
        add a,HUDB
        ld (7000h),a
        pop af
        ld a,d
        jr nc,tu_6
        add a,10h
tu_6:   or 80h
        ld h,a
        ld a,d
        cp 13
        jr nz,tu_6b
        bit 2,c
        jr nz,tu_3c
tu_6b:  cp 2
        jr c,tu_3c
        cp 14
        jr nc,tu_8
        ld ix,TSEG
        ld c,3
        ld a,(TMZ)
        or a
        jr z,tu_9
        ld ix,TSEG+6
        dec c
tu_9:   ld a,(ix+0)
        ld l,a
        ld e,a
        ld b,(ix+1)
        inc ix
        inc ix
        push bc
        ld c,0
        call vset
        ld c,98h
        otir
        pop bc
        dec c
        jr nz,tu_9
        ret
tu_7:   sub 194
        cp 8
        jr c,cx_9
        sub 8
        jp cxpo
cx_9:   ld b,a
        ld c,0
        ld a,b
        add a,0E8h
        ld b,a
        sub 0E8h-168
        jp tu_3b
tu_8:   cp 15
        jp nz,tu_3c
        ld a,c
        cp 4
        jp nz,tu_3c
        ld a,(TMZ)
        or a
        jp z,tu_3c
        push hl
        ld a,(TSB)            ; adesso le cifre col fondo nuovo
        ld (SBK),a
        call cifz
        pop hl
        jp tu_3c
TMZ     equ TR+44
CXI     equ 0EB9Eh
CXB     equ 0E5A0h            ; indirizzi delle 22 pagine di cielo alto di questa tappa
cxset:  ld b,a                ; copia in RAM gli indirizzi della tappa
        ld a,XTB
        ld (7000h),a
        ld hl,XTI-44
        ld de,44
cxs1:   add hl,de
        djnz cxs1
        ld de,CXB
        ld bc,44
        ldir
        ret
cxpo:   ld hl,ORX             ; nel cambio di tappa: righe sparse
        add a,l
        ld l,a
        jr nc,cxpq
        inc h
cxpq:   ld a,(hl)
        jr cxp
ORX:    db 0,23,46,9,32,55,18,41,4,27,50,13,36,59,22,45,8,31,54,17,40,3,26,49,12,35,58,21,44,7,30,53,16,39,2,25,48,11,34,57,20,43,6,29,52,15,38,1,24,47,10,33,56,19,42,5,28,51,14,37
; A = pagina 0-59 (30 righe, poi le altre 256 colonne), TMZ = meta'
cxp:    ld c,0
        cp 30
        jr c,cxp1
        sub 30
        ld c,4
cxp1:   ld l,a
        add a,10h
        ld b,a
        ld a,l
        sub 4                 ; le prime 5 e le ultime 5 righe sono piene
        jr c,cxp2
        jr z,cxp2
        cp 21
        jr c,cxp3
cxp2:   ld a,l
        cp 15
        ld a,0
        jr c,cxp3
        ld a,21
cxp3:   add a,a
        ld l,a
        ld h,0
        ld de,CXB
        add hl,de
        ld a,(hl)
        ld (7000h),a
        inc hl
        ld h,(hl)
        ld d,b
        jp tu_3c
TSEG:   db 0,48, 64,24, 96,4, 140,60, 224,32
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
        call setl
        call ckfin
        jp piutem
ORD:
        db 0,8,16,24,32,40,48,56,64,72,80,4,12,20,28,36
        db 44,52,60,68,76,2,10,18,26,34,42,50,58,66,74,82
        db 6,14,22,30,38,46,54,62,70,78,1,9,17,25,33,41
        db 49,57,65,73,81,5,13,21,29,37,45,53,61,69,77,3
        db 11,19,27,35,43,51,59,67,75,83,7,15,23,31,39,47
        db 55,63,71,79
TVT:
        db 5
        dw 37152,61728
        db 0,224,0
        db 5
        dw 37376,61952
        db 0,224,0
        db 5
        dw 37600,62176
        db 0,160,0
        db 5
        dw 39200,63776
        db 0,224,0
        db 5
        dw 39424,64000
        db 0,224,0
        db 5
        dw 39648,64224
        db 0,160,0
        db 6
        dw 33056,61728
        db 4,224,0
        db 6
        dw 33280,61952
        db 4,224,0
        db 6
        dw 33504,62176
        db 4,160,0
        db 6
        dw 35104,63776
        db 4,224,0
        db 6
        dw 35328,64000
        db 4,224,0
        db 6
        dw 35552,64224
        db 4,160,0
        db 6
        dw 37152,31008
        db 0,224,0
        db 6
        dw 37376,31232
        db 0,224,0
        db 6
        dw 37600,31456
        db 0,160,0
        db 6
        dw 39200,33056
        db 0,224,0
        db 6
        dw 39424,33280
        db 0,224,0
        db 6
        dw 39648,33504
        db 0,224,0
        db 6
        dw 39872,33728
        db 0,224,0
        db 6
        dw 40096,33952
        db 0,224,0
        db 6
        dw 39200,33056
        db 4,224,0
        db 6
        dw 39424,33280
        db 4,224,0
        db 6
        dw 39648,33504
        db 4,224,0
        db 6
        dw 39872,33728
        db 4,224,0
        db 6
        dw 40096,33952
        db 4,224,0
