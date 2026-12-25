"""Versao do jogo da Maldita. uso: blender -b pronto.blend -P leve.py [-- semtextura]
grava ../maldita.glb e as duas texturas"""
import os, sys; P=os.path.dirname(os.path.abspath(__file__))+"/"; sys.path[:0]=[P,P+"../oficina"]
from jogo import *
from tintas import ASP,SUJO,VERT,PANO
import tinta
afasta(("regata",),.004); import juba; JUBA=juba.tiras(juba.mechas(bpy.data.objects["corpo"]),True)[:2]
C=Corpo(P); O_=[o for o in sc.objects if o.type=='MESH']; de=lambda *n:[o for o in O_ if nome(o) in n]
ZC=C.J("cintura").z; TOPO=ZC-.02
aba=Saia(C,de("aba"),[50,82,114,147,180,213,246,280,312],TOPO,aberta=True)
MECHAS=[[Vector(p) for p in q] for q in(((.095,.0,1.625),(.120,.0,1.545),(.120,.0,1.465)),((-.095,.0,1.625),(-.120,.0,1.545),(-.120,.0,1.465)),((0,.100,1.625),(0,.125,1.545),(0,.130,1.465)))]
for i,q in enumerate(MECHAS): C.fila(f"mecha_{i}_","cabeca",q)
q=list(sc["corrente"]); CO=[Vector(q[i:i+3]) for i in range(0,len(q),3)]; C.fila("corrente_","peito",CO[:4])
GRANDES={"regata":arvore_de(de("regata")),"calca":arvore_de(de("calca"))}
JUNTA={"brilho":"olho","fio_solto":"cabelo","fiapo":"calca","tacha":"cinto","fivela":"cinto","corrente_cinto":"cinto","cano":"bota","sola":"bota","ilhos":"bota","cadarco":"bota","tira":"bota","bota_L":"bota","bota_R":"bota","bota_":"bota","dente":"coleira","argola":"coleira"}
def dono(o):
    n=nome(o)
    if n=="brilho": return "olho",False
    if n=="risco": return "calca",False
    if n in("fiapo","ilhos"): return JUNTA[n],False
    return JUNTA.get(n,"bota" if n.startswith("bota") else n),True
ALVO={"olho":160,"cabelo":8600,"sobrancelha":320,"regata":2600,"calca":2100,"casaco":3600,"aba":2900,"gola":6200,"pelo_barra":5200,"pelo_frente":2100,"pelo_punho":2700,"cinto":1700,"bota":4300,"faixa":900,"racha":300,"unha":500,"coleira":1300,"corrente":900}
sem_cabeca=lambda w:norma({("peito" if k=="cabeca" else k):x+(w.get("peito",0) if k=="cabeca" else 0) for k,x in w.items() if not(k=="peito" and "cabeca" in w)})
def pesos(g,c):
    k=lado(c)
    if g in("olho","sobrancelha"): return {"cabeca":1}
    if g=="coleira": return {"cabeca":.5,"peito":.5}
    if g=="corrente": return em_gomos({"peito":1},[("corrente_",1,na_fila(c,CO[:4]),3)],suave(CO[0].z+.004,CO[0].z-.02,c.z))
    if g=="cabelo":
        a=(angulo(c)+180)%360-180; f=suave(100,160,abs(a)); i=0 if a>0 else 1; z=(1.625-c.z)/.080
        return em_gomos({"cabeca":1},[(f"mecha_{i}_",1-f,max(0,z),2),("mecha_2_",f,max(0,z),2)],.9*suave(1.68,1.55,c.z))
    if g=="corpo": return C.na_mao(c) if abs(c.x)>.37 and c.z<1.02 else C.na_cava(c,C.perto(c))
    if g=="unha": return C.na_mao(c)
    if g in("faixa","racha"): return C.na_mao(c)
    if g=="regata" and c.z>1.34: return C.na_cava(c,C.perto(c))      # alca: igual a pele de baixo, senao o ombro fura
    if g=="regata": return C.na_cava(c,sem_coxa(sem_braco(C.perto(c)) if abs(c.x)<.10 else C.perto(c)))
    if g=="calca": return sem_coxa(sem_braco(C.perto(c)),suave(.95,1.05,c.z))
    if g=="cinto": return sem_coxa(sem_braco(C.perto(Vector((c.x,c.y,max(c.z,1.03))))))
    if g in("casaco","pelo_punho","pelo_frente"):
        w=sem_coxa(C.perto(c)); return C.na_cava(c,sem_braco(w) if abs(c.x)<.16 and c.z<1.30 and g!="pelo_punho" else w)
    if g=="gola": w=C.na_cava(c,sem_cabeca(sem_coxa(C.perto(c)))); return norma({q:x for q,x in w.items()}|{"peito":w.get("peito",0)+.25*suave(.24,.12,abs(c.x))})
    if g in("aba","pelo_barra"): return aba.pesos(c,sem_coxa(sem_braco(C.perto(Vector((c.x,c.y,max(c.z,TOPO-.02)))))),0)
    if g=="bota": t=suave(.10,.19,c.z); return norma({"pe_"+k:1-t,"canela_"+k:t})
    raise SystemExit("sem dono: "+g)
