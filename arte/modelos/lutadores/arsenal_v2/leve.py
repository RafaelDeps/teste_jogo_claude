"""Versao do jogo da mecanica. uso: blender -b pronto.blend -P leve.py [-- semtextura]
grava ../arsenal.glb (corpo com as armas nas costas), ../arsenal_armas.glb (as mesmas armas, na medida da mao) e as duas texturas"""
import os, sys; P=os.path.dirname(os.path.abspath(__file__))+"/"; sys.path[:0]=[P,P+"../oficina"]
from jogo import *
from tintas import ASP,SUJO,VERT,PANO
import tinta
# A testa nova veio para a frente: a faixa do capacete fica por fora dela.
from mathutils.bvhtree import BVHTree
pele_=BVHTree.FromObject(bpy.data.objects["corpo"],bpy.context.evaluated_depsgraph_get())
for o in sc.objects:
    if o.type=='MESH' and nome(o)=="cinta":
        for v in o.data.vertices:
            p,n,*_=pele_.find_nearest(v.co); d=(v.co-p).dot(n); v.co+=n*max(0,.0035+max(0,d)*.6-d)
C=Corpo(P); O_=[o for o in sc.objects if o.type=='MESH']; de=lambda *n:[o for o in O_ if nome(o) in n and "arma" not in o]
aba=Saia(C,de("aba","manga"),[22,60,105,145,215,255,300,337],1.075)      # as mangas amarradas pendem na frente; a aba da a volta
# Cabelo: um lado, o outro e a nuca.
MECHAS=[[Vector(p) for p in q] for q in(((.135,.010,1.690),(.180,.015,1.585),(.170,.015,1.480)),((-.135,.010,1.690),(-.180,.015,1.585),(-.170,.015,1.480)),((0,.130,1.690),(0,.190,1.585),(0,.175,1.480)))]
for i,q in enumerate(MECHAS): C.fila(f"mecha_{i}_","cabeca",q)
ARMAS=("escopeta","marreta","torreta"); QUADRO={a:Matrix([sc["quadro_"+a][i*4:i*4+4] for i in range(4)]) for a in ARMAS}
for a,q in(("escopeta",(0,0,.13)),("marreta",(0,0,.33)),("torreta",(0,-.05,0))): C.ossos["arma_"+a]=(QUADRO[a]@Vector(q),"peito")

GRANDES={g:arvore_de(de(g)) for g in("regata","calca","rolo","aba","luva","cano_luva","mascara","corpo")}
GRANDES["bota"]=arvore_de(de("bota","bota_R"))
def dono(o):
    n=nome(o); m=centro(o); a=o.get("arma"); mt=re.sub(r"\.\d+$","",o.data.materials[0].name)
    if a in ARMAS: return a,True
    if a: return ("suporte",False) if n=="costura" or (n=="risco" and mt=="costura") else (("correia" if n in("risco","fivela") else "suporte"),True)
    if n=="brilho": return "olho",False
    if n in("risco","costura","fio"): return JUNTA.get(q:=min(GRANDES,key=lambda h:GRANDES[h].find(m)[2]),q),False
    if n=="rebite": return ("mascara" if m.z>1.5 else "joelheira"),True
    if n=="tira": return ("joelheira" if m.z<.75 else "luva"),True
    return JUNTA.get(n,n),True
