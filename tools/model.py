import bpy,math,random,numpy as np,sys
from mathutils import Matrix,Vector
random.seed(7);np.random.seed(7)
# ---------- stone atlas: 4x4 cells, each a different stone tone, fbm detail
def fbm(n,o=6,seed=1):
    r=np.random.default_rng(seed);a=np.zeros((n,n));amp=1
    for k in range(o):
        m=4*2**k;g=r.random((m,m));xs=np.linspace(0,m,n,endpoint=False);i=xs.astype(int);f=xs-i;f=f*f*(3-2*f);j=(i+1)%m
        A=g[np.ix_(i,i)]*(1-f)[None]+g[np.ix_(i,j)]*f[None];B=g[np.ix_(j,i)]*(1-f)[None]+g[np.ix_(j,j)]*f[None]
        a+=amp*(A*(1-f)[:,None]+B*f[:,None]);amp*=.55
    return (a-a.min())/(a.max()-a.min())
N=1024;h=fbm(N,7,3);h2=fbm(N,4,8)
def atlas(name,tones,var):
    im=np.ones((N,N,4),np.float32)
    for r in range(4):
        for c in range(4):
            t=np.array(tones[(r*4+c)%len(tones)])/255;s=np.s_[r*256:(r+1)*256,c*256:(c+1)*256]
            im[s][...,:3]=np.clip(t*(1-var+2*var*h[s][...,None])*(.86+.28*h2[s][...,None]),0,1)
    i=bpy.data.images.new(name,N,N);i.pixels.foreach_set(im.ravel());i.filepath_raw=f'/home/claude/look/m/{name}.png';i.file_format='PNG';i.save();return i
gy,gx=np.gradient(h*7);nm=np.dstack([-gx*3,-gy*3,np.ones_like(h)]);nm/=np.linalg.norm(nm,axis=2,keepdims=True)
ni=bpy.data.images.new('stone_n',N,N);ni.colorspace_settings.name='Non-Color';ni.pixels.foreach_set(np.dstack([nm*.5+.5,np.ones_like(h)]).astype(np.float32).ravel());ni.filepath_raw='/home/claude/look/m/stone_n.png';ni.file_format='PNG';ni.save()
def mat(n,img=None,col=(1,1,1),rough=.93,nrm=True):
    m=bpy.data.materials.new(n);m.use_nodes=True;t=m.node_tree;b=t.nodes['Principled BSDF'];b.inputs['Roughness'].default_value=rough;b.inputs['Base Color'].default_value=(*col,1)
    if img:
        x=t.nodes.new('ShaderNodeTexImage');x.image=img;t.links.new(x.outputs[0],b.inputs['Base Color'])
        if nrm:
            y=t.nodes.new('ShaderNodeTexImage');y.image=ni;z=t.nodes.new('ShaderNodeNormalMap');t.links.new(y.outputs[0],z.inputs['Color']);t.links.new(z.outputs[0],b.inputs['Normal'])
    return m
