"""Etapa final: veste e arma o Ronin. Grava pronto.blend."""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[A_,A_+"/../oficina"]
import bpy; bpy.ops.wm.open_mainfile(filepath=A_+"/heroi.blend")
from tecido import *
from desenho import *
sc=bpy.context.scene; O=bpy.data.objects; corpo=O["corpo"]
cores({"quimono":"#2c3c60","forro":"#8a3a26","gola":"#d9ceb2","hakama":"#4b443d","faixa":"#a23c26","faixa2":"#7c2c1f","pano":"#cbbd9d","palha":"#c9a35a","palha2":"#a88548","corda":"#8f6f42","laca":"#1d1a20","laca2":"#7d2419","ferro":"#6f6a66","aco":"#aeb6bd","ouro":"#c4964a","couro":"#33262a","tinta_v":"#a3281c","ponto":"#b9c4d6","cabelo":"#d5d1cb","pele":"#c48c66","olho":"#ffffff","aceso":"#7ff0ff"})
traz(A_+"/","hakama","quimono"); hk,qm=O["hakama"],O["quimono"]; B_={b.name:(b.head_local.copy(),b.tail_local.copy()) for b in O["esqueleto"].data.bones}; bpy.context.view_layer.update(); pele=arvore(corpo)
r_=random.Random(5); u_=r_.uniform; ZC=B_["cintura"][0].z; ZP=B_["pescoco"][0].z; CY=-.005; UP=Vector((0,0,1)); TRONCO=("peito","cintura","quadril","pescoco")
q=corpo["cabeca"]; MC=Matrix([q[i*4:i*4+4] for i in range(4)]); RC=MC.to_3x3(); EC=RC.to_scale().x
def junta_arv(*os_):
    vs=[];ps=[]
    for o in os_: b=len(vs); vs+=[v.co.copy() for v in o.data.vertices]; ps+=[tuple(i+b for i in p.vertices) for p in o.data.polygons]
    return BVHTree.FromPolygons(vs,ps)
# ---------- quimono: forro ferrugem, gola larga cruzada, pontos de reforco nos ombros
Lq=bordas(qm); fq=Fora(arvore(qm),pele); grossura(qm,["quimono","forro"],.0045); aq=arvore(qm)
gola=max(Lq,key=lambda l:max(c.z for c in l)); B0,B1=B_["braco.L"]; eb=(B1-B0).normalized()
G=reparte(gola,200); debrum(G,fq,lambda p,B:(fq.find_nearest(p+B*.02)[0]-(p+B*.02)).length<(fq.find_nearest(p-B*.02)[0]-(p-B*.02)).length,.034,"gola",.0058,.0045,alisa=8)
ZA=min(c.z for c in gola if c.y<0); xa=[c.x for c in gola if c.z<ZA+.004][0]; af_=[fq.ray_cast(Vector((x,-1,z)),FR,2)[0] for x,z in((xa+.030,ZA+.055),(xa,ZA),(xa-.045,ZA-.060),(xa-.095,ZA-.130),(xa-.13,ZA-.175))]
af_=[p for p in af_ if p]; fita(af_,fq,.0185,"gola",.0066,longe=.06,afina=False,nome="debrum",lados=7)
for l in Lq:
    if l is not gola and max(abs(c.x) for c in l)>.25:
        s=1 if l[0].x>0 else -1; e_=Vector((s*eb.x,eb.y,eb.z)); debrum(reparte(l,90),fq,lambda p,B,e_=e_:B.dot(e_)<0,.024,"faixa2",.0040,alisa=5)
for s in(1,-1):
    for i in range(9):
        for j in range(7):
            x=s*(.075+.019*i+.0095*(j%2)); z=ZP+.03-.021*j; h=fq.ray_cast(Vector((x,.7,z)),TR,.75)
            if h[0] and h[1].y>.25: a=h[0]; [fita([a+d*.0052,a-d*.0052],fq,.0011,"ponto",.0010,n=3,afina=False,lados=3) for d in(Vector((1,0,0)),UP)]
