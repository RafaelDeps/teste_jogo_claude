"""Ferramentas de modelagem comuns aos lutadores feitos depois da Tinta (Elementos e Arsenal)."""
import bpy, bmesh, math, os
from mathutils import Vector, Matrix
from mathutils.bvhtree import BVHTree
P=os.path.dirname(os.path.abspath(__file__))+"/"
MAT={}
def linear(h):
    c=[int(h[i:i+2],16)/255 for i in(1,3,5)]; return tuple(x/12.92 if x<=.04045 else((x+.055)/1.055)**2.4 for x in c)
def cores(tabela):
    for n,h in tabela.items():
        m=bpy.data.materials.get(n) or bpy.data.materials.new(n); m.diffuse_color=(*linear(h),1); m.use_nodes=True; MAT[n]=m
def suave(a,b,v):
    t=min(1,max(0,(v-a)/(b-a))); return t*t*(3-2*t)
def mistura(a,b,t): return tuple(x+(y-x)*t for x,y in zip(a,b))
def obj(nome,vs,fs,mat,liso=True,normal=True):
    m=bpy.data.meshes.new(nome); m.from_pydata([tuple(v) for v in vs],[],fs); m.update()
    o=bpy.data.objects.new(nome,m); bpy.context.scene.collection.objects.link(o); m.materials.append(MAT[mat])
    if normal:
        bm=bmesh.new(); bm.from_mesh(m); bmesh.ops.recalc_face_normals(bm,faces=bm.faces); bm.to_mesh(m); bm.free()
    for p in m.polygons: p.use_smooth=liso
    return o
def ativo(o):
    bpy.ops.object.select_all(action='DESELECT'); o.hide_set(False); o.select_set(True); bpy.context.view_layer.objects.active=o
def mod(o,tipo,**k):
    ativo(o); m=o.modifiers.new("m",tipo)
    for a,b in k.items(): setattr(m,a,b)
    bpy.ops.object.modifier_apply(modifier=m.name)
def chanfro(o,larg=.004,seg=2):
    mod(o,'BEVEL',width=larg,segments=seg,limit_method='ANGLE',angle_limit=math.radians(28))
    for p in o.data.polygons: p.use_smooth=True
    return o
def base(origem,z,x=None):
    z=z.normalized(); x=Vector(x or(1,0,0)); y=z.cross(x).normalized(); x=y.cross(z)
    M=Matrix((x,y,z)).transposed().to_4x4(); M.translation=origem; return M
def placa(nome,pts,esp,mat,M,bev=.003):
    n=len(pts); vs=[M@Vector((*p,0)) for p in pts]+[M@Vector((*p,esp)) for p in pts]
    fs=[tuple(range(n))[::-1],tuple(range(n,2*n))]+[(i,(i+1)%n,n+(i+1)%n,n+i) for i in range(n)]
    return chanfro(obj(nome,vs,fs,mat),bev)
def loft(nome,aneis,mat,fecha=True,tampa=False):
    n=len(aneis[0]); vs=[v for a in aneis for v in a]; fs=[]
    for i in range(len(aneis)-1):
        for j in range(n if fecha else n-1): fs.append((i*n+j,i*n+(j+1)%n,(i+1)*n+(j+1)%n,(i+1)*n+j))
    if tampa: fs+=[tuple(range(n)),tuple(range(len(vs)-n,len(vs)))]
    return obj(nome,vs,fs,mat)
def anel(M,rx,ry,n=32,pot=2.0,fase=0):
    r=[]
    for i in range(n):
        a=math.tau*i/n+fase; c,s=math.cos(a),math.sin(a)
        r.append(M@Vector((rx*math.copysign(abs(c)**(2/pot),c),ry*math.copysign(abs(s)**(2/pot),s),0)))
    return r
def espelha(o):
    c=o.copy(); c.data=o.data.copy(); c.name=o.name+"_R"; bpy.context.scene.collection.objects.link(c); c.data.transform(Matrix.Scale(-1,4,(1,0,0))); c.data.flip_normals(); return c
def pinta(o,mats): o.data.materials.clear(); [o.data.materials.append(MAT[m]) for m in mats]
def curva(p,n):
    """Curva suave que passa pelos pontos."""
    p=[Vector(x) for x in p]; q=[p[0]*2-p[1]]+p+[p[-1]*2-p[-2]]; r=[]
    for j in range(n+1):
        u=j/n*(len(p)-1); i=min(int(u),len(p)-2); f=u-i; a,b,c,d=q[i:i+4]
        r.append(.5*((2*b)+(c-a)*f+(2*a-5*b+4*c-d)*f*f+(3*b-a-3*c+d)*f**3))
    return r
def arvore(o): return BVHTree.FromObject(o,bpy.context.evaluated_depsgraph_get())
def colore(o,f):
    """Cor por vertice (em sRGB '#rrggbb' ou tupla linear) na camada Cor."""
    at=o.data.color_attributes.get("Cor") or o.data.color_attributes.new("Cor",'FLOAT_COLOR','POINT')
    for v in o.data.vertices:
        c=f(v); c=linear(c) if isinstance(c,str) else c; at.data[v.index].color=(*c,1)
    o.data.color_attributes.active_color=at
