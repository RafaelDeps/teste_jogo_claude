"""Barracao de escola de samba, de noite: onca, serpente de fogo, trono de penas com elevador e um pandeiro do tamanho de um palco."""
import math, os, random, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from oficina import *

m = Mapa("barracao", "Barracão", (23, 20), [(-4.4, 0, 2.0), (4.4, 0, 2.0), (-20.6, 0, -1.0), (20.8, 0, -1.0), (1.0, 0, -16.6), (1.0, 0, 16.6)], tem_chao=True, alto=13.0, semente=21); m.leve = True
m.tinta("chao", (.50, .41, .40), (.41, .33, .34), 6); m.tinta("rua", (.21, .19, .25), (.17, .15, .21), 6); m.tinta("respingo_a", (.92, .18, .46)); m.tinta("respingo_b", (.98, .68, .14)); m.tinta("respingo_c", (.10, .66, .58)); m.tinta("respingo_d", (.93, .89, .82))
m.tinta("tijolo", (.55, .27, .22), (.43, .20, .20), 2); m.tinta("reboco", (.71, .55, .47), (.56, .41, .39), 1); m.tinta("zinco", (.40, .39, .47), (.45, .26, .20), 5); m.tinta("ferro", (.17, .15, .20)); m.tinta("ferro2", (.31, .29, .36), (.40, .24, .20), 1)
m.tinta("onca", (.97, .61, .14), (.90, .47, .10), 9); m.tinta("pinta", (.20, .09, .09)); m.tinta("miolo", (.80, .38, .09)); m.tinta("focinho", (.98, .89, .72), (.92, .78, .58), 9); m.tinta("nariz", (.86, .28, .34)); m.tinta("boca", (.52, .08, .16))
m.tinta("escama", (.88, .17, .11), (.97, .47, .10), 10, escala=.55); m.tinta("barriga", (.99, .78, .30), (.96, .62, .18), 9); m.tinta("chama_a", (1.0, .72, .12)); m.tinta("chama_b", (.98, .36, .10))
m.tinta("rosa", (.93, .16, .47), (.76, .10, .40), 9); m.tinta("turquesa", (.07, .66, .59), (.05, .52, .50), 9); m.tinta("laranja", (.98, .47, .12), (.86, .34, .09), 9); m.tinta("roxo", (.45, .16, .55), (.35, .11, .45), 9); m.tinta("verde", (.36, .68, .22), (.25, .54, .18), 9)
m.tinta("ouro", (.97, .72, .20), (.80, .48, .12), 1); m.tinta("ouro2", (1.0, .83, .36)); m.tinta("creme", (.96, .90, .76), (.88, .79, .62), 1); m.tinta("listra", (.93, .16, .47), (.98, .90, .74), 10, escala=.9); m.tinta("listra2", (.07, .62, .56), (.98, .72, .20), 10, escala=1.1)
m.tinta("tabua", (.63, .45, .29), (.50, .34, .22), 4); m.tinta("tabua2", (.47, .32, .25), (.37, .24, .20), 4); m.tinta("couro", (.97, .91, .79), (.93, .84, .69), 9); m.tinta("isopor", (.93, .93, .96), (.84, .84, .91), 1); m.tinta("preto", (.10, .08, .12)); m.tinta("lona", (.30, .42, .36), (.24, .34, .31), 9)
m.tinta("lampada", (1, .84, .48), brilho=1.5, sem_sombra=True); m.tinta("lampada_a", (1, .80, .38), brilho=1.5, pisca=1.0, sorteio=.1, sem_sombra=True); m.tinta("lampada_b", (1, .42, .66), brilho=1.4, pisca=1.0, sorteio=.45, sem_sombra=True); m.tinta("lampada_c", (.45, 1, .80), brilho=1.3, pisca=1.0, sorteio=.8, sem_sombra=True)
m.tinta("olho", (.55, 1, .30), brilho=1.5, sem_sombra=True); m.tinta("olho2", (1, .95, .45), brilho=1.7, sem_sombra=True); m.tinta("vidro", (.66, .62, .86), brilho=.5, sem_sombra=True)
for i, k in enumerate(((.62, .30, .28), (.26, .50, .48), (.72, .50, .24), (.52, .32, .52), (.70, .58, .50))): m.tinta("casa%d" % i, vezes(k, .62), (1.0, .76, .36), 8, escala=.62, sorteio=.13 + i * .19, brilho=.9)
m.tinta("morro", (.17, .19, .24), (.13, .15, .21), 9); m.tinta("poste", (1, .74, .40), brilho=1.4, sem_sombra=True)
LUZES = ("lampada_a", "lampada_b", "lampada_c")


# ---- ajudas ---------------------------------------------------------------------
def lampadas(pts, r=.09, so=None):
    for i, p in enumerate(pts): m.cilindro(so or LUZES[i % 3], menos(p, (0, r, 0)), r, r * 1.8, 5)


def fila(a, b, n): return [tuple(a[k] + (b[k] - a[k]) * i / (n - 1) for k in range(3)) for i in range(n)]


def varal(a, b, n, cai, luzes=False):
    pts = [tuple(a[k] + (b[k] - a[k]) * t - (cai * math.sin(math.pi * t) if k == 1 else 0) for k in range(3)) for t in (i / n for i in range(n + 1))]
    m.tubo("ferro", pts, .025, 4)
    if luzes: lampadas([menos(p, (0, .16, 0)) for p in pts[1:-1]], .1); return
    g = math.atan2(-(b[2] - a[2]), b[0] - a[0])
    for i, p in enumerate(pts[1:-1]):
        q = [soma(p, gira(v, g)) for v in ((-.27, 0, 0), (.27, 0, 0), (.27, -.62, 0), (0, -.38, 0), (-.27, -.62, 0))]
        m.poe(("rosa", "ouro", "turquesa", "laranja", "creme")[i % 5], q, [(0, 1, 2, 3, 4), (4, 3, 2, 1, 0)])


