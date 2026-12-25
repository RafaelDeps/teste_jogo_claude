"""Laje das Pipas: domingo no alto do morro, fim de tarde. Um beco corta as lajes ao meio, e uma pipa gigante leva gente por ele."""
import math, os, random, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from oficina import *

LX, LZ = 24, 20
m = Mapa("laje", "Laje das Pipas", (LX, LZ), [(6.4, 0, -1.4), (15.6, 0, -1.4), (-17.5, 0, 0.6), (-7.0, 0, 11.6), (19.0, 0, -4.0), (11.0, 0, 13.6)], tem_chao=False, queda=-4.5, alto=14.0, semente=17); m.leve = True
# Piso calmo; a cor forte fica nas paredes e nas coisas pequenas.
m.tinta("laje", (.66, .60, .56), (.59, .53, .50), 1); m.tinta("laje2", (.64, .55, .51), (.58, .49, .46), 1); m.tinta("beira", (.93, .84, .66), (.80, .70, .54), 1); m.tinta("rua", (.42, .37, .42), (.36, .32, .37), 6); m.tinta("sombra", (.20, .16, .22))
PAREDES = dict(coral=((.92, .40, .30), (.80, .32, .26)), sol=((.97, .74, .28), (.86, .60, .22)), menta=((.42, .74, .60), (.33, .62, .52)), rosa=((.93, .50, .58), (.80, .40, .50)), lilas=((.60, .46, .70), (.50, .38, .60)), creme=((.94, .85, .70), (.82, .72, .58)), mato=((.38, .58, .34), (.30, .48, .30)))
for n, (a, b) in PAREDES.items(): m.tinta(n, a, b, 1)
m.tinta("tijolo", (.78, .42, .28), (.66, .33, .24), 2); m.tinta("reboco", (.74, .66, .58), (.64, .56, .50), 1); m.tinta("telha", (.80, .40, .26), (.66, .30, .22), 3); m.tinta("zinco", (.70, .70, .68), (.62, .42, .30), 5)
m.tinta("vidro", (.20, .30, .34)); m.tinta("vidro_sol", (1.0, .80, .42), brilho=.45, sem_sombra=True); m.tinta("moldura", (.96, .92, .84)); m.tinta("porta", (.50, .28, .20), (.42, .23, .17), 4); m.tinta("ferro", (.24, .20, .24)); m.tinta("ferrugem", (.62, .34, .22), (.48, .26, .18), 9); m.tinta("cromado", (.82, .82, .80))
m.tinta("madeira", (.70, .48, .30), (.58, .38, .24), 4); m.tinta("bambu", (.90, .74, .42)); m.tinta("tanque", (.95, .56, .18), (.86, .46, .14), 1); m.tinta("tanque2", (.30, .62, .56), (.24, .54, .50), 1); m.tinta("preto", (.13, .10, .14)); m.tinta("cinza", (.40, .36, .42)); m.tinta("branco", (.95, .92, .86)); m.tinta("areia", (.90, .74, .50), (.82, .64, .42), 7); m.tinta("saco", (.80, .74, .66), (.70, .62, .54), 9); m.tinta("feltro", (.20, .54, .36))
m.tinta("agua", (.46, .82, .74), (.62, .92, .84), 7, escala=2.0); m.tinta("lona", (.96, .92, .84), (.90, .36, .30), 10, escala=1.5); m.tinta("caramelo", (.86, .56, .28)); m.tinta("focinho", (.96, .82, .62)); m.tinta("folha", (.34, .60, .30), (.26, .48, .26), 9); m.tinta("fio", (.16, .13, .17)); m.tinta("brasa", (1, .46, .12), brilho=1.7, pisca=2.0, sorteio=.6, sem_sombra=True); m.tinta("lampada", (1, .86, .54), brilho=1.4, sem_sombra=True); m.tinta("luz_som", (1, .30, .52), brilho=1.3, pisca=1.0, sorteio=.2, sem_sombra=True)
CORES = dict(p_verm=(.94, .20, .20), p_amar=(1.0, .80, .14), p_verde=(.16, .68, .38), p_roxo=(.56, .26, .66), p_lar=(1.0, .48, .10), p_rosa=(1.0, .36, .58), p_branco=(.98, .95, .88), p_preto=(.16, .12, .18))
for n, c in CORES.items(): m.tinta(n, c, brilho=.18)
m.tinta("casa_a", (.90, .50, .38), sem_sombra=True); m.tinta("casa_b", (.95, .76, .44), sem_sombra=True); m.tinta("casa_c", (.56, .74, .62), sem_sombra=True); m.tinta("casa_d", (.80, .46, .32), (.68, .36, .26), 2, sem_sombra=True); m.tinta("casa_e", (.92, .82, .68), sem_sombra=True); m.tinta("casa_f", (.88, .56, .60), sem_sombra=True); m.tinta("casa_topo", (.74, .64, .58), sem_sombra=True)
m.tinta("morro", (.40, .56, .36), (.34, .48, .32), 9, sem_sombra=True); m.tinta("longe", (.62, .68, .56), sem_sombra=True); m.tinta("longe2", (.80, .72, .58), sem_sombra=True); m.tinta("torre", (.88, .72, .58), (1.0, .90, .62), 8, escala=1.6, luz_a=(1, .84, .5), luz_b=(1, .74, .42), sem_sombra=True)


# ---- ajudas ------------------------------------------------------------------------------------------
def placa(mat, c, larg, alto, g, sai=.03):
    """Retangulo pintado na parede. `c` e o meio dele; `g` diz para onde a parede olha (0 = +z)."""
    x, y = larg / 2, alto / 2; c = soma(c, gira((0, 0, sai), g)); m.poe(mat, [soma(gira(p, g), c) for p in ((-x, -y, 0), (x, -y, 0), (x, y, 0), (-x, y, 0))], [(0, 1, 2, 3)])
def janela(c, g, larg=1.2, alto=1.1, acesa=False, grade=False):
    m.caixa("moldura", soma(c, (0, -alto / 2 - .08, 0)), (larg + .2, alto + .16, .12), g); placa("vidro_sol" if acesa else "vidro", c, larg, alto, g, .075); m.caixa("moldura", soma(soma(c, gira((0, 0, .08), g)), (0, -alto / 2 - .16, 0)), (larg + .36, .1, .22), g)
    if grade: [m.tubo("ferro", [soma(c, gira((dx, -alto / 2, .12), g)), soma(c, gira((dx, alto / 2, .12), g))], .022) for dx in (-larg / 3, 0, larg / 3)]
def porta(c, g, mat="porta", larg=1.0, alto=2.0):
    m.caixa("moldura", c, (larg + .22, alto + .11, .10), g); placa(mat, soma(c, (0, alto / 2, 0)), larg, alto, g, .065)
