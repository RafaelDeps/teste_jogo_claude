"""Etapa final: veste a Motoqueira e poe o que e duro: ombreira de para-lama, cinto, botas, corrente. Grava pronto.blend."""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[A_,A_+"/../oficina"]
import bpy; bpy.ops.wm.open_mainfile(filepath=A_+"/heroi.blend")
from tecido import *
from desenho import *
from medidas import *
sc=bpy.context.scene; O=bpy.data.objects; corpo=O["corpo"]
cores({"jaqueta":"#2b2430","forro":"#b8862e","regata":"#e8dcc0","calca":"#3d4a78","perneira":"#6e3f28","couro":"#2c232b","couro2":"#7a4a2e","creme":"#f0dcae","sola":"#1c1820","ferro":"#9a96a4","cromo":"#dfe2ee","ferro2":"#6a6672","vinho":"#8a1630","lente":"#f0a030","aceso":"#ff7a1e","pele":"#9a5f42","olho":"#ffffff","cabelo":"#a8481c"})
traz(A_+"/","calca","regata","jaqueta","perneira","bota"); cl,re_,ja,pn,bo=(O[n] for n in("calca","regata","jaqueta","perneira","bota"))
B_={b.name:(b.head_local.copy(),b.tail_local.copy()) for b in O["esqueleto"].data.bones}; bpy.context.view_layer.update(); pele=arvore(corpo)
r_=random.Random(8); u_=r_.uniform; UP=Vector((0,0,1)); CY=-.022; ZP=B_["pescoco"][0].z; P0,P1=B_["antebraco.L"]; LA=(P1-P0).length; EA=(P1-P0)/LA; BX=B_["braco.L"][0]; EB=(B_["braco.L"][1]-BX).normalized()
esp_=lambda c:Vector((abs(c.x),c.y,c.z)); ao=lambda c:(esp_(c)-P0).dot(EA)/LA; ab_=lambda c:(esp_(c)-BX).dot(EB)
def densa(o,maior,vezes=1):
    bm=bmesh.new(); bm.from_mesh(o.data)
    for _ in range(vezes): bmesh.ops.subdivide_edges(bm,edges=[x for x in bm.edges if x.calc_length()>maior],cuts=1,use_grid_fill=True); bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>4])
    bm.to_mesh(o.data); bm.free()
def risca_(pts,arv,larg=.0016,mat="creme",alto=.0010,nome_="risco"): return fita(pts,arv,larg,mat,alto,afina=False,longe=.05,nome=nome_)
# ---------- regata, jeans, perneira
grossura(re_,["regata"],.003); fcl=Fora(arvore(cl),pele); densa(cl,.007); grossura(cl,["calca"],.0036); acl=arvore(cl)
Lp=bordas(pn); fpn=Fora(arvore(pn),pele); densa(pn,.007); grossura(pn,["perneira"],.006); apn=arvore(pn)
for l in Lp: debrum(reparte(l,170),fpn,lambda p,B,l=l:fpn.find_nearest(p+B*.012)[0] is not None and (fpn.find_nearest(p+B*.012)[0]-p-B*.012).length<.008,.016,"couro",.0045,.004,alisa=5,nome="debrum")
# Conchas de prata do lado de fora da perna.
for s in(1,-1):
    for z in(.92,.80,.68,.46,.36):
        h=fpn.ray_cast(Vector((s*.7,-.02,z)),Vector((-s,0,0)),1)
        if h[0]: torno([(.0001,.0075),(.0060,.0068),(.0120,.0040),(.0150,.0030),(.0165,.0002)],"cromo",base(h[0]+h[1]*.003,h[1],UP),14,"concha",lambda a,hh:1+.07*math.cos(8*a))
