"""Navio no Gelo: a Teimosa, partida ao meio no mar congelado, ao por do sol. No lago que ela abriu, uma baleia velha sobe para respirar."""
import math, os, random, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from oficina import *

LX, LZ = 25, 21
m = Mapa("navio", "Navio no Gelo", (LX, LZ), [(-4.4, 0, 0.0), (4.4, 0, 0.0), (-22.0, 0, -2.0), (-1.5, 0, -15.5), (22.8, 0, 1.0), (-1.0, 0, 17.6)], tem_chao=False, queda=-4.0, alto=14.0, semente=15); m.leve = True
SOL = (1.0, .62, .34)
m.tinta("gelo", (.60, .59, .70), (.53, .51, .64), 7); m.tinta("gelo_lado", (.46, .62, .66)); m.tinta("gelo_claro", (.70, .74, .81)); m.tinta("neve", (.80, .75, .81)); m.tinta("neve2", (.86, .81, .85)); m.tinta("campo", (.70, .65, .74), (.63, .57, .69), 7); m.tinta("trilho", (.49, .47, .60))
m.tinta("agua", (.05, .17, .21), (.08, .24, .27), 7, molhado=.5, luz_a=SOL, luz_b=(.95, .40, .55), escala=2.0);
m.tinta("casco", (.76, .17, .12), (.56, .13, .12), 1); m.tinta("casco2", (.23, .14, .21), (.34, .17, .16), 1); m.tinta("casco_dentro", (.42, .16, .14), (.30, .13, .14), 5); m.tinta("faixa", (.93, .87, .78), (.80, .70, .62), 1)
m.tinta("branco", (.86, .81, .78), (.72, .62, .60), 1); m.tinta("conves", (.55, .37, .27), (.44, .29, .23), 4); m.tinta("dentro", (.15, .09, .14), (.11, .07, .11), 5); m.tinta("piso", (.34, .24, .28), (.26, .18, .22), 1)
m.tinta("amarelo", (.95, .66, .15), (.80, .48, .12), 1); m.tinta("ferro", (.20, .16, .22)); m.tinta("ferro2", (.40, .34, .40), (.46, .26, .18), 1); m.tinta("preto", (.08, .06, .09)); m.tinta("cano", (.72, .42, .22), (.50, .28, .18), 1); m.tinta("bronze", (.86, .56, .24), (.60, .36, .18), 9)
m.tinta("barraca", (.96, .45, .12), (.84, .32, .10), 10, escala=1.4); m.tinta("barraca2", (.98, .72, .24)); m.tinta("lona", (.18, .46, .42), (.13, .36, .35), 9); m.tinta("madeira", (.62, .43, .28), (.50, .33, .22), 4); m.tinta("corda", (.76, .62, .42)); m.tinta("rosa", (.90, .24, .42))
m.tinta("baleia", (.37, .30, .47), (.45, .37, .55), 9); m.tinta("barriga", (.70, .62, .70), (.58, .50, .62), 10, escala=.5); m.tinta("craca", (.82, .74, .70), (.66, .56, .56), 9); m.tinta("vapor", (.90, .86, .92), brilho=.35, sem_sombra=True)
m.tinta("pinguim", (.13, .11, .17)); m.tinta("pinguim_b", (.92, .88, .88)); m.tinta("bico", (.98, .56, .14))
m.tinta("janela", (1, .78, .42), (.80, .50, .26), 1, brilho=1.1, sem_sombra=True); m.tinta("luz", (1, .80, .46), brilho=1.7, sem_sombra=True); m.tinta("luz_falha", (1, .76, .42), brilho=1.7, pisca=2.0, sorteio=.4, sem_sombra=True); m.tinta("luz_vermelha", (1, .14, .10), brilho=1.8, pisca=1.0, sorteio=.3, sem_sombra=True)
m.tinta("fogo", (1, .52, .12), brilho=1.8, pisca=2.0, sorteio=.7, sem_sombra=True); m.tinta("berg", (.64, .54, .70), sem_sombra=True); m.tinta("berg_sol", (.98, .68, .54), sem_sombra=True); m.tinta("longe", (.40, .26, .40), sem_sombra=True)

# ---- ajudas -----------------------------------------------------------------------------
def marca(): return {k: len(v[0]) for k, v in m.malhas.items()}
def tomba(antes, eixo, a):
    """Inclina no plano x-y tudo o que foi desenhado depois de `marca`, em volta de `eixo`."""
    c, s = math.cos(a), math.sin(a)
    for k, (v, _, _) in m.malhas.items():
        for i in range(antes.get(k, 0), len(v)):
            x, y = v[i][0] - eixo[0], v[i][1] - eixo[1]; v[i] = (eixo[0] + x * c - y * s, eixo[1] + x * s + y * c, v[i][2])


def pedra(mat, c, r, h, n=7, topo=.6, torto=.22, tampa=None):
    """Bloco de gelo lapidado: fundo largo, tampo torto."""
    g = random.uniform(0, TAU); ks = [random.uniform(1 - torto, 1 + torto * .5) for _ in range(n)]; hs = [h * random.uniform(.82, 1.0) for _ in range(n)]
    r = r if isinstance(r, tuple) else (r, r); f = lambda i, k, y: (c[0] + math.cos(g + TAU * i / n) * r[0] * ks[i] * k, c[1] + y, c[2] + math.sin(g + TAU * i / n) * r[1] * ks[i] * k)
    v = [f(i, 1, 0) for i in range(n)] + [f(i, topo, hs[i]) for i in range(n)]; m.poe(mat, v, [(i, i + n, (i + 1) % n + n, (i + 1) % n) for i in range(n)]); m.poe(tampa or mat, v[n:], [tuple(reversed(range(n)))])


def gelo_solido(x, z, t, giro=0.0, y=0.0):
    """Laje que da para subir: o desenho e a caixa, com as quinas lascadas e neve em cima."""
    m.bloco((x, y, z), t, giro); a, h, b = t[0] / 2, t[1], t[2] / 2; q = min(a, b) * .34
    base = [(-a, -b + q), (-a + q, -b), (a - q * .6, -b), (a, -b + q * .8), (a, b - q), (a - q, b), (-a + q * .8, b), (-a, b - q * .5)]; n = 8
    f = lambda p, k, y_: soma((x, y + y_, z), gira((p[0] * k, 0, p[1] * k), giro)); v = [f(p, 1.02, 0) for p in base] + [f(p, .99, h * .86) for p in base] + [f(p, .92, h) for p in base]
    m.poe("gelo_lado", v[:16], [(i, i + n, (i + 1) % n + n, (i + 1) % n) for i in range(n)]); m.poe("neve", v[8:], [(i, i + n, (i + 1) % n + n, (i + 1) % n) for i in range(n)] + [tuple(reversed(range(n, 2 * n)))])


