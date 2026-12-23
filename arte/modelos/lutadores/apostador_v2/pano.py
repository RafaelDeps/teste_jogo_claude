"""Pecas de tecido simuladas no manequim. uso: blender -b heroi.blend -P pano.py -- peca"""
import bpy, bmesh, math, sys
from mathutils import Vector, noise
import os; P=os.path.dirname(os.path.abspath(__file__))+"/"
qual=sys.argv[sys.argv.index("--")+1]
corpo=bpy.data.objects["corpo"]; sc=bpy.context.scene
grupo={g.index:g.name for g in corpo.vertex_groups}
def dono(v): return grupo[max(v.groups,key=lambda g:g.weight).group]
def suave(a,b,v):
    t=min(1,max(0,(v-a)/(b-a))); return t*t*(3-2*t)
def recorte(nome,aceita,folga):
    me=corpo.data; ok={v.index for v in me.vertices if aceita(v,dono(v))}
    bm=bmesh.new(); bm.from_mesh(me)
    bmesh.ops.delete(bm,geom=[v for v in bm.verts if v.index not in ok],context='VERTS')
    bm.normal_update()
    for _ in range(6): bmesh.ops.smooth_vert(bm,verts=bm.verts,factor=.5,use_axis_x=True,use_axis_y=True,use_axis_z=True)
    bm.normal_update()
    for v in bm.verts: v.co+=v.normal*(folga(v.co) if callable(folga) else folga)
    m=bpy.data.meshes.new(nome); bm.to_mesh(m); bm.free()
    o=bpy.data.objects.new(nome,m); sc.collection.objects.link(o)
    for p in m.polygons: p.use_smooth=True
    return o
def novo(nome,vs,fs):
    m=bpy.data.meshes.new(nome); m.from_pydata(vs,[],fs); m.update(); o=bpy.data.objects.new(nome,m); sc.collection.objects.link(o)
    for p in m.polygons: p.use_smooth=True
    return o
def ativo(o):
    bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.context.view_layer.objects.active=o
def refaz(o,tam):
    ativo(o); o.data.remesh_voxel_size=tam
def leve(o,alvo=5000):
    c=o.copy(); c.data=o.data.copy(); c.modifiers.clear(); sc.collection.objects.link(c); ativo(c)
    m=c.modifiers.new("d",'DECIMATE'); m.ratio=min(1,alvo/len(c.data.polygons)); bpy.ops.object.modifier_apply(modifier="d"); return c
def corta(o,ponto,normal):
    """Apaga o lado para onde a normal aponta, com corte limpo."""
    bm=bmesh.new(); bm.from_mesh(o.data); bmesh.ops.bisect_plane(bm,geom=bm.verts[:]+bm.edges[:]+bm.faces[:],plane_co=ponto,plane_no=normal,clear_outer=True); bm.to_mesh(o.data); bm.free()
def colide(o,esp=.006):
    o=leve(o)
    m=o.modifiers.new("c",'COLLISION'); o.collision.thickness_outer=esp; o.collision.cloth_friction=12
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
        e=bpy.data.objects.new("v",None); sc.collection.objects.link(e); bpy.ops.object.select_all(action='DESELECT'); bpy.context.view_layer.objects.active=e; e.select_set(True)
        bpy.ops.object.forcefield_toggle(); e.field.type='WIND'; e.field.strength=vento; e.rotation_euler=(math.radians(-80),0,0); e.field.noise=1
    c.point_cache.frame_start=1; c.point_cache.frame_end=quadros; sc.frame_start=1; sc.frame_end=quadros
    for f in range(1,quadros+1): sc.frame_set(f)
    ativo(o); bpy.ops.object.modifier_apply(modifier="pano")
def acaba(o,sub=0,relaxa=0):
    ativo(o)
    if relaxa:
        m=o.modifiers.new("r",'SMOOTH'); m.factor=.5; m.iterations=relaxa; bpy.ops.object.modifier_apply(modifier="r")
    for x in list(sc.objects):
        if x!=o: bpy.data.objects.remove(x)
    print("PECA",o.name,len(o.data.vertices),[round(x,2) for x in o.dimensions])
    bpy.ops.wm.save_as_mainfile(filepath=P+f"p_{qual}.blend")

if qual=="calca":
    def folga(c):
        z=c.z; return .012+.022*suave(1.06,.85,z)*suave(.47,.62,z)
    o=recorte("calca",lambda v,d:(d.startswith(("coxa","canela","quadril","cintura"))) and .40<v.co.z<1.25,folga)
    colide(corpo,.004)
    simula(o,lambda c: 1.0 if c.z>1.19 or c.z<.475 else 0,70,cresce=.11,dobra=.5,grav=1.0)
    acaba(o,relaxa=2)
