"""Cabeca nova do DJ (014): queixo afiado, sorriso de lado, cavanhaque desenhado; cachos loiros em cima e lado raspado em degrade."""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[A_+"/../oficina"]
from cabeca import *; from blocos import *; import random
def cara():
    PELE="#96603f"; cores({"pele":PELE,"olho":"#ffffff","cabelo":"#f0d98a"})
    c=Cabeca(homem=.72,tam=.865,largo=.92,cranio_z=.82,baixo=1.02,queixada=.98,queixo=.84,queixo_y=.004,maca=.007,bochecha=.008,sobrolho=.004,olho=.86,abre=.92,inclina=4,palpebra=11,nariz=.92,nariz_l=1.12,asa=1.10,nariz_y=-.04,
        boca=1.32,labio=.98,canto_e=.0070,canto_d=.0010,orelha=.60,pescoco=.98)
    PEL=linear("#2e1a14"); LOI=linear("#8f6d3a"); L1,L2,L3=c.lab
    def extra(q,cor):
        x,y,z=q; ax=abs(x); ang=math.atan2(ax,-(y-.012)); f=suave(-.02,-.04,y)
        # Degrade do lado: cheio em cima, some na orelha. Dois riscos de navalha na esquerda.
        linha=.088-.030*suave(.50,.72,ang)-.028*suave(1.05,1.25,ang)*(1-suave(1.5,1.62,ang))-.075*suave(1.7,2.1,ang); w=suave(linha-.003,linha+.003,z)*suave(.105,.100,ax); w*=.35+.65*suave(-.01,.075,z)
        for d in(0,.012):
            if x>0: w*=1-.95*suave(.0030,.0016,abs(z-.045-d-.35*(y-.01)))*suave(-.055,-.045,y)*suave(.06,.05,y)
        cor=mistura(cor,LOI,.80*w)
        # Bigode fino e cavanhaque.
        m=suave(.0036,.0018,abs(z-(L1+.0075-.20*max(0,ax-.012))))*suave(.036,.030,ax)*suave(.002,.006,ax)*f; g=suave(.0165,.0135,math.hypot(ax*.9,(z-(L3-.0135))*1.05))*suave(L3-.0002,L3-.0030,z)*f; p=suave(.0055,.0035,ax)*suave(L3+.001,L3-.001,z)*suave(L3-.012,L3-.008,z)*f
        return mistura(cor,PEL,.85*max(m,g,p))
    c.pinta(PELE,labio="#8a4a42",olheira=.3,extra=extra); O=[]
    for i in(0,1): O.append(c.olho(i,iris=("#3a2012","#a8703a"),pupila=.42)); c.cilios(i,cor="#1c110e",grosso=.0034,asa=.002,sobe=.001,baixo=0)
    c.sobrancelha(0,"#4a3018",dentro=(.013,.022),pico=(.045,.040),fora=(.069,.026),grosso=.0098,claro="#a88040",corte=(.60,.68)); c.sobrancelha(1,"#4a3018",dentro=(.013,.018),pico=(.045,.032),fora=(.069,.020),grosso=.0098,claro="#a88040")
    k=Cranio(c); T=c.F["tam"]; b=Blocos(c.ar,k.C,("#8a5a22","#eebf55","#fff0b8")); random.seed(3)
    b.casco([[k.p(az,el,.010*suave(38,60,el)+.002) for el in range(88,(36 if abs((az+180)%360-180)<112 else 18),-8)] for az in range(0,361,12)])
    # Cachos grandes: mais altos na frente, tombados para a direita dele.
    for el,n,r,al in((22,17,.0175,.004),(33,15,.0185,.007),(44,13,.0205,.010),(58,10,.0225,.018),(72,7,.024,.024),(88,1,.025,.028)):
        for i in range(n):
            az=360*(i+.5*(el//14%2))/n+random.uniform(-6,6)
            if el<40 and abs((az+180)%360-180)<(128 if el<30 else 112): continue
            f=max(0,math.cos(math.radians(az))); p=k.p(az,el-(6*(1-f) if el<50 else 0),al*T+.012*f); b.cacho(p,r*T*random.uniform(.9,1.15)*(1+.18*f),semente=i*5+el,tom=random.uniform(-.10,.10))
    for x,z,r in((-.050,.090,.016),(-.022,.088,.018),(.012,.092,.017)): p,n=c.na_pele(x*T,z*T); b.cacho(p+n*.016,r*T,semente=int(x*700),tom=.08)
    return c,O,[b.junta("cabelo")]
def arruma():
    """Oculos sobem para a ponte do nariz novo e o fone encosta nas orelhas."""
    for o in bpy.data.objects:
        n=o.name.split(".")[0]
        if n in("lente","armacao"):
            for v in o.data.vertices: f=suave(.02,-.01,v.co.y+.138); v.co.y-=.030*f; v.co.x*=1+.10*f; v.co.z=1.744+(v.co.z-1.740)*(1+.12*f)
        if n=="fone":
            for v in o.data.vertices: v.co.x-=math.copysign(min(.016,abs(v.co.x)*.15),v.co.x); v.co.y-=.020; v.co.z-=.010+.030*suave(1.86,1.95,v.co.z)
if __name__=="__main__":
    from estilo import principal
    principal(A_,cara,tira=(),depois=arruma,pescoco=1.588,emenda=.040,liso={"*":15,"calca":35,"jaqueta":25,"camisa":20,"corpo":30,"tenis":4},plano={"calca":10,"jaqueta":10,"camisa":6,"tenis":3},pele_corpo="#96603f",
        cores_novas={"puffer":"#ff2f86","puffer2":"#34255c","forro":"#ffb13d","camisa":"#f0e8da","calca":"#1c6a78","faixa":"#fbf3e4","faixa2":"#ff2f86","tenis":"#f4eee0","tenis2":"#22cbbd","sola":"#e9dfcc","borracha":"#332f42","plastico":"#3a3450","cone":"#5a5470","madeira":"#c4824a","cabo":"#2a2438"})
