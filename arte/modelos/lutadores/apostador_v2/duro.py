"""Pecas duras: mascara, cinto, luvas, corrente, botas, gola. Abre junto.blend e grava pronto.blend."""
import bpy, bmesh, math, os
from mathutils import Vector, Matrix
from mathutils.bvhtree import BVHTree
import os; P=os.path.dirname(os.path.abspath(__file__))+"/"
R=P+"../guardados/apostador_v1.py"
sc=bpy.context.scene; corpo=bpy.data.objects["corpo"]
CORES={"pano":"#2b2736","pano2":"#3a3448","forro":"#6326d8","colete":"#43306e","calca":"#26232f","couro":"#241f29","couro2":"#4d3a3c","ouro":"#c9973f","metal":"#a3a7b8","metal2":"#565a6e","mascara":"#ece4d6","osso":"#efe7da","aceso":"#b98aff","pele":"#0c0a10"}
def linear(h):
    c=[int(h[i:i+2],16)/255 for i in(1,3,5)]; return tuple(x/12.92 if x<=.04045 else((x+.055)/1.055)**2.4 for x in c)
MAT={}
for n,h in CORES.items():
    m=bpy.data.materials.new(n); m.diffuse_color=(*linear(h),1); m.use_nodes=True; MAT[n]=m
def suave(a,b,v):
    t=min(1,max(0,(v-a)/(b-a))); return t*t*(3-2*t)
def obj(nome,vs,fs,mat,liso=True,normal=True):
    m=bpy.data.meshes.new(nome); m.from_pydata([tuple(v) for v in vs],[],fs); m.update()
    o=bpy.data.objects.new(nome,m); sc.collection.objects.link(o); m.materials.append(MAT[mat])
    if normal:
        bm=bmesh.new(); bm.from_mesh(m); bmesh.ops.recalc_face_normals(bm,faces=bm.faces); bm.to_mesh(m); bm.free()
    for p in m.polygons: p.use_smooth=liso
    return o
def ativo(o):
    bpy.ops.object.select_all(action='DESELECT'); o.hide_set(False); o.select_set(True); bpy.context.view_layer.objects.active=o
def mod(o,tipo,**k):
    ativo(o); m=o.modifiers.new("m",tipo)
    for a,b in k.items(): setattr(m,a,b)
    bpy.ops.object.modifier_apply(modifier="m")
def chanfro(o,larg=.004,seg=2):
    mod(o,'BEVEL',width=larg,segments=seg,limit_method='ANGLE',angle_limit=math.radians(28)); 
    for p in o.data.polygons: p.use_smooth=True
    ativo(o); bpy.ops.object.shade_auto_smooth(angle=math.radians(38)) if False else None
    return o
def base(origem,z,x=None):
    """Matriz com Z na direcao pedida e X perto de x."""
    z=z.normalized(); x=Vector(x or(1,0,0)); y=z.cross(x).normalized(); x=y.cross(z)
    M=Matrix((x,y,z)).transposed().to_4x4(); M.translation=origem; return M
def placa(nome,pts,esp,mat,M,bev=.003):
    """Poligono (x,y) com espessura em z, na matriz M."""
    n=len(pts); vs=[M@Vector((*p,0)) for p in pts]+[M@Vector((*p,esp)) for p in pts]
    fs=[tuple(range(n))[::-1],tuple(range(n,2*n))]+[(i,(i+1)%n,n+(i+1)%n,n+i) for i in range(n)]
    return chanfro(obj(nome,vs,fs,mat),bev)
def loft(nome,aneis,mat,fecha=True,tampa=False):
    n=len(aneis[0]); vs=[v for a in aneis for v in a]; fs=[]
    for i in range(len(aneis)-1):
        for j in range(n if fecha else n-1): fs.append((i*n+j,i*n+(j+1)%n,(i+1)*n+(j+1)%n,(i+1)*n+j))
    if tampa: fs+= [tuple(range(n)),tuple(range(len(vs)-n,len(vs)))]
    return obj(nome,vs,fs,mat)
def anel(M,rx,ry,n=32,pot=2.0,fase=0):
    r=[]
    for i in range(n):
        a=math.tau*i/n+fase; c,s=math.cos(a),math.sin(a)
        r.append(M@Vector((rx*math.copysign(abs(c)**(2/pot),c),ry*math.copysign(abs(s)**(2/pot),s),0)))
    return r
def espelha(o):
    c=o.copy(); c.data=o.data.copy(); c.name=o.name+"_R"; sc.collection.objects.link(c); c.data.transform(Matrix.Scale(-1,4,(1,0,0))); c.data.flip_normals(); return c