# ---------- hakama com debrum gasto, remendo e tabua nas costas
Lh=bordas(hk); fh=Fora(arvore(hk),pele); grossura(hk,["hakama","forro"],.0045); ah=arvore(hk)
for l in Lh:
    if max(c.z for c in l)<.45: debrum(reparte(l,150),fh,lambda p,B:B.z>0,.016,"faixa2",.0030,alisa=3)
def remenda(pts,mat,arv,larg=.0016):
    P=[arv.ray_cast(Vector((x,-1,z)),FR,2)[0] for x,z in pts]
    for k in range(9): t=k/8; fita([P[0].lerp(P[1],t),P[3].lerp(P[2],t)],arv,(P[0]-P[1]).length/10,mat,.0016,longe=.05,afina=False)
    for a,b in zip(P,P[1:]+P[:1]):
        for k in range(7): q=a.lerp(b,(k+.5)/7); d=(b-a).normalized().cross(FR); fita([q-d*.006,q+d*.006],arv,larg,"gola",.0026,longe=.05,n=3,afina=False)
remenda([(-.215,.62),(-.130,.635),(-.125,.52),(-.205,.505)],"faixa2",fh)
# ---------- faixa da cintura
base_=[aq,ah]; 
def volta_(z,alt,g0,incl,folga,mat,pregas=2.6):
    R=cintura(z,CY,[ah,arvore_t],alt=alt*.8); n=len(R); A=[]
    for i in range(n+1):
        a=math.tau*(i%n)/n; g=360*(i%n)/n; dz=incl*math.sin(a+g0); L=[]
        for k in range(13):
            u=k/12*2-1; am_=(.0028*math.sin(u*math.pi*pregas+1.6*math.sin(a*2+g0)+g0)+.0012*math.sin(a*11+u*4+g0))*(1-u**4); L.append(na_cintura(R,CY,z+dz+u*alt*(1+.08*math.sin(a*3+g0)),g,folga+(.0060*(1-u**6) if 0<k<12 else -.006)+am_))
        A.append([na_cintura(R,CY,z+dz-alt*.8,g,-.045)]+L+[na_cintura(R,CY,z+dz+alt*.8,g,-.045)])
    return loft("faixa",A,mat,fecha=False)
arvore_t=BVHTree.FromPolygons([v.co.copy() for v in qm.data.vertices],[tuple(p.vertices) for p in qm.data.polygons if abs(p.center.x)<.19])
volta_(ZC+.000,.040,.6,.005,.004,"faixa"); volta_(ZC+.040,.030,2.4,.008,.006,"faixa2",2.1); volta_(ZC+.016,.024,5.2,.012,.010,"faixa",2.2)
fx=[o for o in O if o.type=='MESH' and o.name.startswith("faixa")]; af=junta_arv(*fx); Rf=cintura(ZC+.010,CY,[af],alt=.012)
corda([na_cintura(Rf,CY,ZC+.012+.004*math.sin(math.radians(g)*2),g,.0045) for g in range(0,361,8)],.0060,"corda")
def tira(p0,lado,L,larg,arvs,mat,dirz,g0=0,abre=.25,folga=.006,esp=.0035):
    """Ponta de pano pendurada, com pregas e a barra rasgada."""
    A=[]; n=30; m=11
    for i in range(n+1):
        t=i/n; w=larg*(.55+.45*suave(0,.25,t)+abre*t); li=[]
        for k in range(m):
            u=k/(m-1)*2-1; z=p0.z-L*t*(1-.10*math.sin(k*2.1+g0)*(t>.93)-.05*abs(math.sin(k*3.7+g0))*(t>.93)); x=p0.x+lado*w*u+.012*math.sin(t*3.2+g0)*t; y=None
            for ar in arvs:
                q=ar.ray_cast(Vector((x,-dirz,z)),Vector((0,dirz,0)),2)[0]
                if q and (y is None or (q.y-y)*dirz<0): y=q.y
            y=p0.y if y is None or t<.06 else y; li.append(Vector((x,y-dirz*(folga+.0065*(1+math.sin(u*5.2+g0+t*1.5))*suave(0,.3,t)),z)))
        A.append(li)
    for _ in range(5): A=[[(A[max(0,i-1)][k]+2*A[i][k]+A[min(n,i+1)][k])/4 if 0<i<n else A[i][k] for k in range(m)] for i in range(n+1)]
    o=loft("tira",A,mat,fecha=False); mod(o,'SUBSURF',levels=1); mod(o,'SOLIDIFY',thickness=esp,offset=0); return o
