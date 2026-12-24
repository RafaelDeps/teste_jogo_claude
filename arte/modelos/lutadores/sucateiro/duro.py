"""Etapa final: veste e arma o Sucateiro. Grava pronto.blend."""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[A_,A_+"/../oficina"]
import bpy; bpy.ops.wm.open_mainfile(filepath=A_+"/heroi.blend")
from tecido import *
from desenho import *
from mecha import *
sc=bpy.context.scene; O=bpy.data.objects; corpo=O["corpo"]
cores({"regata":"#b9ad93","calca":"#5b4c38","remendo":"#3c4a52","borracha":"#1f2224","borracha2":"#2f3436","couro":"#4c3322","couro2":"#6a4629","sola":"#1d1916","corda":"#a08a62","metal":"#8f8a80","ferro":"#8b8781","ferro2":"#55524e","cobre":"#b8672f","laranja":"#dd7a1c","preto":"#1c1b1b","bone":"#d8c9a4","tela":"#26282b","creme":"#ddd0b0","plastico":"#25282c","vermelho":"#a5281e","cabo":"#17171a","pneu":"#232325","aceso":"#ffb43a","costura":"#c9a25a","lataria":"#3d8088","cromo":"#c9ccd0","vidro":"#9fc0c4","farol":"#f2ead0","cabelo":"#7a706a","pele":"#d99d74","olho":"#ffffff"})
traz(A_+"/","calca","regata","avental"); cl,re_,av=O["calca"],O["regata"],O["avental"]; B_={b.name:(b.head_local.copy(),b.tail_local.copy()) for b in O["esqueleto"].data.bones}; bpy.context.view_layer.update(); pele=arvore(corpo)
r_=random.Random(8); u_=r_.uniform; ZC=B_["cintura"][0].z; ZP=B_["pescoco"][0].z; ZJ=B_["canela.L"][0].z; CY=-.01; UP=Vector((0,0,1))
q=corpo["cabeca"]; MC=Matrix([q[i*4:i*4+4] for i in range(4)]); RC=MC.to_3x3(); hc=lambda x,y,z:MC@Vector((x,y,z))
def densa(o,n,f=lambda c:0):
    bm=bmesh.new(); bm.from_mesh(o.data); bmesh.ops.subdivide_edges(bm,edges=bm.edges,cuts=n,use_grid_fill=True,smooth=1); bmesh.ops.triangulate(bm,faces=[g for g in bm.faces if len(g.verts)>4]); bm.normal_update()
    for v in bm.verts: v.co+=v.normal*f(v.co)
    bm.to_mesh(o.data); bm.free()
# ---------- regata encardida, justa na barriga
n_=lambda c,e:noise.noise(c*e)
densa(re_,1,lambda c:.0045*suave(ZC+.18,ZC,c.z)*math.sin(c.z*95+c.x*20+3*n_(c,7))+.0022*math.sin(c.x*60+c.z*30+4*n_(c,6))*suave(.0,.06,c.y)); mod(re_,'SMOOTH',factor=.4,iterations=2); pele_fora(re_,.004); Lr=bordas(re_); fre=Fora(arvore(re_),pele); grossura(re_,["regata"],.003); are=arvore(re_)
for l in Lr:
    m=sum(l,Vector())/len(l)
    if m.z>ZC: debrum(reparte(l,110),fre,lambda p,B,m=m:B.dot(m-p)<0,.011,"regata",.0030,.003,alisa=4,nome="gola")
RG,RS,RO=linear("#cdc2a8"),linear("#7d6a4a"),linear("#2c2119")
def cor_r(v):
    c=v.co; k=mistura(RG,RS,.35+.45*n_(c,9)); suor=max(suave(.10,.02,(Vector((abs(c.x),c.y,c.z))-Vector((.16,.02,ZP-.20))).length),.8*suave(.10,.03,(c-Vector((0,-.12,ZP-.13))).length)); k=mistura(k,RS,.7*suor); return mistura(k,RO,.75*suave(.12,.42,n_(c+Vector((3,0,1)),14))*suave(ZP-.02,ZC+.1,c.z))
for o in list(sc.objects):
    if o.type=='MESH' and o.name.split(".")[0] in("regata","gola"): colore(o,cor_r)
