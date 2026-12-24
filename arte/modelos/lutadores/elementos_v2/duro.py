"""Etapa final: veste os panos e faz bordado, faixa, cordas, cabaca, medalhao, marcas, pe de pedra, chinelo e pelos. Grava pronto.blend."""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[A_,A_+"/../oficina"]
from desenho import *
from pelos import pelos
bpy.ops.wm.open_mainfile(filepath=A_+"/heroi.blend"); sc=bpy.context.scene; O=bpy.data.objects; corpo=O["corpo"]
cores({"manto":"#ac5029","forro":"#7a3a1c","azul":"#44698a","ouro":"#d9a645","creme":"#dcbd85","calca":"#6b6157","faixa":"#cbb48e","faixa2":"#b8a27c","corda":"#a5834f","palha":"#c09a56","pedra":"#8a8a86","cabaca":"#c08a3e","rolha":"#7d5a38","metal":"#a39a86","cera":"#8c2f22","marca":"#7c2f22","costura":"#4a2413","pele":"#d29a78","olho":"#ffffff","cabelo":"#4a3121"})
traz(A_+"/","calca","manto","saia"); ma,sa,cl=O["manto"],O["saia"],O["calca"]; ossos={b.name:(b.head_local.copy(),b.tail_local.copy()) for b in O["esqueleto"].data.bones}; dono_={g.index:g.name for g in corpo.vertex_groups}
bpy.context.view_layer.update(); pele=arvore(corpo); CY=-.012
def beira(z): return .062+(z-1.575)*(.292/.41)
# ---------- chinelo levanta o pe esquerdo
for v in corpo.data.vertices:
    if v.co.x>0: v.co.z+=.0145*suave(.13,.05,v.co.z)
corpo.data.update(); pele=arvore(corpo)
# ---------- dobras de uso na calca
bm=bmesh.new(); bm.from_mesh(cl.data); bmesh.ops.subdivide_edges(bm,edges=bm.edges,cuts=1,use_grid_fill=True,smooth=1); bm.normal_update()
for v in bm.verts:
    c=v.co; s=1 if c.x>0 else -1; x=c.x*s; o_=2.2*noise.noise(Vector((c.x*5,c.y*5,c.z*4)))
    a=math.sin(c.z*105+x*20+o_)*.0062*math.exp(-((c.z-.60)/.06)**2)*(1 if c.y>0 else .5)+.0050*math.exp(-((c.z-.97)/.06)**2)*suave(.18,.03,x)*math.sin(c.z*85-x*75+o_)+.0055*math.exp(-((c.z-.78)/.14)**2)*math.sin(c.z*30+x*38*(1 if c.y<0 else -1)+o_*1.8)+.0060*math.exp(-((c.z-.455)/.045)**2)*math.sin(math.atan2(c.y-.02,x-.17)*9+o_*2)
    v.co+=v.normal*a
bm.to_mesh(cl.data); bm.free()
Lm=bordas(ma); ABRE=[v.co.copy() for v in sa.data.vertices[:47]]; am,asa=Fora(arvore(ma),pele),Fora(arvore(sa),pele)
grossura(ma,["manto","forro"],.0045); sem_forro(ma); grossura(sa,["manto","forro"],.005); acl0=arvore(cl); grossura(cl,["calca"],.004,sub=1); acl=arvore(cl)
# ---------- borda azul: na diagonal, na manga e na abertura da saia
diag=max(Lm,key=lambda l:max(c.z for c in l)); resto=[l for l in Lm if l is not diag]; manga=max(resto,key=lambda l:max(c.x for c in l)); print("LACOS",[(len(l),round(max(c.x for c in l),2),round(max(c.z for c in l),2)) for l in Lm])
def dentro_m(p,B): return B.dot(Vector((1,0,-.71)))>0
EB=(ossos['braco.L'][1]-ossos['braco.L'][0]).normalized()
def dentro_b(p,B): return B.dot(EB)<0
D=reparte(diag,220); debrum(D,am,dentro_m,.030,"azul",.0042); debrum(reparte(manga,110),am,dentro_b,.024,"azul",.0042)
def fio_n(l,arv,off,larg,mat,lado):
    """Fio fino paralelo a borda."""
    n=len(l); P=[]
    for i,p in enumerate(l):
        T=(l[(i+1)%n]-l[i-1]).normalized(); N=am.find_nearest(p)[1]; B=T.cross(N).normalized(); B=B if lado(p,B) else -B; q=am.find_nearest(p+B*off); P.append(q[0])
    for _ in range(3): P=[(P[i-1]+2*P[i]+P[(i+1)%n])/4 for i in range(n)]
    return fita(P+[P[0]],am,larg,mat,.0030,afina=False,n=n,lados=5)
