"""Corpo com esqueleto e proporcao de heroi, a partir das duas bases do manequim da Tinta (mesma malha nas duas)."""
from comum import *
def ossos_de(e):
    """Esqueleto na base masculina. e: escala de cada osso (x, comprimento, z)."""
    O={"quadril":((0,0,.92),(0,-.005,1.03),None),"cintura":((0,-.005,1.03),(0,-.01,1.19),"quadril"),"peito":((0,-.01,1.19),(0,.012,1.41),"cintura"),
       "pescoco":((0,.012,1.41),(0,-.005,1.5),"peito"),"cabeca":((0,-.005,1.5),(0,-.01,1.69),"pescoco")}
    for s,l in((1,"L"),(-1,"R")):
        O.update({"clavicula."+l:((.02*s,0,1.375),(.172*s,.012,1.362),"peito"),"braco."+l:((.172*s,.012,1.362),(.272*s,.008,1.12),"clavicula."+l),
        "antebraco."+l:((.272*s,.008,1.12),(.367*s,-.066,.885),"braco."+l),"mao."+l:((.367*s,-.066,.885),(.41*s,-.115,.79),"antebraco."+l),
        "coxa."+l:((.098*s,0,.93),(.13*s,-.004,.485),"quadril"),"canela."+l:((.13*s,-.004,.485),(.172*s,.05,.085),"coxa."+l),"pe."+l:((.172*s,.05,.085),(.2*s,-.07,.02),"canela."+l)})
    return {n:(*v,e[n.split(".")[0]]) for n,v in O.items()}
def monta(saida,altura,escala,giros,forca=None,antes=None):
    """forca(co)=quanto entra da base masculina (None = so ela). antes(malha, pontos_lisos): escultura no tamanho da base."""
    R=os.path.dirname(os.path.abspath(__file__))+"/../"
    bpy.ops.wm.open_mainfile(filepath=R+"tinta_v2/manequim.blend"); ela,ele=bpy.data.objects["ela"],bpy.data.objects["ele"]
    def certo(o):
        c=[v.co for v in o.data.vertices]; mx=(min(v.x for v in c)+max(v.x for v in c))/2; z0=min(v.z for v in c); return [Vector((v.x-mx,v.y,v.z-z0)) for v in c]
    F,M=certo(ela),certo(ele); k=1.0
    if forca is None: Q=M
    else: k=1.639/1.690; M=[v*k for v in M]; Q=[f.lerp(m,forca(f)) for f,m in zip(F,M)]
    o=ela; o.name=o.data.name="corpo"; bpy.data.objects.remove(ele)
    for v,q in zip(o.data.vertices,Q): v.co=q
    for n in("olho_L","olho_R"): bpy.data.objects.remove(bpy.data.objects[n])
    def leva(p):
        p=Vector(p)*k
        if forca is None: return p
        perto=sorted(((m-p).length_squared,i) for i,m in enumerate(M))[:60]; s=sum(1/(d+1e-4) for d,_ in perto); return p+sum(((Q[i]-M[i])/(d+1e-4) for d,i in perto),Vector())/s
    OSSOS=ossos_de(escala); arm=bpy.data.armatures.new("esqueleto"); a=bpy.data.objects.new("esqueleto",arm); bpy.context.scene.collection.objects.link(a); ativo(a); bpy.ops.object.mode_set(mode='EDIT')
    for n,(de,ate,pai,_) in OSSOS.items():
        b=arm.edit_bones.new(n); b.head=leva(de); b.tail=leva(ate); b.inherit_scale='NONE'
        if pai: b.parent=arm.edit_bones[pai]
    bpy.ops.object.mode_set(mode='OBJECT')
    with bpy.data.libraries.load(R+"apostador_v2/heroi.blend") as (x,y): y.objects=["corpo"]
    d=y.objects[0]; assert len(d.data.vertices)==len(o.data.vertices); nomes={g.index:g.name for g in d.vertex_groups}; gs={n:o.vertex_groups.new(name=n) for n in nomes.values()}
    for v in d.data.vertices:
        for g in v.groups:
            if g.weight>.001: gs[nomes[g.group]].add([v.index],g.weight,'REPLACE')
    bpy.data.objects.remove(d)
    if antes: antes(o)
    # Guarda o lugar de cada ponto na base: a pintura e feita nessas medidas, nao importa a pose.
    at=o.data.attributes.new("base",'FLOAT_VECTOR','POINT')
    for v in o.data.vertices: at.data[v.index].vector=v.co
    m=o.modifiers.new("a",'ARMATURE'); m.object=a; ativo(a); bpy.ops.object.mode_set(mode='POSE')
    for n,(_,_,_,e) in OSSOS.items(): a.pose.bones[n].scale=e
    bpy.context.view_layer.update()
    for n,g in giros.items():
        for s,l in((1,".L"),(-1,".R")):
            b=a.pose.bones[n+l]; X=b.matrix.copy(); c=X.to_translation(); b.matrix=Matrix.Translation(c)@Matrix.Rotation(math.radians(g*s),4,'Y')@Matrix.Translation(-c)@X; bpy.context.view_layer.update()
    CAB=a.pose.bones["cabeca"].matrix@a.data.bones["cabeca"].matrix_local.inverted()
    bpy.ops.object.mode_set(mode='OBJECT'); ativo(o); bpy.ops.object.modifier_apply(modifier="a"); ativo(a); bpy.ops.object.mode_set(mode='POSE'); bpy.ops.pose.armature_apply(); bpy.ops.object.mode_set(mode='OBJECT')
    c=[v.co.z for v in o.data.vertices]; z0=min(c); E=altura/(max(c)-z0); T=Matrix.Scale(E,4)@Matrix.Translation((0,0,-z0)); o.parent=None; o.matrix_world=Matrix(); o.data.transform(T); arm.transform(T)
    o["cabeca"]=[x for l in(T@CAB) for x in l]   # leva um ponto da cabeca da base para o corpo pronto
    for p in o.data.polygons: p.use_smooth=True
    for b in arm.bones:
        if not b.name.endswith(".R"): print("OSSO",b.name,tuple(round(x,3) for x in b.head_local),tuple(round(x,3) for x in b.tail_local))
    print("PRONTO corpo",len(o.data.vertices),"escala",round(E,3)); bpy.ops.wm.save_as_mainfile(filepath=saida,compress=True)