# ---------- calca de brim: dobras, joelheira de couro remendada e barra gasta
densa(cl,2,lambda c:.0060*math.exp(-((c.z-ZJ-.02)/.07)**2)*math.sin(c.z*88+2.4*n_(c,5))+.0055*math.exp(-((c.z-.78)/.13)**2)*math.sin(c.z*30+c.x*40+4*n_(c,4))+.0080*math.exp(-((c.z-.27)/.055)**2)*math.sin(c.z*100+math.atan2(c.y-.03,abs(c.x)-.19)*2+4*n_(c,5))); mod(cl,'SMOOTH',factor=.4,iterations=2); fcl=Fora(arvore(cl),pele); grossura(cl,["calca"],.004); acl=arvore(cl)
for l,s in(("L",1),("R",-1)):
    H0,K0=B_["coxa."+l]; F0=B_["canela."+l][1]
    def frente(x,z,y=-1): return acl.ray_cast(Vector((x,y,z)),Vector((0,-y,0)),2)
    w,h=.062,.082; pts=[(-w,-h),(w*.9,-h*1.05),(w*1.05,h*.9),(-w*.92,h)]; o_=Vector((K0.x+.006*s,frente(K0.x+.006*s,K0.z+.015)[0].y-.05,K0.z+.015)); estampa(pts,acl,FR,Vector((1,0,0)),UP,o_,"remendo",.0045,nome="joelheira",aneis=6,mult=12)
    q=[Vector((K0.x+.006*s+x*.87,0,K0.z+.015+z*.87)) for x,z in pts]; P=[]
    for a,b in zip(q,q[1:]+q[:1]): P+=[a.lerp(b,k/8) for k in range(8)]
    aj=junta_arv(cl,O[[o.name for o in sc.objects if o.name.startswith("joelheira")][-1]])
    for k in range(0,len(P)):
        a=frente(P[k].x,P[k].z)[0]; b=frente(P[(k+1)%len(P)].x,P[(k+1)%len(P)].z)[0]
        if a and b: fita([a,a.lerp(b,.62)],aj,.0016,"costura",.0014,n=4,longe=.05,afina=False)
    P=[]
    for z in[ZC-.06-.05*i for i in range(16)]:
        if z<F0.z+.16: break
        t=(H0.z-z)/(H0.z-K0.z); m=H0.lerp(K0,t) if t<1 else K0.lerp(F0,(K0.z-z)/(K0.z-F0.z)); h_=fcl.ray_cast(Vector((m.x+s*.4,m.y+.02,z)),Vector((-s,0,0)),.6)
        if h_[0]: P.append(h_[0])
    for dy in(-.004,.004): fita([p+Vector((0,dy,0)) for p in P],fcl,.0011,"costura",.0012,afina=False,longe=.05,passo=.012)
# Cinto largo atras e dos lados (na frente quem manda e o avental).
RC_=cintura(ZC-.045,CY,[are,acl],alt=.03); A=[]
for i in range(81): g=52+256*i/80; A.append([na_cintura(RC_,CY,ZC-.045+dz,g,f) for dz,f in((-.027,-.008),(-.026,.004),(-.022,.0065),(.022,.0065),(.026,.004),(.027,-.008))])
loft("cinto",A,"couro",fecha=False); aci=junta_arv(O["cinto"])
for g in(78,130,180,230,282): 
    B=[[na_cintura(RC_,CY,ZC-.045+dz,g+dg,f) for dz,f in((-.034,-.004),(-.034,.0095),(.034,.0095),(.034,-.004))] for dg in(-3.2,3.2)]; loft("cinto",B,"calca",tampa=True,fecha=True)
# ---------- avental de borracha: ilhos, tiras, bolso com ferramenta e remendo
for _ in range(3):
    for v in av.data.vertices:
        h=are.ray_cast(Vector((v.co.x,-1,v.co.z)),FR,2)
        if h[0] and h[0].y<.0 and v.co.y>h[0].y-.012: v.co.y=h[0].y-.012
    mod(av,'SMOOTH',factor=.5,iterations=3)