def monte(x, z, r, h, mat="neve"):
    """Neve fofa so de enfeite, baixa."""
    n = 11; ks = [random.uniform(.8, 1.12) for _ in range(n)]; v = [(x + math.cos(TAU * i / n) * r * ks[i] * k, y, z + math.sin(TAU * i / n) * r * ks[i] * k * .8) for k, y in ((1, .012), (.62, h * .7), (.3, h)) for i in range(n)]
    m.poe(mat, v, [(j * n + i, j * n + i + n, j * n + (i + 1) % n + n, j * n + (i + 1) % n) for j in (0, 1) for i in range(n)] + [tuple(reversed(range(2 * n, 3 * n)))])


# ---- gelo e lago ------------------------------------------------------------------------------
AGUA = -.45; X0, X1, Z0, Z1 = 4.0, 21.0, 5.0, 16.0; MX, MZ = (X0 + X1) / 2, (Z0 + Z1) / 2
def chao(x0, x1, z0, z1): c, t = ((x0 + x1) / 2, -4.0, (z0 + z1) / 2), (x1 - x0, 4.0, z1 - z0); m.bloco(c, t); m.caixa("gelo", (c[0], -.3, c[2]), (t[0], .3, t[2]))
chao(-LX - .5, X0, -LZ - .5, LZ + .5); chao(X0, LX + .5, -LZ - .5, Z0); chao(X1, LX + .5, Z0, LZ + .5); chao(X0, X1, Z1, LZ + .5)
for x, z in ((X0, Z0), (X0, Z1), (X1, Z0), (X1, Z1)): m.bloco((x, -4, z), (4.2, 4.0, 4.2), TAU / 8); m.caixa("gelo", (x, -.302, z), (4.2, .3, 4.2), TAU / 8)
m.caixa("agua", (MX, AGUA - .3, MZ), (X1 - X0 + 1, .3, Z1 - Z0 + 1))
# Beira do lago: gelo grosso mais claro, com lascas para dentro da agua.
K = 2.97; beira = [(X0 + K, Z0), (X1 - K, Z0), (X1, Z0 + K), (X1, Z1 - K), (X1 - K, Z1), (X0 + K, Z1), (X0, Z1 - K), (X0, Z0 + K)]; MX, MZ = (X0 + X1) / 2, (Z0 + Z1) / 2
for i in range(8):
    a, b = beira[i], beira[(i + 1) % 8]; n = max(2, round(math.dist(a, b) / 1.5))
    for j in range(n):
        p, q = (tuple(a[k] + (b[k] - a[k]) * (j + d) / n for k in (0, 1)) for d in (0, 1))
        fora = lambda s, d, y: (s[0] + (s[0] - MX) * d, y, s[1] + (s[1] - MZ) * d)
        P, Q = (p[0], .012, p[1]), (q[0], .012, q[1]); P2, Q2 = (p[0], AGUA - .1, p[1]), (q[0], AGUA - .1, q[1]); m.poe("gelo_lado", [P, Q, Q2, P2], [(0, 1, 2, 3), (3, 2, 1, 0)])
        A, B = fora(p, .05 + .05 * random.random(), .012), fora(q, .05 + .05 * random.random(), .012); m.poe("gelo_claro", [P, Q, B, A], [(3, 2, 1, 0), (0, 1, 2, 3)])
# Rachaduras que saem do lago e do navio.
def racha(x, z, a, comp, larg=.16):
    pts = [(x, z)]; k = max(3, int(comp / 1.3))
    for i in range(k): a += random.uniform(-.55, .55); pts.append((pts[-1][0] + math.cos(a) * comp / k, pts[-1][1] + math.sin(a) * comp / k))
    v = []
    for i, p in enumerate(pts): w = larg * (1 - i / k) * .5 + .01; v += [(p[0] - math.sin(a) * w, .014, p[1] + math.cos(a) * w), (p[0] + math.sin(a) * w, .014, p[1] - math.cos(a) * w)]
    m.poe("gelo_lado", v, [f for i in range(k) for f in ((2 * i, 2 * i + 1, 2 * i + 3, 2 * i + 2), (2 * i + 2, 2 * i + 3, 2 * i + 1, 2 * i))])
for x, z, a, c in ((X0, 8, 3.0, 9), (X0, 13, 3.4, 7), (7.5, Z0, -2.0, 8), (15, Z0, -1.2, 7), (12, Z1, 1.4, 4), (-5, -10.5, 1.9, 9), (2.0, -10.4, 1.2, 8), (-14, -10, 1.7, 6), (-9, 3, 2.6, 7), (0, 9, 1.8, 6)): racha(x, z, a, c)
for x, z, r in ((-9.0, 1.6, 1.7), (1.4, 12.4, 1.9), (-17.4, 1.4, 1.6), (9.4, -4.4, 1.8), (17.4, -2.6, 1.5), (-3.4, 6.6, 1.3), (-14.6, 8.4, 1.3), (22.9, 9.4, 1.2)): monte(x, z, r, .07)

# ---- baleia ---------------------------------------------------------------------------------------
BX, BZ, BC, BL, ALTO, VAI, RITMO = 9.8, 10.5, 7.2, 3.0, .75, .6, 540
b = m.bloco((BX, ALTO - 5.0, BZ), (BC, 5.0, BL), balanca=(0, VAI, 0), periodo=RITMO); m.no = "movel%d" % b
def anel(x, y, a, h, n=14, e=.62): return [(x, y + math.copysign(abs(math.sin(t)) ** e, math.sin(t)) * h, math.copysign(abs(math.cos(t)) ** e, math.cos(t)) * a) for t in (TAU * i / n for i in range(n))]
def corpo(mat, aneis, n=14): v = [p for a in aneis for p in a]; m.poe(mat, v, [(i * n + j, i * n + (j + 1) % n, (i + 1) * n + (j + 1) % n, (i + 1) * n + j) for i in range(len(aneis) - 1) for j in range(n)] + [tuple(reversed(range(n))), tuple(range((len(aneis) - 1) * n, len(aneis) * n))])
T = 5.0
corpo("baleia", [anel(-5.6, T - 1.5, .35, .30), anel(-4.6, T - 1.1, .9, .70), anel(-3.7, T - .98, 1.40, .97), anel(-2.0, T - 1.02, 1.66, 1.02), anel(.6, T - 1.04, 1.74, 1.05), anel(2.6, T - 1.02, 1.66, 1.03), anel(3.7, T - 1.02, 1.42, .98), anel(4.6, T - 1.16, 1.05, .78), anel(5.2, T - 1.35, .5, .42)])
corpo("barriga", [anel(.8, T - 1.75, 1.72, .75), anel(2.6, T - 1.72, 1.78, .74), anel(3.8, T - 1.66, 1.56, .66), anel(4.8, T - 1.62, 1.15, .50), anel(5.45, T - 1.55, .5, .25)])
m.rolo("baleia", [(-3.4, T - .10, 0), (-3.0, T + .26, 0), (-3.5, T + .42, 0)], [(.16, .5), (.12, .3), (.04, .06)], 6)
for s in (-1, 1):
    m.rolo("preto", [(3.55, T - 1.02, s * 1.40), (3.62, T - 1.02, s * 1.60)], [.20, .13], 8); m.rolo("craca", [(3.62, T - .98, s * 1.56), (3.66, T - .97, s * 1.63)], [.06, .03], 5)
    m.tubo("craca", [(3.2, T - .74, s * 1.52), (3.6, T - .70, s * 1.48), (4.0, T - .82, s * 1.34)], .035, 4)
    m.rolo("baleia", [(1.4, T - 1.7, s * 1.5), (.6, T - 1.75, s * 2.5), (-.5, T - 1.8, s * 3.1)], [(.55, .14), (.50, .11), (.12, .04)], 8)
