import json,numpy as np,math
from dem import grid
from scipy import ndimage as nd
from shapely.geometry import shape,Polygon,MultiPolygon,Point,box
from shapely.ops import unary_union
from shapely import affinity
from PIL import Image,ImageDraw
# --- skyline: outline of each hill seen side on, all to one scale. az = direction you look, half width, metres
V={'Suilven':(58.1125,-5.1300,731,25,1900),'Canisp':(58.12064,-5.05264,847,40,2300),'Quinag':(58.2075,-5.0480,809,90,2900),'Conival':(58.13536,-4.88398,987,60,2100),'Ben More Assynt':(58.13831,-4.85815,998,330,2300),'Cùl Mòr':(58.05798,-5.1168,849,60,2300),'Stac Pollaidh':(58.044,-5.20881,612,0,1700)}
sky={}
for k,(a,o,h,az,w) in V.items():
    n=401; g=grid(a,o,3200,n); r=nd.rotate(g,az,reshape=False,order=1,mode='nearest'); m=6400/(n-1); c=n//2; hw=int(w/m); d=int(1100/m)
    s=r[c-d:c+d,c-hw:c+hw+1].max(0); s=nd.gaussian_filter1d(s,0.8); s=s*(h/s.max())
    x=np.linspace(0,1,64); p=np.interp(x,np.linspace(0,1,len(s)),s); sky[k]=dict(width=2*w,h=[int(round(v)) for v in p])
