"""Versao do jogo da Invocadora. uso: blender -b pronto.blend -P leve.py [-- semtextura]
grava ../invocadora.glb (corpo com as lancas nas costas), ../invocadora_armas.glb (lanca e coleira, na medida da mao) e as duas texturas"""
import os, sys; P=os.path.dirname(os.path.abspath(__file__))+"/"; sys.path[:0]=[P,P+"../oficina"]
from jogo import *
from tintas import ASP,SUJO,VERT,PANO
import tinta, tintas, penteado, cabelo_novo
tinta.FRESTA.update(tintas.FRESTA); JUBA=penteado.leve(cabelo_novo,bpy.data.objects["corpo"])
penteado.nao_repinta(lambda P:(P[:,2]>1.66)&(P[:,1]<.09))
C=Corpo(P); O_=[o for o in sc.objects if o.type=='MESH']; de=lambda *n:[o for o in O_ if nome(o) in n]
aba=Saia(C,de("aba"),[34,62,95,130,165,200,235,270,302,332],1.185,aberta=True)
tv=[v.co for o in de("tranca") for v in o.data.vertices]
def fatia(z): q=[c for c in tv if abs(c.z-z)<.012 and c.y<-.06]; return sum(q,Vector())/len(q)
TR=[fatia(z) for z in(1.545,1.450,1.350,1.240)]; C.fila("trancao_","peito",TR)
Q=Matrix([sc["quadro_lanca"][i*4:i*4+4] for i in range(4)]); C.ossos["arma_lanca"]=(Q@Vector((0,0,-.02)),"peito")
C.ossos["arma_par"]=(Vector((-C.ossos["arma_lanca"][0].x,*C.ossos["arma_lanca"][0].yz)),"peito")
GRANDES={g:arvore_de(de(*n)) for g,n in{"casaco":("casaco",),"aba":("aba",),"bota":("bota","bico"),"cinto":("cinto",),"corpo":("corpo",),"correia":("correia",)}.items()}
JUNTA={"bico":"bota","amarra":"bota","sola":"bota","fivela":"cinto","alca":"coleira","aljava":"correia","pena":"conta","brilho":"olho"}
def dono(o):
    n=nome(o); m=centro(o); a=o.get("arma")
    if a: return a,True
    if n=="brilho": return "olho",False
    if n=="risco": return min(GRANDES,key=lambda h:GRANDES[h].find(m)[2]),False
    return JUNTA.get(n,n),True
ALVO={"olho":160,"brinco":240,"cabelo":7600,"tranca":2600,"sobrancelha":380,"la":900,"calca":1900,"casaco":5000,"aba":4000,"gola":5200,"pelo_barra":7000,"pelo_frente":4200,"pelo_punho":2700,"pelo_bota":2700,"cinto":1000,"coleira":2200,"bota":3600,"faixa_mao":900,"lanca":900,"lanca2":1100,"correia":500,"conta":560}
sem_cabeca=lambda w:norma({("peito" if k=="cabeca" else k):x+(w.get("peito",0) if k=="cabeca" else 0) for k,x in w.items() if not(k=="peito" and "cabeca" in w)})
def pesos(g,c):
    k=lado(c)
    if g=="lanca": return {"arma_lanca":1}
    if g=="lanca2": return {"arma_par":1}
    if g=="correia": return {"peito":1}
    if g in("olho","brinco","cabelo"): return {"cabeca":1}
    if g=="corpo": return C.na_mao(c) if abs(c.x)>.36 and c.z<1.10 else C.na_cava(c,C.perto(c))
    if g=="faixa_mao": return C.na_mao(c)
    if g=="la": return C.na_cava(c,sem_coxa(sem_braco(C.perto(c)))) if c.z<1.45 else C.perto(c)
    if g in("casaco","pelo_punho","pelo_frente"): return C.na_cava(c,sem_coxa(C.perto(c)))
    if g=="gola": w=sem_cabeca(sem_coxa(C.perto(c))); return norma({q:x*(.45 if q.startswith("braco") else 1) for q,x in w.items()}|{"peito":w.get("peito",0)+.35})
    if g in("tranca","conta"):
        t=suave(1.575,1.52,c.z)*suave(-.02,-.09,c.y); base={"cabeca":suave(.12,.085,c.y)*0+suave(1.60,1.64,c.z)*suave(.05,.085,c.y),"peito":1.0}; base["peito"]=1-base["cabeca"]
        return em_gomos(norma(base),[("trancao_",1,na_fila(c,TR),2)],t)
    if g=="calca": return sem_coxa(sem_braco(C.perto(c)),suave(1.02,1.12,c.z))
    if g=="cinto": return sem_coxa(sem_braco(C.perto(c)))
    if g in("aba","pelo_barra","coleira"): return aba.pesos(c,sem_coxa(sem_braco(C.perto(Vector((c.x,c.y,max(c.z,1.16)))))),0)
    if g in("bota","pelo_bota"): t=suave(.09,.19,c.z); return norma({"pe_"+k:1-t,"canela_"+k:t})
    raise SystemExit("sem dono: "+g)
