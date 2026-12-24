# Suporte de soro nas costas, mangueira, injetor de agulhas no antebraco direito e bandoleira de seringas. Roda dentro de duro.py.
XX=Vector((1,0,0)); YY=Vector((0,1,0))
def nas_costas(x,z): h=atr.ray_cast(Vector((x,.6,z)),Vector((0,-1,0)),1.0); return h[0] if h[0] else Vector((x,.11,z))
YB=max(nas_costas(x,z).y for x in(-.07,0,.07) for z in(1.22,1.30,1.38,1.45))+.004
# Placa de couro duro com cantoneiras.
placa("suporte",[(-.075,-.13),(.075,-.13),(.092,-.10),(.092,.10),(.070,.135),(-.070,.135),(-.092,.10),(-.092,-.10)],.016,"couro",base(Vector((0,YB,1.335)),YY,-XX),.005)
for s in(1,-1):
    for z in(1.235,1.435): torno([(.0001,.021),(.0065,.0205),(.0095,.017),(.010,.014)],"latao",base(Vector((s*.074,YB,z)),YY,XX),14,"suporte")
# Cilindro de remedio, com janela de vidro acesa, manometro e valvula.
CT=Vector((.0,YB+.066,1.300)); torno([(.0001,-.165),(.030,-.163),(.045,-.150),(.049,-.130),(.049,-.062),(.0465,-.058),(.0465,.062),(.049,.066),(.049,.120),(.044,.142),(.026,.156),(.017,.158),(.017,.172),(.0001,.173)],"ferro",Matrix.Translation(CT),40,"cilindro")
A=[]
for i in range(15): t=i/14; A.append([CT+Vector((.0485*math.cos(a),.0485*math.sin(a),-.052+.104*t)) for a in[math.radians(20+140*k/20) for k in range(21)]])
ja_=loft("janela",A,"aceso2",fecha=False); colore(ja_,lambda v:mistura(mistura(linear("#07754a"),linear("#22d694"),suave(-.05,.05,v.co.z-CT.z)),linear("#7dffcb"),.7*suave(.24,.14,noise.voronoi(v.co*60)[0][0])))
for z in(-.058,.062): torno([(.047,-.006),(.0525,-.005),(.0525,.005),(.047,.006)],"latao",Matrix.Translation(CT+UP*z),40,"cilindro")
for a in(90,): c=CT+Vector((.0515*math.cos(math.radians(a)),.0515*math.sin(math.radians(a)),0)); fio([c-UP*.056,c+UP*.060],.0032,"latao",4,"cilindro",8)
for z in(-.105,.095): voltas(arvore(O["cilindro"]),CT+UP*z,UP,.0,0,.0085,.0022,"couro",ate=.2,n=40,max_=1.2,nome="cinta",onda=0)
M=base(CT+Vector((.030,.030,.166)),(Vector((.35,1,.35))).normalized(),XX); torno([(.0001,-.012),(.019,-.012),(.021,-.009),(.021,.004),(.018,.006),(.018,.003),(.0001,.003)],"latao",M,28,"manometro"); torno([(.0001,.0036),(.0175,.0036)],"etiqueta",M,24,"manometro"); fio([M@Vector((0,0,.0050)),M@Vector((-.011,.009,.0050))],.0013,"mancha",3,"manometro",5)
# Haste: sobe torta por cima do ombro direito e abre em dois ganchos.
HP=[Vector((-.052,YB+.030,1.17)),Vector((-.055,YB+.030,1.40)),Vector((-.060,YB+.036,1.62)),Vector((-.050,YB+.055,1.83)),Vector((-.030,YB+.066,1.985))]
fio(HP,lambda t:.0092-.0016*t,"ferro",50,"haste",12)
for t in(.12,.45,.72): c=curva(HP,100); k=int(t*100); torno([(.008,-.012),(.0135,-.010),(.0145,0),(.0135,.010),(.008,.012)],"latao",base(c[k],c[k+1]-c[k-1],XX),18,"haste")
TOPO=HP[-1]; torno([(.0001,.026),(.007,.022),(.010,.012),(.0125,.0),(.010,-.012)],"latao",base(TOPO+UP*.006,UP,XX),18,"haste")
GE=[TOPO,TOPO+Vector((.075,.004,.040)),TOPO+Vector((.165,.006,.036)),TOPO+Vector((.214,.004,-.012)),TOPO+Vector((.190,.0,-.040)),TOPO+Vector((.168,.0,-.022))]
GD=[TOPO,TOPO+Vector((-.050,.004,.026)),TOPO+Vector((-.112,.006,.014)),TOPO+Vector((-.142,.004,-.028)),TOPO+Vector((-.120,.0,-.052)),TOPO+Vector((-.102,.0,-.036))]
for G in(GE,GD): fio(G,lambda t:.0072-.0030*t,"ferro",50,"haste",10)
# Bolsas de soro: plastico claro em cima, remedio aceso embaixo, etiqueta e bico.
BOL=[]
def bolsa(topo,w,h,cor_a,cor_b,nivel,giro):
    X=Vector((math.cos(giro),math.sin(giro),0)); Y=Vector((-math.sin(giro),math.cos(giro),0)); A=[]; N=30; nn=32
    def meio(t): return w*(.42+.58*suave(0,.16,t))*(1-.30*suave(.80,1,t))*(1+.05*math.sin(t*7))
    def esp_b(t): return .007+.030*suave(.05,.55,t)*suave(1.0,.86,t)
    for i in range(N+1):
        t=i/N; A.append([topo-UP*(.022+h*t)+X*(meio(t)*math.copysign(abs(math.cos(a))**.75,math.cos(a)))+Y*(esp_b(t)*math.sin(a)) for a in[math.tau*k/nn for k in range(nn)]])
    o=loft("bolsa",A,"bolsa",tampa=True); o.data.materials.append(MAT["aceso2"]); topo_z=topo.z-.022
    for p in o.data.polygons: p.material_index=1 if (topo_z-p.center.z)/h>1-nivel else 0
    CL,CLb=linear("#dff0e2"),linear("#a9c8b6"); a_,b_=linear(cor_a),linear(cor_b)
    def cor(v):
        t=(topo_z-v.co.z)/h; g,_=noise.voronoi(v.co*70)
        if t<1-nivel-.001: return mistura(CL,CLb,.5+.5*noise.noise(v.co*25))
        c=mistura(b_,a_,suave(1-nivel,1.0,t)); c=mistura(c,b_,.8*suave(.22,.12,g[0])); return mistura(c,linear("#8dffd0"),.75*suave(.020,.004,t-(1-nivel)))
    colore(o,cor)
    # Aba soldada em volta e furo do gancho.
    fio([topo+X*(-w*.30)-UP*.020,topo+X*(-w*.16)+UP*.004,topo+UP*.010,topo+X*(w*.16)+UP*.004,topo+X*(w*.30)-UP*.020],.0040,"plastico",20,"alca_bolsa",8)
    for s in(1,-1):
        P=[(0,.30),(0,.62)]; n_=Y*s
        L_=[topo-UP*(.022+h*(.30+.30*b))+X*(w*.62*a) +n_*(esp_b(.30+.30*b)*(1-abs(.62*a)**2.6)**.5+.0012) for b in[k/6 for k in range(7)] for a in[-1+k/5 for k in range(11)]]; e_=obj("etiqueta",L_,[(i*11+j,i*11+j+1,(i+1)*11+j+1,(i+1)*11+j) for i in range(6) for j in range(10)],"etiqueta")
        for (x0,x1,b) in((-.7,.7,.16),(-.7,.3,.34),(-.7,.5,.52)): t=.30+.30*b; fio([topo-UP*(.022+h*t)+X*(w*.62*x)+n_*(esp_b(t)*(1-abs(.62*x)**2.6)**.5+.0020) for x in(x0,(x0+x1)/2,x1)],.0016,"tinta",8,"etiqueta",5)
        t=.52; c=topo-UP*(.022+h*t)+n_*(esp_b(t)*.97+.0022)+X*w*.34
        for D in(XX*0+X,UP): fio([c-D*.011+UP*0,c+D*.011],.0026,"mancha",3,"etiqueta",5)
    fim=topo-UP*(.022+h); torno([(.0001,.004),(.011,.002),(.011,-.010),(.0065,-.014),(.0065,-.030),(.0001,-.031)],"plastico",Matrix.Translation(fim),16,"bico"); BOL.append((topo.copy(),fim-UP*.028)); return fim-UP*.028