def antena(x, y, z, g=0.0, h=1.6):
    m.tubo("ferro", [(x, y, z), (x, y + h, z)], .035); m.tubo("ferro", [soma((x, y + h, z), gira((-.6, 0, 0), g)), soma((x, y + h, z), gira((.6, .12, 0), g))], .025); [m.tubo("ferro", [soma((x, y + h + .1 * d, z), gira((d, 0, -.28), g)), soma((x, y + h + .1 * d, z), gira((d, 0, .28), g))], .018) for d in (-.5, -.2, .1, .4)]
def prato(x, y, z, g):
    """Antena parabolica."""
    m.tubo("ferro", [(x, y, z), (x, y + .9, z)], .06); n = 10; c = (x, y + 1.15, z); f = lambda r, d: [soma(c, gira((math.cos(TAU * i / n) * r, math.sin(TAU * i / n) * r * .85 + d * .6, d), g)) for i in range(n)]
    v = f(.9, .34) + f(.42, .06); m.poe("cromado", v, [(i, (i + 1) % n, (i + 1) % n + n, i + n) for i in range(n)] + [tuple(range(n, 2 * n))]); m.poe("cinza", v, [(i, i + n, (i + 1) % n + n, (i + 1) % n) for i in range(n)] + [tuple(reversed(range(n, 2 * n)))]); m.tubo("ferro", [soma(c, gira((0, -.6, .28), g)), soma(c, gira((0, .3, .72), g))], .025)
def caixa_dagua(x, y, z, d=2.0, h=1.4, mat="tanque", solida=True):
    n = 14; m.cilindro(mat, (x, y, z), d * .43, h * .82, n, r2=d * .5); m.cilindro(mat, (x, y + h * .82, z), d * .53, .1, n); m.cilindro(mat, (x, y + h * .82 + .1, z), d * .5, h * .18 - .1, n, r2=d * .2)
    if solida: m.bloco((x, y, z), (d, h, d), redondo=True)
def vaso(x, y, z, r=.3, h=.9, mat="telha"):
    m.cilindro(mat, (x, y, z), r * .7, r * 1.3, 8, r2=r); [m.poe("folha", [(x, y + r * 1.2, z), (x + math.cos(a + .35) * r * 1.1, y + h * .8, z + math.sin(a + .35) * r * 1.1), (x + math.cos(a) * r * 1.7, y + h, z + math.sin(a) * r * 1.7), (x + math.cos(a - .35) * r * 1.1, y + h * .8, z + math.sin(a - .35) * r * 1.1)], [(0, 1, 2, 3), (3, 2, 1, 0)]) for a in (TAU * i / 6 for i in range(6))]
def fio(a, b, cai=.6, n=7, r=.022, mat="fio"): m.tubo(mat, [soma(tuple(p + (q - p) * i / n for p, q in zip(a, b)), (0, -cai * 4 * (i / n) * (1 - i / n), 0)) for i in range(n + 1)], r)
def so_desenho(balanca, periodo, gira_=0.0):
    """Bloco escondido embaixo da laje, so para mexer um desenho. Nunca embaixo do beco: quem cai o tomaria por chao."""
    return "movel%d" % m.bloco((EX, -14, 0), (.1, .1, .1), balanca=balanca, periodo=periodo)
EX = 10.0


# ---- as lajes e o beco ---------------------------------------------------------------------------------
BX0, BX1, RZ0, RZ1, RX, RUA = -2.2, 1.6, 6.0, 9.4, 13.0, -5.6
def piso(x0, x1, z0, z1, mat="laje"): m.bloco(((x0 + x1) / 2, -4.0, (z0 + z1) / 2), (x1 - x0, 4.0, z1 - z0)); m.caixa(mat, ((x0 + x1) / 2, -.32, (z0 + z1) / 2), (x1 - x0, .32, z1 - z0))
piso(-LX - .5, BX0, -LZ - .5, LZ + .5); piso(BX1, LX + .5, -LZ - .5, RZ0, "laje2"); piso(RX, LX + .5, RZ0, RZ1, "laje2"); piso(BX1, LX + .5, RZ1, LZ + .5)
m.caixa("rua", (0, RUA - .3, 0), (30, .3, 90)); m.caixa("rua", (8, RUA - .29, 7.7), (12, .3, 4))
# Beirada pintada: diz de longe onde o chao acaba.
for c, t in (((BX0 - .1, 0, 0), (.2, .015, 41)), ((BX1 + .1, 0, -7.25), (.2, .015, 26.5)), ((BX1 + .1, 0, 14.95), (.2, .015, 11.1)), ((7.3, 0, RZ0 - .1), (11.4, .015, .2)), ((7.3, 0, RZ1 + .1), (11.4, .015, .2)), ((RX + .1, 0, 7.7), (.2, .015, 3.4))): m.caixa("beira", c, t)
# Fachadas do beco, vistas de cima e por quem cai.
def fachada(ax, az, bx, bz, g, cores):
    """Casas em fila entre dois pontos, olhando para o rumo g."""
    n = len(cores)
    for i, mat in enumerate(cores):
        a, b = i / n, (i + 1) / n; cx, cz = ax + (bx - ax) * (a + b) / 2, az + (bz - az) * (a + b) / 2; comp = math.dist((ax, az), (bx, bz)) / n; m.caixa(mat, soma((cx, RUA, cz), gira((0, 0, -.12), g)), (comp, -RUA - .32, .24), g)
        p = lambda d, y: soma((cx, y, cz), gira((d, 0, 0), g)); janela(p(-comp * .22, -1.9), g, acesa=i % 3 == 1, grade=i % 2 == 0); porta(p(comp * .2, RUA), g, "porta" if i % 2 else "ferrugem")
        if comp > 4: janela(p(comp * .24, -1.9), g, 1.0, .9)
        if i % 2: m.caixa("zinco", soma(p(comp * .2, -3.2), gira((0, 0, .5), g)), (1.7, .06, 1.0), g)
