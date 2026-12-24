"""Costuras, marcas, bordados, cordas, faixas e acabamento de pano: usado nas etapas finais."""
from comum import *
from mathutils import noise
import random
rnd=random.Random(3); FR,TR=Vector((0,1,0)),Vector((0,-1,0))
class Fora:
    """So o lado de fora de um pano sem espessura, com a normal sempre apontando para longe da pele."""
    def __init__(s,arv,pele): s.a=arv; s.p=pele
    def _v(s,h):
        if h[0] is None: return h
        q=s.p.find_nearest(h[0]); return (h[0],h[1] if h[1].dot(q[1])>=0 else -h[1],h[2],h[3])
    def find_nearest(s,p,*k): return s._v(s.a.find_nearest(p,*k))
    def ray_cast(s,*k): return s._v(s.a.ray_cast(*k))
def raio(arv,p,d,ate=2.0):
    h=arv.ray_cast(p,d,ate); return (h[0],h[1]) if h[0] else (None,None)
def traz(pasta,*nomes):
    for p in nomes:
        with bpy.data.libraries.load(pasta+f"p_{p}.blend") as (a,b): b.objects=[p]
        bpy.context.scene.collection.objects.link(b.objects[0])
def apaga(o,fora):
    bm=bmesh.new(); bm.from_mesh(o.data); bmesh.ops.delete(bm,geom=[v for v in bm.verts if fora(v)],context='VERTS'); bm.to_mesh(o.data); bm.free()
def grossura(o,mats,esp,sub=0,offset=-1,rim=0):
    pinta(o,mats); bm=bmesh.new(); bm.from_mesh(o.data); bmesh.ops.recalc_face_normals(bm,faces=bm.faces); c=sum((f.calc_center_median() for f in bm.faces),Vector())/len(bm.faces)
    if sum((f.calc_center_median()-c).normalized().dot(f.normal)*f.calc_area() for f in bm.faces)<0: bmesh.ops.reverse_faces(bm,faces=bm.faces)
    bm.to_mesh(o.data); bm.free()
    if sub: mod(o,'SUBSURF',levels=sub)
    mod(o,'SOLIDIFY',thickness=esp,offset=offset,material_offset=1 if len(mats)>1 else 0,material_offset_rim=rim)
    for p in o.data.polygons: p.use_smooth=True
def sem_forro(o,perto=.035,mat=1):
    """Tira o forro que ninguem ve (longe da borda): ele furava o pano nas pregas fundas."""
    bm=bmesh.new(); bm.from_mesh(o.data); bm.faces.ensure_lookup_table(); from mathutils.kdtree import KDTree
    B=[v.co.copy() for v in bm.verts if len({f.material_index for f in v.link_faces})>1]; kd=KDTree(len(B)); [kd.insert(c,i) for i,c in enumerate(B)]; kd.balance()
    bmesh.ops.delete(bm,geom=[f for f in bm.faces if f.material_index==mat and kd.find(f.calc_center_median())[2]>perto],context='FACES'); bm.to_mesh(o.data); bm.free()
def fita(pts,arv,larg,mat,alto=.0012,passo=.006,treme=.0,longe=.03,afina=True,nome="risco",n=0,lados=5,bate=0):
    """Traco que segue a pele ou o pano mais proximo; some onde a superficie esta longe (o bordado e cortado pela borda)."""
    pts=[Vector(p) for p in pts]; comp=sum((a-b).length for a,b in zip(pts,pts[1:])); n=n or max(4,int(comp/passo)); c=curva(pts,n) if len(pts)>2 else [pts[0].lerp(pts[1],i/n) for i in range(n+1)]
    s=rnd.random()*50; H=[]
    for i,p in enumerate(c):
        if treme: p=p+Vector((noise.noise(Vector((i*.4,s,0))),noise.noise(Vector((s,i*.4,0))),noise.noise(Vector((0,s,i*.4)))))*treme
        h=arv.find_nearest(p); H.append((h[0],h[1]) if h[0] and (h[0]-p).length<longe else None)
    vs=[];fs=[];ant=None; m=len(H)-1
    for i,h in enumerate(H):
        lin=None
        if h:
            a=H[max(0,i-1)] or h; b=H[min(m,i+1)] or h; T=(b[0]-a[0])
            if T.length>1e-6:
                T.normalize(); N=h[1]; B=T.cross(N).normalized(); w=larg*(1 if not afina else(.75+.25*math.sin(i*1.3+s))*(1 if 0<i<m else .45)); lin=[]
                for k in range(lados):
                    u=2*k/(lados-1)-1; q=arv.find_nearest(h[0]+B*w*u); lin.append(q[0]+q[1]*(alto*(1-bate*abs(u)) if abs(u)<.95 else .0001))
        if lin and ant and max((x-y).length for x,y in zip(lin,ant))>.05: ant=None
        if lin:
            b_=len(vs); vs+=lin
            if ant: fs+=[(b_-lados+k,b_-lados+k+1,b_+k+1,b_+k) for k in range(lados-1)]
        ant=lin
    return obj(nome,vs,fs,mat) if fs else None
