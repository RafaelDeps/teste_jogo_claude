"""Etapa final: veste a Medica e poe o suporte de soro nas costas. Grava pronto.blend."""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[A_,A_+"/../oficina"]
import bpy; bpy.ops.wm.open_mainfile(filepath=A_+"/heroi.blend")
from tecido import *
from desenho import *
from mecha import *
sc=bpy.context.scene; O=bpy.data.objects; corpo=O["corpo"]
cores({"jaleco":"#cfcdb8","forro":"#8f9a8c","blusa":"#4a1730","calca":"#2b2a35","borracha":"#12936a","borracha2":"#0c5f48","bota":"#211d26","sola":"#15131a","couro":"#5a3420","ferro":"#8d8f96","latao":"#c0913f","vidro":"#b9d9cf","aceso":"#3dffb0","aceso2":"#2dffab","plastico":"#24232b","bolsa":"#cfe6d6","mascara":"#8fc7bd","tubo":"#2f9c78","etiqueta":"#e9e2c8","mancha":"#4c1420","tinta":"#1c1a20","espelho":"#e8eef2","costura":"#8d8a76","botao":"#3a3540","cabelo":"#17131a","pele":"#d3a37e","olho":"#ffffff"})
traz(A_+"/","calca","jaleco","luva","bota"); cl,ja,lu,bo=(O[n] for n in("calca","jaleco","luva","bota"))
B_={b.name:(b.head_local.copy(),b.tail_local.copy()) for b in O["esqueleto"].data.bones}; bpy.context.view_layer.update(); pele=arvore(corpo)
r_=random.Random(5); u_=r_.uniform; UP=Vector((0,0,1)); CY=-.012; ZC=B_["cintura"][0].z; ZP=B_["pescoco"][0].z; TRONCO=("peito","cintura","quadril","pescoco")
q=corpo["cabeca"]; MC=Matrix([q[i*4:i*4+4] for i in range(4)]); RC=MC.to_3x3(); IC=MC.inverted(); EC=RC.to_scale().x; hc=lambda x,y,z:MC@Vector((x,y,z))
def densa(o,n,maior):
    bm=bmesh.new(); bm.from_mesh(o.data)
    for _ in range(n): bmesh.ops.subdivide_edges(bm,edges=[x for x in bm.edges if x.calc_length()>maior],cuts=1,use_grid_fill=True,smooth=.6); bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>4])
    bm.to_mesh(o.data); bm.free()
def rugas(o,f):
    bm=bmesh.new(); bm.from_mesh(o.data); bm.normal_update()
    for v in bm.verts: v.co+=v.normal*f(v.co,2*noise.noise(Vector((v.co.x*6,v.co.y*6,v.co.z*5))))
    bm.to_mesh(o.data); bm.free()
# Manchas do jaleco: respingo verde do remedio, iodo velho e barra encardida.
JAL,JAL2,IODO,REM,BARRA=linear("#d6d4bf"),linear("#b3b29c"),linear("#7a3a1c"),linear("#1fae7a"),linear("#4a4538")
RESP=[(Vector((x,y,z)),r,c) for x,y,z,r,c in((.10,-.16,1.20,.040,REM),(.14,-.14,1.13,.022,REM),(-.15,-.13,1.36,.030,IODO),(-.16,-.16,.86,.075,IODO),(-.12,-.20,.77,.040,IODO),(.20,-.12,.74,.085,REM),(.26,-.05,.62,.050,REM),(.17,.16,.90,.070,IODO),(-.10,.19,.66,.095,REM),(-.24,.04,.60,.055,REM),(.05,.20,1.02,.030,IODO),(.27,.02,1.29,.030,REM),(-.28,.0,1.27,.028,IODO),(-.20,-.02,1.05,.050,REM))]
def cor_jaleco(v,zb=0):
    c=v.co; n=noise.noise(c*9); f=noise.noise(c*34); cor=mistura(JAL,JAL2,min(1,max(0,.35+.9*n)))
    for p,r,k in RESP:
        d=(c-p).length*(1+.35*noise.noise(c*22+p*7)+.18*f)
        if d<r*1.7:
            m=suave(r,r*.82,d); aro=suave(r*.70,r*.92,d)*m; cor=mistura(cor,k,.50*m+.32*aro)
        # Pingos em volta.
        if d<r*3.2:
            g,_=noise.voronoi(c*62+p); cor=mistura(cor,k,.65*suave(.20,.13,g[0])*suave(r*3.2,r*1.4,d))
    k=suave(.70,.44,c.z+.05*n+.03*f); return mistura(cor,BARRA,.72*k)
