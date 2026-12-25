"""Versao do jogo: malha leve, pesos por osso, textura gravada da malha densa. Abre pronto.blend.
uso: blender -b pronto.blend -P leve.py [-- semtextura]      grava ../apostador.glb e as duas texturas; semtextura so refaz a malha"""
import bpy, bmesh, math, os, sys, time, functools
print=functools.partial(print,flush=True)
from mathutils import Vector, Matrix
from mathutils.kdtree import KDTree
P=os.path.dirname(os.path.abspath(__file__))+"/"; sys.path.insert(0,P)
sys.path.append(P+"../oficina"); from tintas import ASP, pintar; import jogo as oficina
SEM="semtextura" in sys.argv; LADO=2048; ESCALA=.93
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
    OSSOS["dedos_"+k]=(W+d*.125+Vector((.006*s,.0,0)),"mao_"+k); OSSOS["pontas_"+k]=(W+d*.180+Vector((.008*s,0,0)),"dedos_"+k); OSSOS["polegar_"+k]=(Vector((.472*s,-.160,1.008)),"mao_"+k)
# Saia do casaco: oito tiras de tres gomos. Capa: tres abas. Dados: uma corrente.
saia=bpy.data.objects["saia"]; TIRAS=[45,90,132,168,192,228,270,315]; NIVEL=[1.165,.93,.70,.47]
ang=lambda c:math.degrees(math.atan2(c.x,-c.y))%360
sv=[v.co.copy() for v in saia.data.vertices]
for i,g in enumerate(TIRAS):
    for n,z in enumerate(NIVEL):
        c=min(sv,key=lambda c:(abs((ang(c)-g+180)%360-180)/40)**2+(abs(c.z-z)/.05)**2); OSSOS[f"saia_{i}_{n}"]=(c,"quadril" if n==0 else f"saia_{i}_{n-1}")
for i,c,p in((0,Vector((0,.19,1.60)),Vector((0,.20,1.42))),(1,Vector((.20,.02,1.64)),Vector((.29,.02,1.52))),(2,Vector((-.20,.02,1.64)),Vector((-.29,.02,1.52)))):
    OSSOS[f"capa_{i}_0"]=(c,"peito"); OSSOS[f"capa_{i}_1"]=(p,f"capa_{i}_0")
OSSOS["dados_0"]=(Vector((-.226,-.076,1.172)),"quadril"); OSSOS["dados_1"]=(Vector((-.25,-.10,1.04)),"dados_0"); OSSOS["dados_2"]=(Vector((-.26,-.105,.95)),"dados_1")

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
def na_saia(c):
    top=suave(1.19,1.10,c.z)
    if top<=0: return {"quadril":1}
    a=ang(c); n=len(TIRAS); i=max((k for k in range(n) if TIRAS[k]<=a),default=-1)
    if i<0: par=[(0,1)]
    elif i==n-1: par=[(n-1,1)]
    elif i==3: par=[(3,1)] if a<180 else [(4,1)]
    else: t=(a-TIRAS[i])/(TIRAS[i+1]-TIRAS[i]); par=[(i,1-t),(i+1,t)]
    f=(NIVEL[0]-c.z)/.235; k=min(2,max(0,int(f))); r=f-k; w={"quadril":1-top}
    for i,x in par:
        x*=top
        if r>.5 and k<2: m=suave(.5,1.5,r); seg=[(k,1-m),(k+1,m)]
        elif r<.5 and k>0: m=suave(-.5,.5,r); seg=[(k-1,1-m),(k,m)]
        else: seg=[(k,1)]
        for q,y in seg: w[f"saia_{i}_{q}"]=w.get(f"saia_{i}_{q}",0)+x*y
    return norma(w)
def na_capa(c):
    w={}
    for k,x in do_corpo(c).items():
        if k.startswith(("braco","ante")): w[k]=w.get(k,0)+x*.45; w["peito"]=w.get("peito",0)+x*.55
        else: k="peito" if k in("cabeca","cintura") else k; w[k]=w.get(k,0)+x
    r=math.hypot(c.x/1.12,(c.y-.015)/.92)
    for i,q in((0,suave(1.60,1.44,c.z)*suave(.02,.10,c.y)*suave(.20,.08,abs(c.x))),(1,suave(.20,.31,c.x)),(2,suave(.20,.31,-c.x))):
        q*=.85
        if q>0: w={k:x*(1-q) for k,x in w.items()}; w[f"capa_{i}_0"]=w.get(f"capa_{i}_0",0)+q
    return norma(w)
def na_mao(c):
    k="e" if c.x>0 else "d"; l="L" if c.x>0 else "R"; W=J("mao."+l); d=(eb["mao."+l].tail_local-W).normalized(); t=(c-W).dot(d)
    if t<.02: a=suave(-.03,.02,t); return norma({"ante_"+k:1-a,"mao_"+k:a})
    if abs(c.x)<.505 and t<.150 and c.y<-.145: q=suave(-.150,-.178,c.y); return norma({"mao_"+k:1-q,"polegar_"+k:q})
    if t<.10: return {"mao_"+k:1}
    a=suave(.100,.140,t); b_=suave(.165,.195,t); return norma({"mao_"+k:1-a,"dedos_"+k:a*(1-b_),"pontas_"+k:a*b_})
