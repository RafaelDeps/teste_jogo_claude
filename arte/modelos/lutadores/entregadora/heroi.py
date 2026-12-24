"""Etapa 1: corpo da Entregadora: miuda, magra, coxa e panturrilha de quem patina o dia inteiro. Ja nasce de pe em cima das rodas."""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,A_+"/../oficina")
from corpo import *
RODA=.088   # altura do chao ate a sola da bota
def forca(c):
    """Braco e ombro secos, com um pouco de musculo dele; perna dela."""
    x,z=abs(c.x),c.z; w=.12+.22*suave(.80,.45,z)
    w+=(.22-w)*suave(1.14,1.30,z); w+=(.42-w)*suave(.15,.22,x)*suave(.70,.9,z)
    return w+(.03-w)*suave(1.40,1.46,z)
def atleta(o):
    """Coxa e panturrilha marcadas, busto pequeno, ombro um pouco para a frente."""
    me=o.data; bm=bmesh.new(); bm.from_mesh(me); ori=[v.co.copy() for v in bm.verts]
    for _ in range(36): bmesh.ops.smooth_vert(bm,verts=[v for v in bm.verts if v.co.z<1.40],factor=.5,use_axis_x=True,use_axis_y=True,use_axis_z=True)
    lis=[v.co.copy() for v in bm.verts]; bm.free()
    for v,a,b in zip(me.vertices,ori,lis):
        x,z=abs(a.x),a.z; c=a+(a-b)*max(.62*suave(.88,.74,z),.45*suave(.17,.22,x)*suave(.80,.92,z))
        k=max(0,1-((x-.085)/.08)**2-((a.z-1.235)/.085)**2)*suave(-.04,-.09,a.y); c.y+=.013*k; c.y-=.008*suave(1.25,1.45,a.z); v.co=c
E_=dict(quadril=(1.0,1.0,1.02),cintura=(.94,1.02,.96),peito=(.96,1.0,.96),pescoco=(.92,1.04,.94),cabeca=(1.17,1.17,1.18),clavicula=(.96,1.08,.98),braco=(.98,1.04,.98),antebraco=(1.04,1.05,1.04),mao=(1.22,1.20,1.22),coxa=(1.10,1.16,1.12),canela=(1.10,1.18,1.12),pe=(1.10,1.10,1.10))
monta(A_+"/corpo.blend",1.75,E_,{"coxa":-1.6,"braco":-4},forca,atleta)
o=bpy.data.objects["corpo"]; T=Matrix.Translation((0,0,RODA)); o.data.transform(T); bpy.data.objects["esqueleto"].data.transform(T); q=list(o["cabeca"]); q[11]+=RODA; o["cabeca"]=q; o["roda"]=RODA
bpy.ops.wm.save_as_mainfile(filepath=A_+"/corpo.blend",compress=True)