def pena(mat, base, ang, comp, larg, z, miolo="ouro2"):
    """Pluma chapada, de frente para +z, saindo de `base` (x, y) no angulo `ang`."""
    c, s = math.cos(ang), math.sin(ang); q = lambda u, v, w: (base[0] + c * u - s * v, base[1] + s * u + c * v, z + w)
    perfil = [(0, .10), (.30, .32), (.62, .50), (.82, .46), (.95, .24)]
    v = [q(comp * u, larg * w, 0) for u, w in perfil] + [q(comp, 0, 0)] + [q(comp * u, -larg * w, 0) for u, w in reversed(perfil)]
    n = len(v); m.poe(mat, v, [tuple(reversed(range(n))), tuple(range(n))])
    o = [q(comp * (.80 + .11 * math.cos(TAU * i / 7)), larg * .27 * math.sin(TAU * i / 7), .03) for i in range(7)]; m.poe(miolo, o, [tuple(range(7)), tuple(reversed(range(7)))])
    m.poe(miolo, [q(0, .04, .02), q(0, -.04, .02), q(comp * .7, 0, .02)], [(1, 2, 0), (0, 2, 1)])


def eixo(pts, i):
    d = unit(menos(pts[min(i + 1, len(pts) - 1)], pts[max(i - 1, 0)])); l = unit(cruz(d, (0, 1, 0) if abs(d[1]) < .95 else (0, 0, 1))); return d, l, cruz(l, d)


def pintas(pts, raios, quantas, r=.27, de=-.35, ate=math.pi + .35):
    """Rosetas da onca espalhadas pelo lado de cima de um corpo feito com `rolo`."""
    for j in range(quantas):
        f = (j + .5) / quantas * (len(pts) - 1.02); i = int(f); t = f - i; a = de + (ate - de) * ((j * .618 + random.uniform(-.06, .06)) % 1)
        d, l, k = eixo(pts, i); ra, rb = (raios[i], raios[min(i + 1, len(raios) - 1)]); A = ra[0] + (rb[0] - ra[0]) * t; B = ra[1] + (rb[1] - ra[1]) * t
        c = tuple(pts[i][q] + (pts[i + 1][q] - pts[i][q]) * t for q in range(3)); p = soma(c, soma(vezes(l, math.cos(a) * A), vezes(k, math.sin(a) * B)))
        n = unit(soma(vezes(l, math.cos(a) / A), vezes(k, math.sin(a) / B))); u = d; w = unit(cruz(n, u)); rr = r * random.uniform(.75, 1.15)
        for mat, k2, fora, m2 in (("pinta", 1, .035, 7), ("miolo", .5, .05, 5)):
            v = [soma(soma(p, vezes(n, fora)), soma(vezes(u, math.cos(TAU * q / m2) * rr * k2 * 1.25), vezes(w, math.sin(TAU * q / m2) * rr * k2))) for q in range(m2)]
            m.poe(mat, v, [tuple(range(m2)), tuple(reversed(range(m2)))])


def saia(c, t, alto, mat_a, mat_b, lamp=True):
    """Babado em volta de um carro: gomos alternados, friso dourado e lampadas na frente e dos lados."""
    x, z = t[0] / 2, t[1] / 2
    for a, b, g in (((-x, z), (x, z), 0), ((x, z), (x, -z), TAU / 4), ((-x, -z), (-x, z), -TAU / 4)):
        comp = math.dist(a, b); n = max(4, round(comp / 1.0))
        for i in range(n):
            p, q = (tuple(a[k] + (b[k] - a[k]) * (i + d) / n for k in range(2)) for d in (0, 1)); meio = ((p[0] + q[0]) / 2, (p[1] + q[1]) / 2); fora = gira((0, 0, .1), g)
            v = [(c[0] + e[0] + fora[0] * f, c[1] + y, c[2] + e[1] + fora[2] * f) for e, y, f in ((p, alto - .12, .3), (q, alto - .12, .3), (q, .30, 1), (meio, .06, 1.4), (p, .30, 1))]
            m.poe(mat_a if i % 2 else mat_b, v, [(4, 3, 2, 1, 0)])
            if lamp and i % 2 == 0: lampadas([(c[0] + meio[0] + fora[0], c[1] + alto - .28, c[2] + meio[1] + fora[2])], .1)
        f = gira((0, 0, .04), g); m.caixa("ouro", (c[0] + (a[0] + b[0]) / 2 + f[0], c[1] + alto - .14, c[2] + (a[1] + b[1]) / 2 + f[2]), (comp + .14, .15, .12), g)


def tubo_bloco(pts, r, fino=.92):
    """Blocos das regras acompanhando um corpo curvo."""
    for a, b in zip(pts, pts[1:]):
        dx, dz = b[0] - a[0], b[2] - a[2]; comp = math.hypot(dx, dz); y0, y1 = min(a[1], b[1]) - r * fino, max(a[1], b[1]) + r * fino * .9
        y0 = max(y0, 0.0) if y0 > .5 else 0.0
        m.bloco(((a[0] + b[0]) / 2, y0, (a[2] + b[2]) / 2), (comp + r * .9, y1 - y0, r * 2 * fino), math.atan2(-dz, dx))


# ---- chao --------------------------------------------------------------------------
m.caixa("rua", (0, -.62, 0), (200, .5, 200)); m.caixa("chao", (0, -.4, 0), (47, .4, 41))
for i in range(34):
    # Pingo e poca de tinta seca.
    x, z, r = random.uniform(-21, 21), random.uniform(-18, 18), random.choice((.2, .3, .5, .9)); n = 9; ks = [random.uniform(.65, 1.15) for _ in range(n)]
    m.poe("respingo_" + "abcd"[i % 4], [(x + math.cos(TAU * j / n) * r * ks[j], .012 + i * .0005, z + math.sin(TAU * j / n) * r * ks[j]) for j in range(n)], [tuple(reversed(range(n)))])
