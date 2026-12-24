"""Parque de diversao abandonado, fim de tarde doente: carrossel que ainda gira, roda-gigante, bate-bate e um palhaco na entrada."""
import math, os, random, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from oficina import *

m = Mapa("parque", "Parque Abandonado", (23, 20), [(-4.2, 0, 8.6), (4.4, 0, 8.6), (-17.5, 0, 7.5), (1.5, 0, -14.5), (18.8, 0, 3.2), (0, 0, 13.0)], tem_chao=True, alto=13.0, semente=11); m.leve = True
m.tinta("chao", (.44, .42, .38), (.34, .35, .29), 6); m.tinta("mato", (.30, .38, .17), (.22, .30, .14), 9); m.tinta("capim", (.42, .50, .20), (.30, .39, .16), 9); m.tinta("capim2", (.60, .57, .24), (.46, .45, .20), 9)
m.tinta("ferrugem", (.50, .24, .13), (.36, .16, .11), 5); m.tinta("ferro", (.20, .18, .20)); m.tinta("ferro2", (.33, .30, .31), (.42, .22, .13), 1)
m.tinta("rosa", (.86, .40, .42), (.70, .34, .34), 1); m.tinta("verde", (.24, .56, .50), (.18, .42, .38), 1); m.tinta("creme", (.90, .82, .62), (.72, .62, .44), 1); m.tinta("amarelo", (.88, .64, .20), (.66, .42, .15), 1); m.tinta("vermelho", (.70, .17, .15), (.50, .12, .12), 1)
m.tinta("listra", (.76, .20, .18), (.90, .82, .62), 10, escala=.9); m.tinta("listra2", (.20, .48, .46), (.90, .82, .62), 10, escala=.9)
m.tinta("tabua", (.52, .40, .28), (.38, .29, .21), 4); m.tinta("tabua2", (.40, .33, .27), (.30, .24, .21), 4); m.tinta("preto", (.08, .07, .09)); m.tinta("branco", (.93, .90, .82), (.78, .74, .64), 1)
m.tinta("grade", (.42, .40, .40), (.12, .14, .12), 11); m.tinta("ouro", (.86, .62, .22), (.60, .36, .14), 1); m.tinta("espelho", (.62, .78, .76), (.50, .66, .66), 1)
m.tinta("pele", (.93, .88, .80), (.80, .72, .62), 1); m.tinta("cabelo", (.86, .32, .12), (.68, .22, .10), 9)
m.tinta("lampada", (1, .80, .42), brilho=1.3, sem_sombra=True); m.tinta("lampada_falha", (1, .62, .25), brilho=1.3, pisca=2.0, sorteio=.3, sem_sombra=True); m.tinta("lampada_pisca", (1, .85, .5), brilho=1.3, pisca=1.0, sorteio=.6, sem_sombra=True); m.tinta("apagada", (.36, .33, .30))
m.tinta("olho", (1, .78, .18), brilho=1.4, pisca=1.0, sorteio=.2, sem_sombra=True)
m.tinta("arvore", (.17, .22, .15), (.12, .17, .13), 9, sem_sombra=True); m.tinta("tronco", (.22, .17, .16)); m.tinta("morro", (.20, .28, .22), (.17, .24, .20), 9, sem_sombra=True)
RX, RY, RZ, RR = 9.0, 12.2, -30.0, 10.4
for n, base in (("ferro", "ferro"), ("rosa", "rosa"), ("ferrugem", "ferrugem"), ("lampada", "lampada_pisca")):
    m.tintas["roda_" + n] = dict(m.tintas[base], roda=("v", (RX, RY, RZ)), roda_ritmo=.09)
for n in ("rosa", "verde", "amarelo", "ferro"):
    m.tintas["cabine_" + n] = dict(m.tintas[n], roda=("v", (RX, RY, RZ)), roda_ritmo=.09, em_pe=1.0)


def tufo(x, z, r=.5, n=7, y=0.0):
    for i in range(n):
        a = random.uniform(0, TAU); d = random.uniform(0, r * .5); h = random.uniform(.35, .95) * r * 1.5
        c = (x + math.cos(a) * d, y, z + math.sin(a) * d); p = (c[0] + math.cos(a) * h * .45, y + h, c[2] + math.sin(a) * h * .45); l = gira((.06 + r * .05, 0, 0), -a + TAU / 4)
        m.poe(random.choice(("capim", "capim", "capim2")), [soma(c, l), menos(c, l), p], [(0, 1, 2), (2, 1, 0)])


def lampadas(pts, acesas=.45, r=.09):
    for p in pts: m.cilindro(random.choice(("lampada", "lampada_falha", "lampada_pisca")) if random.random() < acesas else "apagada", p, r, r * 1.6, 5)


