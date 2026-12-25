"""Cabeca nova da Medica (014): rosto fino e palido, olheira funda, um olho de cada cor; cabelo chanel torto com uma mecha branca."""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[A_+"/../oficina"]
from cabeca import *; from blocos import *; import random
def cara():
    PELE="#dba888"; cores({"pele":PELE,"olho":"#ffffff","cabelo":"#17131a"})
    c=Cabeca(homem=.14,tam=.865,largo=.88,cranio_z=.84,baixo=1.07,queixada=.90,queixo=.72,queixo_y=.003,maca=.010,bochecha=.014,olho=.92,abre=.84,inclina=8,palpebra=16,baixa=1,saco=.002,nariz=.92,nariz_l=.78,ponte=.007,nariz_z=-.003,
        boca=1.16,labio=.70,canto_e=.0040,canto_d=-.0005,orelha=.60,pescoco=.90)
    ROX=linear("#7a4a66"); VI=linear("#8a5a50")
    def extra(q,cor):
        x,y,z=q; ax=abs(x); f=suave(-.02,-.045,y); d=math.hypot((ax-.044)/.030,(z+.020)/.013); cor=mistura(cor,ROX,.50*suave(1,.25,d)*f); d=math.hypot((ax-.050)/.032,(z-.016)/.016); cor=mistura(cor,ROX,.50*suave(1,.3,d)*f)
        t=(-.052-z)/.024; return mistura(cor,VI,.40*suave(.0024,.0007,abs(ax-.030-.010*suave(0,1,t)))*suave(0,.25,t)*suave(1.05,.7,t)*f)
    c.pinta(PELE,labio="#a03a50",olheira=.5,extra=extra); O=[c.olho(0,iris=("#4a2a14","#b87a36"),pupila=.36),c.olho(1,iris=("#0c6a50","#5affc0"),pupila=.30)]
    for i in(0,1): c.cilios(i,cor="#1c1420",grosso=.0042,asa=.007,sobe=.005)
    c.sobrancelha(0,"#241c28",dentro=(.013,.021),pico=(.046,.040),fora=(.069,.030),grosso=.0080); c.sobrancelha(1,"#241c28",dentro=(.013,.017),pico=(.046,.031),fora=(.069,.023),grosso=.0080)
    k=Cranio(c); T=c.F["tam"]; v=lambda x,y,z:Vector((x,y,z))*T; ESC=("#110d1a","#322845","#7468a0"); b=Blocos(c.ar,k.C,ESC); w=Blocos(c.ar,k.C,("#8f88a0","#ece8f0","#ffffff"))
    b.casco([[k.p(az,el,.012) for el in range(88,46,-8)] for az in range(-60,62,8)]); b.casco([[k.p(az,el,.012+.012*suave(30,0,el)) for el in range(88,-30,-10)] for az in range(58,304,8)])
    # Chanel: placas que caem retas da risca (a direita do meio) e fecham para dentro na altura do queixo; mais comprido na frente.
    RX=-14
    def placa_(q,az,la,comp,al=.022):
        a=math.radians(az); d=Vector((math.sin(a),-math.cos(a),0)); u=k.p(az,26,al); m=k.p(az,2,al+.004); q.faz([k.p(RX if abs(az)<120 else 180,80,.004),k.p(az*.9 if abs(az)<120 else az,58,al*.85),u,m+d*.004,m+d*.004+v(0,0,-comp*.55),m-d*.012+v(0,0,-comp)],la,.013,cheia=.78,raiz=.45,luz=(.36,.10),corta=.35,n=24,tom=.05*(int(abs(az))//20%2))
    for az in(62,84,106,128,150,172,194,216,238,260): placa_(b,az,.026,.098-.030*suave(80,170,az if az<180 else 360-az))
    for az,L in((44,.128),(30,.118)): placa_(b,az+14,.021,L,.024)
    # Lado direito: a mecha branca inteira na frente.
    for az,L in((-62,.120),(-48,.132)): placa_(w,az,.021,L,.025)
    w.faz([k.p(RX,76,.006),k.p(-24,56,.022),v(-.062,-.104,.060),v(-.090,-.088,.014),v(-.094,-.078,-.030)],.014,.009,cheia=.5,folga=.006,luz=(.3,.12))
    b.faz([k.p(RX,76,.006),k.p(8,56,.022),v(.052,-.108,.066),v(.086,-.090,.030),v(.094,-.080,-.01)],.016,.010,cheia=.5,folga=.006,luz=(.35,.12))
    return c,O,[b.junta("cabelo"),w.junta("cabelo")]
def arruma():
    from estilo import aperta; aperta(("faixa",),.93,.80,-.138-.027)
if __name__=="__main__":
    from estilo import principal
    principal(A_,cara,depois=arruma,tira=(("risco","costura"),"fio_solto","brinco"),pescoco=1.578,emenda=.030,liso={"*":15,"jaleco":25,"aba":25,"blusa":20,"calca":25,"bota":15,"luva":20,"corpo":25,"lapela":8},plano={"jaleco":8,"aba":8,"blusa":5,"calca":8,"bota":6,"luva":6},pele_corpo="#dba888",
        cores_novas={"jaleco":"#efe8d6","forro":"#2f8f78","blusa":"#7d2350","calca":"#383350","borracha":"#12b07c","borracha2":"#0c7a5c","bota":"#322b3e","couro":"#7a4630","latao":"#e0a94c","mascara":"#8fdccc","bolsa":"#d8f4e6","ferro":"#b4b6c2"})
