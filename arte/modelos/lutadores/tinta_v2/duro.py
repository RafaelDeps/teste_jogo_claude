"""Etapa final: veste os panos e faz lapela, botoes, cinto, botas, faixa, braco de tinta e rabiscos. Grava pronto.blend."""
import sys, os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from comum import *
from cabelo import cabelo
from mathutils import noise
import random
bpy.ops.wm.open_mainfile(filepath=P+"heroi.blend"); sc=bpy.context.scene; corpo=bpy.data.objects["corpo"]; rnd=random.Random(3)
cores({"fraque":"#d9d0bf","fraque2":"#c4b9a6","forro":"#8f8799","regata":"#1d1a20","calca":"#2a2830","costura":"#15131a","couro":"#231f24","couro2":"#39313a","sola":"#4a423f","metal":"#9b98a3","faixa":"#d8ccb6","tinta":"#f0247f","tinta2":"#ff5aa6","lima":"#a4d837","roxo":"#8f45c9","pele":"#d29a78","olho":"#ffffff","cabelo":"#1a151f","corda":"#0f0d12"})
for p in("calca","regata","fraque","cauda"):
    with bpy.data.libraries.load(P+f"p_{p}.blend") as (a,b): b.objects=[p]
    sc.collection.objects.link(b.objects[0])
O=bpy.data.objects; ossos={b.name:(b.head_local.copy(),b.tail_local.copy()) for b in O["esqueleto"].data.bones}
bpy.context.view_layer.update(); pele=arvore(corpo)
def apaga(o,fora):
    bm=bmesh.new(); bm.from_mesh(o.data); bmesh.ops.delete(bm,geom=[v for v in bm.verts if fora(v)],context='VERTS'); bm.to_mesh(o.data); bm.free()
def grossura(o,mats,esp,sub=0,offset=-1,rim=0):
    pinta(o,mats); bm=bmesh.new(); bm.from_mesh(o.data); bmesh.ops.recalc_face_normals(bm,faces=bm.faces); c=sum((f.calc_center_median() for f in bm.faces),Vector())/len(bm.faces)
    if sum((f.calc_center_median()-c).normalized().dot(f.normal)*f.calc_area() for f in bm.faces)<0: bmesh.ops.reverse_faces(bm,faces=bm.faces)
    bm.to_mesh(o.data); bm.free()
    if sub: mod(o,'SUBSURF',levels=sub)
    mod(o,'SOLIDIFY',thickness=esp,offset=offset,material_offset=1 if len(mats)>1 else 0,material_offset_rim=rim)
    for p in o.data.polygons: p.use_smooth=True
# ---------- panos: a cauda nasce de dentro da costura da cintura
fr,ca,re,cl=O["fraque"],O["cauda"],O["regata"],O["calca"]; af=arvore(fr)
for v in fr.data.vertices:
    # Cintura menos apertada: o fraque cai reto, nao e espartilho.
    c=v.co; k=math.exp(-((c.z-1.165)/.062)**2); c.x*=1+.085*k; c.y+=.010*k*suave(.0,.05,c.y)
af=arvore(fr)
for v in ca.data.vertices:
    c=v.co; k=suave(1.075,1.125,c.z)
    if k>0:
        d=Vector((c.x,c.y+.014,0)); d.normalize(); h=af.ray_cast(Vector((0,-.014,max(c.z,1.128))),d)
        if h[0]: alvo=h[0]+d*.0035; c.x+=(alvo.x-c.x)*k; c.y+=(alvo.y-c.y)*k
mod(ca,'SMOOTH',factor=.4,iterations=2)
# Fraque e cauda passam por cima do cinto.
def aperta(z,cy,folga,arvs,n=80):
    R=[]
    for i in range(n):
        a=math.tau*i/n; d=Vector((math.sin(a),-math.cos(a),0)); r=0
        for ar in arvs:
            for dz in(-.018,0,.018):
                h=ar.ray_cast(Vector((0,cy,z+dz))+d*.5,-d,.5)[0]
                if h: r=max(r,(h-Vector((0,cy,z+dz))).length)
        R.append(r+folga)
    R=[max(R[(i+k)%n] for k in(-2,-1,0,1,2)) for i in range(n)]
    for _ in range(8): R=[(R[i-1]+2*R[i]+R[(i+1)%n])/4 for i in range(n)]
    return R
