# Rabiscos de canetao no fraque, feitos por ela as tres da manha. Roda dentro de duro.py.
ab_=juntas(*[o for o in sc.objects if o.type=='MESH' and o.name.split(".")[0] in("fraque","lapela","gola","cauda")])
# Costas: a cara que ela assina. E o que se ve o jogo inteiro.
xis(-.066,1.375,.027,ab_,TR,"lima",.0062); espiral(.064,1.372,.034,ab_,TR,"roxo",2.6,.0052)
risco([(-.108,1.432),(-.036,1.412)],ab_,TR,.0056,"roxo"); risco([(.030,1.418),(.108,1.446)],ab_,TR,.0056,"lima")
dentes(-.098,.098,1.262,.042,ab_,TR,"lima",7,.0054,cai=.020); risco([(-.102,1.246),(-.050,1.213),(0,1.203),(.050,1.212),(.104,1.250)],ab_,TR,.0050,"roxo")
# Caudas: marca da mao de tinta e contagem de brigas.
def mao_(x,z,e,g):
    Q=XZ@Matrix.Translation((x,z,0))@Matrix.Rotation(g,4,'Z')@Matrix.Scale(e,4)
    for a,L in((-.42,.034),(-.14,.042),(.12,.040),(.38,.032)): risco([(.022*math.sin(a)*1.6,.020),(.022*math.sin(a)*1.6+math.sin(a)*L*.5,.022+L*.55),(.022*math.sin(a)*1.6+math.sin(a)*L,.024+L)],ab_,TR,.0062*e,"tinta",Q=Q)
    risco([(.020,-.012),(.040,.002),(.050,.018)],ab_,TR,.0066*e,"tinta",Q=Q); risco([(0,.020),(.002,.0),(0,-.020)],ab_,TR,.0205*e,"tinta",Q=Q)
    for u,L in((-.010,.045),(.006,.075),(.015,.030)): risco([(u,-.014),(u+.002,-.014-L)],ab_,TR,.0030*e,"tinta",Q=Q)
mao_(.092,.900,1.15,-.25)
for k in range(4): risco([(-.118+.016*k,.965),(-.122+.016*k,.915)],ab_,TR,.0036,"roxo")
risco([(-.132,.922),(-.058,.958)],ab_,TR,.0036,"lima"); xis(-.088,.830,.014,ab_,TR,"lima",.0040); xis(-.060,.780,.011,ab_,TR,"roxo",.0036)
# Frente.
xis(-.128,1.418,.012,ab_,FR,"roxo",.0036); risco([(.112,1.440),(.140,1.424),(.118,1.408),(.146,1.392)],ab_,FR,.0034,"lima")
xis(-.108,1.246,.0105,ab_,FR,"lima",.0036); xis(-.144,1.250,.0100,ab_,FR,"lima",.0036); dentes(-.150,-.100,1.206,.016,ab_,FR,"roxo",4,.0034,cai=.006)
espiral(.122,1.255,.020,ab_,FR,"roxo",2.2,.0034); risco([(.090,1.205),(.108,1.188),(.120,1.206),(.136,1.186),(.150,1.204)],ab_,FR,.0036,"lima",n=24); xis(-.105,1.120,.010,ab_,FR,"roxo",.0034)
