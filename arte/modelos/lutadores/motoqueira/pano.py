"""Panos da Motoqueira. uso: blender -b heroi.blend -P pano.py -- calca|regata|jaqueta|perneira|bota"""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[A_,A_+"/../oficina"]
from tecido import *
from medidas import *
qual=sys.argv[sys.argv.index("--")+1]; TRONCO=("peito","cintura","quadril","pescoco")
J={b.name:(b.head_local.copy(),b.tail_local.copy()) for b in bpy.data.objects["esqueleto"].data.bones}
ZP=J["pescoco"][0].z; P0,P1=J["antebraco.L"]; e=(P1-P0).normalized(); LA=(P1-P0).length; B0=J["braco.L"][0]; K0,K1=J["canela.L"]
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
    o=recorte("calca",lambda c,d:d.startswith(("coxa","canela","quadril","cintura")) and .19<c.z<CINTO+.07 and abs(c.x)<.36,lambda c:.009+.005*suave(.60,.32,c.z),alisa=6)
    def vinco(c):
        n=2*noise.noise(Vector((c.x*7,c.y*7,c.z*6)))
        return .0055*math.exp(-((c.z-.58)/.06)**2)*math.sin(c.z*95+c.x*12+n)+.0045*math.exp(-((c.z-1.02)/.07)**2)*math.sin(c.z*48+abs(c.x)*65+n*1.5)+.0050*suave(.46,.30,c.z)*math.sin(c.z*80+c.y*14+n)
    dobra(o,vinco); pele_fora(o,.0055); recorta(o,lambda c:min(c.z-.24,CINTO+.030-c.z),3); pele_fora(o,.0050); acaba(o,"calca",0)
elif qual=="perneira":
    # Couro por cima do jeans: cobre a frente e o lado de fora da perna, aberto atras e na virilha.
    def fora(c):
        s=1 if c.x>0 else -1; z=c.z; t=max(0,min(1,(z-K0.z)/(J["coxa.L"][0].z-K0.z))) if z>K0.z else 0; ex=J["coxa.L"][1].lerp(J["coxa.L"][0],t) if z>K0.z else K0.lerp(K1,(K0.z-z)/(K0.z-K1.z)); return math.degrees(math.atan2((c.x*s-ex.x),-(c.y-ex.y)))
    o=recorte("perneira",lambda c,d:d.startswith(("coxa","canela","quadril")) and .20<c.z<CINTO+.02 and abs(c.x)>.012,lambda c:.019+.010*suave(.75,.40,c.z)+.020*suave(.42,.30,c.z),alisa=10); mod(o,'SMOOTH',factor=.5,iterations=8); pele_fora(o,.017)
    def dentro(c):
        a=fora(c); alto=suave(.88,1.05,c.z); r=[(a+38+30*(1-alto)-70*alto*0)*.0022,(128-10*alto-a)*.0022,c.z-(.265+.01*math.sin(c.y*20)),CINTO-.018-c.z]
        r.append(abs(c.x)-(.022+.062*suave(.93,1.13,c.z))*suave(.80,.93,c.z))
        return min(r)
    recorta(o,dentro,6); fina(o,.011)
    dobra(o,lambda c:.0045*math.exp(-((c.z-.58)/.07)**2)*math.sin(c.z*80+2*noise.noise(c*7))+.0035*suave(.45,.3,c.z)*math.sin(c.z*70+2*noise.noise(c*6))); pele_fora(o,.015)
    # Metade direita do corpo sai junto: recorta so guarda a maior ilha, entao espelha.
    s=1 if sum(v.co.x for v in o.data.vertices)>0 else -1; bm=bmesh.new(); bm.from_mesh(o.data); bmesh.ops.delete(bm,geom=[v for v in bm.verts if v.co.x*s<0],context='VERTS'); bm.to_mesh(o.data); bm.free()
    c=o.copy(); c.data=o.data.copy(); sc.collection.objects.link(c); c.data.transform(Matrix.Scale(-1,4,(1,0,0))); c.data.flip_normals(); ativo(o); c.select_set(True); bpy.ops.object.join(); acaba(o,"perneira",0)
