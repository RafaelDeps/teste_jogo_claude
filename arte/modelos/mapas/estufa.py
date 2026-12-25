"""Estufa Esquecida: ferro e vidro que as plantas tomaram. Um lago redondo cerca a ilha, e uma flor gigante sobe ate a passarela."""
import math, os, random, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from oficina import *

LX, LZ = 23, 20
m = Mapa("estufa", "Estufa Esquecida", (LX, LZ), [(-4.6, 0, 11.4), (4.6, 0, 11.4), (-14.0, 0, -7.0), (13.5, 0, -7.0), (-15.5, 0, 6.0), (0, 0, -11.6)], tem_chao=False, queda=-4.0, alto=13.0, semente=19); m.leve = True
ILHA, LAGO, AGUA, ALTO, FLOR = 4.6, 8.4, -.55, 2.6, 2.2

# ---- tintas: piso claro e calmo; o verde escuro e a cor forte ficam nas plantas ---------------------------
m.tinta("piso", (.63, .64, .55), (.57, .59, .49), 1); m.tinta("ladrilho", (.50, .57, .48), (.45, .52, .43), 1); m.tinta("ladrilho2", (.70, .56, .44), (.62, .50, .40), 1)
m.tinta("pedra", (.78, .77, .67), (.68, .68, .57), 1); m.tinta("pedra2", (.58, .60, .52), (.48, .53, .43), 9); m.tinta("ilha", (.52, .59, .38), (.46, .54, .33), 9); m.tinta("musgo", (.50, .60, .34)); m.tinta("musgo2", (.58, .67, .40))
m.tinta("agua", (.09, .27, .22), (.13, .35, .27), 7, molhado=.35, luz_a=(.80, .95, .62), luz_b=(.50, .80, .60), escala=2.0); m.tinta("terra", (.33, .24, .19), (.27, .19, .16), 9)
m.tinta("ferro", (.66, .80, .70), (.56, .40, .28), 5); m.tinta("ferro_liso", (.60, .76, .66)); m.tinta("ferro_esc", (.30, .42, .38)); m.tinta("grade", (.52, .64, .56), (.34, .44, .40), 11); m.tinta("ferrugem", (.60, .36, .24), (.48, .28, .20), 9)
m.tinta("tijolo", (.70, .38, .28), (.58, .30, .24), 2); m.tinta("tabua", (.44, .66, .58), (.38, .58, .50), 4); m.tinta("madeira", (.66, .46, .30), (.54, .36, .24), 4); m.tinta("casca", (.46, .34, .26), (.38, .28, .22), 9); m.tinta("miolo_pau", (.82, .66, .44)); m.tinta("oco", (.16, .12, .12))
m.tinta("barro", (.82, .46, .30), (.70, .37, .25), 1); m.tinta("vidro_casa", (.22, .36, .34)); m.tinta("moldura", (.94, .93, .84)); m.tinta("creme", (.95, .90, .74)); m.tinta("tinta_escura", (.18, .24, .22)); m.tinta("saco", (.80, .72, .56), (.70, .61, .46), 9)
for n, c in dict(folha=(.20, .50, .28), folha_b=(.14, .39, .25), folha2=(.42, .64, .24), folha2_b=(.32, .53, .21), folha3=(.12, .36, .30), folha3_b=(.09, .28, .25), folha4=(.60, .74, .34), folha4_b=(.48, .63, .28)).items(): m.tinta(n, c)
m.tinta("caule", (.30, .52, .26), (.24, .44, .23), 9); m.tinta("caule2", (.40, .60, .30))
CORES = dict(rosa=(.98, .34, .52), rosa2=(1.0, .60, .68), laranja=(1.0, .52, .16), amarelo=(1.0, .82, .22), roxo=(.62, .28, .64), vermelho=(.90, .20, .20), branco=(.98, .96, .88))
for n, c in CORES.items(): m.tinta(n, c, brilho=.12)
m.tinta("goela", (.80, .16, .30), (.64, .10, .26), 9, brilho=.1); m.tinta("dente", (.98, .96, .84)); m.tinta("polen", (1.0, .86, .36), brilho=.35, sem_sombra=True)
m.tinta("vidraca", (.80, .90, .76), (.70, .83, .68), 9, brilho=.22, sem_sombra=True); m.tinta("vidraca2", (.70, .84, .72), (.60, .76, .64), 9, brilho=.16, sem_sombra=True); m.tinta("arco", (.74, .86, .76)); m.tinta("lampiao", (1.0, .92, .62), brilho=1.0, sem_sombra=True)
for n, c in dict(mata1=(.38, .56, .36), mata2=(.50, .66, .44), mata3=(.64, .77, .56), mata4=(.76, .85, .66)).items(): m.tinta(n, c, sem_sombra=True)
VERDES = ("folha", "folha2", "folha3", "folha4"); FLORES = ("rosa", "laranja", "amarelo", "roxo", "vermelho")


# ---- ajudas --------------------------------------------------------------------------------------------
def polar(r, a, y=0.0): return (math.cos(a) * r, y, math.sin(a) * r)
def misto(a, b, t): return tuple(p + (q - p) * t for p, q in zip(a, b))
def dupla(mat, vs, fs):
    """Face que se ve dos dois lados. Os pontos vao repetidos, senao o Blender apaga um dos lados."""
    n = len(vs); m.poe(mat, list(vs) + list(vs), list(fs) + [tuple(i + n for i in reversed(f)) for f in fs])
def disco(mat, c, r, n=10, k=1.0, giro=0.0, torto=0.0):
    m.poe(mat, [(c[0] + math.cos(giro + TAU * i / n) * r * random.uniform(1 - torto, 1), c[1], c[2] + math.sin(giro + TAU * i / n) * r * k * random.uniform(1 - torto, 1)) for i in range(n)], [tuple(reversed(range(n)))])
def torno(mat, c, perfil, n=14, tampa=True):
    """Peca redonda: `perfil` e uma lista (raio, altura) de baixo para cima."""
    vs = [(c[0] + math.cos(TAU * i / n) * r, c[1] + y, c[2] + math.sin(TAU * i / n) * r) for r, y in perfil for i in range(n)]
    fs = [(j * n + i, (j + 1) * n + i, (j + 1) * n + (i + 1) % n, j * n + (i + 1) % n) for j in range(len(perfil) - 1) for i in range(n)]
    m.poe(mat, vs, fs + ([tuple(reversed(range((len(perfil) - 1) * n, len(perfil) * n)))] if tampa else []))
