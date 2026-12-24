"""Etapa 2: cara de quem negocia ate parafuso, e a pele. Abre corpo.blend e grava heroi.blend. Medidas do rosto no tamanho da base."""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,A_+"/../oficina")
from comum import *
from mathutils import noise
bpy.ops.wm.open_mainfile(filepath=A_+"/corpo.blend"); o=bpy.data.objects["corpo"]
q=o["cabeca"]; M=Matrix([q[i*4:i*4+4] for i in range(4)]); I=M.inverted(); M3=M.to_3x3()
cores({"pele":"#d29a78","olho":"#ffffff"})
bm=bmesh.new(); bm.from_mesh(o.data); lb=bm.verts.layers.float_vector["base"]
def perto_(v): b=I@v.co; return b.y<-.075 and 1.470<b.z<1.642 and abs(b.x)<.060
bmesh.ops.subdivide_edges(bm,edges=[e for e in bm.edges if all(perto_(v) for v in e.verts)],cuts=2,use_grid_fill=True,smooth=.5)
bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>4])
OX,OZ=.0340,1.5745; EX,EY,EZ,ER=.0342,-.1217,1.5738,.0142
def bola(c,p,r): d=(Vector(c)-Vector(p)).length/r; return (1-d*d)**2 if d<1 else 0
def plano(x,z,cx,cz,rx,rz): d=((x-cx)/rx)**2+((z-cz)/rz)**2; return (1-d)**2 if d<1 else 0
def seg(p,a,b): a,b=Vector(a),Vector(b); t=max(0,min(1,(p-a).dot(b-a)/(b-a).length_squared)); return (p-(a+(b-a)*t)).length,t
_cv={}
def linha(x,z,pts,larg):
    """Traco que afina nas pontas: devolve de 0 a 1."""
    k=tuple(pts)
    if k not in _cv: _cv[k]=[(c.x,c.y) for c in curva([Vector((*c,0)) for c in pts],10)] if len(pts)>2 else pts
    pts=_cv[k]; p=Vector((x,z)); m=0; n=len(pts)-1
    if all(abs(p.x-c[0])>.02 or abs(p.y-c[1])>.02 for c in pts): return 0
    for i in range(n):
        d,t=seg(p,pts[i],pts[i+1]); u=(i+t)/n; w=larg*(.25+.75*math.sin(math.pi*(.12+.8*u))); m=max(m,suave(w*1.1,w*.4,d))
    return m