JUNTA={"vivo":"regata","bolso":"calca2","botao":"calca2","remendo":"calca2","barra":"calca2","manga":"no","friso":"mascara","visor":"mascara","pivo":"mascara","cinta":"mascara","cano_luva":"luva","debrum":"luva","fivela":"luva","solda":"soqueira","porca":"soqueira","gola_bota":"bota","lingua":"bota","biqueira":"bota","vira":"solado","salto":"solado","sola_frente":"solado","ilhos":"cadarco"}
ALVO={"olho":900,"cabelo":10500,"mascara":2600,"regata":2900,"calca":5000,"calca2":1500,"rolo":2000,"aba":1900,"no":1700,"joelheira":700,"luva":5200,"soqueira":900,"bota":4600,"solado":800,"cadarco":1500,"suporte":2600,"correia":900,"escopeta":1000,"marreta":1000,"torreta":1000}
def pesos(g,c):
    k=lado(c)
    if g in ARMAS: return {"arma_"+g:1}
    if g in("olho","mascara"): return {"cabeca":1}
    if g=="suporte": return {"peito":1}
    if g=="corpo": return C.na_mao(c) if abs(c.x)>.34 and c.z<1.06 else C.na_cava(c,C.perto(c))
    if g in("regata","correia"): return C.na_cava(c,sem_coxa(C.perto(c)))
    if g in("luva","soqueira"):
        W,d,q,sx=C.mao[k]; return C.na_mao(c) if (c-W).dot(d)>-.03 else {"ante_"+k:1}
    if g=="cabelo":
        a=(angulo(c)+180)%360-180; f=suave(100,165,abs(a)); i=0 if a>0 else 1; z=(1.690-c.z)/.105
        return em_gomos({"cabeca":1},[(f"mecha_{i}_",1-f,max(0,z),1),("mecha_2_",f,max(0,z),1)],.9*suave(1.71,1.58,c.z))
    if g in("rolo",): return sem_coxa(sem_braco(C.perto(c)))
    if g in("aba","no"): return aba.pesos(c,sem_coxa(sem_braco(C.perto(Vector((c.x,c.y,max(c.z,1.05)))))),0 if g=="aba" else -.01)
    if g in("calca","calca2"): return sem_coxa(sem_braco(C.perto(c)),suave(.95,1.05,c.z))
    if g=="joelheira": t=suave(.52,.60,c.z); return norma({"canela_"+k:1-.6*t,"coxa_"+k:.6*t})
    if g in("bota","cadarco"): t=suave(.08,.17,c.z); return norma({"pe_"+k:1-t,"canela_"+k:t})
    if g=="solado": return {"pe_"+k:1}
    raise SystemExit("sem dono: "+g)
L=Lutador("arsenal",P,C,dono,ALVO,pesos,ASP,quinas=("mascara","joelheira","suporte","correia","solado","soqueira")+ARMAS)
print("GRUPOS",{g:len(o) for g,o in L.grupos.items()},"SO COR",{g:len(o) for g,o in L.so_cor.items()})
rosto=lambda c:c.z>1.48 and abs(c.x)<.12
def corpo_(b):
    cob=[(arvore_de(L.grupos["regata"]),.014,lambda c:c.z<1.56 and abs(c.x)<.17),(arvore_de(L.grupos["luva"]),.05,lambda c:abs(c.x)>.30 and c.z<1.20),(arvore_de(L.grupos["mascara"]),.03,lambda c:c.z>1.74)]
    pele_leve(b,[(rosto,5000),(lambda c:not rosto(c),1700)],cob)
def cachos(b):
    """Cada cacho vira um canudo torcido de poucos lados; a mola de verdade fica gravada na textura. Reduzir a mola amassava tudo."""
    import cabelo, comum; comum.MAT["cabelo"]=bpy.data.materials["cabelo"]; antes=set(bpy.data.objects); cabelo.CURVAS.clear(); cabelo.cabelo(bpy.data.objects["corpo"]); [bpy.data.objects.remove(o) for o in set(bpy.data.objects)-antes]; vs=[]; fs=[]
    for i,(pts,raio,larg,volt) in enumerate(cabelo.CURVAS):
        if i<78 and i%2: continue                                       # os de dentro quase nao aparecem
        solto=larg<.0051; n=4 if solto else 6 if i<78 else 7; lados=4 if solto or i<78 else 5; c=cabelo.curva(pts,n); X=None; ini=len(vs)
        for k,p in enumerate(c):
            t=k/n; T=(c[min(n,k+1)]-c[max(0,k-1)]).normalized(); X=(X-T*X.dot(T)).normalized() if X else T.orthogonal().normalized(); Y=T.cross(X); g=math.tau*volt*t*.35+i
            r=(raio+larg*.35)*(.55+.45*suave(0,.25,t))*(1-.80*suave(.62,1,t))*(1+.16*(-1)**k*(0<k<n))
            for q in range(lados): a=math.tau*q/lados+g; vs.append(p+(X*math.cos(a)*1.12+Y*math.sin(a)*.88)*r)
        for k in range(n):
            for q in range(lados): a_,b_=ini+k*lados+q,ini+k*lados+(q+1)%lados; fs.append((a_,b_,b_+lados,a_+lados))
        fs.append(tuple(range(ini+n*lados,ini+n*lados+lados)))
    me=bpy.data.meshes.new("cachos"); me.from_pydata(vs,[],fs); bm=bmesh.new(); bm.from_mesh(me); bmesh.ops.recalc_face_normals(bm,faces=bm.faces); bmesh.ops.triangulate(bm,faces=bm.faces); bm.to_mesh(me); bm.free()
    for m in b.data.materials: me.materials.append(m)
    for a in b.data.color_attributes: me.color_attributes.new(a.name,a.data_type,a.domain)
    b.data=me; print("CACHOS",len(cabelo.CURVAS),"triangulos",len(me.polygons))
