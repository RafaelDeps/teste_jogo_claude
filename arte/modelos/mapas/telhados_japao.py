"""Telhados de um casarao japones a noite: telha escura, madeira vermelha, lanternas, uma lua enorme e petalas."""
import math, os, random, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from oficina import *

FUNDO = -14.0
m = Mapa("telhados_japao", "Telhados da Lua", (25, 22), [(-4.2, 1.0, 9.2), (4.2, 1.0, 9.2), (-15.5, 2.2, -1.5), (0, 1.9, -13.6), (15.5, 2.2, -1.5), (0, 1.0, 9.6)], tem_chao=False, alto=14.0, semente=5)
m.tinta("telha", (.20, .24, .36), (.27, .30, .42), 3)
m.tinta("telha2", (.17, .28, .32), (.24, .36, .38), 3)
m.tinta("cumeeira", (.30, .34, .46), (.24, .27, .39), 4); m.tinta("ouro", (.93, .64, .20)); m.tinta("reboco", (.80, .74, .66), (.68, .60, .55), 1)
m.tinta("vermelho", (.72, .13, .12), (.58, .09, .10), 4); m.tinta("madeira", (.36, .20, .15), (.27, .14, .12), 4); m.tinta("tabua", (.55, .35, .22), (.44, .27, .18), 4)
m.tinta("escuro", (.08, .06, .10)); m.tinta("pedra", (.42, .42, .50), (.33, .33, .42), 1); m.tinta("tronco", (.24, .15, .17))
m.tinta("flor", (1, .58, .72), (.93, .38, .58), 9); m.tinta("flor2", (1, .74, .82), (1, .58, .72), 9)
m.tinta("papel", (1, .72, .36), brilho=1.0, sem_sombra=True); m.tinta("lanterna", (1, .27, .13), (1, .50, .16), 10, brilho=1.25, escala=.45, sem_sombra=True)
m.tinta("janela", (1, .74, .40), (.28, .15, .12), 0, brilho=.95); m.tinta("mato", (.10, .16, .20), (.07, .12, .17), 9); m.tinta("agua", (.09, .13, .28), (.13, .19, .38), 6, molhado=.7, luz_a=(1, .55, .25), luz_b=(.75, .80, 1))
m.tinta("monte", (.13, .13, .30), sem_sombra=True); m.tinta("monte2", (.19, .17, .37), sem_sombra=True); m.tinta("neve", (.62, .62, .86), sem_sombra=True)
m.tinta("casa", (.10, .09, .17), (1, .70, .35), 8, brilho=.9, escala=.62, luz_a=(1, .5, .22), luz_b=(1, .82, .5), sem_sombra=True)
m.tinta("pano", (.16, .20, .45), (.80, .78, .85), 10, escala=.8)


