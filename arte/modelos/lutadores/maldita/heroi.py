"""Etapa 1: corpo da Maldita: seca, ombro caido de quem nao dormiu, braco com nervo e perna comprida."""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,A_+"/../oficina")
from corpo import *
def forca(c):
    """Quase toda dela; o ombro e o braco tem musculo de briga."""
    x,z=abs(c.x),c.z; w=.08
    w+=(.20-w)*suave(1.14,1.30,z); w+=(.44-w)*suave(.15,.22,x)*suave(.70,.9,z)
    return w+(.03-w)*suave(1.40,1.46,z)
def seca(o):
    """Busto pequeno, barriga marcada, ombro e pescoco um pouco para a frente."""
    for v in o.data.vertices:
        c=v.co; x=abs(c.x)
        k=max(0,1-((x-.085)/.08)**2-((c.z-1.235)/.085)**2)*suave(-.04,-.09,c.y); c.y+=.011*k
        k=suave(-.05,-.09,c.y)*max(0,1-((c.z-1.06)/.09)**2); c.y+=.0030*k*suave(.030,.005,x)-.0020*k*math.exp(-((x-.040)/.020)**2)
        c.y-=.012*suave(1.25,1.45,c.z)
E_=dict(quadril=(.98,1.0,1.0),cintura=(.90,1.0,.93),peito=(.98,1.0,.96),pescoco=(.92,1.05,.98),cabeca=(1.15,1.16,1.17),clavicula=(1.0,1.08,.98),braco=(.97,1.06,.98),antebraco=(1.02,1.07,1.04),mao=(1.20,1.20,1.20),coxa=(1.02,1.14,1.06),canela=(1.02,1.14,1.08),pe=(1.08,1.08,1.08))
monta(A_+"/corpo.blend",1.79,E_,{"coxa":-1.4,"braco":-4},forca,seca)
