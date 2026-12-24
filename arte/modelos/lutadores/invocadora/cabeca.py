# Cabelo branco puxado para tras e a tranca comprida que cai pelo ombro esquerdo. Roda dentro de duro.py.
ESC,CLA,GRI,TOR=linear("#8d8a92"),linear("#f4f2f3"),linear("#6f6a72"),linear("#ffffff"); H=Mechas(pele,hc(0,-.01,1.60),(ESC,CLA,GRI,TOR)); NUCA=Vector((.012,.098,1.578))
def topo(th,y,alto=0): a=math.radians(th); k=math.sqrt(max(.03,1-((y+.018)/.106)**2)); return Vector((math.sin(a)*(.080*k+alto),y,1.655+math.cos(a)*(.097*k+alto)))
def na_pele(p,f): h=pele.find_nearest(MC@p); return h[0]+h[1]*f
# Tres camadas de mechas que nascem na linha da testa e se juntam na nuca.
for cam,(f,la,n) in enumerate(((.003,.0200,26),(.007,.0165,24),(.011,.0120,20))):
    for k in range(n):
        th=-104+208*(k+.5*(cam%2)+u_(-.2,.2))/(n-1); a=abs(th); y0=-.100+.052*suave(40,100,a)+u_(-.004,.004); z0=1.7300-.0002*a if a<50 else 1.720-.0014*(a-50); s=1 if th>0 else -1
        P=[Vector((s*min(.074,.0016*a),y0+.004,z0+.004))]
        for t in(.22,.46,.70,.88): y=y0+(.082-y0)*t; g=th*(1-.10*t); q=topo(g,y); P.append(q.lerp(NUCA,suave(.45,1.05,t)*.80))
        Q=[na_pele(P[0],-.002)]+[na_pele(p,f+.010*math.sin(math.pi*i/5)) for i,p in enumerate(P[1:],1)]+[MC@(NUCA+Vector((s*.010*u_(0,1),.004,u_(-.012,.012))))]
        H.faz(Q,la*u_(.85,1.2),.0085,n=22,gira=u_(-.2,.2),gris=u_(0,.55),cheia=.75,raiz=.55)
# Fios soltos na tempora e na testa.
for x,y,z,dx,L in((.066,-.088,1.722,.030,.125),(-.068,-.084,1.720,-.026,.150),(.050,-.106,1.732,.040,.075),(-.034,-.112,1.734,-.046,.060),(.074,-.060,1.700,.018,.165),(-.076,-.056,1.700,-.014,.120)):
    p=Vector((x,y,z)); H.faz([na_pele(p,-.001),MC@(p+Vector((dx*.35,-.026,.010))),MC@(p+Vector((dx*.85,-.036,-L*.35))),MC@(p+Vector((dx,-.028,-L*.7))),MC@(p+Vector((dx*.75,-.022,-L)))],.0068,.0045,n=20,gira=u_(-.6,.6),gris=u_(0,.3))
H.junta("cabelo")
# A tranca sai da nuca, passa por cima da gola e desce na frente ate o cinto.
ZT=ZP; cam=[MC@NUCA+Vector((0,-.004,0)),MC@NUCA+Vector((.020,.040,-.030)),Vector((.105,.100,ZT+.030)),Vector((.178,.020,ZT+.040)),Vector((.172,-.110,ZT-.035)),Vector((.140,-.200,ZT-.130)),Vector((.128,-.215,ZT-.240)),Vector((.128,-.205,ZT-.350))]
def tomt(t,k): return mistura(mistura(ESC,CLA,.30+.75*k),GRI,.30*(k<.2))
fs_=tranca(cam,lambda t:(.0215-.0085*t)*(1+.05*math.sin(23*t)),8.5,"cabelo",tomt,n=190,torta=.18,grosso=.66)
p=cam[-1]; Q_=Mechas(pele,p+Vector((0,.05,0)),(ESC,CLA,GRI,TOR))
for k in range(9): a=math.tau*k/9; d=Vector((math.cos(a),math.sin(a),0)); Q_.faz([p+d*.003+UP*.010,p+d*.011-UP*.018,p+d*(.012+u_(0,.007))-UP*.045,p+d*u_(.002,.012)-UP*u_(.066,.088)],.0085,.0065,n=12,m=8,gris=u_(0,.4))
f_=Q_.junta("ponta"); ativo(fs_[0]); [x.select_set(True) for x in fs_+[f_]]; bpy.ops.object.join(); bpy.context.view_layer.objects.active.name="tranca"
cc=curva(cam,100)
def no_fio(t): i=int(t*100); return cc[i],(cc[min(100,i+1)]-cc[max(0,i-1)]).normalized()
for t,mat,r,h in((.995,"corda",.0150,.0110),(.70,"osso",.0205,.0090),(.84,"bronze",.0178,.0050),(.52,"bronze",.0225,.0050)):
    c,T=no_fio(min(.99,t)); M=base(c,T,(0,1,0)); torno([(r*.80,-h),(r,-h*.8),(r*1.05,0),(r,h*.8),(r*.80,h)],mat,M,22,"conta",(lambda a,z:1+.03*math.sin(5*a)) if mat=="osso" else None)
# Duas penas presas perto da ponta.
c,T=no_fio(.93)
for s,g,L in((1,.35,.115),(-1,-.15,.095)):
    d=Vector((math.sin(g)*.6,-.25,-1)).normalized(); X=d.cross(Vector((0,-1,0))).normalized(); a=c+X*s*.012+Vector((0,-.012,0)); vs_=[];fs2=[]
    for i in range(13):
        t=i/12; w=.0135*math.sin(math.pi*min(1,t*.92+.08))**.7*(1 if i<12 else .05); p_=a+d*(L*t)+Vector((0,-.010*math.sin(t*2),0)); j=.0025*(i%3==1); vs_+=[p_-X*(w-j),p_+Vector((0,-.0025,0)),p_+X*(w-j*.5)]
        if i: b=3*i; fs2+=[(b-3,b-2,b+1,b),(b-2,b-1,b+2,b+1)]
    pe_=obj("pena",vs_,fs2,"couro3" if s>0 else "osso"); mod(pe_,'SOLIDIFY',thickness=.0016,offset=0); fio([c,a],.0014,"corda",4,"pena")
# Sobrancelhas ralas.
S_=Mechas(pele,hc(0,-.01,1.60),(linear("#8f8b90"),linear("#d9d6d8"),GRI,TOR))
for s in(1,-1):
    for k in range(9):
        t=k/8; x=.0135+.044*t; z=1.6735+.011*math.sin(math.pi*min(1,t*.85+.1))*1.0+(.001 if s<0 else -.001); h=pele.ray_cast(hc(s*x,-.4,z),(RC@Vector((0,1,0))).normalized())
        if h[0]: S_.faz([h[0]-h[1]*.0015,h[0]+h[1]*.0026,h[0]+h[1]*.0022+RC@Vector((s*.0085,.001,.0035*(1-1.6*t)))],.0044*(1-.3*t),.0024,n=8,m=6,gris=u_(0,.5))
S_.junta("sobrancelha")
# Brinco: um dente numa argola.
