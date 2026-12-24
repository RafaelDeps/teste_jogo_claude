"""Cinema drive-in no meio do deserto, no fim da tarde: telao passando filme velho, carros esquecidos, lanchonete e um letreiro torto."""
import math, os, random, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from oficina import *

m = Mapa("drive_in", "Drive-in do Deserto", (24, 20), [(-4.4, 0, 4.6), (4.4, 0, 4.6), (-19.5, 0, 1.6), (-1.0, 0, -14.8), (20.0, 0, 3.0), (6.5, 0, 15.6)], tem_chao=True, alto=13.0, semente=4); m.leve = True
m.tinta("areia", (.88, .55, .32), (.78, .45, .27), 7); m.tinta("patio", (.66, .43, .32), (.57, .36, .28), 6); m.tinta("faixa", (.93, .80, .60), (.80, .62, .45), 1)
m.tinta("pedra", (.72, .33, .22), (.58, .25, .19), 1); m.tinta("pedra2", (.80, .42, .26), (.66, .31, .21), 1); m.tinta("mesa", (.66, .28, .28), (.54, .22, .26), 1, escala=2.0, sem_sombra=True); m.tinta("mesa2", (.52, .24, .32), (.45, .20, .30), 1, sem_sombra=True)
m.tinta("cacto", (.27, .46, .26), (.20, .36, .22), 5); m.tinta("espinho", (.93, .82, .58)); m.tinta("flor", (.92, .25, .42)); m.tinta("mato", (.72, .56, .28), (.58, .42, .22), 9)
m.tinta("preto", (.09, .07, .10)); m.tinta("pneu", (.13, .11, .13)); m.tinta("ferro", (.26, .22, .25)); m.tinta("cromo", (.80, .78, .76), (.62, .55, .52), 1); m.tinta("ferrugem", (.50, .24, .13), (.36, .16, .11), 1)
m.tinta("vidro", (.34, .52, .58), (.26, .42, .50), 1); m.tinta("banco", (.48, .20, .18), (.38, .15, .15), 4)
for n, c, d in (("verde", (.32, .62, .56), (.46, .27, .17)), ("vermelho", (.78, .19, .15), (.60, .14, .13)), ("creme", (.92, .82, .62), (.76, .60, .42)), ("azul", (.24, .40, .62), (.42, .26, .20)), ("mostarda", (.88, .62, .18), (.62, .36, .16)), ("rosa", (.90, .52, .50), (.72, .38, .36))): m.tinta(n, c, d, 1)
m.tinta("tabua", (.56, .40, .28), (.42, .29, .21), 4); m.tinta("tabua2", (.40, .29, .24), (.30, .21, .19), 4); m.tinta("listra", (.80, .18, .16), (.94, .86, .68), 10, escala=.9); m.tinta("azulejo", (.94, .88, .74), (.72, .18, .16), 11)
m.tinta("onda", (.52, .50, .50), (.50, .24, .14), 5); m.tinta("pele", (.90, .52, .25), (.76, .38, .18), 1); m.tinta("pao", (.90, .66, .34), (.78, .52, .26), 1); m.tinta("salsicha", (.76, .22, .14))
m.tinta("neon", (1, .18, .42), brilho=1.7, sem_sombra=True); m.tinta("neon2", (.15, .90, .95), brilho=1.6, sem_sombra=True); m.tinta("neon_falha", (1, .18, .42), brilho=1.7, pisca=2.0, sorteio=.7, sem_sombra=True); m.tinta("lampada", (1, .80, .40), brilho=1.4, sem_sombra=True); m.tinta("lampada_pisca", (1, .80, .40), brilho=1.4, pisca=1.0, sorteio=.4, sem_sombra=True)
m.tinta("janela", (1, .80, .46), (.85, .55, .30), 1, brilho=.8); m.tinta("farol", (1, .94, .74), brilho=.5); m.tinta("lanterna", (.95, .16, .10), brilho=.5)
m.tintas["filme"] = dict(cor=(1, 1, 1), cor2=(1, 1, 1), feito="filme", sem_sombra=True, forca=1.15, formato=2.05)
m.tintas["facho"] = dict(cor=(1.0, .90, .70), cor2=(1, 1, 1), feito="facho", sem_sombra=True, forca=.075, treme=1.0)

