# Calda House and an X-craft midget submarine. Real metres, Y up in the file. Run: python3 more.py calda|xcraft [preview]
import bpy,math,random,sys
from mathutils import Vector,Matrix
import bmesh
random.seed(3)
for o in list(bpy.data.objects): bpy.data.objects.remove(o)
def mat(n,c,r=.9,e=None,s=0,met=0):
    m=bpy.data.materials.new(n);m.use_nodes=True;b=m.node_tree.nodes['Principled BSDF'];b.inputs['Base Color'].default_value=(*c,1);b.inputs['Roughness'].default_value=r;b.inputs['Metallic'].default_value=met
    if e: b.inputs['Emission Color'].default_value=(*e,1);b.inputs['Emission Strength'].default_value=s
    return m
def add(name,V,F,m,smooth=False):
    me=bpy.data.meshes.new(name);me.from_pydata([Vector(v) for v in V],[],F);me.materials.append(m);bm=bmesh.new();bm.from_mesh(me);bmesh.ops.recalc_face_normals(bm,faces=bm.faces);bm.to_mesh(me);bm.free()
    if smooth: me.polygons.foreach_set('use_smooth',[True]*len(me.polygons))
    o=bpy.data.objects.new(name,me);bpy.context.collection.objects.link(o);return o
def box(c,d,m,rot=None,bev=0):
    x,y,z=[v/2 for v in d];V=[Vector(p) for p in((-x,-y,-z),(x,-y,-z),(x,y,-z),(-x,y,-z),(-x,-y,z),(x,-y,z),(x,y,z),(-x,y,z))]
    if rot: V=[rot@v for v in V]
    o=add('b',[v+Vector(c) for v in V],[(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7),(4,5,6,7),(3,2,1,0)],m)
    if bev:
        q=o.modifiers.new('b','BEVEL');q.width=bev;q.segments=2
    return o
def rev(prof,m,n=40,sq=1.0,ax='x',org=(0,0,0),a0=0,a1=2*math.pi):
    V=[];F=[];N=n if a1-a0<6.2 else n
    for x,r in prof:
        for i in range(n+1):
            a=a0+(a1-a0)*i/n;V.append((org[0]+x,org[1]+r*math.cos(a),org[2]+r*math.sin(a)*sq) if ax=='x' else (org[0]+r*math.cos(a),org[1]+r*math.sin(a),org[2]+x))
    for j in range(len(prof)-1):
        for i in range(n): F.append((j*(n+1)+i,j*(n+1)+i+1,(j+1)*(n+1)+i+1,(j+1)*(n+1)+i))
    return add('r',V,F,m,True)
def person(x,y,z,m):
    rev([(0,.0),(0,.16),(.75,.17),(.8,.2),(1.25,.24),(1.42,.2),(1.47,.07),(1.53,.075),(1.58,.105),(1.68,.115),(1.76,.08),(1.79,0)],m,20,ax='z',org=(x,y,z))
