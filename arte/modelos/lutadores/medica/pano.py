"""Panos da Medica. uso: blender -b heroi.blend -P pano.py -- calca|jaleco|luva|bota"""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,A_+"/../oficina")
from tecido import *
qual=sys.argv[sys.argv.index("--")+1]; TRONCO=("peito","cintura","quadril","pescoco")
J={b.name:(b.head_local.copy(),b.tail_local.copy()) for b in bpy.data.objects["esqueleto"].data.bones}
ZC=J["cintura"][0].z; ZP=J["pescoco"][0].z; P0,P1=J["antebraco.L"]; e=(P1-P0).normalized(); LA=(P1-P0).length; B0=J["braco.L"][0]
esp_=lambda c:Vector((abs(c.x),c.y,c.z)); ao=lambda c:(esp_(c)-P0).dot(e)/LA
if qual=="calca":
    o=recorte("calca",lambda c,d:d.startswith(("coxa","canela","quadril","cintura")) and .28<c.z<ZC+.09 and abs(c.x)<.33,lambda c:.007+.008*suave(ZC,ZC-.2,c.z)+.006*suave(.60,.45,c.z))
    colide(corpo,.004); simula(o,lambda c:1.0 if c.z>ZC+.05 or c.z<.34 else 0,46,cresce=.09,dobra=.6,grav=1.2); acaba(o,"calca",2)
elif qual=="jaleco":
    # Tronco e manga ate o cotovelo; da cintura para baixo a aba e outra peca. A frente fica aberta.
    TM=.16
    def aceita(c,d): return (d in TRONCO or d.startswith("clavicula")) and ZC-.03<c.z<ZP+.035 or (d.startswith(("braco","antebraco")) and ao(c)<TM+.12)
    def folga(c): q=esp_(c); return .015+.012*suave(B0.x-.02,B0.x+.06,q.x)
    o=recorte("jaleco",aceita,folga,alisa=12); mod(o,'SMOOTH',factor=.5,iterations=10); pele_fora(o,.011)
    def dentro(c):
        x=c.x; r=[1.0]
        if c.y<.0 and abs(x)<.16: r.append(max(abs(x)-(.036+.070*suave(ZC-.02,ZP-.05,c.z)),c.y+.03))
        if abs(x)<.14: r.append(ZP+.022+.02*suave(.0,.06,c.y)-c.z)
        if abs(x)>B0.x: r.append((TM-ao(c))*LA)
        return min(r)
    recorta(o,dentro,5); pele_fora(o,.011)
    bm=bmesh.new(); bm.from_mesh(o.data); bmesh.ops.subdivide_edges(bm,edges=[x for x in bm.edges if x.calc_length()>.011],cuts=1,use_grid_fill=True); bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>4]); bm.normal_update()
    # Algodao engomado: vincos secos no cotovelo, na axila e acima do cinto.
    for v in bm.verts:
        c=v.co; q=esp_(c); s=1 if c.x>0 else -1; t=(q-P0).dot(e); a=math.atan2(q.y-P0.y,q.x-P0.x); n=2.2*noise.noise(Vector((c.x*7,c.y*7,c.z*6+s)))
        na=suave(B0.x-.01,B0.x+.05,q.x); vinco=lambda f:1-2*abs(math.sin(f))**.8
        h=.0060*na*math.exp(-((t+.02)/.07)**2)*vinco(t*48+a*1.2+n)+.0050*na*suave(-.06,-.16,t)*vinco(t*30-a*1.2+n*1.4)
        h+=.0055*(1-na)*math.exp(-((c.z-ZC-.05)/.05)**2)*vinco(c.z*48+c.x*14+n)+.0045*(1-na)*suave(.08,.15,q.x)*suave(ZC+.1,ZC+.2,c.z)*vinco((c.z-q.x*.9)*34+n)
        v.co+=v.normal*h
    bm.to_mesh(o.data); bm.free(); mod(o,'SMOOTH',factor=.4,iterations=3); pele_fora(o,.009); acaba(o,"jaleco",1)
elif qual=="luva":
    # Borracha grossa ate quase o cotovelo, com a boca larga.
    o=recorte("luva",lambda c,d:c.x>0 and (d.startswith("mao") or (d.startswith("antebraco") and ao(c)>.30)),lambda c:.0030+.0040*suave(1.0,.75,ao(c))+.007*suave(.50,.36,ao(c)),alisa=2)
    recorta(o,lambda c:(ao(c)-.36-.03*math.sin(math.atan2(c.y-P0.y,c.x-P0.x)*2))*LA,5); pele_fora(o,.0028)
    bm=bmesh.new(); bm.from_mesh(o.data); bm.normal_update()
    for v in bm.verts: c=v.co; t=ao(c); n=2*noise.noise(c*9); v.co+=v.normal*(.0032*math.exp(-((t-.92)/.10)**2)*(1+math.sin(t*95+n))+.0016*suave(.8,.6,t)*math.sin(t*40+n*2))
    bm.to_mesh(o.data); bm.free(); pele_fora(o,.0026); acaba(o,"luva",1)
elif qual=="bota":
    o=recorte("bota",lambda c,d:c.x>0 and d.startswith(("canela","pe.")) and c.z<.45,lambda c:.013+.012*suave(.28,.42,c.z)+.004*suave(.12,.02,c.z),alisa=9)
    bm=bmesh.new(); bm.from_mesh(o.data); bmesh.ops.holes_fill(bm,edges=[x for x in bm.edges if x.is_boundary],sides=0)
    for y0,y1 in((.10,-.03),(-.0,-.30)):
        pts=[bm.verts.new(v.co) for v in list(bm.verts) if y1<v.co.y<y0 and v.co.z<(.11 if y0>.05 else .085)]; bmesh.ops.convex_hull(bm,input=pts)
    bm.to_mesh(o.data); bm.free(); mod(o,'REMESH',mode='VOXEL',voxel_size=.0070); mod(o,'SMOOTH',factor=.5,iterations=12)
    bm=bmesh.new(); bm.from_mesh(o.data); bm.normal_update()
    for v in bm.verts: c=v.co; n=2*noise.noise(c*8); v.co+=v.normal*.0045*math.exp(-((c.z-.15)/.05)**2)*math.sin(c.z*105+c.y*18+n); v.co.z=max(v.co.z,.014)
    bm.to_mesh(o.data); bm.free(); pele_fora(o,.005); recorta(o,lambda c:.385+.020*suave(.03,-.08,c.y)-c.z,5); pele_fora(o,.006); acaba(o,"bota",2)
