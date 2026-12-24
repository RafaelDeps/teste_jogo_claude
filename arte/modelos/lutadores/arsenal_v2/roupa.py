# Regata, macacao amarrado, joelheira, luvas com soqueira e botas. Roda dentro de duro.py.
# ---------- calca do macacao: dobras de uso no joelho, na virilha e em cima da bota
bm=bmesh.new(); bm.from_mesh(cl.data); bmesh.ops.subdivide_edges(bm,edges=bm.edges,cuts=2,use_grid_fill=True,smooth=1); bm.normal_update()
for v in bm.verts:
    c=v.co; s=1 if c.x>0 else -1; x=c.x*s; o_=2.4*noise.noise(Vector((c.x*5,c.y*5,c.z*4+s)))
    a=math.sin(c.z*100+x*22+o_)*.0062*math.exp(-((c.z-.545)/.06)**2)*(1 if c.y>0 else .55)+.0056*math.exp(-((c.z-.98)/.06)**2)*suave(.19,.03,x)*math.sin(c.z*80-x*80+o_)+.0062*math.exp(-((c.z-.76)/.15)**2)*math.sin(c.z*26+x*42*(1 if c.y<0 else -1)+o_*1.8)+.0075*math.exp(-((c.z-.405)/.05)**2)*math.sin(c.z*120+math.atan2(c.y-.02,x-.15)*3+o_*2)
    v.co+=v.normal*a
    # A barra fica por fora do cano da bota, sempre.
    q=Vector((c.x-s*.158,c.y-.044,0)); k=suave(.54,.44,c.z); rm=.085+.006*math.sin(math.atan2(q.y,q.x)*7+c.z*60)
    if q.length<rm and k>0: v.co+=q.normalized()*(rm-q.length)*k
bm.to_mesh(cl.data); bm.free(); mod(cl,'SMOOTH',factor=.4,iterations=2)
acl0=arvore(cl); fcl=Fora(acl0,pele); are0=Fora(arvore(re_),pele); Lr=bordas(re_)
grossura(cl,["macacao"],.004); grossura(re_,["regata"],.0028); acl,are=arvore(cl),arvore(re_)
# Vivo da regata: decote e cavas.
print("REGATA",[(len(l),round(sum(c.x for c in l)/len(l),3),round(sum(c.z for c in l)/len(l),3)) for l in Lr])
def vivo(l,n):
    P=reparte(l,n)
    for _ in range(4): P=[(P[i-1]+2*P[i]+P[(i+1)%n])/4 for i in range(n)]
    A=[]
    for i,p in enumerate(P): T=(P[(i+1)%n]-P[i-1]).normalized(); A.append(anel(base(p+are0.find_nearest(p)[1]*.0008,T,are0.find_nearest(p)[1]),.0032,.0055,8))
    loft("vivo",A+[A[0]],"regata")
for l in Lr:
    if sum(c.z for c in l)/len(l)>1.25: vivo(l,150)
# Maos de graxa estampadas na barriga: ela limpa a mao na roupa.
def pr(x,z): h=are0.ray_cast(Vector((x,-1,z)),FR,2); return h[0]
def mao_(cx,cz,g,s,m):
    R=Matrix.Rotation(math.radians(g),2); f=lambda x,y:(lambda q:pr(cx+q.x*s,cz+q.y*s))(R@Vector((x*m,y)))
    def toque(P,w,af=True): P=[p for p in P if p]; fita(P,are0,w,"mancha",.0005,passo=.004,n=10,longe=.05,lados=7,afina=af) if len(P)>1 else None
    for k in range(9): y=-.030+.0062*k; w=.027*math.sqrt(max(0,1-((y+.005)/.034)**2)); toque([f(-w,y),f(0,y+.002),f(w*(.9+.2*math.sin(k*3)),y)],.0044*s,False)
    for a,L,b in((-.021,.034,-14),(-.0075,.043,-4),(.0065,.041,5),(.0195,.032,15)): d=Vector((math.sin(math.radians(b)),math.cos(math.radians(b)))); toque([f(a+d.x*t*L,.022+d.y*t*L) for t in(0,.5,1)],.0060*s)
    d=Vector((.80,.60)); toque([f(.020+d.x*t,-.012+d.y*t) for t in(0,.018,.036)],.0066*s)
