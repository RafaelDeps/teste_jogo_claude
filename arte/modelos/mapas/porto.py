"""Porto na chuva, antes de amanhecer: corredores de conteiner, holofotes, uma balsa encostada e o guindaste levando carga de la para ca."""
import math, os, random, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from oficina import *

AGUA = -2.6
m = Mapa("porto", "Porto na Chuva", (25, 21), [(-4.4, 0, 12.6), (4.4, 0, 12.6), (-20.6, 0, 2.0), (0, .55, -15.0), (21.0, 0, 3.4), (1.0, 0, 18.4)], tem_chao=False, queda=-5.0, alto=14.0, semente=9); m.leve = True
AM, CI = (1, .72, .26), (.30, .85, 1)
m.tinta("cais", (.31, .35, .40), (.24, .27, .33), 6, molhado=.8, luz_a=AM, luz_b=CI); m.tinta("muro", (.38, .40, .42), (.28, .30, .33), 1); m.tinta("faixa", (.88, .66, .14), (.10, .10, .12), 10, escala=.7); m.tinta("tinta", (.80, .64, .22), (.52, .45, .28), 1)
m.tinta("agua", (.05, .13, .18), (.08, .20, .25), 7, molhado=.55, luz_a=AM, luz_b=CI, escala=2.0)
CORES = {"laranja": ((.80, .34, .13), (.46, .20, .12)), "azul": ((.15, .33, .52), (.38, .24, .18)), "vinho": ((.52, .15, .18), (.34, .15, .13)), "verde": ((.17, .43, .36), (.36, .25, .17)), "cinza": ((.55, .58, .60), (.45, .29, .20)), "ocre": ((.76, .56, .18), (.45, .27, .14))}
for i, (n, (a, b)) in enumerate(CORES.items()): m.tinta(n, a, b, 5, sorteio=.13 * i); m.tinta(n + "_liso", vezes(a, .82), vezes(b, .8), 1)
m.tinta("dentro", (.17, .15, .17), (.12, .10, .13), 5); m.tinta("tabua", (.45, .34, .26), (.33, .25, .21), 4, molhado=.4, luz_a=AM, luz_b=CI); m.tinta("ferro", (.17, .18, .22)); m.tinta("ferro2", (.32, .34, .38), (.40, .24, .16), 1); m.tinta("preto", (.06, .06, .09)); m.tinta("amarelo", (.90, .62, .10), (.62, .36, .14), 1); m.tinta("branco", (.86, .87, .84), (.66, .62, .56), 1)
m.tinta("casco", (.40, .13, .14), (.28, .12, .12), 1); m.tinta("casco2", (.13, .16, .22), (.26, .17, .15), 1); m.tinta("corda", (.70, .58, .38), (.52, .42, .28)); m.tinta("lona", (.20, .40, .50), (.15, .31, .41), 1); m.tinta("rede", (.36, .48, .34), (.20, .24, .22), 11)
m.tinta("luz", (1, .84, .46), brilho=1.7, sem_sombra=True); m.tinta("luz_falha", (1, .80, .40), brilho=1.7, pisca=2.0, sorteio=.5, sem_sombra=True); m.tinta("luz_vermelha", (1, .12, .10), brilho=1.8, pisca=1.0, sorteio=.3, sem_sombra=True); m.tinta("luz_verde", (.2, 1, .55), brilho=1.6, sem_sombra=True); m.tinta("neon", CI, brilho=1.5, sem_sombra=True)
m.tinta("janela", (1, .78, .42), (.65, .46, .26), 1, brilho=.9); m.tinta("navio", (.09, .12, .18), (1, .75, .4), 8, brilho=1.0, escala=.75, sorteio=.6, sem_sombra=True); m.tinta("longe", (.10, .15, .21), sem_sombra=True); m.tinta("cidade", (.08, .11, .17), (1, .74, .40), 8, brilho=.9, escala=1.3, sorteio=.2, sem_sombra=True)
m.tintas["facho"] = dict(cor=AM, cor2=AM, feito="facho", sem_sombra=True, forca=.085); m.tintas["facho2"] = dict(cor=(.75, .9, 1.0), cor2=AM, feito="facho", sem_sombra=True, forca=.07)