json.dump(sky,open('sky.json','w'),ensure_ascii=False)
im=Image.new('RGB',(1500,900),'white');D=ImageDraw.Draw(im);y=0
for i,(k,s) in enumerate(sky.items()):
    X=20+(i%4)*370;Y=400+(i//4)*420;sc=350/5800
    pts=[(X+j/63*s['width']*sc,Y-v*sc*1.6) for j,v in enumerate(s['h'])]; D.polygon(pts+[(pts[-1][0],Y),(X,Y)],fill='black'); D.text((X,Y+8),k.encode('latin1','ignore').decode('latin1'),fill='black')
im.save('sky.png')
# --- areas
L=json.load(open('lad.json')); lad={f['properties']['LAD13NM']:shape(f['geometry']).buffer(0) for f in L['features']}
def parts(g): return list(g.geoms) if g.geom_type.startswith('Multi') else [g]
K=math.cos(math.radians(57)); 
isl=[];main={}
for n,g in lad.items(): 
    for p in parts(g):
        if n in('Eilean Siar','Orkney Islands','Shetland Islands') : isl.append(p)
        elif n in('Highland','Argyll and Bute','North Ayrshire') and p.area<0.5 and p.area!=max(q.area for q in parts(g)): isl.append(p)
        else: main.setdefault(n,[]).append(p)
G={'Highlands':['Highland'],'Argyll':['Argyll and Bute'],'Aberdeenshire and Moray':['Aberdeenshire','Aberdeen City','Moray'],'Perthshire, Angus and Fife':['Perth and Kinross','Angus','Dundee City','Fife'],'Stirling and the Forth':['Stirling','Clackmannanshire','Falkirk'],'Edinburgh and the Lothians':['City of Edinburgh','East Lothian','Midlothian','West Lothian'],'The Borders':['Scottish Borders']}
used=sum(G.values(),[]); G['South and west']=[n for n in main if n not in used]
def sm(g,b,t): # soften
    g=affinity.scale(g,K,1,origin=(0,0)); g=g.buffer(b).buffer(-2*b).buffer(b).simplify(t); return affinity.scale(g,1/K,1,origin=(0,0))
out=[]
def emit(id,name,level,g,minA):
    ps=[p for p in parts(g) if p.area>minA]; ps.sort(key=lambda p:-p.area)
    big=ps[0]; q=big.representative_point(); c=big.centroid; q=c if big.contains(c) else q
    out.append(dict(id=id,name=name,level=level,lat=round(q.y,4),lon=round(q.x,4),rings=[[[round(y,4),round(x,4)] for x,y in p.exterior.coords[:-1]] for p in ps]))
for n,ls in G.items(): emit(n,n,0,sm(unary_union([p.buffer(0.002) for l in ls for p in main[l]]),0.006,0.006),0.004)
emit('Skye and the islands','Skye and the islands',0,sm(unary_union(isl),0.004,0.006),0.006)
hl=unary_union([p for p in main['Highland']]+isl)
# inland lines follow lochs and watersheds between the places; coast is the real coast
A={'stoer':('Stoer',[(-5.45,58.30),(-5.13,58.30),(-5.17,58.235),(-5.235,58.205),(-5.295,58.178),(-5.45,58.178)]),
'lochinver':('Lochinver',[(-5.45,58.178),(-5.295,58.178),(-5.235,58.205),(-5.17,58.200),(-5.155,58.165),(-5.185,58.138),(-5.235,58.110),(-5.45,58.110)]),
'quinag':('Quinag and Kylesku',[(-5.13,58.30),(-5.00,58.268),(-4.90,58.262),(-4.835,58.225),(-4.88,58.195),(-4.965,58.187),(-5.05,58.187),(-5.155,58.178),(-5.17,58.200),(-5.235,58.205),(-5.17,58.235)]),
'inchnadamph':('Inchnadamph',[(-5.155,58.178),(-5.05,58.187),(-4.965,58.187),(-4.88,58.195),(-4.80,58.165),(-4.815,58.105),(-4.90,58.075),(-4.985,58.075),(-5.005,58.12),(-5.01,58.155),(-5.09,58.170)]),
'suilven':('Suilven and Canisp',[(-5.155,58.178),(-5.09,58.170),(-5.01,58.155),(-5.005,58.12),(-4.985,58.075),(-5.075,58.085),(-5.17,58.093),(-5.235,58.110),(-5.185,58.138),(-5.155,58.165)]),
'coigach':('Coigach and Knockan',[(-5.45,58.110),(-5.235,58.110),(-5.17,58.093),(-5.075,58.085),(-4.985,58.075),(-4.96,58.045),(-5.02,58.015),(-5.13,58.010),(-5.25,58.012),(-5.45,58.02)])}
K=math.cos(math.radians(58.15)); subs={}
for id,(n,pl) in A.items():
    g=Polygon(pl).intersection(hl); g=max(parts(g),key=lambda p:p.area) if id!='x' else g
    g=affinity.scale(g,K,1,origin=(0,0)).buffer(-0.0035,join_style=1).buffer(0.0035,join_style=1)
    g=max(parts(g),key=lambda p:p.area).simplify(0.0004); g=affinity.scale(g,1/K,1,origin=(0,0)); subs[id]=g; emit(id,n,1,g,0)
json.dump(out,open('areas.json','w'),ensure_ascii=False,separators=(',',':'))
print([(a['name'],len(a['rings']),sum(map(len,a['rings'])),a['lat'],a['lon']) for a in out])
P={'ardvreck':(58.16645,-4.99394),'broch':(58.19555,-5.34214),'split':(58.18552,-5.33876),'bothy':(58.18717,-5.33466),'stoer':(58.24002,-5.40257),'hermit':(58.16858,-5.31345),'whiteshore':(58.14115,-5.24134),'Suilven':(58.115,-5.13707),'Quinag':(58.21506,-5.05053),'Stac Pollaidh':(58.044,-5.20881),'Ben More Assynt':(58.13831,-4.85815),'Conival':(58.13536,-4.88398),'Canisp':(58.12064,-5.05264),'Cùl Mòr':(58.05798,-5.1168),'bonecaves':(58.10834,-4.94156),'knockan':(58.03887,-5.06212),'oldman':(58.26139,-5.3825),'calda':(58.16398,-4.98685),'crofters':(58.24031,-5.22994),'lochinver':(58.15016,-5.24046),'eas':(58.20537,-4.92711),'kylesku':(58.25738,-5.02737)}
near={k:min(subs,key=lambda s:subs[s].distance(Point(o,a))) for k,(a,o) in P.items()}; print(near); json.dump(near,open('near.json','w'),ensure_ascii=False)
W=900
def draw(lv,bx,fn):
    im=Image.new('RGB',(W,W),'white');D=ImageDraw.Draw(im);kx=W/((bx[2]-bx[0])*math.cos(math.radians((bx[1]+bx[3])/2)));ky=kx;c=math.cos(math.radians((bx[1]+bx[3])/2))
    for a in out:
        if a['level']==lv:
            for r in a['rings']: D.polygon([((x-bx[0])*c*kx,(bx[3]-y)*ky) for y,x in r],fill='#eee',outline='black',width=2)
            D.text(((a['lon']-bx[0])*c*kx,(bx[3]-a['lat'])*ky),a['name'],fill='black')
    if lv:
        for k,(y,x) in P.items(): X,Y=(x-bx[0])*c*kx,(bx[3]-y)*ky; D.ellipse((X-4,Y-4,X+4,Y+4),fill='red')
    im.save(fn)
draw(1,(-5.5,57.98,-4.75,58.33),'a1.png'); draw(0,(-8,54.5,0.5,61),'a0.png')
