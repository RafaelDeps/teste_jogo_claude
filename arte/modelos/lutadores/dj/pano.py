"""Panos do DJ. uso: blender -b heroi.blend -P pano.py -- calca|jaqueta"""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,A_+"/../oficina")
from tecido import *
qual=sys.argv[sys.argv.index("--")+1]; TRONCO=("peito","cintura","quadril","pescoco")
J={b.name:(b.head_local.copy(),b.tail_local.copy()) for b in bpy.data.objects["esqueleto"].data.bones}
print("ALTURAS",{n:tuple(round(x,3) for x in J[n][0]) for n in("quadril","cintura","peito","pescoco","braco.L","antebraco.L","mao.L","coxa.L","canela.L","pe.L")})
ZC=J["cintura"][0].z; ZP=J["pescoco"][0].z; ZT=J["pe.L"][0].z
if qual=="calca":
    o=recorte("calca",lambda c,d:d.startswith(("coxa","canela","quadril","cintura")) and ZT+.045<c.z<ZC+.05 and abs(c.x)<.36,lambda c:.012+.020*suave(ZC,ZC-.2,c.z)+.016*suave(.66,.45,c.z)-.022*suave(ZT+.13,ZT+.06,c.z))
    colide(corpo,.004); simula(o,lambda c:1.0 if c.z>ZC+.01 or c.z<ZT+.085 else 0,56,cresce=.13,dobra=.5,grav=1.35); acaba(o,"calca",2)
elif qual=="jaqueta":
    # Gomos de puffer: aneis no tronco e ao longo da manga, cada um cheio de ar.
    P0,P1=J["antebraco.L"]; B0,B1=J["braco.L"]; e=(P1-P0).normalized(); eb=(B1-B0).normalized(); Lb=(B1-B0).length; La=(P1-P0).length
    esp_=lambda c:Vector((abs(c.x),c.y,c.z))
    def ao_longo(q):
        """Distancia desde o ombro, seguindo o braco."""
        t=(q-P0).dot(e); return Lb+t if t>0 else (q-B0).dot(eb)
    def aceita(c,d):
        q=esp_(c)
        if d.startswith(("braco","antebraco")): return ao_longo(q)<Lb+La*.80
        return (d in TRONCO or d.startswith("clavicula")) and ZC+.03<c.z<ZP+.03
    def folga(c):
        q=esp_(c); na=suave(B0.x-.02,B0.x+.05,q.x); return .024+.014*na
    o=recorte("jaqueta",aceita,folga,alisa=16); mod(o,'SMOOTH',factor=.5,iterations=10); pele_fora(o,.018)
    def dentro(c):
        x=c.x; r=[1.0]
        if c.y<.0 and abs(x)<.17: r.append(max(abs(x)-(.050+.040*suave(ZC+.05,ZP-.03,c.z)),c.y+.02))
        return min(r)
    recorta(o,dentro,5); pele_fora(o,.016)
    bm=bmesh.new(); bm.from_mesh(o.data)
    for _ in range(2): bmesh.ops.subdivide_edges(bm,edges=[x for x in bm.edges if x.calc_length()>.0075],cuts=1,use_grid_fill=True); bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>4])
    bm.normal_update(); G=.066
    for v in bm.verts:
        c=v.co; q=esp_(c); s=1 if c.x>0 else -1; na=suave(B0.x+.005,B0.x+.045,q.x+.25*(B0.z-q.z)*(q.z<B0.z))
        n=noise.noise(Vector((c.x*9,c.y*9,c.z*9+s))); f1=(c.z-ZC+.010*n)/G; f2=(ao_longo(q)+.008*n)/G; g=lambda f:abs(math.sin(math.pi*f))**.55
        a=math.atan2(c.y,c.x*s-.1); fr=noise.noise(Vector((c.x*42,c.y*42,c.z*20)))
        h=.030*((1-na)*g(f1)+na*g(f2)); cost=1-((1-na)*g(f1)+na*g(f2)); h+=.0050*fr*cost**.6*1.6; borda=1.0
        v.co+=v.normal*h
    bm.to_mesh(o.data); bm.free(); mod(o,'SMOOTH',factor=.4,iterations=3); pele_fora(o,.012); acaba(o,"jaqueta",1)