def folha(mat, base, a, comp, larg, sobe, cai, partes=3):
    """Folha com vinco no meio: um lado claro e outro escuro. `a` e o rumo, `sobe` a altura do arco e `cai` quanto a ponta desce."""
    f, lado = (math.cos(a), 0, math.sin(a)), (-math.sin(a), 0, math.cos(a)); meio, dir_, esq = [], [], []
    for i in range(partes + 1):
        t = i / partes; k = math.sin(math.pi * min(1, t * .86 + .12)) ** .8 if i < partes else 0; p = soma(base, soma(vezes(f, comp * t * (1 - .12 * t)), (0, sobe * math.sin(t * math.pi * .62) - cai * t * t, 0)))
        meio.append(p); dir_.append(soma(p, soma(vezes(lado, larg / 2 * k), (0, larg * .16 * k, 0)))); esq.append(soma(p, soma(vezes(lado, -larg / 2 * k), (0, larg * .16 * k, 0))))
    q = partes + 1; faixas = [(i, i + 1, q + i + 1, q + i) for i in range(partes)]; dupla(mat, meio + dir_, faixas); dupla(mat + "_b", meio + esq, [x[::-1] for x in faixas])
def moita(x, y, z, n, comp, larg, sobe=1.0, cai=.5, mat=None, rumo=None, abre=TAU, partes=3):
    """Folhas saindo de um ponto. Com `rumo`, so naquele leque."""
    a0 = random.random() * TAU if rumo is None else rumo - abre / 2
    for i in range(n): k = random.uniform(.8, 1.15); folha(mat or random.choice(VERDES), (x, y, z), a0 + abre * (i + .5 * (rumo is not None)) / n + random.uniform(-.15, .15), comp * k, larg * k, sobe * random.uniform(.7, 1.3), cai * random.uniform(.6, 1.3), partes)
def flor(c, r, mat, n=6, miolo="amarelo", deita=.35, rumo=None):
    """Flor chapada de petalas largas. Com `rumo` ela olha para la; sem, para cima."""
    vira = (lambda p: p) if rumo is None else (lambda p: gira((p[0], p[2], p[1]), TAU / 4 - rumo))
    for i in range(n): a = TAU * i / n; ps = [polar(r * .16, a), polar(r * .72, a - .42, r * deita * .7), polar(r, a, r * deita), polar(r * .72, a + .42, r * deita * .7)]; dupla(mat, [soma(c, vira(p)) for p in ps], [(0, 1, 2, 3)])
    dupla(miolo, [soma(c, vira(polar(r * .24, TAU * i / 7, r * .14))) for i in range(7)], [tuple(range(7))])
def cipo(p, h, mat="folha", passo=.36):
    """Trepadeira pendurada: um fio e folhas alternadas."""
    m.tubo(mat + "_b", [p, soma(p, (.06, -h * .5, .04)), soma(p, (0, -h, 0))], .025); a = random.random() * TAU
    for i in range(int(h / passo)): y = -passo * (i + .6); b = a + i * 2.3; dupla(mat, [soma(p, (0, y, 0)), soma(p, polar(.26, b - .5, y - .10)), soma(p, polar(.42, b, y - .26)), soma(p, polar(.26, b + .5, y - .10))], [(0, 1, 2, 3)])
def vaso(x, y, z, r, h, mat="barro", planta=None, comp=1.1):
    miudo = r < .2
    torno(mat, (x, y, z), [(r * .68, 0), (r, h)] if miudo else [(r * .68, 0), (r * .92, h * .8), (r, h * .8), (r, h)], 6 if miudo else 10, False); disco("terra", (x, y + h * .94, z), r * .97, 10)
    if planta: moita(x, y + h * .9, z, 4 if miudo else 6, comp, comp * .36, comp * .8, comp * .35, planta, partes=2 if miudo else 3)
def letras(mat, frase, c, alt, g):
    """So a frente das letras: de lado e por tras elas nunca aparecem."""
    antes = len(m.malhas.get((m.no, mat), ((), ()))[1]); m.texto(mat, frase, c, alt, g, fundo=.02); v, f, u = m.malhas[(m.no, mat)]; n = gira((0, 0, 1), g)
    def frente(q): a, b, c_ = (v[i] for i in q[:3]); k = unit(cruz(menos(b, a), menos(c_, a))); return sum(x * y for x, y in zip(k, n)) > .9
    f[antes:] = [q for q in f[antes:] if frente(q)]
def placa(frase, x, z, g, alto=.30, larg=2.2, y=1.0):
    m.solido("madeira", (x, 0, z), (.14, y + .3, .14), g); m.caixa("creme", soma((x, y, z), gira((0, 0, .1), g)), (larg, .34 * (frase.count("\n") + 1) + .24, .06), g); linhas = frase.split("\n")
    for i, l in enumerate(linhas): letras("tinta_escura", l, soma((x, y + .12 + .34 * (len(linhas) - i - .5), z), gira((0, 0, .15), g)), alto, g)
def escondido(balanca, periodo, i):
    """Bloco escondido embaixo do piso, so para mexer um desenho feito em medidas do mapa. Nunca embaixo do lago."""
    solta(); c = (16.0 + i * .3, -14, 14.0); m.no = "movel%d" % m.bloco(c, (.1, .1, .1), balanca=balanca, periodo=periodo); m.onde = vezes(c, -1)
def solta(): m.no = "fixo"; m.onde = (0, 0, 0)


