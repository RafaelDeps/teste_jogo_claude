"""Etapa final: veste e arma o DJ. Grava pronto.blend."""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[A_,A_+"/../oficina"]
import bpy; bpy.ops.wm.open_mainfile(filepath=A_+"/heroi.blend")
from tecido import *
from desenho import *
sc=bpy.context.scene; O=bpy.data.objects; corpo=O["corpo"]
cores({"puffer":"#d62c78","puffer2":"#231d33","forro":"#f0a53a","camisa":"#e9e2d2","calca":"#1f4a50","faixa":"#ece7da","faixa2":"#d62c78","tenis":"#e8e3d8","tenis2":"#26b8ad","sola":"#d9d2c2","madeira":"#a9713f","tela":"#1c1a20","borracha":"#2b2830","cone":"#4a4650","ferro":"#8e8b88","ouro":"#e0a93c","plastico":"#2a2733","plastico2":"#e9e4da","vinil":"#17141c","fitaprata":"#aeb0b4","adesivo":"#f2c12e","adesivo2":"#35cfc2","lente":"#ffffff","cabo":"#1a171e","aceso":"#ff3f95","aceso2":"#2fe8d6","cabelo":"#f0d98a","pele":"#96603f","olho":"#ffffff"})
traz(A_+"/","calca","jaqueta"); cl,ja=O["calca"],O["jaqueta"]; B_={b.name:(b.head_local.copy(),b.tail_local.copy()) for b in O["esqueleto"].data.bones}; bpy.context.view_layer.update(); pele=arvore(corpo)
r_=random.Random(5); u_=r_.uniform; ZC=B_["cintura"][0].z; ZP=B_["pescoco"][0].z; CY=-.005; UP=Vector((0,0,1)); TRONCO=("peito","cintura","quadril","pescoco")
q=corpo["cabeca"]; MC=Matrix([q[i*4:i*4+4] for i in range(4)]); RC=MC.to_3x3(); hc=lambda x,y,z:MC@Vector((x,y,z)); EC=RC.to_scale().x
exec(open(A_+"/som.py").read())
# ---------- camiseta larga
ca=recorte("camisa",lambda c,d:(d in TRONCO or d.startswith("clavicula")) and ZC-.05<c.z<ZP+.015 and abs(c.x)<.23,lambda c:.007+.016*suave(ZC+.16,ZC-.06,c.z),alisa=8)
bm=bmesh.new(); bm.from_mesh(ca.data); bmesh.ops.subdivide_edges(bm,edges=bm.edges,cuts=1,use_grid_fill=True); bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>4]); bm.normal_update()
for v in bm.verts: c=v.co; n=2*noise.noise(Vector((c.x*6,c.y*6,c.z*4))); v.co+=v.normal*(.0050*suave(ZC+.25,ZC,c.z)*math.sin(c.x*52+c.z*24+n*2)+.0030*math.sin(c.z*46-c.x*30+n*3)*suave(ZC-.05,ZC+.1,c.z))
bm.to_mesh(ca.data); bm.free(); grossura(ca,["camisa"],.004); aca=arvore(ca)
# Gola redonda canelada.
G_=[]
for i in range(61): a=math.tau*(i%60)/60; d=Vector((math.sin(a),-math.cos(a),0)); z=ZP-.012-.030*suave(-.2,1,math.cos(a)); h=aca.ray_cast(Vector((0,.012,z))+d*.4,-d,.4)[0] or Vector((0,.012,z))+d*.08; G_.append(h)
for _ in range(3): G_=[(G_[(i-1)%60]+2*G_[i%60]+G_[(i+1)%60])/4 for i in range(61)]
A=[]
for i,p in enumerate(G_): T=(G_[(i+1)%60]-G_[(i-1)%60]).normalized(); A.append(anel(base(p,T,UP),.013,.0055+.0009*(i%2),10))
loft("camisa",A,"camisa")
# Estampa: raios de som a partir do meio do peito.
for i in range(9):
    a=math.radians(-80+20*i); r0,r1=.030,.062+.014*(i%2); f_=lambda r:(lambda h:h[0] if h[0] else Vector((r*math.sin(a),-.15,ZP-.17+r*math.cos(a))))(aca.ray_cast(Vector((r*math.sin(a),-1,ZP-.185+r*math.cos(a))),FR,2)); fita([f_(r0),f_((r0+r1)/2),f_(r1)],aca,.0052,"faixa2" if i%2 else "tenis2",.0006,longe=.05)
