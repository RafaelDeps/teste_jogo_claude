"""Etapa 1: corpo do DJ: comprido, seco, ombro largo de quem carrega caixa de som."""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,A_+"/../oficina")
from corpo import *
E_=dict(quadril=(.95,1.0,.95),cintura=(.94,1.04,.94),peito=(1.04,1.03,1.0),pescoco=(1.02,1.04,1.0),cabeca=(1.12,1.10,1.12),clavicula=(1.05,1.12,1.02),braco=(1.0,1.05,1.0),antebraco=(1.04,1.05,1.04),mao=(1.24,1.18,1.24),coxa=(.96,1.12,.96),canela=(.98,1.13,.98),pe=(1.12,1.10,1.12))
monta(A_+"/corpo.blend",1.87,E_,{"coxa":-1.2,"braco":-3.5},None)
