"""Etapa final: veste, arma e penteia a Invocadora. Grava pronto.blend."""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[A_,A_+"/../oficina"]
import bpy; bpy.ops.wm.open_mainfile(filepath=A_+"/heroi.blend")
from tecido import *
from desenho import *
from mecha import *
sc=bpy.context.scene; O=bpy.data.objects; corpo=O["corpo"]
cores({"couro":"#6b4a35","couro2":"#8a6646","couro3":"#4a3a35","pelo":"#8d8278","la":"#6d2f2c","calca":"#3d4148","costura":"#d8c49a","cinto":"#3a2a22","bronze":"#b9853f","ferro":"#77757a","osso":"#e4d8bd","corda":"#a98f62","faixa":"#8c7f6d","sola":"#241c19","cabelo":"#dcdadd","pele":"#dba888","olho":"#ffffff","gelo":"#8fd6ff","raio":"#ffe27a"})
traz(A_+"/","calca","casaco"); cl,ca=O["calca"],O["casaco"]; B_={b.name:(b.head_local.copy(),b.tail_local.copy()) for b in O["esqueleto"].data.bones}; bpy.context.view_layer.update(); pele=arvore(corpo)
r_=random.Random(7); u_=r_.uniform; ZC=B_["cintura"][0].z; ZP=B_["pescoco"][0].z; CY=-.012; UP=Vector((0,0,1))
q=corpo["cabeca"]; MC=Matrix([q[i*4:i*4+4] for i in range(4)]); RC=MC.to_3x3(); hc=lambda x,y,z:MC@Vector((x,y,z))
# ---------- malha de la por baixo: so aparece na abertura do casaco
la=recorte("la",lambda c,d:d in TRONCO_ and ZC-.05<c.z<ZP+.055 or (d.startswith("clavicula") and abs(c.x)<.17),.0045,alisa=5) if (TRONCO_:=("peito","cintura","quadril","pescoco")) else None
bm=bmesh.new(); bm.from_mesh(la.data); bmesh.ops.subdivide_edges(bm,edges=bm.edges,cuts=1,use_grid_fill=True); bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>4]); bm.normal_update()
for v in bm.verts:
    g=suave(ZP-.02,ZP+.01,v.co.z); v.co+=v.normal*(.0016*math.sin(v.co.x*330)*(1-g)+.0035*g*math.sin(v.co.z*210))
bm.to_mesh(la.data); bm.free(); grossura(la,["la"],.003)
# ---------- calca
bm=bmesh.new(); bm.from_mesh(cl.data); bmesh.ops.subdivide_edges(bm,edges=bm.edges,cuts=2,use_grid_fill=True,smooth=1); bm.normal_update()
for v in bm.verts:
    c=v.co; o_=2.4*noise.noise(Vector((c.x*5,c.y*5,c.z*4))); v.co+=v.normal*(.0050*math.exp(-((c.z-.575)/.06)**2)*math.sin(c.z*100+o_)+.0045*math.exp(-((c.z-.80)/.15)**2)*math.sin(c.z*28+c.x*40+o_*1.8))
bm.to_mesh(cl.data); bm.free(); mod(cl,'SMOOTH',factor=.4,iterations=2); grossura(cl,["calca"],.004); acl=arvore(cl)
# ---------- casaco: retalhos de couros diferentes, costurados a mao
def retalho(c):
    """Qual couro naquele ponto."""
    a=abs(c.x); t=c.z+.25*c.x+.05*math.sin(c.x*14)
    if a>.24: k=(a*1.0-c.z*.55+.02*math.sin(c.z*20)); return 1 if (-.52<k<-.40 and c.x>0) or (-.38<k<-.27 and c.x<0) else 2 if (-.33<k<-.20 and c.x>0) else 0
    if c.y>.02: return 1 if t>1.50 else 2 if (t<1.30 and c.x<.03) else 0
    return 2 if (c.x>0 and 1.33<t<1.47) else 1 if (c.x<0 and t<1.33) else 0