for v in av.data.vertices:
    h=are.ray_cast(Vector((v.co.x,-1,v.co.z)),FR,2)
    if h[0] and h[0].y<.0 and v.co.y>h[0].y-.010: v.co.y=h[0].y-.010
Lv=bordas(av); fav=Fora(arvore(av),pele); grossura(av,["borracha"],.006); mod(av,'BEVEL',width=.0015,segments=2,limit_method='ANGLE',angle_limit=1.0); aav=arvore(av)
def no_av(x,z):
    h=aav.ray_cast(Vector((x,-1,z)),FR,2)
    if not h[0]: h=aav.find_nearest(Vector((x,-.2,z)))
    return h[0],h[1] if h[1].y<0 else -h[1]
cs=[v.co.copy() for v in av.data.vertices]; zt=max(c.z for c in cs); xt=max(c.x for c in cs if c.z>zt-.02)-.018; topo_=zt-.020
braco_={v.index for v in corpo.data.vertices if dono[v.index].startswith(('braco','antebraco','mao'))}; tr_=bmesh.new(); tr_.from_mesh(corpo.data); bmesh.ops.delete(tr_,geom=[v for v in tr_.verts if v.index in braco_],context='VERTS'); m=bpy.data.meshes.new("tronco"); tr_.to_mesh(m); tr_.free(); tr_=O.new("tronco",m); acr=junta_arv(tr_,re_); O.remove(tr_)
def por_cima(P,arv=None,n=90,c0=Vector((0,.01,1.30))):
    """Leva o caminho para o lado de fora de tudo que ha embaixo."""
    r=[]
    for p in curva(P,n):
        c=Vector((p.x*.55,c0.y,min(p.z,c0.z))); d=(p-c).normalized(); h=(arv or acr).ray_cast(c+d*.5,-d,.5); r.append(h[0] if h[0] else p)
    for _ in range(3): r=[r[0]]+[(a+2*b+c)/4 for a,b,c in zip(r,r[1:],r[2:])]+[r[-1]]
    return r
for s in(1,-1):
    p,n=no_av(s*xt,topo_); 
    if p is None: p=Vector((s*xt,-.15,topo_)); n=TR
    torno([(.0075,-.003),(.0125,-.002),(.0125,.0022),(.0075,.0032),(.0075,-.003)],"ferro",base(p+n*.001,n,UP),18,"ilhos")
    # Tira do pescoco: sobe pela alca da regata e cruza atras.
    P=[p+n*.004,Vector((s*(xt-.002),-.12,topo_+.004)),Vector((s*.105,-.10,ZP-.075)),Vector((s*.100,-.03,ZP+.02)),Vector((s*.092,.05,ZP+.015)),Vector((s*.045,.10,ZP-.03)),Vector((-s*.010,.11,ZP-.065))]
    fita(por_cima(P[1:],n=50),acr,.0095,"borracha2",.0050,n=54,longe=.08,afina=False,nome="tira_av",lados=5)
    # Tira da cintura: some embaixo da bateria.
    lat=max((c for c in cs if abs(c.z-(ZC+.07))<.02),key=lambda c:c.x*s); fita([lat-Vector((s*.012,0,0)),Vector((s*.21,.02,ZC+.075)),Vector((s*.16,.10,ZC+.085)),Vector((s*.0,.14,ZC+.08))],junta_arv(corpo,re_,cl),.0110,"borracha2",.0062,n=44,longe=.09,afina=False,nome="tira_av",lados=5)
# Barra dobrada em cima.
P=[no_av(-xt-.008+(2*xt+.016)*i/24,topo_+.012)[0] for i in range(25)]; P=[p for p in P if p]; fita(P,aav,.0090,"borracha2",.0040,n=60,longe=.05,afina=False,nome="barra_av")
def bolso(x0,z0,w,h,mt):
    A=[]
    for i in range(13):
        u=2*i/12-1; l=[]
        for z,ab in((z0-h,.001),(z0-h,.010),(z0-h*.6,.015),(z0,.018),(z0+h,.017),(z0+h,.012),(z0+h*.6,.010)): p,n=no_av(x0+u*w,z); l.append(p+n*(ab*(1-.75*abs(u)**6)))
        A.append(l)
    return loft("bolso",A,mt,fecha=False,tampa=False)
