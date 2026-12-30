# Ferrari sterzata: finestra di 48 punti centrata sull'auto (prima 6:54, tagliava il fianco). Scrive ferlat.pkl: vecchi -> nuovi
import os,sys,pickle
os.environ['T']='1'
s=open('./msxtr/dati_tr.py').read()
a="exec(compile(s,'dati_tr','exec')";assert s.count(a)==1
s=s.replace(a,r'''
q_="    FF=[[(dx,dy,due(q,Df)[0]) for dx,dy,q in AUT[k][0]] for k in range(5)]\n";assert s.count(q_)==1
i_=s.index(q_)
s=s[:i_]+q_+"""    import numpy as _n
    _R=_n.load('./msxtr/fer.npy');_W={0:9,4:3};NU={}
    for _k,_w in _W.items():
        _c=celle(_R[_k][:,_w:_w+48],30-_w,32);NU[_k]=[(dx,dy,due(q,Df)[0]) for dx,dy,q in _c]
    FFo=pickle.load(open('./msxtr/comune_tr.pkl','rb'))[3]
    pickle.dump((FFo,FF,NU),open('./msxtr/ferlat.pkl','wb'));print('fatto',[len(NU[k]) for k in NU]);sys.exit()
"""+s[i_:]
'''+a)
os.chdir('./msxtr');sys.argv=['dati_tr.py'];exec(compile(s,'x','exec'),{'__name__':'__main__','__file__':'./msxtr/dati_tr.py'})