fio_n(D,am,.037,.0024,"ouro",dentro_m); fio_n(reparte(manga,110),am,.031,.0022,"ouro",dentro_b)
# Abertura da saia, no lado direito da frente: barra azul de cima a baixo.
P=reparte([c for c in ABRE if c.z<1.085],24,False); debrum(P,asa,lambda p,B:B.x>0,.030,"azul",.0040,fecha=False,alisa=6)
# ---------- bordado das costas: o heroi que ele devia ter sido, cortado pela borda do manto
XC=.034
def P_(x,z): h=am.ray_cast(Vector((XC+x,.6,z)),TR,.7); return h[0]
def traco(pts,larg,mat="ouro",alto=.0016,**k):
    """Desenho visto de tras: x positivo cai para a esquerda de quem olha. Fora do pano, o fio some."""
    c=curva([Vector((*p,0)) for p in pts],max(8,int(sum((Vector(a)-Vector(b)).length for a,b in zip(pts,pts[1:]))/.007))) if len(pts)>2 else [Vector((*pts[0],0)).lerp(Vector((*pts[1],0)),i/10) for i in range(11)]
    lote=[]
    for p in c+[None]:
        q=None if p is None or XC+p.x<beira(p.y)+.034 else P_(p.x,p.y)
        if q is None or q.y<.01:
            if len(lote)>2: fita(lote,am,larg,mat,alto,n=len(lote)-1,**k)
            lote=[]
        else: lote.append(q)
def cheio(poly,ang,mat,passo=.0046,larg=.0026,alto=.0011):
    """Preenche a figura com pontos de linha paralelos, como bordado de verdade."""
    a=math.radians(ang); u=Vector((math.cos(a),math.sin(a))); w=Vector((-u.y,u.x)); Q=[(Vector(p).dot(u),Vector(p).dot(w)) for p in poly]; lo,hi=min(q[1] for q in Q),max(q[1] for q in Q); t=lo+passo/2
    while t<hi:
        X=[]
        for (x0,y0),(x1,y1) in zip(Q,Q[1:]+Q[:1]):
            if (y0<=t)!=(y1<=t): X.append(x0+(x1-x0)*(t-y0)/(y1-y0))
        X.sort()
        for s,e in zip(X[::2],X[1::2]):
            if e-s>.006 and rnd.random()>.06: traco([tuple(u*(s+.001*rnd.random())+w*t),tuple(u*(e-.002*rnd.random())+w*t)],larg*rnd.uniform(.8,1.05),mat,alto,lados=3)
        t+=passo
el=lambda x,z,rx,rz,n=18,a0=0,a1=360:[(x+rx*math.cos(math.radians(a0+(a1-a0)*i/n)),z+rz*math.sin(math.radians(a0+(a1-a0)*i/n))) for i in range(n+1)]
# Sol atras da cabeca.
traco(el(0,1.492,.060,.060,28),.0036); traco(el(0,1.492,.069,.069,28),.0016)
for k in range(18):
    a=math.tau*k/18; r1=.106 if k%2 else .088; w=.095
    traco([(.074*math.cos(a-w),1.492+.074*math.sin(a-w)),(r1*math.cos(a),1.492+r1*math.sin(a)),(.074*math.cos(a+w),1.492+.074*math.sin(a+w))],.0020)
# Capa ao vento.
capa=[(.052,1.440),(.092,1.412),(.132,1.350),(.158,1.280),(.166,1.222),(.140,1.240),(.122,1.200),(.098,1.236),(.070,1.212),(.040,1.330)]; cheio(capa,118,"azul",.0050,.0027); traco(capa+[capa[0]],.0024); traco([(.070,1.415),(.104,1.330),(.122,1.215)],.0018); traco([(.058,1.400),(.078,1.310),(.084,1.235)],.0018)
# Pernas afastadas, saiote de tiras, peitoral, bracos e cabeca erguida.
for s_ in(1,-1):
    perna=[(.004*s_,1.292),(.044*s_,1.292),(.058*s_,1.240),(.066*s_,1.176),(.034*s_,1.176),(.028*s_,1.238)]; cheio(perna,0,"creme"); traco(perna+[perna[0]],.0022); traco([(.034*s_,1.222),(.062*s_,1.224)],.0030); traco([(.036*s_,1.190),(.066*s_,1.190)],.0040)
