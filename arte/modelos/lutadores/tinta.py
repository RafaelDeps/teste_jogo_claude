"""Lutador Tinta: moletom com capuz, mascara de gas, tanques de tinta nas costas e a mao pingando.
Uso: blender -b --factory-startup -P arte/modelos/lutadores/tinta.py -- arte/modelos/lutadores"""
import math
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from corpo import Parte, comecar, espelhar, salvar  # noqa: E402

ROXO, ROXO_ESCURO, ROXO_CLARO, ROSA, LIMA = "#5b3a86", "#3b2559", "#7a55ab", "#ff2f92", "#a8f01e"
CALCA, FAIXA, METAL, METAL_ESCURO, PRETO = "#35373a", "#6a5038", "#b9bfc7", "#6f757e", "#0d0911"
BORRACHA, TENIS, SOLA, PELE = "#4b4a50", "#f4f1ea", "#d8d2c6", "#e8a878"
random.seed(5)
comecar()


def respingo(p, centro, normal, raio, cor):
    """Mancha achatada na superficie, com gotas em volta."""
    nx, nz = normal
    lado = (-nz, nx)
    giro = (0, math.degrees(math.atan2(nx, nz)), 0)
    x, y, z = centro
    p.bloco((x, y, z), (raio * 2, raio * 1.8, 0.03), cor, 0.9, giro, 0.12)
    for i in range(7):
        a = math.tau * i / 7 + random.random()
        d = raio * random.uniform(1.05, 1.5)
        t = raio * random.uniform(0.25, 0.55)
        p.bloco((x + lado[0] * math.cos(a) * d, y + math.sin(a) * d, z + lado[1] * math.cos(a) * d), (t, t * 1.3, 0.028), cor, 0.9, giro, 0.12)
    p.bloco((x, y - raio * 1.35, z), (raio * 0.28, raio * 1.3, 0.028), cor, 0.8, giro, 0.12)


t = Parte("tronco")
t.bloco((0, 0.0, 0), (0.32, 0.18, 0.24), CALCA, 0.6)
t.bloco((0, 0.25, 0), (0.47, 0.46, 0.36), ROXO, 0.62, afina=0.12)
t.bloco((0, 0.045, 0), (0.45, 0.09, 0.355), ROXO_ESCURO, 0.55)
t.bloco((0, 0.27, -0.178), (0.022, 0.38, 0.025), ROXO_ESCURO, 0.5)
t.bloco((0, 0.14, -0.172), (0.27, 0.13, 0.04), ROXO_CLARO, 0.45)
for s in (-1, 1):
    t.bola((0.235 * s, 0.4, 0), (0.115, 0.1, 0.125), ROXO)
    t.bloco((0.15 * s, 0.3, -0.165), (0.055, 0.36, 0.04), FAIXA, 0.4, (0, 0, 4 * s))
    t.bloco((0.15 * s, 0.27, -0.19), (0.075, 0.05, 0.025), METAL, 0.35)
    t.tubo((0.04 * s, 0.45, -0.17), (0.05 * s, 0.31, -0.195), 0.01, 0.01, TENIS)
    # Tanques de tinta nas costas: um de cada cor.
    cor = ROSA if s > 0 else LIMA
    t.tubo((0.12 * s, 0.12, 0.27), (0.12 * s, 0.42, 0.27), 0.1, 0.1, METAL)
    t.torno((0.12 * s, 0.27, 0.27), [(0.102, -0.09), (0.107, -0.085), (0.107, 0.085), (0.102, 0.09)], cor, brilho=0.45)
    t.torno((0.12 * s, 0.53, 0.27), [(0.045, -0.03), (0.045, 0.02), (0.02, 0.03), (0.02, 0.06)], METAL_ESCURO)
    t.torno((0.12 * s, 0.6, 0.27), [(0.06, -0.012), (0.066, 0), (0.06, 0.012)], FAIXA)
for i in range(9):
    a = -0.3 + i * 0.42
    t.bola((0.22 + 0.06 * math.sin(a), 0.5 - i * 0.052, 0.27 - 0.03 * i), 0.026, BORRACHA)
respingo(t, (0.12, 0.33, -0.19), (0, -1), 0.05, LIMA)
respingo(t, (-0.13, 0.2, -0.19), (0, -1), 0.06, ROSA)
respingo(t, (0.238, 0.2, 0.0), (1, 0), 0.055, ROSA)
respingo(t, (-0.238, 0.27, 0.02), (-1, 0), 0.05, LIMA)

c = Parte("cabeca")
# Capuz com a boca escura e a ponta para cima.
c.bola((0, 0.21, 0.02), (0.225, 0.24, 0.225), ROXO)
c.ponta((0, 0.33, 0.05), (0, 0.53, 0.13), 0.15, ROXO, curva=0.03)
c.bloco((0, 0.06, 0.01), (0.34, 0.16, 0.32), ROXO_ESCURO, 0.7)
c.bola((0, 0.19, -0.085), (0.165, 0.185, 0.135), PRETO)
for i in range(15):
    a = math.tau * i / 15
    c.bola((0.178 * math.cos(a), 0.195 + 0.2 * math.sin(a), -0.125 - 0.02 * math.cos(2 * a)), (0.036, 0.036, 0.032), ROXO_CLARO)