R0=aperta(1.052,-.012,.0205,[arvore(cl)])
for o in(fr,ca):
    for v in o.data.vertices:
        c=v.co; k=suave(.93,1.025,c.z)*suave(1.165,1.078,c.z)
        if k>0:
            q=Vector((c.x,c.y+.012,0)); a=(math.atan2(q.x,-q.y)%math.tau)/math.tau*80; i=int(a)%80; m=R0[i]+(R0[(i+1)%80]-R0[i])*(a-int(a))
            if q.length<m: q*=1+(m/q.length-1)*k; c.x,c.y=q.x,q.y-.012
    mod(o,'SMOOTH',factor=.4,iterations=2)
# Dobras de uso na calca: joelho, virilha e canela.
bm=bmesh.new(); bm.from_mesh(cl.data); bmesh.ops.subdivide_edges(bm,edges=bm.edges,cuts=1,use_grid_fill=True,smooth=1); bm.normal_update()
for v in bm.verts:
    c=v.co; s=1 if c.x>0 else -1; x=c.x*s; o_=2.2*noise.noise(Vector((c.x*5,c.y*5,c.z*4)))
    k=.0058*math.exp(-((c.z-.565)/.055)**2)*(1 if c.y>.0 else .45); a=math.sin(c.z*120+x*22+o_)*k
    a+=.0050*math.exp(-((c.z-.915)/.05)**2)*suave(.16,.03,x)*math.sin(c.z*95-x*85+o_)
    a+=.0040*math.exp(-((c.z-.76)/.12)**2)*math.sin(c.z*38+x*45*(1 if c.y<0 else -1)+o_*1.6)
    v.co+=v.normal*a
bm.to_mesh(cl.data); bm.free()
bm=bmesh.new(); bm.from_mesh(fr.data); PESCOCO=[v.co.copy() for v in bm.verts if v.is_boundary and v.co.z>1.465 and abs(v.co.x)<.128]; bm.free()
# O que fica escondido debaixo de outra peca sai, para nao furar.
def coberto(arv,v,ate): h=arv.ray_cast(v.co-v.normal*.004,v.normal,ate); return h[0] is not None
def folga_beira(o,arv,ate):
    bm=bmesh.new(); bm.from_mesh(o.data); bm.normal_update(); c={v for v in bm.verts if coberto(arv,v,ate)}
    dentro={v for v in c if all(e.other_vert(v) in c and all(g.other_vert(e.other_vert(v)) in c for g in e.other_vert(v).link_edges) for e in v.link_edges)}
    for v in c-dentro: v.co-=v.normal*.003
    bmesh.ops.delete(bm,geom=list(dentro),context='VERTS'); bm.to_mesh(o.data); bm.free()
def poe_dentro(o,arv,d):
    """Empurra para dentro do fraque os pontos da peca de baixo que o atravessam."""
    for v in o.data.vertices:
        c=v.co; h,n,_,_=arv.find_nearest(c,.05)
        if h is None: continue
        n=n if n.dot(Vector((h.x,h.y+.014,0)))>0 else -n; w=c-h; s=w.dot(n)
        if s>-d and (w-n*s).length<.004: v.co=h-n*d
af=arvore(fr); poe_dentro(re,af,.0075); mod(re,'SMOOTH',factor=.4,iterations=2); poe_dentro(re,af,.0065)
folga_beira(re,af,.05)
grossura(fr,["fraque","forro"],.006); grossura(ca,["fraque","forro"],.006); grossura(re,["regata"],.003); grossura(cl,["calca"],.004,sub=1)
af,ac,acl=arvore(fr),arvore(ca),arvore(cl)
def raio(arv,p,d,ate=2.0):
    h=arv.ray_cast(p,d,ate); return (h[0],h[1]) if h[0] else (None,None)
FR,TR=Vector((0,1,0)),Vector((0,-1,0))
XZ=Matrix(((1,0,0,0),(0,0,1,0),(0,1,0,0),(0,0,0,1)))   # papel de desenho: (x,z) do mundo
def juntas(*os_):
    vs=[];ps=[]
    for o in os_: b=len(vs); vs+=[v.co.copy() for v in o.data.vertices]; ps+=[tuple(i+b for i in p.vertices) for p in o.data.polygons]
    return BVHTree.FromPolygons(vs,ps)
