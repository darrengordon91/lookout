import numpy as np,sys,json
from PIL import Image,ImageDraw
from scipy import ndimage as nd
from dem import grid
import bpy,math
H={'suilven':(58.1125,-5.1300,731,2000),'canisp':(58.1190,-5.0500,847,2500),'quinag':(58.2060,-5.0470,809,3300),'conival':(58.1358,-4.8840,987,2300),'benmore':(58.1370,-4.8620,998,2500),'culmor':(58.0580,-5.1140,849,2300),'stac':(58.0445,-5.2060,612,1600)}
T=2048;N=281
meta={}
VIEW={'suilven':(330,1.75,0.42),'canisp':(280,1.75,0.45),'quinag':(250,1.75,0.45),'conival':(250,1.75,0.5),'benmore':(200,1.75,0.5),'culmor':(20,1.75,0.45),'stac':(180,1.75,0.45)}
def water(g,m):
    gy,gx=np.gradient(nd.gaussian_filter(g,1),m); s=np.hypot(gx,gy)
    f=s<0.012; f=nd.binary_opening(f,iterations=2); l,n=nd.label(f)
    a=nd.sum(f,l,range(1,n+1)); keep=np.isin(l,[i+1 for i,v in enumerate(a) if v*m*m>25000])
    return nd.binary_dilation(keep,iterations=1)|(g<1)
def tex(k,lat,lon,half):
    g=grid(lat,lon,half,T); m=2*half/(T-1); s=nd.gaussian_filter(g,6)
    gy,gx=np.gradient(s,m); sl=np.hypot(gx,gy)
    v=0.86-np.clip((sl-0.12)/0.85,0,1)**0.75*0.60
    # ridges lighter, gullies darker
    v+=np.clip((s-nd.gaussian_filter(s,40))/60,-0.22,0.12)
    for step,w,d in ((50,1.2,0.24),(250,2.0,0.45)):
        t=np.abs(((s/step+0.5)%1)-0.5)*step/np.maximum(sl,0.03)/m
        v-=np.clip(w+0.6-t,0,1)*d
    small=grid(lat,lon,half,512); w=water(small,2*half/511)
    w=np.asarray(Image.fromarray((w*255).astype('uint8')).resize((T,T),Image.BICUBIC)).astype(float)/255
    w=np.clip((nd.gaussian_filter(w,5)-0.5)*4+0.5,0,1)
    v=np.clip(v,0.16,1)*(1-w)+0.10*w
    im=Image.fromarray((np.clip(v,0,1)*255).astype('uint8')).convert('RGB'); im.save(k+'_tex.jpg',quality=86); return im
