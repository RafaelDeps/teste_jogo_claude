"""Lutador O Apostador, visual provisorio: capuz, sobretudo preto com duas abas e mascara clara de metal:
um rosto humano gravado com espirais, queixeira em placas e um ouros na testa. Desenho feito aqui.
Uso: blender -b --factory-startup -P arte/modelos/lutadores/apostador.py -- arte/modelos/lutadores"""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from corpo import Parte, comecar, espelhar, linear, salvar  # noqa: E402
from mathutils import Vector  # noqa: E402

CASACO, CASACO_CLARO, CASACO_ESCURO, FORRO, FORRO_CLARO = "#2b2636", "#443c56", "#19151f", "#6d2fd6", "#9a5bff"
MASCARA, MASCARA_SOMBRA, FENDA, ACESO = "#f6f2e9", "#cfc8bd", "#0c0812", "#b98aff"
METAL, METAL_ESCURO, LUVA, LUVA_CLARA, CALCA, SOLA = "#b9bdc9", "#6c7080", "#17131c", "#39324a", "#332d3d", "#0f0c13"
QUEIXEIRA, GRAVADO = "#b3aebd", "#3a2752"
comecar()


def losango(p, centro, tam, cor, fundo=0.02, brilho=0.0):
    x, y, z = centro
    p.placa([(x, y + tam), (x + tam * 0.62, y), (x, y - tam), (x - tam * 0.62, y)], fundo, cor, brilho, z)


t = Parte("tronco")
t.bloco((0, 0.0, 0), (0.33, 0.2, 0.25), CALCA, 0.6)
t.bloco((0, 0.27, -0.02), (0.34, 0.44, 0.27), FORRO, 0.6)
for y in (0.16, 0.26, 0.36):
    t.bola((0, y, -0.165), 0.018, METAL)
for s in (-1, 1):
    # Casaco aberto: cada lado e uma peca, com lapela larga em bico.
    t.bloco((0.165 * s, 0.25, 0.0), (0.24, 0.5, 0.36), CASACO, 0.42, (0, 0, -4 * s), afina=-0.18)
    t.placa([(0.05 * s, 0.1), (0.1 * s, 0.46), (0.25 * s, 0.44), (0.2 * s, 0.3), (0.13 * s, 0.27)][::s], 0.03, CASACO_CLARO, z=-0.195)
    t.bloco((0.27 * s, 0.43, 0), (0.2, 0.13, 0.27), CASACO_CLARO, 0.4, (0, 0, -14 * s))
    t.bloco((0.355 * s, 0.415, 0), (0.05, 0.06, 0.25), FORRO, 0.4, (0, 0, -14 * s))
    # Gola alta que abre para fora.
    t.bloco((0.135 * s, 0.56, 0.05), (0.06, 0.24, 0.26), CASACO, 0.4, (0, -16 * s, -20 * s))
    t.bloco((0.112 * s, 0.555, 0.03), (0.03, 0.2, 0.22), FORRO, 0.4, (0, -16 * s, -20 * s))
t.bloco((0, 0.28, 0.12), (0.4, 0.46, 0.17), CASACO, 0.45)
t.bloco((0, 0.56, 0.15), (0.26, 0.24, 0.05), CASACO, 0.4, (-12, 0, 0))
t.bloco((0, 0.05, 0), (0.42, 0.07, 0.36), CASACO_ESCURO, 0.4)
t.bloco((0, 0.05, -0.185), (0.1, 0.09, 0.03), METAL, 0.3)
losango(t, (0, 0.05, -0.205), 0.032, FORRO)
losango(t, (0, 0.3, 0.215), 0.12, FORRO, 0.03, 0.15)
losango(t, (0, 0.3, 0.225), 0.055, CASACO, 0.035)
t.tubo((0, 0.42, 0), (0, 0.52, 0), 0.085, 0.08, LUVA)