mao_(-.055,1.250,12,.92,1); mao_(.068,1.235,-16,.92,-1)
for P,w in((((-.03,1.36),(.03,1.345),(.07,1.35)),.006),(((.09,1.40),(.11,1.36)),.007),(((-.10,1.17),(-.07,1.155)),.007)): fita([pr(x,z) for x,z in P],are0,w,"mancha",.0004,longe=.05)
# ---------- macacao amarrado: cos embolado, costas caidas e mangas com no
base_=[are,acl]
def rolo(z,alt,g0,incl,folga,mat,cheio,pr_=2.4,freq=9):
    R=cintura(z,CY,base_,alt=alt*.8); n=len(R)*2; A=[]
    for i in range(n+1):
        g=360*(i%n)/n; a=math.radians(g); dz=incl*math.sin(a+g0); L=[na_cintura(R,CY,z+dz-alt*.9,g,-.03)]
        for k in range(15):
            u=k/14*2-1; dob=(.0062*math.sin(u*math.pi*pr_+1.5*math.sin(a*3+g0)+g0)+.0052*math.sin(a*freq+u*2.6+2*math.sin(a*2+g0))+.0025*math.sin(a*freq*2.7-u*4))*(1-u**4); L.append(na_cintura(R,CY,z+dz+u*alt*(1+.14*math.sin(a*3+g0)),g,folga+cheio*(1-abs(u)**2.6)+dob))
        A.append(L+[na_cintura(R,CY,z+dz+alt*.9,g,-.03)])
    o=loft("rolo",A,mat,fecha=False); mod(o,'SUBSURF',levels=1); return o
r1_=rolo(1.112,.034,.5,.008,.004,"macacao2",.010); r2_=rolo(1.078,.036,2.6,.012,.008,"macacao2",.012,2.0,8); r3_=rolo(1.045,.030,4.4,-.010,.004,"macacao2",.008,1.8,10)
def junta_arv(*os_):
    vs=[];ps=[]
    for o in os_: b=len(vs); vs+=[v.co.copy() for v in o.data.vertices]; ps+=[tuple(i+b for i in p.vertices) for p in o.data.polygons]
    return BVHTree.FromPolygons(vs,ps)
aro_=junta_arv(r1_,r2_,r3_); Rr=cintura(1.080,CY,[aro_],alt=.03)
# Parte de cima do macacao virada para baixo: sobra pendurada dos lados e atras.
A=[]; n=110; ZR=[.86+.02*i for i in range(13)]; RR=[cintura(z,CY,[acl],alt=.012) for z in ZR]
def fora_calca(z,g):
    k=max(0,min(11.99,(z-.86)/.02)); i=int(k); f=k-i; r=lambda R:(na_cintura(R,CY,z,g,0)-Vector((0,CY,z))).length; return r(RR[i])*(1-f)+r(RR[i+1])*f
for i in range(n+1):
    u=i/n; g=42+276*u; a=math.radians(g); tras=suave(60,130,min(g,360-g)); Lc=.060+.105*tras+.018*math.sin(a*5+1)+.012*math.sin(a*11); li=[]
    for k in range(17):
        t=k/16; z=1.092-.02*t-Lc*t; f_=.003+.010*math.sin(math.pi*min(1,t*1.4))-.006*t; dob=(.010*math.sin(a*11+1.6*math.sin(a*3)+t*1.2)+.006*math.sin(a*19+t*3))*suave(0,.5,t); q=na_cintura(Rr,CY,z,g,f_+dob-.004*(t<.05)); o_=Vector((0,CY,z)); L_=(q-o_).length; li.append(o_+(q-o_)*(max(L_,fora_calca(z,g)+.009+.35*dob)/L_))
    A.append(li)