# ---- chao -------------------------------------------------------------------
m.caixa("areia", (0, -.6, 0), (320, .5, 320)); m.caixa("patio", (0, -.4, 0), (52, .4, 44))
for i in range(30):
    x, z, r = random.uniform(-23, 23), random.uniform(-19, 19), random.uniform(.8, 2.6); n = 11; ks = [random.uniform(.6, 1.1) for _ in range(n)]
    m.poe("areia", [(x + math.cos(TAU * j / n) * r * ks[j] * 1.4, .012 + i * .0006, z + math.sin(TAU * j / n) * r * ks[j] * .7) for j in range(n)], [tuple(reversed(range(n)))])
for x in range(-20, 21, 5):
    for z in (-8.6, 12.4): m.caixa("faixa", (x + .0, .001, z), (.16, .022, 5.2))


def moita(x, z, r=.5, y=0.0):
    for i in range(9):
        a = random.uniform(0, TAU); h = random.uniform(.5, 1.0) * r * 1.4; c = (x + math.cos(a) * r * .2, y, z + math.sin(a) * r * .2); p = (c[0] + math.cos(a) * h * .6, y + h, c[2] + math.sin(a) * h * .6); l = gira((.07, 0, 0), -a + TAU / 4)
        m.poe("mato", [soma(c, l), menos(c, l), p], [(0, 1, 2), (2, 1, 0)])
for i in range(26): moita(random.uniform(-23, 23), random.uniform(-19, 19), random.uniform(.25, .5))


# ---- carros: fatias ao longo do comprimento, frente em -z -----------------------
def fatias(mat, fs_, tampas=True):
    """Cada fatia: (z, meia largura embaixo, meia largura na cintura, meia largura em cima, y de baixo, y da cintura, y de cima)."""
    vs = []
    for z, a, b, c, y0, y1, y2 in fs_: vs += [(-a, y0, z), (-b, y1, z), (-c, y2, z), (c, y2, z), (b, y1, z), (a, y0, z)]
    n = 6; fs = [(i * n + j, i * n + (j + 1) % n, (i + 1) * n + (j + 1) % n, (i + 1) * n + j) for i in range(len(fs_) - 1) for j in range(n)]
    fs = [f[::-1] for f in fs]
    m.poe(mat, vs, fs + ([tuple(range(n)), tuple(reversed(range((len(fs_) - 1) * n, len(fs_) * n)))] if tampas else []))


def roda(x, z, r=.38, murcha=0.0):
    s = 1 if x > 0 else -1
    m.tubo("pneu", [(x - s * .13, r - murcha, z), (x + s * .13, r - murcha, z)], r, 14); m.tubo("cromo", [(x + s * .12, r - murcha, z), (x + s * .16, r - murcha, z)], r * .55, 10); m.tubo("ferro", [(x + s * .15, r - murcha, z), (x + s * .19, r - murcha, z)], r * .2, 8)


