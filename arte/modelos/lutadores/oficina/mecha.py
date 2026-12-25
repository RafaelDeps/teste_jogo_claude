"""Mechas grossas de cabelo e barba, desenhadas uma a uma."""
from comum import *
class Mechas:
    """centro: de onde o cabelo se afasta. tons: (escuro, claro, grisalho, ponta) em cor linear; um quinto, se houver, e a sombra da ponta."""
    def __init__(s,arv,centro,tons,mat="cabelo"): s.ar=arv; s.C=centro; s.tons=tons; s.mat=mat; s.feitas=[]
    def fora(s,p,d):
        """Empurra o ponto para ficar a pelo menos d da pele."""
        h=s.ar.find_nearest(p)
        if h[0] is None: return p
        k=(p-h[0]).dot(h[1]); return p if k>=d else p+h[1]*(d-k)
    def faz(s,pts,larg,esp,n=20,gira=0.0,gris=0.0,ponta=None,cheia=.42,m=12,raiz=.30):
        """gris: quanto do fio e grisalho. ponta: em que altura (0 a 1) comeca a cor da ponta."""
        c=curva(pts,n); A=[]; T_=[]
        for i,p in enumerate(c):
            t=i/n; T=(c[min(n,i+1)]-c[max(0,i-1)]).normalized(); C=s.C(p) if callable(s.C) else s.C; N=(p-C); N=(N-T*N.dot(T)); N=N.normalized() if N.length>1e-5 else T.orthogonal(); N=Matrix.Rotation(gira*t,3,T)@N; B=T.cross(N)
            w=larg*(raiz+(1-raiz)*suave(-.02,.34,t))*(1-suave(cheia,1.0,t)**1.25)+.0004; e=esp*(.15+.85*suave(.0,.30,t))*(1-suave(cheia+.12,1,t))+.0004; an=[]
            for k in range(m):
                a=math.tau*k/m; x,y=math.cos(a),math.sin(a); r=1+.24*math.cos(x*11+1.6*t) if y>0 else .75; an.append(p+B*(w*x)+N*(e*y*r)); T_.append((t,x,y))
            A.append(an)
        o=loft("mecha",A,s.mat,tampa=True); ESC,CLA,GRI,PON,*FUN=s.tons
        def cor(v):
            t,x,y=T_[v.index]; q=mistura(ESC,CLA,max(0,.25+.75*y)*(.38+.46*math.cos(x*11+1.6*t))*(.45+.55*math.sin(math.pi*min(1,t*1.2))))
            if gris: q=mistura(q,GRI,gris*max(0,math.cos(x*7+larg*999))**2*suave(.05,.4,t))
            if ponta is not None: q=mistura(q,mistura(FUN[0],PON,max(0,.45+.55*y)*(.55+.45*math.cos(x*11+1.6*t+larg*999))) if FUN else PON,suave(ponta-.10+.06*math.cos(x*13+larg*999),ponta+.10+.06*math.cos(x*13+larg*999),t))
            return q
        colore(o,cor); s.feitas.append(o); return o
    def junta(s,nome):
        ativo(s.feitas[0]); [f.select_set(True) for f in s.feitas]; bpy.ops.object.join(); o=bpy.context.view_layer.objects.active; o.name=o.data.name=nome; s.feitas=[]; return o
def tranca(eixo,raio,voltas,mat,cores_,n=120,grosso=.62,torta=.0,m=12):
    """Tres cordas trancadas em volta de uma curva; raio(t) da tranca."""
    c=curva(eixo,n); fs=[]; X=Vector((1,0,0))
    for k in range(3):
        A=[]; fa=math.tau*k/3; pts=[]
        for i,p in enumerate(c):
            t=i/n; T=(c[min(n,i+1)]-c[max(0,i-1)]).normalized(); U=(X-T*X.dot(T)).normalized(); W=T.cross(U); r=raio(t); a=math.tau*voltas*t+fa+torta*math.sin(9*t); pts.append(p+U*(r*.95*math.sin(a))+W*(r*.48*math.sin(2*a)))
        for i,p in enumerate(pts):
            t=i/n; T=(pts[min(n,i+1)]-pts[max(0,i-1)]).normalized(); r=raio(t)*grosso; A.append(anel(base(p,T,(1,.2,.1)),r,r*.80,m))
        o=loft("tranca",A,mat,tampa=True)
        def cor(v,k=k): j=v.index%m; return cores_(v.index//m/n,.5+.5*math.cos(j/m*math.tau*3+k))
        colore(o,cor); fs.append(o)
    return fs
