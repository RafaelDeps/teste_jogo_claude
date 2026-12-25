"""Passe do Sombra (014): mascara e capuz ficam; pano quebra em planos largos e a cor ganha contraste."""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path[:0]=[A_+"/../oficina"]
if __name__=="__main__":
    from estilo import principal
    principal(A_,None,sem_cabeca=True,liso={"*":10,"mascara":0,"elo":0,"casaco":35,"saia":15,"capuz":15,"calca":10,"manto":8,"bota":15,"luva":3},plano={"casaco":10,"saia":10,"capuz":10,"manto":8,"bota":6},
        cores_novas={"pano":"#2f2946","pano2":"#443868","forro":"#7a3cff","colete":"#573a96","calca":"#2a2540","couro":"#2c2538","couro2":"#6a4a4c","ouro":"#f0b84a","metal":"#b8bccc","metal2":"#646a88","osso":"#fbf3e4","aceso":"#c890ff"})
