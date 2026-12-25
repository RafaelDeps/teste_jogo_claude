"""Etapa final: caveira, juba, restos do casaco e do jeans, coleira, garras de osso. Grava pronto.blend."""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[A_,A_+"/../oficina"]
import bpy; bpy.ops.wm.open_mainfile(filepath=A_+"/heroi.blend")
from tecido import *
from desenho import *
from mecha import *
from cranio import cranio,DOBRA,cor_osso
sc=bpy.context.scene; O=bpy.data.objects; corpo=O["corpo"]
cores({"casaco":"#5e1a2e","pelo":"#6d2136","calca":"#30303c","couro":"#1d1a20","ferro":"#8d8a90","osso":"#d9ccae","aceso":"#ff3a14","cabelo":"#d9bd86","pele":"#57525c","linha":"#b9b6c4"})
B_={b.name:(b.head_local.copy(),b.tail_local.copy()) for b in O["esqueleto"].data.bones}; bpy.context.view_layer.update(); pele=arvore(corpo)
r_=random.Random(14); u_=r_.uniform; UP=Vector((0,0,1)); CY=-.018; ZC=B_["cintura"][0].z; ZP=B_["pescoco"][0].z
def empurra(o,f):
    bm=bmesh.new(); bm.from_mesh(o.data); bm.normal_update()
    for v in bm.verts: v.co+=v.normal*f(v.co)
    bm.to_mesh(o.data); bm.free()
def densa(o,maior,vezes=1):
    bm=bmesh.new(); bm.from_mesh(o.data)
    for _ in range(vezes): bmesh.ops.subdivide_edges(bm,edges=[x for x in bm.edges if x.calc_length()>maior],cuts=1,use_grid_fill=True); bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>4])
    bm.to_mesh(o.data); bm.free()
# ---------- caveira: pende para a frente, abaixo da corcunda
MK=Matrix.Translation((0,-.105,ZP+.085))@Matrix.Rotation(math.radians(9),4,'X')@Matrix.Scale(1.16,4); cranio(MK); sc["queixo"]=[x for x in MK@Vector(DOBRA)]; sc["olhos"]=[x for x in MK@Vector((.0455,-.112,.050))]
cav=arvore(O["caveira"]); K=MK@Vector((0,.02,.06))
# ---------- pelo do casaco que sobrou, grudado nos ombros, nos antebracos e na cintura
FE,FM,FC,FP=(linear(h) for h in("#34101c","#6d2036","#93384d","#ad5a58"))
def tufo(P,p,n,cai,comp,larg,lev=.55):
    P.C=p-n; lado=cai.cross(n); lado=lado.normalized() if lado.length>1e-4 else Vector((1,0,0)); g=u_(0,.5)
    for k in range(2):
        a=(k-.5)*u_(.2,.5); v=Vector((u_(-1,1),u_(-1,1),u_(-1,1)))*.16; d=(n*lev*u_(.7,1.2)+cai*.8+lado*a+v).normalized(); e=(n*lev*.1+cai+lado*a*.6+v*1.4).normalized(); L=comp*u_(.75,1.25)
        P.faz([p-n*.006+lado*a*.014,p+d*L*.45,p+d*L*.60+e*L*.45],larg*.55*u_(.8,1.25),larg*.28,n=6,m=5,gris=g,ponta=u_(.35,.75),cheia=.30,raiz=.85)