def agua(cx, cz, comp, fundo_, beira, alto, mat="telha", eixo="x", reto=1.4, paredes=True, curva=True):
    """Telhado de duas aguas com cumeeira chata no meio, onde se corre. `beira` e `alto` sao as alturas; `eixo`, o da cumeeira."""
    g = 0.0 if eixo == "x" else TAU / 4
    P = lambda x, y, z: soma(gira((x, y, z), g), (cx, 0, cz))
    larg = (fundo_ - reto) / 2; sobe = alto - beira; gross = .5
    m.bloco(P(0, beira - gross, 0), (comp, alto - beira + gross, reto), g)
    m.caixa("cumeeira", P(0, alto - .3, 0), (comp + .3, .3, reto), g)
    for x in (-1, 1):
        for z in (-1, 1): m.caixa("cumeeira", P(0, alto, z * (reto / 2 - .1)), (comp + .5, .09, .2), g)
        # Enfeite da ponta da cumeeira.
        m.prisma("ouro", [(-.5, 0), (.5, 0), (.62, .35), (.95, .62), (1.0, 1.12), (.74, .84), (.42, .72), (.22, .95), (-.22, .95), (-.42, .72), (-.74, .84), (-1.0, 1.12), (-.95, .62), (-.62, .35)], .22, P(x * (comp / 2 + .12), alto - .1, 0), g + TAU / 4)
    for s in (-1, 1):
        # Bloco inclinado: o lado +x dele e o que encosta na cumeeira.
        gb = g + (TAU / 4 if s > 0 else -TAU / 4)
        c = P(0, beira - gross, s * (reto / 2 + larg / 2))
        m.bloco(c, (larg, gross, comp), gb, rampa=sobe)
        n = 6 if curva else 1
        topo = lambda t: beira + sobe * t
        vs, fs = [], []
        for i in range(n + 1):
            t = i / n; z = s * (reto / 2 + larg * (1 - t))
            y = topo(t)
            vs += [P(-comp / 2, y, z), P(comp / 2, y, z)]
        for i in range(n):
            q = (i * 2, i * 2 + 1, i * 2 + 3, i * 2 + 2); fs.append(q if s > 0 else q[::-1])
        m.poe(mat, vs, fs)
        # Por baixo e nas bordas.
        a, b = P(-comp / 2, beira, s * (reto / 2 + larg)), P(comp / 2, beira, s * (reto / 2 + larg))
        m.caixa("escuro", P(0, beira - .34, s * (reto / 2 + larg - .16)), (comp, .3, .3), g)
        for i in range(int(comp / .44)):
            m.cilindro_deitado("cumeeira", P(-comp / 2 + .22 + i * .44, beira - .05, s * (reto / 2 + larg)), .15, .14, g + (0 if s > 0 else math.pi))
        for x in (-1, 1):
            m.tubo("cumeeira", [P(x * (comp / 2 - .02), beira + .06, s * (reto / 2 + larg + .1)), P(x * (comp / 2 - .02), alto + .06, s * reto / 2)], .16, 6)
            k = P(x * (comp / 2), beira - .02, s * (reto / 2 + larg)); fora = gira((x * .5, 0, s * .5), g)
            m.tubo("cumeeira", [k, soma(k, (fora[0] * .6, .12, fora[2] * .6)), soma(k, (fora[0], .5, fora[2]))], .13, 6)
    # Forro e empena.
    b = fundo_ / 2 - .1
    for x in (-1, 1):
        vs = [P(x * (comp / 2 - .35), beira - .2, -b), P(x * (comp / 2 - .35), beira - .2, b), P(x * (comp / 2 - .35), alto - .3, reto / 2), P(x * (comp / 2 - .35), alto - .3, -reto / 2)]
        m.poe("reboco", vs, [(0, 1, 2, 3), (3, 2, 1, 0)])
        for z in (-.5, 0, .5): m.caixa("vermelho", P(x * (comp / 2 - .3), beira - .2, z * fundo_ * .62), (.12, (alto - beira) * (1 - abs(z) * .9), .16), g)
    m.caixa("escuro", P(0, beira - .5, 0), (comp - .3, .3, fundo_ - .3), g)
    if paredes:
        w, d = comp - 2.4, fundo_ - 2.4
        m.caixa("reboco", P(0, FUNDO, 0), (w, beira - .5 - FUNDO, d), g)
        for andar in (beira - 4.1, beira - 8.6):
            for i in range(int(w / 1.6)):
                x = -w / 2 + .8 + i * 1.6
                for s in (-1, 1):
                    if random.random() < .72: m.caixa("janela", P(x, andar + .5, s * d / 2), (1.15, 1.9, .08), g)
                    for k in (-.38, 0, .38): m.caixa("madeira", P(x + k, andar + .5, s * d / 2), (.05, 1.9, .13), g)
                    m.caixa("vermelho", P(x + .8, FUNDO, s * d / 2), (.2, beira - .5 - FUNDO, .22), g)
            m.caixa("madeira", P(0, andar - .1, 0), (w + 1.6, .22, d + 1.6), g)
            for s in (-1, 1): m.caixa("vermelho", P(0, andar + .75, s * (d / 2 + .75)), (w + 1.6, .1, .1), g)


def deitado(s, mat, c, r, h, giro):
    n = 8
    vs = [soma(gira((math.cos(TAU * i / n) * r, math.sin(TAU * i / n) * r, 0), giro), c) for i in range(n)]
    s.poe(mat, vs, [tuple(range(n))])