def pinta(o,mats): o.data.materials.clear(); [o.data.materials.append(MAT[m]) for m in mats]

# ---------- tecidos: espessura, forro e barra
def tecido(nome,fora,dentro,esp=.007,barra=0,mbarra="pano2",sub=1):
    o=bpy.data.objects[nome]; pinta(o,[fora,dentro,mbarra])
    bm=bmesh.new(); bm.from_mesh(o.data); bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    c=sum((f.calc_center_median() for f in bm.faces),Vector())/len(bm.faces)
    if sum((f.calc_center_median()-c).normalized().dot(f.normal) for f in bm.faces)<0: bmesh.ops.reverse_faces(bm,faces=bm.faces)
    if barra:
        perto={v for v in bm.verts if v.is_boundary and barra(v.co)}
        for f in bm.faces:
            if any(v in perto for v in f.verts): f.material_index=2
    bm.to_mesh(o.data); bm.free()
    if sub: mod(o,'SUBSURF',levels=sub)
    mod(o,'SOLIDIFY',thickness=esp,offset=-1,material_offset=1,material_offset_rim=2 if barra else 0)
    for p in o.data.polygons:
        p.use_smooth=True; p.material_index=min(p.material_index,2)
    return o
bm=bmesh.new(); bm.from_mesh(bpy.data.objects["manto"].data); bmesh.ops.delete(bm,geom=[v for v in bm.verts if (lambda r:r<.110 or (r<.172 and v.co.z>1.604) )(math.hypot(v.co.x/1.12,(v.co.y-.015)/.92))],context='VERTS'); bm.to_mesh(bpy.data.objects["manto"].data); bm.free()
bm=bmesh.new(); bm.from_mesh(bpy.data.objects["capuz"].data); ponta=[v for v in bm.verts if v.co.z>1.955 and v.co.y>-.17]
bmesh.ops.remove_doubles(bm,verts=[v for v in ponta if abs(v.co.x)<.075 and v.co.y>-.12],dist=.017); ponta=[v for v in bm.verts if v.co.z>1.955 and v.co.y>-.17]
bmesh.ops.holes_fill(bm,edges=[e for e in bm.edges if e.is_boundary and all(v.co.z>1.95 and v.co.y>-.15 for v in e.verts)],sides=0)
for v in ponta:
    if v.co.y>-.13: v.co.z=min(v.co.z,1.988)
for _ in range(25): bmesh.ops.smooth_vert(bm,verts=ponta,factor=.5,use_axis_x=True,use_axis_y=True,use_axis_z=True)
# A barra solta do capuz fica dentro da gola.
for v in bm.verts:
    if v.co.z<1.67 and v.co.y>-.08:
        q=math.hypot(v.co.x/1.12,(v.co.y-.015)/.92); lim=.150+.05*suave(1.60,1.67,v.co.z)
        if q>lim: v.co.x*=lim/q; v.co.y=.015+(v.co.y-.015)*lim/q
bm.to_mesh(bpy.data.objects["capuz"].data); bm.free()
bm=bmesh.new(); bm.from_mesh(bpy.data.objects["colete"].data); bmesh.ops.delete(bm,geom=[v for v in bm.verts if v.co.y>.0 and v.co.z<1.57 or abs(v.co.x)>.135],context='VERTS'); bm.to_mesh(bpy.data.objects["colete"].data); bm.free()
tecido("saia","pano","forro",.008,lambda c:c.z<1.1 or abs(c.x)<.16 and c.y<0)
tecido("manto","pano2","forro",.008,lambda c:math.hypot(c.x/1.12,(c.y-.015)/.92)>.225 or (c.y<-.05 and abs(c.x)<.10 and c.z<1.565) or (c.y>.05 and c.z<1.56),"forro")
# Na axila o pano simulado fica amassado nele mesmo e rasga quando o braco sobe: estica esse trecho.
bm=bmesh.new(); bm.from_mesh(bpy.data.objects["casaco"].data)
for raio,voltas in((.085,30),(.055,60)):
    axila=[v for v in bm.verts if (Vector((abs(v.co.x),v.co.y,v.co.z))-Vector((.215,.01,1.39))).length<raio and not v.is_boundary]
    for _ in range(voltas): bmesh.ops.smooth_vert(bm,verts=axila,factor=.5,use_axis_x=True,use_axis_y=True,use_axis_z=True)