bolso(.085,ZC-.115,.060,.060,"borracha2"); bolso(-.075,ZC-.100,.070,.050,"borracha2")
for x0,z0,w,h in((.085,ZC-.115,.060,.060),(-.075,ZC-.100,.070,.050)):
    for sx in(1,-1): p,n=no_av(x0+sx*w*.86,z0+h*.84); torno([(.0001,.0045),(.0052,.0036),(.0068,.0)],"cobre",base(p+n*.009,n,UP),12,"rebite")
def chave(M,L,mt="ferro",nm="chave"):
    """Chave de boca: cabo e duas cabecas."""
    k=lambda R,a0,a1,n=12:[(R*math.cos(math.radians(a0+(a1-a0)*i/n)),R*math.sin(math.radians(a0+(a1-a0)*i/n))) for i in range(n+1)]
    placa(nm,[(-.0085,-L/2),(.0085,-L/2),(.0075,L/2),(-.0075,L/2)],.006,mt,M@Matrix.Translation((0,0,.001)),.002)
    for sg in(1,-1):
        c=[(x,y+0) for x,y in k(.024,-240,60)]; boca=[(.0105,.006),(.0095,-.006),(-.0095,-.006),(-.0105,.006)]; placa(nm,c+boca,.009,mt,M@Matrix.Translation((0,sg*L/2+sg*.010,-.0005))@Matrix.Rotation(math.radians(15 if sg>0 else 195),4,'Z'),.0015)
p,n=no_av(-.100,ZC-.055); chave(base(p+n*.006,n,(1,0,.12)),.150); p,n=no_av(-.055,ZC-.055); fio([p+n*.010-UP*.06,p+n*.010+UP*.020],.0052,"ferro",6,"chave",10); fio([p+n*.010+UP*.018,p+n*.012+UP*.090],.0125,"vermelho",8,"chave",8)
estampa([(-.040,-.030),(.036,-.036),(.044,.026),(-.034,.034)],aav,FR,Vector((1,0,0)),UP,Vector((.075,no_av(.075,ZC+.150)[0].y-.05,ZC+.150)),"remendo",.0040,nome="remendo_av",aneis=5,mult=10)
for x,z in((.043,ZC+.127),(.105,ZC+.121),(.111,ZC+.169),(.049,ZC+.175)): p,n=no_av(x,z); torno([(.0001,.0050),(.0045,.0042),(.0060,.0)],"cobre",base(p+n*.0030,n,UP),12,"rebite")
# ---------- botas de trabalho: as medidas da Tinta, alargadas
antes=set(sc.objects); exec(open(A_+"/../tinta_v2/botas.py").read(),dict(globals())); KB=1.13; PX=B_["pe.L"][0].x-.158*KB
for o in set(sc.objects)-antes:
    s=1 if sum(v.co.x for v in o.data.vertices)>0 else -1; o.data.transform(Matrix.Translation((s*PX,0,0))@Matrix.Scale(KB,4))
    if o.name.split(".")[0].replace("_R","") not in("ilhos",): apaga(o,lambda v:v.co.z>.330)
    o.name="bt_"+o.name
    if not o.data.polygons: O.remove(o)
