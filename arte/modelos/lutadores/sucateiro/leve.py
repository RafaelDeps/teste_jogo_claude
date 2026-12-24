"""Versao do jogo do Sucateiro. uso: blender -b pronto.blend -P leve.py [-- semtextura]
grava ../sucateiro.glb (corpo com o ima e a bateria), ../sucateiro_armas.glb (porta, chapa e carro prensado) e as duas texturas"""
import os, sys; P=os.path.dirname(os.path.abspath(__file__))+"/"; sys.path[:0]=[P,P+"../oficina"]
from jogo import *
from tintas import ASP,SUJO,VERT,PANO
import tinta
C=Corpo(P); O_=[o for o in sc.objects if o.type=='MESH']; de=lambda *n:[o for o in O_ if nome(o) in n]
ZC=C.J("cintura").z; ZP=C.J("pescoco").z; TOPO=ZC-.01
aba=Saia(C,[o for o in de("avental") for _ in(0,)],[-46,-24,0,24,46],TOPO,aberta=True)
GRANDES={g:arvore_de(de(*n)) for g,n in{"avental":("avental","bolso"),"calca":("calca",),"bone":("bone","aba"),"luva":("luva",)}.items()}
JUNTA={"brilho":"olho","gola":"regata","joelheira":"calca","argola":"cinto","chavona":"cinto","chaveiro":"cinto","bolso":"avental","chave":"avental","remendo_av":"avental","rebite":"avental","ilhos":"avental","barra_av":"avental","tira_av":"alca","fivela":"alca","punho":"luva","aba":"bone","botao":"bone","emblema":"bone","lapis":"bone","sobrancelha":"cabelo","bigode":"cabelo","tambor":"ima","disco":"ima","sobra":"ima","gaiola":"ima","polo":"bateria","luz":"bateria","corrente":"pneu","presilha":"cabo","solta_retro":"solta_porta"}
def dono(o):
    n=nome(o); m=centro(o)
    if n.startswith("bt_"): return "bota",True
    if n=="risco": return min(GRANDES,key=lambda h:GRANDES[h].find(m)[2]),False
    return JUNTA.get(n,n),n not in("joelheira",)
ALVO={"olho":160,"cabelo":6200,"regata":2300,"calca":5200,"cinto":3600,"avental":5600,"alca":2600,"bota":5600,"luva":3300,"bone":2600,"ima":8200,"bateria":3000,"cabo":2400,"pneu":5200,"solta_porta":1300,"solta_chapa":800,"solta_prensa":1800}
def pesos(g,c):
    k=lado(c)
    if g.startswith("solta") or g=="bateria": return {"peito":1}
    if g in("olho","cabelo","bone"): return {"cabeca":1}
    if g=="ima": return {"ante_d":1}
    if g=="cabo":
        w=C.na_cava(c,sem_coxa(C.perto(c))); q=suave(1.44,1.52,c.z)*suave(-.24,-.15,c.x); w={n:x*(1-q) for n,x in w.items()}; w["peito"]=w.get("peito",0)+q; return norma(w)
    if g=="pneu":
        q=suave(.19,.13,c.x); return norma({"ombro_e":.62*(1-q),"braco_e":.38*(1-q),"peito":q})
    if g=="luva": return C.na_mao(c)
    if g=="corpo": return C.na_mao(c) if c.x>.36 and c.z<1.06 else C.na_cava(c,C.perto(c))
    if g=="alca": return norma({**sem_coxa(sem_braco(C.perto(c))),"peito":1.0})
    if g=="regata": return sem_coxa(sem_braco(C.perto(c)))
    if g=="calca": return sem_coxa(sem_braco(C.perto(c)),suave(.95,1.05,c.z))
    if g=="cinto": return sem_coxa(sem_braco(C.perto(Vector((c.x,c.y,max(c.z,ZC-.05))))))
    if g=="avental": return aba.pesos(c,sem_coxa(sem_braco(C.perto(Vector((c.x,c.y,max(c.z,TOPO-.03)))))),0,.10)
    if g=="bota": t=suave(.12,.21,c.z); return norma({"pe_"+k:1-t,"canela_"+k:t})
    raise SystemExit("sem dono: "+g)
L=Lutador("sucateiro",P,C,dono,ALVO,pesos,ASP,quinas=("ima","bateria","solta_porta","solta_prensa"),soltas=("solta_porta","solta_chapa","solta_prensa"))
print("GRUPOS",{g:len(o) for g,o in L.grupos.items()},"SO COR",{g:len(o) for g,o in L.so_cor.items()})
rosto=lambda c:c.z>1.50 and abs(c.x)<.13
def corpo_(b):
    # A mao esquerda fica dentro da luva.
    bm=bmesh.new(); bm.from_mesh(b.data); a,m=C.J("antebraco.L"),C.J("mao.L"); e=(m-a)/(m-a).length_squared; bmesh.ops.delete(bm,geom=[v for v in bm.verts if v.co.x>.27 and (v.co-a).dot(e)>.82],context='VERTS'); bm.to_mesh(b.data); bm.free()
    cob=[(arvore_de(L.grupos["bone"]),.03,lambda c:c.z>1.72),(arvore_de(L.grupos["regata"]),.03,lambda c:c.z<ZP and abs(c.x)<.24),(arvore_de(L.grupos["bota"],L.grupos["calca"]),.06,lambda c:c.z<ZC)]
    pele_leve(b,[(rosto,4000),(lambda c:not rosto(c),3000)],cob)
L.malhas({"corpo":corpo_},{"avental":1},total=31800,rosto=rosto,inteiros=("solta_porta","solta_chapa","solta_prensa"))
L.uvs({"olho":2.0,"cabelo":.8,"regata":.8,"calca":.75,"cinto":.8,"avental":.95,"alca":.7,"bota":.75,"luva":.9,"bone":1.3,"ima":1.0,"bateria":.9,"cabo":.55,"pneu":.75,"solta_porta":.52,"solta_chapa":.62,"solta_prensa":.42},lambda c:(2.7 if c.y<.02 else 1.0) if c.z>1.50 else 1.0)
L.grava()
# ---------- pecas soltas, com a origem no meio e a frente para a frente do jogo
gira=Matrix.Rotation(math.pi,4,'Z'); pecas=[]
for g,onde,s in(("solta_porta",Vector((20,0,0)),1.0),("solta_chapa",Vector((23,0,0)),1.0),("solta_prensa",Vector((26,0,.5)),1.0)):
    for x in list(bpy.data.objects): x.name=x.name+"_velha" if x.name==g[6:] else x.name
    o=L.copia(g); o.vertex_groups.clear(); o.name=o.data.name=g[6:]; o.data.transform(Matrix.Scale(s,4)@gira@Matrix.Translation(-onde)); pecas.append(o)
    print("ARMA",o.name,[(round(min(v.co[i] for v in o.data.vertices),2),round(max(v.co[i] for v in o.data.vertices),2)) for i in range(3)])
L.exporta("sucateiro_armas.glb",*pecas)
L.textura([("corpo",),("olho","regata"),("cabelo","calca"),("bone","avental"),("ima","bota"),("bateria","luva"),("cabo","cinto"),("pneu",),("alca","solta_porta","solta_chapa","solta_prensa")],functools.partial(tinta.pintar,ASP,SUJO,VERT,PANO))
