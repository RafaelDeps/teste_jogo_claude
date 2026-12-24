"""Versao do jogo da Campea. uso: blender -b pronto.blend -P leve.py [-- semtextura]
grava ../campea.glb (corpo), ../campea_armas.glb (o cinturao, com a origem no osso do quadril) e as duas texturas"""
import os, sys; P=os.path.dirname(os.path.abspath(__file__))+"/"; sys.path[:0]=[P,P+"../oficina"]
from jogo import *
from tintas import ASP,SUJO,VERT,PANO
import tinta
from comum import curva
C=Corpo(P); O_=[o for o in sc.objects if o.type=='MESH']; de=lambda *n:[o for o in O_ if nome(o) in n]
q=list(sc["tranca_"]); cam=[Vector(q[i:i+3]) for i in range(0,len(q),3)]; cc=curva(cam[1:],200); L_=[0]
for a,b in zip(cc,cc[1:]): L_.append(L_[-1]+(b-a).length)
TR=[cc[min(range(201),key=lambda i:abs(L_[i]-L_[-1]*k/6))] for k in range(6)]; C.fila("tranca_","cabeca",TR)
GRANDES={g:arvore_de(de(*n)) for g,n in{"malha":("malha",),"bota":("bota",),"joelheira":("joelheira",)}.items()}
CINTO=("tira_couro","placa","rebordo","esmalte","joia"); SO_COR_CINTO=("costura","raio","folha","letra")
ZCOROA=max(v.co.z for o in de("tira_couro") for v in o.data.vertices)+.045
JUNTA={"brilho":"olho","vista":"bota","tira_bota":"bota","tira_punho":"punho","anel_tranca":"tranca"}
def dono(o):
    n=nome(o); m=centro(o)
    if n in CINTO: return "cinto",True
    if n in SO_COR_CINTO: return "cinto",False
    if n=="botao": return "cinto",m.z>ZCOROA
    if n=="ilhos": return "bota",False
    if n=="risco": return min(GRANDES,key=lambda h:GRANDES[h].find(m)[2]),False
    return JUNTA.get(n,n),True
ALVO={"olho":300,"malha":6200,"debrum":3400,"bota":5200,"cadarco":3600,"sola":1500,"estrela":1300,"joelheira":1600,"punho":1100,"cotoveleira":1000,"fitacrepe":2400,"cinto":3900,"cabelo":4300,"tranca":7600,"argola":260}
def pesos(g,c):
    """Longe do meio do corpo, uma coxa nunca puxa a pele da outra."""
    q=pesos_(g,c); outro="_"+("d" if lado(c)=="e" else "e")
    return norma({k:v for k,v in q.items() if abs(c.x)<.05 or not k.endswith(outro)} or q)
def pesos_(g,c):
    k=lado(c)
    if g=="cinto": return {"quadril":1}
    if g in("olho","cabelo","argola"): return {"cabeca":1}
    if g=="tranca": return em_gomos({"cabeca":1},[("tranca_",1,na_fila(c,TR),5)],suave(.05,.10,(c-cam[0]).length))
    if g=="corpo": return C.na_mao(c) if abs(c.x)>.50 and c.z<1.18 else C.na_cava(c,C.perto(c))
    if g=="fitacrepe": return C.na_mao(c) if c.z<1.14 else C.perto(c)
    if g=="punho": return {"ante_"+k:1}
    if g=="malha": return C.na_cava(c,C.perto(c))
    if g in("bota","cadarco","sola"): t=suave(.10,.20,c.z); return norma({"pe_"+k:1-t,"canela_"+k:t})
    if g=="cotoveleira": return C.perto(c)
    if g=="joelheira": return norma({x:y for x,y in C.perto(c).items() if x.startswith(("coxa","canela"))})
    if g in("debrum","estrela"):
        if abs(c.x)>.33 and c.z>1.15: return pesos("punho" if (c-C.J("antebraco."+("L" if k=="e" else "R"))).length>.17 else "cotoveleira",c)
        return pesos("bota" if c.z<.515 else "joelheira" if c.z<.75 else "malha",c)
    raise SystemExit("sem dono: "+g)
L=Lutador("campea",P,C,dono,ALVO,pesos,ASP,sem_cor=("pele","olho"),quinas=("cinto","estrela"))
print("GRUPOS",{g:len(o) for g,o in L.grupos.items()},"SO COR",{g:len(o) for g,o in L.so_cor.items()})
rosto=lambda c:c.z>1.80 and abs(c.x)<.15
def corpo_(b):
    cob=[(arvore_de(L.grupos["cabelo"]),.02,lambda c:c.z>2.0),(arvore_de(L.grupos["malha"]),.012,lambda c:abs(c.x)<.34 and c.z<1.7),(arvore_de(L.grupos["joelheira"]),.05,lambda c:c.z<.75),(arvore_de(L.grupos["cotoveleira"]),.035,lambda c:c.x>.3),(arvore_de(L.grupos["punho"]),.03,lambda c:c.x>.4),(arvore_de(L.grupos["fitacrepe"]),.012,lambda c:abs(c.x)>.4)]
    pele_leve(b,[(rosto,4200),(lambda c:not rosto(c) and abs(c.x)>.50,2600),(lambda c:not rosto(c) and abs(c.x)<=.50,4600)],cob)
L.malhas({"corpo":corpo_},total=31800,rosto=rosto,inteiros=("cinto",))
L.uvs({"olho":2.0,"malha":1.1,"cabelo":.8,"tranca":.8,"cinto":1.7,"bota":.9,"cadarco":.6,"sola":.6,"debrum":.7,"fitacrepe":.8,"estrela":.9,"argola":.6},lambda c:(2.8 if c.y<.02 else 1.2) if c.z>1.80 else 1.0)
# ---------- o cinturao sai antes, solto; a origem fica no osso do quadril
o=L.copia("cinto"); o.vertex_groups.clear(); o.name=o.data.name="cinturao"; o.data.transform(Matrix.Scale(ESCALA,4)@Matrix.Rotation(math.pi,4,'Z')@Matrix.Translation(-C.J("quadril")))
print("ARMA",[(round(min(v.co[i] for v in o.data.vertices),2),round(max(v.co[i] for v in o.data.vertices),2)) for i in range(3)]); L.exporta("campea_armas.glb",o)
tem=L.baixos; L.baixos=[b for b in tem if b["n"]!="cinto"]; L.grava(); L.baixos=tem
L.textura([("corpo",),("olho","malha"),("cabelo","bota"),("tranca","joelheira"),("cinto","punho","sola"),("debrum",),("cadarco","cotoveleira"),("estrela","fitacrepe","argola")],functools.partial(tinta.pintar,ASP,SUJO,VERT,PANO))