P=Mechas(pele,Vector((0,0,0)),(FE,FM,FC,FP),"pelo")
def sobre(p): h=pele.find_nearest(p); return h[0],h[1]
# Manto dos ombros: fileiras que descem do pescoco para o meio das costas e para os bracos.
for f in range(9):
    n=int(34-1.2*f); al=f/8
    for i in range(n):
        g=62+236*(i+.5*(f%2)+u_(-.3,.3))/n; a=math.radians(g); d=Vector((math.sin(a),-math.cos(a),0)); atras=suave(95,150,min(g,360-g)); lado=abs(math.sin(a)); R=.10+(.17+.09*lado)*al; z=ZP+.055-al*(.05+.24*atras+.10*lado)
        h=pele.ray_cast(Vector((0,.0,z))+d*(.55),-d,.6)
        if lado>.6 and f>2: h=pele.ray_cast(Vector((d.x*R*1.25,d.y*R+.02,ZP+.35)),Vector((0,0,-1)),1.0)
        if h[0] is None or h[0].z<ZP-.50: continue
        tufo(P,h[0]+h[1]*.002,h[1],(d*.45-UP*(.65+.4*al)).normalized(),u_(.095,.135),.024,.62)
manto=P.junta("manto")
for s,l in((1,"L"),(-1,"R")):
    A,B=B_["antebraco."+l]; e=(B-A).normalized(); X=e.cross(Vector((0,1,0))).normalized(); Y=e.cross(X)
    for f in range(4 if s>0 else 3):
        t0=(.02 if s>0 else -.10)+.105*f; c=A+(B-A)*t0; n=17-f
        for i in range(n):
            a=math.tau*(i+.5*(f%2)+u_(-.3,.3))/n; d=X*math.cos(a)+Y*math.sin(a); h=pele.ray_cast(c+d*.3,-d,.3)
            if h[0]: tufo(P,h[0]+h[1]*.001,h[1],(e+d*.15).normalized(),u_(.080,.115)*(1.15-.12*f),.022,.45)
pun=P.junta("pelo_punho")
# ---------- o que sobrou do jeans: bermuda em farrapos
JE,JM,JC,JB=(linear(h) for h in("#1d1d28","#34354a","#717690","#c4c5d2")); ZJ=B_["coxa.L"][0].z
def barra(c): return ZJ-.235-.05*(c.x>0)+.055*noise.noise(Vector((c.x*13,c.y*13,1)))+.030*abs(noise.noise(Vector((c.x*42,c.y*42,4))))
cl=recorte("calca",lambda c,d:d.startswith(("coxa","quadril","cintura")) and ZJ-.36<c.z<ZC+.06 and abs(c.x)<.40,lambda c:.010+.008*suave(ZJ-.08,ZJ-.22,c.z),alisa=6)
def furo(c):
    r=1.0
    for x,z,a,b in((.150,ZJ-.13,.042,.022),(-.135,ZJ-.09,.050,.026),(-.19,ZJ-.17,.030,.016)):
        if c.y<0: r=min(r,(math.hypot((c.x-x)/a,(c.z-z)/b)-1)*b+.006*noise.noise(Vector((c.x*120,c.z*40,x*9))))
    return r
densa(cl,.012); recorta(cl,lambda c:min(c.z-barra(c),ZC-.045+.014*math.sin(c.x*14)-c.z,furo(c)),2); densa(cl,.0065,2); empurra(cl,lambda c:.0050*math.sin(c.z*62+abs(c.x)*60+3*noise.noise(c*7))*suave(ZC,ZJ,c.z)+.004*noise.noise(c*22)); pele_fora(cl,.006)
def cor_jeans(v):
    c=v.co; n=noise.noise(c*13); t=noise.noise(Vector((c.x*330,c.y*330,c.z*60))); cor=mistura(JE,JM,.55+.6*n); cor=mistura(cor,JC,min(1,max(0,.45*suave(.03,-.07,c.y)*(.75+.5*n)+.10*t))); cor=mistura(cor,JB,.85*suave(.012,.0005,min(furo(c),c.z-barra(c))+.004*t)); return mistura(cor,linear("#1a0f10"),.45*suave(.2,.5,noise.noise(c*6)))