fita([(lambda h:h[0])(aca.ray_cast(Vector((.020*math.cos(t),-1,ZP-.185+.020*math.sin(t))),FR,2)) for t in[math.tau*k/16 for k in range(17)]],aca,.0045,"faixa2",.0006,longe=.05,afina=False)
# ---------- calca de agasalho com faixas do lado
bm=bmesh.new(); bm.from_mesh(cl.data); bmesh.ops.subdivide_edges(bm,edges=bm.edges,cuts=2,use_grid_fill=True,smooth=1); bm.normal_update()
for v in bm.verts:
    c=v.co; n=2.4*noise.noise(Vector((c.x*5,c.y*5,c.z*4))); v.co+=v.normal*(.0060*math.exp(-((c.z-.56)/.07)**2)*math.sin(c.z*90+n)+.0055*math.exp(-((c.z-.80)/.15)**2)*math.sin(c.z*28+c.x*42+n*1.8)+.0085*math.exp(-((c.z-.21)/.055)**2)*math.sin(c.z*105+math.atan2(c.y-.03,abs(c.x)-.17)*2+n*1.6))
bm.to_mesh(cl.data); bm.free(); mod(cl,'SMOOTH',factor=.4,iterations=2); fcl=Fora(arvore(cl),pele); grossura(cl,["calca"],.004); acl=arvore(cl)
for s,l in((1,"L"),(-1,"R")):
    H0,K0=B_["coxa."+l]; F0=B_["canela."+l][1]
    for dy,mt,w in((-.017,"faixa",.0062),(0,"faixa2",.0062),(.017,"faixa",.0062)):
        P=[]
        for z in[ZC-.04-.05*i for i in range(20)]:
            if z<F0.z+.10: break
            t=(H0.z-z)/(H0.z-K0.z); m=H0.lerp(K0,t) if t<1 else K0.lerp(F0,(K0.z-z)/(K0.z-F0.z)); m=Vector((m.x,m.y,z)); h=fcl.ray_cast(m+Vector((s*.4,dy,0)),Vector((-s,0,0)),.6)
            if h[0]: P.append(h[0])
        fita(P,fcl,w,mt,.0010,afina=False,longe=.06,passo=.012)
# Cos de elastico com cordao, por cima da camiseta.
RC_=cintura(ZC-.005,CY,[aca,acl],alt=.03); A=[]
for i in range(97):
    g=360*(i%96)/96; A.append([na_cintura(RC_,CY,ZC-.005+dz,g,f+.0018*math.sin(g*1.3)) for dz,f in((-.036,-.010),(-.034,.003),(-.012,.0065),(.012,.0065),(.030,.003),(.032,-.010))])
loft("cos",A,"faixa2",fecha=False)
for sx,L_ in((.014,.135),(-.016,.105)): p=na_cintura(RC_,CY,ZC-.005,sx*90,.010); fio([p,p+Vector((sx*.6,-.012,-.030)),p+Vector((sx*1.1,-.004,-L_*.6)),p+Vector((sx*.9,-.002,-L_))],.0034,"faixa",20,"cordao"); torno([(.0001,.010),(.0046,.008),(.0046,-.008),(.0001,-.010)],"ouro",Matrix.Translation(p+Vector((sx*.9,-.002,-L_-.006))),10,"cordao")
# ---------- jaqueta: rosa embaixo, preta em cima, forro laranja
acj=Fora(arvore(ja),pele); L_ja=bordas(ja); me=ja.data; e_=(B_["antebraco.L"][1]-B_["antebraco.L"][0]).normalized(); PA=B_["antebraco.L"][0]
def cor_j(c):
    q=Vector((abs(c.x),c.y,c.z)); t=(q-PA).dot(e_); alto=c.z>ZP-.103 if q.x<.23 else t<-.115; return 1 if alto or t>.135 else 0
