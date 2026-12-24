"""Telhados de predio a noite, numa cidade de neon, chuva e sujeira. Quatro telhados, tres alturas e vaos entre eles."""
import math, os, random, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from oficina import *

FUNDO = -16.0
m = Mapa("telhados_cidade", "Telhados da Cidade", (24.5, 21.5), [(-13, 0, -1.5), (-4.5, 0, -1.5), (-13.4, 0, 2), (-11, 2.8, -13.6), (13.5, 1.6, -4), (12.5, -1.2, 11)], tem_chao=False, alto=13.0, semente=21)
R, C, A, V = (1, .08, .5), (.05, .85, 1), (1, .62, .08), (.35, 1, .35)

m.tinta("piso", (.30, .29, .38), (.22, .20, .30), 1, molhado=1.0)
m.tinta("piso2", (.33, .24, .30), (.25, .17, .25), 6, molhado=1.0)
m.tinta("mureta", (.40, .36, .46), (.30, .25, .36), 1)
m.tinta("lado", (.17, .13, .22), (1, .72, .35), 8, brilho=1.1, sorteio=.3)
m.tinta("tijolo", (.45, .17, .17), (.34, .12, .15), 2)
m.tinta("metal", (.36, .38, .47), (.45, .22, .14), 5)
m.tinta("ferro", (.12, .11, .16))
m.tinta("caixa_dagua", (.44, .27, .20), (.30, .17, .14), 4)
m.tinta("lona", (.62, .16, .20), (.80, .66, .48), 10)
m.tinta("sofa", (.55, .10, .24), (.42, .07, .20), 9)
m.tinta("plastico", (.10, .42, .46), (.07, .30, .35))
m.tinta("claraboia", (.95, .30, .62), (.10, .08, .13), 11, brilho=0.0)
m.tinta("vidro", (1, .36, .66), brilho=.9)
m.tinta("noite", (.05, .04, .09))
m.tinta("aviso", (.95, .62, .06), (.08, .07, .09), 10, escala=.5)
for n, c in (("rosa", R), ("azul", C), ("ambar", A), ("verde", V)):
    m.tinta("neon_" + n, c, brilho=1.7, sem_sombra=True)
m.tinta("neon_falha", R, brilho=1.7, pisca=2.0, sorteio=.4, sem_sombra=True)
m.tinta("neon_pisca", A, brilho=1.7, pisca=1.0, sorteio=.7, sem_sombra=True)
m.tinta("papel", (.93, .80, .55)); m.tinta("tinta_preta", (.07, .05, .09)); m.tinta("tinta_vermelha", (.80, .10, .13)); m.tinta("tinta_azul", (.06, .30, .40))
for i in range(5):
    m.tinta("predio%d" % i, [(.10, .07, .17), (.13, .07, .16), (.07, .08, .18), (.15, .09, .15), (.08, .06, .13)][i], [(1, .75, .38), (1, .55, .30), (.55, .85, 1), (1, .8, .5), (.9, .4, .8)][i], 8, brilho=1.0, sorteio=.13 * i + .1, escala=[1, 1.3, .9, 1.6, 1.1][i], sem_sombra=True)
m.tinta("carros_a", (1, .25, .25), brilho=1.8, sem_sombra=True, anda=("v", (26.0, 0.0, 0.0)), volta=260.0)
m.tinta("carros_b", (.9, .95, 1), brilho=1.8, sem_sombra=True, anda=("v", (-20.0, 0.0, 0.0)), volta=260.0)
m.tinta("carros_c", (1, .75, .3), brilho=1.6, sem_sombra=True, anda=("v", (0.0, 0.0, 17.0)), volta=240.0)
m.tinta("vapor", (.50, .38, .58), (.30, .20, .38), feito="vapor", sem_sombra=True, forca=.5)


def telhado(x0, x1, z0, z1, topo, piso="piso", lado="lado"):
    c, t = ((x0 + x1) / 2, FUNDO, (z0 + z1) / 2), (x1 - x0, topo - FUNDO, z1 - z0)
    m.bloco(c, t)
    m.caixa(lado, (c[0], FUNDO - 40, c[2]), (t[0], t[1] + 40 - .35, t[2]))
    m.caixa(piso, (c[0], topo - .35, c[2]), (t[0] + .16, .35, t[2] + .16))


