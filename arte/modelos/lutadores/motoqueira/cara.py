"""Cabeca da Motoqueira (014): rosto comprido e calmo, queixo firme, cicatriz na sobrancelha; cabelo cobre jogado para tras pelo vento e
oculos de estrada na testa. Aqui tambem entram as listras e o emblema da jaqueta."""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[A_,A_+"/../oficina"]
from cabeca import *; from blocos import *; import random
from medidas import *
PELE_="#a9694a"
def cara():
    cores({"pele":PELE_,"olho":"#ffffff","cabelo":"#c94a16","lente":"#ffb030","cromo":"#e2e6f2","couro":"#352a36","aro":"#8a1630"})
    c=Cabeca(homem=.20,tam=.885,largo=.95,alto=1.02,cranio_z=.84,queixada=1.05,queixo=.92,queixo_y=.003,maca=.012,bochecha=.010,sobrolho=.004,olho=.90,abre=.84,inclina=4,palpebra=13,baixa=1,nariz=.96,nariz_l=.90,ponte=.006,
        boca=1.30,labio=.92,canto_e=.0010,canto_d=.0070,orelha=.60,pescoco=1.06)
    RUGA=linear("#7a4430"); CIC=linear("#e0a283"); SOL=linear("#a04a30")
    def extra(q,cor):
        x,y,z=q; ax=abs(x); f=suave(-.02,-.045,y); cor=mistura(cor,SOL,.22*suave(1,.2,math.hypot(ax/.075,(z+.030)/.022))*f)
        # Marca de quem ri pouco e olha longe: canto do olho e ao lado da boca, em traco largo e fraco.
        for (xa,za,xb,zb,w,k) in((.067,.004,.080,.010,.0022,.35),(.067,-.002,.081,-.003,.0022,.35),(.024,-.050,.037,-.080,.0036,.40)):
            u=max(0,min(1,((ax-xa)*(xb-xa)+(z-za)*(zb-za))/((xb-xa)**2+(zb-za)**2))); d=math.hypot(ax-xa-u*(xb-xa),z-za-u*(zb-za)); cor=mistura(cor,RUGA,k*suave(w,w*.3,d)*(1-.6*u)*f)
        t=(.052-z)/.040; b=suave(.0026,.0011,abs(x-.051+.25*(z-.032)))*suave(0,.15,t)*suave(1,.85,t)*f; return mistura(cor,CIC,.85*b)
    c.pinta(PELE_,labio="#96463a",olheira=.35,extra=extra); O=[]
    for i in(0,1): O.append(c.olho(i,iris=("#2e4a1c","#a8b83c"),pupila=.36)); c.cilios(i,cor="#1c100e",grosso=.0046,asa=.007,sobe=.004)
    c.sobrancelha(0,"#5e2412",dentro=(.013,.017),pico=(.046,.030),fora=(.071,.019),grosso=.0112,claro="#96441e",corte=(.60,.70)); c.sobrancelha(1,"#5e2412",dentro=(.013,.019),pico=(.046,.036),fora=(.071,.022),grosso=.0112,claro="#96441e")
    k=Cranio(c); T=c.F["tam"]; v=lambda x,y,z:Vector((x,y,z))*T; b=Blocos(c.ar,k.C,("#54140f","#c94a16","#ffb458")); random.seed(4)
    alto=lambda az:52 if abs(az)<30 else 52-22*(abs(az)-30)/40
    b.casco([[k.p(az,el,.012) for el in range(88,int(alto((az+180)%360-180)) if abs((az+180)%360-180)<72 else -40,-8)] for az in range(0,361,9)])
    # Nuca: ondas largas que se cobrem, com a ponta virada para cima pelo vento.
    for j,(az,L,la,al) in enumerate(((100,.120,.029,0),(142,.150,.032,0),(180,.185,.034,0),(218,.160,.032,0),(260,.125,.029,0),(121,.170,.030,.010),(162,.200,.031,.011),(199,.175,.031,.011),(239,.150,.030,.010))):
        a=math.radians(az); d=Vector((math.sin(a),-math.cos(a),0)); b.faz([k.p(az,44,.014+al),k.p(az,16,.024+al),k.p(az,-12,.026+al),k.p(az,-22,.020+al)+d*.006+v(0,.003,-L*.38),k.p(az,-24,.018+al)+d*.018+v(0,.010,-L*.74),k.p(az,-24,.018+al)+d*.040+v(0,.022,-L)],la,.017,sulcos=2,cheia=.38,raiz=.75,luz=(.40,.17),tom=random.uniform(-.14,.08),n=24)
    # Camada de cima: cobre a tira dos oculos e abre mais.
    for j,(az,L,la) in enumerate(((112,.060,.030),(140,.090,.034),(166,.070,.036),(194,.095,.036),(222,.075,.034),(248,.055,.030))):
        a=math.radians(az); d=Vector((math.sin(a),-math.cos(a),0)); b.faz([k.p(az*.5+90,80,.028),k.p(az,58,.040),k.p(az,34,.044),k.p(az,12,.042),k.p(az,0,.040)+d*.014+v(0,.008,-L*.6),k.p(az,-4,.038)+d*.050+v(0,.026,-L*.9)],la*1.08,.016,sulcos=2,cheia=.42,raiz=.62,luz=(.34,.16),tom=random.uniform(-.04,.14),n=24)
    # Lados: varridos da tempora para tras, por cima da orelha.
    for s in(1,-1):
        for el,sai,L in((26,.022,.060),(4,.016,.045)): b.faz([k.p(s*64,el+14,.006),k.p(s*80,el+10,.022),k.p(s*100,el+2,.034),k.p(s*122,el-8,.042)+v(s*sai*.5,0,-.010),k.p(s*140,el-14,.046)+v(s*sai,.026,-L*.6),k.p(s*150,el-16,.050)+v(s*sai*2.4,.044,-L*.9)],.024,.014,cheia=.45,raiz=.14,luz=(.38,.15),tom=random.uniform(-.1,.1))
        b.faz([k.p(s*70,14,.004),k.p(s*74,2,.007),v(s*.092,-.028,-.045),v(s*.090,-.036,-.080)],.0092,.007,cheia=.35,raiz=.5,folga=.004,luz=(.4,.15))
    # Topo: nasce do lado esquerdo dela, sobe na testa e quebra para o lado direito e para tras, uma onda por cima da outra.
    for j,(x0,x1,h,la,y,su) in enumerate(((.066,.092,.012,.018,.020,1),(-.066,-.100,.020,.019,.016,1),(-.040,-.086,.040,.024,.008,2),(.046,.060,.034,.024,.008,2),(-.012,-.050,.058,.027,.000,2),(.022,.004,.070,.026,-.004,2))):
        m=(x0+x1)/2; b.faz([v(x0,-.074+y,.062),v(x0*.96,-.098+y,.084+h*.45),v(x0*.5+m*.5,-.078+y,.106+h*.95),v(m,-.018,.108+h),v(x1,.052,.092+h*.82),v(x1*1.08,.112,.060+h*.6),v(x1*1.16,.160,.034+h*.45)],la,.019,cheia=.46,raiz=.42,folga=.006,luz=(.30,.16),sulcos=su,quina=.7,tom=(-.10,-.08,-.02,.05,.0,.10)[j],n=26)
    b.faz([v(.010,-.100,.120),v(-.020,-.126,.118),v(-.058,-.124,.098),v(-.082,-.102,.070),v(-.094,-.080,.040)],.0120,.010,cheia=.35,raiz=.4,folga=.014,luz=(.4,.16),tom=.12)
    X=[b.junta("cabelo")]
    # Oculos de estrada na testa: duas lentes redondas, aro de couro, tira por tras do cabelo.
    for s in(1,-1):
        o_=v(s*.036,-.1125,.082); d=Vector((s*.20,-.86,.46)).normalized(); M=base(o_,d,Vector((1,0,0))); R=.0315*T
        def tor(perf,mat,nome_):
            A=[[M@Vector((r*R*math.cos(a)*1.10,r*R*math.sin(a)*.92,h)) for a in[math.tau*i/28 for i in range(28)]] for r,h in perf]; X.append(loft(nome_,A,mat,tampa=True))
        tor(((1.16,-.024),(1.20,-.006),(1.14,.004),(1.02,.006)),"couro","oculos"); tor(((1.10,.002),(1.10,.0105),(1.00,.0135),(.86,.0110),(.84,.006)),"cromo","oculos"); tor(((.88,.006),(.80,.0105),(.45,.0140),(.01,.0150)),"lente","oculos")
    fi=[v(-.012,-.128,.090),v(0,-.131,.092),v(.012,-.128,.090)]
    A=[anel(base(p,Vector((1,0,0)),(0,0,1)),.0075*T,.006*T,10) for p in fi]; X.append(loft("oculos",A,"cromo",tampa=True))
    A=[]
    for az in range(38,323,6):
        a=(az+180)%360-180; p=k.p(az,34-12*suave(60,150,abs(a)),.018+.016*suave(38,90,abs(a))); d=(p-k.C); d.z=0; d.normalize(); A.append([p+Vector((0,0,z))+d*f for z,f in((-.013,0),(-.012,.006),(.012,.006),(.013,0))])
    X.append(loft("oculos",A,"couro",fecha=False))
    return c,O,X