SULCO=[(.0165,1.5455),(.0225,1.534),(.0285,1.520),(.0315,1.508)]                       # do nariz ao canto da boca
BOLSA=[(.0215,1.5665),(.027,1.5585),(.036,1.5560),(.0455,1.5605)]                        # fundo da bolsa do olho
TESTA=[[(-.034,1.6155),(-.018,1.6120),(0,1.6135),(.018,1.6120),(.034,1.6160)],[(-.030,1.6255),(-.012,1.6235),(.010,1.6245),(.030,1.6265)],[(-.020,1.6350),(0,1.6335),(.022,1.6355)]]
PE=[[(.0515,1.5760),(.0610,1.5815)],[(.0520,1.5735),(.0625,1.5735)],[(.0510,1.5710),(.0600,1.5655)]]
for v in bm.verts:
    b=I@v.co
    if b.z<1.455: continue
    frente=suave(-.05,-.10,b.y); s=1 if b.x>=0 else -1; x=abs(b.x); z=b.z; y=b.y; dx=dy=dz=0
    # Rosto largo de homem grande: queixo e mandibula pesados.
    face=suave(.02,-.05,y); dx+=x*.085*suave(1.54,1.50,z)*suave(1.455,1.475,z)*face; dy-=.0050*plano(x,z,0,1.473,.030,.020)*suave(-.07,-.12,y)
    # Olhos maiores e caidos para fora; palpebra de cima pesada.
    k=plano(x,z,OX,OZ,.029,.024)*frente
    dx+=(x-OX)*.26*k; dz+=(z-OZ)*.24*k; dz-=(x-OX)*.04*k; dz-=.0040*k*suave(OZ,OZ+.004,z); dz+=.0022*k*suave(OZ,OZ-.006,z)*(1 if s>0 else .2); dy-=.0045*plano(x,z,OX,OZ-.002,.044,.036)*frente
    # Bolsa cheia embaixo do olho, com o vinco marcado.
    dy-=.0030*plano(x,z,.0345,1.5632,.018,.0075)*frente; dy+=.0017*linha(x,z,BOLSA,.0042)*frente
    # Sobrancelha: osso grosso, a ponta de dentro sobe (pena de si mesmo).
    k=plano(x,z,.031,1.594,.038,.013)*frente; dy-=.0042*k; dz+=-.0030*k*suave(.030,.012,x)+(.0060 if s>0 else .0010)*k*suave(.022,.046,x)
    dy+=.0011*max(linha(b.x,z,t,.0036) for t in TESTA)*frente; dy+=.0009*max(linha(b.x,z,[(-.0055,1.603),(-.0065,1.590)],.0030),linha(b.x,z,[(.0055,1.604),(.0065,1.591)],.0030))*frente
    # Nariz grande de quem ja apanhou: calombo no osso, ponta larga e um pouco torta.
    k=plano(x,z,0,1.565,.017,.028)*frente; dy-=.0040*k; k=plano(x,z,0,1.5675,.013,.0085)*frente; dy-=.0034*k
    k=plano(x,z,0,1.541,.027,.020)*suave(-.115,-.135,y); dx+=x*.24*k; dy-=.0050*k; dx+=x*.16*k; dz-=.0016*k
    torto=-.0012*plano(x,z,0,1.557,.024,.030)*frente
    # Maca, bochecha seca e o sulco ate a boca.
    k=plano(x,z,.052,1.552,.026,.018)*suave(-.03,-.08,y); dx+=.0060*k; dy-=.0062*k; k=plano(x,z,.046,1.524,.022,.022)*frente; dy-=.0010*k; dx+=.0040*k
    dy+=.0024*linha(x,z,SULCO,.0062)*frente; dy-=.0018*plano(x,z,.034,1.531,.012,.016)*frente
    # Papada, e o canto da boca que sobe so do lado esquerdo dele.
    k=plano(x,z,0,1.462,.060,.022)*suave(.0,-.06,y); dy-=.0070*k; dz-=.0040*k
    k=plano(x,z,.027,1.5065,.022,.020)*frente; dx+=(.0036 if s>0 else .0010)*k; dz+=(.0062 if s>0 else 0)*k*suave(.004,.024,x)
    # Orelha maior.
    k=suave(.068,.080,x)*suave(1.525,1.545,z)*suave(1.612,1.598,z); dx+=.0030*k; dz+=(z-1.57)*.10*k
    D=Vector((s*dx+torto,dy,dz)); v[lb]=b+D; v.co+=M3@D
bm.normal_update()
for v in bm.verts:
    b=I@v.co
    if not(1.55<b.z<1.60 and b.y<-.08): continue
    s=1 if b.x>=0 else -1; C=Vector((s*EX,EY,EZ)); d=b-C; r=d.length; n=(M3.transposed()@v.normal).normalized()
    if r<ER+.0010 and d.y<0 and n.dot(d/r)>.2: b=C+d/r*(ER+.0010); v[lb]=b; v.co=M@b
bm.normal_update(); bm.to_mesh(o.data); bm.free(); BASE=[Vector(a.vector) for a in o.data.attributes["base"].data]
# ---------- pele
PELE=linear("#d99d74"); SOMBRA=linear("#a3694a"); VERM=linear("#c4553c"); LABIO=linear("#b0665a"); PELO=linear("#6b625c"); OLHEIRA=linear("#7d4350"); PRETO=linear("#1d130f"); CICA=linear("#efc3a4"); CORTE=linear("#a95543"); FULIGEM=linear("#3a2720"); PALIDO=linear("#e6b48e")
def topo(ax,y):
    """Meia largura da faixa de cabelo, na base."""
    return .040-.010*suave(-.05,-.10,y)+.004*suave(.02,.07,y)