bm=bmesh.new(); bm.from_mesh(me)   # emenda reta entre as cores
def risca(co,no,filtro): g=[f for f in bm.faces if filtro(f.calc_center_median())]; bmesh.ops.bisect_plane(bm,geom=list({v for f in g for v in f.verts}|{e for f in g for e in f.edges}|set(g)),plane_co=co,plane_no=no)
risca(Vector((0,0,ZP-.103)),UP,lambda c:abs(c.x)<.25)
for s in(1,-1):
    for t_ in(-.115,.135): risca(Vector((s*PA.x,PA.y,PA.z))+Vector((s*e_.x,e_.y,e_.z))*t_,Vector((s*e_.x,e_.y,e_.z)),lambda c,s=s:c.x*s>.21)
bm.to_mesh(me); bm.free(); mj=[cor_j(p.center) for p in me.polygons]; pinta(ja,["puffer","puffer2","forro"])
for p,m in zip(me.polygons,mj): p.material_index=m
mod(ja,'SOLIDIFY',thickness=.010,offset=-1,material_offset=2,material_offset_rim=0)
for p in ja.data.polygons: p.use_smooth=True
for p in ja.data.polygons:
    if p.material_index>2: p.material_index=2
aja=arvore(ja)
# Gola alta e gorda, aberta na frente.
R0=[]; C0=Vector((0,.012,0))
for f,(z,rr) in enumerate(((ZP-.010,.112),(ZP+.026,.100))):
    A=[]; N_=54
    for i in range(N_+1):
        g=48+264*i/N_; a=math.radians(g); d=Vector((math.sin(a),-math.cos(a),0)); fr=suave(95,48,min(g,360-g)); ponta=suave(0,.05,i/N_)*suave(1,.95,i/N_); c=C0+d*(rr+.016*abs(math.sin(a))+.004)+UP*(z-.030*fr-.4*0); r1,r2=.030*(.35+.65*ponta),.025*(.35+.65*ponta); r1*=1+.10*math.sin(g*.42+f); A.append([c+d*(math.cos(b)*r1)+UP*(math.sin(b)*r2) for b in[math.tau*j/14 for j in range(14)]])
    loft("gola",A,"puffer2",tampa=True)
# Punhos e barra de elastico.
for l_,s in(("L",1),("R",-1)):
    P0,P1=B_["antebraco."+l_]; e=(P1-P0).normalized(); voltas(pele,P0.lerp(P1,.80),e,.002,.3,.022,.013,"puffer2",ate=.12,n=48,max_=1.9,nome="barra",onda=.0014)
zh=ZC+.045; Rb=cintura(zh,CY,[BVHTree.FromPolygons([v.co.copy() for v in ja.data.vertices],[tuple(p.vertices) for p in ja.data.polygons if abs(p.center.x)<.19 and p.center.z<zh+.05])],alt=.02); A=[]
for i in range(81):
    g=17+326*i/80; A.append([na_cintura(Rb,CY,zh-.012+dz,g,f) for dz,f in((-.022,-.026),(-.024,-.012),(-.012,-.004+.0025*math.sin(g*1.1)),(.010,-.002+.0025*math.sin(g*1.1)),(.024,-.010),(.022,-.030))])
b_=loft("barra",A,"puffer2",fecha=False); mod(b_,'SOLIDIFY',thickness=.005,offset=-1)
# Ziper aberto dos dois lados e remendo de fita prateada.
fr_=[c for l in L_ja for c in l if c.y<-.03 and abs(c.x)<.12 and ZC+.05<c.z<ZP-.02]
for s in(1,-1):
    q=sorted([c for c in fr_ if c.x*s>.02],key=lambda c:-c.z)
    if len(q)>6: P=reparte(q,26,False); P=[P[0]]+[(a+b*2+c)/4 for a,b,c in zip(P,P[1:],P[2:])]+[P[-1]]; fio(P,.0050,"ouro",60,"ziper",8)
def na_jaqueta(x,z,y=-1): h=aja.ray_cast(Vector((x,y,z)),Vector((0,-y,0)),2); return h[0]
for (x0,z0),(x1,z1),w in(((.105,ZC+.20),(.150,ZC+.235),.012),((.118,ZC+.245),(.140,ZC+.190),.011)): fita([na_jaqueta(x0,z0),na_jaqueta((x0+x1)/2,(z0+z1)/2),na_jaqueta(x1,z1)],aja,w,"fitaprata",.0016,longe=.06,afina=False)
# ---------- corrente grossa com um alto-falante de pingente
P=[]
for i in range(25):
    a=math.radians(-78+156*i/24); P.append(Vector((.098*math.sin(a),0,ZP-.030-.125*(math.cos(a)-math.cos(math.radians(78))))))