def varal(a, b, n, cai, bandeira=False):
    pts = [tuple(a[k] + (b[k] - a[k]) * t - (cai * math.sin(math.pi * t) if k == 1 else 0) for k in range(3)) for t in (i / n for i in range(n + 1))]
    m.tubo("ferro", pts, .025, 4)
    if not bandeira: lampadas([menos(p, (0, .2, 0)) for p in pts[1:-1]], .4); return
    g = math.atan2(-(b[2] - a[2]), b[0] - a[0])
    for i, p in enumerate(pts[1:-1]):
        if random.random() < .22: continue
        q = [soma(p, gira(v, g)) for v in ((-.24, 0, 0), (.24, 0, 0), (random.uniform(-.08, .08), -.55, random.uniform(-.1, .1)))]
        m.poe(("vermelho", "creme", "verde", "amarelo")[i % 4], q, [(0, 1, 2), (2, 1, 0)])


# ---- chao -------------------------------------------------------------------
m.caixa("mato", (0, -.62, 0), (240, .5, 240)); m.caixa("chao", (0, -.4, 0), (50, .4, 44))
for i in range(26):
    # Terra e mato rasgando o asfalto: manchas rasas de contorno torto.
    x, z, r = random.uniform(-21, 21), random.uniform(-18, 18), random.uniform(.7, 2.3); n = 11
    ks = [random.uniform(.6, 1.1) for _ in range(n)]
    m.poe("mato", [(x + math.cos(TAU * j / n) * r * ks[j], .012 + i * .0006, z + math.sin(TAU * j / n) * r * ks[j] * .8) for j in range(n)], [tuple(reversed(range(n)))])
    for _ in range(3): tufo(x + random.uniform(-r, r) * .6, z + random.uniform(-r, r) * .5, random.uniform(.3, .6))

# ---- carrossel ----------------------------------------------------------------
CX, CZ, GIRA = -9.5, -4.0, .42
p = m.bloco((CX, 0, CZ), (11.6, .42, 11.6), redondo=True, gira=GIRA); m.no = "movel%d" % p
m.cilindro("vermelho", (0, 0, 0), 5.8, .3, 28); m.cilindro("tabua", (0, .3, 0), 5.8, .12, 28)
for i in range(18):
    a = TAU * i / 18; m.caixa("ouro", gira((0, .06, 5.79), a), (.5, .2, .06), a)