def calda():
    L,W,E=16.5,13.5,6.1;hw=W/4;rise=3.9 # x: E-W (13.5), y: N-S (16.5). Front faces the loch, west = -x
    harl=mat('Harl',(.80,.77,.70));trim=mat('Trim',(.50,.44,.36));slate=mat('Slate',(.105,.115,.125),.7);glow=mat('Glow',(.95,.62,.25),.6,(1,.50,.14),2.2);wood=mat('Door',(.16,.09,.05));frame=mat('Frame',(.86,.84,.78));grass=mat('Grass',(.20,.25,.10));path=mat('Path',(.42,.37,.29))
    X,Y=W/2,L/2
    add('walls',[(-X,-Y,0),(X,-Y,0),(X,Y,0),(-X,Y,0),(-X,-Y,E),(X,-Y,E),(X,Y,E),(-X,Y,E)],[(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7),(4,5,6,7)],harl)
    for s in(-1,1):
        for c in(-hw,hw): add('gable',[(c-hw,s*Y,E),(c+hw,s*Y,E),(c,s*Y,E+rise),(c-hw,s*(Y-.6),E),(c+hw,s*(Y-.6),E),(c,s*(Y-.6),E+rise)],[(0,1,2),(5,4,3),(0,2,5,3),(2,1,4,5)],harl)
    # slates, in courses
    sl=math.hypot(hw,rise);n=int(sl/.36);ang=math.atan2(rise,hw)
    V=[];F=[]
    for c in(-hw,hw):
        for s in(-1,1):
            for r in range(n):
                t=(r+.4)/n;y=-Y+.32-random.random()*.3
                while y<Y-.32:
                    w=random.uniform(.34,.55);a,b=max(-Y+.32,y),min(Y-.32,y+w);y+=w
                    if b-a<.08: continue
                    cx=c+s*hw*(1-t)*1.03;cz=E+rise*t+.05+random.uniform(-.01,.015);R=Matrix.Rotation(s*ang,4,'Y')@Matrix.Rotation(-.05*s,4,'Y');k=len(V);dx,dy,dz=.27,(b-a)/2-.008,.022
                    for p in((-dx,-dy,dz),(dx,-dy,dz),(dx,dy,dz),(-dx,dy,dz),(-dx,-dy,-dz),(dx,-dy,-dz),(dx,dy,-dz),(-dx,dy,-dz)): V.append(R@Vector(p)+Vector((cx,(a+b)/2,cz)))
                    F+=[tuple(k+i for i in f) for f in((0,1,2,3),(4,5,1,0),(5,6,2,1),(6,7,3,2),(7,4,0,3))]
        box((c,0,E+rise+.1),(.3,L-.7,.16),trim)
    add('slates',V,F,slate)
    for s in(-1,1):
        for c in(-hw,hw):
            for q in(-1,1):   # skews
                R=Matrix.Rotation(q*ang,4,'Y');box((c+q*hw/2,s*(Y-.16),E+rise/2+.14),(sl+.1,.42,.2),trim,R)
    # chimneys: one great central stack is recorded, and one on each gable
    def stack(x,y,z,dx,dy,h,pots):
        box((x,y,z+h/2),(dx,dy,h),harl);box((x,y,z+h+.08),(dx+.24,dy+.24,.2),trim)
        for i in range(pots):
            o=(i-(pots-1)/2)*.6;rev([(0,.13),(.55,.11)],trim,12,ax='z',org=(x+(o if dx>dy else 0),y+(o if dy>=dx else 0),z+h+.16))
    stack(0,0,E+.2,1.3,4.6,5.4,6)
    for s in(-1,1):
        for c in(-hw,hw): stack(c,s*(Y-.55),E+rise-.5,1.7,.95,1.9,2)
    # windows. u along the wall
    def win(side,u,z,w,h,door=False):
        if side in('W','E'):
            sg=-1 if side=='W' else 1;at=lambda a,b,d:(sg*(X+d),u+a,z+b);dim=lambda a,b,d:(d,a,b)
        else:
            sg=-1 if side=='S' else 1;at=lambda a,b,d:(u+a,sg*(Y+d),z+b);dim=lambda a,b,d:(a,d,b)
        for a in(-1,1): box(at(a*(w/2+.11),0,.03),dim(.22,h+.44,.16),trim)
        box(at(0,h/2+.11,.03),dim(w,.22,.16),trim);box(at(0,-h/2-.11,.05),dim(w+.2,.22,.22),trim)
        if door:
            box(at(0,0,.015),dim(w,h,.06),wood);box(at(0,-h/2-.12,.35),dim(w+1.2,.24,.9),trim);box(at(0,-h/2-.36,.55),dim(w+1.8,.24,1.4),trim);return
        box(at(0,0,.012),dim(w,h,.04),glow)
        for i in(-1,0,1): box(at(i*w/3.0/1.0*.5 if i else 0,0,.05),dim(.045,h,.04),frame) if i==0 else None
        for i in(-1,1): box(at(i*w/6*1.0,0,.05),dim(.035,h,.035),frame)
        for i in range(1,4): box(at(0,-h/2+h*i/4,.05),dim(w,.05 if i==2 else .035,.045),frame)
    B=(-5.3,0,5.3)
    for sd in('W','E'):
        for u in B:
            if u or sd=='E': win(sd,u,1.95,1.25,1.9)
            win(sd,u,4.75,1.25,1.75)
    win('W',0,1.72,1.3,2.35,True)
    for sd in('S','N'):
        for c in(-hw,hw):
            win(sd,c-1.5,1.95,.95,1.6);win(sd,c+1.5,4.7,.95,1.5);win(sd,c-1.5,4.7,.95,1.5);win(sd,c+.95,7.15,.6,.85)
    n=64;add('ground',[(0,0,-.02)]+[(21*math.cos(2*math.pi*i/n)*(1+.03*math.sin(3*i)),24*math.sin(2*math.pi*i/n),-.05) for i in range(n)]+[(23*math.cos(2*math.pi*i/n),26*math.sin(2*math.pi*i/n),-1.1) for i in range(n)],[(0,1+i,1+(i+1)%n) for i in range(n)]+[(1+i,1+n+i,1+n+(i+1)%n,1+(i+1)%n) for i in range(n)],grass)
    box((-X-7,0,.0),(13,2.2,.07),path);person(-X-3.2,1.9,.02,mat('Figure',(.10,.10,.11)))
