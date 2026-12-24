# Suporte de pecas de moto nas costas, com escopeta de canos, marreta a jato e torreta dobrada. Roda dentro de duro.py.
antes_=set(bpy.data.objects)
cores({"cartucho":"#a8321f","queimado":"#5b4a63","amarelo":"#d9a52c","tinta2":"#ece4d0"})
def so_tronco(o,lim=.182):
    m=o.data; b=[v.co.copy() for v in m.vertices]; return b,[tuple(p.vertices) for p in m.polygons if all(abs(b[i].x)<lim and not(abs(b[i].x)>.150+.10*max(0,b[i].z-1.36) and b[i].z<1.36 and abs(b[i].y)<.0) for i in p.vertices)]
vs_=[];ps_=[]
for o in(corpo,re_): b,q=so_tronco(o); n0_=len(vs_); vs_+=b; ps_+=[tuple(i+n0_ for i in p) for p in q]
costas=BVHTree.FromPolygons(vs_,ps_); fco=Fora(costas,pele)
def atras(x,z): h=costas.ray_cast(Vector((x,1,z)),TR,2)[0]; return h.y if h else .10
YB_=max(atras(x,z) for x in(-.08,-.04,0,.04,.08) for z in(1.24,1.30,1.36,1.42)); print("COSTAS",round(YB_,3))
def cx(M_,w,h,d_,mat,bev=.003,nome="peca"): return placa(nome,[(-w,-h),(w,-h),(w,h),(-w,h)],d_,mat,M_,bev)
def tubo(M_,r,z0,z1,mat,n=22,nome="cano",q=.0025): return torno([(r-q,z0),(r,z0+q),(r,z1-q),(r-q,z1)],mat,M_,n,nome)
def rebite(M_,x,y,z,r=.005,mat="ferro"): return torno([(.0001,r*.75),(r*.6,r*.66),(r,r*.25),(r*1.05,-.001)],mat,M_@Matrix.Translation((x,y,z)),12,"rebite")
def parafuso(M_,x,y,z,r=.0075,mat="ferro"): return chanfro(torno([(r,-.001),(r,r*.62),(r*.86,r*.78),(.0001,r*.78)],mat,M_@Matrix.Translation((x,y,z)),6,"parafuso"),.0005,2)
def solda(P,r=.0035,mat="cobre"):
    """Cordao de solda: gotas encavaladas."""
    c=curva(P,max(6,int(sum((Vector(a)-Vector(b)).length for a,b in zip(P,P[1:]))/.0022))) if len(P)>2 else [Vector(P[0]).lerp(Vector(P[1]),i/16) for i in range(17)]; n=len(c)-1
    return loft("solda",[anel(base(p,(c[min(n,i+1)]-c[max(0,i-1)]).normalized(),(.2,.3,1)),r*(1+.22*math.sin(i*1.6)),r*(1+.22*math.sin(i*1.6)),8) for i,p in enumerate(c)],mat,tampa=True)
def braca(M_,z,r,mat="ferro2",larg=.008):
    """Abracadeira com orelha e parafuso."""
    torno([(r-.001,z-larg),(r+.0035,z-larg),(r+.0035,z+larg),(r-.001,z+larg)],mat,M_,24,"braca"); q=M_@Matrix.Translation((r+.007,0,z))@Matrix.Rotation(math.pi/2,4,'X'); cx(q@Matrix.Translation((0,0,-.006)),.0065,larg,.012,mat,.0012); parafuso(q,0,0,.006,.0048)
def enrola(M_,r,z0,z1,mat="fita",passo=.017,esp=.0022):
    """Tira enrolada no cabo, com sobreposicao."""
    n=int((z1-z0)/passo*22); A=[]
    for i in range(n+1):
        a=math.tau*i/22; z=z0+(z1-z0)*i/n; d_=Vector((math.cos(a),math.sin(a),0)); A.append([M_@(d_*(r+k)+Vector((0,0,z+dz))) for dz,k in((-passo*.56,-.001),(-passo*.55,esp*.8),(0,esp),(passo*.55,esp*1.7),(passo*.56,-.001))])
    return loft("fita",A,mat,fecha=False)
