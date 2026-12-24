"""Etapa 3: faixa de cabelo no topo, sobrancelhas e barba com a tranca mal feita. Chamado por duro.py."""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,A_+"/../oficina")
from comum import *
from mecha import *
import random
def pelos(corpo):
    q=corpo["cabeca"]; M=Matrix([q[i*4:i*4+4] for i in range(4)]); ar=arvore(corpo); rnd=random.Random(11); r_=rnd.uniform; b_=lambda x,y,z:M@Vector((x,y,z))
    cores({"cabelo":"#4a3121"}); ESC,CLA,GRI,TOR=linear("#3b2416"),linear("#94623b"),linear("#a08d79"),linear("#17100c")
    # ---- cabelo: nasce na faixa do topo, sobe e tomba para a esquerda dele
    C=b_(0,-.02,1.58); H=Mechas(ar,C,(ESC,CLA,GRI,TOR)); RX,RY,RZ=.079,.104,.102; Cb=Vector((0,-.022,1.584))
    def cab(th,y,alto): a=math.radians(th); k=math.sqrt(max(.03,1-((y-Cb.y)/RY)**2)); return M@Vector((math.sin(a)*(RX*k+alto),y,Cb.z+math.cos(a)*(RZ*k+alto)))
    for y0 in(-.104,-.086,-.066,-.044,-.022,.0,.022,.044,.062):   # casco da faixa, para nao aparecer pele no meio
        for th0,th1 in((-34,2),(-6,34)): H.faz([cab(th0,y0,-.004),cab((th0+th1)/2,y0+r_(-.004,.004),.011),cab(th1,y0+.004,.004)],.020,.010,n=10,gris=.2,m=10)
    for i,y0 in enumerate((-.106,-.092,-.076,-.058,-.040,-.022,-.004,.014,.032,.050)):
        fr=suave(-.03,-.10,y0); tr=suave(.0,.06,y0)
        # Longas: tombam por cima do lado raspado, ate a altura do olho ou da orelha.
        y=y0+r_(-.005,.005); g=-.020*fr+.030*tr; h=r_(.016,.023); L=r_(.040,.072)*(1-.2*tr)
        u=cab(60,y+g,h+.005); H.faz([cab(-24,y,-.002),cab(-6,y,h*.85),cab(18,y+g*.4,h+.007),cab(42,y+g*.8,h+.007),u,u+M.to_3x3()@Vector((.004,g*.4,-L*.55)),u+M.to_3x3()@Vector((.004+r_(-.004,.018),g*.7+r_(-.008,.012),-L))],r_(.019,.025),.0100,n=26,gira=r_(-.3,.5),gris=r_(0,.55))
        # Curtas e rebeldes do alto.
        y+=.008; h=r_(.024,.032); b=r_(26,50); f=r_(.010,.026)
        H.faz([cab(-26,y,-.002),cab(-14,y,h*.8),cab(4,y+g*.4,h+.010),cab(b-8,y+g*.8+r_(-.006,.006),h+.016),cab(b+6,y+g*1.1+r_(-.012,.012),h+.016+f*.5)],r_(.017,.023),.0095,n=20,gira=r_(-.4,.4),gris=r_(0,.5))
    # Frente do lado direito: mechas que levantam da testa e viram para tras e para a esquerda.
    for x,y,la in((-.034,-.098,.0150),(-.020,-.108,.0165),(-.004,-.112,.0165),(.012,-.110,.0150)):
        H.faz([cab(math.degrees(x/.09),y+.010,-.012),cab(math.degrees(x/.09),y-.008,.014),cab(math.degrees(x/.09)+8,y+.004,.030),cab(math.degrees(x/.09)+22,y+.028,.036),cab(math.degrees(x/.09)+38,y+.050,.036+r_(-.004,.008))],la,.0095,n=20,gira=r_(-.2,.4),gris=r_(0,.4),raiz=.12)
    for y in(-.05,-.01,.03): H.faz([cab(-27,y,-.002),cab(-25,y+.006,.014),cab(-20,y+.018,.025),cab(-12+r_(-10,4),y+.034,.036+r_(0,.008))],.0115,.0070,n=14,gris=r_(0,.4))
    # Franja solta: duas mechas caem na testa, do lado esquerdo dele.
    for x,L,la,g in((.040,.052,.0130,.1),(.054,.084,.0165,.5),(.024,.030,.0105,0),(.066,.104,.0150,.2)):
        H.faz([cab(-10,-.098,.002),cab(10,-.112,.026),b_(x*.72,-.138,1.668),b_(x,-.150+.5*max(0,x-.04),1.640),b_(x*1.18+.002,-.146+.9*max(0,x-.04),1.640-L*.55),b_(x*1.14+.003,-.143+.9*max(0,x-.04),1.640-L)],la,.0080,n=22,gris=g)
    # Atras: desce ate a nuca numa faixa so.
    for camada,(al,la,n_) in enumerate(((.006,.022,5),(.020,.020,5),(.030,.015,4))):
        for k in range(n_):
            x=(-.030+.060*k/(n_-1))+r_(-.005,.005); L=r_(.045,.080); d=r_(-.012,.020)
            p=[b_(x*.8,.022,1.676),b_(x,.070,1.648+al*.6),b_(x+d*.3,.088+al*.8,1.612),b_(x+d*.6,.090+al,1.570),b_(x+d,.080+al,1.570-L*.55),b_(x+d*1.4,.082+al+r_(0,.018),1.570-L)]
            H.faz([H.fora(v,.006+.005*camada) for v in p],la,.0095,n=22,gira=r_(-.5,.5),gris=r_(0,.5))
    H.junta("cabelo")
    # ---- barba: fileiras do queixo ate a costeleta; cada mecha cai para a frente e para baixo
    B=Mechas(ar,lambda p:Vector((0,(M@Vector((0,-.035,1.5))).y,p.z)),(ESC,CLA,GRI,TOR)); R=M.to_3x3()
    def raiz(u,f):
        """u: -1 na orelha direita, 0 no queixo, 1 na orelha esquerda. f: 0 debaixo do queixo, 1 na linha da bochecha."""
        a=abs(u); s=1 if u>=0 else -1; ang=math.radians(96*a**.92); z0=1.462+.052*suave(.45,1,a); z1=1.496+.062*suave(.18,.95,a); z=z0+(z1-z0)*f
        d=Vector((s*math.sin(ang),-math.cos(ang),0)); h=ar.ray_cast(M@(Vector((0,-.035,z))+d*.3),(R@-d).normalized()); return h[0],h[1]
    # Volume de baixo: fecha a barba para a pele nunca aparecer entre as mechas.
    def barba_(u,f,comp,abre,la,esp,gr,pt,solto):
        a=abs(u); s=1 if u>=0 else -1; p,n=raiz(u,f); L=comp*(1-.42*suave(.15,1.0,a))+r_(-.010,.012); ab=abre*(1-.72*suave(.25,1,a))
        fr=Vector((s*(.05+.75*a),-1+.75*a,0)).normalized(); lado=s*(.16*suave(.05,.45,a)*(1-a)+r_(-.05,.05)); av=-.55*suave(.35,1,a)   # dos lados a barba desce e vem para a frente
        dn=Vector((-lado,av-.10*(1-a),-1)).normalized(); w=Vector((r_(-1,1),r_(-1,1),0))*solto
        P=[p-n*.004,p+R@(fr*ab*.30+dn*L*.14),p+R@(fr*ab*.75+dn*L*.40),p+R@(fr*ab*(.95+r_(-.1,.1))+dn*L*.70+w*.4),p+R@(fr*ab*(.70+r_(-.25,.35))+dn*L+w)]
        B.faz([P[0]]+[B.fora(v,.005+.004*f) for v in P[1:]],la*r_(.80,1.20),esp,n=22,gira=r_(-.5,.5),gris=gr,ponta=pt,cheia=.40,raiz=.72,m=16)
    for f,nn,comp,abre,la,gr in((.0,17,.118,.020,.0200,.10),(.18,21,.124,.028,.0190,.25),(.40,23,.122,.034,.0175,.35),(.62,24,.112,.037,.0165,.45),(.82,25,.092,.034,.0150,.40),(.98,26,.066,.027,.0130,.30)):
        for k in range(nn):
            u=-1+2*(k+(.5 if f in(.18,.62,.98) else 0))/(nn-1)+r_(-.015,.015)
            if abs(u)>1.0: continue
            barba_(u,f,comp,abre,la,.0095,gr*(1 if rnd.random()<.5 else .2),(.84 if abs(u)<.4 and rnd.random()<.45 else None),.010)
    # Fios que escapam: finos, para fora do desenho.
    for k in range(16): u=r_(-.85,.85); barba_(u,r_(.3,.9),r_(.10,.135),r_(.040,.052),.0070,.0055,r_(0,.6),None,.022)
    # Costeleta: curta, liga a barba na orelha.
    for s in(1,-1):
        for k in range(5):
            z=1.535+.0095*k; h=ar.ray_cast(M@Vector((s*.3,-.012-.004*k,z)),(R@Vector((-s,0,0))).normalized()); p=h[0]; B.faz([p-h[1]*.003,p+h[1]*.006+R@Vector((0,-.003,-.010)),p+h[1]*.010+R@Vector((0,-.006,-.024)),p+h[1]*.007+R@Vector((s*.002,-.008,-.040))],.0105,.0060,n=12,gris=.3,m=10)
    # Bigode: sai de baixo do nariz, passa por cima da boca e cai dos lados.
    for s in(1,-1):
        for k in range(7):
            x=.003+.0040*k; z=1.5265-.0009*k; h=ar.ray_cast(M@Vector((s*x,-.4,z)),(R@Vector((0,1,0))).normalized()); p=h[0]; L=.030+.0052*k; ab=.010+.0040*k
            B.faz([p-h[1]*.003,p+h[1]*.0065+R@Vector((s*ab*.35,-.002,-.005)),p+R@Vector((s*ab*1.0,-.0085+.0009*k,-L*.45)),p+R@Vector((s*(ab*1.45+r_(-.002,.002)),-.0085+.0022*k,-L*.80)),p+R@Vector((s*(ab*1.6+r_(-.004,.005)),-.0065+.0022*k,-L*1.12))],.0098*r_(.9,1.15),.0066,n=16,gira=s*r_(-.2,.4),gris=r_(0,.6),m=10,cheia=.5)
    # Mosca embaixo da boca.
    for k in range(5):
        x=-.012+.006*k; p,n=(lambda h:(h[0],h[1]))(ar.ray_cast(M@Vector((x,-.4,1.492)),(R@Vector((0,1,0))).normalized())); B.faz([p-n*.003,p+n*.007+R@Vector((0,-.003,-.010)),p+R@Vector((x*.2,-.018,-.026)),p+R@Vector((x*.4,-.016,-.044))],.0100,.0062,n=12,gris=r_(.2,.8),m=10)
    B.junta("barba")
    # Tranca unica, mal feita, amarrada com barbante e de ponta queimada.
    e=[b_(.018,-.158,1.470),b_(.022,-.176,1.448),b_(.026,-.189,1.425),b_(.029,-.190,1.395),b_(.034,-.184,1.362),b_(.036,-.178,1.332)]
    def tom(t,k): c=mistura(ESC,CLA,.25+.65*k); c=mistura(c,GRI,.35*(k>.8)); return mistura(c,TOR,suave(.86,1.0,t))
    fs=tranca(e,lambda t:(.0108-.0030*t)*(1+.12*math.sin(17*t)),4.2,"cabelo",tom,torta=.35)
    p=e[-1]; Q=Mechas(ar,p+Vector((0,.05,0)),(ESC,CLA,GRI,TOR))
    for k in range(6): a=math.tau*k/6; d=Vector((math.cos(a),math.sin(a),0)); Q.faz([p+d*.002+Vector((0,0,.006)),p+d*.008+Vector((0,0,-.010)),p+d*(.010+r_(0,.006))+Vector((0,0,-.026)),p+d*(.006+r_(0,.012))+Vector((0,0,-.040-r_(0,.014)))],.0062,.0050,n=10,ponta=.25,m=8)
    f=Q.junta("ponta"); ativo(fs[0]); [x.select_set(True) for x in fs+[f]]; bpy.ops.object.join(); bpy.context.view_layer.objects.active.name="tranca"
    for k in range(4):
        z=.0035*k; A=[]
        for i in range(17): a=math.tau*i/16; c=p+Vector((.0098*math.cos(a),.0082*math.sin(a),.002+z+.0016*math.sin(a+k))); T=Vector((-math.sin(a),math.cos(a),0)); A.append(anel(base(c,T,(0,0,1)),.0021,.0021,7))
        loft("barbante",A,"corda")
    # Sobrancelhas em tufos: sobem para dentro.
    S=Mechas(ar,C,(linear("#2e1d12"),linear("#6b4529"),GRI,TOR))
    for s in(1,-1):
        for k in range(11):
            t=k/10; x=.0125+.0345*t; z=1.5950+.0022*math.sin(math.pi*min(1,t*1.6))-.0135*max(0,t-.35)**1.25*1.6
            if s<0 and k==6: continue   # a cicatriz corta a direita
            h=ar.ray_cast(M@Vector((s*x,-.4,z)),(R@Vector((0,1,0))).normalized()); p,n=h[0],h[1]; dz=.0100*(1-t)-.0050*t; S.faz([p-n*.002+R@Vector((0,0,-.0030)),p+n*.0040,p+n*.0045+R@Vector((s*.0085,0,dz*.55)),p+n*.0028+R@Vector((s*(.0165-.006*t),.0015+.006*t,dz*.8-.0015))],.0074*(1-.35*t),.0042,n=10,m=8,gris=r_(0,.5))
    S.junta("sobrancelha")
if __name__=="__main__":
    bpy.ops.wm.open_mainfile(filepath=A_+"/heroi.blend"); cores({"corda":"#8a7350"}); pelos(bpy.data.objects["corpo"]); print("PRONTO pelos",sum(len(o.data.vertices) for o in bpy.data.objects if o.type=="MESH" and o.name!="corpo")); bpy.ops.wm.save_as_mainfile(filepath=A_+"/junto.blend")