# ---- piso, lago e ilha ------------------------------------------------------------------------------------
N = 16; RV = LAGO / math.cos(math.pi / N); Q = 12.0; FX, FZ = LX + .5, LZ + .5
for c, t in (((-(FX + RV) / 2, -4, 0), (FX - RV, 4, 2 * FZ)), (((FX + RV) / 2, -4, 0), (FX - RV, 4, 2 * FZ)), ((0, -4, -(FZ + RV) / 2), (2 * RV, 4, FZ - RV)), ((0, -4, (FZ + RV) / 2), (2 * RV, 4, FZ - RV))): m.bloco(c, t)
for i in range(N): a = TAU * (i + .5) / N; m.bloco(polar(LAGO + 1.8, a, -4), (3.6, 4, 4.8), -a)      # fecham os cantos do quadrado em circulo
m.bloco((0, -4, 0), (ILHA * 2, 4, ILHA * 2), redondo=True)
borda = lambda r, y=0.0: [polar(r, TAU * i / N, y) for i in range(N)]
quadrado = [vezes(polar(1, TAU * i / N), Q / max(abs(math.cos(TAU * i / N)), abs(math.sin(TAU * i / N)))) for i in range(N)]
def faixa(mat, a, b, quais=range(N)): m.poe(mat, a + b, [(i, (i + 1) % N, N + (i + 1) % N, N + i) for i in quais])
faixa("piso", borda(RV + 1.9), quadrado); faixa("ladrilho", borda(RV + .5), borda(RV + 1.9), range(0, N, 2)); faixa("ladrilho2", borda(RV + .5), borda(RV + 1.9), range(1, N, 2)); faixa("pedra", borda(RV), borda(RV + .5)); faixa("pedra2", borda(RV, AGUA - .2), borda(RV))
for x0, x1, z0, z1 in ((-FX, -Q, -FZ, FZ), (Q, FX, -FZ, FZ), (-Q, Q, -FZ, -Q), (-Q, Q, Q, FZ)): m.poe("piso", [(x0, 0, z0), (x0, 0, z1), (x1, 0, z1), (x1, 0, z0)], [(0, 1, 2, 3)])
m.poe("agua", [(-9, AGUA, -9), (-9, AGUA, 9), (9, AGUA, 9), (9, AGUA, -9)], [(0, 1, 2, 3)])
torno("pedra2", (0, 0, 0), [(ILHA + .1, AGUA - .2), (ILHA, 0)], 24, False); torno("pedra", (0, 0, 0), [(ILHA, 0), (ILHA - .45, .012)], 24, False); disco("ilha", (0, .006, 0), ILHA - .44, 24)
def mancha(mat, x, z, r, k=.7): disco(mat, (x, .008 + random.random() * .004, z), r, 10, k, random.random() * 3, .3)
for x, z, r in ((-10, 9.5, 1.4), (-6, 16, 1.7), (7.5, 17, 1.2), (12, 4.6, 1.5), (-16.5, 1.8, 1.3), (-12.5, -10.5, 1.9), (3.5, -13, 1.4), (9.6, -17.5, 1.6), (18.5, 7.2, 1.3), (19.5, -8, 1.5), (-3.2, -17.4, 1.5), (-19, 16.6, 1.6), (1.8, 17.8, 1.0)): mancha("musgo", x, z, r); mancha("musgo2", x + r * .5, z - r * .3, r * .5)
for i in range(16): a = TAU * i / 16 + .2; moita(*polar(RV + .2, a), 3, .5, .16, .4, .1, random.choice(("folha2", "folha4")), partes=2) if i % 3 else None

# ---- vitorias-regias: giram em volta da ilha --------------------------------------------------------------
GIRA = TAU / 24.0
for k in range(3):
    a = TAU * k / 3 + .6; c = polar(6.5, a, -.52); p = m.bloco(c, (3.2, .4, 3.2), redondo=True, gira=GIRA, orbita=True, pivo=(0, -.52, 0)); m.no = "movel%d" % p; n = 20; corte = .34
    arco = [corte / 2 + (TAU - corte) * i / (n - 1) for i in range(n)]; dentro = [polar(1.42, t, .40) for t in arco]; alto = [polar(1.60, t, .54) for t in arco]; fora = [polar(1.50, t, .05) for t in arco]
    m.poe("folha2", [(0, .40, 0)] + dentro, [(0, i + 1, i) for i in range(1, n)]); m.poe("folha4", dentro + alto, [(i, i + 1, n + i + 1, n + i) for i in range(n - 1)]); m.poe("goela" if k == 1 else "roxo", alto + fora, [(i, i + 1, n + i + 1, n + i) for i in range(n - 1)])
    for i in range(1, 12): t = TAU * i / 12; d = .05; m.poe("folha4", [polar(.12, t, .41), polar(1.36, t + d / 2, .41), polar(1.36, t - d / 2, .41)], [(0, 1, 2)])
    if k != 1: flor(polar(.95, 2.2, .44), .42, "rosa2" if k else "branco", 8, "amarelo", .8)
    m.no = "fixo"
for a, r in ((.3, .5), (1.5, .4), (2.35, .6), (3.7, .45), (4.4, .55), (5.6, .4)): disco("folha2", polar(8.0, a, AGUA + .02), r, 9, 1, a, .1); disco("folha4", polar(5.0, a + .5, AGUA + .02), r * .8, 8, 1, a, .1)

# ---- a flor gigante sobe do chao da ilha ate a passarela --------------------------------------------------
BAIXO = .12; sobe = (ALTO - BAIXO) / 2; f = m.bloco((0, BAIXO + sobe - 6, 0), (FLOR * 2, 6, FLOR * 2), redondo=True, balanca=(0, sobe, 0), periodo=540); m.no = "movel%d" % f
torno("caule", (0, 0, 0), [(1.75, 2.6), (1.85, 4.2), (2.12, 5.2), (FLOR, 5.8), (FLOR, 5.9)], 18, False)
for i in range(9): a = TAU * i / 9; dupla("folha4" if i % 2 else "caule2", [polar(1.80, a - .20, 3.2), polar(1.80, a + .20, 3.2), polar(2.20, a + .27, 5.0), polar(2.26, a, 5.86), polar(2.20, a - .27, 5.0)], [(4, 3, 2, 1, 0)])
for camada, (r, y, mat, n, vira) in enumerate(((2.55, 5.92, "rosa", 9, 0), (2.10, 6.0, "rosa2", 9, .35))):
    for i in range(n): a = TAU * i / n + vira; m.poe(mat, [polar(.6, a, y), polar(r * .74, a - .36, y + .03), polar(r * .95, a - .17, y), polar(r, a, y - .03), polar(r * .95, a + .17, y), polar(r * .74, a + .36, y + .03)], [tuple(reversed(range(6)))])
for i, g in enumerate((44, 90, 136, 224, 270, 316)):
    a = math.radians(g); w = .34; perto = [polar(2.0, a - w, 5.80), polar(2.0, a + w, 5.80)]; meio = [polar(2.75, a - w * .95, 5.86), polar(2.85, a, 5.98), polar(2.75, a + w * .95, 5.86)]; ponta = [polar(3.25, a - w * .55, 5.50), polar(3.45, a, 5.42), polar(3.25, a + w * .55, 5.50)]; dupla("rosa" if i % 2 else "goela", perto + meio + ponta, [(1, 0, 2, 3), (1, 3, 4), (3, 2, 5, 6), (4, 3, 6, 7)])
torno("rosa", (0, 0, 0), [(FLOR, 5.82), (2.45, 5.90)], 18, False); disco("amarelo", (0, 6.05, 0), 1.15, 14); disco("laranja", (0, 6.07, 0), .75, 12); [disco("polen", polar(.95, TAU * i / 9, 6.08), .10, 5) for i in range(9)]
m.no = "fixo"