# ---- cais, balsa e o vao de agua entre eles -------------------------------------------
m.caixa("agua", (0, AGUA - .3, 0), (420, .3, 420))
Z0 = -5.6
def piso(x0, x1, z0, z1, y=0.0, mat="cais"):
    c, t = ((x0 + x1) / 2, -4.0, (z0 + z1) / 2), (x1 - x0, 4.0 + y, z1 - z0); m.bloco(c, t); m.caixa("muro", (c[0], -6, c[2]), (t[0], 6 + y - .3, t[2])); m.caixa(mat, (c[0], y - .3, c[2]), (t[0] + .1, .3, t[2] + .1))
piso(-25.5, 25.5, Z0, 21.5); piso(15.0, 25.5, -21.5, Z0)
m.caixa("faixa", (-5.25, .005, Z0 + .3), (40.4, .02, .42)); m.caixa("faixa", (15.3, .005, -13.6), (.42, .02, 15.8))
for i in range(13): m.tubo("pneu" if "pneu" in m.tintas else "preto", [(-24 + i * 3.1, -.75, Z0 - .02), (-24 + i * 3.1, -.75, Z0 - .30)], .52, 12)
# Balsa: casco baixo com convés de tabua.
BX0, BX1, BZ0, BZ1, BY = -17.0, 10.6, -20.6, -9.2, .55
m.bloco(((BX0 + BX1) / 2, -4, (BZ0 + BZ1) / 2), (BX1 - BX0, 4 + BY, BZ1 - BZ0))
cont = [(BX0 + 1.6, BZ0), (BX1 - .2, BZ0), (BX1, BZ0 + 1), (BX1, BZ1 - 1), (BX1 - .2, BZ1), (BX0 + 1.6, BZ1), (BX0 - .8, (BZ0 + BZ1) / 2 + 2.4), (BX0 - .8, (BZ0 + BZ1) / 2 - 2.4)]
def casca(mat, y0, y1, k0, k1):
    cx, cz = (BX0 + BX1) / 2, (BZ0 + BZ1) / 2; n = len(cont); f = lambda p, k, y: (cx + (p[0] - cx) * k, y, cz + (p[1] - cz) * k)
    m.poe(mat, [f(p, k0, y0) for p in cont] + [f(p, k1, y1) for p in cont], [(i, i + n, (i + 1) % n + n, (i + 1) % n) for i in range(n)] + [tuple(range(n, 2 * n))[::-1]])
casca("casco", -4, -1.2, .95, .99); casca("casco2", -1.2, BY - .06, .99, 1.0); casca("tabua", BY - .06, BY, 1.0, 1.0)
for (x0, z0), (x1, z1) in ((( -14.6, BZ0 + .2), (BX1 - .2, BZ0 + .2)), ((BX0 + 1.6, BZ1 - .15), (-10.4, BZ1 - .15)), ((-7.2, BZ1 - .15), (3.4, BZ1 - .15)), ((6.4, BZ1 - .15), (BX1 - .2, BZ1 - .15)), ((BX1 - .15, BZ0 + .4), (BX1 - .15, BZ1 - .4))):
    comp = abs(x1 - x0) + abs(z1 - z0); em_x = abs(x1 - x0) > abs(z1 - z0); m.solido("casco2", ((x0 + x1) / 2, BY, (z0 + z1) / 2), (comp, .42, .3) if em_x else (.3, .42, comp)); m.caixa("amarelo", ((x0 + x1) / 2, BY + .42, (z0 + z1) / 2), (comp, .07, .38) if em_x else (.38, .07, comp))
# Pranchas do cais para a balsa.
for x in (-8.8, 4.9):
    m.bloco((x, .22, (Z0 + BZ1) / 2), (4.6, .12, 2.4), TAU / 4, rampa=.25); m.caixa("tabua", (x, .22, (Z0 + BZ1) / 2), (4.6, .12, 2.4), TAU / 4, rampa=.25)
    for s in (-1.15, 1.15): m.caixa("faixa", (x + s, .20, (Z0 + BZ1) / 2), (4.6, .22, .12), TAU / 4, rampa=.25)