fachada(BX0, -LZ - .5, BX0, LZ + .5, TAU / 4, ["coral", "creme", "menta", "tijolo", "sol", "rosa"]); fachada(BX1, RZ0, BX1, -LZ - .5, -TAU / 4, ["lilas", "sol", "tijolo", "creme"]); fachada(BX1, LZ + .5, BX1, RZ1, -TAU / 4, ["menta", "coral"]); fachada(BX1, RZ0, RX, RZ0, 0, ["rosa", "reboco"]); fachada(RX, RZ1, BX1, RZ1, math.pi, ["sol", "tijolo"]); fachada(RX, RZ1, RX, RZ0, -TAU / 4, ["menta"])
for x, z in ((-1.2, -3), (.6, 4.5), (-1.3, 11), (5, 8.6), (10, 6.8)): vaso(x, RUA, z, .34, 1.1, random.choice(("coral", "sol", "branco")))
# Passagens fixas: tabuas la atras, o puxadinho na frente e outra tabua no ramo.
m.bloco((-.3, -.1, -14), (5.2, .2, 1.8)); [m.caixa("madeira", (-.3 + .1 * (i % 2), -.1 + .01 * i, -14.6 + i * .6), (5.2, .19, .56), .012 * (i - 1)) for i in range(3)]; [m.caixa("ferrugem", (x, -.22, -14), (.14, .12, 1.9)) for x in (-1.6, 1.0)]
m.solido("laje", (-.3, -.36, 14.5), (4.0, .36, 3.0)); [m.caixa("beira", (-.3, 0, 14.5 + s * 1.4), (3.8, .015, .2)) for s in (-1, 1)]; [m.tubo("ferrugem", [(x, -.2, 16.0), (x, -.16, 16.5 + .2 * (i % 2)), (x, .1, 16.6)], .03) for i, x in enumerate((-1.7, -.9, -.1, .7))]
m.bloco((8.0, -.1, 7.7), (1.6, .2, 4.8)); [m.caixa("madeira", (7.5 + i * .52, -.1 + .01 * i, 7.7), (.5, .19, 4.8), .01 * (1 - i)) for i in range(3)]
# Puxadinho na boca do ramo: o beco nunca fica mais largo que um pulo.
m.bloco((2.35, -.36, 7.7), (1.5, .36, 3.5)); m.caixa("laje", (2.35, -.36, 7.7), (1.5, .36, 3.4)); [m.caixa("beira", (x, 0, 7.7), (.2, .015, 3.4)) for x in (1.7, 3.0)]
# Remendos, manchas de tinta e juntas do piso.
def mancha(mat, x, z, r, k=.7, n=9):
    v = [(x + math.cos(TAU * i / n) * r * random.uniform(.75, 1.1), .008, z + math.sin(TAU * i / n) * r * k * random.uniform(.75, 1.1)) for i in range(n)]; m.poe(mat, v, [tuple(reversed(range(n)))])
for mat, x, z, r in (("laje2", -8, -2.6, 2.3), ("laje2", -13, 11, 1.7), ("laje2", -5.4, 4.8, 1.5), ("laje", 9, -6, 2.0), ("laje", 13.5, 2.6, 1.8), ("laje2", 5.6, 12.4, 1.5), ("coral", -10.6, 5.2, .5), ("sol", -9.9, 5.8, .34), ("menta", 5.0, 2.2, .55), ("branco", 17.0, 1.2, .4)): mancha(mat, x, z, r)
# Campinho riscado a giz no quintal.
for i in range(14): a, b = TAU * i / 14, TAU * (i + .72) / 14; m.poe("branco", [(11 + math.cos(q) * r, .012, -1.4 + math.sin(q) * r) for q, r in ((a, 2.5), (b, 2.5), (b, 2.38), (a, 2.38))], [(3, 2, 1, 0), (0, 1, 2, 3)])
[m.caixa("branco", (11, .006, z), (.1, .008, 1.0)) for z in [-8 + i * 1.6 for i in range(8)]]

# ---- casa da esquerda ---------------------------------------------------------------------------------------
H = 2.4
def casa(mat, x0, x1, z0, z1, y, h, topo="laje"):
    c, t = ((x0 + x1) / 2, y, (z0 + z1) / 2), (x1 - x0, h, z1 - z0); m.bloco(c, t); m.caixa(mat, c, (t[0], h - .16, t[2])); m.caixa(topo, soma(c, (0, h - .16, 0)), (t[0], .16, t[2]))
casa("coral", -LX - .5, -12, -LZ - .5, -8, 0, H); casa("tijolo", -LX - .5, -18.5, -LZ - .5, -15, H, 2.0)
m.caixa("branco", (-18.25, 0, -7.985), (12.5, .55, .03)); m.caixa("branco", (-11.985, 0, -14.25), (.03, .55, 12.5))
# Escada: por baixo e uma rampa so.
EX0, EX1 = -21.6, -14.6; m.bloco(((EX0 + EX1) / 2, 0, -7.1), (EX1 - EX0, .02, 1.8), rampa=H); n = 11
for i in range(n): h = H * (i + .6) / n; m.caixa("reboco" if i % 2 else "laje", (EX0 + (i + .5) * (EX1 - EX0) / n, 0, -7.1), ((EX1 - EX0) / n, h, 1.8))
m.tubo("ferrugem", [(EX0 + .3, 1.0, -6.28), (EX1 - .2, H + .95, -6.28)], .045); [m.tubo("ferrugem", [(EX0 + .3 + (EX1 - EX0 - .5) * i / 5, H * i / 5, -6.28), (EX0 + .3 + (EX1 - EX0 - .5) * i / 5, 1.0 + (H - .05) * i / 5, -6.28)], .035) for i in range(6)]
porta((-13.2, 0, -8), 0, "menta"); janela((-12, 1.35, -10.2), TAU / 4, acesa=True); janela((-12, 1.35, -17.6), TAU / 4, grade=True); m.texto("branco", "SEM CEROL", (-11.95, 1.4, -13.9), .62, TAU / 4, fundo=.03)
porta((-20.2, H, -15), 0, "sol"); janela((-22.6, H + 1.15, -15), 0, 1.4, .9); janela((-18.5, H + 1.15, -17.4), TAU / 4, 1.1, .9, acesa=True); caixa_dagua(-21.6, H + 2.0, -17.7, 2.4, 1.6); antena(-19.2, H + 2.0, -19.6, .5, 1.9); prato(-19.4, H + 2.0, -16.0, 2.2)
[vaso(x, H, -8.5, .26, .75, c) for x, c in ((-13.0, "sol"), (-12.6, "menta"), (-23.8, "coral"))]; m.solido("tijolo", (-16.2, H, -19.6), (2.6, .9, 1.4))
[m.tubo("ferrugem", [(x, H + 1.9, z), (x + .06, H + 2.9 + .2 * ((i * 7) % 3), z)], .03) for i, (x, z) in enumerate(((-18.7, -15.2), (-18.7, -15.6), (-19.1, -15.2), (-24.2, -15.2)))]

