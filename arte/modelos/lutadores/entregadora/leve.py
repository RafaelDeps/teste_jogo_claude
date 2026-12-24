"""Versao do jogo da Entregadora. uso: blender -b pronto.blend -P leve.py [-- semtextura]
grava ../entregadora.glb (corpo com a mochila nas costas), ../entregadora_armas.glb (a mochila solta, que ela joga) e as duas texturas"""
import os, sys; P=os.path.dirname(os.path.abspath(__file__))+"/"; sys.path[:0]=[P,P+"../oficina"]
from jogo import *
from tintas import ASP,SUJO,VERT,PANO
import tinta
C=Corpo(P); O_=[o for o in sc.objects if o.type=='MESH']; de=lambda *n:[o for o in O_ if nome(o) in n]
GRANDES={g:arvore_de(de(*n)) for g,n in{"mochila":("mochila",),"patim":("patim",),"pochete":("pochete",),"capacete":("capacete",),"casco":("casco",)}.items()}
q=list(sc["vareta"]); VV=[Vector(q[i:i+3]) for i in range(0,len(q),3)]; C.fila("vareta_","peito",VV)
JUNTA={"brilho":"olho","listra":"meia","tira":"joelheira","casco":"joelheira","cinto":"pochete","ziper":"corta","gola":"corta","barra":"corta","beira":"capacete","respiro":"capacete","elastico":"oculos","lente":"oculos","jugular":"capacete","liga":"cabelo","vivo":"mochila","canto":"mochila","refletor":"mochila","puxador":"mochila","alca_mao":"mochila","lanterna":"mochila","fivela":"alca","chapa":"luva","lingua":"patim","ilhos":"patim","sola":"chassi","eixo":"chassi","freio":"chassi","roda":"roda","adesivo":"mochila","remendo":"mochila","bandeira":"vareta"}
RASOS=("adesivo","remendo","respiro","refletor")
def dono(o):
    n=nome(o); m=centro(o)
    if n in("marca","risco"): return min(GRANDES,key=lambda h:GRANDES[h].find(m)[2]) if min(GRANDES,key=lambda h:GRANDES[h].find(m)[2])!="casco" else "joelheira",False
    if n=="debrum":
        if m.z>C.J("pescoco").z-.05: return "blusa",True
        if m.z>C.J("cintura").z-.10: return "blusa",True
        if m.z>.70: return "short",True
        return ("joelheira" if m.z>.45 else "patim"),True
    if n in("fivela","tira") and m.z<.45: return "patim",True
    if n=="ilhos": return "patim",False
    if n in RASOS: return JUNTA[n],False
    if n=="faixa" or (n not in JUNTA and n not in("corta","short","blusa","meia","joelheira","patim","cadarco","luva","capacete","oculos","cabelo","mochila","alca","vareta","corpo","olho","pochete")): return "short",False
    return JUNTA.get(n,n),True
ALVO={"olho":160,"corta":10700,"blusa":1500,"short":3600,"meia":2300,"joelheira":3300,"patim":5200,"cadarco":2000,"chassi":3000,"roda":3000,"luva":1900,"capacete":3400,"oculos":2000,"cabelo":5900,"pochete":1500,"mochila":2200,"alca":1500,"vareta":620}
def pesos(g,c):
    k=lado(c)
    if g=="mochila": return {"peito":1}
    if g=="vareta": return em_gomos({"peito":1},[("vareta_",1,na_fila(c,VV),3)],suave(VV[0].z,VV[0].z+.06,c.z))
    if g in("olho","cabelo","oculos"): return {"cabeca":1}
    if g=="capacete": return {"cabeca":1}
    if g=="corpo": return C.na_mao(c) if abs(c.x)>.36 and c.z<1.06 else C.perto(c)
    if g=="luva": return C.na_mao(c)
    if g=="alca": return norma({**sem_coxa(sem_braco(C.perto(c))),"peito":1.2})
    if g=="blusa": return sem_coxa(sem_braco(C.perto(c)))
    if g=="corta":
        if c.z>C.J("pescoco").z-.03 and abs(c.x)<.15: return {"peito":1}
        return C.na_cava(c,sem_coxa({q:x for q,x in C.perto(c).items() if q not in("cabeca","pescoco")} or {"peito":1}))
    if g=="pochete": return {"quadril":1}
    if g=="short": return sem_coxa(sem_braco(C.perto(c)),max(suave(1.00,1.08,c.z),.9*(1-suave(.02,.09,abs(c.x)))*suave(.87,.97,c.z)))
    if g=="joelheira": return norma({x:y for x,y in C.perto(c).items() if x.startswith(("coxa","canela"))} or {"canela_"+k:1})
    if g=="meia": return {"canela_"+k:1}
    if g in("chassi","roda"): return {"pe_"+k:1}
    if g in("patim","cadarco"): t=suave(.20,.28,c.z); return norma({"pe_"+k:1-t,"canela_"+k:t})
    raise SystemExit("sem dono: "+g)
L=Lutador("entregadora",P,C,dono,ALVO,pesos,ASP,quinas=("mochila","roda","chassi"))
print("GRUPOS",{g:len(o) for g,o in L.grupos.items()},"SO COR",{g:len(o) for g,o in L.so_cor.items()})
rosto=lambda c:c.z>1.58 and abs(c.x)<.13
def corpo_(b):
    cob=[(arvore_de(L.grupos["capacete"]),.035,lambda c:c.z>1.77),(arvore_de(L.grupos["blusa"]),.03,lambda c:c.z<1.50 and abs(c.x)<.2),(arvore_de(L.grupos["corta"]),.07,lambda c:abs(c.x)>.12 and 1.15<c.z<1.55),(arvore_de(L.grupos["short"]),.02,lambda c:.88<c.z<1.12),(arvore_de(L.grupos["meia"]),.02,lambda c:c.z<.50)]
    pele_leve(b,[(rosto,3600),(lambda c:not rosto(c),2300)],cob)
L.malhas({"corpo":corpo_},{"corta":1},total=29700,rosto=rosto,inteiros=("mochila",))
L.uvs({"olho":2.0,"corta":.95,"blusa":.7,"short":.9,"meia":.8,"joelheira":1.0,"patim":1.0,"cadarco":.6,"chassi":.7,"roda":.7,"luva":.9,"capacete":1.2,"oculos":1.6,"cabelo":.8,"pochete":1.1,"mochila":1.0,"alca":.8,"vareta":.6},lambda c:(2.7 if c.y<.02 else 1.2) if c.z>1.58 else 1.0)
L.grava()
# ---------- a mochila solta, de pe, com a origem no meio
o=L.copia("mochila"); o.vertex_groups.clear(); o.name=o.data.name="pacote"; vs=[v.co for v in o.data.vertices]; m=Vector([(min(v[i] for v in vs)+max(v[i] for v in vs))/2 for i in range(3)]); o.data.transform(Matrix.Scale(ESCALA,4)@Matrix.Rotation(math.pi,4,'Z')@Matrix.Translation(-m))
print("ARMA",[(round(min(v.co[i] for v in o.data.vertices),2),round(max(v.co[i] for v in o.data.vertices),2)) for i in range(3)]); L.exporta("entregadora_armas.glb",o)
L.textura([("corpo",),("olho","corta"),("cabelo","blusa"),("mochila",),("short","capacete"),("patim","oculos"),("chassi","joelheira"),("roda","meia","alca"),("cadarco","luva","pochete"),("vareta",)],functools.partial(tinta.pintar,ASP,SUJO,VERT,PANO))