def listras(co,o):
    """Jaqueta: couro escuro, duas listras creme em cada braco e no peito; nas costas, roda com asas."""
    from estilo import sc; J={b.name:b.head_local for b in bpy.data.objects["esqueleto"].data.bones}
    BASE=linear("#3a2f42"); CR=linear("#f4dfae"); VI=linear("#a81e38"); LA=linear("#ff8a2a")
    B0,B1=J["braco.L"],J["antebraco.L"]; e=(B1-B0).normalized(); q=Vector((abs(co.x),co.y,co.z)); t=(q-B0).dot(e); L=(B1-B0).length; cor=BASE; nitido=lambda d:suave(.0016,-.0016,d)
    if q.x>B0.x+.02 and t>.06:
        for c0,m,cc in((.62,.013,CR),(.76,.013,CR),(.69,.0070,VI)): cor=mistura(cor,cc,nitido(abs(t-c0*L)-m))
    elif co.y>.0:
        x,z=co.x,co.z-1.415; r=math.hypot(x,z); a=math.atan2(z,x)
        roda=min(abs(r-.050)-.0085,abs(r-.013)-.0065); raios=max(abs(((a/math.tau*8)%1)-.5)*math.tau/8*r-.0030,r-.046,.010-r); d=min(roda,raios); cor=mistura(cor,CR,nitido(d)); cor=mistura(cor,VI,nitido(r-.007))
        # Asas: tres penas de cada lado, cada uma mais curta.
        ax=abs(x)
        for i,(z0,x1,w) in enumerate(((.026,.150,.0105),(.004,.132,.0095),(-.017,.108,.0085))):
            u=(ax-.066)/(x1-.066); meio=z0+.030*max(0,u)**1.6; cor=mistura(cor,LA if i==2 else CR,nitido(max(abs(z-meio)-w*(1-.75*max(0,u)**2),.066-ax,ax-x1)))
        # Fita vinho em cima e embaixo.
        for zc,h in((.093,.0055),(-.078,.0055)): cor=mistura(cor,VI,nitido(max(abs(z-zc+.9*x*x)-h,ax-.150)))
    return cor
