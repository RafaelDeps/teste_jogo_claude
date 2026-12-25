"""Versao do jogo do Ronin. uso: blender -b pronto.blend -P leve.py [-- semtextura]
grava ../ronin.glb (corpo com chapeu e bainha), ../ronin_armas.glb (espada e lamina, na medida da mao) e as duas texturas"""
import os, sys; P=os.path.dirname(os.path.abspath(__file__))+"/"; sys.path[:0]=[P,P+"../oficina"]
from jogo import *
from tintas import ASP,SUJO,VERT,PANO
import tinta, tintas, penteado, cabelo_novo
tinta.FRESTA.update(tintas.FRESTA); FINO=dict(na=(6,34),nl=(5,36)); pele_=bpy.data.objects["corpo"]; penteado.nao_repinta()
JUBA=penteado.leve(cabelo_novo,pele_,**FINO); BARBA=penteado.leve(cabelo_novo,pele_,cabelo_novo.barba(pele_)[0],**FINO)
C=Corpo(P); O_=[o for o in sc.objects if o.type=='MESH']; de=lambda *n:[o for o in O_ if nome(o) in n]
tapa_furo(pele_,lambda c:.24<=abs(c.x)<.36 and 1.05<c.z<1.26)
# Barba e pontas da faixa balancam.
def fila_de(os_,n,z=None):
    cs=[v.co for o in os_ for v in o.data.vertices]; a,b=max(c.z for c in cs)-.012,min(c.z for c in cs)+.015; r=[]
    for k in range(n): h=a+(b-a)*k/(n-1); q=[c for c in cs if abs(c.z-h)<.02]; r.append(sum(q,Vector())/len(q))
    return r
bv=[v.co for o in de("barba") for v in o.data.vertices]; q_=lambda z:(lambda q:sum(q,Vector())/len(q))([c for c in bv if abs(c.z-z)<.012 and abs(c.x)<.03]); zb=min(c.z for c in bv); BA=[q_(1.592),q_(1.545),q_((1.545+zb)/2),q_(zb+.02)]; C.fila("barba_","cabeca",BA)
TI=sorted([o for o in de("tira") if "faixa" in o.data.materials[0].name and max(v.co.z for v in o.data.vertices)-min(v.co.z for v in o.data.vertices)>.1],key=lambda o:-len(o.name)); PT=[]
for o in TI: PT.append(fila_de([o],4)); C.fila(f"ponta_{len(PT)-1}_","quadril",PT[-1]); o["tira"]=len(PT)-1
GRANDES={g:arvore_de(de(*n)) for g,n in{"quimono":("quimono",),"hakama":("hakama",),"corpo":("corpo",),"chapeu":("chapeu",)}.items()}
JUNTA={"brilho":"olho","cordao_c":"anel","cordao_b":"no_barba","guarda":"espada","punho":"espada","aco":"espada","laco":"ombreira"}
def dono(o):
    n=nome(o); m=centro(o); a=o.get("arma")
    if a=="lamina": return "lamina",True
    if a=="espada" or n in("punho","guarda","aco"): return "espada",True
    if n=="celula": return "bracadeira",True
    if n=="risco": return min(GRANDES,key=lambda h:GRANDES[h].find(m)[2]),False
    if n=="corda":
        z=[v.co.z for v in o.data.vertices]; return ("cinta" if max(z)<1.32 else "cordao"),True
    return JUNTA.get(n,n),True
ALVO={"olho":300,"quimono":5400,"hakama":6600,"debrum":3600,"faixa":2700,"tira":2300,"cinta":1500,"cordao":1300,"bainha":1300,"ombreira":3200,"chapeu":3700,"bracadeira":1900,"atadura":2600,"polaina":1700,"sola":3200,"cabelo":5300,"barba":3200,"anel":300,"no_barba":330,"espada":1200,"lamina":330}
def pesos(g,c):
    k=lado(c)
    if g in("espada","lamina"): return {"mao_d":1}
    if g=="chapeu": return {"peito":1}
    if g in("olho","cabelo","anel"): return {"cabeca":1}
    if g=="bainha": return {"quadril":1}
    if g in("barba","no_barba"): return em_gomos({"cabeca":1},[("barba_",1,na_fila(c,BA),2)],suave(1.600,1.555,c.z)) if abs(c.x)<.05 and c.z<1.6 and c.y<-.10 else {"cabeca":1}
    if g=="corpo": return C.na_mao(c) if abs(c.x)>.38 and c.z<1.05 else C.na_cava(c,C.perto(c))
    if g=="atadura": return C.na_mao(c) if c.z<.99 else C.perto(c)
    if g=="bracadeira": return {"ante_"+k:1}
    if g=="cordao": return sem_braco(C.perto(c)) if c.y>-.02 else norma({"peito":1})
    if g=="ombreira": return norma({"ombro_"+k:.62,"braco_"+k:.38}) if c.z>1.40 else norma({"ombro_"+k:.45,"braco_"+k:.55})
    if g=="quimono": return C.na_cava(c,sem_coxa({q:x for q,x in C.perto(c).items() if q!="cabeca"} or {"peito":1}))
    if g=="debrum":
        if c.z<.60: return pesos("hakama",c)
        if abs(c.x)>.24: return C.na_cava(c,sem_coxa(C.perto(c)))
        return sem_coxa(sem_braco({q:x for q,x in C.perto(c).items() if q!="cabeca"} or {"peito":1}))
    if g in("faixa","cinta"): return sem_coxa(sem_braco(C.perto(c)))
    if g=="hakama":
        w=sem_braco(C.perto(c)); w={("canela_"+q[-1] if q.startswith("pe_") else q):x+(w.get("canela_"+q[-1],0) if q.startswith("pe_") else 0) for q,x in w.items() if not(q.startswith("canela") and "pe_"+q[-1] in w)}
        return sem_coxa(norma(w),max(suave(.98,1.08,c.z),.9*(1-suave(.02,.09,abs(c.x)))*suave(.70,.84,c.z)))
    if g=="polaina": return norma({"canela_"+k:1})
    if g=="sola": t=suave(.10,.19,c.z); return norma({"pe_"+k:1-t,"canela_"+k:t})
    raise SystemExit("sem dono: "+g)