# ---- passarela de ferro, galeria de tijolo e escada -------------------------------------------------------
GX = -19.8; CX = 15.0; PE = FLOR + .18
def passarela(x0, x1):
    c, w = (x0 + x1) / 2, x1 - x0; m.bloco((c, ALTO - .25, 0), (w, .25, 2.4)); m.caixa("grade", (c, ALTO - .06, 0), (w, .06, 2.3))
    for s in (-1, 1): m.caixa("ferro", (c, ALTO - .25, s * 1.12), (w, .29, .16))
    for i in range(int(w / 1.7) + 1): m.caixa("ferro_esc", (x0 + .1 + i * (w - .2) / int(w / 1.7), ALTO - .2, 0), (.1, .13, 2.2))
passarela(GX, -PE); passarela(PE, CX)
def coluna(x, z):
    m.bloco((x, 0, z), (.34, ALTO - .25, .34)); m.cilindro("ferro_liso", (x, 0, z), .12, ALTO - .25, 6); m.cilindro("ferro_liso", (x, 0, z), .24, .3, 6, r2=.15); m.cilindro("ferro_liso", (x, ALTO - .5, z), .12, .25, 6, r2=.26)
for x in (-14.6, -9.3, -4.1, 4.1, 9.3): [coluna(x, s * 1.0) for s in (-1, 1)]; [m.anel("ferro_liso", (x, ALTO - .62, s * .62), .36, .03, TAU / 4, 8, 0 if s < 0 else TAU / 4, TAU / 4 if s < 0 else TAU / 2) for s in (-1, 1)]
[cipo((x, ALTO - .2, s * 1.24), h, mat) for x, s, h, mat in ((-16.8, 1, 1.5, "folha"), (-12.0, -1, 1.2, "folha2"), (-7.4, 1, 1.5, "folha"), (-6.2, -1, 1.9, "folha3"), (5.4, 1, 1.4, "folha2"), (7.3, -1, 1.7, "folha"), (11.4, 1, 1.5, "folha3"), (13.2, -1, 1.1, "folha2"))]
# Galeria: canteiro alto de tijolo encostado no vidro.
GC = (-LX + GX) / 2; GL = GX + LX; m.bloco((GC, 0, 0), (GL, ALTO, 14)); m.caixa("tijolo", (GC, 0, 0), (GL, ALTO - .2, 14)); m.caixa("pedra", (GC + .06, ALTO - .2, 0), (GL + .12, .2, 14.12))
for i in range(3):
    z = -5.25 + i * 3.5; n = 9; arco = [(-1.05, .25), (1.05, .25)] + [(math.cos(math.pi * j / n) * 1.05, 1.2 + math.sin(math.pi * j / n) * .85) for j in range(n + 1)]; m.prisma("oco", arco, .04, (GX + .02, 0, z), TAU / 4); m.caixa("madeira", (GX + .14, 1.05, z), (.3, .07, 2.1)); [vaso(GX + .16, 1.12, z + d, .13, .24, random.choice(("barro", "creme")), random.choice(VERDES), .3) for d in (-.6, .1, .7)]
# Escada comprida de proposito: mais ingreme do que 1 por 3, encostada numa parede, prende quem corre contra ela.
ES, EZ, EX = 7.6, 2.6, GX + 1.3; m.bloco((EX, 0, EZ + ES / 2), (ES, .1, 2.6), TAU / 4, rampa=ALTO - .1); DG = 14
for i in range(DG): h = ALTO * (i + 1) / DG - .06; m.caixa("pedra" if i % 2 else "piso", (EX, 0, EZ + ES - ES * (i + .5) / DG), (2.6, h, ES / DG + .001))
vaso(GX - .5, ALTO, -6.2, .42, .6, "creme", "folha2", 1.3); m.bloco((GX - .5, ALTO, -6.2), (.8, .6, .8), redondo=True); vaso(-LX + .55, ALTO, 5.9, .45, .7, "barro", "folha", 1.4); m.bloco((-LX + .5, ALTO, 6.0), (1.1, .7, 1.4))

# ---- casa do jardineiro -----------------------------------------------------------------------------------
HX, HZ = 19.0, 0.0; W, D = 8.0, 8.0; m.bloco((HX, 0, HZ), (W, ALTO, D)); m.caixa("tijolo", (HX, 0, HZ), (W + .06, .55, D + .06)); m.caixa("tabua", (HX, .55, HZ), (W, ALTO - .75, D)); m.caixa("pedra", (HX, ALTO - .2, HZ), (W + .3, .2, D + .3))
def na_parede(d, y, g, larg, alt, mat, sai, grosso=.08): m.caixa(mat, soma((HX, y, HZ), gira((d, 0, (D if abs(math.cos(g)) > .5 else W) / 2 + sai), g)), (larg, alt, grosso), g)
def janela(d, g, larg=1.7): na_parede(d, .95, g, larg + .24, 1.24, "moldura", .02); na_parede(d, 1.05, g, larg, 1.04, "vidro_casa", .05); na_parede(d, 1.05, g, .06, 1.04, "moldura", .08); na_parede(d, 1.54, g, larg, .06, "moldura", .08); na_parede(d, .84, g, larg + .4, .1, "moldura", .14, .24)
OESTE, FRENTE, FUNDO = -TAU / 4, 0.0, math.pi
janela(-2.4, OESTE); na_parede(2.3, 0, OESTE, 1.3, 2.25, "moldura", .02); na_parede(2.3, 0, OESTE, 1.06, 2.12, "madeira", .06); na_parede(2.65, 1.0, OESTE, .12, .12, "amarelo", .12); janela(-1.9, FRENTE); janela(1.6, FRENTE); janela(-1.5, FUNDO); janela(2.2, FUNDO, 1.2)
m.caixa("creme", (HX - 1.0, 2.62, HZ + D / 2 + .2), (4.6, .8, .1)); letras("tinta_escura", "NÃO REGUE AS PLANTAS", (HX - 1.0, 3.02, HZ + D / 2 + .27), .36, 0); [m.caixa("madeira", (HX - 1.0 + s * 1.9, 2.4, HZ + D / 2 + .14), (.12, 1.0, .06)) for s in (-1, 1)]
TQ = (21.3, ALTO, -2.3); torno("ferrugem", TQ, [(1.3, .2), (1.35, 1.5)], 14, False); torno("ferro", TQ, [(1.42, 1.5), (1.42, 1.65), (.4, 1.9)], 14); torno("ferro_esc", TQ, [(1.38, .7), (1.38, .8)], 14, False); torno("ferro_esc", TQ, [(1.0, 0), (1.3, .2)], 10, False); m.bloco(TQ, (2.8, 1.9, 2.8), redondo=True)
m.bloco((LX - .15, ALTO, -2.3), (.6, 1.9, 2.4)); m.tubo("ferrugem", [(20.0, ALTO + .7, -2.3), (19.3, ALTO + .7, -2.3), (19.3, ALTO + .05, -2.3)], .08); m.solido("ferro_esc", (18.2, ALTO, 2.0), (2.6, .35, 2.0)); m.caixa("vidraca2", (18.2, ALTO + .35, 2.0), (2.3, .04, 1.7)); vaso(22.0, ALTO, 3.0, .5, .8, "barro", "folha4", 1.5); m.bloco((22.1, ALTO, 3.05), (1.6, .8, 1.7))
for z in (-3.0, 1.2, 3.6): cipo((CX - .18, ALTO + .02, z), random.uniform(1.0, 1.9), random.choice(("folha", "folha2")))