sai=[(-.032,1.338),(.032,1.338),(.060,1.276),(-.060,1.276)]; cheio(sai,88,"ouro"); traco(sai+[sai[0]],.0024,"creme"); [traco([(x*.55,1.334),(x,1.278)],.0018,"costura") for x in(-.036,-.013,.013,.036)]
tor=[(-.070,1.446),(-.030,1.456),(.030,1.456),(.070,1.446),(.056,1.390),(.032,1.340),(-.032,1.340),(-.056,1.390)]; cheio(tor,20,"ouro"); traco(tor+[tor[0]],.0026,"creme"); traco([(-.050,1.412),(-.016,1.400),(0,1.412),(.016,1.400),(.050,1.412)],.0024,"creme"); traco([(0,1.408),(0,1.350)],.0018,"creme"); traco([(-.034,1.339),(.034,1.339)],.0050,"creme")
br=[(.060,1.448),(.074,1.420),(.106,1.400),(.118,1.412),(.136,1.462),(.120,1.468),(.102,1.430),(.078,1.448)]; cheio(br,60,"creme"); traco(br+[br[0]],.0022); traco([(.122,1.436),(.108,1.442)],.0036)
traco([(.129,1.476),(.112,1.496),(.119,1.520),(.130,1.540),(.135,1.517),(.149,1.503),(.143,1.482),(.129,1.476)],.0028); traco([(.129,1.482),(.126,1.500),(.132,1.518)],.0024,"creme")
br2=[(-.060,1.448),(-.074,1.420),(-.108,1.452),(-.130,1.510),(-.114,1.514),(-.096,1.472),(-.076,1.452)]; cheio(br2,60,"creme"); traco(br2+[br2[0]],.0022)
cab=el(0,1.490,.023,.029,18); cheio(cab[:-1],0,"creme"); traco(cab,.0024); traco([(.003,1.497),(.015,1.500)],.0024,"costura"); traco([(.004,1.478),(.012,1.479)],.0018,"costura"); traco([(-.022,1.503),(0,1.512),(.022,1.503)],.0050); traco([(.022,1.503),(.030,1.482),(.028,1.462)],.0044)
# Chao de ondas e chamas, com as pontas gastas.
traco([(-.20+.018*i,1.166+.0045*(i%2)) for i in range(23)],.0020,"azul"); 
# ---------- costuras
for s in(1,-1):
    for y in(-1,1): fita([acl.ray_cast(Vector((s*x,y,z)),Vector((0,-y,0)),2)[0] or Vector((s*x,0,z)) for x,z in((.205,.96),(.215,.80),(.222,.66),(.214,.52))],Fora(acl0,pele),.0012,"costura",.0008,afina=False,longe=.05)
Pj=[(-.235,.700),(-.125,.712),(-.118,.560),(-.225,.548)]; Pj3=[acl0.ray_cast(Vector((x,-1,z)),FR,2)[0] for x,z in Pj]
for a,b in zip(Pj3,Pj3[1:]+Pj3[:1]):
    if a and b:
        fita([a.lerp(b,t) for t in(0,.2,.4,.6,.8,1)],Fora(acl0,pele),.0016,"costura",.0010,treme=.003,afina=False,longe=.05); m_=8
        for k in range(m_): q=a.lerp(b,(k+.5)/m_); d=(b-a).normalized().cross(Vector((0,-1,0))); fita([q-d*.007,q+d*.007],Fora(acl0,pele),.0013,"creme",.0014,longe=.05,n=3)
# ---------- faixa da cintura: quatro voltas tortas e amassadas
base_=[am,asa,acl]
def volta_(z,alt,g0,incl,folga,mat,pregas=2.6):
    R=cintura(z,CY,base_,alt=alt*.8); n=len(R); A=[]
    for i in range(n+1):
        a=math.tau*(i%n)/n; g=360*(i%n)/n; dz=incl*math.sin(a+g0); L=[]
        for k in range(13):
            u=k/12*2-1; am_=(.0035*math.sin(u*math.pi*pregas+1.6*math.sin(a*2+g0)+g0)+.0016*math.sin(a*11+u*4+g0))*(1-u**4); L.append(na_cintura(R,CY,z+dz+u*alt*(1+.10*math.sin(a*3+g0)),g,folga+(.0065*(1-u**6) if 0<k<12 else -.006)+am_))
        A.append([na_cintura(R,CY,z+dz-alt*.8,g,-.045)]+L+[na_cintura(R,CY,z+dz+alt*.8,g,-.045)])
    o=loft("faixa",A,mat,fecha=False)
    if mat=="faixa": colore(o,lambda v:FX)
    return o
