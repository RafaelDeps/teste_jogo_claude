"""Etapa final: veste a Entregadora, calca os patins e poe a mochila nas costas. Grava pronto.blend."""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[A_,A_+"/../oficina"]
import bpy; bpy.ops.wm.open_mainfile(filepath=A_+"/heroi.blend")
from tecido import *
from desenho import *
sc=bpy.context.scene; O=bpy.data.objects; corpo=O["corpo"]
cores({"corta":"#ff6a1c","corta2":"#26242e","corta3":"#e6e0d2","forro":"#ff6a1c","blusa":"#17161d","short":"#24222c","faixa":"#b4ff24","meia":"#e9e4d8","meia2":"#ff6a1c","capa":"#2b2933","almofada":"#1b1a21","patim":"#ece6da","patim2":"#26242e","sola":"#1c1b21","cadarco":"#b4ff24","ferro":"#a7a6a8","roda":"#f4f0e2","capacete":"#ff6a1c","lona":"#a4ec1e","lona2":"#24232c","refletor":"#d9dde0","lente":"#ffffff","plastico":"#22212a","adesivo":"#ff6a1c","adesivo2":"#f4efe2","adesivo3":"#28c9c0","papel":"#d8b98a","tinta":"#1d1b20","fitacrepe":"#d9c08a","costura":"#e6e0d2","luva":"#23222a","pele":"#b98059","olho":"#ffffff","cabelo":"#1c1420","aceso":"#b9ff2e","aceso2":"#ff7a2a"})
traz(A_+"/","corta","short","meia","patim","joelheira"); ja,sh,me_,pa,jo=(O[n] for n in("corta","short","meia","patim","joelheira"))
B_={b.name:(b.head_local.copy(),b.tail_local.copy()) for b in O["esqueleto"].data.bones}; bpy.context.view_layer.update(); pele=arvore(corpo)
r_=random.Random(9); u_=r_.uniform; UP=Vector((0,0,1)); XX=Vector((1,0,0)); CY=-.012; ZC=B_["cintura"][0].z; ZP=B_["pescoco"][0].z; R0=corpo["roda"]; K=B_["canela.L"][0]; F0=B_["pe.L"][0]; TRONCO=("peito","cintura","quadril","pescoco")
q=corpo["cabeca"]; MC=Matrix([q[i*4:i*4+4] for i in range(4)]); RC=MC.to_3x3(); IC=MC.inverted(); EC=RC.to_scale().x; hc=lambda x,y,z:MC@Vector((x,y,z))
SETA=[(-.50,-.30),(.02,-.30),(-.10,-.62),(.62,.06),(.02,.66),(.10,.30),(-.34,.30),(-.18,.06),(-.62,.06)]   # a seta quebrada, marca da entrega
marca=lambda s,g=0:[(s*(x*math.cos(g)-y*math.sin(g)),s*(x*math.sin(g)+y*math.cos(g))) for x,y in SETA]
def densa(o,n,maior):
    bm=bmesh.new(); bm.from_mesh(o.data)
    for _ in range(n): bmesh.ops.subdivide_edges(bm,edges=[x for x in bm.edges if x.calc_length()>maior],cuts=1,use_grid_fill=True,smooth=.6); bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>4])
    bm.to_mesh(o.data); bm.free()
def rugas(o,f):
    bm=bmesh.new(); bm.from_mesh(o.data); bm.normal_update()
    for v in bm.verts: v.co+=v.normal*f(v.co,2*noise.noise(Vector((v.co.x*6,v.co.y*6,v.co.z*5))))
    bm.to_mesh(o.data); bm.free()