elif qual=="capuz":
    borda=[(.040,-.150,1.555),(.098,-.138,1.63),(.130,-.118,1.735),(.134,-.115,1.84),(.106,-.155,1.93),(.050,-.195,1.978),(0,-.222,1.99)]
    costas=[(0,.215,1.53),(0,.212,1.64),(0,.176,1.77),(0,.172,1.875),(0,.178,1.945),(0,.130,1.995),(0,.07,2.012)]
    def curva(p,n):
        q=[p[0]]+p+[p[-1]]; r=[]
        for j in range(n+1):
            u=j/n*(len(p)-1); i=min(int(u),len(p)-2); f=u-i; a,b,c,d=[Vector(x) for x in q[i:i+4]]
            r.append(.5*((2*b)+(c-a)*f+(2*a-5*b+4*c-d)*f*f+(3*b-a-3*c+d)*f**3))
        return r
    nu,nt=44,30; B=curva(borda,nu); C=curva(costas,nu); vs=[];fs=[]
    for i in range(2*nu+1):
        e=i<=nu; u=i if e else 2*nu-i; sx=1 if e else -1; b,c=B[u],C[u]; q=u/nu
        for j in range(nt+1):
            a=j/nt*math.pi/2; w=1+.16*math.sin(2*a)*(1-q)**.5
            baixo=suave(.3,0,q)
            x=b.x*math.cos(a)*w+baixo*.135*math.sin(2*a); y=b.y+(c.y-b.y)*math.sin(a); z=b.z+(c.z-b.z)*(1-math.cos(a))+.030*math.sin(2*a)*q
            # Vincos largos que descem da testa para a nuca.
            x+= .006*math.sin(q*17+a*2.2)*math.sin(2*a)
            vs.append((sx*x,y,z))
    n=nt+1
    for i in range(2*nu):
        for j in range(nt): a=i*n+j; fs.append((a,a+1,a+n+1,a+n))
    o=novo("capuz",vs,fs); ativo(o); bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.mesh.remove_doubles(threshold=.0006); bpy.ops.object.mode_set(mode='OBJECT')
    alvo=[Vector(v) for i in range(2*nu+1) for v in (vs[i*n],vs[i*n+1])]
    from mathutils.kdtree import KDTree
    kd=KDTree(len(alvo)); [kd.insert(c,i) for i,c in enumerate(alvo)]; kd.balance()
    colide(corpo,.02)
    simula(o,lambda c:1.0 if kd.find(c)[2]<.003 else (.55 if c.z>1.94 else 0),32,cresce=.05,massa=.4,dobra=3.5,esp=.012,grav=.8,auto=False)
    acaba(o,relaxa=2)
elif qual=="colete":
    o=recorte("colete",lambda v,d:(d in("peito","cintura","quadril") or (d.startswith("clavicula") and abs(v.co.x)<.17) or (d.startswith("coxa"))) and 1.04<v.co.z<1.66,.014)
    for sx in(1,-1):
        corta(o,(0,0,1.135),(.62*sx,0,-.78)) if False else None
    acaba(o,relaxa=8)
elif qual=="casaco":
    def aceita(v,d):
        if not (d in("peito","cintura","quadril") or d.startswith(("clavicula","braco","antebraco","coxa"))): return False
        if v.co.z<1.15 and abs(v.co.x)<.3 and not d.startswith(("braco","antebraco")): return False
        return v.co.z<1.69 and not (v.co.y<0 and abs(v.co.x)<.03)
    def folga(c):
        ax=abs(c.x)
        # Ombro de alfaiate: quina para cima e para fora, em vez de seguir a bola do musculo.
        return .017+.024*math.exp(-((ax-.235)/.05)**2)*suave(1.52,1.60,c.z)+.010*suave(.28,.36,ax)
    o=recorte("casaco",aceita,folga)
    corta(o,(0,0,1.20),(0,0,-1)) if False else None
    # Frente em V, bracos no punho, gola.
    bm=bmesh.new(); bm.from_mesh(o.data)
    for sx in(1,-1):
        a=Vector((.058*sx,0,1.20)); b=Vector((.125*sx,0,1.62)); d=(b-a).normalized(); n=Vector((-d.z*sx,0,d.x*sx))*1.0
        g=[f for f in bm.faces if f.calc_center_median().y<.02 and f.calc_center_median().x*sx>0]
        geom=list({v for f in g for v in f.verts}|{e for f in g for e in f.edges}|set(g))
        bmesh.ops.bisect_plane(bm,geom=geom,plane_co=a,plane_no=n)
        bmesh.ops.delete(bm,geom=[f for f in bm.faces if f.calc_center_median().y<.02 and f.calc_center_median().x*sx>-.001 and (f.calc_center_median()-a).dot(n)>0],context='FACES')
        de=Vector((.339*sx,.010,1.321)); ate=Vector((.460*sx,-.073,1.063)); r=(ate-de).normalized(); pt=de+(ate-de)*.62
        g=[f for f in bm.faces if f.calc_center_median().x*sx>.30]
        geom=list({v for f in g for v in f.verts}|{e for f in g for e in f.edges}|set(g))
        bmesh.ops.bisect_plane(bm,geom=geom,plane_co=pt,plane_no=r)
        bmesh.ops.delete(bm,geom=[f for f in bm.faces if f.calc_center_median().x*sx>.30 and (f.calc_center_median()-pt).dot(r)>0],context='FACES')
    g=[f for f in bm.faces if abs(f.calc_center_median().x)<.28]
    geom=list({v for f in g for v in f.verts}|{e for f in g for e in f.edges}|set(g))
    bmesh.ops.bisect_plane(bm,geom=geom,plane_co=(0,0,1.175),plane_no=(0,0,-1))
    bmesh.ops.delete(bm,geom=[f for f in bm.faces if abs(f.calc_center_median().x)<.28 and f.calc_center_median().z<1.175],context='FACES')
    bm.to_mesh(o.data)
    beira={v.index for v in bm.verts if v.is_boundary}; pos=[v.co.copy() for v in bm.verts if v.is_boundary]; bm.free()
    colide(corpo,.012)
    from mathutils.kdtree import KDTree
    kd=KDTree(len(pos)); [kd.insert(c,i) for i,c in enumerate(pos)]; kd.balance()
    def preso(c): return 1.0 if kd.find(c)[2]<.012 else 0
    simula(o,preso,55,cresce=.04,dobra=1.4,grav=.6,esp=.01,auto=False)
    acaba(o,relaxa=2)
