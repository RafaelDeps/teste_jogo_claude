"""Versao do jogo: malha leve, pesos por osso, textura gravada da malha densa. Abre desenho.blend (021), que ja tem o rosto e
as fotos pintadas da pasta desenho/.
uso: blender -b desenho.blend -P leve.py [-- semtextura]      grava ../tinta.glb e as duas texturas; semtextura so refaz a malha"""
import bpy, bmesh, math, os, sys, time, functools
print=functools.partial(print,flush=True)
from mathutils import Vector, Matrix
from mathutils.kdtree import KDTree
P=os.path.dirname(os.path.abspath(__file__))+"/"; sys.path.insert(0,P)
sys.path.append(P+"../oficina"); from tintas import ASP, pintar; import jogo as oficina
SEM="semtextura" in sys.argv; LADO=4096; FINO=2048; ESCALA=.93
sc=bpy.context.scene; t0=time.time()
def suave(a,b,v):
    t=min(1,max(0,(v-a)/(b-a))); return t*t*(3-2*t)
def nome(o):
    import re; return re.sub(r"(\.\d+)?(_R)?(\.\d+)?$","",o.name)
def ativo(*os_):
    bpy.ops.object.select_all(action='DESELECT'); [o.select_set(True) for o in os_]; bpy.context.view_layer.objects.active=os_[-1]
def centro(o): return sum((v.co for v in o.data.vertices),Vector())/len(o.data.vertices)

# ---------- esqueleto do jogo
with bpy.data.libraries.load(P+"heroi.blend") as (a,b): b.objects=["corpo","esqueleto"]
pesado=next(o for o in b.objects if o.type=='MESH'); eb=next(o for o in b.objects if o.type=='ARMATURE').data.bones
J=lambda n:eb[n].head_local.copy()
OSSOS={"quadril":(J("quadril"),None),"cintura":(J("cintura"),"quadril"),"peito":(J("peito"),"cintura"),"cabeca":(J("pescoco"),"peito")}
DE={"quadril":"quadril","cintura":"cintura","peito":"peito","pescoco":"cabeca","cabeca":"cabeca"}
for l,s,k in(("L",1,"e"),("R",-1,"d")):      # girado meia volta, o lado +X do Blender vira a esquerda do jogo
    W=J("mao."+l); d=(eb["mao."+l].tail_local-W).normalized()
    for de,para,pai in(("clavicula","ombro_","peito"),("braco","braco_","ombro_"),("antebraco","ante_","braco_"),("mao","mao_","ante_"),("coxa","coxa_","quadril"),("canela","canela_","coxa_"),("pe","pe_","canela_")):
        OSSOS[para+k]=(J(de+"."+l),pai+k if pai.endswith("_") else pai); DE[de+"."+l]=para+k
    OSSOS["dedos_"+k]=(W+d*.108+Vector((.006*s,.0,0)),"mao_"+k); OSSOS["pontas_"+k]=(W+d*.160+Vector((.008*s,0,0)),"dedos_"+k); OSSOS["polegar_"+k]=(Vector((.403*s,-.108,.925)),"mao_"+k)
# Cauda do fraque: tres tiras de cada lado, com a fenda no meio das costas. Mecha: o cabelo que cai na frente.
cauda=bpy.data.objects["cauda"]; TIRAS=[100,132,160,200,228,260]; TOPO=1.10
ang=lambda c:math.degrees(math.atan2(c.x,-c.y))%360
sv=[v.co.copy() for v in cauda.data.vertices]; NIVEL=[]
for i,g in enumerate(TIRAS):
    fim=min(c.z for c in sv if abs(ang(c)-g)<8)+.015; NIVEL.append([TOPO+(fim-TOPO)*n/3 for n in range(4)])
    for n,z in enumerate(NIVEL[i]):
        c=min(sv,key=lambda c:((ang(c)-g)/40)**2+((c.z-z)/.05)**2); OSSOS[f"cauda_{i}_{n}"]=(c,"quadril" if n==0 else f"cauda_{i}_{n-1}")
MECHA=[Vector((-.130,-.090,1.720)),Vector((-.175,-.095,1.630)),Vector((-.165,-.070,1.545))]
for n,c in enumerate(MECHA): OSSOS[f"mecha_{n}"]=(c,"cabeca" if n==0 else f"mecha_{n-1}")

