"""Etapa 1: esqueleto no manequim e proporcao de heroi."""
import bpy, math
from mathutils import Vector
import os; P=os.path.dirname(os.path.abspath(__file__))+"/"
bpy.ops.wm.open_mainfile(filepath=P+"manequim.blend")
o=bpy.data.objects["corpo"]
OSSOS={ # nome: (de, ate, pai, escala (x,y,z), giro em graus no eixo local)
"quadril":((0,0,.92),(0,-.005,1.03),None,(1,1,1)),
"cintura":((0,-.005,1.03),(0,-.01,1.19),"quadril",(.97,1.0,.97)),
"peito":((0,-.01,1.19),(0,.012,1.41),"cintura",(1.06,1.0,1.04)),
"pescoco":((0,.012,1.41),(0,-.005,1.5),"peito",(1.05,.95,1.05)),
"cabeca":((0,-.005,1.5),(0,-.01,1.69),"pescoco",(.98,.98,.98)),
}
for s,l in((1,"L"),(-1,"R")):
    OSSOS.update({
    "clavicula."+l:((.02*s,0,1.375),(.172*s,.012,1.362),"peito",(1.0,1.17,1.0)),
    "braco."+l:((.172*s,.012,1.362),(.272*s,.008,1.12),"clavicula."+l,(1.06,1.05,1.06)),
    "antebraco."+l:((.272*s,.008,1.12),(.367*s,-.066,.885),"braco."+l,(1.08,1.05,1.08)),
    "mao."+l:((.367*s,-.066,.885),(.41*s,-.115,.79),"antebraco."+l,(1.14,1.12,1.14)),
    "coxa."+l:((.098*s,0,.93),(.13*s,-.004,.485),"quadril",(1.0,1.12,1.0)),
    "canela."+l:((.13*s,-.004,.485),(.172*s,.05,.085),"coxa."+l,(1.0,1.13,1.0)),
    "pe."+l:((.172*s,.05,.085),(.2*s,-.07,.02),"canela."+l,(1.1,1.08,1.1)),
    })
arm=bpy.data.armatures.new("esqueleto"); a=bpy.data.objects.new("esqueleto",arm); bpy.context.scene.collection.objects.link(a)
bpy.ops.object.select_all(action='DESELECT'); a.select_set(True); bpy.context.view_layer.objects.active=a
bpy.ops.object.mode_set(mode='EDIT')
for n,(de,ate,pai,_) in OSSOS.items():
    b=arm.edit_bones.new(n); b.head=de; b.tail=ate; b.inherit_scale='NONE'
    if pai: b.parent=arm.edit_bones[pai]
bpy.ops.object.mode_set(mode='OBJECT')
o.select_set(True); bpy.ops.object.parent_set(type='ARMATURE_AUTO')
sem=sum(1 for v in o.data.vertices if not v.groups); print("SEM PESO",sem)
# Filhos soltos acompanham a ponta do pai mesmo sem estarem ligados: com escala no pai a ponta anda junto.
bpy.context.view_layer.objects.active=a; bpy.ops.object.mode_set(mode='POSE')
for n,(_,_,_,e) in OSSOS.items(): a.pose.bones[n].scale=e
bpy.context.view_layer.update()
def gira(n,eixo,g):
    from mathutils import Matrix
    b=a.pose.bones[n]; M=b.matrix.copy(); c=M.to_translation()
    b.matrix=Matrix.Translation(c)@Matrix.Rotation(math.radians(g),4,eixo)@Matrix.Translation(-c)@M; bpy.context.view_layer.update()
# Pernas mais juntas e bracos um pouco mais fechados: postura de quem esta em pe, nao de boneco.
for s,l in((1,"L"),(-1,"R")):
    gira("coxa."+l,'Y',1.6*s)
    gira("braco."+l,'Y',-3*s)
bpy.ops.object.mode_set(mode='OBJECT')
bpy.context.view_layer.objects.active=o
bpy.ops.object.modifier_apply(modifier=[m for m in o.modifiers if m.type=='ARMATURE'][0].name)
bpy.context.view_layer.objects.active=a; bpy.ops.object.mode_set(mode='POSE'); bpy.ops.pose.armature_apply(); bpy.ops.object.mode_set(mode='OBJECT')
zmin=min(v.co.z for v in o.data.vertices); E=1.07
from mathutils import Matrix
M=Matrix.Scale(E,4)@Matrix.Translation((0,0,-zmin)); o.parent=None; o.matrix_world=Matrix(); o.data.transform(M); arm.transform(M)
print("ALTURA",max(v.co.z for v in o.data.vertices))
for b in arm.bones: print("OSSO",b.name,tuple(round(x,3) for x in b.head_local),tuple(round(x,3) for x in b.tail_local))
bpy.ops.wm.save_as_mainfile(filepath=P+"heroi.blend")
