"""Etapa final: veste a Maldita, poe o pelo, o cabelo e a coleira de osso. Grava pronto.blend."""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[A_,A_+"/../oficina"]
import bpy; bpy.ops.wm.open_mainfile(filepath=A_+"/heroi.blend")
from tecido import *
from desenho import *
from mecha import *
from medidas import CINTO,OMBRO,RASGOS,rasgo
sc=bpy.context.scene; O=bpy.data.objects; corpo=O["corpo"]
cores({"casaco":"#5e1a2e","pelo":"#6d2136","forro":"#c79a52","regata":"#17151b","calca":"#30303c","linha":"#b9b6c4","couro":"#1d1a20","couro2":"#6e4a30","sola":"#121015","ferro":"#8d8a90","osso":"#d9ccae","faixa":"#c9bba4","aceso":"#ff2a1c","unha":"#3d0a18","cadarco":"#a3182e","cabelo":"#d9bd86","pele":"#dcb69d","olho":"#ffffff"})
traz(A_+"/","calca","regata","casaco","bota_L","bota_R"); cl,re_,ca=(O[n] for n in("calca","regata","casaco"))
B_={b.name:(b.head_local.copy(),b.tail_local.copy()) for b in O["esqueleto"].data.bones}; bpy.context.view_layer.update(); pele=arvore(corpo)
r_=random.Random(8); u_=r_.uniform; UP=Vector((0,0,1)); CY=-.018; ZC=B_["cintura"][0].z; ZP=B_["pescoco"][0].z; P0,P1=B_["antebraco.L"]; LA=(P1-P0).length; EA=(P1-P0)/LA; BX=B_["braco.L"][0].x
q=corpo["cabeca"]; MC=Matrix([q[i*4:i*4+4] for i in range(4)]); RC=MC.to_3x3(); IC=MC.inverted(); hc=lambda x,y,z:MC@Vector((x,y,z))
esp_=lambda c:Vector((abs(c.x),c.y,c.z)); ao=lambda c:(esp_(c)-P0).dot(EA)/LA
def densa(o,maior,vezes=1):
    bm=bmesh.new(); bm.from_mesh(o.data)
    for _ in range(vezes): bmesh.ops.subdivide_edges(bm,edges=[x for x in bm.edges if x.calc_length()>maior],cuts=1,use_grid_fill=True); bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>4])
    bm.to_mesh(o.data); bm.free()
def empurra(o,f):
    bm=bmesh.new(); bm.from_mesh(o.data); bm.normal_update()
    for v in bm.verts: v.co+=v.normal*f(v.co)
    bm.to_mesh(o.data); bm.free()
# ---------- pelo do casaco: fileiras de tufo que se cobrem, gastas em alguns pontos
FE,FM,FC,FP=(linear(h) for h in("#34101c","#6d2036","#93384d","#ad5a58"))
def pelagem(c):
    """(altura, cor) do pelo naquele ponto: o pelo deita para baixo no corpo e para a mao na manga."""
    na=suave(BX+.01,BX+.07,abs(c.x))*suave(1.36,1.30,c.z-.4*(abs(c.x)-BX)) if abs(c.x)>BX else 0; s=c.z*(1-na)-ao(c)*LA*na
    m=noise.noise(c*16); l=noise.noise(Vector((c.x*88,c.y*88,s*13))); g=abs(noise.noise(Vector((c.x*170+3,c.y*170,s*26)))); f=(s*21+1.5*m+1.1*l)%1.0
    gasto=suave(.18,.42,noise.noise(c*5.5+Vector((3,0,1)))); h=(.0125*(1-f)**1.2*(.55+.9*g)+.004*l)*(1-.55*gasto); luz=(1-f)*.75+.5*g-.10
    cor=mistura(FE,FM,min(1,max(0,luz*1.5))); cor=mistura(cor,FC,min(1,max(0,luz*1.7-.72))); cor=mistura(cor,FP,.40*suave(.80,1.05,luz)); return h,mistura(cor,linear("#4a2f30"),.38*gasto)
