"""Versao do jogo de um lutador: malha leve, pesos por osso e texturas gravadas da malha densa. Usado pelo leve.py de cada pasta,
que roda em cima do pronto.blend e diz: grupos de pecas, tamanho de cada um, pesos e ossos extras."""
import bpy, bmesh, math, os, re, sys, time, functools
print=functools.partial(print,flush=True)
from mathutils import Vector, Matrix
from mathutils.kdtree import KDTree
import proporcao
LADO=2048; ESCALA=.93; t0=time.time(); sc=bpy.context.scene
SEM="semtextura" in sys.argv
def tempo(q,*a): print(q,*a,"| tempo",round(time.time()-t0))
def suave(a,b,v):
    t=min(1,max(0,(v-a)/(b-a))); return t*t*(3-2*t)
def nome(o): return re.sub(r"(\.\d+)?(_R)?(\.\d+)?$","",o.name)
def ativo(*os_):
    bpy.ops.object.select_all(action='DESELECT'); [o.select_set(True) for o in os_]; bpy.context.view_layer.objects.active=os_[-1]
def junta(*os_):
    ativo(*os_)
    if len(os_)>1: bpy.ops.object.join()
    return bpy.context.view_layer.objects.active
def centro(o): return sum((v.co for v in o.data.vertices),Vector())/len(o.data.vertices)
from mathutils.bvhtree import BVHTree
def arvore_de(*grupos):
    cs=[v.co for g in grupos for o in g for v in o.data.vertices]; k=KDTree(len(cs)); [k.insert(c,i) for i,c in enumerate(cs)]; k.balance(); return k
def lado(c): return "e" if c.x>0 else "d"      # girado meia volta, o lado +X do Blender vira a esquerda do jogo
def angulo(c): return math.degrees(math.atan2(c.x,-c.y))%360
def norma(w,n=4):
    w=sorted(w.items(),key=lambda x:-x[1])[:n]; t=sum(x for _,x in w) or 1; return {k:x/t for k,x in w if x/t>.004}

class Corpo:
    """Esqueleto do jogo, com os pesos do manequim esculpido."""
    def __init__(s,pasta):
        with bpy.data.libraries.load(pasta+"heroi.blend") as (a,b): b.objects=["corpo","esqueleto"]
        m=next(o for o in b.objects if o.type=='MESH'); s.eb=next(o for o in b.objects if o.type=='ARMATURE').data.bones; J=s.J
        s.ossos={"quadril":(J("quadril"),None),"cintura":(J("cintura"),"quadril"),"peito":(J("peito"),"cintura"),"cabeca":(J("pescoco"),"peito")}
        de={"quadril":"quadril","cintura":"cintura","peito":"peito","pescoco":"cabeca","cabeca":"cabeca"}; s.mao={}
        for l,sx,k in(("L",1,"e"),("R",-1,"d")):
            for a,para,pai in(("clavicula","ombro_","peito"),("braco","braco_","ombro_"),("antebraco","ante_","braco_"),("mao","mao_","ante_"),("coxa","coxa_","quadril"),("canela","canela_","coxa_"),("pe","pe_","canela_")):
                s.ossos[para+k]=(J(a+"."+l),pai+k if pai.endswith("_") else pai); de[a+"."+l]=para+k
            W=J("mao."+l); v=s.eb["mao."+l].tail_local-W; q=v.length/.128; d=v.normalized(); s.mao[k]=(W,d,q,sx)      # .128: mao do manequim em que os dedos foram medidos
            s.ossos["dedos_"+k]=(W+d*.108*q+Vector((.006*sx,0,0)),"mao_"+k); s.ossos["pontas_"+k]=(W+d*.160*q+Vector((.008*sx,0,0)),"dedos_"+k); s.ossos["polegar_"+k]=(W+Vector((0,-.052,-.038))*q,"mao_"+k)
        cs=[v.co.copy() for v in m.data.vertices]; s.kd=KDTree(len(cs)); [s.kd.insert(c,i) for i,c in enumerate(cs)]; s.kd.balance()
        gn={g.index:de.get(g.name) for g in m.vertex_groups}; s.pv=[]
        for v in m.data.vertices:
            w={}
            for g in v.groups:
                if gn[g.group]: w[gn[g.group]]=w.get(gn[g.group],0)+g.weight
            s.pv.append(w)
    def J(s,n): return s.eb[n].head_local.copy()
    def fila(s,comeco,pai,pontos):
        """Osso atras de osso: barba, tira de pano, mecha."""
        for i,p in enumerate(pontos): s.ossos[comeco+str(i)]=(Vector(p),pai if i==0 else comeco+str(i-1))
    def perto(s,c):
        w={}
        for _,i,d in s.kd.find_n(c,10):
            q=1/(d+.004)**2
            for k,x in s.pv[i].items(): w[k]=w.get(k,0)+x*q
        return norma(w)
    def na_mao(s,c):
        k=lado(c); W,d,q,sx=s.mao[k]; r=c-W; t=r.dot(d)/q
        if t<-.03: return s.perto(c)
        if t<.02: a=suave(-.03,.02,t); return norma({"ante_"+k:1-a,"mao_"+k:a})
        if r.x*sx<.031*q and t<.135 and r.y<-.050*q: a=suave(-.050,-.074,r.y/q); return norma({"mao_"+k:1-a,"polegar_"+k:a})
        if t<.095: return {"mao_"+k:1}
        a=suave(.095,.122,t); b=suave(.148,.172,t); return norma({"mao_"+k:1-a,"dedos_"+k:a*(1-b),"pontas_"+k:a*b})
    def na_cava(s,c,w):
        """Em volta da cava, pele e pano acompanham o ombro pela mesma conta: um nao atravessa o outro com o braco no alto."""
        o=s.ossos["braco_e"][0]; q=.85*suave(o.x+.115,o.x+.025,abs(c.x)+.4*(o.z-c.z)); r={}
        for k,x in w.items():
            if k.startswith("braco"): r["ombro_"+k[-1]]=r.get("ombro_"+k[-1],0)+x*q; x*=1-q
            r[k]=r.get(k,0)+x
        return norma(r)