# ---- cogumelos gigantes: tres degraus ---------------------------------------------------------------------
# A barriga do chapeu fica abaixo de 1,08 m (parede) ou acima de 1,8 m (passa-se por baixo). No meio, ela empurra gente para dentro do chao.
def cogumelo(x, z, d, h, mat, pinta, pe=.29, grosso=.75):
    r = d / 2; g = min(grosso, h * .62); torno("creme", (x, 0, z), [(d * pe * 1.18, 0), (d * pe, h * .25), (d * pe * .86, h - g * .5)], 12, False); torno("saco", (x, 0, z), [(d * pe * .84, h - g * .62), (r, h - g)], 16, False)
    torno(mat, (x, 0, z), [(r, h - g), (r * 1.03, h - g * .66), (r * .95, h - g * .22), (r * .80, h)], 16); m.bloco((x, h - g, z), (d, g, d), redondo=True); m.bloco((x, 0, z), (d * pe * 2, h - g, d * pe * 2), redondo=True); a0 = random.random() * 3
    for i in range(6):
        a = a0 + TAU * i / 6; s = random.uniform(.13, .20) * r; disco(pinta, soma((x, h + .008, z), polar(r * (.30 if i % 2 else .58), a)), s, 8, 1, a, .12)
        b = a + .4; p = [soma((x, 0, z), polar(r * k + .012, b + w, h - g * y)) for k, w, y in ((1.02, -.11, .62), (1.02, .11, .62), (.97, .10, .30), (.97, -.10, .30))]; m.poe(pinta, p, [(3, 2, 1, 0)])
cogumelo(11.2, 13.4, 2.8, 1.0, "laranja", "creme"); cogumelo(13.6, 14.6, 3.2, 1.9, "vermelho", "branco", .29, .95); cogumelo(15.6, 12.4, 3.6, 2.8, "roxo", "rosa2", .24, .8)
for x, z, d, h, c in ((9.4, 14.9, .5, .4, "laranja"), (9.0, 14.4, .3, .25, "laranja"), (18.0, 14.2, .6, .5, "roxo"), (17.6, 14.9, .35, .3, "roxo"), (-8.2, 11.2, .4, .35, "vermelho")): torno("creme", (x, 0, z), [(d * .2, 0), (d * .16, h * .7)], 6, False); torno(c, (x, 0, z), [(d * .5, h * .55), (d * .42, h * .85), (d * .1, h)], 8)

# ---- tronco caido, na frente a esquerda -------------------------------------------------------------------
TG = .32; T = (-11.6, 0, 14.2); m.bloco(T, (7.4, 1.3, 1.36), TG); e = lambda x, y, z=0.0: soma(T, gira((x, y, z), TG))
m.rolo("casca", [e(-3.75, .62), e(-3.4, .60), e(-1, .62), e(1.5, .60), e(3.75, .58)], [.80, .74, .72, .74, .70], 10)
for s, r in ((-1, .64), (1, .56)):
    for mat, k, d in (("miolo_pau", 1.0, 3.81), ("oco", .72, 3.83)): ps = [e(s * d, .60 + math.sin(TAU * i / 10) * r * k, math.cos(TAU * i / 10) * r * k) for i in range(10)]; m.poe(mat, ps, [tuple(range(10)) if s < 0 else tuple(reversed(range(10)))])
for x, w in ((-2.2, 1.6), (.6, 2.2), (2.9, .9)): ps = [e(x + dx * w / 2, 1.345, dz * .42) for dx, dz in ((-1, -.3), (-.4, -1), (.5, -.9), (1, .1), (.4, 1), (-.6, .8))]; m.poe("musgo2" if w > 2 else "musgo", ps, [tuple(reversed(range(6)))])
m.rolo("casca", [e(1.2, .7, -.5), e(1.6, 1.0, -1.1), e(1.7, 1.5, -1.5)], [.22, .16, .08], 6); [torno("laranja", e(-1.0 + i * .45, .62 + .16 * (i % 2), .70), [(.05, -.05), (.26, 0), (.2, .07)], 7) for i in range(3)]
moita(*e(-3.0, 1.2, 0), 5, .9, .3, .7, .3, "folha2"); moita(*e(3.4, 0, 1.0), 6, 1.0, .3, .8, .3, "folha")