def carro(x, z, g, cor, tipo="seda", teto=None, falta=()):
    m.onde, m.giro = (x, 0, z), g; teto = teto or cor
    if tipo == "furgao":
        fatias(cor, [(-2.25, .80, .90, .80, .30, .62, 1.0), (-2.1, .88, .98, .88, .28, .70, 1.25), (-1.65, .90, 1.0, .86, .28, .95, 2.05), (-1.4, .90, 1.0, .86, .28, 1.0, 2.2), (2.1, .90, 1.0, .86, .28, 1.0, 2.2), (2.25, .86, .94, .80, .32, 1.0, 2.05)])
        m.caixa("creme", (0, .92, .05), (2.03, .14, 4.2)); m.poe("vidro", [(-.76, 1.28, -2.125), (.76, 1.28, -2.125), (.72, 1.98, -1.75), (-.72, 1.98, -1.75)], [(3, 2, 1, 0)])
        for s in (-1, 1):
            m.caixa("vidro", (s * .94, 1.25, -1.05), (.10, .62, .8)); m.caixa("vidro", (s * .94, 1.25, .1), (.10, .55, .9)); m.caixa("vidro", (s * .94, 1.25, 1.25), (.10, .55, .9)); m.tubo("cromo", [(s * .98, 1.35, -1.75), (s * 1.16, 1.42, -1.8)], .06, 5)
        m.anel("flor", (1.02, .62, .6), .22, .05, TAU / 4, 10); alto = 2.2
    else:
        r = tipo == "rabo"
        fatias(cor, [(-2.42, .74, .84, .74, .36, .56, .70), (-2.25, .84, .95, .84, .28, .62, .84), (-1.2, .88, .99, .86, .26, .64, .92), (0, .88, .99, .88, .26, .64, .94), (1.2, .88, .99, .86, .26, .64, .93), (2.15, .84, .96, .82, .30, .64, .88), (2.42, .74, .86, .76, .38, .62, .80)])
        if tipo == "seda" or r:
            fatias(teto, [(-.95, .80, .82, .80, .90, .92, .94), (-.42, .80, .80, .62, .90, .94, 1.42), (.72, .80, .80, .62, .90, .94, 1.44), (1.35, .80, .82, .80, .90, .92, .94)])
            m.poe("vidro", [(-.70, .98, -.92), (.70, .98, -.92), (.58, 1.38, -.48), (-.58, 1.38, -.48)], [(3, 2, 1, 0)]); m.poe("vidro", [(-.70, .98, 1.32), (.70, .98, 1.32), (.58, 1.38, .80), (-.58, 1.38, .80)], [(0, 1, 2, 3)])
            for s in (-1, 1):
                q = [(s * .815, .98, -.72), (s * .815, .98, .12), (s * .66, 1.36, .12), (s * .66, 1.36, -.36)]; q2 = [(s * .815, .98, .22), (s * .815, .98, 1.12), (s * .66, 1.36, .70), (s * .66, 1.36, .22)]
                for k in (q, q2): m.poe("vidro", k, [(0, 1, 2, 3), (3, 2, 1, 0)])
            alto = 1.43
        elif tipo == "conversivel":
            m.caixa("preto", (0, .90, .15), (1.5, .05, 2.0)); alto = 1.0
            for zz in (-.1, .85): m.caixa("banco", (0, .78, zz), (1.42, .28, .5)); m.caixa("banco", (0, .92, zz + .30), (1.42, .42, .16), topo=(.94, .8))
            m.poe("vidro", [(-.74, .92, -.95), (.74, .92, -.95), (.64, 1.32, -.66), (-.64, 1.32, -.66)], [(0, 1, 2, 3), (3, 2, 1, 0)]); m.tubo("cromo", [(-.76, .92, -.96), (-.65, 1.34, -.65), (.65, 1.34, -.65), (.76, .92, -.96)], .035, 5); m.anel("preto", (-.36, 1.02, -.52), .18, .03, 0, 10)
        else:  # picape
            fatias(teto, [(-.95, .80, .82, .80, .90, .92, .94), (-.48, .80, .80, .64, .90, .94, 1.50), (.25, .80, .80, .64, .90, .94, 1.50), (.42, .80, .82, .78, .90, .92, .96)]); m.caixa("tabua", (0, .93, 1.45), (1.5, .03, 1.75)); alto = 1.5
            m.poe("vidro", [(-.70, .98, -.92), (.70, .98, -.92), (.60, 1.44, -.52), (-.60, 1.44, -.52)], [(3, 2, 1, 0)])
            for s in (-1, 1): m.caixa(cor, (s * .86, .9, 1.42), (.12, .34, 1.9)); m.poe("vidro", [(s * .815, .98, -.72), (s * .815, .98, .20), (s * .67, 1.42, .16), (s * .67, 1.42, -.40)], [(0, 1, 2, 3), (3, 2, 1, 0)])
            m.caixa(cor, (0, .9, 2.32), (1.8, .32, .1))
        if r:
            for s in (-1, 1): m.prisma(cor, [(-2.45, .72), (-.6, .88), (-.9, .98), (-2.5, 1.30)] if s else [], .12, (s * .84, 0, 0), TAU / 4); m.rolo("lanterna", [(s * .84, 1.06, 2.42), (s * .84, 1.06, 2.62)], [.10, .03], 8)
    f = 2.26 if tipo == "furgao" else 2.42
    for zz, k in ((-f, -1), (f, 1)): m.tubo("cromo", [(-.98, .50, zz - k * .18), (-.86, .46, zz + k * .08), (.86, .46, zz + k * .08), (.98, .50, zz - k * .18)], .085, 6)
    for s in (-1, 1):
        if ("farol", s) not in falta: m.tubo("cromo", [(s * .64, .66, -f + .12), (s * .64, .66, -f - .04)], .16, 10); m.tubo("farol", [(s * .64, .66, -f - .03), (s * .64, .66, -f - .07)], .12, 10)
        if not (tipo == "rabo"): m.caixa("lanterna", (s * .66, .60, f - .02), (.26, .14, .06))
        m.caixa("cromo", (s * .985, .60, 0), (.05, .05, 3.2)); m.caixa("ferro", (s * .96, .74, .02), (.07, .04, .16))
        for zz in (-1.45, 1.45):
            m.tubo("preto", [(s * .80, .40, zz), (s * 1.0, .40, zz)], .47, 14)
            if (s, zz) not in falta: roda(s * .86, zz)
            else: m.caixa("pedra2", (s * .7, 0, zz), (.4, .3, .4))
    if tipo != "furgao":
        for i in range(5): m.caixa("cromo", (0, .52 + i * .045, -f + .0), (1.0, .02, .12))
    m.onde, m.giro = (0, 0, 0), 0.0
    if tipo == "furgao": m.bloco((x, 0, z), (2.0, alto, 4.5), g)
    else:
        m.bloco((x, 0, z), (2.0, .93, 4.8), g)
        if tipo != "conversivel":
            zc, cc = ((.2, 1.5) if tipo != "picape" else (-.2, 1.1)); m.bloco(soma((x, .93, z), gira((0, 0, zc), g)), (1.45, alto - .93, cc), g)