# ---------- quadro: tubos de moto, chapa com furos, coroa de corrente e amortecedor
MB=base(Vector((0,YB_+.018,1.300)),Vector((0,1,0)),(-1,0,0))     # x = direita dela, y = para cima, z = para tras
if (MB.to_3x3()@Vector((0,1,0))).z<0: MB=base(Vector((0,YB_+.018,1.300)),Vector((0,1,0)),(1,0,0))
pB=lambda x,y,z=0: MB@Vector((x,y,z)); print("QUADRO",[round(v,2) for v in pB(.1,.1)])
placa("quadro",[(-.078,-.125),(.078,-.125),(.092,-.06),(.092,.085),(.066,.125),(-.066,.125),(-.092,.085),(-.092,-.06)],.007,"ferro2",MB,.0025)
placa("estofo",[(-.085,-.13),(.085,-.13),(.10,-.06),(.10,.09),(.072,.132),(-.072,.132),(-.10,.09),(-.10,-.06)],.016,"couro",MB@Matrix.Translation((0,0,-.017)),.006)
tq=[(-.105,-.150),(-.118,-.05),(-.118,.08),(-.085,.150),(0,.160),(.085,.150),(.118,.08),(.118,-.05),(.105,-.150),(0,-.158)]; P=[pB(x,y,.016) for x,y in tq]; P+=[P[0]]; fio(P,.0095,"ferro",90,"tubo",12)
for x,y in((-.108,-.10),(.108,-.10),(-.112,.09),(.112,.09)): s=1 if x>0 else -1; solda([pB(x-s*.012,y-.012,.010),pB(x-s*.014,y,.012),pB(x-s*.012,y+.012,.010)],.0034)
for x,y in((-.070,-.105),(.070,-.105),(-.062,.108),(.062,.108)): parafuso(MB,x,y,.007)
# Coroa de moto no meio, com corrente em volta.
K_=MB@Matrix.Translation((0,.020,.0075)); nd=26; pf=[]
for i in range(nd*4): a=math.tau*i/(nd*4); r=.056+(.0065 if i%4 in(1,2) else 0); pf.append((r*math.cos(a),r*math.sin(a)))
chanfro(obj("coroa",[K_@Vector((x,y,z)) for z in(0,.005) for x,y in pf]+[K_@Vector((.034*math.cos(math.tau*i/(nd*4)),.034*math.sin(math.tau*i/(nd*4)),z)) for z in(0,.005) for i in range(nd*4)],[f for i in range(nd*4) for j,n_ in((i,nd*4),) for k in((i+1)%(nd*4),) for f in((n_+i,n_+k,3*n_+k,3*n_+i),(i,2*n_+i,2*n_+k,k),(i,k,n_+k,n_+i),(2*n_+i,3*n_+i,3*n_+k,2*n_+k))],"ferro"),.0008,1)
for i in range(5): a=math.tau*i/5+.3; parafuso(K_,.041*math.cos(a),.041*math.sin(a),.005,.0052)
torno([(.0001,.016),(.010,.015),(.016,.011),(.018,.002),(.030,.001)],"ferro2",K_,24,"cubo")
for i in range(17):
    a=math.radians(200+280*i/16); c_=Vector((.0605*math.cos(a),.0605*math.sin(a),.0025)); q=K_@Matrix.Translation(c_)@Matrix.Rotation(a+math.pi/2,4,'Z')
    for z in((-.0042,.0052) if i%2 else(-.0026,.0036)): placa("elo",[(-.0085,-.0028),(-.006,-.0045),(-.002,-.0030),(.002,-.0030),(.006,-.0045),(.0085,-.0028),(.0085,.0028),(.006,.0045),(.002,.0030),(-.002,.0030),(-.006,.0045),(-.0085,.0028)],.0016,"ferro2" if i%2 else "ferro",q@Matrix.Translation((0,0,z)),.0004)
