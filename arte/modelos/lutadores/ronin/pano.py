"""Panos do Ronin. uso: blender -b heroi.blend -P pano.py -- hakama|quimono"""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,A_+"/../oficina")
from tecido import *
qual=sys.argv[sys.argv.index("--")+1]; TRONCO=("peito","cintura","quadril","pescoco")
J={b.name:(b.head_local.copy(),b.tail_local.copy()) for b in bpy.data.objects["esqueleto"].data.bones}
ZC=J["cintura"][0].z; ZP=J["pescoco"][0].z; H0,K0=J["coxa.L"]; F0=J["canela.L"][1]; BARRA=.235
def eixo(z):
    """Meio da perna esquerda naquela altura."""
    t=(H0.z-z)/(H0.z-K0.z); return H0.lerp(K0,max(0,t)) if t<1 else K0.lerp(F0,(K0.z-z)/(K0.z-F0.z))
if qual=="hakama":
    # Calca larga de espadachim: pregas fundas na frente e atras, aberta em sino ate a canela.
    o=recorte("hakama",lambda c,d:d.startswith(("coxa","canela","quadril","cintura")) and .16<c.z<ZC+.07 and abs(c.x)<.36,.010,alisa=14)
    recorta(o,lambda c:min(ZC+.05-c.z,c.z-BARRA+.012*math.sin(c.x*31+c.y*17)+.010*noise.noise(c*22)),4)
    bm=bmesh.new(); bm.from_mesh(o.data)
    for _ in range(3): bmesh.ops.subdivide_edges(bm,edges=[x for x in bm.edges if x.calc_length()>.0105],cuts=1,use_grid_fill=True); bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>4])
    ab=lambda z:.012+.040*suave(ZC-.02,.72,z)+.095*suave(.85,BARRA,z)
    for v in bm.verts:
        c=v.co; s=1 if c.x>0 else -1; q=suave(.80,.93,c.z)                     # em cima: em volta do quadril; embaixo: em volta de cada perna
        m=eixo(min(c.z,.93)); A=Vector((c.x-s*m.x,c.y-m.y-.004,0)); B=Vector((c.x,c.y+.005,0)); a=math.atan2(A.x*s,-A.y); g=math.atan2(B.x*s,-B.y)
        n=noise.noise(Vector((c.x*5+s*3,c.y*5,c.z*3))); pr=lambda u:(2*abs((u/math.pi*5.5+.10*n)%1-.5))**.7
        cai=suave(ZC,.86,c.z); p=pr(g if q>.5 else a); k=(ab(c.z)+(.030*suave(1.02,.45,c.z)+.006)*(p-.45)*cai)
        dA=A.normalized() if A.length>1e-4 else Vector(); dB=B.normalized() if B.length>1e-4 else Vector(); d=(dA*(1-q)+dB*q)
        # Do lado de dentro as duas pernas quase se encostam.
        dent=suave(0,-.8,A.normalized().x*s)*(1-q); k*=1-.62*dent; c+=d*k; c.y*=1+.10*suave(.9,.4,c.z)
        if c.z<.86: c.x=s*max(.006,abs(c.x))
    bm.to_mesh(o.data); bm.free(); mod(o,'SMOOTH',factor=.5,iterations=5); pele_fora(o,.006); colide(corpo,.006)
    simula(o,lambda c:1.0 if c.z>.93 else .06 if c.z>BARRA+.1 else 0,30,cresce=.03,massa=.45,dobra=2.2,grav=1.1,auto=False); pele_fora(o,.006); acaba(o,"hakama",3)