def mureta(x0, z0, x1, z1, y, h=.95):
    """Beirada alta entre dois cantos, com tampa."""
    comp = abs(x1 - x0) + abs(z1 - z0); em_x = abs(x1 - x0) > abs(z1 - z0)
    c = ((x0 + x1) / 2, y, (z0 + z1) / 2)
    m.solido("mureta", c, (comp, h, .32) if em_x else (.32, h, comp))
    m.caixa("ferro", (c[0], y + h, c[2]), (comp + .06, .07, .44) if em_x else (.44, .07, comp + .06))


def ar(x, z, y, giro=0.0, t=(2.2, 1.15, 1.5)):
    """Ar-condicionado de telhado: da para subir."""
    m.solido("metal", (x, y, z), t, giro)
    for s in (-1, 1):
        c = soma((x, y + t[1], z), gira((s * t[0] * .25, 0, 0), giro))
        m.cilindro("ferro", c, .42, .05, 14); m.anel("mureta", soma(c, (0, .06, 0)), .3, .03, 0, 10)
    m.quadro("aviso", soma((x, y + .28, z), gira((0, 0, t[2] / 2 + .012), giro)), t[0] * .9, .2, giro)


def fumaca(x, y, z, larg=2.4, alt=4.2):
    for g in (0, TAU / 4):
        m.quadro("vapor", (x, y + alt / 2, z), larg, alt, g)


def antena(x, z, y, h=4.5):
    m.tubo("ferro", [(x, y, z), (x, y + h, z)], .05)
    for i in range(4):
        w = .9 - i * .16; yy = y + h - .3 - i * .35
        m.tubo("ferro", [(x - w, yy, z), (x + w, yy, z)], .025, 4)
    m.cilindro("neon_falha", (x, y + h, z), .07, .14, 8)


# ---- telhados ------------------------------------------------------------
telhado(-21, 3, -8, 12, 0)
telhado(6, 21, -14, 3, 1.6, "piso2")
telhado(5.6, 21, 6, 18, -1.2)
telhado(-19, -4, -18.6, -11, 2.8, "piso2")
mureta(-21, -8, -21, 12, 0); mureta(-21, 12, 3, 12, 0); mureta(-21, -8, -18.6, -8, 0); mureta(3, 2.5, 3, 7.4, 0)
mureta(21, -14, 21, 3, 1.6); mureta(6, -14, 21, -14, 1.6); mureta(16, 3, 21, 3, 1.6); mureta(6, -14, 6, -9, 1.6)
mureta(21, 6, 21, 18, -1.2); mureta(5.6, 18, 21, 18, -1.2); mureta(5.6, 12.4, 5.6, 18, -1.2)
mureta(-19, -18.6, -4, -18.6, 2.8); mureta(-19, -18.6, -19, -11, 2.8); mureta(-4, -18.6, -4, -11, 2.8)