for x in (-5.6, 5.6):
    for i in range(11): m.caixa("respingo_b", (x, 0, 17.6 - i * 3.4), (.16, .012, 1.7))

# ---- paredes, portao e vigas ----------------------------------------------------------
def parede(c, comp, g):
    f = lambda x, y, z: soma(c, gira((x, y, z), g)); atras = c[2] > 1
    trechos = ((-comp / 2 - .4, -7.5), (7.5, comp / 2 + .4)) if atras else ((-comp / 2 - .4, comp / 2 + .4),)
    for a, b in trechos:
        w, mx = b - a, (a + b) / 2; m.caixa("tijolo", f(mx, 0, -.3), (w, 2.7, .5), g); m.caixa("ouro", f(mx, 2.7, -.28), (w, .16, .6), g); m.caixa("reboco", f(mx, 2.86, -.34), (w, 5.6, .42), g); m.caixa("zinco", f(mx, 8.46, -.34), (w, 2.2, .3), g)
    n = round(comp / 7.6)
    for i in range(n + 1):
        x = -comp / 2 + comp * i / n
        if atras and abs(x) < 7: continue
        m.caixa("ferro2", f(x, 0, -.12), (.46, 10.6, .3), g)
    if atras: return
    for i in range(n):
        x = -comp / 2 + comp * (i + .5) / n
        m.caixa("vidro", f(x, 6.5, -.14), (4.4, 1.2, .08), g); m.caixa("ferro", f(x, 6.36, -.1), (4.7, .14, .16), g); m.caixa("ferro", f(x, 7.7, -.1), (4.7, .14, .16), g)
        for k in (-1.1, 0, 1.1): m.caixa("ferro", f(x + k, 6.5, -.09), (.09, 1.2, .08), g)
m.cerca(parede)
# Porta de enrolar aberta, com grade de avenida na frente.
m.caixa("zinco", (0, 7.6, 20.1), (15.6, 3.1, .6)); m.tubo("ferro2", [(-7.6, 7.5, 19.8), (7.6, 7.5, 19.8)], .42, 8); m.caixa("rosa", (0, 8.3, 19.75), (9.6, 1.9, .1)); m.texto("creme", "DISPERSÃO", (0, 9.25, 19.6), 1.3, math.pi, .14)
for i in range(6):
    x = -6.25 + i * 2.5; z = 20.0
    m.tubo("ouro", [(x - 1.1, 0, z), (x - 1.1, 1.25, z), (x + 1.1, 1.25, z), (x + 1.1, 0, z)], .05, 5); m.tubo("ouro", [(x - 1.1, .3, z), (x + 1.1, .3, z)], .04, 4)
    for k in range(5): m.tubo("ouro", [(x - .73 + k * .36, .3, z), (x - .73 + k * .36, 1.25, z)], .025, 4)
for z in (-15.5, -5.2, 5.2, 15.5):
    m.tubo("ferro2", [(-23, 11.4, z), (23, 11.4, z)], .12, 5); m.tubo("ferro2", [(-23, 10.1, z), (23, 10.1, z)], .12, 5)
    for i in range(16): x = -23 + i * 46 / 16; m.tubo("ferro2", [(x, 10.1, z), (x + 23 / 16, 11.4, z), (x + 46 / 16, 10.1, z)], .06, 4)
    for x in (-13.5, 0, 13.5):
        m.tubo("ferro", [(x, 10.1, z), (x, 9.2, z)], .04, 4); m.cilindro("lona", (x, 8.75, z), .72, .5, 10, r2=.16); m.cilindro("lampada", (x, 8.7, z), .5, .08, 10)
for x in (-11.5, 11.5): m.tubo("ferro2", [(x, 11.4, -20), (x, 11.4, 20)], .1, 4)
varal((-22.6, 8.6, -5.2), (22.6, 8.8, 5.2), 34, 1.5); varal((-22.6, 8.8, 15.5), (22.6, 8.6, -15.5), 34, 1.6); varal((-22.6, 9.4, 5.2), (0, 9.4, 15.5), 18, 1.1, True); varal((22.6, 9.4, 5.2), (0, 9.4, 15.5), 18, 1.1, True)

# ---- carro da onca --------------------------------------------------------------------
OX, OZ = -11.5, -10.0
m.solido("tabua", (OX, 0, OZ), (15, 1.2, 8)); saia((OX, 0, OZ), (15, 8), 1.2, "verde", "turquesa")
m.solido("tabua", (OX - 3.6, 1.2, OZ), (7.8, 1.3, 6.6)); saia((OX - 3.6, 1.2, OZ), (7.8, 6.6), 1.3, "laranja", "rosa")
for x, z in ((-18.4, -13.4), (-18.4, -6.6), (-5.0, -13.3)):
    # Folhagem de papel.
    for k in range(7):
        a = TAU * k / 7 + x; h = random.uniform(1.5, 2.4); y = 1.2; p = [(x, y, z), (x + math.cos(a) * h * .45, y + h * .8, z + math.sin(a) * h * .45), (x + math.cos(a) * h * .95, y + h * .62, z + math.sin(a) * h * .95)]; l = gira((.24, 0, 0), -a + TAU / 4)
        m.poe(("verde", "turquesa")[k % 2], [p[0], soma(p[1], l), p[2], menos(p[1], l)], [(0, 1, 2, 3), (3, 2, 1, 0)])
