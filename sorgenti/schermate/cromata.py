# scritta cromata: Russo One (OFL)
import numpy as np
from PIL import Image,ImageDraw,ImageFont
D='./arco2/ft/';K=4
def M(t,f,dim,x,y,sk=0,anchor='mm'):
    im=Image.new('L',(256*K,212*K),0);ImageDraw.Draw(im).text((x*K,y*K),t,font=ImageFont.truetype(D+f,dim*K),fill=255,anchor=anchor)
    if sk: im=im.transform(im.size,Image.AFFINE,(1,sk,-sk*y*K,0,1,0),Image.BICUBIC)
    return np.asarray(im.resize((256,212),Image.BOX))/255.
def su(a,m,c): 
    m=m[...,None];a[:]=a*(1-m)+np.asarray(c,float)*m
def largo(m,n):
    for _ in range(n): m=np.maximum.reduce([m,np.roll(m,1,0),np.roll(m,-1,0),np.roll(m,1,1),np.roll(m,-1,1)])
    return m
def cromo(m,y0,y1):
    yy=np.mgrid[0:212,0:256][0];t=np.clip((yy-y0)/(y1-y0),0,1)
    s=[(0,(40,80,190)),(.25,(120,190,255)),(.48,(250,252,255)),(.52,(60,20,70)),(.62,(150,40,90)),(.82,(255,150,70)),(1,(255,240,170))]
    return np.stack([np.interp(t,[x for x,_ in s],[c[i] for _,c in s]) for i in range(3)],-1)
def tubo(a,m,c,al=.55):
    im=Image.fromarray((largo(m,2)*255).astype(np.uint8))
    from PIL import ImageFilter
    g=np.asarray(im.filter(ImageFilter.GaussianBlur(5)))/255.;su(a,np.clip(g*al*1.6,0,1),c)
def A(fondo):
    a=fondo.astype(float)
    m=M('OUT RUN','russo-one.ttf',50,130,46,.22);tubo(a,m,(255,60,170));su(a,largo(m,3),(30,8,52));su(a,largo(m,1),(255,255,255));su(a,m,cromo(m,28,64))
    for x,y in ((38,30),(203,34)):
        for d in range(-6,7): 
            w=1-abs(d)/7;a[y,x+d]=a[y,x+d]*(1-w)+255*w;a[y+d,x]=a[y+d,x]*(1-w)+255*w
    return np.clip(a,0,255).astype(np.uint8)