FX=linear("#cbb48e"); volta_(1.100,.036,.6,.007,.004,"faixa"); volta_(1.140,.032,2.4,.010,.007,"faixa2",2.1); volta_(1.078,.026,4.0,-.009,.009,"faixa2",1.8); volta_(1.116,.028,5.2,.014,.012,"faixa",2.2)
af=juncao=None
def junta_arv(*os_):
    vs=[];ps=[]
    for o in os_: b=len(vs); vs+=[v.co.copy() for v in o.data.vertices]; ps+=[tuple(i+b for i in p.vertices) for p in o.data.polygons]
    return BVHTree.FromPolygons(vs,ps)
fx=[o for o in O if o.type=='MESH' and o.name.startswith("faixa")]; af=junta_arv(*fx)
# Corda: duas voltas cruzadas, no na frente a direita e pontas penduradas.
Rf=cintura(1.112,CY,[af],alt=.010); NO=-20
for z,inc,g0 in((1.124,.010,0),(1.098,.012,2.8)): corda([na_cintura(Rf,CY,z+inc*math.sin(math.radians(g)+g0)*(1-suave(20,0,abs((g-NO+180)%360-180))),g,.0045) for g in range(NO,NO+361,8)],.0082,"corda")
pn=na_cintura(Rf,CY,1.110,NO,.018); d=(pn-Vector((0,CY,1.110))).normalized(); t_=Vector((-d.y,d.x,0)); up=Vector((0,0,1))
corda([pn+(t_*(math.sin(a)+2*math.sin(2*a))*.0105+up*(math.cos(a)-2*math.cos(2*a))*.0105+d*(-math.sin(3*a)*.0080+.004)) for a in[math.tau*i/36 for i in range(37)]],.0085,"corda",passo=.003)
def ponta_(p0,L,lado,arvs,r=.0078,ond=.010):
    P=[p0]
    for i in range(1,9):
        z=p0.z-L*i/8; x=p0.x+t_.x*lado*(1-math.exp(-i*.5))+ond*math.sin(i*.9+lado*50); h=None
        for ar in arvs:
            q=ar.ray_cast(Vector((x,-1,z)),FR,2)[0]
            if q and (h is None or q.y<h.y): h=q
        P.append(Vector((x,(h.y if h else p0.y)-r*1.3,z)))
    corda(P,r,"corda"); e=P[-1]
    for k in range(9): a=math.tau*k/9; v=Vector((math.cos(a),math.sin(a),0)); fio([e+v*r*.3+Vector((0,0,.012)),e+v*r*1.15+Vector((0,0,-.002)),e+v*r*(1.1+.5*rnd.random())+Vector((0,0,-.030-.012*rnd.random()))],lambda t:.0030*(1-.6*t),"corda",6)
    A=[]
    for i in range(13): a=math.tau*i/12; A.append(anel(base(e+Vector((math.cos(a)*r*1.05,math.sin(a)*r*1.05,.010)),Vector((-math.sin(a),math.cos(a),0)),(0,0,1)),.0034,.0034,8))
    loft("corda",A,"corda")
