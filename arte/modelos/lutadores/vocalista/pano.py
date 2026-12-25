"""Panos do Vocalista. uso: blender -b heroi.blend -P pano.py -- calca|casaco|bota"""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[A_,A_+"/../oficina"]
from tecido import *
from medidas import *
qual=sys.argv[sys.argv.index("--")+1]; TRONCO=("peito","cintura","quadril","pescoco")
J={b.name:(b.head_local.copy(),b.tail_local.copy()) for b in bpy.data.objects["esqueleto"].data.bones}
ZC=J["cintura"][0].z; ZP=J["pescoco"][0].z; B0=J["braco.L"][0]; K0,K1=J["canela.L"]
def dobra(o,f):
    bm=bmesh.new(); bm.from_mesh(o.data); bm.normal_update()
    for v in bm.verts: v.co+=v.normal*f(v.co)
    bm.to_mesh(o.data); bm.free()
def so_maior(o):
    bm=bmesh.new(); bm.from_mesh(o.data); bm.verts.ensure_lookup_table(); falta=set(bm.verts); G=[]
    while falta:
        v=falta.pop(); g=[v]
        for w in g:
            for e in w.link_edges:
                u=e.other_vert(w)
                if u in falta: falta.discard(u); g.append(u)
        G.append(g)
    G.sort(key=len); bmesh.ops.delete(bm,geom=[v for g in G[:-1] for v in g],context='VERTS'); bm.to_mesh(o.data); bm.free()
def fina(o,maior,vezes=1):
    bm=bmesh.new(); bm.from_mesh(o.data)
    for _ in range(vezes): bmesh.ops.subdivide_edges(bm,edges=[x for x in bm.edges if x.calc_length()>maior],cuts=1,use_grid_fill=True); bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>4])
    bm.to_mesh(o.data); bm.free()
if qual=="calca":
    # Couro justo, com dobra grossa no joelho e na virilha.
    o=recorte("calca",lambda c,d:d.startswith(("coxa","canela","quadril","cintura")) and .25<c.z<CINTO+.06 and abs(c.x)<.36,.0075,alisa=6)
    def vinco(c):
        n=2*noise.noise(Vector((c.x*7,c.y*7,c.z*6)))
        return .0055*math.exp(-((c.z-.60)/.06)**2)*math.sin(c.z*90+c.x*12+n)+.0045*math.exp(-((c.z-1.05)/.07)**2)*math.sin(c.z*46+abs(c.x)*65+n*1.5)+.0040*suave(.52,.40,c.z)*math.sin(c.z*78+c.y*14+n)
    dobra(o,vinco); pele_fora(o,.0050); recorta(o,lambda c:min(c.z-.30,CINTO+.026-.030*suave(.02,-.08,c.y)-c.z),3); pele_fora(o,.0045); acaba(o,"calca",0)
elif qual=="casaco":
    # Sem manga: cava funda, aberto na frente ate a cintura. A gola e a aba sao feitas no duro.py.
    o=recorte("casaco",lambda c,d:(d in TRONCO or d.startswith(("clavicula","braco","coxa"))) and ZC-.06<c.z<ZP+.03 and abs(c.x)<.30,lambda c:.014+.008*suave(1.50,1.28,c.z),alisa=12); mod(o,'SMOOTH',factor=.5,iterations=12); pele_fora(o,.012)
    def dentro(c):
        x=abs(c.x); r=[(ZP+.012-.40*max(0,x-.075))-c.z if x<.16 else 1,c.z-(ZC-.012)]
        # Cava: tudo que passa do ombro sai, e um oval come o lado do peito.
        r.append(math.hypot((x-.262)/.082,(c.z-1.520)/.118)*.08-.08 if c.z<1.520 else .180+.02*suave(1.60,1.52,c.z)*0-x)
        if x<.20 and c.y<-.03+.09*suave(1.48,1.58,c.z): r.append(x-(.088+.022*suave(ZC,1.45,c.z)))
        return min(r)
    recorta(o,dentro,6); so_maior(o); pele_fora(o,.011); fina(o,.010)
    dobra(o,lambda c:.0060*math.exp(-((c.z-1.30)/.06)**2)*math.sin(c.z*60+c.x*15+2*noise.noise(c*6))); mod(o,'SMOOTH',factor=.4,iterations=3); pele_fora(o,.010); acaba(o,"casaco",0)
elif qual=="bota":
    # Cano alto ate embaixo do joelho; a plataforma entra no duro.py.
    topo=.500; o=recorte("bota",lambda c,d:c.x>0 and d.startswith(("canela","pe.")) and c.z<topo+.07,lambda c:.012+.006*suave(topo-.12,topo,c.z)+.005*suave(.14,.02,c.z),alisa=9)
    bm=bmesh.new(); bm.from_mesh(o.data); bmesh.ops.holes_fill(bm,edges=[x for x in bm.edges if x.is_boundary],sides=0)
    for y0,y1 in((.14,-.02),(-.0,-.35)):
        pts=[bm.verts.new(v.co+Vector((0,0,.010*suave(.03,.06,v.co.z)))) for v in list(bm.verts) if y1<v.co.y<y0 and v.co.z<(.13 if y0>.05 else .098)]; bmesh.ops.convex_hull(bm,input=pts)
    bm.to_mesh(o.data); bm.free(); mod(o,'REMESH',mode='VOXEL',voxel_size=.0070); mod(o,'SMOOTH',factor=.5,iterations=12)
    dobra(o,lambda c:.0050*math.exp(-((c.z-.175)/.05)**2)*math.sin(c.z*92+c.y*18+2*noise.noise(c*8)))
    for v in o.data.vertices: v.co.z=max(v.co.z,.020)
    pele_fora(o,.006); recorta(o,lambda c:topo+.040*suave(.05,-.05,c.y)-c.z,5); pele_fora(o,.007); acaba(o,"bota",2)
