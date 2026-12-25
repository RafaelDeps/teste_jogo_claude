"""Cabeca do Vocalista: rosto comprido e fundo, faixa preta pintada nos olhos que escorre, cabelo preto ate a cintura com uma mecha branca.
Depois da cabeca pronta entra o gorjal de tela de amplificador, medido no pescoco novo."""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[A_,A_+"/../oficina"]
from cabeca import *; from blocos import *; import random
OLHO=Vector((0,-.1378,1.8290)); PELE="#cdb6c6"
def cara():
    cores({"pele":PELE,"olho":"#ffffff","cabelo":"#1c1822"})
    c=Cabeca(homem=.92,tam=.875,largo=.855,cranio_z=.84,baixo=1.10,queixada=.97,queixo=.90,maca=.016,bochecha=.020,sobrolho=.011,tempora=.02,olho=.90,abre=.86,inclina=9,palpebra=16,baixa=1,nariz=.98,nariz_l=.88,ponte=.010,gancho=.009,nariz_z=-.002,
        boca=1.16,labio=.50,canto_e=.0030,canto_d=.0015,orelha=.62,pescoco=.96)
    PR=linear("#15101c"); RA=linear("#7d6c80"); L1,L2,L3=c.lab
    def extra(q,cor):
        x,y,z=q; ax=abs(x); f=suave(-.005,-.03,y); lado=suave(.112,.098,ax)
        # Faixa de um lado ao outro, com a beira de baixo irregular.
        cor=mistura(cor,RA,.50*suave(-.028,-.050,z)*suave(L3-.075,L3-.040,z)*max(suave(.030,.052,ax),suave(L3-.004,L3-.014,z))*suave(-.02,-.05,y)*suave(.016,.024,math.hypot(ax*.55,z-L2)))
        b=min(suave(.036+.006*math.sin(ax*70),.031+.006*math.sin(ax*70),z),suave(-.030-.004*math.sin(x*140+1),-.026-.004*math.sin(x*140+1),z)); cor=mistura(cor,PR,.96*b*lado*suave(.02,-.02,y))
        for x0,L in((.029,.024),(.042,.066),(.058,.036)): t=(-.024-z)/L; cor=mistura(cor,PR,.94*suave(.0036*(1-.45*t),.0022*(1-.45*t),abs(ax-x0-.0004*math.sin(z*200+x0*900)))*suave(-.05,.02,t)*suave(1.02,.94,t)*f)
        return mistura(cor,PR,.9*suave(.0024,.0012,ax)*suave(L3-.003,L3-.006,z)*suave(c.chin+.004,c.chin+.010,z)*f)
    c.pinta(PELE,labio="#8a6a7a",olheira=.3,extra=extra); O=[]
    for i in(0,1): O.append(c.olho(i,iris=("#b8871e","#fff2b0"),pupila=.22)); c.cilios(i,cor="#0e0a12",grosso=.0036,asa=0,baixo=0)
    for i in(0,1): c.sobrancelha(i,"#0f0b14",dentro=(.011,.012),pico=(.048,.036),fora=(.074,.030),grosso=.0125,fundo=.0075,claro="#4a4058")
    k=Cranio(c); T=c.F["tam"]; v=lambda x,y,z:Vector((x,y,z))*T; W=lambda x,y,z:Vector((x,y,z))-OLHO; random.seed(11)
    eixo=lambda p:Vector((0,.02,max(p.z,-.02) if p.z>-.05 else p.z)) ; ESC=("#120e1a","#2c2638","#6a5f86"); BR=("#8d84a0","#e6e0ee","#ffffff"); b=Blocos(c.ar,eixo,ESC); w=Blocos(c.ar,eixo,BR)
    b.casco([[k.p(az,el,.007) for el in range(88,40,-8)] for az in range(-62,64,8)]); b.casco([[k.p(az,el,.010) for el in range(88,-40,-10)] for az in range(58,304,8)])
    # Comprido por fora da gola: uma camada de tras, larga, e uma mais curta por cima.
    def cai(az,larg,fim,abre,alto=.020,quem=b,tom=0,el0=78):
        a=math.radians(az); d=Vector((math.sin(a),-math.cos(a),0)); r=.150+.022*max(0,-math.cos(a)); g=lambda r_,z:W(d.x*r_*1.06,.012+d.y*r_*.98,z); pts=[k.p(az*.985+(180-180*.985),el0,.008),k.p(az,54,alto),k.p(az,26,alto+.006),k.p(az,2,alto+.010),g(r,1.735),g(r+.018,1.640),g(r+.020+abre*.5,(1.640+fim)/2),g(r+.010+abre,fim)]
        quem.faz(pts,larg,.014,cheia=.62,raiz=.42,folga=.004,luz=(random.uniform(.20,.30),.09),tom=tom,n=30)
    for j,az in enumerate(range(108,253,18)): cai(az,.031,random.uniform(1.18,1.30)+.05*abs(az-180)/72,random.uniform(-.01,.02),tom=random.uniform(-.12,.12))
    for j,az in enumerate(range(118,250,22)): cai(az,.024,random.uniform(1.36,1.48),random.uniform(.010,.030),.034,tom=random.uniform(-.05,.2))
    # Lados: duas mechas de cada lado caem na frente do peito.
    for s in(1,-1):
        for j,(x1,y1,z1,x2,y2,z2,l) in enumerate(((.100,-.062,.02,.118,-.150,1.36,.022),(.108,-.030,.03,.150,-.128,1.44,.020))):
            q=w if(s>0 and j==0) else b; pts=[k.p(s*(8+16*j),80,.008),k.p(s*(40+22*j),60,.026),k.p(s*(62+18*j),32,.026),v(s*x1,y1,z1),v(s*(x1+.004),y1-.006,-.075),W(s*(x2-.012),y2+.010,1.655),W(s*x2,y2-.012,1.56),W(s*(x2-.012),y2-.012,z2)]
            q.faz(pts,l,.013,cheia=.62,raiz=.42,folga=.006,luz=(.28,.10),tom=random.uniform(-.08,.1),n=30)
    # Alto: risca no meio, blocos largos penteados para tras.
    for az in(-128,-92,-58,58,92,128,180): (w if az==58 else b).faz([k.p(az*.35,84,.008),k.p(az*.85,70,.026),k.p(az,50,.036),k.p(az,22,.034),k.p(az,-2,.030)],.027,.012,cheia=.5,raiz=.55,luz=(.42,.16),tom=random.uniform(-.05,.15),n=16)
    b.faz([k.p(-6,80,.012),k.p(-14,62,.034),v(-.036,-.122,.070),v(-.060,-.118,.020),v(-.070,-.104,-.035)],.0115,.009,cheia=.4,folga=.010,luz=(.42,.16))
    # Cavanhaque em bico, so no queixo: cinco mechas que nascem abaixo do labio e fecham no meio.
    q_=Blocos(c.ar,Vector((0,.01,-.05))*T,ESC)
    for a,L in((27,.022),(-27,.020),(13,.044),(-13,.040),(0,.072)):
        p2=k.p(a*.62,-77,.009); q_.faz([k.p(a,-63-.10*abs(a),.0008),k.p(a*.9,-69,.0060),p2,Vector((p2.x*.55,p2.y+.002,p2.z-L*.55)),Vector((p2.x*.15,p2.y+.006,p2.z-L))],.0098,.0075,cheia=.50,raiz=.6,folga=.0008,luz=(.40,.15),n=16,tom=.06*(abs(a)==13))
    b.feitas+=q_.feitas
    return c,O,[b.junta("cabelo"),w.junta("mecha_b")]