ponta_(pn+d*.004-up*.012,.170,.028,[asa,acl]); ponta_(pn+d*.006-up*.010,.110,.052,[asa,acl])
def tira(p0,lado,L,larg,arvs,mat,dirz,g0=0,abre=.25,folga=.006,esp=.0035):
    """Ponta de pano pendurada, com pregas e a barra rasgada."""
    A=[]; n=34; m=11
    for i in range(n+1):
        t=i/n; w=larg*(.55+.45*suave(0,.25,t)+abre*t); li=[]
        for k in range(m):
            u=k/(m-1)*2-1; z=p0.z-L*t*(1-.10*math.sin(k*2.1+g0)*(t>.93)-.05*abs(math.sin(k*3.7+g0))*(t>.93)); x=p0.x+lado*w*u+.012*math.sin(t*3.2+g0)*t; y=None
            for ar in arvs:
                q=ar.ray_cast(Vector((x,-dirz,z)),Vector((0,dirz,0)),2)[0]
                if q and (y is None or (q.y-y)*dirz<0): y=q.y
            y=p0.y if y is None or t<.06 else y; li.append(Vector((x,y-dirz*(folga+.0075*(1+math.sin(u*5.2+g0+t*1.5))*suave(0,.3,t)),z)))
        A.append(li)
    for _ in range(4): A=[[(A[max(0,i-1)][k]+2*A[i][k]+A[min(n,i+1)][k])/4 if 0<i<n else A[i][k] for k in range(m)] for i in range(n+1)]
    o=loft("tira",A,mat,fecha=False); mod(o,'SUBSURF',levels=1); mod(o,'SOLIDIFY',thickness=esp,offset=0); return o
tira(pn-up*.012-d*.034-t_*.052,1,.250,.024,[asa,acl],"faixa2",1,.7,folga=.013); 
pc=na_cintura(Rf,CY,1.095,172,.010); tira(pc,1,.300,.030,[asa,acl,af],"faixa2",-1,2.0); tira(pc+Vector((.045,.002,0)),1,.215,.024,[asa,acl,af],"faixa2",-1,4.4)
A=[anel(base(pc+Vector((.020+.020*math.cos(a),.006,.004+.012*math.sin(a))),Vector((-math.sin(a),0,math.cos(a))),(0,1,0)),.011,.013,12) for a in[math.tau*i/16 for i in range(17)]]; loft("tira",A,"faixa2")
# ---------- cabaca de agua, na cintura do lado esquerdo
pg=na_cintura(Rf,CY,1.055,66,.052); eixo=Vector((.18,-.10,1)).normalized(); G=base(pg-eixo*.105,eixo); pf=[(.004,-.052),(.028,-.050),(.047,-.036),(.057,-.012),(.058,.010),(.050,.032),(.036,.048),(.0255,.058),(.0245,.064),(.031,.074),(.038,.088),(.037,.101),(.028,.112),(.016,.120),(.0125,.128),(.0125,.138),(.0095,.139)]
cb=torno([(r,h+.03) for r,h in pf],"cabaca",G,40,"cabaca",lambda a,h:1+.012*math.sin(a*2+h*20)); mod(cb,'SUBSURF',levels=1)
torno([(.0085,.163),(.0095,.166),(.0118,.176),(.0118,.186),(.0095,.190)],"rolha",G,18,"rolha")
for k in range(3): corda([G@Vector((.0285*math.cos(a),.0285*math.sin(a),.0885+.0062*k+.002*math.sin(a+k))) for a in[math.tau*i/20 for i in range(21)]],.0036,"corda",volta=.014,passo=.004)
corda([G@Vector((-.029,0,.098)),G@Vector((-.040,.004,.128)),na_cintura(Rf,CY,1.105,64,.010),na_cintura(Rf,CY,1.128,62,.006)],.0042,"corda",volta=.016); corda([G@Vector((.010,.027,.098)),G@Vector((-.010,.036,.130)),na_cintura(Rf,CY,1.108,72,.010),na_cintura(Rf,CY,1.130,74,.005)],.0042,"corda",volta=.016)
# Onda azul pintada na barriga da cabaca.
acb=arvore(cb)
for z,w in((.052,.0036),(.040,.0024)): fita([G@Vector((.060*math.cos(a),.060*math.sin(a),z+.006*math.sin(a*6))) for a in[math.tau*i/60 for i in range(61)]],acb,w,"azul",.0008,longe=.05,n=120,afina=False)
# ---------- medalhao do escolhido: ainda lacrado
pm=asa.ray_cast(Vector((.060,-1,.985)),FR,2)[0]; hn=asa.ray_cast(Vector((.060,-1,.985)),FR,2)[1]; hn=hn if hn.y<0 else -hn; MM=base(pm+hn*.006,(hn+Vector((0,-.6,.1))).normalized(),(1,0,0)); 
torno([(.004,-.003),(.029,-.003),(.0305,0),(.0305,.004),(.028,.0062),(.0255,.0055),(.024,.0042),(.004,.0042)],"metal",MM,40,"medalhao")
for k in range(4):
    a=math.tau*k/4+math.pi/4; c=Vector((.0135*math.cos(a),.0135*math.sin(a),.0046)); s=1 if k%2 else -1; tri=[c+Vector((.0062*math.cos(b),.0062*math.sin(b)*s,0)) for b in(math.pi/2,math.pi*7/6,math.pi*11/6)]
    for p,q in zip(tri,tri[1:]+tri[:1]): fio([MM@p,MM@q],.0010,"metal",3,"medalhao",6)