def corda(pts,r,mat,passo=.0045,volta=.030,nome="corda",suaviza=True):
    """Corda torcida de tres pernas ao longo de uma curva."""
    pts=[Vector(p) for p in pts]; comp=sum((a-b).length for a,b in zip(pts,pts[1:])); n=max(6,int(comp/passo)); c=curva(pts,n) if len(pts)>2 else [pts[0].lerp(pts[1],i/n) for i in range(n+1)]; A=[]; X=None
    for i,p in enumerate(c):
        T=(c[min(n,i+1)]-c[max(0,i-1)]).normalized(); X=(X-T*X.dot(T)).normalized() if X else T.orthogonal().normalized(); Y=T.cross(X); g=math.tau*comp*i/n/volta/3; A.append([p+(X*math.cos(a)+Y*math.sin(a))*r*(1+.20*math.cos(3*(a-g))) for a in[math.tau*k/12 for k in range(12)]])
    return loft(nome,A,mat,tampa=True)
def fio(pts,r,mat,n=20,nome="fio",m=8):
    c=curva(pts,n) if len(pts)>2 else [Vector(pts[0]).lerp(Vector(pts[1]),i/n) for i in range(n+1)]; A=[]
    for i,p in enumerate(c): T=(c[min(n,i+1)]-c[max(0,i-1)]).normalized(); A.append(anel(base(p,T,(.13,.3,1)),r(i/n) if callable(r) else r,r(i/n) if callable(r) else r,m))
    return loft(nome,A,mat,tampa=True)
def torno(perfil,mat,M,n=36,nome="torno",f=None):
    """Peca torneada: perfil em (raio, altura)."""
    A=[[M@Vector((r*math.cos(a)*(f(a,h) if f else 1),r*math.sin(a)*(f(a,h) if f else 1),h)) for a in[math.tau*k/n for k in range(n)]] for r,h in perfil]; return loft(nome,A,mat,tampa=True)
def cintura(z,cy,arvs,n=96,alt=.018,longe=.5):
    """Raio do contorno em volta da cintura, sem reentrancias."""
    R=[]
    for i in range(n):
        a=math.tau*i/n; d=Vector((math.sin(a),-math.cos(a),0)); r=0
        for ar in arvs:
            for dz in(-alt,0,alt):
                h=ar.ray_cast(Vector((0,cy,z+dz))+d*longe,-d,longe)[0]
                if h: r=max(r,(h-Vector((0,cy,z+dz))).length)
        R.append(r)
    R=[max(R[(i+k)%n] for k in(-2,-1,0,1,2)) for i in range(n)]
    for _ in range(8): R=[(R[i-1]+2*R[i]+R[(i+1)%n])/4 for i in range(n)]
    return R
def na_cintura(R,cy,z,g,mais): 
    n=len(R); k=(g%360)/360*n; i=int(k)%n; r=R[i]+(R[(i+1)%n]-R[i])*(k-int(k)); a=math.radians(g); return Vector((0,cy,z))+Vector((math.sin(a),-math.cos(a),0))*(r+mais)
