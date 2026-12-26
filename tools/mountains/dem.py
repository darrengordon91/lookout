import numpy as np,math,os,urllib.request,io
from PIL import Image
from concurrent.futures import ThreadPoolExecutor
Z=13
def tile(x,y):
    p=f't/{Z}_{x}_{y}.png'
    if not os.path.exists(p):
        os.makedirs('t',exist_ok=True); open(p,'wb').write(urllib.request.urlopen(f'https://s3.amazonaws.com/elevation-tiles-prod/terrarium/{Z}/{x}/{y}.png',timeout=60).read())
    a=np.asarray(Image.open(p).convert('RGB')).astype(float); return a[...,0]*256+a[...,1]+a[...,2]/256-32768
def px(lat,lon):
    n=256*2**Z; return (lon+180)/360*n,(1-math.asinh(math.tan(math.radians(lat)))/math.pi)/2*n
def grid(lat,lon,half,N):
    """N x N heights, half in metres, row 0 = north"""
    from scipy.ndimage import map_coordinates
    dlat=half/111320; dlon=half/(111320*math.cos(math.radians(lat)))
    x0,y0=px(lat+dlat,lon-dlon); x1,y1=px(lat-dlat,lon+dlon)
    tx0,ty0,tx1,ty1=int(x0//256),int(y0//256),int(x1//256),int(y1//256)
    ks=[(x,y) for y in range(ty0,ty1+1) for x in range(tx0,tx1+1)]
    with ThreadPoolExecutor(12) as e: ts=dict(zip(ks,e.map(lambda k:tile(*k),ks)))
    big=np.vstack([np.hstack([ts[(x,y)] for x in range(tx0,tx1+1)]) for y in range(ty0,ty1+1)])
    X=np.linspace(x0,x1,N)-tx0*256-.5; Y=np.linspace(y0,y1,N)-ty0*256-.5
    return map_coordinates(big,np.meshgrid(Y,X,indexing='ij'),order=1,mode='nearest')
H={'suilven':(58.115,-5.13707,731,3600),'canisp':(58.12064,-5.05264,847,3600),'quinag':(58.2075,-5.0480,809,4300),'conival':(58.13536,-4.88398,987,3600),'benmore':(58.13831,-4.85815,998,3600),'culmor':(58.05798,-5.1168,849,3600),'stac':(58.044,-5.20881,612,3000)}
if __name__=='__main__':
    for k,(a,o,h,half) in H.items():
        g=grid(a,o,half,361); i=np.unravel_index(g.argmax(),g.shape); print(k,h,'max',round(g.max()),'at',i,'centre',round(g[165:196,165:196].max()),'min',round(g.min(),1)); np.save(k+'.npy',g)