be=bolsa(GE[-1]-UP*.004,.066,.215,"#07854f","#1fcf8a",.66,.25); bd=bolsa(GD[-1]-UP*.004,.047,.160,"#a3123f","#f0467f",.52,-.35)
sc["bolsas"]=[x for a,b in BOL for p in(a,b) for x in p]
# Mangueiras: das bolsas ao cilindro, e do cilindro ate o injetor, pelo lado de fora do braco direito.
fio([be,be-UP*.05+Vector((-.01,.01,0)),Vector((.105,YB+.075,1.50)),Vector((.055,YB+.072,1.465)),CT+Vector((.014,0,.172))],.0052,"tubo",50,"tubinho",8)
fio([bd,bd-UP*.06+Vector((.0,.012,0)),Vector((-.090,YB+.082,1.52)),Vector((-.050,YB+.075,1.475)),CT+Vector((-.012,0,.172))],.0045,"tubo",50,"tubinho",8)
B0,B1=B_["braco.R"]; F0,F1=B_["antebraco.R"]; ef=(F1-F0).normalized(); eb=(B1-B0).normalized(); LF=(F1-F0).length
def no_braco(p0,e,t,lado_,f,arvs):
    c=p0+e*t; d=(lado_-e*lado_.dot(e)).normalized(); r=0
    for a in arvs:
        h=a.ray_cast(c+d*.30,-d,.30)[0]
        if h: r=max(r,(h-c).dot(d))
    return c+d*(r+f)
