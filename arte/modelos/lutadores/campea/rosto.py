"""Etapa 2: rosto largo de quarenta e tantos, nariz quebrado, pintura de ringue gasta e sorriso de quem ja sabe que ganhou. Abre corpo.blend e grava heroi.blend.
As medidas do rosto sao as da cabeca da Tinta (mesma malha), levadas para ca por M."""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,A_+"/../oficina")
from comum import *
from mathutils import noise
import random
bpy.ops.wm.open_mainfile(filepath=A_+"/corpo.blend"); o=bpy.data.objects["corpo"]
with bpy.data.libraries.load(A_+"/../tinta_v2/corpo.blend") as (a,b): b.objects=["corpo"]
t_=b.objects[0]; par=[(Vector(p.co),Vector(q.co)) for p,q in zip(t_.data.vertices,o.data.vertices) if p.co.z>1.60 and abs(p.co.x)<.08]; bpy.data.objects.remove(t_)
def ajusta(par):
    """Matriz que leva um conjunto de pontos no outro (minimos quadrados)."""
    c0=sum((p for p,_ in par),Vector())/len(par); c1=sum((q for _,q in par),Vector())/len(par); A=Matrix(((0,)*3,)*3); B=Matrix(((0,)*3,)*3)
    for p,q in par:
        p,q=p-c0,q-c1
        for i in range(3):
            for j in range(3): A[i][j]+=p[i]*p[j]; B[i][j]+=q[i]*p[j]
    R=(B@A.inverted()).to_4x4(); R.translation=c1-R.to_3x3()@c0; return R
M=ajusta(par); I=M.inverted(); M3=M.to_3x3(); N3=M3.transposed(); print("ERRO CABECA",max((M@p-q).length for p,q in par)); o["cabeca"]=[x for l in M for x in l]
cores({"pele":"#a5694a","olho":"#ffffff"})
def bola(c,p,r): d=(Vector(c)-Vector(p)).length/r; return (1-d*d)**2 if d<1 else 0
def plano(x,z,cx,cz,rx,rz): d=((x-cx)/rx)**2+((z-cz)/rz)**2; return (1-d)**2 if d<1 else 0
def tabela(z,t):
    if z<=t[0][0]: return t[0][1]
    for (a,b),(c,d) in zip(t,t[1:]):
        if z<=c: return b+(d-b)*suave(a,c,z)
    return t[-1][1]
