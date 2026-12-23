# Botas de trabalho pesadas, com lingua, cadarco e bico gasto. Roda dentro de duro.py.
H,T=Vector((.150,.112,0)),Vector((.202,-.176,0)); f=(T-H).normalized(); L=(T-H).length; lado=Vector((-f.y,f.x,0)); par=lambda o:(espelha(o),o)[1]
def pe_(s): M=Matrix((lado,Vector((0,0,1)),f)).transposed().to_4x4(); M.translation=H+f*L*s; return M
A=[]
for s,wm,topo in((0,.024,.075),(.04,.037,.115),(.16,.043,.145),(.32,.043,.150),(.45,.045,.122),(.6,.050,.096),(.74,.053,.086),(.86,.050,.080),(.95,.036,.066),(1.0,.014,.045)):
    M=pe_(s); M.translation+=Vector((0,0,.014+topo/2)); A.append(anel(M,wm,topo/2,32,2.8))
pe=loft("bota",A,"couro",tampa=True); A=[]
for z,x,y,rx,ry in((.05,.156,.068,.043,.052),(.12,.158,.060,.050,.059),(.19,.157,.056,.055,.063),(.27,.154,.050,.061,.067),(.34,.150,.045,.065,.070),(.385,.147,.042,.066,.071)): A.append(anel(Matrix.Translation((x,y,z)),rx,ry,40,2.3))
cano=loft("cano",A,"couro",tampa=True); ativo(pe); cano.select_set(True); bpy.ops.object.join(); pe.data.materials.clear(); pe.data.materials.append(MAT["couro"])
mod(pe,'REMESH',mode='VOXEL',voxel_size=.005,use_smooth_shade=True); mod(pe,'SMOOTH',factor=.5,iterations=8)
for v in pe.data.vertices:
    c=v.co; k=suave(.05,.09,c.z)*suave(.22,.14,c.z); c+=v.normal*(.0035*math.sin(c.z*150+c.x*30)*k)   # couro amassado no tornozelo
par(pe); ab=arvore(pe)
# Boca da bota: gola acolchoada e aberta.
def boca(z,e): return anel(Matrix.Translation((.147,.042-.004*(z-.385)*10,z)),.066+e,.071+e,48,2.3)
par(loft("gola_bota",[boca(.372,-.002),boca(.366,.006),boca(.380,.0115),boca(.398,.0120),boca(.408,.007),boca(.404,-.002),boca(.385,-.006)],"couro2"))
def sola(nome,s0,s1,z0,z1,mat,fg=.005,dentes_=0):
    pf=[(0,.028),(.05,.040),(.16,.046),(.32,.043),(.45,.045),(.6,.053),(.74,.056),(.86,.053),(.95,.038),(1.0,.014)]
    def w(s):
        for (a,b),(c_,d_) in zip(pf,pf[1:]):
            if s<=c_: return b+(d_-b)*(s-a)/(c_-a)
        return pf[-1][1]
    n0=34; S_=[s0+(s1-s0)*i/n0 for i in range(n0+1)]; q=lambda i:fg-(.0045 if dentes_ and i%4<2 else 0); ex=lambda s:fg if s==1 else -fg if s==0 else 0
    e=[H+f*(L*s+ex(s))+lado*(w(s)+q(i)) for i,s in enumerate(S_)]+[H+f*(L*s+ex(s))-lado*(w(s)+q(i)) for i,s in list(enumerate(S_))[::-1]]
    n=len(e); vs=[v+Vector((0,0,z0)) for v in e]+[v+Vector((0,0,z1)) for v in e]; return chanfro(obj(nome,vs,[tuple(range(n)),tuple(range(n,2*n))]+[(i,(i+1)%n,n+(i+1)%n,n+i) for i in range(n)],mat),.0015)
par(sola("vira",0,1,.022,.034,"sola")); par(sola("salto",0,.32,0,.024,"sola",.004,1)); par(sola("sola_frente",.42,1,0,.024,"sola",.004,1))
# Bico: costura e desgaste do couro sao pintados; a biqueira e um couro a mais.
A=[]
for s,wm,topo in((.70,.0535,.0905),(.72,.0560,.0900),(.80,.0545,.0865),(.88,.0500,.0815),(.95,.0385,.0690),(1.0,.0165,.0480),(1.010,.006,.036)):
    M=pe_(s); M.translation+=Vector((0,0,.014+topo/2)); A.append(anel(M,wm,topo/2+.001,32,2.8))
par(loft("biqueira",A,"couro2",tampa=True))
# Lingua e cadarco.
def frente(x,z): h=ab.ray_cast(Vector((x,-.5,z)),Vector((0,1,0)),1)[0]; return h
def peito(t):
    """Linha do cadarco: do peito do pe ate a boca do cano."""
    if t<.30: u=t/.30; dg=Vector((0,.62+.2*u,-.78+.3*u)).normalized(); o_=pe_(.62-.22*u).translation+Vector((-.012*u,0,.085+.05*u)); h=ab.ray_cast(o_-dg*.25,dg,.6); return h[0],h[1]
    u=(t-.30)/.70; z=.150+.215*u; h=ab.ray_cast(Vector((.158-.010*u,-.5,z)),Vector((0,1,0)),1); return h[0],h[1]
G=[];xb=Vector((1,.12,0)).normalized()
for i in range(15):
    t=i/14*1.10; p,n=peito(min(t,1)); p=p+Vector((0,-.012*suave(.9,1.1,t),.030*max(0,t-1)/.1)); G.append([p+n*.0045+xb*w for w in(-.022,-.011,0,.011,.022)])
lg=loft("lingua",G,"couro2",fecha=False); mod(lg,'SUBSURF',levels=1); mod(lg,'SOLIDIFY',thickness=.005,offset=0); par(lg)
def fio(pts,r,mat,n=20,nome="cadarco"):
    c=curva(pts,n); A=[]
    for i,p in enumerate(c):
        T=(c[min(n,i+1)]-c[max(0,i-1)]).normalized(); M=base(p,T,(0,.3,1)); A.append(anel(M,r,r,8))
    return loft(nome,A,mat,tampa=True)
il=[]
for k in range(8):
    p,n=peito(.02+k*.128); lins=[]
    for s in(1,-1):
        q=p+xb*s*(.026+.003*(k>2)); h=ab.find_nearest(q); q=h[0]; il.append(h); lins.append(q+h[1]*.004)
        M=base(q+h[1]*.0008,h[1],(0,0,1)); par(placa("ilhos",[(.0048*math.cos(a),.0048*math.sin(a)) for a in[math.tau*i/10 for i in range(10)]],.0026,"metal",M,.0009))
    lins.append(p+n*.0105)
    if k: 
        for a,b in((ant[0],lins[1]),(ant[1],lins[0])): par(fio([a,(a+b)/2+n*.0085,b],.0024,"corda",10))
    ant=lins
p,n=peito(.97)
for s,z,q in((1,-.034,.030),(-1,-.040,.034),(1,-.075,.016),(-1,-.066,.020)): par(fio([p+n*.010,p+n*.018+xb*s*q*.7+Vector((0,0,-.002)),p+n*.012+xb*s*q+Vector((0,0,z)),p+n*(.010 if abs(z)>.05 else .013)+xb*s*q*(.9 if abs(z)>.05 else .25)+Vector((0,0,z*1.12 if abs(z)>.05 else -.010))],.0022,"corda",16))
