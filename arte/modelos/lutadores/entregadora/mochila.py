# A mochila quadrada de entrega: enorme, batida, cheia de adesivo e remendo. Roda dentro de duro.py.
W,D,HT=.215,.175,.235   # meia largura, meia fundura, meia altura
YB=max((aja.ray_cast(Vector((x,.8,z)),Vector((0,-1,0)),1)[0] or Vector((0,.12,0))).y for x in(-.10,0,.10) for z in(ZC+.12,ZP-.10)); CM=Vector((0,YB+.022+D,ZP-.170)); MM=Matrix.Translation(CM)@Matrix.Rotation(math.radians(-3),4,'X')
def bloco(w,d,h,raio,mat,M,nome,infla=0.0,n=14):
    """Caixa de lona: cantos redondos e um pouco estufada no meio de cada lado."""
    b=bmesh.new(); bmesh.ops.create_cube(b,size=2); bmesh.ops.subdivide_edges(b,edges=b.edges,cuts=n,use_grid_fill=True)
    for v in b.verts:
        q=v.co.copy(); p=Vector((q.x*w,q.y*d,q.z*h)); c=Vector((max(-w+raio,min(w-raio,p.x)),max(-d+raio,min(d-raio,p.y)),max(-h+raio,min(h-raio,p.z)))); k=p-c; p=c+(k.normalized()*raio if k.length>1e-6 else k)
        f=(1-q.x**2)*(1-q.z**2) if abs(q.y)>.999 else (1-q.y**2)*(1-q.z**2) if abs(q.x)>.999 else (1-q.x**2)*(1-q.y**2); nn=Vector((q.x if abs(q.x)>.999 else 0,q.y if abs(q.y)>.999 else 0,q.z if abs(q.z)>.999 else 0)); p+=nn*(infla*max(0,f)+.0022*noise.noise(p*22)+.0016*noise.noise(p*60)); v.co=M@p
    b.verts.index_update(); o=obj(nome,[v.co.copy() for v in b.verts],[[v.index for v in f.verts] for f in b.faces],mat); b.free(); return o
cx=bloco(W,D,HT,.028,"lona",MM,"mochila",.010,16); acx=arvore(cx)
DI={"tras":(Vector((0,-1,0)),Vector((-1,0,0))),"esq":(Vector((-1,0,0)),Vector((0,1,0))),"dir":(Vector((1,0,0)),Vector((0,-1,0))),"cima":(Vector((0,0,-1)),Vector((-1,0,0)))}
def cola(P,lado_,x,y,mat,alto=.0012,giro=0,nome="adesivo",an=3):
    d,X=DI[lado_]; Y=Vector((0,1,0)) if lado_=="cima" else UP; g=math.radians(giro); R=MM.to_3x3(); o_=CM-(R@d)*.30; dd=(R@d).normalized(); o_=MM@(X*x+Y*y)-dd*.30
    return estampa([(a*math.cos(g)-b*math.sin(g),a*math.sin(g)+b*math.cos(g)) for a,b in P],acx,dd,(R@X).normalized(),(R@Y).normalized(),o_,mat,alto,nome=nome,aneis=an,longe=.0)
ret=lambda w,h:[(-w,-h),(w,-h),(w,h),(-w,h)]; roda_=lambda r,n=20:[(r*math.cos(math.tau*k/n),r*math.sin(math.tau*k/n)) for k in range(n)]
# Vivos pretos em todas as quinas.
def quina(pts,r=.0075): fio([MM@Vector(p) for p in pts],r,"lona2",60,"vivo",8)
k_=.0085
for sy in(1,-1):
    for sz in(1,-1): quina([(-W+.03,sy*(D-k_),sz*(HT-k_)),(0,sy*(D-k_+.002),sz*(HT-k_+.002)),(W-.03,sy*(D-k_),sz*(HT-k_))])
    for sx in(1,-1): quina([(sx*(W-k_),sy*(D-k_),-HT+.03),(sx*(W-k_+.002),sy*(D-k_+.002),0),(sx*(W-k_),sy*(D-k_),HT-.03)])
for sx in(1,-1):
    for sz in(1,-1): quina([(sx*(W-k_),-D+.03,sz*(HT-k_)),(sx*(W-k_+.002),0,sz*(HT-k_+.002)),(sx*(W-k_),D-.03,sz*(HT-k_))])