P=[(lambda h:(h[0]+h[1]*.006) if h[0] else p)(aca.ray_cast(Vector((p.x,-1,p.z)),FR,2)) for p in P]; P=reparte(P,30,False)
for i in range(30):
    a,b=P[i],P[i+1]; T=(b-a); L_=T.length; T.normalize(); Nn=aca.find_nearest(a)[1]; X=T.cross(Nn).normalized(); N2=T.cross(X) if i%2 else X; c=(a+b)/2; el=[c+T*(math.cos(t)*L_*.72)+N2*(math.sin(t)*.0072) for t in[math.tau*k/14 for k in range(15)]]; fio(el,.0026,"ouro",16,"corrente",6)
c=P[15]; h=aca.find_nearest(c-UP*.028); falante(base(h[0]+h[1]*.008,(h[1]+UP*.12).normalized(),(1,0,0)),.024,"aceso","pingente","ouro")
# ---------- tenis de cano alto, enormes
for l,s in(("L",1),("R",-1)):
    F0=B_["pe."+l][0]; cp=[v.co for v in corpo.data.vertices if v.co.z<F0.z+.03 and v.co.x*s>0]; m=sum(cp,Vector())/len(cp); tras=max(c.y for c in cp); fre=min(c.y for c in cp); Lp=tras-fre+.030; xt=sum(c.x for c in cp if c.y>tras-.05)/max(1,sum(1 for c in cp if c.y>tras-.05)); xf=sum(c.x for c in cp if c.y<fre+.06)/max(1,sum(1 for c in cp if c.y<fre+.06))
    H=Vector((xt,tras+.016,0)); T=Vector((xf,fre-.020,0)); f=(T-H).normalized(); L=(T-H).length; X=Vector((-f.y,f.x,0))
    def pe_(t): M=Matrix((X,UP,f)).transposed().to_4x4(); M.translation=H+f*L*t; return M
    A=[]
    for t,w,al in((0,.022,.090),(.03,.036,.125),(.14,.045,.150),(.30,.047,.150),(.44,.050,.128),(.58,.056,.104),(.74,.059,.088),(.88,.054,.076),(.96,.038,.062),(1.0,.014,.040)): M=pe_(t); M.translation+=UP*(.032+al/2); A.append(anel(M,w,al/2,32,2.7))
    te=loft("tenis",A,"tenis",tampa=True); A=[]
    for z,rx,ry in((.10,.050,.060),(.135,.050,.058),(.16,.047,.054)): t=(z-F0.z)/.4; c=F0.lerp(B_["canela."+l][0],max(0,t)); A.append(anel(Matrix.Translation((c.x,c.y+.004,z)),rx,ry,36,2.3))
    cn=loft("cano",A,"tenis",tampa=True); ativo(te); cn.select_set(True); bpy.ops.object.join(); pinta(te,["tenis","tenis2"]); mod(te,'REMESH',mode='VOXEL',voxel_size=.0048,use_smooth_shade=True); mod(te,'SMOOTH',factor=.5,iterations=7); ate_=arvore(te)
    for p in te.data.polygons: c=p.center; t=(c-H).dot(f)/L; p.material_index=1 if (t<.24 and c.z>.05) or (t>.80 and c.z<.10) or (.42<t<.60 and c.z<.075) else 0
    # Sola grossa com bolha acesa no calcanhar.
    pf=((0,.026),(.05,.042),(.16,.050),(.32,.049),(.45,.052),(.6,.061),(.74,.065),(.86,.060),(.95,.043),(1.0,.016))
    def w_(t):
        for (a,b),(c,d) in zip(pf,pf[1:]):
            if t<=c: return b+(d-b)*(t-a)/(c-a)
        return pf[-1][1]
    S_=[i/40 for i in range(41)]; cont=lambda ex,z,al=0:[H+f*(L*t+(ex if t==1 else -ex if t==0 else 0))+X*(sg*(w_(t)+ex))+UP*(z+al*suave(.7,1,t)) for sg,q in((1,S_),(-1,S_[::-1])) for t in q]
    loft("sola",[cont(-.004,0,.012),cont(.004,.002,.012),cont(.0055,.012,.010),cont(.0030,.022,.006),cont(.0060,.030,.004),cont(.0040,.046,0),cont(-.004,.049,0)],"sola",tampa=True)
    for sg in(1,-1):
        for k in range(3): t=.07+.085*k; p=H+f*(L*t)+X*(sg*(w_(t)+.0045))+UP*.021; torno([(.0001,.0050),(.006,.0044),(.0105,.0020),(.0115,-.002)],"aceso2",base(p,X*sg,UP)@Matrix.Diagonal((.85,1.15,1,1)),16,"gel")
    # Cadarco largo e lingua gorda.
    def peito(t):
        if t<.42: u=t/.42; dg=Vector((0,.70+.2*u,-.75+.35*u)).normalized(); o_=H+f*L*(.64-.24*u)+UP*(.085+.05*u); h=ate_.ray_cast(o_-dg*.25,dg,.6)
        else: u=(t-.42)/.58; z=.158+.070*u; c=F0.lerp(B_["canela."+l][0],max(0,(z-F0.z)/.4)); h=ate_.ray_cast(Vector((c.x,-.6,z)),FR,1)
        return h[0],h[1]
    G=[]
    for i in range(11): t=i/10*.50; p,n=peito(t); G.append([p+n*(.006-.005*abs(w)/.024)+X*w for w in(-.024,-.014,0,.014,.024)])
    lg=loft("lingua",G,"tenis2",fecha=False); mod(lg,'SUBSURF',levels=1); mod(lg,'SOLIDIFY',thickness=.009,offset=0)
    for k in range(4):
        p,n=peito(.05+k*.125); a=ate_.find_nearest(p+X*.030); b=ate_.find_nearest(p-X*.030); fita([a[0],p+n*.008,b[0]],arvore(lg) if False else ate_,.0055,"faixa",.0085,n=12,longe=.05,afina=False,nome="cadarco")