def peluda(o,arv=None):
    empurra(o,lambda c:pelagem(c)[0]); colore(o,lambda v:pelagem(v.co)[1])
# ---------- regata e jeans
grossura(re_,["regata"],.0028); are=arvore(re_)
densa(cl,.0055,2); JE,JM,JC,JB=(linear(h) for h in("#1d1d28","#34354a","#717690","#c4c5d2"))
def cor_jeans(v):
    c=v.co; n=noise.noise(c*13); t=noise.noise(Vector((c.x*330,c.y*330,c.z*60))); f=suave(.03,-.07,c.y)
    g=f*(.85*math.exp(-((c.z-.80)/.16)**2)+.75*math.exp(-((c.z-.535)/.07)**2))+.5*suave(-.0,.09,c.y)*math.exp(-((c.z-.93)/.08)**2)
    cor=mistura(JE,JM,.55+.6*n); cor=mistura(cor,JC,min(1,max(0,g*(.75+.5*n)+.10*t))); cor=mistura(cor,JB,.85*suave(.011,.0005,rasgo(c)+.004*t)); return mistura(cor,JC,.55*suave(.225,.207,c.z))
colore(cl,cor_jeans); fcl=Fora(arvore(cl),pele); grossura(cl,["calca"],.0036); acl=arvore(cl)
def risca_(pts,arv,larg=.0011,mat="linha",alto=.0008,nome_="risco"): return fita(pts,arv,larg,mat,alto,afina=False,longe=.05,nome=nome_)
def na_calca(x,z,y0=-.5): h=fcl.ray_cast(Vector((x,y0,z)),Vector((0,1 if y0<0 else -1,0)),1); return h[0]
# Fios brancos atravessados nos rasgos, cada um com a sua barriga.
for x,z,a,b in RASGOS:
    n=max(3,int(b/.0055))
    for i in range(n):
        zz=z-b*.80+1.6*b*(i+.5)/n+u_(-.0015,.0015); w=a*math.sqrt(max(.05,1-((zz-z)/b)**2))+.005; P=[]
        for k in range(7):
            u=k/6*2-1; px=x+w*u; pz=zz-.0045*(1-u*u)*u_(.3,1.2)
            h=(fcl if abs(u)==1 else pele).ray_cast(Vector((px,-.5,pz)),Vector((0,1,0)),1)
            if h[0]: P.append(h[0]+h[1]*(.0012 if abs(u)==1 else .0052))
        if len(P)>3: fio(P,.0010 if i%3 else .0015,"linha",10,"fiapo",5)
# Costuras de fora, braguilha e bolsos.
for s in(1,-1):
    risca_([p for p in(fcl.ray_cast(Vector((s*.6,-.012,z)),Vector((-s,0,0)),1)[0] for z in[CINTO-.03-.025*i for i in range(26 if s>0 else 31)]) if p],fcl,.0013,"linha",.0007)
    risca_([p for p in(na_calca(s*(.062+.070*t),CINTO-.018-.066*t**1.9) for t in[i/9 for i in range(10)]) if p],fcl,.0014,"linha",.0009); P=[(.045,.985),(.045,.905),(.078,.888),(.110,.905),(.112,.985)]; risca_([p for p in(na_calca(s*x,z,.5) for x,z in P+[P[0]]) if p],fcl,.0013,"linha",.0009)
