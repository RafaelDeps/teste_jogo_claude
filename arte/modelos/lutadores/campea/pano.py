"""Pecas justas da Campea, cortadas em cima do corpo. uso: blender -b heroi.blend -P pano.py -- malha|bota|joelheira|punho"""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,A_+"/../oficina")
from tecido import *
qual=sys.argv[sys.argv.index("--")+1]; TRONCO=("peito","cintura","quadril","pescoco")
J={b.name:(b.head_local.copy(),b.tail_local.copy()) for b in bpy.data.objects["esqueleto"].data.bones}
P0,P1=J["antebraco.L"]; e=(P1-P0).normalized(); LA=(P1-P0).length; B0,B1=J["braco.L"]; eb=(B1-B0).normalized(); LB=(B1-B0).length
esp_=lambda c:Vector((abs(c.x),c.y,c.z)); ao=lambda c:(esp_(c)-P0).dot(e)/LA
def so_um(o,s):
    bm=bmesh.new(); bm.from_mesh(o.data); bmesh.ops.delete(bm,geom=[v for v in bm.verts if v.co.x*s<0],context='VERTS'); bm.to_mesh(o.data); bm.free()
def dobra(o): c=o.copy(); c.data=o.data.copy(); sc.collection.objects.link(c); c.data.transform(Matrix.Scale(-1,4,(1,0,0))); c.data.flip_normals(); ativo(o); c.select_set(True); bpy.ops.object.join()
if qual=="malha":
    # Maio de luta de um corpo so: alca larga, perna direita ate dentro da bota, esquerda cortada na coxa.
    o=recorte("malha",lambda c,d:(d in TRONCO or d.startswith(("clavicula","coxa","canela","braco"))) and .34<c.z<1.80 and abs(c.x)<.36,.0045,alisa=5)
    mod(o,'SMOOTH',factor=.5,iterations=6); pele_fora(o,.0045)
    def dentro(c):
        x=abs(c.x); r=[(c.z-.40) if c.x<0 else (c.z-.875-.02*math.sin(c.y*9))]
        if c.z>1.35: r.append(((1.568+max(0,x/.118)**2.6*.13) if c.y<.02 else (1.545+max(0,x/.110)**2.2*.13))-c.z if x<.165 else 1)
        if c.z>1.30: r.append(.172+.125*suave(1.585,1.40,c.z)-x)
        return min(r)
    recorta(o,dentro,6); pele_fora(o,.0045); acaba(o,"malha",1)
elif qual=="bota":
    # Bota alta de ringue, de cadarco ate a canela.
    o=recorte("bota",lambda c,d:c.x>0 and d.startswith(("canela","pe.")) and c.z<.52,lambda c:.013+.004*suave(.1,.0,c.z),alisa=9)
    # Bico: casco em volta dos dedos, tudo refeito numa pele so e alisado.
    bm=bmesh.new(); bm.from_mesh(o.data); bmesh.ops.holes_fill(bm,edges=[x for x in bm.edges if x.is_boundary],sides=0)
    for y0,y1 in((.05,-.06),(-.01,-.30)):
        pts=[bm.verts.new(v.co+Vector((0,0,.010*suave(.03,.06,v.co.z)))) for v in list(bm.verts) if y1<v.co.y<y0 and v.co.z<(.125 if y0>0 else .10)]; bmesh.ops.convex_hull(bm,input=pts)
    bm.to_mesh(o.data); bm.free(); mod(o,'REMESH',mode='VOXEL',voxel_size=.0075); mod(o,'SMOOTH',factor=.5,iterations=14)
    for v in o.data.vertices:
        c=v.co; c.z=max(c.z,.0015); f=suave(-.05,-.13,c.y); c.z+=.012*f*suave(.03,.07,c.z)
    pele_fora(o,.006)
    recorta(o,lambda c:.462+.022*suave(.05,-.03,c.y)-c.z,5); pele_fora(o,.008); acaba(o,"bota",2)
elif qual=="joelheira":
    K=J["canela.L"][0]
    def folga(c): r=(c.z-K.z-.0)/.105; return .012+.021*max(0,1-r*r)*suave(.05,-.06,c.y-K.y)+.006*max(0,1-r*r)
    o=recorte("joelheira",lambda c,d:c.x>0 and d.startswith(("coxa","canela")) and abs(c.z-K.z)<.17,folga,alisa=9)
    recorta(o,lambda c:min(K.z+.112-c.z,c.z-K.z+.108),5); pele_fora(o,.010); acaba(o,"joelheira",2)
elif qual=="punho":
    o=recorte("punho",lambda c,d:d.startswith(("antebraco","braco")) and c.x>0 and c.z<1.48,lambda c:.007+.010*max(0,1-((ao(c)-.80)/.22)**2),alisa=8)
    recorta(o,lambda c:min(ao(c)-.60,1.0-ao(c)),4); pele_fora(o,.007); acaba(o,"punho",2)
elif qual=="cotoveleira":
    o=recorte("cotoveleira",lambda c,d:d.startswith(("antebraco","braco")) and c.x>0 and 1.2<c.z<1.58,lambda c:.010+.013*max(0,1-(ao(c)/.36)**2)*suave(-.02,.05,c.y-P0.y),alisa=8)
    recorta(o,lambda c:min(ao(c)+.34,.33-ao(c)),5); pele_fora(o,.008); acaba(o,"cotoveleira",2)
