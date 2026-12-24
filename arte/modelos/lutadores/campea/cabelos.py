# Lados raspados, o alto puxado num rabo la em cima e a tranca grossa que cai pelas costas. Roda dentro de duro.py.
from mecha import *
ESC,CLA,GRI,PON=linear("#1a0f0e"),linear("#5a382a"),linear("#a89a92"),linear("#f0b02c"); b_=lambda x,y,z:MC@Vector((x,y,z)); H=Mechas(pele,b_(0,-.01,1.62),(ESC,CLA,GRI,PON)); NO=Vector((0,.050,1.752)); rr=r_.uniform
def topo(x,y,alto): k=math.sqrt(max(.03,1-((y+.018)/.106)**2)); th=math.asin(max(-1,min(1,x/(.080*k)))); return Vector((x*(1+alto/.09),y,1.655+math.cos(th)*(.097*k+alto)))
def na_pele(p,f): h=pele.find_nearest(MC@p); return h[0]+h[1]*f
def puxa(p,g,la,es,cam):
    P=[Vector(p)]+[topo(p[0]*(1-t*.75)+0,p[1]+(NO.y-.014-p[1])*t,0) for t in(.25,.5,.75)]
    Q=[na_pele(P[0],-.002)]+[na_pele(q,.0035+cam+.0075*math.sin(math.pi*(i+1)/4)) for i,q in enumerate(P[1:])]+[MC@(NO+Vector((p[0]*.18,-.012,.002))),MC@(NO+Vector((p[0]*.10,.004,.012)))]
    H.faz(Q,la,es,n=22,gris=g,cheia=.86,raiz=.12,m=12)
for cam,n,la in((.0,13,.0125),(.0055,10,.0095)):
    for k in range(n):
        x=-.052+.104*k/(n-1)+rr(-.002,.002); g=.95 if k in(2,3) and cam>0 else rr(0,.25); puxa((x,-.103+.034*(abs(x)/.052)**2,1.7235-.004*(abs(x)/.052)**2+rr(-.002,.003)),g,la,.0080,cam)
# De tras: do redemoinho para cima.
for cam,n in((0,9),(.005,6)):
    for k in range(n):
        x=-.050+.100*k/(n-1); P=[Vector((x,.074-.010*abs(x)/.05,1.640)),Vector((x*.86,.083,1.680)),Vector((x*.6,.078,1.718))]; H.faz([na_pele(P[0],-.002)]+[na_pele(q,.007+cam) for q in P[1:]]+[MC@(NO+Vector((x*.2,.012,-.002))),MC@(NO+Vector((x*.1,.010,.012)))],.0125,.0075,n=18,gris=rr(0,.25),cheia=.86,raiz=.35)
H.junta("cabelo")
# Anel de pano e ouro que segura o rabo.
Cn=MC@NO; ed=(RC@Vector((0,.42,.90))).normalized(); torno([(.026,-.004),(.0315,.001),(.033,.012),(.0315,.023),(.026,.028)],"vivo",base(Cn,ed,(1,0,0)),28,"anel_tranca",lambda a,z:1+.035*math.sin(a*7+z*60))
torno([(.024,.012),(.0345,.0135),(.0345,.0185),(.024,.020)],"ouro",base(Cn,ed,(1,0,0)),28,"anel_tranca")
fundo=lambda z:(lambda h:h[0].y if h[0] else .10)(junta_costas.ray_cast(Vector((0,1,z)),TR,2)); junta_costas=junta_arv(corpo,ma)
ZT=[1.62,1.50,1.38,1.27,1.17]; cam=[Cn+ed*.004,Cn+ed*.055+Vector((0,.022,0)),Cn+Vector((0,.105,.040)),Vector((0,Cn.y+.135,Cn.z-.055)),Vector((.004,max(fundo(1.70)+.075,Cn.y+.115),1.74))]+[Vector((.010*math.sin(z*9),fundo(z)+.052,z)) for z in ZT]; sc["tranca_"]=[x for p in cam for x in p]
def tomt(t,k): return mistura(mistura(mistura(ESC,CLA,.10+.80*k),GRI,.25*(k<.25)),PON,suave(.70,.84,t+.03*k)*(.70+.3*k))
fs_=tranca(cam,lambda t:(.0345-.0125*t)*(1+.04*math.sin(31*t))*(.72+.28*suave(0,.05,t)),7.5,"cabelo",tomt,n=230,torta=.16,grosso=.68,m=14)
p=cam[-1]; T=(cam[-1]-cam[-2]).normalized(); Q_=Mechas(pele,p+Vector((0,.05,0)),(linear("#b87a18"),PON,PON,PON))
for k in range(11): a=math.tau*k/11; d=Vector((math.cos(a),math.sin(a),0)); Q_.faz([p+d*.005-T*.012,p+d*.018+T*.020,p+d*(.020+rr(0,.010))+T*.055,p+d*rr(.003,.016)+T*rr(.085,.120)],.0125,.0095,n=12,m=8)
f_=Q_.junta("ponta"); ativo(fs_[0]); [x.select_set(True) for x in fs_+[f_]]; bpy.ops.object.join(); bpy.context.view_layer.objects.active.name="tranca"
cc=curva(cam,200)
for t,mat,r,h in((.985,"vivo",.0225,.012),(.70,"ouro",.0300,.009),(.55,"ouro",.0325,.006),(.40,"ouro",.0345,.006)):
    i=int(t*200); c=cc[i]; Td=(cc[min(200,i+1)]-cc[i-1]).normalized(); torno([(r*.75,-h),(r,-h*.8),(r*1.07,0),(r,h*.8),(r*.75,h)],mat,base(c,Td,(1,0,0)),26,"anel_tranca",lambda a,z:1+.02*math.sin(5*a))
# Argolas nas orelhas.
for s in(1,-1):
    h=pele.ray_cast(b_(s*.3,.012,1.612),(RC@Vector((-s,0,0))).normalized()); c=h[0]+RC@Vector((s*.002,0,-.022)); fio([c+RC@Vector((0,math.sin(a)*.019,math.cos(a)*.019)) for a in[math.tau*k/28 for k in range(29)]],.0030,"ouro",28,"argola",8)