# ---- grande arvore no fundo a esquerda --------------------------------------------------------------------
AX, AZ = -17.2, -14.6; m.bloco((AX, 0, AZ), (3.6, 14, 3.6), redondo=True); torno("casca", (AX, 0, AZ), [(2.0, 0), (1.72, .8), (1.55, 3), (1.5, 7), (1.75, 10), (2.6, 13)], 12, False)
def raiz(pts, raios, blocos): m.rolo("casca", pts, raios, 7); [m.bloco(c, t, g) for c, t, g in blocos]
raiz([(AX + 1.0, .7, AZ + .4), (AX + 2.8, .55, AZ + 1.2), (AX + 4.6, .3, AZ + 1.4), (AX + 6.0, -.1, AZ + 1.0)], [.75, .55, .42, .2], [((AX + 2.6, 0, AZ + 1.0), (2.6, 1.0, 1.0), -.42), ((AX + 4.5, 0, AZ + 1.4), (1.8, .62, .8), 0)])
raiz([(AX - 1.0, .7, AZ + .6), (AX - 2.6, .6, AZ + 1.4), (AX - 4.4, .5, AZ + 1.8), (AX - 6.4, .3, AZ + 2.0)], [.75, .6, .5, .3], [((AX - 3.6, 0, AZ + 1.4), (5.2, 1.1, 1.2), .2)]); m.bloco((AX - 3.7, 0, AZ - .9), (4.2, 1.1, 3.8))
raiz([(AX + .8, .7, AZ - 1.0), (AX + 2.0, .5, AZ - 2.8), (AX + 2.3, .3, AZ - 5.6)], [.7, .5, .3], [((AX + 1.9, 0, AZ - 3.4), (1.0, .95, 3.9), 0)]); m.bloco((AX - 1.9, 0, AZ - 3.4), (7.0, .95, 4.1))
[moita(AX + dx, .9, AZ + dz, 6, 1.6, .5, 1.1, .5, k) for dx, dz, k in ((-4.6, -.6, "folha2"), (-3.6, -3.6, "folha"), (-1.2, -3.4, "folha4"), (.6, -4.4, "folha3"))]
# Toco: degrau para a galeria.
torno("casca", (-20.2, 0, -10.0), [(1.42, 0), (1.25, .5), (1.24, 1.4)], 12, False); disco("miolo_pau", (-20.2, 1.4, -10.0), 1.24, 12); disco("madeira", (-20.2, 1.406, -10.0), .8, 10); disco("miolo_pau", (-20.2, 1.41, -10.0), .62, 10); m.bloco((-20.2, 0, -10.0), (2.5, 1.4, 2.5), redondo=True); m.bloco((-22.3, 0, -10.0), (2.4, 1.4, 2.4)); moita(-22.3, 1.3, -10.0, 7, 1.3, .5, 1.0, .5, "folha2")
def copa(x, y, z, r, mat, mat2, n=8):
    """Bloco de folhagem: um calombo lapidado, com a barriga mais escura."""
    k = [random.uniform(.82, 1.12) for _ in range(n)]; v = [(x + math.cos(TAU * i / n) * r * w * k[i], y + r * h, z + math.sin(TAU * i / n) * r * w * k[i]) for w, h in ((.55, -.42), (1.0, -.10), (.86, .30), (.42, .56)) for i in range(n)]
    f = lambda j: [(j * n + i, (j + 1) * n + i, (j + 1) * n + (i + 1) % n, j * n + (i + 1) % n) for i in range(n)]; m.poe(mat2, v, f(0) + [tuple(range(n))]); m.poe(mat, v, f(1) + f(2) + [tuple(reversed(range(3 * n, 4 * n)))])
for dx, y, dz, r in ((0, 14.4, 0, 5.4), (5, 13.4, 1.5, 3.6), (-4.5, 13.2, 3, 3.8), (1.5, 13.0, 5.5, 3.0), (2, 17.2, -2, 4.0)): copa(AX + dx, y, AZ + dz, r, "folha", "folha_b", 9)
for dx, dz, h in ((3.0, 2.6, 4.2), (-1.6, 4.6, 3.4), (5.6, 1.0, 3.0), (2.2, 5.6, 4.6)): cipo((AX + dx, 11.4, AZ + dz), h, "folha2", .7)

# ---- canteiros, vasos e coisas do jardineiro --------------------------------------------------------------
def canteiro(x, z, w, d, h, plantas, g=0.0):
    m.bloco((x, 0, z), (w, h, d), g); m.caixa("tijolo", (x, 0, z), (w, h - .12, d), g); m.caixa("pedra", (x, h - .12, z), (w + .12, .12, d + .12), g); m.caixa("terra", (x, h, z), (w - .3, .02, d - .3), g)
    for dx, dz, n, comp, mat, cor in plantas:
        p = soma((x, h, z), gira((dx, 0, dz), g)); moita(*p, n, comp, comp * .34, comp * .75, comp * .3, mat, partes=2)
        if cor: m.tubo("caule2", [p, soma(p, (.05, comp * .8, 0))], .03); flor(soma(p, (.05, comp * .8, 0)), .34, cor, 6, "amarelo" if cor != "amarelo" else "laranja")
canteiro(9.2, -14.6, 5.0, 2.0, .9, [(-1.7, 0, 5, .9, "folha2", "laranja"), (-.4, .3, 5, .8, "folha", None), (.8, -.2, 5, 1.0, "folha4", "rosa"), (1.9, .2, 5, .8, "folha3", "amarelo")])
canteiro(16.4, -13.2, 5.0, 2.0, .9, [(-1.8, .1, 5, .8, "folha", "rosa"), (-.3, -.1, 5, 1.0, "folha3", "vermelho"), (1.5, .1, 6, 1.1, "folha2", None)])
canteiro(17.6, 17.9, 4.2, 1.8, .9, [(-1.2, 0, 5, .9, "folha4", "roxo"), (.8, 0, 6, 1.1, "folha", "laranja")])
def urna(x, z, mat, cor):
    m.bloco((x, 0, z), (2.4, 1.0, 2.4), redondo=True); torno("pedra", (x, 0, z), [(1.0, 0), (1.0, .18), (.55, .28), (.62, .42), (1.12, .82), (1.2, .86), (1.2, 1.0)], 14, False); disco("terra", (x, .97, z), 1.16, 12); moita(x, .95, z, 8, 1.7, .42, 1.6, .5, mat); m.tubo("caule2", [(x, .95, z), (x + .1, 2.4, z), (x, 3.3, z)], .07); flor((x, 3.3, z), .75, cor, 8, "amarelo", .5)
urna(0, 15.4, "folha3", "laranja"); urna(0, -15.4, "folha", "rosa")
def grande_vaso(x, z, d, h, mat, planta, comp=1.5):
    m.bloco((x, 0, z), (d, h, d), redondo=True); vaso(x, 0, z, d / 2, h, mat, planta, comp); sx, sz = math.copysign(1, x), math.copysign(1, z); fx, fz = LX - abs(x), LZ - abs(z)
    # Atras do vaso, entre ele e a mureta, ninguem cabe: preenche.
    if fx < d / 2 + 1.1: m.bloco((x + sx * fx / 2, 0, z), (fx, h, d))
    if fz < d / 2 + 1.1: m.bloco((x, 0, z + sz * fz / 2), (d, h, fz))
    if fx < d / 2 + 1.1 and fz < d / 2 + 1.1: m.bloco((x + sx * fx / 2, 0, z + sz * fz / 2), (fx, h, fz))
