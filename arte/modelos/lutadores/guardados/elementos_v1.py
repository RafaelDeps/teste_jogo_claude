"""Lutador dos Elementos: luva de fogo, luva de agua, cachecol de ar e botas de pedra.
Uso: blender -b --factory-startup -P arte/modelos/lutadores/elementos.py -- arte/modelos/lutadores"""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from corpo import Parte, comecar, espelhar, salvar  # noqa: E402

PELE, CABELO, CABELO_LUZ, CREME, VERMELHO = "#e8a878", "#e8501a", "#ff8a2a", "#efe2c4", "#d63a34"
REGATA, CALCA, BARRA, CACHECOL = "#33363f", "#4d3b30", "#6d574a", "#6cc4e6"
ROCHA, ROCHA_ESCURA, LAVA, FOGO, FOGO_ESCURO = "#8d867c", "#5f5951", "#ffb52a", "#d8481a", "#8c2c14"
AGUA, AGUA_ESCURA, ESPUMA, PRETO, BRANCO = "#2a72c8", "#1b4a8e", "#a8e2f8", "#1c1520", "#fbf6ea"

comecar()

t = Parte("tronco")
t.bloco((0, 0.0, 0), (0.34, 0.2, 0.25), CALCA, 0.6)
t.bloco((0, 0.24, -0.01), (0.34, 0.44, 0.24), REGATA, 0.6)
# Colete aberto na frente, com barra e bolsos.
for s in (-1, 1):
    t.bloco((0.145 * s, 0.25, -0.005), (0.19, 0.42, 0.33), CREME, 0.5, (0, 0, -3 * s))
    t.bloco((0.055 * s, 0.25, -0.15), (0.045, 0.4, 0.05), VERMELHO, 0.4, (0, 0, -3 * s))
    t.bloco((0.15 * s, 0.05, -0.005), (0.19, 0.08, 0.34), VERMELHO, 0.5)
    t.bloco((0.17 * s, 0.17, -0.165), (0.025, 0.11, 0.03), VERMELHO, 0.5, (0, 0, 28 * s))
    t.bola((0.245 * s, 0.41, 0), (0.095, 0.085, 0.11), CREME)
    t.torno((0.285 * s, 0.4, 0), [(0.085, -0.02), (0.1, 0.0), (0.085, 0.02)], VERMELHO, (s, -0.25, 0))
    # Gola levantada.
    t.bloco((0.15 * s, 0.5, 0.03), (0.05, 0.17, 0.24), VERMELHO, 0.5, (0, 14 * s, -24 * s))
t.bloco((0, 0.27, 0.14), (0.36, 0.42, 0.07), CREME, 0.5)
# Redemoinho nas costas: e o lado que o jogador ve a luta toda.
for i in range(16):
    a = i * 0.62
    r = 0.125 * (1 - i / 20)
    t.bola((r * math.cos(a), 0.28 + r * math.sin(a), 0.178), (0.026 * (1 - i / 30),) * 2 + (0.016,), CACHECOL)
t.bloco((0, 0.5, 0.115), (0.24, 0.16, 0.05), VERMELHO, 0.5, (-14, 0, 0))
t.tubo((0, 0.42, 0), (0, 0.54, 0), 0.075, 0.07, PELE)
# Cachecol enrolado.
t.torno((0, 0.49, -0.01), [(0.1, -0.055), (0.165, -0.03), (0.175, 0.01), (0.13, 0.05)], CACHECOL)
t.torno((0, 0.53, -0.015), [(0.09, -0.035), (0.145, -0.01), (0.14, 0.03), (0.09, 0.05)], "#8ad4f0", (0.12, 1, 0.1))
t.bloco((0.02, 0.0, -0.13), (0.07, 0.05, 0.03), LAVA, 0.4)