for i in range(26):
    x, z, r = random.uniform(-3.2, 4.0), random.uniform(-1.15, 1.15), random.uniform(.07, .19); m.cilindro("craca", (x, T - .02, z), r, .05, 6, r2=r * .55)
for x0, z0, a in ((-1.4, -.7, .3), (.9, .8, -.4), (2.0, -.2, .9)): m.tubo("craca", [(x0 + math.cos(a) * t, T + .008, z0 + math.sin(a) * t + .12 * math.sin(t * 4)) for t in (0, .5, 1.0, 1.5)], .03, 4)
for s in (-1, 1): m.rolo("preto", [(2.7, T + .0, s * .16), (3.1, T + .015, s * .10)], [(.10, .02), (.06, .02)], 6)
m.no = "fixo"
# O rabo aparece quando o corpo desce, e o jato quando ele sobe. Sao so desenho: o bloco deles mora no fundo.
def so_desenho(c, vai, periodo): return m.bloco((c[0], -9, c[2]), (.1, .1, .1), balanca=(0, vai, 0), periodo=periodo)
r = so_desenho((5.4, 0, 6.7), -1.0, RITMO); m.no = "movel%d" % r; Y = 9 + AGUA - .1
m.rolo("baleia", [(0, Y - 1.6, 0), (0, Y - .5, 0), (-.1, Y + .35, 0)], [(.34, .30), (.26, .22), (.20, .16)], 8)
for s in (-1, 1): v = [(-.1, Y + .2, 0), (.15, Y + .62, s * .5), (.1, Y + .95, s * 1.25), (-.35, Y + 1.15, s * 1.75), (-.45, Y + .80, s * .95), (-.35, Y + .66, s * .12)]; q = [soma(p, (.12, 0, 0)) for p in v]; m.poe("baleia", v + q, [tuple(range(6)), tuple(reversed(range(6))), tuple(range(6, 12)), tuple(reversed(range(6, 12)))] + [f for i in range(6) for f in ((i, i + 6, (i + 1) % 6 + 6, (i + 1) % 6), ((i + 1) % 6, (i + 1) % 6 + 6, i + 6, i))])
r = so_desenho((BX + 2.9, 0, BZ), 1.55, RITMO); m.no = "movel%d" % r; Y = 9 - .15
def bola(mat, c, r, n=9): m.rolo(mat, [soma(c, (0, r * y, 0)) for y in (-1, -.72, 0, .72, 1)], [r * k for k in (.12, .70, 1, .70, .12)], n)
for x, y, z, r_ in ((0, -.55, 0, .13), (.02, -.2, 0, .17), (-.04, .18, .03, .22), (.22, .58, .10, .30), (-.26, .66, -.12, .34), (.05, .92, .2, .30), (.02, 1.05, -.2, .26)): bola("vapor", (x, Y + y, z), r_)
m.no = "fixo"
# Placa redonda que gira sozinha.
PX, PZ, PD = 17.2, 10.5, 4.6
p = m.bloco((PX, -4, PZ), (PD, 4.12, PD), redondo=True, gira=.5); m.no = "movel%d" % p; m.cilindro("gelo_lado", (0, 3.2, 0), PD / 2, .84, 20); m.cilindro("neve", (0, 4.04, 0), PD / 2 - .02, .08, 20, r2=PD / 2 - .12)
for r_ in (.8, 1.45): m.tubo("gelo_lado", [(math.cos(TAU * i / 18) * r_, 4.115, math.sin(TAU * i / 18) * r_) for i in range(18)], .035, 4, True)
for a in (.3, 2.2, 4.4): m.tubo("gelo_lado", [(math.cos(a) * .8, 4.118, math.sin(a) * .8), (math.cos(a + .2) * 1.4, 4.118, math.sin(a + .2) * 1.4), (math.cos(a + .1) * 2.1, 4.118, math.sin(a + .1) * 2.1)], .03, 4)
m.no = "fixo"
for x, z, r_ in ((6.4, 14.4, .5), (14.4, 14.6, .7), (13.8, 6.4, .55), (19.6, 7.0, .4), (7.6, 6.2, .35)): pedra("gelo_claro", (x, AGUA - .15, z), r_, .28, 6, .8, tampa="neve2")

# ---- navio: popa --------------------------------------------------------------------------------------
NZ0, NZ1, CO = -21.0, -11.0, 2.4; NZ = (NZ0 + NZ1) / 2; PO0, PO1 = -LX - .5, -5.5
m.bloco(((PO0 + PO1) / 2, 0, NZ), (PO1 - PO0, CO, NZ1 - NZ0))
def casca(x0, x1, y1a, y1b, liso=False):
    """Lado do casco, com a chapa abrindo para cima, a linha d'agua escura e o friso claro."""
    n = max(2, round((x1 - x0) / 2.6)); h = lambda x: y1a + (y1b - y1a) * (x - x0) / (x1 - x0)
    for i in range(n):
        a, b_ = (x0 + (x1 - x0) * (i + d) / n for d in (0, 1))
        for mat, k0, k1, z0, z1 in (("casco2", 0, .30, -.10, -.03), ("casco", .30, .86, -.03, .0), ("faixa", .86, .93, .03, .03), ("casco", .93, 1, .0, .02)):
            m.poe(mat, [(a, h(a) * k0, NZ1 + z0), (b_, h(b_) * k0, NZ1 + z0), (b_, h(b_) * k1, NZ1 + z1), (a, h(a) * k1, NZ1 + z1)], [(0, 1, 2, 3)])
        if i: m.poe("casco2", [(a - .03, h(a) * .30, NZ1 + .012), (a + .03, h(a) * .30, NZ1 + .012), (a + .03, h(a) * .86, NZ1 + .03), (a - .03, h(a) * .86, NZ1 + .03)], [(0, 1, 2, 3)])
