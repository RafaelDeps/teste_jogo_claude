"""Cabelo, barba e pelo em blocos grandes (014): poucas mechas grossas, com quina no meio e ponta afiada, pintadas em faixas largas."""
from comum import *
class Blocos:
    """arv: pele que o bloco nao atravessa. centro: de onde ele se afasta (ponto ou funcao do ponto). tons: (fundo, base, brilho) e, se houver, a cor da ponta."""
    def __init__(s,arv,centro,tons,mat="cabelo"): s.ar=arv; s.C=centro; s.t=[linear(c) for c in tons]; s.mat=mat; s.feitas=[]
    def fora(s,p,d):
        h=s.ar.find_nearest(p)
        if h[0] is None: return p
        k=(p-h[0]).dot(h[1]); return p if k>=d else p+h[1]*(d-k)
    def faz(s,pts,larg,esp,ponta=None,gira=0.0,cheia=.45,raiz=.55,folga=.004,n=22,quina=.55,luz=(.30,.16),torce=0.0,sulcos=1,corta=0.0,tom=0.0):
        """larg, esp: meia largura e altura. quina: onde fica a crista (0 meio, 1 beira). luz: altura e largura da faixa clara. corta: ponta quadrada (0 a 1)."""
        c=curva([s.fora(Vector(p),folga) if folga is not None else Vector(p) for p in pts],n); A=[]; T_=[]; q=quina*.6
        # Perfil: base chata, dois panos largos e uma crista; com sulcos, a crista se repete.
        per=[(-1,0),(-.62,-.42),(0,-.55),(.62,-.42),(1,0)]; cris=[]
        for k in range(sulcos): u=1-2*(k+.5)/sulcos; cris+=[(u*.8+q/sulcos,1-.35*u*u)]+([(u*.8-.8/sulcos,.52)] if k<sulcos-1 else [])
        per+=[(.80,.45)]+cris+[(-.80,.45)]; m=len(per)
        for i,p in enumerate(c):
            t=i/n; T=(c[min(n,i+1)]-c[max(0,i-1)]).normalized(); C=s.C(p) if callable(s.C) else s.C; N=p-C; N=N-T*N.dot(T); N=N.normalized() if N.length>1e-5 else T.orthogonal(); N=Matrix.Rotation(gira+torce*t,3,T)@N; B=T.cross(N)
            fim=(1-suave(cheia,1.0,t)**1.15*(1-corta)); w=larg*(raiz+(1-raiz)*suave(0,.35,t))*fim+.0003; e=esp*(.35+.65*suave(.0,.28,t))*(1-suave(cheia+.1,1,t)*(1-corta*.6))+.0003
            A.append([p+B*(w*x)+N*(e*y) for x,y in per]); T_+=[(t,x,y) for x,y in per]
        o=loft("bloco",A,s.mat,tampa=True); mod(o,'SUBSURF',levels=1); F,B_,L=s.t[:3]; Pz=s.t[3] if len(s.t)>3 else None
        # Depois de dividida, cada ponto acha a sua altura pela curva.
        kd=[(sum(a,Vector())/m) for a in A]; import mathutils; k=mathutils.kdtree.KDTree(n+1); [k.insert(x,i) for i,x in enumerate(kd)]; k.balance(); nor=[v.normal.copy() for v in o.data.vertices]
        def cor(v):
            _,i,_=k.find(v.co); T=(c[min(n,i+1)]-c[max(0,i-1)]).normalized(); t=max(0,min(1,i/n+(v.co-kd[i]).dot(T)/max(1e-6,(c[-1]-c[0]).length))); C=s.C(v.co) if callable(s.C) else s.C; fo=(v.co-C).normalized().dot(nor[v.index]); lad=nor[v.index].dot(T.cross((v.co-C).normalized()))
            q=mistura(F,B_,suave(-.35,.55,fo)*(.45+.55*suave(0,.30,t))); q=mistura(q,L,.75*max(0,1-abs(t-luz[0])/luz[1])*suave(.35,.85,fo+.25*lad)); q=mistura(q,L,.22*suave(.1,.8,lad)); q=tuple(x*(1+tom) for x in q)
            if ponta is not None and Pz: q=mistura(q,mistura(tuple(x*.55 for x in Pz),Pz,suave(-.2,.7,fo+.3*lad)),suave(ponta-.05,ponta+.05,t))
            return q
        colore(o,cor); s.feitas.append(o); return o
    def casco(s,G,tons=None):
        """Massa lisa por baixo, em grade de pontos: fecha os vaos entre os blocos."""
        def igual(r,n=12): return [Vector(r[int(q)]).lerp(Vector(r[min(len(r)-1,int(q)+1)]),q-int(q)) for q in((len(r)-1)*j/(n-1) for j in range(n))]
        if len(set(len(r) for r in G))>1: G=[igual(r) for r in G]   # colunas de tamanho diferente derrubam o Blender
        o=loft("casco",G,s.mat,fecha=False); F,B_=s.t[0],s.t[1]; colore(o,lambda v:mistura(F,B_,.35)); s.feitas.append(o); return o
    def junta(s,nome="cabelo"):
        ativo(s.feitas[0]); [f.select_set(True) for f in s.feitas]; bpy.ops.object.join(); o=bpy.context.view_layer.objects.active; o.name=o.data.name=nome; s.feitas=[]; return o
