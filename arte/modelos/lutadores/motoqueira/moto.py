"""A moto dela: longa, baixa, pneu traseiro largo, guidao alto, dois escapamentos com fogo. Feita ja leve, no tamanho do jogo.
uso: blender -b --factory-startup -P moto.py [-- foto.png]
grava ../motoqueira_armas.glb (moto, guidao, cano, roda_f, roda_t: o guidao e um dos canos sao pecas soltas porque ela bate com eles nos combos;
a origem de cada roda e o eixo dela, e a da moto e o chao embaixo do banco)
e ../../../texturas/lutadores/moto_cor.png"""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[A_,A_+"/../oficina"]
import bpy
[bpy.data.objects.remove(o) for o in list(bpy.data.objects)]
from desenho import *
import re, tintas, pincel
sc=bpy.context.scene; UP=Vector((0,0,1)); XX=Vector((1,0,0)); YY=Vector((0,1,0))
cores({"vinho":"#b01e3a","creme":"#f4dfae","cromo":"#dfe4f2","ferro":"#a4a6b6","ferro2":"#5e5c6e","couro":"#3a2c3a","borracha":"#2c2733","aceso":"#ff8a2a","lente":"#ffe2a0","sola":"#241c28"})
ASP={k:tintas.ASP[k] for k in("vinho","creme","cromo","ferro","ferro2","couro","borracha","aceso","lente","sola")}
RT=Vector((0,.66,.375)); RF=Vector((0,-1.00,.355)); GRUPO={}
def anelado(perfil,mat,M,n,nome,f=None):
    """Torno aberto: anel sem tampa, para nao fechar o miolo da roda."""
    return loft(nome,[[M@Vector((q*math.cos(a)*(f(a,h) if f else 1),q*math.sin(a)*(f(a,h) if f else 1),h)) for a in[math.tau*k/n for k in range(n)]] for q,h in perfil],mat)
def em(g):
    """As pecas criadas desde a ultima chamada entram no grupo g."""
    for o in sc.objects:
        if o.type=='MESH' and o.name not in GRUPO: GRUPO[o.name]=g
# ---------- rodas: eixo no X
def roda(c,r,larg,raios,trava):
    M=base(c,XX,UP); w=larg/2; n=24
    anelado([(r*.66,-w*.80),(r*.80,-w*1.0),(r*.95,-w*.88),(r,-w*.45),(r,w*.45),(r*.95,w*.88),(r*.80,w*1.0),(r*.66,w*.80)],"borracha",M,n,"pneu",lambda a,h:1-(trava if abs(h)>w*.4 and int(round(a/math.tau*n))%2 else 0))
    # Faixa creme na lateral, como pneu antigo.
    for s in(1,-1): anelado([(r*.72,s*w*.93),(r*.75,s*(w*1.02+.003)),(r*.82,s*w*1.0)][::s],"creme",M,n,"faixa_p")
    anelado([(r*.56,-w*.60),(r*.69,-w*.85),(r*.69,w*.85),(r*.56,w*.60),(r*.56,-w*.60)],"cromo",M,24,"aro")
    torno([(r*.12,-w*.98),(r*.17,-w*.5),(r*.17,w*.5),(r*.12,w*.98)],"cromo",M,10,"cubo")
    for k in range(raios):
        a=math.tau*k/raios
        for s in(1,-1): d=Vector((0,math.cos(a),math.sin(a))); t=Vector((0,-math.sin(a),math.cos(a))); fio([c+d*r*.12+XX*s*w*.45,c+d*r*.60+t*r*.16*s+XX*s*w*.30],.0075 if larg>.2 else .0060,"ferro",1,"raio",3)
