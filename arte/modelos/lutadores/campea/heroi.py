"""Etapa 1: corpo da Campea: enorme, ombro de porta, coxa de quem levanta gente. Forte de verdade, com barriga de quem come."""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,A_+"/../oficina")
from corpo import *
def forca(c):
    """Quase todo dele no tronco e nos bracos; quadril e coxa continuam dela."""
    x,z=abs(c.x),c.z; w=.35+.20*suave(.75,.45,z)
    w+=(.50-w)*suave(.98,1.12,z); w+=(.72-w)*suave(1.14,1.30,z); w+=(1.0-w)*suave(.15,.22,x)*suave(.70,.9,z); w+=(.55-w)*suave(1.37,1.41,z)*suave(.10,.06,x)
    return w+(.12-w)*suave(1.40,1.46,z)
def massa(o):
    """Relevo dos musculos aumentado; trapezio alto; barriga cheia por cima do musculo."""
    me=o.data; bm=bmesh.new(); bm.from_mesh(me); ori=[v.co.copy() for v in bm.verts]
    for _ in range(40): bmesh.ops.smooth_vert(bm,verts=[v for v in bm.verts if v.co.z<1.40],factor=.5,use_axis_x=True,use_axis_y=True,use_axis_z=True)
    lis=[v.co.copy() for v in bm.verts]; bm.free()
    for v,a,b in zip(me.vertices,ori,lis):
        x,y,z=abs(a.x),a.y,a.z; s=1 if a.x>=0 else -1; braco=suave(.17,.22,x)*suave(.80,.92,z); perna=suave(.86,.72,z); costas=suave(1.05,1.15,z)*suave(1.40,1.34,z)*suave(0,.05,y)*suave(.2,.16,x)
        c=a+(a-b)*max(.85*braco,.55*perna,.6*costas)
        c.y-=.026*math.exp(-((z-1.03)/.085)**2)*suave(.15,.03,x)*suave(.02,-.06,y)      # barriga
        c.z+=.020*math.exp(-((x-.075)/.045)**2)*suave(1.33,1.40,z)*suave(1.47,1.42,z)      # trapezio
        v.co=c
E_=dict(quadril=(1.22,1,1.24),cintura=(1.30,1.0,1.26),peito=(1.30,1.02,1.22),pescoco=(1.42,.80,1.34),cabeca=(1.10,1.06,1.10),clavicula=(1.12,1.36,1.16),braco=(1.50,1.02,1.50),antebraco=(1.46,1.0,1.46),mao=(1.48,1.36,1.46),coxa=(1.32,1.04,1.32),canela=(1.28,1.02,1.28),pe=(1.24,1.14,1.24))
monta(A_+"/corpo.blend",2.04,E_,{"coxa":-3.4,"braco":-6.5},forca,massa)
