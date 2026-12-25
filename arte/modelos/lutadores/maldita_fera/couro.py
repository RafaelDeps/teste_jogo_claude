"""Etapa 2: couro cinza rachado, com a brasa por dentro. Abre corpo.blend, tira a cabeca (a caveira entra no lugar) e grava heroi.blend."""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[A_,A_+"/../oficina"]
from desenho import *
from mathutils.kdtree import KDTree
bpy.ops.wm.open_mainfile(filepath=A_+"/corpo.blend"); o=bpy.data.objects["corpo"]; cores({"pele":"#57525c","aceso":"#ff3a14"})
B_={b.name:(b.head_local.copy(),b.tail_local.copy()) for b in bpy.data.objects["esqueleto"].data.bones}; ZP=B_["pescoco"][0].z; ZC=B_["cintura"][0].z
grupo={g.index:g.name for g in o.vertex_groups}; dono={v.index:grupo[max(v.groups,key=lambda g:g.weight).group] if v.groups else "" for v in o.data.vertices}
bm=bmesh.new(); bm.from_mesh(o.data); bm.verts.ensure_lookup_table(); mao=lambda v:dono.get(v.index,"").startswith(("mao","pe"))
bmesh.ops.subdivide_edges(bm,edges=[x for x in bm.edges if x.calc_length()>.010 and not mao(x.verts[0])],cuts=1,use_grid_fill=True,smooth=.5); bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>4]); bmesh.ops.subdivide_edges(bm,edges=[x for x in bm.edges if x.calc_length()>.0085],cuts=1,use_grid_fill=True,smooth=.5); bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>4])
bmesh.ops.delete(bm,geom=[v for v in bm.verts if v.co.z>ZP+.075-.25*(v.co.y) and abs(v.co.x)<.14],context='VERTS'); bm.to_mesh(o.data); bm.free()
ar=arvore(o); r_=random.Random(21); u_=r_.uniform; R=[]
def racha(p,rumo,comp,larg,galho=0):
    """Risco que anda pela pele em quebras secas, afinando; de vez em quando solta um galho."""
    h=ar.find_nearest(Vector(p)); q,n=h[0],h[1]; d=(Vector(rumo)-n*Vector(rumo).dot(n)).normalized(); P=[(q.copy(),larg)]; L=0; passo=.021
    while L<comp:
        T=(d+n.cross(d)*u_(-.95,.95)).normalized(); h=ar.find_nearest(q+T*passo*u_(.7,1.4)); L+=passo; q,n=h[0],h[1]; d=(d*.85+T*.35); d=(d-n*d.dot(n)).normalized(); P.append((q.copy(),larg*max(.18,1-.82*L/comp)))
        if galho and comp>.09 and r_.random()<.24 and L>comp*.15: racha(q,(d*.5+n.cross(d)*r_.choice((-1,1))),comp*.42,larg*.62,galho-1)
    R.append(P)
for s in(1,-1):
    A,B=B_["braco.L"]; F,G=B_["antebraco.L"]; m=lambda v:Vector((v.x*s,v.y,v.z)); da=m(B-A).normalized(); df=m(G-F).normalized()
    racha(m(A)+Vector((s*.05,-.09,.02)),da+Vector((0,-.2,0)),.40,.0062,2); racha(m(A.lerp(B,.3))+Vector((s*.09,.03,0)),da,.34,.0052,1); racha(m(F.lerp(G,.05))+Vector((s*.07,-.04,0)),df,.36,.0066,2); racha(m(F.lerp(G,.15))+Vector((-s*.05,-.08,0)),df,.28,.0050,1); racha(m(F.lerp(G,.1))+Vector((0,.10,0)),df,.30,.0052,1)
    C,D=B_["coxa.L"]; dc=m(D-C).normalized(); racha(m(C.lerp(D,.30))+Vector((s*.02,-.15,0)),dc+Vector((s*.2,0,0)),.30,.0056,2); racha(m(D)+Vector((s*.03,-.10,-.04)),(0,0,-1),.30,.0052,1); racha(m(D)+Vector((s*.09,.03,.10)),(0,0,-1),.36,.0050,1)
    racha((s*.05,-.25,ZP-.10),(s*.5,0,-1),.34,.0070,2); racha((s*.10,.25,ZP-.10),(-s*.1,0,-1),.42,.0062,2); racha((s*.17,-.05,ZC+.16),(-s*.25,-.3,-1),.24,.0050,1)