# ---------- cabelo descolorido: casca de cachinhos curtos com corte de navalha
bm=bmesh.new(); bm.from_mesh(corpo.data); IC=MC.inverted()
lt=lambda b:(1.640-.030*suave(.054,.064,abs(b.x)) if b.y<-.055 else 1.632-.012*suave(-.055,.09,b.y))
bmesh.ops.delete(bm,geom=[v for v in bm.verts if (IC@v.co).z<lt(IC@v.co)+.001 or v.co.z<1.6],context='VERTS'); [bm.verts.layers.float_color.remove(l) for l in list(bm.verts.layers.float_color)]; [bm.verts.layers.deform.remove(l) for l in list(bm.verts.layers.deform)]
for _ in range(3): bmesh.ops.subdivide_edges(bm,edges=[e for e in bm.edges if e.calc_length()>.0028],cuts=1,use_grid_fill=True); bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>4])
bm.normal_update()
def cacho_(p):
    """Altura de cachinhos redondos: 1 no meio de cada um."""
    d,_=noise.voronoi(p*78); return max(0,1-d[0]*1.45),d[1]-d[0]
KK=[]
for v in bm.verts:
    b=IC@v.co; k,bo=cacho_(b+Vector((.0015,.002,.001))*noise.noise(b*140)); f=suave(0,.018,b.z-lt(b)); lado_=suave(.060,.085,abs(b.x))*suave(1.675,1.645,b.z); alt=(.004+.013*f)*(1-.75*lado_); v.co+=v.normal*((alt*(.45+.75*k)+.0012)*EC); KK.append((k,f,lado_))