bm.to_mesh(bpy.data.objects["casaco"].data); bm.free()
tecido("casaco","pano","pano",.008)
# A capa nunca entra no casaco: o que afundou volta para cima dele.
ma=bpy.data.objects["manto"]; ar=BVHTree.FromObject(bpy.data.objects["casaco"],bpy.context.evaluated_depsgraph_get())
for v in ma.data.vertices:
    c=Vector((0,.01,v.co.z-.05)); d=v.co-c; L=d.length; d.normalize(); h=ar.ray_cast(c+d*(L+.12),-d,.30)
    if h[0]:
        falta=(h[0]-c).length+.011-L
        if falta>0: v.co+=d*falta
mod(ma,'SMOOTH',factor=.4,iterations=3)
tecido("capuz","pano2","pano",.010,lambda c:c.y<-.09,"pano")
tecido("colete","colete","colete",.004)
tecido("calca","calca","calca",.004,sub=0)

# ---------- mascara: o mesmo rosto gravado ja aprovado, em tamanho humano
src=open(R).read(); src=src[src.index("def suave"):src.index("def fazer_mascara")]
ns={"math":math,"linear":linear,"MASCARA":"#f3ece0","QUEIXEIRA":"#a9a2b4","GRAVADO":"#2b1c40","FENDA":"#050308","FORRO":"#6d2fd6"}
exec(src,ns); E=.66; nu,nv=160,210; vs,cs,fs=[],[],[]
for i in range(nv+1):
    y=.37*i/nv; w=ns["valor"](ns["LARGURA"],y)
    for j in range(nu+1):
        u=-1+2*j/nu; f,c=ns["rosto"](u*w,y); f*=1-suave(.86,1,abs(u))
        prof=.13*abs(u)**2.3-.018*math.sin(math.pi*y/.37)+.03*suave(.27,.37,y)-f*1.15
        vs.append((u*w*E,-.158+prof*E,1.688+y*E)); cs.append(c)
n=nu+1; fs=[(i*n+j,i*n+j+1,(i+1)*n+j+1,(i+1)*n+j) for i in range(nv) for j in range(nu)]
m=obj("mascara",vs,fs,"mascara",normal=False)
at=m.data.color_attributes.new("Cor",'FLOAT_COLOR','POINT')
for i,c in enumerate(cs): at.data[i].color=(c[0],c[1],c[2],1)
mod(m,'SOLIDIFY',thickness=.008,offset=-1)
for s in(1,-1):
    M=base(Vector((.0455*s,-.139,1.688+.2315*E)),Vector((.15*s,-1,0)),(1,0,.2*s))
    placa("fio",[(-.016,-.0022),(.016,-.0016),(.017,.0022),(-.015,.0014)],.004,"aceso",M,.001)
    o=obj("pino",*(lambda b:([v.co.copy() for v in b.verts],[[v.index for v in f.verts] for f in b.faces]))((lambda b:(bmesh.ops.create_uvsphere(b,u_segments=12,v_segments=8,radius=.0062),b.verts.index_update(),b)[2])(bmesh.new())),"metal2")
    o.data.transform(Matrix.Translation((.066*s,-.120,1.688+.108*E)))
# Pescoco e cabeca somem no escuro do capuz.
# ---------- gola enrolada: assenta em cima da capa e fecha num broche
man=BVHTree.FromObject(bpy.data.objects["manto"],bpy.context.evaluated_depsgraph_get()); C=[]; nn=96
for i in range(nn):
    a=math.tau*i/nn; x,y=math.sin(a)*.182,-math.cos(a)*.166+.022; h=None
    for k in (0,.012,.024,.036,.05):
        h=man.ray_cast(Vector((x*(1+k*4),y*(1+k*4) if y>0 else y-k,2.2)),Vector((0,0,-1)))[0]
        if h: break
    C.append(Vector((x,y,h.z if h else float("nan"))))
bons=[i for i in range(nn) if C[i].z==C[i].z]
for i in range(nn):
    if C[i].z!=C[i].z:
        p_=max([b for b in bons if b<i],default=bons[-1]-nn); q_=min([b for b in bons if b>i],default=bons[0]+nn); t=(i-p_)/(q_-p_); C[i].z=C[p_%nn].z*(1-t)+C[q_%nn].z*t
for i in range(nn):
    k=suave(.15,-.75,math.cos(math.tau*i/nn)); C[i].z+=(1.592-C[i].z)*k; C[i].y+=(.206*-math.cos(math.tau*i/nn)-C[i].y)*k