for sx in(1,-1):
    for sy in(1,-1):
        for sz in(1,-1): c=MM@Vector((sx*(W-.0125),sy*(D-.0125),sz*(HT-.0125))); d=(MM.to_3x3()@Vector((sx,sy,sz))).normalized(); torno([(.030,-.014),(.0305,-.004),(.024,.006),(.013,.0115),(.0001,.013)],"plastico",base(c,d),18,"canto")
# Tampa: aba que dobra para tras, ziper e puxador.
def volta(z,w,mat,alto,nome,y0=None):
    P=[MM@Vector((x*(W+.02),y*(D+.02),z)) for x,y in((-1,-.9),(-1,0),(-1,.9),(-.93,1),(0,1),(.93,1),(1,.9),(1,0),(1,-.9))]; Q=[]
    for a,b in zip(P,P[1:]): Q+=[a.lerp(b,i/8) for i in range(8)]
    fita([(lambda h:h[0])(acx.find_nearest(p)) for p in Q],acx,w,mat,alto,passo=.008,longe=.06,afina=False,nome=nome)
volta(HT-.070,.0060,"lona2",.0030,"vivo"); volta(HT-.070,.0022,"adesivo2",.0048,"vivo"); volta(-HT+.075,.0150,"refletor",.0016,"refletor"); volta(-HT+.0975,.0036,"lona2",.0018,"refletor"); volta(-HT+.0525,.0036,"lona2",.0018,"refletor")
p=MM@Vector((.10,D+.006,HT-.070)); fio([p,p+Vector((.004,.010,-.012)),p+Vector((.002,.006,-.040))],.0042,"adesivo",10,"puxador",7)
fio([MM@Vector((-.055,0,HT+.004)),MM@Vector((-.050,0,HT+.030)),MM@Vector((0,0,HT+.036)),MM@Vector((.050,0,HT+.030)),MM@Vector((.055,0,HT+.004))],.0085,"lona2",30,"alca_mao",8)
# Marca grande atras e nos lados; adesivos, etiqueta e remendo de fita.
cola(marca(.118),"tras",.0,.020,"lona2",.0016,0,"marca",5); cola(marca(.098),"tras",.0,.020,"adesivo2",.0024,0,"marca",5)
for l_ in("esq","dir"): cola(marca(.080),l_,.0,.030,"lona2",.0016,0,"marca",4)
cola(ret(.040,.024),"tras",-.135,-.105,"adesivo",.0014,7); cola(marca(.015),"tras",-.135,-.105,"adesivo2",.0022,7,an=2); cola(roda_(.024),"tras",.155,.120,"adesivo3",.0014); cola(roda_(.015),"tras",.155,.120,"adesivo2",.0020,an=2)
cola(ret(.046,.031),"tras",.128,-.112,"papel",.0016,-5)
for k,(w,y) in enumerate(((.034,.018),(.026,.008),(.034,-.002))): cola(ret(w,.0022),"tras",.128+(w-.034)*.6,-.112+y,"tinta",.0022,-5,an=1)
for k in range(9): cola(ret(.0011+.0009*(k%3==0),.0065),"tras",.128-.030+.0072*k,-.128,"tinta",.0022,-5,an=1)
for g,x,y,l_ in((38,-.150,.128,"tras"),(-22,-.132,.146,"tras"),(12,.09,-.135,"esq"),(-48,.105,-.120,"esq")): cola(ret(.040,.0115),l_,x,y,"fitacrepe",.0020 if g>0 else .0028,g,"remendo")
cola(ret(.030,.040),"dir",-.095,-.090,"adesivo",.0014,-8); cola(roda_(.017),"dir",-.095,-.082,"tinta",.0022,an=2); cola(ret(.022,.014),"esq",-.105,-.095,"adesivo3",.0014,10)
# Lanternas nos quatro cantos de tras.
for sx in(1,-1):
    M=MM@Matrix.Translation((sx*(W-.040),D+.002,-HT+.030))@Matrix.Rotation(math.radians(-90),4,'X'); placa("lanterna",[(-.026,-.010),(.026,-.010),(.026,.010),(-.026,.010)],.008,"plastico",M,.003); placa("lanterna",[(-.021,-.006),(.021,-.006),(.021,.006),(-.021,.006)],.0105,"aceso2",M,.002)
    for l_ in(HT-.105,): M=MM@Matrix.Translation((sx*(W+.001),0,l_))@Matrix.Rotation(math.radians(90*sx),4,'Y'); placa("lanterna",[(-.006,-.050),(.006,-.050),(.006,.050),(-.006,.050)],.007,"aceso",M,.002)
