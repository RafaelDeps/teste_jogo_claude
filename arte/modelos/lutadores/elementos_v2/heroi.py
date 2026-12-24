"""Etapa 1: corpo do Elementos: forte como um touro, com barriga por cima do musculo."""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,A_+"/../oficina")
from corpo import *
def musculo(o):
    """Aumenta o relevo que ja existe: a diferenca entre a pele e a pele alisada."""
    me=o.data; bm=bmesh.new(); bm.from_mesh(me); bm.verts.ensure_lookup_table(); ori=[v.co.copy() for v in bm.verts]
    for _ in range(45): bmesh.ops.smooth_vert(bm,verts=[v for v in bm.verts if v.co.z<1.47],factor=.5,use_axis_x=True,use_axis_y=True,use_axis_z=True)
    lis=[v.co.copy() for v in bm.verts]; bm.free()
    bola=lambda c,p,r:(lambda d:(1-d*d)**2 if d<1 else 0)((c-Vector(p)).length/r)
    for v,a,b in zip(me.vertices,ori,lis):
        x,y,z=abs(a.x),a.y,a.z; tronco=suave(1.00,1.12,z)*suave(1.45,1.40,z); braco=suave(.17,.22,x)*suave(.90,.98,z)
        k=max(.50*tronco,.62*braco,.6*suave(.12,.2,z)*suave(.9,.75,z)*(1-braco)); bar=suave(.92,1.0,z)*suave(1.24,1.14,z)*suave(.03,-.05,y)
        k*=1-.85*bar; c=a+(a-b)*k
        # Barriga: cheia na frente, macia dos lados.
        c.y-=.062*math.exp(-((z-1.045)/.095)**2)*suave(.165,.02,x)*suave(.02,-.06,y); c.x+=math.copysign(.014*math.exp(-((z-1.06)/.07)**2)*suave(.05,.13,x)*suave(.24,.18,x),a.x)
        # Trapezio alto, peito e costas largas.
        q=Vector((x,y,z)); s=1 if a.x>=0 else -1
        k=bola(q,(.075,.030,1.415),.095); c.z+=.017*k; c.y+=.002*k
        k=bola(q,(.095,-.125,1.27),.095); c.y-=.022*k; c.z-=.006*k
        k=bola(q,(.150,.055,1.24),.11); c.x+=.024*k*s; c.y+=.012*k
        k=bola(q,(.205,.0,1.335),.075); c.x+=.006*k*s; c.z-=.008*k
        v.co=c
E_=dict(quadril=(1.10,1,1.10),cintura=(1.13,.96,1.12),peito=(1.20,1.0,1.17),pescoco=(1.36,.86,1.30),cabeca=(1.16,1.12,1.16),clavicula=(1.12,1.20,1.12),braco=(1.32,.98,1.32),antebraco=(1.32,.98,1.32),mao=(1.36,1.22,1.36),coxa=(1.17,.97,1.17),canela=(1.20,.97,1.20),pe=(1.30,1.16,1.24))
monta(A_+"/corpo.blend",1.86,E_,{"coxa":-.5,"braco":-1.5},None,musculo)