def testa(ax,y):
    if y<-.055: return 1.643-.022*suave(.040,.062,ax)
    return 1.621+(1.575-1.621)*suave(-.055,-.030,y)+(1.515-1.575)*suave(.005,.070,y)
def pele(v):
    b=BASE[v.index]; x,y,z=b; ax=abs(x); m=Vector((ax,y,z)); n=noise.noise(b*24); cor=mistura(PELE,SOMBRA,.12+.18*n)
    if z>1.42:
        fr=suave(-.07,-.10,y)
        cor=mistura(cor,VERM,.60*bola(b,(0,-.160,1.543),.026)+.40*bola(m,(.047,-.120,1.548),.032)+.35*bola(m,(.088,.0,1.565),.030))
        cor=mistura(cor,SOMBRA,.45*bola(m,(.050,-.095,1.522),.040))
        cor=mistura(cor,OLHEIRA,.35*plano(ax,z,.0345,1.5615,.022,.0115)*fr+.22*plano(ax,z,.030,1.585,.022,.012)*fr)
        if y<-.075:
            r=max([linha(x,z,t,.0017) for t in TESTA]+[.8*linha(ax,z,t,.0010) for t in PE]+[linha(ax,z,BOLSA,.0017),1.0*linha(ax,z,SULCO,.0024),.8*linha(x,z,[(-.0055,1.603),(-.0065,1.590)],.0013),.8*linha(x,z,[(.0055,1.604),(.0065,1.591)],.0013)]); cor=mistura(cor,mistura(SOMBRA,OLHEIRA,.45),.75*r)
            lb_=1.5055; cor=mistura(cor,LABIO,.9*suave(1.0,.80,(ax/.0265)**2+((z-lb_+.001)/.0090)**2))
            gap=(m-Vector((EX,EY,EZ))).length-ER; q_=suave(.019,.016,abs(ax-EX)); cor=mistura(cor,PRETO,(.93*suave(.0034,.0020,gap) if z>EZ-.18*(ax-EX) else .55*suave(.0024,.0013,gap))*q_); cor=mistura(cor,VERM,.55*suave(.0042,.0016,gap)*q_*(1 if z<EZ else 0))
            # Sobrancelha grossa: sobe para dentro, cai para fora.
            s_=linha(ax,z,[(.0105,1.5900),(.0205,1.5945),(.034,1.5985 if x>0 else 1.5955),(.0500,1.5930 if x>0 else 1.5880)],.0094)*(.80+.55*noise.noise(Vector((x*900,z*260,0))))
            cor=mistura(cor,PELO,min(1,.95*s_))
            cor=mistura(cor,CORTE,.7*linha(x,z,[(-.0095,1.5665),(.000,1.5695),(.0095,1.5685)],.0014)); cor=mistura(cor,CICA,.8*linha(x,z,[(.044,1.548),(.056,1.533)],.0016))
        # Lados raspados ha muito tempo: pelo curto, falhado, crescendo torto.
        t=testa(ax,y); orelha=ax>.070 and -.030<y<.030 and z<1.603; h=suave(t-.005,t+.007+.006*n,z)*(0 if orelha else 1)
        falha=.62+.55*noise.noise(b*75)+.40*noise.noise(Vector((x*700,y*260,z*700))); cor=mistura(cor,PELO,h*min(1,max(.12,falha))*.86); cor=mistura(cor,PELO,h*suave(topo(ax,y)+.012,topo(ax,y)-.004,ax)*.9)
        # Graxa passada com as costas da mao.
        cor=mistura(cor,FULIGEM,.62*suave(-.15,.30,noise.noise(b*60))*max(linha(x,z,[(-.030,1.549),(-.046,1.541),(-.062,1.545)],.016),.8*linha(x,z,[(.010,1.622),(.028,1.628),(.040,1.620)],.012))*fr)
        # Sombra da barba.
        ba=suave(1.533,1.520,z)*suave(.045,-.010,y)*suave(1.440,1.465,z); ba=max(ba,suave(.052,.062,ax)*suave(1.575,1.545,z)*suave(1.44,1.47,z)*suave(.020,-.005,y)*suave(-.09,-.05,y)); cor=mistura(cor,PELO,.50*ba*(.75+.5*noise.noise(b*500))*(1-suave(.0290,.0255,ax)*suave(.0125,.0095,abs(z-1.5055))*(y<-.12)))
    else:
        # Pelo do peito e da barriga: fios curtos que nascem no meio.
        pe=max(suave(.085,.015,ax)*suave(1.20,1.26,z)*suave(1.40,1.33,z),.55*suave(.030,.006,ax)*suave(1.24,1.16,z)*suave(.95,1.0,z))*suave(-.05,-.10,y); fio=noise.noise(Vector((x*330+z*90,z*120,y*60)))
        cor=mistura(cor,PELO,pe*(.26+.30*suave(-.05,.35,noise.noise(Vector((x*260+z*60,z*170,y*90)))))); br=suave(.27,.31,ax)*suave(.90,.95,z)*suave(-.02,.03,y+.35*(ax-.30)+.02); cor=mistura(cor,PELO,.42*br*(.35+.4*noise.noise(Vector((x*300,y*300,z*120)))))
        # Bico do peito, juntas quentes e cicatrizes velhas.
        cor=mistura(cor,linear("#9a5444"),.85*suave(.0125,.0100,(m-Vector((.108,-.137,1.262))).length*(1 if y<0 else 9))); cor=mistura(cor,VERM,.32*suave(.90,.86,z)*(ax>.3)+.22*bola(m,(.283,.050,1.12),.05)+.24*bola(m,(.19,-.01,1.40),.09)+.18*suave(1.34,1.40,z)*suave(.0,-.06,y))
        cor=mistura(cor,FULIGEM,.45*suave(.05,.40,noise.noise(b*13))*suave(.22,.30,ax))
        cor=mistura(cor,PALIDO,.25*suave(1.26,1.18,z)*suave(1.0,1.06,z)*(ax<.17))
        if y<0:
            for a,c_ in(((-.060,1.335),(-.115,1.300)),((-.030,1.18),(-.070,1.145)),((-.045,1.175),(-.075,1.158)),((.05,1.33),(.075,1.29))): cor=mistura(cor,CICA,.75*linha(x,z,[a,c_],.0030))
    return cor