bm.normal_update(); m_=bpy.data.meshes.new("cabelo"); bm.to_mesh(m_); bm.free(); hb=O.new("cabelo",m_); sc.collection.objects.link(hb); pinta(hb,["cabelo"]); [setattr(p,"use_smooth",True) for p in m_.polygons]
H0_,H1_,H2_,HR=(linear(h) for h in("#8a6a34","#ecd07c","#fff3c4","#2a1a12")); colore(hb,lambda v:(lambda k,f,l:mistura(mistura(H0_,mistura(H1_,H2_,suave(.55,1,k)),suave(.05,.55,k)),HR,max(.55*suave(.5,0,f),.65*l)*(1-.6*k)))(*KK[v.index]))
# ---------- oculos espelhado de armacao de metal
def lens(s):
    c=Vector((s*.0355,0,1.5755)); f_y=lambda x:-.1505+7.6*x*x; A=[]
    pt=lambda a,k:(lambda x,z:Vector((c.x+x*k,f_y(c.x+x*k)-.0030*(1-k*k),c.z+z*k)))(*(lambda ca,sa:(math.copysign(abs(ca)**.72,ca)*.0305*(1+.05*sa),math.copysign(abs(sa)**.80,sa)*(.0185 if sa>0 else .0205)*(1-.18*ca*s)+.0035*ca*s))(math.cos(a),math.sin(a)))
    N_=44; R=[MC@pt(math.tau*i/N_,1) for i in range(N_)]
    o=loft("lente",[R]+[[MC@pt(math.tau*i/N_,k) for i in range(N_)] for k in(.86,.66,.42,.18)]+[[MC@pt(0,0)]*N_],"lente")
    C1,C2,C3,C4=(linear(h) for h in("#ff4fa0","#ff9a3d","#38d6d0","#3a2f86"))
    def cor(v): b=IC@v.co; t=(b.z-1.555)/.041+.25*(b.x*s-.035)/.03; r=mistura(C1,C2,suave(0,.38,t)) if t<.38 else mistura(mistura(C2,C3,suave(.38,.68,t)),C4,suave(.72,1.0,t)); return mistura(r,(1,1,1),.65*suave(.0038,.0012,abs((b.x-c.x)+(b.z-c.z)*.55+.010)))
    colore(o,cor); fio(R+[R[0]],.0030,"ferro",88,"armacao"); 
    # Haste ate a orelha.
    e=MC@pt(0 if s>0 else math.pi,1); fio([e,hc(s*.0745,-.090,1.583),hc(s*.0815,-.045,1.584),hc(s*.0840,.004,1.580)],lambda t:.0034-.0008*t,"ferro",20,"armacao"); torno([(.0001,.0030),(.0036,.0024),(.0046,0)],"ouro",base(e,RC@Vector((s*.35,-1,.1)),(0,0,1)),10,"armacao")
for s in(1,-1): lens(s)
fio([hc(-.0085,-.1520,1.5795),hc(0,-.1590,1.5830),hc(.0085,-.1520,1.5795)],.0030,"ferro",14,"armacao"); fio([hc(-.030,-.1450,1.5975),hc(-.012,-.1555,1.5930),hc(.012,-.1555,1.5930),hc(.030,-.1450,1.5975)],.0026,"ouro",20,"armacao")
# ---------- fone gigante
A=[]
for i in range(41):
    a=math.radians(-97+194*i/40); R=.128+.006*math.cos(a); c=Vector((math.sin(a)*R*.86,.006,1.592+math.cos(a)*R*1.18)); d=Vector((math.sin(a),0,math.cos(a))).normalized(); w=.026*(1-.35*suave(.75,1,abs(i/20-1))); h=.0085; A.append([MC@(c+Vector((0,1,0))*(math.copysign(abs(math.cos(b))**.6,math.cos(b))*w)+d*(math.copysign(abs(math.sin(b))**.6,math.sin(b))*h)) for b in[math.tau*j/16 for j in range(16)]])
loft("fone",A,"plastico",tampa=True)
A=[[hc(*p) for p in l] for l in[(lambda a:[(math.sin(a)*.128*.86*.93,.006+dy,1.592+math.cos(a)*.134*1.18*.945) for dy in(-.020,0,.020)])(math.radians(-58+116*i/20)) for i in range(21)]]; al=loft("fone",A,"tenis2",fecha=False); mod(al,'SOLIDIFY',thickness=.012*EC,offset=0)
for i in range(13): a=math.radians(-54+9*i); c=Vector((math.sin(a)*.134*.86*1.055,.006,1.592+math.cos(a)*.134*1.18*1.045)); torno([(.0001,.0030),(.0034,.0026),(.0045,0)],"aceso2" if i%2 else "aceso",base(MC@c,RC@Vector((math.sin(a),0,math.cos(a))),(0,1,0)),10,"fone")
for s in(1,-1):
    Mf=base(hc(s*.079,.004,1.566),RC@Vector((s,-.05,.06)),(0,0,1))@Matrix.Scale(EC,4); el=lambda a,h:1+.10*abs(math.sin(a))**2 if False else 1
    torno([(.034,.000),(.0455,.004),(.0485,.013),(.0455,.022),(.038,.024)],"borracha",Mf,36,"fone"); torno([(.040,.020),(.0475,.024),(.0490,.034),(.0470,.044),(.0400,.050),(.0390,.047)],"puffer",Mf,40,"fone"); torno([(.0385,.047),(.0370,.0520),(.0340,.0525),(.0335,.047)],"aceso2",Mf,40,"fone"); torno([(.034,.046),(.024,.040),(.012,.043),(.0001,.046)],"cone",Mf,30,"fone")
    for k in range(3): a=math.tau*k/3+.5; fio([Mf@Vector((.034*math.cos(a),.034*math.sin(a),.0485)),Mf@Vector((0,0,.0515))],.0022*EC,"ferro",4,"fone")
    fio([Mf@Vector((.040,.012,.036)),Mf@Vector((.062,.010,.030)),hc(s*.112,.008,1.640)],.0050,"ferro",12,"fone"); fio([Mf@Vector((.040,-.012,.036)),Mf@Vector((.062,-.010,.030)),hc(s*.112,.002,1.640)],.0050,"ferro",12,"fone")