class Bld:
    def __init__(s):s.v=[];s.f=[];s.uv=[];s.m=[]
    def block(s,M,dx,dy,dz,mi=0,bev=.12,jit=.06):
        """box centred at M; chamfered front outline, slightly irregular"""
        b=min(dx,dy,dz)*bev;P=[]
        for sy in(-1,1):
            for sx,sz in((-1,-1),(1,-1),(1,1),(-1,1)):
                e=b if sy<0 else 0
                P.append(Vector((sx*(dx/2-e)+random.uniform(-1,1)*dx*jit*.5,sy*dy/2,sz*(dz/2-e)+random.uniform(-1,1)*dz*jit*.5)))
        mid=[Vector((P[i+4].x,-dy/2+b,P[i+4].z)) for i in range(4)]
        k=len(s.v);s.v+=[M@p for p in P[:4]]+[M@p for p in mid]+[M@p for p in P[4:]]
        c=random.randrange(16);u0=(c%4)/4+.02+random.random()*.08;v0=(c//4)/4+.02+random.random()*.08;su=.12/max(dx,dz)
        F=[(0,1,2,3)]+[(i,4+i,4+(i+1)%4,(i+1)%4) for i in range(4)]+[(4+i,8+i,8+(i+1)%4,4+(i+1)%4) for i in range(4)]+[(11,10,9,8)]
        L=[(p.x,p.z) for p in P[:4]]+[(p.x,p.z) for p in mid]+[(p.x*.9,p.z*.9) for p in P[4:]]
        for q in F:
            q=q if q!=F[0] else q
            s.f.append([k+i for i in q]);s.m.append(mi);s.uv+=[(u0+.06+L[i][0]*su,v0+.06+L[i][1]*su) for i in q]
    def poly(s,pts,mi,uvs=.05):
        k=len(s.v);s.v+=[Vector(p) for p in pts];s.f.append(list(range(k,k+len(pts))));s.m.append(mi);s.uv+=[((p[0]+p[1])*uvs%.2+.02,p[2]*uvs%.2+.02) for p in pts]
    def box(s,c,d,mi):
        M=Matrix.Translation(c);x,y,z=[v/2 for v in d];P=[(-x,-y,-z),(x,-y,-z),(x,y,-z),(-x,y,-z),(-x,-y,z),(x,-y,z),(x,y,z),(-x,y,z)]
        for q in((0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7),(4,5,6,7),(3,2,1,0)):s.poly([M@Vector(P[i]) for i in q],mi)
    def obj(s,n,ms):
        me=bpy.data.meshes.new(n);me.from_pydata(s.v,[],s.f);u=me.uv_layers.new(name='st');u.data.foreach_set('uv',[c for p in s.uv for c in p])
        for m in ms:me.materials.append(m)
        me.polygons.foreach_set('material_index',s.m);me.update();
        import bmesh;bm=bmesh.new();bm.from_mesh(me);bmesh.ops.recalc_face_normals(bm,faces=bm.faces);bm.to_mesh(me);bm.free()
        o=bpy.data.objects.new(n,me);bpy.context.collection.objects.link(o);return o
def clear():
    for o in list(bpy.data.objects):bpy.data.objects.remove(o)
def face(o,u,n):  # frame: x along wall, y inward (block front faces -y => outward), z up
    u=Vector(u);n=Vector(n);M=Matrix((u,-n,Vector((0,0,1)))).transposed().to_4x4();M.translation=Vector(o);return M
def wall(b,o,u,n,W,H,ops=(),ch=(.26,.42),lw=(.38,.95),depth=.32,mi=0,top=None,bat=0):
    """random coursed rubble on a plane. ops: (x,z,w,h) openings. top(x)->max z"""
    F=face(o,u,n);z=0
    while z<H-.05:
        c=min(random.uniform(*ch),H-z);x=-random.uniform(0,.3)
        while x<W:
            l=random.uniform(*lw);x0=max(0,x);x1=min(W,x+l);x+=l
            if x1-x0<.08:continue
            cx=(x0+x1)/2;cz=z+c/2
            if top and cz>top(cx)-.05:continue
            seg=[(x0,x1)]
            for ox,oz,ow,oh in ops:
                if z+c>oz+.03 and z<oz+oh-.03:
                    ns=[]
                    for a,q in seg:
                        if q<=ox or a>=ox+ow:ns.append((a,q))
                        else:
                            if a<ox-.06:ns.append((a,ox))
                            if q>ox+ow+.06:ns.append((ox+ow,q))
                    seg=ns
            for a,q in seg:b.block(F@Matrix.Translation(((a+q)/2,random.uniform(-.02,.05)+depth/2-.12,cz)),q-a-.025,depth,c-.022,mi)
        z+=c
    for ox,oz,ow,oh in ops:
        P=[F@Vector(p) for p in((ox,.16,oz),(ox+ow,.16,oz),(ox+ow,.16,oz+oh),(ox,.16,oz+oh))];b.poly(P,3)
        if ow>.3:
            for sx in(-1,1):
                k=max(2,round(oh/.38))
                for i in range(k):b.block(F@Matrix.Translation((ox+(0 if sx<0 else ow)+sx*.09,.03,oz+(i+.5)*oh/k)),.2 if i%2 else .3,.34,oh/k-.02,1,.08,.02)
            for zz in(oz-.09,oz+oh+.1):b.block(F@Matrix.Translation((ox+ow/2,.02,zz)),ow+.5,.36,.2,1,.08,.02)
def roof(b,x0,x1,yc,hw,z,rise,ax='x'):
    """gabled roof, ridge along x (or y), stone slabs"""
    L=math.hypot(hw,rise);n=int(L/.34)
    for s in(-1,1):
        for r in range(n+1):
            t=(r+.3)/(n+.4);x=x0-random.random()*.3
            while x<x1:
                w=random.uniform(.32,.6);a,q=max(x0,x),min(x1,x+w);x+=w
                if q-a<.08:continue
                ang=math.atan2(rise,hw);R=Matrix.Rotation(-s*ang,4,'X') if ax=='x' else Matrix.Rotation(s*ang,4,'Y')
                py=s*hw*(1-t);pz=z+rise*t+.05
                M=Matrix.Translation(((a+q)/2,yc+py,pz) if ax=='x' else (yc+py,(a+q)/2,pz))@R
                d=(q-a-.015,.52,.05) if ax=='x' else (.52,q-a-.015,.05)
                k=len(b.v);X,Y,Z=[v/2 for v in d];cs=[(-X,-Y,Z),(X,-Y,Z),(X,Y,Z),(-X,Y,Z),(-X,-Y,-Z),(X,-Y,-Z),(X,Y,-Z),(-X,Y,-Z)];tl=Matrix.Rotation((.05*s) if ax=='x' else -.05*s,4,'X' if ax=='x' else 'Y')
                b.v+=[M@tl@Vector(c) for c in cs];c=random.randrange(16);u0,v0=(c%4)/4+.03,(c//4)/4+.03
                for f in((0,1,2,3),(4,5,1,0),(5,6,2,1),(6,7,3,2),(7,4,0,3)):
                    b.f.append([k+i for i in f]);b.m.append(2);b.uv+=[(u0+.17*(i in(1,2)),v0+.17*(j>1)) for j,i in enumerate(f)]
# ---------- materials
wallT=[(126,121,112),(142,134,121),(112,110,106),(152,141,124),(118,112,104),(134,122,108),(103,104,103),(146,130,114),(128,126,120),(138,119,102)]
stone=mat('Stone',atlas('stone',wallT,.42));dress=mat('Dressed',atlas('dressed',[(168,154,132),(158,144,122),(174,162,142)],.2));slab=mat('Slab',atlas('slab',[(84,86,88),(74,78,82),(96,95,92),(68,72,74),(88,84,80)],.35))
dark=mat('Dark',col=(.012,.013,.015),rough=.6);earth=mat('Earth',atlas('earth',[(92,98,62),(82,90,56),(104,104,70)],.4),nrm=False);wood=mat('Wood',atlas('wood',[(112,84,58),(98,72,50),(124,95,66)],.3))
MS=[stone,dress,slab,dark,earth,wood]
def mound(b,rx,ry,h,seed=1):
    r=random.Random(seed);n=48;rg=[(0,0),(.55,0),(.8,-.12),(1,-.55)];V=[]
    for t,d in rg[1:]:
        V.append([(rx*t*math.cos(a)*(1+.05*math.sin(3*a+seed)*t),ry*t*math.sin(a)*(1+.06*math.sin(2*a)*t),d*h+r.uniform(-.04,.04)*(t>.6)) for a in [2*math.pi*i/n for i in range(n)]])
    b.poly(V[0],4,.02)
    for q in range(2):
        for i in range(n):j=(i+1)%n;b.poly([V[q+1][i],V[q+1][j],V[q][j],V[q][i]],4,.02)
# ---------- ARDVRECK  keep 12 (E-W) x 10 (N-S), stair tower at SE
def ardvreck():
    b=Bld();W,D,H=12.,10.,11.6;x0,y0=-W/2,-D/2;ri=4.6
    b.box((0,0,H/2),(W-.36,D-.36,H),3)
    g=lambda half:(lambda x:H+ri*(1-abs(x-half)/half))
    S=[(1.4,.75,.16,.5),(3.6,.75,.16,.5),(5.8,.75,.16,.5),(1.7,4.1,.75,1.15),(4.6,4.1,.75,1.15),(1.9,7.2,.65,1.),(5.,7.2,.65,1.),(3.3,9.6,.5,.75)]
    wall(b,(x0,y0,0),(1,0,0),(0,-1,0),W,H,S)
    wall(b,(-x0,-y0,0),(-1,0,0),(0,1,0),W,H,[(2,4.1,.75,1.15),(5.6,4.1,.75,1.15),(9,4.1,.75,1.15),(3,7.2,.65,1.),(8,7.2,.65,1.)])
    wall(b,(x0,-y0,0),(0,-1,0),(-1,0,0),D,H+ri,[(2.6,.9,.16,.5),(6.6,4.1,.75,1.15),(3,7.2,.65,1.),(4.75,12.3,.5,.75)],top=g(D/2))
    wall(b,(-x0,y0,0),(0,1,0),(1,0,0),D,H+ri,[(6.6,4.1,.75,1.15),(6.6,7.2,.65,1.),(4.75,12.3,.5,.75)],top=g(D/2))
    for sx in(-1,1):
        X=sx*(W/2-.3);P=[(X,-D/2+.2,H),(X,D/2-.2,H),(X,0,H+ri-.25)];b.poly(P if sx<0 else P[::-1],3)
        n=11
        for s in(-1,1):
            for i in range(n):b.block(Matrix.Translation((sx*(W/2-.25),s*D/2*(1-(i+.45)/n),H+ri*(i+.45)/n+.16))@Matrix.Rotation(math.pi/2*sx,4,'Z'),D/2/n+.1,.72,.46,1,.06,.02)
        b.block(Matrix.Translation((sx*(W/2-.6),0,H+ri+.7)),1.1,1.0,2.0,0);b.block(Matrix.Translation((sx*(W/2-.6),0,H+ri+1.75)),1.3,1.2,.18,1)
    roof(b,x0+.55,-x0-.55,0,D/2+.18,H-.05,ri)
    # round stair tower
    R=2.35;cx,cy=W/2+.35,y0-.35;TH=9.4;z=0
    while z<TH:
        c=random.uniform(.26,.4);a=random.random()
        while a<2*math.pi+.0:
            l=random.uniform(.36,.75);da=l/R;am=a+da/2;p=Vector((cx+(R-.12)*math.cos(am),cy+(R-.12)*math.sin(am),z+c/2));a+=da
            if p.x<W/2-.1 and p.y>y0+.1:continue
            slit=abs(((am+math.pi/4+.35)%(2*math.pi)))<.09 and any(q<z+c/2<q+.8 for q in(2.6,5.4,8));door=z+c<1.95 and abs((am-math.pi*1.27)%(2*math.pi))<.24
            if slit or door:continue
            b.block(Matrix.Translation(p)@Matrix.Rotation(am+math.pi/2,4,'Z'),l-.02,.3,c-.02,0)
        z+=c
    n=40
    for i in range(n):a,q=2*math.pi*i/n,2*math.pi*(i+1)/n;r=R-.3;b.poly([(cx+r*math.cos(a),cy+r*math.sin(a),0),(cx+r*math.cos(q),cy+r*math.sin(q),0),(cx+r*math.cos(q),cy+r*math.sin(q),TH+.5),(cx+r*math.cos(a),cy+r*math.sin(a),TH+.5)],3)
    # corbels to square cap house
    hs=2.6
    for k in range(4):
        r=R+.1+k*.17;m=44
        for i in range(m):
            a=2*math.pi*(i+.5*(k%2))/m;s=min(1/max(abs(math.cos(a)),1e-6),1/max(abs(math.sin(a)),1e-6));rr=min(hs*s*.98,r+(s-1)*hs*k/3.2)
            b.block(Matrix.Translation((cx+rr*math.cos(a),cy+rr*math.sin(a),TH-.55+k*.26))@Matrix.Rotation(a+math.pi/2,4,'Z'),2*math.pi*rr/m-.02,.55,.25,1,.1,.02)
    z0=TH+.45;ch=4.3;b.box((cx,cy,z0+ch/2),(2*hs-.36,2*hs-.36,ch),3);r2=2.7
    wall(b,(cx-hs,cy-hs,z0),(1,0,0),(0,-1,0),2*hs,ch,[(2.2,1.5,.6,.95)])
    wall(b,(cx+hs,cy+hs,z0),(-1,0,0),(0,1,0),2*hs,ch,[(1.2,1.5,.5,.8)])
    wall(b,(cx+hs,cy-hs,z0),(0,1,0),(1,0,0),2*hs,ch+r2,[(2.3,1.5,.6,.95)],top=lambda x:ch+r2*(1-abs(x-hs)/hs))
    wall(b,(cx-hs,cy+hs,z0),(0,-1,0),(-1,0,0),2*hs,ch+r2,[(2.9,1.5,.5,.8)],top=lambda x:ch+r2*(1-abs(x-hs)/hs))
    for sx in(-1,1):
        X=cx+sx*(hs-.28);P=[(X,cy-hs+.2,z0+ch),(X,cy+hs-.2,z0+ch),(X,cy,z0+ch+r2-.2)];b.poly(P,3)
        for s in(-1,1):
            for i in range(6):b.block(Matrix.Translation((cx+sx*(hs-.22),cy+s*hs*(1-(i+.45)/6),z0+ch+r2*(i+.45)/6+.14))@Matrix.Rotation(math.pi/2*sx,4,'Z'),hs/6+.1,.62,.42,1,.06,.02)
    roof(b,cx-hs+.45,cx+hs-.45,cy,hs+.15,z0+ch-.05,r2)
    # small corbelled turret in re-entrant angle (south face)
    tx,ty,tr=cx-hs-.25,y0-.15,.85
    for k in range(5):
        rr=.25+k*.16
        for i in range(12):a=-math.pi+math.pi*(i+.5)/12;b.block(Matrix.Translation((tx+rr*math.cos(a),ty+rr*math.sin(a),7.4+k*.24))@Matrix.Rotation(a+math.pi/2,4,'Z'),math.pi*rr/12+.02,.4,.23,1,.1,.02)
    z=8.55
    while z<13.4:
        for i in range(8):a=-math.pi+math.pi*(i+.5+.25*random.random())/8;b.block(Matrix.Translation((tx+tr*math.cos(a),ty+tr*math.sin(a),z+.16))@Matrix.Rotation(a+math.pi/2,4,'Z'),math.pi*tr/8+.05,.3,.3,0)
        z+=.32
    for r in range(7):
        rr=(tr+.22)*(1-r/7);m=max(4,int(12*(1-r/8)))
        for i in range(m):a=-math.pi+math.pi*(i+.5)/m;b.block(Matrix.Translation((tx+rr*math.cos(a),ty+rr*math.sin(a),13.45+r*.24))@Matrix.Rotation(a+math.pi/2,4,'Z'),math.pi*rr/m+.04,.3,.26,2,.05,.02)
    mound(b,16,14,2.4,2);return b.obj('Ardvreck',MS)
# ---------- BROCH ext 16.8 m, wall ~4, entrance NE, cutaway to south-west
def broch():
    b=Bld();H=11.;Ro,Ri=8.4,4.8;ent=math.radians(45);cut0,cut1=math.radians(200),math.radians(268)
    ro=lambda z:Ro-1.9*(z/H)+.55*(z/H)**2;ri=lambda z:Ri+.12*(z/H)
    dang=lambda a,c:abs((a-c+math.pi)%(2*math.pi)-math.pi);incut=lambda a,z:cut0<a%(2*math.pi)<cut1 and z>.9+random.uniform(-.2,.2)
    top=lambda a:H-.3+.35*math.sin(2*a+1)
    def ring(rf,out,lw,ch,hol):
        z=0
        while z<H:
            c=random.uniform(*ch);r=rf(z);a=random.random()*.2;e=a+2*math.pi
            while a<e:
                l=random.uniform(*lw);da=l/r;am=a+da/2;a+=da
                if z>top(am) or incut(am,z) or hol(am,z,c,r):continue
                b.block(Matrix.Translation((r*math.cos(am),r*math.sin(am),z+c/2))@Matrix.Rotation(am+(math.pi/2 if out else -math.pi/2),4,'Z')@Matrix.Translation((0,random.uniform(-.05,.05),0)),l-.02,.62,c-.02,0,.13,.09)
            z+=c
    door=lambda a,z,c,r:dang(a,ent)*r<.5 and z<1.65
    void=lambda a,z,c,r:door(a,z,c,r) or (z>2.6 and dang(a,math.radians(135))*r<.32 and int(z/.75)%2==0)
    ring(lambda z:ro(z)-.3,True,(.4,1.05),(.2,.36),lambda a,z,c,r:door(a,z,c,r) or (dang(a,ent)*r<.95 and 1.6<z<2.5))
    ring(lambda z:ri(z)+.3,False,(.35,.9),(.18,.32),void)
    # gallery faces and floor slabs show in the cutaway
    gin=lambda z:ri(z)+1.15;gout=lambda z:ro(z)-1.05
    for zf in[2.4+i*1.65 for i in range(6)]:
        if zf>H-.4:break
        a=0
        while a<2*math.pi:
            da=random.uniform(.5,.9)/6
            if not incut(a+da/2,zf):
                r0,r1=gin(zf)-.5,gout(zf)+.5
                if r1>r0+.3:b.block(Matrix.Translation(((r0+r1)/2*math.cos(a+da/2),(r0+r1)/2*math.sin(a+da/2),zf))@Matrix.Rotation(a+da/2+math.pi/2,4,'Z'),da*r1-.02,r1-r0,.16,0,.05,.03)
            a+=da
    for edge,s in((cut0,1),(cut1,-1)):   # ragged broken ends
        for rf in(lambda z:ro(z)-.55,lambda z:ri(z)+.55):
            z=0
            while z<H-.3:
                c=random.uniform(.2,.36);r=rf(z)
                if z<2.3 and rf(0)>6:pass
                for q in(-.35,.25):b.block(Matrix.Translation(((r+q)*math.cos(edge),(r+q)*math.sin(edge),z+c/2))@Matrix.Rotation(edge+(math.pi if s>0 else 0),4,'Z')@Matrix.Translation((0,random.uniform(-.25,.2),0)),.58,.7,c-.02,0,.12,.1)
                z+=c
        z=0
        while z<2.3:
            c=random.uniform(.2,.34)
            for r in np.arange(5.4,7.8,.6):b.block(Matrix.Translation((r*math.cos(edge),r*math.sin(edge),z+c/2))@Matrix.Rotation(edge+(math.pi if s>0 else 0),4,'Z')@Matrix.Translation((0,random.uniform(-.2,.2),0)),.58,.6,c-.02,0)
            z+=c
    # entrance passage + triangular lintel
    for s in(-1,1):
        z=0
        while z<1.65:
            c=random.uniform(.2,.34)
            for r in np.arange(5.3,8.2,.62):
                o=Matrix.Rotation(ent,4,'Z')@Matrix.Translation((r,s*.72,z+c/2))@Matrix.Rotation(math.pi if s<0 else 0,4,'Z');b.block(o,.6,.45,c-.02,0)
            z+=c
    for r in np.arange(5.2,7.9,.55):b.block(Matrix.Rotation(ent,4,'Z')@Matrix.Translation((r,0,1.8))@Matrix.Rotation(math.pi/2,4,'Z'),1.9,.53,.26,0,.08,.03)
    E=Matrix.Rotation(ent,4,'Z');T=[(-1.15,1.62),(1.15,1.62),(0,2.75)];f=[E@Vector((8.32,y,z)) for y,z in T];k=[E@Vector((7.6,y,z)) for y,z in T];b.poly(f,1,.06);b.poly(k[::-1],1,.06)
    for i in range(3):j=(i+1)%3;b.poly([f[i],k[i],k[j],f[j]],1,.06)
    # scarcement timber floor, half kept open so the ground floor can be seen
    for i in range(20):
        a=math.radians(290+i*9);r0,r1=1.3,4.75;M=Matrix.Rotation(a,4,'Z')@Matrix.Translation(((r0+r1)/2,0,2.35));b.block(M@Matrix.Rotation(0,4,'Z'),r1-r0,.16,.18,5,.05,.01)
    for ring_r in np.arange(1.6,4.7,.34):
        a=math.radians(290)
        while a<math.radians(461):
            da=1.5/ring_r/2.2;b.block(Matrix.Rotation(a+da/2,4,'Z')@Matrix.Translation((ring_r,0,2.49))@Matrix.Rotation(math.pi/2,4,'Z'),da*ring_r+.02,.31,.07,5,.05,.01);a+=da
    for i in range(6):a=2*math.pi*i/6+.2;b.block(Matrix.Translation((2.9*math.cos(a),2.9*math.sin(a),1.1)),.2,.2,2.3,5,.1,.02)
    for i in range(11):a=2*math.pi*i/11;b.block(Matrix.Translation((.7*math.cos(a),.7*math.sin(a),.1))@Matrix.Rotation(a+math.pi/2,4,'Z'),.36,.25,.26,0)
    b.box((0,0,.03),(1.2,1.2,.04),3);mound(b,13.5,12.5,1.8,5);return b.obj('Broch',MS)
def export(o,n):
    bpy.ops.object.select_all(action='DESELECT');o.select_set(True)
    bpy.ops.wm.usd_export(filepath=f'/home/claude/look/m/{n}.usdz',selected_objects_only=True,convert_orientation=True,export_global_forward_selection='NEGATIVE_Z',export_global_up_selection='Y',export_materials=True,generate_preview_surface=True,export_animation=False,export_lights=False,export_cameras=False,convert_world_material=False)
def render(o,n,loc,tgt,lens=50):
    s=bpy.context.scene;s.render.engine='CYCLES';s.cycles.samples=20;s.cycles.use_denoising=False;s.render.resolution_x=760;s.render.resolution_y=760
    c=bpy.data.cameras.new('c');c.lens=lens;co=bpy.data.objects.new('c',c);bpy.context.collection.objects.link(co);co.location=loc;co.rotation_euler=(Vector(tgt)-Vector(loc)).to_track_quat('-Z','Y').to_euler();s.camera=co
    l=bpy.data.lights.new('s','SUN');l.energy=3.4;l.angle=.05;lo=bpy.data.objects.new('s',l);bpy.context.collection.objects.link(lo);lo.rotation_euler=(math.radians(52),0,math.radians(-28))
    w=bpy.data.worlds.new('w');w.use_nodes=True;w.node_tree.nodes['Background'].inputs[0].default_value=(.62,.72,.82,1);w.node_tree.nodes['Background'].inputs[1].default_value=.75;s.world=w
    s.view_settings.view_transform='AgX';s.render.filepath=f'/home/claude/look/m/{n}.png';bpy.ops.render.render(write_still=True)
for f,n,l,t in((ardvreck,'ardvreck',(20,-40,13),(1.5,-1,8)),(broch,'broch',(-17,-33,17),(0,0,4.4))):
    clear();o=f();print(n,len(o.data.polygons),[round(v,1) for v in o.dimensions]);export(o,n);render(o,n,l,t,46)