ab_=loft("aba",A,"macacao2",fecha=False); mod(ab_,'SUBSURF',levels=1); mod(ab_,'SOLIDIFY',thickness=.0045,offset=0); aab=arvore(ab_)
# Barra costurada da aba e o ziper partido.
fita([l[15]+(l[15]-Vector((0,CY,l[15].z))).normalized()*.008 for l in A],Fora(aab,pele),.0013,"costura",.0022,afina=False,longe=.05,passo=.008)
NOa=-4; pn=na_cintura(Rr,CY,1.082,NOa,.020); d=(pn-Vector((0,CY,1.082))).normalized(); t_=Vector((-d.y,d.x,0)); up=Vector((0,0,1))
def manga_(P,r0,r1,ach,nome="manga",punho=True,fase=0.0,amassa=1.0):
    """Manga vazia: tubo achatado, com dobras atravessadas e punho abotoado."""
    c=curva(P,46); A=[]; X=None
    for i,p in enumerate(c):
        t=i/46; T=(c[min(46,i+1)]-c[max(0,i-1)]).normalized(); N=Vector((p.x*.4,-1,.05)); N=(N-T*N.dot(T)).normalized(); B=T.cross(N); r=r0+(r1-r0)*t; pu_=punho and t>.86; l=[]
        for k in range(28):
            a=math.tau*k/28; x,y=math.cos(a),math.sin(a); w=r*(1.10 if pu_ else 1)*(1+.06*math.sin(i*.9+fase)); h=r*ach*(1.12 if pu_ else 1); dob=0 if pu_ else amassa*.0050*math.sin(i*1.15+x*2.6+fase)+amassa*.0035*math.sin(x*7+i*.35+fase*2); l.append(p+B*(x*w)+N*(y*h+(dob if y>-.2 else 0)))
        A.append(l)
    A.append([q.lerp(sum(A[-1],Vector())/28,.12)-T*.002 for q in A[-1]]); A.append([q.lerp(sum(A[-1],Vector())/28,.35)-T*.030 for q in A[-1]])
    o=loft(nome,A,"macacao2",tampa=True); mod(o,'SUBSURF',levels=1); return o,c
def pousa(x,z,f=.020):
    y=0
    for ar in(acl,aro_,aab):
        q=ar.ray_cast(Vector((x,-1,z)),FR,2)[0]
        if q: y=min(y,q.y)
    return Vector((x,y-f,z))
# Mangas dando a volta por cima do cos e as duas pontas do no.
for s in(1,-1):
    G_=[NOa+s*g for g in(118,96,74,52,32,14,3)]; Z_=(1.075,1.070,1.066,1.068,1.074,1.080,1.083); manga_([na_cintura(Rr,CY,z,g,(-.045,-.012,.018,.017,.014,.014,.014)[i]) for i,(g,z) in enumerate(zip(G_,Z_))],.029,.022,.42,punho=False,fase=s*1.3)
m1,c1=manga_([pn+d*.006+t_*.004,pousa(pn.x+.040,1.045,.030),pousa(pn.x+.062,.985,.026),pousa(pn.x+.070,.915,.024),pousa(pn.x+.084,.840,.022)],.021,.037,.44,fase=.4)
m2,c2=manga_([pn+d*.008-t_*.004,pousa(pn.x-.036,1.040,.032),pousa(pn.x-.052,.985,.028),pousa(pn.x-.050,.930,.026),pousa(pn.x-.058,.872,.024)],.021,.036,.44,fase=2.2)
A=[]
for i in range(41):
    a=math.tau*i/40; q=pn+d*.012; cc=q+t_*(.021*math.cos(a))+up*(.026*math.sin(a))+d*(.006*math.cos(2*a)); T=(-t_*math.sin(a)*.021+up*math.cos(a)*.026).normalized(); r=.0165+.0016*math.sin(i*1.7)+.0010*math.sin(i*4.1); A.append(anel(base(cc,T,d),r,r*.92,18))
nn=loft("no",A,"macacao2"); mod(nn,'SUBSURF',levels=1)
manga_([pn+up*.030-t_*.010+d*.004,pn+up*.018-t_*.004+d*.026,pn+d*.032,pn-up*.020+t_*.004+d*.026,pn-up*.034+t_*.008+d*.006],.020,.020,.55,punho=False,fase=.9,amassa=.22)
for m,c in((m1,c1),(m2,c2)):
    am_=arvore(m); T=(c[-1]-c[-5]).normalized(); p=c[-4]
    for w_ in(-.010,): 
        L=[am_.ray_cast(p-T*.0+Vector((x,-.2,0)),FR,1)[0] for x in(-.034,-.017,0,.017,.034)]; L=[q for q in L if q]; Q=[q-T*.014 for q in L]
        for K in(Q,): fita(K,Fora(am_,pele),.0012,"costura",.0010,afina=False,longe=.05)
    h=am_.ray_cast(p+Vector((.016,-.2,0)),FR,1)
    if h[0]: torno([(.0001,.0030),(.0045,.0028),(.0060,.0018),(.0062,0)],"ferro",base(h[0]+h[1]*.0004,h[1] if h[1].y<0 else -h[1]),14,"botao")
