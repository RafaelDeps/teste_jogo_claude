"""Etapa final: maio pintado, botas de ringue, protecoes, o cinturao velho e a tranca. Grava pronto.blend."""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[A_,A_+"/../oficina"]
import bpy; bpy.ops.wm.open_mainfile(filepath=A_+"/heroi.blend")
from tecido import *
from desenho import *
sc=bpy.context.scene; O=bpy.data.objects; corpo=O["corpo"]
cores({"malha":"#7a1233","vivo":"#e0a32a","forro":"#2a1218","couro":"#241a1c","couro2":"#4a2a20","bota":"#1d181d","sola":"#d8cbb0","cadarco":"#f0dfb0","almofada":"#1f1a20","fitacrepe":"#ddd0b8","ouro":"#d99a2b","ouro2":"#a8661c","esmalte":"#7a0f2c","ferro":"#75706c","costura":"#d8a848","pele":"#a5694a","olho":"#ffffff","cabelo":"#2a1a16","aceso":"#ffc23a"})
traz(A_+"/","malha","bota","joelheira","punho","cotoveleira"); ma,bo,jo,pu,co_=(O[n] for n in("malha","bota","joelheira","punho","cotoveleira"))
B_={b.name:(b.head_local.copy(),b.tail_local.copy()) for b in O["esqueleto"].data.bones}; bpy.context.view_layer.update(); pele=arvore(corpo)
r_=random.Random(7); u_=r_.uniform; ZC=B_["cintura"][0].z; CY=-.012; UP=Vector((0,0,1))
q=corpo["cabeca"]; MC=Matrix([q[i*4:i*4+4] for i in range(4)]); RC=MC.to_3x3(); hc=lambda x,y,z:MC@Vector((x,y,z))
def junta_arv(*os_):
    vs=[];ps=[]
    for o in os_: b=len(vs); vs+=[v.co.copy() for v in o.data.vertices]; ps+=[tuple(i+b for i in p.vertices) for p in o.data.polygons]
    return BVHTree.FromPolygons(vs,ps)
def seg2(p,a,b): d=b-a; t=max(0,min(1,(p-a).dot(d)/d.length_squared)); return (p-(a+d*t)).length
def dentro2(x,z,P):
    """Distancia com sinal ate o contorno no plano: positiva dentro."""
    p=Vector((x,z)); d=9; de=False; n=len(P)
    for i in range(n):
        a,b=Vector(P[i]),Vector(P[(i+1)%n]); d=min(d,seg2(p,a,b))
        if (a.y>z)!=(b.y>z) and x<(b.x-a.x)*(z-a.y)/(b.y-a.y)+a.x: de=not de
    return d if de else -d
def estrela(cx,cz,r,f=.42,g=0): return [(cx+math.sin(math.radians(36*k+g))*(r if k%2==0 else r*f),cz+math.cos(math.radians(36*k+g))*(r if k%2==0 else r*f)) for k in range(10)]
# ---------- maio: vinho, lados pretos e um raio de ouro que cruza o peito e desce pela perna comprida
Lm=bordas(ma); fm=Fora(arvore(ma),pele)
bm=bmesh.new(); bm.from_mesh(ma.data)
for _ in range(2): bmesh.ops.subdivide_edges(bm,edges=[x for x in bm.edges if x.calc_length()>.0060],cuts=1,use_grid_fill=True,smooth=.6); bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>4])
bm.to_mesh(ma.data); bm.free(); pele_fora(ma,.0045)
# Rugas curtas de pano esticado na virilha, atras do joelho e na barriga.
bm=bmesh.new(); bm.from_mesh(ma.data); bm.normal_update()
for v in bm.verts:
    c=v.co; n=2*noise.noise(Vector((c.x*6,c.y*6,c.z*5))); x=abs(c.x)
    v.co+=v.normal*(.0030*math.exp(-((c.z-1.06)/.05)**2)*suave(.20,.05,x)*math.sin(c.z*110-x*90+n)+.0030*math.exp(-((c.z-.62)/.05)**2)*suave(-.0,.05,c.y)*math.sin(c.z*130+n*2)+.0022*math.exp(-((c.z-1.36)/.05)**2)*suave(.10,.22,x)*math.sin(c.z*120+x*60+n)+.0020*math.exp(-((c.z-.46)/.04)**2)*math.sin(c.z*170+n*2))