# ---------- toca-discos preso no antebraco esquerdo
P0,P1=B_["antebraco.L"]; e=(P1-P0).normalized(); fora=Vector((.86,-.42,.28)); fora=(fora-e*fora.dot(e)).normalized(); c=P0.lerp(P1,.60); h=aja.ray_cast(c+fora*.4,-fora,.4)[0] or c+fora*.08; MT=base(h-fora*.006,fora,e); antes=set(sc.objects)
caixote(MT,.092,.078,.022,"madeira","prato",.006); caixote(MT@Matrix.Translation((0,0,.021)),.088,.074,.004,"plastico2","prato",.0015); MD=MT@Matrix.Translation((-.012,0,.026))
torno([(.071,0),(.0735,.002),(.0735,.008),(.071,.010),(.0001,.010)],"ferro",MD,48,"prato",lambda a,h:1+(.012*math.sin(a*36) if .001<h<.009 else 0)); torno([(.0770,-.001),(.0770,.0012),(.0745,.0012),(.0745,-.001)],"aceso",MD,48,"prato"); disco(MD@Matrix.Translation((0,0,.0122)),.069,"vinil")
fio([MT@Vector(p) for p in((.074,.056,.030),(.074,.056,.044),(.070,.040,.045),(.050,-.012,.043),(.034,-.026,.041))],.0032,"ferro",22,"prato"); torno([(.0125,0),(.0125,.010),(.010,.012),(.0001,.012)],"plastico",MT@Matrix.Translation((.074,.056,.025)),20,"prato"); caixote(MT@Matrix.Translation((.0305,-.0295,.036))@Matrix.Rotation(.5,4,'Z'),.0075,.0050,.006,"ouro","prato",.001)
for y in(-.055,-.036): caixote(MT@Matrix.Translation((.079,y,.025)),.0050,.0070,.0045,"aceso2" if y<-.04 else "adesivo","prato",.0012)
for t in(.40,.80): voltas(arvore(ja),P0.lerp(P1,t),e,.002,.5,.011,.003,"cabo",ate=.16,n=44,max_=1.8,nome="tira")
# ---------- mao direita: soco inglas de alto-falante; mao esquerda: luva sem dedos
def dorso(l,s): P0,P1=B_["mao."+l]; e=(P1-P0).normalized(); d=Vector((s*.85,-.30,.30)); d=(d-e*d.dot(e)).normalized(); return P0,P1,e,d
for l,s in(("L",1),("R",-1)):
    P0,P1,e,d=dorso(l,s)
    for k,(t,i) in enumerate(((.06,.006),(.24,-.008),(.42,.008))): voltas(pele,P0.lerp(P1,t),e,i,k*1.3,.0125,.0022,"plastico",ate=.10,n=40,max_=1.9,nome="luva")
