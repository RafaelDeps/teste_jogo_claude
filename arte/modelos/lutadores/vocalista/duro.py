"""Etapa final: veste o Vocalista: aba rasgada, gola alta, ombreiras de espeto, gargantilha de tela de amplificador, braceletes, botas de
plataforma e cadarco vermelho. Grava pronto.blend."""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[A_,A_+"/../oficina"]
import bpy; bpy.ops.wm.open_mainfile(filepath=A_+"/heroi.blend")
from tecido import *
from desenho import *
from medidas import *
sc=bpy.context.scene; O=bpy.data.objects; corpo=O["corpo"]
cores({"casaco":"#231d2b","forro":"#a5122a","calca":"#5e1424","couro":"#1f1a26","couro2":"#3a3040","osso":"#ece2cf","sola":"#1a161f","ferro":"#8f8c9a","ferro2":"#57535f","tela":"#6c6878","cadarco":"#e0243c","aceso":"#ff3040","pele":"#c9b2c0","olho":"#ffffff","cabelo":"#1c1822"})
traz(A_+"/","calca","casaco","bota"); cl,ca,bo=(O[n] for n in("calca","casaco","bota"))
B_={b.name:(b.head_local.copy(),b.tail_local.copy()) for b in O["esqueleto"].data.bones}; bpy.context.view_layer.update(); pele=arvore(corpo)
r_=random.Random(5); u_=r_.uniform; UP=Vector((0,0,1)); CY=-.018; ZC=B_["cintura"][0].z; ZP=B_["pescoco"][0].z; P0,P1=B_["antebraco.L"]; LA=(P1-P0).length; EA=(P1-P0)/LA; BX=B_["braco.L"][0]; EB=(B_["braco.L"][1]-BX).normalized()
def densa(o,maior,vezes=1):
    bm=bmesh.new(); bm.from_mesh(o.data)
    for _ in range(vezes): bmesh.ops.subdivide_edges(bm,edges=[x for x in bm.edges if x.calc_length()>maior],cuts=1,use_grid_fill=True); bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>4])
    bm.to_mesh(o.data); bm.free()
def espeto(p,n,comp,r,nome_,mat="osso",curva_=0,rumo=None,m=8):
    """Espeto de quina com base de rebite; curva_ entorta para rumo."""
    n=n.normalized(); ru=rumo or UP; A=[anel(base(p-n*.003,n),r*1.35,r*1.35,m),anel(base(p+n*.004,n),r*1.30,r*1.30,m),anel(base(p+n*.006,n),r,r,m)]
    for t in(.35,.7,.93,1): A.append(anel(base(p+n*(.006+comp*t)+ru*curva_*t*t,n+ru*curva_*t/comp if comp else n),r*(1-t)**.85+.0004,r*(1-t)**.85+.0004,m))
    return loft(nome_,A,mat,tampa=True)
# ---------- calca de couro com cadarco cruzado do lado de fora da coxa
fcl=Fora(arvore(cl),pele); densa(cl,.007); grossura(cl,["calca"],.0036); acl=arvore(cl)
C0,C1=B_["coxa.L"]
def lateral(s,z,dy):
    # Lado de fora, virado um pouco para a frente: assim o casaco aberto nao esconde.
    c=C0.lerp(C1,(C0.z-z)/(C0.z-C1.z)); d=Vector((s*math.cos(.95),-math.sin(.95),0)); l=Vector((s*math.sin(.95),math.cos(.95),0)); return fcl.ray_cast(Vector((s*c.x,c.y,z))+d*.5+l*dy,-d,1)