def lado(c): return "e" if c.x>0 else "d"
FIXO={"mascara":"cabeca","fio":"cabeca","pino":"cabeca","gola":"peito","broche":"peito","broche2":"peito","cinto":"quadril","cinto2":"quadril","fivela":"quadril","fivela2":"quadril"}
def pesos(n,c,meio):
    if n in FIXO: return {FIXO[n]:1}
    if n=="corpo": t=suave(1.60,1.70,c.z); return norma({"peito":1-t,"cabeca":t})
    if n=="capuz": t=suave(1.60,1.74,c.z); return norma({"peito":1-t,"cabeca":t})
    if n in("estojo","aba_estojo","ouros","carta"): return na_saia(Vector((.232,-.075,1.04)))
    if n=="dado" or n=="pinta": return {"dados_1":1}
    if n=="elo": return {"ante_d":1} if meio.x<-.33 else ({"dados_0":1} if meio.z>1.07 else {"dados_1":1})
    if n=="saia": return na_saia(c)
    if n=="manto": return na_capa(c)
    if n in("luva",): return na_mao(c)
    if n in("placa_mao","pinta_mao"): return {"mao_"+lado(c):1}
    if n in("punho","punho_forro","manopla","tira"): return {"ante_"+lado(c):1}
    if n in("greva","dobra_bota","tira_bota","fivela_bota"): return {"canela_"+lado(c):1}
    if n=="bota": t=suave(.08,.17,c.z); return norma({"pe_"+lado(c):1-t,"canela_"+lado(c):t})
    if n in("biqueira","sola","salto","sola_frente"): return {"pe_"+lado(c):1}
    if n in("botao","lapela"): return do_corpo(meio) if n=="botao" else do_corpo(c)
    if n in("casaco","colete","calca","ponta_colete"):
        w=do_corpo(c); w={("quadril" if n in("casaco","colete") and k.startswith("coxa") else k):x for k,x in w.items()} if c.z>1.0 and n!="calca" else w; return norma(w)
    raise SystemExit("sem dono: "+n)

# ---------- malha leve
ALVO={"mascara":6500,"capuz":3400,"casaco":6400,"saia":7000,"manto":2800,"colete":900,"calca":2200,"corpo":400,"gola":1500,"bota":3400,"luva":5200,"ponta_colete":900,"elo":5200,"lapela":900,"greva":900}
SOLTOS={"pinta":"dado","pinta_mao":"placa_mao"}   # so existem na textura
grupos={}
for o in list(sc.objects):
    if o.type=='MESH': grupos.setdefault(SOLTOS.get(nome(o),nome(o)),[]).append(o)
baixos=[]
for g,os_ in grupos.items():
    novos=[]
    for o in os_:
        if nome(o) in SOLTOS: continue
        c=o.copy(); c.data=o.data.copy(); c["n"]=g; sc.collection.objects.link(c); m0=centro(o)
        o.data.calc_loop_triangles()
        if g in ALVO:
            tot=sum(len(x.data.loop_triangles) or (x.data.calc_loop_triangles() or len(x.data.loop_triangles)) for x in os_ if nome(x)==g)
            ativo(c); m=c.modifiers.new("d",'DECIMATE'); m.ratio=min(1,ALVO[g]/tot); bpy.ops.object.modifier_apply(modifier="d")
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
            for li in p.loop_indices: at.data[li].color=(me,ru,1.0 if n=="aceso" else 0.0,1)
        novos.append(c)
    ativo(*novos)
    if len(novos)>1: bpy.ops.object.join()
    b_=bpy.context.view_layer.objects.active; b_.name="leve_"+g; b_["n"]=g; baixos.append(b_)
    for p in b_.data.polygons: p.use_smooth=True
    # Quina de verdade so onde a peca e dura.
    if g not in("mascara","capuz","casaco","saia","manto","colete","calca","corpo","gola","bota","luva","lapela","ponta_colete","elo"):
        bm=bmesh.new(); bm.from_mesh(b_.data)
        for e in bm.edges: e.smooth=not(len(e.link_faces)==2 and e.calc_face_angle(0)>math.radians(40))
        bm.to_mesh(b_.data); bm.free()
baixos=oficina.enxuga(baixos,31800,fixas=("mascara",))
for b_ in baixos:
    if b_["n"] in("corpo","casaco","colete","calca","luva","saia","manto"):      # pele e pano pesam pela mesma conta, no lugar novo de cada ponto
        b_.vertex_groups.clear()
        for v in b_.data.vertices:
            for k,x in pesos(b_["n"],v.co,v.co).items(): (b_.vertex_groups.get(k) or b_.vertex_groups.new(name=k)).add([v.index],x,'REPLACE')
    oficina.acerta_dados(b_,ASP)