pn=na_cintura(Rf,CY,ZC-.004,-24,.010); tira(pn+Vector((.022,0,0)),1,.36,.030,[ah],"faixa",1,.7,.12,folga=.013); tira(pn-Vector((.030,-.004,0)),1,.25,.024,[ah],"faixa2",1,2.7,.16,folga=.011)
A=[anel(base(pn+Vector((.030*math.cos(a),-.010,.016*math.sin(a))),Vector((-math.sin(a),0,math.cos(a))),(0,1,0)),.014,.016,12) for a in[math.tau*i/18 for i in range(19)]]; loft("tira",A,"faixa2")
# ---------- bainha de laca na cintura, do lado esquerdo
b0=na_cintura(Rf,CY,ZC+.030,62,.034); d_b=Vector((.24,.86,-.45)).normalized(); ini=b0-d_b*.20; Xb=Vector((0,-.46,-.88)); Xb=(Xb-d_b*Xb.dot(d_b)).normalized(); LB=.80; A=[]; sc["quadro_bainha"]=[*ini,*d_b]
pb=lambda t:ini+d_b*LB*t-Xb*(-.060*4*t*(1-t)*.6)
for i in range(41):
    t=i/40; T=(pb(min(1,t+.01))-pb(max(0,t-.01))).normalized(); k=1-.18*t+(.10 if t<.03 else 0); k*=1 if t<.97 else .72; A.append(anel(base(pb(t),T,Xb),.0245*k,.0158*k,20,2.3))
loft("bainha",A,"laca",tampa=True)
def cinta(t,l,mat,f=1.12):
    A=[]
    for dt,g in((-l,1.0),(-l*.9,f),(l*.9,f),(l,1.0)): T=(pb(t+.01)-pb(t-.01)).normalized(); k=1-.18*t; A.append(anel(base(pb(t+dt),T,Xb),.0245*k*g,.0158*k*(g+.06*(g>1)),20,2.3))
    return loft("bainha",A,mat,tampa=False)