def risco(pts,arv,d,larg,mat,alto=.0016,n=0,treme=.0012,giz=True,Q=XZ):
    """Traco de caneta grossa sobre a peca: pontos (x,z) projetados na direcao d."""
    p3=[Q@Vector((x,z,0)) for x,z in pts]; c=curva(p3,n or max(6,8*(len(pts)-1))) if len(pts)>2 else [p3[0].lerp(p3[1],i/10) for i in range(11)]
    vs=[];fs=[]; ant=None; m=len(c)-1; s=rnd.random()*50; L=5
    for i,p in enumerate(c):
        T=(c[min(m,i+1)]-c[max(0,i-1)]).normalized(); N=d.cross(T).normalized(); T2=N.cross(d); w=larg*(.72+.28*math.sin(i*1.7+s)*(.6 if giz else 0)+.22*noise.noise(Vector((s,i*.35,0))))*(1 if 0<i<m else .55); lin=[]
        q=p+(N*noise.noise(Vector((i*.4,s,0)))+T2*noise.noise(Vector((s,0,i*.4))))*treme*2
        for k in range(L):
            u=2*k/(L-1)-1; e=q+N*w*u; h,nn=raio(arv,e-d*(1.0 if Q.translation.y==0 else .10),d,2 if Q.translation.y==0 else .2)
            if h is None: lin=None; break
            lin.append(h+nn*(alto if abs(u)<.9 else .0002))
        if lin and ant and max((a-b).length for a,b in zip(lin,ant))>.05: ant=None
        if lin:
            b=len(vs); vs+=lin
            if ant: fs+=[(b-L+k,b-L+k+1,b+k+1,b+k) for k in range(L-1)]
        ant=lin
    if fs: o=obj("risco",vs,fs,mat); o.data.materials[0]=MAT[mat]; return o
def xis(x,z,t,arv,d,mat,w=.004,Q=XZ): risco([(x-t,z+t*1.1),(x+t*.9,z-t)],arv,d,w,mat,Q=Q); risco([(x+t*1.05,z+t*.95),(x-t*.95,z-t*1.05)],arv,d,w,mat,Q=Q)
def dentes(x0,x1,z,alt,arv,d,mat,n=6,w=.004,Q=XZ,cai=.02):
    pts=[]; 
    for i in range(2*n+1):
        t=i/(2*n); pts.append((x0+(x1-x0)*t,z+(alt if i%2 else -alt*.2)*(.8+.4*rnd.random())-cai*math.sin(math.pi*t)))
    for a,b in zip(pts,pts[1:]): risco([a,b],arv,d,w,mat,Q=Q)
    risco([(x0-.008,z+alt*1.15),((x0+x1)/2,z+alt-cai),(x1+.008,z+alt*1.25)],arv,d,w,mat,Q=Q)
def espiral(x,z,r,arv,d,mat,voltas=2.4,w=.004,Q=XZ): risco([(x+r*(i/22)*math.cos(i/22*math.tau*voltas),z+r*(i/22)*math.sin(i/22*math.tau*voltas)) for i in range(23)],arv,d,w,mat,n=66,Q=Q)
# ---------- costuras e lapelas
for s in(1,-1):
    risco([(s*.150,1.415),(s*.118,1.30),(s*.075,1.20),(s*.066,1.135)],af,TR,.0011,"costura",.0008,treme=.0002,giz=False)
risco([(.001,1.485),(0,1.30),(0,1.135)],af,TR,.0011,"costura",.0008,treme=.0002,giz=False)
for s in(1,-1):
    # Lapela em bico: assenta no peito e abre um pouco para fora.
    L=[(.070,1.235),(.076,1.31),(.088,1.385),(.104,1.445),(.114,1.488)]; Q=[(.074,1.232),(.118,1.325),(.150,1.405),(.166,1.452),(.150,1.482)]; vs=[];fs=[]
    for (a,b) in zip(L,Q):
        for k in range(7):
            t=k/6; x=(a[0]+(b[0]-a[0])*t); z=a[1]+(b[1]-a[1])*t; h,_=raio(af,Vector((max(x,.0)*s+.004*s*(t==0),-1,z)),FR); y=h.y if h else -.10; vs.append(Vector((x*s,y-.0055-.009*math.sin(math.pi*min(1,t*1.05)),z)))
    for i in range(4):
        for k in range(6): a=i*7+k; fs.append((a,a+1,a+8,a+7))
    l=obj("lapela",vs,fs,"fraque2"); mod(l,'SUBSURF',levels=2,subdivision_type='SIMPLE'); mod(l,'SMOOTH',factor=.4,iterations=2); mod(l,'SOLIDIFY',thickness=.006,offset=0)