corpo = [(-17.6, 3.9, OZ), (-16.6, 4.1, OZ), (-14.8, 4.15, OZ), (-12.8, 4.05, OZ), (-11.0, 4.2, OZ), (-9.6, 4.6, OZ), (-8.9, 4.9, OZ)]; rc = [(.7, .8), (1.45, 1.55), (1.5, 1.5), (1.4, 1.4), (1.6, 1.7), (1.25, 1.35), (.9, .95)]
m.rolo("onca", corpo, rc, 14); pintas(corpo, rc, 74, .3)
m.bloco((-14.4, 2.5, OZ), (6.4, 3.05, 2.8)); m.bloco((-10.4, 2.5, OZ), (2.2, 3.4, 2.8))
for s in (-1, 1):
    coxa = [(-15.4, 3.9, OZ + s * 1.3), (-15.9, 3.2, OZ + s * 1.75), (-14.6, 2.85, OZ + s * 1.95), (-13.2, 2.8, OZ + s * 1.95)]; rx = [(.95, 1.0), (.95, .9), (.5, .42), (.46, .36)]
    m.rolo("onca", coxa, rx, 9); pintas(coxa[:3], rx[:3], 9, .2); m.bloco((-14.9, 2.5, OZ + s * 1.95), (3.8, .95, 1.1))
    frente = [(-10.9, 4.2, OZ + s * 1.25), (-10.0, 2.9, OZ + s * 1.65), (-8.8, 1.75, OZ + s * 1.75), (-6.6, 1.62, OZ + s * 1.75)]; rf = [(.75, .95), (.62, .72), (.5, .5), (.56, .44)]
    m.rolo("onca", frente, rf, 9); pintas(frente[1:], rf[1:], 10, .19)
    m.rolo("onca", [(-6.9, 1.62, OZ + s * 1.75), (-6.0, 1.6, OZ + s * 1.75), (-5.75, 1.55, OZ + s * 1.75)], [(.62, .46), (.60, .42), (.3, .25)], 9)
    for k in (-1, 0, 1): m.rolo("creme", [(-5.95, 1.52, OZ + s * 1.75 + k * .33), (-5.45, 1.34, OZ + s * 1.75 + k * .36)], [.11, .01], 5)
    m.bloco((-7.6, 1.2, OZ + s * 1.75), (3.8, .88, 1.15)); m.bloco((-10.0, 1.2, OZ + s * 1.65), (1.6, 2.4, 1.2))
m.bloco((-10.4, 1.2, OZ), (1.2, 1.3, 2.4))
rabo = [(-17.6, 4.0, OZ), (-18.3, 4.6, OZ + .5), (-18.7, 5.7, OZ + 1.0), (-18.5, 6.9, OZ + 1.0), (-17.8, 7.7, OZ + .6), (-17.0, 7.8, OZ + .2)]; m.rolo("onca", rabo, [(.34, .34), (.34, .34), (.32, .32), (.32, .32), (.36, .36), (.12, .12)], 8); pintas(rabo, [(.34, .34)] * 6, 12, .16, 0, TAU)
# Cabeca que respira. Medidas a partir da base do bloco.
c = m.bloco((-7.9, 3.5, OZ), (2.9, 2.9, 3.0), balanca=(0, .28, 0), periodo=260); m.no = "movel%d" % c
cr = [(-1.45, 1.35, 0), (-.9, 1.5, 0), (-.1, 1.62, 0), (.6, 1.5, 0), (1.0, 1.35, 0)]; rr = [(.85, .9), (1.35, 1.3), (1.5, 1.38), (1.2, 1.1), (.75, .7)]
m.rolo("onca", cr, rr, 14); pintas(cr[:4], rr[:4], 20, .2, .5, math.pi - .5)
m.rolo("focinho", [(.55, 1.2, 0), (1.25, 1.2, 0), (1.85, 1.12, 0), (2.02, 1.05, 0)], [(.95, .62), (.86, .55), (.68, .42), (.35, .2)], 12); m.rolo("onca", [(.5, 1.75, 0), (1.2, 1.68, 0), (1.8, 1.42, 0)], [(.5, .3), (.42, .24), (.36, .16)], 8); m.rolo("nariz", [(1.72, 1.45, 0), (2.02, 1.38, 0), (2.1, 1.28, 0)], [(.34, .2), (.38, .2), (.14, .08)], 8)
m.rolo("boca", [(.5, .72, 0), (1.3, .66, 0), (1.75, .66, 0)], [(.82, .3), (.72, .26), (.45, .16)], 10); m.rolo("focinho", [(.1, .42, 0), (.9, .30, 0), (1.55, .30, 0), (1.8, .38, 0)], [(.9, .34), (.8, .26), (.58, .2), (.25, .1)], 10); m.rolo("rosa", [(.6, .62, 0), (1.3, .58, 0), (1.85, .5, 0), (2.05, .3, 0)], [(.4, .1), (.4, .1), (.32, .08), (.1, .04)], 8)
for s in (-1, 1):
    for x, z, h, y, b in ((1.72, .42, -.55, .92, .13), (1.35, .66, -.3, .84, .09), (1.6, .36, .42, .44, .11), (1.2, .62, .24, .42, .08)): m.rolo("creme", [(x, y, s * z), (x + .06, y + h, s * z)], [b, .012], 6)
    m.rolo("pinta", [(.72, 1.86, s * .72), (1.08, 1.72, s * .60)], [(.38, .30), (.24, .2)], 8); m.rolo("olho", [(.86, 1.86, s * .74), (1.18, 1.74, s * .64)], [(.26, .21), (.12, .1)], 8); m.rolo("pinta", [(1.12, 1.78, s * .68), (1.24, 1.73, s * .63)], [(.05, .15), (.03, .1)], 6)
    m.rolo("onca", [(-.55, 2.5, s * .95), (-.5, 3.0, s * 1.15), (-.5, 3.25, s * 1.2)], [(.46, .24), (.36, .18), (.1, .06)], 8); m.rolo("nariz", [(-.36, 2.62, s * .98), (-.33, 2.98, s * 1.13)], [(.28, .12), (.14, .06)], 6)
    for k in range(3): m.tubo("creme", [(1.6, 1.12 - k * .14, s * .6), (1.9, 1.2 - k * .2, s * 1.5), (1.8, 1.05 - k * .34, s * 2.2)], .028, 4)