# Cabine de comando da balsa.
m.solido("branco", (-13.4, BY, -14.9), (3.6, 2.6, 4.6)); m.solido("casco", (-13.4, BY + 2.6, -14.9), (4.2, .25, 5.2)); m.caixa("casco2", (-13.4, BY, -14.9), (3.66, .5, 4.66))
for z in (-16.2, -14.9, -13.6): m.caixa("janela", (-11.58, BY + 1.25, z), (.06, .8, .95))
for x in (-14.4, -13.0): m.caixa("janela", (x, BY + 1.25, -12.58), (.8, .8, .06))
m.cilindro("casco", (-14.2, BY + 2.85, -15.6), .55, 1.7, 12); m.cilindro("amarelo", (-14.2, BY + 3.7, -15.6), .58, .35, 12); m.bloco((-14.2, BY + 2.85, -15.6), (1.1, 1.7, 1.1), redondo=True)
m.tubo("ferro", [(-12.6, BY + 2.8, -14.2), (-12.6, BY + 6.2, -14.2)], .07); m.cilindro("luz_vermelha", (-12.6, BY + 6.2, -14.2), .14, .24, 8); m.tubo("ferro", [(-13.4, BY + 5.2, -14.2), (-11.8, BY + 5.2, -14.2)], .04); m.luz((-10.8, 2.8, -14.6), AM, 2.2, 8)
def boia(x, y, z, g): m.anel("laranja_liso", (x, y, z), .36, .1, g, 14); [m.anel("branco", (x, y, z), .36, .112, g, 3, a, a + .35) for a in (0, TAU / 4, TAU / 2, TAU * .75)]
boia(-11.52, 1.2, -17.0 + .25, TAU / 4)
m.solido("tabua", (-2.0, BY, -18.0), (1.5, 1.2, 1.5), .15); m.solido("tabua", (-3.7, BY, -18.3), (1.3, .95, 1.3), -.1); m.caixa("rede", (6.2, BY, -17.4), (3.0, .75, 2.2), .2, topo=(.6, .5)); m.bloco((6.2, BY, -17.4), (2.6, .65, 1.8), .2)
for x, z in ((8.6, -11.4), (9.4, -12.4), (8.4, -12.6)): m.tambor("azul_liso", (x, BY, z), .9, 1.1, 12); m.tubo("ferro", [(x + math.cos(TAU * i / 12) * .46, BY + .72, z + math.sin(TAU * i / 12) * .46) for i in range(12)], .03, 4, True)


# ---- conteineres ---------------------------------------------------------------------------
CO, AL, LA = 6.2, 2.5, 2.44
def conteiner(x, y, z, g, cor, aberto=False, marca=None, comp=CO, regra=True):
    """Comprido em x. Aberto, e um tunel."""
    o = (m.onde, m.giro); base = m.onde; m.onde, m.giro = soma(base, gira((x, y, z), m.giro)), m.giro + g
    b = m.bloco if regra else (lambda *a, **k: None)
    if aberto:
        for s in (-1, 1): m.caixa(cor, (0, .1, s * (LA / 2 - .06)), (comp, AL - .2, .12)); b((0, 0, s * (LA / 2 - .06)), (comp, AL, .14))
        for s in (-1, 1): m.caixa("dentro", (0, .12, s * (LA / 2 - .13)), (comp - .1, AL - .3, .02))
        m.caixa("tabua", (0, 0, 0), (comp, .12, LA)); b((0, 0, 0), (comp, .12, LA)); m.caixa(cor, (0, AL - .12, 0), (comp, .12, LA)); b((0, AL - .12, 0), (comp, .12, LA))
        for s in (-1, 1): m.caixa(cor, soma((comp / 2, .1, s * LA / 2), gira((LA / 4, 0, 0), -s * 1.1)), (LA / 2, AL - .2, .08), -s * 1.1)
    else:
        m.caixa(cor, (0, .08, 0), (comp - .1, AL - .16, LA - .1)); b((0, 0, 0), (comp, AL, LA))
        for s in (-.32, .32):  # portas da ponta
            m.caixa(cor + "_liso", (comp / 2 - .03, .14, s * 1.72), (.08, AL - .3, 1.06)); [m.tubo("ferro2", [(comp / 2 + .05, .2, s * 1.72 + k), (comp / 2 + .05, AL - .2, s * 1.72 + k)], .03, 4) for k in (-.2, .2)]; m.caixa("ferro2", (comp / 2 + .06, 1.05, s * 1.72), (.05, .07, .5))
    for a in (-1, 1):
        for c in (-1, 1):
            m.caixa(cor + "_liso", (a * (comp / 2 - .07), 0, c * (LA / 2 - .07)), (.16, AL, .16)); [m.caixa("ferro2", (a * (comp / 2 - .08), h, c * (LA / 2 - .08)), (.2, .16, .2)) for h in (0, AL - .15)]
        for h in (0, AL - .14): m.caixa(cor + "_liso", (0, h, a * (LA / 2 - .06)), (comp, .14, .13)); (m.caixa(cor + "_liso", (a * (comp / 2 - .06), h, 0), (.13, .14, LA)) if not aberto else None)
    if marca:
        for s in (-1, 1): m.texto("branco", marca, (0, AL * .55, s * (LA / 2 - .045)), .85, 0 if s > 0 else math.pi, fundo=.02)
    m.onde, m.giro = o


