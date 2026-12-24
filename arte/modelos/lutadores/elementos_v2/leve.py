"""Versao do jogo do Elementalista. uso: blender -b pronto.blend -P leve.py [-- semtextura]    grava ../elementos.glb e as duas texturas"""
import os, sys; P=os.path.dirname(os.path.abspath(__file__))+"/"; sys.path[:0]=[P,P+"../oficina"]
from jogo import *
from tintas import ASP,SUJO,VERT,PANO
import tinta
C=Corpo(P); O_=[o for o in sc.objects if o.type=='MESH']; de=lambda *n:[o for o in O_ if nome(o) in n]
saia=Saia(C,de("saia"),[-32,-6,20,48,78,110,145,180,225,278],1.095,aberta=True)
# Topete cai para a esquerda dele; barba e tranca pendem do queixo; a cabaca pende da corda.
MECHA=[Vector(p) for p in((.080,-.085,1.835),(.112,-.075,1.750),(.115,-.070,1.655))]; C.fila("mecha_","cabeca",MECHA)
BARBA=[Vector(p) for p in((0,-.170,1.590),(0,-.225,1.525),(0,-.225,1.450))]; C.fila("barba_","cabeca",BARBA)
tv=[v.co for o in de("tranca") for v in o.data.vertices]
def fatia(z): q=[c for c in tv if abs(c.z-z)<.012]; return sum(q,Vector())/len(q)
TRANCA=[fatia(z) for z in(1.575,1.505,1.435,1.375)]; C.fila("tranca_","cabeca",TRANCA); print("TRANCA",[tuple(round(x,3) for x in p) for p in TRANCA])
CABACA=[Vector((.270,-.115,1.110)),Vector((.278,-.135,.960))]; C.fila("cabaca_","quadril",CABACA)

GRANDES={g:arvore_de(de(g)) for g in("manto","saia","calca","corpo")}
def dono(o):
    n=nome(o); m=centro(o); mt=o.data.materials[0].name.split(".")[0] if o.data.materials else ""
    if n=="brilho": return "olho",False
    if n=="marca": return "corpo",False
    if n=="risco": return min(GRANDES,key=lambda h:GRANDES[h].find(m)[2]) if min(abs(m.x-.275),9)>.05 or not(.93<m.z<1.13 and m.y<-.05) else "cabaca",False
    if n=="debrum": return ("saia" if m.z<1.05 else "manto"),True
    if n=="faixa": return ("faixa_canela" if m.z<.6 else "faixa_braco" if m.x<-.3 else "faixa_cintura"),True
    if n in("corda","sola") and m.z<.3: return "chinelo",True
    if n in("corda","fio","rolha","cabaca") and m.x>.20: return "cabaca",True
    if n in("fio","medalhao","cera"): return "pendurado",True
    if n=="corda": return "corda",True
    if n in("tranca","barbante"): return "tranca",True
    return n,True
ALVO={"cabelo":4200,"barba":7500,"tranca":1300,"sobrancelha":700,"olho":900,"manto":5200,"saia":3600,"calca":5200,"faixa_cintura":2300,"faixa_braco":1400,"faixa_canela":2400,"corda":2800,"cabaca":1100,"pendurado":1100,"chinelo":1200,"tira":1100,"pedra":3000}
def pesos(g,c):
    if g in("olho","sobrancelha"): return {"cabeca":1}
    if g=="corpo":
        if abs(c.x)>.36 and .6<c.z<1.06: return C.na_mao(c)
        w=C.perto(c); return na_manga(C,c,w) if c.x>.02 else w
    if g=="faixa_braco": return C.na_mao(c)
    if g=="cabelo": return em_gomos({"cabeca":1},[("mecha_",1,na_fila(c,MECHA),1)],.9*suave(1.835,1.70,c.z)*suave(.055,.095,c.x)*suave(.02,-.03,c.y))
    if g=="barba": return em_gomos({"cabeca":1},[("barba_",1,na_fila(c,BARBA),1)],.9*suave(1.595,1.49,c.z)*suave(-.09,-.16,c.y))
    if g=="tranca": return em_gomos({"cabeca":1},[("tranca_",1,na_fila(c,TRANCA),2)],suave(1.595,1.55,c.z))
    if g=="manto": w=sem_coxa(C.perto(c)); return na_manga(C,c,w) if c.x>.02 else w
    if g=="calca": return sem_coxa(sem_braco(C.perto(c)),suave(.92,1.02,c.z))
    if g in("saia","tira","corda","pendurado"): return saia.pesos(c,sem_coxa(sem_braco(C.perto(Vector((c.x,c.y,max(c.z,1.07)))))),-.010 if g!="saia" else 0)
    if g=="faixa_cintura": return sem_coxa(sem_braco(C.perto(c)))
    if g=="faixa_canela": k=lado(c); t=suave(.09,.19,c.z); return norma({"pe_"+k:1-t,"canela_"+k:t}) if c.z<.40 else C.perto(c)
    if g=="cabaca": return em_gomos({"quadril":1},[("cabaca_",1,0,0)],suave(1.125,1.085,c.z))
    if g=="chinelo": return {"pe_e":1}
    if g=="pedra": t=suave(.08,.17,c.z); return norma({"pe_d":1-t,"canela_d":t})
    raise SystemExit("sem dono: "+g)
L=Lutador("elementos",P,C,dono,ALVO,pesos,ASP,quinas=("pendurado","pedra"))
print("GRUPOS",{g:len(o) for g,o in L.grupos.items()},"SO COR",{g:len(o) for g,o in L.so_cor.items()})
rosto=lambda c:c.z>1.50 and abs(c.x)<.13
def corpo_(b):
    # O braco fica inteiro dentro da manga; o tronco coberto some, senao a pele da axila estica por cima do manto.
    no_braco=lambda c:sum(x for k,x in C.perto(c).items() if k in("braco_e","antebraco_e","mao_e"))
    tira_pele(b,de("manto"),lambda c,n:9 if c.x>.12 and no_braco(c)>.55 else (.022 if c.x>.10 else .055))
    cob=[(arvore_de(L.grupos["faixa_cintura"]),.05,lambda c:c.z<1.2 and abs(c.x)<.24),(arvore_de(L.grupos["calca"]),.06,lambda c:c.z<1.1 and abs(c.x)<.30),(arvore_de(L.grupos["faixa_canela"]),.03,lambda c:.1<c.z<.42),(arvore_de(L.grupos["faixa_braco"]),.02,lambda c:c.x<-.34),(arvore_de(L.grupos["pedra"]),.04,lambda c:c.x<0 and c.z<.2)]
    pele_leve(b,[(rosto,6800),(lambda c:not rosto(c),5200)],cob)
L.malhas({"corpo":corpo_},{"manto":4},total=31800,rosto=rosto)
L.uvs({"olho":2.4,"manto":1.35,"saia":1.0,"calca":.85,"pedra":.8,"corda":.8,"faixa_canela":.85,"chinelo":.7,"barba":.9},lambda c:(2.6 if c.y<.02 else 1.5) if c.z>1.55 else 1.25)
L.grava()
L.textura([("corpo",),("olho","manto"),("cabelo","calca"),("barba","saia"),("tranca","faixa_cintura"),("corda","faixa_braco","faixa_canela"),("cabaca","tira","chinelo"),("sobrancelha","pedra")],functools.partial(tinta.pintar,ASP,SUJO,VERT,PANO),extra=("marca",("corpo",)))