for a in(.5,.5+math.pi/2): u=Vector((math.cos(a),math.sin(a),0)); fio([MM@(u*.032+Vector((0,0,-.004))),MM@(u*.030+Vector((0,0,.0075))),MM@Vector((0,0,.0078)),MM@(u*-.030+Vector((0,0,.0075))),MM@(u*-.032+Vector((0,0,-.004)))],.0016,"corda",16)
torno([(.002,.006),(.0115,.006),(.0128,.0085),(.0112,.0112),(.0085,.0108),(.007,.0122),(.001,.0126)],"cera",MM,22,"cera",lambda a,h:1+.08*math.sin(a*5+1))
for x in(-.010,.012): p0=na_cintura(Rf,CY,1.090,17+x*300,.010); fio([p0,p0+Vector((0,-.006,-.030)),MM@Vector((x*.35,.040,.004)),MM@Vector((0,.031,.002))],.0022,"corda",16)
# ---------- faixas das canelas, da mao direita e do tornozelo de pedra
FC,FE,QU=linear("#cdb893"),linear("#a8916a"),linear("#170e0a")
def tinge(o,f): colore(o,f); return o
arc=junta_arv(corpo,cl)
for l in("L","R"):
    a,b=ossos["canela."+l]; e=(b-a).normalized(); L=(b-a).length
    for k in range(11):
        t=.27+.066*k; o=voltas(arc if t<.45 else pele,a+e*L*t+Vector((0,.018*math.sin(math.pi*min(1,t*1.1)),0)),e,.016*(1 if k%2 else -1),k*1.27,.0185,.0030+.0030*(k%2),"faixa",ate=.16,n=52,max_=2.2); tinge(o,lambda v,k=k:mistura(FC,FE,.5+.5*math.sin(k*2.3)))
    s=1 if l=="L" else -1; h=arc.ray_cast(a+e*L*.31,Vector((s*.8,.55,0)).normalized(),.2)[0]
    for q,(LL,ph) in enumerate(((.115,0),(.075,2.1))):
        A=[]
        for i in range(16):
            t=i/15; c=h+Vector((s*(.006+.012*math.sin(t*3+ph)+.02*q),.008+.018*math.sin(t*2.4+ph),.004-LL*t)); B=Vector((math.cos(.6+t*2+ph),math.sin(.6+t*2+ph)*.7,.1)).normalized(); w=.0125*(1-.30*t); A.append([c+B*w*u for u in(-1,-.4,.4,1)])
        o=loft("faixa",A,"faixa",fecha=False); mod(o,'SOLIDIFY',thickness=.002,offset=0); tinge(o,lambda v:FE)
co,pu=ossos["antebraco.R"]; m_=ossos["mao.R"][1]; r1=(pu-co).normalized(); r2=(m_-pu).normalized(); C2=(pu-co).length; L2=(m_-pu).length
def queima(v):
    """Pano chamuscado: preto perto dos dedos, limpo no antebraco."""
    c=v.co; t=(c-co).dot(r1)/C2; u=(c-pu).dot(r2)/L2; n=noise.noise(c*38)+.5*noise.noise(c*110); return mistura(mistura(FC,FE,.4+.5*noise.noise(c*12)),QU,min(1,.95*suave(-.15,.60,u+.40*n)+.55*suave(.28,.50,n)*suave(.6,1.0,t)))