conteiner(-13.4, 0, 6.6, 0, "azul", True); conteiner(-19.8, 0, 6.6, .0, "laranja", marca="MARÉ"); conteiner(-16.4, AL, 6.5, .05, "vinho", marca="LUZITA")
conteiner(-20.4, 0, 13.6, TAU / 4, "verde", marca="NORTE"); conteiner(-20.4, AL, 14.0, TAU / 4 + .03, "ocre", marca="S.A.L."); conteiner(-15.0, 0, 17.8, .04, "cinza", marca="FRIO")
conteiner(11.6, 0, 6.8, 0, "ocre", marca="S.A.L."); conteiner(17.9, 0, 6.8, 0, "verde", True); conteiner(18.6, AL, 6.9, -.04, "azul", marca="NORTE")
conteiner(19.6, 0, 16.0, TAU / 4, "vinho", marca="MARÉ"); conteiner(16.4, 0, 16.4, TAU / 4 - .03, "laranja", marca="LUZITA"); conteiner(18.0, AL, 15.8, TAU / 4, "cinza", marca="FRIO")
conteiner(21.6, 0, -14.8, TAU / 4, "laranja", marca="NORTE"); conteiner(21.4, AL, -15.6, TAU / 4 + .06, "verde", marca="MARÉ"); conteiner(7.4, 0, 18.6, -.12, "azul", marca="LUZITA")
# Um caido de lado contra a pilha faz de rampa.
m.bloco((-8.0, 0, 17.2), (4.8, .1, 2.44), .15, rampa=2.0); m.caixa("vinho", (-8.0, -.2, 17.2), (4.8, .3, 2.40), .15, rampa=2.0); [m.caixa("vinho_liso", soma((-8.0, -.18, 17.2), gira((0, 0, s * 1.16), .15)), (4.86, .32, .14), .15, rampa=2.0) for s in (-1, 1)]
conteiner(-4.0 + .2, 0, 19.4, -.04, "ocre", marca="FRIO")
for x, z, g in ((-9.7, 17.0, .15),): m.tambor("ferro2", (-6.2, 0, 17.0), .6, .9, 10)

# ---- guindaste: o carrinho corre pela viga e leva a carga junto ---------------------------------
GZ, GY, VAI = 1.2, 9.6, 8.2
for x in (-12.6, 12.6):
    for z in (GZ - 2.2, GZ + 2.2): m.solido("amarelo", (x, 0, z), (.62, GY, .62)); m.solido("ferro", (x, 0, z), (1.1, .5, 1.3)); m.caixa("faixa", (x, .5, z), (.68, 1.3, .68))
    m.caixa("amarelo", (x, 4.2, GZ), (.5, .5, 4.2)); m.tubo("amarelo", [(x, .9, GZ - 2.2), (x, 4.3, GZ + 2.2)], .13, 5); m.tubo("amarelo", [(x, 4.6, GZ + 2.2), (x, GY, GZ - 2.2)], .13, 5)