L=Lutador("maldita",P,C,dono,ALVO,pesos,ASP,quinas=())
print("GRUPOS",{g:len(o) for g,o in L.grupos.items()},"SO COR",{g:len(o) for g,o in L.so_cor.items()})
rosto=lambda c:c.z>1.545 and abs(c.x)<.12
def corpo_(b):
    cob=[(arvore_de(L.grupos["casaco"]),.07,lambda c:(c.x<-.10 and c.z<1.50) or (abs(c.x)>.10 and c.z<1.28)),(arvore_de(L.grupos["regata"]),.02,lambda c:c.z<1.36 and abs(c.x)<.17),(arvore_de(L.grupos["calca"]),.018,lambda c:c.z<1.02),(arvore_de(L.grupos["bota"]),.05,lambda c:c.z<.33),(arvore_de(L.grupos["faixa"]),.016,lambda c:c.x<-.29),(arvore_de(L.grupos["cabelo"]),.02,lambda c:c.z>1.74 and c.y>-.02)]
    pele_leve(b,[(rosto,4600),(lambda c:not rosto(c),3000)],cob)
def liso(n):
    """O pelo miudo fica so na textura: a malha leve segue o vulto do casaco."""
    def f(b): m=b.modifiers.new("s","SMOOTH"); m.factor=.5; m.iterations=12; ativo(b); bpy.ops.object.modifier_apply(modifier="s"); decima(b,n/tris(b)); limpa_fiapo(b,.0004)
    return f
def blusa(b): tira_avesso(b,bpy.data.objects["corpo"]); decima(b,2000/tris(b)); limpa_fiapo(b,.0004)
L.malhas({"corpo":corpo_,"casaco":liso(2300),"aba":liso(1900),"regata":blusa,"cabelo":lambda b:troca_malha(b,*JUBA)},{"casaco":2},total=31000,rosto=rosto,inteiros=("cabelo","regata"))
por_={b["n"]:b for b in L.baixos}; por_cima(por_["regata"],por_["corpo"])
L.uvs({"olho":2.4,"casaco":1.05,"aba":.95,"regata":.9,"calca":.75,"gola":.62,"pelo_barra":.55,"pelo_frente":.6,"pelo_punho":.6,"cinto":1.0,"bota":.8,"cabelo":.75,"faixa":1.3,"coleira":1.4,"corrente":.8,"unha":1.0},lambda c:(2.6 if c.y<.02 else 1.2) if c.z>1.545 else 1.0)
L.grava(); tinta.FRESTA["cabelo"]=((.70,.65,.57,1),(1,.98,.92,1),(1.22,1.21,1.14,1))
# O cabelo ja vem pintado mecha por mecha e a corrente desenhada na pele apareceria duas vezes: a pintura da roupa nao entra neles.
import pinta_foto, numpy as np; medido_=pinta_foto.rosto_medido
def medido(pasta):
    f=medido_(pasta); return lambda n,P: np.zeros(len(P)) if n=="cabelo" else f(n,P)*(pinta_foto.sv(.05,.09,np.abs(P[:,0])) if n=="pele" else 1)
pinta_foto.rosto_medido=medido
L.textura([("corpo",),("olho","casaco"),("cabelo","aba"),("gola","calca"),("regata","pelo_barra"),("pelo_frente","bota"),("pelo_punho","coleira","cinto"),("faixa","corrente"),("racha",),("unha","sobrancelha")],functools.partial(tinta.pintar,ASP,SUJO,VERT,PANO))
