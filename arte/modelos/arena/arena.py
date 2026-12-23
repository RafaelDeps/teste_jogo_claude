"""Arena do jogo: coliseu grafitado. Gera arena.glb com uma malha por material.
Uso: blender -b --factory-startup -P arte/modelos/arena/arena.py -- arte/modelos/arena
As medidas do muro e dos degraus precisam bater com CameraContas.altura_do_cenario."""
import math
import os
import random
import sys

import bpy

OUT = os.path.abspath(sys.argv[sys.argv.index("--") + 1])
random.seed(11)
bpy.ops.wm.read_factory_settings(use_empty=True)

CORES = {
    "chao": (0.62, 0.48, 0.32), "pedra": (0.50, 0.36, 0.22), "degrau": (0.56, 0.41, 0.26),
    "fundo": (0.20, 0.13, 0.11), "escura": (0.27, 0.18, 0.13), "metal": (0.07, 0.06, 0.09), "lampada": (1.0, 0.85, 0.5),
    "rosa": (0.85, 0.06, 0.30), "azul": (0.03, 0.48, 0.48), "amarela": (0.95, 0.52, 0.04),
    "branca": (0.88, 0.84, 0.74), "roxa": (0.28, 0.09, 0.42), "preta": (0.03, 0.02, 0.04),
}
malhas = {nome: ([], []) for nome in CORES}
TAU = math.tau


def juntar(mat, verts, faces):
    v, f = malhas[mat]
    base = len(v)
    v.extend(verts)
    f.extend(tuple(i + base for i in face) for face in faces)


def polar(r, a, z):
    return (r * math.cos(a), r * math.sin(a), z)


def anel(mat, r0, r1, z0, z1, seg=96):
    """Anel macico de secao retangular, com as faces para fora."""
    perfil = [(r0, z0), (r1, z0), (r1, z1), (r0, z1)]
    verts = [polar(r, TAU * s / seg, z) for s in range(seg) for r, z in perfil]
    faces = []
    for s in range(seg):
        t = (s + 1) % seg
        for i in range(4):
            j = (i + 1) % 4
            faces.append((s * 4 + i, s * 4 + j, t * 4 + j, t * 4 + i)[::-1])
    juntar(mat, verts, faces)


def caixa(mat, r, a, tam, z, gira=0.0):
    """Caixa a r metros do centro. tam = (fundo, largura, altura); z e o centro."""
    sx, sy, sz = (v / 2 for v in tam)
    verts = []
    for x, y, h in [(-sx, -sy, -sz), (sx, -sy, -sz), (sx, sy, -sz), (-sx, sy, -sz),
                    (-sx, -sy, sz), (sx, -sy, sz), (sx, sy, sz), (-sx, sy, sz)]:
        y, h = y * math.cos(gira) - h * math.sin(gira), y * math.sin(gira) + h * math.cos(gira)
        px = r + x
        verts.append((px * math.cos(a) - y * math.sin(a), px * math.sin(a) + y * math.cos(a), z + h))
    juntar(mat, verts, [(3, 2, 1, 0), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)])


def pintura(mat, r, a0, z0, pontos):
    """Leque pintado na face interna de uma parede. O primeiro ponto e o centro; pontos em metros."""
    verts = [polar(r, a0 + u / r, z0 + v) for u, v in pontos]
    n = len(pontos) - 1
    juntar(mat, verts, [(0, 1 + (i + 1) % n, 1 + i) for i in range(n)])


def estrela(pontas, fora, dentro, estica=1.0, giro=0.0, limite=9.0):
    pts = [(0.0, 0.0)]
    for i in range(pontas * 2):
        a = giro + TAU * i / (pontas * 2)
        r = (fora * random.uniform(0.75, 1.15)) if i % 2 == 0 else dentro
        pts.append((r * math.cos(a) * estica, max(-limite, min(limite, r * math.sin(a)))))
    return pts


def maior(pts, soma):
    return [pts[0]] + [(u + soma * u / max(0.01, math.hypot(u, v)), v + soma * v / max(0.01, math.hypot(u, v)))
                       for u, v in pts[1:]]


def raio(comprimento, grossura):
    """Raio de quadrinho, em tres pedacos."""
    c, g = comprimento / 2, grossura
    return [[(-c * .6, g), (-c, g * 1.9), (-c * .1, g * .9), (c * .05, 0), (-c * .15, -g * .1)],
            [(0, 0), (-c * .35, g * .55), (c * .3, g * .8), (c * .35, -g * .3), (-c * .25, -g * .6)],
            [(c * .5, -g * .7), (0, g * .1), (c * .35, g * .2), (c, -g * 1.9), (c * .1, -g * .7)]]