bm.to_mesh(ma.data); bm.free()
VI,VC,PR,OU,OE,CR=(linear(h) for h in("#74102f","#9c1c43","#1a1418","#e9ac2f","#a8671a","#f4e3bb"))
RAIO=[(.205,1.700),(.060,1.470),(.118,1.455),(-.030,1.300),(.020,1.292),(-.150,1.150),(-.075,1.330),(-.118,1.342),(-.010,1.500),(-.060,1.512),(.110,1.720)]
R2=[(-.150,1.02),(-.235,.80),(-.190,.795),(-.262,.60),(-.150,.835),(-.196,.845),(-.100,1.02)]
def cor_malha(v):
    c=v.co; x,y,z=c; n=noise.noise(c*18); f=mistura(VI,VC,.35+.5*n)
    lado=suave(.012,-.012,abs(y+.005+.02*math.sin(z*5))-(.052 if z>1.10 else .040)) if abs(x)>.12 else 0
    if z<1.02 and abs(x)<.17 and x*(-1)>0: lado*=suave(.13,.17,abs(x))
    f=mistura(f,PR,lado); k=dentro2(x,z,RAIO) if y<.0 and z>1.1 else -9
    if x<0 and z<1.04 and y<.03: k=max(k,dentro2(x,z,R2))
    if y>.02 and z>1.2: k=max(k,dentro2(x,z,estrela(0,1.440,.105,.42)))
    gasto=suave(-.55,-.25,noise.noise(c*38)+.4*noise.noise(c*120)); f=mistura(f,PR,suave(-.0085,-.0065,k)); f=mistura(f,mistura(OE,OU,.55+.5*n+.3*suave(0,.02,k)),suave(-.0008,.0008,k)*(.25+.75*gasto))
    return f
def grossura_cor(o,mats,esp): grossura(o,mats,esp)
grossura(ma,["malha","forro"],.0030); colore(ma,cor_malha); am=arvore(ma)
for l in Lm: debrum(reparte(l,170 if len(l)>200 else 110),fm,lambda p,B:(fm.find_nearest(p+B*.02)[0]-(p+B*.02)).length<(fm.find_nearest(p-B*.02)[0]-(p-B*.02)).length,.015,"vivo",.0028,.0030,alisa=6)
# ---------- botas: couro preto, estrela, biqueira, cadarco de verdade e sola clara
def par(f):
    """Faz a peca no lado esquerdo e espelha."""
    antes={o.name for o in sc.objects}; f(); novos=[o for o in sc.objects if o.name not in antes and o.type=='MESH']
    return novos+[espelha(o) for o in novos]
Lb=bordas(bo); fb=Fora(arvore(bo),pele); grossura(bo,["bota","forro"],.0045); ab=arvore(bo); K0,K1=B_["canela.L"]; E_c=(K1-K0).normalized(); aco=junta_arv(corpo)
def estampa(P,arv,d,X,Y,o_,mat,alto=.0030,pico=.0,nome="estrela",aneis=7,mult=8,longe=.12):
    """Chapa com contorno P (em X,Y a partir de o_), assentada na superficie que d encontra."""
    L=[Vector((*p,0)) for p in P]; Q=[]
    for a,b in zip(L,L[1:]+L[:1]): Q+=[a.lerp(b,k/mult) for k in range(mult)]
    m=sum(L,Vector())/len(L); A=[]
    for j,(s,h) in enumerate([(1.0,-.0015),(1.0,alto*.75),(.96,alto)]+[(.96*(1-k/aneis),alto+pico*k/aneis) for k in range(1,aneis+1)]):
        l=[]
        for q_ in Q:
            q2=m+(q_-m)*max(s,.002); p=o_+X*q2.x+Y*q2.y; h_=arv.ray_cast(p-d*longe,d,longe+.2); l.append((h_[0] if h_[0] else p)-d*h)
        A.append(l)
    return loft(nome,A,mat)