# Gola: volta em torno do pescoco e morre na lapela.
def ngol(a):
    """Beira do pescoco do fraque naquele angulo (0 = costas)."""
    p=sorted(PESCOCO,key=lambda c:abs((math.atan2(c.x,c.y-.012)-a+math.pi)%math.tau-math.pi))[:7]; return sum(p,Vector())/len(p)
B=[ngol(math.radians(-132+264*i/48)) for i in range(49)]
for _ in range(4): B=[B[0]]+[(B[i-1]+2*B[i]+B[i+1])/4 for i in range(1,48)]+[B[-1]]
A=[]
for i,b0 in enumerate(B):
    th=math.radians(-132+264*i/48); D=Vector((math.sin(th),math.cos(th),0)); fim=suave(132,96,abs(math.degrees(th))); alto=.030*fim+.006
    a=b0-D*.0095-Vector((0,0,.012)); b=b0-D*(.0125*fim+.004)+Vector((0,0,alto)); c_=b+D*.012+Vector((0,0,.001)); alvo=b0+D*(.012+.030*fim)-Vector((0,0,.004)); h=af.find_nearest(alvo); d_=h[0]+(h[1] if h[1].dot(D+Vector((0,0,1)))>0 else -h[1])*.0055
    A.append([a,a.lerp(b,.5),b,c_,c_.lerp(d_,.5)+D*.004+Vector((0,0,.002)),d_])
g=loft("gola",A,"fraque2",fecha=False); mod(g,'SUBSURF',levels=1); mod(g,'SOLIDIFY',thickness=.005,offset=0)
def botao(p,n,r=.0105):
    M=base(p,n,(1,0,.02)); placa("botao",[(r*math.cos(a),r*math.sin(a)) for a in[math.tau*i/14 for i in range(14)]],.006,"metal",M,.0022)
for s in(1,-1):
    h,n=raio(af,Vector((s*.052,1,1.142)),TR); botao(h,n)
for z in(1.150,1.105):
    h,n=raio(af,Vector((.098,-1,z)),FR)
    if h: botao(h,n,.0085)
# Fiapos da manga arrancada: tiras tortas presas na beira da cava.
bm=bmesh.new(); bm.from_mesh(fr.data); beira=[v.co.copy() for v in bm.verts if abs(v.co.x)>.165 and v.co.z>1.33]; bm.free(); beira.sort(key=lambda c:(c.x>0,math.atan2(c.z-1.385,c.y-.01)))
for s in(1,-1):
    lado=[c for c in beira if c.x*s>0]; far=[]
    for k in range(26):
        a=math.tau*k/26; q=[c for c in lado if abs((math.atan2(c.z-1.385,c.y-.01)-a+math.pi)%math.tau-math.pi)<.12]
        if q: far.append(max(q,key=lambda c:abs(c.x)))
    for c in far:
        if rnd.random()<.25: continue
        L=rnd.uniform(.010,.026); d=Vector((s*(.8+.4*rnd.random()),rnd.uniform(-.5,.5),rnd.uniform(-.9,.1))).normalized(); w=rnd.uniform(.002,.0055); h=pele.find_nearest(c+d*L); fim=c+d*L; 
        if h[0] and (fim-h[0]).dot(h[1])<.004: fim=h[0]+h[1]*.005
        ini=c-Vector((s*.006,0,0)); B=d.cross(Vector((s,0,.3))).normalized()
        A=[[p+B*ww*u+Vector((0,0,.0012*vv)) for u,vv in((-1,0),(0,1),(1,0),(0,-1))] for p,ww in((ini,w),(ini.lerp(fim,.5)+Vector((0,0,.003)),w*.8),(fim,w*.15))]; loft("fiapo",A,"fraque",tampa=True)
# ---------- cinto por cima da cintura da calca
def cinta(nome,z,alt,esp,mat,folga,arvs,cy=-.012,cai=0):
    R=aperta(z,cy,folga,arvs); n=len(R); A=[]
    for i in range(n+1):
        a=math.tau*(i%n)/n; d=Vector((math.sin(a),-math.cos(a),0)); o=Vector((0,cy,z-cai*math.cos(a))); r=R[i%n]
        A.append([o+d*r+Vector((0,0,-alt)),o+d*(r+esp)+Vector((0,0,-alt+.003)),o+d*(r+esp*1.1),o+d*(r+esp)+Vector((0,0,alt-.003)),o+d*r+Vector((0,0,alt))])
    return loft(nome,A,mat,fecha=False),R