# ---------- pesos
corpoP=[v.co.copy() for v in pesado.data.vertices]; kd=KDTree(len(corpoP)); [kd.insert(c,i) for i,c in enumerate(corpoP)]; kd.balance()
gn={g.index:DE[g.name] for g in pesado.vertex_groups}
PV=[]
for v in pesado.data.vertices:
    w={}
    for g in v.groups: w[gn[g.group]]=w.get(gn[g.group],0)+g.weight
    PV.append(w)
def norma(w,n=4):
    w=sorted(w.items(),key=lambda x:-x[1])[:n]; t=sum(x for _,x in w) or 1; return {k:x/t for k,x in w if x/t>.004}
def do_corpo(c):
    w={}
    for _,i,d in kd.find_n(c,10):
        q=1/(d+.004)**2
        for k,x in PV[i].items(): w[k]=w.get(k,0)+x*q
    return norma(w)
def sem_coxa(w,q=1):   # o que esta preso na cintura nao segue a coxa
    r={}
    for k,x in w.items():
        if k.startswith("coxa"): r["quadril"]=r.get("quadril",0)+x*q; x*=1-q
        r[k]=r.get(k,0)+x
    return norma(r)
def em_gomos(base,topo,tiras,q):   # q: quanto ja e pano; tiras: (nome, parte, altura em gomos, ultimo gomo)
    w={k:x*(1-q) for k,x in base.items()}
    for nome_,x,f,ult in tiras:
        x*=q; k=min(ult,max(0,int(f))); r=f-k
        if r>.5 and k<ult: m=suave(.5,1.5,r); seg=[(k,1-m),(k+1,m)]
        elif r<.5 and k>0: m=suave(-.5,.5,r); seg=[(k-1,1-m),(k,m)]
        else: seg=[(k,1)]
        for g,y in seg: w[f"{nome_}{g}"]=w.get(f"{nome_}{g}",0)+x*y
    return norma(w)
def na_cauda(c):
    q=suave(1.13,1.04,c.z); a=ang(c); n=len(TIRAS); i=max((k for k in range(n) if TIRAS[k]<=a),default=-1)
    if i<0: par=[(0,1)]
    elif i==n-1: par=[(n-1,1)]
    elif i==2: par=[(2,1)] if a<180 else [(3,1)]
    else: t=(a-TIRAS[i])/(TIRAS[i+1]-TIRAS[i]); par=[(i,1-t),(i+1,t)]
    return em_gomos(sem_coxa(do_corpo(Vector((c.x,c.y,max(c.z,1.08))))),TOPO,[(f"cauda_{i}_",x,max(0,(TOPO-c.z)/(NIVEL[i][0]-NIVEL[i][1])),2) for i,x in par],q)
def no_cabelo(c):
    q=.9*suave(1.74,1.62,c.z)*suave(-.07,-.13,c.x)
    if q<=0: return {"cabeca":1}
    f=(MECHA[0].z-c.z)/.0875; return em_gomos({"cabeca":1},0,[("mecha_",1,max(0,f),1)],q)
def na_mao(c):
    k="e" if c.x>0 else "d"; l="L" if c.x>0 else "R"; W=J("mao."+l); d=(eb["mao."+l].tail_local-W).normalized(); t=(c-W).dot(d)
    if t<-.03: return do_corpo(c)
    if t<.02: a=suave(-.03,.02,t); return norma({"ante_"+k:1-a,"mao_"+k:a})
    if abs(c.x)<.434 and t<.130 and c.y<-.106: q=suave(-.106,-.130,c.y); return norma({"mao_"+k:1-q,"polegar_"+k:q})
    if t<.095: return {"mao_"+k:1}
    a=suave(.095,.122,t); b_=suave(.148,.172,t); return norma({"mao_"+k:1-a,"dedos_"+k:a*(1-b_),"pontas_"+k:a*b_})
def lado(c): return "e" if c.x>0 else "d"
def na_cava(c,w):
    # Em volta da cava, pele e pano acompanham o ombro pela mesma conta: um nao atravessa o outro com o braco no alto.
    q=.85*suave(.31,.22,abs(c.x)+.4*(1.443-c.z)); r={}
    for k,x in w.items():
        if k.startswith("braco"): r["ombro_"+k[-1]]=r.get("ombro_"+k[-1],0)+x*q; x*=1-q
        r[k]=r.get(k,0)+x
    return norma(r)
