"""Cabelo em panos largos de mecha para quem usa preso, puxado ou em cachos. A mesma lista vira o cabelo cheio (textura) e o leve (jogo).
Cada lutador tem um cabelo_novo.py com mechas(corpo) -> [(caminho, meia largura, grossura, tom)] e TONS=(sombra, meio, claro, luz)."""
import sys, os, json; sys.path[:0]=[os.path.dirname(os.path.abspath(__file__))]
from comum import *
import random, bmesh
from mathutils import noise
V=Vector
class Cabeca:
    """C: centro do cranio. linha: [(angulo a partir da frente, altura onde o cabelo nasce)], igual dos dois lados."""
    def __init__(s,corpo,C,linha): s.ar=arvore(corpo); s.C=V(C); s.linha=linha
    def alto(s,az):
        a=abs((az+180)%360-180)
        for (a0,z0),(a1,z1) in zip(s.linha[:-1],s.linha[1:]):
            if a<=a1: return z0+(z1-z0)*(a-a0)/(a1-a0)
        return s.linha[-1][1]
    def nasce(s,az,sobe=0.):
        """Ponto da pele na linha do cabelo, nesse angulo."""
        a=math.radians(az); d=V((math.sin(a),-math.cos(a),0)); o=V((s.C.x,s.C.y,s.alto(az)+sobe)); h=s.ar.ray_cast(o+d*.5,-d)[0]; return h or o+d*.07
    def toca(s,d):
        d=d.normalized(); h=s.ar.ray_cast(s.C+d*.5,-d,.49)[0]      # sem limite passa do centro e acha o outro lado do cranio
        if h and (h-s.C).length>.165: h=s.ar.ray_cast(s.C+d*.13,-d,.12)[0]      # parou no ombro: tenta de perto, sem passar do centro
        return h
    def pele(s,d,f=0.): d=d.normalized(); return (s.toca(d) or s.C+d*.09)+d*f
    def puxa(s,az,fim,alturas,sobe=0.,ate=.93):
        """Nasce na linha, segue o cranio e termina no no: caminho curto por cima da cabeca, na altura pedida em cada trecho."""
        p=s.nasce(az,sobe); d0,d1=(p-s.C).normalized(),(V(fim)-s.C).normalized(); n=len(alturas); P=[p]
        for i,f in enumerate(alturas): P.append(s.pele(d0.slerp(d1,ate*(i+1)/(n+.6)),f))
        P.append(V(fim)); return P
    def leque(s,n,fim,f,g,tom,cobre=1.35,gira=0.,varia=None,ate=.90,frente=None,eixo=None,sobe=False):
        """n mechas repartidas por igual em volta do no: cada uma segue o cranio da linha do cabelo ate `fim`, com a largura que falta ate a vizinha.
        f(t,frente) = altura sobre a pele. Reparte pelo no e nao pelo angulo da testa: pelo angulo sobra buraco no alto."""
        E=(V(eixo) if eixo else V(fim)-s.C).normalized(); X=E.orthogonal().normalized(); X=(V((1,0,0))-E*E.x).normalized(); Y=E.cross(X); L=[]
        for i in range(n):
            a=math.tau*(i+gira)/n; u=X*math.cos(a)+Y*math.sin(a); d=lambda th:E*math.cos(th)+u*math.sin(th); th0=None
            for k in range(170):
                th=math.radians(178-k); p=s.toca(d(th))
                if p is None or (p-s.C).length<.075: continue      # pele de dentro da boca nao conta
                q=p-s.C; az=math.degrees(math.atan2(q.x,-q.y))
                if p.z>=s.alto(az)+(varia(i) if varia else 0): th0=th; break
            if th0 is None or th0<.35: continue
            fr=max(0,math.cos(math.radians(az))); fr=fr if p.z>s.C.z else 0
            if frente is not None and fr<frente: continue
            P=[];W=[]; m=7
            for j in range(m):
                t=j/m*ate; th=th0*(1-t)
                if j and s.toca(d(th)) is None: continue      # debaixo da nuca o raio nao acha pele: sem isso a mecha faz um gancho
                pt=s.pele(d(th),f(t,fr) if j else -.0015)
                if sobe and j and pt.z<P[-1].z+.002: continue      # cabelo preso no alto so sobe
                P.append(pt); W.append(math.sin(th)*.095*math.pi/n*cobre+.0022)
            P.append(V(fim)); W.append(.0045); L.append((P,W,g,tom(i)))
        return L
    def solta(s,L,pula=2,longe=.05):
        """Nada entra na pele."""
        n=[]
        for P,w,g,*r in L:
            c=curva(P,14)
            for i,p in enumerate(c):
                if i<pula: continue
                h,nn,_,dist=s.ar.find_nearest(p)
                if h:
                    k=(p-h).dot(nn); f=g*.75+.002
                    if k<f and dist<longe:
                        nn=V((nn.x,nn.y,max(nn.z,-.15))).normalized(); c[i]=p+nn*(f-k)      # na nuca a pele olha para baixo: empurra para tras, nao para o pescoco
            for _ in range(2): c=[c[0]]+[(c[i-1]+c[i]*2+c[i+1])/4 for i in range(1,len(c)-1)]+[c[-1]]
            n.append((c,w,g,*r))
        return n