# ---------- costuras, bolsos cargo e remendo de lona no joelho direito
for s in(1,-1):
    for y in(-1,1): fita([acl0.ray_cast(Vector((s*x,y,z)),Vector((0,-y,0)),2)[0] or Vector((s*x,0,z)) for x,z in((.180,.99),(.196,.84),(.200,.68),(.196,.52),(.19,.40))],fcl,.0012,"costura",.0008,afina=False,longe=.05)
def bolso(M_,w,h):
    P=lambda x,y,z:M_@Vector((x,y,z)); pp=placa("bolso",[(-w,-h),(w,-h),(w,h),(-w,h)],.018,"macacao",M_@Matrix.Translation((0,0,-.012)),.004); ta=placa("bolso",[(-w-.004,h*.35),(0,h*.22),(w+.004,h*.35),(w+.004,h+.006),(-w-.004,h+.006)],.0045,"macacao2",M_@Matrix.Translation((0,0,.0060)),.002); torno([(.0001,.0030),(.0045,.0028),(.0060,.0018),(.0062,0)],"ferro",M_@Matrix.Translation((0,h*.42,.0105)),14,"botao")
    for q in(.0045,): fio([P(-w+q,h*.2,.0062),P(-w+q,-h+q,.0062)],.0008,"costura",6); fio([P(-w+q,-h+q,.0062),P(w-q,-h+q,.0062)],.0008,"costura",6); fio([P(w-q,-h+q,.0062),P(w-q,h*.2,.0062)],.0008,"costura",6)
for s,z in((1,.735),(-1,.735)):
    dd=Vector((s,-.35,0)).normalized(); c=ossos["coxa."+("L" if s>0 else "R")][0].lerp(ossos["coxa."+("L" if s>0 else "R")][1],(1.046-z)/.5); h=acl0.ray_cast(c+dd*.4,-dd,.5); nn_=(dd+Vector((0,0,.06))).normalized(); bolso(base(h[0]+dd*.003,nn_,Vector((0,0,1)).cross(nn_)),.043,.055)
def remendo(cx,cz,w,h,s):
    A=[]
    for i in range(13):
        li=[]
        for k in range(13):
            u,v=i/12*2-1,k/12*2-1; e=1+.05*math.sin(u*7+v*5); q=fcl.ray_cast(Vector((cx+u*w*e,-1,cz+v*h*e)),FR,2); li.append(q[0]+q[1]*(.0032 if abs(u)<1 and abs(v)<1 else .0006))
        A.append(li)
    loft("remendo",A,"remendo",fecha=False)
    B_=[(-1,-1),(1,-1),(1,1),(-1,1)]
    for (a,b),(c,e) in zip(B_,B_[1:]+B_[:1]):
        for k in range(9): t=(k+.5)/9; x,z=a+(c-a)*t,b+(e-b)*t; q=[fcl.ray_cast(Vector((cx+x*w*f+(rnd.random()-.5)*.003,-1,cz+z*h*f)),FR,2)[0] for f in(.86,1.12)]; fita([q[0],q[1]],fcl,.0013,"costura",.0036,longe=.05,n=5)
remendo(-.140,.575,.050,.062,-1)
# ---------- barra franzida por cima da bota
apaga(cl,lambda v:v.co.z<.444)
for o in [o for o in bpy.data.objects if o.type=='MESH' and o.data.materials and o.data.materials[0] and o.data.materials[0].name.startswith('costura')]:
    if any(.36<v.co.z<.470 for v in o.data.vertices): apaga(o,lambda v:.36<v.co.z<.470)