# Amortecedor embaixo.
Am=base(pB(-.070,-.140,.034),(pB(.070,-.140,.034)-pB(-.070,-.140,.034)),MB.to_3x3()@Vector((0,1,0))); tubo(Am,.0075,0,.140,"ferro",16); tubo(Am,.014,0,.014,"ferro2"); tubo(Am,.014,.126,.140,"ferro2"); fio([Am@Vector((.0145*math.cos(math.tau*7*i/84),.0145*math.sin(math.tau*7*i/84),.014+.112*i/84)) for i in range(85)],.0030,"cartucho",168,"mola",7)
# ---------- correias do suporte
for s in(1,-1):
    P=[Vector(p) for p in((s*.082,.14,1.395),(s*.092,.10,1.485),(s*.104,.02,1.548),(s*.108,-.06,1.500),(s*.112,-.14,1.420),(s*.124,-.13,1.350),(s*.145,-.08,1.295),(s*.158,-.01,1.262),(s*.140,.07,1.240),(s*.090,.13,1.225))]; c=curva(P,70); fita(c,fco,.0175,"couro",.0062,longe=.12,afina=False,n=90,lados=7)
    for k in(-.0135,.0135):
        L=[]
        for i,p in enumerate(c): h=fco.find_nearest(p); T=(c[min(70,i+1)]-c[max(0,i-1)]).normalized(); L.append(h[0]+h[1]*.0064+T.cross(h[1]).normalized()*k)
        fio(L,.0009,"costura",120,"costura",5)
    h=fco.find_nearest(Vector((s*.111,-.14,1.425))); T=(c[33]-c[27]).normalized(); F_=base(h[0]+h[1]*.0070,h[1],T); q4=lambda w,k,z:[F_@Vector((x,y,z)) for x,y in((-w,-k),(w,-k),(w,k),(-w,k))]
    chanfro(loft("fivela",[q4(.017,.024,-.002),q4(.017,.024,.0045),q4(.0115,.018,.0045),q4(.0115,.018,-.002)],"ferro"),.001,2); fio([F_@Vector((0,-.021,.004)),F_@Vector((0,.021,.004))],.0024,"ferro",4); fio([F_@Vector((0,0,.0055)),F_@Vector((.016,0,.0062))],.0020,"ferro",4)
def leva(M_,f): f(M_)
# ---------- escopeta de canos de escapamento: z local aponta da coronha para a boca
def escopeta(M_):
    T=lambda x,y,z:M_@Matrix.Translation((x,y,z)); p_=lambda x,y,z:M_@Vector((x,y,z))
    for s in(1,-1):
        torno([(.0125,.060),(.0175,.062),(.0175,.360),(.0195,.364),(.0195,.388),(.0175,.392),(.0175,.470),(.0215,.486),(.0225,.500),(.0205,.503),(.0155,.498),(.0150,.40)],"ferro",T(s*.0195,.010,0),28); torno([(.0180,.405),(.0184,.408),(.0184,.455),(.0180,.458)],"queimado",T(s*.0195,.010,0),28)
        torno([(.0001,.402),(.0152,.402)],"visor",T(s*.0195,.010,0),20)
    placa("caixa",[(-.030,-.055),(.026,-.070),(.034,-.045),(.034,.072),(-.022,.072),(-.034,.040)],.058,"ferro2",M_@Matrix.Translation((-.029,0,.0))@Matrix.Rotation(math.pi/2,4,'Y')@Matrix.Rotation(math.pi/2,4,'Z')@Matrix.Rotation(0,4,'Z'),.005)
    for s in(1,-1):
        for y,z in((-.014,-.03),(-.016,.045),(.020,.050)): Q=base(p_(s*.029,y,z),M_.to_3x3()@Vector((s,0,0)),M_.to_3x3()@Vector((0,0,1))); parafuso(Q,0,0,0,.0062)
        fio([p_(s*.013,.030,-.050),p_(s*.014,.048,-.058),p_(s*.014,.054,-.074)],lambda t:.0052*(1-.35*t),"ferro",10,"cao")
    solda([p_(-.026,.034,.074),p_(0,.038,.075),p_(.026,.034,.074)]); solda([p_(-.034,.0,.073),p_(-.022,-.016,.075),p_(0,-.020,.075),p_(.022,-.016,.075),p_(.034,.0,.073)])
    # Telha de madeira com sulcos.
    A=[]
    for i in range(41): t=i/40; k=.0024*math.sin(t*math.pi*13)*suave(0,.08,t)*suave(1,.92,t); A.append(anel(T(0,-.004,.165+.150*t),.041+k-.006*(abs(2*t-1)**8),.026+k-.005*(abs(2*t-1)**8),30,2.6))
    loft("telha",A,"madeira",tampa=True)
    for z in(.130,.345): torno([(.040,-.008),(.0425,-.008),(.0425,.008),(.040,.008)],"ferro2",T(0,.006,z)@Matrix.Scale(.62,4,(0,1,0)),30,"braca")
    # Coronha curva enrolada de fita.
    c=curva([Vector(p) for p in((0,.002,-.045),(0,-.006,-.095),(0,-.032,-.150),(0,-.068,-.200),(0,-.092,-.240))],30); A=[]
    for i,p in enumerate(c): T_=(c[min(30,i+1)]-c[max(0,i-1)]).normalized(); t=i/30; A.append(anel(M_@base(p,T_,(1,0,0)),.020-.002*math.sin(t*math.pi)+.003*t,.024-.004*math.sin(t*math.pi)+.008*suave(.7,1,t),24,2.4))
    loft("coronha",A,"madeira",tampa=True)
    for j in range(9):
        i=9+j*2; p=c[i]; T_=(c[i+1]-c[i-1]).normalized(); B=[]
        for dz,k in((-.0075,.0),(-.007,.0022),(.0,.0028),(.007,.0040),(.0075,.0)): t=i/30; B.append(anel(M_@base(p+T_*dz,(T_+Vector((.12*(-1)**j,0,0))).normalized(),(1,0,0)),.0195+k,.0225+k,24,2.4))
        loft("fita",B,"fita")
    fio([p_(0,-.028,.010),p_(0,-.056,-.004),p_(0,-.058,-.040),p_(0,-.034,-.062)],.0036,"ferro",16,"guarda"); fio([p_(0,-.028,-.016),p_(0,-.040,-.022),p_(0,-.048,-.018)],.0034,"ferro",8,"gatilho")
    # Cartuchos presos do lado.
    for k in range(4):
        Q=M_@Matrix.Translation((.0385,.006-.0,.052-.031*k*.80))@Matrix.Rotation(math.pi/2,4,'X'); torno([(.0001,-.020),(.0088,-.020),(.0092,-.019),(.0092,.012)],"cartucho",Q,16,"cartucho"); torno([(.0092,.012),(.0098,.0125),(.0098,.022),(.0105,.0225),(.0105,.025),(.0001,.025)],"cobre",Q,16,"cartucho")
    cx(M_@Matrix.Translation((.0285,.006,.0125))@Matrix.Rotation(math.pi/2,4,'Y'),.052,.008,.021,"couro2",.002)
