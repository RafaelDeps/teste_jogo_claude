"""Lutador Arsenal: moicano, oculos de solda, braco mecanico e mochila de ferramentas.
Uso: blender -b --factory-startup -P arte/modelos/lutadores/arsenal.py -- arte/modelos/lutadores"""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from corpo import Parte, comecar, espelhar, salvar  # noqa: E402

PELE, PELE_ESCURA, MOICANO, MOICANO_LUZ = "#dd9c70", "#c98459", "#ffd01a", "#fff07a"
COLETE, COLETE_CLARO, COLETE_ESCURO, CAMISA = "#1f5a5e", "#2e7c80", "#143c40", "#b7a586"
COURO, COURO_ESCURO, METAL, METAL_ESCURO, METAL_CLARO = "#7a5232", "#523520", "#8f97a1", "#565d68", "#c6ccd3"
CALCA, CALCA_CLARA, FAIXA, FAIXA_ESCURA, LENTE, LARANJA = "#5c5a42", "#777455", "#d8c9a6", "#b5a47f", "#ffb02a", "#ff7a1a"
comecar()

t = Parte("tronco")
t.bloco((0, 0.0, 0), (0.38, 0.2, 0.28), CALCA, 0.55)
t.bloco((0, 0.06, 0), (0.4, 0.065, 0.3), COURO, 0.4)
t.bloco((0, 0.06, -0.15), (0.1, 0.07, 0.03), METAL_CLARO, 0.3)
t.bloco((0, 0.27, -0.01), (0.36, 0.44, 0.28), CAMISA, 0.6)
for s in (-1, 1):
    t.bloco((0.165 * s, 0.28, -0.005), (0.23, 0.42, 0.37), COLETE, 0.45, (0, 0, -3 * s), afina=-0.12)
    t.bloco((0.2 * s, 0.025, -0.02), (0.1, 0.12, 0.2), COURO, 0.4)
    t.bloco((0.17 * s, 0.17, -0.2), (0.1, 0.1, 0.05), COURO, 0.35)
    t.bloco((0.17 * s, 0.205, -0.207), (0.11, 0.04, 0.055), COURO_ESCURO, 0.35)
    t.bloco((0.13 * s, 0.4, -0.17), (0.06, 0.16, 0.05), COURO, 0.4, (0, 0, 8 * s))
    # Ombreiras com espinhos.
    t.bloco((0.285 * s, 0.43, 0), (0.2, 0.12, 0.25), COLETE_CLARO, 0.55, (0, 0, -20 * s))
    for z in (-0.07, 0.07):
        t.ponta((0.3 * s, 0.47, z), (0.4 * s, 0.6, z * 1.3), 0.04, METAL_CLARO)
    t.bloco((0.12 * s, 0.53, 0.0), (0.06, 0.15, 0.24), COLETE_ESCURO, 0.5, (0, 12 * s, -22 * s))
for y in (0.34, 0.17):
    t.bloco((0, y, -0.175), (0.2, 0.04, 0.04), COURO, 0.4)
    t.bloco((0, y, -0.2), (0.075, 0.055, 0.025), METAL, 0.3)
t.tubo((0, 0.42, 0), (0, 0.54, 0), 0.095, 0.085, PELE)
# Mochila de ferramentas: caixa, alca, martelo e chave.
t.bloco((0, 0.3, 0.27), (0.42, 0.36, 0.2), METAL, 0.25)
t.bloco((0, 0.44, 0.27), (0.44, 0.05, 0.22), METAL_ESCURO, 0.25)
t.bloco((0, 0.24, 0.375), (0.24, 0.14, 0.02), LARANJA, 0.3, brilho=0.15)
for i in range(3):
    t.bloco((-0.07 + i * 0.07, 0.24, 0.387), (0.028, 0.13, 0.012), COURO_ESCURO, 0.3, (0, 0, 24))
for x in (-0.18, 0.18):
    for y in (0.17, 0.36):
        t.bola((x, y, 0.37), 0.017, METAL_CLARO)
