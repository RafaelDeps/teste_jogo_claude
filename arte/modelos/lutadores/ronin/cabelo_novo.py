"""Cabelo do Ronin como no retrato: cinza, todo puxado para um coque cheio no alto, fios caindo na testa e na frente das orelhas."""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[A_,A_+"/../oficina"]
from penteado import *
import bmesh
BASE="#8d9097"; TONS=tuple(linear(h) for h in("#2c2f37","#5c6069","#858a93","#c3c7ce")); LUZ=.34; C=(0,-.020,1.690); FORMA={"C":C}; LIMPA=(33,-.142)
LINHA=[(0,1.758),(14,1.767),(30,1.764),(40,1.746),(47,1.714),(53,1.684),(60,1.664),(78,1.650),(86,1.656),(95,1.700),(112,1.678),(135,1.650),(180,1.628)]; NO=(0,.040,1.832); EIXO=Vector((0,.26,.97)).normalized()
def mechas(corpo):
    K=Cabeca(corpo,C,LINHA); r=random.Random(5); L=[]; no=V(NO)
    sobe=lambda t:math.sin(math.pi*min(1,t*1.1+.08))
    L+=K.leque(26,NO,lambda t,f:.004+.005*sobe(t),.0060,lambda i:r.uniform(-.26,-.10),1.5,varia=lambda i:.0015*(i%2),sobe=True)
    L+=K.leque(30,NO,lambda t,f:.007+.009*sobe(t),.0065,lambda i:r.uniform(-.10,.16),1.25,.5,varia=lambda i:(-.001,.003,.001)[i%3],sobe=True)
    # Coque: gomos que saem do no, abrem e fecham no alto.
    X=V((1,0,0)); Y=EIXO.cross(X)
    for k in range(11):
        a=math.tau*k/11+.2; u=X*math.cos(a)+Y*math.sin(a); L.append(([no-EIXO*.002+u*.006,no+EIXO*.014+u*.017,no+EIXO*.034+u*.029,no+EIXO*.056+u*.028,no+EIXO*.072+u*.012,no+EIXO*.070-u*.012,no+EIXO*.050-u*.018],.0135,.0080,r.uniform(-.12,.18)))
    for k in range(4): a=math.tau*k/4+.6; u=X*math.cos(a)+Y*math.sin(a); L.append(([no+EIXO*.066+u*.010,no+EIXO*.082+u*.013,no+EIXO*.092+u*(.022+.006*(k%2))],.0060,.0045,.10))
    # Fios da testa: saem da linha, fazem um arco curto e caem ate a maca do rosto.
    for s,x,comp,ab,w in((1,.036,.100,.020,.0078),(1,.043,.120,.021,.0060),(1,.030,.072,.018,.0042),(-1,.037,.092,.021,.0078),(-1,.045,.116,.020,.0056)):
        h=K.ar.ray_cast(V((s*x,-.5,1.757)),V((0,1,0)))[0]; L.append(([h+V((0,.004,.002)),h+V((s*.006,-.016,.010)),h+V((s*ab*.8,-.021,-.018)),h+V((s*ab,-.020,-comp*.6)),h+V((s*ab*.95,-.012,-comp))],w,.0048,r.uniform(.0,.18)))
    # Na frente das orelhas, ate o queixo.
    for s in(1,-1):
        for k in range(3):
            h=K.nasce(s*(66+8*k),.006); comp=(.128,.104,.146)[k]; L.append(([h,h+V((s*.011,-.006,-.010)),h+V((s*.015,-.005,-comp*.4)),h+V((s*.012,-.004,-comp*.75)),h+V((s*(.006+.002*k),-.002+.004*k,-comp))],.0066,.0050,r.uniform(-.15,.12)))
    return K.solta(L)+sobrancelhas(Rosto(corpo,A_+"/desenho"),1.35,.0058,3,.0,-.10)
