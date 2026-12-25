"""Cabeca nova da Tinta (014): queixo fino, macas altas, olhar de lado e meio sorriso; cabelo raspado a esquerda, em blocos para a direita dela."""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[A_+"/../oficina"]
from cabeca import *; from blocos import *
def cara():
    cores({"metal":"#b9b4c4","pele":"#d9a184","olho":"#ffffff","cabelo":"#1b1620"})
    c=Cabeca(homem=.18,largo=.90,cranio_z=.86,baixo=1.10,queixada=.93,queixo=.74,queixo_z=-.004,queixo_y=.004,maca=.008,bochecha=.009,sobrolho=.003,
        olho=.92,abre=.90,inclina=9,palpebra=13,baixa=3,nariz=.80,nariz_l=.78,ponte=.006,arrebita=.003,asa=.85,boca=1.30,labio=.70,canto_e=.0045,canto_d=.0005,orelha=.62,pescoco=.95)
    RASPA=linear("#3a2f38"); ROSA=linear("#ff2f8e"); ROXO=linear("#5a3a63")
    def extra(q,cor):
        x,y,z=q; el=z-.030; lado=suave(-.012,-.002,x)
        # Lado raspado: sombra lisa de cabelo curto, com a linha da testa e a costeleta recortadas.
        ang=math.atan2(abs(x),-(y-.012)); alto=.086-.060*suave(.62,.95,ang)-.030*suave(.95,1.25,ang)*(1-suave(1.45,1.60,ang))+.010*suave(1.45,1.6,ang)-.105*suave(1.70,2.1,ang)
        w=suave(alto-.004,alto+.004,z)*max(suave(-.012,-.002,x),suave(1.6,1.75,ang)); w*=1-.75*suave(.104,.112,abs(x)); cor=mistura(cor,RASPA,.86*w)
        # Tinta rosa passada com dois dedos sobre a maca e o nariz.
        for z0 in(-.030,-.041):
            t=(x+.020)/.062; b=suave(.0026,.0012,abs(z-z0-.10*x-.0012*math.sin(x*210+z0*900)))*suave(-.02,.08,t)*suave(1.0,.86,t)*suave(-.03,-.045,y); cor=mistura(cor,ROSA,.92*b)
        # Sombra roxa esfumada na palpebra.
        d=math.hypot((abs(x)-.052)/.034,(z-.018)/.020); return mistura(cor,ROXO,.55*suave(1.0,.35,d)*suave(-.02,-.04,y))
    c.pinta("#dba588",labio="#b4646a",olheira=.5,extra=extra); O=[]
    for i in(0,1):
        O.append(c.olho(i,iris=("#2e6a52","#8fe0a4"),pupila=.36,mira=(0,0))); c.cilios(i,grosso=.0046,asa=.008,sobe=.007)
    c.sobrancelha(0,"#1d1720",dentro=(.012,.019),pico=(.045,.036),fora=(.066,.026),grosso=.0095,corte=(.66,.74)); c.sobrancelha(1,"#1d1720",dentro=(.012,.016),pico=(.044,.031),fora=(.066,.022),grosso=.0095)
    k=Cranio(c); b=Blocos(c.ar,k.C,("#0f0b14","#241c2e","#6a5a86","#a9e034")); T=c.F["tam"]; v=lambda x,y,z:Vector((x,y,z))*T
    # Casco do lado com cabelo: da risca (um pouco a esquerda) ate a orelha direita e a nuca.
    b.casco([[k.p(-az if az<=180 else az,el,.004+.010*suave(0,.3,j/10)) for j,el in enumerate(range(86,-10,-9))] for az in range(20,184,8)])
    # Blocos grandes: nascem na risca, sobem e caem para a direita dela. (azimute da queda, altura do topete, comprimento abaixo da orelha, meia largura, verde a partir de)
    for az,alt,comp,la,po,ab in((-30,.040,.085,.030,.62,.030),(-52,.046,.115,.032,.60,.034),(-76,.044,.105,.032,.64,.030),(-100,.040,.095,.031,.66,.026),(-126,.036,.085,.030,None,.020),(-152,.032,.070,.030,.70,.016),(-176,.028,.060,.028,None,.010)):
        a=math.radians(az); fora=Vector((math.sin(a),-math.cos(a),0)); u=k.p(az,12,.030); q=[k.p(20+az*.15,80,.004),k.p(az*.75,72,alt*.8),k.p(az*.95,48,alt),u,u+fora*ab*.45+Vector((0,0,-comp*.55)),u+fora*ab+Vector((0,0,-comp))]
        b.faz(q,la,.016,ponta=po,cheia=.50,gira=.1,luz=(.36,.13))
    # Franja: tres blocos afiados que cruzam a testa e param antes do olho direito.
    for x1,z1,la,po,al in((-.030,.010,.018,None,.030),(-.058,-.030,.022,.70,.032),(-.082,-.070,.022,.62,.030)):
        q=[k.p(14,74,.006),k.p(-4,62,al),v(x1*.55,-.118,.098),v(x1*1.02,-.122,.055),v(x1*1.25,-.108,z1)]
        b.faz(q,la,.012,ponta=po,cheia=.40,folga=.010,luz=(.42,.14))
    # Topete: a crista sobe da risca e varre para a direita e para tras; e ela que faz a silhueta.
    for az0,az1,el1,al,D,la in((8,-20,66,.050,(-.62,-.62,.30),.026),(6,-48,68,.058,(-.92,-.20,.22),.028),(0,-84,68,.060,(-.95,.15,.20),.029),(-20,-118,66,.056,(-.80,.58,.12),.028),(170,-150,62,.048,(-.45,.88,.05),.026)):
        D=Vector(D).normalized(); p0=k.p(az0,84,.002); p1=k.p(az0*.6+az1*.4,80,al*.80); p2=k.p(az1,el1,al); b.faz([p0,p1,p2,p2+D*.030+Vector((0,0,.004)),p2+D*.066+Vector((0,0,.016))],la,.017,cheia=.45,luz=(.40,.14),folga=.002,quina=.3)
    cab=b.junta("cabelo")
    # Argolas na orelha raspada.
    A=[]
    for i,(dy,dz) in enumerate(((.004,-.034),(.012,-.022),(.016,-.008))):
        h=c.ar.ray_cast(Vector((.3,dy*T+.0,dz*T-.004)),Vector((-1,0,0)),.4)
        if h[0]: r=.0052-.0008*i; a=loft("argola",[anel(base(h[0]+Vector((-.001,math.cos(x)*r,math.sin(x)*r-r*.6)),Vector((0,-math.sin(x),math.cos(x))),(1,0,0)),.0011,.0011,8) for x in[math.tau*k/20 for k in range(21)]],"metal"); A.append(a)
    return c,O,[cab]+A