colore(cl,cor_jeans); fcl=Fora(arvore(cl),pele); L_=bordas(cl); grossura(cl,["calca"],.0045); acl=arvore(cl)
for l in L_:   # fiapos compridos pendurados na barra
    if sum(p.z for p in l)/len(l)>ZJ-.12: continue
    for p in reparte(l,26):
        if r_.random()<.75: fio([p+UP*.006,p-UP*.018+Vector((u_(-.004,.004),u_(-.006,.002),0)),p-UP*u_(.03,.075)+Vector((u_(-.010,.010),u_(-.010,.004),0))],.0013,"linha",8,"fiapo",5)
cai=lambda g:-.024*math.sin(math.radians(g+40)); A=[]; RZ_=[cintura(ZC-.075+.012*k,CY,[acl],alt=.012) for k in range(-3,4)]
Rc=[(lambda f:(lambda a:RZ_[a][i]+(RZ_[a+1][i]-RZ_[a][i])*(f-a))(min(5,int(f))))(cai(360*i/96)/.012+3) for i in range(96)]; Rc=[(Rc[i-1]+2*Rc[i]+Rc[(i+1)%96])/4 for i in range(96)]
for i in range(97): g=360*(i%96)/96; A.append([na_cintura(Rc,CY,ZC-.075+z+cai(g),g,.003+f) for z,f in((-.024,-.004),(-.024,.004),(-.020,.0065),(.020,.0065),(.024,.004),(.024,-.004))])
loft("cinto",A,"couro",fecha=False)
for i in range(34): g=360*i/34; p=na_cintura(Rc,CY,ZC-.075+cai(g),g,.0095); a=math.radians(g); torno([(.0001,.0080),(.0040,.0056),(.0078,.0004)],"ferro",base(p,Vector((math.sin(a),-math.cos(a),0)),UP),6,"tacha")
# ---------- juba: o mesmo cabelo descolorido, de raiz escura, saindo de tras da caveira
RE,RC_,CI,PO,SO=(linear(h) for h in("#1f1310","#5a3d2b","#8a7350","#f0dba4","#8f6b3a")); tudo=junta_arv(corpo,manto); H=Mechas(pele,lambda p:Vector((0,.02,min(p.z,K.z))),(RE,RC_,CI,PO,SO))
def fora(p,d):
    p=H.fora(p,d); h=tudo.find_nearest(p,.10)
    if h[0] and h[1].dot(p-Vector((0,.0,p.z)))>-.2: k=(p-h[0]).dot(h[1]); p=p if k>=d else p+h[1]*(d-k)
    h=cav.find_nearest(p,.06)
    if h[0]: k=(p-h[0]).dot(h[1]); p=p if k>=.012 else p+h[1]*(.012-k)
    return p
def mecha_(a,alt,comp,larg,vol,ponta,cai=1.0):
    """a: 0 no alto, 90 do lado; nasce na beirada de tras da caveira."""
    s=1 if a>=0 else -1; t=math.radians(abs(a)); x=math.sin(t); z=math.cos(t); y0=.020+alt*.085; p=K+Vector((s*x*.092,y0,z*.088)); h=cav.find_nearest(p); p=h[0]-h[1]*.004; d=Vector((s*x*.75,.62,z*.75+.10)).normalized(); fa=u_(0,6); am=u_(.008,.022); P=[p]
    for k in(.16,.36,.60,.82,1.0): q=p+d*(vol*math.sin(math.pi*min(1,k*1.0)*.62))-UP*(comp*cai*k**1.7)+Vector((s*.040*k,.055*k,0))+Vector((-d.y,d.x,0))*(am*math.sin(fa+5*k)); P.append(fora(q,.012))
    H.faz(P,larg,larg*.26,n=26,gira=u_(-.4,.4),ponta=ponta,cheia=u_(.55,.72),raiz=.6)
for cam,(n,vol,comp,larg) in enumerate(((30,.085,.40,.034),(34,.125,.46,.028),(32,.165,.40,.022),(24,.205,.30,.015))):
    for i in range(n): a=-128+256*(i+u_(.1,.9))/n; mecha_(a,u_(-.2,1.0),comp*u_(.75,1.2)*(.75+.25*suave(110,40,abs(a))),larg*u_(.8,1.2),vol*u_(.85,1.15),u_(.24,.40))