cinta(.022,.020,"ouro",1.16); cinta(.965,.030,"ferro",1.14); cinta(.62,.012,"ouro",1.10); cinta(.68,.006,"ouro",1.10)
for k in range(7): cinta(.36+.017*k,.0075,"faixa2",1.13+.02*(k%2))
p=pb(.40); corda([p+Xb*.030,p+Xb*.055+Vector((0,.02,-.05)),p+Xb*.045+Vector((.01,.06,-.13)),p+Xb*.03+Vector((.012,.075,-.20))],.0060,"corda",volta=.018)
# ---------- ombreira de laminas no ombro esquerdo, amarrada com cordao
def ombreira():
    aa=junta_arv(qm,corpo); X_=Vector((1,0,.42)); X_=(X_-eb*X_.dot(eb)).normalized(); Y_=eb.cross(X_); N=36; NL=9; T0=-.030; PASSO=.050
    R=[]
    for i in range(N+1):
        a=math.radians(-86+172*i/N); d=X_*math.cos(a)+Y_*math.sin(a); r=0
        for t in(.0,.03,.06,.09,.12,.15): h=aa.ray_cast(B0+eb*t+d*.4,-d,.4)[0]; r=max(r,(h-(B0+eb*t)).length if h else 0)
        R.append(min(r,.135))
    for _ in range(6): R=[(R[max(0,i-1)]+2*R[i]+R[min(N,i+1)])/4 for i in range(N+1)]
    for f in range(4):
        A=[]; ab=1-.10*f*0
        for i in range(N+1):
            u=i/N*2-1; a=math.radians(86*u*(1-.05*f)); d=X_*math.cos(a)+Y_*math.sin(a); r=R[i]+.010+.0045*f; g=abs(math.sin(math.pi*NL*i/N))**.35; dente=.008*(1-abs(((i/N*NL)%1)*2-1))
            t0=T0+PASSO*f; pt=lambda t,k:B0+eb*(t+.012*u*u)+d*(r+k); A.append([pt(t0-.006,-.004),pt(t0-.004,.001*g+.001),pt(t0+.010,.003*g+.004),pt(t0+.036,.004*g+.008),pt(t0+.056+dente,.003*g+.010),pt(t0+.058+dente,.004),pt(t0+.030,.002)])
        o=loft("ombreira",A,"laca2" if f%2==0 else "laca",fecha=False)
    ao=junta_arv(*[o for o in sc.objects if o.name.startswith("ombreira")])
    for i in range(NL):
        u=(i+.5)/NL*2-1
        for f in range(4):
            a=math.radians(86*u*(1-.05*f)); d=X_*math.cos(a)+Y_*math.sin(a); r=R[int((i+.5)/NL*N)]+.020+.0045*f; t0=T0+PASSO*f; q0=B0+eb*(t0+.012*u*u+.012)+d*r; q1=B0+eb*(t0+.012*u*u+.030)+d*(r+.003)
            for sx in(1,-1): w=(eb.cross(d))*.0045*sx; fio([q0+w,(q0+q1)/2-w*.2+d*.002,q1-w],.0019,"gola",5,"laco",5)
    # Alca que atravessa o peito.
    alto=B0-eb*.035+X_*.105; torno([(.0001,.007),(.010,.006),(.013,.002),(.013,-.004)],"ouro",base(alto,X_,eb),16,"laco")
ombreira()
arv_s=junta_arv(qm); 
# ---------- chapeu de palha nas costas, com o circulo pintado
YB=max((aq.ray_cast(Vector((x,.8,z)),TR,1)[0] or Vector((0,.12,0))).y for x in(-.08,0,.08) for z in(ZP-.20,ZP-.05)); CH=Vector((0,YB+.036,ZP-.145)); EH=Vector((0,.955,-.30)).normalized(); MH=base(CH,EH,(1,0,0)); RH=.250; ALT=.105
def raio_h(a): return RH*(1+.012*math.sin(a*5+1)+.010*math.sin(a*13)-.13*math.exp(-((a-3.95)/.16)**2)-.06*math.exp(-((a-1.2)/.09)**2))
def pt_h(a,t,k=0):
    r=raio_h(a)*t; z=ALT*max(0,1-t)**.92-.016*t*t; z+=.0024*abs(math.sin(t*24*math.pi/2))+.0014*math.sin(a*48+(int(t*24)%2)*math.pi)*suave(.1,.3,t); return MH@Vector((r*math.cos(a),r*math.sin(a),z+k))
NA=144; A=[[pt_h(math.tau*i/NA,max(.002,t/48)) for i in range(NA)] for t in range(49)]; A+=[[pt_h(math.tau*i/NA,1.005,-.006) for i in range(NA)]]+[[pt_h(math.tau*i/NA,max(.002,t/12),-.010) for i in range(NA)] for t in range(12,-1,-1)]
loft("chapeu",A,"palha"); fio([pt_h(math.tau*i/120,.992,-.002) for i in range(121)],.0052,"palha2",240,"chapeu",8); ach=arvore([o for o in sc.objects if o.name.startswith("chapeu")][0])
torno([(.0001,.012),(.012,.009),(.020,.0),(.020,-.006)],"palha2",MH@Matrix.Translation((0,0,ALT)),20,"chapeu")
for a0,a1,r0,w in((100,402,.560,.0150),(112,392,.600,.0085),(125,380,.520,.0085),(96,300,.585,.0110),(140,410,.545,.0060),(395,428,.575,.0040)):
    fita([pt_h(math.radians(a0+(a1-a0)*k/40),r0+.012*math.sin(k*.31),.004) for k in range(41)],ach,w*1.25,"tinta_v",.0012,n=90,longe=.05,lados=7,treme=.004)
