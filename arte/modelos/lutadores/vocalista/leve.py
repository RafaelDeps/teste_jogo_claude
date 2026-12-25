"""Versao do jogo do Vocalista. uso: blender -b novo.blend -P leve.py [-- semtextura]
grava ../vocalista.glb e as duas texturas. O pedestal sai do pedestal.py."""
import os, sys; P=os.path.dirname(os.path.abspath(__file__))+"/"; sys.path[:0]=[P,P+"../oficina"]
from jogo import *
from tintas import ASP,SUJO,VERT,PANO
import tinta
C=Corpo(P); O_=[o for o in sc.objects if o.type=='MESH']; de=lambda *n:[o for o in O_ if nome(o) in n]
ZC=C.J("cintura").z; TOPO=ZC-.02; K=C.J("canela.L").z
for o in de("aba"):
    # O corte da fenda deixa um fiapo que desce ate o chao no meio das pernas.
    bm=bmesh.new(); bm.from_mesh(o.data); f=[v for v in bm.verts if math.hypot(v.co.x,v.co.y)<.075]; print("FIAPO",len(f),"de",len(bm.verts)); bmesh.ops.delete(bm,geom=f,context='VERTS'); bm.to_mesh(o.data); bm.free()
aba=Saia(C,de("aba"),[56,86,118,150,174,186,210,242,274,304],TOPO,aberta=True)
MECHAS=[[Vector(p) for p in q] for q in(((.108,-.100,1.670),(.120,-.150,1.545),(.110,-.165,1.410)),((-.108,-.100,1.670),(-.120,-.150,1.545),(-.110,-.165,1.410)),((.115,.110,1.690),(.135,.130,1.530),(.130,.140,1.360)),((-.115,.110,1.690),(-.135,.130,1.530),(-.130,.140,1.360)),((0,.170,1.690),(0,.195,1.510),(0,.200,1.310)))]
for i,q in enumerate(MECHAS): C.fila(f"mecha_{i}_","cabeca",q)
JUNTA={"brilho":"olho","mecha_b":"cabelo","espeto":"ombreira","espeto_g":"gola","espeto_b":"bracelete","espeto_p":"bota","debrum":"casaco","tacha":"tacha","fivela":"cinto","cinto2":"cinto","corrente_c":"cinto","tira_l":"calca","ilhos":"calca","cadarco":"calca","cano":"bota","sola":"bota","tira_b":"bota","fivela_b":"bota","gorjal_luz":"gorjal","cos":"cos"}
def dono(o):
    n=nome(o)
    if n=="brilho": return "olho",False
    if n=="tacha": z=centro(o).z; return ("cinto" if z<ZC-.04 else "cos" if z<ZC+.025 else "casaco"),True
    if n=="ilhos": return "calca",False
    return JUNTA.get(n,"bota" if n.startswith("bota") else n),True
ALVO={"olho":160,"cabelo":6600,"sobrancelha":260,"casaco":2700,"aba":2700,"gola":1500,"cos":900,"calca":2600,"cinto":1900,"ombreira":2700,"bracelete":2300,"luva":600,"bota":4300,"gorjal":1700}
FRENTE,LADO,TRAS=62,122,180
def pesos(g,c):
    k=lado(c); outro="_"+("d" if k=="e" else "e"); q=pesos_(g,c); return norma({n:v for n,v in q.items() if abs(c.x)<.05 or not n.endswith(outro)} or q)
def pesos_(g,c):
    k=lado(c)
    if g in("olho","sobrancelha"): return {"cabeca":1}
    if g=="cabelo":
        if abs(c.x)<.055 and c.y<-.05: return {"cabeca":1}
        a=(angulo(c)+180)%360-180; e=0 if a>0 else 1; a=abs(a); f=suave(98,72,a); t=suave(135,168,a); z=(1.690-c.z)/.150
        return em_gomos({"cabeca":1},[(f"mecha_{e}_",f,max(0,z),2),(f"mecha_{2+e}_",(1-f)*(1-t),max(0,z),2),("mecha_4_",(1-f)*t,max(0,z),2)],.92*suave(1.745,1.62,c.z))
    if g=="corpo": return C.na_mao(c) if abs(c.x)>.42 and c.z<1.14 else C.na_cava(c,C.perto(c))
    if g in("bracelete","luva"): return C.na_mao(c)
    if g=="ombreira": return {"ombro_"+k:.55,"braco_"+k:.45}
    if g=="gorjal": return {"peito":.45,"cabeca":.55}
    if g=="gola": return {"peito":1}
    if g=="calca": return sem_coxa(sem_braco(C.perto(c)),suave(1.05,1.15,c.z))
    if g=="cinto": return sem_coxa(sem_braco(C.perto(Vector((c.x,c.y,max(c.z,1.13))))))
    if g=="casaco": w=sem_coxa(C.perto(c)); return C.na_cava(c,sem_braco(w) if abs(c.x)<.17 or c.z<1.40 else w)
    if g=="cos": return sem_coxa(sem_braco(C.perto(Vector((c.x,c.y,ZC)))))
    if g=="aba": return aba.pesos(c,sem_coxa(sem_braco(C.perto(Vector((c.x,c.y,max(c.z,TOPO-.02)))))),0)
    if g=="bota": t=suave(.13,.23,c.z); return norma({"pe_"+k:1-t,"canela_"+k:t})
    raise SystemExit("sem dono: "+g)
L=Lutador("vocalista",P,C,dono,ALVO,pesos,ASP,quinas=())
print("GRUPOS",{g:len(o) for g,o in L.grupos.items()},"SO COR",{g:len(o) for g,o in L.so_cor.items()})
rosto=lambda c:c.z>1.70 and abs(c.x)<.13
def corpo_(b):
    a=lambda *n:arvore_de([o for g in n for o in L.grupos[g]])
    cob=[(a("casaco"),.05,lambda c:c.z<1.64),(a("calca"),.02,lambda c:c.z<1.12),(a("bota"),.05,lambda c:c.z<.45),(a("cabelo"),.02,lambda c:c.z>1.91),(a("bracelete"),.018,lambda c:abs(c.x)>.33),(a("gorjal"),.02,lambda c:1.655<c.z<1.69)]
    pele_leve(b,[(rosto,4200),(lambda c:not rosto(c),3600)],cob)
def liso(n):
    """A malha leve segue o vulto do pano; a dobra miuda fica na textura."""
    def f(b): m=b.modifiers.new("s","SMOOTH"); m.factor=.5; m.iterations=6; ativo(b); bpy.ops.object.modifier_apply(modifier="s"); decima(b,n/tris(b)); limpa_fiapo(b,.0004)
    return f
L.malhas({"corpo":corpo_,"aba":liso(2300)},{"casaco":1},total=28800,rosto=rosto)
L.uvs({"olho":2.4,"casaco":1.0,"aba":.85,"gola":.8,"cos":.9,"calca":.75,"cabelo":.70,"cinto":1.0,"ombreira":.95,"bracelete":.75,"luva":.9,"bota":.75,"gorjal":1.3},lambda c:(2.5 if c.y<.02 else 1.2) if c.z>1.70 else (1.5 if c.y<-.02 and 1.35<c.z<1.56 and abs(c.x)<.15 else 1.0))
L.grava()
L.textura([("corpo",),("olho","casaco"),("cabelo","calca"),("aba","gola"),("cos","ombreira"),("bracelete","bota"),("luva","cinto"),("gorjal","sobrancelha")],functools.partial(tinta.pintar,ASP,SUJO,VERT,PANO))