def na_bota(c): t=suave(.08,.17,c.z); return norma({"pe_"+lado(c):1-t,"canela_"+lado(c):t})
FIXO={"olho":"cabeca","brinco":"cabeca","argola":"cabeca","gola":"peito","cinto":"quadril","cos":"quadril","fivela":"quadril","pino_cinto":"quadril","passador":"quadril"}
def pesos(n,c,meio):
    if n in FIXO: return {FIXO[n]:1}
    if n in("corpo","tinta","faixa"): return na_mao(c) if abs(c.x)>.33 and c.z<1.05 else na_cava(c,do_corpo(c))
    if n=="cabelo": return no_cabelo(c)
    if n=="cauda": return na_cauda(c)
    if n=="calca": return sem_coxa(do_corpo(c),suave(.93,1.03,c.z))
    if n in("fraque","regata","lapela","fiapo"): return na_cava(c,sem_coxa(do_corpo(c)))
    if n=="botao": return sem_coxa(do_corpo(meio))
    if n in("bota","lingua"): return na_bota(c)
    if n in("cadarco","ilhos"): return na_bota(meio if n=="ilhos" else c)
    if n=="gola_bota": return {"canela_"+lado(c):1}
    if n in("biqueira","vira","salto","sola_frente"): return {"pe_"+lado(c):1}
    raise SystemExit("sem dono: "+n)

# ---------- malha leve
# Fio solto na axila: com o braco no alto ele estica do pano ate o braco.
for o in list(sc.objects):
    if o.type=='MESH' and nome(o)=="fiapo" and centro(o).z<J("braco.L").z-.07: bpy.data.objects.remove(o); print("LEVE fio da axila fora")
ALVO={"cabelo":10000,"corpo":13000,"tinta":4200,"calca":6000,"bota":4600,"fraque":4600,"cauda":4200,"regata":900,"lapela":1300,"gola":1100,"faixa":1800,"cadarco":2000,"ilhos":1700,"olho":900,"brinco":700,"salto":350,"sola_frente":400,"lingua":300,"biqueira":300,"gola_bota":400,"vira":400}
NO_ROSTO=8000   # triangulos do corpo reservados para a cabeca
SOLTOS={"brilho":"olho"}   # so existem na textura; os rabiscos vao para o pano mais perto
def dono(o):
    n=nome(o)
    if n!="risco": return SOLTOS.get(n,n)
    m=centro(o); return min(("fraque","cauda","calca","regata","lapela"),key=lambda h:PERTO[h].find(m)[2])
PERTO={}
for h in("fraque","cauda","calca","regata","lapela"):
    cs=[v.co for o in sc.objects if o.type=='MESH' and nome(o)==h for v in o.data.vertices]; PERTO[h]=KDTree(len(cs)); [PERTO[h].insert(c,i) for i,c in enumerate(cs)]; PERTO[h].balance()
SO_COR=("brilho","risco")
grupos={}
for o in list(sc.objects):
    if o.type=='MESH': grupos.setdefault(dono(o),[]).append(o)
def enxuga_corpo(c):
    # Pele escondida pela tinta ou pela roupa sai: as camadas brigariam uma com a outra.
    tv=[v.co for v in bpy.data.objects["tinta"].data.vertices]; kt=KDTree(len(tv)); [kt.insert(x,i) for i,x in enumerate(tv)]; kt.balance()
    bm=bmesh.new(); bm.from_mesh(c.data); fora={v for v in bm.verts if v.co.x<-.12 and kt.find(v.co)[2]<.010}
    for h,longe in(("fraque",.03),("regata",.012)):
        for v in bm.verts:
            if abs(v.co.x)<.19 and v.co.z<1.50:
                p,_,d=PERTO[h].find(v.co)
                if d<longe and (p-v.co).dot(v.normal)>.3*d: fora.add(v)
    for _ in range(3): fora={v for v in fora if all(e.other_vert(v) in fora for e in v.link_edges)}
    bmesh.ops.delete(bm,geom=list(fora),context='VERTS'); bm.to_mesh(c.data); bm.free(); print("PELE coberta",len(fora))
    for cabeca,alvo in((True,NO_ROSTO),(False,ALVO["corpo"]-NO_ROSTO)):
        c.data.calc_loop_triangles(); tot=sum(1 for x in c.data.loop_triangles if (x.center.z>1.50)==cabeca)
        for p in c.data.polygons: p.select=(p.center.z>1.50)==cabeca
        for e in c.data.edges: e.select=False
        for v in c.data.vertices: v.select=False
        for p in c.data.polygons:
            if p.select:
                for i in p.vertices: c.data.vertices[i].select=True
        bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_mode(type='VERT'); bpy.ops.mesh.decimate(ratio=min(1,alvo/tot)); bpy.ops.object.mode_set(mode='OBJECT')
        c.data.calc_loop_triangles(); print("CORPO",cabeca,tot,sum(1 for x in c.data.loop_triangles if (x.center.z>1.50)==cabeca))
    # Triangulo fino como fiapo vira risco preto no contorno do rosto.
    bm=bmesh.new(); bm.from_mesh(c.data); n=len(bm.faces); bmesh.ops.dissolve_degenerate(bm,dist=.0009,edges=bm.edges); bmesh.ops.triangulate(bm,faces=bm.faces); bm.to_mesh(c.data); bm.free(); print("CORPO fiapos",n-len(c.data.polygons))