roda(RT,.375,.250,9,.030); torno([(.14,.050),(.145,.074)],"ferro2",base(RT,XX,UP),14,"disco"); em("roda_t")
roda(RF,.355,.135,9,.018); torno([(.115,.060),(.12,.074)],"ferro2",base(RF,XX,UP),14,"disco"); em("roda_f")
# ---------- para-lamas
def paralama(c,r,larg,a0,a1,n,sobe=0.0,mat="vinho",friso=True):
    A=[]; w=larg/2
    for i in range(n+1):
        t=i/n; a=math.radians(a0+(a1-a0)*t); d=Vector((0,math.cos(a),math.sin(a))); k=.72+.28*math.sin(math.pi*min(1,.12+t*.9)); R=r+sobe*t*t; L=[]
        for x,h in((-1,-.060),(-1.02,-.012),(-.80,.022),(-.35,.036),(0,.040),(.35,.036),(.80,.022),(1.02,-.012),(1,-.060)): L.append(c+d*(R+h)+XX*(x*w*k))
        for x,h in((.90,-.058),(.70,.004),(0,.022),(-.70,.004),(-.90,-.058)): L.append(c+d*(R+h)+XX*(x*w*k))
        A.append(L)
    loft("paralama",A,mat,tampa=True)
    if friso:
        P=[c+Vector((0,math.cos(a),math.sin(a)))*(r+sobe*t*t+.041) for t,a in((i/8,math.radians(a0+(a1-a0)*(.04+.92*i/8))) for i in range(9))]; F=[]
        for i,p in enumerate(P): d=(p-c).normalized(); f=.35+.65*suave(0,.25,min(i,8-i)/8); F.append([p-XX*.034*f-d*.004,p-XX*.030*f+d*.004,p+XX*.030*f+d*.004,p+XX*.034*f-d*.004])
        loft("friso",F,"creme",fecha=False)
paralama(RT,.405,.330,8,142,10,.02); paralama(RF,.385,.170,38,150,7)
# Luz de tras.
torno([(.031,0),(.031,.018),(.018,.032)],"aceso",base(RT+Vector((0,.405,.150)),Vector((0,1,.25)),UP),8,"lanterna")
# ---------- quadro
def tubo(p,r,mat="ferro2",n=6,m=6): return fio(p,r,mat,n,"tubo",m)
CB=Vector((0,-.52,.93))          # caixa da direcao
tubo([CB,Vector((0,-.10,.80)),Vector((0,.26,.62)),Vector((0,.46,.60))],.027,n=7)
for s in(1,-1):
    tubo([CB+XX*s*.015,Vector((s*.11,-.42,.42)),Vector((s*.13,-.30,.20)),Vector((s*.13,.20,.185)),Vector((s*.15,.42,.27)),RT+XX*s*.155],.021,n=8,m=5); tubo([Vector((s*.10,.40,.62)),RT+XX*s*.155],.019,"cromo",1)
    # Garfo longo e inclinado.
    tubo([RF+XX*s*.092,RF.lerp(CB,.42)+XX*s*.088],.029,"cromo",1,8); tubo([RF.lerp(CB,.40)+XX*s*.088,CB+Vector((s*.088,-.004,.06))],.021,"ferro",1,8)
    torno([(.026,-.014),(.022,.018)][::1],"cromo",base(RF+XX*s*.095,XX,UP),6,"eixo"); torno([(.032,-.014),(.028,.018)],"cromo",base(RT+XX*s*.165,XX,UP),6,"eixo")
for z in(.0,.075): p=CB+Vector((0,0,-.045+z)); loft("mesa",[[p+Vector((x,y,h)) for x,y in((-.115,-.030),(.115,-.030),(.115,.030),(-.115,.030))] for h in(-.011,.011)],"cromo",tampa=True)
# ---------- tanque em gota, com o emblema
A=[]; TQ=[(-.47,.905,.030,.030),(-.43,.910,.085,.070),(-.32,.900,.135,.105),(-.18,.872,.150,.112),(-.03,.822,.128,.098),(.10,.765,.085,.066),(.19,.728,.035,.030)]
for y,z,rx,rz in TQ: A.append(anel(base(Vector((0,y,z)),Vector((0,1,-.22)),XX),rx,rz,16,2.35))
loft("tanque",A,"vinho",tampa=True)
for s in(1,-1):
    B=[]
    for y,z,rx,rz in TQ[1:-1]:
        L=[]
        for g in(-24,-14,2,14,24): a=math.radians(g); L.append(Vector((s*(rx*math.copysign(abs(math.cos(a))**(2/2.35),1)+.0035*(1 if abs(g)<20 else -1.5)),y,z+rz*math.copysign(abs(math.sin(a))**(2/2.35),a))))
        B.append(L)
    loft("faixa_t",B,"creme",fecha=False)
    M=base(Vector((s*.147,-.215,.880)),XX*s,UP); torno([(.050,0),(.048,.010),(.038,.012),(.035,.006)],"cromo",M,12,"emblema"); torno([(.014,.006),(.009,.014)],"vinho",M,6,"emblema")