elif qual=="saia":
    nt,nv=150,62; vs=[];fs=[]
    ab=math.radians(30)
    for col in range(nt+2):   # duas metades: a fenda das costas repete a coluna do meio
        k=col if col<=nt//2 else col-1; t=k/nt
        th=ab+(2*math.pi-2*ab)*t     # 0 = frente
        costas=1-abs(t-.5)*2
        lado=-1 if col<=nt//2 else 1
        # Barra em bicos: cai na quina da frente e nas duas pontas de tras.
        fim=.56-.20*suave(.16,0,min(t,1-t))-.24*suave(.62,1,costas)
        for i in range(nv+1):
            h=i/nv; z=1.235+(fim-1.235)*h
            r=suave(0,.35,h)
            rx=.182+.03*r+.23*h; ry=.156+.045*r+.19*h
            pr=1+.045*h*math.sin(th*9+.6)
            x=math.sin(th)*rx*pr; y=-math.cos(th)*ry*pr-.008
            if h>.2: x+= lado*.004*(costas>.97)
            vs.append((x,y,z))
    n=nv+1
    for c in range(nt+1):
        for i in range(nv):
            if c==nt//2 and i>=nv*.2: continue
            a=c*n+i; fs.append((a,a+1,a+n+1,a+n))
    o=novo("saia",vs,fs)
    ativo(o); bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.mesh.remove_doubles(threshold=.0004); bpy.ops.mesh.normals_make_consistent(inside=False); bpy.ops.object.mode_set(mode='OBJECT')
    colide(corpo,.03)
    simula(o,lambda c:1.0 if c.z>1.17 else 0,40,cresce=.0,massa=.5,dobra=4.0,esp=.012,vento=130,auto=False)
    acaba(o,relaxa=2)
elif qual=="manto":
    # Capinha curta por cima dos ombros, presa no pescoco: barra em bicos na frente, atras e nos ombros.
    nt,nv=96,26; vs=[];fs=[]; ab=math.radians(16)
    for c in range(nt+1):
        t=c/nt; th=ab+(2*math.pi-2*ab)*t
        s,cz=math.sin(th),-math.cos(th)
        bico=.08*suave(.12,0,min(t,1-t))+.10*suave(.80,1,1-abs(t-.5)*2)
        comp=.205+bico+.045*abs(s)
        for i in range(nv+1):
            h=i/nv; r=.095+comp*h
            vs.append((s*r*1.12, cz*r*.92+.015, 1.70-.02*h-.10*suave(0,.25,h)+.055*suave(.1,.5,h)))
    n=nv+1
    for c in range(nt):
        for i in range(nv):
            a=c*n+i; fs.append((a,a+1,a+n+1,a+n))
    o=novo("manto",vs,fs)
    # O casaco ja vestido tambem segura o manto.
    with bpy.data.libraries.load(P+"p_casaco.blend") as (a,b): b.objects=["casaco"]
    k=b.objects[0]; sc.collection.objects.link(k); colide(k,.014); colide(corpo,.03)
    simula(o,lambda c:1.0 if math.hypot(c.x/1.12,(c.y-.015)/.92)<.115 else 0,45,massa=.5,dobra=3.0,esp=.01,cresce=.0,auto=False)
    acaba(o,relaxa=2)