class Rosto:
    """Pontos do desenho de frente (casa_rosto.py) em cima da pele do modelo pronto."""
    def __init__(s,corpo,pasta): s.ar=arvore(corpo); s.F=json.load(open(pasta+"/pontos.json"))["frente"]; q=json.load(open(pasta+"/quadro_rosto.json")); s.k,s.z=q["k"],q["z"]
    def xz(s,*ids): n=len(ids); return sum((s.F[i][0]-512)*s.k for i in ids)/n, sum(s.z-(s.F[i][1]-512)*s.k for i in ids)/n
    def em(s,x,z,f=0.):
        h,n,_,_=s.ar.ray_cast(V((x,-.6,z)),V((0,1,0)),.6); return h+n*f if h else V((x,-.10,z-f))
def sobrancelhas(R,larg=1.15,gros=.0046,fios=4,cauda=0.,tom=.0,semente=2):
    """Sobrancelha com corpo, por cima da pintada: uma tira cheia na curva do desenho e fios grossos que saem dela."""
    r=random.Random(semente); L=[]
    for s,cima,baixo in((-1,(107,66,105,63,70),(55,65,52,53,46)),(1,(336,296,334,293,300),(285,295,282,283,276))):
        P=[];W=[]
        for a,b in zip(cima,baixo): x0,z0=R.xz(a); x1,z1=R.xz(b); P.append(((x0+x1)/2,(z0+z1)/2)); W.append(max(.0022,(z0-z1)/2*larg))
        W[0]*=.95; W[-1]*=.55; x,z=P[-1]; P.append((x+s*(.004+cauda),z-.003-cauda*.6)); W.append(.0010); x,z=P[0]; P.insert(0,(x-s*.0025,z-.0008)); W.insert(0,W[0]*.7)
        Q=[R.em(x,z,gros*.35) for x,z in P]
        for i in range(1,len(Q)): Q[i].y=min(Q[i].y,Q[i-1].y+.55*abs(Q[i].x-Q[i-1].x)+.0006)      # na tempora a pele foge: a ponta nao vai atras
        L.append((Q,W,gros,tom))
        for i in range(fios):
            t=.10+.52*i/max(1,fios-1); j=t*(len(P)-2); a=int(j); f=j-a; x,z=[P[a][k]*(1-f)+P[a+1][k]*f for k in(0,1)]; w=W[a]; c=.010+.004*t
            L.append(([R.em(x-s*.003,z-w*.55,gros*.5),R.em(x+s*c*.4,z+w*.30,gros*1.05),R.em(x+s*c,z+w*(1.15-.9*t),gros*.75)],.0021,.0026,tom+r.uniform(-.05,.16)))
    return L
def argola(nome,mat,c,eixo,r,h,n=22,m=7):
    """Anel grosso e redondo, virado para `eixo`."""
    M=base(V(c),V(eixo),(0,1,0)); vs=[M@V(((r+h*.45*math.cos(math.tau*j/m))*math.cos(math.tau*i/n),(r+h*.45*math.cos(math.tau*j/m))*math.sin(math.tau*i/n),h*.5*math.sin(math.tau*j/m))) for j in range(m) for i in range(n)]
    return obj(nome,vs,[(j*n+i,j*n+(i+1)%n,((j+1)%m)*n+(i+1)%n,((j+1)%m)*n+i) for j in range(m) for i in range(n)],mat)