# ---------- marreta a jato: z local sobe pelo cabo ate a cabeca; x e o lado que bate
def marreta(M_):
    T=lambda x,y,z:M_@Matrix.Translation((x,y,z)); p_=lambda x,y,z:M_@Vector((x,y,z))
    tubo(M_,.0135,0,.560,"ferro2",20); enrola(M_,.0135,.030,.250,"fita"); enrola(M_,.0135,.330,.420,"couro2"); torno([(.0001,-.022),(.012,-.022),(.019,-.016),(.020,.006),(.016,.012),(.013,.014)],"ferro",M_,20,"ponta"); braca(M_,.290,.0135); braca(M_,.450,.0135)
    X_=M_@Matrix.Translation((0,0,.600))@Matrix.Rotation(math.pi/2,4,'Y')      # z local aqui = eixo da batida
    cx(X_@Matrix.Translation((0,0,-.050)),.046,.043,.100,"ferro2",.007,"cabeca")
    A=[]
    for z,w in((.044,.036),(.056,.036),(.058,.050),(.064,.054),(.112,.054),(.120,.049),(.1205,.030)): A.append(anel(X_@Matrix.Translation((0,0,z)),w,w,40,6))
    chanfro(loft("face",A,"ferro",tampa=True),.0015,2)
    # Turbina de tras, com aletas e boca queimada.
    torno([(.030,-.046),(.040,-.050),(.043,-.058),(.043,-.074),(.036,-.080),(.033,-.090),(.041,-.128),(.045,-.150),(.0455,-.156),(.041,-.157),(.036,-.140),(.022,-.110),(.0001,-.108)],"ferro",X_,36,"turbina"); torno([(.0398,-.118),(.0422,-.124),(.0462,-.152),(.0450,-.1535)],"queimado",X_,36,"turbina")
    for i in range(12): a=math.tau*i/12; q=X_@Matrix.Rotation(a,4,'Z')@Matrix.Translation((.0405,0,-.066))@Matrix.Rotation(math.pi/2,4,'X'); placa("aleta",[(0,-.0075),(.0085,-.006),(.0085,.006),(0,.0075)],.003,"ferro2",q@Matrix.Translation((0,0,-.0015)),.0006)
    for i in range(8): a=math.tau*i/8; placa("bico",[(.012,-.004),(.036,-.006),(.036,.006),(.012,.004)],.002,"queimado",X_@Matrix.Rotation(a,4,'Z')@Matrix.Translation((0,0,-.128)),.0004)
    for sx in(1,-1):
        for z in(-.036,.032):
            for sy in(1,-1): Q=base(X_@Vector((sx*.031,sy*.043,z)),X_.to_3x3()@Vector((0,sy,0)),X_.to_3x3()@Vector((1,0,0))); parafuso(Q,0,0,0,.0068)
    solda([X_@Vector(p) for p in((.046,-.030,.050),(.046,.030,.050))]); solda([X_@Vector(p) for p in((-.046,-.030,.050),(-.046,.030,.050))])
    # Garrafinha de gas, mangueira e manometro.
    G_=M_@Matrix.Translation((-.004,.031,.350)); torno([(.0001,0),(.010,.001),(.0155,.008),(.0165,.018),(.0165,.110),(.012,.126),(.006,.132),(.006,.142),(.009,.143),(.009,.150),(.0001,.151)],"cartucho",G_,24,"garrafa"); torno([(.0168,.050),(.0172,.052),(.0172,.066),(.0168,.068)],"tinta2",G_,24,"garrafa")
    fio([G_@Vector((0,0,.148)),G_@Vector((0,.012,.172)),X_@Vector((-.012,.062,-.02)),X_@Vector((-.006,.058,-.050)),X_@Vector((0,.042,-.066))],.0045,"cartucho",30,"mangueira"); 
    N_=base(X_@Vector((0,.043,.004)),X_.to_3x3()@Vector((0,1,0)),X_.to_3x3()@Vector((-1,0,0))); torno([(.006,0),(.006,.006),(.0175,.007),(.0185,.010),(.0185,.016),(.0165,.018),(.0160,.0155),(.0001,.0155)],"cobre",N_,28,"manometro"); torno([(.0160,.0158),(.0001,.0158)],"tinta2",N_,28,"manometro"); fio([N_@Vector((0,0,.0166)),N_@Vector((.009,.007,.0166))],.0010,"cartucho",4)
