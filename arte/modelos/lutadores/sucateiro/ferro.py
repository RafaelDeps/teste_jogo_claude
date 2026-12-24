# Ima do braco direito, bateria das costas, cabos, ombreira de pneu e ferramentas. Roda dentro de duro.py.
XX=Vector((1,0,0)); YY=Vector((0,1,0))
# ---------- ima de guindaste: gaiola no antebraco, tambor do motor (a mao fica dentro) e o disco
A0,W0=B_["antebraco.R"]; MT=B_["mao.R"][1]; EI=(MT-A0).normalized(); MI=base(A0,EI,YY); mi=lambda r,g,h:MI@Vector((r*math.cos(math.radians(g)),r*math.sin(math.radians(g)),h))
voltas(pele,A0+EI*.085,EI,.0,0,.026,.004,"couro2",ate=.16,n=48,max_=1.6,nome="gaiola",onda=.0012)
torno([(.078,.062),(.090,.062),(.092,.066),(.092,.080),(.090,.084),(.078,.084)],"ferro2",MI,40,"gaiola")
for g in(20,95,165,240,310):
    fio([mi(.090,g,.070),mi(.098,g,.115),mi(.099,g,.20),mi(.092,g,.262)],.0082,"ferro",16,"gaiola",8)
    torno([(.0001,.0085),(.0085,.0075),(.0105,.0)],"ferro2",base(mi(.091,g,.073),mi(1,g,0)-mi(0,g,0),EI),6,"gaiola")
torno([(.060,.248),(.086,.248),(.093,.254),(.093,.272),(.089,.277),(.089,.284)],"laranja",MI,48,"tambor")
torno([(.080,.282),(.084,.284),(.084,.372),(.080,.374)],"ferro2",MI,48,"tambor")
for k in range(9): h=.290+.0092*k; torno([(.083,h-.0042),(.0885,h-.0026),(.0890,h),(.0885,h+.0026),(.083,h+.0042)],"cobre",MI,48,"tambor")   # bobina de cobre a mostra
torno([(.084,.370),(.094,.372),(.096,.377),(.096,.392),(.090,.398),(.110,.404)],"laranja",MI,48,"tambor")
# Disco: casca grossa com faixa de perigo, aro de ferro e o miolo que acende.
torno([(.050,.398),(.118,.402),(.146,.410),(.154,.420),(.154,.424)],"laranja",MI,64,"disco")
for k in range(16):
    A=[]
    for i in range(7): g=22.5*k+22.5*i/6; A.append([mi(r,g+(h-.424)*330,h) for r,h in((.150,.424),(.1555,.4245),(.1555,.462),(.150,.4625))])
    loft("disco",A,"preto" if k%2 else "laranja",tampa=True)
torno([(.154,.461),(.160,.463),(.161,.468),(.161,.482),(.157,.488),(.132,.488),(.128,.480),(.128,.474)],"ferro",MI,64,"disco")
torno([(.129,.475),(.112,.475)],"aceso",MI,64,"disco")
torno([(.113,.470),(.113,.486),(.108,.490),(.070,.490),(.066,.485),(.066,.474),(.052,.474),(.052,.488),(.048,.493),(.0001,.494)],"ferro2",MI,64,"disco")
torno([(.0665,.4745),(.0515,.4745)],"aceso",MI,48,"disco")
for k in range(6): torno([(.0001,.0075),(.0090,.0062),(.0110,.0)],"ferro",base(mi(.089,60*k+15,.490),EI,YY),6,"disco")
# Restos que grudaram no ima: porca, prego e parafuso.
for r,g,a,L in((.098,40,.4,.034),(.150,128,1.2,.030),(.080,205,2.2,.040),(.144,300,.2,.028)):
    c=mi(r,g,.4935); d=(MI.to_3x3()@Vector((math.cos(a),math.sin(a),.12))).normalized(); fio([c-d*L*.5,c+d*L*.5],.0030,"ferro",3,"sobra",6); torno([(.0001,.003),(.0072,.0022),(.0072,-.0022),(.0001,-.003)],"ferro2",base(c+d*L*.5,d,EI),6,"sobra")