apu=junta_arv(*[x for x in sc.objects if x.type=='MESH' and x.name.startswith(("jaleco","punho"))])
FO=Vector((-1,.55,.15)); MG=[CT+Vector((-.045,.012,-.080)),Vector((-.125,YB+.050,1.222)),Vector((-.200,YB+.012,1.255))]
MG+=[no_braco(B0,eb,t,Vector((-1,.75,.1)),.010,[apu]) for t in(.16,.235)]+[no_braco(F0,ef,t*LF,FO,.010,[apu,alu2]) for t in(.05,.22,.38)]
fio(MG,.0078,"tubo",90,"mangueira",9)
for k in(2,4,5): c=MG[k]; T=(MG[k+1]-MG[k-1]).normalized(); torno([(.0070,-.008),(.0112,-.007),(.0112,.007),(.0070,.008)],"latao",base(c,T,XX),14,"mangueira")
# Injetor: calha de ferro no dorso do antebraco, tres ampolas e tres agulhas por cima da mao.
DO=Vector((-1,.35,.35)); DO=(DO-ef*DO.dot(ef)).normalized(); LA_=ef.cross(DO).normalized()
ri=max((no_braco(F0,ef,t*LF,DO,0,[alu2])-(F0+ef*t*LF)).dot(DO) for t in(.45,.60,.75,.90)); OI=F0+ef*(.44*LF)+DO*(ri+.004); MI=base(OI,ef,LA_); sc["quadro_injetor"]=[x for l in MI for x in l]
pI=lambda x,y,z:MI@Vector((x,y,z)); sy=1 if (MI.to_3x3()@Vector((0,1,0))).dot(DO)>0 else -1; HI=LF*.56
A=[]
for z,k in((-.012,.75),(-.006,1),(HI-.004,1),(HI+.004,.85)): A.append([pI(x*k,sy*y*k,z) for x,y in((-.040,-.010),(-.044,.002),(-.036,.012),(-.012,.015),(.012,.015),(.036,.012),(.044,.002),(.040,-.010),(.0,-.002))])
loft("injetor",A,"ferro",tampa=True)
for z in(.012,HI*.62):
    c=F0+ef*(.44*LF+z); voltas(alu2,c,ef,.0,0,.0105,.0035,"couro",ate=.14,n=40,max_=1.6,nome="tira_injetor",onda=0)