Mapa.cilindro_deitado = lambda s, mat, c, r, h, g: deitado(s, mat, c, r, h, g)


def lanterna(x, y, z, r=.32, luz=False):
    m.cilindro("lanterna", (x, y - r * 1.1, z), r * .72, r * .55, 10, r2=r); m.cilindro("lanterna", (x, y - r * .55, z), r, r * .9, 10); m.cilindro("lanterna", (x, y + r * .35, z), r, r * .55, 10, r2=r * .72)
    for h in (-r * 1.25, r * .9): m.cilindro("escuro", (x, y + h, z), r * .5, .08, 10)
    if luz: m.luz((x, y - .2, z), (1, .52, .22), 2.6, 8)


def varal(a, b, n, cai=1.0, luz=()):
    pts = [tuple(a[k] + (b[k] - a[k]) * t - (cai * math.sin(math.pi * t) if k == 1 else 0) for k in range(3)) for t in (i / n for i in range(n + 1))]
    m.tubo("escuro", pts, .025, 4)
    for i, p in enumerate(pts[1:-1]): lanterna(p[0], p[1] - .42, p[2], .27, i in luz)


def cerejeira(x, y, z, alt, r, qtd):
    """A copa sai do vao entre os telhados."""
    m.tubo("tronco", [(x, y, z), (x + .4, y + alt * .5, z + .2), (x - .2, y + alt, z)], .42, 8)
    for i in range(qtd):
        a, k = random.uniform(0, TAU), random.uniform(.2, 1)
        p = (x + math.cos(a) * r * k, y + alt + random.uniform(-.8, 1.6), z + math.sin(a) * r * k)
        m.tubo("tronco", [(x, y + alt * .75, z), p], .11, 5)
        bola(random.choice(("flor", "flor2")), p, random.uniform(.9, 1.7))


def bola(mat, c, r):
    n = 9
    m.cilindro(mat, soma(c, (0, -r * .72, 0)), r * .45, r * .42, n, r2=r * .95); m.cilindro(mat, soma(c, (0, -r * .30, 0)), r * .95, r * .55, n, r2=r, tampa=False); m.cilindro(mat, soma(c, (0, r * .25, 0)), r, r * .5, n, r2=r * .5)


# Salao da frente (cumeeira em x), duas alas e o salao alto do fundo: um U em volta do patio.
agua(0, 9.2, 24, 12.4, .55, 2.35, "telha", "x", 2.6)
agua(-15.5, -3.2, 13.5, 9.6, 1.0, 2.7, "telha2", "z", 2.0)
agua(15.5, -3.2, 13.5, 9.6, 1.0, 2.7, "telha2", "z", 2.0)
agua(0, -14, 15.5, 9.4, 1.9, 3.9, "telha", "x", 2.4)
m.lugares = [(-4.2, 2.35, 9.2), (4.2, 2.35, 9.2), (-15.5, 2.7, -2.5), (0, 3.9, -14), (15.5, 2.7, -2.5), (0, 2.35, 9.2)]
# Ponte vermelha atravessando o patio, do salao da frente ate o do fundo.
z0, z1 = 3.4, -9.6
m.bloco((0, .45, (z0 + z1) / 2), (2.8, .25, z0 - z1)); m.caixa("tabua", (0, .45, (z0 + z1) / 2), (2.8, .25, z0 - z1))
for s in (-1.36, 1.36):
    m.caixa("vermelho", (s, .30, (z0 + z1) / 2), (.16, .46, z0 - z1))
    for i in range(6):
        z = z0 - .6 - i * 2.35
        if i in (0, 5): m.caixa("vermelho", (s, .7, z), (.2, 1.05, .2)); m.caixa("ouro", (s, 1.75, z), (.26, .14, .26))
