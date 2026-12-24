# O cinturao: tira de couro larga e cinco placas de ouro velho, amassadas. Roda dentro de duro.py.
# Tudo e desenhado reto (u ao longo da cintura, v para cima, w para fora) e depois dobrado em volta dela.
ZB=ZC-.020; NIV=(-.10,-.05,0,.05,.10); base_a=[am]; RB=[cintura(ZB+v,CY,base_a,n=144,alt=.012) for v in NIV]
for _ in range(2): RB=[[(RB[max(0,i-1)][k]+2*RB[i][k]+RB[min(4,i+1)][k])/4 for k in range(144)] for i in range(5)]
ARC=[0]; pt0=lambda i:na_cintura(RB[2],CY,0,i*2.5,.010)
for i in range(1,145): ARC.append(ARC[-1]+(pt0(i)-pt0(i-1)).length)
TOT=ARC[-1]
def ang_(u):
    u%=TOT; lo,hi=0,144
    while hi-lo>1: m=(lo+hi)//2; lo,hi=(m,hi) if ARC[m]<=u else (lo,m)
    return 2.5*(lo+(u-ARC[lo])/(ARC[hi]-ARC[lo]))
def W(u,v,w,reto=0):
    """reto: quanto a placa ignora a curva de cima a baixo (chapa dura)."""
    g=ang_(u); t=max(0,min(3.999,(v+.10)/.05)); i=int(t); f=t-i; r=lambda R:(na_cintura(R,CY,0,g,0)-Vector((0,CY,0))).length; R_=r(RB[i])*(1-f)+r(RB[i+1])*f; R0=max(r(RB[1]),r(RB[2]),r(RB[3])); R_=R_*(1-reto)+R0*reto; a=math.radians(g); return Vector((0,CY,ZB+v))+Vector((math.sin(a),-math.cos(a),0))*(R_+w)
def dobra_(o,reto=0,du=0,dv=0):
    for v in o.data.vertices: v.co=W(v.co.x+du,v.co.y+dv,v.co.z,reto)
    o.data.update(); return o
def limpa_n(o): bm=bmesh.new(); bm.from_mesh(o.data); bmesh.ops.recalc_face_normals(bm,faces=bm.faces); bm.to_mesh(o.data); bm.free(); return o
def chapa(P,w0,esp,mat,bev=.003,pico=0,mult=6,nome="placa",aneis=8,amassa=.0008,vazio=0):
    """Chapa de contorno P: quina arredondada e miolo em aneis, para poder dobrar. vazio: fracao do meio que afunda."""
    L=[Vector((*p,0)) for p in P]; Q=[]
    for a,b in zip(L,L[1:]+L[:1]): Q+=[a.lerp(b,k/mult) for k in range(mult)]
    m=Vector((sum(p.x for p in Q)/len(Q),sum(p.y for p in Q)/len(Q),0)); tam=max((q-m).length for q in Q); A=[]
    ent=[(1,w0),(1,w0+esp-bev),(1-bev*.35/tam,w0+esp-bev*.35),(1-bev/tam,w0+esp)]
    for k in range(1,aneis+1): s=(1-bev/tam)*(1-k/aneis); ent.append((max(s,.002),w0+esp+pico*k/aneis-(vazio if s<.86 else 0)))
    for s,h in ent: A.append([Vector((m.x+(q.x-m.x)*s,m.y+(q.y-m.y)*s,h+amassa*noise.noise(Vector((q.x*s*30+w0*99,q.y*s*30,mult))))) for q in Q])
    return loft(nome,A,mat)
def redondo(P,r=.3,voltas_=2):
    for _ in range(voltas_): P=[p for a,b in zip(P,P[1:]+P[:1]) for p in((a[0]*(1-r)+b[0]*r,a[1]*(1-r)+b[1]*r),(a[0]*r+b[0]*(1-r),a[1]*r+b[1]*(1-r)))]
    return P