tris=0
for b_ in baixos: b_.data.calc_loop_triangles(); tris+=len(b_.data.loop_triangles)
print("LEVE triangulos",tris,"tempo",round(time.time()-t0))

# ---------- UV unica para o corpo todo; mascara com mais pixels
ativo(*baixos); bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT')
bpy.ops.uv.smart_project(angle_limit=math.radians(76),island_margin=.002,scale_to_bounds=False)
bpy.ops.uv.select_all(action='SELECT'); bpy.ops.uv.average_islands_scale(); bpy.ops.object.mode_set(mode='OBJECT')
for b_ in baixos:
    f={"mascara":2.6,"fio":2,"dado":1.8,"placa_mao":1.5,"luva":1.2,"elo":.5,"corpo":.4,"sola":.4,"salto":.4}.get(b_["n"],1)
    if b_["n"]=="elo":   # todos os elos dividem o mesmo pedacinho de metal
        for l in b_.data.uv_layers.active.data: l.uv=(.5+l.uv.x*.004,.5+l.uv.y*.004)
        continue
    for l in b_.data.uv_layers.active.data: l.uv=l.uv*f
ativo(*[b_ for b_ in baixos if b_['n']!='elo']); bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.select_all(action='SELECT'); bpy.ops.uv.pack_islands(rotate=True,shape_method='CONVEX',margin_method='FRACTION',margin=.0015); bpy.ops.object.mode_set(mode='OBJECT')
us=[l.uv for b_ in baixos if b_['n']!='elo' for l in b_.data.uv_layers.active.data]; print("UV ocupa",round(min(u.x for u in us),2),round(max(u.x for u in us),2),round(max(u.y for u in us),2))
print("UV tempo",round(time.time()-t0))

# ---------- malha do jogo: junta, gira para a frente do jogo, amarra e grava
copias=[]
for b_ in baixos: x=b_.copy(); x.data=b_.data.copy(); sc.collection.objects.link(x); copias.append(x)
ativo(*copias); bpy.ops.object.join(); c=bpy.context.view_layer.objects.active; c.name="corpo"; c.data.materials.clear()
oficina.proporcao.aplica("apostador",OSSOS,c)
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
bpy.ops.export_scene.gltf(filepath=P+"../apostador.glb",export_format='GLB',use_selection=True,export_vertex_color='ACTIVE',export_all_vertex_colors=False,export_animations=False,export_materials='NONE',export_yup=True,export_def_bones=False)
print("PRONTO",round(time.time()-t0))
for o in(c,a): bpy.data.objects.remove(o)
# ---------- textura
img=bpy.data.images.new("apostador_cor",LADO,LADO,alpha=False); nor=bpy.data.images.new("apostador_relevo",LADO,LADO,alpha=False); nor.colorspace_settings.name='Non-Color'; nor.generated_color=(.5,.5,1,1)
mat=bpy.data.materials.new("apostador"); mat.use_nodes=True; N=mat.node_tree.nodes; K=mat.node_tree.links.new
tc=N.new("ShaderNodeTexImage"); tc.image=img; tn=N.new("ShaderNodeTexImage"); tn.image=nor
if not SEM:
    import pincel, tintas; pincel.pintar(tintas.ASP,tintas.VERT,emitir=True)
    sc.render.engine='CYCLES'; pr=bpy.context.preferences.addons['cycles'].preferences; pr.compute_device_type='OPTIX'; pr.get_devices(); [setattr(d,"use",d.type!='CPU') for d in pr.devices]; sc.cycles.device='GPU'
    bk=sc.render.bake; bk.margin=6; bk.use_selected_to_active=True
    # Cada gravacao custa segundos so para montar a cena: pecas que nao se encostam gravam juntas.
    LOTES=[("mascara",),("calca","luva"),("casaco","bota"),("saia","capuz"),("manto","elo","greva"),("colete",),("gola","ponta_colete"),("lapela","corpo")]
    LOTES.append(tuple(g for g in grupos if not any(g in l for l in LOTES))); juntos=[]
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
        if l==('mascara',): bk.cage_extrusion=.022; bk.max_ray_distance=.060
        for tipo,no,am in(('EMIT',tc,24),('NORMAL',tn,4)):
            N.active=no; no.select=True; sc.cycles.samples=am; bpy.ops.object.bake(type=tipo,use_clear=False,margin=6)
        b_.hide_render=True; print('GRAVOU',l,round(time.time()-t0,1))
    baixos=juntos
    for i,n in((img,"apostador_cor"),(nor,"apostador_relevo")): i.filepath_raw=P+"../../../texturas/lutadores/"+n+".png"; i.file_format='PNG'; i.save()
print("TEXTURA tempo",round(time.time()-t0))

