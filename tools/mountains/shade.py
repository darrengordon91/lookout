# Relief shading for the map, black with see-through, from open height tiles. Packed into one file.
import numpy as np,json,struct,io,os,math,urllib.request
from PIL import Image
from scipy import ndimage as nd
from concurrent.futures import ThreadPoolExecutor
def dem(z,x,y):
    p=f't/{z}_{x}_{y}.png'
    if not os.path.exists(p):
        try: d=urllib.request.urlopen(f'https://s3.amazonaws.com/elevation-tiles-prod/terrarium/{z}/{x}/{y}.png',timeout=60).read()
        except Exception as e: return np.zeros((256,256))
        open(p,'wb').write(d)
    a=np.asarray(Image.open(p).convert('RGB')).astype(np.float32); return a[...,0]*256+a[...,1]+a[...,2]/256-32768
def xy(z,lat,lon): n=2**z; return (lon+180)/360*n,(1-math.asinh(math.tan(math.radians(lat)))/math.pi)/2*n
out={}
def level(z,s,w,n,e,gain):
    x0,y0=map(int,xy(z,n,w)); x1,y1=map(int,xy(z,s,e)); Z=z+1
    ks=[(x,y) for y in range(2*y0-1,2*y1+3) for x in range(2*x0-1,2*x1+3)]
    with ThreadPoolExecutor(24) as ex: T=list(ex.map(lambda k:dem(Z,*k),ks))
    W=2*(x1-x0+1)+2; H=2*(y1-y0+1)+2
    g=np.vstack([np.hstack(T[r*W:(r+1)*W]) for r in range(H)]); sea=g<=0.3; g=np.maximum(g,0)
    lat=np.degrees(np.arctan(np.sinh(np.pi*(1-2*((2*y0-1)+np.arange(g.shape[0])/256)/2**Z)))); m=(40075016*np.cos(np.radians(lat))/2**Z/256)[:,None]
    s1=nd.gaussian_filter(g,1.0); gy,gx=np.gradient(s1); gx=gx/m*gain; gy=gy/m*gain
    nz=1/np.sqrt(1+gx*gx+gy*gy); L=np.array([-0.55,-0.6,0.58]); L=L/np.linalg.norm(L)
    lit=(-gx*L[0]-gy*L[1]+L[2])*nz; flat=L[2]
    d=np.clip((flat-lit)*0.95,0,0.62)+np.clip((1-nz)*0.55,0,.2)
    d[sea]=0; a=(np.clip(d,0,.66)*255); a=(np.round(a/9)*9).astype(np.uint8)
    for y in range(y0,y1+1):
        for x in range(x0,x1+1):
            t=a[256+(y-y0)*512:256+(y-y0+1)*512,256+(x-x0)*512:256+(x-x0+1)*512]
            if t.max()<9: continue
            im=Image.fromarray(np.dstack([np.zeros_like(t),t]),'LA'); 
            q=Image.fromarray((t//9).astype(np.uint8),'P'); q.putpalette([0]*768); b=io.BytesIO(); q.save(b,'PNG',transparency=bytes([min(255,i*9) for i in range(256)]),optimize=True); out[f'{z}/{x}/{y}']=b.getvalue()
    print(z,len(out),sum(map(len,out.values()))/1e6)
S=(54.5,-8.8,60.95,-0.6)
level(5,*S,9); level(6,*S,7); level(7,*S,5); level(8,*S,3.4)
A=(57.98,-5.50,58.32,-4.72)
level(9,57.6,-5.9,58.7,-4.2,2.6); level(10,*A,2.1); level(11,*A,1.7)
B=(55.42,-3.62,55.80,-2.90)  # round Peebles
level(9,55.2,-4.0,56.0,-2.5,2.6); level(10,*B,2.1); level(11,*B,1.7)
idx={};o=0;blob=b''
for k,v in out.items(): idx[k]=[o,len(v)];o+=len(v);blob+=v
j=json.dumps(idx,separators=(',',':')).encode(); open('shade.bin','wb').write(struct.pack('<I',len(j))+j+blob); print(os.path.getsize('shade.bin')/1e6)
# seamless mist, 512 px
rng=np.random.default_rng(4); f=np.zeros((512,512))
for s,w in((90,1),(45,.6),(22,.3),(10,.12)): n=nd.gaussian_filter(rng.standard_normal((512,512)),s,mode='wrap'); f+=w*n/n.std()
f=(f-f.min())/(f.max()-f.min()); a=(np.clip((f-.35)*1.5,0,1)*70).astype(np.uint8)
Image.fromarray(np.dstack([np.full_like(a,60),a]),'LA').save('mist.png',optimize=True); print(os.path.getsize('mist.png'))
im=Image.new('RGBA',(512*3,512*3),'white'); x0,y0=map(int,xy(7,59,-6.2))
for i in range(3):
    for j2 in range(3):
        k=f'7/{x0+i}/{y0+j2}'
        if k in out: t=Image.open(io.BytesIO(out[k])).convert('RGBA'); im.alpha_composite(t,(i*512,j2*512))
im.convert('RGB').resize((900,900)).save('shade_prev.jpg')