# ---------- bateria de caminhao nas costas
def nas_costas(x,z): h=acr.ray_cast(Vector((x,.7,z)),TR,1.2); return h[0] if h[0] else Vector((x,.12,z))
ZB=1.270; YB=max(nas_costas(x,z).y for x in(-.08,0,.08) for z in(ZB-.10,ZB,ZB+.08))+.003
placa("bateria",[(-.115,-.135),(.115,-.135),(.135,-.11),(.135,.115),(.105,.145),(-.105,.145),(-.135,.115),(-.135,-.11)],.014,"couro",base(Vector((0,YB,ZB)),YY,-XX),.005)
CB=Vector((0,YB+.088,ZB-.015))
def caixa(nome_,c,dx,dy,dz,mt,bv=.006): return placa(nome_,[(-dx,-dy),(dx,-dy),(dx,dy),(-dx,dy)],dz,mt,Matrix.Translation(c),bv)
caixa("bateria",CB+UP*-.110,.128,.070,.175,"plastico",.010); caixa("bateria",CB+UP*.062,.134,.076,.030,"laranja",.007); caixa("bateria",CB+UP*.090,.110,.030,.016,"plastico",.005)
for i in range(7): x=-.105+.035*i; caixa("bateria",CB+Vector((x,.071,-.088)),.0055,.0055,.128,"plastico",.0025)
for i in range(4): torno([(.0001,.010),(.010,.009),(.012,.004),(.012,-.002)],"creme",Matrix.Translation(CB+Vector((-.060+.040*i,0,.104))),14,"bateria")
# Adesivo de perigo: triangulo amarelo com um raio.
MA=base(CB+Vector((0,.0775,-.020)),YY,-XX); placa("bateria",[(-.042,-.034),(.042,-.034),(0,.040)],.004,"laranja",MA,.0015); placa("bateria",[(-.004,-.026),(.014,.004),(.003,.003),(.006,.026),(-.013,-.006),(-.002,-.005)],.0062,"preto",MA,.0008)
PO=[]
for s,mt in((1,"preto"),(-1,"vermelho")):
    c=CB+Vector((.092*s,-.020,.092)); torno([(.0001,.034),(.011,.033),(.013,.026),(.013,-.002)],"ferro",Matrix.Translation(c),18,"polo"); caixa("polo",c+UP*.010,.019,.015,.017,mt,.004); PO.append(c+UP*.020)
torno([(.0001,.012),(.007,.011),(.010,.006),(.010,-.004)],"aceso",base(CB+Vector((.106,.070,.078)),YY,XX),16,"luz")
# Alcas grossas, com fivela.
for s in(1,-1):
    P_=[Vector((s*.090,YB,ZB+.13)),nas_costas(s*.095,1.40),Vector((s*.120,.03,1.50)),Vector((s*.125,-.07,1.43)),Vector((s*.150,-.12,1.34)),Vector((s*.200,-.07,1.25)),Vector((s*.215,.03,1.20)),Vector((s*.185,.11,1.18)),Vector((s*.110,YB,ZB-.12))]
    fita(por_cima(P_),acr,.0190,"couro2",.0065,n=90,longe=.12,afina=False,nome="alca",lados=7)
    h=acr.ray_cast(Vector((s*.140,-.7,1.365)),FR,1.2); MF=base(h[0]+h[1]*.0085,h[1],XX); q=lambda w,k,z:[MF@Vector((x,y,z)) for x,y in((-w,-k),(w,-k),(w,k),(-w,k))]
    loft("fivela",[q(.025,.016,-.002),q(.025,.016,.004),q(.018,.010,.004),q(.018,.010,-.002),q(.025,.016,-.002)],"ferro"); fio([MF@Vector((0,-.012,.0045)),MF@Vector((0,.013,.0045))],.0020,"ferro",4,"fivela")
# ---------- cabos: do polo por cima do ombro direito, descem por fora do braco ate a bobina
O0=B_["braco.R"][0]
def longe_de(arv,p,d):
    h=arv.find_nearest(p); k=(p-h[0]).dot(h[1]); return p if k>d else h[0]+h[1]*d