def gorjal():
    from desenho import torno,fio,cintura,na_cintura,arvore,placa; corpo=bpy.data.objects["corpo"]; ar=arvore(corpo); UP=Vector((0,0,1)); Z=1.672; cy=-.006; R=cintura(Z,cy,[ar],alt=.030,longe=.10); R=[min(r,.095) for r in R]; print("PESCOCO",round(min(R),3),round(max(R),3))
    A=[]
    for i in range(73):
        g=360*(i%72)/72; f=suave(62,18,min(g,360-g)); alt=.020+.016*f; ab=-.018*f
        A.append([na_cintura(R,cy,Z+ab+z,g,m) for z,m in((-alt,.001),(-alt,.012+.006*f),(-alt*.75,.016+.008*f),(alt*.75,.016+.008*f),(alt,.012+.006*f),(alt,.001))])
    loft("gorjal",A,"ferro2",fecha=False)
    for z in(-1,1):
        P=[]
        for i in range(73): g=360*(i%72)/72; f=suave(62,18,min(g,360-g)); P.append(na_cintura(R,cy,Z-.018*f+z*(.020+.016*f),g,.013+.007*f))
        fio(P,.0040,"ferro",72,"gorjal",5)
    # Tela da frente: moldura de ferro, luz vermelha no fundo e as barras da grade.
    q=lambda g,z,m:na_cintura(R,cy,Z-.018+z,g%360,m); L=[]
    for i in range(17): g=-34+68*i/16; L.append([q(g,z,.0262) for z in(-.024,-.008,.008,.024)])
    loft("gorjal_luz",L,"aceso",fecha=False)
    for z in(-.0165,-.0055,.0055,.0165): fio([q(-33+66*i/12,z,.0275) for i in range(13)],.0036,"tela",12,"gorjal",5)
    for g in range(-30,31,10): fio([q(g,-.024,.0275),q(g,.024,.0275)],.0032,"tela",1,"gorjal",5)
    fio([q(g,z,.0285) for g,z in((-36,-.026),(-12,-.030),(12,-.030),(36,-.026),(38,0),(36,.026),(12,.029),(-12,.029),(-36,.026),(-38,0),(-36,-.026))],.0052,"ferro",50,"gorjal",6)
    for g in(-62,62,-100,100,-140,140,180):
        p=q(g,.018,.016); d=Vector((math.sin(math.radians(g)),-math.cos(math.radians(g)),.15)).normalized(); A=[anel(base(p+d*h,d),r,r,6) for h,r in((-.004,.0100),(.003,.0095),(.005,.0070),(.018,.0035),(.027,.0006))]; loft("gorjal",A,"osso",tampa=True)