# ---- casa da direita --------------------------------------------------------------------------------------------
casa("sol", 12, LX + .5, -LZ - .5, -9, 0, H, "laje2"); casa("menta", 17.5, LX + .5, -LZ - .5, -14, H, 1.9, "laje2")
m.caixa("lilas", (18.25, 0, -8.985), (12.5, .55, .03)); m.caixa("lilas", (11.985, 0, -14.75), (.03, .55, 11.5))
janela((22.6, 1.35, -9), 0, 1.4, 1.1, grade=True); porta((13.3, 0, -9), 0, "coral"); janela((12, 1.35, -17.8), -TAU / 4, acesa=True); janela((19.4, H + 1.0, -14), 0, 1.4, .9, acesa=True); porta((22.2, H, -14), 0, "rosa", 1.0, 1.7); prato(23.0, H + 1.9, -19.2, .4); caixa_dagua(19.8, H + 1.9, -17.9, 2.0, 1.35, "tanque2"); antena(18.2, H + 1.9, -14.8, -.4)
m.caixa("zinco", (22.2, H + 1.72, -13.4), (2.2, .07, 1.2))
# Mural na parede: duas pipas pintadas.
for (x, y, s, a), (c1, c2) in zip(((16.4, 1.45, .92, .3), (18.9, 1.15, .72, -.35)), (("p_verm", "p_amar"), ("p_roxo", "p_branco"))):
    g = lambda px, py: (x + (px * math.cos(a) - py * math.sin(a)) * s, y + (px * math.sin(a) + py * math.cos(a)) * s, -8.96); t, e, b, d = g(0, 1), g(-.72, .22), g(0, -1), g(.72, .22); m.poe(c1, [t, e, b], [(0, 1, 2)]); m.poe(c2, [t, b, d], [(0, 1, 2)])
    for i in range(5): q = g((-1) ** i * .1, -1.12 - i * .16); m.poe((c1, c2)[i % 2], [q, soma(q, (.16, -.05, 0)), soma(q, (.1, .1, 0))], [(0, 1, 2)])
m.solido("madeira", (11.1, 0, -10.4), (1.5, 1.2, 1.5)); m.solido("madeira", (11.0, 0, -17.0), (1.6, 1.1, 1.6), .0)
# Varal no telhado, so de desenho.
def varal(a, b, pecas):
    fio(a, b, .18, 8, .018); n = len(pecas)
    for i, (mat, larg, alto) in enumerate(pecas):
        t = (i + .7) / (n + .4); c = soma(tuple(p + (q - p) * t for p, q in zip(a, b)), (0, -.72 * t * (1 - t), 0)); d = unit(menos(b, a)); v = [soma(c, vezes(d, -larg / 2)), soma(c, vezes(d, larg / 2)), soma(soma(c, vezes(d, larg / 2)), (.06, -alto, .05)), soma(soma(c, vezes(d, -larg / 2)), (-.04, -alto, .03))]; m.poe(mat, v, [(0, 1, 2, 3), (3, 2, 1, 0)])
for x, z in ((13.0, -19.4), (17.0, -19.4)): m.solido("ferrugem", (x, H, z), (.14, 2.1, .14))
varal((13.0, H + 2.0, -19.4), (17.0, H + 2.0, -19.4), [("p_verm", .8, .9), ("p_branco", 1.0, 1.2), ("p_amar", .7, .8), ("menta", .9, .6)])

# ---- as duas caronas -----------------------------------------------------------------------------------------------
b = m.bloco((-.3, -.2, 0), (3.2, .5, 4.2), balanca=(0, 0, 8.0), periodo=780); m.no = "movel%d" % b
x, z, q = 1.6, 2.1, .55; borda = [(-x + q, -z), (x - q, -z), (x, -z + q), (x, z - q), (x - q, z), (-x + q, z), (-x, z - q), (-x, -z + q)]
def folha(mat, pts, y): m.poe(mat, [(px, y, pz) for px, pz in pts], [tuple(reversed(range(len(pts)))), ]); m.poe("p_preto", [(px, y - .06, pz) for px, pz in pts], [tuple(range(len(pts)))])
folha("p_verm", [(-x + q, -z), (x - q, -z), (x, -z + q), (0, 0), (-x, -z + q)], .46); folha("p_amar", [(x, -z + q), (x, z - q), (0, 0)], .46); folha("p_amar", [(-x, z - q), (-x, -z + q), (0, 0)], .46); folha("p_roxo", [(-x, z - q), (0, 0), (x, z - q), (x - q, z), (-x + q, z)], .46)
m.poe("p_branco", [(math.cos(TAU * i / 16 - TAU / 4) * (.92 if i % 2 == 0 else .42), .475, math.sin(TAU * i / 16 - TAU / 4) * (.92 if i % 2 == 0 else .42)) for i in range(16)] + [(0, .475, 0)], [((i + 1) % 16, i, 16) for i in range(16)])
m.tubo("bambu", [(px, .46, pz) for px, pz in borda], .06, 5, True); m.tubo("bambu", [(0, .40, -z), (0, .40, z)], .07); m.tubo("bambu", [(-x, .38, 0), (x, .38, 0)], .07)
for i in range(9):
    zz = z + .3 + i * .62; k = .05 * math.sin(i * 1.1); m.poe(("p_amar", "p_verm", "p_roxo", "p_verde")[i % 4], [(-.55 + k * 4, .2 - i * .05, zz), (k * 4, .28 - i * .05, zz + .1), (.55 + k * 4, .2 - i * .05, zz), (k * 4, .16 - i * .05, zz + .46)], [(0, 1, 2, 3), (3, 2, 1, 0)])
m.no = "fixo"
b = m.bloco((0, 2.1, -12), (3.6, .3, 3.0), balanca=(10.1, 0, 0), periodo=900); m.no = "movel%d" % b
[m.caixa("madeira", (-1.35 + i * .9, .06, 0), (.86, .24, 3.0)) for i in range(4)]; [m.caixa("tanque", (0, 0, s * 1.38), (3.6, .2, .16)) for s in (-1, 1)]; [m.tubo("fio", [(sx * 1.7, .28, sz * 1.42), (sx * .12, 3.9, 0)], .03) for sx in (-1, 1) for sz in (-1, 1)]; m.caixa("tanque", (0, 3.86, 0), (.7, .3, .2)); m.cilindro("ferro", (0, 4.12, 0), .2, .12, 8)
m.no = "fixo"
for s in (-1, 1): m.solido("ferrugem", (s * 13.4, H, -12), (.3, 4.2, .3)); m.tubo("ferrugem", [(s * 13.4, H + 3.6, -12), (s * 16.4, H, -12)], .06); m.caixa("tanque", (s * 13.4, H + 4.0, -12), (.6, .4, .5))
m.tubo("ferro", [(-13.4, 6.3, -12), (13.4, 6.3, -12)], .035)