# ---- telhado grande --------------------------------------------------------
# Caixa d'agua sobre base de tijolo.
m.tambor("tijolo", (-16.6, 0, 7.6), 4.3, .75, 18)
m.tambor("caixa_dagua", (-16.6, .75, 7.6), 3.7, 3.6, 22)
for h in (1.2, 2.4, 3.7): m.cilindro("ferro", (-16.6, .75 + h - .5, 7.6), 1.9, .1, 22, tampa=False)
m.cilindro("metal", (-16.6, 4.35, 7.6), 2.15, 1.25, 18, r2=.12)
m.bloco((-16.6, 4.35, 7.6), (2.6, .5, 2.6), redondo=True)
m.tubo("ferro", [(-14.65, 0, 7.6), (-14.65, 4.4, 7.6)], .05); m.tubo("ferro", [(-14.65, 0, 7.0), (-14.65, 4.4, 7.0)], .05)
for i in range(9): m.tubo("ferro", [(-14.65, .4 + i * .45, 7.6), (-14.65, .4 + i * .45, 7.0)], .03, 4)
# Casinha da escada, com porta e neon.
m.solido("tijolo", (-17.4, 0, -4.7), (4.2, 2.85, 3.4)); m.solido("mureta", (-17.4, 2.85, -4.7), (4.7, .25, 3.9))
m.caixa("noite", (-15.28, 0, -4.7), (.06, 2.15, 1.15)); m.caixa("plastico", (-15.24, 0, -4.2), (.05, 2.05, .16))
for z in (-5.35, -4.05): m.caixa("neon_rosa", (-15.23, 0, z), (.06, 2.25, .06))
m.caixa("neon_rosa", (-15.23, 2.22, -4.7), (.06, .06, 1.36))
m.luz((-14.2, 1.8, -4.7), R, 2.6, 7)
m.texto("neon_azul", "SAÍDA", (-17.4, 2.0, -2.94), .62)
# Claraboia baixa: anda-se por cima dela.
m.bloco((-9, 0, 5), (5.4, .3, 3.4)); m.caixa("ferro", (-9, 0, 5), (5.4, .24, 3.4)); m.caixa("vidro", (-9, .2, 5), (5.1, .09, 3.1))
for i in range(5): m.caixa("ferro", (-11.4 + i * 1.2, .24, 5), (.09, .07, 3.2))
m.caixa("ferro", (-9, .24, 5), (5.2, .07, .09)); m.luz((-9, 1.6, 5), (1, .35, .65), 3.0, 8)
ar(-1.6, 9.6, 0); ar(-4.6, 9.6, 0); ar(-.9, -5.6, 0, TAU / 4)
for x in (-1.6, -4.6): m.tubo("ferro", [(x, .5, 10.3), (x, .5, 11.6), (x, 1.4, 11.8)], .11, 8)
fumaca(-11.6, .2, 10.6); m.cilindro("metal", (-11.6, 0, 10.6), .34, .4, 12)
antena(-20.2, 11.2, .9); antena(2.2, 11.4, .9, 3.4)
# Varal de luzes atravessando o telhado grande.
for a, b, n in (((-20.8, 4.6, -7.6), (2.6, 4.4, 11.6), 22), ((-15.4, 3.2, -3.0), (-14.9, 4.4, 6.6), 9)):
    pts = [tuple(a[k] + (b[k] - a[k]) * t - (1.7 * math.sin(math.pi * t) if k == 1 else 0) * (n / 22) for k in range(3)) for t in (i / n for i in range(n + 1))]
    m.tubo("ferro", pts, .02, 4)
    for i, p in enumerate(pts[1:-1]): m.cilindro(("neon_ambar", "neon_rosa", "neon_azul")[i % 3], menos(p, (0, .17, 0)), .07, .13, 6)
for x, z in ((-20.8, -7.7), (2.75, 11.75)): m.tubo("ferro", [(x, 0, z), (x, 4.7, z)], .06)
# Pichacao no chao: dois riscos e um alvo de tinta velha.
m.caixa("tinta_vermelha", (-13.2, .005, 1.4), (3.2, .012, .3), .5); m.caixa("tinta_vermelha", (-13.0, .006, 1.5), (3.0, .012, .3), -.6)