def na_manga(corpo,c,w):
    """Ombro coberto por manga curta: pele e pano giram pela mesma conta, lisa, ao longo do braco."""
    k=lado(c); O=corpo.ossos["braco_"+k][0]; e=(corpo.ossos["ante_"+k][0]-O).normalized(); r=c-O; t=r.dot(e); p=r-e*t; dentro=-p.x*(1 if k=="e" else -1)
    # O corte entre tronco e braco e quase em pe: do alto do ombro ate a axila.
    a=max(suave(abs(O.x)-.063,abs(O.x)+.080,abs(c.x))*suave(O.z-.16,O.z-.10,c.z),suave(.06,.15,t)*(1-suave(.074,.092,dentro))); solto={}
    for q,x in w.items(): q="ombro_"+k if q.startswith(("braco","ante")) else q; solto[q]=solto.get(q,0)+x*(1-a)
    m=suave(.16,.22,t)*suave(.98,1,a); solto["braco_"+k]=a; return norma({q:solto.get(q,0)*(1-m)+w.get(q,0)*m for q in set(solto)|set(w)})
def sem_coxa(w,q=1):
    """O que esta preso na cintura nao segue a coxa."""
    r={}
    for k,x in w.items():
        if k.startswith("coxa"): r["quadril"]=r.get("quadril",0)+x*q; x*=1-q
        r[k]=r.get(k,0)+x
    return norma(r) or {"quadril":1}
def sem_braco(w):
    """O braco parado passa perto da cintura, mas nada dali anda com ele."""
    return norma({k:x for k,x in w.items() if k in("quadril","cintura","peito") or k.startswith(("coxa","canela","pe_"))}) or {"quadril":1}
def em_gomos(base,tiras,q):
    """q: quanto ja e solto; tiras: (comeco do nome, parte, altura em gomos, ultimo gomo)."""
    w={k:x*(1-q) for k,x in base.items()}
    for n,x,f,ult in tiras:
        x*=q; k=min(ult,max(0,int(f))); r=f-k
        if r>.5 and k<ult: m=suave(.5,1.5,r); seg=[(k,1-m),(k+1,m)]
        elif r<.5 and k>0: m=suave(-.5,.5,r); seg=[(k-1,1-m),(k,m)]
        else: seg=[(k,1)]
        for g,y in seg: w[f"{n}{g}"]=w.get(f"{n}{g}",0)+x*y
    return norma(w)
def na_fila(c,pts,ult=None):
    """Altura do ponto na fila de ossos, em gomos."""
    m=(9,0)
    for i,(a,b) in enumerate(zip(pts,pts[1:])):
        e=b-a; t=(c-a).dot(e)/e.length_squared; u=max(0,min(1,t)); d=(c-(a+e*u)).length
        if d<m[0]-1e-6: m=(d,i+(max(0,t) if i==len(pts)-2 else u))
    return m[1]