for a in ((-17.4, -9.4, .08, "verde", "rabo", "creme"), (-11.2, -8.6, -.10, "ferrugem", "seda", None, ((1, -1.45), (-1, 1.45), ("farol", 1))), (6.0, -9.0, .05, "vermelho", "conversivel"), (12.4, -8.4, -.06, "creme", "furgao"), (18.6, -9.2, .12, "azul", "picape"),
          (-13.2, 2.4, .5, "mostarda", "picape", "creme"), (13.8, .6, -.35, "rosa", "rabo", "creme"), (-6.2, 13.2, .06, "azul", "seda", "creme", ((1, 1.45),)), (.6, 11.8, -.08, "creme", "seda", "vermelho"), (12.6, 13.4, -1.25, "verde", "furgao")): carro(*a)
# Um capotado, de rodas para o ar: subida mais baixa.
m.onde = (-2.6, 0, -9.6); k = m.poe
def virado(mat, vs, fs, uvs=None): k(mat, [(p[0], 1.44 - p[1], -p[2]) for p in vs], fs, uvs)
m.poe = virado; bl = len(m.blocos); carro(-2.6, -9.6, .7, "ferrugem", "seda", None, ((1, 1.45),)); m.poe = k; del m.blocos[bl:]
m.bloco((-2.6, 0, -9.6), (1.5, .52, 1.6), .7); m.bloco((-2.6, .5, -9.6), (2.0, .72, 4.8), .7)

# ---- postes de som, um para cada vaga ------------------------------------------------
def som(x, z, g=0.0):
    m.solido("ferro", (x, 0, z), (.16, 1.25, .16)); m.caixa("faixa", (x, 0, z), (.5, .14, .5))
    for s in (-1, 1): c = soma((x, .98, z), gira((s * .19, 0, 0), g)); m.caixa("cromo", c, (.2, .28, .15), g); m.caixa("preto", soma(c, gira((0, .05, .07), g)), (.14, .16, .03), g)
for x, z in ((-14.4, -8.6), (-7.6, -8.8), (2.6, -8.8), (9.2, -8.8), (15.6, -8.6), (21.6, -8.6), (-9.6, 11.8), (-2.6, 12.0), (4.2, 11.6)): som(x, z)

# ---- telao ----------------------------------------------------------------------------
W, H, Y0, Z = 27.0, 13.2, 3.4, -26.5
m.quadro("filme", (0, Y0 + H / 2, Z + .30), W, H)
m.caixa("faixa", (0, Y0 - .7, Z - .3), (W + 1.6, H + 1.4, .9)); m.caixa("preto", (0, Y0 - .16, Z + .16), (W + .32, H + .32, .06))
for i in range(15): m.tubo("tabua2", [(-14 + i * 2, -.5, Z - 5.5), (-14 + i * 2, Y0 + H * .8, Z - .8)], .16, 4)
for x in range(-13, 14, 2): m.caixa("tabua" if x % 4 else "tabua2", (x, -.4, Z - .1), (1.96, Y0 - .3, .5))
m.texto("neon", "CINE LUAR", (0, Y0 + H + 1.9, Z), 2.1, fundo=.3); m.caixa("ferro", (0, Y0 + H + .7, Z), (14, .16, .3))
for x in (-6, -2, 2, 6): m.tubo("ferro", [(x, Y0 + H + .6, Z), (x, Y0 + H + 1.1, Z)], .1)
for i in range(22): m.cilindro("lampada" if i % 3 else "lampada_pisca", (-13.6 + i * 1.295, Y0 - .62, Z + .22), .13, .22, 6)
m.luz((-7, 7, Z + 7), (1, .82, .58), 3.2, 17); m.luz((7, 7, Z + 7), (1, .82, .58), 3.2, 17)