for s in(1,-1):
    A=[]
    for i in range(97):
        a=math.tau*(i%96)/96; d_=Vector((math.sin(a),-math.cos(a),0)); c_=Vector((s*.160,.044,0)); h=acl.ray_cast(c_+Vector((0,0,.455))+d_*.30,-d_,.30)[0]; R=min(.125,max(.084,(h-c_).xy.length if h else .09)); l=[]
        for k in range(13): u=k/12; dob=.0050*math.sin(a*13+u*2+s)+.0032*math.sin(a*23-u*3); l.append(c_+Vector((0,0,.460-.100*u+.006*math.sin(a*3+s)))+d_*((R*(1-suave(.15,.85,u))+.090*suave(.15,.85,u))+.013*math.sin(math.pi*u)+dob*math.sin(math.pi*min(1,u*1.05+.08))-.006*(k==0)))
        # a boca de cima vira para dentro e fecha contra a perna
        A.append([c_+Vector((0,0,.452))+d_*R*.66,c_+Vector((0,0,.465))+d_*R*.84]+l+[l[-1]-d_*.012+Vector((0,0,.010))])
    b_=loft("barra",A,"macacao2",fecha=False); mod(b_,'SUBSURF',levels=1)
for v in cl.data.vertices:
    k=suave(.475,.450,v.co.z); c_=Vector((math.copysign(.160,v.co.x),.044,v.co.z)); v.co=c_+(v.co-c_)*(1-.17*k)
# ---------- joelheira de aco na perna esquerda dela
kj=ossos["canela.L"][0]; dk=Vector((.12,-1,.02)).normalized(); xk=Vector((0,0,1)).cross(dk).normalized(); MK=base(kj,dk,xk); acl=arvore(cl)
def sk(x,y): h=acl.ray_cast(MK@Vector((x,y,.3)),-dk,.6)[0]; return (MK.inverted()@h).z if h else .03
z0=max(sk(x,y) for x in(-.03,0,.03) for y in(-.04,0,.04)); print("JOELHO",z0)
def casco(w,h,z,arq,mat,nome,k0=0,bev=0):
    """Placa abaulada de contorno trapezoidal."""
    A=[]; N_=40
    for j in range(9):
        r=1-j/8; l=[]
        for i in range(N_):
            a=math.tau*i/N_; c_,s_=math.cos(a),math.sin(a); x=math.copysign(abs(c_)**.62,c_)*w*(1+.10*s_); y=math.copysign(abs(s_)**.62,s_)*h; l.append(MK@Vector((x*r,y*r,z+arq*(1-(r*abs(c_))**2.2)*(1-.35*(r*abs(s_))**2.4)-.030*(r*abs(c_))**2.4)))
        A.append(l)
    A=[[p-dk*.012 for p in A[0]]]+A; return loft(nome,A,mat,tampa=True)
casco(.066,.082,z0+.004,.016,"borracha","joelheira"); aco=casco(.056,.071,z0+.013,.020,"ferro","joelheira"); aac=arvore(aco)
for x,y in((-.036,.046),(.036,.046),(-.034,-.046),(.034,-.046)):
    h=aac.ray_cast(MK@Vector((x,y,.3)),-dk,.6); torno([(.0001,.0050),(.0040,.0046),(.0062,.0028),(.0066,-.001)],"ferro2",base(h[0],h[1] if h[1].dot(dk)>0 else -h[1]),14,"rebite")