t.tubo((-0.12, 0.4, 0.28), (-0.2, 0.74, 0.3), 0.026, 0.024, COURO)
t.bloco((-0.21, 0.77, 0.3), (0.24, 0.1, 0.11), METAL_CLARO, 0.3, (0, 0, 13))
t.tubo((0.13, 0.4, 0.28), (0.18, 0.66, 0.29), 0.02, 0.02, METAL_CLARO)
for s in (-1, 1):
    t.bloco((0.19 + 0.045 * s, 0.72, 0.295), (0.036, 0.1, 0.05), METAL_CLARO, 0.35, (0, 0, -12 - 14 * s))

c = Parte("cabeca")
c.bola((0, 0.2, 0.005), (0.172, 0.19, 0.182), PELE)
c.bloco((0, 0.09, -0.04), (0.25, 0.16, 0.21), PELE, 0.6)
for s in (-1, 1):
    c.bola((0.175 * s, 0.17, 0.01), (0.03, 0.045, 0.035), PELE)
    c.torno((0.076 * s, 0.215, -0.175), [(0.062, -0.03), (0.072, -0.02), (0.072, 0.02), (0.06, 0.03)], METAL_ESCURO, (0.12 * s, 0, -1))
    c.torno((0.081 * s, 0.215, -0.195), [(0.052, -0.012), (0.05, 0.016)], LENTE, (0.12 * s, 0, -1), 0.7)
    c.bloco((0.062 * s, 0.235, -0.217), (0.016, 0.034, 0.01), "#fffbe0", 0.6, (0, 0, -30), 1.0)
c.torno((0, 0.215, 0.0), [(0.176, -0.025), (0.19, -0.018), (0.19, 0.018), (0.172, 0.025)], COURO_ESCURO)
c.bola((0, 0.145, -0.185), (0.026, 0.03, 0.028), PELE_ESCURA)
c.bloco((0.015, 0.07, -0.143), (0.11, 0.032, 0.02), "#fbf6ea", 0.6, (0, 0, 8))
c.bloco((0.015, 0.07, -0.149), (0.112, 0.006, 0.014), "#5a3020", 0.6, (0, 0, 8))
c.bloco((-0.1, 0.1, -0.12), (0.012, 0.075, 0.03), "#b06448", 0.6, (0, 40, 25))
for i in range(7):
    z = -0.13 + i * 0.055
    base = 0.36 - 1.6 * (z - 0.01) ** 2
    c.ponta((0, base - 0.05, z), (0.0, base + (0.17, 0.24, 0.29, 0.3, 0.27, 0.22, 0.15)[i], z * 1.55 + 0.03), 0.07, MOICANO_LUZ if i % 2 else MOICANO, 0.1)

b = Parte("braco_e")
b.tubo((0, 0, 0), (0, -0.27, 0), 0.1, 0.08, PELE)
b.bola((-0.015, -0.1, -0.02), (0.095, 0.1, 0.095), PELE)
for i in range(3):
    b.torno((0, -0.16 - 0.03 * i, 0), [(0.094, -0.014), (0.1, 0), (0.094, 0.014)], FAIXA if i % 2 else FAIXA_ESCURA, (0.12 * (-1) ** i, 1, 0.1))
b = Parte("braco_d")
b.tubo((0, 0, 0), (0, -0.14, 0), 0.1, 0.088, PELE)
b.torno((0, -0.19, 0), [(0.1, -0.08), (0.112, -0.05), (0.112, 0.045), (0.1, 0.06)], METAL)
b.torno((0, -0.27, 0), [(0.085, -0.06), (0.085, 0.06)], METAL_ESCURO, (1, 0, 0))

f = Parte("ante_e")
f.tubo((0, 0, 0), (0, -0.22, 0), 0.08, 0.075, PELE)
for i in range(7):
    f.torno((0, -0.04 - 0.032 * i, 0), [(0.082, -0.016), (0.092, 0), (0.082, 0.016)], FAIXA if i % 2 else FAIXA_ESCURA, (0.14 * (-1) ** i, 1, 0.08))