# ---------- boca fechada, com sorriso de canto: o lado esquerdo dela sobe mais
BZ=1.5812   # linha entre os labios na malha, antes de esculpir
LARGO=((1.500,1.06),(1.528,.99),(1.548,.985),(1.575,.99),(1.605,1.01),(1.640,1.02),(1.700,.985),(1.735,1.0))
DESCE=((1.500,-.001),(1.535,-.0055),(1.580,-.0050),(1.610,-.0082),(1.640,-.0022),(1.655,0))
OX,OZ=.0385,1.658; EX,EY,EZ,ER=.0378,-.1295,1.6580,.0216
def esculpe(b):
    c=b.copy(); frente=suave(-.05,-.10,c.y); s=1 if c.x>=0 else -1; x=abs(c.x); z=c.z; y=c.y; dx=dy=dz=0
    face=suave(.035,-.045,y); dx+=x*(tabela(z,LARGO)-1)*face; dz+=tabela(z,DESCE)*suave(.0,-.07,y)
    # Olhos amendoados; a bochecha que sobe no sorriso aperta um pouco por baixo.
    k=plano(x,z,OX,OZ,.036,.030)*frente; dx+=(x-OX)*.36*k; dz+=(z-OZ)*.40*k; dz+=(x-OX)*.19*k; dz-=.0050*k*suave(OZ-.001,OZ+.005,z); dz+=.0030*k*suave(OZ-.001,OZ-.009,z)
    dy-=.0062*plano(x,z,OX,OZ-.002,.054,.044)*frente
    # Sobrancelha: a direita dela sobe, a esquerda aperta.
    k=plano(x,z,.034,1.686,.044,.018)*frente; dy-=.0030*k; dz+=(.0010 if s<0 else -.0020)*k-.0050*k*suave(.050,.012,x)
    # Maca alta e redonda, mais cheia do lado que sorri.
    k=plano(x,z,.055,1.637,.030,.018)*suave(-.03,-.08,y); dx+=.0036*k; dy-=(.0056 if s>0 else .0050)*k; dz+=.0014*k
    k=plano(x,z,.050,1.594,.026,.026)*suave(-.03,-.08,y); dx-=.0012*k; dy+=.0022*k
    # Papo embaixo do olho e sulco do nariz ao canto da boca.
    k=plano(x,z,.036,1.6385,.024,.0070)*frente; dy-=.0006*k; k=plano(x,z,.0305+.35*(1.612-z),1.600,.0060,.026)*frente; dy+=.0009*k
    # Queixo quadrado e largo, com covinha.
    k=plano(x,z,.040,1.538,.026,.020)*suave(-.02,-.09,y); dx+=.0052*k; dy-=.0030*k
    k=plano(x,z,0,1.545,.024,.018)*suave(-.07,-.12,y); dy-=.0076*k; dy+=.0014*plano(x,z,0,1.541,.005,.008)*frente
    # Nariz quebrado: calombo no osso e a ponta para o lado.
    k=plano(x,z,0,1.652,.018,.020)*frente; dy-=.0050*k; c.x+=.0034*k; k=plano(x,z,0,1.618,.026,.022)*frente; c.x-=.0026*k; k=plano(x,z,0,1.615,.030,.020)*suave(-.125,-.145,y); dx+=x*.12*k; dz-=.0006*k; dy-=.0016*k
    # Boca: labio mais cheio, cantos para fora e para cima, e a marca do sorriso ao lado.
    k=plano(x,z,0,BZ,.030,.017)*frente; dz-=(z-BZ)*(-.10 if z>BZ else -.14)*k; dy-=.0012*k
    k=plano(x,z,.028,BZ+.001,.027,.024)*frente; dx+=(.0050 if s>0 else .0036)*k; dz+=(.0064 if s>0 else .0004)*k*suave(.004,.026,x)
    k=plano(x,z,.0385,BZ+.006,.010,.017)*frente; dy+=(.0017 if s>0 else .0010)*k
    k=suave(1.500,1.53,z)*suave(1.60,1.55,z)*suave(-.11,-.06,y); dx+=x*.03*k*(1-face*.6)
    c.x+=s*dx; c.y+=dy; c.z+=dz; return c
bm=bmesh.new(); bm.from_mesh(o.data); lb=bm.verts.layers.float_vector["base"]
def fino(v): b=I@v.co; return b.y<-.055 and 1.520<b.z<1.735 and abs(b.x)<.075
bmesh.ops.subdivide_edges(bm,edges=[e for e in bm.edges if all(fino(v) for v in e.verts)],cuts=3,use_grid_fill=True,smooth=.5); bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>4])
lr=bm.verts.layers.float_vector.new("rosto")
for v in bm.verts:
    b=I@v.co; v[lr]=b   # lugar antes de esculpir: a pintura do labio segue a malha
    if b.z>1.48: k=suave(1.48,1.505,b.z); v.co=v.co.lerp(M@esculpe(b),k)
bm.normal_update()
for v in bm.verts:
    b=I@v.co; s=1 if b.x>=0 else -1; C=Vector((s*EX,EY,EZ)); d=b-C; r=d.length
    if r<ER+.0011 and d.y<0 and (N3@v.normal).normalized().dot(d/r)>.25: v.co=M@(C+d/r*(ER+.0011))