# ---------- gola alta vinho, canelada
bl=recorte("blusa",lambda c,d:(d in TRONCO or d.startswith("clavicula")) and ZC-.08<c.z<ZP+.075 and abs(c.x)<.19,.0045,alisa=5)
recorta(bl,lambda c:min(c.z-(ZC-.05),(ZP+.052-.012*suave(.04,-.07,c.y))-c.z),4); densa(bl,1,.007); pele_fora(bl,.004)
rugas(bl,lambda c,n:.0030*suave(ZP-.005,ZP+.02,c.z)*math.sin(c.z*190+n)+.0012*(1-suave(ZP-.02,ZP,c.z))*math.sin(c.x*300)+.0022*suave(ZC+.16,ZC,c.z)*math.sin(c.z*95-abs(c.x)*60+n)); grossura(bl,["blusa"],.003); abl=arvore(bl)
# ---------- calca de alfaiate enfiada na bota
densa(cl,1,.012); rugas(cl,lambda c,n:.0045*math.exp(-((c.z-.555)/.06)**2)*math.sin(c.z*95+n*1.4)+.0030*math.exp(-((c.z-.90)/.10)**2)*math.sin(c.z*40+c.x*40+n*2)); mod(cl,'SMOOTH',factor=.4,iterations=2); grossura(cl,["calca"],.004); acl=arvore(cl)
# ---------- jaleco: tronco e mangas dobradas acima do cotovelo
L_ja=bordas(ja); fja=Fora(arvore(ja),pele); grossura(ja,["jaleco","forro"],.0055,rim=0); aja=arvore(ja)
atr=BVHTree.FromPolygons([v.co.copy() for v in ja.data.vertices],[tuple(p.vertices) for p in ja.data.polygons if abs(p.center.x)<.205])
# Punho dobrado: tres voltas de pano, a de fora mais larga.
for l in L_ja:
    m=sum(l,Vector())/len(l)
    if abs(m.x)<.24: continue
    s="L" if m.x>0 else "R"; e=(B_["antebraco."+s][1]-B_["antebraco."+s][0]).normalized(); r=sum((p-m-e*(p-m).dot(e)).length for p in l)/len(l); X=e.cross(Vector((0,1,0))).normalized(); Y=e.cross(X); A=[]
    raio_=[]; 
    for i in range(48):
        a=math.tau*i/48; d=X*math.cos(a)+Y*math.sin(a); raio_.append(max((p-m).dot(d) for p in l))
    raio_=[(raio_[i-1]+2*raio_[i]+raio_[(i+1)%48])/4 for i in range(48)]
    for k,(h,f) in enumerate(((.004,-.006),(.010,.002),(.004,.0105),(-.010,.0125),(-.026,.0125),(-.040,.0115),(-.0435,.0080),(-.044,.0040),(-.050,.0085),(-.066,.0090),(-.072,.0060),(-.074,.000))):
        A.append([m+e*(h+.0045*math.sin(2*math.tau*i/48+k*.25+m.x*9))+(X*math.cos(math.tau*i/48)+Y*math.sin(math.tau*i/48))*(raio_[i]+f+.0022*math.sin(5*math.tau*i/48+k*.6)) for i in range(48)])
    loft("punho",A,"jaleco")
# Aba: do cinto ate a canela, em sino, aberta na frente e rachada atras.
base_=[atr,acl]; RW=cintura(ZC+.005,CY,base_,alt=.02); nt,nv=300,84; G0,G1=24,336; vs=[]; Z0=.40; RR=[cintura(z,CY,[acl],alt=.02) for z in [Z0+.05*i for i in range(17)]]
def barra(g): return .44+.030*math.cos(math.radians(g))+.012*noise.noise(Vector((g*.06,5,0)))
def fenda(g,z): return suave(9,0,abs(g-180))*suave(.86,.60,z)
RAI=[]
for i in range(nt+1):
    t=i/nt; g=G0+(G1-G0)*t; a=math.radians(g); fim=barra(g); RAI.append([]); r0=(na_cintura(RW,CY,0,g,0)-Vector((0,CY,0))).length+.004
    for k in range(nv+1):
        u=k/nv; z=ZC+.02+(fim-ZC-.02)*u; q=ZC+.02-z; f=max(0,min(15.99,(z-Z0)/.05)); m=int(f); perna=max((na_cintura(RR[x],CY,0,g+dg,0)-Vector((0,CY,0))).length for x in(max(0,m-1),m,m+1) for dg in(-8,0,8))
        # Pregas de alfaiate: poucas, largas, nascendo do cinto.
        r=max(r0+.155*q**1.05,perna+.028)+.017*math.sin(a*6+.9*math.sin(a*2+1)+q*.8)*suave(.05,.45,q)+.005*math.sin(a*15+q*4)*suave(.02,.2,q); r+=.030*suave(.10,.0,min(t,1-t))*suave(.15,.6,q); lado_=1 if g>180 else -1; ga=a+lado_*math.radians(5.5)*fenda(g,z); r+=.012*fenda(g,z)*lado_
        RAI[-1].append((r,ga,z))