acs=Fora(arvore(ca),pele); L_ca=bordas(ca); me=ca.data; mt=[retalho(p.center) for p in me.polygons]
# Costuras: pontos cruzados por cima de cada divisa.
def pontos(pts,arv,passo=.017,larg=.0105,gross=.0021,alto=.0024):
    fita(pts[::2] if len(pts)>6 else pts,arv,.0016,'cinto',alto*.55,longe=.03,afina=False)
    P=reparte([Vector(p) for p in pts],max(2,int(sum((a-b).length for a,b in zip(pts,pts[1:]))/passo)),False)
    for i in range(len(P)-1):
        T=(P[i+1]-P[i]).normalized(); h=arv.find_nearest(P[i])
        if h[0] is None or (h[0]-P[i]).length>.03: continue
        X=T.cross(h[1]).normalized(); d=u_(-.25,.25); fita([h[0]+X*larg+T*d*passo,h[0],h[0]-X*larg-T*d*passo],arv,gross,"costura",alto,n=5,longe=.03,afina=False)
def divisas(o,mt,arv,passo=.017,alto=.0024,gross=.0021):
    """Segue as arestas entre um retalho e outro."""
    ar={}; 
    for p,m in zip(o.data.polygons,mt):
        for k in p.edge_keys: ar.setdefault(k,[]).append(m)
    viz={}
    for (a,b),m in ar.items():
        if len(set(m))>1: viz.setdefault(a,[]).append(b); viz.setdefault(b,[]).append(a)
    falta=set(viz); n=0
    while falta:
        i=next((x for x in falta if len(viz[x])==1),None) ; i=i if i is not None else next(iter(falta)); falta.discard(i); l=[i]
        while (p:=[j for j in viz[l[-1]] if j in falta]): falta.discard(p[0]); l.append(p[0])
        if len(l)>12:
            C=[o.data.vertices[j].co.copy() for j in l]
            for _ in range(14): C=[C[0]]+[(a+2*b+c)/4 for a,b,c in zip(C,C[1:],C[2:])]+[C[-1]]
            pontos(C[::2],arv,passo,gross=gross,alto=alto); n+=1
    print("DIVISAS",o.name,n)
divisas(ca,mt,acs); pinta(ca,["couro","couro2","couro3"])
for p,m in zip(ca.data.polygons,mt): p.material_index=m
mod(ca,'SOLIDIFY',thickness=.006,offset=-1); [setattr(p,"use_smooth",True) for p in ca.data.polygons]; aca=arvore(ca)
atr=BVHTree.FromPolygons([v.co.copy() for v in ca.data.vertices],[tuple(p.vertices) for p in ca.data.polygons if abs(p.center.x)<.215])   # so o tronco: o braco passa perto da cintura
# Aba: do cinto ate a canela, em sino, aberta na frente e rachada atras.
base_=[atr,acl]; RW=cintura(ZC+.005,CY,base_,alt=.02); nt,nv=300,80; G0,G1=30,336; vs=[]; mts=[]
RR=[cintura(z,CY,[acl],alt=.02) for z in [.45+.05*i for i in range(16)]]
def barra(g): return .47+.05*math.cos(math.radians(g))+.045*noise.noise(Vector((g*.045,2,0)))+.018*abs(math.sin(math.radians(g)*9))
for i in range(nt+1):
    t=i/nt; g=G0+(G1-G0)*t; a=math.radians(g); d=Vector((math.sin(a),-math.cos(a),0)); fim=barra(g); r0=(na_cintura(RW,CY,0,g,0)-Vector((0,CY,0))).length+.004
    for k in range(nv+1):
        u=k/nv; z=ZC+.02+(fim-ZC-.02)*u; q=ZC+.02-z; f=max(0,min(14.99,(z-.45)/.05)); m=int(f); perna=max((na_cintura(RR[x],CY,0,g+dg,0)-Vector((0,CY,0))).length for x in(max(0,m-1),m,m+1) for dg in(-8,0,8))
        r=max(r0+.20*q**1.05,perna+.030)+.024*math.sin(a*7+1.2*math.sin(a*2+1)+q*1.1)*suave(.03,.35,q)+.007*math.sin(a*17+q*5)*suave(.02,.2,q); r+=.02*suave(.12,.0,min(t,1-t))*suave(.1,.5,q)
        vs.append(Vector((0,CY,z))+d*r)
