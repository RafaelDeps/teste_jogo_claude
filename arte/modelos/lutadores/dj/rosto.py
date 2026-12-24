"""Etapa 2: rosto e pele do DJ. Abre corpo.blend e grava heroi.blend. Medidas do rosto no tamanho da base."""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,A_+"/../oficina")
from comum import *
from mathutils import noise
bpy.ops.wm.open_mainfile(filepath=A_+"/corpo.blend"); o=bpy.data.objects["corpo"]
q=o["cabeca"]; M=Matrix([q[i*4:i*4+4] for i in range(4)]); I=M.inverted(); M3=M.to_3x3()
cores({"pele":"#7a4a33","olho":"#ffffff"})
bm=bmesh.new(); bm.from_mesh(o.data); lb=bm.verts.layers.float_vector["base"]
def perto_(v): b=I@v.co; return b.y<-.075 and 1.465<b.z<1.642 and abs(b.x)<.060
bmesh.ops.subdivide_edges(bm,edges=[e for e in bm.edges if all(perto_(v) for v in e.verts)],cuts=2,use_grid_fill=True,smooth=.5)
bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>4])
OX,OZ=.0340,1.5745; EX,EY,EZ,ER=.0342,-.1217,1.5738,.0142; BZ=1.5055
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
for v in bm.verts:
    b=I@v.co
    if b.z<1.44: continue
    frente=suave(-.05,-.10,b.y); s=1 if b.x>=0 else -1; x=abs(b.x); z=b.z; y=b.y; dx=dy=dz=0
    # Rosto comprido e anguloso: maca alta, bochecha funda, queixo quadrado e estreito.
    face=suave(.02,-.05,y); dx-=x*.06*suave(1.545,1.51,z)*suave(1.455,1.475,z)*face; dy-=.0065*plano(x,z,0,1.474,.024,.018)*suave(-.07,-.12,y); dx+=.0030*plano(x,z,.052,1.495,.018,.022)*face
    k=plano(x,z,.050,1.552,.026,.016)*suave(-.03,-.08,y); dx+=.0045*k; dy-=.0050*k; k=plano(x,z,.046,1.520,.022,.022)*frente; dy+=.0052*k
    # Sobrancelha forte e reta.
    k=plano(x,z,.031,1.594,.038,.012)*frente; dy-=.0034*k
    # Nariz largo, com ponta redonda.
    k=plano(x,z,0,1.541,.030,.018)*suave(-.115,-.135,y); dx+=x*.30*k; dy-=.0020*k; dz+=.0008*k
    # Boca cheia, sorriso so do lado esquerdo dele.
    k=plano(x,z,0,BZ,.032,.019)*frente; dz+=(z-BZ)*.38*k; dy-=.0042*k
    k=plano(x,z,.027,BZ+.001,.022,.020)*frente; dx+=(.0040 if s>0 else .0012)*k; dz+=(.0068 if s>0 else -.0004)*k*suave(.004,.024,x)
    k=plano(x,z,.0365,BZ+.006,.009,.016)*frente; dy+=(.0024 if s>0 else .0008)*k
    D=Vector((s*dx,dy,dz)); v[lb]=b+D; v.co+=M3@D
bm.normal_update()
for v in bm.verts:
    b=I@v.co
    if not(1.55<b.z<1.60 and b.y<-.08): continue
    s=1 if b.x>=0 else -1; C=Vector((s*EX,EY,EZ)); d=b-C; r=d.length; n=(M3.transposed()@v.normal).normalized()
    if r<ER+.0010 and d.y<0 and n.dot(d/r)>.2: b=C+d/r*(ER+.0010); v[lb]=b; v.co=M@b
bm.normal_update(); bm.to_mesh(o.data); bm.free(); BASE=[Vector(a.vector) for a in o.data.attributes["base"].data]
PELE=linear("#96603f"); SOMBRA=linear("#5e3626"); VERM=linear("#a04a36"); LABIO=linear("#7a4038"); PELO=linear("#1a1210"); PALMA=linear("#c08a68"); CICA=linear("#b98262"); TINTA=linear("#241a22")
def testa(ax,y):
    """Linha do cabelo, reta de navalha."""
    if y<-.055: return 1.640-.004*suave(.030,.052,ax) if ax<.056 else 1.640-.030*suave(.054,.064,ax)
    return 1.610+(1.565-1.610)*suave(-.055,-.030,y)+(1.500-1.565)*suave(.005,.070,y)
