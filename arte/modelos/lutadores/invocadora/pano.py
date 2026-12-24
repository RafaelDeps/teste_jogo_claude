"""Panos da Invocadora. uso: blender -b heroi.blend -P pano.py -- calca|casaco"""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,A_+"/../oficina")
from tecido import *
qual=sys.argv[sys.argv.index("--")+1]; TRONCO=("peito","cintura","quadril","pescoco")
J={b.name:(b.head_local.copy(),b.tail_local.copy()) for b in bpy.data.objects["esqueleto"].data.bones}
print("ALTURAS",{n:tuple(round(x,3) for x in J[n][0]) for n in("quadril","cintura","peito","pescoco","braco.L","antebraco.L","mao.L","coxa.L","canela.L","pe.L")})
ZC=J["cintura"][0].z; ZP=J["pescoco"][0].z
if qual=="calca":
    o=recorte("calca",lambda c,d:d.startswith(("coxa","canela","quadril","cintura")) and .38<c.z<ZC+.09 and abs(c.x)<.33,lambda c:.008+.010*suave(ZC,ZC-.2,c.z)+.008*suave(.66,.50,c.z))
    colide(corpo,.004); simula(o,lambda c:1.0 if c.z>ZC+.05 or c.z<.43 else 0,46,cresce=.10,dobra=.6,grav=1.2); acaba(o,"calca",2)
elif qual=="casaco":
    # Tronco e mangas saem do corpo; da cintura para baixo o pano abre em sino. A frente fica aberta.
    P0,P1=J["antebraco.L"]; e=(P1-P0).normalized()
    def aceita(c,d): return (d in TRONCO or d.startswith(("clavicula","braco","antebraco"))) and c.z>ZC-.03 and (Vector((abs(c.x),c.y,c.z))-P0).dot(e)<(P1-P0).length*.93 and c.z<ZP+.035 or (d.startswith(("braco","antebraco")) and (Vector((abs(c.x),c.y,c.z))-P0).dot(e)<(P1-P0).length*.93)
    B0=J["braco.L"][0]
    def folga(c):
        q=Vector((abs(c.x),c.y,c.z)); na=suave(B0.x-.02,B0.x+.05,q.x); t=(q-P0).dot(e)/(P1-P0).length; return .020+.010*na+.012*na*suave(.0,.9,t)
    o=recorte("casaco",aceita,folga,alisa=12); mod(o,'SMOOTH',factor=.5,iterations=10); pele_fora(o,.013)
    def dentro(c):
        x=c.x; r=[1.0]
        if c.y<.0 and abs(x)<.16: r.append(max(abs(x-.012)-(.030+.105*suave(ZC-.02,ZP-.05,c.z)),c.y+.03))
        # gola: fecha atras, abre na frente
        r.append(ZP+.030+.02*suave(.0,.06,c.y)-c.z if abs(x)<.14 else 1)
        return min(r)
    recorta(o,dentro,5); pele_fora(o,.012)
    ar=arvore(corpo); bm=bmesh.new(); bm.from_mesh(o.data); bmesh.ops.subdivide_edges(bm,edges=[x for x in bm.edges if x.calc_length()>.011],cuts=1,use_grid_fill=True); bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>4]); bm.normal_update()
    # Dobras de couro grosso: poucas e largas, no cotovelo, na axila e na cintura.
    for v in bm.verts:
        c=v.co; q=Vector((abs(c.x),c.y,c.z)); s=1 if c.x>0 else -1; t=(q-P0).dot(e); a=math.atan2(q.y-P0.y,q.x-P0.x); n=2.2*noise.noise(Vector((c.x*6,c.y*6,c.z*5+s)))
        na=suave(B0.x-.01,B0.x+.05,q.x); h=.0075*na*math.exp(-(t/.075)**2)*math.sin(t*85+a*1.4+n)+.0065*na*suave(.10,.24,t)*math.sin(t*62-a*1.2+n*1.4)
        h+=.0070*(1-na)*math.exp(-((c.z-ZC-.04)/.05)**2)*math.sin(c.z*85+c.x*16+n); h+=.0055*(1-na)*suave(.10,.17,q.x)*suave(ZC+.1,ZC+.2,c.z)*math.sin((c.z-q.x*.9)*60+n)
        v.co+=v.normal*h
    bm.to_mesh(o.data); bm.free(); mod(o,'SMOOTH',factor=.4,iterations=3); pele_fora(o,.010); acaba(o,"casaco",1)
