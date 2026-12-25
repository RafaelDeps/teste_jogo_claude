"""Medidas usadas em mais de uma etapa: altura do cinto, beirada do casaco e rasgos do jeans."""
import math
from mathutils import noise, Vector
def suave(a,b,v): t=min(1,max(0,(v-a)/(b-a))); return t*t*(3-2*t)
CINTO=1.055
# Beirada de cima do casaco: no pescoco de um lado, no meio do braco do outro.
def OMBRO(x): return 1.502-.012*suave(-.05,-.12,x)-.182*suave(-.02,.185,x)
# (x, z, meia largura, meia altura) de cada rasgo, todos na frente da perna.
RASGOS=((.122,.555,.052,.034),(-.105,.800,.046,.024),(-.120,.545,.036,.013),(.128,.395,.030,.012),(.108,.865,.030,.010))
def rasgo(c):
    r=1.0
    if c.y>.0: return r
    for x,z,a,b in RASGOS:
        j=.0055*noise.noise(Vector((c.x*150,c.z*40,x*9)))+.0030*noise.noise(Vector((c.x*420,0,z*9))); r=min(r,(math.hypot((c.x-x)/a,(c.z-z)/b)-1)*b+j)
    return r