class Saia:
    """Pano em volta do quadril: tiras em angulos, cada uma com quatro ossos ate a barra."""
    def __init__(s,corpo,os_,angs,topo,aberta=False,comeco="saia_"):
        s.a=angs; s.topo=topo; s.n=comeco; s.aberta=aberta; sv=[v.co.copy() for o in os_ for v in o.data.vertices]; s.niv=[]
        dif=lambda c,g:(angulo(c)-g+180)%360-180
        for i,g in enumerate(angs):
            fim=min(c.z for c in sv if abs(dif(c,g))<8)+.012; h=max(.026,(topo-fim)/3); s.niv.append(h); P=[]      # barra curta: os ultimos ossos sobram para baixo dela
            for k in range(4): z=topo-h*k; c=min(sv,key=lambda c:(dif(c,g)/40)**2+((c.z-z)/.05)**2); P.append(Vector((c.x,c.y,z)))
            corpo.fila(f"{comeco}{i}_","quadril",P)
        print("SAIA gomos",[round(h,3) for h in s.niv])
    def par(s,c):
        a=angulo(c); n=len(s.a); A=[g%360 for g in s.a]; o=sorted(range(n),key=lambda i:A[i])
        j=max((k for k in range(n) if A[o[k]]<=a),default=-1); i=o[j]; k=o[(j+1)%n]; vao=(A[k]-A[i])%360; t=((a-A[i])%360)/vao
        if s.aberta and {i,k}=={0,n-1}: return [(i if t<.5 else k,1)]
        return [(i,1-t),(k,t)]
    def pesos(s,c,base,ini=.0,fim=.05): return em_gomos(base,[(f"{s.n}{i}_",x,max(0,(s.topo-c.z)/s.niv[i]),2) for i,x in s.par(c)],suave(s.topo+ini,s.topo-fim,c.z))

def decima(c,ratio):
    m=c.modifiers.new("d",'DECIMATE'); m.ratio=min(1,ratio); ativo(c); bpy.ops.object.modifier_apply(modifier="d")
def tris(o): o.data.calc_loop_triangles(); return len(o.data.loop_triangles)
def limpa_fiapo(o,dist=.0009):
    """Triangulo fino como fiapo vira risco preto no contorno."""
    bm=bmesh.new(); bm.from_mesh(o.data); bmesh.ops.dissolve_degenerate(bm,dist=dist,edges=bm.edges); bmesh.ops.triangulate(bm,faces=bm.faces); bm.to_mesh(o.data); bm.free(); o.data.validate(clean_customdata=False)      # face repetida faz o glb sair sem a cor de vertice
def pele_leve(c,partes,cobertas,margem=4):
    """partes: (teste do centro da face, triangulos); cobertas: (arvore, distancia, teste do ponto) - pele escondida pela roupa sai."""
    bm=bmesh.new(); bm.from_mesh(c.data); fora=set()
    for kd,longe,vale in cobertas:
        for v in bm.verts:
            if vale(v.co):
                p,_,d=kd.find(v.co)
                if d<longe and (p-v.co).dot(v.normal)>.3*d: fora.add(v)
    for _ in range(margem): fora={v for v in fora if all(e.other_vert(v) in fora for e in v.link_edges)}
    bmesh.ops.delete(bm,geom=list(fora),context='VERTS'); bm.to_mesh(c.data); bm.free(); print("PELE coberta",len(fora))
    for vale,alvo in partes:
        tot=0; c.data.calc_loop_triangles(); tot=sum(1 for x in c.data.loop_triangles if vale(x.center))
        for v in c.data.vertices: v.select=False
        for e in c.data.edges: e.select=False
        for p in c.data.polygons:
            p.select=vale(p.center)
            if p.select:
                for i in p.vertices: c.data.vertices[i].select=True
        ativo(c); bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_mode(type='VERT'); bpy.ops.mesh.decimate(ratio=min(1,alvo/max(1,tot))); bpy.ops.object.mode_set(mode='OBJECT')
    limpa_fiapo(c)

def troca_malha(b,vs,fs,vira=True):
    """Poe no grupo leve uma malha ja feita leve, com o material e as camadas que o resto do caminho espera."""
    me=bpy.data.meshes.new("leve"); me.from_pydata([tuple(v) for v in vs],[],fs); bm=bmesh.new(); bm.from_mesh(me); vira and bmesh.ops.recalc_face_normals(bm,faces=bm.faces); bmesh.ops.triangulate(bm,faces=bm.faces); bm.to_mesh(me); bm.free()
    for m in b.data.materials: me.materials.append(m)
    for a in b.data.color_attributes: me.color_attributes.new(a.name,a.data_type,a.domain)
    b.data=me; print("LEVE PRONTA",b.name,len(me.polygons))
