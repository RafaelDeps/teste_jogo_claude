"""Etapa 1: corpo do Ronin: velho seco, so tendao, de cabeca grande e mao de quem segurou espada a vida toda."""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,A_+"/../oficina")
from corpo import *
def musculo(o):
    """Musculo magro: aumenta o relevo que ja existe e afunda a barriga."""
    me=o.data; bm=bmesh.new(); bm.from_mesh(me); bm.verts.ensure_lookup_table(); ori=[v.co.copy() for v in bm.verts]
    for _ in range(40): bmesh.ops.smooth_vert(bm,verts=[v for v in bm.verts if v.co.z<1.47],factor=.5,use_axis_x=True,use_axis_y=True,use_axis_z=True)
    lis=[v.co.copy() for v in bm.verts]; bm.free()
    for v,a,b in zip(me.vertices,ori,lis):
        x,y,z=abs(a.x),a.y,a.z; tronco=suave(1.00,1.12,z)*suave(1.46,1.40,z); braco=suave(.17,.22,x)*suave(.88,.98,z); c=a+(a-b)*max(.75*tronco,.80*braco)
        c.y+=.014*math.exp(-((z-1.07)/.08)**2)*suave(.14,.02,x)*suave(.02,-.06,y); v.co=c
E_=dict(quadril=(.96,1.0,.96),cintura=(.92,1.0,.90),peito=(1.00,1.0,.97),pescoco=(.98,1.02,.98),cabeca=(1.15,1.12,1.15),clavicula=(1.02,1.10,1.0),braco=(1.0,1.03,1.0),antebraco=(1.10,1.03,1.10),mao=(1.30,1.20,1.30),coxa=(.98,1.06,.98),canela=(1.0,1.06,1.0),pe=(1.14,1.10,1.12))
monta(A_+"/corpo.blend",1.80,E_,{"coxa":-1.6,"braco":-3.0},None,musculo)