elif qual=="regata":
    o=recorte("regata",lambda c,d:(d in TRONCO or d.startswith(("clavicula","braco","coxa"))) and CINTO-.03<c.z<ZP+.03 and abs(c.x)<.23,.006,alisa=6)
    def dentro(c):
        x=abs(c.x); f=suave(.02,-.04,c.y); return min(1.500-.030*f+.25*max(0,x-.07)-c.z,.150+.05*suave(1.50,1.38,c.z)-x,c.z-(CINTO-.008))
    recorta(o,dentro,3); dobra(o,lambda c:.0022*math.exp(-((c.z-1.24)/.06)**2)*math.sin(c.z*80-abs(c.x)*45+3*noise.noise(c*8))); pele_fora(o,.0045); acaba(o,"regata",0)
elif qual=="jaqueta":
    def aceita(c,d): return (d in TRONCO or d.startswith("clavicula")) and 1.15<c.z<ZP+.055 or (d.startswith(("braco","antebraco")) and ao(c)<1.0)
    def folga(c): q=esp_(c); na=suave(B0.x-.02,B0.x+.06,q.x); return .017+.010*na+.007*na*math.exp(-((ao(c)+.35)/.5)**2)+.006*(1-na)*suave(1.45,1.22,c.z)
    o=recorte("jaqueta",aceita,folga,alisa=12); mod(o,'SMOOTH',factor=.5,iterations=12); pele_fora(o,.015)
    def dentro(c):
        x=abs(c.x); r=[(ZP+.030-.42*max(0,x-.075)-.010*suave(0,-.06,c.y))-c.z if x<.14 else 1,c.z-BARRA(c)]
        if c.y<.0 and x<.17: r.append(max(x-(.050+.040*suave(1.20,1.36,c.z)+.012*suave(1.45,1.58,c.z)),c.y+.03))
        if x>B0.x: r[1]=1; r.append((.30-ao(c))*LA)
        return min(r)
    recorta(o,dentro,6); pele_fora(o,.014); fina(o,.009,2)
    def vinco(c):
        q=esp_(c); t=(q-P0).dot(e); a=math.atan2(q.y-P0.y,q.x-P0.x); s=1 if c.x>0 else -1; n=2.2*noise.noise(Vector((c.x*6,c.y*6,c.z*5+s))); na=suave(B0.x-.01,B0.x+.05,q.x)
        return .0080*na*math.exp(-(t/.075)**2)*math.sin(t*72+a*1.3+n)+.0045*na*suave(.12,.22,t)*math.sin(t*60-a+n)+.0055*(1-na)*math.exp(-((c.z-1.27)/.06)**2)*math.sin(c.z*62+c.x*14+n)
    dobra(o,vinco); mod(o,'SMOOTH',factor=.4,iterations=3); pele_fora(o,.012); acaba(o,"jaqueta",0)
elif qual=="bota":
    # Bota pesada de cano medio, bico redondo.
    topo=.335; o=recorte("bota",lambda c,d:c.x>0 and d.startswith(("canela","pe.")) and c.z<topo+.07,lambda c:.016+.012*suave(topo-.14,topo,c.z)+.005*suave(.13,.02,c.z),alisa=9)
    bm=bmesh.new(); bm.from_mesh(o.data); bmesh.ops.holes_fill(bm,edges=[x for x in bm.edges if x.is_boundary],sides=0)
    for y0,y1 in((.12,-.03),(-.0,-.33)):
        pts=[bm.verts.new(v.co+Vector((0,0,.012*suave(.03,.06,v.co.z)))) for v in list(bm.verts) if y1<v.co.y<y0 and v.co.z<(.125 if y0>.05 else .098)]; bmesh.ops.convex_hull(bm,input=pts)
    bm.to_mesh(o.data); bm.free(); mod(o,'REMESH',mode='VOXEL',voxel_size=.0070); mod(o,'SMOOTH',factor=.5,iterations=12)
    dobra(o,lambda c:.0050*math.exp(-((c.z-.165)/.05)**2)*math.sin(c.z*95+c.y*18+2*noise.noise(c*8)))
    for v in o.data.vertices: v.co.z=max(v.co.z,.020)
    pele_fora(o,.007); recorta(o,lambda c:topo+.018*suave(.05,-.08,c.y)-c.z,5); pele_fora(o,.008); acaba(o,"bota",2)
