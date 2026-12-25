"""Cabeca nova da Arsenal (014): rosto cheio e risonho, nariz curto, sardas e graxa; cachos grandes por baixo da mascara de solda."""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[A_+"/../oficina"]
from cabeca import *; from blocos import *; import random
def cara():
    PELE="#cf9168"; cores({"pele":PELE,"olho":"#ffffff","cabelo":"#4a2616"})
    c=Cabeca(homem=.06,tam=.88,largo=.97,cranio_z=.84,queixada=.99,queixo=.82,maca=.006,bochecha=-.003,olho=1.02,abre=1.02,inclina=5,palpebra=6,baixo=.98,nariz=.80,nariz_l=.92,arrebita=.005,asa=.92,
        boca=1.38,labio=.72,canto_e=.0075,canto_d=.0040,orelha=.62,pescoco=1.0)
    SARDA=linear("#8f4f30"); GRAXA=linear("#2e2430"); random.seed(5); SA=[(random.gauss(0,.036),random.gauss(-.028,.009),random.uniform(.0011,.0019)) for _ in range(46)]
    def extra(q,cor):
        x,y,z=q
        if y<-.03:
            for a,b,r in SA:
                d=math.hypot(x-a,z-b)
                if d<r*1.4: cor=mistura(cor,SARDA,.55*suave(r*1.4,r*.6,d))
            # Graxa passada com as costas da mao na maca direita.
            t=(x+.088)/.044
            for k in(0,.0075,.015): b=suave(.0034,.0012,abs(z+.030+k-.35*(x+.066)))*suave(0,.2,t)*suave(1,.55,t); cor=mistura(cor,GRAXA,.75*b)
        return cor
    c.pinta(PELE,labio="#b45a50",olheira=.25,extra=extra); O=[]
    for i in(0,1): O.append(c.olho(i,iris=("#5a2f12","#e39a3c"),pupila=.38)); c.cilios(i,cor="#24130f",grosso=.0040,asa=.005,sobe=.004)
    for i,p in((0,.040),(1,.034)): c.sobrancelha(i,"#3a1f14",dentro=(.013,.022),pico=(.044,p),fora=(.069,.022),grosso=.0112,claro="#6e3f26")
    k=Cranio(c); T=c.F["tam"]; TONS=("#22100c","#5c2f1c","#b0683a"); b=Blocos(c.ar,k.C,TONS); random.seed(11)
    # Massa escura por baixo; os cachos ficam em aneis, cada anel fora de passo com o de cima.
    R=lambda z:.098+.036*suave(.07,-.04,z)-.022*suave(-.10,-.20,z)
    P=lambda az,z,k_=1.0:Vector((math.sin(math.radians(az))*R(z)*k_,.028-math.cos(math.radians(az))*R(z)*k_*.95,z))*T
    b.casco([[P(az,.075-.021*j,.90 if 78<az<282 else .84) for j in range(13)] for az in range(66,300,9)])
    for j,(z,r) in enumerate(((.050,.025),(.018,.029),(-.018,.031),(-.056,.032),(-.096,.031),(-.136,.028),(-.172,.022))):
        n=11
        for i in range(n+1):
            az=62+236*(i+(.5 if j%2 else 0))/n
            if az>300: continue
            q=P(az+random.uniform(-3,3),z+random.uniform(-.006,.006),1.0+random.uniform(-.04,.06)); b.cacho(q,r*T*random.uniform(.92,1.12),semente=i*3+j,tom=random.uniform(-.10,.14))
    # Dois cachos soltos na testa.
    for x,z,r in((.052,.070,.015),(.066,.046,.013),(-.060,.066,.014)): p,n=c.na_pele(x*T,z*T); b.cacho(p+n*.012,r*T,semente=int(x*900),tom=.10)
    return c,O,[b.junta("cabelo")]
if __name__=="__main__":
    from estilo import principal
    principal(A_,cara,tira=(("risco","costura"),("risco","mancha"),("risco","luva2"),("risco","couro"),"costura"),pescoco=1.525,
        liso={"*":20,"calca":40,"regata":30,"corpo":30,"rolo":20,"manga":15,"aba":15,"luva":25,"bota":8,"mascara":6},plano={"calca":10,"regata":6,"rolo":6,"manga":6,"aba":6,"luva":6,"bota":4},pele_corpo="#cf9168",
        cores_novas={"macacao":"#f0b52e","macacao2":"#ffc94a","regata":"#3a3a4c","luva":"#6b4230","luva2":"#94603f","mascara":"#ffba1f","couro":"#5a3d34","couro2":"#7d5640","remendo":"#7f8fa6","ferro":"#a9a8b0","ferro2":"#64616e","cobre":"#c98a4c","cartucho":"#c93a22","cinta":"#3b3440"})
