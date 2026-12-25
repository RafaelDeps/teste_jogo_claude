"""O pedestal dele: ferro forjado e torcido, tres pes em garra, barra em cruz de pontas viradas e o microfone preso pelo cabo. Ja leve.
uso: blender -b --factory-startup -P pedestal.py [-- foto.png]
grava ../vocalista_armas.glb (pedestal, com a origem no punho de couro; microfone, com a origem no encaixe) e
../../../texturas/lutadores/pedestal_cor.png"""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[A_,A_+"/../oficina"]
import bpy
[bpy.data.objects.remove(o) for o in list(bpy.data.objects)]
from desenho import *
import re, tintas, pincel
sc=bpy.context.scene; UP=Vector((0,0,1)); XX=Vector((1,0,0))
cores({"ferro":"#a8a4b6","ferro2":"#5e5a68","tela":"#b8b4c6","couro":"#2c2434","cadarco":"#e8263e","osso":"#f2e6cc","aceso":"#ff3040"})
ASP={k:tintas.ASP[k] for k in("ferro","ferro2","tela","couro","cadarco","osso","aceso")}; GRUPO={}
def em(g):
    for o in sc.objects:
        if o.type=='MESH' and o.name not in GRUPO: GRUPO[o.name]=g
V=lambda x,y,z:Vector((x,y,z)); PE,TOPO=-.72,.74
def torcido(z0,z1,r,voltas_,n,mat="ferro2"):
    """Barra quadrada torcida, como grade de portao."""
    A=[]
    for i in range(n+1):
        z=z0+(z1-z0)*i/n; g=math.tau*voltas_*i/n; A.append([V(r*math.cos(g+math.pi/2*k),r*math.sin(g+math.pi/2*k),z) for k in range(4)])
    return loft("barra",A,mat,tampa=True)
torcido(-.60,-.16,.0215,1.6,20); torcido(.16,.62,.0175,2.0,22); fio([V(0,0,-.17),V(0,0,.17)],.0150,"ferro2",1,"barra",7); fio([V(0,0,.60),V(0,0,TOPO)],.0110,"ferro",1,"barra",7)
torno([(.0205,-.135),(.0235,-.125),(.0205,-.095),(.0232,-.060),(.0205,-.030),(.0232,.005),(.0205,.040),(.0232,.075),(.0205,.105),(.0235,.125),(.0205,.135)],"couro",Matrix(),9,"punho")
for z,r in((-.155,.034),(.155,.034),(.600,.030)): torno([(.014,z-.020),(r,z-.012),(r*1.08,z),(r,z+.012),(.014,z+.020)],"ferro",Matrix(),8,"no")
for k in range(4): a=math.tau*k/4+.4; d=V(math.cos(a),math.sin(a),.25).normalized(); torno([(.0095,.0),(.0070,.012),(.0006,.048)],"osso",base(V(0,0,.155)+d*.028,d,UP),5,"espeto")
# ---------- tres pes em garra
torno([(.012,-.640),(.040,-.630),(.050,-.600),(.036,-.565),(.018,-.540)],"ferro",Matrix(),9,"bojo")
for k in range(3):
    a=math.tau*k/3-math.pi/2; d=V(math.cos(a),math.sin(a),0); P=[V(0,0,-.590)+d*.030,V(0,0,-.535)+d*.100,V(0,0,-.560)+d*.180,V(0,0,-.650)+d*.232,V(0,0,PE)+d*.222]
    fio(P,lambda t:.0185*(1-.35*t)*(1 if t<.80 else max(.05,(1-t)/.20)**.8),"ferro2",10,"garra",6); fio([V(0,0,-.555)+d*.120,V(0,0,-.500)+d*.165,V(0,0,-.470)+d*.225],lambda t:.0110*max(.05,1-t),"osso",4,"espora",5)
# ---------- cruz no alto: pontas viradas para cima, corrente de lado a lado
for s in(1,-1): fio([V(0,0,.60),V(s*.090,0,.585),V(s*.170,0,.605),V(s*.215,0,.675),V(s*.205,0,.745)],lambda t:.0145*(1-.25*t)*(1 if t<.72 else max(.04,(1-t)/.28)**.8),"ferro2",10,"cruz",6); torno([(.006,-.012),(.021,-.007),(.021,.007),(.006,.012)],"ferro",base(V(s*.120,0,.588),XX,UP),7,"no")
fio([V(s_*.130*1.0,-.012,.575-.055*(1-s_*s_)) for s_ in[-1+2*i/8 for i in range(9)]],.0052,"ferro",10,"corrente_p",4)
# ---------- cabo vermelho enrolado e microfone inclinado para a boca
fio([V(math.cos(t*1.0)*(.0235),math.sin(t)*(.0235),.700-.50*(t/19)) for t in[19*i/44 for i in range(45)]],.0056,"cadarco",44,"cabo",4)
em("pedestal")
MIC=V(0,0,TOPO); D=V(0,-.62,.78).normalized(); M=base(MIC+D*.0,D,XX)
torno([(.004,-.020),(.0175,-.012),(.0185,.018),(.0200,.040),(.0165,.046)],"ferro",M,8,"encaixe")
torno([(.0130,-.075),(.0160,-.065),(.0190,.050),(.0235,.092),(.0235,.098)],"couro",M,10,"corpo_m"); torno([(.0255,.094),(.0275,.100),(.0275,.110),(.0255,.115)],"aceso",M,12,"anel_m")
torno([(.0270,.114),(.0375,.128),(.0420,.148),(.0395,.170),(.0270,.187),(.0100,.194)],"tela",M,12,"bola"); torno([(.0425,.143),(.0445,.149),(.0425,.155)],"ferro2",M,12,"anel_m")
for k in range(6): a=math.tau*k/6; fio([M@V(math.cos(a)*r,math.sin(a)*r,h) for r,h in((.0290,.115),(.0425,.148),(.0290,.187),(.008,.197))],.0032,"ferro2",5,"grade",4)
em("microfone")
# ---------- junta, pinta e grava
import collections; CT=collections.Counter()
for o in sc.objects:
    if o.type=='MESH': CT[re.sub(r"\.\d+$","",o.name)]+=sum(len(p.vertices)-2 for p in o.data.polygons)