def cordao_(P,w,r,mat,nome="rebordo",n=140): L=[Vector((*p,w)) for p in P]; L=reparte(L,n); return corda(L+[L[0]],r,mat,passo=.004,volta=.016,nome=nome)
# Tira de couro com costura dupla; atras e mais estreita e fecha com botoes.
A=[]
for i in range(181):
    u=TOT*(i%180)/180; at=suave(.30,.42,min(u,TOT-u)/TOT); h=.054-.012*at+.0012*math.sin(i*1.7); A.append([W(u,-h*.96,-.012),W(u,-h,.002),W(u,-h*.97,.0062),W(u,-h*.5,.0074+.0008*math.sin(i*.9)),W(u,0,.0078),W(u,h*.5,.0074+.0008*math.sin(i*1.1+1)),W(u,h*.97,.0062),W(u,h,.002),W(u,h*.96,-.012)])
loft("tira_couro",A,"couro",fecha=False)
for s in(1,-1):
    for f in(.84,):
        for i in range(120):
            u0=TOT*(i+.12)/120; u1=TOT*(i+.72)/120; h=lambda u:.054-.012*suave(.30,.42,min(u,TOT-u)/TOT); fio([W(u0,s*h(u0)*f,.0076),W(u1,s*h(u1)*f,.0076)],.0013,"costura",1,"costura",5)
for k in range(3):
    for s in(1,-1): dobra_(torno([(.0001,.012),(.0060,.0112),(.0082,.0085),(.0085,.006)],"ferro",Matrix.Translation((TOT/2+(k-1)*.030,s*.018,0)),16,"botao"))
def esp2(P): return P+[(-x,y) for x,y in reversed(P) if abs(x)>1e-6]
# Placa do meio: escudo com asas, coroa em cima, estrela no centro.
PL=esp2([(0,.112),(.040,.098),(.062,.078),(.112,.092),(.150,.066),(.146,.030),(.168,.0),(.146,-.030),(.142,-.062),(.100,-.076),(.056,-.088),(0,-.108)]); PL=redondo(PL,.25,2); esc=lambda P,k:[(x*k,y*k) for x,y in P]
dobra_(chapa(PL,.006,.0100,"ouro",.004,mult=3,aneis=12),.8); dobra_(cordao_(esc(PL,.93),.0168,.0034,"ouro2"),.8)
dobra_(chapa(esc(PL,.80),.0150,.0022,"esmalte",.001,mult=3,aneis=12,nome="esmalte",amassa=.0004),.8)
circ=lambda r,n=40,cx=0,cy=0,k=1:[(cx+r*math.sin(math.tau*i/n),cy+r*k*math.cos(math.tau*i/n)) for i in range(n)]
dobra_(chapa(circ(.060),.0165,.0052,"ouro",.0022,mult=2),.8); dobra_(cordao_(circ(.056),.0225,.0026,"ouro2",n=90),.8); dobra_(chapa(circ(.050),.0200,.0022,"esmalte",.0008,mult=2,nome="esmalte"),.8)
dobra_(chapa(estrela(0,-.002,.049,.40),.0205,.0050,"ouro",.0014,pico=.0085,mult=8),.8)
# Raios finos no esmalte, em volta do disco.
for k in range(28):
    a=math.tau*(k+.5)/28; c_,s_=math.sin(a),math.cos(a); L=min(1/max(abs(c_)/.108,1e-6),1/max(abs(s_)/.070,1e-6)); 
    if L>.066: dobra_(limpa_n(fio([Vector((c_*.064,s_*.064,.0172)),Vector((c_*L*.93,s_*L*.93,.0172))],lambda t:.0022*(1-.7*t),"ouro",8,"raio",6)),.8)
# Louros dos dois lados.
for s in(1,-1):
    for k in range(7):
        t=k/6; a=math.radians(-62+112*t); cx,cy=s*(.092+.014*math.cos(a)),.050*math.sin(a)-.002; g=math.atan2(math.cos(a),-math.sin(a)*s*.25)
        for l in(1,-1): g2=(math.pi/2-(a*.8+l*.55))*1; dx,dy=s*math.cos(math.pi/2-g2+0)*1,math.sin(math.pi/2-g2); F=[(cx+dx*q*.022+(-dy)*b*.0062*s,cy+dy*q*.022+dx*b*.0062*s) for q,b in((0,0),(.3,.8),(.65,.9),(1,0),(.65,-.9),(.3,-.8))]; dobra_(limpa_n(chapa(F,.0166,.0030,"ouro",.001,pico=.0018,mult=3,aneis=3,nome="folha",amassa=0)),.8)