def build(k,lat,lon,h,half):
    tex(k,lat,lon,half); g=grid(lat,lon,half,N); base=g.min()
    # the height data rounds tops off a little, so stretch it to meet the surveyed height
    top=g[N//5:-N//5,N//5:-N//5].max(); g=base+(g-base)*(h-base)/(top-base)
    u=1/half; z=(g-base)*u
    bpy.ops.wm.read_factory_settings(use_empty=True)
    xs=np.linspace(-1,1,N); vs=[(xs[c],-xs[r],z[r,c]) for r in range(N) for c in range(N)]
    f=[(r*N+c,(r+1)*N+c,(r+1)*N+c+1,r*N+c+1) for r in range(N-1) for c in range(N-1)]
    me=bpy.data.meshes.new('land'); me.from_pydata(vs,[],f); uv=me.uv_layers.new(name='UVMap')
    li=np.zeros(len(me.loops),int); me.loops.foreach_get('vertex_index',li); r,c=np.divmod(li,N)
    uv.data.foreach_set('uv',np.stack([c/(N-1),1-r/(N-1)],1).ravel()); me.shade_smooth()
    mat=bpy.data.materials.new('land'); mat.use_nodes=True; b=mat.node_tree.nodes['Principled BSDF']; t=mat.node_tree.nodes.new('ShaderNodeTexImage'); t.image=bpy.data.images.load(f'//{k}_tex.jpg' if 0 else __import__("os").path.abspath(k+'_tex.jpg')); mat.node_tree.links.new(t.outputs['Color'],b.inputs['Base Color']); b.inputs['Roughness'].default_value=0.95; b.inputs['Metallic'].default_value=0
    me.materials.append(mat); o=bpy.data.objects.new('land',me); bpy.context.collection.objects.link(o)
    edge=[(0,i) for i in range(N)]+[(i,N-1) for i in range(1,N)]+[(N-1,i) for i in range(N-2,-1,-1)]+[(i,0) for i in range(N-2,0,-1)]
    D=-0.06; sv=[];sf=[]
    for (r,c) in edge: sv+= [(xs[c],-xs[r],z[r,c]),(xs[c],-xs[r],D)]
    L=len(edge)
    for i in range(L): a=2*i;b2=2*((i+1)%L); sf.append((a+1,a,b2,b2+1))
    sv+=[(-1,-1,D),(1,-1,D),(1,1,D),(-1,1,D)]; n0=2*L; sf.append((n0+3,n0+2,n0+1,n0))
    s=bpy.data.meshes.new('side'); s.from_pydata(sv,[],sf); m2=bpy.data.materials.new('side'); m2.use_nodes=True; q=m2.node_tree.nodes['Principled BSDF']; q.inputs['Base Color'].default_value=(0.02,0.02,0.02,1); q.inputs['Roughness'].default_value=1; s.materials.append(m2)
    so=bpy.data.objects.new('side',s); bpy.context.collection.objects.link(so)
    bpy.ops.wm.usd_export(filepath=__import__("os").path.abspath(k+'.usdz'),export_materials=True,export_textures_mode='NEW',convert_orientation=True,export_global_forward_selection='NEGATIVE_Z',export_global_up_selection='Y',root_prim_path='/root',export_animation=False)
    i=np.unravel_index(np.argmax(np.where(np.hypot(*np.meshgrid(xs,xs))<0.8,g,-1e9)),g.shape)
    meta[k]=dict(half=half,base=float(base),top=[float(xs[i[1]]),float(z[i]),float(xs[i[0]])],lat=lat,lon=lon)
    # preview
    sc=bpy.context.scene; sc.render.engine='CYCLES'; sc.cycles.samples=24; sc.cycles.device='CPU'; sc.render.resolution_x=760; sc.render.resolution_y=520; sc.view_settings.view_transform='Standard'
    w=bpy.data.worlds.new('w'); sc.world=w; w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(1,1,1,1); w.node_tree.nodes['Background'].inputs[1].default_value=0.55
    l=bpy.data.lights.new('s','SUN'); l.energy=2.6; l.angle=0.05; lo=bpy.data.objects.new('s',l); lo.rotation_euler=(math.radians(62),0,math.radians(-60)); bpy.context.collection.objects.link(lo)
    cam=bpy.data.cameras.new('c'); cam.lens=40; co=bpy.data.objects.new('c',cam); bpy.context.collection.objects.link(co); sc.camera=co
    from mathutils import Vector
    # portrait for the list: low, close, from the side people know it by
    so.hide_render=True; l.energy=3.4; w.node_tree.nodes['Background'].inputs[1].default_value=0.35
    sc.render.film_transparent=True; sc.render.resolution_x=1200; sc.render.resolution_y=680
    az,dist,el=VIEW[k]; tx,tz,tn=meta[k]['top']; top=Vector((tx,-tn,tz)); a=math.radians(az)
    lo.rotation_euler=(math.radians(58),0,math.radians(180-az-75))
    cam.lens=46; aim=Vector((top.x*0.6,top.y*0.6,top.z*0.52)); p=aim+Vector((math.sin(a)*dist,math.cos(a)*dist,el)); co.location=p; co.rotation_euler=(aim-p).to_track_quat('-Z','Y').to_euler()
    sc.render.filepath=__import__("os").path.abspath(k+'_face.png'); bpy.ops.render.render(write_still=True)
ks=sys.argv[1:] or list(H)
for k in ks: build(k,*H[k])
json.dump(meta,open('meta_'+'_'.join(ks)+'.json','w')); print(meta)