# ---------- luva de raspa na mao esquerda
P0,W1=B_["antebraco.L"]; e_=(W1-P0).normalized(); MTL=B_["mao.L"][1]; em=(MTL-W1).normalized()
bm=bmesh.new(); bm.from_mesh(corpo.data); bm.normal_update(); bmesh.ops.delete(bm,geom=[v for v in bm.verts if v.co.x<.30 or v.co.z<.6 or v.co.z>1.12 or (v.co-P0).dot(e_)/(W1-P0).length<.74],context='VERTS')
for v in bm.verts: v.co+=v.normal*(.0048+.0016*math.sin((v.co-W1).dot(em)*200+v.co.y*60))
m=bpy.data.meshes.new("luva"); bm.to_mesh(m); bm.free(); g=O.new("luva",m); sc.collection.objects.link(g); mod(g,'SOLIDIFY',thickness=.007,offset=-1); mod(g,'REMESH',mode='VOXEL',voxel_size=.0030,use_smooth_shade=True); mod(g,'SMOOTH',factor=.5,iterations=5); pinta(g,["couro2"]); ag=arvore(g)
for t,l_,f in((.745,.016,.007),(.80,.006,.009)): voltas(ag,P0.lerp(W1,t+.02),e_,.0,0,l_,f,"couro",ate=.12,n=44,nome="punho",onda=.0016)
exec(open(A_+"/ferro.py").read())
# ---------- ferramentas penduradas no cinto: chave inglesa grande atras, molho de chaves do lado
def no_cinto(g,f,dz=0): return na_cintura(RC_,CY,ZC-.045+dz,g,f)
p=no_cinto(118,.022,-.02); d=(p-Vector((0,CY,p.z))).normalized(); fio([no_cinto(118,.006,.020),no_cinto(118,.024,.006),no_cinto(118,.026,-.030),no_cinto(118,.006,-.045)],.0045,"ferro",14,"argola"); chave(base(p+d*.012-UP*.120,d,Vector((d.y*-1,d.x,.10))),.200,"ferro2","chavona")
p=no_cinto(262,.020,-.030); d=(p-Vector((0,CY,p.z))).normalized(); lt_=Vector((-d.y,d.x,0)); fio([p+lt_*(.022*math.cos(t))+UP*(.022*math.sin(t)-.020) for t in[math.tau*k/14 for k in range(15)]],.0024,"ferro",24,"argola")
for k,(a,L,mt) in enumerate(((-24,.060,"cobre"),(-6,.072,"ferro"),(12,.056,"ferro2"),(27,.066,"cobre"))):
    a=math.radians(a); dn=(lt_*math.sin(a)-UP*math.cos(a)); M=base(p-UP*.040+dn*.010+d*(.003*k-.004),d,dn.cross(d)); placa("chaveiro",[(.010*math.cos(t),.010*math.sin(t)-.004) for t in[math.tau*i/10 for i in range(10)]],.0028,mt,M,.0008); placa("chaveiro",[(-.0035,-.010),(.0035,-.010),(.0035,-L*.6),(.0075,-L*.68),(.0035,-L*.76),(.0075,-L*.86),(.0035,-L),(-.0035,-L)],.0026,mt,M,.0006)
# ---------- bone de caminhoneiro: frente dura, tela atras, aba curva e suja
Cb=Vector((0,-.020,1.588)); RX,RY,RZ=.0905,.1165,.108
def pb(a,f,e=0):
    """a: volta (0 = frente); f: 0 na beirada, 1 no alto."""
    a=math.radians(a); fr=max(0,math.cos(a)); z0=1.632-.026*(1-math.cos(a))/2; ph=math.asin(max(-.99,min(.99,(z0-Cb.z)/RZ))); ph=ph+(math.pi/2-ph)*f; q=Cb+Vector((math.sin(a)*(RX+e)*math.cos(ph),-math.cos(a)*(RY+e)*math.cos(ph),(RZ+e)*math.sin(ph)))
    q=Vector(q)
    p=hc(q.x,q.y-.006*fr*math.sin(math.pi*min(1,f*1.25)),q.z+.022*fr**2*math.sin(math.pi*min(1,f*1.15))*f+.004*math.sin(math.pi*f)); c=hc(0,-.02,1.60); d=(p-c).normalized(); h=pele.ray_cast(c+d*.4,-d,.4); r=(p-c).length
    return c+d*max(r,(h[0]-c).length+.0055+e) if h[0] else p
