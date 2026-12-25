"""Cabeca nova do Elementalista (014): rosto largo e cansado, sobrancelha pesada, nariz que ja quebrou, barba em blocos com a tranca no meio."""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[A_+"/../oficina"]
from cabeca import *; from blocos import *
def cara():
    PELE="#d08f68"; cores({"pele":PELE,"olho":"#ffffff","cabelo":"#5a3520"})
    c=Cabeca(homem=1.0,tam=.88,largo=.93,cranio_z=.80,queixada=1.04,queixo=1.05,sobrolho=.010,maca=.006,bochecha=.004,olho=.80,abre=.84,inclina=-5,palpebra=16,baixa=2,saco=.003,
        nariz=1.10,nariz_l=1.06,ponte=.006,gancho=.004,boca=1.15,labio=.8,canto_e=-.001,canto_d=-.001,orelha=.62,pescoco=1.08)
    OL=linear("#8a4a3a"); CIC=linear("#b8664a")
    def extra(q,cor):
        x,y,z=q; d=math.hypot((abs(x)-.040)/.030,(z+.026)/.010); cor=mistura(cor,OL,.45*suave(1,.3,d)*suave(-.03,-.05,y))
        # Cicatriz clara que corta a sobrancelha direita.
        t=(z+.004)/.062; b=suave(.0024,.0010,abs(x+.050-.012*t))*suave(-.35,-.2,t)*suave(1.05,.9,t)*suave(-.03,-.05,y); return mistura(cor,CIC,.8*b)
    c.pinta(PELE,labio="#a8604c",olheira=.5,extra=extra); O=[]
    for i in(0,1): O.append(c.olho(i,iris=("#4a2c14","#c07a2c"),pupila=.38)); c.cilios(i,cor="#2a1810",grosso=.0030,asa=0,baixo=0)
    c.sobrancelha(0,"#4a2a18",dentro=(.013,.019),pico=(.044,.031),fora=(.072,.012),grosso=.0145,fundo=.0070,claro="#8a5632"); c.sobrancelha(1,"#4a2a18",dentro=(.013,.019),pico=(.044,.031),fora=(.072,.012),grosso=.0145,fundo=.0070,claro="#8a5632",corte=(.52,.60))
    k=Cranio(c); T=c.F["tam"]; v=lambda x,y,z:Vector((x,y,z))*T; TONS=("#2c170d","#62391f","#b8743e"); b=Blocos(c.ar,k.C,TONS)
    # Lados baixos; em cima, topete pesado que nasce na risca da direita e tomba para a esquerda dele.
    b.casco([[k.p(az,el,.004+.004*suave(0,.3,j/9)) for j,el in enumerate(range(88,-32,-12))] for az in range(74,290,8)]); b.casco([[k.p(az,el,.005) for el in range(88,44,-8)] for az in range(-74,82,8)])
    for az,L in((80,.04),(100,.055),(122,.07),(146,.08),(170,.085),(194,.08),(218,.075),(242,.06),(264,.045),(284,.03)):
        b.faz([k.p(az,64,.004),k.p(az,38,.015),k.p(az+3,10,.017),k.p(az+5,-16,.013)+Vector((0,.004,-L*.55))],(.028 if 90<az<270 else .023),.012,cheia=.5,raiz=.4,luz=(.35,.14),n=16,tom=.08*(az//22%2))
    for i,(y0,al,z1,la) in enumerate(((80,.018,-10,.026),(40,.030,-2,.027),(0,.040,8,.028),(-20,.044,20,.026))):
        a0=-62+i*4; e0=(56,66,76,82)[i]; q=[k.p(a0,e0-6,.002),k.p(a0*.8,e0+8,al),k.p((14,30,46,64)[i],(58,60,60,58)[i],al+.006),k.p((40,56,74,94)[i],(34,30,28,26)[i],al*.75+.004),k.p((52,68,86,104)[i],z1,.018)]
        b.faz(q,la,.017,cheia=.55,raiz=.5,luz=(.34,.13),quina=.25)
    b.faz([k.p(-40,60,.004),k.p(-10,62,.030),k.p(20,50,.034),v(.074,-.116,.040),v(.090,-.104,-.006)],.016,.010,cheia=.4,luz=(.4,.15))
    cab=b.junta("cabelo")
    ba=barba(c,k,TONS,desce=.125,junta=.42); bigode(c,ba,larg=.014,abre=.052,cai=.030); br=ba.junta("barba")
    return c,O,[cab,br]
if __name__=="__main__":
    from estilo import principal; from mathutils import Vector as V_
    principal(A_,cara,tira=("barba",("risco","costura"),"fio"),antes=lambda:[bpy.data.objects.remove(o) for o in list(bpy.data.objects) if o.type=='MESH' and o.name.startswith("marca") and max(v.co.z for v in o.data.vertices)>1.60],pescoco=1.550,garganta=.090,
        liso={"*":25,"calca":40,"manto":30,"corpo":35,"pedra":2,"tranca":2},plano={"calca":10,"manto":8,"saia":8,"corpo":6,"pedra":10},pele_corpo="#d08f68",
        cores_novas={"manto":"#cf5a26","forro":"#7a2f1c","azul":"#3d7fa8","ouro":"#f0b445","creme":"#ecd09a","calca":"#5c5470","faixa":"#dcc596","faixa2":"#c4a878","corda":"#b88a4a","pedra":"#8d8a92","cabaca":"#d08a34","metal":"#c0b49a"})