_,R=cinta("cos",1.052,.022,.004,"calca",.001,[acl]); _,R=cinta("cinto",1.052,.0165,.006,"couro",.0045,[acl])
y=-.012-R[0]-.007; M=base(Vector((0,y,1.052)),Vector((0,-1,0)),(1,0,0))
A=[]
for i in range(5):
    a=math.tau*(i%4)/4+math.pi/4; u=Vector((math.copysign(.027,math.cos(a)),math.copysign(.021,math.sin(a)),0)); v=u*.70 if False else Vector((u.x*.76,u.y*.68,0)); A.append([M@v,M@u,M@(u*.97+Vector((0,0,.006))),M@(v*1.03+Vector((0,0,.006)))])
chanfro(loft("fivela",A,"metal"),.0015); placa("pino_cinto",[(-.004,-.0022),(.026,-.0018),(.026,.0018),(-.004,.0022)],.0075,"metal",M,.001)
for a in(-62,-28,30,64):
    k=int((a%360)/360*80); r=R[k]; t=math.radians(a); d=Vector((math.sin(t),-math.cos(t),0)); placa("passador",[(-.0055,-.026),(.0055,-.026),(.0055,.026),(-.0055,.026)],.0045,"calca",base(Vector((0,-.012,1.052))+d*(r+.0035),d,Vector((0,0,1)).cross(d)*-1),.0012)
# ---------- costuras da calca: bolsos, lateral, joelho remendado
for s in(1,-1):
    risco([(s*.075,1.028),(s*.098,.985),(s*.150,.965)],acl,FR,.0013,"costura",.0009,treme=.0003,giz=False)
    for q in([(s*.082,.640),(s*.176,.648)],[(s*.176,.648),(s*.182,.505)],[(s*.182,.505),(s*.076,.498)],[(s*.076,.498),(s*.082,.640)]): risco(q,acl,FR,.0016,"costura",.0010,treme=.0004,giz=False)
    risco([(s*.045,.975),(s*.110,.978)],acl,TR,.0013,"costura",.0009,treme=.0003,giz=False); risco([(s*.045,.975),(s*.048,.895),(s*.080,.878),(s*.108,.897),(s*.110,.978)],acl,TR,.0013,"costura",.0009,treme=.0003,giz=False)
risco([(0,1.025),(.002,.985),(0,.93)],acl,FR,.0014,"costura",.0010,treme=.0002,giz=False)
exec(open(P+"botas.py").read()); exec(open(P+"bracos.py").read()); exec(open(P+"rabiscos.py").read())
cabelo(corpo)
# Brincos de argola na orelha a mostra.
orelha=[v.co.copy() for v in corpo.data.vertices if v.co.x>.076 and 1.58<v.co.z<1.69 and -.05<v.co.y<.05]
for k,z in enumerate((1.612,1.632,1.648)):
    # Beira de tras da orelha naquela altura.
    h=max((c for c in orelha if abs(c.z-z)<.004),key=lambda c:c.x+.15*c.y)-Vector((.003,.0005,0)); r=.0075-.0012*k; A=[]
    for i in range(17):
        a=math.tau*i/16; c=h+Vector((.004+.6*r*0,r*math.cos(a)*.9,-r*.7+r*math.sin(a))); u=(c-h-Vector((.004,0,-r*.7))).normalized(); A.append([c+u*.0015*math.cos(b)+Vector((.0015*math.sin(b),0,0)) for b in[math.tau*j/8 for j in range(8)]])
    loft("brinco",A,"metal")
# Corpo: some o que a roupa cobre.
apaga(corpo,lambda v:(v.co.z<1.13 and abs(v.co.x)<.26) or (v.co.z<1.34 and abs(v.co.x)<.135) or v.co.z<.6)
[colore(o,lambda v:T1) for o in sc.objects if o.type=='MESH' and o.name!="tinta" and MAT["tinta"].name in o.data.materials and "Cor" not in o.data.color_attributes]
print("PRONTO",len([o for o in sc.objects if o.type=='MESH']),sum(len(o.data.vertices) for o in sc.objects if o.type=='MESH')); bpy.ops.wm.save_as_mainfile(filepath=P+"pronto.blend")