# --- Cabeca: rosto humano de metal claro, gravado, no fundo de um capuz em bico. Desenho proprio.
def suave(a, b, v):
    t = min(1.0, max(0.0, (v - a) / (b - a)))
    return t * t * (3 - 2 * t)


def curva(pontos, partes=8):
    """Linha que passa por todos os pontos (Catmull-Rom)."""
    p = [pontos[0]] + list(pontos) + [pontos[-1]]
    saida = []
    for i in range(1, len(p) - 2):
        for k in range(partes):
            t = k / partes
            saida.append(tuple(0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3)
                               for a, b, c, d in zip(p[i - 1], p[i], p[i + 1], p[i + 2])))
    return saida + [tuple(pontos[-1])]


def valor(tabela, y):
    for (y0, v0), (y1, v1) in zip(tabela, tabela[1:]):
        if y <= y1:
            return v0 + (v1 - v0) * suave(y0, y1, y)
    return tabela[-1][1]


def ate_linha(x, y, linha):
    menor = 9.0
    for (ax, ay), (bx, by) in zip(linha, linha[1:]):
        dx, dy = bx - ax, by - ay
        t = max(0.0, min(1.0, ((x - ax) * dx + (y - ay) * dy) / (dx * dx + dy * dy + 1e-12)))
        menor = min(menor, math.hypot(x - ax - t * dx, y - ay - t * dy))
    return menor


def espiral(cx, cy, raio, voltas, giro, sentido=1):
    n = int(16 * voltas)
    return [(cx + raio * (1 - 0.86 * i / n) * math.cos(giro + sentido * math.tau * voltas * i / n),
             cy + raio * (1 - 0.86 * i / n) * math.sin(giro + sentido * math.tau * voltas * i / n)) for i in range(n + 1)]


LARGURA = [(0.0, 0.034), (0.035, 0.07), (0.1, 0.116), (0.19, 0.142), (0.3, 0.138), (0.37, 0.118)]
# Riscos gravados num lado; o outro lado e o espelho.
RISCOS = [
    espiral(0.092, 0.172, 0.027, 1.6, 2.2),
    curva([(0.066, 0.186), (0.056, 0.165), (0.062, 0.143), (0.082, 0.132)]),
    curva([(0.121, 0.183), (0.127, 0.162), (0.117, 0.14)]),
    espiral(0.078, 0.325, 0.022, 1.4, -0.6, -1),
    curva([(0.098, 0.313), (0.112, 0.33), (0.108, 0.352)]),
    curva([(0.03, 0.3), (0.04, 0.325), (0.034, 0.36)]),
]


def boca(x):
    """Onde a queixeira comeca: um bico no meio, caindo para os lados."""
    return 0.136 - 0.5 * abs(x)


