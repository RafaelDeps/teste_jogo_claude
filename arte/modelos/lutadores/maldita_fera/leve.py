"""Versao do jogo da fera. uso: blender -b pronto.blend -P leve.py [-- semtextura]
grava ../maldita_fera.glb e as duas texturas"""
import os, sys; P=os.path.dirname(os.path.abspath(__file__))+"/"; sys.path[:0]=[P,P+"../oficina"]
from jogo import *
from tintas import ASP,SUJO,VERT,PANO
import tinta
C=Corpo(P); O_=[o for o in sc.objects if o.type=='MESH']; ZP=C.J("pescoco").z; ZC=C.J("cintura").z
MECHAS=[[Vector(p) for p in q] for q in(((.15,.09,ZP+.10),(.20,.15,ZP-.02),(.21,.18,ZP-.15)),((-.15,.09,ZP+.10),(-.20,.15,ZP-.02),(-.21,.18,ZP-.15)),((0,.16,ZP+.13),(0,.24,ZP+.0),(0,.27,ZP-.15)))]
for i,q in enumerate(MECHAS): C.fila(f"mecha_{i}_","cabeca",q)
q=list(sc["corrente"]); CO=[Vector(q[i:i+3]) for i in range(0,len(q),3)]; C.fila("corrente_","peito",CO[:4]); C.ossos["queixo"]=(Vector(sc["queixo"]),"cabeca")
JUNTA={"fiapo":"calca","tacha":"cinto","argola":"coleira","brasa_olho":"olho_brasa"}
def dono(o): n=nome(o); return JUNTA.get(n,n),n!="fiapo"
ALVO={"caveira":4300,"queixo":1500,"chifre":1500,"dente_c":640,"dente_q":460,"olho_brasa":160,"cabelo":7600,"manto":7400,"pelo_punho":3000,"cinto":700,"coleira":220,"dente":520,"corrente":620,"brasa":2200,"garra":700,"garra_pe":330,"espinho":560}
def pesos(g,c):
    k=lado(c)
    if g in("caveira","chifre","dente_c","olho_brasa"): return {"cabeca":1}
    if g in("queixo","dente_q"): return {"queixo":1}
    if g=="cabelo":
        if c.y<-.02: return {"cabeca":1}
        a=(angulo(c)+180)%360-180; f=suave(110,160,abs(a)); i=0 if a>0 else 1; z=(ZP+.10-c.z)/.125
        return em_gomos({"cabeca":1},[(f"mecha_{i}_",1-f,max(0,z),2),("mecha_2_",f,max(0,z),2)],.9*suave(ZP+.20,ZP+.05,c.z))
    if g=="coleira" or g=="dente": return {"peito":1}
    if g=="corrente": return em_gomos({"peito":1},[("corrente_",1,na_fila(c,CO[:4]),3)],suave(CO[0].z+.004,CO[0].z-.03,c.z))
    if g in("garra","garra_pe"): return C.na_mao(c) if g=="garra" else {"pe_"+k:1}
    if g=="corpo": return C.na_mao(c) if abs(c.x)>.60 and c.z<1.05 else C.na_cava(c,C.perto(c))
    if g in("manto","espinho","pelo_punho"): return C.na_cava(c,{q:x for q,x in C.perto(c).items() if q!="cabeca"} or {"peito":1})
    if g=="brasa": return C.na_cava(c,C.perto(c))
    if g=="calca": return sem_coxa(sem_braco(C.perto(c)),suave(ZC-.16,ZC-.04,c.z))
    if g=="cinto": return sem_coxa(sem_braco(C.perto(Vector((c.x,c.y,max(c.z,ZC-.08))))))
    raise SystemExit("sem dono: "+g)
L=Lutador("maldita_fera",P,C,dono,ALVO,pesos,ASP,quinas=())
print("GRUPOS",{g:len(o) for g,o in L.grupos.items()})
def liso(n,voltas):
    def f(b): m=b.modifiers.new("s","SMOOTH"); m.factor=.5; m.iterations=voltas; ativo(b); bpy.ops.object.modifier_apply(modifier="s"); decima(b,n/tris(b)); limpa_fiapo(b,.0004)
    return f
def corpo_(b):
    cob=[(arvore_de(L.grupos["calca"]),.030,lambda c:abs(c.x)<.42 and c.z<ZC and c.y<.02)]
    m=b.modifiers.new("s","SMOOTH"); m.factor=.5; m.iterations=4; ativo(b); bpy.ops.object.modifier_apply(modifier="s"); pele_leve(b,[(lambda c:True,7600)],cob)
L.malhas({"corpo":corpo_,"calca":liso(1700,6)},total=31800,rosto=lambda c:False,inteiros=("caveira","queixo","dente_c","dente_q","olho_brasa","garra"))
L.uvs({"caveira":1.9,"queixo":1.5,"chifre":1.0,"dente_c":1.0,"dente_q":1.0,"cabelo":.75,"manto":.6,"pelo_punho":.6,"calca":.95,"brasa":.35,"cinto":.8,"garra":1.0,"dente":.9,"corrente":.7},lambda c:1.0)
L.grava()
L.textura([("corpo",),("caveira","calca"),("cabelo","cinto"),("queixo","manto"),("chifre","pelo_punho"),("coleira","garra","espinho"),("dente","corrente","garra_pe"),("dente_c","brasa"),("dente_q",),("olho_brasa",)],functools.partial(tinta.pintar,ASP,SUJO,VERT,PANO),curto=("corpo","caveira","queixo"))