# ---- cabine de projecao ----------------------------------------------------------------
m.solido("azulejo", (5.0, 0, 18.0), (4.0, 2.5, 3.4)); m.solido("onda", (5.0, 2.5, 18.0), (4.6, .24, 4.0)); m.caixa("vermelho", (5.0, 0, 18.0), (4.06, .7, 3.46))
for x in (4.1, 5.9): m.caixa("preto", (x, 1.5, 16.28), (.7, .5, .06)); m.caixa("farol", (x, 1.6, 16.25), (.36, .28, .05))
m.caixa("tabua", (3.0 - .02, 0, 18.3), (.06, 1.95, 1.0)); m.tubo("ferro", [(6.6, 2.7, 19), (6.6, 4.8, 19)], .07); m.cilindro("lampada_pisca", (6.6, 4.8, 19), .12, .2, 8)
a = [(4.1 - .2, 1.6, 16.1), (4.1 + .2, 1.6, 16.1), (4.1 + .2, 1.9, 16.1), (4.1 - .2, 1.9, 16.1)]; b = [(-W / 2, Y0, Z + .5), (W / 2, Y0, Z + .5), (W / 2, Y0 + H, Z + .5), (-W / 2, Y0 + H, Z + .5)]
for i in range(4): j = (i + 1) % 4; m.poe("facho", [a[i], a[j], b[j], b[i]], [(0, 1, 2, 3)], [(0, 1), (1, 1), (1, 0), (0, 0)])

# ---- lanchonete --------------------------------------------------------------------------
LX, LZ = -17.6, 14.6
m.solido("azulejo", (LX, 0, LZ + .8), (10.0, 3.1, 6.0)); m.caixa("vermelho", (LX, 0, LZ + .8), (10.06, .8, 6.06)); m.solido("creme", (LX, 3.1, LZ + .6), (10.8, .35, 6.8)); m.caixa("vermelho", (LX, 3.2, LZ - 2.84), (10.86, .16, .1))
m.caixa("janela", (LX - 1.2, 1.25, LZ - 2.24), (5.4, 1.25, .08)); m.caixa("cromo", (LX - 1.2, 1.08, LZ - 2.42), (5.8, .12, .5)); m.caixa("preto", (LX + 3.4, 0, LZ - 2.24), (1.2, 2.2, .08)); m.caixa("janela", (LX + 3.4, 1.1, LZ - 2.28), (.8, .9, .05))
for i in range(5): m.caixa("ferro", (LX - 3.9 + i * 1.35, 1.25, LZ - 2.3), (.07, 1.25, .08))
for i in range(12): x = LX - 4.2 + i * .54; m.poe("vermelho" if i % 2 else "creme", [(x, 2.95, LZ - 2.25), (x + .54, 2.95, LZ - 2.25), (x + .54, 2.5, LZ - 3.3), (x, 2.5, LZ - 3.3)], [(0, 1, 2, 3), (3, 2, 1, 0)])
m.texto("neon2", "LANCHES", (LX - 1.6, 4.35, LZ - 2.6), 1.3, math.pi, fundo=.16); m.caixa("ferro", (LX - 1.6, 3.45, LZ - 2.6), (6.2, .1, .1)); m.luz((LX, 2.4, LZ - 4.0), (1, .70, .38), 2.4, 8)
# Cachorro-quente gigante no telhado.
m.onde, m.giro = (LX + 3.2, 3.5, LZ - .2), .35
for s in (-1, 1): m.rolo("pao", [(-1.9, .62, s * .42), (-1.6, .62, s * .46), (0, .62, s * .5), (1.6, .62, s * .46), (1.9, .62, s * .42)], [(.10, .16), (.34, .46), (.38, .5), (.34, .46), (.10, .16)], 10)
m.rolo("salsicha", [(-2.35, .98, 0), (-2.1, .94, 0), (0, .9, 0), (2.1, .94, 0), (2.35, .98, 0)], [.10, .34, .38, .34, .10], 10); m.tubo("mostarda", [(-1.9 + i * .27, 1.28, .16 * (-1) ** i) for i in range(15)], .075, 5); m.caixa("ferro", (0, 0, 0), (2.4, .2, .5))
m.onde, m.giro = (0, 0, 0), 0.0; m.bloco((LX + 3.2, 3.45, LZ - .2), (4.0, 1.25, 1.5), .35)
def mesa(x, z):
    m.tambor("vermelho", (x, .72, z), 1.5, .1, 14); m.cilindro("ferro", (x, 0, z), .1, .72, 8); m.tubo("cromo", [(x, .8, z), (x, 2.5, z)], .045); m.cilindro("listra", (x, 2.3, z), 1.5, .6, 10, r2=.08)
    for i in range(3): a = TAU * i / 3 + .4; m.cilindro("creme", (x + math.cos(a) * 1.15, .0, z + math.sin(a) * 1.15), .09, .42, 6); m.cilindro("creme", (x + math.cos(a) * 1.15, .42, z + math.sin(a) * 1.15), .27, .09, 10)