def risca(bm,co,no,filtro): g=[f for f in bm.faces if filtro(f.calc_center_median())]; bmesh.ops.bisect_plane(bm,geom=list({v for f in g for v in f.verts}|{e for f in g for e in f.edges}|set(g)),plane_co=co,plane_no=no)
# ---------- blusa preta justa, com a seta no peito
bl=recorte("blusa",lambda c,d:(d in TRONCO or d.startswith("clavicula")) and ZC-.10<c.z<ZP+.05 and abs(c.x)<.20,.0040,alisa=4)
recorta(bl,lambda c:min(c.z-(ZC-.065),(ZP+.026-.012*suave(.04,-.07,c.y))-c.z),4); densa(bl,1,.008); pele_fora(bl,.004)
rugas(bl,lambda c,n:.0016*math.sin(c.z*105-abs(c.x)*70+n)*suave(ZC+.14,ZC,c.z)); Lb=bordas(bl); fb=Fora(arvore(bl),pele); grossura(bl,["blusa"],.003); abl=arvore(bl)
for l in Lb: debrum(reparte(l,90),fb,lambda p,B:(fb.find_nearest(p+B*.02)[0]-(p+B*.02)).length<(fb.find_nearest(p-B*.02)[0]-(p-B*.02)).length,.011,"blusa",.0024,.0025,alisa=4)
# ---------- short de ciclista: vivo de cor do lado e barra
densa(sh,1,.008); pele_fora(sh,.005); rugas(sh,lambda c,n:.0022*math.exp(-((c.z-.97)/.05)**2)*suave(.17,.05,abs(c.x))*math.sin(c.z*120-abs(c.x)*90+n)+.0016*math.exp(-((c.z-.87)/.03)**2)*math.sin(c.z*170+n*2)); Ls=bordas(sh); fs_=Fora(arvore(sh),pele); grossura(sh,["short"],.0032); ash=arvore(sh)
for l in Ls: debrum(reparte(l,110),fs_,lambda p,B:(fs_.find_nearest(p+B*.02)[0]-(p+B*.02)).length<(fs_.find_nearest(p-B*.02)[0]-(p-B*.02)).length,.016 if l[0].z<1.0 else .024,"faixa" if l[0].z<1.0 else "short",.0026,.0028,alisa=6)
for s in(1,-1):
    for dy,w,m in((-.012,.0105,"faixa"),(.016,.0040,"corta3")):
        P=[(lambda h:h[0])(fs_.ray_cast(Vector((s*.5,dy+.02*(1.05-z),z)),Vector((-s,0,0)),.6)) for z in[ZC-.05-.02*i for i in range(15)]]; fita([p for p in P if p],fs_,w,m,.0012,afina=False,longe=.05)
# ---------- pochete na frente, de lado
RC_=cintura(ZC-.075,CY,[ash,abl],alt=.03); A=[]
for i in range(97):
    g=360*(i%96)/96; A.append([na_cintura(RC_,CY,ZC-.075+dz+.022*math.sin(math.radians(g)),g,f) for dz,f in((-.014,-.004),(-.013,.0030),(0,.0040),(.013,.0030),(.014,-.004))])
loft("cinto",A,"plastico",fecha=False)
def na_cinta(g,mais,dz): return na_cintura(RC_,CY,ZC-.075+dz+.022*math.sin(math.radians(g)),g,mais)
A=[]
for z,k in((-.052,.0),(-.052,.55),(-.047,.86),(-.030,1),(.012,1),(.030,.90),(.037,.6),(.037,0)):
    l=[]
    for i in range(40):
        t=i/39; g=-62+84*t; b=math.sin(math.pi*min(1,max(0,t)))**.42; l.append(na_cinta(g,.004+.040*b*k,z*(.62+.38*b)))
    l+=[na_cinta(-62+84*(1-i/39),.001,z*.62) for i in range(40)]; A.append(l)
po=loft("pochete",A,"corta2"); mod(po,'SMOOTH',factor=.5,iterations=3); apo=arvore(po)
fita([na_cinta(g,.044,.014) for g in range(-52,14,4)],apo,.0050,"faixa",.0018,afina=False,longe=.05,nome="marca"); fio([na_cinta(9,.040,.012),na_cinta(12,.046,.0),na_cinta(12,.044,-.020)],.0026,"adesivo",10,"pochete",7)
d=(Vector((0,CY,0))-na_cinta(-22,.0,0)); d.z=0; d.normalize(); estampa(marca(.024),apo,d,UP.cross(-d).normalized(),UP,na_cinta(-20,.05,-.020),"adesivo2",.0012,nome="marca",aneis=2)
# ---------- corta-vento: preto nos ombros, claro embaixo, faixa laranja no meio; manga em tres cores
PA,PB=B_["antebraco.L"]; ea=(PB-PA).normalized(); BA=B_["braco.L"][0]; eb=(PA-BA).normalized(); LA=(PB-PA).length; Lj=bordas(ja)
bm=bmesh.new(); bm.from_mesh(ja.data); ZT=[ZP-.150,ZP-.190]; TM=[-.10,-.045]   # alturas no tronco e distancias do cotovelo na manga
for z in ZT: risca(bm,Vector((0,0,z)),UP,lambda c:abs(c.x)<BA.x+.03)
for s in(1,-1):
    for t in TM: risca(bm,Vector((s*PA.x,PA.y,PA.z))+Vector((s*eb.x,eb.y,eb.z))*t,Vector((s*eb.x,eb.y,eb.z)),lambda c,s=s:c.x*s>BA.x+.005)