for s in (-1, 1):
    c.bloco((0.068 * s, 0.245, -0.205), (0.09, 0.042, 0.03), LIMA, 0.55, (0, -12 * s, 20 * s), 1.0)
    # Filtros da mascara.
    c.torno((0.095 * s, 0.1, -0.2), [(0.055, -0.03), (0.068, -0.02), (0.068, 0.02), (0.055, 0.03)], LIMA if s > 0 else ROSA, (s * 0.75, -0.1, -1), 0.5)
    c.torno((0.108 * s, 0.098, -0.225), [(0.042, -0.014), (0.042, 0.014)], BORRACHA, (s * 0.75, -0.1, -1))
c.bloco((0, 0.13, -0.2), (0.12, 0.13, 0.1), BORRACHA, 0.55, afina=0.35)
c.torno((0, 0.075, -0.235), [(0.03, -0.025), (0.034, 0.025)], METAL_ESCURO, (0, -0.3, -1))
respingo(c, (0.13, 0.35, 0.165), (0.55, 0.84), 0.045, ROSA)
respingo(c, (-0.1, 0.24, 0.235), (-0.3, 0.95), 0.05, LIMA)

b = Parte("braco_d")
b.tubo((0, 0, 0), (0, -0.27, 0), 0.108, 0.095, ROXO)
b.bloco((0.075, -0.12, 0), (0.08, 0.12, 0.11), ROXO_CLARO, 0.4)
espelhar(b, "braco_e")

for lado, cor in (("d", ROSA), ("e", LIMA)):
    s = 1 if lado == "d" else -1
    f = Parte("ante_" + lado)
    f.tubo((0, 0, 0), (0, -0.17, 0), 0.098, 0.115, ROXO)
    f.torno((0, -0.215, 0), [(0.08, -0.035), (0.102, -0.02), (0.102, 0.02), (0.09, 0.035)], ROXO_ESCURO)
    respingo(f, (0.108 * s, -0.1, 0), (s, 0), 0.05, cor)

for lado in ("d", "e"):
    s = 1 if lado == "d" else -1
    base, dedo, cor = (ROSA, "#d41672", ROSA) if lado == "d" else (PELE, "#d69468", LIMA)
    m = Parte("mao_" + lado)
    brilho = 0.35 if lado == "d" else 0.0
    m.bloco((0, -0.09, 0), (0.15, 0.15, 0.17), base, 0.6, brilho=brilho)
    for i in range(4):
        z = -0.063 + i * 0.042
        m.bloco((-0.01 * s, -0.165, z), (0.135, 0.062, 0.04), dedo if i % 2 else base, 0.6, brilho=brilho)
    m.bloco((-0.062 * s, -0.08, -0.085), (0.058, 0.11, 0.048), base, 0.6, (18, 0, 0), brilho)
    if lado == "d":
        # Tinta escorrendo.
        for x, z, d in [(0.05, -0.05, 0.1), (-0.03, 0.05, 0.14), (0.03, 0.02, 0.07)]:
            m.tubo((x, -0.17, z), (x, -0.17 - d, z), 0.018, 0.026, ROSA, 0.35)

x = Parte("coxa_d")
x.tubo((0, 0.02, 0), (0, -0.36, 0), 0.118, 0.12, CALCA)
x.bloco((0.115, -0.2, 0), (0.07, 0.17, 0.15), "#45484c", 0.4)
x.bloco((0.13, -0.13, 0), (0.06, 0.05, 0.16), FAIXA, 0.4)
respingo(x, (0.0, -0.24, -0.122), (0, -1), 0.045, ROSA)
espelhar(x, "coxa_e")
k = Parte("canela_d")
k.tubo((0, 0, 0), (0, -0.19, 0), 0.12, 0.125, CALCA)
k.torno((0, -0.22, 0), [(0.085, -0.04), (0.11, -0.02), (0.12, 0.02)], "#26282b")
k.tubo((0, -0.22, 0), (0, -0.32, 0), 0.062, 0.06, "#26282b")
respingo(k, (0.02, -0.09, -0.125), (0, -1), 0.04, LIMA)
espelhar(k, "canela_e")

p = Parte("pe_d")
p.bloco((0, 0.01, 0.02), (0.18, 0.2, 0.19), TENIS, 0.5)
p.bloco((0, -0.045, -0.09), (0.21, 0.13, 0.32), TENIS, 0.6)
p.bloco((0, -0.1, -0.06), (0.23, 0.045, 0.39), SOLA, 0.45)
p.bloco((0, 0.05, -0.075), (0.11, 0.14, 0.06), "#ffffff", 0.5, (30, 0, 0))
for i in range(3):
    p.bloco((0, 0.005 + 0.035 * i, -0.13 + 0.035 * i), (0.13, 0.016, 0.03), ROXO_ESCURO, 0.6, (35, 0, 0))
respingo(p, (0.102, -0.04, -0.08), (1, 0), 0.032, ROSA)
respingo(p, (0.0, 0.03, 0.112), (0, 1), 0.035, LIMA)
espelhar(p, "pe_e")

salvar("tinta")