# Pele em volta do canto da boca alisada; a linha entre os labios fica como esta.
viz=[(v,plano(abs(v[lr].x),v[lr].z,.034,BZ+.003,.016,.017)*suave(.0006,.0030,abs(v[lr].z-BZ)+max(0,abs(v[lr].x)-.027)*.6)) for v in bm.verts if v[lr].y<-.09 and abs(v[lr].z-BZ)<.03]; viz=[(v,min(1,k*2.2)) for v,k in viz if k>.01]
for _ in range(14):
    novo=[(v,v.co.lerp(sum((e.other_vert(v).co for e in v.link_edges),Vector())/len(v.link_edges),.5*k)) for v,k in viz]
    for v,c in novo: v.co=c
bm.normal_update(); bm.to_mesh(o.data); bm.free(); antes_=[Vector(d.vector) for d in o.data.attributes["rosto"].data]
# ---------- pele
PELE=linear("#a5694a"); SOMBRA=linear("#6b3d2c"); VERM=linear("#a5432f"); LABIO=linear("#7d3a34"); ESFUMA=linear("#2b1a1c"); PRETO=linear("#150d0c"); PELO=linear("#1d1311"); SARDA=linear("#7a4630"); RUGA=linear("#5c3324"); CICA=linear("#d39a7c"); RAIZ=linear("#2a1a16"); OURO=linear("#f2b32c"); VINHO=linear("#7c1230")
rnd=random.Random(11); SAR=[]
while len(SAR)<8:
    x=rnd.gauss(0,.045); z=rnd.gauss(1.640,.024)
    if abs(x)<.082 and 1.592<z<1.70: SAR.append((x,z,rnd.uniform(.0005,.00115)))
def seg(p,a,b): a,b=Vector(a),Vector(b); t=max(0,min(1,(p-a).dot(b-a)/(b-a).length_squared)); return (p-(a+(b-a)*t)).length,t
def linha(x,z,pts,larg):
    p=Vector((x,z)); m=0; n=len(pts)-1
    if all(abs(p.x-c[0])>.03 or abs(p.y-c[1])>.03 for c in pts): return 0
    for i in range(n): d,t=seg(p,pts[i],pts[i+1]); u=(i+t)/n; w=larg*(.25+.75*math.sin(math.pi*(.12+.8*u))); m=max(m,suave(w*1.1,w*.45,d))
    return m
def testa(ax,y):
    if y<-.055: return 1.733-.026*suave(.045,.075,ax)
    return 1.705+(1.645-1.705)*suave(-.055,-.030,y)+(1.585-1.645)*suave(.005,.075,y)
RU=[([(-.030,1.7040),(.0,1.7065),(.032,1.7030)],.0012,.40),([(.0055,1.6720),(.0065,1.6800),(.0052,1.6870)],.0014,.55)]
for sx in(1,-1): RU+=[([(sx*a,b) for a,b in q],l,f) for q,l,f in(([(.0650,1.6590),(.0710,1.6630),(.0760,1.6650)],.0012,.40),([(.0215,1.6160),(.0320,1.6020),(.0400,1.5860),(.0395,1.5760)],.0018,.50))]
def dentro_(x,z,P):
    """Distancia com sinal ate o contorno: positiva dentro."""
    d=9; dentro=False; n=len(P); p=Vector((x,z))
    for i in range(n):
        a,b=P[i],P[(i+1)%n]; d=min(d,seg(p,a,b)[0])
        if (a[1]>z)!=(b[1]>z) and x<(b[0]-a[0])*(z-a[1])/(b[1]-a[1])+a[0]: dentro=not dentro
    return d if dentro else -d