bm.to_mesh(ja.data); bm.free(); faj=Fora(arvore(ja),pele)
def cor_j(c):
    q=Vector((abs(c.x),c.y,c.z)); t=(q-PA).dot(eb)
    if q.x>BA.x+.03 or (q.x>BA.x+.005 and c.z<ZP-.12): return 1 if t<TM[0] else 0 if t<TM[1] else 2
    return 1 if c.z>ZT[0] else 0 if c.z>ZT[1] else 2
mj=[cor_j(p.center) for p in ja.data.polygons]; pinta(ja,["corta","corta2","corta3","forro"])
for p,m in zip(ja.data.polygons,mj): p.material_index=m
bm=bmesh.new(); bm.from_mesh(ja.data); bmesh.ops.recalc_face_normals(bm,faces=bm.faces); bm.to_mesh(ja.data); bm.free()
mod(ja,'SOLIDIFY',thickness=.0045,offset=-1,material_offset=3,material_offset_rim=0)
for p in ja.data.polygons:
    # O forro so aparece no peito aberto; na manga ele e da cor de fora.
    p.use_smooth=True; p.material_index=min(3,p.material_index)
    if p.material_index==3 and (abs(p.center.x)>.13 or p.center.z<ZC+.07): p.material_index=cor_j(p.center)
aja=arvore(ja); ajo=junta_arv(corpo,bl)
# Barra de elastico e punhos.
zh=ZC+.030; Rb=cintura(zh+.006,CY,[BVHTree.FromPolygons([v.co.copy() for v in ja.data.vertices],[tuple(p.vertices) for p in ja.data.polygons if abs(p.center.x)<.20 and p.center.z<zh+.05])],alt=.012); A=[]
for i in range(89):
    g=9+342*i/88; A.append([na_cintura(Rb,CY,zh-.008+dz,g,f) for dz,f in((-.018,-.012),(-.020,-.001),(-.010,.0055+.0016*math.sin(g*1.3)),(.008,.0060+.0016*math.sin(g*1.3)),(.019,.0010),(.018,-.012))])
b_=loft("barra",A,"corta2",fecha=False); mod(b_,'SOLIDIFY',thickness=.004,offset=-1)
for s,l in((1,"L"),(-1,"R")): P0,P1=B_["antebraco."+l]; voltas(pele,P0.lerp(P1,.90),(P1-P0).normalized(),.002,.3,.017,.012,"corta2",ate=.12,n=48,max_=1.9,nome="barra",onda=.0012)
# Gola alta de funil, aberta na frente, com o forro aparecendo.
N_=60; A=[]; NK=Vector((0,.012,0))
for i in range(N_+1):
    g=34+292*i/N_; a=math.radians(g); d=Vector((math.sin(a),-math.cos(a),0)); fr=suave(120,34,min(g,360-g)); z0=ZP-.012-.050*fr; alt=.082-.012*fr; l=[]
    h=pele.ray_cast(NK+UP*(ZP+.035)+d*.4,-d,.4)[0]; r0=max(.058,(h-NK-UP*(ZP+.035)).length if h else .06)
    for t_,f in((0,.050),(.18,.036),(.40,.026),(.70,.021),(1.0,.023)): l.append(NK+d*(r0+f+.0018*math.sin(g*.35+t_*6))+UP*(z0+alt*t_))
    A.append(l)
go=loft("gola",A,"corta2",fecha=False); mod(go,'SMOOTH',factor=.5,iterations=3); pinta(go,["corta2","forro"]); bm=bmesh.new(); bm.from_mesh(go.data); bm.normal_update()
if sum((f.calc_center_median()-Vector((0,.01,f.calc_center_median().z))).dot(f.normal) for f in bm.faces)<0: bmesh.ops.reverse_faces(bm,faces=bm.faces)
bm.to_mesh(go.data); bm.free(); mod(go,'SOLIDIFY',thickness=.007,offset=0,material_offset=1,material_offset_rim=0); [setattr(p,"use_smooth",True) for p in go.data.polygons]
# Ziper dos dois lados.
fr_=[c for l in Lj for c in l if c.y<-.02 and abs(c.x)<.13 and ZC+.05<c.z<ZP-.05]
for s in(1,-1):
    q=sorted([c for c in fr_ if c.x*s>0],key=lambda c:-c.z)
    if len(q)>6: P=reparte(q,30,False); P=[P[0]]+[(a+b*2+c)/4 for a,b,c in zip(P,P[1:],P[2:])]+[P[-1]]; fio(P,.0042,"faixa",70,"ziper",8)