# Tufos que caem pela testa, entre os chifres.
for i in range(11): x=u_(-.045,.045); p=MK@Vector((x,-.005+u_(-.01,.03),.145)); h=cav.find_nearest(p); H.faz([h[0]-h[1]*.003]+[fora(MK@Vector((x*(1+.5*k)+u_(-.012,.012),-.02-.085*k,.165+.018*math.sin(math.pi*k)-.075*k*k)),.010) for k in(.35,.7,1.0)],u_(.011,.018),.0046,n=16,gira=u_(-.4,.4),ponta=u_(.3,.45),cheia=.5)
H.junta("cabelo")
# ---------- coleira arrebentada: os mesmos dentes, a corrente mais longa
ZL=ZP+.005; are2=junta_arv(corpo,manto); Rl=cintura(ZL,-.005,[pele],alt=.02); incl=lambda g:.045*math.cos(math.radians(g)); A=[]
def no_pesc(g,z,f): p=na_cintura(Rl,-.005,ZL+z-incl(g),g,f); a=math.radians(g); return p,Vector((math.sin(a),-math.cos(a),0))
for i in range(49): g=-96+192*i/48; A.append([no_pesc(g%360,z+.012*suave(.75,1,abs(g)/96),f)[0] for z,f in((-.019,-.006),(-.019,.006),(-.015,.009),(.015,.009),(.019,.006),(.019,-.006))])
loft("coleira",A,"couro",fecha=False)
def dente(P,r,nome_,L): o=fio(P,r,"osso",12,nome_,8); z0=P[0]; colore(o,lambda v:mistura(linear("#7a603f"),linear("#e4d8ba"),suave(-.1,.6,(v.co-z0).length/L+.15*noise.noise(v.co*60)))); return o
for i in range(13):
    g=-78+156*(i+.5)/13+u_(-2,2); p,d=no_pesc(g%360,-.008,.012); fr=suave(85,0,abs(g)); L=(.032+.040*fr)*u_(.85,1.15); X=UP.cross(d).normalized(); dente([p+UP*.014,p-UP*L*.45+d*.012,p-UP*L+d*(.006+.010*fr)+X*u_(-.006,.006)],lambda t:.0095*(1-suave(.15,1,t)**1.1)*(1 if t>.08 else .75)+.0005,"dente",L)
def corrente(pts,elo,grosso,mat,nome_):
    comp=sum((a-b).length for a,b in zip(pts,pts[1:])); n=max(2,int(comp/(elo*1.55))); c=curva(pts,n*2)
    for i in range(n):
        a,b=c[2*i],c[2*i+2]; m=(a+b)/2; T=(b-a).normalized(); X=T.cross(Vector((.3,1,.2))).normalized(); X=Matrix.Rotation(math.radians(90*(i%2)+u_(-14,14)),3,T)@X; fio([m+T*(elo*1.12*math.sin(t))+X*(elo*.66*math.cos(t)) for t in[math.tau*k/12 for k in range(13)]],grosso,mat,14,nome_,6)