def tapa_furo(o,vale):
    """Fecha buraco antigo da pele que a roupa parada escondia e o braco no alto mostra. A cor vem da beira."""
    me=o.data; bm=bmesh.new(); bm.from_mesh(me); es=[e for e in bm.edges if len(e.link_faces)==1 and all(vale(v.co) for v in e.verts)]; canto=[(d,l) for d in("float_color","color") for l in(getattr(bm.loops.layers,d).values(),) if l]
    cor={(d,l.name,v):f[l].copy() for d,ls in canto for l in ls for e in es for v in e.verts for f in v.link_loops[:1]}
    novas=bmesh.ops.triangulate(bm,faces=bmesh.ops.holes_fill(bm,edges=es,sides=0)["faces"])["faces"]
    for d,ls in canto:
        for l in ls:
            for f in novas:
                for lo in f.loops:
                    if (d,l.name,lo.vert) in cor: lo[l]=cor[(d,l.name,lo.vert)]
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    for f in novas: f.smooth=True
    sobra=sum(1 for e in bm.edges if len(e.link_faces)==1 and all(vale(v.co) for v in e.verts)); bm.to_mesh(me); bm.free(); me.update(); print("TAPA FURO beira",len(es),"faces",len(novas),"sobra",sobra)
def tira_avesso(b,pele):
    """Pano com espessura: some a camada virada para a pele, que na versao leve encosta na de fora e as duas brigam."""
    from mathutils.bvhtree import BVHTree
    ar=BVHTree.FromObject(pele,bpy.context.evaluated_depsgraph_get()); bm=bmesh.new(); bm.from_mesh(b.data); q=[]
    for f in bm.faces:
        h=ar.find_nearest(f.calc_center_median())
        if h[0] and f.normal.dot(h[1])<-.25: q.append(f)
    print("AVESSO",b.name,len(q),"de",len(bm.faces)); bmesh.ops.delete(bm,geom=q,context='FACES'); bm.to_mesh(b.data); bm.free()
def por_cima(b,pele,folga=.005,perto=.012):
    """Depois da reducao: triangulo grande de pele atravessa pano fino. Levanta o pano ate ficar todo acima da pele leve."""
    from mathutils.bvhtree import BVHTree
    ar=BVHTree.FromObject(pele,bpy.context.evaluated_depsgraph_get()); vs=b.data.vertices; k=KDTree(len(vs)); [k.insert(v.co,v.index) for v in vs]; k.balance(); d=[]
    for v in vs:
        h,n,_,q=ar.find_nearest(v.co); x=(v.co-h).dot(n) if h else 1; d.append((max(0,folga-x) if h and q<.03 else 0,n))
    novo=[v.co+d[v.index][1]*max(d[j][0]*(1-r/perto) for _,j,r in k.find_range(v.co,perto)) if d[v.index][1] else v.co.copy() for v in vs]
    for v,c in zip(vs,novo): v.co=c
    b.data.update(); print("POR CIMA",b.name,sum(1 for x in d if x[0]>0),"de",len(vs),"maior mm",round(max(x[0] for x in d)*1000,1))
def afasta(nomes,folga,vale=lambda c:True):
    """Peca colada na pele fica a `folga` metros dela: na versao leve a pele furava a alca, a faixa e a mecha."""
    from mathutils.bvhtree import BVHTree; pele=BVHTree.FromObject(bpy.data.objects["corpo"],bpy.context.evaluated_depsgraph_get()); q=0
    for o in sc.objects:
        if o.type!='MESH' or nome(o) not in nomes: continue
        for v in o.data.vertices:
            if not vale(v.co): continue
            p,n,_,longe=pele.find_nearest(v.co,.04)
            if p is None: continue
            d=(v.co-p).dot(n)
            if d<folga and (d>=0 or longe<.03): v.co+=n*(folga+max(0,d)*.5-d); q+=1
    print("AFASTA",nomes,q)
def tira_pele(c,roupas,folga,longe=.10):
    """Pele embaixo do pano some; sobra uma beirada (folga, por ponto) contada a partir da pele que aparece."""
    cs=[]; fs=[]
    for o in roupas: n=len(cs); cs+=[v.co for v in o.data.vertices]; fs+=[[n+i for i in p.vertices] for p in o.data.polygons]
    pano=BVHTree.FromPolygons(cs,fs); bm=bmesh.new(); bm.from_mesh(c.data); bm.normal_update(); cob=[]; nua=[]
    for v in bm.verts:
        p,_,_,d=pano.ray_cast(v.co+v.normal*.0005,v.normal,longe); (cob if p else nua).append(v)
    kn=KDTree(len(nua)); [kn.insert(v.co,i) for i,v in enumerate(nua)]; kn.balance()
    fora=[v for v in cob if kn.find(v.co)[2]>folga(v.co,v.normal)]
    bmesh.ops.delete(bm,geom=fora,context='VERTS'); bm.to_mesh(c.data); bm.free(); print("PELE tirada",len(fora),"coberta",len(cob),"nua",len(nua))