Z=[1.045-.047*i for i in range(12)]
for s in(1,-1):
    ta=[lateral(s,1.075-.018*i,0) for i in range(31)]; fita([h[0] for h in ta if h[0]],fcl,.021,"couro",.0022,.012,afina=False,longe=.05,nome="tira_l",lados=5)
    for i,z in enumerate(Z):
        for k in(1,-1):
            h=lateral(s,z,.020*k)
            if h[0]: torno([(.0020,.002),(.0060,.0030),(.0056,.0048),(.0022,.0050)],"ferro",base(h[0],h[1],UP),8,"ilhos")
        if i<len(Z)-1:
            for k in(1,-1):
                P=[lateral(s,z+(Z[i+1]-z)*t,.020*k*(1-2*t)) for t in(0,.25,.5,.75,1)]; P=[h[0]+h[1]*(.0062+.0020*(k>0)) for h in P if h[0]]
                if len(P)>2: fio(P,.0032,"cadarco",6,"cadarco",5)
# ---------- casaco: tronco, aba em duas caudas rasgadas, gola alta
Lc=bordas(ca); densa(ca,.0060,2); fca=Fora(arvore(ca),pele); grossura(ca,["casaco","forro"],.006,rim=0); aca=arvore(ca); print("LACOS",[(len(l),tuple(round(x,2) for x in sum(l,Vector())/len(l))) for l in Lc])
for l in Lc:
    m=sum(l,Vector())/len(l)
    if abs(m.x)>.1: debrum(reparte(l,110),fca,lambda p,B,m=m:B.dot(Vector((p.x-m.x,p.y-m.y,p.z-m.z)))>0,.016,"couro2",.0055,.004,alisa=5,nome="debrum")
    else:
        for s in(1,-1):
            f=sorted([c for c in l if c.y<-.02 and c.x*s>.03 and ZC+.01<c.z<ZP-.035],key=lambda c:c.z); debrum(reparte(f,60,False),fca,lambda p,B,s=s:B.x*s>0,.020,"couro2",.0055,.004,fecha=False,alisa=5,nome="debrum")
            for i in range(5):
                p=reparte(f,60,False)[8+10*i]; h=fca.find_nearest(p+Vector((s*.012,0,0))); torno([(.0001,.0135),(.0060,.0095),(.0085,.0052),(.0085,0)],"osso",base(h[0]+h[1]*.004,h[1],UP),8,"tacha")
atr=BVHTree.FromPolygons([v.co.copy() for v in ca.data.vertices],[tuple(p.vertices) for p in ca.data.polygons if abs(p.center.x)<.220])
ZT=ZC+.030; RW=cintura(ZC+.006,CY,[atr],alt=.006); nt,nv=288,72; G0,G1=52,308; Z0=.30; RR=[cintura(z,CY,[acl],alt=.02) for z in [Z0+.05*i for i in range(20)]]; RAI=[]; vs=[]
def barra(g):
    """Pontas compridas e rasgadas; a fenda de tras separa as duas caudas."""
    k=abs(g-180); d=abs(((g*.0466)%1)-.5)*2; return .400+.20*(1-suave(70,128,k)*0-suave(0,60,k))*0+.13*suave(60,128,k)+.105*d**1.3+.020*noise.noise(Vector((g*.09,3,0)))
for i in range(nt+1):
    t=i/nt; g=G0+(G1-G0)*t; a=math.radians(g); fim=barra(g); r0=(na_cintura(RW,CY,0,g,0)-Vector((0,CY,0))).length; RAI.append([]); fe=math.exp(-((g-180)/5)**2)
    for k in range(nv+1):
        z=ZT+(fim-ZT)*k/nv; q=ZT-z; f=max(0,min(18.99,(z-Z0)/.05)); m=int(f); perna=max((na_cintura(RR[x],CY,0,g+dg,0)-Vector((0,CY,0))).length for x in(max(0,m-1),m,m+1) for dg in(-8,0,8))
        r=max(r0-.014+.27*max(0,q-.02),(perna+.022)*suave(.02,.10,q))+.017*math.sin(a*6+.9*math.sin(a*2+1)+q*.9)*suave(.05,.35,q); RAI[-1].append((r,a,z))