risca_([p for p in(na_calca(.010+.012*suave(.96,.92,z),z) for z in[CINTO-.02-.012*i for i in range(11)]) if p],fcl,.0013,"linha",.0009)
# ---------- casaco de pele: tronco e mangas
L_ca=bordas(ca); densa(ca,.0052,2); peluda(ca); fca=Fora(arvore(ca),pele); grossura(ca,["casaco","forro"],.006,rim=0); aca=arvore(ca)
atr=BVHTree.FromPolygons([v.co.copy() for v in ca.data.vertices],[tuple(p.vertices) for p in ca.data.polygons if abs(p.center.x)<.200])
# Aba solta ate a coxa: mais baixa do lado que caiu, aberta na frente.
ZT=ZC+.045; base_=[atr,acl,are]; RW=cintura(ZT,CY,base_,alt=.03); nt,nv=300,84; G0,G1=44,318; Z0=.50; RR=[cintura(z,CY,[acl],alt=.02) for z in [Z0+.05*i for i in range(15)]]; RAI=[]; vs=[]
barra=lambda g:.700-.050*math.sin(math.radians(g))+.028*noise.noise(Vector((g*.05,5,0)))+.012*abs(noise.noise(Vector((g*.19,1,0))))
for i in range(nt+1):
    t=i/nt; g=G0+(G1-G0)*t; a=math.radians(g); fim=barra(g); r0=(na_cintura(RW,CY,0,g,0)-Vector((0,CY,0))).length+.002; RAI.append([])
    for k in range(nv+1):
        z=ZT+(fim-ZT)*k/nv; q=ZT-z; f=max(0,min(13.99,(z-Z0)/.05)); m=int(f); perna=max((na_cintura(RR[x],CY,0,g+dg,0)-Vector((0,CY,0))).length for x in(max(0,m-1),m,m+1) for dg in(-8,0,8))
        r=max(r0-.024+.19*q,perna+.020)+.015*math.sin(a*5+.9*math.sin(a*2+1)+q*.9)*suave(.05,.35,q)+.016*suave(.10,.0,min(t,1-t))*suave(.05,.35,q); RAI[-1].append((r,a,z))
RG=[[x[0] for x in l] for l in RAI]
for _ in range(22): RG=[[(RG[max(0,i-1)][k]+RG[min(nt,i+1)][k]+RG[i][max(0,k-1)]+RG[i][min(nv,k+1)])/4 if 0<k else RG[i][k] for k in range(nv+1)] for i in range(nt+1)]
for l,m_ in zip(RAI,RG): vs+=[Vector((0,CY,z))+Vector((math.sin(a),-math.cos(a),0))*r for (_,a,z),r in zip(l,m_)]
ab=obj("aba",vs,[(i*(nv+1)+k,(i+1)*(nv+1)+k,(i+1)*(nv+1)+k+1,i*(nv+1)+k+1) for i in range(nt) for k in range(nv)],"casaco",normal=False); densa(ab,.0055); peluda(ab); fab=Fora(arvore(ab),acl); grossura(ab,["casaco","forro"],.006,offset=0); aab=arvore(ab)
col=lambda i,k:vs[i*(nv+1)+k]
# Tufos de verdade so na gola, nos punhos, na barra e nas beiradas.
def tufo(P,p,n,cai,comp,larg,lev=.55):
    """Duas ou tres pontas finas que nascem juntas em p, saem pela normal n e tombam para `cai`."""
    P.C=p-n; lado=cai.cross(n); lado=lado.normalized() if lado.length>1e-4 else Vector((1,0,0)); g=u_(0,.5)
    for k in range(3 if larg>.0155 else 2):
        a=(k-.5*(2 if larg>.0155 else 1))*u_(.18,.42); v=Vector((u_(-1,1),u_(-1,1),u_(-1,1)))*.16; d=(n*lev*u_(.7,1.2)+cai*.8+lado*a+v).normalized(); e=(n*lev*.1+cai+lado*a*.6+v*1.4).normalized(); L=comp*u_(.75,1.2)
        P.faz([p-n*.004+lado*a*.010,p+d*L*.45,p+d*L*.60+e*L*.45],larg*.50*u_(.8,1.25),larg*.26,n=6,m=5,gris=g,ponta=u_(.35,.75),cheia=.30,raiz=.85)
def tufos_em(nome,laco,arv,cai,nf,passo,comp,larg,desce=.33,fecha=False,sobe=0,lev=.55):
    P=Mechas(pele,Vector((0,0,0)),(FE,FM,FC,FP),"pelo"); n=max(3,int(sum((a-b).length for a,b in zip(laco,laco[1:]))/passo))
    for f in range(nf):
        for p in reparte(laco,n,fecha):
            c=cai(p); h=arv.find_nearest(p-c*(-f*comp*desce)+Vector((u_(-.004,.004),u_(-.004,.004),0)))
            if h[0] is None: continue
            nr=(h[1]+UP*(sobe if f==0 else 0)).normalized(); tufo(P,h[0]+h[1]*.002,nr,(c-UP*0 if f or not sobe else (c*.2+UP*.6)).normalized(),comp*u_(.8,1.25),larg,lev)
    return P.junta(nome)
