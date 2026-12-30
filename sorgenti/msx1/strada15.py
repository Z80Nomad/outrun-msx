# come strada1, ma con 12 righe (r da -2 a 9: le prime due servono in salita)
import numpy as np
NR=12;KW=.09;LATK=15/128;SAB,COR,STR,LIN=0,1,2,3
def H(i): return 4+1.68*i if i>=0 else 4+i*.09
def linee(r,a,b):
    Q=np.zeros((8,512),np.uint8);x=np.arange(512)+.5
    for j in range(8):
        i=8*r+j;h=H(i+.5);c=a+(b-a)*(j+.5)/8;d=np.abs(x-c);Q[j][d<h+max(1.2,h*KW)]=COR;Q[j][d<h]=STR
        if r>0: Q[j][np.abs(d-h*.318)<max(.55,h*.017)]=LIN
    return Q
import strada1 as S
S.linee=linee
def blocco(r,d,s): return S.blocco(r,d,s)[0]
def curva(r): u=(10-r)/10;return 2.75*u*u if u<=1 else 2.75*(1+2*(u-1))
def nodo(C,L,r): return round((128+C*curva(r)-L*LATK*r)/2)
LATX=120
def pend():
    """pendenze esatte: stessi conti interi del gioco, per ogni curva e posizione"""
    CT=[[round((64+c*curva(r)/2)*256)+128 for r in range(-2,11)] for c in range(-32,33)];P=[0]*12
    for L in range(-LATX*256,LATX*256+1,32):
        v=L>>4;pas=v-(v>>4)
        for c in CT:
            l=2*pas;n=[]
            for k in range(13): n.append(((c[k]+l)>>8)&255);l-=pas
            for k in range(12): P[k]=max(P[k],abs((n[k+1]-n[k]+128)%256-128))
    return P