c = Parte("cabeca")
c.bola((0, 0.2, 0), (0.175, 0.19, 0.18), PELE)
c.bloco((0, 0.1, -0.045), (0.22, 0.16, 0.2), PELE, 0.75)
for s in (-1, 1):
    c.bola((0.175 * s, 0.18, 0.01), (0.03, 0.045, 0.035), PELE)
    c.bloco((0.072 * s, 0.195, -0.165), (0.085, 0.075, 0.03), BRANCO, 0.7)
    c.bola((0.066 * s, 0.193, -0.18), (0.014, 0.022, 0.008), PRETO)
    c.bloco((0.078 * s, 0.25, -0.172), (0.1, 0.026, 0.03), FOGO_ESCURO, 0.6, (0, 0, 16 * s))
c.bola((0, 0.15, -0.178), (0.018, 0.022, 0.02), "#dd9a6a")
c.bloco((0.018, 0.092, -0.142), (0.075, 0.013, 0.02), "#7c3426", 0.6, (0, 0, 10))
c.bloco((0.1, 0.135, -0.13), (0.055, 0.022, 0.02), "#f6d8b0", 0.5, (0, -35, 24))
# Cabelo: base, franja em mechas e rabo espetado para cima.
c.bola((0, 0.255, 0.03), (0.192, 0.165, 0.19), CABELO)
for x, y, dx, dy in [(-0.13, 0.33, -0.09, -0.12), (-0.06, 0.36, -0.05, -0.12), (0.02, 0.37, 0.05, -0.13), (0.1, 0.35, 0.09, -0.13)]:
    c.ponta((x, y, -0.1), (x + dx, y + dy, -0.2), 0.062, CABELO, curva=0.045)
for s in (-1, 1):
    c.ponta((0.165 * s, 0.24, -0.03), (0.215 * s, 0.05, -0.06), 0.04, CABELO)
    c.ponta((0.15 * s, 0.26, 0.09), (0.27 * s, 0.17, 0.17), 0.06, CABELO, curva=0.02)
c.ponta((0, 0.2, 0.15), (0.0, 0.05, 0.24), 0.09, CABELO)
c.torno((0, 0.42, 0.05), [(0.06, -0.03), (0.075, 0), (0.06, 0.03)], VERMELHO)
for a, comp, alto in [(0.2, 0.19, 0.1), (1.2, 0.2, 0.17), (2.2, 0.21, 0.12), (3.3, 0.2, 0.18), (4.3, 0.18, 0.09), (5.3, 0.2, 0.15)]:
    c.ponta((0, 0.43, 0.05), (comp * math.cos(a), 0.45 + alto, 0.05 + comp * math.sin(a)), 0.07, CABELO, curva=0.06)
c.ponta((0, 0.43, 0.05), (0.03, 0.7, 0.08), 0.085, CABELO_LUZ, 0.15)

b = Parte("braco_d")
b.tubo((0, 0, 0), (0, -0.27, 0), 0.085, 0.066, PELE)
b.bola((0.012, -0.12, -0.02), (0.08, 0.09, 0.08), PELE)
espelhar(b, "braco_e")

# Antebracos com o comeco das luvas.
f = Parte("ante_d")
f.tubo((0, 0, 0), (0, -0.12, 0), 0.066, 0.075, PELE)
f.torno((0, 0, 0), [(0.085, -0.25), (0.105, -0.2), (0.135, -0.07), (0.115, -0.055)], FOGO)
f.torno((0, 0, 0), [(0.12, -0.23), (0.128, -0.21), (0.12, -0.19)], FOGO_ESCURO)
for i in range(6):
    a = i * math.tau / 6
    f.bloco((0.115 * math.cos(a), -0.085, 0.115 * math.sin(a)), (0.075, 0.1, 0.05), FOGO_ESCURO if i % 2 else FOGO, 0.35,
            (0, 90 - math.degrees(a), 0))
    f.bloco((0.122 * math.cos(a + 0.5), -0.14, 0.122 * math.sin(a + 0.5)), (0.016, 0.1, 0.016), LAVA, 0.6, (0, 0, 8), 1.0)