racha((.01,-.25,ZP-.20),(0,0,-1),.40,.0078,2)
pts=[]
for P in R:
    for (a,la),(b,lb) in zip(P,P[1:]):
        for k in range(4): pts.append((a.lerp(b,k/4),la+(lb-la)*k/4))
kd=KDTree(len(pts)); [kd.insert(p,i) for i,(p,_) in enumerate(pts)]; kd.balance()
def dist(c):
    _,i,d=kd.find(c); return d,pts[i][1]
# Relevo: a beira da racha levanta e o fundo desce; placas secas no ombro, no antebraco e na coxa.
bm=bmesh.new(); bm.from_mesh(o.data); bm.normal_update(); bm.verts.ensure_lookup_table(); PL=[]
def placas(c):
    x=abs(c.x); a=suave(.19,.30,x)*suave(.62,.52,x)+.7*suave(ZC-.12,ZC-.24,c.z)*suave(.45,.65,c.z)*suave(.25,.15,x)*suave(.06,-.02,c.y)+.8*suave(.02,.10,c.y)*suave(ZC+.05,ZC+.2,c.z); return min(1,a)
for v in bm.verts:
    c=v.co; d,w=dist(c); g,_=noise.voronoi(Vector((c.x*21,c.y*21,c.z*15))); vao=suave(.16,.0,g[1]-g[0]); p=placas(c); PL.append((vao*p,d,w))
    h=-.0050*vao*p+.0016*p*noise.noise(c*60)-.0068*suave(w*1.5,w*.4,d)+.0042*math.exp(-((d-w*2.3)/(w*1.1))**2)+.0022*noise.noise(c*18); v.co+=v.normal*h*(.25 if v.co.z<.12 or x_(v.co) else 1) if (x_:=lambda q:abs(q.x)>.60) else Vector()
bm.to_mesh(o.data); bm.free()
C1,C2,C3,FU,VI,LA=(linear(h) for h in("#6a6470","#453f4b","#8b8488","#17121a","#7a1510","#ff5a1e"))
def cor(v):
    vao,d,w=PL[v.index]; c=v.co; n=noise.noise(c*11); f=noise.noise(c*46); q=mistura(C1,C2,min(1,max(0,.40+.8*n+.25*f))); q=mistura(q,C3,.45*suave(.1,.5,noise.noise(c*7+Vector((5,0,2)))))
    q=mistura(q,FU,.72*vao); esc=max(suave(.46,.66,abs(c.x)),suave(.42,.10,c.z)); q=mistura(q,FU,.72*esc)     # maos e pes de carvao
    q=mistura(q,VI,.70*suave(w*6.5,w*1.2,d)); q=mistura(q,FU,.55*math.exp(-((d-w*2.2)/(w*1.0))**2)); return mistura(q,LA,suave(w*1.5,w*.7,d))
pinta(o,["pele"]); colore(o,cor); a2=arvore(o)
for P in R:
    c=[p for p,_ in P]; n=len(c)*3; cc=curva(c,n); vs=[]; fs=[]
    for i,p in enumerate(cc):
        w=P[min(len(P)-1,i//3)][1]*.80*(1 if 0<i<n else .15); h=a2.find_nearest(p); T=(cc[min(n,i+1)]-cc[max(0,i-1)]).normalized(); N=h[1]; B=T.cross(N).normalized()
        for u in(-1,0,1): q=a2.find_nearest(h[0]+B*w*u); vs.append(q[0]+q[1]*(.0022 if u==0 else -.0004))
        if i: k=3*i; fs+=[(k-3,k-2,k+1,k),(k-2,k-1,k+2,k+1)]
    obj("brasa",vs,fs,"aceso")
print("PRONTO couro",len(o.data.vertices),"rachas",len(R)); bpy.ops.wm.save_as_mainfile(filepath=A_+"/heroi.blend",compress=True)
