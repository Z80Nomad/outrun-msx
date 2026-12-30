; Out Run per MSX1 - 15 tappe. SCREEN 2, ROM ASCII8
; ogni riga della strada e' fatta di caratteri gia' disegnati, scelti per pendenza e posizione; due copie, si scambiano coi registri 2 e 5
V     equ 0E100h
BUF   equ V        ; copia dove si disegna
PRONTO equ V+1     ; 1 = scambiare al prossimo ritorno
TICK  equ V+2      ; ritorni verticali
TULT  equ V+3      ; TICK all'ultimo scambio
RIG   equ V+4
KAR   equ V+5      ; prossimo carattere libero
TERZO equ V+6      ; pagina dei disegni (8 o 16)
BASE  equ V+7
CODA  equ V+8      ; riempimento a destra
NLS   equ V+9
VEL   equ V+10
LAT   equ V+12
CUR   equ V+14
MARCIA equ V+15
POS   equ V+16
POSO  equ V+18
PRO   equ V+20
SKN   equ V+22
CONT  equ V+24
TAS   equ V+25
SGO   equ V+26
POSA  equ V+27
POSAV equ V+28
GIRC  equ V+29
TIMU  equ V+30     ; unita', poi decine
TIMD  equ V+31
FASE  equ V+32     ; puntatore STR
TR    equ V+34     ; JP routine
KAR0  equ V+37
NLEN  equ V+38
FERMO equ V+39
FASB  equ V+144
LESTO equ V+146
AUTO  equ V+148    ; 2 auto: distanza x16 (2), corsia, colore
XO    equ V+156
YO    equ V+158
COLA  equ V+159
NOG   equ V+160
URT   equ V+161
SEME  equ V+162
MXP   equ V+163
DDIS  equ V+164
VB    equ V+166    ; 1 = appena iniziato il ritorno verticale
B78   equ V+167    ; banco in vista a A000h
MBA   equ V+168    ; musica: posto (3), ritornello (3), fine (3)
MPA   equ V+169
MLB   equ V+171
MLP   equ V+172
MFB   equ V+174
MFP   equ V+175
MCN   equ V+177
MET   equ V+178    ; meta' del pezzo
C50   equ V+179    ; a 50 Hz: ogni 5 quadri se ne suona uno in piu'
STP   equ V+180
TFR   equ V+181
LPOS  equ V+182
PASSI equ V+40
SCHEDA equ V+41
DISP  equ V+42
QUADRI equ V+44    ; quadri disegnati
LST   equ V+64     ; x,n,basso,riempi (4 per 6)
PAG   equ V+90     ; pagina dei dati
RIE   equ V+91
PEZZO equ V+92
POSAC equ V+93
COPF  equ V+94     ; copia della Ferrari in vista
SKV   equ V+140    ; orizzonte gia' scritto, per copia
NOM   equ V+96     ; x,n
RUN   equ V+112    ; origine, punti; poi 0
ROAD  equ 0
SATB  equ 0E200h
X     equ 0E300h
NODI  equ X          ; 13 bordi delle 12 righe (da 2 sopra l'orizzonte)
NODL  equ X+16       ; al bivio: strada di sinistra e di destra
NODR  equ X+32
K     equ X+48       ; orizzonte: righe in giu' (dosso) o in su (salita)
KT    equ X+49
KC    equ X+50
TAP   equ X+51       ; tappa 1-15
BST   equ X+52       ; suo banco
SCHB  equ X+53       ; banco dei colori della terra
TPT   equ X+54       ; tratto in corso
CURT  equ X+56       ; curva da raggiungere
RAMO  equ X+57       ; ultimo ramo preso: 0 sinistra 1 destra
STB   equ X+58       ; per copia: 0 normale 1 cielo vuoto 2 da svuotare 3 da ridisegnare
SKK   equ X+60       ; per copia: K disegnato
LPT   equ X+62       ; caricamento: elenco
LSR   equ X+64
LVR   equ X+66
LLE   equ X+68
LON   equ X+70       ; 1 = si carica
BIV   equ X+71       ; 0 no, 1 bivio in vista, 2 ramo scelto
EE    equ X+72       ; 0-32: la strada scelta torna dritta
ZFR   equ X+73       ; distanza della punta
BKC   equ X+75
BKP   equ X+76
PAGP  equ X+77
LEN   equ X+78
ZFO   equ X+80
OBJ   equ X+82
SPP   equ X+84
ARR   equ X+86       ; 1 = arrivo
WTP   equ X+88
WTQ   equ X+90
XAA   equ X+92
XBB   equ X+93
PZN   equ X+94
COLO_ equ X+95
ENDF  equ X+96
RDON  equ X+97
KEND  equ X+98
REL    equ X+100      ; base e record della strada di sinistra
RER    equ X+120
PZ    equ X+140      ; pezzi: x n origine lato riempi
NOMT  equ X+176
IMIN  equ X+99
ARI   equ X+176      ; riga del piede dell'arco vicino, 255 = nessuno
AOT   equ X+177      ; per copia: riga piu' alta sporcata (14 = nessuna)
ACO   equ X+179      ; 4 colonne: pilone sinistro, pilone destro
ARR0  equ X+183      ; riga
AHI   equ X+184      ; trave: prima riga, riga sotto
ALO   equ X+185
ACR   equ X+186      ; colonne della riga in corso
AMA   equ X+190
        org 4000h
        db "AB"
        dw INIZIO,0,0,0,0,0,0
INIZIO: di
        ld sp,0F000h
        in a,(0A8h)
        rrca
        rrca
        and 3
        ld c,a
        ld b,0
        ld hl,0FCC1h
        add hl,bc
        ld a,(hl)
        and 80h
        or c
        ld c,a
        inc hl
        inc hl
        inc hl
        inc hl
        ld a,(hl)
        and 0Ch
        or c
        ld h,80h
        call 24h
        ld a,1
        ld (6800h),a
        ld a,2
        ld (7000h),a
        ld (7800h),a
        ld a,(2Dh)
        cp 3
        ld a,80h
        call nc,180h
        xor a
        ld (0F3DBh),a
        ld hl,0101h
        ld (0F3EAh),hl
        ld a,2
        call 5Fh
        di
        ld a,(2Dh)            ; dall'MSX2 in su si passa a 60 Hz
        or a
        jr z,hz1
        ld b,9
        xor a
        call reg
hz1:
        call azzera
        ld a,0C3h
        ld (TR),a
        ld (0FD9Fh),a
        ld hl,gancio
        ld (0FDA0h),hl
        ld a,1
        ld (MUTO),a
        ld a,BMIS             ; classifica di partenza
        ld (7000h),a
        ld hl,CLAD
        ld de,CLA
        ld bc,112
        ldir
        ld a,2
        ld (B78),a
        call cersc
        xor a                 ; la prima canzone suona gia' sul titolo
        call brano
        xor a
        ld (MUTO),a
        jp titolo
SALVA   equ 0E6E0h
azzera: ld hl,V
        ld de,V+1
        ld bc,1023
        ld (hl),0
        ldir
        ret
gioco:  di
        ld sp,0F000h
        call zitto            ; mentre carica
        ld hl,MBA             ; si salvano la canzone e il punto dove e' arrivata: la musica non riparte
        ld de,SALVA
        ld bc,12
        ldir
        ld a,(SCEL)
        push af
        call azzera
        pop af
        ld (SCEL),a
        ld a,1
        ld (MUTO),a
        ld a,0C3h
        ld (TR),a
        ld a,0A2h             ; schermo spento
        ld b,1
        call reg
        ld a,1
        ld b,7
        call reg
        ; disegni fissi (banco 40)
        ld a,BINI
        ld (7000h),a
        ld hl,ALTP
        ld de,0
        ld bc,ALTN*8
        call manda
        ld hl,ALTC
        ld de,2000h
        ld bc,ALTN*8
        call manda
        ld hl,FXP             ; scritte e semaforo
        ld de,160*8
        ld bc,FXN
        call manda
        ld hl,FXC
        ld de,2000h+160*8
        ld bc,FXN
        call manda
        ld d,8h               ; carattere 0 = asfalto, 1-16 = sabbia (disegno vuoto)
        call vuoti
        ld d,10h
        call vuoti
        ld de,2800h
        call asf
        ld de,3000h
        call asf
        ld hl,700*16
        ld (AUTO),hl
        ld hl,1210*16
        ld (AUTO+4),hl
        ld a,4
        ld (AUTO+3),a
        ld a,15
        ld (AUTO+7),a
        ld a,1
        ld (AUTO+6),a
        ld a,0D0h
        ld (SATB),a
        ld de,1800h
        call nomi
        ld de,1C00h
        call nomi
        ld de,1B00h
        ld a,0D0h
        call sprv
        ld de,1F00h
        call sprv
        ld a,2
        ld (POSA),a
        ld a,0FFh
        ld (POSAV),a
        ld a,2
        ld (B78),a
        call prima
        ld a,1
        ld (SEM),a
        ld (MSG),a
        ld hl,SALVA
        ld de,MBA
        ld bc,12
        ldir
        ld hl,0FD9Fh
        ld (hl),0C3h
        ld hl,gancio
        ld (0FDA0h),hl
        call tutta            ; prima tappa: si carica tutta subito
        xor a
        ld (BUF),a
        call prepara
        ld b,5
in4:    push bc
        call ferrari
        pop bc
        djnz in4
        ld b,6                ; le due copie, col cruscotto gia' tutto scritto
in5:    push bc
        ld a,b
        dec a
        ld (QUADRI),a
        and 1
        ld (BUF),a
        call quadro
        pop bc
        djnz in5
        ld a,0E2h
        ld b,1
        call reg
        ld a,(TICK)
        ld (TULT),a
        xor a
        ld (MUTO),a
        ei
; ---------------- giro principale
GIRO:   ld a,(LESTO)
        ld (VB),a
        call quadro
FINEQ:  ld a,1                ; pronto: si scambia al ritorno verticale, mai prima di 2 dal precedente
        ld (PRONTO),a
        ld a,(DISP)           ; ritorni passati nell'ultimo quadro -> passi di gioco (uno ogni due)
        inc a
        srl a
        jr nz,gi0
        inc a
gi0:    cp 5
        jr c,gi4
        ld a,4
gi4:    push af               ; intanto si prepara il prossimo
        ld a,(SEM)
        or a
        jr z,gi4a
        inc a
        ld (SEM),a
        cp 75                 ; verde: via
        jr c,gi4b
        cp 105
        jr c,gi4a
        xor a
        ld (SEM),a
        ld (MSG),a
        ld hl,303h
        ld (STB),hl
gi4a:
        call avanza
        call avanza
gi4c:   call corsa
        call fisica
        call ostacoli
        call traffico
        ld hl,TFR
        dec (hl)
        call z,tempo
        call punti
        call fincor
        ld b,1                ; a 50 Hz: ogni 5 passi se ne fa uno in piu' (sterzo, traffico, tempo), senza avanzare
        call vb
        jr z,gi4c
gi4b:   pop af
        dec a
        jr nz,gi4
        call suoni
        call prepara
gi2:    ld hl,(QUADRI)
        inc hl
        ld (QUADRI),hl
        ld a,(PRONTO)
        ld (LESTO),a          ; 1 = si arriva in tempo: subito dopo il ritorno si puo' scrivere veloce
        or a
        jr z,gi5
gi3:    ld a,(PRONTO)
        or a
        jr nz,gi3
gi5:    ld a,(BUF)
        xor 1
        ld (BUF),a
        jp GIRO

gancio: push af
        push hl
        push bc
        call ganc
        pop bc
        pop hl
        pop af
        ret
ganc:   push de
        ld a,(MUTO)
        or a
        call z,suona
        pop de
        ld a,1
        ld (VB),a
        xor a                 ; il BIOS non legga la tastiera: la leggiamo noi
        ld (0F3F6h),a
        ld hl,TICK
        inc (hl)
        ld a,(PRONTO)
        or a
        ret z
        ld a,(TULT)
        ld b,a
        ld a,(TICK)
        sub b
        cp 2
        ret c
        ld (DISP),a
        ld a,(TICK)
        ld (TULT),a
        xor a
        ld (PRONTO),a
        ld a,(BUF)
        add a,6
        out (99h),a
        ld a,82h
        out (99h),a
        ld a,(BUF)
        rlca
        rlca
        rlca
        add a,36h
        out (99h),a
        ld a,85h
        out (99h),a
        ret

reg:    out (99h),a
        ld a,b
        or 80h
        out (99h),a
        ret
dove:   ; DE = indirizzo in VRAM, scrittura
        di
        ld a,e
        out (99h),a
        ld a,d
        or 40h
        out (99h),a
        ei
        ret
manda:  call dove
ma1:    ld a,(hl)
        out (98h),a
        inc hl
        dec bc
        ld a,b
        or c
        jr nz,ma1
        ret
vuoti:  ld e,0
        call dove
        ld bc,400
vu1:    xor a
        out (98h),a
        dec bc
        ld a,b
        or c
        jr nz,vu1
        ret
asf:    call dove
        ld b,8
as1:    ld a,0EEh
        out (98h),a
        nop
        djnz as1
        ret
nomi:   ld hl,NOMI            ; cruscotto, il resto asfalto
        ld bc,64
        call manda
        ld bc,704
no1:    xor a
        out (98h),a
        dec bc
        ld a,b
        or c
        jr nz,no1
        ret
sprv:   push af
        call dove
        pop af
        out (98h),a
        ret

avanza: ld hl,(PRO)
        ld de,(VEL)
        add hl,de
        ld de,(VX)            ; a 50 Hz: un quinto in piu', cosi' si va forte come a 60
        add hl,de
        ld a,h
        ld h,0
        ld (PRO),hl
        ld c,a
        ld b,0
        ld hl,(POS)
        add hl,bc
        ld (POS),hl
        ret

; ---------------- schermate
spegni: xor a                 ; nessuno scambio in sospeso
        ld (PRONTO),a
        ld a,0A2h
        ld b,1
        call reg
        xor a                 ; niente gomme e botte rimaste accese; la musica va avanti
        ld (SGO),a
        ld (URT),a
        ld a,6
        ld b,2
        call reg
        ld a,36h
        ld b,5
        call reg
        ld de,1B00h
        ld a,0D0h
        call sprv
        ld de,1800h           ; nomi 0-255 tre volte
        call dove
        ld bc,300h
sp2:    ld a,c
        neg
        out (98h),a
        dec bc
        ld a,b
        or c
        jr nz,sp2
        ret
quadr:  ; A = banco dei disegni, il successivo ha i colori
        ld (7000h),a
        push af
        ld hl,8000h
        ld de,0
        ld bc,1800h
        call manda
        pop af
        inc a
        ld (7000h),a
        ld hl,8000h
        ld de,2000h
        ld bc,1800h
        jp manda
accendi: ld a,0E2h
        ld b,1
        jp reg
lascia: ei                    ; aspetta che si lasci tutto, per un quarto di secondo: i pulsanti veri rimbalzano
        ld a,(TICK)
        ld (LASC),a
la_1:   call leggi
        ld a,c
        and 91h
        jr nz,lascia
        ld a,(TICK)
        ld hl,LASC
        sub (hl)
        cp 15
        jr c,la_1
        ret
titolo: di
        ld sp,0F000h
        call spegni
        ld a,BSCH
        call quadr
        call accendi
        ei
        call lascia
        ld hl,900             ; dopo un po' si vede la classifica
        call attesa
        jr nz,ti2
        ld a,255
        ld (POSTO),a
        call mostrcl
        jr titolo
ti2:
        ; scelta della musica
        call spegni
        ld a,BSCH+2
        call quadr
        call mostrac
        call accendi
        ld a,(SCEL)
        call brano
        xor a
        ld (MUTO),a
        call lascia
mu1:    in a,(0AAh)           ; anche i tasti 1 2 3
        and 0F0h
        out (0AAh),a
        in a,(0A9h)
        cpl
        and 0Eh
        jr z,mu1b
        rrca                  ; 1 -> 0, 2 -> 1, 3 -> 2
        cp 3
        jr c,mu1a
        ld a,2
        jr mu1c
mu1a:   dec a
mu1c:   ld b,a
        ld a,(SCEL)
        cp b
        ld a,b
        jr nz,mu3
mu1b:   ld b,0
        call vb
        call leggi
        bit 0,c
        jr nz,mu4
        ld a,(SCEL)
        ld b,a
        bit 7,c
        jr z,mu2
        inc a
        cp 3
        jr c,mu3
        xor a
        jr mu3
mu2:    bit 4,c
        jr z,mu1
        dec a
        jp p,mu3
        ld a,2
mu3:    ld (SCEL),a
        push af
        call mostrac
        pop af
        call brano
        call lascia
        jr mu1
mu4:    ld a,(SCEL)           ; si parte dall'inizio della canzone
        call brano
        call lascia
        xor a                 ; la griglia di partenza
        ld hl,150
        call cinema
        jp gioco
; nome della canzone e tasto acceso
VX      equ 0EC76h
; velocita' a 50 Hz (velo_ in mus.asm). B = 0 tasto V, 1 un passo di gioco (Z = fanne un altro), 2 scritta
vb:     di
        ld a,BMUS
        ld (6800h),a
        call 600Ch
        call su_fin
        ei
        ret
mostrac: ld b,2
        call vb
        ld a,BSCH+2
        ld (7000h),a
        ld de,9*256+56        ; riga 9, punto 56
        call msc
        ld a,BSCH+3
        ld (7000h),a
        ld de,2000h+9*256+56
        call msc
        ld c,0                ; i tre tasti
mt1:    ld a,14
mt2:    push af
        ld d,a
        ld a,c
        add a,a
        add a,a
        add a,a
        add a,c
        add a,3
        add a,a
        add a,a
        add a,a
        ld e,a
        ld a,d
        add a,80h
        ld h,a
        ld l,e
        ld a,d
        add a,20h
        ld d,a
        call dove
        ld b,64
mt3:    ld a,(SCEL)
        cp c
        ld a,(hl)
        jr nz,mt4
        ld e,a
        and 15
        cp 1
        ld a,e
        jr nz,mt4
        add a,7               ; sfondo rosso
mt4:    out (98h),a
        inc hl
        djnz mt3
        pop af
        inc a
        cp 18
        jr nz,mt2
        inc c
        ld a,c
        cp 3
        jr nz,mt1
        ret
msc:    ld a,(SCEL)
        ld hl,8000h+1800h
        ld bc,288
        or a
        jr z,ms2
ms1:    add hl,bc
        dec a
        jr nz,ms1
ms2:    ld bc,144
        push de
        call manda
        pop de
        inc d
        ld bc,144
        jp manda

; ---- urti contro quello che sta a bordo strada: testacoda fino a fermarsi
ostacoli: ld a,(CRA)
        or a
        jr nz,os5
        ld hl,(POS)
        ld de,48
        add hl,de
        add hl,hl
        ld e,h                ; casella accanto a noi (9 bit)
        ld d,0
        rl d
        ld a,(LOB)
        cp e
        ret z
        ld a,e
        ld (LOB),a
        ld a,(BST)
        ld (7000h),a
        ld hl,(OBJ)
        add hl,de
        ld b,(hl)
        ld a,b
        or a
        ret z
        ld a,(LON)
        ld c,a
        ld a,(BIV)
        or c
        ret nz
        ld a,(VEL+1)
        cp 2
        ret c
        ld a,(LAT+1)          ; siamo abbastanza fuori, e dalla sua parte?
        bit 7,a
        jr z,os1
        neg
        ld c,10h              ; a sinistra
        jr os2
os1:    ld c,20h
os2:    ld l,a                ; la fiancata tocca davvero? piloni a 104, piante a 110
        ld a,b
        and 7
        cp 6                  ; l'arco sta da tutte e due le parti
        ld a,l
        jr z,os2a
        cp 110
        ret c
        ld a,b
        and c
        ret z
        ld a,l
os2a:   cp 104
        ret c
        ld a,1
        ld (CRA),a
        ld (SPI),a
        ld a,15
        ld (URT),a
        ret
os5:    ld a,(LAT+1)          ; si torna piano verso l'asfalto
        bit 7,a
        jr nz,os6
        cp 81
        jr c,os7
        dec a
        jr os6b
os6:    cp 176
        jr nc,os7
        inc a
os6b:   ld (LAT+1),a
os7:    ld hl,(VEL)
        ld a,h
        or l
        jr z,os8
        ld a,5                ; gomme che stridono
        ld (SGO),a
os8:    ld a,(PEZZO)          ; la vista e' arrivata sullo schermo? avanti la prossima
        or a
        ret nz
        call vposa
        ld b,a
        ld a,(POSAV)
        cp b
        ret nz
        ld a,(SPI)
        ld c,a
        or a
        jr nz,os9
        ld a,h                ; di nuovo dritta: se e' ferma si riparte
        or l
        jr nz,os9
        ld (CRA),a
        ret
os9:    ld a,c
        inc a
        and 7
        ld (SPI),a
        ret
; ---- punteggio: a ogni passo le decine crescono con la velocita'
punti:  ld a,(ARR)
        or a
        ret nz
        ld a,(VEL+1)
        ld hl,PUN+5
pu1:    add a,(hl)            ; A = quanto aggiungere alla cifra HL
        ld (hl),a
pu2:    cp 10
        ret c
        sub 10
        ld (hl),a
        dec hl
        inc (hl)
        ld a,l
        cp PUN % 256 - 1
        ret z
        ld a,(hl)
        jr pu2
; ---- tempo finito e auto ferma: GAME OVER (o GOAL) e poi il titolo
fincor: ld a,(LON)
        or a
        ret nz
        ld hl,(TIMU)
        ld a,h
        or l
        ret nz
        ld a,(ARR)
        or a
        ld a,3
        jr nz,fi_1
        ld hl,(VEL)
        ld a,h
        or l
        ret nz
        ld a,2
fi_1:   ld (MSG),a
        ld hl,(VEL)
        ld a,h
        or l
        ret nz
        ld hl,FIN
        inc (hl)
        ld a,(ARR)
        or a
        ld a,(hl)
        jr z,fi_2
        cp 20                 ; arrivati: subito la festa
        jr fi_3
fi_2:   cp 120
fi_3:   ret c
        jp fine
; ---- scritte nel cielo
avviso: ld a,(MSG)
        or a
        ret z
        cp 2
        jr nc,avv5
        ld a,3                ; semaforo: tre luci
        ld hl,LUC
avv1:    push af
        push hl
        call rign13
        ld a,(SEM)
        ld b,0
        cp 5
        jr c,avv2
        inc b
        cp 30
        jr c,avv2
        inc b
        cp 75
        jr c,avv2
        ld b,4
avv2:    pop hl                ; B = luci accese: 1 rossa, 2 rossa e gialla, 4 verde
        ld a,b
        cp 1
        ld c,0
        ld d,0
        ld e,0
        jr c,avv3
        ld c,4
        jr z,avv3
        ld d,8
        cp 4
        jr nz,avv3
        ld c,0
        ld d,c
        ld e,12
avv3:    ld a,c
        call luce
        ld a,d
        call luce
        ld a,e
        call luce
        inc hl
        inc hl
        pop af
        inc a
        cp 5
        jr nz,avv1
        ret
luce:   push hl
        add a,l
        ld l,a
        jr nc,lu1
        inc h
lu1:    ld a,(hl)
        out (98h),a
        inc hl
        ld a,(hl)
        out (98h),a
        pop hl
        ret
rign13: ld c,13
        jr rignc
avv5:    ld hl,MGL
        ld de,4*256+14
        jr nz,avv6
        ld hl,MGO
        ld de,9*256+11
avv6:    ld a,4
        call avv7
        ld a,5
avv7:    push de
        push hl
        ld c,e
        call rignc
        pop hl
        pop de
        ld b,d
avv8:    ld a,(hl)
        out (98h),a
        inc hl
        djnz avv8
        ret
rignc:  ld l,a                ; riga A, colonna C
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        ld a,(BUF)
        add a,a
        add a,a
        add a,18h
        add a,h
        ld d,a
        ld a,l
        add a,c
        ld e,a
        jp dove

; ---------------- tappe
prima:  ld a,99               ; nessun arco disegnato prima
        ld (OAC+4),a
        ld (OAC+9),a
        ld a,1                ; si comincia (o si ricomincia) dalla tappa 1
        ld hl,0+7*256     ; 67 dell'originale + 3: il tempo in piu' arriva sotto lo striscione, non prima
        ld (TIMU),hl
        call tnt
        ld hl,0
        ld (VEL),hl
        ld (LAT),hl
        xor a
        ld (ARR),a
        ld (MARCIA),a
        ld (TPEN),a
        ld (USC),a
        ld a,41
        ld (TFR),a
        ret
tnt:    ld (TAP),a            ; A = tappa: indirizzi e misure
        push af
        call prof
        ld hl,PER-1
        ld a,b
        add a,l
        ld l,a
        pop af
        ld (hl),a             ; per il percorso a fine gara
        add a,BTAP-1
        ld (BST),a
        ld (7000h),a
        ld hl,(8000h)
        ld (LPT),hl
        ld hl,(8006h)
        ld (TPT),hl
        ld hl,(8008h)
        ld (OBJ),hl
        ld hl,(800Ah)
        ld (SPP),hl
        ld hl,(800Ch)
        ld (LEN),hl
        ld hl,(800Eh)
        ld (ZFO),hl
        ld a,(8010h)
        ld (SCHB),a
        ld hl,0
        ld (POS),hl
        xor a
        ld (BIV),a
        ld (LLE),a
        ld (LLE+1),a
        ld (K),a
        ld (KT),a
        ret
mostra: ld a,1                ; cielo vuoto, si carica a pezzi
        ld (LON),a
        ld hl,202h
        ld (STB),hl
        ret
tutta:  call mostra           ; schermo spento: carica tutto
tu1:    call carico
        ld a,(LON)
        or a
        jr nz,tu1
        ret
; un pezzo di disegni della tappa (128 byte al massimo)
carico: ld a,(LON)
        or a
        ret z
        ld a,(BST)
        ld (7000h),a
        ld hl,(LLE)
        ld a,h
        or l
        jr nz,ca1
        ld hl,(LPT)           ; prossima voce
        ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        ld a,d
        or e
        jr z,ca9
        ld (LVR),de
        ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        ld (LSR),de
        ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        ld (LLE),de
        ld (LPT),hl
        ex de,hl
ca1:    ld b,128
        ld a,h
        or a
        jr nz,ca2
        ld a,l
        cp b
        jr nc,ca2
        ld b,a
ca2:    ld e,b                ; resto
        ld d,0
        or a
        sbc hl,de
        ld (LLE),hl
        push de
        ld de,(LVR)
        call dove
        ld hl,(LSR)
        ld a,h
        ld c,a
        cp 0A0h               ; scritte degli striscioni: banco a parte
        jr c,ca2b
        res 5,h
        ld a,BTRA
        ld (7000h),a
ca2b:   ld a,c
        and 20h
        push af
        ld c,98h
ca3:    outi
        jr nz,ca3
        pop af
        or h
        ld h,a
        ld (LSR),hl
        pop de
        ld hl,(LVR)
        add hl,de
        ld (LVR),hl
        ret
ca9:    ld (LON),a
        ld hl,303h
        ld (STB),hl
        ret

; ---- a ogni passo: tratto (curva e dosso), bivio, fine tappa
corsa:  ld a,(BST)
        ld (7000h),a
        ld hl,(TPT)
co1:    ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        push hl
        ld hl,(POS)
        or a
        sbc hl,de
        pop hl
        jr c,co2
        inc hl                ; finito: il prossimo
        inc hl
        ld (TPT),hl
        jr co1
co2:    ld a,(hl)
        inc hl
        cp 127                ; curva d'uscita dal bivio: dalla parte del ramo
        jr nz,co3
        ld a,(RAMO)
        or a
        ld a,-24
        jr z,co2b
        ld a,24
co2b:   ld (USC),a
        jr co3b
co3:    ld b,a                ; finita davvero solo quando la strada e' di nuovo come il tratto
        ld a,(CUR)
        cp b
        ld a,b
        jr nz,co3b
        xor a
        ld (USC),a
        ld a,b
co3b:   ld (CURT),a
        ld a,(hl)
        ld (KT),a
        ld hl,KC              ; l'orizzonte si muove di una riga ogni 5 passi
        inc (hl)
        ld a,(hl)
        cp 5
        jr c,co5
        ld (hl),0
        ld a,(KT)
        ld b,a
        ld a,(K)
        cp b
        jr z,co5
        sub b
        ld a,(K)
        jp m,co4
        dec a
        dec a
co4:    inc a
        ld (K),a
co5:    ld hl,(ZFO)           ; bivio?
        ld a,h
        or l
        jr z,co7
        ld de,(POS)
        or a
        sbc hl,de
        ld (ZFR),hl
        ld a,(BIV)
        cp 2
        jr z,co6
        bit 7,h
        jr nz,co5b
        ld a,h
        cp 4
        jr nc,co7
        ld a,1
        ld (BIV),a
        ld de,40
        or a
        sbc hl,de
        jr nc,co7
co5b:   ld a,(LAT+1)          ; la punta e' qui: si va dalla parte dove si sta
        rlca
        ccf
        ld a,0
        rla
        ld (RAMO),a
        ld a,2
        ld (BIV),a
        ld a,32
        ld (EE),a
co6:    ld hl,EE
        ld a,(hl)
        or a
        jr z,co7
        dec (hl)
co7:    ld a,(TPEN)
        or a
        call nz,tpiu
        ld hl,(POS)
        ld de,(LEN)
        or a
        sbc hl,de
        ret c
        ld a,(TAP)
        cp 11
        jr nc,co9
        ld b,a                ; prossima: tappa + profondita' (+1 a destra)
        ld c,1
        cp 2
        jr c,co8
        inc c
        cp 4
        jr c,co8
        inc c
        cp 7
        jr c,co8
        inc c
co8:    ld a,(RAMO)
        add a,b
        add a,c
        call tnt
        call mostra
        ld a,(8011h)          ; il tempo in piu' arriva sotto lo striscione
        ld (TPEN),a
        ret
tpiu:   ld hl,(POS)
        ld bc,-1760
        add hl,bc
        ret nc
        ld b,a
        xor a
        ld (TPEN),a
        ld a,(TIMU)
        ld c,a
        ld a,(TIMD)
        ld d,a
        add a,a
        add a,a
        add a,d
        add a,a
        add a,c
        add a,b
        cp 100
        jr c,co8a
        ld a,99
co8a:   ld d,-1
co8b:   inc d
        sub 10
        jr nc,co8b
        add a,10
        ld (TIMU),a
        ld a,d
        ld (TIMD),a
        ret
co9:    ld a,(ARR)
        or a
        jr nz,co9a
        ld a,(TIMU)
        ld hl,PUN+2
        call pu1
        ld a,(TIMD)
        ld hl,PUN+1
        call pu1
co9a:   ld a,1                ; arrivo: ci si ferma
        ld (ARR),a
        ld hl,(LEN)
        ld (POS),hl
        ld hl,0
        ld (TIMU),hl
        ret
; ---------------- un quadro nella copia BUF
prepara: ld a,BINI
        ld (7000h),a
        call nodi
        ld a,(BIV)
        or a
        call nz,bivio
        call oggetti
        ld a,(POS)            ; fase delle strisce (32) -> tabella delle routine (24 byte a fase)
        rrca
        rrca
        and 31
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        ld d,h
        ld e,l
        add hl,hl
        add hl,de             ; x12
        push hl
        add hl,hl
        ld de,STR
        add hl,de
        ld (FASE),hl
        pop hl
        ld de,SBT
        add hl,de
        ld (FASB),hl
        ret

quadro: call satv
        call ferrari
        call orizz
        call arcalto
        call avviso
        call carico
        ld a,(K)              ; si parte dalla riga dell'orizzonte
        add a,2
        ld (RIG),a
        ld c,a
        ld b,0
        ld hl,(FASE)
        add hl,bc
        add hl,bc
        ld (FASE),hl
        ld hl,(FASB)
        add hl,bc
        ld (FASB),hl
        ld a,8
        ld (TERZO),a
        ld a,(BUF)
        or a
        ld a,DINA
        ld b,DINA+30
        jr z,qu1
        ld a,DINA+30
        ld b,DINA+60
qu1:    ld (KAR),a
        ld a,b
        ld (KEND),a
        ld a,(K)
        neg
        add a,2               ; righe nel terzo di mezzo
        jr z,qu5
        ld b,a
qu4:    push bc
        call rigax
        pop bc
        djnz qu4
qu5:    ld a,16
        ld (TERZO),a
        ld a,(BUF)
        or a
        ld a,17
        ld b,101
        jr z,qu2
        ld a,101
        ld b,185
qu2:    ld (KAR),a
        ld a,b
        ld (KEND),a
        ld b,8
qu3:    push bc
        call rigax
        pop bc
        djnz qu3
        call arcobas
        call fnomi
        jp cruscot
rigax:  ld a,(BIV)
        or a
        jp z,riga
        jp rigaf

; centro della strada (a passi di 2 punti) ai bordi delle 12 righe
nodi:   ld a,(CUR)
        add a,32
        ld l,a
        ld h,0
        ld d,h
        ld e,l
        add hl,hl
        add hl,de             ; x3
        add hl,hl
        add hl,hl
        add hl,de             ; x13
        add hl,hl
        ld de,CTAB
        add hl,de
        push hl
        ld hl,(LAT)           ; LAT*15/256
        ld a,l
        ld b,4
nd1:    sra h
        rra
        djnz nd1
        ld l,a                ; x16/256
        ld d,h
        ld b,4
nd1b:   sra d
        rra
        djnz nd1b
        ld e,a
        or a
        sbc hl,de             ; passo
        ld d,h
        ld e,l
        add hl,hl             ; due righe sopra l'orizzonte
        push hl
        ld hl,0
        or a
        sbc hl,de
        ex de,hl              ; DE = -passo
        pop hl
        pop ix
        ld iy,NODI
        ld b,13
nd2:    ld a,(ix+0)
        add a,l
        ld a,(ix+1)
        adc a,h
        ld (iy+0),a
        add hl,de
        inc ix
        inc ix
        inc iy
        djnz nd2
        ret
; ---- le due strade del bivio
bivio:  ld hl,(ZFR)           ; indice della tabella
        ld de,512
        add hl,de
        bit 7,h
        jr z,bi0
        xor a                 ; ormai lontano: strada sola
        ld (BIV),a
        ld hl,0
        ld (ZFO),hl
        ret
bi0:    ld a,h
        cp 6
        jr c,bi1
        ld hl,5FFh
bi1:    call biw
        ld (WTP),hl
        ld a,(BIV)
        dec a
        jr nz,bi3
        ld iy,NODI
        ld b,13
bi2:    ld a,(iy+0)           ; posti +64, senza segno: da -128 a 382 punti
        add a,64
        ld c,(hl)
        ld e,a
        sub c
        jr nc,bi2a
        xor a
bi2a:   ld (iy+16),a
        ld a,e
        add a,c
        jr nc,bi2b
        ld a,255
bi2b:   ld (iy+32),a
        inc hl
        inc iy
        djnz bi2
        ret
bi3:    ld hl,512+40          ; ramo scelto: la nostra strada si raddrizza piano
        call biw
        ld iy,NODI
        ld ix,(WTP)
        ld b,13
bi4:    push bc
        ld e,(hl)
        inc hl
        push hl
        ld d,0
        ld a,(EE)
        add a,a
        add a,a
        ld hl,0
        ld b,6
bi5:    add hl,hl             ; HL = E * EE
        add a,a
        jr nc,bi6
        add hl,de
bi6:    djnz bi5
        add hl,hl
        add hl,hl
        add hl,hl             ; /32
        ld e,h
        ld c,(ix+0)
        sla c
        jr nc,bi6a
        ld c,255
bi6a:   ld a,(iy+0)
        add a,64
        ld d,a
        ld a,(RAMO)
        or a
        ld a,d
        jr nz,bi7
        sub e
        jr nc,bi6b
        xor a
bi6b:   ld (iy+16),a
        add a,c
        jr nc,bi6c
        ld a,255
bi6c:   ld (iy+32),a
        jr bi8
bi7:    add a,e
        jr nc,bi7a
        ld a,255
bi7a:   ld (iy+32),a
        sub c
        jr nc,bi7b
        xor a
bi7b:   ld (iy+16),a
bi8:    inc iy
        inc ix
        pop hl
        pop bc
        djnz bi4
        ret
biw:    ld a,l                ; HL/16*13 + WT
        and 0F0h
        ld l,a
        srl h
        rr l
        srl h
        rr l
        ld d,h                ; x4
        ld e,l
        srl h
        rr l
        srl h
        rr l                  ; x1
        add hl,de
        ex de,hl
        add hl,hl             ; x8
        add hl,de
        ld de,WT
        add hl,de
        ret

; ---- una riga di caratteri della strada
; HL = nodi -> HL = pezzi del record, B = prima cella, C = quanti; banchi e pagine in memoria
trova:  ld a,(RIG)
        ld c,a
        ld b,0
        add hl,bc
        ld a,(hl)
        inc hl
        ld d,(hl)
        ld e,a                ; E = sopra, D = sotto
        ld hl,IXB
        add hl,bc
        ld a,(hl)
        ld (B78),a
        ld (7800h),a
        ld hl,IXT
        add hl,bc
        add hl,bc
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ld a,d
        sub e
trv2:   ld d,a                ; pendenza x64
        ld b,e
        ld a,e
        and 3
        add a,a
        add a,a
        add a,a
        add a,a
        ld c,a
        xor a
        sra d
        rra
        sra d
        rra
        or c
        ld e,a
        add hl,de
        ld a,b                ; il centro va da -64 a 191
        add a,64
        rrca
        rrca
        and 63
        sub 16
        ld b,a
        ld a,(SCHB)
        add a,(hl)
        ld (BKC),a
        inc hl
        ld a,(hl)
        ld (PAG),a
        inc hl
        ld a,(hl)
        ld c,a
        and 1Fh
        add a,BDIS
        ld (BKP),a
        ld a,c
        rlca
        rlca
        rlca
        and 7
        ld c,a
        inc hl
        ld a,(hl)
        ld (PAGP),a
        inc hl
        ret
riga:   ld hl,NODI
        call trova
        push hl
        ld hl,(FASB)
        ld a,(hl)
        inc hl
        ld (FASB),hl
        pop hl
        ld (SCHEDA),a
        ld (RIE),a
        ld de,NOM
        ld ix,RUN
        xor a
        ld (RUN+1),a
        ld (NLS),a
rs1:    ld a,(hl)             ; x
        inc hl
        add a,b
        cp 32
        jp nc,rslen
        ld (de),a
        inc e
        ld iyl,a
        ld a,(hl)             ; origine
        inc hl
        ld iyh,a
        ld a,(hl)             ; punti = n*8
        rrca
        rrca
        rrca
        add a,iyl
        cp 33
        jp nc,rsdes
        cp 21
        jr nc,rs2
        ld a,iyl
        cp 12
        jp nc,rsfer
rs2:    ld a,(hl)
        rrca
        rrca
        rrca
        ld (de),a
        inc e
        ld a,(ix+1)
        or a
        jr nz,rs3
        ld a,iyh
        ld (ix+0),a
        xor a
rs3:    add a,(hl)
        ld (ix+1),a
        ld a,(NLS)
        inc a
        ld (NLS),a
        inc hl
        dec c
        jp nz,rs1
        ld a,(SCHEDA)         ; l'ultimo pezzo si vede: a destra sabbia
rsfin:  ld (CODA),a
        ld (ix+3),0
        ; ---- routine dei colori di questa riga
        ld a,(VB)
        or a
        jp nz,veloce
        ld hl,(FASE)
        ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        ld (FASE),hl
        ld (TR+1),de
        ld a,(NLS)
        or a
        jr z,ri9
        ; disegni
        ld a,(KAR)
        call acar
        call dove
        ld ix,RUN
        ld a,(BKP)
        ld (7000h),a
        ld a,(PAGP)
        ld h,a
        ld c,98h
rp1:    ld l,(ix+0)
        ld b,(ix+1)
rp2:    outi
        jp nz,rp2
        ld a,(ix+3)
        or a
        jr z,rc0
        inc ix
        inc ix
        jr rp1
rc0:    ; colori
        set 5,d
        call dove
        ld a,(BKC)
        ld (7000h),a
        ld ix,RUN
        ld a,(PAG)
        ld d,a
rc1:    ld h,d
        ld l,(ix+0)
        ld b,(ix+1)
        call TR
        ld a,(ix+3)
        or a
        jr z,ri9
        inc ix
        inc ix
        jr rc1
        ; nomi
ri9:    ld a,(RIG)
        add a,12              ; riga x32
        rrca
        rrca
        rrca
        ld e,a
        and 3
        ld d,a
        ld a,e
        and 0E0h
        ld e,a
        ld a,(BUF)
        add a,a
        add a,a
        add a,18h
        add a,d
        ld d,a
        call dove
        ld e,0                ; colonna
        ld a,(NLS)
        or a
        jr z,rn5
        ld iyl,a
        ld hl,NOM
        ld a,(KAR)
        ld c,a
        ld a,(RIE)
        ld d,a
rn1:    ld a,(hl)
        inc hl
        sub e
        jr z,rn3
        ld b,a
        add a,e
        ld e,a
        ld a,d
rn2:    out (98h),a
        nop
        djnz rn2
rn3:    ld b,(hl)
        ld a,(hl)
        inc hl
        add a,e
        ld e,a
        ld a,c
rn4:    out (98h),a
        inc a
        djnz rn4
        ld c,a
        ld d,ROAD
        dec iyl
        jr nz,rn1
        ld (KAR),a
rn5:    ld a,32
        sub e
        jp z,rn7
        ld b,a
        ld a,(CODA)
rn6:    out (98h),a
        nop
        djnz rn6
        jp rn7
; la stessa riga scritta senza pause
veloce: xor a
        ld (VB),a
        ld hl,(FASE)
        push hl
        inc hl
        inc hl
        ld (FASE),hl
        pop hl
        ld de,STRF-STR
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        ld (TR+1),de
        ld a,(NLS)
        or a
        jp z,ri9
        ld a,(KAR)
        call acar
        call dove
        ld ix,RUN
        ld a,(BKP)
        ld (7000h),a
        ld a,(PAGP)
        ld h,a
        ld c,98h
rv1:    ld l,(ix+0)
        ld b,(ix+1)
rv2:    outi
        outi
        outi
        outi
        outi
        outi
        outi
        outi
        jp nz,rv2
        ld a,(ix+3)
        or a
        jr z,rv3
        inc ix
        inc ix
        jr rv1
rv3:    ld a,(TERZO)          ; a meta' schermo, o col paesaggio appena riscritto, i colori vanno piano
        cp 8
        jr nz,rv4
        ld a,(OMO)
        or a
        jp z,rc0
rv4:
        ld hl,(FASE)
        dec hl
        ld a,(hl)
        ld (TR+2),a
        dec hl
        ld a,(hl)
        ld (TR+1),a
        jp rc0
; pezzo che comincia fuori dallo schermo: a sinistra si taglia, a destra si salta
rslen:  jp p,rsfuo0
        neg
        ld iyl,a              ; celle da saltare
        add a,a
        add a,a
        add a,a
        ld iyh,a
        inc hl
        ld a,(hl)
        sub iyh               ; punti che restano
        jr z,rsfuo
        jr c,rsfuo
        ld (ix+1),a
        push af
        dec hl
        ld a,(hl)
        inc hl
        add a,iyh
        ld (ix+0),a
        xor a
        ld (de),a
        inc e
        pop af
        rrca
        rrca
        rrca
        ld (de),a
        inc e
        ld a,(NLS)
        inc a
        ld (NLS),a
        inc hl
        dec c
        jp nz,rs1
        ld a,(SCHEDA)
        jp rsfin
rsfuo0: inc hl
rsfuo:  inc hl
rsfuo1: ld a,(NLS)
        or a
        jr nz,rsf2
        ld (RIE),a            ; niente ancora in vista: a sinistra asfalto (0)
rsf2:   dec c
        jp nz,rs1
        xor a
        jp rsfin
rsdes:  ; esce a destra
        ld a,32
        sub iyl
        ld (de),a
        inc e
        add a,a
        add a,a
        add a,a
        ld iyl,a
        ld a,(ix+1)
        or a
        jr nz,rsd2
        ld a,iyh
        ld (ix+0),a
        xor a
rsd2:   add a,iyl
        ld (ix+1),a
        ld a,(NLS)
        inc a
        ld (NLS),a
        inc hl
rsd3:   dec c                 ; gli altri sono tutti fuori
        jr z,rsd4
        inc hl
        inc hl
        inc hl
        jr rsd3
rsd4:   xor a
        jp rsfin
rsfer:  ; tutto sotto la Ferrari: non serve
        ld a,(RIG)
        cp 8
        jp c,rs2
        ld a,c                ; i bordi si disegnano sempre: di la' c'e' la sabbia
        dec a
        jp z,rs2
        ld a,(NLS)
        or a
        jr nz,rsfe2
        ld a,(RIE)
        or a
        jp nz,rs2
rsfe2:  dec e
        inc hl
        ld a,(ix+1)
        or a
        jr z,rsfuo1
        inc ix
        inc ix
        ld (ix+1),0
        jr rsfuo1
rn7:    ld hl,RIG
        inc (hl)
        ret
; ---- riga del bivio: due strade
rigaf:  ld hl,NODL
        call trovf
        ld de,REL
        call copr
        ld hl,NODR
        call trovf
        ld de,RER
        call copr
        ld hl,(FASB)
        ld a,(hl)
        inc hl
        ld (FASB),hl
        ld (SCHEDA),a
        ld (ENDF),a
        ld hl,(FASE)
        ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        ld (FASE),hl
        ld (TR+1),de
        xor a
        ld (PZN),a
        ld (COLO_),a
        ld (RDON),a
        ld a,(KAR)
        ld (KAR0),a
        ld ix,PZ
        ; pezzi: sinistra(primo, ultimo) destra(primo, ultimo)
        ld a,(RIG)
        ld c,a
        ld b,0
        ld hl,NODL
        add hl,bc
        ld a,(hl)
        or a
        jr z,rf2b             ; la strada di sinistra e' tutta fuori
        ld de,16
        add hl,de
        ld a,(hl)
        inc a
        jr z,rf2a             ; quella di destra e' tutta fuori
        ld hl,REL
        call bordi            ; XAA = fine dell'ultimo pezzo
        ld a,(RER+5)          ; inizio del primo pezzo di destra
        ld hl,RER
        add a,(hl)
        ld hl,XAA
        sub (hl)
        jp m,rf2              ; ancora unite
        ld iy,REL
        call intera
rf2b:   ld iy,RER
        call intera
        jr rf4
rf2a:   ld iy,REL
        call intera
        jr rf4
rf2:    ld a,(SCHEDA)
        ld iy,REL
        call primo
        xor a
        ld iy,RER
        call ultimo
rf4:    ld a,(PZN)
        or a
        jr z,rf8
        ; disegni
        ld a,(KAR0)
        call acar
        call dove
        ld ix,PZ
        ld a,(PZN)
        ld e,a
        ld c,98h
rf5:    ld a,(ix+3)           ; lato: BKP, PAGP
        ld l,a
        ld h,X/256
        inc l
        inc l
        inc l
        ld a,(hl)
        ld (7000h),a
        inc l
        ld h,(hl)
        ld l,(ix+2)
        ld a,(ix+1)
        add a,a
        add a,a
        add a,a
        ld b,a
rf6:    outi
        jp nz,rf6
        push de
        ld de,5
        add ix,de
        pop de
        dec e
        jr nz,rf5
        ld a,(KAR0)
        call acar
        set 5,d
        call dove
        ld ix,PZ
        ld a,(PZN)
        ld e,a
rf7:    ld l,(ix+3)           ; BKC, PAG
        ld h,X/256
        inc l
        ld a,(hl)
        ld (7000h),a
        ld a,17
        add a,l
        ld l,a
        ld h,(hl)
        ld l,(ix+2)
        ld a,(ix+1)
        add a,a
        add a,a
        add a,a
        ld b,a
        ld c,98h
        call TR
        push de
        ld de,5
        add ix,de
        pop de
        dec e
        jr nz,rf7
rf8:    ; nomi
        call nrig
        call dove
        ld ix,PZ
        ld a,(PZN)
        ld e,a
        ld a,(KAR0)
        ld h,a
        ld c,0
        or a
        ld a,e
        or a
        jr z,rf12
rf9:    ld a,(ix+0)
        sub c
        jr z,rf10
        ld b,a
        add a,c
        ld c,a
        ld a,(ix+4)
rf9b:   out (98h),a
        nop
        djnz rf9b
rf10:   ld b,(ix+1)
        ld a,c
        add a,b
        ld c,a
        ld a,h
rf11:   out (98h),a
        inc a
        djnz rf11
        ld h,a
        push de
        ld de,5
        add ix,de
        pop de
        dec e
        jr nz,rf9
rf12:   ld a,32
        sub c
        jp z,rn7
        ld b,a
        ld a,(ENDF)
rf13:   out (98h),a
        nop
        djnz rf13
        jp rn7
nrig:   ld a,(RIG)
        add a,12
        rrca
        rrca
        rrca
        ld e,a
        and 3
        ld d,a
        ld a,e
        and 0E0h
        ld e,a
        ld a,(BUF)
        add a,a
        add a,a
        add a,18h
        add a,d
        ld d,a
        ret
; come trova, ma la pendenza non esce mai dalla tabella
trovf:  ld a,(RIG)
        ld c,a
        ld b,0
        add hl,bc
        ld e,(hl)
        inc hl
        ld d,(hl)
        ld hl,IXB
        add hl,bc
        ld a,(hl)
        ld (B78),a
        ld (7800h),a
        ld hl,PT
        add hl,bc
        push hl
        ld hl,IXT
        add hl,bc
        add hl,bc
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ex (sp),hl
        ld b,(hl)
        pop hl
        ld c,e
        ld a,d
        sub e
        jr nc,tf1
        neg                   ; in giu' a sinistra
        cp b
        jr c,tf3
        ld a,b
tf3:    neg
        jr tf5
tf1:    cp b
        jr c,tf5
        ld a,b
tf5:    push bc
        call trv2
        ex (sp),hl
        ld a,l                ; posto +64 -> prima cella con segno
        pop hl
        srl a
        srl a
        sub 16
        ld b,a
        ret
; record in RAM: base, BKC, n, BKP, PAGP, pezzi (x, origine, punti)...; +18 PAG
copr:   ld a,b
        ld (de),a
        inc e
        ld a,(BKC)
        ld (de),a
        inc e
        ld a,c
        ld (de),a
        inc e
        ld a,(BKP)
        ld (de),a
        inc e
        ld a,(PAGP)
        ld (de),a
        inc e
        ld bc,12
        ldir
        inc e
        ld a,(PAG)
        ld (de),a
        ret
bordi:  ; HL = record -> XAA = fine dell'ultimo pezzo
        ld b,(hl)
        inc l
        inc l
        ld a,(hl)
        dec a
        ld c,a
        add a,a
        add a,c
        add a,3
        add a,l
        ld l,a
        ld a,(hl)
        add a,b
        ld b,a
        inc l
        inc l
        ld a,(hl)
        rrca
        rrca
        rrca
        add a,b
        ld (XAA),a
        ret
intera: ld a,(SCHEDA)         ; una strada tutta: bordo, asfalto, bordo
        call primo
        ld a,(iy+2)
        dec a
        ret z
        xor a
        jr ultimo
; IY = record, A = riempimento prima: aggiunge il primo / l'ultimo pezzo
primo:  ld (ix+4),a
        push iy
        pop hl
        ld a,l
        add a,5
        ld l,a
        jr pz1
ultimo: ld (ix+4),a
        push iy
        pop hl
        ld a,(iy+2)
        dec a
        ld c,a
        add a,a
        add a,c
        add a,5
        add a,l
        ld l,a
pz1:    ld a,(hl)
        add a,(iy+0)
        ld d,a                ; x
        inc l
        ld e,(hl)             ; origine
        inc l
        ld a,(hl)
        rrca
        rrca
        rrca
        ld b,a                ; n
        ld a,d
        cp 32
        jp m,pz2
        ld a,(RDON)           ; oltre il bordo destro
        or a
        ret nz
        inc a
        ld (RDON),a
        ld a,(ix+4)
        ld (ENDF),a
        ret
pz2:    ld a,(COLO_)          ; parte a sinistra gia' scritta o fuori
        sub d
        jr z,pz3
        jp m,pz3
        cp b
        ret nc
        ld c,a
        ld a,b
        sub c
        ld b,a
        ld a,c
        add a,a
        add a,a
        add a,a
        add a,e
        ld e,a
        ld a,(COLO_)
        ld d,a
pz3:    ld a,d
        add a,b
        cp 33
        jr c,pz4
        ld a,1
        ld (RDON),a
        xor a
        ld (ENDF),a
        ld a,32
        sub d
        ld b,a
        ld a,32
pz4:    ld (COLO_),a
        ld a,(KAR)            ; niente posto: si lascia asfalto
        add a,b
        ld c,a
        ld a,(KEND)
        cp c
        ret c
        ld a,c
        ld (KAR),a
        ld (ix+0),d
        ld (ix+1),b
        ld (ix+2),e
        ld a,iyl
        ld (ix+3),a
        ld de,5
        add ix,de
        ld hl,PZN
        inc (hl)
        ret
acar:   ; A = carattere -> DE = disegno
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        ld a,(TERZO)
        add a,h
        ld d,a
        ld e,l
        ret

; ---- paesaggio: 4 righe di nomi che scendono e salgono col dosso
orizz:  xor a
        ld (OMO),a
        ld a,(BUF)
        ld e,a
        ld d,0
        ld a,(BST)
        ld (7000h),a
        ld ix,STB
        add ix,de             ; +0 stato, +2 K
        ld iy,SKV
        add iy,de
        ld a,(ix+0)
        or a
        jr z,oz4
        dec a
        jr z,oz2
        dec a
        jr z,oz1
        ; 3: cielo nuovo
        ld (ix+0),0
        call lento
        ld a,2                ; righe 2-7
        call rign
        ld hl,(8002h)
        ld b,192
        call sv2
        ld (iy+0),255
        ld (ix+2),99
        jr oz4
oz1:    ld (ix+0),1
        call lento
        ld a,2
        call rign
        ld b,192
        ld a,T0
        call riem
oz2:    call lento            ; vuoto: basso cielo fino all'orizzonte
        ld a,8
        call rign
        ld a,(K)
        ld (ix+2),a
        add a,6
        rrca
        rrca
        rrca
        ld b,a
        ld a,FILL
        jp riem
oz4:    ld a,(K)
        cp (ix+2)
        jr z,oz6
        ld (ix+2),a
        call lento
        ld (iy+0),255
        ld a,8                ; righe 8-9 e riempimento
        call rign
        ld hl,(8002h)
        ld de,192
        add hl,de
        ld b,64
        call sv2
        ld a,(K)
        or a
        jr z,oz6
        jp m,oz6
        rrca
        rrca
        rrca
        ld b,a
        ld a,FILL
        call riem
oz6:    ld hl,(SKN)
        srl h
        rr l
        srl l
        ld a,l
        cp (iy+0)
        ret z
        ld (iy+0),a
        ld hl,OMO
        ld (hl),1
        srl a
        ld e,a
        ld d,0
        ld hl,(8004h)
        jr nc,oz7
        ld bc,384
        add hl,bc
oz7:    add hl,de
        ld a,(K)
        add a,10
        push hl
        call rign
        pop hl
        ld c,98h
        ld a,4
        ld de,64
oz8:    ld b,32
        push af
        call velo
        pop af
        add hl,de
        dec a
        jr nz,oz8
        ret
lento:  xor a                 ; tanta roba: niente scritture veloci in questo quadro
        ld (LESTO),a
        ld (VB),a
        ret
rign:   ld l,a                ; A = riga -> indirizzo della copia nascosta
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        ld a,(BUF)
        add a,a
        add a,a
        add a,18h
        add a,h
        ld d,a
        ld e,l
        call dove
        ld c,98h
        ret
riem:   out (98h),a
        nop
        djnz riem
        ret

; ---- archi di pietra: sopra l'orizzonte si riscrivono solo le righe toccate
arcalto: ld a,(BUF)
        ld e,a
        ld d,0
        ld iy,AOT
        add iy,de
        ld hl,OAC
        ld a,e
        or a
        jr z,aa0
        ld l,OAC % 256 + 5
aa0:    ld (OAP),hl
        ld a,(ARI)
        inc a
        jr nz,aa1
        ld a,(iy+0)           ; niente arco: se c'era si pulisce
        ld (iy+0),14
        ld hl,AHI
        ld (hl),14
        inc hl
        ld (hl),99
        cp 14
        ret nc
        or a
        ret z
        jp aa3
aa1:    dec a
        ld c,a
        call centro           ; colonne
        push hl
        ld hl,AR2
        add hl,bc
        ld e,(hl)
        ld hl,AR1
        add hl,bc
        ld d,(hl)
        pop hl
        push hl
        call amen
        ld (ACO),a
        ld a,e
        ld e,d
        ld d,a
        pop hl
        push hl
        call amen
        ld (ACO+1),a
        pop hl
        push hl
        call apiu
        ld (ACO+2),a
        ld e,d
        pop hl
        push hl
        call apiu
        ld (ACO+3),a
        pop hl
        call acol             ; colonna del centro, per la scritta
        ld (ACC),a
        ld hl,ARB
        add hl,bc
        ld a,(hl)
        ld (ALO),a
        sub 2                 ; trave di due righe, tre se lo striscione e' vicino
        ld b,a
        ld a,(ARTI)
        bit 6,a
        jr z,aa1c
        ld a,c
        cp 28
        jr c,aa1c
        dec b
aa1c:   ld a,b
        cp 3
        jr nc,aa1d
        ld a,3
aa1d:   ld (AHI),a
        ld hl,ACO
        ld de,(OAP)
        ld b,4
aa1a:   ld a,(de)
        cp (hl)
        jr nz,aa1b
        inc hl
        inc de
        djnz aa1a
        ld a,(ALO)
        ex de,hl
        cp (hl)
        jr nz,aa1b
        ld a,(AHI)
        cp (iy+0)
        jr nz,aa1b
        ld a,(OMO)
        or a
        ret z
aa1b:   ld b,(iy+0)           ; dalla piu' alta tra quella di prima e questa
        ld a,b
        or a
        jr nz,aa2
        ld b,14
aa2:    ld a,(AHI)
        cp 14
        jr c,aa2b
        ld a,14
aa2b:   ld (iy+0),a
        cp b
        jr c,aa3
        ld a,b
aa3:    ld (AVE),a
        cp 14
        ret nc
        ld (ARR0),a
        ld a,(BST)
        ld (7000h),a
        xor a
        ld (VB),a
aa4:    call basrig
        ld a,(ALO)            ; solo piloni, adesso e prima: bastano due strisce
        ld b,a
        ld a,(ARR0)
        cp b
        jr c,aa4b
        ld ix,(OAP)
        cp (ix+4)
        jr c,aa4b
        ld (BRG),hl
        ld b,(ix+0)
        ld c,(ix+1)
        ld de,(ACO)           ; E = da, D = a
        call striscia
        ld b,(ix+2)
        ld c,(ix+3)
        ld de,(ACO+2)
        call striscia
        jp aa11
aa4b:   push hl
        ld a,(ARR0)
        call rign
        pop hl
        jr aa7
basrig: ld a,(ARR0)           ; HL = nomi del paesaggio di questa riga
        cp 10
        jr nc,aa5
        sub 2
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        ld de,(8002h)
        add hl,de
        ret
aa5:    sub 10
        ld b,a
        ld a,(BUF)
        ld e,a
        ld d,0
        ld hl,SKV
        add hl,de
        ld a,(hl)
        srl a
        ld e,a
        ld hl,(8004h)
        jr nc,aa6
        push bc
        ld bc,384
        add hl,bc
        pop bc
aa6:    add hl,de
        ld de,96
        ld a,b
        or a
        ret z
aa6b:   add hl,de
        djnz aa6b
        ret
aa7:    ld a,(ARR0)           ; che cosa c'e' in questa riga?
        ld b,a
        ld a,(AHI)
        cp b
        jr z,aa8
        jr c,aa8
        ld b,32               ; niente
        call sv2
        jr aa11
aa8:    ld a,(ACO)
        ld b,a
        call apas
        ld a,(ALO)
        ld b,a
        ld a,(ARR0)
        cp b
        jr nc,aa9
        inc a                 ; trave; l'ultima riga e' in ombra
        cp b
        ld d,255
        jr nz,aa8b
        dec d
aa8b:   ld a,(ARTI)
        bit 6,a
        jr nz,aa8c
        ld a,(ACO)
        ld e,a
        ld a,(ACO+3)
        call apie
        jr aa10
aa8c:   call telo
        jr aa10
aa9:    ld d,255              ; piloni
        ld a,(ACO)
        ld e,a
        ld a,(ACO+1)
        call apie
        ld a,(ACO+1)
        ld e,a
        ld a,(ACO+2)
        sub e
        ld b,a
        call apas
        ld d,255
        ld a,(ACO+2)
        ld e,a
        ld a,(ACO+3)
        call apie
aa10:   ld a,(ACO+3)
        ld b,a
        ld a,32
        sub b
        ld b,a
        call apas
aa11:   ld hl,ARR0
        inc (hl)
        ld a,(hl)
        cp 14
        jp c,aa4
        ld de,(OAP)           ; ricorda questo arco
        ld hl,ACO
        ldi
        ldi
        ldi
        ldi
        ld a,(ALO)
        ld (de),a
        ret
; riga dello striscione: sotto a scacchi, sopra la scritta su fondo rosso (telo.py)
telo:   ld c,a                ; ARTI
        ld a,(ACO)
        ld e,a
        ld a,(ACO+3)
        sub e
        ret z
        ret c
        ld b,a                ; quanti
        ld d,0
        push hl
        ld l,a
        ld h,d
        ex (sp),hl            ; dopo: HL + quanti
        push hl
        ld a,(ARR0)
        ld l,a
        ld a,(ALO)
        sub l
        dec a
        jr z,tz3
        ld l,a                ; 1 riga bassa della scritta, 2 alta
        ld a,(ARI)
        cp 28
        ld h,4                ; grande: 2 alta, 3 bassa
        jr nc,tz1
        cp 13
        ld h,2                ; media 1, piccola 0
        jr nc,tz1
        dec h
tz1:    ld a,h
        sub l
        ld l,a
        ld a,(TAP)            ; parola: 0 START 1 CHECK 2 GOAL
        dec a
        jr z,tz2
        ld a,4
        bit 7,c
        jr z,tz2
        add a,a
tz2:    add a,l
        ld h,d                ; x64
        ld l,a
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        ld a,(ACC)
        ld c,a
        ld a,32
        sub c
        add a,l
        ld l,a
        ld a,80h
        adc a,h
        ld h,a
        add hl,de
        ld a,BTRA
        ld (7000h),a
        ld c,98h
        call sv2
        ld a,(BST)
        ld (7000h),a
        jr tz5
tz3:    ld a,QUADR
tz4:    out (98h),a
        nop
        djnz tz4
tz5:    pop hl
        pop de
        add hl,de
        ld c,98h
        ret
; pilone E-D al posto di quello che stava in B-C
striscia: ld a,e
        cp b
        jr nc,st1b
        ld b,e                ; B = inizio
st1b:   ld a,c
        cp d
        jr nc,st2b
        ld c,d                ; C = fine
st2b:   ld a,b
        cp c
        ret nc
        push bc
        push de
        ld a,(ARR0)
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        ld a,(BUF)
        add a,a
        add a,a
        add a,18h
        add a,h
        ld d,a
        ld a,l
        add a,b
        ld e,a
        call dove
        pop de
        ld hl,(BRG)
        ld a,b
        add a,l
        ld l,a
        jr nc,st3b
        inc h
st3b:   ld a,e                ; paesaggio prima
        sub b
        ld b,a
        ld c,98h
        call apas
        ld a,d
        sub e
        jr z,st4b
        ld b,a
        ld a,255
st5b:   out (98h),a
        inc hl
        djnz st5b
st4b:   pop bc                ; paesaggio dopo
        ld a,c
        sub d
        ld b,a
        ld c,98h
        jr apas
apas:   ld a,b                ; B caratteri del paesaggio
        or a
        ret z
        jp sv2
apie:   sub e                 ; mattoni D da E ad A
        ret z
        ret c
        ld b,a
        ld a,d
        ld e,b
api1:   out (98h),a
        nop
        djnz api1
        ld d,0
        add hl,de
        ret
amen:   push de               ; HL-E -> colonna 0-32
        ld d,0
        or a
        sbc hl,de
        pop de
        jr acol
apiu:   push de
        ld d,0
        add hl,de
        pop de
acol:   push de               ; al blocco piu' vicino
        ld de,4
        add hl,de
        pop de
        ld a,h
        or a
        jr z,aco1
        rlca
        ld a,0
        ret c
        ld a,32
        ret
aco1:   ld a,l
        rrca
        rrca
        rrca
        and 31
        ret
; i piloni nelle righe della strada
arcobas: ld a,(ARI)
        inc a
        ret z
        dec a
        add a,112
        rrca
        rrca
        rrca
        and 31
        cp 24
        jr c,ab1
        ld a,23
ab1:    ld (ALO),a            ; ultima riga
        ld a,14
        ld (ARR0),a
ab2:    ld a,(ACO)
        ld e,a
        ld a,(ACO+1)
        call abp
        ld a,(ACO+2)
        ld e,a
        ld a,(ACO+3)
        call abp
        ld hl,ARR0
        inc (hl)
        ld a,(ALO)
        cp (hl)
        jr nc,ab2
        ret
abp:    sub e
        ret z
        ret c
        ld b,a
        push bc
        push de
        ld a,(ARR0)
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        ld a,(BUF)
        add a,a
        add a,a
        add a,18h
        add a,h
        ld d,a
        ld a,l
        pop bc
        add a,c
        ld e,a
        call dove
        pop bc
        ld a,255
abp1:   out (98h),a
        nop
        djnz abp1
        ret
AVE     equ X+191
CLA     equ 0E600h    ; classifica: 7 x (nome 8, punti 7, tappa)
PER     equ 0E6F0h    ; tappa fatta in ogni colonna (5)
PERN    equ 0E6F5h
POSTO   equ 0E670h    ; il nostro, 255 = fuori
FBAN    equ 0E671h
FDUR    equ 0E672h
FTM     equ 0E674h
FSEQ    equ 0E676h
FT      equ 0E678h
FTK     equ 0E679h
FREL    equ 0E67Ah
LAMP    equ 0E6FEh             ; quale marcia lampeggia
LASC    equ 0E6FFh
JF      equ 0E6FDh
JPAS    equ 0E6FCh
FNUM    equ 0E67Bh
INK     equ 0E67Ch
CURN    equ 0E67Dh
TPRE    equ 0E67Eh
RIPE    equ 0E67Fh
LINEA   equ 0E680h    ; 32
CRA     equ X+219     ; 1 = testacoda
SPI     equ X+220     ; vista: 0 dietro, 1-7 le altre
LOB     equ X+221     ; ultima casella passata (2)
MUTO    equ X+207     ; 1 = niente musica
SCEL    equ X+208     ; canzone scelta
SEM     equ X+209     ; semaforo: passi trascorsi (0 = spento, fino a 100)
MSG     equ X+210     ; 0 niente, 1 semaforo, 2 GAME OVER, 3 GOAL
FIN     equ X+211     ; passi da fermi a tempo finito
PUN     equ X+212     ; punteggio: 7 cifre, la prima e' la piu' alta
OMO     equ X+206     ; 1 = il paesaggio di questa copia e' appena stato riscritto
OAC     equ X+192     ; per copia: 4 colonne e riga sotto la trave dell'arco di prima (5+5)
OAP     equ X+202     ; quale
BRG     equ X+204     ; paesaggio della riga

; ---- tabella sprite nella copia nascosta: veloce se siamo nel ritorno verticale
satv:   ld a,(BUF)
        add a,a
        add a,a
        add a,1Bh
        ld d,a
        ld e,0
        call dove
        ld hl,SATB
        ld c,98h
        ld a,(NOG)
        ld b,a
        inc b
        inc b
        inc b
        inc b                 ; anche il segno di fine
        ld a,(LESTO)
        or a
        jr z,sv2
        call velo
        ret
sv2:    outi
        jp nz,sv2
        ret

velo:   ; B punti (multiplo di 4) da HL: 8 alla volta senza pause se siamo nel ritorno verticale
        ld a,(LESTO)
        or a
        jr z,sv2
sv1:    outi
        outi
        outi
        outi
        jp nz,sv1
        ret

; ---- oggetti: prima le auto, poi il bordo strada dal piu' vicino
oggetti: ld a,(BST)
        ld (7000h),a
        ld a,(K)              ; dietro il dosso non si vede
        or a
        jp p,og0
        xor a
og0:    add a,a
        add a,a
        add a,a
        ld (IMIN),a
        ld a,255
        ld (ARI),a
        ld hl,0
        ld (CNT+6),hl
        ld (CNT+8),hl
        ld (CNT+10),hl
        ld (CNT+12),hl
        ld (CNT+14),hl
        ld (CNT+16),hl
        ld (CNT+18),hl
        ld (CNT+20),hl
        ld (CNT+22),hl
        ld (CNT+24),hl
        exx
        ld h,CNT/256
        ld d,TBL8/256
        ld bc,FLI
        exx
        ld de,SATB
        ld a,(SGO)            ; fumo dalle gomme quando stridono
        or a
        jr z,ofu3
        ld hl,(VEL)
        ld a,h
        or l
        jr z,ofu3
        ld a,(QUADRI)
        ld c,86
ofu1:   ld h,a
        and 3
        add a,170
        ld (de),a             ; y
        inc e
        ld a,h
        rrca
        and 7
        add a,c
        ld (de),a             ; x
        inc e
        ld a,h
        rrca
        and 4
        add a,248
        ld (de),a             ; uno dei due sbuffi
        inc e
        ld a,15
        ld (de),a
        inc e
        ld a,c
        cp 86
        ld c,150
        ld a,h
        jr z,ofu1
ofu3:   ld a,(LON)
        ld b,a
        ld a,(BIV)
        or b
        jp nz,og9             ; al bivio e durante il caricamento niente
        xor a                 ; prima le auto vicine; le lontane dopo i due oggetti piu' vicini
        ld (FASAU),a
        call dueauto
        jr og2
dueauto: ld ix,AUTO
        ld hl,(AUTO)
        ld bc,(AUTO+4)
        or a
        sbc hl,bc
        jr c,og1
        ld ix,AUTO+4
        call unauto
        ld ix,AUTO
        jp unauto
og1:    call unauto
        ld ix,AUTO+4
        jp unauto
og2:    ld hl,(POS)
        ld a,l
        and 127
        ld b,a
        ld a,128
        sub b
        rrca
        rrca
        and 63
        ld (MXP),a
        add hl,hl
        ld c,h                ; casella (9 bit)
        ld b,0
        rl b
        ld hl,(OBJ)
        add hl,bc
        inc hl
        ld b,5
og3:    push bc
        push hl
        ld a,b
        cp 3
        jr nz,og3a
        ld a,255
        ld (FASAU),a
        call dueauto
        pop hl
        push hl
og3a:
        ld a,(hl)
        or a
        jr z,og5
        ld b,a                ; lato (bit 4-5) e tipo
        ld a,(MXP)
        ld l,a
        ld h,0
        ld a,b
        ld bc,ZI
        add hl,bc
        ld c,(hl)
        inc c
        jr z,og5
        dec c
        ld b,a
        ld a,(IMIN)
        cp c
        jr z,og3b
        jr nc,og5
og3b:   ld a,b
        and 7
        cp 6
        jr z,ogar
        ld a,b
        push de
        push af
        call centro
        ex de,hl
        ld hl,OFFP
        add hl,bc
        ld l,(hl)
        ld h,0
        pop af
        bit 5,a
        push af
        jr nz,og4
        ex de,hl
        or a
        sbc hl,de
        jr og6
og4:    add hl,de
og6:    ld (XO),hl
        pop af                ; tipo 1-5 -> 5 misure
        and 7
        dec a
        ld e,a
        add a,a
        add a,a
        add a,e
        add a,a
        ld hl,MPL
        add hl,bc
        add a,(hl)
        ld e,a
        ld d,0
        ld hl,(SPP)
        add hl,de
        pop de
        call metti
og5:    pop hl
        inc hl
        pop bc
        ld a,(MXP)
        add a,32
        ld (MXP),a
        djnz og3
        jr og9
ogar:   ld a,c                ; arco: vicino a mattoni, lontano a sprite
        cp 5
        jr c,oga1
        ld a,(ARI)
        inc a
        jr nz,og5
        ld a,c
        ld (ARI),a
        ld a,b
        ld (ARTI),a
        jr og5
oga1:   push de
        call centro
        ld (XO),hl
        ld de,60
        ld a,c
        cp 3
        jr c,oga2
        ld e,62
oga2:   ld hl,(SPP)
        add hl,de
        pop de
        call metti
        jp og5
og9:    ld a,0D0h
        ld (de),a
        ld a,e
        ld (NOG),a
        exx
        ld a,c
        exx
        ld h,FLI/256          ; luci e ombre dove i pezzi sono piu' di 4: via, prima quelle lontane
        ld l,a
og10:   ld a,l
        cp FLI AND 255
        ret z
        dec l
        ld e,(hl)             ; il suo posto (byte del colore)
        ex de,hl
        ld h,SATB/256
        dec l
        dec l
        dec l
        ld a,(hl)
        ld c,l
        ld l,a
        ld h,TBL8/256
        ld l,(hl)
        ld h,CNT/256
        ld a,4
        cp (hl)
        inc l
        jr c,og11
        cp (hl)
        jr nc,og12
og11:   dec (hl)
        dec l
        dec (hl)
        ld h,SATB/256
        ld l,c
        ld (hl),0D8h          ; fuori dallo schermo
og12:   ex de,hl
        ld h,FLI/256
        jr og10
FASAU   equ 0E2A2h
ARTI    equ 0E2D0h            ; arco vicino: 64 = striscione, 128 = GOAL
ACC     equ 0E2D1h            ; colonna del suo centro
TPEN    equ 0E2D2h            ; tempo da aggiungere sotto lo striscione
USC     equ 0E2D3h            ; curva d'uscita dal bivio
CNT     equ 0E280h            ; 33 byte
FLI     equ 0E2A8h            ; al massimo 32

centro: ; C = riga 0-79 -> HL = x del centro, B = 0
        ld a,c
        rrca
        rrca
        rrca
        and 15
        ld e,a
        ld d,0
        ld hl,NODI+2
        add hl,de
        ld e,(hl)
        inc hl
        ld a,(hl)
        sub e
        add a,a
        add a,a
        add a,a
        ld b,a
        ld a,c
        and 7
        or b
        ld b,0
        ld h,b
        ld l,a
        push de
        ld de,TMX
        add hl,de
        pop de
        ld a,(hl)
        ld l,a
        rlca
        sbc a,a
        ld h,a                ; scostamento in punti
        ld a,e
        add a,64              ; il centro va da -64 a 191
        sbc a,a
        ld d,a
        add hl,de
        add hl,de
        ret

unauto: ld l,(ix+0)           ; distanza x16 -> /4 = /64
        ld h,(ix+1)
        add hl,hl
        add hl,hl
        ret c
        ld a,h
        ld l,a
        ld h,0
        ld bc,ZI
        add hl,bc
        ld c,(hl)
        inc c
        ret z
        dec c
        ld a,c
        cp 10
        sbc a,a
        ld b,a
        ld a,(FASAU)
        cp b
        ret nz
        ld a,(IMIN)
        cp c
        jr z,ua0
        ret nc
ua0:    push de
        call centro
        ld a,(ix+2)           ; corsia -1 0 1
        or a
        jr z,ua2
        ex de,hl
        ld hl,OFFA
        add hl,bc
        ld l,(hl)
        ld h,0
        dec a
        jr z,ua1
        ex de,hl
        or a
        sbc hl,de
        jr ua2
ua1:    add hl,de
ua2:    ld (XO),hl
        ld a,(ix+3)
        ld (COLA),a
        ld hl,MAU
        add hl,bc
        ld a,(hl)
        add a,50
        ld e,a
        ld d,0
        ld hl,(SPP)
        add hl,de
        pop de
; metti: HL = puntatore alla lista, C = riga del piede, XO, DE = posto in SATB
metti:  ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ld a,(hl)             ; ci sta tutto?
        add a,a
        add a,a
        add a,e
        cp 125
        ret nc
        ld a,c
        add a,112             ; y del piede (gia' -1)
        ld c,a
        ld b,(hl)
        inc hl
        ld a,(XO+1)
        or a
        jr nz,me5
        ld a,(XO)
        cp 28
        jr c,me5
        cp 222
        jr nc,me5
        ld iyl,a
me1:    ld a,(hl)             ; tutto dentro. Voce: dy dx disegno colore
        inc hl
        add a,c
        ld (de),a
        inc e
        exx                   ; quanti per riga, a blocchi di 8
        ld e,a
        ld a,(de)
        ld l,a
        inc (hl)
        inc l
        inc (hl)
        exx
        ld a,(hl)
        inc hl
        add a,iyl
        ld (de),a
        inc e
        ld a,(hl)
        inc hl
        ld (de),a
        inc e
        ld a,(hl)
        inc hl
        or a
        jr z,me2
        ld (de),a
        bit 6,a
        jr nz,me3
        inc e
        djnz me1
        ret
me3:    ld a,e                ; luce: il suo posto va in elenco
        exx
        ld (bc),a
        inc c
        exx
        inc e
        djnz me1
        ret
me2:    ld a,(COLA)
        ld (de),a
        inc e
        djnz me1
        ret
me5:    ld iy,(XO)            ; a cavallo del bordo
me5a:   inc hl
        ld a,(hl)             ; dx, col segno
        dec hl
        add a,a
        sbc a,a
        ld ixl,a
        inc hl
        ld a,(hl)
        dec hl
        add a,iyl
        ld ixh,a
        ld a,ixl
        adc a,iyh
        jr z,me6              ; A = 0: dentro
        inc a
        jr nz,me8
        ld a,ixh              ; -1..-32: bit 7 del colore, x+32
        add a,32
        jr nc,me8
        ld ixh,a
        ld a,80h
me6:    ld ixl,a
        ld a,(hl)
        inc hl
        inc hl
        add a,c
        ld (de),a
        inc e
        exx
        ld e,a
        ld a,(de)
        ld l,a
        inc (hl)
        inc l
        inc (hl)
        exx
        ld a,ixh
        ld (de),a
        inc e
        ld a,(hl)
        inc hl
        ld (de),a
        inc e
        ld a,(hl)
        inc hl
        or a
        jr nz,me7
        ld a,(COLA)
me7:    or ixl
        ld (de),a
        bit 6,a
        jr z,me7b
        ld a,e
        exx
        ld (bc),a
        inc c
        exx
me7b:   inc e
        djnz me5a
        ret
me8:    inc hl
        inc hl
        inc hl
        inc hl
        djnz me5a
        ret

; ---- due auto, stessa velocita' (160 km/h): non si affiancano mai
VAUTO   equ 500h
traffico: ld hl,VAUTO         ; stesso passo per tutte e due: la distanza tra loro non cambia mai
        ld de,(VEL)
        or a
        sbc hl,de
        sra h
        rr l
        sra h
        rr l
        sra h
        rr l
        ex de,hl
        bit 7,d
        jr nz,tr0
        ld a,(AUTO+1)         ; se una e' gia' lontanissima si fermano tutte e due
        cp 74h
        jr nc,trf
        ld a,(AUTO+5)
        cp 74h
        jr c,tr0
trf:    ld de,0
tr0:    ld (DDIS),de
        ld ix,AUTO
        ld iy,AUTO+4
        call tr1
        ld ix,AUTO+4
        ld iy,AUTO
tr1:    ld de,(DDIS)
        ld l,(ix+0)
        ld h,(ix+1)
        add hl,de
tr2:    ld a,h
        cp 2                  ; superata
        jr nc,tr4
        ld l,(iy+0)
        ld h,(iy+1)
        ld de,8000
        add hl,de
        ld a,h
        cp 3Fh
        jr nc,tr3
        ld h,3Fh
tr3:    ld a,r
        ld b,a
        ld a,(SEME)
        add a,b
        add a,97
        ld (SEME),a
        ld b,a
        and 3
        cp 3
        jr nz,tr5
        xor a
tr5:    ld (ix+2),a
        ld a,b
        rlca
        rlca
        rlca
        and 3
        push hl
        ld hl,COLO
        ld e,a
        ld d,0
        add hl,de
        ld a,(hl)
        pop hl
        ld (ix+3),a
tr4:    ld (ix+0),l
        ld (ix+1),h
        ld a,(CRA)
        or a
        ret nz
        ld a,h                ; tamponamento: distanza < 62
        cp 4
        ret nc
        ld a,(LAT+1)
        ld b,a
        ld a,(ix+2)
        or a
        jr z,tr6
        dec a
        ld a,65
        jr z,tr6
        ld a,-65
tr6:    sub b                 ; con segno, attenti al giro
        jp po,tr7
        ret                   ; lontanissimi
tr7:    jp p,tr8
        neg
tr8:    cp 40
        ret nc
        ld (ix+1),4           ; spinta avanti, noi a meta' velocita'
        ld (ix+0),20h
        ld hl,(VEL)
        srl h
        rr l
        ld (VEL),hl
        ld a,15
        ld (URT),a
        ret
COLO:   db 4,15,13,7

; vista da mostrare: 0-4 le pose di guida, 5-11 il testacoda
vposa:  ld a,(SPI)
        or a
        jr z,vp1
        add a,4
        ret
vp1:    ld a,(POSA)
        ret
bposa:  cp 5
        ld a,BINI
        jr c,bp1
        ld a,BSPI
bp1:    ld (7000h),a
        ret
ferrari: ld a,(PEZZO)
        or a
        jr nz,fe1
        call vposa
        ld hl,POSAV
        cp (hl)
        ret z
        ld (POSAC),a          ; comincia
        ld a,5
        ld (PEZZO),a
fe1:    push af
        ld a,(POSAC)
        call bposa
        pop af
        dec a                 ; pezzo A (4-0): 7 caratteri
        ld b,a
        add a,a
        add a,a
        add a,a
        sub b                 ; x7
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl             ; x56
        push hl
        ex de,hl
        ld a,(COPF)
        ld hl,1000h+185*8
        or a
        jr nz,fe2             ; in vista la 220: si scrive la 185
        ld hl,1000h+220*8
fe2:    add hl,de
        ex de,hl
        ld a,(POSAC)
        ld ix,FPO
        cp 5
        jr c,fe2b
        sub 5
        ld ix,8000h
fe2b:   add a,a
        add a,a
        add a,a
        ld c,a
        ld b,0
        add ix,bc
        pop bc
        ld l,(ix+0)
        ld h,(ix+1)
        add hl,bc
        push bc
        call fe3
        pop bc
        set 5,d
        ld l,(ix+2)
        ld h,(ix+3)
        add hl,bc
        call fe3
        ld hl,PEZZO
        dec (hl)
        ret nz
        ld a,(POSAC)
        ld (POSAV),a
        ld a,(COPF)
        xor 1
        ld (COPF),a
        ret
fe3:    call dove
        ld bc,56*256+98h
        jp velo

fnomi:  ld a,(POSAV)           ; nomi della Ferrari, righe 19-23
        call bposa
        ld a,(POSAV)
        ld hl,FPO+4
        cp 5
        jr c,fn6
        sub 5
        ld hl,8004h
fn6:
        add a,a
        add a,a
        add a,a
        ld e,a
        ld d,0
        ld a,(COPF)
        or a
        jr z,fn5
        inc hl
        inc hl
fn5:
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        ex de,hl
        ld a,(BUF)
        add a,a
        add a,a
        add a,1Ah
        ld d,a
        ld e,60h
        ld c,98h
fn0:    ld a,5
fn1:    push af
        push de
        ld a,(hl)
        inc hl
        add a,e
        ld e,a
        call dove
        ld b,(hl)
        inc hl
fn2:    outi
        jp nz,fn2
        pop de
        ld a,e
        add a,32
        ld e,a
        jr nc,fn3
        inc d
fn3:    pop af
        dec a
        jr nz,fn1
        ret

; ---- tempo, marcia, velocita'
cruscot: ld a,(QUADRI)       ; velocita' e tempo a turno, due quadri su otto (uno per copia)
        and 6
        jp z,cr0
        cp 2
        jr z,crpu
        cp 4
        ret nz
        ld a,(BUF)
        add a,a
        add a,a
        add a,18h
        ld d,a
        ld e,6
        ld b,0
ct1:    call dove
        ld a,(TIMD)
        call cif
        ld a,(TIMU)
        call cif
        ld e,38
        inc b
        bit 1,b
        jr z,ct1
        ret
crpu:   ld a,2                ; riga del punteggio
        call rign
        ld a,(NERO)
        out (98h),a
        ld hl,PSC
        call cinque
        ld a,(NERO)
        out (98h),a
        ld hl,PUN
        ld b,7
cp1:    ld a,(hl)
        inc hl
        push hl
        ld hl,PIC
        add a,l
        ld l,a
        jr nc,cp2
        inc h
cp2:    ld a,(hl)
        out (98h),a
        pop hl
        djnz cp1
        ld a,(NERO)           ; contagiri: 8 tacche, le ultime rosse nella marcia bassa
        out (98h),a
        ld hl,(VEL)
        ld de,-184
        ld c,3
        ld a,(MARCIA)
        or a
        jr z,cg1
        ld de,-280
        ld c,0
cg1:    ld b,8
cg2:    add hl,de
        ld a,(CONG)           ; spenta
        jr nc,cg4
        ld a,b
        cp c
        ld a,(CONG+1)
        jr nc,cg3
        ld a,(CONG+2)
cg3:    out (98h),a
        djnz cg2
        jr cg5
cg4:    ld hl,0
        jr cg3
cg5:    ld a,(NERO)
        out (98h),a
        ld hl,PST
        call cinque
        ld a,(NERO)
        out (98h),a
        ld a,(TAP)            ; profondita': 1-5
        call prof
        ld a,b
        ld hl,PIC
        add a,l
        ld l,a
        jr nc,cp5
        inc h
cp5:    ld a,(hl)
        out (98h),a
        ld a,(NERO)
        out (98h),a
        ret
PRO5:   db 2,4,7,11,255
prof:   ld b,1                ; A = tappa -> B = 1-5
        ld hl,PRO5
pf1:    cp (hl)
        ret c
        inc b
        inc hl
        jr pf1
cinque: ld b,5
cq1:    ld a,(hl)
        out (98h),a
        inc hl
        djnz cq1
        ret
cr0:
        ld hl,(VEL)          ; km/h = VEL/8
        srl h
        rr l
        srl h
        rr l
        srl h
        rr l
        ld c,0
        ld de,100
cr1:    or a
        sbc hl,de
        jr c,cr2
        inc c
        jr cr1
cr2:    add hl,de
        ld a,l
        ld b,0
cr3:    sub 10
        jr c,cr4
        inc b
        jr cr3
cr4:    add a,10
        ld l,a                ; C B L
        ld h,b
        ld b,0
        push hl               ; una lettera sola; quando conviene cambiare si alterna con una freccia
        push bc
        ld a,(MARCIA)
        ld c,a
        ld a,(QUADRI)
        and 8
        jr z,lm2
        ld hl,(VEL)
        ld a,c
        or a
        jr nz,lm1
        ld de,-540h           ; bassa oltre 168 km/h
        add hl,de
        jr nc,lm2
        ld c,2
        jr lm2
lm1:    ld a,h                ; alta sotto 96
        cp 3
        jr nc,lm2
        ld c,3
lm2:    ld a,c
        add a,a
        ld (LAMP),a
        pop bc
        pop hl
cr5:    ld a,(BUF)
        add a,a
        add a,a
        add a,18h
        ld d,a
        ld a,b
        rrca
        rrca
        rrca
        add a,23
        ld e,a
        call dove
        ld a,c
        call cif
        ld a,h
        call cif
        ld a,l
        call cif
        ld a,e
        sub 23-12
        ld e,a
        call dove
        push hl
        ld a,(LAMP)
        add a,b
        ld e,a
        ld d,0
        ld hl,MAR
        add hl,de
        ld a,(NERO)
        out (98h),a
        ld a,(hl)
        nop
        nop
        nop
        out (98h),a
        ld a,(NERO)
        nop
        nop
        out (98h),a
        pop hl
        inc b
        ld a,b
        cp 2
        jr nz,cr5
        ret
cif:    push hl
        add a,a
        add a,b
        ld hl,CIF
        add a,l
        ld l,a
        ld a,0
        adc a,h
        ld h,a
        ld a,(hl)
        out (98h),a
        pop hl
        ret

; la musica (PSG o SCC) sta nel banco BMUS, a 6000h: solo a interruzioni chiuse
BMUS    equ 253
suona:  ld a,BMUS
        ld (6800h),a
        call 6000h
        jr su_fin
brano:  di
        push af
        ld a,BMUS
        ld (6800h),a
        pop af
        call 6003h
        ld a,1
        ld (6800h),a
        ei
        ret
cersc:  ld a,BMUS             ; c'e' un SCC?
        ld (6800h),a
        call 6006h
        jr su_fin
zitto:  ld a,BMUS
        ld (6800h),a
        call 6009h
su_fin: ld a,1
        ld (6800h),a
        ret

suoni:  in a,(0AAh)           ; tasti 1 2 3: canzone
        and 0F0h
        out (0AAh),a
        in a,(0A9h)
        cpl
        and 0Eh
        jr z,su3
        ld b,0
        bit 1,a
        jr nz,su2
        inc b
        bit 2,a
        jr nz,su2
        inc b
su2:    ld a,(MCN)
        cp b
        ld a,b
        call nz,brano
su3:    ld a,(SGO)            ; botte e gomme prendono la terza voce
        ld c,a
        ld a,(URT)
        or c
        ret z
        di
        ld a,7
        out (0A0h),a
        ld a,c
        or a
        ld a,98h
        jr nz,su4
        ld a,9Ch
su4:    out (0A1h),a
        ld a,c
        or a
        jr nz,su5
        ld a,10
        out (0A0h),a
        ld a,(URT)
        out (0A1h),a
su5:    ei
        ld hl,URT
        ld a,(hl)
        or a
        ret z
        dec (hl)
        ret
        include "suoni.asm"
        include "finali.asm"
        include "fisica.asm"
        include "rou.asm"
        include "dat.asm"
        ds (256-($ AND 255)) AND 255
TBL8:
        db 128,128,128,128,129,129,129,129,129,129,129,129,130,130,130,130,130,130,130,130,131,131,131,131,131,131,131,131,132,132,132,132
        db 132,132,132,132,133,133,133,133,133,133,133,133,134,134,134,134,134,134,134,134,135,135,135,135,135,135,135,135,136,136,136,136
        db 136,136,136,136,137,137,137,137,137,137,137,137,138,138,138,138,138,138,138,138,139,139,139,139,139,139,139,139,140,140,140,140
        db 140,140,140,140,141,141,141,141,141,141,141,141,142,142,142,142,142,142,142,142,143,143,143,143,143,143,143,143,144,144,144,144
        db 144,144,144,144,145,145,145,145,145,145,145,145,146,146,146,146,146,146,146,146,147,147,147,147,147,147,147,147,148,148,148,148
        db 148,148,148,148,149,149,149,149,149,149,149,149,150,150,150,150,150,150,150,150,151,151,151,151,151,151,151,151,152,152,152,152
        db 152,152,152,152,153,153,153,153,153,153,153,153,154,154,154,154,154,154,154,154,155,155,155,155,155,155,155,155,156,156,156,156
        db 156,156,156,156,157,157,157,157,157,157,157,157,158,158,158,158,158,158,158,158,159,159,159,159,159,159,159,159,128,128,128,128
FINE:   ds 8000h-FINE
        org 8000h
        include "ini.asm"
        include "perc.asm"
FINI:   ds 0A000h-FINI
