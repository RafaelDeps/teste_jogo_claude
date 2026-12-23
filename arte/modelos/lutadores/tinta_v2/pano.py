"""Pecas de tecido simuladas no corpo. uso: blender -b heroi.blend -P pano.py -- peca"""
import sys, os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from comum import *
from mathutils.kdtree import KDTree
qual=sys.argv[sys.argv.index("--")+1]; corpo=bpy.data.objects["corpo"]; sc=bpy.context.scene
grupo={g.index:g.name for g in corpo.vertex_groups}
dono={v.index:grupo[max(v.groups,key=lambda g:g.weight).group] if v.groups else "cabeca" for v in corpo.data.vertices}
def recorte(nome,aceita,folga,alisa=6):
    me=corpo.data; ok={v.index for v in me.vertices if aceita(v.co,dono[v.index])}
    bm=bmesh.new(); bm.from_mesh(me)
    for l in list(bm.verts.layers.float_color)+list(bm.verts.layers.deform): (bm.verts.layers.deform if l in list(bm.verts.layers.deform) else bm.verts.layers.float_color).remove(l)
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
def rasgo(c,cy,cz,amp,n=11):
    """Dentes tortos em volta da cava: manga arrancada na mao."""
    a=(math.atan2(c.z-cz,c.y-cy)/math.tau+.5)*n+.35*math.sin(c.z*60+(3 if c.x>0 else 0)); f=a-math.floor(a); k=math.floor(a)*(1 if c.x>0 else 2.7); h=.45+.55*abs(math.sin(k*12.9+1.7)); return amp*h*(f/.62 if f<.62 else (1-f)/.38)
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
def acaba(o,relaxa=0):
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
TRONCO=("peito","cintura","quadril","pescoco")
if qual=="calca":
    def folga(c): return .009+.011*suave(1.04,.86,c.z)+.014*suave(.62,.48,c.z)
    o=recorte("calca",lambda c,d:d.startswith(("coxa","canela","quadril","cintura")) and .36<c.z<1.085 and abs(c.x)<.30,folga)
    # Barra enfiada na bota, com o pano sobrando por cima.
    colide(corpo,.004); simula(o,lambda c:1.0 if c.z>1.045 or c.z<.40 else 0,70,cresce=.10,dobra=.55,grav=1.3)
    acaba(o,2)
elif qual=="regata":
    o=recorte("regata",lambda c,d:(d in TRONCO or d.startswith(("clavicula","coxa"))) and .98<c.z<1.56 and abs(c.x)<.24,.004,alisa=4)
    def dentro(c):
        """Positivo onde ha pano: decote fundo, alca larga, cava aberta."""
        x=abs(c.x); r=[c.z-1.030]
        dec=(1.402+max(0,x/.088)**2.6*.105) if c.y<.01 else (1.440+max(0,x/.080)**2.4*.085)
        r.append(max(dec-c.z,(x-.098)*.9)) if c.z>1.34 else None
        cava=.140-.016*suave(1.45,1.38,c.z)+.060*suave(1.345,1.300,c.z); r.append(cava-x)
        return min(r)
    mod(o,'SMOOTH',factor=.5,iterations=10); pele_fora(o,.004)
    for v in o.data.vertices:
        c=v.co
        if c.y<0 and c.z<1.28: c.y=min(c.y,c.y+(-.150+(1.28-c.z)*.06+2.0*max(0,abs(c.x)-.05)**1.2-c.y)*suave(1.28,1.20,c.z)*.7)
    recorta(o,dentro,6); pele_fora(o,.0045)
    colide(corpo,.003); ar=arvore(o)
    simula(o,lambda c:1.0 if c.z>1.33 else (.10 if c.z<1.06 else 0),40,cresce=.055,dobra=.35,grav=.8,esp=.0035,auto=False)
    pele_fora(o,.004); acaba(o,1)