casca(-34, PO1, CO, CO); m.caixa("conves", ((PO0 + PO1) / 2, CO - .08, NZ), (PO1 - PO0, .08, NZ1 - NZ0)); m.caixa("casco", (-30, 0, NZ), (9, CO, NZ1 - NZ0 - .1))
def vigia(x, y, z=NZ1, aceso=False): m.rolo("bronze", [(x, y, z), (x, y, z + .09)], [.30, .27], 10); m.rolo("luz_falha" if aceso else "preto", [(x, y, z + .05), (x, y, z + .11)], [.19, .18], 9)
for i, x in enumerate((-23, -20.4, -17.8, -15.2, -8.0)): vigia(x, 1.32, aceso=i in (1, 4))
def guarda(x0, x1, z, y=lambda x: CO, bate=True):
    """Amurada: baixa o bastante para pular por cima, com corrimao."""
    n = max(1, round((x1 - x0) / 2.0)); pts = [(x0 + (x1 - x0) * i / n, z) for i in range(n + 1)]
    for x, z_ in pts: m.tubo("branco", [(x, y(x), z_), (x, y(x) + .74, z_)], .045, 4)
    for h in (.40, .74): m.tubo("branco", [(pts[0][0], y(pts[0][0]) + h, z), (pts[-1][0], y(pts[-1][0]) + h, z)], .04, 4)
guarda(-17.0, -13.4, NZ1 + -.12); guarda(-6.9, -5.8, NZ1 - .12)
# Castelo: dois andares, passarela e chamine.
C0, C1, CZ0, CZ1 = -LX - .5, -17.4, NZ0, -13.6; CX, CZ = (C0 + C1) / 2, (CZ0 + CZ1) / 2
m.bloco((CX, CO, CZ), (C1 - C0, 2.6, CZ1 - CZ0)); m.caixa("branco", (CX - 2, CO, CZ), (C1 - C0 + 4, 2.45, CZ1 - CZ0)); m.caixa("casco", (CX - 1.95, CO + 2.45, CZ + .05), (C1 - C0 + 4.1, .15, CZ1 - CZ0 + .1)); m.caixa("casco2", (CX - 2, CO, CZ), (C1 - C0 + 4.04, .3, CZ1 - CZ0 + .04))
for x in (-24.0, -21.6, -19.2): m.caixa("bronze", (x, CO + 1.05, CZ1), (1.3, .92, .10)); m.caixa("janela", (x, CO + 1.13, CZ1 + .02), (1.12, .76, .10))
m.caixa("casco2", (C1, CO, -15.0), (.10, 1.95, 1.0)); m.caixa("casco", (C1 + .02, CO + .06, -15.0), (.10, 1.82, .84)); m.rolo("bronze", [(C1 + .06, CO + 1.35, -15.0), (C1 + .12, CO + 1.35, -15.0)], [.19, .17], 8)
for z in (-17.2, -19.2): m.caixa("bronze", (C1, CO + 1.05, z), (.10, .92, 1.2)); m.caixa("janela", (C1 + .02, CO + 1.13, z), (.10, .76, 1.02))
P0, P1, PZ0, PZ1, PY = -LX - .5, -20.4, NZ0, -15.2, CO + 2.6
m.bloco(((P0 + P1) / 2, PY, (PZ0 + PZ1) / 2), (P1 - P0, 2.5, PZ1 - PZ0)); m.caixa("branco", ((P0 + P1) / 2 - 1.4, PY, (PZ0 + PZ1) / 2), (P1 - P0 + 2.8, 2.3, PZ1 - PZ0), topo=(1.02, 1.02)); m.caixa("casco", ((P0 + P1) / 2 - 1.4, PY + 2.3, (PZ0 + PZ1) / 2), (P1 - P0 + 3.2, .2, PZ1 - PZ0 + .5))
for x in (-24.4, -23.05, -21.7): m.caixa("janela", (x, PY + 1.05, PZ1 + .02), (1.16, .86, .1)); m.caixa("preto", (x + .67, PY + 1.0, PZ1 + .03), (.12, .96, .1))
for z in (-16.3, -17.9, -19.5): m.caixa("janela", (P1 + .02, PY + 1.05, z), (.1, .86, 1.3))
guarda(-20.0, -17.7, CZ1 - .12, lambda x: PY)
for x in (-29.6,): m.cilindro("amarelo", (x, PY, NZ), 1.7, 5.2, 14, r2=1.5); m.cilindro("casco", (x, PY + 3.0, NZ), 1.62, .8, 14); m.cilindro("preto", (x, PY + 5.2, NZ), 1.55, .5, 14)
m.tubo("branco", [(-23.4, PY + 2.5, -18.4), (-23.4, PY + 6.4, -18.4)], .10, 5); m.tubo("branco", [(-24.6, PY + 4.6, -18.4), (-22.2, PY + 4.6, -18.4)], .06, 4); m.cilindro("luz_vermelha", (-23.4, PY + 6.4, -18.4), .15, .26, 7)
g = m.bloco((-23.4, -9, -18.4), (.1, .1, .1), gira=1.6); m.no = "movel%d" % g; m.caixa("casco", (0, 9 + PY + 5.0, 0), (2.6, .34, .22)); m.caixa("ferro", (0, 9 + PY + 4.7, 0), (.3, .34, .3)); m.no = "fixo"
def boia(x, y, z, g_=0.0): m.anel("rosa", (x, y, z), .40, .11, g_, 14); [m.anel("branco", (x, y, z), .40, .122, g_, 3, a, a + .35) for a in (0, TAU / 4, TAU / 2, TAU * .75)]
boia(-18.0, CO + 1.3, CZ1 + .08)
m.solido("madeira", (-14.4, CO, NZ0 + .75), (1.5, 1.2, 1.5)); m.solido("lona", (-12.4, CO, NZ0 + .85), (2.4, .85, 1.7)); m.tambor("ferro2", (-10.0, CO, -12.6), .9, 1.05, 12)
def cabeco(x, y, z):
    for s in (-.34, .34): m.cilindro("ferro", (x + s, y, z), .17, .55, 8); m.cilindro("ferro", (x + s, y + .5, z), .23, .1, 8)
    m.bloco((x, y, z), (1.0, .58, .44))