grande_vaso(21.7, -8.4, 1.8, 1.3, "barro", "folha2"); grande_vaso(20.6, -18.0, 2.0, 1.5, "creme", "folha"); grande_vaso(-5.6, -17.2, 1.7, 1.2, "barro", "folha4"); grande_vaso(-21.6, 18.6, 2.0, 1.4, "creme", "folha3"); grande_vaso(21.6, 8.6, 1.7, 1.2, "creme", "folha2", 1.3)
m.solido("saco", (13.6, 0, -19.35), (2.0, .55, 1.2), .1); m.solido("saco", (13.5, .55, -19.4), (1.4, .4, 1.0), -.15); m.solido("madeira", (3.8, 0, -19.2), (1.5, 1.1, 1.5), .1); m.solido("madeira", (-6.4, 0, 19.25), (1.4, 1.1, 1.4), -.1)
# Carrinho de mao virado para a parede.
K = (5.6, 0, 17.6); KG = .5; kk = lambda x, y, z=0.0: soma(K, gira((x, y, z), KG)); m.bloco(K, (1.9, .85, 1.1), KG); m.caixa("vermelho", kk(0, .38), (1.5, .45, .95), KG, topo=(1.15, 1.15)); m.caixa("terra", kk(0, .82), (1.5, .05, .95), KG); [m.tubo("madeira", [kk(-.9, .3, s * .3), kk(1.5, .62, s * .42)], .04) for s in (-1, 1)]; [m.tubo("ferro_esc", [kk(.6, .42, s * .35), kk(.7, 0, s * .4)], .035) for s in (-1, 1)]; m.anel("tinta_escura", kk(-1.0, .26), .22, .06, KG, 10); moita(*kk(0, .8), 5, .6, .22, .5, .2, "folha4")
placa("CUIDADO\nELAS MORDEM", -19.4, 17.2, .7 + math.pi / 2 + .9, .24, 1.9, .9); placa("LAGO FUNDO", 9.9, 8.2, .75, .24, 1.7, .8)

# ---- mureta, mata de dentro e plantas com dentes ----------------------------------------------------------
def mureta(c, comp, g):
    k = soma(c, gira((0, 0, -.25), g)); m.caixa("tijolo", k, (comp + 1, .8, .5), g); m.caixa("pedra", soma(k, (0, .8, 0)), (comp + 1.1, .14, .62), g)
m.cerca(mureta)
for x0, x1, z0, z1 in ((-31, -FX, -31, 31), (FX, 31, -31, 31), (-FX, FX, -31, -FZ), (-FX, FX, FZ, 31)): m.poe("terra", [(x0, .3, z0), (x0, .3, z1), (x1, .3, z1), (x1, .3, z0)], [(0, 1, 2, 3)])
def volta(q, sai):
    """Pontos em volta da arena, com o rumo para dentro."""
    X, Z = LX + sai, LZ + sai; t = 4 * (X + Z)
    for i in range(q):
        d = (i + .5) / q * t; yield ((-X + d, -Z, TAU / 4) if d < 2 * X else (X, -Z + d - 2 * X, math.pi) if d < 2 * X + 2 * Z else (X - (d - 2 * X - 2 * Z), Z, -TAU / 4) if d < 4 * X + 2 * Z else (-X, Z - (d - 4 * X - 2 * Z), 0.0))