def tiras(L,leve=False,C=(0,-.01,1.70),na=(8,34),nl=(6,36),raiz=.55,ponta=.58):
    """Lista de mechas -> (pontos, faces, dados para a cor). C: de onde o cabelo se afasta."""
    vs=[];fs=[];dd=[]; na,nl=(na[0],nl[0]) if leve else (na[1],nl[1]); C=V(C)
    for m,(c0,w,g,tom) in enumerate(L):
        c=curva(c0,na); ini=len(vs)
        for i,p in enumerate(c):
            t=i/na; T=(c[min(na,i+1)]-c[max(0,i-1)]).normalized(); fora=p-C; N=fora-T*fora.dot(T); N=N.normalized() if N.length>1e-5 else T.orthogonal().normalized(); X=T.cross(N)
            w_=w if not isinstance(w,list) else w[min(len(w)-2,int(t*(len(w)-1)))]*(1-(t*(len(w)-1)-min(len(w)-2,int(t*(len(w)-1)))))+w[min(len(w)-2,int(t*(len(w)-1)))+1]*(t*(len(w)-1)-min(len(w)-2,int(t*(len(w)-1)))); lar=w_ if isinstance(w,list) else 0.
            if isinstance(w,list): lar*=.30+.70*suave(0,.16,t)
            else: lar=w*(raiz+(1-raiz)*suave(0,.25,t))*(1-suave(ponta,1.0,t)**1.4*.93)
            gr=g*(.25+.75*suave(0,.2,t))*(1-suave(ponta,1,t)*.80)
            for k in range(nl):
                a=math.tau*(k+(.5 if leve else 0))/nl; x,y=math.cos(a),math.sin(a); y2=y*(1 if y>0 else .45); s=0.
                if not leve: s=(noise.noise(V((x*6.5,m*3.1,t*.9)))*.55+noise.noise(V((x*17,m*5.3,t*1.7)))*.30)*(y>-.2); y2+=s*.55*suave(0,.15,t)
                vs.append(p+X*(x*lar*(.985 if leve else 1))+N*(y2*gr-x*x*gr*.35*(1.06 if leve else 1))); dd.append((t,x,y,s,tom))
        for i in range(na):
            for k in range(nl): fs.append((ini+i*nl+k,ini+i*nl+(k+1)%nl,ini+(i+1)*nl+(k+1)%nl,ini+(i+1)*nl+k))
        fs.append(tuple(range(ini+nl-1,ini-1,-1))); fs.append(tuple(range(ini+na*nl,ini+na*nl+nl)))
    return vs,fs,dd
def cor(d,TONS,luz=.30):
    """luz: em que altura da mecha passa a faixa de brilho."""
    t,x,y,s,tom=d; SO,ME,CL,LU=TONS; q=mistura(ME,CL,min(1,max(0,.50+tom*1.6+s*2.1+.25*y))); q=mistura(q,LU,min(1,max(0,.80*suave(.17,.0,abs(t-luz-.05*x))*suave(-.1,.45,s+.32)+.22*suave(.7,1,t))))
    q=mistura(q,SO,.55*suave(.10,.0,t)*suave(.3,-.3,s)); f=noise.noise(V((x*13+tom*90,tom*37,t*1.3))); q=mistura(q,SO,.62*suave(.10,.26,f)*(y>-.3)); q=mistura(q,LU,.55*suave(-.16,-.32,f)*suave(.05,.5,y)*suave(1,.6,t)); return mistura(q,SO,min(1,.75*suave(.02,-.36,s)+.55*suave(-.1,-.9,y)+.45*suave(.72,1.,abs(x))))