def xcraft():
    hull=mat('Hull',(.085,.095,.10),.55,met=.3);casing=mat('Casing',(.12,.13,.135),.7);charge=mat('Charge',(.19,.20,.19),.75);brass=mat('Brass',(.55,.38,.14),.35,met=.9);light=mat('Lamp',(1,.8,.4),.5,(1,.7,.3),3);keel=mat('Keel',(.14,.045,.035),.8)
    L,R,zc=15.7,.84,1.55 # 51 ft 7 in long, 5 ft 6 in across. Bow at +x
    prof=[]
    for i in range(61):
        t=i/60;x=-L/2+L*t
        if t<.30: r=R*(math.sin(math.pi/2*(t/.30)))**.85
        elif t>.80: r=R*(max(0,1-((t-.80)/.20)**2.3))**.62
        else: r=R
        prof.append((x,max(r,.012)))
    rev(prof,hull,48,org=(0,0,zc))
    for x in[-3+.75*i for i in range(12)]: rev([(x-.02,R+.004),(x-.02,R+.016),(x+.02,R+.016),(x+.02,R+.004)],casing,48,org=(0,0,zc))   # frames
    # flat casing along the top
    def deck(x0,x1,w,z0,z1,tap=.25):
        V=[];S=14
        for i in range(S+1):
            t=i/S;x=x0+(x1-x0)*t;k=min(1,(t/tap)**.6 if t<tap else ((1-t)/tap)**.6 if t>1-tap else 1);k=max(k,.12)
            V+=[(x,-w*k*1.15,z0),(x,-w*k,z0+(z1-z0)*max(k,.4)),(x,w*k,z0+(z1-z0)*max(k,.4)),(x,w*k*1.15,z0)]
        F=[(i*4+j,i*4+j+1,i*4+j+5,i*4+j+4) for i in range(S) for j in range(3)]+[(0,1,2,3),(S*4+3,S*4+2,S*4+1,S*4)]
        return add('deck',V,F,casing)
    deck(-5.4,6.7,.33,zc+.62,zc+1.02);deck(-1.2,2.0,.40,zc+.9,zc+1.28,.3)
    for x,r in((-3.2,.30),(3.3,.30)): rev([(0,r+.05),(.10,r+.05),(.13,r),(.17,r*.6),(.18,0)],hull,28,ax='z',org=(x,0,zc+1.0))   # hatches
    rev([(0,.16),(.32,.15),(.38,.1),(.40,0)],hull,24,ax='z',org=(.9,0,zc+1.26));rev([(0,.045),(1.75,.04),(1.76,.06),(1.95,.06),(1.96,0)],brass,16,ax='z',org=(.35,0,zc+1.2)) # dome, periscope
    rev([(0,.075),(1.35,.075),(1.36,.1),(1.5,.1),(1.51,0)],hull,16,ax='z',org=(-.55,0,zc+1.2))   # air mast
    for x in(-.9,1.75):
        for s in(-1,1): rev([(0,.018),(.72,.018)],hull,8,ax='z',org=(x,s*.33,zc+1.1))
    for s in(-1,1): box((.43,s*.33,zc+1.82),(2.7,.035,.035),hull)
    # the two charges, one down each side
    for s in(-1,1):
        V=[];N=26;M=10;x0,x1=-3.6,5.3
        for i in range(N+1):
            t=i/N;x=x0+(x1-x0)*t;k=min(1,(min(t,1-t)/.10))**.5 if min(t,1-t)<.10 else 1
            for j in range(M+1):
                a=math.radians(-62+112*j/M);b=math.sin(math.pi*j/M)**.55*.30*k;rr=R+.015+b;V.append((x,s*rr*math.cos(a),zc+rr*math.sin(a)))
        F=[(i*(M+1)+j,i*(M+1)+j+1,(i+1)*(M+1)+j+1,(i+1)*(M+1)+j) for i in range(N) for j in range(M)];add('charge',V,F,charge,True)
        for x in(-1.6,.9,3.2): rev([(x-.03,R+.33),(x-.03,R+.345),(x+.03,R+.345),(x+.03,R+.33)],hull,18,org=(0,0,zc),a0=math.radians(-38) if s>0 else math.radians(142),a1=math.radians(38) if s>0 else math.radians(218))
    # tail
    def fin(P,th):
        n=len(P);V=[Vector(p)+Vector(th)/2 for p in P]+[Vector(p)-Vector(th)/2 for p in P];add('fin',V,[tuple(range(n)),tuple(range(2*n-1,n-1,-1))]+[(i,(i+1)%n,n+(i+1)%n,n+i) for i in range(n)],hull)
    X=-L/2
    fin([(X+1.7,0,zc+.35),(X+.25,0,zc+1.0),(X-.05,0,zc+1.0),(X-.05,0,zc-.85),(X+.25,0,zc-.85),(X+1.7,0,zc-.35)],(0,.06,0))
    for s in(-1,1): fin([(X+1.6,s*.3,zc),(X+.6,s*1.05,zc),(X+.15,s*1.05,zc),(X+.15,s*.1,zc)],(0,0,.06))
    for i in range(3):
        a=2*math.pi*i/3+.4;c,sn=math.cos(a),math.sin(a);tw=.13
        add('blade',[(X-.12-tw,.07*c-.12*sn,zc+.07*sn+.12*c),(X-.12+tw,.07*c+.12*sn,zc+.07*sn-.12*c),(X-.12+tw*.6,.55*c+.16*sn,zc+.55*sn-.16*c),(X-.12-tw*.6,.55*c-.16*sn,zc+.55*sn+.16*c)],[(0,1,2,3),(3,2,1,0)],brass)
    rev([(-.32,0),(-.28,.07),(0,.1)],brass,16,org=(X,0,zc));box((-.3,0,zc-R-.06),(8.5,.34,.22),keel)
    for x in(-3.2,2.8): box((x,0,.32),(.4,1.5,.64),mat('Block',(.22,.16,.10)))
    person(-1.9,-2.3,0,mat('Figure',(.72,.70,.66)))