# ---- churrasco ---------------------------------------------------------------------------------------------------------
PX, PZ = -18.6, 6.4; m.bloco((PX, 0, PZ), (5.0, .42, 5.0), redondo=True); m.cilindro("p_rosa", (PX, 0, PZ), 2.5, .2, 20); m.cilindro("p_branco", (PX, .2, PZ), 2.5, .16, 20); m.cilindro("agua", (PX, .30, PZ), 2.36, .06, 20)
m.tubo("p_rosa", [(PX + math.cos(TAU * i / 20) * 2.42, .36, PZ + math.sin(TAU * i / 20) * 2.42) for i in range(20)], .09, 5, True); m.tubo("p_amar", [(PX + .9 + math.cos(TAU * i / 12) * .42, .44, PZ - .6 + math.sin(TAU * i / 12) * .42) for i in range(12)], .14, 6, True)
TX, TZ = -19.2, 15.2; m.bloco((TX, 2.5, TZ), (7.4, .12, 6.4)); [m.solido("ferrugem", (TX + sx * 3.5, 0, TZ + sz * 3.0), (.16, 2.5, .16)) for sx in (-1, 1) for sz in (-1, 1)]; m.caixa("lona", (TX, 2.5, TZ), (7.4, .12, 6.4))
for i in range(13): xx = TX - 3.7 + (i + .5) * 7.4 / 13; m.poe(("p_verm", "p_branco")[i % 2], [(xx - .28, 2.5, TZ - 3.21), (xx + .28, 2.5, TZ - 3.21), (xx, 2.12, TZ - 3.21)], [(0, 1, 2), (2, 1, 0)])
def cadeira(x, z, g, mat):
    f = lambda p: soma((x, 0, z), gira(p, g)); m.caixa(mat, f((0, .4, 0)), (.55, .07, .55), g); m.caixa(mat, f((0, .45, -.25)), (.55, .5, .06), g, topo=(.85, 1)); [m.tubo(mat, [f((sx * .24, 0, sz * .24)), f((sx * .22, .42, sz * .2))], .032) for sx in (-1, 1) for sz in (-1, 1)]; m.bloco((x, 0, z), (.5, .45, .5), g)
m.solido("branco", (-20.6, .7, 14.6), (1.2, .08, 2.6)); m.caixa("branco", (-20.6, 0, 14.6), (.3, .7, 1.6)); m.bloco((-20.6, 0, 14.6), (1.1, .7, 2.5)); [m.cilindro(c, (-20.6 + dx, .78, 14.6 + dz), .07, .24, 6) for dx, dz, c in ((.2, -.7, "p_verde"), (-.2, .3, "p_lar"), (.1, .8, "p_verde"))]; m.cilindro("cromado", (-20.6, .78, 14.4), .3, .06, 10)
cadeira(-18.9, 13.8, -1.9, "p_amar"); cadeira(-18.8, 15.4, -1.2, "p_branco"); cadeira(-22.4, 14.6, 1.6, "p_verm")
m.solido("tijolo", (-23.4, 0, 18.4), (1.9, .95, 1.6)); m.caixa("preto", (-23.4, .95, 18.4), (1.6, .03, 1.2)); m.caixa("brasa", (-23.4, .97, 18.4), (1.3, .05, .9)); [m.tubo("cromado", [(-24.2, 1.12, 18.1 + i * .2), (-22.5, 1.12, 18.1 + i * .2)], .018) for i in range(4)]; [m.caixa("p_lar" if i % 2 else "ferrugem", (-23.8 + i * .42, 1.12, 18.4 + .1 * (i % 2)), (.3, .1, .5)) for i in range(3)]; m.caixa("tijolo", (-24.15, .95, 18.4), (.5, 1.7, 1.2), topo=(.7, .6)); m.luz((-23.0, 1.7, 18.2), (1, .56, .24), 1.8, 6)
m.solido("branco", (-16.4, 0, 19.2), (2.0, .95, 1.1)); m.caixa("cromado", (-16.4, .95, 19.2), (2.02, .06, 1.12)); m.texto("p_verm", "GELADINHO", (-16.4, .52, 18.62), .30, math.pi, fundo=.02); m.cilindro("p_verde", (-14.6, 0, 19.4), .26, .7, 8); m.bloco((-14.6, 0, 19.4), (.55, .7, .55), redondo=True)
for z in (-4.6, 3.0): m.solido("ferrugem", (-23.6, 0, z), (.14, 2.3, .14))
varal((-23.6, 2.2, -4.6), (-23.6, 2.2, 3.0), [("p_branco", 1.4, 1.3), ("p_verm", .8, .8), ("p_roxo", .7, 1.0), ("p_amar", 1.3, 1.2), ("rosa", .7, .7), ("menta", .9, 1.1)])
# Sofa velho e o cachorro caramelo, dono da laje.
SX, SZ = -7.6, 19.1; m.solido("rosa", (SX, 0, SZ), (2.8, .5, 1.1)); m.solido("rosa", (SX, .5, SZ + .4), (2.8, .6, .32)); [m.solido("rosa", (SX + s * 1.25, .5, SZ - .05), (.3, .28, 1.0)) for s in (-1, 1)]
def cachorro(x, y, z, g):
    m.onde, m.giro = (x, y, z), g; m.rolo("caramelo", [(0, .16, -.34), (0, .28, -.2), (0, .44, .06), (0, .62, .16)], [.17, .23, .19, .13], 7); m.rolo("caramelo", [(0, .66, .10), (0, .72, .24), (0, .69, .36)], [.13, .15, .10], 7); m.rolo("focinho", [(0, .66, .32), (0, .64, .5)], [.075, .055], 6); m.caixa("preto", (0, .65, .49), (.06, .05, .05))
    [m.poe("caramelo", [(s * .06, .82, .18), (s * .17, .78, .18), (s * .19, .62, .22)], [(0, 1, 2), (2, 1, 0)]) for s in (-1, 1)]; [m.caixa("preto", (s * .075, .74, .36), (.03, .04, .03)) for s in (-1, 1)]; [m.tubo("caramelo", [(s * .09, .42, .16), (s * .10, .02, .24)], .05) for s in (-1, 1)]; [m.caixa("focinho", (s * .10, 0, .27), (.09, .05, .14)) for s in (-1, 1)]; m.tubo("caramelo", [(0, .1, -.42), (.12, .16, -.6), (.2, .34, -.66)], .04); m.tubo("p_verm", [(math.cos(TAU * i / 8) * .13, .6, .14 + math.sin(TAU * i / 8) * .12) for i in range(8)], .025, 4, True); m.onde, m.giro = (0, 0, 0), 0.0
cachorro(SX - .5, .5, SZ - .1, math.pi + .3)
m.solido("tijolo", (-11.8, 0, 17.6), (1.7, .8, 1.1), .3); m.solido("saco", (-4.2, 0, -18.6), (1.8, .6, 1.2), .1); m.solido("saco", (-4.3, .6, -18.7), (1.2, .4, 1.0), -.2); m.solido("tanque2", (-10.4, 0, -19.2), (1.8, 1.1, 1.8))
m.solido("creme", (-9.6, 0, -.4), (2.4, .8, .7), .0); [vaso(-10.4 + i * .8, .72, -.4, .24, .7 + .1 * (i % 2)) for i in range(3)]