def barba(corpo):
    """Bigode grosso que passa do queixo e barba cheia que fecha no cordao, em panos largos como o cabelo."""
    R=Rosto(corpo,A_+"/desenho"); r=random.Random(9); L=[]; em=R.em; zn=R.xz(2)[1]; zb=R.xz(13)[1]; zl=R.xz(17)[1]; zq=R.xz(152)[1]; xc=.0232
    q=em(0,zq+.006); T=V((.002,q.y-.012,zq-.052)); fim=V((.006,q.y-.004,zq-.165))
    # De baixo do queixo, para fechar o fundo.
    for k in range(7): a=(k-3)/3; L.append(([V((a*.030,q.y+.030-.012*(1-a*a),zq+.012+.014*abs(a))),V((a*.032,q.y+.010-.012*(1-a*a),zq-.012)),T+V((a*.010,.010,.012)),T+V((a*.006,.006,-.004))],[.0100,.0120,.0080,.0050],.0075,r.uniform(-.28,-.12)))
    # Da frente: nasce logo abaixo do labio e na lateral do queixo, cobre o queixo todo.
    for cam,(n,ab,zz,f) in enumerate(((9,.0335,.0,.0050),(8,.028,.006,.0100))):
        for k in range(n):
            a=(k-(n-1)/2)/((n-1)/2); x=a*ab; z=zl-.0085-zz-.010*a*a*(1 if cam else -.6); p=em(x,z,-.0015); m1=em(x*1.02,(z+zq)/2,f); p.y=min(p.y,q.y+.030); m1.y=min(m1.y,q.y+.022); m2=V((x*.80,min(m1.y,q.y)-.006-.004*(1-a*a),zq-.012))
            L.append(([p,m1,m2,T+V((a*.0105,-.004*(1-a*a)-.002,.012)),T+V((a*.007,-.003,-.003))],[.0062,.0098,.0100,.0062,.0045],.0070,r.uniform(-.10,.18)))
    # Ponta depois do cordao: abre um pouco e afina.
    for k in range(8):
        a=math.tau*k/8+.3; u=V((math.cos(a),math.sin(a)*.8,0)); L.append(([T+u*.004+V((0,0,.002)),T+u*.011+V((0,0,-.020)),T.lerp(fim,.5)+u*.0125,T.lerp(fim,.80+.05*(k%3))+u*.007,fim+u*.002+V((0,0,.018*(k%3)))],[.0060,.0090,.0095,.0060,.0018],.0062,r.uniform(-.12,.18)))
    # Bigode: nasce debaixo do nariz, faz a curva por fora da boca e desce em ponta.
    for s in(1,-1):
        for k in range(6):
            f=k/5; z0=zn-.0045-.0042*(1-f); desce=(.034,.050,.066,.074,.062,.046)[k]; fo=.0060+.0030*math.sin(math.pi*f); cx=xc+.0015+.0085*f
            L.append(([em(s*(.0015+.0035*f),z0+.001,-.001),em(s*(.0095+.003*f),z0+.0018*f-.0012,fo+.0025),em(s*(cx*.82),zb+.0075+.0055*f,fo+.0030),em(s*(cx+.0035),zb-.004+.003*f,fo+.0020),V((s*(cx+.0075),em(s*(cx+.004),zb-.022,fo).y-.002,zb-.004-desce*.55)),V((s*(cx+.0040+.004*f),em(s*(cx),zb-.030,fo).y-.004,zb-.004-desce))],[.0030,.0062,.0074,.0070,.0056,.0012],.0060,r.uniform(-.08,.18)))
    return L,T
def antes(corpo):
    for o in list(bpy.data.objects):
        if o.name.split(".")[0] in("barba","cordao_b","cordao_c"): bpy.data.objects.remove(o)
def depois(corpo):
    cores({"aceso":"#7ff0ff","faixa":"#a23c26"}); argola("cordao_c","aceso",V(NO)+EIXO*.004,EIXO,.0150,.0110,28,8)
    L,T=barba(corpo); malha("barba",L,sys.modules[__name__],.45)
    for k in range(3): argola("cordao_b","faixa",T+V((.0008*k,.0004*k,.004-.0085*k)),(.03,-.02,1),.0105-.0003*k,.0052,20,6)
if __name__=="__main__": monta(sys.modules[__name__],*sys.argv[sys.argv.index("--")+1:][:2])
