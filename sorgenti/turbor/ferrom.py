import pickle,sys,re
o,f,n=pickle.load(open('./msxtr/ferlat.pkl','rb'))
SC=4   # posa 4: i disegni 56-57 non devono avere byte 84-99, si scambiano le prime due celle
def corr(rom,verb=True):
    d=bytearray(open(rom,'rb').read());R={};D={}
    ok=lambda p:not any(84<=p[z]<=99 for z in range(0,32,2))
    for k in n:
        nd=list(n[k])
        if k==SC: nd[0],nd[1]=nd[1],nd[0]
        for a,b,e in zip(o[k],n[k],nd):
            assert a[1]==b[1]
            for (p,c),(p0,c2),(p2,_) in zip(a[2],b[2],e[2]):
                for x,y in ((p,p2),(c,c2)):
                    x,y=bytes(x),bytes(y)
                    if x!=y: assert R.get(x,y)==y,'conflitto';R[x]=y
                if ok(p) and not ok(p2): pass
    # tutti i posti si trovano prima, poi si scrive
    W=[]
    for x,y in R.items():
        i=d.find(x);m=0
        while i>=0: W.append((i,y));m+=1;i=d.find(x,i+1)
        if m<15: print('pochi',m,x.hex())
    # posti: 12, poi (dy+208, dx+128, disegno, 0, colore)
    t=0
    for k in n:
        xs=[(int(a[1])+208,int(a[0])+128,int(b[0])+128) for a,b in zip(o[k],(n[k] if k!=SC else [n[k][1],n[k][0]]+n[k][2:])) for _ in a[2]]
        pat=b'\\x0c'+b''.join(re.escape(bytes([y,x]))+b'.\\x00..' for y,x,_ in xs)
        for m in re.finditer(pat,bytes(d),re.S):
            t+=1
            for z,(y,x,nx) in enumerate(xs): W.append((m.start()+1+6*z+1,bytes([nx])))
            if k==SC:
                g=[bytes(d[m.start()+1+6*z+4:m.start()+1+6*z+6]) for z in range(4)]
                for z in range(4): W.append((m.start()+1+6*z+4,g[(z+2)%4]))
    print(rom,'pezzi',len(W),'tabelle posti',t)
    for i,y in W:d[i:i+len(y)]=y
    return d
if __name__=='__main__':
    for a in sys.argv[1:]: q=corr(a);open(a+'.nuova','wb').write(q)