for z in (GZ - 2.2, GZ + 2.2):
    m.caixa("amarelo", (0, GY, z), (33, .3, .5)); m.caixa("amarelo", (0, GY + 1.5, z), (33, .22, .34))
    for i in range(22): a = -16.4 + i * 1.5; m.tubo("amarelo", [(a, GY + .2, z), (a + .75, GY + 1.55, z), (a + 1.5, GY + .2, z)], .07, 4)
for x in (-16.3, -8, 0, 8, 16.3): m.caixa("ferro", (x, GY + 1.6, GZ), (.25, .2, 4.8))
m.texto("preto", "PORTO 7", (0, GY + .82, GZ + 2.48), 1.15, fundo=.08); m.caixa("faixa", (-14.6, GY + .28, GZ + 2.5), (2.6, 1.1, .06)); m.caixa("faixa", (14.6, GY + .28, GZ + 2.5), (2.6, 1.1, .06))
m.caixa("branco", (13.6, GY - 2.4, GZ), (1.8, 2.0, 1.8)); m.caixa("janela", (13.6, GY - 1.6, GZ + .92), (1.4, .9, .06)); m.caixa("janela", (12.68, GY - 1.6, GZ), (.06, .9, 1.4)); m.bloco((13.6, GY - 2.4, GZ), (1.8, 2.0, 1.8)); m.cilindro("luz_vermelha", (0, GY + 1.75, GZ + 2.2), .16, .28, 8)
c = m.bloco((0, .7, GZ), (CO, AL, LA), balanca=(VAI, 0, 0), periodo=600); m.no = "movel%d" % c
conteiner(0, 0, 0, 0, "laranja", marca="CUIDADO", regra=False)
for a in (-1, 1):
    for b_ in (-1, 1): m.tubo("ferro", [(a * (CO / 2 - .1), AL, b_ * (LA / 2 - .1)), (a * .7, 4.6, b_ * .35)], .04, 4); m.tubo("ferro", [(a * .55, 4.9, b_ * .3), (a * .55, GY - 1.15, b_ * .3)], .035, 4)
m.caixa("amarelo", (0, 4.45, 0), (1.8, .5, .9)); m.caixa("faixa", (0, 4.5, 0), (1.84, .24, .94)); m.caixa("ferro2", (0, GY - 1.2, 0), (2.0, .45, 5.2)); m.caixa("ferro2", (0, GY - .85, 0), (1.3, .5, 1.6)); m.cilindro("luz_vermelha", (0, GY - 1.32, 1.4), .13, .14, 8)
m.no = "fixo"
for i in range(9): m.caixa("tinta", (-12 + i * 3, .004, GZ - 1.75), (1.6, .012, .2)); m.caixa("tinta", (-12 + i * 3, .004, GZ + 1.75), (1.6, .012, .2))

# ---- coisas do cais ------------------------------------------------------------------------------
def cabeco(x, z):
    m.tambor("ferro", (x, 0, z), .55, .5, 12); m.cilindro("ferro", (x, .5, z), .40, .18, 12)
    for h in (.12, .22, .32): m.tubo("corda", [(x + math.cos(TAU * i / 12) * .32, h, z + math.sin(TAU * i / 12) * .32) for i in range(12)], .05, 5, True)
for x, bx in ((-15.6, -14.2), (-2.2, -1.2), (9.2, 9.4)): cabeco(x, Z0 + 1.0); m.tubo("corda", [(x, .3, Z0 + .7), ((x + bx) / 2, -.5, (Z0 + BZ1) / 2), (bx, BY + .2, BZ1 - .1)], .055, 5)
def empilhadeira(x, z, g):
    m.onde, m.giro = (x, 0, z), g; m.caixa("amarelo", (0, .35, .1), (1.3, .75, 2.0), topo=(.92, .9)); m.caixa("preto", (0, 1.1, .5), (1.1, .12, .7)); m.caixa("preto", (0, 1.1, .85), (1.0, .55, .14))
    for s in (-1, 1):
        for zz in (-.6, .75): m.tubo("preto", [(s * .55, .36, zz), (s * .8, .36, zz)], .36, 12); m.tubo("branco", [(s * .78, .36, zz), (s * .82, .36, zz)], .17, 8)
        m.tubo("ferro", [(s * .55, 1.0, -.55), (s * .5, 2.1, -.25), (s * .5, 2.1, .9), (s * .55, 1.0, 1.05)], .05, 5); m.caixa("ferro", (s * .32, 0, -1.0), (.12, 2.6, .14)); m.caixa("ferro2", (s * .32, .12, -1.65), (.16, .07, 1.3))
    m.caixa("ferro", (0, 2.08, .32), (1.1, .08, 1.3)); m.caixa("ferro2", (0, .3, -1.08), (.9, .6, .08)); m.cilindro("luz_vermelha", (0, 2.16, .7), .1, .16, 8)
    m.onde, m.giro = (0, 0, 0), 0.0; m.bloco((x, 0, z), (1.6, 1.15, 2.4), g); m.bloco(soma((x, 1.15, z), gira((0, 0, .3), g)), (1.1, 1.0, 1.3), g)