mesa(-20.4, 8.4); mesa(-16.2, 7.6)
m.solido("vermelho", (-11.2, 0, 16.8), (1.2, 1.9, 1.0), .1); m.caixa("creme", soma((-11.2, 1.1, 16.28), (0, 0, 0)), (.9, .55, .06), .1)
m.solido("tabua", (-11.4, 0, 18.6), (1.3, 1.1, 1.3), .2)

# ---- balanco e cacto dentro do patio -------------------------------------------------------
for s in (-1, 1):
    for k_ in (-1, 1): m.tubo("rosa", [(-9.0 + s * 2.4, 0, -16.6 + k_ * 1.1), (-9.0 + s * 2.2, 2.9, -16.6)], .08, 6)
    m.bloco((-9.0 + s * 2.3, 0, -16.6), (.3, 2.8, 1.6))
m.tubo("rosa", [(-11.3, 2.9, -16.6), (-6.7, 2.9, -16.6)], .08, 6)
for x, dz in ((-10.1, .3), (-8.0, -.2)):
    for s in (-.28, .28): m.tubo("ferro", [(x + s, 2.9, -16.6), (x + s, .55, -16.6 + dz)], .02, 4)
    m.caixa("tabua", (x, .5, -16.6 + dz), (.66, .06, .26))
def cacto(x, z, h, solto=False, y=0.0):
    r = h * .10; m.rolo("cacto", [(x, y - .1, z), (x, y + h * .5, z), (x, y + h * .92, z), (x, y + h, z)], [r * .9, r, r * .9, r * .3], 9)
    for s, k_, t in ((1, .40, .32), (-1, .55, .26)):
        a = x * 1.7 + (0 if s > 0 else math.pi); d = (math.cos(a), 0, math.sin(a)); p = lambda u, v: (x + d[0] * u, y + v, z + d[2] * u)
        m.rolo("cacto", [p(0, h * k_), p(h * .20, h * (k_ + .02)), p(h * .25, h * (k_ + .10)), p(h * .25, h * (k_ + t)), p(h * .25, h * (k_ + t + .05))], [r * .6, r * .62, r * .62, r * .58, r * .2], 8); m.cilindro("flor", p(h * .25, h * (k_ + t + .04)), r * .3, r * .3, 6, r2=r * .5)
    if not solto: m.bloco((x, y, z), (r * 2.2, h, r * 2.2), redondo=True)