def jeans(co,o):
    f=suave(.03,-.07,co.y); g=f*(.7*math.exp(-((co.z-.90)/.14)**2)+.6*math.exp(-((co.z-.58)/.07)**2))+.45*suave(0,.09,co.y)*math.exp(-((co.z-1.02)/.09)**2); return mistura(linear("#474c66"),linear("#8f98b4"),min(1,g))
def couro_(co,o):
    """Perneira: couro gasto claro no joelho e na coxa; listra clara do lado de fora."""
    f=suave(.03,-.07,co.y); g=f*(.6*math.exp(-((co.z-.86)/.13)**2)+.7*math.exp(-((co.z-.58)/.07)**2)); return mistura(linear("#6a1f30"),linear("#a8484a"),min(1,g))
def arruma():
    from estilo import cobre; cobre("jaqueta",listras); cobre("calca",jeans); cobre("perneira",couro_)
if __name__=="__main__":
    from estilo import principal
    principal(A_,cara,depois=arruma,pescoco=1.605,emenda=.048,raio=.22,liso={"*":10,"jaqueta":18,"calca":25,"perneira":20,"regata":20,"corpo":30,"bota":10},plano={"jaqueta":7,"calca":7,"perneira":7,"regata":4,"bota":6,"corpo":6},pele_corpo=PELE_,
        cores_novas={"jaqueta":"#3a2f42","forro":"#d89a30","regata":"#f0e2c0","couro":"#352a36","couro2":"#8a4e30","creme":"#f4dfae","sola":"#241c28","ferro":"#aeb0be","cromo":"#e2e6f2","ferro2":"#767486","vinho":"#a81e38","aceso":"#ff8a2a","lente":"#ffb030"})