L.malhas({"corpo":corpo_,"cabelo":cachos},total=28900,rosto=rosto,inteiros=ARMAS+("cabelo",))
L.uvs({"olho":2.4,"mascara":1.7,"regata":1.2,"torreta":1.6,"marreta":1.35,"escopeta":1.35,"solado":.5,"cadarco":.7,"suporte":.9,"cabelo":.8,"calca":.95},lambda c:(2.6 if c.y<.02 else 1.4) if c.z>1.53 else 1.1)
L.grava()

# ---------- armas na mao: origem na empunhadura, cano ou cabo para -Y do jogo, topo da arma para a frente
def na_mao(g,giro,escala,punho):
    o=L.copia(g); o.vertex_groups.clear(); o.name=g; o.data.transform(Matrix.Scale(escala,4)@giro@Matrix.Translation(-Vector(punho))@QUADRO[g].inverted()); return o
colunas=lambda x,y,z:Matrix((x,y,z)).transposed().to_4x4()
esc=na_mao("escopeta",colunas((-1,0,0),(0,1,0),(0,0,-1)),1.55,(0,-.030,-.095))
mar=na_mao("marreta",colunas((0,1,0),(1,0,0),(0,0,-1)),2.15,(0,0,.150))
tor=na_mao("torreta",Matrix.Identity(4),1,(0,0,0)); tor.name="torreta_cabeca"
# As pernas da torreta saem do corpo dela e abrem.
def pedacos(me):
    pai=list(range(len(me.vertices)))
    def raiz(i):
        while pai[i]!=i: pai[i]=pai[pai[i]]; i=pai[i]
        return i
    for e in me.edges: pai[raiz(e.vertices[0])]=raiz(e.vertices[1])
    r={}
    for i in range(len(pai)): r.setdefault(raiz(i),[]).append(i)
    return list(r.values())
base_=tor.copy(); base_.data=tor.data.copy(); base_.name="torreta_base"; sc.collection.objects.link(base_)
embaixo=set(); fora=set(); perna={}
for p in pedacos(tor.data):
    cs=[tor.data.vertices[i].co for i in p]; m=sum(cs,Vector())/len(cs)
    if m.y>-.040: continue
    embaixo|=set(p); r=Vector((m.x,0,m.z))
    if m.y>-.062: continue                                       # o cubo que segura as tres
    if r.length<.012: fora|=set(p); continue                     # a correia que prendia as pernas dobradas
    a=math.atan2(m.z,m.x); k=min(range(3),key=lambda k:abs((a-math.tau*k/3-.5+math.pi)%math.tau-math.pi)); [perna.__setitem__(i,k) for i in p]
def so(o,vale):
    bm=bmesh.new(); bm.from_mesh(o.data); bm.verts.ensure_lookup_table(); bmesh.ops.delete(bm,geom=[v for v in bm.verts if not vale(v.index)],context='VERTS'); bm.to_mesh(o.data); bm.free()
EP,ET=2.35,3.5; ABRE=math.radians(33); topo=Vector((0,-.056,0))
for v in base_.data.vertices:
    c=v.co-topo
    if v.index in perna: a=math.tau*perna[v.index]/3+.5; r=Vector((math.cos(a),0,math.sin(a))); c=Matrix.Rotation(-ABRE,3,r.cross(Vector((0,-1,0))).normalized())@c*EP
    else: c=c*ET
    v.co=c
pe=min(v.co.y for v in base_.data.vertices if v.index in perna)
frente=colunas((0,1,0),(0,0,1),(1,0,0))
so(base_,lambda i:i in embaixo and i not in fora); base_.data.transform(frente@Matrix.Translation((0,-pe,0)))
so(tor,lambda i:i not in embaixo); tor.data.transform(frente@Matrix.Scale(ET,4)@Matrix.Translation((0,.050,0)))
for o in(esc,mar,base_,tor): print("ARMA",o.name,tris(o),[(round(min(v.co[i] for v in o.data.vertices),2),round(max(v.co[i] for v in o.data.vertices),2)) for i in range(3)])
print("CABECA da torreta a",round(-pe,2))
L.exporta("arsenal_armas.glb",esc,mar,base_,tor)
L.textura([("corpo",),("olho","regata","calca"),("cabelo","rolo"),("mascara","luva","bota"),("aba","soqueira","cadarco"),("no","joelheira","solado"),("calca2","correia"),("suporte",),("escopeta","marreta","torreta")],functools.partial(tinta.pintar,ASP,SUJO,VERT,PANO))
