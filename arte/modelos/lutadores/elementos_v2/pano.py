"""Panos do Elementos. uso: blender -b heroi.blend -P pano.py -- calca|manto|saia"""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,A_+"/../oficina")
from tecido import *
qual=sys.argv[sys.argv.index("--")+1]; TRONCO=("peito","cintura","quadril","pescoco"); OB,PB=Vector((.228,.015,1.483)),Vector((.343,.010,1.224)); EB=(PB-OB).normalized()
def beira(z): return .062+(z-1.575)*(.292/.41)     # x da borda diagonal naquela altura
if qual=="calca":
    def folga(c): return .010+.016*suave(1.08,.88,c.z)+.022*suave(.70,.52,c.z)
    o=recorte("calca",lambda c,d:d.startswith(("coxa","canela","quadril","cintura")) and .375<c.z<1.165 and abs(c.x)<.33,folga)
    colide(corpo,.004); simula(o,lambda c:1.0 if c.z>1.125 or c.z<.405 else 0,60,cresce=.13,dobra=.5,grav=1.35); acaba(o,"calca",2)
elif qual=="manto":
    def aceita(c,d):
        if d in TRONCO or d.startswith("clavicula") or d.startswith("coxa"): return 1.05<c.z<1.72 and (c.x>beira(c.z)-.05 or c.z<1.24)
        return d in("braco.L",) and (c-OB).dot(EB)<.20
    o=recorte("manto",aceita,lambda c:.010+.010*suave(.02,.14,(c-OB).dot(EB))*suave(.2,.26,c.x),alisa=14)
    def dentro(c):
        t=(c-OB).dot(EB); tronco=.218+max(0,1.36-c.z)*.25-c.x; manga=.150+.010*math.sin(c.y*46)-t if c.z>1.20 else -1
        return min(c.z-1.095,max(tronco,manga),(c.x-beira(c.z))*.8 if c.x<.24 else 1)
    mod(o,'SMOOTH',factor=.5,iterations=8); pele_fora(o,.010); recorta(o,dentro,4)
    # O pano cai reto do peito para a barriga, em vez de entrar embaixo do peito.
    ar=arvore(corpo); X=[-.24+.01*i for i in range(49)]; Z=[1.09+.01*i for i in range(47)]; G=[]
    for x in X:
        y=[]
        for z in Z: h=ar.ray_cast(Vector((x,-.6,z)),Vector((0,1,0)),.62)[0]; y.append(h.y if h else 0)
        H=[]
        for i in range(len(Z)):
            while len(H)>1 and (y[H[-1]]-y[H[-2]])*(i-H[-2])>=(y[i]-y[H[-2]])*(H[-1]-H[-2]): H.pop()
            H.append(i)
        G.append([min(y[a]+(y[b]-y[a])*(i-a)/(b-a) for a,b in zip(H,H[1:]) if a<=i<=b) for i in range(len(Z))])
    for _ in range(3): G=[[(G[max(0,i-1)][j]+2*G[i][j]+G[min(48,i+1)][j])/4 for j in range(len(Z))] for i in range(49)]
    for v in o.data.vertices:
        c=v.co; k=suave(-.02,-.07,c.y)*suave(.225,.17,c.x)
        if k<=0: continue
        a=max(0,min(47.99,(c.x+.24)/.01)); b=max(0,min(45.99,(c.z-1.09)/.01)); i,j=int(a),int(b); u,w=a-i,b-j; g=(G[i][j]*(1-u)+G[i+1][j]*u)*(1-w)+(G[i][j+1]*(1-u)+G[i+1][j+1]*u)*w; c.y+=(min(c.y,g-.011)-c.y)*k*.85
    mod(o,'SMOOTH',factor=.5,iterations=6); pele_fora(o,.008)
    # Pregas: abrem em leque do ombro ate a cintura, macias e tortas.
    ar=arvore(corpo); bm=bmesh.new(); bm.from_mesh(o.data); bmesh.ops.subdivide_edges(bm,edges=[e for e in bm.edges if e.calc_length()>.009],cuts=1,use_grid_fill=True); bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>4]); bm.normal_update()
    def dobra_(x0,z0,x1,z1,sag,A,w): return ([(c.x,c.y) for c in curva([Vector((x0,z0,0)),Vector(((x0+x1)/2+sag,(z0+z1)/2-abs(sag)*.6,0)),Vector((x1,z1,0))],18)],A,w)
    # Cada prega e desenhada: (de, ate, barriga da curva, altura, largura).
    FRENTE=[dobra_(.075,1.560,-.150,1.150,-.020,.0100,.0115),dobra_(.100,1.565,-.095,1.120,-.024,.0135,.0135),dobra_(.128,1.560,-.030,1.110,-.022,.0150,.0150),dobra_(.155,1.545,.040,1.110,-.012,.0140,.0145),dobra_(.178,1.500,.098,1.110,-.004,.0125,.0140),dobra_(.196,1.420,.150,1.110,.004,.0100,.0130),dobra_(.060,1.480,-.185,1.175,-.012,.0060,.0090),dobra_(.02,1.300,-.120,1.105,-.006,.0070,.0090),dobra_(.110,1.330,.070,1.105,.0,.0070,.0090)]
    TRAS=[dobra_(.120,1.575,.185,1.140,.012,.0075,.0140),dobra_(.150,1.560,.205,1.180,.010,.0070,.0130),dobra_(.075,1.590,.155,1.500,.010,.0060,.0120),dobra_(-.150,1.235,.02,1.120,-.004,.0050,.0110)]
    for v in bm.verts:
        c=v.co; q=(c-OB).dot(EB); h=0
        if c.x<.235:
            p=Vector((c.x,c.z))
            for L,A,w in(TRAS if c.y>.02 else FRENTE):
                m=(9,0,0)
                for k,(a,b) in enumerate(zip(L,L[1:])):
                    a,b=Vector(a),Vector(b); e=b-a; u=max(0,min(1,(p-a).dot(e)/e.length_squared)); d=p-(a+e*u); D=d.length
                    if D<m[0]: m=(D,(k+u)/(len(L)-1),1 if e.x*d.y-e.y*d.x>0 else -1)
                d=m[0]*m[2]/w; h+=A*suave(0,.16,m[1])*suave(1.0,.93,m[1])*(math.exp(-d*d*(1.6 if d>0 else .7))-.42*math.exp(-(d-1.9)**2*.8))
        k2=suave(.235,.27,c.x)*.0055; v.co+=v.normal*(h*suave(.235,.205,c.x)+k2*math.sin(math.atan2(c.y-.012,(c-OB).cross(EB).y)*5+4*noise.noise(c*4))*suave(.0,.12,q))
    bm.to_mesh(o.data); bm.free(); mod(o,'SMOOTH',factor=.5,iterations=4); pele_fora(o,.007); acaba(o,"manto",6)