# Pombal: madeira, tela e telhado de zinco. Bom de se esconder atras.
QX, QZ = -11.4, 10.2; m.bloco((QX, 0, QZ), (2.4, 2.3, 1.8), .2); m.onde, m.giro = (QX, 0, QZ), .2; m.caixa("madeira", (0, 0, 0), (2.4, .5, 1.8)); m.caixa("madeira", (0, .5, -.6), (2.4, 1.7, .6)); [m.caixa("bambu", (sx * 1.14, .5, .8), (.12, 1.7, .12)) for sx in (-1, 0, 1)]; m.caixa("sombra", (0, .5, 0), (2.3, 1.62, 1.5))
for i in range(3): m.caixa("madeira", (0, .95 + i * .48, .82), (2.3, .07, .1))
m.caixa("zinco", (0, 2.2, .06), (2.7, .1, 2.2)); [m.caixa("p_branco", (-.7 + i * .55, 1.02 + .48 * (i % 2), .84), (.16, .2, .3), i, topo=(.6, .5)) for i in range(4)]; m.onde, m.giro = (0, 0, 0), 0.0
m.solido("saco", (-5.4, 0, 5.4), (1.5, .55, 1.1), .4); m.solido("tijolo", (-6.6, 0, -3.8), (1.6, 1.0, 1.0), .15); m.solido("tijolo", (-6.4, 1.0, -3.8), (.9, .4, .8), -.1)

# ---- quintal --------------------------------------------------------------------------------------------------------------------
m.solido("madeira", (20.9, .62, 1.6), (1.7, .28, 3.0)); m.caixa("feltro", (20.9, .90, 1.6), (1.4, .012, 2.7)); m.bloco((20.9, 0, 1.6), (1.5, .62, 2.8)); [m.caixa("porta", (20.9 + sx * .62, 0, 1.6 + sz * 1.2), (.2, .62, .2)) for sx in (-1, 1) for sz in (-1, 1)]; [m.cilindro(c, (20.9 + dx, .91, 1.6 + dz), .045, .08, 6) for dx, dz, c in ((.1, .2, "p_verm"), (-.3, .6, "p_amar"), (.3, -.5, "p_branco"), (0, -.9, "p_roxo"), (-.4, -.2, "p_verde"))]; m.tubo("bambu", [(20.3, .93, .6), (21.5, .95, 1.5)], .02)
def muro_em_obra(x0, x1, z, alturas):
    k = (x1 - x0) / len(alturas); m.bloco(((x0 + x1) / 2, 0, z), (x1 - x0, max(alturas) - .1, .34)); [m.caixa("tijolo", (x0 + (i + .5) * k, 0, z), (k, h, .34)) for i, h in enumerate(alturas)]
muro_em_obra(19.6, LX + .5, -5.4, [1.0, 1.24, 1.24, 1.48, 1.48]); [m.solido("reboco", (x, 0, -5.4), (.36, 1.9, .36)) for x in (19.6, )]; [m.tubo("ferrugem", [(19.6 + dx, 1.9, -5.4 + dz), (19.6 + dx * 1.4, 2.6 + dx, -5.4 + dz)], .028) for dx in (-.1, .1) for dz in (-.1, .1)]
m.solido("tijolo", (22.6, 0, -7.4), (1.5, .8, 1.0), .1); n = 10; v = [(16.9 + math.cos(TAU * i / n) * r * random.uniform(.9, 1.1), y, -8.2 + math.sin(TAU * i / n) * r * .55) for r, y in ((1.3, .01), (.7, .32), (.2, .5)) for i in range(n)]; m.poe("areia", v, [(j * n + i, j * n + i + n, j * n + (i + 1) % n + n, j * n + (i + 1) % n) for j in (0, 1) for i in range(n)] + [tuple(reversed(range(2 * n, 3 * n)))])
m.solido("reboco", (3.4, 0, -19.0), (2.4, .9, 1.6)); caixa_dagua(5.5, 0, -19.0, 1.9, 1.25, "tanque2")
[m.tubo("preto", [(23.4 + math.cos(TAU * i / 10) * .42, .13 + k * .24, 4.9 + math.sin(TAU * i / 10) * .42) for i in range(10)], .14, 6, True) for k in range(4)]; m.bloco((23.4, 0, 4.9), (1.1, .98, 1.1), redondo=True)

# ---- som, pista e bar -------------------------------------------------------------------------------------------------------------
for i in range(9):
    for j in range(6):
        if (i + j) % 2: m.poe("coral" if (i * j) % 5 == 1 else "beira", [(12.2 + (i + a) * 1.08, .010, 11.4 + (j + b_) * 1.2) for a, b_ in ((0, 0), (0, 1), (1, 1), (1, 0))], [(0, 1, 2, 3)])
SZ0 = 10.9; m.bloco((23.35, 0, SZ0 + 3.7), (2.3, 2.8, 7.4))
for i in range(4):
    zc = SZ0 + .925 + i * 1.85
    for j in range(2): m.caixa(("preto", "cinza")[(i + j) % 2], (23.35, j * 1.4, zc), (2.3, 1.4, 1.85)); m.caixa(("p_roxo", "p_lar")[(i + j) % 2], (22.21, j * 1.4 + .06, zc), (.05, 1.28, 1.73))
for j in range(2):
    # Os cones batem para fora no compasso.
    m.no = so_desenho((.07, 0, 0), 60 + 30 * j)
    for i in range(4):
        zc, yc = SZ0 + .925 + i * 1.85, 14 + j * 1.4 + (.62 if (i + j) % 2 else .70)
        for r, xx, mat in ((.52 if (i + j) % 2 else .60, 22.14, "preto"), (.40 if (i + j) % 2 else .46, 22.09, "cinza"), (.17, 22.03, "p_amar")): n = 12; m.poe(mat, [(xx - EX, yc + math.sin(TAU * k / n) * r, zc + math.cos(TAU * k / n) * r) for k in range(n)] + [(xx - .05 - EX, yc, zc)], [(k, (k + 1) % n, n) for k in range(n)])
    m.no = "fixo"