baixos=[]
for g,os_ in grupos.items():
    novos=[]
    for o in os_:
        if nome(o) in SO_COR: continue
        c=o.copy(); c.data=o.data.copy(); c["n"]=g; sc.collection.objects.link(c); m0=centro(o)
        o.data.calc_loop_triangles()
        if g in ALVO:
            tot=sum(len(x.data.loop_triangles) or (x.data.calc_loop_triangles() or len(x.data.loop_triangles)) for x in os_ if nome(x)==g)
            ativo(c)
            if g=="corpo": enxuga_corpo(c)
            else: m=c.modifiers.new("d",'DECIMATE'); m.ratio=min(1,ALVO[g]/tot); bpy.ops.object.modifier_apply(modifier="d")
        # Peca recortada do manequim traz os pesos dele: comeca do zero.
        c.vertex_groups.clear(); bm=bmesh.new(); bm.from_mesh(c.data)
        while bm.verts.layers.deform: bm.verts.layers.deform.remove(bm.verts.layers.deform[0])
        bm.to_mesh(c.data); bm.free()
        for v in c.data.vertices:
            for k,x in pesos(g,v.co,m0).items(): (c.vertex_groups.get(k) or c.vertex_groups.new(name=k)).add([v.index],x,'REPLACE')
        while c.data.color_attributes: c.data.color_attributes.remove(c.data.color_attributes[0])
        while c.data.uv_layers: c.data.uv_layers.remove(c.data.uv_layers[0])
        at=c.data.color_attributes.new("Dados",'BYTE_COLOR','CORNER')
        for p in c.data.polygons:
            n=c.data.materials[p.material_index].name if c.data.materials else "couro"; ru,me,_=ASP[n]
            for li in p.loop_indices: at.data[li].color=(me,ru,1.0 if n=="aceso" else 0.0,0.0 if n in("pele","olho") else 1.0)
        novos.append(c)
    ativo(*novos)
    if len(novos)>1: bpy.ops.object.join()
    b_=bpy.context.view_layer.objects.active; b_.name="leve_"+g; b_["n"]=g; baixos.append(b_)
    for p in b_.data.polygons: p.use_smooth=True
    # Quina de verdade so onde a peca e dura.
    if g in("cinto","cos","fivela","pino_cinto","passador","botao","salto","sola_frente","vira"):
        bm=bmesh.new(); bm.from_mesh(b_.data)
        for e in bm.edges: e.smooth=not(len(e.link_faces)==2 and e.calc_face_angle(0)>math.radians(40))
        bm.to_mesh(b_.data); bm.free()
baixos=oficina.enxuga(baixos,31800,lambda c:c.z>1.53 and abs(c.x)<.13)
def macio(g,c):
    """Media dos pesos em volta do ponto: na cava, com poucos pontos, a conta crua muda demais de um para o outro e a pele fura o pano."""
    q=.032*suave(1.10,1.20,c.z)*suave(.33,.27,abs(c.x)); r={}
    if q<.001: return pesos(g,c,c)
    # A beirada do pano debaixo do braco pesa como a pele logo ao lado, que e quem ela encosta.
    if g in("fraque","fiapo"): c=c+Vector((math.copysign(.005,c.x)*suave(.155,.18,abs(c.x))*suave(1.42,1.36,c.z),0,0))
    for d in [Vector()]+[Vector(e)*q for e in((1,0,0),(-1,0,0),(0,1,0),(0,-1,0),(0,0,1),(0,0,-1))]:
        for k,x in pesos(g,c+d,c).items(): r[k]=r.get(k,0)+x
    return norma(r)