which=sys.argv[1];globals()[which]()
for o in bpy.data.objects:
    if o.modifiers: bpy.context.view_layer.objects.active=o
bpy.ops.object.select_all(action='SELECT');bpy.context.view_layer.objects.active=[o for o in bpy.data.objects if o.type=='MESH'][0]
# one mesh per material, so it draws fast
by={}
for o in [o for o in bpy.data.objects if o.type=='MESH']: by.setdefault(o.data.materials[0].name,[]).append(o)
for k,os_ in by.items():
    bpy.ops.object.select_all(action='DESELECT')
    for o in os_: o.select_set(True)
    bpy.context.view_layer.objects.active=os_[0]
    if len(os_)>1: bpy.ops.object.join()
    os_[0].name=k
    if not os_[0].data.uv_layers: os_[0].data.uv_layers.new(name='st')
out=f'/home/claude/look/m/{which}.usdz'
bpy.ops.wm.usd_export(filepath=out,export_materials=True,generate_preview_surface=True,convert_orientation=True,export_global_forward_selection='NEGATIVE_Z',export_global_up_selection='Y',root_prim_path='/root',export_lights=False,export_cameras=False)
import os;print(which,os.path.getsize(out)/1e6,sum(len(o.data.polygons) for o in bpy.data.objects if o.type=='MESH'))
if len(sys.argv)>2:
    sc=bpy.context.scene;sc.render.engine='CYCLES';sc.cycles.samples=20;sc.cycles.use_denoising=False;sc.render.resolution_x=900;sc.render.resolution_y=560
    w=bpy.data.worlds.new('w');sc.world=w;w.use_nodes=True;w.node_tree.nodes['Background'].inputs[0].default_value=(.55,.58,.62,1);w.node_tree.nodes['Background'].inputs[1].default_value=.7
    l=bpy.data.lights.new('s','SUN');l.energy=3.2;l.angle=.03;lo=bpy.data.objects.new('s',l);lo.rotation_euler=(math.radians(52),0,math.radians(-52));sc.collection.objects.link(lo)
    c=bpy.data.cameras.new('c');co=bpy.data.objects.new('c',c);sc.collection.objects.link(co);sc.camera=co
    pos,tgt=((-30,-19,11),(0,0,4.4)) if which=='calda' else ((9,-14.5,4.6),(0,0,1.7));co.location=pos;co.rotation_euler=(Vector(tgt)-Vector(pos)).to_track_quat('-Z','Y').to_euler();c.lens=36 if which=='calda' else 33
    sc.render.filepath=f'/home/claude/look/m/{which}.png';bpy.ops.render.render(write_still=True)