for i, (x, z, g) in enumerate(volta(38, 1.5)): moita(x + random.uniform(-.6, .6), .4, z + random.uniform(-.3, .5), 4, random.uniform(1.8, 2.8), random.uniform(.7, 1.0), random.uniform(1.3, 2.2), .8, rumo=g, abre=math.pi, mat=VERDES[(i * 7 + i // 3) % 4], partes=2 + i % 2)
for i, (x, z, g) in enumerate(volta(24, 4.2)): moita(x + random.uniform(-.9, .9), .4, z, 4, random.uniform(3.0, 4.4), random.uniform(1.2, 1.8), random.uniform(3.4, 5.0), 1.6, rumo=g, abre=math.pi * 1.3, mat=("folha3", "folha", "folha3", "folha2")[i % 4], partes=2 + (i % 3 == 0))
for i, (x, z, g) in enumerate(volta(17, 1.9)): h = random.uniform(2.0, 3.2); m.tubo("caule2", [(x, .4, z), (x + .1, h * .6, z), soma((x, h, z), polar(.4, g))], .06); flor(soma((x, h, z), polar(.45, g)), random.uniform(.5, .8), FLORES[i % 5], 6 + i % 2, "amarelo" if i % 5 != 2 else "laranja", .4, g)
def dentuda(x, z, e, i, fechada=False):
    """Planta com dentes: o caule e a boca de baixo balancam juntos; a de cima abre e fecha."""
    g = math.atan2(-z, -x); vai = vezes((-math.sin(g), 0, math.cos(g)), .45); ritmo = 200 + i * 37; topo = soma((x, 5.4 * e, z), polar(1.5, g)); f, l = polar(1, g), (-math.sin(g), 0, math.cos(g)); n = 9
    p = lambda a, c, b: soma(topo, soma(soma(vezes(f, a * e), vezes(l, b * e)), (0, c * e, 0)))
    def queixo(s, inc):
        # Meia concha: borda redonda, fundo para fora. `s` = 1 e a de cima; `inc` abre a boca.
        w = lambda a, c, b: p(a * math.cos(inc) - s * c * math.sin(inc), s * (c * math.cos(inc)) + a * math.sin(inc), b)
        beira = [w(1.15 + 1.35 * math.cos(t), .04, 1.45 * math.sin(t)) for t in (TAU * j / 14 for j in range(14))]; meio = [w(1.1 + .95 * math.cos(t), .62, 1.0 * math.sin(t)) for t in (TAU * j / 14 for j in range(14))]; fundo = w(.95, .88, 0); goela = w(1.1, .42, 0)
        lado = [(j, (j + 1) % 14, 14 + (j + 1) % 14, 14 + j) for j in range(14)] + [(14 + j, 14 + (j + 1) % 14, 28) for j in range(14)]; dentro = [(j, (j + 1) % 14, 14) for j in range(14)]; m.poe("folha2" if s > 0 else "caule2", beira + meio + [fundo], [q[::-1] for q in lado] if s > 0 else lado); m.poe("goela", beira + [goela], dentro if s > 0 else [q[::-1] for q in dentro])
        for j in range(9): t = -1.95 + 3.9 * (j + .5) / 9; c = lambda d, h_: w(1.15 + (1.35 + h_) * math.cos(t + d), .02 if h_ == 0 else -.46, 1.45 * math.sin(t + d) * (1 + h_ * .6)); dupla("dente", [c(-.10, 0), c(.10, 0), c(0, .16)], [(0, 1, 2)])
        for q in range(5): a = random.uniform(0, TAU); k = random.uniform(.3, .7); b = w(1.05 + .95 * k * math.cos(a), .92 - .28 * k, 1.0 * k * math.sin(a)); m.cilindro("roxo", soma(b, (0, -.03, 0)), .12 * e, .06, 6) if s > 0 else None
    escondido(vai, ritmo, i * 2); m.rolo("caule", [(x, 0, z), soma((x, 1.8 * e, z), polar(-1.0, g)), soma((x, 3.8 * e, z), polar(-.9, g)), soma(topo, polar(-.4, g, -.4 * e)), soma(topo, polar(.5, g, -.35 * e))], [.42 * e, .36 * e, .30 * e, .32 * e, .4 * e], 8); queixo(-1, .10); [folha("folha2", soma((x, y * e, z), polar(-.9, g)), g + s * 1.5, 1.8 * e, .7 * e, .5, .6) for y, s in ((2.0, 1), (3.0, -1))]
    escondido((vai[0], .30 * e, vai[2]), ritmo, i * 2 + 1); queixo(1, .52); solta()
for i, (x, z, e) in enumerate(((-26.0, 22.0, 1.75), (26.4, 22.4, 1.45), (26.4, -22.2, 1.80), (-8.0, -23.8, 1.30), (6.5, 23.8, 1.25), (27.0, -10.5, 1.2))): dentuda(x, z, e, i)

# ---- ferro e vidro ----------------------------------------------------------------------------------------
VX, PAREDE, CUME = 30.0, 6.5, 13.5; NA = 12; perfil = [(-VX, 0), (-VX, PAREDE)] + [(-math.cos(math.pi * j / NA) * VX, PAREDE + math.sin(math.pi * j / NA) * CUME) for j in range(1, NA)] + [(VX, PAREDE), (VX, 0)]; ZS = [-32 + 8 * i for i in range(9)]
for z in ZS: m.tubo("arco", [(x, y, z) for x, y in perfil], .20, 3)
for j, (x, y) in enumerate(perfil):
    if y > 1: m.tubo("arco", [(x, y, -32), (x, y, 32)], .16 if j in (1, NA + 1) else .10, 4)
furos = random.Random(4)
def vidro(a, b, c, d, chance):
    if furos.random() < chance: m.poe("vidraca" if furos.random() < .6 else "vidraca2", [a, b, c, d], [(0, 1, 2, 3)])
for i in range(8):
    z0, z1 = ZS[i] + .15, ZS[i + 1] - .15
    for j in range(len(perfil) - 1):
        (x0, y0), (x1, y1) = perfil[j], perfil[j + 1]; vidro((x0, y0, z1), (x1, y1, z1), (x1, y1, z0), (x0, y0, z0), 0 if j in (0, len(perfil) - 2) else .55 if j in (1, NA) else .26)
for z, s in ((-32, 1), (32, -1)):
    for i in range(16):
        x0, x1 = -VX + i * 3.75, -VX + (i + 1) * 3.75; h = lambda x: PAREDE + math.sqrt(max(0, 1 - (x / VX) ** 2)) * CUME; m.tubo("arco", [(x0, 0, z), (x0, h(x0), z)], .10, 4); q = [(x0 + .1, z), (x1 - .1, z)] if s > 0 else [(x1 - .1, z), (x0 + .1, z)]
        for y0, y1 in ((6.6, 10.4), (10.6, 14.4)):
            if min(h(x0), h(x1)) > y1: vidro((q[0][0], y0, z), (q[1][0], y0, z), (q[1][0], y1, z), (q[0][0], y1, z), .42)
    for y in (6.5, 10.5, 14.5): k = VX * math.sqrt(max(0, 1 - ((y - PAREDE) / CUME) ** 2)); m.tubo("arco", [(-k, y, z), (k, y, z)], .13, 4)
# Lampioes e cestos pendurados.
for x, z in ((-11, 8), (11, 8), (-11, -8), (11, -8)): m.tubo("ferro_esc", [(x, 18.2, z), (x, 8.4, z)], .03); torno("ferro_esc", (x, 7.4, z), [(.34, .8), (.12, 1.05)], 8); torno("lampiao", (x, 7.4, z), [(.2, 0), (.32, .8)], 8, False); torno("ferro_esc", (x, 7.4, z), [(.1, -.12), (.24, 0)], 8)
for x, z in ((0, 9.5), (-20, 0), (18, 14), (3, -17), (-6, 17)): m.tubo("ferro_esc", [(x, 19, z), (x, 9.2, z)], .025); torno("madeira", (x, 8.4, z), [(.3, 0), (.7, .5)], 9, False); moita(x, 8.8, z, 7, 1.3, .4, .5, 1.6, random.choice(("folha2", "folha4"))); cipo((x + .5, 8.8, z), 1.8, "folha2"); flor((x, 9.2, z), .4, random.choice(FLORES), 6)

# ---- la fora: mata na neblina -------------------------------------------------------------------------------
for i in range(52):
    camada = i % 4; a = TAU * i / 52 + random.uniform(-.04, .04); d = (44, 56, 72, 92)[camada] + random.uniform(-4, 4); r = (6.5, 8.5, 12, 16)[camada] * random.uniform(.8, 1.2); y = (5, 9, 13, 17)[camada] * random.uniform(.75, 1.25); x, _, z = polar(d, a); mat = "mata%d" % (camada + 1); copa(x, y, z, r, mat, mat, 6)
    if camada < 2: m.caixa(mat, (x, -2, z), (1.6, y, 1.6))
disco("mata2", (0, -.6, 0), 130, 20)

m.ceu = dict(alto=(.44, .68, .62), meio=(.74, .87, .70), baixo=(.98, .97, .78), nuvem=(1.0, 1.0, .92), nuvem_sombra=(.80, .90, .76), nublado=.40, astro_onde=("v", (-.52, .62, -.58)), astro_raio=.10, astro_cor=(1.0, 1.0, .90), astro_mancha=(1.0, .98, .80))
m.ar = dict(ambient_light_color=(.70, .82, .72), ambient_light_energy=.80, fog_enabled="true", fog_mode=1, fog_light_color=(.84, .93, .76), fog_depth_begin=26.0, fog_depth_end=120.0, fog_density=.70, fog_sky_affect=0.0, glow_enabled="true", glow_intensity=.4, glow_bloom=.02, glow_hdr_threshold=1.0)
m.sol = dict(rumo=(-48, 222, 0), light_color=(1.0, .96, .78), light_energy=1.2)
m.clima = "polen"
m.grava(limpa=True)
conta = sorted(((sum(len(q) - 2 for q in f), k) for k, (v, f, u) in m.malhas.items()), reverse=True); print("PESO", conta[:26])