def rosto(x, y):
    """Quanto a chapa avanca neste ponto, e a cor dela."""
    ax = abs(x)
    f = 0.0
    # Nariz reto de quina viva, que sobe ate virar a placa da testa.
    if y > 0.138:
        largo = 0.017 + 0.012 * suave(0.26, 0.15, y) + 0.016 * suave(0.28, 0.33, y)
        alto = 0.05 * suave(0.138, 0.15, y) * (1 - 0.62 * suave(0.155, 0.27, y)) * (1 - 0.6 * suave(0.28, 0.36, y))
        f += alto * (1 - suave(largo * 0.45, largo, ax))
    # Sobrancelha pesada, caindo para o nariz, com a orbita funda logo abaixo.
    crista = 0.262 + 0.3 * (ax - 0.02)
    if ax > 0.016:
        f += 0.024 * suave(crista - 0.004, crista + 0.004, y) * (1 - suave(crista + 0.012, crista + 0.05, y)) * suave(0.016, 0.03, ax)
        f -= 0.02 * suave(crista - 0.062, crista - 0.03, y) * (1 - suave(crista - 0.006, crista + 0.002, y)) * suave(0.016, 0.03, ax)
    # Maca do rosto alta e chanfrada.
    f += 0.02 * math.exp(-((ax - 0.085) / 0.034) ** 2 - ((y - 0.176) / 0.03) ** 2)
    cor, risco = MASCARA, 9.0
    em_baixo = boca(ax) - y
    if em_baixo > 0:
        # Queixeira: outra chapa, por cima, com quina no meio e um vinco em V.
        f += 0.012 * suave(-0.002, 0.012, em_baixo) + 0.026 * max(0.0, 1 - ax / 0.06) * suave(0.0, 0.03, em_baixo)
        cor = QUEIXEIRA
        risco = min(abs(em_baixo - 0.05) * 0.894, 9.0 if em_baixo > 0.05 else ax * 1.2)
    risco = min(risco, abs(em_baixo) * 0.894)
    # Olho em amendoa, preto, com um fio aceso.
    ox, oy = ax - 0.07, y - 0.229 - 0.2 * (ax - 0.07)
    if abs(ox) < 0.041:
        meia = 0.0155 * (1 - (ox / 0.041) ** 2) ** 0.8
        if abs(oy) < meia:
            f -= 0.016
            cor = FENDA
        risco = min(risco, abs(abs(oy) - meia))
    if cor == MASCARA:
        risco = min([risco] + [ate_linha(ax, y, r) for r in RISCOS])
    ouros = ax * 1.6 + abs(y - 0.318)
    if ouros < 0.023:
        cor = FORRO
    risco = min(risco, abs(ouros - 0.023) / 1.6)
    # A linha some aos poucos nas beiras: sem isso ela serrilha na grade da malha.
    fundo = 1 - suave(0.0012, 0.0036, risco)
    claro = 0.0 if cor == FENDA else 0.14
    return f - 0.002 * fundo, [a + (b - a) * fundo for a, b in zip([*linear(cor), 1.0 - claro], [*linear(GRAVADO), 1.0])]


def fazer_mascara(p, colunas=128, linhas=176):
    base = len(p.verts)
    for i in range(linhas + 1):
        y = 0.37 * i / linhas
        w = valor(LARGURA, y)
        for j in range(colunas + 1):
            u = -1 + 2 * j / colunas
            f, cor = rosto(u * w, y)
            # Some na borda, para a chapa fechar limpa.
            f *= 1 - suave(0.86, 1.0, abs(u))
            z = -0.19 + 0.085 * abs(u) ** 2.3 - 0.018 * math.sin(math.pi * y / 0.37) + 0.02 * suave(0.3, 0.37, y) - f
            p.verts.append(Vector((u * w, y, z)))
            p.cores.append(tuple(cor))
    n = colunas + 1
    for i in range(linhas):
        for j in range(colunas):
            a = base + i * n + j
            p.faces.append((a, a + 1, a + n + 1, a + n))
    # Costas: a borda inteira fecha num ponto dentro da cabeca.
    volta = [base + j for j in range(colunas)] + [base + i * n + colunas for i in range(linhas)]
    volta += [base + linhas * n + j for j in range(colunas, 0, -1)] + [base + i * n for i in range(linhas, 0, -1)]
    p.verts.append(Vector((0, 0.19, -0.06)))
    p.cores.append((*linear(FENDA), 1.0))
    p.faces += [(volta[(k + 1) % len(volta)], volta[k], len(p.verts) - 1) for k in range(len(volta))]


