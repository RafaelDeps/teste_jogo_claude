"""Compara a largura do rosto, altura por altura, entre o retrato aprovado e o desenho de frente. A linha "raz" vai para `largura` do forma.json.
uso: ~/gerador_de_imagens/amb/bin/python -I medida_da_arte.py PASTA id...   (PASTA/id/frente.png)"""
import sys,numpy as np; PASTA_=sys.argv.pop(1)
src=open("/home/rafael/jogo_claude/arte/modelos/lutadores/oficina/casa_rosto.py").read().split("MEIO=")[0].replace("pasta,ff,fl=sys.argv[1:4]",""); exec(src)
def curva(P):
    """meia largura do contorno em cada altura, com 0 na linha dos olhos e 1 no queixo, dividida por essa altura"""
    e=P[[33,133,362,263]].mean(0); q=P[152]; y=(q-e); h=np.hypot(*y); y=y/h; x=np.array([-y[1],y[0]]); A=np.stack([(P-e)@x,(P-e)@y],1)/h; O=A[OVAL]; t=np.arange(-.5,1.0,.1); r=[]
    for v in t:
        c=[O[i,0]+(O[(i+1)%36,0]-O[i,0])*(v-O[i,1])/(O[(i+1)%36,1]-O[i,1]) for i in range(36) if (O[i,1]-v)*(O[(i+1)%36,1]-v)<0]; r.append(max(c)-min(c) if len(c)>1 else np.nan)
    return t,np.array(r),A
for n in sys.argv[1:]:
    a=acha(abre(f"docs/conceito/rostos_021/{n}.png")); f=acha(abre(f"{PASTA_}/{n}/frente.png")); t,ra,A=curva(a); _,rf,F_=curva(f)
    L=lambda A:(round(abs(A[33,0]-A[133,0]),3),round(abs(A[61,0]-A[291,0]),3),round(abs(A[129,0]-A[358,0]),3),round(A[13,1],3),round(A[2,1],3))
    print(n); print(" t   ",t.round(1)); print(" arte",ra.round(2)); print(" fren",rf.round(2)); print(" raz ",(ra/rf).round(2)); print(" olho boca nariz yboca ynariz arte",L(A),"frente",L(F_))