for k in range(5): m.poe("ouro2" if k % 2 else "rosa", [(-.2, 2.75, -.5 + k * .25 - .14), (-.2, 2.75, -.5 + k * .25 + .14), (-.35, 3.7 - abs(k - 2) * .28, (-.5 + k * .25) * 1.5)], [(0, 1, 2), (2, 1, 0)])
m.no = "fixo"; m.luz((-5.4, 4.6, OZ + 2.6), (1, .72, .36), 2.4, 10)

# ---- trono de penas com elevador -----------------------------------------------------------
TX, TZ = 12.0, -15.5
m.solido("tabua2", (TX, 0, TZ), (12, 1.2, 9)); saia((TX, 0, TZ), (12, 9), 1.2, "rosa", "ouro")
e = m.bloco((TX, -2.7, TZ + .6), (4.4, 6.0, 4.4), redondo=True, balanca=(0, 1.8, 0), periodo=480); m.no = "movel%d" % e
for i, y in enumerate((1.0, 2.35, 3.7, 5.05)): m.cilindro("listra" if i % 2 else "roxo", (0, y, 0), 2.12, 1.0 if i < 3 else .8, 24); m.cilindro("ouro", (0, y + (1.0 if i < 3 else .8), 0), 2.2, .35 if i < 3 else .15, 24)
estrela = [(math.cos(TAU * i / 10 - TAU / 4) * (1.75 if i % 2 == 0 else .75), 6.012, math.sin(TAU * i / 10 - TAU / 4) * (1.75 if i % 2 == 0 else .75)) for i in range(10)]; m.cilindro("creme", (0, 5.99, 0), 2.0, .012, 24); m.poe("rosa", estrela, [tuple(reversed(range(10)))])
lampadas([(math.cos(TAU * i / 16) * 2.24, 5.78, math.sin(TAU * i / 16) * 2.24) for i in range(16)], .1); m.no = "fixo"
FZ = TZ - 4.1
for fila_, n, comp, larg, z in ((0, 17, 6.6, 1.35, -.18), (1, 14, 5.2, 1.25, 0), (2, 11, 3.7, 1.15, .18)):
    for i in range(n): pena(("rosa", "laranja", "turquesa", "roxo")[(i + fila_) % 4] if fila_ != 1 else ("ouro", "rosa")[i % 2], (TX, 2.3), math.pi * (i + .5) / n, comp * (1 - .12 * abs(math.cos(math.pi * (i + .5) / n))), larg, FZ + z)
# O sol de papel no meio do leque.
for i in range(12): a = TAU * i / 12; m.poe("ouro2" if i % 2 else "laranja", [(TX + math.cos(a + d) * r, 3.0 + math.sin(a + d) * r, FZ + .34) for d, r in ((-.2, 1.25), (.2, 1.25), (0, 2.2))], [(0, 1, 2), (2, 1, 0)])
m.rolo("ouro", [(TX, 3.0, FZ + .2), (TX, 3.0, FZ + .55), (TX, 3.0, FZ + .8)], [1.42, 1.25, .5], 14)
for s in (-1, 1): m.rolo("preto", [(TX + s * .48, 3.28, FZ + .6), (TX + s * .46, 3.27, FZ + .84)], [(.27, .15), (.18, .08)], 8); m.tubo("laranja", [(TX + s * .18, 3.52, FZ + .84), (TX + s * .5, 3.72, FZ + .8), (TX + s * .82, 3.55, FZ + .68)], .07, 5)
m.rolo("ouro2", [(TX, 3.35, FZ + .8), (TX, 2.95, FZ + 1.04), (TX, 2.82, FZ + .84)], [.09, .17, .1], 7); m.rolo("rosa", [(TX - .5, 2.44, FZ + .74), (TX, 2.3, FZ + .88), (TX + .5, 2.44, FZ + .74)], [.04, .13, .04], 6)
for w, y, h in ((11.6, 1.2, 3.4), (9.6, 4.6, 1.9), (6.4, 6.5, 1.9)): m.bloco((TX, y, FZ), (w, h, .8))
for s in (-1, 1):
    x = TX + s * 5.2; m.tambor("listra", (x, 1.2, TZ + 3.7), .9, 2.6, 12); m.cilindro("ouro", (x, 3.8, TZ + 3.7), .55, .2, 12); m.cilindro("ouro", (x, 1.2, TZ + 3.7), .56, .22, 12)
    for i in range(7): pena(("rosa", "ouro", "turquesa")[i % 3], (x, 3.9), math.pi * (.12 + .76 * i / 6), 1.9, .5, TZ + 3.7 + (i % 2) * .08)
m.luz((TX, 7.2, TZ + 3.6), (1, .48, .66), 2.6, 11)

# ---- serpente de fogo --------------------------------------------------------------------------
SZ = 8.6; R = .74
def lombo(t):
    """t de 0 a 3: tres curvas saindo do chao."""
    k = t % 1 if t < 3 else 1; return (6.6 + t * 4.7, .1 + 2.95 * math.sin(math.pi * k) ** .8, SZ + 1.3 * math.sin(t * 2.1))
for a in range(3):
    pts = [lombo(a + min(i / 10, .9999)) for i in range(11)]; pts[0] = (pts[0][0], -.3, pts[0][2]); pts[-1] = (pts[-1][0], -.3, pts[-1][2]); gr = R * (1 - .08 * a)
    m.rolo("escama", pts, [(gr, gr)] * 11, 12); m.rolo("barriga", [menos(p, vezes(eixo(pts, i)[2], .16)) for i, p in enumerate(pts)], [(gr * .8, gr * .9)] * 11, 10); tubo_bloco([(p[0], max(p[1], .1), p[2]) for p in pts], gr)
    for i in range(1, 10):
        d, l, k = eixo(pts, i); p = soma(pts[i], vezes(k, gr * .9)); h = .75 if i % 2 else .5
        m.poe("chama_a" if i % 2 else "chama_b", [soma(p, vezes(d, -.34)), soma(p, vezes(d, .34)), soma(soma(p, vezes(k, h)), vezes(d, .3))], [(0, 1, 2), (2, 1, 0)])