cabeco(-14.8, CO, -11.9)
# A neve se juntou no casco e virou rampa.
def rampa_neve(x, z, comp, larg, sobe, giro=0.0):
    m.bloco((x, 0, z), (comp, .06, larg), giro, rampa=sobe); n = 6; v = []
    for i in range(n + 1):
        t = i / n; y = .06 + sobe * t; X = -comp / 2 + comp * t; w = larg / 2
        v += [soma((x, 0, z), gira(q, giro)) for q in ((X, 0, -w), (X, y, -w), (X, y + .01, 0), (X, y, w), (X - .15, y * .45, w + .25 + .3 * t), (X, -.02, w + .4 + .7 * t))]
    m.poe("neve", v, [(i * 6 + j, i * 6 + j + 1, i * 6 + j + 7, i * 6 + j + 6) for i in range(n) for j in range(5)] + [(n * 6 + j for j in range(6))] if False else [(i * 6 + j, i * 6 + j + 1, i * 6 + j + 7, i * 6 + j + 6) for i in range(n) for j in range(5)] + [tuple(n * 6 + j for j in range(6))])
rampa_neve(-10.6, NZ1 + 1.1, 6.6, 2.2, CO - .08)
for x, z, r_, h in ((-7.4, -8.9, 1.5, .55), (-9.4, -8.5, 1.8, .42), (-12.0, -8.7, 1.7, .26), (-6.6, -10.2, 1.0, .9)): monte(x, z, r_, h)

# ---- o meio partido ----------------------------------------------------------------------------------------
PR0, PR1, Y0, Y1 = 2.5, LX + .5, 1.4, 4.0; SOBE = (Y1 - Y0) / (PR1 - PR0); alt = lambda x: Y0 + SOBE * (x - PR0); ANG = math.atan(SOBE)
def corte(x, s, alto):
    """Parede rasgada de uma metade, virada para o meio: porao aceso, chao de ferro, canos e chapa em dente."""
    m.poe("casco_dentro", [(x, 0, NZ0), (x, 0, NZ1), (x, alto, NZ1), (x, alto, NZ0)], [(0, 1, 2, 3) if s < 0 else (3, 2, 1, 0)][:1]); g_ = s * TAU / 4
    for z, w in ((-19.4, 2.2), (-16.4, 2.6), (-13.0, 2.4)): m.caixa("dentro", (x + s * .03, .18, z), (.06, alto - .62, w)); m.caixa("luz_falha" if w > 2.5 else "cano", (x + s * .08, alto - .72, z), (.08, .10, w * .6))
    m.caixa("ferro2", (x + s * .10, alto - .34, NZ), (.24, .16, NZ1 - NZ0)); m.caixa("ferro2", (x + s * .10, 0, NZ), (.24, .16, NZ1 - NZ0))
    for z in (-20.4, -17.9, -14.8, -11.6): m.caixa("ferro2", (x + s * .10, 0, z), (.24, alto - .1, .22))
    m.tubo("cano", [(x + s * .16, .8, -20.2), (x + s * .16, .8, -15.4), (x + s * .16, alto - .5, -15.2), (x + s * .16, alto - .5, -11.4)], .10, 6)
    # Dentes de chapa para fora.
    for k in range(9):
        z = NZ0 + .5 + k * 1.12; c = random.uniform(.25, .7); m.poe("casco", [(x, alto - .02, z - .5), (x, alto - .02, z + .5), (x + s * c, alto - random.uniform(-.12, .2), z + random.uniform(-.3, .3))], [(0, 1, 2), (2, 1, 0)])
    for y0 in (.1, .8, 1.5):
        if y0 + .6 < alto: c = random.uniform(.3, .7); m.poe("casco", [(x, y0, NZ1), (x, y0 + .62, NZ1), (x + s * c, y0 + random.uniform(.1, .5), NZ1 + random.uniform(-.1, .25))], [(0, 1, 2), (2, 1, 0)])
corte(PO1, 1, CO); corte(PR0, -1, Y0)
# Costelas do casco que ficaram de pe, la no fundo.
for i, x in enumerate((-4.1, -2.4, -.7, 1.0)):
    h = (4.6, 5.6, 5.2, 3.6)[i]; m.tubo("ferro2", [(x, 0, NZ0 - .1), (x + .05, h * .5, NZ0 - .45), (x + .12, h * .85, NZ0 - .15), (x + .2, h, NZ0 + .55)], .17, 5)
m.tubo("ferro2", [(PO1, 2.1, NZ0 - .3), (PR0, 2.3, NZ0 - .3)], .13, 5)
for x, z, r_ in ((-4.6, -20.4, .5), (1.7, -20.3, .6)): pedra("gelo_claro", (x, 0, z), r_, .7, 6, .5, tampa="neve2")
m.luz((-1.5, 2.2, -16.4), (1, .58, .28), 2.4, 9)
# O mastro caido e a ponte entre as metades.
VZ, VY = -14.2, 2.46
m.bloco((-1.2, VY, VZ), (13.6, .74, .8)); m.rolo("amarelo", [(-9.6, VY + .37, VZ), (-8, VY + .37, VZ), (5.6, VY + .37, VZ), (6.6, VY + .36, VZ)], [.36, .39, .37, .30], 10)
for x in (-7.2, -3.2, .8, 4.6): m.tubo("casco", [(x - .12, VY + .37, VZ), (x + .12, VY + .37, VZ)], .44, 10)
m.tubo("amarelo", [(-7.9, VY + .4, VZ - 1.7), (-7.9, VY + .4, VZ + 1.5)], .10, 5); m.cilindro("luz", (-7.9, VY + .30, VZ + 1.5), .17, .22, 7); m.tubo("corda", [(-7.9, VY + .5, VZ + 1.4), (-5, .8, NZ1 + .4), (-3.0, .02, NZ1 + 1.6)], .045, 4)
m.tambor("ferro2", (5.0, alt(4.6), VZ), 1.0, VY - alt(4.6), 10); m.solido("madeira", (-7.2, CO, VZ), (.7, VY - CO + .02, 1.2))

# ---- proa -------------------------------------------------------------------------------------------------------
m.bloco(((PR0 + PR1) / 2, 0, NZ), (PR1 - PR0, Y0, NZ1 - NZ0), rampa=Y1 - Y0); casca(PR0, PR1, Y0, Y1)
m.poe("conves", [(PR0, Y0, NZ0), (PR1, Y1, NZ0), (PR1, Y1, NZ1), (PR0, Y0, NZ1)], [(3, 2, 1, 0)])
# Bico, do lado de fora: a parede do lugar e a amurada que sobe.
bico = [(0, 5.0), (5, 4.4), (9.5, 2.6), (13, 0)]; q = marca()
for s in (-1, 1):
    for (xa, za), (xb, zb) in zip(bico, bico[1:]):
        for mat, ya, yb, ka, kb in (("casco2", -3, .6, .55, .74), ("casco", .6, 3.5, .74, .97), ("faixa", 3.5, 3.72, .98, .99), ("casco", 3.72, 5.4, .985, 1.04)):
            f = lambda x, z, y, k: (PR1 + x * (k if x > 8 else 1), y + x * .04, NZ + s * z * k); m.poe(mat, [f(xa, za, ya, ka), f(xb, zb, ya, ka), f(xb, zb, yb, kb), f(xa, za, yb, kb)], [(0, 1, 2, 3), (3, 2, 1, 0)])
