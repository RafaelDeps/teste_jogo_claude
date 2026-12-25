"""Cabelo cacheado enorme. Chamado por duro.py; rodando sozinho grava junto.blend com o cabelo e a mascara."""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[A_,A_+"/../oficina"]
from desenho import *
CURVAS=[]      # caminho, grossura e largura de cada cacho: a versao do jogo faz os dela por aqui
def cabeca_(corpo): q=corpo["cabeca"]; return Matrix([q[i*4:i*4+4] for i in range(4)])
def tab(z,t):
    if z>=t[0][0]: return t[0][1]
    for (a,b),(c,d) in zip(t,t[1:]):
        if z>=c: return b+(d-b)*suave(a,c,z)
    return t[-1][1]
LADO=((1.800,.060),(1.775,.098),(1.730,.128),(1.670,.158),(1.600,.182),(1.530,.186),(1.470,.165),(1.41,.125)); TRAS=((1.800,.070),(1.775,.115),(1.730,.150),(1.670,.180),(1.600,.202),(1.530,.205),(1.470,.180),(1.41,.135))
def env(a,z):
    """Raio do volume do cabelo naquela direcao (a: 0 = frente, pi = nuca)."""
    s,c=abs(math.sin(a)),math.cos(a); return tab(z,LADO)*s*s+(tab(z,TRAS) if c<0 else .115)*c*c
