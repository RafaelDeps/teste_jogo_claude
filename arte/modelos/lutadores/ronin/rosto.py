"""Etapa 2: rosto e pele do Ronin. Abre corpo.blend e grava heroi.blend. Medidas do rosto no tamanho da base."""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,A_+"/../oficina")
from comum import *
from mathutils import noise
bpy.ops.wm.open_mainfile(filepath=A_+"/corpo.blend"); o=bpy.data.objects["corpo"]
q=o["cabeca"]; M=Matrix([q[i*4:i*4+4] for i in range(4)]); I=M.inverted(); M3=M.to_3x3()
cores({"pele":"#b98360","olho":"#ffffff"})
bm=bmesh.new(); bm.from_mesh(o.data); lb=bm.verts.layers.float_vector["base"]
def perto_(v): b=I@v.co; return b.y<-.070 and 1.460<b.z<1.655 and abs(b.x)<.066
bmesh.ops.subdivide_edges(bm,edges=[e for e in bm.edges if all(perto_(v) for v in e.verts)],cuts=2,use_grid_fill=True,smooth=.5)
bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>4])
EX,EY,EZ,ER=.0342,-.1217,1.5738,.0142; BZ=1.5055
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
# Rugas de verdade: testa, pe de galinha, bolsa do olho, vinco do nariz ate a boca, marionete.
TESTA=[[(-.040,1.6270),(-.018,1.6310),(.004,1.6285),(.034,1.6300)],[(-.036,1.6155),(-.012,1.6190),(.014,1.6175),(.040,1.6150)],[(-.026,1.6395),(0,1.6410),(.028,1.6390)]]
PE=[[(.0555,1.5765),(.0640,1.5815)],[(.0560,1.5725),(.0650,1.5715)],[(.0550,1.5690),(.0630,1.5630)]]
BOLSA=[(.0210,1.5560),(.0330,1.5510),(.0470,1.5560)]; SULCO=[(.0165,1.5400),(.0265,1.5270),(.0330,1.5090),(.0325,1.4960)]; OCO=[(.0560,1.5400),(.0530,1.5200),(.0470,1.5010)]
CORTE_=[(-.0445,1.6180),(-.0390,1.5950),(-.0330,1.5700),(-.0360,1.5420),(-.0420,1.5270)]
for v in bm.verts:
    b=I@v.co
    if b.z<1.44: continue
    frente=suave(-.05,-.10,b.y); s=1 if b.x>=0 else -1; x=abs(b.x); z=b.z; y=b.y; dx=dy=dz=0
    # Cara seca: maca alta e dura, bochecha chupada, queixo pontudo, tempora funda.
    face=suave(.02,-.05,y); dx-=x*.09*suave(1.545,1.505,z)*suave(1.450,1.470,z)*face; dy-=.0085*plano(x,z,0,1.474,.022,.018)*suave(-.07,-.12,y)
    k=plano(x,z,.051,1.551,.024,.014)*suave(-.03,-.08,y); dx+=.0060*k; dy-=.0055*k
    k=plano(x,z,.047,1.522,.022,.022)*frente; dy+=.0085*k; dx-=.0040*k
    k=plano(x,z,.066,1.602,.020,.024)*suave(-.03,-.07,y); dx-=.0045*k
    # Olho puxado e quase fechado; a pele em volta vem para a frente do globo.
    k=plano(x,z,.0340,1.5745,.029,.024)*frente
    dx+=(x-.0340)*.24*k; dz+=(z-1.5745)*.06*k; dz-=.0070*k*suave(1.5745,1.5785,z); dz+=.0022*k*suave(1.5735,1.5700,z); dz+=(x-.0340)*.10*k; dy-=.0050*plano(x,z,.0340,1.5725,.044,.036)*frente
    dy-=.0026*plano(x,z,.0345,1.5625,.018,.0075)*frente
    # Arcada pesada que cai para fora, olho apertado.
    k=plano(x,z,.031,1.5945,.036,.012)*frente; dy-=.0052*k; dz-=.0024*k*suave(.02,.05,x)
    # Nariz adunco, quebrado para a esquerda dele.
    k=plano(x,z,0,1.565,.014,.016)*suave(-.115,-.135,y); dy-=.0052*k; dx+=s*.0014*k
    k=plano(x,z,0,1.541,.026,.016)*suave(-.115,-.135,y); dx+=x*.18*k; dy-=.0030*k; dz-=.0040*k
    # Boca fina, puxada para baixo dos lados, com um canto que sorri.
    k=plano(x,z,0,BZ,.030,.017)*frente; dz-=(z-BZ)*.18*k; dy+=.0010*k
    k=plano(x,z,.027,BZ+.001,.022,.020)*frente; dx+=.0010*k; dz+=(.0040 if s>0 else -.0024)*k*suave(.006,.024,x)
    # Relevo das rugas.
    bx=b.x; r=0
    if y<-.07: r=max([linha(bx,z,t,.0050) for t in TESTA]+[.8*linha(x,z,t,.0034) for t in PE]+[linha(x,z,BOLSA,.0044),1.3*linha(x,z,SULCO,.0068),.55*linha(x,z,OCO,.0080),.9*linha(bx,z,[(-.0060,1.604),(-.0070,1.588)],.0036),.9*linha(bx,z,[(.0060,1.605),(.0070,1.589)],.0036)]); r=max(r,1.1*linha(bx,z,CORTE_,.0024)*(abs((z-EZ))>.010))
    dy+=.0017*r; dx-=.0006*r
    D=Vector((s*dx,dy,dz)); v[lb]=b+D; v.co+=M3@D
