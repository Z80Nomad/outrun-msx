N     equ 112
TB    equ 0D000h
RT0   equ 0E000h              ; tre tabelle dei registri: 224 byte l'una
RT1   equ 0E100h
RT2   equ 0E200h
R2T   equ 0E300h              ; pagina (striscia) di ogni riga
TA    equ 0E400h              ; sprite sopra: 32*4
BA    equ 0E500h              ; sprite sotto
V     equ 0E600h
        include "banchi.asm"
        include "tappe.asm"
        include "bivio.asm"
SOGLIA equ 412
SPS   equ V+0                 ; pila salvata
RTV   equ V+2                 ; tabella mostrata
RTP   equ V+4                 ; tabella pronta
RTN   equ V+6                 ; tabella in lavorazione
POS   equ V+8                 ; posizione (16 bit)
VEL   equ V+10                ; velocita' 8.8
LAT   equ V+12                ; laterale 8.8 con segno
CUR   equ V+14                ; curva -32..32
SKY   equ V+16                ; scorrimento cielo 8.8 in (SKY+1)=basso..; 16 bit punti*16
TAS   equ V+18                ; tasti
POSA  equ V+19
NT    equ V+20
NB    equ V+21
SCA   equ V+22                ; lato: blocco sopra mostrato 0/1
SCB   equ V+23
CONT  equ V+24
POSF  equ V+25
SKS   equ V+26                ; cielo mostrato (16 bit)
POSO  equ V+28                ; posizione della geometria in lavorazione
KVEL  equ V+30
TMP   equ V+32
PRO   equ V+34
FUM   equ V+36
PSA   equ V+42                ; posa per il disegno mostrato
PSN   equ V+43
SKN   equ V+44
AUTOG equ V+46
LIB   equ V+48                ; tabella libera
SKP   equ V+50
PSP   equ V+52
PBL   equ V+53                ; posa dei colori in ognuno dei due blocchi
OBX   equ V+56
OBY   equ V+58
OBK   equ V+59
CIFN  equ V+60
SL    equ V+62

NUM   equ V+64
OGN   equ V+68
OGZ   equ V+70
LATO  equ V+72
OL    equ V+80                ; fino a 7 pali: x(2) y misura*2
OLN   equ V+73
RESTO equ V+74
MAXT  equ 22
MAXB  equ 18
FASE  equ V+75
GIRC  equ V+76
LENTO equ V+77
BSTR  equ 24
PG6   equ V+79
MOT   equ V+112               ; 0 = quadro A, 1 = quadro B
URT   equ V+113
SEME  equ V+114
AL    equ V+120               ; due auto: posizione(2) corsia tinta velocita' riga x(2)
OC    equ V+140               ; oggetti auto, come OL + elenco
FP    equ V+160
MCN   equ V+184
MBA   equ V+185               ; dove si e' nella musica: banco, posto; ripresa; fine
MPA   equ V+186
MLB   equ V+188
MLP   equ V+189
MFB   equ V+191
MFP   equ V+192
MBB   equ V+194
MPB   equ V+195
MBK   equ V+197
CIFV  equ 0EB70h             ; 11 posti: 3 velocita', marcia, 5 contagiri, 2 tempo
CIFG  equ 0EB7Ch
MARCIA equ V+222             ; 0 bassa, 1 alta
SGO   equ V+223
STP   equ V+224
TIMU  equ V+242              ; tempo: unita' e decine
TIMD  equ V+243
TFR   equ V+244
LPOS  equ V+245

W     equ 0E700h
TAP   equ W                   ; tappa 1-15
NUOVA equ W+1                 ; tappa da caricare, 0 = nessuna
RAMO  equ W+2                 ; 0 sinistra, 1 destra
ARR   equ W+3                 ; 1 = al traguardo
LBK   equ W+4
SBK   equ W+5                 ; primo banco della tappa: dati, cielo (7), disegni (2)
OBP   equ W+6
OBV   equ W+8
TICM  equ W+9
BIV   equ W+10                ; 0 niente, 1 frecce, 2 ramo scelto
FERMI equ W+11
BTAP  equ 96
CIF   equ 96C0h               ; nell'ultimo banco del cielo
CRA   equ W+12                ; 1 = incidente
SPI   equ W+13                ; vista 1-7
GFA   equ W+14
GSL   equ W+15
LOB   equ W+16
GRAM  equ 0E800h
BLK   equ 0EB6Eh             ; lampeggio della marcia
JF    equ 0EB6Fh             ; da quanto e' premuto il pulsante A
NTAC  equ 0EB88h

LIBP    equ 0EBE8h            ; libreria degli oggetti grandi: come LIBS, visto da tutti
LIBT    equ 0EBE9h
DLR     equ 0EBEAh            ; tabella dei disegni lontani (registro 6): quella che si vede
PTN     equ 0EBEBh            ; quella del prossimo scambio
LNZ     equ 0EBECh            ; 1 = strada appena copiata
COSTO   equ 0EBEDh            ; 1 = elenco da mandare
TETV    equ 0EBEFh            ; tempo al massimo per lato
FRB     equ 0EBF7h            ; ultime frazioni scritte (0/80h)
FRQ     equ 0EBF8h            ; quelle della geometria pronta
