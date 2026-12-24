"""Etapa 1: corpo da mecanica: alta, ombro largo, braco de quem levanta motor."""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,A_+"/../oficina")
from corpo import *
def forca(c):
    """Quanto do corpo dele entra: muito em ombro, costas e braco; quase nada no rosto e no quadril."""
    x,z=abs(c.x),c.z; w=.22+.14*suave(.75,.45,z)
    w+=(.32-w)*suave(.98,1.12,z); w+=(.60-w)*suave(1.14,1.30,z); w+=(.92-w)*suave(.15,.22,x)*suave(.70,.9,z); w+=(.40-w)*suave(1.37,1.41,z)*suave(.10,.06,x)
    return w+(.05-w)*suave(1.40,1.46,z)
E_=dict(quadril=(1.05,1,1.04),cintura=(1.04,1.0,1.02),peito=(1.12,1.0,1.05),pescoco=(1.12,.93,1.08),cabeca=(1.13,1.10,1.12),clavicula=(1.05,1.16,1.04),braco=(1.22,1.03,1.20),antebraco=(1.20,1.02,1.20),mao=(1.22,1.16,1.22),coxa=(1.07,1.10,1.07),canela=(1.07,1.10,1.07),pe=(1.1,1.08,1.1))
monta(A_+"/corpo.blend",1.81,E_,{"coxa":-1.2,"braco":-3},forca)