bm.normal_update()
for v in bm.verts:
    b=I@v.co
    if not(1.55<b.z<1.60 and b.y<-.08): continue
    s=1 if b.x>=0 else -1; C=Vector((s*EX,EY,EZ)); d=b-C; r=d.length; n=(M3.transposed()@v.normal).normalized()
    if r<ER+.0010 and d.y<0 and n.dot(d/r)>.2: b=C+d/r*(ER+.0010)
    v[lb]=b; v.co=M@b
bm.normal_update(); bm.to_mesh(o.data); bm.free(); BASE=[Vector(a.vector) for a in o.data.attributes["base"].data]
PELE=linear("#c48c66"); SOMBRA=linear("#84533a"); VERM=linear("#b25a42"); LABIO=linear("#94594a"); PELO=linear("#8f8d8c"); PALIDO=linear("#dcae8c"); CORTE=linear("#e2b59c"); FUNDO=linear("#6a3b30"); MEIA=linear("#262833"); MEIA2=linear("#3a3d4c"); TINTA=linear("#2b3646")
def testa(ax,y):
    """Linha do cabelo: entradas fundas de velho."""
    if y<-.055: return 1.662-.004*suave(.0,.02,ax)+.012*bola((ax,0,0),(.034,0,0),.022)-.050*suave(.050,.066,ax)
    return 1.612+(1.570-1.612)*suave(-.055,-.030,y)+(1.500-1.570)*suave(.005,.070,y)