for x,mt in((-.026,"aceso2"),(.0,"aceso2"),(.026,"aceso2")):
    M=MI@Matrix.Translation((x,sy*.0225,.004)); torno([(.0001,0),(.0095,.001),(.0105,.004),(.0105,.012)],"latao",M,16,"injetor"); o=torno([(.0088,.012),(.0092,.016),(.0092,HI*.70),(.0088,HI*.72)],mt,M,16,"ampola"); torno([(.0105,HI*.70),(.0108,HI*.72),(.0108,HI*.80),(.0060,HI*.88),(.0050,HI*1.0),(.0026,HI*1.04),(.0020,HI*1.10)],"latao",M,16,"injetor"); fio([M@Vector((0,0,HI*1.05)),M@Vector((0,sy*.002,HI*1.62))],lambda t:.0021*(1-.75*suave(.80,1,t)),"ferro",14,"agulha",7)
    colore(o,lambda v,M=M:(lambda h:mistura(linear("#07754a"),linear("#22d694"),suave(0,1,h)))(min(1,max(0,(M.inverted()@v.co).z/(HI*.7)))) if x<.02 else mistura(linear("#9c0f3c"),linear("#f0467f"),min(1,max(0,(M.inverted()@v.co).z/(HI*.7)))))
placa("injetor",[(-.037,-.006),(.037,-.006),(.037,.006),(-.037,.006)],.006,"ferro",base(pI(0,sy*.030,HI*.40),(MI.to_3x3()@Vector((0,sy,0))),MI.to_3x3()@Vector((1,0,0))),.002)
torno([(.0060,-.016),(.0115,-.014),(.0115,.004),(.0078,.010)],"latao",base(pI(.0,sy*.004,-.016),-ef,LA_),16,"injetor"); fio([MG[-1],MG[-1]+ef*.02+DO*.012,pI(0,sy*.004,-.024)],.0078,"tubo",12,"mangueira",9)
for z in(HI*.12,HI*.30): torno([(.0001,.006),(.0040,.0055),(.0055,.002)],"latao",base(pI(-.043,0,z),-(MI.to_3x3()@Vector((1,0,0))),ef),10,"injetor")
# ---------- bandoleira: do ombro esquerdo ao quadril direito, com cinco seringas
CO_=Vector((0,.01,1.36)); afo=junta_arv(ja,*[x for x in sc.objects if x.name.startswith('lapela')])
afr=junta_arv(ja,bl,*[x for x in sc.objects if x.name.startswith("lapela")])
def frente(x,z): h=atr.ray_cast(Vector((x,-.6,z)),YY,1.0); g_=abl.ray_cast(Vector((x,-.6,z)),YY,1.0); l=afr.ray_cast(Vector((x,-.6,z)),YY,1.0); b=[q for q in(h,g_,l) if q[0]]; return min(b,key=lambda q:q[0].y) if b else afr.find_nearest(Vector((x,-.15,z)))
def macia(A,v=4):
    for _ in range(v): A[:]=[A[0]]+[[(a+2*b+c)/4 for a,b,c in zip(x,y,z)] for x,y,z in zip(A,A[1:],A[2:])]+[A[-1]]
