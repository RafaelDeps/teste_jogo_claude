"""Panos da Maldita. uso: blender -b heroi.blend -P pano.py -- calca|regata|casaco|bota_L|bota_R"""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[A_,A_+"/../oficina"]
from tecido import *
from medidas import *
qual=sys.argv[sys.argv.index("--")+1]; TRONCO=("peito","cintura","quadril","pescoco")
J={b.name:(b.head_local.copy(),b.tail_local.copy()) for b in bpy.data.objects["esqueleto"].data.bones}
ZC=J["cintura"][0].z; ZP=J["pescoco"][0].z; P0,P1=J["antebraco.L"]; e=(P1-P0).normalized(); LA=(P1-P0).length; B0=J["braco.L"][0]
esp_=lambda c:Vector((abs(c.x),c.y,c.z)); ao=lambda c:(esp_(c)-P0).dot(e)/LA
def dobra(o,f):
    bm=bmesh.new(); bm.from_mesh(o.data); bm.normal_update()
    for v in bm.verts: v.co+=v.normal*f(v.co)
    bm.to_mesh(o.data); bm.free()
def fina(o,maior,vezes=1):
    bm=bmesh.new(); bm.from_mesh(o.data)
    for _ in range(vezes): bmesh.ops.subdivide_edges(bm,edges=[x for x in bm.edges if x.calc_length()>maior],cuts=1,use_grid_fill=True); bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>4])
    bm.to_mesh(o.data); bm.free()
if qual=="calca":
    # Jeans seco, com vinco no joelho e na virilha, e os rasgos ja cortados.
    o=recorte("calca",lambda c,d:d.startswith(("coxa","canela","quadril","cintura")) and .17<c.z<CINTO+.05 and abs(c.x)<.33,lambda c:.0075+.004*suave(.55,.30,c.z),alisa=5)
    def vinco(c):
        n=2*noise.noise(Vector((c.x*7,c.y*7,c.z*6)))
        return .0050*math.exp(-((c.z-.535)/.055)**2)*math.sin(c.z*105+c.x*12+n)+.0040*math.exp(-((c.z-.93)/.07)**2)*math.sin(c.z*48+abs(c.x)*70+n*1.5)+.0050*suave(.42,.28,c.z)*math.sin(c.z*88+c.y*14+n)
    dobra(o,vinco); pele_fora(o,.0045); recorta(o,lambda c:min(c.z-.20,CINTO+.022-c.z,rasgo(c)),3); pele_fora(o,.0040); acaba(o,"calca",0)
elif qual=="regata":
    o=recorte("regata",lambda c,d:(d in TRONCO or d.startswith(("clavicula","braco"))) and CINTO-.02<c.z<ZP+.03 and abs(c.x)<.19,.0055,alisa=5)
    def dentro(c):
        x=abs(c.x); frente=suave(.02,-.04,c.y); zn=1.372-.012*frente-.30*max(0,.045-x)*frente*.4; n=noise.noise(Vector((c.x*26,c.y*26,2)))
        r=[max(zn-c.z,.017-abs(x-.090)),.130+.050*suave(1.38,1.26,c.z)-x,c.z-(1.128+.22*c.x*frente+.016*n+.010*abs(noise.noise(Vector((c.x*70,c.y*70,0)))))]
        if c.y<0:
            for k in range(3):   # arranhao na barriga: nem a roupa dela saiu inteira
                a=Vector((-.092+.021*k,0,1.262-.004*k)); b=Vector((-.052+.021*k,0,1.196-.006*k)); p=Vector((c.x,0,c.z)); t=max(0,min(1,(p-a).dot(b-a)/(b-a).length_squared)); r.append((p-a.lerp(b,t)).length-.0052*math.sin(math.pi*(.08+.84*t)))
        return min(r)
    fina(o,.009); recorta(o,dentro,2); dobra(o,lambda c:.0024*math.exp(-((c.z-1.16)/.05)**2)*math.sin(c.z*90-abs(c.x)*50+3*noise.noise(c*8))); pele_fora(o,.0038); acaba(o,"regata",0)