for i in range(4): m.caixa("vermelho", (0, FUNDO, z0 - 2 - i * 3), (.5, .45 - FUNDO, .5))
# Degrau de telha da ponte para o salao do fundo.
m.solido("madeira", (0, .7, -9.0), (2.8, .7, 1.2))
# Torre no canto do fundo: tres telhados pequenos, marco do lugar.
TX, TZ = -16.6, -15.6
for k in range(3):
    y, w = -1.5 + k * 3.6, 7.0 - k * 1.5
    m.caixa("reboco", (TX, FUNDO if k == 0 else y - 2.4, TZ), (w - 2, (y - FUNDO) if k == 0 else 2.4, w - 2))
    for dx in (-1, 1):
        for dz in (-1, 1): m.caixa("vermelho", (TX + dx * (w / 2 - 1), y - 2.6, TZ + dz * (w / 2 - 1)), (.24, 2.6, .24))
    m.caixa("janela", (TX, y - 1.9, TZ + w / 2 - .98), (1.3, 1.3, .06)); m.caixa("janela", (TX + w / 2 - .98, y - 1.9, TZ), (.06, 1.3, 1.3))
    m.caixa("telha", (TX, y, TZ), (w, .9, w), topo=(.52, .52)); m.caixa("escuro", (TX, y - .16, TZ), (w + .05, .18, w + .05))
    m.bloco((TX, y - (2.4 if k else y - FUNDO), TZ), (w - 1.4, (2.4 if k else y - FUNDO) + .9, w - 1.4))
m.tubo("ouro", [(TX, 6.4, TZ), (TX, 9.4, TZ)], .09); [m.anel("ouro", (TX, 7 + i * .45, TZ), .34 - i * .05, .05) for i in range(5)]
# Mirante de madeira na ala direita, com pano: abrigo e lugar alto.
for dx in (-1.5, 1.5):
    for dz in (-1.5, 1.5): m.solido("vermelho", (15.5 + dx * .6, 2.65, -7.6 + dz * .6), (.26, 2.5, .26))
m.solido("telha", (15.5, 5.15, -7.6), (3.4, .35, 3.4)); m.caixa("cumeeira", (15.5, 5.5, -7.6), (3.2, .5, 3.2), topo=(.35, .35)); m.bloco((15.5, 5.5, -7.6), (2.0, .4, 2.0)); lanterna(15.5, 4.7, -7.6, .3, True)
# Chamines e caixas: coisas para se esconder e subir.
m.solido("pedra", (-8.6, 1.2, 12.4), (1.5, 2.2, 1.3)); m.caixa("cumeeira", (-8.6, 3.4, 12.4), (1.9, .22, 1.7))
m.solido("pedra", (9.0, 1.2, 5.9), (1.4, 2.1, 1.3)); m.caixa("cumeeira", (9.0, 3.3, 5.9), (1.8, .22, 1.7))
m.solido("madeira", (-15.5, 2.7, 1.6), (1.5, 1.0, 1.1), .1); m.solido("tabua", (5.4, 3.9, -14), (1.3, .95, 1.2), -.12)
# Estandartes nas pontas do salao da frente.
for x in (-11.4, 11.4):
    m.tubo("escuro", [(x, 2.3, 9.2), (x, 7.2, 9.2)], .07); m.tubo("escuro", [(x, 7.0, 9.2), (x - math.copysign(1.5, x), 7.0, 9.2)], .05)
    m.caixa("pano", (x - math.copysign(.8, x), 3.6, 9.2), (1.3, 3.3, .05)); m.prisma("ouro", [(math.cos(TAU * i / 16) * .42, math.sin(TAU * i / 16) * .42) for i in range(16)], .1, (x - math.copysign(.8, x), 5.4, 9.2))
