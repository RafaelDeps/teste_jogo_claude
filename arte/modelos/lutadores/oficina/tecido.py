"""Corte e simulacao de pano sobre o corpo que estiver aberto no Blender (heroi.blend da pasta do lutador)."""
from comum import *
from mathutils.kdtree import KDTree
from mathutils import noise
P=os.path.dirname(bpy.data.filepath)+"/"; corpo=bpy.data.objects["corpo"]; sc=bpy.context.scene
grupo={g.index:g.name for g in corpo.vertex_groups}
dono={v.index:grupo[max(v.groups,key=lambda g:g.weight).group] if v.groups else "cabeca" for v in corpo.data.vertices}
def recorte(nome,aceita,folga,alisa=6):
    me=corpo.data; ok={v.index for v in me.vertices if aceita(v.co,dono[v.index])}
    bm=bmesh.new(); bm.from_mesh(me)
    for l in []: pass
    for c in(bm.verts.layers.float_color,bm.verts.layers.deform,bm.verts.layers.float_vector):
        for l in list(c): c.remove(l)
    bmesh.ops.delete(bm,geom=[v for v in bm.verts if v.index not in ok],context='VERTS')
    for _ in range(alisa): bmesh.ops.smooth_vert(bm,verts=bm.verts,factor=.5,use_axis_x=True,use_axis_y=True,use_axis_z=True)
    bm.normal_update()
    for v in bm.verts: v.co+=v.normal*(folga(v.co) if callable(folga) else folga)
    m=bpy.data.meshes.new(nome); bm.to_mesh(m); bm.free(); o=bpy.data.objects.new(nome,m); sc.collection.objects.link(o); return o
def corta(o,ponto,normal,filtro=lambda c:True):
    """Corte limpo; apaga o lado para onde a normal aponta."""
    bm=bmesh.new(); bm.from_mesh(o.data); p,n=Vector(ponto),Vector(normal).normalized(); g=[f for f in bm.faces if filtro(f.calc_center_median())]
    bmesh.ops.bisect_plane(bm,geom=list({v for f in g for v in f.verts}|{e for f in g for e in f.edges}|set(g)),plane_co=p,plane_no=n)
    bmesh.ops.delete(bm,geom=[f for f in bm.faces if filtro(f.calc_center_median()) and (f.calc_center_median()-p).dot(n)>1e-5],context='FACES')
    bm.to_mesh(o.data); bm.free()
def recorta(o,dentro,alisa=2):
    """Corta a malha exatamente na curva dentro(co)=0, dividindo as arestas que a cruzam."""
    mod(o,'SUBSURF',levels=1)
    bm=bmesh.new(); bm.from_mesh(o.data); bmesh.ops.triangulate(bm,faces=bm.faces); D={v:dentro(v.co) for v in bm.verts}
    for v,d in D.items():
        if abs(d)<.0003: D[v]=.0
    corte=set()
    for e in list(bm.edges):
        a,b=e.verts; da,db=D[a],D[b]
        if da*db<0:
            t=da/(da-db); pa,pb=a.co.copy(),b.co.copy()
            for _ in range(4):
                m=dentro(pa.lerp(pb,t)); t=max(.02,min(.98,t+(m/(da-db) if da>0 else -m/(db-da))))
            _,n=bmesh.utils.edge_split(e,a,t); D[n]=0.0; corte.add(n)
    for f in list(bm.faces):
        z=[v for v in f.verts if D[v]==0.0]
        if len(z)==2 and not any(z[1] in e.verts for e in z[0].link_edges if e in f.edges): bmesh.utils.face_split(f,z[0],z[1])
    bmesh.ops.delete(bm,geom=[v for v in bm.verts if D.get(v,0)<0],context='VERTS')
    bmesh.ops.delete(bm,geom=[f for f in bm.faces if all(D.get(v,1)==0.0 for v in f.verts) and dentro(f.calc_center_median())<0],context='FACES')
    falta=set(bm.verts); maior=[]
    while falta:
        q=[falta.pop()]; g=list(q)
        while q:
            for e in q.pop().link_edges:
                for y in e.verts:
                    if y in falta: falta.discard(y); q.append(y); g.append(y)
        maior=g if len(g)>len(maior) else maior
    ok=set(maior); bmesh.ops.delete(bm,geom=[v for v in bm.verts if v not in ok or not v.link_faces],context='VERTS')
    bmesh.ops.remove_doubles(bm,verts=[v for v in bm.verts if v.is_boundary],dist=.0012)
    for _ in range(alisa):
        novo={}
        for v in bm.verts:
            if v.is_boundary:
                z=[e.other_vert(v).co for e in v.link_edges if e.is_boundary]
                if len(z)==2: novo[v]=v.co.lerp((z[0]+z[1])/2,.4)
        for v,c in novo.items(): v.co=c
    bm.to_mesh(o.data); bm.free()
def colide(o,esp=.006,alvo=5000):
    c=o.copy(); c.data=o.data.copy(); c.modifiers.clear(); sc.collection.objects.link(c); mod(c,'DECIMATE',ratio=min(1,alvo/len(c.data.polygons)))
    c.modifiers.new("c",'COLLISION'); c.collision.thickness_outer=esp; c.collision.cloth_friction=12; return c
def simula(o,preso,quadros=60,cresce=0.0,massa=.35,dobra=1.2,tensao=18,auto=True,grav=1.0,esp=.006,vento=None):
    g=o.vertex_groups.new(name="preso")
    for v in o.data.vertices:
        w=preso(v.co)
        if w>0: g.add([v.index],w,'REPLACE')
    c=o.modifiers.new("pano",'CLOTH'); s=c.settings
    s.quality=8; s.mass=massa; s.tension_stiffness=tensao; s.compression_stiffness=tensao; s.shear_stiffness=6; s.bending_stiffness=dobra
    s.air_damping=2; s.vertex_group_mass="preso"; s.pin_stiffness=5; s.shrink_min=-cresce; s.shrink_max=-cresce; s.effector_weights.gravity=grav
    k=c.collision_settings; k.use_collision=True; k.distance_min=esp; k.collision_quality=4; k.use_self_collision=auto; k.self_distance_min=.004
    if vento:
        e=bpy.data.objects.new("v",None); sc.collection.objects.link(e); ativo(e); bpy.ops.object.forcefield_toggle(); e.field.type='WIND'; e.field.strength=vento; e.rotation_euler=(math.radians(-80),0,0); e.field.noise=1
    c.point_cache.frame_start=1; c.point_cache.frame_end=quadros; sc.frame_start=1; sc.frame_end=quadros
    for f in range(1,quadros+1): sc.frame_set(f)
    ativo(o); bpy.ops.object.modifier_apply(modifier="pano")
def acaba(o,qual,relaxa=0):
    if relaxa: mod(o,'SMOOTH',factor=.5,iterations=relaxa)
    for p in o.data.polygons: p.use_smooth=True
    for x in list(sc.objects):
        if x!=o: bpy.data.objects.remove(x)
    o.vertex_groups.clear(); print("PECA",o.name,len(o.data.vertices),[round(x,2) for x in o.dimensions]); bpy.ops.outliner.orphans_purge(do_recursive=True)
    bpy.ops.wm.save_as_mainfile(filepath=P+f"p_{qual}.blend",compress=True)
def pele_fora(o,d):
    """Nada da pele atravessa a peca."""
    ar=arvore(corpo)
    for v in o.data.vertices:
        h=ar.find_nearest(v.co)
        if h[0] and (v.co-h[0]).dot(h[1])<d: v.co+=h[1]*(d-(v.co-h[0]).dot(h[1]))