for x, z, r in [(6.45, SZ, 1.25)] + [(lombo(t)[0], lombo(t)[2], 1.35) for t in (1, 2)] + [(lombo(2.9999)[0], lombo(2.9999)[2], 1.15)]:
    # Espuma pintada de brasa segurando cada pe.
    n = 14; ks = [r * random.uniform(.82, 1.12) for _ in range(n)]; a1, a2 = ([(x + math.cos(TAU * j / n) * ks[j] * k, y, z + math.sin(TAU * j / n) * ks[j] * k) for j in range(n)] for k, y in ((1, 0), (.8, .16)))
    m.poe("chama_b", a1 + a2, [(j, j + n, (j + 1) % n + n, (j + 1) % n) for j in range(n)] + [tuple(reversed(range(n, 2 * n)))])
nuca = [(6.3, -.2, SZ), (5.5, .9, SZ - .1), (5.1, 2.1, SZ - .2), (4.5, 3.1, SZ - .2), (3.6, 3.5, SZ - .2)]; m.rolo("escama", nuca, [.74, .74, .72, .74, .8], 12); m.rolo("barriga", [menos(p, vezes(eixo(nuca, i)[2], -.14)) for i, p in enumerate(nuca)], [.6, .66, .66, .62, .5], 10)
m.bloco((5.75, 0, SZ), (1.7, 1.9, 1.4)); m.bloco((5.05, 1.9, SZ - .2), (1.5, 1.7, 1.4))
hx, hy, hz = 3.0, 3.55, SZ - .2
m.rolo("escama", [(hx + 1.0, hy, hz), (hx + .3, hy + .22, hz), (hx - .6, hy + .16, hz), (hx - 1.5, hy + .02, hz), (hx - 1.85, hy - .06, hz)], [(.7, .7), (1.0, .72), (.86, .52), (.58, .34), (.2, .14)], 12); m.rolo("boca", [(hx + .3, hy - .28, hz), (hx - .7, hy - .26, hz), (hx - 1.5, hy - .24, hz)], [(.8, .2), (.68, .18), (.42, .1)], 10); m.rolo("barriga", [(hx + .6, hy - .55, hz), (hx - .4, hy - .66, hz), (hx - 1.3, hy - .72, hz), (hx - 1.55, hy - .7, hz)], [(.8, .28), (.7, .2), (.44, .14), (.15, .06)], 10)
m.bloco((hx - .25, hy - .85, hz), (3.0, 1.65, 1.8))
for s in (-1, 1):
    m.rolo("preto", [(hx - .45, hy + .5, hz + s * .56), (hx - .75, hy + .44, hz + s * .56)], [(.32, .28), (.24, .2)], 8); m.rolo("olho2", [(hx - .52, hy + .52, hz + s * .64), (hx - .86, hy + .44, hz + s * .60)], [(.23, .2), (.1, .1)], 8)
    m.rolo("ouro", [(hx + .3, hy + .7, hz + s * .5), (hx + .9, hy + 1.25, hz + s * .8), (hx + 1.6, hy + 1.45, hz + s * .85)], [.17, .12, .02], 6); m.rolo("creme", [(hx - 1.35, hy - .2, hz + s * .34), (hx - 1.42, hy - .66, hz + s * .34)], [.1, .01], 6)
    for i in range(6): a = -.5 + i * .42; q = (hx + .75, hy + .1, hz + s * .6); m.poe(("chama_a", "chama_b")[i % 2], [soma(q, (0, math.sin(a - .2) * .4, s * math.cos(a - .2) * .4)), soma(q, (0, math.sin(a + .2) * .4, s * math.cos(a + .2) * .4)), soma(q, (.7, math.sin(a) * 1.5, s * math.cos(a) * 1.35))], [(0, 1, 2), (2, 1, 0)])
    m.tubo("rosa", [(hx - 1.5, hy - .42, hz), (hx - 2.2, hy - .5, hz + s * .08), (hx - 2.7, hy - .3, hz + s * .35)], .05, 4)
ponta = lombo(2.9999); m.rolo("escama", [(ponta[0] - .1, -.2, ponta[2]), (ponta[0] + .3, .9, ponta[2]), (ponta[0] + .2, 1.8, ponta[2] + .2), (ponta[0] - .2, 2.4, ponta[2] + .3)], [.5, .36, .24, .06], 8); m.bloco((ponta[0] + .2, 0, ponta[2] + .1), (.9, 1.9, .9))
for i in range(5): a = TAU * i / 5; q = (ponta[0] - .1, 2.2, ponta[2] + .3); m.poe(("chama_a", "chama_b")[i % 2], [soma(q, (math.cos(a) * .22, 0, math.sin(a) * .22)), soma(q, (-math.sin(a) * .22, 0, math.cos(a) * .22)), soma(q, (math.cos(a) * .5, 1.2, math.sin(a) * .5))], [(0, 1, 2), (2, 1, 0)])
m.luz((9.0, 4.8, SZ + 3.0), (1, .52, .22), 2.4, 10)