m.cilindro("creme", (0, .42, 0), 1.35, 3.7, 12)
for i in range(12):
    a = TAU * (i + .5) / 12
    if i % 2: m.caixa("espelho", gira((0, 1.1, 1.32), a), (.52, 2.0, .05), a)
    else: m.caixa(("vermelho", "verde", "amarelo")[i // 2 % 3], gira((0, 1.1, 1.32), a), (.52, 2.0, .05), a)
    m.caixa("ouro", gira((.35, .42, 1.33), a), (.07, 3.7, .09), a)
# Cobertura em tres degraus: da para subir nela.
def gomos(raio, r2, y, h, n=16):
    for i in range(n):
        a, b = TAU * i / n, TAU * (i + 1) / n
        q = lambda r, t, yy: (math.cos(t) * r, yy, math.sin(t) * r)
        m.poe("vermelho" if i % 2 else "creme", [q(raio, a, y), q(raio, b, y), q(r2, b, y + h), q(r2, a, y + h)], [(3, 2, 1, 0)])
for k, (r, y, h) in enumerate(((6.1, 4.1, .5), (4.3, 4.6, .55), (2.4, 5.15, .6))):
    m.cilindro("tabua2", (0, y, 0), r - .06, h - .02, 24); gomos(r, r - .05, y, h, 24)
    m.tubo("ouro", [(math.cos(TAU * i / 24) * r, y + h, math.sin(TAU * i / 24) * r) for i in range(24)], .07, 4, True)
for i in range(24):
    # Babado em bico, com lampadas mortas.
    a = TAU * i / 24; b = TAU * (i + 1) / 24; q = lambda t, yy, r=6.12: (math.cos(t) * r, yy, math.sin(t) * r)
    if i not in (5, 6, 17): m.poe(("vermelho", "creme")[i % 2], [q(a, 4.12), q(b, 4.12), q((a + b) / 2, 3.45)], [(0, 1, 2), (2, 1, 0)])
lampadas([(math.cos(TAU * i / 24) * 6.16, 4.3, math.sin(TAU * i / 24) * 6.16) for i in range(24)], .5, .1)
m.cilindro("ouro", (0, 5.75, 0), .5, .5, 10, r2=.15); m.tubo("ouro", [(0, 6.2, 0), (0, 7.6, 0)], .06); m.poe("vermelho", [(0, 7.55, 0), (0, 6.95, 0), (1.15, 7.2, .25)], [(0, 1, 2), (2, 1, 0)])


def cavalo(a, r, y, cor, crina, cela):
    """De perfil pela volta do carrossel: frente em -z do proprio cavalo."""
    velho = (m.onde, m.giro)
    m.onde, m.giro = gira((r, y, 0), a), a
    m.rolo(cor, [(0, .02, .62), (0, .06, .45), (0, .02, .1), (0, .04, -.3), (0, .10, -.52)], [(.12, .14), (.23, .26), (.21, .22), (.23, .26), (.13, .16)], 10)
    m.rolo(cor, [(0, .10, -.42), (0, .42, -.62), (0, .72, -.72)], [(.15, .20), (.11, .16), (.09, .12)], 8)
    m.rolo(cor, [(0, .80, -.62), (0, .76, -.82), (0, .60, -1.06)], [(.09, .11), (.10, .12), (.055, .065)], 8)
    for s in (-1, 1): m.rolo(cor, [(s * .06, .86, -.64), (s * .07, 1.02, -.62)], [.04, .008], 5)
    for s, z, z2, z3, y2 in ((-1, -.42, -.80, -.62, -.18), (1, -.42, -.70, -.86, -.32), (-1, .50, .72, .96, -.30), (1, .50, .60, .80, -.42)):
        m.rolo(cor, [(s * .13, -.06, z), (s * .13, y2, z2), (s * .13, y2 - .30, z3)], [.095, .055, .04], 5); m.rolo("preto", [(s * .13, y2 - .30, z3), (s * .13, y2 - .42, z3 + (.02 if z < 0 else .05))], [.05, .065], 5)
    m.rolo(crina, [(0, .92, -.58), (0, .66, -.50), (0, .34, -.36)], [(.03, .08), (.035, .12), (.03, .06)], 6); m.rolo(crina, [(0, .12, .60), (0, .06, .82), (0, -.34, .92)], [.05, .09, .02], 6)
    m.rolo(cela, [(0, .20, .22), (0, .20, 0), (0, .24, -.18)], [(.22, .13), (.25, .10), (.20, .15)], 10); m.rolo("ouro", [(0, .30, -.40), (0, -.18, -.40)], [(.24, .03), (.25, .03)], 8)
    m.tubo("ouro", [(0, .42 - y, -.02), (0, 4.1 - y, -.02)], .045, 6)
    m.onde, m.giro = velho


cores = (("branco", "vermelho", "verde"), ("rosa", "creme", "vermelho"), ("creme", "preto", "amarelo"), ("verde", "ouro", "rosa"), ("branco", "preto", "rosa"), ("amarelo", "creme", "verde"), ("rosa", "vermelho", "creme"))
for i in range(8):
    a = TAU * i / 8 + .2
    if i == 5:
        continue  # um deles foi embora; ficou so o cano torto
    y = 1.25 + .22 * math.sin(i * 2.1)
    cavalo(a, 4.35, y, *cores[i % 7])
    c = soma(gira((4.35, 0, 0), a), (CX, .42, CZ)); m.no = "fixo"; m.bloco(c, (.5, y + .02, 1.5), a, gira=GIRA, pivo=(CX, .42, CZ)); m.no = "movel%d" % p
a = TAU * 5 / 8 + .2; c = gira((4.35, 0, 0), a); m.tubo("ouro", [soma(c, (0, .42, 0)), soma(c, (.05, 1.6, .1)), soma(c, (.5, 2.4, .3))], .045, 6)
for i in range(4):
    a = TAU * i / 4 + .6; c = gira((2.55, .42, 0), a); m.tubo("ouro", [c, soma(c, (0, 3.7, 0))], .05, 6)
m.no = "fixo"
m.bloco((CX, .42, CZ), (2.7, 3.7, 2.7), redondo=True, gira=GIRA)
for r, y, h in ((6.1, 4.1, .5), (4.3, 4.6, .55), (2.4, 5.15, .6)): m.bloco((CX, y, CZ), (r * 2, h, r * 2), redondo=True, gira=GIRA)
m.luz((CX, 3.4, CZ + 3.2), (1, .74, .36), 2.6, 9)

# ---- bate-bate ------------------------------------------------------------------
BX, BZ, BW, BD = 12.6, -7.6, 13.0, 11.0
m.solido("ferro2", (BX, 0, BZ), (BW, .3, BD)); m.caixa("tabua2", (BX, .3, BZ), (BW - .5, .02, BD - .5))
for x0, x1, z0, z1 in ((-6.4, 6.4, -5.4, -5.4), (-6.4, -2.2, 5.4, 5.4), (2.4, 6.4, 5.4, 5.4), (6.4, 6.4, -5.4, 5.4), (-6.4, -6.4, -5.4, -1.4)):
    t = (abs(x1 - x0) + .3, .62, abs(z1 - z0) + .3); c = (BX + (x0 + x1) / 2, .3, BZ + (z0 + z1) / 2)
    m.solido("listra", c, t); m.caixa("preto", soma(c, (0, .62, 0)), (t[0] + .1, .12, t[2] + .1))
for x, z in ((-6.0, -5.0), (6.0, -5.0), (6.0, 5.0), (0.2, -5.0)):
    m.solido("verde", (BX + x, .3, BZ + z), (.34, 4.1, .34)); lampadas([(BX + x, 1.3 + i * .6, BZ + z + .22) for i in range(5)], .3)
# So metade da cobertura ficou em pe.
m.solido("ferrugem", (BX, 4.4, BZ - 2.9), (BW + .6, .22, BD * .5)); m.caixa("listra2", (BX, 4.05, BZ - .18), (BW + .7, .75, .1)); m.texto("creme", "BATE-BATE", (BX, 5.45, BZ - .3), 1.25, fundo=.2)
for x in (-4, 4): m.tubo("ferro", [(BX + x, 4.6, BZ - .4), (BX + x, 5.4, BZ - .4)], .06)
lampadas([(BX - 4.6 + i * .77, 6.25, BZ - .3) for i in range(13)], .5, .1)
m.tubo("ferrugem", [(BX - 6, 4.5, BZ - .4), (BX - 5.6, 3.4, BZ + 2.4), (BX - 5.9, 1.0, BZ + 4.6)], .08)


def carrinho(x, z, g, cor, y=.32):
    m.onde, m.giro = (x, y, z), g
    n = 10; oval = lambda rx, rz, yy: [(math.cos(TAU * i / n) * rx, yy, math.sin(TAU * i / n) * rz) for i in range(n)]
    def aro(mat, a, b): m.poe(mat, a + b, [(i, i + n, (i + 1) % n + n, (i + 1) % n) for i in range(n)])
    aro("preto", oval(.86, 1.2, .08), oval(.90, 1.24, .34)); aro("preto", oval(.90, 1.24, .34), oval(.76, 1.08, .40)); aro(cor, oval(.76, 1.08, .36), oval(.68, .98, .72)); m.poe(cor, oval(.68, .98, .72), [tuple(reversed(range(n)))])
    m.caixa("preto", (0, .66, .1), (.92, .1, .9)); m.caixa("vermelho" if cor != "vermelho" else "creme", (0, .62, .62), (.96, .62, .22), topo=(.86, .7))
    m.tubo("ferro", [(0, .7, -.3), (0, .98, -.12)], .04); m.anel("preto", (0, 1.0, -.1), .19, .035, 0, 10)
    m.tubo("ferro", [(0, .7, .74), (0, 3.2, .80)], .03, 5); m.caixa("creme", (0, .45, -.98), (.5, .2, .1)); lampadas([(-.4, .44, -.92), (.4, .44, -.92)], .6, .08)
    m.onde, m.giro = (0, 0, 0), 0.0
    m.bloco((x, y, z), (1.7, .74, 2.3), g)


carrinho(8.6, -9.4, .7, "vermelho"); carrinho(13.0, -6.2, -1.2, "amarelo"); carrinho(16.6, -10.6, 2.4, "verde"); carrinho(15.6, -4.0, .2, "rosa"); carrinho(3.4, 3.4, 1.9, "rosa", 0.0)
m.luz((BX, 3.4, BZ - 1), (1, .70, .34), 2.4, 10)

# ---- trecho caido da montanha-russa: subida e passarela ---------------------------------
TX, TZ = 13.6, 11.6
m.bloco((8.0, 0, TZ), (6.0, .12, 2.6), rampa=2.5); m.bloco((TX + 2.0, 2.36, TZ), (9.4, .26, 2.6))
def trilho(pts, larg=.72, dorm="tabua", passo=1, mat="ferrugem"):
    for s in (-1, 1): m.tubo(mat, [soma(q, (0, .16, 0)) if lado is None else soma(q, soma(vezes(lado, s * larg), (0, .16, 0))) for q, lado in pts], .085, 6)
for i in range(10): m.caixa("tabua", (5.25 + i * .61, .02 + 2.5 * (i * .61 + .25) / 6.0 - .02, TZ), (.5, .12, 2.6), 0, tomba=-.39)
for i in range(16): m.caixa("tabua" if i % 5 else "tabua2", (11.2 + i * .585, 2.5, TZ), (.5, .12, 2.6))
for s in (-.95, .95): m.tubo("ferrugem", [(5.0, .22, TZ + s), (11.0, 2.75, TZ + s), (20.6, 2.75, TZ + s), (21.4, 2.6, TZ + s * 1.1)], .08, 6)
for x in (11.4, 15.4, 19.6):
    for s in (-1.05, 1.05): m.solido("tabua2", (x, 0, TZ + s), (.26, 2.36, .26))
    m.tubo("tabua2", [(x, .2, TZ - 1.05), (x, 2.3, TZ + 1.05)], .08, 4)
# Vagao parado na passarela e outro capotado no chao.
def vagao(x, y, z, g, cor, tomba=0.0):
    m.onde, m.giro = (x, y, z), g
    m.caixa(cor, (0, .12, 0), (2.1, .62, 1.35), tomba=tomba); m.caixa(cor, (-.95, .7, 0), (.22, .62, 1.3), topo=(.7, .8)); m.caixa("preto", (.05, .72, 0), (1.6, .06, 1.1)); m.caixa("ouro", (1.04, .3, 0), (.08, .22, 1.2))
    for s in (-1, 1):
        for k in (-.6, .6): m.tubo("ferro", [(k, .1, s * .60), (k, .1, s * .74)], .16, 8)
    m.onde, m.giro = (0, 0, 0), 0.0; m.bloco((x, y, z), (2.1, .86, 1.4), g)
vagao(17.4, 2.62, TZ, 0, "vermelho"); vagao(-1.6, 0, -11.6, .5, "verde")

# ---- barracas -------------------------------------------------------------------------
def barraca(x, z, g, nome, pano, cor):
    m.onde, m.giro = (x, 0, z), g
    m.bloco((0, 0, -.9), (5.4, 3.05, .3)); m.caixa("tabua2", (0, 0, -.9), (5.4, 3.05, .3))
    for s in (-1, 1): m.bloco((s * 2.6, 0, .1), (.2, 3.05, 2.2)); m.caixa("tabua", (s * 2.6, 0, .1), (.2, 3.05, 2.2))
    m.bloco((0, 0, 1.1), (5.4, 1.0, .5)); m.caixa(cor, (0, 0, 1.1), (5.4, .9, .4)); m.caixa("tabua", (0, .9, 1.1), (5.6, .1, .6))
    m.bloco((0, 3.05, .4), (6.0, .3, 3.4)); m.caixa(pano, (0, 3.05, .4), (6.0, .3, 3.4))
    for i in range(12):
        if random.random() < .16: continue
        a, b = -3 + i * .5, -2.5 + i * .5; m.poe("creme" if i % 2 else ("vermelho" if pano == "listra" else "verde"), [(a, 3.1, 2.12), (b, 3.1, 2.12), ((a + b) / 2, 2.62, 2.2)], [(0, 1, 2), (2, 1, 0)])
    m.texto("creme", nome, (0, 3.85, 1.9), .85, fundo=.16); m.caixa("ferro", (0, 3.34, 1.84), (4.4, .08, .06)); lampadas([(-2.7 + i * .6, 3.38, 2.05) for i in range(10)], .5)
    # Premios esquecidos na prateleira.
    for y in (1.35, 2.15):
        m.caixa("tabua", (0, y, -.6), (4.8, .08, .4))
        for i in range(7):
            if random.random() < .45: continue
            c = random.choice(("rosa", "amarelo", "verde", "creme")); xx = -2 + i * .66; m.cilindro(c, (xx, y + .08, -.6), .15, .26, 8, r2=.12); m.rolo(c, [(xx, y + .30, -.6), (xx, y + .42, -.6), (xx, y + .54, -.6)], [.08, .14, .06], 8)
            for s in (-1, 1): m.rolo(c, [(xx + s * .1, y + .48, -.6), (xx + s * .13, y + .6, -.6)], [.05, .03], 5)
    m.onde, m.giro = (0, 0, 0), 0.0
barraca(-14.5, 15.6, math.pi, "TIRO AO ALVO", "listra", "verde"); barraca(-19.6, 0.5, TAU / 4, "ARGOLAS", "listra2", "vermelho"); barraca(2.6, 17.4, math.pi, "PIPOCA", "listra", "amarelo")
m.luz((-14.5, 2.4, 13.6), (1, .72, .34), 1.8, 7); m.luz((2.6, 2.4, 15.4), (1, .72, .34), 1.6, 7)
# Cabine da roda-gigante caida no meio do parque.
def cabine(cor, c, r=1.0):
    m.cilindro(cor, soma(c, (0, -1.75 * r, 0)), .55 * r, .3 * r, 10, r2=1.0 * r); m.cilindro(cor, soma(c, (0, -1.45 * r, 0)), 1.0 * r, .55 * r, 10, tampa=False); m.cilindro("cabine_ferro" if cor.startswith("cabine") else "preto", soma(c, (0, -.92 * r, 0)), .94 * r, .03, 10)
    for i in range(4): a = TAU * i / 4 + .4; m.tubo("cabine_ferro" if cor.startswith("cabine") else "ferro", [soma(c, (math.cos(a) * .92 * r, -.95 * r, math.sin(a) * .92 * r)), soma(c, (math.cos(a) * .85 * r, 0, math.sin(a) * .85 * r))], .05 * r, 4)
    m.cilindro(cor, c, 1.12 * r, .42 * r, 10, r2=.12 * r)
cabine("rosa", (3.8, 2.05, -3.0), 1.15); m.bloco((3.8, 0, -3.0), (2.2, 1.15, 2.2), redondo=True); m.bloco((3.8, 2.02, -3.0), (2.4, .4, 2.4), redondo=True)
# Carrinho de algodao-doce, latas, bancos e postes.
m.solido("rosa", (-4.4, 0, 14.4), (1.7, 1.05, 1.0), .3); [m.tubo("ferro", [soma((-4.4, 1.05, 14.4), gira((s * .75, 0, 0), .3)), soma((-4.4, 2.3, 14.4), gira((s * .75, 0, 0), .3))], .04) for s in (-1, 1)]; m.solido("listra", (-4.4, 2.3, 14.4), (2.2, .16, 1.5), .3)
for s in (-1, 1): m.anel("ferro", soma((-4.4, .45, 14.4), gira((s * .55, 0, .56), .3)), .42, .05, .3, 14)
for x, z, g in ((-1.2, 11.2, 0), (8.8, 2.6, .3), (-18.6, -9.6, TAU / 4)):
    m.solido("tabua", (x, .42, z), (2.2, .1, .6), g); m.caixa("tabua", soma((x, .7, z), gira((0, 0, -.3), g)), (2.2, .4, .08), g)
    for s in (-.8, .8): m.caixa("ferro", soma((x, 0, z), gira((s, 0, 0), g)), (.1, .42, .5), g)
def poste(x, z, aceso):
    m.solido("ferro", (x, 0, z), (.26, 4.6, .26)); m.cilindro("ferro", (x, 0, z), .3, .4, 8, r2=.16); m.tubo("ferro", [(x, 4.6, z), (x, 5.0, z)], .06)
    for s in (-1, 1): m.tubo("ferro", [(x, 4.4, z), (x + s * .5, 4.8, z), (x + s * .75, 4.6, z)], .05, 5); m.cilindro(aceso, (x + s * .75, 4.15, z), .13, .45, 8, r2=.22)
for x, z, k in ((-1.8, 3.4, "lampada_falha"), (7.4, 6.2, "lampada"), (-17.6, 10.6, "lampada"), (-1.2, -17.4, "apagada"), (20.6, 5.4, "lampada_pisca")): poste(x, z, k)
m.luz((7.4, 4.0, 6.2), (1, .72, .36), 2.2, 8)
varal((-1.8, 4.6, 3.4), (7.4, 4.6, 6.2), 12, 1.0); varal((-1.8, 4.6, 3.4), (-17.6, 4.6, 10.6), 18, 1.3, True); varal((7.4, 4.7, 6.2), (20.6, 4.6, 5.4), 15, 1.2, True); varal((7.4, 4.6, 6.2), (2.6, 3.4, 15.4), 11, .8)
for x, z in ((6.4, -14.2), (-14.6, -15.4), (20.4, 15.4)): m.tambor("ferrugem", (x, 0, z), .9, 1.05, 12); m.tubo("ferro", [(x + math.cos(TAU * i / 12) * .46, .7, z + math.sin(TAU * i / 12) * .46) for i in range(12)], .03, 4, True)
m.solido("tabua", (-15.6, 0, -14.2), (1.3, 1.1, 1.3), .4); m.solido("tabua2", (-13.9, 0, -15.6), (1.2, .85, 1.2), -.2)

# ---- cerca do parque --------------------------------------------------------------------
def tapume(c, comp, g):
    n = int(comp / 1.55); larg = comp / n; i = 0
    while i < n:
        x = -comp / 2 + larg * (i + .5); q = soma(c, gira((x, 0, -.12), g))
        if random.random() < .42:
            m.caixa(random.choice(("verde", "creme", "rosa", "tabua", "tabua2", "verde")), q, (larg - .05, random.uniform(2.1, 2.6), .1), g + random.uniform(-.03, .03), tomba=random.uniform(-.05, .05))
        else:
            m.quadro("grade", soma(q, (0, 1.15, 0)), larg, 2.3, g); m.quadro("grade", soma(q, (0, 1.15, -.0)), larg, 2.3, g + math.pi)
        m.caixa("ferro", soma(c, gira((x - larg / 2, 0, -.14), g)), (.12, 2.6, .12), g); i += 1
        if random.random() < .5: k = soma(c, gira((x, 0, .4), g)); tufo(k[0], k[2], random.uniform(.4, .8))
    m.tubo("ferro", [soma(c, gira((-comp / 2, 2.35, -.14), g)), soma(c, gira((comp / 2, 2.35, -.14), g))], .05, 5)
m.cerca(tapume)

# ---- roda-gigante ------------------------------------------------------------------------
for z in (RZ - 1.6, RZ + 1.6):
    for s in (-1, 1): m.tubo("ferrugem", [(RX + s * 6.0, -.5, z + (z - RZ)), (RX, RY, z)], .34, 6)
    m.tubo("ferro", [(RX - 3.1, RY * .5, z + (z - RZ) * .5), (RX + 3.1, RY * .5, z + (z - RZ) * .5)], .16, 5)
m.tubo("ferro", [(RX, RY, RZ - 2.2), (RX, RY, RZ + 2.2)], .5, 6)
n = 14
for z in (RZ - 1.1, RZ + 1.1):
    for r, g, k in ((RR, .16, 28), (RR * .82, .10, 28), (RR * .22, .2, 14)): m.tubo("roda_rosa" if r == RR else "roda_ferrugem", [(RX + math.cos(TAU * i / k) * r, RY + math.sin(TAU * i / k) * r, z) for i in range(k)], g, 4, True)
    for i in range(n):
        a, b = TAU * i / n, TAU * (i + .5) / n; o = lambda r, t: (RX + math.cos(t) * r, RY + math.sin(t) * r, z)
        m.tubo("roda_ferro", [o(1.2, a), o(RR, a)], .09, 4); m.tubo("roda_ferro", [o(RR * .82, a), o(RR, b), o(RR * .82, TAU * (i + 1) / n)], .06, 4)
for i in range(56):
    if random.random() < .35: continue
    a = TAU * i / 56; m.caixa("roda_lampada", (RX + math.cos(a) * RR, RY + math.sin(a) * RR - .14, RZ + 1.32), (.26, .26, .12))
for i in range(5):
    a = TAU * i / 5 + .3; m.tubo("roda_lampada", [(RX + math.cos(a) * 1.6, RY + math.sin(a) * 1.6, RZ + 1.3), (RX + math.cos(a) * 6.4, RY + math.sin(a) * 6.4, RZ + 1.3)], .07, 4)
for i in range(n):
    if i == 4: continue
    a = TAU * i / n; o = (math.cos(a) * RR, math.sin(a) * RR); m.marca = o
    m.tubo("cabine_ferro", [(RX + o[0], RY + o[1], RZ - 1.1), (RX + o[0], RY + o[1], RZ + 1.1)], .08, 5); cabine(("cabine_rosa", "cabine_verde", "cabine_amarelo")[i % 3], (RX + o[0], RY + o[1] - .5, RZ), 1.12)
m.marca = (0, 0)

# ---- montanha-russa em volta, partida no meio ------------------------------------------------
pts = []
for i in range(64):
    t = i / 63
    if t < .55: k = t / .55; p_ = (31.0, 0, -30 + 58 * k)
    else: k = (t - .55) / .45; a = k * TAU / 4 * 1.0; p_ = (31.0 - (1 - math.cos(a)) * 14 - max(0, k - .5) * 22, 0, 28 + math.sin(a) * 9)
    y = 7.6 + 5.2 * math.sin(t * 13.0) * (1 - .35 * t) + 2.2 * math.sin(t * 5)
    pts.append((p_[0], max(3.2, y), p_[2]))
rumos = [unit(menos(pts[min(i + 1, 63)], pts[max(i - 1, 0)])) for i in range(64)]
pts = [(q, unit((d[2], 0, -d[0]))) for q, d in zip(pts, rumos)]
for ini, fim in ((0, 40), (44, 64)):
    peda = pts[ini:fim]; trilho(peda)
    for j, (q, l) in enumerate(peda):
        ang = math.atan2(-l[2], l[0]); m.caixa("tabua2", q, (1.9, .14, .3), ang)
        if j % 2 == 0:
            for s in (-1, 1): m.tubo("tabua2", [soma(q, vezes(l, s * .7)), soma((q[0], -.4, q[2]), vezes(l, s * 1.5))], .13, 4)
            for h in (.35, .7): m.tubo("tabua2", [soma((q[0], q[1] * h, q[2]), vezes(l, -(1.5 - .8 * h))), soma((q[0], q[1] * h, q[2]), vezes(l, 1.5 - .8 * h))], .08, 4)
            if j + 2 < len(peda): q2, l2 = peda[j + 2]; m.tubo("tabua2", [soma((q[0], q[1] * .3, q[2]), vezes(l, 1.2)), soma((q2[0], q2[1] * .85, q2[2]), vezes(l2, .8))], .07, 4)

# ---- o palhaco da entrada ----------------------------------------------------------------------
PX, PZ = -28.5, 9.0; g = TAU / 4 + .12
F = lambda x, y, z=0: soma(gira((x, y, z), g), (PX, 6.6, PZ))
def disco(mat, x, y, rx, ry, z, fundo=.25, n=0): n = n or (24 if rx > 2 else 16); m.prisma(mat, [(math.cos(TAU * i / n) * rx, math.sin(TAU * i / n) * ry) for i in range(n)], fundo, F(x, y, z), g)
disco("ferro", 0, 0, 5.1, 5.3, -.3, .4); disco("pele", 0, 0, 4.9, 5.1, 0, .4)
for s in (-1, 1):
    for i in range(6): a = .15 + i * .32; disco("cabelo", s * (4.4 + .5 * math.cos(a)), .2 + i * .82, 1.35, 1.25, -.1 - i * .03, .7, 11)
    disco("verde", s * 1.9, 1.5, 1.25, 1.75, .28, .1); disco("preto", s * 1.9, 1.35, .88, 1.05, .36, .1); disco("olho", s * 1.75, 1.3, .34, .42, .44, .1); m.prisma("preto", [(-1.1, 0), (1.1, .5), (1.0, .85), (-1.1, .42)] if s < 0 else [(-1.1, .5), (1.1, 0), (1.1, .42), (-1.0, .85)], .12, F(s * 1.9, 3.1, .3), g)
    disco("rosa", s * 3.3, -.9, .85, .8, .28, .1)
m.rolo("vermelho", [F(0, .1, .2), F(0, .1, .7), F(0, .1, 1.2), F(0, .1, 1.45)], [1.0, 1.05, .75, .2], 12)
boca = [(-3.6, -1.1), (-2.5, -1.75), (0, -2.05), (2.5, -1.75), (3.6, -1.1), (3.3, -2.9), (2.2, -4.3), (0, -4.9), (-2.2, -4.3), (-3.3, -2.9)]
m.prisma("vermelho", list(reversed(boca)), .16, F(0, 0, .3), g); m.prisma("preto", [(x * .82, -2.15 + (y + 2.05) * .82 - .22) for x, y in reversed(boca)], .16, F(0, 0, .42), g)
for i in range(9):
    if i in (2, 6): continue
    x = -2.4 + i * .6; y = -2.12 - .06 * (4 - abs(i - 4)); m.prisma("branco", [(x - .26, y - .72 + abs(i - 4) * .06), (x + .26, y - .72 + abs(i - 4) * .06), (x + .28, y + .12), (x - .28, y + .12)], .16, F(0, 0, .55), g)
m.prisma("listra2", [(-2.6, 4.4), (2.6, 4.4), (.5, 9.4), (.1, 9.4)], .5, F(0, 0, .1), g); disco("ouro", .3, 9.6, .62, .62, .1, .6, 12)
for x in (-6.4, 6.4): m.caixa("listra", menos(F(x, 0), (0, 7.0, 0)), (1.4, 11.5, 1.4), g); m.cilindro("ouro", F(x, 4.5), 1.0, 1.4, 8, r2=.1)
for x in (-3, 3): m.tubo("ferro", [F(x, 0, -.6), menos(F(x, 0, -3), (0, 7, 0))], .2, 5)
m.luz(F(0, 0, 4.4), (1, .62, .3), 3.0, 11)

# ---- fundo: tenda de circo, arvores secas e morros ------------------------------------------------
def tenda(x, z, r, h):
    n = 16
    for i in range(n):
        a, b = TAU * i / n, TAU * (i + 1) / n; q = lambda rr, t, y: (x + math.cos(t) * rr, y, z + math.sin(t) * rr); k = "vermelho" if i % 2 else "creme"
        m.poe(k, [q(r, a, -.5), q(r, b, -.5), q(r, b, h * .42), q(r, a, h * .42)], [(3, 2, 1, 0)]); m.poe(k, [q(r * 1.06, a, h * .40), q(r * 1.06, b, h * .40), q(r * .45, b, h * .66), q(r * .45, a, h * .66)], [(3, 2, 1, 0)]); m.poe(k, [q(r * .45, a, h * .66), q(r * .45, b, h * .66), (x, h, z)], [(2, 1, 0)])
    m.tubo("ferro", [(x, h - .3, z), (x, h + 2.6, z)], .1); m.poe("vermelho", [(x, h + 2.5, z), (x, h + 1.4, z), (x + 2.2, h + 1.9, z)], [(0, 1, 2), (2, 1, 0)])
tenda(-24, -36, 10.5, 13); tenda(-46, 34, 9, 10)
def seca(x, z, h):
    m.rolo("tronco", [(x, -.5, z), (x + .3, h * .5, z), (x - .1, h, z + .3)], [.42, .28, .05], 6)
    for i in range(8):
        a, y = random.uniform(0, TAU), h * random.uniform(.4, .92); c = h * random.uniform(.18, .36); p1 = (x + math.cos(a) * c * .6, y + c * .45, z + math.sin(a) * c * .6); m.rolo("tronco", [(x + .1, y, z), p1, (x + math.cos(a) * c, y + c * 1.1, z + math.sin(a) * c)], [.13, .08, .02], 5)
for x, z, h in ((-27, -8, 9), (-29, -15, 12), (26, -23, 10), (-14, -26, 9), (-25, 24, 11), (8, 27, 9), (-8, 26, 12), (27, 17, 7)): seca(x, z, h)
for i in range(70):
    a = TAU * i / 70 + random.uniform(-.03, .03); d = random.uniform(48, 72); h = random.uniform(5, 11); x, z = math.cos(a) * d, math.sin(a) * d
    m.cilindro("arvore", (x, -.5, z), random.uniform(2.6, 4), h, 7, r2=.3)
for i in range(18): a = TAU * i / 18; m.cilindro("morro", (math.cos(a) * 112, -2, math.sin(a) * 112), random.uniform(24, 34), random.uniform(10, 20), 8, r2=5, giro=a)

m.ceu = dict(alto=(.10, .19, .20), meio=(.27, .42, .34), baixo=(.86, .74, .38), nuvem=(.50, .56, .40), nuvem_sombra=(.24, .34, .30), nublado=.62, astro_onde=("v", (.55, .20, -1.0)), astro_raio=.13, astro_cor=(1.0, .93, .66), astro_mancha=(1.0, .86, .52))
m.ar = dict(ambient_light_color=(.56, .66, .56), ambient_light_energy=.72, fog_enabled="true", fog_mode=1, fog_light_color=(.60, .60, .38), fog_depth_begin=24.0, fog_depth_end=125.0, fog_density=.72, fog_sky_affect=0.0, glow_enabled="true", glow_intensity=.5, glow_bloom=.03, glow_hdr_threshold=1.0)
m.sol = dict(rumo=(-34, 151, 0), light_color=(1.0, .86, .58), light_energy=1.15)
m.clima = "cinzas"
# Frestas mais estreitas que um corpo ficam cheias, so nas regras.
for c, t in [((6.4, 0, -13.45), (.9, 1.0, .7)),
    ((15.9, .3, -2.6), (1.9, .62, .7))]:
    m.bloco(c, t)
m.grava(limpa=True)
