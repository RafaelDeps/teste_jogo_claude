# Capacete riscado, oculos de neve na testa e dois tufos de cachos. Roda dentro de duro.py.
C0=Vector((0,-.052,1.672)); RX,RY,RZ=.1010,.1250,.1290
def rim(a):
    """Altura (angulo) da beira do capacete em cada lado: aberta na testa, desce atras da orelha."""
    f=(1-math.cos(a))/2; return math.radians(24-29*suave(.18,.62,f)-9*suave(.62,1,f))      # a=0 e a frente
def casca(a,el,mais=0.0): r=math.cos(el); return MC@(C0+Vector((math.sin(a)*r*(RX+mais),-math.cos(a)*r*(RY+mais),math.sin(el)*(RZ+mais))))
NA,NE=84,22; A=[[casca(math.tau*i/NA,(lambda e0:e0+(math.pi/2-e0)*j/NE*.995)(rim(math.tau*i/NA)),.0035*math.sin(math.pi*min(1,j/NE*1.6))) for i in range(NA)] for j in range(NE+1)]
cap=loft("capacete",A,"capacete",tampa=False); bm=bmesh.new(); bm.from_mesh(cap.data); bmesh.ops.holes_fill(bm,edges=[e for e in bm.edges if e.is_boundary and e.calc_length()<.004],sides=0)
for sx in(1,-1): risca(bm,hc(sx*.021,0,1.7),(RC@Vector((1,0,0))).normalized(),lambda c:True)
bm.to_mesh(cap.data); bm.free(); pinta(cap,["capacete","patim2","almofada"]); mc_=[1 if abs((IC@p.center).x)<.021 else 0 for p in cap.data.polygons]
for p,m in zip(cap.data.polygons,mc_): p.material_index=m; p.use_smooth=True
bm=bmesh.new(); bm.from_mesh(cap.data); bmesh.ops.recalc_face_normals(bm,faces=bm.faces); cc_=MC@C0
if sum((f.calc_center_median()-cc_).dot(f.normal) for f in bm.faces)<0: bmesh.ops.reverse_faces(bm,faces=bm.faces)
bm.to_mesh(cap.data); bm.free(); mod(cap,'SOLIDIFY',thickness=.0125*EC,offset=-1,material_offset=2,material_offset_rim=0)
for p in cap.data.polygons: p.use_smooth=True; p.material_index=min(2,p.material_index)
acap=arvore(cap); B=[casca(math.tau*i/90,rim(math.tau*i/90),.001) for i in range(91)]; fio(B,.0058,"plastico",200,"beira",8)
# Respiros: rasgos escuros de cada lado, e adesivos.
def no_cap(pts,az,el,mat,alto,nome,giro=0,an=3):
    c=casca(az,el,.0); d=(cc_-c).normalized(); X=UP.cross(-d).normalized(); Y=(-d).cross(X); g=math.radians(giro); estampa([(x*math.cos(g)-y*math.sin(g),x*math.sin(g)+y*math.cos(g)) for x,y in pts],acap,d,X,Y,c,mat,alto,nome=nome,aneis=an,longe=.08)
rasgo=[(-.026,-.004),(-.018,-.0075),(.018,-.0075),(.026,-.002),(.018,.0060),(-.018,.0060)]
for s in(1,-1):
    for az,el,g in((48,46,-12),(92,47,0),(136,44,12)): no_cap(rasgo,math.radians(s*az),math.radians(el),"plastico",.0010,"respiro",s*g)
no_cap(marca(.021),math.radians(100),math.radians(20),"adesivo2",.0009,"marca",0); no_cap([(-.016,-.011),(.016,-.011),(.016,.011),(-.016,.011)],math.radians(-104),math.radians(18),"adesivo3",.0008,"marca",9); no_cap(marca(.0085),math.radians(-104),math.radians(18),"tinta",.0014,"marca",9); no_cap([(.011*math.cos(math.tau*k/14),.011*math.sin(math.tau*k/14)) for k in range(14)],math.radians(66),math.radians(24),"adesivo3",.0008,"marca"); no_cap(marca(.030,.5),math.radians(180),math.radians(16),"faixa",.0009,"marca")
# Tiras do queixo soltas e o feixe.
for s in(1,-1):
    e=casca(math.radians(s*74),rim(math.radians(s*74)),-.006); P=[e,hc(s*.0835,-.030,1.612),hc(s*.0700,-.046,1.560),hc(s*.0300,-.070,1.521),hc(0,-.074,1.512)]; fita([p for p in P],Fora(pele,pele),.0058*EC,"plastico",.0030,longe=.10,afina=False,nome="jugular",lados=5)
h=pele.find_nearest(hc(-.030,-.070,1.520)); placa("jugular",[(-.011,-.0075),(.011,-.0075),(.011,.0075),(-.011,.0075)],.006,"adesivo",base(h[0]+h[1]*.003,h[1],(1,0,0)),.002)
# ---------- oculos levantado sobre o capacete
def so(u,v,mais): return casca(math.radians(u*47),math.radians(34)+v*math.radians(11.5)*(1-.10*abs(u)),mais)
def cont(k,mais,n=64):
    r=[]
    for i in range(n):
        a=math.tau*i/n; u=math.copysign(abs(math.cos(a))**.55,math.cos(a))*k; v=math.copysign(abs(math.sin(a))**.62,math.sin(a))*k; v-=(.30*math.exp(-(u/.16)**2)) if v<0 else 0; r.append(so(u,v,mais))
    return r