# ---- telhado alto, com o cartaz ---------------------------------------------
W, H, Y0, Z = 13.2, 6.6, 5.0, -19.3
for x in (-17, -11.5, -6): m.tubo("ferro", [(x, 0, Z - .5), (x, Y0 + H, Z - .3)], .14); m.tubo("ferro", [(x, 2, Z - 3), (x, Y0 + 3, Z - .4)], .09)
cx = -11.5
m.caixa("ferro", (cx, Y0 - .2, Z - .25), (W + .5, H + .4, .3)); m.caixa("papel", (cx, Y0, Z - .1), (W, H, .1))
f = lambda x, y, d=0: (cx + x, Y0 + H / 2 + y, Z - .04 + d)
def sol(r, n=30): return [(math.cos(TAU * i / n) * r, math.sin(TAU * i / n) * r) for i in range(n)]
m.prisma("tinta_vermelha", sol(2.7), .03, f(2.6, .1))
for i in range(5): m.caixa("papel", f(2.6, -2.3 + i * .42, .03), (5.6, .09 + .05 * (4 - i), .02))
# Rosto de oculos escuros, de perfil no cartaz.
m.prisma("tinta_preta", [(-2.6, -3.2), (1.9, -3.2), (1.5, -2.2), (1.15, -1.7), (1.3, -1.1), (1.75, -.85), (1.55, -.55), (1.75, -.3), (1.5, -.12), (2.15, .3), (1.6, .95), (1.7, 1.7), (1.2, 2.5), (.1, 2.95), (-1.5, 2.6), (-2.5, 1.5), (-2.9, -.2), (-2.75, -1.8)], .03, f(-2.7, .05, .03))
m.prisma("papel", [(.35, -2.3), (.9, -1.55), (1.2, -1.1), (1.62, -.85), (1.42, -.55), (1.62, -.3), (1.38, -.1), (2.0, .3), (1.5, .85), (1.45, 1.35), (.6, 1.3), (.35, .5), (.1, -.6), (-.2, -1.7)], .03, f(-2.7, .05, .06))
m.prisma("tinta_azul", [(.45, .45), (1.75, .5), (1.62, 1.15), (.9, 1.3), (.45, 1.15)], .04, f(-2.7, .05, .09))
m.prisma("tinta_vermelha", [(1.05, -.62), (1.62, -.84), (1.4, -.55), (1.6, -.3), (1.05, -.42)], .04, f(-2.7, .05, .09))
m.texto("tinta_preta", "NOITE\nDE AÇO", f(3.6, 1.55, .06), 1.35); m.texto("tinta_vermelha", "EM CARTAZ", f(3.7, -2.75, .06), .62)
for x in (-4.5, 0, 4.5):
    m.tubo("ferro", [(cx + x, Y0 - .1, Z), (cx + x, Y0 - .5, Z + 1.4)], .05); m.caixa("neon_ambar", (cx + x, Y0 - .5, Z + 1.35), (.7, .14, .22))
m.luz((cx, Y0 + 1.5, Z + 2.6), (1, .8, .5), 3.6, 9)
ar(-7.2, -15.8, 2.8, TAU / 4); m.solido("caixa_dagua", (-16.6, 2.8, -13.2), (1.5, 1.1, 1.5), .3); m.solido("plastico", (-15.0, 2.8, -14.7), (1.2, .9, 1.2), -.2)

# ---- telhado da direita ------------------------------------------------------
m.solido("tijolo", (9.2, 1.6, -11.2), (1.9, 3.3, 1.9)); m.caixa("mureta", (9.2, 4.9, -11.2), (2.2, .2, 2.2)); fumaca(9.2, 5.1, -11.2, 3, 5.5)
m.solido("metal", (18.2, 1.6, -1.2), (3.6, 2.5, 3.6)); m.solido("lona", (17.6, 4.1, -1.2), (5.0, .12, 4.0))
m.caixa("noite", (16.37, 1.6, -1.2), (.06, 1.9, 1.4)); m.caixa("neon_verde", (16.33, 3.6, -1.2), (.06, .07, 1.7)); m.luz((15.4, 3.2, -1.2), V, 2.4, 7)
ar(14.6, -11.6, 1.6); m.solido("plastico", (18.9, 1.6, -9.4), (1.3, 1.2, 2.4), .15)
antena(20.2, -13.2, 2.5, 5)
m.luz((8.2, 3.6, -5.5), C, 2.2, 8)
# Letreiro em pe na quina.
m.caixa("ferro", (22.0, 1.0, -7), (.5, 11.4, 2.6)); m.texto("neon_falha", "MOTEL", (21.7, 6.8, -7), 1.9, -TAU / 4, em_pe=True)
for z in (-8.2, -5.8): m.tubo("neon_azul", [(21.7, 1.3, z), (21.7, 12.1, z)], .06, 5)
m.luz((19.6, 7, -7), R, 3.4, 10)

