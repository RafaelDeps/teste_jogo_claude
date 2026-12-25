"""Proporcao de cada lutador (014), aplicada na saida: a malha leve e os ossos crescem juntos, cada ponto pelos pesos que ja tem.
Por osso: numero (tudo), ou (ao longo do osso, grossura). Tronco: (largura, fundo, altura). `alto` ajusta a altura total."""
import math
from mathutils import Vector, Matrix
MULHER=dict(cabeca=1.14,ombro=(1.0,1.0),braco=(1.0,.98),ante=(1.02,1.10),mao=1.22,peito=(1.0,1.0,.98),cintura=(.90,.94,.98),quadril=(1.0,1.0,1.0),coxa=(1.05,1.02),canela=(1.06,1.03),pe=1.16)
HOMEM=dict(cabeca=1.08,ombro=(1.05,1.05),braco=(1.0,1.06),ante=(1.02,1.18),mao=1.26,peito=(1.08,1.04,1.0),cintura=(.96,.98,.96),quadril=(.98,1.0,.98),coxa=(1.03,1.0),canela=(1.05,1.06),pe=1.18)
PROP={"tinta":dict(MULHER,cabeca=1.09,mao=1.14),"apostador":dict(HOMEM,cabeca=1.06,braco=(1.0,.96),ante=(1.06,1.06),coxa=(1.06,.96),cintura=(.90,.94,1.0)),"elementos":dict(HOMEM,ante=(1.02,1.26),mao=1.32,cintura=(.98,1.0,.95)),"arsenal":dict(MULHER,cabeca=1.09,ante=(1.0,1.20),mao=1.26,braco=(1.0,1.04)),
    "invocadora":dict(MULHER,cabeca=1.09,mao=1.20),"dj":dict(HOMEM,cabeca=1.09,mao=1.24,pe=1.30,coxa=(1.0,.96),ante=(1.0,1.08)),"ronin":dict(HOMEM,cabeca=1.09,cintura=(.94,.98,.96)),"campea":dict(MULHER,cabeca=1.06,ombro=(1.08,1.08),braco=(1.0,1.12),ante=(1.0,1.20),mao=1.24,peito=(1.08,1.04,1.0),pe=1.14),
    "entregadora":dict(MULHER,cabeca=1.16,pe=1.18),"medica":dict(MULHER,cabeca=1.12,mao=1.26),"sucateiro":dict(HOMEM,cabeca=1.10,braco=(1.0,1.14),ante=(1.02,1.26),mao=1.32,peito=(1.10,1.06,1.0),coxa=(.96,1.0),canela=(1.0,1.12),pe=1.26),"capoeirista":dict(HOMEM,cabeca=1.10,coxa=(1.05,1.0),mao=1.24,pe=1.22),"vocalista":dict(HOMEM,cabeca=1.08,mao=1.26,ante=(1.02,1.10),pe=1.14,coxa=(1.03,.98)),"motoqueira":dict(MULHER,cabeca=1.10,ombro=(1.04,1.04),braco=(1.0,1.04),ante=(1.02,1.16),mao=1.24),"maldita":dict(MULHER,cabeca=1.09,mao=1.20),"maldita_fera":{}}
def aplica(quem,O,malha):
    """O: {osso: (ponto, pai)} no espaco do Blender; malha com um grupo por osso. Muda os dois."""
    T=PROP.get(quem) or {}
    if not T: return
    fim={"ombro_":"braco_","braco_":"ante_","ante_":"mao_","mao_":"dedos_","coxa_":"canela_","canela_":"pe_"}; S={}; H={}
    def escala(n):
        p=O[n][0]
        for k in("quadril","cintura","peito","cabeca"):
            if n==k: e=T.get(k,1); e=(e,)*3 if not isinstance(e,tuple) else e; return Matrix.Diagonal(e)
        for k in("ombro_","braco_","ante_","coxa_","canela_","mao_","pe_"):
            if n in(k+"e",k+"d"):
                e=T.get(k[:-1],1)
                if not isinstance(e,tuple): return Matrix.Diagonal((e,)*3)
                a=(O[fim[k]+n[-1]][0]-p).normalized(); g=Matrix.Diagonal((e[1],)*3); return g+Matrix([[a[i]*a[j]*(e[0]-e[1]) for j in range(3)] for i in range(3)])
        return None
    def faz(n):
        if n in H: return
        p,pai=O[n]
        if pai: faz(pai)
        s=escala(n); S[n]=s if s is not None else (S[pai] if pai else Matrix.Identity(3)); H[n]=Vector(p) if not pai else H[pai]+S[pai]@(Vector(p)-Vector(O[pai][0]))
    for n in O: faz(n)
    vs=malha.data.vertices; z0=min(v.co.z for v in vs); z1=max(v.co.z for v in vs); g=[x.name for x in malha.vertex_groups]; V=[]
    for v in vs:
        w=[(g[q.group],q.weight) for q in v.groups]; t=sum(x for _,x in w) or 1; V.append(sum(((H[n]+S[n]@(v.co-Vector(O[n][0])))*(x/t) for n,x in w if n in H),Vector()))
    a0=min(p.z for p in V); k=(z1-z0)/(max(p.z for p in V)-a0)*T.get("alto",1.0); f=lambda p:Vector((p.x*k,p.y*k,(p.z-a0)*k+z0))
    for v,p in zip(vs,V): v.co=f(p)
    for n in O: O[n]=(f(H[n]),O[n][1])
    print("PROPORCAO",quem,"altura vezes",round(k,3))