m.poe("conves", [(PR1, 4.0, NZ - 4.9), (PR1 + 5, 4.0, NZ - 4.3), (PR1 + 9.5, 4.0, NZ - 2.5), (PR1 + 13, 4.0, NZ), (PR1 + 9.5, 4.0, NZ + 2.5), (PR1 + 5, 4.0, NZ + 4.3), (PR1, 4.0, NZ + 4.9)], [tuple(range(7)), tuple(reversed(range(7)))])
m.tubo("branco", [(PR1 + 7, 4, NZ), (PR1 + 7, 9.6, NZ)], .13, 5); m.cilindro("luz_falha", (PR1 + 7, 9.6, NZ), .22, .34, 7); m.tubo("corda", [(PR1 + 7, 9.4, NZ), (12, 5.0, NZ)], .05, 4); tomba(q, (PR1, 4.0), ANG)
q = marca(); m.caixa("casco", (PR1 - .3, Y1, NZ), (.22, .9, NZ1 - NZ0)); m.caixa("faixa", (PR1 - .3, Y1 + .9, NZ), (.34, .12, NZ1 - NZ0)); tomba(q, (PR1, Y1), ANG)
q = marca(); m.texto("faixa", "TEIMOSA", (13.6, 1.62, NZ1 + .05), 1.45, fundo=.10); tomba(q, (13.6, 1.62), ANG)
for x in (4.6, 6.8, 20.2, 22.6): vigia(x, alt(x) * .56, aceso=x in (6.8, 22.6))
guarda(8.0, 24.4, NZ1 - .12, alt)
def na_proa(x, z, t, mat, tampa=None, abre=.0):
    """Caixa que acompanha a inclinacao do conves."""
    y = alt(x - t[0] / 2) - .02; m.bloco((x, y, z), t, rampa=SOBE * t[0]); m.caixa(mat, (x, y, z), t, rampa=SOBE * t[0])
    if tampa: m.caixa(tampa, (x, y + t[1] - .02, z), (t[0] + .2, .16, t[2] + .2), rampa=SOBE * t[0])
na_proa(12.6, -17.2, (5.4, .85, 4.2), "amarelo", "casco2"); na_proa(20.0, -18.6, (2.4, 1.0, 2.0), "ferro2", "ferro")
for k in (-1.4, 0, 1.4): m.caixa("ferro", (12.6 + k, alt(12.6 + k) + .92, -17.2), (.12, .12, 4.3))
m.rolo("ferro", [(20.0, alt(20) + 1.35, -19.5), (20.0, alt(20) + 1.35, -17.7)], [.48, .48], 10)
elos = [(20.4 + i * .42, alt(20.4 + i * .42) + .1, -17.4 + .55 * i + .12 * math.sin(i * 2)) for i in range(9)]
for i, e in enumerate(elos): m.anel("ferro", e, .17, .05, i * 1.3, 7, rx=.24)
# Ancora pendurada no casco.
AX, AZ = 24.0, NZ1 + .16; q = marca(); m.tubo("ferro", [(AX, 2.9, AZ), (AX, .9, AZ)], .13, 6); m.tubo("ferro", [(AX - .5, 2.55, AZ), (AX + .5, 2.55, AZ)], .09, 5); m.rolo("ferro", [(AX - 1.0, 1.55, AZ), (AX - .6, .95, AZ), (AX, .72, AZ), (AX + .6, .95, AZ), (AX + 1.0, 1.55, AZ)], [.05, .15, .18, .15, .05], 6); m.anel("ferro", (AX, 3.1, AZ), .22, .06, 0, 10); m.anel("ferro", (AX, 3.5, AZ - .06), .20, .05, 0, 8)
# Lajes levantadas pela batida, servindo de escada.
gelo_solido(17.6, -9.3, (3.0, 1.25, 2.6), .12); gelo_solido(20.6, -9.5, (2.6, 2.3, 2.4), -.06); gelo_solido(8.6, -9.9, (2.4, .95, 1.8), .05)
for x, z, r_, h in ((15.4, -10.4, .7, 1.0), (22.6, -10.2, .7, 1.2), (6.6, -10.5, .55, .7), (3.6, -10.5, .4, .5), (-6.3, -10.5, .45, .55), (-14.8, -10.5, .5, .6)): pedra("gelo_claro", (x, -.05, z), r_, h, 6, .45, tampa="neve2")

# ---- acampamento do resgate ---------------------------------------------------------------------------------------
def barraca(x, z, g_, comp=4.6, larg=3.6, h=2.2):
    m.onde, m.giro = (x, 0, z), g_; n = 7; arco = [(math.cos(math.pi * i / n) * larg / 2, math.sin(math.pi * i / n) ** .85 * h) for i in range(n + 1)]
    for k in range(4):
        a, b_ = -comp / 2 + comp * k / 4, -comp / 2 + comp * (k + 1) / 4; v = [(a, y, z_) for z_, y in arco] + [(b_, y, z_) for z_, y in arco]
        m.poe("barraca" if k % 2 else "barraca2", v, [(i, i + n + 1, i + n + 2, i + 1) for i in range(n)])
        m.tubo("ferro", [(b_, y + .02, z_) for z_, y in arco], .045, 4)
    for s, x_ in ((-1, -comp / 2), (1, comp / 2)): f = tuple(range(n + 1)); m.poe("barraca", [(x_, y, z_) for z_, y in arco], [f[::-1] if s > 0 else f])
    X = comp / 2 + .03; m.poe("dentro", [(X, 0, -.62), (X, 0, .62), (X, 1.2, .42), (X, 1.75, 0), (X, 1.2, -.42)], [(4, 3, 2, 1, 0)]); m.poe("luz", [(X + .01, .15, -.2), (X + .01, .15, .2), (X + .01, .8, .1), (X + .01, .8, -.1)], [(3, 2, 1, 0)])
    for s in (-1, 1): [m.tubo("corda", [(x_, 1.5, s * larg * .42), (x_ * 1.05, .05, s * (larg / 2 + .55))], .025, 4) for x_ in (-comp / 2, comp / 2)]
    m.onde, m.giro = (0, 0, 0), 0.0; m.bloco((x, 0, z), (comp, h * .78, larg), g_); m.bloco((x, h * .78, z), (comp, h * .22, larg * .55), g_)