# ---- telhado baixo -------------------------------------------------------------
m.solido("sofa", (14.8, -1.2, 15.8), (2.9, .5, 1.1)); m.solido("sofa", (14.8, -1.2, 16.5), (2.9, 1.05, .5))
for s in (-1.4, 1.4): m.caixa("sofa", (14.8 + s, -1.2, 15.8), (.35, .75, 1.2))
m.tambor("ferro", (17.6, -1.2, 14.2), .85, .95, 14); m.cilindro("neon_pisca", (17.6, -.26, 14.2), .34, .05, 12)
for g in (0, TAU / 4): m.prisma("neon_ambar", [(-.3, 0), (.3, 0), (.18, .45), (.05, .3), (-.08, .75), (-.24, .35)], .02, (17.6, -.25, 14.2), g)
m.luz((17.6, .6, 14.2), (1, .5, .12), 3.4, 8)
m.solido("caixa_dagua", (8.6, -1.2, 15.4), (1.4, 1.25, 1.4), .25); m.solido("caixa_dagua", (10.2, -1.2, 16.2), (1.3, .95, 1.3), -.3); m.solido("lona", (8.9, .05, 15.5), (1.1, .85, 1.1), -.2)
m.caixa("noite", (12.2, -1.2, 17.0), (1.2, .55, .5)); m.caixa("ferro", (12.2, -.65, 17.0), (1.1, .85, .7)); m.quadro("neon_azul", (12.2, -.22, 16.63), .86, .6, TAU / 2)
m.luz((12.2, 0, 15.6), C, 1.8, 5)
m.solido("metal", (19.0, -1.2, 8.4), (2.0, 1.2, 2.4))
# Prancha para o telhado grande.
m.bloco((4.3, -1.4, 9.6), (3.9, .2, 1.5), TAU / 2, rampa=1.2)
m.poe("caixa_dagua", [(2.35, -.02, 8.85), (6.25, -1.22, 8.85), (6.25, -1.22, 10.35), (2.35, -.02, 10.35), (2.35, .02, 8.85), (6.25, -1.17, 8.85), (6.25, -1.17, 10.35), (2.35, .02, 10.35)], [(0, 1, 2, 3), (7, 6, 5, 4), (4, 5, 1, 0), (5, 6, 2, 1), (6, 7, 3, 2), (7, 4, 0, 3)])
# Riscas de perigo na beira dos vaos.
for x, z, t, y in ((2.75, -3, (.4, 10), 0), (6.3, -3.6, (.4, 10.4), 1.6), (-10.5, -7.75, (13, .4), 0), (-10.5, -11.3, (12.6, .4), 2.8), (10.8, 2.7, (9.6, .4), 1.6), (13.2, 6.3, (14.4, .4), -1.2)):
    m.caixa("aviso", (x, y + .004, z), (t[0], .012, t[1]))