def cabelo(corpo):
    M=cabeca_(corpo); ar=arvore(corpo); r_=random.Random(5); C=Vector((0,-.010,0)); ESC,MED,CLA,PON=(linear(h) for h in("#22150f","#462c1f","#80543a","#a06d45")); os_=[]
    def fora(p,d):
        h=ar.find_nearest(p); 
        if h[0] is None: return p
        k=(p-h[0]).dot(h[1]); return p if k>=d else p+h[1]*(d-k)
    def dir_(a): return Vector((math.sin(a),-math.cos(a),0))
    def raiz(a,z):
        h=ar.ray_cast(M@(C+Vector((0,0,z))+dir_(a)*.4),(M.to_3x3()@-dir_(a)).normalized(),1)[0]; return (M.inverted()@h) if h else C+Vector((0,0,z))+dir_(a)*.08
    def cacho(P,raio,volt,larg,esp,tom,fase,mao=1):
        """Mola achatada em volta de uma curva; aperta na raiz e abre na ponta."""
        CURVAS.append(([M@p for p in P],raio,larg,volt)); n=max(14,int(volt*13)); c=curva(P,n); X=None; L=[]
        for i,p in enumerate(c):
            t=i/n; T=(c[min(n,i+1)]-c[max(0,i-1)]).normalized(); X=(X-T*X.dot(T)).normalized() if X else T.orthogonal().normalized(); Y=T.cross(X); g=mao*math.tau*volt*t+fase; ra=raio*suave(-.05,.25,t)*(1-.55*suave(.75,1,t)); L.append((p+(X*math.cos(g)+Y*math.sin(g))*ra,X*math.cos(g)+Y*math.sin(g)))
        A=[];U=[]
        for i,(p,N) in enumerate(L):
            t=i/n; p=fora(M@p,.004); T=(M@L[min(n,i+1)][0]-M@L[max(0,i-1)][0]).normalized(); N=(M.to_3x3()@N); N=(N-T*N.dot(T)).normalized(); B=T.cross(N); w=larg*(.45+.55*suave(0,.2,t))*(1-suave(.55,1,t)**1.5)+.0003; e=esp*(.5+.5*suave(0,.2,t))*(1-suave(.65,1,t))+.0003; an=[]
            for k in range(8): b=math.tau*k/8; an.append(p+B*(w*math.cos(b))+N*(e*math.sin(b)*(1 if math.sin(b)>0 else .6))); U.append((t,math.cos(b),math.sin(b)))
            A.append(an)
        o=loft("cacho",A,"cabelo",tampa=True)
        def cor(v): t,x,y=U[v.index]; q=mistura(ESC,MED,min(1,tom+.25*t)); q=mistura(q,CLA,max(0,y)*(.20+.45*tom)*(.4+.6*t)); return mistura(q,PON,.35*tom*suave(.6,1,t)*max(0,y))
        colore(o,cor); os_.append(o)
    # Massa de dentro: fecha os vaos entre os cachos.
    A=[]; Z=[1.768-.0135*i for i in range(21)]
    for z in Z:
        l=[]
        for k in range(41):
            u=k/40*2-1; a=math.pi+u*math.radians(122-34*suave(1.62,1.52,z)); rr=env(a,z)*(.80-.16*suave(1.56,1.50,z)-.12*suave(1.72,1.76,z))+.004*math.sin(a*17+z*160); p=M@(C+dir_(a)*rr+Vector((0,0,z+.004*math.sin(a*11)))); l.append(fora(p,.004))
        A.append(l)
    mas=loft("massa",A,"cabelo",fecha=False); mod(mas,'SOLIDIFY',thickness=.012,offset=0); colore(mas,lambda v:mistura(ESC,MED,.18+.25*noise.noise(v.co*60))); os_.append(mas)
    def fio_(a,z0,z1,cheio,raio,larg,tom,solta=0):
        R=raiz(a,z0); P=[R]; da=r_.uniform(-.16,.16); m=6
        for i in range(1,m+1):
            t=i/m; z=z0+(z1-z0)*t+.012*math.sin(math.pi*t)*(1.70<z0); aa=a+da*t+.05*math.sin(t*5+a*7); f=suave(0,.42,t); rr=(R-C-Vector((0,0,z0))).length*(1-f)+env(aa,z)*cheio*f+solta*t*t; P.append(C+dir_(aa)*rr+Vector((0,0,z)))
        comp=sum((x-y).length for x,y in zip(P,P[1:])); cacho(P,raio,comp/r_.uniform(.036,.050),larg,larg*.42,tom,r_.uniform(0,6.28),r_.choice((-1,1)))
    G=lambda g:math.radians(g)
    # Camadas: de dentro para fora, cada vez mais claras.
    for q,(n,ch,zt,zb,tom) in enumerate(((34,.90,1.74,(1.43,1.52),.25),(44,1.0,1.755,(1.42,1.54),.55),(40,1.06,1.765,(1.47,1.64),.85),(30,1.02,1.775,(1.58,1.70),.80))):
        for i in range(n):
            a=G(62+236*(i+r_.uniform(.15,.85))/n); fr=suave(G(85),G(55),min(a,math.tau-a)); fio_(a,zt-r_.uniform(0,.06)-.02*fr,r_.uniform(*zb),ch*r_.uniform(.95,1.05),r_.uniform(.0080,.0140),r_.uniform(.0060,.0105),max(0,min(1,tom+r_.uniform(-.2,.2))))
    # Cachos que emolduram o rosto e fios soltos.
    for s in(1,-1):
        for g,z0,z1,ch,ra in((50,1.725,1.505,.99,.0100),(56,1.730,1.470,1.03,.0115),(47,1.722,1.600,.95,.0075),(63,1.735,1.485,1.06,.0120)):
            a=G(g*s); fio_(a,z0,z1+.02*(s<0),ch,ra,.0082,.8)
    for i in range(46):
        a=G(66+228*r_.random()); z0=r_.uniform(1.60,1.76); fio_(a,z0,z0-r_.uniform(.02,.12),1.0,r_.uniform(.006,.010),r_.uniform(.0030,.0050),.9,r_.uniform(.015,.045))
    # Mecha que escapa na testa.
    P=[Vector(p) for p in((.030,-.108,1.752),(.040,-.150,1.742),(.060,-.152,1.708),(.071,-.128,1.668))]; cacho(P,.0065,2.4,.0062,.0028,.9,1.0)
    ativo(os_[0]); [o.select_set(True) for o in os_]; bpy.ops.object.join(); c=bpy.context.view_layer.objects.active; c.name="cabelo"; print("CABELO",len(c.data.vertices)); return c
if __name__=="__main__":
    bpy.ops.wm.open_mainfile(filepath=A_+"/heroi.blend"); corpo=bpy.data.objects["corpo"]; cores({"cabelo":"#3a241a"}); cabelo(corpo); from mascara import mascara; mascara(corpo); bpy.ops.wm.save_as_mainfile(filepath=A_+"/junto.blend",compress=True)