# Vareta com a bandeirinha, como bicicleta de entrega.
B0=MM@Vector((-W+.022,D-.035,-HT+.06)); topo_=MM@Vector((-W-.050,D+.045,HT+.330)); VAR=curva([B0,MM@Vector((-W-.012,D-.030,HT*.3)),MM@Vector((-W-.022,D-.010,HT+.10)),topo_],40); fio(VAR[::4]+[VAR[-1]] if (len(VAR)-1)%4 else VAR[::4],lambda t:.0052-.0026*t,"refletor",50,"vareta",7); sc["vareta"]=[x for i in(16,24,32,40) for x in VAR[i]]
fio([MM@Vector((-W+.010,D-.035,-HT+.08)),MM@Vector((-W-.012,D-.032,-HT+.09)),MM@Vector((-W-.014,D-.032,-HT+.16))],.0085,"plastico",8,"vareta",8); torno([(.0001,-.006),(.0065,-.003),(.0065,.003),(.0001,.006)],"adesivo",Matrix.Translation(topo_),12,"vareta")
A=[]; X_=(Vector((-.25,1,.05))).normalized(); lar=.150
for i in range(19):
    t=i/18; l=[]
    for j in range(9):
        u=j/8; a=topo_.lerp(VAR[33],.06+.90*u); q_=a+X_*lar*t; meio=topo_.lerp(VAR[33],.52); q_=q_.lerp(meio+X_*lar*t,t*.96); l.append(q_+Vector((1,.2,0))*(.014*t*math.sin(t*7.5+u*.8))-UP*.018*t*t)
    A.append(l)
bd=loft("bandeira",A,"corta",fecha=False); mod(bd,'SOLIDIFY',thickness=.0026,offset=0)
# Alcas por cima da jaqueta, com fivela no peito.
atr_=BVHTree.FromPolygons([v.co.copy() for v in ja.data.vertices],[tuple(p.vertices) for p in ja.data.polygons if abs(p.center.x)<(.17 if p.center.z<ZP-.12 else .19)])
def alca(P,w,mat,grosso,nome):
    """Tira esticada por cima do pano: encosta so no alto das rugas."""
    c=curva(P,56); n=len(c)-1; D_=[]; R=[]
    for p in c: o_=Vector((p.x*.75,.010,min(p.z,ZP-.09))); d=(p-o_).normalized(); h=atr_.ray_cast(o_+d*.6,-d,.6)[0]; D_.append((o_,d)); R.append((h-o_).length if h else (p-o_).length)
    R=[max(R[max(0,i-3):i+4]) for i in range(n+1)]
    for _ in range(6): R=[(R[max(0,i-1)]+2*R[i]+R[min(n,i+1)])/4 for i in range(n+1)]
    Q=[o_+d*(r+.0015) for (o_,d),r in zip(D_,R)]; A=[]
    for i,q in enumerate(Q): T_=(Q[min(n,i+1)]-Q[max(0,i-1)]).normalized(); N=D_[i][1]; N=(N-T_*N.dot(T_)).normalized(); X=T_.cross(N); A.append([q+X*w-N*.004,q+X*w*.97+N*grosso*.7,q+X*w*.6+N*grosso,q-X*w*.6+N*grosso,q-X*w*.97+N*grosso*.7,q-X*w-N*.004])
    loft(nome,A,mat,tampa=True); return Q
QS={}
for s in(1,-1):
    P=[Vector((s*.085,YB+.015,ZP-.040)),Vector((s*.092,.045,ZP+.012)),Vector((s*.098,-.035,ZP-.020)),Vector((s*.112,-.12,ZP-.110)),Vector((s*.130,-.12,ZP-.200)),Vector((s*.158,-.05,ZC+.085)),Vector((s*.140,YB,ZC+.075))]; Q=alca(P,.021,"lona2",.0085,"alca"); alca(P,.0060,"faixa",.0105,"alca"); QS[s]=Q
q0,q1=QS[1][27],QS[-1][27]; fio([q0-FR*.006,(q0+q1)/2-FR*.030,q1-FR*.006],.0062,"lona2",16,"alca",8); placa("fivela",[(-.020,-.012),(.020,-.012),(.020,.012),(-.020,.012)],.010,"plastico",base((q0+q1)/2-FR*.026,-FR,(1,0,0)),.003)