print("LACOS",[(len(l),tuple(round(x,2) for x in sum(l,Vector())/len(l))) for l in L_ca])
gola=[]
for l in L_ca:
    m=sum(l,Vector())/len(l); l=[v.copy() for v in l]
    if m.x<-.24:   # manga arregacada: rolo grosso no cotovelo
        tufos_em("pelo_punho",l+[l[0]],fca,lambda p:Vector((-EA.x,EA.y,EA.z)),3,.0150,.050,.0145)
    elif m.x>.24 and m.z<1.12: tufos_em("pelo_punho",l+[l[0]],fca,lambda p:EA,3,.0150,.052,.0145)
    elif m.x>.15: gola.append(("anel",l))
    else: gola.append(("volta",l))
def rolo(pts,r,nome_="gola",fecha=False):
    """Rolo por baixo dos tufos, para nao ver pele entre eles."""
    A=[]; n=len(pts)
    for i,p in enumerate(pts): T=(pts[(i+1)%n if fecha else min(n-1,i+1)]-pts[i-1 if fecha or i else 0]).normalized(); A.append(anel(base(p,T,(.1,.2,1)),r*(1 if fecha else .35+.65*suave(0,.12,min(i,n-1-i)/n)),r*1.25 if fecha else r*1.25*(.35+.65*suave(0,.12,min(i,n-1-i)/n)),10))
    if fecha: A.append(A[0])
    ro=loft(nome_,A,"pelo",tampa=not fecha); colore(ro,lambda v:mistura(FE,FM,.45)); return ro
for tipo,l in gola:
    if tipo=="anel":
        Q=reparte(l,60)
        for _ in range(8): Q=[(Q[i-1]+2*Q[i]+Q[(i+1)%60])/4 for i in range(60)]
        m=sum(Q,Vector())/60; rolo([p-UP*.010 for p in Q],.010,"gola",True); tufos_em("gola",Q+[Q[0]],fca,lambda p:Vector((EA.x*.5,0,-1)).normalized(),5,.0165,.070,.0165,.26,sobe=.5)
    else:
        # A parte de cima da volta: da frente direita, por tras do pescoco, ate debaixo do braco esquerdo; e as duas beiradas da frente.
        n=len(l); alto=[c.z>OMBRO(c.x)-.030 for c in l]; ini=next(i for i in range(n) if alto[i] and not any(alto[i-k] for k in range(1,9))); q=[l[(ini+i)%n] for i in range(n)]; fim_=max(i for i in range(n) if q[i].z>OMBRO(q[i].x)-.030 and i<n*.8); G=reparte(q[:fim_+1],70,False)
        for _ in range(8): G=[G[0]]+[(a+2*b+c)/4 for a,b,c in zip(G,G[1:],G[2:])]+[G[-1]]
        print("GOLA",tuple(round(x,2) for x in G[0]),tuple(round(x,2) for x in G[35]),tuple(round(x,2) for x in G[-1])); rolo([p-UP*.008 for p in G],.012)
        tufos_em("gola",G,fca,lambda p:(Vector((p.x*.35,p.y-.0,0)).normalized()*.45-UP*.9).normalized(),7,.0165,.082,.0175,.17,sobe=.8)
        for s in(1,-1):
            f=sorted([c for c in l if c.y<-.02 and c.x*s>.03 and c.z<OMBRO(c.x)-.02 and c.z>ZC-.01],key=lambda c:-c.z)
            if len(f)>8: tufos_em("pelo_frente",reparte(f,40,False),fca,lambda p,s=s:Vector((s*.75,-.1,-.55)).normalized(),2,.0180,.048,.0145,.4)
