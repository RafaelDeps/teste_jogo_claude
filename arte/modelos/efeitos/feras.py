"""Feras da Invocadora: lobo de raio, urso de gelo e a fera unica. Uso: blender -b --factory-startup -P arte/modelos/efeitos/feras.py
Cada fera e um punhado de partes soltas (tronco, cabeca, queixo, rabo e quatro pernas em duas partes), com a origem na junta.
Frente do modelo em -Y; o arquivo sai com a frente em -Z do jogo. Cor no vertice; alfa baixo e parte acesa."""
import os, sys, random
P=os.path.dirname(os.path.abspath(__file__))+"/"; sys.path.insert(0,P+"../lutadores/oficina")
import bpy
for o in list(bpy.data.objects): bpy.data.objects.remove(o)
from comum import *
from mathutils import noise
P=os.path.dirname(os.path.abspath(__file__))+"/"      # comum.py tem o P dele
cores({"x":"#ffffff"}); V=Vector; UP=V((0,0,1)); r_=random.Random(5); u_=r_.uniform; partes={}
def L(h): return linear(h)
def cor(o,f):
    """f(ponto, indice) -> (cor linear, quanto acende)."""
    at=o.data.color_attributes.new("Cor",'FLOAT_COLOR','POINT')
    for v in o.data.vertices: c,a=f(v.co,v.index); at.data[v.index].color=(*c,1-a)
    return o
def tubo(pts,raios,f,n=12,m=12,chato=1.0):
    """Membro arredondado ao longo dos pontos."""
    c=curva(pts,n); A=[]
    for i,p in enumerate(c):
        T=(c[min(n,i+1)]-c[max(0,i-1)]).normalized(); u=i/n*(len(raios)-1); k=min(int(u),len(raios)-2); r=raios[k]+(raios[k+1]-raios[k])*suave(0,1,u-k); A.append(anel(base(p,T,(1,0,0)),r*chato,r,m))
    return cor(loft("t",A,"x",tampa=True),f)