RG=[[x[0] for x in l] for l in RAI]
for _ in range(26): RG=[[(RG[max(0,i-1)][k]+RG[min(nt,i+1)][k]+RG[i][max(0,k-1)]+RG[i][min(nv,k+1)])/4 if 0<k else RG[i][k] for k in range(nv+1)] for i in range(nt+1)]
for l,m_ in zip(RAI,RG): vs+=[Vector((0,CY,z))+Vector((math.sin(ga),-math.cos(ga),0))*r for (_,ga,z),r in zip(l,m_)]
meio=nt*(180-G0)/(G1-G0); fs=[(i*(nv+1)+k,i*(nv+1)+k+1,(i+1)*(nv+1)+k+1,(i+1)*(nv+1)+k) for i in range(nt) for k in range(nv) if not(abs(i+.5-meio)<.51 and k>30)]
ab=obj("aba",vs,fs,"jaleco",normal=False); fab=Fora(arvore(ab),acl); grossura(ab,["jaleco","forro"],.006,offset=0); aab=arvore(ab)
col=lambda i,k:vs[i*(nv+1)+k]
def risca_(pts,arv,larg=.0011,mat="costura",alto=.0008,nome_="risco"): return fita(pts,arv,larg,mat,alto,afina=False,longe=.05,nome=nome_)
# Pespontos da barra e das beiradas, e a costura do lado.
risca_([col(i,nv-4) for i in range(0,int(meio)-1,3)],fab); risca_([col(i,nv-4) for i in range(int(meio)+2,nt+1,3)],fab)
for i in(5,nt-5): risca_([col(i,k) for k in range(2,nv-1,3)],fab)
for g in(90,270): i=int(nt*(g-G0)/(G1-G0)); risca_([col(i,k) for k in range(0,nv,3)],fab,.0016,"tinta",.0006)
# Bolsos chapados com aba; do esquerdo dela saem uma tesoura e um termometro.
def bolso(g0,g1,z0,z1):
    A=[]; n=30
    for f,dg,dz in((.000,0,0),(.006,0,0),(.0085,.8,.004),(.0085,2.2,.010)):
        l=[]
        for a_,b_ in[(k/n,1) for k in range(n)]+[(1,1-k/n) for k in range(n)]+[(1-k/n,0) for k in range(n)]+[(0,k/n) for k in range(n)]:
            g=g0+dg+(g1-g0-2*dg)*a_; z=z0+dz+(z1-z0-2*dz)*b_-(.012*(abs(2*a_-1)**6) if b_<.5 else 0)*-1; d=Vector((math.sin(math.radians(g)),-math.cos(math.radians(g)),0)); h=fab.ray_cast(Vector((0,CY,z))+d*.8,-d,.7); l.append((h[0] if h[0] else Vector((0,CY,z))+d*.2)+d*f)
        A.append(l)
    o=loft("bolso",A,"jaleco"); C_=[]
    for a_ in range(9):
        for b_ in range(9):
            g=g0+2.2+(g1-g0-4.4)*a_/8; z=z0+.010+(z1-z0-.020)*b_/8; d=Vector((math.sin(math.radians(g)),-math.cos(math.radians(g)),0)); h=fab.ray_cast(Vector((0,CY,z))+d*.8,-d,.7); C_.append((h[0] if h[0] else Vector((0,CY,z))+d*.2)+d*(.0085+.006*math.sin(math.pi*a_/8)*math.sin(math.pi*b_/8)))
    obj("bolso",C_,[(i*9+j,i*9+j+1,(i+1)*9+j+1,(i+1)*9+j) for i in range(8) for j in range(8)],"jaleco"); return A[2]