for x in range(26): a=u_(0,math.tau); fio([pt_h(a,.97),pt_h(a+.01,1.03,-.004),pt_h(a+u_(-.03,.03),1.07+u_(0,.05),-.012)],lambda t:.0016*(1-.5*t),"palha2",5,"chapeu",5)
# Cordao do chapeu: por cima dos ombros ate um no no peito.
at_=junta_arv(qm,corpo)
def sob(p,f): h=at_.find_nearest(Vector(p)); return h[0]+(h[1] if h[1].dot(Vector(p)-h[0])>=0 else -h[1])*f
nz=at_.ray_cast(Vector((.012,-1,ZP-.075)),FR,2)[0]+Vector((0,-.008,0))
for s in(1,-1): corda([pt_h(math.pi/2+s*-.75,.80,-.010),sob((s*.095,.075,ZP+.045),.010),sob((s*.088,.0,ZP+.055),.009),sob((s*.074,-.070,ZP-.005),.009),nz],.0052,"corda",volta=.018)
for a in(0,1): torno([(.0001,.010),(.0085,.006),(.0095,-.003),(.0001,-.010)],"corda",Matrix.Translation(nz+Vector((0,0,-.012*a))),12,"corda")
for x,L in((-.008,.060),(.010,.085)): corda([nz,nz+Vector((x,-.006,-.030)),nz+Vector((x*1.6,-.004,-L))],.0042,"corda",volta=.016)
# ---------- bracadeira com tres celulas no antebraco direito; faixas no esquerdo e nas maos
P0,P1=B_["antebraco.R"]; e=(P1-P0).normalized(); La=(P1-P0).length; fora=Vector((-.80,-.35,.30)); fora=(fora-e*fora.dot(e)).normalized(); lat=e.cross(fora)
A=[]
for i in range(15):
    t=.28+.58*i/14; c=P0+e*La*t; L=[]
    for k in range(25):
        a=math.radians(-112+224*k/24); d=fora*math.cos(a)+lat*math.sin(a); h=pele.ray_cast(c+d*.2,-d,.2)[0]; L.append(c+d*((h-c).length+.006+.004*(i in(0,1,13,14))+.0035*abs(math.sin(k*math.pi/6))))
    A.append(L)
for _ in range(2): A=[[(A[max(0,i-1)][k]+2*A[i][k]+A[min(14,i+1)][k])/4 for k in range(25)] for i in range(15)]
o=loft("bracadeira",A,"laca",fecha=False); mod(o,'SOLIDIFY',thickness=.0045,offset=1); abr=arvore(o)
for i,t in enumerate((.42,.56,.70)): c=P0+e*La*t; h=abr.ray_cast(c+fora*.2,-fora,.2)[0]; Mb=base(h,fora,e); torno([(.021,-.004),(.0225,.004),(.0195,.008),(.0150,.008),(.0140,.003),(.0001,.003)],"ferro",Mb@Matrix.Diagonal((.78,1,1,1)),24,"bracadeira"); torno([(.0135,.002),(.0125,.0072),(.0001,.0086)],"aceso",Mb@Matrix.Diagonal((.78,1,1,1)),20,"celula")
for t in(.33,.82): voltas(junta_arv(corpo,o),P0+e*La*t,e,.002,.4,.0070,.0030,"couro",ate=.14,n=44,max_=1.7,nome="bracadeira")
P0L,P1L=B_["antebraco.L"]; eL=(P1L-P0L).normalized()
for k in range(9): t=.34+.074*k; voltas(pele,P0L+eL*La*t,eL,.013*(1 if k%2 else -1),k*1.3,.0170,.0026+.0012*(k%3),"pano",nome="atadura")
for l in("L","R"):
    a,b=B_["mao."+l]; m_=(b-a).normalized(); L2=(b-a).length
    for k,(t,i_) in enumerate(((.08,.010),(.26,-.012),(.44,.010))): voltas(pele,a+m_*L2*t,m_,i_,k*1.7+.6,.0135,.0026+.0012*(k%2),"pano",ate=.10,nome="atadura")
