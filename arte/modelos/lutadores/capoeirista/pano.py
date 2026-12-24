"""Panos do Capoeirista. uso: blender -b heroi.blend -P pano.py -- calca|colete"""
import sys, os; A_=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,A_+"/../oficina")
from tecido import *
qual=sys.argv[sys.argv.index("--")+1]; TRONCO=("peito","cintura","quadril","pescoco")
J={b.name:(b.head_local.copy(),b.tail_local.copy()) for b in bpy.data.objects["esqueleto"].data.bones}
ZC=J["cintura"][0].z; ZP=J["pescoco"][0].z; ZT=J["pe.L"][0].z; ZJ=J["canela.L"][0].z; BX=J["braco.L"][0].x
print("ALTURAS",[round(z,3) for z in(ZC,ZP,ZT,ZJ,BX)])
if qual=="calca":
    # Abada: cos baixo, coxa larga e boca aberta por cima do peito do pe.
    o=recorte("calca",lambda c,d:d.startswith(("coxa","canela","quadril","cintura")) and ZT+.045<c.z<ZC+.005 and abs(c.x)<.36,lambda c:.010+.024*suave(ZC,ZC-.2,c.z)+.024*suave(ZJ+.1,ZT+.05,c.z))
    colide(corpo,.004); simula(o,lambda c:1.0 if c.z>ZC-.03 else 0,60,cresce=.075,dobra=.9,grav=.9); acaba(o,"calca",2)
elif qual=="colete":
    o=recorte("colete",lambda c,d:(d in TRONCO or d.startswith("clavicula")) and ZC+.015<c.z<ZP+.02 and abs(c.x)<.26,.010,alisa=6)
    def dentro(c):
        x=abs(c.x); r=[c.z-(ZC+.045+.030*suave(.02,-.10,c.y))]
        r.append(BX-.012+.055*suave(ZP-.08,ZP-.17,c.z)-x)                       # cava funda
        if c.y<.02: r.append(max(x-(.066+.050*suave(ZP-.02,ZC+.05,c.z)+.020*suave(ZP-.10,ZP,c.z)),c.y+.03))   # aberto na frente
        r.append(max(ZP-.022-c.z,(x-.075)*.8)); return min(r)
    mod(o,'SMOOTH',factor=.5,iterations=12); pele_fora(o,.009); recorta(o,dentro,6); pele_fora(o,.009); colide(corpo,.003)
    simula(o,lambda c:1.0 if c.z>ZP-.07 else 0,36,cresce=.05,dobra=.9,grav=1.0,esp=.004,auto=False); pele_fora(o,.007); acaba(o,"colete",2)