for g0,g1 in((46,86),(274,314)):
    l=bolso(g0,g1,.80,.985); fb=Fora(arvore(O["bolso"]),acl); 
    # Vista do bolso.
    T=[]
    for dz,f in((-.030,.004),(-.031,.0125),(-.026,.0145),(.004,.0145),(.008,.012),(.008,.002)):
        r=[]
        for k in range(25): g=g0-1+(g1-g0+2)*k/24; d=Vector((math.sin(math.radians(g)),-math.cos(math.radians(g)),0)); h=fab.ray_cast(Vector((0,CY,.985+dz))+d*.8,-d,.7); r.append(h[0]+d*f)
        T.append(r)
    loft("bolso",T,"jaleco",fecha=False)
g=66; d=Vector((math.sin(math.radians(g)),-math.cos(math.radians(g)),0)); h=fab.ray_cast(Vector((0,CY,.99))+d*.8,-d,.7)[0]+d*.007; X=UP.cross(d).normalized()
for s in(1,-1):
    M=base(h+X*(.012*s)+UP*.038,d,X); fio([M@Vector((.013*math.cos(a),.0165*math.sin(a),0)) for a in[math.tau*k/20 for k in range(21)]],.0030,"ferro",30,"tesoura",8); fio([h+X*(.008*s)+UP*.022,h-X*(.003*s)-UP*.03],.0034,"ferro",4,"tesoura",8)
p=h+X*.046; torno([(.0001,-.03),(.0042,-.028),(.0042,.040),(.0055,.042),(.0055,.052),(.0030,.055),(.0001,.0555)],"etiqueta",base(p,(UP+X*.12).normalized(),d),14,"termometro")
# ---------- lapela: duas folhas viradas, ponta alta
def folha(s):
    zt,zb=ZP+.045,ZC+.105
    def beira(z):   # beirada da frente do jaleco naquela altura
        x=s*(.036+.070*suave(ZC-.02,ZP-.05,z)+.004); h=fja.ray_cast(Vector((x,-.6,z)),Vector((0,1,0)),1.0); return h[0],h[1]
    A=[]; n=26
    for i in range(n+1):
        t=i/n; z=zb+(ZP-.055-zb)*t; b,nr=beira(z); w=(.010+.080*suave(0,.62,t))*(1 if t<.74 else 1-.55*suave(.74,.78,t)); l=[]
        for k in range(9):
            u=k/8; h=fja.ray_cast(Vector((b.x+s*w*u,-.6,z+.030*u*suave(0,.7,t)+(.026*suave(.74,.80,t)*u))),Vector((0,1,0)),1.0); p,m_=(h[0],h[1]) if h[0] else (b,nr); l.append(p+m_*(.0045+.0085*math.sin(math.pi*min(1,u*1.1+.05))*(1-.4*u)+.002*(k==8)))
        A.append(l)
    o=loft("lapela",A,"jaleco",fecha=False); mod(o,'SOLIDIFY',thickness=.0045,offset=0); return o
for s in(1,-1): folha(s)
# Gola em pe atras do pescoco, dobrada para fora.
A=[]; C0=Vector((0,.004,ZP))
for k in range(57):
    g=58+244*k/56; a=math.radians(g); d=Vector((math.sin(a),-math.cos(a),0)); fr=suave(105,58,min(g,360-g)); r=.078+.016*abs(math.sin(a))+.012*fr; cx=C0+Vector((0,-.012*fr,0)); l=[]
    for dr,dz in((.004,-.030),(.000,.012),(-.002,.040),(.003,.053),(.012,.055),(.022,.046),(.036,.020),(.052,-.006),(.060,-.016-.020*fr)): l.append(cx+d*(r+dr*(1+.25*fr))+UP*(dz-.040*fr*(1 if dz<.02 else .7)))
    A.append(l)
