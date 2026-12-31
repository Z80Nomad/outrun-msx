# prepara la cartella b2 (copia di g15) per l'inquadratura bassa: dati e strumenti
import re,os,subprocess
R_='./m2b/';D=R_+'b2/'
def ed(f,*c,base=D):
    s=open(base+f).read()
    for a,b,*n in c: n=n[0] if n else 1;assert s.count(a)==n,(f,s.count(a),a[:80]);s=s.replace(a,b)
    open(base+f,'w').write(s)
for f in os.listdir(D):
    if f.endswith(('.py','.sh')): s=open(D+f).read().replace('or/m2b/g15','or/m2b/b2').replace("'./msx2'","'./m2b/b2'");open(D+f,'w').write(s)
s=open(R_+'strada2.py').read()
i=s.index("tile={};nomi=");j=s.index("def tl(r,m)");k=s.index("for r in range(15):",j);l=s.index("# posti in memoria video",k)
s=s[:i]+"tile={}\n"+s[j:k]+s[l:s.index("if __name__=='__main__'")]
s=s.replace("N=112","N=83").replace("hw=np.array([4+.98*i for i in range(N)])","hw=np.array([float(np.floor(4+1.65*i+.5)) for i in range(N)])").replace("8*r+y-4","8*r+y-1")
open(D+'strada2.py','w').write(s)
ed('strada15.py',("sys.path.insert(0,'./msx2p/g15');import geom","def forma(i,_p=1): W=int(hw[i]);return W,W+max(1,round(.13*W)),round(.318*W),1 if W<34 else 2 if W<80 else 4\nclass geom: forma=staticmethod(forma)"),
 ("Z=np.array([4400/(i+4.3) for i in range(N)])","Z=np.array([4400/(i*111/82+4.3) for i in range(N)])"),("NR=5;M0,M1=-9,9","NR=3;M0,M1=-13,13"))
ed('bivio2.py',("8*r+y-4","8*r+y-1"),("8*k[0]+k[3]-4","8*k[0]+k[3]-1"))
ed('cieli2.py',("P2='./msx2p/g15/'","P2='./msx2p/b2/'"),("BY=67","BY=96"),
 (".crop((0,58,512,187)).resize((512,100),Image.LANCZOS)",".crop((0,58-37,512,187)).resize((512,129),Image.LANCZOS)"),
 (".crop((0,60,512,181)).resize((512,100),Image.LANCZOS)",".crop((0,60-35,512,181)).resize((512,129),Image.LANCZOS)"),
 ("y=np.arange(100)","y=np.arange(129)"),("(y-44)/14","(y-73)/14"),("(62-y)/12","(91-y)/12"),
 ("[18:56,:256]","[18:85,:256]"),("[BY:99]","[BY:128]"),("    if T==1: Gi[-4:]=PP[5]\n","    if T==1: Gi[-4:]=PP[5]\n    S[:3]=PP[8]                                          # tolleranza per il cambio del registro 23\n"),
 ("O[r*103:r*103+99","O[r*132:r*132+128"),("8*103,1030","8*132,1030"),("(2060,8*206)","(2060,8*264)"))
# il cielo in alto si scurisce verso il cruscotto
ed('cieli2.py',("    return a*w+med*(1-w)\n","    o=a*w+med*(1-w);d=np.clip((y-16)/24,0,1)[:,None,None];c=o[40:41].mean((0,1));l=max(1,c@[.3,.59,.11]);s_=c*min(1.,70/l);return o*d+s_*(1-d)\n"))
ed('dati15.py',("b0=bn(v5(S));b1=","s_=v5(S);assert len(s_)==80*128;b0=bn(s_[:8192]);b1="),("sp=bn(b'\\xff'*2048+","sp=bn(s_[8192:]+"),
 ("v=np.frombuffer(geom.curve(range(112),.5),'<u2').astype(int).reshape(65,112);v=(np.diff(v,axis=1,prepend=0)&65535).astype('<u2')",
  "U=1-np.arange(83)/82;v=np.round(((256+(np.arange(-32,33)/32)[:,None]*118*U**2)/2+.5)*256).astype(int);v=(np.concatenate([np.diff(v,axis=1,prepend=0),np.zeros((65,29),int)],1)&65535).astype('<u2')"),
 ("import bivio2 as Bv,strada15 as W,geom","import bivio2 as Bv,strada15 as W"))
s=open(D+'dati15.py').read();s=re.sub(r"open\('./msx2/banchi","open('./m2b/banchi",s);open(D+'dati15.py','w').write(s)
ed('bivio2.py',("    for i in range(0,R,2):\n        c2=co[i]+co[i+1]\n","    for i in range(R):\n        c2=co[i]\n"))
ed('raster15.py',("N=112;GR","N=83;IDX=[int(round(k*111/82)) for k in range(83)];GR"),("ld a,(ZST+%d)'%K","ld a,(ZST+%d)'%IDX[K]"),("if K==44:","if K==32:"))
s=open('./msx2p/cartello_b.py').read()
for a,b in (("yg=129+round(max(0,o)*81/111)","yg=128+round(max(0,o)*82/111)"),("124.7-51*s","123.7-51*s"),("range(y,129,k)","range(y,128,k)"),("while y<129:","while y<128:"),("range(y,113,-16)","range(y,112,-16)"),("while y>=114:","while y>=113:")): assert s.count(a)==1,a;s=s.replace(a,b)
open(D+'cartello_c.py','w').write(s)
ed('fai.sh',("python3 fai15.py || exit 1\npython3 ../toppa2.py || exit 1\n","python3 fai15.py || exit 1\ngrep -v NERO ./msx2p/b2/tappe.asm > tappe.asm\npython3 ../bassa_asm.py || exit 1\npython3 ../toppa2.py || exit 1\n"),("./arco2/cartello.py $PWD/ 16 8 13 99","cartello_c.py $PWD/ 0 8 13 129"))
