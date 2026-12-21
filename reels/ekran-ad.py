# Ekran kaydında Ana sayfadaki "Merhaba, Ceren" satırını "Merhaba, Deniz" yapar (kayıtlarda ad hep Deniz; Ceren, 21 Aralık).
# Uygulamanın yazı tipiyle (Outfit 800, 57,5 pt, -1,75 aralık; 1206 px genişlikteki iPhone kaydı) çizer; satırı her karede
# şablonla bulur, kaydırırken de izler. Kullanım: ffmpeg ile kareleri fr/<ad>/ altına çıkar, f0.png = satırın en üstte
# göründüğü bir kare; python3 ekran-ad.py <ad> → fr2/<ad>/ (sonra ffmpeg -framerate 60 ile videoya).
import numpy as np, glob, os, sys
from PIL import Image, ImageDraw, ImageFont
F='/home/user/solvato-ios/ios-native/Solvato/Resources/Fonts/Outfit_800ExtraBold.ttf'
f=ImageFont.truetype(F,57.5); TR=-1.75
def mask(txt):
    t=Image.new('L',(800,140),0); d=ImageDraw.Draw(t); x=10
    for ch in txt: d.text((x,10),ch,font=f,fill=255); x+=f.getlength(ch)+TR
    return np.asarray(t,dtype=float)/255
def dil(m,k=2):
    o=m.copy()
    for dy in range(-k,k+1):
        for dx in range(-k,k+1): o=np.maximum(o,np.roll(np.roll(m,dy,0),dx,1))
    return o
mC=mask('Merhaba, Ceren'); mD=mask('Merhaba, Deniz'); mE=np.clip(dil(mC),0,1)
r=np.where(mC.max(1)>0.5)[0]; c=np.where(mC.max(0)>0.5)[0]
ox=58-c.min(); oy=429-r.min()
f0=np.asarray(Image.open('f0.png').convert('RGB'),dtype=float)
ink=np.array([15,23,42.]); bg=np.array([246,247,249.])
T=f0.mean(2)[425:485,55:260]; T2=T[::2,::2]
def isle(src,dst):
    im=np.asarray(Image.open(src).convert('RGB'),dtype=float); g=im.mean(2); H=g.shape[0]
    pad=np.vstack([np.full((100,g.shape[1]),246.0),g])
    p2=pad[::2,55:260:2]
    best=(1e9,0)
    for y in range(0,550):
        e=np.abs(p2[y:y+30]-T2).mean()
        if e<best[0]: best=(e,y*2)
    y0b=best[1]; best=(1e9,0)
    for y in range(max(0,y0b-3),y0b+4):
        e=np.abs(pad[y:y+60,55:260]-T).mean()
        if e<best[0]: best=(e,y)
    err,y=best; dy=(y-100)-425
    out=im.copy(); hit=err<14
    if hit:
        y0=oy+dy; h,w=mC.shape; ys=max(0,y0); ye=min(H,y0+h)
        if ye>ys:
            sub=out[ys:ye, ox:ox+w]; W=sub.shape[1]
            e_=mE[ys-y0:ye-y0,:W][...,None]; d_=mD[ys-y0:ye-y0,:W][...,None]
            sub=sub*(1-e_)+bg*e_; sub=sub*(1-d_)+ink*d_
            out[ys:ye, ox:ox+W]=sub
    Image.fromarray(np.clip(out,0,255).astype(np.uint8)).save(dst)
    return round(err,1),y-100,hit
k=sys.argv[1]
os.makedirs('fr2/'+k,exist_ok=True)
fs=sorted(glob.glob('fr/%s/*.png'%k))
for i,s in enumerate(fs):
    e,y,h=isle(s,'fr2/%s/%05d.png'%(k,i+1))
    if i%8==0: print(i,e,y,h)