fora_=fab
tufos_em("pelo_barra",[col(i,nv-1) for i in range(nt+1)],fora_,lambda p:-UP,3,.0165,.060,.0155)
for i in(1,nt-1): tufos_em("pelo_barra",[col(i,k) for k in range(1,nv)],fora_,lambda p,i=i:((col(i+(8 if i<9 else -8),40)-col(i,40)).normalized()*.8-UP*.55).normalized(),2,.0185,.048,.0145,.4)
# O tronco cai por cima da aba: a beirada dele e mais uma fileira de pele.
for tipo,l in gola:
    f=[c for c in l if c.z<ZC+.012]
    if tipo=="volta" and len(f)>20: f=sorted(f,key=lambda c:math.atan2(c.x,-(c.y-CY))%math.tau); tufos_em("pelo_barra",[c+UP*.012 for c in f],fca,lambda p:-UP,3,.0160,.060,.0150,lev=.16)
# ---------- cinto de tachas, frouxo e torto, com corrente do lado
Rc=cintura(CINTO,CY,[acl],alt=.03); cai=lambda g:-.020*math.sin(math.radians(g+30)); A=[]
for i in range(97): g=360*(i%96)/96; A.append([na_cintura(Rc,CY,CINTO+z+cai(g),g,.0035+f) for z,f in((-.019,-.004),(-.019,.003),(-.016,.0052),(.016,.0052),(.019,.003),(.019,-.004))])
loft("cinto",A,"couro",fecha=False)
def no_cinto(g,z=0,f=.0085): p=na_cintura(Rc,CY,CINTO+z+cai(g),g,f); a=math.radians(g); return p,Vector((math.sin(a),-math.cos(a),0))
for i in range(40):
    g=360*i/40
    if min(g,360-g)<14: continue
    p,d=no_cinto(g); torno([(.0001,.0062),(.0030,.0046),(.0060,.0004)],"ferro",base(p,d,UP),6,"tacha")
p,d=no_cinto(2,0,.010); M=base(p,d,UP.cross(d)); fio([M@Vector((.024*math.copysign(abs(math.cos(a))**.5,math.cos(a)),.025*math.copysign(abs(math.sin(a))**.5,math.sin(a)),0)) for a in[math.tau*k/40 for k in range(41)]],.0038,"ferro",60,"fivela",8); fio([M@Vector((-.022,0,.002)),M@Vector((.024,0,.004))],.0028,"ferro",4,"fivela",8)
def corrente(pts,elo,grosso,mat,nome_):
    """Elos alternados ao longo de uma curva."""
    comp=sum((a-b).length for a,b in zip(pts,pts[1:])); n=max(2,int(comp/(elo*1.55))); c=curva(pts,n*2)
    for i in range(n):
        a,b=c[2*i],c[2*i+2]; m=(a+b)/2; T=(b-a).normalized(); X=T.cross(Vector((.3,1,.2))).normalized(); X=Matrix.Rotation(math.radians(90*(i%2)+u_(-14,14)),3,T)@X
        fio([m+T*(elo*1.12*math.sin(t))+X*(elo*.66*math.cos(t)) for t in[math.tau*k/12 for k in range(13)]],grosso,mat,14,nome_,6)
