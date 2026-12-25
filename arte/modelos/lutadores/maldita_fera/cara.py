"""Passe da fera (014): cranio, chifre e garra ficam; a pele ganha um degrade de roxo escuro para cinza quente."""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[A_+"/../oficina"]
from comum import *
def pele(co,no,cor):
    F,B,C=linear("#2e2440"),linear("#54466a"),linear("#94809a"); q=mistura(F,B,suave(.0,.9,co.z)); q=mistura(q,C,.70*suave(.95,1.45,co.z)*suave(.1,-.7,no.y)*suave(.22,.10,abs(co.x)))
    q=mistura(q,F,.75*max(suave(.45,.60,abs(co.x)),suave(.22,.05,co.z)))
    # O clarao vermelho em volta da brasa fica como era.
    return mistura(q,(min(1,cor[0]*1.4),cor[1],cor[2]),suave(.05,.25,cor[0]-max(cor[1],cor[2])))
if __name__=="__main__":
    from estilo import principal
    principal(A_,None,sem_cabeca=True,liso={"corpo":1,"calca":25,"caveira":3},plano={"calca":8,"caveira":6},pele_corpo=pele,cores_novas={"calca":"#454a74","osso":"#f4e6c4","aceso":"#ff4a1c","couro":"#2e2634","ferro":"#b4b0b8","pelo":"#a82848","linha":"#d8d4e8"})
