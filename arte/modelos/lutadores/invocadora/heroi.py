"""Etapa 1: corpo da Invocadora: alta, magra e seca, de quem anda no mato ha quarenta anos."""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,A_+"/../oficina")
from corpo import *
def forca(c):
    """Ombro e antebraco de quem puxa corda; o resto e dela."""
    x,z=abs(c.x),c.z; w=.20+.10*suave(.75,.45,z)
    w+=(.30-w)*suave(1.14,1.30,z); w+=(.55-w)*suave(.15,.22,x)*suave(.70,.9,z)
    return w+(.05-w)*suave(1.40,1.46,z)
def seca(o):
    """Tira volume de busto, quadril e barriga, e curva um pouco os ombros para a frente."""
    for v in o.data.vertices:
        c=v.co; x=abs(c.x); s=1 if c.x>=0 else -1
        k=max(0,1-((x-.085)/.08)**2-((c.z-1.235)/.085)**2)*suave(-.04,-.09,c.y); c.y+=.022*k; c.z-=.010*k
        k=suave(1.05,.96,c.z)*suave(.72,.86,c.z)*suave(.08,.17,x)*suave(.30,.24,x); c.x-=s*.012*k
        c.y-=.010*suave(1.25,1.45,c.z)
E_=dict(quadril=(.96,1.02,.96),cintura=(.96,1.05,.96),peito=(1.02,1.03,.98),pescoco=(.96,1.10,.98),cabeca=(1.06,1.10,1.07),clavicula=(1.02,1.12,1.0),braco=(1.0,1.08,1.0),antebraco=(1.04,1.08,1.04),mao=(1.14,1.16,1.14),coxa=(.94,1.14,.94),canela=(.95,1.15,.95),pe=(1.08,1.08,1.08))
monta(A_+"/corpo.blend",1.90,E_,{"coxa":-1.0,"braco":-3},forca,seca)