g = Parte("ante_e")
g.tubo((0, 0, 0), (0, -0.12, 0), 0.066, 0.075, PELE)
g.torno((0, 0, 0), [(0.085, -0.25), (0.105, -0.2), (0.13, -0.07), (0.11, -0.055)], AGUA)
g.torno((0, 0, 0), [(0.118, -0.235), (0.127, -0.21), (0.118, -0.19)], AGUA_ESCURA)
for i in range(7):
    a = i * math.tau / 7
    topo = 0.02 + 0.03 * (i % 2)
    g.ponta((0.11 * math.cos(a), -0.1, 0.11 * math.sin(a)), (0.17 * math.cos(a + 0.35), topo, 0.17 * math.sin(a + 0.35)), 0.055,
            ESPUMA if i % 2 else "#5ab0e8", 0.1, 0.035)


def punho(nome, cor, escura, detalhe, brilho):
    """Punho fechado: dorso, quatro dedos dobrados e polegar."""
    m = Parte(nome)
    lado = 1 if nome.endswith("_d") else -1
    m.bloco((0, -0.1, 0), (0.19, 0.17, 0.2), cor, 0.45)
    for i in range(4):
        z = -0.075 + i * 0.05
        m.bloco((-0.01 * lado, -0.185, z), (0.17, 0.075, 0.046), escura if i % 2 else cor, 0.5)
        m.bloco((-0.085 * lado, -0.13, z), (0.05, 0.11, 0.044), escura if i % 2 else cor, 0.5)
        m.bola((0.075 * lado, -0.19, z), (0.026, 0.024, 0.02), detalhe, brilho)
    m.bloco((-0.075 * lado, -0.09, -0.1), (0.07, 0.13, 0.055), cor, 0.55, (18, 0, 0))
    return m


m = punho("mao_d", FOGO, FOGO_ESCURO, LAVA, 1.0)
for z, g_ in [(-0.04, 35), (0.03, -30), (0.065, 20)]:
    m.bloco((0.094, -0.09, z), (0.014, 0.1, 0.016), LAVA, 0.6, (g_, 0, 0), 1.0)
m = punho("mao_e", AGUA, AGUA_ESCURA, ESPUMA, 0.25)
for i in range(9):
    a = i * 0.7
    r = 0.055 * (1 - i / 12)
    m.bola((-0.095, -0.09 + r * math.sin(a), r * math.cos(a)), (0.01, 0.014, 0.014), ESPUMA, 0.25)

x = Parte("coxa_d")
x.tubo((0, 0.02, 0), (0, -0.36, 0), 0.115, 0.118, CALCA)
espelhar(x, "coxa_e")
k = Parte("canela_d")
k.tubo((0, 0, 0), (0, -0.16, 0), 0.118, 0.135, CALCA)
k.torno((0, -0.19, 0), [(0.1, -0.06), (0.142, -0.04), (0.146, 0.0), (0.125, 0.035)], BARRA)
k.tubo((0, -0.2, 0), (0, -0.32, 0), 0.062, 0.06, "#c9bba4")
espelhar(k, "canela_e")

p = Parte("pe_d")
p.bloco((0, 0.0, 0.01), (0.2, 0.2, 0.21), ROCHA, 0.38, afina=-0.12)
p.bloco((0, -0.055, -0.09), (0.225, 0.13, 0.33), ROCHA, 0.4)
p.bloco((0, -0.045, -0.2), (0.2, 0.12, 0.13), ROCHA_ESCURA, 0.35, (12, 0, 0))
p.bloco((0, -0.108, -0.06), (0.25, 0.035, 0.4), ROCHA_ESCURA, 0.35)
p.bloco((0, 0.03, -0.075), (0.23, 0.06, 0.1), "#a8a196", 0.35, (28, 0, 0))
p.bloco((0.06, 0.05, 0.1), (0.1, 0.12, 0.05), "#a8a196", 0.35, (0, 0, 14))
p.bloco((0, 0.07, 0.115), (0.02, 0.07, 0.016), "#8fd18a", 0.5, (0, 0, 20), 0.4)
espelhar(p, "pe_e")

# Um gomo do cachecol; o jogo encadeia varios para a ponta voar.
s = Parte("fita")
s.bloco((0, -0.075, 0), (0.17, 0.19, 0.024), CACHECOL, 0.5)

salvar("elementos")
