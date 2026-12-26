import sys,json,math,numpy as np
sys.path.insert(0,'/home/claude/lookout/tools/mountains')
from dem import grid
from scipy import ndimage as nd
from shapely.geometry import Polygon
from shapely import affinity
# Valleys round Peebles, split along the ridges between them. Seeds are points along each river.
la,lo,half,N=55.62,-3.02,44000,1101
g=grid(la,lo,half,N); g=nd.gaussian_filter(g,1.2)
S={'peebles':('Peebles',[(55.651,-3.188),(55.649,-3.221),(55.645,-3.16),(55.637,-3.128),(55.65,-3.25)]),
'eddleston':('Eddleston Water',[(55.672,-3.197),(55.69,-3.206),(55.713,-3.21),(55.74,-3.225)]),
'manor':('Manor Valley',[(55.632,-3.245),(55.61,-3.255),(55.58,-3.275),(55.55,-3.29)]),
'merlin':('Upper Tweed',[(55.629,-3.29),(55.612,-3.33),(55.597,-3.375),(55.57,-3.40),(55.54,-3.41)]),
'lyne':('Lyne Water',[(55.6505,-3.289),(55.665,-3.305),(55.69,-3.33),(55.72,-3.345)]),
'traquair':('Traquair and Innerleithen',[(55.62,-3.065),(55.613,-3.045),(55.60,-3.03),(55.64,-3.06),(55.62,-3.0),(55.59,-3.05)]),
'melrose':('Melrose and the Eildons',[(55.602,-2.72),(55.604,-2.68),(55.59,-2.655),(55.575,-2.65),(55.60,-2.76),(55.64,-2.68),(55.602,-2.60)]),
'yarrow':('Yarrow and Ettrick',[(55.505,-3.127),(55.53,-2.98),(55.55,-2.87),(55.45,-3.15),(55.48,-3.22),(55.47,-3.02)]),
'gala':('Gala Water',[(55.66,-2.82),(55.72,-2.86),(55.69,-2.90),(55.75,-2.90)])}
def cell(a,o):
    dl=half/111320; dn=half/(111320*math.cos(math.radians(la)))
    # rows are even in mercator, near enough here
    return int((la+dl-a)/(2*dl)*(N-1)),int((o-lo+dn)/(2*dn)*(N-1))
m=np.zeros((N,N),np.int32)
for i,(k,(n,ps)) in enumerate(S.items(),1):
    for p in ps:
        r,c=cell(*p); w=g[max(0,r-6):r+7,max(0,c-6):c+7]; q=np.unravel_index(w.argmin(),w.shape); m[max(0,r-6)+q[0],max(0,c-6)+q[1]]=i
# rivers that belong to nobody here: Clyde side, Lothians, Gala, Yarrow, Holms, Talla
for a,o in [(55.60,-3.52),(55.65,-3.45),(55.79,-3.30),(55.80,-3.10),(55.78,-3.0),(55.74,-2.98),(55.45,-3.42),(55.47,-3.5),(55.75,-3.42),(55.70,-3.08),(55.57,-2.83),(55.51,-2.68),(55.53,-2.62),(55.56,-2.50),(55.62,-2.42),(55.70,-2.50),(55.78,-2.60),(55.72,-2.76),(55.70,-2.62),(55.47,-2.75)]:
    r,c=cell(a,o)
    if 0<=r<N and 0<=c<N: m[r,c]=99
from skimage.segmentation import watershed
w=watershed(g,m)
from skimage.measure import find_contours
brd=Polygon([(o,a) for a,o in [x for x in json.load(open('/home/claude/lookout/Lookabout/areas.json')) if x['id']=='The Borders'][0]['rings'][0]]).buffer(0)
out=[];K=math.cos(math.radians(la));dl=half/111320;dn=half/(111320*K)
for i,(k,(n,ps)) in enumerate(S.items(),1):
    b=nd.gaussian_filter((w==i).astype(float),4)
    c=max(find_contours(np.pad(b,1),0.5),key=len)-1
    P=Polygon([(lo-dn+x/(N-1)*2*dn,la+dl-y/(N-1)*2*dl) for y,x in c]).buffer(0)
    if P.geom_type!='Polygon': P=max(P.geoms,key=lambda q:q.area)
    P=P.intersection(brd)
    if P.geom_type!='Polygon': P=max(P.geoms,key=lambda q:q.area)
    P=affinity.scale(P,K,1,origin=(0,0)).simplify(0.0008); P=affinity.scale(P,1/K,1,origin=(0,0)); q=P.representative_point() if not P.contains(P.centroid) else P.centroid
    out.append(dict(id=k,name=n,level=1,lat=round(q.y,4),lon=round(q.x,4),rings=[[[round(y,4),round(x,4)] for x,y in P.exterior.coords[:-1]]]))
json.dump(out,open('/home/claude/geo/tweed.json','w'))
from PIL import Image,ImageDraw
W=900;im=Image.fromarray(np.uint8(np.clip(g/850*255,0,255))).convert('RGB').resize((W,W));D=ImageDraw.Draw(im)
xy=lambda a,o:((o-lo+dn)/(2*dn)*W,(la+dl-a)/(2*dl)*W)
for a in out:
    D.polygon([xy(*p) for p in a['rings'][0]],outline='red'); D.text(xy(a['lat'],a['lon']),a['name'],fill='yellow')
P={'polish':(55.71219,-3.2169),'grave':(55.59666,-3.37567),'tinnis':(55.59599,-3.3639),'altar':(55.60806,-3.33955),'stobo':(55.62554,-3.29938),'viaduct':(55.64921,-3.22061),'tunnel':(55.64952,-3.2187),'cross':(55.65425,-3.1925),'fort':(55.65176,-3.29226),'lynekirk':(55.6515,-3.28592),'cheese':(55.5915,-3.02195),'rhymer':(55.5936,-2.6915),'wallace':(55.5860,-2.6496),'smail':(55.604,-2.576)}
from shapely.geometry import Point
near={}
for k,p in P.items():
    X,Y=xy(*p); D.ellipse((X-4,Y-4,X+4,Y+4),fill='cyan'); near[k]=[a['id'] for a in out if Polygon([(o,l) for l,o in a['rings'][0]]).contains(Point(p[1],p[0]))]
im.save('/home/claude/geo/tweed.png');print(near,[(a['id'],len(a['rings'][0])) for a in out])