fs=[(i*(nv+1)+k,i*(nv+1)+k+1,(i+1)*(nv+1)+k+1,(i+1)*(nv+1)+k) for i in range(nt) for k in range(nv)]
sa=obj("aba",vs,fs,"couro",normal=False)
def ret2(c,i):
    g=G0+(G1-G0)*(i//nv)/nt; w=ZC-c.z+.05*math.sin(math.radians(g)*3)
    if 78<g<132: return 1 if w<.36 else 2
    if 168<g<205: return 2 if w<.24 else 0
    if 232<g<290: return 0 if w<.30 else 1
    return 0 if w<.50 else 2
ms=[ret2(p.center,p.index) for p in sa.data.polygons]; asa0=Fora(arvore(sa),acl); divisas(sa,ms,asa0,.024,.0062,.0026); pinta(sa,["couro","couro2","couro3"])
for p,m in zip(sa.data.polygons,ms): p.material_index=m
mod(sa,'SOLIDIFY',thickness=.007,offset=0); [setattr(p,"use_smooth",True) for p in sa.data.polygons]; asa=arvore(sa)
# ---------- pelo: tufos grossos na gola, nos punhos, na barra e na beirada da frente
FE,FM,FC,FP=(linear(h) for h in("#3b332f","#7a6e66","#b5aaa0","#ece5dc"))
def tufos(nome,arvs):
    P=Mechas(arvs,Vector((0,0,0)),(FE,FM,FC,FP),"pelo"); return P
def tufo(P,p,n,cai,comp,larg,esp=.0085,nn=7,m=6):
    """Nasce em p, sai pela normal n e tomba para `cai`."""
    P.C=p-n; v=Vector((u_(-1,1),u_(-1,1),u_(-1,1)))*.22; d=(n*.62+cai*.75+v).normalized(); e=(n*.12+cai+v*1.2).normalized()
    P.faz([p-n*.004,p+d*comp*.45,p+d*comp*.60+e*comp*.42],larg*u_(.8,1.25),esp,n=nn,m=m,gris=u_(.2,.9),ponta=u_(.55,.8),cheia=.35,raiz=.75)
P=tufos("gola",pele); C0=Vector((0,.012,ZP))
for f in range(-1,7):
    nn=32-f
    for k in range(nn):
        g=52+256*(k+.5*(f%2)+u_(-.3,.3))/nn; a=math.radians(g); d=Vector((math.sin(a),-math.cos(a),0)); fr=suave(100,52,min(g,360-g)); u=f/6
        z=ZP+.052-.020*f-.055*fr*(1+.6*u); h=aca.ray_cast(C0+Vector((0,0,z-ZP))+d*.5,-d,.5); p0=h[0] if h[0] else C0+d*.12+Vector((0,0,z-ZP)); r=min((p0-C0).xy.length,.150+.030*abs(math.sin(a))) if u<.4 else (p0-C0).xy.length
        p=C0+d*(r+.004)+Vector((0,0,z-ZP)); n=(d*(1 if f>=0 else .2)+UP*(.75-1.0*u+(.8 if f<0 else 0))).normalized(); tufo(P,p,n,(d*.55-UP*(.15+.8*u)+(UP*.7 if f<0 else UP*0)).normalized(),u_(.066,.104)*(1-.18*fr),.0165,.0105)
gola=P.junta("gola")
# Rolo por baixo do pelo da gola, para nao ver pele entre os tufos.
A=[]
for k in range(61):
    g=50+260*k/60; a=math.radians(g); d=Vector((math.sin(a),-math.cos(a),0)); fr=suave(100,52,min(g,360-g)); c=C0+d*(.092+.040*abs(math.sin(a)))+UP*(-.018-.060*fr); A.append([c+(d*math.cos(b)*.026+UP*math.sin(b)*.040) for b in[math.tau*j/12 for j in range(12)]])
ro=loft("gola",A,"pelo",tampa=True); colore(ro,lambda v:mistura(FE,FM,.4))
def anel_de_pelo(nome,laco,arv,cai,nf,passo,comp,larg,sobe=0.0):
    P=tufos(nome,arv)
    for f in range(nf):
        n=int(sum((a-b).length for a,b in zip(laco,laco[1:]))/passo); Q=reparte(laco,n,False)
        for i,p in enumerate(Q):
            p=p+(-cai(p))*(f*comp*.33+u_(-.004,.004)); h=arv.find_nearest(p)
            if h[0] is None: continue
            nrm=h[1]; o_=p-Vector((0,CY,p.z)); tufo(P,h[0]+nrm*.002,nrm if sobe or nrm.dot(o_)>-1 else -nrm,cai(p),comp*u_(.8,1.2),larg)
    return P.junta(nome)
# Barra e beiradas da aba.
col=lambda i,k:sa_v[i*(nv+1)+k]
sa_v=vs; fora_=Fora(asa0.a,acl)
anel_de_pelo("pelo_barra",[col(i,nv-1) for i in range(nt+1)],fora_,lambda p:-UP,3,.0165,.058,.0150)
for i,s in((1,-1),(nt-1,1)): anel_de_pelo("pelo_barra",[col(i,k) for k in range(2,nv)],fora_,lambda p,i=i:(col(i,20)-col(i+(6 if i<9 else -6),20)).normalized(),2,.019,.044,.0135)
# Beirada da frente do casaco e punhos.
frente=[l for l in L_ca if any(c.y<-.05 and abs(c.x)<.12 and c.z<ZP-.12 for c in l)]
print("LACOS",[(len(l),tuple(round(x,2) for x in sum(l,Vector())/len(l))) for l in L_ca])
for l in L_ca:
    m=sum(l,Vector())/len(l)
    if abs(m.x)>.25:   # punho
        s=1 if m.x>0 else -1; e=(B_["antebraco.L" if s>0 else "antebraco.R"][1]-B_["antebraco.L" if s>0 else "antebraco.R"][0]).normalized(); anel_de_pelo("pelo_punho",l+[l[0]],acs,lambda p,e=e:e,3,.0145,.042,.0125)
    else:
        Q=[c for c in l if c.y<-.02 and c.z<ZP-.05]; fr_=[c for c in Q if ZC+.0<c.z]
        for s in(1,-1):
            q=sorted([c for c in fr_ if (c.x-.012)*s>.015],key=lambda c:-c.z)
            if len(q)>6: anel_de_pelo("pelo_frente",reparte(q,40,False),acs,lambda p,s=s:Vector((-s*.8,-.1,-.45)).normalized(),2,.0185,.040,.0130)
# ---------- cinto largo, fivela de osso e tres coleiras com sino
Rc=cintura(ZC+.012,CY,[atr,asa],alt=.03); n=len(Rc); A=[]
for i in range(n+1):
    g=360*(i%n)/n; L=[]
    for z,f in((-.031,-.004),(-.031,.004),(-.026,.0075),(.026,.0075),(.031,.004),(.031,-.004)): L.append(na_cintura(Rc,CY,ZC+.012+z+.004*math.sin(math.radians(g)),g,.006+f))
    A.append(L)
ci=loft("cinto",A,"cinto",fecha=False); aci=arvore(ci)
for dz in(-.022,.022): fita([na_cintura(Rc,CY,ZC+.012+dz,g,.015) for g in range(0,361,6)],aci,.0013,"costura",.0012,afina=False,longe=.05)
def no_cinto(g,z=0,f=.016): p=na_cintura(Rc,CY,ZC+.012+z,g,f); a=math.radians(g); return p,Vector((math.sin(a),-math.cos(a),0))
p,d=no_cinto(4,0,.018); Mf=base(p,d,UP.cross(d)); torno([(.0001,.0125),(.016,.0120),(.026,.0080),(.0335,.0030),(.0345,-.002)],"osso",Mf,30,"fivela",lambda a,h:1+.05*math.sin(3*a+1)); 
for a in range(3): b=math.tau*a/3+.4; torno([(.0001,.006),(.0055,.0052),(.0075,.001)],"bronze",Mf@Matrix.Translation((.017*math.cos(b),.017*math.sin(b),.0095)),14,"fivela")
def sino(M,s,nome="sino"):
    torno([(.0001,.0),(.0060,-.0004),(.0100,-.004),(.0125,-.013),(.0150,-.024),(.0195,-.031),(.0205,-.0335),(.0180,-.0335),(.0140,-.026),(.0100,-.012),(.0001,-.006)],"bronze",M@Matrix.Scale(s,4),26,nome); torno([(.0001,-.026),(.0050,-.029),(.0055,-.034),(.0030,-.039),(.0001,-.040)],"ferro",M@Matrix.Scale(s,4),12,nome)
    fio([M@(Vector((.0045*math.cos(a)*s,0,(.0045*math.sin(a)+.002)*s))) for a in(-.5,.8,1.6,2.4,3.7)],.0014*s,"bronze",10,nome)
def coleira(M,R,mat,h=.0135,sinos=3,s=1.0,nome="coleira",esp=.0045):
    """Aro de couro com tachas; os sinos pendem por fora. Eixo do aro em z."""
    A=[]
    for i in range(49):
        a=math.tau*i/48; d=Vector((math.cos(a),math.sin(a),0)); A.append([M@(d*(R+x)+UP*z) for x,z in((0,-h),(esp,-h*.92),(esp*1.25,0),(esp,h*.92),(0,h))])
    c=loft(nome,A,mat,fecha=False); mod(c,'SOLIDIFY',thickness=.003,offset=1)
    for i in range(12):
        a=math.tau*(i+.5)/12; d=Vector((math.cos(a),math.sin(a),0)); torno([(.0001,.0036*s),(.0026*s,.0032*s),(.0042*s,.0002)],"bronze",M@base(d*(R+esp*1.2),d,UP),10,nome)
    for k in range(sinos): a=math.tau*k/sinos-.6; d=Vector((math.cos(a),math.sin(a),0)); sino(M@base(d*(R+esp*2.2+.006*s)-UP*(h*.7),UP,d),.95*s,nome)
for j,(g,R,mt_) in enumerate(((58,.050,"couro2"),(302,.054,"couro3"),(262,.047,"couro"))):
    p,d=no_cinto(g,-.028,.018); X=UP.cross(d).normalized(); c=p-UP*(R+.006)+d*.018; asa_=asa.ray_cast(Vector((0,CY,c.z))+d*.7,-d,.7)[0]
    if asa_: k=(asa_-Vector((0,CY,c.z))).dot(d)+.024; c=Vector((0,CY,c.z))+d*max(k,(c-Vector((0,CY,c.z))).dot(d))
    n_=(d+UP*.28).normalized(); M=base(c,n_,X); coleira(M,R,mt_,.0125,2,.95); fio([p+UP*.045-d*.004,p+UP*.012+d*.012,p-UP*.015+d*.014,c+UP*R+d*.004],.0042,"cinto",12,"alca")
# ---------- botas de couro com pelo e cordas cruzadas
for l,s in(("L",1),("R",-1)):
    b=recorte("bota",lambda c,d,l=l:d in("pe."+l,"canela."+l) and c.z<.47,lambda c:.011+.010*suave(.14,.05,c.z)+.013*suave(.28,.44,c.z),alisa=14); mod(b,'REMESH',mode="VOXEL",voxel_size=.009) if False else None
    vg=b.vertex_groups.new(name="bico"); [vg.add([v.index],suave(.10,.06,v.co.z)*suave(-.04,-.10,v.co.y),'REPLACE') for v in b.data.vertices]; mod(b,'SMOOTH',factor=.5,iterations=60,vertex_group="bico"); mod(b,'SMOOTH',factor=.5,iterations=6)
    for v in b.data.vertices: v.co.z=max(v.co.z,.012)
    bm=bmesh.new(); bm.from_mesh(b.data); bmesh.ops.subdivide_edges(bm,edges=bm.edges,cuts=1,use_grid_fill=True); bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>4]); bm.normal_update()
    for v in bm.verts: c=v.co; v.co+=v.normal*(.0045*math.exp(-((c.z-.135)/.045)**2)*math.sin(c.z*130+c.x*20)+.0025*math.sin(c.z*60+c.y*40+s))
    bm.to_mesh(b.data); bm.free(); grossura(b,["couro3"],.005); ab=arvore(b)
    # Bico: casco liso por cima dos dedos.
    bm=bmesh.new(); [bm.verts.new(v.co+v.normal*.003) for v in b.data.vertices if v.co.y<-.055 and v.co.z<.105]; bmesh.ops.convex_hull(bm,input=bm.verts); bmesh.ops.delete(bm,geom=[v for v in bm.verts if not v.link_faces],context='VERTS'); me_=bpy.data.meshes.new("bico"); bm.to_mesh(me_); bm.free(); bi=bpy.data.objects.new("bico",me_); sc.collection.objects.link(bi); pinta(bi,["couro"]); mod(bi,'REMESH',mode="VOXEL",voxel_size=.007); mod(bi,'SMOOTH',factor=.5,iterations=14); mod(bi,'DISPLACE',strength=.0045,mid_level=0); [setattr(p,"use_smooth",True) for p in bi.data.polygons]; abi=arvore(bi); xs=[v.co for v in bi.data.vertices]; yt=max(c.y for c in xs)-.012; mx=sum((c.x for c in xs))/len(xs)
    pontos([Vector((mx+.06*math.cos(a),yt,.030+.10*math.sin(a))) for a in[math.pi*i/14 for i in range(15)]],abi,.016,.008,.0019)
    # Sola: contorno do pe visto de cima.
    pe=[v.co for o_ in(b,bi) for v in o_.data.vertices if v.co.z<.06]; m=sum(pe,Vector())/len(pe); K=[]
    for i in range(48): a=math.tau*i/48; d=Vector((math.cos(a),math.sin(a),0)); K.append(max((p-m).xy.dot(d.xy) for p in pe))
    pts=[]
    for i in range(48):
        a=math.tau*i/48; q_=[(p-m).xy for p in pe if abs((math.atan2((p-m).y,(p-m).x)-a+math.pi)%math.tau-math.pi)<.12]; pts.append(max((q.length for q in q_),default=K[i]))
    pts=[(pts[i-1]+2*pts[i]+pts[(i+1)%48])/4+.004 for i in range(48)]; an=lambda z,f:[Vector((m.x+math.cos(math.tau*i/48)*(pts[i]+f),m.y+math.sin(math.tau*i/48)*(pts[i]+f),z)) for i in range(48)]
    loft("sola",[an(0,-.004),an(.002,0),an(.020,.001),an(.024,-.004)],"sola",tampa=True)
    J,K_=B_["canela."+l]; e=(K_-J).normalized()
    for z,inc in((.150,.030),(.205,-.034),(.255,.034),(.305,-.034),(.350,.030),(.395,-.030)): t=(J.z-z)/(J.z-K_.z); voltas(ab,J.lerp(K_,t),e,inc,.8*s,.0052,.0045,"corda",ate=.16,n=44,max_=1.8,nome="amarra")
    lb=max(bordas(recorte("x",lambda c,d,l=l:d in("pe."+l,"canela."+l) and c.z<.455,.026,alisa=10)),key=lambda q:sum(c.z for c in q)/len(q)); bpy.data.objects.remove(O["x"]); anel_de_pelo("pelo_bota",lb+[lb[0]],ab,lambda p:-UP,3,.0165,.050,.0140)
# ---------- faixas nas maos
for l,s in(("L",1),("R",-1)):
    P0,P1=B_["mao."+l]; e=(P1-P0).normalized()
    for k,(t,i) in enumerate(((.10,.010),(.27,-.012),(.45,.012),(.62,-.008))): voltas(pele,P0.lerp(P1,t),e,i,k*1.3,.0105,.0012,"faixa",ate=.10,n=40,max_=1.9,nome="faixa_mao")
exec(open(A_+"/cabeca.py").read())
exec(open(A_+"/lanca.py").read())
apaga(corpo,lambda v:.03<v.co.z<ZC+.10 and abs(v.co.x)<.26 or v.co.z<=.03)
print("PRONTO",len([o for o in sc.objects if o.type=='MESH']),sum(len(o.data.vertices) for o in sc.objects if o.type=='MESH')); bpy.ops.wm.save_as_mainfile(filepath=A_+"/pronto.blend")