RG=[[x[0] for x in l] for l in RAI]
for _ in range(22): RG=[[(RG[max(0,i-1)][k]+RG[min(nt,i+1)][k]+RG[i][max(0,k-1)]+RG[i][min(nv,k+1)])/4 if 6<k else RG[i][k] for k in range(nv+1)] for i in range(nt+1)]
for l,m_ in zip(RAI,RG): vs+=[Vector((0,CY,z))+Vector((math.sin(a),-math.cos(a),0))*r for (_,a,z),r in zip(l,m_)]
fs=[(i*(nv+1)+k,(i+1)*(nv+1)+k,(i+1)*(nv+1)+k+1,i*(nv+1)+k+1) for i in range(nt) for k in range(nv) if not(i in(nt//2-1,nt//2) and ZT-RAI[i][k][2]>.10)]
ab=obj("aba",vs,fs,"casaco",normal=False); densa(ab,.0090); fab=Fora(arvore(ab),acl); grossura(ab,["casaco","forro"],.006,offset=0)
# Cos do casaco: tira grossa com tachas que esconde a costura entre o tronco e a aba.
A=[]
for i in range(91): g=50+260*i/90; A.append([na_cintura(RW,CY,ZC-.004+z,g,f) for z,f in((-.024,-.006),(-.024,.008),(-.018,.012),(.018,.012),(.024,.008),(.024,-.006))])
loft("cos",A,"couro2",tampa=True)
for g in range(60,301,20): p=na_cintura(RW,CY,ZC-.004,g,.011); d=Vector((math.sin(math.radians(g)),-math.cos(math.radians(g)),0)); torno([(.0001,.0125),(.0060,.0085),(.0088,.0040),(.0088,0)],"osso",base(p,d,UP),6,"tacha")
# Cinto largo com fivela de placa e dois cintos frouxos por cima da aba.
Rc=cintura(CINTO,CY,[acl],alt=.03)
def cinta(R,z0,cai,h,mat,nome_,f0=.0035):
    A=[]
    for i in range(97): g=360*(i%96)/96; A.append([na_cintura(R,CY,z0+z+cai(g),g,f0+f) for z,f in((-h,-.004),(-h,.004),(-h*.8,.0065),(h*.8,.0065),(h,.004),(h,-.004))])
    loft(nome_,A,mat,fecha=False); return lambda g,z=0,f=.010:(na_cintura(R,CY,z0+z+cai(g),g,f0+f),Vector((math.sin(math.radians(g)),-math.cos(math.radians(g)),0)))
no=cinta(Rc,CINTO,lambda g:-.014*math.cos(math.radians(g)),.022,"couro","cinto")
for g in range(18,346,15):
    if not 16<=min(g,360-g)<58: continue
    p,d=no(g,0,.0065); torno([(.0001,.0115),(.0055,.0075),(.0080,.0035),(.0080,0)],"osso",base(p,d,UP),6,"tacha")
p,d=no(0,0,.008); M=base(p,d,UP.cross(d)); placa("fivela",[(-.050,-.022),(-.034,-.040),(.034,-.040),(.050,-.022),(.050,.022),(.034,.040),(-.034,.040),(-.050,.022)],.008,"ferro",M,.002)
# Na fivela, a onda da voz: barras de altura diferente.
for i,h in enumerate((.010,.020,.028,.016,.026,.018,.009)): x=-.033+.011*i; placa("fivela",[(-h,x-.0034),(h,x-.0034),(h,x+.0034),(-h,x+.0034)],.0115,"aceso" if i==3 else "ferro2",M,.0008)
no2=cinta([r+.012 for r in Rc],CINTO-.035,lambda g:-.030*math.sin(math.radians(g+20)),.011,"couro2","cinto2")
def corrente(pts,elo,grosso,mat,nome_):
    comp=sum((a-b).length for a,b in zip(pts,pts[1:])); n=max(2,int(comp/(elo*1.55))); c=curva(pts,n*2)
    for i in range(n):
        a,b=c[2*i],c[2*i+2]; m=(a+b)/2; T=(b-a).normalized(); X=T.cross(Vector((.3,1,.2))).normalized(); X=Matrix.Rotation(math.radians(90*(i%2)),3,T)@X; fio([m+T*(elo*1.12*math.sin(t))+X*(elo*.66*math.cos(t)) for t in[math.tau*k/10 for k in range(11)]],grosso,mat,10,nome_,5)
a_,d1=no(40,-.01,.014); b_,d2=no(322,-.01,.014); mm=(a_+b_)/2+Vector((0,-.030,-.120)); corrente([a_,a_.lerp(mm,.5)+Vector((0,-.012,-.035)),mm,b_.lerp(mm,.5)+Vector((0,-.012,-.035)),b_],.0150,.0032,"ferro","corrente_c")
# Gola: tira alta e dura, em pe, com ponta para fora.
cg=cintura(ZP+.008,.010,[aca],alt=.012); A=[]; ng=60
for i in range(ng+1):
    g=46+(314-46)*i/ng; q=min(i,ng-i)/ng*2; alt=.055+.055*suave(1,.0,q)*suave(0,.10,q)+.022*suave(.5,1,q); abre=.030+.020*suave(1,.1,q); L=[]
    for mais,z in((.000,-.022),(.010,-.010),(.012+abre*.35,alt*.5),(.012+abre,alt),(.006+abre,alt+.004),(-.002+abre*.8,alt-.002),(-.002+abre*.2,alt*.45),(-.006,-.014)): L.append(na_cintura(cg,.010,ZP+.008+z,g,mais-.008))
    A.append(L)
go=loft("gola",A,"casaco",tampa=True)
for i in range(4,ng-3,4): p=(A[i][3]+A[i][4])/2; g=math.radians(46+(314-46)*i/ng); espeto(p+Vector((0,0,-.012)),Vector((math.sin(g),-math.cos(g),.35)),.020,.0060,"espeto_g",m=6)
# ---------- ombreiras: placas de couro que se cobrem, com espetos de osso; a esquerda dele e maior
X_=Vector((0,-1,0))
for s,gr in((1,1.0),(-1,.72)):
    C=Vector((BX.x*s,BX.y,BX.z)); ax=Vector((EB.x*s,EB.y,EB.z)); Y=ax.cross(X_).normalized(); Y=Y if Y.x*s>0 else -Y; Y=(Y+UP*.35).normalized(); Y=(Y-ax*Y.dot(ax)).normalized()
    par_=lambda a,u,r:C+ax*u+(Y*math.cos(a)+X_*math.sin(a))*r
    for j in range(3 if s>0 else 2):
        u0,u1=-.075+.052*j,.000+.056*j; r0=.094+.012*(2-j)*gr; f=[]
        for i in range(23):
            a=-1.45+2.90*i/22; b=suave(0,.15,min(i,22-i)/22); l=[]; m=[]
            for k in range(7): v=k/6; r=r0+.013*v+.010*math.sin(math.pi*v)*b; u=u0+(u1-u0)*v*(.80+.20*b); l.append(par_(a,u,r)); m.append(par_(a,u,r-.007))
            f.append(l+m[::-1])
        loft("ombreira",f,"couro" if j%2==0 else "couro2",tampa=True); fio([par_(-1.45+2.90*i/22,u0+(u1-u0)*(.80+.20*suave(0,.15,min(i,22-i)/22)),r0+.012) for i in range(23)],.0036,"ferro",30,"ombreira",5)
        for a in((-.95,-.32,.32,.95) if j==0 else(-.62,0,.62)):
            L=(.105 if j==0 else .070)*gr*(1.15-.35*abs(a)); p=par_(a,(u0+u1)/2,r0+.012); espeto(p,(par_(a,0,1)-par_(a,0,0)).normalized()+UP*.25,L,.0135*(.75+.25*gr),"espeto",curva_=.020,m=7)
# ---------- braceletes de couro ate o cotovelo, com tres fileiras de espetos
for s,l in((1,"L"),(-1,"R")):
    A0,A1=B_["antebraco."+l]; e=(A1-A0).normalized(); L_=(A1-A0).length; X=e.cross(Vector((0,1,0))).normalized(); Y=e.cross(X)
    for i in range(9 if s>0 else 6): t=(.30 if s>0 else .50)+.070*i; voltas(pele,A0+e*L_*t,e,0,.2,.0235,.0060+.0012*(i%2),"couro",ate=.14,n=44,max_=1.6,nome="bracelete")
    for j in range(4 if s>0 else 2):
        t=(.37 if s>0 else .60)+(.145 if s>0 else .20)*j; c=A0+e*L_*t
        for k in range(8):
            a=math.tau*(k+.5*(j%2))/8; d=X*math.cos(a)+Y*math.sin(a); h=pele.ray_cast(c,d,.14)
            if h[0]: espeto(h[0]+d*.010,d,.030 if s>0 else .022,.0075,"espeto_b","ferro" if s<0 else "osso",m=6)
    # Luva sem dedo de tiras.
    W,T=B_["mao."+l]; em=(T-W).normalized()
    for t,lg in((.10,.018),(.40,.016)): voltas(pele,W+(T-W)*t,em,.004,.3,lg,.0045,"couro",ate=.14,n=44,max_=1.7,nome="luva")
# ---------- botas de plataforma com cinco fivelas
def botas():
    Lb=bordas(bo); fbo=Fora(arvore(bo),pele); grossura(bo,["couro"],.006); abo=arvore(bo)
    for l in Lb: debrum(reparte(l,70),fbo,lambda p,B:B.z<0,.024,"couro2",.006,.005,alisa=5,nome="cano")
    pe=[v.co for v in bo.data.vertices if v.co.z<.065]; m=sum(pe,Vector())/len(pe); pts=[]
    for i in range(48):
        a=math.tau*i/48; q_=[(p-m).xy for p in pe if abs((math.atan2((p-m).y,(p-m).x)-a+math.pi)%math.tau-math.pi)<.12]; pts.append(max((q.length for q in q_),default=.05))
    pts=[(pts[i-1]+2*pts[i]+pts[(i+1)%48])/4+.006 for i in range(48)]; an=lambda z,f,d=0:[Vector((m.x+math.cos(math.tau*i/48)*(pts[i]+f+(d if i%4<2 else 0)),m.y+math.sin(math.tau*i/48)*(pts[i]+f+(d if i%4<2 else 0)),z)) for i in range(48)]
    loft("sola",[an(0,-.004),an(.002,.002,.006),an(.030,.004,.006),an(.032,.004),an(.060,.005),an(.066,-.003)],"sola",tampa=True); fio([p for p in an(.046,.0065)]+[an(.046,.0065)[0]],.0034,"cadarco",48,"sola",5)
    J,K_=B_["canela.L"]; e=(K_-J).normalized()
    for i,z in enumerate((.445,.375,.305,.235,.150)):
        c=J.lerp(K_,(J.z-z)/(J.z-K_.z)); voltas(abo,c,(e+Vector((0,.45 if z<.17 else 0,0))).normalized(),.004,.3,.0135,.0150,"couro2",ate=.20,n=44,max_=1.8,nome="tira_b"); h=abo.ray_cast(c+Vector((.22,-.16,0)),Vector((-.22,.16,0)).normalized(),.5)
        if h[0]: M=base(h[0]+h[1]*.0145,h[1],UP); placa("fivela_b",[(-.019,-.017),(.019,-.017),(.019,.017),(-.019,.017)],.0065,"ferro",M,.002); placa("fivela_b",[(-.010,-.0095),(.010,-.0095),(.010,.0095),(-.010,.0095)],.0072,"couro",M,.001)
    y0=min(v.co.y for v in bo.data.vertices)
    for k in(-1,0,1):
        h=abo.ray_cast(Vector((m.x+k*.030,y0-.2,.082)),Vector((0,1,0)),1)
        if h[0]: espeto(h[0],h[1]+UP*.2,.026,.0085,"espeto_p",m=6)
par(botas); espelha(bo)
apaga(corpo,lambda v:v.co.z<.30)
print("PRONTO",len([o for o in sc.objects if o.type=='MESH']),sum(len(o.data.vertices) for o in sc.objects if o.type=='MESH')); bpy.ops.wm.save_as_mainfile(filepath=A_+"/pronto.blend")
