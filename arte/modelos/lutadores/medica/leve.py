"""Versao do jogo da Medica. uso: blender -b pronto.blend -P leve.py [-- semtextura]
grava ../medica.glb (corpo com o suporte de soro), ../medica_armas.glb (seringa e frasco soltos, que ela joga) e as duas texturas"""
import os, sys; P=os.path.dirname(os.path.abspath(__file__))+"/"; sys.path[:0]=[P,P+"../oficina"]
from jogo import *
from tintas import ASP,SUJO,VERT,PANO
import tinta
C=Corpo(P); O_=[o for o in sc.objects if o.type=='MESH']; de=lambda *n:[o for o in O_ if nome(o) in n]
ZC=C.J("cintura").z; ZP=C.J("pescoco").z; TOPO=ZC+.005
aba=Saia(C,de("aba"),[28,58,92,126,160,200,234,268,302,332],TOPO,aberta=True)
q=list(sc["bolsas"]); BO=[Vector(q[i:i+3]) for i in range(0,12,3)]; FE=[BO[0],BO[0].lerp(BO[1],.5),BO[1]]; FD=[BO[2],BO[2].lerp(BO[3],.5),BO[3]]
C.fila("soroe_","peito",FE); C.fila("sorod_","peito",FD)
GRANDES={g:arvore_de(de(*n)) for g,n in{"jaleco":("jaleco","lapela"),"aba":("aba",)}.items()}
JUNTA={"brilho":"olho","fio_solto":"cabelo","sobrancelha":"cabelo","punho":"jaleco","lapela":"jaleco","cracha":"jaleco","bolso":"aba","tesoura":"aba","termometro":"aba","fivela":"cinto","bolsinha":"cinto","gaze":"cinto","cano":"bota","sola":"bota","biqueira":"bota","tira":"bota","boca":"luva","cilindro":"suporte","janela":"suporte","cinta":"suporte","manometro":"suporte","haste":"suporte","alca_bolsa":"bolsa","etiqueta":"bolsa","bico":"bolsa","ampola":"injetor","agulha":"injetor","tira_injetor":"injetor","seringa":"bandoleira","laco":"bandoleira","elastico":"mascara","faixa":"espelho","espelho_vidro":"espelho","brinco":"espelho"}
RASOS=("cracha","etiqueta","cinta")
def dono(o):
    n=nome(o); m=centro(o)
    if n=="risco": return min(GRANDES,key=lambda h:GRANDES[h].find(m)[2]),False
    return JUNTA.get(n,n),n not in RASOS
ALVO={"olho":160,"cabelo":5000,"blusa":1300,"calca":1700,"jaleco":8600,"aba":6400,"cinto":2300,"bota":4600,"luva":4200,"suporte":3900,"bolsa":3400,"tubinho":1000,"mangueira":1500,"injetor":3000,"bandoleira":4900,"alca":700,"mascara":1300,"espelho":1800,"solta_seringa":900,"solta_frasco":1000}
def pesos(g,c):
    k=lado(c)
    if g.startswith("solta"): return {"peito":1}
    if g in("suporte",): return {"peito":1}
    if g=="bolsa" or g=="tubinho":
        n,F=("soroe_",FE) if c.x>-.03 else ("sorod_",FD); s=suave(F[0].z+.004,F[0].z-.012,c.z)
        if g=="tubinho": s*=suave(F[2].z-.14,F[2].z-.005,c.z)
        return em_gomos({"peito":1},[(n,1,na_fila(c,F),2)],s)
    if g in("olho","cabelo","espelho"): return {"cabeca":1}
    if g=="mascara": return {"cabeca":1}
    if g=="corpo": return C.na_mao(c) if abs(c.x)>.36 and c.z<1.06 else C.na_cava(c,C.perto(c))
    if g=="luva": return C.na_mao(c)
    if g=="injetor": return {"ante_d":1}
    if g=="mangueira": return C.na_cava(c,sem_coxa(C.perto(c)))
    if g=="alca": return C.na_cava(c,norma({**sem_coxa(sem_braco(C.perto(c))),"peito":1.0}))
    if g=="bandoleira": return norma({**sem_coxa(sem_braco(C.perto(c))),"peito":.6}) if c.z<1.42 else {"peito":1}
    if g=="blusa": return sem_coxa(sem_braco(C.perto(c)))
    if g=="jaleco":
        if c.z>ZP-.03 and abs(c.x)<.15: return {"peito":1}
        return C.na_cava(c,sem_coxa({q:x for q,x in C.perto(c).items() if q!="cabeca"} or {"peito":1}))
    if g=="calca": return sem_coxa(sem_braco(C.perto(c)),suave(1.00,1.10,c.z))
    if g=="cinto": return sem_coxa(sem_braco(C.perto(Vector((c.x,c.y,max(c.z,ZC-.01))))))
    if g=="aba": return aba.pesos(c,sem_coxa(sem_braco(C.perto(Vector((c.x,c.y,max(c.z,TOPO-.02)))))),0)
    if g=="bota": t=suave(.10,.19,c.z); return norma({"pe_"+k:1-t,"canela_"+k:t})
    raise SystemExit("sem dono: "+g)
