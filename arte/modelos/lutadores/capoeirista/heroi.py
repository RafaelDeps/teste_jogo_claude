"""Etapa 1: corpo do Capoeirista: seco, leve, perna comprida e musculo de quem treina todo dia sem peso nenhum."""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,A_+"/../oficina")
from corpo import *
def musculo(o):
    """Aumenta o relevo que ja existe: a diferenca entre a pele e a pele alisada."""
    me=o.data; bm=bmesh.new(); bm.from_mesh(me); bm.verts.ensure_lookup_table(); ori=[v.co.copy() for v in bm.verts]
    for _ in range(40): bmesh.ops.smooth_vert(bm,verts=[v for v in bm.verts if v.co.z<1.47],factor=.5,use_axis_x=True,use_axis_y=True,use_axis_z=True)
    lis=[v.co.copy() for v in bm.verts]; bm.free()
    bola=lambda c,p,r:(lambda d:(1-d*d)**2 if d<1 else 0)((c-Vector(p)).length/r)
    for v,a,b in zip(me.vertices,ori,lis):
        x,y,z=abs(a.x),a.y,a.z; s=1 if a.x>=0 else -1; tronco=suave(.98,1.08,z)*suave(1.45,1.40,z); braco=suave(.17,.22,x)*suave(.90,.98,z)
        k=max(.55*tronco,.50*braco,.5*suave(.12,.2,z)*suave(.9,.75,z)*(1-braco)); c=a+(a-b)*k; q=Vector((x,y,z))
        # Barriga funda, costela aberta e costas em V.
        k=bola(q,(.0,-.11,1.04),.13); c.y+=.012*k
        k=bola(q,(.085,-.125,1.285),.095); c.y-=.010*k; c.z-=.006*k
        k=bola(q,(.150,.050,1.25),.11); c.x+=.016*k*s; c.y+=.006*k
        k=bola(q,(.150,.0,1.06),.12); c.x-=.008*k*s
        v.co=c
E_=dict(quadril=(.96,1.0,.96),cintura=(.94,1.02,.94),peito=(1.05,1.02,1.02),pescoco=(1.06,1.02,1.04),cabeca=(1.12,1.10,1.12),clavicula=(1.05,1.12,1.02),braco=(1.10,1.03,1.10),antebraco=(1.12,1.04,1.12),mao=(1.26,1.18,1.26),coxa=(1.02,1.12,1.02),canela=(1.06,1.12,1.06),pe=(1.30,1.22,1.26))
monta(A_+"/corpo.blend",1.84,E_,{"coxa":-1.6,"braco":-3.5},None,musculo)