for k,t in enumerate((.56,.635,.71,.785,.86,.935,1.0)): tinge(voltas(pele,co+r1*C2*t,r1,.013*(1 if k%2 else -1),k*1.3,.0165,.0026+.0012*(k%3),"faixa"),queima)
for k,(t,i_) in enumerate(((.10,.014),(.24,-.014),(.38,.012),(.52,-.010),(.64,.008))): tinge(voltas(pele,pu+r2*L2*t,r2,i_,k*1.7+.6,.0150,.0028+.0013*(k%2),"faixa"),queima)
for y in(.55,-.55): tinge(voltas(pele,pu+r2*L2*.32,r2+Vector((0,y,0)),0,0,.0120,.0064,"faixa"),queima)
cc=corpo.data.color_attributes["Cor"]
for v in corpo.data.vertices:
    if v.co.x<-.30 and v.co.z<1.0:
        u=(v.co-pu).dot(r2)/L2; n=noise.noise(v.co*42)+.5*noise.noise(v.co*120); f=.80*suave(.55,1.75,u+.45*n)
        if f>0: cc.data[v.index].color=(*mistura(cc.data[v.index].color,linear("#4a2a22"),f)[:3],1)
h=pele.ray_cast(co+r1*C2*.60,Vector((-.5,1,0)).normalized(),.15)[0]; A=[]
for i in range(18):
    t=i/17; c=h+Vector((-.004-.014*math.sin(t*4),.008+.020*math.sin(t*2.6),.004-.130*t)); B=Vector((math.cos(.5+t*2.2),math.sin(.5+t*2.2)*.7,.1)).normalized(); w=.0135*(1-.35*t); A.append([c+B*w*u for u in(-1,-.4,.4,1)])
o=loft("faixa",A,"faixa",fecha=False); mod(o,'SOLIDIFY',thickness=.002,offset=0); tinge(o,lambda v:mistura(FC,QU,.7*suave(h.z-.06,h.z-.13,v.co.z)))
# ---------- marcas da profecia, no lado nu
exec(open(A_+"/marcas.py").read())
# ---------- pe direito de pedra rachada
bm=bmesh.new(); bm.from_mesh(corpo.data); bmesh.ops.delete(bm,geom=[v for v in bm.verts if v.co.x>-.08 or v.co.z>.150],context='VERTS')
bmesh.ops.subdivide_edges(bm,edges=bm.edges,cuts=2,use_grid_fill=True); bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>4]); bm.normal_update()
for c in(bm.verts.layers.float_color,bm.verts.layers.deform,bm.verts.layers.float_vector):
    for l in list(c): c.remove(l)
rp=random.Random(5); bm.verts.ensure_lookup_table(); S_=[]
for v in rp.sample(list(bm.verts),1500):
    if all((v.co-q[0]).length>.027 for q in S_): S_.append((v.co.copy(),v.normal.copy(),rp.uniform(-.0010,.0055),rp.random()))
from mathutils.kdtree import KDTree
kd=KDTree(len(S_)); [kd.insert(q[0],i) for i,q in enumerate(S_)]; kd.balance(); CR={}
for v in bm.verts:
    p=v.co+Vector((noise.noise(v.co*45),noise.noise(v.co*45+Vector((9,0,0))),noise.noise(v.co*45+Vector((0,9,0)))))*.009; a,b=kd.find_n(p,2); q=S_[a[1]]; f=(b[2]-a[2]); rac=suave(.0050,.0008,f); plano_=(q[0]-v.co).dot(q[1]); v.co+=v.normal*(max(-.011,min(.011,plano_*.92))+q[2]-.0052*rac+.0008*noise.noise(v.co*160)+.0018); CR[v.index]=(rac,q[3],a[1])
    if v.co.z<.001: v.co.z=.001
bm.verts.index_update(); m=bpy.data.meshes.new("pedra"); bm.to_mesh(m); bm.free(); pe=bpy.data.objects.new("pedra",m); sc.collection.objects.link(pe); pinta(pe,["pedra"]); [setattr(p,"use_smooth",True) for p in m.polygons]
G1,G2,G3,G4=linear("#b4b2aa"),linear("#86847e"),linear("#2b2825"),linear("#6d7a52")
colore(pe,lambda v:mistura(mistura(mistura(G1,G2,CR[v.index][1]*.8+.3*noise.noise(v.co*50)),G4,.45*suave(.15,.4,noise.noise(v.co*22+Vector((3,0,0))))*suave(.09,.03,v.co.z)),G3,.92*CR[v.index][0]))
for k,(x,y,z,r) in enumerate(((-.262,.012,.010,.012),(-.150,-.095,.007,.009),(-.285,-.075,.006,.008))): 
    bb=bmesh.new(); bmesh.ops.create_icosphere(bb,subdivisions=1,radius=r); bb.verts.index_update(); q=obj("lasca",[v.co*(.8+.4*rp.random())+Vector((x,y,z)) for v in bb.verts],[[v.index for v in f.verts] for f in bb.faces],"pedra",liso=False); bb.free(); colore(q,lambda v:G2); bpy.data.objects.remove(q)
