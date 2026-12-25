"""Cabeca nova da Entregadora (014): rosto de vinte anos, olho grande e verde, sorriso torto; dois tufos de cachos com ponta verde."""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[A_+"/../oficina"]
from cabeca import *; from blocos import *; import random
def cara():
    PELE="#b97a55"; cores({"pele":PELE,"olho":"#ffffff","cabelo":"#1c1420"})
    c=Cabeca(homem=.0,tam=.85,largo=.94,cranio_z=.80,queixada=.94,queixo=.76,queixo_z=.004,maca=.006,bochecha=.002,olho=1.06,abre=1.04,inclina=8,palpebra=5,baixo=.97,nariz=.78,nariz_l=1.0,arrebita=.004,asa=1.0,
        boca=1.32,labio=.84,canto_e=.0085,canto_d=.0015,orelha=.60,pescoco=.92)
    VE=linear("#c4ff3a")
    def extra(q,cor):
        x,y,z=q; ax=abs(x); f=suave(-.02,-.045,y)
        for z0,x0,x1 in((-.024,.044,.082),(-.036,.048,.078)): t=(ax-x0)/(x1-x0); b=suave(.0034,.0020,abs(z-z0-.16*(ax-.06)))*suave(-.02,.05,t)*suave(1.02,.95,t)*f; cor=mistura(cor,VE,.95*b)
        return cor
    c.pinta(PELE,labio="#a8524c",olheira=.15,extra=extra); O=[]
    for i in(0,1): O.append(c.olho(i,iris=("#2e6a1c","#b8f04a"),pupila=.38)); c.cilios(i,cor="#1a1016",grosso=.0044,asa=.008,sobe=.007)
    c.sobrancelha(0,"#221620",dentro=(.013,.024),pico=(.044,.043),fora=(.067,.029),grosso=.0092); c.sobrancelha(1,"#221620",dentro=(.013,.018),pico=(.044,.033),fora=(.067,.023),grosso=.0092,corte=(.62,.70))
    k=Cranio(c); T=c.F["tam"]; v=lambda x,y,z:Vector((x,y,z))*T; random.seed(4)
    b=Blocos(c.ar,k.C,("#0e0a14","#33243c","#7d5a86")); az_=[a for a in range(64,300,8)]; b.casco([[k.p(az,el,.005) for el in range(40,-34,-8)] for az in az_])
    # Fios puxados da tempora para os tufos.
    for s in(1,-1):
        for e in(24,6,-12): b.faz([k.p(s*72,e+2,.002),k.p(s*92,e+4,.010),k.p(s*118,e-4,.013),k.p(s*142,-14,.018)],.020,.010,cheia=.7,raiz=.5,luz=(.4,.2))
    cab=b.junta("cabelo"); R=[]
    for s in(1,-1):
        C=Vector((s*.100,.158,-.066)); t1=Blocos(c.ar,C,("#0e0a14","#33243c","#7d5a86")); t2=Blocos(c.ar,C,("#3c7a10","#a6f02c","#eaff8a"))
        n=26; g=math.pi*(3-math.sqrt(5))
        for i in range(n):
            y=1-2*(i+.5)/n; r=math.sqrt(1-y*y); d=Vector((math.cos(g*i)*r,math.sin(g*i)*r,y)); d.x*=.95
            if d.dot(Vector((-s,-.35,.35)))>.80: continue
            p=C+d*random.uniform(.040,.049)+Vector((s*.010,.006,-.012)); verde=d.dot(Vector((s*.55,.45,-.70)))>.28; (t2 if verde else t1).cacho(p,random.uniform(.0165,.0215),semente=i,tom=random.uniform(-.1,.12))
        # Miolo escuro fecha os vaos.
        A=[anel(base(C+Vector((s*.010,.006,-.012+.040*math.cos(math.pi*j/8))),Vector((0,0,1))),.040*math.sin(math.pi*j/8)+.0004,.040*math.sin(math.pi*j/8)+.0004,14) for j in range(9)]; o=loft("miolo",A,"cabelo"); colore(o,lambda q:linear("#0e0a14")); R+=[o,t1.junta("cabelo"),t2.junta("cabelo")]; o.name="cabelo"
    f=Blocos(c.ar,k.C,("#0e0a14","#33243c","#7d5a86")); fv=Blocos(c.ar,k.C,("#3c7a10","#a6f02c","#eaff8a"))
    for x,z,r,vd in((-.066,.052,.0125,0),(-.080,.034,.0115,1),(.062,.056,.0125,1),(.078,.040,.0110,0),(.040,.064,.0110,0)): p,n=c.na_pele(x*T,z*T); (fv if vd else f).cacho(p+n*.010,r*T/.86,semente=int(x*900))
    R+=[f.junta("cabelo"),fv.junta("cabelo")]
    return c,O,[cab]+R
if __name__=="__main__":
    from estilo import principal
    principal(A_,cara,tira=(("risco","corta3"),),pescoco=1.586,emenda=.024,liso={"*":10,"corta":25,"blusa":20,"short":25,"meia":20,"corpo":30,"patim":5},plano={"corta":8,"short":8,"meia":6,"patim":4,"corpo":6},pele_corpo="#b97a55",
        cores_novas={"corta":"#ff6a1c","corta2":"#332f48","corta3":"#f4eee0","short":"#332f48","meia":"#f4eee0","capa":"#3a3550","almofada":"#2a2638","patim":"#f8f2e4","patim2":"#332f48","lona":"#a8f01e","lona2":"#2e2a40","luva":"#2f2b40","blusa":"#242032","plastico":"#2f2b40","ferro":"#c4c2cc"})