for (x,y),(x2,y2),w in(((-.020,.020),(.018,-.012),.0016),((.004,.034),(.026,.016),.0012),((-.030,-.022),(-.006,-.036),.0013)): fita([MK@Vector((x,y,z0+.04)),MK@Vector(((x+x2)/2,(y+y2)/2,z0+.04)),MK@Vector((x2,y2,z0+.04))],aac,w,"visor",.0003,longe=.06)
kd_=(ossos["canela.L"][1]-kj).normalized()
for y,g in((.040,0),(-.040,1.4)): voltas(acl,kj-kd_*y,kd_,.004,g,.0125,.0075,"cinta",ate=.16,n=52,max_=2.0,nome="tira")
# ---------- luvas de couro com soqueira de porcas
def luva(l,cano_ate,abre):
    s=1 if l=="L" else -1; co,pu=ossos["antebraco."+l]; mt=ossos["mao."+l][1]; r=(pu-co).normalized(); comp=(pu-co).length; e=(mt-pu).normalized(); Lm=(mt-pu).length
    bm=bmesh.new(); bm.from_mesh(corpo.data); bm.normal_update(); bmesh.ops.delete(bm,geom=[v for v in bm.verts if v.co.x*s<.24 or v.co.z<.6 or v.co.z>1.25 or (v.co-co).dot(r)/comp<.86],context='VERTS')
    for v in bm.verts:
        t=(v.co-pu).dot(e)/Lm; v.co+=v.normal*(.0042+.0016*math.sin(t*30+v.co.y*60)*suave(1.0,.4,t))
    m=bpy.data.meshes.new("luva"); bm.to_mesh(m); bm.free(); g=bpy.data.objects.new("luva",m); sc.collection.objects.link(g); mod(g,'SOLIDIFY',thickness=.007,offset=-1); mod(g,'REMESH',mode='VOXEL',voxel_size=.0028,use_smooth_shade=True); mod(g,'SMOOTH',factor=.5,iterations=5); pinta(g,["luva"]); ag=arvore(g)
    # Costas da mao: para onde a palma nao olha.
    cost=Vector((s*.75,-.35,.30)); cost=(cost-e*cost.dot(e)).normalized(); lat=e.cross(cost).normalized()
    # Cano: couro grosso que abre para o cotovelo.
    A=[]; nc=26; X=r.cross(Vector((0,1,0))).normalized(); Y=r.cross(X)
    prof=[(0.0,-.004)]+[(i/nc,.0035) for i in range(nc+1)]
    for t0,ex in prof:
        t=1.02-(1.02-cano_ate)*t0; l_=[]; c=co+r*comp*t
        for k in range(44):
            a=math.tau*k/44; dd=X*math.cos(a)+Y*math.sin(a); h=pele.ray_cast(c,dd,.12)[0]; R=(h-c).length if h else .04; l_.append(R)
        for _ in range(3): l_=[max(l_[k],(l_[k-1]+2*l_[k]+l_[(k+1)%44])/4) for k in range(44)]
        A.append([c+(X*math.cos(a)+Y*math.sin(a))*(l_[k]+ex+.006+abre*suave(.15,1,t0)+.0030*math.sin(a*3+t0*13)*suave(.05,.3,t0)*suave(1,.8,t0))-r*(.010*math.sin(a+1)*suave(.7,1,t0)) for k,a in enumerate(math.tau*k/44 for k in range(44))])
    A.append([p.lerp(sum(A[-1],Vector())/44,.10)-r*.002 for p in A[-1]]); A.append([p.lerp(sum(A[-3],Vector())/44,.12) for p in A[-6]]); cn=loft("cano_luva",A,"luva"); mod(cn,'SUBSURF',levels=1); ac_=arvore(cn)
    # Debrum do cano, costuras e cinta com fivela no pulso.
    B=A[-4]; fio(B+[B[0]],.0042,"luva2",88,"debrum")
    q=[p.lerp(p2,.25) for p,p2 in zip(A[-5],A[-7])]; fita(q+[q[0]],ac_,.0011,"costura",.0010,afina=False,longe=.05,n=110)
    for g_ in(math.pi*.5,): fita([co+r*comp*(1.0-(1.0-cano_ate)*t)+(X*math.cos(g_)+Y*math.sin(g_))*.09 for t in(0,.25,.5,.75,.97)],ac_,.0013,"costura",.0012,afina=False,longe=.2)
    voltas(junta_arv(g,cn),co+r*comp*.985,r,.003,.6,.0095,.0030,"luva2",ate=.12,n=44,nome="tira"); h=junta_arv(g,cn).ray_cast(co+r*comp*.985+cost*.2,-cost,.3)[0]; MF=base(h+cost*.004,cost,r); quad=lambda w,k,z:[MF@Vector((x,y,z)) for x,y in((-w,-k),(w,-k),(w,k),(-w,k))]
    loft("fivela",[quad(.0125,.0105,-.003),quad(.0125,.0105,.0025),quad(.0085,.0062,.0025),quad(.0085,.0062,-.003)],"ferro"); fio([MF@Vector((0,-.0085,.003)),MF@Vector((0,.0085,.003))],.0014,"ferro",4)
    # Soqueira: barra de aco dobrada por cima dos dedos, com porcas soldadas e massa de solda em volta.
    def sup(t,u): 
        q=pu+e*Lm*t+lat*u; h=ag.ray_cast(q+cost*.09,-cost,.16); return (h[0],h[1] if h[1].dot(cost)>0 else -h[1]) if h[0] else (q+cost*.02,cost)
    U=[(-.044+.088*i/28) for i in range(29)]; TT=.60; tm=lambda u:TT-.9*(u/.05)**2*.10; A=[]
    ab_ok=[u for u in U if ag.ray_cast(pu+e*Lm*tm(u)+lat*u+cost*.09,-cost,.115)[0]]; a0,a1=min(ab_ok),max(ab_ok); U=[a0+(a1-a0)*i/28 for i in range(29)]; H=[sup(tm(u),u)[0] for u in U]
    for _ in range(5): H=[H[0]]+[(a+2*b+c)/4 for a,b,c in zip(H,H[1:],H[2:])]+[H[-1]]
    HN=[]
    for i,p in enumerate(H): T=(H[min(28,i+1)]-H[max(0,i-1)]).normalized(); N=e.cross(T).normalized(); N=N if N.dot(cost)>0 else -N; HN.append(N); w=.0135*(1-.35*abs(i/14-1)**4); A.append([p+e*w+N*.0005,p+e*w+N*.0068,p+e*(w-.0018)+N*.0085,p-e*(w-.0018)+N*.0085,p-e*w+N*.0068,p-e*w+N*.0005])
    loft("soqueira",A,"ferro2",tampa=True)
    for j,f_ in enumerate((.13,.375,.62,.865)):
        i=f_*28; k=int(i); p=H[k].lerp(H[k+1],i-k); N=HN[k]; Mn=base(p+N*.0080,N,e); g_=.3+j*.7; hexa=lambda R,z:[Mn@Vector((R*math.cos(g_+math.pi*q/3),R*math.sin(g_+math.pi*q/3),z)) for q in range(6)]; circ=lambda R,z:[Mn@Vector((R*math.cos(g_+math.pi*q/3),R*math.sin(g_+math.pi*q/3),z)) for q in range(6)]
        pc_=loft("porca",[hexa(.0098,0),hexa(.0104,.001),hexa(.0104,.0068),hexa(.0092,.0082),circ(.0062,.0082),circ(.0054,.0070),circ(.0054,.0010),circ(.0004,.0010)],"ferro"); chanfro(pc_,.0006,2)
        torno([(.0135,-.0006),(.0122,.0010),(.0108,.0022),(.0100,.0010)],"cobre",Mn,22,"solda",lambda a,h:1+.06*math.sin(a*9+j)+.03*math.sin(a*17))
    # Tiras que prendem a soqueira na palma.
    for u_ in(a0,a1): 
        i=0 if u_==a0 else 28; p=H[i]; b_=[p+HN[i]*.003,p-cost*.016+lat*(.004 if u_>0 else -.004),p-cost*.036+lat*(-.006 if u_>0 else .006)]; b_=[(lambda h:h[0]+h[1]*.002)(ag.find_nearest(x)) for x in b_[1:]]; fita([p]+b_,ag,.0075,"luva2",.0026,afina=False,longe=.05)
    # Costura nas costas da mao.
    for u_ in(-.016,.0,.016): fita([sup(t,u_*(1+.4*t))[0] for t in(.08,.24,.40)],ag,.0011,"costura",.0010,longe=.05)
    return g
luva("L",.10,.020); luva("R",.52,.016)
# ---------- botas: as mesmas medidas da Tinta, levadas para o pe dela
antes=set(sc.objects); exec(open(A_+"/../tinta_v2/botas.py").read(),dict(globals())); dx_=ossos["canela.L"][1]-Vector((.158,.049,.098)); print("BOTA",tuple(round(x,3) for x in dx_))
for o in set(sc.objects)-antes:
    lado_=1 if sum((o.matrix_world@v.co).x for v in o.data.vertices)>0 else -1; o.data.transform(Matrix.Translation((lado_*dx_.x*.5,0,0))@Matrix.Scale(1.03,4))
