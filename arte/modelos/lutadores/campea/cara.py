"""Cabeca nova da Campea (014): queixada larga, nariz que ja quebrou, sorriso de quem ganhou; lados raspados, trancas rentes ate o rabo alto."""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[A_+"/../oficina"]
from cabeca import *; from blocos import *; import random
def cara():
    PELE="#a8674a"; cores({"pele":PELE,"olho":"#ffffff","cabelo":"#2a1a16"})
    c=Cabeca(homem=.42,tam=.90,largo=.98,cranio_z=.84,queixada=1.06,queixo=1.00,queixo_y=.004,maca=.010,bochecha=.004,sobrolho=.006,olho=.88,abre=.90,inclina=7,palpebra=11,nariz=.92,nariz_l=1.06,asa=1.04,ponte=.004,
        boca=1.38,labio=.86,canto_e=.0010,canto_d=.0065,orelha=.60,pescoco=1.14)
    OURO=linear("#ffc23c"); RASPA=linear("#3a231d"); CIC=linear("#d8a184")
    def extra(q,cor):
        x,y,z=q; ax=abs(x); f=suave(-.02,-.045,y); ang=math.atan2(ax,-(y-.012))
        lin=.078-.022*suave(.55,.85,ang)-.030*suave(1.0,1.25,ang)*(1-suave(1.5,1.62,ang))-.075*suave(1.7,2.1,ang); cor=mistura(cor,RASPA,.78*suave(lin-.003,lin+.003,z)*suave(.106,.100,ax))
        # Pintura de guerra: faixa que desce sobre o olho direito e raio na maca esquerda.
        t=(.074-z)/.122; w=.0115*(1-.75*suave(.55,1,t)); d=abs(x+.040+.004*math.sin(z*60)); cor=mistura(cor,OURO,.95*suave(w,w-.0022,d)*suave(0,.04,t)*suave(1.0,.96,t)*f)
        for (xa,za,xb,zb) in((.078,-.018,.050,-.034),(.050,-.034,.068,-.037),(.068,-.037,.044,-.058)):
            u=max(0,min(1,((x-xa)*(xb-xa)+(z-za)*(zb-za))/((xb-xa)**2+(zb-za)**2))); d=math.hypot(x-xa-u*(xb-xa),z-za-u*(zb-za)); cor=mistura(cor,OURO,.95*suave(.0042,.0024,d)*f)
        t=(x-.036)/.030; b=suave(.0024,.0010,abs(z-.050-.5*(x-.050)))*suave(0,.2,t)*suave(1,.8,t)*f; return mistura(cor,CIC,.85*b)
    c.pinta(PELE,labio="#8c3f3c",olheira=.35,extra=extra); O=[]
    for i in(0,1): O.append(c.olho(i,iris=("#4a2410","#d98a2e"),pupila=.38)); c.cilios(i,cor="#1c100e",grosso=.0042,asa=.006,sobe=.005)
    c.sobrancelha(0,"#22130f",dentro=(.013,.018),pico=(.045,.036),fora=(.070,.024),grosso=.0118,corte=(.54,.62)); c.sobrancelha(1,"#22130f",dentro=(.013,.014),pico=(.045,.030),fora=(.070,.020),grosso=.0118)
    k=Cranio(c); T=c.F["tam"]; v=lambda x,y,z:Vector((x,y,z))*T; b=Blocos(c.ar,k.C,("#140b0a","#3d251e","#96623f"))
    L=lambda az:46 if abs(az)<30 else 46-14*(abs(az)-30)/30
    b.casco([[k.p(az,el,.004) for el in range(88,int(L((az+180)%360-180)) if abs((az+180)%360-180)<62 else 34,-6)] for az in range(0,361,8)])
    # Trancas rentes: gomos em corrente que correm da testa ate a base do rabo.
    NO=Vector((0,.190,.150))
    def alto(x,y): h=c.ar.ray_cast(Vector((x,y*T,.4)),Vector((0,0,-1)),1); return h[0]+h[1]*.010
    for az in(-64,-46,-28,-9.5,9.5,28,46,64):
        x=az*.00098*T; P=[k.p(az,L(az),.004),k.p(az,58,.010)]+[alto(x*f,y) for f,y in((1.0,-.030),(1.02,.010),(.94,.055),(.70,.100))]+[NO+Vector((x*.35,-.014,-.006))]; q=curva(P,60)
        for i in range(0,58,3):
            a,z_=q[i],q[min(60,i+5)]; lado=(z_-a).normalized().cross((a-k.C).normalized())*.0045*(1 if i//4%2 else -1); b.faz([a+lado,a.lerp(z_,.5)+lado*.6,z_-lado*.4],.0098*T/.9,.0095,cheia=.55,raiz=.55,folga=.001,n=8,luz=(.45,.3))
    b.faz([NO+Vector((0,-.045,-.022)),NO+Vector((0,-.02,.0)),NO+Vector((0,.012,.006)),NO+Vector((0,.030,.008))],.040,.026,cheia=.85,raiz=.6,folga=None)
    return c,O,[b.junta("cabelo")]
if __name__=="__main__":
    from estilo import principal
    principal(A_,cara,tira=("argola",),pescoco=1.735,emenda=.050,raio=.23,liso={"*":10,"malha":35,"corpo":25,"tranca":3},plano={"malha":8,"corpo":8},pele_corpo="#a8674a",
        cores_novas={"malha":"#b01440","vivo":"#ffc23c","couro":"#33242e","couro2":"#6b3a30","bota":"#33262f","sola":"#f0e2c4","cadarco":"#fff0c8","almofada":"#2c2430","ouro":"#ffb52e","ouro2":"#c97a1e","esmalte":"#c41240","fitacrepe":"#f0e4cc"})
