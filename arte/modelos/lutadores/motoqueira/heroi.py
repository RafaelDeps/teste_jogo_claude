"""Etapa 1: corpo da Motoqueira: alta, ombro largo de quem segura guidao pesado, quadril cheio, coxa forte. O rosto de verdade vem no cara.py:
aqui ficam so dois olhos que marcam o lugar dele."""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,A_+"/../oficina")
from corpo import *
def forca(c):
    """Ombro e braco puxam para o lado dele; quadril e perna sao dela."""
    x,z=abs(c.x),c.z; w=.14+.10*suave(.75,.45,z)
    w+=(.40-w)*suave(1.12,1.30,z); w+=(.74-w)*suave(.15,.22,x)*suave(.70,.9,z); w+=(.28-w)*suave(1.37,1.41,z)*suave(.10,.06,x)
    return w+(.06-w)*suave(1.40,1.46,z)
E_=dict(quadril=(1.14,1.0,1.12),cintura=(1.08,1.0,1.08),peito=(1.13,1.01,1.08),pescoco=(1.08,.94,1.10),cabeca=(1.12,1.12,1.13),clavicula=(1.05,1.18,1.06),braco=(1.22,1.03,1.22),antebraco=(1.22,1.02,1.22),mao=(1.32,1.26,1.30),coxa=(1.18,1.10,1.18),canela=(1.14,1.10,1.18),pe=(1.18,1.12,1.18))
monta(A_+"/corpo.blend",1.90,E_,{"coxa":-2.4,"braco":-5.5},forca)
o=bpy.data.objects["corpo"]; q=o["cabeca"]; M=Matrix([q[i*4:i*4+4] for i in range(4)]); cores({"pele":"#9a5f42","olho":"#ffffff"}); pinta(o,["pele"]); colore(o,lambda v:"#9a5f42")
for s in(1,-1):
    b=bmesh.new(); bmesh.ops.create_uvsphere(b,u_segments=16,v_segments=12,radius=.0142); b.verts.index_update(); e=obj("olho",[v.co.copy() for v in b.verts],[[v.index for v in f.verts] for f in b.faces],"olho"); b.free(); e.data.transform(M@Matrix.Translation((s*.0342,-.1217,1.5270)))
print("OLHO",tuple(round(x,3) for x in M@Vector((0,-.1217,1.5270)))); bpy.ops.wm.save_as_mainfile(filepath=A_+"/heroi.blend",compress=True)
