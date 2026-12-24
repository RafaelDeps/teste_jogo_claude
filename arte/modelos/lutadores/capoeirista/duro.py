"""Etapa final: veste o Capoeirista e poe o berimbau nas costas. Grava pronto.blend."""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[A_,A_+"/../oficina"]
import bpy; bpy.ops.wm.open_mainfile(filepath=A_+"/heroi.blend")
from tecido import *
from desenho import *
sc=bpy.context.scene; O=bpy.data.objects; corpo=O["corpo"]
cores({"calca":"#e9e1cf","faixa":"#1f9a58","faixa2":"#e6a72e","colete":"#1d5b43","colete2":"#e2a22c","forro":"#7a2f2a","corda":"#1fae62","corda2":"#f0b62e","corda3":"#2c5fc4","couro":"#5a3826","lenco":"#e8a02a","ouro":"#e0a93c","madeira":"#a8743f","cabaca":"#c07a30","cabaca2":"#2a1a14","palha":"#d8b878","conta":"#f2ead8","conta2":"#c23a2a","conta3":"#1fae62","buzio":"#f3e6cf","arame":"#5dffa0","aceso":"#4dff96","pedra":"#6f6a62","cabelo":"#1c1210","pele":"#7d4b2e","olho":"#ffffff"})
traz(A_+"/","calca","colete"); cl,co=O["calca"],O["colete"]; B_={b.name:(b.head_local.copy(),b.tail_local.copy()) for b in O["esqueleto"].data.bones}; bpy.context.view_layer.update(); pele=arvore(corpo)
r_=random.Random(8); u_=r_.uniform; ZC=B_["cintura"][0].z; ZP=B_["pescoco"][0].z; CY=-.005; UP=Vector((0,0,1)); ZJ=B_["canela.L"][0].z
q=corpo["cabeca"]; MC=Matrix([q[i*4:i*4+4] for i in range(4)]); RC=MC.to_3x3(); hc=lambda x,y,z:MC@Vector((x,y,z)); EC=RC.to_scale().x
exec(open(A_+"/berimbau.py").read())
# Tronco sem os bracos: o que da a volta na cintura nao pode encostar neles.
tronco=BVHTree.FromPolygons([v.co.copy() for v in corpo.data.vertices],[tuple(p.vertices) for p in corpo.data.polygons if not dono[p.vertices[0]].startswith(("braco","antebraco","mao"))])
# ---------- abada: pregas no joelho e na boca, listra do lado, barra gasta
bm=bmesh.new(); bm.from_mesh(cl.data); bmesh.ops.subdivide_edges(bm,edges=bm.edges,cuts=2,use_grid_fill=True,smooth=1); bm.normal_update()
for v in bm.verts:
    c=v.co; n=2.4*noise.noise(Vector((c.x*5,c.y*5,c.z*4))); a=math.atan2(c.y-.01,abs(c.x)-.15)
    v.co+=v.normal*(.0070*math.exp(-((c.z-ZJ)/.075)**2)*math.sin(c.z*80+n)+.0065*math.exp(-((c.z-.82)/.15)**2)*math.sin(c.z*26+c.x*40+n*1.8)+.0080*suave(ZJ-.06,.22,c.z)*math.sin(a*5+n*1.5)+.0070*math.exp(-((c.z-(ZC-.05))/.05)**2)*math.sin(math.atan2(c.x,-c.y)*24+n))
bm.to_mesh(cl.data); bm.free(); mod(cl,'SMOOTH',factor=.4,iterations=2); L_cl=bordas(cl); fcl=Fora(arvore(cl),pele); grossura(cl,["calca"],.004); acl=arvore(cl)
for s,l in((1,"L"),(-1,"R")):
    H0,K0=B_["coxa."+l]; F0=B_["canela."+l][1]
    for dy,mt,w in((-.013,"faixa",.0078),(.007,"faixa2",.0050)):
        P=[]
        for i in range(24):
            z=ZC-.05-.042*i
            if z<F0.z+.055: break
            t=(H0.z-z)/(H0.z-K0.z); m=H0.lerp(K0,t) if t<1 else K0.lerp(F0,(K0.z-z)/(K0.z-F0.z)); m=Vector((m.x,m.y,z)); h=fcl.ray_cast(m+Vector((s*.4,dy,0)),Vector((-s,0,0)),.6)
            if h[0]: P.append(h[0])
        fita(P,fcl,w,mt,.0012,afina=False,longe=.06,passo=.012)