elif qual=="quimono":
    P0,P1=J["antebraco.L"]; B0,B1=J["braco.L"]; e=(P1-P0).normalized(); eb=(B1-B0).normalized(); Lb=(B1-B0).length
    esp_=lambda c:Vector((abs(c.x),c.y,c.z)); ao=lambda q:Lb+(q-P0).dot(e) if (q-P0).dot(e)>0 else (q-B0).dot(eb); FIM=Lb*1.10
    def aceita(c,d):
        if d.startswith(("braco","antebraco")): return ao(esp_(c))<FIM+.05
        return (d in TRONCO or d.startswith("clavicula")) and ZC-.04<c.z<ZP+.035
    def folga(c):
        q=esp_(c); na=suave(B0.x-.03,B0.x+.06,q.x); return .013+.016*na+.012*suave(ZC+.2,ZC+.05,c.z)*(1-na)
    o=recorte("quimono",aceita,folga,alisa=14); mod(o,'SMOOTH',factor=.5,iterations=10); pele_fora(o,.011)
    ZA=ZC+.155      # onde as golas se cruzam
    def dentro(c):
        q=esp_(c); r=[1.0]
        if c.y<.005 and abs(c.x)<.17: r.append(max(abs(c.x-.012)-(-.004+.30*max(0,c.z-ZA)+.012*suave(ZP-.12,ZP,c.z)),c.y+.03))
        if c.z>ZP-.045 and abs(c.x)<.15: r.append(math.hypot(c.x,(c.y-.004)*.92)-.084)
        if q.x>.20: r.append(FIM+.010*math.sin(math.atan2(c.y,c.z-P0.z)*3)-ao(q))
        r.append(c.z-ZC+.005); return min(r)
    recorta(o,dentro,5); pele_fora(o,.010)
    bm=bmesh.new(); bm.from_mesh(o.data)
    for _ in range(2): bmesh.ops.subdivide_edges(bm,edges=[x for x in bm.edges if x.calc_length()>.0095],cuts=1,use_grid_fill=True); bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>4])
    # Manga larga: o pano sobra embaixo do braco e abre na boca.
    for v in bm.verts:
        c=v.co; q=esp_(c); s=1 if c.x>0 else -1; t=ao(q)
        if q.x<B0.x-.01: continue
        c0=B0+eb*t if t<Lb else P0+e*(t-Lb); r=q-c0; r-=eb*r.dot(eb); R=r.length
        if R<1e-4: continue
        u=r/R; na=suave(.03,.24,t); baixo=suave(-.3,.9,-u.z+.35*(-u.x)); a=math.atan2(u.y,u.z)
        k=(.014+.070*baixo)*na+.007*na*math.sin(a*4+2*noise.noise(q*6)); c+=Vector((u.x*s,u.y,u.z))*k; c.z-=.020*baixo*na
    bm.to_mesh(o.data); bm.free(); mod(o,'SMOOTH',factor=.5,iterations=4); pele_fora(o,.009)
    bm=bmesh.new(); bm.from_mesh(o.data); bm.normal_update()
    for v in bm.verts:
        c=v.co; q=esp_(c); s=1 if c.x>0 else -1; na=suave(B0.x-.01,B0.x+.05,q.x); n=2.2*noise.noise(Vector((c.x*6,c.y*6,c.z*5+s))); fr=suave(.0,-.05,c.y)
        # Pregas em leque: descem do ombro para o no da faixa; atras, soltas por cima da cintura.
        h=(1-na)*(.0062*suave(ZC+.36,ZC+.12,c.z)*math.sin(c.x*s*70+(c.z-ZC)*26*fr+n)+.0055*math.exp(-((c.z-ZC-.045)/.045)**2)*math.sin(c.z*80+c.x*20+n))
        h+=.0060*suave(.13,.19,q.x)*(1-suave(.20,.26,q.x))*math.sin((c.z-q.x*1.1)*62+n); h+=.0050*na*math.sin(ao(q)*58+n*1.4+c.y*20); v.co+=v.normal*h
    bm.to_mesh(o.data); bm.free(); mod(o,'SMOOTH',factor=.4,iterations=3); pele_fora(o,.008); acaba(o,"quimono",1)