# Coroa em cima da placa.
CO_=[(-.040,.076),(-.050,.112),(-.028,.097),(-.018,.124),(0,.100),(.018,.124),(.028,.097),(.050,.112),(.040,.076)]; dobra_(chapa(CO_,.0150,.0072,"ouro",.002,pico=.002,mult=5),.8)
for x,y in((-.050,.113),(-.018,.125),(.018,.125),(.050,.113)): dobra_(torno([(.0001,.0270),(.0045,.0258),(.0062,.0215),(.0045,.0170),(.0001,.0158)],"ouro",Matrix.Translation((x,y,0)),14,"botao"),.8)
for x in(-.022,0,.022): dobra_(torno([(.0001,.0275),(.0042,.0258),(.0052,.0222),(.0052,.020)],"aceso",Matrix.Translation((x,.086,0)),14,"joia"),.8)
# Faixa com o nome.
FX=esp2([(0,-.064),(.060,-.058),(.104,-.046),(.114,-.060),(.104,-.076),(.060,-.088),(0,-.095)]); dobra_(chapa(FX,.0170,.0052,"ouro",.0016,mult=5,aneis=6),.8)
tx=bpy.data.curves.new("letra",'FONT'); tx.body="CAMPEÃ"; tx.size=.040; tx.align_x='CENTER'; tx.align_y='CENTER'; tx.extrude=.0016; tx.offset=.0016; tx.space_character=1.18; to=bpy.data.objects.new("letra",tx); sc.collection.objects.link(to); bpy.context.view_layer.update(); ativo(to); bpy.ops.object.convert(target='MESH'); to=bpy.context.view_layer.objects.active; pinta(to,["couro"]); mod(to,'REMESH',mode='SHARP',octree_depth=7) if 0 else None
bm=bmesh.new(); bm.from_mesh(to.data); bmesh.ops.triangulate(bm,faces=bm.faces); bmesh.ops.subdivide_edges(bm,edges=[x for x in bm.edges if x.calc_length()>.008],cuts=2); bm.to_mesh(to.data); bm.free()
for v in to.data.vertices: v.co=Vector((v.co.x*1.05,v.co.y-.0790+.010*(v.co.x/.10)**2,v.co.z+.0230))
dobra_(to,.8)
# Pedras dos lados: uma ainda brilha, a outra caiu.
for s in(1,-1):
    dobra_(torno([(.0135,.0165),(.0140,.0205),(.0115,.0215),(.0100,.0185)],"ouro",Matrix.Translation((s*.134,.002,0)),22,"joia"),.8)
    dobra_(torno([(.0001,.0240),(.0060,.0228),(.0098,.0185),(.0100,.0170)] if s>0 else [(.0001,.0168),(.0100,.0168),(.0101,.0166)],"aceso" if s>0 else "couro",Matrix.Translation((s*.134,.002,0)),18,"joia"),.8)
# Placas de lado, duas de cada, com estrela e rebites.
for s in(1,-1):
    for k,(u,l,h) in enumerate(((.226,.046,.066),(.336,.040,.058))):
        RT=redondo([(-l,-h*.72),(-l*.70,-h),(l*.70,-h),(l,-h*.72),(l,h*.72),(l*.70,h),(-l*.70,h),(-l,h*.72)],.25,1); X=s*u; g=(.02,-.05,.07,-.03)[k*2+(s<0)]
        gira=lambda P:[(X+x*math.cos(g)-y*math.sin(g),x*math.sin(g)+y*math.cos(g)) for x,y in P]
        dobra_(chapa(gira(RT),.006,.0075,"ouro",.003,mult=4,amassa=.0016),.7); dobra_(cordao_(gira(esc(RT,.90)),.0140,.0026,"ouro2",n=90),.7); dobra_(chapa(gira(esc(RT,.76)),.0128,.0020,"esmalte",.0008,mult=4,nome="esmalte"),.7); dobra_(chapa(gira(estrela(0,0,l*.66,.42)),.0142,.0040,"ouro",.001,pico=.005,mult=6),.7)
        for x,y in((-l*.62,-h*.84),(l*.62,-h*.84),(-l*.62,h*.84),(l*.62,h*.84)): p=gira([(x,y)])[0]; dobra_(torno([(.0001,.0185),(.0034,.0175),(.0046,.0135)],"ferro",Matrix.Translation((*p,0)),12,"botao"),.7)