def voltas(arv,c,eixo,incl,giro,larg,folga,mat,ate=.12,n=48,max_=1.45,nome="faixa",onda=.0009):
    """Uma volta de faixa em torno do eixo, encostada no que houver embaixo."""
    E=eixo.normalized(); X=E.cross(Vector((0,1,0))).normalized(); Y=E.cross(X); A=[]; R=[]
    for i in range(n):
        a=math.tau*i/n; d=X*math.cos(a)+Y*math.sin(a); s=E*math.sin(a+giro)*incl; h=arv.ray_cast(c+s*.6,d,ate); R.append((h[0]-(c+s*.6)).length if h[0] else None)
    b=sorted(x for x in R if x); md=b[len(b)//2]; R=[min(x or md,md*max_) for x in R]
    for _ in range(2): R=[max(R[i],(R[i-1]+R[i]*2+R[(i+1)%n])/4) for i in range(n)]
    for i in range(n+1):
        a=math.tau*(i%n)/n; d=X*math.cos(a)+Y*math.sin(a); s=E*math.sin(a+giro)*incl; q=c+s*.6; k=R[i%n]+folga+onda*math.sin(5*a+giro*3)
        A.append([q+d*(k-.004)-E*larg,q+d*(k+.0012)-E*larg*.94,q+d*(k+.0026)-E*larg*.55,q+d*(k+.0016),q+d*(k+.0027)+E*larg*.50,q+d*(k+.0012)+E*larg*.94,q+d*(k-.004)+E*larg])
    return loft(nome,A,mat,fecha=False)
def bordas(o):
    """Lacos de borda da malha, em ordem."""
    bm=bmesh.new(); bm.from_mesh(o.data); viz={}
    for e in bm.edges:
        if e.is_boundary: a,b=e.verts; viz.setdefault(a.index,[]).append(b.index); viz.setdefault(b.index,[]).append(a.index)
    co={i:bm.verts[i].co.copy() for i in viz} if not bm.verts.ensure_lookup_table() else {}; bm.free(); L=[]; falta=set(viz)
    while falta:
        i=falta.pop(); l=[i]; 
        while True:
            p=[j for j in viz[l[-1]] if j in falta]
            if not p: break
            falta.discard(p[0]); l.append(p[0])
        if len(l)>12: L.append([co[i] for i in l])
    return sorted(L,key=len,reverse=True)
def reparte(l,n,fecha=True):
    """n pontos igualmente espacados ao longo do laco."""
    l=l+[l[0]] if fecha else l; D=[0]
    for a,b in zip(l,l[1:]): D.append(D[-1]+(a-b).length)
    r=[];j=0
    for k in range(n if fecha else n+1):
        s=D[-1]*k/n
        while j<len(D)-2 and D[j+1]<s: j+=1
        r.append(l[j].lerp(l[j+1],(s-D[j])/max(1e-9,D[j+1]-D[j])))
    return r
def debrum(l,arv,dentro,larg,mat,alto=.0035,esp=.003,passos=6,fecha=True,nome="debrum",alisa=3):
    """Barra de pano dobrada sobre a borda. dentro(p, T, N): sinal do lado onde ha pano."""
    n=len(l)
    for _ in range(alisa): l=[(l[(i-1)%n]+2*l[i]+l[(i+1)%n])/4 if fecha or 0<i<n-1 else l[i] for i in range(n)]
    A=[]
    for i,p in enumerate(l):
        T=(l[(i+1)%n]-l[i-1] if fecha else l[min(n-1,i+1)]-l[max(0,i-1)]).normalized(); h=arv.find_nearest(p); N=h[1]; B=T.cross(N).normalized(); B=B if dentro(p,B) else -B; lin=[p-N*(alto+esp),p-B*.0035]
        for k in range(passos):
            q=arv.find_nearest(p+B*(larg*k/(passos-1))); lin.append(q[0]+(q[1] if q[1].dot(N)>0 else -q[1])*(alto if k<passos-1 else .0004)+(-B*.002 if k==0 else Vector()))
        A.append(lin)
    # Alisa entre vizinhos para a barra nao serrilhar.
    for _ in range(2): A=[[(A[(i-1)%n][k]+2*A[i][k]+A[(i+1)%n][k])/4 if fecha or 0<i<n-1 else A[i][k] for k in range(len(A[i]))] for i in range(n)]
    if fecha: A.append(A[0])
    return loft(nome,A,mat,fecha=False)
def junta_arv(*os_):
    """Uma arvore so para varias pecas."""
    vs=[];ps=[]
    for o in os_: b=len(vs); vs+=[v.co.copy() for v in o.data.vertices]; ps+=[tuple(i+b for i in p.vertices) for p in o.data.polygons]
    return BVHTree.FromPolygons(vs,ps)
def par(f):
    """Faz a peca no lado esquerdo e espelha."""
    antes={o.name for o in bpy.context.scene.objects}; f(); novos=[o for o in bpy.context.scene.objects if o.name not in antes and o.type=='MESH']
    return novos+[espelha(o) for o in novos]
def estampa(P,arv,d,X,Y,o_,mat,alto=.0030,pico=.0,nome="estrela",aneis=7,mult=8,longe=.12):
    """Chapa com contorno P (em X,Y a partir de o_), assentada na superficie que d encontra."""
    L=[Vector((*p,0)) for p in P]; Q=[]
    for a,b in zip(L,L[1:]+L[:1]): Q+=[a.lerp(b,k/mult) for k in range(mult)]
    # O meio e o ponto que enxerga todas as beiras: assim um contorno com reentrancia nao se cruza ao encolher.
    ar=sum(p.x*q.y-q.x*p.y for p,q in zip(L,L[1:]+L[:1])); sg=1 if ar>0 else -1; E=[(p,Vector((-(q-p).y,(q-p).x,0)).normalized()*sg) for p,q in zip(L,L[1:]+L[:1])]; x0,x1,y0,y1=min(p.x for p in L),max(p.x for p in L),min(p.y for p in L),max(p.y for p in L)
    m=max((Vector((x0+(x1-x0)*i/24,y0+(y1-y0)*j/24,0)) for i in range(25) for j in range(25)),key=lambda c:min((c-p).dot(n) for p,n in E)); A=[]
    for s,h in [(1.0,-.0015),(1.0,alto*.75),(.96,alto)]+[(.96*(1-k/aneis),alto+pico*k/aneis) for k in range(1,aneis+1)]:
        l=[]
        for q_ in Q:
            q2=m+(q_-m)*max(s,.002); p=o_+X*q2.x+Y*q2.y; h_=arv.ray_cast(p-d*longe,d,longe+.2); l.append((h_[0] if h_[0] else p)-d*h)
        A.append(l)
    return loft(nome,A,mat)