for _ in range(8): C=[(C[i-1]+C[i]*2+C[(i+1)%nn])/4 for i in range(nn)]
A=[]
for i in range(nn):
    a=math.tau*i/nn; fr_=suave(.93,1,math.cos(a)); T=(C[(i+1)%nn]-C[i-1]).normalized(); F=Vector((math.sin(a),-math.cos(a),0)); U=T.cross(F).normalized(); U=U if U.z>0 else -U
    an=[]
    for k in range(20):
        b=math.tau*k/20; ra=.021+.0035*math.sin(3*b+5*a)+.002*math.sin(9*a+b); an.append(C[i]+F*(ra*1.35*math.cos(b)*(1-.35*fr_))+U*(ra*math.sin(b)*(1-.1*fr_)+.006))
    A.append(an)
A.append(A[0]); go=loft("gola",A,"pano2"); mod(go,'SUBSURF',levels=1)
B0=C[0]; M=base(Vector((0,B0.y-.026,B0.z+.004)),Vector((0,-1,.25)),(1,0,0))
placa("broche",[(0,.040),(.027,0),(0,-.040),(-.027,0)],.010,"ouro",M,.003); placa("broche2",[(0,.024),(.016,0),(0,-.024),(-.016,0)],.016,"forro",M,.002)
# ---------- lapela
for s in():
    a=[]
    for k in range(15):
        t=k/14; th=math.radians(28+152*t)
        x,y=math.sin(th),-math.cos(th); h=.115-.035*math.sin(math.pi*t)-.02*t
        r0=Vector((x*.112*s,y*.098+.02,1.592+.02*t)); r1=Vector((x*(.150)*s,y*.135+.02,1.592+.02*t+h))
        a.append([r0,r0.lerp(r1,.35)+Vector((x*s*.006,y*.006,0)),r0.lerp(r1,.7)+Vector((x*s*.006,y*.006,0)),r1])
    g=loft("gola",a,"pano",fecha=False); mod(g,'SUBSURF',levels=1); mod(g,'SOLIDIFY',thickness=.008,offset=0)
cas=bpy.data.objects["casaco"]; arv=BVHTree.FromObject(cas,bpy.context.evaluated_depsgraph_get())
def noCorpo(arvore,x,z,ate=.02):
    h=arvore.ray_cast(Vector((x,-1,z)),Vector((0,1,0))); return h[0].y if h[0] else ate
for s in(1,-1):
    pts=[(.062,1.235),(.120,1.56),(.170,1.545),(.150,1.485),(.178,1.468),(.085,1.24)]
    # Lapela: triangula fino e assenta no casaco.
    vs=[];fs=[]; L=[(.060,1.225),(.072,1.30),(.088,1.38),(.104,1.46),(.120,1.545)]; O=[(.066,1.225),(.108,1.32),(.150,1.41),(.186,1.482),(.168,1.555)]
    for (a,b) in zip(L,O):
        for k in range(6):
            t=k/5; x=a[0]+(b[0]-a[0])*t; z=a[1]+(b[1]-a[1])*t; vs.append(Vector((x*s,noCorpo(arv,max(x,a[0]+.012)*s,z)-.008-.010*math.sin(math.pi*min(1,t*1.1)),z)))
    for i in range(4):
        for k in range(5): a=i*6+k; fs.append((a,a+1,a+7,a+6))
    l=obj("lapela",vs,fs,"forro"); mod(l,'SUBSURF',levels=2,subdivision_type='SIMPLE'); mod(l,'SOLIDIFY',thickness=.007,offset=0)
# Botoes do colete
col=BVHTree.FromObject(bpy.data.objects["colete"],bpy.context.evaluated_depsgraph_get())
for z in(1.27,1.33,1.39,1.45): 
    y=noCorpo(col,0,z); M=base(Vector((0,y+.002,z)),Vector((0,-1,.15)),(1,0,0)); placa("botao",[(.011*math.cos(a),.011*math.sin(a)) for a in [math.tau*i/6 for i in range(6)]],.007,"ouro",M,.002)