class Cranio:
    """Pontos em volta da cabeca: th em graus, 0 no alto, 90 na orelha esquerda da pessoa; fr de -1 (testa) a 1 (nuca)."""
    def __init__(s,cab,cy=.012,cz=.030): 
        T=cab.F["tam"]; V=cab.P; s.C=Vector((0,cy*T,cz*T)); s.ar=cab.ar; s.T=T
    def p(s,az,el,alto=0.0):
        """az: 0 na testa, 90 a esquerda da pessoa, 180 atras. el: 90 no alto."""
        a,e=math.radians(az),math.radians(el); d=Vector((math.sin(a)*math.cos(e),-math.cos(a)*math.cos(e),math.sin(e))); h=s.ar.ray_cast(s.C+d*.4,-d,.4); q=h[0] if h[0] else s.C+d*.09; return q+d*alto
def cacho(s,p,r,semente=0,achata=.78,tom=0.0):
    """Caracol gordo de cabelo crespo: bola achatada com dois sulcos em espiral."""
    p=s.fora(Vector(p),r*.35); C=s.C(p) if callable(s.C) else s.C; N=(p-C).normalized(); U=N.orthogonal().normalized(); U=Matrix.Rotation(semente*2.4,3,N)@U; W=N.cross(U); vs=[]; T_=[]; nu,nv=20,12
    for j in range(nv+1):
        b=math.pi*j/nv
        for i in range(nu):
            a=math.tau*i/nu; sul=.5+.5*math.cos(2*a+5.5*b); R=r*(.86+.18*sul); d=U*math.cos(a)*math.sin(b)+W*math.sin(a)*math.sin(b); vs.append(p+d*R+N*math.cos(b)*R*achata); T_.append((sul,math.cos(b)))
    o=obj("cacho",vs,[(j*nu+i,j*nu+(i+1)%nu,(j+1)*nu+(i+1)%nu,(j+1)*nu+i) for j in range(nv) for i in range(nu)],s.mat); F,B_,L=s.t[:3]
    def cor(v): sul,al=T_[v.index]; q=mistura(F,B_,suave(-.4,.5,al)*(.25+.75*sul)); q=mistura(q,L,.6*suave(.75,1,sul)*suave(.15,.8,al)); return tuple(x*(1+tom) for x in q)
    colore(o,cor); s.feitas.append(o); return o
Blocos.cacho=cacho
def barba(cab,k,tons,desce=.10,junta=.35,larg=.021,esp=.012,az0=84,el0=-6,n=6,frente=.012,casco=.007,mat="cabelo",miolo=True):
    """Barba cheia: massa colada na queixada e mechas longas que nascem na linha da face e descem para o meio.
    desce: comprimento abaixo do queixo. junta: quanto as pontas fecham no centro (0 reta, 1 em bico). el0: altura da costeleta."""
    T=cab.F["tam"]; b=Blocos(cab.ar,Vector((0,.01,-.05))*T,tons,mat); L1,L2,L3=cab.lab; ch=cab.chin
    def linha(a): # altura da linha da face em cada angulo: alta na costeleta, desce na bochecha, encosta no canto da boca
        t=abs(a)/az0; return -55+(el0+55)*suave(.50,1.0,t)**1.2
    G=[]
    for a in range(-az0,az0+1,8):
        e=linha(a) if abs(a)>17 else -58; G.append([k.p(a,e+(-78-e)*j/7,casco*suave(0,.25,j/7)) for j in range(8)])
    b.casco(G)
    for s in(1,-1):
        for i in range(n):
            t=1-i/(n-.35); a=s*(16+(az0-18)*t); e=linha(a); p0=k.p(a,e+1,.001); p1=k.p(a*.93,e-15-6*t,casco+.005); p2=k.p(a*.80,-62-6*(1-t),casco+.010); x=p2.x*(1-junta); z=(ch-desce*(1-.62*t))*T
            p3=Vector((x,p2.y-frente*(1-t),(p2.z+z)/2)); p4=Vector((x*(1-junta*.8),p2.y-frente*1.3*(1-t),z)); b.faz([p0,p1,p2,p3,p4],larg*T,esp*T,cheia=.55,raiz=.35,folga=.002,luz=(.30,.16),n=20,tom=.10*(i%2)-.05)
    if miolo:
        y=k.p(0,-60,casco+.012).y; b.faz([Vector((0,-.080,L3-.004))*T,Vector((0,-.092,L3-.022))*T,Vector((0,y/T-.006,ch-.03))*T,Vector((0,y/T-frente,ch-desce*.6))*T,Vector((0,y/T-frente,ch-desce*1.06))*T],larg*1.15*T,esp*1.25*T,cheia=.6,raiz=.5,folga=.002,luz=(.30,.15))
    return b
def bigode(cab,b,larg=.0125,esp=.0095,abre=.050,cai=.020,sobe=0.0):
    """Duas asas que saem de baixo do nariz. cai: quanto passa da boca. sobe: ponta virada para cima."""
    T=cab.F["tam"]; L1,L2,L3=cab.lab; v=lambda x,y,z:Vector((x,y,z))*T
    for s in(1,-1): b.faz([v(s*.003,-.099,L1+.011),v(s*.020,-.098,L1+.001),v(s*abre*.82,-.082,L2-cai*.5),v(s*abre,-.070,L2-cai)]+([v(s*(abre+.016),-.066,L2-cai+sobe)] if sobe else []),larg*T,esp*T,cheia=.45,folga=.002,luz=(.35,.2),n=18)
def argola(p,d,r,h,mat,nome="cordao",voltas=1,ry=None):
    """Anel de corda ou metal em volta de uma mecha. d: direcao da mecha."""
    d=Vector(d).normalized(); M=base(Vector(p),d); A=[]
    for i in range(9): t=i/8*2-1; k=(1-abs(t)**4)*.18; A.append(anel(base(Vector(p)+d*h*t,d),r*(.9+k+(.05*math.cos(i*math.pi) if voltas>1 else 0)),(ry or r)*(.9+k),18))
    return loft(nome,A,mat,tampa=True)
