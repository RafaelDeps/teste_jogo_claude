"""Etapa 3: cabelo em mechas grossas, raspado do lado esquerdo dela. Chamado por duro.py."""
import sys, os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from comum import *
import random
from mathutils import noise
def cabelo(corpo):
    cores({"cabelo":"#1a151f"}); ar=arvore(corpo); rnd=random.Random(7); PRETO=linear("#1b1620"); REFL=linear("#3d3450"); LIMA=linear("#a6d63a"); LIMA2=linear("#6f9f2c")
    C=Vector((0,-.012,1.668)); RX,RY,RZ=.082,.108,.112; feitas=[]
    def fora(p,d):
        """Empurra o ponto para ficar a pelo menos d da cabeca."""
        h=ar.find_nearest(p)
        if h[0] is None: return p
        lado=(p-h[0]).dot(h[1]); p=p if lado>=d else p+h[1]*(d-lado)
        # Na altura dos olhos o cabelo emoldura o rosto: nunca entra nele.
        if p.z<1.725 and p.y<-.03: p.x=min(p.x,-.071-.010*suave(1.70,1.62,p.z)); p.y=min(p.y,p.y if p.y>-.09 else -.128)
        return p
    def mecha(pts,larg,esp,lima=0,n=22,gira=0.0):
        c=curva(pts,n); m=14; A=[]; T_=[]
        for i,p in enumerate(c):
            t=i/n; T=(c[min(n,i+1)]-c[max(0,i-1)]).normalized(); N=(p-C); N.z*=.6; N=(N-T*N.dot(T)).normalized(); N=Matrix.Rotation(gira*t,3,T)@N; B=T.cross(N)
            w=larg*(.30+.70*suave(-.02,.34,t))*(1-suave(.42,1.0,t)**1.25)+.0004; e=esp*(.12+.88*suave(.02,.34,t))*(1-suave(.55,1,t))+.0004; an=[]
            for k in range(m):
                a=math.tau*k/m; x,y=math.cos(a),math.sin(a); r=1+.16*math.cos(x*9+1.2*t) if y>0 else .75
                an.append(p+B*(w*x)+N*(e*y*r)); T_.append((t,x,y))
            A.append(an)
        o=loft("mecha",A,"cabelo",tampa=True)
        def cor(v):
            t,x,y=T_[v.index]; q=mistura(PRETO,REFL,max(0,y)*(.35+.35*math.cos(x*9+1.2*t))*(.4+.6*math.sin(math.pi*min(1,t*1.3))))
            if lima: q=mistura(q,mistura(LIMA2,LIMA,.5+.5*math.cos(x*9)),suave(lima-.10+.07*math.cos(x*13+larg*999),lima+.13+.07*math.cos(x*13+larg*999),t))
            return q
        colore(o,cor); feitas.append(o); return o
    def cabeca(th,y,alto):
        """Ponto em volta da cabeca: th em graus, 0 no alto e 90 na orelha direita dela."""
        a=math.radians(th); k=math.sqrt(max(.02,1-((y-C.y)/RY)**2)); return Vector((-math.sin(a)*(RX*k+alto),y,C.z+math.cos(a)*(RZ*k+alto)))
    # Camada de baixo: fecha o casco. Camadas de cima: volume, franja e pontas.
    for y0,compr in((-.095,.075),(-.075,.095),(-.050,.105),(-.022,.105),(.006,.105),(.034,.100),(.060,.090),(.080,.075)):
        for th0 in(-12,30):
            y=y0+rnd.uniform(-.006,.006); pts=[cabeca(th0,y,-.004),cabeca(th0+24,y+.002,.012),cabeca(th0+55,y+.004,.013),cabeca(max(th0+80,92),y+.006,.010)]
            u=pts[-1]; pts+=[u+Vector((-.002,.004,-compr*.5)),u+Vector((.004,.006,-compr))]
            mecha([fora(p,.006) for p in pts],.024,.011,0)
    # Massa cheia por baixo: nasce na risca e sobe redonda, com sulcos de mecha, para a raiz nao ficar vazada.
    ny,nt=96,44; G=[]; cor_=[]
    for a in range(ny+1):
        y=-.108+.196*a/ny; lado=suave(-.110,-.080,y)*suave(.092,.055,y); linha_=[]
        for b in range(nt+1):
            t=b/nt; sul=abs(math.sin(a*.42+2.4*noise.noise(Vector((a*.11,3.7,0)))+2.6*t*noise.noise(Vector((a*.07,9.1,0)))+1.5*t))*(.55+.9*abs(noise.noise(Vector((a*.09,1.3,t*2))))); al=-.003+(.040+.0060*sul)*suave(-.03,.17,t)**.8*(1 if t else 0)*(.25+.75*lado)*(1-.35*suave(.6,1,t))
            y2=y-.016*t*suave(-.03,-.10,y); linha_.append(fora(cabeca(-19+107*t,y2,al),.002) if t>.5 else cabeca(-19+107*t+1.6*sul*(1-t),y2,al)); cor_.append(sul*.75*suave(.05,.4,t))
        G.append(linha_)
    massa=loft("massa",G,"cabelo",fecha=False); colore(massa,lambda v:mistura(PRETO,REFL,.8*cor_[v.index])); feitas.append(massa)
    # Volume: quatro andares de mechas largas. Sobem da risca, tombam para a direita dela e viram a ponta para fora.
    def r_(a,b): return rnd.uniform(a,b)
    for y0 in(-.098,-.078,-.056,-.032,-.008,.016,.040,.064):
        fr=suave(-.03,-.10,y0); y=y0+r_(-.006,.006); g=-.022*fr+.016*suave(.02,.07,y0)
        # Longas, com a ponta verde: passam do queixo.
        h=r_(.030,.038); u=cabeca(88,y+g,h+.026); L=r_(.115,.155)-.018*suave(.0,.07,y0); f=r_(.020,.062)
        mecha([fora(p,.012) for p in(cabeca(-14,y,-.002),cabeca(8,y,h*.8),cabeca(40,y+g*.4,h+.016),cabeca(66,y+g*.8,h+.025),u,u+Vector((-.002,g*.3,-L*.5)),u+Vector((-f*.30,g*.5,-L*.84)),u+Vector((-f,g*.8+r_(-.008,.012),-L)))],r_(.021,.028),.0110,r_(.76,.82),n=30,gira=r_(-.3,.5))
        # Medias: a ponta sai na altura da boca.
        y+=.011; h=r_(.036,.044); u=cabeca(82,y+g,h+.028); L=r_(.055,.090); f=r_(.046,.082)
        mecha([fora(p,.018) for p in(cabeca(-15,y,-.002),cabeca(6,y,h*.85),cabeca(34,y+g*.4,h+.015),cabeca(60,y+g*.8,h+.028),u,u+Vector((-f*.25,g*.3,-L*.62)),u+Vector((-f,g*.6+r_(-.010,.014),-L)))],r_(.021,.027),.0110,r_(.84,.90) if rnd.random()<.6 else 0,n=28,gira=r_(-.3,.6))
        # Curtas do alto: a ponta salta na altura da sobrancelha.
        y-=.006; h=r_(.044,.054); b=r_(54,76); f=r_(.034,.058)
        mecha([cabeca(-14,y,-.002),cabeca(4,y,h*.80),cabeca(26,y+g*.4+r_(-.004,.004),h+.014),cabeca(b-14,y+g*.7,h+.026),cabeca(b+2,y+g+r_(-.010,.010),h+.034),cabeca(b+17,y+g*1.2+r_(-.014,.014),h+.034+f*.55)],r_(.021,.027),.0105,0,n=24,gira=r_(-.4,.4))
    # Topete rebelde: mechas que escapam no alto, cada uma para um lado.
    for th0,y,th1,h,dy in((-10,-.070,40,.074,-.030),(-8,-.040,30,.082,-.014),(-12,-.010,46,.078,.012),(-6,.024,34,.080,.026),(-10,.052,44,.072,.036)):
        q=lambda t,al: cabeca(th0+(th1-th0)*t,y+dy*t*t,al)
        mecha([q(0,.002),q(.28,h*.58),q(.60,h*.84),q(.85,h*.96),q(1.0,h*1.10)],r_(.012,.016),.0070,0,gira=r_(-.3,.3))
    # Atras da parte raspada, algumas caem para o lado esquerdo dela.
    for th0,y,th1,h,dy in((-8,.030,-46,.034,.022),(-6,.052,-58,.030,.030),(-8,.072,-44,.036,.030),(-4,.012,-34,.040,.016)):
        q=lambda t,al: cabeca(th0+(th1-th0)*t,min(.088,y+dy*t),al)
        mecha([q(0,-.002),q(.25,h*.70),q(.60,h*.95),q(.85,h*1.05),q(1.0,h*1.45)],r_(.012,.016),.0075,0,gira=r_(-.3,.3))
    # Franja: tres mechas caem na frente do olho direito, sem tapar o rosto.
    for (x,y,z),L,la,li in(((-.036,-.166,1.752),.085,.017,0),((-.058,-.168,1.744),.150,.021,.84),((-.084,-.150,1.736),.185,.023,.80),((-.012,-.160,1.757),.050,.014,0),((-.072,-.156,1.746),.112,.016,0)):
        pts=[cabeca(-14,-.080,.004),cabeca(0,-.098,.034),Vector((x*.60,y+.016,z+.038)),Vector((x,y-.004,z)),Vector((x*1.24-.006,y-.004,z-L*.55)),Vector((x*1.16-.004,y-.002,z-L))]
        mecha([fora(p,.016) for p in pts],la,.0085,li)
    # Atras: desce do alto da cabeca ate a nuca, so na metade com cabelo.
    def tras_(fi,el,alto):
        f,e=math.radians(fi),math.radians(el); return Vector((-math.cos(f)*math.cos(e)*(RX+alto),C.y+math.sin(f)*math.cos(e)*(RY+alto+.004),C.z+math.sin(e)*(RZ+alto)))
    for camada,(alto,larg_,pula) in enumerate(((.006,.026,0),(.026,.024,6),(.040,.020,3),(.048,.015,9))):
        for fi in range(24+pula,108,13):
            f=fi+rnd.uniform(-4,4); L=rnd.uniform(.055,.115)-.010*camada; d=rnd.uniform(-9,5)
            pts=[tras_(f+16,86,.002),tras_(f+8,68,alto*.8),tras_(f+d*.3,42,alto),tras_(f+d*.7,14,alto),tras_(f+d,-6,alto*.8)]
            u=pts[-1]; pts+=[u+Vector((-.004,-.012,-L*.5)),u+Vector((-.014+.018*rnd.random(),-.008+.036*rnd.random()**1.3,-L+.012*rnd.random()))]
            mecha([fora(p,.006+.004*camada) for p in pts],larg_,.0095,(.74+.1*rnd.random()) if camada and rnd.random()<.6 else 0,gira=rnd.uniform(-.6,.6))
    ativo(feitas[0]); [f.select_set(True) for f in feitas]; bpy.ops.object.join(); o=bpy.context.view_layer.objects.active; o.name="cabelo"; return o
if __name__=="__main__":
    bpy.ops.wm.open_mainfile(filepath=P+"heroi.blend"); o=cabelo(bpy.data.objects["corpo"]); print("PRONTO cabelo",len(o.data.vertices)); bpy.ops.wm.save_as_mainfile(filepath=P+"junto.blend")
