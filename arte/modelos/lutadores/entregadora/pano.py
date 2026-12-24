"""Panos da Entregadora. uso: blender -b heroi.blend -P pano.py -- corta|short|meia|patim|joelheira"""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,A_+"/../oficina")
from tecido import *
qual=sys.argv[sys.argv.index("--")+1]; TRONCO=("peito","cintura","quadril","pescoco")
J={b.name:(b.head_local.copy(),b.tail_local.copy()) for b in bpy.data.objects["esqueleto"].data.bones}
print("ALTURAS",{n:tuple(round(x,3) for x in J[n][0]) for n in("quadril","cintura","peito","pescoco","braco.L","antebraco.L","mao.L","coxa.L","canela.L","pe.L")})
ZC=J["cintura"][0].z; ZP=J["pescoco"][0].z; K=J["canela.L"][0]; R0=corpo["roda"]
P0,P1=J["antebraco.L"]; e=(P1-P0).normalized(); LA=(P1-P0).length; esp_=lambda c:Vector((abs(c.x),c.y,c.z)); ao=lambda c:(esp_(c)-P0).dot(e)/LA
if qual=="corta":
    # Corta-vento largo e curto: sobra pano na manga e nas costas, elastico na barra e no punho.
    B0=J["braco.L"][0]
    o=recorte("corta",lambda c,d:(ao(c)<.93 if d.startswith(("braco","antebraco")) else (d in TRONCO or d.startswith("clavicula")) and ZC+.015<c.z<ZP+.045),lambda c:.016+.010*suave(B0.x-.02,B0.x+.06,abs(c.x)),alisa=10)
    # Dobro de malha, para a ruga sair no pano e nao na textura.
    bm=bmesh.new(); bm.from_mesh(o.data); bmesh.ops.subdivide_edges(bm,edges=[x for x in bm.edges if x.calc_length()>.011],cuts=1,use_grid_fill=True); bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>4]); bm.to_mesh(o.data); bm.free()
    colide(corpo,.004); simula(o,lambda c:1.0 if (c.z<ZC+.035 and abs(c.x)<.24) or ao(c)>.88 and abs(c.x)>P0.x or (c.z>ZP+.0 and abs(c.x)<.10) else 0,44,cresce=.17,dobra=.35,grav=.9,auto=False)
    pele_fora(o,.007)
    recorta(o,lambda c:min(1,max(abs(c.x)-(.012+.075*suave(ZP-.21,ZP+.03,c.z)),c.y+.02)) if c.y<0 and abs(c.x)<.12 else 1,5); pele_fora(o,.007); acaba(o,"corta",1)
elif qual=="short":
    o=recorte("short",lambda c,d:d.startswith(("coxa","quadril","cintura")) and .60<c.z<ZC+.03 and abs(c.x)<.36,.0055,alisa=5); mod(o,'SMOOTH',factor=.5,iterations=5); pele_fora(o,.005)
    recorta(o,lambda c:min(ZC-.015-c.z,c.z-.835-.018*math.sin(math.atan2(c.y,abs(c.x)-.12))),5); pele_fora(o,.005); acaba(o,"short",1)
elif qual=="meia":
    o=recorte("meia",lambda c,d:c.x>0 and d.startswith(("canela","coxa")) and .22<c.z<K.z+.02,.006,alisa=4); recorta(o,lambda c:min(c.z-.24,K.z-.055-c.z),4)
    bm=bmesh.new(); bm.from_mesh(o.data); bm.normal_update()
    for v in bm.verts: c=v.co; n=2*noise.noise(Vector((c.x*9,c.y*9,c.z*7))); v.co+=v.normal*(.0042*suave(.47,.41,c.z)*(1+math.sin(c.z*210+n*2.4)))
    bm.to_mesh(o.data); bm.free(); pele_fora(o,.005); acaba(o,"meia",1)
elif qual=="patim":
    # Bota de patins: casco liso em volta do pe, cano ate acima do tornozelo.
    o=recorte("patim",lambda c,d:c.x>0 and d.startswith(("canela","pe.")) and c.z<R0+.33,lambda c:.021+.004*suave(R0+.1,R0,c.z),alisa=9)
    bm=bmesh.new(); bm.from_mesh(o.data); bmesh.ops.holes_fill(bm,edges=[x for x in bm.edges if x.is_boundary],sides=0)
    for y0,y1 in((.06,-.06),(-.01,-.30)):
        pts=[bm.verts.new(v.co+Vector((0,0,.010*suave(.03,.06,v.co.z-R0)))) for v in list(bm.verts) if y1<v.co.y<y0 and v.co.z-R0<(.125 if y0>.03 else .10)]; bmesh.ops.convex_hull(bm,input=pts)
    bm.to_mesh(o.data); bm.free(); mod(o,'REMESH',mode='VOXEL',voxel_size=.0070); mod(o,'SMOOTH',factor=.5,iterations=14)
    for v in o.data.vertices:
        c=v.co; c.z=max(c.z,R0+.0015); f=suave(-.05,-.13,c.y); c.z+=.013*f*suave(.03,.07,c.z-R0)
    pele_fora(o,.006); recorta(o,lambda c:R0+.246+.030*suave(.0,.07,c.y)-c.z,5); pele_fora(o,.008); acaba(o,"patim",2)
elif qual=="joelheira":
    def folga(c): r=(c.z-K.z)/.095; return .010+.012*max(0,1-r*r)*suave(.05,-.06,c.y-K.y)+.004*max(0,1-r*r)
    o=recorte("joelheira",lambda c,d:c.x>0 and d.startswith(("coxa","canela")) and abs(c.z-K.z)<.16,folga,alisa=9); recorta(o,lambda c:min(K.z+.088-c.z,c.z-K.z+.082),5); pele_fora(o,.008); acaba(o,"joelheira",2)