for l in [l for l in L_cl if sum(c.z for c in l)/len(l)<.4][:2]: m=sum(l,Vector())/len(l); debrum(reparte(l,90),fcl,lambda p,B:B.z>0,.020,"calca",.0032,.003,nome="barra")
# Remendo costurado no joelho direito.
K=B_["canela.R"][0]; G=[]
for i in range(9):
    l=[]
    for j in range(9): u,w=i/4-1,j/4-1; x=K.x+.004+.046*u+.004*w; z=K.z+.075+.050*w-.004*u; h=fcl.ray_cast(Vector((x,-.6,z)),FR,.7); b_=max(abs(u),abs(w)); l.append(h[0]+Vector((0,-1,0))*(.0062 if b_<.9 else .0035))
    G.append(l)
loft("remendo",G,"faixa",fecha=False)
for u in(-.86,.86):
    for q in range(7): w=-.8+1.6*q/6; a_=lambda k,e:G[int(round((k+1)*4))][int(round((e+1)*4))]; c=G[0 if u<0 else 8][int(round((w+1)*4))]; fio([c+Vector((-.006,-.003,0)),c+Vector((.006,-.003,.001))],.0012,"faixa2",3,"remendo",5)
# ---------- corda trancada na cintura, com as duas pontas soltas no lado esquerdo
zc=ZC-.030; Rc=cintura(zc,CY,[tronco,acl],alt=.022); EC3={0:"corda",1:"corda2",2:"corda3"}
def tresfios(eixo,raio,voltas,nome,n=220,m=8):
    c=curva(eixo,n); X=UP
    for k in range(3):
        pts=[]
        for i,p in enumerate(c):
            t=i/n; T=(c[min(n,i+1)]-c[max(0,i-1)]).normalized(); U=(X-T*X.dot(T)); U=U.normalized() if U.length>.05 else T.orthogonal().normalized(); W=T.cross(U); r=raio(t); a=math.tau*(voltas*t+k/3); pts.append(p+U*(r*.95*math.sin(a))+W*(r*.50*math.sin(2*a)))
        fio(pts,lambda t:raio(t)*.60,EC3[k],n,nome,m)
tresfios([na_cintura(Rc,CY,zc+.006*math.sin(math.radians(g)),g,.015) for g in range(0,361,12)],lambda t:.0165,17,"corda")
Gn=32; pn=na_cintura(Rc,CY,zc,Gn,.026); dn=(pn-Vector((0,CY,zc))).normalized(); Tn=UP.cross(dn).normalized()
for k,(a,b) in enumerate((((-.020,.010),(.018,-.012)),((-.016,-.014),(.020,.014)))): tresfios([pn+Tn*a[0]+UP*a[1]-dn*.006,pn+dn*.016,pn+Tn*b[0]+UP*b[1]-dn*.006],lambda t:.0150,1.6,"corda",40)
PONTAS=[]
for sx,Lp in((-.016,.44),(.020,.35)):
    P=[pn+Tn*sx-dn*.004]
    for i in range(1,9):
        z=zc-Lp*i/8; h=fcl.ray_cast(Vector((pn.x,-.6,z))+Tn*(sx*(1+.4*i/8)),FR,1.0)[0]; y=min((h.y if h else 0)-.020,P[-1].y+.012); P.append(Vector((pn.x+Tn.x*sx*(1+.5*i/8)+.004*math.sin(i*1.3),y,z)))
    PONTAS.append(P); tresfios(P,lambda t:.0140,Lp*13,"pontas",90); f=P[-1]
    torno([(.012,.012),(.0165,.006),(.0165,-.006),(.012,-.012)],"ouro",Matrix.Translation(f+UP*.004),18,"pontas")
    for k in range(9): a=math.tau*k/9; fio([f,f+Vector((.012*math.cos(a),.012*math.sin(a),-.028)),f+Vector((.018*math.cos(a+.2),.016*math.sin(a+.2),-.066-.010*(k%2)))],lambda t:.0052*(1-.5*t),EC3[k%3],8,"pontas",6)
