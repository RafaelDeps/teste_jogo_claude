"""Cabelo da Maldita como no retrato: panos largos e lisos de mecha, repartido no meio, dois tufos presos no alto, raiz escura.
A mesma lista de mechas faz o cabelo cheio (vai para a textura) e o leve (vai para o jogo), entao nada amassa na reducao."""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[A_,A_+"/../oficina"]
from comum import *
import random
from mathutils import noise
RAIZ,MEIO,CLARO,LUZ=(linear(h) for h in("#2a1a18","#7a6847","#b7a97e","#e9dfba"))
def mechas(corpo,cr=.92):
    """[(caminho, largura, grossura, tom, raiz escura ate)] em metros, no lugar da cabeca."""
    ar=arvore(corpo); r=random.Random(11); C=Vector((0,-.010,1.665)); L=[]
    def pele(az,el,f):
        a,e=math.radians(az),math.radians(el); d=Vector((math.sin(a)*math.cos(e),-math.cos(a)*math.cos(e),math.sin(e))); h=ar.ray_cast(C+d*.5,-d)[0]; return (h if h else C+d*.10)+d*f
    V=Vector
    def cai(az,el0,fora,comp,abre,larg,gros,tom,raiz,ond=.006):
        """Sai do alto, segue o cranio e cai reta com o peso, um pouco para fora na ponta."""
        a=math.radians(az); d=V((math.sin(a),-math.cos(a),0)); P=[pele(az*.86,el0,.006),pele(az*.96,el0*.62+8,fora),pele(az,16,fora+.004)]; b=P[-1]; lat=V((d.y,-d.x,0)); q=r.uniform(-1,1)
        for t in(.33,.66,1.): P.append(b+d*(abre*t*t+.004)+lat*(ond*math.sin(t*5+q*3))+V((0,0,-comp*t)))
        L.append((P,larg,gros,tom,raiz))
    # Por dentro: fecha a nuca e os lados, mais escuro.
    for i in range(13): az=82+196*i/12; cai(az,66,.012,r.uniform(.24,.30),.012,.026,.007,-.30,.45)
    # Camada do meio, larga.
    for i in range(12): az=74+212*i/11+r.uniform(-4,4); cai(az,74,.022,r.uniform(.20,.29),r.uniform(.016,.034),r.uniform(.022,.029),.0085,r.uniform(-.12,.06),.30)
    # Por cima, curtas e pontudas, abrem para fora.
    for i in range(11): az=66+228*i/10+r.uniform(-7,7); cai(az,80,.032,r.uniform(.09,.19),r.uniform(.030,.055),r.uniform(.015,.021),.0075,r.uniform(.0,.16),.26,.010)
    # Os panos da frente: comecam na risca, cobrem a tempora e descem ate o peito dos dois lados do rosto.
    for s,X in((1,((.052,.083,.084,.080,.255,.030,.02),(.066,.094,.094,.092,.29,.027,-.06),(.036,.072,.0,.0,.135,.019,.12))),(-1,((.046,.080,.082,.078,.275,.031,.05),(.064,.094,.095,.094,.24,.027,-.04),(.030,.064,.0,.0,.115,.017,.14)))):
        for x1,x2,x3,x4,comp,w,tom in X:
            x1,x2,x3,x4=(q*cr*1.04 for q in(x1,x2,x3,x4)); topo=pele(s*8,72,.008); alto=pele(s*24,52,.020)
            if x3: L.append(([topo,alto,V((s*x1,-.128,1.722)),V((s*x2,-.112,1.655)),V((s*x3*1.03,-.100,1.59)),V((s*x4,-.108,1.725-comp))],w,.0095,tom,.42))
            else: L.append(([topo,alto,V((s*x1,-.142,1.735)),V((s*x2,-.136,1.690)),V((s*(x2+.014),-.122,1.725-comp))],w,.0070,tom,.40))
    # Beira da testa: fecha a risca em bico, como no retrato.
    for s in(1,-1): L.append(([pele(s*7,80,.012),pele(s*11,56,.026),pele(s*13.5,36,.024),V((s*.055,-.136,1.700)),V((s*.077,-.122,1.64)),V((s*.082,-.116,1.52+.02*s))],.027,.0085,-.02,.36))
    # Fio solto que cruza a testa.
    L.append(([pele(-6,70,.010),pele(-12,50,.018),V((-.020,-.150,1.725)),V((-.036,-.150,1.690)),V((-.040,-.142,1.655))],.0075,.005,.12,.22))
    # Dois tufos presos no alto: sobem pouco, dobram e caem espetados por cima da camada de fora.
    for s in(1,-1):
        b=pele(s*62,58,.010)
        for k in range(7):
            f=(k-3)/3; o_=V((s*1,0,0)); y=-.040*f; h=.030+.010*((k*5)%3)/2-.010*abs(f); c=.050+.045*((k*3)%4)/3
            L.append(([b+V((-s*.034,y*.35,-.004)),b+V((-s*.008,y*.5,h*.75)),b+V((s*.018,y*.9,h)),b+V((s*.044,y*1.25,h*.35)),b+V((s*(.058+.012*(k%2)),y*1.6,h*.2-c))],.0125,.0075,.05*f,.40))
    # Tapa a falha entre o pano da frente e a lateral.
    for s in(1,-1):
        for az,comp,w,tom in((50,.265,.024,-.10),(60,.225,.024,.02),(70,.285,.024,-.06)): cai(s*az,70,.018,comp,.014,w,.0085,tom,.28)
    # Alto da cabeca: raiz escura penteada da risca para os lados.
    for i in range(10):
        az=62+236*i/9; L.append(([pele(az*.25 if az<180 else 360-(360-az)*.25,86,.004),pele(az*.7 if az<180 else 360-(360-az)*.7,76,.014),pele(az,58,.022),pele(az,38,.026)],.024,.008,r.uniform(-.2,-.05),1.4))
    # Nada entra na pele.
    n=[]
    for P,w,g,t,q in L:
        c=curva(P,14)
        for i,p in enumerate(c[2:],2):
            h,nn,_,dist=ar.find_nearest(p)
            if h:
                k=(p-h).dot(nn); f=g*.9+.003
                if k<f and dist<.06: c[i]=p+nn*(f-k)
        for _ in range(2): c=[c[0]]+[(c[i-1]+c[i]*2+c[i+1])/4 for i in range(1,len(c)-1)]+[c[-1]]
        n.append((c,w,g,t,q))
    return n