elif qual=="casaco":
    # Um lado no ombro direito, o outro caiu ate o meio do braco esquerdo dela. A manga direita esta arregacada; a esquerda come a mao.
    fim=lambda c:.20 if c.x<0 else 1.02
    def aceita(c,d): return (d in TRONCO or d.startswith("clavicula")) and ZC-.05<c.z<ZP+.035 or (d.startswith(("braco","antebraco","mao")) and ao(c)<fim(c)+.12)
    def folga(c): q=esp_(c); na=suave(B0.x-.02,B0.x+.06,q.x); return .022+.012*na+.012*na*suave(.2,.95,ao(c))+.010*(1-na)*suave(1.35,1.15,c.z)
    o=recorte("casaco",aceita,folga,alisa=14); mod(o,'SMOOTH',factor=.5,iterations=14); pele_fora(o,.017)
    def dentro(c):
        x=c.x; r=[OMBRO(x)-c.z]
        if c.y<.0 and abs(x)<.17: r.append(max(abs(x)-(.070+.035*suave(ZC-.02,ZP-.05,c.z)),c.y+.03))
        if abs(x)>B0.x: r.append((fim(c)-ao(c))*LA)
        return min(r)
    recorta(o,dentro,6); pele_fora(o,.016); fina(o,.010)
    def vinco(c):
        q=esp_(c); t=(q-P0).dot(e); a=math.atan2(q.y-P0.y,q.x-P0.x); s=1 if c.x>0 else -1; n=2.2*noise.noise(Vector((c.x*6,c.y*6,c.z*5+s))); na=suave(B0.x-.01,B0.x+.05,q.x)
        h=.0085*na*math.exp(-(t/.08)**2)*math.sin(t*70+a*1.3+n)+(.0080*na*suave(.10,.24,t)*math.sin(t*52-a*1.2+n*1.4) if c.x>0 else .0080*na*suave(-.06,.02,t)*math.sin(t*95+n))
        return h+.0070*(1-na)*math.exp(-((c.z-ZC-.04)/.07)**2)*math.sin(c.z*60+c.x*16+n)
    dobra(o,vinco); mod(o,'SMOOTH',factor=.4,iterations=3); pele_fora(o,.013); acaba(o,"casaco",0)
elif qual.startswith("bota"):
    # Desparelhadas: a esquerda dela e um coturno alto; a direita, uma bota curta de cano mole.
    s=1 if qual.endswith("L") else -1; topo=.375 if s>0 else .235; o=recorte(qual,lambda c,d:c.x*s>0 and d.startswith(("canela","pe.")) and c.z<topo+.07,lambda c:.011+.008*suave(topo-.12,topo,c.z)*(1 if s>0 else 2.2)+.004*suave(.12,.02,c.z),alisa=9)
    bm=bmesh.new(); bm.from_mesh(o.data); bmesh.ops.holes_fill(bm,edges=[x for x in bm.edges if x.is_boundary],sides=0)
    for y0,y1 in((.10,-.03),(-.0,-.30)):
        pts=[bm.verts.new(v.co) for v in list(bm.verts) if y1<v.co.y<y0 and v.co.z<(.11 if y0>.05 else .085)]; bmesh.ops.convex_hull(bm,input=pts)
    bm.to_mesh(o.data); bm.free(); mod(o,'REMESH',mode='VOXEL',voxel_size=.0070); mod(o,'SMOOTH',factor=.5,iterations=12)
    mole=0 if s>0 else 1
    def vinco(c): n=2*noise.noise(c*8); return .0045*math.exp(-((c.z-.145)/.045)**2)*math.sin(c.z*105+c.y*18+n)+mole*.0070*math.exp(-((c.z-.19)/.04)**2)*math.sin(c.z*95+n*1.3)
    dobra(o,vinco)
    for v in o.data.vertices: v.co.z=max(v.co.z,.014)
    pele_fora(o,.005); recorta(o,lambda c:topo+.016*suave(.03,-.08,c.y)-c.z,5); pele_fora(o,.006); acaba(o,qual,2)