def por_cima(A,f=.0045):
    """Levanta o couro que ficou dentro do pano: olha de fora para dentro."""
    S_=[]
    for l in A:
        m=sum(l,Vector())/len(l); d=(m-CO_).normalized(); q=0
        for p in l[1:-1]:
            h=afo.ray_cast(p+d*.07,-d,.075)
            if h[0]: q=max(q,(h[0]-p).dot(d)+f)
        S_.append(q)
    S_=[max(S_[max(0,i-2):i+3]) for i in range(len(S_))]
    for _ in range(3): S_=[(S_[max(0,i-1)]+2*S_[i]+S_[min(len(S_)-1,i+1)])/4 for i in range(len(S_))]
    for l,q in zip(A,S_):
        d=(sum(l,Vector())/len(l)-CO_).normalized()
        for i in range(len(l)): l[i]=l[i]+d*q
def ponte(xs,zs,n=60):
    """Couro esticado: passa reto por cima dos vaos."""
    P=[]
    for i in range(n+1): t=i/n; P.append((xs[0]+(xs[1]-xs[0])*t,zs[0]+(zs[1]-zs[0])*t))
    y=[frente(x,z)[0].y for x,z in P]; H=[]
    for i in range(n+1): H.append(min([y[i]]+[y[a]+(y[b]-y[a])*(i-a)/(b-a) for a in range(max(0,i-16),i) for b in range(i+1,min(n,i+16)+1)]))
    for _ in range(4): H=[H[0]]+[(a+2*b+c)/4 for a,b,c in zip(H,H[1:],H[2:])]+[H[-1]]
    return [Vector((x,h-.003,z)) for (x,z),h in zip(P,H)]
BA=ponte((.150,-.128),(1.492,ZC+.045)); TB=(BA[-1]-BA[0]).normalized(); A=[]
OMB=[aja.ray_cast(Vector((.142,y,1.9)),-UP,1.0)[0]+UP*.005 for y in(-.02,.03,.075)]; COS=[Vector((.125,max(nas_costas(.125,z).y,0)+.005,z)) for z in(1.44,1.36)]; TI=OMB+COS+[Vector((.085,YB+.006,1.30))]
CAM=[p for p in reversed(curva(TI,40))][:-1]+BA; n=len(CAM)
for i,p in enumerate(CAM):
    T=(CAM[min(n-1,i+2)]-CAM[max(0,i-2)]).normalized(); h=aja.find_nearest(p); N=h[1] if (p-h[0]).dot(h[1])>=0 else -h[1]
    if i>38: N=(N+Vector((0,-1.6,0))).normalized()
    N=(N-T*N.dot(T)).normalized(); B=T.cross(N); A.append([p+B*x+N*f for x,f in((-.021,-.004),(-.021,.002),(-.018,.0045),(.018,.0045),(.021,.002),(.021,-.004))])
for _ in range(6): A=[A[0]]+[[(a+2*b+c)/4 for a,b,c in zip(x,y,z)] for x,y,z in zip(A,A[1:],A[2:])]+[A[-1]]
por_cima(A[:46]); loft("bandoleira",A,"couro",fecha=False)
def seringa(M,cor_a,cor_b,s=1.0,nome_="seringa",curta=False):
    """Eixo z, agulha para +z."""
    e_=Matrix.Scale(s,4); Q=M@e_; torno([(.0001,-.052),(.0105,-.052),(.0110,-.0495),(.0105,-.047),(.0030,-.0465),(.0030,-.030),(.0001,-.030)],"ferro",Q,18,nome_); torno([(.0135,-.0305),(.0140,-.0290),(.0135,-.0275),(.0090,-.0270)],"latao",Q,18,nome_)
    v=torno([(.0088,-.0275),(.0092,-.020),(.0092,.026),(.0086,.029)],"aceso2",Q,18,nome_); I=Q.inverted(); a_,b_=linear(cor_a),linear(cor_b); colore(v,lambda w:mistura(a_,b_,suave(-.02,.03,(I@w.co).z)+.25*(noise.noise(w.co*120))))
    torno([(.0100,.026),(.0104,.028),(.0100,.034),(.0050,.039),(.0038,.046),(.0022,.047)],"latao",Q,18,nome_)
    for h in(-.012,-.002,.008,.018): torno([(.0090,h-.0008),(.0097,h),(.0090,h+.0008)],"plastico",Q,18,nome_)
    fio([Q@Vector((0,0,.046)),Q@Vector((0,0,.062 if curta else .098))],lambda t:.0016*s*(1-.8*suave(.8,1,t)),"ferro",10,nome_,6)
