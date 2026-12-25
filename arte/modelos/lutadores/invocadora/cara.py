"""Cabeca nova da Invocadora (014): sessenta anos bem vividos, macas altas, nariz de aguia, olhar de gelo; cabelo branco puxado para a tranca."""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[A_+"/../oficina"]
from cabeca import *; from blocos import *
def cara():
    PELE="#d6a184"; cores({"pele":PELE,"olho":"#ffffff","cabelo":"#dcdadd"})
    c=Cabeca(homem=.30,tam=.87,largo=.90,cranio_z=.84,baixo=1.07,queixada=.96,queixo=.86,queixo_y=.004,maca=.011,bochecha=.013,sobrolho=.005,tempora=.03,olho=.84,abre=.84,inclina=7,palpebra=15,baixa=1,saco=.002,
        nariz=.98,nariz_l=.86,ponte=.008,gancho=.004,nariz_z=-.002,boca=1.22,labio=.52,canto_e=.0015,canto_d=-.0015,orelha=.64,pescoco=.96)
    GAR=linear("#a2584c"); RU=linear("#8d5344"); FRIO=linear("#5b6f8e")
    def extra(q,cor):
        x,y,z=q; f=suave(-.03,-.05,y); ax=abs(x)
        # Marca de garra: tres riscos da testa a maca esquerda.
        for i,(x0,z0,z1) in enumerate(((.034,.066,-.040),(.049,.074,-.052),(.064,.062,-.042))):
            t=(z0-z)/(z0-z1); b=suave(.0024,.0010,abs(x-x0-.010*t))*suave(-.02,.12,t)*suave(1.02,.80,t)*suave(-.01,-.03,y); cor=mistura(cor,GAR,.75*b)
        # Vinco do sorriso e do canto do olho, em traco de pincel, sem ruga miuda.
        t=(-.052-z)/.030; b=suave(.0026,.0008,abs(ax-.030-.012*suave(0,1,t)))*suave(0,.25,t)*suave(1.05,.7,t)*f; cor=mistura(cor,RU,.55*b)
        for d in(-.35,.10): t=(ax-.078)/.018; b=suave(.0017,.0005,abs(z-.001-d*(ax-.074)))*suave(0,.25,t)*suave(1,.5,t); cor=mistura(cor,RU,.45*b)
        d=math.hypot((ax-.050)/.036,(z-.016)/.018); return mistura(cor,FRIO,.42*suave(1,.3,d)*f)
    c.pinta(PELE,labio="#a4605a",olheira=.55,extra=extra); O=[]
    for i in(0,1): O.append(c.olho(i,iris=("#2f6f9c","#b8ecff"),pupila=.32)); c.cilios(i,cor="#4a4250",grosso=.0036,asa=.005,sobe=.003,baixo=.0008)
    for i in(0,1): c.sobrancelha(i,"#b9b4c0",dentro=(.013,.019),pico=(.046,.037),fora=(.070,.022),grosso=.0098,claro="#f4f2f6",corte=(.42,.52) if i==0 else None)
    k=Cranio(c); T=c.F["tam"]; v=lambda x,y,z:Vector((x,y,z))*T; b=Blocos(c.ar,k.C,("#77718c","#d5d2dd","#ffffff"))
    b.casco([[k.p(az,el,.005) for el in range(88,(46 if abs((az+180)%360-180)<62 else -34),-7)] for az in range(-62,64,8)]); b.casco([[k.p(az,el,.005) for el in range(88,(2 if abs((az+180)%360-180)<112 else -40),-10)] for az in range(62,300,8)])
    # Tudo corre da testa para o no baixo, atras a esquerda: gomos largos lado a lado.
    NO=v(.050,.150,-.075)
    for az,e0,la,al in((0,50,.021,.016),(-22,49,.021,.016),(-44,44,.021,.015),(-66,34,.021,.013),(-86,16,.019,.011),(22,49,.021,.016),(44,44,.021,.015),(66,34,.020,.013),(86,16,.018,.010)):
        s=1 if az>=0 else -1; a1=az+(150-abs(az))*s*.42 if abs(az)>1 else 178; b.faz([k.p(az,e0,.002),k.p(az*1.06,e0+17,al),k.p(a1 if abs(az)>30 else (178-3*az),62-abs(az)*.35 if abs(az)<30 else 50-abs(az)*.30,al+.004),k.p(az*.2+s*150 if abs(az)>1 else 178,16-abs(az)*.10,al),NO+(k.p(178,-12,.0)-NO)*.35,NO],la*T/.87,.013,cheia=.82,raiz=.45,luz=(.22,.12),tom=.05*(abs(az)//22%2),n=24)
    b.faz([NO+v(-.02,-.02,.02),NO+v(.0,.012,.008),NO+v(.016,.016,-.012),NO+v(.030,.010,-.030)],.030,.024,cheia=.8,raiz=.7,folga=None)
    # Duas mechas soltas emolduram o rosto.
    for s,L in((1,.125),(-1,.100)): b.faz([k.p(s*48,46,.004),v(s*.082,-.076,.060),v(s*.100,-.066,.005),v(s*.097,-.058,-.05),v(s*.088,-.060,-L)],.012,.008,cheia=.45,luz=(.4,.2),folga=.006)
    return c,O,[b.junta("cabelo")]
if __name__=="__main__":
    from estilo import principal
    principal(A_,cara,tira=(("risco","costura"),),pescoco=1.630,emenda=.026,
        liso={"*":20,"calca":30,"la":30,"casaco":25,"aba":25,"corpo":30,"bota":20,"tranca":3,"gola":0,"pelo_barra":0,"pelo_frente":0},plano={"casaco":10,"aba":10,"bota":8,"calca":8,"la":5},pele_corpo="#d6a184",
        cores_novas={"couro":"#8a5436","couro2":"#b5764a","couro3":"#5d3f3c","pelo":"#b8adb0","la":"#a63236","calca":"#3f4a66","cinto":"#4c3230","bronze":"#dba04a","osso":"#f2e6c6","faixa":"#b8a184"})