# ---------- jaqueta: gola em pe, lapela, ziper, punho
Lj=bordas(ja); fja=Fora(arvore(ja),pele); densa(ja,.0055,2); grossura(ja,["jaqueta","forro"],.0065,rim=0); aja=arvore(ja)
print("LACOS",[(len(l),tuple(round(x,2) for x in sum(l,Vector())/len(l))) for l in Lj])
for l in Lj:
    m=sum(l,Vector())/len(l)
    if abs(m.x)>.2: debrum(reparte(l,90),fja,lambda p,B:B.dot(Vector((-EA.x*(1 if p.x>0 else -1),-EA.y,-EA.z)))>0,.030,"couro",.0085,.006,alisa=5,nome="punho_j")
    else:
        # Laco do tronco: barra de couro embaixo; ziper nas duas beiras da frente; gola em cima.
        n=len(l); emb=[c.z<BARRA(c)+.012 for c in l]; ini=next(i for i in range(n) if emb[i] and not any(emb[i-k] for k in range(1,9))); q=[l[(ini+i)%n] for i in range(n)]; f=[c for c in q if c.z<BARRA(c)+.012]
        debrum(reparte(f,120,False),fja,lambda p,B:B.z>0,.034,"couro",.0070,.005,fecha=False,alisa=5,nome="barra")
        for s in(1,-1):
            z_=sorted([c for c in l if c.x*s>.03 and c.y<-.03 and BARRA(c)+.036<c.z<ZP-.055],key=lambda c:c.z); Z=reparte(z_,46,False); fio([p+fja.find_nearest(p)[1]*.004 for p in Z],.0052,"ferro",60,"ziper",6)
            for i in range(0,46,1): h=fja.find_nearest(Z[i]); M=base(Z[i]+h[1]*.006,h[1],UP); placa("dente",[(-.0050,-.0022),(.0050,-.0022),(.0050,.0022),(-.0050,.0022)],.0042,"cromo",M,.0008)
            # Lapela larga virada para fora.
            G=[]; Zl=reparte([p for p in z_ if p.z>1.38],16,False)
            for i,p in enumerate(Zl):
                t=i/16; w=.018+.060*math.sin(math.pi*min(1,t*1.15)**1.2)**.8*(1 if t<.95 else .8); h=fja.find_nearest(p); T=UP; B=Vector((s,0,0)); lin=[p+h[1]*.004]
                for k in range(1,7): q_=fja.find_nearest(p+B*w*k/6+Vector((0,-.004,.010*k/6))); lin.append(q_[0]+q_[1]*(.013-.004*k/6))
                q_=fja.find_nearest(p+B*w); lin.append(q_[0]+q_[1]*.003); G.append(lin)
            o=loft("lapela",G,"forro" if False else "couro",fecha=False)
# Gola: tira alta em volta do pescoco, aberta na frente.
cg=[(a,cintura(ZP+.012,.004,[aja],alt=.012)) for a in(0,)][0][1]; A=[]; ng=44
for i in range(ng+1):
    g=38+(322-38)*i/ng; f=min(1,min(i,ng-i)/5); alt=.030+.034*suave(0,1,f); L=[]
    for mais,z in((.001,-.016),(.008,-.004),(.013+.010*f,alt*.55),(.018+.016*f,alt),(.014+.016*f,alt+.004),(.006+.012*f,alt-.002),(.003,alt*.4),(-.004,-.010)): L.append(na_cintura(cg,.004,ZP+.012+z,g,mais-.006))
    A.append(L)
loft("gola",A,"couro",tampa=True)
# ---------- ombreira: para-lama cromado sobre o ombro esquerdo dela, com friso vinho e tira
C=B_["braco.L"][0]; ax=EB; X=Vector((0,-1,0)); Y=ax.cross(X).normalized(); Y=Y if Y.x>0 else -Y; cen=C+EB*.015; RR=.112
def paral(a,u,r):   # a: angulo em volta do braco (0 por fora); u: ao longo do braco
    d=Y*math.cos(a)+X*math.sin(a); return cen+ax*u+d*r
def casca(nome_,mat,u0,u1,r0,esp,a0=-1.55,a1=1.55,nu=14,na=26,barriga=.030):
    f=[];t=[]
    for i in range(na+1):
        a=a0+(a1-a0)*i/na; fim=suave(0,.12,min(i,na-i)/na); l=[]; m=[]
        for k in range(nu+1): v=k/nu*2-1; r=r0+barriga*(1-abs(v)**2.4)*(.55+.45*fim)+.004*fim; u=(u0+u1)/2+(u1-u0)/2*v*(.86+.14*fim); l.append(paral(a,u,r)); m.append(paral(a,u,r-esp))
        f.append(l+m[::-1])
    return loft(nome_,f,mat,tampa=True)
