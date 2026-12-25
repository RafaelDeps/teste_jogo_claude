"""Cabeca nova do Ronin (014): rosto comprido e seco, sobrancelha branca em asa, barba em bico com amarra e coque alto."""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[A_+"/../oficina"]
from cabeca import *; from blocos import *
def cara():
    PELE="#c98a62"; cores({"pele":PELE,"olho":"#ffffff","cabelo":"#d5d1cb"})
    c=Cabeca(homem=.95,tam=.87,largo=.88,cranio_z=.82,baixo=1.06,queixada=.96,queixo=.92,maca=.012,bochecha=.015,sobrolho=.011,tempora=.04,testa=.003,olho=.78,abre=.78,inclina=8,palpebra=17,baixa=1,saco=.003,
        nariz=1.02,nariz_l=.94,ponte=.008,gancho=.006,nariz_z=-.003,boca=1.08,labio=.55,canto_e=-.0015,canto_d=.0015,orelha=.70,pescoco=.92)
    RU=linear("#7e4630"); RASPA=linear("#9a8f8c"); CIC=linear("#e0b090")
    def extra(q,cor):
        x,y,z=q; ax=abs(x); f=suave(-.03,-.05,y); ang=math.atan2(ax,-(y-.012))
        for i,z0 in enumerate((.060,.074)): b=suave(.0020,.0006,abs(z-z0-.05*ax-.003*math.cos(x*60)))*suave(.045-.008*i,.02,ax)*f; cor=mistura(cor,RU,.45*b)
        t=(-.048-z)/.030; b=suave(.0030,.0008,abs(ax-.030-.012*suave(0,1,t)))*suave(0,.25,t)*suave(1.05,.7,t)*f; cor=mistura(cor,RU,.6*b)
        for d in(-.40,0,.35): t=(ax-.074)/.020; b=suave(.0017,.0005,abs(z-d*(ax-.070)))*suave(0,.25,t)*suave(1,.5,t); cor=mistura(cor,RU,.45*b)
        # Corte antigo de espada na face direita.
        t=(x+.082)/.050; b=suave(.0026,.0010,abs(z+.030+.45*(x+.057)))*suave(0,.15,t)*suave(1,.8,t)*f; cor=mistura(cor,CIC,.85*b)
        return mistura(cor,RASPA,.45*suave(.030,.062,z)*suave(1.02,1.22,ang)*suave(.105,.100,ax))
    c.pinta(PELE,labio="#96584a",olheira=.6,extra=extra); O=[]
    for i in(0,1): O.append(c.olho(i,iris=("#1f7c94","#a8f6ff"),pupila=.30)); c.cilios(i,cor="#4a3630",grosso=.0030,asa=0,baixo=0)
    for i in(0,1): c.sobrancelha(i,"#b0a8a8",dentro=(.012,.016),pico=(.046,.036),fora=(.084,.030),grosso=.0165,fundo=.0095,claro="#ffffff")
    k=Cranio(c); T=c.F["tam"]; v=lambda x,y,z:Vector((x,y,z))*T; TONS=("#7f7788","#d6d2d6","#ffffff"); b=Blocos(c.ar,k.C,TONS)
    b.casco([[k.p(az,el,.0075) for el in range(88,(50 if abs((az+180)%360-180)<58 else 24 if abs((az+180)%360-180)<112 else -24),-6)] for az in range(0,361,8)])
    NO=k.p(180,64,.022)
    for i in range(20):
        az=(i+.5)*18-180; a=abs(az); e0=53 if a<50 else 42 if a<72 else 27 if a<112 else -18 if a>140 else 4; L=k.p(az,72 if a<100 else 52,.016)
        b.faz([k.p(az,e0,.0015),k.p(az,e0+(66-e0)*.45,.013),L,NO+(L-NO)*.35,NO],(.0175 if a<112 else .0225)*T/.87,.009,cheia=.80,raiz=.45,luz=(.28,.13),tom=.07*(i%2),n=20)
    # Coque: laco dobrado e pontas soltas que apontam para tras.
    D=Vector((0,.55,.83)); argola(NO+D*.012,D,.020,.013,"aceso","cordao_c",voltas=2)
    for i in range(7): a=math.tau*i/7; r=Vector((math.cos(a),math.sin(a)*.83,-math.sin(a)*.55)); b.faz([NO+D*.018+r*.006,NO+D*.050+r*.020,NO+D*.080+r*.026,NO+D*.105+r*.030+v(0,.012,-.004),NO+D*.118+r*.042+v(0,.022,-.012)],.017,.010,cheia=.5,raiz=.5,folga=None,luz=(.4,.2),tom=.06*(i%2))
    for s,L in((1,.10),(-1,.13)): b.faz([k.p(s*56,50,.004),v(s*.082,-.066,.066),v(s*.097,-.056,.010),v(s*.092,-.050,-.04),v(s*.080,-.058,-L)],.0095,.007,cheia=.45,luz=(.4,.2),folga=.006)
    cab=b.junta("cabelo")
    ba=barba(c,k,TONS,desce=.165,junta=.80,larg=.018,esp=.011,az0=66,el0=-34,n=5,frente=.020); bigode(c,ba,larg=.0115,esp=.0085,abre=.050,cai=.055); br=ba.junta("barba")
    q=[x.co for x in br.data.vertices if abs(x.co.z-(c.chin-.085)*T)<.010 and abs(x.co.x)<.03 and x.co.y<-.06*T]; m=sum(q,Vector())/len(q); rx=max(abs(p.x-m.x) for p in q); ry=max(abs(p.y-m.y) for p in q); argola(m,(0,.05,1),rx*1.06,.011,"faixa","cordao_b",voltas=2,ry=ry*1.08)
    r=[o for o in bpy.data.objects if o.name.startswith("cordao_")]; return c,O,[cab,br]+r
if __name__=="__main__":
    from estilo import principal
    principal(A_,cara,tira=("barba","cordao_b","cordao_c",("risco","ponto")),pescoco=1.500,emenda=.050,liso={"*":15,"quimono":35,"hakama":35,"corpo":35},plano={"quimono":10,"hakama":10,"corpo":6},pele_corpo="#c98a62",
        cores_novas={"quimono":"#3b4676","forro":"#c2482c","gola":"#f0e4c4","hakama":"#4a4260","faixa":"#d63f26","faixa2":"#a02c20","pano":"#e0d2b0","palha":"#e6b85e","palha2":"#c4954a","corda":"#a87c48","laca":"#2a2436","laca2":"#a02a22","ouro":"#e6ad4c","couro":"#4a3140"})
