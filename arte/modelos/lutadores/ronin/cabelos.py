# Coque, costeletas, sobrancelhas compridas, bigode caido e barba fina. Roda dentro de duro.py.
from mecha import *
rc=random.Random(4); rr=rc.uniform; ESC,CLA,GRI,PON=linear("#6e6c70"),linear("#e3dfd8"),linear("#ffffff"),linear("#58565c"); b_=lambda x,y,z:MC@Vector((x,y,z))
H=Mechas(pele,b_(0,-.02,1.58),(ESC,CLA,GRI,PON)); COQ=(0,.052,1.700)
# Mechas penteadas para tras, da testa e dos lados ate o no.
def puxa(p,meio,la,es,g):
    P=[b_(*p),b_(*[(p[i]*.60+meio[i]*.40) for i in range(3)]),b_(*meio),b_(COQ[0]+meio[0]*.16,COQ[1]-.006,COQ[2]-.008),b_(COQ[0]+meio[0]*.05,COQ[1]+.004,COQ[2]+.004)]
    H.faz([P[0]]+[H.fora(q,.0062) for q in P[1:4]]+[P[4]],la,es,n=22,gris=g,cheia=.80,raiz=.10,m=12)
for i in range(27):
    a=math.radians(-104+8*i); x=.066*math.sin(a); alto=1.652-.046*suave(.55,1,abs(math.sin(a)))-.05*suave(90,104,abs(math.degrees(a))); y=-.098*max(-.2,math.cos(a))-.012; puxa((x,y,alto),(x*.86,.004+.012*abs(x)/.07,1.690-.030*abs(x)/.066),.0125,.0066,rr(0,.8))
for s in(1,-1):
    for k in range(6): z=1.532+.021*k; puxa((s*(.062-.002*k),.052+.006*k,z),(s*(.040-.004*k),.086,z*.45+1.675*.55),.0150,.0070,rr(0,.8))
for k in range(4): puxa((-.024+.016*k,.082,1.520),(-.016+.011*k,.098,1.620),.0145,.0070,rr(0,.7))
# No e coque: um tufo curto virado para cima e para tras, preso com cordao aceso.
Cq=b_(*COQ); ed=RC@Vector((0,.50,.86)).normalized()
for k in range(9):
    a=math.tau*k/9; u=RC@Vector((math.cos(a),math.sin(a)*.7,-math.sin(a)*.4)); L=rr(.050,.075)*(1.25 if k%3==0 else 1); H.faz([Cq-ed*.010+u*.006,Cq+ed*.014+u*.012,Cq+ed*.032+u*.019,Cq+ed*.050+u*.020+RC@Vector((0,.012,0)),Cq+ed*(L+.008)+u*rr(.012,.030)+RC@Vector((0,.026,-.004))],.0135,.0105,n=18,gris=rr(0,.8),gira=rr(-.6,.6),raiz=.7,cheia=.5)
# Fios soltos na testa e na nuca.
for x,L,g in((.030,.070,.3),(.040,.095,.6),(.035,.082,.9),(-.034,.055,.2),(-.041,.080,.7)): H.faz([b_(x*.9,-.088,1.660),b_(x*1.05,-.118,1.662),b_(x*1.35,-.136,1.640),b_(x*1.62,-.138+.2*abs(x),1.640-L*.6),b_(x*1.66,-.130+.2*abs(x),1.640-L)],.0046,.0036,n=20,gris=g)
for s in(1,-1):
    for k in range(3): H.faz([b_(s*(.050+.006*k),.060,1.530),b_(s*(.058+.008*k),.076,1.505),b_(s*(.060+.006*k),.080,1.475-.012*k)],.0085,.0050,n=12,gris=.4)
    # Costeleta cheia, em ponta.
    for k in range(5): z=1.606-.011*k; h=pele.ray_cast(MC@Vector((s*.3,-.046-.0045*k,z)),(RC@Vector((-s,0,0))).normalized()); p=h[0]; H.faz([p-h[1]*.003,p+h[1]*.006+RC@Vector((0,-.004,-.014)),p+h[1]*.008+RC@Vector((0,-.010,-.034)),p+h[1]*.010+RC@Vector((s*.004,-.014,-.056-.003*k))],.0095,.0058,n=14,gris=rr(0,.7),m=10)