def fazer_capuz(p):
    """Do bico da frente ate a ponta caida atras, com forro por dentro."""
    lado = curva([(0.13, -0.03, -0.05), (0.196, 0.08, -0.12), (0.212, 0.2, -0.145), (0.172, 0.34, -0.175), (0.088, 0.418, -0.225), (0.0, 0.43, -0.3)], 6)
    borda = lado + [(-x, y, z) for x, y, z in reversed(lado[:-1])]
    aneis = [(0.0, 1.0), (0.12, 1.05), (0.3, 1.08), (0.5, 1.02), (0.68, 0.86), (0.82, 0.62), (0.93, 0.34)]
    n, cascas = len(borda), []
    for escala, cor, dentro in ((1.0, CASACO, False), (0.9, CASACO_ESCURO, True)):
        base = len(p.verts)
        for t, k in aneis:
            for x, y, z in borda:
                p.verts.append(Vector((x * k * escala, 0.2 + 0.1 * t * t + (y - 0.2) * k * escala, z * (1 - t) + 0.34 * t * escala)))
                p.cores.append((*linear(cor), 1.0))
        p.verts.append(Vector((0, 0.3, 0.4 * escala)))
        p.cores.append((*linear(cor), 1.0))
        for i in range(len(aneis) - 1):
            for j in range(n - 1):
                a = base + i * n + j
                f = (a, a + 1, a + n + 1, a + n)
                p.faces.append(f[::-1] if dentro else f)
        topo = base + (len(aneis) - 1) * n
        for j in range(n - 1):
            f = (topo + j, topo + j + 1, len(p.verts) - 1)
            p.faces.append(f[::-1] if dentro else f)
        # Beira da casca: sobe por um lado, passa pela ponta e desce pelo outro.
        lados = [[base + i * n + j for i in range(len(aneis))] for j in (0, n - 1)]
        cascas.append([base + j for j in range(n)] + lados[1][1:] + [len(p.verts) - 1] + lados[0][:0:-1])
    # As duas cascas se fecham na beira; soltas, o Blender nao sabe qual lado e o de fora.
    fora, dentro = cascas
    for k in range(len(fora)):
        m = (k + 1) % len(fora)
        p.faces.append((fora[m], fora[k], dentro[k], dentro[m]))
    # Barra dobrada: uma fita grossa e continua em volta da abertura.
    base, voltas = len(p.verts), 10
    for x, y, z in borda:
        fora = Vector((x, y - 0.2, 0)).normalized()
        for k in range(voltas):
            a = math.tau * k / voltas
            p.verts.append(Vector((x, y, z)) + fora * (0.013 * math.cos(a)) + Vector((0, 0, 0.026 * math.sin(a))))
            p.cores.append((*linear(CASACO_CLARO), 1.0))
    for i in range(n - 1):
        for k in range(voltas):
            a, b = base + i * voltas + k, base + i * voltas + (k + 1) % voltas
            p.faces.append((a, b, b + voltas, a + voltas))
    p.faces += [tuple(range(base + voltas - 1, base - 1, -1)), tuple(range(len(p.verts) - voltas, len(p.verts)))]


c = Parte("cabeca")
fazer_capuz(c)
c.bloco((0, 0.03, 0.03), (0.26, 0.17, 0.26), CASACO_ESCURO, 0.7)
c.bola((0, 0.2, 0.0), (0.165, 0.2, 0.17), FENDA)
# O pano que cai na nuca e fecha o capuz por tras.
c.bola((0, 0.13, 0.12), (0.19, 0.22, 0.18), CASACO)
c.bloco((0, 0.0, 0.13), (0.36, 0.2, 0.24), CASACO, 0.6)
fazer_mascara(c)
for s in (-1, 1):
    c.bloco((0.068 * s, 0.228, -0.176), (0.05, 0.007, 0.012), ACESO, 0.6, (0, -14 * s, 11 * s), 1.0)
    # Pinos que prendem a queixeira.
    c.bola((0.098 * s, 0.112, -0.178), 0.009, METAL_ESCURO)

b = Parte("braco_d")
b.tubo((0, 0, 0), (0, -0.27, 0), 0.105, 0.09, CASACO)
b.bloco((0.085, -0.13, 0), (0.05, 0.16, 0.09), CASACO_CLARO, 0.4)
espelhar(b, "braco_e")

