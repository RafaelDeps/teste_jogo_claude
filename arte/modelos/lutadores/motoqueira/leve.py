"""Versao do jogo da Motoqueira. uso: blender -b novo.blend -P leve.py [-- semtextura]
grava ../motoqueira.glb e as duas texturas. A moto sai do moto.py."""
import os, sys; P=os.path.dirname(os.path.abspath(__file__))+"/"; sys.path[:0]=[P,P+"../oficina"]
from jogo import *
from tintas import ASP,SUJO,VERT,PANO
import tinta
C=Corpo(P); O_=[o for o in sc.objects if o.type=='MESH']; de=lambda *n:[o for o in O_ if nome(o) in n]
ZC=C.J("cintura").z; ZO=1.763; K=C.J("canela.L").z
MECHAS=[[Vector(p) for p in q] for q in(((.105,.03,ZO-.02),(.125,.05,ZO-.09),(.145,.075,ZO-.165)),((-.105,.03,ZO-.02),(-.125,.05,ZO-.09),(-.145,.075,ZO-.165)),((0,.125,ZO-.03),(0,.145,ZO-.11),(0,.170,ZO-.195)))]
for i,q in enumerate(MECHAS): C.fila(f"mecha_{i}_","cabeca",q)
q=list(sc["corrente"]); CO=[Vector(q[i:i+3]) for i in range(0,len(q),3)]; CO=[CO[0],(CO[1]+CO[2])/2,CO[3]]; C.fila("elo_","ante_d",CO)
JUNTA={"brilho":"olho","concha":"perneira","punho_j":"jaqueta","barra":"jaqueta","lapela":"jaqueta","gola":"gola","ziper":"jaqueta","rebite":"cinto","fivela":"cinto","cano":"bota","sola":"bota","biqueira":"bota","tira_b":"bota","fivela_b":"bota","fivela_l":"bracadeira","elo":"corrente"}
DEBRUM=arvore_de(de("perneira"))
def dono(o):
    n=nome(o); m=centro(o)
    if n=="brilho": return "olho",False
    if n=="risco": return "calca",False
    if n=="dente": return "jaqueta",False
    if n=="rebite" and m.z>1.35: return "ombreira",False
    if n=="debrum": return "perneira",True
    return JUNTA.get(n,n),True
ALVO={"olho":160,"cabelo":6400,"sobrancelha":320,"oculos":1700,"regata":900,"calca":1900,"perneira":3600,"jaqueta":6200,"gola":900,"ombreira":1500,"cinto":1700,"bota":4800,"luva":900,"bracadeira":1500,"manga_c":500,"corrente":3300}
def pesos(g,c):
    k=lado(c); outro="_"+("d" if k=="e" else "e"); q=pesos_(g,c); return norma({n:v for n,v in q.items() if abs(c.x)<.05 or not n.endswith(outro)} or q)
def pesos_(g,c):
    k=lado(c)
    if g in("olho","sobrancelha","oculos"): return {"cabeca":1}
    if g=="cabelo":
        a=(angulo(c)+180)%360-180; f=suave(100,150,abs(a)); i=0 if a>0 else 1; z=(ZO-.02-c.z)/.075
        return em_gomos({"cabeca":1},[(f"mecha_{i}_",1-f,max(0,z),2),("mecha_2_",f,max(0,z),2)],.9*suave(ZO+.02,ZO-.09,c.z)*suave(35,70,abs(a)))
    if g=="corpo": return C.na_mao(c) if abs(c.x)>.42 and c.z<1.12 else C.na_cava(c,C.perto(c))
    if g in("luva",): return C.na_mao(c)
    if g in("bracadeira","manga_c"): return C.na_mao(c)
    if g=="corrente":
        solto=c.z<CO[0].z-.012 and (c-CO[0]).length<.17 and min((c-p).length for p in CO)<.05
        return em_gomos({"ante_d":1},[("elo_",1,na_fila(c,CO),3)],suave(CO[0].z+.002,CO[0].z-.02,c.z)) if solto else {"ante_d":1}
    if g=="regata": return C.na_cava(c,sem_coxa(sem_braco(C.perto(c)) if abs(c.x)<.14 else C.perto(c)))
    if g=="calca": return sem_coxa(sem_braco(C.perto(c)),suave(1.05,1.15,c.z))
    if g=="perneira": return sem_coxa(sem_braco(C.perto(c)),suave(1.06,1.14,c.z))
    if g=="cinto": return sem_coxa(sem_braco(C.perto(Vector((c.x,c.y,max(c.z,1.12))))))
    if g=="gola": return {"peito":1}
    if g=="jaqueta": w=sem_coxa(C.perto(c)); return C.na_cava(c,sem_braco(w) if abs(c.x)<.19 and c.z<1.42 else w)
    if g=="ombreira": return {"ombro_e":.55,"braco_e":.45}
    if g=="bota": t=suave(.12,.21,c.z); return norma({"pe_"+k:1-t,"canela_"+k:t})
    raise SystemExit("sem dono: "+g)
L=Lutador("motoqueira",P,C,dono,ALVO,pesos,ASP,quinas=())
print("GRUPOS",{g:len(o) for g,o in L.grupos.items()},"SO COR",{g:len(o) for g,o in L.so_cor.items()})
rosto=lambda c:c.z>1.655 and abs(c.x)<.13
def corpo_(b):
    a=lambda *n:arvore_de([o for g in n for o in L.grupos[g]])
    cob=[(a("jaqueta"),.05,lambda c:c.z<1.60),(a("regata"),.02,lambda c:c.z<1.46 and abs(c.x)<.2),(a("calca"),.02,lambda c:c.z<1.14),(a("bota"),.05,lambda c:c.z<.31),(a("cabelo"),.02,lambda c:c.z>1.86),(a("bracadeira"),.018,lambda c:c.x>.35),(a("manga_c"),.018,lambda c:c.x<-.35)]
    pele_leve(b,[(rosto,4300),(lambda c:not rosto(c),3200)],cob)
L.malhas({"corpo":corpo_},{"jaqueta":2},total=25200,rosto=rosto)
L.uvs({"olho":2.4,"jaqueta":1.15,"regata":.9,"calca":.7,"perneira":.8,"cabelo":.75,"oculos":1.3,"gola":.9,"ombreira":1.3,"cinto":1.0,"bota":.75,"luva":.9,"bracadeira":.9,"manga_c":.7,"corrente":.8},lambda c:(2.6 if c.y<.02 else 1.2) if c.z>1.655 else 1.0)
L.grava()
L.textura([("corpo",),("olho","jaqueta"),("cabelo","calca"),("regata","gola"),("perneira","oculos"),("cinto","ombreira"),("bota","luva"),("bracadeira","corrente"),("manga_c","sobrancelha")],functools.partial(tinta.pintar,ASP,SUJO,VERT,PANO))
