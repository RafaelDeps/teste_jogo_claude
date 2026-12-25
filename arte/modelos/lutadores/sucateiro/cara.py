"""Cabeca nova do Sucateiro (014): cara larga e bonachona, narigao vermelho, olho miudo e bigode de morsa por baixo do bone."""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[A_+"/../oficina"]
from cabeca import *; from blocos import *; import random
def cara():
    PELE="#dc9c74"; cores({"pele":PELE,"olho":"#ffffff","cabelo":"#7a706a"})
    c=Cabeca(homem=1.0,tam=.92,largo=1.06,cranio_z=.70,testa=-.006,queixada=1.12,queixo=1.12,papada=.016,maca=.008,bochecha=-.010,sobrolho=.008,olho=.74,abre=.86,inclina=-3,palpebra=12,baixa=2,saco=.006,nariz=1.22,nariz_l=1.22,asa=1.10,ponte=.003,arrebita=.004,
        boca=1.10,labio=.8,canto_e=.004,canto_d=.004,orelha=.74,pescoco=1.20)
    VERM=linear("#cf5a44"); BAR=linear("#8c7f7c"); GR=linear("#3a3036")
    def extra(q,cor):
        x,y,z=q; ax=abs(x); f=suave(-.02,-.045,y); d=math.hypot(ax/.026,(z+.044)/.022); cor=mistura(cor,VERM,.60*suave(1,.3,d)*suave(-.07,-.085,y)); d=math.hypot((ax-.062)/.026,(z+.034)/.018); cor=mistura(cor,VERM,.35*suave(1,.2,d)*f)
        # Barba por fazer: mancha lisa, sem pelinho.
        g=suave(-.052,-.074,z-.35*max(0,ax-.05))*suave(.10,.085,ax)*suave(.01,-.02,y)*suave(-.165,-.140,z); cor=mistura(cor,BAR,.42*g)
        for d in(-.4,.05): t=(ax-.072)/.020; cor=mistura(cor,tuple(c_*.6 for c_ in cor),.5*suave(.0018,.0005,abs(z-d*(ax-.068)))*suave(0,.25,t)*suave(1,.5,t))
        t=(x-.050)/.032; b=suave(.0055,.0030,abs(z+.050+.3*(x-.066)))*suave(0,.15,t)*suave(1,.6,t)*f; return mistura(cor,GR,.55*b)
    c.pinta(PELE,labio="#b0604c",olheira=.45,extra=extra); O=[]
    for i in(0,1): O.append(c.olho(i,iris=("#2c5a6c","#8fd0d8"),pupila=.36)); c.cilios(i,cor="#4a3a38",grosso=.0030,asa=0,baixo=0)
    for i in(0,1): c.sobrancelha(i,"#6a6068",dentro=(.012,.020),pico=(.046,.034),fora=(.076,.018),grosso=.0165,fundo=.0090,claro="#c4bcc0")
    k=Cranio(c); T=c.F["tam"]; v=lambda x,y,z:Vector((x,y,z))*T; TONS=("#4a424e","#988e96","#e4dede"); b=Blocos(c.ar,k.C,TONS)
    b.casco([[k.p(az,el,.006) for el in range(14,-34,-6)] for az in range(80,284,8)])
    for i,az in enumerate(range(80,286,12)): b.faz([k.p(az,12,.004),k.p(az,2,.014),k.p(az,-12,.017),k.p(az,-24,.015)+v(0,.008,-.010)],.0165,.011,cheia=.5,raiz=.5,luz=(.40,.18),tom=.07*(i%2),n=14)
    # Costeletas largas.
    for s in(1,-1): b.faz([k.p(s*82,8,.003),v(s*.099,-.026,-.008),v(s*.100,-.030,-.036),v(s*.092,-.038,-.062)],.015,.009,cheia=.6,folga=.003,luz=(.4,.2))
    cab=b.junta("cabelo"); m=Blocos(c.ar,v(0,-.02,-.05),TONS); L1,L2,L3=c.lab
    # Bigode: tres mechas por lado, a de fora vira para cima.
    for s in(1,-1):
        m.faz([v(s*.002,-.108,L1+.016),v(s*.026,-.112,L1+.010),v(s*.058,-.092,L2-.004),v(s*.084,-.070,L2-.006),v(s*.106,-.060,L2+.016)],.019,.014,cheia=.45,folga=.003,luz=(.32,.16))
        m.faz([v(s*.002,-.110,L1+.010),v(s*.024,-.113,L1-.004),v(s*.050,-.095,L2-.018),v(s*.068,-.078,L3-.012)],.016,.012,cheia=.45,folga=.003,luz=(.32,.16),tom=.07)
        m.faz([v(s*.002,-.110,L1+.004),v(s*.014,-.112,L1-.012),v(s*.028,-.102,L2-.022),v(s*.036,-.092,L3-.012)],.013,.010,cheia=.45,folga=.003,luz=(.32,.16))
    return c,O,[cab,m.junta("cabelo")]
def arruma():
    from estilo import encosta; encosta(("bone",),.004); encosta(("emblema",),.009)
if __name__=="__main__":
    from estilo import principal
    principal(A_,cara,depois=arruma,tira=("bigode",("risco","costura")),pescoco=1.480,emenda=.050,garganta=.095,raio=.22,liso={"*":15,"calca":40,"regata":35,"avental":25,"luva":25,"corpo":30,"bt_bota":8},plano={"calca":10,"regata":8,"avental":10,"luva":8,"corpo":8,"bt_bota":4},pele_corpo="#dc9c74",
        cores_novas={"regata":"#e6d8b8","calca":"#7a5a40","remendo":"#4f7486","borracha":"#3a3a4c","borracha2":"#4c4c62","couro":"#6e4430","couro2":"#9a6238","cobre":"#e07a3a","laranja":"#ff8a1c","bone":"#f4e6bc","tela":"#33303c","creme":"#f4e6c4","vermelho":"#d23222","pneu":"#33323e","lataria":"#3fa0a6","ferro":"#aca8ac","ferro2":"#6c6870","plastico":"#33323e"})