empilhadeira(-8.6, 10.2, 2.2); empilhadeira(18.6, -4.0, .7)
def palete(x, z, g, n=1):
    for k in range(n): [m.caixa("tabua", soma((x, k * .16 + .10, z), gira((0, 0, -.5 + i * .25), g)), (1.2, .05, .18), g) for i in range(5)]; [m.caixa("tabua", soma((x, k * .16, z), gira((s, 0, 0), g)), (.1, .10, 1.2), g) for s in (-.5, 0, .5)]
    m.bloco((x, 0, z), (1.2, .16 * n, 1.2), g)
palete(-1.4, 8.6, .3, 2); palete(8.4, 11.4, -.2, 5); palete(-10.6, -3.4, .1, 3)
m.solido("tabua", (8.4, .8, 11.4), (1.05, .95, 1.05), -.2)
for x, z in ((3.4, -3.8), (4.4, -4.2), (3.7, -4.8), (-18.6, -3.6), (10.4, 14.8)): m.tambor("vinho_liso" if x > 3.5 else "ocre_liso", (x, 0, z), .86, 1.1, 12); m.tubo("ferro", [(x + math.cos(TAU * i / 12) * .44, .72, z + math.sin(TAU * i / 12) * .44) for i in range(12)], .03, 4, True)
m.solido("muro", (-23.0, 0, -2.6), (3.4, 2.9, 3.8)); m.solido("ferro2", (-23.0, 2.9, -2.6), (4.0, .2, 4.4)); m.caixa("janela", (-21.28, 1.2, -2.0), (.06, .9, 1.4)); m.caixa("verde_liso", (-21.28, 0, -3.8), (.06, 2.1, .95)); m.texto("neon", "GUARITA", (-21.0, 3.45, -2.6), .7, TAU / 4, fundo=.1); m.luz((-19.8, 2.4, -2.4), CI, 2.0, 7)
# Torres de holofote.
def torre(x, z, g, facho="facho"):
    m.solido("ferro2", (x, 0, z), (.44, 8.2, .44)); m.caixa("muro", (x, 0, z), (1.0, .6, 1.0)); m.bloco((x, 0, z), (1.0, .6, 1.0)); m.caixa("ferro", (x, 8.0, z), (2.6, .14, .3), g)
    for s in (-.85, 0, .85):
        c_ = soma((x, 8.2, z), gira((s, 0, 0), g)); m.caixa("ferro", c_, (.66, .6, .4), g); m.caixa("luz" if s else "luz_falha", soma(c_, gira((0, .06, .21), g)), (.54, .46, .05), g)
    d = gira((0, 0, 1), g)
    for t in (0, TAU / 4):
        l = gira((math.cos(t), 0, 0), g); u = (0, math.sin(t), 0); w = lambda r: soma(vezes(l, r), vezes(soma(u, vezes(d, .55 * math.sin(t))), r)); a_ = soma((x, 8.4, z), vezes(d, .3)); b_ = soma((x, .1, z), vezes(d, 8.5))
        m.poe(facho, [menos(a_, w(1.0)), soma(a_, w(1.0)), soma(b_, w(4.0)), menos(b_, w(4.0))], [(0, 1, 2, 3)], [(0, 1), (1, 1), (1, 0), (0, 0)])
    m.luz(soma((x, 5.4, z), vezes(d, 4.5)), AM if facho == "facho" else (.75, .9, 1), 3.6, 12)