print("PECAS",CT.most_common())
def junta(g):
    os_=[o for o in sc.objects if GRUPO.get(o.name)==g]; bpy.ops.object.select_all(action='DESELECT'); [o.select_set(True) for o in os_]; bpy.context.view_layer.objects.active=os_[0]; bpy.ops.object.join(); o=bpy.context.view_layer.objects.active; o.name=o.data.name=g; return o
ONDE=dict(pedestal=Vector((0,0,0)),microfone=MIC); P_=[junta(g) for g in ONDE]
for o in P_:
    mod(o,'TRIANGULATE'); o.data.calc_loop_triangles(); ativo(o); bpy.ops.object.shade_smooth_by_angle(angle=math.radians(42)); [o.modifiers.remove(m) for m in list(o.modifiers)]
print("PRONTO pedestal",{o.name:len(o.data.loop_triangles) for o in P_},"total",sum(len(o.data.loop_triangles) for o in P_),"caixa",[(round(min(v.co[i] for o in P_ for v in o.data.vertices),2),round(max(v.co[i] for o in P_ for v in o.data.vertices),2)) for i in range(3)])
if sys.argv[-1].endswith(".png"):
    pincel.pintar(ASP,(),altura=(-1.2,.7)); from retrato import foto; foto(sys.argv[-1],420,900,(0,0,.08),1.85,[(0,8),(50,12),(20,-20)],pintar=False); sys.exit()
ativo(P_[0]); [o.select_set(True) for o in P_]; bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.smart_project(angle_limit=math.radians(66),island_margin=.003,scale_to_bounds=False); bpy.ops.uv.select_all(action='SELECT'); bpy.ops.uv.average_islands_scale(); bpy.ops.uv.pack_islands(rotate=True,margin_method='FRACTION',margin=.003); bpy.ops.object.mode_set(mode='OBJECT')
for o in P_:
    at=o.data.color_attributes.new("Dados",'BYTE_COLOR','CORNER')
    for p in o.data.polygons:
        n=re.sub(r"\.\d+$","",o.data.materials[p.material_index].name); ru,me,_=ASP[n]
        for li in p.loop_indices: at.data[li].color=(me,ru,1.0 if n in("aceso",) else 0.0,1.0)
img=bpy.data.images.new("pedestal_cor",512,512,alpha=False); pincel.pintar(ASP,(),emitir=True,altura=(-1.2,.7))
for m in bpy.data.materials:
    if m.use_nodes: t=m.node_tree.nodes.new("ShaderNodeTexImage"); t.image=img; m.node_tree.nodes.active=t
sc.render.engine='CYCLES'; pr=bpy.context.preferences.addons['cycles'].preferences; pr.compute_device_type='OPTIX'; pr.get_devices(); [setattr(d,"use",d.type!='CPU') for d in pr.devices]; sc.cycles.device='GPU'; sc.cycles.samples=32
bpy.ops.object.select_all(action='DESELECT'); [o.select_set(True) for o in P_]; bpy.context.view_layer.objects.active=P_[0]; bpy.ops.object.bake(type='EMIT',use_clear=True,margin=6)
img.filepath_raw=A_+"/../../../texturas/lutadores/pedestal_cor.png"; img.file_format='PNG'; img.save()
Z=Matrix.Rotation(math.pi,4,'Z')
for o in P_: c=ONDE[o.name]; o.data.transform(Z@Matrix.Translation(-c)); o.location=Z@c; ca=o.data.color_attributes; ca.active_color=ca["Dados"]; ca.render_color_index=ca.find("Dados"); o.data.validate(clean_customdata=False)
bpy.ops.export_scene.gltf(filepath=A_+"/../vocalista_armas.glb",export_format='GLB',use_selection=True,export_vertex_color='ACTIVE',export_all_vertex_colors=False,export_animations=False,export_materials='NONE',export_yup=True)
print("PRONTO glb")