def tufo(p,n,rumo,comp,larg,tons,aceso=0.0,seg=3,m=4,grosso=.55):
    """Lasca de pelo: larga perto da base, ponta fina, tomba para `rumo`. tons: base e ponta."""
    d=(n*.55+rumo*.8).normalized(); e=(n*.05+rumo).normalized(); c=curva([p-n*larg*.35,p+d*comp*.5,p+d*comp*.55+e*comp*.5],seg); A=[]
    for i,q in enumerate(c):
        t=i/seg; T=(c[min(seg,i+1)]-c[max(0,i-1)]).normalized(); w=larg*(.75+.25*math.sin(math.pi*min(1,t*2)))*(1-t**1.6)+.0006; A.append(anel(base(q,T,T.cross(n) if T.cross(n).length>.05 else (1,0,0)),w,w*grosso,m))
    o=loft("p",A,"x",tampa=True); return cor(o,lambda v,i:(mistura(tons[0],tons[1],suave(.15,.95,min(1,(i//m)/seg))),aceso*suave(.3,1,(i//m)/seg)))
def espeto(a,b,r,tons,aceso=.0,m=5,giro=0.0):
    """Cristal de pontas retas."""
    a,b=V(a),V(b); T=(b-a).normalized(); M=lambda p:base(p,T,(.3,.9,.2)); A=[anel(M(a),r*.7,r*.7,m,fase=giro),anel(M(a.lerp(b,.55)),r,r*.85,m,fase=giro),anel(M(b),r*.04,r*.04,m,fase=giro)]
    o=loft("e",A,"x",tampa=True); bm=bmesh.new(); bm.from_mesh(o.data); bmesh.ops.split_edges(bm,edges=bm.edges); bm.to_mesh(o.data); bm.free(); [setattr(p,"use_smooth",False) for p in o.data.polygons]
    return cor(o,lambda v,i:(mistura(tons[0],tons[1],suave(.2,1,(v-a).dot(T)/(b-a).length)),aceso))
def pelar(o,quantos,rumo,comp,larg,tons,vale=lambda p,n:True,aceso=0.0,grosso=.55):
    """Cobre a malha de tufos, do ponto mais atras para o mais a frente. comp(p,n): comprimento."""
    fs=[(p.center.copy(),p.normal.copy(),p.area) for p in o.data.polygons]; tot=sum(f[2] for f in fs); feitos=[]; tent=0; dist=(tot/quantos)**.5*.72; r=[]
    while len(feitos)<quantos and tent<quantos*30:
        tent+=1; x=u_(0,tot)
        for c,n,a in fs:
            x-=a
            if x<=0: break
        c=c+V((u_(-1,1),u_(-1,1),u_(-1,1)))*dist*.3
        if not vale(c,n) or any((c-q).length<dist for q in feitos): continue
        feitos.append(c); k=u_(.8,1.25); d=rumo(c,n); d=(d-n*d.dot(n)*.7+V((u_(-1,1),u_(-1,1),u_(-1,1)))*.18).normalized(); t=tons(c) if callable(tons) else tons
        r.append(tufo(c,n,d,comp(c,n)*k,larg*u_(.85,1.2),t,aceso,grosso=grosso))
    return r
def parte(nome,objs,origem):
    ativo(objs[0]); [o.select_set(True) for o in objs]; bpy.ops.object.join(); o=bpy.context.view_layer.objects.active; o.name=o.data.name=nome; o.data.transform(Matrix.Translation(-V(origem))); o.location=V(origem); partes[nome]=o; return o
def zigue(pts,larg,tons,aceso=1.0,alto=.012):
    """Raio: tira quebrada, acesa, sobre o corpo."""
    pts=[V(p) for p in pts]; vs=[];fs=[]
    for i,p in enumerate(pts):
        T=(pts[min(len(pts)-1,i+1)]-pts[max(0,i-1)]).normalized(); w=larg*(1-abs(2*i/(len(pts)-1)-1)**2*.75); N=V((1 if p.x>0 else -1,0,.5)).normalized() if abs(p.x)>.02 else UP; B=T.cross(N).normalized(); vs+=[p-B*w,p+N*alto,p+B*w]
        if i: b=3*i; fs+=[(b-3,b-2,b+1,b),(b-2,b-1,b+2,b+1)]
    return cor(obj("z",vs,fs,"x",liso=False),lambda v,i:(tons[1] if i%3==1 else tons[0],aceso))
def fera(nome,K,Q):
    """K: medidas. Q: cores."""
    pelo=lambda a,b:(L(a),L(b)); BASE=lambda v,i:(L(Q["fundo"]),0.0); E=K.get("esc",1.0); s_=lambda *p:V(p); costas=lambda p,n:V((n.x*.3,1,-.35)); 
    qd,ba,pe,pn=[s_(*p) for p in K["espinha"]]; Rq,Rb,Rp,Rn=K["raios"]; cab=s_(*K["cabeca"]); foc=s_(*K["focinho"]); ES=K["pelo"]
    # ---- tronco
    t=tubo([qd+V((0,Rq*.8,-.02)),qd,ba,pe,pn,cab],[Rq*.35,Rq,Rb,Rp,Rn,Rn*.72],BASE,16,14,K.get("largo",1.0)); T=[t]
    juba=lambda p:suave(ba.y+.1,pe.y,p.y)*suave(cab.z-Rp*2.2,cab.z-Rp*.6,p.z)
    T+=pelar(t,K["tufos"],costas,lambda p,n:ES*(1+K["juba"]*juba(p)+.3*max(0,-n.z)),K["largura"],lambda p:pelo(Q["pelo"],Q["ponta"]) if juba(p)>.35 or u_(0,1)<.35 else pelo(Q["fundo"],Q["pelo"]))
    # Barriga e peito mais claros.
    T+=pelar(t,int(K["tufos"]*.22),lambda p,n:V((0,.6,-1)),lambda p,n:ES*1.25,K["largura"]*.9,pelo(Q["claro2"],Q["claro"]),lambda p,n:n.z<-.35 and p.y<ba.y+.15 or (n.y<-.4 and p.z<cab.z-.05 and p.y<pe.y))
    # ---- cabeca: cranio, focinho, orelhas, testa, olhos, dentes de cima
    r=K["cranio"]; f=(foc-cab).normalized(); lado=V((1,0,0)); ci=f.cross(lado)*-1; ci=ci if ci.z>0 else -ci; lf=K["focinho_largo"]; H=[]
    meio=cab+f*r*1.05; H.append(tubo([cab-f*r*.7,cab+f*r*.2,meio,meio.lerp(foc,.55),foc],[r*.7,r*1.05,r*.88,lf*1.05,lf*.72],lambda v,i:(mistura(L(Q["pelo"]),L(Q["focinho"]),suave(.0,.8,(v-meio).dot(f)/(foc-meio).length)),0),14,12,1.02))
    H.append(cor(loft("n",[anel(base(foc+f*(lf*x)+ci*lf*.30,f,(1,0,0)),lf*y,lf*y*.8,10) for x,y in((-.55,.35),(-.15,.62),(.12,.55),(.24,.2))],"x",tampa=True),lambda v,i:(L(Q["nariz"]),0)))
    olho=meio+f*r*.22+ci*r*.42
    for s in(1,-1):
        a=cab+lado*s*r*.62+ci*r*.62-f*r*.15; b=a+(lado*s*K["orelha_abre"]+ci-f*.25).normalized()*K["orelha"]; nn=(f+lado*s*.35).normalized(); B=(b-a).normalized().cross(nn).normalized()
        A=[]; w=K["orelha_larga"]
        for i in range(6):
            k=i/5; c=a.lerp(b,k)-f*(.10*K["orelha"]*math.sin(k*2)); ww=w*(1-k**K["orelha_ponta"])+.002; A.append([c+B*ww,c+nn*ww*.20,c-B*ww,c-nn*ww*.55])
        H.append(cor(loft("o",A,"x",tampa=True),lambda v,i:(L(Q["orelha"]) if i%4==1 else L(Q["pelo"]),0)))
        p=olho+lado*s*r*.60+f*r*.10
        # Olho em corte, sem pupila: so luz. Sobrancelha pesada por cima.
        d=(f*.75+lado*s*.65).normalized(); X=(lado*s*.8+ci*.55).normalized(); X=(X-d*X.dot(d)).normalized(); Y=d.cross(X); w=r*.34; h=r*.17
        H.append(cor(obj("i",[p-X*w,p+Y*h+d*r*.10,p+X*w,p-Y*h*.8+d*r*.10,p+d*r*.16],[(0,1,4),(1,2,4),(2,3,4),(3,0,4)],"x",liso=False),lambda v,i:(L(Q["olho"]),1.0)))
        H.append(tubo([p-X*w*1.2+ci*r*.14+d*r*.02,p+ci*r*.30+d*r*.10,p+X*w*1.5+ci*r*.36],[r*.07,r*.12,r*.05],lambda v,i:(L(Q["fundo"]),0),6,8))
        for k in range(5): x=k/4; q=meio.lerp(foc,.18+.74*x)+lado*s*lf*(1.0-.22*x)-ci*lf*.42; c=K["dente"]*(1.9 if k==4 else .8+.3*(k%2)); H.append(espeto(q+ci*c*.25,q-ci*c+f*c*.15,c*.27,(L(Q["dente"]),L("#ffffff")),.15,4))
        # Bochecha em leque.
        for k in range(6):
            g=-.9+.38*k; q=cab+lado*s*r*.80+f*r*.05+ci*r*math.sin(g)*.8; H.append(tufo(q,lado*s,(-f*1.0+ci*math.sin(g)*.7+lado*s*.35).normalized(),K["bochecha"]*u_(.85,1.15),K["largura"]*.95,pelo(Q["pelo"],Q["claro"] if k<3 else Q["ponta"])))
    H+=pelar(H[0],int(K["tufos"]*.16),lambda p,n:-f+V((n.x*.4,0,0)),lambda p,n:ES*.62,K["largura"]*.62,pelo(Q["pelo"],Q["ponta"]),lambda p,n:(p-meio).dot(f)<r*.1 and n.dot(ci)>-.3)
    Hx=K.get("chifre",lambda *a:[])(cab,f,ci,r); H+=Hx
    # ---- queixo
    q0=cab+f*r*.55-ci*r*.42; q1=foc-ci*lf*.95-f*lf*.35; J=[tubo([q0-f*r*.3,q0,q0.lerp(q1,.55),q1],[lf*.6,lf*.80,lf*.72,lf*.45],lambda v,i:(L(Q["focinho"]),0),8,10,1.05)]
    for s in(1,-1):
        for k in range(4): x=k/3; q=q0.lerp(q1,.35+.6*x)+lado*s*lf*(.68-.2*x)+ci*lf*.35; c=K["dente"]*(1.5 if k==3 else .75); J.append(espeto(q-ci*c*.2,q+ci*c,c*.26,(L(Q["dente"]),L("#ffffff")),.15,4))
    for k in range(5): q=q0.lerp(q1,.1+.6*k/4)-ci*lf*.5; J.append(tufo(q,-ci,(-ci*.8-f*.5).normalized(),K["bochecha"]*u_(.5,.8),K["largura"]*.7,pelo(Q["claro2"],Q["claro"])))
    # ---- pernas: em cima gordas de pelo, embaixo secas, pata larga com garra
    for lt,pts,grs in(("f",K["frente"],K["perna_f"]),("t",K["tras"],K["perna_t"])):
        for s,sn in((-1,"e"),(1,"d")):      # a frente do jogo troca os lados
            sx=-s; p=[V((q[0]*sx,q[1],q[2])) for q in pts]; R=grs; ini,joe=p[0],p[1]
            U=[tubo([ini+V((0,0,R[0]*.4)),ini,joe],[R[0]*.6,R[0],R[1]],BASE,8,10)]; U+=pelar(U[0],K["tufos_perna"],lambda c,n:V((n.x*.2,.55,-.8)),lambda c,n:ES*.95,K["largura"]*.9,lambda c:pelo(Q["pelo"],Q["ponta"]) if u_(0,1)<.55 else pelo(Q["fundo"],Q["pelo"]),lambda c,n:n.x*sx>-.5)
            parte(f"{nome}_coxa_{lt}{sn}",U,ini)
            pata=p[-1]; W=[tubo([joe]+p[2:-1]+[pata+V((0,.02*E,R[3]*.5))],[R[1]*1.02]+[R[2]]*(len(p)-3)+[R[2],R[3]*.8],lambda v,i:(L(Q["canela"]),0),10,10)]
            pw=R[3]; W.append(tubo([pata+V((0,pw*.7,pw*.30)),pata+V((0,0,pw*.48)),pata+V((0,-pw*.95,pw*.32))],[pw*.55,pw*.95,pw*.62],lambda v,i:(L(Q["pata"]),0),8,12,1.12))
            for k in range(4): x=(k-1.5)*pw*.50; a=pata+V((x,-pw*1.05,pw*.36)); W.append(tubo([a+V((0,pw*.35,.0)),a,a+V((0,-pw*.28,-pw*.10))],[pw*.24,pw*.30,pw*.18],lambda v,i:(L(Q["pata"]),0),5,8)); W.append(espeto(a+V((0,-pw*.25,pw*.06)),a+V((x*.10,-pw*.25-K["garra"],-pw*.22)),pw*.13,(L(Q["garra"]),L("#ffffff")),Q.get("garra_acesa",.2),4))
            W+=pelar(W[0],int(K["tufos_perna"]*.55),lambda c,n:V((n.x*.2,.5,-1)),lambda c,n:ES*.62,K["largura"]*.62,pelo(Q["canela"],Q["ponta"]),lambda c,n:c.z>pata.z+pw*1.1)
            W+=K.get("canela_extra",lambda *a:[])(joe,p,sx,pw,lt)
            parte(f"{nome}_canela_{lt}{sn}",W,joe)
    # ---- rabo
    rb=[V(q) for q in K["rabo"]]; X=[tubo(rb,[K["rabo_g"]*.5,K["rabo_g"],K["rabo_g"]*.3],BASE,8,8)]; X+=pelar(X[0],K["tufos_rabo"],lambda c,n:(rb[-1]-rb[0]).normalized()+n*.3,lambda c,n:ES*1.35,K["largura"],lambda c:pelo(Q["pelo"],Q["ponta"]) if (c-rb[0]).length<(rb[-1]-rb[0]).length*.6 else pelo(Q["claro2"],Q["claro"]))
    T+=K.get("extra",lambda *a:[])(qd,ba,pe,pn,cab)
    parte(nome+"_tronco",T,pe.lerp(qd,.5)); parte(nome+"_cabeca",H,cab-f*r*.3); parte(nome+"_queixo",J,q0-f*r*.3); parte(nome+"_rabo",X,rb[0])
# ---------- lobo de raio: seco, orelhudo, lombo espetado; raios amarelos correm pelo corpo
RA=(L("#ffb800"),L("#fff6b0"))
def raios_lobo(qd,ba,pe,pn,cab,k=1.0):
    r=[]
    for i in range(9):
        t=i/8; c=curva([qd,ba,pe,pn],16)[int(t*16)]; al=(.10+.17*math.sin(math.pi*(.25+.7*t)))*k; r.append(espeto(c+UP*(.10+.10*t)*k,c+UP*((.12+.12*t)*k+al)+V((0,.16*k,0)),.030*k,RA,1.0,4,i))
    for s in(1,-1):
        X=.17*k; r.append(zigue([(s*(X*.95),pe.y-.05,pe.z+.16*k),(s*(X+.11*k),pe.y+.06*k,pe.z+.02*k),(s*(X+.05*k),pe.y+.12*k,pe.z+.10*k),(s*(X+.06*k),ba.y+.02*k,ba.z-.02*k),(s*(X+.01*k),ba.y+.02*k,ba.z+.08*k),(s*(X+.02*k),qd.y-.12*k,qd.z-.04*k)],.030*k,RA)); 
    return r
def raio_canela(joe,p,sx,pw,lt):
    b=p[-2]; return [zigue([joe+V((sx*pw*.95,-.01,-.02)),joe.lerp(b,.45)+V((sx*pw*1.0,-.05,0)),joe.lerp(b,.55)+V((sx*pw*1.0,.03,0)),b+V((sx*pw*.95,-.02,-.02))],pw*.24,RA)]
LOBO=dict(espinha=((0,.60,.86),(0,.12,.81),(0,-.36,.90),(0,-.56,1.04)),raios=(.150,.125,.215,.165),cabeca=(0,-.74,1.22),focinho=(0,-1.17,1.08),pelo=.17,juba=.95,tufos=190,largura=.036,cranio=.135,focinho_largo=.060,
  orelha=.27,orelha_abre=.32,orelha_larga=.066,orelha_ponta=1.4,dente=.040,bochecha=.17,frente=((.145,-.42,.80),(.165,-.32,.47),(.160,-.38,.22),(.160,-.45,0)),tras=((.135,.56,.82),(.165,.40,.50),(.165,.70,.29),(.165,.60,0)),
  perna_f=(.105,.066,.040,.058),perna_t=(.130,.074,.040,.058),garra=.055,tufos_perna=22,rabo=((0,.70,.92),(0,1.00,.94),(0,1.32,.78)),rabo_g=.060,tufos_rabo=30,extra=raios_lobo,canela_extra=raio_canela)
fera("lobo",LOBO,dict(fundo="#1c1a3a",pelo="#33306e",ponta="#7d86e8",claro="#d9e0ff",claro2="#6c74b8",focinho="#4b4c8e",nariz="#0d0c18",orelha="#8f7bd0",olho="#fff08a",dente="#fff3c4",canela="#2a285c",pata="#3b3a7c",garra="#ffd23a",garra_acesa=.9))
# ---------- urso de gelo: massa branca, placas de gelo nas costas e nos bracos
GE=(L("#4aa8e0"),L("#e8fbff"))
def gelo_urso(qd,ba,pe,pn,cab,k=1.0):
    r=[]
    for i in range(20):
        t=.18+.75*u_(0,1); s=(-1)**i; c=curva([qd,ba,pe,pn],20)[int(t*20)]; g=s*u_(.05,.85); d=V((math.sin(g),0,math.cos(g))); R=.40*k*(.85+.25*math.sin(math.pi*t)); a=c+d*R*.75; r.append(espeto(a,a+d*u_(.26,.50)*k*(1.2-abs(g)*.5)+V((0,u_(.06,.22)*k,0)),u_(.065,.115)*k,GE,.22,6,i))
    return r
def gelo_canela(joe,p,sx,pw,lt):
    if lt=="t": return []
    r=[]; b=p[-2]
    for i in range(5): a=joe.lerp(b,.05+.22*i)+V((sx*pw*.62,-pw*.25,0)); r.append(espeto(a,a+V((sx*.10,.02,.18-.02*i)),.050,GE,.22,5,i))
    return r
URSO=dict(espinha=((0,.72,1.02),(0,.12,1.06),(0,-.48,1.18),(0,-.74,1.24)),raios=(.36,.40,.44,.30),largo=1.08,cabeca=(0,-1.00,1.26),focinho=(0,-1.42,1.10),pelo=.21,juba=.35,tufos=260,largura=.056,cranio=.215,focinho_largo=.105,
  orelha=.12,orelha_abre=1.0,orelha_larga=.080,orelha_ponta=3.0,dente=.052,bochecha=.20,frente=((.30,-.56,1.00),(.36,-.46,.56),(.36,-.52,.24),(.36,-.58,0)),tras=((.28,.68,.92),(.33,.52,.52),(.33,.72,.24),(.33,.62,0)),
  perna_f=(.225,.165,.130,.135),perna_t=(.24,.165,.115,.125),garra=.12,tufos_perna=30,rabo=((0,1.06,1.10),(0,1.14,1.09),(0,1.22,1.04)),rabo_g=.07,tufos_rabo=9,extra=gelo_urso,canela_extra=gelo_canela)
fera("urso",URSO,dict(fundo="#7fa6c4",pelo="#b9d6ea",ponta="#f4fbff",claro="#ffffff",claro2="#a9cbe2",focinho="#dcecf6",nariz="#1c2a3a",orelha="#6f96b6",olho="#7af0ff",dente="#fffbe8",canela="#9fc2da",pata="#cfe4f2",garra="#8fe0ff",garra_acesa=.35))
# ---------- fera unica: corpo de urso, cara e lombo de lobo, galhada de gelo com raio por dentro
def galhada(cab,f,ci,r):
    o=[]
    for s in(1,-1):
        a=cab+V((s*r*.45,0,0))+ci*r*.75-f*r*.2; X=V((s,0,0)); pts=[a,a+X*.24+ci*.22-f*.05,a+X*.50+ci*.55-f*.20,a+X*.52+ci*.98-f*.10]
        for i in range(3): o.append(espeto(pts[i]-(pts[i+1]-pts[i])*.12,pts[i+1]+(pts[i+1]-pts[i])*(.18 if i<2 else 0),.075-.018*i,GE,.3,6,i))
        for i,(b,d,c) in enumerate(((pts[1],X*.1+ci*.7+f*.75,.34),(pts[2],X*.75+ci*.45+f*.1,.38),(pts[2].lerp(pts[3],.5),-X*.35+ci*.8+f*.3,.30),(pts[1].lerp(pts[2],.5),X*.9+ci*.1-f*.1,.24))): o.append(espeto(b,b+V(d).normalized()*c,.050,GE,.3,5,i))
        o.append(zigue([a+f*.05,pts[1]+f*.07,pts[1].lerp(pts[2],.5)+f*.05+ci*.04,pts[2]+f*.06,pts[3]+f*.03],.022,RA))
    return o
UNICA=dict(espinha=((0,1.00,1.46),(0,.18,1.42),(0,-.70,1.72),(0,-1.06,1.92)),raios=(.42,.42,.62,.44),largo=1.05,cabeca=(0,-1.42,2.06),focinho=(0,-2.12,1.80),pelo=.34,juba=.85,tufos=300,largura=.082,cranio=.29,focinho_largo=.135,
  orelha=.42,orelha_abre=.75,orelha_larga=.12,orelha_ponta=1.5,dente=.092,bochecha=.36,frente=((.40,-.80,1.42),(.47,-.62,.84),(.46,-.72,.36),(.46,-.82,0)),tras=((.36,.94,1.36),(.44,.70,.84),(.44,1.10,.42),(.44,.96,0)),
  perna_f=(.30,.20,.135,.175),perna_t=(.33,.20,.125,.165),garra=.17,tufos_perna=30,rabo=((0,1.32,1.56),(0,1.90,1.66),(0,2.50,1.36)),rabo_g=.13,tufos_rabo=34,chifre=galhada,
  extra=lambda *a:raios_lobo(*a,k=2.1)+gelo_urso(*a,k=1.15),canela_extra=lambda *a:raio_canela(*a)+gelo_canela(*a),esc=1.7)
fera("unica",UNICA,dict(fundo="#1b2148",pelo="#3a4a94",ponta="#a9d4ff",claro="#ffffff",claro2="#7fa8dc",focinho="#5b72b8",nariz="#0b0e1c",orelha="#8f9be0",olho="#fff08a",dente="#fff6d8",canela="#2b3a78",pata="#4c62a8",garra="#9fe8ff",garra_acesa=.6))
# ---------- coleira de sino, na medida do pescoco do lobo
def coleira():
    r=[]; C,B=(L("#8a5634"),L("#5a3420")),(L("#f0b040"),L("#ffe7a0")); A=[]
    for i in range(33): a=math.tau*(i%32)/32; d=V((math.cos(a),math.sin(a),0)); A.append([d*(.20+x)+UP*z for x,z in((0,-.045),(.022,-.035),(.028,0),(.022,.035),(0,.045),(-.012,0))])
    r.append(cor(loft("c",A,"x",fecha=True),lambda v,i:(C[1] if i%6 in(0,4,5) else C[0],0)))
    for i in range(10): a=math.tau*i/10; d=V((math.cos(a),math.sin(a),0)); r.append(espeto(d*.215,d*.265,.020,B,.1,4,i))
    for i in range(4):
        a=math.tau*i/4+.3; d=V((math.cos(a),math.sin(a),0)); c=d*.262-UP*.045; r.append(cor(loft("s",[anel(base(c-UP*h,UP,(1,0,0)),q,q,12) for h,q in((0,.004),(.004,.018),(.030,.032),(.056,.045),(.064,.050),(.058,.036),(.030,.018))],"x",tampa=True),lambda v,i:(mistura(B[0],B[1],.5+.5*math.sin(i*1.3)),.1)))
    parte("coleira",r,(0,0,0))
coleira()
if "--" in sys.argv: bpy.ops.wm.save_as_mainfile(filepath=sys.argv[-1])
G=Matrix.Rotation(math.pi,4,'Z')
for n,o in partes.items():
    o.data.transform(G); o.location=G@o.location; o.data.materials.clear(); bm=bmesh.new(); bm.from_mesh(o.data); bmesh.ops.triangulate(bm,faces=bm.faces); bmesh.ops.dissolve_degenerate(bm,dist=.0005,edges=bm.edges); bm.to_mesh(o.data); bm.free(); o.data.validate(clean_customdata=False); ca=o.data.color_attributes; ca.active_color=ca["Cor"]; ca.render_color_index=0
    while o.data.uv_layers: o.data.uv_layers.remove(o.data.uv_layers[0])
# Tronco e pernas quase somem debaixo do pelo: o que nao se ve sai, e o resto encolhe onde faz menos falta.
from mathutils.bvhtree import BVHTree
def enxuga(o,alvo):
    bm=bmesh.new(); bm.from_mesh(o.data); bm.normal_update(); bvh=BVHTree.FromBMesh(bm); raios=[(0,0)]+[(a,k*math.tau/n) for a,n in((.45,5),(.9,7),(1.25,9)) for k in range(n)]; vista=set()
    for f in bm.faces:
        n=f.normal; u=n.orthogonal().normalized(); w=n.cross(u); p=f.calc_center_median()+n*.0008
        if any(bvh.ray_cast(p,n*math.cos(a)+(u*math.cos(q)+w*math.sin(q))*math.sin(a),.12)[0] is None for a,q in raios): vista.add(f)
    antes=len(bm.faces); bmesh.ops.delete(bm,geom=[f for f in bm.faces if f not in vista],context='FACES'); n=len(bm.faces); bm.to_mesh(o.data); bm.free()
    if n>antes*alvo: m=o.modifiers.new("d",'DECIMATE'); m.ratio=antes*alvo/n; ativo(o); bpy.ops.object.modifier_apply(modifier="d")
    o.data.validate(clean_customdata=False)
for n,o in partes.items(): enxuga(o,.63 if "tronco" in n or "coxa" in n else .735)
import collections; q=collections.Counter()
for n,o in partes.items(): q[n.split("_")[0]]+=len(o.data.polygons)
print("FERAS",dict(q)); ativo(partes["coleira"]); [o.select_set(True) for o in partes.values()]
bpy.ops.export_scene.gltf(filepath=P+"feras.glb",export_format='GLB',use_selection=True,export_vertex_color='ACTIVE',export_all_vertex_colors=False,export_animations=False,export_materials='NONE',export_yup=True)