P0,P1,e,d=dorso("R",-1); h=pele.ray_cast(P0.lerp(P1,.30)+d*.2,-d,.3)[0]; falante(base(h+d*.010,d,e),.034,"aceso","luva_som"); torno([(.0375,-.012),(.0400,-.008),(.0395,.004),(.036,.006)],"puffer2",base(h+d*.010,d,e),32,"luva_som")
# ---------- paredao nas costas, com corneta por cima do ombro direito
YB=max((aja.ray_cast(Vector((x,.8,z)),Vector((0,-1,0)),1)[0] or Vector((0,.16,0))).y for x in(-.08,0,.08) for z in(ZC+.14,ZP-.08))
MP=Matrix.Translation((0,YB+.096,ZC+.255))@Matrix.Rotation(math.radians(-90),4,'X')@Matrix.Rotation(math.pi,4,'Z'); MP=Matrix(((-1,0,0,0),(0,0,1,0),(0,1,0,0),(0,0,0,1))); MP=Matrix.Translation((0,YB+.100,ZC+.275))@MP; paredao(MP)
corneta(Matrix.Translation((-.135,YB+.030,ZP+.110))@Matrix.Rotation(math.radians(-24),4,'Y')@Matrix.Rotation(math.radians(66),4,'X'),1.15,"corneta"); fio([(-.10,YB+.04,ZC+.42),(-.115,YB+.04,ZP+.02),(-.135,YB+.035,ZP+.095)],.0075,"ferro",10,"corneta"); fio([(-.07,YB+.04,ZC+.42),(-.115,YB+.05,ZP+.06)],.0055,"ferro",6,"corneta")
# Alcas por cima da jaqueta e cabos ate o fone e o toca-discos.
atr_=BVHTree.FromPolygons([v.co.copy() for v in ja.data.vertices],[tuple(p.vertices) for p in ja.data.polygons if abs(p.center.x)<(.20 if p.center.z<ZP-.12 else .24)])
def alca(P,w,nome):
    """Tira esticada por cima dos gomos: encosta so no alto de cada um."""
    c=curva(P,56); n=len(c)-1; D=[]; R=[]
    for p in c:
        o_=Vector((p.x*.75,.015,min(p.z,ZP-.10))); d=(p-o_).normalized(); h=atr_.ray_cast(o_+d*.6,-d,.6)[0]; D.append((o_,d)); R.append((h-o_).length if h else (p-o_).length)
    R=[max(R[max(0,i-4):i+5]) for i in range(n+1)]
    for _ in range(6): R=[(R[max(0,i-1)]+2*R[i]+R[min(n,i+1)])/4 for i in range(n+1)]
    Q=[o_+d*(r+.002) for (o_,d),r in zip(D,R)]; A=[]
    for i,q in enumerate(Q): T=(Q[min(n,i+1)]-Q[max(0,i-1)]).normalized(); N=D[i][1]; N=(N-T*N.dot(T)).normalized(); X=T.cross(N); A.append([q+X*w-N*.004,q+X*w*.97+N*.0035,q+X*w*.6+N*.0052,q-X*w*.6+N*.0052,q-X*w*.97+N*.0035,q-X*w-N*.004])
    loft(nome,A,"cabo",tampa=True); return Q
for s in(1,-1): alca([Vector((s*.100,YB,ZP-.09)),Vector((s*.112,.05,ZP+.03)),Vector((s*.118,-.05,ZP-.01)),Vector((s*.128,-.16,ZP-.12)),Vector((s*.150,-.13,ZC+.18)),Vector((s*.185,-.02,ZC+.12)),Vector((s*.150,YB,ZC+.13))],.0165,"alca")
fio([(.06,YB+.10,ZP-.02),(.09,YB+.12,ZP+.06),(.12,.10,ZP+.10),hc(.098,.045,1.535),hc(.110,.016,1.535)],.0045,"cabo",40,"cabo"); fio([(.125,YB+.05,ZC+.18),(.24,YB+.09,ZC+.06),(.37,.12,ZC+.03),MT@Vector((-.092,.03,.012))],.0055,"cabo",44,"cabo"); fio([(-.125,YB+.05,ZC+.18),(-.27,YB+.10,ZC+.02),(-.40,.09,ZC-.08),h+d*.004],.0055,"cabo",44,"cabo")
apaga(corpo,lambda v:(.11<v.co.z<ZC+.24 and abs(v.co.x)<.24) or v.co.z<=.11 or (.235<abs(v.co.x) and (Vector((abs(v.co.x),v.co.y,v.co.z))-PA).dot(e_)<.13 and v.co.z>1.0))
print("PRONTO",len([o for o in sc.objects if o.type=='MESH']),sum(len(o.data.vertices) for o in sc.objects if o.type=='MESH')); bpy.ops.wm.save_as_mainfile(filepath=A_+"/pronto.blend")
