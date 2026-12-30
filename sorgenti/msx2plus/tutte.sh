cd ./msx2p/g15
f(){ T=$1 python3 dati_t.py > t_$1.log 2>&1 || { echo "ERRORE $1"; tail -3 t_$1.log; }
d=t$(printf %02d $1); printf '        org 0C000h\n        include "dati.asm"\nF1:     ds 0CF0Eh-$,255\n        include "cuci.asm"\n        ds 0D000h-$,255\n        ds 0D800h-$,255\n        include "dat2.asm"\nF2:     ds 0E000h-$,255\n' > $d/tappa.asm; (cd $d; pasmo tappa.asm tappa.bin tappa.sym | head -3; echo "$1 $(grep modo ../t_$1.log) $(grep '^F[12]\s' tappa.sym | tr '\n' ' ') $(stat -c %s tappa.bin banchi.bin | tr '\n' ' ')"); }
export -f f; printf '%s\n' ${@:-1 2 3 4 5 6 7 8 9 10 11 12 13 14 15} | xargs -P 2 -I{} bash -c 'f {}'