L=Lutador("medica",P,C,dono,ALVO,pesos,ASP,quinas=("suporte","injetor"),soltas=("solta_seringa","solta_frasco"))
print("GRUPOS",{g:len(o) for g,o in L.grupos.items()},"SO COR",{g:len(o) for g,o in L.so_cor.items()})
rosto=lambda c:c.z>1.60 and abs(c.x)<.13
def corpo_(b):
    # A mao inteira fica dentro da luva.
    bm=bmesh.new(); bm.from_mesh(b.data); q=[]
    for l in "LR":
        a,m=C.J("antebraco."+l),C.J("mao."+l); e=(m-a)/(m-a).length_squared; q+=[v for v in bm.verts if v.co.x*a.x>0 and abs(v.co.x)>.27 and (v.co-a).dot(e)>.44]
    bmesh.ops.delete(bm,geom=q,context='VERTS'); bm.to_mesh(b.data); bm.free()
    cob=[(arvore_de(L.grupos["cabelo"]),.025,lambda c:c.z>1.80 or(c.y>.03 and c.z>1.66)),(arvore_de(L.grupos["blusa"]),.03,lambda c:c.z<1.56 and abs(c.x)<.2),(arvore_de(L.grupos["jaleco"]),.07,lambda c:abs(c.x)>.12 and c.z<1.58),(arvore_de(L.grupos["luva"]),.02,lambda c:abs(c.x)>.30 and c.z<1.12)]
    pele_leve(b,[(rosto,4000),(lambda c:not rosto(c),1300)],cob)
L.malhas({"corpo":corpo_},{"jaleco":2},total=31800,rosto=rosto,inteiros=("solta_seringa","solta_frasco"))
L.uvs({"olho":2.0,"jaleco":1.05,"aba":1.0,"blusa":.8,"calca":.6,"cabelo":.8,"cinto":.9,"bota":.8,"luva":.9,"suporte":1.0,"bolsa":1.3,"tubinho":.5,"mangueira":.6,"injetor":1.1,"bandoleira":1.0,"alca":.7,"mascara":1.4,"espelho":1.3,"solta_seringa":1.2,"solta_frasco":1.2},lambda c:(2.7 if c.y<.02 else 1.0) if c.z>1.60 else 1.0)
L.grava()
# ---------- pecas soltas, com a origem no meio; a seringa aponta para a frente do jogo
gira=Matrix.Rotation(math.pi,4,'Z'); pecas=[]
for g,onde,s in(("solta_seringa",Vector((3,0,0)),2.2),("solta_frasco",Vector((4,0,0)),1.25)):
    for x in list(bpy.data.objects): x.name=x.name+"_velha" if x.name==g[6:] else x.name
    o=L.copia(g); o.vertex_groups.clear(); o.name=o.data.name=g[6:]; R=gira@(Matrix.Rotation(math.radians(90),4,'X') if "seringa" in g else Matrix()); o.data.transform(Matrix.Scale(s,4)@R@Matrix.Translation(-onde)); pecas.append(o)
    print("ARMA",o.name,[(round(min(v.co[i] for v in o.data.vertices),2),round(max(v.co[i] for v in o.data.vertices),2)) for i in range(3)])
L.exporta("medica_armas.glb",*pecas)
L.textura([("corpo",),("olho","jaleco"),("cabelo","aba"),("suporte","blusa"),("bolsa","calca"),("bandoleira","bota"),("espelho","luva","cinto"),("mascara","alca","injetor"),("tubinho","mangueira","solta_seringa","solta_frasco")],functools.partial(tinta.pintar,ASP,SUJO,VERT,PANO))