a_,d1=no_cinto(300,-.01,.012); b_,d2=no_cinto(238,-.01,.012); mm=(a_+b_)/2+(d1+d2)*.030-UP*.085; corrente([a_,a_.lerp(mm,.55)+d1*.012-UP*.018,mm,b_.lerp(mm,.55)+d2*.012-UP*.018,b_],.0125,.0026,"ferro","corrente_cinto")
# ---------- botas desparelhadas
def pontuda(n): return O[n]
for n_,s,mt,sol in(("bota_L",1,"couro",.034),("bota_R",-1,"couro2",.018)):
    bo=O[n_]; Lb=bordas(bo); fbo=Fora(arvore(bo),pele); grossura(bo,[mt],.005); abo=arvore(bo)
    for l in Lb: debrum(reparte(l,80),fbo,lambda p,B:B.z<0,.016 if s>0 else .030,mt,.004,.004,alisa=4,nome="cano")
    pe=[v.co for v in bo.data.vertices if v.co.z<.055]; m=sum(pe,Vector())/len(pe); pts=[]
    for i in range(48):
        a=math.tau*i/48; q_=[(p-m).xy for p in pe if abs((math.atan2((p-m).y,(p-m).x)-a+math.pi)%math.tau-math.pi)<.12]; pts.append(max((q.length for q in q_),default=.05))
    pts=[(pts[i-1]+2*pts[i]+pts[(i+1)%48])/4+.004 for i in range(48)]; dente=lambda i:(.004 if s>0 and i%4<2 else 0); an=lambda z,f,d=0:[Vector((m.x+math.cos(math.tau*i/48)*(pts[i]+f+d*dente(i)),m.y+math.sin(math.tau*i/48)*(pts[i]+f+d*dente(i)),z)) for i in range(48)]
    loft("sola",[an(0,-.004),an(.002,.001,1),an(sol*.55,.003,1),an(sol*.60,.003),an(sol*.92,.003),an(sol+.003,-.003)],"sola",tampa=True)
    J,K_=B_["canela.L" if s>0 else "canela.R"]; e=(K_-J).normalized(); y0=min(v.co.y for v in bo.data.vertices)
    frente=lambda z,dx=0:(lambda h:(h[0],h[1]) if h[0] else(None,None))(abo.ray_cast(Vector((J.lerp(K_,(J.z-z)/(J.z-K_.z)).x+dx,-.5,z)),Vector((0,1,0)),1))
    if s>0:
        # Cadarco vermelho cruzado, com as pontas soltas.
        Z=[.115+.028*i for i in range(9)]
        for i,z in enumerate(Z):
            for k in(1,-1):
                h=frente(z,.021*k)
                if h[0]: torno([(.0022,.0002),(.0050,.0008),(.0046,.0022),(.0024,.0024)],"ferro",base(h[0]+h[1]*.0006,h[1],UP),12,"ilhos")
            if i<len(Z)-1:
                for k in(1,-1):
                    P=[frente(z+(Z[i+1]-z)*t,.021*k*(1-2*t)) for t in(0,.25,.5,.75,1)]; P=[p+n*(.0038+.0016*(k>0)) for p,n in P if p]
                    if len(P)>2: fio(P,.0024,"cadarco",10,"cadarco",6)
        h=frente(Z[-1])[0]; [fio([h+Vector((0,-.006,0)),h+Vector((.022*k,-.020,.012)),h+Vector((.034*k,-.020,-.020-.02*(k>0))),h+Vector((.030*k,-.012,-.060-.03*(k>0)))],.0024,"cadarco",16,"cadarco",6) for k in(1,-1)]
    else:
        for z in(.150,.108):
            c=J.lerp(K_,(J.z-z)/(J.z-K_.z)); voltas(abo,c,(e+Vector((0,.5,0))*(z<.12)).normalized(),.004,.3,.0085,.0035,"couro",ate=.16,n=44,max_=1.8,nome="tira"); h=abo.ray_cast(c+Vector((-.2,-.10,0)),Vector((.2,.10,0)).normalized(),.4)
            if h[0]: M=base(h[0]+h[1]*.0055,h[1],UP); fio([M@Vector((.0125*math.copysign(abs(math.cos(a))**.5,math.cos(a)),.0105*math.copysign(abs(math.sin(a))**.5,math.sin(a)),0)) for a in[math.tau*k/24 for k in range(25)]],.0022,"ferro",30,"tira",6)
# ---------- antebraco direito enfaixado, com a brasa aparecendo entre as voltas
A0,A1=B_["antebraco.R"]; e=(A1-A0).normalized(); LB=(A1-A0).length; FXA,FXB,FXS=linear("#d2c4ab"),linear("#8f7d6a"),linear("#7a1c18")
fx=[]
for i in range(15):
    t=.34+.61*i/14; o=voltas(pele,A0+e*LB*t,e,.012*u_(-1,1)+.010,u_(0,6),.0125*u_(.85,1.1),.0045+.0012*(i%2),"faixa",ate=.12,n=44,max_=1.6); fx.append(o)
