# Lancas de osso cruzadas nas costas. Roda dentro de duro.py. A lanca vai tambem para ../invocadora_armas.glb.
def lanca(M,nome,ponta=True):
    """Haste no eixo z: ponta para +z, punho em z=0."""
    antes=set(sc.objects); A=[]; N=40
    for i in range(N+1):
        t=i/N; z=-.36+.94*t; r=.0118*(1+.10*math.sin(t*31)+.16*math.exp(-((t*8)%1-.5)**2*60))*(.80+.25*math.sin(math.pi*t)); c=Vector((.006*math.sin(t*9),.005*math.sin(t*7+1),z)); A.append([M@(c+Vector((r*math.cos(a),r*math.sin(a),0))) for a in[math.tau*k/10 for k in range(10)]])
    loft("haste",A,"osso",tampa=True)
    # Ponta: lasca de osso com dente para tras.
    pf=[(.020,.52),(.034,.60),(.040,.66),(.054,.615),(.050,.70),(.036,.79),(.018,.88),(.0015,.945)]
    vs_=[];fs_=[]
    for i,(w,z) in enumerate(pf):
        e=.0115*(1-i/8)+.0012; vs_+=[M@Vector(p) for p in((-w*(.8 if i==3 else 1),0,z-(.05 if i==3 else 0)),(0,-e,z),(w,0,z),(0,e,z))]
        if i: b=4*i; fs_+=[(b-4+k,b-4+(k+1)%4,b+(k+1)%4,b+k) for k in range(4)]
    n=len(vs_); fs_+=[(3,2,1,0),(n-4,n-3,n-2,n-1)]; obj("ponta_lanca",vs_,fs_,"osso",liso=False)
    for k in range(9): z=.485+.0105*k; torno([(.012,-.006),(.0190,-.003),(.0190,.003),(.012,.006)],"corda",M@Matrix.Translation((0,0,z))@Matrix.Rotation(.10*(-1)**k,4,'X'),14,"amarra_lanca")
    for z in(-.02,.05): torno([(.012,-.018),(.0165,-.014),(.0165,.014),(.012,.018)],"cinto",M@Matrix.Translation((0,0,z)),14,"amarra_lanca")
    for s in(1,-1): fio([M@Vector((s*.014,0,.50)),M@Vector((s*.034,-.010,.455)),M@Vector((s*.030,-.012,.40))],.0016,"corda",8,"pena_lanca"); q=M@Vector((s*.030,-.012,.40)); torno([(.0001,.010),(.005,.004),(.0045,-.010),(.0001,-.026)],"osso",base(q,(M.to_3x3()@Vector((0,0,1))),(1,0,0)),8,"pena_lanca")
    for o in set(sc.objects)-antes: o["arma"]=nome
YB=max(aca.ray_cast(Vector((x,.6,1.42)),Vector((0,-1,0)),1)[0].y for x in(-.06,0,.06))+.050
for j,(g,x) in enumerate(((27,-.02),(-24,.02))):
    M=Matrix.Translation((x,YB+.026*j,1.29))@Matrix.Rotation(math.radians(g),4,'Y')@Matrix.Rotation(math.radians(90),4,'Z')@Matrix.Rotation(math.radians(3),4,'X'); lanca(M,"lanca" if j==0 else "lanca2")
    if j==0: sc["quadro_lanca"]=[x for l in M for x in l]
# Aljava curta de couro que segura as duas.
def tira(P,w,mat,nome):
    fita(P,acs,w,mat,.0045,passo=.012,n=46,longe=.12,afina=False,nome=nome,lados=7)
tira([Vector((-.150,.02,1.585)),Vector((-.120,-.10,1.52)),Vector((-.02,-.17,1.40)),Vector((.10,-.15,1.29)),Vector((.165,-.05,1.225))],.0165,"cinto","correia")
tira([Vector((-.150,.02,1.585)),Vector((-.09,.13,1.50)),Vector((.03,.14,1.38)),Vector((.13,.10,1.27)),Vector((.165,-.02,1.225))],.0165,"cinto","correia")
torno([(.030,-.050),(.040,-.046),(.043,0),(.040,.046),(.030,.050)],"couro3",Matrix.Translation((0,YB+.008,1.36))@Matrix.Scale(1.25,4,(1,0,0)),22,"aljava")