# ---------- chinelo de palha no pe esquerdo
pts=[Vector((v.co.x,v.co.y)) for v in corpo.data.vertices if v.co.x>.05 and v.co.z<.060]
from mathutils.geometry import convex_hull_2d
H=[pts[i] for i in convex_hull_2d(pts)]; cen=sum(H,Vector((0,0)))/len(H); H=reparte([Vector((*(p+(p-cen).normalized()*.0075),0)) for p in H],56)
for _ in range(2): H=[(H[i-1]+2*H[i]+H[(i+1)%56])/4 for i in range(56)]
def andar(z,k): return [Vector((cen.x+(p.x-cen.x)*k,cen.y+(p.y-cen.y)*k,z)) for p in H]
loft("sola",[andar(.0005,.94),andar(.002,.985),andar(.010,1.0),andar(.0165,.985),andar(.0175,.93),andar(.0175,.5)],"palha",tampa=True)
for z,k in((.0052,1.005),(.0128,1.0)): P=andar(z,k); P=P[30:]+P[:30]; corda(P+[P[0]],.0056,"palha",volta=.018)
ape=pele; a_,b_=ossos["pe.L"]
def sob(p,f=.005): h=ape.find_nearest(Vector(p)); return h[0]+h[1]*f
ded=[v.co for v in corpo.data.vertices if v.co.x>.1 and v.co.y<-.12 and v.co.z<.06]; frente=min(c.y for c in ded); print("PE",frente,cen[:],min(p.x for p in H),max(p.x for p in H))
pv=Vector((cen.x-.012,frente+.052,.060))
def tirante(P,r=.0052,ini=0,fim=0):
    """Corda deitada na pele; ini/fim = lado (+1/-1) em que aquela ponta desce ate a sola."""
    L=[sob(p,r*.85) for p in curva(P,16)]
    def preso(c,s): q=min((p for p in H if (p.x-cen.x)*s>0),key=lambda p:abs(p.y-c.y)); x=cen.x+(q.x-cen.x)*.93; return [Vector((x,c.y,.0215)),Vector((x-s*.002,c.y,.008))]
    if fim: L+=preso(L[-1],fim)
    if ini: L=preso(L[0],ini)[::-1]+L
    D=[0]
    for a,b in zip(L,L[1:]): D.append(D[-1]+(b-a).length)
    M=[]; k=0
    for i in range(29):
        d=D[-1]*i/28
        while k<len(D)-2 and D[k+1]<d: k+=1
        M.append(L[k].lerp(L[k+1],(d-D[k])/max(1e-6,D[k+1]-D[k])))
    corda(M,r,"palha",volta=.017)
xe,xd=max(p.x for p in H),min(p.x for p in H); lat_=lambda y,k:Vector((cen.x+(xe-cen.x)*k if k>0 else cen.x+(cen.x-xd)*k,y,.020))
for s in(1,-1):
    tirante([pv,Vector((cen.x+s*.022,frente+.085,.085)),Vector((cen.x+s*.044,frente+.120,.065)),lat_(frente+.150,s*.96)],fim=s)
    tirante([lat_(frente+.205,s*.96),Vector((cen.x+s*.045,frente+.190,.075)),Vector((cen.x+s*.022,frente+.168,.112)),Vector((cen.x-s*.004,frente+.158,.118))],ini=s)
tirante([pv+Vector((0,.004,.004)),pv+Vector((0,-.006,-.018)),pv+Vector((0,-.010,-.040))],.0050)
# ---------- pelos e limpeza
pelos(corpo)
def some(v):
    c=v.co
    if c.z<.150 and c.x<-.08: return c.z<.128
    return (.47<c.z<1.10 and abs(c.x)<.33) or (1.05<c.z<1.44 and beira(c.z)+.07<c.x<.17)
apaga(corpo,some)
[colore(o,lambda v:FC) for o in sc.objects if o.type=='MESH' and MAT["faixa"].name in o.data.materials and "Cor" not in o.data.color_attributes]
print("PRONTO",len([o for o in sc.objects if o.type=='MESH']),sum(len(o.data.vertices) for o in sc.objects if o.type=='MESH')); bpy.ops.wm.save_as_mainfile(filepath=A_+"/pronto.blend")
