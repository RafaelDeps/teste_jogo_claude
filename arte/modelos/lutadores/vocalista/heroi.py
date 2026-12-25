"""Etapa 1: corpo do Vocalista: o mais alto do elenco, comprido e seco, ombro largo de cabide, mao enorme de segurar pedestal. O rosto de
verdade vem no cara.py: aqui ficam so dois olhos que marcam o lugar dele."""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,A_+"/../oficina")
from corpo import *
def musculo(o):
    """Musculo magro: aumenta o relevo que ja existe, afunda a barriga e abre as costelas."""
    me=o.data; bm=bmesh.new(); bm.from_mesh(me); bm.verts.ensure_lookup_table(); ori=[v.co.copy() for v in bm.verts]
    for _ in range(40): bmesh.ops.smooth_vert(bm,verts=[v for v in bm.verts if v.co.z<1.47],factor=.5,use_axis_x=True,use_axis_y=True,use_axis_z=True)
    lis=[v.co.copy() for v in bm.verts]; bm.free(); bola=lambda c,p,r:(lambda d:(1-d*d)**2 if d<1 else 0)((c-Vector(p)).length/r)
    for v,a,b in zip(me.vertices,ori,lis):
        x,y,z=abs(a.x),a.y,a.z; s=1 if a.x>=0 else -1; q=Vector((x,y,z)); tronco=suave(1.00,1.12,z)*suave(1.46,1.40,z); braco=suave(.17,.22,x)*suave(.88,.98,z); c=a+(a-b)*max(.70*tronco,.65*braco)
        c.y+=.016*math.exp(-((z-1.06)/.09)**2)*suave(.14,.02,x)*suave(.02,-.06,y); k=bola(q,(.085,-.12,1.20),.09); c.y-=.007*k
        v.co=c
E_=dict(quadril=(.94,1.04,.94),cintura=(.90,1.08,.90),peito=(1.05,1.05,1.0),pescoco=(1.02,1.10,1.02),cabeca=(1.10,1.10,1.10),clavicula=(1.08,1.20,1.04),braco=(1.04,1.10,1.04),antebraco=(1.12,1.10,1.12),mao=(1.34,1.28,1.32),coxa=(.98,1.18,.98),canela=(1.02,1.18,1.02),pe=(1.24,1.16,1.20))
monta(A_+"/corpo.blend",1.96,E_,{"coxa":-1.8,"braco":-4.0},None,musculo)
o=bpy.data.objects["corpo"]; q=o["cabeca"]; M=Matrix([q[i*4:i*4+4] for i in range(4)]); cores({"pele":"#c9b2c0","olho":"#ffffff"}); pinta(o,["pele"]); colore(o,lambda v:"#c9b2c0")
for s in(1,-1):
    b=bmesh.new(); bmesh.ops.create_uvsphere(b,u_segments=16,v_segments=12,radius=.0142); b.verts.index_update(); e=obj("olho",[v.co.copy() for v in b.verts],[[v.index for v in f.verts] for f in b.faces],"olho"); b.free(); e.data.transform(M@Matrix.Translation((s*.0342,-.1217,1.5738)))
print("OLHO",tuple(round(x,3) for x in M@Vector((0,-.1217,1.5738)))); bpy.ops.wm.save_as_mainfile(filepath=A_+"/heroi.blend",compress=True)