pinta(o,["pele"]); colore(o,pele)
# ---------- olhos caidos, castanho claro, com veias
for s in(1,-1):
    b=bmesh.new(); bmesh.ops.create_uvsphere(b,u_segments=64,v_segments=48,radius=ER); b.verts.index_update()
    e=obj("olho",[v.co.copy() for v in b.verts],[[v.index for v in f.verts] for f in b.faces],"olho"); b.free(); alvo=Vector((.02*s,-1,-.05)).normalized(); e.data.transform(Vector((0,0,1)).rotation_difference(alvo).to_matrix().to_4x4())
    def cor(v,alvo=alvo):
        a=math.degrees(v.co.normalized().angle(alvo)); n=noise.noise(v.co*800)
        if a<9.5: return linear("#0c0807")
        if a<24: return mistura(linear("#6f9a8c"),linear("#2f5a58"),min(1,max(0,(a-10)/14+.35*n)))
        if a<27: return linear("#33211a")
        return mistura(linear("#efe4d6"),linear("#c2776c"),.65*suave(32,60,a)+.25*suave(.35,.5,noise.noise(v.co*420+Vector((s,0,0)))))
    colore(e,cor); e.data.transform(M@Matrix.Translation((s*EX,EY,EZ)))
    r=Vector((-.0034,-.0132,.0030)); br=bmesh.new(); bmesh.ops.create_uvsphere(br,u_segments=12,v_segments=8,radius=.0013); br.verts.index_update(); q=obj("brilho",[M@(v.co+r+Vector((s*EX,EY,EZ))) for v in br.verts],[[v.index for v in f.verts] for f in br.faces],"olho"); colore(q,lambda v:(1,1,1))
print("PRONTO rosto",len(o.data.vertices)); bpy.ops.wm.save_as_mainfile(filepath=A_+"/heroi.blend",compress=True)