L=Lutador("invocadora",P,C,dono,ALVO,pesos,ASP,quinas=("lanca","lanca2"))
print("GRUPOS",{g:len(o) for g,o in L.grupos.items()},"SO COR",{g:len(o) for g,o in L.so_cor.items()})
rosto=lambda c:c.z>1.60 and abs(c.x)<.14
def corpo_(b):
    cob=[(arvore_de(L.grupos["casaco"]),.07,lambda c:abs(c.x)>.10 and c.z<1.60),(arvore_de(L.grupos["la"]),.03,lambda c:c.z<1.60 and abs(c.x)<.17),(arvore_de(L.grupos["cabelo"]),.02,lambda c:c.z>1.80 and c.y>-.06)]
    pele_leve(b,[(rosto,4700),(lambda c:not rosto(c),1900)],cob)
def blusa(b): tira_avesso(b,bpy.data.objects["corpo"]); decima(b,1000/tris(b)); limpa_fiapo(b,.0004)
L.malhas({"corpo":corpo_,"la":blusa,"cabelo":lambda b:troca_malha(b,*JUBA)},{"casaco":2},total=31000,rosto=rosto,inteiros=("lanca","cabelo","brinco","la"))
por_={b["n"]:b for b in L.baixos}; por_cima(por_["la"],por_["corpo"])
L.uvs({"olho":2.4,"casaco":1.2,"aba":1.1,"la":1.0,"calca":.6,"gola":.7,"pelo_barra":.62,"pelo_frente":.62,"pelo_punho":.62,"pelo_bota":.55,"lanca":1.6,"lanca2":.8,"coleira":1.2,"cabelo":.8},lambda c:(2.6 if c.y<.02 else 1.2) if c.z>1.6 else 1.1)
L.grava()
# ---------- na mao: ponta para -Y do jogo; origem onde ela segura
lan=L.copia("lanca"); lan.vertex_groups.clear(); lan.name="lanca"; lan.data.transform(Matrix.Scale(1.5,4)@Matrix.Rotation(math.radians(90),4,'X')@Matrix.Translation((0,0,-.02))@Q.inverted())
print("ARMA",[(round(min(v.co[i] for v in lan.data.vertices),2),round(max(v.co[i] for v in lan.data.vertices),2)) for i in range(3)])
L.exporta("invocadora_armas.glb",lan)
L.textura([("corpo",),("olho","casaco"),("cabelo","aba"),("tranca","calca"),("la","pelo_barra"),("gola","bota"),("pelo_frente","faixa_mao"),("pelo_punho","coleira","lanca"),("pelo_bota","cinto","lanca2"),("brinco",)],functools.partial(tinta.pintar,ASP,SUJO,VERT,PANO))