# ---------- colete aberto: verde gasto, barra amarela, costura e simbolo nas costas
me=co.data; L_co=bordas(co); grossura(co,["colete","forro"],.0055); aco=arvore(co); fco=Fora(aco,pele); mC=Vector((0,0,(ZC+ZP)/2))
for l in L_co[:3]:
    n=max(60,int(sum((a-b).length for a,b in zip(l,l[1:]))/.009)); Q=reparte(l,n)
    for _ in range(6): Q=[(Q[i-1]+2*Q[i]+Q[(i+1)%n])/4 for i in range(n)]
    Q=[(lambda h:h[0]+h[1]*.0012)(fco.find_nearest(p)) for p in Q]; fio(Q+[Q[0]],.0060,"colete2",n,"debrum",8)
def nas_costas(x,z): h=fco.ray_cast(Vector((x,.8,z)),Vector((0,-1,0)),1.2); return h[0]
ZS=ZP-.175     # roda pintada nas costas: circulo aberto e tres pernas girando
fita([nas_costas(.082*math.cos(t),ZS+.082*math.sin(t)) for t in[math.radians(100+320*k/40) for k in range(41)]],fco,.0075,"colete2",.0012,longe=.06,afina=False)
for k in range(3):
    a=math.tau*k/3+.5; fita([nas_costas(r*math.cos(a+r*13),ZS+r*math.sin(a+r*13)) for r in[.006+.0052*k_ for k_ in range(11)]],fco,.0085,"corda",.0013,longe=.06)
# ---------- lenco amarrado na testa, com o no atras
A=[]; N_=72; cb=lambda a:Vector((0,-.012,1.628+.010*math.cos(a)))
Q=[]
for i in range(N_):
    a=math.tau*i/N_; d=Vector((math.sin(a),-math.cos(a),0)); h=pele.ray_cast(MC@(cb(a)+d*.3),(RC@-d).normalized(),1)[0]; Q.append(h)
for _ in range(3): Q=[(Q[i-1]+2*Q[i]+Q[(i+1)%N_])/4 for i in range(N_)]
for i in range(N_+1):
    a=math.tau*(i%N_)/N_; p=Q[i%N_]; d=(RC@Vector((math.sin(a),-math.cos(a),0))).normalized(); on=.0018*math.sin(a*9)+.0012*math.sin(a*17+1); A.append([p+d*e+UP*z for e,z in((-.004,-.017),(.0050,-.0165),(.0085+on,-.009),(.0065,-.002),(.0090-on,.006),(.0060,.0155),(-.004,.017))])