barraca(-19.6, 14.6, -.35); barraca(-19.4, 7.0, .18, 4.0, 3.2, 2.0)
def trator(x, z, g_):
    m.onde, m.giro = (x, 0, z), g_
    m.caixa("amarelo", (0, .55, 0), (4.4, .95, 1.7)); m.caixa("casco", (0, .95, 0), (4.44, .22, 1.74)); m.caixa("amarelo", (.7, 1.5, 0), (2.3, 1.25, 1.9), topo=(.86, .9)); m.caixa("branco", (.7, 2.72, 0), (2.2, .14, 1.9)); m.caixa("janela", (1.82, 1.72, 0), (.1, .72, 1.45)); m.caixa("ferro", (-1.6, 1.5, 0), (1.2, .35, 1.4))
    for s in (-1, 1):
        m.caixa("janela", (.75, 1.72, s * .91), (1.5, .68, .1)); e = [(-2.3, .55), (-1.9, .12), (1.9, .12), (2.35, .55), (1.9, .98), (-1.9, .98)]
        v = [(a, y, s * .95 + d) for d in (-.32, .32) for a, y in e]; m.poe("ferro", v, [tuple(range(6)), tuple(reversed(range(6))), tuple(range(6, 12)), tuple(reversed(range(6, 12)))] + [f for i in range(6) for f in ((i, i + 6, (i + 1) % 6 + 6, (i + 1) % 6), ((i + 1) % 6, (i + 1) % 6 + 6, i + 6, i))])
        for k in (-1.7, -.6, .6, 1.7): m.rolo("ferro2", [(k, .55, s * 1.25), (k, .55, s * 1.32)], [.32, .28], 8)
        m.cilindro("luz", (2.2, 1.1, s * .55), .16, .1, 7)
    m.poe("casco", [(2.5, .1, -1.6), (2.5, .1, 1.6), (2.75, .95, 1.6), (2.75, .95, -1.6)], [(0, 1, 2, 3), (3, 2, 1, 0)]); m.tubo("ferro", [(2.2, .5, 0), (2.6, .5, 0)], .1, 4); m.cilindro("luz_falha", (.7, 2.86, 0), .16, .22, 7)
    m.onde, m.giro = (0, 0, 0), 0.0; m.bloco((x, 0, z), (5.0, 1.5, 2.6), g_); m.bloco(soma((x, 1.5, z), gira((.7, 0, 0), g_)), (2.3, 1.36, 1.9), g_)
trator(-9.6, 16.4, .32)
def treno(x, z, g_):
    m.onde, m.giro = (x, 0, z), g_
    for s in (-.55, .55): m.tubo("madeira", [(-1.7, .08, s), (1.5, .08, s), (1.95, .30, s), (2.05, .62, s)], .06, 4); [m.tubo("madeira", [(k, .08, s), (k, .36, s)], .05, 4) for k in (-1.3, 0, 1.2)]
    m.caixa("madeira", (-.1, .34, 0), (3.2, .10, 1.4)); m.caixa("lona", (-.8, .44, 0), (1.5, .85, 1.2), topo=(.9, .85)); m.caixa("madeira", (.75, .44, 0), (1.0, .7, 1.0)); m.tubo("corda", [(-.8, .46, -.62), (-.8, 1.32, -.4), (-.8, 1.32, .4), (-.8, .46, .62)], .035, 4)
    m.onde, m.giro = (0, 0, 0), 0.0; m.bloco((x, 0, z), (3.4, 1.15, 1.4), g_)
treno(-12.6, 8.6, -.5)
m.tambor("ferro2", (-15.0, 0, 11.6), .9, .85, 10); [m.rolo("fogo", [(-15.0 + math.cos(a) * .18, .8, 11.6 + math.sin(a) * .18), (-15.0 + math.cos(a) * .22, 1.15, 11.6 + math.sin(a) * .22), (-15.0 + math.cos(a) * .06, 1.55 + .1 * a, 11.6)], [.16, .17, .02], 6) for a in (0, 2, 4)]; m.luz((-15.0, 1.9, 11.6), (1, .52, .20), 3.0, 9)
m.solido("madeira", (-6.6, 0, 11.2), (1.4, 1.1, 1.4), .3); m.solido("madeira", (-6.5, 1.1, 11.2), (1.0, .8, 1.0), -.1); m.solido("lona", (-23.6, 0, 18.4), (2.9, 1.0, 5.4)); gelo_solido(-23.4, 2.4, (3.4, 1.5, 3.4), 0)
def baleeira(x, z, g_):
    """Bote salva-vidas tombado na neve."""
    m.onde, m.giro = (x, 0, z), g_; m.rolo("barraca2", [(-2.7, .75, 0), (-2.2, .62, 0), (-.8, .56, 0), (.8, .56, 0), (2.2, .62, 0), (2.7, .75, 0)], [(.12, .10), (.72, .50), (1.0, .60), (1.0, .60), (.72, .50), (.12, .10)], 12)
    m.rolo("casco", [(-2.3, .78, 0), (-.8, .74, 0), (.8, .74, 0), (2.3, .78, 0)], [(.80, .10), (1.07, .12), (1.07, .12), (.80, .10)], 12); m.rolo("faixa", [(-1.5, .95, 0), (-.9, 1.1, 0), (.9, 1.1, 0), (1.5, .95, 0)], [(.5, .10), (.72, .28), (.72, .28), (.5, .10)], 10)
    for k in (-.5, .1, .7): m.caixa("preto", (k - .1, 1.14, .62), (.34, .16, .1)); m.caixa("preto", (k - .1, 1.14, -.62), (.34, .16, .1))
    m.onde, m.giro = (0, 0, 0), 0.0; m.bloco((x, 0, z), (4.6, 1.3, 1.9), g_)
baleeira(12.6, -4.2, .28); monte(12.6, -4.0, 2.9, .22)
# Carga que caiu do porao.
m.solido("madeira", (3.6, 0, -8.4), (1.3, 1.0, 1.3), .5); m.solido("amarelo", (-4.4, 0, -7.0), (1.5, .8, 1.1), -.35)
for x, z in ((1.9, -8.9), (-6.9, NZ1 + .42)): m.tambor("casco", (x, 0, z), .8, 1.05, 10); m.cilindro("faixa", (x, .38, z), .415, .26, 10)
# Marca das esteiras e pegadas.
def trilha(pts, afasta, larg):
    for s in (-1, 1):
        for a, b_ in zip(pts, pts[1:]):
            d = unit((b_[0] - a[0], 0, b_[1] - a[1])); l = (-d[2] * s, 0, d[0] * s); f = lambda q, k: (q[0] + l[0] * (afasta + k), .013, q[1] + l[2] * (afasta + k)); m.poe("trilho", [f(a, -larg), f(b_, -larg), f(b_, larg), f(a, larg)], [(0, 1, 2, 3), (3, 2, 1, 0)])
