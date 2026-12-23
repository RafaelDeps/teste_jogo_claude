# Mao direita de tinta viva e mao esquerda enfaixada. Roda dentro de duro.py.
cot,pun=ossos["antebraco.R"]; mao=ossos["mao.R"][1]; r=(pun-cot).normalized(); comp=(pun-cot).length; rb=(cot-ossos["braco.R"][0]).normalized()
fora_=Vector((-1,0,-.35)); fora_=(fora_-r*fora_.dot(r)).normalized(); lat=r.cross(fora_)
def tt(c): return (c-cot).dot(r)/comp
def ang(c): q=c-cot; return math.atan2(q.dot(lat),q.dot(fora_))
def beira_(a):
    """Onde a tinta termina no braco: linguas que sobem, cada uma de um tamanho."""
    s=0
    for a0,w,h in((.3,.42,.34),(1.35,.30,.20),(2.4,.40,.42),(-.75,.33,.25),(-1.7,.36,.38),(-2.7,.26,.16)):
        d=abs((a-a0+math.pi)%math.tau-math.pi)/w; s=max(s,h*(1-d*d)**.6 if d<1 else 0)
    return -.20-s*1.25
bm=bmesh.new(); bm.from_mesh(corpo.data); bm.normal_update()
bmesh.ops.delete(bm,geom=[v for v in bm.verts if v.co.x>-.20 or v.co.z<.65 or tt(v.co)<-1.1 or (v.co.z>1.36)],context='VERTS')
D=[(v,tt(v.co)-beira_(ang(v.co))) for v in bm.verts]
for v,d in D:
    t=tt(v.co); e=.0075*suave(0,.10,d)*(1-.55*suave(1.0,1.25,t)); onda=.0024*math.sin(26*t+2.2*ang(v.co))*suave(.05,.3,d)*suave(1.1,.9,t); v.co+=v.normal*(e+onda)
bmesh.ops.delete(bm,geom=[v for v,d in D if d<0],context='VERTS')
m=bpy.data.meshes.new("tinta"); bm.to_mesh(m); bm.free(); ti=bpy.data.objects.new("tinta",m); sc.collection.objects.link(ti)
mod(ti,'SOLIDIFY',thickness=.0085,offset=-1)
def gota(p,L,r0,r1):
    """Fio que escorre e engorda na ponta."""
    A=[]
    for i in range(15):
        t=i/14; z=-L*t; ra=r0*(1-t)**1.6+r1*(.35+.65*suave(.45,.82,t)) ; ra*=math.sqrt(max(0,1-max(0,(t-.84)/.16)**2)) if t>.84 else 1; A.append(anel(Matrix.Translation(p+Vector((0,0,z))),max(ra,.0002),max(ra,.0002),12))
    return loft("gota",A,"tinta",tampa=True)
def bolha(p,n,a,b,h):
    bb=bmesh.new(); bmesh.ops.create_icosphere(bb,subdivisions=3,radius=1); bb.verts.index_update(); M=base(p,n,(0,.2,-1)); o=obj("bolha",[M@Vector((v.co.x*a,v.co.y*b,v.co.z*h)) for v in bb.verts],[[v.index for v in f.verts] for f in bb.faces],"tinta"); bb.free(); return o
pont=sorted((v.co.copy() for v in ti.data.vertices if v.co.z<.90),key=lambda c:c.z); dedos=[]
for c in pont:
    if all((c-d).length>.021 for d in dedos): dedos.append(c)
    if len(dedos)>=5: break
extra=[gota(c+Vector((0,0,.006)),L,.0065,.0050) for c,L in zip(dedos,(.030,.058,.022,.040,.018))]
at_=arvore(ti)
for t,a,L in((-.02,.0,.034),(.30,.4,.026),(.62,-.3,.040),(.93,.2,.030)):
    p=cot+r*comp*t; h=at_.ray_cast(p+Vector((0,.01*a,-.12)),Vector((0,0,1)),.2)[0]
    if h: extra.append(gota(h+Vector((0,0,.007)),L,.0095,.0052))
for t,a,q in((-.86,.5,.008),(-.80,2.2,.0065),(-.98,-1.6,.006),(-.70,-2.6,.0075),(-.72,1.3,.005)):
    d=fora_*math.cos(a)+lat*math.sin(a); p=cot+rb*comp*(t+.02); h=pele.ray_cast(p,d,.2)
    if h[0]: extra.append(bolha(h[0]+h[1]*.0005,h[1],q*1.5,q,.0042))
