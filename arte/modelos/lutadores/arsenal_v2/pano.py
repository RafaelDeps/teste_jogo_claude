"""Panos da mecanica. uso: blender -b heroi.blend -P pano.py -- calca|regata"""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,A_+"/../oficina")
from tecido import *
qual=sys.argv[sys.argv.index("--")+1]; TRONCO=("peito","cintura","quadril","pescoco")
if qual=="calca":
    def folga(c): return .011+.013*suave(1.04,.84,c.z)+.016*suave(.70,.50,c.z)
    o=recorte("calca",lambda c,d:d.startswith(("coxa","canela","quadril","cintura")) and .335<c.z<1.145 and abs(c.x)<.33,folga)
    colide(corpo,.004); simula(o,lambda c:1.0 if c.z>1.10 or c.z<.370 else 0,64,cresce=.15,dobra=.6,grav=1.35); acaba(o,"calca",2)
elif qual=="regata":
    o=recorte("regata",lambda c,d:(d in TRONCO or d.startswith(("clavicula","coxa"))) and 1.03<c.z<1.67 and abs(c.x)<.27,.004,alisa=4)
    def dentro(c):
        """Positivo onde ha pano: decote redondo, alca larga, cava aberta."""
        x=abs(c.x); r=[c.z-1.075]; dec=(1.428+max(0,x/.092)**2.6*.105) if c.y<.01 else (1.500+max(0,x/.085)**2.4*.085)
        if c.z>1.40: r.append(max(dec-c.z,(x-.100)*.9))
        r.append(.149-.014*suave(1.56,1.48,c.z)+.062*suave(1.440,1.390,c.z)-x); return min(r)
    mod(o,'SMOOTH',factor=.5,iterations=10); pele_fora(o,.004)
    for v in o.data.vertices:
        c=v.co
        if c.y<0 and c.z<1.37: c.y=min(c.y,c.y+(-.165+(1.37-c.z)*.09+2.0*max(0,abs(c.x)-.055)**1.2-c.y)*suave(1.37,1.29,c.z)*.7)
    recorta(o,dentro,6); pele_fora(o,.0045); colide(corpo,.003)
    simula(o,lambda c:1.0 if c.z>1.42 or c.z<1.10 else 0,44,cresce=.075,dobra=.35,grav=.9,esp=.0035,auto=False); pele_fora(o,.004); acaba(o,"regata",1)