RUGAS=[([tuple(v.xy) for v in curva([Vector((*a,0)) for a in q],8)],l,f) for q,l,f in RU]
def pele(v):
    c=v.co; b=I@c; x,y,z=b; ax=abs(x); m=Vector((ax,y,z)); n=noise.noise(c*26); cor=mistura(PELE,SOMBRA,.08+.16*n)
    if z>1.50:
        fr=suave(-.06,-.10,y)
        cor=mistura(cor,VERM,.50*bola(b,(0,-.170,1.622),.030)+.46*bola(m,(.050,-.128,1.622),.036)+.35*bola(m,(.080,-.0,1.65),.03)); cor=mistura(cor,SOMBRA,.45*bola(m,(.060,-.075,1.585),.044)+.35*plano(ax,z,.036,1.646,.022,.009)*fr+.40*plano(ax,z,.034,1.676,.026,.010)*fr)
        cor=mistura(cor,SOMBRA,.45*plano(ax,z,.036,1.645,.027,.012)*fr)
        if y<-.045:
            f=max((suave(r*1.25,r*.55,math.hypot(x-a,z-h)) for a,h,r in SAR),default=0); cor=mistura(cor,SARDA,.50*f)
        if y<-.10:
            # Labio pintado no lugar que ele tinha na malha lisa, para seguir o sorriso.
            q=antes_[v.index]; qx,qz=abs(q.x),q.z; top=BZ+.0088*max(0,1-(qx/.0275)**2)-.0020*max(0,1-qx/.005); bot=BZ-.0112*max(0,1-(qx/.0258)**2)**.7
            cor=mistura(cor,LABIO,.86*suave(.0288,.0258,qx)*suave(top+.0012,top-.0008,qz)*suave(bot-.0012,bot+.0008,qz))
            cor=mistura(cor,linear("#3d1614"),.80*suave(.0014,.0003,abs(qz-BZ))*suave(.0305,.0265,qx))
            cor=mistura(cor,SOMBRA,(.55 if x>0 else .30)*bola(Vector((qx,0,qz)),(.0325,0,BZ+.001),.0075))
            # Sombra leve na palpebra e risco grosso nos cilios de cima.
            ex,ez=ax-EX,z-EZ; ez-=.16*ex; r_=math.hypot(ex/(.029 if ex>0 else .025),ez/(.0190 if ez>0 else .0140)); cor=mistura(cor,ESFUMA,.50*suave(1.0,.50,r_)*(1 if ez>0 else .45))
            gap=(m-Vector((EX,EY,EZ))).length-ER; fora_=suave(EX-.012,EX+.018,ax); cor=mistura(cor,PRETO,(lambda c_,k_:c_[1]+(c_[0]-c_[1])*k_)((.74*suave(.0036+.0010*fora_,.0027+.0016*fora_,gap),.60*suave(.0024,.0013,gap)),suave(-.0016,.0016,z-(EZ-.001+.16*(ax-EX))))*suave(.028,.024,abs(ax-EX)))
            h=.0030 if x<0 else -.0016; e=linha(ax,z,[(.0125,1.6712+h*.3),(.027,1.6782+h*.8),(.0455,1.6858+h),(.0640,1.6800+h*.6)],.0066); cor=mistura(cor,PELO,min(1,.95*e*(1+.12*noise.noise(Vector((x*420,z*170,0))))))
            cor=mistura(cor,PRETO,.85*linha(ax,z,[(.0565,1.6600),(.0600,1.6622),(.0625,1.6650)],.0017))
            # Rugas: testa, pe de galinha, entre as sobrancelhas, papo do olho, sulco do sorriso e labio.
            for q,l,f in RUGAS: cor=mistura(cor,SOMBRA,.62*f*linha(x,z,q,l*3.4)); cor=mistura(cor,RUGA,.50*f*linha(x,z,q,l*.9))
            # Sobrancelha cortada e risco velho no queixo.
            for q,l in(([(.047,1.6960),(.0445,1.6820),(.0425,1.6760)],.0024),([(-.020,1.5560),(-.013,1.5420),(-.010,1.5320)],.0020)): cor=mistura(cor,SOMBRA,.5*linha(x,z,q,l*2)); cor=mistura(cor,CICA,.9*linha(x,z,q,l))
        if y<-.02:
            # Pintura de ringue: raio de ouro por cima do olho direito dela e duas pontas sob o esquerdo, ja gastos de suor.
            gasto=suave(-.42,.02,noise.noise(Vector((x*95,y*95,z*70)))+.35*noise.noise(Vector((x*320,y*320,z*320)))); f_=-9
            R_=[(-.022,1.7300),(-.056,1.7300),(-.0640,1.6700),(-.0450,1.6730),(-.0530,1.6300),(-.0300,1.5880),(-.0330,1.6420),(-.0150,1.6500),(-.0250,1.6780)]
            f_=max(f_,dentro_(x,z,R_)); f_=max(f_,dentro_(x,z,[(.0190,1.6390),(.0350,1.6345),(.0330,1.5940)]),dentro_(x,z,[(.0400,1.6345),(.0580,1.6400),(.0520,1.6040)]))
            borda=max(0,f_); vivo=suave(0,.0014,borda); olho_=suave(.0014,.0030,(m-Vector((EX,EY,EZ))).length-ER)
            cor=mistura(cor,VINHO,.55*suave(-.0030,-.0008,f_)*gasto*olho_*(1-vivo)); cor=mistura(cor,OURO,.93*vivo*gasto*olho_)
            if ax-EX>-.03 and y<-.10: cor=mistura(cor,PRETO,.85*suave(.0030,.0018,(m-Vector((EX,EY,EZ))).length-ER)*suave(-.0016,.0016,z-(EZ-.001+.16*(ax-EX)))*suave(.028,.024,abs(ax-EX)))
        t=testa(ax,y); cor=mistura(cor,RAIZ,(.62+.25*noise.noise(c*700))*suave(t-.002,t+.006+.004*n,z)*(0 if(ax>.070 and -.045<y<.012 and z<1.665) else 1))
    else:
        cor=mistura(cor,VERM,.32*suave(.92,.86,c.z)*(ax>.3)+.30*bola(Vector((abs(c.x),c.y,c.z)),(.20,-.01,1.47),.09)+.20*bola(Vector((abs(c.x),c.y,c.z)),(.300,.045,1.18),.05))
        s_=noise.noise(c*110); cor=mistura(cor,SARDA,.22*suave(.34,.50,s_)); cor=mistura(cor,SOMBRA,.25*suave(.1,.5,noise.noise(Vector((c.x*30,c.y*30,c.z*120)))))
    return cor