for b_ in baixos:
    if b_["n"] in("corpo","fraque","fiapo","regata","lapela","calca"):      # pele e pano pesam pela mesma conta, no lugar novo de cada ponto
        b_.vertex_groups.clear()
        for v in b_.data.vertices:
            for k,x in macio(b_["n"],v.co).items(): (b_.vertex_groups.get(k) or b_.vertex_groups.new(name=k)).add([v.index],x,'REPLACE')
    oficina.acerta_dados(b_,ASP,("pele","olho"))
tris=0
for b_ in baixos: b_.data.calc_loop_triangles(); tris+=len(b_.data.loop_triangles)
print("LEVE por peca",{b_["n"]:len(b_.data.loop_triangles) for b_ in baixos}); print("LEVE triangulos",tris,"tempo",round(time.time()-t0))

# ---------- UV unica para o corpo todo; mascara com mais pixels
ativo(*baixos); bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT')
bpy.ops.uv.smart_project(angle_limit=math.radians(76),island_margin=.002,scale_to_bounds=False)
bpy.ops.uv.select_all(action='SELECT'); bpy.ops.uv.average_islands_scale(); bpy.ops.object.mode_set(mode='OBJECT')
def ilhas_do_rosto(me):
    # O rosto recebe mais pixels que o resto da pele, ilha por ilha.
    uv=me.uv_layers.active.data; pai=list(range(len(me.polygons)))
    def raiz(i):
        while pai[i]!=i: pai[i]=pai[pai[i]]; i=pai[i]
        return i
    visto={}
    for p in me.polygons:
        for li in p.loop_indices:
            k=(me.loops[li].vertex_index,round(uv[li].uv.x,5),round(uv[li].uv.y,5)); q=visto.setdefault(k,p.index); pai[raiz(p.index)]=raiz(q)
    meio={}
    for p in me.polygons: a=meio.setdefault(raiz(p.index),[0,0,0]); a[0]+=p.center.z*p.area; a[1]+=p.area; a[2]+=p.center.y*p.area
    for p in me.polygons:
        z,a,y=meio[raiz(p.index)]; f=(2.7 if y/a<.02 else 1.6) if z/a>1.56 else 1.1
        for li in p.loop_indices: uv[li].uv=uv[li].uv*f
for b_ in baixos:
    if b_["n"]=="corpo": ilhas_do_rosto(b_.data); continue
    f={"olho":2.4,"brinco":1.3,"sola_frente":.4,"salto":.4,"ilhos":.6,"cadarco":.8,"cabelo":1.15}.get(b_["n"],1)
    for l in b_.data.uv_layers.active.data: l.uv=l.uv*f
ativo(*[b_ for b_ in baixos]); bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.select_all(action='SELECT'); bpy.ops.uv.pack_islands(rotate=True,shape_method='CONVEX',margin_method='FRACTION',margin=.002); bpy.ops.object.mode_set(mode='OBJECT')
us=[l.uv for b_ in baixos for l in b_.data.uv_layers.active.data]; print("UV ocupa",round(min(u.x for u in us),2),round(max(u.x for u in us),2),round(max(u.y for u in us),2))
print("UV tempo",round(time.time()-t0))

# ---------- malha do jogo: junta, gira para a frente do jogo, amarra e grava
copias=[]
for b_ in baixos: x=b_.copy(); x.data=b_.data.copy(); sc.collection.objects.link(x); copias.append(x)
ativo(*copias); bpy.ops.object.join(); c=bpy.context.view_layer.objects.active; c.name="corpo"; c.data.materials.clear()
oficina.proporcao.aplica("tinta",OSSOS,c)
G=Matrix.Scale(ESCALA,4)@Matrix.Rotation(math.pi,4,'Z'); c.data.transform(G)
arm=bpy.data.armatures.new("esqueleto"); a=bpy.data.objects.new("esqueleto",arm); sc.collection.objects.link(a); ativo(a); bpy.ops.object.mode_set(mode='EDIT')
for n,(p,_) in OSSOS.items(): e=arm.edit_bones.new(n); e.head=G@p; e.tail=e.head+Vector((0,0,.05))
# Ossos longos apontam para a junta seguinte: assim podem esticar sem entortar.
for k in "ed":
    for n,m in(("braco_","ante_"),("ante_","mao_"),("coxa_","canela_"),("canela_","pe_")): arm.edit_bones[n+k].tail=G@OSSOS[m+k][0]