y0=[noCorpo(col,0,z) for z in(1.24,1.5)]
# Pontas do colete por cima da calca, cruzando na frente.
cal=BVHTree.FromObject(bpy.data.objects["calca"],bpy.context.evaluated_depsgraph_get())
for s in(1,-1):
    vs=[];fs=[]; nl,nc=16,14
    for i in range(nl+1):
        for k in range(nc+1):
            u=k/nc; x=-.022+.150*u; fim=1.075-.135*(1-abs(u-.42)/.58 if u>.42 else u/.42); z=1.215+(fim-1.215)*i/nl
            y=min(noCorpo(cal,x*s,max(z,1.07),.0),noCorpo(col,x*s,max(z,1.10),.0)); vs.append(Vector((x*s,min(y,-.135+.6*max(0,abs(x)-.05))-.010-(.006 if s>0 else 0)-.02*i/nl,z)))
    for i in range(nl):
        for k in range(nc): a=i*(nc+1)+k; fs.append((a,a+1,a+nc+2,a+nc+1))
    o=obj("ponta_colete",vs,fs,"colete"); o.data.materials.append(MAT["forro"])
    mod(o,'SMOOTH',factor=.5,iterations=6)
    for p_ in o.data.polygons:
        if p_.index//nc>=nl-1: p_.material_index=1
    mod(o,'SUBSURF',levels=1); mod(o,'SOLIDIFY',thickness=.006,offset=0)
# ---------- cinto
def cinto(nome,z,rx,ry,alt,mat,inc=0,esp=.009,cy=-.004):
    A=[]
    for i in range(72):
        a=math.tau*i/72; c,s_=math.sin(a),-math.cos(a); zz=z+inc*c
        A.append([Vector((c*rx,s_*ry+cy,zz-alt/2)),Vector((c*(rx+esp),s_*(ry+esp)+cy,zz-alt/2+.004)),Vector((c*(rx+esp),s_*(ry+esp)+cy,zz+alt/2-.004)),Vector((c*rx,s_*ry+cy,zz+alt/2))])
    A.append(A[0]); return loft(nome,A,mat,fecha=False)
cinto("cinto",1.212,.200,.172,.062,"couro2")
M=base(Vector((0,-.184,1.212)),Vector((0,-1,0)),(1,0,0))
placa("fivela",[(-.044,0),(-.024,.036),(.024,.036),(.044,0),(.024,-.036),(-.024,-.036)],.010,"ouro",M,.003)
placa("fivela2",[(0,.024),(.017,0),(0,-.024),(-.017,0)],.016,"forro",M,.002)
# A correia de baixo acompanha a saia de verdade, em vez de um oval que entrava no pano.
sa=BVHTree.FromObject(bpy.data.objects["saia"],bpy.context.evaluated_depsgraph_get()); R=[]
for i in range(72):
    a=math.tau*i/72; d=Vector((math.sin(a),-math.cos(a),0)); z=1.135-.05*math.sin(a); r_=0
    for dz in(-.017,0,.017):
        h=sa.ray_cast(d*.6+Vector((0,-.004,z+dz)),-d,.6)[0]
        if h: r_=max(r_,(h-Vector((0,-.004,z+dz))).length)
    R.append(max(r_+.003,1/math.hypot(math.sin(a)/.215,math.cos(a)/.187)))
R=[max(R[(i+k)%72] for k in(-1,0,1)) for i in range(72)]
for _ in range(3): R=[(R[i-1]+R[i]*2+R[(i+1)%72])/4 for i in range(72)]
A=[]
for i in range(72):
    a=math.tau*i/72; d=Vector((math.sin(a),-math.cos(a),0)); z=1.135-.05*math.sin(a); o_=Vector((0,-.004,z))
    A.append([o_+d*R[i]+Vector((0,0,-.017)),o_+d*(R[i]+.009)+Vector((0,0,-.013)),o_+d*(R[i]+.009)+Vector((0,0,.013)),o_+d*R[i]+Vector((0,0,.017))])
A.append(A[0]); loft("cinto2",A,"couro",fecha=False)
# Estojo do baralho na coxa direita, cartas aparecendo.
M=base(Vector((.232,-.075,1.02)),Vector((1,-.45,0)),(0,1,.06))
placa("estojo",[(-.042,-.062),(.042,-.062),(.048,.034),(-.048,.034)],.036,"couro2",M,.005)
placa("aba_estojo",[(-.050,.040),(.050,.040),(.046,-.012),(0,-.036),(-.046,-.012)],.042,"couro",M,.004)
placa("ouros",[(0,.018),(.012,0),(0,-.018),(-.012,0)],.047,"ouro",M@Matrix.Translation((0,-.004,0)),.002)
for k,g in enumerate((-9,0,9)):
    placa("carta",[(-.029,-.02),(.029,-.02),(.029,.062),(-.029,.062)],.003,"osso",M@Matrix.Translation((0,.018,.008+.008*k))@Matrix.Rotation(math.radians(g),4,'Z'),.001)