torno([(.035,0),(.034,.014),(.020,.021)],"cromo",base(Vector((0,-.20,.980)),Vector((0,-.18,1)),XX),9,"tampa")
# ---------- banco baixo com encosto
A=[]
for y,z,w,h in((.13,.700,.050,.022),(.19,.700,.115,.040),(.30,.672,.165,.050),(.42,.668,.175,.056),(.52,.690,.165,.062),(.60,.745,.140,.050),(.645,.800,.105,.020)): A.append(anel(base(Vector((0,y,z)),Vector((0,1,.15 if y<.5 else .8)),XX),w,h,12,2.6))
loft("banco",A,"couro",tampa=True)
# ---------- motor em V
CM=Vector((0,-.10,.33)); torno([(.120,-.150),(.150,-.110),(.150,.110),(.120,.150)],"ferro",base(CM,XX,UP),14,"carter"); torno([(.090,-.13),(.105,-.09),(.105,.09),(.090,.13)],"ferro2",base(CM+Vector((0,.24,.015)),XX,UP),10,"cambio")
for s in(1,-1): torno([(.105,0),(.100,.014),(.050,.022),(.001,.024)],"cromo",base(CM+XX*s*.150,XX*s,UP),14,"tampa_m"); torno([(.030,.020),(.024,.033)],"vinho",base(CM+XX*s*.150,XX*s,UP),8,"tampa_m")
for g in(-25,27):
    d=Vector((0,math.sin(math.radians(g)),math.cos(math.radians(g)))); M=base(CM+d*.115,d,XX); per=[(.075,0)]
    for k in range(4): h=.018+.045*k; per+=[(.070,h),(.100,h+.008),(.100,h+.022),(.070,h+.030)]
    torno(per+[(.070,.200)],"ferro",M,10,"cilindro"); torno([(.092,.196),(.098,.212),(.088,.252),(.045,.274)],"cromo",M,10,"cabecote")
    tubo([M@Vector((.088,0,.03)),M@Vector((.088,0,.22))],.011,"cromo",1,6)
torno([(.090,0),(.094,.014),(.088,.050),(.060,.062)],"cromo",base(Vector((.095,-.085,.62)),XX,UP),14,"filtro"); torno([(.050,.060),(.044,.071)],"vinho",base(Vector((.095,-.085,.62)),XX,UP),10,"filtro")
em("moto")
# ---------- escapamentos: dois canos do lado direito dela que sobem no fim, com a boca em brasa
for k,(z0,y0) in enumerate(((.58,-.24),(.60,.05))):
    zf=.285+.115*k; P=[Vector((-.085,y0,z0)),Vector((-.165,y0-.045,z0-.06)),Vector((-.185,y0+.02,zf+.03)),Vector((-.190,.28,zf-.02)),Vector((-.205,.70,zf)),Vector((-.215,1.06,zf+.115))]
    fio(P,lambda t:.026+.016*suave(.45,.62,t),"cromo",10,"cano",7); T=(P[-1]-P[-2]).normalized(); M=base(P[-1]-T*.012,T,XX); torno([(.041,0),(.056,.035),(.060,.060),(.048,.056),(.040,.020)],"cromo",M,9,"boca"); torno([(.044,.034),(.020,.026)],"aceso",M,9,"boca_acesa")
    em("cano" if k else "moto")
# ---------- guidao alto, farol, pedaleiras
G=CB+Vector((0,.02,.09))
for s in(1,-1):
    fio([G+XX*s*.045,G+Vector((s*.075,-.01,.14)),G+Vector((s*.200,.005,.300)),G+Vector((s*.300,.050,.345)),G+Vector((s*.375,.125,.330))],.0135,"cromo",9,"guidao",6); a,b=G+Vector((s*.335,.082,.341)),G+Vector((s*.440,.195,.312)); fio([a,b],.0215,"couro",1,"punho",7)
    fio([G+Vector((s*.300,.028,.330)),G+Vector((s*.400,.110,.305))],.0062,"cromo",2,"manete",5)
    fio([G+Vector((s*.260,.030,.335)),G+Vector((s*.300,.0,.415))],.0055,"cromo",1,"haste_e",5); torno([(.040,-.004),(.042,.004),(.020,.010)],"cromo",base(G+Vector((s*.305,-.002,.445)),Vector((0,-1,.1)),XX),9,"espelho")