def couro_(co,o):
    """Casaco: couro gasto claro no alto das dobras e na barra."""
    g=.55*math.exp(-((co.z-.50)/.10)**2)+.35*suave(.0,.10,co.y)*math.exp(-((co.z-1.48)/.10)**2); return mistura(linear("#251f30"),linear("#4c4160"),min(1,g))
def calca_(co,o):
    f=suave(.03,-.07,co.y); g=f*(.7*math.exp(-((co.z-.95)/.13)**2)+.7*math.exp(-((co.z-.62)/.06)**2)); return mistura(linear("#4e1020"),linear("#96283c"),min(1,g))
def tatua(co,no,c):
    """Pele com a onda da voz tatuada de um lado a outro do peito, debaixo da clavicula ate a costela."""
    b=linear(PELE); x,z=co.x,co.z
    if co.y<-.02 and 1.20<z<1.56 and abs(x)<.132:
        i=round(x/.0155); h=(.012+.052*abs(math.sin(i*1.7+.6))*suave(11,2,abs(i))+.018*suave(4,0,abs(i))); d=max(abs(x-i*.0155)-.0042,abs(z-1.452)-h); b=mistura(b,linear("#3a2740"),.92*suave(.0012,-.0010,d))
    return b
def aperta_malha():
    # A tatuagem mora na cor dos pontos: o peito precisa de malha mais fina.
    o=bpy.data.objects["corpo"]; bm=bmesh.new(); bm.from_mesh(o.data)
    for _ in range(2): bmesh.ops.subdivide_edges(bm,edges=[e for e in bm.edges if e.calc_length()>.0035 and all(v.co.y<-.01 and 1.35<v.co.z<1.55 and abs(v.co.x)<.17 for v in e.verts)],cuts=1,use_grid_fill=True); bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>4])
    bm.to_mesh(o.data); bm.free()
def arruma():
    from estilo import cobre; cobre("casaco",couro_); cobre("aba",couro_) if "aba" in bpy.data.objects else None; cobre("calca",calca_); gorjal()
if __name__=="__main__":
    from estilo import principal
    principal(A_,cara,antes=aperta_malha,depois=arruma,pescoco=1.660,emenda=.045,raio=.22,liso={"*":10,"casaco":18,"aba":8,"calca":25,"corpo":25,"bota":10},plano={"casaco":7,"aba":6,"calca":8,"corpo":6,"bota":6},pele_corpo=tatua,
        cores_novas={"casaco":"#251f30","forro":"#b0142e","calca":"#5e1424","couro":"#221c2a","couro2":"#4a3c50","osso":"#f2e6cc","sola":"#1c1722","ferro":"#a8a4b6","ferro2":"#5e5a68","tela":"#8a8698","cadarco":"#e8263e","aceso":"#ff3040"})
