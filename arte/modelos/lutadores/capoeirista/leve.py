"""Versao do jogo do Capoeirista. uso: blender -b pronto.blend -P leve.py [-- semtextura]
grava ../capoeirista.glb (corpo com o berimbau nas costas), ../capoeirista_armas.glb (berimbau na mao) e as duas texturas"""
import os, sys; P=os.path.dirname(os.path.abspath(__file__))+"/"; sys.path[:0]=[P,P+"../oficina"]
from jogo import *
from tintas import ASP,SUJO,VERT,PANO
import tinta
C=Corpo(P); O_=[o for o in sc.objects if o.type=='MESH']; de=lambda *n:[o for o in O_ if nome(o) in n]
ZC=C.J("cintura").z; ZP=C.J("pescoco").z; tres=lambda n:(lambda q:[Vector(q[i:i+3]) for i in range(0,len(q),3)])(list(sc[n]))
# Panos que balancam: pontas da corda, pontas do lenco e os dreads em tres cachos (esquerda, direita e nuca).
q=tres("pontas"); PT=[[q[k*9+i] for i in(0,3,6,8)] for k in(0,1)]; [C.fila(f"ponta_{i}_","quadril",p) for i,p in enumerate(PT)]
q=tres("lencos"); ME=[q[0:4],q[4:8]]; cb=[v.co.copy() for o in de("cabelo") for v in o.data.vertices]; topo=max(c.z for c in cb); baixo=min(c.z for c in cb)
def cacho(vale):
    r=[]
    q=[c for c in cb if vale(c)]; fim=min(min(c.z for c in q)+.02,1.655); ini=1.785; print("CACHO",round(fim,3),round(topo,3))
    for k in range(4): z=ini+(fim-ini)*k/3; w=sorted(q,key=lambda c:abs(c.z-z))[:400]; r.append(sum(w,Vector())/len(w))
    for k in range(4): r[k].z=r[0].z+(fim-.02-r[0].z)*k/3  # a media sobe a ponta: juntas espacadas por igual
    return r
LADO_=[lambda c:c.x>.05 and c.y<.05,lambda c:c.x<-.05 and c.y<.05,lambda c:c.y>=.05]; ME+=[cacho(f) for f in LADO_]; [C.fila(f"dread_{i}_","cabeca",p) for i,p in enumerate(ME)]
Q=Matrix([list(sc["berimbau"])[i*4:i*4+4] for i in range(4)]); C.ossos["arma_berimbau"]=(Q.to_translation(),"peito")
GRANDES={g:arvore_de(de(*n)) for g,n in{"calca":("calca",),"colete":("colete",)}.items()}
JUNTA={"barra":"calca","remendo":"calca","debrum":"colete","casca":"cabelo","moeda":"alca","brinco":"olho","punho":"pulso","lenco_p":"lenco"}
def dono(o):
    n=nome(o); m=centro(o)
    if n.startswith("b_"): return "berimbau",True
    if n=="risco": return min(GRANDES,key=lambda h:GRANDES[h].find(m)[2]),False
    return JUNTA.get(n,n),True