torre(-9.6, 20.4, math.pi - .5); torre(12.2, 20.2, math.pi + .5); torre(-23.6, 10.0, TAU / 4, "facho2"); torre(23.8, 1.2, -TAU / 4 + .2, "facho2"); torre(16.2, -20.0, -.7)

# ---- cerca, so do lado da terra ---------------------------------------------------------------------
def cerca(c, comp, g):
    if c[2] < -1: return
    lado = abs(c[0]) > 1; n = int(comp / 2.4); L_ = comp / n
    for i in range(n):
        q = soma(c, gira((-comp / 2 + L_ * (i + .5), 0, -.25), g))
        if lado and (q[2] < Z0 and c[0] < 0): continue
        m.caixa("muro", q, (L_ - .06, .9, .3), g, topo=(1, .6)); m.quadro("rede", soma(q, (0, 1.7, 0)), L_, 1.6, g); m.quadro("rede", soma(q, (0, 1.7, 0)), L_, 1.6, g + math.pi); k = soma(q, gira((L_ / 2, 0, 0), g)); m.tubo("ferro", [k, soma(k, (0, 2.6, 0)), soma(k, soma((0, 2.95, 0), gira((0, 0, .3), g)))], .05, 5)
m.cerca(cerca, 2.6)

# ---- em volta: navio, guindastes, farol e a cidade do outro lado --------------------------------------------
def navio(x, z, g, comp, alt, regua=1.0):
    m.onde, m.giro = (x, AGUA, z), g; w = comp * .13
    n = [(-comp / 2, w * .8), (comp * .36, w), (comp / 2, 0), (comp * .36, -w), (-comp / 2, -w * .8)]
    def cas(mat, y0, y1, k0, k1): m.poe(mat, [(p[0] * k0, y0, p[1] * k0) for p in n] + [(p[0] * k1, y1, p[1] * k1) for p in n], [(i, (i + 1) % 5, (i + 1) % 5 + 5, i + 5) for i in range(5)] + [tuple(range(5, 10))])
    cas("casco", -1, alt * .25, .90, .94); cas("casco2", alt * .25, alt, .94, 1.0)
    cs = list(CORES); q = int(comp * .62 / 6.6)
    for i in range(q):
        for j in range(-1, 2):
            for k in range(random.randint(1, 4)): m.caixa(random.choice(cs), (-comp * .24 + i * 6.6, alt + k * 2.5, j * w * .52), (6.3, 2.4, w * .48))
    m.caixa("navio", (-comp * .40, alt, 0), (comp * .08, 13, w * 1.5)); m.caixa("branco", (-comp * .40, alt + 13, 0), (comp * .09, 1.4, w * 2.1)); m.cilindro("casco", (-comp * .45, alt, 0), 1.5, 15, 10); m.cilindro("luz_vermelha", (-comp * .40, alt + 16, 0), .3, .5, 8); m.tubo("ferro", [(-comp * .40, alt + 14, 0), (-comp * .40, alt + 16, 0)], .12)
    m.onde, m.giro = (0, 0, 0), 0.0
navio(-6, -52, .06, 92, 9); navio(78, -70, 1.0, 80, 8)
def portainer(x, z, g, h=26):
    m.onde, m.giro = (x, AGUA, z), g
    for a in (-5, 5):
        for b_ in (-6, 6): m.tubo("longe", [(a, 0, b_), (a, h, b_ * .6)], .7, 4)
        m.tubo("longe", [(a, h * .4, -5), (a, h * .4, 5)], .5, 4)
    m.caixa("longe", (0, h, -8), (4, 2.2, 52)); m.tubo("longe", [(0, h + 11, 2), (0, h + 2, -32)], .35, 4); m.tubo("longe", [(0, h + 11, 2), (0, h + 2, 16)], .35, 4); m.tubo("longe", [(0, h, 2), (0, h + 11, 2)], .7, 4); m.cilindro("luz_vermelha", (0, h + 11, 2), .5, .8, 6); m.cilindro("luz", (0, h - .8, -12), .5, .6, 6); m.cilindro("luz", (0, h - .8, -24), .5, .6, 6)
    m.onde, m.giro = (0, 0, 0), 0.0