def grafite(r, a, z, altura, largura):
    """Um desenho por painel: estouro com sombra, raios e riscos."""
    tintas = random.sample(["rosa", "azul", "amarela", "roxa"], 3)
    lim = altura / 2
    for lado in (-1, 1):
        u = lado * largura * 0.36
        risco = [(u, 0), (u - .35, -lim * .9), (u - .15, -lim * .9), (u + .4, lim * .9), (u + .1, lim * .9)]
        pintura(tintas[2], r - 0.02, a, z, risco)
    e = estrela(random.choice([7, 9, 11]), lim * 1.05, lim * 0.5, random.uniform(1.1, 1.5), random.random(), lim * 0.95)
    pintura("preta", r - 0.05, a, z, maior(e, 0.07))
    pintura(tintas[0], r - 0.08, a, z, e)
    pintura("branca", r - 0.11, a, z, [(u * 0.62, v * 0.62) for u, v in e])
    pintura(tintas[1], r - 0.14, a, z, [(u * 0.5, v * 0.5) for u, v in e])
    if random.random() < 0.6:
        for parte in raio(largura * 0.75, lim * 0.28):
            pintura("preta", r - 0.17, a, z, [(u * 1.06, v * 1.25) for u, v in parte])
            pintura("amarela" if tintas[1] != "amarela" else "branca", r - 0.20, a, z, parte)
    for _ in range(4):
        u, comprido = random.uniform(-.8, .8), random.uniform(.2, .5)
        pintura(tintas[0], r - 0.04, a, z - lim * .35, [(u, -.05), (u - .03, .1), (u - .03, -comprido), (u + .03, -comprido), (u + .03, .1)])


R = 12.0
SEG = 96
juntar("chao", [(0, 0, 0)] + [polar(R + 0.05, TAU * i / SEG, 0) for i in range(SEG)],
       [(0, 1 + i, 1 + (i + 1) % SEG) for i in range(SEG)])

# Fundo por baixo de tudo: aparece onde o cenario se abre para mostrar os lutadores.
juntar("fundo", [(0, 0, -0.03)] + [polar(R + 14, TAU * i / SEG, -0.03) for i in range(SEG)],
       [(0, 1 + i, 1 + (i + 1) % SEG) for i in range(SEG)])

# Muro com pilares, grafites e quatro portoes.
anel("pedra", R, R + 0.6, -0.5, 1.95)
anel("escura", R - 0.12, R + 0.75, 1.95, 2.15)
PAINEIS = 24
passo = TAU / PAINEIS
for i in range(PAINEIS):
    a = i * passo
    caixa("escura", R + 0.1, a, (0.5, 0.5, 2.7), 0.95)
    caixa("pedra", R + 0.1, a, (0.6, 0.62, 0.18), 2.38)
    meio = a + passo / 2
    if i % 6 == 2:
        arco = [(0, .2)] + [(1.0, -.95)] + [(math.cos(t * math.pi / 8), .1 + .75 * math.sin(t * math.pi / 8)) for t in range(9)] + [(-1.0, -.95)]
        pintura("escura", R - 0.04, meio, 0.95, maior(arco, 0.14))
        pintura("preta", R - 0.08, meio, 0.95, arco)
        for g in range(-3, 4):
            caixa("metal", R - 0.12, meio + g * 0.25 / R, (0.05, 0.05, 1.6), 0.8)
        caixa("metal", R - 0.12, meio, (0.05, 1.9, 0.06), 1.1)
    elif i % 3 != 0:  # os multiplos de 3 levam arte pintada, posta por jogo/visao/arena.gd
        grafite(R, meio, 0.97, 1.75, 2.4)

# Arquibancada em dois lances, com um muro grafitado no meio.
DEGRAUS, QUEBRA, SALTO = 9, 6, 1.2


def altura(k):
    return 1.5 + 0.6 * k + (SALTO if k >= QUEBRA else 0)


for k in range(DEGRAUS):
    r0 = R + 0.6 + k
    anel("degrau", r0, r0 + 1.02, altura(k) - (0.7 if k != QUEBRA else 1.9), altura(k))
r_meio = R + 0.6 + QUEBRA
for i in range(32):
    a = (i + 0.5) * TAU / 32
    caixa("escura", r_meio, i * TAU / 32, (0.3, 0.35, SALTO + 0.9), altura(QUEBRA) - 0.5)
    if i % 4 == 1:
        pintura("preta", r_meio - 0.03, a, altura(QUEBRA) - 0.6, [(0, 0), (.5, -.6), (.5, .35), (0, .6), (-.5, .35), (-.5, -.6)])
    else:
        grafite(r_meio, a, altura(QUEBRA) - 0.62, 1.05, 2.4)