cacto(21.4, -3.4, 3.6); cacto(-21.6, -14.6, 4.2); cacto(20.6, 17.4, 3.4)
m.solido("pedra2", (17.6, 0, 6.6), (2.2, 1.0, 1.7), .5); m.caixa("pedra", (17.9, .9, 6.5), (1.3, .5, 1.1), .9, topo=(.7, .7)); m.solido("pedra2", (2.2, 0, -16.8), (1.9, .85, 1.5), -.4)
m.tambor("ferrugem", (9.6, 0, 17.8), .9, 1.1, 12); m.tambor("azul", (10.6, 0, 18.4), .9, 1.1, 12)
# Caveira de boi.
m.onde, m.giro = (9.4, 0, 6.4), .8; m.rolo("faixa", [(0, .16, .28), (0, .2, .05), (0, .12, -.38)], [(.12, .10), (.20, .16), (.09, .07)], 8)
for s in (-1, 1): m.rolo("faixa", [(s * .16, .24, .1), (s * .45, .3, .12), (s * .6, .52, .05)], [.06, .045, .01], 6); m.rolo("preto", [(s * .09, .27, -.06), (s * .11, .33, -.07)], [.05, .04], 6)
m.onde, m.giro = (0, 0, 0), 0.0
def poste(x, z, h=5.2): m.solido("tabua2", (x, 0, z), (.28, h, .28))
P = [(-8.2, 7.6), (8.6, 8.4), (22.6, 9.4), (-22.8, 4.4), (8.0, -3.4), (-7.4, -3.4)]
for x, z in P: poste(x, z)
def varal(a, b, n, cai):
    pts = [tuple(a[k] + (b[k] - a[k]) * t - (cai * math.sin(math.pi * t) if k == 1 else 0) for k in range(3)) for t in (i / n for i in range(n + 1))]
    m.tubo("ferro", pts, .025, 4)
    for i, p in enumerate(pts[1:-1]): m.cilindro("lampada" if random.random() < .8 else "lampada_pisca", menos(p, (0, .2, 0)), .08, .16, 6)
for i, j, n in ((0, 1, 18), (1, 2, 15), (0, 3, 15), (1, 4, 13), (0, 5, 13), (4, 5, 16)): varal((P[i][0], 5.1, P[i][1]), (P[j][0], 5.1, P[j][1]), n, 1.1)
for i in (0, 1, 4): m.luz((P[i][0], 4.2, P[i][1]), (1, .72, .36), 2.0, 8)

# ---- cerca de madeira caida -------------------------------------------------------------
def cerca(c, comp, g):
    n = int(comp / 2.0); L_ = comp / n
    for i in range(n):
        x = -comp / 2 + L_ * (i + .5); q = soma(c, gira((x - L_ / 2, 0, -.2), g)); m.caixa("tabua2", q, (.2, random.uniform(1.3, 1.7), .2), g, tomba=random.uniform(-.06, .06))
        for y in (.5, 1.05):
            if random.random() < .88: m.caixa("tabua", soma(c, gira((x, y + random.uniform(-.06, .06), -.2), g)), (L_ + .1, .2, .07), g, tomba=random.uniform(-.03, .03))
        if random.random() < .5: q = soma(c, gira((x, 0, .3), g)); moita(q[0], q[2], random.uniform(.4, .7))
m.cerca(cerca, 1.5)

# ---- letreiro da estrada --------------------------------------------------------------------
SX, SZ = 27.5, 2.0; g = -TAU / 4 - .1; F = lambda x, y, z=0: soma(gira((x, y, z), g), (SX, 0, SZ))
for x in (-2.6, 2.6): m.tubo("ferro", [F(x, -.5), F(x, 11.5)], .22, 6)
m.prisma("vermelho", [(-5.2, 7.4), (4.4, 7.4), (4.4, 6.6), (6.6, 8.9), (4.4, 11.2), (4.4, 10.4), (-5.2, 10.4)], .5, F(0, 0, 0), g); m.texto("neon2", "DRIVE-IN", F(-.5, 8.9, .32), 1.7, g, fundo=.14)
ct = [(-5.2, 7.4), (4.4, 7.4), (4.4, 6.6), (6.6, 8.9), (4.4, 11.2), (4.4, 10.4), (-5.2, 10.4)]
for i in range(7):
    p1, p2 = ct[i], ct[(i + 1) % 7]; n = max(1, int(math.dist(p1, p2) / .62))
    for j in range(n): t = j / n; q = F(p1[0] + (p2[0] - p1[0]) * t, p1[1] + (p2[1] - p1[1]) * t, .3); m.caixa("lampada" if (i + j) % 3 else "lampada_pisca", menos(q, (0, .11, 0)), (.2, .22, .2), g)
