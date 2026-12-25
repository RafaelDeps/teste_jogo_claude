"""Cabeca nova do Capoeirista (014): rosto comprido, boca cheia, sorriso aberto nos olhos; dreads grossos presos no lenco."""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[A_+"/../oficina"]
from cabeca import *; from blocos import *; import random
def cara():
    PELE="#80492c"; cores({"pele":PELE,"olho":"#ffffff","cabelo":"#1c1210"})
    c=Cabeca(homem=.80,tam=.865,largo=.92,cranio_z=.84,baixo=1.04,queixada=.99,queixo=.88,queixo_y=.003,maca=.011,bochecha=.006,sobrolho=.003,olho=.92,abre=.96,inclina=5,palpebra=9,nariz=.94,nariz_l=1.18,asa=1.12,nariz_y=-.05,
        boca=1.36,labio=1.02,canto_e=.0060,canto_d=.0045,orelha=.60,pescoco=1.0)
    PEL=linear("#1c100c"); L1,L2,L3=c.lab
    def extra(q,cor):
        x,y,z=q; ax=abs(x); f=suave(-.01,-.03,y); g=suave(.0135,.0110,math.hypot(ax,(z-(L3-.012))*.95))*suave(L3-.0002,L3-.003,z)*f; p=suave(.0085,.0060,ax)*suave(L3-.012,L3-.018,z)*suave(L3-.046,L3-.036,z)*f
        m=suave(.0040,.0020,abs(z-(L1+.0075-.22*max(0,ax-.010))))*suave(.038,.030,ax)*suave(.002,.006,ax)*f; s=suave(.0035,.0018,abs(z-(L2-.004-.9*(ax-.048))))*suave(.044,.050,ax)*0
        lin=suave(-.030,-.006,z)*suave(.100,.094,ax)*suave(.078,.084,ax)*suave(-.045,-.03,y); return mistura(cor,PEL,.88*max(g,p,m,s,.7*lin))
    c.pinta(PELE,labio="#7c3f38",olheira=.25,extra=extra); O=[]
    for i in(0,1): O.append(c.olho(i,iris=("#4a2408","#e8a23a"),pupila=.36)); c.cilios(i,cor="#140a08",grosso=.0038,asa=.003,sobe=.002,baixo=0)
    for i,p in((0,.038),(1,.032)): c.sobrancelha(i,"#1a0e0a",dentro=(.013,.018),pico=(.045,p),fora=(.071,.022),grosso=.0112)
    k=Cranio(c); T=c.F["tam"]; v=lambda x,y,z:Vector((x,y,z))*T; b=Blocos(c.ar,k.C,("#120909","#40251a","#a06a3c","#c98a3e")); random.seed(9); A=[]
    b.casco([[k.p(az,el,.006) for el in range(88,34,-8)] for az in range(-70,72,8)]); b.casco([[k.p(az,el,.008) for el in range(88,-30,-10)] for az in range(68,296,8)])
    def dread(P,la,an=None,mat="ouro"):
        b.faz(P,la,la*.92,cheia=.88,raiz=.70,quina=.15,ponta=.90 if random.random()<.45 else None,luz=(random.uniform(.25,.5),.10),tom=random.uniform(-.12,.14),n=20,corta=.4,folga=.004,torce=random.uniform(-1.5,1.5))
        if an: q=curva([b.fora(Vector(p),.004) for p in P],20); i=int(an*20); d=q[min(20,i+1)]-q[i-1]; A.append(argola(q[i],d,la*1.10,.0075,mat,"anel_c"))
    # De cima para baixo: os de tras caem na nuca, os dos lados na altura do queixo, os da frente saltam por cima do lenco.
    for j,az in enumerate(range(78,290,19)):
        a=math.radians(az); d=Vector((math.sin(a),-math.cos(a),0)); L=random.uniform(.075,.120); u=k.p(az,30,.024); m=k.p(az,2,.026); dread([k.p(az,68,.004),k.p(az,52,.022),u,m+d*.006,m+d*.012+v(0,0,-L*.6),m+d*.008+v(0,0,-L)],.0145,(.80 if j%3==0 else None),"conta3" if j%2 else "ouro")
    for j,az in enumerate(range(88,280,23)):
        a=math.radians(az); d=Vector((math.sin(a),-math.cos(a),0)); L=random.uniform(.030,.065); u=k.p(az,34,.040); m=k.p(az,8,.044); dread([k.p(az,80,.010),k.p(az,60,.036),u,m+d*.008,m+d*.016+v(0,0,-L)],.0145,(.72 if j%3==1 else None),"ouro")
    for j,(az,e1,al,dz,x) in enumerate(((-60,44,.030,-.05,-.022),(-38,48,.034,.012,-.016),(-14,52,.038,.018,-.012),(12,52,.040,.016,.014),(36,48,.034,.006,.018),(58,44,.030,-.055,.022))):
        p=k.p(az,e1,al); q=k.p(az*1.12,26,.030); dread([k.p(az*.7,82,.008),k.p(az*.9,66,al),p,q,q+v(x,-.004,dz)],.0135,(.70 if j%2==0 else None),"conta3" if j==2 else "ouro")
    # Tres presos em cima, tombando para a esquerda dele.
    for j,(a0,a1) in enumerate(((-70,50),(180,80),(100,110))): dread([k.p(a0,70,.014),k.p(a0,84,.040),k.p(a1,74,.052),k.p(a1,48,.050),k.p(a1+6,24,.052)],.0145,.6 if j<2 else None)
    return c,O,[b.junta("cabelo")]+A
def arruma():
    from estilo import encosta; encosta(("lenco",),.004)
if __name__=="__main__":
    from estilo import principal
    principal(A_,cara,depois=arruma,tira=("casca","anel_c","brinco",("risco","costura")),pescoco=1.555,emenda=.045,liso={"*":12,"calca":40,"colete":20,"corpo":30},plano={"calca":10,"colete":6,"corpo":8},pele_corpo="#80492c",
        cores_novas={"calca":"#fff4dc","faixa":"#16b864","faixa2":"#ffb82e","colete":"#14805a","colete2":"#ffb82e","forro":"#a83a30","corda":"#1cc46c","corda2":"#ffc436","corda3":"#4a62a8","couro":"#7a4a30","lenco":"#ffb22e","ouro":"#ffc04a","madeira":"#c98a4a","cabaca":"#e08a34"})