def alisa_pesos(o,voltas,raio=.035):
    """Espalha os pesos por quem esta perto e virado para o mesmo lado: a dobra vira curva, e o debrum anda junto com o pano."""
    vs=o.data.vertices; n=len(vs); nomes=[g.name for g in o.vertex_groups]; k=KDTree(n); [k.insert(v.co,v.index) for v in vs]; k.balance()
    viz=[[(j,1-d/raio) for _,j,d in k.find_range(v.co,raio) if vs[j].normal.dot(v.normal)>.2] for v in vs]
    w=[{nomes[g.group]:g.weight for g in v.groups} for v in o.data.vertices]
    for _ in range(voltas):
        novo=[]
        for i in range(n):
            r={}
            for j,q in viz[i] or [(i,1)]:
                for g,x in w[j].items(): r[g]=r.get(g,0)+x*q
            t=sum(r.values()); r={g:x/t for g,x in r.items()}
            novo.append(r)
        w=novo
    o.vertex_groups.clear()
    for i,r in enumerate(w):
        for k,x in norma(r).items(): (o.vertex_groups.get(k) or o.vertex_groups.new(name=k)).add([i],x,'REPLACE')
def enxuga(baixos,total,rosto=lambda c:False,inteiros=(),fixas=("olho","sobrancelha")):
    """Leva o corpo a `total` triangulos: sai o que nunca aparece, preso entre duas camadas, e o resto encolhe junto, cada peca
    perdendo onde faz menos falta. O rosto e as pecas `fixas` nao mudam. `inteiros`: armas e pecas que tambem
    aparecem sozinhas e maiores; o tamanho delas e o do ALVO."""
    gs=[b["n"] for b in baixos]
    for i,b in enumerate(baixos): a=b.data.attributes.new("grupo",'INT','FACE'); a.data.foreach_set("value",[i]*len(b.data.polygons))
    J=junta(*baixos); bm=bmesh.new(); bm.from_mesh(J.data); bmesh.ops.triangulate(bm,faces=bm.faces); bm.normal_update(); bm.faces.ensure_lookup_table(); cam=bm.faces.layers.int["grupo"]
    fixa=lambda f:gs[f[cam]] in fixas or gs[f[cam]] in inteiros or (gs[f[cam]]=="corpo" and rosto(f.calc_center_median()))
    bvh=BVHTree.FromBMesh(bm); RAIOS=[(0,0)]+[(a,k*math.tau/n) for a,n in((.45,5),(.9,7),(1.25,9)) for k in range(n)]; antes=len(bm.faces); vista=set()
    for f in bm.faces:
        if fixa(f): vista.add(f); continue
        n=f.normal; u=n.orthogonal().normalized(); w=n.cross(u); p=f.calc_center_median()+n*.0008
        if any(bvh.ray_cast(p,n*math.cos(a)+(u*math.cos(q)+w*math.sin(q))*math.sin(a),.06)[0] is None for a,q in RAIOS): vista.add(f)
    for _ in range(2): vista|={g for f in vista for v in f.verts for g in v.link_faces}
    bmesh.ops.delete(bm,geom=[f for f in bm.faces if f not in vista],context='FACES'); visiveis=len(bm.faces)
    for v in bm.verts: v.select_set(False)
    for f in bm.faces: f.select_set(False)
    bm.select_mode={'VERT'}; presos={v for f in bm.faces if fixa(f) for v in f.verts}; livres=[f for f in bm.faces if not any(v in presos for v in f.verts)]
    for f in livres: f.select_set(True)
    soltos=len(livres); bm.to_mesh(J.data); bm.free(); ativo(J); bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_mode(type='VERT')
    bpy.ops.mesh.decimate(ratio=min(1,max(.02,(total-(visiveis-soltos))/soltos))); bpy.ops.object.mode_set(mode='OBJECT'); limpa_fiapo(J,.0004)
    print("ENXUGA de",antes,"aparecem",visiveis,"nao mudam",visiveis-soltos,"ficou",tris(J)); novos=[]
    for i,g in enumerate(gs):
        b=J.copy(); b.data=J.data.copy(); sc.collection.objects.link(b); b.name="leve_"+g; b["n"]=g; bm=bmesh.new(); bm.from_mesh(b.data); cam=bm.faces.layers.int["grupo"]
        bmesh.ops.delete(bm,geom=[f for f in bm.faces if f[cam]!=i],context='FACES'); bmesh.ops.delete(bm,geom=[v for v in bm.verts if not v.link_faces],context='VERTS')      # ponto perdido estraga a origem da arma
        bm.faces.layers.int.remove(cam); bm.to_mesh(b.data); bm.free(); novos.append(b)
    bpy.data.objects.remove(J); tempo("ENXUGA pronto"); return novos