# Dois dados pendurados do outro lado.
def dado(M,t=.021):
    b=bmesh.new(); bmesh.ops.create_cube(b,size=2*t); b.verts.index_update(); o=obj("dado",[M@v.co for v in b.verts],[[v.index for v in f.verts] for f in b.faces],"osso"); chanfro(o,.004,3)
    P2={1:[(0,0)],2:[(-1,1),(1,-1)],3:[(-1,1),(0,0),(1,-1)],5:[(-1,1),(1,1),(0,0),(-1,-1),(1,-1)],4:[(-1,1),(1,1),(-1,-1),(1,-1)],6:[(-1,1),(1,1),(-1,0),(1,0),(-1,-1),(1,-1)]}
    for num,eixo in((1,(0,0,1)),(6,(0,0,-1)),(2,(1,0,0)),(5,(-1,0,0)),(3,(0,1,0)),(4,(0,-1,0))):
        e=Vector(eixo); X=base(e*t,e,(0,1,0) if abs(e.x)>.5 else (1,0,0))
        for x,y in P2[num]: placa("pinta",[(.0036*math.cos(a)+x*t*.5,.0036*math.sin(a)+y*t*.5) for a in [math.tau*i/8 for i in range(8)]],.0012,"forro",M@X@Matrix.Translation((0,0,-.0002)),.0003)
def elo(M,R=.011,r=.0032,mat="metal"):
    A=[]
    for i in range(14):
        a=math.tau*i/14; c=Vector((math.cos(a)*R*.72,math.sin(a)*R*1.25,0)); d=Vector((math.cos(a),math.sin(a),0)); A.append([M@(c+d*r*math.cos(b)+Vector((0,0,r*math.sin(b)))) for b in [math.tau*k/7 for k in range(7)]])
    A.append(A[0]); return loft("elo",A,mat)
for q,(x,y,z0,comp) in enumerate(((-.228,-.060,1.172,9),(-.222,-.096,1.168,6))):
    for k in range(comp): elo(Matrix.Translation((x-.004*k,y-.002*k,z0-.019*k))@Matrix.Rotation(math.pi/2*(k%2)+.4,4,'Z')@Matrix.Rotation(math.pi/2,4,'X'),.0095,.0026)
    dado(Matrix.Translation((x-.004*comp,y-.002*comp-.004,z0-.019*comp-.024))@Matrix.Rotation(.5+q,4,'Z')@Matrix.Rotation(.3-q*.5,4,'X'))

# ---------- bracos: punho virado do casaco, manopla, luva
bvc=BVHTree.FromObject(corpo,bpy.context.evaluated_depsgraph_get())
de,ate,pal=Vector((.339,.010,1.321)),Vector((.460,-.073,1.063)),Vector((.517,-.132,.952)); r=(ate-de).normalized()
def noBraco(t): return base(de+(ate-de)*t,r,(0,-1,0))
def tubo(nome,perf,mat,n=40,pot=2.4): return loft(nome,[anel(noBraco(t),a,a*1.02,n,pot) for t,a in perf],mat)
def par(o): espelha(o); return o
p=tubo("punho",[(.42,.066),(.40,.074),(.44,.083),(.58,.088),(.70,.094),(.715,.090),(.70,.084),(.60,.076)],"pano2"); par(p)
par(tubo("punho_forro",[(.69,.085),(.705,.0965),(.735,.0975),(.742,.091),(.70,.082)],"forro"))
par(tubo("manopla",[(.50,.044),(.62,.060),(.70,.063),(.74,.0605),(.92,.047),(1.0,.043),(1.03,.045),(1.045,.042),(1.03,.036)],"couro"))
for t,a in((.82,.0565),(.94,.0485)): par(tubo("tira",[(t-.022,a),(t-.02,a+.004),(t+.02,a+.002),(t+.022,a-.002)],"couro2"))
# Luva: a propria mao, com um tico de folga.
g={x.index:x.name for x in corpo.vertex_groups}
bm=bmesh.new(); bm.from_mesh(corpo.data); bm.normal_update()
for v in bm.verts: v.co+=v.normal*.0035
bmesh.ops.delete(bm,geom=[v for v in bm.verts if not (abs(v.co.x)>.38 and (Vector((abs(v.co.x),v.co.y,v.co.z))-de).dot(r)>.9*(ate-de).length)],context='VERTS')
mm=bpy.data.meshes.new("luva"); bm.to_mesh(mm); bm.free(); o=bpy.data.objects.new("luva",mm); sc.collection.objects.link(o); mm.materials.append(MAT["couro"]); [setattr(p_,"use_smooth",True) for p_ in mm.polygons]
# Placa nas costas da mao com a face do dado.
d=(pal-ate).normalized(); N=Vector((1,-.25,.45)); N=(N-d*N.dot(d)).normalized(); c=ate.lerp(pal,.62)
h=bvc.ray_cast(c+N*.2,-N); c=h[0]; N=(h[1]*.6+N*.4).normalized()
M=base(c+N*.002,N,d)
par(placa("placa_mao",[(-.040,-.026),(-.030,-.036),(.022,-.038),(.036,-.026),(.036,.026),(.022,.038),(-.030,.036),(-.040,.026)],.0085,"couro2",M,.003))
for x,y in((-1,-1),(1,-1),(0,0),(-1,1),(1,1)): par(placa("pinta_mao",[(.0062*math.cos(a)+x*.020-.002,.0062*math.sin(a)+y*.018) for a in[math.tau*i/10 for i in range(10)]],.0108,"osso",M,.0012))
# Corrente enrolada no antebraco direito dele.
volta=46; pts=[]
for i in range(volta*4):
    t=.76+.17*i/(volta*4); a=math.tau*3.2*i/(volta*4); raio=.0655-.10*(t-.76)
    pts.append(noBraco(t)@Vector((raio*math.cos(a),raio*math.sin(a),0)))