NB=96; A=[[pb(360*k/NB,f,e) for k in range(NB)] for f,e in[(0,-.006),(0,.0)]+[(i/16,.001) for i in range(1,16)]+[(.985,.001)]]; bo=loft("bone",A,"bone",tampa=True); pinta(bo,["bone","tela"])
for p in bo.data.polygons: k=(p.vertices[0]%NB+.5)*360/NB; p.material_index=1 if 82<k<278 and len(p.vertices)==4 else 0
abo=arvore(bo)
for a in(0,42,-42,81,-81,130,-130,180): fita([pb(a,f,.002) for f in((.62,.72,.85,.97) if a==0 else (.02,.2,.4,.6,.8,.97))],abo,.0022,"laranja" if abs(a)<82 else "preto",.0016,longe=.04,afina=False,n=30)
torno([(.0001,.007),(.007,.0055),(.0095,.0)],"bone",base(pb(0,.985,.001),RC@UP,(1,0,0)),16,"botao")
A=[]
for i in range(33):
    a=-66+132*i/32; t=a/66; p=pb(a,.02,-.004); q=pb(a,.02,.004); L_=.074*(1-abs(t)**2.6)**.5+.001; dr=RC@Vector((math.sin(math.radians(a*.42)),-math.cos(math.radians(a*.42)),0)); cai=lambda s:RC@Vector((0,0,-.020*s*s-.012*s*(1-abs(t))-.0*abs(t)))
    top=[q+dr*L_*s*RC.to_scale().y/RC.to_scale().y+cai(s)+RC@Vector((0,0,.0035)) for s in(0,.25,.5,.75,.95,1)]; bot=[q+dr*L_*s+cai(s)-RC@Vector((0,0,.0035)) for s in(1,.95,.75,.5,.25,0)]; top[-1]-=RC@Vector((0,0,.002)); bot[0]+=RC@Vector((0,0,.002)); A.append([p]+top+bot)
ab_=loft("aba",A,"laranja",tampa=True); aab=arvore(ab_)
for s_ in(.55,.75,.90):
    fita([A[i][1].lerp(A[i][6],s_)+RC@Vector((0,0,-.0)) for i in range(3,30)],aab,.0010,"creme",.0010,longe=.03,afina=False,n=60)
# Emblema: ima em U, feito em casa.
MB=base(pb(0,.36,.003),(pb(0,.36,.02)-pb(0,.36,0)).normalized(),(1,0,0)); k=1.15
estampa([(x*k,y*k) for x,y in((-.030,-.022),(.030,-.022),(.033,.024),(0,.030),(-.033,.024))],abo,-(MB.to_3x3()@Vector((0,0,1))).normalized(),MB.to_3x3()@Vector((1,0,0)),MB.to_3x3()@Vector((0,1,0)),MB.translation+(MB.to_3x3()@Vector((0,0,1))).normalized()*.05,"preto",.0022,nome="emblema",aneis=5,mult=8)
U_=[(-.013,-.012),(-.013,.004),(-.009,.013),(0,.017),(.009,.013),(.013,.004),(.013,-.012)]; aem=junta_arv(bo,*[o for o in sc.objects if o.name.startswith("emblema")]); fita([MB@Vector((x*k,y*k,0)) for x,y in U_],aem,.0050,"vermelho",.0030,longe=.04,afina=False,n=30); [fita([MB@Vector((s*.013*k,-.0125*k,0)),MB@Vector((s*.013*k,-.0175*k,0))],aem,.0050,"ferro",.0032,longe=.04,afina=False,n=4) for s in(1,-1)]
# ---------- bigodao, sobrancelhas, costeleta e nuca grisalhas
ar=pele; R=RC; rnd2=random.Random(4); ru=rnd2.uniform; b_=hc; ESC,CLA,GRI,TOR=linear("#3a322d"),linear("#8d827a"),linear("#cfc7bd"),linear("#241d19")
B=Mechas(ar,lambda p:Vector((0,(MC@Vector((0,-.035,1.5))).y,p.z)),(ESC,CLA,GRI,TOR))
for s in(1,-1):
    for cam in(0,1):
        for k in range(9):
            x=.0020+.0040*k; z=1.5275-.0006*k-.0045*cam; h=ar.ray_cast(MC@Vector((s*x,-.4,z)),(R@Vector((0,1,0))).normalized()); p=h[0]; u=k/8; sai=.018+.040*u; cai=.020+.010*(1-u)-.004*cam
            P=[p-h[1]*.003,p+h[1]*(.010+.004*(1-cam))+R@Vector((s*.004,0,-.003)),p+R@Vector((s*sai*.45,-.0130+.006*u,-cai*.55)),p+R@Vector((s*sai*.85,-.0115+.010*u,-cai*(1.0+.15*u))),p+R@Vector((s*(sai*1.22+ru(-.002,.003)),-.0080+.013*u,-cai*(1.12-.35*u)+ru(-.002,.002)))]
            B.faz([P[0]]+[B.fora(v,.0055) for v in P[1:]],.0112*ru(.9,1.15),.0078,n=18,gira=s*ru(-.3,.5),gris=ru(.2,1),m=10,cheia=.55)