def pele(v):
    b=BASE[v.index]; x,y,z=b; ax=abs(x); m=Vector((ax,y,z)); n=noise.noise(b*24); cor=mistura(PELE,SOMBRA,.10+.18*n)
    if z>1.42:
        fr=suave(-.07,-.10,y); cor=mistura(cor,VERM,.30*bola(b,(0,-.160,1.543),.026)+.26*bola(m,(.047,-.120,1.548),.032)); cor=mistura(cor,SOMBRA,.55*bola(m,(.050,-.095,1.520),.036))
        if y<-.075:
            sx=1 if x>0 else 0; q=z-(.0052*suave(.006,.028,ax) if x>0 else 0)
            cor=mistura(cor,LABIO,.85*suave(1.0,.78,(ax/.0285)**2+((q-BZ+.0005)/.0120)**2)); cor=mistura(cor,PELO,.75*suave(.0017,.0004,abs(q-BZ))*suave(.0300,.0260,ax))
            s_=linha(ax,z,[(.0125,1.5945),(.024,1.5965),(.038,1.5960),(.0520,1.5890)],.0066); s_*=1-(linha(x,z,[(-.041,1.603),(-.038,1.583)],.0022) if x<0 else 0); cor=mistura(cor,PELO,min(1,.97*s_))
            # Bigode fino, mosca e cavanhaque desenhados.
            bg=max(linha(ax,q,[(.0030,1.5265),(.0150,1.5245),(.0285,1.5170)],.0040),.75*linha(ax,z,[(.0130,1.4870),(.0190,1.4800),(.0225,1.4700)],.0050),suave(.0085,.0060,ax)*suave(1.4925,1.4905,z)*suave(1.4800,1.4825,z)); cor=mistura(cor,PELO,.90*bg*(.85+.3*noise.noise(b*700)))
        ba=suave(.030,.036,ax)*suave(1.492,1.480,z)*suave(1.440,1.462,z)*suave(.03,-.02,y); ba=max(ba,suave(.0245,.0215,ax)*suave(1.481,1.477,z)*suave(1.452,1.462,z)*(y<-.07)); cor=mistura(cor,PELO,.55*ba*(.8+.5*noise.noise(b*600)))
        # Lados degrade: do quase nada embaixo ao preto perto do topo.
        t=testa(ax,y); orelha=ax>.070 and -.030<y<.030 and z<1.603; h=suave(t-.003,t+.003,z)*(0 if orelha else 1); alto=suave(t,t+.055,z) if y>-.055 else 1; cor=mistura(cor,PELO,h*(.35+.60*alto)*(.9+.3*noise.noise(b*800)))
    else:
        c=v.co; cor=mistura(cor,SOMBRA,.25*suave(.1,.5,noise.noise(Vector((x*22,y*22,z*60)))))
        cor=mistura(cor,VERM,.20*suave(.92,.86,z)*(ax>.3))
        # Tatuagens: ondas de som no pescoco e nas maos.
    if 1.405<z<1.462 and abs(x)<.09:
        a=math.atan2(x,-y); w=.010+.0075*math.sin(a*9)*math.cos(a*3.1); L=1.434; cor=mistura(cor,TINTA,.80*suave(.0018,.0008,abs((a*14)%1-.5)*.075-.013)*suave(w+.0015,w-.0005,abs(z-L))) if .5<abs(a)<2.4 else cor
    return cor
pinta(o,["pele"]); colore(o,pele)
for s in(1,-1):
    b=bmesh.new(); bmesh.ops.create_uvsphere(b,u_segments=40,v_segments=28,radius=ER); b.verts.index_update()
    e=obj("olho",[v.co.copy() for v in b.verts],[[v.index for v in f.verts] for f in b.faces],"olho"); b.free(); alvo=Vector((.02*s,-1,-.03)).normalized(); e.data.transform(Vector((0,0,1)).rotation_difference(alvo).to_matrix().to_4x4())
    colore(e,lambda v,alvo=alvo:(lambda a:linear("#0c0807") if a<10 else linear("#4a2c18") if a<25 else linear("#e6dccf"))(math.degrees(v.co.normalized().angle(alvo)))); e.data.transform(M@Matrix.Translation((s*EX,EY,EZ)))
print("PRONTO rosto",len(o.data.vertices)); bpy.ops.wm.save_as_mainfile(filepath=A_+"/heroi.blend",compress=True)