def pele(v):
    b=BASE[v.index]; x,y,z=b; ax=abs(x); m=Vector((ax,y,z)); n=noise.noise(b*24); cor=mistura(PELE,SOMBRA,.10+.20*n)
    if z>1.42:
        fr=suave(-.07,-.10,y); cor=mistura(cor,VERM,.55*bola(b,(0,-.160,1.543),.026)+.36*bola(m,(.047,-.120,1.548),.032)+.3*bola(m,(.088,.0,1.565),.030)); cor=mistura(cor,SOMBRA,.65*bola(m,(.050,-.095,1.520),.038)+.35*bola(m,(.066,-.070,1.602),.028))
        cor=mistura(cor,FUNDO,.55*plano(ax,z,.0345,1.5600,.022,.0115)*fr+.50*plano(ax,z,.028,1.585,.022,.012)*fr)
        # Manchas de sol da idade.
        cor=mistura(cor,SOMBRA,.55*suave(.42,.55,noise.noise(b*88+Vector((4,1,2))))*suave(1.58,1.62,z))
        if y<-.070:
            r=max([linha(x,z,t,.0021) for t in TESTA]+[.9*linha(ax,z,t,.0014) for t in PE]+[linha(ax,z,BOLSA,.0021),1.0*linha(ax,z,SULCO,.0028),.25*linha(ax,z,OCO,.0060),.8*linha(x,z,[(-.0060,1.604),(-.0070,1.588)],.0017),.8*linha(x,z,[(.0060,1.605),(.0070,1.589)],.0017)]); cor=mistura(cor,FUNDO,.50*r)
            qz=z-(.0036*suave(.006,.026,ax) if x>0 else -.0022*suave(.006,.026,ax)); cor=mistura(cor,LABIO,.75*suave(1.0,.78,(ax/.0255)**2+((qz-BZ+.0005)/.0066)**2)); cor=mistura(cor,linear("#3a1f1a"),.85*suave(.0016,.0004,abs(qz-BZ))*suave(.0280,.0230,ax))
            gap=(m-Vector((EX,EY,EZ))).length-ER; q_=suave(.019,.016,abs(ax-EX)); cor=mistura(cor,linear("#1f1512"),(.95*suave(.0036,.0020,gap) if z>EZ-.18*(ax-EX) else .55*suave(.0024,.0013,gap))*q_)
            c_=linha(x,z,CORTE_,.0032); cor=mistura(cor,CORTE,.85*c_); cor=mistura(cor,FUNDO,.55*max(0,linha(x,z,CORTE_,.0056)-c_))
        # Rala nos lados: cabelo curto e branco colado na pele.
        t=testa(ax,y); orelha=ax>.070 and -.030<y<.030 and z<1.603; h=suave(t-.004,t+.006,z)*(0 if orelha else 1); cor=mistura(cor,PELO,h*.92*(.86+.4*noise.noise(Vector((x*700,y*200,z*700)))))
        ba=suave(.034,.040,ax)*suave(1.500,1.482,z)*suave(1.440,1.462,z)*suave(.03,-.02,y); cor=mistura(cor,PELO,.45*ba*(.8+.6*noise.noise(b*600)))
    else:
        # Cicatrizes no peito e no braco, tendoes, pelos ralos.
        cor=mistura(cor,SOMBRA,.45*suave(.05,.35,noise.noise(Vector((x*40,y*30,z*14))))*(ax>.2)); cor=mistura(cor,VERM,.30*suave(.92,.86,z)*(ax>.3)+.18*suave(1.34,1.40,z)*suave(.0,-.06,y))
        cor=mistura(cor,SOMBRA,.45*suave(1.25,1.36,z)*suave(.012,.0,ax)*(y<-.05))
        if y<0:
            for a,c_,w in(((-.105,1.395),(.045,1.245),.0050),((.030,1.375),(.085,1.330),.0032),((-.02,1.30),(-.065,1.285),.0028)): cor=mistura(cor,CORTE,.8*linha(x,z,[a,((a[0]+c_[0])/2+.004,(a[1]+c_[1])/2+.003),c_],w))
        cor=mistura(cor,CORTE,.7*linha(z,y,[(1.05,-.04),(1.00,-.025),(.955,-.045)],.0040)*(x>.25))
        # Meia de dedo separado.
        k=suave(.176,.172,z)*(ax<.32); cor=mistura(cor,mistura(MEIA,MEIA2,.5+.6*noise.noise(b*60)),k)
    return cor
pinta(o,["pele"]); colore(o,pele)
# Olho esquerdo vivo, da cor da lamina; o direito, cortado, ficou branco.
for s in(1,-1):
    b=bmesh.new(); bmesh.ops.create_uvsphere(b,u_segments=48,v_segments=36,radius=ER); b.verts.index_update()
    e=obj("olho",[v.co.copy() for v in b.verts],[[v.index for v in f.verts] for f in b.faces],"olho"); b.free(); alvo=Vector((.01*s,-1,-.03)).normalized(); e.data.transform(Vector((0,0,1)).rotation_difference(alvo).to_matrix().to_4x4())
    def cor(v,alvo=alvo,s=s):
        a=math.degrees(v.co.normalized().angle(alvo)); n=noise.noise(v.co*800)
        if s<0: return mistura(linear("#dfe6e4"),linear("#a9b9bc"),suave(26,20,a)*.8+.2*n) if a<30 else linear("#cbb8a8")
        if a<9: return linear("#0a0b0c")
        if a<24: return mistura(linear("#8fe6ea"),linear("#1f6f80"),min(1,max(0,(a-9)/15+.3*n)))
        if a<27: return linear("#1c2a2e")
        return mistura(linear("#e8ddcf"),linear("#b9766a"),.6*suave(34,60,a))
    colore(e,cor); e.data.transform(M@Matrix.Translation((s*EX,EY,EZ)))
    r=Vector((-.0034,-.0134,.0026)); br=bmesh.new(); bmesh.ops.create_uvsphere(br,u_segments=12,v_segments=8,radius=.0014); br.verts.index_update(); g=obj("brilho",[M@(v.co+r+Vector((s*EX,EY,EZ))) for v in br.verts],[[v.index for v in f.verts] for f in br.faces],"olho"); colore(g,lambda v:(1,1,1))
print("PRONTO rosto",len(o.data.vertices)); bpy.ops.wm.save_as_mainfile(filepath=A_+"/heroi.blend",compress=True)