def bota_():
    for l in Lb: debrum(reparte(l,110),fb,lambda p,B:B.z<0,.024,"vivo",.0034,.004,alisa=5)
    # Lingua e ilhoses: a frente da canela, do peito do pe ate o cano.
    linha=[]
    for k in range(12):
        t=k/11; z=.440-.335*t; c=Vector((K0.lerp(K1,(K0.z-z)/(K0.z-K1.z)).x+.004,0,z)); d=Vector((.06,1,0)).normalized() if z>.17 else Vector((.10,.55,-.85)).normalized(); p=c-d*.30 if z>.17 else Vector((K1.x+.010+.018*(.17-z)/.065,-.055-.55*(.17-z),.34)); h=ab.ray_cast(p,d if z>.17 else Vector((0,.12,-1)).normalized(),1); linha.append((h[0],h[1] if h[1].y<.2 else -h[1]))
    X=Vector((1,0,0)); w=lambda k:.022+.004*math.sin(k*.5)
    for s in(1,-1): fita([p+X*s*(w(k)+.007) for k,(p,n) in enumerate(linha)],ab,.0125,"couro2",.0042,longe=.05,afina=False,nome="vista",lados=7)
    fita([p for p,n in linha],ab,.019,"vivo",.0014,longe=.05,afina=False,nome="vista",lados=7)
    for k,(p,n) in enumerate(linha):
        for s in(1,-1):
            h=ab.find_nearest(p+X*s*(w(k)+.004)); no=h[1] if h[1].dot(n)>0 else -h[1]; torno([(.0062,.003),(.0066,.0062),(.0040,.0072),(.0032,.0045)],"ouro",base(h[0],no),12,"ilhos")
        if k<11:
            q,m=linha[k+1]
            for s in(1,-1):
                a=ab.find_nearest(p+X*s*(w(k)+.004)); b=ab.find_nearest(q-X*s*(w(k+1)+.004)); g=lambda h,r,f:h[0]+(h[1] if h[1].dot(r)>0 else -h[1])*f; fita([g(a,n,0),(a[0]+b[0])/2,g(b,m,0)],Fora(ab,pele),.0050,"cadarco",.0085 if s>0 else .0065,longe=.05,afina=False,nome="cadarco",lados=5)
    # Laco la em cima.
    p,n=linha[0]; p=p+n*.010
    for s in(1,-1): fio([p,p+X*s*.018+n*.012+UP*.010,p+X*s*.042+n*.014+UP*.002,p+X*s*.036+n*.012-UP*.016,p+X*s*.004+n*.004],.0036,"cadarco",22,"cadarco",7); fio([p,p+X*s*.012+n*.010-UP*.022,p+X*s*.022+n*.012-UP*.056],.0034,"cadarco",12,"cadarco",7)
    # Biqueira, sola em duas camadas e costura.
    pts=[Vector((v.co.x,v.co.y)) for v in bo.data.vertices if v.co.z<.050]; from mathutils.geometry import convex_hull_2d
    H=[pts[i] for i in convex_hull_2d(pts)]; cen=sum(H,Vector((0,0)))/len(H); H=reparte([Vector((*p,0)) for p in H],96)
    for _ in range(5): H=[(H[i-1]+2*H[i]+H[(i+1)%96])/4 for i in range(96)]
    # Arco do pe: a sola aperta no meio do lado de dentro.
    y0,y1=min(p.y for p in H),max(p.y for p in H)
    andar=lambda z,k:[Vector((cen.x+(p.x-cen.x)*(1+k/abs(.05)*0+k/.055),cen.y+(p.y-cen.y)*(1+k/.14),z)) for p in H]
    loft("sola",[andar(.0005,-.004),andar(.004,.003),andar(.017,.0055),andar(.021,.003),andar(.0225,.0015),andar(.026,.0035),andar(.034,.0035),andar(.037,.0005),andar(.037,-.02)],"sola",tampa=True)
    for k in range(0,96): 
        p=andar(.0125,.0052)[k]; n=(p-Vector((cen.x,cen.y,p.z))).normalized(); fio([p-UP*.007,p+UP*.007],.0016,"couro2",2,"sola",5) if k%2==0 else None
    # Biqueira: duas costuras em arco por cima dos dedos.
    for dy in(0,.007):
        P=[ab.ray_cast(Vector((cen.x-.070+.140*i/20,y0+.088+dy-.030*((i/10-1)**2)*-1-.030,.25)),Vector((0,0,-1)),.4)[0] for i in range(21)]; fita([p for p in P if p],Fora(ab,pele),.0016,"costura",.0010,afina=False,longe=.05)
    # Estrela de ouro no lado de fora do cano.
    d=Vector((-1,.18,0)).normalized(); Y=Vector((0,0,1)); X2=Y.cross(-d).normalized(); o_=K0.lerp(K1,.56); estampa(estrela(0,0,.040),ab,d,X2,Y,o_,"vivo",.0038,.006)
    for a0 in(.32,.80): voltas(ab,K0.lerp(K1,a0),E_c,.004,.5,.0105,.0022,"couro2",ate=.16,n=64,nome="tira_bota")