Wm,Wt=B_["mao.R"]; em=(Wt-Wm).normalized()
for t in(.10,.34,.56): fx.append(voltas(pele,Wm+(Wt-Wm)*t,em,.010*u_(-1,1),u_(0,6),.0115,.0035,"faixa",ate=.12,n=44,max_=1.6))
for o in fx: colore(o,lambda v:(lambda n:mistura(mistura(FXA,FXB,.35+.7*n),FXS,.80*suave(.10,.42,noise.noise(v.co*19+Vector((4,1,0))))))(noise.noise(v.co*60)))
afx=junta_arv(corpo,*fx); X=e.cross(Vector((0,1,0))).normalized(); Y=e.cross(X)
for k in range(5):   # rachas de brasa
    a0=math.tau*k/5+u_(-.3,.3); P=[]
    for i in range(9):
        t=.40+.52*i/8; a=a0+.55*math.sin(i*1.9+k)+.25*(i%2); d=X*math.cos(a)+Y*math.sin(a); h=afx.ray_cast(A0+e*LB*t+d*.14,-d,.14)
        if h[0]: P.append(h[0]+d*.0004)
    if len(P)>4: fita(P,afx,.0022,"aceso",.0010,.006,afina=True,longe=.03,nome="racha")
p=A0+e*LB*.95; h=afx.find_nearest(p+Vector((-.02,.04,.0))); fio([h[0],h[0]+Vector((-.012,.020,-.030)),h[0]+Vector((-.004,.026,-.075)),h[0]+Vector((-.016,.022,-.115))],lambda t:.0062*(1-.5*t),"faixa",18,"faixa",6)
for o in list(sc.objects):
    if o.type=='MESH' and nome_(o)=="faixa" if (nome_:=lambda o:o.name.split(".")[0]) else False:
        if "Cor" not in o.data.color_attributes: colore(o,lambda v:FXB)
# ---------- unhas compridas: acha a ponta de cada dedo
for l,s in(("L",1),("R",-1)):
    W,T=B_["mao."+l]; d=(T-W).normalized(); q=(T-W).length/.128; co=[v.co for v in corpo.data.vertices if v.co.x*s>.3 and (v.co-W).dot(d)>.135*q]; ys=sorted(co,key=lambda c:c.y); y0,y1=ys[0].y,ys[-1].y; C=[y0+(y1-y0)*(i+.5)/4 for i in range(4)]
    for _ in range(12):
        G=[[] for _ in C]; [G[min(range(4),key=lambda i:abs(c.y-C[i]))].append(c) for c in co]; C=[sum(c.y for c in g)/len(g) if g else C[i] for i,g in enumerate(G)]
    pontas=[max(g,key=lambda c:(c-W).dot(d)) for g in G if g]; pol=[v.co for v in corpo.data.vertices if v.co.x*s>.3 and v.co.y<W.y-.045*q and .02*q<(v.co-W).dot(d)<.11*q]
    if pol: pontas.append(max(pol,key=lambda c:(c-W).dot(d)))
    print("PONTAS",l,[tuple(round(x,3) for x in p) for p in pontas])
    for p in pontas:
        n=Vector((s,0,.25)); n=(n-d*n.dot(d)).normalized(); c=p-d*.0085+n*.0030; A=[]
        for t in range(7): u=t/6; w=.0046*(1-u**2.2)+.0003; ce=c+d*(.0235*u)+n*(.0022*math.sin(u*2.2)-.0030*u*u); A.append(anel(base(ce,d,d.cross(n)),w,.0013*(1-.5*u)+.0002,8))
        loft("unha",A,"unha",tampa=True)
exec(open(A_+"/cabeca.py").read())
apaga(corpo,lambda v:v.co.z<.16)
print("PRONTO",len([o for o in sc.objects if o.type=='MESH']),sum(len(o.data.vertices) for o in sc.objects if o.type=='MESH')); bpy.ops.wm.save_as_mainfile(filepath=A_+"/pronto.blend")