H.junta("cabelo")
fio([Cq+ed*.004+(RC@Vector((math.cos(a),math.sin(a)*.86,-math.sin(a)*.50)))*(.0158*EC)+ed*.0022*a for a in[math.tau*3*k/60 for k in range(61)]],.0034,"aceso",60,"cordao_c",8)
B=Mechas(pele,lambda p:Vector((0,(MC@Vector((0,-.035,1.5))).y,p.z)),(ESC,CLA,GRI,PON))
def pr_(x,z,f=0): h=pele.ray_cast(MC@Vector((x,-.4,z)),(RC@FR).normalized()); return h[0]+h[1]*f if h[0] else MC@Vector((x,-.13,z))
for s in(1,-1):
    # Sobrancelha: grossa, a ponta de fora comprida e caida.
    for k in range(9):
        t=k/8; x=.0115+.034*t; z=1.5925+.0050*math.sin(math.pi*t*.8)-.004*t; c_=.7 if s<0 and .55<t<.8 else 1; L=.013+.020*suave(.55,1,t); B.faz([pr_(s*x,z-.003,-.002),pr_(s*(x+.004),z+.001,.0052),pr_(s*(x+.010),z+.001-.002*t,.0068),pr_(s*min(.058,x+.010+L*.55),z-.002-L*.45*t-.002,.0085+.008*t)+RC@Vector((s*.006*t,0,-.012*suave(.6,1,t)))],.0056*c_,.0046,n=12,gris=rr(.2,.9),m=8,raiz=.6)
    # Bigode: fino, desce dos lados da boca e passa do queixo.
    for k in range(5):
        x=.0045+.0062*k; L=.052+.012*(k==4)+rr(-.004,.004); B.faz([pr_(s*x,1.5255-.0009*k,-.002),pr_(s*(x+.008),1.5215-.0015*k,.0060),pr_(s*(x*.55+.0245),1.5120-.001*k,.0075),(lambda p:p)(pr_(s*(.0325+.0012*k),1.4960,.0080)),pr_(s*(.0325+.0012*k),1.4960,.0080)+RC@Vector((s*.0015,-.001,-L*.42)),pr_(s*(.0325+.0012*k),1.4960,.0080)+RC@Vector((s*(-.001+.001*k),.003,-L*.95))],.0072,.0050,n=22,gris=rr(.1,.9),m=10,raiz=.5,cheia=.5)
# Barba do queixo: comprida, estreita, um pouco torta, amarrada no meio.
no_=MC@Vector((.004,-.150,1.408)); fim=MC@Vector((.012,-.146,1.318))
for k in range(17):
    a=math.radians(-80+10*k); f=k%2; x=.021*math.sin(a); z=1.476-.010*(1-abs(math.sin(a)))*f-.012*(1-f)*math.cos(a); p=pr_(x,z,-.002); q=RC@Vector((math.sin(a),-.5*math.cos(a)*(1 if f else -.6),0)); B.faz([p,p+RC@Vector((x*.3,-.008*(1 if f else .2),-.014)),(p+no_)/2+q*.010+RC@Vector((0,-.004*f,0)),no_+q*.0065,no_.lerp(fim,.45)+q*.0125,fim+q*rr(.002,.010)+RC@Vector((0,0,rr(-.018,.022)))],.0092,.0066,n=26,gris=rr(.1,.9),m=10,raiz=.6,cheia=.62)
for k in range(7):
    a=math.radians(-78+26*k); p=pr_(.030*math.sin(a),1.4925-.012*math.cos(a),-.002); B.faz([p,p+RC@Vector((0,-.005,-.008)),p+RC@Vector((-.004*math.sin(a),-.008,-.026)),p+RC@Vector((-.009*math.sin(a),-.008,-.044))],.0078,.0052,n=12,gris=rr(.1,.8),m=10,raiz=.6)
B.junta("barba")
fio([no_+(RC@Vector((math.cos(a),math.sin(a),0)))*(.0098*EC)-UP*(.0020*a-.018) for a in[math.tau*4*k/56 for k in range(57)]],.0026,"faixa",56,"cordao_b",6)