ativo(ti); [o.select_set(True) for o in extra]; bpy.ops.object.join(); ti=bpy.context.view_layer.objects.active
mod(ti,'REMESH',mode='VOXEL',voxel_size=.0029,use_smooth_shade=True); mod(ti,'SMOOTH',factor=.5,iterations=4); pinta(ti,["tinta"])
T1,T2,T3=linear("#ee1f78"),linear("#ff69ab"),linear("#a80f58")
def corT(v):
    c=v.co; n=noise.noise(Vector((c.x*9,c.y*9,c.z*5))+Vector((0,0,2*noise.noise(c*14)))); return mistura(mistura(T1,T2,.75*suave(.12,.34,n)),T3,.75*suave(-.10,-.36,n))
colore(ti,corT); at_=arvore(ti)
# Rabisco vivo no antebraco: visto de fora, da frente e de tras.
def papel(t,d):
    """Papel encostado no antebraco: u atravessa o braco, v sobe para o cotovelo."""
    v=-r; d=(d-v*d.dot(v)).normalized(); u=v.cross(d); M=Matrix((u,v,d)).transposed().to_4x4(); M.translation=cot+r*comp*t+d*.06; return M,-d
for d,t,k in((Vector((-.55,-1,0)),.36,1),(Vector((-.6,1,0)),.40,-1)):
    Q,dd=papel(t,d); xis(-.017,.030,.0095,at_,dd,"lima",.0030,Q); espiral(.019,.031,.0125,at_,dd,"lima",1.9,.0028,Q); dentes(-.030,.031,-.006,.017,at_,dd,"lima",4,.0030,Q,.004)
    risco([(-.030,.047),(-.006,.041)],at_,dd,.0030,"roxo",Q=Q); risco([(.008,.043),(.032,.052)],at_,dd,.0030,"roxo",Q=Q)
# ---------- faixa de boxe: voltas inclinadas do antebraco ate as juntas dos dedos
co,pu=ossos["antebraco.L"]; ma=ossos["mao.L"][1]; r1=(pu-co).normalized(); r2=(ma-pu).normalized()
def volta(c,eixo,incl,giro,larg,folga,mat="faixa"):
    E=eixo.normalized(); X=E.cross(Vector((0,1,0))).normalized(); Y=E.cross(X); A=[]; n=44; R=[]
    for i in range(n):
        a=math.tau*i/n; d=X*math.cos(a)+Y*math.sin(a); s=E*math.sin(a+giro)*incl; h=pele.ray_cast(c+s*.6,d,.09); R.append((h[0]-(c+s*.6)).length if h[0] else None)
    b=[x for x in R if x]; md=sorted(b)[len(b)//2]; R=[min(x or md,md*1.55) for x in R]
    for _ in range(2): R=[max(R[i],(R[i-1]+R[i]*2+R[(i+1)%n])/4) for i in range(n)]
    for i in range(n+1):
        a=math.tau*(i%n)/n; d=X*math.cos(a)+Y*math.sin(a); s=E*math.sin(a+giro)*incl; q=c+s*.6; k=R[i%n]+folga+.0008*math.sin(5*a+giro*3)
        A.append([q+d*(k-.004)-E*larg,q+d*(k+.0012)-E*larg*.92,q+d*(k+.0020),q+d*(k+.0012)+E*larg*.92,q+d*(k-.004)+E*larg])
    return loft("faixa",A,mat,fecha=False)
C2=(pu-co).length
for k,t in enumerate((.70,.77,.845,.92,.99)): volta(co+r1*C2*t,r1,.010*(1 if k%2 else -1),k*1.3,.0125,.0022+.0010*(k%2))
L2=(ma-pu).length
for k,(t,i_) in enumerate(((.10,.012),(.26,-.012),(.42,.010),(.58,-.008),(.72,.006))): volta(pu+r2*L2*t,r2,i_,k*1.7+.6,.0118,.0024+.0011*(k%2))
volta(pu+r2*L2*.34,r2+Vector((0,.55,0)),.0,0,.0095,.0052); volta(pu+r2*L2*.34,r2-Vector((0,.55,0)),.0,0,.0095,.0052)
# Ponta solta da faixa.
h=pele.ray_cast(co+r1*C2*.72,Vector((.4,1,0)).normalized(),.1)[0]; A=[]
for i in range(15):
    t=i/14; c=h+Vector((.004+.010*math.sin(t*4),.006+.016*math.sin(t*2.6),.004-.105*t)); B=Vector((math.cos(.5+t*2.2),math.sin(.5+t*2.2)*.7,.1)).normalized(); w=.0105*(1-.35*t); A.append([c+B*w*u for u in(-1,-.4,.4,1)])
o=loft("faixa",A,"faixa",fecha=False); mod(o,'SOLIDIFY',thickness=.0018,offset=0)