loft("lenco",A,"lenco",fecha=False)
nl=Q[N_//2]+(RC@Vector((0,1,0))).normalized()*.012
torno([(.0001,.014),(.012,.012),(.017,.002),(.013,-.010),(.0001,-.014)],"lenco",base(nl,(RC@Vector((0,1,0))),(1,0,0)),18,"lenco",lambda a,h:1+.18*math.cos(2*a))
MECHAS_=[]
for s,Lf in((1,.17),(-1,.13)):
    G=[]; P=[nl+Vector((s*.008,.002,0)),nl+Vector((s*.030,.018,-.030)),nl+Vector((s*.040,.026,-.085)),nl+Vector((s*.034,.034,-Lf))]; c=curva(P,16)
    for i,p in enumerate(c): t=i/16; w=.010+.013*suave(0,.8,t)*(1 if t<.97 else .8); G.append([p+Vector((w*k,.004*math.sin(k*3+t*9),.006*abs(k)*(1 if s>0 else -1))) for k in(-1,-.5,0,.5,1)])
    f=loft("lenco_p",G,"lenco",fecha=False); mod(f,'SOLIDIFY',thickness=.003,offset=0); MECHAS_.append(P)
# ---------- dreads curtos
from mecha import *
C1,C2,C3=linear("#0f0807"),linear("#4a2a1c"),linear("#b9803e"); LOC=[]
CB=Vector((0,-.012,1.600))
def dread(az,el,L,r,cai=1.0,lado=0.0,frente=0.0,ponta=False):
    a,e=math.radians(az),math.radians(el); d=Vector((math.sin(a)*math.cos(e),-math.cos(a)*math.cos(e),math.sin(e))); D=(RC@d).normalized(); h=pele.ray_cast(MC@(CB+d*.25),-D,1)[0]
    if h is None: return
    hz=Vector((D.x+lado,D.y-frente,0)); hz=hz.normalized() if hz.length>.05 else Vector((0,1,0)); P=[h-D*.006]; p=h; v=D*1.0+UP*.15+hz*.25; n=9; g=L/n
    for i in range(n): v=(v.normalized()+Vector((0,0,-.42*cai))+hz*.05+Vector((u_(-1,1),u_(-1,1),0))*.10); p=p+v.normalized()*g; hh=pele.find_nearest(p); k=(p-hh[0]).dot(hh[1]); p=p if k>=r+.012 else p+hh[1]*(r+.012-k); P.append(p.copy())
    c=curva(P,26); fase=u_(0,9); A=[]
    for i,q_ in enumerate(c): t=i/26; T=(c[min(26,i+1)]-c[max(0,i-1)]).normalized(); rr=r*(.85+.20*math.sin(t*L*230+fase)+.10*math.sin(t*L*510+2*fase))*(1-.45*suave(.80,1,t)); A.append(anel(base(q_,T,(1,.2,.1)),rr,rr*.92,9,fase=t*6))
    o=loft("dread",A,"cabelo",tampa=True); cl_=u_(.2,.9); colore(o,lambda v:(lambda t,j:mistura(mistura(C1,C2,.25+.45*cl_*abs(math.sin(t*L*230+fase+j))),C3,.75*suave(.66,.98,t)*cl_))((v.index//9)/26,v.index%9*.7)); LOC.append(o)
    if ponta:
        t0=.62; i=int(26*t0); T=(c[i+1]-c[i]).normalized()
        for k in range(2 if r_.random()<.5 else 1): torno([(r*.9,-.006),(r*1.32,-.004),(r*1.32,.004),(r*.9,.006)],"ouro" if r_.random()<.6 else "conta3",base(c[i+k*3],T,(1,.2,.1)),12,"anel_c")
# De baixo para cima: cada fileira cobre a raiz da outra. A frente cai para o lado direito dele e deixa o rosto livre.
for az in range(-150,181,17): 
    if abs(az)<74: continue
    dread(az+u_(-4,4),12 if abs(az)>105 else 26,u_(.15,.20),.0098,1.0,ponta=r_.random()<.3)
for az in range(-180,180,19):
    f=abs(az)<62; dread(az+u_(-4,4),44,u_(.10,.12) if f else u_(.16,.215),.0104,.95,lado=(-1.6 if az<25 else 1.0) if f else 0,frente=0,ponta=r_.random()<.3)
for az in range(-180,180,28): f=abs(az)<60; dread(az+u_(-6,6),63,u_(.12,.15) if f else u_(.15,.19),.0108,.80,lado=(-1.5 if az<20 else 1.2) if f else 0,ponta=r_.random()<.35)
for az in(0,95,185,270): dread(az+20,82,u_(.14,.17),.0108,.75,lado=u_(-1,1),ponta=True)
ativo(LOC[0]); [x.select_set(True) for x in LOC]; bpy.ops.object.join(); bpy.context.view_layer.objects.active.name="cabelo"
# Casca escura no couro cabeludo, para nao aparecer pele entre os dreads.
bm=bmesh.new(); bm.from_mesh(corpo.data); IC=MC.inverted(); bmesh.ops.delete(bm,geom=[v for v in bm.verts if (IC@v.co).z<1.6475 or v.co.z<1.6],context='VERTS')
[bm.verts.layers.float_color.remove(l) for l in list(bm.verts.layers.float_color)]; [bm.verts.layers.deform.remove(l) for l in list(bm.verts.layers.deform)]; bm.normal_update()
for v in bm.verts: v.co+=v.normal*(.0045+.002*noise.noise(v.co*90))
m_=bpy.data.meshes.new("casca"); bm.to_mesh(m_); bm.free(); cs=O.new("casca",m_); sc.collection.objects.link(cs); pinta(cs,["cabelo"]); [setattr(p,"use_smooth",True) for p in m_.polygons]; colore(cs,lambda v:C1)
# ---------- contas, brinco, pulseiras e tornozeleira
def contas(P,r,mats,nome,fecha=False):
    n=int(sum((a-b).length for a,b in zip(P,P[1:]))/(r*1.9)); Q=reparte(P,n,fecha)
    for i,p in enumerate(Q): m=mats[i%len(mats)]; torno([(.0001,r*.9),(r*.75,r*.62),(r,0),(r*.75,-r*.62),(.0001,-r*.9)],m,Matrix.Translation(p),8,nome)
    return Q
def buzio(M,k=1.0): torno([(.0001,.013*k),(.0055*k,.010*k),(.0085*k,.002*k),(.0070*k,-.007*k),(.0001,-.012*k)],"buzio",M,14,"conta",lambda a,h:1-.22*suave(.7,1,math.sin(a))); fio([M@Vector((0,.0074*k,.008*k)),M@Vector((0,.0082*k,0)),M@Vector((0,.0068*k,-.007*k))],.0011*k,"cabaca2",8,"conta",5)
for q_,prof,mats in((74,.115,["conta","conta","conta2"]),(80,.180,["conta3","conta2","conta","conta"])):
    P=[]
    for i in range(33):
        a=math.radians(-q_+2*q_*i/32); P.append(Vector((.090*math.sin(a),0,ZP-.018-prof*(math.cos(a)-math.cos(math.radians(q_))))))
    P=[(lambda h:(h[0]+h[1]*.006) if h[0] else p)(pele.ray_cast(Vector((p.x,-1,p.z)),FR,2)) for p in P]; Q=contas(P,.0056,mats,"conta"); c=Q[len(Q)//2]
    if prof>.15: buzio(base(c+Vector((0,-.004,-.018)),UP,(1,0,0))@Matrix.Rotation(math.pi,4,'Z'),1.5)
fio([hc(-.0815+.0*k,-.004+.0085*math.cos(math.tau*k/14),1.5405+.0085*math.sin(math.tau*k/14)) for k in range(15)],.0022,"ouro",30,"brinco",7)
def junta_ao_redor(P0,P1,t,n=30,f=.006):
    e=(P1-P0).normalized(); c=P0.lerp(P1,t); X=e.orthogonal().normalized(); Y=e.cross(X); R=[]
    for i in range(n+1):
        a=math.tau*(i%n)/n; d=X*math.cos(a)+Y*math.sin(a); h=pele.ray_cast(c,d,.12); R.append((h[0] if h[0] else c+d*.03)+d*f)
    return R
P0,P1=B_["antebraco.L"]; e=(P1-P0).normalized()
for k,t in enumerate((.86,.905)): contas(junta_ao_redor(P0,P1,t),.0058,(["conta","conta2"],["conta3","corda2"])[k],"pulso")
voltas(pele,P0.lerp(P1,.70),e,.003,.4,.024,.003,"couro",ate=.12,n=44,max_=1.7,nome="punho"); 
for dt in(-.010,.010): voltas(pele,P0.lerp(P1,.70)+e*dt,e,.003,.4,.0030,.0058,"palha",ate=.12,n=44,max_=1.7,nome="punho")
P0,P1=B_["antebraco.R"]; e=(P1-P0).normalized()
for k in range(5): voltas(pele,P0.lerp(P1,.70+.058*k),e,.006*(-1)**k,k*1.1,.0125,.0026+.0006*(k%2),"calca",ate=.12,n=44,max_=1.7,nome="punho")
P0,P1=B_["canela.R"]; Q=contas(junta_ao_redor(P0,P1,.93,34,.007),.0062,["conta3","corda2","conta"],"tornozelo")
P0,P1=B_["canela.L"]; e=(P1-P0).normalized()
for k in range(3): voltas(pele,P0.lerp(P1,.90+.030*k),e,.004*(-1)**k,k*1.3,.0085,.0028,"faixa2",ate=.12,n=40,max_=1.8,nome="tornozelo")
# Berimbau nas costas, a alca no peito e o caxixi na cintura.
YB=max((aco.ray_cast(Vector((x,.8,z)),Vector((0,-1,0)),1)[0] or Vector((0,.12,0))).y for x in(-.10,-.05,0,.05,.10) for z in(ZC+.16,ZC+.25,ZP-.10))
antes=set(sc.objects); A0,B0=Vector((-.330,YB+.045,ZC-.330)),Vector((.330,YB+.035,ZC+.880)); no,E_,F_,X_=berimbau(A0,B0,Vector((.10,1,.05)),"b_")
atr_=BVHTree.FromPolygons([v.co.copy() for v in co.data.vertices]+[v.co.copy() for v in corpo.data.vertices],[tuple(p.vertices) for p in co.data.polygons]+[tuple(i+len(co.data.vertices) for i in p.vertices) for p in corpo.data.polygons if not dono[p.vertices[0]].startswith(("braco","antebraco","mao"))])
def alca(P,w,nome,mat):
    c=curva(P,60); n=len(c)-1; D=[]; R=[]
    for p in c: o_=Vector((p.x*.6,.012,min(p.z,ZP-.09))); d=(p-o_).normalized(); h=atr_.ray_cast(o_+d*.6,-d,.6)[0]; D.append((o_,d)); R.append((h-o_).length if h else (p-o_).length)
    R=[max(R[max(0,i-2):i+3]) for i in range(n+1)]
    for _ in range(5): R=[(R[max(0,i-1)]+2*R[i]+R[min(n,i+1)])/4 for i in range(n+1)]
    Q=[o_+d*(r+.0045) for (o_,d),r in zip(D,R)]; A=[]
    for i,q in enumerate(Q): T=(Q[min(n,i+1)]-Q[max(0,i-1)]).normalized(); N=D[i][1]; N=(N-T*N.dot(T)).normalized(); X=T.cross(N); A.append([q+X*w-N*.004,q+X*w*.97+N*.0030,q+X*w*.6+N*.0044,q-X*w*.6+N*.0044,q-X*w*.97+N*.0030,q-X*w-N*.004])
    loft(nome,A,mat,tampa=True); return Q
al=alca([Vector((.125,YB,ZP-.08)),Vector((.120,.05,ZP+.03)),Vector((.112,-.06,ZP-.02)),Vector((.045,-.16,ZP-.15)),Vector((-.060,-.15,ZC+.17)),Vector((-.150,-.08,ZC+.06)),Vector((-.165,.03,ZC+.02)),Vector((-.120,YB,ZC+.05))],.0150,"alca","couro")
c=al[24]; h=atr_.find_nearest(c); torno([(.0001,.007),(.013,.006),(.0175,.003),(.0175,-.002)],"ouro",base(c+h[1]*.004,h[1],UP),20,"moeda"); fio([c+h[1]*.0105+Vector((.009*math.cos(t),0,.009*math.sin(t))) for t in[math.tau*k/12 for k in range(13)]],.0013,"couro",20,"moeda",5)
g=300; pc_=na_cintura(Rc,CY,zc-.085,g,.052); caxixi(Matrix.Translation(pc_)@Matrix.Rotation(math.radians(8),4,'Y')); fio([pc_+Vector((0,0,.078)),na_cintura(Rc,CY,zc,g,.030)],.0040,"palha",6,"caxixi")
apaga(corpo,lambda v:.30<v.co.z<ZC-.075 and abs(v.co.x)<.30)
sc["pontas"]=[x for P in PONTAS for p in P for x in p]; sc["lencos"]=[x for P in MECHAS_ for p in P for x in p]; sc["berimbau"]=[x for l in base(no(.27),E_,F_) for x in l]
print("PRONTO",len([o for o in sc.objects if o.type=='MESH']),sum(len(o.data.vertices) for o in sc.objects if o.type=='MESH')); bpy.ops.wm.save_as_mainfile(filepath=A_+"/pronto.blend")