go=loft("lapela",A,"jaleco",fecha=False); mod(go,'SOLIDIFY',thickness=.0045,offset=0)
# Costura das costas, dos ombros e a tira com dois botoes.
risca_([Vector((.0,.4,z)) and fja.ray_cast(Vector((0,.5,z)),Vector((0,-1,0)),1)[0] for z in[ZP-.03-.02*i for i in range(17)]],fja,.0014,"tinta",.0006)
for s in(1,-1): risca_([p for p in(fja.ray_cast(Vector((s*(.165+.012*math.sin(i*.5)),-.5 if i<9 else .5,ZP-.16+.014*(i if i<9 else 17-i))),Vector((0,1 if i<9 else -1,0)),1)[0] for i in range(18)) if p and abs(p.y)<.14],fja,.0012,"costura",.0008)
# Crachá torto no peito: retrato riscado.
def no_peito(x,z): h=fja.ray_cast(Vector((x,-.6,z)),Vector((0,1,0)),1); return h[0],h[1]
p,n_=no_peito(.128,1.335); M=base(p+n_*.004,n_,(1,0,.16)); placa("cracha",[(-.026,-.018),(.026,-.018),(.026,.018),(-.026,.018)],.0030,"etiqueta",M,.001); placa("cracha",[(-.021,-.011),(-.004,-.011),(-.004,.012),(-.021,.012)],.0036,"plastico",M,.0005)
for y in(.007,.000,-.007): placa("cracha",[(.001,y-.0016),(.021-.005*(y<0),y-.0016),(.021-.005*(y<0),y+.0016),(.001,y+.0016)],.0036,"tinta",M,.0003)
fio([M@Vector((-.024,.009,.0045)),M@Vector((-.012,.001,.0048)),M@Vector((-.001,-.010,.0045))],.0014,"mancha",8,"cracha",5); fio([M@Vector((-.003,.010,.0045)),M@Vector((-.012,.001,.0048)),M@Vector((-.023,-.010,.0045))],.0014,"mancha",8,"cracha",5)
# ---------- cinto de couro com fivela, bolsinha e rolo de gaze
Rc=cintura(ZC+.012,CY,[atr,aab,acl,abl],alt=.03); A=[]
for i in range(97): g=360*(i%96)/96; A.append([na_cintura(Rc,CY,ZC+.012+z,g,.004+f) for z,f in((-.024,-.004),(-.024,.003),(-.020,.0055),(.020,.0055),(.024,.003),(.024,-.004))])
loft("cinto",A,"couro",fecha=False)
def no_cinto(g,z=0,f=.012): p=na_cintura(Rc,CY,ZC+.012+z,g,f); a=math.radians(g); return p,Vector((math.sin(a),-math.cos(a),0))
for g,mt in((3,"latao"),):
    p,d=no_cinto(g,0,.011); M=base(p,d,UP.cross(d)); R_=[M@Vector((.024*math.copysign(abs(math.cos(a))**.5,math.cos(a)),.030*math.copysign(abs(math.sin(a))**.5,math.sin(a)),0)) for a in[math.tau*k/40 for k in range(41)]]; fio(R_,.0042,mt,60,"fivela",8); fio([M@Vector((-.022,0,.002)),M@Vector((.024,0,.004))],.0030,mt,4,"fivela",8)
def caixa(g,z,w,h,prof,mat,nome_):
    p,d=no_cinto(g,z,.008); M=base(p,d,UP.cross(d)); return placa(nome_,[(-w,-h),(w,-h),(w,h),(-w,h)],prof,mat,M,.006),M
_,M=caixa(118,-.020,.040,.044,.034,"couro","bolsinha"); placa("bolsinha",[(-.043,-.004),(.043,-.004),(.043,.047),(-.043,.047)],.039,"couro",M,.005); torno([(.0001,.043),(.006,.0425),(.0075,.039)],"latao",M@Matrix.Translation((0,.006,0)),16,"bolsinha")
placa("bolsinha",[(-.012,-.0055),(.012,-.0055),(.012,.0055),(-.012,.0055)],.0360,"mancha",M@Matrix.Translation((0,-.022,0)),.0004); placa("bolsinha",[(-.0055,-.012),(.0055,-.012),(.0055,.012),(-.0055,.012)],.0362,"mancha",M@Matrix.Translation((0,-.022,0)),.0004)
p,d=no_cinto(232,-.018,.036); X=UP.cross(d).normalized(); torno([(.010,-.030),(.026,-.031),(.028,-.028),(.028,.028),(.026,.031),(.010,.030)],"etiqueta",base(p,X,d),30,"gaze",lambda a,h:1+.012*math.sin(a*1+h*9)); fio([p-X*.030+d*.012+UP*.03,p-X*.036,p-X*.030-UP*.031,p+X*.030-UP*.031,p+X*.036,p+X*.030+d*.012+UP*.03],.0040,"couro",30,"gaze",6)
# ---------- botas de borracha com biqueira de aco e duas fivelas
Lb=bordas(bo); fbo=Fora(arvore(bo),pele); grossura(bo,["bota"],.005); abo=arvore(bo)
for l in Lb: debrum(reparte(l,80),fbo,lambda p,B:B.z<0,.014,"bota",.004,.004,alisa=4,nome="cano")
pe=[v.co for v in bo.data.vertices if v.co.z<.055]; m=sum(pe,Vector())/len(pe); pts=[]
for i in range(48):
    a=math.tau*i/48; q_=[(p-m).xy for p in pe if abs((math.atan2((p-m).y,(p-m).x)-a+math.pi)%math.tau-math.pi)<.12]; pts.append(max((q.length for q in q_),default=.05))