for n,(_,pai) in OSSOS.items():
    if pai: arm.edit_bones[n].parent=arm.edit_bones[pai]
bpy.ops.object.mode_set(mode='OBJECT'); c.parent=a; m=c.modifiers.new("a",'ARMATURE'); m.object=a
sem=sum(1 for v in c.data.vertices if not v.groups); print("LEVE sem peso",sem,"vertices",len(c.data.vertices),"ossos",len(OSSOS),"materiais",len(c.data.materials),"cores",[x.name for x in c.data.color_attributes])
c.data.color_attributes.active_color=c.data.color_attributes["Dados"]
ativo(c,a)
bpy.ops.export_scene.gltf(filepath=P+"../tinta.glb",export_format='GLB',use_selection=True,export_vertex_color='ACTIVE',export_all_vertex_colors=False,export_animations=False,export_materials='NONE',export_yup=True,export_def_bones=False)
print("PRONTO",round(time.time()-t0))
for o in(c,a): bpy.data.objects.remove(o)
# ---------- textura
img=bpy.data.images.new("tinta_cor",LADO,LADO,alpha=False); nor=bpy.data.images.new("tinta_relevo",FINO,FINO,alpha=False); nor.colorspace_settings.name='Non-Color'; nor.generated_color=(.5,.5,1,1)
mat=bpy.data.materials.new("tinta_jogo"); mat.use_nodes=True; N=mat.node_tree.nodes; K=mat.node_tree.links.new
tc=N.new("ShaderNodeTexImage"); tc.image=img; tn=N.new("ShaderNodeTexImage"); tn.image=nor
if not SEM:
    import pinta_foto; pintar(emitir=True); pinta_foto.aplica(P+"desenho")
    sc.render.engine='CYCLES'; pr=bpy.context.preferences.addons['cycles'].preferences; pr.compute_device_type='OPTIX'; pr.get_devices(); [setattr(d,"use",d.type!='CPU') for d in pr.devices]; sc.cycles.device='GPU'
    bk=sc.render.bake; bk.margin=8; bk.use_selected_to_active=True
    # Cada gravacao custa segundos so para montar a cena: pecas que nao se encostam gravam juntas.
    LOTES=[("cabelo","calca"),("tinta",),("fraque","bota"),("cauda","cadarco"),("regata","faixa","gola_bota"),("lapela","lingua"),("gola","ilhos","salto"),("olho",),("corpo",)]
    LOTES.insert(0,tuple(g for g in grupos if not any(g in l for l in LOTES))); juntos=[]
    for b_ in baixos: b_.data.materials.clear(); b_.data.materials.append(mat)
    por={b_["n"]:b_ for b_ in baixos}
    for l in LOTES:
        q=[por[g] for g in l]; ativo(*q)
        if len(q)>1: bpy.ops.object.join()
        x=bpy.context.view_layer.objects.active; x.hide_render=True; juntos.append(x)
    densos=[]
    for l in LOTES:
        q=[o for g in l for o in grupos[g]]; ativo(*q)
        if len(q)>1: bpy.ops.object.join()
        densos.append(bpy.context.view_layer.objects.active)
    for l,b_,alto in zip(LOTES,juntos,densos):
        b_.hide_render=False; ativo(alto,b_)
        dens=l[0] in ALVO; bk.cage_extrusion=.010 if dens else .003; bk.max_ray_distance=.030 if dens else .010
        if l[0] in("corpo","olho"): bk.cage_extrusion=.006; bk.max_ray_distance=.016
        for tipo,no,am in(('EMIT',tc,24),('NORMAL',tn,4)):
            N.active=no; no.select=True; sc.cycles.samples=am; bpy.ops.object.bake(type=tipo,use_clear=False,margin=8)
        b_.hide_render=True; print('GRAVOU',l,round(time.time()-t0,1))
    baixos=juntos
    for i,n in((img,"tinta_cor"),(nor,"tinta_relevo")): i.filepath_raw=P+"../../../texturas/lutadores/"+n+".png"; i.file_format='PNG'; i.save()
print("TEXTURA tempo",round(time.time()-t0))