casca("ombreira","cromo",-.075,.085,RR,.007); casca("ombreira","vinho",-.018,.030,RR+.0065,.006,-1.40,1.40,8); 
for u in(-.076,.086): fio([paral(-1.5+3.0*i/16,u,RR+.004) for i in range(17)],.0062,"cromo",40,"ombreira",8)
for a in(-1.2,-.6,0,.6,1.2): torno([(.0001,.0062),(.0044,.0050),(.0070,.0003)],"ferro",base(paral(a,-.052,RR+.018),(paral(a,0,1)-paral(a,0,0)).normalized(),ax),8,"rebite")
# ---------- cinto com fivela de roda
Rc=cintura(CINTO,CY,[acl],alt=.03); cai=lambda g:-.012*math.cos(math.radians(g)); A=[]
for i in range(97): g=360*(i%96)/96; A.append([na_cintura(Rc,CY,CINTO+z+cai(g),g,.0035+f) for z,f in((-.022,-.004),(-.022,.004),(-.018,.0065),(.018,.0065),(.022,.004),(.022,-.004))])
loft("cinto",A,"couro",fecha=False)
def no_cinto(g,z=0,f=.010): p=na_cintura(Rc,CY,CINTO+z+cai(g),g,f); a=math.radians(g); return p,Vector((math.sin(a),-math.cos(a),0))
p,d=no_cinto(0,0,.010); M=base(p,d,UP.cross(d)); torno([(.0001,.004),(.022,.004),(.027,.0085),(.033,.0090),(.036,.0050),(.036,.0)],"cromo",M,28,"fivela"); torno([(.0001,.0125),(.0065,.0115),(.0085,.004)],"vinho",M,12,"fivela")
for k in range(6): a=math.tau*k/6; fio([M@Vector((.006*math.cos(a),.006*math.sin(a),.0065)),M@Vector((.027*math.cos(a),.027*math.sin(a),.0065))],.0022,"cromo",3,"fivela",6)
for g in(48,78,282,312): p,d=no_cinto(g,0,.009); torno([(.0001,.0060),(.0085,.0040),(.0110,.0002)],"cromo",base(p,d,UP),12,"rebite")
# ---------- botas
def botas():
    Lb=bordas(bo); fbo=Fora(arvore(bo),pele); grossura(bo,["couro2"],.006); abo=arvore(bo)
    for l in Lb: debrum(reparte(l,70),fbo,lambda p,B:B.z<0,.026,"couro",.006,.005,alisa=5,nome="cano")
    pe=[v.co for v in bo.data.vertices if v.co.z<.065]; m=sum(pe,Vector())/len(pe); pts=[]
    for i in range(48):
        a=math.tau*i/48; q_=[(p-m).xy for p in pe if abs((math.atan2((p-m).y,(p-m).x)-a+math.pi)%math.tau-math.pi)<.12]; pts.append(max((q.length for q in q_),default=.05))
    pts=[(pts[i-1]+2*pts[i]+pts[(i+1)%48])/4+.005 for i in range(48)]; an=lambda z,f,d=0:[Vector((m.x+math.cos(math.tau*i/48)*(pts[i]+f+(d if i%4<2 else 0)),m.y+math.sin(math.tau*i/48)*(pts[i]+f+(d if i%4<2 else 0)),z)) for i in range(48)]
    loft("sola",[an(0,-.004),an(.002,.001,.005),an(.022,.003,.005),an(.024,.003),an(.040,.004),an(.044,-.003)],"sola",tampa=True)
    J,K_=B_["canela.L"]; e=(K_-J).normalized()
    # Duas tiras com fivela e biqueira de aco.
    for z,inc in((.255,.0),(.130,.5)):
        c=J.lerp(K_,(J.z-z)/(J.z-K_.z)); voltas(abo,c,(e+Vector((0,inc,0))).normalized(),.004,.3,.0125,.0045,"couro",ate=.20,n=52,max_=1.8,nome="tira_b"); h=abo.ray_cast(c+Vector((.25,-.10,0)),Vector((-.25,.10,0)).normalized(),.5)
        if h[0]: M=base(h[0]+h[1]*.0070,h[1],UP); placa("fivela_b",[(-.018,-.017),(.018,-.017),(.018,.017),(-.018,.017)],.0065,"cromo",M,.002); placa("fivela_b",[(-.009,-.0095),(.009,-.0095),(.009,.0095),(-.009,.0095)],.0072,"couro",M,.001)
    y0=min(v.co.y for v in bo.data.vertices); cap=bo.copy(); cap.data=bo.data.copy(); cap.name="biqueira"; sc.collection.objects.link(cap)
    bm=bmesh.new(); bm.from_mesh(cap.data); bmesh.ops.bisect_plane(bm,geom=bm.verts[:]+bm.edges[:]+bm.faces[:],plane_co=Vector((0,y0+.082,.03)),plane_no=Vector((0,1,-.45)).normalized(),clear_outer=True); bm.normal_update()
    for v in bm.verts: v.co+=v.normal*.0045
    bm.to_mesh(cap.data); bm.free(); pinta(cap,["ferro"])
