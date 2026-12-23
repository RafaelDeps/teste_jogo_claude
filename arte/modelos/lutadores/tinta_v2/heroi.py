"""Etapa 1: corpo de boxeadora (mistura das duas bases, que tem a mesma malha), esqueleto e proporcao de heroi."""
import bpy, math, os
from mathutils import Vector, Matrix
P=os.path.dirname(os.path.abspath(__file__))+"/"
bpy.ops.wm.open_mainfile(filepath=P+"manequim.blend")
ela,ele=bpy.data.objects["ela"],bpy.data.objects["ele"]
def suave(a,b,v):
    t=min(1,max(0,(v-a)/(b-a))); return t*t*(3-2*t)
def certo(o):
    c=[v.co for v in o.data.vertices]; mx=(min(v.x for v in c)+max(v.x for v in c))/2; z0=min(v.z for v in c); return [Vector((v.x-mx,v.y,v.z-z0)) for v in c],mx,z0
F,fx,fz=certo(ela); M,_,_=certo(ele); M=[v*(1.639/1.690) for v in M]
def forca(c):
    """Quanto do corpo dele entra: muito em ombro, costas e braco; quase nada no rosto e no quadril."""
    x,y,z=abs(c.x),c.y,c.z
    w=.20+.12*suave(.75,.45,z)
    w+=(.34-w)*suave(.98,1.12,z)
    w+=(.62-w)*suave(1.14,1.30,z)
    w+=(.80-w)*suave(.15,.22,x)*suave(.70,.9,z)
    w+=(.40-w)*suave(1.37,1.41,z)*suave(.10,.06,x)
    return w+(.05-w)*suave(1.40,1.46,z)
W=[forca(f) for f in F]; Q=[f.lerp(m,w) for f,m,w in zip(F,M,W)]
for v,q in zip(ela.data.vertices,Q): v.co=q
o=ela; o.name=o.data.name="corpo"; bpy.data.objects.remove(ele)
def leva(p):
    """Ponto de dentro do corpo dele no corpo misturado: acompanha a pele em volta."""
    p=Vector(p)*(1.639/1.690); perto=sorted(((m-p).length_squared,i) for i,m in enumerate(M))[:60]; s=sum(1/(d+1e-4) for d,_ in perto)
    return p+sum(((Q[i]-M[i])/(d+1e-4) for d,i in perto),Vector())/s
OSSOS={ # nome: (de, ate, pai, escala (x,y,z))
"quadril":((0,0,.92),(0,-.005,1.03),None,(1.0,1,1)),
"cintura":((0,-.005,1.03),(0,-.01,1.19),"quadril",(.99,1.0,.98)),
"peito":((0,-.01,1.19),(0,.012,1.41),"cintura",(1.09,1.0,1.02)),
"pescoco":((0,.012,1.41),(0,-.005,1.5),"peito",(1.10,.93,1.06)),
"cabeca":((0,-.005,1.5),(0,-.01,1.69),"pescoco",(1.13,1.10,1.12)),
}
for s,l in((1,"L"),(-1,"R")):
    OSSOS.update({
    "clavicula."+l:((.02*s,0,1.375),(.172*s,.012,1.362),"peito",(1.0,1.14,1.0)),
    "braco."+l:((.172*s,.012,1.362),(.272*s,.008,1.12),"clavicula."+l,(1.14,1.03,1.12)),
    "antebraco."+l:((.272*s,.008,1.12),(.367*s,-.066,.885),"braco."+l,(1.16,1.02,1.16)),
    "mao."+l:((.367*s,-.066,.885),(.41*s,-.115,.79),"antebraco."+l,(1.20,1.16,1.20)),
    "coxa."+l:((.098*s,0,.93),(.13*s,-.004,.485),"quadril",(1.03,1.10,1.03)),
    "canela."+l:((.13*s,-.004,.485),(.172*s,.05,.085),"coxa."+l,(1.05,1.10,1.05)),
    "pe."+l:((.172*s,.05,.085),(.2*s,-.07,.02),"canela."+l,(1.1,1.08,1.1)),
    })
arm=bpy.data.armatures.new("esqueleto"); a=bpy.data.objects.new("esqueleto",arm); bpy.context.scene.collection.objects.link(a)
def ativo(x): bpy.ops.object.select_all(action='DESELECT'); x.select_set(True); bpy.context.view_layer.objects.active=x
ativo(a); bpy.ops.object.mode_set(mode='EDIT')
for n,(de,ate,pai,_) in OSSOS.items():
    b=arm.edit_bones.new(n); b.head=leva(de); b.tail=leva(ate); b.inherit_scale='NONE'
    if pai: b.parent=arm.edit_bones[pai]
bpy.ops.object.mode_set(mode='OBJECT')
# A malha tem os mesmos vertices do manequim do Apostador: os pesos vem de la, vertice por vertice.
with bpy.data.libraries.load(P+"../apostador_v2/heroi.blend") as (x,y): y.objects=["corpo"]
d=y.objects[0]; assert len(d.data.vertices)==len(o.data.vertices)
nomes={g.index:g.name for g in d.vertex_groups}; gs={n:o.vertex_groups.new(name=n) for n in nomes.values()}
for v in d.data.vertices:
    for g in v.groups:
        if g.weight>.001: gs[nomes[g.group]].add([v.index],g.weight,'REPLACE')
bpy.data.objects.remove(d); m=o.modifiers.new("a",'ARMATURE'); m.object=a
print("SEM PESO",sum(1 for v in o.data.vertices if not v.groups))
ativo(a); bpy.ops.object.mode_set(mode='POSE')
for n,(_,_,_,e) in OSSOS.items(): a.pose.bones[n].scale=e
bpy.context.view_layer.update()
def gira(n,eixo,g):
    b=a.pose.bones[n]; X=b.matrix.copy(); c=X.to_translation()
    b.matrix=Matrix.Translation(c)@Matrix.Rotation(math.radians(g),4,eixo)@Matrix.Translation(-c)@X; bpy.context.view_layer.update()
for s,l in((1,"L"),(-1,"R")): gira("coxa."+l,'Y',-1.0*s); gira("braco."+l,'Y',-2*s)
bpy.ops.object.mode_set(mode='OBJECT')
for x in [o]: ativo(x); bpy.ops.object.modifier_apply(modifier=[m for m in x.modifiers if m.type=='ARMATURE'][0].name)
ativo(a); bpy.ops.object.mode_set(mode='POSE'); bpy.ops.pose.armature_apply(); bpy.ops.object.mode_set(mode='OBJECT')
c=[v.co.z for v in o.data.vertices]; z0=min(c); E=1.78/(max(c)-z0); T=Matrix.Scale(E,4)@Matrix.Translation((0,0,-z0))
o.parent=None; o.matrix_world=Matrix(); o.data.transform(T)
for n in('olho_L','olho_R'): bpy.data.objects.remove(bpy.data.objects[n])
arm.transform(T)
for p in o.data.polygons: p.use_smooth=True
for b in arm.bones: print("OSSO",b.name,tuple(round(x,3) for x in b.head_local),tuple(round(x,3) for x in b.tail_local))
print("PRONTO corpo",len(o.data.vertices),"escala",round(E,3))
bpy.ops.wm.save_as_mainfile(filepath=P+"corpo.blend",compress=True)