for j,(p0,mt,dz) in enumerate(((PO[0],"cabo",.0),(PO[1],"vermelho",.028))):
    E_b=(A0-O0).normalized(); fora_=Vector((-.62,.78-.25*j,.15)).normalized(); fora_=(fora_-E_b*fora_.dot(E_b)).normalized(); L=[p0,p0+Vector((-.012,.0,.050)),Vector((-.075-.05*j,YB+.055,1.470+dz*.5)),Vector((-.165-.02*j,.100-.02*j,1.530)),Vector((-.235,.040-.045*j,1.520))]
    L+=[longe_de(pele,O0+E_b*t+fora_*.10,.020) for t in(.07,.16,.24)]+[mi(.120,150-55*j if False else 0,.0)+EI*.05 if False else longe_de(pele,A0+EI*.05+fora_*.10,.024),A0+EI*.16+fora_*.122,A0+EI*.235+fora_*.122,A0+EI*.300+fora_*.090]
    fio(L,.0105,mt,110,"cabo",10)
for t in(.13,): voltas(pele,O0+(A0-O0)*.62,(A0-O0),.0,.4,.012,.004,"couro2",ate=.16,n=44,max_=1.6,nome="presilha")
# ---------- ombreira: um pedaco de pneu amarrado no ombro esquerdo
OE=B_["braco.L"][0]; ex=Vector((.80,.0,-.60)).normalized(); ey=YY; ez=ex.cross(ey)*-1; ez=ez if ez.z>0 else -ez; CO=OE+Vector((.004,-.004,-.012)); RP=.122
NA=46; A=[]
for i in range(NA+1):
    a=math.radians(-82+164*i/NA); d=ey*math.sin(a)+ez*math.cos(a); l=[]
    for x,r in((-.062,-.030),(-.071,-.012),(-.066,.006),(-.050,.014),(-.025,.017),(0,.018),(.025,.017),(.050,.014),(.066,.006),(.071,-.012),(.062,-.030),(.050,-.012),(.0,-.004),(-.050,-.012)): l.append(CO+ex*(x+.030)+d*(RP+r+.004*math.sin(a*2.3)))
    A.append(l)
loft("pneu",A,"pneu",tampa=True)
for i in range(17):
    a=math.radians(-78+156*i/16)
    for k,(x0,x1,tw) in enumerate(((-.060,-.022,.045),(-.014,.014,0),(.022,.060,-.045))):
        a_=a+(.055 if k==1 else 0); l=[]
        for h_,e_ in((.010,1),(.0245,1),(.0270,.86)):
            q_=[]
            for u,w in((-1,-1),(1,-1),(1,1),(-1,1)): x=(x0+x1)/2+(x1-x0)/2*u*e_; b=a_+(w*.052*e_)+tw*u; d=ey*math.sin(b)+ez*math.cos(b); q_.append(CO+ex*(x+.030)+d*(RP+h_-(.006 if abs(x)>.045 else 0)))
            l.append(q_)
        loft("pneu",l,"pneu",tampa=True)
# Correntes: prendem o pneu no peito e nas costas.
def corrente(P,n,r,g,mt,nm):
    P=reparte(P,n,False)
    for i in range(n):
        a,b=P[i],P[i+1]; T=b-a; L_=T.length; T.normalize(); X=T.cross(UP if abs(T.z)<.9 else YY).normalized(); X=X if i%2 else T.cross(X); c=(a+b)/2; fio([c+T*(math.cos(t)*L_*.72)+X*(math.sin(t)*g) for t in[math.tau*k/10 for k in range(11)]],r,mt,12,nm,6)
for sg in(-1,1):
    a=math.radians(74*sg); p=CO+ex*(-.03)+(ey*math.sin(a)+ez*math.cos(a))*(RP+.012); alvo=acr.ray_cast(Vector((.130,sg*.7,1.375)),Vector((0,-sg,0)),1.2); q=alvo[0]+alvo[1]*.014; corrente([p,longe_de(acr,p.lerp(q,.5),.012)-UP*.006,q],9,.0030,.0080,"ferro","corrente")