L=Lutador("ronin",P,C,dono,ALVO,pesos,ASP,quinas=("espada","lamina","bainha"))
print("GRUPOS",{g:len(o) for g,o in L.grupos.items()},"SO COR",{g:len(o) for g,o in L.so_cor.items()})
rosto=lambda c:c.z>1.58 and abs(c.x)<.14
def corpo_(b):
    cob=[(arvore_de(L.grupos["cabelo"]),.02,lambda c:c.z>1.80 and c.y>-.06),(arvore_de(L.grupos["quimono"]),.06,lambda c:c.z<1.60 and abs(c.x)<.20),(arvore_de(L.grupos["atadura"]),.012,lambda c:abs(c.x)>.3),(arvore_de(L.grupos["polaina"]),.012,lambda c:c.z<.4)]
    pele_leve(b,[(rosto,4300),(lambda c:not rosto(c) and abs(c.x)>.38,1900),(lambda c:not rosto(c) and abs(c.x)<=.38,1300)],cob)
def tira_(b):
    # Cada ponta segue so a propria fila de ossos.
    decima(b,ALVO["tira"]/tris(b)); limpa_fiapo(b,.0004)
def pesa_tira(c):
    i=min(range(len(PT)),key=lambda i:min((c-p).length for p in PT[i])+.0*i); t=suave(PT[i][0].z+.01,PT[i][0].z-.05,c.z); return em_gomos({"quadril":1},[(f"ponta_{i}_",1,na_fila(c,PT[i]),2)],t)
_p=pesos; L.pesos=lambda g,c:pesa_tira(c) if g=="tira" else _p(g,c)
L.malhas({"corpo":corpo_,"cabelo":lambda b:troca_malha(b,*JUBA),"barba":lambda b:troca_malha(b,*BARBA),"tira":tira_},{"quimono":2,"hakama":2},total=31800,rosto=lambda c:rosto(c) or (abs(c.x)>.20 and c.z>1.02),inteiros=("espada","lamina","cabelo","barba","anel","no_barba"))
L.uvs({"olho":2.0,"quimono":1.1,"hakama":.85,"cabelo":.8,"barba":.9,"chapeu":1.05,"espada":1.5,"lamina":.5,"ombreira":1.0,"atadura":.9,"sola":.7,"polaina":.6},lambda c:(2.8 if c.y<.02 else 1.2) if c.z>1.58 else 1.1)
# ---------- a espada sai antes: na mao ela e uma peca a parte
Q=Matrix([sc["quadro_espada"][i*4:i*4+4] for i in range(4)]); pecas=[]
for n in("espada","lamina"):
    o=L.copia(n); o.vertex_groups.clear()
    for velho in(bpy.data.objects.get(n),):
        if velho and velho!=o: velho.name="densa_"+n
    o.name=n; o.data.name=n
    # No jogo: ponta da lamina para -Z, fio para baixo.
    o.data.transform(Matrix.Scale(1.12,4)@Matrix(((0,1,0,0),(0,0,1,0),(1,0,0,0),(0,0,0,1)))@Q.inverted()); pecas.append(o)
    print("ARMA",n,[(round(min(v.co[i] for v in o.data.vertices),2),round(max(v.co[i] for v in o.data.vertices),2)) for i in range(3)])
L.exporta("ronin_armas.glb",*pecas)
# Boca da bainha a partir do quadril, nas medidas do Godot.
qb=sc["quadro_bainha"]; g_=lambda v:Vector((-v.x,v.z,v.y))*ESCALA; print("BAINHA boca",[round(x,3) for x in g_(Vector(qb[:3])-C.J("quadril"))],"rumo",[round(x/ESCALA,3) for x in g_(Vector(qb[3:]))])
tem=L.baixos; L.baixos=[b for b in tem if b["n"] not in("espada","lamina")]; L.grava(); L.baixos=tem
L.textura([("corpo",),("olho","quimono"),("cabelo","hakama"),("barba","chapeu"),("faixa","bracadeira"),("tira","ombreira"),("debrum",),("cinta","atadura","cordao"),("bainha","polaina","espada"),("sola","lamina"),("anel","no_barba")],functools.partial(tinta.pintar,ASP,SUJO,VERT,PANO))
