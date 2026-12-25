"""Cabeca nova da Maldita (014): rosto fino, olho amarelo de fera em maquiagem borrada; cabelo loiro de raiz escura, baguncado e pontudo."""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[A_+"/../oficina"]
from cabeca import *; from blocos import *; import random
def cara():
    PELE="#e6bda4"; cores({"pele":PELE,"olho":"#ffffff","cabelo":"#d9bd86"})
    c=Cabeca(homem=.04,tam=.865,largo=.89,cranio_z=.84,baixo=1.02,queixada=.91,queixo=.70,maca=.010,bochecha=.012,sobrolho=.002,olho=1.00,abre=.90,inclina=11,palpebra=14,baixa=1,nariz=.80,nariz_l=.76,ponte=.005,arrebita=.002,
        boca=1.22,labio=.84,canto_e=.0015,canto_d=.0060,orelha=.60,pescoco=1.0)
    PR=linear("#2a1420"); VI=linear("#7a1f38"); CI=linear("#b86a62")
    def extra(q,cor):
        x,y,z=q; ax=abs(x); f=suave(-.02,-.045,y); d=math.hypot((ax-.050)/.038,(z-.004)/.026); cor=mistura(cor,VI,.60*suave(1,.35,d)*f); d=math.hypot((ax-.050)/.031,(z-.002)/.019); cor=mistura(cor,PR,.80*suave(1,.55,d)*f)
        # Maquiagem que escorreu: tres filetes por olho.
        for x0,L in((.036,.030),(.047,.044),(.058,.026)): t=(-.010-z)/L; cor=mistura(cor,PR,.72*suave(.0024*(1-.6*t),.0008,abs(ax-x0-.0015*math.sin(z*260+x0*900)))*suave(-.1,.05,t)*suave(1,.75,t)*f)
        t=(x+.070)/.030; b=suave(.0024,.0010,abs(z+.052-.35*(x+.055)))*suave(0,.2,t)*suave(1,.8,t)*f; return mistura(cor,CI,.8*b)
    c.pinta(PELE,labio="#8c2438",olheira=.4,extra=extra); O=[]
    for i in(0,1): O.append(c.olho(i,iris=("#a03a08","#ffc23a"),pupila=.24)); c.cilios(i,cor="#160c14",grosso=.0052,asa=.010,sobe=.008)
    c.sobrancelha(0,"#4a3226",dentro=(.012,.013),pico=(.046,.034),fora=(.068,.028),grosso=.0088); c.sobrancelha(1,"#4a3226",dentro=(.012,.015),pico=(.046,.039),fora=(.068,.032),grosso=.0088)
    k=Cranio(c); T=c.F["tam"]; v=lambda x,y,z:Vector((x,y,z))*T; random.seed(6); b=Blocos(c.ar,k.C,("#4a2c22","#d8a850","#fff0b4")); r=Blocos(c.ar,k.C,("#1c0f12","#4e2f28","#8a5c3c"))
    r.casco([[k.p(az,el,.008) for el in range(88,48,-8)] for az in range(-60,62,8)]); r.casco([[k.p(az,el,.010) for el in range(88,-36,-10)] for az in range(56,306,8)])
    # Camada de baixo comprida; por cima, mechas mais curtas de raiz escura que abrem para fora.
    for j,az in enumerate(range(60,302,16)):
        a=math.radians(az); d=Vector((math.sin(a),-math.cos(a),0)); L=random.uniform(.140,.205); ab=random.uniform(.004,.028); u=k.p(az,26,.018); m=k.p(az,0,.020); b.faz([k.p(az,70,.006),k.p(az,50,.018),u,m,m+d*ab*.3+v(0,0,-L*.55),m+d*ab+v(random.uniform(-.012,.012),0,-L)],.0235,.012,cheia=.45,raiz=.5,luz=(random.uniform(.35,.5),.14),tom=random.uniform(-.14,.10),n=22)
    for j,az in enumerate(range(68,296,21)):
        a=math.radians(az); d=Vector((math.sin(a),-math.cos(a),0)); L=random.uniform(.030,.075); u=k.p(az,32,.034); m=k.p(az,8,.036); (r if j%4==2 else b).faz([k.p(az,80,.008),k.p(az,58,.030),u,m+d*.010+v(0,0,-L*.4),m+d*.030+v(0,0,-L)],.0215,.012,cheia=.35,raiz=.55,luz=(random.uniform(.35,.55),.14),tom=random.uniform(-.12,.12))
    # Raiz: tampa escura riscada no meio, com pontas soltas.
    for az in(-150,-112,-76,-42,-14,16,46,80,116,152,180): r.faz([k.p(az*.3,86,.006),k.p(az*.8,74,.022),k.p(az,56,.034),k.p(az*1.02,36,.034)],.021,.010,cheia=.35,raiz=.6,luz=(.4,.2),tom=random.uniform(-.1,.15),n=14)
    # Franja aberta: cai pelos lados do rosto, uma mecha cruza a testa.
    for s,x1,x2,L in((1,.074,.090,.105),(1,.090,.104,.150),(-1,.070,.088,.120),(-1,.088,.104,.160)): b.faz([k.p(s*10,74,.010),k.p(s*30,56,.030),v(s*x1,-.104,.050),v(s*x2,-.090,-.010),v(s*(x2-.004),-.078,-.06),v(s*(x2-.012),-.080,-L)],.0165,.010,cheia=.40,folga=.008,luz=(.42,.15),tom=random.uniform(-.1,.1))
    b.faz([k.p(-8,72,.012),k.p(-14,58,.030),v(-.030,-.120,.066),v(-.044,-.116,.020),v(-.052,-.108,-.012)],.0105,.008,cheia=.35,folga=.010,luz=(.42,.16))
    return c,O,[b.junta("cabelo"),r.junta("cabelo")]
def arruma():
    from estilo import aperta; aperta(("coleira","dente","argola"),.93,.93,-.07)
if __name__=="__main__":
    from estilo import principal
    principal(A_,cara,depois=arruma,tira=("fio_solto",("risco","linha")),pescoco=1.518,emenda=.045,garganta=.095,liso={"*":12,"calca":35,"casaco":15,"regata":25,"corpo":30,"gola":0,"aba":10},plano={"calca":8,"casaco":6,"regata":5,"aba":6},pele_corpo="#e6bda4",
        cores_novas={"casaco":"#8c1c3c","pelo":"#a82848","forro":"#e0b05a","regata":"#2a2434","calca":"#454a74","linha":"#d8d4e8","couro":"#2e2634","couro2":"#94603a","ferro":"#b4b0b8","osso":"#f4e6c4","faixa":"#e4d4b8","unha":"#6a1428","cadarco":"#d6203c"})