m.caixa("creme", F(0, 3.4, 0), (6.6, 3.0, .3), g); m.texto("preto", "HOJE\nO MONSTRO\nDO SERTÃO", F(0, 4.95, .2), .92, g, fundo=.04); m.anel("neon_falha", F(-3.6, 12.6, 0), 1.3, .13, g, 20, .9, TAU - .9); m.anel("neon_falha", F(-2.55, 12.6, 0), 1.047, .13, g, 14, 1.802, TAU - 1.802)
m.luz(F(0, 7, 3), (1, .3, .4), 2.4, 10)

# ---- deserto em volta --------------------------------------------------------------------------
def mesa_de_pedra(x, z, r, h, mat):
    n = 11; ks = [random.uniform(.8, 1.12) for _ in range(n)]
    ns = [(0, 1.28), (h * .35, 1.05), (h * .42, .98), (h * .93, .92), (h, .84)]
    vs = [(x + math.cos(TAU * j / n) * r * k_ * ks[j], -1 + y, z + math.sin(TAU * j / n) * r * k_ * ks[j]) for y, k_ in ns for j in range(n)]
    m.poe(mat, vs, [(i * n + j, (i + 1) * n + j, (i + 1) * n + (j + 1) % n, i * n + (j + 1) % n) for i in range(len(ns) - 1) for j in range(n)] + [tuple(reversed(range((len(ns) - 1) * n, len(ns) * n)))])
for a, d, r, h, t in ((-2.35, 105, 17, 30, 1), (-1.05, 118, 13, 36, 1), (-.62, 100, 9, 24, 1), (.25, 120, 24, 26, 1), (1.1, 100, 14, 32, 1), (1.7, 130, 26, 24, 2), (2.5, 105, 11, 34, 1), (3.05, 125, 20, 28, 2), (-2.8, 135, 28, 38, 2), (-1.55, 160, 40, 24, 2), (.7, 150, 34, 40, 2)): mesa_de_pedra(math.cos(a) * d, math.sin(a) * d, r, h, "mesa" if t == 1 else "mesa2")
for i in range(26):
    a, d = random.uniform(0, TAU), random.uniform(33, 78); x, z = math.cos(a) * d, math.sin(a) * d
    if abs(x) < 20 and z < 0: continue
    if i % 2: cacto(x, z, random.uniform(3, 6), True, -.1)
    else: m.caixa("pedra", (x, -.2, z), (random.uniform(1.5, 4), random.uniform(.8, 2.4), random.uniform(1.5, 3)), a, topo=(.7, .7))
for i in range(9): z = -90 + i * 22; m.tubo("tabua2", [(36, -.5, z), (36, 8.5, z)], .17, 5); m.tubo("tabua2", [(34.6, 7.8, z), (37.4, 7.8, z)], .1, 4)
for s in (-1.2, 1.2): m.tubo("preto", [(36 + s, 7.95 - 1.1 * math.sin(math.pi * (j % 4) / 4), -90 + j * 5.5) for j in range(33)], .035, 3)
m.caixa("preto", (41, -.09, 0), (7, .06, 300)); [m.caixa("faixa", (41, -.03, -120 + i * 6), (.22, .02, 2.6)) for i in range(40)]

m.ceu = dict(alto=(.24, .16, .38), meio=(.82, .34, .36), baixo=(1.0, .68, .32), nuvem=(1.0, .60, .46), nuvem_sombra=(.62, .28, .42), nublado=.45, astro_onde=("v", (-1.0, .10, -.42)), astro_raio=.22, astro_cor=(1.0, .86, .42), astro_mancha=(1.0, .62, .30), astro_faixas=1.0)
m.ar = dict(ambient_light_color=(.86, .58, .62), ambient_light_energy=.66, fog_enabled="true", fog_mode=1, fog_light_color=(.98, .55, .36), fog_depth_begin=40.0, fog_depth_end=210.0, fog_density=.6, fog_sky_affect=0.0, glow_enabled="true", glow_intensity=.45, glow_bloom=.03, glow_hdr_threshold=1.0)
m.sol = dict(rumo=(-27, -112, 0), light_color=(1.0, .74, .46), light_energy=1.35)
m.clima = "poeira"
# Frestas mais estreitas que um corpo ficam cheias, so nas regras.
for c, t in [((-12.2, 0, 16.8), (.9, 1.9, 1.0)),
    ((-11.3, 0, 17.7), (1.2, 1.1, .9)),
    ((-11.4, 0, 19.6), (1.3, 1.1, .9)),
    ((5.0, 0, 19.9), (4.0, 1.5, .6))]:
    m.bloco(c, t)
m.grava(limpa=True)