trilha([(-7.4, 15.6), (-3.8, 13.8), (-1.4, 10.6), (-.8, 6.0), (-1.2, 0), (-1.4, -6.5), (-1.5, -10.4)], 1.0, .24); trilha([(-10.9, 7.6), (-8.0, 4.8), (-5.2, 3.6), (-1.6, 3.2)], .5, .06)
for i in range(16): t_ = i / 15; x, z = -13.4 + 9.5 * t_, 10.6 - 12 * t_; s = 1 if i % 2 else -1; m.cilindro("trilho", (x + s * .2, .001, z + s * .16), .15, .012, 7)
# Caminho de bandeirinhas ate o navio.
for i, (x, z) in enumerate(((-16.2, 5.6), (-14.4, 1.4), (-13.2, -3.0), (-13.8, -7.0))): m.tubo("madeira", [(x, 0, z), (x + .05, 1.7, z)], .04, 4); m.poe("rosa", [(x + .05, 1.7, z), (x + .75, 1.5, z + .08), (x + .05, 1.25, z)], [(0, 1, 2), (2, 1, 0)])

# ---- borda e fora -----------------------------------------------------------------------------------------------------
def muro(c, comp, g_):
    n = round(comp / 2.3)
    for i in range(n):
        x = -comp / 2 + comp * (i + .5) / n; p_ = soma(c, gira((x, 0, -1.0), g_))
        if p_[2] < -10.4 and (abs(c[0]) > 1 or not PO1 < p_[0] < PR0): continue
        pedra("gelo_claro" if i % 3 else "gelo_lado", (p_[0], -.1, p_[2]), 1.65 if i % 2 else 1.4, random.uniform(1.5, 3.3), 6, .5, tampa="neve2")
m.cerca(muro)
for x0, x1, z0, z1 in ((-190, -LX - .4, -190, 190), (LX + .4, 190, -190, 190), (-LX - .4, LX + .4, LZ + .4, 190), (-LX - .4, LX + .4, -190, -LZ - .4)): m.caixa("campo", ((x0 + x1) / 2, -.45, (z0 + z1) / 2), (x1 - x0, .4, z1 - z0))
def pinguim(x, y, z, g_, k=1.0):
    o = (m.onde, m.giro); m.onde, m.giro = (x, y, z), g_
    m.rolo("pinguim", [(0, 0, 0), (0, .35 * k, 0), (0, .75 * k, 0), (0, 1.0 * k, 0), (0, 1.15 * k, .02)], [.22 * k, .30 * k, .22 * k, .19 * k, .07 * k], 8); m.rolo("pinguim_b", [(0, .05 * k, .08 * k), (0, .35 * k, .11 * k), (0, .74 * k, .07 * k)], [.17 * k, .24 * k, .12 * k], 7); m.rolo("bico", [(0, .98 * k, .15 * k), (0, .95 * k, .36 * k)], [.06 * k, .01], 5)
    for s in (-1, 1): m.rolo("pinguim", [(s * .22 * k, .72 * k, 0), (s * .38 * k, .30 * k, .03)], [(.05 * k, .11 * k), (.02, .05 * k)], 5); m.caixa("bico", (s * .11 * k, 0, .13 * k), (.13 * k, .05, .22 * k))
    m.onde, m.giro = o
# Plateia em cima do gelo: uns parados, uns dando pulinho.
altos = [(-27.2, -6.5, TAU / 4), (-27.0, 4.6, TAU / 4), (27.1, -3.0, -TAU / 4), (27.2, 6.4, -TAU / 4), (27.0, 13.2, -TAU / 4), (-12.6, 23.0, math.pi), (3.4, 23.1, math.pi), (12.6, 23.0, math.pi)]
for i, (x, z, g_) in enumerate(altos):
    pedra("gelo_claro", (x, -.1, z), (1.9, 1.7), 2.5, 7, .85, .08, "neve2")
    for j in range(3):
        px, pz = x + gira((-.75 + j * .75, 0, 0), g_)[0], z + gira((-.75 + j * .75, 0, 0), g_)[2]
        if j == i % 3 and i % 2: h = m.bloco((px, -9, pz), (.1, .1, .1), balanca=(0, .16, 0), periodo=60 + 12 * i); m.no = "movel%d" % h; pinguim(0, 9 + 2.4, 0, g_, 1.05); m.no = "fixo"
        else: pinguim(px, 2.18, pz, g_ + random.uniform(-.3, .3), (1.0, .8, 1.1)[j])
for i in range(26):
    a = TAU * i / 26 + random.uniform(-.08, .08); d = random.uniform(52, 120); r_ = random.uniform(4, 13); pedra("berg_sol" if i % 3 == 0 else "berg", (math.cos(a) * d, -1.2, math.sin(a) * d), (r_, r_ * .8), random.uniform(5, 19) * d / 100, 6, random.uniform(.25, .6), .3)
# O navio do resgate, longe, com as luzes acesas.
m.onde, m.giro = (-48, 0, 78), .5; m.caixa("longe", (0, -.5, 0), (30, 4.5, 6), topo=(1.06, 1.1)); m.caixa("longe", (-6, 4, 0), (9, 5, 5)); m.cilindro("longe", (-8, 9, 0), 1, 4, 8); [m.caixa("luz", (-9.4 + i * 1.6, 6.6, -2.55), (.8, .7, .1)) for i in range(5)]; m.cilindro("luz_vermelha", (-6, 11, 0), .4, .6, 6); m.onde, m.giro = (0, 0, 0), 0.0

m.ceu = dict(alto=(.24, .19, .42), meio=(.72, .38, .50), baixo=(1.0, .66, .40), nuvem=(1.0, .62, .50), nuvem_sombra=(.62, .34, .52), nublado=.40, estrelas=.35, astro_onde=("v", (-.78, .16, .62)), astro_raio=.13, astro_cor=(1.0, .84, .52), astro_mancha=(1.0, .76, .44), astro_faixas=1.0)
m.ar = dict(ambient_light_color=(.62, .54, .78), ambient_light_energy=.80, fog_enabled="true", fog_mode=1, fog_light_color=(.86, .54, .52), fog_depth_begin=34.0, fog_depth_end=170.0, fog_density=.62, fog_sky_affect=0.0, glow_enabled="true", glow_intensity=.45, glow_bloom=.02, glow_blend_mode=1)
m.sol = dict(rumo=(-34, -52, 0), light_color=(1.0, .78, .58), light_energy=1.15)
m.clima = "neve"
m.grava(limpa=True)