[m.cilindro("p_amar", (22.12, 1.4 * j + 1.16, SZ0 + .925 + i * 1.85 + .55), .1, .02, 6) for i in range(4) for j in range(2)]; m.caixa("luz_som", (22.3, 2.8, SZ0 + 3.7), (.2, .14, 7.2)); m.caixa("p_roxo", (22.5, 3.0, SZ0 + 3.7), (.12, 1.0, 5.6)); m.texto("p_amar", "TREME-LAJE", (22.38, 3.5, SZ0 + 3.7), .74, -TAU / 4, fundo=.06); [m.tubo("ferro", [(22.6, 2.8, SZ0 + 3.7 + s * 2.6), (22.4, 3.3, SZ0 + 3.7 + s * 2.6)], .05) for s in (-1, 1)]
m.solido("mato", (6.6, 0, 18.9), (5.4, 2.5, 3.2)); m.caixa("sombra", (6.6, 1.0, 17.28), (3.8, 1.1, .1)); m.caixa("madeira", (6.6, .92, 17.0), (4.2, .1, .7)); m.bloco((6.6, 0, 17.0), (4.2, 1.02, .7)); m.caixa("creme", (6.6, 0, 17.05), (4.0, .92, .5)); m.caixa("lona", (6.6, 2.3, 16.6), (5.4, .1, 1.5)); m.texto("p_amar", "BAR DA LADEIRA", (6.6, 2.95, 17.4), .62, math.pi, fundo=.12); m.caixa("coral", (6.6, 2.5, 17.5), (5.4, .9, .16)); [m.cilindro(c, (4.9 + i * .5, 1.35, 17.3), .08, .4, 6) for i, c in enumerate(("p_verde", "p_lar", "p_verm", "p_verde", "p_amar", "p_lar", "p_verde"))]
[(m.bloco((x, 0, 15.0), (.5, .6, .5), redondo=True), m.cilindro(c, (x, 0, 15.0), .27, .54, 8, r2=.19), m.cilindro(c, (x, .54, 15.0), .23, .06, 8)) for i, (x, c) in enumerate(((5.2, "p_verm"), (8.2, "p_amar")))]
# Cordao de lampadas em volta da pista.
POS = [(12.0, 19.6), (12.6, 10.4), (23.9, 10.3), (23.9, 19.6)]
for x, z in POS[:2]: m.solido("bambu", (x, 0, z), (.16, 4.2, .16))
tops = [(12.0, 4.1, 19.6), (12.6, 4.1, 10.4), (23.9, 4.4, 10.3), (23.9, 4.4, 19.6)]
for a, b_ in ((0, 1), (1, 2), (0, 3), (1, 3), (0, 2)):
    A, B = tops[a], tops[b_]; fio(A, B, .7, 8, .02); [m.cilindro("lampada", soma(tuple(p + (q - p) * t for p, q in zip(A, B)), (0, -2.8 * t * (1 - t) - .16, 0)), .06, .14, 5) for t in (i / 9 for i in range(1, 9))]
m.luz((17.4, 3.6, 14.6), (1, .74, .44), 1.6, 9)

# ---- postes e gambiarra ----------------------------------------------------------------------------------------------------------------
m.solido("reboco", (3.2, 0, -16.8), (.4, 8.2, .4)); m.caixa("madeira", (3.2, 7.5, -16.8), (2.4, .16, .16), .4); m.cilindro("cinza", (3.7, 6.0, -16.8), .3, .9, 8); topo = (3.2, 7.6, -16.8)
for i, d in enumerate(((-12.2, 5.6, -8.4), (12.4, 5.2, -9.4), (-30, 9.5, -22), (4, 9.5, -40), (30, 4.0, -26), (-18.7, 4.7, -15.3), (17.7, 4.5, -14.3), (-28, 8, 6))): fio(soma(topo, (.2 * (i % 3 - 1), -.12 * (i % 3), 0)), d, .9 + .2 * (i % 3), 6, .024)
m.tubo("fio", [soma(topo, (math.cos(TAU * i / 9) * .34, -.7 + .06 * (i % 2), math.sin(TAU * i / 9) * .34)) for i in range(9)], .05, 4, True)
# Tenis pendurado no fio.
[m.caixa("p_branco", (-4.6 + dx, 5.35 + dy, -13.35), (.14, .12, .32), .5) for dx, dy in ((0, 0), (.2, -.14))]; m.tubo("p_branco", [(-4.6, 5.45, -13.3), (-4.5, 6.05, -13.3), (-4.4, 5.35, -13.3)], .015)

# ---- borda do lugar --------------------------------------------------------------------------------------------------------------------------
m.cerca(lambda c, comp, g: None)
def mureta(a, b, fixo, em_x, fora):
    """Parede baixa de quintal, cada pedaco de um jeito."""
    n = max(1, round((b - a) / 4.6)); k = (b - a) / n
    for i in range(n):
        c = a + (i + .5) * k; mat = mureta.fila[mureta.i % len(mureta.fila)]; mureta.i += 1; h = 1.1 + .12 * (mureta.i % 3); p = (c, 0, fixo + fora * .2) if em_x else (fixo + fora * .2, 0, c); t = (k, h, .3) if em_x else (.3, h, k); m.caixa(mat, p, t); m.caixa("laje", soma(p, (0, h, 0)), (t[0] + (0 if em_x else .14), .08, t[2] + (.14 if em_x else 0)))
        if mureta.i % 3 == 0:
            for j in range(5): q = -k / 2 + (j + .5) * k / 5; m.caixa("sombra", soma(p, (q, .45, -fora * .16) if em_x else (-fora * .16, .45, q)), (.34, .34, .04) if em_x else (.04, .34, .34))
mureta.i, mureta.fila = 0, ["creme", "tijolo", "rosa", "reboco", "menta", "tijolo", "lilas", "sol"]
mureta(BX1, 12, -LZ, True, -1); mureta(-12, BX0, -LZ, True, -1); mureta(-LX, BX0, LZ, True, 1); mureta(BX1, LX, LZ, True, 1); mureta(-8, LZ, -LX, False, -1); mureta(-9, LZ, LX, False, 1)
for s in (-1, 1): [m.tubo("ferrugem", [(BX0, y, s * (LZ + .15)), (BX1, y, s * (LZ + .15))], .05) for y in (.35, .7, 1.05)]

# ---- o morro e a cidade -------------------------------------------------------------------------------------------------------------------------
def altura(x, z):
    d = max(abs(x) - LX, abs(z) - LZ, 0); k = (-.80 * x - .60 * z) / (math.hypot(x, z) or 1); k = max(0, min(1, k * .8 + .42)); k = k * k * (3 - 2 * k); return (-9.5 - .05 * d) * (1 - k) + (-3.6 + .40 * d) * k
CASAS = ["casa_a", "casa_b", "casa_c", "casa_d", "casa_e", "casa_d", "casa_f", "casa_d"]
def casinha(x, z, g):
    w, d, h = random.uniform(4.4, 6.6), random.uniform(4.4, 6.2), random.choice((3.0, 3.2, 5.6, 5.8)); y = altura(x, z); mat = random.choice(CASAS); perto = max(abs(x) - LX, abs(z) - LZ) < 16
    m.caixa(mat, (x, y - 4, z), (w, h + 4, d), g); m.caixa("casa_topo", (x, y + h, z), (w + .3, .22, d + .3), g)
    if h > 5: m.caixa("casa_topo", (x, y + h / 2, z), (w + .14, .16, d + .14), g)
    for lado, larg, fundo in ((0, w, d), (TAU / 4, d, w), (math.pi, w, d), (-TAU / 4, d, w)):
        # So as paredes que olham para a luta.
        nx, _, nz = gira((0, 0, 1), g + lado)
        if nx * x + nz * z > 0: continue
        for a in range(2 if h > 5 else 1):
            for b_ in (-.24, .24):
                if random.random() < .86: placa("vidro_sol" if random.random() < .26 else "vidro", soma((x, y + 1.75 + a * 2.8, z), gira((b_ * larg, 0, fundo / 2), g + lado)), .95, 1.0, g + lado, .04)
    t = random.random()
    if t < .34: caixa_dagua(x + w * .2, y + h + .22, z - d * .2, 1.4, 1.1, "tanque2" if t < .12 else "tanque", False)
    elif t < .5: m.caixa(random.choice(CASAS), (x - w * .16, y + h + .2, z), (w * .5, 2.3, d * .7), g)
    elif t < .62 and perto: antena(x, y + h, z, t * 9)