par(bota_); bR=espelha(bo)
# ---------- joelheira na perna de fora e outra na de malha; cotoveleira e punho no braco esquerdo dela
def almofada(o,bordo,gomos,dire,n_est,r_est,sobre):
    L=bordas(o); f=Fora(arvore(o),pele); grossura(o,["almofada","forro"],.0045); a=arvore(o)
    for l in L: debrum(reparte(l,90),f,lambda p,B:(f.find_nearest(p+B*.02)[0]-(p+B*.02)).length<(f.find_nearest(p-B*.02)[0]-(p-B*.02)).length,bordo,"vivo",.0030,.0035,alisa=4)
    return a,f
aj,fj=almofada(jo,.011,0,None,0,0,None); K=B_["canela.L"][0]
def joe():
    d=Vector((0,1,0)); estampa(estrela(0,0,.056),aj,d,Vector((1,0,0)),UP,K+Vector((.004,0,.004)),"vivo",.0034,.007,longe=.30)
    for s in(1,-1):
        for z in(.066,-.066): P=[aj.ray_cast(Vector((K.x+x,-1,K.z+z*(1-.30*(x/.07)**2))),FR,2)[0] for x in[-.07+.014*i for i in range(11)]]; P=[p for p in P if p]; fita(P,fj,.0030,"costura",.0010,afina=False,longe=.05) if s>0 else None
par(joe); espelha(jo)
aju=junta_arv(ma,*[o for o in sc.objects if o.name.startswith("joelheira")])
apu,fpu=almofada(pu,.010,0,None,0,0,None); aco2,fco=almofada(co_,.011,0,None,0,0,None)
P0,P1=B_["antebraco.L"]; e=(P1-P0).normalized(); LA=(P1-P0).length
for t in(.70,.90): voltas(apu,P0+e*LA*t,e,.0,.4,.0040,.0014,"vivo",ate=.16,n=60,nome="tira_punho")
d=Vector((-.55,.80,-.1)); d=(d-e*d.dot(e)).normalized(); estampa(estrela(0,0,.034),apu,d,e.cross(d).normalized(),-e,P0+e*LA*.80,"vivo",.0030,.005)
d=Vector((-.25,-1,.1)); d=(d-e*d.dot(e)).normalized(); estampa(estrela(0,0,.040),aco2,d,e.cross(d).normalized(),-e,P0+e*.01,"vivo",.0032,.006)
# ---------- fita crepe no punho e na mao direita, e dois dedos presos juntos
P0,P1=B_["antebraco.R"]; eR=(P1-P0).normalized()
for k in range(8): t=.60+.052*k; voltas(pele,P0+eR*LA*t,eR,.012*(1 if k%2 else -1),k*1.3,.0190,.0026+.0011*(k%3),"fitacrepe",ate=.14,nome="fitacrepe")
for l in("R","L"):
    a,b=B_["mao."+l]; m_=(b-a).normalized(); L2=(b-a).length
    for k,(t,i_) in enumerate(((.06,.012),(.24,-.014),(.40,.012)) if l=="R" else ((.10,.008),)): voltas(pele,a+m_*L2*t,m_,i_,k*1.7+.6,.0165,.0026+.0012*(k%2),"fitacrepe",ate=.13,nome="fitacrepe")
exec(open(A_+"/cinturao.py").read())
exec(open(A_+"/cabelos.py").read())
# Pele escondida.
apaga(corpo,lambda v:(v.co.z<.40) or (abs(v.co.x)<.25 and ZC-.06<v.co.z<ZC+.10))
print("PRONTO",len([o for o in sc.objects if o.type=='MESH']),sum(len(o.data.vertices) for o in sc.objects if o.type=='MESH')); bpy.ops.wm.save_as_mainfile(filepath=A_+"/pronto.blend")