# ---- cidade em volta -----------------------------------------------------------
frases = [("LÁMEN 24H", "neon_rosa"), ("BAR", "neon_azul"), ("PENHOR", "neon_ambar"), ("BILHAR", "neon_verde"), ("DISCO", "neon_rosa"), ("CARNE", "neon_falha"), ("SORTE", "neon_pisca"), ("AZAR", "neon_verde"), ("PEIXE", "neon_azul"), ("HOTEL", "neon_ambar")]
vez = 0
for anel_, (dist, qtd) in enumerate(((34, 17), (52, 20), (76, 24))):
    for i in range(qtd):
        a = TAU * (i + random.uniform(-.25, .25)) / qtd + anel_ * .13
        w, d = random.uniform(7, 12) * (1 + anel_ * .25), random.uniform(7, 12)
        x, z = math.cos(a) * (dist + w * .3), math.sin(a) * (dist + w * .3)
        alto = random.uniform((-6, 2, 8)[anel_], (13, 24, 40)[anel_])
        giro = -a + math.pi / 2 if anel_ == 0 else round(-a / (TAU / 4)) * TAU / 4 + random.uniform(-.15, .15)
        k = "predio%d" % random.randrange(5)
        m.caixa(k, (x, -60, z), (w, 60 + alto, d), giro)
        m.caixa("noite", (x, alto, z), (w * .5, random.uniform(.6, 2.4), d * .5), giro)
        if anel_ == 0:
            frente = math.atan2(-x, -z)
            p = lambda dx, y, dz: soma((x, y, z), gira((dx, 0, dz), frente))
            raio = max(w, d) / 2 + .3
            if i % 2 == 0:
                fr, cor_ = frases[vez % len(frases)]; vez += 1
                em_pe = vez % 3 != 1; esc = 2.0 if em_pe else 1.7
                hh = len(fr) * esc * .82 if em_pe else esc
                y = max(alto - hh / 2 - .8, -2)
                m.caixa("noite", p(0, y - hh / 2 - .3, raio - .2), ((esc * 1.1 if em_pe else len(fr) * esc * .72) + .3, hh + .6, .3), frente)
                m.texto(cor_, fr, p(0, y, raio + .05), esc, frente, em_pe=em_pe)
            else:
                m.anel(("neon_azul", "neon_rosa", "neon_ambar")[i % 3], p(0, alto + 2.4, 0), 1.8, .1, frente); m.tubo("ferro", [(x, alto, z), (x, alto + 1, z)], .15)
        elif random.random() < .5:
            m.tubo("neon_" + random.choice(("rosa", "azul", "ambar")), [(x, alto - 9, z), (x, alto + 5, z)], .22, 4)
# Transito voando: filas de luzes em tres alturas.
for mat, eixo, y, off, n in (("carros_a", 0, 9, -44, 22), ("carros_b", 0, 11.5, -48, 18), ("carros_b", 0, 4, 46, 16), ("carros_c", 2, 14, -45, 18), ("carros_a", 0, -14, -27, 14), ("carros_c", 2, 6, 47, 16)):
    for i in range(n):
        o = (random.uniform(-.4, .4), y + random.uniform(-.6, .6), off + random.uniform(-1.5, 1.5)) if eixo == 0 else (off + random.uniform(-1.5, 1.5), y + random.uniform(-.6, .6), 0)
        t = (1.7, .22, .5) if eixo == 0 else (.5, .22, 1.7)
        a, b, c = t[0] / 2, t[1], t[2] / 2
        vs = [soma(o, q) for q in ((-a, 0, -c), (a, 0, -c), (a, 0, c), (-a, 0, c), (-a, b, -c), (a, b, -c), (a, b, c), (-a, b, c))]
        m.poe(mat, vs, [(0, 1, 2, 3), (7, 6, 5, 4), (4, 5, 1, 0), (5, 6, 2, 1), (6, 7, 3, 2), (7, 4, 0, 3)], [((i + random.uniform(0, .5)) / n, 0)] * 8)

m.ceu = dict(alto=(.02, .02, .08), meio=(.13, .04, .22), baixo=(.52, .10, .38), nuvem=(.30, .09, .33), nuvem_sombra=(.17, .05, .24), nublado=.75)
m.ar = dict(ambient_light_color=(.50, .40, .78), ambient_light_energy=.62, fog_enabled="true", fog_mode=1, fog_light_color=(.30, .09, .32), fog_depth_begin=26.0, fog_depth_end=120.0, fog_density=.82, fog_sky_affect=0.0,
            glow_enabled="true", glow_intensity=.55, glow_bloom=.04, glow_hdr_threshold=1.0)
m.sol = dict(rumo=(-52, 38, 0), light_color=(.66, .72, 1.0), light_energy=.85)
m.clima = "chuva"
# Frestas mais estreitas que um corpo ficam cheias, so nas regras.
for c, t in [((10.2, -1.2, 17.3), (1.4, .95, 1.2)), ((-3.1, 0, 9.6), (.9, 1.15, 1.5)),
    ((20.42, 1.6, -1.2), (.85, .95, 3.6)),
    ((20.42, -1.2, 8.4), (.85, .95, 2.4))]:
    m.bloco(c, t)
m.grava()