# ---- pandeiro gigante ------------------------------------------------------------------------------
PX, PZ, PG = -12.5, 9.0, .5
p = m.bloco((PX, 0, PZ), (9.4, .42, 9.4), redondo=True, gira=PG); m.no = "movel%d" % p
m.cilindro("listra2", (0, 0, 0), 4.7, .36, 32); m.cilindro("ouro", (0, .36, 0), 4.7, .06, 32); m.cilindro("couro", (0, .40, 0), 4.35, .025, 32)
est = [(math.cos(TAU * i / 16) * (3.3 if i % 2 == 0 else 1.7), .43, math.sin(TAU * i / 16) * (3.3 if i % 2 == 0 else 1.7)) for i in range(16)]; m.poe("rosa", est, [tuple(reversed(range(16)))]); m.poe("ouro2", [(math.cos(TAU * i / 12) * 1.15, .436, math.sin(TAU * i / 12) * 1.15) for i in range(12)], [tuple(reversed(range(12)))])
for i in range(12):
    a = TAU * i / 12
    if i % 2: lampadas([gira((0, .30, 4.74), a)], .1); continue
    m.prisma("ouro2", [(math.cos(TAU * j / 10) * .30, .19 + math.sin(TAU * j / 10) * .17) for j in range(10)], .12, gira((0, 0, 4.74), a), a); m.prisma("laranja", [(math.cos(TAU * j / 6) * .10, .19 + math.sin(TAU * j / 6) * .07) for j in range(6)], .06, gira((0, 0, 4.82), a), a)
for k in (0, 1):
    a = TAU * k / 2 + .4; c = gira((3.1, .42, 0), a); mat = ("turquesa", "laranja")[k]; m.cilindro(mat, c, .74, 1.05, 14); m.cilindro("ouro", soma(c, (0, 0, 0)), .8, .14, 14); m.cilindro("ouro", soma(c, (0, .93, 0)), .8, .14, 14); m.cilindro("couro", soma(c, (0, 1.07, 0)), .72, .02, 14)
    for i in range(7): t = TAU * i / 7; m.tubo("creme", [soma(c, (math.cos(t) * .78, .1, math.sin(t) * .78)), soma(c, (math.cos(t + .45) * .78, .96, math.sin(t + .45) * .78))], .025, 4)
m.no = "fixo"
for k in (0, 1): c = gira((3.1, .42, 0), TAU * k / 2 + .4); m.bloco((PX + c[0], .42, PZ + c[2]), (1.6, 1.08, 1.6), redondo=True, gira=PG, pivo=(PX, .42, PZ))
m.luz((PX, 4.6, PZ + 1.0), (.52, 1, .84), 1.0, 9)

# ---- oficina ------------------------------------------------------------------------------------------
def lata(x, z, y, cor, d=.42, h=.46): m.cilindro("ferro2", (x, y, z), d / 2, h, 9); m.cilindro(cor, (x, y + h * .28, z), d / 2 + .012, h * .44, 9); m.cilindro(cor, (x, y + h, z), d / 2 - .03, .012, 9)
m.solido("isopor", (.6, 0, -8.6), (2.8, 1.1, 1.9), .15); m.solido("isopor", (.3, 1.1, -8.7), (1.7, .95, 1.4), -.2); m.solido("isopor", (-1.6, 0, -13.2), (1.7, 1.0, 1.7), .5)
m.solido("tabua", (-1.2, 0, 11.0), (3.4, .95, 1.5), .1); lata(-2.3, 10.8, .95, "respingo_a"); lata(-1.7, 11.3, .95, "respingo_b"); lata(-.4, 10.9, .95, "respingo_c"); m.caixa("creme", (-1.0, .95, 11.0), (.9, .02, .6), .4)
# Arara de fantasia.
def arara(x, z, g):
    m.onde, m.giro = (x, 0, z), g
    m.tubo("ferro", [(-1.4, 0, 0), (-1.4, 2.05, 0), (1.4, 2.05, 0), (1.4, 0, 0)], .05, 5)
    for i in range(7):
        q = -1.15 + i * .38; k = ("rosa", "ouro", "turquesa", "laranja", "creme", "roxo", "rosa")[i]; m.caixa(k, (q, .42, 0), (.3, 1.5, .62), topo=(.55, .55)); m.caixa("ouro2", (q, 1.5, 0), (.22, .1, .5))
    m.onde, m.giro = (0, 0, 0), 0.0; m.bloco((x, 0, z), (2.95, 2.1, .74), g)
arara(3.4, 13.6, -.35); arara(-20.6, -17.6, .0); arara(-3.2, -18.0, .0)
for x, z, d, h, k in ((-20.8, 16.8, 1.7, 1.25, "rosa"), (-19.0, 17.9, 1.5, 1.1, "turquesa"), (-21.4, 14.9, 1.4, 1.0, "laranja"), (19.9, 17.6, 1.4, 1.1, "verde"), (21.4, 16.4, 1.4, 1.1, "rosa")):
    m.tambor(k, (x, 0, z), d, h, 14); m.cilindro("ouro", (x, 0, z), d / 2 + .04, .14, 14); m.cilindro("ouro", (x, h - .12, z), d / 2 + .04, .14, 14); m.cilindro("couro", (x, h + .02, z), d / 2 - .04, .015, 14)
m.solido("tabua2", (22.05, 0, 2.6), (1.8, 1.0, 1.8), .1); m.solido("tabua", (22.1, 1.0, 2.6), (1.2, .8, 1.2), -.2)
m.solido("tabua2", (-21.95, 0, 3.0), (2.0, 1.1, 2.0), -.1); lata(-22.15, 2.8, 1.1, "respingo_a", .6, .6); lata(-21.45, 3.4, 1.1, "respingo_c", .5, .5)
# Escada de pintor encostada na onca.
for s in (-1, 1): m.tubo("ouro", [(-15.2 + s * .3, 0, -5.0), (-15.2 + s * .3, 4.4, -7.4)], .05, 4)
for i in range(9): t = (i + .6) / 9.6; m.tubo("ouro", [(-15.5, 4.4 * t, -5.0 - 2.4 * t), (-14.9, 4.4 * t, -5.0 - 2.4 * t)], .035, 4)