loft("oculos",[cont(1.10,.001),cont(1.13,.010),cont(1.10,.021),cont(1.02,.0245),cont(.95,.0225),cont(.93,.018)],"patim2"); le=loft("lente",[cont(.95,.0195),cont(.80,.0235),cont(.55,.0265),cont(.28,.0280),[so(0,0,.0284)]*64],"lente")
C1,C2,C3,C4=(linear(h) for h in("#ff5a1c","#ffc02a","#b4ff24","#17b7a6"))
def cor_l(v):
    b=IC@v.co; t=.5+(b.z-1.744)/.060+.9*b.x; r=mistura(C1,C2,suave(0,.35,t)) if t<.35 else mistura(mistura(C2,C3,suave(.35,.62,t)),C4,suave(.70,1.05,t)); return mistura(r,(1,1,1),.75*suave(.0060,.0025,abs(b.x*.8+(b.z-1.744)+.020))+.5*suave(.0028,.0010,abs(b.x*.8+(b.z-1.744)+.033)))
colore(le,cor_l)
A=[casca(math.radians(52+256*i/50),math.radians(34-10*math.sin(math.pi*i/50)),.0) for i in range(51)]; fita(A,acap,.0125,"faixa",.0032,longe=.05,afina=False,nome="elastico",lados=7); fita(A,acap,.0045,"plastico",.0046,longe=.05,afina=False,nome="elastico",lados=5)
# ---------- cachos: dois tufos baixos, pontas de cor, e uns fios soltos na testa
ESC,CLA,PON,PON2=linear("#140d18"),linear("#4a3140"),linear("#b4ff24"),linear("#5f9a12")
def tufo(s):
    c=hc(s*.100,.040,1.600); b=bmesh.new(); bmesh.ops.create_icosphere(b,subdivisions=6,radius=1); ax=(RC@Vector((s*.75,.45,-.50))).normalized(); INF=[]
    for v in b.verts:
        n=v.co.normalized(); t=n.dot(ax); d_,_=noise.voronoi(n*3.1+Vector((s*3,1.3,.4))); k=max(0,1-d_[0]*1.30); esp=.5+.5*math.sin(d_[0]*17+noise.noise(n*2+Vector((s,0,0)))*3); r=.060*(1+.10*t)*(1+.12*noise.noise(n*1.7+Vector((s*5,0,0))))*(.84+.30*k+.035*esp); v.co=c+n*r*EC*Vector((1,1,1)).length/1.732; INF.append((k,esp,t))
    b.verts.index_update(); o=obj("cabelo",[v.co.copy() for v in b.verts],[[v.index for v in f.verts] for f in b.faces],"cabelo"); b.free()
    colore(o,lambda v:(lambda k,e_,t:mistura(mistura(ESC,CLA,(.25+.75*k)*e_*.9),mistura(PON2,PON,.3+.7*k*e_),suave(.35,.75,t+.20*k)))(*INF[v.index])); return o
def cacho(p0,ax,comp,raio,voltas_,gr,cor_p):
    ax=ax.normalized(); X=ax.orthogonal().normalized(); Y=ax.cross(X); n=int(voltas_*13); P=[p0+ax*comp*i/n+(X*math.cos(math.tau*voltas_*i/n)+Y*math.sin(math.tau*voltas_*i/n))*raio*suave(0,.25,i/n)*(1-.45*suave(.6,1,i/n)) for i in range(n+1)]; A=[]
    for i,p in enumerate(P): t=i/n; T_=(P[min(n,i+1)]-P[max(0,i-1)]).normalized(); w=gr*(.55+.45*suave(0,.2,t))*(1-.8*suave(.82,1,t)); A.append(anel(base(p,T_,(.2,.3,1)),w*1.35,w*.8,8))
    o=loft("cabelo",A,"cabelo",tampa=True); colore(o,lambda v:mistura(mistura(ESC,CLA,.5+.5*math.sin(v.index%8*1.2)),PON,cor_p*suave(.55,.85,(v.index//8)/n))); return o
rh=random.Random(4)
for s in(1,-1):
    tufo(s); torno([(.018,-.007),(.0225,-.004),(.0225,.004),(.018,.007)],"adesivo",base(hc(s*.084,.022,1.616),(RC@Vector((s*.8,.5,-.3))).normalized()),18,"liga")
    for k in range(9): a=rh.uniform(-1,1); c=hc(s*(.108+.020*rh.random()),.040+.045*a,1.582+.045*rh.uniform(-1,1)); cacho(c,RC@Vector((s*(.8+.4*rh.random()),.5*a+.3,-.9+.7*rh.random())),rh.uniform(.030,.055)*EC,.0085*EC,rh.uniform(1.6,2.4),.0042*EC,1)
for x,z,comp,dx in((-.050,1.728,.052,-.5),(-.031,1.733,.040,-.25),(.040,1.731,.046,.4),(.058,1.722,.060,.6),(.022,1.735,.030,.15)): cacho(hc(x,-.163+.030*(abs(x)/.055)**2,z+.002),RC@Vector((dx*.5,-.28,-1)),comp*EC,.0065*EC,2.2,.0036*EC,1)