i=0; k=0
while i<len(pts)-2:
    q=pts[i]; T=(pts[i+1]-q).normalized(); c0=de+(ate-de)*((q-de).dot(r)/(ate-de).length); N=(q-c0).normalized()
    M=base(q,N,T)@Matrix.Rotation(math.pi/2,4,'Z')
    if k%2: M=M@Matrix.Rotation(math.pi/2,4,'Y')
    o=elo(M,.0105,.0030); o.data.transform(Matrix.Scale(-1,4,(1,0,0))); o.data.flip_normals()
    j=i
    while j<len(pts)-1 and (pts[j]-q).length<.0185: j+=1
    if j==i: break
    i=j; k+=1

# ---------- botas
H,T=Vector((.160,.116,0)),Vector((.232,-.178,0)); f=(T-H).normalized(); L=(T-H).length; lado=Vector((-f.y,f.x,0))
A=[]
for s,wm,topo in((0,.026,.09),(.05,.037,.125),(.16,.041,.150),(.32,.040,.150),(.45,.041,.118),(.6,.046,.088),(.74,.047,.070),(.86,.038,.056),(.95,.023,.044),(1.0,.009,.034)):
    M=Matrix((lado,Vector((0,0,1)),f)).transposed().to_4x4(); M.translation=H+f*L*s+Vector((0,0,.012+topo/2)); A.append(anel(M,wm,topo/2,28,2.7))
pe=loft("bota",A,"couro",tampa=True)
A=[]
for z,x,y,rx,ry in((.06,.165,.075,.040,.052),(.12,.166,.070,.042,.055),(.18,.165,.071,.045,.056),(.26,.161,.068,.054,.062),(.34,.156,.062,.062,.068),(.41,.153,.056,.066,.072),(.455,.151,.050,.070,.076)):
    A.append(anel(Matrix.Translation((x,y,z)),rx,ry,36,2.3))
cano=loft("cano",A,"couro",tampa=True)
ativo(pe); cano.select_set(True); bpy.ops.object.join(); pe.data.materials.clear(); pe.data.materials.append(MAT["couro"])
mod(pe,'REMESH',mode='VOXEL',voxel_size=.0055,use_smooth_shade=True); mod(pe,'SMOOTH',factor=.5,iterations=9); par(pe)
A=[anel(Matrix.Translation((x,y,z)),rx,ry,48,2.3) for z,x,y,rx,ry in((.40,.153,.054,.068,.074),(.39,.153,.054,.078,.085),(.44,.151,.048,.088,.096),(.488,.150,.040,.096,.104),(.494,.150,.040,.092,.100),(.47,.150,.042,.080,.088))]
par(loft("dobra_bota",A,"couro2"))
def sola(nome,s0,s1,z0,z1,mat,fg=.0035):
    pf=[(0,.030),(.05,.040),(.16,.043),(.32,.040),(.45,.042),(.6,.049),(.74,.050),(.86,.041),(.95,.025),(1.0,.009)]
    def larg(s):
        for (a,b),(c_,d_) in zip(pf,pf[1:]):
            if s<=c_: return b+(d_-b)*(s-a)/(c_-a)
        return pf[-1][1]
    S_=[s0+(s1-s0)*i/16 for i in range(17)]; e=[H+f*(L*s+(fg if s==1 else -fg if s==0 else 0))+lado*(larg(s)+fg) for s in S_]+[H+f*(L*s+(fg if s==1 else -fg if s==0 else 0))-lado*(larg(s)+fg) for s in S_[::-1]]
    n=len(e); vs=[v+Vector((0,0,z0)) for v in e]+[v+Vector((0,0,z1)) for v in e]; fs=[tuple(range(n)),tuple(range(n,2*n))]+[(i,(i+1)%n,n+(i+1)%n,n+i) for i in range(n)]
    return chanfro(obj(nome,vs,fs,mat),.003)