# Escadas entre os setores: meio degrau a cada degrau.
for i in range(8):
    a = (i + 0.5) * TAU / 8
    for k in range(DEGRAUS - 1):
        if k == QUEBRA - 1:
            continue
        caixa("pedra", R + 0.6 + k + 0.75, a, (0.5, 1.3, 0.3), altura(k) + 0.15)

# Arcada do topo, com um trecho desabado.
ARCOS = 32
rr = R + 0.6 + DEGRAUS + 0.5
base = altura(DEGRAUS - 1)
p = TAU / ARCOS
meia = 0.17 * p
nasce, topo, fundo = base + 2.6, base + 4.6, 0.9
CAIDOS = {5, 6, 7, 19, 20}
anel("pedra", rr - 0.8, rr + 0.8, base - 1.0, base + 0.05)
for i in range(ARCOS):
    a = i * p
    inteiro = i not in CAIDOS and (i - 1) % ARCOS not in CAIDOS
    alto = nasce if inteiro else base + random.uniform(1.0, 2.6)
    caixa("pedra", rr, a, (fundo, 2 * rr * meia, alto - base), (alto + base) / 2)
    if not inteiro:
        caixa("escura", rr, a, (fundo * .8, rr * meia * 1.1, .5), alto + .1, 0.35)
        if i in CAIDOS:
            continue
    a0, a1 = a + meia, a + p - meia
    vao = (a1 - a0) * rr / 2
    corte = [(a - meia, nasce)] + [
        (a0 + (a1 - a0) * k / 12, nasce + math.sqrt(max(0, 1 - (k / 6 - 1) ** 2)) * min(vao, 1.6)) for k in range(13)]
    if (i + 1) % ARCOS in CAIDOS:
        corte = corte[:5]
    verts, faces = [], []
    for ang, z in corte:
        for r in (rr - fundo / 2, rr + fundo / 2):
            verts += [polar(r, ang, z), polar(r, ang, topo)]
    for k in range(len(corte) - 1):
        o, q = 4 * k, 4 * (k + 1)
        faces += [(o, q, q + 1, o + 1)[::-1], (o + 2, o + 3, q + 3, q + 2)[::-1], (o, o + 2, q + 2, q)[::-1], (o + 1, q + 1, q + 3, o + 3)[::-1]]
    ult = 4 * (len(corte) - 1)
    faces += [(0, 1, 3, 2)[::-1], (ult, ult + 2, ult + 3, ult + 1)[::-1]]
    juntar("pedra", verts, faces)
    largura = (corte[-1][0] - corte[0][0]) * rr
    caixa("escura", rr, (corte[0][0] + corte[-1][0]) / 2, (1.3, largura + .05, .35), topo + .17)

# Panos pendurados e torres de luz.
for i, cor in [(1, "rosa"), (9, "azul"), (12, "amarela"), (15, "roxa"), (23, "rosa"), (26, "azul"), (29, "amarela")]:
    a = (i + 0.5) * p
    pintura(cor, rr - 0.75, a, topo - 1.6, [(0, 0), (1.5, 1.6), (0, 1.35), (-1.5, 1.6), (-1.35, -1.2), (-.7, -.7), (0, -1.7), (.6, -.8), (1.3, -1.3)][:1]
            + [(1.5, 1.6), (0, 1.35), (-1.5, 1.6), (-1.35, -1.2), (-.7, -.7), (0, -1.7), (.6, -.8), (1.3, -1.3)])
    pintura("branca", rr - 0.8, a, topo - 1.4, estrela(6, .75, .3))
for i in range(4):
    a = (i + 0.5) * TAU / 4
    rt = r_meio + 0.35
    caixa("escura", rt, a, (0.7, 0.8, 5.0), altura(QUEBRA) + 2.0)
    caixa("metal", rt - 0.1, a, (0.35, 2.9, 1.7), altura(QUEBRA) + 5.2)
    for x in range(4):
        for y in range(2):
            caixa("lampada", rt - 0.3, a + (x - 1.5) * 0.68 / rt, (0.12, 0.5, 0.56), altura(QUEBRA) + 4.83 + y * 0.75)

total = 0
for nome, (verts, faces) in malhas.items():
    m = bpy.data.materials.new(nome)
    m.use_nodes = True
    bsdf = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    bsdf.inputs["Base Color"].default_value = (*CORES[nome], 1)
    me = bpy.data.meshes.new(nome)
    me.from_pydata(verts, [], faces)
    me.materials.append(m)
    bpy.context.scene.collection.objects.link(bpy.data.objects.new(nome, me))
    total += sum(len(f) - 2 for f in faces)
print(f"ARENA malhas={len(malhas)} triangulos={total}")
bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, "arena.glb"), export_format="GLB")
