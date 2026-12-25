"""Medidas usadas em mais de uma etapa."""
import math
def suave(a,b,v): t=min(1,max(0,(v-a)/(b-a))); return t*t*(3-2*t)
CINTO=1.150
# Barra da jaqueta: curta, mais baixa atras.
def BARRA(c): return 1.205-.030*suave(-.05,.10,c.y)
