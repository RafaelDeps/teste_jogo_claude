"""Etapa 1: corpo da fera: a mesma armacao, maior, de ombro largo, pescoco para a frente e braco que passa do joelho."""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,A_+"/../oficina")
from corpo import *
def forca(c):
    """Musculo de bicho em cima e na coxa; a cintura continua a dela."""
    x,z=abs(c.x),c.z; w=.55
    w+=(.40-w)*suave(.86,.98,z)*suave(1.16,1.05,z); w+=(1.0-w)*suave(1.10,1.28,z); w+=(1.20-w)*suave(.15,.22,x)*suave(.70,.9,z)
    return w+(.75-w)*suave(1.42,1.48,z)
def bicho(o):
    for v in o.data.vertices:
        c=v.co; x=abs(c.x); s=1 if c.x>=0 else -1
        # Corcunda: as costas sobem e engrossam atras do pescoco; o peito afunda.
        k=max(0,1-((c.z-1.34)/.16)**2)*suave(.20,.02,x)*suave(-.01,.07,c.y); c.y+=.050*k; c.z+=.012*k
        c.y-=.040*suave(1.28,1.50,c.z); c.z-=.030*suave(1.40,1.52,c.z)*suave(.16,.05,x)
        k=max(0,1-((x-.085)/.09)**2-((c.z-1.235)/.09)**2)*suave(-.03,-.08,c.y); c.y+=.014*k
E_=dict(quadril=(1.0,.95,1.05),cintura=(.92,.98,1.0),peito=(1.10,1.02,1.18),pescoco=(1.45,.80,1.45),cabeca=(1.0,1.0,1.0),clavicula=(1.22,1.22,1.22),braco=(1.18,1.18,1.18),antebraco=(1.32,1.28,1.34),mao=(1.55,1.50,1.55),coxa=(1.10,.98,1.12),canela=(1.12,.98,1.12),pe=(1.40,1.30,1.35))
monta(A_+"/corpo.blend",1.98,E_,{"coxa":-3.5,"braco":-6},forca,bicho)