ALVO={"olho":360,"cabelo":11800,"anel_c":2300,"lenco":1900,"calca":6600,"colete":4300,"corda":6400,"pontas":4200,"conta":2300,"pulso":2700,"tornozelo":1900,"alca":1200,"caxixi":1700,"berimbau":2200}
def pesos(g,c):
    k=lado(c)
    if g=="berimbau": return {"arma_berimbau":1}
    if g=="caxixi": return {"quadril":1}
    if g=="olho": return {"cabeca":1}
    if g in("cabelo","anel_c"):
        i=next((i for i,f in enumerate(LADO_) if f(c)),None)
        if i is None: return {"cabeca":1}
        return em_gomos({"cabeca":1},[(f"dread_{i+2}_",1,na_fila(c,ME[i+2]),2)],.85*suave(1.80,1.72,c.z))
    if g=="lenco":
        i=min((0,1),key=lambda i:min((c-p).length for p in ME[i])); return em_gomos({"cabeca":1},[(f"dread_{i}_",1,na_fila(c,ME[i]),2)],suave(.012,.045,(c-ME[i][0]).length)*suave(ME[i][0].z-.012,ME[i][0].z-.035,c.z))
    if g=="pontas":
        i=min((0,1),key=lambda i:na_fila_longe(c,PT[i])); return em_gomos({"quadril":1},[(f"ponta_{i}_",1,na_fila(c,PT[i]),2)],suave(PT[i][0].z+.01,PT[i][0].z-.06,c.z))
    if g=="corpo": return C.na_mao(c) if abs(c.x)>.36 and c.z<1.10 else C.na_cava(c,C.perto(c))
    if g=="pulso": return C.na_mao(c) if c.z<.99 else C.perto(c)
    if g=="colete": return C.na_cava(c,sem_coxa({q:x for q,x in C.perto(c).items() if q!="cabeca"} or {"peito":1}))
    if g=="conta": return norma({**sem_braco(C.perto(c)),"peito":1.0})
    if g=="alca": return norma({**sem_coxa(sem_braco(C.perto(c))),"peito":.8})
    if g=="corda": return sem_coxa(sem_braco(C.perto(c)))
    if g=="calca": return sem_coxa(sem_braco(C.perto(c)),max(suave(.98,1.08,c.z),.9*(1-suave(.02,.09,abs(c.x)))*suave(.72,.86,c.z)))
    if g=="tornozelo": t=suave(.10,.17,c.z); return norma({"pe_"+k:1-t,"canela_"+k:t})
    raise SystemExit("sem dono: "+g)
def na_fila_longe(c,pts):
    m=9
    for a,b in zip(pts,pts[1:]): e=b-a; t=max(0,min(1,(c-a).dot(e)/e.length_squared)); m=min(m,(c-(a+e*t)).length)
    return m
L=Lutador("capoeirista",P,C,dono,ALVO,pesos,ASP,quinas=())
print("GRUPOS",{g:len(o) for g,o in L.grupos.items()},"SO COR",{g:len(o) for g,o in L.so_cor.items()})
rosto=lambda c:c.z>1.56 and abs(c.x)<.14
def corpo_(b):
    cob=[(arvore_de(L.grupos["cabelo"]),.03,lambda c:c.z>1.80),(arvore_de(L.grupos["colete"]),.035,lambda c:c.z>ZC+.05 and abs(c.x)<.2)]
    pele_leve(b,[(rosto,3600),(lambda c:not rosto(c),5600)],cob)
L.malhas({"corpo":corpo_},{"colete":2},total=29700,rosto=rosto,inteiros=("berimbau",))
L.uvs({"olho":2.0,"cabelo":.62,"anel_c":.6,"lenco":1.0,"calca":.95,"colete":1.15,"corda":.70,"pontas":.60,"conta":.8,"pulso":.9,"tornozelo":.8,"alca":.8,"caxixi":.9,"berimbau":.9},lambda c:(2.5 if c.y<.02 else 1.0) if c.z>1.55 else 1.15)
L.grava()
# ---------- na mao: ponta para -Y do jogo; origem onde ele segura
b=L.copia("berimbau"); b.vertex_groups.clear(); b.name="berimbau"; b.data.transform(Matrix.Scale(.93,4)@Matrix.Rotation(math.radians(90),4,'X')@Q.inverted())
print("ARMA",[(round(min(v.co[i] for v in b.data.vertices),2),round(max(v.co[i] for v in b.data.vertices),2)) for i in range(3)]); L.exporta("capoeirista_armas.glb",b)
L.textura([("corpo",),("olho","calca"),("cabelo","tornozelo"),("anel_c","colete"),("lenco","corda"),("pontas","conta"),("pulso","berimbau"),("alca",),("caxixi",)],functools.partial(tinta.pintar,ASP,SUJO,VERT,PANO))
