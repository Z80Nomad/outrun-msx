# strada: bordi sempre su punti interi rispetto al centro, e centro con una sola approssimazione: niente dentini
import numpy as np
N=112;U=(N-1-np.arange(N))/(N-1)
def forma(i,passo=1,coppia=False):
    """-> (mezza larghezza, bordo esterno, riga interna, spessore) in punti"""
    j=i//2*2 if coppia else i;W=4+j;r=lambda v:int(round(v/passo)*passo);return W,W+r(.13*W),r(.318*W),1 if W<34 else 2 if W<80 else 4
def curve(righe,mezzo):
    """65 curve: centro in unita' da 2 punti, 8.8; mezzo = arrotondamento"""
    o=b''
    for c in range(-32,33):
        dev=c/32*118*U**2
        for i in righe: o+=(int(round(((256+dev[i])/2+mezzo)*256))&65535).to_bytes(2,'little')
    return o