p,d=no_pesc(0,-.006,.014); fio([p+d*.006+Vector((.016*math.cos(a),0,.016*math.sin(a)-.012)) for a in[math.tau*k/20 for k in range(21)]],.0042,"ferro",24,"argola",8); P=[p+d*.006-UP*.028]
for z,x in((ZL-.17,.006),(ZL-.25,.014),(ZL-.33,.016),(ZL-.41,.022)): h=pele.ray_cast(Vector((x,-.7,z)),Vector((0,1,0)),1.2); P.append(h[0]+Vector((0,-.016,0)))
corrente(P,.0180,.0042,"ferro","corrente"); sc["corrente"]=[x for p_ in P for x in p_]
# ---------- espinhos nas costas e nos cotovelos
for i in range(9):
    t=i/8; z=ZP+.01-.50*t; h=pele.ray_cast(Vector((0,.7,z)),Vector((0,-1,0)),1.0)
    if not h[0]: continue
    L=.105*math.sin(math.pi*(.18+.70*t))+.020; q=h[0]-h[1]*.010; dente([q,q+h[1]*L*.5+UP*.004,q+h[1]*L*.8-UP*L*.42],lambda t,L=L:.0175*(1-suave(.1,1,t)**1.05)*(.65+L*3.2)+.0006,"espinho",L)
for l,s in(("L",1),("R",-1)):
    J=B_["antebraco."+l][0]; h=pele.find_nearest(J+Vector((s*.03,.13,.01)))
    for k,(dz,L) in enumerate(((.035,.060),(-.005,.095),(-.050,.055))): h=pele.find_nearest(J+Vector((s*.03,.13,dz))); q=h[0]-h[1]*.008; dente([q,q+h[1]*L*.55+UP*.006,q+h[1]*L+UP*.030],lambda t,L=L:.0150*(1-suave(.1,1,t))*(.6+L*4)+.0006,"espinho",L)
# ---------- garras de osso: cinco na mao, quatro no pe
GAR=[]
for l,s in(("L",1),("R",-1)):
    W,T=B_["mao."+l]; d=(T-W).normalized(); q=(T-W).length/.128; co=[v.co for v in corpo.data.vertices if v.co.x*s>.45 and (v.co-W).dot(d)>.135*q]; ys=sorted(co,key=lambda c:c.y); y0,y1=ys[0].y,ys[-1].y; C=[y0+(y1-y0)*(i+.5)/4 for i in range(4)]
    for _ in range(14):
        G=[[] for _ in C]; [G[min(range(4),key=lambda i:abs(c.y-C[i]))].append(c) for c in co]; C=[sum(c.y for c in g)/len(g) if g else C[i] for i,g in enumerate(G)]
    pontas=[max(g,key=lambda c:(c-W).dot(d)) for g in G if g]; pol=[v.co for v in corpo.data.vertices if v.co.x*s>.45 and v.co.y<W.y-.045*q and .02*q<(v.co-W).dot(d)<.11*q]
    if pol: pontas.append(max(pol,key=lambda c:(c-W).dot(d)))
    for i,p in enumerate(pontas):
        n=Vector((s,0,.25)); n=(n-d*n.dot(d)).normalized(); L=.105 if i<4 else .080; pe_=p-d*.022; dente([pe_,pe_+d*L*.55+n*.012,pe_+d*L*1.05-n*.020],lambda t:.0150*(1-suave(.05,1,t)**1.15)+.0006,"garra",L)
    pes=[v.co for v in corpo.data.vertices if v.co.x*s>0 and v.co.z<.075]; yf=min(c.y for c in pes); fr=[c for c in pes if c.y<yf+.075]; x0,x1=min(c.x for c in fr),max(c.x for c in fr)
    for k in range(4):
        xa=x0+(x1-x0)*(k+.5)/4; g=[c for c in fr if abs(c.x-xa)<(x1-x0)/7]; 
        if not g: continue
        p=min(g,key=lambda c:c.y); q_=Vector((p.x,p.y+.016,max(.022,p.z+.006))); dente([q_,q_+Vector((s*.002*(k-1.5),-.034,.012)),q_+Vector((s*.004*(k-1.5),-.066,-.016))],lambda t:.0135*(1-suave(.05,1,t)**1.1)+.0005,"garra_pe",.07)
print("PRONTO",len([o for o in sc.objects if o.type=='MESH']),sum(len(o.data.vertices) for o in sc.objects if o.type=='MESH')); bpy.ops.wm.save_as_mainfile(filepath=A_+"/pronto.blend")