# ---- o que esta nas paredes ----------------------------------------------------------------------------
def mascara(x, y, z, g, s, cor, cor2):
    """Rosto de papel mache pendurado, com penas em cima."""
    m.onde, m.giro = (x, y, z), g
    for i in range(7): pena(("rosa", "ouro", "turquesa", "laranja")[(i + int(abs(x))) % 4], (0, .3 * s), math.pi * (.14 + .72 * i / 6), 2.0 * s, .6 * s, .02 + .03 * (i % 2))
    m.rolo(cor, [(0, 0, 0), (0, 0, .35 * s), (0, 0, .6 * s)], [(.95 * s, 1.2 * s), (.82 * s, 1.05 * s), (.3 * s, .5 * s)], 12)
    for q in (-1, 1): m.rolo("preto", [(q * .36 * s, .22 * s, .42 * s), (q * .34 * s, .22 * s, .62 * s)], [(.26 * s, .15 * s), (.15 * s, .08 * s)], 7); m.tubo(cor2, [(q * .1 * s, .5 * s, .62 * s), (q * .4 * s, .62 * s, .56 * s), (q * .68 * s, .44 * s, .4 * s)], .06 * s, 4)
    m.rolo(cor2, [(0, .2 * s, .58 * s), (0, -.2 * s, .78 * s), (0, -.3 * s, .58 * s)], [.06 * s, .15 * s, .08 * s], 6); m.rolo("nariz", [(-.36 * s, -.56 * s, .46 * s), (0, -.66 * s, .60 * s), (.36 * s, -.56 * s, .46 * s)], [.03, .13 * s, .03], 6)
    m.onde, m.giro = (0, 0, 0), 0.0
for x, k, k2 in ((-16.5, "turquesa", "ouro2"), (-7.5, "creme", "rosa"), (3.0, "laranja", "roxo"), (21.0, "roxo", "ouro2")): mascara(x, 4.55, -19.8, 0, 1.05, k, k2)
for z, k, k2 in ((-14.5, "rosa", "ouro2"), (-1.0, "creme", "turquesa"), (12.5, "verde", "laranja")): mascara(-22.8, 4.55, z, TAU / 4, 1.05, k, k2)
for z, k, k2 in ((-6.0, "laranja", "creme"), (15.0, "turquesa", "rosa")): mascara(22.8, 4.55, z, -TAU / 4, 1.05, k, k2)
m.caixa("rosa", (22.72, 3.2, 4.6), (7.4, 2.8, .12), -TAU / 4); m.texto("creme", "NOTA 10", (22.55, 4.6, 4.6), 1.7, -TAU / 4, .14); lampadas(fila((22.55, 6.1, 1.1), (22.55, 6.1, 8.1), 11), .1); lampadas(fila((22.55, 3.1, 1.1), (22.55, 3.1, 8.1), 11), .1)
m.caixa("turquesa", (-22.72, 3.2, 5.8), (6.6, 2.4, .12), TAU / 4); m.texto("ouro2", "HARMONIA", (-22.55, 4.4, 5.8), 1.15, TAU / 4, .14)
m.caixa("creme", (-15.4, 3.3, 19.72), (8.2, 1.7, .1)); m.texto("rosa", "TINTA FRESCA", (-15.4, 4.15, 19.6), .95, math.pi, .08); m.caixa("roxo", (15.4, 3.2, 19.72), (9.4, 2.7, .1)); m.texto("ouro2", "SEM ENSAIO\nNÃO TEM DESFILE", (15.4, 4.55, 19.6), .95, math.pi, .08)

# ---- la fora: rua e morro aceso ---------------------------------------------------------------------------
for i in range(84):
    x = random.uniform(-52, 52); f = random.random(); z = 34 + f * 44; y = f * 26 - abs(x) * .10; w, h, d = random.uniform(3, 5.2), random.uniform(3, 6), random.uniform(3, 5)
    m.caixa("casa%d" % (i % 5), (x, y - 3, z), (w, h + 3, d), random.uniform(-.12, .12)); m.caixa(("zinco", "ferro2", "tijolo")[i % 3], (x, y + h, z), (w + .3, .22, d + .3))
m.poe("morro", [(-90, -1, 32), (90, -1, 32), (62, 22, 80), (-62, 22, 80), (0, 34, 92)], [(1, 0, 3, 4, 2)])
for x in (-14, 14): m.tubo("ferro", [(x, 0, 27), (x, 7.4, 27), (x * .82, 7.9, 27)], .1, 5); m.cilindro("poste", (x * .8, 7.7, 27), .3, .2, 7)
for i in range(22): a = TAU * i / 22; d = 74; w = random.uniform(11, 19); m.caixa("casa%d" % (i % 5), (math.cos(a) * d, -1, min(26, math.sin(a) * d)), (w, random.uniform(10, 24), 8), -a + TAU / 4) if math.sin(a) < .35 else None

m.ceu = dict(alto=(.07, .05, .17), meio=(.26, .12, .33), baixo=(.80, .34, .38), nuvem=(.42, .22, .42), nuvem_sombra=(.20, .10, .28), nublado=.42, astro_onde=("v", (-.45, .52, -1.0)), astro_raio=.10, astro_cor=(1.0, .94, .80), astro_mancha=(.92, .80, .70))
m.ar = dict(ambient_light_color=(.66, .52, .72), ambient_light_energy=.88, fog_enabled="true", fog_mode=1, fog_light_color=(.46, .24, .42), fog_depth_begin=30.0, fog_depth_end=140.0, fog_density=.6, fog_sky_affect=0.0, glow_enabled="true", glow_intensity=.5, glow_bloom=.03, glow_hdr_threshold=1.0)
m.sol = dict(rumo=(-52, 28, 0), light_color=(1.0, .86, .72), light_energy=1.05)
m.clima = "confete"
m.grava(limpa=True)