# ---------- faixas nas canelas e sandalia de palha
for l,s in(("L",1),("R",-1)):
    a,b=B_["canela."+l]; e=(b-a).normalized(); L=(b-a).length
    for k in range(8): t=.50+.062*k; voltas(pele,a+e*L*t,e,.014*(1 if k%2 else -1),k*1.27,.0185,.0030+.0012*(k%2),"pano",ate=.14,n=48,max_=1.9,nome="polaina")
    ap=junta_arv(corpo); pts=[Vector((v.co.x,v.co.y)) for v in corpo.data.vertices if v.co.x*s>.05 and v.co.z<.060]
    from mathutils.geometry import convex_hull_2d
    H=[pts[i] for i in convex_hull_2d(pts)]; cen=sum(H,Vector((0,0)))/len(H); H=reparte([Vector((*(p+(p-cen).normalized()*.0080),0)) for p in H],56)
    for _ in range(2): H=[(H[i-1]+2*H[i]+H[(i+1)%56])/4 for i in range(56)]
    andar=lambda z,k:[Vector((cen.x+(p.x-cen.x)*k,cen.y+(p.y-cen.y)*k,z)) for p in H]
    for v in corpo.data.vertices:
        if v.co.x*s>.05: v.co.z+=.0190*suave(.20,.06,v.co.z)
    corpo.data.update(); ap=junta_arv(corpo)
    loft("sola",[andar(.0005,.94),andar(.002,.985),andar(.012,1.0),andar(.0215,.985),andar(.0225,.93),andar(.0225,.5)],"palha2",tampa=True)
    for z,k in((.0062,1.005),(.0165,1.0)): P=andar(z,k); P=P[30:]+P[:30]; corda(P+[P[0]],.0068,"palha",volta=.020,nome="sola")
    fr=min(p.y for p in H); tz=max(p.y for p in H); sb=lambda x,y,z,f=.005:(lambda h:h[0]+h[1]*f)(ap.find_nearest(Vector((x,y,z)))); lado_=lambda y,q:min((p for p in H if (p.x-cen.x)*q>0),key=lambda p:abs(p.y-y))
    pv=Vector((cen.x-s*.012,fr+.050,.070))
    for q_ in(1,-1):
        P=lado_(fr+.150,q_); corda([sb(*pv),sb(cen.x+q_*.024,fr+.090,.10),sb(cen.x+q_*.046,fr+.125,.075),Vector((P.x-q_*.002,P.y,.018))],.0058,"faixa",volta=.018,nome="sola")
        P=lado_(tz-.075,q_); Q=B_["canela."+l][1]; corda([Vector((P.x-q_*.002,P.y,.018)),sb(cen.x+q_*.045,tz-.085,.080),sb(Q.x+q_*.03,Q.y-.05,.135),sb(Q.x-q_*.004,Q.y-.07,.145)],.0058,"faixa",volta=.018,nome="sola")
    voltas(ap,B_["canela."+l][1]+UP*.055,UP,.004,.5,.0075,.0045,"faixa",ate=.12,n=44,nome="sola")
exec(open(A_+"/cabelos.py").read())
exec(open(A_+"/espada.py").read())
pe_z=.29; apaga(corpo,lambda v:(pe_z<v.co.z<ZC+.10 and abs(v.co.x)<.30))
print("PRONTO",len([o for o in sc.objects if o.type=='MESH']),sum(len(o.data.vertices) for o in sc.objects if o.type=='MESH')); bpy.ops.wm.save_as_mainfile(filepath=A_+"/pronto.blend")