par(sola("sola",0,1,.014,.030,"couro2")); par(sola("salto",0,.30,0,.016,"couro2")); par(sola("sola_frente",.46,1,.002,.016,"couro2"))
bt=BVHTree.FromObject(pe,bpy.context.evaluated_depsgraph_get())
# Bico e canela de metal, em ponta.
def assenta(nome,grade,arv_,dire,folga,mat,esp=.006):
    vs=[]
    for lin in grade:
        for o_ in lin:
            h=arv_.ray_cast(o_-dire*.4,dire); vs.append((h[0] if h[0] else o_)-dire*folga)
    n=len(grade[0]); fs=[(i*n+k,i*n+k+1,(i+1)*n+k+1,(i+1)*n+k) for i in range(len(grade)-1) for k in range(n-1)]
    o=obj(nome,vs,fs,mat); mod(o,'SMOOTH',factor=.5,iterations=2); mod(o,'SOLIDIFY',thickness=esp,offset=0); chanfro(o,.002); return o
fr=Vector((-.10,1,0)).normalized(); lx=Vector((1,.10,0)).normalized(); G=[]
for i in range(19):
    t=i/18; z=.150+.235*t; w=.018+.030*suave(0,.35,t)-.040*suave(.72,1,t)+.0; cx=Vector((.158-.008*t+.008,0,z)); G.append([cx+lx*w*(k/4-1) for k in range(9)])
gr=assenta("greva",G,bt,fr,.008,"metal2")
# Biqueira por cima do couro.
A=[]
for s,wm,topo in((.66,.0475,.083),(.70,.0510,.079),(.78,.0490,.071),(.86,.0420,.061),(.95,.0265,.049),(1.0,.012,.038),(1.012,.004,.028)):
    M=Matrix((lado,Vector((0,0,1)),f)).transposed().to_4x4(); M.translation=H+f*L*s+Vector((0,0,.012+topo/2)); A.append(anel(M,wm,topo/2+.001,28,2.7))
par(loft('biqueira',A,'metal2',tampa=True))
for v in gr.data.vertices:
    c=1-min(1,abs((v.co-Vector((.160,0,0))).dot(lx))/.045); v.co.y-=.010*c
    if v.co.z>.47: v.co.y=min(v.co.y,-.045)
par(gr)
M=base(Vector((.160,-.040,.40)),Vector((.1,-1,.1)),(1,.1,0)); 
for z,rx,ry,y,x in((.215,.055,.064,.070,.163),(.130,.047,.060,.071,.166)):
    par(loft("tira_bota",[anel(Matrix.Translation((x,y,z+dz)),rx+e,ry+e,36,2.3) for dz,e in((-.013,-.004),(-.011,.003),(.011,.004),(.013,-.004))],"couro2"))
    M=base(Vector((x+rx+.001,y-.01,z)),Vector((1,-.1,0)),(0,1,0)); par(placa("fivela_bota",[(-.014,-.016),(.014,-.016),(.014,.016),(-.014,.016)],.006,"ouro",M,.002))
bpy.data.objects.remove(bpy.data.objects["esqueleto"]) if False else None
# Do corpo so aparece o pescoco; o resto esta coberto.
pinta(corpo,["pele"])
for v in corpo.data.vertices:
    if v.co.z>1.66: v.co.y=max(v.co.y,-.055); v.co.x*=.8
bm=bmesh.new(); bm.from_mesh(corpo.data); bmesh.ops.delete(bm,geom=[v for v in bm.verts if v.co.z<1.5 or abs(v.co.x)>.12],context='VERTS'); bm.to_mesh(corpo.data); bm.free()
print("PRONTO",len([o for o in sc.objects if o.type=='MESH']),sum(len(o.data.vertices) for o in sc.objects if o.type=='MESH'))
bpy.ops.wm.save_as_mainfile(filepath=P+"pronto.blend")
