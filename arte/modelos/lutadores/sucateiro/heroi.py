"""Etapa 1: corpo do Sucateiro: barrigudo de braco grosso, perna curta e ombro caido de tanto puxar ferro."""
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
        k=max(.22*tronco,.45*braco,.6*suave(.12,.2,z)*suave(.9,.75,z)*(1-braco)); bar=suave(.90,.98,z)*suave(1.30,1.20,z)*suave(.03,-.05,y)
        k*=1-.85*bar; c=a+(a-b)*k
        # Barriga: cheia na frente, macia dos lados.
        u=abs(z-1.035)/(.215 if z>1.035 else .125); g=(1-u**2.4)**1.1 if u<1 else 0; c.y-=.108*g*suave(.21,.04,x)*suave(.03,-.06,y); c.x+=math.copysign(.030*g*suave(.05,.13,x)*suave(.24,.18,x),a.x); c.y+=.012*g*suave(.0,.06,y)
        # Trapezio alto, peito e costas largas.
        q=Vector((x,y,z)); s=1 if a.x>=0 else -1
        k=bola(q,(.075,.030,1.415),.095); c.z+=.010*k; c.y+=.004*k
        k=bola(q,(.095,-.125,1.27),.095); c.y-=.014*k; c.z-=.012*k
        k=bola(q,(.150,.055,1.24),.11); c.x+=.024*k*s; c.y+=.012*k
        k=bola(q,(.205,.0,1.335),.075); c.x+=.006*k*s; c.z-=.008*k
        v.co=c
E_=dict(quadril=(1.12,.98,1.12),cintura=(1.14,.95,1.14),peito=(1.16,.98,1.16),pescoco=(1.34,.80,1.30),cabeca=(1.18,1.13,1.18),clavicula=(1.10,1.16,1.10),braco=(1.30,.97,1.30),antebraco=(1.36,.98,1.36),mao=(1.40,1.22,1.40),coxa=(1.10,.90,1.10),canela=(1.12,.90,1.12),pe=(1.26,1.16,1.22))
monta(A_+"/corpo.blend",1.79,E_,{"coxa":-1.0,"braco":-4.0},None,musculo)