em("guidao")
for s in(1,-1): fio([Vector((s*.13,-.36,.235)),Vector((s*.285,-.36,.235))],.0170,"couro",1,"pedal",7)
FA=CB+Vector((0,-.115,-.045)); torno([(.001,-.090),(.050,-.075),(.084,-.030),(.092,.010),(.095,.030),(.084,.036)],"cromo",base(FA,Vector((0,-1,-.05)),UP),14,"farol"); torno([(.084,.030),(.050,.048)],"lente",base(FA,Vector((0,-1,-.05)),UP),14,"farol_l")
em("moto")
# ---------- junta, pinta e grava
import collections; CT=collections.Counter()
for o in sc.objects:
    if o.type=='MESH': CT[re.sub(r"\.\d+$","",o.name)]+=sum(len(p.vertices)-2 for p in o.data.polygons)
print("PECAS",CT.most_common())
def junta(g):
    os_=[o for o in sc.objects if GRUPO.get(o.name)==g]; bpy.ops.object.select_all(action='DESELECT'); [o.select_set(True) for o in os_]; bpy.context.view_layer.objects.active=os_[0]; bpy.ops.object.join(); o=bpy.context.view_layer.objects.active; o.name=o.data.name=g; return o
PC=Vector((-.19,.28,.40)); ONDE=dict(moto=Vector((0,0,0)),roda_f=RF,roda_t=RT,guidao=G,cano=PC); P_=[junta(g) for g in ONDE]
for o in P_:
    mod(o,'TRIANGULATE'); o.data.calc_loop_triangles(); ativo(o); bpy.ops.object.shade_smooth_by_angle(angle=math.radians(42)); [o.modifiers.remove(m) for m in list(o.modifiers)]
print("PRONTO moto",{o.name:len(o.data.loop_triangles) for o in P_},"total",sum(len(o.data.loop_triangles) for o in P_),"caixa",[(round(min(v.co[i] for o in P_ for v in o.data.vertices),2),round(max(v.co[i] for o in P_ for v in o.data.vertices),2)) for i in range(3)])
if sys.argv[-1].endswith(".png"):
    pincel.pintar(ASP,(),altura=(-.1,1.1)); from retrato import foto; foto(sys.argv[-1],760,560,(0,0,.62),1.75,[(90,8),(-55,12),(25,10)],pintar=False); sys.exit()
ativo(P_[0]); [o.select_set(True) for o in P_]; bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.smart_project(angle_limit=math.radians(66),island_margin=.003,scale_to_bounds=False); bpy.ops.uv.select_all(action='SELECT'); bpy.ops.uv.average_islands_scale(); bpy.ops.uv.pack_islands(rotate=True,margin_method='FRACTION',margin=.003); bpy.ops.object.mode_set(mode='OBJECT')
for o in P_:
    at=o.data.color_attributes.new("Dados",'BYTE_COLOR','CORNER')
    for p in o.data.polygons:
        n=re.sub(r"\.\d+$","",o.data.materials[p.material_index].name); ru,me,_=ASP[n]
        for li in p.loop_indices: at.data[li].color=(me,ru,1.0 if n in("aceso","lente") else 0.0,1.0)
img=bpy.data.images.new("moto_cor",1024,1024,alpha=False); pincel.pintar(ASP,(),emitir=True,altura=(-.1,1.1))
for m in bpy.data.materials:
    if m.use_nodes: t=m.node_tree.nodes.new("ShaderNodeTexImage"); t.image=img; m.node_tree.nodes.active=t
sc.render.engine='CYCLES'; pr=bpy.context.preferences.addons['cycles'].preferences; pr.compute_device_type='OPTIX'; pr.get_devices(); [setattr(d,"use",d.type!='CPU') for d in pr.devices]; sc.cycles.device='GPU'; sc.cycles.samples=32
bpy.ops.object.select_all(action='DESELECT'); [o.select_set(True) for o in P_]; bpy.context.view_layer.objects.active=P_[0]; bpy.ops.object.bake(type='EMIT',use_clear=True,margin=6)
img.filepath_raw=A_+"/../../../texturas/lutadores/moto_cor.png"; img.file_format='PNG'; img.save()
Z=Matrix.Rotation(math.pi,4,'Z')
for o in P_: c=ONDE[o.name]; o.data.transform(Z@Matrix.Translation(-c)); o.location=Z@c; ca=o.data.color_attributes; ca.active_color=ca["Dados"]; ca.render_color_index=ca.find("Dados"); o.data.validate(clean_customdata=False)
bpy.ops.export_scene.gltf(filepath=A_+"/../motoqueira_armas.glb",export_format='GLB',use_selection=True,export_vertex_color='ACTIVE',export_all_vertex_colors=False,export_animations=False,export_materials='NONE',export_yup=True)
print("PRONTO glb")