# ---------- torreta dobrada: corpo amarelo, dois canos curtos, tripe recolhido
def torreta(M_):
    p_=lambda x,y,z:M_@Vector((x,y,z)); placa("torreta",[(-.050,-.034),(.040,-.034),(.054,-.018),(.054,.020),(.038,.036),(-.036,.036),(-.050,.022)],.064,"amarelo",M_@Matrix.Translation((0,0,-.032)),.005)
    for s in(1,-1): placa("chapa",[(-.034,-.022),(.030,-.022),(.036,-.010),(.036,.014),(.026,.024),(-.026,.024),(-.034,.014)],.004,"ferro2",M_@Matrix.Translation((0,0,.0315 if s>0 else -.0355)),.0014)
    for x,y in((-.026,-.015),(.026,-.015),(-.022,.017),(.022,.017)): parafuso(M_,x,y,.0355,.0052)
    for z in(.014,-.014): Q=base(p_(.050,-.004,z),M_.to_3x3()@Vector((1,0,0)),M_.to_3x3()@Vector((0,1,0))); torno([(.0085,0),(.0105,.002),(.0105,.040),(.0090,.042),(.0090,.082),(.0115,.084),(.0115,.104),(.0100,.106),(.0065,.105),(.0060,.08)],"ferro",Q,20)
    Q=base(p_(.034,.036,0),M_.to_3x3()@Vector((0,1,0)),M_.to_3x3()@Vector((1,0,0))); torno([(.016,-.001),(.016,.012),(.0125,.016)],"ferro2",Q,20,"olho_t"); tubo(base(p_(.020,.046,0),M_.to_3x3()@Vector((1,0,0)),M_.to_3x3()@Vector((0,1,0))),.013,0,.036,"ferro2",20); torno([(.0001,.0372),(.0100,.0368),(.0105,.0350)],"cartucho",base(p_(.020,.046,0),M_.to_3x3()@Vector((1,0,0)),M_.to_3x3()@Vector((0,1,0))),20,"lente")
    fio([p_(-.040,.034,0),p_(-.042,.056,0),p_(-.010,.060,0),p_(-.006,.036,0)],.0042,"ferro",20,"alca"); tubo(base(p_(0,-.034,0),M_.to_3x3()@Vector((0,-1,0)),M_.to_3x3()@Vector((1,0,0))),.017,-.002,.026,"ferro2",22)
    for k in range(3):
        a=math.tau*k/3+.5; r=Vector((math.cos(a),0,math.sin(a))); t0=Vector((0,-.056,0))+r*.016; t1=Vector((0,-.185,0))+r*.030; t2=Vector((0,-.270,0))+r*.036; Q=base(M_@t0,M_.to_3x3()@(t1-t0),M_.to_3x3()@r); tubo(Q,.0080,0,(t1-t0).length,"ferro",14); Q2=base(M_@t1,M_.to_3x3()@(t2-t1),M_.to_3x3()@r); tubo(Q2,.0055,-.010,(t2-t1).length,"ferro2",12); torno([(.0082,-.008),(.0108,-.007),(.0108,.007),(.0082,.008)],"cobre",Q2,14,"trava"); torno([(.0001,.010),(.012,.009),(.013,.004),(.007,-.004)],"borracha",base(M_@t2,M_.to_3x3()@Vector((0,-1,0)),M_.to_3x3()@r),14,"pe_t")
    fio([p_(*(Vector((.034*math.cos(math.tau*i/24),-.150,.034*math.sin(math.tau*i/24))))) for i in range(25)],.0042,"couro",48,"amarra",7)
