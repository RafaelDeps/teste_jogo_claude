"""Versao do jogo do DJ. uso: blender -b pronto.blend -P leve.py [-- semtextura]
grava ../dj.glb (corpo com o paredao nas costas), ../dj_armas.glb (disco e caixa de som do chao) e as duas texturas"""
import os, sys; P=os.path.dirname(os.path.abspath(__file__))+"/"; sys.path[:0]=[P,P+"../oficina"]
from jogo import *
from tintas import ASP,SUJO,VERT,PANO
import tinta, tintas, penteado, cabelo_novo
tinta.FRESTA.update(tintas.FRESTA); JUBA=penteado.petalas(cabelo_novo.mechas(bpy.data.objects["corpo"]),**cabelo_novo.FORMA); penteado.nao_repinta()
C=Corpo(P); O_=[o for o in sc.objects if o.type=='MESH']; de=lambda *n:[o for o in O_ if nome(o) in n]
GRANDES={g:arvore_de(de(*n)) for g,n in{"camisa":("camisa",),"calca":("calca",),"jaqueta":("jaqueta",),"corpo":("corpo",)}.items()}
JUNTA={"brilho":"olho","ziper":"gola","barra":"gola","cos":"cos","cordao":"cos","pingente":"corrente","sola":"tenis","gel":"tenis","lingua":"tenis","cadarco":"tenis","armacao":"oculos","lente":"oculos","luva_som":"luva","tira":"prato","vinil":"prato","alca":"alca","cabo":"cabo"}
def dono(o):
    n=nome(o); m=centro(o)
    if n=="risco": return min(GRANDES,key=lambda h:GRANDES[h].find(m)[2]),False
    return JUNTA.get(n,n),True
ALVO={"olho":160,"camisa":1300,"calca":4600,"cos":1100,"jaqueta":12600,"gola":4000,"corrente":2200,"tenis":6900,"cabelo":5600,"oculos":2300,"fone":4600,"prato":3000,"luva":1700,"mochila":2200,"bone":1000,"alca":600,"cabo":900}
def pesos(g,c):
    k=lado(c)
    if g in("mochila","bone"): return {"peito":1}
    if g=="cabo":
        # Cabo: do paredao ao braco, ou ao fone.
        if c.z>1.50: t=suave(1.60,1.70,c.z); return norma({"peito":1-t,"cabeca":t})
        t=suave(.20,.36,abs(c.x)); return norma({"peito":1-t,"ante_"+k:t})
    if g in("olho","oculos","cabelo","fone"): return {"cabeca":1}
    if g=="prato": return {"ante_e":1}
    if g=="corpo": return C.na_mao(c) if abs(c.x)>.36 and c.z<1.10 else C.perto(c)
    if g=="luva": return C.na_mao(c)
    if g=="corrente": return sem_braco(C.perto(c))
    if g=="alca": return norma({**{q:x for q,x in sem_coxa(sem_braco(C.perto(c))).items()},"peito":1.2})
    if g=="camisa": return sem_coxa(sem_braco(C.perto(c)))
    if g=="gola":
        if c.z>1.50: return norma({"peito":1})
        return sem_coxa(C.na_cava(c,C.perto(c))) if abs(c.x)>.26 else sem_coxa(sem_braco(C.perto(c)))
    if g=="jaqueta": return C.na_cava(c,sem_coxa({q:x for q,x in C.perto(c).items() if q!="cabeca"} or {"peito":1}))
    if g in("calca","cos"): return sem_coxa(sem_braco(C.perto(c)),max(suave(.98,1.08,c.z),.9*(1-suave(.02,.09,abs(c.x)))*suave(.70,.84,c.z)))
    if g=="tenis":
        t=suave(.12,.20,c.z); return norma({"pe_"+k:1-t,"canela_"+k:t})
    raise SystemExit("sem dono: "+g)
L=Lutador("dj",P,C,dono,ALVO,pesos,ASP,quinas=("mochila","prato"))
print("GRUPOS",{g:len(o) for g,o in L.grupos.items()},"SO COR",{g:len(o) for g,o in L.so_cor.items()})
rosto=lambda c:c.z>1.60 and abs(c.x)<.14
def corpo_(b):
    cob=[(arvore_de(L.grupos["camisa"]),.03,lambda c:c.z<1.545 and abs(c.x)<.2),(arvore_de(L.grupos["jaqueta"]),.07,lambda c:abs(c.x)>.13 and 1.15<c.z<1.60)]
    pele_leve(b,[(rosto,3500),(lambda c:not rosto(c),1700)],cob)
def blusa(b): tira_avesso(b,bpy.data.objects["corpo"]); decima(b,1200/tris(b)); limpa_fiapo(b,.0004)
L.malhas({"corpo":corpo_,"camisa":blusa,"cabelo":lambda b:troca_malha(b,*JUBA,False)},{"jaqueta":2},total=29700,rosto=rosto,inteiros=("mochila","cabelo","bone","camisa"))
por_={b["n"]:b for b in L.baixos}; por_cima(por_["camisa"],por_["corpo"])
L.uvs({"olho":.3,"jaqueta":.95,"camisa":1.2,"calca":.95,"cabelo":.8,"oculos":2.0,"fone":1.2,"prato":1.3,"mochila":1.05,"bone":1.1,"corrente":.8,"tenis":.9,"gola":.8},lambda c:(2.6 if c.y<.02 else 1.2) if c.z>1.6 else 1.1)
L.grava()
# ---------- caixa de som do chao: o mesmo paredao, maior, de pe e com a frente para a frente do jogo
cx=L.copia("mochila"); cx.vertex_groups.clear(); cx.name="caixa"; vs=[v.co for v in cx.data.vertices]; m=Vector(((-.135+.135)/2,sum(c.y for c in vs)/len(vs),min(c.z for c in vs))); cx.data.transform(Matrix.Scale(2.35,4)@Matrix.Translation(-m))
print("CAIXA",[(round(min(v.co[i] for v in cx.data.vertices),2),round(max(v.co[i] for v in cx.data.vertices),2)) for i in range(3)])
L.exporta("dj_armas.glb",cx)
L.textura([("corpo",),("olho","jaqueta"),("cabelo","camisa"),("oculos","calca"),("fone","prato"),("mochila","tenis"),("gola","luva"),("corrente",),("cos","cabo"),("alca",),("bone",)],functools.partial(tinta.pintar,ASP,SUJO,VERT,PANO))