# Lanternas atravessando o patio e nas beiras.
varal((-10.6, 5.4, 3.0), (10.6, 5.4, 3.0), 13, 1.5, (3, 8)); varal((-10.4, 5.0, -8.4), (10.4, 5.0, -8.4), 11, 1.4, (5,))
for x, z in ((-10.6, 3.0), (10.6, 3.0), (-10.4, -8.4), (10.4, -8.4)): m.tubo("madeira", [(x, -4, z), (x, 5.5, z)], .1)
for x in range(-10, 11, 4): lanterna(x, -.35, 15.7, .3)
for x, z in ((-20.6, -6), (-20.6, 0), (20.6, -6), (20.6, 0)): lanterna(x, .2, z, .3)
m.luz((-19, 3.4, -4), (1, .5, .2), 1.8, 8); m.luz((8, 3.6, 13), (1, .5, .2), 1.8, 8); m.luz((0, 5.6, -11), (1, .55, .25), 2.0, 8)
# Patio la embaixo: lago, pedras e ponte refletindo; cerejeiras furando os vaos.
m.caixa("mato", (0, FUNDO - .4, 0), (150, .4, 150)); m.caixa("agua", (0, FUNDO, -3), (17, .06, 9))
for i in range(22):
    a = TAU * i / 22; m.cilindro("pedra", (math.cos(a) * 9.2, FUNDO, -3 + math.sin(a) * 5.2), random.uniform(.5, 1.1), random.uniform(.4, .9), 7, r2=.4)
cerejeira(-7.0, FUNDO, -4.0, 13.4, 2.4, 11); cerejeira(7.4, FUNDO, -1.0, 12.6, 2.2, 10); cerejeira(-13.6, FUNDO, 18.6, 15.5, 3.0, 12); cerejeira(22.6, FUNDO, 8.4, 16.5, 3.0, 12); cerejeira(11.6, FUNDO, -17, 17.5, 3.0, 13)
# Vila em volta, muros e montanhas.
for i in range(46):
    a = TAU * i / 46 + random.uniform(-.05, .05); d = random.uniform(36, 66); x, z = math.cos(a) * d, math.sin(a) * d
    w, h, g = random.uniform(6, 11), random.uniform(3.5, 7.5), random.choice((0, TAU / 4)) + random.uniform(-.2, .2)
    m.caixa("casa", (x, FUNDO, z), (w, h, w * .7), g); m.caixa("telha" if i % 3 else "telha2", (x, FUNDO + h, z), (w + 1.8, 2.2, w * .7 + 1.8), g, topo=(.62, .06)); m.caixa("cumeeira", (x, FUNDO + h + 2.1, z), (w * .7, .3, .5), g)
    if i % 4 == 0: bola("flor", (x + 5, FUNDO + 3.4, z + 3), 2.6); m.tubo("tronco", [(x + 5, FUNDO, z + 3), (x + 5, FUNDO + 3, z + 3)], .3)
def monte(mat, a, d, r, h, n=7):
    x, z = math.cos(a) * d, math.sin(a) * d
    m.cilindro(mat, (x, FUNDO, z), r, h, n, r2=r * .14, giro=a)
    if h > 40: m.cilindro("neve", (x, FUNDO + h * .72, z), r * .40, h * .285, n, r2=r * .135, giro=a)
for i in range(16): monte("monte" if i % 2 else "monte2", TAU * i / 16 + .1, 118 + 20 * (i % 2), random.uniform(30, 44), random.uniform(18, 34))
monte("monte2", -TAU / 4 + .75, 170, 80, 74, 11)
# Portal vermelho grande ao longe.
for s in (-3.4, 3.4): m.cilindro("vermelho", (26 + s * .5, FUNDO, 33 - s), .55, 15, 10, r2=.42)
m.ceu = dict(alto=(.03, .05, .17), meio=(.12, .13, .36), baixo=(.42, .30, .56), nuvem=(.34, .30, .56), nuvem_sombra=(.20, .19, .42), nublado=.25, estrelas=.8,
             astro_onde=("v", (1.0, .27, -.22)), astro_raio=.21, astro_cor=(1.0, .93, .74), astro_mancha=(.95, .82, .60))
m.ar = dict(ambient_light_color=(.52, .54, .86), ambient_light_energy=.62, fog_enabled="true", fog_mode=1, fog_light_color=(.24, .20, .44), fog_depth_begin=34.0, fog_depth_end=190.0, fog_density=.8, fog_sky_affect=0.0,
            glow_enabled="true", glow_intensity=.5, glow_bloom=.03, glow_hdr_threshold=1.0)
m.sol = dict(rumo=(-42, 112, 0), light_color=(.78, .84, 1.0), light_energy=.9)
m.clima = "petalas"
m.grava(limpa=True)