B.junta("bigode")
C=b_(0,-.02,1.58); S=Mechas(ar,C,(ESC,CLA,GRI,TOR))
for s in(1,-1):
    for k in range(12):
        t=k/11; x=.0115+.0375*t; z=1.5905+.0080*math.sin(math.pi*min(1,t*.62+.05))+(.0030*t if s>0 else -.002*t); h=ar.ray_cast(MC@Vector((s*x,-.4,z)),(R@Vector((0,1,0))).normalized()); p,n=h[0],h[1]; dz=.0095*(1-t)+(.002 if s>0 else -.003)*t
        S.faz([p-n*.002+R@Vector((0,0,-.0035)),p+n*.0052,p+n*.0062+R@Vector((s*.0085,0,dz*.55)),p+n*.0035+R@Vector((s*(.0175-.005*t),.0010+.006*t,dz*.8-.0010))],.0086*(1-.30*t),.0052,n=10,m=8,gris=ru(.1,.9))
S.junta("sobrancelha")
H=Mechas(ar,C,(ESC,CLA,GRI,TOR))
for s in(1,-1):
    for k in range(7): z=1.598-.0062*k; h=ar.ray_cast(MC@Vector((s*.3,-.046-.001*k,z)),(R@Vector((-s,0,0))).normalized()); p=h[0]; H.faz([p-h[1]*.003,p+h[1]*.007+R@Vector((0,.002,-.008)),p+h[1]*.010+R@Vector((0,.001,-.020)),p+h[1]*.005+R@Vector((0,-.003,-.028))],.0105,.0066,n=12,gris=ru(.2,.9),m=10)
for cam,(z0,L,e0) in enumerate(((1.618,.040,.005),(1.592,.042,.006),(1.566,.044,.006))):
    for k in range(15):
        a=math.radians(100+160*k/14+ru(-4,4)); d=(R@Vector((math.sin(a),-math.cos(a),0))).normalized(); o_=MC@Vector((0,.0,z0+ru(-.004,.004))); h=ar.ray_cast(o_+d*.4,-d,.4); p,n=h[0],h[1]
        if abs(math.degrees(a)-180)>62 and cam>0: continue
        H.faz([p-n*.003,p+n*(e0+.004),p+n*(e0+.007)+R@Vector((ru(-.004,.004),0,-L*.5)),p+n*(e0+.003)+R@Vector((ru(-.006,.006),.004,-L*ru(.9,1.15)))],.0145,.0070,n=12,gris=ru(.1,.8),m=10,gira=ru(-.3,.3))
H.junta("cabelo")
# Lapis de marceneiro atras da orelha.
h=pele.ray_cast(hc(.4,-.052,1.603),(RC@Vector((-1,0,0))).normalized(),1); p=hc((MC.inverted()@h[0]).x+.0065,-.012,1.6035); fio([p+RC@Vector((-.004,-.052,.004)),p+RC@Vector((.006,.040,-.002))],.0042,"laranja",6,"lapis",6); fio([p+RC@Vector((-.004,-.052,.004)),p+RC@Vector((-.0052,-.064,.0050))],lambda t:.0042*(1-t)+.0006,"creme",4,"lapis",6)
exec(open(A_+"/sucata.py").read())
# A mao do ima fica dentro do tambor; a barriga, dentro do pano.
apaga(corpo,lambda v:v.co.x<-.30 and v.co.z<1.12 and (v.co-A0).dot(EI)>.262)
apaga(corpo,lambda v:v.co.z<ZC-.06 and (abs(v.co.x)<.30 or v.co.z<.30))
print("PRONTO",len([o for o in sc.objects if o.type=='MESH']),sum(len(o.data.vertices) for o in sc.objects if o.type=='MESH')); bpy.ops.wm.save_as_mainfile(filepath=A_+"/pronto.blend")