def pano_pintado():
    """A barra do fraque mergulhada em tinta, que ainda escorre; joelho com mancha de quem pinta ajoelhada."""
    from estilo import cobre
    from mathutils import noise
    B,R,V=(linear(h) for h in("#ddd0bd","#ff2f8e","#6a35c9")); C,CJ=linear("#3a3448"),linear("#ff2f8e")
    def fraque(c,o):
        a=math.atan2(c.x,c.y); borda=.70+.075*math.sin(a*7+1)+.05*math.sin(a*17)+.03*math.sin(a*31); e=suave(.012,-.012,c.z-borda)*suave(.95,.85,c.z); r=mistura(B,mistura(V,R,suave(.46,.66,c.z)),e)
        return r
    cobre("fraque",fraque); cobre("calca",lambda c,o:C)
if __name__=="__main__":
    from estilo import principal
    principal(A_,cara,tira=(("risco","costura"),"fiapo","brinco"),depois=pano_pintado,pescoco=1.50,liso={"calca":40,"fraque":30,"cauda":25,"regata":25,"corpo":30,"tinta":10,"bota":6},plano={"calca":10,"fraque":8,"cauda":8,"bota":4},pele_corpo="#dba588",
        cores_novas={"calca":"#3a3448","regata":"#25212e","fraque2":"#eadfcd","forro":"#7b3fc4","couro":"#4e2c3e","couro2":"#7a4356"})