for x, z, g in ((-52, -26, .3), (-66, -2, .2), (52, -34, -.5), (62, 14, -1.2), (-58, 34, 1.2)): portainer(x, z, g)
for i in range(40):  # patio cheio atras da cerca
    a = random.uniform(-.1, math.pi + .1); d = random.uniform(33, 52); x, z = math.cos(a) * d, math.sin(a) * d
    if z < 4 and x < 0: continue
    for k in range(random.randint(1, 3)): m.caixa(random.choice(list(CORES)), (x, k * 2.5, z), (6.2, 2.45, 2.44), round(a / (TAU / 4)) * TAU / 4)
m.caixa("muro", (0, AGUA, 52), (180, -AGUA - .05, 61)); m.caixa("muro", (66, AGUA, 10), (80, -AGUA - .06, 64))
for i in range(44):
    a = -math.pi + math.pi * (i + random.uniform(-.3, .3)) / 43; d = random.uniform(150, 185); h = random.uniform(8, 40) * (1.2 - abs(a + math.pi / 2) * .3); m.caixa("cidade", (math.cos(a) * d, AGUA, math.sin(a) * d), (random.uniform(9, 18), h, 10), -a)
FX, FZ = -46, -66; m.cilindro("longe", (FX, AGUA, FZ), 9, 3, 9, r2=6); [m.cilindro(("branco", "casco")[i % 2], (FX, AGUA + 3 + i * 4, FZ), 3.2 - i * .32, 4, 14, r2=2.88 - i * .32) for i in range(5)]; m.cilindro("luz", (FX, AGUA + 23, FZ), 1.5, 2.2, 10); m.cilindro("casco", (FX, AGUA + 25.2, FZ), 2.2, 2, 10, r2=.1)
for x, z in ((-22, -12), (13.0, -26), (-30, 8)): m.cilindro("laranja_liso", (x, AGUA - .2, z), .8, .9, 10); m.cilindro("laranja_liso", (x, AGUA + .7, z), .5, 1.3, 8, r2=.15); m.cilindro("luz_verde", (x, AGUA + 2.0, z), .15, .22, 6)

m.ceu = dict(alto=(.05, .09, .14), meio=(.12, .20, .27), baixo=(.42, .47, .44), nuvem=(.22, .30, .36), nuvem_sombra=(.10, .15, .21), nublado=.95)
m.ar = dict(ambient_light_color=(.48, .62, .74), ambient_light_energy=.66, fog_enabled="true", fog_mode=1, fog_light_color=(.24, .33, .38), fog_depth_begin=28.0, fog_depth_end=170.0, fog_density=.78, fog_sky_affect=0.0, glow_enabled="true", glow_intensity=.5, glow_bloom=.03, glow_hdr_threshold=1.0)
m.sol = dict(rumo=(-50, -28, 0), light_color=(.70, .84, 1.0), light_energy=.85)
m.clima = "chuva"
# Frestas mais estreitas que um corpo ficam cheias, so nas regras.
for c, t in [((-24.85, 0, -2.6), (.5, 2.9, 4.4)),
    ((-24.55, 0, 10.0), (.95, .6, 1.0)),
    ((-9.6, 0, 20.8), (.44, 8.2, .5)),
    ((-9.6, 0, 20.92), (1.0, .6, .2)),
    ((12.2, 0, 20.7), (.44, 8.2, .65)),
    ((12.2, 0, 20.85), (1.0, .6, .35)),
    ((16.2, 0, -20.6), (.44, 8.2, .85)),
    ((16.2, 0, -20.75), (1.0, .6, .55)),
    ((24.5, 0, 1.2), (1.05, 8.2, .44)),
    ((24.65, 0, 1.2), (.75, .6, 1.0)),
    ((-3.8, 0, 20.7), (6.2, 2.5, .7)),
    ((9.7, 0, 20.5), (1.7, 2.5, 1.0)),
    ((8.5, .55, -12.0), (.8, 1.1, .6)),
    ((18.0, 0, 16.1), (.9, 2.5, 6.0))]:
    m.bloco(c, t)
m.grava(limpa=True)