pinta(o,["pele"]); colore(o,pele)
# ---------- olhos de gelo
for s in(1,-1):
    b=bmesh.new(); bmesh.ops.create_uvsphere(b,u_segments=64,v_segments=48,radius=ER); b.verts.index_update()
    e=obj("olho",[v.co.copy() for v in b.verts],[[v.index for v in f.verts] for f in b.faces],"olho"); b.free(); alvo=Vector((.03*s,-1,-.02)).normalized(); e.data.transform(Vector((0,0,1)).rotation_difference(alvo).to_matrix().to_4x4())
    def cor(v,alvo=alvo):
        a=math.degrees(v.co.normalized().angle(alvo)); n=noise.noise(v.co*600)
        if a<8.8: return linear("#0c0706")
        if a<21.5: return mistura(linear("#e8a33a"),linear("#7a3c12"),min(1,max(0,(a-10)/13+.35*n)))
        if a<24.2: return linear("#2a1206")
        return mistura(linear("#f6efe6"),linear("#d09a8e"),.5*suave(34,62,a))
    colore(e,cor); e.data.transform(M@Matrix.Translation((s*EX,EY,EZ)))
    r=Vector((-.0050,-.0204,.0040)); br=bmesh.new(); bmesh.ops.create_uvsphere(br,u_segments=12,v_segments=8,radius=.0022); br.verts.index_update(); q=obj("brilho",[M@(v.co+r+Vector((s*EX,EY,EZ))) for v in br.verts],[[v.index for v in f.verts] for f in br.faces],"olho"); colore(q,lambda v:(1,1,1))
print("PRONTO rosto",len(o.data.vertices)); bpy.ops.wm.save_as_mainfile(filepath=A_+"/heroi.blend",compress=True)