for lado in ("d", "e"):
    f = Parte("ante_" + lado)
    # Manga larga virada, com o forro a mostra.
    f.tubo((0, 0, 0), (0, -0.14, 0), 0.092, 0.115, CASACO)
    f.torno((0, -0.175, 0), [(0.115, -0.045), (0.142, -0.03), (0.138, 0.03), (0.118, 0.045)], CASACO_CLARO)
    f.torno((0, -0.222, 0), [(0.1, -0.012), (0.132, -0.006), (0.132, 0.01), (0.1, 0.014)], FORRO)
    if lado == "d":
        # A corrente vive enrolada no braco que lanca.
        for i in range(3):
            f.torno((0, -0.03 - 0.045 * i, 0), [(0.1, -0.012), (0.118, 0), (0.1, 0.012)], METAL if i % 2 == 0 else METAL_ESCURO, (0.22, 1, 0.12 * (-1) ** i))

for lado in ("d", "e"):
    s = 1 if lado == "d" else -1
    m = Parte("mao_" + lado)
    m.bloco((0, -0.09, 0), (0.15, 0.15, 0.17), LUVA, 0.55)
    for i in range(4):
        z = -0.063 + i * 0.042
        m.bloco((-0.01 * s, -0.165, z), (0.135, 0.065, 0.039), LUVA_CLARA if i % 2 else LUVA, 0.55)
    m.bloco((-0.062 * s, -0.08, -0.085), (0.058, 0.11, 0.048), LUVA_CLARA, 0.55, (18, 0, 0))
    # Costas da luva marcadas como a face de um dado: 5 na mao que joga, 2 na outra.
    pontos = [(-1, -1), (1, -1), (0, 0), (-1, 1), (1, 1)] if lado == "d" else [(-1, 1), (1, -1)]
    for x, y in pontos:
        m.bloco((0.078 * s, -0.09 + 0.04 * y, 0.045 * x), (0.014, 0.026, 0.026), MASCARA, 0.9)

x = Parte("coxa_d")
x.tubo((0, 0.02, 0), (0, -0.36, 0), 0.11, 0.105, CALCA)
# Saia do casaco: anda com a coxa e abre para o lado.
x.bloco((0.085, -0.17, 0.02), (0.09, 0.46, 0.3), CASACO, 0.35, (0, 0, 9), afina=0.2)
x.bloco((0.115, -0.375, 0.02), (0.1, 0.04, 0.33), FORRO, 0.35, (0, 0, 9))
espelhar(x, "coxa_e")
k = Parte("canela_d")
k.tubo((0, 0, 0), (0, -0.12, 0), 0.105, 0.1, CALCA)
k.tubo((0, -0.1, 0), (0, -0.3, 0), 0.115, 0.095, LUVA)
k.torno((0, -0.09, 0), [(0.11, -0.03), (0.13, -0.015), (0.13, 0.02), (0.112, 0.03)], LUVA_CLARA)
for y in (-0.17, -0.24):
    k.bloco((0.02, y, 0), (0.225, 0.03, 0.225), METAL_ESCURO, 0.6)
espelhar(k, "canela_e")

p = Parte("pe_d")
p.bloco((0, 0.01, 0.02), (0.18, 0.2, 0.19), LUVA, 0.5)
p.bloco((0, -0.045, -0.09), (0.2, 0.13, 0.32), LUVA, 0.5, afina=0.15)
p.ponta((0, -0.05, -0.2), (0, -0.045, -0.31), 0.075, METAL)
p.bloco((0, -0.1, -0.06), (0.22, 0.045, 0.37), SOLA, 0.4)
espelhar(p, "pe_e")

# Um gomo das duas abas de tras do casaco; o jogo encadeia varios para elas voarem.
s = Parte("aba")
s.bloco((0, -0.075, 0), (0.25, 0.185, 0.03), CASACO, 0.35)
s.bloco((0, -0.075, -0.014), (0.21, 0.185, 0.02), FORRO, 0.35)
s.bloco((0.118, -0.075, 0.004), (0.02, 0.185, 0.034), CASACO_CLARO, 0.35)
s.bloco((-0.118, -0.075, 0.004), (0.02, 0.185, 0.034), CASACO_CLARO, 0.35)

salvar("apostador")