# ---------- meias caidas, uma de cada cor
def tiras_meia(o,mat):
    am=arvore(o); c0,c1=K,F0; s=1 if o.data.vertices[0].co.x>0 else -1; f=lambda p:Vector((p.x*s,p.y,p.z))
    for z,w in((K.z-.082,.0070),(K.z-.106,.0070)): t=(c0.z-z)/(c0.z-c1.z); voltas(am,f(c0.lerp(c1,t)),f(c1-c0).normalized(),0,.4,w,.0004,mat,ate=.14,n=60,nome="listra",onda=0)
densa(me_,1,.007); Lm=bordas(me_); grossura(me_,["meia"],.003); m2=espelha(me_); tiras_meia(me_,"faixa"); tiras_meia(m2,"meia2")
# ---------- joelheiras: almofada e casco de plastico riscado
Lk=bordas(jo); fj=Fora(arvore(jo),pele); grossura(jo,["almofada"],.0045); aj=arvore(jo)
def joe():
    for l in Lk: debrum(reparte(l,80),fj,lambda p,B:(fj.find_nearest(p+B*.02)[0]-(p+B*.02)).length<(fj.find_nearest(p-B*.02)[0]-(p-B*.02)).length,.009,"capa",.0028,.0035,alisa=4)
    A=[]; c=K+Vector((.004,0,.004))
    for k,al in((1.0,-.003),(1.02,.006),(.96,.0125),(.80,.0185),(.74,.0170),(.50,.0225),(.22,.0255),(.02,.0260)):
        l=[]
        for i in range(44):
            a=math.tau*i/44; x=math.copysign(abs(math.cos(a))**.72,math.cos(a))*.052*k; z=math.copysign(abs(math.sin(a))**.80,math.sin(a))*.066*k; x*=1-.14*(z<0)*abs(z)/.066; h=aj.ray_cast(c+Vector((x,-.3,z)),FR,.6); p=h[0] if h[0] else c+Vector((x,-.02,z)); l.append(Vector((p.x,min(p.y,c.y-.028),p.z))+Vector((x*.15,-al,0)))
        A.append(l)
    cp=loft("casco",A,"capa"); acp=arvore(cp); estampa(marca(.030),acp,FR,XX,UP,c,"faixa",.0012,nome="marca",aneis=2,longe=.4)
    for z in(.058,-.056): voltas(aj,K+Vector((0,.006,z)),(B_["canela.L"][1]-K).normalized(),0,.5,.0095,.0020,"plastico",ate=.16,n=60,nome="tira")
par(joe); espelha(jo)
# ---------- patins: bota clara de biqueira preta, chapa, eixos e quatro rodas acesas
exec(open(A_+"/patins.py").read())
# ---------- luvas sem dedo com chapa no pulso
for s,l in((1,"L"),(-1,"R")):
    P0,P1=B_["mao."+l]; e=(P1-P0).normalized(); L2=(P1-P0).length
    for k,(t,i_) in enumerate(((.02,.004),(.17,-.006),(.32,.007),(.46,-.003))): voltas(pele,P0+e*L2*t,e,i_,k*1.7,.0135,.0024+.0005*(k%2),"luva",ate=.12,n=44,max_=1.9,nome="luva")
    d=Vector((s*.82,-.36,.32)); d=(d-e*d.dot(e)).normalized(); h=pele.ray_cast(P0+e*L2*.20+d*.2,-d,.3)[0]; M=base(h+d*.0045,d,e)
    placa("chapa",[(-.030,-.016),(-.020,-.021),(.028,-.018),(.036,0),(.028,.018),(-.020,.021),(-.030,.016)],.007,"capa",M,.0025); placa("chapa",[(-.016,-.006),(.018,-.006),(.024,0),(.018,.006),(-.016,.006)],.0095,"aceso",M,.002)
exec(open(A_+"/cabeca.py").read())
exec(open(A_+"/mochila.py").read())
# Pele escondida; a do short sai ate perto da barra.
pele_sob=arvore(sh)
apaga(corpo,lambda v:v.co.z<R0+.20 or (abs(v.co.x)<.17 and .98<v.co.z<ZP-.04 and v.co.y>-.2) or (abs(v.co.x)<.26 and .866<v.co.z<1.0 and pele_sob.find_nearest(v.co)[3]<.03) or (BA.x+.03<abs(v.co.x)<PB.x-.05 and v.co.z>PB.z+.07) or (K.z-.05<v.co.z<K.z+.05))
print("PRONTO",len([o for o in sc.objects if o.type=='MESH']),sum(len(o.data.vertices) for o in sc.objects if o.type=='MESH')); bpy.ops.wm.save_as_mainfile(filepath=A_+"/pronto.blend")