elif qual=="saia":
    # Saia rasgada: comprida na frente esquerda, curta atras, aberta na coxa direita.
    nt,nv=150,46; vs=[];fs=[]; a0,a1=math.radians(-38),math.radians(288); cy=-.012
    ok={v.index for v in corpo.data.vertices if not dono[v.index].startswith(('braco','antebraco','mao','clavicula'))}; ar=BVHTree.FromPolygons([v.co.copy() for v in corpo.data.vertices],[tuple(p.vertices) for p in corpo.data.polygons if all(i in ok for i in p.vertices)])
    for col in range(nt+1):
        t=col/nt; th=a0+(a1-a0)*t; g=math.degrees(th); d=Vector((math.sin(th),-math.cos(th),0)); den=.5+.5*math.sin(col*.61+2.2*math.sin(col*.17)); rasg=.030*(den**2.2)+.020*noise.noise(Vector((col*.11,3,0)))
        fim=.800+.030*math.cos(th-math.radians(40))*-1+.10*suave(40,170,g)+.05*suave(170,288,g)-rasg*1.4+.13*suave(-28,-38,g)+.06*suave(276,288,g)
        for i in range(nv+1):
            z=1.120+(fim-1.120)*i/nv; q=1.120-z; r=0
            for zz in(1.120,max(z,1.0)):
                h=ar.ray_cast(Vector((0,cy,zz))+d*.33,-d,.33)[0]; r=max(r,(h-Vector((0,cy,zz))).length if h else 0)
            r+=.028+.16*q+.017*(1-2*abs(math.sin(th*6+1.4*math.sin(th*3)))**.8)*suave(.01,.12,q); vs.append(Vector((0,cy,z))+d*r)
    n=nv+1; fs=[(c*n+i,c*n+i+1,(c+1)*n+i+1,(c+1)*n+i) for c in range(nt) for i in range(nv)]
    m=bpy.data.meshes.new("saia"); m.from_pydata(vs,[],fs); m.update(); o=bpy.data.objects.new("saia",m); sc.collection.objects.link(o)
    with bpy.data.libraries.load(P+"p_calca.blend") as (a,b): b.objects=["calca"]
    sc.collection.objects.link(b.objects[0]); colide(b.objects[0],.010,4000); colide(corpo,.014); simula(o,lambda c:1.0 if c.z>1.085 else 0,42,massa=.40,dobra=1.4,esp=.010,auto=False); acaba(o,"saia",2)
