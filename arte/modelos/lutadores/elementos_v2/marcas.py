# Marcas da profecia: do pulso direito ate a tempora raspada. Roda dentro de duro.py; no jogo elas acendem.
sh,cot=ossos["braco.R"]; cot2,pul=ossos["antebraco.R"]; MW=.0050
def no_braco(seg,t,g):
    """Ponto na pele do braco: t ao longo do osso, g graus em volta (0 = para fora, 90 = para a frente)."""
    a,b=(sh,cot) if seg==0 else(cot2,pul); e=(b-a).normalized(); f=Vector((-1,0,-.35)); f=(f-e*f.dot(e)).normalized(); l=Vector((0,-1,0)); l=(l-e*l.dot(e)-f*l.dot(f)).normalized(); d=f*math.cos(math.radians(g))+l*math.sin(math.radians(g)); c=a+(b-a)*t; h=pele.ray_cast(c,d,.13); return h[0] or c+d*.06
def marca(P,w=MW,fecha=False): fita([p for p in P]+([P[0]] if fecha else []),pele,w,"marca",.0007,passo=.0055,longe=.05,nome="marca",afina=False)
def aro(seg,t,w=MW,falha=None,inc=0): marca([no_braco(seg,t+inc*math.sin(math.radians(g)),g) for g in range(*(falha or(0,361)),15)],w)
# Circulos do ombro, com quatro pontas: os quatro elementos.
co_=no_braco(0,.10,30); hn_=pele.find_nearest(co_)[1]; OM=base(co_,hn_,(0,-1,0))
for r,w in((.052,.0040),(.040,.0022)): marca([OM@Vector((r*math.cos(a),r*math.sin(a),0)) for a in[math.tau*i/28 for i in range(28)]],w,True)
marca([OM@Vector((.013*math.cos(a),.013*math.sin(a),0)) for a in[math.tau*i/14 for i in range(14)]],.0026,True)
for k in range(4): a=math.tau*k/4+.4; marca([OM@Vector((r*math.cos(a),r*math.sin(a),0)) for r in(.018,.026,.034)],.0026); marca([OM@Vector((r*math.cos(a),r*math.sin(a),0)) for r in(.052,.062,.074)],.0036)
# Triangulos: fogo, agua, ar e terra.
def tri(seg,t,g,cima,corte,e=.021):
    p=no_braco(seg,t,g); n=pele.find_nearest(p)[1]; ax=((sh-cot) if seg==0 else(cot2-pul)).normalized(); ax=(ax-n*ax.dot(n)).normalized()*(1 if cima else -1); la=ax.cross(n); V=[p+ax*e,p-ax*e*.6+la*e*.9,p-ax*e*.6-la*e*.9]
    for a,b in zip(V,V[1:]+V[:1]): marca([a,a.lerp(b,.5),b],.0030)
    if corte: marca([p-la*e*.75+ax*e*.12,p+ax*e*.12,p+la*e*.75+ax*e*.12],.0024)
aro(0,.52,.0042); aro(0,.57,.0020); tri(0,.74,35,True,False); tri(0,.74,-75,False,False); aro(0,.93,.0026)
aro(1,.16,.0026); tri(1,.33,35,True,True); tri(1,.33,-75,False,True); aro(1,.49,.0040)
# Linha mestra: desce em zigue-zague pelo lado de fora ate a faixa.
marca([no_braco(0,.36,10),no_braco(0,.44,0),no_braco(0,.51,8)]); marca([no_braco(0,.58,-15),no_braco(0,.68,-25),no_braco(0,.80,-15),no_braco(0,.92,-22)]); marca([no_braco(1,.17,-15),no_braco(1,.28,-25),no_braco(1,.40,-15),no_braco(1,.48,-22)])
# Peito: raios que partem do ombro e param no meio do peito.
def fr_(x,z): return pele.ray_cast(Vector((x,-1,z)),FR,2)[0]
def raios(f):
    """Tres raios retos saem do ombro e terminam em sois pequenos."""
    for (x0,z0),(x1,z1),w in(((-.196,1.462),(-.085,1.474),.0050),((-.192,1.432),(-.098,1.408),.0040),((-.186,1.402),(-.120,1.346),.0032)):
        marca([f(x0+(x1-x0)*i/5,z0+(z1-z0)*i/5) for i in range(6)],w); u=Vector((x1-x0,z1-z0)).normalized(); cx,cz=x1+u.x*.013,z1+u.y*.013
        marca([f(cx+.0095*math.cos(a),cz+.0095*math.sin(a)) for a in[math.tau*i/12 for i in range(12)]],.0028,True)
raios(fr_)
# Costas nuas: mesma historia, espelhada para tras.
def tr_(x,z): return pele.ray_cast(Vector((x,1,z)),TR,2)[0]
raios(tr_)
# Pescoco e cabeca raspada: sobe por tras da orelha e termina num sol na tempora.
q_=corpo["cabeca"]; MC=Matrix([q_[i*4:i*4+4] for i in range(4)])
def cb_(y,z): h=pele.ray_cast(MC@Vector((-.3,y,z)),MC.to_3x3()@Vector((1,0,0)).normalized(),.6); return h[0]
marca([Vector((-.105,.045,1.585)),Vector((-.088,.040,1.615)),Vector((-.082,.045,1.650)),Vector((-.088,.052,1.690)),cb_(.035,1.590),cb_(.022,1.618),cb_(-.010,1.632),cb_(-.040,1.628)],.0036)
marca([cb_(.052,1.585),cb_(.045,1.612),cb_(.020,1.640),cb_(-.005,1.650)],.0024)
for r,w in((.0120,.0030),(.0050,.0022)): marca([cb_(-.056+r*math.cos(a),1.622+r*math.sin(a)) for a in[math.tau*i/16 for i in range(16)]],w,True)
for k in range(8): a=math.tau*k/8+.2; marca([cb_(-.056+r*math.cos(a),1.622+r*math.sin(a)) for r in(.0150,.0180,.0215)],.0020)