elif qual=="fraque":
    o=recorte("fraque",lambda c,d:(d in TRONCO or d.startswith(("clavicula","coxa")) or (d.startswith("braco") and (c.z>1.325 or abs(c.x)<.182))) and .98<c.z<1.54 and abs(c.x)<.24,lambda c:.013+.004*suave(1.40,1.47,c.z),alisa=8)
    def dentro(c):
        x=abs(c.x); r=[]
        if c.y<.02:
            # Frente aberta: fecha para baixo em bico, como colete de fraque.
            r.append(x-(.066+.052*suave(1.30,1.50,c.z)+.012*suave(1.20,1.10,c.z)))
            r.append(c.z-(1.028+1.15*max(0,x-.098)+.55*max(0,.098-x)))
        else: r.append(c.z-1.125)
        gola=1.497+.030*suave(.02,.06,c.y); r.append(max(gola-c.z,x-.075))
        r.append((.196-.012*suave(1.43,1.36,c.z)-.004*suave(1.33,1.28,c.z)+.030*suave(1.285,1.24,c.z))+rasgo(c,.010,1.385,.017)*suave(1.27,1.31,c.z)-x)
        return min(r)
    mod(o,'SMOOTH',factor=.5,iterations=12); pele_fora(o,.012)
    # Alfaiataria: do busto para baixo o pano cai reto, em vez de colar na barriga; atras faz a cintura.
    for v in o.data.vertices:
        c=v.co
        if c.y<.0 and c.z<1.30: c.y=min(c.y,c.y+(-.158+(1.30-c.z)*.03+2.2*max(0,abs(c.x)-.085)**1.25-c.y)*suave(1.30,1.25,c.z)*.85)
        if c.y>.02 and c.z<1.30: c.y+=.010*suave(1.30,1.20,c.z)
    mod(o,'SMOOTH',factor=.5,iterations=4)
    recorta(o,dentro)
    bm=bmesh.new(); bm.from_mesh(o.data); pos=[v.co.copy() for v in bm.verts if v.is_boundary]; bm.free(); kd=KDTree(len(pos)); [kd.insert(c,i) for i,c in enumerate(pos)]; kd.balance()
    colide(corpo,.009); simula(o,lambda c:1.0 if kd.find(c)[2]<.010 else 0,45,cresce=.035,dobra=2.0,grav=.7,esp=.006,auto=False)
    pele_fora(o,.010); acaba(o,2)
elif qual=="cauda":
    # Duas caudas compridas, em ponta, abertas no meio das costas.
    nt,nv=110,70; vs=[];fs=[]; ab=math.radians(82)
    for col in range(nt+2):
        k=col if col<=nt//2 else col-1; t=k/nt; th=ab+(2*math.pi-2*ab)*t; meio=1-abs(t-.5)*2; lado=-1 if col<=nt//2 else 1
        fim=1.10-.10*suave(0,.08,meio)-.52*min(1,max(0,(meio-.05)/.70))**1.25+.20*max(0,(meio-.75)/.25)**1.1
        for i in range(nv+1):
            h=i/nv; z=1.150+(fim-1.150)*h; q=1.150-z
            rx=.150+.26*q**.85; ry=.088+.34*q**.85; pr=1+.07*suave(.05,.3,q)*math.sin(th*8); x=math.sin(th)*rx*pr; y=-math.cos(th)*ry*pr-.014
            if q>.05: x+=lado*.055*suave(.02,.45,q)*suave(.6,1,meio)
            vs.append((x,y,z))
    n=nv+1
    for c in range(nt+1):
        for i in range(nv):
            if c==nt//2 and i>=nv*.10: continue
            a=c*n+i; fs.append((a,a+1,a+n+1,a+n))
    m=bpy.data.meshes.new("cauda"); m.from_pydata(vs,[],fs); m.update(); o=bpy.data.objects.new("cauda",m); sc.collection.objects.link(o)
    ativo(o); bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.mesh.remove_doubles(threshold=.0004); bpy.ops.mesh.normals_make_consistent(inside=False); bpy.ops.object.mode_set(mode='OBJECT')
    with bpy.data.libraries.load(P+"p_calca.blend") as (a,b): b.objects=["calca"]
    sc.collection.objects.link(b.objects[0]); colide(b.objects[0],.010,3114); colide(corpo,.016); simula(o,lambda c:1.0 if c.z>1.112 else 0,42,massa=.45,dobra=3.0,esp=.012,vento=45,auto=False)
    acaba(o,2)