def acerta_dados(b,asp,sem_cor=()):
    """Depois do enxuga: ate quatro ossos por ponto, somando um, e o material de cada face escrito de novo."""
    nomes=[g.name for g in b.vertex_groups]; w=[{nomes[g.group]:g.weight for g in v.groups} for v in b.data.vertices]; b.vertex_groups.clear()
    for i,r in enumerate(w):
        for k,x in norma(r).items(): (b.vertex_groups.get(k) or b.vertex_groups.new(name=k)).add([i],x,'REPLACE')
    at=b.data.color_attributes["Dados"]
    for p in b.data.polygons:
        n=re.sub(r"\.\d+$","",b.data.materials[p.material_index].name) if b.data.materials else "couro"; ru,me,_=asp[n]
        for li in p.loop_indices: at.data[li].color=(me,ru,1.0 if n=="aceso" else 0.0,0.0 if n in sem_cor else 1.0)
class Lutador:
    """dono(o) -> (grupo, tem_malha). alvo: triangulos de cada grupo. pesos(grupo, ponto) -> ossos."""
    def __init__(s,nome_,pasta,corpo,dono,alvo,pesos,asp,sem_cor=("pele","olho"),quinas=(),soltas=()):
        s.soltas=soltas; s.n=nome_; s.p=pasta; s.c=corpo; s.asp=asp; s.grupos={}; s.so_cor={}; s.sem_cor=sem_cor; s.quinas=quinas; s.pesos=pesos; s.alvo=alvo; s.dono=dono; s.baixos=[]
        for o in list(sc.objects):
            if o.type!='MESH': continue
            g,tem=dono(o); (s.grupos if tem else s.so_cor).setdefault(g,[]).append(o)
        for g in s.so_cor:
            if g not in s.grupos: raise SystemExit("so cor sem grupo: "+g)
    def malhas(s,especial=None,alisa=None,total=None,rosto=None,inteiros=()):
        for g,os_ in s.grupos.items():
            c=[]
            for o in os_: x=o.copy(); x.data=o.data.copy(); sc.collection.objects.link(x); c.append(x)
            b=junta(*c); b.name="leve_"+g; b["n"]=g
            if especial and g in especial: especial[g](b)
            elif g in s.alvo: decima(b,s.alvo[g]/tris(b)); limpa_fiapo(b,.0004)
            s.baixos.append(b)
        if total: s.baixos=enxuga(s.baixos,total,rosto,inteiros)
        for b in s.baixos:
            g=b["n"]
            # Peca recortada do manequim traz os pesos dele: comeca do zero.
            b.vertex_groups.clear(); bm=bmesh.new(); bm.from_mesh(b.data)
            while bm.verts.layers.deform: bm.verts.layers.deform.remove(bm.verts.layers.deform[0])
            for e in bm.edges: e.smooth=not(g in s.quinas and len(e.link_faces)==2 and e.calc_face_angle(0)>math.radians(42))
            for f in bm.faces: f.smooth=True
            bm.to_mesh(b.data); bm.free(); b.data.validate(clean_customdata=False)
            for v in b.data.vertices:
                for k,x in s.pesos(g,v.co).items(): (b.vertex_groups.get(k) or b.vertex_groups.new(name=k)).add([v.index],x,'REPLACE')
            if alisa and g in alisa: alisa_pesos(b,alisa[g])
            while b.data.color_attributes: b.data.color_attributes.remove(b.data.color_attributes[0])
            while b.data.uv_layers: b.data.uv_layers.remove(b.data.uv_layers[0])
            at=b.data.color_attributes.new("Dados",'BYTE_COLOR','CORNER'); mats=[s.asp[re.sub(r"\.\d+$","",m.name)]+(re.sub(r"\.\d+$","",m.name),) for m in b.data.materials]
            for p in b.data.polygons:
                ru,me,_,n=mats[p.material_index]
                for li in p.loop_indices: at.data[li].color=(me,ru,1.0 if n.startswith("aceso") else 0.0,0.0 if n in s.sem_cor else 1.0)
        q={b["n"]:tris(b) for b in s.baixos}; print("LEVE por grupo",q); tempo("LEVE triangulos",sum(q.values()))
    def uvs(s,fator,do_corpo):
        """Uma UV so. fator: pixels a mais por grupo; do_corpo(centro da ilha) idem para a pele."""
        ativo(*s.baixos); bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT')
        bpy.ops.uv.smart_project(angle_limit=math.radians(76),island_margin=.002,scale_to_bounds=False)
        bpy.ops.uv.select_all(action='SELECT'); bpy.ops.uv.average_islands_scale(); bpy.ops.object.mode_set(mode='OBJECT')
        for b in s.baixos:
            if b["n"]=="corpo": s._ilhas(b.data,do_corpo); continue
            for l in b.data.uv_layers.active.data: l.uv=l.uv*fator.get(b["n"],1)
        ativo(*s.baixos); bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.select_all(action='SELECT'); bpy.ops.uv.pack_islands(rotate=True,shape_method='CONVEX',margin_method='FRACTION',margin=.002); bpy.ops.object.mode_set(mode='OBJECT')
        us=[l.uv for b in s.baixos for l in b.data.uv_layers.active.data]; tempo("UV ate",round(max(u.x for u in us),2),round(max(u.y for u in us),2))
    def _ilhas(s,me,f):
        uv=me.uv_layers.active.data; pai=list(range(len(me.polygons)))
        def raiz(i):
            while pai[i]!=i: pai[i]=pai[pai[i]]; i=pai[i]
            return i
        visto={}
        for p in me.polygons:
            for li in p.loop_indices: k=(me.loops[li].vertex_index,round(uv[li].uv.x,5),round(uv[li].uv.y,5)); q=visto.setdefault(k,p.index); pai[raiz(p.index)]=raiz(q)
        meio={}
        for p in me.polygons: a=meio.setdefault(raiz(p.index),[Vector(),0]); a[0]+=p.center*p.area; a[1]+=p.area
        for p in me.polygons:
            m,a=meio[raiz(p.index)]; k=f(m/a)
            for li in p.loop_indices: uv[li].uv=uv[li].uv*k
    def copia(s,*grupos):
        c=[]
        for b in s.baixos:
            if not grupos or b["n"] in grupos: x=b.copy(); x.data=b.data.copy(); sc.collection.objects.link(x); c.append(x)
        o=junta(*c); o.data.materials.clear(); return o
    def exporta(s,arquivo,*objs):
        for o in objs:
            if o.type=='MESH': ca=o.data.color_attributes; ca.active_color=ca["Dados"]; ca.render_color_index=ca.find("Dados")      # o glb leva a cor marcada para render
        for o in objs:
            if o.type=='MESH' and o.data.validate(clean_customdata=False): raise SystemExit('malha invalida: '+o.name)
        ativo(*objs); bpy.ops.export_scene.gltf(filepath=s.p+"../"+arquivo,export_format='GLB',use_selection=True,export_vertex_color='ACTIVE',export_all_vertex_colors=False,export_animations=False,export_materials='NONE',export_yup=True,export_def_bones=False)
        for o in objs: bpy.data.objects.remove(o)
        tempo("GRAVOU",arquivo)
    def grava(s):
        """Junta, gira para a frente do jogo, amarra nos ossos e grava o glb."""
        O=s.c.ossos; c=s.copia(*[b["n"] for b in s.baixos if b["n"] not in s.soltas]); c.name="corpo"; proporcao.aplica(s.n,O,c); G=Matrix.Scale(ESCALA,4)@Matrix.Rotation(math.pi,4,'Z'); c.data.transform(G)
        arm=bpy.data.armatures.new("esqueleto"); a=bpy.data.objects.new("esqueleto",arm); sc.collection.objects.link(a); ativo(a); bpy.ops.object.mode_set(mode='EDIT')
        for n,(p,_) in O.items(): e=arm.edit_bones.new(n); e.head=G@p; e.tail=e.head+Vector((0,0,.05))
        # Ossos longos apontam para a junta seguinte: assim podem esticar sem entortar.
        for k in "ed":
            for n,m in(("braco_","ante_"),("ante_","mao_"),("coxa_","canela_"),("canela_","pe_")): arm.edit_bones[n+k].tail=G@O[m+k][0]
        for n,(_,pai) in O.items():
            if pai: arm.edit_bones[n].parent=arm.edit_bones[pai]
        bpy.ops.object.mode_set(mode='OBJECT'); c.parent=a; m=c.modifiers.new("a",'ARMATURE'); m.object=a
        print("SEM PESO",sum(1 for v in c.data.vertices if not v.groups),"vertices",len(c.data.vertices),"ossos",len(O),"alto",round(max(v.co.z for v in c.data.vertices),2))
        s.exporta(s.n+".glb",c,a)
    def textura(s,lotes,pintar,extra=None,curto=("corpo","olho")):
        """lotes: grupos que nao se encostam gravam juntos, porque montar a cena custa segundos. extra: material cuja mancha vai para o alfa."""
        if SEM: return
        fotos=s.p+"desenho"; a_mao=os.path.exists(fotos+"/f_cima.png"); GRANDE=4096 if a_mao else LADO      # quem tem pintura a mao precisa da cor maior
        faz=lambda n,c,l=LADO:bpy.data.images.new(n,l,l,alpha=False); img=faz(s.n+"_cor",0,GRANDE); nor=faz(s.n+"_relevo",0); nor.colorspace_settings.name='Non-Color'; nor.generated_color=(.5,.5,1,1); mas=faz(s.n+"_mancha",0,GRANDE); mas.colorspace_settings.name='Non-Color'
        mat=bpy.data.materials.new(s.n+"_jogo"); mat.use_nodes=True; N=mat.node_tree.nodes; no={}
        for i in(img,nor,mas): no[i.name]=N.new("ShaderNodeTexImage"); no[i.name].image=i
        sc.render.engine='CYCLES'; pr=bpy.context.preferences.addons['cycles'].preferences; pr.compute_device_type='OPTIX'; pr.get_devices(); [setattr(d,"use",d.type!='CPU') for d in pr.devices]; sc.cycles.device='GPU'
        bk=sc.render.bake; bk.use_selected_to_active=True; import pincel, tintas
        if a_mao: import pinta_foto; pintar(emitir=True); pinta_foto.aplica(fotos)
        else: pincel.pintar(tintas.ASP,tintas.VERT,emitir=True)
        lotes=[l for l in(tuple(g for g in l if g in s.grupos) for l in lotes) if l]; dentro=[g for l in lotes for g in l]; assert len(dentro)==len(set(dentro)),"grupo em dois lotes"
        lotes=[l for l in [tuple(g for g in s.grupos if g not in dentro)]+list(lotes) if l]; por={b["n"]:b for b in s.baixos}
        for b in s.baixos: b.data.materials.clear(); b.data.materials.append(mat)
        baixos=[junta(*[por[g] for g in l]) for l in lotes]; altos=[junta(*[o for g in l for o in s.grupos[g]+s.so_cor.get(g,[])]) for l in lotes]
        for b in baixos: b.hide_render=True
        def passada(tipo,imagem,am,quais=None):
            for l,b,alto in zip(lotes,baixos,altos):
                if quais and not set(quais)&set(l): continue
                b.hide_render=False; ativo(alto,b); f=l[0] in curto; bk.cage_extrusion=.006 if f else .010; bk.max_ray_distance=.016 if f else .030
                N.active=no[imagem.name]; no[imagem.name].select=True; sc.cycles.samples=am; bpy.ops.object.bake(type=tipo,use_clear=False,margin=8 if a_mao else 4); b.hide_render=True
            tempo("PASSADA",tipo,imagem.name)
        passada('EMIT',img,24); passada('NORMAL',nor,4)
        import numpy as np
        px=lambda i:np.array(i.pixels[:],dtype=np.float32).reshape(-1,4); cor=px(img); pasta=s.p+"../../../texturas/lutadores/"
        if extra:
            for m in bpy.data.materials:
                if m.use_nodes and m!=mat:
                    t=m.node_tree; t.nodes.clear(); e=t.nodes.new("ShaderNodeEmission"); v=1.0 if m.name==extra[0] else 0.0; e.inputs[0].default_value=(v,v,v,1); t.links.new(e.outputs[0],t.nodes.new("ShaderNodeOutputMaterial").inputs[0])
            passada('EMIT',mas,16,extra[1]); q=px(mas)[:,0]; cor[:,3]=1-.8*np.clip(q,0,1); print("MANCHA cobre",round(float((q>.5).mean())*100,2),"%")
            fim=bpy.data.images.new(s.n+"_fim",GRANDE,GRANDE,alpha=True); fim.alpha_mode='CHANNEL_PACKED'; fim.pixels=cor.ravel().tolist(); img=fim
        for i,n in((img,"_cor"),(nor,"_relevo")): i.filepath_raw=pasta+s.n+n+".png"; i.file_format='PNG'; i.save()
        tempo("TEXTURAS prontas")