par(botas); espelha(bo)
# ---------- luvas sem dedo: tiras de couro no punho e na palma
for l,s in(("L",1),("R",-1)):
    W,T=B_["mao."+l]; em=(T-W).normalized()
    for t,lg in((.10,.020),(.30,.020),(.46,.018)): voltas(pele,W+(T-W)*t,em,.004,.3,lg,.0045,"couro",ate=.14,n=48,max_=1.7,nome="luva")
    voltas(pele,W-em*.030,em,0,.2,.020,.0070,"couro2",ate=.14,n=44,max_=1.6,nome="luva")
# Bracadeira comprida de couro no antebraco esquerdo dela, com tres fivelas.
for i in range(6): t=.42+.085*i; voltas(pele,P0+EA*LA*t,EA,0,.2,.0215,.0065+.0010*(i%2),"couro",ate=.14,n=48,max_=1.6,nome="bracadeira")
for t in(.46,.63,.80):
    c=P0+EA*LA*t; voltas(pele,c,EA,0,.2,.0085,.0115,"couro2",ate=.14,n=48,max_=1.6,nome="bracadeira"); h=pele.ray_cast(c+Vector((.2,-.10,.05)),Vector((-.2,.10,-.05)).normalized(),.4)
    if h[0]: placa("fivela_l",[(-.013,-.012),(.013,-.012),(.013,.012),(-.013,.012)],.006,"cromo",base(h[0]+h[1]*.0135,h[1],EA),.0015)
# ---------- corrente de moto enrolada no antebraco direito; alguns elos em brasa
A0,A1=B_["antebraco.R"]; e=(A1-A0).normalized(); LB=(A1-A0).length; X=e.cross(Vector((0,1,0))).normalized(); Y=e.cross(X)
for i in range(6): t=.42+.085*i; voltas(pele,A0+e*LB*t,e,0,.2,.0215,.0040,"couro",ate=.14,n=40,max_=1.6,nome="manga_c")
Ps=[]; VOL=5.0; N=int(VOL*17)
for i in range(N+1):
    u=i/N; a=math.tau*VOL*u; c=A0+e*LB*(.42+.44*u); d=X*math.cos(a)+Y*math.sin(a); h=pele.ray_cast(c,d,.14); Ps.append((c+d*((h[0]-c).length if h[0] else .05),d))
R_=[(p-(A0+e*(p-A0).dot(e))).length for p,_ in Ps]; R_=[max(R_[max(0,i-1):i+2]) for i in range(N+1)]
def elo(a,b,d,mat,larg=.0100,esp=.0052):
    """Elo de corrente de moto: chapa em oito com dois pinos."""
    T=(b-a); L_=T.length; T.normalize(); M=base((a+b)/2,d,T); pts=[]
    for k in range(16): an=math.tau*k/16; x=math.cos(an); y=math.sin(an); cx=L_/2*(1 if x>=0 else -1); pts.append((cx+larg*.62*x,larg*(.62*y)*(1.0)))
    return placa("elo",pts,esp,mat,M,.0012)
for i in range(N):
    (p,d),(q_,d2)=Ps[i],Ps[i+1]; k=R_[i]+.0105+.0022*(i%2); c0=A0+e*(p-A0).dot(e); c1=A0+e*(q_-A0).dot(e); quente=i%17 in(4,5,6,7,8,9) and i>16 or i>N-14
    elo(c0+d*k,c1+d2*(R_[i+1]+.0105+.0022*(i%2)),(d+d2).normalized(),"aceso" if quente else ("cromo" if i%2 else "ferro2"))
# Ponta solta com o gancho.
p,d=Ps[-1]; q=[p+d*.012,p+d*.022-UP*.025,p+d*.024-UP*.060,p+d*.020-UP*.095,p+d*.022-UP*.125]; c=curva(q,9)
for i in range(9): elo(c[i],c[i+1],d,"aceso" if i%3 else "cromo")
sc["corrente"]=[x for v in(c[0],c[3],c[6],c[9]) for x in v]
# ---------- costuras do jeans
for s in(1,-1):
    P=[(.050,1.095),(.050,1.000),(.090,.980),(.128,1.000),(.130,1.095)]; risca_([p for p in(fcl.ray_cast(Vector((s*x,.5,z)),Vector((0,-1,0)),1)[0] for x,z in P+[P[0]]) if p],fcl)
apaga(corpo,lambda v:v.co.z<.20)
print("PRONTO",len([o for o in sc.objects if o.type=='MESH']),sum(len(o.data.vertices) for o in sc.objects if o.type=='MESH')); bpy.ops.wm.save_as_mainfile(filepath=A_+"/pronto.blend")