def tiras(L,leve=False):
    """Lista de mechas -> (pontos, faces, dados para a cor)."""
    vs=[];fs=[];dd=[]; na,nl=(8,6) if leve else (36,40)
    for m,(c0,w,g,tom,raiz) in enumerate(L):
        c=curva(c0,na); ini=len(vs); cen=Vector((0,0,0))
        for i,p in enumerate(c):
            t=i/na; T=(c[min(na,i+1)]-c[max(0,i-1)]).normalized(); fora=Vector((p.x,p.y+.01,max(0,p.z-1.70)*1.5)); N=(fora-T*fora.dot(T)); N=N.normalized() if N.length>1e-5 else T.orthogonal().normalized(); X=T.cross(N)
            lar=w*(.55+.45*suave(0,.25,t))*(1-suave(.58,1.0,t)**1.4*.96); gr=g*(.6+.4*suave(0,.2,t))*(1-suave(.6,1,t)*.93)
            for k in range(nl):
                a=math.tau*(k+(.5 if leve else 0))/nl; x,y=math.cos(a),math.sin(a); y2=y*(1 if y>0 else .45); s=0.
                if not leve: s=(noise.noise(Vector((x*6.5,m*3.1,t*.9)))*.55+noise.noise(Vector((x*17,m*5.3,t*1.7)))*.30)*(y>-.2); y2+=s*.55*suave(0,.15,t)
                # Ponta de mecha se divide em bicos na textura; no contorno, curva leve de telha.
                vs.append(p+X*(x*lar*(.985 if leve else 1))+N*(y2*gr-x*x*gr*.35*(1.06 if leve else 1))); dd.append((t,x,y,s,tom,raiz))
        for i in range(na):
            for k in range(nl): fs.append((ini+i*nl+k,ini+i*nl+(k+1)%nl,ini+(i+1)*nl+(k+1)%nl,ini+(i+1)*nl+k))
        fs.append(tuple(range(ini+nl-1,ini-1,-1))); fs.append(tuple(range(ini+na*nl,ini+na*nl+nl)))
    return vs,fs,dd
def tinta_(d):
    t,x,y,s,tom,raiz=d; q=mistura(MEIO,CLARO,min(1,max(0,.55+tom*1.6+s*1.1+.25*y))); q=mistura(q,LUZ,min(1,max(0,.75*suave(.16,.0,abs(t-(raiz+.22)-.05*x))*suave(-.1,.45,s+.35)+.30*suave(.7,1,t))))
    q=mistura(q,RAIZ,suave(raiz+.10+.14*s,raiz-.14+.14*s,t)); v=1-.34*suave(.0,-.45,s)-.35*suave(-.1,-.9,y); return tuple(k*v for k in q)
def cabelo(corpo):
    L=mechas(corpo); vs,fs,dd=tiras(L); cores({"cabelo":"#d9bd86"}); o=obj("cabelo",vs,fs,"cabelo",normal=False); colore(o,lambda v:tinta_(dd[v.index])); print("JUBA mechas",len(L),"pontos",len(vs)); return o
if __name__=="__main__":
    ent,sai=sys.argv[sys.argv.index("--")+1:][:2]; bpy.ops.wm.open_mainfile(filepath=os.path.abspath(ent))
    for o in list(bpy.data.objects):
        if o.type=='MESH' and o.name.split(".")[0] in("cabelo","fio_solto"): bpy.data.objects.remove(o)
    cabelo(bpy.data.objects["corpo"]); bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath(sai),compress=True)
