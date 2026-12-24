"""Etapa 1: corpo da Medica: alta, seca, de ombro reto e mao comprida de cirurgia."""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,A_+"/../oficina")
from corpo import *
def forca(c):
    """Quase tudo dela; so o antebraco tem nervo."""
    x,z=abs(c.x),c.z; w=.10
    w+=(.16-w)*suave(1.14,1.30,z); w+=(.40-w)*suave(.15,.22,x)*suave(.70,.9,z)
    return w+(.03-w)*suave(1.40,1.46,z)
def magra(o):
    """Busto pequeno, quadril estreito, coluna reta."""
    for v in o.data.vertices:
        c=v.co; x=abs(c.x); s=1 if c.x>=0 else -1
        k=max(0,1-((x-.085)/.08)**2-((c.z-1.235)/.085)**2)*suave(-.04,-.09,c.y); c.y+=.014*k
        k=suave(1.05,.96,c.z)*suave(.72,.86,c.z)*suave(.08,.17,x)*suave(.30,.24,x); c.x-=s*.010*k
E_=dict(quadril=(.95,.98,1.02),cintura=(.92,.98,1.06),peito=(1.0,.98,1.0),pescoco=(.92,1.04,1.06),cabeca=(1.10,1.12,1.12),clavicula=(1.04,1.08,1.0),braco=(.96,1.06,1.02),antebraco=(1.0,1.06,1.06),mao=(1.14,1.18,1.18),coxa=(.96,1.08,1.05),canela=(.96,1.08,1.08),pe=(1.06,1.06,1.06))
monta(A_+"/corpo.blend",1.84,E_,{"coxa":-1.0,"braco":-3},forca,magra)