# ---------- lugar de cada uma no suporte
def eixo(p0,p1,lado): z=(Vector(p1)-Vector(p0)).normalized(); return base(Vector(p0),z,lado)
Ys=YB_+.075
ME=eixo((.205,Ys+.012,1.500),(.100,Ys+.004,1.000),(0,1,0)); 
def marcada(nome,M_,f):
    """Anota de que arma e cada peca e o quadro dela: o leve.py usa para tirar a arma das costas."""
    antes=set(bpy.data.objects); f(M_); sc["quadro_"+nome]=[x for l in M_ for x in l]
    for o in set(bpy.data.objects)-antes: o["arma"]=nome
marcada("escopeta",ME,escopeta)
MM_=eixo((-.055,Ys+.004,.985),(-.225,Ys+.018,1.545),(-1,0,.0)); marcada("marreta",MM_,marreta)
MT=base(Vector((-.215,Ys+.010,1.235)),Vector((0,1,0)),(-1,0,-.10)); marcada("torreta",MT if (MT.to_3x3()@Vector((0,1,0))).z>0 else MT@Matrix.Rotation(math.pi,4,'X'),torreta)
# Bracos do suporte que seguram as armas.
for a,b in((pB(.105,.095,.016) if pB(.105,0).x>0 else pB(-.105,.095,.016),ME@Vector((0,0,.090))),(pB(.105,-.09,.016) if pB(.105,0).x>0 else pB(-.105,-.09,.016),ME@Vector((0,0,.300))),(pB(-.105,.095,.016) if pB(.105,0).x>0 else pB(.105,.095,.016),MM_@Vector((0,0,.390))),(pB(-.105,-.09,.016) if pB(.105,0).x>0 else pB(.105,-.09,.016),MM_@Vector((0,0,.225))),(pB(-.11,.0,.016) if pB(.105,0).x>0 else pB(.11,.0,.016),Vector((-.190,Ys-.010,1.235)))):
    m_=(a+b)/2+Vector((0,.012,0)); fio([a,m_,b],.0085,"ferro2",14,"braco_s",10)
for M_,z,r in((ME,.300,.046),(MM_,.390,.021),(MM_,.225,.021)): torno([(r-.004,-.011),(r,-.011),(r,.011),(r-.004,.011)],"couro2",M_@Matrix.Translation((0,.0,z)),28,"cinta_arma")
for o in set(bpy.data.objects)-antes_:
    if "arma" not in o: o["arma"]="suporte"
