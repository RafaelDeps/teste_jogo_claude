"""Cabelo do DJ como no retrato: cachinhos loiros cheios em cima, linha reta na testa, lado raspado."""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[A_,A_+"/../oficina"]
from penteado import *
BASE="#e3c879"; TONS=tuple(linear(h) for h in("#7a5424","#c39d4f","#e6cb82","#fdeeb8")); LUZ=.45; C=(0,-.020,1.775); FORMA={"C":C,"na":(3,14),"nl":(4,18),"raiz":.70,"ponta":.42}
COURO=linear("#a37a36")[:3]; LINHA=[(0,1.806),(34,1.805),(48,1.797),(60,1.782),(74,1.776),(100,1.784),(130,1.772),(180,1.752)]
def mechas(corpo):
    K=Cabeca(corpo,C,LINHA); r=random.Random(3); L=[]; g=math.pi*(3-5**.5); pts=[]
    # Petalas de cacho, uma por cima da outra: saem do redemoinho e viram para um lado qualquer. A de baixo e a beira, reta.
    TOPO=V((0,.35,.94)).normalized(); n=520
    for i in range(n):
        z=1-2*(i+.5)/n; a=g*i; d=V((math.sin(a)*math.sqrt(1-z*z),-math.cos(a)*math.sqrt(1-z*z),z)); p=K.pele(d); q=p-K.C; az=math.degrees(math.atan2(q.x,-q.y))
        if p.z>K.alto(az)+.010: pts.append((d,0))
    for i in range(38): az=360*i/38; pts.append(((K.nasce(az,.008)-K.C).normalized(),1))
    for d,beira in pts:
        T=(d-TOPO); T=(T-d*T.dot(d)); T=T.normalized() if T.length>.05 else d.orthogonal().normalized(); a=r.uniform(-1.1,1.1)*(.35 if beira else 1); T=T*math.cos(a)+d.cross(T)*math.sin(a); W=d.cross(T)*r.choice((-1,1)); p=K.pele(d); h=(.006 if beira else .010+.007*suave(.0,.9,d.z))*r.uniform(.85,1.15); e=.010 if beira else .0145*r.uniform(.85,1.15)
        L.append(([p-T*e*.9+d*.001,p-T*e*.2+d*(h+.002),p+T*e*.55+W*e*.30+d*(h+.001),p+T*e*(.75 if beira else 1.1)+W*e*.75+d*h*.55],.0100 if beira else .0128,.0056,r.uniform(-.14,.18)))
    return L
def bone():
    """Bone rosa apoiado na caixa de som: copa redonda de seis gomos com costura, aba que sai reta da frente e curva nos lados. Era uma corneta que parecia bone quebrado."""
    cores({"puffer":"#d62c78","puffer2":"#231d33","aceso":"#ff3f95"}); M=Matrix.Translation((-.094,.190,1.602))@Matrix.Rotation(math.radians(206),4,'Z')@Matrix.Rotation(math.radians(-10),4,'Y'); n=48; R_=.078; H=.082
    copa=lambda a,t,f=0.: M@V(((R_*math.cos(t)**.80+f)*math.cos(a)*1.06,(R_*math.cos(t)**.80+f)*math.sin(a),.010+(H+f)*math.sin(t)))
    an=[math.tau*i/n for i in range(n)]
    loft("bone",[[M@V((R_*.95*math.cos(a)*1.06,R_*.95*math.sin(a),.004)) for a in an],[M@V((R_*1.0*math.cos(a)*1.06,R_*1.0*math.sin(a),.000)) for a in an]]+[[copa(a,math.radians(t)) for a in an] for t in(0,10,20,30,40,50,60,70,79,86)],"puffer",tampa=True)
    def fio_(P,r,mat,m=6):
        vs=[];fs=[]
        for i,p in enumerate(P):
            T=(P[min(i+1,len(P)-1)]-P[max(i-1,0)]).normalized(); X=T.orthogonal().normalized(); Y=T.cross(X); vs+=[p+X*r*math.cos(math.tau*j/m)+Y*r*math.sin(math.tau*j/m) for j in range(m)]
        for i in range(len(P)-1): fs+=[(i*m+j,i*m+(j+1)%m,(i+1)*m+(j+1)%m,(i+1)*m+j) for j in range(m)]
        obj("bone",vs,fs,mat)
    for k in range(3):      # costura de um lado ao outro, passando pelo alto
        a=math.pi*k/3; fio_([copa(a if t<90 else a+math.pi,math.radians(min(t,180-t)),.0004) for t in range(2,179,8)],.0017,"puffer2")
    for k in range(6):      # ilhos
        c=copa(math.pi*(k+.5)/3,math.radians(56),.0006); argola("bone","puffer2",c,c-M@V((0,0,.02)),.0030,.0024,10,5)
    argola("bone","puffer2",M@V((0,0,.010+H)),M.to_3x3()@V((0,0,1)),.0035,.0080,12,6)
    # Aba: cada ponto da frente da copa anda para a frente, sem abrir em leque.
    vs=[];fs=[]; na,nr=22,7
    for lado_ in(0,1):
        for j in range(nr+1):
            for i in range(na+1):
                a=math.radians(-74+148*i/na); q=j/nr; y=R_*math.sin(a)*(1-.10*q*q); x=R_*1.06*math.cos(a)*(1-q)+q*(R_*1.06+.088*max(0,1-(math.sin(a)/1.0)**4)**.5-.020*(1-math.cos(a))); vs.append(M@V((x-.004*(1-q),y,.006-.0045*lado_-.024*(y/R_)**2*suave(0,.5,q)-.006*q)))
    k_=lambda l,j,i:l*(nr+1)*(na+1)+j*(na+1)+i
    for j in range(nr):
        for i in range(na): fs+=[(k_(0,j,i),k_(0,j+1,i),k_(0,j+1,i+1),k_(0,j,i+1)),(k_(1,j,i),k_(1,j,i+1),k_(1,j+1,i+1),k_(1,j+1,i))]
    for i in range(na): fs.append((k_(0,nr,i),k_(1,nr,i),k_(1,nr,i+1),k_(0,nr,i+1)))
    for j in range(nr): fs+=[(k_(0,j,0),k_(1,j,0),k_(1,j+1,0),k_(0,j+1,0)),(k_(0,j,na),k_(0,j+1,na),k_(1,j+1,na),k_(1,j,na))]
    obj("bone",vs,fs,"puffer")
def antes(corpo):
    """Oculos menores e mais baixos: a sobrancelha torta aparece por cima, como no retrato."""
    for o in list(bpy.data.objects):
        if o.name.split(".")[0]=="corneta": bpy.data.objects.remove(o)
    bone()
    for o in list(bpy.data.objects):
        n=o.name.split(".")[0]
        if n not in("armacao","lente"): continue
        P=[v.co for v in o.data.vertices]; xs=[p.x for p in P]; lar=max(xs)-min(xs); ys=[p.y for p in P]
        if n=="armacao" and .05<lar<.09 and abs(min(xs)+max(xs))<.01: bpy.data.objects.remove(o); continue
        aro=.05<lar<.09
        for v in o.data.vertices:
            s=1 if v.co.x>0 else -1
            if aro: v.co.x=s*(.0375+(abs(v.co.x)-.0405)*.86); v.co.z=1.7405+(v.co.z-1.7405)*.94
            v.co.y-=.0055*suave(-.02,-.12,v.co.y); v.co.z-=.0045*suave(-.02,-.12,v.co.y)
if __name__=="__main__": monta(sys.modules[__name__],*sys.argv[sys.argv.index("--")+1:][:2])