postas = []
for anel, passo in ((5.2, 7.2), (12.4, 7.6), (20.0, 8.4), (28.5, 9.4), (38.0, 10.6), (49.0, 12.5)):
    X, Z = LX + anel, LZ + anel; volta = 4 * (X + Z); q = int(volta / passo)
    for i in range(q):
        t = (i + .5 * (len(postas) % 2)) / q * volta; x, z = (-X + t, -Z) if t < 2 * X else (X, -Z + t - 2 * X) if t < 2 * X + 2 * Z else (X - (t - 2 * X - 2 * Z), Z) if t < 4 * X + 2 * Z else (-X, Z - (t - 4 * X - 2 * Z))
        # O beco continua para os dois lados.
        if abs(x - (BX0 + BX1) / 2) < 4.6 and anel < 21: continue
        x += random.uniform(-.8, .8); z += random.uniform(-.7, .7); k = (-.80 * x - .60 * z) / math.hypot(x, z)
        if anel > 30 and k < .1 and i % 2: continue
        casinha(x, z, random.choice((0, 0, .12, -.15, .3))); postas.append((x, z))
# O chao do morro, por baixo das casas.
def terreno():
    v, f, n, ds = [], [], 40, (0, 8, 20, 36, 60, 90)
    for d in ds:
        for i in range(n): a = TAU * i / n; c, s = math.cos(a), math.sin(a); r = min((LX + .3 + d) / max(abs(c), 1e-6), (LZ + .3 + d) / max(abs(s), 1e-6)); r = min(r, math.hypot(LX, LZ) + d * 1.1); x, z = c * r, s * r; v.append((x, altura(x, z) - .4, z))
    for j in range(len(ds) - 1):
        for i in range(n): f.append((j * n + i, (j + 1) * n + i, (j + 1) * n + (i + 1) % n, j * n + (i + 1) % n)[::-1])
    m.poe("morro", v, f)
terreno()
for i in range(22):
    a = TAU * i / 22 + random.uniform(-.08, .08); d = random.uniform(170, 230); w, h = random.uniform(40, 80), random.uniform(16, 44); n = 7; x, z = math.cos(a) * d, math.sin(a) * d; ks = [random.uniform(.85, 1.1) for _ in range(n)]
    v = [(x + math.cos(TAU * j / n) * w * k * ks[j], -30 + y, z + math.sin(TAU * j / n) * w * k * ks[j]) for k, y in ((1, 0), (.62, 30 + h * .6), (.22, 30 + h)) for j in range(n)]; m.poe("longe" if i % 2 else "longe2", v, [(q * n + j, q * n + j + n, q * n + (j + 1) % n + n, q * n + (j + 1) % n) for q in (0, 1) for j in range(n)] + [tuple(reversed(range(2 * n, 3 * n)))])
for i in range(20): a = -.35 + i * .115 + random.uniform(-.03, .03); d = random.uniform(92, 135); w = random.uniform(6, 11); m.caixa("torre", (math.cos(a) * d, -16, math.sin(a) * d), (w, random.uniform(16, 40), w), a)

# ---- pipas no ceu --------------------------------------------------------------------------------------------------------------------------------
def pipa(c1, c2, onde, s, g, vai, ritmo, fim):
    """Losango de duas cores, com rabiola e linha. `fim` e para onde a linha desce."""
    m.no = so_desenho(vai, ritmo); X, Y, Z = onde[0] - EX, onde[1] + 14, onde[2]
    f = lambda px, py, pz=0.0: soma((X, Y, Z), gira((px * s, py * s * .94, pz * s + py * s * .3), g)); t, e, b, d = f(0, 1), f(-.74, .2), f(0, -1), f(.74, .2); mat = lambda k, ps: m.poe(k, ps, [(0, 1, 2), (2, 1, 0)]); mat(c1, [t, e, b]); mat(c2, [t, b, d]); mat("p_branco", [f(0, .42, .02), f(-.26, .14, .02), f(.26, .14, .02)])
    m.tubo("bambu", [t, b], .03 * s); m.tubo("bambu", [e, f(0, .34, .03), d], .025 * s)
    for i in range(8): y = -1.15 - i * .34; k = .16 * math.sin(i * .9 + X); mat((c1, c2, "p_branco")[i % 3], [f(k - .17, y), f(k + .17, y + .04), f(k, y - .26)])
    fio(f(0, .1, .05), (fim[0] - EX, fim[1] + 14, fim[2]), 3.0, 6, .014, "p_branco"); m.no = "fixo"
P = list(CORES); sorteio = random.Random(5)
for i, (x, y, z, s, fx, fz) in enumerate(((-9, 14, -29, 1.5, -20, -30), (5, 17, -34, 1.8, 26, -31), (17, 13, -30, 1.4, 30, -24), (-26, 15, -8, 1.5, -34, 4), (-31, 19, 9, 1.9, -36, -6), (27, 13, -4, 1.4, 34, -14), (31, 16, 10, 1.8, 36, 20), (12, 14, 28, 1.5, 24, 33), (-8, 17, 32, 1.8, -20, 34), (-19, 13, 26, 1.4, -30, 30), (24, 20, -38, 2.4, 44, -40), (-38, 24, -26, 2.6, -52, -30), (40, 22, 30, 2.6, 52, 40), (2, 24, 46, 2.6, 14, 52))):
    a, b_ = sorteio.sample(P[:6], 2); ang = math.atan2(-x, -z); pipa(a, b_, (x, y, z), s, ang, (sorteio.uniform(1.8, 4.2) * (1 if i % 2 else -1), sorteio.uniform(.6, 1.6), sorteio.uniform(-1.5, 1.5)), 300 + 53 * i % 260, (fx, altura(fx, fz) + 4, fz))

m.ceu = dict(alto=(.09, .42, .50), meio=(.46, .76, .70), baixo=(1.0, .84, .50), nuvem=(1.0, .94, .82), nuvem_sombra=(.95, .70, .56), nublado=.36, astro_onde=("v", (.80, .22, -.60)), astro_raio=.12, astro_cor=(1.0, .97, .82), astro_mancha=(1.0, .92, .66))
m.ar = dict(ambient_light_color=(.70, .70, .82), ambient_light_energy=.78, fog_enabled="true", fog_mode=1, fog_light_color=(.99, .84, .62), fog_depth_begin=38.0, fog_depth_end=230.0, fog_density=.72, fog_sky_affect=0.0, glow_enabled="true", glow_intensity=.4, glow_bloom=.02, glow_hdr_threshold=1.0)
m.sol = dict(rumo=(-33, 127, 0), light_color=(1.0, .85, .62), light_energy=1.2)
m.clima = "poeira"
m.grava(limpa=True)