pts=[(pts[i-1]+2*pts[i]+pts[(i+1)%48])/4+.004 for i in range(48)]; an=lambda z,f:[Vector((m.x+math.cos(math.tau*i/48)*(pts[i]+f),m.y+math.sin(math.tau*i/48)*(pts[i]+f),z)) for i in range(48)]
loft("sola",[an(0,-.004),an(.002,.001),an(.012,.003),an(.026,.003),an(.031,-.003)],"sola",tampa=True)
yt=min(p.y for p in pe); bm=bmesh.new(); [bm.verts.new(v.co+v.normal*.003) for v in bo.data.vertices if v.co.y<yt+.072 and v.co.z<.105]; bmesh.ops.convex_hull(bm,input=bm.verts); bmesh.ops.delete(bm,geom=[v for v in bm.verts if not v.link_faces],context='VERTS'); mb=bpy.data.meshes.new("biqueira"); bm.to_mesh(mb); bm.free(); bi=bpy.data.objects.new("biqueira",mb); sc.collection.objects.link(bi); pinta(bi,["ferro"]); mod(bi,'REMESH',mode="VOXEL",voxel_size=.006); mod(bi,'SMOOTH',factor=.5,iterations=10); mod(bi,'DISPLACE',strength=.0035,mid_level=0); [setattr(p,"use_smooth",True) for p in bi.data.polygons]
J,K_=B_["canela.L"]; e=(K_-J).normalized()
for z in(.325,.235):
    t=(J.z-z)/(J.z-K_.z); c=J.lerp(K_,t); voltas(abo,c,e,.004,.3,.0095,.0035,"couro",ate=.16,n=44,max_=1.8,nome="tira"); h=abo.ray_cast(c+Vector((.2,-.10,0)),Vector((-.2,.10,0)).normalized(),.4); M=base(h[0]+h[1]*.0055,h[1],UP); fio([M@Vector((.0125*math.copysign(abs(math.cos(a))**.5,math.cos(a)),.0105*math.copysign(abs(math.sin(a))**.5,math.sin(a)),0)) for a in[math.tau*k/24 for k in range(25)]],.0022,"latao",30,"tira",6)
# ---------- luva de borracha: boca enrolada e palma mais escura
Lu=bordas(lu); flu=Fora(arvore(lu),pele); grossura(lu,["borracha"],.0028); alu=arvore(lu)
for l in Lu:
    l=reparte(l,64)
    for _ in range(6): l=[(l[i-1]+2*l[i]+l[(i+1)%64])/4 for i in range(64)]
    fio(l+[l[0]],.0062,"borracha2",96,"boca",8)
for n_ in("bota","cano","sola","biqueira","tira","luva","boca"):
    for x in[x for x in list(sc.objects) if x.type=='MESH' and re_nome(x)==n_] if (re_nome:=lambda o:o.name.split(".")[0]) else []: espelha(x)
bpy.context.view_layer.update(); alu2=junta_arv(lu,O["luva_R"])
exec(open(A_+"/soro.py").read())
exec(open(A_+"/cabeca.py").read())
for x in sc.objects:
    if x.type=='MESH' and x.data.materials and x.data.materials[0].name.split(".")[0]=="jaleco":
        if len(x.data.vertices)<6000: densa(x,1,.010)
        colore(x,cor_jaleco)
apaga(corpo,lambda v:.03<v.co.z<ZC+.10 and abs(v.co.x)<.26 or v.co.z<=.03)
print("PRONTO",len([o for o in sc.objects if o.type=='MESH']),sum(len(o.data.vertices) for o in sc.objects if o.type=='MESH')); bpy.ops.wm.save_as_mainfile(filepath=A_+"/pronto.blend")