C_G,C_R,C_A=("#07754a","#22d694"),("#9c0f3c","#f0467f"),("#a85a05","#f5a526")
for k,(t,c) in enumerate(((.24,C_G),(.36,C_R),(.48,C_G),(.60,C_A),(.72,C_G))):
    i=40+int(t*60); p=CAM[i]; T=(CAM[i+2]-CAM[i-2]).normalized(); N=Vector((0,-1,.05)); N=(N-T*N.dot(T)).normalized(); B=T.cross(N); B=B if B.z>0 else -B; seringa(base(p+N*.014-B*.004,-B,N),*c,.92,"seringa",True); fio([p+T*(-.012)+N*.004,p+T*(-.010)+N*.022,p+N*.027,p+T*.010+N*.022,p+T*.012+N*.004],.0055,"couro",20,"laco",6)
# Alca do outro ombro.
OM2=[aja.ray_cast(Vector((-.128,y,1.9)),-UP,1.0)[0]+UP*.004 for y in(-.03,.02,.07)]; F2=[Vector((x,frente(x,z)[0].y-.004,z)) for x,z in((-.132,1.45),(-.140,1.38),(-.150,1.31),(-.160,1.25))]; C2=[Vector((-.115,max(nas_costas(-.115,z).y,0)+.005,z)) for z in(1.44,1.38)]
AL=curva([Vector((-.080,YB+.006,1.33))]+C2[::-1]+OM2[::-1]+F2,60); A=[]
for i,p in enumerate(AL):
    T=(AL[min(60,i+2)]-AL[max(0,i-2)]).normalized(); h=aja.find_nearest(p); N=h[1] if (p-h[0]).dot(h[1])>=0 else -h[1]; N=(N-T*N.dot(T)).normalized(); B=T.cross(N); q_=h[0]+N*.004 if (p-h[0]).length<.02 else p; A.append([q_+B*x+N*f for x,f in((-.015,-.004),(-.015,.002),(-.012,.004),(.012,.004),(.015,.002),(.015,-.004))])
macia(A); por_cima(A); macia(A,2); loft("alca",A,"couro",fecha=False)
# ---------- pecas soltas que ela joga: seringa grande e frasco (guardadas longe do corpo)
antes=set(sc.objects); seringa(Matrix.Translation((3,0,0)),*C_G,1.0,"solta_seringa"); 
MF=Matrix.Translation((4,0,0)); fr=torno([(.0001,-.070),(.040,-.068),(.052,-.055),(.056,-.030),(.050,.0),(.030,.026),(.020,.036),(.018,.055)],"aceso2",MF,28,"solta_frasco"); colore(fr,lambda v:mistura(linear("#07754a"),linear("#3fe6a6"),suave(-.03,.03,v.co.z)+.5*suave(.2,.12,noise.voronoi(v.co*40)[0][0])))
torno([(.0185,.040),(.0220,.042),(.0220,.052),(.0185,.054)],"latao",MF,20,"solta_frasco"); torno([(.0001,.090),(.013,.088),(.0165,.080),(.0150,.054),(.0001,.054)],"couro",MF,18,"solta_frasco"); torno([(.0530,-.050),(.0595,-.047),(.0595,-.036),(.0530,-.032)],"latao",MF,30,"solta_frasco")
for k in range(3): a=math.tau*k/3; fio([MF@Vector((.058*math.cos(a),.058*math.sin(a),-.040)),MF@Vector((.053*math.cos(a),.053*math.sin(a),.004)),MF@Vector((.022*math.cos(a),.022*math.sin(a),.046))],.0032,"latao",14,"solta_frasco",6)