def couro(corpo,K,tom,limpa=45,ate=-.115):
    """Pinta na pele a sombra do cabelo a partir da linha, com a beira desfiada, e tira a pintura velha que sobrou abaixo dela."""
    me=corpo.data; at=me.color_attributes["Cor"]; pto=at.domain=='POINT'; cor_=[None]*len(me.vertices)
    if pto: cor_=[d.color[:3] for d in at.data]
    else:
        for l,d in zip(me.loops,at.data): cor_[l.vertex_index]=d.color[:3]
    baixo=min(z for _,z in K.linha)-.05; am=[c for v,c in zip(me.vertices,cor_) if v.co.z<baixo and v.co.z>baixo-.09 and abs(v.co.x)<.06]; pele=[sorted(c[i] for c in am)[len(am)//2] for i in range(3)]; nova={}
    for v,c in zip(me.vertices,cor_):
        if v.co.z<baixo: continue
        q=v.co-K.C; az=math.degrees(math.atan2(q.x,-q.y)); d=v.co.z-K.alto(az); r=c
        if abs(az)>limpa and d>-.055 and v.co.y>ate:
            razao=(c[2]/max(c[0],1e-4))/(pele[2]/pele[0]); lu=sum(c)/sum(pele); f=max(suave(1.18,1.5,razao),suave(.86,.62,lu)); r=tuple(a+(b-a)*f for a,b in zip(c,pele))
        elif d>-.030 and v.co.y<0:      # risco velho na testa, rente ao cabelo; pintura azul fica
            f=suave(-.030,-.018,d)*suave(.97,.86,sum(c)/sum(pele))*suave(1.35,1.15,(c[2]/max(c[0],1e-4))/(pele[2]/pele[0])); r=tuple(a+(b-a)*f for a,b in zip(c,pele))
        k=suave(-.004,.008,d+.0055*noise.noise(V((q.x*170,q.y*170,q.z*25)))); nova[v.index]=tuple(a+(b-a)*k for a,b in zip(r,tom))
    if pto:
        for i,c in nova.items(): at.data[i].color=(*c,1)
    else:
        for l,d in zip(me.loops,at.data):
            if l.vertex_index in nova: d.color=(*nova[l.vertex_index],1)
def malha(nome,L,mod,luz=None):
    vs,fs,dd=tiras(L,False,**mod.FORMA); o=obj(nome,vs,fs,"cabelo",normal=False); colore(o,lambda v:cor(dd[v.index],mod.TONS,mod.LUZ if luz is None else luz)); return o
def monta(mod,ent,sai,fora=("cabelo",)):
    """Troca o cabelo do arquivo pelo de `mod` e grava."""
    bpy.ops.wm.open_mainfile(filepath=os.path.abspath(ent))
    for o in list(bpy.data.objects):
        if o.type=='MESH' and o.name.split(".")[0] in fora: bpy.data.objects.remove(o)
    corpo=bpy.data.objects["corpo"]; hasattr(mod,"antes") and mod.antes(corpo); L=mod.mechas(corpo); couro(corpo,Cabeca(corpo,mod.C,mod.LINHA),getattr(mod,'COURO',None) or mistura(mod.TONS[0],mod.TONS[1],.5)[:3],*getattr(mod,'LIMPA',(45,-.115))); cores({"cabelo":mod.BASE}); o=malha("cabelo",L,mod); hasattr(mod,"depois") and mod.depois(corpo); print("CABELO mechas",len(L),"pontos",len(o.data.vertices)); bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath(sai),compress=True)
def petalas(L,C=(0,-.01,1.70),raiz=.55,ponta=.58,fil=(.14,.42,.70,.88),**_):
    """Cacho em forma de gota para a versao do jogo: so a face de cima, com beira redonda, no mesmo lugar do cacho cheio de `tiras`. 16 triangulos cada."""
    vs=[];fs=[]; C=V(C); n=24
    for c0,w,g,_t in L:
        c=curva(c0,n); ini=len(vs)
        def em(t):
            i=round(t*n); T=(c[min(n,i+1)]-c[max(0,i-1)]).normalized(); fora=c[i]-C; N=fora-T*fora.dot(T); N=N.normalized() if N.length>1e-5 else T.orthogonal().normalized()
            return c[i],N,T.cross(N),w*(raiz+(1-raiz)*suave(0,.25,t))*(1-suave(ponta,1.,t)**1.4*.93),g*(.25+.75*suave(0,.2,t))*(1-suave(ponta,1,t)*.80)
        p,N,X,l,h=em(0); vs.append(p-N*h*.3)
        for t in fil:
            p,N,X,l,h=em(t); l*=.72 if t==fil[0] else 1.04; vs+=[p-X*l-N*h*.35,p+N*h*1.04,p+X*l-N*h*.35]
        p,N,X,l,h=em(1); vs.append(p); k=len(fil); fim=ini+1+3*k; fs+=[(ini,ini+2,ini+1),(ini,ini+3,ini+2)]
        for i in range(k-1):
            for q in(0,1): a=ini+1+3*i+q; fs.append((a,a+1,a+4,a+3))
        a=ini+1+3*(k-1); fs+=[(a,a+1,fim),(a+1,a+2,fim)]
    # Para fora em todas: cacho aberto nao deixa o Blender adivinhar o lado.
    r=[]
    for q in fs: P=[vs[i] for i in q]; r.append(q if (P[1]-P[0]).cross(P[2]-P[0]).dot(sum(P,V((0,0,0)))/len(P)-C)>0 else q[::-1])
    return vs,r
def leve(mod,corpo,L=None,**forma): return tiras(L or mod.mechas(corpo),True,**{**mod.FORMA,**forma})[:2]
def nao_repinta(vale=lambda P:P[:,2]>-9):
    """O cabelo ja vem pintado mecha por mecha: a pintura feita em cima das fotos nao entra nele onde `vale`."""
    import pinta_foto, numpy as np; velho=pinta_foto.rosto_medido
    def novo(pasta):
        f=velho(pasta); return lambda n,P: np.where(vale(P),0.,f(n,P)) if n=="cabelo" else f(n,P)
    pinta_foto.rosto_medido=novo