f = Parte("ante_d")
f.tubo((0, 0, 0), (0, -0.22, 0), 0.07, 0.08, METAL_ESCURO)
f.torno((0, -0.2, 0), [(0.12, -0.045), (0.142, -0.03), (0.142, 0.03), (0.12, 0.045)], METAL)
f.torno((0, -0.06, 0), [(0.105, -0.035), (0.125, -0.02), (0.125, 0.03), (0.105, 0.045)], METAL)
for i in range(4):
    a = math.tau * (i + 0.5) / 4
    x, z = 0.105 * math.cos(a), 0.105 * math.sin(a)
    f.tubo((x, -0.04, z), (x, -0.2, z), 0.024, 0.024, METAL_CLARO)
f.bloco((0.12, -0.12, 0), (0.05, 0.17, 0.12), LARANJA, 0.35, brilho=0.1)
f.bola((0, -0.03, 0.12), 0.036, LENTE, 1.0)

m = Parte("mao_e")
m.bloco((0, -0.09, 0), (0.17, 0.16, 0.19), FAIXA, 0.55)
for i in range(4):
    z = -0.07 + i * 0.047
    m.bloco((0.01, -0.17, z), (0.155, 0.07, 0.044), PELE_ESCURA if i % 2 else PELE, 0.55)
m.bloco((0.07, -0.08, -0.095), (0.062, 0.12, 0.052), PELE, 0.55, (18, 0, 0))
m = Parte("mao_d")
m.bloco((0, -0.11, 0), (0.24, 0.2, 0.25), METAL, 0.3)
m.bloco((0.02, -0.02, 0), (0.2, 0.05, 0.2), METAL_ESCURO, 0.35)
for i in range(4):
    z = -0.092 + i * 0.061
    m.bloco((-0.01, -0.22, z), (0.22, 0.09, 0.054), METAL_CLARO if i % 2 else METAL, 0.3)
    m.bloco((-0.11, -0.15, z), (0.05, 0.13, 0.052), METAL_ESCURO, 0.35)
    m.bola((0.09, -0.225, z), 0.026, LENTE, 0.8)
m.bloco((-0.1, -0.1, -0.125), (0.08, 0.15, 0.065), METAL_ESCURO, 0.35, (18, 0, 0))

x = Parte("coxa_d")
x.tubo((0, 0.02, 0), (0, -0.36, 0), 0.128, 0.125, CALCA)
x.bloco((0.125, -0.17, 0), (0.07, 0.17, 0.16), CALCA_CLARA, 0.4)
x.bloco((0.14, -0.105, 0), (0.06, 0.05, 0.17), COURO, 0.4)
espelhar(x, "coxa_e")
k = Parte("canela_d")
k.tubo((0, 0, 0), (0, -0.14, 0), 0.125, 0.128, CALCA)
k.bloco((0, -0.02, -0.11), (0.17, 0.18, 0.07), METAL, 0.45)
k.tubo((0, -0.17, 0), (0, -0.3, 0), 0.115, 0.1, COURO)
k.bloco((0, -0.2, 0), (0.25, 0.045, 0.25), COURO_ESCURO, 0.7)
k.bloco((0.02, -0.2, -0.125), (0.06, 0.06, 0.02), METAL_CLARO, 0.35)
espelhar(k, "canela_e")

p = Parte("pe_d")
p.bloco((0, 0.01, 0.02), (0.22, 0.2, 0.22), COURO, 0.45)
p.bloco((0, -0.05, -0.08), (0.24, 0.14, 0.32), COURO, 0.5)
p.bloco((0, -0.045, -0.2), (0.25, 0.145, 0.17), METAL_CLARO, 0.55)
p.bloco((0, -0.105, -0.06), (0.27, 0.04, 0.42), "#2a2420", 0.3)
p.bloco((0, 0.045, 0), (0.24, 0.045, 0.25), COURO_ESCURO, 0.5)
espelhar(p, "pe_e")

salvar("arsenal")
